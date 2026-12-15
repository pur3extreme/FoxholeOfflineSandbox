-- Put the local character or its vehicle back on the ground after an abnormal
-- physics launch. Normal airtime is left alone: a correction needs the actor to
-- be rising (never while already heading down) and either well above where it
-- last stood, or rising far faster than a jump or bump. Aircraft and rail
-- vehicles are never corrected.
--   groundsnap          toggle on/off (on by default)
--   groundsnap status   show state, thresholds and correction count
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local api=_G.FoxholeGroundSnap or {enabled=true,corrections=0}
_G.FoxholeGroundSnap=api
api.revision=3
local function valid(o) return o and o:IsValid() end

-- Thresholds in Unreal centimetres and cm/s.
api.config=api.config or {}
local defaults={
 interval=50,           -- sampling period (ms)
 risingSpeed=150,       -- below this upward speed nothing is corrected
 footRise=350,          -- on foot: height above last standing point
 vehicleRise=400,       -- vehicle: height above last resting height
 footLaunchSpeed=1400,  -- on foot: upward speed that is a launch on its own
 vehicleLaunchSpeed=1600,
 launchMinRise=80,      -- a fast launch still needs this much height gained
 teleportDistance=3000, -- per-sample jump treated as a teleport, not a launch
 cooldown=600,          -- ms after a correction before another one
}
for k,v in pairs(defaults) do if api.config[k]==nil then api.config[k]=v end end

local ground
local function groundAt(world,x,y)
 if not ground then ground=assert(package.loadlib(directory..'foxhole-world-v20-r5.dll','ground_height')) end
 local system=StaticFindObject('/Script/Engine.Default__KismetSystemLibrary')
 local hit,height=ground(system:GetAddress(),world:GetAddress(),x,y)
 if hit==1 then return height end
end

local function standalone(world,pc)
 return valid(world) and not valid(world.NetDriver) and valid(world.AuthorityGameMode)
  and world.AuthorityGameMode:IsA('/Script/War.SimGameMode') and valid(pc)
  and pc:IsLocalController() and pc:HasAuthority()
end

-- What should be watched: the possessed vehicle, the character's vehicle, or the character.
local function subject(pc)
 local pawn=pc.Pawn
 if not valid(pawn) then return end
 local vehicle
 if pawn:IsA('/Script/War.SimVehicle') then vehicle=pawn
 elseif pawn:IsA('/Script/War.SimCharacter') then
  local current=pawn.CurrentVehicle
  if valid(current) then vehicle=current
  else return pawn,'foot' end
 else return end
 if vehicle:IsA('/Script/War.AirVehicle') or vehicle:IsA('/Script/War.RailVehicle') then return end
 return vehicle,'vehicle'
end

local function falling(actor)
 local movement=actor.CharacterMovement
 if not valid(movement) then movement=actor:GetMovementComponent() end
 return valid(movement) and movement.MovementMode==3 -- MOVE_Falling
end

local function reset(state,actor,kind,position)
 state.address=actor:GetAddress();state.kind=kind;state.actor=actor
 state.refZ=position.Z;state.refX=position.X;state.refY=position.Y
 state.rotation=actor:K2_GetActorRotation()
 state.lastX,state.lastY,state.lastZ=position.X,position.Y,position.Z
end

local function correct(world,state,actor,position,velocity)
 local cfg=api.config
 local floor=groundAt(world,position.X,position.Y)
 local target
 if state.kind=='foot' then
  local half=actor.CapsuleComponent:GetScaledCapsuleHalfHeight()
  target=state.refZ
  if floor then target=math.max(target,floor+half+5) end
  target=math.min(target,position.Z)
  assert(actor:K2_SetActorLocation({X=position.X,Y=position.Y,Z=target},false,{},true),'Character relocation failed')
  local movement=actor:GetMovementComponent()
  if valid(movement) then movement:StopMovementImmediately() end
 else
  -- Keep the vehicle's resting height above the terrain it settled on.
  local clearance=state.clearance or 100
  -- Terrain under the vehicle now, not the last resting height: on a slope the
  -- old height ratchets and the vehicle is never actually put down.
  target=floor and floor+clearance or state.refZ
  target=math.min(target,position.Z)
  local rotation=actor:K2_GetActorRotation()
  local ref=state.rotation or rotation
  if math.abs(rotation.Pitch-ref.Pitch)>25 or math.abs(rotation.Roll-ref.Roll)>25 then
   rotation={Pitch=ref.Pitch,Yaw=rotation.Yaw,Roll=ref.Roll}
  end
  assert(actor:K2_SetActorLocationAndRotation({X=position.X,Y=position.Y,Z=target},rotation,false,{},true),'Vehicle relocation failed')
  local root=actor.RootComponent
  if valid(root) and root:IsA('/Script/Engine.PrimitiveComponent') and root:IsSimulatingPhysics(FName('None')) then
   root:SetPhysicsLinearVelocity({X=velocity.X,Y=velocity.Y,Z=0},false,FName('None'))
   root:SetPhysicsAngularVelocityInDegrees({X=0,Y=0,Z=0},false,FName('None'))
  end
  -- Wheeled vehicles here are not physics-simulated: their movement component
  -- keeps its own velocity, so the climb resumed right after every correction.
  local movement=actor:GetMovementComponent()
  if valid(movement) then
   local v=movement.Velocity
   if v.Z>0 then movement.Velocity={X=v.X,Y=v.Y,Z=0} end
  end
 end
 api.corrections=api.corrections+1
 api.last=string.format('%s lifted %.0f cm at %.0f cm/s; placed at Z %.0f (terrain %s)',state.kind,position.Z-state.refZ,velocity.Z,target,floor and string.format('%.0f',floor) or 'none')
 if api.log then api.log('Ground snap: '..api.last) end
 state.lastZ=target;state.refZ=target;state.refX=position.X;state.refY=position.Y
end

local function sample()
 if not api.enabled then api.state=nil;return end
 -- FindFirstOf scans every object (~20 ms); this runs several times a second.
 local engine=api.engine
 if not valid(engine) then engine=FindFirstOf('GameEngine');api.engine=engine end
 local world=valid(engine) and valid(engine.GameViewport) and engine.GameViewport.World
 if not valid(world) then api.state=nil;return end
 local statics=StaticFindObject('/Script/Engine.Default__GameplayStatics')
 local pc=statics:GetPlayerController(world,0)
 if not standalone(world,pc) then api.state=nil;return end
 local actor,kind=subject(pc)
 if not actor then api.state=nil;return end
 local position=actor:K2_GetActorLocation()
 local state=api.state
 if not state or state.address~=actor:GetAddress() or state.kind~=kind or not valid(state.actor) then
  state={};api.state=state;reset(state,actor,kind,position)
  return
 end
 local cfg=api.config
 local dx,dy=position.X-state.lastX,position.Y-state.lastY
 if dx*dx+dy*dy>cfg.teleportDistance*cfg.teleportDistance or math.abs(position.Z-state.lastZ)>cfg.teleportDistance then
  reset(state,actor,kind,position);return -- map teleport, respawn or placement
 end
 state.lastX,state.lastY,state.lastZ=position.X,position.Y,position.Z
 local velocity=actor:GetVelocity()
 local rising=velocity.Z>cfg.risingSpeed
 -- Track where the actor last stood: on foot while not falling, vehicles while not rising.
 local grounded
 if kind=='foot' then grounded=not falling(actor) else grounded=velocity.Z<=50 end
 if grounded then
  state.refZ=position.Z;state.refX=position.X;state.refY=position.Y
  if kind=='vehicle' then
   state.rotation=actor:K2_GetActorRotation()
   state.groundSamples=(state.groundSamples or 0)+1
   if state.groundSamples%10==1 then
    local floor=groundAt(world,position.X,position.Y)
    if floor then state.clearance=math.max(0,math.min(300,position.Z-floor)) end
   end
  end
  return
 end
 if not rising then
  -- Heading down: let gravity finish. Never raise the reference above standing height.
  return
 end
 local now=os.clock()*1000
 if state.cooldownUntil and now<state.cooldownUntil then return end
 local rise=position.Z-state.refZ
 if kind=='vehicle' then
  -- Driving up a slope also rises steadily, and the last resting height falls
  -- behind. Judge vehicles by height above the terrain under them instead;
  -- if they are still on the ground, that is the new resting height.
  local floor=groundAt(world,position.X,position.Y)
  if not floor then return end -- no terrain reading: never guess
  rise=position.Z-(floor+(state.clearance or 100))
  if rise<=cfg.launchMinRise then
   state.refZ=position.Z;state.refX=position.X;state.refY=position.Y
   state.rotation=actor:K2_GetActorRotation()
   return
  end
 end
 local riseLimit=kind=='foot' and cfg.footRise or cfg.vehicleRise
 local speedLimit=kind=='foot' and cfg.footLaunchSpeed or cfg.vehicleLaunchSpeed
 if rise>riseLimit or (velocity.Z>speedLimit and rise>cfg.launchMinRise) then
  local ok,err=pcall(correct,world,state,actor,position,velocity)
  if not ok and api.log then api.log('Ground snap failed: '..tostring(err)) end
  state.cooldownUntil=now+cfg.cooldown
 end
end
api.sample=sample

function api.status()
 local c=api.config
 return string.format('Ground snap %s; corrections %d; rise limit foot %d / vehicle %d cm; launch speed foot %d / vehicle %d cm/s%s',
  api.enabled and 'ON' or 'OFF',api.corrections,c.footRise,c.vehicleRise,c.footLaunchSpeed,c.vehicleLaunchSpeed,
  api.last and ('; last: '..api.last) or '')
end

function api.install(log)
 api.log=log
 -- One timer per revision; a live reload replaces the previous loop.
 local token={};api.token=token
 LoopAsync(api.config.interval,function()
  if api.token~=token then return true end
  local ok,err=pcall(api.sample)
  if not ok then
   api.state=nil
   api.errors=(api.errors or 0)+1
   if log and api.errors<=5 then log('Ground snap sample failed: '..tostring(err)) end
  end
  return false
 end)
 if not api.commandInstalled then
  RegisterConsoleCommandHandler('groundsnap',function(_,args,output)
   local verb=(args or {})[1]
   if verb~='status' then
    if verb=='on' then api.enabled=true elseif verb=='off' then api.enabled=false else api.enabled=not api.enabled end
   end
   local message=_G.FoxholeGroundSnap.status()
   if output then output:Log(message) end
   if api.log then api.log(message) end
   return true
  end)
  api.commandInstalled=true
 end
 if log then log('Ground snap active (revision '..api.revision..'): abnormal launches on foot or in ground vehicles are corrected; groundsnap toggles') end
end
return api
