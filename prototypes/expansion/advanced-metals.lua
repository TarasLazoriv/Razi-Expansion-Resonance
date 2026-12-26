-- One ore averages 1.5 crushed. Enrichment converts 9 to 6, so the full
-- route averages one concentrate per ore before any returned ore is reused.
local metals = {
  {id = "tungsten", tech = "tungsten-steel", tint = {r = 0.50, g = 0.42, b = 0.69},
   washed = 9, melt = 50, casting_input = {type = "fluid", name = "molten-iron", amount = 10}},
  {id = "platinum", tech = "platinum-processing", tint = {r = 0.95, g = 1.00, b = 0.84},
   washed = 9, melt = 50},
  {id = "molybdenum", tech = "molybdenum-processing", tint = {r = 0.38, g = 0.78, b = 0.90},
   washed = 8, melt = 150, wash_input = {type = "item", name = "calcite", amount = 1}}
}

return function(crushing, add_processing, icon_layer, stage, add_filtration)
  local items, recipes = data.raw.item, data.raw.recipe
  local function register(m)
    local id, tech = m.id, m.tech
    local ore, plate = id .. "-ore", id .. "-plate"
    local crushed, enriched = "crushed-" .. ore, "razi-enriched-" .. id
    if not (items[ore] and items[plate] and recipes[plate] and data.raw.technology[tech]) then return end

    -- Keep Crushing Industry's tungsten byproducts, unlock and machine category.
    if not items[crushed] then
      crushing.crush(ore, crushed, m.tint, tech)
      recipes[crushed].auto_recycle = false
      recipes[crushed].allow_productivity = false
    end

    local icon = icon_layer(items["kr-enriched-iron"])
    icon.tint = m.tint
    local concentrate = {
      type = "item", name = enriched, icons = {icon}, subgroup = "raw-material",
      order = "e01[" .. enriched .. "]", stack_size = items[ore].stack_size, weight = items[ore].weight
    }
    local chemical = stage("kr-enriched-iron", enriched)
    chemical.subgroup = recipes["kr-enriched-iron"].subgroup
    chemical.icon = nil
    chemical.icons = {icon, icon_layer(items[ore], {-8, -8})}
    chemical.main_product = enriched
    chemical.order = concentrate.order
    chemical.allow_productivity = false
    chemical.ingredients = {
      {type = "item", name = ore, amount = 9},
      {type = "fluid", name = "sulfuric-acid", amount = 10},
      {type = "fluid", name = "water", amount = 25}
    }
    chemical.results = {
      {type = "item", name = enriched, amount = 6},
      {type = "fluid", name = "kr-dirty-water", amount = 25}
    }
    data:extend({concentrate, chemical})
    crushing.unlock(tech, enriched)
    crushing.enrich(ore, crushed, enriched, tech)
    add_filtration(ore, tech)

    -- Per 100 raw ore: 45 W/Pt plates (below 50 from Linox sintering for W)
    -- or 120 Mo plates (between 100 from casting and 166.7 from sieving).
    local steps = add_processing(id, ore, enriched, plate, nil, m.washed / 5)
    for _, name in ipairs(steps) do
      local recipe = recipes[name]
      recipe.allow_productivity = false
      recipe.surface_conditions = table.deepcopy(recipes[plate].surface_conditions)
      crushing.unlock(tech, name)
    end
    if m.wash_input then
      for _, name in ipairs({"razi-purify-" .. id, "razi-purify-enriched-" .. id}) do
        table.insert(recipes[name].ingredients, table.deepcopy(m.wash_input))
      end
    end
    recipes["razi-arc-purified-" .. id].results[1].amount = m.melt
    if m.casting_input then
      table.insert(recipes["razi-cast-" .. id].ingredients, m.casting_input)
    end
  end
  for _, metal in ipairs(metals) do register(metal) end
end
