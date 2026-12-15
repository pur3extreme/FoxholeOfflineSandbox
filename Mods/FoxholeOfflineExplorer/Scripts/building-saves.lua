local directory=debug.getinfo(1,'S').source:sub(2):match('^(.*[/\\])')
local hotkeys=dofile(directory..'hotkeys.lua')
if _G.FoxholeBuildingSaves and _G.FoxholeBuildingSaves.revision==19 then return _G.FoxholeBuildingSaves end
local api=_G.FoxholeBuildingSaves or {entries={},nextOrder=0,busy=false}
local previousRevision=api.revision
api.revision=19
api.undoStack=api.undoStack or {}
api.redoStack=api.redoStack or {}
local keysInstalled=api.installed
-- Capture Shift at the input event, before queueing file-dialog work.
local runtime=_G.FoxholeGameThreadRuntime
if runtime and (not api.plannerKeyRevision or previousRevision~=19) then
    for i=#runtime.bindings,1,-1 do local binding=runtime.bindings[i]
        local info=debug.getinfo(binding.callback,'S')
        if info and info.source:find('building%-saves.lua') then if hotkeys.bindings then hotkeys.bindings[binding]=nil end;table.remove(runtime.bindings,i) end
    end
    keysInstalled=false
end
api.installed=false
_G.FoxholeBuildingSaves=api
local json=dofile(directory..'save-json.lua')
local create=dofile(directory..'structure-create.lua')
local shapes=dofile(directory..'connector-shape.lua')
local vehicles=dofile(directory..'vehicle-saves.lua')
local function valid(o) return o and o:IsValid() end
local function same(a,b) return valid(a) and valid(b) and a:GetAddress()==b:GetAddress() end
local function refreshCosts()
    if api.busy then api.costsDirty=true; return end
    local costs=_G.FoxholeBuildCosts
    if costs then costs.refresh(api.entries) end
end
local function context()
    local engine=FindFirstOf('GameEngine')
    local world=valid(engine) and valid(engine.GameViewport) and engine.GameViewport.World
    if not valid(world) or valid(world.NetDriver) or not valid(world.AuthorityGameMode)
        or not world.AuthorityGameMode:IsA('/Script/War.SimGameMode') then return end
    local pc=StaticFindObject('/Script/Engine.Default__GameplayStatics'):GetPlayerController(world,0)
    if not valid(pc) or not pc:IsLocalController() or not pc:HasAuthority() or pc.Role~=3 then return end
    return world,pc
end
local function resetWorld(world)
    if not same(api.world,world) then
        api.entries={};api.nextOrder=0;api.world=world
        api.undoStack={};api.redoStack={}
        refreshCosts()
    end
end
local function recordAction(orders)
    if not next(orders) then return end
    api.undoStack[#api.undoStack+1]=orders
    api.redoStack={}
end
function api.record(world,actor,cdo,blueprint,order,protected)
    assert(valid(actor) and valid(cdo),'Cannot track invalid structure')
    resetWorld(world)
    order=order or api.nextOrder+1
    api.nextOrder=math.max(api.nextOrder,order)
    api.entries[#api.entries+1]={actor=actor,cdo=cdo,blueprint=blueprint==true,order=order,protected=protected}
    if not api.busy and not protected then recordAction({[order]=true}) end
    refreshCosts()
end
function api.recordVehicle(world,actor,model,order)
    local placed=order==nil
    assert(not (placed and api.busy),'Wait for the current building operation to finish')
    resetWorld(world)
    for _,entry in ipairs(api.entries) do if entry.actor:GetAddress()==actor:GetAddress() then return entry end end
    order=order or api.nextOrder+1;api.nextOrder=math.max(api.nextOrder,order)
    local entry={kind='vehicle',actor=actor,cdo=actor:GetClass():GetCDO(),code=model.code,order=order,blueprint=false}
    api.entries[#api.entries+1]=entry
    if placed then recordAction({[order]=true}) end
    return entry
end
function api.replace(world,previous,actor,cdo)
    resetWorld(world)
    for _,entry in ipairs(api.entries) do
        if entry.actor:GetAddress()==previous:GetAddress() then entry.actor=actor; entry.cdo=cdo; entry.blueprint=false; refreshCosts(); return end
    end
    -- Upgrading region scenery must not make it deletable as a sandbox placement.
    api.record(world,actor,cdo,false,nil,true)
end
function api.forget(actor)
    local address=actor:GetAddress()
    local placements=_G.FoxholeVehiclePlacement;if placements then placements.spawned[address]=nil end
    local changed=false
    for i=#api.entries,1,-1 do
        if api.entries[i].actor:GetAddress()==address then table.remove(api.entries,i); changed=true end
    end
    if changed then api.redoStack={};refreshCosts() end
end
local function vector(v,rotation)
    if rotation then return {Pitch=v.Pitch,Yaw=v.Yaw,Roll=v.Roll} end
    return {X=v.X,Y=v.Y,Z=v.Z}
end
function api.snapshot(world,selected)
    resetWorld(world)
    vehicles.adopt(api,world)
    local rows,orders={},{}
    for _,entry in ipairs(api.entries) do if valid(entry.actor) then orders[entry.actor:GetAddress()]=entry.order end end
    for _,entry in ipairs(api.entries) do
        local actor=entry.actor
        if valid(actor) and (not selected or selected[entry.order] and not entry.protected) then
          if entry.kind=='vehicle' then rows[#rows+1]=vehicles.capture(entry,orders) else
            local class=entry.cdo:GetClass():GetFullName():match('^[^ ]+ (.+)$')
            assert(class,'Structure class path unavailable')
            local row={order=entry.order,code=entry.cdo.CodeName:ToString(),class=class,
                blueprint=entry.blueprint,position=vector(actor:K2_GetActorLocation()),
                rotation=vector(actor:K2_GetActorRotation(),true),scale=vector(actor:GetActorScale3D())}
            if row.code~='LargeCrane' then row.connector=shapes.capture(actor.ConnectorConfiguration) end
            if entry.blueprint then row.modifications=entry.plannedModifications end
            if not entry.blueprint and row.code~='LargeCrane' and actor.ModificationSlots and actor.ModificationSlots:GetArrayNum()>0 then row.modifications=dofile(directory..'planner-layout.lua').captureMods(actor) end
            if type(actor.TeamId)=='number' then row.team=actor.TeamId end
            if not entry.blueprint and type(actor.Health)=='number' then row.health=actor.Health end
            if not entry.blueprint and row.code~='LargeCrane' then row.stockpile=dofile(directory..'building-inventory.lua').capture(actor) end
            rows[#rows+1]=row
          end
        end
    end
    table.sort(rows,function(a,b)return a.order<b.order end)
    return {format='FoxholeOfflineExplorer.Buildings',version=2,map=world:GetFullName(),buildings=rows}
end
local function finite(n,limit) return type(n)=='number' and n==n and math.abs(n)<=limit end
local function checkVector(v,names,limit)
    assert(type(v)=='table','Missing transform')
    for _,name in ipairs(names) do assert(finite(v[name],limit),'Invalid transform '..name) end
end
function api.validate(doc,world)
    assert(type(doc)=='table' and doc.format=='FoxholeOfflineExplorer.Buildings' and (doc.version==1 or doc.version==2),'Unsupported building-save format')
    assert(doc.map==world:GetFullName(),'Save belongs to a different map; load that map first')
    assert(type(doc.buildings)=='table' and doc.buildings~=json.null
        and (getmetatable(doc.buildings) or {}).__json~='object' and #doc.buildings<=10000,'Invalid building array')
    local count=0
    for key in pairs(doc.buildings) do
        assert(type(key)=='number' and key%1==0 and key>=1 and key<=#doc.buildings,'Buildings must be an ordered array')
        count=count+1
    end
    assert(count==#doc.buildings,'Building array has gaps')
    local previous=0
    for _,row in ipairs(doc.buildings) do
        assert(type(row)=='table' and finite(row.order,1e12) and row.order%1==0 and row.order>previous,'Creation order must be strictly increasing')
        previous=row.order
        assert(type(row.code)=='string' and #row.code>0 and #row.code<=128,'Invalid structure code')
        assert(type(row.class)=='string' and #row.class<=1024 and (row.class:match('^/Game/') or row.class:match('^/Script/War%.')),'Invalid structure class path')
        assert(type(row.blueprint)=='boolean','Missing blueprint status')
        assert(row.kind==nil or row.kind=='structure' or row.kind=='vehicle','Invalid saved object kind')
        if row.kind=='vehicle' then vehicles.validate(row) end
        if row.connector~=nil then
            local c=row.connector
            assert(type(c)=='table' and finite(c.SocketIndex,127) and c.SocketIndex>=0 and c.SocketIndex%1==0,'Invalid connector socket')
            checkVector(c.TargetLocation,{'X','Y','Z'},1e9)
            checkVector(c.TargetRotation,{'Pitch','Yaw','Roll'},1e6)
            for _,key in ipairs({'CustomData','Flags'}) do assert(finite(c[key],255) and c[key]>=0 and c[key]%1==0,'Invalid connector '..key) end
        end
        checkVector(row.position,{'X','Y','Z'},1e9)
        checkVector(row.rotation,{'Pitch','Yaw','Roll'},1e6)
        checkVector(row.scale,{'X','Y','Z'},1e4)
        assert(row.team==nil or (finite(row.team,255) and row.team>=0 and row.team%1==0),'Invalid faction')
        if row.modifications then
            assert(type(row.modifications)=='table' and #row.modifications<=128,'Invalid building modifications')
            for _,m in ipairs(row.modifications) do assert(type(m)=='table' and type(m.kind)=='string' and #m.kind<=128 and (m.slot==nil or type(m.slot)=='string' and #m.slot<=128),'Invalid building modification') end
        end
        dofile(directory..'building-inventory.lua').validate(row.stockpile,json.null)
        assert(row.health==nil or (finite(row.health,1e12) and row.health>=0),'Invalid health')
    end
    local orders={};for _,row in ipairs(doc.buildings) do orders[row.order]=row end
    for _,row in ipairs(doc.buildings) do for _,order in ipairs(row.links or {}) do
        assert(orders[order] and orders[order].kind=='vehicle','Train connection refers to a missing vehicle')
    end end
    return doc
end
local function write(path,text)
    local file,err=io.open(path,'wb'); assert(file,err)
    local ok,why=file:write(text); local closed,closeError=file:close()
    assert(ok and closed,why or closeError or 'Save write failed')
end
local function read(path)
    local file,err=io.open(path,'rb'); assert(file,err)
    local size=file:seek('end')
    if not size or size>8*1024*1024 then file:close(); error('Save exceeds 8 MiB') end
    file:seek('set',0); local text=file:read('*a'); file:close(); return text:gsub('^\239\187\191','')
end
local function resolve(row)
    if row.kind=='vehicle' then return vehicles.resolve(row) end
    local class=StaticFindObject(row.class)
    if not valid(class) then class=LoadAsset(row.class) end
    assert(valid(class) and class:IsA('/Script/CoreUObject.Class'),'Missing structure class: '..row.class)
    local cdo=class:GetCDO()
    assert(valid(cdo) and cdo:IsA('/Script/War.BuildableStructure'),'Save class is not a buildable structure: '..row.class)
    assert(cdo.CodeName:ToString()==row.code,'Structure code/class mismatch: '..row.code)
    return cdo
end
local function destroyEntry(entry)
    if valid(entry.actor) then
        local address=entry.actor:GetAddress()
        local placement=_G.FoxholeVehiclePlacement
        entry.actor:K2_DestroyActor()
        if placement then placement.spawned[address]=nil end
    end
end
function api.clearStructures()
    assert(not api.busy,'Wait for the current save or load to finish')
    local world=context()
    assert(world,'Clearing structures requires the local standalone explorer')
    if not same(api.world,world) then return 0,0 end

    local cleared,failed=0,0
    for i=#api.entries,1,-1 do
        local entry=api.entries[i]
        local actor=entry.actor
        if not entry.protected and entry.kind~='vehicle' and valid(actor)
            and not actor:IsA('/Script/War.SimVehicle') and not actor:IsA('/Script/War.AircraftRunway') then
            if pcall(destroyEntry,entry) then
                table.remove(api.entries,i)
                cleared=cleared+1
            else
                failed=failed+1
            end
        end
    end
    if cleared>0 then api.redoStack={};refreshCosts() end
    return cleared,failed
end
local function destroyTracked()
    for _,entry in ipairs(api.entries) do destroyEntry(entry) end
    api.entries={}; api.nextOrder=0
    refreshCosts()
end
local function restoreRow(world,pc,row,cdo,log)
    local actor
    if row.kind=='vehicle' then actor=vehicles.restore(world,pc,row)
    else actor=create(world,pc,cdo,FName(row.code),row.position,row.rotation,row.blueprint,log,row.connector) end
    assert(valid(actor),'Restoring structure failed: '..row.code)
    -- Track before property restoration so a subsequent failure can roll this actor back.
    if row.kind~='vehicle' then
        api.record(world,actor,cdo,row.blueprint,row.order)
        -- Build sites cannot accept completed-building modifications. Preserve the
        -- requested layout data for saving/exporting instead of rolling back the import.
        if row.blueprint then api.entries[#api.entries].plannedModifications=row.modifications end
    end
    if row.modifications and not row.blueprint then dofile(directory..'planner-layout.lua').applyMods(actor,row.modifications) end
    actor:SetActorScale3D(row.scale)
    if row.connector and not row.blueprint then
        if row.code=='FacilityPipeUnderground' then
            -- Construction can reset the far cap of an angled underground run.
            shapes.apply(actor,row.connector)
            shapes.restoreUndergroundCap(actor,row.connector)
        else
            shapes.restoreSpline(world,actor,row.code)
        end
    end
    if (_G.FoxholeBunkerAI or {}).active and row.kind~='vehicle' then actor.TeamId=_G.FoxholeBunkerAI.buildTeam(pc)
    elseif row.team~=nil then actor.TeamId=row.team end
    if row.health~=nil and not row.blueprint then actor.Health=row.health end
    if row.stockpile and not row.blueprint then dofile(directory..'building-inventory.lua').apply(actor,row.stockpile,world,pc) end
    return actor
end
local operation,bridge,log
function api.fileDialogActive()
    return operation and operation.phase=='dialog' and bridge.status()==1
end
local function onFoot(pc)
    local occupant=(_G.FoxholeVehicleEntry or {}).character
    return not (valid(pc.Pawn) and pc.Pawn:IsA('/Script/War.SimVehicle'))
        and not (valid(occupant) and valid(occupant.CurrentVehicle))
end
local function historyContext()
    assert(not api.busy,'Wait for the current building operation to finish')
    local world,pc=context()
    assert(world,'Building history requires the local standalone explorer')
    assert(onFoot(pc),'Exit your vehicle before using building history')
    resetWorld(world)
    return world,pc
end
local function removeEntry(index)
    destroyEntry(api.entries[index])
    table.remove(api.entries,index)
end
function api.delete(world,actor)
    assert(not api.busy,'Wait for the current building operation to finish')
    local current=context()
    assert(same(current,world),'Deletion requires the local standalone explorer')
    resetWorld(world)
    vehicles.adopt(api,world)
    for index,entry in ipairs(api.entries) do
        if same(entry.actor,actor) and not entry.protected and not actor:IsA('/Script/War.AircraftRunway') then
            local rows=api.snapshot(world,{[entry.order]=true}).buildings
            assert(#rows==1,'Could not capture the object before deleting it')
            removeEntry(index)
            recordAction({deletedRows=rows})
            refreshCosts()
            return true
        end
    end
    return false
end
local function restoreHistory(world,pc,rows,mode)
    local classes,orders={},{}
    for i,row in ipairs(rows) do classes[i]=resolve(row);orders[row.order]=true end
    for _,entry in ipairs(api.entries) do
        assert(not orders[entry.order],'History cannot reuse an occupied creation order')
    end
    api.busy=true
    operation={mode=mode,phase='restore',world=world,pc=pc,rows=rows,classes=classes,index=1,historyOrders=orders}
end
function api.undo()
    local world,pc=historyContext()
    while #api.undoStack>0 do
        local action=api.undoStack[#api.undoStack]
        if action.deletedRows then return restoreHistory(world,pc,action.deletedRows,'undo-delete') end
        local rows=api.snapshot(world,action).buildings
        if #rows==0 then table.remove(api.undoStack)
        else
            local captured,removed,remaining={},{},{}
            for _,row in ipairs(rows) do captured[row.order]=true end
            for i=#api.entries,1,-1 do
                local entry=api.entries[i]
                if captured[entry.order] then
                    if pcall(destroyEntry,entry) then
                        removed[entry.order]=true
                        table.remove(api.entries,i)
                    else remaining[entry.order]=true end
                end
            end
            if next(remaining) then api.undoStack[#api.undoStack]=remaining else table.remove(api.undoStack) end
            local redo={}
            for _,row in ipairs(rows) do if removed[row.order] then redo[#redo+1]=row end end
            if #redo>0 then
                api.redoStack[#api.redoStack+1]=redo
                refreshCosts()
                log(('Undid placement of %d objects'):format(#redo))
            end
            if next(remaining) then log('Some objects could not be removed; their placement remains in undo history') end
            return
        end
    end
    log('Nothing to undo in this region')
end
function api.redo()
    local world,pc=historyContext()
    local rows=api.redoStack[#api.redoStack]
    if not rows then log('Nothing to redo in this region');return end
    if rows.deletedRows then
        local order=rows.deletedRows[1].order
        for index,entry in ipairs(api.entries) do
            if entry.order==order then
                local latest=api.snapshot(world,{[order]=true}).buildings
                removeEntry(index)
                if #latest>0 then rows.deletedRows=latest end
                break
            end
        end
        table.remove(api.redoStack)
        api.undoStack[#api.undoStack+1]=rows
        refreshCosts()
        log('Redid deletion')
        return
    end
    restoreHistory(world,pc,rows,'redo')
end
local function finish(message)
    if message then log(message) end
    local preview=_G.FoxholePlannerPreview
    if preview and preview.active then preview.clear() end
    if bridge then bridge.reset() end
    local refresh=api.costsDirty or (operation and (operation.mode=='load' or operation.historyOrders))
    operation=nil; api.busy=false; api.costsDirty=nil
    if refresh then refreshCosts() end
end
local function failure(err)
    if type(err)=='function' then local ok,detail=pcall(err); err=detail end
    local op=operation
    if op and op.historyOrders then
        for i=#api.entries,1,-1 do
            local entry=api.entries[i]
            if op.historyOrders[entry.order] then removeEntry(i) end
        end
        api.costsDirty=true
        finish('History restore failed; partially restored objects removed: '..tostring(err))
    elseif op and op.append and op.changed then
        for i=#api.entries,1,-1 do local entry=api.entries[i]
            if entry.order>op.baseOrder then destroyEntry(entry);table.remove(api.entries,i) end
        end
        api.nextOrder=op.baseOrder;api.costsDirty=true
        finish('Planner placement failed; newly imported buildings removed and existing buildings kept: '..tostring(err))
    elseif op and op.changed and op.phase~='rollback' then
        log('Load failed; restoring previous buildings: '..tostring(err))
        destroyTracked(); op.phase='rollback'; op.index=1; op.rows=op.backup.buildings; op.classes=op.backupClasses
    else finish('Building save/load failed ('..tostring(op and (op.stage or op.phase))..'): '..tostring(err)..(op and op.phase=='rollback' and '; recovery remains in building-recovery.json' or '')) end
end
local function step()
    local op=operation; if not op then return end
    if op.phase=='dialog' and bridge.status()==1 then return end
    local world,pc=context()
    if not same(world,op.world) or not same(pc,op.pc) then
        finish('Save/load stopped because the local world changed; recovery file is retained'); return
    end
    if op.phase=='dialog' or op.phase=='read' then
        local status=op.phase=='read' and 2 or bridge.status()
        if status==1 then return end
        if status==3 then finish('Building '..op.mode..' canceled'); return end
        assert(status==2,'Windows file dialog or file read failed')
        if op.mode=='save' then
            op.stage='snapshot placed buildings'
            local doc=api.snapshot(world)
            op.stage='encode and write staging file'
            if op.planner then
                local actors={}
                for _,entry in ipairs(api.entries) do actors[entry.order]=entry.actor end
                doc=dofile(directory..'planner-layout.lua').encode(doc,actors)
            end
            write(directory..'building-save-staging.json',json.encode(doc))
            op.stage='commit selected file'
            assert(bridge.commit()==1,'Could not commit the chosen save file')
            finish(op.planner and ('Exported '..#doc.entities..' buildings for Foxhole Planner') or ('Saved '..#doc.buildings..' placed buildings/vehicles in creation order')); return
        end
        local decoded=json.decode(read(directory..'building-load-staging.json'))
        local doc
        if op.planner then
            local layout=dofile(directory..'planner-layout.lua')
            local rows,skipped
            if decoded.format=='FoxholeOfflineExplorer.Buildings' then
                decoded.map=world:GetFullName() -- A movable layout may come from another region.
                rows,skipped=layout.decodeNative(api.validate(decoded,world))
                log('Recognized native building save; opening it as a movable layout')
            else rows,skipped=layout.decode(decoded) end
            doc={buildings=rows};op.skipped=skipped
        else doc=api.validate(decoded,world) end
        op.rows=doc.buildings; op.classes={}; op.index=1; op.phase='preflight'; return
    end
    if op.phase=='preview' then return end
    if op.phase=='preflight' then
        local row=op.rows[op.index]
        if row then op.classes[op.index]=resolve(row); op.index=op.index+1; return end
        if op.planner then
            op.phase='preview'
            dofile(directory..'planner-preview.lua').start(op.rows,world,pc,log,function(rows)
                if operation~=op then return end
                op.rows=rows;op.phase='commit'
            end,function(message) if operation==op then finish(message) end end)
            return
        end
        op.backup=api.snapshot(world); op.backupClasses={}
        for i,row in ipairs(op.backup.buildings) do op.backupClasses[i]=resolve(row) end
        write(directory..'building-recovery.json',json.encode(op.backup))
        op.changed=true; destroyTracked(); op.phase='restore'; op.index=1; return
    end
    if op.phase=='commit' then
        api.validate({format='FoxholeOfflineExplorer.Buildings',version=2,map=world:GetFullName(),buildings=op.rows},world)
        op.backup=api.snapshot(world);op.baseOrder=api.nextOrder
        write(directory..'building-recovery.json',json.encode(op.backup))
        op.append=true;op.changed=true;op.phase='restore';op.index=1
        for _,row in ipairs(op.rows) do if row.pipeLinks or row.code=='FacilityPipeUnderground' and row.connector then op.actors={};break end end
        if op.skipped>0 then log('Planner import ignores '..op.skipped..' drawing/image annotations') end
    end
    local row=op.rows[op.index]
    if not row then
        if op.actors then dofile(directory..'planner-pipe-joints.lua').align(world,op.rows,op.actors,log) end
        vehicles.finish(world,pc,op.rows,api.entries,log)
        dofile(directory..'power-lines.lua').refresh(world,api.entries,log)
        if op.historyOrders then table.sort(api.entries,function(a,b)return a.order<b.order end) end
        if op.mode=='undo-delete' then
            api.redoStack[#api.redoStack+1]=table.remove(api.undoStack)
            finish('Undid deletion')
            return
        elseif op.mode=='redo' then
            table.remove(api.redoStack)
            api.undoStack[#api.undoStack+1]=op.historyOrders
            finish(('Redid placement of %d objects'):format(#op.rows))
            return
        elseif op.append then
            local orders={}
            for _,row in ipairs(op.rows) do orders[row.order]=true end
            recordAction(orders)
        elseif op.phase~='rollback' then
            api.undoStack={};api.redoStack={}
        end
        finish(op.planner and ('Placed '..#op.rows..' Planner buildings; existing buildings retained') or op.phase=='rollback' and 'Previous placed buildings restored after load failure' or 'Loaded '..#op.rows..' buildings/vehicles in saved creation order')
        return
    end
    local actor=restoreRow(world,pc,row,op.classes[op.index],log)
    if op.actors then op.actors[op.index]=actor end
    op.index=op.index+1
    if (op.index-1)%25==0 then log('Building '..op.phase..': '..(op.index-1)..'/'..#op.rows) end
end
function api.request(mode,staged)
    if api.busy then log('A building save/load is already in progress'); return end
    local world,pc=context(); if not world then log('Building saves require the local standalone explorer'); return end
    local planner=mode=='planner-save' or mode=='planner-load'
    if planner then mode=mode:sub(9) end
    assert(mode=='save' or mode=='load','Unknown save action')
    if planner and mode=='load' then
        local ghost=pc.BuildGhost
        if valid(ghost) and not ghost.bHidden then log('Cancel current building placement before importing a Planner layout');return end
        if _G.FoxholePlacement then _G.FoxholePlacement.repeatPlacement=nil end
    end
    if mode=='load' and not onFoot(pc) then log('Exit your vehicle before loading a save or layout');return end
    resetWorld(world)
    if not bridge then
        local function load(name) return assert(package.loadlib(directory..'foxhole-save-dialogs-v2-r5.dll',name)) end
        bridge={save=load('save_dialog'),load=load('load_dialog'),plannerSave=load('planner_save_dialog'),plannerLoad=load('planner_load_dialog'),status=load('dialog_state'),reset=load('reset_dialog'),commit=load('commit_save')}
    end
    api.busy=true; operation={mode=mode,planner=planner,phase=staged and 'read' or 'dialog',world=world,pc=pc}
    if staged then assert(planner and mode=='load','Staging is only available for layout preview');return end
    local open=planner and (mode=='save' and bridge.plannerSave or bridge.plannerLoad) or bridge[mode]
    if open()~=1 then finish('Could not open the building file dialog') end
end
function api.install(logger)
    log=logger
    dofile(directory..'clear-structures-command.lua')(api,logger)
    if api.installed then return end
    if not keysInstalled then
        local function fileKey(mode)
            local action=mode
            ExecuteInGameThread(function()
                local ok,err=pcall(api.request,action);if not ok then failure(err) end
            end)
        end
        hotkeys.bind('SaveBuildings',Key.S,{ModifierKey.CONTROL},function() fileKey('save') end)
        hotkeys.bind('LoadBuildings',Key.O,{ModifierKey.CONTROL},function() fileKey('load') end)
        hotkeys.bind('ExportPlanner',Key.S,{ModifierKey.CONTROL,ModifierKey.SHIFT},function() fileKey('planner-save') end)
        hotkeys.bind('ImportPlanner',Key.O,{ModifierKey.CONTROL,ModifierKey.SHIFT},function() fileKey('planner-load') end)
        local function historyKey(action)
            ExecuteInGameThread(function()
                local ok,err=pcall(api[action])
                if not ok then log(tostring(err)) end
            end)
        end
        hotkeys.bind('UndoStructures',0x5a,{ModifierKey.CONTROL},function() historyKey('undo') end)
        hotkeys.bind('RedoStructures',0x5a,{ModifierKey.CONTROL,ModifierKey.SHIFT},function() historyKey('redo') end)
        api.plannerKeyRevision=1
    end
    LoopAsync(50,function()
        if api.revision~=19 then return true end
        if operation then
            local ok,err=pcall(step)
            if not ok then failure(err) end
        end
        return false
    end)
    api.installed=true
    log('Building files ready: Ctrl+S saves, Ctrl+O loads; Ctrl+Shift+S exports Planner; Ctrl+Shift+O imports a movable Planner ghost; creation order is preserved')
end
return api
