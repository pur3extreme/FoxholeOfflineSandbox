from pathlib import Path
from lupa import LuaRuntime
root=Path(__file__).resolve().parents[1]
lua=LuaRuntime()
lua.globals().install=lua.execute((root/'Mods/FoxholeOfflineExplorer/Scripts/placement-tooltip.lua').read_text())
lua.execute('''
local function obj(t) t=t or {}; t.IsValid=function() return true end; t.GetAddress=function() return t end; return t end
world=obj{AuthorityGameMode=obj{IsA=function() return true end}}
engine=obj{GameViewport=obj{World=world},SmallFont=obj()}
FindFirstOf=function() return engine end
StaticFindObject=function() return obj{ForEachName=function(_,cb) cb({ToString=function() return 'EPlacementStatus::Obstructed' end},2); cb({ToString=function() return 'EPlacementStatus::Valid' end},0) end} end
hooks={}; RegisterHook=function(name,pre,post) hooks[name]={pre,post} end
local function param(v) return {get=function() return v end} end
hit=obj{GetName=function() return 'StorageBox' end,IsA=function() return false end}
ghost=obj{PlacementHitActor={Get=function() return hit end}}
hud=obj{Canvas=obj{K2_DrawText=function(_,font,text) drawn=text end}}
pc=obj{BuildGhost=ghost,Role=3,IsLocalController=function() return true end,HasAuthority=function() return true end,GetHUD=function() return hud end,GetMousePosition=function(_,x,y) x[1]=100; y[1]=200; return true end}
install(function(s) if s:find('failed') then error(s) end end)
local status=hooks['/Script/War.SimPlayerController:ClientShowPlacementStatus'][1]
local draw=hooks['/Script/Engine.HUD:ReceiveDrawHUD'][2]
status(param(pc),param(2)); draw(param(hud),param(1920),param(1080))
assert(drawn=='Placement: Obstructed\\nUnder cursor: Storage Box')
drawn=nil; ghost.bHidden=true; draw(param(hud),param(1920),param(1080)); assert(not drawn)
ghost.bHidden=false; status(param(pc),param(0)); draw(param(hud),param(1920),param(1080)); assert(not drawn)
status(param(pc),param(2)); world.NetDriver=obj(); draw(param(hud),param(1920),param(1080)); assert(not drawn)
''')
print('PASS: native reason, separately labelled actor, valid/hidden/network suppression')

