from pathlib import Path
from lupa import LuaRuntime
p=Path(__file__).resolve().parents[1]/'Mods/FoxholeOfflineExplorer/Scripts/region-recovery.lua'
l=LuaRuntime();l.globals().make=l.execute(p.read_text(),name='@'+p.as_posix())
l.execute(r"""
local function object(n) return {IsValid=function() return true end,GetAddress=function() return n end} end
local old=object(1)
local world=object(2);world.GetFName=function() return {ToString=function() return region end} end
world.AuthorityGameMode=object(3);world.AuthorityGameMode.IsA=function() return nativeMode end
local pc=object(4);pc.IsLocalController=function() return true end;pc.HasAuthority=function() return true end
pc.GetHUD=function() return hud end
local statics={GetPlayerController=function() return pc end}
local timers={};local work={};local logs={};local recovered=0;local runways=0
dofile=function(path) assert(path:find('runway%-restoration.lua$'));return {watch=function(w,c)assert(w==world and c==pc and recovered>runways);runways=runways+1 end}end
LoopAsync=function(ms,callback) assert(ms==500);timers[#timers+1]=callback end
ExecuteInGameThread=function(callback) work[#work+1]=callback end
local function drain() local w=work;work={};for _,fn in ipairs(w) do fn() end end
local api=make(function() return world,statics end,function(w,s) assert(w==world and s==statics);recovered=recovered+1 end,function(s) logs[#logs+1]=s end)
local arrived=0
api.watch(old,{name='AcrithiaHex'},function(w,s) assert(recovered==1 and w==world and s==statics);arrived=arrived+1 end)
region='DeadlandsHex';nativeMode=true;hud=object(5)
timers[1]();drain();assert(recovered==0,'Old region must not count as travel success')
region='AcrithiaHex';nativeMode=false;timers[1]();drain();assert(recovered==0)
nativeMode=true;hud=nil;timers[1]();drain();assert(recovered==0)
hud=object(5);timers[1]();drain();assert(recovered==1 and api.readyWorld==2 and not api.pending and arrived==0)
drain();assert(arrived==1,'Arrival runs after queued initialization work')
assert(timers[1]());assert(recovered==1 and runways==1)
api.watch(old,{name='OtherHex'});local superseded=timers[2]
api.watch(old,{name='AcrithiaHex'});assert(superseded())
timers[3]();drain();assert(recovered==2 and runways==2,'Each region must recover player and runway, not only startup')
""")
print('PASS: requested-region verification, native/controller/HUD readiness, repeated travel recovery and superseded-request cancellation')
