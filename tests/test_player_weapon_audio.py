from pathlib import Path
from lupa import LuaRuntime
r=Path(__file__).resolve().parents[1];l=LuaRuntime()
l.execute(r"""
function obj(id) local o={id=id};o.IsValid=function() return not o.dead end;o.GetAddress=function() return id end;return o end
now=0;held=true;timers={};sounds={};stopped=0
world=obj(1);pc=obj(2);pc.IsLocalController=function() return true end;pc.HasAuthority=pc.IsLocalController
pawn=obj(3);mesh=obj(4);component=obj(5);component.bIsEquipped=true;component.IsA=function() return false end;component.WeaponShotSFX={FiringLoop=obj(6),FiringStopped=obj(7)}
engine=obj(8);engine.GameViewport=obj(9);engine.GameViewport.World=world
FindFirstOf=function() return engine end
FName=function(x) return x end
dofile=function() return function() return {call=function(fn,...) return fn(...) end} end end
package.loadlib=function(_,n) if n=='clock_ms' then return function() return now end end;if n=='explorer_key_down' then return function() return held and 1 or 0 end end;if n=='explorer_pin_shot_sample' then return function(id) pins=(pins or 0)+1;return 1 end end;if n=='explorer_hand_ammo' then return function() return ammoCount end end;error(n) end
LoopAsync=function(_,fn) timers[#timers+1]=fn end
StaticFindObject=function() return {SpawnSound2D=function(_,w,cue,vol,pitch,start,concurrency,persist,auto)
 assert(w==world and vol==1 and pitch==1 and start==0 and not persist and auto)
 sounds[#sounds+1]=cue.id;local a=obj(100+#sounds);a.Stop=function() stopped=stopped+1 end;return a
end} end
""")
a=l.execute((r/'Mods/FoxholeOfflineExplorer/Scripts/player-weapon-audio.lua').read_text(),name='@'+(r/'Mods/FoxholeOfflineExplorer/Scripts/player-weapon-audio.lua').as_posix());l.globals().audio=a
l.execute(r"""
audio.shot(world,pc,pawn,component,mesh);assert(#sounds==1 and sounds[1]==6)
now=100;audio.shot(world,pc,pawn,component,mesh);assert(#sounds==1,'One loop per burst, not one loop per shot')
held=false;assert(timers[1]());assert(stopped==1 and sounds[2]==7 and not audio.current,'Release stops loop and plays native tail')
held=true;audio.shot(world,pc,pawn,component,mesh);local timer=timers[#timers];now=500;assert(timer());assert(not audio.current,'Failed firing must time out instead of looping forever')
component.ShotSoundCue=obj(20);local before=#sounds;audio.shot(world,pc,pawn,component,mesh);assert(#sounds==before+1 and sounds[#sounds]==20,'Legacy cue must use direct playback exactly once');before=#sounds
component.ShotSoundCue=nil
pawn.EquippedItemMesh=mesh;ammoCount=25;now=600;held=true
audio.watch(world,pc,pawn,component);local watcher=timers[#timers]
watcher();assert(#sounds==before,'Unchanged ammo must be silent')
ammoCount=24;now=620;watcher();assert(#sounds==before+1 and sounds[#sounds]==6,'A delayed native ammo decrease must play firing audio')
local afterShot=#sounds;now=640;watcher();assert(#sounds==afterShot,'Do not replay an unchanged magazine')
held=false;audio.stop(false);before=#sounds
before=#sounds
world.NetDriver=obj(21);audio.shot(world,pc,pawn,component,mesh);assert(#sounds==before,'Standalone-only sound adapter')
""")
print('PASS: native loop/tail selection, burst reuse, release/timeout cleanup, no duplicate legacy shots, standalone guard')
