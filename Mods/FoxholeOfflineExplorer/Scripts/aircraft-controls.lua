-- Register the occupied offline aircraft with the native wheel throttle adapter.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local api={}
local function valid(object)
 return object and object:IsValid()
end

local function engineAudio(world,pc,actor,log)
 local update=package.loadlib(directory..'foxhole-aircraft-engine-audio-v3-r3.dll','aircraft_engine_audio')
 local worldAddress,pcAddress,aircraftAddress=world:GetAddress(),pc:GetAddress(),actor:GetAddress()
 if not update or update(worldAddress,pcAddress,aircraftAddress,1)~=1 then
  if log then log('Aircraft native engine audio unavailable') end
  return
 end
 local tickets=_G.FoxholeAircraftEngineAudio or {}
 _G.FoxholeAircraftEngineAudio=tickets
 local ticket={}
 tickets[aircraftAddress]=ticket
 local mesh=actor.Mesh
 if valid(mesh) then
  mesh.VisibilityBasedAnimTickOption=0 -- AlwaysTickPoseAndRefreshBones, including modular meshes.
  mesh:SetComponentTickEnabled(true)
  actor.PartSlotComponents:ForEach(function(_,entry)
   local slot=entry:get()
   if not valid(slot) or slot.LinkedEngineIndex<0 then return end
   local engineMesh=slot.SkeletalMeshComponent
   if valid(engineMesh) and not valid(engineMesh.MasterPoseComponent:Get()) then
    engineMesh:SetMasterPoseComponent(mesh,true)
   end
  end)
 end
 LoopAsync(100,function()
  if tickets[aircraftAddress]~=ticket then return true end
  if valid(world) and valid(pc) and valid(actor) and valid(pc.Pawn)
   and pc.Pawn:GetAddress()==aircraftAddress and update(worldAddress,pcAddress,aircraftAddress,0)==1 then
   if valid(mesh) and not mesh:IsComponentTickEnabled() then mesh:SetComponentTickEnabled(true) end
   return false
  end
  if valid(actor) then
   -- The AirVehicle owns the one EngineLoop. Reading a missing one must not abort cleanup.
   local function fade(owner)
    local ok,loop=pcall(function()return owner.EngineLoop end)
    if ok and (type(loop)=='userdata' or type(loop)=='table') and valid(loop) then
     loop:FadeOut(0.25,0,0)
     pcall(function()owner.EngineLoop=nil end)
    end
   end
   fade(actor)
  end
  tickets[aircraftAddress]=nil
  return true
 end)
end
function api.prepare(world,pc,actor,log)
 if not actor:IsA('/Script/War.AirVehicle') then return end
 local pilotPawn=pc.Pawn
 if not valid(pilotPawn) or pilotPawn:GetAddress()~=actor:GetAddress() then return end
 local fn=assert(package.loadlib(directory..'foxhole-aircraft-control-v10-r3.dll','aircraft_throttle'))
 local status=fn(world:GetAddress(),pc:GetAddress(),actor:GetAddress(),0)
 assert(status==1,'Aircraft throttle initialization rejected: '..tostring(status))
 local mouse=assert(package.loadlib(directory..'foxhole-aircraft-mouse-v1-r3.dll','aircraft_mouse_prepare'))
 assert(mouse(world:GetAddress(),pc:GetAddress(),actor:GetAddress())==1,'Aircraft native mouse steering initialization rejected')
 local cameraInput=assert(package.loadlib(directory..'foxhole-aircraft-camera-input-v2-r3.dll','aircraft_camera_input_prepare'))
 assert(cameraInput(world:GetAddress(),pc:GetAddress(),actor:GetAddress())==1,'Aircraft native camera input initialization rejected')
 if actor.bHasRetractableLandingGear then
  actor.bCruiseMode=actor.LandingGearState==0
 end
 -- Native ClientSetAssistMode stores the persistent assist bit in AirInputs.
 -- The standalone flight adapter already passes that input to the native solver.
 dofile(directory..'game-thread-context.lua')().call(function()actor:ClientSetAssistMode(1)end)
 engineAudio(world,pc,actor,log)
 if log then log('Aircraft native flight assist enabled; plain wheel adjusts throttle') end
end
return api



