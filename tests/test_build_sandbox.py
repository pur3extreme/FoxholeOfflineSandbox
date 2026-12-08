from pathlib import Path
from lupa import LuaRuntime
import json
p=Path(__file__).resolve().parents[1]/'Mods/FoxholeOfflineExplorer/Scripts/build-sandbox.lua'
lua=LuaRuntime()
lua.execute('''
function valid() return true end
mode={IsValid=valid,IsA=function() return true end}
world={IsValid=valid,AuthorityGameMode=mode,GetAddress=function()return 1 end}
pc={GetAddress=function()return 2 end,IsValid=valid,IsLocalController=valid,HasAuthority=valid,Role=3}
cleared=0;restored=0
package.loadlib=function(_,name) return function(w,p) if name=='track_validation_enable' then assert(w==1 and p==2);surfacePassCalls=(surfacePassCalls or 0)+1;return 1 end;if name=='pipe_validation_enable' then assert(w==1 and p==2);pipePassCalls=(pipePassCalls or 0)+1;return 1 end;if name=='clear_base_requirements' then cleared=cleared+1;return 2 end;restored=restored+1;return 1 end end
structure={GetAddress=function() return 100 end,IsValid=valid,IsA=valid,GetFullName=function() return 'Default__Structure' end,ValidBuildTools=8,TechID=42,MaxBuildDistance=500,PlacementRadius=123}
instance={IsValid=valid,IsA=valid,GetFullName=function() return 'Structure_Instance' end,ValidBuildTools=8,TechID=42}
StaticFindObject=function(path) return {IsValid=valid,ForEachName=function(self,cb)
 local enum=path:match('%.([^%.]+)$'); local member=enum=='EBuildTool' and 'Hammer' or 'None'
 cb({ToString=function() return enum..'::'..member end},enum=='EBuildTool' and 1 or 0)
end} end
ForEachUObject=function(cb) cb(structure); cb(instance) end
LoopAsync=function(ms,cb) tick=cb end
ExecuteInGameThread=function(cb) cb() end
FindFirstOf=function() return {IsValid=valid,GameViewport={IsValid=valid,World=world}} end
log=function() end
''')
apply=lua.execute('return dofile('+json.dumps(p.as_posix())+')')
apply(lua.globals().world,lua.globals().pc,lua.globals().log)
apply(lua.globals().world,lua.globals().pc,lua.globals().log)
lua.execute('assert(structure.ValidBuildTools==1 and structure.TechID==0 and structure.PlacementRadius==123 and structure.MaxBuildDistance==1000000000); assert(instance.ValidBuildTools==8 and instance.TechID==42); assert(cleared==1 and surfacePassCalls==2 and pipePassCalls==2); world.NetDriver={IsValid=valid}; tick(); assert(structure.ValidBuildTools==8 and structure.TechID==42 and structure.MaxBuildDistance==500 and restored==1)')
try:
 apply(lua.globals().world,lua.globals().pc,lua.globals().log)
 raise AssertionError('network world accepted')
except Exception as e:
 assert 'requires native standalone authority' in str(e)
print('PASS: hammer mask, tech cleared, placement preserved, instances untouched, repeated apply restores originals, network refused')

