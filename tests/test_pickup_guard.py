from pathlib import Path
from lupa import LuaRuntime
lua=LuaRuntime()
lua.execute("""
print=function() end
RegisterHook=function(_,a,b) pre=a; post=b end
pawn={Role=3,IsValid=function() return true end,GetAddress=function() return 42 end,IsA=function() return true end}
pc={Pawn=pawn,IsValid=function() return true end,IsLocalController=function() return true end,HasAuthority=function() return true end}
pawn.Controller=pc
mode={IsValid=function() return true end,IsA=function() return true end}
world={AuthorityGameMode=mode,IsValid=function() return true end}
engine={GameViewport={World=world,IsValid=function() return true end},IsValid=function() return true end}
FindFirstOf=function() return engine end
context={get=function() return pawn end}
""")
lua.execute((Path(__file__).resolve().parents[1]/'Mods/FoxholeOfflineExplorer/Scripts/pickup-guard.lua').read_text())
lua.execute("""
pre(context); assert(pawn.Role==3)
pre(context); assert(pawn.Role==1)
post(context); assert(pawn.Role==3)
post(context); assert(pawn.Role==3)
world.NetDriver={IsValid=function() return true end}
pre(context); pre(context); assert(pawn.Role==3); post(context); post(context)
world.NetDriver=nil; pc.IsLocalController=function() return false end
pre(context); pre(context); assert(pawn.Role==3); post(context); post(context)
pc.IsLocalController=function() return true end; pc.Pawn={IsValid=function() return true end,GetAddress=function() return 99 end}
pre(context); pre(context); assert(pawn.Role==3); post(context); post(context)
pc.Pawn=pawn
pre(context); pre(context); assert(pawn.Role==1); post(context); post(context); assert(pawn.Role==3)
""")
print('PASS: pickup first request unchanged; nested suppression/restoration; network, remote and unrelated pawn refusal; state cleanup')
