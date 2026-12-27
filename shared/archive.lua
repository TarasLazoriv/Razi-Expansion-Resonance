-- This module is also loaded in control stage, where data.raw does not exist.
local function set(list)
  local result = {}
  for _, name in ipairs(list) do result[name] = true end
  return result
end

local archive = {}
archive.ores = {["ei-pure-iron"]="el_pure_iron", ["ei-pure-copper"]="el_pure_copper"}
archive.legacy = set{
  "ei-dark-age-lab", "ei-steam-assembler", "ei-steam-crusher",
  "ei-steam-inserter", "ei-steam-long-inserter"
}
-- Keep these IDs for placed machines, inventories and blueprints. Their jobs
-- move to existing machines. Only acquisition of redundant hardware stops.
archive.consolidated = set{
  "ei-coke-furnace",
  "ei-metalworks-1", "ei-metalworks-2", "ei-metalworks-3", "ei-metalworks-4",
  "ei-crusher", "ei-advanced-crusher", "ei-advanced-centrifuge", "ei-neo-assembler",
  "ei-advanced-electric-mining-drill", "ei-advanced-chem-plant", "ei-advanced-refinery",
  "ei-caster", "ei-purifier", "ei-arc-furnace", "ei-grower", "ei-lufter",
  "ei-big-lab", "ei-data-center", "ei-neo-belt", "ei-neo-splitter", "ei-neo-underground-belt",
  "ei-steam-advanced-locomotive", "ei-steam-advanced-wagon", "ei-steam-advanced-fluid-wagon"
}
-- These are optional leaf technologies whose only unlocks were removed.
-- Never grant a different technology or wipe existing research on a save.
archive.leaves = set{
  "ei-advanced-electric-mining-drill", "ei-neo-logistics", "ei-steam-advanced-train",
  "ei-advanced-centrifuge", "ei-neo-assembler", "ei-advanced-crusher", "ei-rocket-parts"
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
archive.retired = require("shared.science")
-- Already withdrawn in this pack by K2SO or Razi. Foreign research tools
-- are not EI currency. Never convert them or touch scripted/dummy inputs.
archive.unused_inputs = set{
  "kr-basic-tech-card", "guilt-science-pack", "resignation-science-pack",
  "linox-item_linox-science-pack"
}
-- Razi removed the only sources for the pump, solenoid and fuel. The EI
-- rocket part is not Factorio's rocket-part and no silo accepts it.
archive.orphans = set{
  "ei-gaia-pump", "ei-induction-matrix-advanced-solenoid", "ei-advanced-rocket-fuel",
  "ei-rocket-parts", "bioluminescent-ei-burner-assembler",
  "bioluminescent-ei-heat-chemical-plant", "bioluminescent-ei-heat-steel-furnace",
  "harene-infused-ei-radio-station", "harene-infused-ei-crystal-radio-station"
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
  "ei-rocket-parts-odd-plating", "umr_interface_ei-advanced-rocket-fuel_recipe",
  "ei-ceramic-steam-assembler", "ei-cable-to-plates",
  "razi-upgrade-ei-steam-inserter", "razi-upgrade-ei-steam-long-inserter",
  "razi-upgrade-assembling-machine-1-ei"
}
archive.hidden = hidden
archive.locked = {}
for old in pairs(require("shared.fluids").recipes) do hidden[old] = true end
archive.locked["el_dirty_water-barrel"] = true
for _, suffix in ipairs{"-recycling", "-fluid-recovery", "-macerating", "-arcane-infusion-normal"} do
  hidden["el_dirty_water-barrel"..suffix] = true
end
for old in pairs(archive.ores) do
  archive.locked[old] = true
  -- These generated services already exist for the common item. Do not
  -- give a recycler two automatic recipes with the same input.
  for _, suffix in ipairs{"-recycling","-macerating","-arcane-infusion-normal"} do
    hidden[old .. suffix] = true
  end
end
for _, items in ipairs{archive.logistics, archive.legacy, archive.retired, archive.consolidated, archive.orphans} do
  for name in pairs(items) do
    archive.locked[name] = true
    hidden[name] = true
    protected[name] = true
  end
end
local function hide_variants(name)
  for _, prefix in ipairs{"harene-infused-", "bioluminescent-"} do
    local variant = prefix .. name
    archive.locked[variant], hidden[variant], protected[variant] = true, true, true
  end
end
for _, group in ipairs{archive.legacy, archive.consolidated, archive.logistics} do
  for name in pairs(group) do hide_variants(name) end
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
-- Once synthesis is disabled these disks can only consume science and
-- return themselves. Retire the full dead end, including the active packs.
for _, group in ipairs{archive.retired, archive.proofs} do
  for name in pairs(group) do
    archive.locked["void-data-disk-" .. name] = true
    for _, prefix in ipairs{"void-data-disk-", "void-disk-ascension-", "void-disk-refining-"} do
      hidden[prefix .. name] = true
    end
  end
end
-- These USNR batches can be recycled into thousands of gated parts and
-- samples. Retain legitimate production, disassembly, and existing items.
for _, item in ipairs{"accelerator", "bug-zapper", "gauss-module", "crystal-radio-station",
                       "matter-stabilizer", "void-rift-generator"} do
  hidden["usnr_aperture_control_ei-" .. item] = true
end
for _, kind in ipairs{"efficiency", "productivity", "speed"} do
  for tier = 4, 6 do
    hidden["usnr_aperture_control_ei-" .. kind .. "-module-" .. tier] = true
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
