-- Called only for actors created by the standalone factory, never map scenery.
local function valid(o) return o and o:IsValid() end
return function(actor,pc)
    if actor:IsA('/Script/War.TeamStructure') then
        actor.TeamId=(_G.FoxholeBunkerAI or {}).active and _G.FoxholeBunkerAI.buildTeam(pc) or pc.Pawn.TeamId
        actor:OnRep_TeamIdNotify()
    end
    if actor:IsA('/Script/War.TunnelNode') then actor.bCanBeHidden=false end
    if type(actor.Health)=='number' and type(actor.MaxHealth)=='number' and actor.Health<=0 then
        actor.Health=actor.MaxHealth
    end
    -- OnRep_Health takes the previous health value.
    actor:OnRep_Health(actor.Health)
    local visibility=actor.MeshVisibilityComponent
    if valid(visibility) then
        visibility:SetComponentTickEnabled(false)
        for _,field in ipairs({'Meshes','AnimatedMeshes'}) do
            visibility[field]:ForEach(function(_,param)
                local mesh=param:get()
                if valid(mesh) then mesh:SetHiddenInGame(false,false); mesh:SetVisibility(true,false) end
            end)
        end
    end
    local stealth=actor.StealthComponent
    if valid(stealth) then stealth:SetComponentTickEnabled(false) end
    actor:SetActorHiddenInGame(false)
end
