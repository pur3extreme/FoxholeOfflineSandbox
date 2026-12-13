-- The copied client validates placement but does not create a server-side actor.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local bridge
local function valid(o) return o and o:IsValid() end
return function(world,pc,code,location,rotation,pitch,snap,connector,manual,blueprint,log)
    assert(valid(world) and not valid(world.NetDriver) and valid(world.AuthorityGameMode)
        and world.AuthorityGameMode:IsA('/Script/War.SimGameMode') and pc:IsLocalController()
        and pc:HasAuthority() and pc.Role==3,'Local structure spawn requires standalone authority')
    if (_G.FoxholeBuildingSaves or {}).busy then log('Placement paused during save/load'); return end
    if not bridge then
        dofile(directory .. 'placement-version.lua')(directory .. '../../../War-Win64-Shipping.exe')
        local err; bridge,err=package.loadlib(directory .. 'foxhole-placement-v10-r4.dll','validate'); assert(bridge,err)
    end
    local result,status,x,y,z,rp,ry,rr,existing=bridge(pc:GetAddress(),code:GetComparisonIndex(),
        location:GetStructAddress(),rotation,pitch,snap:GetStructAddress(),connector:GetStructAddress(),manual:GetStructAddress())
    log('Local native validation result=' .. tostring(result) .. '; status=' .. tostring(status) .. '; existing actor=' .. tostring(existing))
    if result~=0 or existing~=0 then return end
    local cdo
    local ghost=pc.BuildGhost
    if valid(ghost) and valid(ghost.CDO) and ghost.CDO.CodeName:ToString()==code:ToString() then cdo=ghost.CDO end
    if not cdo then
        for _,entry in pairs((_G.FoxholeBuildSandbox or {}).saved or {}) do
            local o=entry.object
            if valid(o) and o.CodeName:ToString()==code:ToString() then cdo=o; break end
        end
    end
    assert(cdo,'Validated structure default unavailable: ' .. code:ToString())

    -- This client returns success with an untouched identity output transform.
    -- The native request already contains the ghost's placement position/angles.
    if x==0 and y==0 and z==0 and rp==0 and ry==0 and rr==0 then
        x,y,z=location.X,location.Y,location.Z
        rp,ry,rr=pitch,rotation,0
    end
    local shape=dofile(directory..'connector-shape.lua').capture(manual)
    local actor=dofile(directory..'structure-create.lua')(world,pc,cdo,code,{X=x,Y=y,Z=z},{Pitch=rp,Yaw=ry,Roll=rr},blueprint,log,shape)
    dofile(directory..'building-saves.lua').record(world,actor,cdo,blueprint)
    return actor
end
