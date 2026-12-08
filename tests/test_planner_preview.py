from pathlib import Path
from lupa import LuaRuntime
root=Path(__file__).resolve().parents[1]/'Mods/FoxholeOfflineExplorer/Scripts'
lua=LuaRuntime(unpack_returned_tuples=True)
lua.execute(r"""
local realDofile=dofile
dofile=function(p)
 if p:find('hotkeys.lua',1,true)then return{down=function(name)local vk={Cancel=27,Fire=1,PreviewRotateStep=2,PreviewRotateLeft=81,PreviewRotateRight=69,PreviewRaise=221,PreviewLower=219,ValidateLayout=16};return keys[vk[name]]==true end}end
 if p:find('game%-thread%-context') then return function() return {call=function(fn,...) return fn(...) end} end end
 return realDofile(p)
end
now=1000;keys={}
package.loadlib=function(_,symbol)
 if symbol=='footprint_check' then return function() return (validationReject or geometryReject) and 1 or 0 end end
 if symbol=='validate_layout' then return function() return validationReject and 1 or 0,79,0,0,0,0,0,0,0 end end
 if symbol=='layout_input' then return function(enabled) scrollCaptured=enabled==1;wheelUnits=0;return 1 end end
 if symbol=='layout_wheel' then return function()local delta=wheelUnits or 0;wheelUnits=0;return delta end end
 if symbol=='clock_ms' then return function() return now end end
 if symbol=='explorer_key_down' then return function(k) return keys[k] and 1 or 0 end end
 if symbol=='cursor_ray' then return function() return 1,100,rayY or 200,1000,0,0,-1 end end
 if symbol=='ground_height' then return function() return 1,10 end end
 error(symbol)
end
local function live(t) t=t or {};t.IsValid=function(self) return not self.dead end;t.GetAddress=function() return 123 end;return t end
world=live{AuthorityGameMode=live{IsA=function() return true end}}
pc=live{HasAuthority=function() return true end,IsLocalController=function() return true end,bShowMouseCursor=true,
 Pawn=live{IsA=function() return true end,K2_GetActorLocation=function() return {X=0,Y=0,Z=100} end}}
engine=live{GameViewport=live{World=world}}
FindFirstOf=function() return engine end
StaticFindObject=function(path) return live{path=path,CreateDynamicMaterialInstance=function() return live{SetVectorParameterValue=function(_,name,color) assert(name:ToString()=='Color' and color.R==1 and color.G==0);redMaterial=true end} end} end
LoadAsset=function(path) return live{path=path,IsA=function(_,class) return class==(path:find('SK_') and '/Script/Engine.SkeletalMesh' or '/Script/Engine.StaticMesh') end} end
FName=function(s) return {ToString=function() return s end,GetComparisonIndex=function() return 7 end} end
spawned={}
world.SpawnActor=function(_,class,p,r)
 assert(class.path=='/Script/Engine.StaticMeshActor' or class.path=='/Script/Engine.SkeletalMeshActor','Ghost must never spawn real gameplay structures')
 local mesh=live{K2_SetRelativeLocation=function()end,K2_SetRelativeRotation=function()end,SetMobility=function() end,SetStaticMesh=function() end,SetSkeletalMesh=function() skeletalLoaded=true end,GetNumMaterials=function() return 1 end,SetMaterial=function(self,slot,material) self.material=material end}
 local actor=live{StaticMeshComponent=mesh,SkeletalMeshComponent=mesh,RootComponent=mesh,SetActorEnableCollision=function(_,v) assert(v==false) end,
 SetActorScale3D=function() end,SetActorRelativeScale3D=function()end,K2_AttachToComponent=function(self,parent)self.attached=parent end,K2_SetActorLocation=function(self,p) self.position=p end,
 K2_SetActorRotation=function(self,r) self.rotation=r end,K2_DestroyActor=function(self) self.dead=true end}
 spawned[#spawned+1]=actor;return actor
end
LoopAsync=function(_,fn) poll=fn end
FoxholeBuildingSaves={nextOrder=10}
""")
lua.globals().preview=lua.execute((root/'planner-preview.lua').read_text(),name='@'+(root/'planner-preview.lua').as_posix())
lua.globals().planner=lua.execute((root/'planner-layout.lua').read_text(),name='@'+(root/'planner-layout.lua').as_posix())
lua.execute(r"""
local rows=planner.decode({version='1.0.5',entities={{key='storagebox',x=0,y=0}}})
preview.start(rows,world,pc,function() end,function(rows) confirmed=rows end,function() canceled=true end)
poll();assert(preview.ready and #preview.actors==3 and not confirmed)
assert(scrollCaptured,'Layout must own wheel input while previewing')
wheelUnits=240;now=1050;poll();assert(preview.height==100 and preview.origin.Z==110,'Accumulated wheel events raise the layout')
wheelUnits=-60;now=1060;poll();assert(preview.height==75,'High-resolution wheel input must retain partial notches')
now=1070;poll();assert(preview.height==75,'Each scroll event must be consumed once')
local root=preview.root
keys[0x45]=true;now=1170;poll();assert(preview.yaw==6,'E rotates the layout')
keys[0x45]=nil;now=1200;poll()
keys[0x02]=true;now=1300;poll();assert(preview.yaw==6,'Right click alone must not rotate')
rayY=300;now=1350;poll();assert(preview.yaw==90 and preview.origin.Y==200,'Right drag rotates around a fixed pivot')
rayY=nil
keys[0x02]=nil;keys[0x01]=true;now=1400;poll()
assert(confirmed and #confirmed==1 and confirmed[1].order==11 and confirmed[1].rotation.Yaw==90)
assert(not scrollCaptured,'Cancel/confirm must release scrolling back to the camera')
assert(confirmed[1].position.Z==85,'Placed layout must use its visible ghost height')
assert(not preview.active and root.dead and spawned[2].dead,'Confirmation must clean every visual actor before real placement')
assert(poll()==true,'Idle preview polling must stop')
keys={};confirmed=nil;canceled=false
preview.start(rows,world,pc,function() end,function() error('Canceled preview must not place') end,function() canceled=true end)
poll();keys[0x1b]=true;poll();assert(canceled and not preview.active)
keys={}
local motor=planner.decode({version='1.0.5',entities={{key='light_vehicle_assembly_station_motor_pool',x=0,y=0}}})
preview.start(motor,world,pc,function() end,function() end,function() end)
for i=1,20 do poll() end
assert(skeletalLoaded,'Motor Pool ghost must include its skeletal main mesh')
preview.clear()
keys={};confirmed=nil;validationReject=false;geometryReject=true;now=2000
preview.start(rows,world,pc,function() end,function(r) confirmed=r end,function() end)
poll();keys[0x10]=true;now=2010;poll()
assert(preview.validation.complete and preview.validation.invalid==1,'Server success with Unknown status must still reject a physical overlap immediately')
local visual=preview.visualRows[1][1].component
assert(visual.material==preview.invalidMaterial,'Invalid row mesh must actually receive the red material')
keys[0x01]=true;now=2020;poll();assert(not confirmed,'Invalid Shift validation must block confirmation')
keys[0x01]=nil;now=2200;poll();assert(redMaterial and preview.validation.complete and preview.validation.invalid==1)
keys[0x01]=true;now=2210;poll();assert(not confirmed and preview.active,'Invalid Shift placement must retain the ghost')
keys[0x10]=nil;keys[0x01]=nil;now=2220;poll();assert(not preview.validation and visual.material==preview.material,'Releasing Shift must restore original ghost materials')
keys[0x01]=true;now=2230;poll();assert(confirmed,'Releasing Shift must restore unrestricted placement')
keys={};confirmed=nil;validationReject=false;geometryReject=false;now=2400
preview.start(rows,world,pc,function() end,function(r) confirmed=r end,function() end)
poll();keys[0x10]=true;now=2410;poll();now=2600;poll()
assert(preview.validation.complete and preview.validation.invalid==0)
keys[0x01]=true;now=2610;poll();assert(confirmed,'Valid Shift placement must commit')
for _,actor in ipairs(spawned) do assert(actor.dead,'Cancel must remove every preview mesh') end
""")
print('PASS: visual-only ghost meshes, collision disabled, polled translation/rotation, confirmation order, cancel cleanup and stopped idle timer')

lua.execute(r"""
keys={};local vehicle={kind='vehicle',code='TruckC',class=previewClass,order=1,blueprint=false,plannerKey='truckc',position={X=0,Y=0,Z=200},rotation={Pitch=0,Yaw=30,Roll=0},scale={X=1,Y=1,Z=1}}
preview.start({vehicle},world,pc,function()end,function()end,function(message)error(message)end)
for i=1,30 do now=now+16;preview.tick()end
assert(preview.ready and #preview.actors>1,'Vehicle ghost meshes must be constructed')
local handles=0;for _ in pairs(preview.handles)do handles=handles+1 end
assert(handles>=3,'Vehicle mesh hierarchy must retain parent component handles')
preview.clear()
""")
print('PASS: vehicle group ghosts build their mesh hierarchy and retain native socket parents')
