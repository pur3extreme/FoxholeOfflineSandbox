from pathlib import Path
from tempfile import TemporaryDirectory
import json
from lupa import LuaRuntime
p=Path(__file__).resolve().parents[1];s=p/'Mods/FoxholeOfflineExplorer/Scripts';l=LuaRuntime()
l.execute('FoxholeGameThreadRuntime={bindings={}};RegisterKeyBind=function(k,m,f)table.insert(FoxholeGameThreadRuntime.bindings,{key=k,modifiers=m,callback=f})end')
l.globals().keys=l.execute((s/'hotkeys.lua').read_text(),name='@'+(s/'hotkeys.lua').as_posix())
l.execute("assert(keys.parse('Ctrl+Shift+F8').key==119);assert(keys.parse('Ctrl+Shift+F8').mask==3);assert(keys.parse('MMB').key==4);assert(keys.parse('None').key==0);assert(not pcall(keys.parse,'Ctrl+NotAKey'));assert(not pcall(keys.parse,'A+B'))")
with TemporaryDirectory()as d:
 f=Path(d)/'SandboxConfig.json';f.write_text(json.dumps({'Hotkeys':{'VehicleMenu':'Ctrl+V','TrainCoupling':'U'}}))
 l.globals().path=f.as_posix();l.execute('keys.reload(path);keys.bind("VehicleMenu",84,function()end);assert(FoxholeGameThreadRuntime.bindings[1].key==86);assert(FoxholeGameThreadRuntime.bindings[1].modifiers[1]==17)')
 f.write_text(json.dumps({'Hotkeys':{'VehicleMenu':'F11'}}));l.execute('keys.reload(path);assert(FoxholeGameThreadRuntime.bindings[1].key==122 and #FoxholeGameThreadRuntime.bindings[1].modifiers==0 and FoxholeGameThreadRuntime.bindings[1].held)')
 f.write_text(json.dumps({'Hotkeys':{'VehicleMenu':'invalid-name'}}));l.execute('assert(not pcall(keys.reload,path));assert(keys.get("VehicleMenu").key==122)')
assert json.loads((p/'SandboxConfig.json').read_text())['Hotkeys']==json.loads((s/'hotkey-defaults.json').read_text())
print('PASS: chord parsing, configurable bindings, live rebinding, held-key consumption, disabled keys and atomic invalid-config rejection')

l.execute(r"""
local function name(s)return{ToString=function()return s end}end
FName=name
local function mapping(action,key)return{ActionName=name(action),Key={KeyName=name(key)}}end
local rows={mapping('Mount','Q'),mapping('Embark Context Menu','Q'),mapping('Mount','Gamepad_FaceButton_Bottom'),mapping('Use','E'),mapping('Open Callouts Menu','H'),mapping('Open Callouts Menu','Gamepad_RightShoulder')}
local settings={IsValid=function()return true end,ActionMappings={ForEach=function(_,fn)for i,m in ipairs(rows)do fn(i,{get=function()return m end})end end},ConsoleKeys={ForEach=function()end},ForceRebuildKeymaps=function()rebuilt=(rebuilt or 0)+1 end}
StaticFindObject=function()return settings end
keys.applyEngine()
assert(rows[1].Key.KeyName:ToString()=='Invalid'and rows[2].Key.KeyName:ToString()=='Invalid','Native keyboard mount/embark must not duplicate sandbox entry/exit')
assert(rows[3].Key.KeyName:ToString()=='Gamepad_FaceButton_Bottom'and rows[4].Key.KeyName:ToString()=='E','Keep unrelated native actions intact')
assert(rows[5].Key.KeyName:ToString()=='Invalid','H must not also open the native callout menu')
assert(rows[6].Key.KeyName:ToString()=='Gamepad_RightShoulder')
assert(rebuilt==1);keys.applyEngine();assert(rebuilt==1,'Repeated application must not rebuild unchanged input maps')
""")
print('PASS: sandbox vehicle interaction owns keyboard input without duplicate native Mount/Embark handling')
