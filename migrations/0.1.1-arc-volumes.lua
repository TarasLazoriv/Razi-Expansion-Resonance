-- Includes first-time installs and upgrades from 0.1.0. Already migrated
-- stocks have a different ID, so they never get divided again. A rename alone would
-- multiply metal reserves by ten. Work on entire pipe networks, not tiles.
if not script.active_mods["razi-protocol"] then return end
local melts = require("shared.fluids").melts
local types = {"pipe","pipe-to-ground","storage-tank","pump","fluid-wagon","assembling-machine",
               "furnace","mining-drill","boiler","generator","infinity-pipe"}
local function convert(entity, index)
  local segment = entity.has_fluid_segment(index)
  local old = segment and entity.get_fluid_segment_fluid(index) or entity.get_fluid(index)
  if not old or not melts[old.name] then return end
  local target = melts[old.name]
  local new = {name=target,amount=old.amount/10,temperature=prototypes.fluid[target].default_temperature}
  local set = segment and entity.set_fluid_segment_fluid or entity.set_fluid
  local amount = set(index, new)
  if math.abs(amount-new.amount)>0.001 then
    error("Resonance could not migrate "..old.name.." in "..entity.name.." on "..entity.surface.name)
  end
end

for _, surface in pairs(game.surfaces) do
  local hosts = surface.find_entities_filtered{type=types}
  -- A pump may constrain a whole network. Switch filters before its contents.
  for _, entity in pairs(hosts) do
    if entity.type=="pump" then
      for i=1,entity.fluids_count do
        local filter = entity.get_fluid_filter(i)
        if filter and melts[filter.name] then entity.set_fluid_filter(i,melts[filter.name]) end
      end
    end
  end
  for _, entity in pairs(hosts) do
    for i=1,entity.fluids_count do convert(entity,i) end
  end
end
