-- Experimental standalone-only scoped recursion guard. Never enabled in normal play.
local frames = {}
local function valid(o) return o ~= nil and o:IsValid() end
RegisterHook('/Script/War.SimPlayerController:ClientAllowHammerToBuildAll', function(context)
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
    print('[BuildGuard] Nested build-unlock authority branch suppressed; role temporarily 1.\n')
end, function(context)
    local pc = context:get()
    local key = pc:GetAddress()
    local stack = frames[key]
    if not stack or #stack == 0 then return end
    local frame = table.remove(stack)
    if frame.role ~= nil then
        pc.Role = frame.role
        print('[BuildGuard] Controller role restored.\n')
    end
    if #stack == 0 then frames[key] = nil end
end)
print('[BuildGuard] Standalone build-unlock guard registered.\n')
