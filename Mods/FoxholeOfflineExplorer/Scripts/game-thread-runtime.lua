-- All explorer timers, queued work and key callbacks share the game/window thread.
-- UE4SS 3.0.1's async -> ExecuteInGameThread path creates a Lua coroutine per
-- dispatch and races the shared collector. Do not use that path for polling.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
return function(log)
 if _G.FoxholeGameThreadRuntime and _G.FoxholeGameThreadRuntime.revision==7 then return _G.FoxholeGameThreadRuntime end
 local clock=assert(package.loadlib(directory..'foxhole-world-v20-r3.dll','clock_ms'))
 local keyDown=assert(package.loadlib(directory..'foxhole-vehicle-v19-r3.dll','explorer_key_down'))
 local keyState=assert(package.loadlib(directory..'foxhole-vehicle-v22-r3.dll','explorer_key_state'))
 local gameContext=dofile(directory..'game-thread-context.lua')()
 local prepare=assert(package.loadlib(directory..'foxhole-scheduler-v3-r3.dll','explorer_runtime_prepare'))
 local start=assert(package.loadlib(directory..'foxhole-scheduler-v3-r3.dll','explorer_runtime_start'))
 assert(prepare()==1,'Explorer main Lua state unavailable')
 local api=_G.FoxholeGameThreadRuntime or {timers={},queue={},bindings={},last=-1,running=false,frames=0}
 api.revision=7
 local function invoke(fn)
  local profile=api.profile
  local started=profile and clock()
  local ok,result=pcall(gameContext.call,fn)
  if profile then
   local elapsed=math.max(0,clock()-started)
   local row=profile.rows[fn]
   if not row then
    local info=debug.getinfo(fn,'S');row={source=info.source,line=info.linedefined,calls=0,totalMs=0,maxMs=0};profile.rows[fn]=row
   end
   row.calls=row.calls+1;row.totalMs=row.totalMs+elapsed;row.maxMs=math.max(row.maxMs,elapsed)
  end
  if not ok then
   if type(result)=='function' then local _,detail=pcall(result);result=detail end
   log('Game-thread callback failed: '..tostring(result))
  end
  return ok,result
 end
 local function fileDialogActive()
  local saves=_G.FoxholeBuildingSaves
  return saves and saves.fileDialogActive and saves.fileDialogActive() or false
 end
 local function pump()
  local now=clock()
  if api.running or now-api.last<8 then return end
  api.last=now;api.running=true;api.frames=api.frames+1
  local wasDialogOpen=api.fileDialogOpen
  api.fileDialogOpen=fileDialogActive()
  local wasWindowsDown=api.windowsDown
  api.windowsDown=keyDown(0x5b)==1 or keyDown(0x5c)==1
  api.inputBlocked=(api.consoleActive and api.consoleActive()) or api.fileDialogOpen or wasDialogOpen
   or api.windowsDown or wasWindowsDown or false
  -- Snapshot queues so nested dispatch waits for the next HUD update.
  local work=api.queue;api.queue={}
  for _,fn in ipairs(work) do invoke(fn) end
  -- Save/load requests can open the dialog from the queued callbacks above.
  api.fileDialogOpen=api.fileDialogOpen or fileDialogActive()
  api.inputBlocked=api.inputBlocked or api.fileDialogOpen
  local input={}
  local modifiers={}
  local function modifierDown(key)
   if modifiers[key]==nil then modifiers[key]=keyDown(key)==1 end
   return modifiers[key]
  end
  local bindings=api.bindings
  local count=#bindings
  if api.groupBindings~=api.bindings or api.groupCount~=count then
   api.groupBindings=api.bindings;api.groupCount=count;api.groups={}
   for _,binding in ipairs(api.bindings) do
    local group=api.groups[binding.key] or {};api.groups[binding.key]=group
    group[#group+1]=binding
   end
  end
  for i=1,count do
   -- A menu may replace the binding table from a callback. Defer the new
   -- table until the next pump and never walk beyond a shortened old table.
   if api.bindings~=bindings then break end
   local binding=bindings[i]
   if not binding then break end
   local state=input[binding.key]
   if state==nil then state=keyState(binding.key);input[binding.key]=state end
   local physical=(state & 2)~=0
   local down=physical or (state & 1)~=0
   for _,modifier in ipairs(binding.modifiers) do down=down and modifierDown(modifier) end
   -- More specific chords own the press (Ctrl+Shift+S overrides Ctrl+S).
   if down then
    for _,other in ipairs(api.groups[binding.key]) do
     if other.key==binding.key and #other.modifiers>#binding.modifiers then
      local matches=true
      for _,modifier in ipairs(other.modifiers) do matches=matches and modifierDown(modifier) end
      if matches then down=false;break end
     end
    end
   end
   local pressed=down and not binding.held and not api.inputBlocked;binding.held=physical
   if pressed then invoke(binding.callback) end
  end
  count=#api.timers
  for i=1,count do
   local timer=api.timers[i]
   if now>=timer.next then
    timer.next=now+timer.delay
    local ok,finished=invoke(timer.callback)
    timer.finished=not ok or finished==true
   end
  end
  for i=count,1,-1 do if api.timers[i].finished then table.remove(api.timers,i) end end
  api.running=false
  if api.profile and clock()>=api.profile.finish then api.endProfile() end
 end
 function api.beginProfile(seconds)
  seconds=math.max(5,math.min(120,tonumber(seconds) or 30))
  api.profile={rows={},start=clock(),finish=clock()+seconds*1000}
  log('Lua profiler started for '..seconds..' seconds; use the sandbox normally.')
 end
 function api.endProfile()
  local profile=api.profile;if not profile then return end;api.profile=nil
  local rows={};for _,row in pairs(profile.rows) do rows[#rows+1]=row end
  table.sort(rows,function(a,b)return a.totalMs>b.totalMs end)
  local path=directory..'sandbox-performance.csv'
  local file=io.open(path,'w')
  if file then
   file:write('source,line,calls,total_ms,max_ms,mean_ms\n')
   for _,row in ipairs(rows) do
    file:write(string.format('%q,%d,%d,%.3f,%.3f,%.3f\n',row.source,row.line,row.calls,row.totalMs,row.maxMs,row.totalMs/math.max(1,row.calls)))
   end
   file:close()
  end
  log('Lua profiler complete ('..(clock()-profile.start)..' ms). Report: '..path)
  for i=1,math.min(6,#rows) do local row=rows[i];log(string.format('Profile %s:%d calls=%d total=%.1fms max=%.1fms',row.source,row.line,row.calls,row.totalMs,row.maxMs))end
  return rows
 end
 -- A single native timer drives this persistent Lua function on the window's
 -- game thread. It works in the main menu/loading UI as well as in gameplay.
 FoxholeGameThreadPump=pump
 function api.activate()
  if api.activated then return end
  api.activated=true
  local status=start()
  if status==1 then log('Game-thread scheduler active before gameplay HUD.')
  elseif status==2 then log('Game-thread scheduler waiting for game/window-thread handoff.')
  else api.activated=false;log('Game-thread scheduler could not start: '..tostring(status)) end
 end
 _G.FoxholeGameThreadRuntime=api
 LoopAsync=function(delay,callback)
  assert(type(delay)=='number' and type(callback)=='function','Invalid explorer timer')
  delay=math.max(1,delay)
  api.timers[#api.timers+1]={delay=delay,next=clock()+delay,callback=callback}
 end
 ExecuteInGameThread=function(callback)
  assert(type(callback)=='function','Invalid explorer game-thread callback')
  api.queue[#api.queue+1]=callback
 end
 RegisterKeyBind=function(key,modifiers,callback)
  if type(modifiers)=='function' then callback=modifiers;modifiers={} end
  assert(type(key)=='number' and type(modifiers)=='table' and type(callback)=='function','Invalid explorer key binding')
  api.bindings[#api.bindings+1]={key=key,modifiers=modifiers,callback=callback,held=false}
 end
 log('Explorer timers and input use one game-thread scheduler; background Lua dispatch disabled.')
 return api
end
