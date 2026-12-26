-- Check the final positions after all mods have added their science packs.
if not mods["Krastorio2-spaced-out"] then return end
for _, name in ipairs({"lab", "biolab", "kr-advanced-lab", "kr-singularity-lab"}) do
  local lab = data.raw.lab[name]
  if lab and #lab.inputs > 24 then
    local input, modules
    for _, pos in pairs(lab.icons_positioning) do
      if pos.inventory_index == defines.inventory.lab_input then input = pos end
      if pos.inventory_index == defines.inventory.lab_modules then modules = pos end
    end
    assert(input and modules, name .. ": missing alt-mode inventory")
    local box = lab.selection_box
    local left, right = box.left_top or box[1], box.right_bottom or box[2]
    local rows = math.ceil(#lab.inputs / input.max_icons_per_row)
    local first = input.shift.y or input.shift[2]
    local last = first + (rows - 1) * input.scale
    local limit = (modules.shift.y or modules.shift[2]) - 0.5 * (modules.scale or 1)
    assert(first - input.scale / 2 >= (left.y or left[2]), name .. ": science icons above building")
    assert(last + input.scale / 2 <= limit, name .. ": science icons overlap modules")
    assert(input.max_icons_per_row * input.scale <= (right.x or right[1]) - (left.x or left[1]),
      name .. ": science icons too wide")
  end
end
