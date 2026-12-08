from pathlib import Path
from lupa import LuaRuntime
root=Path(__file__).resolve().parents[1];lua=LuaRuntime()
lua.execute(r"""
function obj(id) return {IsValid=function(self) return not self.dead end,GetAddress=function() return id end,IsA=function(_,s) return s=='/Script/War.SimGameMode' or s=='/Script/War.SimCharacter' end} end
world=obj(1);world.AuthorityGameMode=obj(2);pc=obj(3);target=obj(4);pc.Pawn=target;target.Health=100;target.TeamId=0
pc.IsLocalController=function() return true end;pc.HasAuthority=function() return true end
target.K2_GetActorLocation=function() return {X=0,Y=0,Z=95} end
engine=obj(5);engine.GameViewport=obj(6);engine.GameViewport.World=world
statics=obj(7);statics.GetPlayerController=function() return pc end
FindFirstOf=function() return engine end;StaticFindObject=function() return statics end;LoadAsset=function() return obj(9) end
ModifierKey={CONTROL=17};timers={};bindings={};logs={};spawnPoints={};spawnedActors={};moves=0;stops=0
LoopAsync=function(delay,fn) timers[#timers+1]={delay=delay,fn=fn} end
RegisterKeyBind=function(key,mods,fn) assert(key==0x50 and mods[1]==17);bindings[key]=fn end
FName=function(x) return x end
local factory={spawn=function(_,p,team,hp,speed)
 assert(team==1 and hp>=80 and speed>=300);spawnPoints[#spawnPoints+1]=p
 local a=obj(100+#spawnedActors);a.Health=hp;a.position={X=p.X,Y=p.Y,Z=p.Z};a.K2_GetActorLocation=function() return a.position end
 a.CharacterMovement={StopMovementImmediately=function() stops=stops+1 end}
 a.SetActorEnableCollision=function() end;a.K2_DestroyActor=function() a.dead=true end;a.PlayAnimMontage=function() end
 local ai=obj(200+#spawnedActors);ai.K2_SetFocus=function() end;ai.StopMovement=function() stops=stops+1 end;ai.K2_DestroyActor=function() ai.dead=true end
 ai.MoveToLocation=function() moves=moves+1;return 2 end
 spawnedActors[#spawnedActors+1]=a;return a,ai
end}
dofile=function(path)
 if path:find('zombie%-actor') then return factory end
 if path:find('zombie%-death') then return {prepare=function() end,play=function() deathAnimations=(deathAnimations or 0)+1 end} end
 if path:find('zombie%-map') then return {install=function() end,start=function() mapStarts=(mapStarts or 0)+1 end,stop=function() mapStops=(mapStops or 0)+1 end} end
 if path:find('game%-thread%-context') then return function() return {call=function(fn,...) return fn(...) end} end end
 if path:find('zombie%-navigation') then return {new=function() return {ground=function() return 0 end,dry=function() return not wet end,clear=function() return true end,path=function(_,_,_,goal) return nil,{goal} end} end} end
 error(path)
end
""")
api=lua.execute((root/'Mods/FoxholeOfflineExplorer/Scripts/zombie-waves.lua').read_text(),name='@'+(root/'Mods/FoxholeOfflineExplorer/Scripts/zombie-waves.lua').as_posix());lua.globals().waves=api
lua.execute(r"""
waves.install(function(s) logs[#logs+1]=s end);assert(not waves.active)
assert(waves.settings(2).count>waves.settings(1).count and waves.settings(2).health>waves.settings(1).health)
bindings[0x50]();assert(waves.active and waves.wave==1)
wet=true;for i=1,4 do waves.tick() end;assert(#waves.actors==0,'Water spawn candidates must be rejected');wet=false
for i=1,20 do waves.tick() end
assert(waves.spawned==8 and #waves.actors==8 and moves>0)
local sectors={}
for _,p in ipairs(spawnPoints) do local r=math.sqrt(p.X*p.X+p.Y*p.Y);assert(r>=2500 and r<=5000);sectors[(p.X>=0 and 1 or -1)..':'..(p.Y>=0 and 1 or -1)]=true end
local n=0;for _ in pairs(sectors) do n=n+1 end;assert(n==4,'Spawns must cover all directions')
-- Simulate a blocked actor and repeated replans; five seconds must still replace it.
local blocked=waves.actors[1].actor
for i=1,22 do waves.tick() end
assert(blocked.dead and waves.wave==1 and not waves.nextWave,'Stuck replacement must neither count as a kill nor be postponed by replanning')
for i=1,25 do for _,e in ipairs(waves.actors) do e.progress={X=e.actor.position.X-100,Y=e.actor.position.Y} end;waves.tick() end
local time=waves.time;bindings[0x50]();assert(not waves.active and stops>=16);assert(waves.tick());assert(waves.time==time)
assert(#waves.actors==8,'Pausing must preserve the wave')
bindings[0x50]();assert(waves.active and waves.wave==1)
waves.actors[1].actor.dead=true
waves.tick();assert(waves.wave==1 and not waves.nextWave,'Unexpected despawn must not clear a wave')
for i=1,10 do waves.tick() end
assert(waves.spawned==8 and #waves.actors==8,'Unexpected despawn must be replaced')
for _,e in ipairs(waves.actors) do e.actor.Health=0 end
waves.tick();assert(waves.nextWave and waves.wave==1);assert(deathAnimations==8,'Confirmed deaths must play their collapse animation')
for i=1,21 do waves.tick() end
assert(waves.wave==2 and waves.settingsNow.count==11)
local prior=#spawnPoints;world.NetDriver=obj(20);waves.tick();assert(not waves.active and #spawnPoints==prior and #waves.actors==0,'Network world transition must stop and clean up waves')
""")
print('PASS: scoped hotkey, 25–50 m ring/all quadrants, pursuit, pause/resume, kill-gated escalation and world cleanup')
