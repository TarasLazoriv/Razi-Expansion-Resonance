-- Disposable benchmark only. Accelerate one eligible node at a time. Never
-- change technology.enabled, recipe.enabled, or the prerequisites of a node.
local target = "razi-convergence-ignition"
local expedition = require("__razi-protocol__.scripts.convergence.deep_space_expedition")
local galaxy = require("__razi-protocol__.lib.galactic_catalog")
local dyson = require("__razi-protocol__.scripts.dyson.runtime")
local trials = require("__razi-protocol__.scripts.compatibility.nexus-bosses.trials")
local function locations(f)
  local out={}
  for n in pairs(prototypes.space_location) do
    if f.is_space_location_unlocked(n) then out[n]=true end
  end
  return out
end
local function start(f)
  local r={version=script.active_mods["razi-expansion-resonance"],razi=script.active_mods["razi-protocol"],
    initial={},recipes={},required={},order={},triggers={},events=0,queued=0,accelerated=0,blocked={},skipped={}}
  storage.report=r
  r.start_locations=locations(f)
  for n,t in pairs(f.technologies) do if t.researched then r.initial[n]=true end end
  for n,v in pairs(f.recipes) do if v.enabled and not v.hidden then r.recipes[n]=true end end
  local seen={}
  local function visit(t)
    if seen[t.name] then return end
    seen[t.name]=true
    for _,p in pairs(t.prerequisites) do visit(p) end
    table.insert(r.required,t.name)
  end
  visit(f.technologies[target])
  r.main_count=#r.required
  for _,id in ipairs{"planet-discovery-nexus","nexus-convergence","nexus-silence","razi-convergence-witness-network"} do
    if f.technologies[id] then visit(f.technologies[id]) end
  end
  local destinations,charted=expedition.targets()
  r.destinations,r.charted={},charted
  for _,d in ipairs(destinations) do
    r.destinations[d.id]={}
    for id,t in pairs(f.technologies) do
      for _,e in pairs(t.prototype.effects) do
        if e.type=="unlock-space-location" and e.space_location==d.id and not t.prototype.hidden then
          table.insert(r.destinations[d.id],id)
          if not r.start_locations[d.id] then visit(t) end
        end
      end
    end
  end
  -- Production branches found by the independent recipe solver.
  -- Alternatives for this run, not new prerequisites of ignition.
  r.core_count=#r.required
  for _,id in ipairs{
    "particulate-science-pack","ei-steam-crusher","ferrum-advanced-rare-earth-processing",
    "fi_modules_1_tech","fluid-wagon","foliax-research-transportation-one",
    "linox-technology_tungsten-processing","planetaris-heavy-glass","quality-module-3",
    "radar","s1_algea_filtering","s1_sandceramicmesh","s1_vestan_char","tinker-tech-advanced",
    "rabbasca-warp-stabilizer-powerspike-4-unlock","crusher","kr-steel-fluid-handling",
    "kr-enriched-ores","obsidiax-welcome","ei-burner-heater",
  } do visit(f.technologies[id]) end
  local route=r.required
  r.required,seen={},{}
  for i=r.core_count+1,#route do visit(f.technologies[route[i]]) end
  for i=1,r.core_count do visit(f.technologies[route[i]]) end
  r.ever={}
  f.research_queue={}
end
local function ready(t)
  if not t.enabled or t.prototype.hidden then return false end
  for _,p in pairs(t.prerequisites) do if not p.researched then return false end end
  return true
end
local function finish(f)
  local r=storage.report
  r.final,r.unlocked,r.blocked={},{},{}
  for n,t in pairs(f.technologies) do if t.researched then r.final[n]=true end end
  for _,n in ipairs(r.required) do
    if not r.final[n] then
      local t=f.technologies[n]
      local missing={}
      for id,p in pairs(t.prerequisites) do if not p.researched then table.insert(missing,p.name) end end
      r.blocked[n]={enabled=t.enabled,parents=missing,hidden=t.prototype.hidden}
    end
  end
  for n,v in pairs(f.recipes) do if v.enabled and not v.hidden then r.unlocked[n]=true end end
  r.ignition=f.technologies[target].researched
  r.end_locations=locations(f)
  r.systems={}
  for n in pairs(r.end_locations) do
    local system=galaxy.system(n)
    if system and game.planets[n] then r.systems[system]=n end
  end
  r.receivers=dyson.resolve_receiver_names(prototypes)
  local nexus=trials.snapshot(f)
  r.trials=nexus and nexus.total or 0
  r.tick_count=game.tick-storage.start
  helpers.write_file("route.json",helpers.table_to_json(r),false)
  log("[rxr-check] Route complete: "..#r.order.." advanced, ignition="..tostring(r.ignition))
  storage.done=true
end
script.on_event(defines.events.on_research_finished,function(event)
  local r=storage.report
  if r and event.research.force==game.forces.player then
    r.events=r.events+1
    for _,e in pairs(event.research.prototype.effects) do
      if e.type=="unlock-recipe" and event.research.force.recipes[e.recipe].enabled then
        r.ever[e.recipe]=true
      end
    end
  end
end)
script.on_event(defines.events.on_tick,function()
  if storage.done then return end
  local f=game.forces.player
  if not storage.start then storage.start=game.tick start(f) end
  local r=storage.report
  if storage.last then
    local t=f.technologies[storage.last]
    if not t.researched then
      t.researched=true
      r.accelerated=r.accelerated+1
    end
    storage.last=nil
  end
  if game.tick-storage.start>1070 then finish(f) return end
  for _,id in ipairs(r.required) do
    local t=f.technologies[id]
    if not t.researched and not r.skipped[id] and ready(t) then
      if t.prototype.research_trigger then
        r.triggers[#r.triggers+1]=id
        t.researched=true
      else
        if f.current_research then f.research_queue={} end
        -- Linox cancels this research unless a hub is actually in orbit.
        if id=="linox-technology_exploring-linox-landing-site" then
          local planet="linox-planet_linox"
          assert(f.is_space_location_unlocked(planet),"Linox still locked")
          local test_platform=assert(f.create_space_platform{
            name="RXR orbital test",planet=planet,starter_pack="space-platform-starter-pack"})
          test_platform.apply_starter_pack(true)
          r.linox_orbit=test_platform.hub~=nil and test_platform.space_location.name==planet
          assert(r.linox_orbit)
        end
        local ok=f.add_research(id)
        if not (ok and f.current_research and f.current_research.name==id) then
          r.skipped[id]=true
          return
        end
        r.queued=r.queued+1
        f.research_progress=1
        storage.last=id
      end
      table.insert(r.order,id)
      storage.idle=0
      if #r.order%100==0 then log("[rxr-check] Research "..#r.order.." "..id) end
      return
    end
  end
  storage.idle=(storage.idle or 0)+1
  if storage.idle>=125 then finish(f) end
end)
