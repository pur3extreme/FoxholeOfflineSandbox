from pathlib import Path
import re, struct, pefile
root=Path(__file__).resolve().parents[1]
s=(root/'Native/vehicle-native.cpp').read_text().split('int explorer_map_cursor(void* L)')[1].split('int explorer_map_open')[0]
p=pefile.PE(r'E:\Foxhole\OfflineClient\War\Binaries\Win64\War-Win64-Shipping.exe',fast_load=True)
expected=bytes(int(x,16) for x in re.search(r'expected\[\]=\{([^}]+)\}',s)[1].split(','))
assert p.get_data(0x97f1b0,len(expected))==expected,'Map conversion signature must include its leading REX byte'
xmin,ymin,xmax,ymax=struct.unpack('<4f',p.get_data(0x4546a98,16))
assert xmin<0<xmax and ymin<0<ymax
assert abs(xmin+xmax)<1 and abs(ymin+ymax)<1
assert 'base+0x4546a98' in s
assert 'region?region:-1' in s,'Current-region conversion must work when standalone region metadata is missing'
print('PASS: map conversion bytes match the executable, native coordinate bounds and standalone region fallback')
