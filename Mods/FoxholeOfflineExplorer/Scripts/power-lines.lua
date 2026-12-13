-- Native cable setup shared by normal placement, saves and Planner imports.
local d=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local hotkeys=dofile(d..'hotkeys.lua')
local api=_G.FoxholePowerLines or {};_G.FoxholePowerLines=api
local function valid(o) return o and o:IsValid() end
local function nearest(points,p,exclude)
 local chosen,best=nil,200*200
 for _,point in ipairs(points) do
  if point~=exclude then
   local dx,dy=point.position.X-p.X,point.position.Y-p.Y;local distance=dx*dx+dy*dy
   if distance<best then chosen,best=point,distance end
  end
 end
 return chosen
end
function api.previewEndpoints(rows,row,catalog)
 local points={}
 for _,building in ipairs(rows) do
  local m=catalog.entries[building.plannerKey];local socket=m and m.powerSocket
  if socket then
   local pos=socket.position;local r=math.rad(building.rotation.Yaw);local scale=building.scale
   local x,y=(pos.X or 0)*scale.X,(pos.Y or 0)*scale.Y
   points[#points+1]={position={X=building.position.X+x*math.cos(r)-y*math.sin(r),Y=building.position.Y+x*math.sin(r)+y*math.cos(r),Z=building.position.Z+(pos.Z or 0)*scale.Z}}
  end
 end
 local a=nearest(points,row.position);local b=nearest(points,row.connector.TargetLocation,a)
 return a and a.position or row.position,b and b.position or row.connector.TargetLocation
end
function api.sockets(world)
 local points={};local path=world:GetFullName():match('^[^ ]+ (.+)$')
 for _,component in ipairs(FindAllOf('BuildSocketComponent') or {}) do
  if valid(component) and component:GetFName():ToString():match('^PowerSocket') then
   local owner=component:GetOwner()
   if valid(owner) and owner:IsA('/Script/War.BuildableStructure') and owner:GetFullName():find(path..':',1,true) then
    local p=component:K2_GetComponentLocation()
    points[#points+1]={component=component,position={X=p.X,Y=p.Y,Z=p.Z}}
   end
  end
 end
 return points
end
function api.configure(actor,world,shape,log,points)
 assert(valid(actor) and actor:IsA('/Script/War.PowerLine'),'Power line actor required')
 shape=shape or dofile(d..'connector-shape.lua').capture(actor.ConnectorConfiguration)
 assert(shape,'Power line endpoints unavailable')
 if shape.TargetRotation then
  local rotation=actor:K2_GetActorRotation()
  if math.abs(((shape.TargetRotation.Yaw-rotation.Yaw)%360)-180)>.01 then
   shape.TargetRotation.Yaw=rotation.Yaw+180
   dofile(d..'connector-shape.lua').apply(actor,shape)
  end
 end
 points=points or api.sockets(world)
 local origin=actor:K2_GetActorLocation()
 local start=nearest(points,origin);local finish=nearest(points,shape.TargetLocation,start)
 local a=start and start.position or {X=origin.X,Y=origin.Y,Z=origin.Z}
 local b=finish and finish.position or shape.TargetLocation
 local cable=actor.Cable;assert(valid(cable),'Native cable component unavailable')
 local front,back=actor.FrontSocket,actor.BackSocket
 -- Keep ownership on the line actor so deleting a pole cannot destroy its component.
 front:SetMobility(2);back:SetMobility(2);cable:SetMobility(2)
 front:K2_SetWorldLocation(a,false,{},true);back:K2_SetWorldLocation(b,false,{},true)
 cable:K2_AttachToComponent(front,FName('None'),2,2,2,false)
 cable:SetAttachEndToComponent(back,FName('None'))
 cable.EndLocation.X=0;cable.EndLocation.Y=0;cable.EndLocation.Z=0
 cable.bAttachStart=true;cable.bAttachEnd=true
 local dx,dy,dz=b.X-a.X,b.Y-a.Y,b.Z-a.Z
 cable.CableLength=math.max(10,math.sqrt(dx*dx+dy*dy+dz*dz)*1.02)
 cable:SetHiddenInGame(false,false);cable:SetVisibility(true,false);cable:SetComponentTickEnabled(true);cable:Activate(true)
 if log then log('Native power cable initialized: '..math.floor(cable.CableLength)..' cm; sockets='..tostring(start~=nil)..'/'..tostring(finish~=nil)) end
 return start~=nil and finish~=nil
end
function api.connect(world,pc,left,right,log)
 if not valid(left) or not valid(right) or left:GetAddress()==right:GetAddress() then return end
 local first,last=left.PowerSocket,right.PowerSocket
 if not valid(first) or not valid(last) then return end
 local a,b=first:K2_GetComponentLocation(),last:K2_GetComponentLocation()
 local saves=dofile(d..'building-saves.lua')
 if saves.busy then return end
 local function near(p,q) return (p.X-q.X)^2+(p.Y-q.Y)^2+(p.Z-q.Z)^2<25 end
 for _,entry in ipairs(saves.entries) do
  if entry.kind~='vehicle' and valid(entry.actor) and entry.cdo.CodeName:ToString()=='PowerLine' and not entry.blueprint then
   local cable=entry.actor.Cable;local endComponent=valid(cable) and cable:GetAttachedComponent()
   if valid(endComponent) then
    local p,q=cable:K2_GetComponentLocation(),endComponent:K2_GetComponentLocation()
    if (near(p,a) and near(q,b)) or (near(p,b) and near(q,a)) then log('Power connection already has a local cable');return entry.actor end
   end
  end
 end
 local path='/Game/Blueprints/Structures/Facilities/BPPowerLine.BPPowerLine_C'
 local cls=StaticFindObject(path);if not valid(cls) then cls=LoadAsset(path) end
 assert(valid(cls),'Native power line class unavailable')
 local shape={SocketIndex=0,TargetLocation={X=b.X,Y=b.Y,Z=b.Z},TargetRotation={Pitch=0,Yaw=180,Roll=0},CustomData=0,Flags=0}
 local position={X=a.X,Y=a.Y,Z=a.Z};local angle={Pitch=0,Yaw=math.deg(math.atan(b.Y-a.Y,b.X-a.X)),Roll=0}
 shape.TargetRotation.Yaw=angle.Yaw+180
 local actor=dofile(d..'structure-create.lua')(world,pc,cls:GetCDO(),FName('PowerLine'),position,angle,false,log,shape)
 saves.record(world,actor,cls:GetCDO(),false)
 return actor
end
function api.poll(world,pc)
 if not valid(world) or valid(world.NetDriver) or not valid(pc) then api.draft=nil;return end
 if api.disconnectEvents and (api.disconnectWorld~=world:GetAddress() or api.disconnectController~=pc:GetAddress()) then api.installDisconnect(api.disconnectLog) end
 if api.disconnectEvents then
  local address=api.disconnectEvents()
  if address~=0 then
   local saves=dofile(d..'building-saves.lua');local target
   for _,entry in ipairs(saves.entries) do if valid(entry.actor) and entry.actor:GetAddress()==address then target=entry.actor;break end end
   if not target then for _,pole in ipairs(FindAllOf('PowerPole') or {}) do if valid(pole) and pole:GetAddress()==address then target=pole;break end end end
   if target then api.disconnect(world,target,api.disconnectLog) end
  end
 end
 if not valid(world) or valid(world.NetDriver) or not valid(pc) then api.draft=nil;return end
 local ghost=pc.BuildGhost
 if not valid(ghost) or ghost.bHidden then return end
 if not valid(ghost.CDO) or ghost.CDO.CodeName:ToString()~='PowerLine' then api.draft=nil;return end
 local manual,main=ghost.ManualConnectorSocket,ghost.MainSplineConnector
 if not valid(manual) or not valid(main) then api.draft=nil;return end
 if not api.draft or api.draft.ghost~=ghost:GetAddress() then
  api.draft={ghost=ghost:GetAddress(),world=world,pc=pc,points=api.sockets(world)}
 end
 local state=api.draft
 local a,b=main:K2_GetComponentLocation(),manual:K2_GetComponentLocation()
 state.first=nearest(state.points,a);state.last=nearest(state.points,b,state.first)
 state.time=api.clock()
end
function api.finishDraft(log)
 local state=api.draft
 if not state or not state.first or not state.last or api.clock()-state.time>250 then return end
 api.draft=nil
 local world=FindFirstOf('GameEngine').GameViewport.World;local pc=state.pc
 if not valid(world) or world:GetAddress()~=state.world:GetAddress() or valid(world.NetDriver) or not valid(world.AuthorityGameMode)
  or not world.AuthorityGameMode:IsA('/Script/War.SimGameMode') or not valid(pc) or not pc:IsLocalController() or not pc:HasAuthority() or pc.Role~=3 then return end
 log('Completing native power-line ghost between selected sockets')
 return api.connect(world,pc,state.first.component:GetOwner(),state.last.component:GetOwner(),log)
end
function api.disconnect(world,pole,log)
 if not valid(pole) then return 0 end
 local socket=pole.PowerSocket;if not valid(socket) then return 0 end
 local saves=dofile(d..'building-saves.lua');if saves.busy then return 0 end
 local target=socket:K2_GetComponentLocation();local found={}
 local function attached(p)
  return (p.X-target.X)^2+(p.Y-target.Y)^2<25 and math.abs(p.Z-target.Z)<200
 end
 for _,entry in ipairs(saves.entries) do
  local actor=entry.actor
  if entry.kind~='vehicle' and not entry.blueprint and valid(actor) and valid(entry.cdo) and entry.cdo.CodeName:ToString()=='PowerLine' then
   local cable=actor.Cable;local last=valid(cable) and cable:GetAttachedComponent()
   if valid(cable) and (attached(cable:K2_GetComponentLocation()) or (valid(last) and attached(last:K2_GetComponentLocation()))) then
    found[#found+1]=actor
   end
  end
 end
 api.draft=nil
 for _,actor in ipairs(found) do saves.forget(actor);actor:K2_DestroyActor() end
 if log then log('Disconnected '..#found..' local power lines from '..pole:GetFName():ToString()) end
 return #found
end
function api.installDisconnect(log)
 local engine=FindFirstOf('GameEngine');local world=valid(engine) and valid(engine.GameViewport) and engine.GameViewport.World
 if not valid(world) or valid(world.NetDriver) then return end
 local game=dofile(d..'game-thread-context.lua')().call
 local pc=game(function() return StaticFindObject('/Script/Engine.Default__GameplayStatics'):GetPlayerController(world,0) end)
 if not valid(pc) or not pc:IsLocalController() or not pc:HasAuthority() or pc.Role~=3 then return end
 if api.disconnectWorld~=world:GetAddress() or api.disconnectController~=pc:GetAddress() then
  local install=assert(package.loadlib(d..'foxhole-power-disconnect-v1-r4.dll','install_disconnect'))
  assert(install(world:GetAddress(),pc:GetAddress())==1,'Native power disconnect capture unavailable')
  api.disconnectEvents=assert(package.loadlib(d..'foxhole-power-disconnect-v1-r4.dll','poll_disconnect'))
  api.disconnectWorld=world:GetAddress();api.disconnectController=pc:GetAddress()
 end
 api.disconnectLog=log
 if not api.disconnectInstalled then log('Direct native Disconnect All cleanup installed') end
 api.disconnectInstalled=true
end
function api.install(log)
 api.installDisconnect(log)
 if api.installed then return end
 local game=dofile(d..'game-thread-context.lua')().call
 api.clock=assert(package.loadlib(d..'foxhole-world-v20-r4.dll','clock_ms'))
 hotkeys.bind('Fire',0x01,function()
  local ok,err=pcall(game,api.finishDraft,log)
  if not ok then for i=1,8 do if type(err)=='function' then local _,v=pcall(err);err=v end end;log('Power-line completion failed: '..tostring(err)) end
 end)
 hotkeys.bind('Cancel',0x1b,function() api.draft=nil end)
 hotkeys.bind('BuildMenu',0x42,function() api.draft=nil end)
 RegisterHook('/Script/War.SimPlayerController:ServerSetPowerGridConnectionState',function() end,function(context,lhs,rhs)
  local pc=context:get();local engine=FindFirstOf('GameEngine');local world=valid(engine) and valid(engine.GameViewport) and engine.GameViewport.World
  if not valid(world) or valid(world.NetDriver) or not valid(world.AuthorityGameMode) or not world.AuthorityGameMode:IsA('/Script/War.SimGameMode')
   or not valid(pc) or not pc:IsLocalController() or not pc:HasAuthority() or pc.Role~=3 then return end
  local ok,err=pcall(game,function() return api.connect(world,pc,lhs:get(),rhs:get(),log) end)
  if not ok then
   for i=1,8 do if type(err)=='function' then local _,value=pcall(err);err=value end end
   log('Local power connection failed: '..tostring(err))
  end
 end)
 api.installed=true
 log('Native power-grid connection completion installed')
end
function api.adaptRunningTimer()
 if api.timerAdapted then return end
 local runtime=_G.FoxholeGameThreadRuntime
 for _,timer in ipairs(runtime and runtime.timers or {}) do
  local info=debug.getinfo(timer.callback,'S')
  if info and info.source:find('native%-placement.lua') then
   local original=timer.callback
   timer.callback=function()
    local result=original()
    local engine=(_G.FoxholePlacement or {}).engine
    local world=valid(engine) and valid(engine.GameViewport) and engine.GameViewport.World
    if valid(world) and not valid(world.NetDriver) then
     local pc=StaticFindObject('/Script/Engine.Default__GameplayStatics'):GetPlayerController(world,0)
     if valid(pc) then api.poll(world,pc) end
    end
    return result
   end
   api.timerAdapted=true;return
  end
 end
end
function api.refresh(world,entries,log)
 local lines={}
 for _,entry in ipairs(entries) do
  if entry.kind~='vehicle' and not entry.blueprint and valid(entry.actor) and valid(entry.cdo) and entry.cdo.CodeName:ToString()=='PowerLine' then lines[#lines+1]=entry end
 end
 if #lines==0 then return end
 local points=api.sockets(world)
 for _,entry in ipairs(lines) do api.configure(entry.actor,world,nil,log,points) end
end
return api
