local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local function valid(o) return o and o:IsValid() end
-- UE4SS can raise a function as the error value; turn it into readable text.
local function describeError(err)
    for _=1,3 do
        if type(err)~='function' then break end
        local ok,detail=pcall(err)
        if ok or detail==err then
            local info=debug.getinfo(err,'S')
            return 'function error from '..tostring(info and (info.short_src..':'..tostring(info.linedefined)) or '?')..(ok and (' -> '..tostring(detail)) or '')
        end
        err=detail
    end
    return tostring(err)
end
_G.FoxholeDescribeError=describeError
return function(world,pc,cdo,code,position,angles,blueprint,log,shape)
    assert(valid(world) and not valid(world.NetDriver) and valid(world.AuthorityGameMode)
        and world.AuthorityGameMode:IsA('/Script/War.SimGameMode') and pc:IsLocalController()
        and pc:HasAuthority() and pc.Role==3,'Structure creation requires standalone authority')
    if not (_G.FoxholeStructureUpgrades or {}).installed then
        local ok,err=pcall(function() dofile(directory..'structure-upgrades.lua')(log) end)
        if not ok then log('Upgrade controls initialization failed: '..tostring(err)) end
    end
    local upgrades=_G.FoxholeStructureUpgrades
    if upgrades and upgrades.installed and upgrades.inputRevision~=21 and not upgrades.refreshInput then
        local function upgradeContext(controller)
            local engine=FindFirstOf('GameEngine')
            local current=valid(engine) and valid(engine.GameViewport) and engine.GameViewport.World
            if not valid(current) or valid(current.NetDriver) or not valid(current.AuthorityGameMode)
                or not current.AuthorityGameMode:IsA('/Script/War.SimGameMode') then return end
            if valid(controller) and controller:IsLocalController() and controller:HasAuthority() and controller.Role==3 then return current end
        end
        upgrades.poll=dofile(directory..'structure-upgrade-input.lua')(upgrades,upgradeContext,log)
        upgrades.inputRevision=21
        log('Upgrade cursor input refreshed: E outside building mode')
    end
    if upgrades and upgrades.installed and upgrades.inputRevision~=21 and upgrades.refreshInput then upgrades.refreshInput(); upgrades.inputRevision=21 end
    if not (_G.FoxholeBaseRequirements or {}).readyWorld then
        dofile(directory..'base-requirements.lua').apply(world,pc,log)
    end
    local x,y,z=position.X,position.Y,position.Z
    local rp,ry,rr=angles.Pitch,angles.Yaw,angles.Roll
    if blueprint then
        local cls=cdo.BuildSiteClass
        if not valid(cls) then cls=StaticFindObject('/Script/War.StructureBuildSite') end
        assert(valid(cls),'Native build site class unavailable')
        local defer=assert(package.loadlib(directory..'foxhole-placement-v10-r3.dll','spawn_deferred'))
        local address=defer(world:GetAddress(),cls:GetAddress(),x,y,z,rp,ry,rr,pc:GetAddress())
        assert(address~=0,'Deferred blueprint spawn failed')
        local site
        for _,o in ipairs(FindAllOf('BuildSite') or {}) do if o:GetAddress()==address then site=o; break end end
        assert(valid(site),'Deferred blueprint wrapper unavailable')
        site.StructureBeingBuiltCodeName=code
        site.TeamId=((_G.FoxholeBunkerAI or {}).active and _G.FoxholeBunkerAI.buildTeam(pc) or pc.Pawn.TeamId)
        if shape then dofile(directory..'connector-shape.lua').apply(site,shape) end
        site.RemainingExpiryTime=3600
        local initialize=assert(package.loadlib(directory..'foxhole-world-v20-r3.dll','initialize_blueprint'))
        assert(initialize(site:GetAddress(),cdo:GetAddress())==1,'Native blueprint default initialization unavailable')
        local finish=assert(package.loadlib(directory..'foxhole-world-v20-r3.dll','finish_connector'))
        assert(finish(site:GetAddress(),x,y,z,rp,ry,rr)==1,'Native blueprint finish unavailable')
        site.RemainingExpiryTime=3600
        log('Placed local blueprint: '..site:GetFullName())
        return site
    end
    -- The crane's build-menu class is a temporary RailVehicleProxy, not the completed vehicle.
    if code:ToString()=='LargeCrane' then
        local path='/Game/Blueprints/Vehicles/Cranes/BPLargeCrane.BPLargeCrane_C'
        local cls=StaticFindObject(path)
        if not valid(cls) then cls=LoadAsset(path) end
        assert(valid(cls),'Completed Sky Hauler class unavailable')
        local crane=world:SpawnActor(cls,{X=x,Y=y,Z=z},{Pitch=rp,Yaw=ry,Roll=rr})
        assert(valid(crane),'Completed Sky Hauler spawn failed')
        crane.TeamId=((_G.FoxholeBunkerAI or {}).active and _G.FoxholeBunkerAI.buildTeam(pc) or pc.Pawn.TeamId)
        crane:SetActorHiddenInGame(false)
        crane.bIsVehicleLocked=false
        local vehicles=dofile(directory..'vehicle-placement.lua')
        vehicles.fillFuel(crane)
        vehicles.spawned[crane:GetAddress()]={actor=crane,world=world}
        log('Placed completed local Sky Hauler: '..crane:GetFullName())
        return crane
    end
    local actor
    if shape then
        log('Connector creation: deferred spawn '..code:ToString())
        -- Construction/BeginPlay must see the endpoint configuration, rather than
        -- generating the default-length spline and trying to edit meshes afterward.
        local shapes=dofile(directory..'connector-shape.lua')
        local defer=assert(package.loadlib(directory..'foxhole-placement-v10-r3.dll','spawn_deferred'))
        -- Visual terrain-cull covers are generated during construction only if
        -- their template does not read as NoCollision (see connector-shape.lua).
        shapes.withVisualCovers(function()
            local address=defer(world:GetAddress(),cdo:GetClass():GetAddress(),x,y,z,rp,ry,rr,pc:GetAddress())
            log('Connector creation: returned address '..tostring(address))
            assert(address~=0,'Deferred connector spawn failed')
            for _,o in ipairs(FindAllOf('BuildableStructure') or {}) do
                if o:GetAddress()==address then actor=o; break end
            end
            assert(valid(actor),'Deferred connector wrapper unavailable')
            local stage='copy connector configuration'
            local ok,err=xpcall(function()
                shapes.apply(actor,shape)
                stage='assign connector faction'
                actor.TeamId=((_G.FoxholeBunkerAI or {}).active and _G.FoxholeBunkerAI.buildTeam(pc) or pc.Pawn.TeamId)
                stage='finish connector construction'
                local finish=assert(package.loadlib(directory..'foxhole-world-v20-r3.dll','finish_connector'))
                assert(finish(actor:GetAddress(),x,y,z,rp,ry,rr)==1,'Native connector finish unavailable')
            end,function(err) return stage..': '..tostring(err)..'\n'..debug.traceback() end)
            if not ok then actor:K2_DestroyActor(); error(err,0) end
        end)
        local covers=shapes.restoreVisualCovers(actor)
        if covers>0 then log('Connector terrain cull covers: '..covers..' instances') end
    else
        local ok,spawned=pcall(function() return world:SpawnActor(cdo:GetClass(),{X=x,Y=y,Z=z},{Pitch=rp,Yaw=ry,Roll=rr}) end)
        if ok and valid(spawned) then actor=spawned else
            -- Same native deferred spawn + FinishSpawning route as vehicles and connectors.
            log('UE4SS SpawnActor unavailable for '..code:ToString()..' ('..(ok and 'no actor' or describeError(spawned))..'); using native deferred spawn')
            local defer=assert(package.loadlib(directory..'foxhole-placement-v10-r3.dll','spawn_deferred'))
            local address=defer(world:GetAddress(),cdo:GetClass():GetAddress(),x,y,z,rp,ry,rr,pc:GetAddress())
            assert(address and address~=0,'Deferred structure spawn failed')
            for _,o in ipairs(FindAllOf('BuildableStructure') or {}) do
                if o:GetAddress()==address then actor=o; break end
            end
            assert(valid(actor),'Deferred structure wrapper unavailable')
            local finish=assert(package.loadlib(directory..'foxhole-world-v20-r3.dll','finish_connector'))
            assert(finish(actor:GetAddress(),x,y,z,rp,ry,rr)==1,'Native structure finish unavailable')
        end
    end
    assert(valid(actor),'Validated local structure spawn failed')
    -- Cosmetic setup must not lose a spawned actor (callers would leave duplicates).
    local visualsOk,visualsErr=pcall(function() dofile(directory..'structure-visuals.lua')(actor,pc) end)
    if not visualsOk then log('Structure visuals setup failed: '..describeError(visualsErr)) end
    if shape then
        local rebuild=assert(package.loadlib(directory..'foxhole-world-v20-r3.dll','rebuild_connector'))
        local generated=false
        for _,component in ipairs(FindAllOf('SplineConnectorComponent') or {}) do
            local owner=component:GetOwner()
            if valid(owner) and owner:GetAddress()==actor:GetAddress() then
                generated=rebuild(actor:GetAddress(),component:GetAddress())==1 or generated
            end
        end
        log('Forced connector path regeneration: '..tostring(generated))
        local meshes=0
        for _,kind in ipairs({'SplineMeshComponent','InstancedStaticMeshComponent'}) do
            for _,component in ipairs(FindAllOf(kind) or {}) do
                local owner=component:GetOwner()
                if valid(owner) and owner:GetAddress()==actor:GetAddress() and valid(component.StaticMesh) then meshes=meshes+1 end
            end
        end
        log('Connector mesh initialization: '..meshes..' spline/instanced mesh components')
    end
    if code:ToString()=='PowerLine' then dofile(directory..'power-lines.lua').configure(actor,world,shape,log) end
    if (_G.FoxholeBunkerAI or {}).active then
        local aiOk,aiErr=pcall(_G.FoxholeBunkerAI.initialize,actor,pc)
        if not aiOk then log('Bunker AI setup failed: '..describeError(aiErr)) end
    end
    log('Placed finished local structure: ' .. actor:GetFullName() .. '; position=' .. x .. ',' .. y .. ',' .. z)
    return actor
end
