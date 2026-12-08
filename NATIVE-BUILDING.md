# Native standalone building experiment

Run `Launch-Offline.cmd -NativeBuildTest`. Startup and local travel take several minutes.

- F2 toggles an attached player-follow camera and free camera. The follow view captures the working free camera height and angle in camera-view.json; Unreal attachment handles following without a scripted movement loop. Free camera uses WASD, Q/E, right mouse look and Shift for speed.
- F3 initializes/equips the primary hammer again.
- B opens the native build menu. F4 also refreshes the catalog and restores the native character camera.
- F7 restores character input, the native character camera and local travel UI.
- F10 logs native player and inventory state.
- Ctrl+S opens the building Save dialog; Ctrl+O opens the Load dialog. See [building save help](docs/BUILDING-SAVES.md). Files preserve placement order; loading replaces tracked buildings in the matching map.

The explorer assigns a soldier uniform and initializes WorkHammer in the existing primary equipment slot, including its native HammerComponent. The user confirmed both items are visible. Backpack slots remain missing.

Startup and F4 initialize missing native faction tech trees and unlock their existing research bits. Loaded structure defaults use the Hammer tool mask and TechID None in the native standalone world. The hammer is supplied automatically, replacing large item and construction vehicle requirements. A zero tool mask permits no tools; it must not be used to mean unrestricted tools. The native allow-hammer-to-build-all request is also enabled. Runtime confirmed 508 structure defaults updated. The user confirmed structures became selectable after initializing both missing faction tech-tree actors. Each native tree has seven unlock words, all enabled for the local sandbox. The user confirmed finished structure placement works, including the corrected request-position fallback.

Placement geometry and collision settings are preserved. Original tool and tech values are saved once and restored when leaving a standalone native world. These changes require a local authoritative controller and no network driver.

Nested-call guards suppress recursive respawn, pickup, build-all and equipment RPC re-entry while allowing the initial request. Terrain spawn recovery prevents the initial fatal fall. Normal play targets the possessed character and activates its native camera rig and top-down camera component. A separate CameraActor is created only for free exploration, starting from the native camera location, rotation and FOV. Returning to character view destroys that actor and stops periodic view updates; valid native zoom is preserved.

Pickup RPC guarding prevents the observed stack overflow but did not deliver inventory items. Automatic pickup requests were removed from startup. Uniform callbacks do not initialize backpack capacity; that remains unresolved.

Evidence is in `diagnostics/`, with current runtime output at `E:/Foxhole/OfflineClient/War/Binaries/Win64/UE4SS.log`. Host tests cover local-world refusal, recursion restoration, camera controls, uniform assignment and catalog patch/restoration. Mock tests do not establish successful native construction.


## Placement controls

While a native placement ghost is active, left-click requests a finished structure and P requests the normal construction blueprint. The native placement request, snapping data and validation remain in use. Right-click retains normal structure rotation. P is bound to the native placement action only while the placement ghost is active.

Middle-click deletes the structure or construction blueprint under the cursor using native cursor traces across collision channels, with a nearest ray/bounds fallback. Completed native output buffers are read directly because Lua hook copies returned zeroed hit data. Characters, vehicles and terrain are excluded. The native middle-button camera rotation mapping is suppressed in the local sandbox and restored outside it. Keymap changes are runtime-only and are never saved to the user's config.

The client validates placement without creating an actor, so the standalone fallback spawns the finished structure after native validation succeeds. If the validator leaves its output transform empty, the original request position and angles are used. Blueprints use deferred native build-site spawning, assigning the structure code and faction before finishing construction. P screenshot actions are suppressed while the build ghost is active. The flag's offset and the native completion branch have been checked against the installed executable. PE timestamp, image size and two instruction signatures must match before this feature registers; unsupported game builds refuse initialization. Original flag state is restored after each request, including nested calls. Host tests cover those checks and input/deletion filtering. Finished placement is confirmed by the user. Deletion is also confirmed by the user, including empty-ground safety after the earlier crash. Blueprint placement remains unresolved: the generic build site persists and is not hidden, but has no visible blueprint. The native initializer at RVA 0xcc7d90 returns successfully without resolving visibility; it must not be treated as a confirmed fix.


Finished structures can be placed repeatedly: the standalone controller build cooldown is set to zero, and the same structure ghost is reopened after a successful left-click placement once the mouse button is released. Native placement validation still applies. The original cooldown duration is restored when leaving standalone mode.

With the native map open, left-click uses Foxhole's map-teleport mode. It re-arms after each teleport and disables when leaving the map. This is enabled only with standalone local authority.

Standalone structure defaults use an unrestricted MaxBuildDistance. Terrain, collision, connector geometry and snapping validation remain active; original distances are restored outside standalone mode.
