-- Local completion for client-only weapon prediction, using the native actors,
-- movement components, collision, explosion assets and ammo damage table.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local api=_G.FoxholePlayerProjectiles or {actors={}}
_G.FoxholePlayerProjectiles=api
local function valid(o) return o and o:IsValid() end
local function detail(err)
 if type(err)=='function' then local _,value=pcall(err);err=value end
 return tostring(err)..'\n'..debug.traceback()
end
local function localWorld(world,pc,pawn)
 return valid(world) and not valid(world.NetDriver) and valid(world.AuthorityGameMode)
  and world.AuthorityGameMode:IsA('/Script/War.SimGameMode') and valid(pc) and pc:IsLocalController()
  and pc:HasAuthority() and valid(pawn) and pawn:HasAuthority() and not valid(pawn.CurrentVehicle)
  and valid(pc.Pawn) and pc.Pawn:GetAddress()==pawn:GetAddress()
end
local function spawn(world,pc,pawn,cls,point,angles,baseClass,configure)
 assert(valid(cls),'Native projectile/explosive class unavailable')
 local defer=assert(package.loadlib(directory..'foxhole-placement-v10.dll','spawn_deferred'))
 local address=defer(world:GetAddress(),cls:GetAddress(),point.X,point.Y,point.Z,angles.Pitch,angles.Yaw,angles.Roll,pawn:GetAddress())
 assert(address~=0,'Native weapon actor spawn failed')
 local actor
 for _,o in ipairs(FindAllOf(baseClass) or {}) do if o:GetAddress()==address then actor=o;break end end
 assert(valid(actor),'Native weapon actor wrapper unavailable')
 local ok,err=pcall(function()
  actor.Instigator=pawn
  if configure then configure(actor) end
  local finish=assert(package.loadlib(directory..'foxhole-world-v20.dll','finish_connector'))
  assert(finish(address,point.X,point.Y,point.Z,angles.Pitch,angles.Yaw,angles.Roll)==1,'Weapon actor construction failed')
  actor:SetActorScale3D({X=1,Y=1,Z=1});actor:SetActorHiddenInGame(false)
 end)
 if not ok then actor:K2_DestroyActor();error(err) end
 return actor
end
local function explode(entry,point,normal)
 if entry.done then return end
 entry.done=true;api.actors[entry.address]=nil
 local actor=entry.actor
 if not valid(entry.world) or valid(entry.world.NetDriver) or not valid(entry.pc) or not valid(entry.pawn) then return end
 point=point or (valid(actor) and actor:K2_GetActorLocation()) or entry.point
 normal=normal or {X=0,Y=0,Z=1}
 local source=valid(entry.vehicle) and entry.vehicle or entry.pawn
 local e={world=entry.world,pc=entry.pc,vehicle=source,character=entry.pawn}
 -- The same offline damage/effects bridge used by the working vehicle weapons.
 local table=api.ammoTable or StaticFindObject('/Game/Blueprints/Data/BPAmmoDynamicData.BPAmmoDynamicData')
 if not valid(table) then
  for _,o in ipairs(FindAllOf('DataTable') or {}) do
   if o:GetFullName():find('BPAmmoDynamicData.BPAmmoDynamicData',1,true) then table=o;break end
  end
 end
 api.ammoTable=table
 if valid(table) then
  local damage=assert(package.loadlib(directory..'foxhole-vehicle-v10.dll','weapon_impact'))
  damage(entry.world:GetAddress(),entry.pc:GetAddress(),source:GetAddress(),entry.pawn:GetAddress(),
   table:GetAddress(),StaticFindObject('/Script/War.AmmoDynamicData'):GetAddress(),entry.code:GetComparisonIndex(),
   StaticFindObject('/Script/Engine.Default__GameplayStatics'):GetAddress(),StaticFindObject('/Script/Engine.Default__KismetSystemLibrary'):GetAddress(),
   1,point.X,point.Y,point.Z)
 end
 if valid(entry.explosion) then dofile(directory..'vehicle-effects.lua').explosion(e,entry.explosion,point,normal) end
 if valid(actor) then actor:K2_DestroyActor() end
end
local function arm(entry,milliseconds)
 api.actors[entry.address]=entry
 LoopAsync(milliseconds,function()
  local ok,err=xpcall(function() explode(entry) end,detail)
  if not ok then api.actors[entry.address]=nil;entry.log('Projectile detonation failed: '..tostring(err)) end
  return true
 end)
 if not api.hooked then
  api.hookPre,api.hookPost=RegisterHook('/Script/War.WarProjectile:OnProjectileStop',function(ctx,hit)
   local actor=ctx:get();if not valid(actor) then return end
   local entry=api.actors[actor:GetAddress()]
   if not entry then return end
   local result=hit:get();local p,n=result.ImpactPoint,result.ImpactNormal
   entry.point={X=p.X,Y=p.Y,Z=p.Z}
   if entry.rocket then
    local point,normal=entry.point,{X=n.X,Y=n.Y,Z=n.Z}
    -- Leave the physics callback before spawning effects or destroying its actor.
    ExecuteInGameThread(function()
     local ok,err=xpcall(function() explode(entry,point,normal) end,detail)
     if not ok then entry.log('Rocket impact failed: '..err) end
    end)
   end
  end)
  api.hooked=true
 end
end
function api.launchVehicleRocket(e,mount,origin,point,code,commit)
 local class=mount.ProjectileClass
 if not valid(class) or not class:GetCDO():IsA('/Script/War.WarProjectile') then return false end
 local defaults=class:GetCDO()
 local speed=mount.SuggestedVelocitySpeed>0 and mount.SuggestedVelocitySpeed or mount.MaxSpeed
 local fuse=defaults.AutoDetonateTime
 if not (speed>0 and fuse>0) then return false end
 local dx,dy,dz=point.X-origin.X,point.Y-origin.Y,point.Z-origin.Z
 local horizontal=math.sqrt(dx*dx+dy*dy)
 local distance=math.sqrt(horizontal*horizontal+dz*dz)
 if distance<10 then return false end
 local scale=speed/distance
 local velocity={X=dx*scale,Y=dy*scale,Z=dz*scale}
 if code:ToString()=='ATRPGIndirectAmmo' then
  local statics=StaticFindObject('/Script/Engine.Default__GameplayStatics')
  local gravity=e.world:K2_GetWorldSettings().WorldGravityZ*defaults.MovementComp.ProjectileGravityScale
  local function solve(launchSpeed)
   return statics:BlueprintSuggestProjectileVelocity(e.world,velocity,origin,point,launchSpeed,gravity,0,0,false,false)
  end
  if not solve(speed) and (mount.MaxSpeed<=speed or not solve(mount.MaxSpeed)) then return false end
 end
 local angles={Pitch=math.deg(math.atan(velocity.Z,math.sqrt(velocity.X^2+velocity.Y^2))),Yaw=math.deg(math.atan(dy,dx)),Roll=0}
 local actor=spawn(e.world,e.pc,e.character,class,origin,angles,'WarProjectile',function(a)
  -- Let the shared impact handler own detonation in the copied client.
  a.AutoDetonateTime=fuse+60
  a.ProjectileLife=fuse+60
  a.CollisionComp:IgnoreActorWhenMoving(e.vehicle,true)
  a.CollisionComp:IgnoreActorWhenMoving(e.character,true)
 end)
 local ok,result=pcall(function()
  local movement=actor.MovementComp
  if not valid(movement) then return false end
  movement.Velocity=velocity
  movement:Activate(true)
  return commit()
 end)
 if not ok or not result then
  actor:K2_DestroyActor()
  if not ok then error(result) end
  return false
 end
 arm({world=e.world,pc=e.pc,pawn=e.character,vehicle=e.vehicle,actor=actor,address=actor:GetAddress(),
  code=code,explosion=actor.ExplosionTemplate,rocket=true,point=point,log=e.log},math.ceil(fuse*1000))
 return true
end
function api.dropVehicleBomb(e,mount)
 local class=mount.ProjectileClass
 if not valid(class) or not class:GetCDO():IsA('/Script/War.WarProjectile') then return false end
 local origin=e.vehicle:K2_GetActorLocation()
 local velocity=e.vehicle:GetVelocity()
 local point={X=origin.X,Y=origin.Y,Z=origin.Z-150}
 local angles={Pitch=-90,Yaw=e.vehicle:K2_GetActorRotation().Yaw,Roll=0}
 local actor=spawn(e.world,e.pc,e.character,class,point,angles,'WarProjectile',function(bomb)
  bomb.AutoDetonateTime=60
  bomb.ProjectileLife=60
  bomb.CollisionComp:IgnoreActorWhenMoving(e.vehicle,true)
  bomb.CollisionComp:IgnoreActorWhenMoving(e.character,true)
 end)
 local movement=actor.MovementComp
 if not valid(movement) then actor:K2_DestroyActor();return false end
 movement.Velocity={X=velocity.X,Y=velocity.Y,Z=velocity.Z}
 movement:Activate(true)
 arm({world=e.world,pc=e.pc,pawn=e.character,vehicle=e.vehicle,actor=actor,address=actor:GetAddress(),
  code=mount.AmmoName,explosion=actor.ExplosionTemplate,rocket=true,point=point,log=e.log},45000)
 return true
end
function api.launch(world,pc,pawn,component,number,log)
 if not localWorld(world,pc,pawn) then return false end
 local cursor=assert(package.loadlib(directory..'foxhole-vehicle-v10.dll','weapon_cursor'))
 local origin=pawn:K2_GetActorLocation()
 local hit,x,y,z=cursor(pc:GetAddress(),pawn:GetAddress(),world:GetAddress())
 if number==6 then
  local forward=pawn:GetActorForwardVector();x,y,z=origin.X+forward.X*200,origin.Y+forward.Y*200,origin.Z;hit=1
 elseif hit~=1 then
  local ray=assert(package.loadlib(directory..'foxhole-placement-v10.dll','cursor_ray'))
  local ok,rx,ry,rz,dx,dy,dz=ray(pc:GetAddress())
  if ok~=1 or math.abs(dz)<0.0001 then return false end
  local ground=assert(package.loadlib(directory..'foxhole-world-v20.dll','ground_height'))
  local system=StaticFindObject('/Script/Engine.Default__KismetSystemLibrary');local height=origin.Z-90
  for i=1,4 do
   local t=(height-rz)/dz;if t<0 or t>100000 then return false end
   x,y=rx+dx*t,ry+dy*t
   local found,h=ground(system:GetAddress(),world:GetAddress(),x,y)
   if found~=1 then return false end;height=h
  end
  z=height
 end
 local dx,dy=x-origin.X,y-origin.Y
 local distance=math.sqrt(dx*dx+dy*dy);if distance<20 then return false end
 local ux,uy=dx/distance,dy/distance
 local angles={Pitch=0,Yaw=math.deg(math.atan(uy,ux)),Roll=0}
 if number==6 then
  -- Deploy at the native item's ground offset, after its deployment action.
  local offset=component.GroundItemOffset
  local point={X=origin.X+ux*offset.X-uy*offset.Y,Y=origin.Y+uy*offset.X+ux*offset.Y,Z=origin.Z-90+offset.Z}
  local ground=assert(package.loadlib(directory..'foxhole-world-v20.dll','ground_height'))
  local found,height=ground(StaticFindObject('/Script/Engine.Default__KismetSystemLibrary'):GetAddress(),world:GetAddress(),point.X,point.Y)
  if found~=1 then return false end;point.Z=height+5
  local actor=spawn(world,pc,pawn,component.ExplosiveClass,point,angles,'Explosive',function(a) a.TeamId=pawn.TeamId end)
  arm({world=world,pc=pc,pawn=pawn,actor=actor,address=actor:GetAddress(),code=actor.ExplosiveCodeName,explosion=actor.ExplosionTemplate,point=point,log=log},
   5000)
  api.lastActor=actor;return true
 end
 local rocket=number==3
 local cls=rocket and component.ProjectileClasses[1] or component.GrenadeClass
 local point={X=origin.X+ux*100,Y=origin.Y+uy*100,Z=origin.Z+25}
 local maxRange=rocket and 3200 or (number==8 and 650 or 2200)
 distance=math.min(distance,maxRange)
 local flight=rocket and math.max(.15,distance/2000) or math.max(.55,distance/1000)
 local gravity=rocket and .4 or 1
 local vx,vy=ux*distance/flight,uy*distance/flight
 local vz=((rocket and z or origin.Z-90)-point.Z)/flight+490*gravity*flight
 angles.Pitch=math.deg(math.atan(vz,math.sqrt(vx*vx+vy*vy)))
 local actor=spawn(world,pc,pawn,cls,point,angles,'WarProjectile',function(a)
  a.AutoDetonateTime=100000;a.ProjectileLife=30
  if a:IsA('/Script/War.TimedProjectile') then a.FuseTimer=100000 end
 end)
 local movement=actor.MovementComp
 assert(valid(movement),'Native projectile movement unavailable')
 movement.ProjectileGravityScale=gravity;movement.Velocity={X=vx,Y=vy,Z=vz}
 movement:Activate(true)
 actor.CollisionComp:IgnoreActorWhenMoving(pawn,true)
 local entry={world=world,pc=pc,pawn=pawn,actor=actor,address=actor:GetAddress(),code=actor.ExplosiveCodeName,
  explosion=actor.ExplosionTemplate,rocket=rocket,point={X=point.X+ux*distance,Y=point.Y+uy*distance,Z=z},log=log}
 arm(entry,rocket and 5000 or 5000)
 if rocket then
  local commit=assert(package.loadlib(directory..'foxhole-vehicle-v41.dll','explorer_commit_hand_projectile'))
  if commit(world:GetAddress(),pc:GetAddress(),component:GetAddress())~=1 then
   entry.done=true;api.actors[entry.address]=nil;actor:K2_DestroyActor();return false
  end
  dofile(directory..'player-weapon-effects.lua')(world,pc,pawn,component)
 end
 api.lastActor=actor;return true
end
return api
