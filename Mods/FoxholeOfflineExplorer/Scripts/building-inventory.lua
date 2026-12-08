local d=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local hotkeys=dofile(d..'hotkeys.lua')
local api=_G.FoxholeBuildingInventory or {};_G.FoxholeBuildingInventory=api
local function valid(o) return o and o:IsValid() end
local loaded={}
local function native(name)
 if not loaded[name] then
  local file=name:find('request_') and 'foxhole-inventory-request-v1-r3.dll' or name=='render_refresh' and 'foxhole-inventory-render-v2-r3.dll' or (name:find('hover_') or name=='known_item') and 'foxhole-stockpile-tooltip-v3-r3.dll' or name:find('quantity_') and 'foxhole-quantity-dialog-v2-r3.dll' or name:find('slot_') and 'foxhole-stockpile-click-v3-r3.dll' or 'foxhole-inventory-v1-r3.dll'
  loaded[name]=assert(package.loadlib(d..file,name))
 end
 return loaded[name]
end
local game=dofile(d..'game-thread-context.lua')().call
local function component(actor)
 local ok,value=pcall(function() return actor.GenericStockpileComponent end)
 if ok and valid(value) then return value end
end
api.component=component
function api.validate(data,null)
 if data==nil then return end
 assert(type(data)=='table' and type(data.items)=='table' and data.items~=null and (getmetatable(data.items) or {}).__json~='object' and #data.items<=2048,'Invalid stockpile data')
 local count=0
 for key in pairs(data.items) do assert(type(key)=='number' and key%1==0 and key>=1 and key<=#data.items,'Stockpile items must be an ordered array');count=count+1 end
 assert(count==#data.items,'Stockpile item array has gaps')
 local seen={}
 for _,item in ipairs(data.items) do
  assert(type(item)=='table' and type(item.code)=='string' and #item.code>0 and #item.code<=128 and item.code:match('^[%w_]+$') and not seen[item.code], 'Invalid or duplicate stockpile item')
  assert(type(item.amount)=='number' and item.amount%1==0 and item.amount>=0 and item.amount<=32767,'Invalid stockpile amount')
  seen[item.code]=true
 end
end
function api.capture(actor)
 local c=component(actor);if not c then return end
 local items={}
 c.Items:ForEach(function(_,v) local e=v:get();if e.Quantity>0 then items[#items+1]={code=e.CodeName:ToString(),amount=e.Quantity} end end)
 table.sort(items,function(a,b) return a.code<b.code end)
 return {items=items}
end
function api.limit(c,code,restoredItems)
 local maximum
 c.Configs:ForEach(function(_,v)
  local cfg=v:get()
  if cfg.Type==1 then
   local allowed=cfg.ValidEntriesOverride:GetArrayNum()==0
   cfg.ValidEntriesOverride:ForEach(function(_,v) if v:get():ToString()==code then allowed=true end end)
   if not allowed then return end
   local limit=cfg.QuantityLimit;if limit<=0 then limit=cfg.TotalQuantityLimit end
   pcall(function() cfg.QuantityOverrides:ForEach(function(k,value) if k:get():ToString()==code then limit=value:get() end end) end)
   if limit>0 then
    local total=cfg.TotalQuantityLimit;local used=0
    if total>0 then
     if restoredItems then for _,item in ipairs(restoredItems) do if item.code~=code then used=used+item.amount end end
     else c.Items:ForEach(function(_,v) local item=v:get();if item.CodeName:ToString()~=code then used=used+item.Quantity end end) end
     limit=math.min(limit,math.max(0,total-used))
    end
    maximum=math.max(maximum or 0,math.min(32767,limit))
   end
  end
 end)
 assert(maximum~=nil and maximum>=0,'No item capacity for '..code)
 return maximum
end
function api.refreshVisuals(actor,world,pc,c)
 local renderClass=StaticFindObject('/Script/War.ItemGroupRenderComponent')
 local meshClass=StaticFindObject('/Script/Engine.InstancedStaticMeshComponent')
 local renderers=game(function() return actor:K2_GetComponentsByClass(renderClass) end)
 if #renderers==0 then return end
 local meshes=game(function() return actor:K2_GetComponentsByClass(meshClass) end)
 for _,wrapped in ipairs(renderers) do
  local renderer=wrapped:get();local children=0
  for _,meshWrapped in ipairs(meshes) do
   local mesh=meshWrapped:get();local parent=game(function() return mesh:GetAttachParent() end)
   if valid(parent) and parent:GetAddress()==renderer:GetAddress() then
    assert(native('render_refresh')(world:GetAddress(),pc:GetAddress(),renderer:GetAddress(),c:GetAddress(),mesh:GetAddress())==1,'Could not refresh native resource meshes')
    children=children+1
   end
  end
  if children==0 then native('render_refresh')(world:GetAddress(),pc:GetAddress(),renderer:GetAddress(),c:GetAddress(),0) end
 end
end
function api.set(world,pc,c,code,amount,deferVisuals)
 local maximum=api.limit(c,code)
 assert(type(amount)=='number' and amount%1==0 and amount>=0 and amount<=maximum,'Amount must be between 0 and '..maximum)
 local name=FName(code)
 assert(native('known_item')(name:GetComparisonIndex(),0)==1,'Unknown resource: '..code)
 local entry=StaticFindObject('/Script/War.StockpileEntry')
 assert(native('stockpile_set')(world:GetAddress(),pc:GetAddress(),c:GetAddress(),entry:GetAddress(),name:GetComparisonIndex(),0,amount)==1,'Native stockpile update failed')
 game(function() c:OnRep_Items() end)
 if not deferVisuals then local actor=game(function() return c:GetOwner() end);if valid(actor) then api.refreshVisuals(actor,world,pc,c) end end
end
function api.apply(actor,data,world,pc)
 if not data then return end;api.validate(data)
 local c=component(actor);assert(c,'Saved building has no item stockpile')
 -- Check every saved amount before changing this actor's existing resources.
 for _,item in ipairs(data.items) do
  local name=FName(item.code);assert(native('known_item')(name:GetComparisonIndex(),0)==1,'Unknown saved resource: '..item.code)
  assert(item.amount<=api.limit(c,item.code,data.items),'Saved resource exceeds capacity: '..item.code)
 end
 local current=api.capture(actor)
 for _,item in ipairs(current.items) do api.set(world,pc,c,item.code,0,true) end
 for _,item in ipairs(data.items) do api.set(world,pc,c,item.code,item.amount,true) end
 api.refreshVisuals(actor,world,pc,c)
end
function api.open(world,pc,actor,log)
 assert(valid(world) and not valid(world.NetDriver) and valid(world.AuthorityGameMode) and world.AuthorityGameMode:IsA('/Script/War.SimGameMode') and pc:IsLocalController() and pc:HasAuthority() and pc.Role==3,'Inventory editor requires standalone authority')
 if not valid(actor) or not actor:IsA('/Script/War.BuildableStructure') then return false end
 local screen=actor.ScreenToUse
 if screen==0 or screen==33 or screen==44 then log('This building has no native inventory screen');return false end
 local hammer
 for _,candidate in ipairs(FindAllOf('HammerComponent') or {}) do if valid(candidate) and candidate:GetOwner():GetAddress()==pc.Pawn:GetAddress() then hammer=candidate;break end end
 -- Facility modifications can be requested from this screen; clear their costs first.
 local prepared,prepareError=pcall(function() dofile(d..'modification-upgrades.lua').prepare(world,pc,actor,log) end)
 if not prepared then log('Modification costs not cleared: '..tostring(prepareError)) end
 game(function() pc:ClientGotoScreen(0) end)
 assert(native('inventory_open')(world:GetAddress(),pc:GetAddress(),actor:GetAddress(),valid(hammer) and hammer:GetAddress() or 0)==1,'Could not open native building inventory')
 local c=component(actor)
 assert(native('request_activate')(world:GetAddress(),pc:GetAddress(),c and c:GetAddress() or 0)==1,'Sandbox retrieval interception unavailable')
 assert(native('inventory_activate')(world:GetAddress(),pc:GetAddress(),c and c:GetAddress() or 0)==1,'Native inventory click capture unavailable')
 assert(native('slot_activate')(world:GetAddress(),pc:GetAddress(),c and c:GetAddress() or 0)==1,'Native stockpile slot capture unavailable')
 local hover=native('hover_activate')(world:GetAddress(),pc:GetAddress(),c and c:GetAddress() or 0)
 -- -10: tooltip capture is not ported to this game build; the rest of the editor still works.
 if hover==-10 then log('Stockpile tooltip capture is unavailable on this Foxhole build') else assert(hover==1,'Stockpile tooltip capture unavailable') end
 api.active={world=world,pc=pc,pawn=pc.Pawn,actor=actor,component=c,screen=screen};api.log=log
 log('Opened building inventory: '..actor:GetFullName()..'; upgrade mode disabled')
 return true
end
-- Empty-slot edits replace retrieval; do not leave its predicted activity running.
function api.clearRetrieval(active)
 local world,pc=active.world,active.pc
 if not valid(world) or valid(world.NetDriver) or not valid(world.AuthorityGameMode)
  or not world.AuthorityGameMode:IsA('/Script/War.SimGameMode') or not valid(pc)
  or not pc:IsLocalController() or not pc:HasAuthority() then return false end
 local pawn=pc.Pawn
 if not valid(pawn) or pawn.Role~=3 or valid(pawn.CurrentVehicle)
  or (active.pawn and (not valid(active.pawn) or active.pawn:GetAddress()~=pawn:GetAddress()))
  then return false end
 local state=pawn.CharacterActivityStateInternal
 if state~=25 and state~=0 then return false end
 if state==25 then game(function() pc:ServerCancelRetrieval() end) end
 -- There is no server retrieval to finish after the editor intercepts the request.
 if pawn.CharacterActivityStateInternal==25 then
  pawn.CharacterActivityStateInternal=0
  game(function() pawn:OnRep_CharacterActivityState() end)
 end
 local montage=game(function() return pawn:GetCurrentMontage() end)
 if valid(montage) and (state==25 or montage:GetFullName():find('Tinkering',1,true)) then
  game(function() pawn:StopAnimMontage(montage) end)
  return true
 end
 return state==25
end
local function settleRetrieval(active)
 api.cleanup={world=active.world,pc=active.pc,pawn=active.pawn or (valid(active.pc) and active.pc.Pawn or nil),ticks=12}
 api.clearRetrieval(api.cleanup)
end
local function restoreBindings()
 local runtime=_G.FoxholeGameThreadRuntime
 if api.savedBindings and runtime then
  for _,binding in ipairs(runtime.bindings) do api.savedBindings[#api.savedBindings+1]=binding end
  for _,binding in ipairs(api.savedBindings) do binding.held=true end
  runtime.bindings=api.savedBindings
 end
 api.savedBindings=nil
end
function api.prompt(code)
 if api.pending or not api.active then return end
 local active=api.active;local maximum=api.limit(active.component,code)
 settleRetrieval(active)
 native('quantity_reset')()
 assert(native('quantity_dialog')(maximum,math.floor(maximum/4))==1,'Could not open quantity dialog')
 api.pending={active=active,code=code}
 local runtime=_G.FoxholeGameThreadRuntime
 if runtime then ExecuteInGameThread(function()
  if api.pending and not api.savedBindings then api.savedBindings=runtime.bindings;runtime.bindings={} end
 end) end
end
local function pollDialog()
 local pending=api.pending;if not pending then return end
 -- A native click may arrive after the physical key callback opened the dialog.
 native('request_event')();native('slot_event')();native('inventory_event')()
 local state,amount=native('quantity_result')()
 local active=pending.active
 if not valid(active.world) or valid(active.world.NetDriver) or not valid(active.pc) or not valid(active.actor) or not valid(active.component) then
  native('quantity_cancel')();pending.cancelled=true
 end
 if state==1 then return end
 api.pending=nil;restoreBindings();native('quantity_reset')()
 settleRetrieval(active)
 if state==2 and not pending.cancelled then
  local ok,err=pcall(api.set,active.world,active.pc,active.component,pending.code,amount)
  if ok then api.log('Set '..pending.code..' to '..amount) else api.log('Resource update failed: '..tostring(err)) end
 elseif state==4 then api.log('Could not create quantity dialog') end
end
function api.poll()
 if api.cleanup then local cleanup=api.cleanup;api.clearRetrieval(cleanup);cleanup.ticks=cleanup.ticks-1;if cleanup.ticks<=0 then api.cleanup=nil end end
 if api.active then api.clearRetrieval(api.active) end
 pollDialog()
 if api.pending then return end
 local active=api.active;if not active then return end
 if not valid(active.world) or valid(active.world.NetDriver) or not valid(active.pc) or not valid(active.actor) or native('inventory_screen')(active.pc:GetAddress())~=active.screen then
  if valid(active.world) and valid(active.pc) then native('inventory_activate')(active.world:GetAddress(),active.pc:GetAddress(),0);native('slot_activate')(active.world:GetAddress(),active.pc:GetAddress(),0);native('request_activate')(active.world:GetAddress(),active.pc:GetAddress(),0) end
  settleRetrieval(active)
  api.active=nil;return
 end
 local address,code=native('request_event')()
 if address==0 then address,code=native('slot_event')() end
 if address==0 then address,code=native('inventory_event')() end
 if address~=0 and active.component and address==active.component:GetAddress() then
  api.log('Stockpile slot clicked: '..code..'; capacity='..api.limit(active.component,code))
  if api.prompt then api.prompt(code) end
 end
end
function api.install(log)
 if api.tooltipRevision~=2 then
  local runtime=_G.FoxholeGameThreadRuntime
  if runtime then for i=#runtime.bindings,1,-1 do local binding=runtime.bindings[i];local info=debug.getinfo(binding.callback,'S')
   if binding.key==0x01 and info and info.source:find('building%-inventory.lua') then table.remove(runtime.bindings,i) end
  end end
  api.tooltipInstalled=false;api.tooltipRevision=2
 end
 if not api.tooltipInstalled then
  hotkeys.bind('Fire',0x01,function()
   local ok,err=pcall(game,function()
    local a=api.active
    if not a or api.pending or not valid(a.pc) or native('inventory_screen')(a.pc:GetAddress())~=a.screen then return end
    local code,kind=native('hover_item')()
    if code~='' then api.log('Tooltip slot: '..code..'; type='..kind);api.prompt(code) end
   end)
   if not ok then for i=1,12 do if type(err)=='function' then local _,v=pcall(err);err=v end end;log('Stockpile click: '..tostring(err)) end
  end)
  api.tooltipInstalled=true
 end
 if api.installed then return end
 hotkeys.bind('BuildingInventory',0x49,function()
  local ok,err=pcall(game,function()
   local engine=FindFirstOf('GameEngine');local world=valid(engine) and valid(engine.GameViewport) and engine.GameViewport.World
   if not valid(world) or valid(world.NetDriver) or not valid(world.AuthorityGameMode) or not world.AuthorityGameMode:IsA('/Script/War.SimGameMode') then return end
   local pc=StaticFindObject('/Script/Engine.Default__GameplayStatics'):GetPlayerController(world,0)
   if not valid(pc) or not pc:IsLocalController() or not pc:HasAuthority() or pc.Role~=3 or not valid(pc.Pawn) then return end
   if (_G.FoxholeBuildingSaves or {}).busy or (_G.FoxholePlannerPreview or {}).active then return end
   if native('inventory_screen')(pc:GetAddress())~=0 and native('inventory_screen')(pc:GetAddress())~=33 then return end
   local actor=dofile(d..'native-controls.lua')().actor(pc)
   if valid(actor) and _G.FoxholeHoverHighlight and _G.FoxholeHoverHighlight.clear then pcall(_G.FoxholeHoverHighlight.clear) end
   if valid(actor) then api.open(world,pc,actor,log) end
  end)
  if not ok then for i=1,12 do if type(err)=='function' then local _,v=pcall(err);err=v end end;log('Building inventory: '..tostring(err)) end
 end)
 api.installed=true;log('I opens native building inventory')
end
function api.adaptRunningTimer()
 if api.timerAdapted then return end
 local runtime=_G.FoxholeGameThreadRuntime
 for _,timer in ipairs(runtime and runtime.timers or {}) do
  local info=debug.getinfo(timer.callback,'S')
  if info and (info.source:find('native%-placement.lua') or info.source:find('power%-lines.lua')) then
   local original=timer.callback
   timer.callback=function() local result=original();game(api.poll);return result end
   api.timerAdapted=true;return
  end
 end
end
return api



