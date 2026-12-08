from pathlib import Path
from lupa import LuaRuntime
r=Path(__file__).resolve().parents[1];l=LuaRuntime()
l.execute(r"""
function obj(id,x) local o={};o.IsValid=function() return not o.dead end;o.GetAddress=function() return id end;o.IsA=function() return true end;o.K2_GetActorLocation=function() return {X=x or 0,Y=0,Z=100} end;o.K2_DestroyActor=function() o.dead=true end;return o end
world=obj(1);engine=obj(2);engine.GameViewport=obj(3);engine.GameViewport.World=world
FindFirstOf=function() return engine end
old=obj(10);bags={old};FindAllOf=function() return bags end
LoadAsset=function() return obj(90) end
dofile=function() return function() return {call=function(fn,...) return fn(...) end} end end
timers={};LoopAsync=function(_,fn) timers[#timers+1]=fn end
actor=obj(4);actor.SetActorHiddenInGame=function(_,hidden) assert(not hidden) end
actor.Mesh=obj(5);actor.Mesh.SetAllBodiesSimulatePhysics=function(_,v) assert(not v) end;actor.Mesh.SetSimulatePhysics=actor.Mesh.SetAllBodiesSimulatePhysics
actor.Mesh.PlayAnimation=function(_,asset,loop) played=true;assert(asset:IsValid() and not loop) end
""")
a=l.execute((r/'Mods/FoxholeOfflineExplorer/Scripts/zombie-death.lua').read_text(),name='@'+(r/'Mods/FoxholeOfflineExplorer/Scripts/zombie-death.lua').as_posix());l.globals().death=a
l.execute(r"""
death.prepare()
local nearby=obj(11,25);local far=obj(12,1000);local playerBag=obj(13,25);playerBag.Owner=obj(99)
bags={old,nearby,far,playerBag}
death.play(actor,function(s) error(s) end)
assert(played and nearby.dead,'Native collapse must play and its new nearby bag must be removed')
assert(not old.dead and not far.dead and not playerBag.dead,'Preserve pre-existing, distant and other-character bags')
local delayed=obj(14,25);bags[#bags+1]=delayed;assert(timers[1]());assert(delayed.dead,'Delayed native drop must be cleaned')
local nextWorld=obj(100);engine.GameViewport.World=nextWorld
local unrelated=obj(15,25);bags[#bags+1]=unrelated;assert(timers[2]());assert(not unrelated.dead,'Delayed cleanup must stop after region travel')
""")
print('PASS: native non-looping collapse, immediate/delayed loot cleanup, ownership/distance/baseline guards, and region-change refusal')
