from pathlib import Path
from lupa import LuaRuntime
lua=LuaRuntime()
lua.globals().install=lua.execute((Path(__file__).resolve().parents[1]/'Mods/FoxholeOfflineExplorer/Scripts/map-teleport.lua').read_text(),name='@E:/Foxhole/UE4SSOfflineExplorer/Mods/FoxholeOfflineExplorer/Scripts/map-teleport.lua')
lua.execute(r'''
local live=function() return true end
local name=function(text) return {ToString=function() return text end} end
world={IsValid=live,GetAddress=function() return worldId or 10 end,GetFName=function() return name('DeadlandsHex') end,AuthorityGameMode={IsValid=live,IsA=live}}
engine={IsValid=live,GameViewport={IsValid=live,World=world}}
FindFirstOf=function() engineSearches=(engineSearches or 0)+1;return engine end
local statics={GetPlayerController=function() return pc end}
StaticFindObject=function(path)
 if path:find('KismetSystemLibrary') then return {GetAddress=function() return 11 end} end
 if path:find('GameplayStatics') then return statics end
 if path:find('EWorldConquestMapId') then return {IsValid=live,ForEachName=function(_,cb) cb(name('EWorldConquestMapId::DeadLandsHex'),3);cb(name('EWorldConquestMapId::AcrithiaHex'),30) end} end
 return {IsValid=live,ForEachName=function(_,cb) cb(name('ESimScreen::HUD'),0);cb(name('ESimScreen::Map'),21) end}
end
pc={IsValid=live,IsLocalController=live,HasAuthority=live,Role=3,
 GetHUD=function() return {IsValid=live,GetAddress=function() return 12 end} end,
 Pawn={IsValid=live,IsA=live,GetMovementComponent=function() return {StopMovementImmediately=function() stopped=true end} end,K2_SetActorLocation=function(_,p) moved=p;return true end},GetAddress=function() return 42 end,
 ClientSetTeleport=function(_,which,enabled) assert(not enabled,'Native online travel must remain disarmed');disarmed=true end}
package.loadlib=function(_,symbol)
 if symbol=='ground_height' then return function(sys,w,x,y) assert(sys==11 and w==10 and x==120 and y==240);return groundHit or 1,320 end end
 if symbol=='explorer_map_open' then return function() return isOpen and 1 or 0 end end
 assert(symbol=='explorer_map_cursor');return function(w,c,h) assert(w==10 and c==42 and h==12);return isOpen and (region or 3) or 0,120,240 end
end
Key={M=77,ESCAPE=27};bindings={};RegisterKeyBind=function(key,cb) bindings[key]=cb end
hooks={};RegisterHook=function(path,pre,post) hooks[path]=post end
local timers={};LoopAsync=function(_,cb) timers[#timers+1]=cb end
ExecuteInGameThread=function(cb) cb() end
install(function() end);install(function() end);assert(#timers==1)
local ctx={get=function() return pc end}
local screen=hooks['/Script/War.SimPlayerController:ClientGotoScreen']
isOpen=true;screen(ctx,{get=function() return 21 end});bindings[4]();assert(stopped and moved.X==120 and moved.Z==430)
local previous=moved;groundHit=0;bindings[4]();assert(moved==previous);groundHit=nil
FoxholeMapTeleport.pc=nil;bindings[4]();assert(moved~=previous,'An open map must work after the cached controller was cleared');previous=moved
FoxholeGameThreadRuntime={frames=1};bindings[4]();previous=moved;bindings[4]();assert(moved==previous,'Live refresh must not handle the same physical click twice');FoxholeGameThreadRuntime=nil
FoxholeRegionTravel=function(n,x,y) assert(n=='AcrithiaHex' and x==120 and y==240);travelled=(travelled or 0)+1;return true end
region=30;bindings[4]();assert(travelled==1 and moved==previous,'Remote click routes travel without teleporting in old world')
world.NetDriver={IsValid=live};bindings[4]();assert(travelled==1);world.NetDriver=nil
pc.Role=1;bindings[4]();assert(travelled==1);pc.Role=3
isOpen=false;bindings[4]();assert(travelled==1,'World click cannot teleport')
FoxholeMapTeleport.arrive(world,statics,120,240);groundHit=0;assert(not timers[2]());assert(moved==previous)
groundHit=nil;assert(timers[2]());assert(moved~=previous and moved.Z==430,'Wait for terrain after travel')
previous=moved;FoxholeMapTeleport.arrive(world,statics,120,240);worldId=99;assert(timers[3]());assert(moved==previous,'Do not teleport after a second world change')
worldId=nil;isOpen=true;bindings[Key.M]();assert(FoxholeMapTeleport.pc==pc);bindings[Key.ESCAPE]();assert(not FoxholeMapTeleport.pc)
''')
print('PASS: native coordinate routing, same/remote region clicks, authority checks, terrain readiness, stale-world cancellation and map exit')


lua.execute("local before=engineSearches or 0;for i=1,120 do FoxholeMapTeleport.isOpen(pc)end;assert((engineSearches or 0)-before<=1,'Map state polling must cache the engine object')")
