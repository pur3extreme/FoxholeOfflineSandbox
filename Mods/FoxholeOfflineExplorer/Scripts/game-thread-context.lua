-- Match UE4SS's game-thread registry marker while the native window-thread
-- scheduler executes callbacks. Nested engine hooks may clear this shared flag.
return function()
 if _G.FoxholeGameThreadContext then return _G.FoxholeGameThreadContext end
 local api={}
 function api.call(fn,...)
  local registry=debug.getregistry();local previous=registry.IsInGameThread
  registry.IsInGameThread=true
  local result=table.pack(pcall(fn,...))
  registry.IsInGameThread=previous
  if not result[1] then error(result[2],0) end
  return table.unpack(result,2,result.n)
 end
 local loadAsset=LoadAsset
 LoadAsset=function(...)
  local runtime=_G.FoxholeGameThreadRuntime
  if runtime and runtime.running then return api.call(loadAsset,...) end
  return loadAsset(...)
 end
 _G.FoxholeGameThreadContext=api
 return api
end
