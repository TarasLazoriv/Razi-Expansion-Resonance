-- Loaded by the isolated test mod after all production patches.
assert(not mods["razi-protocol-balance"] and not mods["razi-resonance-transfer"])
require("lab-icons")
local raw = data.raw
local function has(t, value)
  for _, v in pairs(t or {}) do if v == value then return true end end
end

local packs = {
  "ei-electricity-age-tech", "ei-alien-computer-age-tech", "ei-quantum-age-tech",
  "ei-black-hole-exotic-age-tech"
}
local symbols = {"w", "g", "q", "h"}
for i, id in ipairs(packs) do
  local card = assert(raw.item[id] or (raw.tool and raw.tool[id]), id)
  local expected = "__razi-expansion-resonance__/graphics/icons/pack-" .. symbols[i] .. ".png"
  assert(not card.pictures, id .. ": stale belt sprite")
  for _, p in ipairs({card, assert(raw.recipe[id])}) do
    assert(p.icon == expected and p.icon_size == 64 and not p.icons, id .. ": wrong card icon")
  end
end
local function amount(name, key, item, expected)
  for _, i in ipairs(raw.recipe[name][key]) do
    if i.name == item then
      assert(i.amount == expected, name .. ": incorrect amount of " .. item)
      return
    end
  end
  error(name .. ": absent " .. item)
end
local function input(name, item, expected) amount(name, "ingredients", item, expected) end
local function output(name, item, expected) amount(name, "results", item, expected) end
for _, m in ipairs({"iron","copper"}) do
  input("ei-"..m.."-chunk-purifier",m.."-ore",10)
  local pure, old = "el_pure_"..m, "ei-pure-"..m
  assert(raw.item[old].hidden and not raw.item[pure].hidden)
  assert(raw.item[pure].stack_size >= raw.item[old].stack_size)
  output("ei-"..m.."-chunk-purifier",pure,5)
  input("ei-"..m.."-chunk-purifier","water",10)
  output("ei-"..m.."-chunk-purifier","kr-dirty-water",10)
  output("ei-"..m.."-extraction",pure,1)
  assert(raw.recipe["ei-"..m.."-extraction"].main_product==pure)
  input("el_purify_"..m,m.."-ore",10)
  input("el_purify_"..m,"water",50)
  output("el_purify_"..m,"kr-dirty-water",50)
  output("el_purify_"..m,pure,5)
  input("razi-purify-enriched-"..m,"kr-enriched-"..m,10)
  output("razi-purify-enriched-"..m,pure,10)
  input("kr-enriched-crushed-"..m,"crushed-"..m.."-ore",9)
  output("kr-enriched-crushed-"..m,"kr-enriched-"..m,6)
  input(m.."-plate",m.."-ore",2)
  output(m.."-plate",m.."-plate",1)
  input("ei-"..m.."-ingot-pure-smelting",pure,2)
  input("ei-molten-"..m.."-pure-ore",pure,1)
  input("el_arc_pure_"..m,pure,1)
  local common, old_melt = "molten-"..m, "ei-molten-"..m
  output("el_arc_pure_"..m,common,20)
  input("el_cast_pure_"..m,common,10)
  output(old_melt.."-plate",common,3)
  output(old_melt.."-mechanical-parts",common,1)
  input("kr-burn-"..old_melt,common,100)
  input("el_arc_pure_"..m.."-barrel",common,5)
  output("empty-el_arc_pure_"..m.."-barrel",common,5)
  assert(raw.recipe[old_melt.."-pure-ore"].hidden and raw.recipe["ei-cast-"..m.."-ingot"].hidden)
  assert(raw.fluid["el_arc_pure_"..m].hidden and not raw.fluid[common].hidden)
  assert(has(raw.recipe["el_arc_pure_"..m].categories,"ei-arc-furnace"))
  assert(has(raw.recipe["el_cast_pure_"..m].categories,"ei-casting"))
  output("el_cast_pure_"..m,m.."-plate",1)
  output("ei-cast-"..m.."-ingot",m.."-plate",1)
  local recycle = raw.recipe[pure.."-recycling"]
  assert(recycle.maximum_productivity==0 and #recycle.results==1)
  output(recycle.name,pure,1)
  assert(recycle.results[1].independent_probability==0.25)
  assert(raw.recipe[old.."-recycling"].enabled==false)
  output("ei-"..m.."-ingot-pure-smelting",m.."-plate",3)
  assert(raw.recipe["ei-"..m.."-ingot-pure-smelting"].energy_required == 9.6)
  for _, id in ipairs{"ei-"..m.."-chunk-purifier", "el_purify_"..m, "razi-purify-enriched-"..m,
                      "ei-"..m.."-ingot-pure-smelting", "ei-molten-"..m.."-pure-ore",
                      "ei-cast-"..m.."-ingot", "el_arc_pure_"..m, "el_cast_pure_"..m} do
    assert(raw.recipe[id].maximum_productivity==0 and not raw.recipe[id].allow_productivity, id)
  end
  output(old_melt.."-pure-ore",common,20)
  input("ei-cast-"..m.."-ingot",common,10)
end
input("el_cast_pure_steel","molten-iron",50)
input("ei-molten-steel-mix","molten-iron",30)
input("ei-molten-steel-oxygen","molten-iron",40)
output("ei-excavator-running","kr-dirty-water",10)
input("ei-dirty-water-fluorite","kr-dirty-water",50)
input("el_dirty_water_landfill","kr-dirty-water",10000)
output("empty-ei-dirty-water-barrel","kr-dirty-water",1000)
output("empty-kr-dirty-water-barrel","kr-dirty-water",50)
local mappings = require("__razi-expansion-resonance__.shared.fluids")
local fluid_count, fluid_recipes, public_fluids, aliases = 0, 0, {}, 0
for name, r in pairs(raw.recipe) do
  local fluid_recipe = false
  for _, rows in ipairs{r.ingredients or {},r.results or {}} do
    for _, row in ipairs(rows) do
      if row.type=="fluid" then
        assert(not mappings.melts[row.name] and not mappings.equal[row.name] and not mappings.water[row.name], name.." still uses "..row.name)
        fluid_recipe = true
        if not r.hidden and not public_fluids[row.name] then
          public_fluids[row.name] = true
          fluid_count = fluid_count+1
        end
      end
    end
  end
  if fluid_recipe then fluid_recipes = fluid_recipes+1 end
  if mappings.recipes[name] then
    assert(r.hidden and not r.enabled and raw.recipe[mappings.recipes[name]], "duplicate fluid job "..name)
    aliases = aliases+1
  end
end
for name, machine in pairs(raw["assembling-machine"]) do
  for _, box in ipairs(machine.fluid_boxes or {}) do
    assert(not mappings.water[box.filter] and not mappings.melts[box.filter] and not mappings.equal[box.filter], "obsolete port filter "..name)
  end
end
for _, id in ipairs{"el_dirty_water","ei-dirty-water","el_arc_pure_iron","el_arc_pure_copper"} do
  assert(raw.fluid[id].hidden and not public_fluids[id], id)
end
for _, id in ipairs{"kr-dirty-water","fi_dirty_water","molten-iron","molten-copper"} do
  assert(public_fluids[id], id)
end
for _, map in ipairs{mappings.melts,mappings.equal} do
  for old, new in pairs(map) do
    assert(raw.fluid[old].hidden and not public_fluids[old] and public_fluids[new], old)
  end
end
for metal, qty in pairs{gold=20,tin=20,molybdenum=15,platinum=5} do
  local fluid = mappings.melts["razi-arc-"..metal]
  local arc, caster = "razi-arc-purified-"..metal, "razi-cast-"..metal
  local native = metal=="platinum" and "platin-plate" or "casting-"..metal
  local plates = metal=="platinum" and 1 or 2
  output(arc,fluid,qty)
  input(caster,fluid,10)
  output(caster,metal.."-plate",1)
  input(native,fluid,10*plates)
  output(native,metal.."-plate",plates)
  assert(raw.recipe[arc].maximum_productivity==0 and raw.recipe[caster].maximum_productivity==0)
end
for _, metal in ipairs{"lead","tin"} do
  output("razi-purify-enriched-"..metal,"razi-purified-"..metal,9)
end
output("razi-arc-purified-titanium","razi-arc-titanium",100)
-- Upper bounds from the actual recipe costs, including the pickled variants.
assert(raw["assembling-machine"].foundry.effect_receiver.base_effect.productivity==0.5)
input("casting-iron-gear-wheel","molten-iron",5)
input("casting-pickled-iron-gear-wheel","molten-iron",3.75)
input("casting-pickled-iron-gear-wheel","kr-hydrogen-chloride",5)
assert(raw.recipe["ei-cable-to-plates"].hidden and not raw.recipe["ei-cable-to-plates"].enabled)
for name, pair in pairs{
  ["ei-gear-to-plates"]={"iron-gear-wheel","iron-plate"},
  ["ei-iron-stick-to-iron-parts"]={"iron-stick","ei-iron-mechanical-parts"},
  ["ei-cable-to-copper-parts"]={"copper-cable","ei-copper-mechanical-parts"}
} do
  input(name,pair[1],4)
  output(name,pair[2],1)
  assert(raw.recipe[name].maximum_productivity==0)
end
for product, spec in pairs{
  ["iron"]={"iron",2,3}, ["copper"]={"copper",2,3},
  ["iron-gear-wheel"]={"iron",1,3/4}, ["iron-stick"]={"iron",4,1/4},
  ["copper-cable"]={"copper",2,1/4}
} do
  for _, prefix in ipairs{"casting-","casting-pickled-"} do
    local r = raw.recipe[prefix..product]
    local fluid = "molten-"..spec[1]
    local cost
    for _, row in ipairs(r.ingredients) do if row.name==fluid then cost=row.amount end end
    output(r.name,product==spec[1] and product.."-plate" or product,spec[2])
    assert(r.allow_productivity and r.maximum_productivity>=0.5)
    assert(r.maximum_productivity<=1 and spec[2]*spec[3]*(1+r.maximum_productivity)<cost, r.name)
  end
end
for _, m in ipairs{"iron","copper"} do
  input("casting-"..m,"molten-"..m,20)
  output("casting-"..m,m.."-plate",2)
  assert(raw.recipe["ei-molten-"..m.."-plate"].maximum_productivity==0)
  for _, name in ipairs{"el_arc_pure_"..m,"el_cast_pure_"..m} do
    assert(not raw.recipe[name].hidden)
  end
end
log("[rxr-check] Fluid audit: "..fluid_count.." distinct fluids in visible recipes, "..fluid_recipes..
    " recipes including hidden jobs, "..aliases.." redirects")
for _, m in ipairs({"gold","lead"}) do
  input("ei-molten-"..m.."-plate",m.."-plate",3)
  output("ei-molten-"..m.."-pure-ore","ei-molten-"..m,20)
end
input("ei-steel-blend","ei-crushed-iron",40)
input("ei-steel-blend","ei-crushed-coke",8)
output("ei-steel-plate","steel-plate",10)
input("ei-matter-stabilizer","ei-plasma-cube",8)
input("ei-matter-stabilizer","ei-eu-circuit",8)
output("ei-pure-crushed-neodym","ei-pure-crushed-neodym",15)
output("rxr-processor","processing-unit",12)
output("rxr-ecu","kr-energy-control-unit",6)
output("rxr-conductor","superconductor",30)
output("rxr-final","kr-energy-control-unit",10)
input(packs[2],"ei-simulation-data",8)
input(packs[3],"rxr-matrix",1)
input(packs[4],"deep-space-tech-card",1)
input(packs[4],"ei-clean-plating",8)
input(packs[4],"ei-high-tech-parts",2)
input(packs[4],"ei-fusion-drive",1)
for i, n in ipairs(packs) do output(n,n,({5,10,8,2})[i]) end
local steam = 0
for n, r in pairs(raw.recipe) do
  if not r.hidden and has(r.categories,"rxr-steam-crushing") then steam = steam + 1 end
end
assert(steam == 4, "overbroad steam crusher access")
assert(has(raw.lab["kr-singularity-lab"].inputs,packs[4]))
assert(not raw["assembling-machine"]["ei-small-simulator"].fixed_recipe)
for _, name in ipairs({"ei-charcoal","ei-coke","ei-coke-charcoal"}) do
  local r = raw.recipe[name]
  assert(not r.hidden and has(r.categories,"smelting") and has(r.categories,"ei-coke-furnace"), name)
end
input("ei-charcoal","wood",2)
output("ei-charcoal","ei-charcoal",3)
input("ei-coke","coal",1)
input("ei-coke-charcoal","ei-charcoal",1)
output("ei-coke","ei-coke",1)
output("ei-coke-charcoal","ei-coke",1)
local old, dryer = raw.furnace["desiccation-furnace"], raw.furnace["rxr-electric-dryer"]
assert(old.next_upgrade == dryer.name and dryer.fast_replaceable_group == old.fast_replaceable_group)
assert(dryer.energy_source.type == "electric" and dryer.crafting_speed == 2 * old.crafting_speed)
assert(dryer.module_slots == 2 and dryer.effect_receiver.uses_module_effects)
assert(raw.item[dryer.name].place_result == dryer.name and dryer.minable.result == dryer.name)
assert(has(dryer.crafting_categories,"desiccation") and not has(dryer.crafting_categories,"smelting"))
assert(dryer.fluid_boxes[1].production_type=="output" and dryer.fluid_boxes[1].volume>=200)
assert(serpent.line(dryer.fluid_boxes[1].pipe_connections)==serpent.line(old.fluid_boxes[1].pipe_connections))
input("rxr-electric-dryer","desiccation-furnace",1)
input("rxr-electric-dryer","ei-steam-engine",2)
for name, ids in pairs({
  ["rxr-packager"]={"rxr-processor","rxr-wire","rxr-ecu","rxr-conductor"},
  ["rxr-matrix-bench"]={"rxr-matrix","rxr-magnet","rxr-field","rxr-final"},
  ["ei-small-simulator"]={"ei-simulation-data","rxr-sim-batch"},
  ["ei-data-center"]={"rxr-report"},
  ["ei-resonance-synthesizer"]={"rxr-reseed","ei-resonance-data"},
  ["ei-bio-chamber"]={"rxr-seed"},
  ["steam-assembling-machine"]={"ei-ceramic"},
  ["muluna-steam-crusher"]={"ei-sand","ei-crushed-coke"},
  ["chemical-plant"]={"rxr-crystal","rxr-nucleation",packs[2]},
  ["assembling-machine-3"]={"rxr-packager","rxr-matrix-bench","rxr-electric-dryer",packs[1],packs[3]},
  ["ei-nano-factory"]={packs[4]}
}) do
  local machine=raw["assembling-machine"][name]
  assert(machine,"missing machine "..name)
  for _, id in ipairs(ids) do
    local recipe=raw.recipe[id]
    local ok=false
    for _, c in ipairs(recipe.categories or {recipe.category or "crafting"}) do
      ok=ok or has(machine.crafting_categories,c)
    end
    assert(ok and not recipe.hidden, name .. " cannot make " .. id)
  end
end
log("[rxr-check] Passed prototype checks for metallurgy, new recipes, steam, labs and machine categories")

local function ancestors(name, seen)
  seen = seen or {}
  for _, p in pairs(raw.technology[name].prerequisites or {}) do
    if not seen[p] then
      seen[p] = true
      ancestors(p, seen)
    end
  end
  return seen
end
local steel = ancestors("ei-steam-crusher")
assert(steel["kr-crusher"] and steel["steel-processing"] and not steel["rocket-silo"])
local terminal = ancestors("ei-alien-console")
assert(terminal["ei-gaia"] and not terminal["ei-bio-chamber"] and not terminal["ei-resonance-synthesizer"])
for product, id in pairs{
  ["ei-matter-stabilizer"]="ei-matter-stabilizer", ["ei-steel-blend"]="ei-steel-blend",
  ["ei-pure-crushed-neodym"]="ei-pure-crushed-neodym"
} do
  local recycler = raw.recipe[product .. "-recycling"]
  local units
  for _, value in ipairs(raw.recipe[id].results) do
    if value.name==product then units=value.amount end
  end
  local back = {}
  for _, value in ipairs(recycler.results) do
    back[value.name] = value.amount + (value.extra_count_fraction or 0)
  end
  for _, value in ipairs(raw.recipe[id].ingredients) do
    if value.type=="item" then
      assert(math.abs(back[value.name]*units*4 - value.amount) < 0.0001, "recycler mismatch " .. id .. "/" .. value.name)
      back[value.name] = nil
    end
  end
  assert(not next(back), "stale recycling products " .. id)
end
local early = {}
for id, recipe in pairs(raw.recipe) do
  for _, kind in ipairs(recipe.categories or {recipe.category or "crafting"}) do
    if has(raw.furnace["kr-crusher"].crafting_categories, kind) and not recipe.hidden then
      for _, i in ipairs(recipe.ingredients or {}) do
        if i.name=="iron-plate" or i.name=="ei-iron-mechanical-parts" or i.name=="ei-coke" then
          assert(not early[i.name] or early[i.name]==id, "ambiguous crusher input " .. i.name)
          early[i.name] = id
        end
      end
    end
  end
end
assert(early["iron-plate"]=="ei-crushed-iron" and early["ei-coke"]=="ei-crushed-coke")
assert(early["ei-iron-mechanical-parts"]=="ei-crushed-iron-mechanical-parts")
assert(not has(raw.recipe["ei-sand"].categories, "rxr-early-crushing"))
for _, metal in ipairs{"gold","lead"} do
  for _, suffix in ipairs{"ingot", "ingot-pure-smelting", "chunk-purifier"} do
    assert(raw.recipe["ei-" .. metal .. "-" .. suffix].maximum_productivity==0)
  end
end
for _, metal in ipairs{"iron","copper","steel"} do
  for _, suffix in ipairs{"","-metalworks"} do
    assert(raw.recipe["ei-" .. metal .. "-mechanical-parts" .. suffix].maximum_productivity==0)
  end
end
for _, n in ipairs{"rxr-magnet","rxr-ecu","rxr-conductor","rxr-final"} do
  for _, c in ipairs(raw.recipe[n].surface_conditions or {}) do
    log("[rxr-check] "..n.." requires "..c.property.." "..tostring(c.min)..".."..tostring(c.max))
  end
end
log("[rxr-check] Early steel, terminal fallback, recycling and productivity checks passed")

local archive = require("__razi-expansion-resonance__.shared.archive")
local preparing = settings.startup["rxr-prepare-labs"].value
local specs, labs, slots, locked, entities, effects = 0, 0, 0, 0, 0, 0
local science = {}
for name, tech in pairs(raw.technology) do
  for _, row in pairs(tech.unit and tech.unit.ingredients or {}) do
    local id = row.name or row[1]
    assert(not archive.retired[id], name.." still requests "..id)
    if not tech.hidden and tech.enabled ~= false then science[id] = true end
  end
  for _, effect in pairs(tech.effects or {}) do
    if effect.recipe then
      effects = effects+1
      assert(not archive.hidden[effect.recipe], name.." still references "..effect.recipe)
    end
  end
end
for id, rule in pairs(archive.retired) do
  specs = specs + 1
  local target = raw.item[rule.target] or raw.tool[rule.target]
  assert(target and science[rule.target] and not target.hidden, "bad stock exchange "..id)
  assert(rule.take >= rule.give and rule.give > 0)
end
assert(specs == 8)
for id, lab in pairs(raw.lab) do
  labs = labs+1
  assert(#lab.inputs>0, "empty lab "..id)
  for _, pack in ipairs(lab.inputs) do
    if archive.retired[pack] then slots = slots+1 end
    if not preparing then
      assert(not archive.locked[pack], id.." still accepts "..pack)
      if archive.unused_inputs[pack] then
        assert(science[pack] or not (raw.item[pack] or raw.tool[pack]).hidden,id.." hidden slot "..pack)
      end
    end
  end
end
assert((preparing and slots>0) or (not preparing and slots==0))
for kind, group in pairs(raw) do
  for name, p in pairs(group) do
    if archive.locked[name] and defines.prototypes.item[kind] then
      assert(p.hidden and p.hidden_in_factoriopedia, "visible item "..kind.." "..name.." "..tostring(p.hidden).." "..tostring(p.hidden_in_factoriopedia))
      locked = locked+1
    elseif defines.prototypes.entity[kind] and (archive.locked[name] or (p.minable and archive.locked[p.minable.result])) then
      assert(p.hidden and p.hidden_in_factoriopedia and not p.next_upgrade, "visible building "..name)
      entities = entities+1
    end
    assert(not archive.locked[p.next_upgrade], "stale upgrade "..name)
  end
end
for _, id in ipairs{"ei-alien-resonance-pack","ei-drone","ei-planet-sample-gaia","ei-nuclear-waste"} do
  assert(not raw.item[id].hidden, "scripted item hidden "..id)
end
log("[rxr-check] Archive: labs="..labs.." obsolete slots="..slots.." items="..locked.." entities="..entities.." effects="..effects)
local merged = 0
for name in pairs(archive.consolidated) do
  assert(raw.recipe[name].hidden and raw.recipe[name].enabled == false, "active duplicate " .. name)
  merged = merged + 1
end
for name, r in pairs(raw.recipe) do
  -- Hidden services can still run in automatic machines.
  if not archive.hidden[name] then
    for _, rows in ipairs{r.ingredients or {}, r.results or {}} do
      for _, row in ipairs(rows) do
        assert(not archive.ores[row.name], "obsolete ore in " .. name)
      end
    end
  end
  if name:match("^ei%-htr%-") then
    assert(not has(r.categories,"ferrum-infusion"), "invalid reactor host " .. name)
  end
  if not r.hidden then
    for _, i in ipairs(r.ingredients or {}) do
      assert(not archive.locked[i.name], "obsolete input " .. name .. "/" .. i.name)
    end
    for _, p in ipairs(r.results or {}) do
      assert(not archive.locked[p.name], "obsolete product " .. name .. "/" .. p.name)
    end
  end
end
for name, t in pairs(raw.technology) do
  if not t.hidden and t.enabled ~= false then
    for _, p in ipairs(t.prerequisites or {}) do
      assert(not archive.leaves[p] and p~="ei-big-lab", name .. " depends on retired technology " .. p)
    end
  end
end
input("ei-superior-electric-mining-drill","kr-electric-mining-drill-mk2",1)
input("ei-plasma-heater","el_arc_furnace",1)
input("ei-void-engine","el_arc_furnace",1)
log("[rxr-check] No visible jobs rely on archived parts, hardware retired: "..merged)
