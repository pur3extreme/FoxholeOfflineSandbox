-- Keep the existing native tracking calculation/speed; feed its current angle
-- into the stock cannon animation on the native animation update thread.
local d=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local function valid(o)return o and o:IsValid()end
return function(api)
 api.animations=api.animations or {}
 local prepare=assert(package.loadlib(d..'foxhole-bunker-ai-animation-v2-r3.dll','prepare_aim'))
 local register=assert(package.loadlib(d..'foxhole-bunker-ai-animation-v2-r3.dll','register_animation'))
 local unregister=assert(package.loadlib(d..'foxhole-bunker-ai-animation-v2-r3.dll','unregister_animation'))
 function api.prepareAim(row,world)
  if row.aimInitialized then return end
  local status=prepare(row.object:GetAddress(),world:GetAddress(),row.actor:GetAddress())
  assert(status>=0,'Native cannon interpolation unavailable: '..tostring(status))
  for _,ref in ipairs(row.actor:K2_GetComponentsByClass(StaticFindObject('/Script/Engine.SkeletalMeshComponent')))do
   local anim=ref:get():GetAnimInstance()
   if valid(anim)and anim:IsA('/Script/War.GunTurretAnimInstance')then
    local result=register(row.object:GetAddress(),world:GetAddress(),row.actor:GetAddress(),anim:GetAddress())
    assert(result>=0,'Native cannon animation bridge unavailable: '..tostring(result))
    api.animations[anim:GetAddress()]={object=anim,owner=row.actor:GetAddress()}
   end
  end
  row.aimInitialized=true
 end
 function api.releaseAnimations(owner)
  local address=owner and owner:GetAddress()
  for id,row in pairs(api.animations)do if not address or row.owner==address then
   unregister(id,valid(row.object)and 1 or 0);api.animations[id]=nil
  end end
 end
end
