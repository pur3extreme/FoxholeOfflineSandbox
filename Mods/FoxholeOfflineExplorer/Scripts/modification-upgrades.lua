local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local api=_G.FoxholeModificationUpgrades or {frames={}}
_G.FoxholeModificationUpgrades=api
local function valid(o) return o and o:IsValid() end
local function context(pc)
    local engine=FindFirstOf('GameEngine')
    local world=valid(engine) and valid(engine.GameViewport) and engine.GameViewport.World
    if valid(world) and not valid(world.NetDriver) and valid(world.AuthorityGameMode)
        and world.AuthorityGameMode:IsA('/Script/War.SimGameMode') and valid(pc)
        and pc:IsLocalController() and pc:HasAuthority() and pc.Role==3 then return world end
end
function api.prepare(world,pc,actor,log)
    local current=context(pc)
    assert(valid(current) and valid(world) and current:GetAddress()==world:GetAddress(),'Modification upgrades require standalone authority')
    assert(valid(actor) and actor:IsA('/Script/War.BuildableStructure'),'Invalid modification target')
    local eligibility=assert(package.loadlib(directory..'foxhole-world-v20-r4.dll','prepare_upgrade_eligibility'))
    assert(valid(pc.Pawn) and eligibility(world:GetAddress(),pc:GetAddress(),pc.Pawn:GetAddress())==1,'Standalone upgrade eligibility unavailable')
    local clear=assert(package.loadlib(directory..'foxhole-world-v20-r4.dll','prepare_modifications'))
    local count=clear(actor:GetAddress())
    assert(type(count)=='number','Native modification costs unavailable')
    -- The native request check (exe 0xa49ce0 -> 0xa6ca60) fails with HUD code 30
    -- whenever the tier quantity is above zero, which also demands the equipped
    -- large item (pipe, cmats) for those resources. Clear the target's tier
    -- costs in the pre-hook too, so every menu path that sends the request works.
    local function clearTarget(target)
        if valid(target) and target:IsA('/Script/War.BuildableStructure') then clear(target:GetAddress()) end
    end
    if api.installed and not api.costHook then
        -- Running sessions keep their earlier completion hook; add only the cost pre-hook.
        RegisterHook('/Script/War.SimCharacter:ServerModifyStructure',function(ctx,activity,slotArg)
            local character=ctx:get()
            if not context(character.Controller) or (_G.FoxholeBuildingSaves or {}).busy then return end
            local slot=slotArg:get()
            if valid(slot) then clearTarget(slot:GetOwner()) end
        end)
        api.costHook=true
    end
    if not api.installed then
        local apply=assert(package.loadlib(directory..'foxhole-world-v20-r4.dll','apply_modification'))
        RegisterHook('/Script/War.SimCharacter:ServerModifyStructure',function(ctx,activity,slotArg,typeArg,maskArg)
            local character=ctx:get();local key=character:GetAddress()
            local stack=api.frames[key] or {};api.frames[key]=stack
            local frame={};stack[#stack+1]=frame
            local controller=character.Controller
            local current=context(controller)
            local slot=slotArg:get()
            if not current or (_G.FoxholeBuildingSaves or {}).busy or not valid(slot) then return end
            local target=slot:GetOwner()
            if not valid(target) or not target:IsA('/Script/War.BuildableStructure') then return end
            clearTarget(target)
            frame.pc=controller;frame.actor=target;frame.slot=slot;frame.kind=typeArg:get()
        end,function(ctx)
            local key=ctx:get():GetAddress();local stack=api.frames[key]
            if not stack or #stack==0 then return end
            local frame=table.remove(stack);if #stack==0 then api.frames[key]=nil end
            if not frame.pc or not context(frame.pc) or not valid(frame.actor) or not valid(frame.slot) then return end
            local ok,err=pcall(function()
                assert(apply(frame.actor:GetAddress(),frame.slot:GetAddress(),frame.kind)==1,'Native modification failed')
                local costs=_G.FoxholeBuildCosts
                if costs then costs.refresh((_G.FoxholeBuildingSaves or {}).entries or {}) end
                log('Applied immediate local modification '..tostring(frame.kind)..' to '..frame.actor:GetFullName()..'; mask='..tostring(frame.actor.ModificationMask))
            end)
            if not ok then log('Local modification failed: '..tostring(err)) end
        end)
        api.installed=true;api.costHook=true
    end
    log('Standalone modification material costs removed from '..count..' tiers')
end
return api
