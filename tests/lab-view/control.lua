script.on_event(defines.events.on_tick,function(e)
 if storage.done then return end
 local surface=game.surfaces[1]
 surface.daytime=0
 surface.freeze_daytime=true
 surface.request_to_generate_chunks({64,0},1)
 surface.force_generate_chunk_requests()
 for _,entity in pairs(surface.find_entities_filtered{area={{53,-10},{75,10}},type={"tree","simple-entity","cliff","resource","character","fish"}}) do
   if entity.type~="character" then entity.destroy() end
 end
 local tiles={}
 for y=-9,9 do for x=54,74 do tiles[#tiles+1]={name="dirt-5",position={x,y}} end end
 surface.set_tiles(tiles,true)
 for i=1,3 do
  for row=1,2 do
   local x,y=55.5+i*4,-6.5+row*4
   local lab=surface.create_entity{name="test-lab-"..i,position={x,y},force="player"}
   assert(lab)
   local inv=lab.get_inventory(defines.inventory.lab_input)
   -- Sparse and full loads on the left. New cards and late slots on the right.
   local sparse = {[3]=true, [4]=true, [6]=true}
   if i==3 then
    sparse = row==1 and {[7]=true, [8]=true, [9]=true, [10]=true}
        or {[1]=true, [69]=true, [22]=true, [31]=true, [52]=true}
   end
   for n=1,69 do
    if sparse[n] or (i~=3 and row==2) then
     assert(inv.insert{name="test-card-"..n,count=1}==1)
    end
   end
   if row>1 then lab.get_module_inventory().insert{name="speed-module",count=2} end
  end
 end
 game.take_screenshot{surface=surface,position={63.5,-0.5},resolution={1152,768},zoom=3,path="test.png",show_gui=false,show_entity_info=true,daytime=0}
 log("RXR screenshot requested")
 storage.done=true
end)
