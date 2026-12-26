-- One-time exchange, in whole items. Never grant Gaia samples, matrices or
-- certification packs for stock made before those production gates existed.
-- The first ratio is exact for the Razi 3.8.3 plate recipes. The rest are
-- conservative trade-in values for different production chains (BALANCE.md).
return {
  ["ei-dark-age-tech"]              = {target="automation-science-pack",     take=9,  give=5},
  ["ei-steam-age-tech"]             = {target="logistic-science-pack",       take=5,  give=2},
  ["ei-computer-age-tech"]          = {target="chemical-science-pack",       take=1,  give=1},
  ["ei-advanced-computer-age-tech"] = {target="ei-electricity-age-tech",     take=2,  give=1},
  ["ei-fusion-quantum-age-tech"]    = {target="production-science-pack",     take=5,  give=1},
  ["ei-imersite-quantum-age-tech"]  = {target="kr-advanced-tech-card",       take=10, give=1},
  ["ei-matter-quantum-age-tech"]    = {target="kr-matter-tech-card",         take=10, give=1},
  ["ei-exotic-age-tech"]            = {target="utility-science-pack",        take=1,  give=1}
}
