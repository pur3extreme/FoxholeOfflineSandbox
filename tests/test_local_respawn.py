from pathlib import Path
from lupa import LuaRuntime

script = Path(__file__).resolve().parents[1] / 'Mods/FoxholeOfflineExplorer/Scripts/local-respawn.lua'
lua = LuaRuntime()
lua.execute("""
local function object(address)
 return {IsValid=function()return true end,GetAddress=function()return address end}
end
world=object(1);mode=object(2);pc=object(3);pawn=object(4)
world.AuthorityGameMode=mode
mode.IsA=function(_,class)return class=='/Script/War.SimGameMode' end
pawn.IsA=function(_,class)return class=='/Script/War.SimCharacter' end
pawn.Health=0;pc.Pawn=pawn
pc.IsLocalController=function()return true end
pc.HasAuthority=function()return true end
engine=object(5);engine.GameViewport=object(6);engine.GameViewport.World=world
FindFirstOf=function()return engine end
StaticFindObject=function()return {GetPlayerController=function()return pc end} end
RegisterHook=function(_,_,after)post=after end
ctx={get=function()return pc end}
timers={}
pawn.K2_DestroyActor=function()removed=true end
LoopAsync=function(delay,callback)assert(delay==4500 or delay==500);timers[#timers+1]=callback end
""")
lua.globals().respawn = lua.execute(script.read_text(), name='@' + script.as_posix())
lua.execute("""
count=0
respawn.install(function(w,_,controller)assert(w==world and controller==pc);count=count+1 end,error)
post(ctx);post(ctx);assert(#timers==1 and count==0)
assert(timers[1]()==true and count==1)
pawn.Health=100;assert(timers[2]()==false and count==1)
pc.Pawn=nil;assert(timers[2]()==false and count==2 and removed)
pc.Pawn=pawn;pawn.Health=100;post(ctx);assert(timers[3]()==true and count==2)
pawn.Health=0;post(ctx)
engine.GameViewport.World={IsValid=function()return true end,GetAddress=function()return 7 end,AuthorityGameMode=mode}
assert(timers[4]()==true and count==2)
engine.GameViewport.World=world;world.NetDriver={IsValid=function()return true end}
post(ctx);assert(#timers==4)
""")
print('PASS: automatic local death recovery waits for the hook to unwind and rejects duplicate, healthy, stale-world and network cases')
