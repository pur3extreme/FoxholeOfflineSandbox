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
 -- Caches are keyed by address. A deleted vehicle's memory is reused by the next
 -- spawn, which then looked "already prepared" and never got its steering hook
 -- (wheels stayed straight). The object's full name tells the two apart.
 local address,name=actor:GetAddress(),actor:GetFullName()
 local old=api.prepared[address]
 -- Entries from before names were recorded can't be told apart: re-hook their
 -- steering (harmless if already hooked) but keep their inventory as it is.
 local legacy=old and old.name==nil
 if old and old.name~=name then
  api.prepared[address]=nil;old=nil
  local motion=_G.FoxholeVehicleMotion
  if motion and motion.prepared then motion.prepared[address]=nil end
 end
 dofile(directory..'vehicle-motion.lua').prepare(world,pc,actor,log)
 -- Many ground vehicles spawn with their mesh tick off, so the anim blueprint
 -- never updates: front wheels never steer or roll (TurnAngle/Speed stay 0).
 -- keepSurfaceCurrent re-enables it while aboard, since entering switches it off.
 local mesh=actor.Mesh
 local ground=actor:GetMovementComponent()
 if valid(mesh) and valid(ground) and ground:IsA('/Script/War.RWDVehicleMovementComponent')
  and not mesh:IsComponentTickEnabled() then mesh:SetComponentTickEnabled(true) end
 if old and valid(old.actor) and valid(old.world) and old.world:GetAddress()==world:GetAddress() then return end
 local movement=actor:GetMovementComponent()
 if valid(movement) and movement:IsA('/Script/War.RWDVehicleMovementComponent') then
  if not api.movement then api.movement=assert(package.loadlib(directory..'foxhole-vehicle-v10-r5.dll','vehicle_movement')) end
  local status,before,after=api.movement(actor:GetAddress(),movement:GetAddress(),1)
  assert(status==1,'Native vehicle movement initialization rejected: '..tostring(status))
  log('Native vehicle movement initialized: engine multiplier '..before..' -> '..after)
 end
 if not legacy then api.fillAmmo(actor,log) end
 api.prepared[address]={actor=actor,world=world,name=name}
end
-- The movement component caches the vehicle's surface speed rates (actor+930..938
-- -> movement+700..708). A client refreshes that cache when the server replicates
-- new rates; offline nothing does, so a truck could keep the off-road limit it had
-- when first prepared even on a road. Refresh it while someone is aboard.
function api.keepSurfaceCurrent(world,actor,pawn)
 local movement=valid(actor) and actor:GetMovementComponent()
 if not valid(movement) or not movement:IsA('/Script/War.RWDVehicleMovementComponent') then return end
 if not api.movement then api.movement=assert(package.loadlib(directory..'foxhole-vehicle-v10-r5.dll','vehicle_movement')) end
 local token={};api.surfaceToken=token
 local function refresh()
  if api.surfaceToken~=token or not valid(world) or valid(world.NetDriver) or not valid(actor) or not valid(pawn)
   or not valid(pawn.CurrentVehicle) or pawn.CurrentVehicle:GetAddress()~=actor:GetAddress() then
   if api.surfaceToken==token then api.surfaceToken=nil end
   return true
  end
  -- Seat changes switch the mesh tick back off; keep the wheel animation running.
  local mesh=actor.Mesh
  if valid(mesh) and not mesh:IsComponentTickEnabled() then mesh:SetComponentTickEnabled(true) end
  return api.movement(actor:GetAddress(),movement:GetAddress(),1)~=1
 end
 if refresh() then return end
 LoopAsync(250,refresh)
end
return api
