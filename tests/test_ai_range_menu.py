from pathlib import Path
from lupa import LuaRuntime
r=Path(__file__).resolve().parents[1];l=LuaRuntime(unpack_returned_tuples=True)
l.execute(r"""
local nextId=10
local function live(t)t=t or {};t.IsValid=function(self)return not self.dead end;return t end
local function node()
 nextId=nextId+1;local o=live{id=nextId,dead=false}
 o.GetAddress=function(self)return self.id end
 o.IsInViewport=function(self)return self.inViewport==true end
 o.AddToViewport=function(self)self.inViewport=true end
 o.RemoveFromParent=function(self)self.inViewport=false;self.removed=true end
 return setmetatable(o,{__index=function(_,key)return function(self,...)return self end end})
end
keys={};hotkeys={state=function(k)return keys[k]and 2 or 0 end,get=function(name)return{key=name=='Cancel'and 27 or 122,modifiers={}}end}
local original=dofile;dofile=function(path)if path:find('hotkeys.lua',1,true)then return hotkeys end;return original(path)end
world=live{GetAddress=function()return 1 end};pc=live{bShowMouseCursor=false};cursor={X=100,Y=100}
layout={GetViewportSize=function()return{X=1920,Y=1080}end,GetViewportScale=function()return 1 end,GetMousePositionOnViewport=function()return cursor end}
widgets={SetInputMode_UIOnly=function()uiOnly=(uiOnly or 0)+1 end,SetInputMode_GameOnly=function()gameOnly=(gameOnly or 0)+1 end,SetFocusToGameViewport=function()end}
StaticFindObject=function(path)
 if path:find('WidgetLayoutLibrary',1,true)then return layout end
 if path:find('WidgetBlueprintLibrary',1,true)then return widgets end
 if path:find('KismetTextLibrary',1,true)then return{Conv_StringToText=function(_,s)return s end}end
 return live{GetAddress=function()return 2 end}
end
StaticConstructObject=function()return node()end
LoadAsset=function()return live{GetAddress=function()return 3 end}end
package.loadlib=function()return function()return 1 end end
LoopAsync=function(_,fn)timer=fn end
ranges={active=true,filter='both',context=function()return world,pc end,setMode=function(m)chosen=m end,setPowered=function(v)ranges.powered=v;toggles=(toggles or 0)+1 end}
function resetBindings()FoxholeGameThreadRuntime={bindings={{action='Fire',held=false}}};originalBindings=FoxholeGameThreadRuntime.bindings end
resetBindings()
""")
l.globals().path=(r/'Mods/FoxholeOfflineExplorer/Scripts/ai-range-menu.lua').as_posix()
l.execute(r"""
m=dofile(path);keys[122]=true;m.show(ranges,error)
assert(#m.active.rows==5 and m.active.rows[1].mode=='none'and m.active.rows[2].mode=='anti_tank'and m.active.rows[3].mode=='anti_infantry'and m.active.rows[4].mode=='both')
assert(m.active.rows[4].name:sub(1,1)=='*');assert(pc.bShowMouseCursor and #FoxholeGameThreadRuntime.bindings==0)
assert(not timer()and m.active,'Opening F11 must not immediately dismiss the menu')
keys[122]=false;timer();local menu=m.active;assert(menu.rows[5].togglePowered and menu.rows[5].name:sub(1,3)=='[ ]');cursor={X=menu.x+10,Y=menu.y+5*30+10};keys[1]=true;assert(not timer()and m.active==menu and ranges.powered and menu.rows[5].name:sub(1,3)=='[x]');assert(not timer()and toggles==1,'Held click must not repeatedly toggle power');keys[1]=false;timer();cursor={X=menu.x+10,Y=menu.y+3*30+10};keys[1]=true;assert(timer())
assert(chosen=='anti_infantry'and not m.active and not pc.bShowMouseCursor and menu.widget.removed)
assert(FoxholeGameThreadRuntime.bindings==originalBindings and originalBindings[1].held and gameOnly==1)
keys[1]=false;m.show(ranges,error);keys[27]=true;assert(timer()and not m.active and chosen=='anti_infantry');keys[27]=false
m.show(ranges,error);keys[122]=true;assert(timer()and not m.active)
keys[122]=false;m.show(ranges,error);FoxholeGameThreadRuntime.inputBlocked=true;keys[1]=true;assert(not timer()and m.active);FoxholeGameThreadRuntime.inputBlocked=false;assert(not timer()and m.active,'Blocked click must not leak on resume');keys[1]=false;timer();m.close()
m.show(ranges,error);ranges.context=function()return nil end;assert(timer()and not m.active)
""")
print('PASS: four filters plus persistent power checkbox, click debounce, selected indicator, opening-key debounce, click selection, Escape/F11 dismissal, blocked-input handling, world change and input restoration')

