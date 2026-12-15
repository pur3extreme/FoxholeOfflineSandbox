-- Named sandbox bindings. Read the launcher config once; foxkeys reload applies edits live.
if _G.FoxholeHotkeys and not _G.FoxholeReloadHotkeys then return _G.FoxholeHotkeys end
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local api=_G.FoxholeHotkeys or {bindings={},compiled={}};_G.FoxholeHotkeys=api
local json=dofile(directory..'save-json.lua')
local function read(path)local f=io.open(path,'rb');if not f then return end;local text=f:read('*a');f:close();return json.decode(text)end
api.defaults=assert(read(directory..'hotkey-defaults.json'))
local names={LEFTMOUSEBUTTON=1,LMB=1,RIGHTMOUSEBUTTON=2,RMB=2,MIDDLEMOUSEBUTTON=4,MMB=4,MOUSE4=5,MOUSE5=6,BACKSPACE=8,TAB=9,ENTER=13,SHIFT=16,CTRL=17,CONTROL=17,ALT=18,ESCAPE=27,ESC=27,SPACE=32,PAGEUP=33,PAGEDOWN=34,END=35,HOME=36,LEFT=37,UP=38,RIGHT=39,DOWN=40,INSERT=45,DELETE=46,DEL=46,LEFTSHIFT=160,RIGHTSHIFT=161,LEFTCONTROL=162,RIGHTCONTROL=163,LEFTALT=164,RIGHTALT=165,LEFTBRACKET=219,RIGHTBRACKET=221,TILDE=192,GRAVE=192,SEMICOLON=186,PLUS=187,COMMA=188,MINUS=189,PERIOD=190,SLASH=191,BACKSLASH=220,QUOTE=222}
for i=1,24 do names['F'..i]=111+i end
for i=0,9 do names['NUM'..i]=96+i end
function api.parse(value)
 assert(type(value)=='string','Hotkey must be a key name or chord')
 if value:upper()=='NONE'or value==''then return{key=0,modifiers={},mask=0,name='None'}end
 local key,mods,mask=nil,{},0
 for token in value:gmatch('[^+]+')do local name=token:gsub('%s',''):upper();local code=names[name]or(#name==1 and name:byte())or tonumber(name)
  assert(code and code>0 and code<=255,'Unknown hotkey: '..token)
  if code==17 or code==16 or code==18 then mods[#mods+1]=code;mask=mask|(code==17 and 1 or code==16 and 2 or 4)
  else assert(not key,'Only one main key is allowed: '..value);key=code end
 end
 if not key and #mods==1 then key=mods[1];mods={};mask=0 end
 assert(key,'Hotkey has no main key: '..value)
 return{key=key,modifiers=mods,mask=mask,name=value}
end
function api.get(name)return assert(api.compiled[name],'Unknown sandbox hotkey '..name)end
function api.down(name)
 if (_G.FoxholeGameThreadRuntime or {}).inputBlocked then return false end
 if (_G.FoxholeVehicleBrowser or {}).active or (_G.FoxholeVehicleSeatMenu or {}).active or (_G.FoxholeAIRangeMenu or {}).active then return false end
 local b=api.get(name);if b.key==0 or not api.state then return false end
 if (api.state(b.key)&2)==0 then return false end
 for _,key in ipairs(b.modifiers)do if(api.state(key)&2)==0 then return false end end
 return true
end
function api.engine(name)
 local b=api.get(name);local key=b.key;local reverse={[1]='LeftMouseButton',[2]='RightMouseButton',[4]='MiddleMouseButton',[16]='LeftShift',[17]='LeftControl',[18]='LeftAlt',[27]='Escape',[33]='PageUp',[34]='PageDown',[36]='Home',[45]='Insert',[46]='Delete',[219]='LeftBracket',[221]='RightBracket'}
 return reverse[key]or(key>=112 and key<=135 and('F'..(key-111)))or(key>=48 and key<=90 and string.char(key))or'Invalid'
end
function api.bind(name,key,modifiers,callback)
 if type(modifiers)=='function'then callback=modifiers end
 local b=api.get(name)
 RegisterKeyBind(b.key,b.modifiers,callback)
 local runtime=_G.FoxholeGameThreadRuntime
 if runtime then local row=runtime.bindings[#runtime.bindings];row.action=name;api.bindings[row]=true end
end

function api.applyEngine()
 if not StaticFindObject then return end
 local settings=StaticFindObject('/Script/Engine.Default__InputSettings')
 if not settings or not settings:IsValid()then return end
 -- F11 belongs to the configurable AI range toggle, rather than fullscreen.
 settings.bF11TogglesFullscreen=false
 local actions={Fire='Fire',Aim='CameraLook',Reload='ReloadWeapon',['Rotate Structure']='PreviewRotateStep',['Place Structure']='Fire',['Rotate Camera']='CameraOrbit',Build='BuildMenu',Map='Map',['Toggle Mode']='CraneDeploy',['Toggle Secondary Mode']='CraneDeploy'}
 local changed=false
 local placement=_G.FoxholePlacement
 if placement and placement.blueprintMapping then
  settings:RemoveActionMapping(placement.blueprintMapping,true);placement.blueprintMapping=nil;placement.inputTicks=60;changed=true
 end
 settings.ActionMappings:ForEach(function(_,param)
  local m=param:get();local name=m.ActionName:ToString();local action=actions[name]
  -- The sandbox owns keyboard entry/exit. Native Mount/Embark on Q otherwise
  -- consumes the same entry press a second time after the seat is committed.
  -- Cruise and H damage mode also use sandbox bindings. The unused native
  -- callout menu must not consume H or change input focus while toggling damage.
  local keyName=m.Key.KeyName:ToString()
  if (name=='Mount' or name=='Embark Context Menu' or name=='Toggle Cruise Mode' or name=='Open Callouts Menu') and not keyName:find('Gamepad_',1,true) then
   if keyName~='Invalid' then m.Key.KeyName=FName('Invalid');changed=true end
  elseif action then local b=api.get(action);local key=api.engine(action)
   if m.Key.KeyName:ToString()~=key or m.bShift~=((b.mask&2)~=0)or m.bCtrl~=((b.mask&1)~=0)or m.bAlt~=((b.mask&4)~=0)then
    m.Key.KeyName=FName(key);m.bShift=(b.mask&2)~=0;m.bCtrl=(b.mask&1)~=0;m.bAlt=(b.mask&4)~=0;changed=true
   end
  end
 end)
 assert(api.get('Console').mask==0,'Console requires a single key without modifiers')
 settings.ConsoleKeys:ForEach(function(_,param)local item=param:get();local key=api.engine('Console');if item.KeyName:ToString()~=key then item.KeyName=FName(key);changed=true end end)

 if changed then settings:ForceRebuildKeymaps()end
end

local nativeMap={Blueprint=80,CameraOrbit=4,CameraLook=2,VehicleForward=87,VehicleBack=83}
function api.reload(path)
 path=path or os.getenv('FOXHOLE_SANDBOX_CONFIG') or api.path
 local config=path and read(path)
 if not config then
  for _,candidate in ipairs({directory..'../../../SandboxConfig.json',directory..'../../../../../../../SandboxConfig.json'})do config=read(candidate);if config then path=candidate;break end end
 end
 assert(config,'SandboxConfig.json could not be found')
 local compiled={}
 for name,default in pairs(api.defaults)do compiled[name]=api.parse((config.Hotkeys or {})[name]or default)end
 for name in pairs(config.Hotkeys or {})do assert(api.defaults[name],'Unknown Hotkeys setting: '..name)end
 assert(compiled.Console.mask==0,'Console requires a single key without modifiers')
 api.path=path;api.compiled=compiled
 for row in pairs(api.bindings)do local b=api.get(row.action);row.key=b.key;row.modifiers=b.modifiers;row.held=true end
 local runtime=_G.FoxholeGameThreadRuntime;if runtime then runtime.groupBindings=nil end
 if api.set then for name,key in pairs(nativeMap)do local b=api.get(name);api.set(key,b.key,b.mask)end end
 if api.patch then api.patch()end
 api.applyEngine()
 return path
end
function api.adoptBindings()
 local runtime=_G.FoxholeGameThreadRuntime;if not runtime then return end
 local rows=assert(read(directory..'hotkey-bindings.json'))
 for _,binding in ipairs(runtime.bindings)do
  if not binding.action then
   local source=debug.getinfo(binding.callback,'S').source:match('([^/\\]+)$')
   for _,row in ipairs(rows)do
    local default=api.parse(row.default);local match=source==row.source and binding.key==default.key and #binding.modifiers==#default.modifiers
    if match then for _,key in ipairs(default.modifiers)do local found=false;for _,old in ipairs(binding.modifiers)do if old==key then found=true end end;match=match and found end end
    if match then binding.action=row.action;api.bindings[binding]=true;break end
   end
  else api.bindings[binding]=true end
 end
 for row in pairs(api.bindings)do local b=api.get(row.action);row.key=b.key;row.modifiers=b.modifiers;row.held=true end
 runtime.groupBindings=nil
end
function api.initialize(log)
 if api.inputRevision==2 then return end
 api.state=assert(package.loadlib(directory..'foxhole-input-config-v2-r5.dll','input_physical_state'))
 api.set=assert(package.loadlib(directory..'foxhole-input-config-v2-r5.dll','input_config_set'))
 api.patch=assert(package.loadlib(directory..'foxhole-input-config-v2-r5.dll','input_config_patch'))
 api.reload()
 api.inputRevision=2
 if api.initialized then return end
 local loader=package.loadlib;local seen={}
 package.loadlib=function(path,symbol)
  local fn,err=loader(path,symbol)
  if fn and not seen[path]and path:find('foxhole-',1,true)then seen[path]=true;api.patch()end
  return fn,err
 end
 RegisterConsoleCommandHandler('foxkeys',function(_,args,out)
  ExecuteInGameThread(function()
   local ok,err=pcall(api.reload)
   local text=ok and('Reloaded sandbox hotkeys from '..api.path)or('Hotkey reload failed: '..tostring(err))
   log(text);if out then out:Log(text)end
  end)
  return true
 end)
 api.initialized=true;log('Configurable sandbox hotkeys loaded from '..api.path)
end
for name,default in pairs(api.defaults)do api.compiled[name]=api.parse(default)end
return api
