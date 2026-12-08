local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local api=_G.FoxholeZombieActors or {}
_G.FoxholeZombieActors=api
local function valid(o) return o and o:IsValid() end
local game=dofile(directory..'game-thread-context.lua')().call
function api.spawn(world,position,team,health,speed)
 assert(valid(world) and not valid(world.NetDriver) and valid(world.AuthorityGameMode)
  and world.AuthorityGameMode:IsA('/Script/War.SimGameMode'),'Zombies require standalone explorer authority')
 if not valid(api.class) then api.class=game(LoadAsset,'/Game/Blueprints/Character/Character.Character_C') end
 local defer=assert(package.loadlib(directory..'foxhole-placement-v10-r3.dll','spawn_deferred'))
 local address=defer(world:GetAddress(),api.class:GetAddress(),position.X,position.Y,position.Z,0,0,0,0)
 assert(address~=0,'Zombie character spawn failed')
 local actor
 for _,o in ipairs(FindAllOf('PlayerCharacter') or {}) do if o:GetAddress()==address then actor=o;break end end
 assert(valid(actor),'Zombie character wrapper unavailable')
 local ok,err=pcall(function()
  actor.TeamId=team;actor.MaxHealth=health;actor.Health=health;actor.bGiveStarterKit=false
  actor.AIControllerClass=StaticFindObject('/Script/AIModule.AIController');actor.AutoPossessAI=2
  actor.bCanBeDamaged=true
  local finish=assert(package.loadlib(directory..'foxhole-world-v20-r3.dll','finish_connector'))
  assert(finish(address,position.X,position.Y,position.Z,0,0,0)==1,'Zombie construction failed')
  game(function() actor:OnRep_TeamIdNotify() end)
  -- OnRep_Health takes the previous health value.
  game(function() actor:OnRep_Health(health) end)
  game(function() actor:SpawnDefaultController() end)
  game(function() actor:SetLifeSpan(0) end)
  local lifetime=assert(package.loadlib(directory..'foxhole-vehicle-v44-r3.dll','zombie_lifetime'))
  assert(lifetime(world:GetAddress(),address)==1,'Zombie lifetime initialization failed')
  actor.UniformType=17
  game(function() actor:OnRep_UniformType() end)
  actor.CharacterMovement.MaxWalkSpeed=speed
  if not valid(api.material) then api.material=game(LoadAsset,'/Game/Materials/Character/Event/ZombieM.ZombieM') end
  if valid(api.material) then game(function() actor.Mesh:SetMaterial(0,api.material) end) end
  assert(valid(actor.Controller),'Zombie AI controller unavailable')
  game(function() actor:SetActorScale3D({X=1,Y=1,Z=1});actor:SetActorHiddenInGame(false) end)
 end)
 if not ok then game(function() actor:K2_DestroyActor() end);error(err) end
 return actor,actor.Controller
end
return api
