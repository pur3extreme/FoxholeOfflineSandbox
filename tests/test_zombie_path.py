from pathlib import Path
from lupa import LuaRuntime
root=Path(__file__).resolve().parents[1];lua=LuaRuntime();lua.globals().planner=lua.execute((root/'Mods/FoxholeOfflineExplorer/Scripts/zombie-path.lua').read_text())
lua.execute(r"""
local ground=function() return 0 end
local function clear(a,b)
 if (a.X<1000 and b.X>=1000) or (b.X<1000 and a.X>=1000) then return math.min(a.Y,b.Y)>=600 end
 return true
end
local job=planner.new({X=0,Y=0,Z=0},{X=3000,Y=0,Z=0},ground,clear,500,300)
local done,path
for i=1,150 do local before=job.count;done,path=job.step(3);assert(job.count-before<=3);if done then break end end
assert(done and path,'Must route around a wall')
local detour=false;local previous={X=0,Y=0,Z=0}
for _,p in ipairs(path) do assert(clear(previous,p),'Route must not cross the wall');if p.Y>=600 then detour=true end;previous=p end
assert(detour)
local blocked=planner.new({X=0,Y=0,Z=0},{X=2000,Y=0,Z=0},ground,function() return false end,500,300)
local finished,route=blocked.step(20);assert(finished and not route,'Enclosed spawns must fail without moving through walls')
local limited=planner.new({X=0,Y=0,Z=0},{X=100000,Y=0,Z=0},ground,function() return true end,500,4)
local finished,route=limited.step(10);assert(finished and not route and limited.count==4,'Search limit must bound work')
""")
print('PASS: incremental path budget, obstacle detour, unreachable and search-limit termination')
