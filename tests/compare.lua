-- The two passes read the very same save, before any production tick.
script.on_event(defines.events.on_tick, function()
  if storage.done then return end
  storage.done = true
  local f = game.forces.player
  local result = {recipes={},technologies={},queue={},machines={},melts={},progress=f.research_progress}
  for name,r in pairs(f.recipes) do
    local entry = {enabled=r.enabled}
    if name:match("^razi%-") or name:match("^ei%-") or name:match("^rxr%-")
        or name:match("^el_") or name:match("^casting%-") then
      entry.ingredients,entry.products = r.ingredients,r.products
      entry.seconds = r.energy
    end
    result.recipes[name] = entry
  end
  for name,t in pairs(f.technologies) do
    result.technologies[name] = {t.researched,t.level,t.enabled}
  end
  for _,t in pairs(f.research_queue) do table.insert(result.queue,t.name) end
  local types = {"assembling-machine","furnace","storage-tank","pipe","pipe-to-ground","pump","fluid-wagon"}
  for _,s in pairs(game.surfaces) do
    for _,e in pairs(s.find_entities_filtered{type=types,force=f}) do
      if e.type=="assembling-machine" or e.type=="furnace" then
        local r = e.get_recipe()
        result.machines[tostring(e.unit_number)] = {e.name,r and r.name or "",e.crafting_progress}
      end
      for i=1,e.fluids_count do
        local fluid = e.get_fluid(i)
        if fluid and (fluid.name:find("molten",1,true) or fluid.name:match("^razi%-arc%-")) then
          local id = tostring(e.unit_number).."/"..i
          result.melts[id] = {fluid.name,fluid.amount}
        end
      end
    end
  end
  helpers.write_file("compare.json",helpers.table_to_json(result),false)
end)
