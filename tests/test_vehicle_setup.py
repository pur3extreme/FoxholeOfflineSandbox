from pathlib import Path
from lupa import LuaRuntime
r=Path(__file__).resolve().parents[1];p=r/'Mods/FoxholeOfflineExplorer/Scripts/vehicle-setup.lua'
l=LuaRuntime();l.globals().setup=l.execute(p.read_text(),name='@'+p.as_posix())
l.execute(r'''
local function obj(n) return {IsValid=function() return true end,GetAddress=function() return n end} end
local function name(s) return {ToString=function() return s end} end
local function wrapped(o) return {get=function() return o end} end
local shell=obj(101);shell.CodeName=name('BattleTankAmmo')
local bullet=obj(102);bullet.CodeName=name('MGAmmo')
for _,o in ipairs({shell,bullet}) do o.IsA=function() return true end;o.GetFullName=function() return 'Default__Pickup' end end
local cannon=obj(10);cannon.IsA=function() return true end
cannon.MultiAmmo={CompatibleAmmoNames={ForEach=function(_,cb) cb(1,wrapped(name('BattleTankAmmo'))) end}}
local hmg=obj(11);hmg.IsA=function() return false end;hmg.AmmoName=name('MGAmmo')
local function seat(i,m)
 local cls=obj(20+i);cls.GetCDO=function() return m end
 return wrapped({Index=i,MountComponent=cls})
end
local seats={seat(2,hmg),seat(1,cannon),seat(3,hmg),wrapped({Index=0})}
local actor=obj(3);actor.IsA=function(_,class) return class~='/Script/War.AirVehicle' end;actor.HasAuthority=function() return true end
actor.K2_GetComponentsByClass=function() return seats end
actor.ItemHolder=obj(30);actor.ItemHolder.NextHolderId=1
actor.ItemHolderItems={{},{},{},GetArrayNum=function() return 3 end}
actor.OnRep_ItemHolderItems=function() notified=(notified or 0)+1 end
local movement=obj(4);movement.IsA=function() return true end
actor.GetMovementComponent=function() return movement end
StaticFindObject=function() return obj(50) end
ForEachUObject=function(cb) scans=(scans or 0)+1;cb(shell);cb(bullet) end
package.loadlib=function(path,symbol)
 assert(symbol=='vehicle_movement' and path:find('vehicle%-v10.dll'))
 return function(a,m,init) assert(a==3 and m==4 and init==1);nativeCalls=(nativeCalls or 0)+1;return 1,0,1 end
end
dofile=function(path) assert(path:match('vehicle%-motion.lua$'));return {prepare=function() motionCalls=(motionCalls or 0)+1 end} end
local world=obj(1);world.AuthorityGameMode=obj(5);world.AuthorityGameMode.IsA=function() return true end
local pc=obj(2);pc.IsLocalController=function() return true end;pc.HasAuthority=function() return true end
local plan=setup.ammoPlan(actor);assert(table.concat(plan,',')=='BattleTankAmmo,MGAmmo,MGAmmo')
local aircraft=obj(9);aircraft.IsA=function(_,class)return class=='/Script/War.AirVehicle' end
aircraft.K2_GetComponentsByClass=function()return {} end
aircraft.WeaponConfigs={ForEach=function(_,cb)
 for i,code in ipairs({'AircraftAmmo','AircraftAmmo','None'}) do cb(i,wrapped({AmmoCodeName=name(code)})) end
end}
assert(table.concat(setup.ammoPlan(aircraft),',')=='AircraftAmmo')
setup.prepare(world,pc,actor,function() end)
assert(nativeCalls==1 and scans==1 and notified==1)
for i,code in ipairs(plan) do local slot=actor.ItemHolderItems[i];assert(slot.CodeName:ToString()==code and slot.StackSize==100 and slot.HolderId==i) end
actor.ItemHolderItems[1].StackSize=90
setup.prepare(world,pc,actor,function() end)
assert(nativeCalls==1 and notified==1 and motionCalls==2 and actor.ItemHolderItems[1].StackSize==90) -- No refills on re-entry.
world.NetDriver=obj(7);assert(not pcall(setup.prepare,world,pc,actor,function() end))
assert(nativeCalls==1 and scans==1)
''')
print('PASS: native movement initialization, sorted native-seat ammo types, safe stacks/IDs, one-time preparation and network refusal')
