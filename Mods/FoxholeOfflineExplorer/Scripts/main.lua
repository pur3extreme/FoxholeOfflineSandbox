-- Offline world viewer. No game-specific offsets or multiplayer hooks.
local function log(message) print('[FoxholeOfflineExplorer] ' .. message .. '\n') end
if os.getenv('FOXHOLE_OFFLINE_EXPLORER') ~= '1' then
    log('Disabled: start through Launch-Offline.cmd.')
    return
end
local source = debug.getinfo(1, 'S').source:sub(2)
local directory = source:match('^(.*[/\\])')
local runtime=dofile(directory .. 'game-thread-runtime.lua')(log)
dofile(directory..'diagnostic-queue.lua')(directory,log)
local hotkeys=dofile(directory..'hotkeys.lua');hotkeys.initialize(log)
dofile(directory..'aircraft-landing-gear.lua').install()
dofile(directory..'bunker-ai.lua').install(log)
dofile(directory..'day-night.lua').install(log)
dofile(directory..'ai-ranges.lua').install(log)
dofile(directory .. 'runtime-profiler.lua')(log)
local maps = dofile(directory .. 'maps.lua')
local safeSpawns = dofile(directory .. 'safe-spawns.lua')
local positioned = {}
local nativeTools = dofile(directory .. 'native-tools.lua')
local nativeCamera = dofile(directory .. 'native-camera.lua')
local regionRecovery
local selected, speed = 1, 4000
local startingRegion=os.getenv('FOXHOLE_STARTING_REGION')
if startingRegion then
 for index,map in ipairs(maps) do if map.path:lower()==startingRegion:lower() then selected=index;break end end
end
local nativeTest = os.getenv('FOXHOLE_EXPLORER_TEST') == 'native'
if nativeTest then
    dofile(directory .. 'respawn-guard.lua')
    dofile(directory .. 'pickup-guard.lua')
end
local function valid(object) return object ~= nil and object:IsValid() end
if nativeTest then
    ForEachUObject(function(object)
        local name = object:GetFullName()
        if name:match('^Function /Script/War%.') and (name:find('Travel') or name:find('Loading') or name:find('Screen') or name:find('Respawn')) then
            log('Current native function: ' .. name)
        end
    end)
end

local function context()
    local engine = FindFirstOf('GameEngine')
    assert(valid(engine), 'GameEngine is not ready')
    local viewport = engine.GameViewport
    assert(valid(viewport), 'Viewport is not ready')
    local world = viewport.World
    assert(valid(world), 'World is not ready')
    -- A missing/unreadable property raises an error, so the operation fails closed.
    local driver = world.NetDriver
    assert(not valid(driver), 'Refusing operation: world has a network driver')
    local statics = StaticFindObject('/Script/Engine.Default__GameplayStatics')
    assert(valid(statics), 'GameplayStatics is unavailable')
    return world, statics
end
local function run(callback)
    ExecuteInGameThread(function()
        local ok, reason = xpcall(function()
            local world, statics = context()
            callback(world, statics)
        end, function(err) return debug.traceback(tostring(err), 2) end)
        if not ok then log('Operation refused/failed: ' .. tostring(reason)) end
    end)
end
local function selectMap(delta)
    selected = ((selected - 1 + delta) % #maps) + 1
    log('Selected ' .. selected .. '/' .. #maps .. ': ' .. maps[selected].name .. ' (F6 to load)')
end
local function loadMap(index, nativeBuilding, forceReload, destination)
    if nativeBuilding and not nativeTest then
        log('Native building unavailable: local SimGameMode crashed in testing. See NATIVE-BUILDING.md.')
        return
    end
    local map = maps[index]
    if not map then log('Invalid map index'); return end
    run(function(world, statics)
        assert(not (_G.FoxholeBuildingSaves or {}).busy,'Wait for save/load before changing region')
        if nativeBuilding and valid(world.AuthorityGameMode) and world.AuthorityGameMode:IsA('/Script/War.SimGameMode')
            and world:GetFName():ToString():lower()==map.name:lower() and not forceReload then
            log('Already in '..map.name..'. F5 selects another region; F9 explicitly reloads this region.')
            return
        end
        if nativeBuilding and regionRecovery then
            regionRecovery.watch(world,map,destination and function(arrived,helpers)
                local teleport=_G.FoxholeMapTeleport
                if teleport and teleport.arrive then teleport.arrive(arrived,helpers,destination.X,destination.Y) end
            end)
        end
        local entry=_G.FoxholeVehicleEntry
        if entry then entry.vehicle=nil;entry.character=nil;entry.pc=nil;entry.world=nil end
        local guns=_G.FoxholeVehicleWeapons
        if guns then guns.fireHeld=false;guns.reloading=nil end
        local teleport=_G.FoxholeMapTeleport
        if teleport then teleport.pc=nil;teleport.arm=false end
        if nativeBuilding then
            local system = StaticFindObject('/Script/Engine.Default__KismetSystemLibrary')
            assert(valid(system), 'KismetSystemLibrary unavailable')
            system:ExecuteConsoleCommand(world, 'WarPlayerController.TravelLoadingScreenTimeout 5', statics:GetPlayerController(world, 0))
            system:ExecuteConsoleCommand(world, 'log LogWarTravel VeryVerbose', statics:GetPlayerController(world, 0))
        end
        log('Loading local map ' .. map.path)
        -- Native mode is separate: generic exploration cannot provide War build rules.
        local mode = nativeBuilding and '/Script/War.SimGameMode' or '/Script/Engine.GameModeBase'
        log('Game rules: ' .. mode)
        statics:OpenLevel(world, FName(map.path), true, 'game=' .. mode)
    end)
end
_G.FoxholeRegionTravel=function(name,x,y)
    assert(nativeTest,'Region map travel requires the offline native explorer')
    for index,map in ipairs(maps) do
        if map.name:lower()==name:lower() then
            selected=index
            loadMap(index,true,false,{X=x,Y=y})
            return true
        end
    end
    log('Map teleport refused: region is not installed: '..tostring(name))
    return false
end
local function controller(world, statics)
    local pc = statics:GetPlayerController(world, 0)
    assert(valid(pc), 'Local player controller is not ready')
    assert(pc:IsLocalController(), 'Controller is not local')
    return pc
end
local function describe(label, object)
    log(label .. ': ' .. (valid(object) and object:GetFullName() or '<missing>'))
end
local function nativeBuildStatus(world, statics)
    describe('World', world)
    local mode, state = world.AuthorityGameMode, world.GameState
    describe('Local game mode', mode)
    describe('Game state', state)
    local pc = controller(world, statics)
    describe('Controller', pc)
    describe('Player state', pc.PlayerState)
    describe('Pawn', pc.Pawn)
    describe('HUD', pc:GetHUD())
    assert(valid(mode) and mode:IsA('/Script/War.SimGameMode'),
        'Native building needs local SimGameMode; F9 loads an experimental native session')
    assert(pc:IsA('/Script/War.SimPlayerController') and pc:HasAuthority(),
        'Native building requires a local authoritative SimPlayerController')
    assert(valid(state) and state:IsA('/Script/War.SimGameState'), 'SimGameState did not initialize')
    local pawn = pc.Pawn
    assert(valid(pawn) and pawn:IsA('/Script/War.PlayerCharacter'),
        'Native player character not initialized; native placement is unavailable in this session')
    local hud = pc:GetHUD()
    assert(valid(hud) and hud:IsA('/Script/War.WarHUD'), 'Native WarHUD not initialized')
    -- Leave all native build eligibility, cost, snapping and collision checks intact.
    local widgets = StaticFindObject('/Script/UMG.Default__WidgetBlueprintLibrary')
    assert(valid(widgets), 'WidgetBlueprintLibrary is unavailable')
    widgets:SetInputMode_GameOnly(pc)
    widgets:SetFocusToGameViewport()
    log('Native player ready. F4 opens the native build menu.')
end
local function nativeScreen(pc, screen)
    local screens = StaticFindObject('/Script/War.ESimScreen')
    assert(valid(screens), 'Native screen enum unavailable')
    local found
    screens:ForEachName(function(name, value)
        if name:ToString() == 'ESimScreen::' .. screen then found = value; return true end
    end)
    assert(found ~= nil, 'Native screen not found: ' .. screen)
    pc:ClientGotoScreen(found)
end
local function recoverNativeView(world, statics)
    local consoleOK,consoleError=pcall(function()
        dofile(directory..'explorer-console.lua')(world,controller(world,statics),log)
    end)
    if not consoleOK then log('Explorer console setup failed: '..tostring(consoleError)) end
    assert(nativeTest, 'Native recovery requires -NativeBuildTest')
    local pc = controller(world, statics)
    assert(valid(world.AuthorityGameMode) and world.AuthorityGameMode:IsA('/Script/War.SimGameMode'), 'Local SimGameMode required')
    assert(pc:IsA('/Script/War.SimPlayerController') and pc:HasAuthority(), 'Local authority required')
    local currentPawn=pc.Pawn
    if valid(currentPawn) and currentPawn:IsA('/Script/War.SimCharacter') and currentPawn.Health<=0 then
        pc:UnPossess();currentPawn:K2_DestroyActor()
    end
    if not valid(pc.Pawn) then
        log('No character: requesting native RestartPlayer')
        world.AuthorityGameMode:RestartPlayer(pc)
        assert(valid(pc.Pawn), 'Native RestartPlayer did not create a character')
    end
    nativeBuildStatus(world, statics)
    local bridgeOK, bridgeResult = pcall(function()
        return dofile(directory..'bridge-restoration.lua')(world, pc)
    end)
    if not bridgeOK then log('Bridge restoration failed: '..tostring(bridgeResult))
    elseif bridgeResult > 0 then log('Restored road drawbridge approaches: '..bridgeResult) end
    local runwayOK,runwayError=pcall(function() dofile(directory..'runway-restoration.lua').watch(world,pc,log) end)
    if not runwayOK then log('Runway restoration failed: '..tostring(runwayError)) end
    local pawn = pc.Pawn
    local identity = pawn:GetFullName()
    if not positioned[identity] then
        local spawn = safeSpawns[world:GetFName():ToString():lower()]
        assert(spawn, 'No terrain spawn candidate for this map; native spawn recovery unavailable')
        pawn:K2_SetActorLocation(spawn, false, {}, true)
        local movement = pawn:GetMovementComponent()
        assert(valid(movement), 'Native movement component missing')
        movement:StopMovementImmediately()
        positioned[identity] = true
        log(string.format('Terrain spawn: %.1f %.1f %.1f; fall velocity cleared', spawn.X, spawn.Y, spawn.Z))
    end
    local camera = pc.PlayerCameraManager
    if valid(camera) then camera:StopCameraFade() end
    local instance = statics:GetGameInstance(world)
    assert(valid(instance) and instance:IsA('/Script/War.WarGameInstance'), 'WarGameInstance unavailable')
    local pc = controller(world, statics)
    -- Complete only this standalone controller's local travel UI; no remote session.
    assert(valid(StaticFindObject('/Script/War.WarPlayerController:ClientBorderTravelComplete')), 'Current travel-completion function unavailable')
    log('Dispatching current ClientBorderTravelComplete')
    pc:ClientBorderTravelComplete(0, 0)
    log('Native local load-complete callback returned')
    instance:ResetServerTravelStatusOnClient()
    nativeScreen(pc, 'HUD')
    statics:SetGamePaused(world, false)
    pc:ResetIgnoreMoveInput()
    pc:ResetIgnoreLookInput()
    pc.Pawn:EnableInput(pc)
    local cameraOK, cameraError = pcall(nativeCamera.restore, world, pc, statics, log)
    if not cameraOK then log('Camera setup failed: ' .. tostring(cameraError)) end
    log('Local travel status reset; HUD requested. F4 opens the build menu.')
    local checks = 0
    LoopAsync(1000, function()
        checks = checks + 1
        ExecuteInGameThread(function()
            if valid(pc) then
                describe('Post-recovery pawn', pc.Pawn)
                if valid(pc.Pawn) then
                    local pawn = pc.Pawn
                    local pos = pawn:K2_GetActorLocation()
                    log(string.format('Character trace health=%s position=%.1f,%.1f,%.1f', tostring(pawn.Health), pos.X, pos.Y, pos.Z))
                end
            end
        end)
        return checks >= 30
    end)
end
local function openBuildMenu(world, statics)
    assert(nativeTest, 'Start with -NativeBuildTest to use the native build menu')
    nativeBuildStatus(world, statics)
    nativeTools(world, controller(world, statics), 'hammer', log)
    nativeTools(world, controller(world, statics), 'build', log)
    nativeCamera.restore(world, controller(world, statics), statics, log)
    nativeScreen(controller(world, statics), 'Build')
    log('Build menu requested with standalone build-all enabled. Native placement rules apply.')
end
local function prepare(world, statics)
    local pc = controller(world, statics)
    local pawn = pc.Pawn
    assert(valid(pawn) and pawn:IsA('/Script/Engine.DefaultPawn'),
        'No default flying pawn; load a region with F6 first')
    pawn:SetActorEnableCollision(false)
    local movement = pawn:GetMovementComponent()
    assert(valid(movement), 'Flying movement component missing')
    movement.MaxSpeed = speed
    movement.Acceleration = speed * 2
    movement.Deceleration = speed * 2
    -- Menu Slate focus/input mode can survive local travel. Clearing just one
    -- ignore-input level does not clear stacked locks from the War menu.
    pc:ResetIgnoreMoveInput()
    pc:ResetIgnoreLookInput()
    statics:SetGamePaused(world, false)
    pawn:EnableInput(pc)
    pc:SetViewTargetWithBlend(pawn, 0, 0, 0, false)
    local widgets = StaticFindObject('/Script/UMG.Default__WidgetBlueprintLibrary')
    assert(valid(widgets), 'WidgetBlueprintLibrary is unavailable')
    widgets:SetInputMode_GameOnly(pc)
    widgets:SetFocusToGameViewport()
    pc.bShowMouseCursor = false
    log('Flying camera ready; speed ' .. speed .. ' cm/s. WASD, mouse, E/Q up/down.')
    return pawn
end
hotkeys.bind('NextRegion',Key.F5,function() selectMap(1) end)
hotkeys.bind('PreviousRegion',Key.F5,{ModifierKey.SHIFT},function() selectMap(-1) end)
local function nativeAction(action)
    run(function(world, statics)
        assert(nativeTest, 'Start with -NativeBuildTest for native tools')
        nativeBuildStatus(world, statics)
        nativeTools(world, controller(world, statics), action, log)
    end)
end
hotkeys.bind('ToggleCamera',Key.F2,function() run(function(world, statics)
    assert(nativeTest, 'Native camera requires -NativeBuildTest')
    nativeBuildStatus(world, statics)
    nativeCamera.toggle(world, controller(world, statics), statics, log)
end) end)
hotkeys.bind('RepairHammer',Key.F3,function() nativeAction('hammer'); nativeAction('status') end)
hotkeys.bind('BuildMenuRepair',Key.F4,function() run(openBuildMenu) end)
hotkeys.bind('LoadRegion',Key.F6,function() loadMap(selected, nativeTest) end)
hotkeys.bind('RecoverPlayer',Key.F7,function() run(nativeTest and recoverNativeView or prepare) end)
if nativeTest then
    dofile(directory..'local-respawn.lua').install(function(world,statics,pc)
        recoverNativeView(world,statics)
        nativeTools(world,pc,'initialize',log)
        dofile(directory..'native-tools.lua')(world,pc,'uniform',log)
        nativeTools(world,pc,'hammer',log)
        log('Local respawn completed.')
    end,log)
end
-- Manual retry of local loading-screen completion; automatic recovery stays intact.
hotkeys.bind('HideLoadingScreen',0x24,function() run(function(world, statics) -- Home
    assert(nativeTest, 'Loading-screen retry requires native explorer mode')
    local pc=controller(world,statics)
    assert(valid(world.AuthorityGameMode) and world.AuthorityGameMode:IsA('/Script/War.SimGameMode'), 'Local SimGameMode required')
    assert(pc:IsA('/Script/War.SimPlayerController') and pc:HasAuthority(), 'Local authority required')
    local instance=statics:GetGameInstance(world)
    assert(valid(instance) and instance:IsA('/Script/War.WarGameInstance'), 'WarGameInstance unavailable')
    assert(valid(StaticFindObject('/Script/War.WarPlayerController:ClientBorderTravelComplete')), 'Current travel-completion function unavailable')
    pc:ClientBorderTravelComplete(0,0)
    instance:ResetServerTravelStatusOnClient()
    nativeScreen(pc,'HUD')
    if valid(pc.PlayerCameraManager) then pc.PlayerCameraManager:StopCameraFade() end
    statics:SetGamePaused(world,false)
    if valid(pc.Pawn) then pc.Pawn:EnableInput(pc) end
    log('Home: retried local loading-screen completion and requested HUD.')
end) end)

hotkeys.bind('ReloadRegion',Key.F9,function() loadMap(selected, true, true) end)
hotkeys.bind('BuildDiagnostics',Key.F10,function() run(nativeBuildStatus); if nativeTest then nativeAction('status') end end)
hotkeys.bind('DumpDiagnostics',Key.F8,function()
    run(function(world, statics)
        local pawn = controller(world, statics).Pawn
        assert(valid(pawn), 'No local pawn')
        local p = pawn:K2_GetActorLocation()
        log(string.format('Position: %.2f %.2f %.2f cm', p.X, p.Y, p.Z))
    end)
end)
RegisterConsoleCommandHandler('foxmap', function(_, parameters)
    local index = tonumber(parameters[1])
    if index and index % 1 == 0 and maps[index] then
        selected = index
        loadMap(index, nativeTest)
    else
        for i, map in ipairs(maps) do log(i .. ': ' .. map.name) end
    end
    return true
end)
RegisterConsoleCommandHandler('foxspeed', function(_, parameters)
    local value = tonumber(parameters[1])
    if value and value >= 100 and value <= 100000 then
        run(function(world, statics) speed = value; prepare(world, statics) end)
    else log('Usage: foxspeed 100..100000 (cm/s)') end
    return true
end)
RegisterConsoleCommandHandler('foxgoto', function(_, parameters)
    local x, y, z = tonumber(parameters[1]), tonumber(parameters[2]), tonumber(parameters[3])
    local function finite(n) return n and n == n and math.abs(n) < 100000000 end
    if finite(x) and finite(y) and finite(z) then
        run(function(world, statics)
            local pawn = prepare(world, statics)
            pawn:K2_SetActorLocation({X=x, Y=y, Z=z}, false, {}, true)
        end)
    else log('Usage: foxgoto X Y Z (finite Unreal centimeters)') end
    return true
end)
regionRecovery=dofile(directory..'region-recovery.lua')(context,function(world,statics)
    positioned={}
    recoverNativeView(world,statics)
    nativeAction('initialize');nativeAction('uniform');nativeAction('hammer');nativeAction('build');nativeAction('status')
end,log)
log('Ready. F5/Shift+F5 choose region; F6 load; F7 enable flying camera; F8 position.')
log('Native mode: launch with -NativeBuildTest; F4 build menu, F6 reload native map, F7 restore input, F10 diagnostics.')
selectMap(0)
-- Opt-in development probe; no input simulation or calls to live-server RPCs.
if nativeTest then
    local requested, finished, attempts = false, false, 0
    LoopAsync(2000, function()
        if finished then return true end
        attempts = attempts + 1
        if attempts > 180 then log('Native test timed out'); return true end
        ExecuteInGameThread(function()
            if finished then return end
            local ok, world, statics = pcall(context)
            if not ok then return end
            local pc = statics:GetPlayerController(world, 0)
            if not valid(pc) then return end
            if not requested then
                requested = true
                log('Native test: requesting local SimGameMode')
                loadMap(selected, true)
            elseif regionRecovery.readyWorld==world:GetAddress() then
                finished=true;return
            elseif regionRecovery.pending then
                return
            elseif valid(world.AuthorityGameMode) and world.AuthorityGameMode:IsA('/Script/War.SimGameMode') then
                if not valid(pc.Pawn) or not valid(pc:GetHUD()) then return end
                finished = true
                local ready, reason = xpcall(function() recoverNativeView(world, statics) end, function(err) return debug.traceback(tostring(err), 2) end)
                log('Native test result: ' .. (ready and 'prerequisites present' or tostring(reason)))
                if ready then nativeAction('initialize'); nativeAction('uniform'); nativeAction('hammer'); nativeAction('build'); nativeAction('status') end
            end
        end)
        return false
    end)
end



-- Opt-in local diagnostics: a fixed action vocabulary, always through standalone checks.
if nativeTest and os.getenv('FOXHOLE_EXPLORER_DIAGNOSTICS') == '1' then
    LoopAsync(1000, function()
        local path = directory .. 'diagnostic-request.txt'
        local file = io.open(path, 'r')
        if not file then return false end
        local action = file:read('*a'):match('^%s*(%w+)%s*$')
        file:close(); os.remove(path)
        if action == 'uniform' or action == 'supplies' or action == 'status' or action == 'build' or action == 'hammer' then
            run(function(world, statics)
                nativeBuildStatus(world, statics)
                dofile(directory .. 'native-tools.lua')(world, controller(world, statics), action, log)
            end)
        else log('Unknown diagnostic action refused') end
        return false
    end)
end

if nativeTest then
    dofile(directory..'vehicle-placement.lua').install(log)
    dofile(directory..'vehicle-seat-menu.lua').install(log)
    dofile(directory..'vehicle-analog-control.lua').install(log)
end

if nativeTest then dofile(directory..'zombie-waves.lua').install(log) end
if nativeTest then dofile(directory..'hover-highlight.lua').install(log) end
if nativeTest then dofile(directory..'ground-snap.lua').install(log) end
if nativeTest then dofile(directory..'rare-node.lua').install(log) end

-- Arm the scheduler only after the main Lua script finishes installing callbacks.
runtime.activate()
