"""Host-side behavior tests; not a substitute for running the Foxhole client."""
import json
from pathlib import Path
from lupa import LuaRuntime

ROOT = Path(__file__).resolve().parents[1]
MAIN = ROOT / 'Mods/FoxholeOfflineExplorer/Scripts/main.lua'

def runtime(authorized=True, native_test=False):
    lua = LuaRuntime(unpack_returned_tuples=True)
    lua.execute('''
        logs, keys, commands, loads = {}, {}, {}, {}
        local originalOpen=io.open; io.open=function(path,mode) if path:find('camera%-view.json') then return nil end; return originalOpen(path,mode) end
        RegisterHook = function() return 1,2 end
        ForEachUObject = function() end
        print = function(s) table.insert(logs, s) end
        Key = {F1=1,F2=2,F3=3,F4=4,F5=5,F6=6,F7=7,F8=8,F9=9,F10=10}; ModifierKey={SHIFT=1}
        RegisterKeyBind = function(k, a, b) keys[tostring(k)..(b and 'shift' or '')] = b or a end
        RegisterConsoleCommandHandler = function(n, f) commands[n] = f end
        ExecuteInGameThread = function(f) f() end
        loops={}; LoopAsync = function(ms,f) probe=f; loops[ms]=f end
        FName = function(s) return s end
        function object(t)
            t=t or {}; t.IsValid=function() return true end
            t.GetFullName=function() return 'MockObject' end
            t.GetFName=function() return {ToString=function() return 'DeadLandsHex' end} end
            return t
        end
        pawnAnchor=object(); movement=object({StopMovementImmediately=function() stoppedFalling=true end}); pawn=object({TopDownCameraComponent=pawnAnchor})
        pawn.IsA=function(_,c) return c=='/Script/Engine.DefaultPawn' end
        pawn.SetActorEnableCollision=function(_,v) collision=v end
        pawn.GetMovementComponent=function() return movement end
        pawn.K2_GetActorLocation=function() return {X=1,Y=2,Z=3} end
        pawn.K2_SetActorLocation=function(_,v) position=v end
        pawn.EnableInput=function(_,c) assert(c==pc); pawnInput=true end
        pc=object({Role=3,ClientAllowHammerToBuildAll=function(_,v) buildAll=v end,Pawn=pawn,PlayerCameraManager=object({StopCameraFade=function() fadeStopped=true end,GetCameraLocation=function() return {X=1,Y=2,Z=1500} end,GetCameraRotation=function() return {Pitch=-55,Yaw=0,Roll=0} end,GetFOVAngle=function() return 60 end})})
        pc.IsLocalController=function() return true end
        pc.ResetIgnoreMoveInput=function() moveReset=true end
        pc.ResetIgnoreLookInput=function() lookReset=true end
        pc.SetViewTargetWithBlend=function(_,p) viewTarget=p end
        pc.GetHUD=function() return hud end
        pc.ClientGotoScreen=function(_,v) requestedScreen=v end
        pc.ClientBorderTravelComplete=function(_,id,t) assert(id==0 and t==0); travelComplete=true end
        pc.HasAuthority=function() return true end
        pc.IsA=function(_,c) return c=='/Script/War.SimPlayerController' end
        world=object({GetAddress=function() return 1 end});
        world.SpawnActor=function(_,cls,p,r) cameraPosition=p; cameraRotation=r; return cameraActor end
        cameraActor=object({CameraComponent={},RootComponent={SetAbsolute=function() end},K2_AttachToComponent=function() attached=true end,K2_DetachFromActor=function() attached=false end,K2_DestroyActor=function() cameraDestroyed=true end,GetWorld=function() return world end,K2_SetActorLocation=function(_,p) cameraPosition=p end,K2_SetActorRotation=function(_,r) cameraRotation=r end,GetCameraComponent=function() return {} end})
        pc.IsInputKeyDown=function(_,k) return heldKey==k.KeyName end
        pc.GetInputAnalogKeyState=function() return 0 end
        pc.SetIgnoreMoveInput=function(_,v) ignoredMove=v end
        pc.SetIgnoreLookInput=function(_,v) ignoredLook=v end
        viewport=object({World=world}); engine=object({GameViewport=viewport})
        statics=object({GetWorldDeltaSeconds=function() return 0.016 end,BeginDeferredActorSpawnFromClass=function() return cameraActor end,FinishSpawningActor=function() return cameraActor end})
        statics.OpenLevel=function(_,w,m,a,o) table.insert(loads,{map=m,absolute=a,options=o}) end
        statics.GetPlayerController=function() return pc end
        instance=object({IsA=function(_,c) return c=='/Script/War.WarGameInstance' end,ResetServerTravelStatusOnClient=function() travelReset=true end})
        statics.GetGameInstance=function() return instance end
        statics.SetGamePaused=function(_,w,b) paused=b end
        widgets=object()
        widgets.SetInputMode_GameOnly=function(_,c) assert(c==pc); gameInput=true end
        widgets.SetFocusToGameViewport=function() focused=true end
        FindFirstOf=function(c) assert(c=='GameEngine'); return engine end
        StaticFindObject=function(p)
            if p=='/Script/War.EBuildTool' or p=='/Script/War.ETechID' then local n=p:match('%.([^%.]+)$'); return object({ForEachName=function(_,f) f({ToString=function() return n..'::None' end},0); f({ToString=function() return n..'::Hammer' end},1) end}) end
            if p=='/Script/Engine.CameraActor' then return object() end
            if p=='/Script/War.WarPlayerController:ClientBorderTravelComplete' then return object() end
            if p=='/Script/Engine.Default__KismetSystemLibrary' then return object({ExecuteConsoleCommand=function(_,w,c) lastConsoleCommand=c end}) end
            if p=='/Script/War.ESimScreen' then return object({ForEachName=function(_,f) f({ToString=function() return 'ESimScreen::HUD' end}, 0); f({ToString=function() return 'ESimScreen::Build' end}, 7) end}) end
            if p=='/Script/UMG.Default__WidgetBlueprintLibrary' then return widgets end
            assert(p=='/Script/Engine.Default__GameplayStatics'); return statics
        end
    ''')
    lua.globals().os.getenv = lambda key: ('1' if authorized else None) if key == 'FOXHOLE_OFFLINE_EXPLORER' else ('native' if native_test else None)
    lua.execute(f'dofile({json.dumps(MAIN.as_posix())})')
    return lua

lua = runtime(False)
assert len(lua.globals()['keys']) == 0
lua = runtime()
lua.execute("keys['6'](); assert(#loads==1 and loads[1].absolute and loads[1].options=='game=/Script/Engine.GameModeBase')")
lua.execute("keys['7'](); assert(collision==false and movement.MaxSpeed==4000)")
lua.execute("assert(moveReset and lookReset and pawnInput and gameInput and focused and viewTarget==pawn and paused==false)")
lua.execute("commands.foxgoto('', {'100','200','300'}); assert(position.Z==300)")
lua.execute("commands.foxspeed('', {'8000'}); assert(movement.MaxSpeed==8000)")
lua.execute("commands.foxmap('', {'999'}); assert(#loads==1)")
lua.execute("commands.foxgoto('', {'nan','2','3'}); assert(position.Z==300)")
lua.execute("world.NetDriver=object(); keys['6'](); assert(#loads==1)")
lua.execute("commands.foxspeed('', {'10000'}); assert(movement.MaxSpeed==8000)")
lua.execute("keys['9'](); assert(#loads==1)")
lua.execute("world.NetDriver=nil; setmetatable(world,{__index=function() error('unreadable') end}); keys['6'](); assert(#loads==1)")
normal = runtime()
normal.execute("keys['9'](); keys['4'](); assert(#loads==0 and requestedScreen==nil)")
native = runtime(native_test=True)
native.execute("keys['9'](); keys['6'](); assert(loads[1].options=='game=/Script/War.SimGameMode' and loads[2].options=='game=/Script/War.SimGameMode')")
native.execute("keys['10'](); assert(not gameInput)")
native.execute('''
    world.AuthorityGameMode=object({IsA=function(_,c) return c=='/Script/War.SimGameMode' end})
    local function tech() return object({TechUnlockBits={0,GetArrayNum=function() return 1 end}}) end
    world.GameState=object({ColonialTechTree=tech(),WardenTechTree=tech(),OnRep_ColonialTechTree=function() end,OnRep_WardenTechTree=function() end,IsA=function(_,c) return c=='/Script/War.SimGameState' end})
    pawn.IsA=function(_,c) return c=='/Script/War.PlayerCharacter' end
    hud=object({IsA=function(_,c) return c=='/Script/War.WarHUD' end})
    keys['10'](); assert(gameInput and focused)
    keys['7'](); assert(collision==nil and gameInput and travelReset and travelComplete and requestedScreen==0 and stoppedFalling and fadeStopped)
    assert(viewTarget==cameraActor and not pc.bAutoManageActiveCameraTarget and attached)
    keys['2'](); assert(ignoredMove and viewTarget==cameraActor)
    local before=cameraPosition.X; heldKey='W'; loops[16](); heldKey=nil; assert(cameraPosition.X>before)
    keys['2'](); assert(viewTarget==cameraActor and not pc.bAutoManageActiveCameraTarget and attached)
    keys['4'](); assert(requestedScreen==7 and buildAll==true)
    world.AuthorityGameMode.RestartPlayer=function(_,c) assert(c==pc); pc.Pawn=pawn; restarted=true end
    pc.Pawn=nil; keys['7'](); assert(restarted and pc.Pawn==pawn and requestedScreen==0)
    requestedScreen=nil; gameInput=false; world.NetDriver=object(); keys['4'](); assert(requestedScreen==nil);  keys['10'](); assert(not gameInput)
''')
catalog = json.loads((ROOT/'maps.json').read_text(encoding='utf-8-sig'))
assert len(catalog) == 55 and len({m['path'] for m in catalog}) == 55
assert catalog[0]['path'] == '/Game/Maps/Master/DeadlandsHex'
assert all(m['path'].startswith('/Game/Maps/') and '?' not in m['path'] for m in catalog)
print('PASS: authorization, map loading, flight, teleport, speed, invalid inputs, network refusal, unreadable network state, 55-map catalog')


