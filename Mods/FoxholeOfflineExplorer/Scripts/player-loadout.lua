-- Standalone follow-camera loadout; native weapon input remains responsible for firing.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local hotkeys=dofile(directory..'hotkeys.lua')
local api=_G.FoxholePlayerLoadout or {saved={},cache={}}
_G.FoxholePlayerLoadout=api
local function valid(o) return o and o:IsValid() end
local weapons={
 'BPWorkHammerPickup','BPSMGWPickup','BPRpgWPickup',
 'BPATRifleAutomaticWPickup','BPSniperRifleWPickup','BPExplosiveLightCPickup',
 'BPGrenadeWPickup','BPStickyBombPickup','BPBinocularsPickup'
}
local function context(forBuild)
 if (_G.FoxholeVehiclePreview or {}).active or (_G.FoxholeVehicleBrowser or {}).active or (_G.FoxholePlannerPreview or {}).active then return end
 local world,pc=api.world,api.pc
 if (not api.enabled and not forBuild) or not valid(world) or valid(world.NetDriver) or not valid(world.AuthorityGameMode)
  or not world.AuthorityGameMode:IsA('/Script/War.SimGameMode') or not valid(pc)
  or not pc:IsLocalController() or not pc:HasAuthority() then return end
 local pawn=pc.Pawn
 if not valid(pawn) or not pawn:IsA('/Script/War.PlayerCharacter') or valid(pawn.CurrentVehicle) then return end
 local upgrades=_G.FoxholeStructureUpgrades or {}
 local map=_G.FoxholeMapTeleport
 if (upgrades.buildMenuOpen and not forBuild) or upgrades.screen==33 or (map and map.isOpen and map.isOpen(pc))
  or (_G.FoxholeBuildingSaves or {}).busy then return end
 return world,pc,pawn
end
local deployMontagePath='/Game/Animation/Character/Carrying_Items/LDI_LargeDeployableItems/LDI_deploying.LDI_deploying'
local function finishDeployment(token)
 if token and token.locked then
  token.locked=false
  if valid(token.pc) then token.pc:SetIgnoreMoveInput(false) end
  if valid(token.pawn) and valid(token.montage) then token.pawn:StopAnimMontage(token.montage) end
 end
end
function api.cancelDeployment()
 local token=api.deployment;api.deployment=nil
 finishDeployment(token)
end
function api.equip(number,forBuild)
 local world,pc,pawn=context(forBuild);if not world then return false end
 local ghost=pc.BuildGhost;if valid(ghost) and not ghost.bHidden then return false end
 if not _G.FoxholeEquipGuardRegistered then dofile(directory..'equip-guard.lua');_G.FoxholeEquipGuardRegistered=true end
 api.cancelDeployment()
 local asset=weapons[number];assert(asset,'Unknown loadout slot')
 local class=LoadAsset('/Game/Blueprints/ItemPickups/'..asset..'.'..asset..'_C')
 assert(valid(class),'Weapon pickup unavailable: '..asset)
 local cdo=class:GetCDO();assert(valid(cdo.ItemComponentClass),'Weapon component unavailable')
 local slot=cdo.EquipmentSlot+1
 local items=pawn.EquipmentItemHolderItems;assert(slot>=1 and slot<=items:GetArrayNum(),'Weapon slot unavailable')
 if api.pawn~=pawn:GetAddress() or api.componentRevision~=3 then api.cache={};api.pawn=pawn:GetAddress();api.componentRevision=3 end
 local component=api.cache[number]
 local created=false
 if not valid(component) then
  component=StaticConstructObject(cdo.ItemComponentClass,pawn,0,0,0,nil,false,false,nil)
  created=true
  assert(valid(component),'Weapon component construction failed');api.cache[number]=component
 end
 -- Unequip the previous held component, including a large-slot Hydra.
 for i=1,items:GetArrayNum() do
  local previous=items[i].ItemComponent
  if valid(previous) and previous.bIsEquipped then
   previous.bIsEquipped=false;previous:OnRep_IsEquipped()
  end
 end
 local item=items[slot];local holder=pawn.EquipmentItemHolder
 item.CodeName=cdo.CodeName;item.StackSize=1;item.PickupCDO=cdo;item.ItemComponent=component
 item.HolderId=math.max(1,holder.NextHolderId);holder.NextHolderId=item.HolderId+1
 pawn:OnRep_EquipmentItemHolderItems()
 local prepare=assert(package.loadlib(directory..'foxhole-vehicle-v40-r4.dll','explorer_prepare_hand_weapon'))
 assert(prepare(world:GetAddress(),pc:GetAddress(),component:GetAddress(),created and 1 or 0)>=0,'Weapon activity initialization unavailable')
 if number==1 then component.bCanBuild=true end
 if number==5 then component.bRequiresCoverOrLowStanceToInvoke=false end
 component.bIsEquipped=false
 pawn:ClientSyncActivityStateSequence(0,0)
 local equipNative=assert(package.loadlib(directory..'foxhole-vehicle-v40-r4.dll','explorer_equip_hand_weapon'))
 assert(equipNative(world:GetAddress(),pc:GetAddress(),slot-1)>=0,'Native equipment selection unavailable')
 component:OnRep_IsEquipped();component:Activate(true)
 if number>=2 and number<=5 then
  local fill=assert(package.loadlib(directory..'foxhole-vehicle-v40-r4.dll','explorer_load_hand_weapon'))
  local ammo=component.CompatibleAmmoCodeName
  if component:IsA('/Script/War.MultiAmmoItemComponent') then
   assert(component.MultiAmmo.CompatibleAmmoNames:GetArrayNum()>0,'Weapon has no compatible ammunition')
   ammo=component.MultiAmmo.CompatibleAmmoNames[1]
   component.MultiAmmo.DesiredAmmoType=ammo
  end
  local amount=fill(world:GetAddress(),pc:GetAddress(),component:GetAddress(),ammo:GetComparisonIndex())
  assert(amount>0,'Native magazine load failed: '..tostring(amount))
  api.log('Equipped '..cdo.DisplayName:ToString()..' with '..amount..' rounds')
 else api.log('Equipped '..cdo.DisplayName:ToString()) end
 api.current=component;api.number=number;api.throwing=nil;api.consumed=nil;api.deployment=nil
 if number>=2 and number<=5 then dofile(directory..'player-weapon-audio.lua').watch(world,pc,pawn,component) end
 local scope=dofile(directory..'binoculars-scope.lua')
 if number==9 then scope.watch(pawn,component) else scope.stop() end
 local cutlerAim=dofile(directory..'cutler-aim.lua')
 if number==3 then cutlerAim.watch(pc,pawn,component) else cutlerAim.stop() end
 if not component.bIsEquipped then
  -- An active shooting/equipping montage can reject an immediate selection.
  -- Retry that selection briefly, cancelling when the player chooses another item.
  local attempts=0
  LoopAsync(400,function()
   local w,c,p=context(forBuild)
   if not w or api.current~=component or api.number~=number or p:GetAddress()~=pawn:GetAddress() then return true end
   attempts=attempts+1
   equipNative(w:GetAddress(),c:GetAddress(),slot-1)
   if component.bIsEquipped then component:OnRep_IsEquipped();return true end
   if attempts>=15 then api.log('Equipment selection is still blocked; press '..number..' to retry');return true end
   return false
  end)
 end
 return true
end
function api.equipHammerForBuild()
 local _,_,pawn=context(true)
 if not pawn then return false end
 local slots=pawn.EquipmentItemHolderItems
 local primary=slots:GetArrayNum()>0 and slots[1].ItemComponent
 if primary and valid(primary) and primary:IsA('/Script/War.HammerComponent') and primary.bIsEquipped then return true end
 return api.equip(1,true)
end
function api.release()
 -- Releasing fire throws grenades, but must not cancel a started Hydra deployment.
 local pending=api.throwing;api.throwing=nil
 if not pending then return end
 local world,pc,pawn=context()
 if not world or api.current~=pending.component or api.number~=pending.number then return end
 local success=dofile(directory..'player-projectiles.lua').launch(world,pc,pawn,pending.component,pending.number,api.log)
 if success then
  -- Replace only after the native grenade actor has actually been created.
  local item=pawn.EquipmentItemHolderItems[pending.slot]
  api.consumed=pending.component;api.cache[pending.number]=nil
  item.StackSize=0;pending.component.bIsEquipped=false;pending.component:OnRep_IsEquipped()
  item.ItemComponent=nil
  pawn:OnRep_EquipmentItemHolderItems()
  pending.component:K2_DestroyComponent(pawn)
  LoopAsync(750,function()
   if api.current==pending.component and api.number==pending.number and context() then api.equip(pending.number) end
   return true
  end)
 end
end
function api.fire()
 if api.deployment then return end
 local world,pc,pawn=context();if not world then return end
 local component=api.current
 if not valid(component) or component==api.consumed or not component.bIsEquipped or api.number==1 or api.number==9 then return end
 local ghost=pc.BuildGhost;if valid(ghost) and not ghost.bHidden then return end
 if api.number==7 or api.number==8 then
  if not api.deployed then
   api.deployed=true
   api.throwing={component=component,number=api.number,slot=3}
  end
  return
 end
 if api.number==3 or api.number==6 then
  if api.deployed then return end
  api.deployed=true
 end
 local invoke=assert(package.loadlib(directory..'foxhole-vehicle-v40-r4.dll','explorer_fire_hand_weapon'))
 local status,before,after=invoke(world:GetAddress(),pc:GetAddress(),component:GetAddress())
 if api.number==6 and status==0 then
  local current=component;local token={pc=pc,pawn=pawn};api.deployment=token
  local duration=math.max(0.1,component.DeployDuration)
  local ok,err=pcall(function()
   token.montage=StaticFindObject(deployMontagePath)
   assert(valid(token.montage),'Hydra deployment animation unavailable')
   local rate=token.montage:GetPlayLength()/duration
   pc:SetIgnoreMoveInput(true);token.locked=true
   pawn.CharacterMovement:StopMovementImmediately()
   assert(pawn:PlayAnimMontage(token.montage,rate,FName('None'))>0,'Hydra deployment animation did not start')
  end)
  if not ok then api.cancelDeployment();error(err) end
  LoopAsync(math.max(100,math.floor(component.DeployDuration*1000)),function()
   local w,c,p=context()
   if api.deployment~=token then return true end
   api.deployment=nil
   finishDeployment(token)
   if w and api.current==current and current.bIsEquipped then
    local placed=dofile(directory..'player-projectiles.lua').launch(w,c,p,current,6,api.log)
    api.log(placed and 'Hydra deployed; detonating in 5 seconds' or 'Hydra deployment could not find valid ground')
   end
   return true
  end)
 end
 if api.number==3 and status==0 and before and before>0 and after==before then
  dofile(directory..'player-projectiles.lua').launch(world,pc,pawn,component,3,api.log)
 end
 if before and after and after<before and component:IsA('/Script/War.HitScanWeaponComponent') then
  dofile(directory..'player-weapon-effects.lua')(world,pc,pawn,component)
 end
 return status,before,after
end
function api.follow(world,pc,enabled,log)
 if not enabled then
  api.cancelDeployment();dofile(directory..'binoculars-scope.lua').stop();dofile(directory..'cutler-aim.lua').stop()
 end
 api.world,api.pc,api.enabled,api.log=world,pc,enabled,log
 if enabled and valid(api.current) and api.number>=2 and api.number<=5 then
  dofile(directory..'player-weapon-audio.lua').watch(world,pc,pc.Pawn,api.current)
 end
 if enabled and valid(api.current) and api.number==9 and valid(pc.Pawn) then
  dofile(directory..'binoculars-scope.lua').watch(pc.Pawn,api.current)
 end
 if enabled and valid(api.current) and api.number==3 and valid(pc.Pawn) then
  dofile(directory..'cutler-aim.lua').watch(pc,pc.Pawn,api.current)
 end
 if api.bindingRevision~=3 then
  local runtime=_G.FoxholeGameThreadRuntime
  if runtime then
   for i=#runtime.bindings,1,-1 do
    local info=debug.getinfo(runtime.bindings[i].callback,'S')
    if info and info.source:find('player%-loadout.lua') then table.remove(runtime.bindings,i) end
   end
  end
  api.fireInstalled=false;api.installed=false;api.bindingRevision=3
 end
 if not api.fireInstalled then
  api.fireInstalled=true
  hotkeys.bind('Fire',0x01,function()
   if not context() or api.firing or api.number==9 then return end
   api.firing=true;api.deployed=false
   local ok,err=pcall(api.fire)
   if not ok then api.firing=false;api.log('Hand weapon fire failed: '..tostring(err));return end
   LoopAsync(16,function()
    local world,pc=context()
    if not world or not hotkeys.down('Fire') then api.firing=false;local ok,err=pcall(api.release);if not ok then api.log('Grenade throw failed: '..tostring(err)) end;return true end
    local ok,err=pcall(api.fire)
    if not ok then api.firing=false;api.log('Hand weapon fire failed: '..tostring(err));return true end
    return false
   end)
  end)
 end
 if not api.installed then
  api.installed=true
  for number=1,#weapons do
   hotkeys.bind('Weapon'..number,0x30+number,function()
    local ok,err=pcall(api.equip,number)
    if not ok then api.log('Loadout failed: '..tostring(err)) end
   end)
  end
 end
 -- Suspend conflicting native number-key equipment/emote actions only in this mode.
 local settings=StaticFindObject('/Script/Engine.Default__InputSettings')
 if not valid(settings) then return end
 local changed=false
 if enabled then
  settings.ActionMappings:ForEach(function(index,param)
   local mapping=param:get();local key=mapping.Key.KeyName:ToString()
   if not mapping.bCtrl and not mapping.bShift and not mapping.bAlt
    and (key=='One' or key=='Two' or key=='Three' or key=='Four' or key=='Five' or key=='Six' or key=='Seven' or key=='Eight' or key=='Nine')
    and not api.saved[index] then
    local name=mapping.ActionName:ToString();api.saved[index]=name
    mapping.ActionName=FName('Explorer Loadout '..name);changed=true
   end
  end)
 else
  for index,name in pairs(api.saved) do
   local mapping=settings.ActionMappings[index]
   if mapping and mapping.ActionName:ToString()=='Explorer Loadout '..name then mapping.ActionName=FName(name);changed=true end
  end
  api.saved={}
 end
 if changed then settings:ForceRebuildKeymaps() end
end
return api
