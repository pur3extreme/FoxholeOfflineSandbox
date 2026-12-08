-- Four-option range selector, using the same retained native UMG menu as seats.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
if _G.FoxholeAIRangeMenu then return _G.FoxholeAIRangeMenu end
local api={};_G.FoxholeAIRangeMenu=api
local hotkeys=dofile(directory..'hotkeys.lua')
local function valid(o)return o and o:IsValid()end
local function default(class)return StaticFindObject('/Script/UMG.Default__'..class)end
local normal={R=.045,G=.055,B=.06,A=.95}
local highlight={R=.22,G=.30,B=.25,A=1}
local rowHeight,width=30,240
local function draw(menu)
 local layout=default('WidgetLayoutLibrary')
 local size=layout:GetViewportSize(menu.world)
 local scale=layout:GetViewportScale(menu.world)
 assert(scale>0 and size.X>0 and size.Y>0,'Range menu viewport is unavailable')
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
  assert(valid(o),'Could not create range menu '..class)
  return o
 end
 local widget=make('UserWidget',menu.pc);menu.widget=widget
 widget:SetOwningPlayer(menu.pc)
 local tree=make('WidgetTree',widget);widget.WidgetTree=tree
 local grid=make('HorizontalBox',tree);tree.RootWidget=grid
 local text=StaticFindObject('/Script/Engine.Default__KismetTextLibrary')
 local font=LoadAsset('/Game/Fonts/Renner_FontFamily.Renner_FontFamily')
 local setFont=assert(package.loadlib(directory..'foxhole-vehicle-v52-r3.dll','explorer_ui_text_font'))
 local setColor=assert(package.loadlib(directory..'foxhole-vehicle-v52-r3.dll','explorer_ui_text_color'))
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
  return border,value
 end
 for i=1,columns do
  local column=make('VerticalBox',tree);grid:AddChildToHorizontalBox(column)
  row(column,'AI RANGE DISPLAY',true,true)
  for j=(i-1)*perColumn+1,math.min(i*perColumn,#menu.rows) do
   local item=menu.rows[j]
   item.border,item.label=row(column,item.name..(item.status and '  ('..item.status..')' or ''),false,not item.status)
  end
 end
 widget:SetVisibility(3)
 widget:AddToViewport(150)
 widget:SetDesiredSizeInViewport({X=width*columns,Y=height})
 widget:SetPositionInViewport({X=menu.x,Y=menu.y},false)
end
function api.close()
 local menu=api.active;if not menu then return end;api.active=nil
 local runtime=_G.FoxholeGameThreadRuntime
 if menu.bindings then
  for _,binding in ipairs(runtime.bindings)do menu.bindings[#menu.bindings+1]=binding end
  for _,binding in ipairs(menu.bindings)do binding.held=true end
  runtime.bindings=menu.bindings;runtime.groupBindings=nil
 end
 if valid(menu.widget)then menu.widget:RemoveFromParent()end
 if menu.input and valid(menu.pc)then
  local widgets=default('WidgetBlueprintLibrary');widgets:SetInputMode_GameOnly(menu.pc);widgets:SetFocusToGameViewport();menu.pc.bShowMouseCursor=menu.hadCursor
 end
end
local function key(k)return k~=0 and (hotkeys.state(k)&2)~=0 end
local function chordDown(action)
 local b=hotkeys.get(action);if not key(b.key)then return false end
 for _,m in ipairs(b.modifiers)do if not key(m)then return false end end;return true
end
function api.poll(menu)
 if api.active~=menu then return true end
 if (_G.FoxholeGameThreadRuntime or {}).inputBlocked then
  menu.left=key(1);menu.toggle=chordDown('ToggleAIRanges');return false
 end
 local world=menu.ranges.context()
 local toggle=chordDown('ToggleAIRanges')
 if not valid(world)or world:GetAddress()~=menu.world:GetAddress()or not menu.widget:IsInViewport()or chordDown('Cancel')or toggle and not menu.toggle then api.close();return true end
 menu.toggle=toggle
 local cursor=menu.layout:GetMousePositionOnViewport(menu.world)
 local i=math.floor((cursor.Y-menu.y)/rowHeight)
 local item=cursor.X>=menu.x and cursor.X<menu.x+width and i>=1 and i<=#menu.rows and menu.rows[i]or nil
 if item~=menu.hover then
  if menu.hover then menu.hover.border:SetBrushColor(normal)end
  if item then item.border:SetBrushColor(highlight)end;menu.hover=item
 end
 local left=key(1);local clicked=left and not menu.left;menu.left=left
 if clicked then
  if item and item.togglePowered then
   menu.ranges.setPowered(not menu.ranges.powered)
   item.name=(menu.ranges.powered and '[x] 'or '[ ] ')..'Powered bunkers'
   item.label:SetText(StaticFindObject('/Script/Engine.Default__KismetTextLibrary'):Conv_StringToText(item.name))
   return false
  end
  api.close();if item then menu.ranges.setMode(item.mode)end;return true
 end
 return false
end
function api.show(ranges,log)
 if api.active then api.close();return end
 local world,pc=ranges.context();assert(world,'AI range menu requires the standalone world')
 if (_G.FoxholeVehicleSeatMenu or {}).active or (_G.FoxholeVehicleBrowser or {}).active then return end
 local selected=ranges.active and (ranges.filter or 'both')or 'none'
 local rows={}
 for _,pair in ipairs({{'none','None'},{'anti_tank','Only anti-tank'},{'anti_infantry','Only anti-infantry'},{'both','Both'}})do
  rows[#rows+1]={mode=pair[1],name=(pair[1]==selected and '* 'or '  ')..pair[2]}
 end
 rows[#rows+1]={togglePowered=true,name=(ranges.powered and '[x] 'or '[ ] ')..'Powered bunkers'}
 local menu={world=world,pc=pc,ranges=ranges,rows=rows,hadCursor=pc.bShowMouseCursor,left=key(1),toggle=chordDown('ToggleAIRanges')};api.active=menu
 local ok,err=pcall(function()
  draw(menu)
  local runtime=_G.FoxholeGameThreadRuntime;menu.bindings=runtime.bindings;runtime.bindings={};runtime.groupBindings=nil
  menu.input=true;default('WidgetBlueprintLibrary'):SetInputMode_UIOnly(pc,menu.widget,false);pc.bShowMouseCursor=true
 end)
 if not ok then api.close();error(err)end
 LoopAsync(16,function()local ok,done=pcall(api.poll,menu);if not ok then api.close();log('AI range menu: '..tostring(done));return true end;return done end)
end
return api

