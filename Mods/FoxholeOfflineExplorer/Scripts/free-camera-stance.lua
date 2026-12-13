-- Scope native stance inputs to free camera; leave normal controls intact.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local api={saved={}}
local function valid(o) return o and o:IsValid() end
function api.leave()
    if valid(api.settings) then
        local changed=false
        for index,entry in pairs(api.saved) do
            local mapping=api.settings.ActionMappings[index]
            if mapping and mapping.ActionName:ToString()==entry.blocked then
                mapping.ActionName=FName(entry.original);changed=true
            end
        end
        if changed then api.settings:ForceRebuildKeymaps() end
    end
    api.saved={};api.settings=nil
end
function api.enter(world,pc,pawn,seated)
    assert(valid(world) and not valid(world.NetDriver) and pc:IsLocalController() and pc:HasAuthority(),
        'Free camera stance control requires standalone authority')
    if not seated then
        local stand=assert(package.loadlib(directory..'foxhole-vehicle-v25-r4.dll','explorer_stand'))
        assert(stand(world:GetAddress(),pc:GetAddress(),pawn:GetAddress())>=0,'Native standing transition unavailable')
    end
    api.leave()
    local settings=StaticFindObject('/Script/Engine.Default__InputSettings')
    assert(valid(settings),'Stance input settings unavailable')
    api.settings=settings
    settings.ActionMappings:ForEach(function(index,param)
        local mapping=param:get()
        local name=mapping.ActionName:ToString()
        if name=='Toggle Crouch' or name=='Toggle Prone' then
            local blocked='Explorer Free Camera '..name
            api.saved[index]={original=name,blocked=blocked}
            mapping.ActionName=FName(blocked)
        end
    end)
    if next(api.saved) then settings:ForceRebuildKeymaps() end
end
return api
