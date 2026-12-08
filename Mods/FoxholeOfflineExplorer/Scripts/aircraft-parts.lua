-- Assemble native modular aircraft parts with their configured full health.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local api={}
function api.prepare(actor,trace,initializeRoofDirectly)
 local game=dofile(directory..'game-thread-context.lua')().call
 local health=assert(package.loadlib(directory..'foxhole-aircraft-parts-v2-r3.dll','aircraft_part_health'))
 local visuals=assert(package.loadlib(directory..'foxhole-aircraft-parts-v2-r3.dll','aircraft_part_visuals'))
 local slots={}
 actor.PartSlotComponents:ForEach(function(_,v)local c=v:get();if c and c:IsValid()then slots[#slots+1]=c end end)
 local count=0
 for index,c in ipairs(slots)do
  local label=trace and ('Aircraft part '..index..' '..c:GetFullName())
  if trace then trace(label..': reading health') end
  local status,maximum=health(actor:GetAddress(),c:GetAddress())
  assert(status==1,'Aircraft part data unavailable: '..tostring(status))
  local previous=c.RepHealth
  c.Health=maximum;c.RepHealth=maximum;c.bIsFilled=true
  if trace then trace(label..': creating meshes') end
  assert(visuals(actor:GetAddress(),c:GetAddress())==1,'Aircraft part mesh initialization failed')
  -- These aircraft roof replication callbacks can stall in standalone.
  -- Its health, fill state and mesh are initialized directly.
  if not (initializeRoofDirectly and c:IsA('/Script/War.AircraftRoofPartSlotComponent')) then
   if trace then trace(label..': notifying filled state') end
   game(function()c:OnRep_IsFilled()end)
   if trace then trace(label..': notifying health') end
   game(function()c:OnRep_RepHealth(previous)end)
  end
  if trace then trace(label..': complete') end
  count=count+1
 end
 return count
end
return api
