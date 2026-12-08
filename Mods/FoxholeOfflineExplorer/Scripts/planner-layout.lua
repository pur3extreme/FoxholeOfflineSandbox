-- Data-only translation for Foxhole Planner's current 1.0.5 project schema.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
if _G.FoxholePlannerLayout and _G.FoxholePlannerLayout.revision==14 then return _G.FoxholePlannerLayout end
local json=dofile(directory..'save-json.lua')
local shapes=dofile(directory..'connector-shape.lua')
local pipePorts=dofile(directory..'planner-pipe-ports.lua')
local function read(name) local f=assert(io.open(directory..name,'rb'));local d=json.decode(f:read('*a'));f:close();return d end
local catalog=read('planner-catalog.json')
local vehicleCatalog=read('planner-vehicles.json')
catalog.vehicleEntries=vehicleCatalog.entries;catalog.vehicleReverse=vehicleCatalog.reverse
local definitions=read('upgrade-costs.json').slots
local api={catalog=catalog,revision=14}
local ppm=catalog.pixelsPerMeter
local function finite(n,limit) return type(n)=='number' and n==n and math.abs(n)<=(limit or 1e9) end
local function number(n,default,limit) if n==nil then return default end;assert(finite(n,limit),'Invalid Planner numeric value');return n end
local function valid(o) return o and o:IsValid() end
local function rotate(x,y,yaw) local a=math.rad(yaw);return x*math.cos(a)-y*math.sin(a),x*math.sin(a)+y*math.cos(a) end
api.rotate=rotate
-- Planner handles face into the curve. Older imported surface pipes with
-- synthetic socket 0 instead store the direction of travel in the JSON.
function api.connectorEndYawOffset(code,socketIndex)
 return code=='FacilityPipe' and not shapes.pipeUsesSocketFacing(code,socketIndex) and 180 or 0
end
function api.connectorEndHandleYaw(row)
 return row.connector.TargetRotation.Yaw-api.connectorEndYawOffset(row.code,row.connector.SocketIndex)
end
local function position(name)
 return name:lower():gsub('_gen_variable',''):gsub('infrastructure','infra'):gsub('defense',''):gsub('modslotcomponent',''):gsub('modslot',''):gsub('component',''):gsub('slot',''):gsub('[^%w]','')
end
local kinds={}
for _,definition in pairs(definitions) do for kind in pairs(definition) do kinds[kind:lower()]=kind end end
local enums,enumNames
local function initEnums()
 if enums then return end;enums={};enumNames={}
 StaticFindObject('/Script/War.EFortModificationType'):ForEachName(function(n,v) local name=n:ToString():match('::(.+)$');enums[name]=v;enumNames[v]=name end)
end
function api.captureMods(actor)
 local result={};local slots=actor.ModificationSlots
 if slots then for i=1,slots:GetArrayNum() do local slot=slots[i]
  if valid(slot) and type(slot.ActiveType)=='number' and slot.ActiveType~=0 then
   initEnums();local kind=enumNames[slot.ActiveType]
   if kind then result[#result+1]={slot=slot:GetFName():ToString(),kind=kind} end
  end
 end end
 return #result>0 and result or nil
end
function api.applyMods(actor,mods)
 if not mods or #mods==0 then return end
 initEnums();local slots=actor.ModificationSlots
 local apply=assert(package.loadlib(directory..'foxhole-world-v20-r3.dll','apply_modification'))
 for _,mod in ipairs(mods) do
  assert(enums[mod.kind] and enums[mod.kind]~=0,'Unknown layout modification: '..tostring(mod.kind))
  local chosen
  if slots then for i=1,slots:GetArrayNum() do local slot=slots[i]
   if valid(slot) and (not mod.slot or slot:GetFName():ToString()==mod.slot) and (not mod.position or position(slot:GetFName():ToString())==position(mod.position)) then
    local class=valid(slot.DataClass) and slot.DataClass:GetFullName():match('%.([^%.]+)$')
    if class and definitions[class] and definitions[class][mod.kind] then chosen=slot;break end
   end
  end end
  assert(chosen,'Layout modification slot unavailable: '..mod.kind)
  assert(apply(actor:GetAddress(),chosen:GetAddress(),enums[mod.kind])==1,'Applying layout modification failed: '..mod.kind)
 end
end
local function validateMods(mods)
 if mods==nil then return end
 assert(type(mods)=='table' and #mods<=128,'Invalid layout modifications')
 for _,m in ipairs(mods) do assert(type(m)=='table' and type(m.kind)=='string' and #m.kind<=128 and (m.slot==nil or type(m.slot)=='string' and #m.slot<=128),'Invalid layout modification') end
end
-- Flat native foundation decks sit 40 cm above their actor origin.
-- Apply this only to 2D Planner entities without an explicit saved height.
function api.elevate(rows)
 local decks={}
 for _,row in ipairs(rows) do local m=catalog.entries[row.plannerKey]
  if m and m.foundationSurface then
   local a=math.rad(row.rotation.Yaw)
   decks[#decks+1]={x=row.position.X,y=row.position.Y,z=row.position.Z+m.foundationSurface*row.scale.Z,
    hx=m.width*50*row.scale.X,hy=m.length*50*row.scale.Y,c=math.cos(a),s=math.sin(a)}
  end
 end
 local function surface(p)
  local z=0
  for _,d in ipairs(decks) do local x,y=p.X-d.x,p.Y-d.y
   if math.abs(x*d.c+y*d.s)<=d.hx+.1 and math.abs(-x*d.s+y*d.c)<=d.hy+.1 then z=math.max(z,d.z) end
  end
  return z
 end
 for _,row in ipairs(rows) do local m=catalog.entries[row.plannerKey]
  if row.autoElevation and not (m and m.isFoundation) then
   row.position.Z=surface(row.position)
   if row.connector then row.connector.TargetLocation.Z=surface(row.connector.TargetLocation) end
  end
 end
end
function api.decode(doc)
 assert(type(doc)=='table' and type(doc.entities)=='table' and doc.entities~=json.null,'Not a Foxhole Planner project')
 assert(type(doc.version)=='string' and doc.version:match('^1%.'),'Unsupported Planner project version')
 assert(#doc.entities<=10000,'Planner layout exceeds 10,000 entities')
 local rows,skipped,unsupported={},0,{}
 local entityRows,pipeConnections={},{}
 local annotations={text=true,label=true,rectangle=true,circle=true,line=true,stroke=true,polygon=true,image=true,icon=true}
 for _,entity in ipairs(doc.entities) do
  assert(type(entity)=='table','Invalid Planner entity')
  if entity.type and annotations[entity.type] and not (entity.foxholeExplorer and entity.foxholeExplorer.kind=='vehicle') then skipped=skipped+1
  else
   local metadata=entity.foxholeExplorer or {}
   local m=metadata.kind=='vehicle' and (catalog.vehicleEntries[entity.key] or catalog.vehicleEntries[catalog.vehicleReverse[metadata.code]]) or catalog.entries[entity.key] or catalog.vehicleEntries[entity.key]
   if not m or entity.type and entity.type~='building' and metadata.kind~='vehicle' then unsupported[#unsupported+1]=tostring(entity.key or entity.type)
   else
    local extra=entity.foxholeExplorer or {}
    assert(type(extra)=='table','Invalid explorer layout metadata')
    local code=m.code
    -- Only known equivalent legacy splines may override the current Planner code.
    if not m.vehicle and extra.code and catalog.reverse[extra.code]==entity.key then code=extra.code end
    local yaw=number(entity.rotation,0,1e6)
    local row={kind=m.vehicle and 'vehicle' or nil,order=extra.order or (#rows+1),code=code,class=m.vehicle and m.class or catalog.classes[code],blueprint=entity.blueprint==true,
      position={X=number(entity.x,0)/ppm*100,Y=number(entity.y,0)/ppm*100,Z=number(extra.height,0,1e6)},
      rotation={Pitch=number(extra.pitch,0,360),Yaw=yaw+(m.nativeYawOffset or 0),Roll=number(extra.roll,0,360)},scale={X=1,Y=1,Z=1},plannerKey=entity.key,autoElevation=extra.height==nil}
    if m.vehicle then row.groundOffset=extra.groundOffset;row.fuel=extra.fuel;row.rail=extra.rail==nil and m.rail or extra.rail;row.links=extra.links;row.team=extra.team;row.health=extra.health;row.blueprint=false;dofile(directory..'vehicle-saves.lua').validate(row) end
    if extra.scale then for _,k in ipairs({'X','Y','Z'}) do row.scale[k]=number(extra.scale[k],1,1e4);assert(row.scale[k]>0,'Invalid layout scale') end end
    dofile(directory..'building-inventory.lua').validate(extra.stockpile,json.null);row.stockpile=extra.stockpile
    validateMods(extra.modifications);row.modifications=extra.modifications
    if m.kind then row.modifications={{kind=m.kind}} end
    if entity.modslots and next(entity.modslots) and not row.modifications then
     row.modifications={}
     for slot,mod in pairs(entity.modslots) do
      assert(m.modslots and m.modslots[slot] and type(mod)=='string','Unknown Planner modification slot: '..tostring(slot))
      local allowed=false;for _,name in ipairs(m.modslots[slot]) do if name==mod then allowed=true end end
      assert(allowed and kinds[mod:lower()],'Unsupported Planner modification: '..mod)
      row.modifications[#row.modifications+1]={position=slot,kind=kinds[mod:lower()]}
     end
    end
    if m.connector then
     local points=entity.bezier;local endpoint
     if points then
      assert(type(points)=='table' and #points==2,'Planner connectors require exactly two endpoint handles')
      assert(number(points[1].x,0)==0 and number(points[1].y,0)==0 and (number(points[1].rotation,180)%180)==0,'Unsupported shifted connector start')
      endpoint=points[2]
     else endpoint={x=number(entity.width,m.defaultLength*ppm),y=0,rotation=180} end
     local ex,ey=number(endpoint.x,0)/ppm*100,number(endpoint.y,0)/ppm*100
     assert(ex*ex+ey*ey>=1 and ex*ex+ey*ey<=(m.maxLength*100+100)^2,'Planner connector length is outside native limits')
     ex,ey=rotate(ex,ey,yaw)
     local shape=extra.connector or {};assert(type(shape)=='table','Invalid connector metadata')
     local socketIndex=number(shape.SocketIndex,0,127)
     -- Native surface pipes use socket 1, so the two trim meshes attach
     -- to opposite ends. The handle angle below accounts for its facing.
     if row.code=='FacilityPipe' and socketIndex==0 then socketIndex=1 end
     row.connector={SocketIndex=socketIndex,CustomData=number(shape.CustomData,0,255),Flags=number(shape.Flags,0,255),
       TargetLocation={X=row.position.X+ex,Y=row.position.Y+ey,Z=row.position.Z+number(shape.height,0,1e6)},
       TargetRotation={Pitch=number(shape.pitch,0,360),Yaw=yaw+number(endpoint.rotation,180,1e6)+api.connectorEndYawOffset(row.code,socketIndex),Roll=number(shape.roll,0,360)}}
     for _,k in ipairs({'SocketIndex','CustomData','Flags'}) do assert(row.connector[k]>=0 and row.connector[k]%1==0,'Invalid connector byte') end
    end
    rows[#rows+1]=row
    if type(entity.id)=='number' or type(entity.id)=='string' then
     local id=tostring(entity.id)
     entityRows[id]=entityRows[id]==nil and #rows or false
    end
    if code:find('^FacilityPipe') and row.connector and not row.blueprint and type(entity.connections)=='table' then
     pipeConnections[#rows]=entity.connections
    end
   end
  end
 end
 assert(#unsupported==0,'Unsupported Planner structures: '..table.concat(unsupported,', ',1,math.min(8,#unsupported)))
 assert(#rows>0,'Planner layout has no supported buildings')
 assert(#rows<=1000,'Preview supports up to 1,000 buildings per layout')
 for index,connections in pairs(pipeConnections) do
  local links={}
  local endPort=rows[index].code=='FacilityPipe' and '3' or '1'
  for _,port in ipairs({'0',endPort}) do
   local connected=connections[port]
   if type(connected)=='table' then
    local id,slot=next(connected)
    local target=entityRows[id]
    if target and target~=index and next(connected,id)==nil and type(slot)=='number' and slot>=0 and slot%1==0 then
     links[port=='0' and 'start' or 'finish']={row=target,port=slot}
    end
   end
  end
  if next(links) then rows[index].pipeLinks=links end
 end
 api.elevate(rows)
 pipePorts.import(rows,api.connectorEndYawOffset)
 for _,row in ipairs(rows) do
  if row.connector then
   shapes.orientPlannerPipe(row.code,row.position,row.rotation,row.connector)
  end
 end
 -- Center the plan about the cursor, keeping internal placement order intact.
 local minx,miny,maxx,maxy=math.huge,math.huge,-math.huge,-math.huge
 for _,row in ipairs(rows) do local p=row.position;minx=math.min(minx,p.X);maxx=math.max(maxx,p.X);miny=math.min(miny,p.Y);maxy=math.max(maxy,p.Y) end
 local cx,cy=(minx+maxx)/2,(miny+maxy)/2
 for _,row in ipairs(rows) do row.position.X=row.position.X-cx;row.position.Y=row.position.Y-cy
  if row.connector then row.connector.TargetLocation.X=row.connector.TargetLocation.X-cx;row.connector.TargetLocation.Y=row.connector.TargetLocation.Y-cy end
 end
 return rows,skipped
end
-- Native sandbox saves can use the same movable group preview without
-- converting their geometry through Planner's more restrictive 2D schema.
function api.decodeNative(doc)
 assert(type(doc)=='table' and doc.format=='FoxholeOfflineExplorer.Buildings' and (doc.version==1 or doc.version==2) and type(doc.buildings)=='table','Not a native building save')
 assert(#doc.buildings>0 and #doc.buildings<=1000,'Preview requires 1 to 1,000 buildings')
 local rows=json.decode(json.encode(doc.buildings))
 local minx,miny,minz,maxx,maxy=math.huge,math.huge,math.huge,-math.huge,-math.huge
 for _,row in ipairs(rows) do local p=row.position
  minx=math.min(minx,p.X);maxx=math.max(maxx,p.X);miny=math.min(miny,p.Y);maxy=math.max(maxy,p.Y);minz=math.min(minz,p.Z-(row.kind=='vehicle'and(row.groundOffset or 200)or 0))
 end
 local cx,cy=(minx+maxx)/2,(miny+maxy)/2
 for _,row in ipairs(rows) do
  row.pipeLinks=nil
  row.plannerKey=row.kind=='vehicle' and catalog.vehicleReverse[row.code] or catalog.reverse[row.code]
  row.position.X=row.position.X-cx;row.position.Y=row.position.Y-cy;row.position.Z=row.position.Z-minz
  if row.connector then local p=row.connector.TargetLocation;p.X=p.X-cx;p.Y=p.Y-cy;p.Z=p.Z-minz end
 end
 return rows,0
end
function api.transform(rows,origin,yaw,nextOrder)
 local output,orders={},{}
 for i,row in ipairs(rows) do orders[row.order or i]=(nextOrder or 0)+i end
 for i,source in ipairs(rows) do
  local row=json.decode(json.encode(source));local p=row.position
  local x,y=rotate(p.X,p.Y,yaw);p.X,p.Y,p.Z=origin.X+x,origin.Y+y,origin.Z+p.Z
  row.rotation.Yaw=row.rotation.Yaw+yaw;row.order=(nextOrder or 0)+i
  if row.connector then local c=row.connector;local x,y=rotate(c.TargetLocation.X,c.TargetLocation.Y,yaw)
   c.TargetLocation={X=origin.X+x,Y=origin.Y+y,Z=origin.Z+c.TargetLocation.Z};c.TargetRotation.Yaw=c.TargetRotation.Yaw+yaw
  end
  if row.links then for n,order in ipairs(row.links) do row.links[n]=assert(orders[order],'Linked imported vehicle is missing') end end
  output[i]=row
 end
 return output
end
function api.encode(snapshot,actors)
 local entities={};local first=snapshot.buildings[1];local p=first and first.position or {X=0,Y=0,Z=0}
 local origin={X=p.X,Y=p.Y,Z=p.Z-(first and first.kind=='vehicle'and(first.groundOffset or 200)or 0)}
 local unsupported={}
 for i,row in ipairs(snapshot.buildings) do
  local key=row.kind=='vehicle' and catalog.vehicleReverse[row.code] or catalog.reverse[row.code]
  if not key then unsupported[#unsupported+1]=row.code
  else
   for k,m in pairs(catalog.entries) do if m.code==row.code and m.kind then
    for _,mod in ipairs(row.modifications or {}) do if mod.kind==m.kind then key=k end end
   end end
   local m=row.kind=='vehicle' and catalog.vehicleEntries[key] or catalog.entries[key];local extra={code=row.code,height=row.position.Z-origin.Z,pitch=row.rotation.Pitch,roll=row.rotation.Roll,scale=row.scale,modifications=row.modifications,stockpile=row.stockpile}
   if row.kind=='vehicle' then extra.kind='vehicle';extra.groundOffset=row.groundOffset;extra.class=row.class;extra.order=row.order;extra.fuel=row.fuel;extra.rail=row.rail;extra.links=row.links;extra.team=row.team;extra.health=row.health end
   local e={id=i,key=key,x=(row.position.X-origin.X)/100*ppm,y=(row.position.Y-origin.Y)/100*ppm,rotation=row.rotation.Yaw-(m.nativeYawOffset or 0),blueprint=row.blueprint or nil,foxholeExplorer=extra}
   if row.modifications and m.modslots then
    for _,mod in ipairs(row.modifications) do
     for slot,names in pairs(m.modslots) do
      if (mod.slot and position(mod.slot)==position(slot)) or mod.position==slot then
       for _,name in ipairs(names) do if kinds[name:lower()]==mod.kind then e.modslots=e.modslots or {};e.modslots[slot]=name end end
      end
     end
    end
   end
   if row.connector then
    local c=row.connector
    local dx,dy=c.TargetLocation.X-row.position.X,c.TargetLocation.Y-row.position.Y
    if row.code=='FacilityPipeOverhead' then e.rotation=math.deg(math.atan(dy,dx)) end
    local x,y=rotate(dx,dy,-e.rotation)
    local angle=api.connectorEndHandleYaw(row)-e.rotation
    if m.bezier then e.bezier={{x=0,y=0,rotation=180},{x=x/100*ppm,y=y/100*ppm,rotation=angle}}
    else
     assert(row.code=='FacilityPipeOverhead' or (math.abs(y)<2 and math.abs(((angle-180+180)%360)-180)<1),'Planner cannot represent this connector curve: '..row.code)
     e.width=x/100*ppm
    end
    extra.connector={SocketIndex=c.SocketIndex,CustomData=c.CustomData,Flags=c.Flags,height=c.TargetLocation.Z-row.position.Z,pitch=c.TargetRotation.Pitch,roll=c.TargetRotation.Roll}
   elseif m.connector then e.width=m.defaultLength*ppm end
   if row.kind=='vehicle' and not m.exportable then e.key=nil;e.type='text';e.label=m.name or row.code;e.text=e.label;e.fontSize=24;e.width=240;e.height=40 end
   entities[#entities+1]=e
  end
 end
 assert(#unsupported==0,'Planner has no matching structures for: '..table.concat(unsupported,', ',1,math.min(#unsupported,8)))
 pipePorts.export(entities,snapshot.buildings,actors,ppm)
 return {version='1.0.5',name='Offline Explorer Layout',entities=entities,foxholeExplorer={version=1,map=snapshot.map,origin=origin}}
end
_G.FoxholePlannerLayout=api
return api
