FOXHOLE OFFLINE SANDBOX

1. Extract the entire ZIP into a writable folder. If you downloaded the split
   release, extract both Foxhole-Offline-Sandbox-Runtime.zip and
   Foxhole-Offline-Sandbox-Mod.zip into the same folder. After a game update
   only the Mod archive usually changes; extract it over the existing folder.
2. Optionally edit SandboxConfig.json in Notepad.
3. Double-click Launch-Offline.cmd. No command-line arguments are needed.

Foxhole must already be installed through Steam. The launcher finds Steam's
registered installation and all its library folders. If it cannot find Foxhole,
a folder picker asks for the Foxhole installation folder containing War. The
chosen folder is remembered in SandboxConfig.json.

The first launch copies the game into OfflineClient beside the launcher. Allow
enough free disk space for a second full installation. Subsequent launches reuse
that copy without copying Steam updates. The Steam installation is not modified. Keep all ZIP files together;
do not copy only the CMD file. Launching directly from inside the ZIP will fail.

CONFIGURATION (takes effect on next launch)
StartingRegion: a region name from REGIONS.txt, e.g. DeadlandsHex or AcrithiaHex.
Faction: Colonial or Warden.
GameRoot: leave empty for Steam discovery; optionally enter the installed game
folder. JSON Windows paths need doubled backslashes, or use forward slashes.
OfflineRoot: defaults to OfflineClient, relative to this extracted folder.
An absolute path can be used to put the separate copy on another drive.

UE4SS, the mod, native adapters, app-local Microsoft runtime DLLs, and the sandbox
loading artwork are included. The Airborne loading/menu wallpaper is replaced
with sandbox artwork; its separate Airborne logo is hidden. Other themes remain unchanged. No Python, Visual Studio, PowerShell 7, separate
UE4SS install, administrator rights to run the game, or system execution-policy change is needed.
Launch-Offline.cmd uses Windows PowerShell with a process-only policy bypass.
If Microsoft runtime repair is needed, runtime/vc_redist.x64.exe is also included.

This package supports the exact Foxhole executable used to build its adapters
(verified by the shipping executable SHA-256). Other versions are refused before
copying or launching. A compatible existing sandbox copy launches even after Steam updates.

CONTROLS
B: build menu. Left-click: finished structure. P: blueprint. Right-click: rotate.
Delete: remove a sandbox-placed object. E: building upgrades. I: stockpile editor.
Q: enter/exit vehicle. Shift+Q: click a seat in the occupied vehicle or the vehicle under the cursor. Ctrl+1..9: switch seats. R: reload. Insert: console-selected vehicle.
Left and Right arrows toggle the corresponding engine direction at a large ship helm.
T: vehicle icon browser with faction filters and Tanks/Boats/Planes/Trains/Other tabs.
Vehicle ghost: left-click places; Q/E rotate; hold right mouse and move the cursor to rotate in place; Escape cancels.
Trains snap to compatible rails; red ghosts cannot be placed. Both bogies need valid track.
Y: couple/decouple stopped adjacent train cars at the cursor.
Console spawning remains: foxvehicles [filter], foxvehicle CODE [heading], then Insert.
removeall removes all placed structures and blueprints in the current region.
Ctrl+Z undoes a structure or vehicle placement, Delete action, or whole import. Ctrl+Shift+Z redoes it. History is per region session.
F2: free/follow camera. Middle mouse: follow-camera yaw orbit or detached-camera look. Wheel: follow zoom or detached-camera height (1 m/notch).
In vehicles, Ctrl+wheel zooms the follow camera. In aircraft, plain wheel adjusts throttle.
M: map. Middle-click map: teleport, including travel to another region.
F5/F6: select/load region. Home: hide a stuck loading screen.
Ctrl+S / Ctrl+O: save/load buildings and vehicles. Ctrl+Shift+S / Ctrl+Shift+O: Planner export/import.
On foot: 1 hammer, 2 Fiddler, 3 Cutler, 4 Greyhound rifle, 5 sniper, 6 Hydra,
7 Harpa, 8 sticky bomb. Ctrl+P: toggle zombie waves.
All sandbox hotkeys are configurable in SandboxConfig.json under Hotkeys.
See docs/HOTKEYS.md for names, chords and live reload, plus the other feature documentation.

Use the copied standalone sandbox. Do not install these files into the Steam
client or use them on a live server. The launcher requires the copied client network isolation rules.
Personal saves and game files are not included in this ZIP.

Troubleshooting: close Foxhole before launching the package. Startup and the
initial game copy can take several minutes. For errors, inspect the console,
OfflineClient/War/Binaries/Win64/UE4SS.log and OfflineClient/OfflineUser/Saved/Logs.

NETWORK ISOLATION
The launcher requires Windows Firewall blocks for both copied sandbox executables
by default. Adding the four inbound/outbound rules requires a one-time Windows
administrator approval. The game itself runs without elevation. Steam and the
normal installed game are not blocked. If firewall checks fail, launch is refused.
Block-Sandbox-Network.cmd applies the rules; Unblock-Sandbox-Network.cmd removes
only this copy's rules. To intentionally use the sandbox without these blocks,
set RequireNetworkIsolation to false in SandboxConfig.json as well. Moving the
copy requires new path-specific rules; old rules can be removed through Windows
Firewall's Foxhole Offline Sandbox group. These rules isolate game networking;
they do not disable Steam sign-in or constitute a guarantee against any ban.

PERFORMANCE
See docs/PERFORMANCE.md for the periodic tasks and profiling instructions.
F12 -> foxprofile 30 captures Lua callback costs for 30 seconds.
