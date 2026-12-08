from pathlib import Path
from lupa import LuaRuntime
root=Path(__file__).resolve().parents[1]/'Mods/FoxholeOfflineExplorer/Scripts'
lua=LuaRuntime(unpack_returned_tuples=True)
lua.execute("""
local function yes() return true end
world={IsValid=yes,GetAddress=function() return 10 end,AuthorityGameMode={IsValid=yes,IsA=yes}}
engine={IsValid=yes,GameViewport={IsValid=yes,World=world}}
pc={IsValid=yes,IsLocalController=yes,HasAuthority=yes,Role=3,GetAddress=function() return 5 end}
actor={IsValid=yes,IsA=yes,GetAddress=function() return 2 end,GetFullName=function() return 'Facility' end,ModificationMask=4}
character={IsValid=yes,GetAddress=function() return 3 end,Controller=pc}
pc.Pawn=character
slot={IsValid=yes,GetAddress=function() return 4 end,GetOwner=function() return actor end}
FindFirstOf=function() return engine end
package.loadlib=function(_,name)
 if name=='prepare_upgrade_eligibility' then return function(w,p,c) assert(w==10 and p==5 and c==3);return 1 end end
 if name=='prepare_modifications' then return function(a) assert(a==2);cleared=(cleared or 0)+1;return 4 end end
 if name=='apply_modification' then return function(a,s,t) assert(a==2 and s==4 and t==44);applied=(applied or 0)+1;return 1 end end
 error(name)
end
RegisterHook=function(name,pre,post) assert(name=='/Script/War.SimCharacter:ServerModifyStructure');hook={pre,post} end
log=function() end
arg=function(v) return {get=function() return v end} end
""")
lua.globals().api=lua.execute((root/'modification-upgrades.lua').read_text(),name='@'+(root/'modification-upgrades.lua').as_posix())
lua.execute("""
api.prepare(world,pc,actor,log);assert(cleared==1)
hook[1](arg(character),arg({}),arg(slot),arg(44),arg(0));assert(cleared==2);hook[2](arg(character));assert(applied==1)
assert(FoxholeModificationUpgrades.costHook)
world.NetDriver={IsValid=function() return true end}
hook[1](arg(character),arg({}),arg(slot),arg(44),arg(0));hook[2](arg(character));assert(applied==1)
assert(not pcall(api.prepare,world,pc,actor,log))
world.NetDriver=nil
FoxholeBuildingSaves={busy=true}
hook[1](arg(character),arg({}),arg(slot),arg(44),arg(0));hook[2](arg(character));assert(applied==1)
FoxholeBuildingSaves=nil
hook[1](arg(character),arg({}),arg(slot),arg(44),arg(0))
world.NetDriver={IsValid=function() return true end}
hook[2](arg(character));assert(applied==1 and next(FoxholeModificationUpgrades.frames)==nil)
""")
print('PASS: modification completion, request-time cost clearing, request argument order, network and save-load guards, context recheck')
