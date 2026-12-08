from pathlib import Path
from lupa import LuaRuntime
lua=LuaRuntime()
lua.execute('''
logs={}; print=function(s) table.insert(logs,s) end
RegisterHook=function(_,a,b) pre=a; post=b end
pc={Role=3,IsValid=function() return true end, GetAddress=function() return 42 end,IsLocalController=function() return true end}
mode={IsValid=function() return true end, IsA=function() return true end}
world={AuthorityGameMode=mode,IsValid=function() return true end}
viewport={World=world,IsValid=function() return true end}
engine={GameViewport=viewport,IsValid=function() return true end}
FindFirstOf=function() return engine end
context={get=function() return pc end}
''')
lua.execute((Path(__file__).parent/'respawn-guard.lua').read_text())
lua.execute('''
pre(context); assert(pc.Role==3)
pre(context); assert(pc.Role==1)
post(context); assert(pc.Role==3)
post(context); assert(pc.Role==3)
world.NetDriver={IsValid=function() return true end}
pre(context); pre(context); assert(pc.Role==3); post(context); post(context)
world.NetDriver=nil
pc.IsLocalController=function() return false end
pre(context); pre(context); assert(pc.Role==3); post(context); post(context)
''')
print('PASS: nested role guard and restoration, network and remote-controller refusal')

