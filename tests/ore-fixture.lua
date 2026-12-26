-- This test mod persists across both loads. The first save predates the fluid merge.
local metals = {"iron", "copper"}
local extra = {{"tin","molten-tin"},{"gold","molten-gold"},
               {"molybdenum","molybdenum-molten"},{"platinum","molten-platin"}}
script.on_init(function()
  storage.previous = prototypes.fluid["el_arc_pure_iron"].hidden
  local previous = storage.previous
  assert(not prototypes.fluid["ei-molten-iron"].hidden, "fixture requires a pre-0.1.1 save")
  local surface = game.create_surface("rxr-ore-fixture", {width=96,height=96})
  surface.request_to_generate_chunks({0,0},1)
  surface.force_generate_chunk_requests()
  storage.box = surface.create_entity{name="steel-chest",position={0,0},force="player"}
  storage.arm = surface.create_entity{name="inserter",position={3,0},force="player"}
  local inv = storage.box.get_inventory(defines.inventory.chest)
  storage.tanks = {}
  local function tank(x,y,id,amount)
    local t = surface.create_entity{name="storage-tank",position={x,y},force="player"}
    assert(t.insert_fluid{name=id,amount=amount}==amount)
    storage.tanks[id]=t
  end
  for index, m in ipairs(metals) do
    local old, new = "ei-pure-"..m, "el_pure_"..m
    if prototypes.item[old].hidden then old=new end
    assert(inv.insert{name=old,count=100} == 100)
    assert(inv.insert{name=old,count=7,quality="rare"} == 7)
    assert(inv.insert{name=new,count=11} == 11)
    storage.arm.set_filter(index, old)
    assert(storage.arm.get_filter(index).name == old)
    if not previous then tank(index*8,8,"el_arc_pure_"..m,12340) end
    tank(index*8,16,"ei-molten-"..m,1234)
    tank(index*8,24,"molten-"..m,777)
  end
  for i, pair in ipairs(extra) do
    tank(-16,i*6,"razi-arc-"..pair[1],12345)
    tank(-24,i*6,pair[2],321)
  end
  if not previous then
    tank(-8,0,"ei-dirty-water",12000)
    tank(-8,8,"el_dirty_water",3500)
    assert(inv.insert{name="el_dirty_water-barrel",count=2}==2)
  end
  tank(-8,16,"kr-dirty-water",3400)
  tank(-8,24,"fi_dirty_water",3600)
  assert(inv.insert{name="ei-dirty-water-barrel",count=3}==3)
  local barrels = previous and 7 or 5
  assert(inv.insert{name="kr-dirty-water-barrel",count=barrels}==barrels)
  storage.pump=surface.create_entity{name="pump",position={-12,0},force="player"}
  assert(storage.pump.set_fluid_filter(1,previous and "ei-molten-iron" or "el_arc_pure_iron"))
  storage.line=surface.create_entity{name="pipe",position={-15,0},force="player"}
  surface.create_entity{name="pipe",position={-16,0},force="player"}
  local line = {name=previous and "ei-molten-copper" or "el_arc_pure_copper", amount=previous and 15 or 150}
  assert(storage.line.set_fluid_segment_fluid(1,line)==line.amount)
  storage.casters={}
  for i, spec in ipairs{{"ei-caster",previous and "el_cast_pure_iron" or "ei-cast-iron-ingot","ei-molten-iron",10},
                        {"el_caster","el_cast_pure_copper",line.name,previous and 10 or 100},
                        {"el_caster","razi-cast-tin","razi-arc-tin",100}} do
    local c = surface.create_entity{name=spec[1],position={(i-2)*12,-15},force="player"}
    game.forces.player.recipes[spec[2]].enabled=true
    c.set_recipe(spec[2])
    assert(c.get_recipe().name==spec[2])
    assert(c.insert_fluid{name=spec[3],amount=spec[4]}==spec[4])
    storage.casters[i]=c
  end
  log("[rxr-check] Created legacy ore stacks and filters, Resonance " ..
      (script.active_mods["razi-expansion-resonance"] or "absent"))
end)

remote.add_interface("rxr-ore-fixture", {check=function()
  local inv = storage.box.get_inventory(defines.inventory.chest)
  local function expect(id, fluid, amount)
    local found = storage.tanks[id].get_fluid_count(fluid)
    assert(math.abs(found-amount)<0.001, id.." migrated to "..found.." "..fluid)
  end
  for index, m in ipairs(metals) do
    local new = "el_pure_"..m
    local normal = inv.get_item_count{name=new,quality="normal"}
    local rare = inv.get_item_count{name=new,quality="rare"}
    local filter = storage.arm.get_filter(index)
    assert(normal==111 and rare==7, m.." migration counts "..normal.."/"..rare)
    assert(filter and filter.name==new, "unmigrated filter "..m)
    if not storage.previous then expect("el_arc_pure_"..m,"molten-"..m,1234) end
    expect("ei-molten-"..m,"molten-"..m,1234)
    expect("molten-"..m,"molten-"..m,777)
  end
  for _, pair in ipairs(extra) do
    expect("razi-arc-"..pair[1],pair[2],1234.5)
    expect(pair[2],pair[2],321)
  end
  if not storage.previous then
    expect("ei-dirty-water","kr-dirty-water",12000)
    expect("el_dirty_water","kr-dirty-water",3500)
  end
  expect("kr-dirty-water","kr-dirty-water",3400)
  expect("fi_dirty_water","fi_dirty_water",3600)
  assert(inv.get_item_count("ei-dirty-water-barrel")==3 and inv.get_item_count("kr-dirty-water-barrel")==7)
  assert(storage.pump.get_fluid_filter(1).name=="molten-iron","pump migration")
  local pipe = storage.line.get_fluid_segment_fluid(1)
  assert(pipe.name=="molten-copper" and math.abs(pipe.amount-15)<0.001, "pipe migration")
  for i, caster in ipairs(storage.casters or {}) do
    local metal = metals[i] or "tin"
    local assigned = caster.get_recipe()
    assert(assigned and assigned.name==(i==3 and "razi-cast-tin" or "el_cast_pure_"..metal), "caster migration "..metal)
    local stored = caster.get_fluid_count("molten-"..metal)
    log("[rxr-check] "..metal.." caster input after migration: "..stored)
    if i==1 or storage.previous and i==2 then assert(stored==10, "lost EI buffer "..metal) end
  end
  return true
end})
