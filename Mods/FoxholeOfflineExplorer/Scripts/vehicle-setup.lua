-- One-time local vehicle preparation; no persistent polling.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local api=_G.FoxholeVehicleSetup or {prepared={}}
_G.FoxholeVehicleSetup=api
local function valid(o) return o and o:IsValid() end
local function pickupCatalog()
 if api.pickups then return api.pickups end
 local result={}
 ForEachUObject(function(o)
  if o:IsA('/Script/War.ItemPickup') and o:GetFullName():find('Default__',1,true) then
   local code=o.CodeName:ToString()
   if code~='None' then result[code]=o end
  end
 end)
 api.pickups=result
 return result
end
function api.ammoPlan(actor)
 local plan={}
 if actor:IsA('/Script/War.AirVehicle') then
  local added={}
  actor.WeaponConfigs:ForEach(function(_,entry)
   local code=entry:get().AmmoCodeName:ToString()
   if code~='None' and not added[code] then
    plan[#plan+1]=code
    added[code]=true
   end
  end)
 end
 local seats=actor:K2_GetComponentsByClass(StaticFindObject('/Script/War.VehicleSeatComponent'))
 local ordered={}
 for _,wrapped in ipairs(seats) do ordered[#ordered+1]=wrapped:get() end
 table.sort(ordered,function(a,b) return a.Index<b.Index end)
 for _,seat in ipairs(ordered) do
  local cls=seat.MountComponent
  if valid(cls) then
   local mount=cls:GetCDO()
   if mount:IsA('/Script/War.MultiAmmoVehicleMountComponent') then
    mount.MultiAmmo.CompatibleAmmoNames:ForEach(function(_,value)
     local code=value:get():ToString()
     if code~='None' then plan[#plan+1]=code end
    end)
   else
    local code=mount.AmmoName:ToString()
    if code~='None' then plan[#plan+1]=code end
   end
  end
 end
 return plan
end
function api.fillAmmo(actor,log)
 local plan=api.ammoPlan(actor)
 if #plan==0 then return 0 end
 local pickups=pickupCatalog();local slots=actor.ItemHolderItems
 local holder=actor.ItemHolder
 assert(valid(holder),'Vehicle ammo inventory unavailable')
 local count=0
 for i=1,slots:GetArrayNum() do
  local code=plan[(i-1)%#plan+1];local cdo=pickups[code]
  if not valid(cdo) then
   local stem='BP'..code..'Pickup'
   for _,folder in ipairs({'','TankAmmo/','Ammo/'}) do
    local cls=LoadAsset('/Game/Blueprints/ItemPickups/'..folder..stem..'.'..stem..'_C')
    if valid(cls) then cdo=cls:GetCDO();pickups[code]=cdo;break end
   end
  end
  assert(valid(cdo),'Ammo pickup unavailable: '..code)
  local item=slots[i]
  item.CodeName=cdo.CodeName;item.PickupCDO=cdo;item.StackSize=100
  item.HolderId=math.max(1,holder.NextHolderId);holder.NextHolderId=item.HolderId+1
  count=count+1
 end
 actor:OnRep_ItemHolderItems()
 log('Vehicle ammo inventory filled: '..count..' slots')
 return count
end
function api.prepare(world,pc,actor,log)
 assert(valid(world) and not valid(world.NetDriver) and valid(world.AuthorityGameMode)
  and world.AuthorityGameMode:IsA('/Script/War.SimGameMode') and valid(pc) and pc:IsLocalController()
  and pc:HasAuthority() and valid(actor) and actor:HasAuthority() and actor:IsA('/Script/War.SimVehicle'),
  'Vehicle preparation requires standalone authority')
 dofile(directory..'vehicle-motion.lua').prepare(world,pc,actor,log)
 local old=api.prepared[actor:GetAddress()]
 if old and valid(old.actor) and valid(old.world) and old.world:GetAddress()==world:GetAddress() then return end
 local movement=actor:GetMovementComponent()
 if valid(movement) and movement:IsA('/Script/War.RWDVehicleMovementComponent') then
  if not api.movement then api.movement=assert(package.loadlib(directory..'foxhole-vehicle-v10.dll','vehicle_movement')) end
  local status,before,after=api.movement(actor:GetAddress(),movement:GetAddress(),1)
  assert(status==1,'Native vehicle movement initialization rejected: '..tostring(status))
  log('Native vehicle movement initialized: engine multiplier '..before..' -> '..after)
 end
 api.fillAmmo(actor,log)
 api.prepared[actor:GetAddress()]={actor=actor,world=world}
end
return api
