-- Resonance manufacturing. Technology effects are attached in technology.lua.
local M = {}
local icons = "__razi-expansion-resonance__/graphics/icons/"

local function item(name, amount)
  return {type = "item", name = name, amount = amount}
end

local function fluid(name, amount, index)
  return {type = "fluid", name = name, amount = amount, fluidbox_index = index}
end

local batches = {}
local function batch(id, category, seconds, result, ingredients)
  batches[#batches + 1] = {
    name = "rxr-" .. id,
    categories = {category},
    energy_required = seconds,
    ingredients = ingredients,
    results = {result},
    main_product = result.name,
  }
end

-- Equipment and the two local production lines.
batch("packager", "crafting", 10, item("rxr-packager", 1), {
  item("assembling-machine-2", 1), item("electric-engine-unit", 4),
  item("advanced-circuit", 8), item("steel-plate", 10), item("pipe", 4),
})
batch("matrix-bench", "crafting", 12, item("rxr-matrix-bench", 1), {
  item("ei-small-simulator", 1), item("ei-electronic-parts", 6),
  item("steel-plate", 10), item("ei-energy-crystal", 4), item("pipe", 4),
})
-- Compete with the electromagnetic plant's native 50% productivity.
-- The extra components buy material savings, not unlimited productivity.
batch("processor", "rxr-packaging", 24, item("processing-unit", 12), {
  item("advanced-circuit", 24), item("kr-rare-metals", 10), fluid("sulfuric-acid", 40),
  item("ei-advanced-semiconductor", 1), item("ei-crushed-copper", 4),
})
batch("wire", "rxr-packaging", 3, item("ei-insulated-wire", 3), {
  item("copper-cable", 4), item("plastic-bar", 1), item("ei-crushed-copper", 2),
})

-- Guaranteed starts coexist with EI's probabilistic washing and crystal growth.
batch("crystal", "chemistry", 150, item("ei-energy-crystal", 1), {
  fluid("sulfuric-acid", 1000), fluid("steam", 500), item("kr-sand", 12),
})
batch("nucleation", "chemistry", 120, item("ei-high-energy-crystal", 1), {
  fluid("ei-crystal-solution", 1000), item("ei-simulation-data", 10), item("ei-energy-crystal", 2),
})
batch("seed", "ei-bio-chamber", 90, item("ei-alien-seed", 1), {
  fluid("ei-morphium", 100), fluid("ei-phythogas", 50), item("kr-sand", 12), item("ei-energy-crystal", 2),
})
batch("reseed", "ei-resonance-synthesizer", 180, item("ei-resonance-data", 1), {
  -- The synthesizer's first port belongs to the computing network.
  fluid("ei-morphium", 400, 2), fluid("ei-computing-power", 200, 1),
  item("ei-energy-crystal", 6), item("ei-electronic-parts", 10),
})

batch("sim-batch", "ei-small-simulator", 25, item("ei-simulation-data", 30), {
  fluid("ei-computing-power", 20), item("advanced-circuit", 1),
})
batch("report", "ei-data-center", 20, item("rxr-report", 1), {
  fluid("ei-computing-power", 160),
})
batch("matrix", "rxr-imprint", 8, item("rxr-matrix", 4), {
  item("ei-resonance-data", 1), item("ei-simulation-data", 6),
  item("ei-advanced-semiconductor", 1), item("copper-cable", 4),
})

-- Alternatives produce the actual Razi manifest goods.
batch("magnet", "rxr-imprint", 16, item("supermagnet", 5), {
  item("ei-magnet", 4), item("ei-magnet-data", 4), item("rxr-matrix", 4),
  item("steel-plate", 20), item("copper-cable", 400), item("processing-unit", 12),
  item("holmium-plate", 12), item("iridium-plate", 16), fluid("electrolyte", 2400),
})
batch("ecu", "rxr-packaging", 24, item("kr-energy-control-unit", 6), {
  item("low-density-structure", 20), item("kr-imersite-crystal", 12),
  item("kr-electronic-components", 30), item("kr-lithium-sulfur-battery", 12),
  item("activated-carbon", 10), item("rxr-matrix", 2), item("ei-fusion-data", 2),
})
batch("conductor", "rxr-packaging", 16, item("superconductor", 30), {
  item("copper-plate", 8), item("tin-plate", 8), item("holmium-plate", 8),
  item("plastic-bar", 8), fluid("light-oil", 40), item("rxr-report", 1), item("ei-carbon-nanotube", 2),
})
batch("field", "rxr-imprint", 30, item("ei-energy-injector-pylon", 1), {
  item("ei-antimatter-cube", 1), item("ei-matter-stabilizer", 2), item("ei-high-tech-parts", 120),
  item("ei-carbon-structure", 400), item("ei-clean-plating", 100), item("ei-simulation-data", 100),
})
batch("final", "rxr-imprint", 32, item("kr-energy-control-unit", 10), {
  item("rxr-matrix", 8), item("ei-high-tech-parts", 4), item("ei-fusion-drive", 1),
  item("ei-fusion-data", 8), item("holmium-plate", 12), item("low-density-structure", 24),
  item("kr-imersite-crystal", 12), item("kr-electronic-components", 24),
  item("kr-lithium-sulfur-battery", 12), item("activated-carbon", 8),
})

batch("electric-dryer", "crafting", 5, item("rxr-electric-dryer", 1), {
  item("desiccation-furnace", 1), item("ei-steam-engine", 2),
  item("steel-plate", 4), item("advanced-circuit", 2),
})

local gaia_only = {["rxr-seed"] = true, ["rxr-reseed"] = true, ["rxr-matrix"] = true}

local function configure(recipe, spec)
  for key, value in pairs(spec) do
    recipe[key] = type(value) == "table" and table.deepcopy(value) or value
  end
  recipe.category = nil
  recipe.enabled = false
  recipe.allow_productivity = false
  recipe.maximum_productivity = 0
  recipe.allow_quality = false
  recipe.auto_recycle = false
  recipe.allow_decomposition = false
  recipe.allow_as_intermediate = false
  recipe.localised_name = {"recipe-name." .. spec.name}
  recipe.localised_description = {"recipe-description." .. spec.name}
  if gaia_only[spec.name] then
    recipe.surface_conditions = {
      {property = "pressure", min = 2000, max = 2000},
      {property = "solar-power", max = 0},
    }
  end
end

function M.define()
  local recipes = {}
  for i, spec in ipairs(batches) do
    local recipe = {
      type = "recipe", icon = icons .. spec.name .. ".png", icon_size = 64,
      order = string.format("z[resonance]-%02d", i),
    }
    configure(recipe, spec)
    recipes[i] = recipe
  end
  data:extend(recipes)
end

function M.apply()
  -- Late category expansion must not let a generic assembler imprint a matrix.
  for _, spec in ipairs(batches) do
    local recipe = assert(data.raw.recipe[spec.name], "Resonance requires recipe " .. spec.name)
    configure(recipe, spec)
    -- Follow the original product's planetary restrictions after Razi's patches.
    local original = data.raw.recipe[spec.main_product]
    if original and original ~= recipe and not gaia_only[spec.name] then
      if original.surface_conditions then
        recipe.surface_conditions = table.deepcopy(original.surface_conditions)
      end
      recipe.subgroup = original.subgroup or recipe.subgroup
      local product = data.raw.item[spec.main_product]
      local order = original.order or (product and product.order)
      if order then recipe.order = order .. "-z[" .. spec.name .. "]" end
    end
  end
end

return M
