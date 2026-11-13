-- Local gunner controls. Timers exist only during reload or a held fire button.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local hotkeys=dofile(directory..'hotkeys.lua')
local api=_G.FoxholeVehicleWeapons or {nextShot={}}
_G.FoxholeVehicleWeapons=api
local function valid(o) return o and o:IsValid() end
local function same(a,b) return valid(a) and valid(b) and a:GetAddress()==b:GetAddress() end
local function shipArtillery(e,m)
 return m:IsA('/Script/War.ArtilleryGunnerMountComponent') and e.vehicle:IsA('/Script/War.LargeShip')
end
local function context()
 local e=_G.FoxholeVehicleEntry
 if not e or not valid(e.world) or valid(e.world.NetDriver) or not valid(e.world.AuthorityGameMode)
  or not e.world.AuthorityGameMode:IsA('/Script/War.SimGameMode') or not valid(e.pc)
  or not e.pc:IsLocalController() or not e.pc:HasAuthority() or not valid(e.vehicle)
  or not valid(e.character) or not same(e.character.CurrentVehicle,e.vehicle) then return end
 local m=e.character.MountComponent
 if not valid(m) or not same(m:GetOwner(),e.character) or not m.bIsEquipped then return end
 if not m:IsA('/Script/War.TankGunnerMountComponent') and not m:IsA('/Script/War.HitScanMountComponent')
  and not m:IsA('/Script/War.ProjectileGunnerMountComponent') and not shipArtillery(e,m) then return end
 if (_G.FoxholeBuildingSaves or {}).busy or (_G.FoxholeMapTeleport or {}).pc
  or (_G.FoxholeStructureUpgrades or {}).buildMenuOpen then return end
 return e,m
end
local function codeFor(m)
 if m:IsA('/Script/War.MultiAmmoVehicleMountComponent') then return m.MultiAmmo.DesiredAmmoType end
 return m.AmmoName
end
local function native(e,m,mode,code)
 if not api.nativeMagazineV58 then api.nativeMagazineV58=assert(package.loadlib(directory..'foxhole-vehicle-v58.dll','vehicle_weapon')) end
 local status,before,after,capacity,fire,reload,range=api.nativeMagazineV58(e.world:GetAddress(),e.pc:GetAddress(),
  e.vehicle:GetAddress(),e.character:GetAddress(),m:GetAddress(),mode,code:GetComparisonIndex())
 assert(status==1,'Native mounted weapon rejected: '..tostring(status))
 return before,after,capacity,fire,reload,range
end
local function now(e)
 return StaticFindObject('/Script/Engine.Default__GameplayStatics'):GetTimeSeconds(e.world)
end
local function stopFlame(state)
 if valid(state.world) and valid(state.pc) and valid(state.character) and valid(state.mount)
  and api.flameFx(state.world:GetAddress(),state.pc:GetAddress(),0,state.character:GetAddress(),state.mount:GetAddress(),0)==1 then return end
 for _,component in pairs(state.components or {}) do
  if valid(component) then component:Deactivate() end
 end
end
local function flame(e,m,point,hit,t,duration)
 if not api.flameFx then api.flameFx=assert(package.loadlib(directory..'foxhole-vehicle-v67.dll','vehicle_flame_fx')) end
 local state=api.flameStream
 if state and not same(state.mount,m) then
  api.flameStream=nil;stopFlame(state);state=nil
 end
 local status=api.flameFx(e.world:GetAddress(),e.pc:GetAddress(),e.vehicle:GetAddress(),e.character:GetAddress(),m:GetAddress(),
  hit and 2 or 1,point.X,point.Y,point.Z)
 if status~=1 then return end
 if not state then
  state={world=e.world,pc=e.pc,character=e.character,mount=m}
  api.flameStream=state
  LoopAsync(50,function()
   if api.flameStream~=state then return true end
   local current,mount=api.fireContext()
   if current and same(mount,m) and hotkeys.down('Fire') and now(current)<state.expires then return false end
   api.flameStream=nil;stopFlame(state);return true
  end)
 end
 state.components={m.AttachedFlameComponent,m.ImpactBurstFXComponent}
 state.expires=t+math.max(0.15,2*duration)
end
function api.reload()
 local aircraft=_G.FoxholeAircraftWeapons
 if aircraft then
  local reloaded=aircraft.reload()
  if reloaded~=nil then return reloaded end
 end
 local e,m=context();if not e or api.reloading then return false end
 local code=codeFor(m);local before,_,capacity,_,duration=native(e,m,0,code)
 if before>=capacity then return false end
 local ammo=code:ToString()
 local fillRack=ammo=='ATRPGIndirectAmmo' and e.thornfallHatch and m:IsA('/Script/War.ProjectileGunnerMountComponent')
 local function usable(item)
  return item.StackSize>0 and item.CodeName:ToString()==ammo and valid(item.PickupCDO)
 end
 local slot,index
 for i=1,e.vehicle.ItemHolderItems:GetArrayNum() do
  local item=e.vehicle.ItemHolderItems[i]
  if usable(item) then slot,index=item,i;break end
 end
 if not slot then e.log('No vehicle ammunition for '..ammo);return false end
 local holderId=slot.HolderId
 local token={mount=m,entry=e,code=code};api.reloading=token
 -- Stock standalone reload exits before its activity timer; finish via the native magazine loader.
 LoopAsync(math.max(100,math.floor((duration>0 and duration or 2)*1000)),function()
  ExecuteInGameThread(function()
   local ok,err=pcall(function()
    if api.reloading~=token then return end
    api.reloading=nil
    local current,currentMount=api.fireContext()
    if current~=e or not same(currentMount,m) or index>e.vehicle.ItemHolderItems:GetArrayNum() then return end
    local items=e.vehicle.ItemHolderItems
    if items[index].HolderId~=holderId or not usable(items[index]) then return end
    local loaded,new=0,before
    local last=fillRack and items:GetArrayNum() or index
    for i=index,last do
     local reserve=items[i]
     while usable(reserve) and new<capacity do
      local old
      old,new=native(e,m,1,code)
      if new<=old then break end
      reserve.StackSize=reserve.StackSize-1
      m.CachedAmmoPickupCDO=reserve.PickupCDO
      loaded=loaded+1
      if not fillRack then break end
     end
     if new>=capacity then break end
    end
    if loaded>0 then
     e.vehicle:OnRep_ItemHolderItems()
     e.log('Vehicle weapon reloaded: '..new..' rounds')
    end
   end)
   if not ok then api.reloading=nil;e.log('Vehicle reload failed: '..tostring(err)) end
  end)
  return true
 end)
 return true
end
local function effects()
 if not api.effects then api.effects=dofile(directory..'vehicle-effects.lua') end
 return api.effects
end
local function impact(e,code,point,radial)
 if not api.impact then api.impact=assert(package.loadlib(directory..'foxhole-vehicle-v10.dll','weapon_impact')) end
 local table=api.ammoTable or StaticFindObject('/Game/Blueprints/Data/BPAmmoDynamicData.BPAmmoDynamicData')
 if not valid(table) then table=FindFirstOf('BPAmmoDynamicData') end
 if not valid(table) then
  ForEachUObject(function(o) if o:IsA('/Script/Engine.DataTable') and o:GetFullName():find('BPAmmoDynamicData.BPAmmoDynamicData',1,true) then table=o end end)
 end
 assert(valid(table),'Native ammo damage table unavailable')
 api.ammoTable=table
 local status=api.impact(e.world:GetAddress(),e.pc:GetAddress(),e.vehicle:GetAddress(),e.character:GetAddress(),
  table:GetAddress(),StaticFindObject('/Script/War.AmmoDynamicData'):GetAddress(),code:GetComparisonIndex(),
  StaticFindObject('/Script/Engine.Default__GameplayStatics'):GetAddress(),StaticFindObject('/Script/Engine.Default__KismetSystemLibrary'):GetAddress(),
  radial and 1 or 0,point.X,point.Y,point.Z)
 assert(status>=0,'Native weapon impact rejected: '..tostring(status))
end
local function fireShipArtillery(e,m,code,point,normal)
 local pickup=m.CachedAmmoPickupCDO
 if not valid(pickup) or not pickup:IsA('/Script/War.ExplosiveAmmoPickup') or not valid(pickup.ExplosionClass) then return false end
 if not api.shipMuzzle then api.shipMuzzle=assert(package.loadlib(directory..'foxhole-vehicle-v66.dll','weapon_muzzle_fx')) end
 local flash,sound=m.MuzzleFlashPS,pickup.ShotSoundCue
 local status=api.shipMuzzle(e.world:GetAddress(),e.pc:GetAddress(),e.vehicle:GetAddress(),e.character:GetAddress(),m:GetAddress(),
  valid(flash) and flash:GetAddress() or 0,valid(sound) and sound:GetAddress() or 0,0)
 assert(status==1,'Native ship muzzle rejected: '..tostring(status))
 local old,new=native(e,m,2,code)
 assert(new==old-1,'Ship shot did not consume native magazine ammo')
 local shot={world=e.world,pc=e.pc,vehicle=e.vehicle,character=e.character,log=e.log}
 local explosion=pickup.ExplosionClass
 LoopAsync(math.max(1,math.floor(m.DamageDelay*1000)),function()
  if not valid(shot.world) or valid(shot.world.NetDriver) or not valid(shot.pc) or not valid(shot.vehicle) or not valid(shot.character) then return true end
  local occupant=shot.character.CurrentVehicle
  if valid(occupant) and not same(occupant,shot.vehicle) then return true end
  local ok,err=pcall(function()
   impact(shot,code,point,true)
   effects().explosion(shot,explosion,point,normal)
  end)
  if not ok then shot.log('Ship shell impact: '..tostring(err)) end
  return true
 end)
 return true
end
function api.fire()
 local e,m=context();if not e or api.reloading then return false end
 local code=codeFor(m)
 local rocket=m:IsA('/Script/War.ProjectileGunnerMountComponent')
 local ammo=code:ToString()
 if rocket and ammo~='RpgAmmo' and not (ammo=='ATRPGIndirectAmmo' and e.thornfallHatch) then return false end
 local count,_,_,duration,_,range=native(e,m,0,code)
 local t=now(e);local id=m:GetAddress()
 if count<=0 or t<(api.nextShot[id] or 0) then return false end
 if not api.cursor then api.cursor=assert(package.loadlib(directory..'foxhole-vehicle-v10.dll','weapon_cursor')) end
 local hit,x,y,z,nx,ny,nz=api.cursor(e.pc:GetAddress(),e.vehicle:GetAddress(),e.world:GetAddress())
 local start=e.vehicle:K2_GetActorLocation()
 if hit~=1 then
  -- Match the placement cursor's terrain fallback when the visibility query misses.
  local ray=assert(package.loadlib(directory..'foxhole-placement-v10.dll','cursor_ray'))
  local ok,rx,ry,rz,dx,dy,dz=ray(e.pc:GetAddress())
  if ok~=1 or math.abs(dz)<0.0001 then return false end
  local ground=assert(package.loadlib(directory..'foxhole-world-v20.dll','ground_height'))
  local system=StaticFindObject('/Script/Engine.Default__KismetSystemLibrary')
  local height=start.Z
  for i=1,4 do
   local t=(height-rz)/dz;if t<0 or t>100000 then return false end
   x,y=rx+dx*t,ry+dy*t
   local found,h=ground(system:GetAddress(),e.world:GetAddress(),x,y)
   if found~=1 then return false end;height=h
  end
  z,nx,ny,nz=height,0,0,1
 end
 local dx,dy,dz=x-start.X,y-start.Y,z-start.Z
 local distance=math.sqrt(dx*dx+dy*dy+dz*dz)
 if range>0 and distance>range then
  local scale=range/distance;x=start.X+dx*scale;y=start.Y+dy*scale;z=start.Z+dz*scale
 end
 local point={X=x,Y=y,Z=z}
 if shipArtillery(e,m) then
  if not fireShipArtillery(e,m,code,point,{X=nx,Y=ny,Z=nz}) then return false end
  api.nextShot[id]=t+math.max(0.05,duration,m.FireDelay)
  api.shots=(api.shots or 0)+1
  return true
 end
 if rocket then
  if not api.rocketMuzzle then
   api.rocketMuzzle=assert(package.loadlib(directory..'foxhole-vehicle-v58.dll','vehicle_rocket_muzzle'))
  end
  local function muzzle(particle,sound)
   return api.rocketMuzzle(e.world:GetAddress(),e.pc:GetAddress(),e.vehicle:GetAddress(),
    e.character:GetAddress(),m:GetAddress(),valid(particle) and particle:GetAddress() or 0,
    valid(sound) and sound:GetAddress() or 0)
  end
  local status,mx,my,mz=muzzle()
  if status~=1 then return false end
  local projectiles=dofile(directory..'player-projectiles.lua')
  if not projectiles.launchVehicleRocket(e,m,{X=mx,Y=my,Z=mz},point,code,function()
   local old,new=native(e,m,2,code)
   return new==old-1
  end) then return false end
  api.nextShot[id]=t+math.max(0.05,duration>0 and duration or 0.25)
  api.shots=(api.shots or 0)+1
  muzzle(m.MuzzleFlashPS,m.ShotSoundCue)
  return true
 end
 if m:IsA('/Script/War.TankGunnerMountComponent') then
  local pickup=m.CachedAmmoPickupCDO
  if not valid(pickup) then
   for i=1,e.vehicle.ItemHolderItems:GetArrayNum() do
    local item=e.vehicle.ItemHolderItems[i]
    if item.CodeName:ToString()==code:ToString() then pickup=item.PickupCDO;break end
   end
  end
  assert(valid(pickup) and pickup:IsA('/Script/War.ExplosiveAmmoPickup') and valid(pickup.ExplosionClass),'Shell explosion class unavailable')
  impact(e,code,point,true)
  effects().explosion(e,pickup.ExplosionClass,point,{X=nx,Y=ny,Z=nz})
  effects().muzzle(e,m,pickup)
 else
  impact(e,code,point,false)
  local notify=m.SimulatedHitNotify
  notify.HitLocation=point;notify.HitNormal={X=nx,Y=ny,Z=nz}
  notify.HitFromDirection={X=dx/math.max(1,distance),Y=dy/math.max(1,distance),Z=dz/math.max(1,distance)}
  m:OnRep_SimulatedHitNotify()
  effects().muzzle(e,m)
  if valid(m.ExplosionClass) then effects().explosion(e,m.ExplosionClass,point,{X=nx,Y=ny,Z=nz}) end
  duration=m.FiringRate
 end
 local old,new=native(e,m,2,code)
 assert(new==old-1,'Shot did not consume native magazine ammo')
 api.nextShot[id]=t+math.max(0.05,duration>0 and duration or 0.25)
 api.shots=(api.shots or 0)+1
 if m:IsA('/Script/War.FlameMountComponent') then flame(e,m,point,hit==1 and (range<=0 or distance<=range),t,duration) end
 return true
end
local function startShipTraverse(e,m)
 if api.shipTraverseActive or not m.bCanRotate then return end
 if not api.shipTraverse then api.shipTraverse=assert(package.loadlib(directory..'foxhole-vehicle-v66.dll','vehicle_ship_traverse')) end
 if not api.shipRay then api.shipRay=assert(package.loadlib(directory..'foxhole-placement-v10.dll','cursor_ray')) end
 api.shipTraverseActive=true
 local dataStruct=StaticFindObject('/Script/War.MountDynamicData'):GetAddress()
 local last=now(e)
 LoopAsync(16,function()
  local current,mount=api.fireContext()
  if current~=e or not same(mount,m) or not hotkeys.down('CameraLook') then api.shipTraverseActive=nil;return true end
  local ok,err=pcall(function()
   local time=now(e);local delta=math.min(0.1,math.max(0,time-last));last=time
   local hit,x,y,z,dx,dy,dz=api.shipRay(e.pc:GetAddress())
   if hit~=1 or math.abs(dz)<0.0001 then return end
   local origin=e.character:K2_GetActorLocation()
   local t=(origin.Z-z)/dz
   if t<=0 then return end
   local tx,ty=x+dx*t-origin.X,y+dy*t-origin.Y
   if tx*tx+ty*ty<1 then return end
   local yaw=(math.deg(math.atan(ty,tx))-e.vehicle:K2_GetActorRotation().Yaw+180)%360-180
   assert(api.shipTraverse(e.world:GetAddress(),e.pc:GetAddress(),e.vehicle:GetAddress(),e.character:GetAddress(),m:GetAddress(),yaw,delta,dataStruct)==1,'Native ship traverse unavailable')
  end)
  if not ok then api.shipTraverseActive=nil;e.log('Ship turret aim: '..tostring(err));return true end
  return false
 end)
end
function api.prepareAim()
 local e,m=context();if not e then return false end
 local prepare=api.nativePrepareAim
 if shipArtillery(e,m) then
  if not api.shipPrepareAim then api.shipPrepareAim=assert(package.loadlib(directory..'foxhole-vehicle-v66.dll','vehicle_prepare_gunner_aim')) end
  prepare=api.shipPrepareAim
  startShipTraverse(e,m)
 elseif not prepare then
  prepare=assert(package.loadlib(directory..'foxhole-vehicle-v56.dll','vehicle_prepare_gunner_aim'))
  api.nativePrepareAim=prepare
 end
 local status=prepare(e.world:GetAddress(),e.pc:GetAddress(),e.vehicle:GetAddress(),
  e.character:GetAddress(),m:GetAddress())
 assert(status>=0,'Native gunner aim initialization rejected: '..tostring(status))
 return status==1
end
api.fireContext=context
function api.install()
 if not api.aimInstalled then
  hotkeys.bind('CameraLook',0x02,function()
   ExecuteInGameThread(function()
    local ok,err=pcall(api.prepareAim)
    local e=_G.FoxholeVehicleEntry
    if not ok and e and e.log then e.log('Vehicle aim: '..tostring(err)) end
   end)
  end)
  api.aimInstalled=true
 end
 if api.installed then return end
 local function run(fn)
  ExecuteInGameThread(function()
   local ok,err=pcall(fn)
   if not ok then api.fireHeld=false;api.cursor=nil;local e=_G.FoxholeVehicleEntry;if e and e.log then e.log('Vehicle weapon: '..tostring(err)) end end
  end)
 end
 hotkeys.bind('ReloadWeapon',0x52,function() run(api.reload) end)
 hotkeys.bind('Fire',0x01,function()
  if api.fireHeld then return end
  run(function()
   local aircraft=_G.FoxholeAircraftWeapons
   if aircraft and aircraft.dropPilotBomb and aircraft.dropPilotBomb() then
    local pilotEntry=_G.FoxholeVehicleEntry
    local bomber=pilotEntry and pilotEntry.vehicle
    api.fireHeld=true
    LoopAsync(300,function()
     if not hotkeys.down('Fire') or not pilotEntry or pilotEntry.vehicle~=bomber then
      api.fireHeld=false
      return true
     end
     local ok,dropped=pcall(aircraft.dropPilotBomb)
     if not ok or not dropped then
      api.fireHeld=false
      if not ok and pilotEntry.log then pilotEntry.log('Pilot bomb release: '..tostring(dropped)) end
      return true
     end
     return false
    end)
    return
   end
   local e,m=api.fireContext();if not e then return end
   api.fireHeld=true;api.fire()
   local automatic=m:IsA('/Script/War.HitScanMountComponent') and m.bIsAutomaticFire
   LoopAsync(50,function()
    run(function()
     local current,currentMount=api.fireContext()
     if not current or not same(currentMount,m) or not hotkeys.down('Fire') then api.fireHeld=false;return end
     if automatic then api.fire() end
    end)
    return not api.fireHeld
   end)
  end)
 end)
 api.installed=true
end
return api
