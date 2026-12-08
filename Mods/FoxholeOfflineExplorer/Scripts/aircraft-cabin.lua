local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local api={}
local function valid(o) return o and o:IsValid() end

function api.isParatrooper(vehicle)
    return vehicle:GetFullName():match('^BPAircraftParatrooper[CW]_C ')~=nil
end

function api.exitOutside(world,vehicle,pawn)
    local center,extent={},{}
    vehicle:GetActorBounds(true,center,extent)
    local position=vehicle:K2_GetActorLocation()
    local yaw=math.rad(vehicle:K2_GetActorRotation().Yaw+90)
    local dx,dy=math.cos(yaw),math.sin(yaw)
    local side=math.abs(dx)*(extent.X or 0)+math.abs(dy)*(extent.Y or 0)
    local x,y=(center.X or position.X)+dx*(math.max(side,500)+150),(center.Y or position.Y)+dy*(math.max(side,500)+150)
    local z=pawn:K2_GetActorLocation().Z
    local system=StaticFindObject('/Script/Engine.Default__KismetSystemLibrary')
    local ground=assert(package.loadlib(directory..'foxhole-world-v20-r3.dll','ground_height'))
    local hit,height=ground(system:GetAddress(),world:GetAddress(),x,y)
    if hit==1 then z=math.max(z,height+pawn.CapsuleComponent:GetScaledCapsuleHalfHeight()+5) end
    assert(pawn:K2_SetActorLocation({X=x,Y=y,Z=z},false,{},true),'Paratrooper exit relocation failed')
end

return api
