from pathlib import Path
from lupa import LuaRuntime
p=Path(__file__).resolve().parents[1]/'Mods/FoxholeOfflineExplorer/Scripts/player-camera.lua'
l=LuaRuntime();l.execute("""
FName=function(s)return s end;status=1;nativeCalls={}
package.loadlib=function(_,symbol)assert(symbol=='native_camera_probe');return function(w,c,p,mode)assert(w==1 and c==2);nativeCalls[#nativeCalls+1]=mode;return status end end
dofile=function()return function()return {call=function(f,...)return f(...)end}end end
local function obj(id)return {IsValid=function()return true end,GetAddress=function()return id end}end
world=obj(1);pc=obj(2);pawn=obj(3);pawn.IsA=function(_,s)return character and s=='/Script/War.PlayerCharacter'end
pawn.CameraRigComponent={Activate=function(_,v)assert(v);activated=true end,SetComponentTickEnabled=function(_,v)assert(v);ticking=true end}
pawn.TopDownCameraComponent={Activate=function(_,v)assert(v);cameraActive=true end}
pc.SetViewTargetWithBlend=function(_,a)target=a end
""");l.globals().api=l.execute(p.read_text(),name='@'+p.as_posix());l.execute("""
character=true;assert(api.enable(world,pc,pawn));assert(activated and ticking and cameraActive and target==pawn and pc.bAutoManageActiveCameraTarget)
api.disable(world,pc);assert(nativeCalls[#nativeCalls]==3)
status=-1;target=nil;assert(not pcall(api.enable,world,pc,pawn));assert(target==nil,'Rejected native context must not change view target')
character=false;local before=#nativeCalls;assert(not pcall(api.enable,world,pc,pawn));assert(#nativeCalls==before,'Vehicle must not use player rig initialization')
""");print('PASS: native pawn view target, rig activation, disable and native/vehicle rejection')

l.execute("""
status=1
local function live(id)return {IsValid=function()return true end,GetAddress=function()return id end}end
local rig=live(12);rig.Activate=function()end;rig.SetComponentTickEnabled=function()end
local cam=live(13);cam.GetAttachParent=function()return rig end;cam.Activate=function()planeCameraActive=true end;cam.K2_GetComponentLocation=function()return {Z=1500}end
local cockpit=live(14);cockpit.GetAttachParent=function()return nil end
plane=live(11);plane.CameraRigComponent=rig;plane.IsA=function(_,s)return s=='/Script/War.AirVehicle'end;plane.K2_GetActorLocation=function()return {Z=100}end
plane.K2_GetComponentsByClass=function()return{{get=function()return cockpit end},{get=function()return cam end}}end
StaticFindObject=function(s)return s end
assert(api.enableAircraft(world,pc,plane,pawn));assert(planeCameraActive and target==plane and nativeCalls[#nativeCalls]==9)
status=-1;target=nil;assert(not pcall(api.enableAircraft,world,pc,plane,pawn)and target==nil)
status=1;cam.K2_GetComponentLocation=function()return {Z=100}end;assert(not pcall(api.enableAircraft,world,pc,plane,pawn)and target==nil,'An uninitialized aircraft camera must retain the working fallback')
""")
print('PASS: occupied aircraft selects its rig camera, enables local native update, and retains fallback on rejected or uninitialized cameras')

l.execute("""
status=1
local function live(id)return {IsValid=function()return true end,GetAddress=function()return id end}end
local parent=live(30);local rig=plane.CameraRigComponent
local borrowed=live(31);local attached=parent
borrowed.RelativeLocation={X=10,Y=20,Z=30};borrowed.RelativeRotation={Pitch=-5,Yaw=6,Roll=7};borrowed.RelativeScale3D={X=1,Y=1,Z=1}
borrowed.GetAttachParent=function()return attached end;borrowed.GetAttachSocketName=function()return 'OriginalCameraSocket'end
borrowed.K2_AttachToComponent=function(_,p,s)attached=p;socket=s end
borrowed.K2_SetRelativeLocation=function(_,p)restoredLocation=p end;borrowed.K2_SetRelativeRotation=function(_,r)restoredRotation=r end;borrowed.SetRelativeScale3D=function()end
borrowed.K2_GetComponentLocation=function()return {Z=1500}end;borrowed.Activate=function()end
pawn.TopDownCameraComponent=borrowed;plane.K2_GetComponentsByClass=function()return{}end
assert(api.enableAircraft(world,pc,plane,pawn));assert(target==pawn and attached==rig and not pc.bAutoManageActiveCameraTarget)
api.disable(world,pc);assert(attached==parent and socket=='OriginalCameraSocket'and restoredLocation.Z==30 and restoredRotation.Yaw==6 and not api.borrowedCamera)
""")
print('PASS: aircraft without a camera reuses the soldier camera and restores its attachment/transform on exit or free camera')

