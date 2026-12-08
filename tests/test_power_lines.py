from pathlib import Path
from lupa import LuaRuntime
root=Path(__file__).resolve().parents[1]/'Mods/FoxholeOfflineExplorer/Scripts'
lua=LuaRuntime(unpack_returned_tuples=True)
lua.globals().power=lua.execute((root/'power-lines.lua').read_text(encoding='utf-8-sig'),name='@'+(root/'power-lines.lua').as_posix())
lua.globals().planner=lua.execute((root/'planner-layout.lua').read_text(),name='@'+(root/'planner-layout.lua').as_posix())
lua.execute('''
local rows=planner.decode({version='1.0.5',entities={{key='power_pole',x=0,y=0,rotation=90},{key='power_pole',x=160,y=0,rotation=90},{key='power_line',x=0,y=0,width=160,rotation=0}}})
local a,b=power.previewEndpoints(rows,rows[3],planner.catalog)
assert(a.Z>600 and b.Z>600,'Preview cable must use elevated native power sockets')
assert(math.abs(a.Y-rows[1].position.Y-44.53144)<.01,'Socket offsets must rotate with their structures')
local function component()
 return {SetMobility=function() end,K2_SetWorldLocation=function(self,p) self.position=p end}
end
local front,back=component(),component()
local cable={EndLocation={X=10,Y=0,Z=0},SetMobility=function() end,K2_AttachToComponent=function(self,c) self.start=c end,SetAttachEndToComponent=function(self,c) self.finish=c end,
 SetHiddenInGame=function(self,value) self.hidden=value end,SetVisibility=function(self,value) self.visible=value end,SetComponentTickEnabled=function(self,value) self.tick=value end,Activate=function(self) self.active=true end}
cable.IsValid=function() return true end
local line={IsValid=function() return true end,IsA=function() return true end,FrontSocket=front,BackSocket=back,Cable=cable,K2_GetActorLocation=function() return {X=0,Y=0,Z=0} end}
FName=function(s) return s end
local first={position={X=10,Y=0,Z=620}},last
last={position={X=510,Y=0,Z=620}}
assert(power.configure(line,{}, {TargetLocation={X=500,Y=0,Z=0}},nil,{first,last}))
assert(front.position.Z==620 and back.position.Z==620 and cable.start==front and cable.finish==back)
assert(cable.CableLength==510 and cable.EndLocation.X==0 and cable.bAttachStart and cable.bAttachEnd and cable.tick and cable.visible and not cable.hidden)

local function live(t) t.IsValid=function() return true end;return t end
local left=live{GetAddress=function() return 1 end};local right=live{GetAddress=function() return 2 end}
local firstSocket=live{GetOwner=function() return left end};local lastSocket=live{GetOwner=function() return right end}
local world=live{GetAddress=function() return 99 end,AuthorityGameMode=live{IsA=function() return true end}}
local pc=live{Role=3,IsLocalController=function() return true end,HasAuthority=function() return true end}
local ghost=live{GetAddress=function() return 88 end,CDO=live{CodeName={ToString=function() return 'PowerLine' end}},
 MainSplineConnector=live{K2_GetComponentLocation=function() return {X=0,Y=0,Z=600} end},
 ManualConnectorSocket=live{K2_GetComponentLocation=function() return {X=500,Y=0,Z=600} end}}
pc.BuildGhost=ghost
local now=1000;power.clock=function() return now end
power.sockets=function() return {{component=firstSocket,position={X=0,Y=0,Z=600}},{component=lastSocket,position={X=500,Y=0,Z=600}}} end
FindFirstOf=function() return {GameViewport={World=world}} end
power.connect=function(w,c,a,b) assert(w==world and c==pc and a==left and b==right); completions=(completions or 0)+1 end
power.poll(world,pc);assert(power.draft and power.draft.first and power.draft.last)
pc.BuildGhost=nil;power.finishDraft(function() end);power.finishDraft(function() end);assert(completions==1,'A completed ghost must produce one cable, even after its actor disappears')
pc.BuildGhost=ghost;power.poll(world,pc);now=1300;power.finishDraft(function() end);assert(completions==1,'An expired/cancelled ghost must not create a cable')
local target={X=0,Y=0,Z=600}
local pole=live{PowerSocket=live{K2_GetComponentLocation=function() return target end},GetFName=function() return {ToString=function() return 'Pole' end} end}
local function wire(id,a,b)
 local ending=live{K2_GetComponentLocation=function() return b end}
 local cable=live{K2_GetComponentLocation=function() return a end,GetAttachedComponent=function() return ending end}
 return live{Cable=cable,GetAddress=function() return id end,K2_DestroyActor=function(self) self.dead=true;self.IsValid=function() return false end end}
end
local a=wire(1,target,{X=500,Y=0,Z=600});local b=wire(2,{X=-500,Y=0,Z=600},target)
local crossing=wire(3,{X=-100,Y=0,Z=600},{X=100,Y=0,Z=600});local blueprint=wire(4,target,target)
local cdo=live{CodeName={ToString=function() return 'PowerLine' end}}
local saves={entries={{actor=a,cdo=cdo,order=1},{actor=b,cdo=cdo,order=2},{actor=crossing,cdo=cdo,order=3},{actor=blueprint,cdo=cdo,order=4,blueprint=true}}}
saves.forget=function(actor) for i=#saves.entries,1,-1 do if saves.entries[i].actor==actor then table.remove(saves.entries,i);costUpdates=(costUpdates or 0)+1 end end end
local realDofile=dofile;dofile=function(path) if path:find('building%-saves.lua') then return saves end;return realDofile(path) end
assert(power.disconnect(world,pole,function() end)==2)
assert(a.dead and b.dead and not crossing.dead and not blueprint.dead)
assert(#saves.entries==2 and saves.entries[1].order==3 and saves.entries[2].order==4 and costUpdates==2,'Disconnect must remove save entries/costs and retain unrelated creation order')
assert(power.disconnect(world,pole,function() end)==0,'Repeated Disconnect All must be harmless')
saves.busy=true;assert(power.disconnect(world,pole,function() end)==0)

''')
print('PASS: socket-height preview, native cables, exactly-once ghost completion; Disconnect All removes both endpoint directions, preserves unrelated wires/order and updates save/cost records')
