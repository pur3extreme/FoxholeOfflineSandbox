from pathlib import Path
from lupa import LuaRuntime
root=Path(__file__).resolve().parents[1]
lua=LuaRuntime()
lua.execute(r"""
function obj(id)
 return {IsValid=function(self) return not self.dead end,GetAddress=function() return id end,
 IsA=function(_,s) return s=='/Script/War.SimGameMode' or s=='/Script/War.TimedProjectile' end}
end
world=obj(1);world.AuthorityGameMode=obj(2);pc=obj(3);pawn=obj(4);pc.Pawn=pawn
pc.IsLocalController=function() return true end;pc.HasAuthority=function() return true end;pawn.HasAuthority=pc.HasAuthority
pawn.K2_GetActorLocation=function() return {X=0,Y=0,Z=100} end
pawn.GetActorForwardVector=function() return {X=1,Y=0,Z=0} end
pawn.TeamId=0
component=obj(5);component.ProjectileClasses={obj(6)};component.GrenadeClass=obj(7);component.ExplosiveClass=obj(8)
component.GroundItemOffset={X=200,Y=0,Z=0}
actors={};timers={};queue={};commits=0;explosions=0
function LoopAsync(delay,fn) timers[#timers+1]={delay=delay,fn=fn} end
function ExecuteInGameThread(fn) queue[#queue+1]=fn end
function RegisterHook(_,fn) onStop=fn;return 1,2 end
function FindAllOf(class) if class=='DataTable' then return {} end;return actors end
function StaticFindObject() return obj(80) end
function dofile(path) if path:find('player%-weapon%-effects') then return function() end end;return {explosion=function() explosions=explosions+1 end} end
function package.loadlib(_,symbol)
 if symbol=='weapon_cursor' then return function() return 1,1000,0,0 end end
 if symbol=='ground_height' then return function() return 1,0 end end
 if symbol=='weapon_impact' then return function() return 1 end end
 if symbol=='explorer_commit_hand_projectile' then return function() commits=commits+1;return commitStatus or 1 end end
 if symbol=='finish_connector' then return function() return 1 end end
 assert(symbol=='spawn_deferred',symbol)
 return function()
  local a=obj(100+#actors);a.ExplosiveCodeName={GetComparisonIndex=function() return 42 end};a.ExplosionTemplate=obj(90)
  a.MovementComp=obj(91);a.MovementComp.Activate=function() end
  a.CollisionComp={IgnoreActorWhenMoving=function() end}
  a.K2_DestroyActor=function(self) self.dead=true end
  a.K2_GetActorLocation=function() return {X=900,Y=0,Z=0} end
  a.SetActorScale3D=function() end;a.SetActorHiddenInGame=function() end;a.DetonationDelay=3
  actors[#actors+1]=a;return a:GetAddress()
 end
end
""")
api=lua.execute((root/'Mods/FoxholeOfflineExplorer/Scripts/player-projectiles.lua').read_text(),name='@'+(root/'Mods/FoxholeOfflineExplorer/Scripts/player-projectiles.lua').as_posix())
lua.globals().projectiles=api
lua.execute(r"""
local function log() end
world.NetDriver=obj(9);assert(not projectiles.launch(world,pc,pawn,component,7,log));assert(#actors==0);world.NetDriver=nil
assert(projectiles.launch(world,pc,pawn,component,7,log));local grenade=actors[1]
assert(grenade.MovementComp.Velocity.X>0 and timers[1].delay==5000)
-- A native actor may already be destroyed when the local fuse completes.
grenade.dead=true;timers[1].fn();assert(explosions==1)
assert(projectiles.launch(world,pc,pawn,component,8,log));assert(#actors==2)
assert(projectiles.launch(world,pc,pawn,component,3,log));assert(commits==1)
local rocket=actors[3];local impact={ImpactPoint={X=850,Y=0,Z=0},ImpactNormal={X=0,Y=0,Z=1}}
onStop({get=function() return rocket end},{get=function() return impact end})
assert(#queue==1 and not rocket.dead,'Physics callback must defer destruction')
queue[1]();assert(rocket.dead and explosions==2);timers[3].fn();assert(explosions==2,'Impact and timeout must not both explode')
commitStatus=0;assert(not projectiles.launch(world,pc,pawn,component,3,log));assert(actors[4].dead,'Failed ammo commit must remove the uncommitted projectile')
assert(projectiles.launch(world,pc,pawn,component,6,log));assert(timers[#timers].delay==5000)
local class=obj(12)
class.GetCDO=function() return {IsA=function(_,name) return name=='/Script/War.WarProjectile' end,
 AutoDetonateTime=2,MovementComp={ProjectileGravityScale=2.5}} end
world.K2_GetWorldSettings=function() return {WorldGravityZ=-980} end
local attempts={}
StaticFindObject=function() return {BlueprintSuggestProjectileVelocity=function(_,w,out,origin,point,speed,gravity)
 assert(w==world and origin.Z==100 and point.X==1000 and gravity==-2450)
 attempts[#attempts+1]=speed
 if speed==2585 then return false end
 out.X,out.Y,out.Z=2700,0,1000;return true
end} end
local code={ToString=function() return 'ATRPGIndirectAmmo' end}
local mount={ProjectileClass=class,SuggestedVelocitySpeed=2585,MaxSpeed=3000}
local e={world=world,pc=pc,character=pawn,vehicle=obj(13),log=log}
assert(projectiles.launchVehicleRocket(e,mount,{X=0,Y=0,Z=100},{X=1000,Y=0,Z=0},code,function() return true end))
assert(#attempts==2 and attempts[1]==2585 and attempts[2]==3000)
assert(actors[#actors].MovementComp.Velocity.Z==1000 and timers[#timers].delay==2000,'ARC round uses native launch solution and fuse')
""")
print('PASS: local-world guard, native projectile movement, deferred impact, fuse, single explosion and ammo rollback')
