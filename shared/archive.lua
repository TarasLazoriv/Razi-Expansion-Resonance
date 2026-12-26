-- This module is also loaded in control stage, where data.raw does not exist.
local function set(list)
  local result = {}
  for _, name in ipairs(list) do result[name] = true end
  return result
end

local archive = {}
archive.legacy = set{
  "ei-dark-age-lab", "ei-steam-assembler", "ei-steam-crusher",
  "ei-steam-inserter", "ei-steam-long-inserter"
}
archive.logistics = set{
  "ei-loader", "ei-fast-loader", "ei-express-loader", "ei-neo-loader",
  "ei-tank-1", "ei-tank-2", "ei-tank-3", "ei-insulated-tank"
}
for _, size in ipairs{"1x1", "2x2", "6x6"} do
  for _, suffix in ipairs{"", "-filter", "-red", "-pink", "-yellow", "-blue", "-green"} do
    archive.logistics["ei-" .. size .. "-container" .. suffix] = true
  end
end
archive.retired = set{
  "ei-dark-age-tech", "ei-steam-age-tech", "ei-computer-age-tech",
  "ei-advanced-computer-age-tech", "ei-fusion-quantum-age-tech",
  "ei-imersite-quantum-age-tech", "ei-matter-quantum-age-tech", "ei-exotic-age-tech"
}
archive.proofs = set{
  "ei-electricity-age-tech", "ei-alien-computer-age-tech", "ei-quantum-age-tech",
  "ei-black-hole-exotic-age-tech", "rxr-matrix", "rxr-report"
}
local protected = set{
  "ei-alien-resonance-pack", "ei-resonance-data", "ei-fusion-drive",
  "ei-high-tech-parts", "ei-advanced-semiconductor", "ei-computing-unit"
}
local hidden = set{
  "ei-ceramic-steam-assembler", "ei-cable-to-plates",
  "razi-upgrade-ei-steam-inserter", "razi-upgrade-ei-steam-long-inserter",
  "razi-upgrade-assembling-machine-1-ei"
}
archive.hidden = hidden
archive.locked = {}
for _, items in ipairs{archive.logistics, archive.legacy, archive.retired} do
  for name in pairs(items) do
    archive.locked[name] = true
    hidden[name] = true
    protected[name] = true
  end
end
for name in pairs(archive.proofs) do protected[name] = true end

-- Include known optional recipes so a force can retire stale unlocks on load
-- without enumerating every recipe in the pack. Missing prototypes are fine.
for name in pairs(protected) do
  for _, prefix in ipairs{"usnr_aperture_control_", "ufp_matterantimatter_",
                          "void-synthesis-", "ei-data-center-"} do
    hidden[prefix .. name] = true
  end
end
for name in pairs(archive.retired) do
  for _, prefix in ipairs{"void-data-disk-", "void-disk-ascension-", "void-disk-refining-"} do
    hidden[prefix .. name] = true
  end
end

-- Recognise generated variants by their products as well as their IDs.
-- A recycling recipe will be dealt with separately to preserve disposal.
function archive.is_hidden(name, recipe)
  if hidden[name] then return true end
  if not recipe or name:match("%-recycling$") then return false end
  local inputs = recipe.ingredients or {}
  if name:match("^harene%-infused%-") or name:match("^bioluminescent%-") then
    for _, input in pairs(inputs) do
      if archive.locked[input.name] then return true end
    end
  end
  local products = recipe.object_name and recipe.products or recipe.results
  for _, product in pairs(products or {}) do
    local item = product.name
    if archive.locked[item] then return true end
    if protected[item] and name ~= item
        and not (item == "ei-resonance-data" and name == "rxr-reseed")
        and not (item == "ei-advanced-semiconductor" and name == "ei-advanced-semiconductor-monosilicon") then
      -- Arcane infusion and similar service recipes may return the input
      -- intact. Do not confuse a neutral conversion with a synthesis recipe.
      local returned = false
      for _, input in pairs(inputs) do
        if input.name == item and input.amount and (product.amount or product.amount_max)
            and input.amount >= (product.amount or product.amount_max) + (product.extra_count_fraction or 0) then
          returned = true
          break
        end
      end
      if not returned then return true end
    end
  end
  return false
end

return archive
