-- Native vehicle damage reads WarGameInstance.ServerSettings, which only a real
-- server loads. Offline it is nil, so every hit on a vehicle comes out as 0.
-- A default ServerSettings object is attached while AI hits deal real damage.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local api=_G.FoxholeVehicleDamage or {}
_G.FoxholeVehicleDamage=api
local function valid(o)return o and o:IsValid()end
local function instance(world)
 local gi=valid(world)and world.OwningGameInstance
 assert(valid(gi),'Game instance unavailable')
 return gi
end
-- Friendly fire is allowed in the sandbox, so the server's friendly-damage
-- weapon restriction must neither trigger nor stay applied.
function api.clearRestriction()
 local engine=FindFirstOf('GameEngine')
 local world=valid(engine)and valid(engine.GameViewport)and engine.GameViewport.World
 if not valid(world)then return end
 local pc=StaticFindObject('/Script/Engine.Default__GameplayStatics'):GetPlayerController(world,0)
 local state=valid(pc)and pc.PlayerState
 if valid(state)and type(state.RestrictedState)=='number'and state.RestrictedState~=0 then
  state.RestrictedState=0
  state:OnRep_RestrictedState()
 end
end
-- The native tracker still posts "excessive friendly fire" in chat; the DLL skips
-- that one broadcast call while real damage is on and puts it back afterwards.
local function friendlyFireMessage(suppress)
 if not api.message then api.message=assert(package.loadlib(directory..'foxhole-friendly-fire-message-v1-r5.dll','suppress_friendly_fire_message'))end
 local status=api.message(suppress and 1 or 0)
 assert(status==1,'Friendly fire message patch unavailable: '..tostring(status))
end
local function configure(settings)
 -- A sandbox vehicle left idle should stay where it was parked.
 settings.bEnableVehicleAFKTimeout=false
 settings.WarTweakables.bEnableRestrictions=false
end
function api.enable(world)
 local gi=instance(world)
 local current=gi.ServerSettings
 if valid(current)then api.settings=current
 else
  if not valid(api.settings)then
   local class=StaticFindObject('/Script/War.ServerSettings')
   assert(valid(class),'ServerSettings class unavailable')
   api.settings=StaticConstructObject(class,gi)
   assert(valid(api.settings),'ServerSettings construction failed')
  end
  gi.ServerSettings=api.settings
 end
 configure(api.settings)
 api.installed=true
 api.clearRestriction()
 friendlyFireMessage(true)
 if not api.watching then
  api.watching=true
  LoopAsync(1000,function()
   if not api.installed then api.watching=false;return true end
   pcall(api.clearRestriction)
   return false
  end)
 end
 return api.settings
end
function api.disable(world)
 if not api.installed then return end
 local gi=instance(world)
 -- Only detach the object this module attached.
 local current=gi.ServerSettings
 if valid(current)and valid(api.settings)and current:GetAddress()==api.settings:GetAddress()then gi.ServerSettings=nil end
 api.installed=false
 api.clearRestriction()
 friendlyFireMessage(false)
end
return api
