-- Opt-in measurements of serialized Lua callbacks; no extra sampling timer.
return function(log)
 local runtime=_G.FoxholeGameThreadRuntime
 if runtime.profilerInstalled then return end
 RegisterConsoleCommandHandler('foxprofile',function(_,args,output)
  local arg=(args or {})[1]
  if arg=='stop' then runtime.endProfile() else runtime.beginProfile(tonumber(arg) or 30) end
  if output then output:Log('Lua profiler: '..(arg=='stop' and 'stopped' or 'capturing; report is sandbox-performance.csv beside main.lua')) end
  return true
 end)
 runtime.profilerInstalled=true
end
