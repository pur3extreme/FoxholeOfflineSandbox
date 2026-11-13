local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
-- Verify a new world and reinitialize each native region, not only startup.
return function(context,recover,log)
 local api={}
 function api.watch(previous,map,onReady)
  local token={previous=previous:GetAddress(),name=map.name:lower(),attempts=0}
  api.pending=token
  LoopAsync(500,function()
   if api.pending~=token or token.finished then return true end
   token.attempts=token.attempts+1
   ExecuteInGameThread(function()
    if api.pending~=token or token.finished then return end
    local ok,world,statics=pcall(context)
    if not ok then return end
    local name=world:GetFName():ToString():lower()
    if world:GetAddress()==token.previous or name~=token.name then return end
    local mode=world.AuthorityGameMode
    if not mode or not mode:IsValid() or not mode:IsA('/Script/War.SimGameMode') then return end
    local pc=statics:GetPlayerController(world,0)
    if not pc or not pc:IsValid() or not pc:IsLocalController() or not pc:HasAuthority() then return end
    local hud=pc:GetHUD()
    if not hud or not hud:IsValid() then return end
    recover(world,statics)
    local runwayOK,runwayError=pcall(function() dofile(directory..'runway-restoration.lua').watch(world,pc,log) end)
    if not runwayOK then log('Region runway restoration failed: '..tostring(runwayError)) end
    token.finished=true;api.pending=nil;api.readyWorld=world:GetAddress()
    log('Region ready: '..map.name..'; player, equipment and building restored.')
    if onReady then ExecuteInGameThread(function() onReady(world,statics) end) end
   end)
   if token.attempts>=720 then
    api.pending=nil;token.finished=true
    log('Region travel timed out before reaching '..map.name..'; travel was not confirmed.')
   end
   return token.finished
  end)
 end
 return api
end
