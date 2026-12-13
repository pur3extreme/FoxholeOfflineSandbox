local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local hotkeys=dofile(directory..'hotkeys.lua')
local function valid(o) return o and o:IsValid() end
return function(state,context,log)
    local native=dofile(directory..'native-controls.lua')()
    local saves=dofile(directory..'building-saves.lua')
    local selectTarget=assert(package.loadlib(directory..'foxhole-world-v20-r4.dll','select_upgrade_target'))
    local releaseAim=assert(package.loadlib(directory..'foxhole-vehicle-v27-r4.dll','explorer_release_aim'))
    local screen
    StaticFindObject('/Script/War.ESimScreen'):ForEachName(function(name,value)
        if name:ToString()=='ESimScreen::StructureUpgrade' then screen=value end
    end)
    assert(screen,'Native structure upgrade screen unavailable')
    return function()
            local ok,err=pcall(function()
                if (_G.FoxholeVehicleBrowser or {}).active or (_G.FoxholeVehiclePreview or {}).active or (_G.FoxholePlannerPreview or {}).active then
                    state.interactHeld=true;state.vehicleInteractHeld=true;state.wasPlacing=true;return
                end
                local engine=state.engine
                if not valid(engine) then engine=FindFirstOf('GameEngine');state.engine=engine end
                local world=valid(engine) and valid(engine.GameViewport) and engine.GameViewport.World
                local pc=valid(world) and StaticFindObject('/Script/Engine.Default__GameplayStatics'):GetPlayerController(world,0)
                local occupant=(_G.FoxholeVehicleEntry or {}).character
                if valid(occupant) and valid(occupant.CurrentVehicle) then
                    -- Leave native vehicle aim/right-click and all cursor targeting alone.
                    state.interactHeld=true;state.vehicleInteractHeld=true;state.wasPlacing=false;state.buildHeld=false
                    return
                end
                local localWorld=context(pc)
                if localWorld then releaseAim(localWorld:GetAddress(),pc:GetAddress()) end
                local build,escape,interact,vehicleInteract=hotkeys.down('BuildMenu'),hotkeys.down('Cancel'),hotkeys.down('BuildingUpgrade'),hotkeys.down('VehicleEnterExit')
                -- A native screen event may already have handled this B press.
                -- Slate can also close the catalog without a HUD screen event.
                local buildPressed=build and not state.buildHeld
                if buildPressed and not state.screenEvent then state.buildMenuOpen=not state.buildMenuOpen end
                state.screenEvent=false
                if escape then
                    state.buildMenuOpen=false
                    state.pendingUpgrade=nil
                    -- Slate can close the upgrade panel without a HUD event.
                    if state.screen==screen then state.screen=0 end
                end
                local ghost=localWorld and pc.BuildGhost
                local placing=valid(ghost) and not ghost.bHidden
                if placing then state.buildMenuOpen=false end -- Selecting an item closes the catalog.
                local active=localWorld and not saves.busy and not (_G.FoxholeMapTeleport or {}).pc
                    and not state.buildMenuOpen and not placing
                -- Consume each interaction key during placement/exit until released.
                local pressed=interact and not state.interactHeld and not state.wasPlacing
                local vehiclePressed=vehicleInteract and not hotkeys.down('VehicleSeatMenu') and not state.vehicleInteractHeld and not state.wasPlacing
                state.buildHeld=build;state.interactHeld=interact;state.vehicleInteractHeld=vehicleInteract;state.wasPlacing=placing
                local loadout=_G.FoxholePlayerLoadout
                if localWorld and buildPressed and state.buildMenuOpen and loadout and loadout.equipHammerForBuild then
                    loadout.equipHammerForBuild()
                end
                if active and (pressed or vehiclePressed) then
                    local actor=native.actor(pc,true,vehiclePressed)
                    -- Restore real materials before entry/upgrade/facility code reads the target.
                    if _G.FoxholeHoverHighlight and _G.FoxholeHoverHighlight.clear then pcall(_G.FoxholeHoverHighlight.clear) end
                    if vehiclePressed and valid(actor) and actor:IsA('/Script/War.SimVehicle') then
                        dofile(directory..'vehicle-entry.lua').enter(localWorld,pc,actor,log)
                    elseif pressed and valid(actor) and actor:IsA('/Script/War.BuildableStructure') then
                        if loadout and loadout.equipHammerForBuild then loadout.equipHammerForBuild() end
                        if not dofile(directory..'facility-upgrades.lua').open(localWorld,pc,actor,log) then
                            local upgradeMode=dofile(directory..'hammer-upgrade-mode.lua')
                            upgradeMode(localWorld,pc,log)
                            pc:ClientGotoScreen(0)
                            local request={attempts=0}
                            state.pendingUpgrade=request
                            LoopAsync(40,function()
                                if state.pendingUpgrade~=request then return true end
                                local current=context(pc)
                                local ghost=valid(pc) and pc.BuildGhost
                                if valid(current) and current:GetAddress()==localWorld:GetAddress()
                                    and valid(actor) and not saves.busy
                                    and not (valid(ghost) and not ghost.bHidden) then
                                    request.attempts=request.attempts+1
                                    if upgradeMode(current,pc,log)==false then
                                        if request.attempts<25 then return false end
                                        state.pendingUpgrade=nil;log('Hammer equip did not finish; press E to retry');return true
                                    end
                                    assert(selectTarget(pc:GetAddress(),actor:GetAddress())==1,'Upgrade target initialization unavailable')
                                    pc:ClientGotoScreen(screen)
                                    log('Requested native upgrade menu ('..screen..'): '..actor:GetFullName())
                                end
                                state.pendingUpgrade=nil
                                return true
                            end)
                        end
                    end
                end
                state.errorLogged=false
            end)
            if not ok and not state.errorLogged then state.errorLogged=true;if type(err)=='function' then local _,detail=pcall(err);err=detail end;log('Upgrade input failed: '..tostring(err)) end
    end
end
