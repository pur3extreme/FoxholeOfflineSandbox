-- Restore map-authored runway ruins once during local hex initialization.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local api=_G.FoxholeRunwayRestoration or {}
_G.FoxholeRunwayRestoration=api
local function valid(o)return o and o:IsValid()end
local function dry(actor,game)
 -- Keep native concrete rendering enabled, with its curing period fully elapsed.
 actor.ConcreteSettler.bEnabled=true
 actor.ConcreteSettler.StartTimeDateTimeTicks=1
 actor.bUsingDryPhysMat=true
 game(function()actor:OnRep_UsingDryPhysMat()end)
end
function api.apply(world,pc,log)
 assert(valid(world) and not valid(world.NetDriver) and valid(world.AuthorityGameMode)
  and world.AuthorityGameMode:IsA('/Script/War.SimGameMode') and valid(pc)
  and pc:IsLocalController() and pc:HasAuthority() and pc.Role==3,'Runways require standalone authority')
 local prefix=world:GetFullName():gsub('^World ','')..':'
 local ruins,completed={},{}
 local game=dofile(directory..'game-thread-context.lua')().call
 local function samePoint(a,b)return (a.X-b.X)^2+(a.Y-b.Y)^2<1 and math.abs(a.Z-b.Z)<1 end
 local function existing(p)for _,row in ipairs(completed)do if samePoint(row.position,p)then return row.actor end end end
 for _,a in ipairs(FindAllOf('Structure') or {}) do
  if valid(a) and valid(a.RootComponent) and not a.bHidden and a:GetFullName():find(prefix,1,true)
   and game(function()return a:HasAuthority()end)
   then
   local code=a.CodeName:ToString()
   if code=='AircraftRunwayDestroyed' or code=='AircraftRunwayT1' then ruins[#ruins+1]=a
   elseif code=='AircraftRunwayT2' then
    local point=a:K2_GetActorLocation()
    if existing(point) then game(function()a:K2_DestroyActor()end)
    else dry(a,game);completed[#completed+1]={actor=a,position=point} end
   end
  end
 end
 if #ruins==0 then return 0,#completed end
 local path='/Game/Blueprints/Structures/Air/BPAircraftRunwayT2.BPAircraftRunwayT2_C'
 local cls=StaticFindObject(path)
 if not valid(cls) then cls=LoadAsset(path) end
 assert(valid(cls) and cls:GetCDO():IsA('/Script/War.AircraftRunway'),'Completed runway class unavailable')
 local defer=assert(package.loadlib(directory..'foxhole-placement-v10-r4.dll','spawn_deferred'))
 local finish=assert(package.loadlib(directory..'foxhole-world-v20-r4.dll','finish_connector'))
 local count=0
 for _,ruin in ipairs(ruins) do
  local p,r,scale=ruin:K2_GetActorLocation(),ruin:K2_GetActorRotation(),ruin:GetActorScale3D()
  if not existing(p) then
  local address=defer(world:GetAddress(),cls:GetAddress(),p.X,p.Y,p.Z,r.Pitch,r.Yaw,r.Roll,0)
  assert(address and address~=0,'Runway restoration spawn failed')
  local actor
  for _,a in ipairs(FindAllOf('AircraftRunway') or {}) do if a:GetAddress()==address then actor=a;break end end
  assert(valid(actor),'Restored runway wrapper unavailable')
  local ok,err=pcall(function()
   actor.TeamId=pc.Pawn.TeamId
   actor.ConcreteSettler.StartTimeDateTimeTicks=1
   assert(game(finish,address,p.X,p.Y,p.Z,r.Pitch,r.Yaw,r.Roll)==1,'Runway construction failed')
   dry(actor,game)
   game(function()actor:SetActorScale3D(scale)end)
   game(function()dofile(directory..'structure-visuals.lua')(actor,pc)end)
  end)
  if not ok then game(function()actor:K2_DestroyActor()end);error(err) end
  completed[#completed+1]={actor=actor,position=p}
  count=count+1
  log('Restored hex runway: '..actor:GetFullName())
  end
  -- Keep the original intact if construction fails; never remove unrelated scenery.
  game(function()ruin:K2_DestroyActor()end)
 end
 return count,#completed
end
function api.watch(world,pc,log)
 if api.ticket and valid(api.ticket.world) and api.ticket.world:GetAddress()==world:GetAddress() then return end
 local ticket={world=world,attempts=0,quiet=0};api.ticket=ticket
 local game=dofile(directory..'game-thread-context.lua')().call
 local function step()
  if api.ticket~=ticket then return true end
  local engine=FindFirstOf('GameEngine')
  local current=valid(engine) and valid(engine.GameViewport) and engine.GameViewport.World
  if not valid(current) or not valid(world) or current:GetAddress()~=world:GetAddress() then api.ticket=nil;return true end
  ticket.attempts=ticket.attempts+1
  local ok,count,ready=pcall(game,function()return api.apply(world,pc,log)end)
  if ok and ready>0 and count==0 then ticket.quiet=ticket.quiet+1 else ticket.quiet=0 end
  if not ok and not ticket.errorLogged then log('Runway initialization retry: '..tostring(count));ticket.errorLogged=true end
  if ticket.quiet>=4 or ticket.attempts>=45 then api.ticket=nil;return true end
  return false
 end
 if not step() then LoopAsync(1000,step) end
end
return api
