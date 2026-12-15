# Building and vehicle save files

- **Ctrl+S** opens the Windows Save dialog.
- **Ctrl+O** opens the Windows Open dialog and replaces the current sandbox layout.
- **Ctrl+Shift+S/O** export/import Foxhole Planner layouts.

The shortcuts are configurable in SandboxConfig.json. Native files keep the `.fhbuild.json` extension. Version 2 adds vehicles; existing version 1 building saves still load. Dialogs default to the copied client's `Mods/FoxholeOfflineExplorer/Scripts/Saves` folder, and accept other folders and Unicode paths.

Buildings and sandbox-spawned vehicles share one increasing creation sequence. Saving preserves surviving entries in that order, including type/code/class, position, rotation, scale, faction, health, and building blueprint status. Vehicle rows also preserve fuel, rail status and connections between saved train cars. Existing vehicles from sessions started before this feature are adopted after already tracked structures on the first save; subsequent placements preserve the actual interleaved order. Scenery and vehicles created by unrelated tools are excluded.

Loading resolves and validates all classes before removing the tracked layout. It creates the objects sequentially, then binds saved rail vehicles to compatible restored tracks and reconnects their saved couplers with native chain visuals. Exit your vehicle before loading. Vehicle entry and new placement are blocked while loading. Saved cars require their track to exist in the file or current region.

Before replacement, the current layout is written to `building-recovery.json`. Failed restoration removes the partial layout and attempts to recreate that snapshot, including vehicles. If recovery fails, its file remains available through Ctrl+O. Changing regions interrupts the operation. Wrong-map files are rejected; switch regions first. Cancellation and preflight rejection keep the current layout intact. Deleted vehicles are removed from tracking and are not resurrected on the next save.

Stockpile resource amounts, building modifications, and connector endpoint/curve configuration remain preserved. Vehicle creation uses the same native initialization as normal sandbox spawning, including aircraft part meshes, fuel state and default ammunition. Saves do not serialize occupants, velocity, active flight/deployment state, exact vehicle/player inventory contents, production queues, or the whole Unreal world. Building cost totals continue to count structures rather than vehicle rows.

Files contain data-only JSON, limited to 8 MiB and 10,000 objects. The file bridge commits atomically through a temporary file. `Native/Build-R5.cmd` rebuilds the dialog bridge with the other native modules.

Validation includes mixed creation order, deletion, malformed data and class/fuel validation, backward compatibility, cancellation, append isolation, replacement rollback, and Planner round trips. Live tests captured/exported two tracks plus eight vehicles, restored and removed an armored-car copy, and restored an isolated track plus three train cars with both native couplings before removing the test copies. The original scene stayed open.
