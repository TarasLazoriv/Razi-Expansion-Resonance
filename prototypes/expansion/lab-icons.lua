-- Factorio draws the first row at shift, keeping the holes from empty packs.
-- Design for a sparse first row on the dome as well as for all occupied slots.
local function grid(spec, count, cx, cy, width, height, cap)
  local cols, scale = 1, 0
  for n = 1, math.min(count, 255) do
    local size = math.min(width / n, height / math.ceil(count / n), cap)
    if size > scale or (size == scale and math.ceil(count / n) < math.ceil(count / cols)) then
      cols, scale = n, size
    end
  end
  local rows = math.ceil(count / cols)
  spec.max_icons_per_row = cols
  spec.max_icon_rows = rows
  spec.multi_row_initial_height_modifier = 0
  -- Factorio's vertical step is 1.1 times the scale at unit separation.
  spec.separation_multiplier = 1 / 1.1
  spec.scale = scale
  spec.shift = {cx, cy - (rows - 1) * scale / 2}
end

local function fit_inputs(lab)
  local count = lab.inputs and #lab.inputs or 0
  if count <= 24 or not lab.selection_box or lab.hidden then return end
  local box = lab.selection_box
  local lt, rb = box.left_top or box[1], box.right_bottom or box[2]
  local x, y = lt.x or lt[1], lt.y or lt[2]
  local w, h = (rb.x or rb[1]) - x, (rb.y or rb[2]) - y
  if w <= 0 or h <= 0 then return end
  local cx, cy = x + w / 2, y + h / 2
  local layout = table.deepcopy(lab.icons_positioning or {})
  local input, modules
  for _, spec in ipairs(layout) do
    if spec.inventory_index == defines.inventory.lab_input then input = spec end
    if spec.inventory_index == defines.inventory.lab_modules then modules = spec end
  end
  if not input then
    if lab.icons_positioning then return end -- Respect intentionally hidden input icons.
    input = {inventory_index = defines.inventory.lab_input}
    layout[#layout + 1] = input
  end
  local slots = lab.module_slots or 0
  if slots > 0 and not modules and not lab.icons_positioning then
    modules = {inventory_index = defines.inventory.lab_modules}
    layout[#layout + 1] = modules
  end
  -- The corners of a selection box are bare ground on rounded labs.
  -- Keep science in the middle 51% and reserve a lower band for modules.
  grid(input, count, cx, cy - h * 0.025, w * 0.77, h * 0.51, 0.65)
  if modules and slots > 0 then
    grid(modules, slots, cx, cy + h * 0.35, w * 0.72, h * 0.18, 0.5)
  end
  lab.icons_positioning = layout
end

if mods["Krastorio2-spaced-out"] then
  for _, lab in pairs(data.raw.lab) do fit_inputs(lab) end
end
