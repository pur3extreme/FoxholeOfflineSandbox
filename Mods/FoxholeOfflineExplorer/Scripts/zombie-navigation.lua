local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local planner=dofile(directory..'zombie-path.lua')
local groundNative=assert(package.loadlib(directory..'foxhole-world-v20-r3.dll','ground_height'))
local segment=assert(package.loadlib(directory..'foxhole-vehicle-v43-r3.dll','zombie_segment'))
local dry=assert(package.loadlib(directory..'foxhole-vehicle-v47-r3.dll','zombie_dry_ground'))
local api={}
function api.new(world,clock)
 local system=StaticFindObject('/Script/Engine.Default__KismetSystemLibrary')
 local cache={};local expires=0
 local game=dofile(directory..'game-thread-context.lua')().call
 local waterLevel
 -- Current regions use a water mesh plane rather than SimWaterVolume actors.
 for _,water in ipairs(FindAllOf('WaterMeshActor') or {}) do
  if water:IsValid() then
   local p=game(function() return water:K2_GetActorLocation() end)
   waterLevel=math.max(waterLevel or -math.huge,p.Z)
  end
 end
 local nav={}
 function nav.ground(x,y)
  if clock()>expires then cache={};expires=clock()+5 end
  local id=x..':'..y;local old=cache[id]
  if old~=nil then return old~=false and old or nil end
  local found,z=groundNative(system:GetAddress(),world:GetAddress(),x,y)
  cache[id]=found==1 and z or false
  return found==1 and z or nil
 end
 function nav.dry(x,y,z)
  if waterLevel and z<=waterLevel+10 then return false end
  local water=StaticFindObject('/Script/War.SimWaterVolume')
  return water:IsValid() and dry(world:GetAddress(),system:GetAddress(),water:GetAddress(),x,y,z+40)==1
 end
 function nav.clear(actor,target,a,b)
  return segment(world:GetAddress(),actor:GetAddress(),target:GetAddress(),system:GetAddress(),
   a.X,a.Y,a.Z+95,b.X,b.Y,b.Z+95)==1
 end
 function nav.path(actor,target,start,goal)
  local dx,dy=goal.X-start.X,goal.Y-start.Y;local distance=math.sqrt(dx*dx+dy*dy)
  if distance>3500 then
   local x,y=start.X+dx*2500/distance,start.Y+dy*2500/distance
   local z=nav.ground(x,y)
   if z and math.abs(z-start.Z)<500 then goal={X=x,Y=y,Z=z} end
  end
  local function terrain(a,b)
   local dx,dy=b.X-a.X,b.Y-a.Y;local steps=math.max(1,math.ceil(math.sqrt(dx*dx+dy*dy)/500))
   local previous=a.Z
   for i=1,steps do
    local fraction=i/steps;local z=nav.ground(a.X+dx*fraction,a.Y+dy*fraction)
    if not z or math.abs(z-previous)>350 or math.abs(z-(a.Z+(b.Z-a.Z)*fraction))>200 then return false end
    previous=z
   end
   return true
  end
  local clear=function(a,b) return nav.clear(actor,target,a,b) end
  if clear(start,goal) and terrain(start,goal) then return nil,{{X=goal.X,Y=goal.Y,Z=goal.Z}} end
  return planner.new(start,goal,nav.ground,clear,500,128)
 end
 return nav
end
return api
