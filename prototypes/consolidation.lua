-- Reuse existing machines without changing the identity of placed entities.
-- New jobs retain their original research, surface conditions and fluid names.
local M = {}
local hosts = {
  ["ei-crushing"] = {"electric-crusher", "big-crusher"},
  ["ei-casting"] = {"el_caster"},
  ["ei-purifier"] = {"el_purifier"},
  ["ei-arc-furnace"] = {"el_arc_furnace"},
  ["ei-growing"] = {"el_grower"},
  ["ei-advanced-chem-plant"] = {"chemical-plant", "kr-advanced-chemical-plant"},
  ["ei-advanced-refinery"] = {"oil-refinery", "kr-advanced-chemical-plant"}
}

local function include(values, id)
  for _, v in pairs(values) do if v == id then return end end
  values[#values+1] = id
end

local function inherit(machine, category)
  local target = assert(data.raw["assembling-machine"][machine], "Missing production host " .. machine)
  include(target.crafting_categories, category)
  -- Infusion variants are independent copies by final fixes.
  for _, prefix in ipairs{"bioluminescent-","harene-infused-"} do
    local variant = data.raw["assembling-machine"][prefix .. machine]
    if variant then include(variant.crafting_categories, category) end
  end
end

local function replace_frame(id, obsolete, replacement)
  local source = assert(data.raw.recipe[id])
  local function replace(rows)
    for _, row in ipairs(rows or {}) do
      if row.name == obsolete then row.name = replacement end
    end
  end
  replace(source.ingredients)
  local recycler = data.raw.recipe[id .. "-recycling"]
  if recycler then replace(recycler.results) end
end

local function preserve_old_jobs()
  -- Already placed metalworks and air processors keep their recipes. Hide
  -- their duplicates from the new crafting UI and Factoriopedia only.
  for _, recipe in pairs(data.raw.recipe) do
    -- Generic Ferrum compatibility otherwise registers reactor fuel cycles
    -- as ordinary infusion, bypassing the reactor's heat requirement.
    if recipe.name:match("^ei%-htr%-") and recipe.categories then
      for i=#recipe.categories,1,-1 do
        if recipe.categories[i]=="ferrum-infusion" and #recipe.categories>1 then
          table.remove(recipe.categories,i)
        end
      end
    end
    for _, category in pairs(recipe.categories or {recipe.category}) do
      if category=="ei-metalworks" or category=="ei-lufter" then
        recipe.hidden = true
        recipe.hidden_in_factoriopedia = true
        recipe.hide_from_player_crafting = true
        recipe.allow_as_intermediate = false
      elseif category=="ei-growing" or category=="ei-arc-furnace" or category=="ei-casting" then
        -- The receiving machines accept productivity. The old growers and
        -- closed metal loops must not gain free catalyst or casting output.
        recipe.maximum_productivity, recipe.allow_productivity = 0, false
      end
    end
  end
end

function M.apply()
  for category, machines in pairs(hosts) do
    for _, machine in ipairs(machines) do inherit(machine, category) end
  end
  -- Keep connection positions, flow directions and the original 248k water
  -- recipes. Let the selected wash specify acid, solution and effluent.
  for _, prefix in ipairs{"", "harene-infused-", "bioluminescent-"} do
    local purifier = data.raw["assembling-machine"][prefix .. "el_purifier"]
    if purifier then
      for _, box in ipairs(purifier.fluid_boxes) do
        if box.filter == "water" or box.filter == "el_dirty_water" then box.filter = nil end
      end
    end
  end
  -- This is the one remaining data-center job. Do not grant all science
  -- synthesis categories to a simulator. Keep the original center usable.
  include(data.raw.recipe["rxr-report"].categories, "ei-small-simulator")
  replace_frame("ei-superior-electric-mining-drill", "ei-advanced-electric-mining-drill", "kr-electric-mining-drill-mk2")
  replace_frame("ei-plasma-heater", "ei-arc-furnace", "el_arc_furnace")
  replace_frame("ei-void-engine", "ei-arc-furnace", "el_arc_furnace")
  preserve_old_jobs()
end

return M
