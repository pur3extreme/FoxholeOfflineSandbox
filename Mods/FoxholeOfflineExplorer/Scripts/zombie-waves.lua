-- Opt-in standalone waves. Native characters/controllers handle motion and damage;
-- only route planning, wave bookkeeping and melee decisions run in Lua at 4 Hz.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local hotkeys=dofile(directory..'hotkeys.lua')
local api=_G.FoxholeZombieWaves or {actors={},wave=0,active=false,time=0}
_G.FoxholeZombieWaves=api
local actors=dofile(directory..'zombie-actor.lua')
local deaths=dofile(directory..'zombie-death.lua')
local gameContext=dofile(directory..'game-thread-context.lua')()
local function game(fn,...) return gameContext.call(fn,...) end
local function valid(o) return o and o:IsValid() end
local function same(a,b) return valid(a) and valid(b) and a:GetAddress()==b:GetAddress() end
local function point(o) return game(function() return o:K2_GetActorLocation() end) end
local function feet(p) return {X=p.X,Y=p.Y,Z=p.Z-95} end
local function distance(a,b) local x,y=a.X-b.X,a.Y-b.Y;return math.sqrt(x*x+y*y) end
local function context()
 local engine=FindFirstOf('GameEngine');local world=valid(engine) and valid(engine.GameViewport) and engine.GameViewport.World
 if not valid(world) or valid(world.NetDriver) or not valid(world.AuthorityGameMode)
  or not world.AuthorityGameMode:IsA('/Script/War.SimGameMode') then return end
 local statics=StaticFindObject('/Script/Engine.Default__GameplayStatics')
 local pc=game(function() return statics:GetPlayerController(world,0) end)
 if not valid(pc) or not pc:IsLocalController() or not pc:HasAuthority() then return end
 local target=pc.Pawn
 if not valid(target) or (not target:IsA('/Script/War.SimCharacter') and not target:IsA('/Script/War.SimVehicle')) then return end
 if type(target.Health)=='number' and target.Health<=0 then return end
 return world,pc,target,statics
end
local function stop(entry)
 entry.attack=nil
 if valid(entry.ai) then game(function() entry.ai:StopMovement() end) end
 if valid(entry.actor) then game(function() entry.actor.CharacterMovement:StopMovementImmediately() end) end
 entry.issued=nil
end
local function cleanup()
 for _,e in ipairs(api.actors) do
  if valid(e.ai) then game(function() e.ai:K2_DestroyActor() end) end
  if valid(e.actor) then game(function() e.actor:K2_DestroyActor() end) end
 end
 api.actors={};api.job=nil;api.spawned=0;api.wave=0;api.nextWave=nil;api.nav=nil
end
function api.settings(wave)
 return {count=math.min(48,8+3*(wave-1)),health=80+20*(wave-1),speed=math.min(450,300+15*(wave-1)),damage=math.min(60,15+2*(wave-1))}
end
local function announce(text)
 api.log('Dead Harvest: '..text)
end
local function nextWave()
 api.wave=api.wave+1;api.settingsNow=api.settings(api.wave);api.spawned=0;api.failed=0;api.spawnAt=api.time
 api.nextWave=nil;announce('wave '..api.wave..' — '..api.settingsNow.count..' zombies')
end
local function retire(entry)
 if valid(entry.ai) then game(function() entry.ai:StopMovement();entry.ai:K2_DestroyActor() end) end
 local actor=entry.actor
 if valid(actor) then
  if actor.Health<=0 then deaths.play(actor,api.log) end
  game(function() actor:SetActorEnableCollision(false) end)
  LoopAsync(4000,function() if valid(actor) then game(function() actor:K2_DestroyActor() end) end;return true end)
 end
 if api.job and api.job.entry==entry then api.job=nil end
end
local function spawn(world,target)
 local count=api.settingsNow.count;local center=point(target)
 -- Stratify angles to cover the entire circle; sample area uniformly in the annulus.
 local angle=2*math.pi*((api.spawned+.15+.7*math.random())/count)
 local radius=math.sqrt(2500^2+math.random()*(5000^2-2500^2))
 local x,y=center.X+math.cos(angle)*radius,center.Y+math.sin(angle)*radius
 local z=api.nav.ground(x,y)
 if not z or math.abs(z-(center.Z-95))>600 or not api.nav.dry(x,y,z) then return false end
 local team=(target.TeamId==0) and 1 or 0
 local actor,ai=actors.spawn(world,{X=x,Y=y,Z=z+100},team,api.settingsNow.health,api.settingsNow.speed)
 game(function() ai:K2_SetFocus(target) end)
 api.actors[#api.actors+1]={actor=actor,ai=ai,nextAttack=0,nextPath=0,last=point(actor),stuck=0}
 api.spawned=api.spawned+1
 return true
end
local function attack(entry,target,statics,position,goal)
 local reach=target:IsA('/Script/War.SimVehicle') and 340 or 175
 if distance(position,goal)>reach or math.abs(position.Z-goal.Z)>200 then entry.attack=nil;return false end
 if not api.nav.clear(entry.actor,target,feet(position),feet(goal)) then entry.attack=nil;return false end
 if entry.attack then
  if api.time>=entry.attack then
   entry.attack=nil
   game(function() statics:ApplyDamage(target,api.settingsNow.damage,entry.ai,entry.actor,StaticFindObject('/Script/Engine.DamageType')) end)
  end
 elseif api.time>=entry.nextAttack then
  stop(entry);entry.attack=api.time+.3;entry.nextAttack=api.time+1.2
  game(function() entry.ai:K2_SetFocus(target);entry.actor:PlayAnimMontage(api.melee,1,FName('None')) end)
 end
 return true
end
function api.tick()
 if not api.active then return true end
 local world,pc,target,statics=context()
 if not world or not same(world,api.world) then
  api.active=false;cleanup();announce('stopped because the player/world changed; Ctrl+P starts again');return true
 end
 if (_G.FoxholeBuildingSaves or {}).busy then
  if not api.dialogPaused then for _,e in ipairs(api.actors) do stop(e) end;api.dialogPaused=true end
  return false
 end
 api.dialogPaused=false;api.time=api.time+.25
 for i=#api.actors,1,-1 do
  local e=api.actors[i]
  if e.recycle and valid(e.actor) and e.actor.Health>0 then
   if api.job and api.job.entry==e then api.job=nil end
   if valid(e.ai) then game(function() e.ai:K2_DestroyActor() end) end
   if valid(e.actor) then game(function() e.actor:K2_DestroyActor() end) end
   table.remove(api.actors,i);api.spawned=math.max(0,api.spawned-1);api.spawnAt=api.time
  elseif not valid(e.actor) then
   -- Unexpected native despawns are replacements, never credited as kills.
   retire(e);table.remove(api.actors,i);api.spawned=math.max(0,api.spawned-1)
  elseif e.actor.Health<=0 then retire(e);table.remove(api.actors,i) end
 end
 if api.nextWave then if api.time>=api.nextWave then nextWave() end;return false end
 if api.spawned<api.settingsNow.count and api.time>=api.spawnAt then
  api.spawnAt=api.time+.5
  local ok,result=pcall(spawn,world,target)
  if not ok or not result then
   api.failed=api.failed+1
   if api.failed%20==0 then announce('still seeking safe spawn ground in the 25–50 m ring') end
   if not ok then api.log('Zombie spawn failed: '..tostring(result));api.spawnAt=api.time+2 end
  end
 end
 if api.spawned>=api.settingsNow.count and #api.actors==0 then
  announce('wave '..api.wave..' cleared; next wave in 5 seconds');api.nextWave=api.time+5;return false
 end
 local goal=point(target)
 if api.job then
  local done,path=api.job.search.step(24)
  if done then
   local e=api.job.entry;e.path=path;e.index=1;e.nextPath=api.time+(path and 4 or 2);e.pathGoal=api.job.goal
   api.job=nil
  end
 end
 for _,e in ipairs(api.actors) do
  local position=point(e.actor)
  if attack(e,target,statics,position,goal) then
   e.path=nil;e.progress=position;e.stuck=0
  else
   e.progress=e.progress or e.last
   if distance(position,e.progress)>=25 then e.stuck=0;e.progress=position else e.stuck=e.stuck+.25 end
   e.last=position
   if e.stuck>=5 then e.recycle=true;stop(e) end
   local need=not e.path or (e.pathGoal and distance(e.pathGoal,goal)>1000) or e.stuck>3
   if need and api.time>=e.nextPath and not api.job then
    local job,path=api.nav.path(e.actor,target,feet(position),feet(goal))
    e.nextPath=api.time+2
    if job then api.job={entry=e,search=job,goal=goal}
    else e.path=path;e.pathGoal=goal;e.index=1 end
   end
   local path=e.path
   if path then
    local waypoint=path[e.index]
    while waypoint and distance(position,waypoint)<150 do e.index=e.index+1;waypoint=path[e.index] end
    if not waypoint then e.path=nil;e.nextPath=0
    elseif e.issued~=waypoint then
     local result=game(function() return e.ai:MoveToLocation({X=waypoint.X,Y=waypoint.Y,Z=waypoint.Z+95},80,false,false,false,false,nil,false) end)
     e.issued=waypoint
     if result==0 then e.path=nil;e.nextPath=api.time+2 end
    end
   end
  end
 end
 return false
end
function api.toggle()
 if api.active then
  api.active=false;api.timer=nil
  dofile(directory..'zombie-map.lua').stop()
  for _,e in ipairs(api.actors) do stop(e) end
  announce('paused on wave '..api.wave..'; Ctrl+P resumes');return
 end
 deaths.prepare()
 local world,pc,target=context()
 if not world then announce('requires a loaded standalone region and a living player');return end
 if not same(world,api.world) then cleanup();api.world=world;api.time=0 end
 if not api.nav then api.nav=dofile(directory..'zombie-navigation.lua').new(world,function() return api.time end) end
 if not valid(api.melee) then api.melee=game(LoadAsset,'/Game/Animation/Character/NWP_NoWeapon/NWP_Melee.NWP_Melee') end
 if api.wave==0 then nextWave() else announce('resumed wave '..api.wave) end
 api.active=true
 dofile(directory..'zombie-map.lua').start(api.log)
 local token={};api.timer=token
 LoopAsync(250,function()
  if api.timer~=token or not api.active then return true end
  local ok,finished=pcall(api.tick)
  if not ok then
   api.active=false;for _,e in ipairs(api.actors) do pcall(stop,e) end
   dofile(directory..'zombie-map.lua').stop()
   api.log('Zombie waves paused after an error: '..tostring(finished));return true
  end
  if finished then dofile(directory..'zombie-map.lua').stop() end
  return finished
 end)
end
function api.install(log)
 api.log=log
 dofile(directory..'zombie-map.lua').install(log)
 if api.installed then return end
 hotkeys.bind('ZombieWaves',0x50,{ModifierKey.CONTROL},function()
  local ok,err=pcall(api.toggle);if not ok then api.log('Zombie toggle failed: '..tostring(err)) end
 end)
 api.installed=true;announce('Ctrl+P starts/pauses zombie waves')
end
return api
