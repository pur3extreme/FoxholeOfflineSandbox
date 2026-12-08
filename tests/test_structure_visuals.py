from pathlib import Path
from lupa import LuaRuntime
lua=LuaRuntime()
lua.globals().repair=lua.execute((Path(__file__).resolve().parents[1]/'Mods/FoxholeOfflineExplorer/Scripts/structure-visuals.lua').read_text())
lua.execute("""
local live=function() return true end
local mesh={IsValid=live,SetHiddenInGame=function(_,v) hidden=v end,SetVisibility=function(_,v) visible=v end}
local list={ForEach=function(_,cb) cb(1,{get=function() return mesh end}) end}
local visibility={IsValid=live,Meshes=list,AnimatedMeshes=list,SetComponentTickEnabled=function(_,v) visibilityTick=v end}
local stealth={IsValid=live,SetComponentTickEnabled=function(_,v) stealthTick=v end}
local a={IsA=live,Health=0,MaxHealth=400,MeshVisibilityComponent=visibility,StealthComponent=stealth,
OnRep_TeamIdNotify=function(self) assert(self.TeamId==1); teamRefreshed=true end,
OnRep_Health=function(self) assert(self.Health==400); healthRefreshed=true end,
SetActorHiddenInGame=function(_,v) actorHidden=v end}
repair(a,{Pawn={TeamId=1}})
assert(teamRefreshed and healthRefreshed and a.bCanBeHidden==false)
assert(visible and hidden==false and actorHidden==false and visibilityTick==false and stealthTick==false)
a.Health=200; a.OnRep_Health=function(self) assert(self.Health==200) end
repair(a,{Pawn={TeamId=1}})
""")
print('PASS: native team/health initialization, defensive mesh visibility, offline hiding disabled, existing health preserved')
