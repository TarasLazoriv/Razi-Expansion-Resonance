-- Apply the overlay once, after the pack has reconciled EI, 248k and K2.
-- Finish the archive pass before calculating the Alt-mode input layout.
require("prototypes.expansion.metals")
require("prototypes.recipes").apply()
require("prototypes.tuning").apply()
require("prototypes.machines").apply()
require("prototypes.technology").apply()
require("prototypes.consolidation").apply()
require("prototypes.purified-ores").apply()
require("prototypes.fluids").apply()
require("prototypes.archive").apply()
require("prototypes.expansion.lab-icons")
require("prototypes.presentation").apply()
require("prototypes.verify").check()
