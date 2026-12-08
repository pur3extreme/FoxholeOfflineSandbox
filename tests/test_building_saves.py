from pathlib import Path
from tempfile import TemporaryDirectory
import json
from lupa import LuaRuntime

root = Path(__file__).resolve().parents[1] / 'Mods/FoxholeOfflineExplorer/Scripts'
with TemporaryDirectory() as temporary:
    folder = Path(temporary)
    lua = LuaRuntime(unpack_returned_tuples=True)
    lua.globals().shapes = lua.execute((root / 'connector-shape.lua').read_text())
    lua.globals().inventory = lua.execute((root / 'building-inventory.lua').read_text(), name='@' + (root / 'building-inventory.lua').as_posix())
    lua.globals().codec = lua.execute((root / 'save-json.lua').read_text())
    lua.globals().clear_command_source = (root / 'clear-structures-command.lua').read_text()
    lua.globals().testfolder = folder.as_posix() + '/'
    lua.execute('''
    live=function() return true end
    FName=function(s) return {ToString=function() return s end} end
    world={IsValid=live,GetAddress=function() return 100 end,GetFullName=function() return 'World TestMap' end,
        AuthorityGameMode={IsValid=live,IsA=live}}
    pc={IsValid=live,IsLocalController=live,HasAuthority=live,Role=3,GetAddress=function() return 101 end}
    engine={IsValid=live,GameViewport={IsValid=live,World=world}}
    FindFirstOf=function() return engine end
    classes={}; nextAddress=1000; destroyed={}; created={}; messages={}
    function cdo(code)
        local path='/Game/Test/'..code..'.'..code..'_C'
        local default={IsValid=live,IsA=live,CodeName=FName(code)}
        local class={IsValid=live,IsA=live,GetCDO=function() return default end,GetFullName=function() return 'BlueprintGeneratedClass '..path end}
        default.GetClass=function() return class end; classes[path]=class; return default
    end
    A=cdo('A'); B=cdo('B'); C=cdo('C')
    function actor(code,position)
        nextAddress=nextAddress+1; local address=nextAddress
        return {IsValid=live,IsA=function() return false end,GetAddress=function() return address end,TeamId=0,Health=250,
          K2_GetActorLocation=function() return position or {X=address,Y=20,Z=30} end,
          K2_GetActorRotation=function() return {Pitch=5,Yaw=90,Roll=0} end,
          GetActorScale3D=function() return {X=1,Y=2,Z=3} end,
          SetActorScale3D=function(self,v) self.savedScale=v end,
          K2_DestroyActor=function(self) destroyed[#destroyed+1]=code; self.IsValid=function() return false end end}
    end
    StaticFindObject=function(path)
        if path:find('GameplayStatics') then return {GetPlayerController=function() return pc end} end
        return classes[path]
    end
    LoadAsset=function(path) return classes[path] end
    Key={S=83,O=79}; ModifierKey={CONTROL=17}; bindings={}
    commands={}; RegisterConsoleCommandHandler=function(name,fn) commands[name]=fn end
    RegisterKeyBind=function(key,mods,callback) assert(mods[1]==17); bindings[key]=callback end
    ExecuteInGameThread=function(callback) callback() end
    LoopAsync=function(ms,callback) assert(ms==50); tick=callback end
    dialogStatus=2
    local restoreSpline=shapes.restoreSpline
    function shapes.restoreSpline(w,actor,code)
        assert(w==world and actor.savedScale.Y==2 and actor.ConnectorConfiguration.TargetLocation.Y==650)
        restoredSpline=code
        return restoreSpline(w,actor,code)
    end
    package.loadlib=function(_,symbol)
        if symbol=='dialog_state' then return function() return dialogStatus end end
        if symbol=='reset_dialog' then return function() resets=(resets or 0)+1; return 1 end end
        if symbol=='commit_save' then return function() return 1 end end
        return function() return 1 end
    end
    dofile=function(path)
        if path:find('clear-structures-command.lua',1,true) then return assert(load(clear_command_source,'@'..path))() end
        if path:find('game%-thread%-context.lua') then return function() return {call=function(fn,...) return fn(...) end} end end
        if path:find('hotkeys.lua',1,true) then return {bind=function(name,key,mods,fn) if type(mods)=='function' then fn=mods;mods={} end;namedBindings=namedBindings or {};namedBindings[name]=fn;if name=='SaveBuildings' or name=='LoadBuildings' then RegisterKeyBind(key,mods,fn) end end} end
        if path:find('vehicle-saves.lua',1,true) then return {adopt=function()end,finish=function()end} end
        if path:find('building%-inventory.lua') then return inventory end
        if path:find('power%-lines.lua') then return {refresh=function() cableRefreshes=(cableRefreshes or 0)+1 end} end
        if path:find('connector%-shape.lua') then return shapes end
        if path:find('save%-json.lua') then return codec end
        if path:find('structure%-create.lua') then return function(w,controller,default,code,position,rotation,blueprint,logger,shape)
            local name=code:ToString()
            if failOnce==name then failOnce=nil; error('Simulated native spawn failure') end
            created[#created+1]=name; local a=actor(name,position); a.ConnectorConfiguration=shape; return a
        end end
        error('Unexpected module '..path)
    end
    ''')
    api = lua.execute((root / 'building-saves.lua').read_text(), name='@' + (folder / 'building-saves.lua').as_posix())
    lua.globals().saves = api
    lua.execute('inventory.capture=function(actor) return actor.stockpileState end;inventory.apply=function(actor,data) inventory.validate(data);actor.stockpileState=data end')
    lua.execute('''
    saves.install(function(message) messages[#messages+1]=message end)
    local first=actor('A'); saves.record(world,first,A,false)
    local curved=actor('B'); curved.stockpileState={items={{code='FacilityMaterials2',amount=250}}}; curved.ConnectorConfiguration={SocketIndex=0,TargetLocation={X=1200,Y=650,Z=30},TargetRotation={Pitch=3,Yaw=65,Roll=0},CustomData=7,Flags=2}; saves.record(world,curved,B,false)
    saves.forget(first); first:K2_DestroyActor()
    saves.record(world,actor('C'),C,true)
    local snap=saves.snapshot(world)
    assert(#snap.buildings==2 and snap.buildings[1].order==2 and snap.buildings[2].order==3)
    assert(snap.buildings[1].code=='B' and snap.buildings[2].code=='C' and snap.buildings[2].blueprint)
    function drain() local count=0; while saves.busy and count<100 do tick(); count=count+1 end; assert(not saves.busy) end
    bindings[Key.S](); drain()
    ''')
    saved = json.loads((folder / 'building-save-staging.json').read_text())
    assert [row['code'] for row in saved['buildings']] == ['B', 'C']
    assert saved['buildings'][0]['rotation']['Yaw'] == 90
    assert saved['buildings'][0]['scale'] == dict(X=1, Y=2, Z=3)
    assert saved['buildings'][0]['health'] == 250
    assert saved['buildings'][0]['stockpile']['items'] == [dict(code='FacilityMaterials2', amount=250)]
    assert saved['buildings'][0]['connector']['TargetRotation']['Yaw'] == 65
    assert 'health' not in saved['buildings'][1]

    def load(document):
        (folder / 'building-load-staging.json').write_text(json.dumps(document), encoding='utf-8')
        lua.execute('bindings[Key.O](); drain()')

    # A modified build site must survive restore without invoking native upgrade
    # application; its planned modifications must survive the next save/export.
    blueprint_document = json.loads(json.dumps(saved))
    blueprint_document['buildings'] = [blueprint_document['buildings'][1]]
    blueprint_document['buildings'][0]['modifications'] = [{'kind': 'SpecialWeapons'}]
    load(blueprint_document)
    lua.execute("assert(saves.snapshot(world).buildings[1].modifications[1].kind=='SpecialWeapons')")
    load(saved)
    lua.execute('created={}')

    # Actual file order is B then A, deliberately different from alphabetical order.
    target = json.loads(json.dumps(saved))
    target['buildings'][1]['code'] = 'A'
    target['buildings'][1]['class'] = '/Game/Test/A.A_C'
    target['buildings'][1]['blueprint'] = False
    target['buildings'][1]['order'] = 7
    load(target)
    lua.execute("assert(table.concat(created,',')=='B,A'); assert(saves.entries[2].order==7); assert(saves.entries[1].actor.stockpileState.items[1].amount==250); assert(saves.entries[1].actor.savedScale.Y==2); assert(saves.entries[1].actor.ConnectorConfiguration.TargetLocation.Y==650); assert(restoredSpline=='B')")
    assert json.loads((folder / 'building-recovery.json').read_text()) == saved

    # Invalid map/order/class and canceled dialogs leave the current buildings untouched.
    for altered in ('map', 'order', 'class', 'null_array', 'object_array', 'connector'):
        broken = json.loads(json.dumps(target))
        if altered == 'map': broken['map'] = 'World OtherMap'
        elif altered == 'order': broken['buildings'][1]['order'] = 1
        elif altered == 'class': broken['buildings'][1]['class'] = '/Game/Missing.Missing_C'
        elif altered == 'connector': broken['buildings'][0]['connector']['TargetLocation']['X'] = 'bad'
        elif altered == 'null_array': broken['buildings'] = None
        else: broken['buildings'] = {}
        before = lua.eval('#destroyed')
        load(broken)
        assert lua.eval('#destroyed') == before
    lua.execute("dialogStatus=3; local before=#destroyed; bindings[Key.O](); drain(); assert(#destroyed==before); dialogStatus=2")

    # A failure after mutation removes partial results, then replays the prior snapshot in order.
    lua.execute("created={}; failOnce='C'")
    load(saved)
    lua.execute("assert(table.concat(created,',')=='B,B,A'); assert(#saves.entries==2); assert(saves.entries[1].cdo==B and saves.entries[2].cdo==A)")
    lua.execute("saves.record(world,actor('C'),C,false); assert(saves.entries[3].order==8)")
    # Replacing an upgraded actor preserves its slot and order even after native destruction.
    lua.execute("local old=saves.entries[1].actor; local order=saves.entries[1].order; old.IsValid=function() return false end; local upgraded=actor('C'); saves.replace(world,old,upgraded,C); assert(saves.entries[1].actor==upgraded and saves.entries[1].order==order); local snapshot=saves.snapshot(world); assert(snapshot.buildings[1].code=='C' and snapshot.buildings[1].order==order); bindings[Key.S](); drain()")
    lua.execute("world.NetDriver={IsValid=live}; bindings[Key.S](); assert(not saves.busy)")

    # Planner imports remain visual-only until confirmation, append in order,
    # and roll back only their own new actors if creation fails.
    lua.execute("""
    world.NetDriver=nil
    local oldDofile=dofile
    dofile=function(path)
        if path:find('hotkeys.lua',1,true) then return {bind=function(name,key,mods,fn) if type(mods)=='function' then fn=mods;mods={} end;namedBindings=namedBindings or {};namedBindings[name]=fn;if name=='SaveBuildings' or name=='LoadBuildings' then RegisterKeyBind(key,mods,fn) end end} end
        if path:find('vehicle-saves.lua',1,true) then return {adopt=function()end,finish=function()end} end
      if path:find('planner%-layout') then return {
        decode=function(doc) return doc.buildings,0 end,decodeNative=function(doc) return doc.buildings,0 end,
        captureMods=function() end,applyMods=function() end
      } end
      if path:find('planner%-preview') then return {start=function(rows,w,p,logger,confirm,cancel)
        previewRows=rows;previewConfirm=confirm;previewCancel=cancel
      end} end
      return oldDofile(path)
    end
    """)
    (folder / 'building-load-staging.json').write_text(json.dumps(saved), encoding='utf-8')
    lua.execute("""
    local count=#saves.entries;local destroyedBefore=#destroyed
    saves.request('planner-load');for i=1,10 do tick() end
    assert(previewConfirm and saves.busy and #saves.entries==count and #destroyed==destroyedBefore,'Preview must leave existing buildings untouched')
    previewCancel('test cancellation');assert(not saves.busy and #saves.entries==count)
    saves.request('planner-load');for i=1,10 do tick() end
    for i,row in ipairs(previewRows) do row.order=saves.nextOrder+i end
    local before=saves.nextOrder;previewConfirm(previewRows);drain()
    assert(#saves.entries==count+#previewRows and saves.entries[count+1].order==before+1,'Confirmation must append in layout order')
    assert(#destroyed==destroyedBefore,'Appending must not destroy existing buildings')
    local importedFirst=saves.entries[count+1].actor
    local importedLast=saves.entries[#saves.entries].actor
    namedBindings.UndoStructures()
    assert(#saves.entries==count and not importedFirst:IsValid() and not importedLast:IsValid())
    failOnce='C';namedBindings.RedoStructures();drain()
    assert(#saves.entries==count and #saves.redoStack==1,'Failed redo rolls back only its new objects and can be retried')
    namedBindings.RedoStructures();drain()
    assert(#saves.entries==count+#previewRows and saves.entries[count+1].order==before+1)
    assert(saves.entries[count+1].actor.ConnectorConfiguration.TargetLocation.Y==650)
    assert(saves.entries[count+1].actor.stockpileState.items[1].amount==250)
    local count=#saves.entries;local oldFirst=saves.entries[1].actor;local oldOrder=saves.nextOrder
    saves.request('planner-load');for i=1,10 do tick() end
    for i,row in ipairs(previewRows) do row.order=saves.nextOrder+i end
    failOnce='C';previewConfirm(previewRows);drain()
    assert(#saves.entries==count and saves.entries[1].actor==oldFirst and oldFirst:IsValid(),'Failed import must keep original actors')
    assert(saves.nextOrder==oldOrder)
    """)

    # Shift is captured at keydown, not after queued work executes.
    lua.execute("""
    local oldRequest=saves.request;local oldExecute=ExecuteInGameThread;local oldLoader=package.loadlib
    local shift=true;local queued
    FoxholeGameThreadRuntime={}
    package.loadlib=function(path,symbol)
      if symbol=='explorer_key_down' then return function(key) assert(key==0x10);return shift and 1 or 0 end end
      return oldLoader(path,symbol)
    end
    saves.request=function(mode) requestedMode=mode end
    ExecuteInGameThread=function(fn) queued=fn end
    namedBindings.ExportPlanner();shift=false;queued();assert(requestedMode=='planner-save','A released Shift must not turn Planner export into a native save')
    shift=true;namedBindings.ImportPlanner();shift=false;queued();assert(requestedMode=='planner-load')
    saves.request=oldRequest;ExecuteInGameThread=oldExecute;package.loadlib=oldLoader;FoxholeGameThreadRuntime=nil
    """)

    lua.execute("""
    local existing=#saves.entries
    local first=actor('A')
    local second=actor('B')
    saves.record(world,first,A,false)
    saves.record(world,second,B,true)
    local order=saves.nextOrder
    namedBindings.UndoStructures()
    assert(not second:IsValid() and first:IsValid() and #saves.entries==existing+1)
    namedBindings.RedoStructures();drain()
    assert(#saves.entries==existing+2 and saves.entries[#saves.entries].blueprint and saves.entries[#saves.entries].order==order)
    namedBindings.UndoStructures()
    saves.record(world,actor('A'),A,false)
    namedBindings.RedoStructures()
    assert(not saves.busy and #saves.redoStack==0,'A new placement replaces the redo branch')
    local target=saves.entries[#saves.entries]
    assert(saves.delete(world,target.actor) and not target.actor:IsValid())
    local deletedCount=#saves.entries
    namedBindings.UndoStructures();drain()
    local restored=saves.entries[#saves.entries]
    assert(#saves.entries==deletedCount+1 and restored.order==target.order and restored.actor:IsValid())
    namedBindings.RedoStructures()
    assert(#saves.entries==deletedCount and not restored.actor:IsValid())
    namedBindings.UndoStructures();drain()
    namedBindings.UndoStructures()
    assert(#saves.entries==deletedCount,'The original placement remains undoable after undoing deletion')
    namedBindings.RedoStructures();drain();namedBindings.RedoStructures()
    assert(#saves.entries==deletedCount,'Placement and deletion redo in their original sequence')
    local command=assert(commands.removeall)
    assert(not commands.clear)
    local line
    local output={Log=function(_,text) line=text end}
    local structure=actor('Placed')
    local blueprint=actor('Blueprint')
    local scenery=actor('RegionStructure')
    local runway=actor('Runway')
    runway.IsA=function(_,class) return class=='/Script/War.AircraftRunway' end
    local crane=actor('SkyHauler')
    crane.IsA=function(_,class) return class=='/Script/War.SimVehicle' end
    local vehicle=actor('Vehicle')
    saves.entries={}; saves.nextOrder=0
    saves.record(world,structure,A,false)
    saves.record(world,blueprint,A,true)
    saves.replace(world,scenery,scenery,A)
    saves.record(world,runway,A,false)
    saves.record(world,crane,A,false)
    saves.entries[6]={actor=vehicle,kind='vehicle',order=6}
    saves.nextOrder=6
    saves.busy=true; command(nil,{},output); saves.busy=false
    assert(structure:IsValid() and messages[#messages]:find('save or load',1,true))
    world.NetDriver={IsValid=live}; command(nil,{},output); world.NetDriver=nil
    assert(structure:IsValid() and messages[#messages]:find('standalone',1,true))
    command(nil,{'extra'},output)
    assert(structure:IsValid() and line=='Usage: removeall')
    local refreshes=0; FoxholeBuildCosts={refresh=function() refreshes=refreshes+1 end}
    local upgraded=actor('Upgraded')
    saves.replace(world,structure,upgraded,A)
    refreshes=0
    local count=#destroyed
    assert(command(nil,{},output) and messages[#messages]=='Cleared 2 placed structures.')
    assert(destroyed[count+1]=='Blueprint' and destroyed[count+2]=='Upgraded')
    assert(#saves.entries==4 and saves.nextOrder==6 and refreshes==1)
    assert(scenery:IsValid() and runway:IsValid() and crane:IsValid() and vehicle:IsValid())
    command(nil,{},output)
    assert(messages[#messages]=='Cleared 0 placed structures.' and refreshes==1)
    FoxholeBuildCosts=nil
    """)

    # The codec round-trips escaping and rejects executable/trailing or malformed data.
    codec = lua.globals().codec
    for value in ('quote" slash\\ newline\n', 'Unicode snowman ☃', -0.001, 2.5e20, True):
        assert codec.decode(codec.encode(value)) == value
    for invalid in ('{"x":1,"x":2}', '[1,]', '01', '1.', '1.e2', 'null; os.execute("bad")', '[' * 33 + '0' + ']' * 33):
        try:
            codec.decode(invalid)
            raise AssertionError('Malformed JSON accepted: ' + invalid)
        except Exception as error:
            assert 'Malformed JSON accepted' not in str(error)
print('PASS: ordered save/load, deleted gaps, transforms/blueprints, preflight refusal, cancellation, rollback, standalone guard, JSON data validation')
