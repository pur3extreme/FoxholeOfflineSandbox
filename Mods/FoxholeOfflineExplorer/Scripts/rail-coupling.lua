-- One-shot native rail linking/unlinking, using the couplers nearest the cursor.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local hotkeys=dofile(directory..'hotkeys.lua')
local api=_G.FoxholeRailCoupling or {};_G.FoxholeRailCoupling=api
local native=assert(package.loadlib(directory..'foxhole-rail-coupling-v2-r4.dll','rail_couple'))
local controls=dofile(directory..'native-controls.lua')()
local game=dofile(directory..'game-thread-context.lua')().call
local ray=assert(package.loadlib(directory..'foxhole-placement-v10-r4.dll','cursor_ray'))
local function valid(o)return o and o:IsValid()end
local function distance(a,b)return(a.X-b.X)^2+(a.Y-b.Y)^2+(a.Z-b.Z)^2 end
local function ends(a)return{a.FrontCoupler,a.RearCoupler}end
function api.toggle()
 if (_G.FoxholeVehiclePreview or {}).active or (_G.FoxholePlannerPreview or {}).active then return end
 local world,pc=_G.FoxholeVehiclePlacement.context()
 local actor=controls.actor(pc,true,true,function(a)return a:IsA('/Script/War.RailVehicle')end)
 if not valid(actor)or not actor:IsA('/Script/War.RailVehicle')then
  local current=(_G.FoxholeVehicleEntry or {}).vehicle
  if valid(current)and current:IsA('/Script/War.RailVehicle')then actor=current else error('Point at a train car to couple or decouple it')end
 end
 local location=game(function()return actor:K2_GetActorLocation()end)
 local ok,x,y,z,dx,dy,dz=ray(pc:GetAddress())
 local point=location
 if ok==1 and math.abs(dz)>.00001 then local t=(location.Z-z)/dz;if t>0 then point={X=x+dx*t,Y=y+dy*t,Z=location.Z}end end
 local best
 for _,other in ipairs(FindAllOf('RailVehicle')or{})do
  if valid(other)and other:GetAddress()~=actor:GetAddress()and other:HasAuthority()and other.TrackGauge==actor.TrackGauge then
   local linked=(valid(actor.TrainInfo.Front)and actor.TrainInfo.Front:GetAddress()==other:GetAddress())or(valid(actor.TrainInfo.Back)and actor.TrainInfo.Back:GetAddress()==other:GetAddress())
   for _,a in ipairs(ends(actor))do for _,b in ipairs(ends(other))do if valid(a)and valid(b)then
    local ap=game(function()return a:K2_GetComponentLocation()end);local bp=game(function()return b:K2_GetComponentLocation()end)
    local separation=distance(ap,bp)
    if separation<=500^2 then
     local score=distance(ap,point)+distance(bp,point)+separation
     if not best or score<best.score then best={actor=other,unlink=linked,score=score}end
    end
   end end end
  end
 end
 assert(best,'No adjacent train coupler found; move the cars closer together')
 local result=native(world:GetAddress(),actor:GetAddress(),best.actor:GetAddress(),best.unlink and 1 or 0)
 assert(result==0,'Native train '..(best.unlink and 'decoupling' or 'coupling')..' rejected: '..tostring(result)..'; stop the cars and check track alignment')
 api.log(best.unlink and 'Train cars decoupled' or 'Train cars coupled')
end
function api.install(log)
 api.log=log;if api.installed then return end
 hotkeys.bind('TrainCoupling',0x59,function()ExecuteInGameThread(function()local ok,err=pcall(api.toggle);if not ok then log('Train coupling: '..tostring(err))end end)end)
 api.installed=true;log('Y toggles native coupling for adjacent train cars under the cursor')
end
return api
