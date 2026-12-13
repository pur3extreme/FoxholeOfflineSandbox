-- Follow mode attaches a CameraActor to the native camera component.
-- Attachment handles vehicle movement. Scripted updates handle orbit, zoom, and weapon aim panning.
if _G.FoxholeNativeCamera and not _G.FoxholeReloadCamera then return _G.FoxholeNativeCamera end
local state = _G.FoxholeNativeCameraState or {mode='native', started=false}
_G.FoxholeNativeCameraState=state
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local hotkeys=dofile(directory..'hotkeys.lua')
local cameraInput=assert(package.loadlib(directory..'foxhole-vehicle-v54-r4.dll','explorer_camera_input'))
local freeScroll=assert(package.loadlib(directory..'foxhole-layout-input-v4-r4.dll','free_camera_scroll'))
local freeWheel=assert(package.loadlib(directory..'foxhole-layout-input-v4-r4.dll','free_camera_wheel'))
local vehicleScroll=assert(package.loadlib(directory..'foxhole-layout-input-v4-r4.dll','vehicle_zoom_scroll'))
local vehicleWheel=assert(package.loadlib(directory..'foxhole-layout-input-v4-r4.dll','vehicle_zoom_wheel'))
local cursorRay=assert(package.loadlib(directory..'foxhole-placement-v10-r4.dll','cursor_ray'))
local cameraBasis=assert(package.loadlib(directory..'foxhole-vehicle-v29-r4.dll','explorer_camera_basis'))
local stance=dofile(directory..'free-camera-stance.lua')
local loadout=dofile(directory..'player-loadout.lua')
local playerCamera=dofile(directory..'player-camera.lua')
local function valid(o) return o ~= nil and o:IsValid() end
local keyDown=assert(package.loadlib(directory..'foxhole-vehicle-v54-r4.dll','explorer_key_down'))
local codes={W=0x57,S=0x53,A=0x41,D=0x44,Q=0x51,E=0x45,Z=0x5a,X=0x58,LeftShift=0xa0}
local cameraActions={W='FreeCameraForward',S='FreeCameraBack',A='FreeCameraLeft',D='FreeCameraRight',Q='FreeCameraRotateLeft',E='FreeCameraRotateRight',Z='FreeCameraUp',X='FreeCameraDown',LeftShift='FreeCameraFast'}
local function down(name) return hotkeys.down(cameraActions[name]) end
local interactionControls
local function rotateKey(key,action,vehiclesOnly,placing)
    local field='orbitKey'..key
    if placing or not down(key) then
        state[field]=nil
        return 0
    end
    if state[field]==nil then
        state[field]=true
        local upgrade=_G.FoxholeStructureUpgrades or {}
        if hotkeys.down(action) and not upgrade.buildMenuOpen
            and not (_G.FoxholeBuildingSaves or {}).busy
            and not (_G.FoxholeMapTeleport or {}).pc then
            interactionControls=interactionControls or dofile(directory..'native-controls.lua')()
            local actor=interactionControls.actor(state.pc,true,vehiclesOnly)
            if valid(actor) then
                if vehiclesOnly then
                    local spawned=(_G.FoxholeVehiclePlacement or {}).spawned or {}
                    state[field]=not (spawned[actor:GetAddress()] and actor:HasAuthority())
                else
                    state[field]=not actor:IsA('/Script/War.BuildableStructure')
                end
            end
        end
    end
    return state[field] and 1 or 0
end
local function syncVehicleZoom(enabled)
    local binding=enabled and hotkeys.get('VehicleZoomModifier')
    local key,mask=binding and binding.key or 0,binding and binding.mask or 0
    if key==state.vehicleZoomKey and mask==state.vehicleZoomMask then return end
    assert(vehicleScroll(key~=0 and 1 or 0,key,mask)==1,'Vehicle zoom capture unavailable')
    state.vehicleZoomKey,state.vehicleZoomMask=key,mask
end
-- Keep native movement's view basis in step with the rendered camera.
local function alignPlayerView(angles)
    local pawn=state.pc.Pawn
    -- Simple vehicle steering owns controller yaw while the camera orbits separately.
    if valid(pawn) and pawn:IsA('/Script/War.SimVehicle') then
        local movement=pawn:GetMovementComponent()
        if valid(movement) and movement:GetClass():GetFullName()=='Class /Script/War.SimpleVehicleMovementComponent' then return end
    end
    state.pc:SetControlRotation(angles)
    if not valid(pawn) or not pawn:IsA('/Script/War.PlayerCharacter') then return end
    cameraBasis(state.world:GetAddress(),state.pc:GetAddress(),angles.Pitch,angles.Yaw)
    local camera=pawn.TopDownCameraComponent
    if valid(camera) then camera:K2_SetWorldRotation(angles,false,{},true) end
end
local function setView()
    state.pc:SetViewTargetWithBlend(state.actor, 0, 0, 0, false)
end
local weaponMountClasses={
    '/Script/War.TankGunnerMountComponent',
    '/Script/War.HitScanMountComponent',
    '/Script/War.ProjectileGunnerMountComponent',
    '/Script/War.ArtilleryGunnerMountComponent',
    '/Script/War.FlameMountComponent',
    '/Script/War.TorpedoGunnerMountComponent',
}
local function isWeaponSeat(character)
    local mount=character.MountComponent
    if not valid(mount) or not mount.bIsEquipped then return false end
    for _,class in ipairs(weaponMountClasses) do
        if mount:IsA(class) then return true end
    end
    return false
end
local function aimPan(character,dt)
    local x,y=state.aimPanX or 0,state.aimPanY or 0
    local targetX,targetY=0,0
    if character and hotkeys.down('CameraLook') and isWeaponSeat(character) then
        local hit,_,_,_,dx,dy,dz=cursorRay(state.pc:GetAddress())
        if hit==1 and dz < -0.001 then
            local follow=state.follow
            local yaw=math.rad(follow.yaw)
            local center=1/math.tan(math.rad(-follow.pitch))
            -- Compare cursor and center rays on the same plane. Ignoring the
            -- ray origin keeps the camera's own movement out of the next target.
            local scale=follow.height*0.38
            targetX=scale*(dx/-dz-center*math.cos(yaw))
            targetY=scale*(dy/-dz-center*math.sin(yaw))
            local distance=math.sqrt(targetX*targetX+targetY*targetY)
            local limit=follow.height*0.45
            if distance>limit then
                targetX=targetX*limit/distance
                targetY=targetY*limit/distance
            end
        end
    end
    if x==targetX and y==targetY then return false end
    local blend=1-math.exp(-dt*14)
    local nextX=x+(targetX-x)*blend
    local nextY=y+(targetY-y)*blend
    if math.abs(nextX-targetX)<0.5 then nextX=targetX end
    if math.abs(nextY-targetY)<0.5 then nextY=targetY end
    state.aimPanX,state.aimPanY=nextX,nextY
    return nextX~=x or nextY~=y
end
local function update()
    if not valid(state.world) or valid(state.world.NetDriver) or not valid(state.pc) or not state.pc:IsLocalController() then syncVehicleZoom(false);return end
    if (_G.FoxholeVehicleBrowser or {}).active or (_G.FoxholeVehicleSeatMenu or {}).active or (_G.FoxholeAIRangeMenu or {}).active then
        syncVehicleZoom(false)
        if state.trueNative and state.nativeOrbitAllowed~=false then playerCamera.orbit(state.world,state.pc,false);state.nativeOrbitAllowed=false end
        return
    end
    local entry=_G.FoxholeVehicleEntry or {}
    local seated=valid(entry.pc) and entry.pc:GetAddress()==state.pc:GetAddress()
        and valid(entry.character) and valid(entry.character.CurrentVehicle)
    syncVehicleZoom(seated and state.mode=='native')
    local pawn = seated and entry.character.CurrentVehicle or state.pc.Pawn
    if seated then
        state.followingVehicle=true
    elseif state.followingVehicle then
        -- Native exit/ejection can bypass the explorer's Q callback. Seat state
        -- clears before possession changes; do not treat the old vehicle as a
        -- character while waiting for possession to return.
        if not valid(pawn) or not pawn:IsA('/Script/War.PlayerCharacter') or valid(pawn.CurrentVehicle) then return end
        _G.FoxholeNativeCamera.onFoot(state.world,state.pc,state.log or function() end)
        return
    end
    if not valid(pawn) or not (seated or pawn:IsA('/Script/War.PlayerCharacter') or pawn:IsA('/Script/War.SimVehicle')) or not valid(state.actor) then return end
    -- The native rig already polls raw mouse input and aligns movement every frame.
    -- Lua only changes its permissions when a placement/menu state changes.
    if state.trueNative and state.mode=='native' then
        if seated and valid(pawn.CameraRigComponent) then
            local wheel=vehicleWheel()/120
            -- Anti-aircraft gunner seats: the wheel sets the AA aim elevation
            -- (1000 cm a notch) and the AA view replaces the rig's zoom in that mode.
            local weapons=_G.FoxholeVehicleWeapons
            if weapons and weapons.antiAirView and weapons.antiAirView(-wheel*1000) then wheel=0 end
            if wheel~=0 then
                local rig=pawn.CameraRigComponent
                rig.TargetArmLength=math.max(300,math.min(100000,rig.TargetArmLength*math.exp(-wheel*0.15)))
            end
        end
        local ghost=state.pc.BuildGhost
        local layout=(_G.FoxholePlannerPreview or {}).active==true or (_G.FoxholeVehiclePreview or {}).active==true or (_G.FoxholeVehicleBrowser or {}).active==true
        local upgrade=_G.FoxholeStructureUpgrades or {}
        local map=_G.FoxholeMapTeleport
        local allowed=not (valid(ghost) and not ghost.bHidden) and not layout
            and not upgrade.buildMenuOpen and upgrade.screen~=33
            and not (map and map.isOpen and map.isOpen(state.pc))
        if allowed~=state.nativeOrbitAllowed then
            playerCamera.orbit(state.world,state.pc,allowed);state.nativeOrbitAllowed=allowed
        end
        return
    end
    local dt = math.min(0.1, math.max(0, state.statics:GetWorldDeltaSeconds(state.world)))
    local pc = state.pc
    local wheel,dx,dy,lookX,lookY=cameraInput()
    -- The window hook classifies vehicle scroll using the modifier at event time.
    local aircraft=seated and pawn:IsA('/Script/War.AirVehicle')
    if seated and state.mode=='native' then wheel=vehicleWheel()/120 end
    local ghost=pc.BuildGhost
    local layoutPreview=(_G.FoxholePlannerPreview or {}).active==true or (_G.FoxholeVehiclePreview or {}).active==true or (_G.FoxholeVehicleBrowser or {}).active==true
    local placing=(valid(ghost) and not ghost.bHidden) or layoutPreview
    if state.mode=='native' then
        if not seated and not state.trueNative then cameraBasis(state.world:GetAddress(),pc:GetAddress(),state.follow.pitch,state.follow.yaw) end
        local upgrade=_G.FoxholeStructureUpgrades or {}
        local map=_G.FoxholeMapTeleport
        -- On-foot placement/menu state may survive vehicle entry. It must not
        -- suppress the occupied vehicle's camera controls.
        if (not seated and ((placing and not layoutPreview) or (not layoutPreview and (upgrade.buildMenuOpen or upgrade.screen==33))))
            or (map and map.isOpen and map.isOpen(pc)) then return end
        if layoutPreview then dx,dy=0,0 end -- The layout owns rotation; wheel still zooms the view.
        if state.trueNative then
            -- Render through the pawn's own camera. Native input handles wheel
            -- zoom; retain the explorer's MMB orbit and matching movement basis.
            -- Orbit and movement basis are updated together in the native rig tick.
            return
        end
        local aimingCharacter=seated and not aircraft and not layoutPreview and entry.character
        local panChanged=aimPan(aimingCharacter,dt)
        local follow=state.follow
        local radius=follow.height/math.sin(math.rad(-follow.pitch))
        -- Anti-aircraft gunner seats pull the camera out like the game's AA view and
        -- follow the aim elevation, which the wheel sets (1000 cm a notch); the previous zoom returns afterwards.
        local weapons=_G.FoxholeVehicleWeapons
        local aaRadius=seated and weapons and weapons.antiAirView and weapons.antiAirView(-wheel*1000)
        local targetRadius
        if aaRadius then
            wheel=0
            if not state.preAntiAirRadius then state.preAntiAirRadius=radius end
            targetRadius=aaRadius
        elseif state.preAntiAirRadius then
            targetRadius=state.preAntiAirRadius
            if math.abs(radius-targetRadius)<5 then state.preAntiAirRadius=nil end
        end
        local zoomChanged=targetRadius and math.abs(radius-targetRadius)>=1
        local viewChanged=dx~=0 or wheel~=0 or zoomChanged
        if not viewChanged and not panChanged then return end
        follow.yaw=follow.yaw+dx
        -- Follow-camera orbit changes yaw only; keep its existing pitch.
        if zoomChanged then
            radius=radius+(targetRadius-radius)*math.min(1,dt*4)
            if math.abs(radius-targetRadius)<5 then radius=targetRadius end
            follow.height=radius*math.sin(math.rad(-follow.pitch))
        end
        if wheel~=0 then
            radius=math.max(300,math.min(100000,radius*math.exp(-wheel*0.15)))
            follow.height=radius*math.sin(math.rad(-follow.pitch))
        end
        local origin=pawn:K2_GetActorLocation()
        local distance=radius*math.cos(math.rad(-follow.pitch))
        local yaw=math.rad(follow.yaw)
        if viewChanged then
            local angles={Pitch=follow.pitch,Yaw=follow.yaw,Roll=0}
            if not seated or dx~=0 then alignPlayerView(angles) end
            state.actor:K2_SetActorRotation(angles,true)
        end
        state.actor:K2_SetActorLocation({X=origin.X-distance*math.cos(yaw)+state.aimPanX,
            Y=origin.Y-distance*math.sin(yaw)+state.aimPanY,Z=origin.Z+follow.height},false,{},true)
        return
    end
    -- Detached look uses accumulated MMB deltas even during placement. RMB
    -- remains available to the building/vehicle ghost. Old sensitivity / 8.
    state.yaw=state.yaw+(dx or 0)*0.25
    state.pitch=math.max(-85,math.min(85,state.pitch-(dy or 0)*0.25))
    local turn=rotateKey('E','BuildingUpgrade',false,placing)-rotateKey('Q','VehicleEnterExit',true,placing)
    state.yaw=state.yaw+turn*90*dt
    local yaw = math.rad(state.yaw)
    local f = (down('W') and 1 or 0)-(down('S') and 1 or 0)
    local r = (down('D') and 1 or 0)-(down('A') and 1 or 0)
    local u = (down('Z') and 1 or 0)-(down('X') and 1 or 0)
    local speed = (down('LeftShift') and 6000 or 1800)*dt
    state.pos.X = state.pos.X+speed*(f*math.cos(yaw)-r*math.sin(yaw))
    state.pos.Y = state.pos.Y+speed*(f*math.sin(yaw)+r*math.cos(yaw))
    state.pos.Z = state.pos.Z+speed*u-freeWheel()/120*100
    alignPlayerView({Pitch=state.pitch,Yaw=state.yaw,Roll=0})
    state.actor:K2_SetActorLocation(state.pos, false, {}, true)
    state.actor:K2_SetActorRotation({Pitch=state.pitch,Yaw=state.yaw,Roll=0}, true)
end
local module = _G.FoxholeNativeCamera or {}
_G.FoxholeNativeCamera=module
function module.vehicle(world,pc,character)
    module.restore(world,pc,state.statics or StaticFindObject('/Script/Engine.Default__GameplayStatics'),
        (_G.FoxholeVehicleEntry or {}).log or function() end)
end
local function requireLocal(world,pc)
    assert(valid(world) and not valid(world.NetDriver) and valid(world.AuthorityGameMode)
        and world.AuthorityGameMode:IsA('/Script/War.SimGameMode') and valid(pc)
        and pc:IsLocalController() and pc:HasAuthority() and pc.Role==3,
        'Native camera requires standalone authority')
    local pawn=pc.Pawn
    local entry=_G.FoxholeVehicleEntry or {}
    local seated=valid(entry.character) and valid(entry.character.CurrentVehicle) and valid(entry.pc)
        and entry.pc:GetAddress()==pc:GetAddress()
    assert(valid(pawn) and (pawn:IsA('/Script/War.PlayerCharacter') or seated),'Native player character unavailable')
    return seated and entry.character.CurrentVehicle or pawn, seated

end
function module.onFoot(world,pc,log)
    local pawn,seated=requireLocal(world,pc)
    if seated or valid(pawn.CurrentVehicle) then return end
    -- The seat can leave both visibility flags set on the infantry mesh.
    local entry=_G.FoxholeVehicleEntry
    local restored=entry and entry.restoreMeshVisibility and entry.restoreMeshVisibility(pawn)
    local mesh=pawn.Mesh
    if not restored and valid(mesh) then
        if mesh.bHiddenInGame then mesh:SetHiddenInGame(false,false) end
        if not mesh:IsVisible() then mesh:SetVisibility(true,false) end
    end
    if state.statics then module.restore(world,pc,state.statics,log) end
end
local function startUpdates(log)
    if not state.started then
        state.started=true
        LoopAsync(16,function()
            local ok,err=pcall(module.update or update)
            if not ok then log('Camera update failed: '..tostring(err)) end
            return false
        end)
    end
end
function module.restore(world,pc,statics,log)
    local pawn,seated=requireLocal(world,pc)
    assert(freeScroll(0)==1,'Detached scroll release failed')
    playerCamera.disable(world,pc);state.trueNative=false;state.nativeOrbitAllowed=nil
    stance.leave()
    state.world,state.pc,state.statics,state.log=world,pc,statics,log
    local origin=pawn:K2_GetActorLocation()
    local manager=pc.PlayerCameraManager
    assert(valid(manager),'Player camera manager unavailable')
    local view,rotation=manager:GetCameraLocation(),manager:GetCameraRotation()
    local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
    local json=dofile(directory..'save-json.lua')
    if not state.follow then
        local file=io.open(directory..'camera-view.json','r')
        if file then
            local text=file:read('*a'); file:close()
            local ok,value=pcall(json.decode,text)
            if ok and type(value)=='table' and type(value.height)=='number' and value.height>=500 and value.height<=100000
                and type(value.pitch)=='number' and value.pitch<=-10 and value.pitch>=-85 and type(value.yaw)=='number' then state.follow=value end
        end
    end
    -- Use the real working free-view values rather than the broken pawn-camera arm.
    if view.Z-origin.Z>=500 and rotation.Pitch<=-10 and rotation.Pitch>=-85 then
        state.follow={height=view.Z-origin.Z,pitch=rotation.Pitch,yaw=rotation.Yaw}
        local file=io.open(directory..'camera-view.json','w')
        if file then file:write(json.encode(state.follow)); file:close() end
    end
    local follow=state.follow or {height=2000,pitch=-55,yaw=45}
    state.follow=follow
    local distance=follow.height/math.tan(math.rad(-follow.pitch))
    local yaw=math.rad(follow.yaw)
    local position={X=origin.X-distance*math.cos(yaw),Y=origin.Y-distance*math.sin(yaw),Z=origin.Z+follow.height}
    local angles={Pitch=follow.pitch,Yaw=follow.yaw,Roll=0}
    -- A vehicle's own rig and steering own its view and control rotation.
    if not(seated and valid(pawn.CameraRigComponent))then alignPlayerView(angles)end
    if not valid(state.actor) then
        state.actor=world:SpawnActor(StaticFindObject('/Script/Engine.CameraActor'),position,angles)
        assert(valid(state.actor),'Attached follow camera spawn failed')
    else
        state.actor:K2_DetachFromActor(1,1,1)
        state.actor:K2_SetActorLocation(position,false,{},true)
        state.actor:K2_SetActorRotation(angles,true)
    end
    state.actor.CameraComponent.FieldOfView=manager:GetFOVAngle()
    local anchor=seated and pawn.RootComponent or pawn.TopDownCameraComponent
    assert(valid(anchor),'Character camera attachment unavailable')
    if seated then
        -- Absolute rotation on the camera alone does not stop its relative
        -- position orbiting a rotating parent. Keep the offset under a pivot
        -- whose position follows the vehicle but whose axes stay in world space.
        local zero={Pitch=0,Yaw=0,Roll=0}
        if not valid(state.vehiclePivot) then
            state.vehiclePivot=world:SpawnActor(StaticFindObject('/Script/Engine.CameraActor'),origin,zero)
            assert(valid(state.vehiclePivot),'Vehicle camera pivot spawn failed')
        else
            state.vehiclePivot:K2_DetachFromActor(1,1,1)
            state.vehiclePivot:K2_SetActorLocation(origin,false,{},true)
        end
        state.vehiclePivot:K2_AttachToComponent(anchor,FName('None'),1,1,1,false)
        state.vehiclePivot.RootComponent:SetAbsolute(false,true,true)
        state.vehiclePivot:K2_SetActorRotation(zero,true)
        anchor=state.vehiclePivot.RootComponent
    end
    state.actor:K2_AttachToComponent(anchor,FName('None'),1,1,1,false)
    state.actor.RootComponent:SetAbsolute(false,true,false)
    -- SetAbsolute changes how the attachment rotation is interpreted. Reapply
    -- the world angle afterward so the parent's pitch cannot invert startup.
    state.actor:K2_SetActorRotation(angles,true)
    state.mode='native'
    syncVehicleZoom(seated)
    state.aimPanX,state.aimPanY=0,0
    loadout.follow(world,pc,not seated,log)
    pc.bAutoManageActiveCameraTarget=false
    pc:ResetIgnoreMoveInput(); pc:ResetIgnoreLookInput(); pc.bShowMouseCursor=true
    setView()
    if not seated then
        local ok,result=pcall(playerCamera.enable,world,pc,pawn)
        if ok and result then state.trueNative=true
        else playerCamera.disable(world,pc);log('Native player camera unavailable; attached fallback retained: '..tostring(result)) end
    elseif pawn:IsA('/Script/War.SimVehicle') and valid(pawn.CameraRigComponent) then
        local ok,result=pcall(playerCamera.enableVehicle,world,pc,pawn,(_G.FoxholeVehicleEntry or {}).character)
        if ok and result then state.trueNative=true
        else playerCamera.disable(world,pc);log('Native vehicle camera unavailable; attached fallback retained: '..tostring(result))end
    end
    state.followingVehicle=seated
    manager:StopCameraFade()
    startUpdates(log)
    log((state.trueNative and 'Native pawn camera: ' or 'Attached player camera: ')..'height='..follow.height..' pitch='..follow.pitch..' yaw='..follow.yaw..'. F2 toggles free camera.')
end
function module.toggle(world,pc,statics,log)
    local pawn,seated=requireLocal(world,pc)
    state.followingVehicle=seated
    cameraInput() -- Discard deltas accumulated while the native rig owned the view.
    if state.mode=='free' then module.restore(world,pc,statics,log); return end
    playerCamera.disable(world,pc);state.trueNative=false;state.nativeOrbitAllowed=nil
    state.world,state.pc,state.statics=world,pc,statics
    local manager=pc.PlayerCameraManager
    assert(valid(manager),'Player camera manager unavailable')
    local position=manager:GetCameraLocation()
    local rotation=manager:GetCameraRotation()
    state.pos={X=position.X,Y=position.Y,Z=position.Z}
    state.pitch,state.yaw=rotation.Pitch,rotation.Yaw
    alignPlayerView({Pitch=state.pitch,Yaw=state.yaw,Roll=0})
    local class=StaticFindObject('/Script/Engine.CameraActor')
    assert(valid(class),'CameraActor class unavailable')
    if valid(state.actor) then
        state.actor:K2_DetachFromActor(1,1,1)
    else
        state.actor=world:SpawnActor(class,state.pos,rotation)
    end
    assert(valid(state.actor),'Free camera spawn failed')
    state.actor:K2_SetActorRotation({Pitch=state.pitch,Yaw=state.yaw,Roll=0},true)
    state.actor.CameraComponent.FieldOfView=manager:GetFOVAngle()
    stance.enter(world,pc,pawn,seated)
    assert(freeScroll(1)==1,'Detached scroll capture unavailable')
    state.orbitKeyQ,state.orbitKeyE=nil,nil
    state.mode='free'
    syncVehicleZoom(false)
    loadout.follow(world,pc,false,log)
    pc.bAutoManageActiveCameraTarget=false
    pc:SetIgnoreMoveInput(true); pc:SetIgnoreLookInput(true)
    pc.bShowMouseCursor=false
    setView()
    startUpdates(log)
    log('Free camera: WASD horizontal, Q/E rotate, wheel raises/lowers, hold middle mouse to look, Shift faster. F2 restores the player camera.')
end
module.update=update
module.resumeUpdates=startUpdates
-- Compatibility for older callers.
module.overhead=module.restore
return module
