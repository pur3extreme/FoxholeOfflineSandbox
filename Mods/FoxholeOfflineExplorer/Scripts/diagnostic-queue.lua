-- Scheduler-owned diagnostics: never execute Lua from an injected callback.
return function(directory,log)
 if _G.FoxholeDiagnosticQueue then return end
 local api={revision=1,session=tostring(os.time())..'-'..tostring({}):gsub('[^%w]','')}
 _G.FoxholeDiagnosticQueue=api
 local root=directory..'diagnostic-queue/'
 local function write(path,text)local f=io.open(root..path,'w');if f then f:write(text);f:close()end end
 -- Written once: closing a freshly written file can block the game thread for
 -- hundreds of ms (antivirus scan on close), so there is no periodic heartbeat.
 write('heartbeat.txt',api.session..'\n'..os.time()..'\n')
 LoopAsync(250,function()
  local file=io.open(root..'request.txt','r');if not file then return false end
  local id=file:read('*a');file:close();os.remove(root..'request.txt')
  if not id:match('^[%x%-]+$')then log('Invalid diagnostic request identifier');return false end
  local request=io.open(root..id..'.lua','r')
  if not request then write(id..'.result','ERROR missing request');return false end
  local source=request:read('*a');request:close();os.remove(root..id..'.lua')
  local ok,err=xpcall(function()
   local engine=FindFirstOf('GameEngine');assert(engine and engine:IsValid(),'Engine unavailable')
   local world=engine.GameViewport.World
   assert(world and world:IsValid() and not world.NetDriver:IsValid(),'Offline world required')
   assert(world.AuthorityGameMode:IsValid() and world.AuthorityGameMode:IsA('/Script/War.SimGameMode'),'Sandbox required')
   local chunk,reason=load(source,'@'..directory..'diagnostic-current.lua','t',_ENV)
   assert(chunk,reason);chunk()
  end,function(reason)return debug.traceback(tostring(reason),2)end)
  write(id..'.result',ok and ('OK\n'..api.session)or('ERROR\n'..tostring(err)))
  return false
 end)
 log('Serialized diagnostic file queue installed; session '..api.session)
end
