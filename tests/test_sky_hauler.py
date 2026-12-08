from pathlib import Path
from lupa import LuaRuntime
root=Path(__file__).resolve().parents[1]/'Mods/FoxholeOfflineExplorer/Scripts'
lua=LuaRuntime(unpack_returned_tuples=True)
lua.execute(r"""
live=function() return true end
function name(s) return {ToString=function() return s end,GetComparisonIndex=function() return s=='LargeCrane' and 10 or 20 end} end
FName=name
world={IsValid=live,GetAddress=function() return 1 end,AuthorityGameMode={IsValid=live,IsA=live}}
pc={IsValid=live,IsLocalController=live,HasAuthority=live,Role=3,Pawn={IsValid=live},GetAddress=function() return 2 end}
FindFirstOf=function() return {IsValid=live,GameViewport={IsValid=live,World=world}} end
vehicle={IsValid=live,GetAddress=function() return 1000 end,GetFullName=function() return 'CompletedSkyHauler' end}
sites={};queued={};hooks={};funds={};records={};notifications=0;filled=0
function site(address,code)
 return {IsValid=live,IsA=live,VehicleCodeName=name(code or 'LargeCrane'),GetAddress=function() return address end,OnRep_ResourceRequirements=function() notifications=notifications+1 end}
end
FindAllOf=function(kind) if kind=='SimVehicle' then return {vehicle} end;assert(kind=='RailVehicleBuildSite');return sites end
StaticFindObject=function() return {IsValid=live,GetCDO=function() return {} end} end
ExecuteInGameThread=function(fn) queued[#queued+1]=fn end
RegisterHook=function(path,pre,post) hooks={pre=pre,post=post} end
package.loadlib=function(path,symbol)
 assert(symbol=='fund_rail_site')
 return function(w,p,s,v,r,amount)
  assert(w==1 and p==2 and v==10 and r==20)
  funds[#funds+1]={site=s,amount=amount}
  if amount==1 then return 1,0,249,1 end
  return 2,1000,0,250
 end
end
dofile=function(path)
 if path:find('game%-thread%-context.lua') then return function() return {call=function(fn,...) return fn(...) end} end end
 if path:find('deletion%-target.lua') then return deletionTarget end
 if path:find('sky%-hauler%-controls.lua') then return {} end
 if path:find('native%-controls.lua') then return function() return {blueprint=function() return blueprint or false end,actor=function(...)return testPicker.actor(...)end} end end
 if path:find('vehicle%-placement.lua') then return {fillFuel=function() filled=filled+1 end,spawned={}} end
 if path:find('building%-saves.lua') then return {record=function(w,a,c,b) assert(not b);records[#records+1]=a end} end
 error(path)
end
function drain() local q=queued;queued={};for _,fn in ipairs(q) do fn() end end
""")
lua.globals().deletionTarget=lua.execute((root/'deletion-target.lua').read_text())
api=lua.execute((root/'sky-hauler.lua').read_text(),name='@'+(root/'sky-hauler.lua').as_posix());lua.globals().api=api
lua.execute(r"""
api.install(function() end)
local ctx={get=function() return pc end}
local old=site(101);sites={old};hooks.pre(ctx)
local fresh=site(102);sites={old,fresh,site(103,'Locomotive')};hooks.post(ctx)
assert(#funds==0 and #queued==1,'Funding must wait until native placement completes')
drain();assert(#funds==1 and funds[1].site==102 and funds[1].amount==250 and filled==1 and #records==1)
blueprint=true;hooks.pre(ctx);sites[#sites+1]=site(104);hooks.post(ctx);blueprint=false;drain()
assert(#funds==2 and funds[2].site==104 and funds[2].amount==1 and notifications==1 and #records==1)
hooks.pre(ctx);hooks.post(ctx);drain();assert(#funds==2,'Failed placement funded an old site')
world.NetDriver={IsValid=live};hooks.pre(ctx);sites[#sites+1]=site(105);hooks.post(ctx);drain();assert(#funds==2)
assert(not pcall(api.fund,world,pc,site(106),false,function() end))
world.NetDriver=nil;pc.Pawn.GetAddress=function()return 3 end
local crane={IsValid=live,IsA=function() return true end,GetAddress=function() return 500 end,GetFullName=function() return 'BPLargeCrane_C test' end}
local picker={actor=function(_,vehicles,only,eligible) if eligible(crane)then return crane end end}
testPicker=picker
_G.FoxholeVehiclePlacement={spawned={}}
assert(api.deleteTarget(pc,picker)==nil,'Untracked vehicle deletion allowed')
_G.FoxholeVehiclePlacement.spawned[500]={actor=crane,world=world}
assert(api.deleteTarget(pc,picker)==crane)
_G.FoxholeVehicleEntry={character={IsValid=live,CurrentVehicle=crane}}
assert(api.deleteTarget(pc,picker)==nil,'Occupied crane deletion allowed')

""")
print('PASS: new Sky Hauler rail sites only; deferred native funding; 250 PCONS completion; P captures one-PCON blueprint; failed placement and network refusal')
