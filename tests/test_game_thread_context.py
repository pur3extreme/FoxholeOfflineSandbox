from pathlib import Path
from lupa import LuaRuntime
p=Path(__file__).resolve().parents[1]/'Mods/FoxholeOfflineExplorer/Scripts/game-thread-context.lua'
l=LuaRuntime();l.globals().install=l.execute(p.read_text(),name='@'+p.as_posix())
l.execute(r"""
local registry=debug.getregistry();registry.IsInGameThread=false
LoadAsset=function(path) assert(registry.IsInGameThread,'not in game thread');return path,99 end
local guard=install();assert(install()==guard)
local value=guard.call(function() assert(registry.IsInGameThread);return 42 end)
assert(value==42 and registry.IsInGameThread==false)
assert(not pcall(guard.call,function() error('expected') end));assert(not registry.IsInGameThread)
assert(not pcall(LoadAsset,'off-thread'))
FoxholeGameThreadRuntime={running=true}
local a,b=guard.call(function()
 registry.IsInGameThread=false -- A nested UE4SS native hook clears its marker.
 return LoadAsset('tech-tree')
end)
assert(a=='tech-tree' and b==99 and not registry.IsInGameThread)
FoxholeGameThreadRuntime.running=false
assert(not pcall(LoadAsset,'off-thread'))
""")
print('PASS: UE4SS game-thread marker, nested-hook asset loads, original outside-scheduler refusal and error/result restoration')
