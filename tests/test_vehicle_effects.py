from pathlib import Path
from lupa import LuaRuntime
root=Path(__file__).resolve().parents[1]
script=root/'Mods/FoxholeOfflineExplorer/Scripts/vehicle-effects.lua'
lua=LuaRuntime(unpack_returned_tuples=True)
lua.globals().fx=lua.execute(script.read_text(),name='@'+script.as_posix())
lua.execute(r"""
local function obj(n) return {IsValid=function() return true end,GetAddress=function() return n end} end
local e={world=obj(1),pc=obj(2),vehicle=obj(3),character=obj(4)}
local m=obj(5);m.MuzzleFlashPS=obj(6);m.ShotSoundCue=obj(7);m.WeaponFireFXClass=obj(8)
m.IsA=function(_,s) return s=='/Script/War.HitScanMountComponent' end
local pickup=obj(9);pickup.ShotSoundCue=obj(10);pickup.IsA=function() return true end
local last
fx.nativeMuzzle=function(...) last={...};return 1,123,0,100,200,300 end
assert(fx.muzzle(e,m)==123);assert(last[6]==6 and last[7]==7 and last[8]==8)
m.IsA=function() return false end
assert(fx.muzzle(e,m,pickup)==123);assert(last[7]==10 and last[8]==0)
assert(fx.lastMuzzle.x==100 and fx.lastMuzzle.template==m.MuzzleFlashPS)
local actor=obj(11);actor.IsA=function() return true end
actor.SetActorScale3D=function(_,s) assert(s.X==1 and s.Y==1 and s.Z==1);scaled=true end
e.world.SpawnActor=function(_,cls,p,r) assert(cls==12 and p.X==100 and r.Pitch==0);return actor end
StaticFindObject=function() return obj(13) end
fx.nativeExplosion=function(...) local args={...};assert(scaled and actor.Instigator==e.character)
 assert(args[5]==11 and args[6]==13 and args[7]==100 and args[12]==1);return 1,456 end
assert(fx.explosion(e,12,{X=100,Y=200,Z=300})==actor)
assert(fx.lastExplosion.component==456)
fx.nativeMuzzle=function() return -11 end
assert(not pcall(fx.muzzle,e,m))
fx.nativeExplosion=function() return -12 end
assert(not pcall(fx.explosion,e,12,{X=100,Y=200,Z=300}))
""")
print('PASS: native weapon asset selection, ammo sound override, explosion scale/instigator/normal and rejected-context errors')
