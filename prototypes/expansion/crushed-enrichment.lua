local recipes = data.raw.recipe
local items = data.raw.item

local function unlock(technology, recipe)
  local effects = data.raw.technology[technology].effects
  for _, effect in ipairs(effects) do
    if effect.type == "unlock-recipe" and effect.recipe == recipe then return end
  end
  table.insert(effects, {type = "unlock-recipe", recipe = recipe})
end

-- Use the iron recipe's yield, processing time and ore return, including startup tweaks.
local function add_crushing(ore, crushed, tint, technology)
  local input = items[ore]
  local item = table.deepcopy(items["crushed-iron-ore"])
  item.name = crushed
  item.localised_name = {"item-name." .. crushed}
  item.order = (input.order or "") .. "-c[crushed]"
  item.pictures = nil
  item.icons = {{icon = item.icon, icon_size = item.icon_size or 64, tint = tint}}
  item.icon = nil

  local recipe = table.deepcopy(recipes["crushed-iron-ore"])
  recipe.name = crushed
  recipe.localised_name = {"recipe-name." .. crushed}
  local layer = input.icons and table.deepcopy(input.icons[1]) or {icon = input.icon, icon_size = input.icon_size or 64}
  layer.scale, layer.shift = 26 / (layer.icon_size or 64), {0, -3}
  recipe.icons = {
    layer,
    {icon = "__crushing-industry__/graphics/icons/generic-crushing.png"}
  }
  recipe.main_product = crushed
  recipe.ingredients = {{type = "item", name = ore, amount = 1}}
  for _, product in ipairs(recipe.results) do
    if product.name == "crushed-iron-ore" then product.name = crushed end
    if product.name == "iron-ore" then product.name = ore end
  end
  data:extend({item, recipe})
  unlock(technology or "ore-crushing", crushed)
end

local function add_enrichment(ore, crushed, enriched, technology)
  local source = recipes[enriched]
  if not source or not items[crushed] then return end
  local recipe = table.deepcopy(source)
  recipe.name = "razi-enrich-" .. crushed
  recipe.localised_name = {"recipe-name." .. recipe.name}
  recipe.enabled = false
  recipe.auto_recycle = false
  for _, ingredient in ipairs(recipe.ingredients) do
    if ingredient.name == ore then ingredient.name = crushed end
  end
  local result, input = items[enriched], items[crushed]
  local badge = input.icons and table.deepcopy(input.icons[1]) or {icon = input.icon, icon_size = input.icon_size or 64}
  badge.scale = 14 / (badge.icon_size or 64)
  badge.shift = {-8, -8}
  recipe.icon = nil
  local primary = result.icons and table.deepcopy(result.icons[1]) or {icon = result.icon, icon_size = result.icon_size or 64}
  recipe.icons = {primary, badge}
  data:extend({recipe})
  unlock(technology, recipe.name)
end

if recipes["enriched-titanium"] and recipes["crushed-titanium-ore"] then
  local titanium = recipes["crushed-titanium-ore"]
  local categories = titanium.categories
  local has_basic = false
  for _, category in ipairs(categories) do
    if category == "basic-crushing" then has_basic = true end
  end
  if not has_basic then table.insert(categories, "basic-crushing") end
  unlock("enriched-titanium", titanium.name)
end

if recipes["enriched-zircon"] and not items["crushed-zircon"] then
  add_crushing("zircon", "crushed-zircon", {r = 1, g = 0.38, b = 0.56})
end
if recipes["kr-enriched-rare-metals"] and not items["crushed-kr-rare-metal-ore"] then
  add_crushing("kr-rare-metal-ore", "crushed-kr-rare-metal-ore", {r = 0.79, g = 0.86, b = 0.33})
end

add_enrichment("gold-ore", "crushed-gold-ore", "razi-enriched-gold", "kr-enriched-ores")
add_enrichment("lead-ore", "crushed-lead-ore", "enriched-lead", "kr-enriched-ores")
add_enrichment("tin-ore", "crushed-tin-ore", "enriched-tin", "kr-enriched-ores")
add_enrichment("titanium-ore", "crushed-titanium-ore", "enriched-titanium", "enriched-titanium")
add_enrichment("zircon", "crushed-zircon", "enriched-zircon", "kr-enriched-ores")
add_enrichment("kr-rare-metal-ore", "crushed-kr-rare-metal-ore", "kr-enriched-rare-metals", "kr-enriched-ores")

return {crush = add_crushing, enrich = add_enrichment, unlock = unlock}
