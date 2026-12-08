# Runtime work and performance capture

The sandbox uses one serialized game-thread Lua scheduler. Its 16 ms callbacks
are approximately 60 Hz polling tasks, not necessarily once per rendered frame.
The player camera and occupied vehicle/aircraft movement also have native ticks.

Continuous tasks:
- Placement, Delete, E/Q interaction, aim-release repair, power-line input and
  active crane controls: 16 ms. Actor selection scans occur on an interaction,
  not continuously. Power-socket scanning happens when starting a line draft.
- Free/vehicle camera input: 16 ms. True native follow mode now only updates
  orbit permissions when placement/menu state changes; it skips the old input
  bridge, window enumeration and delta-time lookup.
- Equipped infantry-weapon ammo/audio watcher: 16 ms. Active firing-loop cleanup:
  50 ms. These preserve shot timing and stop when their weapon/context changes.
- Map input and save/load input: 50 ms. Cost-panel visibility/layout: 100 ms.
  Cost totals themselves remain event-driven, not recalculated on a timer.
- Planner preview: 16 ms while an import ghost is active. Zombie AI: 250 ms while
  waves are active; zombie map markers: 100 ms only while zombie mode is active.
  Pausing stops the marker timer and clears its widgets. These can add scene-specific cost.
- Region recovery and runway discovery are bounded startup/travel work.

Changes in this update:
- Remove the unused global GetHitResultUnderCursor Lua hook: selection already
  reads native trace results directly. This avoids a Lua round trip on unrelated
  gameplay cursor rays.
- Cache valid engine objects in map, upgrade input, audio and cost-panel checks;
  still read the current viewport world and validate standalone authority.
- Stop reparsing game-thread-context.lua on inventory/crane/zombie actor calls.
- Cache modifier reads once per scheduler pass and group key bindings by key,
  avoiding repeated native key queries and unrelated-binding scans.
- Add an opt-in Lua callback profiler; idle profiling is disabled.

Measure in the running sandbox: press F12 and run `foxprofile 30`, then use the
sandbox normally for 30 seconds. The result is sandbox-performance.csv beside
main.lua in the copied client's Mods/FoxholeOfflineExplorer/Scripts folder.
The UE4SS log prints the six callbacks with the highest total measured time.
`foxprofile stop` ends a capture early. No map or game restart is needed to
start a capture after this version has been loaded.

Measurements include synchronous Lua/native bridge calls made by each callback,
but exclude independent native engine ticks, rendering and physics. A capture
will help distinguish Lua overhead from the extra authoritative simulation in
an offline world. Actual FPS improvement has not yet been measured in-game.
