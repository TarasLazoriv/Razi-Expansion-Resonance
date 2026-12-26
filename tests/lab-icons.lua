-- Validate the actual first row, not just containment in the selection box.
if not mods["Krastorio2-spaced-out"] then return end
local function bounds(spec, count, cx, w)
  local scale, cols = spec.scale, spec.max_icons_per_row
  local rows = math.ceil(count / cols)
  assert(cols > 0 and rows <= spec.max_icon_rows and scale > 0)
  assert(spec.multi_row_initial_height_modifier == 0)
  local step = 1.1 * scale * spec.separation_multiplier
  local x, first = spec.shift.x or spec.shift[1], spec.shift.y or spec.shift[2]
  assert(math.abs(x - cx) + cols * scale / 2 <= 0.40 * w, "Alt icons too wide")
  return first, first - scale / 2, first + (rows - 1) * step + scale / 2
end
local checked = {}
for name, lab in pairs(data.raw.lab) do
  if lab.inputs and #lab.inputs > 24 and not lab.hidden and lab.selection_box then
    local input, modules
    for _, spec in ipairs(lab.icons_positioning or {}) do
      if spec.inventory_index == defines.inventory.lab_input then input = spec end
      if spec.inventory_index == defines.inventory.lab_modules then modules = spec end
    end
    local box = lab.selection_box
    local lt, rb = box.left_top or box[1], box.right_bottom or box[2]
    local x, y = lt.x or lt[1], lt.y or lt[2]
    local w, h = (rb.x or rb[1]) - x, (rb.y or rb[2]) - y
    if input and w > 0 and h > 0 then
      local cx, cy = x + w/2, y + h/2
      local first, top, bottom = bounds(input, #lab.inputs, cx, w)
      assert(first >= cy - 0.26*h and top >= cy - 0.29*h, name .. ": sparse row above dome")
      assert(bottom <= cy + 0.24*h, name .. ": full grid below dome")
      if modules and (lab.module_slots or 0) > 0 then
        local _, mt, mb = bounds(modules, lab.module_slots, cx, w)
        assert(mt >= bottom + 0.02*h and mb <= cy + 0.46*h, name .. ": module overlap")
      end
      checked[name] = true
    end
  end
end
for _, name in ipairs({"lab", "biolab", "kr-advanced-lab", "kr-singularity-lab"}) do
  local lab = data.raw.lab[name]
  if lab and #lab.inputs > 24 then assert(checked[name], name .. ": missing lab preview") end
end
