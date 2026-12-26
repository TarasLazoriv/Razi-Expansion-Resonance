-- No global technology reset: other mods own many runtime unlocks and bonuses.
local archive = require("shared.archive")
local links = require("prototypes.tech-links")
local science = require("scripts.science")
local M = {}
local ignition = "razi-convergence-ignition"
local certification = "rxr-certification"

local function transfer_progress(force, tech, progress)
  if not tech or tech.researched or progress <= 0 then return end
  if force.current_research and force.current_research.name == tech.name then
    if progress > force.research_progress then force.research_progress = progress end
  elseif progress < 1 and progress > tech.saved_progress then
    tech.saved_progress = progress
  end
end

local function migrate_research(force)
  local techs = force.technologies
  -- 2.1 can prune a queue before Lua runs. Only trust progress still visible
  -- to this force; a merely queued ignition is not a completed certification.
  local active = force.current_research
  local head = active and active.name
  local progress = head and force.research_progress or 0
  local queue = {}
  local remap = false
  for i, tech in ipairs(force.research_queue) do
    queue[i] = tech.name
    if links.merged[tech.name] then remap = true end
  end

  local final, cert = techs[ignition], techs[certification]
  if final and cert and not cert.researched and
      (final.researched or head == ignition or final.saved_progress > 0) then
    cert.researched = true
  end

  local folded = 0
  for previous, successor in pairs(links.merged) do
    local old, replacement = techs[previous], techs[successor]
    if old and replacement then
      if old.researched then
        folded = folded + 1
        if not replacement.researched then replacement.researched = true end
      elseif previous ~= head then
        transfer_progress(force, replacement, old.saved_progress)
      end
    end
  end

  if remap then
    -- Never coalesce repeated levels of unrelated or infinite research.
    local mapped, seen, targets = {}, {}, {}
    for _, name in pairs(links.merged) do targets[name] = true end
    for _, old in ipairs(queue) do
      local name = links.merged[old] or old
      local tech = techs[name]
      if tech and not tech.researched and not (targets[name] and seen[name]) then
        mapped[#mapped + 1] = name
        seen[name] = true
      end
    end
    force.research_queue = mapped
  end
  if head then transfer_progress(force, techs[links.merged[head] or head], progress) end
  return folded
end

local function sync_recipes(force)
  local recipes, techs = force.recipes, force.technologies
  for name, owners in pairs(links.unlocks) do
    local recipe = recipes[name]
    if recipe then
      local available = false
      for _, owner in ipairs(owners) do
        if techs[owner] and techs[owner].researched then
          available = true
          break
        end
      end
      if recipe.enabled ~= available then recipe.enabled = available end
    end
  end
  for name in pairs(archive.hidden) do
    local recipe = recipes[name]
    if recipe and recipe.enabled then recipe.enabled = false end
  end
  for id in pairs(archive.unused_inputs) do
    for _, prefix in ipairs{"upcycling-", "ufp_matterantimatter_"} do
      local r = recipes[prefix..id]
      if r and r.prototype.hidden and not r.prototype.enabled and r.enabled then r.enabled = false end
    end
  end
end

local function restore_recipe(machine, name, quality)
  -- The JSON migration handles live ceramic crafts in place. If a legacy
  -- recipe is still present, never interrupt an active cycle to change it.
  if machine.is_crafting() then return false end
  local bonus = machine.bonus_progress
  local removed = machine.set_recipe(name, quality or "normal")
  local output = machine.get_output_inventory()
  for _, stack in ipairs(removed) do
    local destination = stack.name == "ceramic" and output or machine.get_inventory(defines.inventory.crafter_input)
    local count = destination and destination.insert(stack) or 0
    if count < stack.count then
      machine.surface.spill_item_stack{
        position = machine.position, allow_belts = false, force = machine.force,
        stack = {name = stack.name, count = stack.count - count, quality = stack.quality}
      }
    end
  end
  machine.bonus_progress = bonus
  local current = machine.get_recipe()
  return current and current.name == name
end

local function migrate_machines(force)
  local restored = 0
  for _, surface in pairs(game.surfaces) do
    local units = surface.find_entities_filtered{
      force = force, name = {"ei-small-simulator", "ei-steam-assembler"}
    }
    for _, machine in ipairs(units) do
      if machine.valid then
        local recipe, quality = machine.get_recipe()
        local next_recipe
        if machine.name == "ei-small-simulator" and not recipe then
          next_recipe = "ei-simulation-data"
        elseif recipe and recipe.name == "ei-ceramic-steam-assembler" then
          next_recipe = "ei-ceramic"
        end
        if next_recipe and force.recipes[next_recipe] and restore_recipe(machine, next_recipe, quality) then
          restored = restored + 1
        end
      end
    end
  end
  return restored
end

function M.run(force, is_new_game)
  if not (force and force.valid) or force.name == "enemy" or force.name == "neutral" then return end
  storage.rxr_migrations = storage.rxr_migrations or {}
  local states = storage.rxr_migrations
  local state = states[force.index]
  -- Force indices can be reused after a merge. The stored LuaForce becomes
  -- invalid when it disappears. Never inherit a deleted team's migration.
  if not state or not state.force.valid or state.force ~= force then
    state = {force = force, notified = {}, existing = not is_new_game and game.tick > 0}
    if state.existing then
      state.folded = migrate_research(force)
      state.restored = migrate_machines(force)
    end
    states[force.index] = state
  end
  sync_recipes(force)
end

function M.notify(player)
  if not (player and player.valid and player.connected) then return end
  science.notify(player)
  local state = storage.rxr_migrations and storage.rxr_migrations[player.force.index]
  if not state or not state.existing or state.notified[player.index] then return end
  player.print({"rxr-migration.summary", state.folded, state.restored})
  state.notified[player.index] = true
end

return M
