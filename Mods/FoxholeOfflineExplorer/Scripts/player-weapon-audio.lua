local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local hotkeys=dofile(directory..'hotkeys.lua')
local api=_G.FoxholePlayerWeaponAudio or {}
_G.FoxholePlayerWeaponAudio=api
local game=dofile(directory..'game-thread-context.lua')().call
local clock=assert(package.loadlib(directory..'foxhole-world-v20-r4.dll','clock_ms'))
local key=assert(package.loadlib(directory..'foxhole-vehicle-v19-r4.dll','explorer_key_down'))
local function valid(o) return o and o:IsValid() end
local function spawn(cue,world)
 if not valid(cue) or not valid(world) then return end
 -- Own-weapon feedback must not depend on the sandbox camera/listener position.
 return game(function() return StaticFindObject('/Script/Engine.Default__GameplayStatics'):SpawnSound2D(
  world,cue,1,1,0,nil,false,true) end)
end
function api.stop(tail)
 local old=api.current;if not old then return end;api.current=nil
 if valid(old.audio) then game(function() old.audio:Stop() end) end
 if tail and valid(old.mesh) then spawn(old.tail,old.world) end
end
function api.shot(world,pc,pawn,component,mesh)
 api.calls=(api.calls or 0)+1;api.lastComponent=component
 if not valid(world) or valid(world.NetDriver) or not valid(pc) or not pc:IsLocalController()
  or not pc:HasAuthority() or not valid(pawn) or valid(pawn.CurrentVehicle) then return end
 if valid(component.ShotSoundCue) then
  api.stop(false);spawn(component.ShotSoundCue,world);return
 end
 local sfx=component.WeaponShotSFX
 if not sfx or not valid(sfx.FiringLoop) then return end
 local old=api.current
 if old and old.component:GetAddress()~=component:GetAddress() then api.stop(true);old=nil end
 if not old then
  spawn(sfx.FiringStarted,world)
  local audio=spawn(sfx.FiringLoop,world);assert(valid(audio),'Weapon firing audio component unavailable')
  old={component=component,mesh=mesh,audio=audio,tail=sfx.FiringStopped,world=world,pc=pc,pawn=pawn}
  api.current=old
  LoopAsync(50,function()
   if api.current~=old then return true end
   local engine=old.engine
  if not valid(engine) then engine=FindFirstOf('GameEngine');old.engine=engine end
  local current=valid(engine) and valid(engine.GameViewport) and engine.GameViewport.World
   local sameWorld=valid(current) and current:GetAddress()==world:GetAddress() and not valid(current.NetDriver)
   if not sameWorld or not valid(component) or not component.bIsEquipped or not valid(pawn)
    or valid(pawn.CurrentVehicle) or not hotkeys.down('Fire') or clock()>old.untilTime then
    api.stop(sameWorld);return true
   end
   return false
  end)
 end
 old.untilTime=clock()+250;api.started=(api.started or 0)+1
end
function api.watch(world,pc,pawn,component)
 local old=api.watcher
 if old and old.component==component and old.world==world then return end
 local ammo=assert(package.loadlib(directory..'foxhole-vehicle-v48-r4.dll','explorer_hand_ammo'))
 local entry={component=component,world=world,last=ammo(world:GetAddress(),pc:GetAddress(),component:GetAddress()),untilTime=0,created=clock(),armed=false,readAt=0}
 api.watcher=entry
 LoopAsync(16,function()
  if api.watcher~=entry then return true end
  local engine=entry.engine
  if not valid(engine) then engine=FindFirstOf('GameEngine');entry.engine=engine end
  local current=valid(engine) and valid(engine.GameViewport) and engine.GameViewport.World
  if not valid(current) or current:GetAddress()~=world:GetAddress() or valid(current.NetDriver)
   or not valid(pawn) or valid(pawn.CurrentVehicle) or not valid(component) then
   api.stop(false);api.watcher=nil;return true
  end
  local now=clock()
  if not component.bIsEquipped then
   if entry.armed or now-entry.created>1500 then api.stop(false);api.watcher=nil;return true end
   return false
  end
  entry.armed=true
  local count=ammo(world:GetAddress(),pc:GetAddress(),component:GetAddress())
  if count>=0 then
   if entry.last>=0 and count<entry.last then
    for i=1,math.min(64,entry.last-count) do
     api.shot(world,pc,pawn,component,pawn.EquippedItemMesh)
    end
   end
   entry.last=count
  end
  return false
 end)
end
return api
