-- Cannon effects and optional damage share only confirmed native-spread hits.
local d=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local function valid(o)return o and o:IsValid()end
return function(api,context)
 dofile(d..'bunker-ai-animation.lua')(api)
 local function guns()
  if not api.guns then api.guns={fire=assert(package.loadlib(d..'foxhole-bunker-ai-guns-v1-r4.dll','gun_fire')),damage=assert(package.loadlib(d..'foxhole-bunker-ai-guns-v1-r4.dll','damage_hit'))}end
  return api.guns
 end
 function api.confirmedHit(world,pc,target,point,component)
  if not api.active or not valid(world)or valid(world.NetDriver)then return end
  local recipient=api.targets[target];local row=api.turrets[component]
  if not valid(recipient)or not row or not valid(row.object)or not valid(row.actor)then return end
  local report
  if api.realDamage then
   local before=type(recipient.Health)=='number'and recipient.Health
   local statics=StaticFindObject('/Script/Engine.Default__GameplayStatics')
   local schema=StaticFindObject('/Script/War.DamageAttributes')
   local status=guns().damage(component,target,world:GetAddress(),row.actor:GetAddress(),statics:GetAddress(),schema:GetAddress(),point.X,point.Y,point.Z)
   assert(status>=0,'Native AI damage rejected: '..tostring(status))
   api.damageHits=(api.damageHits or 0)+(status==1 and 1 or 0)
   if before and valid(recipient)and type(recipient.Health)=='number'then
    -- Vehicles keep no MaxHealth property; their class default holds full health.
    local maximum=recipient.MaxHealth
    if type(maximum)~='number'then local cdo=recipient:GetClass():GetCDO();maximum=valid(cdo)and cdo.Health end
    if type(maximum)=='number'and maximum>0 then report={actor=recipient,taken=math.max(0,before-recipient.Health),left=math.max(0,recipient.Health)/maximum}end
   end
  end
  if not api.feedbackHandler then api.feedbackHandler=dofile(d..'bunker-ai-feedback.lua')end
  api.feedbackHandler(api,world,pc,point,report)
 end
 function api.fireGun(row,world,pc,target,now)
  api.prepareAim(row,world)
  if now<(row.nextGunShot or 0)then return end
  local system=StaticFindObject('/Script/Engine.Default__KismetSystemLibrary')
  local math=StaticFindObject('/Script/Engine.Default__KismetMathLibrary')
  local id=row.object:GetAddress()
  -- Shots at a vehicle never miss: no jitter cone, so only the native armour
  -- calculation decides between damage and a bounce.
  local attributes=target:IsA('/Script/War.SimVehicle')and row.object.DamageAttributes
  local worst,best
  if attributes then worst,best=attributes.WorstJitterConeHalfAngle,attributes.BestJitterConeHalfAngle;attributes.WorstJitterConeHalfAngle=0;attributes.BestJitterConeHalfAngle=0 end
  local ok,status,period,x,y,z,delay=pcall(guns().fire,id,target:GetAddress(),world:GetAddress(),row.actor:GetAddress(),system:GetAddress(),math:GetAddress())
  if attributes then attributes.WorstJitterConeHalfAngle=worst;attributes.BestJitterConeHalfAngle=best end
  assert(ok,status)
  assert(status>=0,'Native cannon effects rejected: '..tostring(status))
  if status==0 then return end
  row.nextGunShot=now+period;row.gunShots=(row.gunShots or 0)+1
  if status==2 then
   row.gunHits=(row.gunHits or 0)+1
   local address=target:GetAddress();local point={X=x,Y=y,Z=z}
   if delay and delay>0 then
    LoopAsync(delay,function()
     if _G.FoxholeBunkerAI==api and api.active then api.confirmedHit(world,pc,address,point,id)end
     return true
    end)
   else api.confirmedHit(world,pc,address,point,id)end
  end
 end
 function api.toggleDamage(log)
  local world,pc=context();assert(world,'Damage toggle requires the standalone sandbox')
  api.realDamage=not api.realDamage
  -- Vehicles need native server settings before any weapon can damage them.
  local vehicles=dofile(d..'vehicle-damage.lua')
  if api.realDamage then vehicles.enable(world)else vehicles.disable(world)end
  if api.realDamage then dofile(d..'player-hits.lua').start();dofile(d..'hit-report.lua').watchBounces()end
  local message=api.realDamage and 'AI hits: REAL DAMAGE' or 'AI hits: cosmetic'
  pc:Client_ShowHUDNotificationDuration(StaticFindObject('/Script/Engine.Default__KismetTextLibrary'):Conv_StringToText(message),3)
  log(message)
 end
end
