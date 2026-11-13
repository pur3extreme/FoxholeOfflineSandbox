local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local json=dofile(directory..'save-json.lua')
local file=assert(io.open(directory..'planner-pipe-ports.json','rb'))
local ports=json.decode(file:read('*a'));file:close()
local api={}
local sidePorts={RightSocket='1',LeftSocket='2'}
-- The fixture's mid-pipe branch is 25 cm from the centerline in Planner;
-- the native attachment is 15 cm from it. The difference follows socket yaw.
local sidePlannerOffset=10
local function valid(object) return object and object:IsValid() end
local function rotate(x,y,yaw)
 local a=math.rad(yaw)
 return x*math.cos(a)-y*math.sin(a),x*math.sin(a)+y*math.cos(a)
end
local function distance(a,b) return (a.X-b.X)^2+(a.Y-b.Y)^2 end

function api.sockets(actor)
 local class=StaticFindObject('/Script/War.BuildSocketComponent')
 local sockets={}
 for _,ref in ipairs(actor:K2_GetComponentsByClass(class)) do
  local socket=ref:get()
  if valid(socket) and not socket.bDisabled then
   sockets[#sockets+1]={position=socket:K2_GetComponentLocation(),rotation=socket:K2_GetComponentRotation(),name=socket:GetFName():ToString(),pipe=socket.PipeInfo.Type~=0}
  end
 end
 return sockets
end

function api.measure(actor,key,yaw,pixelsPerMeter)
 local definition=ports[key]
 if not definition or not valid(actor) then return end
 local origin=actor:K2_GetActorLocation()
 local rotation=actor:K2_GetActorRotation()
 local sockets=api.sockets(actor)
 local matches={}
 for port,data in pairs(definition) do
  local dx,dy=rotate(data.x/pixelsPerMeter*100,data.y/pixelsPerMeter*100,yaw)
  local point={X=origin.X+dx,Y=origin.Y+dy,Z=origin.Z}
  local expected=point
  local offset=data.nativeOffset
  local limit=150^2
  if offset then
   local x,y=rotate(offset[1],offset[2],rotation.Yaw)
   expected={X=origin.X+x,Y=origin.Y+y}
   limit=12^2
  end
  local best
  for _,socket in ipairs(sockets) do
   if socket.name==data.nativeSocket then best=socket;break end
   local gap=distance(socket.position,expected)
   if socket.pipe and gap<limit then best,limit=socket,gap end
  end
  if best then matches[port]={position=best.position,rotation=best.rotation,planner=point,yaw=yaw+data.yaw} end
 end
 return matches
end

-- Apply calibrated actor-local socket transforms before preview or spawning.
function api.import(rows,endYawOffset)
 for _,row in ipairs(rows) do
  local links=row.pipeLinks
  if links then
   local function location(link)
    if not link then return end
    local target=rows[link.row]
    local definition=ports[target.plannerKey]
    local data=definition and definition[tostring(link.port)]
    local offset=data and data.nativeOffset
    if not offset then return end
    local p,r,scale=target.position,target.rotation,target.scale
    local x,y=rotate(offset[1]*scale.X,offset[2]*scale.Y,r.Yaw)
    return {X=p.X+x,Y=p.Y+y,Z=p.Z+offset[3]*scale.Z},r.Yaw+offset[4]
   end
   local start,yaw=location(links.start)
   local finish,endYaw=location(links.finish)
   local connector=row.connector
   local target=connector.TargetLocation
   local function move(point,from,to,delta)
    local x,y=rotate(point.X-from.X,point.Y-from.Y,delta)
    return {X=to.X+x,Y=to.Y+y,Z=to.Z+point.Z-from.Z}
   end
   if start and not links.finish then
    local delta=yaw-row.rotation.Yaw
    connector.TargetLocation=move(target,row.position,start,delta)
    connector.TargetRotation.Yaw=connector.TargetRotation.Yaw+delta
   elseif finish and not links.start then
    local delta=endYaw+endYawOffset(row.code,connector.SocketIndex)-connector.TargetRotation.Yaw
    row.position=move(row.position,target,finish,delta)
    row.rotation.Yaw=row.rotation.Yaw+delta
   end
   if start then row.position=start;row.rotation.Yaw=yaw end
   if finish then
    connector.TargetLocation=finish
    connector.TargetRotation.Yaw=endYaw+endYawOffset(row.code,connector.SocketIndex)
   end
  end
 end
end

-- Convert a native endpoint that coincides with a measured socket back to
-- the corresponding Planner port, retaining the connection in the project.
function api.export(entities,rows,actors,pixelsPerMeter)
 if not actors then return end
 local targets={}
 local function add(entity,port,position,planner,yaw)
  targets[#targets+1]={entity=entity,port=port,socket={position=position,planner=planner,yaw=yaw}}
 end
 for i,e in ipairs(entities) do
  if not e.blueprint then
   local row=rows[i]
   local actor=actors[row.order]
   for port,socket in pairs(api.measure(actor,e.key,e.rotation,pixelsPerMeter) or {}) do
    add(e,port,socket.position,socket.planner,socket.yaw)
   end
   if row.connector and row.code:find('^FacilityPipe') then
    local finish=row.code=='FacilityPipe' and '3' or '1'
    add(e,'0',row.position,row.position,nil)
    add(e,finish,row.connector.TargetLocation,row.connector.TargetLocation,nil)
    if row.code=='FacilityPipe' and valid(actor) then
     for _,socket in ipairs(api.sockets(actor)) do
      local port=sidePorts[socket.name]
      if port then
       local p,yaw=socket.position,socket.rotation.Yaw
       local dx,dy=rotate(sidePlannerOffset,0,yaw)
       add(e,port,p,{X=p.X+dx,Y=p.Y+dy,Z=p.Z},yaw)
      end
     end
    end
   end
  end
 end
 local function connect(entity,port,point)
  if entity.connections and entity.connections[port] then return end
  local best,limit=nil,12^2
  for _,target in ipairs(targets) do
   local socket=target.socket
   local gap=distance(socket.position,point)
   if target.entity~=entity and gap<limit and math.abs(socket.position.Z-point.Z)<40 then
    best,limit=target,gap
   end
  end
  if not best then return end
  local other=best.entity
  entity.connections=entity.connections or {}
  entity.connections[port]={[tostring(other.id)]=tonumber(best.port)}
  other.connections=other.connections or {}
  other.connections[best.port]=other.connections[best.port] or {}
  other.connections[best.port][tostring(entity.id)]=tonumber(port)
  local socket=best.socket
  return (socket.planner.X-point.X)*pixelsPerMeter/100,(socket.planner.Y-point.Y)*pixelsPerMeter/100,socket.yaw
 end
 for i,e in ipairs(entities) do
  local row=rows[i]
  if row.connector and row.code:find('^FacilityPipe') and not row.blueprint then
   local endPort=row.code=='FacilityPipe' and '3' or '1'
   local sx,sy,syaw=connect(e,'0',row.position)
   local ex,ey,eyaw=connect(e,endPort,row.connector.TargetLocation)
   if sx or ex then
    local endX,endY=rotate(e.bezier and e.bezier[2].x or e.width,e.bezier and e.bezier[2].y or 0,e.rotation)
    local endYaw=e.rotation+(e.bezier and e.bezier[2].rotation or 180)
    if syaw and not ex then
     local delta=syaw-e.rotation
     endX,endY=rotate(endX,endY,delta)
     endYaw=endYaw+delta
    elseif eyaw and not sx then
     local delta=eyaw-endYaw
     local x,y=rotate(endX,endY,delta)
     sx,sy=endX+ex-x,endY+ey-y
     syaw=e.rotation+delta
     endX,endY=x,y
    else
     endX,endY=endX+(ex or 0)-(sx or 0),endY+(ey or 0)-(sy or 0)
    end
    e.x,e.y=e.x+(sx or 0),e.y+(sy or 0)
    if e.bezier then
     e.rotation=syaw or e.rotation
     local x,y=rotate(endX,endY,-e.rotation)
     e.bezier[2]={x=x,y=y,rotation=(eyaw or endYaw)-e.rotation}
    else
     e.rotation=math.deg(math.atan(endY,endX))
     e.width=math.sqrt(endX^2+endY^2)
    end
   end
  end
 end

end
return api
