local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
-- Use the facility inventory screen, where the game exposes its upgrade controls.
local api={}
local function valid(o) return o and o:IsValid() end
local screens={[50]=true,[51]=true,[52]=true,[53]=true,[55]=true}
function api.open(world,pc,actor,log)
    assert(valid(world) and not valid(world.NetDriver) and valid(world.AuthorityGameMode)
        and world.AuthorityGameMode:IsA('/Script/War.SimGameMode')
        and valid(pc) and pc:IsLocalController() and pc:HasAuthority() and pc.Role==3,
        'Facility interaction requires standalone authority')
    if not valid(actor) or not actor:IsA('/Script/War.BuildableStructure') then return false end
    dofile(directory..'modification-upgrades.lua').prepare(world,pc,actor,log)
    local upgrades=_G.FoxholeStructureUpgrades
    if upgrades and upgrades.installed and upgrades.inputRevision~=21 then
        local function context(controller)
            local engine=FindFirstOf('GameEngine')
            local current=valid(engine) and valid(engine.GameViewport) and engine.GameViewport.World
            if valid(current) and not valid(current.NetDriver) and valid(current.AuthorityGameMode)
                and current.AuthorityGameMode:IsA('/Script/War.SimGameMode') and valid(controller)
                and controller:IsLocalController() and controller:HasAuthority() and controller.Role==3 then return current end
        end
        upgrades.poll=dofile(directory..'structure-upgrade-input.lua')(upgrades,context,log)
        upgrades.inputRevision=21
    end
    if not screens[actor.ScreenToUse] then return false end
    assert(valid(pc.Pawn),'Facility interaction requires a character')
    -- The client inventory path establishes active-actor context before opening.
    -- Return to HUD first: native interaction only starts from that screen.
    local src=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
    local use=assert(package.loadlib(src..'foxhole-world-v20-r4.dll','use_structure'))
    log('Facility interaction target='..actor:GetAddress()..'; character='..pc.Pawn:GetAddress()..'; controller='..pc:GetAddress())
    pc:ClientGotoScreen(0)
    assert(use(actor:GetAddress(),pc.Pawn:GetAddress())==1,'Native facility interaction unavailable')
    log('Requested native facility interaction: '..actor:GetFullName()..'; screen='..tostring(actor.ScreenToUse)..'; resulting screen='..tostring((_G.FoxholeStructureUpgrades or {}).screen))
    return true
end
return api
