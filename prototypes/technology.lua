local links = require("prototypes.tech-links")
local M = {}

-- Keep the four EI item IDs. Existing belts, labs and cargo continue to work.
local W = "ei-electricity-age-tech"
local G = "ei-alien-computer-age-tech"
local Q = "ei-quantum-age-tech"
local H = "ei-black-hole-exotic-age-tech"
local red, green, blue = "automation-science-pack", "logistic-science-pack", "chemical-science-pack"
local space = "space-science-pack"
local sol, vibrant = "solaris-tech-card", "vibrant-tech-card"
local beetle, deep = "beetlejuice-tech-card", "deep-space-tech-card"

local research = {
  {
    name = "rxr-packaging", count = 80, packs = {red, green, blue, W},
    parents = {"ei-circuit-waver", "processing-unit", "ei-crusher", "ei-grower"},
  },
  {
    name = "rxr-resonance", count = 60, packs = {vibrant, W, G},
    parents = {"ei-resonance-synthesizer", "rxr-packaging", "ei-advanced-computer-age-tech"},
  },
  {
    name = "rxr-magnetics", count = 120, packs = {beetle, G, Q},
    parents = {"ei-magnet-data", "rxr-resonance", "s1_electrolysis", "electromagnetic-plant", "s1_iridium_plate"},
  },
  {
    name = "rxr-control", count = 120, packs = {beetle, G, Q},
    parents = {"rxr-resonance", "ei-fusion-data", "kr-energy-control-unit", "electromagnetic-plant", "carbon-fiber"},
  },
  {
    name = "rxr-certification", count = 40, time = 30, packs = {beetle, Q, H},
    parents = {"ei-black-hole-exploration", "razi-convergence-synchronization",
               "rxr-magnetics", "rxr-control", "kr-singularity-lab"},
  },
}

local prerequisites = {
  ["ei-dark-age"] = {"burner-automation", "electric-lab", "logistics"},
  ["ei-steam-age"] = {"basic-fluid-handling", "steel-processing"},
  ["ei-steam-power"] = {green},
  ["ei-electricity-power"] = {"electric-mining-drill"},
  ["ei-big-inserter"] = {"ei-small-inserter"},
  -- The Muluna machine needs a space platform. The steel line starts locally.
  ["ei-steam-crusher"] = {"kr-crusher"},
  ["ei-electronic-parts"] = {"ei-waver-factory", "ei-grower", "ei-crusher", "battery"},
  ["ei-gaia"] = {"ei-computer-age", "ei-grower", "ei-deep-mining"},
  ["ei-deep-pumpjack"] = {"ei-deep-mining"},
  [G] = {"ei-deep-pumpjack", "ei-morphium-usage", "ei-computer-core"},
  ["ei-quantum-age"] = {"rxr-resonance", "ei-cryodust", "ei-sus-plating",
                        "ei-high-energy-crystal", "pressure-lab", "ei-high-energy-crystal-growing"},
  ["ei-plasma-heater"] = {"ei-arc-furnace"},
  ["ei-high-tech-parts"] = {"ei-plasma-cube", "ei-oxygen-gas"},
  ["ei-black-hole-exploration"] = {"razi-singularity-theory", "promethium-science-pack", "ei-arc-furnace"},
  ["ei-computer-age"] = {"ei-arc-furnace"},
  ["ei-deep-mining"] = {"electric-engine", "lubricant", "electric-mining-drill"},
  ["ei-fusion-data"] = {"ei-cryo-container"},
  ["ei-lithium-processing"] = {"ei-oxygen-gas"},
  ["ei-black-hole"] = {"ei-neutron-collector"},
  ["ei-circuit-waver"] = {"ei-crusher"},
  ["ei-arc-furnace"] = {"lead-processing", "el_caster_tech"},
  ["ei-purifier"] = {"el_purifier_tech"},
  ["ei-grower"] = {"el_grower_tech"},
  ["ei-solar-panel-3"] = {"ei-solar-panel-2"},
  ["ei-personal-solar-3"] = {"ei-personal-solar-2"},
  ["ei-plasma-cube"] = {"ei-fusion-data", "ei-cryo-container", "ei-advanced-chem-plant"},
  ["ei-nano-factory"] = {"ei-coke-processing", "ei-crusher"},
  ["ei-fusion-drive"] = {"energy-shield-mk2-equipment"},
  ["ei-exotic-age"] = {"ei-matter-stabilizer"},
  ["ei-waver-factory"] = {"ei-deep-mining", "ei-grower", "ei-crusher"},
  ["ei-high-energy-crystal"] = {"ei-purifier"},
  ["ei-crusher"] = {"electric-engine"},
  ["ei-cryodust"] = {"ei-destill-tower"},
  ["ei-advanced-chem-plant"] = {"ei-cryodust"},
  ["razi-convergence-ignition"] = {"rxr-certification"},
}

local function technology(name)
  return assert(data.raw.technology[name], "[Razi Expansion - Resonance] Missing technology " .. name)
end

local function unit(def)
  local ingredients = {}
  for i, pack in ipairs(def.packs) do ingredients[i] = {pack, 1} end
  return {ingredients = ingredients, count = def.count, time = def.time or 20}
end

function M.define()
  for i, def in ipairs(research) do
    data:extend({{
      type = "technology", name = def.name,
      icon = "__razi-expansion-resonance__/graphics/icons/" .. def.name .. ".png", icon_size = 128,
      prerequisites = table.deepcopy(def.parents),
      unit = unit(def), effects = {}, order = "zz[rxr]-" .. i,
    }})
  end
end

local function require_parent(node, name)
  technology(name)
  node.prerequisites = node.prerequisites or {}
  for _, parent in ipairs(node.prerequisites) do if parent == name then return end end
  table.insert(node.prerequisites, name)
end

local function pack_set(t)
  local set = {}
  for _, ingredient in ipairs(t.unit.ingredients) do set[ingredient[1] or ingredient.name] = true end
  return set
end

local early_prices = {["ei-dark-age"] = 25, ["ei-steam-age"] = 40, ["ei-steam-power"] = 50}

local function remap(t)
  local m = pack_set(t)
  local cost = early_prices[t.name] or t.unit.count
  local level = tonumber(t.name:match("^ei%-spd_(%d+)$") or t.name:match("^ei%-acc_(%d+)$"))
  if level then cost = level <= 10 and 50 * level or 500 + 100 * (level - 10) end
  local next_packs
  if t.name == "ei-black-hole-exploration" then
    -- Nexus remains required for the megastructure itself, but not for certification.
    next_packs = {beetle, G, Q}
    cost = 100
  elseif m[deep] then
    next_packs = m[H] and {deep, Q, H} or {deep, Q}
  elseif m[beetle] then
    next_packs = {beetle, G, Q}
  elseif m[vibrant] then
    next_packs = m[G] and {vibrant, W, G} or {vibrant, W}
  elseif m[sol] then
    next_packs = {sol, blue, W}
  elseif m[W] then
    next_packs = {red, green, W}
  elseif m["ei-steam-age-tech"] then
    next_packs = {red, green}
  else
    next_packs = {red}
  end
  if m[space] then table.insert(next_packs, space) end
  -- Replace the gates encoded in retired packs with concrete research requirements.
  if m["ei-fusion-quantum-age-tech"] then require_parent(t, "ei-fusion-data") end
  if m["ei-imersite-quantum-age-tech"] then
    require_parent(t, "kr-imersium-processing")
    require_parent(t, "kr-energy-control-unit")
  end
  t.unit = unit{count = cost, time = t.unit.time, packs = next_packs}
end

local sources = {
  [W] = "ei-electricity-age", [G] = G, [Q] = "ei-quantum-age", [H] = "ei-black-hole-exploration",
  [red] = red, [green] = green, [blue] = blue, [space] = space,
}

local function ensure_supply(t)
  -- Reuse the transitive closure while adding edges, including each newly added branch.
  local reached = {}
  local function visit(name)
    if reached[name] then return end
    reached[name] = true
    local node = data.raw.technology[name]
    for _, parent in ipairs(node and node.prerequisites or {}) do visit(parent) end
  end
  visit(t.name)
  local function need(name)
    if name and not reached[name] then
      require_parent(t, name)
      visit(name)
    end
  end
  for _, p in ipairs(t.unit.ingredients) do need(sources[p[1]]) end
  local m = pack_set(t)
  if m[deep] then need("promethium-882-research")
  elseif m[beetle] then need("pressure-lab")
  elseif m[sol] or m[vibrant] then need("kr-advanced-lab")
  else need("electric-lab") end
end

local function move_unlocks()
  -- Leave independent unlocks and non-recipe bonuses alone.
  for _, t in pairs(data.raw.technology) do
    for i = #(t.effects or {}), 1, -1 do
      local effect = t.effects[i]
      if effect.type == "unlock-recipe" and links.unlocks[effect.recipe] then
        table.remove(t.effects, i)
      end
    end
  end
  for name, owners in pairs(links.unlocks) do
    local recipe = assert(data.raw.recipe[name], "[Razi Expansion - Resonance] Missing recipe " .. name)
    recipe.enabled = false
    for _, owner in ipairs(owners) do
      local t = technology(owner)
      t.effects = t.effects or {}
      table.insert(t.effects, {type = "unlock-recipe", recipe = name})
    end
  end
end

function M.apply()
  -- EI's only remote alien purchase used to require the very synthesizer
  -- gated behind the terminal. Keep the knowledge cost and craft intact.
  local console = technology("ei-alien-console")
  for i = #(console.prerequisites or {}), 1, -1 do
    if console.prerequisites[i] == "ei-resonance-synthesizer" then
      table.remove(console.prerequisites, i)
    end
  end
  require_parent(console, "ei-gaia")

  for old in pairs(links.merged) do
    local t = technology(old)
    t.hidden, t.enabled, t.effects = true, false, {}
  end

  local names = {}
  for name, t in pairs(data.raw.technology) do
    if name:sub(1, 3) == "ei-" and not t.hidden and t.enabled ~= false and t.unit and not t.research_trigger then
      local original = t.prerequisites or {}
      t.prerequisites = {}
      for _, p in ipairs(original) do
        if not (name == "ei-black-hole-exploration" and p == "promethium-882-research") then
          require_parent(t, links.merged[p] or p)
        end
      end
      remap(t)
      names[#names + 1] = name
    end
  end
  table.sort(names)
  -- EI and Razi both run global pack rewrites before this pass.
  for _, def in ipairs(research) do
    local t = technology(def.name)
    t.unit, t.prerequisites = unit(def), table.deepcopy(def.parents)
    names[#names + 1] = def.name
  end
  for name, parents in pairs(prerequisites) do
    local t = technology(name)
    for _, parent in ipairs(parents) do require_parent(t, parent) end
  end
  for _, name in ipairs(names) do ensure_supply(technology(name)) end
  -- The former lab and batch simulation both used the same 20 s Solaris
  -- research unit. Keep the cost, with a single useful unlock at the end.
  local simulation = technology("ei-advanced-computer-age-tech")
  simulation.unit.count = simulation.unit.count + technology("ei-big-lab").unit.count
  move_unlocks()
end

return M
