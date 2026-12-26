if not script.active_mods["Milestones"] then return end

-- A standalone preset, never an addon. Milestones 1.5.2 prefers the most
-- required mods on a fresh map. Keep this below Krastorio 2 Spaced Out (2).
remote.add_interface("razi-expansion-resonance-milestones", {
  milestones_presets = function()
    return {
      ["Razi Expansion - Resonance"] = {
        required_mods = {"razi-expansion-resonance"},
        milestones = {
          -- Group captions must be plain strings. The goals use native names.
          {type = "group", name = "W / G / Q / H"},
          {type = "item", name = "ei-electricity-age-tech", quantity = 5},
          {type = "item", name = "ei-alien-computer-age-tech", quantity = 10},
          {type = "item", name = "ei-quantum-age-tech", quantity = 8},
          {type = "item", name = "ei-black-hole-exotic-age-tech", quantity = 2},

          {type = "group", name = "Gaia"},
          {type = "technology", name = "ei-gaia", quantity = 1},
          {type = "item", name = "ei-alien-console-repair", quantity = 1},
          {type = "item", name = "ei-alien-resin", quantity = 10},
          {type = "item", name = "ei-resonance-data", quantity = 1},

          {type = "group", name = "Resonance"},
          {type = "technology", name = "rxr-packaging", quantity = 1},
          {type = "item", name = "rxr-packager", quantity = 1},
          {type = "technology", name = "rxr-resonance", quantity = 1},
          {type = "item", name = "rxr-matrix-bench", quantity = 1},
          {type = "item", name = "rxr-matrix", quantity = 4},
          {type = "technology", name = "rxr-magnetics", quantity = 1},
          {type = "technology", name = "rxr-control", quantity = 1},
          {type = "item", name = "rxr-report", quantity = 1},
          {type = "item", name = "ei-matter-stabilizer", quantity = 1},
          {type = "item", name = "ei-high-tech-parts", quantity = 5},
          {type = "item", name = "ei-fusion-drive", quantity = 100},

          -- Production totals from the Razi 3.8.3 manifest (120 + 400
          -- superconductors). Only Razi tracks deliveries and victory.
          {type = "group", name = "Convergence"},
          {type = "technology", name = "razi-convergence-commission", quantity = 1},
          {type = "item", name = "superconductor", quantity = 520},
          {type = "item", name = "supermagnet", quantity = 160},
          {type = "item", name = "kr-energy-control-unit", quantity = 160},
          {type = "technology", name = "razi-convergence-synchronization", quantity = 1},
          {type = "technology", name = "razi-convergence-witness-network", quantity = 1},
          {type = "technology", name = "rxr-certification", quantity = 1},
          {type = "technology", name = "razi-convergence-ignition", quantity = 1},
        },
      },
    }
  end,
})
