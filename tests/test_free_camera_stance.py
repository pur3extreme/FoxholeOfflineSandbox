from pathlib import Path
from lupa import LuaRuntime
root=Path(__file__).resolve().parents[1]
lua=LuaRuntime();lua.globals().stance=lua.execute((root/'Mods/FoxholeOfflineExplorer/Scripts/free-camera-stance.lua').read_text(),name='@'+(root/'Mods/FoxholeOfflineExplorer/Scripts/free-camera-stance.lua').as_posix())
lua.execute(r'''
local function obj(n) return {IsValid=function() return true end,GetAddress=function() return n end} end
local function name(s) return {ToString=function() return s end} end
FName=name
local world=obj(1);local pc=obj(2);local pawn=obj(3)
pc.IsLocalController=function() return true end;pc.HasAuthority=function() return true end
local mappings={{ActionName=name('Toggle Crouch')},{ActionName=name('Toggle Prone')},{ActionName=name('Other C action')}}
local settings=obj(4);settings.ActionMappings=mappings
mappings.ForEach=function(_,fn) for i=1,3 do fn(i,{get=function() return mappings[i] end}) end end
settings.ForceRebuildKeymaps=function() rebuilt=(rebuilt or 0)+1 end
StaticFindObject=function() return settings end
package.loadlib=function(_,symbol) assert(symbol=='explorer_stand');return function(w,c,p) assert(w==1 and c==2 and p==3);standing=(standing or 0)+1;return 0 end end
stance.enter(world,pc,pawn,false)
assert(standing==1 and rebuilt==1)
assert(mappings[1].ActionName:ToString()=='Explorer Free Camera Toggle Crouch')
assert(mappings[2].ActionName:ToString()=='Explorer Free Camera Toggle Prone')
assert(mappings[3].ActionName:ToString()=='Other C action')
stance.leave();assert(rebuilt==2 and mappings[1].ActionName:ToString()=='Toggle Crouch' and mappings[2].ActionName:ToString()=='Toggle Prone')
stance.enter(world,pc,pawn,true);assert(standing==1,'Never stand a seated character')
mappings[2].ActionName=name('Changed elsewhere');stance.leave();assert(mappings[2].ActionName:ToString()=='Changed elsewhere')
world.NetDriver=obj(5);assert(not pcall(stance.enter,world,pc,pawn,false));assert(standing==1)
''')
# Guard native transition addresses against the installed executable.
import pefile,re
p=pefile.PE(r'E:\Foxhole\OfflineClient\War\Binaries\Win64\War-Win64-Shipping.exe',fast_load=True)
s=(root/'Native/vehicle-native.cpp').read_text().split('int explorer_stand(void* L)')[1]
for label,offset in [('uncrouch',0xab8510),('unprone',0xab8570)]:
 expected=bytes(int(x,16) for x in re.search(label+r'\[\]=\{([^}]+)\}',s)[1].split(','))
 assert p.get_data(offset,len(expected))==expected
print('PASS: stand on free-camera entry, scoped stance-action blocking/restoration, seated/network guards and native transition signatures')
