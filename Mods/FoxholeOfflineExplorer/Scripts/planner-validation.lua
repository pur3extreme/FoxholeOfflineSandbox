-- Shift-only layout validation. Ghost actors remain collision-free; checks see the real world.
local d=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local layout=dofile(d..'planner-layout.lua')
local api={}
local function box(row)
 local m=layout.catalog.entries[row.plannerKey] or {}
 local a=math.rad(row.rotation.Yaw-(m.nativeYawOffset or 0))
 return {x=row.position.X,y=row.position.Y,z=row.position.Z,hx=(m.width or 5)*50*row.scale.X,
 hy=(m.length or 5)*50*row.scale.Y,c=math.cos(a),s=math.sin(a),foundation=m.isFoundation or row.code:match('^Foundation')~=nil,
 deck=(m.foundationSurface or 40)*row.scale.Z}
end
local function contains(a,b)
 local x,y=b.x-a.x,b.y-a.y
 return math.abs(x*a.c+y*a.s)<=a.hx+.1 and math.abs(-x*a.s+y*a.c)<=a.hy+.1
end
local function overlap(a,b)
 local x,y=b.x-a.x,b.y-a.y
 for _,axis in ipairs({{a.c,a.s},{-a.s,a.c},{b.c,b.s},{-b.s,b.c}}) do
  local u,v=axis[1],axis[2]
  local ra=a.hx*math.abs(a.c*u+a.s*v)+a.hy*math.abs(-a.s*u+a.c*v)
  local rb=b.hx*math.abs(b.c*u+b.s*v)+b.hy*math.abs(-b.s*u+b.c*v)
  if math.abs(x*u+y*v)>=ra+rb-.1 then return false end
 end
 return true
end
function api.new(rows,check,paint,topology)
 local state={rows=rows,check=check,paint=paint,index=1,results={},supports={},queue={},complete=false,invalid=0}
 if topology then state.supports=topology.supports;state.queue=topology.queue;for i,row in ipairs(rows) do if (row.code=='PowerLine' or row.kind=='vehicle') then state.results[i]=true;paint(i,true) end end else
 local boxes={};for i,row in ipairs(rows) do boxes[i]=box(row) end
 for i,b in ipairs(boxes) do
  if (rows[i].code=='PowerLine' or rows[i].kind=='vehicle') then state.results[i]=true;if paint then paint(i,true) end
  elseif not b.foundation then
   local onDeck=false
   for _,f in ipairs(boxes) do if f.foundation and math.abs(b.z-f.z-f.deck)<=5 and contains(f,b) then onDeck=true;break end end
   if onDeck then
    local supports={}
    for j,f in ipairs(boxes) do if f.foundation and math.abs(b.z-f.z-f.deck)<=5 and overlap(f,b) then supports[#supports+1]=j end end
    state.supports[i]=supports
   end
  end
 end
 -- Foundations first, so supported buildings inherit a definitive result.
 for i,b in ipairs(boxes) do if b.foundation then state.queue[#state.queue+1]=i end end
 for i,b in ipairs(boxes) do if rows[i].code~='PowerLine' and rows[i].kind~='vehicle' and not b.foundation and not state.supports[i] then state.queue[#state.queue+1]=i end end
 end
 function state:step(budget)
  for n=1,budget do
   local i=self.queue[self.index];if not i then break end
   local ok,value=pcall(self.check,self.rows[i])
   self.results[i]=ok and value==true
   self.paint(i,self.results[i]);self.index=self.index+1
  end
  if self.index>#self.queue then
   for i,foundations in pairs(self.supports) do
    local good=true;for _,j in ipairs(foundations) do good=good and self.results[j]==true end
    self.results[i]=good;self.paint(i,good)
   end
   self.complete=true;self.invalid=0
   for _,result in ipairs(self.results) do if not result then self.invalid=self.invalid+1 end end
  end
 end
 return state
end
local footprints,surfaceRules={},{}
local function cdo(row)
 if not row.class then return end
 local cls=StaticFindObject(row.class)
 if not cls or not cls:IsValid() then cls=LoadAsset(row.class) end
 if cls and cls:IsValid() then return cls:GetCDO() end
end
local function footprint(row)
 local cached=footprints[row.code];if cached then return cached end
 local model=layout.catalog.entries[row.plannerKey] or {}
 local result={x=0,y=0,z=100,hx=math.max(20,(model.width or 1)*50-3),hy=math.max(20,(model.length or 1)*50-3),hz=95,yaw=-(model.nativeYawOffset or 0)}
 -- Use the game's own ghost footprint where that class defines one.
 if row.class then
  local ok,native=pcall(function()
   local ghost=cdo(row).BuildGhostClass
   if not ghost or not ghost:IsValid() then return end
   local component=ghost:GetCDO().BuildFootprintComponent
   if not component or not component:IsValid() then return end
   local half=component:GetUnscaledBoxExtent();local offset=component.RelativeLocation
   return {x=offset.X,y=offset.Y,z=offset.Z,hx=math.max(5,half.X-2),hy=math.max(5,half.Y-2),hz=math.max(5,half.Z-2),yaw=component.RelativeRotation.Yaw}
  end)
  if ok and native then result=native end
 end
 footprints[row.code]=result;return result
end
local function rules(row)
 if surfaceRules[row.code] then return surfaceRules[row.code] end
 local source=cdo(row)
 if not source or not source:IsValid() then return end
 local track=source:IsA('/Script/War.RailwayTrack')
 local forbidden={}
 local checksRoads=false
 local materials=track and source.RoadCheckPhysMaterials or source.NoBuildPhysicalMaterials
 materials:ForEach(function(_,entry)
  local material=entry:get()
  if material and material:IsValid() then
   forbidden[material:GetAddress()]=true
   if material:GetFullName():match('%.T[123]RoadPhys$') then checksRoads=true end
  end
 end)
 -- Map-authored roads can report the shared material instead of a tiered one.
 if checksRoads then
  local path='/Game/PhysicalMaterials/RoadPhys.RoadPhys'
  local road=StaticFindObject(path)
  if not road or not road:IsValid() then road=LoadAsset(path) end
  if road and road:IsValid() then forbidden[road:GetAddress()]=true end
 end
 local result={track=track,forbidden=forbidden}
 surfaceRules[row.code]=result
 return result
end
function api.surface(pc,row,system,world,hit,f,scale)
 local rule=rules(row)
 if not rule or not next(rule.forbidden) then return true end
 if not api.materialBridge then
  api.materialBridge=assert(package.loadlib(d..'foxhole-planner-validation-v3-r5.dll','layout_surface_material'))
 end
 local systemAddress,worldAddress,pawnAddress,hitAddress=
  system:GetAddress(),world:GetAddress(),pc.Pawn:GetAddress(),hit:GetAddress()
 local function allowed(x,y,z)
  local material=api.materialBridge(systemAddress,worldAddress,pawnAddress,hitAddress,x,y,z)
  return not rule.forbidden[material]
 end
 local p=row.position
 if rule.track and row.connector then
  local target=row.connector.TargetLocation
  return allowed(p.X,p.Y,p.Z) and allowed(target.X,target.Y,target.Z)
 end
 local cx,cy=layout.rotate(f.x*scale.X,f.y*scale.Y,row.rotation.Yaw)
 for ix=-1,1 do
  for iy=-1,1 do
   local dx,dy=layout.rotate(ix*f.hx*scale.X,iy*f.hy*scale.Y,row.rotation.Yaw+f.yaw)
   if not allowed(p.X+cx+dx,p.Y+cy+dy,p.Z) then return false end
  end
 end
 return true
end
function api.physics(pc,row)
 if not api.physicsBridge then api.physicsBridge=assert(package.loadlib(d..'foxhole-planner-validation-v3-r5.dll','footprint_check')) end
 local system=StaticFindObject('/Script/Engine.Default__KismetSystemLibrary')
 local land=StaticFindObject('/Script/Landscape.LandscapeProxy');local hit=StaticFindObject('/Script/Engine.HitResult')
 local world=FindFirstOf('GameEngine').GameViewport.World
 local f=footprint(row);local scale=row.scale or {X=1,Y=1,Z=1}
 local x,y=layout.rotate(f.x*scale.X,f.y*scale.Y,row.rotation.Yaw)
 local p=row.position
 local code=api.physicsBridge(system:GetAddress(),world:GetAddress(),pc.Pawn:GetAddress(),land:GetAddress(),hit:GetAddress(),
  p.X+x,p.Y+y,p.Z+f.z*scale.Z,f.hx*scale.X,f.hy*scale.Y,f.hz*scale.Z,row.rotation.Yaw+f.yaw,p.Z,row.code:match('^Foundation') and 200 or 100)
 if code~=0 then return false,code end
 if not api.surface(pc,row,system,world,hit,f,scale) then return false,14 end
 return true,0
end
function api.native(pc,row)
 if (row.code=='PowerLine' or row.kind=='vehicle') then return true,0 end
 if not api.bridge then api.bridge=assert(package.loadlib(d..'foxhole-planner-validation-v3-r5.dll','validate_layout')) end
 local c=row.connector;local p=row.position;local r=row.rotation
 local target=c and c.TargetLocation or {X=0,Y=0,Z=0};local tr=c and c.TargetRotation or {Pitch=0,Yaw=0,Roll=0}
 local result,status,_,_,_,_,_,_,existing=api.bridge(pc:GetAddress(),FName(row.code):GetComparisonIndex(),p.X,p.Y,p.Z,r.Yaw,r.Pitch,
  c and c.SocketIndex or -1,target.X,target.Y,target.Z,tr.Pitch,tr.Yaw,tr.Roll,c and c.CustomData or 0,c and c.Flags or 0)
 if result~=0 or existing~=0 or (status~=0 and status~=79) then return false,status end
 -- The standalone server check can succeed with EPlacementStatus::Unknown.
 -- Success alone does not establish that the ghost fits the world.
 return api.physics(pc,row)
end
return api
