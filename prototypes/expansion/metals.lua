-- Use the final 248k recipes: Razi changes categories and which fluids can
-- receive productivity. Compare smelting yields per item, not per craft.
local function amount(entries, name)
  for _, entry in ipairs(entries) do
    if entry.name == name then
      local quantity = entry.amount or (entry.amount_min + entry.amount_max) / 2
      return (quantity + (entry.extra_count_fraction or 0))
        * (entry.probability or 1) * (entry.independent_probability or 1)
    end
  end
  error("Missing recipe component: " .. name)
end

local function set_yield(product, yield)
  local nearest = math.floor(yield + 0.5)
  if math.abs(yield - nearest) < 1e-9 then yield = nearest end
  product.amount = math.floor(yield)
  product.extra_count_fraction = yield - product.amount
end

local function smelting_yield(recipe_name, input, plate)
  local recipe = data.raw.recipe[recipe_name]
  return amount(recipe.results, plate) / amount(recipe.ingredients, input)
end

local function icon_layer(prototype, shift)
  local layer = prototype.icons and table.deepcopy(prototype.icons[1])
    or {icon = prototype.icon, icon_size = prototype.icon_size or 64}
  layer.scale = (shift and 16 or 32) / (layer.icon_size or 64)
  layer.shift = shift
  return layer
end

require("prototypes.expansion.ei-integration")(icon_layer)

-- All enrichment lines share Krastorio dirty water. Match the low recovery
-- rate of its rare-metal filter and keep each ore behind its own research.
local function add_filtration(ore, technology)
  local recipe = table.deepcopy(data.raw.recipe["kr-filter-rare-metal-ore-from-dirty-water"])
  recipe.name = "razi-filter-" .. ore .. "-from-dirty-water"
  recipe.localised_name = {"recipe-name." .. recipe.name}
  recipe.enabled = false
  recipe.auto_recycle = false
  recipe.allow_productivity = false
  recipe.order = "w013[filter-" .. ore .. "-from-dirty-water]"
  recipe.icon = nil
  local badge = icon_layer(data.raw.item[ore], {0, 4})
  badge.scale = 12.8 / (badge.icon_size or 64)
  recipe.icons = {recipe.icons[1], badge}
  for _, product in ipairs(recipe.results) do
    if product.name == "kr-rare-metal-ore" then product.name = ore end
  end
  data:extend({recipe})
  table.insert(data.raw.technology[technology].effects, {type = "unlock-recipe", recipe = recipe.name})
end

local gold_ore = data.raw.item["gold-ore"]
local gold_plate = data.raw.item["gold-plate"]
local gold_enabled = mods.lignumis and gold_ore and gold_plate
if gold_enabled then
  local icon = icon_layer(data.raw.item["kr-enriched-iron"])
  icon.tint = {r = 1, g = 0.72, b = 0.18}
  local gold = {
    type = "item", name = "razi-enriched-gold", icons = {icon},
    subgroup = "raw-material", order = "e01[enriched-gold]",
    stack_size = gold_ore.stack_size, weight = gold_ore.weight
  }
  local recipe = table.deepcopy(data.raw.recipe["kr-enriched-iron"])
  recipe.name = gold.name
  recipe.localised_name = {"recipe-name." .. gold.name}
  recipe.icon = nil
  recipe.icons = {icon, icon_layer(gold_ore, {-8, -8})}
  recipe.order = gold.order
  recipe.main_product = gold.name
  recipe.auto_recycle = false
  for _, ingredient in ipairs(recipe.ingredients) do
    if ingredient.name == "iron-ore" then ingredient.name = gold_ore.name end
  end
  for _, product in ipairs(recipe.results) do
    if product.name == "kr-enriched-iron" then product.name = gold.name end
  end
  data:extend({gold, recipe})
  add_filtration(gold_ore.name, "kr-enriched-ores")
  table.insert(data.raw.technology["kr-enriched-ores"].effects, {type = "unlock-recipe", recipe = recipe.name})
end

local crushing
if data.raw.recipe["crushed-iron-ore"] then
  crushing = require("prototypes.expansion.crushed-enrichment")
end

-- Keep recipes on the electronics tab even when the product comes from another mod.
local electronics_subgroup = data.raw.fluid.el_arc_pure_iron.subgroup

local function stage(source, name)
  local recipe = table.deepcopy(data.raw.recipe[source])
  recipe.subgroup = electronics_subgroup
  recipe.name = name
  recipe.localised_name = {"recipe-name." .. name}
  recipe.enabled = false
  recipe.auto_recycle = false
  return recipe
end

local function purifier_icons(recipe, material)
  -- The source recipe supplies the water drop for this purifier tier.
  return {recipe.icons[1], icon_layer(material, {-8, -8})}
end

local function add_variant(source, name, ore, enriched, purified, multiplier, acidic)
  local recipe = stage(source, name)
  for _, ingredient in ipairs(recipe.ingredients) do
    if ingredient.name == ore then ingredient.name = enriched end
  end
  for _, product in ipairs(recipe.results) do
    if product.name == purified then
      local yield = product.amount * multiplier
      set_yield(product, yield)
    else
      -- The smelting bonus applies to the purified metal only.
      product.ignored_by_productivity = product.amount
    end
  end
  recipe.icons = purifier_icons(recipe, data.raw.item[enriched])
  if acidic then
    table.insert(recipe.icons, icon_layer(data.raw.fluid.fi_strong_acid, {8, 8}))
  end
  data:extend({recipe})
end

-- Build in 248k units first. The shared-fluid pass rescales compatible
-- melts after all of the recipes and their unlocks have been registered.
local native_melt_icons = {lead = "fu_arc_pure_lead", titanium = "fi_arc_titan", gold = "fi_arc_gold"}

local function add_casting(id, output, arc)
  local molten = "razi-arc-" .. id
  local fluid = table.deepcopy(data.raw.fluid.el_arc_pure_iron)
  fluid.name = molten
  fluid.localised_name = {"fluid-name." .. molten}
  local native_icon = native_melt_icons[id]
  if native_icon then
    fluid.icons = {icon_layer(data.raw.fluid[native_icon])}
  else
    fluid.icons = {
      icon_layer(data.raw.fluid.el_kerosene),
      {icon = "__razi-expansion-resonance__/graphics/badges/" .. id .. ".png", icon_size = 64, scale = 0.5}
    }
  end
  fluid.icon = nil
  fluid.auto_barrel = false
  data:extend({fluid})
  arc.results[1].name = molten
  arc.main_product = molten
  arc.icons = table.deepcopy(fluid.icons)
  local casting = stage("el_cast_pure_iron", "razi-cast-" .. id)
  casting.ingredients[1].name = molten
  casting.results[1].name = output
  casting.main_product = output
  data:extend({casting})
  return casting
end

local function add_processing(id, ore, enriched, output, unlock_recipe, multiplier)
  local input = data.raw.item[ore]
  local concentrate = data.raw.item[enriched]
  local purified = "razi-purified-" .. id
  local purified_icons = {icon_layer(data.raw.item.el_pure_iron), icon_layer(input, {-8, 8})}
  data:extend({{
    type = "item", name = purified, icons = purified_icons,
    subgroup = electronics_subgroup, order = (input.order or "") .. "-z[purified]",
    stack_size = input.stack_size, weight = input.weight
  }})

  local function wash(material, name, factor)
    local recipe = stage("el_purify_iron", name)
    for _, ingredient in ipairs(recipe.ingredients) do
      if ingredient.name == "iron-ore" then ingredient.name = material.name end
    end
    for _, product in ipairs(recipe.results) do
      if product.name == "el_pure_iron" then
        product.name = purified
        set_yield(product, product.amount * factor)
      end
    end
    recipe.main_product = purified
    recipe.icons = purifier_icons(recipe, material)
    data:extend({recipe})
    return name
  end

  local raw_wash = wash(input, "razi-purify-" .. id, 1)
  -- Crushing and enrichment give 100 tin or 69.44 lead concentrate per
  -- 100 raw ore. Recover 9 per 10 to reward both full chains (180 / 125).
  if id == "tin" or id == "lead" then multiplier = 9 / 5 end
  local enriched_wash = wash(concentrate, "razi-purify-enriched-" .. id, multiplier)
  local arc = stage("el_arc_pure_iron", "razi-arc-purified-" .. id)
  arc.ingredients[1].name = purified
  local casting
  if id == "zircon" then
    -- Calcination yields the existing ceramic. Keep the oxide as a solid.
    arc.results = {{type = "item", name = output, amount = 4}}
    arc.main_product = output
    arc.icons = {icon_layer(data.raw.item[output]), icon_layer(input, {-8, -8})}
  else
    -- One purified titanium makes one plate, before the 2:1 248k conversion.
    if id == "titanium" then arc.results[1].amount = 100 end
    casting = add_casting(id, output, arc)
    if id == "tin" or id == "lead" or id == "titanium" then
      arc.allow_productivity, arc.maximum_productivity = false, 0
      casting.allow_productivity, casting.maximum_productivity = false, 0
    end
  end
  data:extend({arc})

  -- Off-world chains unlock together with their planet's metal processing.
  if not unlock_recipe then return {raw_wash, enriched_wash, arc.name, casting.name} end

  for _, tech in pairs(data.raw.technology) do
    local effects = tech.effects or {}
    for i = 1, #effects do
      local effect = effects[i]
      if effect.type == "unlock-recipe" then
        local function unlock(name)
          table.insert(effects, {type = "unlock-recipe", recipe = name})
        end
        if effect.recipe == unlock_recipe then
          unlock(raw_wash)
          unlock(enriched_wash)
        elseif effect.recipe == "el_arc_pure_iron" then
          unlock(arc.name)
        elseif casting and effect.recipe == "el_cast_pure_iron" then
          unlock(casting.name)
        end
      elseif effect.type == "change-recipe-productivity" and effect.recipe == unlock_recipe then
        table.insert(effects, {type = effect.type, recipe = enriched_wash, change = effect.change})
      end
    end
  end
end

if crushing then
  require("prototypes.expansion.advanced-metals")(crushing, add_processing, icon_layer, stage, add_filtration)
end

local function add_mineral(id, ore, enriched, output, raw_smelting, enriched_smelting)
  if not data.raw.recipe[raw_smelting] or not data.raw.recipe[enriched_smelting] then return end
  local multiplier = smelting_yield(enriched_smelting, enriched, output)
    / smelting_yield(raw_smelting, ore, output)
  add_processing(id, ore, enriched, output, enriched_smelting, multiplier)
end

-- One-way conversions unlock with the destination metal. Never generate a reverse recipe.
local function add_remelting(id, input, count, output, technologies)
  local source, target = data.raw.item[input], data.raw.item[output]
  if not source or not target then return end
  local name = "razi-remelt-" .. id
  local unlocked = false
  for _, key in ipairs(technologies) do
    local tech = data.raw.technology[key]
    if tech then
      tech.effects = tech.effects or {}
      table.insert(tech.effects, {type = "unlock-recipe", recipe = name})
      unlocked = true
    end
  end
  if not unlocked then return end
  local cast = stage("fi_gold", name)
  cast.ingredients = {{type = "item", name = input, amount = count}}
  cast.results = {{type = "item", name = output, amount = 1}}
  cast.main_product = output
  cast.icon = nil
  cast.icons = {icon_layer(target), icon_layer(source, {-8, -8})}
  cast.allow_productivity = false
  cast.allow_decomposition = false
  cast.order = "z[" .. id .. "]"
  data:extend({cast})
end

if gold_enabled then
  -- Lignumis has no enriched gold smelting recipe. Match the K2 iron enrichment bonus.
  local bonus = smelting_yield("kr-iron-plate-from-enriched-iron", "kr-enriched-iron", "iron-plate")
    / smelting_yield("iron-plate", "iron-ore", "iron-plate")
  add_processing("gold", gold_ore.name, "razi-enriched-gold", gold_plate.name, "razi-enriched-gold", bonus)
  add_remelting("gold-plates", "gold-plate", 2, "fi_gold", {"fi_caster_tech"})
end

add_remelting("titanium-plates", "titanium-plate", 2, "fi_titan", {"fi_caster_tech"})
-- Early stone processing produces cast aluminum, while ordinary lead plates are
-- available long before the fusion-stage acid route to cast lead.
add_remelting("cast-aluminum", "el_aluminum", 2, "aluminum-plate", {"muluna-alumina-processing"})
add_remelting("lead-plates", "lead-plate", 2, "fu_lead", {"fu_lead_tech"})
-- One batch from 100 enriched water yields four cast units. Preserve either
-- route to the rarer mineral, via Moshine mining or Ferrum separation.
add_remelting("cast-neodymium", "fi_neodym", 4, "neodymium",
  {"moshine-tech-magnet", "ferrum-advanced-rare-earth-processing"})

add_mineral("lead", "lead-ore", "enriched-lead", "lead-plate", "lead-plate", "enriched-lead-plate")
add_mineral("tin", "tin-ore", "enriched-tin", "tin-plate", "tin-plate", "enriched-tin-plate")
add_mineral("titanium", "titanium-ore", "enriched-titanium", "titanium-plate", "titanium-plate", "enriched-titanium-plate")
add_mineral("rare-metals", "kr-rare-metal-ore", "kr-enriched-rare-metals", "kr-rare-metals", "kr-rare-metals", "kr-rare-metals-from-enriched-rare-metals")
add_mineral("zircon", "zircon", "enriched-zircon", "zirconia", "zirconia", "enriched-zirconia-smelting")

-- Sponge has already been chemically reduced. Use the ordinary sponge recipe's
-- plate yield, expressed in the same fluid units per plate as other 248k casts.
local sponge = data.raw.item["zirconium-sponge"]
local zirconium_plate = data.raw.recipe["zirconium-plate"]
if sponge and zirconium_plate then
  local arc = stage("el_arc_pure_iron", "razi-arc-zirconium-sponge")
  local casting = add_casting("zirconium", "zirconium-plate", arc)
  arc.ingredients = table.deepcopy(zirconium_plate.ingredients)
  local plates = amount(zirconium_plate.results, "zirconium-plate")
  arc.results[1].amount = plates * amount(casting.ingredients, arc.main_product)
    / amount(casting.results, "zirconium-plate")
  data:extend({arc})
  for _, technology in pairs(data.raw.technology) do
    local effects = technology.effects or {}
    for i = 1, #effects do
      local effect = effects[i]
      if effect.type == "unlock-recipe" then
        if effect.recipe == "el_arc_pure_iron" then
          table.insert(effects, {type = "unlock-recipe", recipe = arc.name})
        elseif effect.recipe == "el_cast_pure_iron" then
          table.insert(effects, {type = "unlock-recipe", recipe = casting.name})
        end
      end
    end
  end
end

for _, metal in ipairs({"iron", "copper"}) do
  local ore, plate = metal .. "-ore", metal .. "-plate"
  local enriched, purified = "kr-enriched-" .. metal, "el_pure_" .. metal
  local enriched_smelting = "kr-" .. metal .. "-plate-from-enriched-" .. metal
  local multiplier = smelting_yield(enriched_smelting, enriched, plate) / smelting_yield(plate, ore, plate)
  local basic = "razi-purify-enriched-" .. metal
  local advanced = basic .. "-acid"
  local advanced_source = "fi_purify_" .. metal

  add_variant("el_purify_" .. metal, basic, ore, enriched, purified, multiplier, false)
  add_variant(advanced_source, advanced, ore, enriched, purified, multiplier, true)
  table.insert(data.raw.technology["kr-enriched-ores"].effects, {type = "unlock-recipe", recipe = basic})

  for _, tech in pairs(data.raw.technology) do
    local effects = tech.effects or {}
    for i = 1, #effects do
      local effect = effects[i]
      if effect.type == "unlock-recipe" and effect.recipe == advanced_source then
        table.insert(effects, {type = "unlock-recipe", recipe = advanced})
      elseif effect.type == "change-recipe-productivity" and effect.recipe == enriched_smelting then
        table.insert(effects, {type = effect.type, recipe = basic, change = effect.change})
        table.insert(effects, {type = effect.type, recipe = advanced, change = effect.change})
      end
    end
  end
end
