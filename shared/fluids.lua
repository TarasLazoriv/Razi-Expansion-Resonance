-- Only the arc melts use a fixed two plates per purified ore. The Space
-- Age foundry adds productivity even when it has no modules installed.
local M = {
  melts = {el_arc_pure_iron="ei-molten-iron", el_arc_pure_copper="ei-molten-copper"},
  water = {["ei-dirty-water"]="kr-dirty-water", el_dirty_water="kr-dirty-water"},
  recipes = {
    ["ei-molten-iron-pure-ore"]="el_arc_pure_iron",
    ["ei-molten-copper-pure-ore"]="el_arc_pure_copper",
    ["ei-cast-iron-ingot"]="el_cast_pure_iron",
    ["ei-cast-copper-ingot"]="el_cast_pure_copper",
    ["ei-dirty-water-landfill"]="el_dirty_water_landfill",
    ["el_dirty_water-barrel"]="kr-dirty-water-barrel",
    ["empty-el_dirty_water-barrel"]="empty-kr-dirty-water-barrel"
  }
}
for _, group in ipairs{M.melts,M.water} do
  for old, new in pairs(group) do
    for _, pattern in ipairs{"%s-flaring", "%s-outlet", "kr-burn-%s", "maraxsis-fluid-void-%s"} do
      M.recipes[pattern:format(old)] = pattern:format(new)
    end
  end
end
return M
