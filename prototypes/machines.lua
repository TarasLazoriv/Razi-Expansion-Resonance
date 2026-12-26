local machines = {}
local graphics = "__razi-expansion-resonance__/graphics/"
local specs = {
  {name = "rxr-packager", category = "rxr-packaging", side = 3, speed = 1.5,
   power = "1.2MW", slots = 2, health = 500, volume = 1000, order = "a"},
  {name = "rxr-matrix-bench", category = "rxr-imprint", side = 5, speed = 1,
   power = "5MW", slots = 3, health = 900, volume = 5000, order = "b"}
}

local function pictures(spec)
  local stem = graphics .. "machines/" .. spec.name
  local size = (spec.side + 1) * 64
  local function sequence(active)
    -- Factorio requires equal expanded frame counts even if the idle pose is static.
    local count = 24
    return {
      layers = {
        {filename = stem .. "-shadow.png", width = size, height = size, scale = 0.5,
         draw_as_shadow = true, repeat_count = count, animation_speed = 0.4},
        {filename = stem .. ".png", width = size, height = size, scale = 0.5,
         repeat_count = count, animation_speed = 0.4},
        {filename = stem .. (active and "-work.png" or "-idle.png"),
         width = size, height = size, scale = 0.5, line_length = active and 6 or 1,
         frame_count = active and count or 1, repeat_count = active and 1 or count, animation_speed = 0.4}
      }
    }
  end
  -- Status lamps work without advancing the animation or running a per-tick script.
  return {
    animation = sequence(true), idle_animation = sequence(false),
    status_colors = {
      no_power = {1, 0.06, 0.025}, low_power = {1, 0.25, 0.015},
      idle = {1, 0.62, 0.05}, insufficient_input = {1, 0.62, 0.05},
      working = {0.12, 1, 0.78}, disabled = {0.25, 0.25, 0.34}, full_output = {0.45, 0.3, 1}
    },
    working_visualisations = {{
      apply_tint = "status", always_draw = true,
      animation = {filename = stem .. "-status.png", width = size, height = size,
                   scale = 0.5, draw_as_glow = true}
    }}
  }
end

function machines.define()
  local origin = data.raw["assembling-machine"]["assembling-machine-2"]
  for _, spec in ipairs(specs) do
    local side = spec.side / 2
    local icon = graphics .. "icons/" .. spec.name .. ".png"
    local item = {
      type = "item", name = spec.name, place_result = spec.name,
      icon = icon, icon_size = 64, stack_size = 10, weight = 200 * kg, auto_recycle = false,
      subgroup = data.raw.item["assembling-machine-2"].subgroup,
      order = "z[rxr]-" .. spec.order
    }
    local entity = table.deepcopy(origin)
    entity.name = spec.name
    entity.icon, entity.icons, entity.icon_size = icon, nil, 64
    entity.localised_name, entity.localised_description = nil, nil
    entity.next_upgrade, entity.fast_replaceable_group = nil, nil
    entity.minable = {mining_time = 0.4, result = spec.name}
    entity.max_health = spec.health
    entity.collision_box = {{0.25 - side, 0.25 - side}, {side - 0.25, side - 0.25}}
    entity.selection_box = {{-side, -side}, {side, side}}
    entity.crafting_categories = {spec.category}
    entity.ingredient_count = 10
    entity.crafting_speed = spec.speed
    entity.energy_usage = spec.power
    entity.module_slots = spec.slots
    entity.allowed_effects = {"consumption", "speed", "pollution"}
    entity.graphics_set = pictures(spec)
    entity.graphics_set_flipped, entity.water_reflection = nil, nil
    local inlet = entity.fluid_boxes[1]
    inlet.volume = spec.volume
    inlet.filter = nil
    inlet.pipe_connections = {{
      flow_direction = "input", direction = defines.direction.north, position = {0, 0.5 - side}
    }}
    entity.fluid_boxes = {inlet}
    entity.fluid_boxes_off_when_no_fluid_recipe = true
    data:extend({item, entity})
  end
end

local function include(list, key)
  for _, x in ipairs(list) do
    if x == key then return end
  end
  list[#list + 1] = key
end

local function add_category(name, category)
  local recipe = assert(data.raw.recipe[name], "Resonance: missing recipe " .. name)
  if not recipe.categories then
    recipe.categories = {recipe.category or "crafting"}
    recipe.category = nil
  end
  include(recipe.categories, category)
end

function machines.apply()
  local labs = data.raw.lab
  local assemblers = data.raw["assembling-machine"]
  include(labs["kr-singularity-lab"].inputs, "ei-black-hole-exotic-age-tech")
  for _, pack in ipairs({"automation-science-pack", "logistic-science-pack", "ei-electricity-age-tech"}) do
    include(labs["ei-dark-age-lab"].inputs, pack)
  end

  -- Existing machines keep all previous categories. Muluna gains only the four early operations.
  for _, name in ipairs({"muluna-steam-crusher", "ei-steam-crusher"}) do
    include(assemblers[name].crafting_categories, "rxr-steam-crushing")
  end
  for _, name in ipairs({"ei-crushed-iron", "ei-crushed-coke", "ei-crushed-iron-mechanical-parts", "ei-sand"}) do
    add_category(name, "rxr-steam-crushing")
  end
  -- A furnace selects a recipe from its input. Keep stone exclusive to K2's
  -- original sand recipe and leave the much wider EI category alone.
  include(data.raw.furnace["kr-crusher"].crafting_categories, "rxr-early-crushing")
  for _, name in ipairs({"ei-crushed-iron", "ei-crushed-coke", "ei-crushed-iron-mechanical-parts"}) do
    add_category(name, "rxr-early-crushing")
  end
  add_category("ei-ceramic", "crafting-with-steam")
  add_category("ei-ceramic", "ei-steam-assembler")
  assemblers["ei-small-simulator"].fixed_recipe = nil
end

return machines
