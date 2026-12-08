from pathlib import Path
from lupa import LuaRuntime
p=Path(__file__).resolve().parents[1]/'Mods/FoxholeOfflineExplorer/Scripts/runway-restoration.lua'
l=LuaRuntime();l.execute(r'''
local function valid()return true end
world={IsValid=valid,GetAddress=function()return 1 end,GetFullName=function()return 'World /Map/A.A' end,AuthorityGameMode={IsValid=valid,IsA=function()return true end}}
pc={IsValid=valid,IsLocalController=valid,HasAuthority=valid,Role=3,Pawn={TeamId=2}}
local function ruin(name,code)
 return {HasAuthority=valid,RootComponent={IsValid=valid},IsValid=valid,GetFullName=function()return name end,CodeName={ToString=function()return code end},
 K2_GetActorLocation=function()return {X=10,Y=20,Z=30}end,K2_GetActorRotation=function()return {Pitch=0,Yaw=90,Roll=0}end,
 GetActorScale3D=function()return {X=2,Y=3,Z=4}end,K2_DestroyActor=function(self)self.destroyed=true end}
end
source=ruin('/Map/A.A:PersistentLevel.Runway','AircraftRunwayDestroyed')
duplicate=ruin('/Map/A.A:PersistentLevel.Duplicate','AircraftRunwayDestroyed')
other=ruin('/Map/B.B:PersistentLevel.Runway','AircraftRunwayDestroyed')
scenery=ruin('/Map/A.A:PersistentLevel.House','House')
actor={ConcreteSettler={},OnRep_UsingDryPhysMat=function(self)assert(self.bUsingDryPhysMat and self.ConcreteSettler.StartTimeDateTimeTicks==1 and self.ConcreteSettler.bEnabled);dryApplied=true end,IsValid=valid,GetAddress=function()return 4 end,GetFullName=function()return 'finished' end,
 SetActorScale3D=function(_,s)assert(s.X==2 and s.Y==3 and s.Z==4);scaled=true end,K2_DestroyActor=function()rolledBack=true end}
cls={IsValid=valid,GetAddress=function()return 3 end,GetCDO=function()return {IsA=function()return true end}end}
StaticFindObject=function(path)assert(path:find('BPAircraftRunwayT2.BPAircraftRunwayT2_C',1,true));return cls end
FindAllOf=function(c)if c=='Structure' then local rows={};for _,a in ipairs({source,duplicate,other,scenery})do if not a.destroyed then rows[#rows+1]=a end end;return rows end;assert(c=='AircraftRunway');return {actor}end
package.loadlib=function(_,s)if s=='spawn_deferred' then return function(w,c,x,y,z,p,yaw,r,owner)assert(w==1 and c==3 and x==10 and y==20 and z==30 and yaw==90 and owner==0);return 4 end end;assert(s=='finish_connector');return function()return fail and 0 or 1 end end
dofile=function(path)if path:find('game%-thread%-context')then return function()return {call=function(f,...)return f(...)end}end end;return function(a,p)assert(a.TeamId==2);visuals=true end end
''');l.globals().api=l.execute(p.read_text(),name='@'+p.as_posix())
l.execute('''assert(api.apply(world,pc,function()end)==1);assert(source.destroyed and duplicate.destroyed and not other.destroyed and not scenery.destroyed and scaled and visuals and dryApplied)
assert(api.apply(world,pc,function()end)==0,'Repeated recovery must not duplicate runway')
source.destroyed=false;source.RootComponent=nil;assert(api.apply(world,pc,function()end)==0,'Destroyed backing actor without root must not spawn a runway at origin');source.RootComponent={IsValid=function()return true end};fail=true;assert(not pcall(api.apply,world,pc,function()end));assert(rolledBack and not source.destroyed,'Failed replacement must retain ruin')
world.NetDriver={IsValid=function()return true end};assert(not pcall(api.apply,world,pc,function()end),'Online world must reject repair')
''');print('PASS: local map runway restoration, transform preservation, idempotency, rollback and online rejection')
