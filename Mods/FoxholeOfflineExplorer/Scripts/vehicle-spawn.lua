-- Finish native vehicle construction before fuel, movement, ammo or entry setup.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local api={}
local roofMeshes={
 BPAircraftParatrooperW_C={AircraftParatrooperWUpper=true,AircraftParatrooperWLower=true},
 BPAircraftParatrooperC_C={SK_AircraftParatrooperCRoof=true,SK_AircraftParatrooperCBody=true},
 BPAircraftBomberW_C={SK_AircraftBomberWLower=true,SK_AircraftBomberW_Fuselage_Roof_01=true,
  SK_AircraftBomberW_Fuselage_Roof_02=true,SK_AircraftBomberW_Fuselage_Roof_03=true},
}
-- Standalone OnRep_Tier does not repaint, so drive the vehicle materials' own Tier2/Tier3 camo switches.
function api.applyTierPaint(actor,vet)
 -- Tier 3 builds on the Tier 2 camo layer, so Vet 2 needs both switches on.
 local wanted={Tier2=vet>=1 and 1 or 0,Tier3=vet>=2 and 1 or 0}
 local meshClass=StaticFindObject('/Script/Engine.MeshComponent');local painted=0
 for _,ref in ipairs(actor:K2_GetComponentsByClass(meshClass)) do
  local c=ref:get()
  if c and c:IsValid() then
   for slot=0,c:GetNumMaterials()-1 do
    local m=c:GetMaterial(slot);local tiered=false
    if m and m:IsValid() then pcall(function() m.ScalarParameterValues:ForEach(function(_,v)
     local name=v:get().ParameterInfo.Name:ToString();if wanted[name] then tiered=true end end) end) end
    if tiered then
     local mid=m:IsA('/Script/Engine.MaterialInstanceDynamic') and m or c:CreateDynamicMaterialInstance(slot,m,FName('None'))
     if mid and mid:IsValid() then
      for name,value in pairs(wanted) do mid:SetScalarParameterValue(FName(name),value) end
      painted=painted+1
     end
    end
   end
  end
 end
 return painted
end
function api.spawn(world,pc,cls,point,rotation,log,vet)
 local game=dofile(directory..'game-thread-context.lua')().call
 local defer=assert(package.loadlib(directory..'foxhole-placement-v10-r4.dll','spawn_deferred'))
 local finish=assert(package.loadlib(directory..'foxhole-world-v20-r4.dll','finish_connector'))
 local address=defer(world:GetAddress(),cls:GetAddress(),point.X,point.Y,point.Z,rotation.Pitch,rotation.Yaw,rotation.Roll,0)
 assert(address and address~=0,'Vehicle deferred spawn failed')
 local actor
 for _,o in ipairs(FindAllOf('SimVehicle') or {}) do if o:GetAddress()==address then actor=o;break end end
 assert(actor and actor:IsValid(),'Vehicle wrapper unavailable')
 local ok,err=pcall(function()
  local className=actor:GetFullName():match('^(%S+)')
  local roofs=roofMeshes[className]
  if roofs and log then log(className..': finishing native construction') end
  if type(actor.TeamId)=='number' then actor.TeamId=pc.Pawn.TeamId end
  -- Raise the tier before construction finishes so BeginPlay applies its camouflage and resistances.
  local base=vet and vet>0 and type(actor.Tier)=='number' and cls:GetCDO().Tier
  if type(base)=='number' then actor.Tier=base+vet end
  assert(game(finish,address,point.X,point.Y,point.Z,rotation.Pitch,rotation.Yaw,rotation.Roll)==1,'Vehicle construction failed')
  assert(actor.RootComponent and actor.RootComponent:IsValid(),'Vehicle construction left no root component')
  if type(base)=='number' then
   pcall(function()actor:OnRep_Tier()end)
   local ok,painted=pcall(api.applyTierPaint,actor,vet)
   if log then log('Vet '..vet..': tier '..tostring(actor.Tier)..', camo on '..(ok and tostring(painted) or ('error '..tostring(painted)))..' material slots') end
  end
  if actor:IsA('/Script/War.AirVehicle') then
   if roofs and log then log(className..': initializing modular aircraft parts') end
   dofile(directory..'aircraft-parts.lua').prepare(actor,roofs and log or nil,roofs~=nil)
  end
  if roofs then
   local count=0
   local meshClass=StaticFindObject('/Script/Engine.SkeletalMeshComponent')
   for _,ref in ipairs(actor:K2_GetComponentsByClass(meshClass)) do
    local mesh=ref:get()
    if mesh and mesh:IsValid() and mesh.SkeletalMesh and mesh.SkeletalMesh:IsValid() then
     local name=mesh.SkeletalMesh:GetFName():ToString()
     if roofs[name] then
      mesh:SetHiddenInGame(false,false)
      mesh:SetVisibility(true,false)
      count=count+1
     end
    end
   end
   if log then log(className..': enabled '..count..' hull mesh components') end
  end
 end)
 if not ok then actor:K2_DestroyActor();error(err) end
 return actor
end
return api

