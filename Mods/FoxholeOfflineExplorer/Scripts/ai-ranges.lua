-- Retained visual-only firing sectors. No scanning or rendering work while off.
local d=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
if _G.FoxholeAIRanges then return _G.FoxholeAIRanges end
local api={active=false,rows={},ticks=0};_G.FoxholeAIRanges=api
local function valid(o)return o and o:IsValid()end
local game=dofile(d..'game-thread-context.lua')().call
local cycle=dofile(d..'day-night.lua')
local function context()
 local e=api.engine;if not valid(e)then e=FindFirstOf('GameEngine');api.engine=e end;local w=valid(e)and valid(e.GameViewport)and e.GameViewport.World
 if not valid(w)or valid(w.NetDriver)or not valid(w.AuthorityGameMode)or not w.AuthorityGameMode:IsA('/Script/War.SimGameMode')then return end
 local pc=StaticFindObject('/Script/Engine.Default__GameplayStatics'):GetPlayerController(w,0)
 if not valid(pc)or not pc:IsLocalController()then return end
 return w,pc
end
api.context=context
function api.category(component,owner)
 local code=owner.CodeName:ToString()
 if code=='ATPillbox'then return 'both' end
 if code=='ISGPillbox'or code:match('^ATGunAI')or owner:IsA('/Script/War.FortTurretAT')or owner:IsA('/Script/War.GunTurret')then return 'anti_tank' end
 return 'anti_infantry'
end
function api.matches(row)
 if api.filter=='both'or api.filter==nil then return true end
 local category=api.category(row.component,row.owner)
 return api.filter==category or category=='both'and(api.filter=='anti_tank'or api.filter=='anti_infantry')
end
local function destroy(row)
 row.pose=nil
 if row.section then
  if valid(api.mesh)then api.mesh:ClearMeshSection(row.section)end
  api.freeSections=api.freeSections or {};api.freeSections[#api.freeSections+1]=row.section;row.section=nil
 end
end
function api.clear()
 for _,row in pairs(api.rows)do destroy(row)end
 if valid(api.visual)then api.visual:K2_DestroyActor()end
 api.rows={};api.world=nil;api.ticks=0;api.visual=nil;api.mesh=nil;api.current=nil;api.nextSection=0;api.freeSections={}
end
function api.setMode(mode)
 assert(mode=='none'or mode=='both'or mode=='anti_tank'or mode=='anti_infantry','Unknown AI range filter')
 local w,pc=context();assert(w,'AI range overlay requires the standalone world')
 api.filter=mode;api.active=mode~='none'
 if not api.active then api.clear()else
  for _,row in pairs(api.rows)do if row.section and valid(api.mesh)then api.mesh:SetMeshSectionVisible(row.section,api.matches(row))end end
 end
 local labels={none='None',both='Both',anti_tank='Anti-tank',anti_infantry='Anti-infantry'}
 local text=StaticFindObject('/Script/Engine.Default__KismetTextLibrary'):Conv_StringToText('AI ranges: '..labels[mode])
 pc:Client_ShowHUDNotificationDuration(text,2)
end
function api.setActive(value)return api.setMode(value and 'both'or 'none')end
function api.isBunker(owner)
 return owner:IsA('/Script/War.FortTurret')or owner:IsA('/Script/War.FortTurretMG')or owner:IsA('/Script/War.FortTurretAT')
end
function api.effectiveRange(row,world)
 local c=row.component
 local limit=cycle.rangeLimit(c,world)
 -- Powered bunker spotlights improve night vision, not weapon firing range.
 -- Keep this display setting local; never change the actor's real power state.
 if limit and api.powered and api.isBunker(row.owner)then limit=limit*(4/3)end
 return math.min(c.MaximumRange,limit or c.MaximumRange)
end
function api.setPowered(value)
 assert(context(),'Powered range display requires the standalone world')
 api.powered=not not value
end
function api.showMenu()
 -- Menus isolate the hotkey table. Open between input passes, not while the
 -- pump is iterating the F11 binding that requested the menu.
 ExecuteInGameThread(function()
  local ok,err=pcall(game,function()return dofile(d..'ai-range-menu.lua').show(api,api.log or print)end)
  if not ok then (api.log or print)('AI range menu: '..tostring(err))end
 end)
end
function api.scan(w,pc)
 local focus=valid(pc.Pawn)and pc.Pawn:K2_GetActorLocation()
 if not focus then return end
 local camera=_G.FoxholeNativeCameraState
 if camera and camera.mode=='free'and camera.pos then focus=camera.pos end
 local seen={}
 for _,c in ipairs(FindAllOf('AITurretComponent')or{})do if valid(c)then
  local owner=c:GetOwner()
  if valid(owner)and owner:IsA('/Script/War.FoxholeTurret')and owner.Health>0 and c.MaximumRange>0 then
   local p=c:K2_GetComponentLocation();local dx,dy=p.X-focus.X,p.Y-focus.Y
   if dx*dx+dy*dy<=20000*20000 then
    local id=c:GetAddress();seen[id]=true
    api.rows[id]=api.rows[id]or{component=c,owner=owner}
   end
  end
 end end
 for id,row in pairs(api.rows)do if not seen[id]then destroy(row);api.rows[id]=nil end end
end
function api.update(row,w,pc)
 local c=row.component
 if not valid(c)or not valid(row.owner)or row.owner.Health<=0 then destroy(row);return end
 if not api.matches(row)then if row.section and valid(api.mesh)then api.mesh:SetMeshSectionVisible(row.section,false)end;return end
 if row.section and valid(api.mesh)then api.mesh:SetMeshSectionVisible(row.section,true)end
 local range=api.effectiveRange(row,w)
 if range<=c.MinimumRange then destroy(row);row.pose=nil;return end
 local p,r=c:K2_GetComponentLocation(),c:K2_GetComponentRotation()
 local pose=string.format('%.0f/%.0f/%.0f/%.1f/%.0f/%.0f/%.1f',p.X,p.Y,p.Z,r.Yaw,range,c.MinimumRange,c.FiringConeAngle)..'/'..tostring(api.sceneRevision)
 if row.pose==pose and valid(api.visual)then return end
 if not valid(api.visual)then
  api.class=valid(api.class)and api.class or LoadAsset('/Game/Blueprints/BPLineOfSightVisualizationActor.BPLineOfSightVisualizationActor_C')
  api.visual=w:SpawnActor(api.class,{X=0,Y=0,Z=0},{Pitch=0,Yaw=0,Roll=0})
  assert(valid(api.visual),'Range visualization spawn failed')
  api.visual:SetActorTickEnabled(false);api.visual:SetActorEnableCollision(false)
  api.mesh=api.visual:K2_GetComponentsByClass(StaticFindObject('/Script/ProceduralMeshComponent.ProceduralMeshComponent'))[1]:get()
  api.mesh:SetCollisionEnabled(0);api.mesh:SetCollisionResponseToAllChannels(0);api.mesh:SetCastShadow(false)
  local parent=LoadAsset('/Game/FX/Materials/RangeVisualizationMaterial.RangeVisualizationMaterial')
  api.material=StaticFindObject('/Script/Engine.Default__KismetMaterialLibrary'):CreateDynamicMaterialInstance(w,parent,FName('SandboxAIRangeFill'))
  api.material:SetScalarParameterValue(FName('Fade Distance'),2)
  api.material:SetScalarParameterValue(FName('Opacity'),0.35)
 end
 api.draw=api.draw or assert(package.loadlib(d..'foxhole-ai-ranges-v11-r5.dll','coverage_mesh'))
 if not row.section then
  row.section=table.remove(api.freeSections or {})
  if not row.section then api.nextSection=(api.nextSection or 0)+1;row.section=api.nextSection end
 end
 local status,count=api.draw(api.mesh:GetAddress(),c:GetAddress(),w:GetAddress(),StaticFindObject('/Script/Engine.Default__KismetSystemLibrary'):GetAddress(),row.owner:GetAddress(),api.visual:GetAddress(),StaticFindObject('/Script/Landscape.LandscapeProxy'):GetAddress(),math.floor(range),row.section)
 assert(status==1,'Range coverage unavailable: '..tostring(status))
 api.mesh:SetMaterial(row.section,api.material);row.pose=pose;row.triangles=count
 return true
end

function api.poll()
 if not api.active then return end
 local w,pc=context();if not w then api.clear();return end
 if not valid(api.world)or api.world:GetAddress()~=w:GetAddress()then api.clear();api.world=w end

 if api.ticks%20==0 then api.scan(w,pc)end;api.ticks=api.ticks+1
 local rebuilt=0
 for _,row in pairs(api.rows)do if api.update(row,w,pc)then rebuilt=rebuilt+1;if rebuilt>=1 then break end end end
end
function api.install(log)
 api.log=log
 if api.installed then return end
 dofile(d..'hotkeys.lua').bind('ToggleAIRanges',0x7a,{},function()
  local ok,err=pcall(game,api.showMenu);if not ok then log('AI ranges: '..tostring(err))end
 end)
 LoopAsync(100,function()
  if not api.active then return false end
  local ok,err=pcall(game,api.poll)
  if not ok then api.active=false;pcall(game,api.clear);log('AI range overlay stopped: '..tostring(err))end
  return false
 end)
 api.installed=true
end
return api

