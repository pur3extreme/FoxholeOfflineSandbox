-- With H on cosmetic (damage off), anything that would have been damaged shows
-- "Damage is off - H to toggle". Vehicles are the only targets the sandbox stops
-- natively (no ServerSettings): a DLL counts each hit the vehicle damage receiver
-- drops at that gate, and this module polls the count. Cosmetic AI hits call
-- api.show directly from bunker-ai-feedback.lua.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local api=_G.FoxholeDamageOffHint or {}
_G.FoxholeDamageOffHint=api
local MESSAGE='Damage is off - H to toggle'
local function valid(o)return o and o:IsValid()end
local function damageOff()local ai=_G.FoxholeBunkerAI;return not(ai and ai.realDamage)end
local function controller()
 local engine=FindFirstOf('GameEngine')
 local world=valid(engine)and valid(engine.GameViewport)and engine.GameViewport.World
 if not valid(world)or valid(world.NetDriver)then return end
 local pc=StaticFindObject('/Script/Engine.Default__GameplayStatics'):GetPlayerController(world,0)
 if valid(pc)then return pc end
end
function api.show(pc)
 if not damageOff()then return end
 local now=os.clock()
 if now<(api.next or 0)then return end
 pc=valid(pc)and pc or controller()
 if not pc then return end
 api.next=now+1.5
 local text=StaticFindObject('/Script/Engine.Default__KismetTextLibrary'):Conv_StringToText(MESSAGE)
 pc:Client_ShowHUDNotificationDuration(text,2)
end
function api.start(log)
 if api.running then return api.status end
 api.install=api.install or assert(package.loadlib(directory..'foxhole-damage-blocked-v1-r3.dll','damage_blocked_install'))
 api.count=api.count or assert(package.loadlib(directory..'foxhole-damage-blocked-v1-r3.dll','damage_blocked_count'))
 api.status=api.install(1)
 if api.status~=1 then
  if log then log('Damage-off hint unavailable for vehicles: '..tostring(api.status))end
  return api.status
 end
 api.seen=api.count()
 api.running=true
 LoopAsync(100,function()
  local ok,err=pcall(function()
   local count=api.count()
   if count~=api.seen then api.seen=count;api.show()end
  end)
  if not ok then api.error=tostring(err)end
  return false
 end)
 return api.status
end
return api
