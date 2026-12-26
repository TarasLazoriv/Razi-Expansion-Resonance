-- Used only by transfer.py on copies. No save-specific data ships with Resonance.
local scaled = {
  el_arc_pure_iron="molten-iron", el_arc_pure_copper="molten-copper",
  ["razi-arc-tin"]="molten-tin", ["razi-arc-gold"]="molten-gold",
  ["razi-arc-molybdenum"]="molybdenum-molten", ["razi-arc-platinum"]="molten-platin"
}
local hosts = {"pipe","pipe-to-ground","pump","storage-tank","fluid-wagon","assembling-machine",
               "furnace","mining-drill","boiler","generator","infinity-pipe"}
local function scan()
  local totals, buffers = {}, {}
  for _, target in pairs(scaled) do totals[target] = 0 end
  for _, surface in pairs(game.surfaces) do
    for _, e in pairs(surface.find_entities_filtered{type=hosts,force="player"}) do
      for i=1,e.fluids_count do
        local f = e.get_fluid(i)
        if f and f.amount>0 then
          local target = scaled[f.name]
          local name = target or f.name:gsub("^ei%-molten%-","molten-")
          if totals[name] then
            local qty = target and f.amount/10 or f.amount
            totals[name] = totals[name]+qty
            if target and (e.name=="el_caster" or e.name=="el_arc_furnace") then
              local recipe = e.get_recipe()
              if recipe then
                buffers[#buffers+1] = {unit=e.unit_number, machine=e.name, surface=surface.index,
                  x=e.position.x,y=e.position.y,index=i,recipe=recipe.name,fluid=name,amount=qty}
              end
            end
          end
        end
      end
    end
  end
  return totals,buffers
end

local function run()
  local seed = game.surfaces.nauvis.map_gen_settings.seed
  if not snapshot then
    local totals, buffers = scan()
    helpers.write_file("buffers.json",helpers.table_to_json{
      tick=game.tick, seed=seed, totals=totals, buffers=buffers},false)
    return
  end
  -- Never credit a later save, a different world or an already converted stock.
  if seed~=snapshot.seed or game.tick~=snapshot.tick then return end
  local totals = scan()
  local pending, missing = {}, {}
  for _, b in ipairs(snapshot.buffers) do
    local surface = game.surfaces[b.surface]
    local e = surface and surface.find_entity(b.machine,{b.x,b.y})
    if not e or not e.valid or e.unit_number~=b.unit or e.surface.index~=b.surface or e.name~=b.machine
      or e.position.x~=b.x or e.position.y~=b.y or e.force.name~="player"
      or not e.get_recipe() or e.get_recipe().name~=b.recipe then
      log("[transfer] machine mismatch "..b.unit)
      return
    end
    local current = e.get_fluid(b.index)
    if not current or current.amount==0 then
      missing[b.fluid] = (missing[b.fluid] or 0) + b.amount
      pending[#pending+1] = {entity=e,box=b}
    elseif current.name~=b.fluid or math.abs(current.amount-b.amount)>0.001 then
      log("[transfer] unexpected residual in "..b.unit.." "..helpers.table_to_json(current))
      return
    end
  end
  log("[transfer] totals "..helpers.table_to_json(totals).." missing "..helpers.table_to_json(missing))
  for name,expected in pairs(snapshot.totals) do
    if math.abs(expected-totals[name]-(missing[name] or 0))>0.001 then
      log("[transfer] metal balance mismatch "..name)
      return
    end
  end
  for _, job in ipairs(pending) do
    local b=job.box
    local qty=job.entity.set_fluid(b.index,{name=b.fluid,amount=b.amount,
      temperature=prototypes.fluid[b.fluid].default_temperature})
    assert(math.abs(qty-b.amount)<0.001,"Transfer capacity mismatch")
  end
  local after = scan()
  for name, expected in pairs(snapshot.totals) do
    assert(math.abs(expected-after[name])<=0.001,"Transfer stock mismatch "..name)
  end
  log("[transfer] verified "..#pending.." of "..#snapshot.buffers.." buffers")
  game.print({"transfer.done",#pending})
end

script.on_event(defines.events.on_tick,function()
  script.on_event(defines.events.on_tick,nil)
  if storage.completed then return end
  storage.completed=true
  run()
end)
