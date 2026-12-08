from pathlib import Path
from lupa import LuaRuntime
root=Path(__file__).resolve().parents[1]/'Mods/FoxholeOfflineExplorer/Scripts'
l=LuaRuntime();l.execute('''
local function valid()return true end
local function obj(id)return {IsValid=valid,GetAddress=function()return id end,IsA=valid,HasAuthority=valid}end
world=obj(1);pc=obj(2);v=obj(3);pawn=obj(4);m=obj(5);c=obj(6);anim=obj(7)
pc.IsLocalController=valid;pc.Pawn=v;pawn.CurrentVehicle=v
m.SetMovementMode=function(_,mode)m.MovementMode=mode end;m.PhysicsState={LinearSpeed=0};m.Activate=function()activated=true end
v.Mesh={GetAnimInstance=function()return anim end};v.DeploymentLogic={DeploymentTime=2}
c.Config={MaxHeight=500,MinCabRotationZ=-180,MaxCabRotationZ=180,MinHorizontalDistanceToTarget=100,MaxHorizontalDistanceToTarget=1000,PulleyOffset=0}
c.State=0;c.CraneHeight=0;c.CabRotationZ=0;c.HorizontalDistanceToTarget=100;c.PulleyLength=0
c.OnRep_State=function(_,old)notified=old end;c.ServerSetIsScoping=function(_,x)scoping=x end
c.OnRep_CabRotationZ=function()yawUpdated=true end;c.OnRep_HorizontalDistanceToTarget=function()distanceUpdated=true end;c.OnRep_PulleyLength=function()pulleyUpdated=true end
v.GetFullName=function()return 'BPLargeCrane_C test'end;v.GetMovementComponent=function()return m end;v.GetComponentByClass=function()return c end
v.K2_GetActorLocation=function()return {X=0,Y=0,Z=0}end;v.K2_GetActorRotation=function()return {Yaw=0}end
pc.ResetIgnoreMoveInput=function()end;pc.ResetIgnoreLookInput=function()end
FoxholeVehicleEntry={world=world,pc=pc,vehicle=v,character=pawn,log=function()end}
StaticFindObject=function()end;keys={};clock=0
package.loadlib=function(_,symbol)
 if symbol=='rail_motion' then return function(w,p,a,move,crane,enabled,animation)motionEnabled=enabled;if animation~=0 then boundAnimation=animation end;return 1 end end
 if symbol=='clock_ms' then return function()return clock end end
 if symbol=='weapon_cursor' then return function()return 1,500,500,0 end end
 return function(k)return keys[k] and 1 or 0 end
end
dofile=function()return function()return {call=function(fn,...)return fn(...)end}end end
''')
a=l.execute((root/'sky-hauler-controls.lua').read_text(),name='@'+(root/'sky-hauler-controls.lua').as_posix());l.globals().api=a
l.execute('''
api.poll();assert(activated and m.bNetworkPhysicsStateReceived and boundAnimation==7 and motionEnabled==1)
keys[0x46]=true;api.poll();assert(c.State==2 and m.MovementMode==0 and motionEnabled==0)
clock=1000;api.poll();assert(c.CraneHeight==250 and c.State==2)
clock=2000;api.poll();assert(c.State==4 and c.CraneHeight==500)
api.poll();assert(c.State==4,'Held F toggled twice')
keys[0x46]=nil;keys[2]=true;api.poll();assert(scoping and yawUpdated and distanceUpdated and pulleyUpdated)
keys[2]=nil;keys[0x46]=true;api.poll();assert(c.State==3)
clock=4000;api.poll();assert(c.State==0 and c.CraneHeight==0 and m.MovementMode==6 and motionEnabled==1)
keys[0x46]=nil;api.poll();m.PhysicsState.LinearSpeed=5;keys[0x46]=true;api.poll();assert(c.State==0)
FoxholeNativeCameraState={mode='free'};api.poll();assert(motionEnabled==0)
world.NetDriver={IsValid=function()return true end};motionEnabled=99;api.poll();assert(motionEnabled==99)
''')
print('PASS: native rail input scope; animation binding; timed F deployment and retraction; RMB aim limits; moving/free-camera/network guards')
