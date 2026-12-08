from pathlib import Path
from lupa import LuaRuntime
s=(Path(__file__).resolve().parents[1]/'Mods/FoxholeOfflineExplorer/Scripts/main.lua').read_text()
body=s[s.index('local function loadMap('):s.index('local function controller(')]
l=LuaRuntime();l.execute(r"""
function valid(o) return o and o.IsValid and o:IsValid() end
function obj() return {IsValid=function() return true end} end
nativeTest=true;maps={{name='DeadlandsHex',path='/Game/Maps/Master/DeadlandsHex'}, {name='AcrithiaHex',path='/Game/Maps/Master/AcrithiaHex'}}
world=obj();world.AuthorityGameMode=obj();world.AuthorityGameMode.IsA=function() return true end
world.GetFName=function() return {ToString=function() return 'DeadLandsHex' end} end
logs={};log=function(s) logs[#logs+1]=s end
statics={OpenLevel=function(_,w,path,absolute,options) loads=(loads or 0)+1;target=path;assert(absolute and options=='game=/Script/War.SimGameMode') end,GetPlayerController=function() return {} end}
run=function(callback) callback(world,statics) end
FName=function(s) return s end
StaticFindObject=function() local o=obj();o.ExecuteConsoleCommand=function() end;return o end
regionRecovery={watch=function(w,map,callback) assert(w==world);watched=map.name;arrival=callback end}
FoxholeVehicleEntry={vehicle={},character={},pc={},world={}}
FoxholeVehicleWeapons={fireHeld=true,reloading={}}
FoxholeMapTeleport={pc={},arm=true}
""")
l.globals().loadMap=l.execute(body+'return loadMap')
l.execute(r"""
loadMap(1,true);assert(loads==nil and FoxholeVehicleEntry.character,'Same region must not destroy the current session')
loadMap(2,true);assert(loads==1 and target:find('AcrithiaHex') and watched=='AcrithiaHex')
assert(not FoxholeVehicleEntry.character and not FoxholeVehicleWeapons.fireHeld and not FoxholeMapTeleport.pc)
loadMap(1,true,true);assert(loads==2,'F9 must permit explicit reload')
FoxholeMapTeleport.arrive=function(w,s,x,y) assert(w==world and s==statics and x==123 and y==-456);arrived=true end
assert(FoxholeRegionTravel('ACRITHIAHEX',123,-456));assert(loads==3 and not arrived)
assert(arrival);arrival(world,statics);assert(arrived,'Destination is applied only after region recovery')
assert(not FoxholeRegionTravel('MissingHex',0,0));assert(loads==3)
FoxholeBuildingSaves={busy=true};assert(not pcall(loadMap,2,true));assert(loads==3)
""")
print('PASS: same-region protection, requested map/options, recovery registration, stale vehicle/map state cleanup, explicit reload and save/load guard')
