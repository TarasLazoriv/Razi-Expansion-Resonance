-- K2 Space Out installs a six-column layout for 24 science packs.
-- Alt mode keeps empty input slots, so fit the whole grid above the modules.
local function fit_inputs(lab)
  if not (lab and lab.inputs and #lab.inputs > 24 and lab.icons_positioning) then return end
  local box = lab.selection_box
  if not box then return end
  local lt, rb = box.left_top or box[1], box.right_bottom or box[2]
  local width = (rb.x or rb[1]) - (lt.x or lt[1]) - 0.12
  local top, bottom = (lt.y or lt[2]) + 0.08, (rb.y or rb[2]) - 0.08
  local layout = table.deepcopy(lab.icons_positioning)
  local input
  for _, spec in pairs(layout) do
    if spec.inventory_index == defines.inventory.lab_modules and spec.shift then
      bottom = math.min(bottom, (spec.shift.y or spec.shift[2]) - (spec.scale or 1) * 0.55)
    elseif spec.inventory_index == defines.inventory.lab_input then
      input = spec
    end
  end
  if not input or bottom <= top then return end
  local cols, scale = 1, 0
  for count = 1, #lab.inputs do
    local size = math.min(width / count, (bottom - top) / math.ceil(#lab.inputs / count))
    if size > scale then cols, scale = count, size end
  end
  local rows = math.ceil(#lab.inputs / cols)
  input.max_icons_per_row = cols
  input.scale = scale
  input.separation_multiplier = 1 / 1.1
  input.shift = {0, (top + bottom - (rows - 1) * scale) / 2}
  lab.icons_positioning = layout
end

if mods["Krastorio2-spaced-out"] then
  for _, name in ipairs({"lab", "biolab", "kr-advanced-lab", "kr-singularity-lab"}) do
    fit_inputs(data.raw.lab[name])
  end
end
