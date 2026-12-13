-- Data-only copy: never retain a borrowed RPC struct beyond its callback.
local api={}
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local function capture(config)
    if config and config.GetStructAddress then
        local read=assert(package.loadlib(directory..'foxhole-world-v20-r4.dll','read_connector'))
        local socket,x,y,z,pitch,yaw,roll,custom,flags=read(config:GetStructAddress())
        assert(type(socket)=='number','Native connector data unavailable')
        if socket<0 or socket==255 then return end
        return {SocketIndex=socket,TargetLocation={X=x,Y=y,Z=z},
            TargetRotation={Pitch=pitch,Yaw=yaw,Roll=roll},CustomData=custom,Flags=flags}
    end
    if not config or config.SocketIndex==nil or config.SocketIndex<0 or config.SocketIndex==255 then return end
    local p,r=config.TargetLocation,config.TargetRotation
    return {SocketIndex=config.SocketIndex,TargetLocation={X=p.X,Y=p.Y,Z=p.Z},
        TargetRotation={Pitch=r.Pitch,Yaw=r.Yaw,Roll=r.Roll},CustomData=config.CustomData,Flags=config.Flags}
end
function api.capture(config)
    local ok,result=xpcall(function() return capture(config) end,function(err)
        return 'Reading connector endpoint: '..tostring(err)..'\n'..debug.traceback()
    end)
    if not ok then error(result) end
    return result
end
function api.apply(actor,config)
    local target=actor.ConnectorConfiguration
    if target.GetStructAddress then
        local write=assert(package.loadlib(directory..'foxhole-world-v20-r4.dll','write_connector'))
        local p,r=config.TargetLocation,config.TargetRotation
        assert(write(target:GetStructAddress(),config.SocketIndex,p.X,p.Y,p.Z,r.Pitch,r.Yaw,r.Roll,config.CustomData,config.Flags)==1,
            'Native connector configuration write failed')
        return
    end
    target.SocketIndex=config.SocketIndex
    -- Write the reflected FVector/FRotator fields in place. Replacing either
    -- borrowed struct with a Lua table is not supported by this runtime.
    target.TargetLocation.X=config.TargetLocation.X
    target.TargetLocation.Y=config.TargetLocation.Y
    target.TargetLocation.Z=config.TargetLocation.Z
    target.TargetRotation.Pitch=config.TargetRotation.Pitch
    target.TargetRotation.Yaw=config.TargetRotation.Yaw
    target.TargetRotation.Roll=config.TargetRotation.Roll
    target.CustomData=config.CustomData
    target.Flags=config.Flags
end
-- Native manual placement selects socket 1 and stores the outward-facing
-- rotation. Planner imports used synthetic socket 0 and stored the tangent.
function api.pipeUsesSocketFacing(code,socketIndex)
    return code=='FacilityPipe' and socketIndex==1
end
function api.usesPipeEndMeshes(code)
    return code=='FacilityPipeOverhead' or code=='FacilityPipeUnderground'
end
function api.orientPlannerPipe(code,start,rotation,config)
    if not api.usesPipeEndMeshes(code) then return end
    config.SocketIndex=1
    -- Underground caps have independent authored headings.
    if code=='FacilityPipeUnderground' then return end
    -- Native placements use the far socket and face the span, including
    -- when Planner stores the far handle behind the actor's nominal yaw.
    local target=config.TargetLocation
    local yaw=math.deg(math.atan(target.Y-start.Y,target.X-start.X))
    rotation.Yaw=yaw
    config.TargetRotation.Yaw=((yaw+360)%360)-180
end
function api.restoreUndergroundCap(actor,config)
    -- The native update can retain the default front mesh on an angled span.
    -- The mesh faces the authored handle; its build socket faces the opposite way.
    local angles=config.TargetRotation
    for _,class in ipairs({'/Script/Engine.StaticMeshComponent','/Script/War.BuildSocketComponent'}) do
        for _,ref in ipairs(actor:K2_GetComponentsByClass(StaticFindObject(class))) do
            local component=ref:get()
            if component and component:IsValid() then
                local name=component:GetFName():ToString()
                if name=='FrontMesh' or name=='FrontSocket' then
                    local rotation={Pitch=angles.Pitch,Yaw=angles.Yaw,Roll=angles.Roll}
                    if name=='FrontSocket' then
                        rotation={Pitch=-angles.Pitch,Yaw=angles.Yaw+180,Roll=-angles.Roll}
                    end
                    local mobility=component.Mobility
                    if mobility~=2 then component:SetMobility(2) end
                    local ok,err=pcall(function()
                        component:K2_SetWorldLocation(config.TargetLocation,false,{},true)
                        component:K2_SetWorldRotation(rotation,false,{},true)
                    end)
                    if mobility~=2 then component:SetMobility(mobility) end
                    assert(ok,err)
                end
            end
        end
    end
end
-- Trench connectors dig the terrain visually with landscape/foliage-cull quad
-- covers. The native cover update (exe 0x9e3370 -> 0xc7b8f0) skips any cover
-- whose collision profile is NoCollision unless the world is a network client,
-- so standalone spawns got collision (floor cover) but no visual dig-out. Present
-- these visual-only templates under another profile name while the connector
-- is constructed; only the name changes, so collision stays disabled.
local visualCoverTemplates={
    '/Game/Blueprints/Structures/Trenches/BPTrenchConnectorCommon.BPTrenchConnectorCommon_C:BPLandscapeCullQuadCoverComponent_GEN_VARIABLE',
    '/Game/Blueprints/Structures/Trenches/BPTrenchConnectorCommon.BPTrenchConnectorCommon_C:BPFoliageCullQuadCoverComponent_GEN_VARIABLE',
}
local coverProxyProfile='Custom'
function api.withVisualCovers(fn)
    local swapped={}
    for _,path in ipairs(visualCoverTemplates) do
        local template=StaticFindObject(path)
        if template and template:IsValid() and template.BodyInstance.CollisionProfileName:ToString()=='NoCollision' then
            template.BodyInstance.CollisionProfileName=FName(coverProxyProfile)
            swapped[#swapped+1]=template
        end
    end
    local ok,result=pcall(fn)
    for _,template in ipairs(swapped) do
        if template:IsValid() then template.BodyInstance.CollisionProfileName=FName('NoCollision') end
    end
    if not ok then error(result,0) end
    return result
end
function api.restoreVisualCovers(actor)
    local class=StaticFindObject('/Script/War.QuadrilateralCoverComponent')
    if not (class and class:IsValid()) then return 0 end
    local covers=0
    for _,ref in ipairs(actor:K2_GetComponentsByClass(class)) do
        local component=ref:get()
        if component and component:IsValid()
            and component.BodyInstance.CollisionProfileName:ToString()==coverProxyProfile
            and component:GetCollisionEnabled()==0 then
            component.BodyInstance.CollisionProfileName=FName('NoCollision')
            covers=covers+component:GetInstanceCount()
        end
    end
    return covers
end
function api.restoreSpline(world,actor,code)
    -- Native placement builds the special pipe end meshes and bridge span.
    if api.usesPipeEndMeshes(code) then return end
    if not (code:find('^FacilityPipe') or code:find('RailTrack',1,true)) then return end
    local class=StaticFindObject('/Script/War.SplineConnectorComponent')
    local components=actor:K2_GetComponentsByClass(class)
    -- Some connectors, such as a straight overhead pipe, have no spline to rebuild.
    if #components==0 then return end
    assert(#components==1,'Ambiguous saved spline for '..code)
    local component=components[1]:get()
    local parent=component.AttachParent
    assert(parent and parent:IsValid(),'Saved spline has no attachment parent for '..code)
    local initialize=assert(package.loadlib(directory..'foxhole-world-v28-r4.dll','initialize_saved_connector'))
    local reverseEndTangent=actor:IsA('/Script/War.RailwayTrack')
        or api.pipeUsesSocketFacing(code,actor.ConnectorConfiguration.SocketIndex)
    assert(initialize(world:GetAddress(),actor:GetAddress(),component:GetAddress(),parent:GetAddress(),reverseEndTangent and 1 or 0)==1,
        'Could not restore the saved spline for '..code)
end
return api

