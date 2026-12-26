local guide = require("scripts.guide")
local migration = require("scripts.migration")

local function synchronize()
  for _, force in pairs(game.forces) do
    if force.name ~= "enemy" and force.name ~= "neutral" then
      migration.run(force, false)
    end
  end
  for _, player in pairs(game.players) do
    guide.refresh(player)
    if player.connected then migration.notify(player) end
  end
end

local function refresh(event)
  local player = game.get_player(event.player_index)
  if not player then return end
  guide.refresh(player)
  if event.name == defines.events.on_player_joined_game then migration.notify(player) end
end

script.on_init(synchronize)
script.on_configuration_changed(synchronize)
script.on_event(defines.events.on_force_created, function(event)
  migration.run(event.force, true)
end)
script.on_event(defines.events.on_force_reset, function(event)
  migration.run(event.force, true)
end)
script.on_event(defines.events.on_forces_merged, function(event)
  migration.run(event.destination, false)
  for _, player in pairs(event.destination.players) do guide.refresh(player) end
end)
script.on_event({
  defines.events.on_player_created, defines.events.on_player_joined_game,
  defines.events.on_player_changed_force, defines.events.on_player_display_resolution_changed,
  defines.events.on_player_display_scale_changed,
}, refresh)
script.on_event(defines.events.on_gui_click, guide.click)
script.on_event(defines.events.on_gui_opened, guide.opened)
script.on_event(defines.events.on_gui_closed, guide.closed)
script.on_event(defines.events.on_research_finished, guide.researched)
