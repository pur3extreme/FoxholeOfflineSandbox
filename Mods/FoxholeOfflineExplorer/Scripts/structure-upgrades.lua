local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local state=_G.FoxholeStructureUpgrades or {frames={},screen=0}
_G.FoxholeStructureUpgrades=state
local function valid(o) return o and o:IsValid() end
local function context(pc)
    local engine=state.engine
                if not valid(engine) then engine=FindFirstOf('GameEngine');state.engine=engine end
    local world=valid(engine) and valid(engine.GameViewport) and engine.GameViewport.World
    if not valid(world) or valid(world.NetDriver) or not valid(world.AuthorityGameMode)
        or not world.AuthorityGameMode:IsA('/Script/War.SimGameMode') then return end
    if not valid(pc) or not pc:IsLocalController() or not pc:HasAuthority() or pc.Role~=3 then return end
    return world
end
local function defaultFor(code)
    for _,entry in pairs((_G.FoxholeBuildSandbox or {}).saved or {}) do
        local o=entry.object
        if valid(o) and o.CodeName:ToString()==code then return o end
    end
end
return function(log)
    if state.installed then return state end
    local selectTarget=assert(package.loadlib(directory..'foxhole-world-v20.dll','select_upgrade_target'))
    local clock=assert(package.loadlib(directory..'foxhole-world-v20.dll','clock_ms'))
    local native=dofile(directory..'native-controls.lua')()
    local saves=dofile(directory..'building-saves.lua'); saves.install(log)
    local screen
    StaticFindObject('/Script/War.ESimScreen'):ForEachName(function(name,value)
        if name:ToString()=='ESimScreen::StructureUpgrade' then screen=value end
    end)
    assert(screen,'Native structure upgrade screen unavailable')
    RegisterHook('/Script/War.SimPlayerController:ClientGotoScreen',function(ctx,value)
        if context(ctx:get()) then
            state.screen=value:get()
            state.screenEvent=true
            if state.screen==19 then state.buildMenuOpen=true elseif state.screen==0 then state.buildMenuOpen=false end
        end
    end)
    local function hook(name,hasRotation)
        RegisterHook('/Script/War.SimPlayerController:'..name,function(ctx,target,code,rotation)
            local pc=ctx:get(); local key=pc:GetAddress(); local frames=state.frames[key] or {}; state.frames[key]=frames
            local frame={}; frames[#frames+1]=frame
            local world=context(pc); local actor=target:get()
            if not world or saves.busy or not valid(actor) then return end
            assert(actor:IsA('/Script/War.BuildableStructure'),'Upgrade target must be a buildable structure')
            local selected=code:get():ToString(); local cdo=defaultFor(selected)
            assert(valid(cdo),'Upgrade default unavailable: '..selected)
            local p,r=actor:K2_GetActorLocation(),actor:K2_GetActorRotation()
            if hasRotation then r=rotation:get() end
            frame.world=world; frame.actor=actor; frame.cdo=cdo; frame.code=selected
            frame.position={X=p.X,Y=p.Y,Z=p.Z}; frame.rotation={Pitch=r.Pitch,Yaw=r.Yaw,Roll=r.Roll}
            local scale=actor:GetActorScale3D()
            frame.scale={X=scale.X,Y=scale.Y,Z=scale.Z}; frame.team=actor.TeamId
            frame.shape=dofile(directory..'connector-shape.lua').capture(actor.ConnectorConfiguration)
        end,function(ctx)
            local pc=ctx:get();local key=pc:GetAddress();local frames=state.frames[key]
            if not frames or #frames==0 then return end
            local frame=table.remove(frames); if #frames==0 then state.frames[key]=nil end
            if not frame.world or not context(pc) then return end
            local ok,err=pcall(function()
                local replacement=dofile(directory..'structure-create.lua')(frame.world,pc,frame.cdo,FName(frame.code),frame.position,frame.rotation,false,log,frame.shape)
                replacement.TeamId=frame.team
                replacement:SetActorScale3D(frame.scale)
                saves.replace(frame.world,frame.actor,replacement,frame.cdo)
                if valid(frame.actor) then frame.actor:K2_DestroyActor() end
                pc:ClientGotoScreen(0)
                log('Upgraded local structure to '..frame.code..'; creation order retained')
            end)
            if not ok then
                if type(err)=='function' then local _,detail=pcall(err);err=detail end
                log('Local upgrade failed: '..tostring(err))
            end
        end)
    end
    hook('ServerUpgradeTargetStructure',true)
    hook('ServerUpgradeStaticTargetStructure',false)
    state.refreshInput=function()
        state.poll=dofile(directory..'structure-upgrade-input.lua')(state,context,log)
        state.inputRevision=20
    end
    state.refreshInput()
    state.installed=true
    log('Structure upgrades ready: Q enters/exits vehicles; E interacts with a building outside the build menu and placement mode')
    return state
end
