-- Runtime-only changes to copied-client structure defaults. Placement geometry is untouched.
local state = _G.FoxholeBuildSandbox or {saved={},started=false}
_G.FoxholeBuildSandbox = state
local function valid(o) return o ~= nil and o:IsValid() end
local function standalone(world)
    return valid(world) and not valid(world.NetDriver) and valid(world.AuthorityGameMode) and world.AuthorityGameMode:IsA('/Script/War.SimGameMode')
end
local function enumValue(enumName, member)
    local enum = StaticFindObject('/Script/War.' .. enumName)
    assert(valid(enum), enumName .. ' unavailable')
    local result
    enum:ForEachName(function(name,value)
        if name:ToString() == enumName .. '::' .. member then result=value; return true end
    end)
    assert(result ~= nil, enumName .. '::' .. member .. ' unavailable')
    return result
end
local function restore()
    if _G.FoxholeBaseRequirements then _G.FoxholeBaseRequirements.restore() end
    for _,entry in pairs(state.saved) do
        if valid(entry.object) then
            entry.object.ValidBuildTools = entry.tools
            entry.object.TechID = entry.tech
            if entry.distance~=nil then entry.object.MaxBuildDistance=entry.distance end

        end
    end
    state.saved = {}
end
return function(world,pc,log)
    assert(standalone(world) and pc:IsLocalController() and pc:HasAuthority(), 'Build sandbox requires native standalone authority')
    local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
    local surfacePass=assert(package.loadlib(directory..'foxhole-track-validation-v1-r5.dll','track_validation_enable'))
    assert(surfacePass(world:GetAddress(),pc:GetAddress())==1,'Native track surface validation unavailable')
    local pipePass=assert(package.loadlib(directory..'foxhole-pipe-validation-v2-r5.dll','pipe_validation_enable'))
    assert(pipePass(world:GetAddress(),pc:GetAddress())==1,'Native pipe surface validation unavailable')
    local toolHammer,techNone = enumValue('EBuildTool','Hammer'),enumValue('ETechID','None')
    local count = 0
    ForEachUObject(function(object)
        if valid(object) and object:IsA('/Script/War.BuildableStructure') then
            local name = object:GetFullName()
            if name:find('Default__',1,true) then
                if not state.saved[name] then state.saved[name]={object=object,tools=object.ValidBuildTools,tech=object.TechID,distance=object.MaxBuildDistance} end
                object.ValidBuildTools = toolHammer
                object.TechID = techNone
                if type(object.MaxBuildDistance)=='number' then object.MaxBuildDistance=1000000000 end
                count = count+1
            end
        end
    end)
    dofile(debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')..'base-requirements.lua').apply(world,pc,log)
    log('Offline build catalog: tool=auto-equipped Hammer, tech=None on ' .. count .. ' loaded structure defaults; placement checks retained')
    if not state.started then
        state.started = true
        LoopAsync(1000,function()
            ExecuteInGameThread(function()
                local engine = FindFirstOf('GameEngine')
                local current = valid(engine) and valid(engine.GameViewport) and engine.GameViewport.World or nil
                if not standalone(current) and next(state.saved) then restore(); log('Original structure requirements restored outside native standalone world') end
            end)
            return false
        end)
    end
end

