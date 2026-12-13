"""Build the portable runtime package. No game installation or personal data."""
from pathlib import Path
import hashlib,json,re,zipfile
root=Path(__file__).resolve().parent
output=root/'dist/Foxhole-Offline-Sandbox.zip'
output.parent.mkdir(exist_ok=True)
files=[]
# Retired native builds and diagnostic modules must not creep back into releases.
scripts=root/'Mods/FoxholeOfflineExplorer/Scripts'
lua_files={p.name:p for p in scripts.glob('*.lua')}
required_lua=set();pending=['main.lua']
while pending:
    name=pending.pop()
    if name in required_lua or name not in lua_files: continue
    required_lua.add(name)
    pending.extend(re.findall(r"[a-zA-Z0-9_-]+\.lua",lua_files[name].read_text(encoding='utf-8')))
required_dll={name.lower() for module in required_lua for name in re.findall(r"[a-zA-Z0-9_-]+\.dll",lua_files[module].read_text(encoding='utf-8'))}
for name in ['Launch-Offline.cmd','Sandbox-Launcher.ps1','Launcher-Support.ps1','SandboxConfig.json','maps.json','REGIONS.txt','THIRD-PARTY-NOTICES.txt','Network-Isolation.ps1','Block-Sandbox-Network.cmd','Unblock-Sandbox-Network.cmd']:
    files.append((root/name,name))
files.append((root/'SHAREABLE-README.txt','README.txt'))
# Compressed Planner imports: save-dialogs runs planner-file.py with the Python named in planner-python.txt.
for name in ['planner-file.py','planner-python.txt']:
    files.append((scripts/name,'Mods/FoxholeOfflineExplorer/Scripts/'+name))
for folder,extensions in [('Mods',{'.lua','.dll','.json','.tsv'}),('runtime/UE4SS_v3.0.1',None),('runtime/VC-Runtime',{'.dll'}),('Paks',{'.pak'}),('docs',{'.md','.txt','.html','.csv','.json'})]:
    for path in sorted((root/folder).rglob('*')):
        if not path.is_file() or (extensions and path.suffix.lower() not in extensions): continue
        if path.name in {'runtime-recovery.lua','camera-view.json'} or '__pycache__' in path.parts: continue
        if path.parent==scripts and path.suffix=='.lua' and path.name not in required_lua: continue
        if path.parent==scripts and path.suffix=='.dll' and path.name.lower() not in required_dll: continue
        files.append((path,path.relative_to(root).as_posix()))
files.append((root/'runtime/vc_redist.x64.exe','runtime/vc_redist.x64.exe'))
# Each statically named Lua DLL dependency must be in the archive.
names={Path(name).name.lower() for _,name in files}
for path,name in files:
    if path.suffix=='.lua':
        for dep in re.findall(r"[a-zA-Z0-9_-]+\.dll",path.read_text(encoding='utf-8')):
            assert dep.lower() in names, f'{name}: missing {dep}'
config=json.loads((root/'SandboxConfig.json').read_text())
assert config['GameRoot']=='', 'Do not ship a machine-specific game folder'
assert config['OfflineRoot']=='OfflineClient'
def package_data(path, name):
    data = path.read_bytes()
    if name == 'SandboxConfig.json':
        config = json.loads(data)
        config['UE4SSDebugGui'] = False
        return (json.dumps(config, indent=2) + '\n').encode()
    if name == 'runtime/UE4SS_v3.0.1/UE4SS-settings.ini':
        settings = data.decode('utf-8')
        # Blueprint callbacks still use the VM hooks in this UE4SS build.
        for key, value in {
            'ConsoleEnabled': 0, 'GuiConsoleEnabled': 0, 'GuiConsoleVisible': 0,
            'EnableHotReloadSystem': 0, 'HookInitGameState': 0,
            'MaxMemoryUsageDuringAssetLoading': 50, 'EnableDumping': 0,
        }.items():
            settings, count = re.subn(rf'(?m)^{key} *=.*$', f'{key} = {value}', settings)
            assert count == 1, key
        settings = settings.replace('[Hooks]', '[Hooks]\nHookLoadMap = 0')
        return settings.encode()
    if name == 'runtime/UE4SS_v3.0.1/Mods/mods.txt':
        disabled = (
            'CheatManagerEnablerMod', 'ActorDumperMod', 'ObjectDumperMod',
            'ConsoleCommandsMod', 'ConsoleEnablerMod', 'SplitScreenMod', 'LineTraceMod',
        )
        return ''.join(f'{mod} : 0\n' for mod in disabled).encode()
    return data

RUNTIME_NOTE=(
    'Foxhole Offline Sandbox - runtime part\r\n\r\n'
    'This archive holds the parts that rarely change: UE4SS, the Visual C++ runtime\r\n'
    'and installer, and the loading-screen pak. It is not usable on its own.\r\n'
    'Extract it and Foxhole-Offline-Sandbox-Mod.zip into the same folder (both unpack\r\n'
    'to Foxhole-Offline-Sandbox\\), then follow README.txt from the mod archive.\r\n'
    'After a game update, normally only the mod archive needs replacing.\r\n')

def is_runtime(name):
    """Files that stay the same between mod releases (third-party runtime and assets)."""
    return name.startswith(('runtime/','Paks/')) or name=='THIRD-PARTY-NOTICES.txt'

def write_zip(output,entries,extra=()):
    manifest=[]
    with zipfile.ZipFile(output,'w',zipfile.ZIP_DEFLATED,compresslevel=9) as archive:
        for name,data in list(entries)+list(extra):
            archive.writestr('Foxhole-Offline-Sandbox/'+name,data)
            manifest.append(hashlib.sha256(data).hexdigest()+'  '+name)
        archive.writestr('Foxhole-Offline-Sandbox/SHA256SUMS'+('' if output==combined else '-'+output.stem.split('-')[-1].upper())+'.txt','\n'.join(manifest)+'\n')
    with zipfile.ZipFile(output) as archive:
        assert archive.testzip() is None
        assert not any('/OfflineClient/' in n or '/diagnostics/' in n for n in archive.namelist())
        sums=[n for n in archive.namelist() if '/SHA256SUMS' in n]
        assert len(sums)==1
        for line in archive.read(sums[0]).decode().splitlines():
            digest,name=line.split('  ',1)
            assert hashlib.sha256(archive.read('Foxhole-Offline-Sandbox/'+name)).hexdigest()==digest
    checksum=hashlib.sha256(output.read_bytes()).hexdigest()
    output.with_suffix('.zip.sha256').write_text(checksum+'  '+output.name+'\n')
    print(f'{output} ({output.stat().st_size/1048576:.1f} MiB; {len(manifest)} files); CRC and SHA256 verified')

combined=output
entries=[(name,package_data(path,name)) for path,name in files]
# Combined archive (shared directly) plus a split pair for hosts that flag executables:
# the runtime part rarely changes, so a game update only needs the mod part re-uploaded.
write_zip(combined,entries)
runtime=[e for e in entries if is_runtime(e[0])]
mod=[e for e in entries if not is_runtime(e[0])]
assert len(runtime)+len(mod)==len(entries) and runtime and mod
assert not any(n.lower().endswith(('.dll','.exe')) and not n.startswith('Mods/') for n,_ in mod), 'third-party binaries belong in the runtime part'
write_zip(output.with_name('Foxhole-Offline-Sandbox-Runtime.zip'),runtime,[('README-RUNTIME.txt',RUNTIME_NOTE.encode())])
write_zip(output.with_name('Foxhole-Offline-Sandbox-Mod.zip'),mod)
