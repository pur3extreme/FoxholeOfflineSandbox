-- Keep native placement/validation; scope the native completion flag to each request.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local hotkeys=dofile(directory..'hotkeys.lua')
local state=_G.FoxholePlacement or {frames={},inputSaved={},started=false}
_G.FoxholePlacement=state
local function valid(o) return o~=nil and o:IsValid() end
local function same(a,b) return valid(a) and valid(b) and a:GetAddress()==b:GetAddress() end
local function localContext(pc)
    local engine=state.engine
    if not valid(engine) then engine=FindFirstOf('GameEngine'); state.engine=engine end
    if not valid(engine) or not valid(engine.GameViewport) then return end
    local world=engine.GameViewport.World
    if not valid(world) or valid(world.NetDriver) or not valid(world.AuthorityGameMode)
        or not world.AuthorityGameMode:IsA('/Script/War.SimGameMode') then return end
    if not valid(pc) or not pc:IsLocalController() or not pc:HasAuthority() or pc.Role~=3 then return end
    return world
end
local function captureSelection(controller,world,ghost)
    if not valid(ghost) or not valid(ghost.CDO) then return end
    local angle=ghost:K2_GetActorRotation()
    return {controller=controller,world=world,ghost=ghost,code=ghost.CDO.CodeName:ToString(),
        rotation={Pitch=angle.Pitch,Yaw=angle.Yaw,Roll=angle.Roll}}
end
local function captureRejection(controller)
    local world=localContext(controller)
    if not world or state.repeatPlacement then return end
    local ghost=controller.BuildGhost
    local selection=captureSelection(controller,world,ghost) or state.selectedBuild
    if selection and same(selection.controller,controller) and same(selection.world,world) then
        state.repeatPlacement=selection
    end
end
local function capturePlacementPress()
    local selection=state.selectedBuild
    if not selection or state.repeatPlacement then return end
    local controller,world=selection.controller,selection.world
    if not same(localContext(controller),world) then return end
    local ghost=controller.BuildGhost
    if valid(ghost) and not ghost.bHidden and not same(selection.ghost,ghost) then return end
    state.repeatPlacement=captureSelection(controller,world,ghost) or selection
end
local function updateRepeat(controller,world,enabled,ghost)
    if not enabled then
        state.repeatPlacement=nil;state.selectedBuild=nil
        return ghost
    end
    local visible=valid(ghost) and not ghost.bHidden
    local selected=state.selectedBuild
    if not visible then state.selectedBuild=nil
    elseif not selected or not same(selected.ghost,ghost) or hotkeys.down('PreviewRotateStep') then
        state.selectedBuild=captureSelection(controller,world,ghost)
    end
    local pending=state.repeatPlacement
    if not pending then return ghost end
    if not same(pending.controller,controller) or not same(pending.world,world) then
        state.repeatPlacement=nil
    elseif not hotkeys.down('Fire') and not hotkeys.down('Blueprint') then
        if visible then
            -- A client response can close the ghost after input has been released.
            pending.waited=(pending.waited or 0)+1
            if (pending.ghost and not same(pending.ghost,ghost)) or pending.waited>=20 then state.repeatPlacement=nil end
        else
            state.repeatPlacement=nil
            controller:ClientEnterBuildGhostMode(FName(pending.code))
            ghost=controller.BuildGhost
            if valid(ghost) and pending.rotation then ghost:K2_SetActorRotation(pending.rotation,true) end
            if valid(ghost) and not ghost.bHidden then state.retryLog('Reselected structure: '..pending.code) end
        end
    end
    return ghost
end
local function restoreInputs()
    if not state.settings or not valid(state.settings) then return end
    if state.blueprintMapping then
        state.settings:RemoveActionMapping(state.blueprintMapping,true)
        state.blueprintMapping=nil
    end
    local changed=false
    for index,name in pairs(state.inputSaved) do
        state.settings.ActionMappings[index].ActionName=FName(name)
        changed=true
    end
    state.inputSaved={}
    if changed then state.settings:ForceRebuildKeymaps() end
end
local function remapInputs(active,ghost)
    local settings=state.settings
    if not active then restoreInputs(); return end
    local changed=false
    if ghost and not state.blueprintMapping then
        state.blueprintMapping={ActionName=FName('Fire'),Key={KeyName=FName(hotkeys.engine('Blueprint'))},bShift=(hotkeys.get('Blueprint').mask&2)~=0,bCtrl=(hotkeys.get('Blueprint').mask&1)~=0,bAlt=(hotkeys.get('Blueprint').mask&4)~=0,bCmd=false}
        settings:AddActionMapping(state.blueprintMapping,true)
    elseif not ghost and state.blueprintMapping then
        settings:RemoveActionMapping(state.blueprintMapping,true)
        state.blueprintMapping=nil
    end
    settings.ActionMappings:ForEach(function(index,param)
        local mapping=param:get()
        local name=mapping.ActionName:ToString()
        local original=state.inputSaved[index] or name
        local key=mapping.Key.KeyName:ToString()
        local desired=original
        if ghost and key==hotkeys.engine('Blueprint') and (original=='Take Screenshot' or original=='CaptureDebugScreenshot') then desired='Place Structure' end
        if name~=desired then
            state.inputSaved[index]=original
            mapping.ActionName=FName(desired)
            changed=true
        end
    end)
    if changed then settings:ForceRebuildKeymaps() end
end
return function(world,pc,log)
    assert(same(localContext(pc),world),'Placement controls require native standalone authority')
    dofile(directory .. 'map-teleport.lua')(log)
    dofile(directory..'power-lines.lua').install(log)
    dofile(directory..'building-inventory.lua').install(log)
    dofile(directory..'sky-hauler.lua').install(log)
    if state.started then return end
    dofile(directory .. 'placement-version.lua')(directory .. '../../../War-Win64-Shipping.exe')
    if not state.aliasRegistered then RegisterCustomProperty({Name='ExplorerBuildFlags',Type=PropertyTypes.ByteProperty,
        BelongsToClass='/Script/War.SimPlayerController',OffsetInternal=0xe60}); state.aliasRegistered=true end
    if not state.cooldownRegistered then
        RegisterCustomProperty({Name='ExplorerBuildCooldown',Type=PropertyTypes.FloatProperty,
            BelongsToClass='/Script/War.SimPlayerController',OffsetInternal=0xd50})
        state.cooldownRegistered=true
    end
    dofile(directory..'explorer-console.lua')(world,pc,log)
    state.settings=StaticFindObject('/Script/Engine.Default__InputSettings')
    assert(valid(state.settings),'Input settings unavailable')
    local railGuard=assert(package.loadlib(directory..'foxhole-world-v20-r3.dll','prepare_rail_guard'))
    assert(railGuard(world:GetAddress())==1,'Rail junction crash guard unavailable for this executable')
    local railGuardCount=assert(package.loadlib(directory..'foxhole-world-v20-r3.dll','rail_guard_count'))
    local spawn=dofile(directory .. 'native-spawn.lua')
    local native=state.native or dofile(directory .. 'native-controls.lua')()
    state.native=native
    local saves=dofile(directory .. 'building-saves.lua')
    saves.install(log)
    local upgrades=dofile(directory..'structure-upgrades.lua')(log)
    dofile(directory .. 'pipe-diagnostics.lua').install(localContext,log)
    state.captureRejection=captureRejection
    state.capturePlacementPress=capturePlacementPress
    state.retryLog=log
    if not state.retryBindingsRegistered then
        hotkeys.bind('Fire',nil,function() state.capturePlacementPress() end)
        hotkeys.bind('Blueprint',nil,function() state.capturePlacementPress() end)
        state.retryBindingsRegistered=true
    end
    if not state.retryHooksRegistered then
        RegisterHook('/Script/War.SimPlayerController:ClientShowPlacementStatus',function(context,status)
            if status:get()~=0 then state.captureRejection(context:get()) end
        end)
        RegisterHook('/Script/War.SimPlayerController:ClientShowBuildResponse',function(context,response)
            if response:get().Result~=0 then state.captureRejection(context:get()) end
        end)
        state.retryHooksRegistered=true
    end
    local costsUI
    local costsOk,costsError=pcall(function() costsUI=dofile(directory .. 'build-costs.lua');costsUI.install(log) end)
    if not costsOk then log('Build costs unavailable: '..tostring(costsError)) end
    if not state.hooksRegistered then
    state.requestHookPre,state.requestHookPost=dofile(directory..'placement-request.lua')(state,localContext,spawn,native,railGuardCount,log)
    RegisterHook('/Script/War.SimPlayerController:ClientShowBuildResponse',function(context,response)
        if not localContext(context:get()) then return end
        local r=response:get()
        log('Native placement response: result=' .. tostring(r.Result) .. '; status=' .. tostring(r.PlacementStatus))
    end)
    -- Cursor selection reads native trace output directly; no global cursor-ray Lua hook.
    RegisterHook('/Script/War.SimPlayerController:ClientShowHUDNotification',function(context,value)
        if localContext(context:get()) then log('Native HUD notification during placement: ' .. tostring(value:get())) end
    end)
    state.hooksRegistered=true
    end
    -- LoopAsync is already serialized on the game thread. A second dispatch can
    -- strand its pending latch if a queued callback is interrupted during travel/seat work.
    LoopAsync(16,function()
            local ok,err=pcall(function()
                native.poll();
                (_G.FoxholeBuildingInventory).poll()
                local engine=state.engine
                if not valid(engine) then engine=FindFirstOf('GameEngine'); state.engine=engine end
                local current=valid(engine) and valid(engine.GameViewport) and engine.GameViewport.World or nil
                local statics=StaticFindObject('/Script/Engine.Default__GameplayStatics')
                local controller=valid(current) and statics:GetPlayerController(current,0) or nil
                local active=same(localContext(controller),current) and not (_G.FoxholeVehiclePreview or {}).active and not (_G.FoxholeVehicleBrowser or {}).active
                if active then
                    if not same(state.cooldownController,controller) then
                        if valid(state.cooldownController) then state.cooldownController.ExplorerBuildCooldown=state.originalCooldown end
                        state.cooldownController=controller
                        state.originalCooldown=controller.ExplorerBuildCooldown
                    end
                    controller.ExplorerBuildCooldown=0
                elseif valid(state.cooldownController) then
                    state.cooldownController.ExplorerBuildCooldown=state.originalCooldown
                    state.cooldownController=nil
                end
                local ghost=active and controller.BuildGhost or nil
                local teleport=_G.FoxholeMapTeleport
                local mapOpen=active and teleport and teleport.isOpen and teleport.isOpen(controller)
                if valid(ghost) or state.repeatPlacement or state.selectedBuild then
                    local occupant=(_G.FoxholeVehicleEntry or {}).character
                    local retry=active and not mapOpen and not saves.busy and not (_G.FoxholePlannerPreview or {}).active
                        and not (_G.FoxholeVehicleSeatMenu or {}).active and not (valid(occupant) and valid(occupant.CurrentVehicle))
                        and not hotkeys.down('Cancel') and not hotkeys.down('BuildMenu') and not hotkeys.down('Map')
                    ghost=updateRepeat(controller,current,retry,ghost)
                end
                if active then (_G.FoxholePowerLines).poll(current,controller);if _G.FoxholeSkyHaulerControls then _G.FoxholeSkyHaulerControls.poll() end end
                local placing=valid(ghost) and not ghost.bHidden
                state.inputTicks=(state.inputTicks or 0)+1
                if state.active~=active or state.placing~=placing or state.inputTicks>=60 then
                    remapInputs(active,placing)
                    state.active=active; state.placing=placing
                    state.inputTicks=0

                end

                local delete=active and not mapOpen and not saves.busy and hotkeys.down('DeleteObject')
                if delete and not state.deleteHeld then
                    log('Cursor delete trace requested')
                    local actor=(_G.FoxholeSkyHauler).deleteTarget(controller,native)
                    if valid(actor) then
                        local name=actor:GetFullName()
                        if saves.delete(current,actor) then log('Deleted local object at cursor: ' .. name) end
                    else log('Cursor delete: no structure hit') end
                end
                state.deleteHeld=delete
                if upgrades and upgrades.poll then upgrades.poll() end
            end)
            if not ok and not state.inputErrorLogged then state.inputErrorLogged=true; log('Placement input update failed: ' .. tostring(err)) end
        return false
    end)
    state.started=true
    log('Local placement controls ready: left=finished structure, P=blueprint, right=rotate, Delete=delete structure at cursor')
end










