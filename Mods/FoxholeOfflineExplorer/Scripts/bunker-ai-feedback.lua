-- Cosmetic only: neither this handler nor the native shot observer deals damage.
local d=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local function valid(o)return o and o:IsValid()end
return function(api,world,pc,point,report)
 local now=api.clock()
 -- Real-damage hits are reported in chat with the target, damage and health left.
 if report then dofile(d..'hit-report.lua').add(pc,report.actor,report.taken,report.left)end
 if now<(api.nextHitFeedback or 0)then return end
 api.nextHitFeedback=now+100
 if not valid(api.bloodTemplate)then api.bloodTemplate=LoadAsset('/Game/FX/BloodSplat.BloodSplat')end
 assert(valid(api.bloodTemplate),'Native blood splatter particle unavailable')
 local statics=StaticFindObject('/Script/Engine.Default__GameplayStatics')
 -- One-shot native particle; automatic destruction and no component pool.
 statics:SpawnEmitterAtLocation(world,api.bloodTemplate,point,{Pitch=0,Yaw=0,Roll=0},{X=1,Y=1,Z=1},true,0,true)
 -- Cosmetic hits would have done damage: say how to turn it on.
 if not report and not api.realDamage then dofile(d..'damage-off-hint.lua').show(pc);return end
 if now>=(api.nextHitHint or 0)then
  api.nextHitHint=now+250
  local text=StaticFindObject('/Script/Engine.Default__KismetTextLibrary'):Conv_StringToText('Hit')
  pc:Client_ShowHUDNotificationDuration(text,.7)
 end
end
