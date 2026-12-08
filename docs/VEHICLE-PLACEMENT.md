# Offline vehicle placement

Restart the copied explorer after installing. Insert defaults to the Centurion MV-2 (Mech); no console command is needed. F12 opens the engine console.

- `foxvehicles [filter]` lists vehicle codes in the game console.
- `foxvehicle CODE [heading]` selects a vehicle and optional heading in degrees.
- Insert places one selected vehicle per press at the cursor's terrain position. Release it before spawning another.
- Page Up selects the next vehicle; Page Down selects the previous vehicle.

Dead Harvest: `foxvehicle Mech` selects Centurion MV-2;
`foxvehicle MechW` selects Herne QMW 1a Scourge Hunter.
These are the event vehicle assets, not wreck scenery.

Placement requires local standalone SimGameMode authority, no NetDriver,
and terrain beneath the cursor. The selected heading persists between spawns.
169 class paths are extracted from local vehicle exports. No idle vehicle timer.

Vehicles are separate from building saves and cost totals. Placement fills the configured fuel tank and refreshes the native fuel state.
Weapon seats determine the ammunition loaded into the native vehicle inventory (100 per existing slot). Crew use the local player; old event assets may have other client limitations.

## Entering and driving

Cancel building mode, stand near an explorer-spawned vehicle and right-click it.
The new local helper calls the game's validated seat-selection and native
attachment routine instead of the network-only character entry request.

- Ctrl+1 through Ctrl+9 select seats (driver is seat 1).
- Q exits using the native exit-position validation.
- Use F2 to return to the attached camera if you were exploring in free camera.

Seat bindings are installed lazily on first successful entry, with no startup
hook or polling changes. They only act while occupying a spawned vehicle in
the local standalone world. Vehicle native helpers enforce executable signatures
and verify both seat occupants and the character's CurrentVehicle afterward.

Spawns are unlocked and fueled. Vehicles remain separate from building saves.
Native entry/seat tests are recorded in diagnostics/vehicle-local-entry-notes.md.

Fuel initialization synchronizes both RemainingFuel and FuelTank's packed native
level. In this client standalone mode reads the packed byte, so writing only the
float can leave the gauge and native fuel checks at zero. The helper verifies
this executable and the native fuel getter before writing either value.

## Movement and gunner weapons

New spawns and first entry initialize missing native RWD movement multipliers,
then refresh the native movement cache. Nonzero native modifiers are preserved.
W/S drive and A/D steer using the existing engine input.

- Ctrl+2: mech cannon; Ctrl+3/Ctrl+4: mech machine guns.
- R: reload from the vehicle ammunition inventory.
- Left mouse: fire at the world cursor. Hold for automatic machine guns.
- Ctrl+1: return to the driver; Q: exit.

Reloading uses native magazine capacity and load completion, consumes one reserve
shell/magazine, and cancels if the player exits or changes gunner seat. Cannon
reload is four seconds; the mech machine gun uses a two-second fallback where
its native duration is zero. Firing uses the native magazine, cannon firing FX,
machine-gun hit/tracer FX and ammo damage table/damage type. Cannon impacts are
immediate local radial impacts, rather than networked shell flight simulation.
Machine guns use a native visibility trace ignoring the vehicle and character.
Native structure damage was verified for both weapons. Other vehicle weapon
families (torpedoes, flame weapons, artillery and special mounts) are not covered
by these tank-cannon/hitscan controls.

Controls are installed on first successful entry. Release polling runs only
while firing is held; reload has a single completion timer. No idle weapon tick,
actor scans or network-role changes are added. All actions require the occupied
local gunner mount in the standalone explorer world.

### Steering and mech animation

RWD vehicles translate native lateral input into the native steering target in
standalone mode, preserving steering limits, physics and collision. This uses
per-instance native callbacks, without Lua polling.

Mechs retain their native animation blueprint. Walking inputs use actual planar
displacement because the standalone velocity query intermittently returns zero.
While translating, playback uses walking speed; tiny residual rotation no longer
selects a nearly zero turning playback rate. Stationary turning retains its
turning animation. Reverse uses signed walking speed.

The scoped helper is foxhole-vehicle-v12.dll. It installs at spawn or entry and
checks executable signatures, native methods, world, authority, movement ownership
and animation type. Existing v11 instances refresh by exiting and re-entering.


### Native weapon effects and seated camera (2026-10-22)

The cannon multicast and hitscan tracer dispatchers only play their visual
branches for NM_Client, so they silently skipped muzzle particles in standalone.
`vehicle-effects.lua` now uses the configured MuzzleFlashPS, native gun-support
barrel transform, ShotSoundCue (including the ammunition override), and native
hitscan tracer factory. No replacement particle assets are used. The hitscan
factory's final arguments are tracer class, muzzle particle, and sound, in that
order; treating its tracer class as a sound caused the first test crash.

WarExplosionEffect also skips its particle branch in standalone. The helper
initializes its surface hit from a local terrain/material trace and invokes the
native particle/decal branch before normal detonation. This retains the native
surface override selection, plume, scale, light/sound and lifecycle. Damage is
still handled separately by the existing ammunition damage path.

Live tests produced MechMGMF (38 active particles), MechCannonMF (75), and the
BattleTankDirtImpact effect (711) after shots. The user confirmed the 75mm effect.
These counts verify native emitters running; smoke appearance still depends on
the selected game's effect asset and graphics settings.

While seated, the explorer skips its build/upgrade right-click input and cursor
targeting, leaving native vehicle right-click input enabled. The explorer's
camera override remains active: follow mode uses a pivot attached to the vehicle root with absolute world
rotation/scale, preserving the saved exploration height/angle and fixed offset
when the vehicle turns, and F2 toggles free camera while seated. Exit
restores attachment to the character. Native automatic view-target management
and the native vehicle camera callback stay disabled because the native view
still behaved incorrectly in use. No additional camera polling is added for
follow mode.

The new effects and camera helper is `foxhole-vehicle-v16.dll`. Existing motion,
seat and magazine helpers retain their previous versions. There are no new Lua
frame timers or idle actor scans.

Home retries the existing native local loading-screen completion, travel-status
reset and HUD display if startup leaves the overlay visible. Automatic loading
screen recovery remains unchanged; Home does not reload the map or reposition
the player.


### Lua collector freeze mitigation (2026-10-22)

A frozen-client capture located the game thread spinning in UE4SS Lua's
`remarkupvals` collector pass. Two snapshots showed the same list cursor while
the work counter grew by roughly 449 million iterations. The exact corrupting
write is not known; see diagnostics/freezes/20261022-162221/findings.md.

`game-thread-runtime.lua`, installed before the explorer modules, replaces this
mod's background LoopAsync dispatch, ExecuteInGameThread queueing, and UE4SS
input-thread key callbacks with one persistent game/window-thread scheduler.
Scheduled callbacks retain stop-on-true semantics. Nested work waits for the
next update, and hotkeys poll foreground input with press/release debouncing.
This avoids creating a fresh Lua coroutine for every recurring dispatch and
keeps the explorer's Lua work on one thread. Existing build, vehicle and camera
functions are retained. The native scheduler is foxhole-scheduler-v3.dll; raw key polling retains foxhole-vehicle-v19.dll;
weapon effects continue using v16. Long-session validation remains necessary.

The initial HUD-driven scheduler was rejected in live testing because the
main-menu HUD does not invoke that event. The replacement uses a Win32 timer
installed on the verified Unreal window/game thread. After all Lua modules
finish setup, a Win32-only worker locates the window and installs a one-shot
WH_CALLWNDPROC hook, then wakes it with SendNotifyMessage. This avoids the
startup thread mismatch and does not depend on posted-message retrieval or a
UE4SS bootstrap coroutine. The installing worker stays alive until the window
thread consumes its hook; exiting earlier silently removes the pending hook. Its persistent Lua callback also runs before the
gameplay HUD exists; recurring callbacks no longer allocate UE4SS Lua threads.

The scheduler restores UE4SS's registry `IsInGameThread` marker around each
callback. The guarded LoadAsset wrapper also restores it after nested engine
hooks clear that shared marker, while retaining ordinary rejection outside the
scheduler. This is required for equipment, faction tech and placement controls
to initialize under a native game-thread driver.

The native timer is killed before each update and rearmed only after that update
returns, leaving a message-loop gap for normal engine ticks. A continuously
repeating timer starved rendering once placement polling was initialized. The
v19 live migration restored updates and successful structure placement without
restarting the current session. Vehicle entry and long-session stability need
continued live validation.


Cursor targeting now requests GetActorBounds with bOnlyCollidingComponents=true
through foxhole-vehicle-v20.dll. Whole-actor bounds included non-colliding
facility helper/VFX components, which could make one facility's bounding box
cover unrelated buildings. Selection still uses the current cursor ray and
nearest intersection; hidden actors and empty bounds are rejected. The running
facility right-click handler refreshes this resolver on its next interaction.

Cursor building selection additionally requires a real native collision hit.
`explorer_cursor_hits` in foxhole-vehicle-v21.dll reads reflected cursor-trace
outputs and their hit distances, using complex collision across the native
channels. Overlapping actor boxes alone cannot select a neighbouring building.
Vehicle-only bounds fallback remains for mounts lacking cursor mesh collision.
This is intended to improve selection across exploration camera angles; live
camera-toggle alignment still needs confirmation.

Vehicle camera exit restoration also detects the occupied-to-on-foot transition in the existing camera update. Native exits/ejections need not invoke the sandbox Q callback. While seat state clears before possession returns, camera updates wait for a PlayerCharacter; then the normal restore path reactivates the real pawn camera once. No new recurring timer is added.

Native pawn orbit uses foxhole-player-camera-v16.dll. It checks process raw-mouse registrations and, if none exists, subscribes through a message-only input window without NOLEGACY. Existing game registrations are preserved. Raw deltas accumulate atomically, and yaw is applied in the native rig tick; mouse position and cursor recentering do not affect orbit. This fixes fresh-client sessions where the camera hook had no WM_INPUT producer.

Track placement enables the existing native spline-surface pass in the standalone sandbox. The original pass only ran in NM_Client and silently returned success in NM_Standalone. The adapter admits only the configured local world and CDOs using RailwayTrack's native surface validator, preserving the original client path and other spline types. Native TrackStartEndObstructsRoad and SurfaceNotSuitable responses, road physical-material arrays, partial-foundation rules and slope settings are retained; no custom road/foundation overlap rule or changed track default is used. User confirmed road endpoints and invalid ordinary-track foundation placements are rejected live. Planner imports retain their existing Shift-validation versus unrestricted-placement controls.
