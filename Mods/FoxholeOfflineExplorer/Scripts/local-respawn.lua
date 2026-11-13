-- Complete the respawn after Foxhole's death callback unwinds.
local api=_G.FoxholeLocalRespawn or {}
_G.FoxholeLocalRespawn=api

local function valid(object)
    return object and object:IsValid()
end

local function standalone(world,pc)
    return valid(world) and not valid(world.NetDriver) and valid(world.AuthorityGameMode)
        and world.AuthorityGameMode:IsA('/Script/War.SimGameMode')
        and valid(pc) and pc:IsLocalController() and pc:HasAuthority()
end

local function needsPawn(pc)
    local pawn=pc.Pawn
    return not valid(pawn) or (pawn:IsA('/Script/War.SimCharacter') and pawn.Health<=0)
end

function api.verify(world,statics,pc,recover)
    local ticket={}
    api.verification=ticket
    local attempts=0
    local replacement
    LoopAsync(500,function()
        local engine=FindFirstOf('GameEngine')
        local current=valid(engine) and valid(engine.GameViewport) and engine.GameViewport.World
        if api.verification~=ticket or api.pending or not standalone(current,pc) or not valid(world)
            or current:GetAddress()~=world:GetAddress() then return true end
        local controller=statics:GetPlayerController(current,0)
        if not valid(controller) or controller:GetAddress()~=pc:GetAddress() then return true end
        attempts=attempts+1
        -- Foxhole can still unpossess the replacement when the old death timer expires.
        if needsPawn(pc) then
            if valid(replacement) and not valid(replacement.Controller) then
                replacement:K2_DestroyActor()
            end
            replacement=nil
            local ok,err=pcall(recover,current,statics,pc)
            if not ok then api.log('Local respawn retry failed: '..tostring(err)) end
        elseif not replacement and pc.Pawn:IsA('/Script/War.SimCharacter') then
            replacement=pc.Pawn
        end
        return attempts>=16
    end)
end

function api.install(recover,log)
    api.recover=recover
    api.log=log
    if api.installed then return end
    RegisterHook('/Script/War.SimPlayerController:ClientStartRespawnTimer', function() end, function(context)
        local pc=context:get()
        local engine=FindFirstOf('GameEngine')
        local world=valid(engine) and valid(engine.GameViewport) and engine.GameViewport.World
        if api.pending or not standalone(world,pc) then return end
        api.pending=true
        -- The native death timer releases possession about four seconds after death.
        LoopAsync(4500,function()
            api.pending=false
            local current=valid(engine) and valid(engine.GameViewport) and engine.GameViewport.World
            if not standalone(current,pc) or not valid(world) or current:GetAddress()~=world:GetAddress() then return true end
            local statics=StaticFindObject('/Script/Engine.Default__GameplayStatics')
            local controller=statics:GetPlayerController(current,0)
            if not valid(controller) or controller:GetAddress()~=pc:GetAddress() then return true end
            if not needsPawn(pc) then return true end
            local ok,err=pcall(api.recover,current,statics,pc)
            if not ok then api.log('Local respawn failed: '..tostring(err)) end
            api.verify(current,statics,pc,api.recover)
            return true
        end)
    end)
    api.installed=true
end

return api
