from pathlib import Path
from lupa import LuaRuntime
p=Path(__file__).resolve().parents[1]/'Mods/FoxholeOfflineExplorer/Scripts/vehicle-spawn.lua'
l=LuaRuntime();l.execute('''events={};fail=false;destroyed=false;dofile=function(path)if path:find('game%-thread%-context')then return function()return {call=function(f,...)return f(...)end}end end;assert(path:find('aircraft%-parts.lua$'));return {prepare=function(a)assert(a==actor);assembled=true end}end
world={GetAddress=function() return 1 end};pc={Pawn={TeamId=2}};cls={GetAddress=function()return 3 end}
actor={GetFullName=function()return "TestVehicle" end,RootComponent={IsValid=function()return true end},IsA=function()return plane~=false end,GetAddress=function()return 4 end,IsValid=function()return true end,TeamId=0,K2_DestroyActor=function()destroyed=true end}
FindAllOf=function(s)assert(s=='SimVehicle');return {actor}end
package.loadlib=function(_,symbol)
 if symbol=='spawn_deferred' then return function(w,c,x,y,z,p,a,r,owner)assert(w==1 and c==3 and x==10 and y==20 and z==30 and a==90 and owner==0);events[#events+1]='spawn';return 4 end end
 assert(symbol=='finish_connector');return function(a,x,y,z,p,yaw,r)assert(actor.TeamId==2 and a==4 and yaw==90);events[#events+1]='finish';return fail and 0 or 1 end
end
''');l.globals().api=l.execute(p.read_text(),name='@'+p.as_posix())
l.execute('''local p={X=10,Y=20,Z=30};local r={Pitch=0,Yaw=90,Roll=0}
assert(api.spawn(world,pc,cls,p,r)==actor);assert(events[1]=='spawn' and events[2]=='finish' and not destroyed and assembled)
assembled=false;plane=false;assert(api.spawn(world,pc,cls,p,r)==actor and not assembled,'Ground vehicle must finish construction without aircraft parts');fail=true;assert(not pcall(api.spawn,world,pc,cls,p,r));assert(destroyed)
''');print('PASS: aircraft construction finishes with team/transform; failed construction removes actor')

