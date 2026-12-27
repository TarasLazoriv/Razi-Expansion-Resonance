"""Validate locale and package a deterministic Factorio ZIP. Python 3.10+, stdlib only."""
import argparse
from collections import Counter
import hashlib
import json
from pathlib import Path
import re
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

ROOT = Path(__file__).resolve().parents[1]
meta = json.loads((ROOT/'info.json').read_bytes())
name, version = meta['name'], meta['version']
# Razi Protocol 3.8.3 includes English and lists translation packs.
# Keep this list synchronized with its supported languages, excluding Russian.
languages = {'en', 'uk'}
pack_ids = {'ei-'+x+'-age-tech' for x in ('electricity','alien-computer','quantum','black-hole-exotic')}
machines = {'rxr-packager':256, 'rxr-matrix-bench':384, 'rxr-electric-dryer':192}
items = machines.keys() | {'rxr-matrix','rxr-report'}
newtech = {'rxr-'+x for x in ('packaging','resonance','magnetics','control','certification')}
recipes = set(re.findall(r'batch\("([\w-]+)"', (ROOT/'prototypes/recipes.lua').read_text('utf-8')))
recipes = {'rxr-'+x for x in recipes}


def locale(lang):
    values = {}
    for file in sorted((ROOT/'locale'/lang).glob('*.cfg')):
        section = ''
        for raw in file.read_text('utf-8-sig').splitlines():
            line = raw.strip()
            if not line or line[0] in '#;':
                continue
            if line.startswith('[') and line.endswith(']'):
                section = line[1:-1]
                continue
            key, value = line.split('=',1)
            path = f'{section}.{key}'
            assert section and value.strip() and path not in values, (file,path)
            values[path] = value
    return values


def check():
    assert name == 'razi-expansion-resonance' and meta['title'] == 'Razi Expansion - Resonance'
    assert {p.name for p in (ROOT/'locale').iterdir() if p.is_dir()} == languages
    assert len(recipes) == 17
    assert not any(re.search(r'(?<![\w-])razi-protocol(?![\w-])', d) for d in meta['dependencies'])
    assert [d for d in meta['dependencies'] if 'razi-protocol-balance' in d] == ['! razi-protocol-balance']
    assert (ROOT/'changelog.txt').read_text(encoding='utf8').splitlines()[1] == 'Version: '+version
    for path in files():
        if path.suffix in ('.lua','.cfg'):
            assert b'__razi-protocol-balance__' not in path.read_bytes(), path
    for module in ('metals','advanced-metals','crushed-enrichment','ei-integration','lab-icons'):
        assert (ROOT/'prototypes'/'expansion'/(module+'.lua')).is_file()
    for badge in ('molybdenum','platinum','rare-metals','tin','tungsten','zirconium'):
        assert (ROOT/'graphics'/'badges'/(badge+'.png')).is_file()
    ores = {'ei-pure-'+m: 'el_pure_'+m for m in ('iron','copper')}
    mapping = json.loads((ROOT/'migrations/0.1.0-purified-ores.json').read_bytes())['item']
    assert sorted(map(tuple,mapping)) == sorted(ores.items())
    fluids = json.loads((ROOT/'migrations/0.1.0-shared-fluids.json').read_bytes())
    # Only equal-volume fluids can be migrated by renaming. Arc reserves
    # must be scaled by the one-time Lua migration, never by both passes.
    assert fluids['fluid'] == [['ei-dirty-water','kr-dirty-water'],['el_dirty_water','kr-dirty-water']]
    assert fluids['item'] == [['el_dirty_water-barrel','kr-dirty-water-barrel']]
    assert (ROOT/'migrations/0.1.1-arc-volumes.lua').is_file()
    foundry = json.loads((ROOT/'migrations/0.1.1-foundry.json').read_bytes())
    assert foundry['fluid'] == [['ei-molten-'+m, 'molten-'+m] for m in ('iron','copper')]
    assert len(dict(foundry['recipe'])) == len(foundry['recipe']) == 6
    for old, new in foundry['recipe']:
        assert old in dict(fluids['recipe']).values() and new == old.replace('ei-molten-', 'molten-')
    old_recipes = dict(fluids['recipe'])
    assert len(old_recipes) == len(fluids['recipe']) == 23
    assert not set(old_recipes).intersection(old_recipes.values())
    ore_recipes = {pattern.format(m) for m in ('iron','copper') for pattern in (
        'ei-{}-chunk-purifier','el_purify_{}','ei-{}-ingot-pure-smelting',
        'el_arc_pure_{}','el_cast_pure_{}')}
    source = locale('en')
    def tokens(value):
        return Counter(re.findall(r'__\d+__|__[A-Z_]+__[\w-]+__|\[[^\]]*\]|\\n', value))
    for lang in sorted(languages):
        entries = locale(lang)
        assert {'recipe-name.razi-cast-tin', 'fluid-name.razi-arc-tungsten', 'razi-ei.ei-coke',
                'item-name.razi-purified-gold', 'recipe-name.razi-filter-platinum-ore-from-dirty-water'} <= entries.keys()
        assert source.keys() == entries.keys(), (lang, entries.keys() ^ source.keys())
        for barrel in ('kr-dirty-water-barrel','ei-dirty-water-barrel'):
            for section in ('item-name.', 'recipe-name.', 'recipe-name.empty-'):
                assert section+barrel in entries
        for key, value in entries.items():
            assert tokens(value) == tokens(source[key]), (lang,key)
            assert not re.search(r'\[fluid=(?:el_arc_pure_(?:iron|copper)|ei-molten-(?:iron|copper)|ei-dirty-water|el_dirty_water)\]', value), (lang,key)
    for kind, ids in {'recipe':recipes|pack_ids|ore_recipes,'technology':newtech,'entity':machines,
                      'fluid':{'molten-iron','molten-copper','kr-dirty-water','fi_dirty_water'},
                      'item':items|pack_ids|set(ores.values()),'mod':{name}}.items():
        for id in ids:
            for attr in ('name','description'):
                k = f'{kind}-{attr}.{id}'
                assert k in source,k
    for key in ('rxr-guide','rxr-migration'):
        assert any(k.startswith(key+'.') for k in source)
    for path in (ROOT/'migrations').glob('*.json'):
        json.loads(path.read_bytes())
    def dimensions(path):
        data = path.read_bytes()[:24]
        assert data.startswith(b'\x89PNG\r\n\x1a\n'),path
        return tuple(int.from_bytes(data[i:i+4],'big') for i in (16,20))
    assert dimensions(ROOT/'thumbnail.png') == (256,256)
    cards = {ROOT/'graphics/icons'/f'pack-{key}.png' for key in 'wgqh'}
    assert set((ROOT/'graphics/icons').glob('pack-*.png')) == cards
    assert len({f.read_bytes() for f in cards}) == 4, 'Each science card must have distinct artwork'
    for i in recipes|newtech|{'pack-w','pack-g','pack-q','pack-h'}:
        size=128 if i in newtech else 64
        assert dimensions(ROOT/'graphics/icons'/(i+'.png'))==(size,size), i
    for i, sz in machines.items():
        for suffix in ('','-idle','-status','-work','-shadow'):
            size = (sz*6,sz*4) if suffix=='-work' else (sz,sz)
            assert dimensions(ROOT/'graphics/machines'/(i+suffix+'.png'))==size,(i,suffix)
    print(f'Validated {len(source)} keys per locale, {len(recipes)} recipes, {len(newtech)} technologies, {len(machines)} machines')


def files():
    for fixed in ('info.json','settings.lua','control.lua','data.lua','data-final-fixes.lua','thumbnail.png','changelog.txt'):
        yield ROOT/fixed
    for directory,ext in [('locale','.cfg'),('prototypes','.lua'),('scripts','.lua'),('shared','.lua'),
                          ('graphics','.png'),('migrations','.json'),('migrations','.lua')]:
        yield from (ROOT/directory).rglob('*'+ext)


def build(folder):
    check()
    folder.mkdir(exist_ok=True,parents=True)
    prefix = f'{name}_{version}'
    target = folder/(prefix+'.zip')
    with ZipFile(target, 'w') as z:
        for p in sorted(files()):
            entry = ZipInfo(prefix+'/'+p.relative_to(ROOT).as_posix(),(2026,1,1,0,0,0))
            entry.create_system, entry.external_attr = 3, 0o100644 << 16
            data = p.read_bytes()
            if p.suffix != '.png':
                data = data.replace(b'\r\n',b'\n')
            z.writestr(entry,data,compress_type=ZIP_DEFLATED,compresslevel=9)
    with ZipFile(target) as z:
        assert not z.testzip()
        assert json.loads(z.read(prefix+'/info.json')) == meta
        assert z.namelist().count(prefix+'/thumbnail.png') == 1
        assert z.read(prefix+'/thumbnail.png') == (ROOT/'thumbnail.png').read_bytes()
        assert all(n.startswith(prefix+'/') and '/ru/' not in n for n in z.namelist())
        print(f'{len(z.namelist())} files in {target}')
    print('SHA256',hashlib.sha256(target.read_bytes()).hexdigest())


if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('--out',type=Path,default=ROOT/'dist')
    build(parser.parse_args().out)
