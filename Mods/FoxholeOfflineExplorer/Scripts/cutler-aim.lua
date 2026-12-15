-- Standalone Cutler aim arc. The character's GrenadeAimMesh is the launcher's
-- trajectory indicator: native targeting shapes it every tick, but only the
-- network-client controller tick (NetMode client, autonomous-proxy pawn) makes
-- it visible while the aim input flag is set, which never happens offline.
-- Mirror that rule here while the Cutler is the held loadout item.
local api=_G.FoxholeCutlerAim or {}
_G.FoxholeCutlerAim=api
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local AIM_FLAG=4
local function valid(o) return o~=nil and o:IsValid() end
local function show(pawn,visible)
 local mesh=valid(pawn) and pawn.GrenadeAimMesh
 if valid(mesh) then mesh:SetVisibility(visible,false) end
end
function api.stop()
 local pawn=api.pawn;local shown=api.shown
 api.token=nil;api.pawn=nil;api.shown=false
 if shown then ExecuteInGameThread(function() show(pawn,false) end) end
end
function api.watch(pc,pawn,component)
 api.stop()
 api.status=api.status or assert(package.loadlib(directory..'foxhole-vehicle-v40-r5.dll','explorer_hand_weapon_status'))
 local token={};api.token=token;api.pawn=pawn
 LoopAsync(50,function()
  if api.token~=token then return true end
  ExecuteInGameThread(function()
   if api.token~=token then return end
   if not valid(pc) or not valid(pawn) or not valid(component) or (_G.FoxholePlayerLoadout or {}).current~=component
    or valid(pawn.CurrentVehicle) or not valid(pc.Pawn) or pc.Pawn:GetAddress()~=pawn:GetAddress() then
    if api.shown then show(pawn,false) end
    api.token=nil;api.pawn=nil;api.shown=false;return
   end
   local aiming=false
   if component.bIsEquipped then
    -- The status call reports the held item's interface (component+0xb0).
    local item,_,_,flags=api.status(pc:GetAddress())
    local address=component:GetAddress()
    aiming=(item==address or item==address+0xb0) and flags and flags&AIM_FLAG~=0 or false
   end
   if aiming~=api.shown then show(pawn,aiming);api.shown=aiming end
  end)
  return api.token~=token
 end)
end
return api
