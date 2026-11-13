-- The real pawn camera, updated by the native rig tick in standalone mode.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local native=assert(package.loadlib(directory..'foxhole-player-camera-v18.dll','native_camera_probe'))
local game=dofile(directory..'game-thread-context.lua')().call
local api={}
function api.disable(world,pc)
 if world and pc and world:IsValid() and pc:IsValid() then native(world:GetAddress(),pc:GetAddress(),0,3) end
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
return api
