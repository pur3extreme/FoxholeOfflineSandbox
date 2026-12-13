-- Use WarHUD's native region/coordinate conversion, then travel locally.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local hotkeys=dofile(directory..'hotkeys.lua')
local state=_G.FoxholeMapTeleport or {}
_G.FoxholeMapTeleport=state
local function valid(o) return o~=nil and o:IsValid() end
local function localController(pc)
    local engine=state.engine
    if not valid(engine) then engine=FindFirstOf('GameEngine');state.engine=engine end
    local world=valid(engine) and valid(engine.GameViewport) and engine.GameViewport.World or nil
    if valid(world) and not valid(world.NetDriver) and valid(world.AuthorityGameMode)
        and world.AuthorityGameMode:IsA('/Script/War.SimGameMode')
        and valid(pc) and pc:IsLocalController() and pc:HasAuthority() and pc.Role==3
        and valid(pc.Pawn) and pc.Pawn:IsA('/Script/War.PlayerCharacter') then return world end
end
local function pointOK(x,y)
    return type(x)=='number' and type(y)=='number' and x==x and y==y and math.abs(x)<1e7 and math.abs(y)<1e7
end
return function(log)
    if state.version==6 then return end
    local trace=assert(package.loadlib(directory..'foxhole-world-v20-r4.dll','ground_height'))
    local cursor=assert(package.loadlib(directory..'foxhole-vehicle-v24-r4.dll','explorer_map_cursor'))
    local mapOpen=assert(package.loadlib(directory..'foxhole-vehicle-v24-r4.dll','explorer_map_open'))
    state.isOpen=function(pc) return localController(pc) and mapOpen(pc:GetAddress())==1 or false end
    -- Remove previous map mouse bindings when refreshing an existing session.
    local runtime=_G.FoxholeGameThreadRuntime
    if runtime then
        for i=#runtime.bindings,1,-1 do
            local binding=runtime.bindings[i]
            if (binding.key==0x01 or binding.key==0x04)
                and debug.getinfo(binding.callback,'S').source==debug.getinfo(1,'S').source then
                table.remove(runtime.bindings,i)
            end
        end
    end
    local screens=StaticFindObject('/Script/War.ESimScreen')
    local regions=StaticFindObject('/Script/War.EWorldConquestMapId')
    assert(valid(screens) and valid(regions),'Map teleport: native enums unavailable')
    local mapScreens,regionNames={},{}
    screens:ForEachName(function(name,value)
        local text=name:ToString():match('::(.+)$')
        if text=='Map' or text=='WorldMap' or text=='RegionMap' then mapScreens[value]=true end
    end)
    regions:ForEachName(function(name,value) regionNames[value]=name:ToString():match('::(.+)$') end)
    local function disarm(pc)
        -- First argument selects map-click mode; second enables/disables it.
        -- Native remote-map teleport enters online travel and kills the pawn.
        pc:ClientSetTeleport(true,false)
        pc:ClientSetTeleport(false,false)
    end
    local function move(world,pc,x,y)
        local current=localController(pc)
        if not pointOK(x,y) or not current or current:GetAddress()~=world:GetAddress() then return false end
        local system=StaticFindObject('/Script/Engine.Default__KismetSystemLibrary')
        local hit,z=trace(system:GetAddress(),world:GetAddress(),x,y)
        if hit~=1 then return false end
        local pawn=pc.Pawn
        pawn:GetMovementComponent():StopMovementImmediately()
        local result=pawn:K2_SetActorLocation({X=x,Y=y,Z=z+110},false,{},true)
        if result==false then return false end
        log('Map teleport: '..x..','..y..','..(z+110))
        return true
    end
    state.arrive=function(world,statics,x,y)
        if not pointOK(x,y) then return end
        local address=world:GetAddress()
        local ticket={};state.destination=ticket
        local attempts=0
        LoopAsync(250,function()
            if state.destination~=ticket then return true end
            attempts=attempts+1
            local engine=FindFirstOf('GameEngine')
            local current=valid(engine) and valid(engine.GameViewport) and engine.GameViewport.World
            if not valid(current) or current:GetAddress()~=address then state.destination=nil;return true end
            local pc=statics:GetPlayerController(current,0)
            if move(current,pc,x,y) then state.destination=nil;return true end
            if attempts>=240 then
                state.destination=nil
                log('Map destination unavailable: no loaded terrain at '..x..','..y)
                return true
            end
            return false
        end)
    end
    state.click=function(pc)
        local world=localController(pc)
        if not world or state.travelling or mapOpen(pc:GetAddress())~=1 then return end
        local frame=(_G.FoxholeGameThreadRuntime or {}).frames
        if frame and state.lastClickFrame==frame then return end
        state.lastClickFrame=frame
        state.pc=pc
        local hud=pc:GetHUD()
        if not valid(hud) then return end
        local region,x,y=cursor(world:GetAddress(),pc:GetAddress(),hud:GetAddress())
        log('Map click conversion: region='..tostring(region)..'; position='..tostring(x)..','..tostring(y))
        local name=region==-1 and world:GetFName():ToString() or regionNames[region]
        if not name or not pointOK(x,y) then return end
        disarm(pc)
        if world:GetFName():ToString():lower()==name:lower() then
            state.destination=nil
            if not move(world,pc,x,y) then log('Map teleport refused: no terrain at '..x..','..y) end
        elseif _G.FoxholeRegionTravel then
            -- Copy values now; the HUD/controller will be destroyed by OpenLevel.
            state.travelling=true
            ExecuteInGameThread(function()
                local ok,result=pcall(_G.FoxholeRegionTravel,name,x,y)
                state.travelling=false
                if not ok then log('Map region travel failed: '..tostring(result)) end
            end)
        end
    end
    RegisterHook('/Script/War.SimPlayerController:ClientGotoScreen',function() end,function(context,screen)
        local pc=context:get()
        if not localController(pc) then state.pc=nil;state.arm=false;return end
        state.pc=mapScreens[screen:get()] and pc or nil
        state.arm=state.pc~=nil
        disarm(pc)
    end)
    hotkeys.bind('MapTeleport',0x04,function()
        -- The explorer key dispatcher already runs on the game thread. Capture
        -- the cursor now, before a native map zoom can change its conversion.
        local engine=FindFirstOf('GameEngine')
        local world=valid(engine) and valid(engine.GameViewport) and engine.GameViewport.World
        if valid(world) then
            local pc=StaticFindObject('/Script/Engine.Default__GameplayStatics'):GetPlayerController(world,0)
            state.click(pc)
        end
    end)
    -- Slate's M map bypasses ClientGotoScreen. The native reader also requires
    -- the actual map screen, so closing with M cannot turn world clicks into teleports.
    hotkeys.bind('Map',Key.M,function()
        ExecuteInGameThread(function()
            local engine=FindFirstOf('GameEngine')
            local world=valid(engine) and valid(engine.GameViewport) and engine.GameViewport.World
            if not valid(world) then return end
            local pc=StaticFindObject('/Script/Engine.Default__GameplayStatics'):GetPlayerController(world,0)
            if not localController(pc) then return end
            state.pc=pc;state.arm=true;state.openGrace=os.clock()+0.25;disarm(pc)
        end)
    end)
    hotkeys.bind('Cancel',Key.ESCAPE,function()
        ExecuteInGameThread(function()
            local pc=state.pc;state.pc=nil;state.arm=false
            if localController(pc) then disarm(pc) end
        end)
    end)
    LoopAsync(50,function()
        if state.arm then
            state.arm=false
            if localController(state.pc) then disarm(state.pc) end
        end
        if state.pc and os.clock()>(state.openGrace or 0) then
            if not localController(state.pc) or mapOpen(state.pc:GetAddress())~=1 then state.pc=nil end
        end
        return false
    end)
    state.started=true;state.version=6
    log('Map teleport ready: middle-click a map location; other regions load automatically.')
end
