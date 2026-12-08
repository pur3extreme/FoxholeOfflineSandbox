local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
return function(world,pc,log)
    local pawn=pc.Pawn
    if not pawn or not pawn:IsValid() then return false end
    local slots=pawn.EquipmentItemHolderItems
    if slots:GetArrayNum()<1 then return false end
    local hammer=slots[1].ItemComponent
    if not hammer or not hammer:IsValid() or not hammer:IsA('/Script/War.HammerComponent') or not hammer.bIsEquipped then return false end
    assert(hammer:GetOwner():GetAddress()==pawn:GetAddress(),'Upgrade hammer owner mismatch')
    local mode=assert(package.loadlib(directory..'foxhole-vehicle-v26-r3.dll','explorer_hammer_upgrade_mode'))
    assert(mode(world:GetAddress(),pc:GetAddress(),hammer:GetAddress())==1,'Native hammer upgrade mode unavailable')
    return true
end
