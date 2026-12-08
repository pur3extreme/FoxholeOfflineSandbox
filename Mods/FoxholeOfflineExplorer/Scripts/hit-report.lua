-- Real-damage hits are reported in chat, e.g. "Flood Mk. I Warden took 500 damage - 80%",
-- and armour bounces as "Flood Mk. I Warden - 80% - Bounced".
-- Hits on one target within a quarter second are added into a single line.
local api=_G.FoxholeHitReport or {pending={},order={}}
_G.FoxholeHitReport=api
local function valid(o)return o and o:IsValid()end
local teams={[0]='Colonial',[1]='Warden'}
local function faction(actor)
 -- Vehicle classes end in W_C or C_C for the faction that builds them.
 local short=actor:GetClass():GetFName():ToString()
 local letter=short:match('(%u)_C$')
 if actor:IsA('/Script/War.SimVehicle')and(letter=='W'or letter=='C')then return letter=='W'and'Warden'or'Colonial'end
 return teams[actor.TeamId]
end
function api.name(actor)
 local name
 if actor:IsA('/Script/War.SimVehicle')then
  local ok,text=pcall(function()return actor.DisplayName:ToString()end)
  name=ok and text~=''and text or nil
 end
 name=name or(actor:IsA('/Script/War.SimCharacter')and'Soldier')or actor:GetClass():GetFName():ToString()
 local side=faction(actor)
 return side and name..' '..side or name
end
-- Fraction of full health left; vehicles keep full health on their class default.
function api.left(actor)
 local full=actor.MaxHealth
 if type(full)~='number'then local cdo=actor:GetClass():GetCDO();full=valid(cdo)and cdo.Health end
 if type(full)~='number'or full<=0 or type(actor.Health)~='number'then return 0 end
 return math.max(0,actor.Health)/full
end
local function line(row)
 local percent=math.floor(row.left*100+.5)
 if row.taken>0 then
  local text=string.format('%s took %d damage - %d%%',row.name,math.floor(row.taken+.5),percent)
  if row.bounces>0 then text=text..string.format(' (%d bounced)',row.bounces)end
  return text
 end
 local text=string.format('%s - %d%% - Bounced',row.name,percent)
 if row.bounces>1 then text=text..' x'..row.bounces end
 return text
end
local function flush()
 local pc=api.pc
 if valid(pc)then
  for _,key in ipairs(api.order)do
   local text=line(api.pending[key])
   pcall(function()pc:ClientAdminMessageUnformatted(text)end)
  end
 end
 api.pending={};api.order={};api.scheduled=false
end
local function row(pc,actor)
 api.pc=pc
 local key=actor:GetAddress()
 local entry=api.pending[key]
 if not entry then entry={name=api.name(actor),taken=0,bounces=0};api.pending[key]=entry;api.order[#api.order+1]=key end
 if not api.scheduled then
  api.scheduled=true
  LoopAsync(250,function()local ok=pcall(flush);if not ok then api.pending={};api.order={};api.scheduled=false end;return true end)
 end
 return entry
end
-- left is the fraction of full health remaining after the hit.
function api.add(pc,actor,taken,left)
 if not valid(pc)or not valid(actor)or not(taken>0)then return end
 local entry=row(pc,actor)
 entry.taken=entry.taken+taken;entry.left=left
end
-- A hit the vehicle's armour deflected: no damage, reported as a bounce.
function api.bounce(pc,actor)
 if not valid(pc)or not valid(actor)then return end
 local entry=row(pc,actor)
 entry.bounces=entry.bounces+1;entry.left=api.left(actor)
end
-- The native armour calculation multicasts a deflect on every bounced hit.
function api.watchBounces()
 if api.bounceHook then return end
 api.bounceHook={RegisterHook('/Script/War.SimVehicle:MulticastApplyDeflectHit',function(context)
  local ai=_G.FoxholeBunkerAI
  if not(ai and ai.realDamage)then return end
  pcall(function()
   local vehicle=context:get()
   local engine=FindFirstOf('GameEngine')
   local world=engine.GameViewport.World
   api.bounce(StaticFindObject('/Script/Engine.Default__GameplayStatics'):GetPlayerController(world,0),vehicle)
  end)
 end)}
end
return api
