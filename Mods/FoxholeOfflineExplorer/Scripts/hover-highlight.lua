-- While Shift is held, highlights the structure or vehicle that Q/E/I would act on, using the
-- game's own upgrade-target highlight (M_StructureUpgradeHighlight).
-- The target comes from native-controls.lua, the same picker Q/E/I use.
-- Original materials are parked in spare OverrideMaterials slots past the
-- mesh's own count, so a dynamic instance stays referenced (and is not
-- garbage collected) while the highlight is shown.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local api=_G.FoxholeHoverHighlight or {}
_G.FoxholeHoverHighlight=api
api.revision=3
local function valid(o) return o~=nil and o:IsValid() end
local materialPath='/Game/Materials/Structures/M_StructureUpgradeHighlight.M_StructureUpgradeHighlight'

local function material()
 if not valid(api.material) then
  api.material=StaticFindObject(materialPath)
  if not valid(api.material) then api.material=LoadAsset(materialPath) end
 end
 return valid(api.material) and api.material or nil
end

function api.clear()
 local current=api.current;api.current=nil
 if not current then return end
 for _,row in ipairs(current.rows) do
  local c=row.component
  if valid(c) then
   for i=0,row.count-1 do
    -- Leave a slot alone if something else replaced our highlight meanwhile.
    local now=c:GetMaterial(i)
    if valid(now) and now:GetAddress()==current.material then c:SetMaterial(i,row.saved[i]) end
    if row.saved[i] then c:SetMaterial(row.count+i,nil) end
   end
  end
 end
end

local function apply(actor)
 local highlight=material();if not highlight then return end
 local meshClass=StaticFindObject('/Script/Engine.MeshComponent')
 local current={actor=actor:GetAddress(),object=actor,material=highlight:GetAddress(),rows={}}
 for _,ref in ipairs(actor:K2_GetComponentsByClass(meshClass) or {}) do
  local c=ref:get()
  if valid(c) and c:IsVisible() then
   local count=c:GetNumMaterials()
   if count>0 and count<64 then
    local row={component=c,count=count,saved={}}
    for i=0,count-1 do
     local original=c:GetMaterial(i)
     if valid(original) then row.saved[i]=original;c:SetMaterial(count+i,original) end
     c:SetMaterial(i,highlight)
    end
    current.rows[#current.rows+1]=row
   end
  end
 end
 api.current=current
end

local function blocked(pc,upgrades)
 if (_G.FoxholeVehicleBrowser or {}).active or (_G.FoxholeVehiclePreview or {}).active
  or (_G.FoxholePlannerPreview or {}).active or (_G.FoxholeBuildingSaves or {}).busy
  or (_G.FoxholeMapTeleport or {}).pc or upgrades.buildMenuOpen or upgrades.pendingUpgrade then return true end
 local occupant=(_G.FoxholeVehicleEntry or {}).character
 if valid(occupant) and valid(occupant.CurrentVehicle) then return true end
 local pawn=pc.Pawn
 if not valid(pawn) or not pawn:IsA('/Script/War.PlayerCharacter') then return true end
 local ghost=pc.BuildGhost
 if valid(ghost) and not ghost.bHidden then return true end
 -- Only on the plain HUD (0) or its stockpile variant (33), like the I key.
 local screen=api.screen(pc:GetAddress())
 return screen~=0 and screen~=33
end

function api.poll()
 local ok,err=pcall(function()
  -- Shift-only: the picker scans every structure, so never run it idle.
  if api.keyDown(0x10)~=1 or (_G.FoxholeGameThreadRuntime or {}).inputBlocked then api.last=nil;api.clear();return end
  local engine=FindFirstOf('GameEngine')
  local world=valid(engine) and valid(engine.GameViewport) and engine.GameViewport.World
  if not valid(world) or valid(world.NetDriver) or not valid(world.AuthorityGameMode) then api.clear();return end
  local pc=StaticFindObject('/Script/Engine.Default__GameplayStatics'):GetPlayerController(world,0)
  if not valid(pc) or not pc:IsLocalController() then api.clear();return end
  if blocked(pc,_G.FoxholeStructureUpgrades or {}) then api.clear();return end
  -- Re-pick only when the cursor ray moves (camera or mouse).
  local hit,x,y,z,dx,dy,dz=api.ray(pc:GetAddress())
  local key=hit==1 and string.format('%.0f,%.0f,%.0f,%.3f,%.3f,%.3f',x,y,z,dx,dy,dz) or 'none'
  if key==api.last and (not api.current or valid(api.current.object)) then return end
  -- At most four picks a second; the target list itself is cached.
  local now=os.clock()
  if api.picked and now-api.picked<0.25 then return end
  api.picked=now;api.last=key
  if not api.controls or not api.controls.cachedActor then api.controls=dofile(directory..'native-controls.lua')() end
  api.cache=api.cache or {}
  local actor=api.controls.cachedActor(pc,api.cache)
  if not valid(actor) then api.clear();return end
  if api.current and api.current.actor==actor:GetAddress() and valid(api.current.object) then return end
  api.clear();apply(actor)
 end)
 if not ok then
  api.last=nil;pcall(api.clear)
  if not api.errorLogged and api.log then
   api.errorLogged=true
   if type(err)=='function' then local _,detail=pcall(err);err=detail end
   api.log('Hover highlight failed: '..tostring(err))
  end
 end
end

function api.install(log)
 api.log=log
 api.screen=api.screen or assert(package.loadlib(directory..'foxhole-inventory-v1-r3.dll','inventory_screen'))
 api.keyDown=api.keyDown or assert(package.loadlib(directory..'foxhole-vehicle-v54-r3.dll','explorer_key_down'))
 api.ray=api.ray or assert(package.loadlib(directory..'foxhole-placement-v10-r3.dll','cursor_ray'))
 if api.installed then return api end
 api.installed=true
 LoopAsync(100,function()
  if api.enabled==false then pcall(api.clear);return false end
  api.poll();return false
 end)
 log('Hover highlight: hold Shift to highlight the structure or vehicle Q/E/I would use')
 return api
end
return api
