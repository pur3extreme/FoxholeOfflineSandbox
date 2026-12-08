"""Build an offline reference from the available Unreal reflection snapshot."""
import collections
import html
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent
SOURCE = Path(r'E:\Foxhole\OfflineClient\War\Binaries\Win64\UUU_ObjectsDump.txt')
rows = []
properties = []
line_re = re.compile(r'^\[\d+\]\s+[0-9A-Fa-f]+\s+(\w+)\s+(.+?)\s*$')
for line_number, line in enumerate(SOURCE.read_text(errors='replace').splitlines(), 1):
    match = line_re.match(line)
    if not match:
        continue
    kind, path = match.groups()
    if kind == 'Function':
        owner, name = path.rsplit('.', 1)
        rows.append(dict(path=path, owner=owner, name=name, module=path.split('.')[0],
                         line=line_number, parameters=[]))
    elif kind.endswith('Property'):
        properties.append((path, kind))

for row in rows:
    row['source'] = 'Historical object dump'
RUNTIME = Path(r'E:\Foxhole\OfflineClient\War\Binaries\Win64\UE4SS.log')
known_paths = {row['path'] for row in rows}
runtime_added = 0
if RUNTIME.exists():
    for line_number, line in enumerate(RUNTIME.read_text(errors='replace').splitlines(), 1):
        match = re.search(r'Current native function: Function /Script/(\S+)', line)
        if not match:
            continue
        path = match.group(1).replace(':', '.')
        if path in known_paths:
            continue
        known_paths.add(path)
        owner, name = path.rsplit('.', 1)
        rows.append(dict(path=path, owner=owner, name=name, module=path.split('.')[0], line=line_number,
                         source='Current runtime log (parameter metadata unavailable)', parameters=[]))
        runtime_added += 1
by_path = {row['path']: row for row in rows}
for path, kind in properties:
    if '.' not in path:
        continue
    parent, name = path.rsplit('.', 1)
    if parent in by_path:
        by_path[parent]['parameters'].append(dict(name=name, type=kind))

KNOWN = {
 'ClientAllowHammerToBuildAll': ('Requests the client-side build-all hammer setting. In this standalone mod, recursive re-entry must be guarded. Unlocking the faction tech actors was also necessary before the catalog became selectable.', 'Observed in explorer testing'),
 'ServerBuildStructure': ('Submits a structure placement request with the selected code, transform and placement data. The copied client validates requests but did not create structures; the explorer supplies a local spawn after successful validation.', 'Observed in explorer testing'),
 'ClientStartRespawnTimer': ('Starts the client respawn-timer flow. The explorer intercepts this flow during local spawn recovery; its complete native behavior has not been established.', 'Explorer integration; incomplete native behavior'),
 'OnRep_UniformType': ('Refreshes state associated with a replicated uniform type. Calling it made the assigned uniform visible, but did not initialize backpack slots in the copied client.', 'Observed in explorer testing'),
 'OnRep_EquipmentItemHolderItems': ('Refreshes state associated with the replicated equipment-item array. Used after assigning the uniform or hammer to existing equipment slots.', 'Observed in explorer testing'),
 'OnRep_IsEquipped': ('Refreshes the component state associated with the equipped flag. Used when initializing the native hammer component.', 'Observed in explorer testing'),
 'ServerTakePickup': ('Requests taking a pickup. Guarding recursive re-entry prevented the observed stack overflow, but the request did not deliver starter items in this standalone setup.', 'Observed in explorer testing'),
 'GetHitResultUnderCursor': ('Traces under the mouse cursor. Explorer deletion reads the completed native output buffer directly because the Lua post-hook copies contained zeroed hit data.', 'Observed in explorer testing'),
 'DeprojectMousePositionToWorld': ('Converts the mouse position to a world-space ray origin and direction. The explorer uses completed native outputs for its deletion fallback.', 'Observed in explorer testing'),
}

def words(name):
    name = re.sub(r'([a-z0-9])([A-Z])', r'\1 \2', name)
    name = re.sub(r'([A-Z])([A-Z][a-z])', r'\1 \2', name)
    return name.replace('_', ' ').strip()

def explain(row):
    name = row['name']
    # Observations apply to the actual native API, not unrelated Blueprint namesakes.
    if name in KNOWN and row['module'] in ('War', 'Engine'):
        return KNOWN[name]
    if name.startswith('OnRep_'):
        return ('Replication notification for ' + words(name[6:]) + '. Usually refreshes local state after that property changes; exact side effects are unknown.', 'Inferred from naming')
    for prefix, description in (
        ('Server', 'Server-directed request concerning {}. The name alone does not establish RPC flags, validation or a working standalone implementation.'),
        ('Client', 'Client-directed operation concerning {}. Exact delivery requirements and side effects are not present in this dump.'),
        ('Multicast', 'Operation named as a multicast concerning {}. Actual network flags and recipients are not recorded in this dump.'),
        ('Can', 'Checks whether {} is allowed or possible. The exact requirements are unknown.'),
        ('Is', 'Queries whether {} holds. The exact predicate is unknown.'),
        ('Has', 'Queries whether the owner has {}. The exact predicate is unknown.'),
        ('Get', 'Retrieves or computes {}. Consult the recorded properties for available result fields; exact semantics are unknown.'),
        ('Set', 'Changes {} on the owner or supplied target. Required callbacks and authority conditions are unknown.'),
        ('On', 'Event handler or notification concerning {}. The trigger and side effects are unknown.'),
        ('Receive', 'Receives a callback concerning {}. The event payload is listed where exposed.'),
        ('Update', 'Updates {}. The calculation and timing requirements are unknown.'),
        ('Play', 'Starts playback or an effect concerning {}. Exact assets and conditions are unknown.'),
        ('Stop', 'Stops {}. Exact cleanup behavior is unknown.'),
        ('Begin', 'Begins {}. Required prior state is unknown.'),
        ('End', 'Ends {}. Exact cleanup behavior is unknown.'),
        ('Create', 'Creates {}. Ownership and lifetime requirements are unknown.'),
        ('Destroy', 'Destroys or removes {}. Exact scope is unknown.'),
        ('Remove', 'Removes {}. Exact scope is unknown.'),
        ('Add', 'Adds {}. Exact ownership and registration behavior are unknown.'),
        ('Handle', 'Handles {}. The triggering event and side effects are unknown.'),
        ('Try', 'Attempts {}. Success conditions are unknown.'),
    ):
        if name.startswith(prefix) and len(name) > len(prefix):
            return description.format(words(name[len(prefix):])), 'Inferred from naming'
    return ('Name suggests: ' + words(name) + '. This snapshot provides no implementation or documentation; its behavior has not been verified.', 'Unknown; name interpretation only')

for row in rows:
    row['description'], row['evidence'] = explain(row)
rows.sort(key=lambda row: row['path'].casefold())
counts = collections.Counter(row['module'] for row in rows)
metadata = dict(source=str(SOURCE), snapshot_note='Available dump file last modified 2025-11-26; not a fresh dump of the current executable.',
                total_functions=len(rows), war_functions=counts['War'])
(ROOT / 'foxhole-functions.json').write_text(json.dumps(dict(metadata=metadata, functions=rows), indent=2), encoding='utf-8')

intro = f'''# Foxhole exposed function help

This reference contains **{len(rows):,} unique reflected functions**, including **{counts['War']:,} Foxhole `War` functions**. It includes every function in the available object dump plus {runtime_added} additional functions identified in the current runtime log. The HTML file includes engine, plugin and loaded Blueprint functions as well. This Markdown file lists the Foxhole native module.

Source: `{SOURCE}`. The available dump was last modified **November 26, 2025**. It is a historical reflection snapshot, so it cannot establish complete coverage of the current executable or unloaded assets. Non-reflected C++ functions are not included.

Descriptions marked **Observed** summarize explorer testing. Other descriptions are explicitly inferred from names or unknown; they are not recovered source-code documentation. Parameter property types are recorded exactly as exposed. The dump does not provide underlying struct/object/enum types, argument direction flags, default values, RPC flags or a reliable callable argument order. Listed properties are in dump order, not a verified function signature. `ReturnValue` denotes the named result property; other fields may include inputs or outputs. Functions inherited from Engine appear under their declaring owner in the HTML reference.

Open [foxhole-functions.html](foxhole-functions.html) for full-text search, owner/module filters and the complete catalog. [foxhole-functions.json](foxhole-functions.json) is the machine-readable version. Run `python generate_function_help.py` to regenerate these files from the source dump.

'''
lines = [intro]
for owner in sorted({row['owner'] for row in rows if row['module'] == 'War'}):
    lines.append(f'## {owner}\n')
    for row in rows:
        if row['owner'] != owner:
            continue
        lines.append(f"### {row['name']}\n\n{row['description']}\n\nEvidence: **{row['evidence']}**. Source: {row['source']}, line {row['line']}.\n")
        if row['path'] == 'War.SimPlayerController.ServerBuildStructure':
            lines.append('Parameter values: [StructureCodeName reference](STRUCTURE-CODE-NAMES.md).\n')
        if row['parameters']:
            lines.append('| Exposed property | Reflection type |\n| --- | --- |')
            lines.extend(f"| `{p['name']}` | `{p['type']}` |" for p in row['parameters'])
            lines.append('')
        else:
            lines.append('No parameter properties were recorded for this function.\n')
(ROOT / 'FOXHOLE-FUNCTIONS.md').write_text('\n'.join(lines), encoding='utf-8')

payload = json.dumps(rows, ensure_ascii=True).replace('<', '\\u003c').replace('>', '\\u003e').replace('&', '\\u0026')
page = '''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Foxhole exposed function help</title>
<style>body{font:16px/1.5 system-ui;margin:0;background:#111820;color:#e4e9ef}header,main{max-width:1100px;margin:auto;padding:24px}header{padding-bottom:10px}h1{margin:0}p{color:#bac7d3}a{color:#8dc8ff}label{display:inline-flex;flex-direction:column;gap:4px;margin:8px 12px 8px 0}input,select,button{font:inherit;padding:9px;background:#1d2b38;color:#fff;border:1px solid #587084;border-radius:5px}input{width:min(60vw,580px)}article{padding:18px;border:1px solid #33485a;border-radius:6px;margin:12px 0;background:#18232e}h2{font-size:18px;overflow-wrap:anywhere;margin:0}small{color:#a9b8c7}table{border-collapse:collapse;width:100%;margin-top:12px}td,th{text-align:left;padding:6px 10px;border-bottom:1px solid #33485a}code{overflow-wrap:anywhere}nav{display:flex;align-items:center;gap:15px}#count{display:block;margin:12px 0}.note{border-left:3px solid #d0ae68;padding-left:16px}</style>
<header><h1>Foxhole exposed function help</h1><p>TOTAL reflected functions Â· WARCOUNT in Foxholeâ€™s War module Â· fully offline</p>
<p class="note">Historical snapshot: available dump dated November 26, 2025. Every function in that dump is included, alongside additional names found in the current runtime log. This does not prove complete coverage of the current game. Name-based descriptions are labeled as inferred. Unreflected C++ functions and unloaded assets are outside this catalog.</p>
<details><summary>How to read this reference</summary><p>Properties are in dump order, not verified call order. Underlying object/struct/enum types, input/output flags, RPC flags and default arguments are unavailable. ReturnValue is the named result field. Engine functions inherited by Foxhole classes are listed under their declaring Engine owner. A function name alone does not establish the authority or initialization needed to call it.</p><p>Observed descriptions summarize this explorerâ€™s tests. Inferred descriptions explain naming conventions; they do not claim recovered implementation details.</p></details>
<label>Search function, owner, parameter or description<input id="q" type="search" placeholder="e.g. ServerBuildStructure, hammer, BuildSite" autofocus></label>
<label>Module<select id="module"><option value="War">War â€” Foxhole native</option><option value="">All modules</option></select></label>
<label>Owner<select id="owner"><option value="">All owners</option></select></label>
<p><a href="FOXHOLE-FUNCTIONS.md">Foxhole Markdown</a> Â· <a href="foxhole-functions.json">Full JSON catalog</a> | <a href="STRUCTURE-CODE-NAMES.md">StructureCodeName values</a></p><output id="count" aria-live="polite"></output></header>
<main><nav><button id="prev">Previous</button><span id="page"></span><button id="next">Next</button></nav><section id="results"></section></main>
<script>const rows=PAYLOAD;const $=id=>document.getElementById(id);let page=0;const size=40;const esc=s=>String(s).replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
for(const m of [...new Set(rows.map(r=>r.module))].sort()){if(m==='War')continue;const o=document.createElement('option');o.value=m;o.textContent=m;$('module').append(o)}
function owners(){const m=$('module').value;$('owner').replaceChildren(new Option('All owners',''));for(const n of [...new Set(rows.filter(r=>!m||r.module===m).map(r=>r.owner))].sort())$('owner').add(new Option(n,n))}
function render(){const query=$('q').value.trim().toLowerCase().split(/\\s+/).filter(Boolean);const m=$('module').value,o=$('owner').value;const found=rows.filter(r=>(!m||r.module===m)&&(!o||r.owner===o)&&query.every(q=>JSON.stringify(r).toLowerCase().includes(q)));page=Math.min(page,Math.max(0,Math.ceil(found.length/size)-1));$('count').textContent=found.length.toLocaleString()+' matching functions';$('page').textContent='Page '+(page+1)+' of '+Math.max(1,Math.ceil(found.length/size));$('prev').disabled=page===0;$('next').disabled=(page+1)*size>=found.length;
$('results').innerHTML=found.slice(page*size,(page+1)*size).map(r=>'<article><h2><code>'+esc(r.path)+'</code></h2><small>'+esc(r.evidence)+' Â· dump line '+r.line+'</small><p>'+esc(r.description)+'</p>'+(r.parameters.length?'<table><tr><th>Exposed property</th><th>Reflection type</th></tr>'+r.parameters.map(p=>'<tr><td><code>'+esc(p.name)+'</code></td><td>'+esc(p.type)+'</td></tr>').join('')+'</table>':'<small>No parameter properties recorded.</small>')+'</article>').join('')||'<p>No matches. Try All modules or a shorter search.</p>'}
$('q').oninput=()=>{page=0;render()};$('module').onchange=()=>{page=0;owners();render()};$('owner').onchange=()=>{page=0;render()};$('prev').onclick=()=>{page--;render()};$('next').onclick=()=>{page++;render()};owners();render();</script></html>'''
(ROOT / 'foxhole-functions.html').write_text(page.replace('PAYLOAD', payload).replace('TOTAL', f'{len(rows):,}').replace('WARCOUNT', str(counts['War'])), encoding='utf-8')
assert len(rows) == len(by_path), 'Duplicate function paths require review'
assert all(row['description'] and row['evidence'] for row in rows)
print(f'Generated {len(rows)} functions, {counts["War"]} War functions, {sum(len(r["parameters"]) for r in rows)} parameter properties.')
