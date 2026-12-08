local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local hotkeys=dofile(directory..'hotkeys.lua')
local api=_G.FoxholeShipEngineControls or {}
_G.FoxholeShipEngineControls=api
local function valid(o) return o and o:IsValid() end

function api.toggle(side)
 local e=_G.FoxholeVehicleEntry
 if not e or not valid(e.world) or valid(e.world.NetDriver) or not valid(e.pc)
  or not e.pc:IsLocalController() or not e.pc:HasAuthority() or not valid(e.vehicle)
  or not e.vehicle:IsA('/Script/War.LargeShip') or not valid(e.character)
  or not valid(e.character.CurrentVehicle) or e.character.CurrentVehicle:GetAddress()~=e.vehicle:GetAddress() then return end
 local map=_G.FoxholeMapTeleport
 if map and map.isOpen and map.isOpen(e.pc) then return end
 if not api.native then
  api.native=assert(package.loadlib(directory..'foxhole-ship-engine-controls-v1-r3.dll','toggle_ship_engine'))
 end
 local state=api.native(e.world:GetAddress(),e.pc:GetAddress(),e.vehicle:GetAddress(),side)
 if state~=0 and state~=1 then return end
 local message=(side==0 and 'Left' or 'Right')..(state==1 and ' Reverse' or ' Forward')
 local text=StaticFindObject('/Script/Engine.Default__KismetTextLibrary'):Conv_StringToText(message)
 e.pc:Client_ShowHUDNotificationDuration(text,2)
 if e.log then e.log(message) end
end

function api.install()
 if api.installed then return end
 for side,action in ipairs({'ShipLeftEngine','ShipRightEngine'}) do
  hotkeys.bind(action,nil,function()
   ExecuteInGameThread(function() api.toggle(side-1) end)
  end)
 end
 api.installed=true
end
return api
