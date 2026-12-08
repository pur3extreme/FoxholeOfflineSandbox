# Wind and artillery (client build 26986104, measured 2026-12-07)

Measured live in the running sandbox. I set the wind on the live `SimGameState`, then ran the game's own
artillery shot solver at each setting. Afterwards I put the original wind state back, and
`GameInstance.ServerSettings` was left detached, as it was before.

## Short answer

- Wind does move artillery shells. The game adds the wind velocity, times `WindFactor`, to the shell's
  **horizontal launch velocity** once, when the shot is solved. After that the arc is plain ballistic
  (`PredictProjectilePath`). Drift = `WindFactor × wind (cm/s) × flight time`.
- With the default `WindFactor` of 1.35, drift in metres is about **0.169 × wind (km/h) × √(range in m)**.
  So drift grows with the square root of range (flight time), not with range itself.
  Example: 25 km/h at 150 m gives 52 m of drift.
- Drift is a fixed shift of the whole spread pattern. Random spread (accuracy radius) is separate and is
  not changed by wind.
- The shell is pushed the way the wind vector points. Crosswind moves shells sideways. Wind along the
  firing line makes them land long (tailwind) or short (headwind) by the same amount.
- **Offline, wind has no effect.** The solver reads `WindFactor` from `GameInstance.ServerSettings`, which
  is nil offline, so it uses 0. The sandbox also fires its own artillery shots straight at the cursor,
  without the native solver.

## Where it lives in the exe (rva, build 26986104)

| What | rva | Notes |
|---|---|---|
| `SimGameState::GetWindVector` impl | `0xb724a0` | returns FVector2D = speed (km/h) × (cos dir, sin dir) |
| wind speed | `0xb723b0` | smoothstep lerp of `PrevWindSpeed`→`NextWindSpeed` (bytes) between their times; **byte × 128/255 = km/h** |
| wind direction | `0xb722a0` | same lerp on `Prev/NextWindDirection`, shortest way round; **byte × 360/255 = degrees**, 0° = world +X, 90° = +Y |
| artillery shot solver | `0x9fa580` | (UWorld*, params*, out*) — see below |
| `ArtilleryGunnerMountComponent` vtable slot 0x4f8 | `0xd22200` | builds the params and calls the solver (all artillery mounts that subclass it) |
| `MortarItemComponent` vtable slot 0x540 | `0xa96cd0` → `0xa88a40` | hand mortar, same solver |
| AA artillery (`AntiAirArtilleryGunnerMountComponent` slot 0x4f8) | `0xd21d20` → `0x9ea640` | builds a 3D wind vector in cm/s (also wind-affected) |
| HUD text | — | `"Wind: {0} km/h"` (WindTextFormat), confirming the unit |

What the solver does (`0x9fa580`):
1. Target = origin + normalized 2D aim direction × distance, plus a random point in a circle. The circle's
   radius is a lerp from `ArtilleryAccuracyMinDist` to `ArtilleryAccuracyMaxDist` across the mount's
   `MinDistance`..`MaxDistance` (helper `0x1362c90`, rejection sampling).
2. Launch speed = √(horizontal distance × g) + 5 cm/s. That is just above the 45° minimum, so the
   high-arc flag changes almost nothing. It calls `SuggestProjectileVelocity` (`0x259ad60`).
3. **Wind**: `vel.xy += WindFactor × windSpeed(km/h) × 27.78 × (cos dir, sin dir)`. WindFactor is
   `ServerSettings.WarTweakables.WindFactor` (+0x118, +0x300), or 0 when there are no ServerSettings.
4. `PredictProjectilePath` traces the arc. The impact is the hit point.
5. Damage delay = max(3 s if over 75 m else 0.1 s, distance × mount+0x950 / MaxDistance).

Not found: no code in the client reads the `LRArtillery.WindFactor` console variable (default 2250 cm/s).
It is only registered. `LongRangeArtilleryMountComponent` has its own fire slot (`0xc59670`), and nothing
from it reaches the wind functions. Long-range artillery wind is likely server-only code that this client
build does not contain. Tank guns (`TankGunnerMountComponent`), rocket launchers
(`ProjectileGunnerMountComponent`), hitscan and grenades never call the wind functions, so they do not
drift. Wind also feeds fire spread (around `0xcb9610`), the windsock and weather-station visuals, and one
`PlayerCharacterMovementComponent` virtual (purpose not checked).

## Tweakables (live values)

ServerSettings CDO (`/Script/War.Default__ServerSettings`). A real server may override these.

| Field | Value |
|---|---|
| WarTweakables.WindFactor | 1.35 |
| WindSpeedMin | 3.0 (km/h) |
| WarRepTweakables.WindSpeedMax | 25.0 (km/h) |
| WindSpeedOverride / WindDirectionOverride | 0 / 0 |
| WindSpeedChangeRateMin/Max | 600 / 2700 s |
| WindDirectionChangeRateMin/Max | 1800 / 3600 s |
| WindDirectionChangeDurationMin/Max | 300 / 600 s |
| WindDirectionMaxDelta | 100° |
| WeatherWindChangeMultiplier | 2.5 |
| LRA / FSA AccuracyRadiusMultiplier | 1.0 / 1.0 |
| console `LRArtillery.WindFactor` | 2250 (never read by the client) |

Live wind when the study started: `NextWindSpeed` byte 36 (18.1 km/h) reached at t = 1972 s, ramping up
from 0. Direction byte 0 (+X).

## Results (solver called live, flat-ground origin at the player, accuracy radius 0 unless stated)

Crosswind (+Y) while firing +X. The model is 1.35 × wind(cm/s) × √(2d/g).

| Range m | flight time s | 5 km/h | 10 | 15 | 20 | 25 | 50 |
|---|---|---|---|---|---|---|---|
| 50 | 3.19 | 6.3 m | 12.6 | 19.0 | 25.3 | 31.6 | 62.4 |
| 100 | 4.52 | 8.6 | 17.2 | 25.9 | 34.5 | 43.1 | 86.2 |
| 150 | 5.53 | 10.4 | 20.8 | 31.3 | 41.7 | 52.1 | 104.1 |
| 200 | 6.39 | 11.9 | 23.8 | 35.9 | 47.8 | 59.8 | 118.7 |
| 300 | 7.82 | 14.6 | 29.1 | 43.7 | 57.3 | 71.5 | 143.6 |
| 450 | 9.58 | 17.6 | 36.0 | 52.8 | 70.2 | 87.5 | 177.2 |

The model matches to within about 3%. Bigger gaps happen where the impact lands on uneven terrain.

- Direction sweep (25 km/h, 150 m): drift was always 52.1 m along the wind vector. Wind at 0° put
  shells +52 m long, 180° put them 52 m short, and 45° gave (+36.7, +37.0).
- Firing along +Y with wind +X: 52.8 m sideways. The geometry is the same.
- WindFactor sweep (25 km/h, 150 m): 0 → 0 m, 1.0 → 38.6 m, 1.35 → 52.1 m, 2.0 → 73.4 m. Linear.
- No ServerSettings (normal offline state), 25 km/h: 0 m.
- High-arc flag: 55.0 m against 52.1 m.

Real guns, 30 shots each with the table spread (`BPMountDynamicData`), crosswind. The mean shift is
measured against the zero-wind mean:

| Gun (row) | range | spread lerp | wind | mean cross shift | mean along | scatter (mean radius) | model |
|---|---|---|---|---|---|---|---|
| ArtilleryGunner_0 (120 mm field gun, 100–250 m) | 175 m | 22.5→30 m | 10 km/h | +24.2 m | −4.3 | 17.8 m | 22.4 |
| | | | 25 km/h | +58.0 m | −3.3 | 18.2 m | 56.0 |
| EmplacedHeavyArtilleryWGunner_0 (100–300 m) | 200 m | 25→35 m | 10 | +23.0 | −2.0 | 18.5 | 24.0 |
| | | | 25 | +64.2 | −1.1 | 22.7 | 59.9 |
| HalfTrackMortarGunner_0 (45–80 m) | 60 m | 2.5→9.45 m | 10 | +13.4 | −1.6 | 4.0 | 13.1 |
| | | | 25 | +33.8 | −0.7 | 3.9 | 32.8 |
| Mortar_0 (hand mortar spread 5.5→12 m; 45–80 m assumed) | 60 m | | 10 | +13.9 | +1.2 | 5.2 | 13.1 |
| | | | 25 | +34.1 | +1.5 | 5.5 | 32.8 |

The scatter is the same with and without wind. Only the centre of the pattern moves. For mortars at
maximum wind, the drift (about 34 m) is about six times the scatter.

Other artillery spreads in the same table (cm; MinDistance, MaxDistance, AccMin, AccMax):
EmplacedHeavyArtilleryC 20000 35000 3250 4000; BattleTankHeavyArtillery W/C 12000 25000 2500 3500;
LargeFieldLightArtilleryC 10000 25000 2250 3000; ship artillery 10000 20000/22500 250 850; gunboats
7500 10000 250 1450. Rocket mounts are in the same table (TruckMultiC 37500 50000 3750 5100; HalfTrackMultiW
27500 35000 3750 6000; EmplacedMultiC 30000 57500 3500 5200), but I did not check whether their mount class
uses this solver.

## Files

- `OfflineClient/War/Binaries/Win64/Mods/FoxholeOfflineExplorer/Scripts/wind-artillery-probe.lua`: the
  study script. It is not loaded by `main.lua`. Run it once by pointing `runtime-recovery.lua` at it
  (`dofile`) and running `diagnostics/invoke-game-thread.py <pid>`. It saves the wind fields and
  ServerSettings first and restores them at the end. It writes `wind-artillery-results.csv` and
  `wind-artillery-log.txt` next to itself.
- `Native/wind-artillery-probe.cpp`, built with `Native/Build-WindArtilleryProbe.cmd`, makes
  `foxhole-wind-artillery-probe-v6-r2.dll`. Its exports call the solver (`wind_artillery_shot`) and set
  WindFactor (`wind_artillery_set_factor`). It only runs on the Dec02 build, after checking the prologue
  bytes. Arguments are read in order, because the UE4SS wrapper removes each argument it reads.
- `docs/wind-artillery-results.csv`: the raw rows from the last run. The `lastX/lastY/lastZ` columns are
  the launch velocity in cm/s with wind added, not a position.
- Probe DLLs v1 to v5 are still loaded by the running game, so they could not be deleted yet. Delete them
  after the game closes.

Note: in UE4SS Lua, `obj.WarTweakables.WindFactor = x` (and copying the struct back) did not change the
native value. The DLL writes it directly.
