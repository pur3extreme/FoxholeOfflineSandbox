from pathlib import Path
from lupa import LuaRuntime
p=Path(r'E:\Foxhole\UE4SSOfflineExplorer\Mods\FoxholeOfflineExplorer\Scripts\aircraft-parts.lua')
l=LuaRuntime();l.execute('''
local function part(id)return {GetAddress=function()return id end,IsValid=function()return true end,RepHealth=0,
 OnRep_IsFilled=function(self)assert(self.bIsFilled and self.Health==1000 and made[self:GetAddress()]);rep=rep+1 end,
 OnRep_RepHealth=function(self,old)assert(old==0 and self.RepHealth==1000);rep=rep+1 end}end
one=part(10);two=part(20);rep=0;made={};actor={GetAddress=function()return 1 end,PartSlotComponents={ForEach=function(_,f)for i,c in ipairs({one,two})do f(i,{get=function()return c end})end end}}
dofile=function()return function()return {call=function(f,...)return f(...)end}end end
package.loadlib=function(_,symbol)if symbol=='aircraft_part_health'then return function(a,c)assert(a==1);return rejected and -6 or 1,1000 end end;assert(symbol=='aircraft_part_visuals');return function(a,c)assert(a==1);made[c]=true;return 1 end end
''');l.globals().api=l.execute(p.read_text(),name='@'+p.as_posix());l.execute('''assert(api.prepare(actor)==2 and rep==4 and made[10] and made[20]);rejected=true;assert(not pcall(api.prepare,actor),'Missing native part data must stop assembly')''');print('PASS: native full part health, mesh initialization before refresh, assembly callbacks and rejected part data')
