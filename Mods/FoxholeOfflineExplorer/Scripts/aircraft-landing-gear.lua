local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local hotkeys=dofile(directory..'hotkeys.lua')
local api=_G.FoxholeAircraftLandingGear or {}
_G.FoxholeAircraftLandingGear=api

local function valid(object)
    return object and object:IsValid()
end

local function pilotedAircraft()
    local entry=_G.FoxholeVehicleEntry
    if not entry then return end
    local world,pc,aircraft=entry.world,entry.pc,entry.vehicle
    if not valid(world) or valid(world.NetDriver) or not valid(pc) or not pc:IsLocalController()
        or not pc:HasAuthority() or not valid(aircraft) or not aircraft:IsA('/Script/War.AirVehicle')
        or not valid(pc.Pawn) or pc.Pawn:GetAddress()~=aircraft:GetAddress() then return end
    return aircraft
end

function api.toggle()
    local aircraft=pilotedAircraft()
    if not aircraft or not aircraft.bHasRetractableLandingGear then return end

    -- The native wheel solver and animation both read EAirLandingGearState.
    local raised,lowering,lowered,raising=0,1,2,3
    local state=aircraft.LandingGearState
    if state==raised or state==raising then
        aircraft.LandingGearState=lowered
        aircraft.bCruiseMode=false
    elseif state==lowered or state==lowering then
        aircraft.LandingGearState=raised
        aircraft.bCruiseMode=true
    end
end

function api.install()
    if api.installed then return end
    hotkeys.bind('AircraftLandingGear',0x46,function() api.toggle() end)
    api.installed=true
end

return api
