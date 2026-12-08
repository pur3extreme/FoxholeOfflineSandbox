from pathlib import Path
from lupa import LuaRuntime
root=Path(__file__).resolve().parents[1]
lua=LuaRuntime()
lua.execute("""
local original=dofile
dofile=function(path)
 if path:find('game%-thread%-context') then return function() return {call=function(fn,...) return fn(...) end} end end
 return original(path)
end
package.loadlib=function(_,symbol) return function(...)
 if symbol=='explorer_ui_text_color' then local p={...};assert(p[6]==1,'Slate text alpha must be explicitly opaque');nativeColor=true end
 return 1
end end
LoadAsset=function() return {IsValid=function() return true end,GetAddress=function() return 77 end} end
""")
lua.globals().costs=lua.execute((root/'Mods/FoxholeOfflineExplorer/Scripts/build-costs.lua').read_text(),name='@'+str(root/'Mods/FoxholeOfflineExplorer/Scripts/build-costs.lua'))
lua.execute('''
local function obj(t) t=t or {}; t.IsValid=function() return true end; return t end
local function entry(code,blueprint)
 return {actor=obj(),cdo=obj{CodeName={ToString=function() return code end}},blueprint=blueprint}
end
local a,b=entry('StorageBox'),entry('StorageBox',true)
local r=costs.refresh({a,b}); assert(r.count==2 and r.blueprints==1 and r.materials.Cloth==50 and r.unknown==0)
b.actor.IsValid=function() return false end
r=costs.refresh({a,b}); assert(r.count==1 and r.materials.Cloth==25)
r=costs.refresh({entry('NotARealStructure')}); assert(r.unknown==1 and next(r.materials)==nil)
a.cdo.bIsConnector=true; r=costs.refresh({a}); assert(r.variable==1 and not costs.text:find('Standard%-size estimate'))
r=costs.refresh({}); assert(r.count==0 and next(r.materials)==nil)
''')
lua.execute('''
local catalog
for i=1,20 do local name,value=debug.getupvalue(costs.calculate,i); if name=='catalog' then catalog=value; break end end
assert(catalog); catalog.TestMulti={Cloth=10,Metal=3}
local cdo={IsValid=function() return true end,CodeName={ToString=function() return 'TestMulti' end}}
local actor={IsValid=function() return true end}
local r=costs.calculate({{actor=actor,cdo=cdo},{actor=actor,cdo=cdo}})
assert(r.materials.Cloth==20 and r.materials.Metal==6)
''')
print('PASS: full recipes, multiple materials, blueprint counts, deletion, unknown/variable costs, empty world')

lua.execute("""
local function live(t) t=t or {};t.IsValid=function() return true end;return t end
world=live{GetAddress=function() return 1 end,AuthorityGameMode=live{IsA=function() return true end}}
pc=live{IsLocalController=function() return true end,HasAuthority=function() return true end,Role=3}
engine=live{GameViewport=live{World=world}}
FindFirstOf=function() return engine end
StaticFindObject=function(path)
 if path:find('WidgetLayoutLibrary') then return {GetViewportSize=function() return {X=viewWidth or 1920,Y=viewHeight or 1080} end,GetViewportScale=function() return viewScale or 1 end} end
 if path:find('GameplayStatics') then return {GetPlayerController=function() return pc end} end
 if path:find('KismetTextLibrary') then return {Conv_StringToText=function(_,text) return text end} end
 return {path=path,GetAddress=function() return 99 end}
end
local objects={}
StaticConstructObject=function(class,outer)
 local obj=live{Font={},outer=outer,class=class.path,GetAddress=function() return #objects+1 end}
 for _,method in ipairs({'SetAutoWrapText','RemoveFromParent','SetOwningPlayer','SetContent','SetBrushColor','SetPadding','SetColorAndOpacity','SetVisibility','AddToViewport','SetAnchorsInViewport','SetAlignmentInViewport','SetDesiredSizeInViewport','SetPositionInViewport'}) do
  obj[method]=function(self,value) self[method..'Value']=value end
 end
 obj.IsInViewport=function(self) return self.inViewport~=false end
 obj.GetVisibility=function(self) return self.SetVisibilityValue end
 obj.SetText=function(self,text) self.text=text;writes=(writes or 0)+1 end
 objects[#objects+1]=obj;return obj
end
RegisterHook=function(path,fn) assert(path=='/Script/UMG.UserWidget:Destruct');removalHook=fn end
local timers={}
LoopAsync=function(delay,fn) timers[#timers+1]={delay=delay,fn=fn};overlayTimers=timers end
costs.install(function() end)
assert(nativeColor)
assert(costs.widget.AddToViewportValue==50 and costs.widget.SetVisibilityValue==3)
assert(costs.widget.SetAnchorsInViewportValue==nil,'Avoid unsupported nested anchor marshalling')
assert(costs.widget.SetPositionInViewportValue.X==1904 and math.abs(costs.widget.SetPositionInViewportValue.Y-407.2)<.001)
assert(costs.label.SetAutoWrapTextValue==true)
assert(costs.widget.SetDesiredSizeInViewportValue.X==230)
local before=writes;costs.install(function() end);assert(writes==before)
costs.refresh({});assert(writes==before+1 and costs.label.text:find('No placed structures'))
local previous=costs.widget;previous.IsValid=function() return false end
local calculate=costs.calculate;costs.calculate=function() error('Recreating UI must not recalculate totals') end
costs.install(function() end);assert(costs.widget~=previous and costs.label.text==costs.text,'Dead viewport widgets must be recreated using cached totals')
viewWidth=1280;viewHeight=720;viewScale=.8
costs.updateLayout();assert(costs.widget.SetPositionInViewportValue.X==1280-16*.8,'Resize must preserve the right margin')
costs.widget.inViewport=false;costs.widget.SetVisibilityValue=1
local before=writes;costs.updateLayout();assert(costs.widget.AddToViewportValue==50 and costs.widget.SetVisibilityValue==3)
assert(writes==before,'Visibility repair must reuse cached totals without text regeneration')
costs.widget.inViewport=true
local current=costs.widget;current.GetAddress=function() return 123 end
local beforeTimers=#overlayTimers;removalHook({get=function() return current end})
assert(#overlayTimers==beforeTimers+1,'Removal should schedule prompt recovery after native destruction')
costs.widget.inViewport=false;assert(overlayTimers[#overlayTimers].fn()==true)
assert(costs.widget.SetVisibilityValue==3)
local count=#overlayTimers;costs.install(function() end);assert(#overlayTimers==count,'Overlay monitor must be installed only once')
costs.calculate=calculate
local calculations=0
costs.calculate=function(entries) calculations=calculations+1;return calculate(entries) end
local placed={actor=live(),blueprint=true,cdo=live{CodeName={ToString=function() return 'StorageBox' end}}}
FoxholeBuildingSaves={world=world,entries={placed}}
costs.refresh(FoxholeBuildingSaves.entries)
assert(costs.totals.count==1)
local nextWorld=live{GetAddress=function() return 2 end,AuthorityGameMode=world.AuthorityGameMode}
engine.GameViewport.World=nextWorld
costs.maintain()
assert(costs.totals.count==0 and costs.label.text:find('No placed structures'))
assert(#FoxholeBuildingSaves.entries==1,'UI refresh must not mutate placement tracking')
costs.maintain()
assert(calculations==2,'Only the region transition should recalculate')
FoxholeBuildingSaves=nil
costs.calculate=calculate
""")
print('PASS: retained viewport display, right-side anchoring, non-interactive panel, independent removal recovery, cached totals, single overlay monitor')

# Every resource used by a standard recipe must have a readable display name.
import json
catalog=json.loads((root/'Mods/FoxholeOfflineExplorer/Scripts/structure-costs.json').read_text())['costs']
for code in {code for recipe in catalog.values() for code in recipe}:
    assert lua.globals().costs.resourceLabels[code], code
lua.execute("""
local totals={materials={FacilityMaterials2=5,Wood=25,GroundMaterials=75},count=1,blueprints=0,unknown=0,variable=0}
costs.formatTotals(totals)
assert(costs.text:find('PCONS',1,true))
assert(costs.text:find('RMATS: 25',1,true))
assert(costs.text:find('Gravel: 75',1,true))
assert(not costs.text:find('FacilityMaterials2',1,true))
assert(costs.totals==totals,'Relabelling must retain cached totals')
""")
print('PASS: all 17 catalogue resource names mapped; readable labels and cached-total relabelling')

lua.execute("""
local function obj(t) t=t or {};t.IsValid=function() return true end;return t end
local function cdo(code) return obj{CodeName={ToString=function() return code end}} end
local fort=obj()
local totals=costs.calculate({{actor=fort,cdo=cdo('FortT3')}})
assert(totals.materials.Excavation==75 and totals.materials.Cloth==75 and totals.materials.Concrete==15,'Concrete bunker cost must include both earlier construction stages')
local find=StaticFindObject
StaticFindObject=function(path)
 if path=='/Script/War.EFortModificationType' then return {ForEachName=function(_,fn) fn({ToString=function() return 'EFortModificationType::Forge' end},25) end} end
 return find(path)
end
local slot=obj{ActiveType=25,DataClass=obj{GetFullName=function() return 'BlueprintGeneratedClass /Game/Data.BPFacilityRefinery1_UpgradeSlotComponent_C' end},GetFName=function() return {ToString=function() return 'UpgradeSlotComponent' end} end}
local slots={slot,GetArrayNum=function() return 1 end}
local factory=obj{ModificationSlots=slots,Tier=1,GetClass=function() return {GetFullName=function() return 'BlueprintGeneratedClass /Game/Factory.BPFacilityRefinery1_C' end} end}
local totals=costs.calculate({{actor=factory,cdo=cdo('FacilityRefinery1')}})
assert(totals.materials.Cloth==200 and totals.materials.FacilityMaterials1==200 and totals.modifications==1,'Facility modification must add its original recipe to the base cost')
slot.ActiveType=0;totals=costs.calculate({{actor=factory,cdo=cdo('FacilityRefinery1')}})
assert(totals.materials.FacilityMaterials1==nil,'Removed modifications must stop contributing costs')
StaticFindObject=find
""")
print('PASS: cumulative bunker tiers; original facility modification recipes; modification removal')

lua.execute("""
local function obj(t) t=t or {};t.IsValid=function() return true end;return t end
local function default(code) return obj{CodeName={ToString=function()return code end}}end
local totals=costs.calculate({{actor=obj(),cdo=default('RifleAIT3')}})
assert(totals.materials.Cloth==125 and totals.materials.Concrete==15,'Rifle garrison must include both intact earlier tiers, not breach repair')
local slot=obj{DataClass=obj{GetFullName=function()return 'BlueprintGeneratedClass /Game/Data.BPFacilityFactorySmallArms_UpgradeSlotComponent_C'end},GetFName=function()return{ToString=function()return 'UpgradeSlotComponent'end}end}
local cdo=default('FacilityFactorySmallArms')
cdo.ModificationSlots={slot,GetArrayNum=function()return 1 end};cdo.Tier=1
cdo.GetClass=function()return{GetFullName=function()return 'BlueprintGeneratedClass /Game/Factory.BPFacilityFactorySmallArms_C'end}end
local base=costs.calculate({{actor=obj(),cdo=cdo,blueprint=true}})
local planned=costs.calculate({{actor=obj(),cdo=cdo,blueprint=true,plannedModifications={{kind='SpecialWeapons'}}}})
assert(planned.materials.FacilityMaterials2==(base.materials.FacilityMaterials2 or 0)+35 and planned.modifications==1 and planned.unknown==0,'Blueprint upgrades must contribute their original cost without native application')
""")
print('PASS: intact garrison upgrade chains and planned blueprint modification costs')

lua.execute("""
local function obj(t)t=t or {};t.IsValid=function()return true end;return t end
local function entry(code)return{actor=obj(),cdo=obj{CodeName={ToString=function()return code end}}}end
local r=costs.calculate({entry('EngineRoomT3'),entry('PowerLine')})
assert(r.materials.Cloth==176 and r.materials.Concrete==15,'Engine rooms include the T2 shell and power lines cost one BMAT')
""")
print('PASS: engine-room bunker shell prerequisite and per-connection cable cost')

lua.execute("""
local function obj(t)t=t or {};t.IsValid=function()return true end;return t end
local cdo=obj{Tier=1,CodeName={ToString=function()return 'FacilityFactorySmallArms'end},GetClass=function()return{GetFullName=function()return 'BlueprintGeneratedClass /Game/Factory.BPFacilityFactorySmallArms_C'end}end}
local r=costs.calculate({{actor=obj(),cdo=cdo,blueprint=true,plannedModifications={{kind='SpecialWeapons'}}}})
assert(r.materials.FacilityMaterials2==35 and r.unknown==0,'CDO without live slots must use the cooked slot mapping')
""")
print('PASS: blueprint costs resolve cooked slot data when CDO runtime slots are empty')
