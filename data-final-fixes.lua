if not mods["razi-protocol"] then return end

-- Razi 3.8.3 creates the Convergence tree and reconciles labs and fluids in
-- final fixes. It then loads the mandatory Nexus vault as its last batch of
-- prototypes. We need the settled recipes even if we run earlier alphabetically.
local function finalize()
  require("__razi-expansion-resonance__.prototypes.finalize")
end
if data.raw.technology["razi-convergence-ignition"] then
  finalize()
  return
end

-- Observe that registration only for the remaining part of this data stage.
-- Forward both calling conventions and restore the original before adding
-- our own prototypes. Never rewrite Razi or Nexus tables to force load order.
local extend, done = data.extend, false
local function register(self, list)
  local result = extend(self, list)
  if not done and data.raw["item-subgroup"]["nexus-bosses-glyphs"]
      and data.raw.technology["razi-convergence-ignition"] then
    done = true
    if data.extend == register then data.extend = extend end
    finalize()
  end
  return result
end
data.extend = register
