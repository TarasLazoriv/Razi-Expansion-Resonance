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
input(packs[2],"ei-simulation-data",8)
input(packs[3],"rxr-matrix",1)
input(packs[4],"deep-space-tech-card",1)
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
