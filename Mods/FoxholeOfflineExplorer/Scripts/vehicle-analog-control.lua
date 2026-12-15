-- "acontrol" console command: toggles analog (proportional) vehicle steering.
--   acontrol            toggle on/off (off by default; off = stock all-or-nothing steering)
--   acontrol status     show mode, last raw input X (throttle) / Y (steer) and speed
--   acontrol throttle N while on, scale throttle input by N (0..1) to test partial throttle
-- Applies to wheeled/tracked (RWD) vehicles prepared by vehicle-motion.lua revision 14.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local api=_G.FoxholeAnalogControl or {}
_G.FoxholeAnalogControl=api
local function native(mode,scale)
 if not api.native then api.native=assert(package.loadlib(directory..'foxhole-vehicle-v68-r5.dll','vehicle_analog_control')) end
 return api.native(mode,scale)
end
local function report(mode,scale,x,y,speed,hooked)
 return string.format('Analog control %s; throttle scale %.2f; last input X=%.3f Y=%.3f; speed %.0f; vehicles hooked %d%s',
  mode==1 and 'ON' or 'OFF',scale,x,y,speed,hooked,
  hooked==0 and ' (exit and re-enter a vehicle to hook it)' or '')
end
function api.install(log)
 if api.installed then return end
 RegisterConsoleCommandHandler('acontrol',function(_,args,output)
  local ok,message=pcall(function()
   local verb=(args or {})[1]
   if verb=='status' then return report(native(-1,0)) end
   if verb=='throttle' then
    local n=tonumber((args or {})[2])
    assert(n and n>0 and n<=1,'Usage: acontrol throttle <0.01..1>')
    return report(native(-1,n))
   end
   local current=native(-1,0)
   return report(native(current==1 and 0 or 1,0))
  end)
  message=ok and message or ('acontrol failed: '..tostring(message))
  if output then output:Log(message) end
  if log then log(message) end
  return true
 end)
 api.installed=true
end
return api
