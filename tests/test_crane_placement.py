from pathlib import Path
from lupa import LuaRuntime
root=Path(__file__).resolve().parents[1]/'Mods/FoxholeOfflineExplorer/Scripts'
lua=LuaRuntime()
lua.execute('''
local function valid() return true end
FoxholeStructureUpgrades={installed=true,inputRevision=17};FoxholeBaseRequirements={readyWorld=true}
local real=dofile
dofile=function(p) if p:find('vehicle%-placement.lua') then return {spawned={},fillFuel=function() fuel=true end} end;return real(p) end
local cls={IsValid=valid}
StaticFindObject=function(p) assert(p:find('/Vehicles/Cranes/BPLargeCrane'), 'must load completed crane');return cls end
actor={IsValid=valid,SetActorHiddenInGame=function() end,GetAddress=function() return 33 end,GetFullName=function() return 'Crane' end}
world={IsValid=valid,AuthorityGameMode={IsValid=valid,IsA=valid},SpawnActor=function(_,c,p,r) assert(c==cls and p.Z==80 and r.Yaw==25);return actor end}
pc={IsLocalController=valid,HasAuthority=valid,Role=3,Pawn={TeamId=1}}
code={ToString=function() return 'LargeCrane' end}
''')
create=lua.execute((root/'structure-create.lua').read_text(),name='@'+(root/'structure-create.lua').as_posix())
lua.globals().create=create
lua.execute("assert(create(world,pc,{},code,{X=0,Y=0,Z=80},{Pitch=0,Yaw=25,Roll=0},false,function() end)==actor);assert(fuel and actor.TeamId==1 and not actor.bIsVehicleLocked)")
print('PASS: finished Sky Hauler uses completed vehicle, preserves placement transform and initializes team/fuel/unlocked entry')
