from pathlib import Path
from lupa import LuaRuntime
import json
p=Path(__file__).resolve().parents[1]/"Mods/FoxholeOfflineExplorer/Scripts/native-tools.lua"
lua=LuaRuntime()
lua.execute("pawn={TeamId=255,OnRep_TeamIdNotify=function() notified=true end}; pc={Pawn=pawn,PlayerState={TeamId=-1}}; log=function() end")
helper=lua.execute('return dofile('+json.dumps(p.as_posix())+')')
helper(None,lua.globals().pc,'initialize',lua.globals().log)
lua.execute('assert(pc.PlayerState.TeamId==0 and pawn.TeamId==0 and notified); pc.PlayerState.TeamId=1; pawn.TeamId=1; notified=false')
helper(None,lua.globals().pc,'initialize',lua.globals().log)
lua.execute('assert(pc.PlayerState.TeamId==1 and pawn.TeamId==1 and not notified)')
lua.execute("""
pawn.ItemHolderItems={GetArrayNum=function() return slots or 0 end}
pawn.UniformType=255
pawn.OnRep_UniformType=function() uniformUpdated=true end
pawn.EquipmentItemHolderItems={GetArrayNum=function() return 8 end}
for i=1,8 do pawn.EquipmentItemHolderItems[i]={} end
pawn.OnRep_EquipmentItemHolderItems=function() equipmentUpdated=true end
ForEachUObject=function() end
LoadAsset=function(path)
    uniformPath=path
    return {IsValid=function() return true end,GetCDO=function() return {CodeName={ToString=function() return 'SoldierUniformC' end},UniformType=0,EquipmentSlot=7} end}
end
pc.PlayerState.TeamId=0
""")
helper(None,lua.globals().pc,'uniform',lua.globals().log)
lua.execute("assert(pawn.UniformType==0 and uniformUpdated and equipmentUpdated and pawn.EquipmentItemHolderItems[8].StackSize==1 and pawn.ItemHolderItems:GetArrayNum()==0 and uniformPath:find('BPSoldierUniformCPickup'))")
print('PASS: initialize missing standalone faction; preserve existing faction; uniform update before supplies')

lua.execute("originalGetenv=os.getenv;os.getenv=function(k)if k=='FOXHOLE_FACTION'then return desiredFaction end;return originalGetenv(k)end;desiredFaction='Warden';pc.PlayerState.TeamId=0;pawn.TeamId=0")
helper(None,lua.globals().pc,'initialize',lua.globals().log)
lua.execute("assert(pc.PlayerState.TeamId==1 and pawn.TeamId==1);desiredFaction='Colonial'")
helper(None,lua.globals().pc,'initialize',lua.globals().log)
lua.execute("assert(pc.PlayerState.TeamId==0 and pawn.TeamId==0)")
print('PASS: configured Warden and Colonial teams override previous standalone faction')
