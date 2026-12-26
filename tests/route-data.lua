-- Keep only gameplay fields. No graphics, code, account information or world coordinates.
local function json(x)
  if type(x)=="boolean" or type(x)=="number" then
    if x==math.huge or x==-math.huge or x~=x then return 'null' end
    return tostring(x)
  elseif type(x)=="string" then
    return '"'..x:gsub("\\","\\\\"):gsub('"','\\"'):gsub("%c"," ")..'"'
  elseif type(x)~="table" then return 'null' end
  local a={}
  if #x>0 then
    for i=1,#x do a[i]=json(x[i]) end
    return "["..table.concat(a,",").."]"
  end
  for k,v in pairs(x) do a[#a+1]=json(tostring(k))..":"..json(v) end
  return "{"..table.concat(a,",").."}"
end
local function emit(kind,n,r)
  log("RXDATA|"..kind.."|"..n.."|"..json(r))
end
local function pick(x,s)
  local r={}
  for k in string.gmatch(s,"%S+") do r[k]=x[k] end
  return r
end

local fixed={}
for typ in pairs(defines.prototypes.entity) do
  for n,e in pairs(data.raw[typ] or {}) do
    if e.fixed_recipe then fixed[e.fixed_recipe]=true end
    if e.crafting_categories or e.inputs or e.resource_categories or e.type=="resource" or e.minable or e.fluid_source then
      local x=pick(e,"type crafting_categories fixed_recipe resource_categories category inputs hidden surface_conditions fluid_source")
      if e.minable then x.mine=pick(e.minable,"result results required_fluid") end
      emit("B",n,x)
    end
  end
end
for kind in pairs(defines.prototypes.item) do
  for n,p in pairs(data.raw[kind] or {}) do
    emit("I",n,pick(p,"place_result plant_result spoil_result hidden rocket_launch_products"))
  end
end
local defaults={}
for n,p in pairs(data.raw["surface-property"]) do defaults[n]=p.default_value end
emit("W","defaults",defaults)
for n,p in pairs(data.raw.planet) do
  emit("P",n,p.surface_properties or {})
  local settings=(p.map_gen_settings or {}).autoplace_settings or {}
  local entities={}
  for key in pairs((settings.entity or {}).settings or {}) do entities[#entities+1]=key end
  emit("W",n,entities)
end
for n,r in pairs(data.raw.recipe) do
  if not r.hidden or fixed[n] or n:match("^ei%-") or n:match("^rxr%-") then
    emit("R",n,pick(r,"ingredients results categories category hidden enabled surface_conditions"))
  end
end
for n,t in pairs(data.raw.technology) do
  local row=pick(t,"hidden enabled prerequisites research_trigger")
  if t.research_trigger and t.research_trigger.type then
    row.research_trigger=pick(t.research_trigger,"type entities entity item fluid count amount")
  end
  row.packs=t.unit and t.unit.ingredients or {}
  row.unlocks, row.locations={},{}
  for _,e in pairs(t.effects or {}) do
    if e.type=="unlock-recipe" then table.insert(row.unlocks,e.recipe) end
    if e.type=="unlock-space-location" then table.insert(row.locations,e.space_location) end
  end
  emit("T",n,row)
end
local defs=require("__razi-protocol__.lib.convergence_manifest")
for _,s in ipairs(defs.shipments) do
  local cargo={[s.item]=s.count}
  for _,v in ipairs(s.supplies) do cargo[v[1]]=v[2] end
  emit("C",s.id,cargo)
end
