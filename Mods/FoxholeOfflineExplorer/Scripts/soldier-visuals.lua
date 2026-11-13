local function valid(object) return object and object:IsValid() end

return function(pawn,team)
    local count=0
    local components=pawn:K2_GetComponentsByClass(StaticFindObject('/Script/Engine.SkeletalMeshComponent'))
    for _,ref in ipairs(components) do
        local component=ref:get()
        local mesh=valid(component) and component.SkeletalMesh
        if valid(mesh) then
            local folder,name=mesh:GetFullName():match(' (/Game/Meshes/Character/[^.]+/)[^/.]+%.([^/.]+)$')
            if folder and name then
                local stem,gender,faction=name:match('^(Soldier%a+)([FM])([CW])$')
                if stem and ((team==1 and faction=='C') or (team==0 and faction=='W')) then
                    local replacement=stem..gender..(team==1 and 'W' or 'C')
                    local asset=LoadAsset(folder..replacement..'.'..replacement)
                    if valid(asset) then
                        component:SetSkeletalMesh(asset,false)
                        count=count+1
                    end
                end
            end
        end
    end
    return count
end
