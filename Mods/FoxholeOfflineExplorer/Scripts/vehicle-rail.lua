-- Native rail arc-length sampling, bogie traversal and standalone rail physics.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local api={}
local native=assert(package.loadlib(directory..'foxhole-vehicle-rail-v4-r4.dll','rail_preview'))
local restoreNative=assert(package.loadlib(directory..'foxhole-rail-state-v2-r4.dll','rail_restore_preview'))
local bind=assert(package.loadlib(directory..'foxhole-vehicle-rail-v4-r4.dll','rail_bind'))
local game=dofile(directory..'game-thread-context.lua')().call
local function valid(o)return o and o:IsValid()end
function api.context(world,row)
 local cls=game(LoadAsset,row.class);assert(valid(cls),'Rail vehicle class unavailable')
 local cdo=cls:GetCDO();assert(cdo:IsA('/Script/War.RailVehicle'),'Not a rail vehicle')
 local tracks={}
 for _,track in ipairs(FindAllOf('RailwayTrack')or{})do
  if valid(track)and track:HasAuthority()and track.TrackGauge==cdo.TrackGauge and not track.bIsDisabled then tracks[#tracks+1]=track end
 end
 return {world=world,cdo=cdo,tracks=tracks}
end
local function snapWith(sample,context,point,yaw)
 local best
 for _,track in ipairs(context.tracks)do if valid(track)then
  local ok,distance,front,rear,fa,ra,ff,rf,x,y,z,heading=sample(track:GetAddress(),context.cdo:GetAddress(),math.floor(point.X),math.floor(point.Y),math.floor(point.Z),math.floor(yaw*1000))
  assert(ok~=-1,'Rail snapping does not support this game build or vehicle layout')
  if ok==1 and(not best or distance<best.distance)then best={distance=distance,front=front,rear=rear,fa=fa,ra=ra,ff=ff,rf=rf,point={X=x,Y=y,Z=z},rotation={Pitch=0,Yaw=heading/1000,Roll=0}}end
 end end
 return best
end
function api.snap(context,point,yaw)return snapWith(native,context,point,yaw)end
-- Actor origins are not necessarily centered between their rail bogies. Restore
-- matches the native solved vehicle pose, including cars stopped at track ends.
function api.restoreSnap(context,point,yaw)return snapWith(restoreNative,context,point,yaw)end
function api.bind(world,pc,actor,snap)
 local status,x,y,z=bind(world:GetAddress(),pc:GetAddress(),actor:GetAddress(),snap.front,snap.rear,snap.fa,snap.ra,snap.ff,snap.rf,actor:IsA('/Script/War.RailVehicleCrane') and 0 or 1)
 assert(status==1,'Native rail binding failed: '..tostring(status))
 local movement=actor:GetMovementComponent()
 game(function()actor:K2_SetActorLocation({X=x,Y=y,Z=z},false,{},true)end)
 game(function()actor:K2_SetActorRotation(snap.rotation,true)end)
 game(function()movement:SetMovementMode(5,0)end)
 game(function()movement:SetComponentTickEnabled(true)end)
 game(function()movement:Activate(true)end)
 game(function()actor:SetActorTickEnabled(true)end)
end
return api
