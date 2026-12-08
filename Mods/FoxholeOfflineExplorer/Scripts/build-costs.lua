local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
if _G.FoxholeBuildCosts and not _G.FoxholeReloadCosts then return _G.FoxholeBuildCosts end
local api=_G.FoxholeBuildCosts or {text='BUILD COSTS\nNo placed structures'}
_G.FoxholeBuildCosts=api
local file=assert(io.open(directory..'structure-costs.json','rb'))
local catalog=dofile(directory..'save-json.lua').decode(file:read('*a')).costs
file:close()
local function valid(o) return o and o:IsValid() end
local function same(a,b) return valid(a) and valid(b) and a:GetAddress()==b:GetAddress() end
local function viewportWorld()
    local engine=api.engine
    if not valid(engine) then engine=FindFirstOf('GameEngine');api.engine=engine end
    return valid(engine) and valid(engine.GameViewport) and engine.GameViewport.World
end
local function refreshWorld(world)
    if same(api.totalsWorld,world) or not valid(world) or valid(world.NetDriver) then return false end
    local mode=world.AuthorityGameMode
    if not valid(mode) or not mode:IsA('/Script/War.SimGameMode') then return false end
    local saves=_G.FoxholeBuildingSaves
    api.refresh(saves and same(saves.world,world) and saves.entries or {})
    api.totalsWorld=world
    return true
end
local game=dofile(directory..'game-thread-context.lua')().call
local nativeColor=assert(package.loadlib(directory..'foxhole-vehicle-v52-r3.dll','explorer_ui_text_color'))
local nativeFont=assert(package.loadlib(directory..'foxhole-vehicle-v52-r3.dll','explorer_ui_text_font'))
-- Item codenames are historical and often unrelated to their displayed names.
-- Names checked against https://foxhole.wiki.gg/wiki/Codenames.
local upgrades=dofile(directory..'upgrade-costs.lua')
local labels={
    Cloth='BMATS',
    Wood='RMATS',
    Metal='RMATS', -- Legacy compatibility.
    Concrete='CONC',
    concrete='CONC',
    FacilityMaterials1='CMATS',
    FacilityMaterials2='PCONS',
    FacilityMaterials9='Rare Alloys',
    FacilityMaterials3='SCONS',
    cloth='BMATS',
    GroundMaterials='Gravel',
    Excavation='Excavation',
    BarbedWireMaterials='Wire',
    MetalBeamMaterials='Beams',
    PipeMaterials='Pipes',
    SandbagMaterials='Sandbags',
    InfantryMine='AP Mines',
    TankMine='AT Mines',
    WaterMine='Rudder Locks',
    SurfaceWaterMine='Hullbreakers',
}
api.resourceLabels=labels
function api.calculate(entries)
    local result={materials={},count=0,blueprints=0,unknown=0,variable=0,modifications=0}
    local canonical={cloth='Cloth',concrete='Concrete'}
    local function add(recipe)
        for code,amount in pairs(recipe) do
            local key=canonical[code] or code
            result.materials[key]=(result.materials[key] or 0)+amount
        end
    end
    for _,entry in ipairs(entries) do
        if entry.kind~='vehicle' and valid(entry.actor) then
            result.count=result.count+1
            if entry.blueprint then result.blueprints=result.blueprints+1 end
            local cdo=entry.cdo
            local code=valid(cdo) and cdo.CodeName:ToString()
            if not code or not catalog[code] then result.unknown=result.unknown+1
            else
                if cdo.bIsConnector or cdo.bIsManualConnector then result.variable=result.variable+1 end
                -- Higher-tier recipes are the upgrade step, not the base cost.
                for _,stage in ipairs(upgrades.stages(code)) do
                    if catalog[stage] then add(catalog[stage]) else result.unknown=result.unknown+1 end
                end
            end
            if code~='LargeCrane' and (not entry.blueprint or entry.plannedModifications) then
                local recipes,unknown
                if entry.blueprint then recipes,unknown=upgrades.modifications(cdo,entry.plannedModifications)
                else recipes,unknown=upgrades.modifications(entry.actor) end
                result.unknown=result.unknown+unknown
                result.modifications=result.modifications+#recipes
                for _,recipe in ipairs(recipes) do add(recipe) end
            end
        end
    end
    return result
end
function api.formatTotals(totals)
    api.totals=totals
    local lines={'BUILD COSTS',tostring(totals.count)..' structures ('..totals.blueprints..' blueprints)'}
    local keys={}; for key in pairs(totals.materials) do keys[#keys+1]=key end
    table.sort(keys)
    for _,key in ipairs(keys) do
        lines[#lines+1]=(labels[key] or key)..': '..string.format('%g',totals.materials[key])
    end
    if totals.count==0 then lines[#lines+1]='No placed structures' end
    if totals.unknown>0 then lines[#lines+1]='Unknown cost: '..totals.unknown..' structures' end
    lines[#lines+1]='Includes base costs, upgrades and blueprints'
    api.text=table.concat(lines,'\n')
    if api.updateDisplay then api.updateDisplay() end
    return totals
end

function api.refresh(entries)
    local ranges=_G.FoxholeAIRanges
    if ranges then ranges.sceneRevision=(ranges.sceneRevision or 0)+1 end
    return api.formatTotals(api.calculate(entries))
end

-- Retained viewport widgets render themselves; Lua only updates on changes.
function api.updateDisplay()
    if not valid(api.label) then return end
    local text=StaticFindObject('/Script/Engine.Default__KismetTextLibrary')
    local value=game(function() return text:Conv_StringToText(api.text) end)
    game(function() api.label:SetText(value) end)
end
-- Position from viewport pixels: nested FAnchors tables are not marshalled by UE4SS.
function api.updateLayout()
    if not valid(api.widget) then return end
    local world=viewportWorld()
    refreshWorld(world)
    -- Menus can detach or hide an otherwise valid retained widget. Repair only
    -- its presentation; totals remain event-driven.
    if not game(function() return api.widget:IsInViewport() end) then
        game(function() api.widget:AddToViewport(50) end)
        api.width,api.height,api.scale=nil,nil,nil
    end
    if game(function() return api.widget:GetVisibility() end)~=3 then
        game(function() api.widget:SetVisibility(3) end)
    end

    if not valid(world) or valid(world.NetDriver) then return end
    local layout=StaticFindObject('/Script/UMG.Default__WidgetLayoutLibrary')
    local size=game(function() return layout:GetViewportSize(world) end)
    local scale=game(function() return layout:GetViewportScale(world) end)
    if size.X<=0 or size.Y<=0 or scale<=0 then return end
    if api.width==size.X and api.height==size.Y and api.scale==scale then return end
    game(function() api.widget:SetPositionInViewport({X=size.X-16*scale,Y=size.Y*.34+40*scale},true) end)
    game(function() api.widget:SetAlignmentInViewport({X=1,Y=0}) end)
    api.width,api.height,api.scale=size.X,size.Y,scale
end
-- Own the overlay lifecycle independently of the placement/menu input loop.
-- Native menus remove viewport widgets in bulk. Refresh totals only on a world change.
function api.maintain()
    if api.rebuilding then return end
    api.rebuilding=true
    local ok,err=pcall(function()
        if valid(api.widget) and valid(api.label) then api.updateLayout()
        else api.install(api.log or function() end) end
    end)
    api.rebuilding=false
    if not ok and not api.reportedFailure then
        api.reportedFailure=true
        if api.log then api.log('Cost overlay recovery failed: '..tostring(err)) end
    elseif ok then api.reportedFailure=false end
end
local function startOverlay(log)
    api.log=log
    if not api.removalHook then
        RegisterHook('/Script/UMG.UserWidget:Destruct',function(context)
            local widget=context:get()
            if not valid(api.widget) or not valid(widget) or widget:GetAddress()~=api.widget:GetAddress() or api.recoveryQueued then return end
            api.recoveryQueued=true
            -- Wait until native destruction/removal has returned before reattaching.
            LoopAsync(1,function()
                api.recoveryQueued=false
                api.maintain()
                return true
            end)
        end)
        api.removalHook=true
    end
    if not api.monitorStarted then
        api.monitorStarted=true
        LoopAsync(100,function() api.maintain();return false end)
    end
end
function api.install(log)
    startOverlay(log)
    if api.installed and valid(api.widget) and valid(api.label) then api.updateLayout();return end
    if valid(api.widget) then game(function() api.widget:RemoveFromParent() end) end
    api.installed=false
    local world=viewportWorld()
    assert(valid(world) and not valid(world.NetDriver) and valid(world.AuthorityGameMode)
        and world.AuthorityGameMode:IsA('/Script/War.SimGameMode'),'Cost display requires standalone world')
    local pc=StaticFindObject('/Script/Engine.Default__GameplayStatics'):GetPlayerController(world,0)
    assert(valid(pc) and pc:IsLocalController() and pc:HasAuthority() and pc.Role==3,'Cost display requires local controller')
    local function make(class,outer)
        local o=StaticConstructObject(StaticFindObject('/Script/UMG.'..class),outer,0,0,0,nil,false,false,nil)
        assert(valid(o),'Could not construct cost display '..class)
        return o
    end
    local widget=make('UserWidget',pc)
    widget:SetOwningPlayer(pc)
    local tree=make('WidgetTree',widget)
    widget.WidgetTree=tree
    local border=make('Border',tree)
    local label=make('TextBlock',tree)
    border:SetContent(label)
    border:SetBrushColor({R=0,G=0,B=0,A=0.45})
    border:SetPadding({Left=8,Top=6,Right=8,Bottom=6})
    local font=game(LoadAsset,'/Game/Fonts/Renner_FontFamily.Renner_FontFamily')
    assert(valid(font),'Resource display font unavailable')
    assert(nativeFont(label:GetAddress(),font:GetAddress(),StaticFindObject('/Script/SlateCore.SlateFontInfo'):GetAddress(),12)==1,'Resource display font setup failed')
    -- Lua's nested FSlateColor table produced transparent zeroes. Copy it natively.
    assert(nativeColor(label:GetAddress(),StaticFindObject('/Script/SlateCore.SlateColor'):GetAddress(),1,1,.8,1)==1,'Resource display color setup failed')
    label:SetAutoWrapText(true)
    tree.RootWidget=border
    widget:SetVisibility(3) -- HitTestInvisible: never consume build/map input.
    widget:AddToViewport(50)
    widget:SetDesiredSizeInViewport({X=230,Y=220})
    api.widget,api.label=widget,label
    api.width,api.height,api.scale=nil,nil,nil
    if not refreshWorld(world) then api.updateDisplay() end
    api.updateLayout()
    api.installed=true
    log('Independent viewport cost overlay displayed beneath Squads to Join')
end
return api
