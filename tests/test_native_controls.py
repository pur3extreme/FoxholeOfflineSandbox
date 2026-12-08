from pathlib import Path
from lupa import LuaRuntime
root=Path(__file__).resolve().parents[1]/'Mods/FoxholeOfflineExplorer/Scripts'
lua=LuaRuntime()
lua.execute('''
local held=0
function valid() return true end
pc={GetAddress=function() return 1 end}
local function actor(address,x,y)
 return {IsValid=valid,GetAddress=function() return address end,K2_GetActorLocation=function() return {X=x,Y=y,Z=0} end}
end
near=actor(10,100,0);far=actor(20,200,0);miss=actor(30,100,100)
FindAllOf=function(class) if class=='Structure' then return {far,miss,near} else return {} end end
package.loadlib=function(path,symbol)
 if symbol=='trace_actor' then return function() return 0 end end
 if symbol=='blueprint_key' then return function() return held end end
 if symbol=='cursor_ray' then return function() return 1,0,0,0,1,0,0 end end
 if symbol=='actor_bounds' then return function(address) local x=address==20 and 200 or 100;return x,address==30 and 100 or 0,0,10,10,10 end end
end
''')
module=lua.execute((root/'native-controls.lua').read_text(),name='@'+(root/'native-controls.lua').as_posix())
lua.globals().controls=module()
lua.execute('assert(controls.actor(pc)==near); near.bHidden=true; assert(controls.actor(pc)==far); far.bHidden=true; assert(controls.actor(pc)==nil)')
print('PASS: nearest cursor-ray bounds selection, hidden actors excluded, empty-ground miss')
