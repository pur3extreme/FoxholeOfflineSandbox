-- With AI hits on REAL DAMAGE, damage the player deals is reported in chat like
-- incoming fire. Native weapons and projectiles apply damage without telling Lua
-- the target, so the health of vehicles and soldiers is watched for drops.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local api=_G.FoxholePlayerHits or {}
_G.FoxholePlayerHits=api
local function valid(o)return o and o:IsValid()end
local function enabled()local ai=_G.FoxholeBunkerAI;return ai and ai.realDamage end
local function maximum(actor)
 local value=actor.MaxHealth
 if type(value)~='number'then
  -- Vehicles keep no MaxHealth property; their class default holds full health.
  local cdo=actor:GetClass():GetCDO();value=valid(cdo)and cdo.Health
 end
 return type(value)=='number'and value>0 and value or nil
end
local function context()
 local engine=FindFirstOf('GameEngine')
 local world=valid(engine)and valid(engine.GameViewport)and engine.GameViewport.World
 if not valid(world)then return end
 local pc=StaticFindObject('/Script/Engine.Default__GameplayStatics'):GetPlayerController(world,0)
 if valid(pc)then return world,pc end
end
local function own(pc)
 -- The player's own soldier and vehicle are reported by the incoming-fire path.
 local skip={}
 local pawn=pc.Pawn
 local character=(_G.FoxholeVehicleEntry or {}).character
 for _,o in ipairs({pawn,character,valid(pawn)and pawn.CurrentVehicle,valid(character)and character.CurrentVehicle})do
  if valid(o)then skip[o:GetAddress()]=true end
 end
 return skip
end
local function tick()
 local world,pc=context();if not world then return end
 local ai=_G.FoxholeBunkerAI
 local now=ai and ai.clock and ai.clock()/1000 or os.clock()
 if not api.list or now>=(api.refresh or 0)then
  local list={}
  for _,kind in ipairs({'SimVehicle','SimCharacter'})do
   for _,o in ipairs(FindAllOf(kind)or{})do if valid(o)then list[#list+1]=o end end
  end
  api.list=list;api.refresh=now+2
 end
 local skip=own(pc)
 local seen=api.health or {}
 local nextSeen={}
 local report
 for _,o in ipairs(api.list)do
  if valid(o)and type(o.Health)=='number'then
   local key=o:GetAddress();local health=o.Health
   local last=seen[key]
   if last and health<last and not skip[key]then
    report=report or dofile(directory..'hit-report.lua')
    local full=maximum(o)
    report.add(pc,o,last-health,full and math.max(0,health)/full or 0)
   end
   nextSeen[key]=health
  end
 end
 api.health=nextSeen
end
-- Watches while AI hits deal real damage; the first pass only records health.
function api.start()
 api.health=nil;api.list=nil
 if api.running then return end
 api.running=true
 LoopAsync(100,function()
  if not enabled()then api.running=false;api.health=nil;return true end
  local ok,err=pcall(tick)
  if not ok then api.error=tostring(err)end
  return false
 end)
end
return api
