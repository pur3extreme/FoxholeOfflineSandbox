from pathlib import Path
from lupa import LuaRuntime
p=Path(__file__).resolve().parents[1]/'Mods/FoxholeOfflineExplorer/Scripts/runway-restoration.lua'
l=LuaRuntime();l.execute("""
local function object(id)return {IsValid=function()return true end,GetAddress=function()return id end}end
world=object(1);other=object(2);current=world;pc=object(3)
FindFirstOf=function()return {IsValid=function()return true end,GameViewport={IsValid=function()return true end,World=current}}end
dofile=function()return function()return {call=function(f,...)return f(...)end}end end
timers={};LoopAsync=function(ms,cb)assert(ms==1000);timers[#timers+1]=cb end
""");l.globals().api=l.execute(p.read_text(),name='@'+p.as_posix());l.execute("""
calls=0;api.apply=function()calls=calls+1;if calls<3 then return 0,0 elseif calls==3 then return 1,1 else return 0,1 end end
api.watch(world,pc,function()end);api.watch(world,pc,function()end);assert(calls==1 and #timers==1)
assert(not timers[1]());assert(not timers[1]());assert(calls==3,'Late runway must be restored')
for i=1,3 do assert(not timers[1]())end
assert(timers[1]() and not api.ticket,'Watcher stops after stable completion')
api.apply=function()calls=calls+1;return 0,0 end;calls=0
api.watch(world,pc,function()end);for i=1,43 do assert(not timers[2]())end
assert(timers[2]() and calls==45,'No-runway region must stop bounded polling')
api.watch(world,pc,function()end);current=other;assert(timers[3]() and not api.ticket,'Region change cancels watcher')
""");print('PASS: late runway retry, duplicate watcher suppression, stable completion, bounded empty-region wait and region cancellation')
