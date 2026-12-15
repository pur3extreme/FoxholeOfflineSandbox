-- Round speed gauge for ground vehicles, drawn with the native aircraft instrument art.
-- The dial range is built from the occupied vehicle's own movement max speed:
-- mph on the outer ring, km/h on an inner ring, and a red band from the
-- vehicle's normal top speed to the end of the scale.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local api=_G.FoxholeTruckSpeedometer or {}
_G.FoxholeTruckSpeedometer=api
local function valid(o) return o and o:IsValid() end
local function same(a,b) return valid(a) and valid(b) and a:GetAddress()==b:GetAddress() end

-- Matches the plane SPD dial: full circle, zero at the top, eight labels 45 degrees apart.
local SIZE=130            -- dial size in viewport units (texture art is 120x120)
local TITLE=18            -- space above the dial for the SPD caption
local SWEEP=360
local START=0             -- needle angle at zero; 0 degrees points straight up
local DIVISIONS=8
local MPH=0.0223694       -- cm/s to mph
local KMH_PER_MPH=1.609344
local HEADROOM=1.12       -- the dial runs at least this far past top speed, for the red band
local STEPS={1,2,3,4,5,6,8,10,12,15,20,25,30,40,50,75,100}

local function make(class,outer)
 local o=StaticConstructObject(StaticFindObject('/Script/UMG.'..class),outer,0,0,0,nil,false,false,nil)
 assert(valid(o),'Speed gauge widget construction failed: '..class)
 return o
end
local function texture(name)
 local t=LoadAsset('/Game/Textures/UI/'..name..'.'..name)
 assert(valid(t),'Native instrument texture unavailable: '..name)
 return t
end

-- Smallest round mph step whose eight divisions reach past the vehicle's top speed.
local function scaleFor(top)
 top=math.max(top,3)*HEADROOM
 for _,step in ipairs(STEPS) do
  if step*DIVISIONS>=top then return step,step*DIVISIONS end
 end
 return 100,100*DIVISIONS
end
-- Round km/h step giving at most eight inner labels over the same range.
local function innerStep(kmhMaximum)
 for _,step in ipairs(STEPS) do
  if kmhMaximum/step<=8 then return step end
 end
 return 100
end

-- Wheeled/tracked vehicles top out where engine force meets drag:
-- EngineForce = AirResistance*v^2 + RollingResistance*v  (v in m/s).
-- Measured on a heavy truck: predicted 15.7 m/s at full rate, 16.1 m/s at the
-- 1.05 road rate; it plateaued at 16.2 m/s. GetMaxSpeed (~31 m/s) is never reached.
local function topSpeed(vehicle)
 local movement=vehicle:GetMovementComponent()
 if not valid(movement) then return 0 end
 if movement:IsA('/Script/War.RWDVehicleMovementComponent') then
  local force,air,rolling=movement.EngineForce,movement.AirResistance,movement.RollingResistance
  if type(force)=='number' and force>0 and type(air)=='number' and type(rolling)=='number' and air>=0 and rolling>=0 then
   local v
   if air>0 then v=(-rolling+math.sqrt(rolling*rolling+4*air*force))/(2*air)
   elseif rolling>0 then v=force/rolling end
   if v and v>0 then return math.min(v*100,movement:GetMaxSpeed())*MPH end
  end
 end
 return movement:GetMaxSpeed()*MPH
end

function api.supported(vehicle)
 if not valid(vehicle) or vehicle:IsA('/Script/War.AirVehicle') or vehicle:IsA('/Script/War.LargeShip') then return false end
 local movement=vehicle:GetMovementComponent()
 if not valid(movement) then return false end
 return movement:IsA('/Script/War.RWDVehicleMovementComponent')
  or movement:GetClass():GetFullName()=='Class /Script/War.SimpleVehicleMovementComponent'
end

function api.stop()
 api.token=nil
 local g=api.gauge;api.gauge=nil
 if g and valid(g.widget) then g.widget:RemoveFromParent() end
end

local function text(g,tree,size,r,gr,b)
 local t=make('TextBlock',tree)
 -- The native font helper accepts 8pt and up; smaller text is 8pt scaled down.
 assert(g.setFont(t:GetAddress(),g.font:GetAddress(),g.fontInfo:GetAddress(),math.max(size,8))==1,'Speed gauge font setup failed')
 if size<8 then t:SetRenderScale({X=size/8,Y=size/8}) end
 assert(g.setColor(t:GetAddress(),g.slateColor:GetAddress(),r,gr,b,1)==1,'Speed gauge color setup failed')
 t:SetJustification(1)
 return t
end
local function place(canvas,child,x,y,w,h)
 local slot=canvas:AddChildToCanvas(child)
 slot:SetPosition({X=x,Y=y});slot:SetSize({X=w,Y=h})
 return slot
end
local function label(g,value,radius,angle,size,r,gr,b)
 local c=SIZE/2
 local rad=math.rad(angle)
 local t=text(g,g.tree,size,r,gr,b)
 t:SetText(g.textLib:Conv_StringToText(tostring(value)))
 place(g.canvas,t,c+math.sin(rad)*radius-15,TITLE+c-math.cos(rad)*radius-8,30,16)
 g.marks[#g.marks+1]=t
end

-- (Re)draw labels and red band for a new top speed; the background art carries the ticks.
local function buildScale(g,top)
 for _,w in ipairs(g.marks or {}) do if valid(w) then w:RemoveFromParent() end end
 g.marks={}
 local step,maximum=scaleFor(top)
 g.top,g.maximum,g.step=top,maximum,step
 local c=SIZE/2
 -- Red band: short red bars along the rim from top speed round to the end of the dial.
 local from=START+SWEEP*top/maximum
 local to=START+SWEEP
 local count=math.max(2,math.floor((to-from)/4))
 for i=0,count do
  local angle=from+(to-from)*i/count
  local rad=math.rad(angle)
  local bar=make('Image',g.tree)
  bar:SetColorAndOpacity({R=.85,G=.08,B=.05,A=.9})
  local w,h,radius=3.2,6,SIZE*0.445
  place(g.canvas,bar,c+math.sin(rad)*radius-w/2,TITLE+c-math.cos(rad)*radius-h/2,w,h)
  bar:SetRenderTransformAngle(angle)
  g.marks[#g.marks+1]=bar
 end
 -- Outer ring: mph.
 for i=0,DIVISIONS-1 do
  label(g,i*step,SIZE*0.35,START+SWEEP*i/DIVISIONS,8,.95,.95,.95)
 end
 -- Inner ring: km/h at the matching needle positions (zero sits under the needle hub).
 local kmhMaximum=maximum*KMH_PER_MPH
 local kstep=innerStep(kmhMaximum)
 local value=kstep
 while value<kmhMaximum*0.97 do
  local angle=START+SWEEP*(value/KMH_PER_MPH)/maximum
  -- Leave the bottom of the inner ring to the mph / km/h readouts.
  if angle<130 or angle>230 then label(g,value,SIZE*0.21,angle,6,.62,.78,.25) end
  value=value+kstep
 end
end

local function build(pc,vehicle,top)
 local g={vehicle=vehicle}
 g.setFont=assert(package.loadlib(directory..'foxhole-vehicle-v52-r5.dll','explorer_ui_text_font'))
 g.setColor=assert(package.loadlib(directory..'foxhole-vehicle-v52-r5.dll','explorer_ui_text_color'))
 g.font=LoadAsset('/Game/Fonts/Renner_FontFamily.Renner_FontFamily')
 assert(valid(g.font),'Speed gauge font unavailable')
 g.fontInfo=StaticFindObject('/Script/SlateCore.SlateFontInfo')
 g.slateColor=StaticFindObject('/Script/SlateCore.SlateColor')
 g.textLib=StaticFindObject('/Script/Engine.Default__KismetTextLibrary')
 local widget=make('UserWidget',pc);widget:SetOwningPlayer(pc)
 local tree=make('WidgetTree',widget);widget.WidgetTree=tree
 local canvas=make('CanvasPanel',tree);tree.RootWidget=canvas
 g.widget,g.tree,g.canvas=widget,tree,canvas
 local background=make('Image',tree)
 background:SetBrushFromTexture(texture('AircraftInstrumentBackground'),false)
 place(canvas,background,0,TITLE,SIZE,SIZE)
 buildScale(g,top)
 -- Readouts sit below the hub so the inner km/h ring stays clear.
 g.value=text(g,tree,9,.95,.95,.95)
 place(canvas,g.value,SIZE/2-35,TITLE+SIZE/2+8,70,16)
 g.unit=text(g,tree,6,.62,.78,.25)
 g.unit:SetText(g.textLib:Conv_StringToText('km/h'))
 place(canvas,g.unit,SIZE/2-20,TITLE+SIZE/2+21,40,12)
 g.title=text(g,tree,9,.92,.92,.92)
 g.title:SetText(g.textLib:Conv_StringToText('SPD'))
 place(canvas,g.title,SIZE/2-30,0,60,16)
 g.needle=make('Image',tree)
 g.needle:SetBrushFromTexture(texture('AircraftInstrumentNeedle'),false)
 place(canvas,g.needle,0,TITLE,SIZE,SIZE)
 g.needle:SetRenderTransformAngle(START)
 widget:SetVisibility(3) -- HitTestInvisible
 widget:AddToViewport(40)
 widget:SetAlignmentInViewport({X=0,Y=1})
 widget:SetDesiredSizeInViewport({X=SIZE,Y=SIZE+TITLE})
 return g
end

-- Same slot as the plane ALT dial: just right of the minimap, bottom edge 25 units up.
local function layout(g,world)
 local lib=StaticFindObject('/Script/UMG.Default__WidgetLayoutLibrary')
 local size=lib:GetViewportSize(world)
 local scale=lib:GetViewportScale(world)
 if g.viewX==size.X and g.viewY==size.Y and g.viewScale==scale then return end
 g.viewX,g.viewY,g.viewScale=size.X,size.Y,scale
 g.widget:SetPositionInViewport({X=344*scale,Y=size.Y-25*scale},true)
end

function api.start(world,pc,vehicle,pawn,log)
 api.stop()
 if not api.supported(vehicle) then return end
 local token={};api.token=token
 local waited=0
 LoopAsync(33,function()
  if api.token~=token then return true end
  if not valid(world) or not valid(pc) or not valid(vehicle) or not valid(pawn) or not same(pawn.CurrentVehicle,vehicle) then
   api.stop();return true
  end
  local g=api.gauge
  local top=topSpeed(vehicle)
  if not g then
   -- Max speed reads 0 until native movement initialization settles.
   if top<=0 and waited<60 then waited=waited+1;return false end
   local ok,err=pcall(function() g=build(pc,vehicle,top);api.gauge=g end)
   if not ok then api.stop();if log then log('Speed gauge unavailable: '..tostring(err)) end;return true end
   if log then log(string.format('Speed gauge shown: top %.1f mph, dial 0-%d mph',top,g.maximum)) end
  end
  if not valid(g.widget) then api.stop();return true end
  layout(g,world)
  -- Rebuild the scale if the vehicle's normal top speed changes noticeably.
  if top>0 and math.abs(top-g.top)>g.top*0.02 then buildScale(g,top) end
  local v=vehicle:GetVelocity()
  local speed=math.sqrt(v.X*v.X+v.Y*v.Y)*MPH
  local shown=g.shown or 0
  shown=shown+(speed-shown)*0.35
  g.shown=shown
  g.needle:SetRenderTransformAngle(START+SWEEP*math.min(shown,g.maximum)/g.maximum)
  local rounded=math.floor(shown+0.5)
  if rounded~=g.lastText then
   g.lastText=rounded
   g.value:SetText(g.textLib:Conv_StringToText(rounded..' mph'))
   g.unit:SetText(g.textLib:Conv_StringToText(math.floor(shown*KMH_PER_MPH+0.5)..' km/h'))
  end
  return false
 end)
end
return api
