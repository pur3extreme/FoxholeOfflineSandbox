from pathlib import Path
from lupa import LuaRuntime
import json
p=Path(__file__).resolve().parents[1]/'Mods/FoxholeOfflineExplorer/Scripts/native-tech.lua'
lua=LuaRuntime()
lua.execute('''
function valid() return true end
mode={IsValid=valid,IsA=valid}
gs={IsValid=valid,OnRep_ColonialTechTree=function() colonialNotified=true end,OnRep_WardenTechTree=function() wardenNotified=true end}
spawns=0
world={IsValid=valid,AuthorityGameMode=mode,GameState=gs,SpawnActor=function()
 spawns=spawns+1; return {IsValid=valid,TechUnlockBits={0,0,GetArrayNum=function() return 2 end}}
end}
pc={IsLocalController=valid,HasAuthority=valid}
LoadAsset=function() return {IsValid=valid} end
log=function() end
''')
apply=lua.execute('return dofile('+json.dumps(p.as_posix())+')')
apply(lua.globals().world,lua.globals().pc,lua.globals().log)
apply(lua.globals().world,lua.globals().pc,lua.globals().log)
lua.execute('assert(spawns==2 and colonialNotified and wardenNotified); assert(gs.ColonialTechTree.TechUnlockBits[1]==4294967295 and gs.WardenTechTree.TechUnlockBits[2]==4294967295); world.NetDriver={IsValid=valid}')
try:
 apply(lua.globals().world,lua.globals().pc,lua.globals().log)
 raise AssertionError('network accepted')
except Exception as e:
 assert 'requires native standalone authority' in str(e)
print('PASS: missing faction tech actors initialized, existing actors reused, all words unlocked, callbacks run, network refused')
