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
 local defer=assert(package.loadlib(directory..'foxhole-placement-v10-r5.dll','spawn_deferred'))
 local address=defer(world:GetAddress(),cls:GetAddress(),point.X,point.Y,point.Z,angles.Pitch,angles.Yaw,angles.Roll,pawn:GetAddress())
 assert(address~=0,'Native weapon actor spawn failed')
 local actor
 for _,o in ipairs(FindAllOf(baseClass) or {}) do if o:GetAddress()==address then actor=o;break end end
 assert(valid(actor),'Native weapon actor wrapper unavailable')
 local ok,err=pcall(function()
  actor.Instigator=pawn
  if configure then configure(actor) end
  local finish=assert(package.loadlib(directory..'foxhole-world-v20-r5.dll','finish_connector'))
  assert(finish(address,point.X,point.Y,point.Z,angles.Pitch,angles.Yaw,angles.Roll)==1,'Weapon actor construction failed')
  actor:SetActorScale3D({X=1,Y=1,Z=1});actor:SetActorHiddenInGame(false)
  if baseClass=='WarProjectile' then
   -- In Steam build 27386789 projectile classes default to NoCollision and the
   -- local spawn path no longer turns it on, so shots flew through the ground.
   -- Enable queries on the swept component so impacts stop the shot.
   local movement=actor.MovementComp
   local components={actor.CollisionComp}
   if valid(movement) then components[#components+1]=movement.UpdatedComponent end
   for _,component in pairs(components) do
    if valid(component) and component:GetCollisionEnabled()==0 then component:SetCollisionEnabled(1) end
   end
  end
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
 if entry.origin then
  local ox,oy,oz=point.X-entry.origin.X,point.Y-entry.origin.Y,point.Z-entry.origin.Z
  entry.log(string.format('AA burst at %.0f m (aimed %.0f m), height %.0f m',math.sqrt(ox*ox+oy*oy+oz*oz)/100,entry.aimed/100,oz/100))
 end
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
  local damage=assert(package.loadlib(directory..'foxhole-vehicle-v10-r5.dll','weapon_impact'))
  -- The game already applied the direct hit (with its armour roll) to whatever
  -- the projectile struck; the blast must not damage that target a second time.
  local struck=entry.struck
  local shielded=valid(struck)and struck.bCanBeDamaged==true
  if shielded then struck.bCanBeDamaged=false end
  local ok,err=pcall(damage,entry.world:GetAddress(),entry.pc:GetAddress(),source:GetAddress(),entry.pawn:GetAddress(),
   table:GetAddress(),StaticFindObject('/Script/War.AmmoDynamicData'):GetAddress(),entry.code:GetComparisonIndex(),
   StaticFindObject('/Script/Engine.Default__GameplayStatics'):GetAddress(),StaticFindObject('/Script/Engine.Default__KismetSystemLibrary'):GetAddress(),
   1,point.X,point.Y,point.Z)
  if shielded and valid(struck)then struck.bCanBeDamaged=true end
  if not ok then error(err)end
 end
 -- The projectile goes away even when its explosion visuals fail.
 local okFx,errFx=true,nil
 if valid(entry.explosion) then okFx,errFx=pcall(dofile(directory..'vehicle-effects.lua').explosion,e,entry.explosion,point,normal) end
 if valid(actor) then actor:K2_DestroyActor() end
 if not okFx then error(errFx) end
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
   local okStruck,struck=pcall(function()return result.Actor:Get()end)
   if okStruck and valid(struck)and type(struck.Health)=='number'then entry.struck=struck end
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
-- Spool rockets (the AA tank's) corkscrew along their flight line using the
-- projectile's HelixMovement (CoilRadius cm, TurnsPerSecond, RampUpTime s). The
-- game's own spool tick needs the server launch path, so the explorer places the
-- rocket on the helix each frame; the movement component still sweeps for hits.
local function helix(e,actor,origin,velocity)
 local okH,h=pcall(function() return actor.HelixMovement end)
 if not okH or not h or not h.bIsEnabled or not (h.CoilRadius>0) then return end
 local radius,turns,ramp=h.CoilRadius,h.TurnsPerSecond,math.max(0.01,h.RampUpTime)
 local speed=math.sqrt(velocity.X^2+velocity.Y^2+velocity.Z^2)
 local fx,fy,fz=velocity.X/speed,velocity.Y/speed,velocity.Z/speed
 -- u: horizontal side vector; w = forward x u
 local ux,uy=-fy,fx;local ul=math.sqrt(ux*ux+uy*uy);if ul<0.001 then ux,uy,ul=1,0,1 end
 ux,uy=ux/ul,uy/ul
 local wx,wy,wz=fy*0-fz*uy,fz*ux-fx*0,fx*uy-fy*ux
 local phase=math.random()*math.pi*2
 local statics=StaticFindObject('/Script/Engine.Default__GameplayStatics')
 local start=statics:GetTimeSeconds(e.world)
 local address=actor:GetAddress()
 LoopAsync(16,function()
  local finished=false
  ExecuteInGameThread(function()
   if not valid(actor) or actor:GetAddress()~=address or not api.actors[address] then finished=true;return end
   local t=statics:GetTimeSeconds(e.world)-start
   local r=radius*math.min(1,t/ramp)
   local a=phase+t*turns*math.pi*2
   local c,s=math.cos(a)*r,math.sin(a)*r
   actor:K2_SetActorLocation({X=origin.X+velocity.X*t+ux*c+wx*s,Y=origin.Y+velocity.Y*t+uy*c+wy*s,
    Z=origin.Z+velocity.Z*t+wz*s},false,{},true)
  end)
  return finished
 end)
end
-- airburst: detonate where the shot reaches point (anti-aircraft rockets) instead of at the fuse.
function api.launchVehicleRocket(e,mount,origin,point,code,commit,airburst)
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
 local nominal=speed
 -- Airburst (AA) rockets use the mount's own speed variation, so a salvo spreads
 -- along the line of fire around the aimed burst point.
 if airburst and mount.SpeedVariation>0 then speed=speed*(1+(math.random()*2-1)*mount.SpeedVariation) end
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
 if airburst then helix(e,actor,origin,velocity) end
 arm({world=e.world,pc=e.pc,pawn=e.character,vehicle=e.vehicle,actor=actor,address=actor:GetAddress(),
  code=code,explosion=actor.ExplosionTemplate,rocket=true,point=point,log=e.log,
  origin=airburst and origin or nil,aimed=distance},
  math.ceil((airburst and math.min(fuse,distance/nominal) or fuse)*1000))
 return true
end
-- Pilot rocket planes: the native fire tick only reads the rack count offline, so
-- spawn the plane's own rocket projectile with the given launch velocity.
function api.launchPilotRocket(e,class,origin,velocity,code)
 if not valid(class) or not class:GetCDO():IsA('/Script/War.WarProjectile') then return false end
 local fuse=class:GetCDO().AutoDetonateTime
 if not (fuse>0) then fuse=4 end
 local horizontal=math.sqrt(velocity.X^2+velocity.Y^2)
 local angles={Pitch=math.deg(math.atan(velocity.Z,horizontal)),Yaw=math.deg(math.atan(velocity.Y,velocity.X)),Roll=0}
 local actor=spawn(e.world,e.pc,e.character,class,origin,angles,'WarProjectile',function(a)
  a.AutoDetonateTime=fuse+60
  a.ProjectileLife=fuse+60
  a.CollisionComp:IgnoreActorWhenMoving(e.vehicle,true)
  a.CollisionComp:IgnoreActorWhenMoving(e.character,true)
 end)
 local movement=actor.MovementComp
 if not valid(movement) then actor:K2_DestroyActor();return false end
 movement.Velocity=velocity
 movement:Activate(true)
 arm({world=e.world,pc=e.pc,pawn=e.character,vehicle=e.vehicle,actor=actor,address=actor:GetAddress(),
  code=code,explosion=actor.ExplosionTemplate,rocket=true,point=origin,log=e.log},math.ceil(fuse*1000))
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
 local cursor=assert(package.loadlib(directory..'foxhole-vehicle-v10-r5.dll','weapon_cursor'))
 local origin=pawn:K2_GetActorLocation()
 local hit,x,y,z=cursor(pc:GetAddress(),pawn:GetAddress(),world:GetAddress())
 if number==6 then
  local forward=pawn:GetActorForwardVector();x,y,z=origin.X+forward.X*200,origin.Y+forward.Y*200,origin.Z;hit=1
 elseif hit~=1 then
  local ray=assert(package.loadlib(directory..'foxhole-placement-v10-r5.dll','cursor_ray'))
  local ok,rx,ry,rz,dx,dy,dz=ray(pc:GetAddress())
  if ok~=1 or math.abs(dz)<0.0001 then return false end
  local ground=assert(package.loadlib(directory..'foxhole-world-v20-r5.dll','ground_height'))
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
  local ground=assert(package.loadlib(directory..'foxhole-world-v20-r5.dll','ground_height'))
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
  local commit=assert(package.loadlib(directory..'foxhole-vehicle-v41-r5.dll','explorer_commit_hand_projectile'))
  if commit(world:GetAddress(),pc:GetAddress(),component:GetAddress())~=1 then
   entry.done=true;api.actors[entry.address]=nil;actor:K2_DestroyActor();return false
  end
  dofile(directory..'player-weapon-effects.lua')(world,pc,pawn,component)
 end
 api.lastActor=actor;return true
end
return api
