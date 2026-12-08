from pathlib import Path
from lupa import LuaRuntime
root=Path(__file__).resolve().parents[1]
lua=LuaRuntime(unpack_returned_tuples=True)
lua.execute(r"""
_G={};opened=false;created=0;visible={};timers={};projectCalls=0
local id=0
function object()
 id=id+1;local a={id=id,Health=80}
 a.IsValid=function() return not a.dead end;a.GetAddress=function() return a.id end
 a.K2_GetActorLocation=function() return {X=100,Y=200,Z=90} end
 a.RemoveFromParent=function() a.removed=true end
 a.SetVisibility=function(_,v) a.visibility=v end
 a.SetPositionInViewport=function(_,p,dpi) a.position=p;assert(dpi==true) end
 for _,n in ipairs({'SetOwningPlayer','SetBrushFromTexture','SetColorAndOpacity','AddToViewport','SetAlignmentInViewport','SetDesiredSizeInViewport'}) do a[n]=function() end end
 return a
end
world=object();world.NetDriver=object();world.NetDriver.dead=true;pc=object();pc.GetHUD=function() return object() end
StaticConstructObject=function() created=created+1;return object() end
StaticFindObject=function() return object() end
LoadAsset=function(path) assert(path:find('MapIcons/Intel/W%-dot%-act'));return object() end
LoopAsync=function(_,fn) timers[#timers+1]=fn end
package.loadlib=function(_,name)
 if name=='explorer_map_open' then return function() return opened and 1 or 0 end end
 if name=='zombie_map_project' then return function(_,_,_,x,y) projectCalls=projectCalls+1;return 1,x+10,y+20 end end
 error(name)
end
dofile=function() return function() return {call=function(fn,...) return fn(...) end} end end
""")
api=lua.execute((root/'Mods/FoxholeOfflineExplorer/Scripts/zombie-map.lua').read_text(encoding='utf8'),name='@'+(root/'Mods/FoxholeOfflineExplorer/Scripts/zombie-map.lua').as_posix())
lua.globals().map=api
lua.execute(r"""
local a=object();local b=object();local entries={{actor=a},{actor=b}}
map.update(world,pc,entries);assert(created==0 and projectCalls==0,'Closed map must not create or project icons')
opened=true;map.update(world,pc,entries);assert(#map.markers==2 and created==6)
assert(map.markers[1].widget.position.X==110 and map.markers[1].widget.position.Y==220)
map.update(world,pc,entries);assert(created==6,'Reuse widgets rather than reallocating on update')
a.Health=0;map.update(world,pc,entries);assert(map.markers[2].widget.visibility==2,'Dead units must lose markers')
opened=false;map.update(world,pc,entries);assert(map.markers[1].widget.visibility==2)
opened=true;map.update(world,pc,entries);assert(map.markers[1].widget.visibility==3)
local old=map.markers[1].widget;world.NetDriver.dead=false;map.update(world,pc,entries)
assert(#map.markers==0 and old.removed,'Never display standalone wave intel in a network world')
""")
print('PASS: closed-map idle, projected positions, widget reuse, death cleanup, reopen, and network-world guard')

lua.execute(r"""
local before=#timers
map.install(function()end);assert(#timers==before,'Installing zombie controls must not start background map polling')
local searched=0;FindFirstOf=function()searched=searched+1;error('Inactive zombie mode searched the world')end
FoxholeZombieWaves={active=false}
map.start(function()end);local first=timers[#timers];assert(first() and searched==0,'Inactive mode must terminate before any engine lookup')
assert(not map.timer)
map.start(function()end);local stale=timers[#timers];map.stop();assert(stale() and searched==0,'Pausing must invalidate the pending marker callback')
map.start(function()end);assert(map.timer and #timers==before+3,'Resuming must create a fresh timer')
map.stop()
""")
print('PASS: no inactive background timer, no inactive world queries, pause cancellation and resume')
