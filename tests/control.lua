-- This helper belongs to a separate, temporary test mod. It never ships.
local packs = {"ei-electricity-age-tech", "ei-alien-computer-age-tech",
               "ei-quantum-age-tech", "ei-black-hole-exotic-age-tech"}
local expected = {3140, 3100, 2480, 40}
local id = "razi-expansion-resonance"
local links = require("__razi-expansion-resonance__.prototypes.tech-links")
local archive = require("__razi-expansion-resonance__.shared.archive")
local guide = require("__razi-expansion-resonance__.scripts.guide")
local migration = require("__razi-expansion-resonance__.scripts.migration")

script.on_event(defines.events.on_tick, function()
  if storage.done then return end
  storage.done = true
  local f, failures = game.forces.player, {}
  local report = {failures=failures, version=script.active_mods[id],
                  ei=script.active_mods["exotic-space-industries-razi"],
                  uk=script.active_mods["razi-protocol-uk"] or false}
  local function check(ok, msg) if not ok then failures[#failures+1] = msg end end
  local seen, count, need = {}, 0, {}
  local function visit(tech)
    if seen[tech.name] then return end
    seen[tech.name], count = true, count + 1
    for _, p in pairs(tech.prerequisites) do visit(p) end
    if tech.name:match("^ei%-") or tech.name:match("^rxr%-") then
      for _, i in pairs(tech.research_unit_ingredients) do
        need[i.name] = (need[i.name] or 0) + tech.prototype.research_unit_count * i.amount
      end
    end
  end
  visit(f.technologies["razi-convergence-ignition"])
  report.ancestors = count - 1
  check(count == 718, "unexpected ignition closure " .. (count - 1))
  check(seen["ei-gaia"] and seen["rxr-certification"], "missing certification or Gaia")
  check(not seen["planet-discovery-nexus"] and not seen["ei-black-hole"], "optional world gate")
  report.bills = {}
  for i, p in ipairs(packs) do
    check(need[p] == expected[i], p .. " demand " .. tostring(need[p]))
    report.bills[i] = need[p]
  end
  local total = 0
  for recipe, owners in pairs(links.unlocks) do
    local unlocked = false
    for _, owner in ipairs(owners) do
      unlocked = unlocked or f.technologies[owner].researched
    end
    local r = f.recipes[recipe]
    check(r and r.enabled == unlocked, "unlock mismatch " .. recipe)
    if recipe:match("^rxr%-") then
      total = total + 1
      check(r and r.prototype.maximum_productivity == 0, "productivity " .. recipe)
    end
  end
  report.new_recipes = total
  check(total == 16, "number of new recipes")
  local hidden = 0
  for name in pairs(archive.hidden) do
    local r = f.recipes[name]
    if r then
      hidden = hidden + 1
      check(r.prototype.hidden and not r.enabled, "retired " .. name)
    end
  end
  report.archived = hidden
  -- Re-enter the migration with the same force to catch non-idempotent
  -- changes. This helper has a separate storage namespace from the mod.
  local function state()
    local recipes, researched, queue = {}, {}, {}
    for n, r in pairs(f.recipes) do if r.enabled then recipes[#recipes+1] = n end end
    for n, t in pairs(f.technologies) do if t.researched then researched[#researched+1] = n end end
    for _, t in ipairs(f.research_queue) do queue[#queue+1] = t.name end
    table.sort(recipes)
    table.sort(researched)
    return helpers.table_to_json({recipes,researched,queue,f.research_progress})
  end
  local before = state()
  migration.run(f,false)
  migration.run(f,false)
  report.repeat_sync = before == state()
  check(report.repeat_sync,"research state changed on second sync")
  if game.players[1] then
    -- Use a test-owned toggle to exercise the actual guide code under the
    -- helper's mod ID. Never touch another mod's live GUI or the real save.
    local player = game.players[1]
    local button = player.gui.top.add{type="button",name="rxr_guide_toggle"}
    local event = {player_index=player.index,element=button}
    guide.click(event)
    local frame = player.gui.screen.rxr_guide_window
    check(frame and frame.pages and #frame.pages.tabs == 3, "guide tabs")
    if frame then
      guide.refresh(player)
      guide.click(event)
      report.guide = not frame.valid
      check(report.guide,"guide did not close")
    end
    button.destroy()
  end
  -- Only the disposable benchmark map is modified. Ask the real engine to
  -- bind each recipe, including the two fluid ports on the synthesizer.
  local trial = game.create_surface("rxr-machines", {width=96,height=96})
  trial.request_to_generate_chunks({0,0},1)
  trial.force_generate_chunk_requests()
  local tests = {
    ["rxr-packager"]={"rxr-processor","rxr-wire","rxr-ecu","rxr-conductor"},
    ["rxr-matrix-bench"]={"rxr-matrix","rxr-magnet","rxr-field","rxr-final"},
    ["ei-small-simulator"]={"rxr-sim-batch"},
    ["ei-data-center"]={"rxr-report"},
    ["ei-resonance-synthesizer"]={"rxr-reseed"},
    ["ei-bio-chamber"]={"rxr-seed"},
    ["chemical-plant"]={"rxr-crystal","rxr-nucleation",packs[2]},
    ["assembling-machine-3"]={"rxr-packager","rxr-matrix-bench",packs[1],packs[3]},
    ["ei-nano-factory"]={packs[4]}
  }
  local bound = 0
  for machine, recipes in pairs(tests) do
    for _, recipe in ipairs(recipes) do
      local r = f.recipes[recipe]
      local conditions = r.prototype.surface_conditions or {}
      trial.set_property("pressure",1000)
      trial.set_property("solar-power",100)
      for _, condition in pairs(conditions) do
        local prop = condition.property
        local key = type(prop)=="string" and prop or prop.name
        local value = trial.get_property(key)
        if condition.min and value < condition.min then value = condition.min end
        if condition.max and value > condition.max then value = condition.max end
        trial.set_property(key,value)
      end
      local previously = r.enabled
      r.enabled = true
      local entity = trial.create_entity{name=machine,position={0,0},force=f}
      if entity then
        entity.set_recipe(recipe)
        local result = entity.get_recipe()
        check(result and result.name==recipe, "assignment failed " .. machine .. "/" .. recipe)
        if result and result.name==recipe then bound=bound+1 end
        entity.destroy()
      else
        check(false,"could not spawn " .. machine)
      end
      r.enabled = previously
    end
  end
  report.machine_assignments = bound
  check(bound==20,"incomplete machine checks")
  report.nauvis = {}
  for _, n in ipairs{"ei-deep-drill","ei-crystal-accumulator","ei-farstation"} do
    report.nauvis[n] = game.surfaces.nauvis.count_entities_filtered{name=n,force=f}
  end
  helpers.write_file("rxr.json", helpers.table_to_json(report), false)
end)
