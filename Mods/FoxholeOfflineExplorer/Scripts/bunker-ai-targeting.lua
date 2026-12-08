-- Visibility must start at the same native gun muzzle used to emit the shot.
local d=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
return function(api)
 local cycle=dofile(d..'day-night.lua')
 local engine=FindFirstOf('GameEngine')
 local check=assert(package.loadlib(d..'foxhole-bunker-ai-targeting-v1-r3.dll','target_check'))
 return function(id,target,ignore,retaliating)
  local row=api.turrets[id]
  if not row or not row.actor:IsValid()then return 0 end
  if not engine or not engine:IsValid()then engine=FindFirstOf('GameEngine')end
  local world=engine and engine:IsValid()and engine.GameViewport and engine.GameViewport.World
  if not world or not world:IsValid()then return 0 end
  api.world=world
  local system=StaticFindObject('/Script/Engine.Default__KismetSystemLibrary')
  local ok,flags,block,x,y,z,tx,ty,tz=check(id,target,api.world:GetAddress(),row.actor:GetAddress(),system:GetAddress(),ignore)
  if ok==1 and not retaliating then
   local limit=cycle.rangeLimit(row.object,world)
   if limit then
    local origin=row.object:K2_GetComponentLocation()
    if (tx-origin.X)^2+(ty-origin.Y)^2+(tz-origin.Z)^2>limit^2 then ok=0;flags=flags&(~1)end
   end
  end
  return ok,flags,block,x,y,z,tx,ty,tz
 end
end
