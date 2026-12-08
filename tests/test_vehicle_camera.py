from pathlib import Path
from lupa import LuaRuntime
p=Path(__file__).resolve().parents[1]/'Mods/FoxholeOfflineExplorer/Scripts/native-camera.lua'
lua=LuaRuntime()
lua.execute("dofile=function(path) if path:find('hotkeys.lua',1,true) then return {get=function(name) assert(name=='VehicleZoomModifier');return {key=17,mask=0} end,down=function(name) if name=='CameraLook' then return aiming==true end;if name=='CameraOrbit' then return middle==true or (heldKeys and heldKeys[4]==true) end;local keys={FreeCameraForward=87,FreeCameraBack=83,FreeCameraLeft=65,FreeCameraRight=68,FreeCameraRotateLeft=81,FreeCameraRotateRight=69,FreeCameraUp=90,FreeCameraDown=88,FreeCameraFast=160};return heldKeys and heldKeys[keys[name]]==true or false end} end;if path:find('player%-camera.lua') then playerCameraApi={enable=function()error('Test fallback')end,disable=function()end,orbit=function() orbitPermissionCalls=(orbitPermissionCalls or 0)+1 end};return playerCameraApi end;return {attach=function() audioAttached=true end,follow=function(_,_,enabled) loadoutEnabled=enabled end,enter=function() stanceEntered=true end,leave=function() stanceLeft=true end} end")
lua.execute("package.loadlib=function(_,symbol) if symbol=='cursor_ray' then return function() rayCalls=(rayCalls or 0)+1;return 1,0,0,0,0.7,0.2,-0.7 end end;if symbol=='vehicle_zoom_scroll' then return function(enabled,key,mask) vehicleScrollActive=enabled==1;if vehicleScrollActive then assert(key==17 and mask==0) end;return 1 end end;if symbol=='vehicle_zoom_wheel' then return function() local delta=vehicleWheelUnits or 0;vehicleWheelUnits=0;return delta end end;if symbol=='free_camera_scroll' then return function(enabled)freeScrollActive=enabled==1;return 1 end end;if symbol=='free_camera_wheel' then return function()local delta=freeWheelUnits or 0;freeWheelUnits=0;return delta end end; if symbol=='explorer_key_down' then return function(k) return heldKeys and heldKeys[k] and 1 or 0 end end; if symbol=='explorer_camera_input' then return function() cameraInputCalls=(cameraInputCalls or 0)+1;local value=wheelDelta or 0;local x,y=dragX or 0,dragY or 0;wheelDelta=0;dragX=0;dragY=0;local lx,ly=lookX or 0,lookY or 0;lookX=0;lookY=0;return value,x,y,lx,ly end end; if symbol=='explorer_camera_basis' then return function(w,p,pitch,yaw) basisYaw=yaw;return 1 end end;error(symbol) end")
lua.globals().camera=lua.execute(p.read_text(),name='@'+p.as_posix())
lua.execute(r"""
local function obj(n) return {IsValid=function() return true end,GetAddress=function() return n end} end
local world=obj(1);world.AuthorityGameMode=obj(9);world.AuthorityGameMode.IsA=function() return true end
local pc=obj(2);pc.Role=3;pc.IsLocalController=function() return true end;pc.HasAuthority=function() return true end
local vehicle=obj(3);vehicle.RootComponent=obj(10);vehicle.K2_GetActorLocation=function() return {X=100,Y=200,Z=300} end
vehicle.IsA=function(_,s) return s=='/Script/War.SimVehicle' end
vehicle.GetMovementComponent=function() return simpleMovement end
local character=obj(4);character.CurrentVehicle=vehicle;character.TopDownCameraComponent=obj(11)
character.K2_GetActorLocation=vehicle.K2_GetActorLocation;character.IsA=function(_,s) return s=='/Script/War.PlayerCharacter' end
pc.SetControlRotation=function(_,r) controlRotation=r end
character.TopDownCameraComponent.K2_SetWorldRotation=function(_,r) nativeRotation=r end
pc.Pawn=vehicle
FoxholeVehicleEntry={pc=pc,character=character,log=function() end}
local view=obj(5);view.CameraComponent={};view.RootComponent={SetAbsolute=function() end}
view.K2_AttachToComponent=function(_,anchor) attached=anchor end
view.K2_DetachFromActor=function() end;view.K2_SetActorLocation=function(_,p) lastPosition=p;moves=(moves or 0)+1 end;view.K2_SetActorRotation=function(_,r) lastRotation=r end
local pivot=obj(15);pivot.RootComponent={SetAbsolute=function(_,location,rotation,scale)
 assert(not location and rotation and scale);pivotWorldAxes=true end}
pivot.K2_AttachToComponent=function(_,anchor) assert(anchor==vehicle.RootComponent);pivotAttached=true end
pivot.K2_DetachFromActor=function() end
pivot.K2_SetActorLocation=function(_,p) assert(p.X==100 and p.Y==200 and p.Z==300) end
pivot.K2_SetActorRotation=function(_,r) assert(r.Pitch==0 and r.Yaw==0 and r.Roll==0);pivotUnrotated=true end
world.SpawnActor=function(_,cls,pos)
 if pos.Z==300 then return pivot end
 assert(pos.Z==2300);return view
end
local manager=obj(6);pc.PlayerCameraManager=manager
manager.GetCameraLocation=function() return {X=0,Y=0,Z=0} end
manager.GetCameraRotation=function() return {Pitch=-55,Yaw=45,Roll=0} end
manager.GetFOVAngle=function() return 90 end;manager.StopCameraFade=function() end
pc.ResetIgnoreMoveInput=function() end;pc.ResetIgnoreLookInput=function() end
pc.SetIgnoreMoveInput=function(_,v) ignoreMove=v end;pc.SetIgnoreLookInput=function() end
pc.SetViewTargetWithBlend=function(_,target) assert(target==view);selected=target end
StaticFindObject=function() local o=obj(12);o.GetWorldDeltaSeconds=function() return 0.016 end;return o end
FName=function(s) return s end
io.open=function() return nil end;dofile=function() return {attach=function() audioAttached=true end} end

LoopAsync=function(_,cb) poll=cb end;ExecuteInGameThread=function(cb) cb() end
pc.IsInputKeyDown=function(_,k) return middle and k.KeyName=='MiddleMouseButton' end
pc.GetInputAnalogKeyState=function(_,k) return analog and analog[k.KeyName] or 0 end
camera.vehicle(world,pc,character)
assert(pivotAttached and pivotWorldAxes and pivotUnrotated);assert(not loadoutEnabled,'Seated camera must disable loadout')
assert(selected==view and attached==pivot.RootComponent and not pc.bAutoManageActiveCameraTarget)
local count=moves;poll();assert(basisYaw==nil,'Player-only camera basis must never dereference a possessed vehicle');assert(moves==count,'Idle follow must not write camera transforms')
middle=false;dragX=10;poll();assert(lastRotation.Yaw==55,'Accumulated middle drag must orbit even after release, at reduced sensitivity');assert(controlRotation.Yaw==lastRotation.Yaw,'Controller movement basis must match view')
local centered=lastPosition
local aimRotation=controlRotation
local mount=obj(17);mount.bIsEquipped=true;mount.IsA=function(_,class)return class=='/Script/War.TankGunnerMountComponent' end
aiming=true;poll();assert(not rayCalls,'A driver without a weapon must keep the normal camera')
character.MountComponent=mount
for i=1,100 do poll() end
assert(rayCalls==100 and lastPosition.X>centered.X and lastPosition.Z==centered.Z,'Aiming pans toward the cursor on the horizontal plane')
assert(controlRotation==aimRotation,'Aim panning must leave native gunner rotation in control')
count=moves;poll();assert(moves==count,'A fixed aim ray must settle without drift')
aiming=false
for i=1,100 do poll() end
assert(math.abs(lastPosition.X-centered.X)<0.01 and math.abs(lastPosition.Y-centered.Y)<0.01,'Release returns to the vehicle center')
character.MountComponent=nil
local z=lastPosition.Z;middle=false;analog={};wheelDelta=1;poll();assert(lastPosition.Z==z,'Plain wheel must not zoom a ground vehicle')
vehicleWheelUnits=120;poll();assert(vehicleScrollActive and lastPosition.Z<z,'Ctrl+wheel must zoom the ground vehicle')
-- Aircraft reserve plain scroll for throttle, with Ctrl+scroll reserved for zoom.
local vehicleType=vehicle.IsA
vehicle.IsA=function(_,s)return s=='/Script/War.SimVehicle' or s=='/Script/War.AirVehicle'end
local zoomBefore=lastPosition.Z;wheelDelta=1;poll();assert(lastPosition.Z==zoomBefore,'Aircraft plain scroll changed zoom')
heldKeys={[4]=true};wheelDelta=1;poll();heldKeys=nil;assert(lastPosition.Z==zoomBefore,'Aircraft MMB+scroll must not zoom')
vehicleWheelUnits=120;poll();assert(lastPosition.Z<zoomBefore,'Aircraft Ctrl+scroll failed to zoom')
simpleMovement=obj(18);simpleMovement.GetClass=function() return {GetFullName=function()return 'Class /Script/War.SimpleVehicleMovementComponent'end}end
local steering=controlRotation
local cameraYaw=lastRotation.Yaw
dragX=9;poll();assert(lastRotation.Yaw==cameraYaw+9 and controlRotation==steering,'Orbit must not steer a simple vehicle such as a bicycle or barge')
dragX=-9;poll()
simpleMovement=nil
vehicle.IsA=vehicleType
local occupiedEntry=FoxholeVehicleEntry
pc.BuildGhost={IsValid=function() return true end,bHidden=false};FoxholeStructureUpgrades={screen=33,buildMenuOpen=true}
dragX=3;poll();assert(lastRotation.Yaw==58,'Occupied vehicle orbit must ignore stale on-foot menus')
local vehiclePosition=lastPosition;assert(vehiclePosition.Z>300,'Vehicle orbit must use the vehicle center')
FoxholeVehicleEntry=nil;pc.Pawn=character;FoxholeStructureUpgrades=nil
pc.BuildGhost={IsValid=function() return true end,bHidden=false};dragX=4;wheelDelta=2;count=moves;poll();assert(moves==count,'Placement must block orbit/zoom')
pc.BuildGhost=nil;FoxholeStructureUpgrades={screen=33};poll();assert(moves==count,'Upgrade menu must block orbit/zoom')
FoxholeStructureUpgrades=nil;analog=nil;poll();assert(moves==count,'Blocked camera events must be drained without replay')
FoxholeVehicleEntry=occupiedEntry;pc.Pawn=vehicle
camera.toggle(world,pc,StaticFindObject(),function() end);assert(ignoreMove and poll and stanceEntered)
poll() -- Free camera also updates while the controller possesses a vehicle.
assert(not vehicleScrollActive,'Detached camera must release the vehicle zoom hook')
assert(freeScrollActive,'Detached camera must capture wheel before native zoom')
local oldYaw=lastRotation.Yaw;lookX=4;poll();assert(lastRotation.Yaw==oldYaw,'Right drag no longer controls detached look')
dragX=32;poll();assert(lastRotation.Yaw==oldYaw+8,'Middle drag uses old sensitivity divided by eight')
local height=lastPosition.Z;freeWheelUnits=240;poll();assert(lastPosition.Z==height-200,'Wheel changes height using accumulated notches');poll();assert(lastPosition.Z==height-200,'Scroll must not be applied twice')
local oldX,oldY=lastPosition.X,lastPosition.Y;heldKeys={[0x57]=true};poll();heldKeys=nil
assert(lastPosition.X~=oldX or lastPosition.Y~=oldY,'Free movement must poll physical W state')
pc.BuildGhost={IsValid=function() return true end,bHidden=false};oldYaw=lastRotation.Yaw;dragX=8;heldKeys={[0x45]=true};poll();heldKeys=nil
assert(lastRotation.Yaw==oldYaw+2,'Middle drag must rotate detached camera during building, without Q/E camera rotation');pc.BuildGhost=nil

camera.toggle(world,pc,StaticFindObject(),function() end)
assert(attached==pivot.RootComponent and not pc.bAutoManageActiveCameraTarget and not freeScrollActive)
character.Mesh=obj(16)
character.Mesh.bHiddenInGame=true
character.Mesh.visible=false
character.Mesh.IsVisible=function(self) return self.visible end
character.Mesh.SetHiddenInGame=function(self,hidden) self.bHiddenInGame=hidden end
character.Mesh.SetVisibility=function(self,visible) self.visible=visible end
character.CurrentVehicle=nil
local beforePossession=moves;poll();assert(moves==beforePossession and FoxholeNativeCameraState.followingVehicle,'Wait for possession instead of treating the old vehicle as a character')
pc.Pawn=character
-- The native exit path need not invoke the mod's Q handler at all.
poll();assert(attached==character.TopDownCameraComponent,'Native vehicle exit must automatically restore the player camera')
assert(not FoxholeNativeCameraState.followingVehicle)
assert(character.Mesh.visible and not character.Mesh.bHiddenInGame,'Vehicle exit must restore both character mesh visibility flags')
local afterExit=moves;poll();assert(moves==afterExit,'Exit restoration must not repeat every update')
assert(loadoutEnabled,'On-foot follow must enable loadout')
assert(nativeRotation.Yaw==controlRotation.Yaw and nativeRotation.Pitch==controlRotation.Pitch,'Native player camera and control rotation must match')
assert(FoxholeNativeCamera==camera)
local state=FoxholeNativeCameraState;state.trueNative=true;state.mode='native';state.nativeOrbitAllowed=nil
local inputs=cameraInputCalls;local changes=orbitPermissionCalls or 0
for i=1,120 do poll() end
assert(cameraInputCalls==inputs,'Native follow must not poll the old window/input bridge')
assert(orbitPermissionCalls==changes+1,'Unchanged native orbit permissions must not cross the native bridge each tick')
pc.BuildGhost={IsValid=function()return true end,bHidden=false};poll()
assert(orbitPermissionCalls==changes+2,'Building must still disable native orbit immediately')
pc.BuildGhost=nil;FoxholeStructureUpgrades=nil
character.CurrentVehicle=vehicle;FoxholeVehicleEntry=occupiedEntry;pc.Pawn=vehicle
vehicle.IsA=function(_,class)return class=='/Script/War.AirVehicle'or class=='/Script/War.SimVehicle'end
vehicle.CameraRigComponent={TargetArmLength=2000}
playerCameraApi.enableAircraft=function(w,c,v,who)assert(w==world and c==pc and v==vehicle and who==character);nativePlane=true;return true end
camera.vehicle(world,pc,character);assert(nativePlane and state.trueNative,'Aircraft must select its native camera path')
local writes=moves;vehicleWheelUnits=120;poll();assert(vehicle.CameraRigComponent.TargetArmLength<2000 and moves==writes,'Ctrl wheel adjusts the native arm without moving the fallback camera')


""")
print('PASS: vehicle follow/orbit; aircraft plain wheel preserves zoom, Ctrl+wheel zooms; seated free camera; on-foot restoration; player-only camera helper guard')
