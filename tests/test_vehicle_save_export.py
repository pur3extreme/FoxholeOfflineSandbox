from pathlib import Path
import json
from lupa import LuaRuntime
root=Path(__file__).resolve().parents[1];s=root/'Mods/FoxholeOfflineExplorer/Scripts';l=LuaRuntime(unpack_returned_tuples=True)
l.globals().planner=l.execute((s/'planner-layout.lua').read_text(),name='@'+(s/'planner-layout.lua').as_posix())
l.globals().vehicles=l.execute((s/'vehicle-saves.lua').read_text(),name='@'+(s/'vehicle-saves.lua').as_posix())
l.execute(r"""
local function row(code,order,x)
 return{kind='vehicle',order=order,code=code,class=vehicles.byCode[code].class,blueprint=false,
 position={X=x,Y=200,Z=250},rotation={Pitch=0,Yaw=37,Roll=0},scale={X=1,Y=1,Z=1},groundOffset=200,fuel=12,team=1,health=99}
end
local a,b,c=row('SmallTrainEngine',7,100),row('SmallTrainLiquid',10,400),row('Mech',12,700)
a.rail=true;b.rail=true;a.links={10};b.links={7}
local doc=planner.encode({map='World Test',buildings={a,b,c}})
assert(#doc.entities==3 and doc.entities[1].key=='smalltrainengine')
assert(doc.entities[3].type=='text'and doc.entities[3].label and doc.entities[3].foxholeExplorer.code=='Mech')
local decoded,skipped=planner.decode(doc);assert(#decoded==3 and skipped==0)
for i,r in ipairs(decoded)do assert(r.kind=='vehicle'and r.rotation.Yaw==37 and r.fuel==12 and r.health==99 and r.team==1)end
assert(decoded[1].links[1]==10 and decoded[2].links[1]==7)
local placed=planner.transform(decoded,{X=1000,Y=2000,Z=0},90,50)
assert(placed[1].order==51 and placed[2].order==52 and placed[1].links[1]==52 and placed[2].links[1]==51)
assert(placed[3].position.Z==200,'Vehicle-only exports must retain ground clearance')
local native=planner.decodeNative({format='FoxholeOfflineExplorer.Buildings',version=2,buildings={a,b,c}})
assert(native[1].position.Z==200)
local fresh=planner.decode({version='1.0.5',entities={{key='smalltrainengine',x=0,y=0,rotation=0}}})
assert(fresh[1].kind=='vehicle'and fresh[1].rail==true,'Planner trains must bind to rails on import')
local bad=row('TruckC',1,0);bad.class='/Game/Unknown.Unknown_C';assert(not pcall(vehicles.validate,bad))
bad=row('TruckC',1,0);bad.fuel=-1;assert(not pcall(vehicles.validate,bad))
""")
# Exercise actual mixed snapshots with a vehicle CDO that has no structure CodeName.
l.execute(r"""
local original=dofile
dofile=function(path)
 if path:find('structure-create.lua',1,true)then return function()error('Not used in snapshot')end end
 if path:find('connector-shape.lua',1,true)then return{capture=function()end}end
 if path:find('building-inventory.lua',1,true)then return{capture=function()end,validate=function()end}end
 return original(path)
end
local function valid()return true end
world={IsValid=valid,GetAddress=function()return 1 end,GetFullName=function()return'World Test'end}
local nextId=100
function actor(code,vehicle)
 nextId=nextId+1;local id=nextId
 local class={IsValid=valid,GetFullName=function()return'BlueprintGeneratedClass '..(vehicle and vehicles.byCode[code].class or '/Game/Test.'..code..'_C')end}
 local cdo={IsValid=valid,GetClass=function()return class end};class.GetCDO=function()return cdo end
 if not vehicle then cdo.CodeName={ToString=function()return code end}end
 local a={IsValid=valid,GetAddress=function()return id end,GetClass=function()return class end,
 IsA=function(_,name)return vehicle and name=='/Script/War.SimVehicle'end,
 K2_GetActorLocation=function()return{X=id,Y=0,Z=200}end,K2_GetActorRotation=function()return{Pitch=0,Yaw=45,Roll=0}end,
 GetActorScale3D=function()return{X=1,Y=1,Z=1}end}
 return a,cdo
end
first,firstCDO=actor('StorageBox',false);truck,truckCDO=actor('TruckC',true);last,lastCDO=actor('StorageBox',false)
FoxholeVehiclePlacement={spawned={[truck:GetAddress()]={actor=truck,world=world}}}
""")
l.globals().saves=l.execute((s/'building-saves.lua').read_text(),name='@'+(s/'building-saves.lua').as_posix())
l.execute(r"""
saves.record(world,first,firstCDO,false)
saves.redoStack={{}}
saves.recordVehicle(world,truck,vehicles.byCode.TruckC)
assert(#saves.undoStack==2 and saves.undoStack[2][2] and #saves.redoStack==0,'Placing a vehicle records one action and clears redo')
saves.recordVehicle(world,truck,vehicles.byCode.TruckC)
assert(#saves.undoStack==2,'Tracking the same vehicle twice adds no action')
saves.record(world,last,lastCDO,false)
local snapshot=saves.snapshot(world)
assert(snapshot.version==2 and #snapshot.buildings==3)
assert(snapshot.buildings[1].order==1 and snapshot.buildings[2].order==2 and snapshot.buildings[2].kind=='vehicle'and snapshot.buildings[3].order==3)
saves.validate(snapshot,world)
snapshot.buildings[2].links={999};assert(not pcall(saves.validate,snapshot,world));snapshot.buildings[2].links=nil
saves.forget(truck);assert(#saves.entries==2 and FoxholeVehiclePlacement.spawned[truck:GetAddress()]==nil)
local count=#saves.undoStack
FoxholeVehiclePlacement.spawned[truck:GetAddress()]={actor=truck,world=world}
assert(#saves.snapshot(world).buildings==3 and #saves.undoStack==count,'Adopting an existing vehicle must not create an undo action')
local restored=actor('TruckC',true)
saves.recordVehicle(world,restored,vehicles.byCode.TruckC,saves.nextOrder+1)
assert(#saves.undoStack==count,'Restoring a vehicle with a saved order must not create an undo action')
""")
print('PASS: mixed building/vehicle creation order, vehicle-only ground clearance, Planner vehicles and fallback markers, train connection rebasing, class/fuel validation and deletion tracking')

# Restoring train car origins must use the model-aware solver, not placement's
# center-on-track approximation (which rejects a tanker at the end of a rail).
l.execute(r"""
local oldDofile=dofile;local restored,bound=0,0
dofile=function(path)
 if path:find('vehicle-rail.lua',1,true)then return{
  context=function()return{}end,
  snap=function()error('The old midpoint solver would reject the saved tanker')end,
  restoreSnap=function(_,point,yaw)restored=restored+1;assert(point.X==400 and yaw==37);return{front=1,rear=1}end,
  bind=function(_,_,a,snap)bound=bound+1;assert(a==last and snap.front==1)end}
 end
 return oldDofile(path)
end
last.SetActorHiddenInGame=function(_,hidden)assert(hidden==false);restoredVisible=true end
local localPC={Pawn={IsValid=function()return true end,IsA=function(_,name)return name=='/Script/War.PlayerCharacter'end}}
vehicles.finish(world,localPC,{{kind='vehicle',rail=true,code='SmallTrainLiquid',order=10,position={X=400,Y=200,Z=250},rotation={Yaw=37}}},{{order=10,actor=last}})
assert(localPC.Pawn.bDisablePlayerFogOfWar==true,'Sandbox imports must disable native player fog hiding distant vehicles')
assert(restored==1 and bound==1 and restoredVisible,'Rail completion must restore visibility after native initialization')
dofile=oldDofile
""")
print('PASS: saved train origins use model-aware rail restoration before coupling')

# An off-track train must not erase an otherwise valid imported layout.
l.execute(r"""
local oldDofile=dofile;local warned=false
local binds=0
dofile=function(path)
 if path:find('vehicle-rail.lua',1,true)then return{
  context=function()return{}end,restoreSnap=function()return nil end,
  bind=function()binds=binds+1 end}end
 return oldDofile(path)
end
vehicles.finish(world,{},{{kind='vehicle',rail=true,code='TrainEngine',order=10,position={X=0,Y=0,Z=0},rotation={Yaw=0}}},{{order=10,actor=last}},function(message)warned=message:find('kept unbound',1,true)~=nil end)
assert(warned and binds==0,'Missing track must retain the train without binding or rolling back')
dofile=oldDofile
""")
print('PASS: off-track train is retained with a warning instead of aborting the layout')
