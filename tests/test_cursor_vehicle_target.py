from pathlib import Path
from lupa import LuaRuntime

root=Path(__file__).resolve().parents[1]
source=root/'Mods/FoxholeOfflineExplorer/Scripts/native-controls.lua'
lua=LuaRuntime()
lua.execute('''
local function actor(id,x,z,extent)
 return {IsValid=function() return true end,GetAddress=function() return id end,
  K2_GetActorLocation=function() return {X=x,Y=0,Z=z} end,box={x,0,z,extent,extent,extent}}
end
structure=actor(2,0,0,30);vehicle=actor(3,0,500,100)
actors={Structure={structure},BuildSite={},SimVehicle={vehicle}}
FindAllOf=function(class) return actors[class] end
pc={GetAddress=function() return 1 end}
rayValid=1;hits={2,1000}
package.loadlib=function(_,symbol)
 if symbol=='explorer_cursor_hits' then return function() return table.unpack(hits) end end
 if symbol=='cursor_ray' then return function() return rayValid,0,0,1000,0,0,-1 end end
 if symbol=='explorer_collision_bounds' then return function(id)
  for _,items in pairs(actors) do for _,a in ipairs(items) do if a:GetAddress()==id then return table.unpack(a.box) end end end
 end end
 return function() return 0 end
end
''')
lua.globals().controls=lua.execute(source.read_text(),name='@'+source.as_posix())()
lua.execute('''
assert(controls.actor(pc,true)==vehicle,'A structure hit behind a vehicle must not steal entry')
assert(controls.actor(pc,false)==structure,'Building-only selection must remain available')
structure.box[3]=800;hits={2,200}
assert(controls.actor(pc,true)==structure,'A nearer obstruction must take priority')
assert(controls.actor(pc,true,true)==vehicle,'Vehicle-only Q must ignore a runway/structure in front of the vehicle')
vehicle.bHidden=true
assert(controls.actor(pc,true,true)==nil,'Vehicle-only Q must not fall back to surrounding scenery or hidden vehicles')
vehicle.bHidden=false
structure.box[1]=1000
assert(controls.actor(pc,true)==vehicle,'An unrelated collision-channel hit must not override the cursor ray')
vehicle.box[1]=1000
assert(controls.actor(pc,true)==nil,'Empty cursor space must not select an unrelated hit')
structure.box={0,0,0,30,30,30};hits={2,1000}
local neighbour={IsValid=function() return true end,GetAddress=function() return 4 end,K2_GetActorLocation=function() return {X=0,Y=0,Z=500} end,box={0,0,500,400,400,400}}
actors.Structure={structure,neighbour}
assert(controls.actor(pc,true)==structure,'An overlapping neighbour box must not beat a real collision hit')
hits={}
assert(controls.actor(pc,true)==nil,'A building bounds box alone must not count as a cursor hit')
rayValid=0
assert(controls.actor(pc,true)==nil,'Missing cursor ray must not select a remote structure')
''')
print('PASS: nearest cursor target, vehicle/building occlusion, unrelated channel hits and empty-space refusal')
