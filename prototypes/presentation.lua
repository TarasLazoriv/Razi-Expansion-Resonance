local M = {}
local names = {
  ["ei-electricity-age-tech"] = "w", ["ei-alien-computer-age-tech"] = "g",
  ["ei-quantum-age-tech"] = "q", ["ei-black-hole-exotic-age-tech"] = "h",
}
function M.apply()
  for name, suffix in pairs(names) do
    local item = data.raw.item[name] or data.raw.tool[name]
    for _, p in ipairs({item, data.raw.recipe[name]}) do
      p.icon, p.icon_size, p.icons = "__razi-expansion-resonance__/graphics/icons/pack-" .. suffix .. ".png", 64, nil
    end
    item.pictures = nil
  end
end
return M
