from pathlib import Path
from lupa import LuaRuntime
r=Path(__file__).resolve().parents[1]
l=LuaRuntime()
l.execute("""
FoxholeHotkeys={
 bind=function(_,key,mods,cb) RegisterKeyBind(key,mods,cb) end,
 down=function(name) return name=='CameraLook' and holdingAim==true end
}
""")
l.globals().entry=l.execute((r/'Mods/FoxholeOfflineExplorer/Scripts/vehicle-entry.lua').read_text(),name='@'+(r/'Mods/FoxholeOfflineExplorer/Scripts/vehicle-entry.lua').as_posix())
l.execute("""
local function valid() return true end
local function address(n) return function() return n end end
world={IsValid=valid,GetAddress=address(1),AuthorityGameMode={IsValid=valid,IsA=valid}}
vehicle={IsValid=valid,GetAddress=address(3),GetFullName=function() return 'Mech' end,IsA=function(_,class)return class~='/Script/War.AirVehicle' end,HasAuthority=valid}
pawn={IsValid=valid,IsA=valid,GetAddress=address(4)}
local body={IsValid=valid,bHiddenInGame=false,visible=true}
local accessory={IsValid=valid,bHiddenInGame=false,visible=false}
FName=function(name) return name end
local function makeMaterial(initial)
 local scalar={ParameterInfo={Name={ToString=function() return 'Opacity' end}},ParameterValue=initial}
 local material={IsValid=valid,IsA=valid,scalar=scalar}
 material.ScalarParameterValues={ForEach=function(_,cb) cb(0,{get=function() return scalar end}) end}
 material.SetScalarParameterValue=function(_,name,value) assert(name=='Opacity');scalar.ParameterValue=value end
 return material
end
body.material=makeMaterial(0.8)
accessory.material=makeMaterial(-1)
for _,mesh in ipairs({body,accessory}) do
 mesh.GetNumMaterials=function() return 1 end
 mesh.GetMaterial=function(self) return self.material end
 mesh.IsVisible=function(self) return self.visible end
 mesh.SetVisibility=function(self,value) self.visible=value end
 mesh.SetHiddenInGame=function(self,value) self.bHiddenInGame=value end
end
StaticFindObject=function() return {} end
pawn.K2_GetComponentsByClass=function()
 return {{get=function() return body end},{get=function() return accessory end}}
end
pc={IsValid=valid,GetAddress=address(2),IsLocalController=valid,HasAuthority=valid,Role=3,Pawn=pawn,ResetIgnoreMoveInput=function() unlocked=true end,ResetIgnoreLookInput=function() end}
FoxholeVehiclePlacement={spawned={[3]={actor=vehicle,world=world}}}
ModifierKey={CONTROL=1};bindings={};FoxholeGameThreadRuntime={frames=1,bindings={}}
RegisterKeyBind=function(key,mods,cb) if not cb then cb=mods else assert(mods[1]==1) end;bindings[key]=cb;table.insert(FoxholeGameThreadRuntime.bindings,{key=key,callback=cb}) end
ExecuteInGameThread=function(cb) cb() end
timers={};LoopAsync=function(_,fn) timers[#timers+1]=fn end
package.loadlib=function(_,name) if name=='explorer_release_aim' then return function() aimReleases=(aimReleases or 0)+1;return 1 end end
 if name=='explorer_key_down' then return function() return holdingAim and 1 or 0 end end
 assert(name=='vehicle_seat');return function(w,p,v,ch,seat,mode)
 assert(w==1 and p==2 and v==3 and ch==4)
 nativeCalls=(nativeCalls or 0)+1
 if reject then return -15 end
 if mode==2 then pawn.CurrentVehicle=nil;pc.Pawn=pawn else pawn.CurrentVehicle=vehicle;pc.Pawn=vehicle end;if mode==0 then body.visible=false;body.bHiddenInGame=true;accessory.bHiddenInGame=true;body.material=makeMaterial(-1) end;lastSeat=seat;lastMode=mode;return seat
end end
dofile=function(path)
 if path:match('aircraft%-controls.lua$') or path:match('aircraft%-weapons.lua$') then return {prepare=function() end} end
 if path:match('vehicle%-setup.lua$') then return {prepare=function() prepared=(prepared or 0)+1 end} end
 if path:match('vehicle%-weapons.lua$') then return {install=function() weaponsInstalled=true end} end
 if path:match('ship%-engine%-controls.lua$') then return {install=function() end} end
 error('Unexpected module '..path)
end
FoxholeNativeCamera={vehicle=function(w,p,c) assert(w==world and p==pc and c==pawn);nativeCamera=true end,onFoot=function() footCamera=true;entry.restoreMeshVisibility(pawn) end}
entry.enter(world,pc,vehicle,function() end);assert(nativeCamera);assert(prepared==1 and weaponsInstalled);assert(unlocked and lastSeat==0 and lastMode==0)
bindings[0x51]();assert(pawn.CurrentVehicle==vehicle and lastMode==0,'Entry press must not immediately exit')
FoxholeGameThreadRuntime.frames=2
bindings[0x32]();assert(lastSeat==1 and lastMode==1)
bindings[0x51]();assert(pawn.CurrentVehicle==nil and lastMode==2 and footCamera)
assert(body.visible and not body.bHiddenInGame,'Restore body visibility after exit')
assert(not accessory.visible and not accessory.bHiddenInGame,'Restore hidden accessory without showing it')
assert(body.material.scalar.ParameterValue==0.8,'Restore the on-foot opacity even if the seat replaced the material')
assert(accessory.material.scalar.ParameterValue==-1,'Preserve the original negative opacity on hidden gear')
assert(aimReleases==1,'Exit must release stale on-foot aim immediately')
assert(timers[#timers]());assert(aimReleases==2,'A delayed pass must catch late seat callbacks')
holdingAim=true;entry.releaseExitAim(world,pc,pawn);local prior=aimReleases
assert(not timers[#timers]());assert(aimReleases==prior,'Never cancel a physically held aim input')
holdingAim=false;assert(timers[#timers]());assert(aimReleases==prior+1)
entry.releaseExitAim(world,pc,pawn);local retry=timers[#timers];pawn.CurrentVehicle=vehicle;prior=aimReleases
assert(retry() and aimReleases==prior,'Stop exit cleanup when a seat is occupied again')
pawn.CurrentVehicle=nil
local before=nativeCalls;bindings[0x32]();assert(nativeCalls==before)
world.NetDriver={IsValid=valid};assert(not pcall(entry.enter,world,pc,vehicle,function() end));assert(nativeCalls==before)
world.NetDriver=nil;reject=true;assert(not pcall(entry.enter,world,pc,vehicle,function() end))
assert(entry.bindsInstalled)
-- Camera failure must not prevent controls being installed for a committed seat.
reject=false;entry.bindsInstalled=false
FoxholeNativeCamera.vehicle=function() error('camera initialization failed') end
assert(pcall(entry.enter,world,pc,vehicle,function() end))
assert(entry.bindsInstalled and bindings[0x51] and bindings[0x32])
local beforeResume=nativeCalls
entry.resume(world,pc,vehicle,pawn,function() end,false)
assert(nativeCalls==beforeResume,'Recovering controls must not try to enter an occupied seat again')
vehicle.IsA=function(_,class) return class=='/Script/War.SimVehicle' or class:find('BPMediumTank2IndirectW',1,true)~=nil end
vehicle.CommanderIndex=2
local rack={IsValid=valid,MountCodeName={ToString=function() return 'MediumTank2IndirectWRackGunner' end}}
vehicle.SeatComponents={[3]=rack,GetArrayNum=function() return 3 end}
vehicle.OnRep_IsCommanderHatchOpen=function(self) rack.bIsExposed=self.bIsCommanderHatchOpen end
local aim={IsValid=valid,GetAddress=address(12),bHiddenInGame=false,SetHiddenInGame=body.SetHiddenInGame,
 IsVisible=function() return false end,GetNumMaterials=function() return 0 end}
body.GetAddress=address(10);accessory.GetAddress=address(11)
pawn.GrenadeAimMesh=aim
pawn.MountComponent={IsValid=valid,IsA=valid,bShowAimMesh=true}
pawn.K2_GetComponentsByClass=function()
 return {{get=function() return body end},{get=function() return accessory end},{get=function() return aim end}}
end
body.bHiddenInGame=false
rack.Character=pawn
entry.syncThornfallHatch()
assert(body.bHiddenInGame and not aim.bHiddenInGame and pawn.MountComponent.bShowAimMesh and not rack.bIsExposed,'The rack gunner starts inside with the aim mesh enabled')
bindings[0x46]();assert(not body.bHiddenInGame and aim.bHiddenInGame and not pawn.MountComponent.bShowAimMesh and rack.bIsExposed)
bindings[0x46]();assert(body.bHiddenInGame and not aim.bHiddenInGame and pawn.MountComponent.bShowAimMesh and not rack.bIsExposed)
rack.Character=nil
bindings[0x32]();assert(not body.bHiddenInGame and accessory.bHiddenInGame,'Changing seats restores original rider visibility')
bindings[0x46]();assert(not rack.bIsExposed,'F outside the rack seat must do nothing')
rack.Character=pawn;bindings[0x33]();assert(body.bHiddenInGame and not rack.bIsExposed)
FoxholeGameThreadRuntime.frames=FoxholeGameThreadRuntime.frames+1
bindings[0x51]();assert(not body.bHiddenInGame and not aim.bHiddenInGame,'Exiting with the hatch closed restores visibility')
rack.Character=nil
entry.enter(world,pc,vehicle,function() end,2)
assert(lastMode==3 and lastSeat==2,'A menu selection enters the exact requested seat from outside')
""")
print('PASS: verified local bridge, driver seat, Ctrl+number switching, on-foot/network refusal and native failure propagation')

