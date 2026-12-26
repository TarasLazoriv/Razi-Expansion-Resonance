-- Loaded by the isolated test mod after all production patches.
local raw = data.raw
local function has(t, value)
  for _, v in pairs(t or {}) do if v == value then return true end end
end

local packs = {
  "ei-electricity-age-tech", "ei-alien-computer-age-tech", "ei-quantum-age-tech",
  "ei-black-hole-exotic-age-tech"
}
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
  output("ei-"..m.."-chunk-purifier","ei-pure-"..m,5)
  output("ei-"..m.."-ingot-pure-smelting",m.."-plate",1)
  output("ei-molten-"..m.."-pure-ore","ei-molten-"..m,20)
  input("ei-cast-"..m.."-ingot","ei-molten-"..m,10)
end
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
  ["assembling-machine-3"]={"rxr-packager","rxr-matrix-bench",packs[1],packs[3]},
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
  ["ei-pure-crushed-neodym"]="ei-pure-crushed-neodym",
  ["ei-pure-iron"]="ei-iron-chunk-purifier", ["ei-pure-copper"]="ei-copper-chunk-purifier"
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
local merged = 0
for name in pairs(archive.consolidated) do
  assert(raw.recipe[name].hidden and raw.recipe[name].enabled == false, "active duplicate " .. name)
  merged = merged + 1
end
for name, r in pairs(raw.recipe) do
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
