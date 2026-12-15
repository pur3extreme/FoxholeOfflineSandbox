-- Resolve navigable water from the map's physics-volume brushes.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local game=dofile(directory..'game-thread-context.lua')().call
local ground=assert(package.loadlib(directory..'foxhole-world-v20-r5.dll','ground_height'))
local api={}
local function valid(o) return o and o:IsValid() end
local function insideWater(volume,x,y)
 local p,e=volume.origin,volume.extent
 if math.abs(x-p.X)>e.X or math.abs(y-p.Y)>e.Y or not valid(volume.brush) then return false end
 return game(function()
  return volume.brush:K2_LineTraceComponent({X=x,Y=y,Z=volume.top+10},
   {X=x,Y=y,Z=p.Z-e.Z-10},false,false,false,{},{},{},{})
 end)
end
local categories
local function isBoat(code)
 if not categories then
  local file=assert(io.open(directory..'vehicle-browser-data.json','rb'))
  categories=dofile(directory..'save-json.lua').decode(file:read('*a'));file:close()
 end
 return categories[code] and categories[code].category=='Boats'
end
function api.context(world,row,knownBoat,clearance)
 local boat=knownBoat==true or (knownBoat==nil and isBoat(row.code))
 local offset=clearance
 if boat then
  local class=StaticFindObject(row.class)
  if not valid(class) then class=game(LoadAsset,row.class) end
  if not valid(class) then return end
  offset=class:GetCDO().DepthOffset or 0
 end
 local worldPath=world:GetFullName():match('^%S+ (.+)$')..':'
 local volumes={}
 for _,actor in ipairs(FindAllOf('PhysicsVolume') or {}) do
  if valid(actor) and actor.bWaterVolume and actor:GetFullName():find(worldPath,1,true)
   and not valid(actor:GetOwner()) and not valid(actor:GetAttachParentActor()) then
   local origin,extent={},{}
   game(function()actor:GetActorBounds(false,origin,extent)end)
   if extent.Z>0 and valid(actor.RootComponent) then
    volumes[#volumes+1]={brush=actor.RootComponent,origin=origin,extent=extent,top=origin.Z+extent.Z}
   end
  end
 end
 local system=StaticFindObject('/Script/Engine.Default__KismetSystemLibrary')
 return {volumes=volumes,offset=offset,world=world,system=system}
end
function api.cursor(context,x,y,z,dx,dy,dz,terrainDistance)
 if not context or dz>=-0.0001 then return end
 local best,surface,nearest=nil,nil,terrainDistance or 100000
 for _,volume in ipairs(context.volumes) do
  -- Native boat movement uses the brush top minus 140 cm as the waterline.
  local waterline=volume.top-140
  local t=(waterline-z)/dz
  if t>0 and t<nearest then
   local px,py=x+dx*t,y+dy*t
   if insideWater(volume,px,py) then
    local hit,height=ground(context.system:GetAddress(),context.world:GetAddress(),px,py)
    if hit~=1 or height<waterline then
     best={X=px,Y=py,Z=waterline+context.offset};surface=waterline;nearest=t
    end
   end
  end
 end
 return best,surface
end
return api
