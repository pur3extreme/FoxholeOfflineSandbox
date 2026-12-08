from pathlib import Path
from lupa import LuaRuntime
import json,tempfile,struct
root=Path(__file__).resolve().parents[1]/'Mods/FoxholeOfflineExplorer/Scripts'
lua=LuaRuntime()
verify=lua.execute('return dofile('+json.dumps((root/'placement-version.lua').as_posix())+')')
exe=Path(__file__).resolve().parents[1]/'OfflineClient/War/Binaries/Win64/War-Win64-Shipping.exe'
verify(exe.as_posix())
header=bytearray(exe.open('rb').read(4096)); pe=struct.unpack_from('<I',header,0x3c)[0]; header[pe+8]^=1
with tempfile.NamedTemporaryFile(delete=False) as f:
 f.write(header); bad=Path(f.name)
try:
 try: verify(bad.as_posix()); raise AssertionError('unsupported build accepted')
 except Exception as e: assert 'unsupported Foxhole executable' in str(e)
finally: bad.unlink()
lua.execute('''
function valid() return true end
function name(s) return {ToString=function() return s end} end
FName=name
Key={MIDDLE_MOUSE_BUTTON=4}; PropertyTypes={ByteProperty=1,FloatProperty=2}
RegisterCustomProperty=function(p) assert(p.OffsetInternal==0xe60 or p.OffsetInternal==0xd50); custom=true end
hooks={}; RegisterHook=function(path,pre,post) hooks[path]={pre=pre,post=post} end
local keys={Fire='LeftMouseButton',Blueprint='P',Cancel='Escape',BuildMenu='B',Map='M',PreviewRotateStep='RightMouseButton',DeleteObject='Delete'}
placementBindings={}
FoxholeHotkeys={bind=function(action,_,fn) placementBindings[action]=fn end,
 down=function(action) return pc:IsInputKeyDown({KeyName=name(keys[action])}) end,
 get=function() return {mask=0} end,engine=function(action) return keys[action] end}
ExecuteInGameThread=function(cb) cb() end
LoopAsync=function(ms,cb) tick=cb end
mode={IsValid=valid,IsA=valid}
world={IsValid=valid,GetAddress=function() return 1 end,AuthorityGameMode=mode}
pc={IsValid=valid,IsLocalController=valid,HasAuthority=valid,Role=3,ExplorerBuildFlags=16,ExplorerBuildCooldown=3,GetAddress=function() return 123 end,IsInputKeyDown=function(_,key) if key.KeyName:ToString()=='Delete' then return middle or false end; if key.KeyName:ToString()=='P' then return blueprint or false end; return false end}
engine={IsValid=valid,GameViewport={IsValid=valid,World=world}}
FindFirstOf=function() return engine end
mappings={
 {ActionName=name('Rotate Structure'),Key={KeyName=name('RightMouseButton')}},
 {ActionName=name('Rotate Camera'),Key={KeyName=name('MiddleMouseButton')}},
 {ActionName=name('Fire'),Key={KeyName=name('LeftMouseButton')}},
 {ActionName=name('Take Screenshot'),Key={KeyName=name('P')}},
 {ActionName=name('CaptureDebugScreenshot'),Key={KeyName=name('P')}}}
mappings.ForEach=function(self,cb) for i=1,#self do cb(i,{get=function() return self[i] end}) end end
settings={AddActionMapping=function(_,m) addedKey=m.Key.KeyName:ToString() end,RemoveActionMapping=function() addedKey=nil end,IsValid=valid,ActionMappings=mappings,ForceRebuildKeymaps=function() rebuilds=(rebuilds or 0)+1 end}
StaticFindObject=function(path) if path:find('InputSettings') then return settings end; return {GetPlayerController=function() return pc end} end
log=function() end
package.loadlib=function(_,symbol)
 if symbol=='prepare_rail_guard' then return function() return 1 end end
 if symbol=='rail_guard_count' then return function() return 0 end end
 error('Unexpected native bridge '..symbol)
end
originalDofile=dofile
dofile=function(path)
 if path:find('sky%-hauler.lua') then local api={install=function() end,deleteTarget=function(pc,native) return native.actor(pc,true) end};_G.FoxholeSkyHauler=api;return api end
 if path:find('building%-inventory.lua') then FoxholeBuildingInventory={poll=function() end};return {install=function() end} end
 if path:find('power%-lines.lua') then FoxholePowerLines={poll=function() end};return {install=function() end} end
 if path:find('explorer%-console.lua') then return function() end end
 if path:find('structure%-upgrades.lua') then return function() return {poll=function() interactionPolls=(interactionPolls or 0)+1 end} end end
 if path:find('pipe%-diagnostics.lua') or path:find('build%-costs.lua') then return {install=function() end} end
 if path:find('map%-teleport.lua') then return function() end end; if path:find('building%-saves.lua') then return {install=function() end,delete=function(_,actor) actor:K2_DestroyActor();return true end} end; if path:find('placement%-version.lua') then return function() end end; if path:find('blueprint%-visuals.lua') then return function() end end; if path:find('native%-controls.lua') then return function() return {poll=function() end,blueprint=function() return blueprint or false end,actor=function(controller) local hit,actor=controller:GetHitResultUnderCursor(3,false,{});if hit and actor and actor:IsA('/Script/War.Structure') then return actor end end} end end; if path:find('native%-spawn.lua') then return function() return spawned end end; return originalDofile(path) end
''')
init=lua.execute('return dofile('+json.dumps((root/'native-placement.lua').as_posix())+')')
init(lua.globals().world,lua.globals().pc,lua.globals().log)
proxy=lua.eval('setmetatable({IsValid=valid,GetAddress=function() return 1 end},{__index=world})')
init(proxy,lua.globals().pc,lua.globals().log)
lua.execute('''
assert(custom);assert(not hooks['/Script/Engine.PlayerController:GetHitResultUnderCursor'],'Native trace selection must not install a per-ray Lua hook')
local dispatch=ExecuteInGameThread
ExecuteInGameThread=function() error('Placement input must not depend on a second queued dispatch') end
local before=interactionPolls or 0
tick();tick();assert(interactionPolls==before+2,'Interaction must keep polling without a queued/pending latch')
ExecuteInGameThread=dispatch

spawned={IsValid=valid}
pc.ClientEnterBuildGhostMode=function(_,code) repeated=code:ToString(); if pc.BuildGhost then pc.BuildGhost.bHidden=false end end

local hook=hooks['/Script/War.SimPlayerController:ServerBuildStructure']
local ctx={get=function() return pc end}; local code={get=function() return name('StorageBox') end}
hook.pre(ctx,code); assert(pc.ExplorerBuildFlags==18); hook.post(ctx,code,code,code,code,code,code,code); assert(pc.ExplorerBuildFlags==16)
hook.pre(ctx,code); pc.ExplorerBuildFlags=pc.ExplorerBuildFlags | 32; hook.post(ctx,code,code,code,code,code,code,code); assert(pc.ExplorerBuildFlags==48)
blueprint=true; pc.ExplorerBuildFlags=18; hook.pre(ctx,code); assert(pc.ExplorerBuildFlags==16); hook.post(ctx,code,code,code,code,code,code,code); assert(pc.ExplorerBuildFlags==18)
blueprint=false; hook.pre(ctx,code); hook.pre(ctx,code); hook.post(ctx,code,code,code,code,code,code,code); assert(pc.ExplorerBuildFlags==18); hook.post(ctx,code,code,code,code,code,code,code)
tick(); assert(pc.ExplorerBuildCooldown==0); assert(repeated=='StorageBox'); pc.BuildGhost={IsValid=valid,GetAddress=function() return 99 end,CDO={IsValid=valid,CodeName=name('StorageBox')},K2_GetActorRotation=function() return {Pitch=0,Yaw=135,Roll=0} end,K2_SetActorRotation=function(_,r) restoredYaw=r.Yaw end}; tick(); assert(mappings[1].ActionName:ToString()=='Rotate Structure'); assert(addedKey=='P'); assert(mappings[4].ActionName:ToString()=='Place Structure'); assert(mappings[5].ActionName:ToString()=='Place Structure'); assert(mappings[2].ActionName:ToString()=='Rotate Camera')
pc.BuildGhost.bHidden=true
repeated=nil
hook.pre(ctx,code); hook.post(ctx,code,code,code,code,code,code,code)
local normalInput=pc.IsInputKeyDown
pc.IsInputKeyDown=function(_,key) return key.KeyName:ToString()=='LeftMouseButton' end
tick(); assert(repeated==nil)
pc.IsInputKeyDown=normalInput
tick(); assert(repeated=='StorageBox'); assert(restoredYaw==135)
repeated=nil; spawned=nil
hook.pre(ctx,code); hook.post(ctx,code,code,code,code,code,code,code); pc.BuildGhost.bHidden=true; tick(); assert(repeated=='StorageBox' and restoredYaw==135);repeated=nil
spawned={IsValid=valid}
blueprint=true; hook.pre(ctx,code); hook.post(ctx,code,code,code,code,code,code,code);pc.BuildGhost.bHidden=true; tick(); assert(repeated==nil); blueprint=false;tick();assert(repeated=='StorageBox' and restoredYaw==135)
repeated=nil
tick();placementBindings.Fire();tick();assert(repeated==nil,'A visible ghost must be left alone')
pc.BuildGhost.bHidden=true;tick()
assert(repeated=='StorageBox' and restoredYaw==135,'A client-only rejection keeps the selected structure and rotation')
repeated=nil
tick();placementBindings.Fire();pc.BuildGhost.bHidden=true
pc.IsInputKeyDown=function(_,key) return key.KeyName:ToString()=='Escape' end
tick();pc.IsInputKeyDown=normalInput;tick()
assert(repeated==nil,'Escape must cancel a pending retry')
tick(); assert(mappings[1].ActionName:ToString()=='Rotate Structure')
pc.BuildGhost=nil; tick(); assert(mappings[1].ActionName:ToString()=='Rotate Structure')
actor={IsValid=valid,IsA=function(_,c) return c=='/Script/War.Structure' end,GetFullName=function() return 'StorageBox' end,K2_DestroyActor=function() destroyed=true end}
pc.GetHitResultUnderCursor=function(_,channel,complex,hit)
 assert(channel>=0 and channel<=7 and not complex)
 return true,actor
end
function delete() middle=true; tick(); middle=false; tick() end
delete(); assert(destroyed); destroyed=false
actor.IsA=function() return false end; delete(); assert(not destroyed)
local trace=pc.GetHitResultUnderCursor
pc.GetHitResultUnderCursor=function() return false end; delete(); assert(not destroyed)
pc.GetHitResultUnderCursor=trace
world.NetDriver={IsValid=valid}; tick(); assert(pc.ExplorerBuildCooldown==3); assert(mappings[2].ActionName:ToString()=='Rotate Camera'); assert(mappings[4].ActionName:ToString()=='Take Screenshot'); assert(mappings[5].ActionName:ToString()=='CaptureDebugScreenshot')
local before=pc.ExplorerBuildFlags; hook.pre(ctx,code); hook.post(ctx,code,code,code,code,code,code,code); assert(pc.ExplorerBuildFlags==before); delete(); assert(not destroyed)
''')
print('PASS: executable signatures and version refusal; scoped left/P completion flags; nested restoration; ghost-only P placement binding; right rotation preserved; input restoration; structure-only cursor deletion; network refusal')








