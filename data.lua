if not mods["razi-protocol"] then return end
-- Register prototypes before the pack's compatibility passes inspect the recipe graph.
local root = "__razi-expansion-resonance__/graphics/icons/"
local function component(id, order, stack, kilograms)
  return {
    type = "item", name = id, icon = root .. id .. ".png", icon_size = 64,
    stack_size = stack, weight = kilograms * kg, auto_recycle = false,
    subgroup = "rxr-resonance", order = order,
  }
end

data:extend({
  {type = "recipe-category", name = "rxr-packaging"},
  {type = "recipe-category", name = "rxr-imprint"},
  {type = "recipe-category", name = "rxr-steam-crushing"},
  {type = "recipe-category", name = "rxr-early-crushing"},
  {type = "item-subgroup", name = "rxr-resonance", group = "intermediate-products", order = "z[rxr]"},
  component("rxr-matrix", "a[matrix]", 50, 5),
  component("rxr-report", "b[report]", 100, 2),
})

require("prototypes.machines").define()
require("prototypes.recipes").define()
require("prototypes.technology").define()
