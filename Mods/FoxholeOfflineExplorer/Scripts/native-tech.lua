-- Native availability queries expect faction tech-tree actors even in a local world.
local function valid(o) return o ~= nil and o:IsValid() end
return function(world,pc,log)
    assert(valid(world) and not valid(world.NetDriver) and valid(world.AuthorityGameMode)
        and world.AuthorityGameMode:IsA('/Script/War.SimGameMode')
        and pc:IsLocalController() and pc:HasAuthority(), 'Tech initialization requires native standalone authority')
    local gs=world.GameState
    assert(valid(gs),'Native game state unavailable')
    local class
    for _,field in ipairs({'ColonialTechTree','WardenTechTree'}) do
        local tree=gs[field]
        if not valid(tree) then
            class=class or LoadAsset('/Game/Blueprints/TechTree/BPTechTree.BPTechTree_C')
            assert(valid(class),'Native tech-tree class unavailable')
            tree=world:SpawnActor(class,{X=0,Y=0,Z=0},{})
            assert(valid(tree),'Native tech-tree spawn failed')
            gs[field]=tree
            log('Created local ' .. field)
        end
        local bits=tree.TechUnlockBits
        assert(bits:GetArrayNum()>0,'Native tech-tree unlock storage unavailable')
        for i=1,bits:GetArrayNum() do bits[i]=4294967295 end
        if field=='ColonialTechTree' then gs:OnRep_ColonialTechTree() else gs:OnRep_WardenTechTree() end
        log(field .. ' unlocked: ' .. bits:GetArrayNum() .. ' words; first=' .. tostring(bits[1]))
    end
end
