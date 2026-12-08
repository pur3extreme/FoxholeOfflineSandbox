-- Standalone binocular scoping. Native right-click input sets bIsInScopeMode,
-- but the UsingBinoculars activity normally arrives through the client/server
-- scope exchange, which never runs offline. Without that activity the
-- binoculars report no scope radius, so aim reach and the camera fall back to
-- the character's generic ScopeRadius (about 55m) instead of the binoculars'
-- own range. Mirror the scope flag into the activity while scoping.
local api=_G.FoxholeBinocularScope or {}
_G.FoxholeBinocularScope=api
local IDLE,USING_BINOCULARS=0,8
local function valid(o) return o~=nil and o:IsValid() end
local function leave(pawn)
 if api.entered and valid(pawn) and pawn.CharacterActivityStateInternal==USING_BINOCULARS then
  pawn.CharacterActivityStateInternal=IDLE
 end
 api.entered=false
end
function api.stop()
 local pawn=api.pawn;api.token=nil;api.pawn=nil
 if api.entered then ExecuteInGameThread(function() leave(pawn) end) end
end
function api.watch(pawn,component)
 api.stop()
 local token={};api.token=token;api.pawn=pawn
 LoopAsync(50,function()
  if api.token~=token then return true end
  ExecuteInGameThread(function()
   if api.token~=token then return end
   if not valid(pawn) or not valid(component) or (_G.FoxholePlayerLoadout or {}).current~=component or valid(pawn.CurrentVehicle) then
    leave(pawn);api.token=nil;api.pawn=nil;return
   end
   local state=pawn.CharacterActivityStateInternal
   if pawn.bIsInScopeMode and component.bIsEquipped then
    -- Only take over an idle character; never replace a native activity.
    if state==IDLE and not api.entered then
     pawn.CharacterActivityStateInternal=USING_BINOCULARS;api.entered=true
    elseif state~=USING_BINOCULARS then api.entered=false end
   elseif api.entered then leave(pawn) end
  end)
  return api.token~=token
 end)
end
return api
