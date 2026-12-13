-- Spawn a rare resource node at the terrain point under the mouse cursor.
--   rarenode            spawn the rare (Wreckage) resource node at the cursor
--   rarenode NAME       spawn the known resource node whose class name contains NAME
--   rarenode list       list the resource node classes found (scan also checks every loaded class)
--   rarenode clear      remove the nodes this command spawned
-- The rare node class is read from the region's own resource fields
-- (ResourceField.SecondaryResourceToSpawn), so no asset path is hard-coded.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local api=_G.FoxholeRareNode or {spawned={}}
_G.FoxholeRareNode=api
api.revision=5
api.spawned=api.spawned or {}
local function valid(o) return o~=nil and o:IsValid() end

local function context()
 local engine=FindFirstOf('GameEngine')
 local world=valid(engine) and valid(engine.GameViewport) and engine.GameViewport.World
 assert(valid(world) and not valid(world.NetDriver) and valid(world.AuthorityGameMode)
  and world.AuthorityGameMode:IsA('/Script/War.SimGameMode'),'Resource nodes require the standalone explorer')
 local pc=StaticFindObject('/Script/Engine.Default__GameplayStatics'):GetPlayerController(world,0)
 assert(valid(pc) and pc:IsLocalController() and pc:HasAuthority() and valid(pc.Pawn),'Local player unavailable')
 return world,pc
end

local function className(cls) return cls:GetFName():ToString() end

-- Mesh names on a placed node, e.g. ResourceRare01.
local function meshNames(actor)
 local names={}
 local meshClass=StaticFindObject('/Script/Engine.StaticMeshComponent')
 for _,ref in ipairs(actor:K2_GetComponentsByClass(meshClass) or {}) do
  local c=ref:get()
  if valid(c) and valid(c.StaticMesh) then names[#names+1]=c.StaticMesh:GetFName():ToString() end
 end
 return names
end

-- The rare node is the one gathered for Wreckage; match rare/wreck in its class,
-- mesh or the pickup it drops.
local function rareText(text)
 text=(text or ''):lower()
 return text:find('rare',1,true) or text:find('wreck',1,true)
end
local function looksRare(name,meshes,pickup)
 if rareText(name) or rareText(pickup) then return true end
 for _,m in ipairs(meshes or {}) do if rareText(m) then return true end end
 return false
end
local function pickupName(cls)
 local ok,name=pcall(function()
  local cdo=cls:GetCDO()
  local pickup=valid(cdo) and cdo.ResourcePickupClass
  return valid(pickup) and pickup:GetFName():ToString() or nil
 end)
 return ok and name or nil
end

-- Guessed blueprint locations, tried only when nothing in the region is rare.
local guesses={'/Game/Blueprints/Resources/','/Game/Blueprints/World/Resources/','/Game/Blueprints/WorldResources/',
 '/Game/Blueprints/Resources/Rare/','/Game/Blueprints/Items/Resources/'}
local guessNames={'BPWreckage','BPWreckageResource','BPResourceWreckage','BPWreckageNode','BPResourceRare01','BPResourceRare','BPRareResource','BPRareMetalResource','BPRareMetal','ResourceRare01','BPResourceRareMetal'}

-- Every resource node class this session can see, rare ones first.
local function catalog(deep)
 local rows,seen={}, {}
 local function add(cls,source,meshes)
  if not valid(cls) then return end
  local key=cls:GetAddress()
  local row=seen[key]
  if not row then
   row={class=cls,name=className(cls),source=source,count=0,meshes={},pickup=pickupName(cls)}
   seen[key]=row;rows[#rows+1]=row
  end
  row.count=row.count+1
  if meshes and #row.meshes==0 then row.meshes=meshes end
  if source=='secondary' then row.source=source end
  row.rare=row.source=='secondary' or looksRare(row.name,row.meshes,row.pickup) and true or false
  -- Wreckage-dropping nodes win over other rare ones (e.g. BPRareMetalTier2Resource).
  row.wreck=(rareText(row.name) and row.name:lower():find('wreck',1,true) or (row.pickup or ''):lower():find('wreck',1,true)) and true or false
 end
 local function nextTier(obj)
  pcall(function() obj.PossibleNextTierResources:ForEach(function(_,e) add(e:get(),'next tier') end) end)
 end
 for _,field in ipairs(FindAllOf('ResourceField') or {}) do
  if valid(field) then add(field.SecondaryResourceToSpawn,'secondary');add(field.ResourceClass,'field') end
 end
 for _,spawner in ipairs(FindAllOf('WorldResourceSpawner') or {}) do
  if valid(spawner) then add(spawner.ResourceClass,'spawner') end
 end
 for _,node in ipairs(FindAllOf('Resource') or {}) do
  if valid(node) then
   local ok,meshes=pcall(meshNames,node)
   add(node:GetClass(),'placed',ok and meshes or nil);nextTier(node)
  end
 end
 local function anyRare() for _,r in ipairs(rows) do if r.rare then return true end end end
 if deep or not anyRare() then
  -- Loaded blueprint classes that derive from War.Resource, placed or not.
  local resource=StaticFindObject('/Script/War.Resource')
  ForEachUObject(function(o)
   if o:IsA('/Script/Engine.BlueprintGeneratedClass') then
    local ok,isResource=pcall(function() local cdo=o:GetCDO();return valid(cdo) and cdo:IsA(resource) end)
    if ok and isResource then add(o,'loaded') end
   end
  end)
 end
 if not anyRare() then
  for _,dir in ipairs(guesses) do
   for _,n in ipairs(guessNames) do
    local path=dir..n..'.'..n..'_C'
    local cls=StaticFindObject(path)
    if not valid(cls) then local ok,loaded=pcall(LoadAsset,path);if ok then cls=loaded end end
    if valid(cls) then add(cls,'asset');seen[cls:GetAddress()].rare=true end
   end
  end
 end
 table.sort(rows,function(a,b)
  if a.rare~=b.rare then return a.rare end
  if a.wreck~=b.wreck then return a.wreck end
  if a.count~=b.count then return a.count>b.count end
  return a.name<b.name
 end)
 local rareCount=0;for _,r in ipairs(rows) do if r.rare then rareCount=rareCount+1 end end
 return rows,rareCount
end

local ray,ground
local function cursorGround(world,pc)
 ray=ray or assert(package.loadlib(directory..'foxhole-placement-v10-r4.dll','cursor_ray'))
 ground=ground or assert(package.loadlib(directory..'foxhole-world-v20-r4.dll','ground_height'))
 local hit,x,y,z,dx,dy,dz=ray(pc:GetAddress())
 assert(hit==1 and dz<-0.0001,'Cursor does not point at the ground')
 local system=StaticFindObject('/Script/Engine.Default__KismetSystemLibrary')
 -- Walk the cursor ray down onto the terrain, refining the height each step.
 local height=pc.Pawn:K2_GetActorLocation().Z
 local px,py
 for _=1,6 do
  local t=(height-z)/dz
  assert(t>=0 and t<=100000,'Cursor ground point is out of range')
  px,py=x+dx*t,y+dy*t
  local found,h=ground(system:GetAddress(),world:GetAddress(),px,py)
  assert(found==1,'No ground under the cursor')
  if math.abs(h-height)<1 then height=h;break end
  height=h
 end
 return {X=px,Y=py,Z=height}
end

local function spawn(world,pc,row)
 local point=cursorGround(world,pc)
 local rotation={Pitch=0,Yaw=math.random()*360,Roll=0}
 local actor=world:SpawnActor(row.class,point,rotation)
 assert(valid(actor),'Resource node spawn failed: '..row.name)
 -- Snap the node's base to the terrain (BeginPlay can move it).
 local found,h=ground(StaticFindObject('/Script/Engine.Default__KismetSystemLibrary'):GetAddress(),world:GetAddress(),point.X,point.Y)
 if found==1 then point.Z=h end
 actor:K2_SetActorLocation(point,false,{},true)
 actor:SetActorHiddenInGame(false)
 api.spawned[#api.spawned+1]=actor
 return actor,point
end

local function clear()
 local count=0
 for _,actor in ipairs(api.spawned) do
  if valid(actor) then actor:K2_DestroyActor();count=count+1 end
 end
 api.spawned={}
 return count
end

function api.run(args,say)
 local world,pc=context()
 local verb=(args[1] or ''):lower()
 if verb=='clear' then say('Removed '..clear()..' spawned resource nodes.');return end
 local rows,rareCount=catalog()
 if verb=='list' or verb=='scan' then
  if verb=='scan' then rows,rareCount=catalog(true) end
  if #rows==0 then say('No resource node classes found in this region.');return end
  for i,row in ipairs(rows) do
   say(string.format('%d. %s [%s%s, x%d] mesh=%s drops=%s',i,row.name,row.rare and 'RARE, ' or '',row.source,row.count,
    #row.meshes>0 and table.concat(row.meshes,'/') or '?',row.pickup or '?'))
  end
  say('rarenode spawns the first RARE entry'..(rareCount>0 and '' or ' (none found)')..'; rarenode NAME or NUMBER picks another.')
  return
 end
 local row
 if verb=='' then
  -- The wreckage node (BPRareResource_C) is loaded but usually not placed, so
  -- find it in the deep scan once and remember the class.
  if valid(api.wreckClass) then
   row={class=api.wreckClass,name=className(api.wreckClass),rare=true,wreck=true}
  else
   if not (rows[1] and rows[1].wreck) then rows=catalog(true) end
   if rows[1] and rows[1].wreck then api.wreckClass=rows[1].class end
  end
  row=row or rows[1]
  assert(row and row.rare,'No rare resource node class found; rarenode list shows the node types it did find')
 else
  local index=tonumber(verb)
  if index then row=rows[index] end
  if not row then for _,r in ipairs(rows) do if r.name:lower():find(verb,1,true) then row=r;break end end end
  assert(row,'No resource node matches "'..verb..'"; rarenode list shows the options')
 end
 local actor,point=spawn(world,pc,row)
 say(string.format('Spawned %s at %.0f, %.0f, %.0f',row.name,point.X,point.Y,point.Z))
end

function api.install(log)
 api.log=log
 if api.commandInstalled then return api end
 RegisterConsoleCommandHandler('rarenode',function(_,args,output)
  args=args or {}
  -- The console output device is only safe during this call; results go to the log.
  if output then output:Log('rarenode: queued (result in the UE4SS log)') end
  local function say(text) if api.log then api.log(text) end end
  ExecuteInGameThread(function()
   -- Reload the module each call so edits apply without restarting the game.
   local loaded,fresh=pcall(dofile,directory..'rare-node.lua')
   local run=(loaded and fresh and fresh.run) or api.run
   local ok,err=pcall(dofile(directory..'game-thread-context.lua')().call,run,args,say)
   if not ok then
    if type(err)=='function' then local _,detail=pcall(err);err=detail end
    say('rarenode: '..tostring(err))
   end
  end)
  return true
 end)
 api.commandInstalled=true
 if log then log('Rare resource nodes: rarenode spawns one at the cursor; rarenode list / NAME / clear') end
 return api
end
return api
