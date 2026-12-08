"""Extract code-name candidates without confusing asset names with FName values."""
import csv
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent
SOURCE = Path(r'E:\Foxhole\StructureAssemblies\structures.json')
RAW = SOURCE.parent / 'Raw'
catalog = json.loads(SOURCE.read_text(encoding='utf-8'))['structures']
assert all(entry.get('code') for entry in catalog)
assert len({entry['code'] for entry in catalog}) == len(catalog)
catalog.sort(key=lambda entry: entry['code'].casefold())
codes = {entry['code'] for entry in catalog}

raw_codes = {}
for path in sorted(RAW.glob('*.json')):
    for obj in json.loads(path.read_text(encoding='utf-8-sig')):
        props = obj.get('Properties', {})
        code = props.get('CodeName')
        if not obj.get('Name', '').startswith('Default__') or not isinstance(code, str) or not code:
            continue
        display = props.get('DisplayName', {})
        display = display.get('SourceString', '') if isinstance(display, dict) else str(display)
        raw_codes.setdefault(code, []).append(dict(asset=path.stem, display_name=display,
                                                    source=str(path), default_object=obj['Name']))

def safe(text):
    return str(text or '').replace('|', '\\|').replace('\n', ' ')

lines = ['# ServerBuildStructure — StructureCodeName values', '',
         '`StructureCodeName` is an Unreal `FName`, not an enum or a Blueprint asset path. '
         'Use the structure default’s `CodeName`: for example, `StorageBox`, not `BPStorageBox` or `BPStorageBox_C`. '
         'In UE4SS Lua, construct it as `FName("StorageBox")`.', '',
         f'The primary list contains **{len(catalog)} structure-catalog candidates** extracted from `{SOURCE}`. '
         'Catalog membership does not prove that every entry can be placed directly by this RPC: upgrades, connectors, '
         'faction/tech requirements, location checks, and loaded assets can affect acceptance. '
         'Finished storage-box placement has been observed in the explorer. The full list has not been runtime validated.', '',
         '[Plain code list](structure-code-names.txt) · [CSV with names and categories](structure-code-names.csv) · '
         '[All raw CodeName exports, with catalog membership](structure-code-names-all-raw.json)', '',
         '## Structure catalog', '',
         '| StructureCodeName | Display name | Category | Build category | Asset |',
         '| --- | --- | --- | --- | --- |']
for entry in catalog:
    lines.append('| ' + ' | '.join([f"`{safe(entry['code'])}`", safe(entry.get('name')),
                                   safe(entry.get('category')), safe(entry.get('buildCategory')),
                                   f"`{safe(entry['id'])}`"]) + ' |')

additional = sorted(set(raw_codes) - codes, key=str.casefold)
lines += ['', '## Additional raw exports — not confirmed build-request values', '',
          f'These **{len(additional)} additional code names** occur on class defaults in the raw assembly exports '
          'but are absent from the primary structure catalog. They include destroyed/breached variants, build sites, '
          'pickups and other internal objects. Their presence here does **not** establish that `ServerBuildStructure` accepts them.', '',
          '| Raw CodeName | Exported asset(s) |', '| --- | --- |']
for code in additional:
    lines.append(f"| `{safe(code)}` | " + ', '.join(f"`{safe(row['asset'])}`" for row in raw_codes[code]) + ' |')

(ROOT / 'STRUCTURE-CODE-NAMES.md').write_text('\n'.join(lines) + '\n', encoding='utf-8')
(ROOT / 'structure-code-names.txt').write_text('\n'.join(entry['code'] for entry in catalog) + '\n', encoding='utf-8')
with (ROOT / 'structure-code-names.csv').open('w', newline='', encoding='utf-8-sig') as stream:
    writer = csv.writer(stream)
    writer.writerow(['StructureCodeName', 'DisplayName', 'Category', 'BuildCategory', 'BlueprintAsset', 'Source'])
    for entry in catalog:
        writer.writerow([entry['code'], entry.get('name', ''), entry.get('category', ''),
                         entry.get('buildCategory', ''), entry['id'], entry.get('source', str(SOURCE))])
(ROOT / 'structure-code-names-all-raw.json').write_text(json.dumps(dict(
    source=str(RAW), note='Raw defaults are not proof of RPC acceptance.',
    values=[dict(code=code, in_structure_catalog=code in codes, exports=raw_codes[code])
            for code in sorted(raw_codes, key=str.casefold)]), indent=2), encoding='utf-8')
assert codes.issubset(raw_codes), 'Catalog values missing from the raw source require review'
print(f'Wrote {len(catalog)} catalog values and {len(additional)} additional unverified raw values.')
