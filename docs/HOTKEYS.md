# Configurable hotkeys

Edit the `Hotkeys` object in `SandboxConfig.json` beside Launch-Offline.cmd. All sandbox shortcuts and custom camera/preview controls have named entries and retain their existing defaults. Missing entries use the defaults in `Mods/FoxholeOfflineExplorer/Scripts/hotkey-defaults.json`.

Examples:

```json
"Hotkeys": {
  "VehicleMenu": "T",
  "TrainCoupling": "Y",
  "VehicleEnterExit": "Q",
  "BuildingUpgrade": "E",
  "DeleteObject": "Delete",
  "ToggleCamera": "F2",
  "MapTeleport": "MiddleMouseButton"
}
```

Use letters, numbers, F1-F24, Home, End, Insert, Delete, PageUp, PageDown, arrows, Space, Tab, Enter, Escape, LeftBracket, RightBracket, or mouse button names. LeftMouseButton/LMB, RightMouseButton/RMB, MiddleMouseButton/MMB and Mouse4/Mouse5 are accepted. Prefix with Ctrl+, Shift+, or Alt+ for a chord. Use `None` to disable an action. Console takes a single key without modifiers. Unknown action/key names are rejected.

Changes apply on the next launch. In a client started with this version, enter `foxkeys` in the console to reload the same file without restarting. More specific chords take precedence: Ctrl+Shift+S exports a Planner layout without also saving a building save. Binding two actions to the same chord can intentionally activate both when their contexts overlap; choose distinct keys for unrelated actions.

`VehicleMenu`, `SpawnSelectedVehicle`, `NextVehicle`, `PreviousVehicle`, `TrainCoupling`, `VehicleEnterExit`, `VehicleSeat1` through `VehicleSeat9`, `ReloadWeapon`, `Weapon1` through `Weapon8`, `BuildingInventory`, `BuildingUpgrade`, `DeleteObject`, `Blueprint`, `Fire`, `BuildMenu`, `BuildMenuRepair`, `ToggleCamera`, `CameraOrbit`, `CameraLook`, `Map`, `MapTeleport`, `Console`, `SaveBuildings`, `LoadBuildings`, `ExportPlanner`, `ImportPlanner`, `ZombieWaves`, `NextRegion`, `PreviousRegion`, `LoadRegion`, `ReloadRegion`, `RecoverPlayer`, `HideLoadingScreen`, `RepairHammer`, `BuildDiagnostics`, and `DumpDiagnostics` control the primary shortcuts.

`PreviewRotateLeft`, `PreviewRotateRight`, `PreviewRotateStep`, `ValidateLayout`, and `Cancel` control placement previews. The mouse wheel raises/lowers an imported layout; `PreviewRaise` and `PreviewLower` are optional keyboard alternatives, disabled by default. `FreeCameraForward/Back/Left/Right/RotateLeft/RotateRight/Up/Down/Fast` control free camera movement. `VehicleForward/Back` control the standalone train/crane motion adapters. `CraneDeploy` controls the crane adapter and native mode-toggle actions. `TankAntiAir` (F) switches a rocket gunner seat, such as the Warden AA battle tank's, into or out of anti-aircraft mode; the change takes 3 seconds, like the game's. CameraOrbit controls detached-camera mouse look and native orbit. Hold VehicleZoomModifier while scrolling to zoom the follow camera in a vehicle. It defaults to Ctrl. The wheel adjusts detached-camera height; optional FreeCameraUp/Down keyboard bindings are disabled by default. Fire/CameraLook also update native Fire/Aim; preview placement and rotation update native placement actions.

`AircraftLandingGear` defaults to **F** and toggles retractable landing gear from the pilot seat. `AircraftCruiseMode` defaults to **Ctrl+F**.

Native game controls not supplied by the sandbox, such as ordinary infantry movement or plane flight axes, continue to use Foxhole's own input settings. Native map dragging and popup window text editing retain their standard mouse/keyboard behavior. Runtime remapping does not save changes into the installed Steam game.

The sandbox owns keyboard vehicle entry/exit. Native keyboard Mount and Embark Context Menu bindings are disabled in the copied client's in-memory input settings to prevent the entry press from also exiting the seat. Native gamepad mappings remain available. The configurable VehicleEnterExit action retains press/release debounce.


`ToggleBunkerAI` defaults to **L**. It activates the standalone defense test and switches the player to the opposite faction. Press L again to stop the defenses and restore the starting faction. Newly placed/imported structures retain the starting faction while the test is active.

AI shots are cosmetic by default: native aiming, firing and focus-dependent spread remain active, but hits produce the game's blood particle and a short “Hit” hint without changing health. **H** (`ToggleAIDamage`) switches real damage on/off, with an in-game mode hint. Real damage is applied only for confirmed hits, uses the originating defense’s native selected damage recipe/type, and bypasses feedback rate limiting so rapid-fire hits are not lost. Hit detection observes the native randomized shot segment, uses world collision and the target's real capsule, and respects intervening cover. There is no fixed hit-percentage roll. Target polling runs only while the mode is active; particles automatically destroy themselves and feedback is rate limited.

The standalone target handoff is not a complete recreation of server AI. In particular, connected-bunker retaliation, artillery shell-count rules and damage-type-specific retaliation have not been validated against a server.


E auto-equips the hammer before opening a building upgrade menu and waits for native equipment selection to finish. Cannon defenses use the native multicast firing effects, native focus/spread and firing interval; their animation graph receives the existing native tracked angle at animation-update time, preserving the configured tracking speed. Animation bindings are released when AI is disabled or the owning structure is removed.


Console commands `day` and `night` select and hold noon or midnight in the current region through the native day/night manager. No arguments are accepted. The native lighting, fog, sky and nighttime flag continue to update normally; a newly loaded region starts with its own clock until another time command is used.

Defense detection is capped at the current native visibility radius for components whose `bReduceRangeAtNight` flag is enabled. The radius uses the manager’s visibility curve and minimum/maximum values (15 metres at midnight in the supported build); daylight and retaliation bypass the nighttime cap. Original daytime `MaximumRange` values remain intact.

F11 (`ToggleAIRanges`) opens an AI range menu: None, Only anti-tank, Only anti-infantry, or Both. AT pillboxes/AT garrisons are classified separately from rifle/MG defenses by their native defense classes and codenames, not their broad target masks. The selected option is marked with an asterisk. Click an option to apply it; Escape or F11 closes the menu. Coverage remains independent of L. It uses native muzzle positions, firing-cone checks, min/max ranges, terrain-only projection and engine collision traces. Night-sensitive ranges follow the native day/night visibility radius. Coverage is a sampled approximation of the preview. Meshes regenerate after a defense changes, the day/night range changes, or placed structures change; no scanning runs while disabled. F11 fullscreen switching is suppressed.

The anti-tank rifle pillbox (`ATPillbox`) appears under both Anti-tank and Anti-infantry.

The F11 menu also has a persistent Powered bunkers checkbox. This display assumption increases night vision by one-third for rifle, MG and AT bunker garrisons, capped at their normal weapon range. Pillboxes and daytime ranges are unaffected. Clicking the checkbox keeps the menu open and updates visible coverage; it does not change actual building power state.

9 (`Weapon9`) equips native binoculars on foot in follow-camera mode, alongside the existing 1-8 loadout keys. Native binocular input is preserved; the sandbox gun/ammunition adapters are skipped.

Aircraft follow view uses the native aircraft camera/rig with locally controlled standalone camera updates enabled. MMB orbits; Ctrl+wheel adjusts the native camera arm; unmodified wheel still reaches native throttle. Control rotation remains owned by aircraft steering. Aircraft without their own CameraComponent can reuse the soldier camera, restoring its attachment on exit/free camera. Offline authority is preserved. F11 opening is queued between input passes, and binding-table replacement no longer wedges the scheduler.
