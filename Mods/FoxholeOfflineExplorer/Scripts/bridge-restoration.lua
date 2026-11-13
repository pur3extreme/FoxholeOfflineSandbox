-- Map-authored road drawbridges carry the approach meshes on their proxy components.
-- Standalone does not create the persistent dock actors that normally replace them.
local function valid(object)
    return object and object:IsValid()
end

return function(world, pc)
    if not valid(world) or valid(world.NetDriver) or not valid(world.AuthorityGameMode)
        or not world.AuthorityGameMode:IsA('/Script/War.SimGameMode')
        or not valid(pc) or not pc:IsLocalController() or not pc:HasAuthority() then return 0 end

    local prefix = world:GetFullName():gsub('^World ', '') .. ':'
    local restored = 0
    for _, bridge in ipairs(FindAllOf('Drawbridge') or {}) do
        if valid(bridge) and not bridge.bIsRailBridge and not bridge.bHidden
            and bridge:GetFullName():find(prefix, 1, true) and bridge:HasAuthority() then
            for _, proxy in ipairs({bridge.SideAProxy, bridge.SideBProxy}) do
                if valid(proxy) and valid(proxy.StaticMesh) and not valid(proxy.SpawnedLoadingDock) then
                    local hidden = proxy.bHiddenInGame
                    local visible = proxy:IsVisible()
                    local collision = proxy:GetCollisionEnabled()
                    if hidden then proxy:SetHiddenInGame(false, false) end
                    if not visible then proxy:SetVisibility(true, false) end
                    if collision == 0 then proxy:SetCollisionEnabled(3) end -- Query and physics.
                    if hidden or not visible or collision == 0 then restored = restored + 1 end
                end
            end
        end
    end
    return restored
end
