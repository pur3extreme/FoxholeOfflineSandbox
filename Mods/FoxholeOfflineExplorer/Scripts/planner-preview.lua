-- Visual-only group preview: plain mesh actors, no game structures or collision.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local hotkeys=dofile(directory..'hotkeys.lua')
local api=_G.FoxholePlannerPreview or {};_G.FoxholePlannerPreview=api
local layout=dofile(directory..'planner-layout.lua')
local game=dofile(directory..'game-thread-context.lua')().call
local validation=dofile(directory..'planner-validation.lua')
local powerLines=dofile(directory..'power-lines.lua')
local down=assert(package.loadlib(directory..'foxhole-vehicle-v19-r4.dll','explorer_key_down'))
local ray=assert(package.loadlib(directory..'foxhole-placement-v10-r4.dll','cursor_ray'))
local ground=assert(package.loadlib(directory..'foxhole-world-v20-r4.dll','ground_height'))
local wheelInput=assert(package.loadlib(directory..'foxhole-layout-input-v4-r4.dll','layout_input'))
local wheelDelta=assert(package.loadlib(directory..'foxhole-layout-input-v4-r4.dll','layout_wheel'))
local clock=assert(package.loadlib(directory..'foxhole-world-v20-r4.dll','clock_ms'))
local function valid(o) return o and o:IsValid() end
local function key(k) return down(k)==1 end
local cube='/Engine/BasicShapes/Cube.Cube'
local cache={}
local function asset(path)
 if not valid(cache[path]) then cache[path]=game(LoadAsset,path) end
 return cache[path]
end
function api.captureWheel(enabled)
 assert(wheelInput(enabled and 1 or 0)==1,'Layout scroll capture unavailable')
end
function api.clear()
 api.captureWheel(false)
 if valid(api.pc) and api.previousCursor~=nil then
  local camera=_G.FoxholeNativeCameraState
  if camera then api.pc.bShowMouseCursor=camera.mode~='free' else api.pc.bShowMouseCursor=api.previousCursor end
 end
 api.invalidMaterial=nil;api.validation=nil;api.validationPose=nil;api.visualRows=nil;api.validationTopology=nil;api.validationHeld=false
 api.previousCursor=nil
 api.active=false;api.rotateAnchor=nil
 for _,actor in ipairs(api.actors or {}) do if valid(actor) then game(function() actor:K2_DestroyActor() end) end end
 if valid(api.root) then game(function() api.root:K2_DestroyActor() end) end
 api.actors={};api.handles={};api.root=nil;api.specs=nil
end
local function specs(rows)
 local result={
  {mesh=cube,position={X=0,Y=0,Z=25},rotation={Pitch=0,Yaw=0,Roll=0},scale={X=3,Y=.08,Z=.08}},
  {mesh=cube,position={X=0,Y=0,Z=25},rotation={Pitch=0,Yaw=90,Roll=0},scale={X=3,Y=.08,Z=.08}},
 }
 for rowIndex,row in ipairs(rows) do
  local p,r=row.position,row.rotation;local model=layout.catalog.entries[row.plannerKey] or {width=5,length=5}
  local function add(mesh,pos,rot,scale)
   result[#result+1]={mesh=mesh,position=pos,rotation=rot,scale=scale,row=rowIndex}
  end
  if row.kind=='vehicle' then
   local vehicle=layout.catalog.vehicleEntries[row.plannerKey or layout.catalog.vehicleReverse[row.code]]
   assert(vehicle,'Vehicle preview model unavailable: '..row.code)
   local names,done={},{};for _,part in ipairs(vehicle.preview)do names[part.name]=part end
   local function append(part)
    if done[part.name]then return end;done[part.name]=true
    local parent=names[part.parent];if parent then append(parent)end
    local cp,cr,cs=part.position or{},part.rotation or{},part.scale or{}
    local x,y=layout.rotate((cp.X or 0)*row.scale.X,(cp.Y or 0)*row.scale.Y,r.Yaw)
    add(part.asset,{X=p.X+x,Y=p.Y+y,Z=p.Z+(cp.Z or 0)*row.scale.Z},
     {Pitch=r.Pitch+(cr.Pitch or 0),Yaw=r.Yaw+(cr.Yaw or 0),Roll=r.Roll+(cr.Roll or 0)},
     {X=row.scale.X*(cs.X or 1),Y=row.scale.Y*(cs.Y or 1),Z=row.scale.Z*(cs.Z or 1)})
    local visual=result[#result];visual.handle=rowIndex..':'..part.name
    if parent then visual.attach=rowIndex..':'..part.parent;visual.socket=part.socket;visual.relativePosition={X=cp.X or 0,Y=cp.Y or 0,Z=cp.Z or 0};visual.relativeRotation={Pitch=cr.Pitch or 0,Yaw=cr.Yaw or 0,Roll=cr.Roll or 0};visual.relativeScale={X=cs.X or 1,Y=cs.Y or 1,Z=cs.Z or 1}end
   end
   for _,part in ipairs(vehicle.preview)do append(part)end
  elseif row.code=='PowerLine' and row.connector then
   local a,b=powerLines.previewEndpoints(rows,row,layout.catalog)
   local dx,dy=b.X-a.X,b.Y-a.Y;local sag=math.sqrt(dx*dx+dy*dy)*.04;local previous=a
   for i=1,12 do local t=i/12
    local q={X=a.X+dx*t,Y=a.Y+dy*t,Z=a.Z+(b.Z-a.Z)*t-4*sag*t*(1-t)}
    local x,y,z=q.X-previous.X,q.Y-previous.Y,q.Z-previous.Z;local horizontal=math.sqrt(x*x+y*y)
    add(cube,{X=(q.X+previous.X)/2,Y=(q.Y+previous.Y)/2,Z=(q.Z+previous.Z)/2},
     {Pitch=math.deg(math.atan(z,horizontal)),Yaw=math.deg(math.atan(y,x)),Roll=0},{X=math.sqrt(horizontal*horizontal+z*z)/100+.02,Y=.05,Z=.05})
    previous=q
   end
  elseif row.connector then
   local target=row.connector.TargetLocation;local yaw=math.rad(r.Yaw);local endYaw=math.rad(layout.connectorEndHandleYaw(row))
   local distance=math.sqrt((target.X-p.X)^2+(target.Y-p.Y)^2)*.4
   local previous=p
   for i=1,12 do local t=i/12;local u=1-t
    local q={X=u^3*p.X+3*u*u*t*(p.X+math.cos(yaw)*distance)+3*u*t*t*(target.X+math.cos(endYaw)*distance)+t^3*target.X,
       Y=u^3*p.Y+3*u*u*t*(p.Y+math.sin(yaw)*distance)+3*u*t*t*(target.Y+math.sin(endYaw)*distance)+t^3*target.Y,Z=p.Z+(target.Z-p.Z)*t+15}
    local dx,dy=q.X-previous.X,q.Y-previous.Y
    add(cube,{X=(previous.X+q.X)/2,Y=(previous.Y+q.Y)/2,Z=(previous.Z+q.Z)/2},{Pitch=0,Yaw=math.deg(math.atan(dy,dx)),Roll=0},{X=math.sqrt(dx*dx+dy*dy)/100+.02,Y=.15,Z=.15});previous=q
   end
  elseif model.preview and #model.preview>0 then
   for _,part in ipairs(model.preview) do
    local cp,cr,cs=part.position,part.rotation,part.scale;local x,y=layout.rotate((cp.X or 0)*row.scale.X,(cp.Y or 0)*row.scale.Y,r.Yaw)
    add(part.mesh,{X=p.X+x,Y=p.Y+y,Z=p.Z+(cp.Z or 0)*row.scale.Z},{Pitch=r.Pitch+(cr.Pitch or 0),Yaw=r.Yaw+(cr.Yaw or 0),Roll=r.Roll+(cr.Roll or 0)},
      {X=row.scale.X*(cs.X or 1),Y=row.scale.Y*(cs.Y or 1),Z=row.scale.Z*(cs.Z or 1)})
   end
  else add(cube,{X=p.X,Y=p.Y,Z=p.Z+15},r,{X=model.width or 5,Y=model.length or 5,Z=.3}) end
 end
 assert(#result<=6000,'Layout preview exceeds 6,000 mesh parts')
 return result
end
function api.start(rows,world,pc,log,confirm,cancel)
 assert(not api.active,'A Planner preview is already active')
 assert(valid(world) and not valid(world.NetDriver) and valid(pc) and pc:HasAuthority() and pc:IsLocalController(),'Planner preview requires standalone authority')
 assert(valid(pc.Pawn) and pc.Pawn:IsA('/Script/War.PlayerCharacter'),'Exit the vehicle before placing a Planner layout')
 api.rows,api.world,api.pc,api.log,api.confirm,api.cancel=rows,world,pc,log,confirm,cancel
 api.validationTopology=validation.new(rows)
 api.ready=false
 api.specs=specs(rows);api.index=1;api.actors={};api.handles={};api.visualRows={};api.validation=nil;api.validationPose=nil;api.validationHeld=false;api.yaw=0;api.height=0
 api.active=true;api.previousCursor=pc.bShowMouseCursor;pc.bShowMouseCursor=true
 local p=game(function() return pc.Pawn:K2_GetActorLocation() end)
 local system=StaticFindObject('/Script/Engine.Default__KismetSystemLibrary')
 api.system=system
 local hit,z=ground(system:GetAddress(),world:GetAddress(),p.X+1000,p.Y)
 assert(hit==1,'No terrain found for Planner preview')
 api.origin={X=p.X+1000,Y=p.Y,Z=z};api.baseHeight=z
 api.active=true
 api.root=game(function() return world:SpawnActor(StaticFindObject('/Script/Engine.StaticMeshActor'),api.origin,{Pitch=0,Yaw=0,Roll=0}) end)
 assert(valid(api.root),'Could not create layout preview root')
 game(function() api.root.StaticMeshComponent:SetMobility(2) end)
 game(function() api.root:SetActorEnableCollision(false) end)
 api.material=asset('/Game/Materials/Structures/BuildGhost.BuildGhost');assert(valid(api.material),'Native build-ghost material unavailable')
 api.captureWheel(true)
 api.active=true;api.leftHeld=true;api.rightHeld=true;api.last=clock()
 log('Planner ghost: move mouse; Q/E rotate; hold right mouse and move the cursor to rotate; mouse wheel raises/lowers the layout (50 cm per notch, Ctrl+wheel in free camera). Hold Shift to validate (invalid buildings turn red); Shift+left-click requires all valid. Left-click places freely; Escape cancels.')
 if not api.timer then api.timer=true;LoopAsync(16,function()
  if not api.active then api.timer=false;return true end
  if api.active then local ok,err=pcall(api.tick)
   if not ok then local cancel=api.cancel;api.clear();if type(err)=='function' then local _,v=pcall(err);err=v end;cancel('Planner preview failed: '..tostring(err)) end
  end
  return false
 end) end
end
local function paint(row,good)
 for _,visual in ipairs(api.visualRows[row] or {}) do
  local material=good==false and api.invalidMaterial or api.material
  if material then for slot=0,visual.slots-1 do game(function() visual.component:SetMaterial(slot,material) end) end end
 end
end
local function invalidMaterial()
 if valid(api.invalidMaterial) then return end
 local parent=asset('/Engine/BasicShapes/BasicShapeMaterial.BasicShapeMaterial')
 assert(valid(parent),'Red validation material unavailable')
 local library=StaticFindObject('/Script/Engine.Default__KismetMaterialLibrary')
 api.invalidMaterial=game(function() return library:CreateDynamicMaterialInstance(api.world,parent,FName('PlannerInvalid')) end)
 assert(valid(api.invalidMaterial),'Cannot create red validation material')
 game(function() api.invalidMaterial:SetVectorParameterValue(FName('Color'),{R=1,G=0,B=0,A=1}) end)
 -- A UPROPERTY reference keeps the dynamic material alive even before an invalid row uses it.
 game(function() api.root.StaticMeshComponent:SetMaterial(0,api.invalidMaterial) end)
end
function api.validate(now)
 if not hotkeys.down('ValidateLayout') then
  if api.validationHeld then for i=1,#api.rows do paint(i,true) end end
  api.validation=nil;api.validationPose=nil;api.validationHeld=false;return
 end
 invalidMaterial();api.validationHeld=true
 local p=api.origin;local pose=api.validationPose
 if not pose or math.abs(p.X-pose.X)>1 or math.abs(p.Y-pose.Y)>1 or math.abs(p.Z-pose.Z)>1 or api.yaw~=pose.yaw then
  -- Keep the last color until its replacement check finishes; moving must not erase red feedback.
  api.validationPose={X=p.X,Y=p.Y,Z=p.Z,yaw=api.yaw};api.validation=nil
 end
 if not api.validation then
  local rows=layout.transform(api.rows,api.origin,api.yaw,0)
  api.validation=validation.new(rows,function(row) return game(validation.native,api.pc,row) end,paint,api.validationTopology)
 end
 if not api.validation.complete then api.validation:step(4) end
end
function api.tick()
 if not api.active then return end
 local engine=FindFirstOf('GameEngine')
 if not valid(api.world) or valid(api.world.NetDriver) or not valid(engine) or not valid(engine.GameViewport) or engine.GameViewport.World:GetAddress()~=api.world:GetAddress() or not valid(api.pc) then
  local cancel=api.cancel;api.clear();cancel('Planner preview canceled because the world changed');return
 end
 if hotkeys.down('Cancel') then local cancel=api.cancel;api.clear();cancel('Planner import canceled; placed buildings unchanged');return end
 api.pc.bShowMouseCursor=true
 local now=clock();local dt=math.min(.1,(now-api.last)/1000);api.last=now
 local right=hotkeys.down('PreviewRotateStep');local left=hotkeys.down('Fire')
 if right and not api.rightHeld and api.ready then
  api.rotateAnchor={X=api.origin.X,Y=api.origin.Y,Z=api.baseHeight}
 elseif not right then
  api.rotateAnchor=nil
 end
 api.rightHeld=right
 api.yaw=api.yaw+((hotkeys.down('PreviewRotateRight') and 1 or 0)-(hotkeys.down('PreviewRotateLeft') and 1 or 0))*60*dt
 api.height=api.height+wheelDelta()/120*50+((hotkeys.down('PreviewRaise') and 1 or 0)-(hotkeys.down('PreviewLower') and 1 or 0))*100*dt
 local ok,x,y,z,dx,dy,dz=ray(api.pc:GetAddress())
 local anchor=api.rotateAnchor
 if anchor then
  api.origin={X=anchor.X,Y=anchor.Y,Z=anchor.Z+api.height}
  if ok==1 and math.abs(dz)>.00001 then
   local t=(anchor.Z-z)/dz
   if t>0 and t<1e6 then
    local vx,vy=x+dx*t-anchor.X,y+dy*t-anchor.Y
    if vx*vx+vy*vy>1 then api.yaw=math.deg(math.atan(vy,vx))%360 end
   end
  end
 elseif ok==1 and math.abs(dz)>.00001 then
  local t=(api.baseHeight-z)/dz
  if t>0 and t<1e6 then
   local px,py=x+dx*t,y+dy*t
   local hit,pz=ground(api.system:GetAddress(),api.world:GetAddress(),px,py)
   if hit==1 then api.baseHeight=pz;api.origin={X=px,Y=py,Z=pz+api.height} end
  end
 end
 game(function() api.root:K2_SetActorLocation(api.origin,false,{},true) end)
 game(function() api.root:K2_SetActorRotation({Pitch=0,Yaw=api.yaw,Roll=0},true) end)
 -- Incremental visual construction avoids a large spawn/load stall on import.
 for n=1,6 do local part=api.specs[api.index];if not part then break end
  local mesh=asset(part.mesh)
  local skeletal=valid(mesh) and mesh:IsA('/Script/Engine.SkeletalMesh')
  if valid(mesh) and (skeletal or mesh:IsA('/Script/Engine.StaticMesh')) then
   local pos=part.position;local x,y=layout.rotate(pos.X,pos.Y,api.yaw)
   local p={X=api.origin.X+x,Y=api.origin.Y+y,Z=api.origin.Z+pos.Z};local r={Pitch=part.rotation.Pitch,Yaw=part.rotation.Yaw+api.yaw,Roll=part.rotation.Roll}
   local actor=game(function() return api.world:SpawnActor(StaticFindObject(skeletal and '/Script/Engine.SkeletalMeshActor' or '/Script/Engine.StaticMeshActor'),p,r) end)
   assert(valid(actor),'Could not create ghost mesh');api.actors[#api.actors+1]=actor
   local component=skeletal and actor.SkeletalMeshComponent or actor.StaticMeshComponent
   game(function() component:SetMobility(2) end)
   game(function() actor:SetActorEnableCollision(false) end)
   if skeletal then game(function() component:SetSkeletalMesh(mesh,true) end)
   else game(function() component:SetStaticMesh(mesh) end) end
   game(function() actor:SetActorScale3D(part.scale) end)
   local count=game(function() return component:GetNumMaterials() end)
   if part.row then api.visualRows[part.row]=api.visualRows[part.row] or {};table.insert(api.visualRows[part.row],{component=component,slots=math.max(1,count)}) end
   for i=0,math.max(0,count-1) do game(function() component:SetMaterial(i,api.material) end) end
   local parent=part.attach and api.handles[part.attach]
   if valid(parent)then
    game(function()actor:K2_AttachToComponent(parent,FName(part.socket~='' and part.socket or 'None'),0,0,0,false)end)
    game(function()actor.RootComponent:K2_SetRelativeLocation(part.relativePosition,false,{},true)end)
    game(function()actor.RootComponent:K2_SetRelativeRotation(part.relativeRotation,false,{},true)end)
    game(function()actor:SetActorRelativeScale3D(part.relativeScale)end)
   else game(function() actor:K2_AttachToComponent(api.root.RootComponent,FName('None'),1,1,1,false) end)end
   if part.handle then api.handles[part.handle]=component end
  end
  api.index=api.index+1
 end
 if api.index>#api.specs and not api.ready then api.ready=true;api.log('Planner ghost ready: '..#api.rows..' buildings, '..#api.actors..' visual meshes; left-click to place or Escape to cancel') end
 if api.ready then api.validate(now) end
 if left and not api.leftHeld and api.index>#api.specs then
  if hotkeys.down('ValidateLayout') and (not api.validation or not api.validation.complete or api.validation.invalid>0) then
   api.log(api.validation and api.validation.complete and ('Placement blocked: '..api.validation.invalid..' invalid layout buildings') or 'Hold the layout still briefly while validation finishes')
   api.leftHeld=left;return
  end
  local rows=layout.transform(api.rows,api.origin,api.yaw,(_G.FoxholeBuildingSaves or {}).nextOrder or 0)
  local confirm=api.confirm;api.clear();confirm(rows);return
 end
 api.leftHeld=left
end
return api
