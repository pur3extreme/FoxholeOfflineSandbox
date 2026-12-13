-- Per-instance native steering and vehicle animation; no Lua tick/polling.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local api=_G.FoxholeVehicleMotion or {prepared={}}
_G.FoxholeVehicleMotion=api
-- Revision 14 (v68) adds opt-in analog steering/throttle, toggled by the acontrol command.
if api.revision~=14 then api.prepared={};api.native=nil;api.revision=14 end
local function valid(o) return o and o:IsValid() end
function api.prepare(world,pc,actor,log)
 assert(valid(world) and not valid(world.NetDriver) and valid(world.AuthorityGameMode)
  and world.AuthorityGameMode:IsA('/Script/War.SimGameMode') and valid(pc) and pc:IsLocalController()
  and pc:HasAuthority() and valid(actor) and actor:HasAuthority() and actor:IsA('/Script/War.SimVehicle'),
  'Vehicle motion requires standalone authority')
 local movement=actor:GetMovementComponent()
 if not valid(movement) then return false end
 local simple=movement:GetClass():GetFullName()=='Class /Script/War.SimpleVehicleMovementComponent'
 if not simple and not movement:IsA('/Script/War.RWDVehicleMovementComponent') then return false end
 local previous=api.prepared[actor:GetAddress()]
 if previous and valid(previous.actor) and valid(previous.world) and previous.world:GetAddress()==world:GetAddress() then return true end
 if simple then
  local bicycle=actor:IsA('/Script/War.Bicycle')
  if bicycle and not valid(actor.Mesh) then return false end
  if not api.simpleMovement then
   api.simpleMovement=assert(package.loadlib(directory..'foxhole-vehicle-v62-r4.dll','vehicle_simple_movement'))
  end
  local status=api.simpleMovement(world:GetAddress(),actor:GetAddress(),movement:GetAddress())
  assert(status==1,'Native simple vehicle movement initialization rejected: '..tostring(status))
  -- The bicycle's native animation graph selects the occupied pose from the driver seat.
  if bicycle then actor.Mesh:SetComponentTickEnabled(true) end
  api.prepared[actor:GetAddress()]={actor=actor,world=world}
  log('Native simple vehicle movement initialized: '..actor:GetFullName())
  return true
 end
 local anim
 if actor:IsA('/Script/War.Mech') then
  if not valid(actor.Mesh) then return false end
  anim=actor.Mesh:GetAnimInstance()
  if not valid(anim) then return false end -- Retry at entry after mesh initialization.
  assert(anim:IsA('/Script/War.MechAnimInstance'),'Unexpected mech animation instance')
 end
 if not api.native then api.native=assert(package.loadlib(directory..'foxhole-vehicle-v68-r4.dll','vehicle_visual_motion')) end
 local status,animated=api.native(world:GetAddress(),actor:GetAddress(),movement:GetAddress(),valid(anim) and anim:GetAddress() or 0)
 assert(status==1,'Native steering/animation initialization rejected: '..tostring(status))
 api.prepared[actor:GetAddress()]={actor=actor,world=world}
 log('Local native steering/animation revision 14 initialized; mech animation='..tostring(animated==1)..'; actor='..actor:GetAddress()..'; movement='..movement:GetAddress()..'; anim='..(valid(anim) and anim:GetAddress() or 0))
 return true
end
return api
