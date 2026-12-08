from pathlib import Path
from lupa import LuaRuntime
root=Path(__file__).resolve().parents[1]
lua=LuaRuntime(unpack_returned_tuples=True)
lua.execute(r"""
local function live(t)t=t or {};t.IsValid=function()return true end;return t end
world=live{GetAddress=function()return 10 end,AuthorityGameMode=live{IsA=function()return true end}}
pc=live{IsLocalController=function()return true end,HasAuthority=function()return true end}
engine=live{GameViewport=live{World=world}}
manager=live{SunAngle=208,SunSpeed=1,NightSunSpeed=2,bIsNight=false,GetAddress=function()return 20 end}
manager.OnRep_SunAngleQuantized=function()assert(onGameThread,'Clock change ran on the console thread');manager.bIsNight=manager.SunAngle<180 end
FindFirstOf=function(name)if name=='GameEngine'then return engine end;assert(name=='DayNightCycleManager');return manager end
StaticFindObject=function()return{GetPlayerController=function()return pc end}end
commands={};queue={};logs={}
RegisterConsoleCommandHandler=function(name,fn)commands[name]=fn end
ExecuteInGameThread=function(fn)queue[#queue+1]=fn end
local original=dofile
dofile=function(path)
 if path:find('game-thread-context.lua',1,true)then return function()return{call=function(fn,...)onGameThread=true;local result=table.pack(pcall(fn,...));onGameThread=false;if not result[1]then error(result[2])end;return table.unpack(result,2,result.n)end}end end
 return original(path)
end
package.loadlib=function(_,symbol)assert(symbol=='visibility_radius');return function()radiusCalls=(radiusCalls or 0)+1;return 1,1500,-1 end end
output={Log=function(_,s)lastOutput=s end}
function drain()local q=queue;queue={};for _,fn in ipairs(q)do fn()end end
""")
lua.globals().cycle=lua.execute((root/'Mods/FoxholeOfflineExplorer/Scripts/day-night.lua').read_text(),name='@'+str(root/'Mods/FoxholeOfflineExplorer/Scripts/day-night.lua'))
lua.execute(r"""
cycle.install(function(s)logs[#logs+1]=s end)
commands.night(nil,{},output);assert(manager.SunAngle==208 and #queue==1);drain()
assert(manager.SunAngle==90 and manager.bIsNight and manager.SunSpeed==0 and manager.NightSunSpeed==0)
local c={bReduceRangeAtNight=true}
assert(cycle.rangeLimit(c,world)==1500);assert(cycle.rangeLimit(c,world)==1500 and radiusCalls==1)
assert(cycle.rangeLimit({bReduceRangeAtNight=false},world)==nil)
commands.day(nil,{},output);drain();assert(manager.SunAngle==270 and not manager.bIsNight)
assert(cycle.rangeLimit(c,world)==nil)
commands.day(nil,{'extra'},output);assert(lastOutput=='Usage: day' and #queue==0)
world.NetDriver={IsValid=function()return true end};commands.night(nil,{},output);drain();assert(manager.SunAngle==270 and logs[#logs]:find('standalone',1,true))
""")
print('PASS: queued day/night commands, native phase/clock hold, night-only per-defense limits, cached radius, usage and network refusal')
