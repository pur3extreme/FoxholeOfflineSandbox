from pathlib import Path
from lupa import LuaRuntime
r=Path(__file__).resolve().parents[1];s=r/'Mods/FoxholeOfflineExplorer/Scripts';l=LuaRuntime(unpack_returned_tuples=True)
l.execute(r'''
FName=function(s)return s end
local function live(t)t=t or {};t.IsValid=function()return not t.dead end;return t end
world=live{GetAddress=function()return 1 end,AuthorityGameMode=live{IsA=function()return true end}}
pc=live{GetAddress=function()return 4 end,IsLocalController=function()return true end,Pawn=live{K2_GetActorLocation=function()return{X=0,Y=0,Z=0}end},Client_ShowHUDNotificationDuration=function()end}
engine=live{GameViewport=live{World=world}}
owner=live{CodeName={ToString=function()return code or 'RiflePillbox' end},GetAddress=function()return 5 end,Health=100,IsA=function(_,kind)return kind=='/Script/War.FoxholeTurret'or kind==bunkerClass end}
component=live{MaximumRange=4000,MinimumRange=500,FiringConeAngle=35,GetAddress=function()return 2 end,GetOwner=function()return owner end,K2_GetComponentLocation=function()return{X=0,Y=0,Z=0}end,K2_GetComponentRotation=function()return{Yaw=90}end}
mesh=live{ProcMeshSections=setmetatable({{ProcVertexBuffer={GetArrayNum=function()return mesh.vertexCount or 0 end}}},{__index={GetArrayNum=function()return 1 end}}),GetAddress=function()return 3 end,ClearMeshSection=function()cleared=(cleared or 0)+1 end,SetCollisionResponseToAllChannels=function()end,SetCollisionEnabled=function()end,SetCastShadow=function()end,SetMeshSectionVisible=function(_,section,value)shown=value end,SetMaterial=function()end}
world.SpawnActor=function()
 spawns=(spawns or 0)+1
 return live{GetAddress=function()return 6 end,SetActorTickEnabled=function()end,SetActorEnableCollision=function()end,K2_DestroyActor=function(self)self.dead=true;destroyed=(destroyed or 0)+1 end,K2_GetComponentsByClass=function(_,cls)if cls:find('PostProcess',1,true)then return{}end;return{{get=function()return mesh end}}end}
end
FindFirstOf=function()return engine end
FindAllOf=function()scans=(scans or 0)+1;return{component}end
StaticFindObject=function(path)if path:find('GameplayStatics',1,true)then return{GetPlayerController=function()return pc end}elseif path:find('KismetTextLibrary',1,true)then return{Conv_StringToText=function(_,s)return s end}elseif path:find('KismetMaterialLibrary',1,true)then return{CreateDynamicMaterialInstance=function()return live{SetScalarParameterValue=function()end}end}elseif path:find('LandscapeProxy',1,true)then return{GetAddress=function()return 7 end}elseif path:find('KismetSystemLibrary',1,true)then return{GetAddress=function()return 4 end}end;return path end
LoadAsset=function()return live{}end
local original=dofile
dofile=function(path)
 if path:find('game-thread-context.lua',1,true)then return function()return{call=function(fn,...)return fn(...)end}end end
 if path:find('day-night.lua',1,true)then return{rangeLimit=function()return night and (nightRadius or 1500) or nil end}end
 if path:find('hotkeys.lua',1,true)then return{bind=function(name,_,_,fn)assert(name=='ToggleAIRanges');binding=fn end}end
 return original(path)
end
package.loadlib=function(_,symbol)assert(symbol=='coverage_mesh');return function(_,_,_,_,_,_,_,radius)draws=(draws or 0)+1;lastRadius=radius;return 1,100 end end
LoopAsync=function(_,fn)timer=fn end
''')
l.globals().path=(Path(s)/'ai-ranges.lua').as_posix()
l.execute("a=dofile(path);a.install(function(s)error(s)end);timer();assert(not scans);a.setActive(not a.active);for i=1,8 do a.poll()end;assert(spawns==1 and draws==1 and lastRadius==4000);a.poll();assert(draws==1);night=true;for i=1,8 do a.poll()end;assert(draws==2 and lastRadius==1500);night=false;for i=1,8 do a.poll()end;assert(draws==3 and lastRadius==4000);a.setActive(not a.active);assert(destroyed==1 and not a.active);local n=scans;timer();assert(scans==n);a.setActive(not a.active);a.poll();owner.Health=0;a.poll();assert(cleared>=2)")
print('PASS: F11 toggle, no work while off, cached coverage, retained results, dynamic night/day range, destruction cleanup')

l.execute("owner.Health=100;code='RiflePillbox';assert(a.category(component,owner)=='anti_infantry');code='MGAIT3';assert(a.category(component,owner)=='anti_infantry');for _,name in ipairs({'ATGunAIT1','ATGunAIT3','ISGPillbox'})do code=name;assert(a.category(component,owner)=='anti_tank')end;code='RiflePillbox';a.setMode('both');a.poll();local n=draws;a.setMode('anti_tank');a.poll();assert(not shown and draws==n);a.setMode('anti_infantry');a.poll();assert(shown and draws==n);a.setMode('none');assert(not a.active);assert(not pcall(a.setMode,'invalid'))")
print('PASS: anti-tank/infantry categories, four menu modes, cached visibility filtering and invalid-mode rejection')

l.execute("code='ATPillbox';assert(a.category(component,owner)=='both');local row={component=component,owner=owner};for _,mode in ipairs({'anti_tank','anti_infantry','both'})do a.filter=mode;assert(a.matches(row))end;a.filter='none';assert(not a.matches(row))")
print('PASS: anti-tank rifle pillbox appears in both target filters and stays hidden in None')

l.execute("local row={component=component,owner=owner};night=true;for _,class in ipairs({'/Script/War.FortTurret','/Script/War.FortTurretMG','/Script/War.FortTurretAT'})do bunkerClass=class;assert(a.isBunker(owner));a.setPowered(false);assert(a.effectiveRange(row,world)==1500);a.setPowered(true);assert(a.effectiveRange(row,world)==2000)end;component.MaximumRange=1800;assert(a.effectiveRange(row,world)==1800);component.MaximumRange=4000;nightRadius=3300;assert(a.effectiveRange(row,world)==4000);night=false;assert(a.effectiveRange(row,world)==4000);night=true;nightRadius=nil;bunkerClass=nil;for _,name in ipairs({'RiflePillbox','MGPillbox','ATPillbox','ISGPillbox'})do code=name;assert(not a.isBunker(owner)and a.effectiveRange(row,world)==1500)end;a.setPowered(false)")
print('PASS: powered rifle/MG/AT bunker night vision, weapon-range cap, unchanged daylight and all pillbox types excluded')
