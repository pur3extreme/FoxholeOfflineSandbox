-- Console changes are queued onto the sandbox game thread, never run in the
-- console callback. Native manager tick continues to update lights/fog/visibility.
local d=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
if _G.FoxholeDayNight then return _G.FoxholeDayNight end
local api={};_G.FoxholeDayNight=api
local function valid(o)return o and o:IsValid()end
function api.context()
 local engine=FindFirstOf('GameEngine');local w=valid(engine)and valid(engine.GameViewport)and engine.GameViewport.World
 if not valid(w)or valid(w.NetDriver)or not valid(w.AuthorityGameMode)or not w.AuthorityGameMode:IsA('/Script/War.SimGameMode')then return end
 local pc=StaticFindObject('/Script/Engine.Default__GameplayStatics'):GetPlayerController(w,0)
 if valid(pc)and pc:IsLocalController()and pc:HasAuthority()then return w,pc end
end
function api.manager(world)
 if not valid(api.world)or api.world:GetAddress()~=world:GetAddress()or not valid(api.cycle)then
  api.world=world;api.cycle=FindFirstOf('DayNightCycleManager')
 end
 return valid(api.cycle)and api.cycle or nil
end
function api.set(mode)
 assert(mode=='day'or mode=='night','Usage: day | night')
 local world=api.context();assert(world,'Time commands require the standalone sandbox')
 local m=assert(api.manager(world),'Native day/night cycle manager unavailable')
 -- Native signed sun-angle phase: positive is night, negative is day.
 local angle=mode=='night'and 90 or 270
 m.SunSpeed=0;m.NightSunSpeed=0
 m.SunAngle=angle;m.SunAngleQuantized=math.floor(angle*65535/360+.5)
 m:OnRep_SunAngleQuantized()
 api.mode=mode
 return 'Set '..mode..'time (native clock held).'
end
function api.rangeLimit(component,world)
 if not component.bReduceRangeAtNight then return end
 local m=api.manager(world)
 if not m or not m.bIsNight then return end
 if api.radiusManager~=m:GetAddress()or api.radiusAngle~=m.SunAngle then
  api.radiusNative=api.radiusNative or assert(package.loadlib(d..'foxhole-day-night-v3-r4.dll','visibility_radius'))
  local status,radius=api.radiusNative(m:GetAddress())
  assert(status==1,'Native nighttime visibility radius unavailable')
  api.radiusManager=m:GetAddress();api.radiusAngle=m.SunAngle;api.radius=radius
 end
 return api.radius
end
function api.install(log)
 if api.installed then return end
 local game=dofile(d..'game-thread-context.lua')().call
 for _,mode in ipairs({'day','night'})do
  RegisterConsoleCommandHandler(mode,function(_,args,output)
   if args and #args>0 then if output then output:Log('Usage: '..mode)end;return true end
   if output then output:Log('Queued '..mode..'time.')end
   ExecuteInGameThread(function()
    local ok,result=pcall(game,api.set,mode)
    log(ok and result or 'Time command failed: '..tostring(result))
   end)
   return true
  end)
 end
 api.installed=true
end
return api
