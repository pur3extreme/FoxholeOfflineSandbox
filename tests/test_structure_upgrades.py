from pathlib import Path
from lupa import LuaRuntime
root=Path(__file__).resolve().parents[1]/'Mods/FoxholeOfflineExplorer/Scripts'
lua=LuaRuntime(unpack_returned_tuples=True)
lua.execute('''
local function yes() return true end
world={IsValid=yes,GetAddress=function() return 10 end,AuthorityGameMode={IsValid=yes,IsA=yes}}
pc={IsValid=yes,Role=3,IsLocalController=yes,HasAuthority=yes,GetAddress=function() return 1 end,IsInputKeyDown=function(_,key) local name=key.KeyName:ToString(); if name=='E' then return down elseif name=='Q' then return qDown elseif name=='B' then return bDown elseif name=='Escape' then return escapeDown elseif name=='LeftMouseButton' then return leftDown end; return false end,ClientGotoScreen=function(_,screen) if screen==33 then assert(upgradeMode,'Set hammer mode before opening upgrades') end;opened=screen end}
engine={IsValid=yes,GameViewport={IsValid=yes,World=world}}
oldClass={GetAddress=function() return 500 end};newClass={GetAddress=function() return 501 end}
actor={IsValid=yes,IsA=function(_,class) return class~="/Script/War.SimVehicle" end,GetAddress=function() return 2 end,GetClass=function() return oldClass end,GetFullName=function() return 'Original' end,ModificationSlots={GetArrayNum=function() return 1 end},bReadOnlyModifications=true,Tier=0,K2_GetActorLocation=function() return {X=10,Y=20,Z=30} end,K2_GetActorRotation=function() return {Pitch=0,Yaw=45,Roll=0} end,GetActorScale3D=function() return {X=1,Y=1,Z=1} end,TeamId=1,K2_DestroyActor=function() destroyed=true end}
replacement={IsValid=yes,GetAddress=function() return 73 end,SetActorScale3D=function(_,s) assert(s.X==1) end}
local cdo={IsValid=yes,GetClass=function() return newClass end,CodeName={ToString=function() return 'Upgraded' end}}
cdoRef=cdo
allOf={};FindAllOf=function(kind) return allOf[kind] end
FoxholeBuildSandbox={saved={{object=cdo}}}
FindFirstOf=function() return engine end
StaticFindObject=function(path)
 if path:find('ESimScreen') then return {ForEachName=function(_,cb) cb({ToString=function() return 'ESimScreen::StructureUpgrade' end},33) end} end
 return {GetPlayerController=function() return pc end}
end
FName=function(s) return {ToString=function() return s end} end
hooks={};RegisterHook=function(name,pre,post) hooks[name]={pre,post} end
LoopAsync=function(delay,callback) assert(delay==40 or delay==250);callback()end
ExecuteInGameThread=function(cb) cb() end
local saves={install=function() end,replace=function(w,old,new,default) assert(w==world and old==actor and new==replacement and default==cdo); recorded=true end}
dofile=function(path)
 if path:find("hotkeys.lua",1,true) then return FoxholeHotkeys end
 if path:find('vehicle%-entry') then return {enter=function() vehicleEntered=(vehicleEntered or 0)+1 end} end
 if path:find('hammer%-upgrade%-mode') then return function() upgradeMode=true end end
 if path:find('modification%-upgrades') then return {prepare=function() end} end
 if path:find('facility%-upgrades') then return facilityModule end
 if path:find('native%-controls') then return function() return {actor=function() return actor end} end end
 if path:find('building%-saves') then return saves end
 if path:find('connector%-shape') then return {capture=function() end} end
 if path:find('structure%-create') then return function(w,p,c,code,pos,rotation,blueprint) assert(w==world and p==pc and c==cdo and pos.X==10 and rotation.Yaw==90 and not blueprint);return replacement end end
 error(path)
end
now=1000
package.loadlib=function(_,symbol)
 if symbol=='use_structure' then return function(a,c) assert(a==2 and c==3);facilityOpened=true;return 1 end end
 if symbol=='explorer_release_aim' then return function(w,p) assert(w==10 and p==1);aimChecks=(aimChecks or 0)+1;return 1 end end
 if symbol=='clock_ms' then return function() return now end end
 return function(p,a) assert(p==1 and a==2);selected=true;return 1 end
end
FoxholeHotkeys={down=function(name)
 local keys={BuildMenu='B',Cancel='Escape',BuildingUpgrade='E',VehicleEnterExit='Q'}
 return pc:IsInputKeyDown({KeyName=FName(keys[name])})
end}
FoxholePlayerLoadout={equipHammerForBuild=function() hammerSelections=(hammerSelections or 0)+1 end}
logs={}
''')
lua.globals().facilityModule=lua.execute((root/'facility-upgrades.lua').read_text(),name='@'+(root/'facility-upgrades.lua').as_posix())
lua.globals().inputModule=lua.execute((root/'structure-upgrade-input.lua').read_text(),name='@'+(root/'structure-upgrade-input.lua').as_posix())
lua.execute("local previous=dofile; dofile=function(path) if path:find('structure%-upgrade%-input') then return inputModule end; return previous(path) end")
install=lua.execute((root/'structure-upgrades.lua').read_text(),name='@'+(root/'structure-upgrades.lua').as_posix())
api=install(lua.eval('function(s) logs[#logs+1]=s end'))
lua.globals().tick=api.poll
lua.execute('''
FoxholeStructureUpgrades.screen=19 -- Slate closed B without returning the cached enum to HUD
down=true;tick();assert(opened==33 and selected and hammerSelections==1)
opened=nil;down=false;tick();bDown=true;tick();tick();assert(hammerSelections==2);bDown=false;tick()
down=true;tick();assert(opened==nil,'Open build menu must block upgrades')
down=false;tick();bDown=true;tick();assert(hammerSelections==2,'Closing B must not equip');bDown=false;tick()
pc.BuildGhost={IsValid=function() return true end,bHidden=false}
down=true;tick();assert(opened==nil,'Visible placement ghost must retain rotation input')
pc.BuildGhost.bHidden=true;tick();assert(opened==nil,'Holding right after cancel must not open upgrades')
down=false;tick();down=true;tick();assert(opened==33)
opened=nil;down=false;tick()
pc.Pawn={IsValid=function() return true end,GetAddress=function() return 3 end}
actor.ScreenToUse=53
pc.Pawn.ServerUseStructure=function(_,target) assert(target==actor);facilityOpened=true end
down=true;tick();assert(facilityOpened and opened==0,'Facilities must use native inventory interaction')
actor.ScreenToUse=0


local function arg(v) return {get=function() return v end} end
local hook=hooks['/Script/War.SimPlayerController:ServerUpgradeTargetStructure']
hook[1](arg(pc),arg(actor),arg(FName('Upgraded')),arg({Pitch=0,Yaw=90,Roll=0}));hook[2](arg(pc))
assert(recorded and destroyed and replacement.TeamId==1 and opened==0)
for _,l in ipairs(logs) do assert(not l:find('failed',1,true),l) end
recorded=false;destroyed=false;world.NetDriver={IsValid=function() return true end}
hook[1](arg(pc),arg(actor),arg(FName('Upgraded')),arg({Pitch=0,Yaw=90,Roll=0}));hook[2](arg(pc));assert(not recorded and not destroyed)
actor.bReadOnlyModifications=true
local accepted=pcall(facilityModule.open,world,pc,actor,function() end)
assert(not accepted and actor.bReadOnlyModifications==true,'Network worlds must retain modification restrictions')
world.NetDriver=nil;opened=nil;down=false;bDown=false;tick()
local screens=hooks['/Script/War.SimPlayerController:ClientGotoScreen'][1]
screens(arg(pc),arg(19));bDown=true;tick()
assert(FoxholeStructureUpgrades.buildMenuOpen,'Native catalog event and B must not double-toggle')
bDown=false;tick();bDown=true;tick();bDown=false;tick()
assert(not FoxholeStructureUpgrades.buildMenuOpen,'Slate-only catalog close must unblock interaction')
-- Seated input must not even poll right-click or target world objects.
FoxholeVehicleEntry={character={IsValid=function() return true end,CurrentVehicle={IsValid=function() return true end}}}
local oldInput=pc.IsInputKeyDown;pc.IsInputKeyDown=function() error('Native vehicle input must be left alone') end
local checks=aimChecks;tick();assert(FoxholeStructureUpgrades.interactHeld);assert(aimChecks==checks,'Vehicle aim must remain native')
pc.IsInputKeyDown=oldInput;FoxholeVehicleEntry=nil;down=false;tick()
-- Q only enters vehicles; E only opens building upgrades.
opened=nil;down=false;qDown=false;tick()
qDown=true;tick();assert(opened==nil,'Q must not open building upgrades')
qDown=false;tick()
local originalActor=actor
actor={IsValid=function() return true end,IsA=function(_,class) return class=='/Script/War.SimVehicle' end}
down=true;tick();assert(not vehicleEntered,'E must not enter a vehicle')
down=false;tick();qDown=true;tick();assert(vehicleEntered==1,'Q must enter a vehicle')
tick();assert(vehicleEntered==1,'Holding Q must not repeat entry')
qDown=false;tick();actor=originalActor
-- Failed actions still consume the current press and permit a later retry.
local savedIsA=actor.IsA;actor.IsA=function() error('test action failure') end
down=true;tick();assert(FoxholeStructureUpgrades.interactHeld)
actor.IsA=savedIsA;tick();assert(opened==nil,'Held failed click must not repeat')
down=false;tick();down=true;tick();assert(opened==33,'A new click must recover after a failed action')
''')
print('PASS: E opens native upgrade screen; build menu/ghost and held-cancel input are guarded, upgrade preserves transform/team and updates save entry, network worlds refused')


lua.execute("""
down=false;tick();opened=nil
local priorDofile=dofile;local ready=false
local queued
LoopAsync=function(delay,callback)assert(delay==40);queued=callback end
dofile=function(path)
 if path:find('hammer-upgrade-mode.lua',1,true)then return function()return ready end end
 return priorDofile(path)
end
local before=hammerSelections
down=true;tick();assert(hammerSelections==before+1 and opened==0 and queued)
assert(queued()==false and opened==0,'Upgrade screen must wait for hammer equip')
ready=true;assert(queued()==true and opened==33,'Upgrade must open after the hammer becomes ready')
dofile=priorDofile
""")
print('PASS: E auto-equips the hammer and waits for delayed native equipment before opening upgrade mode')


lua.execute("""
-- Native upgrade leaves a BuildSite that remembers the old tier; it and any
-- respawned old-tier actor must be removed, while unrelated sites survive.
local function yes() return true end
local function site(addr,x,flag)
 local s={IsValid=yes,GetAddress=function() return addr end,bIsUpgrade=flag,BaseStructureClassToRespawn=oldClass,
  K2_GetActorLocation=function() return {X=x,Y=20,Z=30} end}
 s.K2_DestroyActor=function() s.destroyed=true;if s.bIsUpgrade or s.BaseStructureClassToRespawn then respawnedOld=true end end
 return s
end
local existing=site(70,5000,false)
allOf={BuildSite={existing}}
local hook=hooks['/Script/War.SimPlayerController:ServerUpgradeTargetStructure']
local function arg(v) return {get=function() return v end} end
destroyed=false;recorded=false
hook[1](arg(pc),arg(actor),arg(FName('Upgraded')),arg({Pitch=0,Yaw=90,Roll=0}))
-- Native implementation: target replaced by an upgrade site, plus a stray old-tier respawn.
local nativeSite=site(71,10,true)
local respawn={IsValid=yes,GetAddress=function() return 72 end,GetClass=function() return oldClass end,
 K2_GetActorLocation=function() return {X=10,Y=20,Z=30} end,K2_DestroyActor=function(self) self.destroyed=true end}
replacement.GetAddress=function() return 73 end
replacement.GetClass=function() return newClass end
replacement.K2_GetActorLocation=function() return {X=10,Y=20,Z=30} end
replacement.K2_DestroyActor=function() error('replacement must survive') end
allOf={BuildSite={existing,nativeSite},BuildableStructure={respawn,replacement}}
hook[2](arg(pc))
assert(recorded and destroyed,'Upgrade still completes')
assert(nativeSite.destroyed and not respawnedOld,'Native upgrade site must be neutralized before removal')
assert(respawn.destroyed,'Respawned old tier must be removed')
assert(not existing.destroyed,'Unrelated build sites must survive')
""")
print('PASS: upgrading removes the native upgrade site and any old-tier respawn, keeping the replacement')


lua.execute("""
-- A failing cosmetic step after the replacement exists must still retire the old tier.
local function arg(v) return {get=function() return v end} end
local hook=hooks['/Script/War.SimPlayerController:ServerUpgradeTargetStructure']
allOf={};destroyed=false;recorded=false
local savedScale=replacement.SetActorScale3D
replacement.SetActorScale3D=function() error('scale unavailable') end
hook[1](arg(pc),arg(actor),arg(FName('Upgraded')),arg({Pitch=0,Yaw=90,Roll=0}));hook[2](arg(pc))
replacement.SetActorScale3D=savedScale
assert(recorded and destroyed,'Old tier must be removed even when team/scale copy fails')
""")
print('PASS: a failed team/scale copy no longer leaves the old tier standing')
