-- Frame the same 69-slot lab as Razi 3.8.3. Column 1 freezes the old 0.1.3 parameters.
local colors = {"automation", "logistic", "military", "chemical", "production", "utility", "optimization"}
local packs = {}
for i=1,69 do
  local proto=table.deepcopy(data.raw.item["automation-science-pack"])
  proto.name="test-card-"..i
  proto.icons,proto.pictures=nil,nil
  proto.icon_size=64
  if i>=7 and i<=10 then
    proto.icon="__rxr-visual-test__/pack-"..string.sub("wgqh",i-6,i-6)..".png"
  else
    proto.icon="__Krastorio2Assets__/icons/cards/"..colors[(i-3)%7+1].."-tech-card.png"
  end
  proto.order=string.format("z%03d",i)
  data:extend{proto}
  packs[i]=proto.name
end
local lab=data.raw.lab.lab
for i=1,3 do
  local fixture=table.deepcopy(lab)
  fixture.name="test-lab-"..i
  fixture.inputs=table.deepcopy(packs)
  fixture.energy_source={type="void"}
  fixture.icons_positioning = {
    {inventory_index=defines.inventory.lab_modules,shift={0,0.9}},
    {inventory_index=defines.inventory.lab_input,shift={0,-1.29357143},scale=0.25285714,max_icons_per_row=10,separation_multiplier=1/1.1}
  }
  data:extend{fixture}
end
local old=table.deepcopy(data.raw.lab["test-lab-1"].icons_positioning)
require("layout")
data.raw.lab["test-lab-1"].icons_positioning=old
