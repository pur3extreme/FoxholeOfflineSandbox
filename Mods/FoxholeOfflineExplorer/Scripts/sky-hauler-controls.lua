local d=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local hotkeys=dofile(d..'hotkeys.lua')
local api=_G.FoxholeSkyHaulerControls or {};_G.FoxholeSkyHaulerControls=api
local function valid(o) return o and o:IsValid() end
local function same(a,b) return valid(a) and valid(b) and a:GetAddress()==b:GetAddress() end
local game=dofile(d..'game-thread-context.lua')().call
local function state(c,m,value)
 local old=c.State;c.State=value
 game(function() c:OnRep_State(old);m:SetMovementMode(value==0 and 6 or 0,0) end)
end
function api.poll()
 local e=_G.FoxholeVehicleEntry
 if not e or not valid(e.world) or valid(e.world.NetDriver) or not valid(e.pc) or not e.pc:IsLocalController()
  or not e.pc:HasAuthority() or not valid(e.vehicle) or not e.vehicle:HasAuthority()
  or not e.vehicle:GetFullName():find('BPLargeCrane_C',1,true) or not valid(e.character)
  or not same(e.character.CurrentVehicle,e.vehicle) or not same(e.pc.Pawn,e.vehicle) then api.fHeld=false;return end
 local v=e.vehicle
 if api.revision~=4 or not same(api.vehicle,v) then
  api.vehicle=v;api.revision=4;api.fHeld=false;api.transition=nil
  api.m=game(function() return v:GetMovementComponent() end)
  api.c=game(function() return v:GetComponentByClass(StaticFindObject('/Script/War.CraneComponent')) end)
  api.anim=game(function()return v.Mesh:GetAnimInstance()end)
  assert(valid(api.m) and api.m:IsA('/Script/War.RailVehicleMovementComponent') and valid(api.c),'Sky Hauler components unavailable')
  api.motion=assert(package.loadlib(d..'foxhole-sky-hauler-motion-v4-r4.dll','rail_motion'))
  api.clock=assert(package.loadlib(d..'foxhole-world-v20-r4.dll','clock_ms'))
  api.key=assert(package.loadlib(d..'foxhole-vehicle-v53-r4.dll','explorer_key_down'))
  assert(api.motion(e.world:GetAddress(),e.pc:GetAddress(),v:GetAddress(),api.m:GetAddress(),api.c:GetAddress(),0,valid(api.anim) and api.anim:GetAddress() or 0)==1,'Sky Hauler native rail initialization failed')
  api.m.bNetworkPhysicsStateReceived=true
  game(function()api.m:Activate(true);api.m:SetMovementMode(api.c.State==0 and 6 or 0,0);e.pc:ResetIgnoreMoveInput();e.pc:ResetIgnoreLookInput()end)
 end
 local m,c,key=api.m,api.c,api.key
 local now=api.clock();local f=hotkeys.down('CraneDeploy')
 local map=_G.FoxholeMapTeleport
 local blocked=(_G.FoxholeBuildingSaves or {}).busy or (map and map.isOpen and map.isOpen(e.pc)) or (_G.FoxholeNativeCameraState or {}).mode=='free'
 if f and not api.fHeld and not blocked and (c.State==0 or c.State==4) and math.abs(m.PhysicsState.LinearSpeed)<1 then
  local deploy=c.State==0
  local duration=math.max(1,math.min(10,v.DeploymentLogic.DeploymentTime or 2))*1000
  api.transition={start=now,from=c.CraneHeight,target=deploy and c.Config.MaxHeight or 0,finish=deploy and 4 or 0,duration=duration}
  state(c,m,deploy and 2 or 3)
  e.log('Sky Hauler '..(deploy and 'deploying' or 'undeploying'))
 end
 api.fHeld=f
 if api.transition then
  local t=api.transition;local alpha=math.min(1,math.max(0,(now-t.start)/t.duration))
  c.CraneHeight=t.from+(t.target-t.from)*alpha
  if alpha>=1 then state(c,m,t.finish);api.transition=nil end
 end
 api.motion(e.world:GetAddress(),e.pc:GetAddress(),v:GetAddress(),m:GetAddress(),c:GetAddress(),not blocked and c.State==0 and 1 or 0,0)
 local r=hotkeys.down('CameraLook') and not blocked and c.State==4
 if r~=api.scoping then api.scoping=r;game(function()c:ServerSetIsScoping(r)end) end
 if r then
  api.cursor=api.cursor or assert(package.loadlib(d..'foxhole-vehicle-v10-r4.dll','weapon_cursor'))
  local hit,x,y,z=api.cursor(e.pc:GetAddress(),v:GetAddress(),e.world:GetAddress())
  if hit==1 then
   local p=game(function()return v:K2_GetActorLocation()end);local rotation=game(function()return v:K2_GetActorRotation()end)
   local dx,dy=x-p.X,y-p.Y;local yaw=(math.deg(math.atan(dy,dx))-rotation.Yaw+180)%360-180
   if c.Config.MaxCabRotationZ>c.Config.MinCabRotationZ then yaw=math.max(c.Config.MinCabRotationZ,math.min(c.Config.MaxCabRotationZ,yaw)) end
   local distance=math.max(c.Config.MinHorizontalDistanceToTarget,math.min(c.Config.MaxHorizontalDistanceToTarget,math.sqrt(dx*dx+dy*dy)))
   if math.abs(c.CabRotationZ-yaw)>0.1 then local old=c.CabRotationZ;c.CabRotationZ=yaw;game(function()c:OnRep_CabRotationZ(old)end) end
   if math.abs(c.HorizontalDistanceToTarget-distance)>0.1 then local old=c.HorizontalDistanceToTarget;c.HorizontalDistanceToTarget=distance;game(function()c:OnRep_HorizontalDistanceToTarget(old)end) end
   local length=math.max(0,c.CraneHeight+c.Config.PulleyOffset+p.Z-z)
   if math.abs(c.PulleyLength-length)>0.1 then local old=c.PulleyLength;c.PulleyLength=length;game(function()c:OnRep_PulleyLength(old)end) end
  end
 end
end
return api
