-- Native icon browser; no polling while closed. Vehicle spawning remains local-only.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local hotkeys=dofile(directory..'hotkeys.lua')
local api=_G.FoxholeVehicleBrowser or {};_G.FoxholeVehicleBrowser=api
local game=dofile(directory..'game-thread-context.lua')().call
local function export(name) return assert(package.loadlib(directory..'foxhole-vehicle-browser-v6-r3.dll',name)) end
local open,result,reset=export('vehicle_browser_open'),export('vehicle_browser_result'),export('vehicle_browser_reset')
function api.releaseInput()
 local runtime=_G.FoxholeGameThreadRuntime
 if runtime and api.bindings then
  for _,binding in ipairs(runtime.bindings) do api.bindings[#api.bindings+1]=binding end
  for _,binding in ipairs(api.bindings) do binding.held=true end
  runtime.bindings=api.bindings
 end
 api.bindings=nil
 if api.pawn and api.pawn:IsValid() and api.pc and api.pc:IsValid() then game(function() api.pawn:EnableInput(api.pc);api.pc:EnableInput(api.pc) end) end
 api.pawn=nil;api.pc=nil
end
function api.capture(world,pc)
 if api.bindings then return end
 local runtime=assert(_G.FoxholeGameThreadRuntime,'Explorer input runtime unavailable')
 api.bindings=runtime.bindings;runtime.bindings={};api.pc=pc;api.pawn=pc.Pawn
 game(function() api.pawn:DisableInput(pc);pc:DisableInput(pc) end)
end
function api.show()
 if api.active or (_G.FoxholeVehiclePreview or {}).active then return end
 local placement=assert(_G.FoxholeVehiclePlacement)
 local world,pc=placement.context()
 local entry=_G.FoxholeVehicleEntry or {}
 assert(not pc.Pawn:IsA('/Script/War.SimVehicle'),'Exit the vehicle before placing another')
 assert(not(entry.character and entry.character:IsValid() and entry.character.CurrentVehicle:IsValid()),'Exit the vehicle before placing another')
 assert(not(_G.FoxholePlannerPreview or {}).active,'Finish or cancel the layout preview first')
 api.capture(world,pc);reset()
 if open()~=1 then api.releaseInput();error('Vehicle browser failed to open') end
 api.active=true
 LoopAsync(50,function()
  if not api.active then return true end
  local finished=false
  ExecuteInGameThread(function()
   local status,index,vet=result()
   if status==1 then return end
   finished=true;api.active=false;reset()
   if status==2 then
    -- The browser owns input only while its modal window is open.
    -- The preview has its own guards and needs the scheduler bindings restored.
    api.releaseInput()
    local ok,err=pcall(function() dofile(directory..'vehicle-preview.lua').begin(world,pc,index,api.log,vet) end)
    if not ok then local preview=_G.FoxholeVehiclePreview;if preview and preview.active then preview.clear()end;api.releaseInput();api.log('Vehicle preview: '..tostring(err)) end
   else api.releaseInput();if status==4 then api.log('Vehicle browser could not read its catalog or icons') end end
  end)
  return finished
 end)
end
function api.install(log)
 api.log=log
 if api.installed then return end
 hotkeys.bind('VehicleMenu',0x54,function() ExecuteInGameThread(function()
  local ok,err=pcall(api.show);if not ok then api.releaseInput();log('Vehicle browser: '..tostring(err)) end
 end) end)
 api.installed=true;log('Vehicle browser: T opens vehicle icons, faction filters, vet level and categories')
end
return api
