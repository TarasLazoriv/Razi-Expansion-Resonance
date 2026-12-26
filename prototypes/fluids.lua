local mapping = require("shared.fluids")
local raw = data.raw

-- A 50-unit 248k barrel held half a plate. Preserve that value when
-- changing the scale, including recycling and production statistics.
local function redirect(row)
  if row.type ~= "fluid" then return end
  local metal = mapping.melts[row.name]
  if metal then
    row.name = metal
    for _, k in ipairs{"amount","amount_min","amount_max","ignored_by_stats","ignored_by_productivity"} do
      if row[k] then row[k] = row[k] / 10 end
    end
  elseif mapping.water[row.name] or mapping.equal[row.name] then
    row.name = mapping.water[row.name] or mapping.equal[row.name]
  end
end

local function transfer(id, category)
  local r = raw.recipe[id]
  if not r.categories then r.categories, r.category = {r.category or "crafting"}, nil end
  for _, c in ipairs(r.categories) do if c == category then return end end
  table.insert(r.categories, category)
end

local function apply()
  for _, group in ipairs{mapping.melts,mapping.equal,mapping.water} do
    for old, new in pairs(group) do
      assert(raw.fluid[new], "Missing common fluid "..new)
      local old_fluid = raw.fluid[old]
      old_fluid.hidden, old_fluid.hidden_in_factoriopedia, old_fluid.auto_barrel = true, true, false
    end
  end
  for _, r in pairs(raw.recipe) do
    for _, row in ipairs(r.ingredients or {}) do redirect(row) end
    for _, row in ipairs(r.results or {}) do
      redirect(row)
      -- K2 wash water is a carrier, not an extra source of lithium
      -- from productivity on the enriched solids.
      if row.name == "kr-dirty-water" and row.amount and r.allow_productivity then
        row.ignored_by_productivity = row.amount
      end
    end
    local main = r.main_product
    if mapping.melts[main] or mapping.water[main] or mapping.equal[main] then
      r.main_product = mapping.melts[main] or mapping.water[main] or mapping.equal[main]
    end
  end
  -- The excavator is a fixed, hidden job with a hard-coded outlet,
  -- including machines copied by other mods before final fixes.
  for _, machine in pairs(raw["assembling-machine"]) do
    for _, box in ipairs(machine.fluid_boxes or {}) do
      box.filter = mapping.water[box.filter] or mapping.melts[box.filter] or mapping.equal[box.filter] or box.filter
    end
  end
  for _, m in ipairs{"iron","copper"} do
    transfer("el_arc_pure_"..m, "ei-arc-furnace")
    transfer("el_cast_pure_"..m, "ei-casting")
    local melt = raw.fluid["molten-"..m]
    melt.localised_name = {"fluid-name."..melt.name}
    melt.localised_description = {"fluid-description."..melt.name}
    raw.recipe["el_purify_"..m].main_product = "el_pure_"..m
  end
  local steel = raw.recipe.el_cast_pure_steel
  steel.maximum_productivity, steel.allow_productivity = 0, false
  transfer("el_dirty_water_landfill","ei-purifier")
  -- One early fluorite on average per 500 water. The later 248k
  -- recovery technology yields one per 50 and returns clean water.
  local early = raw.recipe["ei-dirty-water-fluorite"]
  assert(early.ingredients[1].name == "kr-dirty-water")
  early.ingredients[1].amount = 50
  for _, id in ipairs{"ei-dirty-water-fluorite","fi_flourite","el_dirty_water_landfill",
                      "el_lithium_ore","el_dirty_water_vent","el_dirty_water_vent_2"} do
    raw.recipe[id].allow_productivity, raw.recipe[id].maximum_productivity = false, 0
  end
  for _, id in ipairs{"kr-dirty-water","fi_dirty_water"} do
    raw.fluid[id].localised_name = {"fluid-name."..id}
    raw.fluid[id].localised_description = {"fluid-description."..id}
  end
  -- Keep the existing containers distinct. The engine cannot map one
  -- bulk barrel to twenty ordinary units in a full inventory.
  for _, id in ipairs{"kr-dirty-water-barrel","ei-dirty-water-barrel"} do
    raw.item[id].localised_name = {"item-name."..id}
    raw.recipe[id].localised_name = {"recipe-name."..id}
    raw.recipe["empty-"..id].localised_name = {"recipe-name.empty-"..id}
  end
end
return {apply=apply}
