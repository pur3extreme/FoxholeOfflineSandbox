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
local function position(name)
    return name:lower():gsub('_gen_variable',''):gsub('infrastructure','infra'):gsub('defense',''):gsub('modslotcomponent',''):gsub('modslot',''):gsub('component',''):gsub('slot',''):gsub('[^%w]','')
end
local function recipeFor(actor,slot,kind)
    local class=valid(slot.DataClass) and slot.DataClass:GetFullName():match('%.([^%.]+)$')
    local definition=class and data.slots[class]
    local ownerClass=actor:GetClass():GetFullName():match('%.([^%.]+)$')
    local override=ownerClass and data.slots[ownerClass..':'..slot:GetFName():ToString()]
    local tiers=(override and override[kind]) or (definition and definition[kind])
    return tiers and (tiers['T'..tostring(actor.Tier)] or tiers.T1)
end
function api.modifications(actor,planned)
    local result={};local unknown=0
    local slots=actor.ModificationSlots
    if planned then
        -- Build sites have no active modification slots. Price their saved intent
        -- against the target structure CDO's original slot definitions.
        for _,mod in ipairs(planned) do
            local recipe
            if slots then for i=1,slots:GetArrayNum() do
                local slot=slots[i]
                if valid(slot) and (not mod.slot or slot:GetFName():ToString()==mod.slot)
                    and (not mod.position or position(slot:GetFName():ToString())==position(mod.position)) then
                    recipe=recipeFor(actor,slot,mod.kind)
                    if recipe then break end
                end
            end end
            if not recipe then
                -- CDOs can have an empty runtime ModificationSlots array. Use the
                -- cooked component-to-data-class mapping, never a guessed recipe.
                local owner=actor:GetClass():GetFullName():match('%.([^%.]+)$')
                for name,class in pairs((data.structureSlots or {})[owner] or {}) do
                    if (not mod.slot or name==mod.slot) and (not mod.position or position(name)==position(mod.position)) then
                        local override=data.slots[owner..':'..name]
                        local definition=data.slots[class]
                        local tiers=(override and override[mod.kind]) or (definition and definition[mod.kind])
                        recipe=tiers and (tiers['T'..tostring(actor.Tier)] or tiers.T1)
                        if recipe then break end
                    end
                end
            end
            if recipe then result[#result+1]=recipe else unknown=unknown+1 end
        end
    elseif slots then
        for i=1,slots:GetArrayNum() do
            local slot=slots[i]
            if valid(slot) and type(slot.ActiveType)=='number' and slot.ActiveType~=0 then
                local recipe=recipeFor(actor,slot,enumNames()[slot.ActiveType])
                if recipe then result[#result+1]=recipe else unknown=unknown+1 end
            end
        end
    end
    return result,unknown
end
return api
