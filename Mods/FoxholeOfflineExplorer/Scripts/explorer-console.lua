-- Create the engine console only from the standalone explorer initializer.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local hotkeys=dofile(directory..'hotkeys.lua')
return function(world,pc,log)
 local function valid(o) return o and o:IsValid() end
 assert(valid(world) and not valid(world.NetDriver) and pc:IsLocalController() and pc:HasAuthority(),'Explorer console requires standalone authority')
 local engine=FindFirstOf('GameEngine')
 local viewport=engine.GameViewport
 assert(valid(viewport),'Console viewport unavailable')
 if not valid(viewport.ViewportConsole) then
  local console=StaticConstructObject(engine.ConsoleClass,viewport,0,0,0,nil,false,false,nil)
  assert(valid(console),'Engine console creation failed')
  viewport.ViewportConsole=console
 end
 local consoleActive=assert(package.loadlib(directory..'foxhole-input-config-v2-r5.dll','input_console_active'))
 local runtime=_G.FoxholeGameThreadRuntime
 if runtime then
  runtime.consoleActive=function()
   local console=valid(viewport) and viewport.ViewportConsole
   return consoleActive(valid(console) and console:GetAddress() or 0)==1
  end
 end
 local settings=StaticFindObject('/Script/Engine.Default__InputSettings')
 local count=0
 settings.ConsoleKeys:ForEach(function(_,item)
  item:get().KeyName=FName(hotkeys.engine('Console'));count=count+1
 end)
 assert(count>0,'No engine console key slots available')
 settings:ForceRebuildKeymaps()
 log('Explorer engine console enabled: '..hotkeys.get('Console').name)
end
