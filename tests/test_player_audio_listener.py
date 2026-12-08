from pathlib import Path
from lupa import LuaRuntime
r=Path(__file__).resolve().parents[1];l=LuaRuntime()
l.execute(r"""
function obj(id) local o={};o.IsValid=function() return true end;o.GetAddress=function() return id end;return o end
world=obj(1);world.AuthorityGameMode=obj(9);world.AuthorityGameMode.IsA=function() return true end
pc=obj(2);pc.IsLocalController=function() return true end;pc.HasAuthority=pc.IsLocalController
pawn=obj(3);pawn.IsA=function() return true end;pawn.RootComponent=obj(4);pc.Pawn=pawn
calls=0;pc.SetAudioListenerAttenuationOverride=function(_,root,offset) calls=calls+1;last=root;assert(offset.X==0 and offset.Y==0 and offset.Z==0) end
dofile=function() return function() return {call=function(fn,...) return fn(...) end} end end
""")
a=l.execute((r/'Mods/FoxholeOfflineExplorer/Scripts/player-audio-listener.lua').read_text(),name='@'+(r/'Mods/FoxholeOfflineExplorer/Scripts/player-audio-listener.lua').as_posix());l.globals().listener=a
l.execute(r"""
assert(listener.attach(world,pc));assert(last==pawn.RootComponent and calls==1)
assert(listener.attach(world,pc));assert(calls==1,'Unchanged attachment must not run each frame')
local vehicle=obj(5);vehicle.IsA=function() return true end;vehicle.RootComponent=obj(6);pc.Pawn=vehicle
assert(listener.attach(world,pc));assert(last==vehicle.RootComponent and calls==2)
pc.Pawn=pawn;assert(listener.attach(world,pc));assert(last==pawn.RootComponent and calls==3)
world.NetDriver=obj(7);assert(not listener.attach(world,pc) and calls==3,'Offline only')
""")
print('PASS: body-relative attenuation, cached attachment, vehicle entry/exit retarget, network refusal')
