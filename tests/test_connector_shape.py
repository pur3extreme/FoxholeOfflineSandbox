from pathlib import Path
from lupa import LuaRuntime
lua=LuaRuntime()
lua.globals().shapes=lua.execute((Path(__file__).resolve().parents[1]/'Mods/FoxholeOfflineExplorer/Scripts/connector-shape.lua').read_text())
lua.execute('''
local target={SocketIndex=-1,CustomData=0,Flags=0}
local p,r={X=0,Y=0,Z=0},{Pitch=0,Yaw=0,Roll=0}
setmetatable(target,{__index=function(_,key) if key=='TargetLocation' then return p elseif key=='TargetRotation' then return r end end,__newindex=function() error('Borrowed struct cannot be replaced') end})
local input={SocketIndex=0,CustomData=2,Flags=3,TargetLocation={X=100,Y=200,Z=300},TargetRotation={Pitch=10,Yaw=20,Roll=30}}
local copied=shapes.capture(input); input.TargetLocation.X=999
shapes.apply({ConnectorConfiguration=target},copied)
assert(p.X==100 and p.Y==200 and p.Z==300 and r.Yaw==20 and r.Roll==30 and target.Flags==3)
assert(shapes.capture({SocketIndex=-1})==nil)
''')
print('PASS: connector fields written in place and RPC values copied before lifetime expires')
