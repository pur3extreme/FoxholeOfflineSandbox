from pathlib import Path
import struct, json
root=Path(r'E:\Foxhole\UE4SSOfflineExplorer'); result={}
for p in Path(r'E:\Foxhole\TerrainBinary').glob('*.bytes'):
 b=p.read_bytes()
 if len(b)<12:continue
 magic,version,count=struct.unpack_from('<iii',b)
 if magic!=0x33354846 or version!=1:continue
 o=12;best=None
 for _ in range(count):
  n,*t=struct.unpack_from('<i10f',b,o);o+=44
  x,y,z=t[:3];qx,qy,qz,qw=t[3:7];sx,sy,sz=t[7:10]
  if abs(qx)+abs(qy)+abs(qz)>0.0001:o+=n*n*2;continue
  for iy in range(4,n-4,8):
   for ix in range(4,n-4,8):
    wx=x+ix*sx;wy=y+iy*sy;wz=z+(struct.unpack_from('<H',b,o+2*(iy*n+ix))[0]-32768)/128*sz
    if not 300<wz<2000:continue
    adjacent=[z+(struct.unpack_from('<H',b,o+2*((iy+dy)*n+ix+dx))[0]-32768)/128*sz for dx,dy in [(2,0),(-2,0),(0,2),(0,-2)]]
    if max(abs(v-wz) for v in adjacent)>35:continue
    score=wx*wx+wy*wy
    if best is None or score<best[0]:best=(score,wx,wy,wz+110)
  o+=n*n*2
 if best:result[p.stem.lower()]={'X':round(best[1],2),'Y':round(best[2],2),'Z':round(best[3],2)}
out=root/'Mods/FoxholeOfflineExplorer/Scripts/safe-spawns.lua'
out.write_text('-- Generated from extracted landscape heights; flat elevated terrain candidates.\nreturn {\n'+''.join('["%s"] = {X=%s,Y=%s,Z=%s},\n'%(k,v['X'],v['Y'],v['Z']) for k,v in sorted(result.items()))+'}\n')
(root/'diagnostics/safe-spawns.json').write_text(json.dumps(result,indent=2))
print('Terrain spawn candidates:',len(result),'Deadlands:',result.get('deadlandshex'))
