-- Both the data pass and the stock migration use the native 10 units per plate.
-- EI already uses this scale. Only the original 100-unit blends need division.
local M = {
  melts = {
    el_arc_pure_iron="molten-iron", el_arc_pure_copper="molten-copper",
    ["razi-arc-tin"]="molten-tin", ["razi-arc-gold"]="molten-gold",
    ["razi-arc-molybdenum"]="molybdenum-molten", ["razi-arc-platinum"]="molten-platin"
  },
  equal = {["ei-molten-iron"]="molten-iron", ["ei-molten-copper"]="molten-copper"},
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
-- Expansion's four additional arc blends have no disposal or barrel jobs.
local arc = {el_arc_pure_iron=M.melts.el_arc_pure_iron,el_arc_pure_copper=M.melts.el_arc_pure_copper}
for _, group in ipairs{arc,M.equal,M.water} do
  for old, new in pairs(group) do
    for _, pattern in ipairs{"%s-flaring", "%s-outlet", "maraxsis-fluid-void-%s"} do
      M.recipes[pattern:format(old)] = pattern:format(new)
    end
    -- K2 has no burn job for native Space Age iron or copper. Reuse EI's
    -- existing job, which now accepts the shared melt, on old flare stacks.
    if group ~= M.equal then
      M.recipes["kr-burn-"..old] = "kr-burn-"..(group==arc and "ei-"..new or new)
    end
  end
end
return M
