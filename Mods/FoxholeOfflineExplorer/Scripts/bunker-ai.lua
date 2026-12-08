-- Native aiming/firing plus a standalone targeting and cosmetic hit feedback.
local d=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
if _G.FoxholeBunkerAI then return _G.FoxholeBunkerAI end
local api={active=false,components={},garrisons={},turrets={},targets={},realDamage=false}
_G.FoxholeBunkerAI=api
local function valid(o)return o and o:IsValid()end
local function bridge()
 if api.native then return api.native end
 local n={}
 for _,name in ipairs({'set_enemy','can_engage','register_turret','unregister_turret','enemy_address','shot_counts','consume_hit','clear_hits'})do n[name]=assert(package.loadlib(d..'foxhole-bunker-ai-v5-r3.dll',name))end
 n.can_engage=dofile(d..'bunker-ai-targeting.lua')(api)
 api.native=n;return n
end
local function character(pc)
 if valid(pc.Pawn)and pc.Pawn:IsA('/Script/War.PlayerCharacter')then return pc.Pawn end
 local c=(_G.FoxholeVehicleEntry or {}).character
 return valid(c)and c or nil
end
function api.buildTeam(pc)
 if api.startingTeam==nil then
  local faction=os.getenv('FOXHOLE_FACTION')
  api.startingTeam=faction=='Warden' and 1 or faction=='Colonial' and 0 or pc.Pawn.TeamId
 end
 return api.startingTeam
end
function api.playerTeam(pc)return api.active and 1-api.buildTeam(pc) or api.buildTeam(pc)end
local function context()
 local engine=FindFirstOf('GameEngine');local world=valid(engine)and valid(engine.GameViewport)and engine.GameViewport.World
 if not valid(world)or valid(world.NetDriver)or not valid(world.AuthorityGameMode)or not world.AuthorityGameMode:IsA('/Script/War.SimGameMode')then return end
 local pc=StaticFindObject('/Script/Engine.Default__GameplayStatics'):GetPlayerController(world,0)
 if not valid(pc)or not pc:IsLocalController()or not pc:HasAuthority()or not character(pc)then return end
 return world,pc
end
dofile(d..'bunker-ai-hits.lua')(api,context)
function api.applyPlayer(pc)
 local team=api.playerTeam(pc)
 if valid(pc.PlayerState)then pc.PlayerState.TeamId=team end
 local pawn=character(pc);if valid(pawn)and pawn.TeamId~=team then pawn.TeamId=team;pawn:OnRep_TeamIdNotify()end
 -- An occupied vehicle fights for its crew, so bunkers treat its hits as enemy fire.
 local vehicle=valid(pawn)and pawn.CurrentVehicle
 if valid(vehicle)and type(vehicle.TeamId)=='number'and vehicle.TeamId~=team then vehicle.TeamId=team end
end
local function enable(component)
 local address=component:GetAddress()
 if not api.components[address]then api.components[address]={object=component,tick=component:IsComponentTickEnabled(),active=component:IsActive()}end
 component:Activate(true);component:SetComponentTickEnabled(true)
end
function api.initialize(actor,pc)
 if not api.active or not valid(actor)or actor.TeamId~=api.buildTeam(pc)then return 0 end
 local garrison=actor.GarrisonComponent
 if valid(garrison)then
  local id=garrison:GetAddress()
  if not api.garrisons[id]then api.garrisons[id]={object=garrison,enabled=garrison.bIsGarrisonEnabled,dynamic=garrison.bIsToggledDynamically}end
  garrison.bIsToggledDynamically=false;garrison.bIsGarrisonEnabled=true
 end
 local count=0
 for _,kind in ipairs({'AITurretsControllerComponent','AITurretComponent'})do
  local components=actor:K2_GetComponentsByClass(StaticFindObject('/Script/War.'..kind))
  for _,ref in ipairs(components)do local component=ref:get()
   if valid(component)then
    enable(component);count=count+1
    if kind=='AITurretComponent'then
     local id=component:GetAddress()
     api.turrets[id]=api.turrets[id]or{object=component,actor=actor,health=actor.Health}
    end
   end
  end
 end
 return count
end
function api.setActive(active,log)
 local world,pc=context();assert(world,'AI toggle requires an on-foot standalone player')
 assert(not (_G.FoxholeBuildingSaves or {}).busy,'Wait for the current import to finish')
 api.world=world;api.buildTeam(pc);bridge();api.active=active
 local count=0
 if active then
  for _,actor in ipairs(FindAllOf('TeamStructure')or{})do
   if valid(actor)then count=count+api.initialize(actor,pc)end
  end
 else
  for id,row in pairs(api.turrets)do
   if valid(row.object)then api.native.set_enemy(id,0)end
   api.native.unregister_turret(id)
  end
  for _,row in pairs(api.components)do if valid(row.object)then row.object:SetComponentTickEnabled(false);row.object:Deactivate()end end
  -- Keep native AI stopped while sandbox retaliation is disabled.
  for _,row in pairs(api.garrisons)do if valid(row.object)then row.object.bIsGarrisonEnabled=row.enabled;row.object.bIsToggledDynamically=row.dynamic end end
  if api.releaseAnimations then api.releaseAnimations()end
  api.native.clear_hits()
  api.components={};api.garrisons={};api.turrets={};api.targets={}
 end
 api.applyPlayer(pc)
 local text=StaticFindObject('/Script/Engine.Default__KismetTextLibrary'):Conv_StringToText('Bunker AI '..(active and 'ON' or 'OFF'))
 pc:Client_ShowHUDNotificationDuration(text,3)
 log('Bunker AI '..(active and 'enabled' or 'disabled')..'; player team '..pc.Pawn.TeamId..'; building team '..api.startingTeam..'; native components '..count)
end
function api.poll()
 if not api.active then return end
 local world,pc=context();if not world then return end
 api.world=world
 local pawn=character(pc);api.applyPlayer(pc)
 local target=valid(pawn.CurrentVehicle)and pawn.CurrentVehicle or pawn
 api.targets[target:GetAddress()]=target
 local dead=type(pawn.Health)=='number'and pawn.Health<=0
 local vehicle=target~=pawn
 local system=StaticFindObject('/Script/Engine.Default__KismetSystemLibrary')
 local gameplay=StaticFindObject('/Script/Engine.Default__GameplayStatics')
 local now=api.clock()
 for id,row in pairs(api.turrets)do
  local c,a=row.object,row.actor
  if not valid(c)or not valid(a)then
   if api.releaseAnimations then api.releaseAnimations(a)end
   api.native.unregister_turret(id);api.turrets[id]=nil
  else
   if type(a.Health)=='number'and type(row.health)=='number'and a.Health<row.health then
    row.retaliateUntil=now+math.max(0,c.DamageAttributes.EnemyPursueDuration)*1000
   end
   row.health=a.Health
   local retaliate=row.retaliateUntil and now<row.retaliateUntil
   local allowed=(c.AllowedTargetTypes & (vehicle and 2 or 1))~=0
   if not row.registered then
    row.registered=api.native.register_turret(id,world:GetAddress(),a:GetAddress(),gameplay:GetAddress(),system:GetAddress())==1
   end
   local use=not dead and row.registered and a.TeamId==api.startingTeam and a.Health>0 and (allowed or retaliate)
   -- Artillery is retaliatory, rather than an automatic proximity weapon.
   if c:IsA('/Script/War.AIArtilleryGunTurretComponent')then use=use and retaliate end
   if use then use=api.native.can_engage(id,target:GetAddress(),c.bIgnoreLineOfSight and 1 or 0,retaliate)==1 end
   api.native.set_enemy(id,use and target:GetAddress()or 0)
   if use and c:IsA('/Script/War.AIGunTurretComponent')then api.fireGun(row,world,pc,target,now)
   elseif not use then row.nextGunShot=nil end
  end
 end
 api.feedback(world,pc)
end
function api.feedback(world,pc)
 if not api.feedbackHandler then api.feedbackHandler=dofile(d..'bunker-ai-feedback.lua')end
 for i=1,128 do
  local w,target,x,y,z,component=api.native.consume_hit()
  if w==0 then break end
  if w==world:GetAddress()then api.confirmedHit(world,pc,target,{X=x,Y=y,Z=z},component)end
 end
end
function api.install(log)
 if api.installed then return end
 dofile(d..'hotkeys.lua').bind('ToggleBunkerAI',0x4c,{},function()
  local ok,err=pcall(api.setActive,not api.active,log)
  if not ok then log('Bunker AI toggle failed: '..tostring(err))end
 end)
 dofile(d..'hotkeys.lua').bind('ToggleAIDamage',0x48,{},function()
  local ok,err=pcall(api.toggleDamage,log)
  if not ok then log('AI damage toggle failed: '..tostring(err))end
 end)
 api.clock=assert(package.loadlib(d..'foxhole-world-v20-r3.dll','clock_ms'))
 -- Vehicle hits dropped while damage is off show "Damage is off - H to toggle".
 local hintOk,hintErr=pcall(function()dofile(d..'damage-off-hint.lua').start(log)end)
 if not hintOk then log('Damage-off hint failed: '..tostring(hintErr))end
 LoopAsync(100,function()
  if not api.active then return false end
  local ok,err=pcall(api.poll)
  if not ok and not api.pollError then log('Bunker AI update failed: '..tostring(err))end
  api.pollError=not ok
  return false
 end)
 api.installed=true
end
return api
