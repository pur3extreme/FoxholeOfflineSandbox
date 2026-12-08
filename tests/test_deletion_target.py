from pathlib import Path
from lupa import LuaRuntime
p=Path(__file__).resolve().parents[1]/'Mods/FoxholeOfflineExplorer/Scripts/deletion-target.lua'
l=LuaRuntime();l.execute('''
local function obj(id,kind)return {IsValid=function()return true end,GetAddress=function()return id end,IsA=function(_,s)return kind==s end}end
world=obj(1);world.AuthorityGameMode=obj(2,'/Script/War.SimGameMode')
pc=obj(3);pc.Role=3;pc.IsLocalController=function()return true end;pc.HasAuthority=pc.IsLocalController;pc.Pawn=obj(4)
FindFirstOf=function()return {IsValid=function()return true end,GameViewport={IsValid=function()return true end,World=world}}end
vehicle=obj(10,'/Script/War.SimVehicle');building=obj(20);runway=obj(30,'/Script/War.AircraftRunway');scenery=obj(40)
FoxholeBuildingSaves={world=world,entries={{actor=building},{actor=runway},{actor=scenery,protected=true}}}
FoxholeVehiclePlacement={spawned={[10]={actor=vehicle,world=world}}}
vehicles={vehicle};structures={runway,scenery,building}
native={actor=function(_,inc,only,eligible)
 for _,a in ipairs(only and vehicles or structures)do if eligible(a)then return a end end
end}
''');l.globals().select=l.execute(p.read_text(),name='@'+p.as_posix());l.execute('''
assert(select(pc,native)==vehicle,'Vehicle on runway must take priority')
vehicles={};assert(select(pc,native)==building,'Protected runway/scenery must be skipped')
FoxholeBuildingSaves.entries={{actor=runway},{actor=scenery,protected=true}};assert(select(pc,native)==nil,'No region structures deletable')
vehicles={vehicle};FoxholeVehiclePlacement.spawned={};assert(select(pc,native)==nil,'Untracked region vehicles protected')
FoxholeVehiclePlacement.spawned={[10]={actor=vehicle,world=world}};pc.Pawn=vehicle;assert(select(pc,native)==nil,'Occupied vehicle protected')
world.NetDriver={IsValid=function()return true end};assert(select(pc,native)==nil,'Online deletion forbidden')
''');print('PASS: vehicle priority, sandbox-only deletion, runway/scenery and occupied vehicle protection')
