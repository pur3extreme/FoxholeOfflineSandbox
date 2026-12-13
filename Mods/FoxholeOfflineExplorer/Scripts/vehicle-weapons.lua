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
 if not api.nativeMagazineV58 then api.nativeMagazineV58=assert(package.loadlib(directory..'foxhole-vehicle-v58-r4.dll','vehicle_weapon')) end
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
 if not api.flameFx then api.flameFx=assert(package.loadlib(directory..'foxhole-vehicle-v67-r4.dll','vehicle_flame_fx')) end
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
-- Defined with the anti-aircraft helpers below; reload and fire use it.
local antiAir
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
 -- AA rocket mounts reload at once and fill the whole magazine from every stack.
 local instant=antiAir(m)~=nil
 local fillRack=instant or (ammo=='ATRPGIndirectAmmo' and e.thornfallHatch and m:IsA('/Script/War.ProjectileGunnerMountComponent'))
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
 LoopAsync(instant and 1 or math.max(100,math.floor((duration>0 and duration or 2)*1000)),function()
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
 if not api.impact then api.impact=assert(package.loadlib(directory..'foxhole-vehicle-v10-r4.dll','weapon_impact')) end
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
 if not api.shipMuzzle then api.shipMuzzle=assert(package.loadlib(directory..'foxhole-vehicle-v66-r4.dll','weapon_muzzle_fx')) end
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
local function fail(reason) api.fireFail=reason;return false end
function api.fire()
 local e,m=context();if not e or api.reloading then return fail(1) end
 local code=codeFor(m)
 local rocket=m:IsA('/Script/War.ProjectileGunnerMountComponent')
 local ammo=code:ToString()
 -- Anti-aircraft rocket mounts fire only in AA mode, at the set elevation above the cursor.
 local aaState,aaElevation=antiAir(m)
 if aaState and aaState~=2 then return fail(2) end
 -- Held fire on the automatic AA rocket mount repeats at the weapon's own fire
 -- interval (nextShot below; 0.4 s for the AA tank) until the button is released.
 if aaState and m.bIsAutomaticFire and api.fireHeld and not api.aaRepeat then
  api.aaRepeat=true
  LoopAsync(50,function()
   ExecuteInGameThread(function()
    local current,currentMount=context()
    if not api.fireHeld or not current or currentMount:GetAddress()~=m:GetAddress() then api.aaRepeat=false;return end
    local ok,err=pcall(api.fire)
    if not ok then api.aaRepeat=false;e.log('Vehicle weapon: '..tostring(err)) end
   end)
   return not api.aaRepeat
  end)
 end
 if rocket and not aaState and ammo~='RpgAmmo' and not (ammo=='ATRPGIndirectAmmo' and e.thornfallHatch) then return fail(3) end
 local count,_,_,duration,_,range=native(e,m,0,code)
 local t=now(e);local id=m:GetAddress()
 if count<=0 or t<(api.nextShot[id] or 0) then return fail(4) end
 if not api.cursor then api.cursor=assert(package.loadlib(directory..'foxhole-vehicle-v10-r4.dll','weapon_cursor')) end
 local hit,x,y,z,nx,ny,nz=api.cursor(e.pc:GetAddress(),e.vehicle:GetAddress(),e.world:GetAddress())
 local start=e.vehicle:K2_GetActorLocation()
 if hit~=1 then
  -- Match the placement cursor's terrain fallback when the visibility query misses.
  local ray=assert(package.loadlib(directory..'foxhole-placement-v10-r4.dll','cursor_ray'))
  local ok,rx,ry,rz,dx,dy,dz=ray(e.pc:GetAddress())
  if ok~=1 or math.abs(dz)<0.0001 then return fail(5) end
  local ground=assert(package.loadlib(directory..'foxhole-world-v20-r4.dll','ground_height'))
  local system=StaticFindObject('/Script/Engine.Default__KismetSystemLibrary')
  local height=start.Z
  for i=1,4 do
   local t=(height-rz)/dz;if t<0 or t>100000 then return fail(6) end
   x,y=rx+dx*t,ry+dy*t
   local found,h=ground(system:GetAddress(),e.world:GetAddress(),x,y)
   if found~=1 then return fail(7) end;height=h
  end
  z,nx,ny,nz=height,0,0,1
 end
 if aaState then
  -- The AA aim point is where the cursor ray crosses the burst altitude above the
  -- tank, so the burst sits under the cursor on screen rather than above its ground point.
  if not api.cursorRay then api.cursorRay=assert(package.loadlib(directory..'foxhole-placement-v10-r4.dll','cursor_ray')) end
  local plane=start.Z+aaElevation
  local okRay,rx,ry,rz,ddx,ddy,ddz=api.cursorRay(e.pc:GetAddress())
  local t=okRay==1 and ddz<-0.0001 and (plane-rz)/ddz
  if t and t>0 then x,y,z=rx+ddx*t,ry+ddy*t,plane else z=z+aaElevation end
 end
 local dx,dy,dz=x-start.X,y-start.Y,z-start.Z
 local distance=math.sqrt(dx*dx+dy*dy+dz*dz)
 -- AA range is measured along the ground, like the game's range circle.
 local reach=aaState and math.sqrt(dx*dx+dy*dy) or distance
 if range>0 and reach>range then
  local scale=range/reach;x=start.X+dx*scale;y=start.Y+dy*scale
  if not aaState then z=start.Z+dz*scale end
 end
 local point={X=x,Y=y,Z=z}
 if shipArtillery(e,m) then
  if not fireShipArtillery(e,m,code,point,{X=nx,Y=ny,Z=nz}) then return fail(8) end
  api.nextShot[id]=t+math.max(0.05,duration,m.FireDelay)
  api.shots=(api.shots or 0)+1
  return true
 end
 if rocket then
  if not api.rocketMuzzle then
   api.rocketMuzzle=assert(package.loadlib(directory..'foxhole-vehicle-v58-r4.dll','vehicle_rocket_muzzle'))
  end
  local function muzzle(particle,sound)
   return api.rocketMuzzle(e.world:GetAddress(),e.pc:GetAddress(),e.vehicle:GetAddress(),
    e.character:GetAddress(),m:GetAddress(),valid(particle) and particle:GetAddress() or 0,
    valid(sound) and sound:GetAddress() or 0)
  end
  local status,mx,my,mz=muzzle()
  if status~=1 then return fail(9) end
  local projectiles=dofile(directory..'player-projectiles.lua')
  if not projectiles.launchVehicleRocket(e,m,{X=mx,Y=my,Z=mz},point,code,function()
   local old,new=native(e,m,2,code)
   return new==old-1
  end,aaState~=nil) then return fail(10) end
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
 if not api.shipTraverse then api.shipTraverse=assert(package.loadlib(directory..'foxhole-vehicle-v66-r4.dll','vehicle_ship_traverse')) end
 if not api.shipRay then api.shipRay=assert(package.loadlib(directory..'foxhole-placement-v10-r4.dll','cursor_ray')) end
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
 -- Only for a held aim: an initialized aim state shows the aim line.
 if not hotkeys.down('CameraLook') then return false end
 local e,m=context();if not e then return false end
 local prepare=api.nativePrepareAim
 if shipArtillery(e,m) then
  if not api.shipPrepareAim then api.shipPrepareAim=assert(package.loadlib(directory..'foxhole-vehicle-v66-r4.dll','vehicle_prepare_gunner_aim')) end
  prepare=api.shipPrepareAim
  startShipTraverse(e,m)
 elseif not prepare then
  prepare=assert(package.loadlib(directory..'foxhole-vehicle-v56-r4.dll','vehicle_prepare_gunner_aim'))
  api.nativePrepareAim=prepare
 end
 local status=prepare(e.world:GetAddress(),e.pc:GetAddress(),e.vehicle:GetAddress(),
  e.character:GetAddress(),m:GetAddress())
 assert(status>=0,'Native gunner aim initialization rejected: '..tostring(status))
 return status==1
end
api.fireContext=context
-- Anti-aircraft mode (F) for rocket gunner seats such as BPBattleTankAAW's.
-- The game's toggle never reaches the mount offline, so the native helper starts
-- the 3 s mode-change activity, runs the transition, and finishes it here.
local AA_TRANSITION_MS=3000
local function aaNative()
 if not api.aaNative or not api.aaNative.elevation then
  local dll=directory..'foxhole-tank-aa-mode-v4-r4.dll'
  api.aaNative={begin=assert(package.loadlib(dll,'tank_aa_begin')),finish=assert(package.loadlib(dll,'tank_aa_finish')),
   elevation=assert(package.loadlib(dll,'tank_aa_elevation'))}
 end
 return api.aaNative
end
-- state (0 normal, 1 changing, 2 anti-aircraft) and aim elevation (cm above the cursor's
-- ground point) for an anti-aircraft-capable rocket mount; nil for any other mount.
antiAir=function(m,delta)
 if not m:IsA('/Script/War.ProjectileGunnerMountComponent') or not m.bRequiresAAModeToFire then return end
 local status,state,elevation=aaNative().elevation(m:GetAddress(),delta or 0)
 if status~=1 then return end
 return state,elevation
end
-- Camera hook for native-camera.lua. In anti-aircraft mode the game's own wheel
-- input sets the aim elevation, so the explorer zoom must leave the wheel alone, and
-- the camera pulls out with the elevation like the game's AA view (game arm:
-- elevation + 2*elevation*cursor offset + 2000; this uses half offset).
-- Returns the camera distance, or nil outside AA mode.
-- delta (cm) moves the AA aim elevation first: the explorer's scroll hook owns the
-- vehicle wheel, so the game's own altitude input never runs.
function api.antiAirView(delta)
 local e,m=context();if not e then return end
 local state,elevation=antiAir(m)
 if state==2 and delta and delta~=0 then state,elevation=antiAir(m,delta) end
 if state~=2 then return end
 return elevation*2+2000
end
function api.toggleAntiAir()
 local e,m=context()
 if not e or not m:IsA('/Script/War.ProjectileGunnerMountComponent') or api.aaPending then return end
 aaNative()
 local status,previous=api.aaNative.begin(m:GetAddress())
 if status==-5 then return end
 assert(status==1,'Anti-aircraft mode change rejected: '..tostring(status))
 local target=previous==2 and 0 or 2
 local vehicle=e.vehicle
 api.aaPending=true
 LoopAsync(AA_TRANSITION_MS,function()
  ExecuteInGameThread(function()
   api.aaPending=nil
   if not valid(m) then return end
   local ok,err=pcall(function()
    local done=api.aaNative.finish(m:GetAddress(),target)
    assert(done==1,'Anti-aircraft mode finish rejected: '..tostring(done))
    if valid(vehicle) then vehicle.bIsInAntiAircraftMode=target==2 end
   end)
   if not ok and e.log then e.log('Anti-aircraft mode: '..tostring(err)) end
  end)
  return true
 end)
end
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
 -- The binding above runs after the game has handled the click, so a single
 -- right-click often did not aim. foxhole-gunner-aim-input prepares the aim at
 -- WM_RBUTTONDOWN itself; Lua only tells it which gunner mount is current.
 api.armTick=function()
  if not api.armAim then
   api.armAim=assert(package.loadlib(directory..'foxhole-gunner-aim-input-v1-r4.dll','gunner_aim_arm'))
  end
  local e,m=context()
  local mount,character=0,0
  if e and not shipArtillery(e,m) then mount,character=m:GetAddress(),e.character:GetAddress() end
  if mount==api.armedMount then return end
  local status=api.armAim(mount,character)
  assert(status==1,'Gunner aim input unavailable: '..tostring(status))
  api.armedMount=mount
 end
 if not api.armLoop then
  api.armLoop=true
  LoopAsync(50,function()
   local ok,err=pcall(api.armTick)
   if not ok and not api.armError then
    api.armError=true
    local e=_G.FoxholeVehicleEntry
    if e and e.log then e.log('Vehicle aim (click): '..tostring(err)) end
   end
   return false
  end)
 end
 if api.installed then return end
 local function run(fn)
  ExecuteInGameThread(function()
   local ok,err=pcall(fn)
   if not ok then api.fireHeld=false;api.cursor=nil;local e=_G.FoxholeVehicleEntry;if e and e.log then e.log('Vehicle weapon: '..tostring(err)) end end
  end)
 end
 hotkeys.bind('ReloadWeapon',0x52,function() run(api.reload) end)
 hotkeys.bind('TankAntiAir',0x46,function() run(api.toggleAntiAir) end)
 hotkeys.bind('Fire',0x01,function()
  if api.fireHeld then return end
  run(function()
   local aircraft=_G.FoxholeAircraftWeapons
   if aircraft and aircraft.dropPilotBomb and aircraft.dropPilotBomb(true) then
    local pilotEntry=_G.FoxholeVehicleEntry
    local bomber=pilotEntry and pilotEntry.vehicle
    api.fireHeld=true
    -- Rocket planes poll quickly so the plane's own cooldown (DriverBombCooldownOverride,
    -- checked in firePilotRocket) sets the fire rate; bombers keep the 300 ms release rhythm.
    local rockets=bomber and bomber:IsValid() and bomber.DriverType==2
    LoopAsync(rockets and 25 or 300,function()
     if not api.fireHeld then return true end
     if not hotkeys.down('Fire') or not pilotEntry or pilotEntry.vehicle~=bomber then
      api.fireHeld=false
      return true
     end
     ExecuteInGameThread(function()
      if not api.fireHeld then return end
      local ok,dropped=pcall(aircraft.dropPilotBomb)
      if not ok or not dropped then
       api.fireHeld=false
       if not ok and pilotEntry.log then pilotEntry.log('Pilot bomb release: '..tostring(dropped)) end
      end
     end)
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
