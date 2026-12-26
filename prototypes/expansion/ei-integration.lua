-- Preserve prototype IDs for installed machines, old inventories and blueprints.
return function(icon_layer)
  local items, recipes, techs = data.raw.item, data.raw.recipe, data.raw.technology
  local function label(prototype, key)
    if prototype then prototype.localised_name = {"razi-ei." .. key} end
  end
  local function register(recipe, tech, input, output)
    recipe.enabled = false
    recipe.allow_productivity = false
    recipe.allow_decomposition = false
    recipe.auto_recycle = false
    recipe.allow_as_intermediate = false
    recipe.icon = nil
    recipe.icons = {icon_layer(items[output]), icon_layer(items[input], {-8, -8})}
    recipe.localised_name = {"recipe-name." .. recipe.name}
    data:extend({recipe})
    table.insert(techs[tech].effects, {type = "unlock-recipe", recipe = recipe.name})
  end

  local function convert(id, tech, input, count, output, amount, category, seconds)
    if not (items[input] and items[output] and techs[tech]) then return end
    register({
      type = "recipe", name = "razi-" .. id, categories = {category},
      subgroup = items[output].subgroup, order = (items[output].order or "") .. "-z[" .. id .. "]",
      energy_required = seconds, main_product = output,
      ingredients = {{type = "item", name = input, amount = count}},
      results = {{type = "item", name = output, amount = amount}}
    }, tech, input, output)
  end

  -- The 3 MJ intermediate is distinct from finished 10 MJ Krastorio coke.
  for _, name in ipairs({"ei-coke", "ei-crushed-coke", "ei-coke-pellets"}) do
    label(items[name], name)
    label(recipes[name], name)
    if items[name] then items[name].localised_description = {"razi-ei." .. name .. "-description"} end
  end
  for _, name in ipairs({"ei-coke-charcoal", "ei-coke-advanced_coal", "ei-coke-advanced_charcoal"}) do
    label(recipes[name], name)
  end
  local function describe(prototype, key)
    if prototype then prototype.localised_description = {"razi-ei." .. key .. "-description"} end
  end
  for _, name in ipairs({"ei-coke-processing", "ei-advanced-coke-processing"}) do
    label(techs[name], name)
    describe(techs[name], name)
  end
  describe(data.raw.furnace["ei-coke-furnace"], "ei-coke-furnace")
  describe(items["ei-coke-furnace"], "ei-coke-furnace")
  describe(items["ei-steel-blend"], "ei-steel-blend")
  describe(recipes["ei-destill-lube"], "ei-destill-lube")
  describe(recipes["ei-plastic-crushed-coke"], "ei-plastic-crushed-coke")
  convert("refine-coke", "ei-coke-processing", "ei-coke", 4, "kr-coke", 1, "chemistry", 4)

  local function substitute(entries, old, new)
    for _, entry in ipairs(entries or {}) do
      if entry.type ~= "fluid" and entry.name == old then entry.name = new end
    end
  end
  local function change_product(recipe, old, new)
    substitute(recipe.results, old, new)
    if recipe.main_product == old then recipe.main_product = new end
  end
  -- Razi 3.7 merges these materials itself. Never recreate retired items.
  local function available(name)
    return items[name] and not items[name].hidden
  end
  if available("ei-sand") and items["kr-sand"] then
    for name, recipe in pairs(recipes) do
      -- Exclude the old item's disposal recipes, but update returned materials.
      if name:sub(1, 3) == "ei-" and not name:match("^ei%-sand%-recycling")
          and not name:match("^ei%-sand%-macerating") and not name:match("^ei%-sand%-arcane") then
        substitute(recipe.ingredients, "ei-sand", "kr-sand")
        change_product(recipe, "ei-sand", "kr-sand")
      end
    end
    label(items["ei-sand"], "legacy-sand")
    label(recipes["ei-sand"], "sand")
    convert("reuse-sand", "ei-glass", "ei-sand", 1, "kr-sand", 1, "crafting", 0.25)
    -- Furnaces auto-select by input. Keep the KR furnace recipe unambiguous.
    if available("ei-glass") and recipes["ei-glass"] and not recipes["ei-glass"].hidden then
      recipes["ei-glass"].categories = {"advanced-crafting"}
      label(recipes["ei-glass"], "industrial-glass")
    end
  end
  -- One sand gives two EI glass via arc melting, but only half a KR glass.
  if available("ei-glass") and recipes["ei-glass"] and not recipes["ei-glass"].hidden then
    convert("glass-from-industrial", "ei-glass", "ei-glass", 4, "kr-glass", 1, "advanced-crafting", 2)
    convert("industrial-from-glass", "ei-glass", "kr-glass", 1, "ei-glass", 2, "advanced-crafting", 2)
  end

  -- Keep the EI hydrogen requirement and its high-purity silicon research.
  if items["kr-silicon"] and recipes["ei-silicon"] and techs["ei-silicon"] then
    local silicon = table.deepcopy(recipes["ei-silicon"])
    silicon.name = "razi-amorphous-silicon"
    for i, ingredient in ipairs(silicon.ingredients) do
      if ingredient.name == "ei-molten-glass" then
        silicon.ingredients[i] = {type = "item", name = "kr-silicon", amount = 1}
        register(silicon, "ei-silicon", "kr-silicon", "ei-silicon")
        break
      end
    end
  end

  local machines = data.raw["assembling-machine"]
  local old, new = "ei-burner-assembler", "burner-assembling-machine"
  local function covers(a, b)
    local categories = {}
    for _, c in pairs(a.crafting_categories) do categories[c] = true end
    for _, c in pairs(b.crafting_categories) do if not categories[c] then return false end end
    return true
  end
  if available(old) and items[new] and recipes[old] and not recipes[old].hidden and machines[old] and machines[new]
      and covers(machines[new], machines[old]) then
    change_product(recipes[old], old, new)
    recipes[old].auto_recycle = false
    recipes[old].icon = nil
    recipes[old].icons = {icon_layer(items[new]), icon_layer(items["stone-furnace"], {-8, -8})}
    label(recipes[old], "burner-assembly")
    label(items[old], "legacy-assembler")
    label(machines[old], "legacy-assembler")
    convert("reuse-assembler", old, old, 1, new, 1, "crafting", 1)
  end

  -- Keep the destination recipe's research, count, fluids and other ingredients.
  local function upgrade(target, original, alternate, suffix)
    if not (items[alternate] and items[target] and recipes[target]) then return end
    local recipe = table.deepcopy(recipes[target])
    recipe.name = "razi-upgrade-" .. target .. (suffix or "")
    for _, ingredient in ipairs(recipe.ingredients) do
      if ingredient.name == original then
        ingredient.name = alternate
        local registered = false
        for tech, prototype in pairs(techs) do
          for _, effect in ipairs(prototype.effects or {}) do
            if effect.type == "unlock-recipe" and effect.recipe == target then
              if registered then
                table.insert(prototype.effects, {type = "unlock-recipe", recipe = recipe.name})
              else
                register(recipe, tech, alternate, target)
                registered = true
              end
              break
            end
          end
        end
        return
      end
    end
  end

  -- Retain legacy prototypes and inventory sizes for existing maps. Do not
  -- turn a full 1000-slot warehouse into a 500-slot warehouse on load.
  local retired = {}
  local function retire(name, kind)
    if not items[name] then return end
    retired[name] = true
    local function hide(prototype)
      if not prototype then return end
      prototype.hidden = true
      prototype.hidden_in_factoriopedia = true
    end
    hide(items[name])
    hide(data.raw[kind][name])
    local recipe = recipes[name]
    if recipe then
      hide(recipe)
      recipe.enabled = false
      recipe.hide_from_player_crafting = true
      recipe.allow_as_intermediate = false
    end
  end
  for _, tier in ipairs({"", "fast-", "express-", "neo-"}) do
    retire("ei-" .. tier .. "loader", "loader-1x1")
  end
  for _, size in ipairs({"1x1", "2x2", "6x6"}) do
    local name = "ei-" .. size .. "-container"
    retire(name, "container")
    retire(name .. "-filter", "container")
    for _, color in ipairs({"red", "pink", "yellow", "blue", "green"}) do
      retire(name .. "-" .. color, "logistic-container")
    end
  end
  -- Keep the original fluid boxes, capacities and connections in old saves.
  for _, name in ipairs({"ei-tank-1", "ei-tank-2", "ei-tank-3", "ei-insulated-tank"}) do
    retire(name, "storage-tank")
  end
  local insulated = recipes["ei-insulated-tank"]
  if insulated then
    -- Build the insulation directly into the equipment at the same material cost.
    for _, name in ipairs({"ei-void-engine", "ei-plasma-heater", "ei-neutron-collector"}) do
      local recipe = recipes[name]
      local parts = recipe and recipe.ingredients or {}
      for i, part in ipairs(parts) do
        if part.name == insulated.name then
          table.remove(parts, i)
          for _, material in ipairs(insulated.ingredients) do
            local copy = table.deepcopy(material)
            copy.amount = copy.amount * part.amount
            table.insert(parts, copy)
          end
          recipe.energy_required = (recipe.energy_required or 0.5)
            + part.amount * (insulated.energy_required or 0.5)
          break
        end
      end
    end
  end
  -- Factorio requires a visible placement item for every upgrade target.
  for _, kind in ipairs({"loader-1x1", "container", "logistic-container", "storage-tank"}) do
    for _, entity in pairs(data.raw[kind]) do
      if retired[entity.next_upgrade] then entity.next_upgrade = nil end
    end
  end
  -- Keep EI's chapter gates and unrelated unlocks, including the neo belts.
  for _, tech in pairs(techs) do
    local effects = tech.effects or {}
    for i = #effects, 1, -1 do
      if effects[i].type == "unlock-recipe" and retired[effects[i].recipe] then
        table.remove(effects, i)
      end
    end
  end
  -- The three tank-only technologies form a side branch. Leave ei-cooler
  -- and the steam-age technology for the standard storage tank untouched.
  local tank_techs = {}
  for _, name in ipairs({"ei-tank-column", "ei-tank-sphere", "ei-tank-silo"}) do
    local tech = techs[name]
    if tech and #(tech.effects or {}) == 0 then
      tank_techs[name] = true
      tech.hidden = true
      tech.enabled = false
    end
  end
  for _, tech in pairs(techs) do
    local prereqs = tech.prerequisites or {}
    for i = #prereqs, 1, -1 do
      if tank_techs[prereqs[i]] then table.remove(prereqs, i) end
    end
  end

  -- Placed steam machines retain their pipe layout. Reuse them when upgrading.
  upgrade("electric-mining-drill", "burner-mining-drill", "ei-steam-miner")
  upgrade("assembling-machine-1", "burner-assembling-machine", "ei-steam-assembler", "-ei")
  upgrade("assembling-machine-1", "burner-assembling-machine", "steam-assembling-machine", "-lignumis")
  upgrade("ei-steam-inserter", "burner-inserter", "steam-inserter")
  upgrade("ei-steam-long-inserter", "burner-inserter", "steam-long-handed-inserter")
  for _, name in ipairs({"ei-steam-miner", "ei-steam-assembler", "ei-steam-crusher",
      "ei-steam-inserter", "ei-steam-long-inserter", "ei-steam-oil-pumpjack"}) do
    if items[name] then
      label(items[name], name)
      label(recipes[name], name)
      for _, kind in ipairs({"mining-drill", "assembling-machine", "inserter"}) do
        label(data.raw[kind][name], name)
      end
    end
  end
end
