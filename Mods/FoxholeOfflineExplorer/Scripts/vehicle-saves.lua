-- Vehicle rows share the building save's global creation order.
local d=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
if _G.FoxholeVehicleSaves and _G.FoxholeVehicleSaves.revision==7 then return _G.FoxholeVehicleSaves end
local json=dofile(d..'save-json.lua');local api=_G.FoxholeVehicleSaves or {};api.revision=7;_G.FoxholeVehicleSaves=api
local function valid(o)return o and o:IsValid()end
local function read(name)local f=assert(io.open(d..name,'rb'));local v=json.decode(f:read('*a'));f:close();return v end
api.catalog=read('vehicle-catalog.json');api.byCode={};api.byClass={}
for i,row in ipairs(api.catalog)do row.index=i;api.byCode[row.code]=row;api.byClass[row.class]=row end
function api.identify(actor)
 local path=actor:GetClass():GetFullName():match('^[^ ]+ (.+)$')
 return api.byClass[path]
end
function api.adopt(saves,world)
 local known={};for _,entry in ipairs(saves.entries)do if valid(entry.actor)then known[entry.actor:GetAddress()]=true end end
 local candidates={}
 for _,entry in pairs((_G.FoxholeVehiclePlacement or {}).spawned or{})do
  if valid(entry.actor)and valid(entry.world)and entry.world:GetAddress()==world:GetAddress()and not known[entry.actor:GetAddress()]then
   local row=api.identify(entry.actor);if row then candidates[#candidates+1]={actor=entry.actor,row=row}end
  end
 end
 -- Older sessions have no vehicle order. Adopt those after existing structures,
 -- in actor allocation order; all future spawns are recorded at creation time.
 table.sort(candidates,function(a,b)return a.actor:GetAddress()<b.actor:GetAddress()end)
 for _,entry in ipairs(candidates)do saves.recordVehicle(world,entry.actor,entry.row,saves.nextOrder+1)end
end
function api.capture(entry,orders)
 local actor=entry.actor;local model=assert(api.byCode[entry.code]or api.identify(actor),'Vehicle is absent from the spawn catalog')
 local p,r,s=actor:K2_GetActorLocation(),actor:K2_GetActorRotation(),actor:GetActorScale3D()
 local row={kind='vehicle',order=entry.order,code=model.code,class=model.class,blueprint=false,
 position={X=p.X,Y=p.Y,Z=p.Z},rotation={Pitch=r.Pitch,Yaw=r.Yaw,Roll=r.Roll},scale={X=s.X,Y=s.Y,Z=s.Z}}
 local root=actor.RootComponent;row.groundOffset=valid(root)and root:IsA('/Script/Engine.CapsuleComponent')and type(root.CapsuleHalfHeight)=='number'and root.CapsuleHalfHeight*s.Z or 200
 if type(actor.TeamId)=='number'then row.team=actor.TeamId end
 if type(actor.Health)=='number'then row.health=actor.Health end
 if model.vet and type(actor.Tier)=='number'then local base=actor:GetClass():GetCDO().Tier;if type(base)=='number'and actor.Tier>base then row.vet=math.min(2,actor.Tier-base)end end
 local fuel=actor.FuelTank;if fuel and type(fuel.RemainingFuel)=='number'then row.fuel=fuel.RemainingFuel end
 if actor:IsA('/Script/War.RailVehicle')then
  row.rail=true;local links={}
  for _,other in ipairs({actor.TrainInfo.Front,actor.TrainInfo.Back})do if valid(other)and orders[other:GetAddress()]then links[#links+1]=orders[other:GetAddress()]end end
  if #links>0 then row.links=links end
 end
 return row
end
function api.validate(row)
 local model=api.byCode[row.code];assert(model and model.class==row.class,'Unknown vehicle code/class: '..tostring(row.code))
 assert(row.blueprint==false,'Vehicle blueprints are not supported')
 assert(row.groundOffset==nil or type(row.groundOffset)=='number'and row.groundOffset==row.groundOffset and row.groundOffset>=0 and row.groundOffset<=1e6,'Invalid vehicle ground offset')
 assert(row.rail==nil or type(row.rail)=='boolean','Invalid rail vehicle status')
 assert(row.vet==nil or row.vet==0 or row.vet==1 or row.vet==2,'Invalid vehicle vet level')
 assert(row.fuel==nil or type(row.fuel)=='number'and row.fuel==row.fuel and row.fuel>=0 and row.fuel<=1e9,'Invalid vehicle fuel')
 if row.links then
  assert(row.rail==true,'Only rail vehicles may have train connections')
  assert(type(row.links)=='table'and #row.links<=2,'Invalid train connections')
  for _,order in ipairs(row.links)do assert(type(order)=='number'and order%1==0 and order>0 and order~=row.order,'Invalid linked car order')end
 end
end
function api.resolve(row)
 api.validate(row);local class=StaticFindObject(row.class)
 if not valid(class)then class=LoadAsset(row.class)end
 assert(valid(class)and class:IsA('/Script/CoreUObject.Class'),'Vehicle class unavailable: '..row.class)
 local cdo=class:GetCDO();assert(valid(cdo)and cdo:IsA('/Script/War.SimVehicle'),'Save class is not a vehicle')
 local rail=cdo:IsA('/Script/War.RailVehicle');assert(row.rail==nil or row.rail==rail,'Vehicle rail status does not match its class');row.rail=rail or nil
 if row.autoElevation and not row.vehicleRaised then
  local root=cdo.RootComponent;local height=valid(root)and root:IsA('/Script/Engine.CapsuleComponent')and root.CapsuleHalfHeight or 200
  row.position.Z=row.position.Z+(type(height)=='number'and height or 200);row.vehicleRaised=true
 end
 return cdo
end
function api.restore(world,pc,row)
 local placement=assert(_G.FoxholeVehiclePlacement,'Vehicle placement is not initialized')
 local model=assert(api.byCode[row.code]);local actor=placement.spawnAt(world,pc,model.index,row.position,row.rotation,nil,{order=row.order,vet=row.vet})
 if row.fuel~=nil then
  local fuel=actor.FuelTank
  if fuel and type(fuel.FuelCapacity)=='number'and fuel.FuelCapacity>0 then
   local old={RemainingFuel=fuel.RemainingFuel,FuelCapacity=fuel.FuelCapacity,FuelItemCodeName=fuel.FuelItemCodeName,bCanSiphon=fuel.bCanSiphon,bCanRefuelFromTanker=fuel.bCanRefuelFromTanker}
   fuel.RemainingFuel=math.min(row.fuel,fuel.FuelCapacity);actor:OnRep_FuelTank(old)
  end
 end
 return actor
end
function api.finish(world,pc,rows,entries,log)
 log=log or print
 -- Loading requires an on-foot local character. Enable the native visibility
 -- bypass before the first vehicle tick, including in already-running clients.
 if valid(pc.Pawn) and pc.Pawn:IsA('/Script/War.PlayerCharacter')then pc.Pawn.bDisablePlayerFogOfWar=true end
 local byOrder={};for _,entry in ipairs(entries)do if valid(entry.actor)then byOrder[entry.order]=entry.actor end end
 local rails=dofile(d..'vehicle-rail.lua');local unbound={}
 for _,row in ipairs(rows)do if row.kind=='vehicle'and row.rail then
  local actor=assert(byOrder[row.order],'Restored train missing');local ctx=rails.context(world,row)
  local snap=rails.restoreSnap(ctx,row.position,row.rotation.Yaw)
  if snap then rails.bind(world,pc,actor,snap)
  else
   unbound[row.order]=true
   log('Import warning: '..row.code..' has no compatible track beneath its planned position; kept unbound. Move it onto matching track to drive it.')
  end
 end end
 local linked={};local couple
 for _,row in ipairs(rows)do if row.kind=='vehicle'then for _,other in ipairs(row.links or{})do
  local a,b=math.min(row.order,other),math.max(row.order,other);local key=a..':'..b
  if not linked[key] and not unbound[a] and not unbound[b] then
   linked[key]=true;local actor,partner=assert(byOrder[a],'Linked car missing'),assert(byOrder[b],'Linked car missing')
   couple=couple or assert(package.loadlib(d..'foxhole-rail-coupling-v2-r4.dll','rail_couple'))
   assert(couple(world:GetAddress(),actor:GetAddress(),partner:GetAddress(),0)==0,'Restored train cars could not be coupled')
  end
 end end end
 -- Native rail binding/coupling can temporarily hide a newly created car.
 -- Finish its visibility after the entire train batch, rather than before it.
 for _,row in ipairs(rows)do if row.kind=='vehicle'then
  local actor=byOrder[row.order];if valid(actor)then actor:SetActorHiddenInGame(false)end
 end end
end
return api
