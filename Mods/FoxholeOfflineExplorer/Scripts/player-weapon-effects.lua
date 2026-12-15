local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local function valid(o) return o and o:IsValid() end
local function address(o) return valid(o) and o:GetAddress() or 0 end
local native=assert(package.loadlib(directory..'foxhole-vehicle-v42-r5.dll','explorer_hand_weapon_fx'))
return function(world,pc,pawn,component)
 local mesh=component.SkeletalMesh
 if not valid(mesh) or not mesh:IsA('/Script/Engine.SceneComponent') then mesh=pawn.EquippedItemMesh end
 assert(valid(mesh),'Weapon muzzle mesh unavailable')
 -- Native fire updates the hit record; invoke its replication notification locally
 -- for impact effects, then the native fire factory for barrel FX/sound/tracer.
 local hitscan=component:IsA('/Script/War.HitScanWeaponComponent')
 if hitscan then component:OnRep_SimulatedHitNotify() end
 local result=native(world:GetAddress(),pc:GetAddress(),component:GetAddress(),mesh:GetAddress(),
  component.MuzzleSocketName:GetComparisonIndex(),hitscan and address(component.WeaponFireFXClass) or 0,
  address(component.MuzzleFlashPS),0,
  hitscan and StaticFindObject('/Script/War.HitScanWeaponComponent'):GetAddress() or 0)
 assert(result==1,'Native handheld effects unavailable: '..tostring(result))
end
