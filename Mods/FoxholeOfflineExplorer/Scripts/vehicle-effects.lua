-- Native weapon assets/factories and native barrel transforms, scoped offline.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local api=_G.FoxholeVehicleEffects or {}
_G.FoxholeVehicleEffects=api
local function valid(o) return o and o:IsValid() end
local function address(o) return valid(o) and o:GetAddress() or 0 end
function api.muzzle(e,m,pickup)
 if not api.nativeMuzzle then api.nativeMuzzle=assert(package.loadlib(directory..'foxhole-vehicle-v16-r3.dll','weapon_muzzle_fx')) end
 local sound=m.ShotSoundCue
 if valid(pickup) and pickup:IsA('/Script/War.ExplosiveAmmoPickup') and valid(pickup.ShotSoundCue) then sound=pickup.ShotSoundCue end
 local tracer
 if m:IsA('/Script/War.HitScanMountComponent') then tracer=m.WeaponFireFXClass end
 local status,component,barrel,x,y,z=api.nativeMuzzle(e.world:GetAddress(),e.pc:GetAddress(),e.vehicle:GetAddress(),
  e.character:GetAddress(),m:GetAddress(),address(m.MuzzleFlashPS),address(sound),address(tracer))
 assert(status and status>=0,'Native muzzle effects rejected: '..tostring(status))
 api.lastMuzzle={component=component,barrel=barrel,x=x,y=y,z=z,template=m.MuzzleFlashPS}
 return component
end
function api.explosion(e,cls,point,normal)
 local actor=e.world:SpawnActor(cls,point,{Pitch=0,Yaw=0,Roll=0})
 assert(valid(actor),'Shell effect spawn failed')
 actor:SetActorScale3D({X=1,Y=1,Z=1})
 actor.Instigator=e.character
 local component
 if actor:IsA('/Script/War.WarExplosionEffect') then
  if not api.nativeExplosion then api.nativeExplosion=assert(package.loadlib(directory..'foxhole-vehicle-v16-r3.dll','weapon_explosion_fx')) end
  normal=normal or {X=0,Y=0,Z=1}
  local system=StaticFindObject('/Script/Engine.Default__KismetSystemLibrary')
  local status
  status,component=api.nativeExplosion(e.world:GetAddress(),e.pc:GetAddress(),e.vehicle:GetAddress(),e.character:GetAddress(),
   actor:GetAddress(),system:GetAddress(),point.X,point.Y,point.Z,normal.X,normal.Y,normal.Z)
  if status==-12 then
   -- Shrapnel explosions (the AA rocket's airburst) override the effect function;
   -- the tank AA DLL accepts that override.
   if not api.shrapnelExplosion then api.shrapnelExplosion=assert(package.loadlib(directory..'foxhole-tank-aa-mode-v4-r3.dll','tank_aa_burst')) end
   status=api.shrapnelExplosion(actor:GetAddress(),point.X,point.Y,point.Z)
  end
  assert(status==1,'Native explosion effects rejected: '..tostring(status))
 end
 api.lastExplosion={actor=actor,component=component}
 return actor
end
return api
