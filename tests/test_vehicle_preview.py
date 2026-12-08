from pathlib import Path
from lupa import LuaRuntime
root=Path(__file__).resolve().parents[1];s=root/'Mods/FoxholeOfflineExplorer/Scripts/vehicle-preview.lua'
l=LuaRuntime();l.execute(r"""
keys={};time=1000
package.loadlib=function(_,name)
 if name=='explorer_key_down'then return function(k)return keys[k]and 1 or 0 end end
 if name=='cursor_ray'then return function()return 1,mouseX or 0,mouseY or 0,1000,0,0,-1 end end
 if name=='ground_height'then return function()return 1,0 end end
 if name=='clock_ms'then return function()return time end end
 error(name)
end
dofile=function(path)if path:find('boat-placement.lua',1,true)then return {cursor=function(context,x,y) if context then return {X=x,Y=y,Z=-340} end end}end;if path:find('hotkeys.lua',1,true)then return{down=function(name)local vk={Cancel=27,Fire=1,PreviewRotateLeft=81,PreviewRotateRight=69,PreviewRotateStep=2};return keys[vk[name]]==true end}end;return function()return{call=function(fn,...)return fn(...)end}end end
function obj()return{IsValid=function()return true end,GetAddress=function()return 1 end}end
world=obj();pc=obj();pc.GetAddress=function()return 2 end
root=obj();root.K2_SetActorLocation=function(_,p)location=p end;root.K2_SetActorRotation=function(_,r)angles=r end
system={GetAddress=function()return 3 end}
FoxholeVehiclePlacement={spawnAt=function(w,p,index,point,rotation,snap)assert(w==world and p==pc and index==5);spawned={point=point,rotation=rotation,snap=snap}end}
FoxholeVehicleBrowser={releaseInput=function()released=(released or 0)+1 end}
""")
l.globals().preview=l.execute(s.read_text(),name='@'+s.as_posix())
l.execute(r"""
local function prepare()
 preview.world=world;preview.pc=pc;preview.system=system;preview.root=root;preview.active=true
 preview.actors={};preview.parts={};preview.last=900;preview.baseHeight=0;preview.yaw=0
 preview.lastSnap=0;preview.leftHeld=false;preview.rightHeld=false;preview.index=5;preview.log=function()end;preview.good=nil
end
prepare();keys[1]=true;preview.update();assert(spawned and released==1 and not preview.active)
spawned=nil;prepare();preview.rail={snap=function()checks=(checks or 0)+1;return nil end};preview.railContext={}
preview.update();assert(preview.active and not spawned and preview.good==false and checks==1)
-- A click must recompute an old valid rail result, preventing stale placement.
preview.leftHeld=false;preview.lastSnap=time;preview.snap={point={X=9,Y=9,Z=9},rotation={Yaw=20}}
preview.update();assert(checks==2 and not spawned and preview.active)
keys[1]=false;keys[0x1b]=true;preview.update();assert(not preview.active and released==2)
keys={};spawned=nil;prepare();preview.rail=nil;preview.point={X=0,Y=0,Z=200}
keys[2]=true;preview.update();assert(angles.Yaw==0,'Right press does not add a rotation step')
mouseX=100;mouseY=100;time=time+16;preview.update()
assert(math.abs(angles.Yaw-45)<.001 and location.X==0 and location.Y==0,'Right drag rotates toward cursor around the fixed ghost position')
mouseX=-100;mouseY=0;time=time+16;preview.update();assert(math.abs(angles.Yaw-180)<.001 and location.X==0)
keys[1]=true;preview.update();assert(spawned and spawned.point.X==0 and spawned.point.Y==0 and math.abs(spawned.rotation.Yaw-180)<.001,'Confirmation uses the visible anchored pose')
keys={};prepare();preview.water={};preview.rotateAnchor=nil
mouseX=400;mouseY=300;preview.update();assert(location.X==400 and location.Y==300 and location.Z==-340)
keys[1]=true;preview.update();assert(spawned.point.Z==-340,'Boat spawns at the same waterline as the ghost')
""")
print('PASS: one-click vehicle placement, off-rail rejection, fresh bogie validation at click and Escape cleanup')

water_path=s.with_name('boat-placement.lua')
water_lua=LuaRuntime()
water_lua.execute("""
dofile=function()return function()return {call=function(fn,...)return fn(...)end}end end
package.loadlib=function()return function()return 1,terrain end end
local object={IsValid=function()return true end,GetAddress=function()return 1 end}
local brush={IsValid=object.IsValid,K2_LineTraceComponent=function()return true end}
context={world=object,system=object,offset=200,volumes={
 {origin={X=0,Y=0,Z=-100},extent={X=500,Y=500,Z=400},top=300,brush=brush}
}}
""")
water_lua.globals().water=water_lua.execute(water_path.read_text(),name='@'+water_path.as_posix())
water_lua.execute("""
terrain=-900
local point,surface=water.cursor(context,0,0,1000,0,0,-1,1900)
assert(surface==160 and point.Z==360)
context.offset=-200
assert(water.cursor(context,0,0,1000,0,0,-1,1900).Z==-40)
terrain=170
assert(water.cursor(context,0,0,1000,0,0,-1,1900)==nil)
terrain=-900
assert(water.cursor(context,0,0,1000,0,0,-1,800)==nil)
""")
print('PASS: water placement uses the surface, preserves hull offset and yields to nearer terrain')
