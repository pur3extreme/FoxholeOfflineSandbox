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
-- The native ServerUpgradeTargetStructure still runs after our pre-hook. It
-- replaces the target with an upgrade StructureBuildSite/BaseBuildSite that
-- remembers BaseStructureClassToRespawn, so leaving that site behind brings the
-- old tier back (immediately, or when the site expires). Remove it together with
-- any respawned old-tier actor once the finished local replacement exists.
local function addresses(kind)
    local found={}
    for _,o in ipairs(FindAllOf(kind) or {}) do if valid(o) then found[o:GetAddress()]=true end end
    return found
end
local function near(o,p,radius)
    local ok,l=pcall(function() return o:K2_GetActorLocation() end)
    if not ok or not l then return false end
    local dx,dy,dz=l.X-p.X,l.Y-p.Y,l.Z-p.Z
    return dx*dx+dy*dy+dz*dz<=radius*radius
end
local function neutralizeSite(site)
    for _,field in ipairs({'bIsUpgrade','bIsBaseUpgrade'}) do pcall(function() if site[field]==true then site[field]=false end end) end
    pcall(function() site.BaseStructureClassToRespawn=nil end)
end
local function removeLeftovers(frame,replacement,log)
    local saves=_G.FoxholeBuildingSaves
    local keep=valid(replacement) and replacement:GetAddress()
    local removed=0
    for _,site in ipairs(FindAllOf('BuildSite') or {}) do
        if valid(site) and site:GetAddress()~=keep then
            local fresh=frame.sites and not frame.sites[site:GetAddress()]
            local upgrade=false
            pcall(function() upgrade=site.bIsUpgrade==true or site.bIsBaseUpgrade==true end)
            if (fresh and near(site,frame.position,500)) or (upgrade and near(site,frame.position,50)) then
                neutralizeSite(site)
                if saves and saves.forget then pcall(saves.forget,site) end
                site:K2_DestroyActor(); removed=removed+1
            end
        end
    end
    if frame.oldClass and frame.oldClass~=frame.newClass then
        for _,o in ipairs(FindAllOf('BuildableStructure') or {}) do
            if valid(o) and o:GetAddress()~=keep and o:GetClass():GetAddress()==frame.oldClass
                and near(o,frame.position,50) then
                if saves and saves.forget then pcall(saves.forget,o) end
                o:K2_DestroyActor(); removed=removed+1
            end
        end
    end
    if removed>0 then log('Removed '..removed..' leftover native upgrade actor(s) at '..frame.code..' upgrade') end
    return removed
end
state.removeLeftovers=removeLeftovers
local function describe(err)
    local helper=_G.FoxholeDescribeError
    if helper then return helper(err) end
    return tostring(err)
end
return function(log)
    if state.installed then return state end
    local selectTarget=assert(package.loadlib(directory..'foxhole-world-v20-r4.dll','select_upgrade_target'))
    local clock=assert(package.loadlib(directory..'foxhole-world-v20-r4.dll','clock_ms'))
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
            frame.oldClass=actor:GetClass():GetAddress(); frame.newClass=cdo:GetClass():GetAddress()
            frame.sites=addresses('BuildSite')
        end,function(ctx)
            local pc=ctx:get();local key=pc:GetAddress();local frames=state.frames[key]
            if not frames or #frames==0 then return end
            local frame=table.remove(frames); if #frames==0 then state.frames[key]=nil end
            if not frame.world or not context(pc) then return end
            local stage='create replacement'
            local ok,err=xpcall(function()
                local replacement=dofile(directory..'structure-create.lua')(frame.world,pc,frame.cdo,FName(frame.code),frame.position,frame.rotation,false,log,frame.shape)
                -- Retire the old tier first, so a later failure cannot leave both standing.
                stage='update save entry'
                saves.replace(frame.world,frame.actor,replacement,frame.cdo)
                stage='remove old tier'
                if valid(frame.actor) then frame.actor:K2_DestroyActor() end
                removeLeftovers(frame,replacement,log)
                stage='copy team and scale'
                local copied,copyErr=pcall(function()
                    replacement.TeamId=frame.team
                    replacement:SetActorScale3D(frame.scale)
                end)
                if not copied then log('Upgrade team/scale copy failed: '..describe(copyErr)) end
                stage='schedule leftover checks'
                -- A destroyed upgrade site can respawn its base structure a tick later.
                local checks=0
                LoopAsync(250,function()
                    checks=checks+1
                    ExecuteInGameThread(function()
                        if context(pc) then pcall(removeLeftovers,frame,replacement,log) end
                    end)
                    return checks>=4
                end)
                pc:ClientGotoScreen(0)
                log('Upgraded local structure to '..frame.code..'; creation order retained')
            end,function(e) return stage..': '..describe(e)..'\n'..debug.traceback() end)
            if not ok then log('Local upgrade failed at '..tostring(err)) end
        end)
    end
    hook('ServerUpgradeTargetStructure',true)
    hook('ServerUpgradeStaticTargetStructure',false)
    state.refreshInput=function()
        state.poll=dofile(directory..'structure-upgrade-input.lua')(state,context,log)
        state.inputRevision=21
    end
    state.refreshInput()
    state.installed=true
    log('Structure upgrades ready: Q enters/exits vehicles; E interacts with a building outside the build menu and placement mode')
    return state
end
