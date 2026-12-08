# Foxhole compatibility audit — 2026-12-02

Compared the pinned copied client with Steam build **26986104**. This is a static binary audit, not a completed port or a runtime compatibility certification. No game/mod version guards were changed and no client was launched.

## Results

- 194 distinct executable code RVAs extracted from literal `base`/`exe`/`image` additions in Native C++/headers. This is not every possible computed address.
- None matches its original first 32 bytes at its old location.
- All 20 shared signature checks fail at their old locations.
- Masking only relative calls/branches and RIP-relative references yields 126 unique candidate relocations, 53 unresolved, 15 ambiguous.
- Also masking memory displacements yields 150 unique candidates, 29 unresolved, 15 ambiguous. These additional matches reveal layout changes; candidates still require semantic verification.

## Confirmed instruction-level layout changes

| Use | Pinned build | New build | Evidence |
|---|---|---|---|
| Aircraft current input snapshot | `actor+0x1698` | `actor+0x16B0` | Matching native input capture loads |
| Aircraft previous input snapshot | `actor+0x167C` | `actor+0x1694` | Matching native input capture stores |
| Aircraft input flags | `actor+0x1907` | `actor+0x191F` | Matching capture flag test |
| Aircraft mode byte | `actor+0x18F8` | `actor+0x1910` | Native weapon/aim routines |
| Vehicle seat array | `actor+0xE60` | `actor+0xE68` | Native seat-entry commit |
| Inventory/component flags | `+0x950`, `+0x96C` | `+0x960`, `+0x97C` | Native inventory/component routine |
| Structure-related data array/count | `+0x650`, `+0x658` | `+0x658`, `+0x660` | Native helper at old `0xBD3E20` |
| Flame effect component references | `+0x9F0`, `+0x9F8` | `+0x9E8`, `+0x9F0` | Native flame effect routines |
| Rail coupling fields | `+0x1308`, `+0x1348` | `+0x1320`, `+0x1360` | Native coupling path |

Offsets are local to the objects used by those functions. Do not apply one shift globally or extrapolate unobserved fields.

## Example function relocation candidates

| Function/use | Old RVA | Candidate new RVA |
|---|---|---|
| Placement validation | `0x9dd9f0` | `0x9e5050` |
| Native player-camera rig tick | `0xab7e30` | `0xac4ef0` |
| Native camera rig update | `0xab8b30` | `0xac5a30` |
| Native world/inventory helper | `0xb5a980` | `0xb6b250` |
| Structure-related helper | `0xbd3e20` | `0xc0af70` |
| Aircraft input capture | `0xcdf9c0` | `0xcef120` |
| UObject world lookup | `0x22dc0f0` | `0x22fee00` |
| Native trace/query helper | `0x29c9350` | `0x29ebd60` |


## Work required before enabling the new version

1. Remap native entry points, vtable target comparisons, interior hook sites and continuation addresses. Check instruction boundaries, calling conventions and trampoline instructions; do not merely replace prologue signatures.
2. Re-derive private member offsets and packed flags for inventory, character, seats/mounts, aircraft, engines, rail connections, weapons and AI. Existing virtual-call slot numbers also require verification.
3. Rebuild aircraft throttle/capture/physics, mouse-steering and cursor-pan hooks using the new layouts. Camera helper copied prologue/cookie/continuation references need re-verification.
4. Revalidate the native placement/upgrade validation hooks, planner connector geometry and save/load serialization against current reflected structs. Named reflected properties may survive, but native buffers/offsets require checks.
5. Revalidate shared explorer-build.h signatures, placement-version.lua checks, per-helper PE pins and exact code signatures, then update the launcher checksum only after those checks are valid.
6. Recompile affected native DLLs and update loader filenames/source build commands/Github mirror and package together. Old DLLs must not load into the updated executable.
7. Test in a separate copied client: UE4SS discovery, startup/region transitions, placement/upgrade, inventory, native camera/binoculars, seat switching, aircraft controls/parts, weapons, ships, trains, AI overlays, undo and save/Planner round-trip. Updated content catalog names and custom loading-screen PAK overrides remain unverified.

The binocular camera request remains separate, unfinished work; this audit does not claim it is fixed.

## Machine-readable evidence

- `diagnostics/dec02-compatibility-audit.json`: original-displacement matching and shared signatures.
- `diagnostics/dec02-field-layout-audit.json`: matching with memory displacements masked.
- `diagnostics/audit-dec02-compatibility.py` and `audit-dec02-field-layout.py`: repeatable read-only audit scripts.

## Unresolved references after field masking

| Old RVA | Referencing native source |
|---|---|
| `0xa7ddf0` | vehicle-native.cpp |
| `0xa88890` | vehicle-native.cpp |
| `0xa9ff20` | vehicle-native.cpp |
| `0xaa6da0` | vehicle-native.cpp |
| `0xaaac90` | rail-coupling.cpp |
| `0xab85c0` | rail-coupling.cpp |
| `0xab8b50` | player-camera.cpp |
| `0xac0d71` | vehicle-native.cpp |
| `0xaee410` | vehicle-native.cpp |
| `0xb86bff` | explorer-build.h |
| `0xc881a0` | inventory-request.cpp |
| `0xc9c8f0` | inventory-editor.cpp |
| `0xcec725` | aircraft-parts.cpp |
| `0xcf6160` | aircraft-weapons.cpp |
| `0xcf61a0` | aircraft-weapons.cpp |
| `0xd011e0` | aircraft-control.cpp |
| `0xd020fa` | aircraft-mouse.cpp |
| `0xd0210a` | aircraft-mouse.cpp |
| `0xd04450` | aircraft-engine-audio.cpp |
| `0xd044a2` | aircraft-engine-audio.cpp |
| `0xd044b3` | aircraft-engine-audio.cpp |
| `0xd04bac` | aircraft-engine-audio.cpp |
| `0xd295f0` | aircraft-control.cpp, aircraft-inspect.cpp, aircraft-parts.cpp |
| `0xd42540` | vehicle-native.cpp |
| `0xd67830` | vehicle-native.cpp |
| `0xd97781` | aircraft-camera-input.cpp |
| `0xd97790` | aircraft-camera-input.cpp |
| `0xd990fd` | ship-engine-controls.cpp |
| `0xdc1ea0` | vehicle-native.cpp |

## Port status (2026-12-02, later the same day)

The native modules now support both the pinned client and build 26986104 from one
source tree; see `diagnostics/dec02-port/PORT.md` for method, evidence and the full
list of layout changes. Build with `Native/Build-R2.cmd` (all DLLs use `-r2` names).
The new build is copied to `E:\Foxhole\OfflineClient-26986104` with UE4SS and the mod
installed; start it with `Launch-Offline.cmd -OfflineRoot E:\Foxhole\OfflineClient-26986104`.
Nothing has run in-game on the new build yet.
