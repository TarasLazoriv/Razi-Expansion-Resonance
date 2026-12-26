-- Razi and EI both rewrite science and compatibility recipes in final fixes.
-- Apply the overlay once, after both. Keep the archive pass last so no unlock
-- added while remapping the tree can reactivate a retired recipe.
-- These used to run in the separate Expansion mod immediately before
-- Resonance. Preserve prototype IDs and that ordering on existing saves.
require("prototypes.expansion.lab-icons")
require("prototypes.expansion.metals")
require("prototypes.recipes").apply()
require("prototypes.tuning").apply()
require("prototypes.machines").apply()
require("prototypes.technology").apply()
require("prototypes.consolidation").apply()
require("prototypes.purified-ores").apply()
require("prototypes.fluids").apply()
require("prototypes.archive").apply()
require("prototypes.presentation").apply()
require("prototypes.verify").check()
