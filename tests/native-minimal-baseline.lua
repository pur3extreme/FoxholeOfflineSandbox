-- Single local travel request. No game hooks, menu calls, or post-travel probe.
local requested, attempts = false, 0
local function valid(o) return o ~= nil and o:IsValid() end
print('[NativeIsolation] Minimal traveler loaded; no build menu or diagnostic hooks.\n')
LoopAsync(2000, function()
    if requested then return true end
    attempts = attempts + 1
    if attempts > 180 then print('[NativeIsolation] Timeout\n'); return true end
    ExecuteInGameThread(function()
        if requested then return end
        local ok, err = pcall(function()
            local engine = FindFirstOf('GameEngine')
            if not valid(engine) or not valid(engine.GameViewport) then return end
            local world = engine.GameViewport.World
            if not valid(world) then return end
            if valid(world.NetDriver) then requested=true; error('Network world refused') end
            local statics = StaticFindObject('/Script/Engine.Default__GameplayStatics')
            if not valid(statics) or not valid(statics:GetPlayerController(world,0)) then return end
            requested = true
            print('[NativeIsolation] Requesting local SimGameMode; no further diagnostic calls will run.\n')
            statics:OpenLevel(world, FName('/Game/Maps/Master/DeadlandsHex'), true, 'game=/Script/War.SimGameMode')
        end)
        if not ok then print('[NativeIsolation] ' .. tostring(err) .. '\n') end
    end)
    return false
end)
