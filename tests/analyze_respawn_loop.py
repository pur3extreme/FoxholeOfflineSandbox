"""Read-only analysis of the original crash's repeated native call sites."""
import hashlib
import json
import struct
from pathlib import Path

import capstone
import pefile

ROOT = Path(__file__).resolve().parents[1]
EXE = Path(r'E:\Foxhole\OfflineClient\War\Binaries\Win64\War-Win64-Shipping.exe')
OUTPUT = ROOT / 'diagnostics/respawn-loop-static-analysis.json'
pe = pefile.PE(str(EXE), fast_load=True)
base = pe.OPTIONAL_HEADER.ImageBase
code = capstone.Cs(capstone.CS_ARCH_X86, capstone.CS_MODE_64)
data = EXE.read_bytes()
# These RVAs are from the user's observed October 10 crash, not reusable offsets
# for modifying other game builds. No memory or executable changes are performed.
registered_thunk = 0x123C240
native_names = []
needle = struct.pack('<Q', base + registered_thunk)
position = 0
while True:
    position = data.find(needle, position)
    if position < 0:
        break
    if position >= 8:
        string_pointer = struct.unpack_from('<Q', data, position - 8)[0]
        if base <= string_pointer < base + pe.OPTIONAL_HEADER.SizeOfImage:
            name = pe.get_data(string_pointer - base, 100).split(b'\0')[0]
            if name and all(32 <= c < 127 for c in name):
                native_names.append(name.decode('ascii'))
    position += 1
functions = {}
for label, begin, end in [
    ('registered_native_thunk', 0x123C240, 0x123C2BF),
    ('rpc_wrapper', 0x1231A60, 0x1231A9E),
    ('native_handler_authority_branch', 0xB97950, 0xB97C60),
]:
    functions[label] = [
        {'rva': hex(i.address - base), 'instruction': f'{i.mnemonic} {i.op_str}'}
        for i in code.disasm(pe.get_data(begin, end - begin), base + begin)
    ]
report = {
    'exe': str(EXE),
    'sha256': hashlib.sha256(data).hexdigest(),
    'registered_native_function_names': native_names,
    'key_evidence': [
        'The repeated crash frame at RVA 0x123c2b4 belongs to the registered ClientStartRespawnTimer thunk.',
        'The native handler compares byte [controller+0xf0] to 3 at RVA 0xb97a52.',
        'When equal, the handler reaches the call to the same RPC wrapper at RVA 0xb97ba4.',
        'The RPC wrapper dispatches ProcessEvent at RVA 0x1231a8d.',
        'This matches the repeating observed native handler -> RPC wrapper -> ProcessEvent -> registered thunk cycle.',
        'The interpretation of the byte as the local actor Role and 3 as ROLE_Authority is consistent with UE4.24 actor layout and headers.',
    ],
    'functions': functions,
}
OUTPUT.write_text(json.dumps(report, indent=2), encoding='utf-8')
assert native_names == ['ClientStartRespawnTimer'], native_names
print(f'Native registration confirmed: {native_names[0]}; evidence saved to {OUTPUT}')
