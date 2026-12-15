local d=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local api=_G.FoxholeSkyHauler or {frames={}};_G.FoxholeSkyHauler=api
local function valid(o) return o and o:IsValid() end
local game=dofile(d..'game-thread-context.lua')().call
local function context(pc)
 local engine=FindFirstOf('GameEngine');local w=valid(engine) and valid(engine.GameViewport) and engine.GameViewport.World
 if not valid(w) or valid(w.NetDriver) or not valid(w.AuthorityGameMode) or not w.AuthorityGameMode:IsA('/Script/War.SimGameMode')
  or not valid(pc) or not pc:IsLocalController() or not pc:HasAuthority() or pc.Role~=3 or not valid(pc.Pawn) then return end
 return w
end
function api.fund(world,pc,site,blueprint,log)
 assert(context(pc) and context(pc):GetAddress()==world:GetAddress(),'Sky Hauler funding requires standalone authority')
 assert(valid(site) and site:IsA('/Script/War.RailVehicleBuildSite') and site.VehicleCodeName:ToString()=='LargeCrane','Not a Sky Hauler rail build site')
 local expected=blueprint and 1 or 250
 local fund=assert(package.loadlib(d..'foxhole-sky-hauler-v1-r5.dll','fund_rail_site'))
 local status,address,remaining,paid=fund(world:GetAddress(),pc:GetAddress(),site:GetAddress(),FName('LargeCrane'):GetComparisonIndex(),FName('FacilityMaterials2'):GetComparisonIndex(),expected)
 assert(status==1 or status==2,'Native Sky Hauler funding failed: '..tostring(status))
 if status==1 then
  game(function() site:OnRep_ResourceRequirements() end)
  log('Sky Hauler blueprint funded with '..paid..' PCONS; remaining='..remaining)
  return site
 end
 local actor
 for _,candidate in ipairs(FindAllOf('SimVehicle') or {}) do if valid(candidate) and candidate:GetAddress()==address then actor=candidate;break end end
 assert(valid(actor),'Completed Sky Hauler wrapper unavailable')
 local vehicles=dofile(d..'vehicle-placement.lua');vehicles.fillFuel(actor);vehicles.spawned[address]={actor=actor,world=world}
 local cls=StaticFindObject('/Game/Blueprints/Structures/BPLargeCraneVehicleProxy.BPLargeCraneVehicleProxy_C')
 if valid(cls) then dofile(d..'building-saves.lua').record(world,actor,cls:GetCDO(),false) end
 log('Sky Hauler funded with '..paid..' PCONS and completed natively: '..actor:GetFullName())
 return actor
end
-- The crane is a vehicle, but remains a deletable layout object.
function api.deleteTarget(pc,native)
 return dofile(d..'deletion-target.lua')(pc,dofile(d..'native-controls.lua')())
end
function api.install(log)
 api.log=log
 dofile(d..'sky-hauler-controls.lua')
 if api.installed then return end
 local controls=dofile(d..'native-controls.lua')()
 RegisterHook('/Script/War.SimPlayerController:ServerBuildRailVehicle',function(ctx)
  local pc=ctx:get();local w=context(pc);local frame={};local key=pc:GetAddress();local stack=api.frames[key] or {};api.frames[key]=stack;stack[#stack+1]=frame
  if not w or (_G.FoxholeBuildingSaves or {}).busy then return end
  frame.world=w;frame.blueprint=controls.blueprint();frame.before={}
  for _,site in ipairs(FindAllOf('RailVehicleBuildSite') or {}) do if valid(site) then frame.before[site:GetAddress()]=true end end
 end,function(ctx)
  local pc=ctx:get();local key=pc:GetAddress();local stack=api.frames[key];if not stack or #stack==0 then return end
  local frame=table.remove(stack);if #stack==0 then api.frames[key]=nil end
  if not frame.world then return end
  for _,site in ipairs(FindAllOf('RailVehicleBuildSite') or {}) do
   if valid(site) and not frame.before[site:GetAddress()] and site.VehicleCodeName:ToString()=='LargeCrane' then
    local captured=site
    ExecuteInGameThread(function()
     local ok,err=pcall(game,api.fund,frame.world,pc,captured,frame.blueprint,api.log)
     if not ok then for i=1,12 do if type(err)=='function' then local _,v=pcall(err);err=v end end;api.log('Sky Hauler: '..tostring(err)) end
    end)
   end
  end
 end)
 api.installed=true;log('Sky Hauler rail build sites: finished placement funds 250 PCONS; P blueprint funds 1 PCON')
end
return api
