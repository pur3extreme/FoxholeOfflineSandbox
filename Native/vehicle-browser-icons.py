"""Refresh the icon column of vehicle-browser.tsv from the installed game archive.

Column 6 holds the archive path of each vehicle's icon texture. The browser DLL looks the
path up in the pak index at runtime, so a game patch that moves data inside the pak does not
need this script; run it only when vehicles are added or an icon texture is renamed.
Columns 7-9 (width, height, format 1=DXT1 5=DXT5 2=BGRA8) are informational.

usage: python vehicle-browser-icons.py [path\\to\\War-WindowsNoEditor.pak] [--sheet out.png]
"""
import json, re, struct, sys
from pathlib import Path

root = Path(__file__).resolve().parents[1]
scripts = root / 'Mods/FoxholeOfflineExplorer/Scripts'
args = sys.argv[1:]
sheet = None
if '--sheet' in args: i = args.index('--sheet'); sheet = args[i + 1]; del args[i:i + 2]
pak_path = Path(args[0]) if args else root / 'OfflineClient/War/Content/Paks/War-WindowsNoEditor.pak'
# Blueprints whose icon is not referenced from their own package or a parent blueprint.
OVERRIDES = {
    'Mech': 'War/Content/Textures/Event/MechVehicleIcon.uasset',
    'MechW': 'War/Content/Textures/Event/MechWardenVehicleIcon.uasset',
}
IGNORE = ('HammerIcon', 'CouplingCarsIcon')
ENTRY_HEADER = 53  # serialized FPakEntry in front of each uncompressed, unencrypted v8 entry


def read_index(f):
    f.seek(0, 2); end = f.tell(); f.seek(end - 300); tail = f.read()
    at = tail.rfind(struct.pack('<I', 0x5A6F12E1))
    _, version, offset, size = struct.unpack_from('<IIqq', tail, at)
    if version != 8: raise SystemExit(f'pak version {version} is not supported')
    f.seek(offset); d = f.read(size); pos = 0

    def fstring():
        nonlocal pos
        n, = struct.unpack_from('<i', d, pos); pos += 4
        if n < 0: s = d[pos:pos - 2 * n].decode('utf-16-le')[:-1]; pos += -2 * n
        else: s = d[pos:pos + n - 1].decode('utf-8'); pos += n
        return s
    fstring(); count, = struct.unpack_from('<i', d, pos); pos += 4
    entries = {}
    for _ in range(count):
        name = fstring()
        off, sz, _, method = struct.unpack_from('<qqqI', d, pos); pos += 48
        if method:
            blocks, = struct.unpack_from('<I', d, pos); pos += 4 + 16 * blocks
        encrypted = d[pos]; pos += 5
        if not method and not encrypted: entries[name] = (off, sz)
    return entries


def texture(blob):
    """Return (data offset in blob, width, height, format) of the largest inline mip."""
    for m in re.finditer(rb'(?:\x08\x00\x00\x00PF_DXT([15])|\x0c\x00\x00\x00PF_B8G8R8A8)\x00', blob):
        if m.start() < 12: continue
        w, h, slices = struct.unpack_from('<iii', blob, m.start() - 12)
        if not (0 < w <= 4096 and 0 < h <= 4096 and slices == 1): continue
        fmt = int(m.group(1)) if m.group(1) else 2
        i = m.end() + 4; mips, = struct.unpack_from('<i', blob, i); i += 4
        for _ in range(mips):
            _, flags, count = struct.unpack_from('<iIi', blob, i); i += 24
            expected = w * h * 4 if fmt == 2 else ((w + 3) // 4) * ((h + 3) // 4) * (8 if fmt == 1 else 16)
            if not flags & 0x121 and count == expected: return i, w, h, fmt
            if not flags & 0x121: i += count
            i += 12; w, h = max(1, w >> 1), max(1, h >> 1)
        return None
    return None


def main():
    pak = open(pak_path, 'rb'); entries = read_index(pak)
    blob = lambda name: (pak.seek(entries[name][0] + ENTRY_HEADER), pak.read(entries[name][1]))[1]
    package = lambda p: p.replace('/Game/', 'War/Content/') + '.uasset'

    def icons(path, seen, faction):
        if path in seen or path not in entries: return None
        seen.add(path); b = blob(path)
        for found in dict.fromkeys(package(m.decode()) for m in re.findall(rb'/Game/Textures/UI/[A-Za-z0-9_/]+', b)):
            if not any(x in found for x in IGNORE) and found in entries: return found
        parents = [package(m.decode()) for m in re.findall(rb'/Game/Blueprints/Vehicles/[A-Za-z0-9_/]+', b)]
        parents = [p for p in dict.fromkeys(parents) if p != path and 'Component' not in p and 'Curve' not in p]
        parents.sort(key=lambda p: not Path(p).stem.endswith(faction))
        for p in parents:
            found = icons(p, seen, faction)
            if found: return found
        return None

    catalog = json.loads((scripts / 'vehicle-catalog.json').read_text())
    tsv = scripts / 'vehicle-browser.tsv'
    rows = [line.split('\t') for line in tsv.read_text(encoding='utf-8').splitlines()]
    assert len(rows) == len(catalog)
    decoded = []
    for row, vehicle in zip(rows, catalog):
        assert row[2] == vehicle['code']
        path = OVERRIDES.get(vehicle['code']) or icons(package(vehicle['class'].split('.')[0]), set(), vehicle['code'][-1])
        info = texture(blob(path)) if path else None
        if info: row[5:9] = [path, str(info[1]), str(info[2]), str(info[3])]; decoded.append((vehicle['code'], path, info))
        else: row[5:9] = ['', '0', '0', '0']; print('no icon:', vehicle['code'], path)
    tsv.write_text(''.join('\t'.join(r) + '\n' for r in rows), encoding='utf-8', newline='\n')
    print(f'{len(decoded)}/{len(rows)} vehicles have icons')
    if sheet: contact_sheet(blob, decoded)


def contact_sheet(blob, decoded):
    from PIL import Image
    cols = 12; out = Image.new('RGB', (cols * 72, ((len(decoded) + cols - 1) // cols) * 72), (32, 32, 32))
    for n, (_, path, (at, w, h, fmt)) in enumerate(decoded):
        b = blob(path)
        if fmt == 2: img = Image.frombytes('RGBA', (w, h), b[at:at + w * h * 4], 'raw', 'BGRA')
        else: img = Image.frombytes('RGBA', (w, h), b[at:], 'bcn', 1 if fmt == 1 else 3)
        bg = Image.new('RGBA', img.size, (32, 32, 32, 255)); bg.alpha_composite(img)
        out.paste(bg.convert('RGB').resize((64, 64)), ((n % cols) * 72 + 4, (n // cols) * 72 + 4))
    out.save(sheet)


if __name__ == '__main__':
    main()
