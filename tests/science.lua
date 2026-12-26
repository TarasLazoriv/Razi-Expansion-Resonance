-- Run in the disposable probe's own storage, separate from the live mod.
local migration = require("__razi-expansion-resonance__.scripts.science")
local archive = require("__razi-expansion-resonance__.shared.archive")
return function(surface)
  local function place(name,x,y)
    return assert(surface.create_entity{name=name,position={x,y},force="player"})
  end
  local chest = place("steel-chest",0,0).get_inventory(defines.inventory.chest)
  local second = place("steel-chest",2,0).get_inventory(defines.inventory.chest)
  local inserter = place("inserter",4,0)
  local storage_chest = place("storage-chest",4,4)
  local old, red = "ei-dark-age-tech","automation-science-pack"
  inserter.set_filter(1,{name=old,quality="rare"})
  storage_chest.storage_filter = {name=old,quality="rare"}
  assert(chest.insert{name=red,count=29}==29)
  for name, rule in pairs(archive.retired) do
    local qty = 2*rule.take
    assert(chest.insert{name=name,count=qty,quality="rare"}==qty)
  end
  -- One batch in different inventories, plus isolated packs on a belt.
  assert(chest.insert{name=old,count=4}==4)
  assert(second.insert{name=old,count=5}==5)
  local line = place("transport-belt",6,0).get_transport_line(1)
  assert(line.insert_at(0.25,{name=old,count=1,quality="epic"}))
  assert(line.insert_at(0.75,{name=old,count=1,quality="epic"}))
  local lab
  if settings.startup["rxr-prepare-labs"].value then
    lab = place("lab",10,0)
    assert(lab.insert{name=old,count=9,quality="uncommon"}==9)
  end
  migration.run()
  migration.run()
  assert(chest.get_item_count(red)+second.get_item_count(red)==34, "mixed science stocks")
  for name, rule in pairs(archive.retired) do
    assert(chest.get_item_count{name=name,quality="rare"}==0,name)
    assert(chest.get_item_count{name=rule.target,quality="rare"}==2*rule.give,rule.target)
  end
  assert(line.get_item_count{name=red,quality="epic"}==1 and #line==1, "belt science")
  local filter = inserter.get_filter(1)
  assert(filter and filter.name==red and filter.quality=="rare", "science filter")
  local sf = storage_chest.storage_filter
  assert(sf and sf.name.name==red and sf.quality.name=="rare", "science storage filter")
  if lab then assert(lab.get_item_count{name=red,quality="uncommon"}==5,"science lab") end
  return true
end
