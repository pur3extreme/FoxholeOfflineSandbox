from pathlib import Path
from lupa import LuaRuntime
root=Path(__file__).resolve().parents[1]/'Mods/FoxholeOfflineExplorer/Scripts'
lua=LuaRuntime(unpack_returned_tuples=True)
lua.execute(r"""
live=function() return true end
function array(items)
 items.ForEach=function(self,callback) for i,v in ipairs(self) do callback(i,{get=function() return v end}) end end
 items.GetArrayNum=function(self) return #self end
 return items
end
names={};namecodes={};nextName=0
function FName(s)
 if not namecodes[s] then nextName=nextName+1;namecodes[s]=nextName;names[nextName]=s end
 return {ToString=function() return s end,GetComparisonIndex=function() return namecodes[s] end}
end
world={IsValid=live,GetAddress=function() return 1 end};pc={IsValid=live,GetAddress=function() return 2 end}
c={IsValid=live,GetAddress=function() return 3 end,Items=array({}),Configs=array({{Type=1,QuantityLimit=32000,TotalQuantityLimit=1000,ValidEntriesOverride=array({FName('FacilityMaterials1'),FName('FacilityMaterials2')})}})}
c.OnRep_Items=function() refreshes=(refreshes or 0)+1 end
actor={IsValid=live,GenericStockpileComponent=c}
StaticFindObject=function() return {GetAddress=function() return 4 end} end
local bridge={}
bridge.known_item=function(index) return names[index]=='NotAnItem' and 0 or 1 end
bridge.stockpile_set=function(w,p,component,entry,index,number,amount)
 assert(w==1 and p==2 and component==3 and entry==4)
 local code=names[index]
 for i,v in ipairs(c.Items) do if v.CodeName:ToString()==code then table.remove(c.Items,i);break end end
 if amount>0 then c.Items[#c.Items+1]={CodeName=FName(code),Quantity=amount} end
 return 1
end
bridge.quantity_reset=function() return 1 end
bridge.quantity_dialog=function(maximum,initial) popupMax=maximum;popupDefault=initial;return 1 end
bridge.quantity_result=function() return popupState or 1,popupAmount or 0 end
bridge.quantity_cancel=function() popupState=3;return 1 end
bridge.inventory_screen=function() return 25 end
bridge.slot_event=function() return 0,'' end
bridge.request_event=function() return 0,'' end
bridge.inventory_event=function() return 0,'' end
package.loadlib=function(path,symbol) assert(bridge[symbol],'Unexpected native call '..symbol);return bridge[symbol] end
dofile=function(path) if path:find('game%-thread%-context.lua') then return function() return {call=function(fn,...) return fn(...) end} end end;error(path) end
FoxholeGameThreadRuntime={bindings={{key=49,held=false}},queue={}}
ExecuteInGameThread=function(fn) table.insert(FoxholeGameThreadRuntime.queue,fn) end
""")
api=lua.execute((root/'building-inventory.lua').read_text(),name='@'+(root/'building-inventory.lua').as_posix());lua.globals().api=api
lua.execute('c.GetOwner=function() return actor end;api.refreshVisuals=function() visualRefreshes=(visualRefreshes or 0)+1 end')
lua.execute(r"""
assert(api.limit(c,'FacilityMaterials1')==1000)
api.set(world,pc,c,'FacilityMaterials1',400)
assert(api.limit(c,'FacilityMaterials2')==600)
assert(not pcall(api.set,world,pc,c,'FacilityMaterials2',601))
local data=api.capture(actor);assert(#data.items==1 and data.items[1].amount==400)
api.apply(actor,{items={{code='FacilityMaterials2',amount=750}}},world,pc)
assert(#c.Items==1 and c.Items[1].CodeName:ToString()=='FacilityMaterials2' and c.Items[1].Quantity==750)
assert(not pcall(api.apply,actor,{items={{code='FacilityMaterials1',amount=600},{code='FacilityMaterials2',amount=600}}},world,pc))
assert(c.Items[1].Quantity==750,'Rejected restore changed existing resources')
api.set(world,pc,c,'FacilityMaterials2',0);assert(#c.Items==0)
assert(not pcall(api.validate,{items={{code='A',amount=1},{code='A',amount=2}}}))
assert(not pcall(api.validate,{items={[2]={code='A',amount=1}}}))
local null={};assert(not pcall(api.validate,{items=null},null))
assert(not pcall(api.validate,{items={{code='A',amount=-1}}}))
assert(not pcall(api.validate,{items={{code='A',amount=0.5}}}))
assert(not pcall(api.validate,{items={{code='A',amount=32768}}}))
assert(not pcall(api.limit,c,'NotAnItem'))
api.active={world=world,pc=pc,actor=actor,component=c,screen=25};api.log=function() end
api.prompt('FacilityMaterials1');assert(popupMax==1000 and popupDefault==250)
assert(#FoxholeGameThreadRuntime.bindings==1,'Input list changed inside key dispatch')
FoxholeGameThreadRuntime.queue[1]();FoxholeGameThreadRuntime.queue={}
assert(#FoxholeGameThreadRuntime.bindings==0)
popupState=2;popupAmount=300;api.poll()
assert(c.Items[1].Quantity==300 and #FoxholeGameThreadRuntime.bindings==1 and FoxholeGameThreadRuntime.bindings[1].held)
api.prompt('FacilityMaterials2');FoxholeGameThreadRuntime.queue[1]();FoxholeGameThreadRuntime.queue={}
popupState=3;api.poll();assert(#c.Items==1 and c.Items[1].Quantity==300 and #FoxholeGameThreadRuntime.bindings==1)
""")
lua.execute(r"""
world.AuthorityGameMode={IsValid=live,IsA=live}
pc.IsLocalController=live;pc.HasAuthority=live
local pawn={IsValid=live,Role=3,GetAddress=function() return 99 end,CharacterActivityStateInternal=25}
pc.Pawn=pawn
pawn.GetCurrentMontage=function() return currentMontage end
pawn.StopAnimMontage=function(_,m) assert(m==currentMontage);currentMontage=nil;stoppedMontages=(stoppedMontages or 0)+1 end
local active={world=world,pc=pc,pawn=pawn}
pc.ServerCancelRetrieval=function() cancelCalls=(cancelCalls or 0)+1 end
pawn.OnRep_CharacterActivityState=function() activityRefreshes=(activityRefreshes or 0)+1 end
assert(api.clearRetrieval(active) and pawn.CharacterActivityStateInternal==0 and cancelCalls==1 and activityRefreshes==1)
for _,state in ipairs({0,3,4,55}) do pawn.CharacterActivityStateInternal=state;assert(not api.clearRetrieval(active) and pawn.CharacterActivityStateInternal==state) end
pawn.CharacterActivityStateInternal=25;pawn.CurrentVehicle={IsValid=live}
assert(not api.clearRetrieval(active) and pawn.CharacterActivityStateInternal==25)
pawn.CurrentVehicle=nil;world.NetDriver={IsValid=live}
assert(not api.clearRetrieval(active) and pawn.CharacterActivityStateInternal==25)
world.NetDriver=nil;active.pawn={IsValid=live,GetAddress=function() return 100 end}
assert(not api.clearRetrieval(active) and pawn.CharacterActivityStateInternal==25)
world.NetDriver=nil;active.pawn=pawn;pawn.CharacterActivityStateInternal=0
currentMontage={IsValid=live,GetFullName=function() return 'AnimMontage /Game/Animation/Character/NWP_NoWeapon/NWP_Tinkering.NWP_Tinkering' end}
assert(api.clearRetrieval(active) and currentMontage==nil and stoppedMontages==1)
currentMontage={IsValid=live,GetFullName=function() return 'AnimMontage Firing' end}
assert(not api.clearRetrieval(active) and currentMontage~=nil)
assert(cancelCalls==1,'Cleanup touched an unrelated activity, vehicle, network world or replacement pawn')
""")
print('PASS: resource limits, total capacity, zero removal, capture/restore, invalid data refusal, quarter-capacity popup, cancellation and safe input suspension')
