-- This test mod persists across both loads. The first save predates the ore merge.
local metals = {"iron", "copper"}
script.on_init(function()
  assert(not prototypes.item["ei-pure-iron"].hidden, "fixture requires unmerged ore")
  local surface = game.create_surface("rxr-ore-fixture", {width=96,height=96})
  surface.request_to_generate_chunks({0,0},1)
  surface.force_generate_chunk_requests()
  storage.box = surface.create_entity{name="steel-chest",position={0,0},force="player"}
  storage.arm = surface.create_entity{name="inserter",position={3,0},force="player"}
  local inv = storage.box.get_inventory(defines.inventory.chest)
  for index, m in ipairs(metals) do
    local old, new = "ei-pure-"..m, "el_pure_"..m
    assert(inv.insert{name=old,count=100} == 100)
    assert(inv.insert{name=old,count=7,quality="rare"} == 7)
    assert(inv.insert{name=new,count=11} == 11)
    storage.arm.set_filter(index, old)
    assert(storage.arm.get_filter(index).name == old)
  end
  log("[rxr-check] Created legacy ore stacks and filters, Resonance " ..
      (script.active_mods["razi-expansion-resonance"] or "absent"))
end)

remote.add_interface("rxr-ore-fixture", {check=function()
  local inv = storage.box.get_inventory(defines.inventory.chest)
  for index, m in ipairs(metals) do
    local new = "el_pure_"..m
    local normal = inv.get_item_count{name=new,quality="normal"}
    local rare = inv.get_item_count{name=new,quality="rare"}
    local filter = storage.arm.get_filter(index)
    assert(normal==111 and rare==7, m.." migration counts "..normal.."/"..rare)
    assert(filter and filter.name==new, "unmigrated filter "..m)
  end
  return true
end})
