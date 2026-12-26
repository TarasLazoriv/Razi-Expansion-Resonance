-- Called once on existing maps. No periodic scans or permanent trade recipe.
local rules = require("shared.science")
local M = {}
local belts = {["transport-belt"]=true, ["underground-belt"]=true, splitter=true, ["lane-splitter"]=true,
               loader=true, ["loader-1x1"]=true, ["linked-belt"]=true}
local types = {"container","logistic-container","linked-container","infinity-container",
  "cargo-wagon","infinity-cargo-wagon","temporary-container","car","spider-vehicle","character","character-corpse",
  "assembling-machine","furnace","rocket-silo","cargo-pod","cargo-landing-pad",
  "space-platform-hub","lab","inserter","construction-robot","logistic-robot",
  "roboport","item-entity"}
for kind in pairs(belts) do types[#types+1] = kind end

local function update_filter(filter)
  if not (filter and filter.name) then return end
  local id = type(filter.name)=="string" and filter.name or filter.name.name
  if rules[id] then
    filter.name = rules[id].target
    return filter
  end
end

local function update_entity_filters(e)
  if e.type=="inserter" or e.type=="loader" or e.type=="loader-1x1" then
    for i=1,e.filter_slot_count do
      local filter = update_filter(e.get_filter(i))
      if filter then e.set_filter(i,filter) end
    end
  elseif e.type=="logistic-container" and e.prototype.logistic_mode=="storage" then
    local filter = update_filter(e.storage_filter)
    if filter then e.storage_filter = filter end
  elseif e.type=="splitter" or e.type=="lane-splitter" then
    local filter = update_filter(e.splitter_filter)
    if filter then e.splitter_filter = filter end
  end
end

function M.run()
  if storage.rxr_science then return end
  local totals, carried = {}, {}
  storage.rxr_science = totals
  if game.tick == 0 then return end

  -- Round once per force, surface, pack and quality. Splitting a batch into
  -- single items on a belt must not change its exchange value.
  local function exchange(owner, old, quality, count)
    local rule = rules[old]
    local index = owner.force.index
    local key = table.concat({index, owner.surface.index, old, quality}, "/")
    local value = (carried[key] or math.floor(rule.take/2)) + count*rule.give
    local n = math.floor(value/rule.take)
    carried[key] = value % rule.take
    local t = totals[index] or {spent=0, received=0, notified={}, packs={}}
    totals[index] = t
    t.spent, t.received = t.spent + count, t.received + n
    local pack = t.packs[old] or {spent=0,received=0}
    t.packs[old] = pack
    pack.spent, pack.received = pack.spent+count, pack.received+n
    return {name=rule.target, count=n, quality=quality}
  end
  local function deposit(owner, inv, stack)
    if stack.count == 0 then return end
    if inv then stack.count = stack.count - inv.insert(stack) end
    if stack.count > 0 then
      local drops = owner.surface.spill_item_stack{position=owner.position,stack=stack,
        force=owner.force,allow_belts=false,enable_looted=true}
      assert(#drops>0,"Resonance could not deliver "..stack.name)
    end
  end
  local function inventory(owner, inv)
    if not inv then return end
    local pending = {}
    for _, row in pairs(inv.get_contents()) do
      if rules[row.name] then
        local n = inv.remove(row)
        if n>0 then pending[#pending+1] = exchange(owner,row.name,row.quality,n) end
      end
    end
    if inv.supports_filters() and inv.is_filtered() then
      for i=1,#inv do
        local filter = update_filter(inv.get_filter(i))
        if filter and inv.can_set_filter(i,filter) then inv.set_filter(i,filter) end
      end
    end
    for _, stack in ipairs(pending) do deposit(owner, inv, stack) end
  end
  local function loose(owner, stack)
    if not (stack and stack.valid_for_read and rules[stack.name]) then return end
    local new = exchange(owner,stack.name,stack.quality.name,stack.count)
    if new.count==0 then stack.clear()
    else assert(stack.set_stack(new),"Resonance could not convert "..stack.name) end
  end
  for _, surface in pairs(game.surfaces) do
    for _, e in pairs(surface.find_entities_filtered{type=types}) do
      if e.valid then
        update_entity_filters(e)
        if e.type=="item-entity" then
          loose(e,e.stack)
        elseif belts[e.type] then
          for i=1,e.get_max_transport_line_index() do
            local line = e.get_transport_line(i)
            for j=#line,1,-1 do loose(e,line[j]) end
          end
        elseif e.type=="inserter" then
          loose(e,e.held_stack)
        else
          for i=1,e.get_max_inventory_index() do inventory(e,e.get_inventory(i)) end
        end
      end
    end
  end
  for _, p in pairs(game.players) do
    loose(p,p.cursor_stack)
    for i=1,p.get_max_inventory_index() do inventory(p,p.get_inventory(i)) end
  end
  for index, t in pairs(totals) do
    log("[rxr-science] Force "..index.." "..helpers.table_to_json(t.packs))
  end
end

function M.notify(player)
  if settings.startup["rxr-prepare-labs"].value then player.print({"rxr-migration.prepared"}) end
  local t = storage.rxr_science and storage.rxr_science[player.force.index]
  if t and not t.notified[player.index] then
    player.print({"rxr-migration.science", t.spent, t.received})
    t.notified[player.index] = true
  end
end

return M
