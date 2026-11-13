-- Delete only objects tracked as sandbox placements; region scenery is immutable.
local function valid(o)return o and o:IsValid()end
return function(pc,native)
 local engine=FindFirstOf('GameEngine')
 local world=valid(engine) and valid(engine.GameViewport) and engine.GameViewport.World
 if not valid(world) or valid(world.NetDriver) or not valid(world.AuthorityGameMode)
  or not world.AuthorityGameMode:IsA('/Script/War.SimGameMode') or not valid(pc)
  or not pc:IsLocalController() or not pc:HasAuthority() or pc.Role~=3 then return end
 local saves=_G.FoxholeBuildingSaves or {}
 local placements=(_G.FoxholeVehiclePlacement or {}).spawned or {}
 local entry=_G.FoxholeVehicleEntry or {}
 local function vehicleAllowed(a)
  local tracked=placements[a:GetAddress()]
  if not tracked or not valid(tracked.actor) or not valid(tracked.world)
   or tracked.world:GetAddress()~=world:GetAddress() then return false end
  if valid(pc.Pawn) and pc.Pawn:GetAddress()==a:GetAddress() then return false end
  if valid(entry.character) and valid(entry.character.CurrentVehicle)
   and entry.character.CurrentVehicle:GetAddress()==a:GetAddress() then return false end
  return true
 end
 local vehicle=native.actor(pc,true,true,vehicleAllowed)
 if valid(vehicle) then return vehicle end
 local allowed={}
 if valid(saves.world) and saves.world:GetAddress()==world:GetAddress() then
  for _,row in ipairs(saves.entries or {}) do
   if not row.protected and valid(row.actor) and not row.actor:IsA('/Script/War.AircraftRunway') then
    allowed[row.actor:GetAddress()]=true
   end
  end
 end
 return native.actor(pc,false,false,function(a)return allowed[a:GetAddress()]==true end)
end
