-- Native local seat commit; no startup callbacks or Lua vehicle polling.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local hotkeys=dofile(directory..'hotkeys.lua')
local cabin=dofile(directory..'aircraft-cabin.lua')
local api=_G.FoxholeVehicleEntry or {}
_G.FoxholeVehicleEntry=api
local function valid(o) return o and o:IsValid() end
local function same(a,b) return valid(a) and valid(b) and a:GetAddress()==b:GetAddress() end
local thornfall='/Game/Blueprints/Vehicles/MediumTank/BPMediumTank2IndirectW.BPMediumTank2IndirectW_C'
local function thornfallSeat()
 local v,p=api.vehicle,api.character
 if not valid(api.world) or valid(api.world.NetDriver) or not valid(v) or not v:IsA(thornfall)
  or not valid(p) or not same(p.CurrentVehicle,v) then return end
 local index=v.CommanderIndex
 if type(index)~='number' or index<0 or index>=v.SeatComponents:GetArrayNum() then return end
 local seat=v.SeatComponents[index+1]
 if valid(seat) and seat.MountCodeName:ToString()=='MediumTank2IndirectWRackGunner' and same(seat.Character,p) then return v,p end
end
local function restoreThornfallRider(state)
 for _,mesh in ipairs(state.hiddenMeshes or {}) do
  if valid(mesh) then mesh:SetHiddenInGame(false,false) end
 end
 state.hiddenMeshes=nil
end
local function setThornfallHatch(state,open)
 local vehicle,pawn=state.vehicle,state.pawn
 vehicle.bIsCommanderHatchOpen=open
 vehicle:OnRep_IsCommanderHatchOpen()
 -- The aim mesh belongs to the pawn too. Hide the rider's meshes individually
 -- so the engine can still show its aim indicator with the hatch closed.
 if open then restoreThornfallRider(state)
 elseif not state.hiddenMeshes then
  state.hiddenMeshes={}
  local meshClass=StaticFindObject('/Script/Engine.MeshComponent')
  for _,ref in ipairs(pawn:K2_GetComponentsByClass(meshClass)) do
   local mesh=ref:get()
   if valid(mesh) and not same(mesh,state.aimMesh) and not mesh.bHiddenInGame then
    state.hiddenMeshes[#state.hiddenMeshes+1]=mesh
    mesh:SetHiddenInGame(true,false)
   end
  end
 end
 if valid(state.aimMesh) then state.aimMesh:SetHiddenInGame(open or state.aimWasHidden,false) end
 if state.showAim~=nil and valid(state.mount) then state.mount.bShowAimMesh=not open and state.showAim end
end
function api.syncThornfallHatch()
 local vehicle,pawn=thornfallSeat()
 local last=api.thornfallHatch
 if last and same(last.vehicle,vehicle) and same(last.pawn,pawn) then return end
 if last then
  api.thornfallHatch=nil
  restoreThornfallRider(last)
  if valid(last.aimMesh) then last.aimMesh:SetHiddenInGame(last.aimWasHidden,false) end
  if last.showAim~=nil and valid(last.mount) then last.mount.bShowAimMesh=last.showAim end
  if valid(last.vehicle) and last.vehicle.bIsCommanderHatchOpen then
   last.vehicle.bIsCommanderHatchOpen=false
   last.vehicle:OnRep_IsCommanderHatchOpen()
  end
 end
 if vehicle then
  local aim,mount=pawn.GrenadeAimMesh,pawn.MountComponent
  local state={vehicle=vehicle,pawn=pawn,aimMesh=aim,aimWasHidden=valid(aim) and aim.bHiddenInGame or false,mount=mount}
  if valid(mount) and mount:IsA('/Script/War.ProjectileGunnerMountComponent') then state.showAim=mount.bShowAimMesh end
  api.thornfallHatch=state
  setThornfallHatch(state,false)
 end
end
function api.toggleThornfallHatch()
 local vehicle=thornfallSeat()
 if not vehicle then return end
 local map=_G.FoxholeMapTeleport
 if map and map.isOpen and map.isOpen(api.pc) then return end
 api.syncThornfallHatch()
 setThornfallHatch(api.thornfallHatch,not vehicle.bIsCommanderHatchOpen)
end
local reasons={[-10]='unsupported vehicle native signatures',[-11]='standalone controller/character mismatch',[-12]='seat unavailable',[-13]='character already in a vehicle',[-14]='seat occupied',[-15]='native seat validation rejected entry',[-16]='character is not in this vehicle',[-18]='native character attachment was not established',[-19]='native exit validation rejected this position',[-20]='seat transition is currently unavailable'}
local function context(world,pc,vehicle,mode)
 assert(valid(world) and not valid(world.NetDriver) and valid(world.AuthorityGameMode)
  and world.AuthorityGameMode:IsA('/Script/War.SimGameMode') and valid(pc) and pc:IsLocalController()
  and pc:HasAuthority() and pc.Role==3,'Vehicle entry requires standalone authority')
 local entry=((_G.FoxholeVehiclePlacement or {}).spawned or {})[vehicle:GetAddress()]
 assert(entry and valid(entry.actor) and valid(entry.world) and entry.world:GetAddress()==world:GetAddress(),'Vehicle was not spawned in this explorer world')
 local pawn=(mode==0 or mode==3) and pc.Pawn or api.character
 assert(valid(pawn) and pawn:IsA('/Script/War.SimCharacter'),'Local character unavailable')
 assert(vehicle:IsA('/Script/War.SimVehicle') and vehicle:HasAuthority(),'Vehicle authority unavailable')
 return pawn
end
local function request(world,pc,vehicle,seat,mode)
 local pawn=context(world,pc,vehicle,mode)
 if api.nativeRevision~=63 then api.native=assert(package.loadlib(directory..'foxhole-vehicle-v63-r5.dll','vehicle_seat'));api.nativeRevision=63 end
 local result=api.native(world:GetAddress(),pc:GetAddress(),vehicle:GetAddress(),pawn:GetAddress(),seat,mode)
 assert(type(result)=='number' and result>=0,reasons[result] or ('Native seat operation rejected: '..tostring(result)))
 if mode==1 or mode==2 then api.syncThornfallHatch() end
 return result,pawn
end
-- A seat can leave the character's server aim latched after possession returns.
-- Run once immediately and again after seat callbacks; never alter occupied-seat aim.
function api.releaseExitAim(world,pc,pawn)
 local release=assert(package.loadlib(directory..'foxhole-vehicle-v46-r5.dll','explorer_release_aim'))
 local down=assert(package.loadlib(directory..'foxhole-vehicle-v19-r5.dll','explorer_key_down'))
 local token={};api.exitAimRequest=token
 local function reconcile()
  if api.exitAimRequest~=token or not valid(world) or valid(world.NetDriver)
   or not valid(pc) or not valid(pawn) or valid(pawn.CurrentVehicle)
   or not valid(pc.Pawn) or pc.Pawn:GetAddress()~=pawn:GetAddress() then return true end
  if hotkeys.down('CameraLook') then return false end
  release(world:GetAddress(),pc:GetAddress())
  return true
 end
 reconcile()
 local attempts=0
 LoopAsync(150,function()
  attempts=attempts+1
  return reconcile() or attempts>=20
 end)
end
local function materialOpacity(material,materialClass)
 if not valid(material) or not material:IsA(materialClass) then return end
 local opacity
 material.ScalarParameterValues:ForEach(function(_,ref)
  local parameter=ref:get()
  if parameter.ParameterInfo.Name:ToString()=='Opacity' then opacity=parameter.ParameterValue end
 end)
 return opacity
end
local function captureMeshVisibility(pawn)
 local snapshot={pawn=pawn:GetAddress(),meshes={}}
 local materialClass=StaticFindObject('/Script/Engine.MaterialInstanceDynamic')
 local meshClass=StaticFindObject('/Script/Engine.MeshComponent')
 for _,ref in ipairs(pawn:K2_GetComponentsByClass(meshClass)) do
  local mesh=ref:get()
  if valid(mesh) then
   local row={mesh=mesh,hidden=mesh.bHiddenInGame,visible=mesh:IsVisible(),opacity={}}
   for index=0,mesh:GetNumMaterials()-1 do
    row.opacity[index]=materialOpacity(mesh:GetMaterial(index),materialClass)
   end
   snapshot.meshes[#snapshot.meshes+1]=row
  end
 end
 return snapshot
end
function api.restoreMeshVisibility(pawn)
 local snapshot=api.meshVisibility
 if not snapshot or snapshot.pawn~=pawn:GetAddress() then return false end
 api.meshVisibility=nil
 local materialClass=StaticFindObject('/Script/Engine.MaterialInstanceDynamic')
 local parameter=FName('Opacity')
 for _,row in ipairs(snapshot.meshes) do
  local mesh=row.mesh
  if valid(mesh) then
   if mesh.bHiddenInGame~=row.hidden then mesh:SetHiddenInGame(row.hidden,false) end
   if mesh:IsVisible()~=row.visible then mesh:SetVisibility(row.visible,false) end
   -- The seat can leave the infantry material at its hidden opacity sentinel.
   for index=0,mesh:GetNumMaterials()-1 do
    local material=mesh:GetMaterial(index)
    local opacity=materialOpacity(material,materialClass)
    local previous=row.opacity and row.opacity[index] or 1
    if opacity and opacity<0 and previous>=0 then
     material:SetScalarParameterValue(parameter,previous)
    end
   end
  end
 end
 return true
end
function api.enter(world,pc,vehicle,log,seat)
 assert(not (_G.FoxholeBuildingSaves or {}).busy,'Wait until save/load has finished before entering a vehicle')
 dofile(directory..'vehicle-setup.lua').prepare(world,pc,vehicle,log)
 local pawn=context(world,pc,vehicle,0)
 if cabin.isParatrooper(vehicle) then
  local guard=assert(package.loadlib(directory..'foxhole-aircraft-control-v10-r5.dll','aircraft_block_paratrooper_doors'))
  assert(guard(vehicle:GetAddress())==1,'Could not protect the paratrooper door action')
  dofile(directory..'native-tools.lua')(world,pc,'pilot-uniform',log)
 end
 local snapshot=captureMeshVisibility(pawn)
 local result,pawn=request(world,pc,vehicle,seat or 0,seat and 3 or 0)
 assert(valid(pawn.CurrentVehicle) and pawn.CurrentVehicle:GetAddress()==vehicle:GetAddress(),'Native seat committed but character vehicle differs')
 api.meshVisibility=snapshot
 log('Local vehicle entry: '..vehicle:GetFullName()..', seat '..(result+1))
 return api.resume(world,pc,vehicle,pawn,log,true)
end
-- Steam build 27386789 leaves a vehicle possessed offline at RemoteRole SimulatedProxy.
-- The authority vehicle tick then treats it as a remote driver that stopped sending
-- moves and forces a second position update every frame (double speed). Mark the
-- vehicle the local player drives as AutonomousProxy, as a network server would.
function api.markDriven(pc,vehicle)
 if valid(pc) and valid(vehicle) and valid(pc.Pawn) and pc.Pawn:GetAddress()==vehicle:GetAddress()
  and vehicle.RemoteRole~=2 then
  vehicle.RemoteRole=2
 end
end
function api.switchSeat(index)
 if not valid(api.pc) or not valid(api.character) or not same(api.character.CurrentVehicle,api.vehicle) then return end
 assert(not (_G.FoxholeBuildingSaves or {}).busy,'Wait until save/load has finished before switching seats')
 local seat=request(api.world,api.pc,api.vehicle,index,1)
 api.markDriven(api.pc,api.vehicle)
 dofile(directory..'aircraft-weapons.lua').prepare(api.world,api.pc,api.vehicle)
 api.log('Local vehicle seat: '..(seat+1))
end
-- Complete controls for an already committed local seat, including live recovery.
function api.resume(world,pc,vehicle,pawn,log,restoreCamera)
 assert(valid(world) and not valid(world.NetDriver) and valid(world.AuthorityGameMode)
  and world.AuthorityGameMode:IsA('/Script/War.SimGameMode') and valid(pc) and pc:IsLocalController()
  and pc:HasAuthority() and pc.Role==3 and valid(pawn) and valid(pawn.CurrentVehicle)
  and pawn.CurrentVehicle:GetAddress()==vehicle:GetAddress(),'Cannot resume a different/local-unowned seat')
 api.world,api.pc,api.vehicle,api.character,api.log=world,pc,vehicle,pawn,log
 api.syncThornfallHatch()
 api.markDriven(pc,vehicle)
 dofile(directory..'aircraft-controls.lua').prepare(world,pc,vehicle,log)
 -- The vehicle camera leans toward the cursor like the on-foot camera, but the
 -- game feeds it the cursor only on network clients. Feed it for the vehicle
 -- this player drives (aircraft-controls does the same for planes).
 local cursorOk,cursorErr=pcall(function()
  if not valid(pc.Pawn) or pc.Pawn:GetAddress()~=vehicle:GetAddress() then return end
  local feed=assert(package.loadlib(directory..'foxhole-aircraft-camera-input-v2-r5.dll','aircraft_camera_input_prepare'))
  local status=feed(world:GetAddress(),pc:GetAddress(),vehicle:GetAddress())
  assert(status==1,'rejected: '..tostring(status))
 end)
 if not cursorOk then log('Vehicle cursor camera unavailable: '..tostring(cursorErr)) end
 dofile(directory..'aircraft-weapons.lua').prepare(world,pc,vehicle)
 local surfaceOk,surfaceErr=pcall(dofile(directory..'vehicle-setup.lua').keepSurfaceCurrent,world,vehicle,pawn)
 if not surfaceOk then log('Vehicle surface speed refresh failed: '..tostring(surfaceErr)) end
 local gaugeOk,gaugeErr=pcall(dofile(directory..'truck-speedometer.lua').start,world,pc,vehicle,pawn,log)
 if not gaugeOk then log('Speed gauge failed: '..tostring(gaugeErr)) end
 api.enterFrame=(_G.FoxholeGameThreadRuntime or {}).frames
 dofile(directory..'vehicle-weapons.lua').install()
 dofile(directory..'ship-engine-controls.lua').install()
 pc:ResetIgnoreMoveInput();pc:ResetIgnoreLookInput()
 if not api.thornfallBindingInstalled then
  hotkeys.bind('ThornfallHatch',0x46,function() ExecuteInGameThread(api.toggleThornfallHatch) end)
  api.thornfallBindingInstalled=true
 end
 if not api.bindsInstalled then
  for number=1,9 do
   local index=number-1
   hotkeys.bind('VehicleSeat'..number,0x30+number,{ModifierKey.CONTROL},function()
    ExecuteInGameThread(function()
     local ok,err=pcall(api.switchSeat,index)
     if not ok then api.log('Seat switch failed: '..tostring(err)) end
    end)
   end)
  end
  hotkeys.bind('VehicleEnterExit',0x51,function()
   if not valid(api.vehicle) or not valid(api.character) or not valid(api.character.CurrentVehicle) then return end
   local runtime=_G.FoxholeGameThreadRuntime
   if runtime and api.enterFrame==runtime.frames then return end
   ExecuteInGameThread(function()
    local ok,err=pcall(function()
     if not valid(api.vehicle) or not valid(api.pc) or not valid(api.character) or not valid(api.character.CurrentVehicle)
      or api.character.CurrentVehicle:GetAddress()~=api.vehicle:GetAddress() then return end
     local vehicle=api.vehicle
     request(api.world,api.pc,vehicle,0,2)
     api.vehicle=nil
     if cabin.isParatrooper(vehicle) then
      local moved,moveError=pcall(cabin.exitOutside,api.world,vehicle,api.character)
      if not moved then api.log('Paratrooper exit relocation: '..tostring(moveError)) end
     end
     api.log('Exited local vehicle')
     api.releaseExitAim(api.world,api.pc,api.character)
     if _G.FoxholeNativeCamera then _G.FoxholeNativeCamera.onFoot(api.world,api.pc,api.log) end
    end)
    if not ok then api.log('Vehicle exit failed: '..tostring(err)) end
   end)
  end)
  -- Entry can now happen on Q. A newly registered exit binding must consume
  -- that held press rather than immediately putting the driver back outside.
  local runtime=_G.FoxholeGameThreadRuntime
  if runtime then
   local binding=runtime.bindings[#runtime.bindings]
   if binding and binding.action=='VehicleEnterExit' then binding.held=true end
  end
  api.bindsInstalled=true
 end
 log('Local vehicle controls ready: Q exits; Ctrl+1 through Ctrl+9 switch seats; R reloads')
 -- Optional camera work must not prevent seat/exit/weapon bindings being installed.
 if restoreCamera and _G.FoxholeNativeCamera then
  local token={};api.cameraRequest=token
  ExecuteInGameThread(function()
   if api.cameraRequest~=token or not valid(pawn) or not valid(pawn.CurrentVehicle)
    or pawn.CurrentVehicle:GetAddress()~=vehicle:GetAddress() then return end
   local ok,err=pcall(_G.FoxholeNativeCamera.vehicle,world,pc,pawn)
   if not ok then
    if type(err)=='function' then local _,detail=pcall(err);err=detail end
    log('Vehicle camera restore failed: '..tostring(err))
   end
  end)
 end
end
return api

