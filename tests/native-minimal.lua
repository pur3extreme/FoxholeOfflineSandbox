-- Experimental standalone-only scoped recursion guard. Never enabled in normal play.
local frames = {}
local function valid(o) return o ~= nil and o:IsValid() end
RegisterHook('/Script/War.SimPlayerController:ClientStartRespawnTimer', function(context)
    local pc = context:get()
    local key = pc:GetAddress()
    local stack = frames[key] or {}
    frames[key] = stack
    local frame = {}
    stack[#stack + 1] = frame
    if #stack < 2 then return end
    local engine = FindFirstOf('GameEngine')
    if not valid(engine) or not valid(engine.GameViewport) then return end
    local world = engine.GameViewport.World
    if not valid(world) or valid(world.NetDriver) then return end
    if not valid(world.AuthorityGameMode) or not world.AuthorityGameMode:IsA('/Script/War.SimGameMode') then return end
    if not pc:IsLocalController() or pc.Role ~= 3 then return end
    frame.role = pc.Role
    pc.Role = 1
    print('[RespawnGuard] Nested respawn authority branch suppressed; role temporarily 1.\n')
end, function(context)
    local pc = context:get()
    local key = pc:GetAddress()
    local stack = frames[key]
    if not stack or #stack == 0 then return end
    local frame = table.remove(stack)
    if frame.role ~= nil then
        pc.Role = frame.role
        print('[RespawnGuard] Controller role restored.\n')
    end
    if #stack == 0 then frames[key] = nil end
end)
print('[RespawnGuard] Experimental scoped guard registered.\n')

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

