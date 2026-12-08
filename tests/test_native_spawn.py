from pathlib import Path
from lupa import LuaRuntime
lua=LuaRuntime(unpack_returned_tuples=True)
source=Path(r'E:\Foxhole\UE4SSOfflineExplorer\Mods\FoxholeOfflineExplorer\Scripts\native-spawn.lua').read_text()
lua.globals().spawn=lua.execute(source, name="@E:/Foxhole/UE4SSOfflineExplorer/Mods/FoxholeOfflineExplorer/Scripts/native-spawn.lua")
lua.globals().create=lua.execute(Path(r'E:\Foxhole\UE4SSOfflineExplorer\Mods\FoxholeOfflineExplorer\Scripts\structure-create.lua').read_text(), name='@E:/Foxhole/UE4SSOfflineExplorer/Mods/FoxholeOfflineExplorer/Scripts/structure-create.lua')
lua.globals().shapes=lua.execute(Path(r'E:\Foxhole\UE4SSOfflineExplorer\Mods\FoxholeOfflineExplorer\Scripts\connector-shape.lua').read_text(), name='@E:/Foxhole/UE4SSOfflineExplorer/Mods/FoxholeOfflineExplorer/Scripts/connector-shape.lua')
lua.execute('''
local result=0
local tx,ty,tz=0,0,0
local live={IsValid=function() return true end,GetAddress=function() return 666 end}
local code={ToString=function() return 'StorageBox' end,GetComparisonIndex=function() return 4028 end}
local cdo={IsValid=live.IsValid,GetAddress=live.GetAddress,CodeName=code,GetClass=function() return live end}
local pc={IsLocalController=function() return true end,HasAuthority=function() return true end,Role=3,GetAddress=function() return 123 end,BuildGhost={IsValid=live.IsValid,CDO=cdo}}
local world={GetAddress=function() return 777 end,IsValid=live.IsValid,AuthorityGameMode={IsValid=live.IsValid,IsA=function() return true end}}
local calls=0
world.SpawnActor=function(self,cls,p,r) calls=calls+1; last=p; return {IsValid=live.IsValid,GetFullName=function() return 'box' end,GetAddress=function() return 999 end,K2_DestroyActor=function() sourceDestroyed=true end} end
local loc={X=321,Y=-654,Z=98,GetStructAddress=function() return 456 end}
local arg={GetStructAddress=function() return 789 end}
dofile=function(path) if path:find('base%-requirements.lua') then return {apply=function() end} end; if path:find('structure%-visuals.lua') then return function() end end; if path:find('connector%-shape.lua') then return shapes end; if path:find('structure%-create.lua') then return create end; if path:find('building%-saves.lua') then return {record=function() recorded=(recorded or 0)+1 end} end; return function() end end
package.loadlib=function(path,symbol)
 if symbol=='read_connector' then return function() local p,r=arg.TargetLocation,arg.TargetRotation; if not p then return -1 end; return arg.SocketIndex,p.X,p.Y,p.Z,r.Pitch,r.Yaw,r.Roll,arg.CustomData,arg.Flags end end
 return function() return result,79,tx,ty,tz,0,0,0,0 end
end
local function run() spawn(world,pc,code,loc,30,0,arg,arg,arg,false,function() end) end
run(); assert(last.X==321 and last.Y==-654 and last.Z==98)
tx,ty,tz=10,20,30; run(); assert(last.X==10 and last.Y==20 and last.Z==30)
local site={OnRep_MigratedModificationMask=function() end,OnRep_IsUpgrade=function() end,IsValid=live.IsValid,GetAddress=function() return 555 end,GetFullName=function() return 'blueprint' end}
FindAllOf=function() return {site} end
StaticFindObject=function(path)
 if path:find('KismetMathLibrary') then return {MakeTransform=function() return {} end} end
 if path:find('GameplayStatics') then return {FinishSpawningActor=function(_,actor) assert(actor==site); finished=true end} end
 return {IsValid=live.IsValid,GetAddress=function() return 666 end}
end
pc.Pawn={TeamId=0}
cdo.BuildSiteClass=nil
local originalLoader=package.loadlib
package.loadlib=function(path,symbol)
 if symbol=='initialize_blueprint' then return function(address,default)
  assert(address==555 and default==666 and not finished)
  assert(site.StructureBeingBuiltCodeName==code and site.TeamId==0)
  nativeInitialized=true; return 1
 end end
 if symbol=='finish_connector' then return function(address,x,y,z,p,yaw,r)
  assert(address==555 and nativeInitialized and x==10 and y==20 and z==30)
  finished=true;return 1
 end end
 if symbol=='spawn_deferred' then return function() return 555 end end
 return originalLoader(path,symbol)
end
local ghost=pc.BuildGhost; pc.BuildGhost=nil; _G.FoxholeBuildSandbox={saved={{object=cdo}}}; spawn(world,pc,code,loc,30,0,arg,arg,arg,true,function() end); pc.BuildGhost=ghost
assert(nativeInitialized and not sourceDestroyed and calls==2); assert(finished and site.StructureBeingBuiltCodeName==code and site.TeamId==0,'Blueprint initialized before finish')
local configured={IsValid=live.IsValid,GetAddress=function() return 556 end,ConnectorConfiguration={TargetLocation={},TargetRotation={}},GetFullName=function() return 'curved track' end,K2_DestroyActor=function() end}
local spline={IsValid=live.IsValid,GetAddress=function() return 557 end,GetOwner=function() return configured end}
FindAllOf=function(cls) if cls=='BuildableStructure' then return {configured} end; if cls=='SplineConnectorComponent' then return {spline} end; return {} end
package.loadlib=function(path,symbol) if symbol=='spawn_deferred' then return function() return 556 end end; if symbol=='finish_connector' then return function(address,x,y,z,p,yaw,r) assert(address==556 and x==10 and y==20 and z==30); assert(configured.ConnectorConfiguration.TargetLocation.X==1800 and configured.ConnectorConfiguration.TargetRotation.Yaw==45); shapeFinished=true; return 1 end end; if symbol=='rebuild_connector' then return function(address,component) assert(address==556 and component==557); rebuilt=true; return 1 end end; return originalLoader(path,symbol) end
local previousFind=StaticFindObject
StaticFindObject=function(path)
 if path:find('GameplayStatics') then return {FinishSpawningActor=function(_,actor)
   assert(actor==configured and actor.ConnectorConfiguration.TargetLocation.X==1800 and actor.ConnectorConfiguration.TargetRotation.Yaw==45)
   assert(actor.ConnectorConfiguration.SocketIndex==0 and actor.ConnectorConfiguration.Flags==3 and actor.ConnectorConfiguration.CustomData==9)
   shapeFinished=true
 end} end
 return previousFind(path)
end
arg.SocketIndex=0; arg.TargetLocation={X=1800,Y=700,Z=20}; arg.TargetRotation={Pitch=2,Yaw=45,Roll=0}; arg.Flags=3; arg.CustomData=9
run(); assert(shapeFinished and rebuilt and calls==2,'Custom geometry must use deferred construction and native profile rebuild')
arg.SocketIndex=-1
result=1; run(); assert(calls==2,'Invalid native placement must not spawn')
world.NetDriver=live; assert(not pcall(run)); assert(calls==2,'Network world must not spawn')
''')
print('PASS: request-transform fallback, validated transform, invalid placement, network refusal')









