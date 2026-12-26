local archive = require("shared.archive")

local function conceal(p)
  p.hidden = true
  p.hidden_in_factoriopedia = true
end

local function retire(recipe)
  conceal(recipe)
  recipe.enabled = false
  recipe.hide_from_player_crafting = true
  recipe.allow_as_intermediate = false
  recipe.allow_decomposition = false
  recipe.auto_recycle = false
end

-- Quality can generate recyclers before final fixes, using the old formula.
-- Drop archived returns while keeping legitimate by-products, and never
-- decompose proof items into materials from a different progression tier.
local revised = {
  ["ei-matter-stabilizer"]="ei-matter-stabilizer",
  ["ei-steel-blend"]="ei-steel-blend",
  ["ei-pure-crushed-neodym"]="ei-pure-crushed-neodym"
}
local common_ores = {}
for _, item in pairs(archive.ores) do common_ores[item] = true end

local function fix_recycling(recipe, item)
  if revised[item] then
    -- Quality generated these before the new bills were applied. Refund
    -- 25% of dry inputs per unit of product, excluding fluid by-products.
    local source = data.raw.recipe[revised[item]]
    local batch
    for _, product in ipairs(source.results) do
      if product.name == item then batch = product.amount end
    end
    assert(batch and batch > 0, "Invalid recycling source for " .. item)
    local returns = {}
    for _, ingredient in ipairs(source.ingredients) do
      if ingredient.type == "item" then
        local amount = ingredient.amount / (4 * batch)
        returns[#returns+1] = {type="item", name=ingredient.name, always_fresh=true,
                              amount=math.floor(amount), extra_count_fraction=amount % 1}
      end
    end
    recipe.results, recipe.main_product = returns, nil
    recipe.energy_required = source.energy_required / (16 * batch)
    recipe.allow_productivity, recipe.maximum_productivity = false, 0
    return
  end
  -- A mixed stack may come from stone, morphium or enriched ore.
  -- Refunding raw ore would feed productivity back into crushing.
  if archive.proofs[item] or common_ores[item] then
    -- Use the recycler's normal self-return format and accounting.
    if common_ores[item] then
      for _, input in ipairs(recipe.ingredients) do
        if input.name == item then input.ignored_by_stats = 1 end
      end
    end
    recipe.results = {{
      type = "item", name = item, amount = 1,
      independent_probability = 0.25, ignored_by_stats = 1
    }}
    recipe.main_product = nil
    recipe.allow_productivity = false
    recipe.maximum_productivity = 0
    if archive.proofs[item] then recipe.allow_quality = false end
    return
  end
  local results = recipe.results or {}
  for i = #results, 1, -1 do
    if archive.locked[results[i].name] and results[i].name ~= item then
      if recipe.main_product == results[i].name then recipe.main_product = "" end
      table.remove(results, i)
    end
  end
end

local function apply()
  -- Keep the original item and entity types, stack sizes and inventories.
  for name in pairs(archive.locked) do
    for kind in pairs(defines.prototypes.item) do
      local item = data.raw[kind] and data.raw[kind][name]
      if item then conceal(item) end
    end
  end
  -- Factorio requires visible mining products on BOTH ends of next_upgrade.
  -- Derived variants (e.g. Panglia) can also drop the old base item.
  local function archived(entity)
    if archive.locked[entity.name] then return true end
    local mining = entity.minable or {}
    if archive.locked[mining.result] then return true end
    for _, result in pairs(mining.results or {}) do
      if archive.locked[result.name] then return true end
    end
    return false
  end
  for kind in pairs(defines.prototypes.entity) do
    for _, entity in pairs(data.raw[kind] or {}) do
      local target = entity.next_upgrade
      local old = archived(entity)
      if old then conceal(entity) end
      if target and (old or archive.locked[target]
          or (data.raw[kind][target] and archived(data.raw[kind][target]))) then
        entity.next_upgrade = nil
      end
    end
  end
  local retired, used = {}, {}
  for _, tech in pairs(data.raw.technology) do
    for _, row in ipairs(tech.unit and tech.unit.ingredients or {}) do
      used[row.name or row[1]] = true
    end
  end
  local unused = {}
  for id in pairs(archive.unused_inputs) do
    local item = data.raw.item[id] or data.raw.tool[id]
    local recipe = data.raw.recipe[id]
    if item and item.hidden and recipe and recipe.hidden and not used[id] then
      unused[id] = true
      item.hidden_in_factoriopedia = true
      recipe.hidden_in_factoriopedia = true
      for _, prefix in ipairs{"upcycling-", "ufp_matterantimatter_"} do
        retired[prefix..id] = true
      end
    end
  end
  for name, recipe in pairs(data.raw.recipe) do
    if retired[name] or archive.is_hidden(name, recipe) then
      retire(recipe)
      retired[name] = true
    else
      local item = name:match("^(.*)%-recycling$")
      if item then fix_recycling(recipe, item) end
    end
  end
  for name, tech in pairs(data.raw.technology) do
    local effects = tech.effects or {}
    for i = #effects, 1, -1 do
      local effect = effects[i]
      if (effect.type == "unlock-recipe" or effect.type == "change-recipe-productivity")
          and retired[effect.recipe] then
        table.remove(effects, i)
      end
    end
    if archive.leaves[name] and #effects == 0 then
      tech.hidden, tech.enabled = true, false
    end
    -- Factorio validates a compatible laboratory even for disabled nodes.
    -- Keep their IDs for saved research, trimming only obsolete ingredients.
    if tech.unit and tech.unit.ingredients and (tech.hidden or tech.enabled == false) then
      local packs = tech.unit.ingredients or {}
      local original_size = #packs
      for i = #packs, 1, -1 do
        if archive.retired[packs[i].name or packs[i][1]] then table.remove(packs, i) end
      end
      if original_size > 0 and #packs == 0 then tech.unit.ingredients = {{"automation-science-pack", 1}} end
    end
  end
  if settings.startup["rxr-prepare-labs"].value then return end
  for _, lab in pairs(data.raw.lab) do
    for i = #lab.inputs, 1, -1 do
      local id = lab.inputs[i]
      if archive.retired[id] or unused[id] then table.remove(lab.inputs, i) end
    end
  end
end

return {apply = apply}
