from pathlib import Path
from lupa import LuaRuntime
root=Path(__file__).resolve().parents[1]/'Mods/FoxholeOfflineExplorer/Scripts'
lua=LuaRuntime(unpack_returned_tuples=True)
create=lua.execute((root/'structure-create.lua').read_text(),name='@'+(root/'structure-create.lua').as_posix())
lua.execute('''
local function yes() return true end
logs={}
FoxholeStructureUpgrades={installed=true,inputRevision=21}
FoxholeBaseRequirements={readyWorld=true}
local actor={IsValid=yes,GetAddress=function() return 99 end,GetFullName=function() return 'Fort' end}
FindAllOf=function() return {actor} end
cls={GetAddress=function() return 5 end}
cdo={GetClass=function() return cls end}
-- UE4SS on the new client raised a function as the SpawnActor error.
errfn=function() error(errfn) end
world={IsValid=yes,AuthorityGameMode={IsValid=yes,IsA=yes},GetAddress=function() return 1 end,SpawnActor=function() error(errfn) end}
pc={IsLocalController=yes,HasAuthority=yes,Role=3,GetAddress=function() return 2 end}
package.loadlib=function(_,sym) if sym=='spawn_deferred' then return function() return 99 end end; return function() finished=true;return 1 end end
dofile=function() return function() error('visuals broke') end end
''')
log=lua.eval('function(s) logs[#logs+1]=s end')
name=lua.eval("function(s) return {ToString=function() return s end} end")
g=lua.globals()
a=create(g.world,g.pc,g.cdo,name('FortT2'),lua.table(X=1,Y=2,Z=3),lua.table(Pitch=0,Yaw=0,Roll=0),False,log,None)
assert a.GetAddress(a)==99 and g.finished
text='\n'.join(g.logs.values())
assert 'using native deferred spawn' in text and 'function error from' in text and 'Structure visuals setup failed' in text and 'Placed finished local structure' in text, text
print('PASS: finished structures fall back to native deferred spawn and survive cosmetic setup failures')
