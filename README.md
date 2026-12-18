# Build Instructions

Build on Windows from the x64 Native Tools Command Prompt for Visual Studio 2022. Install the Desktop development with C++ workload and Windows SDK, then run:

Build-Source.cmd
The script builds the native DLLs into the mod's Scripts directory. Historical vehicle and world DLL names are generated from the available current source. This is a compatibility build, and those substitutions require in-game verification.

To run locally, download UE4SS v3.0.1 from its official release and extract it into runtime/UE4SS_v3.0.1 so it contains UE4SS.dll, dwmapi.dll and UE4SS-settings.ini. Install the official x64 Visual C++ Redistributable. Double-click Launch-Offline.cmd outside the Foxhole installation. The launcher checks the pinned Foxhole executable and creates a separate client.

UE4SS v3.0.1
Microsoft Visual C++ Redistributable
The game, redistributables, compiled files and loading-screen PAK are external to this source tree.

# Foxhole Offline Explorer — experimental UE4SS mod

This package attempts to open Foxhole's cooked regions in the original engine using
`/Script/Engine.GameModeBase`, with its default flying pawn. It contains 55 local
map paths read from E:\Foxhole\all-files.txt, rather than guessed region names.
The installed game's UUU object dump confirms the reflected functions and
properties used by the mod. This is an initial implementation, **not a verified
Foxhole compatibility port**. Runtime injection, map startup, streaming, and camera
input have not been validated in the client. Cooked level scripts may still depend
on War-specific game rules or server state. Server-built structures and live war
state will not be reconstructed.

## Run

Close Foxhole. Double-click Launch-Offline.cmd, or run this in CMD:

```cmd
"E:\Foxhole\UE4SSOfflineExplorer\Launch-Offline.cmd"
```

The first run copies the installed game into E:\Foxhole\OfflineClient, requiring
space for another full installation. It leaves the Steam installation unchanged.
It installs the bundled official UE4SS 3.0.1 runtime and this single Lua mod into
that copy. The CMD launcher uses the built-in Windows PowerShell helper with a process-only execution-policy bypass; no policy change, PowerShell 7 installation, or administrator rights are required. It does not configure Windows Firewall or disable Steam. Network access is not blocked.

On later runs the launcher compares the Steam executable with the offline copy.
When Steam has a different build that the mod supports (Steam build 27386789),
it mirrors Steam over the offline copy in place, keeping
OfflineUser (settings and saves), then reinstalls UE4SS and the mod. An
unsupported Steam build leaves the offline copy alone. `-CheckClientUpdate`
reports what would happen without changing anything; `-SkipClientUpdate` keeps
the current copy for that run.

For preparation without starting the client:

```cmd
"E:\Foxhole\UE4SSOfflineExplorer\Launch-Offline.cmd" -PrepareOnly
```

Use `-GameRoot`, `-OfflineRoot`, or `-Map` to customize paths or choose a map from
maps.json. Never run this mod in the normal Steam install. The Lua entry point is
disabled without the launcher environment marker. Every world-changing operation
checks the active viewport world's NetDriver and refuses a networked world; this
keeps the exploration operations limited to local worlds.

## Controls

Native building is under investigation, not implemented: see NATIVE-BUILDING.md.
F10 reports initialization prerequisites. Native-mode loading is disabled in
normal launches after an observed stack-overflow crash in a live test.

- F5 / Shift+F5: select next / previous map (selection is printed to UE4SS console).
- F6: load the selected map locally with engine default game rules.
- F7: enable collision-free flight once the region has loaded.
- WASD + mouse: fly and look; E/Q: up/down (engine DefaultPawn bindings).
- F8: print camera position in Unreal centimeters.
- UE console commands, if available: `foxmap` lists maps; `foxmap 1` loads map 1;
  `foxspeed 8000` changes flight speed; `foxgoto 0 0 10000` teleports the flying pawn.

Map changes are explicit to avoid travel during loading. Press F7 again after
each map change. If a region loads behind menus or lacks a pawn, collect logs;
the package does not patch game-specific initialization or remove UI blindly.

## Diagnostics and validation

The launcher writes `steam_appid.txt` (505460) beside the copied executable so
Steam does not redirect a direct launch into the original installation. Steam
must still be running with access to Foxhole. This follows Valve's documented
development launch behavior: https://partner.steamgames.com/doc/api/steam_api
The launcher now reports an error if the copied process exits within eight seconds.

Look for UE4SS.log beside the offline executable and game logs beneath the offline
user directory. If UE4SS cannot initialize or crashes before the mod's Ready
message, Foxhole needs a build-specific loader/signature compatibility investigation.
No guessed offsets, executable patches, anti-cheat changes, or authentication
patches are included. UE4SS 3.0.1 is the upstream stable release fetched for this
package; a newer experimental build may be necessary, but is not validated here.

Host-side tests: `python E:\Foxhole\UE4SSOfflineExplorer\tests\test_mod.py`
(requires lupa). These exercise authorization, offline refusal, map loading,
camera operations, and invalid inputs using mocked Unreal objects. They do not
prove UE4SS ABI compatibility or successful map rendering.

Deadlands native travel, terrain spawning, and character survival have been tested in the copied client. Native building placement remains unverified.

## Upstream runtime

Source/release: https://github.com/UE4SS-RE/RE-UE4SS/releases/tag/v3.0.1

Original archive: runtime/UE4SS_v3.0.1.zip

SHA256: 4B47D4BCEDDD2F561A4E395BFA00924CCFC945AF576A2D0C613E6537846C57EC

Lua API documentation: https://docs.ue4ss.com/lua-api.html

The bundled runtime is upstream software with its own license:
https://github.com/UE4SS-RE/RE-UE4SS/blob/v3.0.1/LICENSE

No Foxhole game assets are bundled in this mod package.



Native building mode is the default: double-click `Launch-Offline.cmd`; no command-line arguments are required.
Startup can take several minutes, followed by automatic local map travel.

- F2: toggle angled overhead follow and free exploration camera.
- F3: initialize and equip the primary hammer again.
- Free camera: WASD moves horizontally; Q/E rotates; the wheel raises/lowers the camera. Hold middle mouse to look (also while building), Shift for movement speed.
- Free-camera rotation pauses while a building placement preview is active, leaving right-click available to rotate the building.
- Entering free camera stands the on-foot character up and disables crouch/prone actions (including C/V bindings). Returning to the follow camera restores normal stance controls.
- B or F4: native build menu. F4 also restores overhead view.
- During placement: left-click finished structure; P places a construction blueprint; right-click rotates.
- Delete: remove a sandbox-spawned vehicle, placed structure, or blueprint under the cursor while the map is closed. Vehicles take priority. Region structures (including restored runways) and occupied vehicles are protected.
- F5 / Shift+F5: select region; F6: load it; F9: explicitly reload the selected region; F7: recover character input and overhead view.
- Open M and middle-click a map location to teleport. Clicking another region loads that region, restores the local player/equipment/build rules, then teleports to the selected point once terrain is available. Delete removes structures only while the map is closed. Map coordinates and region identification come from the game's native map conversion. Restart the client after installing this update.
- F10: log native character, faction and inventory diagnostics.

The native character stays possessed in both camera modes. Startup assigns a soldier uniform and equips the primary hammer. Startup and F4 initialize the missing faction tech trees and unlock research, then allow the hammer for loaded structures. The user confirmed build-menu selection works with this initialization. Native placement and collision checks are preserved. Backpack slots remain missing, and completed construction is not verified.
Local loading recovery uses the current `ClientBorderTravelComplete` callback,
then resets travel status and requests the HUD. A terrain-based spawn and cleared
fall velocity prevent the original fatal fall in Deadlands.



## Function reference

Open [the searchable function help](docs/foxhole-functions.html) for all 7,850 reflected functions identified in the available dump and current runtime log. [The Foxhole Markdown reference](docs/FOXHOLE-FUNCTIONS.md) contains the 1,007 War-module functions. Descriptions identify observed behavior versus name-based inference; the historical dump is not complete coverage of the current executable.


Building saves: Ctrl+S opens Save; Ctrl+O opens Load. See [building save help](docs/BUILDING-SAVES.md). Creation order is preserved; loading replaces only tracked explorer buildings in the matching map.



Structure upgrades: press E over an existing structure while the build menu is closed and no placement ghost is active. Select an upgrade in the native menu to replace it locally while preserving its position, rotation, and save creation order. Right-click continues to rotate during placement.

- I over a building opens its inventory and disables hammer upgrade mode. Hover a stockpile resource until its tooltip appears, then click to set 0�maximum; the default is one quarter of available capacity. Stockpile item quantities are included in building saves.
- Q over a vehicle enters it; Q while seated exits. E over a building opens its upgrade menu or facility inventory when not placing a structure. Opening a building upgrade menu automatically sets the equipped hammer to upgrade mode, without toggling it back if already selected.


On-foot follow-camera loadout: **1** Hammer, **2** loaded Fiddler,
**3** loaded Cutler Launcher 4, **4** loaded Booker Greyhound Model 910,
**5** loaded Clancy-Raca M4, **6** Hydra�s Whisper (large item).
Aim with right mouse and fire with left mouse. Selecting a gun fills its native magazine.
These bindings are suspended in free camera, vehicles, map, placement and upgrade menus;
Ctrl+number remains native vehicle seat switching.

On-foot weapon additions: **7** equips an A3 Harpa Fragmentation Grenade;
**8** equips an Anti-Tank Sticky Bomb. Aim at the ground with the cursor, hold
left-click, then release to throw. A fresh grenade is equipped after each
successful throw; switching equipment cancels the pending replacement.
Cutler shots now create the native RPG projectile and consume their loaded round.
Hold left-click with Hydra equipped to deploy its native explosive; releasing early cancels deployment.
These standalone paths use the game's weapon/explosion assets; grenades use a
five-second fuse. Re-selecting a numbered firearm reloads its magazine.


### Foxhole Planner layouts

Ctrl+Shift+S exports a Planner-compatible JSON file. Ctrl+Shift+O imports Planner JSON or .plan files into a movable group ghost. Move the mouse, use Q/E or right-click to rotate, left-click to place, or Escape to cancel. Import adds to the existing layout and preserves creation order. See [Planner layout exchange](docs/FOXHOLE-PLANNER.md) for height controls, supported structures and format details.

