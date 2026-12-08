-- Collision-free mesh preview. Real vehicle is created only after confirmation.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local hotkeys=dofile(directory..'hotkeys.lua')
local api=_G.FoxholeVehiclePreview or {};_G.FoxholeVehiclePreview=api
local game=dofile(directory..'game-thread-context.lua')().call
local down=assert(package.loadlib(directory..'foxhole-vehicle-v19-r3.dll','explorer_key_down'))
local ray=assert(package.loadlib(directory..'foxhole-placement-v10-r3.dll','cursor_ray'))
local ground=assert(package.loadlib(directory..'foxhole-world-v20-r3.dll','ground_height'))
local clock=assert(package.loadlib(directory..'foxhole-world-v20-r3.dll','clock_ms'))
local boatPlacement=dofile(directory..'boat-placement.lua')
local function valid(o)return o and o:IsValid()end
local function key(k)return down(k)==1 end
local function vector(p)return {X=p.X or 0,Y=p.Y or 0,Z=p.Z or 0}end
local function rotation(p)return {Pitch=p.Pitch or 0,Yaw=p.Yaw or 0,Roll=p.Roll or 0}end
function api.clear()
 if valid(api.pc) and api.previousCursor~=nil then api.pc.bShowMouseCursor=api.previousCursor end
 api.previousCursor=nil
 api.active=false;api.rotateAnchor=nil
 for _,actor in ipairs(api.actors or {})do if valid(actor)then game(function()actor:K2_DestroyActor()end)end end
 api.actors={};api.root=nil
 local browser=_G.FoxholeVehicleBrowser;if browser then browser.releaseInput()end
end
local function load(path)local o=game(LoadAsset,path);return valid(o)and o or nil end
function api.begin(world,pc,index,log,vet)
 assert(not api.active,'Vehicle preview already active')
 if not api.data or api.meshCatalogRevision~=2 then local f=assert(io.open(directory..'vehicle-browser-data.json','rb'));api.data=dofile(directory..'save-json.lua').decode(f:read('*a'));f:close();api.meshCatalogRevision=2 end
 local placement=_G.FoxholeVehiclePlacement
 api.world=world;api.pc=pc;api.previousCursor=pc.bShowMouseCursor;pc.bShowMouseCursor=true;api.index=index;api.log=log;api.vet=math.floor(tonumber(vet) or 0);api.yaw=placement.yaw;api.actors={};api.parts={};api.active=true
 api.row=assert(placement.catalog[index]);api.spec=assert(api.data[api.row.code]);api.baseHeight=game(function()return pc.Pawn:K2_GetActorLocation().Z end)
 api.system=StaticFindObject('/Script/Engine.Default__KismetSystemLibrary')
 api.material=assert(load('/Game/Materials/Structures/BuildGhost.BuildGhost'),'Ghost material unavailable')
 api.root=game(function()return world:SpawnActor(StaticFindObject('/Script/Engine.StaticMeshActor'),{X=0,Y=0,Z=0},{Pitch=0,Yaw=api.yaw,Roll=0})end)
 assert(valid(api.root),'Cannot create vehicle preview');api.actors[1]=api.root
 game(function()api.root.StaticMeshComponent:SetMobility(2);api.root:SetActorEnableCollision(false)end)
 for _,part in ipairs(api.spec.meshes)do
  local mesh=load(part.asset)
  if mesh then
   local skeletal=mesh:IsA('/Script/Engine.SkeletalMesh')
   local actor=game(function()return world:SpawnActor(StaticFindObject(skeletal and '/Script/Engine.SkeletalMeshActor' or '/Script/Engine.StaticMeshActor'),{X=0,Y=0,Z=0},{Pitch=0,Yaw=0,Roll=0})end)
   assert(valid(actor),'Cannot create vehicle mesh');api.actors[#api.actors+1]=actor
   local c=skeletal and actor.SkeletalMeshComponent or actor.StaticMeshComponent
   game(function()c:SetMobility(2)end);game(function()actor:SetActorEnableCollision(false)end)
   if skeletal then game(function()c:SetSkeletalMesh(mesh,true)end)else game(function()c:SetStaticMesh(mesh)end)end
   local slots=game(function()return c:GetNumMaterials()end)
   for slot=0,math.max(0,slots-1)do game(function()c:SetMaterial(slot,api.material)end)end
   api.parts[part.name]={actor=actor,component=c,spec=part}
  end
 end
 assert(#api.actors>1,'No preview meshes available for '..api.row.code)
 for _,visual in pairs(api.parts)do
  local part=visual.spec;local parent=api.parts[part.parent];local c=parent and parent.component or api.root.RootComponent
  game(function()visual.actor:K2_AttachToComponent(c,FName(part.socket~='' and part.socket or 'None'),0,0,0,false)end)
  game(function()visual.actor.RootComponent:K2_SetRelativeLocation(vector(part.position),false,{},true)end)
  game(function()visual.actor.RootComponent:K2_SetRelativeRotation(rotation(part.rotation),false,{},true)end)
  game(function()visual.actor:SetActorRelativeScale3D(vector(part.scale))end)
 end
 api.water=api.spec.category~='Trains' and boatPlacement.context(world,api.row,api.spec.category=='Boats',200) or nil
 api.rail=nil;api.snap=nil;api.lastSnap=0;api.good=nil
 if api.spec.category=='Trains' then api.rail=dofile(directory..'vehicle-rail.lua');api.railContext=api.rail.context(world,api.row) end
 local library=StaticFindObject('/Script/Engine.Default__KismetMaterialLibrary')
 api.red=game(function()return library:CreateDynamicMaterialInstance(world,load('/Engine/BasicShapes/BasicShapeMaterial.BasicShapeMaterial'),FName('VehicleInvalid'))end)
 game(function()api.red:SetVectorParameterValue(FName('Color'),{R=1,G=0,B=0,A=1})end)
 game(function()api.root.StaticMeshComponent:SetMaterial(0,api.red)end)
 api.leftHeld=true;api.rightHeld=true;api.last=clock();api.blockMessage=false
 local vetNote=api.vet>0 and (api.row.vet and ' (Vet '..api.vet..')' or ' (cannot be vetted; spawning normal)') or ''
 log('Vehicle ghost: '..api.row.name..vetNote..'; left-click places; Q/E rotate; hold right mouse and move the cursor to rotate; Escape cancels')
 LoopAsync(16,function()
  if not api.active then return true end
  ExecuteInGameThread(function()
   if not api.active then return end
   local ok,err=pcall(api.update)
   if not ok then api.clear();log('Vehicle preview: '..tostring(err))end
  end)
  return not api.active
 end)
end
function api.update()
 if not valid(api.world)or not valid(api.pc)or valid(api.world.NetDriver)or not valid(api.root)or hotkeys.down('Cancel')then api.clear();return end
 local now=clock();local dt=math.min(.1,math.max(0,(now-api.last)/1000));api.last=now
 api.yaw=(api.yaw+((hotkeys.down('PreviewRotateRight')and 1 or 0)-(hotkeys.down('PreviewRotateLeft')and 1 or 0))*90*dt)%360
 local right=hotkeys.down('PreviewRotateStep')
 if right and not api.rightHeld and api.point then api.rotateAnchor=vector(api.point);api.rotateHeight=api.surfaceHeight end
 if not right then api.rotateAnchor=nil end
 api.rightHeld=right
 local ok,x,y,z,dx,dy,dz=ray(api.pc:GetAddress());api.point=nil
 if api.rotateAnchor then
  local anchor=api.rotateAnchor;api.point=vector(anchor)
  if ok==1 and math.abs(dz)>.00001 then
   local t=((api.rotateHeight or anchor.Z-200)-z)/dz
   if t>0 and t<1e6 then local vx,vy=x+dx*t-anchor.X,y+dy*t-anchor.Y
    if vx*vx+vy*vy>1 then api.yaw=math.deg(math.atan(vy,vx))%360 end
   end
  end
 elseif ok==1 and math.abs(dz)>.00001 then
  local height=api.baseHeight;local px,py
  for i=1,4 do local t=(height-z)/dz;if t<=0 or t>1e6 then px=nil;break end
   px,py=x+dx*t,y+dy*t;local hit,h=ground(api.system:GetAddress(),api.world:GetAddress(),px,py)
   if hit~=1 then px=nil;break end;height=h
  end
  local water,waterline=boatPlacement.cursor(api.water,x,y,z,dx,dy,dz,px and (height-z)/dz)
  if water then api.point=water;api.surfaceHeight=waterline
  elseif px then api.baseHeight=height;api.point={X=px,Y=py,Z=height+200};api.surfaceHeight=height end
 end
 local left=hotkeys.down('Fire')
 local pose=api.point;local angles={Pitch=0,Yaw=api.yaw,Roll=0}
 if api.rail and api.point then
  if now-api.lastSnap>=100 or (left and not api.leftHeld) then
   api.lastSnap=now;local target={X=api.point.X,Y=api.point.Y,Z=api.point.Z-200}
   api.snap=api.rail.snap(api.railContext,target,api.yaw)
  end
  if api.snap then pose=api.snap.point;angles=api.snap.rotation end
 end
 local good=api.point~=nil and (not api.rail or api.snap~=nil)
 if good~=api.good then
  api.good=good;local material=good and api.material or api.red
  for _,visual in pairs(api.parts)do local count=game(function()return visual.component:GetNumMaterials()end)
   for slot=0,math.max(0,count-1)do game(function()visual.component:SetMaterial(slot,material)end)end
  end
 end
 if pose then
  game(function()api.root:K2_SetActorLocation(pose,false,{},true)end)
  game(function()api.root:K2_SetActorRotation(angles,true)end)
 end
 if left and not api.leftHeld and not api.point then
  api.log('Vehicle placement could not find terrain or water under the cursor')
 end
 if left and not api.leftHeld and api.point then
  if not good then
   if not api.blockMessage then api.log('Move the train ghost onto compatible track with room for both bogies');api.blockMessage=true end
  else
   local placement=_G.FoxholeVehiclePlacement;placement.index=api.index;placement.yaw=api.yaw
   local world,pc,index,point,rot,snap,vet=api.world,api.pc,api.index,pose,angles,api.snap,api.vet
   api.clear();game(function()placement.spawnAt(world,pc,index,point,rot,snap,{vet=vet})end)
  end
 end
 api.leftHeld=left
end
return api
