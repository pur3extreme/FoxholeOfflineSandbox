from pathlib import Path
from lupa import LuaRuntime

source = Path(__file__).resolve().parents[1] / 'Mods/FoxholeOfflineExplorer/Scripts/ship-engine-controls.lua'
lua = LuaRuntime()
lua.execute("""
bindings={}
function dofile() return {bind=function(action,_,fn) bindings[action]=fn end} end
function ExecuteInGameThread(fn) fn() end
local function object(address)
 return {IsValid=function() return true end,GetAddress=function() return address end}
end
world=object(1);pc=object(2);ship=object(3);character=object(4)
pc.IsLocalController=pc.IsValid;pc.HasAuthority=pc.IsValid
ship.IsA=function(_,class) return class=='/Script/War.LargeShip' and not smallBoat end
pc.Client_ShowHUDNotificationDuration=function(_,text,seconds)
 assert(seconds==2);hints[#hints+1]=text
end
StaticFindObject=function() return {Conv_StringToText=function(_,text) return text end} end
character.CurrentVehicle=ship
FoxholeVehicleEntry={world=world,pc=pc,vehicle=ship,character=character}
FoxholeMapTeleport={isOpen=function() return mapOpen end}
hints={};directions={[0]=0,[1]=0};calls=0
package.loadlib=function(_,symbol)
 assert(symbol=='toggle_ship_engine')
 return function(w,p,v,side)
  assert(w==1 and p==2 and v==3)
  calls=calls+1
  if passenger then return -2 end
  directions[side]=1-directions[side]
  return directions[side]
 end
end
""")
lua.globals().controls = lua.execute(source.read_text(), name='@' + source.as_posix())
lua.execute("""
controls.install()
bindings.ShipLeftEngine()
assert(hints[1]=='Left Reverse' and directions[1]==0)
bindings.ShipRightEngine()
assert(hints[2]=='Right Reverse' and directions[0]==1)
bindings.ShipLeftEngine()
assert(hints[3]=='Left Forward' and directions[1]==1)
passenger=true;bindings.ShipRightEngine();passenger=false
assert(#hints==3 and directions[1]==1)
smallBoat=true;bindings.ShipLeftEngine();smallBoat=false
mapOpen=true;bindings.ShipLeftEngine();mapOpen=false
character.CurrentVehicle=nil;bindings.ShipLeftEngine()
assert(calls==4)
""")
print('PASS: independent ship engine toggles, timed native HUD hints, driver rejection, map and small boat guards')
