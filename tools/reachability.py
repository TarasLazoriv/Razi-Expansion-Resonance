"""Check a route trace from tools/smoke.py --route using only the standard library.

This is a constructive dependency check, not a factory simulator. The input is
a local QA trace, never a save. See PROGRESSION.md for model boundaries.
"""
import argparse
import gzip
import heapq
import json
from collections import defaultdict
from functools import lru_cache
from itertools import count
from pathlib import Path

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("report", type=Path)
parser.add_argument("--explain", help="Print the chosen dependencies, e.g. i:ei-black-hole-exotic-age-tech")
parser.add_argument("--optional", action="store_true", help="Also model optional Resonance recipes with static unlocks")
args = parser.parse_args()
d = json.loads(gzip.decompress(args.report.read_bytes()))
r = d['run']
T, B, R, I, P, C = [d[k] for k in 'TBRIPC']
if not d.get("W") or not r.get("ever"):
    parser.error("Expected a full trace with world data and research effects.")

def name(v):
    if isinstance(v, str):
        return v
    return v[0] if isinstance(v, list) else v['name']


def rows(v, k):
    return {name(i) for i in v.get(k, [])}


def ing(n):
    return rows(R[n], 'ingredients')


def out(n):
    return rows(R[n], 'results')


def cats(n):
    return R[n].get('categories') or [R[n].get('category', 'crafting')]


def packs(n):
    return rows(T[n], "packs")


def parents(n):
    return set(T[n].get('prerequisites', []))


req = set(r['required'])
cargo = set().union(*(set(lot) for lot in C.values()))
machines = defaultdict(list)
items = defaultdict(set)
for n, i in I.items():
    if i.get('place_result'):
        items[i['place_result']].add(n)
for n, b in B.items():
    if b['type'] in ['assembling-machine', 'furnace', 'rocket-silo', 'character']:
        for c in b.get("crafting_categories", []):
            machines[c].append(n)
labs = {n: set(b['inputs']) for n, b in B.items()
        if b.get("type") == "lab" and not b.get('hidden') and items[n]}

# An AND rule can have multiple prerequisites. Several rules for one output
# represent alternative ways to obtain it. Never assume the final inventory.
known = {}
needs = defaultdict(list)
waiting = defaultdict(list)
todo = []
seq = count()
cost = {}
def add(target,why):
    distance = max((cost[n] for n in why), default=0)
    if target.startswith('t:') and target[2:] not in req and target[2:] not in r['initial']:
        distance += 10000
    heapq.heappush(todo, (distance + 1, next(seq), target, why))


def rule(target, *inputs):
    needed = frozenset(inputs)
    needs[target].append(needed)
    if not needed:
        add(target, needed)
        return
    counter = [len(needed)]
    for node in needed:
        waiting[node].append((target, needed, counter))

def solve():
    while todo:
        distance, _, node, why = heapq.heappop(todo)
        if node in known:
            continue
        known[node] = why
        cost[node] = distance
        for target,needed,counter in waiting[node]:
            counter[0] -= 1
            if counter[0] == 0:
                add(target, needed)



def item(x):
    return 'i:' + name(x)


def tech(x):
    return 't:' + x


def entity(x):
    return 'b:' + name(x)


def active(x):
    return 'a:' + x


def made(x):
    return 'r:' + x


def lab(n):
    return 'lab:' + ','.join(sorted(packs(n)))


def nodes(fn, values):
    return {fn(n) for n in values}


def missing(ns):
    return set(ns) - known.keys()

observed = set(r['recipes']) | set(r['ever']) | set(r['unlocked'])
for n in r['initial']:
    rule(tech(n))
for n in r['recipes']:
    rule(active(n))
for n in r['start_locations']:
    rule('loc:' + n)
rule(entity('character'))
for n,its in items.items():
    for i in sorted(its):
        rule(entity(n), item(i))
# In a modded map, some entities are spawned by scripts instead of autoplace.
world = d['W']
sites = defaultdict(set)
for planet in P:
    for obj in world.get(planet, []):
        sites[obj].add(planet)
for planet,names in {
    "eneas":"vault-eneas",
    "tellus":"myceliae planetaris-bioassembler-plant chloroplast holmiumnite carbolyte glowdentale mushell",
    "tenebris":"centipede-corpse lucifunnel tenecap",
    "obsidiax":"wood-rock-tree iron-rock-tree copper-rock-tree",
    "muluna":"lunar-rock",
    "rabbasca":"haronite",
    "muria":"cotunnite-lichen-colony holmium-lichen-colony",
    "nauvis":"coal iron-ore copper-ore stone crude-oil uranium-ore biter-spawner-corpse spitter-spawner-corpse tree-plant kr-mineral-water graphite zircon debris-a",
    "moshine":"multi-ore multi-ore_dummy_mystery-box multi-ore_dummy_neodymium multi-ore_dummy_sand",
    'vulcanus': 'tungsten-ore calcite small-demolisher-corpse',
    'aquilo': 'lithium-brine lithium-iceberg-huge fluorine-vent',
    'foliax': 'foliax-enemies-spawner-corpse',
    'fulgora': 'scrap fulgoran-data-source fulgoran-ruin-small',
    'igrys': 'igrys-ruin igrys-magic-fluid',
    'ribbonia': 'artificial-tree-01 artificial-tree-02 artificial-tree-02-red artificial-tree-03',
    'gleba': 'jellystem yumako-tree small-stomper-shell medium-stomper-shell',
    'athos': 'diamond huge-compressed-carbonic-rock',
    'Gaia': 'ei-phytogas-patch ei-cryoflux-patch ei-ammonia-patch',
    'cerys': 'cerys-nuclear-scrap fulgoran-reactor-leak',
    'arig': 'arig-crash',
    'panglia': 'panglia-huge-panglite-rock',
    'skewer_shattered_planet': 'ske_carbonic_vent ske_metallic_vent ske_oxide_vent ske_prometheum_vent',
    'hyarion': 'ruby-geode emerald-geode sapphire-geode planetaris-big-charged-crystal',
    'alchemy-planet': 'big-alchemy-wreakage',
}.items():
    for n in names.split():
        sites[n].add(planet)
for n,b in B.items():
    if n.startswith('foliax-') or n.endswith('-farm-tree'):
        sites[n].add('foliax')
    if n.endswith('-carnabreed'):
        sites[n].add('carnova')
    if n.endswith('alchemy-wreakage'):
        sites[n].add('alchemy-planet')
    for prefix,loc in [('abacayba-','abacayba'),('ei-gaia-','Gaia'),('cerys-','cerys'),('ferrum-','ferrum'),('maraxsis-','maraxsis'),('rabbasca-','rabbasca'),('rubia-','rubia'),('planet-crucible-','crucible'),('nulla-','nulla')]:
        if n.startswith(prefix):
            sites[n].add(loc)
    for c in b.get("resource_categories",[]):
        if b['type'] == 'mining-drill':
            rule('drill:' + c, entity(n))
    if b['type'] in ['plant','tree','simple-entity','resource','fish','unit','corpse']:
        mine = b.get('mine', {})
        constraints = []
        if mine.get('required_fluid'):
            constraints.append(item(mine['required_fluid']))
        category = b.get('category', 'basic-solid')
        if b['type']=='resource' and (category!='basic-solid' or constraints):
            constraints.append('drill:' + category)
        if sites[n]:
            for loc in sorted(sites[n]):
                rule('mine:' + n, 'loc:' + loc, *constraints)
        else:continue
        for i in sorted(rows(mine,'results') or ({mine['result']} if 'result' in mine else set())):
            if i in {'iron-plate', 'copper-plate', 'steel-plate', 'electronic-circuit', 'advanced-circuit', 'processing-unit', 'electric-engine-unit', 'iron-gear-wheel', 'low-density-structure', 'copper-cable', 'plastic-bar'}:
                continue
            rule(item(i), 'mine:' + n)

for n,i in I.items():
    if i.get('spoil_result'):
        rule(item(i['spoil_result']), item(n))
    if n.endswith('-asteroid-chunk') and not n.startswith('foliax-'):
        rule(item(n), entity('asteroid-collector'), 'loc:solar-system-edge' if n == 'promethium-asteroid-chunk' else 'loc:nauvis')
for i,planet in [('water','nauvis'),('lava','vulcanus'),('ammoniacal-solution','aquilo'),('heavy-oil','fulgora')]:
    rule(item(i), entity('offshore-pump'), 'loc:' + planet)

# Test recipe and corresponding machine on a common unlocked surface.
defaults = world.get('defaults', {'gravity': 10, 'pressure': 1000, 'magnetic-field': 90, 'solar-power': 100})
def signature(p):
    return tuple(sorted((c["property"],c.get('min',float('-inf')),c.get('max',float('inf')))
                         for c in p.get('surface_conditions',[])))

@lru_cache(None)
def locations(conditions):
    if not conditions:
        return ()
    choices = []
    for n,properties in list(P.items())+[('platform',{'gravity':0,'pressure':0,'magnetic-field':0})]:
        if n != 'platform' and n not in r['end_locations']:
            continue
        if all(lo<=properties.get(k,defaults.get(k,0))<=hi for k,lo,hi in conditions):
            choices.append(n)
    return tuple(choices)

rule('loc:platform', item('space-platform-starter-pack'))
@lru_cache(None)
def gates(conditions):
    if not conditions:
        return ()
    locs = locations(conditions)
    if any((n in r['start_locations'] for n in locs)):
        return ()
    key = 'surface:' + str(conditions)
    for n in locs:
        rule(key, 'loc:' + n)
    return (key,)

groups = defaultdict(set)
for c,names in machines.items():
    for n in names:
        b = B[n]
        sig = signature(b)
        fixed = b.get('fixed_recipe')
        key = 'cat:' + c + ':' + str(sig) + ':' + (fixed or '')
        rule(key, entity(n))
        groups[c].add((key, sig, fixed))
for n,v in R.items():
    if n.startswith(('s6x', 'usnr_aperture_control_', 'ufp_matterantimatter_', 'void-synthesis-', 'scrap-frame-')):
        continue
    ingredients = nodes(item, ing(n))
    for c in cats(n):
        for key,sig,fixed in sorted(groups[c],key=lambda group:group[0]):
            if fixed and fixed != n:
                continue
            if v.get('hidden') and (not fixed):
                continue
            unlock = () if fixed else (active(n),)
            rule(made(n), key, *unlock, *ingredients, *gates(signature(v) + sig))
    for i in sorted(out(n) - ing(n)):
        rule(item(i), made(n))

summons = {n for n in R if n.startswith('nexus-summon-') and 'charged' not in n}
seen = set()
for n,t in T.items():
    if n not in r['final']:
        if not args.optional or t.get('hidden') or (not t.get('enabled', True)):
            continue
    required = nodes(tech, parents(n)) | nodes(item, packs(n))
    if packs(n):
        key = lab(n)
        required.add(key)
        if key not in seen:
            for machine,accepted in labs.items():
                if packs(n) <= accepted:
                    rule(key, entity(machine), *gates(signature(B[machine])))
            seen.add(key)
    trigger = t.get('research_trigger', {})
    if n.startswith('rabbasca-warp-stabilizer-powerspike-'):
        required.add(item('rabbasca-powerspike'))
    if isinstance(trigger,dict):
        kind = trigger.get('type')
        if kind in ('craft-item','craft-fluid'):
            if not (n.startswith('rubia-unknown-technology-') and n in r['final'] and n not in r['order']):
                required.add(item(trigger.get('item') or trigger['fluid']))
        if kind=='mine-entity':
            available = [name(x) for x in trigger.get('entities', []) if 'mine:' + name(x) in needs]
            for x in available:
                rule('mined:' + n, 'mine:' + x)
            required.add('mined:' + n)
        if kind == 'build-entity':
            required.add(entity(trigger['entity']))
        if kind == 'capture-spawner':
            required.add(item('capture-robot-rocket'))
        if kind == 'create-space-platform':
            required.add(item('space-platform-starter-pack'))
    if n=='linox-technology_exploring-linox-landing-site':
        required.update({'loc:linox-planet_linox', item('space-platform-starter-pack')})
    for upcoming,prior in [('nexus-chorus','nexus-whisper'),('nexus-convergence','nexus-chorus'),('nexus-silence','nexus-convergence')]:
        if n==upcoming:
            required.update((item(i) for i in T[prior]['unlocks'] if i in summons))
    rule(tech(n), *required)
    for recipe in t['unlocks']:
        if args.optional or recipe in observed:
            rule(active(recipe), tech(n))
    for location in t['locations']:
        rule('loc:' + location, tech(n))

ps = set().union(*(packs(t) for t in req))
targets = ps | cargo | summons | {'radar', 'space-platform-starter-pack', 'ds-energy-loader-mk1'}
# External sources have no ordinary production recipe. The rules below
# require the site, relevant machine or research. Scripts, combat and
# traversal are assumptions, not actions executed by this solver.
rule(entity('electric-mining-drill-ground-digger'), item('electric-mining-drill'), tech('planet-discovery-muluna'))
rule(entity('jammed-data-collector'), 'loc:castra', item('jammer-radar'))
rule(item('energetic-residue'), 'loc:rabbasca', entity('offshore-pump'))
rule(entity('rabbasca-vault-crafter'), 'loc:rabbasca', tech('rabbascan-vault-access'))
rule(item('castra-data'), 'loc:castra')
rule(entity('planetaris-bioassembler'), item('planetaris-bioassembler-seed'), 'loc:tellus')
rule(item('planetaris-sand'), 'loc:arig', entity('offshore-pump'))
rule(item('piranha-roe'), 'loc:apia')
rule(item('muriatic-solution'), 'loc:muria', entity('offshore-pump'))
rule(item('harenic-lava'), 'loc:rabbasca', entity('offshore-pump'))
rule(item('planetaris-refraction-light'), 'loc:hyarion', entity('planetaris-refraction-ray-collector'))
rule(entity('cerys-fulgoran-cryogenic-plant'), 'loc:cerys')
rule(item('slp-plasma-chunk'), 'loc:slp-solar-system-sun', entity('asteroid-collector'))
for i in I:
    if i.startswith('yeet-'):
        rule(item(i), 'loc:rubia', item(i[5:]))
rule(item('craptonite-chunk'), 'loc:rubia')
rule(item('planetaris-wasp-egg'), 'loc:tellus')
rule(item('maraxsis-saline-water'), 'loc:maraxsis', entity('offshore-pump'))
for n,i in I.items():
    for v in sorted(rows(i,'rocket_launch_products')):
        rule(item(v), item(n), entity('rocket-silo'))
rule(entity('kr-activated-intergalactic-transceiver'), entity('kr-intergalactic-transceiver'))
rule(entity('rabbasca-warp-stabilizer'), 'loc:rabbasca-underground', tech('rabbasca-underground'))
rule(item('ei-morphium'), 'loc:Gaia', entity('offshore-pump'), tech('ei-morphium-usage'))
rule(entity('rabbasca-relicary'), 'loc:rabbasca-underground', tech('rabbasca-underground'))
rule(item('rabbasca-powerspike'), entity('rabbasca-warp-stabilizer'))
# Rabbasca Underground scripts/stabilizer.lua creates the first collector
# next to the stabilizer. Four power spikes unlock crafting *more* pylons.
rule(entity('rabbasca-collector-pylon'), entity('rabbasca-warp-stabilizer'))
solve()

def trace(node, path):
    if node in path or node not in known:
        return
    path.add(node)
    for parent in known[node]:
        trace(parent, path)


def describe(node):
    chain = set()
    trace(node, chain)
    if not chain:
        print('No route for', node)
    for key in sorted(chain, key=lambda x: (cost[x], x)):
        print(key, '<-', ' '.join(sorted(known[key])) or 'source')


goals = nodes(tech, req) | nodes(item, targets)
goals.update(('loc:' + n for n in r['destinations']))
if args.optional:
    goals.update((made(n) for n in R if n.startswith('rxr-') and (not R[n].get('hidden'))))
path = set()
for node in goals:
    trace(node, path)

# Avoid vacuous passes if the host changes the endgame manifest.
systems = set('calidus solaris nyxaris vibrant vespera beetlejuice umbra'.split())
errors = []
if not r["ignition"] or r["blocked"] or r["skipped"] or r["accelerated"]:
    errors.append('Incomplete engine run or forced non-trigger completion')
if not r["charted"] or not r["destinations"] or set(r["destinations"])-set(r["end_locations"]):
    errors.append('Missing expedition destinations')
if systems-set(r["systems"]) or 'ds-energy-loader-mk1' not in r["receivers"]:
    errors.append('Missing witness system or Dyson receiver')
if len(C)!=5 or not all(C.values()) or len(summons)!=9 or r["trials"]!=9:
    errors.append('Shipment or Nexus definition changed')
if not {'rxr-certification','razi-convergence-ignition','nexus-silence'} <= req:
    errors.append('Incomplete research target list')
if missing(goals):
    errors.append(f'Unresolved goals ({len(missing(goals))}): {sorted(missing(goals))[:25]}')
    for n in sorted(req):
        if tech(n) not in known and not missing(nodes(tech, parents(n))):
            print('First blocked research', n, [sorted(missing(v)) for v in needs[tech(n)]])

print('Resonance', r['version'], 'Razi', r['razi'], 'optional model' if args.optional else 'observed unlocks')
print("Research", len(req), "distinct laboratory inputs", len(ps),
      "shipments", len(C), "cargo types", len(cargo), "summons", len(summons))
print("Recipes in witness", sum(x.startswith('r:') for x in path),
      "expedition targets", len(r['destinations']), "unresolved", len(missing(goals)))
print("Optional research outside the trace", sorted(n[2:] for n in path
      if n.startswith('t:') and n[2:] not in r['final']))
if args.explain:
    describe(args.explain)
if errors:
    raise SystemExit('\n'.join(errors))
