-- Native status events only: no tooltip, tick callback, collision changes or scans.
local api=_G.FoxholePipeDiagnostics or {last={}}
_G.FoxholePipeDiagnostics=api
local function valid(o) return o and o:IsValid() end
function api.install(context,log)
    if api.installed then return end
    local names={}
    local enum=StaticFindObject('/Script/War.EPlacementStatus')
    if valid(enum) then enum:ForEachName(function(n,v) names[v]=n:ToString() end) end
    RegisterHook('/Script/War.SimPlayerController:ClientShowPlacementStatus',function(ctx,status)
        local pc=ctx:get()
        if not context(pc) then return end
        local ghost=pc.BuildGhost
        if not valid(ghost) or not valid(ghost.CDO) then return end
        local code=ghost.CDO.CodeName:ToString()
        if not code:find('Pipe',1,true) then return end
        local value=status:get()
        local signature=code..':'..tostring(value)
        local key=pc:GetAddress()
        if api.last[key]==signature then return end
        api.last[key]=signature
        log('Pipe preview '..code..': '..(names[value] or tostring(value)))
        -- Cursor context is not necessarily the actor causing a rejection.
        local ok,detail=pcall(function()
            local hit=ghost.PlacementHitActor:Get()
            local cursor=valid(hit) and hit:GetFullName() or 'none'
            local selfHit=valid(hit) and hit:GetAddress()==ghost:GetAddress()
            return 'cursor actor='..cursor..'; preview self-hit='..tostring(selfHit)
                ..'; requires foundation='..tostring(ghost.CDO.bIsBuiltOnFoundation)
                ..'; min length='..tostring(ghost.CDO.ConnectorMinLength)
                ..'; max length='..tostring(ghost.CDO.ConnectorMaxLength)
        end)
        log('Pipe preview context: '..tostring(detail))
    end)
    api.installed=true
end
return api
