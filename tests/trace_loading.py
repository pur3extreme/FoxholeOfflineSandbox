import pefile,struct,capstone
from pathlib import Path
b=Path(r'E:\Foxhole\OfflineClient\War\Binaries\Win64\War-Win64-Shipping.exe').read_bytes(); pe=pefile.PE(data=b,fast_load=True)
cs=capstone.Cs(capstone.CS_ARCH_X86,capstone.CS_MODE_64)
targets=[0x369df30,0x369b8c0,0x369f630,0x353f200]
rs={pe.get_rva_from_offset(t):t for t in targets}
s=next(s for s in pe.sections if s.Name.startswith(b'.text')); data=s.get_data(); va=s.VirtualAddress
pd=next(s for s in pe.sections if s.Name.startswith(b'.pdata')).get_data(); funcs=[struct.unpack_from('<III',pd,i) for i in range(0,len(pd)-11,12)]
for i in range(len(data)-7):
 if data[i] in (0x48,0x4c) and data[i+1]==0x8d and data[i+2]&0xc7==5:
  dest=va+i+7+struct.unpack_from('<i',data,i+3)[0]
  if dest in rs:
   rva=va+i; fn=next(((a,z) for a,z,u in funcs if a<=rva<z),None)
   print('string',hex(rs[dest]),'xref',hex(rva),'function',fn)
   if fn:
    a,z=fn
    for ins in cs.disasm(pe.get_data(a,min(z-a,1800)),a): print(hex(ins.address),ins.mnemonic,ins.op_str)
