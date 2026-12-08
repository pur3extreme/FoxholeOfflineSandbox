from pathlib import Path
from lupa import LuaRuntime

root = Path(__file__).resolve().parents[1]
source = root / 'Mods/FoxholeOfflineExplorer/Scripts/vehicle-motion.lua'
lua = LuaRuntime()
lua.globals().motion = lua.execute(source.read_text(), name='@' + source.as_posix())
lua.execute(r"""
local function obj(n) return {IsValid=function() return true end,GetAddress=function() return n end,GetFullName=function() return 'Mock' end} end
local world=obj(1);world.AuthorityGameMode=obj(2);world.AuthorityGameMode.IsA=function() return true end
local pc=obj(3);pc.IsLocalController=function() return true end;pc.HasAuthority=function() return true end
local vehicle=obj(4);vehicle.HasAuthority=function() return true end;vehicle.IsA=function(_,class) return class~='/Script/War.Bicycle' end
local movement=obj(5);movement.IsA=function() return true end
movement.GetClass=function() return movement end
vehicle.GetMovementComponent=function() return movement end
local mesh=obj(6);vehicle.Mesh=mesh
local anim;mesh.GetAnimInstance=function() return anim end
local calls=0
package.loadlib=function(path,symbol)
 if symbol=='vehicle_simple_movement' then
  return function(w,v,m) assert(w==1 and (v==9 or v==12) and m==10);simpleCalls=(simpleCalls or 0)+1;return 1 end
 end
 assert(path:find('vehicle%-v61.dll') and symbol=='vehicle_visual_motion')
 return function(w,v,m,a) assert(w==1 and v==4 and m==5 and a==7);calls=calls+1;return 1,1 end
end
assert(not motion.prepare(world,pc,vehicle,function() end));assert(calls==0)
anim=obj(7);anim.IsA=function() return true end
assert(motion.prepare(world,pc,vehicle,function() end));assert(calls==1)
assert(motion.prepare(world,pc,vehicle,function() end));assert(calls==1)
local bike=obj(9);bike.HasAuthority=vehicle.HasAuthority;bike.IsA=function(_,class) return class=='/Script/War.Bicycle' or class=='/Script/War.SimVehicle' end
local simple=obj(10);simple.IsA=function(_,class) return class=='/Script/War.SimpleVehicleMovementComponent' end
simple.GetClass=function() return {GetFullName=function() return 'Class /Script/War.SimpleVehicleMovementComponent' end} end
bike.GetMovementComponent=function() return simple end
bike.Mesh=obj(11);bike.Mesh.SetComponentTickEnabled=function(_,enabled) assert(enabled);bikeAnimTicks=(bikeAnimTicks or 0)+1 end
assert(motion.prepare(world,pc,bike,function() end) and simpleCalls==1)
assert(motion.prepare(world,pc,bike,function() end) and simpleCalls==1 and bikeAnimTicks==1,'Prepare bicycle movement and native pose only once')
local barge=obj(12);barge.HasAuthority=vehicle.HasAuthority
barge.IsA=function(_,class) return class=='/Script/War.SimVehicle' end
barge.GetMovementComponent=bike.GetMovementComponent
assert(motion.prepare(world,pc,barge,function() end) and simpleCalls==2 and bikeAnimTicks==1,'Initialize the barge without bicycle pose handling')
world.NetDriver=obj(8);assert(not pcall(motion.prepare,world,pc,vehicle,function() end));assert(calls==1)
world.NetDriver=nil;pc.IsLocalController=function() return false end
assert(not pcall(motion.prepare,world,pc,vehicle,function() end))
""")
print('PASS: deferred mesh initialization, one native install per vehicle/world and local-authority guards')
