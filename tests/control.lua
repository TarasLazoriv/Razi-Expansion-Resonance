-- This helper belongs to a separate, temporary test mod. It never ships.
local packs = {"ei-electricity-age-tech", "ei-alien-computer-age-tech",
               "ei-quantum-age-tech", "ei-black-hole-exotic-age-tech"}
local expected = {3140, 3100, 2480, 40}
local id = "razi-expansion-resonance"
local links = require("__razi-expansion-resonance__.prototypes.tech-links")
local archive = require("__razi-expansion-resonance__.shared.archive")
local guide = require("__razi-expansion-resonance__.scripts.guide")
local migration = require("__razi-expansion-resonance__.scripts.migration")
local test_science = require("science")

-- Isolated test surfaces copy real planetary properties, never the recipe's
-- required values. Supply one bill of materials and check actual products.
local function workshop(name)
  local trial = game.create_surface("rxr-"..name, {width=128,height=128})
  trial.request_to_generate_chunks({0,0},2)
  trial.force_generate_chunk_requests()
  for key, value in pairs(prototypes.space_location[name].surface_properties or {}) do
    trial.set_property(key,value)
  end
  return trial
end

local function write_report()
  helpers.write_file("rxr.json", helpers.table_to_json(storage.report), false)
end

local function simulate()
  local report = storage.report
  local count, waiting = 0, {}
  for _, job in ipairs(storage.jobs) do
    local machine = job.machine
    if not job.finished and machine.valid then
      machine.energy = 1e9
      local inv = machine.get_output_inventory()
      if (job.fluid and machine.get_fluid_count(job.product) >= job.amount - 0.001) or
         (not job.fluid and inv and inv.get_item_count(job.product) >= job.amount) then
        job.finished = true
      end
    end
    if job.finished then count = count + 1
    else waiting[#waiting+1] = job.id .. " status " .. tostring(machine.valid and machine.status) end
  end
  if #waiting==0 or game.tick-storage.start>=11000 then
    for _, reason in pairs(waiting) do
      table.insert(report.failures, "No finished batch for "..reason)
    end
    report.production_cycles = count
    storage.jobs = nil
    write_report()
  end
end

script.on_event(defines.events.on_tick, function()
  if storage.jobs then simulate() return end
  if storage.done then return end
  storage.done = true
  local f, failures = game.forces.player, {}
  local report = {failures=failures, version=script.active_mods[id],
                  ei=script.active_mods["exotic-space-industries-razi"],
                  uk=script.active_mods["razi-protocol-uk"] or false}
  local function check(ok, msg) if not ok then failures[#failures+1] = msg end end
  if game.tick>0 then
    local stock = game.create_surface("rxr-stock-check",{width=96,height=96})
    stock.request_to_generate_chunks({0,0},1)
    stock.force_generate_chunk_requests()
    report.science = test_science(stock)
  end
  check(not script.active_mods["razi-protocol-balance"] and not script.active_mods["razi-resonance-transfer"],
    "legacy add-on still active")
  if script.active_mods["rxr-ore-fixture"] then
    report.ore_migration = remote.call("rxr-ore-fixture", "check")
  end
  if script.active_mods.Milestones then
    local presets = remote.call("razi-expansion-resonance-milestones","milestones_presets")
    local objectives = 0
    for _, target in ipairs(presets["Razi Expansion - Resonance"].milestones) do
      if target.type~="group" then
        local p = target.type=="item" and prototypes.item[target.name] or prototypes.technology[target.name]
        check(p and not p.hidden and not archive.locked[target.name], "retired milestone "..target.name)
        objectives=objectives+1
      end
    end
    report.milestones = objectives
    check(objectives==27,"missing Milestones objectives")
  end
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
  check(count == 717, "unexpected ignition closure " .. (count - 1))
  check(seen["ei-gaia"] and seen["rxr-certification"], "missing certification or Gaia")
  check(not seen["planet-discovery-nexus"] and not seen["ei-black-hole"], "optional world gate")
  local lab_sets = {}
  for _, lab in pairs(prototypes.get_entity_filtered{{filter="type",type="lab"}}) do
    if not settings.startup["rxr-prepare-labs"].value then
      for _, pack in pairs(lab.lab_inputs or {}) do
        check(not archive.retired[pack], "stale lab input "..lab.name.." "..pack)
      end
    end
    if not lab.hidden and not archive.locked[lab.name] then
      local allowed = {}
      for _, entry in pairs(lab.lab_inputs or {}) do allowed[entry] = true end
      lab_sets[#lab_sets+1] = allowed
    end
  end
  local tested = 0
  for name, tech in pairs(f.technologies) do
    if (name:match("^ei%-") or name:match("^rxr%-")) and tech.enabled and
        not tech.prototype.hidden and next(tech.research_unit_ingredients) then
      local served = false
      for _, allowed in ipairs(lab_sets) do
        local ok = true
        for _, p in pairs(tech.research_unit_ingredients) do
          if not allowed[p.name] then ok=false break end
        end
        if ok then served=true break end
      end
      check(served,"no lab can accept all packs for "..name)
      tested = tested+1
    end
  end
  report.lab_combinations = tested
  check(tested==187,"unexpected laboratory research count " .. tested)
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
  check(total == 17, "number of new recipes")
  for _, recipe in ipairs{"ei-charcoal","ei-coke","ei-coke-charcoal"} do
    check(f.recipes[recipe].enabled == f.technologies["ei-coke-processing"].researched, "unlock mismatch "..recipe)
  end
  report.electric_dryer_unlocked = f.recipes["rxr-electric-dryer"].enabled
  report.coke_furnace_unlocked = f.recipes["ei-coke-furnace"].enabled
  report.coke_furnaces = 0
  for _, surface in pairs(game.surfaces) do
    report.coke_furnaces = report.coke_furnaces + surface.count_entities_filtered{name="ei-coke-furnace",force=f}
  end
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
      -- Verify the count actually shown, including saved progress. Keep the
      -- current research and any unrelated queued work unchanged.
      local cert = player.force.technologies["rxr-certification"]
      if not cert.researched and not player.force.technologies["razi-convergence-ignition"].researched
          and not (player.force.current_research and player.force.current_research.name == cert.name) then
        local saved = cert.saved_progress
        cert.saved_progress = 0.25
        guide.refresh(player)
        local function inspect(element)
          if element.type == "label" then
            local caption = element.caption
            if type(caption) == "table" and caption[1] == "rxr-guide.test" then
              report.guide_remaining = tonumber(caption[2])
              check(tonumber(caption[3])==cert.research_unit_count,"certification total")
            end
          end
          for _, child in pairs(element.children) do inspect(child) end
        end
        inspect(frame)
        check(report.guide_remaining == math.ceil(0.75 * cert.research_unit_count), "certification remaining")
        cert.saved_progress = saved
      end
      guide.refresh(player)
      guide.click(event)
      report.guide = not frame.valid
      check(report.guide,"guide did not close")
    end
    button.destroy()
  end
  -- Only the disposable benchmark map is modified. Ask the real engine to
  -- bind each recipe, including the two fluid ports on the synthesizer.
  local surfaces = {nauvis=workshop("nauvis"), Gaia=workshop("Gaia"), vesta=workshop("vesta")}
  -- Check every relocated job on its destination. Planet samples must
  -- still bind on the correct world, with each world's own conditions.
  local destinations = {
    ["ei-growing"]="el_grower", ["ei-arc-furnace"]="el_arc_furnace",
    ["ei-purifier"]="el_purifier", ["ei-casting"]="el_caster", ["ei-coke-furnace"]="stone-furnace",
    ["ei-crushing"]="electric-crusher", ["ei-advanced-chem-plant"]="chemical-plant",
    ["ei-advanced-refinery"]="oil-refinery"
  }
  local transfers = 0
  for name, r in pairs(f.recipes) do
    local target = name == "rxr-report" and "ei-small-simulator" or nil
    for _, category in pairs(r.categories) do target = target or destinations[category] end
    if target and not r.hidden then
      local planet = name:match("^ei%-planet%-sample%-(.+)$") or "nauvis"
      if planet == "gaia" then planet = "Gaia" end
      if not surfaces[planet] then surfaces[planet] = workshop(planet) end
      local entity = surfaces[planet].create_entity{name=target, position={0,0}, force=f}
      local enabled = r.enabled
      r.enabled = true
      entity.set_recipe(name)
      local assigned = entity.get_recipe()
      check(assigned and assigned.name==name, "cannot transfer " .. name .. " to " .. target .. " on " .. planet)
      if assigned and assigned.name==name then transfers = transfers+1 end
      entity.destroy()
      r.enabled = enabled
    end
  end
  report.transferred = transfers
  check(transfers==70,"unexpected number of transferred recipes " .. transfers)
  local gaia = {["rxr-seed"]=true, ["rxr-matrix"]=true, ["rxr-reseed"]=true, [packs[2]]=true}
  storage.jobs, storage.report, storage.start = {}, report, game.tick
  local tests = {
    ["rxr-packager"]={"rxr-processor","rxr-wire","rxr-ecu","rxr-conductor"},
    ["rxr-matrix-bench"]={"rxr-matrix","rxr-magnet","rxr-field","rxr-final"},
    ["ei-small-simulator"]={"rxr-sim-batch","rxr-report"},
    ["ei-data-center"]={"rxr-report"},
    ["ei-resonance-synthesizer"]={"rxr-reseed"},
    ["ei-bio-chamber"]={"rxr-seed"},
    ["chemical-plant"]={"rxr-crystal","rxr-nucleation",packs[2],"ei-ceramic-water","ei-petroleum-reforming","ei-plasma-cube","ei-plastic-crushed-coke"},
    ["oil-refinery"]={"ei-bio-rocket-fuel"},
    ["electric-crusher"]={"ei-crushed-copper"},
    ["big-crusher"]={"ei-crushed-neodym"},
    ["el_purifier"]={"ei-pure-crushed-neodym","el_dirty_water_vent_2","el_dirty_water_landfill"},
    ["rxr-electric-dryer"]={"moist-stromatolite-remnant-desiccation"},
    ["el_arc_furnace"]={"ei-molten-neodym"},
    ["el_caster"]={"ei-cast-neodym-ingot","el_cast_pure_steel"},
    ["ei-arc-furnace"]={"el_arc_pure_iron"},
    ["ei-caster"]={"el_cast_pure_copper"},
    ["el_grower"]={"ei-high-energy-crystal-growing"},
    ["ei-metalworks-1"]={"ei-iron-mechanical-parts-metalworks"},
    ["assembling-machine-3"]={"rxr-packager","rxr-matrix-bench","rxr-electric-dryer",packs[1],packs[3],"empty-ei-dirty-water-barrel","empty-kr-dirty-water-barrel",
                               "el_arc_pure_iron-barrel","empty-el_arc_pure_copper-barrel","fi_flourite","el_lithium_ore"},
    ["ei-nano-factory"]={packs[4]},
    ["kr-crusher"]={"ei-crushed-iron", "ei-crushed-iron-mechanical-parts", "ei-crushed-coke"}
  }
  for _, machine in ipairs{"stone-furnace","steel-furnace","electric-furnace","industrial-furnace",
                           "kr-advanced-furnace","ei-coke-furnace"} do
    tests[machine] = {"ei-charcoal","ei-coke","ei-coke-charcoal"}
  end
  for _, m in ipairs{"iron","copper"} do
    for _, recipe in ipairs{"ei-"..m.."-chunk-purifier", "el_purify_"..m, "razi-purify-enriched-"..m} do
      table.insert(tests.el_purifier,recipe)
    end
    table.insert(tests["electric-furnace"],"ei-"..m.."-ingot-pure-smelting")
    table.insert(tests.el_arc_furnace,"ei-molten-"..m.."-plate")
    table.insert(tests.el_arc_furnace,"el_arc_pure_"..m)
    table.insert(tests.el_arc_furnace,"ei-molten-"..m.."-mechanical-parts")
    table.insert(tests.el_caster,"el_cast_pure_"..m)
  end
  tests.foundry = {"casting-iron","casting-copper","casting-pickled-iron","casting-pickled-copper",
    "casting-iron-gear-wheel","casting-iron-stick","casting-copper-cable",
    "casting-pickled-iron-gear-wheel","casting-pickled-iron-stick","casting-pickled-copper-cable",
    "casting-tin","casting-gold","casting-molybdenum","platin-plate"}
  for _, m in ipairs{"tin","lead","titanium","gold","molybdenum","platinum"} do
    table.insert(tests.el_arc_furnace,"razi-arc-purified-"..m)
    table.insert(tests.el_caster,"razi-cast-"..m)
  end
  for _, m in ipairs{"tin","lead","titanium"} do
    table.insert(tests.el_purifier,"razi-purify-enriched-"..m)
  end
  local bound = 0
  for machine, recipes in pairs(tests) do
    for _, recipe in ipairs(recipes) do
      local r = f.recipes[recipe]
      local trial = gaia[recipe] and surfaces.Gaia or recipe=="rxr-magnet" and surfaces.vesta or surfaces.nauvis
      for _, condition in pairs(r.prototype.surface_conditions or {}) do
        local prop = condition.property
        local key = type(prop)=="string" and prop or prop.name
        local value = trial.get_property(key)
        check((not condition.min or value >= condition.min) and (not condition.max or value <= condition.max),
              recipe .. " incompatible with " .. trial.name .. "/" .. key)
      end
      r.enabled = true
      local pos = {-50 + 10*(bound % 11), -50 + 10*math.floor(bound/11)}
      local entity = trial.create_entity{name=machine,position=pos,force=f}
      if entity then
        if entity.type~="furnace" then
          entity.set_recipe(recipe)
          local result = entity.get_recipe()
          check(result and result.name==recipe, "assignment failed " .. machine .. "/" .. recipe)
        end
        -- Supply fuel separately so wood and coal go into the ingredient slot.
        if entity.burner then
          check(entity.get_fuel_inventory().insert{name="coal",count=2} > 0, "fuel rejected "..machine)
        end
        -- Two ordinary crafts in the foundry must deliver three batches,
        -- including the +50% innate bonus, with no modules supplied.
        local batches = machine=="foundry" and 2 or 1
        for _, i in pairs(r.ingredients) do
          local required = i.amount*batches
          local inserted
          if i.type=="fluid" then
            inserted=entity.insert_fluid{name=i.name, amount=required, temperature=prototypes.fluid[i.name].default_temperature}
          elseif entity.burner then
            inserted=entity.get_inventory(defines.inventory.crafter_input).insert{name=i.name,count=required}
          else
            inserted=entity.insert{name=i.name,count=required}
          end
          check(inserted>=required-0.001, recipe .. " did not accept " .. i.name .. " (".. inserted .. "/" .. required .. ")")
        end
        local p = r.products[1]
        -- Check the washers' solid output and the dryer's guaranteed steam, not its random peat.
        for _, product in pairs(r.products) do
          if machine=="rxr-electric-dryer" and product.name=="steam" then p=product end
          if product.name=="el_pure_iron" or product.name=="el_pure_copper" or product.name:find("^razi%-purified%-") then p=product end
        end
        if machine=="rxr-electric-dryer" then
          check(p.name=="steam" and p.amount==200, "dryer steam output")
        end
        local expected_amount = p.amount * (machine=="foundry" and 3 or 1)
        table.insert(storage.jobs, {machine=entity,id=recipe,product=p.name,amount=expected_amount,fluid=p.type=="fluid"})
        entity.energy = 1e9
        bound=bound+1
      else
        check(false,"could not spawn " .. machine)
      end
    end
  end
  report.machine_assignments = bound
  check(bound==112,"incomplete machine checks")
  report.nauvis = {}
  for _, n in ipairs{"ei-deep-drill","ei-crystal-accumulator","ei-farstation"} do
    report.nauvis[n] = game.surfaces.nauvis.count_entities_filtered{name=n,force=f}
  end
  write_report()
end)
