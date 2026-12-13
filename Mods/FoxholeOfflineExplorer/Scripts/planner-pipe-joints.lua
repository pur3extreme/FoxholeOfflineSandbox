-- Resolve Planner pipe ends against the native sockets of their linked actors.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local shapes=dofile(directory..'connector-shape.lua')
local layout=dofile(directory..'planner-layout.lua')
local ports=dofile(directory..'planner-pipe-ports.lua')
local api={}
local sides={[1]='RightSocket',[2]='LeftSocket',[3]='BackSocket'}
local maxGapSquared=150^2
local function rebuild(world,actor,code)
 if not shapes.usesPipeEndMeshes(code) then return shapes.restoreSpline(world,actor,code) end
 local class=StaticFindObject('/Script/War.SplineConnectorComponent')
 local components=actor:K2_GetComponentsByClass(class)
 if #components==0 then return end
 assert(#components==1,'Ambiguous pipe spline')
 local native=assert(package.loadlib(directory..'foxhole-world-v20-r4.dll','rebuild_connector'))
 local rebuilt=native(actor:GetAddress(),components[1]:get():GetAddress())
 assert(rebuilt==1 or code=='FacilityPipeUnderground','Could not rebuild the overhead pipe end meshes')
end
local function valid(object) return object and object:IsValid() end
local function distance(a,b) return (a.X-b.X)^2+(a.Y-b.Y)^2+(a.Z-b.Z)^2 end

local function socket(actor,row,port,point,class)
 if row.code=='FacilityPipe' and port==0 then
  return actor:K2_GetActorLocation(),actor:K2_GetActorRotation()
 end
 local best,rotation,limit=nil,nil,maxGapSquared
 for _,ref in ipairs(actor:K2_GetComponentsByClass(class)) do
  local component=ref:get()
  if valid(component) and not component.bDisabled then
   local matches
   if row.code=='FacilityPipe' then matches=component:GetFName():ToString()==sides[port]
   else matches=component.PipeInfo.Type~=0 end
   if matches then
    local p=component:K2_GetComponentLocation()
    local gap=distance(point,p)
    if gap<limit then best,rotation,limit=p,component:K2_GetComponentRotation(),gap end
   end
  end
 end
 return best,rotation
end

function api.align(world,rows,actors,log)
 local state={}
 local class
 local aligned=0
 local function alignPipe(index)
  if state[index] then return state[index]=='done' end
  local row,actor=rows[index],actors[index]
  local links=row.pipeLinks or (row.code=='FacilityPipeUnderground' and row.connector and {})
  if not links or not valid(actor) then return true end
  state[index]='visiting'
  class=class or StaticFindObject('/Script/War.BuildSocketComponent')
  local underground=row.code=='FacilityPipeUnderground'
  local original=underground and row.connector or shapes.capture(actor.ConnectorConfiguration)
  local start,rotation=actor:K2_GetActorLocation(),actor:K2_GetActorRotation()
  local function endpoint(link,point)
   if not link then return end
   local other,target=rows[link.row],actors[link.row]
   if not other or not valid(target) or other.blueprint or other.kind=='vehicle' then return end
   if other.connector and other.code:find('^FacilityPipe') then
    -- A side port moves with its parent curve. For end-to-end links let
    -- the first pipe anchor the joint, so reciprocal links cannot drift.
    if other.code~='FacilityPipe' or link.port==0 or link.port==3 then
     if link.row>index then return end
    end
    if not alignPipe(link.row) then return end
   end
   if other.connector and other.code:find('^FacilityPipe') then
    if link.port==0 then return target:K2_GetActorLocation(),target:K2_GetActorRotation() end
    local finish=other.code=='FacilityPipe' and 3 or 1
    if link.port==finish then
     local config=shapes.capture(target.ConnectorConfiguration)
     local r=config.TargetRotation
     return config.TargetLocation,{Pitch=r.Pitch,Yaw=r.Yaw-layout.connectorEndYawOffset(other.code,config.SocketIndex),Roll=r.Roll}
    end
   end
   local key=other.plannerKey
   local entry=layout.catalog.entries[key]
   local matches=ports.measure(target,key,other.rotation.Yaw-(entry and entry.nativeYawOffset or 0),layout.catalog.pixelsPerMeter)
   local measured=matches and matches[tostring(link.port)]
   if measured then return measured.position,measured.rotation end
   local p,r=socket(target,other,link.port,point,class)
   if p and distance(p,point)<=maxGapSquared then return p,r end
  end
  local p,pr=endpoint(links.start,start)
  local q,qr=endpoint(links.finish,original.TargetLocation)
  if p or q or underground then
   local function move(location,angles)
    local root=actor.RootComponent
    local mobility=root.Mobility
    if mobility~=2 then root:SetMobility(2) end
    local ok,err=pcall(function()
     actor:K2_SetActorLocation(location,false,{},true)
     actor:K2_SetActorRotation(angles,true)
    end)
    if mobility~=2 then root:SetMobility(mobility) end
    assert(ok,err)
    assert(distance(actor:K2_GetActorLocation(),location)<1,'Could not move the pipe root to its socket')
   end
   local angles=original.TargetRotation
   local adjusted={SocketIndex=original.SocketIndex,TargetLocation=q or original.TargetLocation,
    TargetRotation={Pitch=angles.Pitch,Yaw=qr and (qr.Yaw+layout.connectorEndYawOffset(row.code,original.SocketIndex)) or angles.Yaw,Roll=angles.Roll},
    CustomData=original.CustomData,Flags=original.Flags}
   local facing={Pitch=rotation.Pitch,Yaw=pr and pr.Yaw or rotation.Yaw,Roll=rotation.Roll}
   shapes.orientPlannerPipe(row.code,p or start,facing,adjusted)
   if row.code=='FacilityPipeUnderground' then
    -- Snap the positions while retaining each cap's authored heading.
    facing.Yaw=rotation.Yaw
    adjusted.TargetRotation.Yaw=angles.Yaw
   end
   local moved=p or (shapes.usesPipeEndMeshes(row.code) and facing.Yaw~=rotation.Yaw)
   local ok,err=pcall(function()
    if moved then move(p or start,facing) end
    shapes.apply(actor,adjusted)
    rebuild(world,actor,row.code)
    if underground then
     shapes.apply(actor,adjusted)
     shapes.restoreUndergroundCap(actor,adjusted)
    end
   end)
   if ok then
    aligned=aligned+(p and 1 or 0)+(q and 1 or 0)
   else
    if moved then move(start,rotation) end
    shapes.apply(actor,original)
    rebuild(world,actor,row.code)
    log('Kept the original Planner pipe at row '..index..' after a socket adjustment failed: '..tostring(err))
   end
  end
  state[index]='done'
  return true
 end
 for index,row in ipairs(rows) do if row.pipeLinks or row.code=='FacilityPipeUnderground' and row.connector then alignPipe(index) end end
 if aligned>0 then log('Aligned '..aligned..' Planner pipe ends to native sockets') end
 return aligned
end
return api
