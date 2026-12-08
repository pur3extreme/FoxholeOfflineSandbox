local directory = debug.getinfo(1, 'S').source:sub(2):match('^(.*[/\\])')
-- Native standalone helpers. Caller validates the world, controller and pawn.
return function(world, pc, action, log)
    local function perform()
    local pawn = pc.Pawn
    if action == 'initialize' then
        -- Sandbox visibility must follow exploration, not the character's
        -- multiplayer fog radius (which hides distant imported vehicles).
        pawn.bDisablePlayerFogOfWar = true
        local faction=os.getenv('FOXHOLE_FACTION')
        local team=faction=='Warden' and 1 or 0
        local ai=_G.FoxholeBunkerAI;if ai and ai.active then team=ai.playerTeam(pc)end
        if (faction and (pc.PlayerState.TeamId ~= team or pawn.TeamId ~= team)) or pc.PlayerState.TeamId < 0 or pawn.TeamId == 255 then
            pc.PlayerState.TeamId = team
            pawn.TeamId = team
            pawn:OnRep_TeamIdNotify()
            log('Standalone starter faction initialized to team '..team)
        end
    elseif action == 'build' then
        dofile(directory .. 'native-tech.lua')(world,pc,log)
        if not _G.FoxholeBuildGuardRegistered then
            dofile(directory .. 'build-guard.lua')
            _G.FoxholeBuildGuardRegistered = true
        end
        log('Requesting standalone native allow-hammer-to-build-all')
        pc:ClientAllowHammerToBuildAll(true)
        log('Native build-all request returned; controller role=' .. tostring(pc.Role))
        dofile(directory .. 'build-sandbox.lua')(world,pc,log)
        dofile(directory .. 'native-placement.lua')(world,pc,log)

    elseif action == 'hammer' then
        if not _G.FoxholeEquipGuardRegistered then dofile(directory .. 'equip-guard.lua'); _G.FoxholeEquipGuardRegistered=true end
        local class = LoadAsset('/Game/Blueprints/ItemPickups/BPWorkHammerPickup.BPWorkHammerPickup_C')
        assert(class and class:IsValid(), 'Work hammer class unavailable')
        local cdo = class:GetCDO()
        log('Hammer native equipment slot=' .. tostring(cdo.EquipmentSlot) .. '; component=' .. cdo.ItemComponentClass:GetFullName())
        local slots = pawn.EquipmentItemHolderItems
        assert(slots:GetArrayNum() >= 1, 'Primary equipment slot unavailable')
        local item = slots[1]
        local component = item.ItemComponent
        local created = false
        if not component or not component:IsValid() or not component:IsA('/Script/War.HammerComponent') then
            created = true
            component = StaticConstructObject(cdo.ItemComponentClass,pawn,0,0,0,nil,false,false,nil)
            assert(component and component:IsValid(), 'Native hammer component construction failed')
        end
        log('Hammer owner=' .. component:GetOwner():GetFullName())
        item.CodeName=cdo.CodeName
        item.StackSize=1
        item.PickupCDO=cdo
        item.ItemComponent=component
        local holder=pawn.EquipmentItemHolder
        if created then
            item.HolderId=math.max(1, holder.NextHolderId)
            holder.NextHolderId=item.HolderId+1
        end
        pawn:OnRep_EquipmentItemHolderItems()
        component.bCanBuild=true
        component.bIsEquipped=true
        component:OnRep_IsEquipped()
        component:Activate(true)
        pawn:ClientSyncActivityStateSequence(0,0)
        log('Primary WorkHammer initialized; equipped=' .. tostring(component.bIsEquipped) .. '; canBuild=' .. tostring(component.bCanBuild) .. '; character role=' .. tostring(pawn.Role))
    elseif action == 'uniform' or action == 'pilot-uniform' then
        log('Uniform before=' .. tostring(pawn.UniformType) .. '; backpack slots=' .. pawn.ItemHolderItems:GetArrayNum())
        local pilot = action == 'pilot-uniform'
        local team = pc.PlayerState.TeamId
        local asset = 'BP' .. (pilot and 'PilotUniform' or 'SoldierUniform') .. (team == 1 and 'W' or 'C') .. 'Pickup'
        local class = LoadAsset('/Game/Blueprints/ItemPickups/Uniforms/' .. asset .. '.' .. asset .. '_C')
        assert(class and class:IsValid(), 'Uniform class unavailable')
        local cdo = class:GetCDO()
        log('Native uniform=' .. cdo.CodeName:ToString() .. '; type=' .. tostring(cdo.UniformType) .. '; equipment slot=' .. tostring(cdo.EquipmentSlot))
        local slots = pawn.EquipmentItemHolderItems
        local index = cdo.EquipmentSlot + 1
        assert(index <= slots:GetArrayNum(), 'Uniform equipment slot unavailable')
        local equipped = slots[index]
        log('Equipping soldier uniform in existing equipment index ' .. index)
        equipped.CodeName = cdo.CodeName
        equipped.StackSize = 1
        equipped.PickupCDO = cdo
        pawn:OnRep_EquipmentItemHolderItems()
        pawn.UniformType = cdo.UniformType
        pawn:OnRep_UniformType()
        -- A standalone pawn can already have its final TeamId while its
        -- Blueprint still uses the default Colonial team visuals.
        pawn:BPSetTeamVisuals(pc.PlayerState.TeamId)
        if not pilot then
            local changed=dofile(directory..'soldier-visuals.lua')(pawn,team)
            log('Soldier faction meshes updated: '..changed)
        end
        log('Uniform after=' .. tostring(pawn.UniformType) .. '; backpack slots=' .. pawn.ItemHolderItems:GetArrayNum())
    elseif action == 'supplies' then
        local function give(asset, count, offset)
            log('Loading starter asset: ' .. asset)
            local class = LoadAsset('/Game/Blueprints/ItemPickups/' .. asset .. '.' .. asset .. '_C')
            assert(class and class:IsValid(), 'Item class unavailable: ' .. asset)
            local cdo = class:GetCDO()
            local p = pawn:K2_GetActorLocation()
            local pickup = world:SpawnActor(class,{X=p.X+offset,Y=p.Y,Z=p.Z},{})
            assert(pickup and pickup:IsValid(), 'Starter pickup spawn failed')
            local item = pickup.ItemInstance
            item.CodeName = cdo.CodeName
            item.StackSize = count
            item.PickupCDO = cdo
            pickup:OnRep_ItemInstance()
            log('Taking guarded native pickup: ' .. cdo.CodeName:ToString() .. ' x' .. count)
            pawn:ServerTakePickup(pickup)
            log('Guarded pickup request returned; character role=' .. tostring(pawn.Role))
        end
        give('BPWorkHammerPickup',1,80)
        give('BPWoodPickup',100,110)
        log('Starter pickup requests completed. Check inventory before building; F2 retries.')
    elseif action == 'status' then
        local gs=world.GameState
        if gs and gs:IsValid() then
            log('Availability war phase=' .. tostring(gs.WarPhase) .. '; gameplay flags=' .. tostring(gs.GameplayFlags.Flags))
            for _,field in ipairs({'ColonialTechTree','WardenTechTree'}) do
                local tree=gs[field]
                log(field .. ' valid=' .. tostring(tree and tree:IsValid()))
                if tree and tree:IsValid() then log(field .. ' bits=' .. tostring(tree.TechUnlockBits:GetArrayNum())) end
            end
        end
        log('Native faction: player=' .. tostring(pc.PlayerState.TeamId) .. ' character=' .. tostring(pawn.TeamId))
        for _, field in ipairs({'ItemHolderItems','EquipmentItemHolderItems'}) do
            local items = pawn[field]
            log(field .. ' count=' .. tostring(items:GetArrayNum()))
            items:ForEach(function(index, param)
                local item = param:get()
                log(field .. '[' .. index .. '] ' .. item.CodeName:ToString() .. ' x' .. tostring(item.StackSize))
            end)
        end
    end
    end
    local ok, err = pcall(perform)
    if not ok then
        if type(err) == 'function' then local success, detail = pcall(err); err = detail end
        log('Native tool failed: ' .. tostring(err))
    end
end



