from pathlib import Path
import json
from lupa import LuaRuntime
root=Path(__file__).resolve().parents[1];scripts=root/'Mods/FoxholeOfflineExplorer/Scripts'
catalog=json.loads((scripts/'vehicle-catalog.json').read_text());data=json.loads((scripts/'vehicle-browser-data.json').read_text())
rows=[line.split('\t') for line in (scripts/'vehicle-browser.tsv').read_text(encoding='utf-8').splitlines()]
assert len(rows)==len(catalog)==len(data)==189
assert {r[4] for r in rows}=={'Tanks','Boats','Planes','Trains','Field Guns','Other'}
assert {r[2] for r in rows if r[4]=='Field Guns'}=={r[2] for r in rows if r[2].startswith(('Field','LargeField'))}
assert sum(r[4]=='Boats' and r[2] in {'LargeShipAircraftC','LargeShipBattleshipAircraftW'} for r in rows)==2
assert all(r[5].startswith('War/Content/Textures/') and r[5].endswith('.uasset') for r in rows) # icon asset path, resolved via the pak index at runtime
for i,(row,vehicle) in enumerate(zip(rows,catalog),1):
 assert int(row[0])==i and row[2]==vehicle['code']
 assert row[3] in ('Warden','Colonial','Neutral') and data[row[2]]['meshes']
 assert row[4]==data[row[2]]['category']
 assert row[9]==('1' if vehicle.get('vet') else '0')
assert sum(bool(v.get('vet')) for v in catalog)==75
assert not any(v.get('vet') for v in catalog if v['code'].startswith(('BattleTank','SuperTank','Bicycle','Aircraft','LargeShip')))
lua=LuaRuntime();lua.execute(r"""
local function obj(n)return {IsValid=function()return true end,GetAddress=function()return n end}end
world=obj(1);pc=obj(2);pc.Pawn=obj(3)
pc.EnableInput=function()enabled=(enabled or 0)+1 end;pc.DisableInput=function()disabled=(disabled or 0)+1 end
pc.Pawn.IsA=function()return false end;pc.Pawn.EnableInput=pc.EnableInput;pc.Pawn.DisableInput=pc.DisableInput
FoxholeGameThreadRuntime={bindings={{held=false,key=9}}}
FoxholeVehiclePlacement={context=function()return world,pc end}
package.loadlib=function(_,name)
 if name=='vehicle_browser_open'then return function()status=1;return 1 end end
 if name=='vehicle_browser_result'then return function()return status,7,2 end end
 return function()end
end
dofile=function(path)
 if path:find('hotkeys.lua',1,true)then return{bind=function(_,k,fn)RegisterKeyBind(k,fn)end}end
 if path:find('game%-thread%-context')then return function()return{call=function(f,...)return f(...)end}end end
 if path:find('vehicle%-preview')then return{begin=function(w,p,i,_,vet)assert(w==world and p==pc and i==7 and vet==2);preview=true end}end
 error(path)
end
RegisterKeyBind=function(k,fn)assert(k==0x54);binding=fn end
ExecuteInGameThread=function(fn)fn()end
LoopAsync=function(_,fn)timer=fn end
""")
lua.globals().browser=lua.execute((scripts/'vehicle-browser.lua').read_text(),name='@'+(scripts/'vehicle-browser.lua').as_posix())
lua.execute(r"""
browser.install(function()end);binding()
assert(browser.active and #FoxholeGameThreadRuntime.bindings==0 and disabled==2)
assert(timer()==false)
status=3;assert(timer()==true)
assert(not browser.active and #FoxholeGameThreadRuntime.bindings==1 and enabled==2)
assert(FoxholeGameThreadRuntime.bindings[1].held)
binding();status=2;assert(timer()==true and preview)
assert(enabled==4 and #FoxholeGameThreadRuntime.bindings==1) -- Browser releases input before preview.
browser.releaseInput();assert(enabled==4 and #FoxholeGameThreadRuntime.bindings==1)
""")
print('PASS: complete catalog/icon coverage, faction/category/vet data, browser cancel/selection with vet level and input restoration')
