-- Merge the solids after EI's original recipes have been balanced. The
-- effluents and melts have different consumers and volume units.
local archive = require("shared.archive")
local ores = archive.ores

local function redirect(rows)
  for _, row in ipairs(rows or {}) do
    if row.type ~= "fluid" and ores[row.name] then row.name = ores[row.name] end
  end
end

local function apply()
  for old, new in pairs(ores) do
    local source, target = data.raw.item[old], data.raw.item[new]
    -- The JSON migration must fit full stacks, including in full chests.
    target.stack_size = math.max(target.stack_size, source.stack_size)
    target.localised_name = {"item-name."..new}
    target.localised_description = {"item-description."..new}
  end
  for name, recipe in pairs(data.raw.recipe) do
    if not archive.hidden[name] then
      redirect(recipe.ingredients)
      redirect(recipe.results)
      if ores[recipe.main_product] then recipe.main_product = ores[recipe.main_product] end
    end
  end
  for _, m in ipairs{"iron","copper"} do
    for _, name in ipairs{"ei-"..m.."-chunk-purifier", "el_purify_"..m,
                          "ei-"..m.."-ingot-pure-smelting", "ei-molten-"..m.."-pure-ore",
                          "el_arc_pure_"..m, "ei-cast-"..m.."-ingot", "el_cast_pure_"..m} do
      local recipe = data.raw.recipe[name]
      recipe.localised_name = {"recipe-name."..name}
      recipe.localised_description = {"recipe-description."..name}
    end
  end
end

return {apply=apply}
