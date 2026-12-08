from pathlib import Path
from lupa import LuaRuntime
root=Path(__file__).resolve().parents[1]
script=root/'Mods/FoxholeOfflineExplorer/Scripts/vehicle-weapons.lua'
lua=LuaRuntime(unpack_returned_tuples=True)
lua.execute("FoxholeHotkeys={bind=function(_,key,callback) RegisterKeyBind(key,callback) end,down=function(action) return (action=='CameraLook' and holdingAim==true) or (action=='Fire' and holdingFire==true) end}")
lua.globals().guns=lua.execute(script.read_text(),name='@'+script.as_posix())
lua.execute(r'''
local function obj(n) return {IsValid=function() return true end,GetAddress=function() return n end} end
local function name(s) return {ToString=function() return s end,GetComparisonIndex=function() return 7 end} end
local world=obj(1);world.AuthorityGameMode=obj(5);world.AuthorityGameMode.IsA=function() return true end
local pc=obj(2);pc.IsLocalController=function() return true end;pc.HasAuthority=function() return true end
local vehicle=obj(3);vehicle.K2_GetActorLocation=function() return {X=0,Y=0,Z=0} end
local character=obj(4);character.CurrentVehicle=vehicle;character.TeamId=1
local mount=obj(6);mount.bIsEquipped=true;mount.GetOwner=function() return character end
mount.IsA=function(_,class) return class=='/Script/War.HitScanMountComponent' end
mount.AmmoName=name('MGAmmo');mount.Ammo=0;mount.FiringRate=0.25;mount.bIsAutomaticFire=true
mount.SimulatedHitNotify={};mount.OnRep_SimulatedHitNotify=function() effects=(effects or 0)+1 end
guns.effects={muzzle=function(e,m) assert(m==mount);tracers=(tracers or 0)+1 end}
character.MountComponent=mount
local pickup=obj(8)
local reserve={CodeName=name('MGAmmo'),StackSize=3,HolderId=10,PickupCDO=pickup}
vehicle.ItemHolderItems={reserve,GetArrayNum=function() return 1 end}
vehicle.OnRep_ItemHolderItems=function() notifications=(notifications or 0)+1 end
FoxholeVehicleEntry={world=world,pc=pc,vehicle=vehicle,character=character,log=function() end}
local time=0
StaticFindObject=function(path)
 if path:find('GameplayStatics',1,true) then local o=obj(9);o.GetTimeSeconds=function() return time end;return o end
 return obj(10)
end
FindFirstOf=function() return nil end
ForEachUObject=function(cb) local o=obj(11);o.IsA=function() return true end;o.GetFullName=function() return 'BPAmmoDynamicData.BPAmmoDynamicData' end;cb(o) end
local delays={};LoopAsync=function(ms,cb) delays[#delays+1]={ms=ms,cb=cb} end
ExecuteInGameThread=function(cb) cb() end
local bindings={};RegisterKeyBind=function(k,cb) bindings[k]=cb end
FName=function(s) return s end
pc.IsInputKeyDown=function() return false end
package.loadlib=function(_,symbol)
 if symbol=='vehicle_prepare_gunner_aim' then return function(w,p,v,c,m)
  assert(w==1 and p==2 and v==3 and c==4 and m==6);aimCalls=(aimCalls or 0)+1;return 1
 end end
 assert(symbol=='weapon_impact');return function() impacts=(impacts or 0)+1;return 1 end
end
guns.nativeMagazineV58=function(w,p,v,c,m,mode,code)
 assert(w==1 and p==2 and v==3 and c==4 and m==6 and code==7)
 local before=mount.Ammo
 if mode==1 then mount.Ammo=math.min(50,before+50) end
 if mode==2 then mount.Ammo=before-1 end
 return 1,before,mount.Ammo,50,0,2,3500
end
guns.cursor=function() return 1,1000,0,0,0,0,1 end
-- No timer exists at install/idle; seat controls are lazy.
guns.install();assert(#delays==0);guns.install();assert(#delays==0)
bindings[2]();assert(aimCalls==1 and #delays==0)
character.CurrentVehicle=nil;bindings[2]();assert(aimCalls==1);character.CurrentVehicle=vehicle
assert(not guns.fire()) -- Empty magazine.
assert(guns.reload());assert(not guns.reload());assert(reserve.StackSize==3)
assert(delays[1].ms==2000);delays[1].cb()
assert(mount.Ammo==50 and reserve.StackSize==2 and notifications==1)
assert(not guns.reload()) -- Full magazine never consumes a reserve.
assert(guns.fire());assert(mount.Ammo==49 and effects==1 and tracers==1 and impacts==1)
assert(not guns.fire());assert(mount.Ammo==49) -- Native cadence enforced.
time=0.3;assert(guns.fire());assert(mount.Ammo==48)
assert(guns.reload());character.CurrentVehicle=nil;delays[#delays].cb()
assert(mount.Ammo==48 and reserve.StackSize==2) -- Exit cancels reload.
character.CurrentVehicle=vehicle
assert(guns.reload());reserve.HolderId=99;delays[#delays].cb()
assert(mount.Ammo==48 and reserve.StackSize==2) -- Replaced inventory slot cannot be consumed.
reserve.HolderId=10;world.NetDriver=obj(20)
assert(not guns.reload() and not guns.fire());world.NetDriver=nil
reserve.StackSize=0;assert(not guns.reload())
-- A held button creates one bounded release poll; release stops it.
time=1;bindings[1]();local n=#delays;bindings[1]();assert(#delays==n)
assert(delays[n].cb());assert(not guns.fireHeld)
mount.IsA=function(_,class) return class=='/Script/War.ProjectileGunnerMountComponent' end
mount.Ammo=0;reserve.StackSize=1
assert(guns.reload(),'Projectile mount must accept reload')
delays[#delays].cb()
assert(mount.Ammo==50 and reserve.StackSize==0,'Projectile reload must use the native magazine and consume reserve')
assert(not guns.fire(),'Other projectile ammo must not enter the rocket adapter')
mount.AmmoName=name('RpgAmmo')
guns.rocketMuzzle=function() return 1,10,20,30 end
dofile=function(path)
 assert(path:find('player-projectiles.lua',1,true))
 return {launchVehicleRocket=function(_,weapon,origin,point,code,commit)
  assert(weapon==mount and origin.X==10 and point.X==1000 and code:ToString()==mount.AmmoName:ToString())
  assert(commit());return true
 end}
end
time=2;local oldEffects=effects;assert(guns.fire() and mount.Ammo==49 and effects==oldEffects)
mount.AmmoName=name('ATRPGIndirectAmmo');time=3
assert(not guns.fire(),'ARC ammo requires the Thornfall rack seat')
FoxholeVehicleEntry.thornfallHatch={}
assert(guns.fire() and mount.Ammo==48,'The inside rack gunner can launch ARC/RPG ammunition')
local singleRoundLoader=guns.nativeMagazineV58
guns.nativeMagazineV58=function(w,p,v,c,m,mode,code)
 if mode~=1 then return singleRoundLoader(w,p,v,c,m,mode,code) end
 local before=mount.Ammo
 mount.Ammo=math.min(50,before+1)
 return 1,before,mount.Ammo,50,0,2,3500
end
reserve.CodeName=mount.AmmoName;reserve.StackSize=1
local other={CodeName=mount.AmmoName,StackSize=4,HolderId=11,PickupCDO=pickup}
vehicle.ItemHolderItems[2]=other
vehicle.ItemHolderItems.GetArrayNum=function() return 2 end
local beforeNotifications=notifications
assert(guns.reload());delays[#delays].cb()
assert(mount.Ammo==50 and reserve.StackSize==0 and other.StackSize==3,'One reload fills the rack across reserve stacks')
assert(notifications==beforeNotifications+1,'Bulk reload refreshes the inventory once')
mount.Ammo=46
assert(guns.reload());delays[#delays].cb()
assert(mount.Ammo==49 and other.StackSize==0,'Bulk reload stops when matching ammo runs out')
vehicle.IsA=function(_,class) return class=='/Script/War.LargeShip' end
vehicle.K2_GetActorRotation=function() return {Yaw=10} end
character.K2_GetActorLocation=vehicle.K2_GetActorLocation
mount.IsA=function(_,class) return class=='/Script/War.ArtilleryGunnerMountComponent' end
mount.bCanRotate=true;mount.DamageDelay=5;mount.FireDelay=0
mount.AmmoName=name('HeavyArtilleryAmmo');mount.Ammo=2
pickup.IsA=function(_,class) return class=='/Script/War.ExplosiveAmmoPickup' end
pickup.ExplosionClass=obj(21);pickup.ShotSoundCue=obj(22)
mount.MuzzleFlashPS=obj(23);mount.CachedAmmoPickupCDO=pickup
guns.shipPrepareAim=guns.nativePrepareAim
guns.shipRay=function() return 1,0,0,100,1,0,-1 end
guns.shipTraverse=function(w,p,v,c,m,yaw,delta,data)
 assert(w==1 and p==2 and v==3 and c==4 and m==6 and yaw==-10 and math.abs(delta-.05)<.001 and data==10)
 traversed=true;return 1
end
holdingAim=true;assert(guns.prepareAim());local traverse=delays[#delays]
time=time+.05
assert(not traverse.cb() and traversed);holdingAim=false;assert(traverse.cb())
guns.shipMuzzle=function(w,p,v,c,m,flash,sound) assert(w==1 and p==2 and v==3 and c==4 and m==6 and flash==23 and sound==22);return 1 end
guns.effects.explosion=function(_,cls,point,normal) assert(cls==pickup.ExplosionClass and point.X==1000 and normal.Z==1);shipExplosion=true end
time=4;assert(guns.fire() and mount.Ammo==1 and not shipExplosion)
local flight=delays[#delays];assert(flight.ms==5000 and flight.cb() and shipExplosion,'Ship shells use their native impact delay')
mount.IsA=function(_,class) return class=='/Script/War.HitScanMountComponent' or class=='/Script/War.FlameMountComponent' end
mount.AmmoName=name('FlameAmmo');mount.Ammo=3
guns.flameFx=function(w,p,v,c,m,mode,x,y,z)
 assert(w==1 and p==2 and c==4 and m==6)
 if mode==0 then assert(v==0);flameStops=(flameStops or 0)+1
 else assert(v==3 and mode==2 and x==1000 and y==0 and z==0);flameUpdates=(flameUpdates or 0)+1 end
 return 1
end
holdingFire=true;time=5;assert(guns.fire() and flameUpdates==1)
local flameTimer=delays[#delays];local timerCount=#delays
time=5.3;assert(guns.fire() and flameUpdates==2 and #delays==timerCount and not flameTimer.cb())
holdingFire=false;assert(flameTimer.cb() and flameStops==1 and not guns.flameStream)
character.MountComponent=nil;assert(not guns.fire())
''')
print('PASS: native clip/reserve accounting, delayed reload, cadence, stale slot/seat/network guards and bounded held-fire input')
