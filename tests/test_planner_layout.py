from pathlib import Path
import json,importlib.util,io,lzma,math,tempfile,zipfile
from lupa import LuaRuntime
root=Path(__file__).resolve().parents[1]
scripts=root/'Mods/FoxholeOfflineExplorer/Scripts'
lua=LuaRuntime(unpack_returned_tuples=True)
api=lua.execute((scripts/'planner-layout.lua').read_text(),name='@'+(scripts/'planner-layout.lua').as_posix());lua.globals().planner=api
codec=lua.execute((scripts/'save-json.lua').read_text());lua.globals().json=codec
lua.execute(r"""
local plan={version='1.0.5',entities={
 {id=1,key='foundation_2x2',x=0,y=0,rotation=0},
 {id=2,key='storagebox',x=320,y=0,rotation=90},
 {id=3,key='materials_factory_forge',x=0,y=640,rotation=45},
 {id=4,key='rail_large_gauge',x=100,y=100,rotation=30,bezier={{x=0,y=0,rotation=0},{x=320,y=160,rotation=140}}},
 {id=5,type='text',x=0,y=0,label='annotation'}
}}
local rows,skipped=planner.decode(plan)
assert(#rows==4 and skipped==1)
assert(rows[1].code=='Foundation012x2T1' and rows[2].code=='StorageBox')
assert(rows[3].code=='FacilityRefinery1' and rows[3].modifications[1].kind=='Forge')
assert(rows[4].connector.TargetRotation.Yaw==170)
local origin={X=10000,Y=20000,Z=300}
local placed=planner.transform(rows,origin,90,10)
assert(placed[1].order==11 and placed[4].order==14)
assert(math.abs((placed[2].position.Y-placed[1].position.Y)-1000)<.001)
assert(placed[2].rotation.Yaw==180)
local document=planner.encode({map='World Test',buildings=placed})
assert(document.version=='1.0.5' and #document.entities==4)
local again=planner.decode(document)
local rotated=planner.transform(again,{X=0,Y=0,Z=0},0,0)
for i,row in ipairs(rotated) do
 assert(math.abs((row.position.X-rotated[1].position.X)-(placed[i].position.X-placed[1].position.X))<.001)
 assert(math.abs((row.position.Y-rotated[1].position.Y)-(placed[i].position.Y-placed[1].position.Y))<.001)
 assert(row.rotation.Yaw==placed[i].rotation.Yaw)
 if row.connector then
  local dx=row.connector.TargetLocation.X-row.position.X
  local dy=row.connector.TargetLocation.Y-row.position.Y
  assert(math.abs(dx-(placed[i].connector.TargetLocation.X-placed[i].position.X))<.001)
  assert(math.abs(dy-(placed[i].connector.TargetLocation.Y-placed[i].position.Y))<.001)
 end
end
local bunker=planner.decode({version='1.0.5',entities={{key='fortt1',modslots={frontdefense='sandbags'}}}})
assert(bunker[1].modifications[1].kind=='Sandbags' and bunker[1].modifications[1].position=='frontdefense')
local ok=pcall(planner.decode,{version='1.0.5',entities={{key='not-real'}}});assert(not ok,'Unknown structures must not disappear silently')
ok=pcall(planner.decode,{version='1.0.5',entities={{key='storagebox',x=0/0}}});assert(not ok)
ok=pcall(planner.decode,{version='1.0.5',entities={{key='rail_large_gauge',bezier={{x=5,y=0},{x=100,y=0}}}}});assert(not ok)
ok=pcall(planner.decode,{version='999.0',entities={}});assert(not ok)
""")
print('PASS: actual Planner schema, native mappings, upgrades, annotations, dimensions, rotations and curved endpoint round trip; malformed/unknown data refusal')
spec=importlib.util.spec_from_file_location('planner_file',scripts/'planner-file.py');module=importlib.util.module_from_spec(spec);spec.loader.exec_module(module)
with tempfile.TemporaryDirectory() as directory:
 p=Path(directory)/'fixture.plan'
 document=b'{"version":"1.0.5","entities":[{"key":"storagebox","x":320,"y":32,"rotation":90}]}'
 for compressed in [False,True]:
  with zipfile.ZipFile(p,'w',zipfile.ZIP_DEFLATED) as archive:
   archive.writestr('project.lzma' if compressed else 'project.json',lzma.compress(document,format=lzma.FORMAT_ALONE) if compressed else document)
   archive.writestr('../../must-not-extract.txt','never extract archive paths')
  assert json.loads(module.read_project(p))==json.loads(document)
  assert not (Path(directory).parent/'must-not-extract.txt').exists()
 with zipfile.ZipFile(p,'w',zipfile.ZIP_DEFLATED) as archive:archive.writestr('project.json',b' '* (module.LIMIT+1))
 try:module.read_project(p);raise AssertionError('Oversize project accepted')
 except ValueError:pass
print('PASS: ZIP project.json, LZMA project.lzma, compressed limits, no filesystem extraction')

lua.execute("""
local doc={format='FoxholeOfflineExplorer.Buildings',version=1,buildings={
 {code='StorageBox',position={X=1000,Y=2000,Z=50},rotation={Pitch=0,Yaw=0,Roll=0},scale={X=1,Y=1,Z=1}},
 {code='WallSplineT1',position={X=2000,Y=2500,Z=100},rotation={Pitch=0,Yaw=30,Roll=0},scale={X=1,Y=1,Z=1},connector={TargetLocation={X=2500,Y=2600,Z=120},TargetRotation={Pitch=0,Yaw=180,Roll=0},SocketIndex=0,CustomData=0,Flags=0}}
}}
local rows=planner.decodeNative(doc)
assert(#rows==2 and rows[1].plannerKey=='storagebox' and rows[1].position.X==-500 and rows[1].position.Z==0)
assert(rows[2].connector.TargetLocation.X-rows[2].position.X==500 and rows[2].connector.TargetLocation.Z==70)
assert(doc.buildings[1].position.X==1000,'Native layout preparation must not change source coordinates')
""")
print('PASS: native building saves accepted as centered movable layouts with intact connector geometry')

real=root/'tests/fixtures/planner-lzma-js.plan'
payload=module.read_project(real)
document=json.loads(payload)
assert len(document['entities'])==11
rows,skipped=api.decode(codec.decode(payload.decode('utf-8')))
assert len(rows)==11 and skipped==0
print('PASS: actual browser-produced LZMA-JS .plan fixture, default 180-degree start handles, all 11 structures mapped')

lua.execute("""
local rows=planner.decode({version='1.0.5',entities={
 {key='foundation_2x2',x=0,y=0,rotation=45},
 {key='materials_factory_forge',x=0,y=0,rotation=-90},
 {key='storagebox',x=4000,y=4000},
 {key='storagebox',x=1,y=1,foxholeExplorer={height=123}},
}})
assert(rows[1].position.Z==0 and rows[2].position.Z==40,'Buildings over a rotated foundation need the native deck offset')
assert(rows[2].rotation.Yaw==-90,'Elevation must retain building rotation')
assert(rows[3].position.Z==0,'Ground buildings must not be raised')
assert(rows[4].position.Z==123,'Explicit export heights must not receive a second offset')
""")
print('PASS: native 40 cm deck offset, rotated foundation bounds, ground buildings, explicit-height preservation and retained factory yaw')

lua.execute("""
local rows=planner.decode({version='1.0.5',entities={{key='light_vehicle_assembly_station_motor_pool',x=0,y=0,rotation=0}}})
assert(rows[1].rotation.Yaw==90,'Planner Motor Pool requires native +90-degree model alignment')
local exported=planner.encode({map='World Test',buildings=rows})
assert(exported.entities[1].rotation==0,'Export must undo the native model alignment')
local again=planner.decode(exported);assert(again[1].rotation.Yaw==90)
""")
print('PASS: Motor Pool native yaw alignment on import and inverse alignment on export')

lua.execute("""
for _,key in ipairs({'large_assembly_factory','facilitytransfercrate','material_transfer_station','resource_transfer_station'}) do
 local rows=planner.decode({version='1.0.5',entities={{key=key,x=0,y=0,rotation=37}}})
 local expected=key=='large_assembly_factory' and 127 or -53
 assert(rows[1].rotation.Yaw==expected,key..' native alignment')
 local exported=planner.encode({map='World Test',buildings=rows})
 assert(exported.entities[1].rotation==37,key..' inverse alignment')
end
""")
print('PASS: large assembly and all three reported transfer stations preserve Planner rotation round trips')

lua.execute("""
local rows=planner.decode({version='1.0.5',entities={{
 key='pipeline',x=0,y=0,rotation=90,
 bezier={{x=0,y=0,rotation=180},{x=0,y=-144,rotation=0}}
}}})
local row=rows[1]
assert(math.abs(row.connector.TargetLocation.X-row.position.X-450)<.001)
assert(math.abs(row.connector.TargetLocation.Y-row.position.Y)<.001)
assert(row.connector.SocketIndex==1 and row.connector.TargetRotation.Yaw%360==90)
assert(planner.connectorEndHandleYaw(row)%360==90)
local placed=planner.transform(rows,{X=500,Y=600,Z=30},45,0)
local saved=planner.encode({map='World Test',buildings=placed})
assert(saved.entities[1].bezier[2].rotation%360==0)
assert(math.abs(saved.entities[1].bezier[2].y+144)<.001)
assert(planner.decode(saved)[1].connector.TargetRotation.Yaw%360==135)
""")
print('PASS: surface pipe keeps its endpoint and converts its backwards Planner handle on import, preview and export')

lua.execute("""
local rows=planner.decode({version='1.0.5',entities={
 {id=0,key='oil_refinery'},
 {id=5,type='text'},
 {id=8,key='pipeline',connections={['0']={['0']=1},['3']={['12']=1}}},
 {id=12,key='pipeline',connections={['0']={['5']=0},['3']={['8']=2}}}
}})
local placed=planner.transform(rows,{X=100,Y=200,Z=300},45,10)
assert(placed[2].pipeLinks.start.row==1 and placed[2].pipeLinks.start.port==1)
assert(placed[2].pipeLinks.finish.row==3 and placed[2].pipeLinks.finish.port==1)
assert(placed[3].pipeLinks.start==nil)
assert(placed[3].pipeLinks.finish.row==2 and placed[3].pipeLinks.finish.port==2)
""")
print('PASS: Planner pipe links survive annotations, import rotation and save-order rebasing')

lua.execute("""
local rows=planner.decode({version='1.0.5',entities={{
 key='pipeline',rotation=90,
 bezier={{x=0,y=0,rotation=180},{x=0,y=-144,rotation=0}},
 foxholeExplorer={connector={SocketIndex=1}}
}}})
local row=rows[1]
assert(row.connector.SocketIndex==1 and row.connector.TargetRotation.Yaw==90)
assert(planner.connectorEndHandleYaw(row)==90)
local saved=planner.encode({map='World Test',buildings=rows})
assert(saved.entities[1].bezier[2].rotation==0)
assert(saved.entities[1].foxholeExplorer.connector.SocketIndex==1)
assert(planner.decode(saved)[1].connector.TargetRotation.Yaw==90)
""")
print('PASS: manual pipe socket-facing rotation survives Planner export and import')

payload=module.read_project(root/'tests/fixtures/planner-pipe-connections.plan')
rows,skipped=api.decode(codec.decode(payload.decode('utf-8')))
assert len(rows)==97 and skipped==0
assert sum(bool(rows[i].pipeLinks) for i in range(1,len(rows)+1))==40
assert len(api.decode(api.encode(lua.table(map='Fixture',buildings=rows)))[0])==97
print('PASS: supplied pipe layout decodes all 97 objects, including 40 linked pipes')

lua.execute(r"""
local rowList=planner.decode({version='1.0.5',entities={
 {id=1,key='materials_factory_metal_press',x=0,y=0,rotation=90},
 {id=2,key='pipeline',x=-160,y=0,rotation=90}
}})
local building,pipe=rowList[1],rowList[2]
local p=building.position
local port={X=p.X+167.719/.32,Y=p.Y-102.216/.32,Z=p.Z}
local actual={X=port.X+20,Y=port.Y-10,Z=p.Z+18}
pipe.position=actual
pipe.connector.TargetLocation={X=actual.X+500,Y=actual.Y+100,Z=actual.Z}
local socket={bDisabled=false,PipeInfo={Type=1}}
function socket:IsValid() return true end
function socket:K2_GetComponentLocation() return actual end
function socket:K2_GetComponentRotation() return {Yaw=0} end
function socket:GetFName() return {ToString=function()return 'T_00_BPFacilityRefinery1Metal_C__0' end} end
local actor={}
function actor:IsValid() return true end
function actor:K2_GetActorLocation() return p end
function actor:K2_GetActorRotation() return building.rotation end
function actor:K2_GetComponentsByClass() return {{get=function()return socket end}} end
StaticFindObject=function()return {} end
local exported=planner.encode({map='Fixture',buildings=rowList},{[building.order]=actor})
assert(exported.entities[2].connections['0']['1']==2)
assert(exported.entities[1].connections['2']['2']==0)
assert(math.abs(exported.entities[2].x-167.719)<.001,'Planner endpoint was not offset')
local imported=planner.decode(exported)
assert(imported[2].pipeLinks.start.row==1 and imported[2].pipeLinks.start.port==2)
""")
print('PASS: measured native pipe offset maps to the rotated Planner socket and exports reciprocal connection IDs')



calibrations=json.loads((scripts/'planner-pipe-ports.json').read_text())
checked=0
for index in range(1,len(rows)+1):
 row=rows[index]
 if not row.pipeLinks:
  continue
 for role in ('start','finish'):
  link=row.pipeLinks[role]
  if not link:
   continue
  target=rows[link.row]
  calibration=calibrations.get(target.plannerKey,{}).get(str(link.port))
  if not calibration:
   continue
  x,y,z,yaw=calibration['nativeOffset']
  dx,dy=api.rotate(x,y,target.rotation.Yaw)
  point=row.position if role=='start' else row.connector.TargetLocation
  assert abs(point.X-target.position.X-dx)<.01
  assert abs(point.Y-target.position.Y-dy)<.01
  assert abs(point.Z-target.position.Z-z)<.01,(index,role,target.plannerKey,point.Z,target.position.Z,z)
  checked+=1
assert checked==37
print('PASS: all 37 fixed pipe attachment points in the supplied plan use calibrated native XYZ positions')


# Exercise the export map for every measured fixed port, including the ports
# whose native positions are too far from Planner for proximity-only import.
lua.globals().measuredRows=rows
lua.globals().calibrations=codec.decode((scripts/'planner-pipe-ports.json').read_text())
lua.execute(r"""
local actors={}
local function live() return true end
for _,row in ipairs(measuredRows) do
 local p,r=row.position,row.rotation
 local sockets={}
 for _,data in pairs(calibrations[row.plannerKey] or {}) do
  local offset=data.nativeOffset
  local x,y=planner.rotate(offset[1],offset[2],r.Yaw)
  local s={IsValid=live,PipeInfo={Type=1}}
  function s:K2_GetComponentLocation() return {X=p.X+x,Y=p.Y+y,Z=p.Z+offset[3]} end
  function s:K2_GetComponentRotation() return {Yaw=r.Yaw+offset[4]} end
  function s:GetFName() return {ToString=function() return data.nativeSocket end} end
  sockets[#sockets+1]={get=function() return s end}
 end
 actors[row.order]={
  IsValid=live,K2_GetActorLocation=function()return p end,K2_GetActorRotation=function()return r end,
  K2_GetComponentsByClass=function()return sockets end,
 }
end
local exported=planner.encode({map='Fixture',buildings=measuredRows},actors)
local checked=0
for i,row in ipairs(measuredRows) do
 if row.pipeLinks then
  for role,link in pairs(row.pipeLinks) do
   local target=measuredRows[link.row]
   if (calibrations[target.plannerKey] or {})[tostring(link.port)] then
    local port=role=='start' and '0' or row.code=='FacilityPipe' and '3' or '1'
    local entity=exported.entities[i]
    assert(entity.connections[port][tostring(link.row)]==link.port)
    checked=checked+1
   end
  end
 end
end
assert(checked==37)
""")
print('PASS: all 37 calibrated attachments export with their original Planner port IDs')

special_pipes=[rows[i] for i in range(1,len(rows)+1) if rows[i].code in ('FacilityPipeOverhead','FacilityPipeUnderground')]
assert len(special_pipes)==3
for pipe in special_pipes:
 target=pipe.connector.TargetLocation
 yaw=math.degrees(math.atan2(target.Y-pipe.position.Y,target.X-pipe.position.X))
 assert pipe.connector.SocketIndex==1
 if pipe.code=='FacilityPipeUnderground': continue
 assert abs((pipe.rotation.Yaw-yaw+180)%360-180)<1e-6
 assert abs((pipe.connector.TargetRotation.Yaw-yaw)%360-180)<1e-6
print('PASS: supplied overhead and reversed underground pipes use the native far socket and face along the span')


lua.execute(r"""
local rows=planner.decode({version='1.0.5',entities={
 {id=1,key='liquid_transfer_station',rotation=30},
 {id=2,key='pipeline',x=0,y=0},
 {id=3,key='pipeline_underground',x=96,y=0,bezier={{x=0,y=0},{x=-192,y=0}},
  connections={['0']={['2']=3}}}
}})
local station,base,pipe=rows[1],rows[2],rows[3]
assert(station.rotation.Yaw==-60)
assert(math.abs(pipe.position.X-base.connector.TargetLocation.X)<.01)
assert(math.abs(pipe.connector.TargetLocation.X-pipe.position.X+600)<.01)
local exported=planner.encode({map='Fixture',buildings=rows},{})
assert(exported.entities[1].rotation==30)
assert(exported.entities[3].connections['0']['2']==3)
local again=planner.decode(exported)
assert(math.abs(again[3].connector.TargetLocation.X-again[3].position.X+600)<.01)
""")
print('PASS: underground pipe keeps both endpoint positions and liquid station rotates 90 degrees counterclockwise')

lua.execute(r"""
for _,key in ipairs({'power_station','power_station_sulfuric_reactor','water_pump','water_pump_electric_water'}) do
 local rows=planner.decode({version='1.0.5',entities={{key=key,rotation=37}}})
 assert(rows[1].rotation.Yaw==127)
 local exported=planner.encode({map='Fixture',buildings=rows})
 assert(exported.entities[1].key==key and exported.entities[1].rotation==37)
end
""")
print('PASS: power plants and water pumps, including upgrades, rotate clockwise on import and preserve Planner yaw on export')


simple=codec.decode(module.read_project(root/'tests/fixtures/planner-pipe-simple.plan').decode())
simple_rows,_=api.decode(simple)
for i,expected in [(3,0),(4,270),(6,225)]:
 row=simple_rows[i]
 assert row.connector.SocketIndex==1
 assert row.rotation.Yaw%360==180
 assert row.connector.TargetRotation.Yaw%360==expected
 assert row.pipeLinks.start.port==0
print('PASS: pipe_simple.plan keeps independent headings for all three pairs of underground caps')

lua.execute(r"""
for _,key in ipairs({'fortt1_atgunait1','fortt2_atgunait2','fortt3_atgunait3','fortt1_artilleryait1','fortt2_artilleryait2','fortt3_artilleryait3'})do
 for _,angle in ipairs({0,37,-135,270})do
  local rows=planner.decode({version='1.0.5',entities={{key=key,rotation=angle}}})
  assert(rows[1].rotation.Yaw==angle+90,'Garrison import must rotate 90 degrees clockwise: '..key)
  local exported=planner.encode({map='Fixture',buildings=rows})
  assert(exported.entities[1].key==key and exported.entities[1].rotation==angle,'Garrison export must undo its native rotation: '..key)
 end
end
""")
print('PASS: AT Gun and Artillery Garrisons, all three tiers, +90 import/-90 export at four orientations')
