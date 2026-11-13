local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local api=_G.FoxholeZombieDeath or {existing={}}
_G.FoxholeZombieDeath=api
local game=dofile(directory..'game-thread-context.lua')().call
local function valid(o) return o and o:IsValid() end
function api.prepare()
 local engine=FindFirstOf('GameEngine')
 local world=valid(engine) and valid(engine.GameViewport) and engine.GameViewport.World
 assert(valid(world) and not valid(world.NetDriver),'Zombie deaths require standalone world')
 if api.ready and api.world==world:GetAddress() then return end
 api.world=world:GetAddress();api.existing={}
 for _,bag in ipairs(FindAllOf('BackpackItemPickup') or {}) do api.existing[bag:GetAddress()]=true end
 api.fall=game(LoadAsset,'/Game/Animation/Character/RFL_Rifle/RFL_wounded_FallFromStand.RFL_wounded_FallFromStand')
 assert(valid(api.fall),'Native character collapse animation unavailable')
 api.ready=true
end
function api.play(actor,log)
 if not valid(actor) then return end
 api.prepare()
 local position=game(function() return actor:K2_GetActorLocation() end)
 local address=actor:GetAddress();local worldAddress=api.world
 local function cleanBags()
  local engine=FindFirstOf('GameEngine')
  local world=valid(engine) and valid(engine.GameViewport) and engine.GameViewport.World
  if not valid(world) or valid(world.NetDriver) or world:GetAddress()~=worldAddress then return end
  for _,bag in ipairs(FindAllOf('BackpackItemPickup') or {}) do
   if valid(bag) and not api.existing[bag:GetAddress()] then
    local owner=bag.Owner;local instigator=bag.Instigator
    local other=(valid(owner) and owner:IsA('/Script/War.SimCharacter') and owner:GetAddress()~=address)
     or (valid(instigator) and instigator:IsA('/Script/War.SimCharacter') and instigator:GetAddress()~=address)
    if not other then
     local p=game(function() return bag:K2_GetActorLocation() end)
     if (p.X-position.X)^2+(p.Y-position.Y)^2<175^2 and math.abs(p.Z-position.Z)<250 then
      game(function() bag:K2_DestroyActor() end)
     end
    end
   end
  end
 end
 cleanBags()
 for _,delay in ipairs({150,750,4200}) do LoopAsync(delay,function() cleanBags();return true end) end
 local ok,err=pcall(function()
  local mesh=actor.Mesh
  if not valid(mesh) then return end
  game(function() mesh:SetAllBodiesSimulatePhysics(false) end)
  game(function() mesh:SetSimulatePhysics(false) end)
  game(function() actor:SetActorHiddenInGame(false) end)
  game(function() mesh:PlayAnimation(api.fall,false) end)
 end)
 if not ok then log('Zombie death animation failed: '..tostring(err)) end
end
return api
