-- Explicit vehicle placement only; no tick loop and no remote session support.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local hotkeys=dofile(directory..'hotkeys.lua')
local api=_G.FoxholeVehiclePlacement or {index=1,yaw=0,spawned={}}
api.spawned=api.spawned or {}
_G.FoxholeVehiclePlacement=api
local function valid(o) return o and o:IsValid() end
-- Preserve the vehicle's configured fuel (including petrol/heavy oil variants).
-- Standalone property writes do not trigger replication notifications automatically.
function api.fillFuel(actor)
 local fuel=actor.FuelTank
 if not fuel or type(fuel.FuelCapacity)~='number' or fuel.FuelCapacity<=0
  or actor:IsA('/Script/War.Bicycle') then return false end
 local previous={RemainingFuel=fuel.RemainingFuel,FuelCapacity=fuel.FuelCapacity,
  FuelItemCodeName=fuel.FuelItemCodeName,bCanSiphon=fuel.bCanSiphon,
  bCanRefuelFromTanker=fuel.bCanRefuelFromTanker}
 if not api.fuelNative then api.fuelNative=assert(package.loadlib(directory..'foxhole-vehicle-v3-r4.dll','vehicle_fuel')) end
 local status=api.fuelNative(actor:GetAddress(),fuel:GetStructAddress(),1)
 assert(status==1,'Native fuel initialization rejected: '..tostring(status))
 actor:OnRep_FuelTank(previous)
 return true
end
-- UE4SS key callbacks can repeat while held. Poll release only during a press.
function api.singleInsertPress(place,isDown)
 local held=false
 return function(...)
  if held then return end
  held=true
  LoopAsync(50,function()
   ExecuteInGameThread(function()
    local ok,down=pcall(isDown)
    if not ok or not down then held=false end
   end)
   return not held
  end)
  return place(...)
 end
end
-- The existing Insert binding looks up api.place on each press, including live updates.
function api.refreshPlace()
 api.place=api.singleInsertPress(function()
  local world,pc=api.context()
  assert(not (_G.FoxholeBuildingSaves or {}).busy,'Wait for save/load to finish')
  local ray=assert(package.loadlib(directory..'foxhole-placement-v10-r4.dll','cursor_ray'))
  local trace=assert(package.loadlib(directory..'foxhole-world-v20-r4.dll','ground_height'))
  local hit,x,y,z,dx,dy,dz=ray(pc:GetAddress())
  assert(hit==1 and math.abs(dz)>0.0001,'Cursor does not point at terrain')
  local height=pc.Pawn:K2_GetActorLocation().Z
  local system=StaticFindObject('/Script/Engine.Default__KismetSystemLibrary')
  local px,py
  for i=1,4 do
   local t=(height-z)/dz
   if t<0 or t>100000 then px=nil;break end
   px,py=x+dx*t,y+dy*t
   local found,h=trace(system:GetAddress(),world:GetAddress(),px,py)
   if found~=1 then px=nil;break end
   height=h
  end
  local boat=dofile(directory..'boat-placement.lua')
  local context=boat.context(world,api.catalog[api.index],nil,150)
  local point=boat.cursor(context,x,y,z,dx,dy,dz,px and (height-z)/dz)
  if not point then
   assert(px,'No ground or water at vehicle placement point')
   point={X=px,Y=py,Z=height+150}
  end
  return api.spawnAt(world,pc,api.index,point,{Pitch=0,Yaw=api.yaw,Roll=0})
 end,function() return hotkeys.down('SpawnSelectedVehicle') end)
end
function api.loadCatalog()
 local file=assert(io.open(directory..'vehicle-catalog.json','rb'))
 api.catalog=dofile(directory..'save-json.lua').decode(file:read('*a'));file:close()
end
-- Module level so a live re-run of this file replaces it; the Insert key and preview look it up on each use.
function api.spawnAt(world,pc,index,point,rotation,rail,options)
 local log=api.log or print
 assert(valid(world) and not valid(world.NetDriver) and valid(world.AuthorityGameMode) and valid(pc) and pc:IsLocalController() and pc:HasAuthority(),'Vehicle spawning requires local standalone authority')
 local row=assert(api.catalog[index],'Unknown vehicle')
 local cls=StaticFindObject(row.class)
 if not valid(cls) then cls=LoadAsset(row.class) end
 assert(valid(cls) and cls:IsA('/Script/CoreUObject.Class'),'Vehicle asset unavailable: '..row.class)
 local cdo=cls:GetCDO()
 assert(valid(cdo) and cdo:IsA('/Script/War.SimVehicle'),'Catalog asset is not a vehicle')
 -- Vet 1/2 are the game's Tier 2/3 upgrades; vehicles without tier upgrades spawn at their normal tier.
 local vet=row.vet and math.max(0,math.min(2,math.floor(tonumber(options and options.vet) or 0))) or 0
 local actor=dofile(directory..'vehicle-spawn.lua').spawn(world,pc,cls,point,rotation,log,vet)
 assert(valid(actor),'Vehicle spawn failed: '..row.code)
 local initialized,initializationError=pcall(function()
 if type(actor.TeamId)=='number' then actor.TeamId=pc.Pawn.TeamId end
 actor:SetActorHiddenInGame(false)
 if rail then dofile(directory..'vehicle-rail.lua').bind(world,pc,actor,rail) end
 api.fillFuel(actor)
 actor.bIsVehicleLocked=false
 api.spawned[actor:GetAddress()]={actor=actor,world=world}
 dofile(directory..'vehicle-setup.lua').prepare(world,pc,actor,log)
 local saves=_G.FoxholeBuildingSaves
 if saves and saves.recordVehicle then saves.recordVehicle(world,actor,row,options and options.order) end
 end)
 if not initialized then api.spawned[actor:GetAddress()]=nil;actor:K2_DestroyActor();error(initializationError) end
 log('Placed local vehicle '..row.code..(vet>0 and ' (Vet '..vet..')' or '')..' at '..point.X..','..point.Y..','..point.Z)
 return actor
end
function api.install(log)
 api.log=log
 if api.installed then return end
 api.loadCatalog()
 if not api.defaultSelected then
  for i,row in ipairs(api.catalog) do if row.code=='Mech' then api.index=i;break end end
  api.defaultSelected=true
 end
 local function context()
  local engine=FindFirstOf('GameEngine')
  local world=valid(engine) and valid(engine.GameViewport) and engine.GameViewport.World
  assert(valid(world) and not valid(world.NetDriver) and valid(world.AuthorityGameMode)
   and world.AuthorityGameMode:IsA('/Script/War.SimGameMode'),'Vehicles require standalone explorer')
  local pc=StaticFindObject('/Script/Engine.Default__GameplayStatics'):GetPlayerController(world,0)
  assert(valid(pc) and pc:IsLocalController() and pc:HasAuthority() and pc.Role==3 and valid(pc.Pawn),'Local player unavailable')
  return world,pc
 end
 api.context=context
 local function selected()
  local row=api.catalog[api.index]
  log('Vehicle selected: '..row.code..' - '..row.name..'; heading='..api.yaw..'; Insert places at cursor')
 end
 local function run(fn)
  ExecuteInGameThread(function()
   local ok,err=pcall(fn)
   if not ok then
    if type(err)=='function' then local _,detail=pcall(err);if type(detail)=='string' then err=detail end end
    log('Vehicle placement: '..tostring(err))
   end
  end)
 end
 api.refreshPlace()
 hotkeys.bind('SpawnSelectedVehicle',0x2D,function() run(api.place) end)
 hotkeys.bind('NextVehicle',0x21,function() run(function() context();api.index=api.index%#api.catalog+1;selected() end) end)
 hotkeys.bind('PreviousVehicle',0x22,function() run(function() context();api.index=(api.index-2)%#api.catalog+1;selected() end) end)
 local register=RegisterConsoleCommandHandler
 register('foxvehicles',function(_,args,output)
  args=args or {}
  local count=0
  local function line(text)
   log(text)
   if output then output:Log(text) end
  end
  local filter=(args[1] or ''):lower()
  for _,row in ipairs(api.catalog) do
   if (row.code..' '..row.name):lower():find(filter,1,true) then count=count+1;line(row.code..' - '..row.name) end
  end
  line(tostring(count)..' vehicles. Select: foxvehicle CODE [heading]; Insert places.')
  return true
 end)
 register('foxvehicle',function(_,args,output)
  args=args or {}
  if output then output:Log('Vehicle selection requested. Insert places after selection; foxvehicles lists codes.') end
  run(function()
   context()
   local query=(args[1] or ''):lower()
   local found=false
   for i,row in ipairs(api.catalog) do if row.code:lower()==query or row.class:match('([^/.]+)_C$'):lower()==query then api.index=i;found=true;break end end
   assert(found,'Usage: foxvehicle CODE [heading]; foxvehicles lists codes')
   if args[2] then local yaw=tonumber(args[2]);assert(yaw and yaw==yaw and math.abs(yaw)<1e6,'Invalid heading');api.yaw=yaw%360 end
   selected()
  end)
  return true
 end)
 dofile(directory..'vehicle-browser.lua').install(log)
 dofile(directory..'rail-coupling.lua').install(log)
 api.installed=true
 log('Vehicle placement ready: foxvehicles lists catalog; foxvehicle CODE [heading] selects; Insert places; Page Up/Page Down cycles.')
end
return api

