-- All estimates are on demand. Nothing scans surfaces, item networks or inventories.
local mod_gui = require("mod-gui")
local guide = {}
local toggle, window, note = "rxr_guide_toggle", "rxr_guide_window", "rxr_guide_note"
local ignition = "razi-convergence-ignition"
local certification = "rxr-certification"
local packs = {
  {"ei-electricity-age-tech", 5},
  {"ei-alien-computer-age-tech", 10},
  {"ei-quantum-age-tech", 8},
  {"ei-black-hole-exotic-age-tech", 2}
}

-- For locked recipes the guide opens their technology even when the player
-- hides locked prototypes in Factoriopedia. Most recipes share their tech ID.
local unlock = {
  [packs[1][1]]="ei-electricity-age", [packs[3][1]]="ei-quantum-age",
  [packs[4][1]]="ei-black-hole-exploration", ["ei-alien-console-repair"]="ei-gaia",
  ["ei-drill-fluid"]="ei-deep-mining", ["ei-sulfur-acidic-water"]="ei-electricity-age",
  ["ei-alien-resin-growing"]="ei-bio-chamber", ["ei-alien-seed-growing"]="ei-bio-chamber",
  ["ei-alien-seed-harvesting"]="ei-bio-chamber", ["rxr-seed"]="ei-bio-chamber",
  ["ei-resonance-data"]="ei-resonance-synthesizer", ["rxr-reseed"]="ei-resonance-synthesizer",
  ["rxr-matrix"]="rxr-resonance", ["rxr-crystal"]="ei-grower",
  ["rxr-nucleation"]="ei-high-energy-crystal", ["ei-condensed-cryodust"]="ei-cryodust",
  ["ei-exotic-assembler"]="ei-high-tech-parts", ["ei-high-tech-parts"]="ei-exotic-age",
  ["rxr-magnet"]="rxr-magnetics", ["rxr-ecu"]="rxr-control",
  ["rxr-report"]="ei-data-center", ["rxr-conductor"]="rxr-control",
  ["beetlejuice-tech-card"]="planet-discovery-cubium",
}

local function tr(key, ...)
  return {"rxr-guide." .. key, ...}
end

-- research_unit_count already includes the map multiplier. Round upward to
-- the next whole unit and avoid a spurious unit at floating point boundaries.
local function remaining(tech, current)
  if tech.researched then return 0 end
  local progress = current and current.name == tech.name and tech.force.research_progress or tech.saved_progress
  local exact = tech.research_unit_count * (1 - progress)
  if exact <= 0 then return 0 end
  return math.max(1, math.ceil(exact - 1e-7))
end

local function test_status(force)
  local test = force.technologies[certification]
  if test.researched then return tr("certified") end
  if force.technologies[ignition].researched then return tr("legacy") end
  return tr("test", remaining(test, force.current_research), test.research_unit_count)
end

-- Iterate the force's final prerequisite graph, counting shared branches once.
-- Researched nodes are stopping points, including grandfathered victories.
local function demand(force)
  local current = force.current_research
  local counts, seen = {}, {}
  for _, p in ipairs(packs) do counts[p[1]] = 0 end
  local function visit(tech)
    if not tech or seen[tech.name] or tech.researched then return end
    seen[tech.name] = true
    for _, prereq in pairs(tech.prerequisites) do visit(prereq) end
    for _, ingredient in pairs(tech.research_unit_ingredients) do
      if counts[ingredient.name] then
        local cycles = remaining(tech, current)
        counts[ingredient.name] = counts[ingredient.name] + cycles * ingredient.amount
      end
    end
  end
  visit(force.technologies[ignition])
  return counts
end

local function text(parent, caption, width, heading)
  local label = parent.add{type="label", caption=caption}
  label.style.single_line = false
  label.style.maximal_width = width
  if heading then
    label.style.font = "default-bold"
    label.style.font_color = {r=1, g=0.83, b=0.56}
    label.style.top_margin = 5
  end
  return label
end

local function recipe(parent, id)
  local proto = prototypes.recipe[id]
  if proto then
    local force = game.get_player(parent.player_index).force
    local target = force.technologies[unlock[id] or id]
    local locked = target and not target.researched and not force.recipes[id].enabled
    parent.add{type="sprite-button", sprite="recipe/" .. id, style="slot_button",
      tooltip=locked and tr("locked", proto.localised_name, target.localised_name) or tr("view-recipe", proto.localised_name),
      tags=locked and {rxr_technology=target.name} or {rxr_recipe=id}}
  end
end

local function topic(parent, width, key, ids, caption)
  text(parent, tr(key .. "-title"), width, true)
  text(parent, caption or tr(key), width)
  local row = parent.add{type="flow", direction="horizontal"}
  for _, id in ipairs(ids) do recipe(row, id) end
end

local function tech_link(parent, force, id, key)
  local tech = force.technologies[id]
  if not tech then return end
  local row = parent.add{type="flow", direction="horizontal"}
  row.style.vertical_align = "center"
  row.add{type="sprite-button", style="slot_button", sprite="technology/" .. id,
    tooltip=tr("view-tech", tech.localised_name), tags={rxr_technology=id}}
  local message = key or (tech.researched and "complete" or "pending")
  text(row, tr(message, tech.localised_name), 360)
end

local function supply(body, force, width)
  local counts, current = demand(force), force.current_research
  local active = current and tr("active", current.localised_name, math.floor(100 * force.research_progress))
    or tr("idle")
  text(body, active, width, true)
  local grid = body.add{type="table", column_count=4}
  grid.style.horizontal_spacing = 12
  grid.style.column_alignments[3] = "right"
  grid.style.column_alignments[4] = "right"
  grid.add{type="empty-widget"}
  text(grid, tr("science"), width-264, true)
  text(grid, tr("needed"), 100, true)
  text(grid, tr("batches"), 80, true)
  for _, p in ipairs(packs) do
    local id, batch = p[1], p[2]
    recipe(grid, id)
    text(grid, prototypes.item[id].localised_name, width-264)
    text(grid, tostring(counts[id]), 100)
    text(grid, tostring(math.ceil(counts[id]/batch)), 80)
  end
  text(body, tr("estimate"), width)
  if not force.technologies[ignition].researched then
    for _, id in ipairs({"ei-dark-age", "ei-steam-age", "ei-steam-power", "ei-electricity-age",
      "rxr-packaging", "ei-gaia", "ei-bio-chamber", packs[2][1], "ei-resonance-synthesizer",
      "rxr-resonance", "ei-quantum-age", "ei-black-hole-exploration"}) do
      local tech = force.technologies[id]
      if tech and not tech.researched then
        tech_link(body, force, id, id == "ei-bio-chamber" and "terminal-step" or "next-step")
        break
      end
    end
  end
  text(body, tr("milestones"), width, true)
  for _, id in ipairs({"ei-gaia", "rxr-resonance", "rxr-magnetics", "rxr-control", certification, ignition}) do
    tech_link(body, force, id)
  end
end

local function render(player, frame)
  local width = math.max(380, math.min(550, math.floor(player.display_resolution.width / player.display_scale) - 102))
  local height = math.max(220, math.min(570, math.floor(player.display_resolution.height / player.display_scale) - 155))
  local active_tab = frame.pages and frame.pages.selected_tab_index or 1
  if frame.pages then frame.pages.destroy() end
  local tabs = frame.add{type="tabbed-pane", name="pages"}
  local function page(key)
    local tab = tabs.add{type="tab", caption=tr(key)}
    local pane = tabs.add{type="scroll-pane", horizontal_scroll_policy="never",
      vertical_scroll_policy="auto"}
    pane.style.width = width+32
    pane.style.maximal_height = height
    tabs.add_tab(tab, pane)
    return pane
  end
  supply(page("supply"), player.force, width)
  local gaia = page("gaia")
  topic(gaia, width, "shipment", {"ei-alien-console-repair", "ei-drill-fluid", "ei-sulfur-acidic-water", "ei-deep-pumpjack"})
  topic(gaia, width, "terminal", {"ei-alien-console-repair", "ei-alien-console", "ei-bio-chamber"})
  topic(gaia, width, "resin", {"ei-alien-resin-growing", "ei-alien-seed-growing", "ei-alien-seed-harvesting", "rxr-seed", packs[2][1]})
  topic(gaia, width, "sample", {"ei-resonance-data", "rxr-reseed", "rxr-matrix"})
  local finish = page("finish")
  topic(finish, width, "crystals", {"rxr-crystal", "rxr-nucleation", "ei-high-energy-crystal-growing", "ei-destill-tower", "ei-condensed-cryodust"})
  topic(finish, width, "field", {"ei-matter-stabilizer", "ei-exotic-assembler", "ei-high-tech-parts"})
  topic(finish, width, "contracts", {"rxr-magnet", "rxr-ecu", "rxr-report", "rxr-conductor"})
  topic(finish, width, "test", {"kr-singularity-lab", packs[3][1], packs[4][1], "beetlejuice-tech-card"}, test_status(player.force))
  tech_link(finish, player.force, certification)
  tech_link(finish, player.force, ignition)
  tabs.selected_tab_index = active_tab
end

local function show(player)
  local frame = player.gui.screen.add{type="frame", name=window, direction="vertical"}
  local title = frame.add{type="flow", direction="horizontal"}
  title.style.vertical_align = "center"
  title.add{type="label", caption=tr("title"), style="frame_title", ignored_by_interaction=true}
  local grip = title.add{type="empty-widget", style="draggable_space_header"}
  grip.style.horizontally_stretchable = true
  grip.style.height = 24
  grip.drag_target = frame
  title.add{type="sprite-button", style="frame_action_button", sprite="utility/refresh",
    name="rxr_guide_update", tooltip=tr("refresh")}
  title.add{type="sprite-button", style="frame_action_button", sprite="utility/close",
    name="rxr_guide_close", tooltip=tr("close")}
  render(player, frame)
  frame.force_auto_center()
  player.opened = frame
end

function guide.refresh(player)
  local buttons = mod_gui.get_button_flow(player)
  if not buttons[toggle] then
    buttons.add{type="sprite-button", name=toggle, sprite="item/rxr-matrix",
      style=mod_gui.button_style, tooltip=tr("title")}
  end
  local frame = player.gui.screen[window]
  if frame then render(player, frame) end
end

function guide.click(event)
  local element = event.element
  if not (element and element.valid) or element.get_mod() ~= script.mod_name then return end
  local player = game.get_player(event.player_index)
  local frame = player.gui.screen[window]
  if element.name == toggle or element.name == "rxr_guide_close" then
    if frame then frame.destroy() elseif element.name == toggle then show(player) end
  elseif element.name == "rxr_guide_update" and frame then
    render(player, frame)
  elseif element.tags.rxr_recipe then
    local prototype = prototypes.recipe[element.tags.rxr_recipe]
    if prototype then player.open_factoriopedia_gui(prototype) end
  elseif element.tags.rxr_technology then
    player.open_technology_gui(element.tags.rxr_technology)
  end
end

-- Attach short contextual instructions to the machine, without chat spam.
function guide.opened(event)
  local entity = event.entity
  if not (entity and entity.valid) then return end
  local sample = entity.name == "ei-resonance-synthesizer"
  if not sample and entity.name ~= "ei-exotic-assembler" then return end
  local player = game.get_player(event.player_index)
  local gui = player.gui.relative
  if gui[note] then gui[note].destroy() end
  local frame = gui.add{type="frame", name=note, direction="vertical", caption=tr("title"),
    anchor={gui=defines.relative_gui_type.assembling_machine_gui, name=entity.name,
      position=defines.relative_gui_position.right}}
  text(frame, tr(sample and "sample" or "field"), 240)
  recipe(frame, sample and "rxr-reseed" or "ei-matter-stabilizer")
end

function guide.closed(event)
  local element = event.element
  if element and element.valid and element.name == window and element.get_mod() == script.mod_name then
    element.destroy()
  elseif event.entity then
    local frame = game.get_player(event.player_index).gui.relative[note]
    if frame then frame.destroy() end
  end
end

local alerts = {
  ["electricity"]="first", ["ei-electricity-age"]="first",
  ["ei-gaia"]="expedition", ["ei-high-tech-parts"]="field",
  ["razi-convergence-synchronization"]="test"
}
function guide.researched(event)
  local tech = event.research
  local force, key = tech.force, alerts[tech.name]
  if key and not event.by_script then
    storage.rxr_guide_alerts = storage.rxr_guide_alerts or {}
    local flags = storage.rxr_guide_alerts[force.index]
    -- A merged force's index can be reused by an unrelated new team.
    if not flags or flags.force ~= force then flags = {force=force} end
    if not flags[key] then
      flags[key] = true
      storage.rxr_guide_alerts[force.index] = flags
      force.print({"", "[item=rxr-matrix] ", key == "test" and test_status(force) or tr(key)})
    end
  end
  for _, player in pairs(force.connected_players) do
    local frame = player.gui.screen[window]
    if frame then render(player, frame) end
  end
end

return guide
