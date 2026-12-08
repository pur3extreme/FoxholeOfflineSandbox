from pathlib import Path
from lupa import LuaRuntime

script = Path(__file__).resolve().parents[1] / 'Mods/FoxholeOfflineExplorer/Scripts/aircraft-weapons.lua'
lua = LuaRuntime()
lua.execute("""
local function object(address)
 return {IsValid=function()return true end,GetAddress=function()return address end}
end
world=object(1);pc=object(2);aircraft=object(3);pc.Pawn=aircraft
aircraft.IsA=function(_,class)return class=='/Script/War.AirVehicle' end
aircraft.DriverType=1
aircraft.WeaponConfigs={{FiringRate=0.25}}
rounds=10;time=0;repeats=0;keys={}
StaticFindObject=function()return {GetTimeSeconds=function(_,w)assert(w==world);return time end} end
dofile=function()return {down=function(key)return keys[key] end} end
LoopAsync=function(_,callback) tick=callback end
package.loadlib=function(_,name)
 assert(name=='aircraft_weapon')
 return function(w,p,a,mode)
  assert(w==1 and p==2 and a==3)
  if mode==5 then rounds=rounds-1;repeats=repeats+1 end
  return 1,1,rounds,10
 end
end
""")
lua.globals().weapons = lua.execute(script.read_text(), name='@' + script.as_posix())
lua.execute("""
weapons.prepare(world,pc,aircraft)
tick()
keys.Fire=true;rounds=9;tick()
time=0.20;tick();assert(repeats==0)
time=0.26;tick();assert(repeats==1 and rounds==8)
time=0.51;tick();assert(repeats==2)
keys.Fire=false;time=0.80;tick();assert(repeats==2)
keys.Fire=true;rounds=0;time=1.50;tick();assert(repeats==2)
pc.Pawn=nil;assert(tick()==true)
""")
print('PASS: pilot gun repeats at its configured cadence and stops on release, empty magazine, or exit')
