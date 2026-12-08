from pathlib import Path
from lupa import LuaRuntime
root=Path(__file__).resolve().parents[1]/'Mods/FoxholeOfflineExplorer/Scripts'
lua=LuaRuntime(unpack_returned_tuples=True)
lua.globals().validator=lua.execute((root/'planner-validation.lua').read_text(encoding='utf-8-sig'),name='@'+(root/'planner-validation.lua').as_posix())
lua.execute('''
local function row(key,x,y,z,yaw)
 local layout=FoxholePlannerLayout;local m=layout.catalog.entries[key]
 return {plannerKey=key,code=m.code,position={X=x,Y=y,Z=z},rotation={Pitch=0,Yaw=yaw or 0,Roll=0},scale={X=1,Y=1,Z=1}}
end
local rows={row('foundation_2x2',0,0,0),row('foundation_2x2',1000,0,0),row('materials_factory',500,0,40),row('storagebox',5000,0,0)}
local checks,colors={},{}
local state=validator.new(rows,function(r) checks[#checks+1]=r;return r~=rows[2] end,function(i,v) colors[i]=v end)
state:step(1);assert(not state.complete and #checks==1)
state:step(8)
assert(state.complete and state.invalid==2 and #checks==3,'Two foundations and one ground building checked; supported facility inherits failure')
assert(colors[1] and colors[2]==false and colors[3]==false and colors[4])
local wire={code='PowerLine',position={X=0,Y=0,Z=0},rotation={Yaw=0},scale={X=1,Y=1,Z=1}}
local ignored=validator.new({wire},function() error('Power lines must never be validated') end,function(i,value) assert(value==true) end)
ignored:step(1);assert(ignored.complete and ignored.invalid==0 and ignored.results[1])
local reused=validator.new({wire},function() error('cached topology must also skip wires') end,function() end,ignored);reused:step(1);assert(reused.invalid==0)
assert(validator.native({},wire),'Native validation must skip power lines too')
local valid=validator.new(rows,function() return true end,function() end);valid:step(10);assert(valid.invalid==0)
local failed=validator.new({rows[4]},function() error('native unavailable') end,function() end);failed:step(1);assert(failed.invalid==1,'Errors must fail closed')
local raised=row('storagebox',0,0,500)
local high=validator.new({rows[1],raised},function() return true end,function() end);assert(not high.supports[2],'A building far above a deck must receive its own validation')
package.loadlib=function(_,symbol) assert(symbol=='validate_layout');return function(...) nativeArgs={...};return 0,79,0,0,0,0,0,0,0 end end
FName=function(s) return {GetComparisonIndex=function() return 44 end} end
local pc={GetAddress=function() return 55 end}
validator.physics=function() return true,0 end
assert(validator.native(pc,rows[4]));assert(nativeArgs[1]==55 and nativeArgs[2]==44 and nativeArgs[8]==-1)
rows[4].connector={SocketIndex=2,TargetLocation={X=20,Y=30,Z=40},TargetRotation={Pitch=0,Yaw=15,Roll=0},CustomData=3,Flags=1}
assert(validator.native(pc,rows[4]));assert(nativeArgs[8]==2 and nativeArgs[9]==20 and nativeArgs[13]==15)
validator.physics=function() return false,1 end
assert(not validator.native(pc,rows[4]),'Server success with Unknown status must never bypass a physical overlap')
local function object(address,fullname)
 return {IsValid=function()return true end,GetAddress=function()return address end,GetFullName=function()return fullname end}
end
local tiered=object(10,'PhysicalMaterial /Game/PhysicalMaterials/T1RoadPhys.T1RoadPhys')
local mapped=object(11,'PhysicalMaterial /Game/PhysicalMaterials/RoadPhys.RoadPhys')
local list={ForEach=function(_,visit)visit(1,{get=function()return tiered end})end}
local cdo=object(12)
cdo.NoBuildPhysicalMaterials=list;cdo.RoadCheckPhysMaterials=list
cdo.IsA=function()return track end
StaticFindObject=function(path)
 if path:find('RoadPhys',1,true) then return mapped end
 return {IsValid=function()return true end,GetCDO=function()return cdo end}
end
pc.Pawn=object(13)
local world,system,hit=object(14),object(15),object(16)
local f={x=0,y=0,hx=30,hy=30,yaw=0}
validator.materialBridge=function(_,_,_,_,x,y)if x==roadX then return 11 end;return 0 end
local foundation={code='TestFoundation',class='Fixture',position={X=0,Y=0,Z=0},rotation={Yaw=0}}
roadX=30
assert(not validator.surface(pc,foundation,system,world,hit,f,{X=1,Y=1}),'Road under footprint edge must block')
roadX=500
assert(validator.surface(pc,foundation,system,world,hit,f,{X=1,Y=1}),'Clear footprint must pass')
track=true
local rail={code='TestTrack',class='Fixture',position={X=0,Y=0,Z=0},rotation={Yaw=0},connector={TargetLocation={X=500,Y=0,Z=0}}}
assert(not validator.surface(pc,rail,system,world,hit,f,{X=1,Y=1}),'Road at far rail endpoint must block')
roadX=30
assert(validator.surface(pc,rail,system,world,hit,f,{X=1,Y=1}),'An interior sample must not replace the rail endpoint test')
''')
print('PASS: bounded world checks, foundation-first ordering, multi-foundation inherited failure, ground/height checks, fail-closed errors, owned native request and connector arguments')
