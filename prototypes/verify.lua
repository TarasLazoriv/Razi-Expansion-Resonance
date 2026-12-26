-- Check only the affected branches. No mutation and no runtime tick cost.
local links = require("prototypes.tech-links")
local archive = require("shared.archive")
local function check()
  local t = data.raw.technology
  local seen, visiting = {}, {}
  local function visit(name)
    if seen[name] then return end
    assert(not visiting[name], "Resonance: research dependency cycle at " .. name)
    visiting[name] = true
    local node = assert(t[name], "Resonance: absent prerequisite " .. name)
    for _, p in ipairs(node.prerequisites or {}) do visit(p) end
    visiting[name], seen[name] = nil, true
  end
  visit("razi-convergence-ignition")
  for _, name in ipairs({"rxr-certification", "ei-gaia", "ei-bio-chamber", "ei-fusion-drive",
                         "ei-destill-tower", "ei-advanced-chem-plant", "ei-oxygen-gas"}) do
    assert(seen[name], "Resonance: missing milestone " .. name)
  end
  for recipe, owners in pairs(links.unlocks) do
    local r = assert(data.raw.recipe[recipe], "Resonance: missing " .. recipe)
    assert(not r.hidden and r.enabled == false, "Resonance: recipe availability changed for " .. recipe)
    for _, name in ipairs(owners) do
      local found = false
      for _, effect in ipairs(t[name].effects or {}) do
        if effect.type == "unlock-recipe" and effect.recipe == recipe then found = true end
      end
      assert(found, "Resonance: missing unlock " .. name .. " -> " .. recipe)
    end
  end
  for name, node in pairs(t) do
    if not node.hidden and node.enabled ~= false and node.unit then
      for _, p in ipairs(node.unit.ingredients or {}) do
        local id = p.name or p[1]
        assert(not archive.retired[id], "Resonance: " .. name .. " still consumes " .. id)
      end
    end
  end
end
return {check = check}
