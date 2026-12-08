from pathlib import Path
from lupa import LuaRuntime
root=Path(__file__).resolve().parents[1]
lua=LuaRuntime(unpack_returned_tuples=True)
lua.execute(r"""
package.loadlib=function(_,name)return function(...)return 1 end end
local function obj(t)t=t or {};t.IsValid=function()return true end;return t end
function component(id)
 local c=obj{enabled=false,active=false,GetAddress=function()return id end}
 c.IsComponentTickEnabled=function()return c.enabled end;c.IsActive=function()return c.active end
 c.Activate=function()c.active=true end;c.Deactivate=function()c.active=false end
 c.SetComponentTickEnabled=function(_,v)c.enabled=v end;return c
end
controller=component(1);turret=component(2)
garrison=obj{GetAddress=function()return 3 end,bIsGarrisonEnabled=false,bIsToggledDynamically=true}
structure=obj{TeamId=0,GarrisonComponent=garrison,K2_GetComponentsByClass=function(_,class)
 return{{get=function()return class=='AITurretComponent' and turret or controller end}}end}
world=obj{AuthorityGameMode=obj{IsA=function()return true end}}
pawn=obj{TeamId=0,IsA=function()return true end,OnRep_TeamIdNotify=function()end}
pc=obj{Pawn=pawn,PlayerState=obj{TeamId=0},IsLocalController=function()return true end,HasAuthority=function()return true end,Client_ShowHUDNotificationDuration=function()end}
engine=obj{GameViewport=obj{World=world}}
FindFirstOf=function()return engine end
FindAllOf=function()return{structure}end
StaticFindObject=function(path)
 if path:find('KismetTextLibrary')then return{Conv_StringToText=function(_,s)return s end}end
 if path:find('GameplayStatics')then return{GetPlayerController=function()return pc end}end
 return path:match('%.([^%.]+)$')
end
os.getenv=function()return 'Colonial'end
""")
lua.globals().ai=lua.execute((root/'Mods/FoxholeOfflineExplorer/Scripts/bunker-ai.lua').read_text(),name='@'+str(root/'Mods/FoxholeOfflineExplorer/Scripts/bunker-ai.lua'))
lua.execute("""
ai.setActive(true,function()end)
assert(ai.active and pawn.TeamId==1 and pc.PlayerState.TeamId==1)
assert(ai.buildTeam(pc)==0 and structure.TeamId==0 and turret.enabled and controller.enabled)
assert(garrison.bIsGarrisonEnabled and not garrison.bIsToggledDynamically)
pawn.TeamId=0;ai.applyPlayer(pc);assert(pawn.TeamId==1,'Respawn must retain the opposing player faction')
ai.setActive(false,function()end)
assert(not ai.active and pawn.TeamId==0 and pc.PlayerState.TeamId==0)
assert(not turret.enabled and not controller.enabled and not garrison.bIsGarrisonEnabled and garrison.bIsToggledDynamically)
world.NetDriver={IsValid=function()return true end};assert(not pcall(ai.setActive,true,function()end))
""")
print('PASS: standalone L-mode initialization, opposing player faction, fixed building faction, respawn and disable restoration')

# Feedback may create particles and hints; it must never mutate player health.
feedback=lua.execute((root/'Mods/FoxholeOfflineExplorer/Scripts/bunker-ai-feedback.lua').read_text())
lua.globals().feedback=feedback
lua.execute("""
world.NetDriver=nil
local time=0;local particles,hints=0,0
ai.clock=function()return time end
LoadAsset=function(path)assert(path=='/Game/FX/BloodSplat.BloodSplat');return{IsValid=function()return true end}end
local oldFind=StaticFindObject
StaticFindObject=function(path)
 if path:find('GameplayStatics')then return{SpawnEmitterAtLocation=function(_,w,template,point,rot,scale,destroy,pool,activate)
  assert(w==world and destroy and pool==0 and activate);particles=particles+1 end}end
 return oldFind(path)
end
pc.Client_ShowHUDNotificationDuration=function(_,text,duration)assert(text=='Hit' and duration==.7);hints=hints+1 end
pawn.Health=100
feedback(ai,world,pc,{X=1,Y=2,Z=3});feedback(ai,world,pc,{X=1,Y=2,Z=3})
assert(particles==1 and hints==1 and pawn.Health==100,'Duplicate feedback must be bounded and purely cosmetic')
time=100;feedback(ai,world,pc,{X=1,Y=2,Z=3});assert(particles==2 and hints==1)
time=300;feedback(ai,world,pc,{X=1,Y=2,Z=3});assert(particles==3 and hints==2 and pawn.Health==100)
""")
native=(root/'Native/bunker-ai.cpp').read_text()
assert 'ApplyPointDamage' not in native and 'ApplyDamage' not in native
assert 'info+8' in native and 'bunkerCapsuleHit(origin,destination' in native
print('PASS: cosmetic-only feedback, auto-destroy particles, bounded hints, native sampled trajectory and no damage calls')

# The target adapter supplies the current world/owner and forwards native
# rejection reasons. It must not turn an out-of-arc result into acceptance.
lua.execute("""
world.GetAddress=function()return 11 end
structure.GetAddress=function()return 12 end
StaticFindObject=function()return{GetAddress=function()return 13 end}end
local checkArgs
package.loadlib=function(_,symbol)assert(symbol=='target_check');return function(...)checkArgs={...};return checkResult or 0,checkFlags or 0,0,0,0,0,0,2000,0 end end
ai.world=world;ai.turrets[2]={actor=structure,object=turret}
""")
lua.execute("local old=dofile;dofile=function(path)if path:find('day-night.lua',1,true)then return{rangeLimit=function()return testNightLimit end}end;return old(path)end;turret.K2_GetComponentLocation=function()return{X=0,Y=0,Z=0}end")
check=lua.execute((root/'Mods/FoxholeOfflineExplorer/Scripts/bunker-ai-targeting.lua').read_text(),name='@'+str(root/'Mods/FoxholeOfflineExplorer/Scripts/bunker-ai-targeting.lua'))(lua.globals().ai)
lua.globals().check=check
lua.execute("""
checkResult=1;checkFlags=7;local ok=check(2,99,0);assert(ok==1)
testNightLimit=1500;assert(check(2,99,0)==0,'Night visibility must reject a 20m target');assert(check(2,99,0,true)==1,'Retaliation keeps its native day/night exemption');testNightLimit=nil
checkResult=0;checkFlags=5;ok=check(2,99,0);assert(ok==0,'The native firing arc must remain enforced')
ai.turrets[2]=nil;assert(check(2,99,0)==0)
""")
native_target=(root/'Native/bunker-ai-targeting.cpp').read_text()
assert '0x9aecb0))(component,origin)' in native_target
assert 'memcpy(trace+8,origin,12)' in native_target
assert '0x9b59e0))(component,point)' in native_target
print('PASS: native muzzle visibility origin, owner/world forwarding and native arc rejection retained')

lua.execute("""
world.NetDriver=nil
StaticFindObject=function(path)
 if path:find('GameplayStatics')then return{GetPlayerController=function()return pc end,GetAddress=function()return 15 end}end
 if path:find('KismetTextLibrary')then return{Conv_StringToText=function(_,s)return s end}end
 return{GetAddress=function()return 16 end}
end
pc.Client_ShowHUDNotificationDuration=function()end
local recipient={IsValid=function()return true end}
ai.targets={[99]=recipient};ai.turrets[2]={object=turret,actor=structure};ai.active=true
local damage,feedback=0,0
ai.guns={damage=function(component,target,w,owner,statics,schema,x,y,z)
 assert(component==2 and target==99 and w==11 and owner==12 and x==1 and y==2 and z==3)
 damage=damage+1;return 1 end}
ai.feedbackHandler=function()feedback=feedback+1 end
ai.realDamage=false
ai.confirmedHit(world,pc,99,{X=1,Y=2,Z=3},2);assert(damage==0 and feedback==1)
ai.toggleDamage(function()end);assert(ai.realDamage)
ai.confirmedHit(world,pc,99,{X=1,Y=2,Z=3},2);assert(damage==1 and feedback==2)
ai.confirmedHit(world,pc,999,{X=1,Y=2,Z=3},2);assert(damage==1,'Unknown/stale hit target must not take damage')
ai.toggleDamage(function()end);assert(not ai.realDamage)
ai.confirmedHit(world,pc,99,{X=1,Y=2,Z=3},2);assert(damage==1 and feedback==3)
world.NetDriver={IsValid=function()return true end}
ai.realDamage=true;ai.confirmedHit(world,pc,99,{X=1,Y=2,Z=3},2);assert(damage==1)
world.NetDriver=nil;ai.active=false;ai.confirmedHit(world,pc,99,{X=1,Y=2,Z=3},2);assert(damage==1)
""")
print('PASS: H opt-in damage, cosmetic default, per-hit attribution, stale-target refusal and standalone/active guards')

lua.execute("""
local fires,hits=0,0
ai.prepareAim=function()end
local target={GetAddress=function()return 99 end}
local row={object=turret,actor=structure}
ai.guns.fire=function()fires=fires+1;return cannonStatus or 1,1000,1,2,3,0 end
local original=ai.confirmedHit;ai.confirmedHit=function()hits=hits+1 end
cannonStatus=1;ai.fireGun(row,world,pc,target,0);assert(fires==1 and hits==0 and row.gunShots==1)
ai.fireGun(row,world,pc,target,999);assert(fires==1,'Native firing interval must be respected')
cannonStatus=2;ai.fireGun(row,world,pc,target,1000);assert(fires==2 and hits==1 and row.gunHits==1)
ai.confirmedHit=original
""")
print('PASS: cannon native interval, miss feedback refusal and confirmed-hit handoff')
