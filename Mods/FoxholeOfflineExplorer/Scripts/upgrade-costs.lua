-- Original recipes are kept separately because sandbox initialization clears
-- the live game's requirements to make local upgrades free to perform.
local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local f=assert(io.open(directory..'upgrade-costs.json','rb'))
local data=dofile(directory..'save-json.lua').decode(f:read('*a'));f:close()
local api={}
local names
local function valid(o) return o and o:IsValid() end
local function enumNames()
    if names then return names end
    names={}
    StaticFindObject('/Script/War.EFortModificationType'):ForEachName(function(name,value)
        names[value]=name:ToString():match('::(.+)$')
    end)
    return names
end
function api.stages(code,seen)
    seen=seen or {};if seen[code] then return {} end;seen[code]=true
    local result={}
    local parents=data.parents[code]
    if parents and #parents==1 then result=api.stages(parents[1],seen) end
    result[#result+1]=code
    return result
end
function api.modifications(actor)
    local result={};local unknown=0
    local slots=actor.ModificationSlots
    if not slots then return result,unknown end
    for i=1,slots:GetArrayNum() do
        local slot=slots[i]
        if valid(slot) and type(slot.ActiveType)=='number' and slot.ActiveType~=0 then
            local kind=enumNames()[slot.ActiveType]
            local class=valid(slot.DataClass) and slot.DataClass:GetFullName():match('%.([^%.]+)$')
            local definition=class and data.slots[class]
            -- Some slots override the shared data class with their own recipes.
            local ownerClass=actor:GetClass():GetFullName():match('%.([^%.]+)$')
            local override=ownerClass and data.slots[ownerClass..':'..slot:GetFName():ToString()]
            local tiers=(override and override[kind]) or (definition and definition[kind])
            local recipe=tiers and (tiers['T'..tostring(actor.Tier)] or tiers.T1)
            if recipe then result[#result+1]=recipe else unknown=unknown+1 end
        end
    end
    return result,unknown
end
return api
