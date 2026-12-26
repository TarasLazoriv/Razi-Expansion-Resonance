-- Apply the economic changes after Razi has reconciled EI, 248k and K2.
-- Keep the actual products, probabilities and fluid port assignments from that pass.
local M = {}

local W = "ei-electricity-age-tech"
local G = "ei-alien-computer-age-tech"
local Q = "ei-quantum-age-tech"
local H = "ei-black-hole-exotic-age-tech"

local function protect(name)
  local recipe = assert(data.raw.recipe[name], "[Resonance] Missing recipe " .. name)
  -- Cover both productivity modules and built-in productivity.
  recipe.allow_productivity = false
  recipe.maximum_productivity = 0
  return recipe
end

-- Look up ingredients and products by name rather than relying on the order
-- in which compatibility patches append or sort them.
local function amounts(recipe, field, wanted)
  local rows = table.deepcopy(recipe[field])
  for _, row in ipairs(rows) do
    local amount = wanted[row.name]
    assert(amount and row.amount and not row.amount_min and not row.amount_max,
      "[Resonance] Unexpected " .. field .. " in " .. recipe.name .. " (" .. row.name .. ")")
    row.amount = amount
    wanted[row.name] = nil
  end
  local missing = next(wanted)
  if missing then
    error("[Resonance] " .. recipe.name .. " missing " .. field .. " entry " .. missing)
  end
  recipe[field] = rows
end

local function balance(name, seconds, ingredients, results)
  local recipe = protect(name)
  if seconds then recipe.energy_required = seconds end
  if ingredients then amounts(recipe, "ingredients", ingredients) end
  if results then amounts(recipe, "results", results) end
  return recipe
end

local function item(name, amount)
  return {type = "item", name = name, amount = amount}
end

local function metallurgy()
  for _, metal in ipairs({"iron", "copper"}) do
    local pure = "ei-pure-" .. metal
    local molten = "ei-molten-" .. metal
    balance("ei-" .. metal .. "-chunk-purifier", 2,
      {[metal .. "-ore"] = 10, water = 10}, {[pure] = 5, ["ei-dirty-water"] = 10})
    -- Keep 3.2 s per plate. Washing now pays off before arc casting:
    -- 100 ore yields 50 plain, 75 washed, or 100 arc-cast plates.
    balance("ei-" .. metal .. "-ingot-pure-smelting", 9.6, {[pure] = 2}, {[metal .. "-plate"] = 3})
    balance(molten .. "-pure-ore", 0.25, {[pure] = 1}, {[molten] = 20})
    -- A plate must return less than a plate even with pickling and +100%.
    local remelt = balance(molten .. "-plate", nil, {[metal.."-plate"] = 1}, {[molten] = 3})
    local p = remelt.results[1]
    p.ignored_by_stats, p.ignored_by_productivity = p.amount, p.amount
    for _, prefix in ipairs{"casting-", "casting-pickled-"} do
      local suffixes = metal == "iron" and {"","-gear-wheel","-stick"} or {"","-cable"}
      for _, suffix in ipairs(suffixes) do
        local cast = data.raw.recipe[prefix..metal..suffix]
        cast.maximum_productivity = math.min(cast.maximum_productivity or 1, 1)
      end
    end
    -- Either washer feeds either arc furnace recipe. Keep upstream
    -- crushing/enrichment bonuses, then make the yield source-independent.
    for _, name in ipairs{"el_purify_"..metal, "fi_purify_"..metal,
                          "razi-purify-enriched-"..metal, "razi-purify-enriched-"..metal.."-acid",
                          "ei-"..metal.."-extraction", "el_arc_pure_"..metal, "el_cast_pure_"..metal} do
      protect(name)
    end
  end

  -- Razi halves the ordinary gear cost to 5 but leaves pickling at 7.5.
  -- Match the 25% saving on cable and plates, keeping the HCl cost.
  amounts(data.raw.recipe["casting-pickled-iron-gear-wheel"], "ingredients",
    {["molten-iron"] = 3.75, ["kr-hydrogen-chloride"] = 5})

  -- Allow the downstream foundry bonus once. Neither the arc furnace
  -- nor the fast 248k caster can multiply the same metal a second time.
  for _, metal in ipairs{"gold","tin","molybdenum","platinum"} do
    protect("razi-arc-purified-"..metal)
    protect("razi-cast-"..metal)
  end

  for _, metal in ipairs({"gold", "lead"}) do
    local molten = "ei-molten-" .. metal
    balance(molten .. "-pure-ore", 0.75, {["ei-pure-" .. metal] = 3}, {[molten] = 20})
    balance(molten .. "-plate", 0.75, {[metal .. "-plate"] = 3}, {[molten] = 10})
    protect("fu_" .. metal .. "_plate")
    -- Ingots recycle to 0.75 chunks. At +200% productivity the old pure
    -- smelt gave 1.5 ingots/chunk, enough to recycle into 1.125 chunks.
    protect("ei-" .. metal .. "-chunk-purifier")
    protect("ei-" .. metal .. "-ingot-pure-smelting")
    protect("ei-" .. metal .. "-ingot")
    protect(molten .. "-ingot")
  end
  protect("ei-molten-steel-ingot")
  -- 75 chunks yield 25 ingots directly. A dedicated crushing, acid,
  -- arc and casting line should improve this to 30, not reduce it to 10.
  balance("ei-pure-crushed-neodym", 4,
    {["ei-crushed-neodym"]=25, ["ei-hydrofluoric-acid"]=15},
    {["ei-pure-crushed-neodym"]=15, ["ei-neodym-solution"]=5})
  for _, id in ipairs{"ei-neodym-ingot", "ei-crushed-neodym", "ei-molten-neodym",
                      "ei-cast-neodym-ingot", "ei-neodym-solution"} do
    protect(id)
  end
  for _, metal in ipairs{"gold", "lead", "neodym"} do
    local variant = "ei-" .. metal .. "-ingot-metalworks"
    if data.raw.recipe[variant] then protect(variant) end
  end

  balance("ei-steel-blend", 4, {["ei-crushed-iron"] = 40, ["ei-crushed-coke"] = 8}, {["ei-steel-blend"] = 1})
  balance("ei-steel-plate", 32, {["ei-steel-blend"] = 1}, {["steel-plate"] = 10})
  balance("ei-molten-steel-mix", 4,
    {["ei-molten-iron"] = 30, ["ei-crushed-coke"] = 2}, {["ei-molten-steel"] = 20})
  balance("ei-molten-steel-oxygen", 4,
    {["ei-molten-iron"] = 40, ["kr-oxygen"] = 40, coal = 2}, {["ei-molten-steel"] = 30})

  for _, metal in ipairs({"iron", "copper", "steel"}) do
    -- Two parts must return less metal than remelting the original plate.
    -- Steel still has its own non-productive casting loop.
    protect("ei-" .. metal .. "-mechanical-parts")
    protect("ei-" .. metal .. "-mechanical-parts-metalworks")
    local molten = "ei-molten-" .. metal
    balance(molten .. "-mechanical-parts", nil,
      {["ei-" .. metal .. "-mechanical-parts"] = 1}, {[molten] = metal=="steel" and 4 or 1})
  end
  balance("ei-iron-stick-to-iron-parts", nil, {["iron-stick"] = 4}, {["ei-iron-mechanical-parts"] = 1})
  balance("ei-gear-to-plates", nil, {["iron-gear-wheel"] = 4}, {["iron-plate"] = 1})
  balance("ei-cable-to-copper-parts", nil, {["copper-cable"] = 4}, {["ei-copper-mechanical-parts"] = 1})
end

local function science()
  balance(W, 18, {["electronic-circuit"] = 3, ["engine-unit"] = 2, ["ei-steel-mechanical-parts"] = 3}, {[W] = 5})

  local g = balance(G, 12, {["ei-alien-resin"] = 10, ["ei-energy-crystal"] = 1, ["ei-cryoflux"] = 100}, {[G] = 10})
  table.insert(g.ingredients, item("ei-simulation-data", 8))
  g.category = nil
  g.categories = {"chemistry"}
  g.surface_conditions = {
    {property = "pressure", min = 2000, max = 2000},
    {property = "solar-power", max = 0}
  }

  local q = balance(Q, 24, {
    ["ei-simulation-data"] = 20, ["space-science-pack"] = 3,
    ["ei-high-energy-crystal"] = 2, ["ei-computing-unit"] = 1
  }, {[Q] = 8})
  table.insert(q.ingredients, item("rxr-matrix", 1))

  -- A single speed-2 bioreactor can prepare 160 plates for the standard
  -- certification in 53m20s, inside the one-hour production target.
  local h = balance(H, 120,
    {["ei-clean-plating"] = 8, ["ei-simulation-data"] = 40, ["promethium-asteroid-chunk"] = 1}, {[H] = 2})
  table.insert(h.ingredients, item("ei-high-tech-parts", 2))
  table.insert(h.ingredients, item("ei-fusion-drive", 1))
  table.insert(h.ingredients, item("deep-space-tech-card", 1))

  for _, name in ipairs({W, G, Q, H}) do
    local pack = assert(data.raw.item[name] or data.raw.tool[name], "[Resonance] Missing science pack " .. name)
    local recipe = data.raw.recipe[name]
    recipe.auto_recycle = false
    recipe.allow_quality = false
    pack.localised_name = {"item-name." .. name}
    pack.localised_description = {"item-description." .. name}
    recipe.localised_name = {"recipe-name." .. name}
    recipe.localised_description = {"recipe-description." .. name}
  end
  local technology = assert(data.raw.technology[G], "[Resonance] Missing technology " .. G)
  technology.localised_name = {"technology-name." .. G}
  technology.localised_description = {"technology-description." .. G}
end

function M.apply()
  metallurgy()
  science()
  -- The first stabilizer has to be craftable before the first exotic assembly.
  local stabilizer = balance("ei-matter-stabilizer", 4, nil, {["ei-matter-stabilizer"] = 1})
  stabilizer.ingredients = {
    item("ei-advanced-motor", 10), item("ei-plasma-cube", 8), item("ei-eu-circuit", 8),
    item("ei-carbon-structure", 20), item("ei-odd-plating", 20)
  }
  balance("ei-resonance-data", 30)
  for _, name in ipairs({
    "ei-crushed-copper", "ei-burner-quarry", "ei-ceramic", "ei-advanced-semiconductor",
    "ei-advanced-motor", "ei-computing-unit", "ei-high-energy-crystal",
    "ei-crushed-iron", "ei-crushed-coke", "ei-crushed-iron-mechanical-parts", "ei-crushed-gold",
    "ei-advanced-semiconductor-monosilicon", "ei-high-tech-parts", "ei-fusion-drive",
    "ei-alien-resonance-pack", "ei-exotic-matter", "ei-crushed-promethium-asteroid-chunk",
    "ei-cast-gold-ingot", "ei-cast-lead-ingot", "ei-cast-copper-ingot",
    "ei-cast-iron-ingot", "ei-cast-steel-ingot"
  }) do
    protect(name)
  end
end

return M
