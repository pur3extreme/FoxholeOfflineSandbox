from pathlib import Path
from lupa import LuaRuntime
root = Path(__file__).resolve().parents[1]
lua = LuaRuntime(unpack_returned_tuples=True)
source = root / 'Mods/FoxholeOfflineExplorer/Scripts/vehicle-placement.lua'
lua.globals().api = lua.execute(source.read_text(), name='@' + source.as_posix())
lua.execute("""
for _,code in ipairs({'Diesel','FacilityOil1','Oil'}) do
 local tank={GetStructAddress=function() return 200 end,RemainingFuel=0,FuelCapacity=250,FuelItemCodeName=code,bCanSiphon=true,bCanRefuelFromTanker=false}
 local notifications=0
 local actor={IsA=function() return false end,GetAddress=function() return 100 end,FuelTank=tank,OnRep_FuelTank=function(self,previous)
  assert(self.FuelTank.RemainingFuel==250)
  assert(previous.RemainingFuel==0 and previous.FuelCapacity==250)
  assert(previous.FuelItemCodeName==code and previous.bCanSiphon and not previous.bCanRefuelFromTanker)
  notifications=notifications+1
 end}
 api.fuelNative=function(actorAddress,tankAddress,fill)
  assert(actorAddress==100 and tankAddress==200 and fill==1)
  tank.RemainingFuel=tank.FuelCapacity;tank.packed=255;return 1
 end
 assert(api.fillFuel(actor))
 assert(tank.packed==255)
 assert(tank.FuelItemCodeName==code and notifications==1)
end
local failed={IsA=function() return false end,GetAddress=function() return 100 end,FuelTank={RemainingFuel=0,FuelCapacity=250,GetStructAddress=function() return 200 end}}
api.fuelNative=function() return -10 end
assert(not pcall(api.fillFuel,failed),'Unsupported native build must be refused')
assert(not api.fillFuel({FuelTank={FuelCapacity=100},IsA=function(_,class) return class=='/Script/War.Bicycle' end}))
assert(not api.fillFuel({}))
assert(not api.fillFuel({FuelTank={FuelCapacity=0}}))
assert(not api.fillFuel({FuelTank={FuelCapacity=-1}}))
""")
assert 'api.fillFuel(actor)' in source.read_text().split('function api.spawnAt(',1)[1]
print('Vehicle fuel initialization checks passed')

lua.execute("""
local poll
local down=true
local calls=0
LoopAsync=function(ms,callback) assert(ms==50);poll=callback end
ExecuteInGameThread=function(callback) callback() end
local press=api.singleInsertPress(function() calls=calls+1 end,function() return down end)
press();press();press();assert(calls==1,'Holding Insert must spawn once')
assert(not poll());press();assert(calls==1)
down=false;assert(poll())
down=true;press();assert(calls==2,'Releasing permits one more spawn')
""")
print('Insert press/release checks passed')
