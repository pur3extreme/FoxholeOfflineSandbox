-- Retained infantry markers; update only while M is open, on the game-thread scheduler.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local api=_G.FoxholeZombieMap or {markers={}}
_G.FoxholeZombieMap=api
local game=dofile(directory..'game-thread-context.lua')().call
local project=assert(package.loadlib(directory..'foxhole-vehicle-v46-r4.dll','zombie_map_project'))
local mapOpen=assert(package.loadlib(directory..'foxhole-vehicle-v24-r4.dll','explorer_map_open'))
local function valid(o) return o and o:IsValid() end
local function make(class,outer)
 local o=StaticConstructObject(StaticFindObject('/Script/UMG.'..class),outer,0,0,0,nil,false,false,nil)
 assert(valid(o),'Zombie map widget construction failed: '..class);return o
end
function api.clear()
 for _,m in ipairs(api.markers) do if valid(m.widget) then game(function() m.widget:RemoveFromParent() end) end end
 api.markers={}
end
local function marker(pc)
 local widget=make('UserWidget',pc);game(function() widget:SetOwningPlayer(pc) end)
 local tree=make('WidgetTree',widget);widget.WidgetTree=tree
 local image=make('Image',tree);tree.RootWidget=image
 if not valid(api.texture) then api.texture=game(LoadAsset,'/Game/Textures/UI/MapIcons/Intel/W-dot-act.W-dot-act') end
 assert(valid(api.texture),'Native infantry map icon unavailable')
 game(function() image:SetBrushFromTexture(api.texture,false) end)
 game(function() image:SetColorAndOpacity({R=1,G=.25,B=.2,A=1}) end)
 game(function() widget:SetVisibility(3);widget:AddToViewport(100) end)
 game(function() widget:SetAlignmentInViewport({X=.5,Y=.5});widget:SetDesiredSizeInViewport({X=12,Y=12}) end)
 return {widget=widget}
end
function api.update(world,pc,entries)
 if not valid(world) or valid(world.NetDriver) or not valid(pc) then api.clear();return end
 if mapOpen(pc:GetAddress())~=1 then
  if api.visible then for _,m in ipairs(api.markers) do if valid(m.widget) then game(function() m.widget:SetVisibility(2) end) end end;api.visible=false end
  return
 end
 local hud=game(function() return pc:GetHUD() end);if not valid(hud) then return end
 api.visible=true
 local used=0
 for _,e in ipairs(entries) do if valid(e.actor) and e.actor.Health>0 then
  local p=game(function() return e.actor:K2_GetActorLocation() end)
  local ok,x,y=project(world:GetAddress(),pc:GetAddress(),hud:GetAddress(),p.X,p.Y)
  if ok==1 then
   used=used+1;local m=api.markers[used]
   if not m or not valid(m.widget) then m=marker(pc);api.markers[used]=m end
   game(function() m.widget:SetPositionInViewport({X=x,Y=y},true);m.widget:SetVisibility(3) end)
  end
 end end
 for i=used+1,#api.markers do local m=api.markers[i];if valid(m.widget) then game(function() m.widget:SetVisibility(2) end) end end
end
function api.stop()
 api.timer=nil
 if #api.markers>0 then api.clear() end
 api.visible=false
end
function api.install(log)
 api.log=log;api.installed=true
end
function api.start(log)
 api.install(log)
 if api.timer then return end
 local token={};api.timer=token
 LoopAsync(100,function()
  if api.timer~=token then return true end
  local waves=_G.FoxholeZombieWaves
  -- No engine lookup, controller query or projection while zombie mode is off.
  if not waves or not waves.active then api.stop();return true end
  local engine=api.engine
  if not valid(engine) then engine=FindFirstOf('GameEngine');api.engine=engine end
  local world=valid(engine) and valid(engine.GameViewport) and engine.GameViewport.World
  if not valid(world) or not valid(waves.world) or world:GetAddress()~=waves.world:GetAddress() then
   if #api.markers>0 then api.clear() end;return false
  end
  local ok,err=pcall(function()
   local pc=game(function() return StaticFindObject('/Script/Engine.Default__GameplayStatics'):GetPlayerController(world,0) end)
   api.update(world,pc,waves.actors)
  end)
  if not ok then api.stop();log('Zombie map markers stopped: '..tostring(err));return true end
  return false
 end)
end
return api
