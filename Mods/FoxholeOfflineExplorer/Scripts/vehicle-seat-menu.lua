local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local hotkeys=dofile(directory..'hotkeys.lua')
local api=_G.FoxholeVehicleSeatMenu or {}
_G.FoxholeVehicleSeatMenu=api
local function valid(o) return o and o:IsValid() end
local function same(a,b) return valid(a) and valid(b) and a:GetAddress()==b:GetAddress() end
local function default(class) return StaticFindObject('/Script/UMG.Default__'..class) end
local function blocked()
 return (_G.FoxholeBuildingSaves or {}).busy or (_G.FoxholeMapTeleport or {}).pc
  or (_G.FoxholeStructureUpgrades or {}).buildMenuOpen or (_G.FoxholePlannerPreview or {}).active
  or (_G.FoxholeVehiclePreview or {}).active or (_G.FoxholeVehicleBrowser or {}).active
end
local function nameFor(seat,index)
 local name=seat:GetFName():ToString():gsub('%d+$',''):gsub('Seat$',''):gsub('(%l)(%u)','%1 %2')
 return index..'. '..(name~='' and name or 'Seat')
end
local function seatStatus(seat,character)
 if same(seat.Character,character) then return 'Current' end
 if valid(seat.Character) or valid(seat.PC) then return 'Occupied' end
 if not seat.bIsEnabled then return 'Unavailable' end
end
local normal={R=.045,G=.055,B=.06,A=.95}
local highlight={R=.22,G=.30,B=.25,A=1}
local rowHeight,width=30,240
local function draw(menu)
 local layout=default('WidgetLayoutLibrary')
 local size=layout:GetViewportSize(menu.world)
 local scale=layout:GetViewportScale(menu.world)
 assert(scale>0 and size.X>0 and size.Y>0,'Seat menu viewport is unavailable')
 local mouse=layout:GetMousePositionOnViewport(menu.world)
 local perColumn=math.max(1,math.floor(size.Y/scale/rowHeight)-1)
 local columns=math.ceil(#menu.rows/perColumn)
 local height=rowHeight*(math.min(#menu.rows,perColumn)+1)
 menu.layout=layout
 menu.perColumn,menu.columns=perColumn,columns
 menu.x=math.max(0,math.min(mouse.X+8,size.X/scale-width*columns))
 menu.y=math.max(0,math.min(mouse.Y+8,size.Y/scale-height))
 local function make(class,outer)
  local o=StaticConstructObject(StaticFindObject('/Script/UMG.'..class),outer,0,0,0,nil,false,false,nil)
  assert(valid(o),'Could not create seat menu '..class)
  return o
 end
 local widget=make('UserWidget',menu.pc);menu.widget=widget
 widget:SetOwningPlayer(menu.pc)
 local tree=make('WidgetTree',widget);widget.WidgetTree=tree
 local grid=make('HorizontalBox',tree);tree.RootWidget=grid
 local text=StaticFindObject('/Script/Engine.Default__KismetTextLibrary')
 local font=LoadAsset('/Game/Fonts/Renner_FontFamily.Renner_FontFamily')
 local setFont=assert(package.loadlib(directory..'foxhole-vehicle-v52-r4.dll','explorer_ui_text_font'))
 local setColor=assert(package.loadlib(directory..'foxhole-vehicle-v52-r4.dll','explorer_ui_text_color'))
 local fontInfo=StaticFindObject('/Script/SlateCore.SlateFontInfo')
 local slateColor=StaticFindObject('/Script/SlateCore.SlateColor')
 local function row(column,label,heading,enabled)
  local box=make('SizeBox',tree);box:SetWidthOverride(width);box:SetHeightOverride(rowHeight)
  local border=make('Border',tree);border:SetPadding({Left=10,Top=0,Right=8,Bottom=0});border:SetVerticalAlignment(2)
  border:SetBrushColor(heading and highlight or normal)
  local value=make('TextBlock',tree);value:SetText(text:Conv_StringToText(label))
  assert(setFont(value:GetAddress(),font:GetAddress(),fontInfo:GetAddress(),14)==1)
  local shade=enabled and 1 or .62
  assert(setColor(value:GetAddress(),slateColor:GetAddress(),shade,shade,heading and .72 or shade,1)==1)
  border:SetContent(value);box:SetContent(border);column:AddChildToVerticalBox(box)
  return border
 end
 for i=1,columns do
  local column=make('VerticalBox',tree);grid:AddChildToHorizontalBox(column)
  row(column,'VEHICLE SEATS',true,true)
  for j=(i-1)*perColumn+1,math.min(i*perColumn,#menu.rows) do
   local item=menu.rows[j]
   item.border=row(column,item.name..(item.status and '  ('..item.status..')' or ''),false,not item.status)
  end
 end
 widget:SetVisibility(3)
 widget:AddToViewport(150)
 widget:SetDesiredSizeInViewport({X=width*columns,Y=height})
 widget:SetPositionInViewport({X=menu.x,Y=menu.y},false)
end
function api.close()
 local menu=api.active
 if not menu then return end
 api.active=nil
 if menu.bindings then
  local runtime=FoxholeGameThreadRuntime
  for _,binding in ipairs(runtime.bindings) do menu.bindings[#menu.bindings+1]=binding end
  for _,binding in ipairs(menu.bindings) do binding.held=true end
  runtime.bindings=menu.bindings;runtime.groupBindings=nil
  local upgrades=_G.FoxholeStructureUpgrades
  if upgrades then upgrades.vehicleInteractHeld=true end
 end
 if valid(menu.widget) then menu.widget:RemoveFromParent() end
 if menu.input and valid(menu.pc) then
  local widgets=default('WidgetBlueprintLibrary')
  widgets:SetInputMode_GameOnly(menu.pc);widgets:SetFocusToGameViewport()
  menu.pc.bShowMouseCursor=menu.hadCursor
 end
end
local function keyDown(key) return key~=0 and (hotkeys.state(key)&2)~=0 end
local function chordDown(action)
 local binding=hotkeys.get(action)
 if not keyDown(binding.key) then return false end
 for _,key in ipairs(binding.modifiers) do if not keyDown(key) then return false end end
 return true
end
function api.choose(menu,item)
 local entry=_G.FoxholeVehicleEntry
 if menu.seated then
  if not entry or not same(entry.vehicle,menu.vehicle) or not same(menu.character.CurrentVehicle,menu.vehicle) then return end
  entry.switchSeat(item.index-1)
 elseif same(menu.pc.Pawn,menu.character) and not valid(menu.character.CurrentVehicle) then
  dofile(directory..'vehicle-entry.lua').enter(menu.world,menu.pc,menu.vehicle,api.log,item.index-1)
 end
end
local function poll(menu)
 if api.active~=menu then return true end
 local engine=FindFirstOf('GameEngine')
 if not valid(engine) or not valid(engine.GameViewport) or not same(engine.GameViewport.World,menu.world)
  or valid(menu.world.NetDriver) or not valid(menu.vehicle) or not valid(menu.character) or not menu.widget:IsInViewport()
  or chordDown('Cancel') then api.close();return true end
 local cursor=menu.layout:GetMousePositionOnViewport(menu.world)
 local i=math.floor((cursor.Y-menu.y)/rowHeight)
 local column=math.floor((cursor.X-menu.x)/width)
 local item=column>=0 and column<menu.columns and i>=1 and i<=menu.perColumn and menu.rows[column*menu.perColumn+i] or nil
 local hover=item and not item.status and item or nil
 if menu.hover~=hover then
  if menu.hover then menu.hover.border:SetBrushColor(normal) end
  if hover then hover.border:SetBrushColor(highlight) end
  menu.hover=hover
 end
 local left=keyDown(1)
 local clicked=left and not menu.left
 menu.left=left
 if clicked then
  if item and item.status then return false end
  api.close()
  if item then api.choose(menu,item) end
  return true
 end
 return false
end
function api.show()
 if api.active or blocked() then return end
 local placement=assert(_G.FoxholeVehiclePlacement)
 local world,pc=placement.context()
 if valid(pc.BuildGhost) and not pc.BuildGhost.bHidden then return end
 local entry=_G.FoxholeVehicleEntry or {}
 local seated=valid(entry.character) and same(entry.character.CurrentVehicle,entry.vehicle)
 local character=seated and entry.character or pc.Pawn
 if not valid(character) or not character:IsA('/Script/War.SimCharacter') then return end
 local vehicle=seated and entry.vehicle or dofile(directory..'native-controls.lua')().actor(pc,true,true,function(actor)
  local tracked=placement.spawned[actor:GetAddress()]
  return tracked and same(tracked.world,world)
 end)
 if not valid(vehicle) then return end
 local rows={}
 vehicle.SeatComponents:ForEach(function(index,ref)
  local seat=ref:get()
  if valid(seat) then rows[#rows+1]={index=index,name=nameFor(seat,index),status=seatStatus(seat,character)} end
 end)
 if #rows==0 then return end
 local menu={world=world,pc=pc,vehicle=vehicle,character=character,seated=seated,rows=rows,hadCursor=pc.bShowMouseCursor,left=keyDown(1)}
 api.active=menu
 draw(menu)
 local runtime=FoxholeGameThreadRuntime
 menu.bindings=runtime.bindings;runtime.bindings={}
 menu.input=true
 default('WidgetBlueprintLibrary'):SetInputMode_UIOnly(pc,menu.widget,false)
 pc.bShowMouseCursor=true
 LoopAsync(16,function()
  local ok,done=pcall(poll,menu)
  if not ok then api.close();api.log('Vehicle seat menu: '..tostring(done));return true end
  return done
 end)
end
function api.install(log)
 api.log=log
 if api.installed then return end
 hotkeys.bind('VehicleSeatMenu',nil,function() ExecuteInGameThread(function()
  local ok,err=pcall(api.show)
  if not ok then api.close();log('Vehicle seat menu: '..tostring(err)) end
 end) end)
 api.installed=true
end
return api
