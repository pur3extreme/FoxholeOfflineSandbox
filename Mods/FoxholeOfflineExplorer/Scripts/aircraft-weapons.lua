local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local hotkeys=dofile(directory..'hotkeys.lua')
local api=_G.FoxholeAircraftWeapons or {}
_G.FoxholeAircraftWeapons=api
api.native=nil

local function valid(object)
 return object and object:IsValid()
end

local function isPilot(world,pc,aircraft)
 return valid(world) and not valid(world.NetDriver) and valid(pc) and valid(aircraft)
  and valid(pc.Pawn) and pc.Pawn:GetAddress()==aircraft:GetAddress()
  and aircraft:IsA('/Script/War.AirVehicle')
end

local function native(world,pc,aircraft,mode)
 if not api.native then
  api.native=assert(package.loadlib(directory..'foxhole-aircraft-weapons-v3.dll','aircraft_weapon'))
 end
 return api.native(world:GetAddress(),pc:GetAddress(),aircraft:GetAddress(),mode)
end

function api.dropPilotBomb()
 local entry=_G.FoxholeVehicleEntry
 if not entry or not isPilot(entry.world,entry.pc,entry.vehicle) then return false end
 local aircraft=entry.vehicle
 local mount
 for _,ref in ipairs(aircraft:K2_GetComponentsByClass(StaticFindObject('/Script/War.VehicleSeatComponent'))) do
  local seat=ref:get()
  if valid(seat) and valid(seat.MountComponent) then
   local candidate=seat.MountComponent:GetCDO()
   if valid(candidate) and candidate:IsA('/Script/War.AirBomberMountComponent') then
    mount=candidate
    break
   end
  end
 end
 if not mount then return false end
 if valid(entry.character) and entry.pc:IsLocalController() and entry.pc:HasAuthority()
  and not (_G.FoxholeBuildingSaves or {}).busy and not (_G.FoxholeMapTeleport or {}).pc then
  if not dofile(directory..'player-projectiles.lua').dropVehicleBomb(entry,mount) then
   entry.log('Could not release the native bomb projectile')
  end
 end
 return true
end

function api.prepare(world,pc,aircraft)
 if not isPilot(world,pc,aircraft) or aircraft.DriverType~=1 then return end
 local ticket={}
 api.aim=ticket
 local wasAiming=false
 local lastWeapon,lastRounds,nextShot
 local statics=StaticFindObject('/Script/Engine.Default__GameplayStatics')
 LoopAsync(33,function()
  if api.aim~=ticket or not isPilot(world,pc,aircraft) then return true end
  local aiming=hotkeys.down('CameraLook')
  local mode=aiming and 3 or (wasAiming and 4 or 0)
  local status,index,rounds=native(world,pc,aircraft,mode)
  wasAiming=aiming
  local firing=hotkeys.down('Fire') and not (_G.FoxholeBuildingSaves or {}).busy
   and not (_G.FoxholeMapTeleport or {}).pc
  if status==1 and firing and rounds>0 then
   local interval=aircraft.WeaponConfigs[index].FiringRate
   if interval>0 then
    local now=statics:GetTimeSeconds(world)
    -- Let the normal input path supply the first shot, then cover missed repeats.
    if not nextShot or lastWeapon~=index or (lastRounds and rounds<lastRounds) then
     nextShot=now+interval
    elseif now>=nextShot then
     local fired,_,remaining=native(world,pc,aircraft,5)
     if fired==1 then rounds=remaining end
     nextShot=now+interval
    end
   end
  else
   nextShot=nil
  end
  lastWeapon,lastRounds=index,rounds
  return false
 end)
end

function api.reload()
 local entry=_G.FoxholeVehicleEntry
 if not entry or not isPilot(entry.world,entry.pc,entry.vehicle) then return nil end
 local aircraft=entry.vehicle
 if aircraft.DriverType~=1 or not aircraft.bAllowReloadAsDriver or (_G.FoxholeBuildingSaves or {}).busy
  or (_G.FoxholeMapTeleport or {}).pc then return false end
 local status,index,rounds,capacity=native(entry.world,entry.pc,aircraft,1)
 if status~=1 or rounds>=capacity then return false end
 local config=aircraft.WeaponConfigs[index]
 local ammo=config.AmmoCodeName:ToString()
 local items=aircraft.ItemHolderItems
 for i=1,items:GetArrayNum() do
  local reserve=items[i]
  if reserve.StackSize>0 and reserve.CodeName:ToString()==ammo and valid(reserve.PickupCDO) then
   local result,_,loaded=native(entry.world,entry.pc,aircraft,2)
   if result==1 and loaded>rounds then
    reserve.StackSize=reserve.StackSize-1
    aircraft:OnRep_ItemHolderItems()
    entry.log('Aircraft weapon reloaded: '..loaded..' rounds')
    return true
   end
   return false
  end
 end
 entry.log('No aircraft ammunition for '..ammo)
 return false
end

return api
