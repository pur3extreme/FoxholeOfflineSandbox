-- The real pawn camera, updated by the native rig tick in standalone mode.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local native=assert(package.loadlib(directory..'foxhole-player-camera-v42-r3.dll','native_camera_probe'))
local game=dofile(directory..'game-thread-context.lua')().call
local api={}
function api.disable(world,pc)
 if world and pc and world:IsValid() and pc:IsValid() then native(world:GetAddress(),pc:GetAddress(),0,3) end
 local saved=api.borrowedCamera;api.borrowedCamera=nil
 if saved and saved.camera:IsValid()and saved.parent and saved.parent:IsValid()then
  game(function()
   saved.camera:K2_AttachToComponent(saved.parent,saved.socket,0,0,0,false)
   saved.camera:K2_SetRelativeLocation(saved.location,false,{},true)
   saved.camera:K2_SetRelativeRotation(saved.rotation,false,{},true)
   saved.camera:SetRelativeScale3D(saved.scale)
  end)
 end
end
function api.orbit(world,pc,allowed)
 native(world:GetAddress(),pc:GetAddress(),allowed and 1 or 0,6)
end
function api.enable(world,pc,pawn)
 assert(pawn:IsA('/Script/War.PlayerCharacter'),'Native player camera requires an on-foot character')
 local status=native(world:GetAddress(),pc:GetAddress(),pawn:GetAddress(),2)
 assert(status==1,'Native camera rig initialization rejected: '..tostring(status))
 game(function()pawn.CameraRigComponent:Activate(true);pawn.CameraRigComponent:SetComponentTickEnabled(true)end)
 game(function()pawn.TopDownCameraComponent:Activate(true)end)
 pc.bAutoManageActiveCameraTarget=true
 game(function()pc:SetViewTargetWithBlend(pawn,0,0,0,false)end)
 return true
end
-- Any possessed SimVehicle with its own PlayerCameraRigComponent (trucks,
-- tanks, ships, aircraft) renders through that rig, as on a client.
function api.enableVehicle(world,pc,aircraft,character)
 assert(aircraft:IsA('/Script/War.SimVehicle'),'Native vehicle camera requires a vehicle')
 local rig=aircraft.CameraRigComponent
 assert(rig and rig:IsValid(),'Vehicle camera rig unavailable')
 local selected,first
 for _,ref in ipairs(aircraft:K2_GetComponentsByClass(StaticFindObject('/Script/Engine.CameraComponent')))do
  local camera=ref:get();if camera:IsValid()then
   first=first or camera
   local parent=camera:GetAttachParent()
   for depth=1,8 do
    if not parent or not parent:IsValid()then break end
    if parent:GetAddress()==rig:GetAddress()then selected=camera;break end
    parent=parent:GetAttachParent()
   end
   if selected then break end
  end
 end
 local camera=selected or first
 if not camera then
  -- SimVehicle supplies a rig but can reuse the soldier's camera rather than
  -- owning a CameraComponent. This attachment normally happens on the client.
  camera=character.TopDownCameraComponent
  assert(camera and camera:IsValid(),'Vehicle native camera component unavailable')
  local p,r,s=camera.RelativeLocation,camera.RelativeRotation,camera.RelativeScale3D
  api.borrowedCamera={camera=camera,parent=camera:GetAttachParent(),socket=camera:GetAttachSocketName(),
   location={X=p.X,Y=p.Y,Z=p.Z},rotation={Pitch=r.Pitch,Yaw=r.Yaw,Roll=r.Roll},scale={X=s.X,Y=s.Y,Z=s.Z}}
  game(function()camera:K2_AttachToComponent(rig,FName('SpringEndpoint'),2,2,1,false)end)
 end
 local status=native(world:GetAddress(),pc:GetAddress(),aircraft:GetAddress(),9,camera:GetAddress(),character:GetAddress())
 assert(status==1,'Native vehicle camera initialization rejected: '..tostring(status))
 game(function()rig:Activate(true);rig:SetComponentTickEnabled(true);camera:Activate(true)end)
 local position,origin=camera:K2_GetComponentLocation(),aircraft:K2_GetActorLocation()
 assert(position.Z-origin.Z>=200,'Native vehicle camera arm has not initialized')
 pc.bAutoManageActiveCameraTarget=api.borrowedCamera==nil
 local target=api.borrowedCamera and character or aircraft
 game(function()pc:SetViewTargetWithBlend(target,0,0,0,false)end)
 return true
end
api.enableAircraft=api.enableVehicle
return api
