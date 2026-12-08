from pathlib import Path
from lupa import LuaRuntime
root=Path(__file__).resolve().parents[1]
lua=LuaRuntime()
lua.execute(r"""
local function obj(id) return {IsValid=function() return true end,GetAddress=function() return id end} end
FName=function(s) return {ToString=function() return s end,GetComparisonIndex=function() return 42 end} end
world=obj(1);world.AuthorityGameMode=obj(2);world.AuthorityGameMode.IsA=function() return true end
pc=obj(3);pc.IsLocalController=function() return true end;pc.HasAuthority=function() return true end
pawn=obj(4);pc.Pawn=pawn;pawn.IsA=function() return true end
items={};for i=1,8 do items[i]={} end;items.GetArrayNum=function() return 8 end
pawn.EquipmentItemHolderItems=items;pawn.EquipmentItemHolder={NextHolderId=1}
pawn.OnRep_EquipmentItemHolderItems=function() end;pawn.ClientSyncActivityStateSequence=function() end
timers={};LoopAsync=function(delay,cb) timers[delay]=cb;if delay==16 then fireTimer=cb end end
pc.SetIgnoreMoveInput=function(_,v) moveLocks=(moveLocks or 0)+(v and 1 or -1);assert(moveLocks>=0) end
pawn.CharacterMovement={StopMovementImmediately=function() stopped=true end}
pawn.PlayAnimMontage=function() animationPlaying=true;return 1.5 end
pawn.StopAnimMontage=function() animationPlaying=false end
pc.IsInputKeyDown=function() return fireHeld end
bindings={};RegisterKeyBind=function(k,fn) bindings[k]=fn end
local mapping={ActionName=FName('Equip Primary'),Key={KeyName=FName('One')}}
local seat={ActionName=FName('Switch to Seat 1'),Key={KeyName=FName('One')},bCtrl=true}
mappings={mapping,seat};mappings.ForEach=function(_,cb) for i=1,2 do cb(i,{get=function() return mappings[i] end}) end end
settings=obj(5);settings.ActionMappings=mappings;settings.ForceRebuildKeymaps=function() end
StaticFindObject=function(path) if path:find('LDI_deploying',1,true) then local m=obj(9);m.GetPlayLength=function()return 1.5 end;return m end;return settings end
FoxholeHotkeys={bind=function(_,key,cb) RegisterKeyBind(key,cb) end,down=function() return fireHeld end}
loads=0
LoadAsset=function(path)
 loads=loads+1;lastAsset=path
 local cdo={EquipmentSlot=path:find('ExplosiveLightC') and 7 or ((path:find('GrenadeWPickup') or path:find('StickyBombPickup')) and 2 or 0),ItemComponentClass=obj(6),CodeName=FName(path),DisplayName=FName(path)}
 local cls=obj(7);cls.GetCDO=function() return cdo end;return cls
end
StaticConstructObject=function()
 local c=obj(8);c.DeployDuration=1.5;local hammer=lastAsset:find('BPWorkHammerPickup',1,true);c.IsA=function(_,cls) return (hammer and cls=='/Script/War.HammerComponent') or (not hammer and cls=='/Script/War.HitScanWeaponComponent') end;c.CompatibleAmmoCodeName=FName('Ammo');c.OnRep_IsEquipped=function() end;c.K2_DestroyComponent=function() destroyed=(destroyed or 0)+1 end;c.Activate=function() end;return c
end
FoxholeEquipGuardRegistered=true
dofile=function(path)
 if path:find("hotkeys.lua",1,true) then return FoxholeHotkeys end
 if path:find('player%-weapon%-audio') then return {watch=function() end} end
 if path:find('binoculars%-scope') then return {watch=function(_,c) scopeWatched=c end,stop=function() scopeWatched=nil end} end
 if path:find('player%-projectiles') then return {launch=function() launches=(launches or 0)+1;return projectileSuccess end} end
 assert(path:find('player%-weapon%-effects'));return function() effects=(effects or 0)+1 end
end
package.loadlib=function(_,symbol)
 if symbol=='explorer_prepare_hand_weapon' then return function() return 1 end end
 if symbol=='explorer_fire_hand_weapon' then return function() fireCalls=(fireCalls or 0)+1;return 0,25,24 end end
 if symbol=='explorer_equip_hand_weapon' then return function(w,p,index) assert(w==1 and p==3);equippedIndex=index;items[index+1].ItemComponent.bIsEquipped=true;return 1 end end
 assert(symbol=='explorer_load_hand_weapon');return function(w,p,c,ammo) assert(w==1 and p==3 and c==8 and ammo==42);magazines=(magazines or 0)+1;return 25 end
end
""")
api=lua.execute((root/'Mods/FoxholeOfflineExplorer/Scripts/player-loadout.lua').read_text(),name='@'+(root/'Mods/FoxholeOfflineExplorer/Scripts/player-loadout.lua').as_posix())
lua.globals().loadout=api
lua.execute(r"""
loadout.follow(world,pc,true,function() end)
assert(mappings[1].ActionName:ToString()=='Explorer Loadout Equip Primary')
assert(mappings[2].ActionName:ToString()=='Switch to Seat 1','Ctrl+number must remain native')
for i=1,6 do assert(loadout.equip(i)) end
assert(bindings[0x37] and bindings[0x38],"Both grenade hotkeys must be bound")
assert(magazines==4 and equippedIndex==7,'Four loaded guns; Hydra uses large slot')
assert(lastAsset:find('BPExplosiveLightCPickup') and items[8].ItemComponent.bIsEquipped)
assert(loadout.equip(1));assert(items[1].ItemComponent.bCanBuild and not items[8].ItemComponent.bIsEquipped)
assert(loadout.equip(2));fireHeld=true;bindings[1]();assert(fireTimer and not fireTimer());assert(fireCalls==2 and effects==2)
fireHeld=false;assert(fireTimer(),'Release must end firing timer')
assert(loadout.equip(1));fireHeld=true;bindings[1]();fireTimer();assert(fireCalls==2,'Hammer must keep native building input')
fireHeld=false;fireTimer()
-- No replacement until a real throw succeeds, and no repeating while held.
assert(loadout.equip(7));assert(lastAsset:find('BPGrenadeWPickup') and equippedIndex==2)
projectileSuccess=false;loadout.deployed=false;loadout.fire();loadout.fire();assert(not launches)
loadout.release();assert(launches==1 and items[3].StackSize==1 and not timers[750])
projectileSuccess=true;loadout.deployed=false;loadout.fire();loadout.release()
assert(launches==2 and items[3].StackSize==0 and timers[750])
local used=loadout.current;timers[750]();assert(items[3].StackSize==1 and loadout.current~=used and loadout.current.bIsEquipped)
assert(loadout.equip(8));assert(lastAsset:find('BPStickyBombPickup'))
loadout.deployed=false;loadout.fire();loadout.release();assert(items[3].StackSize==0)
assert(loadout.equip(1));timers[750]();assert(loadout.number==1,'A delayed replacement must not overwrite another selection')
local prior=launches
assert(loadout.equip(6));loadout.deployed=false;loadout.fire();assert(timers[1500] and moveLocks==1 and animationPlaying and stopped)
loadout.release();loadout.fire();timers[1500]();assert(launches==prior+1,'Release must allow one deployment to complete without a duplicate');assert(moveLocks==0 and not animationPlaying)
loadout.deployed=false;loadout.fire();timers[1500]();assert(launches==prior+2,'Holding completes Hydra deployment')
loadout.deployed=false;loadout.fire();assert(loadout.equip(1));timers[1500]();assert(launches==prior+2,'Changing equipment cancels pending deployment');assert(moveLocks==0 and not animationPlaying)
local before=loads
pawn.CurrentVehicle={IsValid=function() return true end};assert(not loadout.equip(2));pawn.CurrentVehicle=nil
world.NetDriver={IsValid=function() return true end};assert(not loadout.equip(2));world.NetDriver=nil
loadout.follow(world,pc,false,function() end);assert(not loadout.equip(2));assert(loads==before)
assert(mappings[1].ActionName:ToString()=='Equip Primary')
loadout.follow(world,pc,true,function() end)
FoxholeStructureUpgrades={buildMenuOpen=true};assert(not loadout.equip(2));FoxholeStructureUpgrades=nil
pc.BuildGhost={IsValid=function() return true end,bHidden=false};assert(not loadout.equip(2));pc.BuildGhost=nil
assert(loads==before,'Excluded contexts must not load or equip assets')
assert(loadout.equip(2))
FoxholeStructureUpgrades={buildMenuOpen=true}
assert(loadout.equipHammerForBuild() and loadout.number==1 and items[1].ItemComponent.bIsEquipped)
before=loads;assert(loadout.equipHammerForBuild() and loads==before,'Keep the already equipped hammer')
FoxholeStructureUpgrades=nil;assert(loadout.equip(2))
loadout.follow(world,pc,false,function() end)
FoxholeStructureUpgrades={buildMenuOpen=true}
assert(loadout.equipHammerForBuild() and loadout.number==1,'Building also works with the detached camera')
pawn.CurrentVehicle={IsValid=function() return true end};assert(not loadout.equipHammerForBuild())
pawn.CurrentVehicle=nil;FoxholeStructureUpgrades=nil;loadout.follow(world,pc,true,function()end);assert(bindings[0x39],'Binocular hotkey must be registered');local guns=magazines;local shots=fireCalls;bindings[0x39]();assert(loadout.number==9 and lastAsset:find('BPBinocularsPickup')and loadout.current.bIsEquipped);assert(magazines==guns,'Binoculars must not load ammunition');loadout.fire();bindings[1]();assert(fireCalls==shots,'Binoculars must not enter the gun firing adapter');assert(scopeWatched==loadout.current,'Binoculars must drive the native binocular scope activity')
""")
print('PASS: nine scoped keys including native binocular equip without firing/ammo initialization, native magazines/slots, successful-throw replacement, cancellation and mode guards')
