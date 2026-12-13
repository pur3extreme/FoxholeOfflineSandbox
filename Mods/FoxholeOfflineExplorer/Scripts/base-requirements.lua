local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local api=_G.FoxholeBaseRequirements or {saved={}}
_G.FoxholeBaseRequirements=api
local function valid(o) return o and o:IsValid() end
local function standalone(world,pc)
    return valid(world) and not valid(world.NetDriver) and valid(world.AuthorityGameMode)
        and world.AuthorityGameMode:IsA('/Script/War.SimGameMode') and valid(pc)
        and pc:IsLocalController() and pc:HasAuthority() and pc.Role==3
end
local clear=assert(package.loadlib(directory..'foxhole-world-v20-r4.dll','clear_base_requirements'))
local restore=assert(package.loadlib(directory..'foxhole-world-v20-r4.dll','restore_base_requirements'))
function api.restore(log)
    for address,object in pairs(api.saved) do
        if valid(object) then assert(restore(address)==1,'Could not restore base upgrade requirements') end
    end
    api.saved={};api.readyWorld=nil
    if log then log('Original nearby-base upgrade requirements restored') end
end
function api.apply(world,pc,log)
    assert(standalone(world,pc),'Base requirement bypass requires native standalone authority')
    local changed=0
    for _,entry in pairs((_G.FoxholeBuildSandbox or {}).saved or {}) do
        local object=entry.object
        if valid(object) then
            local address=object:GetAddress()
            if not api.saved[address] then
                local count=clear(address)
                assert(type(count)=='number','Native base requirement layout unavailable')
                api.saved[address]=object
                if count>0 then changed=changed+1 end
            end
        end
    end
    api.readyWorld=world
    log('Standalone nearby-base upgrade requirements removed from '..changed..' additional structure defaults')
end
return api
