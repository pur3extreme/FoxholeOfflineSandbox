from pathlib import Path
from lupa import LuaRuntime
s=Path(__file__).resolve().parents[1]/'Mods/FoxholeOfflineExplorer/Scripts/rail-coupling.lua';l=LuaRuntime()
l.execute(r"""
function obj(id)return{IsValid=function()return true end,GetAddress=function()return id end}end
function car(id,x)
 local a=obj(id);a.HasAuthority=function()return true end;a.IsA=function()return true end;a.TrackGauge=1;a.TrainInfo={}
 a.K2_GetActorLocation=function()return{X=x,Y=0,Z=0}end
 local function endAt(offset)local c=obj(id+offset);c.K2_GetComponentLocation=function()return{X=x+offset,Y=0,Z=0}end;return c end
 a.FrontCoupler=endAt(100);a.RearCoupler=endAt(-100);return a
end
world=obj(1);pc=obj(2);first=car(10,0);second=car(20,205);cars={first,second}
FoxholeVehiclePlacement={context=function()return world,pc end}
dofile=function(path)
 if path:find('hotkeys.lua',1,true)then return{bind=function()end}end
 if path:find('native-controls.lua',1,true)then return function()return{actor=function()return first end}end end
 return function()return{call=function(fn,...)return fn(...)end}end
end
package.loadlib=function(_,name)
 if name=='cursor_ray'then return function()return 1,100,0,1000,0,0,-1 end end
 assert(name=='rail_couple');return function(w,a,b,mode)assert(w==1 and a==10 and b==20);operation=mode;calls=(calls or 0)+1;return 0 end
end
FindAllOf=function()return cars end
""")
l.globals().coupling=l.execute(s.read_text(),name='@'+s.as_posix())
l.execute(r"""
coupling.log=function()end;coupling.toggle();assert(operation==0 and calls==1)
first.TrainInfo.Front=second;coupling.toggle();assert(operation==1 and calls==2)
second.TrackGauge=0;assert(not pcall(coupling.toggle)and calls==2)
second.TrackGauge=1;cars={first};assert(not pcall(coupling.toggle)and calls==2)
""")
print('PASS: adjacent native coupling/decoupling selection, track gauge checks and safe rejection without a neighboring car')
