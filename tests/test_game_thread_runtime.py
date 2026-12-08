from pathlib import Path
from lupa import LuaRuntime
p=Path(__file__).resolve().parents[1]/'Mods/FoxholeOfflineExplorer/Scripts/game-thread-runtime.lua'
l=LuaRuntime();l.globals().install=l.execute(p.read_text(),name='@'+p.as_posix())
l.execute(r"""
local now=0;local keys={};local taps={};local hooks=0;local errors={};local starts=0
package.loadlib=function(_,name)
 if name=='clock_ms' then return function() return now end end
 if name=='explorer_runtime_prepare' then return function() return 1 end end
 if name=='explorer_runtime_start' then return function() starts=starts+1;return 2 end end
 if name=='explorer_key_state' then return function(k) local tapped=taps[k];taps[k]=nil;return (keys[k] and 2 or 0)+(tapped and 1 or 0) end end
 assert(name=='explorer_key_down');return function(k) return keys[k] and 1 or 0 end
end
RegisterHook=function() error('Runtime must not depend on HUD drawing') end
ExecuteInGameThread=function(callback) hooks=hooks+1;bootstrap=callback end
local api=install(function(s) errors[#errors+1]=s end)
assert(install(function() end)==api and hooks==0)
assert(starts==0,'Do not arm native callbacks during module setup')
api.activate();api.activate();assert(hooks==0 and starts==1)
assert(errors[#errors]:find('waiting for game/window%-thread handoff'))
pump=FoxholeGameThreadPump
local calls=0
LoadAsset=function() assert(debug.getregistry().IsInGameThread);return 42 end
LoopAsync(16,function() assert(debug.getregistry().IsInGameThread);calls=calls+1;return calls==3 end)
for i=1,10 do now=now+16;pump() end
assert(calls==3 and #api.timers==0)
local stage=0
ExecuteInGameThread(function() stage=1;ExecuteInGameThread(function() stage=2 end) end)
now=now+16;pump();assert(stage==1)
now=now+16;pump();assert(stage==2)
local normal,shifted=0,0
RegisterKeyBind(65,function() normal=normal+1 end)
RegisterKeyBind(65,{16},function() shifted=shifted+1 end)
keys[65]=true;keys[16]=true;now=now+16;pump();assert(normal==0 and shifted==1)
now=now+16;pump();assert(shifted==1)
keys[16]=false;now=now+16;pump();assert(normal==0,'Releasing a modifier must not repeat the held key')
keys[65]=false;keys[16]=false;now=now+16;pump()
keys[65]=true;now=now+16;pump();assert(normal==1)
keys[65]=false;now=now+16;pump()
taps[65]=true;now=now+16;pump();assert(normal==2,'A short tap between polls must survive')
now=now+16;pump();assert(normal==2)
api.consoleActive=function()return consoleOpen end
consoleOpen=true
keys[65]=true;now=now+16;pump();assert(api.inputBlocked and normal==2)
consoleOpen=false;now=now+16;pump();assert(not api.inputBlocked and normal==2)
keys[65]=false;now=now+16;pump()
taps[65]=true;now=now+16;pump();assert(normal==3)
FoxholeBuildingSaves={fileDialogActive=function()return dialogOpen end}
ExecuteInGameThread(function() dialogOpen=true end)
taps[65]=true;now=now+16;pump();assert(api.inputBlocked and normal==3)
keys[65]=true;now=now+16;pump();assert(api.inputBlocked and normal==3)
dialogOpen=false;taps[65]=true;now=now+16;pump();assert(api.inputBlocked and normal==3)
now=now+16;pump();assert(not api.inputBlocked and normal==3)
keys[65]=false;now=now+16;pump()
taps[65]=true;now=now+16;pump();assert(normal==4)
for _,windowsKey in ipairs({0x5b,0x5c}) do
 keys[windowsKey]=true;taps[65]=true;now=now+16;pump()
 assert(api.inputBlocked and normal==4)
 keys[windowsKey]=false;taps[65]=true;now=now+16;pump()
 assert(api.inputBlocked and normal==4)
 now=now+16;pump();assert(not api.inputBlocked and normal==4)
end
LoopAsync(1,function() error('expected test failure') end)
now=now+16;pump();assert(#api.timers==0 and #errors==3)
LoopAsync(1,function() LoopAsync(1,function() nested=true;return true end);return true end)
now=now+16;pump();assert(not nested and #api.timers==1)
now=now+16;pump();assert(nested and #api.timers==0)
local saved,exported=0,0
RegisterKeyBind(83,{17},function()saved=saved+1 end)
RegisterKeyBind(83,{17,16},function()exported=exported+1 end)
keys[83]=true;keys[17]=true;keys[16]=true;now=now+16;pump();assert(saved==0 and exported==1,'Ctrl+Shift+S must not also save')
keys[83]=false;keys[17]=false;keys[16]=false;now=now+16;pump()
local originalOpen=io.open;io.open=function()return {write=function()end,close=function()end}end
api.beginProfile(5)
LoopAsync(1,function()now=now+3;return true end)
now=now+16;pump()
local rows=api.endProfile();assert(#rows==1 and rows[1].calls==1 and rows[1].totalMs==3)
io.open=originalOpen
local savedBindings=api.bindings
RegisterKeyBind(122,function()api.bindings={} end)
RegisterKeyBind(123,function()error('The replaced table must not continue dispatching')end)
keys[122]=true;keys[123]=true;now=now+16;pump()
assert(not api.running and #api.bindings==0,'Opening a menu must not wedge the scheduler')
keys[122]=false;keys[123]=false;api.bindings=savedBindings;api.groupBindings=nil
LoopAsync(1,function()afterMenu=true;return true end);now=now+16;pump();assert(afterMenu)
for i=1,10000 do now=now+16;pump() end
assert(hooks==0 and #api.queue==0 and not api.running)
""")
print('PASS: single game-thread pump, bounded timers/queues, nested dispatch, cancellation/errors, key modifiers and held-key debounce')
