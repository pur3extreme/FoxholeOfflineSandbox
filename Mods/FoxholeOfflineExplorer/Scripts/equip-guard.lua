-- Standalone native equipment RPC recursion guard. The first request is unchanged.
local frames = {}
local function valid(o) return o ~= nil and o:IsValid() end
RegisterHook('/Script/War.SimCharacter:ServerChangeItemEquipState', function(context)
    local pawn = context:get()
    local key = pawn:GetAddress()
    local stack = frames[key] or {}
    frames[key] = stack
    local frame = {}
    stack[#stack+1] = frame
    if #stack < 2 then return end
    local engine = FindFirstOf('GameEngine')
    if not valid(engine) or not valid(engine.GameViewport) then return end
    local world = engine.GameViewport.World
    if not valid(world) or valid(world.NetDriver) then return end
    if not valid(world.AuthorityGameMode) or not world.AuthorityGameMode:IsA('/Script/War.SimGameMode') then return end
    if not pawn:IsA('/Script/War.PlayerCharacter') or pawn.Role ~= 3 then return end
    local pc = pawn.Controller
    if not valid(pc) or not pc:IsLocalController() or not pc:HasAuthority() then return end
    if not valid(pc.Pawn) or pc.Pawn:GetAddress() ~= key then return end
    frame.role = pawn.Role
    pawn.Role = 1
    print('[EquipGuard] Nested equipment authority branch suppressed; character role temporarily 1.\n')
end, function(context)
    local pawn = context:get()
    local key = pawn:GetAddress()
    local stack = frames[key]
    if not stack or #stack == 0 then return end
    local frame = table.remove(stack)
    if frame.role ~= nil then
        pawn.Role = frame.role
        print('[EquipGuard] Character role restored.\n')
    end
    if #stack == 0 then frames[key] = nil end
end)
print('[EquipGuard] Standalone nested-call guard registered.\n')
