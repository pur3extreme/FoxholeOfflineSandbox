from pathlib import Path
from lupa import LuaRuntime
p=Path(__file__).resolve().parents[1]/'Mods/FoxholeOfflineExplorer/Scripts/aircraft-controls.lua'
lua=LuaRuntime()
lua.execute('''calls=0;status=1;assists=0;audio=0;audioTicks=0;mouse=0;mouseStatus=1;cameraInput=0;cameraStatus=1
LoopAsync=function(delay,callback) assert(delay==100);timer=callback end
dofile=function()return function()return {call=function(f)return f()end}end end
package.loadlib=function(path,symbol)
 if symbol=='aircraft_camera_input_prepare' then
  assert(path:find('foxhole%-aircraft%-camera%-input%-v1%-r2.dll$'))
  return function(w,p,a)assert(w==10 and p==20 and a==30);cameraInput=cameraInput+1;return cameraStatus end
 end
 if symbol=='aircraft_mouse_prepare' then
  assert(path:find('foxhole%-aircraft%-mouse%-v1%-r2.dll$'))
  return function(w,p,a)assert(w==10 and p==20 and a==30);mouse=mouse+1;return mouseStatus end
 end
 if symbol=='aircraft_engine_audio' then
  assert(path:find('foxhole%-aircraft%-engine%-audio%-v3%-r2.dll$'))
  return function(w,p,a,mode)
   assert(w==10 and p==20 and a==30)
   if mode==1 then audio=audio+1 else assert(mode==0);audioTicks=audioTicks+1 end
   return 1
  end
 end
 assert(path:find('foxhole%-aircraft%-control%-v10%-r2.dll$'));assert(symbol=='aircraft_throttle')
 return function(w,p,a,mode) assert(w==10 and p==20 and a==30 and mode==0);calls=calls+1;return status end
end
function valid()return true end
world={GetAddress=function()return 10 end,IsValid=valid}
pc={GetAddress=function()return 20 end,IsValid=valid}
mesh={IsValid=valid,SetComponentTickEnabled=function(self,value)self.tick=value end,IsComponentTickEnabled=function(self)return self.tick end}
sound={IsValid=valid,FadeOut=function(_,duration,volume,curve)assert(duration==0.25 and volume==0 and curve==0);faded=true end}
engine={EngineLoop=sound}
engineMesh={IsValid=valid,MasterPoseComponent={Get=function()return nil end},
 SetMasterPoseComponent=function(_,master,force)assert(master==mesh and force);linked=true end}
actor={ClientSetAssistMode=function(_,mode)assert(mode==1 and status==1);assists=assists+1 end,
 GetAddress=function()return 30 end,IsValid=valid,Mesh=mesh,
 Engines={ForEach=function(_,fn)fn(1,{get=function()return engine end})end},
 PartSlotComponents={ForEach=function(_,fn)
  fn(1,{get=function()return {IsValid=valid,LinkedEngineIndex=0,SkeletalMeshComponent=engineMesh} end})
 end},
 IsA=function(_,s)assert(s=='/Script/War.AirVehicle');return plane end}
pc.Pawn=actor
''')
lua.globals().api=lua.execute(p.read_text(),name='@'+p.as_posix())
lua.execute('''plane=false;api.prepare(world,pc,actor);assert(calls==0 and assists==0 and audio==0)
plane=true;api.prepare(world,pc,actor);assert(calls==1 and mouse==1 and cameraInput==1 and assists==1 and audio==1 and mesh.tick and linked)
mesh.tick=false;assert(timer()==false and audioTicks==1 and mesh.tick)
pc.Pawn=nil;assert(timer()==true and faded and engine.EngineLoop==nil)
api.prepare(world,pc,actor);assert(calls==1 and assists==1 and audio==1)
pc.Pawn=actor;status=-1;assert(not pcall(api.prepare,world,pc,actor));assert(calls==2 and assists==1 and audio==1)
status=1;mouseStatus=-1;assert(not pcall(api.prepare,world,pc,actor));assert(mouse==2 and assists==1 and audio==1)
mouseStatus=1;cameraStatus=-1;assert(not pcall(api.prepare,world,pc,actor));assert(cameraInput==2 and assists==1 and audio==1)
''')
lua.execute('''status=1;mouseStatus=1;cameraStatus=1
-- Build 26986104: one EngineLoop on the AirVehicle, none on AirEngine entries.
pc.Pawn=actor;faded=false;engine=setmetatable({},{__index=function(_,k)error('no property '..k)end})
actor.EngineLoop=sound;api.prepare(world,pc,actor);assert(timer()==false)
pc.Pawn=nil;assert(timer()==true and faded and actor.EngineLoop==nil)
''')
print('PASS: aircraft entry initializes controls, engine audio and animation, then fades audio on exit')



