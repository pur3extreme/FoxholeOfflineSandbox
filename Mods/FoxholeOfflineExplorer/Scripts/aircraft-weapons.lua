local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local hotkeys=dofile(directory..'hotkeys.lua')
local api=_G.FoxholeAircraftWeapons or {}
_G.FoxholeAircraftWeapons=api
api.native=nil

local function valid(object)
 return object and object:IsValid()
end

local function isPilot(world,pc,aircraft)
 return valid(world) and not valid(world.NetDriver) and valid(pc) and valid(aircraft)
  and valid(pc.Pawn) and pc.Pawn:GetAddress()==aircraft:GetAddress()
  and aircraft:IsA('/Script/War.AirVehicle')
end

local function native(world,pc,aircraft,mode)
 if not api.native then
  api.native=assert(package.loadlib(directory..'foxhole-aircraft-weapons-v3-r3.dll','aircraft_weapon'))
 end
 return api.native(world:GetAddress(),pc:GetAddress(),aircraft:GetAddress(),mode)
end

-- Ground point under the mouse cursor (the same lookup the vehicle gunners use).
local function cursorPoint(entry,from)
 api.cursor=api.cursor or assert(package.loadlib(directory..'foxhole-vehicle-v10-r3.dll','weapon_cursor'))
 local hit,x,y,z=api.cursor(entry.pc:GetAddress(),entry.vehicle:GetAddress(),entry.world:GetAddress())
 if hit==1 then return {X=x,Y=y,Z=z} end
 local ray=assert(package.loadlib(directory..'foxhole-placement-v10-r3.dll','cursor_ray'))
 local ok,rx,ry,rz,dx,dy,dz=ray(entry.pc:GetAddress())
 if ok~=1 or math.abs(dz)<0.0001 then return nil end
 local ground=assert(package.loadlib(directory..'foxhole-world-v20-r3.dll','ground_height'))
 local system=StaticFindObject('/Script/Engine.Default__KismetSystemLibrary')
 local height=from.Z-5000
 for _=1,4 do
  local t=(height-rz)/dz;if t<0 or t>200000 then return nil end
  x,y=rx+dx*t,ry+dy*t
  local found,h=ground(system:GetAddress(),entry.world:GetAddress(),x,y)
  if found~=1 then return nil end;height=h
 end
 return {X=x,Y=y,Z=height}
end

-- Pilot rocket planes (DriverType 2). Offline the native fire tick only reads the
-- rack count, so launch the plane's own rocket here: aimed at the cursor, at plane
-- speed + RocketData.LaunchSpeed (as the native range check uses), with the plane's
-- own inaccuracy cone, one rocket per DriverBombCooldownOverride.
-- Returns true while the held fire button should keep repeating.
-- Effective half-angle (degrees) of the rocket spread. Faster dives are more accurate:
-- the full RocketData angle up to 130 kts on the in-game gauge, then shrinking linearly to
-- 1 degree at the plane's max dive speed (143 kts). Calibrated live: 118 kts on the gauge = 1744 uu/s,
-- so 1 kt = 14.78 uu/s and 143 kts = 2113 uu/s (close to the movement's GetMaxSpeed 2100).
local DIVE_SPREAD=1
local ROCKET_DIVE_SPEED=2113
local ROCKET_SPREAD_START=1921 -- 130 kts
local function rocketSpread(angle,speed,aircraft)
 local t=math.min(math.max((speed-ROCKET_SPREAD_START)/(ROCKET_DIVE_SPEED-ROCKET_SPREAD_START),0),1)
 if angle<=DIVE_SPREAD then return angle end
 return angle+(DIVE_SPREAD-angle)*t
end
-- Held fire waits the plane's own cooldown (DriverBombCooldownOverride); a fresh click may fire
-- again after this many seconds, as the game allows for manual clicking.
local MANUAL_ROCKET_GAP=0.25
local function firePilotRocket(entry,aircraft,manual)
 if aircraft.LandingGearState~=0 and not aircraft.bCanFireWithLandingGearDown then
  entry.log('Raise the landing gear to fire rockets');return false
 end
 local mount=entry.character and entry.character.MountComponent
 if not valid(mount) or not mount.bIsEquipped then return false end
 local infos=aircraft.GunnerInfos
 local index=mount.MountIndex
 if index<0 or index>=infos:GetArrayNum() then return false end
 local info=infos[index+1]
 if info.AmmoAmount<=0 then entry.log('Out of rockets: R reloads');return false end
 local statics=StaticFindObject('/Script/Engine.Default__GameplayStatics')
 local now=statics:GetTimeSeconds(entry.world)
 if api.rocketPlane==aircraft:GetAddress() then
  local ready=manual and (api.lastRocket or 0)+MANUAL_ROCKET_GAP or api.nextRocket
  if ready and now<ready then return true end
 end
 local class=aircraft.BombProjectileClass
 local location=aircraft:K2_GetActorLocation()
 local forward=aircraft:GetActorForwardVector()
 local origin={X=location.X+forward.X*400,Y=location.Y+forward.Y*400,Z=location.Z+forward.Z*400-150}
 -- As in the game, rockets fly along the plane's nose, not toward the mouse.
 local dx,dy,dz=forward.X,forward.Y,forward.Z
 local length=math.sqrt(dx*dx+dy*dy+dz*dz)
 if length<1 then return true end
 local launch,spreadV,spreadH=2000,0,0
 pcall(function()
  local data=aircraft.RocketData
  launch,spreadV,spreadH=data.LaunchSpeed,data.MaxVerticalInaccuracyAngle,data.MaxHorizontalInaccuracyAngle
 end)
 local v=aircraft:GetVelocity()
 local carried=math.sqrt(v.X^2+v.Y^2+v.Z^2)
 -- Faster dives tighten the scatter (see rocketSpread); speed = plane speed + launch push.
 spreadH,spreadV=rocketSpread(spreadH,carried,aircraft),rocketSpread(spreadV,carried,aircraft)
 local speed=carried+launch
 local yaw=math.atan(dy,dx)+math.rad((math.random()*2-1)*spreadH)
 local pitch=math.atan(dz,math.sqrt(dx*dx+dy*dy))+math.rad((math.random()*2-1)*spreadV)
 local velocity={X=math.cos(pitch)*math.cos(yaw)*speed,Y=math.cos(pitch)*math.sin(yaw)*speed,Z=math.sin(pitch)*speed}
 local code=info.AmmoName
 if code:ToString()=='None' then code=mount.AmmoName end
 if not dofile(directory..'player-projectiles.lua').launchPilotRocket(entry,class,origin,velocity,code) then
  entry.log('Could not launch the aircraft rocket');return false
 end
 info.AmmoAmount=info.AmmoAmount-1
 aircraft:OnRep_GunnerInfos()
 local cooldown=aircraft.DriverBombCooldownOverride
 api.rocketPlane=aircraft:GetAddress()
 api.lastRocket=now
 api.nextRocket=now+(cooldown>0 and cooldown or 0.5)
 return true
end

-- manual: true for a fresh click of Fire, false/nil while the button is held.
function api.dropPilotBomb(manual)
 local entry=_G.FoxholeVehicleEntry
 if not entry or not isPilot(entry.world,entry.pc,entry.vehicle) then return false end
 local aircraft=entry.vehicle
 if aircraft.DriverType==2 then
  if not valid(entry.character) or (_G.FoxholeBuildingSaves or {}).busy or (_G.FoxholeMapTeleport or {}).pc then return false end
  return firePilotRocket(entry,aircraft,manual)
 end
 local mount
 for _,ref in ipairs(aircraft:K2_GetComponentsByClass(StaticFindObject('/Script/War.VehicleSeatComponent'))) do
  local seat=ref:get()
  if valid(seat) and valid(seat.MountComponent) then
   local candidate=seat.MountComponent:GetCDO()
   if valid(candidate) and candidate:IsA('/Script/War.AirBomberMountComponent') then
    mount=candidate
    break
   end
  end
 end
 if not mount then return false end
 if valid(entry.character) and entry.pc:IsLocalController() and entry.pc:HasAuthority()
  and not (_G.FoxholeBuildingSaves or {}).busy and not (_G.FoxholeMapTeleport or {}).pc then
  if not dofile(directory..'player-projectiles.lua').dropVehicleBomb(entry,mount) then
   entry.log('Could not release the native bomb projectile')
  end
 end
 return true
end

-- Rocket spread cone: while the aim button (right mouse) is held in a pilot rocket
-- plane, a translucent cone runs from the launch point toward the cursor. Its
-- half-angle is the plane's RocketData inaccuracy (each rocket is launched within
-- that angle of the aim line, see firePilotRocket) and it ends where the rockets
-- would hit the cursor point, or at their fuse range (plane speed + LaunchSpeed,
-- times the projectile's AutoDetonateTime) if that is nearer. Rockets fly straight
-- (projectile gravity scale 0), so the cone is the real trajectory envelope.
local function coneLoad(path)
 local o=StaticFindObject(path)
 if not valid(o) then o=LoadAsset(path) end
 return valid(o) and o or nil
end
local function coneDestroy()
 local c=api.cone
 api.cone=nil
 if c and valid(c.actor) then c.actor:K2_DestroyActor() end
end
local function coneCreate(world)
 local mesh=assert(coneLoad('/Engine/BasicShapes/Cone.Cone'),'Cone mesh unavailable')
 -- The game's range-overlay material takes an Opacity parameter; fall back to the build ghost.
 local fill=coneLoad('/Game/FX/Materials/RangeVisualizationMaterial.RangeVisualizationMaterial')
 local ghost
 if fill then
  ghost=StaticFindObject('/Script/Engine.Default__KismetMaterialLibrary'):CreateDynamicMaterialInstance(world,fill,FName('RocketSpreadCone'))
  if valid(ghost) then
   ghost:SetScalarParameterValue(FName('Fade Distance'),2)
   ghost:SetScalarParameterValue(FName('Opacity'),api.coneOpacity or 0.1)
  end
 end
 if not valid(ghost) then ghost=assert(coneLoad('/Game/Materials/Structures/BuildGhost.BuildGhost'),'Cone material unavailable') end
 local actor=world:SpawnActor(StaticFindObject('/Script/Engine.StaticMeshActor'),{X=0,Y=0,Z=0},{Pitch=0,Yaw=0,Roll=0})
 assert(valid(actor),'Cannot create the rocket spread cone')
 local component=actor.StaticMeshComponent
 component:SetMobility(2)
 actor:SetActorEnableCollision(false)
 component:SetStaticMesh(mesh)
 component:SetMaterial(0,ghost)
 component:SetCastShadow(false)
 actor:SetActorHiddenInGame(true)
 api.cone={world=world,actor=actor,shown=false}
 return api.cone
end
local function coneHide()
 local c=api.cone
 if c and c.shown and valid(c.actor) then c.actor:SetActorHiddenInGame(true) end
 if c then c.shown=false end
end
local function coneUpdate(entry,aircraft)
 if not hotkeys.down('CameraLook') then coneHide();return end
 local location=aircraft:K2_GetActorLocation()
 local forward=aircraft:GetActorForwardVector()
 -- Same launch point and direction as firePilotRocket.
 local origin={X=location.X+forward.X*400,Y=location.Y+forward.Y*400,Z=location.Z+forward.Z*400-150}
 local launch,spreadV,spreadH,fuse=2000,0,0,4
 pcall(function()
  local data=aircraft.RocketData
  launch,spreadV,spreadH=data.LaunchSpeed,data.MaxVerticalInaccuracyAngle,data.MaxHorizontalInaccuracyAngle
 end)
 pcall(function()
  local f=aircraft.BombProjectileClass:GetCDO().AutoDetonateTime
  if f>0 then fuse=f end
 end)
 local v=aircraft:GetVelocity()
 local carried=math.sqrt(v.X^2+v.Y^2+v.Z^2)
 local reach=(carried+launch)*fuse
 -- Along the nose out to the rockets' fuse range, like the game's own trajectory check.
 local dx,dy,dz=forward.X,forward.Y,forward.Z
 local length=reach
 local spread=math.rad(math.max(rocketSpread(math.max(spreadV,spreadH),carried,aircraft),0.5))
 local c=api.cone
 if not c or c.world~=entry.world or not valid(c.actor) then coneDestroy();c=coneCreate(entry.world) end
 -- Engine cone: 100 units tall, 100 wide at the base, pivot at its centre, tip on +Z.
 -- Point +Z back at the launch point so the tip sits there and the base opens out.
 local math3d=StaticFindObject('/Script/Engine.Default__KismetMathLibrary')
 local rotation=math3d:MakeRotFromZ({X=-dx,Y=-dy,Z=-dz})
 local centre={X=origin.X+dx*length/2,Y=origin.Y+dy*length/2,Z=origin.Z+dz*length/2}
 local width=2*length*math.tan(spread)/100
 c.actor:K2_SetActorLocationAndRotation(centre,rotation,false,{},true)
 c.actor:SetActorScale3D({X=width,Y=width,Z=length/100})
 if not c.shown then c.actor:SetActorHiddenInGame(false);c.shown=true end
end
function api.prepareRocketCone(world,pc,aircraft)
 local ticket={}
 api.coneTicket=ticket
 LoopAsync(33,function()
  if api.coneTicket~=ticket then return true end
  ExecuteInGameThread(function()
   if api.coneTicket~=ticket then return end
   local entry=_G.FoxholeVehicleEntry
   local ok,err=pcall(function()
    if not entry or not valid(entry.vehicle) or not valid(aircraft)
     or entry.vehicle:GetAddress()~=aircraft:GetAddress() or not isPilot(world,pc,aircraft) then
     api.coneTicket=nil;coneDestroy();return
    end
    coneUpdate(entry,aircraft)
   end)
   if not ok then
    api.coneTicket=nil
    pcall(coneDestroy)
    if entry and entry.log then entry.log('Rocket spread cone stopped: '..tostring(err)) end
   end
  end)
  return api.coneTicket~=ticket
 end)
end

function api.prepare(world,pc,aircraft)
 if isPilot(world,pc,aircraft) and aircraft.DriverType==2 then
  api.prepareRocketCone(world,pc,aircraft)
  return
 end
 if not isPilot(world,pc,aircraft) or aircraft.DriverType~=1 then return end
 local ticket={}
 api.aim=ticket
 local wasAiming=false
 local lastWeapon,lastRounds,nextShot
 local statics=StaticFindObject('/Script/Engine.Default__GameplayStatics')
 LoopAsync(33,function()
  if api.aim~=ticket or not isPilot(world,pc,aircraft) then return true end
  local aiming=hotkeys.down('CameraLook')
  local mode=aiming and 3 or (wasAiming and 4 or 0)
  local status,index,rounds=native(world,pc,aircraft,mode)
  wasAiming=aiming
  local firing=hotkeys.down('Fire') and not (_G.FoxholeBuildingSaves or {}).busy
   and not (_G.FoxholeMapTeleport or {}).pc
  if status==1 and firing and rounds>0 then
   local interval=aircraft.WeaponConfigs[index].FiringRate
   if interval>0 then
    local now=statics:GetTimeSeconds(world)
    -- Let the normal input path supply the first shot, then cover missed repeats.
    if not nextShot or lastWeapon~=index or (lastRounds and rounds<lastRounds) then
     nextShot=now+interval
    elseif now>=nextShot then
     local fired,_,remaining=native(world,pc,aircraft,5)
     if fired==1 then rounds=remaining end
     nextShot=now+interval
    end
   end
  else
   nextShot=nil
  end
  lastWeapon,lastRounds=index,rounds
  return false
 end)
end

-- Pilot rocket planes (DriverType 2) keep the pilot's loaded rockets in GunnerInfos.
-- Native ammo lookup (exe 0xd29ba0 -> 0xcf65a0): index = pilot mount MountIndex.
-- In the real game a crew member wrenches them in from outside; offline the reload key
-- refills the rack straight to MaxBombAmmoCount (12).
local function refillPilotRockets(entry,aircraft)
 local mount=entry.character and entry.character.MountComponent
 if not valid(mount) or not mount.bIsEquipped then return false end
 local infos=aircraft.GunnerInfos
 local index=mount.MountIndex
 if index<0 or index>=infos:GetArrayNum() then return false end
 local info=infos[index+1]
 local capacity=aircraft.MaxBombAmmoCount
 if not capacity or capacity<=0 then capacity=12 end
 if info.AmmoAmount>=capacity then
  entry.log('Aircraft rockets already full: '..info.AmmoAmount)
  return false
 end
 if info.AmmoName:ToString()=='None' then info.AmmoName=mount.AmmoName end
 info.AmmoAmount=capacity
 aircraft:OnRep_GunnerInfos()
 entry.log('Aircraft rockets refilled: '..capacity)
 return true
end

function api.reload()
 local entry=_G.FoxholeVehicleEntry
 if not entry or not isPilot(entry.world,entry.pc,entry.vehicle) then return nil end
 local aircraft=entry.vehicle
 if aircraft.DriverType==2 and not (_G.FoxholeBuildingSaves or {}).busy
  and not (_G.FoxholeMapTeleport or {}).pc then
  return refillPilotRockets(entry,aircraft)
 end
 if aircraft.DriverType~=1 or not aircraft.bAllowReloadAsDriver or (_G.FoxholeBuildingSaves or {}).busy
  or (_G.FoxholeMapTeleport or {}).pc then return false end
 local status,index,rounds,capacity=native(entry.world,entry.pc,aircraft,1)
 if status~=1 or rounds>=capacity then return false end
 local config=aircraft.WeaponConfigs[index]
 local ammo=config.AmmoCodeName:ToString()
 local items=aircraft.ItemHolderItems
 for i=1,items:GetArrayNum() do
  local reserve=items[i]
  if reserve.StackSize>0 and reserve.CodeName:ToString()==ammo and valid(reserve.PickupCDO) then
   local result,_,loaded=native(entry.world,entry.pc,aircraft,2)
   if result==1 and loaded>rounds then
    reserve.StackSize=reserve.StackSize-1
    aircraft:OnRep_ItemHolderItems()
    entry.log('Aircraft weapon reloaded: '..loaded..' rounds')
    return true
   end
   return false
  end
 end
 entry.log('No aircraft ammunition for '..ammo)
 return false
end

return api
