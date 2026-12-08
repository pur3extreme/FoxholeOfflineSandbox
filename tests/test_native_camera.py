from pathlib import Path
from tempfile import TemporaryDirectory
from lupa import LuaRuntime
root=Path(__file__).resolve().parents[1]/'Mods/FoxholeOfflineExplorer/Scripts'
with TemporaryDirectory() as folder:
    lua=LuaRuntime()
    lua.globals().codec=lua.execute((root/'save-json.lua').read_text())
    lua.globals().camera=lua.execute((root/'native-camera.lua').read_text(),name='@'+Path(folder).as_posix()+'/native-camera.lua')
    lua.execute("""
live=function() return true end
FName=function(n) return n end
dofile=function() return codec end
component={IsValid=live}
pawn={IsValid=live,IsA=live,TopDownCameraComponent=component,K2_GetActorLocation=function() return {X=100,Y=200,Z=300} end}
manager={IsValid=live,GetCameraLocation=function() return {X=100,Y=200,Z=3300} end,
GetCameraRotation=function() return {Pitch=-45,Yaw=30,Roll=0} end,GetFOVAngle=function() return 70 end,StopCameraFade=function() end}
pc={IsValid=live,Role=3,HasAuthority=live,IsLocalController=live,Pawn=pawn,PlayerCameraManager=manager,
ResetIgnoreMoveInput=function() end,ResetIgnoreLookInput=function() end,
SetIgnoreMoveInput=function(_,v) ignored=v end,SetIgnoreLookInput=function() end,
SetViewTargetWithBlend=function(_,a) view=a end,IsInputKeyDown=function(_,k) return k.KeyName==held end,
GetInputAnalogKeyState=function() return 0 end}
spawns=0; moves=0
world={IsValid=live,AuthorityGameMode={IsValid=live,IsA=live},SpawnActor=function(_,cls,p,r)
spawns=spawns+1; position=p; rotation=r
actor={IsValid=live,CameraComponent={},RootComponent={SetAbsolute=function(_,l,r,s) absoluteRotation=r; rotation={Pitch=135,Yaw=0,Roll=180} end},
K2_AttachToComponent=function(_,anchor,socket,l,r,s,weld) assert(anchor==component and l==1 and r==1 and s==1 and not weld); attached=true end,
K2_DetachFromActor=function() attached=false end,
K2_SetActorLocation=function(_,p) moves=moves+1; position=p end,K2_SetActorRotation=function(_,r) rotation=r end}
return actor end}
StaticFindObject=function() return {IsValid=live} end
statics={GetWorldDeltaSeconds=function() return 0.016 end}
LoopAsync=function(_,cb) tick=cb end; ExecuteInGameThread=function(cb) cb() end
local log=function() end
camera.restore(world,pc,statics,log)
assert(attached and absoluteRotation and view==actor and not pc.bAutoManageActiveCameraTarget)
assert(position.Z==3300 and rotation.Pitch==-45 and actor.CameraComponent.FieldOfView==70)
assert(spawns==1 and tick==nil,'Attachment must follow without polling')
camera.toggle(world,pc,statics,log); assert(not attached and ignored and spawns==1)
local z=position.Z; local x,y=position.X,position.Y
held='W'; tick(); held=nil; assert(moves==1 and position.Z==z)
local dx,dy=position.X-x,position.Y-y
x,y=position.X,position.Y; held='D'; tick(); held=nil
assert(math.abs(dx*(position.X-x)+dy*(position.Y-y))<0.001,'W and D must be perpendicular horizontally')
held='Z'; tick(); held=nil; assert(position.Z>z)
held='X'; tick(); held=nil; assert(math.abs(position.Z-z)<0.001)
local yaw=rotation.Yaw; held='Q'; tick(); held=nil; assert(rotation.Yaw<yaw)
held='E'; tick(); held=nil; assert(math.abs(rotation.Yaw-yaw)<0.001)
camera.toggle(world,pc,statics,log); assert(attached and spawns==1 and position.Z==3300)
local before=moves; tick(); assert(moves==before,'No scripted follow updates')
world.NetDriver={IsValid=live}; assert(not pcall(camera.restore,world,pc,statics,log))
""")
    assert (Path(folder)/'camera-view.json').exists()
print('PASS: actual free-view height/angles/FOV, persistent settings, native attachment, no follow polling, free mode and network refusal')

