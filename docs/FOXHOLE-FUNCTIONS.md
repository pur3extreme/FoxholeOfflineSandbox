# Foxhole exposed function help

This reference contains **7,850 unique reflected functions**, including **1,007 Foxhole `War` functions**. It includes every function in the available object dump plus 15 additional functions identified in the current runtime log. The HTML file includes engine, plugin and loaded Blueprint functions as well. This Markdown file lists the Foxhole native module.

Source: `E:\Foxhole\OfflineClient\War\Binaries\Win64\UUU_ObjectsDump.txt`. The available dump was last modified **November 26, 2025**. It is a historical reflection snapshot, so it cannot establish complete coverage of the current executable or unloaded assets. Non-reflected C++ functions are not included.

Descriptions marked **Observed** summarize explorer testing. Other descriptions are explicitly inferred from names or unknown; they are not recovered source-code documentation. Parameter property types are recorded exactly as exposed. The dump does not provide underlying struct/object/enum types, argument direction flags, default values, RPC flags or a reliable callable argument order. Listed properties are in dump order, not a verified function signature. `ReturnValue` denotes the named result property; other fields may include inputs or outputs. Functions inherited from Engine appear under their declaring owner in the HTML reference.

Open [foxhole-functions.html](foxhole-functions.html) for full-text search, owner/module filters and the complete catalog. [foxhole-functions.json](foxhole-functions.json) is the machine-readable version. Run `python generate_function_help.py` to regenerate these files from the source dump.


## War.AIGunTurretComponent

### MulticastPlayFiringFX

Operation named as a multicast concerning Play Firing FX. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25112.

| Exposed property | Reflection type |
| --- | --- |
| `HitResult` | `StructProperty` |

## War.AITurretComponent

### OnRep_CurrentEnemy

Replication notification for Current Enemy. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25068.

No parameter properties were recorded for this function.

### OnRep_IsEnemyObscured

Replication notification for Is Enemy Obscured. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25069.

No parameter properties were recorded for this function.

### OnRep_SimulatedHitNotify

Replication notification for Simulated Hit Notify. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25070.

No parameter properties were recorded for this function.

## War.ArmoredCar

### OnRep_GunnerYawAndPitch

Replication notification for Gunner Yaw And Pitch. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25730.

No parameter properties were recorded for this function.

### OnRep_StashedAmmo

Replication notification for Stashed Ammo. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25731.

No parameter properties were recorded for this function.

## War.Artillery

### OnRep_GunnerYawAndPitch

Replication notification for Gunner Yaw And Pitch. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25737.

No parameter properties were recorded for this function.

### OnRep_StashedAmmo

Replication notification for Stashed Ammo. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25738.

No parameter properties were recorded for this function.

## War.ArtilleryGunnerMountComponent

### MulticastPlayFiringFX

Operation named as a multicast concerning Play Firing FX. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25774.

| Exposed property | Reflection type |
| --- | --- |
| `AmmoPickupCDO` | `ObjectProperty` |

### MulticastPlayRocketFiringFX

Operation named as a multicast concerning Play Rocket Firing FX. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25776.

| Exposed property | Reflection type |
| --- | --- |
| `MuzzleIndex` | `ByteProperty` |
| `AmmoPickupCDO` | `ObjectProperty` |

### ServerFireShell

Server-directed request concerning Fire Shell. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25779.

| Exposed property | Reflection type |
| --- | --- |
| `bInIsDirectFireMode` | `BoolProperty` |
| `ActivityStateChange` | `StructProperty` |

### ServerSetPitch

Server-directed request concerning Set Pitch. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25782.

| Exposed property | Reflection type |
| --- | --- |
| `Pitch` | `FloatProperty` |

### ServerStopInvoke

Server-directed request concerning Stop Invoke. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25784.

No parameter properties were recorded for this function.

## War.AssaultRifleComponent

### ServerToggleFireMode

Server-directed request concerning Toggle Fire Mode. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25906.

No parameter properties were recorded for this function.

## War.AssemblyAreaComponent

### OnRep_WaterLevel

Replication notification for Water Level. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25914.

No parameter properties were recorded for this function.

### OnRep_WaterState

Replication notification for Water State. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25915.

No parameter properties were recorded for this function.

## War.AssemblyStation

### OnRep_AssemblyAreaState

Replication notification for Assembly Area State. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25940.

No parameter properties were recorded for this function.

### OnRep_BuildActor

Replication notification for Build Actor. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25941.

No parameter properties were recorded for this function.

### OnRep_PowerGridInfo

Replication notification for Power Grid Info. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25942.

No parameter properties were recorded for this function.

## War.BallastMountComponent

### ServerSetTargetFloodPercent

Server-directed request concerning Set Target Flood Percent. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26009.

| Exposed property | Reflection type |
| --- | --- |
| `InTargetFloodPercent` | `FloatProperty` |

## War.BandagesComponent

### OnRep_IsEquipped

Refreshes the component state associated with the equipped flag. Used when initializing the native hammer component.

Evidence: **Observed in explorer testing**. Source: Historical object dump, line 26014.

No parameter properties were recorded for this function.

### ServerUseBandages

Server-directed request concerning Use Bandages. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26015.

| Exposed property | Reflection type |
| --- | --- |
| `ActivityStateChange` | `StructProperty` |

## War.Barge

### OnRep_CurrentShippable

Replication notification for Current Shippable. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26021.

No parameter properties were recorded for this function.

### OnRep_DockedState

Replication notification for Docked State. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26022.

No parameter properties were recorded for this function.

### OnRep_ShippableData

Replication notification for Shippable Data. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26023.

No parameter properties were recorded for this function.

### ServerToggleRamp

Server-directed request concerning Toggle Ramp. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26024.

No parameter properties were recorded for this function.

## War.BargeShip

### OnRep_CurrentShippable

Replication notification for Current Shippable. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26149.

No parameter properties were recorded for this function.

### OnRep_DockedState

Replication notification for Docked State. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26150.

No parameter properties were recorded for this function.

### OnRep_ShippableData

Replication notification for Shippable Data. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26151.

No parameter properties were recorded for this function.

### ServerToggleRamp

Server-directed request concerning Toggle Ramp. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26152.

No parameter properties were recorded for this function.

## War.BattleTank

### GetIsMainGunFiring

Retrieves or computes Is Main Gun Firing. Consult the recorded properties for available result fields; exact semantics are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26206.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `BoolProperty` |

### OnRep_Alternate2GunPitch

Replication notification for Alternate2 Gun Pitch. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26208.

No parameter properties were recorded for this function.

### OnRep_Alternate2GunYaw

Replication notification for Alternate2 Gun Yaw. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26209.

No parameter properties were recorded for this function.

### OnRep_AlternateGunPitch

Replication notification for Alternate Gun Pitch. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26210.

No parameter properties were recorded for this function.

### OnRep_AlternateGunYaw

Replication notification for Alternate Gun Yaw. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26211.

No parameter properties were recorded for this function.

### OnRep_AlternateStashedAmmo

Replication notification for Alternate Stashed Ammo. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26212.

No parameter properties were recorded for this function.

### OnRep_MainGunPitch

Replication notification for Main Gun Pitch. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26213.

No parameter properties were recorded for this function.

### OnRep_MainGunYaw

Replication notification for Main Gun Yaw. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26214.

No parameter properties were recorded for this function.

### OnRep_StashedAmmo

Replication notification for Stashed Ammo. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26215.

No parameter properties were recorded for this function.

## War.BinocularsItemComponent

### OnRep_IsEquipped

Refreshes the component state associated with the equipped flag. Used when initializing the native hammer component.

Evidence: **Observed in explorer testing**. Source: Historical object dump, line 26230.

No parameter properties were recorded for this function.

### ServerStartStopScope

Server-directed request concerning Start Stop Scope. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26231.

| Exposed property | Reflection type |
| --- | --- |
| `ActivityStateChange` | `StructProperty` |
| `IsStartScope` | `BoolProperty` |

## War.BorderBase

### MulticastOnSpawned

Operation named as a multicast concerning On Spawned. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26281.

No parameter properties were recorded for this function.

### OnRep_IsUsable

Replication notification for Is Usable. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26282.

No parameter properties were recorded for this function.

## War.BuildSite

### OnRep_DefaultResourceRequirements

Replication notification for Default Resource Requirements. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25670.

No parameter properties were recorded for this function.

### OnRep_ResourceRequirements

Replication notification for Resource Requirements. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25671.

No parameter properties were recorded for this function.

## War.BuildableStructure

### OnRep_ModificationMask

Replication notification for Modification Mask. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25578.

| Exposed property | Reflection type |
| --- | --- |
| `PreviousModificationMask` | `UInt32Property` |

### OnRep_PathSockets

Replication notification for Path Sockets. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25580.

No parameter properties were recorded for this function.

## War.BulkheadDoor

### OnRep_DoorState

Replication notification for Door State. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26799.

No parameter properties were recorded for this function.

## War.CharacterAnimInstance

### AnimNotify_FootFallL

Name suggests: Anim Notify Foot Fall L. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 26823.

| Exposed property | Reflection type |
| --- | --- |
| `Notify` | `ObjectProperty` |

### AnimNotify_FootFallR

Name suggests: Anim Notify Foot Fall R. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 26825.

| Exposed property | Reflection type |
| --- | --- |
| `Notify` | `ObjectProperty` |

### AnimNotify_HideEquippedMesh

Name suggests: Anim Notify Hide Equipped Mesh. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 26827.

| Exposed property | Reflection type |
| --- | --- |
| `Notify` | `ObjectProperty` |

### AnimNotify_ShowEquippedMesh

Name suggests: Anim Notify Show Equipped Mesh. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 26829.

| Exposed property | Reflection type |
| --- | --- |
| `Notify` | `ObjectProperty` |

### GetActivityStateDuration

Retrieves or computes Activity State Duration. Consult the recorded properties for available result fields; exact semantics are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26831.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `FloatProperty` |
| `InActivityState` | `EnumProperty` |

### OnStartActivityState

Event handler or notification concerning Start Activity State. The trigger and side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26835.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `FloatProperty` |
| `ActivityState` | `EnumProperty` |

## War.ClientFoliageReplacement

### OnStateChanged

Event handler or notification concerning State Changed. The trigger and side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26892.

| Exposed property | Reflection type |
| --- | --- |
| `State` | `EnumProperty` |

## War.ClientStreamingManager

### OnLevelHidden

Event handler or notification concerning Level Hidden. The trigger and side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26901.

| Exposed property | Reflection type |
| --- | --- |
| `LevelStreaming` | `ObjectProperty` |

### OnLevelLoadComplete

Event handler or notification concerning Level Load Complete. The trigger and side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26903.

| Exposed property | Reflection type |
| --- | --- |
| `LevelStreaming` | `ObjectProperty` |

### OnLevelShown

Event handler or notification concerning Level Shown. The trigger and side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26905.

| Exposed property | Reflection type |
| --- | --- |
| `LevelStreaming` | `ObjectProperty` |

### OnLevelUnloaded

Event handler or notification concerning Level Unloaded. The trigger and side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26907.

| Exposed property | Reflection type |
| --- | --- |
| `LevelStreaming` | `ObjectProperty` |

## War.ConstructionEquipment

### MulticastPlayMaterialDropFX

Operation named as a multicast concerning Play Material Drop FX. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26931.

No parameter properties were recorded for this function.

### OnRep_ConstructionEquipmentServerState

Replication notification for Construction Equipment Server State. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26932.

No parameter properties were recorded for this function.

## War.ConstructionSite

### ValidateMapBuildLocation

Name suggests: Validate Map Build Location. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 26954.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `BoolProperty` |

## War.ConstructionVehicle

### MulticastPlayFX

Operation named as a multicast concerning Play FX. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26963.

No parameter properties were recorded for this function.

### ServerSetIsScoping

Server-directed request concerning Set Is Scoping. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26964.

| Exposed property | Reflection type |
| --- | --- |
| `bIsScoping` | `BoolProperty` |

### ServerSetIsWorking

Server-directed request concerning Set Is Working. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26966.

| Exposed property | Reflection type |
| --- | --- |
| `bIsWorking` | `BoolProperty` |

### ServerSyncDesiredYaw

Server-directed request concerning Sync Desired Yaw. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26968.

| Exposed property | Reflection type |
| --- | --- |
| `DesiredYaw` | `FloatProperty` |

## War.Container

### OnRep_Color

Replication notification for Color. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28248.

No parameter properties were recorded for this function.

## War.CraneComponent

### ClientShowShippableStatus

Client-directed operation concerning Show Shippable Status. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26996.

| Exposed property | Reflection type |
| --- | --- |
| `Status` | `EnumProperty` |

### OnRep_CabRotationZ

Replication notification for Cab Rotation Z. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26999.

| Exposed property | Reflection type |
| --- | --- |
| `PreviousCabRotationZ` | `FloatProperty` |

### OnRep_CurrentShippable

Replication notification for Current Shippable. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27001.

No parameter properties were recorded for this function.

### OnRep_HorizontalDistanceToTarget

Replication notification for Horizontal Distance To Target. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27002.

| Exposed property | Reflection type |
| --- | --- |
| `PreviousHorizontalDistanceToTarget` | `FloatProperty` |

### OnRep_PulleyLength

Replication notification for Pulley Length. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27004.

| Exposed property | Reflection type |
| --- | --- |
| `PreviousPulleyLength` | `FloatProperty` |

### OnRep_RelevantShippable

Replication notification for Relevant Shippable. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27006.

No parameter properties were recorded for this function.

### OnRep_ShippableData

Replication notification for Shippable Data. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27007.

No parameter properties were recorded for this function.

### OnRep_State

Replication notification for State. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27008.

| Exposed property | Reflection type |
| --- | --- |
| `PreviousState` | `ByteProperty` |

### ServerDropShippable

Server-directed request concerning Drop Shippable. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27010.

No parameter properties were recorded for this function.

### ServerPickUpShippable

Server-directed request concerning Pick Up Shippable. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27011.

| Exposed property | Reflection type |
| --- | --- |
| `Actor` | `ObjectProperty` |

### ServerPickUpShippableFrom

Server-directed request concerning Pick Up Shippable From. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27013.

| Exposed property | Reflection type |
| --- | --- |
| `Vehicle` | `ObjectProperty` |

### ServerSetIsScoping

Server-directed request concerning Set Is Scoping. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27015.

| Exposed property | Reflection type |
| --- | --- |
| `bInIsScoping` | `BoolProperty` |

### ServerToggleDeployment

Server-directed request concerning Toggle Deployment. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27017.

No parameter properties were recorded for this function.

### ServerTransferShippableTo

Server-directed request concerning Transfer Shippable To. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27018.

| Exposed property | Reflection type |
| --- | --- |
| `Actor` | `ObjectProperty` |

### ServerUpdateAimLocation

Server-directed request concerning Update Aim Location. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27020.

| Exposed property | Reflection type |
| --- | --- |
| `AimLocation` | `StructProperty` |

### ServerUpdateHookRotation

Server-directed request concerning Update Hook Rotation. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27022.

| Exposed property | Reflection type |
| --- | --- |
| `HookRotation` | `FloatProperty` |

## War.CraneOperatorComponent

### ClientShowShippableStatus

Client-directed operation concerning Show Shippable Status. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27038.

| Exposed property | Reflection type |
| --- | --- |
| `Status` | `EnumProperty` |

### ServerDropShippable

Server-directed request concerning Drop Shippable. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27041.

No parameter properties were recorded for this function.

### ServerPickUpShippable

Server-directed request concerning Pick Up Shippable. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27042.

| Exposed property | Reflection type |
| --- | --- |
| `Actor` | `ObjectProperty` |

### ServerPickUpShippableFrom

Server-directed request concerning Pick Up Shippable From. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27044.

| Exposed property | Reflection type |
| --- | --- |
| `Vehicle` | `ObjectProperty` |

### ServerSetIsScoping

Server-directed request concerning Set Is Scoping. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27046.

| Exposed property | Reflection type |
| --- | --- |
| `bIsScoping` | `BoolProperty` |

### ServerToggleDeployment

Server-directed request concerning Toggle Deployment. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27048.

No parameter properties were recorded for this function.

### ServerTransferShippableTo

Server-directed request concerning Transfer Shippable To. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27049.

| Exposed property | Reflection type |
| --- | --- |
| `Actor` | `ObjectProperty` |

### ServerUpdateAimLocation

Server-directed request concerning Update Aim Location. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27051.

| Exposed property | Reflection type |
| --- | --- |
| `AimLocation` | `StructProperty` |

### ServerUpdateHookRotation

Server-directed request concerning Update Hook Rotation. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27053.

| Exposed property | Reflection type |
| --- | --- |
| `HookRotation` | `FloatProperty` |

## War.CursorWidget

### GetCursorBrush

Retrieves or computes Cursor Brush. Consult the recorded properties for available result fields; exact semantics are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27371.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `StructProperty` |

## War.DayNightCycleManager

### OnRep_SunAngleQuantized

Replication notification for Sun Angle Quantized. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27414.

No parameter properties were recorded for this function.

## War.DecayPreventionUserComponent

### ServerUpdateStructureCount

Server-directed request concerning Update Structure Count. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27493.

No parameter properties were recorded for this function.

## War.DeployedWeapon

### OnRep_StashedAmmo

Replication notification for Stashed Ammo. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27504.

No parameter properties were recorded for this function.

## War.DestructibleProp

### MulticastApplyFatalHit

Operation named as a multicast concerning Apply Fatal Hit. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27525.

No parameter properties were recorded for this function.

## War.Drawbridge

### ApplyVehicleDecay

Name suggests: Apply Vehicle Decay. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 27532.

No parameter properties were recorded for this function.

### GetProgress

Retrieves or computes Progress. Consult the recorded properties for available result fields; exact semantics are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27533.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `FloatProperty` |

### MulticastPlaySideToggleEffect

Operation named as a multicast concerning Play Side Toggle Effect. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27535.

| Exposed property | Reflection type |
| --- | --- |
| `BridgeSide` | `ByteProperty` |

### MulticastPlayTransitionEffects

Operation named as a multicast concerning Play Transition Effects. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27537.

| Exposed property | Reflection type |
| --- | --- |
| `NewState` | `ByteProperty` |
| `OldState` | `ByteProperty` |

### OnRep_StartTime

Replication notification for Start Time. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27540.

No parameter properties were recorded for this function.

### OnRep_State

Replication notification for State. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27541.

No parameter properties were recorded for this function.

## War.EffectSpawnerProxy

### OnRep_DestroyedSoundCue

Replication notification for Destroyed Sound Cue. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27581.

No parameter properties were recorded for this function.

### OnRep_DestroyedVFX

Replication notification for Destroyed VFX. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27582.

No parameter properties were recorded for this function.

## War.EmplacedWeapon

### OnRep_StashedAmmo

Replication notification for Stashed Ammo. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27586.

No parameter properties were recorded for this function.

## War.EmplacedWeaponAnimInstance

### AnimNotify_OnFiringComplete

Name suggests: Anim Notify On Firing Complete. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 27597.

| Exposed property | Reflection type |
| --- | --- |
| `Notify` | `ObjectProperty` |

### OnFiringComplete

Event handler or notification concerning Firing Complete. The trigger and side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27599.

No parameter properties were recorded for this function.

## War.EmplacementMortarMountComponent

### MulticastDamageDebug

Operation named as a multicast concerning Damage Debug. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27617.

| Exposed property | Reflection type |
| --- | --- |
| `AmmoPickupCDO` | `ObjectProperty` |
| `Location` | `StructProperty` |
| `TraceEnd` | `StructProperty` |
| `TraceStart` | `StructProperty` |

### MulticastPlayFiringFX

Operation named as a multicast concerning Play Firing FX. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27622.

| Exposed property | Reflection type |
| --- | --- |
| `AmmoPickupCDO` | `ObjectProperty` |

### ServerStartInvoke

Server-directed request concerning Start Invoke. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27624.

| Exposed property | Reflection type |
| --- | --- |
| `Distance` | `FloatProperty` |
| `ActivityStateChange` | `StructProperty` |

## War.EngineRailVehicle

### ClientSetBoosting

Client-directed operation concerning Set Boosting. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27631.

| Exposed property | Reflection type |
| --- | --- |
| `InBoosting` | `BoolProperty` |

### OnRep_HornActivated

Replication notification for Horn Activated. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27633.

No parameter properties were recorded for this function.

### ServerSetHornActivated

Server-directed request concerning Set Horn Activated. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27634.

| Exposed property | Reflection type |
| --- | --- |
| `InHornActivated` | `BoolProperty` |

## War.EnvironmentModification

### OnRep_CreationTime

Replication notification for Creation Time. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27750.

| Exposed property | Reflection type |
| --- | --- |
| `OldCreationTime` | `FloatProperty` |

### OnRep_DevastationHeatmap

Replication notification for Devastation Heatmap. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27752.

| Exposed property | Reflection type |
| --- | --- |
| `OldDevastationHeatmap` | `ArrayProperty` |

### OnRep_EncodedRemovedFoliageInstances

Replication notification for Encoded Removed Foliage Instances. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27755.

No parameter properties were recorded for this function.

### OnRep_QuantizedPuddleRainfall

Replication notification for Quantized Puddle Rainfall. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27756.

| Exposed property | Reflection type |
| --- | --- |
| `Prev` | `ArrayProperty` |

### OnRep_Seed

Replication notification for Seed. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27759.

No parameter properties were recorded for this function.

### ProcessDevastationHeatmapReplication

Name suggests: Process Devastation Heatmap Replication. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 27760.

| Exposed property | Reflection type |
| --- | --- |
| `OldDevastationHeatmap` | `ArrayProperty` |

## War.Explosive

### OnRep_Exploded

Replication notification for Exploded. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27809.

No parameter properties were recorded for this function.

## War.ExplosiveItemComponent

### MulticastPlayDeploySFX

Operation named as a multicast concerning Play Deploy SFX. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27829.

No parameter properties were recorded for this function.

### OnRep_IsEquipped

Refreshes the component state associated with the equipped flag. Used when initializing the native hammer component.

Evidence: **Observed in explorer testing**. Source: Historical object dump, line 27830.

No parameter properties were recorded for this function.

### ServerStartInvoke

Server-directed request concerning Start Invoke. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27831.

| Exposed property | Reflection type |
| --- | --- |
| `ActivityStateChange` | `StructProperty` |

## War.FacilityRefinery

### BPOnStateActive

Name suggests: BP On State Active. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 27649.

No parameter properties were recorded for this function.

### BPOnStateInactive

Name suggests: BP On State Inactive. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 27650.

No parameter properties were recorded for this function.

### MulticastSetMaxOrderCount

Operation named as a multicast concerning Set Max Order Count. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27651.

| Exposed property | Reflection type |
| --- | --- |
| `MaxOrderCount` | `ByteProperty` |

### OnRep_PowerGridInfo

Replication notification for Power Grid Info. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27653.

No parameter properties were recorded for this function.

### OnRep_ReplicatedIndex

Replication notification for Replicated Index. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27654.

No parameter properties were recorded for this function.

### OnRep_ReplicatedIsActive

Replication notification for Replicated Is Active. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27655.

No parameter properties were recorded for this function.

## War.FacilityRefineryUserComponent

### OnRep_ItemInputBuffer

Replication notification for Item Input Buffer. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27883.

No parameter properties were recorded for this function.

### OnRep_Order

Replication notification for Order. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27884.

No parameter properties were recorded for this function.

### OnRep_OrderCount

Replication notification for Order Count. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27885.

No parameter properties were recorded for this function.

### OnRep_PendingOrderCount

Replication notification for Pending Order Count. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27886.

No parameter properties were recorded for this function.

### ServerRetrieveResources

Server-directed request concerning Retrieve Resources. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27887.

| Exposed property | Reflection type |
| --- | --- |
| `bSubmitToStockpile` | `BoolProperty` |
| `bRetrieveAsCrates` | `BoolProperty` |
| `Amount` | `UInt16Property` |
| `ItemIndex` | `ByteProperty` |
| `ItemsType` | `EnumProperty` |

### ServerSetAccessLevel

Server-directed request concerning Set Access Level. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27894.

| Exposed property | Reflection type |
| --- | --- |
| `AccessLevel` | `EnumProperty` |

### ServerSetConversionInfo

Server-directed request concerning Set Conversion Info. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27897.

| Exposed property | Reflection type |
| --- | --- |
| `Index` | `Int8Property` |

### ServerStartNewOrderWithResources

Server-directed request concerning Start New Order With Resources. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27899.

| Exposed property | Reflection type |
| --- | --- |
| `Amount` | `UInt16Property` |
| `ItemIndex` | `ByteProperty` |
| `ItemsType` | `EnumProperty` |
| `Index` | `ByteProperty` |

### ServerSubmitResources

Server-directed request concerning Submit Resources. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27905.

| Exposed property | Reflection type |
| --- | --- |
| `Amount` | `UInt16Property` |
| `ItemIndex` | `ByteProperty` |
| `ItemsType` | `EnumProperty` |

## War.FestivalFlagHolder

### OnBeginOverlap

Event handler or notification concerning Begin Overlap. The trigger and side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27929.

| Exposed property | Reflection type |
| --- | --- |
| `SweepResult` | `StructProperty` |
| `bFromSweep` | `BoolProperty` |
| `OtherBodyIndex` | `IntProperty` |
| `OtherComp` | `ObjectProperty` |
| `OtherActor` | `ObjectProperty` |
| `OverlappedComponent` | `ObjectProperty` |

## War.FestivalFlagItemComponent

### OnRep_TeamID

Replication notification for Team ID. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27920.

No parameter properties were recorded for this function.

## War.FieldMachineGun

### GetGunnerYawAndPitch

Retrieves or computes Gunner Yaw And Pitch. Consult the recorded properties for available result fields; exact semantics are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27941.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `StructProperty` |
| `GunnerIndex` | `IntProperty` |

### GetIsFiring

Retrieves or computes Is Firing. Consult the recorded properties for available result fields; exact semantics are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27944.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `BoolProperty` |

## War.FireBarrel

### OnRep_bIsIgnited

Replication notification for b Is Ignited. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27952.

No parameter properties were recorded for this function.

## War.FirePit

### OnRep_FuelTankDiesel

Replication notification for Fuel Tank Diesel. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27964.

No parameter properties were recorded for this function.

## War.FiremanMountComponent

### MulticastBoostFX

Operation named as a multicast concerning Boost FX. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27960.

No parameter properties were recorded for this function.

### ServerBoost

Server-directed request concerning Boost. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27961.

| Exposed property | Reflection type |
| --- | --- |
| `ActivityStateChange` | `StructProperty` |

## War.FirstAidKitComponent

### OnRep_IsEquipped

Refreshes the component state associated with the equipped flag. Used when initializing the native hammer component.

Evidence: **Observed in explorer testing**. Source: Historical object dump, line 28004.

No parameter properties were recorded for this function.

### ServerCancelActivityState

Server-directed request concerning Cancel Activity State. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28005.

No parameter properties were recorded for this function.

### ServerStartActivityState

Server-directed request concerning Start Activity State. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28006.

| Exposed property | Reflection type |
| --- | --- |
| `ActivityStateChange` | `StructProperty` |

### ServerUseFirstAidKit

Server-directed request concerning Use First Aid Kit. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28008.

No parameter properties were recorded for this function.

## War.FlameActor

### BPDeactivate

Name suggests: BP Deactivate. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 27997.

No parameter properties were recorded for this function.

### BPOnFireIntensityChanged

Name suggests: BP On Fire Intensity Changed. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 27998.

| Exposed property | Reflection type |
| --- | --- |
| `NewIntensity` | `ByteProperty` |
| `Previous` | `ByteProperty` |

### BPUpdateWindDirection

Name suggests: BP Update Wind Direction. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 28001.

| Exposed property | Reflection type |
| --- | --- |
| `Direction` | `StructProperty` |

## War.FlameMountComponent

### OnRep_FlameImpactFXInfo

Replication notification for Flame Impact FX Info. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28033.

No parameter properties were recorded for this function.

### OnRep_FlameStreamFXParam

Replication notification for Flame Stream FX Param. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28034.

No parameter properties were recorded for this function.

## War.FlamethrowerWeaponComponent

### OnRep_FlameImpactFXInfo

Replication notification for Flame Impact FX Info. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28043.

No parameter properties were recorded for this function.

### OnRep_FlameStreamFXParam

Replication notification for Flame Stream FX Param. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28044.

No parameter properties were recorded for this function.

## War.FlatbedRailVehicle

### OnRep_CurrentShippable

Replication notification for Current Shippable. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28106.

No parameter properties were recorded for this function.

### OnRep_ShippableData

Replication notification for Shippable Data. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28107.

No parameter properties were recorded for this function.

## War.FlatbedTruck

### OnRep_CurrentShippable

Replication notification for Current Shippable. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28116.

No parameter properties were recorded for this function.

### OnRep_ShippableData

Replication notification for Shippable Data. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28117.

No parameter properties were recorded for this function.

## War.FortFirePit

### OnRep_FuelTankDiesel

Replication notification for Fuel Tank Diesel. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28156.

No parameter properties were recorded for this function.

## War.FortFireSuppression

### OnRep_IsDispensingWater

Replication notification for Is Dispensing Water. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28158.

No parameter properties were recorded for this function.

## War.FortStaticArtillery

### OnRep_IsFiring

Replication notification for Is Firing. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28200.

No parameter properties were recorded for this function.

## War.Freighter

### OnRep_CurrentShippables

Replication notification for Current Shippables. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28223.

No parameter properties were recorded for this function.

### OnRep_ShippableData

Replication notification for Shippable Data. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28224.

No parameter properties were recorded for this function.

### OnRep_State

Replication notification for State. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28225.

| Exposed property | Reflection type |
| --- | --- |
| `PreviousState` | `ByteProperty` |

### ServerToggleMode

Server-directed request concerning Toggle Mode. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28227.

| Exposed property | Reflection type |
| --- | --- |
| `bIsDeploy` | `BoolProperty` |

## War.FuelContainer

### OnRep_FuelTankerInfo

Replication notification for Fuel Tanker Info. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28254.

No parameter properties were recorded for this function.

## War.FuelItemComponent

### OnRep_IsEquipped

Refreshes the component state associated with the equipped flag. Used when initializing the native hammer component.

Evidence: **Observed in explorer testing**. Source: Historical object dump, line 28256.

No parameter properties were recorded for this function.

### ServerCancelActivityState

Server-directed request concerning Cancel Activity State. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28257.

No parameter properties were recorded for this function.

### ServerRefuelTarget

Server-directed request concerning Refuel Target. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28258.

No parameter properties were recorded for this function.

### ServerStartActivityState

Server-directed request concerning Start Activity State. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28259.

| Exposed property | Reflection type |
| --- | --- |
| `ActivityStateChange` | `StructProperty` |

## War.GangwayRamp

### OnRep_State

Replication notification for State. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28265.

| Exposed property | Reflection type |
| --- | --- |
| `PrevState` | `EnumProperty` |

## War.GarrisonHouse

### IsNeutralHouse

Queries whether Neutral House holds. The exact predicate is unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28285.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `BoolProperty` |

## War.Gate

### OnRep_GateState

Replication notification for Gate State. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28299.

No parameter properties were recorded for this function.

## War.GenericStockpileComponent

### OnRep_Items

Replication notification for Items. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28312.

No parameter properties were recorded for this function.

## War.GrenadeAdapterComponent

### ClientSetDesiredAmmoType

Client-directed operation concerning Set Desired Ammo Type. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28341.

| Exposed property | Reflection type |
| --- | --- |
| `InDesiredAmmoType` | `NameProperty` |

### MulticastPlayFX

Operation named as a multicast concerning Play FX. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28343.

No parameter properties were recorded for this function.

### OnRep_GrenadeMultiAmmo

Replication notification for Grenade Multi Ammo. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28344.

No parameter properties were recorded for this function.

### OnRep_IsBayonetMode

Replication notification for Is Bayonet Mode. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28345.

No parameter properties were recorded for this function.

### OnRep_IsGrenadeMode

Replication notification for Is Grenade Mode. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28346.

No parameter properties were recorded for this function.

### ServerBayonetAttack

Server-directed request concerning Bayonet Attack. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28347.

| Exposed property | Reflection type |
| --- | --- |
| `ActivityStateChange` | `StructProperty` |

### ServerReleaseGrenade

Server-directed request concerning Release Grenade. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28349.

| Exposed property | Reflection type |
| --- | --- |
| `ActivityStateChange` | `StructProperty` |
| `WeaponInvokeInfo` | `StructProperty` |

### ServerSetDesiredAmmoType

Server-directed request concerning Set Desired Ammo Type. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28352.

| Exposed property | Reflection type |
| --- | --- |
| `InDesiredAmmoType` | `NameProperty` |

### ServerToggleFireMode

Server-directed request concerning Toggle Fire Mode. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28354.

| Exposed property | Reflection type |
| --- | --- |
| `ActivityStateChange` | `StructProperty` |

## War.GrenadeGunnerMountComponent

### ServerSetDesiredAmmoType

Server-directed request concerning Set Desired Ammo Type. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28393.

| Exposed property | Reflection type |
| --- | --- |
| `InDesiredAmmoType` | `NameProperty` |

## War.GrenadeItemComponent

### OnRep_IsEquipped

Refreshes the component state associated with the equipped flag. Used when initializing the native hammer component.

Evidence: **Observed in explorer testing**. Source: Historical object dump, line 28398.

No parameter properties were recorded for this function.

### ServerOnFuseExpired

Server-directed request concerning On Fuse Expired. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28399.

| Exposed property | Reflection type |
| --- | --- |
| `Target` | `StructProperty` |
| `WeaponInvokeInfo` | `StructProperty` |

### ServerPullPin

Server-directed request concerning Pull Pin. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28402.

| Exposed property | Reflection type |
| --- | --- |
| `ActivityStateChange` | `StructProperty` |

### ServerThrowGrenade

Server-directed request concerning Throw Grenade. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28404.

| Exposed property | Reflection type |
| --- | --- |
| `Target` | `StructProperty` |
| `ActivityStateChange` | `StructProperty` |
| `SecondsOnFuse` | `FloatProperty` |
| `WeaponInvokeInfo` | `StructProperty` |

## War.GunTurret

### GetTrackingAngle

Retrieves or computes Tracking Angle. Consult the recorded properties for available result fields; exact semantics are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26923.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `FloatProperty` |

### OnRep_GunnerYaw

Replication notification for Gunner Yaw. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26925.

No parameter properties were recorded for this function.

## War.GunnerSupport

### CanFire

Checks whether Fire is allowed or possible. The exact requirements are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28420.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `BoolProperty` |
| `GunnerIndex` | `IntProperty` |

### CanRotate

Checks whether Rotate is allowed or possible. The exact requirements are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28423.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `BoolProperty` |
| `GunnerIndex` | `IntProperty` |

### GetGunnerYawAndPitch

Retrieves or computes Gunner Yaw And Pitch. Consult the recorded properties for available result fields; exact semantics are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28426.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `StructProperty` |
| `GunnerIndex` | `IntProperty` |

### GetLineOfSightLocation

Retrieves or computes Line Of Sight Location. Consult the recorded properties for available result fields; exact semantics are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28429.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `StructProperty` |
| `MuzzleIndex` | `IntProperty` |
| `GunnerIndex` | `IntProperty` |

### GetMuzzleSocketName

Retrieves or computes Muzzle Socket Name. Consult the recorded properties for available result fields; exact semantics are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28433.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `NameProperty` |
| `MuzzleIndex` | `IntProperty` |
| `GunnerIndex` | `IntProperty` |

### GetMuzzleTransformFromIndex

Retrieves or computes Muzzle Transform From Index. Consult the recorded properties for available result fields; exact semantics are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28437.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `StructProperty` |
| `MuzzleIndex` | `IntProperty` |
| `GunnerIndex` | `IntProperty` |

### GetNumMuzzleSockets

Retrieves or computes Num Muzzle Sockets. Consult the recorded properties for available result fields; exact semantics are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28441.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `IntProperty` |
| `GunnerIndex` | `IntProperty` |

### GetStashedAmmo

Retrieves or computes Stashed Ammo. Consult the recorded properties for available result fields; exact semantics are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28444.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `IntProperty` |
| `GunnerIndex` | `IntProperty` |

### GetStashedAmmoType

Retrieves or computes Stashed Ammo Type. Consult the recorded properties for available result fields; exact semantics are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28447.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `NameProperty` |
| `GunnerIndex` | `IntProperty` |

### GetTrackingSpeedModifier

Retrieves or computes Tracking Speed Modifier. Consult the recorded properties for available result fields; exact semantics are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28450.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `FloatProperty` |
| `GunnerIndex` | `IntProperty` |

### IsFiring

Queries whether Firing holds. The exact predicate is unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28453.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `BoolProperty` |
| `GunnerIndex` | `IntProperty` |

### IsGunnerDeployed

Queries whether Gunner Deployed holds. The exact predicate is unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28456.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `BoolProperty` |
| `bTestFullDeploy` | `BoolProperty` |
| `GunnerIndex` | `IntProperty` |

### IsGunnerWorking

Queries whether Gunner Working holds. The exact predicate is unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28460.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `BoolProperty` |
| `GunnerIndex` | `IntProperty` |

### SetGunnerWorking

Changes Gunner Working on the owner or supplied target. Required callbacks and authority conditions are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28463.

| Exposed property | Reflection type |
| --- | --- |
| `IsWorking` | `BoolProperty` |
| `GunnerIndex` | `IntProperty` |

### SetIsFiring

Changes Is Firing on the owner or supplied target. Required callbacks and authority conditions are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28466.

| Exposed property | Reflection type |
| --- | --- |
| `IsFiring` | `BoolProperty` |
| `GunnerIndex` | `IntProperty` |

### SetStashedAmmo

Changes Stashed Ammo on the owner or supplied target. Required callbacks and authority conditions are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28469.

| Exposed property | Reflection type |
| --- | --- |
| `AmmoName` | `NameProperty` |
| `AmmoAmount` | `IntProperty` |
| `GunnerIndex` | `IntProperty` |

### UpdateGunnerYawAndPitch

Updates Gunner Yaw And Pitch. The calculation and timing requirements are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28473.

| Exposed property | Reflection type |
| --- | --- |
| `YawAndPitch` | `StructProperty` |
| `GunnerIndex` | `IntProperty` |

## War.HalfTrack

### OnRep_GunnerYawAndPitch

Replication notification for Gunner Yaw And Pitch. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28476.

No parameter properties were recorded for this function.

### OnRep_StashedAmmo

Replication notification for Stashed Ammo. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28477.

No parameter properties were recorded for this function.

## War.HammerComponent

### MulticastOnGather

Operation named as a multicast concerning On Gather. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28504.

| Exposed property | Reflection type |
| --- | --- |
| `GatherResult` | `StructProperty` |
| `ImpactEffect` | `ClassProperty` |
| `Resource` | `ObjectProperty` |

### MulticastPlayImpactFX

Operation named as a multicast concerning Play Impact FX. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28508.

No parameter properties were recorded for this function.

## War.Harvester

### MulticastOnGather

Operation named as a multicast concerning On Gather. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28515.

| Exposed property | Reflection type |
| --- | --- |
| `GatherResult` | `StructProperty` |
| `Resource` | `ObjectProperty` |

### MulticastOnResourceSplit

Operation named as a multicast concerning On Resource Split. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28518.

No parameter properties were recorded for this function.

### OnRep_Action

Replication notification for Action. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28519.

No parameter properties were recorded for this function.

### ServerStartGrinding

Server-directed request concerning Start Grinding. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28520.

No parameter properties were recorded for this function.

### ServerStopAction

Server-directed request concerning Stop Action. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28521.

No parameter properties were recorded for this function.

## War.HeadlessPlayerController

### ClientParseCommand

Client-directed operation concerning Parse Command. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30017.

| Exposed property | Reflection type |
| --- | --- |
| `CommandString` | `StrProperty` |

## War.HeavyMachineGunItemComponent

### OnRep_IsEquipped

Refreshes the component state associated with the equipped flag. Used when initializing the native hammer component.

Evidence: **Observed in explorer testing**. Source: Historical object dump, line 25883.

No parameter properties were recorded for this function.

### OnRep_SimulatedHitNotify

Replication notification for Simulated Hit Notify. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25884.

No parameter properties were recorded for this function.

### ServerStartInvoke

Server-directed request concerning Start Invoke. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25885.

| Exposed property | Reflection type |
| --- | --- |
| `ActivityStateChange` | `StructProperty` |
| `InvokeInfo` | `StructProperty` |

### ServerStopInvoke

Server-directed request concerning Stop Invoke. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25888.

No parameter properties were recorded for this function.

## War.HitScanMountComponent

### MulticastSpawnTracerFX

Operation named as a multicast concerning Spawn Tracer FX. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28015.

No parameter properties were recorded for this function.

### OnRep_SimulatedHitNotify

Replication notification for Simulated Hit Notify. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28016.

No parameter properties were recorded for this function.

### ServerStartInvoke

Server-directed request concerning Start Invoke. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28017.

| Exposed property | Reflection type |
| --- | --- |
| `ActivityStateChange` | `StructProperty` |
| `InvokeInfo` | `StructProperty` |

### ServerStopInvoke

Server-directed request concerning Stop Invoke. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28020.

No parameter properties were recorded for this function.

## War.HitScanWeaponComponent

### OnRep_IsEquipped

Refreshes the component state associated with the equipped flag. Used when initializing the native hammer component.

Evidence: **Observed in explorer testing**. Source: Historical object dump, line 25983.

No parameter properties were recorded for this function.

### OnRep_SimulatedHitNotify

Replication notification for Simulated Hit Notify. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25984.

No parameter properties were recorded for this function.

### ServerStartInvoke

Server-directed request concerning Start Invoke. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25985.

| Exposed property | Reflection type |
| --- | --- |
| `ActivityStateChange` | `StructProperty` |
| `InvokeInfo` | `StructProperty` |

## War.InfantryRailVehicle

### OnRep_GunnerYawAndPitch

Replication notification for Gunner Yaw And Pitch. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25868.

No parameter properties were recorded for this function.

## War.InfantryRailVehicleAnimInstance

### AnimNotify_OnAlt02FiringOver

Name suggests: Anim Notify On Alt02 Firing Over. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 31631.

| Exposed property | Reflection type |
| --- | --- |
| `Notify` | `ObjectProperty` |

### AnimNotify_OnAltFiringOver

Name suggests: Anim Notify On Alt Firing Over. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 31633.

| Exposed property | Reflection type |
| --- | --- |
| `Notify` | `ObjectProperty` |

### AnimNotify_OnFiringOver

Name suggests: Anim Notify On Firing Over. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 31635.

| Exposed property | Reflection type |
| --- | --- |
| `Notify` | `ObjectProperty` |

## War.IntelCenter

### OnRep_GunnerYawAndPitch

Replication notification for Gunner Yaw And Pitch. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30078.

| Exposed property | Reflection type |
| --- | --- |
| `PreviousGunnerYawAndPitch` | `StructProperty` |

### OnRep_LastListenEndTime

Replication notification for Last Listen End Time. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30080.

| Exposed property | Reflection type |
| --- | --- |
| `Previous` | `FloatProperty` |

## War.IntelCenterMountComponent

### ServerFireListeningArea

Server-directed request concerning Fire Listening Area. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30098.

No parameter properties were recorded for this function.

### ServerSetDesiredPitch

Server-directed request concerning Set Desired Pitch. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30099.

| Exposed property | Reflection type |
| --- | --- |
| `Pitch` | `FloatProperty` |

## War.ItemComponent

### ClientSyncAmmo

Client-directed operation concerning Sync Ammo. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25429.

| Exposed property | Reflection type |
| --- | --- |
| `CurrentAmmo` | `IntProperty` |

## War.ItemHolderComponent

### ClientExportItem

Client-directed operation concerning Export Item. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27791.

| Exposed property | Reflection type |
| --- | --- |
| `SlotIndex` | `IntProperty` |

### ClientImportItem

Client-directed operation concerning Import Item. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27793.

| Exposed property | Reflection type |
| --- | --- |
| `ItemCDO` | `ObjectProperty` |

## War.ItemHolderUserComponent

### OnRep_Items

Replication notification for Items. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30109.

No parameter properties were recorded for this function.

## War.ItemPickup

### OnRep_ItemInstance

Replication notification for Item Instance. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25027.

No parameter properties were recorded for this function.

## War.LandingCraft

### GetBackHatchOpen

Retrieves or computes Back Hatch Open. Consult the recorded properties for available result fields; exact semantics are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30139.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `BoolProperty` |

## War.LandscapeDeformationManager

### DebugDrawEnvironmentalModification

Name suggests: Debug Draw Environmental Modification. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 30185.

| Exposed property | Reflection type |
| --- | --- |
| `Duration` | `FloatProperty` |

### DebugDrawModifiedLandscapes

Name suggests: Debug Draw Modified Landscapes. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 30187.

| Exposed property | Reflection type |
| --- | --- |
| `bDrawAll` | `BoolProperty` |
| `bDrawOriginal` | `BoolProperty` |
| `bPersistent` | `BoolProperty` |
| `Duration` | `FloatProperty` |

### VerifyLandscapeZ

Name suggests: Verify Landscape Z. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 30192.

| Exposed property | Reflection type |
| --- | --- |
| `Extent` | `FloatProperty` |
| `Y` | `FloatProperty` |
| `X` | `FloatProperty` |

## War.LargeItemComponent

### OnRep_IsEquipped

Refreshes the component state associated with the equipped flag. Used when initializing the native hammer component.

Evidence: **Observed in explorer testing**. Source: Historical object dump, line 27917.

No parameter properties were recorded for this function.

## War.LargeMaterialComponent

### MulticastPlayFX

Operation named as a multicast concerning Play FX. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30210.

No parameter properties were recorded for this function.

## War.LargeShip

### AddLightComponents

Adds Light Components. Exact ownership and registration behavior are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30212.

| Exposed property | Reflection type |
| --- | --- |
| `InLightComponents` | `ArrayProperty` |

### BPOnClientBeginPlay

Name suggests: BP On Client Begin Play. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 30215.

No parameter properties were recorded for this function.

### OnRep_AnchorState

Replication notification for Anchor State. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30216.

No parameter properties were recorded for this function.

### OnRep_DockedState

Replication notification for Docked State. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30217.

No parameter properties were recorded for this function.

### OnRep_ExtraItemHolders

Replication notification for Extra Item Holders. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30218.

No parameter properties were recorded for this function.

### OnRep_GunnerInfos

Replication notification for Gunner Infos. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30219.

| Exposed property | Reflection type |
| --- | --- |
| `LastGunnerInfos` | `ArrayProperty` |

### OnRep_Leaks

Replication notification for Leaks. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30222.

No parameter properties were recorded for this function.

## War.LargeShipAnimInstance

### AnimNotify_OnAlt05FiringOver

Name suggests: Anim Notify On Alt05 Firing Over. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 30287.

| Exposed property | Reflection type |
| --- | --- |
| `Notify` | `ObjectProperty` |

### AnimNotify_OnAlt06FiringOver

Name suggests: Anim Notify On Alt06 Firing Over. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 30289.

| Exposed property | Reflection type |
| --- | --- |
| `Notify` | `ObjectProperty` |

### AnimNotify_OnAlt07FiringOver

Name suggests: Anim Notify On Alt07 Firing Over. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 30291.

| Exposed property | Reflection type |
| --- | --- |
| `Notify` | `ObjectProperty` |

### AnimNotify_OnAlt08FiringOver

Name suggests: Anim Notify On Alt08 Firing Over. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 30293.

| Exposed property | Reflection type |
| --- | --- |
| `Notify` | `ObjectProperty` |

### AnimNotify_OnAlt09FiringOver

Name suggests: Anim Notify On Alt09 Firing Over. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 30295.

| Exposed property | Reflection type |
| --- | --- |
| `Notify` | `ObjectProperty` |

### AnimNotify_OnAlt10FiringOver

Name suggests: Anim Notify On Alt10 Firing Over. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 30297.

| Exposed property | Reflection type |
| --- | --- |
| `Notify` | `ObjectProperty` |

### AnimNotify_OnAlt11FiringOver

Name suggests: Anim Notify On Alt11 Firing Over. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 30299.

| Exposed property | Reflection type |
| --- | --- |
| `Notify` | `ObjectProperty` |

### AnimNotify_OnAlt12FiringOver

Name suggests: Anim Notify On Alt12 Firing Over. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 30301.

| Exposed property | Reflection type |
| --- | --- |
| `Notify` | `ObjectProperty` |

## War.LevelStreamingHex

### OnHidden

Event handler or notification concerning Hidden. The trigger and side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30432.

No parameter properties were recorded for this function.

### OnLoaded

Event handler or notification concerning Loaded. The trigger and side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30433.

No parameter properties were recorded for this function.

### OnShown

Event handler or notification concerning Shown. The trigger and side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30434.

No parameter properties were recorded for this function.

### OnUnloaded

Event handler or notification concerning Unloaded. The trigger and side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30435.

No parameter properties were recorded for this function.

## War.LightTank

### GetGunPitch

Retrieves or computes Gun Pitch. Consult the recorded properties for available result fields; exact semantics are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30436.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `FloatProperty` |

### GetGunYaw

Retrieves or computes Gun Yaw. Consult the recorded properties for available result fields; exact semantics are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30438.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `FloatProperty` |

### GetIsShooting

Retrieves or computes Is Shooting. Consult the recorded properties for available result fields; exact semantics are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30440.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `BoolProperty` |

### OnRep_GunnerYawAndPitch

Replication notification for Gunner Yaw And Pitch. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30442.

No parameter properties were recorded for this function.

### OnRep_StashedAmmo

Replication notification for Stashed Ammo. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30443.

No parameter properties were recorded for this function.

## War.LongRangeArtillery

### OnRep_GunnerYawAndPitch

Replication notification for Gunner Yaw And Pitch. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30471.

| Exposed property | Reflection type |
| --- | --- |
| `PreviousGunnerYawAndPitch` | `StructProperty` |

## War.LongRangeArtilleryMountComponent

### ServerDeploySelf

Server-directed request concerning Deploy Self. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30489.

No parameter properties were recorded for this function.

### ServerFireShell

Server-directed request concerning Fire Shell. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30490.

| Exposed property | Reflection type |
| --- | --- |
| `ActivityStateChange` | `StructProperty` |

### ServerSetDesiredPitch

Server-directed request concerning Set Desired Pitch. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30492.

| Exposed property | Reflection type |
| --- | --- |
| `Pitch` | `FloatProperty` |

## War.MainMenuPlayerController

### RefreshShardStatus

Name suggests: Refresh Shard Status. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 30638.

| Exposed property | Reflection type |
| --- | --- |
| `ShardId` | `IntProperty` |

## War.MaintenanceTunnelUserComponent

### ServerApplySettings

Server-directed request concerning Apply Settings. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30649.

| Exposed property | Reflection type |
| --- | --- |
| `Filter` | `UInt16Property` |
| `Range` | `FloatProperty` |

### ServerUpdateStructureCounts

Server-directed request concerning Update Structure Counts. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30652.

| Exposed property | Reflection type |
| --- | --- |
| `Filter` | `UInt16Property` |
| `Range` | `FloatProperty` |

## War.MapMarker

### BeginMarkerOverlap

Begins Marker Overlap. Required prior state is unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30678.

| Exposed property | Reflection type |
| --- | --- |
| `SweepResult` | `StructProperty` |
| `bFromSweep` | `BoolProperty` |
| `OtherBodyIndex` | `IntProperty` |
| `OtherComp` | `ObjectProperty` |
| `OtherActor` | `ObjectProperty` |
| `OverlappedComponent` | `ObjectProperty` |

## War.MassProductionFactory

### MulticastPlayShippableCrateFX

Operation named as a multicast concerning Play Shippable Crate FX. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32541.

No parameter properties were recorded for this function.

## War.MaterialOverrideBoxComponent

### OnBeginOverlap

Event handler or notification concerning Begin Overlap. The trigger and side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30694.

| Exposed property | Reflection type |
| --- | --- |
| `SweepResult` | `StructProperty` |
| `bFromSweep` | `BoolProperty` |
| `OtherBodyIndex` | `IntProperty` |
| `OtherComponent` | `ObjectProperty` |
| `OtherActor` | `ObjectProperty` |
| `OverlappedComponent` | `ObjectProperty` |

### OnEndOverlap

Event handler or notification concerning End Overlap. The trigger and side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30701.

| Exposed property | Reflection type |
| --- | --- |
| `OtherBodyIndex` | `IntProperty` |
| `OtherComponent` | `ObjectProperty` |
| `OtherActor` | `ObjectProperty` |
| `OverlappedComponent` | `ObjectProperty` |

## War.MeleeWeaponComponent

### ClientSetIsBlocking

Client-directed operation concerning Set Is Blocking. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30736.

| Exposed property | Reflection type |
| --- | --- |
| `bInIsblocking` | `BoolProperty` |

### MulticastSpawnImpactEffects

Operation named as a multicast concerning Spawn Impact Effects. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30738.

| Exposed property | Reflection type |
| --- | --- |
| `bWasCharged` | `BoolProperty` |
| `bWasBlocked` | `BoolProperty` |
| `SimulatedHitNotify` | `StructProperty` |

### OnRep_IsEquipped

Refreshes the component state associated with the equipped flag. Used when initializing the native hammer component.

Evidence: **Observed in explorer testing**. Source: Historical object dump, line 30742.

No parameter properties were recorded for this function.

### ServerSetIsBlocking

Server-directed request concerning Set Is Blocking. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30743.

| Exposed property | Reflection type |
| --- | --- |
| `bInIsblocking` | `BoolProperty` |

### ServerSimulateLongAttack

Server-directed request concerning Simulate Long Attack. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30745.

| Exposed property | Reflection type |
| --- | --- |
| `ActivityStateChange` | `StructProperty` |

### ServerSimulateQuickAttack

Server-directed request concerning Simulate Quick Attack. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30747.

| Exposed property | Reflection type |
| --- | --- |
| `ActivityStateChange` | `StructProperty` |

### ServerStartCharging

Server-directed request concerning Start Charging. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30749.

| Exposed property | Reflection type |
| --- | --- |
| `ActivityStateChange` | `StructProperty` |

### ServerStartInvoke

Server-directed request concerning Start Invoke. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30751.

No parameter properties were recorded for this function.

### ServerStopCharging

Server-directed request concerning Stop Charging. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30752.

No parameter properties were recorded for this function.

### ServerStopInvoke

Server-directed request concerning Stop Invoke. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30753.

No parameter properties were recorded for this function.

## War.Mine

### OnBeginOverlap

Event handler or notification concerning Begin Overlap. The trigger and side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30775.

| Exposed property | Reflection type |
| --- | --- |
| `SweepResult` | `StructProperty` |
| `bFromSweep` | `BoolProperty` |
| `OtherBodyIndex` | `IntProperty` |
| `OtherComp` | `ObjectProperty` |
| `OtherActor` | `ObjectProperty` |
| `OverlappedComponent` | `ObjectProperty` |

## War.MineSpline

### OnBeginOverlap

Event handler or notification concerning Begin Overlap. The trigger and side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30791.

| Exposed property | Reflection type |
| --- | --- |
| `SweepResult` | `StructProperty` |
| `bFromSweep` | `BoolProperty` |
| `OtherBodyIndex` | `IntProperty` |
| `OtherComp` | `ObjectProperty` |
| `OtherActor` | `ObjectProperty` |
| `OverlappedComponent` | `ObjectProperty` |

### OnRep_MineMask

Replication notification for Mine Mask. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30798.

| Exposed property | Reflection type |
| --- | --- |
| `PrevMask` | `UInt32Property` |

## War.MiscItemComponent

### OnRep_IsEquipped

Refreshes the component state associated with the equipped flag. Used when initializing the native hammer component.

Evidence: **Observed in explorer testing**. Source: Historical object dump, line 25449.

No parameter properties were recorded for this function.

## War.ModularMountsComponent

### OnRep_ActiveModularMounts

Replication notification for Active Modular Mounts. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30818.

No parameter properties were recorded for this function.

## War.MortarItemComponent

### ClientDrawDamageDebug

Client-directed operation concerning Draw Damage Debug. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30837.

| Exposed property | Reflection type |
| --- | --- |
| `Radius` | `FloatProperty` |
| `HitLocation` | `StructProperty` |

### MulticastPlayFiringFX

Operation named as a multicast concerning Play Firing FX. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30840.

| Exposed property | Reflection type |
| --- | --- |
| `AmmoPickup` | `ObjectProperty` |

### ServerFire

Server-directed request concerning Fire. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30842.

| Exposed property | Reflection type |
| --- | --- |
| `ActivityStateChange` | `StructProperty` |
| `Distance` | `FloatProperty` |

## War.MountComponent

### ClientSyncAmmo

Client-directed operation concerning Sync Ammo. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25743.

| Exposed property | Reflection type |
| --- | --- |
| `CurrentAmmo` | `IntProperty` |

### OnRep_IsEquipped

Refreshes the component state associated with the equipped flag. Used when initializing the native hammer component.

Evidence: **Observed in explorer testing**. Source: Historical object dump, line 25745.

No parameter properties were recorded for this function.

### OnRep_MountIndex

Replication notification for Mount Index. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25746.

No parameter properties were recorded for this function.

## War.MultiAmmoItemComponent

### ClientSetDesiredAmmoType

Client-directed operation concerning Set Desired Ammo Type. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30829.

| Exposed property | Reflection type |
| --- | --- |
| `InDesiredAmmoType` | `NameProperty` |

### OnRep_IsEquipped

Refreshes the component state associated with the equipped flag. Used when initializing the native hammer component.

Evidence: **Observed in explorer testing**. Source: Historical object dump, line 30831.

No parameter properties were recorded for this function.

### OnRep_MultiAmmo

Replication notification for Multi Ammo. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30832.

No parameter properties were recorded for this function.

### ServerSetDesiredAmmoType

Server-directed request concerning Set Desired Ammo Type. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30833.

| Exposed property | Reflection type |
| --- | --- |
| `InDesiredAmmoType` | `NameProperty` |

## War.MultiAmmoStructureMountComponent

### ServerSetDesiredAmmoType

Server-directed request concerning Set Desired Ammo Type. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27614.

| Exposed property | Reflection type |
| --- | --- |
| `InDesiredAmmoType` | `NameProperty` |

## War.MultiAmmoVehicleMountComponent

### ServerSetDesiredAmmoType

Server-directed request concerning Set Desired Ammo Type. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25770.

| Exposed property | Reflection type |
| --- | --- |
| `InDesiredAmmoType` | `NameProperty` |

## War.MultiplexedSkeletalMeshComponent

### SetEnabled

Changes Enabled on the owner or supplied target. Required callbacks and authority conditions are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30855.

| Exposed property | Reflection type |
| --- | --- |
| `IsEnabled` | `BoolProperty` |

## War.MultiplexedStaticMeshComponent

### SetEnabled

Changes Enabled on the owner or supplied target. Required callbacks and authority conditions are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30866.

| Exposed property | Reflection type |
| --- | --- |
| `IsEnabled` | `BoolProperty` |

## War.NewsItemImageDownloadTask

### OnImageDownloadFailed

Event handler or notification concerning Image Download Failed. The trigger and side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30632.

| Exposed property | Reflection type |
| --- | --- |
| `Texture` | `ObjectProperty` |

### OnImageDownloadSuccess

Event handler or notification concerning Image Download Success. The trigger and side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30634.

| Exposed property | Reflection type |
| --- | --- |
| `Texture` | `ObjectProperty` |

## War.OfflineCharacter

### BPApplyFatalHit

Name suggests: BP Apply Fatal Hit. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 30887.

No parameter properties were recorded for this function.

### MulticastApplyFatalHit

Operation named as a multicast concerning Apply Fatal Hit. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30888.

No parameter properties were recorded for this function.

## War.PipelineSilo

### OnRep_VisibleMeshes

Replication notification for Visible Meshes. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31161.

No parameter properties were recorded for this function.

## War.PipelineUserComponent

### OnRep_System

Replication notification for System. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31163.

No parameter properties were recorded for this function.

### ServerSetLiquidType

Server-directed request concerning Set Liquid Type. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31164.

| Exposed property | Reflection type |
| --- | --- |
| `DesiredCodeName` | `NameProperty` |

## War.PlayerCharacterMovementComponent

### CapsuleBeginOverlap

Name suggests: Capsule Begin Overlap. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 31481.

| Exposed property | Reflection type |
| --- | --- |
| `SweepResult` | `StructProperty` |
| `bFromSweep` | `BoolProperty` |
| `OtherBodyIndex` | `IntProperty` |
| `OtherComp` | `ObjectProperty` |
| `Other` | `ObjectProperty` |
| `OverlappedComp` | `ObjectProperty` |

### CapsuleEndOverlap

Name suggests: Capsule End Overlap. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 31488.

| Exposed property | Reflection type |
| --- | --- |
| `OtherBodyIndex` | `IntProperty` |
| `OtherComp` | `ObjectProperty` |
| `Other` | `ObjectProperty` |
| `OverlappedComp` | `ObjectProperty` |

## War.PlayerImposter

### OnRep_CustomizationVersion

Replication notification for Customization Version. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31497.

No parameter properties were recorded for this function.

## War.PowerPole

### OnRep_PowerGridInfo

Replication notification for Power Grid Info. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31588.

No parameter properties were recorded for this function.

## War.PowerPoleUserComponent

### OnRep_IsDisabled

Replication notification for Is Disabled. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31595.

No parameter properties were recorded for this function.

### ServerSetIsDisabled

Server-directed request concerning Set Is Disabled. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31596.

| Exposed property | Reflection type |
| --- | --- |
| `bInIsDisabled` | `BoolProperty` |

## War.ProjectileGunnerMountComponent

### AllSpawnFiringEffects

Name suggests: All Spawn Firing Effects. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 28367.

No parameter properties were recorded for this function.

### ServerSetPitch

Server-directed request concerning Set Pitch. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28368.

| Exposed property | Reflection type |
| --- | --- |
| `Pitch` | `FloatProperty` |

### ServerStartInvoke

Server-directed request concerning Start Invoke. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28370.

| Exposed property | Reflection type |
| --- | --- |
| `InDetonationDepth` | `FloatProperty` |
| `ActivityStateChange` | `StructProperty` |
| `InvokeInfo` | `StructProperty` |

### ServerStopInvoke

Server-directed request concerning Stop Invoke. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28374.

No parameter properties were recorded for this function.

## War.ProjectileItemComponent

### AllSpawnFiringEffects

Name suggests: All Spawn Firing Effects. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 31599.

No parameter properties were recorded for this function.

### ServerStartInvoke

Server-directed request concerning Start Invoke. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31600.

| Exposed property | Reflection type |
| --- | --- |
| `ActivityStateChange` | `StructProperty` |
| `InvokeInfo` | `StructProperty` |

## War.RWDSimVehicle

### ClientAdjustPositionRwd

Client-directed operation concerning Adjust Position Rwd. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25361.

| Exposed property | Reflection type |
| --- | --- |
| `SteeringAngle` | `FloatProperty` |
| `Adjustment` | `StructProperty` |
| `Timestamp` | `FloatProperty` |

### ClientAdjustPositionRwdTowing

Client-directed operation concerning Adjust Position Rwd Towing. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25365.

| Exposed property | Reflection type |
| --- | --- |
| `SteeringAngle` | `FloatProperty` |
| `TrailerAdjustment` | `StructProperty` |
| `Adjustment` | `StructProperty` |
| `Timestamp` | `FloatProperty` |

### ClientUpdateTrailer

Client-directed operation concerning Update Trailer. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25370.

| Exposed property | Reflection type |
| --- | --- |
| `NewTrailer` | `ObjectProperty` |
| `bHasTrailer` | `BoolProperty` |

### ClientVeryShortAdjustPositionRwd

Client-directed operation concerning Very Short Adjust Position Rwd. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25373.

| Exposed property | Reflection type |
| --- | --- |
| `Adjustment` | `StructProperty` |
| `Timestamp` | `FloatProperty` |

### ClientVeryShortAdjustPositionRwdTowing

Client-directed operation concerning Very Short Adjust Position Rwd Towing. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25376.

| Exposed property | Reflection type |
| --- | --- |
| `TrailerAdjustment` | `StructProperty` |
| `Adjustment` | `StructProperty` |
| `Timestamp` | `FloatProperty` |

### MulticastPlayHitchFX

Operation named as a multicast concerning Play Hitch FX. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25380.

| Exposed property | Reflection type |
| --- | --- |
| `bHitched` | `BoolProperty` |

### OnRep_RepRWDMovement

Replication notification for Rep RWD Movement. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25382.

No parameter properties were recorded for this function.

### OnRep_Tractor

Replication notification for Tractor. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25383.

No parameter properties were recorded for this function.

### ServerMoveDualNoBaseRwd

Server-directed request concerning Move Dual No Base Rwd. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25384.

| Exposed property | Reflection type |
| --- | --- |
| `Move` | `StructProperty` |
| `Dual` | `StructProperty` |

### ServerMoveDualRwd

Server-directed request concerning Move Dual Rwd. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25387.

| Exposed property | Reflection type |
| --- | --- |
| `Base` | `StructProperty` |
| `Move` | `StructProperty` |
| `Dual` | `StructProperty` |

### ServerMoveNoBaseRwd

Server-directed request concerning Move No Base Rwd. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25391.

| Exposed property | Reflection type |
| --- | --- |
| `Move` | `StructProperty` |

### ServerMoveNoBaseRwdTowing

Server-directed request concerning Move No Base Rwd Towing. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25393.

| Exposed property | Reflection type |
| --- | --- |
| `TrailerMove` | `StructProperty` |
| `Move` | `StructProperty` |

### ServerMoveRwd

Server-directed request concerning Move Rwd. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25396.

| Exposed property | Reflection type |
| --- | --- |
| `Base` | `StructProperty` |
| `Move` | `StructProperty` |

### ServerMoveRwdTowing

Server-directed request concerning Move Rwd Towing. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25399.

| Exposed property | Reflection type |
| --- | --- |
| `TrailerMove` | `StructProperty` |
| `Base` | `StructProperty` |
| `Move` | `StructProperty` |

## War.RailVehicle

### ClientRailAdjustPosition

Client-directed operation concerning Rail Adjust Position. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25805.

| Exposed property | Reflection type |
| --- | --- |
| `NewReplicatedMovement` | `ArrayProperty` |
| `ServerMovementMode` | `ByteProperty` |
| `Timestamp` | `FloatProperty` |

### ClientUpdateTrainInfo

Client-directed operation concerning Update Train Info. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25810.

| Exposed property | Reflection type |
| --- | --- |
| `RailVehicles` | `ArrayProperty` |

### OnRep_RailwayMovement

Replication notification for Railway Movement. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25813.

No parameter properties were recorded for this function.

### ServerRailMove

Server-directed request concerning Rail Move. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25814.

| Exposed property | Reflection type |
| --- | --- |
| `ClientMovementMode` | `ByteProperty` |
| `PackedClientDistance` | `FloatProperty` |
| `bClientTrackIsFront` | `BoolProperty` |
| `ClientTrack` | `ObjectProperty` |
| `View` | `UInt32Property` |
| `ClientRoll` | `ByteProperty` |
| `CompressedMoveFlags` | `ByteProperty` |
| `InAccel` | `StructProperty` |
| `Timestamp` | `FloatProperty` |

### ServerRailMoveDual

Server-directed request concerning Rail Move Dual. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25824.

| Exposed property | Reflection type |
| --- | --- |
| `ServerMovementMode` | `ByteProperty` |
| `PackedClientDistance` | `FloatProperty` |
| `bClientTrackIsFront` | `BoolProperty` |
| `ClientTrack` | `ObjectProperty` |
| `View` | `UInt32Property` |
| `ClientRoll` | `ByteProperty` |
| `NewFlags` | `ByteProperty` |
| `InAccel` | `StructProperty` |
| `Timestamp` | `FloatProperty` |
| `View0` | `UInt32Property` |
| `PendingFlags` | `ByteProperty` |
| `InAccel0` | `StructProperty` |
| `TimeStamp0` | `FloatProperty` |

### ServerRequestTrainInfo

Server-directed request concerning Request Train Info. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25838.

No parameter properties were recorded for this function.

## War.RailVehicleHospital

### OnRep_GunnerYawAndPitch

Replication notification for Gunner Yaw And Pitch. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31670.

No parameter properties were recorded for this function.

## War.RailwayTrack

### OnRep_IsDisabled

Replication notification for Is Disabled. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27055.

No parameter properties were recorded for this function.

### OnRep_SwitchStates

Replication notification for Switch States. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27056.

No parameter properties were recorded for this function.

## War.Refinery

### IsRefining

Queries whether Refining holds. The exact predicate is unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31697.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `BoolProperty` |

## War.ReserveStockpileUserComponent

### ClientShowStockpileResponse

Client-directed operation concerning Show Stockpile Response. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31737.

| Exposed property | Reflection type |
| --- | --- |
| `Response` | `EnumProperty` |

### OnRep_StockpileData

Replication notification for Stockpile Data. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31740.

| Exposed property | Reflection type |
| --- | --- |
| `PreviousStockpileDataList` | `ArrayProperty` |

### ServerAccessStockpile

Server-directed request concerning Access Stockpile. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31743.

| Exposed property | Reflection type |
| --- | --- |
| `PassCode` | `IntProperty` |

### ServerCreateStockpile

Server-directed request concerning Create Stockpile. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31745.

| Exposed property | Reflection type |
| --- | --- |
| `StockpileName` | `StrProperty` |

### ServerMakeVisible

Server-directed request concerning Make Visible. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31747.

| Exposed property | Reflection type |
| --- | --- |
| `bMakeVisible` | `BoolProperty` |
| `TargetStockpileName` | `StrProperty` |

### ServerRefreshExpiryTime

Server-directed request concerning Refresh Expiry Time. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31750.

No parameter properties were recorded for this function.

### ServerReleaseStockpile

Server-directed request concerning Release Stockpile. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31751.

| Exposed property | Reflection type |
| --- | --- |
| `StockpileName` | `StrProperty` |

### ServerResetAccess

Server-directed request concerning Reset Access. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31753.

| Exposed property | Reflection type |
| --- | --- |
| `StockpileName` | `StrProperty` |

### ServerSubmitContainer

Server-directed request concerning Submit Container. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31755.

| Exposed property | Reflection type |
| --- | --- |
| `Container` | `ObjectProperty` |
| `DestinationActor` | `ObjectProperty` |
| `TargetStockpile` | `StrProperty` |

### ServerSubmitItemsFromItemHolder

Server-directed request concerning Submit Items From Item Holder. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31759.

| Exposed property | Reflection type |
| --- | --- |
| `SourceItemHolder` | `ObjectProperty` |
| `DestinationActor` | `ObjectProperty` |
| `TargetStockpileName` | `StrProperty` |

### ServerSubmitItemsFromItemHolderFiltered

Server-directed request concerning Submit Items From Item Holder Filtered. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31763.

| Exposed property | Reflection type |
| --- | --- |
| `ItemFilter` | `StructProperty` |
| `SourceItemHolder` | `ObjectProperty` |
| `DestinationActor` | `ObjectProperty` |
| `TargetStockpileName` | `StrProperty` |

### ServerSubmitItemsFromPlayerStockpile

Server-directed request concerning Submit Items From Player Stockpile. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31768.

| Exposed property | Reflection type |
| --- | --- |
| `DestinationActor` | `ObjectProperty` |
| `TargetStockpileName` | `StrProperty` |

### ServerSubmitItemsFromPlayerStockpileFiltered

Server-directed request concerning Submit Items From Player Stockpile Filtered. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31771.

| Exposed property | Reflection type |
| --- | --- |
| `ItemFilter` | `StructProperty` |
| `DestinationActor` | `ObjectProperty` |
| `TargetStockpileName` | `StrProperty` |

### ServerSubmitShippableCrate

Server-directed request concerning Submit Shippable Crate. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31775.

| Exposed property | Reflection type |
| --- | --- |
| `ShippableCrate` | `ObjectProperty` |
| `DestinationActor` | `ObjectProperty` |
| `TargetStockpileName` | `StrProperty` |

### ServerSubmitVehicle

Server-directed request concerning Submit Vehicle. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31779.

| Exposed property | Reflection type |
| --- | --- |
| `Vehicle` | `ObjectProperty` |
| `DestinationActor` | `ObjectProperty` |
| `TargetStockpileName` | `StrProperty` |

### ServerTransferItemFromReserveToPublic

Server-directed request concerning Transfer Item From Reserve To Public. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31783.

| Exposed property | Reflection type |
| --- | --- |
| `Quantity` | `IntProperty` |
| `CodeName` | `NameProperty` |
| `SourceStockpileName` | `StrProperty` |

### ServerTransferItemFromReserveToReserve

Server-directed request concerning Transfer Item From Reserve To Reserve. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31787.

| Exposed property | Reflection type |
| --- | --- |
| `Quantity` | `IntProperty` |
| `CodeName` | `NameProperty` |
| `DestinationStockpileName` | `StrProperty` |
| `SourceStockpileName` | `StrProperty` |

### ServerTransferRequestFromReserveToReserve

Server-directed request concerning Transfer Request From Reserve To Reserve. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31792.

| Exposed property | Reflection type |
| --- | --- |
| `StockpileType` | `EnumProperty` |
| `Quantity` | `IntProperty` |
| `CodeName` | `NameProperty` |
| `DestinationStockpileName` | `StrProperty` |
| `SourceStockpileName` | `StrProperty` |

### ServerTransferRequestToPublic

Server-directed request concerning Transfer Request To Public. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31799.

| Exposed property | Reflection type |
| --- | --- |
| `StockpileType` | `EnumProperty` |
| `Quantity` | `IntProperty` |
| `CodeName` | `NameProperty` |
| `SourceStockpileName` | `StrProperty` |

## War.Resource

### BPOnGatherHit

Name suggests: BP On Gather Hit. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 31809.

| Exposed property | Reflection type |
| --- | --- |
| `GatherLevel` | `IntProperty` |
| `Gatherer` | `ObjectProperty` |

### OnRep_IsHighYield

Replication notification for Is High Yield. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31812.

| Exposed property | Reflection type |
| --- | --- |
| `bPreviousIsHighYield` | `BoolProperty` |

## War.ResourceField

### OnRep_ResourcesLeftToSpawn

Replication notification for Resources Left To Spawn. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31836.

No parameter properties were recorded for this function.

## War.ResourceMine

### IsProducing

Queries whether Producing holds. The exact predicate is unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31880.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `BoolProperty` |

## War.Rocket

### BPBeginLaunch

Name suggests: BP Begin Launch. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 31930.

No parameter properties were recorded for this function.

### OnRep_LiquidTank

Replication notification for Liquid Tank. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31931.

No parameter properties were recorded for this function.

### OnRep_State

Replication notification for State. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31932.

No parameter properties were recorded for this function.

## War.RocketFacility

### OnRep_TimeToLaunch

Replication notification for Time To Launch. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31955.

No parameter properties were recorded for this function.

## War.RocketLauncherProjectileDummy

### BPBeginLaunch

Name suggests: BP Begin Launch. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 31979.

No parameter properties were recorded for this function.

### SpoolupFinished

Name suggests: Spoolup Finished. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 31980.

No parameter properties were recorded for this function.

## War.RocketTarget

### OnRep_IsSirenActive

Replication notification for Is Siren Active. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31982.

No parameter properties were recorded for this function.

## War.RoomComponent

### MulticastPlayLeakFX

Operation named as a multicast concerning Play Leak FX. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31988.

| Exposed property | Reflection type |
| --- | --- |
| `LocalLocation` | `StructProperty` |

### OnRep_WaterLevel

Replication notification for Water Level. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31990.

No parameter properties were recorded for this function.

## War.RotatorMountComponent

### ServerOnMoveRight

Server-directed request concerning On Move Right. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32047.

| Exposed property | Reflection type |
| --- | --- |
| `Val` | `FloatProperty` |

## War.SensorOperatorMountComponent

### ServerStartInvoke

Server-directed request concerning Start Invoke. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32148.

| Exposed property | Reflection type |
| --- | --- |
| `bIsOmnidirectional` | `BoolProperty` |
| `ActivityStateChange` | `StructProperty` |

## War.ShipVehicle

### ClientAdjustPositionShip

Client-directed operation concerning Adjust Position Ship. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26069.

| Exposed property | Reflection type |
| --- | --- |
| `bBaseRelativePosition` | `BoolProperty` |
| `bHasBase` | `BoolProperty` |
| `NewBaseBoneName` | `NameProperty` |
| `NewBase` | `ObjectProperty` |
| `Adjustment` | `StructProperty` |
| `Timestamp` | `FloatProperty` |

### ClientVeryShortAdjustPositionShip

Client-directed operation concerning Very Short Adjust Position Ship. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26076.

| Exposed property | Reflection type |
| --- | --- |
| `bBaseRelativePosition` | `BoolProperty` |
| `bHasBase` | `BoolProperty` |
| `NewBaseBoneName` | `NameProperty` |
| `NewBase` | `ObjectProperty` |
| `Adjustment` | `StructProperty` |
| `Timestamp` | `FloatProperty` |

### OnPassengerAreaBeginOverlap

Event handler or notification concerning Passenger Area Begin Overlap. The trigger and side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26083.

| Exposed property | Reflection type |
| --- | --- |
| `SweepResult` | `StructProperty` |
| `bFromSweep` | `BoolProperty` |
| `OtherBodyIndex` | `IntProperty` |
| `OtherComp` | `ObjectProperty` |
| `OtherActor` | `ObjectProperty` |
| `OverlappedComponent` | `ObjectProperty` |

### OnPassengerAreaEndOverlap

Event handler or notification concerning Passenger Area End Overlap. The trigger and side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26090.

| Exposed property | Reflection type |
| --- | --- |
| `OtherBodyIndex` | `IntProperty` |
| `OtherComp` | `ObjectProperty` |
| `Other` | `ObjectProperty` |
| `OverlappedComp` | `ObjectProperty` |

### OnRep_RepShipMovement

Replication notification for Rep Ship Movement. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26095.

No parameter properties were recorded for this function.

### OnRep_StructureToIgnore

Replication notification for Structure To Ignore. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26096.

No parameter properties were recorded for this function.

### ServerMoveDualNoBaseShip

Server-directed request concerning Move Dual No Base Ship. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26097.

| Exposed property | Reflection type |
| --- | --- |
| `ClientMovementMode` | `ByteProperty` |
| `View` | `UInt32Property` |
| `ClientRoll` | `ByteProperty` |
| `NewFlags` | `ByteProperty` |
| `ClientLoc` | `StructProperty` |
| `InAccel` | `StructProperty` |
| `Timestamp` | `FloatProperty` |
| `View0` | `UInt32Property` |
| `PendingFlags` | `ByteProperty` |
| `InAccel0` | `StructProperty` |
| `TimeStamp0` | `FloatProperty` |

### ServerMoveDualShip

Server-directed request concerning Move Dual Ship. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26109.

| Exposed property | Reflection type |
| --- | --- |
| `ClientMovementMode` | `ByteProperty` |
| `ClientBaseBoneName` | `NameProperty` |
| `ClientMovementBase` | `ObjectProperty` |
| `View` | `UInt32Property` |
| `ClientRoll` | `ByteProperty` |
| `NewFlags` | `ByteProperty` |
| `ClientLoc` | `StructProperty` |
| `InAccel` | `StructProperty` |
| `Timestamp` | `FloatProperty` |
| `View0` | `UInt32Property` |
| `PendingFlags` | `ByteProperty` |
| `InAccel0` | `StructProperty` |
| `TimeStamp0` | `FloatProperty` |

### ServerMoveNoBaseShip

Server-directed request concerning Move No Base Ship. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26123.

| Exposed property | Reflection type |
| --- | --- |
| `ClientMovementMode` | `ByteProperty` |
| `View` | `UInt32Property` |
| `ClientRoll` | `ByteProperty` |
| `CompressedMoveFlags` | `ByteProperty` |
| `ClientLoc` | `StructProperty` |
| `InAccel` | `StructProperty` |
| `Timestamp` | `FloatProperty` |

### ServerMoveShip

Server-directed request concerning Move Ship. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26131.

| Exposed property | Reflection type |
| --- | --- |
| `ClientMovementMode` | `ByteProperty` |
| `ClientBaseBoneName` | `NameProperty` |
| `ClientMovementBase` | `ObjectProperty` |
| `View` | `UInt32Property` |
| `ClientRoll` | `ByteProperty` |
| `CompressedMoveFlags` | `ByteProperty` |
| `ClientLoc` | `StructProperty` |
| `InAccel` | `StructProperty` |
| `Timestamp` | `FloatProperty` |

## War.Shippable

### OnRep_ShippableData

Replication notification for Shippable Data. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32181.

No parameter properties were recorded for this function.

### OnRep_ShippableType

Replication notification for Shippable Type. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32182.

No parameter properties were recorded for this function.

## War.ShootingRangeArea

### OnOverlapBegin

Event handler or notification concerning Overlap Begin. The trigger and side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32201.

| Exposed property | Reflection type |
| --- | --- |
| `OtherActor` | `ObjectProperty` |
| `OverlappedActor` | `ObjectProperty` |

### OnOverlapEnd

Event handler or notification concerning Overlap End. The trigger and side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32204.

| Exposed property | Reflection type |
| --- | --- |
| `OtherActor` | `ObjectProperty` |
| `OverlappedActor` | `ObjectProperty` |

## War.ShotgunComponent

### OnRep_SimulatedHitNotifies

Replication notification for Simulated Hit Notifies. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32208.

No parameter properties were recorded for this function.

## War.ShovelComponent

### MulticastPlayFX

Operation named as a multicast concerning Play FX. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32213.

No parameter properties were recorded for this function.

## War.SimCharacter

### BPCinematicDeath

Name suggests: BP Cinematic Death. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 31175.

No parameter properties were recorded for this function.

### BPSetTeamVisuals

Name suggests: BP Set Team Visuals. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 31176.

| Exposed property | Reflection type |
| --- | --- |
| `VisualTeamId` | `IntProperty` |

### BPUpdateHeatVisuals

Name suggests: BP Update Heat Visuals. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 31178.

| Exposed property | Reflection type |
| --- | --- |
| `bState` | `BoolProperty` |

### BPUpdateMaterialParameters

Name suggests: BP Update Material Parameters. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 31180.

| Exposed property | Reflection type |
| --- | --- |
| `Position` | `StructProperty` |

### CheckForCover

Name suggests: Check For Cover. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 31182.

No parameter properties were recorded for this function.

### ClientAckActivityState

Client-directed operation concerning Ack Activity State. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31183.

| Exposed property | Reflection type |
| --- | --- |
| `SequenceNumber` | `ByteProperty` |

### ClientAddStability

Client-directed operation concerning Add Stability. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31185.

| Exposed property | Reflection type |
| --- | --- |
| `StabilityAmount` | `FloatProperty` |

### ClientAddSuppression

Client-directed operation concerning Add Suppression. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31187.

| Exposed property | Reflection type |
| --- | --- |
| `SuppressAmount` | `FloatProperty` |

### ClientAdjustPositionPlayer

Client-directed operation concerning Adjust Position Player. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31189.

| Exposed property | Reflection type |
| --- | --- |
| `Adjustment` | `StructProperty` |
| `Timestamp` | `FloatProperty` |

### ClientBeginWoundedState

Client-directed operation concerning Begin Wounded State. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31192.

No parameter properties were recorded for this function.

### ClientCannonLaunch

Client-directed operation concerning Cannon Launch. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31193.

| Exposed property | Reflection type |
| --- | --- |
| `LaunchVelocity` | `StructProperty` |

### ClientCarryWoundedSetupMovement

Client-directed operation concerning Carry Wounded Setup Movement. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31195.

| Exposed property | Reflection type |
| --- | --- |
| `bBeganCarrying` | `BoolProperty` |
| `WoundedCharacter` | `ObjectProperty` |

### ClientCorrectActivityState

Client-directed operation concerning Correct Activity State. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31198.

| Exposed property | Reflection type |
| --- | --- |
| `NewState` | `EnumProperty` |
| `HeldItemIndex` | `Int8Property` |
| `LastSuccessfulSequenceNumber` | `ByteProperty` |

### ClientInterruptActivityState

Client-directed operation concerning Interrupt Activity State. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31203.

| Exposed property | Reflection type |
| --- | --- |
| `SequenceNumber` | `ByteProperty` |

### ClientSetFlyMode

Client-directed operation concerning Set Fly Mode. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31205.

| Exposed property | Reflection type |
| --- | --- |
| `FlySpeed` | `FloatProperty` |
| `FlyHeight` | `FloatProperty` |
| `bInIsFlyMode` | `BoolProperty` |

### ClientSetGainingHeatFromHits

Client-directed operation concerning Set Gaining Heat From Hits. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31209.

| Exposed property | Reflection type |
| --- | --- |
| `bIsGaining` | `BoolProperty` |

### ClientSetItemHolderItems

Client-directed operation concerning Set Item Holder Items. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31211.

| Exposed property | Reflection type |
| --- | --- |
| `InItemHolderItems` | `ArrayProperty` |

### ClientSetNormalizedStamina

Client-directed operation concerning Set Normalized Stamina. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31214.

| Exposed property | Reflection type |
| --- | --- |
| `InNormalizedStamina` | `FloatProperty` |

### ClientSetUnmountPosition

Client-directed operation concerning Set Unmount Position. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31216.

| Exposed property | Reflection type |
| --- | --- |
| `Rotation` | `StructProperty` |
| `Position` | `StructProperty` |

### ClientSyncActivityStateSequence

Client-directed operation concerning Sync Activity State Sequence. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31219.

| Exposed property | Reflection type |
| --- | --- |
| `HeldItemIndex` | `Int8Property` |
| `CurrentSequenceNumber` | `ByteProperty` |

### ClientTraceActivity

Client-directed operation concerning Trace Activity. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31222.

| Exposed property | Reflection type |
| --- | --- |
| `NewTrace` | `StructProperty` |

### MulticastOnUniformMitigatedDamage

Operation named as a multicast concerning On Uniform Mitigated Damage. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31224.

| Exposed property | Reflection type |
| --- | --- |
| `DamageType` | `EnumProperty` |

### MulticastSetNormalizedStamina

Operation named as a multicast concerning Set Normalized Stamina. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31227.

| Exposed property | Reflection type |
| --- | --- |
| `InNormalizedStamina` | `FloatProperty` |

### MulticastSetStagger

Operation named as a multicast concerning Set Stagger. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31229.

| Exposed property | Reflection type |
| --- | --- |
| `InStagger` | `ByteProperty` |

### MulticastSpawnMeleeHitEffects

Operation named as a multicast concerning Spawn Melee Hit Effects. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31231.

| Exposed property | Reflection type |
| --- | --- |
| `SimulatedHitNotify` | `StructProperty` |

### OnRep_CharacterActivityState

Replication notification for Character Activity State. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31233.

No parameter properties were recorded for this function.

### OnRep_CurrentOccupiedStructure

Replication notification for Current Occupied Structure. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31234.

No parameter properties were recorded for this function.

### OnRep_CurrentVehicle

Replication notification for Current Vehicle. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31235.

| Exposed property | Reflection type |
| --- | --- |
| `PreviousVehicle` | `ObjectProperty` |

### OnRep_Encumbrance

Replication notification for Encumbrance. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31237.

No parameter properties were recorded for this function.

### OnRep_EquipmentItemHolderItems

Refreshes state associated with the replicated equipment-item array. Used after assigning the uniform or hammer to existing equipment slots.

Evidence: **Observed in explorer testing**. Source: Historical object dump, line 31238.

No parameter properties were recorded for this function.

### OnRep_Health

Replication notification for Health. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31239.

No parameter properties were recorded for this function.

### OnRep_IsBleeding

Replication notification for Is Bleeding. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31240.

No parameter properties were recorded for this function.

### OnRep_IsInScopeMode

Replication notification for Is In Scope Mode. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31241.

No parameter properties were recorded for this function.

### OnRep_IsWearingGasMask

Replication notification for Is Wearing Gas Mask. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31242.

No parameter properties were recorded for this function.

### OnRep_MountComponent

Replication notification for Mount Component. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31243.

No parameter properties were recorded for this function.

### OnRep_RepPlayerMovement

Replication notification for Rep Player Movement. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31244.

| Exposed property | Reflection type |
| --- | --- |
| `PrevSnapshot` | `StructProperty` |

### OnRep_TeamIdNotify

Replication notification for Team Id Notify. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31246.

No parameter properties were recorded for this function.

### OnRep_UniformType

Refreshes state associated with a replicated uniform type. Calling it made the assigned uniform visible, but did not initialize backpack slots in the copied client.

Evidence: **Observed in explorer testing**. Source: Historical object dump, line 31247.

No parameter properties were recorded for this function.

### OnRep_VisualCustomizationMaskNotify

Replication notification for Visual Customization Mask Notify. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31248.

No parameter properties were recorded for this function.

### OnRep_ZombieType

Replication notification for Zombie Type. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31249.

No parameter properties were recorded for this function.

### ServerCarryWounded

Server-directed request concerning Carry Wounded. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31250.

| Exposed property | Reflection type |
| --- | --- |
| `WoundedCharacter` | `ObjectProperty` |

### ServerChangeItemEquipState

Server-directed request concerning Change Item Equip State. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31252.

| Exposed property | Reflection type |
| --- | --- |
| `ActivityStateChange` | `StructProperty` |
| `bEquip` | `BoolProperty` |
| `Index` | `Int8Property` |

### ServerClimb

Server-directed request concerning Climb. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31256.

| Exposed property | Reflection type |
| --- | --- |
| `ActivityStateChange` | `StructProperty` |
| `InputDirection` | `StructProperty` |

### ServerClimbLadder

Server-directed request concerning Climb Ladder. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31259.

| Exposed property | Reflection type |
| --- | --- |
| `ActivityStateChange` | `StructProperty` |
| `bEntering` | `BoolProperty` |
| `LadderComponent` | `ObjectProperty` |

### ServerEnterVehicle

Server-directed request concerning Enter Vehicle. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31263.

| Exposed property | Reflection type |
| --- | --- |
| `SeatIndex` | `IntProperty` |
| `ActivityStateChange` | `StructProperty` |
| `EnterVehicleUseComponent` | `ObjectProperty` |
| `SimVehicle` | `ObjectProperty` |

### ServerExitVehicle

Server-directed request concerning Exit Vehicle. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31268.

| Exposed property | Reflection type |
| --- | --- |
| `ActivityStateChange` | `StructProperty` |
| `Vehicle` | `ObjectProperty` |

### ServerGiveUpFromWoundedState

Server-directed request concerning Give Up From Wounded State. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31271.

No parameter properties were recorded for this function.

### ServerLinkRailVehicles

Server-directed request concerning Link Rail Vehicles. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31272.

| Exposed property | Reflection type |
| --- | --- |
| `VehicleB` | `ObjectProperty` |
| `VehicleA` | `ObjectProperty` |

### ServerLinkRWDSimVehicles

Server-directed request concerning Link RWD Sim Vehicles. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31275.

| Exposed property | Reflection type |
| --- | --- |
| `VehicleB` | `ObjectProperty` |
| `VehicleA` | `ObjectProperty` |

### ServerModifyStructure

Server-directed request concerning Modify Structure. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31278.

| Exposed property | Reflection type |
| --- | --- |
| `CurrentModificationMask` | `IntProperty` |
| `Type` | `EnumProperty` |
| `Slot` | `ObjectProperty` |
| `ActivityStateChange` | `StructProperty` |

### ServerMountStructure

Server-directed request concerning Mount Structure. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31284.

| Exposed property | Reflection type |
| --- | --- |
| `ActivityStateChange` | `StructProperty` |
| `Structure` | `ObjectProperty` |

### ServerMoveMinimal

Server-directed request concerning Move Minimal. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31287.

| Exposed property | Reflection type |
| --- | --- |
| `ClientMovementMode` | `ByteProperty` |
| `View` | `UInt32Property` |
| `ClientRoll` | `ByteProperty` |
| `Timestamp` | `FloatProperty` |

### ServerOnUseFromVehicle

Server-directed request concerning On Use From Vehicle. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31292.

| Exposed property | Reflection type |
| --- | --- |
| `ActivityStateChange` | `StructProperty` |
| `Vehicle` | `ObjectProperty` |

### ServerPlayEmote

Server-directed request concerning Play Emote. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31295.

| Exposed property | Reflection type |
| --- | --- |
| `EmoteActivityState` | `EnumProperty` |

### ServerReload

Server-directed request concerning Reload. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31298.

| Exposed property | Reflection type |
| --- | --- |
| `ActivityStateChange` | `StructProperty` |
| `InHolder` | `ObjectProperty` |
| `AmmoIx` | `IntProperty` |

### ServerReloadFromWaterSource

Server-directed request concerning Reload From Water Source. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31302.

| Exposed property | Reflection type |
| --- | --- |
| `ActivityStateChange` | `StructProperty` |
| `RequestedSource` | `EnumProperty` |

### ServerSetIsInScopeMode

Server-directed request concerning Set Is In Scope Mode. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31306.

| Exposed property | Reflection type |
| --- | --- |
| `InIsInScopeMode` | `BoolProperty` |

### ServerSimulateMeleeAttack

Server-directed request concerning Simulate Melee Attack. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31308.

| Exposed property | Reflection type |
| --- | --- |
| `ActivityStateChange` | `StructProperty` |

### ServerSwitchSeats

Server-directed request concerning Switch Seats. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31310.

| Exposed property | Reflection type |
| --- | --- |
| `NewSeatIndex` | `IntProperty` |
| `ActivityStateChange` | `StructProperty` |
| `Vehicle` | `ObjectProperty` |

### ServerSyncLastWeaponInvoke

Server-directed request concerning Sync Last Weapon Invoke. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31314.

| Exposed property | Reflection type |
| --- | --- |
| `ClientWeaponInvoke` | `StructProperty` |

### ServerTakePickup

Requests taking a pickup. Guarding recursive re-entry prevented the observed stack overflow, but the request did not deliver starter items in this standalone setup.

Evidence: **Observed in explorer testing**. Source: Historical object dump, line 31316.

| Exposed property | Reflection type |
| --- | --- |
| `ItemPickup` | `ObjectProperty` |

### ServerToggleRailSwitch

Server-directed request concerning Toggle Rail Switch. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31318.

| Exposed property | Reflection type |
| --- | --- |
| `PathSocketId` | `IntProperty` |
| `RailwayTrack` | `ObjectProperty` |

### ServerUnlinkRWDSimVehicles

Server-directed request concerning Unlink RWD Sim Vehicles. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31321.

| Exposed property | Reflection type |
| --- | --- |
| `Tractor` | `ObjectProperty` |

### ServerUpdateAimYawAndPitch

Server-directed request concerning Update Aim Yaw And Pitch. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31323.

| Exposed property | Reflection type |
| --- | --- |
| `YawAndPitch` | `StructProperty` |

### ServerUseFloodable

Server-directed request concerning Use Floodable. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31325.

| Exposed property | Reflection type |
| --- | --- |
| `FloodableComponent` | `ObjectProperty` |

### ServerUseItem

Server-directed request concerning Use Item. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31327.

| Exposed property | Reflection type |
| --- | --- |
| `InHolder` | `ObjectProperty` |
| `Index` | `Int8Property` |

### ServerUseShipFlagVolume

Server-directed request concerning Use Ship Flag Volume. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31330.

| Exposed property | Reflection type |
| --- | --- |
| `bIsMovement` | `BoolProperty` |
| `FlagIndex` | `ByteProperty` |
| `ShipVehicle` | `ObjectProperty` |

### ServerUseShipHatch

Server-directed request concerning Use Ship Hatch. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31334.

| Exposed property | Reflection type |
| --- | --- |
| `HatchComponent` | `ObjectProperty` |

### SlowTick

Name suggests: Slow Tick. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 31336.

No parameter properties were recorded for this function.

## War.SimGameMode

### HeadlessCommand

Name suggests: Headless Command. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 32222.

| Exposed property | Reflection type |
| --- | --- |
| `Command` | `StrProperty` |

### HeadlessServerCommand

Name suggests: Headless Server Command. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 32224.

| Exposed property | Reflection type |
| --- | --- |
| `Command` | `StrProperty` |

## War.SimGameState

### GetWindVector

Retrieves or computes Wind Vector. Consult the recorded properties for available result fields; exact semantics are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32274.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `StructProperty` |

### MulticastRemoveOfflinePlayerState

Operation named as a multicast concerning Remove Offline Player State. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32276.

| Exposed property | Reflection type |
| --- | --- |
| `OnlineID` | `StrProperty` |

### MulticastServerTimestamp

Operation named as a multicast concerning Server Timestamp. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32278.

| Exposed property | Reflection type |
| --- | --- |
| `ServerTimestamp` | `StructProperty` |

### MulticastToggleEarlyWarRestrictionOverride

Operation named as a multicast concerning Toggle Early War Restriction Override. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32280.

No parameter properties were recorded for this function.

### OnRep_ColonialTechTree

Replication notification for Colonial Tech Tree. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32281.

No parameter properties were recorded for this function.

### OnRep_GameplayFlags

Replication notification for Gameplay Flags. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32282.

No parameter properties were recorded for this function.

### OnRep_InitialReplicatedServerTimestamp

Replication notification for Initial Replicated Server Timestamp. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32283.

No parameter properties were recorded for this function.

### OnRep_WardenTechTree

Replication notification for Warden Tech Tree. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32284.

No parameter properties were recorded for this function.

### OnRep_WorldWeatherState

Replication notification for World Weather State. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32285.

No parameter properties were recorded for this function.

## War.SimPlayerController

### CaptureDebugScreenshot

Name suggests: Capture Debug Screenshot. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 29092.

No parameter properties were recorded for this function.

### Client_ShowCommendNotification

Client-directed operation concerning Show Commend Notification. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29093.

| Exposed property | Reflection type |
| --- | --- |
| `NotificationText` | `TextProperty` |

### Client_ShowHUDNotification

Client-directed operation concerning Show HUD Notification. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29095.

| Exposed property | Reflection type |
| --- | --- |
| `NotificationText` | `TextProperty` |

### Client_ShowHUDNotificationDuration

Client-directed operation concerning Show HUD Notification Duration. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29097.

| Exposed property | Reflection type |
| --- | --- |
| `Duration` | `FloatProperty` |
| `NotificationText` | `TextProperty` |

### Client_ShowTargetingRangeResults

Client-directed operation concerning Show Targeting Range Results. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29100.

| Exposed property | Reflection type |
| --- | --- |
| `Range` | `FloatProperty` |
| `Damage` | `FloatProperty` |

### ClientAdminAlertMessage

Client-directed operation concerning Admin Alert Message. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29103.

| Exposed property | Reflection type |
| --- | --- |
| `DurationSecs` | `FloatProperty` |
| `MsgString` | `StrProperty` |

### ClientAdminDownloadClientConfig

Client-directed operation concerning Admin Download Client Config. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29106.

| Exposed property | Reflection type |
| --- | --- |
| `ClientConfigTypeName` | `NameProperty` |

### ClientAdminMessage

Client-directed operation concerning Admin Message. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29108.

| Exposed property | Reflection type |
| --- | --- |
| `S` | `StrProperty` |

### ClientAdminMessageList

Client-directed operation concerning Admin Message List. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29110.

| Exposed property | Reflection type |
| --- | --- |
| `MessageList` | `ArrayProperty` |

### ClientAdminMessageUnformatted

Client-directed operation concerning Admin Message Unformatted. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29113.

| Exposed property | Reflection type |
| --- | --- |
| `Message` | `StrProperty` |

### ClientAlertAFKTimeoutPending

Client-directed operation concerning Alert AFK Timeout Pending. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29115.

No parameter properties were recorded for this function.

### ClientAlertMessage

Client-directed operation concerning Alert Message. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29116.

| Exposed property | Reflection type |
| --- | --- |
| `DurationSecs` | `FloatProperty` |
| `MsgString` | `StrProperty` |

### ClientAlertTeamKill

Client-directed operation concerning Alert Team Kill. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29119.

No parameter properties were recorded for this function.

### ClientAlertTownBuilt

Client-directed operation concerning Alert Town Built. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29120.

| Exposed property | Reflection type |
| --- | --- |
| `AlertInfo` | `StructProperty` |

### ClientAlertTownDestroyed

Client-directed operation concerning Alert Town Destroyed. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29122.

| Exposed property | Reflection type |
| --- | --- |
| `AlertInfo` | `StructProperty` |

### ClientAlertTownUnderAttack

Client-directed operation concerning Alert Town Under Attack. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29124.

| Exposed property | Reflection type |
| --- | --- |
| `AlertInfo` | `StructProperty` |

### ClientAlertWarOpsMessage

Client-directed operation concerning Alert War Ops Message. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29126.

| Exposed property | Reflection type |
| --- | --- |
| `AlertInfo` | `StructProperty` |

### ClientAllowHammerToBuildAll

Requests the client-side build-all hammer setting. In this standalone mod, recursive re-entry must be guarded. Unlocking the faction tech actors was also necessary before the catalog became selectable.

Evidence: **Observed in explorer testing**. Source: Historical object dump, line 29128.

| Exposed property | Reflection type |
| --- | --- |
| `bAllowHammerToBuildAll` | `BoolProperty` |

### ClientBeaconLoadTest

Client-directed operation concerning Beacon Load Test. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29130.

| Exposed property | Reflection type |
| --- | --- |
| `Duration` | `UInt32Property` |
| `Interval` | `UInt32Property` |
| `NumBeacons` | `UInt32Property` |
| `MapCodename` | `StrProperty` |
| `RegionConnectionInfo` | `StructProperty` |

### ClientChatMessage

Client-directed operation concerning Chat Message. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29136.

| Exposed property | Reflection type |
| --- | --- |
| `bIsEnabled` | `BoolProperty` |
| `ReportingWhisperToSelf` | `BoolProperty` |
| `BroadcastLanguage` | `EnumProperty` |
| `MsgString` | `StrProperty` |
| `SenderPlayerState` | `ObjectProperty` |
| `Channel` | `EnumProperty` |

### ClientChatMessageWithTag

Client-directed operation concerning Chat Message With Tag. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29145.

| Exposed property | Reflection type |
| --- | --- |
| `bIsEnabled` | `BoolProperty` |
| `ReportingWhisperToSelf` | `BoolProperty` |
| `BroadcastLanguage` | `EnumProperty` |
| `MsgString` | `StrProperty` |
| `SenderRegimentTag` | `StrProperty` |
| `SenderPlayerState` | `ObjectProperty` |
| `Channel` | `EnumProperty` |

### ClientClaimStructureMulti

Client-directed operation concerning Claim Structure Multi. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29155.

| Exposed property | Reflection type |
| --- | --- |
| `bIsRefresh` | `BoolProperty` |
| `Amount` | `IntProperty` |

### ClientClearAdminAlertMessages

Client-directed operation concerning Clear Admin Alert Messages. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29158.

No parameter properties were recorded for this function.

### ClientClearSquadList

Client-directed operation concerning Clear Squad List. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29159.

No parameter properties were recorded for this function.

### ClientConfirmAdminDestroy

Client-directed operation concerning Confirm Admin Destroy. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29160.

| Exposed property | Reflection type |
| --- | --- |
| `ObjectName` | `NameProperty` |

### ClientCopyToClipboard

Client-directed operation concerning Copy To Clipboard. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29162.

| Exposed property | Reflection type |
| --- | --- |
| `String` | `StrProperty` |

### ClientCreateDebugMapPost

Client-directed operation concerning Create Debug Map Post. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29164.

| Exposed property | Reflection type |
| --- | --- |
| `Text` | `TextProperty` |

### ClientDirectTravelToWorldConquestMap

Client-directed operation concerning Direct Travel To World Conquest Map. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Current runtime log (parameter metadata unavailable), line 371.

No parameter properties were recorded for this function.

### ClientDisruptivePlacementMessage

Client-directed operation concerning Disruptive Placement Message. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29166.

| Exposed property | Reflection type |
| --- | --- |
| `WarGridCoordinate` | `StructProperty` |
| `CodeName` | `NameProperty` |
| `PlayerName` | `StrProperty` |

### ClientDrawDebugVehicleHitbox

Client-directed operation concerning Draw Debug Vehicle Hitbox. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29170.

| Exposed property | Reflection type |
| --- | --- |
| `CollisionResponseToPawn` | `ByteProperty` |
| `Rotation` | `StructProperty` |
| `Extents` | `StructProperty` |
| `Position` | `StructProperty` |
| `SimVehicle` | `ObjectProperty` |

### ClientEnterBuildGhostMode

Client-directed operation concerning Enter Build Ghost Mode. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29176.

| Exposed property | Reflection type |
| --- | --- |
| `StructureCodeName` | `NameProperty` |

### ClientEnterRecoveryMode

Client-directed operation concerning Enter Recovery Mode. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29178.

| Exposed property | Reflection type |
| --- | --- |
| `Duration` | `FloatProperty` |

### ClientExitRecoveryMode

Client-directed operation concerning Exit Recovery Mode. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29180.

No parameter properties were recorded for this function.

### ClientFactionLockAlert

Client-directed operation concerning Faction Lock Alert. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29181.

| Exposed property | Reflection type |
| --- | --- |
| `FactionLockTimespan` | `StructProperty` |
| `TeamId` | `EnumProperty` |

### ClientFriendlyFireMessage

Client-directed operation concerning Friendly Fire Message. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29185.

| Exposed property | Reflection type |
| --- | --- |
| `PlayerName` | `StrProperty` |

### ClientFullRepairResponse

Client-directed operation concerning Full Repair Response. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29187.

| Exposed property | Reflection type |
| --- | --- |
| `Response` | `EnumProperty` |

### ClientGenerateWarStartImage

Client-directed operation concerning Generate War Start Image. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29190.

| Exposed property | Reflection type |
| --- | --- |
| `MapPositionOffset` | `StructProperty` |
| `ImageWidth` | `FloatProperty` |

### ClientGetSquadIdFromSquadName

Client-directed operation concerning Get Squad Id From Squad Name. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29193.

| Exposed property | Reflection type |
| --- | --- |
| `SquadName` | `StrProperty` |

### ClientGotoScreen

Client-directed operation concerning Goto Screen. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29195.

| Exposed property | Reflection type |
| --- | --- |
| `SimScreen` | `EnumProperty` |

### ClientJoinWarResponse

Client-directed operation concerning Join War Response. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29198.

| Exposed property | Reflection type |
| --- | --- |
| `SignedPlayerServerData` | `StructProperty` |
| `ShardId` | `IntProperty` |
| `StructureLayers` | `UInt32Property` |
| `bHadTravelReservation` | `BoolProperty` |
| `GameplayParams` | `StructProperty` |
| `ResponseType` | `EnumProperty` |

### ClientModDestroySignPost

Client-directed operation concerning Mod Destroy Sign Post. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29206.

No parameter properties were recorded for this function.

### ClientNotifyCommend

Client-directed operation concerning Notify Commend. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29207.

| Exposed property | Reflection type |
| --- | --- |
| `OnlineID` | `StrProperty` |
| `PlayerName` | `StrProperty` |

### ClientOnChannelJoinTokenReceived

Client-directed operation concerning On Channel Join Token Received. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29210.

| Exposed property | Reflection type |
| --- | --- |
| `ChannelJoinToken` | `StrProperty` |
| `ChannelName` | `StrProperty` |
| `ChannelType` | `EnumProperty` |

### ClientOnIncomingSensorPing

Client-directed operation concerning On Incoming Sensor Ping. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29215.

| Exposed property | Reflection type |
| --- | --- |
| `SensorPingResponse` | `StructProperty` |

### ClientOnIntelCenterFireListeningAreaEvent

Client-directed operation concerning On Intel Center Fire Listening Area Event. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29217.

| Exposed property | Reflection type |
| --- | --- |
| `Location` | `StructProperty` |
| `IntelCenter` | `ObjectProperty` |

### ClientOnLongRangeArtilleryFireShellEvent

Client-directed operation concerning On Long Range Artillery Fire Shell Event. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29220.

| Exposed property | Reflection type |
| --- | --- |
| `LongRangeArtilleryType` | `EnumProperty` |
| `Location` | `StructProperty` |
| `LongRangeArtillery` | `ObjectProperty` |

### ClientOnOccupyError

Client-directed operation concerning On Occupy Error. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29225.

No parameter properties were recorded for this function.

### ClientOnOccupySuccess

Client-directed operation concerning On Occupy Success. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29226.

No parameter properties were recorded for this function.

### ClientOnOutgoingSensorPing

Client-directed operation concerning On Outgoing Sensor Ping. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29227.

No parameter properties were recorded for this function.

### ClientOnProfileDownloadComplete

Client-directed operation concerning On Profile Download Complete. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29228.

| Exposed property | Reflection type |
| --- | --- |
| `bIsRegionTravelling` | `BoolProperty` |

### ClientOnRocketGroundZeroEvent

Client-directed operation concerning On Rocket Ground Zero Event. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29230.

| Exposed property | Reflection type |
| --- | --- |
| `Location` | `StructProperty` |

### ClientOnServerTravelAllowed

Client-directed operation concerning On Server Travel Allowed. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29232.

No parameter properties were recorded for this function.

### ClientOnShippableResponse

Client-directed operation concerning On Shippable Response. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29233.

| Exposed property | Reflection type |
| --- | --- |
| `ShippableStatus` | `ByteProperty` |

### ClientOnUseComponentUsed

Client-directed operation concerning On Use Component Used. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29235.

| Exposed property | Reflection type |
| --- | --- |
| `UseComponent` | `ObjectProperty` |

### ClientOnVacateSuccess

Client-directed operation concerning On Vacate Success. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29237.

No parameter properties were recorded for this function.

### ClientOnVehicleExitFailure

Client-directed operation concerning On Vehicle Exit Failure. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29238.

No parameter properties were recorded for this function.

### ClientOnVehicleMountError

Client-directed operation concerning On Vehicle Mount Error. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29239.

No parameter properties were recorded for this function.

### ClientOpenVehicleResponse

Client-directed operation concerning Open Vehicle Response. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29240.

| Exposed property | Reflection type |
| --- | --- |
| `OpenVehicleInventoryResponse` | `EnumProperty` |
| `SimVehicle` | `ObjectProperty` |

### ClientProcessCommand

Client-directed operation concerning Process Command. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29244.

| Exposed property | Reflection type |
| --- | --- |
| `Data` | `ArrayProperty` |
| `ID` | `IntProperty` |

### ClientQueueMainMenuPrompt

Client-directed operation concerning Queue Main Menu Prompt. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29248.

| Exposed property | Reflection type |
| --- | --- |
| `PromptType` | `EnumProperty` |

### ClientReceiveEmptyMapItemDetails

Client-directed operation concerning Receive Empty Map Item Details. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29251.

| Exposed property | Reflection type |
| --- | --- |
| `SerialNumber` | `IntProperty` |
| `Index` | `UInt32Property` |
| `MapId` | `EnumProperty` |

### ClientReceiveEmptyMapPostDetails

Client-directed operation concerning Receive Empty Map Post Details. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29256.

| Exposed property | Reflection type |
| --- | --- |
| `MapPostID` | `IntProperty` |

### ClientReceiveInfo

Client-directed operation concerning Receive Info. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29258.

No parameter properties were recorded for this function.

### ClientReceiveListeningAreaDetails

Client-directed operation concerning Receive Listening Area Details. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29259.

| Exposed property | Reflection type |
| --- | --- |
| `InListeningAreaDetails` | `ArrayProperty` |

### ClientReceiveMapItemDetails

Client-directed operation concerning Receive Map Item Details. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29262.

| Exposed property | Reflection type |
| --- | --- |
| `MapItemDetails` | `StructProperty` |
| `SerialNumber` | `IntProperty` |
| `Index` | `UInt32Property` |
| `MapId` | `EnumProperty` |

### ClientReceiveMapPostDetails

Client-directed operation concerning Receive Map Post Details. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29268.

| Exposed property | Reflection type |
| --- | --- |
| `MapPostDetails` | `StructProperty` |
| `MapPostID` | `IntProperty` |

### ClientReceiveNetworkTechStatus

Client-directed operation concerning Receive Network Tech Status. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29271.

| Exposed property | Reflection type |
| --- | --- |
| `NetworkStatus` | `StructProperty` |
| `Structure` | `ObjectProperty` |

### ClientReceiveOnlineIDInfo

Client-directed operation concerning Receive Online ID Info. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29274.

| Exposed property | Reflection type |
| --- | --- |
| `OnlineID` | `StrProperty` |

### ClientReceiveRegionMinimalData

Client-directed operation concerning Receive Region Minimal Data. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29276.

| Exposed property | Reflection type |
| --- | --- |
| `RegionMinimalData` | `StructProperty` |
| `MapId` | `EnumProperty` |

### ClientReceiveRocketAlert

Client-directed operation concerning Receive Rocket Alert. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29280.

| Exposed property | Reflection type |
| --- | --- |
| `LaunchAlert` | `StructProperty` |

### ClientReceiveRocketUpdateAlert

Client-directed operation concerning Receive Rocket Update Alert. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29282.

| Exposed property | Reflection type |
| --- | --- |
| `LaunchUpdateAlert` | `StructProperty` |

### ClientReceiveStockpileAccessEvents

Client-directed operation concerning Receive Stockpile Access Events. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29284.

| Exposed property | Reflection type |
| --- | --- |
| `Events` | `ArrayProperty` |
| `CategoryType` | `EnumProperty` |
| `GenericStockpileComponent` | `ObjectProperty` |

### ClientReceiveTechResponse

Client-directed operation concerning Receive Tech Response. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29290.

| Exposed property | Reflection type |
| --- | --- |
| `TechResponse` | `ByteProperty` |

### ClientReceiveTransactionResponse

Client-directed operation concerning Receive Transaction Response. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29292.

| Exposed property | Reflection type |
| --- | --- |
| `Response` | `EnumProperty` |

### ClientReceiveTravelInfo

Client-directed operation concerning Receive Travel Info. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29295.

| Exposed property | Reflection type |
| --- | --- |
| `bIsRecovery` | `BoolProperty` |
| `Success` | `BoolProperty` |
| `TravelPoint` | `StructProperty` |
| `TargetMapID` | `EnumProperty` |
| `TravelInfo` | `StructProperty` |

### ClientReconnectToVoiceChat

Client-directed operation concerning Reconnect To Voice Chat. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29302.

No parameter properties were recorded for this function.

### ClientRefinementOrderResponse

Client-directed operation concerning Refinement Order Response. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29303.

| Exposed property | Reflection type |
| --- | --- |
| `Response` | `EnumProperty` |

### ClientResetRetrieveState

Client-directed operation concerning Reset Retrieve State. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29306.

| Exposed property | Reflection type |
| --- | --- |
| `Response` | `EnumProperty` |

### ClientResetStructureClaimStatus

Client-directed operation concerning Reset Structure Claim Status. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29309.

| Exposed property | Reflection type |
| --- | --- |
| `TargetStructure` | `ObjectProperty` |

### ClientResistanceStartingAlert

Client-directed operation concerning Resistance Starting Alert. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29311.

| Exposed property | Reflection type |
| --- | --- |
| `Duration` | `IntProperty` |
| `SecondsUntilResistanceEnd` | `IntProperty` |

### ClientRespawnAlert

Client-directed operation concerning Respawn Alert. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29314.

No parameter properties were recorded for this function.

### ClientRespawnAtAssignedPoint

Client-directed operation concerning Respawn At Assigned Point. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29315.

| Exposed property | Reflection type |
| --- | --- |
| `Category` | `ByteProperty` |

### ClientRestrictedMessage

Client-directed operation concerning Restricted Message. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29317.

| Exposed property | Reflection type |
| --- | --- |
| `DurationMinutes` | `IntProperty` |
| `RestrictedState` | `EnumProperty` |
| `PlayerName` | `StrProperty` |

### ClientSendAutoRestartMessage

Client-directed operation concerning Send Auto Restart Message. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29322.

| Exposed property | Reflection type |
| --- | --- |
| `SecsToRestart` | `FloatProperty` |

### ClientSetCameraFlags

Client-directed operation concerning Set Camera Flags. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29324.

| Exposed property | Reflection type |
| --- | --- |
| `Flags` | `IntProperty` |

### ClientSetCinematicCamera

Client-directed operation concerning Set Cinematic Camera. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29326.

| Exposed property | Reflection type |
| --- | --- |
| `bInAreCharacterStencilsEnabled` | `BoolProperty` |
| `NewCameraZoom` | `FloatProperty` |
| `NewCameraRotateSpeed` | `FloatProperty` |

### ClientSetFastBuild

Client-directed operation concerning Set Fast Build. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29330.

| Exposed property | Reflection type |
| --- | --- |
| `bIsFastBuild` | `BoolProperty` |

### ClientSetItemAsStackableCheat

Client-directed operation concerning Set Item As Stackable Cheat. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29332.

| Exposed property | Reflection type |
| --- | --- |
| `ItemCodeName` | `NameProperty` |

### ClientSetRepTrainMovement

Client-directed operation concerning Set Rep Train Movement. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29334.

| Exposed property | Reflection type |
| --- | --- |
| `RepTrainMovement` | `StructProperty` |
| `RailVehicle` | `ObjectProperty` |

### ClientSetShowHP

Client-directed operation concerning Set Show HP. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29337.

| Exposed property | Reflection type |
| --- | --- |
| `Show` | `BoolProperty` |

### ClientSetShowStructureStats

Client-directed operation concerning Set Show Structure Stats. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29339.

| Exposed property | Reflection type |
| --- | --- |
| `bShow` | `BoolProperty` |

### ClientSetShowVisibilityDebug

Client-directed operation concerning Set Show Visibility Debug. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29341.

| Exposed property | Reflection type |
| --- | --- |
| `bShow` | `BoolProperty` |

### ClientSetSpawnPointResponse

Client-directed operation concerning Set Spawn Point Response. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29343.

| Exposed property | Reflection type |
| --- | --- |
| `Response` | `ByteProperty` |
| `AssignableSP` | `ObjectProperty` |

### ClientSetTeleport

Client-directed operation concerning Set Teleport. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29346.

| Exposed property | Reflection type |
| --- | --- |
| `bIsAwaitingClick` | `BoolProperty` |
| `bIsMapTeleport` | `BoolProperty` |

### ClientSetVehicleReplicatedBasedMovement

Client-directed operation concerning Set Vehicle Replicated Based Movement. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29349.

| Exposed property | Reflection type |
| --- | --- |
| `MovementInfo` | `StructProperty` |
| `Vehicle` | `ObjectProperty` |

### ClientShowAchievementCompleted

Client-directed operation concerning Show Achievement Completed. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29352.

| Exposed property | Reflection type |
| --- | --- |
| `CompletionInfo` | `StructProperty` |

### ClientShowBorderBaseResponse

Client-directed operation concerning Show Border Base Response. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29354.

| Exposed property | Reflection type |
| --- | --- |
| `Response` | `ByteProperty` |

### ClientShowBuildResponse

Client-directed operation concerning Show Build Response. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29356.

| Exposed property | Reflection type |
| --- | --- |
| `BuildResponse` | `StructProperty` |

### ClientShowChatOnCooldown

Client-directed operation concerning Show Chat On Cooldown. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29358.

No parameter properties were recorded for this function.

### ClientShowConquestVictory

Client-directed operation concerning Show Conquest Victory. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29359.

| Exposed property | Reflection type |
| --- | --- |
| `ConquestOverInfo` | `StructProperty` |

### ClientShowDeploymentFailureNotification

Client-directed operation concerning Show Deployment Failure Notification. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29361.

| Exposed property | Reflection type |
| --- | --- |
| `Reason` | `ByteProperty` |

### ClientShowDeployResponse

Client-directed operation concerning Show Deploy Response. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29363.

| Exposed property | Reflection type |
| --- | --- |
| `DeployResponse` | `EnumProperty` |

### ClientShowEventVictory

Client-directed operation concerning Show Event Victory. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29366.

| Exposed property | Reflection type |
| --- | --- |
| `FactionWinner` | `EnumProperty` |

### ClientShowHospitalResponse

Client-directed operation concerning Show Hospital Response. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29369.

| Exposed property | Reflection type |
| --- | --- |
| `Response` | `EnumProperty` |

### ClientShowHUDActorNotification

Client-directed operation concerning Show HUD Actor Notification. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29372.

| Exposed property | Reflection type |
| --- | --- |
| `Actor` | `ObjectProperty` |
| `HUDNotification` | `EnumProperty` |

### ClientShowHUDClaimNotification

Client-directed operation concerning Show HUD Claim Notification. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29376.

| Exposed property | Reflection type |
| --- | --- |
| `SquadId` | `IntProperty` |
| `Actor` | `ObjectProperty` |
| `HUDNotification` | `EnumProperty` |

### ClientShowHUDCodeNameNotification

Client-directed operation concerning Show HUD Code Name Notification. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29381.

| Exposed property | Reflection type |
| --- | --- |
| `CodeName` | `NameProperty` |
| `HUDNotification` | `EnumProperty` |

### ClientShowHUDNotification

Client-directed operation concerning Show HUD Notification. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29385.

| Exposed property | Reflection type |
| --- | --- |
| `HUDNotification` | `EnumProperty` |

### ClientShowIntelCenterResponse

Client-directed operation concerning Show Intel Center Response. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29388.

| Exposed property | Reflection type |
| --- | --- |
| `Response` | `ByteProperty` |

### ClientShowLongRangeArtilleryResponse

Client-directed operation concerning Show Long Range Artillery Response. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29390.

| Exposed property | Reflection type |
| --- | --- |
| `Response` | `ByteProperty` |

### ClientShowMapNames

Client-directed operation concerning Show Map Names. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29392.

| Exposed property | Reflection type |
| --- | --- |
| `bShow` | `BoolProperty` |

### ClientShowPlacementStatus

Client-directed operation concerning Show Placement Status. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29394.

| Exposed property | Reflection type |
| --- | --- |
| `PlacementStatus` | `EnumProperty` |

### ClientShowRecentItem

Client-directed operation concerning Show Recent Item. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29397.

| Exposed property | Reflection type |
| --- | --- |
| `StackSize` | `IntProperty` |
| `ItemCodeName` | `NameProperty` |

### ClientShowResistanceStart

Client-directed operation concerning Show Resistance Start. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29400.

| Exposed property | Reflection type |
| --- | --- |
| `ConquestWinner` | `EnumProperty` |

### ClientShowRocketFacilityResponse

Client-directed operation concerning Show Rocket Facility Response. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29403.

| Exposed property | Reflection type |
| --- | --- |
| `Response` | `EnumProperty` |
| `RocketFacility` | `ObjectProperty` |

### ClientShowRocketFacilityResult

Client-directed operation concerning Show Rocket Facility Result. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29407.

| Exposed property | Reflection type |
| --- | --- |
| `ActionResult` | `EnumProperty` |
| `RocketFacility` | `ObjectProperty` |

### ClientShowShippableResponse

Client-directed operation concerning Show Shippable Response. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29411.

| Exposed property | Reflection type |
| --- | --- |
| `ShippableStatus` | `ByteProperty` |

### ClientShowSquadClaimedNotification

Client-directed operation concerning Show Squad Claimed Notification. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29413.

| Exposed property | Reflection type |
| --- | --- |
| `SquadId` | `IntProperty` |
| `CodeName` | `NameProperty` |

### ClientShowSquadResponse

Client-directed operation concerning Show Squad Response. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29416.

| Exposed property | Reflection type |
| --- | --- |
| `Response` | `EnumProperty` |
| `Actor` | `ObjectProperty` |

### ClientShowStockpileAlert

Client-directed operation concerning Show Stockpile Alert. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29420.

| Exposed property | Reflection type |
| --- | --- |
| `StockpileBroadcastAlertInfo` | `StructProperty` |

### ClientShowTeamKillWarning

Client-directed operation concerning Show Team Kill Warning. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29422.

No parameter properties were recorded for this function.

### ClientShowTravelCooldown

Client-directed operation concerning Show Travel Cooldown. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Current runtime log (parameter metadata unavailable), line 376.

No parameter properties were recorded for this function.

### ClientShowTravelReservationAlert

Client-directed operation concerning Show Travel Reservation Alert. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29423.

No parameter properties were recorded for this function.

### ClientShowUnrestrictedNotification

Client-directed operation concerning Show Unrestricted Notification. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29424.

| Exposed property | Reflection type |
| --- | --- |
| `UnrestrictedState` | `EnumProperty` |

### ClientShowVehicleLostMessage

Client-directed operation concerning Show Vehicle Lost Message. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29427.

| Exposed property | Reflection type |
| --- | --- |
| `PlayerName` | `StrProperty` |

### ClientShowVehicleStockpileResponse

Client-directed operation concerning Show Vehicle Stockpile Response. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29429.

| Exposed property | Reflection type |
| --- | --- |
| `Response` | `EnumProperty` |

### ClientShowWeatherStationResponse

Client-directed operation concerning Show Weather Station Response. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29432.

| Exposed property | Reflection type |
| --- | --- |
| `Response` | `ByteProperty` |

### ClientSimReset

Client-directed operation concerning Sim Reset. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29434.

| Exposed property | Reflection type |
| --- | --- |
| `bInIsLeavingDueToServerTravel` | `BoolProperty` |

### ClientStartRespawnTimer

Starts the client respawn-timer flow. The explorer intercepts this flow during local spawn recovery; its complete native behavior has not been established.

Evidence: **Explorer integration; incomplete native behavior**. Source: Historical object dump, line 29436.

| Exposed property | Reflection type |
| --- | --- |
| `RespawnTime` | `FloatProperty` |

### ClientStopSpectateTargetTick

Client-directed operation concerning Stop Spectate Target Tick. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29438.

No parameter properties were recorded for this function.

### ClientSyncDynamicRegionMapData

Client-directed operation concerning Sync Dynamic Region Map Data. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29439.

| Exposed property | Reflection type |
| --- | --- |
| `RegionMapData` | `StructProperty` |

### ClientSyncGameplayParams

Client-directed operation concerning Sync Gameplay Params. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29441.

| Exposed property | Reflection type |
| --- | --- |
| `GameplayParams` | `StructProperty` |

### ClientSyncMapIntelligence

Client-directed operation concerning Sync Map Intelligence. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29443.

| Exposed property | Reflection type |
| --- | --- |
| `bOnlySyncIfMapIsOpen` | `BoolProperty` |

### ClientSyncReplicatedTweakables

Client-directed operation concerning Sync Replicated Tweakables. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29445.

| Exposed property | Reflection type |
| --- | --- |
| `NewWarRepTweakables` | `StructProperty` |

### ClientSyncStaticRegionMapData

Client-directed operation concerning Sync Static Region Map Data. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29447.

| Exposed property | Reflection type |
| --- | --- |
| `StaticMapData` | `StructProperty` |

### ClientSyncStatsForNearbyStructures

Client-directed operation concerning Sync Stats For Nearby Structures. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29449.

| Exposed property | Reflection type |
| --- | --- |
| `StatList` | `ArrayProperty` |

### ClientSyncStructureBuilderInfo

Client-directed operation concerning Sync Structure Builder Info. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29452.

| Exposed property | Reflection type |
| --- | --- |
| `BuilderName` | `StrProperty` |
| `BuilderOnlineID` | `StrProperty` |
| `TargetStructure` | `ObjectProperty` |

### ClientSyncStructureStatus

Client-directed operation concerning Sync Structure Status. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29456.

| Exposed property | Reflection type |
| --- | --- |
| `DecayPreventer` | `ObjectProperty` |
| `ClaimTime` | `Int64Property` |
| `SquadId` | `IntProperty` |
| `FactionId` | `EnumProperty` |
| `TargetStructure` | `ObjectProperty` |

### ClientSyncTimeToNextWar

Client-directed operation concerning Sync Time To Next War. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29463.

| Exposed property | Reflection type |
| --- | --- |
| `Seconds` | `IntProperty` |

### ClientSyncTravelMaps

Client-directed operation concerning Sync Travel Maps. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29465.

| Exposed property | Reflection type |
| --- | --- |
| `TravelMaps` | `ArrayProperty` |

### ClientSyncWorldPlayerId

Client-directed operation concerning Sync World Player Id. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29468.

| Exposed property | Reflection type |
| --- | --- |
| `ID` | `StrProperty` |

### ClientTeamKillMessage

Client-directed operation concerning Team Kill Message. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29470.

| Exposed property | Reflection type |
| --- | --- |
| `DamageSource` | `EnumProperty` |
| `DeadPlayerName` | `StrProperty` |
| `KillerName` | `StrProperty` |

### ClientTeleportToMapMarker

Client-directed operation concerning Teleport To Map Marker. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29475.

| Exposed property | Reflection type |
| --- | --- |
| `TargetMapMarkerName` | `StrProperty` |

### ClientTimeResponse

Client-directed operation concerning Time Response. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29477.

| Exposed property | Reflection type |
| --- | --- |
| `ServerTime` | `FloatProperty` |
| `RequestTime` | `FloatProperty` |

### ClientTraceActivity

Client-directed operation concerning Trace Activity. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29480.

| Exposed property | Reflection type |
| --- | --- |
| `SimCharacter` | `ObjectProperty` |
| `NewTrace` | `StructProperty` |

### ClientTravelInfoResponse

Client-directed operation concerning Travel Info Response. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Current runtime log (parameter metadata unavailable), line 380.

No parameter properties were recorded for this function.

### ClientTravelToHomeRegion

Client-directed operation concerning Travel To Home Region. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29483.

| Exposed property | Reflection type |
| --- | --- |
| `RegionConnectionInfo` | `StructProperty` |

### ClientTravelToWorldConquestMap

Client-directed operation concerning Travel To World Conquest Map. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29485.

| Exposed property | Reflection type |
| --- | --- |
| `TravelPoint` | `StructProperty` |
| `TargetMapID` | `EnumProperty` |

### ClientUnstuckMessage

Client-directed operation concerning Unstuck Message. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29489.

| Exposed property | Reflection type |
| --- | --- |
| `Value` | `IntProperty` |
| `UnstuckMessage` | `EnumProperty` |

### ClientUpdateActivityLog

Client-directed operation concerning Update Activity Log. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29493.

| Exposed property | Reflection type |
| --- | --- |
| `Activity` | `StructProperty` |

### ClientUpdateActorLog

Client-directed operation concerning Update Actor Log. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29495.

| Exposed property | Reflection type |
| --- | --- |
| `VehicleID` | `Int64Property` |
| `PageCount` | `UInt32Property` |
| `LogPage` | `StructProperty` |

### ClientUpdateCachedDriverInfo

Client-directed operation concerning Update Cached Driver Info. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29499.

| Exposed property | Reflection type |
| --- | --- |
| `PlayerName` | `StrProperty` |
| `OnlineID` | `StrProperty` |
| `SimVehicle` | `ObjectProperty` |

### ClientUpdateRegionLog

Client-directed operation concerning Update Region Log. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29503.

| Exposed property | Reflection type |
| --- | --- |
| `MaxAvailablePages` | `UInt32Property` |
| `RegionLogPage` | `StructProperty` |

### ClientUpdateRegionMinimalData

Client-directed operation concerning Update Region Minimal Data. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29506.

| Exposed property | Reflection type |
| --- | --- |
| `RegionMinimalData` | `StructProperty` |

### ClientUpdateShardConfig

Client-directed operation concerning Update Shard Config. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29508.

| Exposed property | Reflection type |
| --- | --- |
| `ClientShardConfig` | `StructProperty` |

### ClientUpdateUTCOffset

Client-directed operation concerning Update UTC Offset. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29510.

| Exposed property | Reflection type |
| --- | --- |
| `ServerDateTimeTicks` | `Int64Property` |

### ClientVoiceLogin

Client-directed operation concerning Voice Login. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29512.

| Exposed property | Reflection type |
| --- | --- |
| `VoiceLoginInfo` | `StructProperty` |

### ClientWarEndingAlert

Client-directed operation concerning War Ending Alert. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29514.

| Exposed property | Reflection type |
| --- | --- |
| `Duration` | `IntProperty` |
| `SecondsUntilWarEnd` | `IntProperty` |

### ClientWorldChatMessage

Client-directed operation concerning World Chat Message. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29517.

| Exposed property | Reflection type |
| --- | --- |
| `bIsEnabled` | `BoolProperty` |
| `bReportingWhisperToSelf` | `BoolProperty` |
| `MapId` | `EnumProperty` |
| `BroadcastLanguage` | `EnumProperty` |
| `Channel` | `EnumProperty` |
| `SenderTeamID` | `ByteProperty` |
| `SenderOnlineId` | `StrProperty` |
| `SenderRegimentTag` | `StrProperty` |
| `SenderName` | `StrProperty` |
| `Message` | `StrProperty` |

### ConnectWarService

Name suggests: Connect War Service. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 29531.

No parameter properties were recorded for this function.

### DebugDrawCurrentLandscape

Name suggests: Debug Draw Current Landscape. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 29532.

No parameter properties were recorded for this function.

### DebugRecreateLandscapeHoles

Name suggests: Debug Recreate Landscape Holes. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 29533.

No parameter properties were recorded for this function.

### DeleteMapPost

Name suggests: Delete Map Post. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 29534.

| Exposed property | Reflection type |
| --- | --- |
| `OnlineID` | `StrProperty` |

### DisconnectWarService

Name suggests: Disconnect War Service. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 29536.

No parameter properties were recorded for this function.

### MaybeRequestGarrisonInfo

Name suggests: Maybe Request Garrison Info. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 29537.

No parameter properties were recorded for this function.

### OnClientTravelWaitComplete

Event handler or notification concerning Client Travel Wait Complete. The trigger and side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29538.

| Exposed property | Reflection type |
| --- | --- |
| `URL` | `StrProperty` |

### OnRep_PlaceInDeploymentQueue

Replication notification for Place In Deployment Queue. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29540.

No parameter properties were recorded for this function.

### OnRep_UserComponents

Replication notification for User Components. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29541.

No parameter properties were recorded for this function.

### ServerAssembleStructureOrVehicle

Server-directed request concerning Assemble Structure Or Vehicle. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29542.

| Exposed property | Reflection type |
| --- | --- |
| `SelectedSquadID` | `IntProperty` |
| `CodeName` | `NameProperty` |
| `AssemblyStation` | `ObjectProperty` |

### ServerAssignSquad

Server-directed request concerning Assign Squad. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29546.

| Exposed property | Reflection type |
| --- | --- |
| `NewSquadID` | `IntProperty` |
| `Actor` | `ObjectProperty` |

### ServerAttachLargeItem

Server-directed request concerning Attach Large Item. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29549.

| Exposed property | Reflection type |
| --- | --- |
| `Index` | `ByteProperty` |
| `AttachTarget` | `ObjectProperty` |

### ServerAttachUserComponents

Server-directed request concerning Attach User Components. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29552.

| Exposed property | Reflection type |
| --- | --- |
| `AssociatedActor` | `ObjectProperty` |

### ServerBuildRailVehicle

Server-directed request concerning Build Rail Vehicle. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29554.

| Exposed property | Reflection type |
| --- | --- |
| `SnapInfo` | `StructProperty` |
| `CodeName` | `NameProperty` |

### ServerBuildStructure

Submits a structure placement request with the selected code, transform and placement data. The copied client validates requests but did not create structures; the explorer supplies a local spawn after successful validation.

Evidence: **Observed in explorer testing**. Source: Historical object dump, line 29557.

Parameter values: [StructureCodeName reference](STRUCTURE-CODE-NAMES.md).

| Exposed property | Reflection type |
| --- | --- |
| `ManualConnectorConfiguration` | `StructProperty` |
| `ConnectorSnapInfo` | `StructProperty` |
| `SnapInfo` | `StructProperty` |
| `BuildRotation` | `StructProperty` |
| `BuildLocation` | `StructProperty` |
| `StructureCodeName` | `NameProperty` |

### ServerBuildStructureFromStructure

Server-directed request concerning Build Structure From Structure. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29564.

| Exposed property | Reflection type |
| --- | --- |
| `bIsPrototype` | `BoolProperty` |
| `CodeName` | `NameProperty` |
| `ConstructionSite` | `ObjectProperty` |

### ServerBuildVehicle

Server-directed request concerning Build Vehicle. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29568.

| Exposed property | Reflection type |
| --- | --- |
| `Rotation` | `StructProperty` |
| `Location` | `StructProperty` |
| `CodeName` | `NameProperty` |

### ServerBuildVehicleFromStructure

Server-directed request concerning Build Vehicle From Structure. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29572.

| Exposed property | Reflection type |
| --- | --- |
| `BuildLocationTag` | `NameProperty` |
| `bIsPrototype` | `BoolProperty` |
| `CodeName` | `NameProperty` |
| `BuildLocationActor` | `ObjectProperty` |

### ServerCancelBorderTravelQueue

Server-directed request concerning Cancel Border Travel Queue. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Current runtime log (parameter metadata unavailable), line 383.

No parameter properties were recorded for this function.

### ServerCancelFactoryOrder

Server-directed request concerning Cancel Factory Order. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29577.

| Exposed property | Reflection type |
| --- | --- |
| `Type` | `EnumProperty` |
| `FactoryComponent` | `ObjectProperty` |

### ServerCancelPackaging

Server-directed request concerning Cancel Packaging. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29581.

No parameter properties were recorded for this function.

### ServerCancelRefinementOrder

Server-directed request concerning Cancel Refinement Order. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29582.

| Exposed property | Reflection type |
| --- | --- |
| `RefinableItemIndex` | `IntProperty` |
| `TargetRefinery` | `ObjectProperty` |

### ServerCancelRetrieval

Server-directed request concerning Cancel Retrieval. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29585.

No parameter properties were recorded for this function.

### ServerCancelRocketLaunch

Server-directed request concerning Cancel Rocket Launch. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29586.

| Exposed property | Reflection type |
| --- | --- |
| `RocketFacility` | `ObjectProperty` |

### ServerChangeFactoryOrderAccess

Server-directed request concerning Change Factory Order Access. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29588.

| Exposed property | Reflection type |
| --- | --- |
| `SquadId` | `IntProperty` |
| `AccessLevel` | `EnumProperty` |
| `Type` | `EnumProperty` |
| `FactoryComponent` | `ObjectProperty` |

### ServerChangeVehicleFuelType

Server-directed request concerning Change Vehicle Fuel Type. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29595.

| Exposed property | Reflection type |
| --- | --- |
| `SimVehicle` | `ObjectProperty` |

### ServerChat

Server-directed request concerning Chat. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29597.

| Exposed property | Reflection type |
| --- | --- |
| `BroadcastLanguage` | `EnumProperty` |
| `ChatChannel` | `EnumProperty` |
| `Message` | `StrProperty` |

### ServerClaimRefinementOrder

Server-directed request concerning Claim Refinement Order. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29603.

| Exposed property | Reflection type |
| --- | --- |
| `ClaimType` | `EnumProperty` |
| `RefinableItemIndex` | `IntProperty` |
| `TargetRefinery` | `ObjectProperty` |

### ServerClaimResourceConverterOrder

Server-directed request concerning Claim Resource Converter Order. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29608.

| Exposed property | Reflection type |
| --- | --- |
| `bTransferAll` | `BoolProperty` |
| `RefinableItemIndex` | `IntProperty` |
| `TargetActor` | `ObjectProperty` |

### ServerClaimStructure

Server-directed request concerning Claim Structure. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29612.

| Exposed property | Reflection type |
| --- | --- |
| `bIsMultiClaim` | `BoolProperty` |
| `bWantsItClaimed` | `BoolProperty` |
| `SelectedSquadID` | `IntProperty` |
| `Structure` | `ObjectProperty` |

### ServerClearSquad

Server-directed request concerning Clear Squad. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29617.

| Exposed property | Reflection type |
| --- | --- |
| `Actor` | `ObjectProperty` |

### ServerCommandID

Server-directed request concerning Command ID. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29619.

| Exposed property | Reflection type |
| --- | --- |
| `ID` | `Int8Property` |

### ServerCommandStringID

Server-directed request concerning Command String ID. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29621.

| Exposed property | Reflection type |
| --- | --- |
| `ID` | `StrProperty` |

### ServerCommend

Server-directed request concerning Commend. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29623.

| Exposed property | Reflection type |
| --- | --- |
| `PlayerOnlineId` | `StrProperty` |

### ServerConfirmAdminDestroy

Server-directed request concerning Confirm Admin Destroy. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29625.

| Exposed property | Reflection type |
| --- | --- |
| `ObjectName` | `NameProperty` |

### ServerConvertPatient

Server-directed request concerning Convert Patient. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29627.

| Exposed property | Reflection type |
| --- | --- |
| `HospitalComponent` | `ObjectProperty` |

### ServerCrateItems

Server-directed request concerning Crate Items. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29629.

| Exposed property | Reflection type |
| --- | --- |
| `ItemSlotIndex` | `IntProperty` |
| `TargetItemHolder` | `ObjectProperty` |

### ServerDemolishStructure

Server-directed request concerning Demolish Structure. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29632.

| Exposed property | Reflection type |
| --- | --- |
| `Structure` | `ObjectProperty` |

### ServerDemolishVehicle

Server-directed request concerning Demolish Vehicle. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29634.

| Exposed property | Reflection type |
| --- | --- |
| `TargetVehicle` | `ObjectProperty` |

### ServerDeployLargeItem

Server-directed request concerning Deploy Large Item. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29636.

| Exposed property | Reflection type |
| --- | --- |
| `Rotation` | `StructProperty` |
| `Location` | `StructProperty` |

### ServerDestroySignPost

Server-directed request concerning Destroy Sign Post. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29639.

| Exposed property | Reflection type |
| --- | --- |
| `TargetSignPost` | `ObjectProperty` |

### ServerDetachLargeItem

Server-directed request concerning Detach Large Item. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29641.

| Exposed property | Reflection type |
| --- | --- |
| `Index` | `ByteProperty` |
| `DetachTarget` | `ObjectProperty` |

### ServerDetachUserComponents

Server-directed request concerning Detach User Components. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29644.

No parameter properties were recorded for this function.

### ServerDirectTravelInfoRequest

Server-directed request concerning Direct Travel Info Request. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Current runtime log (parameter metadata unavailable), line 384.

No parameter properties were recorded for this function.

### ServerDrainPipes

Server-directed request concerning Drain Pipes. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29645.

| Exposed property | Reflection type |
| --- | --- |
| `Structure` | `ObjectProperty` |

### ServerDropItem

Server-directed request concerning Drop Item. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29647.

| Exposed property | Reflection type |
| --- | --- |
| `ItemIndex` | `Int8Property` |
| `ItemHolder` | `ObjectProperty` |

### ServerDropLargeItem

Server-directed request concerning Drop Large Item. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29650.

No parameter properties were recorded for this function.

### ServerEditSignPost

Server-directed request concerning Edit Sign Post. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29651.

| Exposed property | Reflection type |
| --- | --- |
| `TargetSignPost` | `ObjectProperty` |
| `Text` | `TextProperty` |

### ServerEjectDriver

Server-directed request concerning Eject Driver. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29654.

No parameter properties were recorded for this function.

### ServerEnterRocketLaunchCode

Server-directed request concerning Enter Rocket Launch Code. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29655.

| Exposed property | Reflection type |
| --- | --- |
| `Request` | `StructProperty` |

### ServerFlagDisruptivePlacement

Server-directed request concerning Flag Disruptive Placement. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29657.

| Exposed property | Reflection type |
| --- | --- |
| `TeamStructure` | `ObjectProperty` |

### ServerFullRepair

Server-directed request concerning Full Repair. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29659.

| Exposed property | Reflection type |
| --- | --- |
| `VehicleFactory` | `ObjectProperty` |

### ServerGenerateVivoxChannelJoinToken

Server-directed request concerning Generate Vivox Channel Join Token. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29661.

| Exposed property | Reflection type |
| --- | --- |
| `ChannelSIPAddress` | `StrProperty` |
| `AccountSIPAddress` | `StrProperty` |
| `ChannelName` | `StrProperty` |
| `ChannelType` | `EnumProperty` |

### ServerGetTravelInfo

Server-directed request concerning Get Travel Info. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29667.

| Exposed property | Reflection type |
| --- | --- |
| `bIsRecovery` | `BoolProperty` |
| `TravelPoint` | `StructProperty` |
| `TargetMapID` | `EnumProperty` |

### ServerJoinWar

Server-directed request concerning Join War. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29672.

| Exposed property | Reflection type |
| --- | --- |
| `TeamId` | `EnumProperty` |

### ServerOnNewSpawnPointAccessed

Server-directed request concerning On New Spawn Point Accessed. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29675.

| Exposed property | Reflection type |
| --- | --- |
| `AccessedBaseActor` | `ObjectProperty` |

### ServerOnPlayerLogOut

Server-directed request concerning On Player Log Out. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29677.

No parameter properties were recorded for this function.

### ServerOnUserResetAFKTimer

Server-directed request concerning On User Reset AFK Timer. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29678.

No parameter properties were recorded for this function.

### ServerOpenVehicleInventory

Server-directed request concerning Open Vehicle Inventory. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29679.

| Exposed property | Reflection type |
| --- | --- |
| `SimVehicle` | `ObjectProperty` |

### ServerPackageShippable

Server-directed request concerning Package Shippable. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29681.

| Exposed property | Reflection type |
| --- | --- |
| `bIsCargoOnly` | `BoolProperty` |
| `bWantsItPackaged` | `BoolProperty` |
| `ShippableActor` | `ObjectProperty` |

### ServerPerformCallOut

Server-directed request concerning Perform Call Out. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29685.

| Exposed property | Reflection type |
| --- | --- |
| `CalloutInfoIndex` | `Int8Property` |

### ServerPickUpFactoryOrder

Server-directed request concerning Pick Up Factory Order. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29687.

| Exposed property | Reflection type |
| --- | --- |
| `TargetOrderOnlineID` | `StrProperty` |
| `Type` | `EnumProperty` |
| `FactoryComponent` | `ObjectProperty` |

### ServerPlaceCalloutMarker

Server-directed request concerning Place Callout Marker. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29692.

| Exposed property | Reflection type |
| --- | --- |
| `Location` | `StructProperty` |
| `CalloutInfoIndex` | `Int8Property` |

### ServerPlaceTrench

Server-directed request concerning Place Trench. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29695.

| Exposed property | Reflection type |
| --- | --- |
| `ManualConnectorConfiguration` | `StructProperty` |
| `ConnectorSnapInfo` | `StructProperty` |
| `SnapInfo` | `StructProperty` |
| `Rotation` | `StructProperty` |
| `Location` | `StructProperty` |
| `CodeName` | `NameProperty` |

### ServerProcessCommand

Server-directed request concerning Process Command. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29702.

| Exposed property | Reflection type |
| --- | --- |
| `Data` | `ArrayProperty` |
| `ID` | `IntProperty` |

### ServerQueueForDeployment

Server-directed request concerning Queue For Deployment. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29706.

| Exposed property | Reflection type |
| --- | --- |
| `bIsRecovery` | `BoolProperty` |
| `TravelPoint` | `StructProperty` |
| `TargetMapID` | `EnumProperty` |

### ServerReceieveInfo

Server-directed request concerning Receieve Info. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29711.

No parameter properties were recorded for this function.

### ServerReconnectToVoiceChat

Server-directed request concerning Reconnect To Voice Chat. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29712.

No parameter properties were recorded for this function.

### ServerRefuelActorInUse

Server-directed request concerning Refuel Actor In Use. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29713.

| Exposed property | Reflection type |
| --- | --- |
| `RefuelTargetActor` | `ObjectProperty` |
| `RefuelSourceActor` | `ObjectProperty` |
| `FuelCodeName` | `NameProperty` |

### ServerRepairVehicle

Server-directed request concerning Repair Vehicle. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29717.

| Exposed property | Reflection type |
| --- | --- |
| `TargetSimVehicle` | `ObjectProperty` |
| `AssemblyStation` | `ObjectProperty` |

### ServerRequestActivityLog

Server-directed request concerning Request Activity Log. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29720.

| Exposed property | Reflection type |
| --- | --- |
| `TargetPlayerState` | `ObjectProperty` |

### ServerRequestCachedDriverInfo

Server-directed request concerning Request Cached Driver Info. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29722.

| Exposed property | Reflection type |
| --- | --- |
| `SimVehicle` | `ObjectProperty` |

### ServerRequestMapIntelligence

Server-directed request concerning Request Map Intelligence. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29724.

No parameter properties were recorded for this function.

### ServerRequestMapItemDetails

Server-directed request concerning Request Map Item Details. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29725.

| Exposed property | Reflection type |
| --- | --- |
| `SerialNumber` | `IntProperty` |
| `Index` | `IntProperty` |
| `MapId` | `EnumProperty` |

### ServerRequestMapPostDetails

Server-directed request concerning Request Map Post Details. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29730.

| Exposed property | Reflection type |
| --- | --- |
| `MapPostID` | `IntProperty` |

### ServerRequestNetworkTechStatus

Server-directed request concerning Request Network Tech Status. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29732.

| Exposed property | Reflection type |
| --- | --- |
| `Structure` | `ObjectProperty` |

### ServerRequestOfflineActivityLog

Server-directed request concerning Request Offline Activity Log. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29734.

| Exposed property | Reflection type |
| --- | --- |
| `OnlineID` | `StrProperty` |

### ServerRequestRegionLog

Server-directed request concerning Request Region Log. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29736.

| Exposed property | Reflection type |
| --- | --- |
| `LogPageIndex` | `UInt32Property` |

### ServerRequestRegionMinimalData

Server-directed request concerning Request Region Minimal Data. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29738.

| Exposed property | Reflection type |
| --- | --- |
| `MapId` | `EnumProperty` |

### ServerRequestReserveStockpileLog

Server-directed request concerning Request Reserve Stockpile Log. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29741.

| Exposed property | Reflection type |
| --- | --- |
| `PageIndex` | `UInt32Property` |
| `StockpileName` | `StrProperty` |
| `Structure` | `ObjectProperty` |

### ServerRequestStockpileAccessEvents

Server-directed request concerning Request Stockpile Access Events. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29745.

| Exposed property | Reflection type |
| --- | --- |
| `CategoryType` | `EnumProperty` |
| `GenericStockpileComponent` | `ObjectProperty` |

### ServerRequestStructureInfo

Server-directed request concerning Request Structure Info. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29749.

| Exposed property | Reflection type |
| --- | --- |
| `bIsInitialRequest` | `BoolProperty` |
| `Structure` | `ObjectProperty` |

### ServerRequestStructureLog

Server-directed request concerning Request Structure Log. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29752.

| Exposed property | Reflection type |
| --- | --- |
| `PageIndex` | `UInt32Property` |
| `Structure` | `ObjectProperty` |

### ServerRequestVehicleLog

Server-directed request concerning Request Vehicle Log. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29755.

| Exposed property | Reflection type |
| --- | --- |
| `PageIndex` | `UInt32Property` |
| `Vehicle` | `ObjectProperty` |

### ServerResetInventorySourceOverride

Server-directed request concerning Reset Inventory Source Override. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29758.

No parameter properties were recorded for this function.

### ServerResetPowerGridConnectionState

Server-directed request concerning Reset Power Grid Connection State. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29759.

| Exposed property | Reflection type |
| --- | --- |
| `Actor` | `ObjectProperty` |

### ServerResetStockpileTargetOverride

Server-directed request concerning Reset Stockpile Target Override. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29761.

No parameter properties were recorded for this function.

### ServerRespawnAtAssignedPoint

Server-directed request concerning Respawn At Assigned Point. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29762.

| Exposed property | Reflection type |
| --- | --- |
| `Category` | `ByteProperty` |

### ServerRespawnAtNearestSafeHouse

Server-directed request concerning Respawn At Nearest Safe House. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29764.

No parameter properties were recorded for this function.

### ServerRespawnAtNearestStaticBase

Server-directed request concerning Respawn At Nearest Static Base. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29765.

No parameter properties were recorded for this function.

### ServerRespawnDefault

Server-directed request concerning Respawn Default. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29766.

No parameter properties were recorded for this function.

### ServerRetrieveFromStockpile

Server-directed request concerning Retrieve From Stockpile. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29767.

| Exposed property | Reflection type |
| --- | --- |
| `RequestedAmount` | `UInt16Property` |
| `EntryType` | `EnumProperty` |
| `CodeName` | `NameProperty` |
| `StockpileName` | `StrProperty` |
| `RetrieveToStockpileComponent` | `ObjectProperty` |
| `RetrieveFromStockpileComponent` | `ObjectProperty` |

### ServerRetrievePatient

Server-directed request concerning Retrieve Patient. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29775.

| Exposed property | Reflection type |
| --- | --- |
| `HospitalComponent` | `ObjectProperty` |

### ServerSetAdminCommandTarget

Server-directed request concerning Set Admin Command Target. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29777.

| Exposed property | Reflection type |
| --- | --- |
| `TargetActor` | `ObjectProperty` |

### ServerSetAssemblyAreaState

Server-directed request concerning Set Assembly Area State. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29779.

| Exposed property | Reflection type |
| --- | --- |
| `bWantsItOpen` | `BoolProperty` |
| `AssemblyStation` | `ObjectProperty` |

### ServerSetCameraFlags

Server-directed request concerning Set Camera Flags. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29782.

| Exposed property | Reflection type |
| --- | --- |
| `Actor` | `ObjectProperty` |
| `Flags` | `IntProperty` |

### ServerSetCharacterCustomizationInfo

Server-directed request concerning Set Character Customization Info. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29785.

| Exposed property | Reflection type |
| --- | --- |
| `CustomizationInfo` | `StructProperty` |

### ServerSetFortEmpStructure

Server-directed request concerning Set Fort Emp Structure. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29787.

| Exposed property | Reflection type |
| --- | --- |
| `StructureType` | `ByteProperty` |
| `FortEmp` | `ObjectProperty` |

### ServerSetHospitalDeployState

Server-directed request concerning Set Hospital Deploy State. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29790.

| Exposed property | Reflection type |
| --- | --- |
| `bWantsItDeployed` | `BoolProperty` |
| `RailVehicleHospital` | `ObjectProperty` |

### ServerSetInventorySourceOverride

Server-directed request concerning Set Inventory Source Override. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29793.

| Exposed property | Reflection type |
| --- | --- |
| `InventorySourceOverride` | `ObjectProperty` |

### ServerSetPowerGridConnectionState

Server-directed request concerning Set Power Grid Connection State. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29795.

| Exposed property | Reflection type |
| --- | --- |
| `RHSActor` | `ObjectProperty` |
| `LHSActor` | `ObjectProperty` |

### ServerSetRefineryOrderAccessLevel

Server-directed request concerning Set Refinery Order Access Level. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29798.

| Exposed property | Reflection type |
| --- | --- |
| `AccessLevel` | `EnumProperty` |
| `TargetRefinery` | `ObjectProperty` |

### ServerSetShipAnchorState

Server-directed request concerning Set Ship Anchor State. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29802.

| Exposed property | Reflection type |
| --- | --- |
| `bShouldBeRaised` | `BoolProperty` |
| `LargeShip` | `ObjectProperty` |

### ServerSetSpawnPoint

Server-directed request concerning Set Spawn Point. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29805.

| Exposed property | Reflection type |
| --- | --- |
| `AssignableSPActor` | `ObjectProperty` |

### ServerSetStockpileTargetOverride

Server-directed request concerning Set Stockpile Target Override. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29807.

| Exposed property | Reflection type |
| --- | --- |
| `StockpileTargetOverride` | `ObjectProperty` |

### ServerSetStructureColor

Server-directed request concerning Set Structure Color. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29809.

| Exposed property | Reflection type |
| --- | --- |
| `Color` | `ByteProperty` |
| `Container` | `ObjectProperty` |

### ServerSetVehicleLock

Server-directed request concerning Set Vehicle Lock. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29812.

| Exposed property | Reflection type |
| --- | --- |
| `bIsLocked` | `BoolProperty` |
| `SimVehicle` | `ObjectProperty` |

### ServerSignalAttemptServerTravel

Server-directed request concerning Signal Attempt Server Travel. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29815.

No parameter properties were recorded for this function.

### ServerSimulateDeath

Server-directed request concerning Simulate Death. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29816.

| Exposed property | Reflection type |
| --- | --- |
| `AfterSeconds` | `IntProperty` |
| `bWipeItems` | `BoolProperty` |

### ServerSortItemHolder

Server-directed request concerning Sort Item Holder. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29819.

| Exposed property | Reflection type |
| --- | --- |
| `TargetItemHolder` | `ObjectProperty` |

### ServerSortWreckage

Server-directed request concerning Sort Wreckage. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29821.

| Exposed property | Reflection type |
| --- | --- |
| `SourceItemHolder` | `ObjectProperty` |

### ServerSpawnAllStructures

Server-directed request concerning Spawn All Structures. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29823.

| Exposed property | Reflection type |
| --- | --- |
| `PerStructureCount` | `IntProperty` |

### ServerSpawnAllVehicles

Server-directed request concerning Spawn All Vehicles. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29825.

| Exposed property | Reflection type |
| --- | --- |
| `PerVehicleCount` | `IntProperty` |

### ServerSpectate

Server-directed request concerning Spectate. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29827.

| Exposed property | Reflection type |
| --- | --- |
| `bAllowSpectatorCameraFallback` | `BoolProperty` |
| `Delta` | `Int8Property` |

### ServerSpectateSpawnPoint

Server-directed request concerning Spectate Spawn Point. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29830.

No parameter properties were recorded for this function.

### ServerSplitItemStack

Server-directed request concerning Split Item Stack. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29831.

| Exposed property | Reflection type |
| --- | --- |
| `FromIndex` | `Int8Property` |
| `SplitPercentageQuantized` | `ByteProperty` |
| `TargetItemHolder` | `ObjectProperty` |

### ServerStopRefuelingActorInUse

Server-directed request concerning Stop Refueling Actor In Use. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29835.

| Exposed property | Reflection type |
| --- | --- |
| `RefuelTargetActor` | `ObjectProperty` |
| `RefuelSourceActor` | `ObjectProperty` |

### ServerStopRepairVehicle

Server-directed request concerning Stop Repair Vehicle. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29838.

| Exposed property | Reflection type |
| --- | --- |
| `AssemblyStation` | `ObjectProperty` |

### ServerSubmitContainerToStockpile

Server-directed request concerning Submit Container To Stockpile. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29840.

| Exposed property | Reflection type |
| --- | --- |
| `TargetStockpile` | `ObjectProperty` |
| `Container` | `ObjectProperty` |

### ServerSubmitCrateToStockpile

Server-directed request concerning Submit Crate To Stockpile. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29843.

| Exposed property | Reflection type |
| --- | --- |
| `bSubmitToPublic` | `BoolProperty` |
| `TargetStockpile` | `ObjectProperty` |
| `ShippableCrate` | `ObjectProperty` |

### ServerSubmitFactoryOrder

Server-directed request concerning Submit Factory Order. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29847.

| Exposed property | Reflection type |
| --- | --- |
| `OrderItems` | `ArrayProperty` |
| `SquadId` | `IntProperty` |
| `AccessLevel` | `EnumProperty` |
| `Type` | `EnumProperty` |
| `FactoryComponent` | `ObjectProperty` |

### ServerSubmitItemsFromPlayerStockpileToTargetStockpile

Server-directed request concerning Submit Items From Player Stockpile To Target Stockpile. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29856.

| Exposed property | Reflection type |
| --- | --- |
| `TargetStockpile` | `ObjectProperty` |

### ServerSubmitItemsFromPlayerStockpileToTargetStockpileFiltered

Server-directed request concerning Submit Items From Player Stockpile To Target Stockpile Filtered. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29858.

| Exposed property | Reflection type |
| --- | --- |
| `ItemFilter` | `StructProperty` |
| `TargetStockpile` | `ObjectProperty` |

### ServerSubmitItemsToStockpileFromItemHolder

Server-directed request concerning Submit Items To Stockpile From Item Holder. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29861.

| Exposed property | Reflection type |
| --- | --- |
| `TargetStockpile` | `ObjectProperty` |
| `SourceItemHolder` | `ObjectProperty` |

### ServerSubmitItemsToStockpileFromItemHolderWithItemFilter

Server-directed request concerning Submit Items To Stockpile From Item Holder With Item Filter. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29864.

| Exposed property | Reflection type |
| --- | --- |
| `ItemFilter` | `StructProperty` |
| `TargetStockpile` | `ObjectProperty` |
| `SourceItemHolder` | `ObjectProperty` |

### ServerSubmitLargeItem

Server-directed request concerning Submit Large Item. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29868.

| Exposed property | Reflection type |
| --- | --- |
| `Actor` | `ObjectProperty` |

### ServerSubmitPatients

Server-directed request concerning Submit Patients. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29870.

| Exposed property | Reflection type |
| --- | --- |
| `HospitalComponent` | `ObjectProperty` |

### ServerSubmitRefinementOrder

Server-directed request concerning Submit Refinement Order. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29872.

| Exposed property | Reflection type |
| --- | --- |
| `bTransferAll` | `BoolProperty` |
| `RefinableItemIndex` | `IntProperty` |
| `TargetRefinery` | `ObjectProperty` |

### ServerSubmitRefinementOrderWithLimit

Server-directed request concerning Submit Refinement Order With Limit. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29876.

| Exposed property | Reflection type |
| --- | --- |
| `UserQuantityLimit` | `IntProperty` |
| `RefinableItemIndex` | `IntProperty` |
| `TargetRefinery` | `ObjectProperty` |

### ServerSubmitResourceConverterOrder

Server-directed request concerning Submit Resource Converter Order. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29880.

| Exposed property | Reflection type |
| --- | --- |
| `bTransferAll` | `BoolProperty` |
| `RefinableItemIndex` | `IntProperty` |
| `TargetActor` | `ObjectProperty` |

### ServerSubmitStarterKit

Server-directed request concerning Submit Starter Kit. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29884.

| Exposed property | Reflection type |
| --- | --- |
| `Bitmask` | `UInt16Property` |
| `Actor` | `ObjectProperty` |

### ServerSubmitStructureToStockpile

Server-directed request concerning Submit Structure To Stockpile. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29887.

| Exposed property | Reflection type |
| --- | --- |
| `TargetStockpileName` | `StrProperty` |
| `TargetStockpile` | `ObjectProperty` |
| `Structure` | `ObjectProperty` |

### ServerSubmitTech

Server-directed request concerning Submit Tech. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29891.

| Exposed property | Reflection type |
| --- | --- |
| `ItemIndex` | `ByteProperty` |
| `LevelIndex` | `ByteProperty` |
| `CategoryIndex` | `ByteProperty` |
| `TechStructure` | `ObjectProperty` |

### ServerSubmitVehicleToStockpile

Server-directed request concerning Submit Vehicle To Stockpile. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29896.

| Exposed property | Reflection type |
| --- | --- |
| `TargetStockpile` | `ObjectProperty` |
| `SimVehicle` | `ObjectProperty` |

### ServerSwapEquipment

Server-directed request concerning Swap Equipment. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29899.

| Exposed property | Reflection type |
| --- | --- |
| `BackpackItemIndex` | `Int8Property` |

### ServerSyncDynamicRegionMapData

Server-directed request concerning Sync Dynamic Region Map Data. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29901.

No parameter properties were recorded for this function.

### ServerSyncStaticRegionMapData

Server-directed request concerning Sync Static Region Map Data. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29902.

No parameter properties were recorded for this function.

### ServerSyncTimeToNextWar

Server-directed request concerning Sync Time To Next War. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29903.

No parameter properties were recorded for this function.

### ServerSyncTravelMaps

Server-directed request concerning Sync Travel Maps. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29904.

No parameter properties were recorded for this function.

### ServerSyncWorldPlayerId

Server-directed request concerning Sync World Player Id. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29905.

No parameter properties were recorded for this function.

### ServerTeleportToLocation

Server-directed request concerning Teleport To Location. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29906.

| Exposed property | Reflection type |
| --- | --- |
| `WorldPosition` | `StructProperty` |

### ServerTimeRequest

Server-directed request concerning Time Request. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29908.

| Exposed property | Reflection type |
| --- | --- |
| `RequestTime` | `FloatProperty` |

### ServerToggleVehicleLock

Server-directed request concerning Toggle Vehicle Lock. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29910.

| Exposed property | Reflection type |
| --- | --- |
| `SimVehicle` | `ObjectProperty` |

### ServerTransferItem

Server-directed request concerning Transfer Item. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29912.

| Exposed property | Reflection type |
| --- | --- |
| `bUseStackTransferLimit` | `BoolProperty` |
| `DestItemHolder` | `ObjectProperty` |
| `SourceItemIndex` | `Int8Property` |
| `SourceItemHolder` | `ObjectProperty` |

### ServerTravelToHomeRegion

Server-directed request concerning Travel To Home Region. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29917.

No parameter properties were recorded for this function.

### ServerUnCrateItems

Server-directed request concerning Un Crate Items. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29918.

| Exposed property | Reflection type |
| --- | --- |
| `ItemSlotIndex` | `IntProperty` |
| `TargetItemHolder` | `ObjectProperty` |

### ServerUnpackShippableCrate

Server-directed request concerning Unpack Shippable Crate. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29921.

| Exposed property | Reflection type |
| --- | --- |
| `TargetStockpileName` | `StrProperty` |
| `CodeName` | `NameProperty` |
| `StockpileType` | `EnumProperty` |
| `TargetComponent` | `ObjectProperty` |
| `SourceComponent` | `ObjectProperty` |

### ServerUpdateInfo

Server-directed request concerning Update Info. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29928.

| Exposed property | Reflection type |
| --- | --- |
| `Info` | `UInt32Property` |

### ServerUpgradeStaticTargetStructure

Server-directed request concerning Upgrade Static Target Structure. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29930.

| Exposed property | Reflection type |
| --- | --- |
| `UpgradeCodename` | `NameProperty` |
| `TargetStructure` | `ObjectProperty` |

### ServerUpgradeTargetStructure

Server-directed request concerning Upgrade Target Structure. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29933.

| Exposed property | Reflection type |
| --- | --- |
| `UpgradeRotation` | `StructProperty` |
| `UpgradeCodename` | `NameProperty` |
| `TargetStructure` | `ObjectProperty` |

### ServerUpgradeVehicle

Server-directed request concerning Upgrade Vehicle. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29937.

| Exposed property | Reflection type |
| --- | --- |
| `TargetSimVehicle` | `ObjectProperty` |
| `AssemblyStation` | `ObjectProperty` |

### ServerUseShipRamp

Server-directed request concerning Use Ship Ramp. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29940.

| Exposed property | Reflection type |
| --- | --- |
| `Ramp` | `ObjectProperty` |

### ServerUseUseComponent

Server-directed request concerning Use Use Component. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29942.

| Exposed property | Reflection type |
| --- | --- |
| `UseComponent` | `ObjectProperty` |

### ServerVoteKick

Server-directed request concerning Vote Kick. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29944.

| Exposed property | Reflection type |
| --- | --- |
| `VoteKickCategory` | `EnumProperty` |
| `PlayerOnlineId` | `StrProperty` |

### ServerVoteOnChatMessage

Server-directed request concerning Vote On Chat Message. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29948.

| Exposed property | Reflection type |
| --- | --- |
| `MessageType` | `EnumProperty` |
| `MessageContent` | `StrProperty` |
| `bIsUpVote` | `BoolProperty` |
| `TargetOnlineID` | `StrProperty` |

### ServerVoteOnSignPost

Server-directed request concerning Vote On Sign Post. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29954.

| Exposed property | Reflection type |
| --- | --- |
| `TargetSignPost` | `ObjectProperty` |
| `bIsUpVote` | `BoolProperty` |

### ServerWarMessageTest

Server-directed request concerning War Message Test. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29957.

| Exposed property | Reflection type |
| --- | --- |
| `Message` | `StructProperty` |

### ServerWhisper

Server-directed request concerning Whisper. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29959.

| Exposed property | Reflection type |
| --- | --- |
| `Message` | `StrProperty` |
| `TargetOnlineID` | `StrProperty` |

### SimulateDeath

Name suggests: Simulate Death. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 29962.

| Exposed property | Reflection type |
| --- | --- |
| `AfterSeconds` | `IntProperty` |
| `bWipeItems` | `BoolProperty` |

### SpawnAllStructures

Name suggests: Spawn All Structures. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 29965.

| Exposed property | Reflection type |
| --- | --- |
| `PerStructureCount` | `IntProperty` |

### SpawnAllVehicles

Name suggests: Spawn All Vehicles. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 29967.

| Exposed property | Reflection type |
| --- | --- |
| `PerVehicleCount` | `IntProperty` |

### StartRequestingGarrisonInfo

Name suggests: Start Requesting Garrison Info. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 29969.

No parameter properties were recorded for this function.

### StopRequestingGarrisonInfo

Stops Requesting Garrison Info. Exact cleanup behavior is unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29970.

No parameter properties were recorded for this function.

### StructureIslandDebugDraw

Name suggests: Structure Island Debug Draw. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 29971.

No parameter properties were recorded for this function.

### TestTravel

Name suggests: Test Travel. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 29972.

| Exposed property | Reflection type |
| --- | --- |
| `Yaw` | `FloatProperty` |
| `WorldZ` | `FloatProperty` |
| `WorldY` | `FloatProperty` |
| `WorldX` | `FloatProperty` |
| `SearchMinimumWaterDepth` | `FloatProperty` |
| `ShipDepth` | `FloatProperty` |
| `bWaterTravel` | `BoolProperty` |
| `SearchMaxRadius` | `FloatProperty` |
| `SearchBorderOffset` | `FloatProperty` |

### ToggleShowMouseCursor

Name suggests: Toggle Show Mouse Cursor. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 29982.

No parameter properties were recorded for this function.

### ToggleStabilityDebug

Name suggests: Toggle Stability Debug. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 29983.

No parameter properties were recorded for this function.

### TunnelNetworkDebugDraw

Name suggests: Tunnel Network Debug Draw. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 29984.

No parameter properties were recorded for this function.

### WarMessageTest

Name suggests: War Message Test. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 29985.

| Exposed property | Reflection type |
| --- | --- |
| `TestEnum` | `EnumProperty` |
| `TestStr` | `StrProperty` |
| `TestBool` | `BoolProperty` |
| `TestFloat` | `FloatProperty` |
| `TestInt` | `IntProperty` |

## War.SimPlayerState

### ClientSetIsGodMode

Client-directed operation concerning Set Is God Mode. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32495.

| Exposed property | Reflection type |
| --- | --- |
| `bIsGodMode` | `BoolProperty` |

### OnRep_InactiveSquadIds

Replication notification for Inactive Squad Ids. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32497.

No parameter properties were recorded for this function.

### OnRep_RegimentId

Replication notification for Regiment Id. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32498.

No parameter properties were recorded for this function.

### OnRep_RestrictedState

Replication notification for Restricted State. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32499.

No parameter properties were recorded for this function.

### OnRep_SquadId

Replication notification for Squad Id. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32500.

| Exposed property | Reflection type |
| --- | --- |
| `PreviousSquadId` | `IntProperty` |

## War.SimVehicle

### AllFire

Name suggests: All Fire. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 25154.

No parameter properties were recorded for this function.

### BPOnVehicleOn

Name suggests: BP On Vehicle On. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 25155.

| Exposed property | Reflection type |
| --- | --- |
| `IsOn` | `BoolProperty` |

### ClientAddDriverSuppression

Client-directed operation concerning Add Driver Suppression. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25157.

| Exposed property | Reflection type |
| --- | --- |
| `SuppressAmount` | `FloatProperty` |

### ClientEndActivityState

Client-directed operation concerning End Activity State. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25159.

| Exposed property | Reflection type |
| --- | --- |
| `CharacterToInterrupt` | `ObjectProperty` |

### GetTopHatchOpen

Retrieves or computes Top Hatch Open. Consult the recorded properties for available result fields; exact semantics are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25161.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `BoolProperty` |

### GetTurnAngle

Retrieves or computes Turn Angle. Consult the recorded properties for available result fields; exact semantics are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25163.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `FloatProperty` |

### MulticastApplyDeflectHit

Operation named as a multicast concerning Apply Deflect Hit. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25165.

| Exposed property | Reflection type |
| --- | --- |
| `TankArmourEffectType` | `EnumProperty` |
| `ImpactNormal` | `StructProperty` |
| `ImpactLocation` | `StructProperty` |

### MulticastApplyFatalHit

Operation named as a multicast concerning Apply Fatal Hit. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25170.

| Exposed property | Reflection type |
| --- | --- |
| `bDisableCollisions` | `BoolProperty` |

### MulticastApplyPenetrateHit

Operation named as a multicast concerning Apply Penetrate Hit. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25172.

| Exposed property | Reflection type |
| --- | --- |
| `TankArmourEffectType` | `EnumProperty` |
| `ImpactNormal` | `StructProperty` |
| `ImpactLocation` | `StructProperty` |

### MulticastOnBoostEntered

Operation named as a multicast concerning On Boost Entered. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25177.

No parameter properties were recorded for this function.

### MulticastPassengerEntered

Operation named as a multicast concerning Passenger Entered. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25178.

| Exposed property | Reflection type |
| --- | --- |
| `SeatIndex` | `IntProperty` |

### MulticastPassengerExited

Operation named as a multicast concerning Passenger Exited. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25180.

| Exposed property | Reflection type |
| --- | --- |
| `SeatIndex` | `IntProperty` |

### MulticastPlayLockFX

Operation named as a multicast concerning Play Lock FX. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25182.

No parameter properties were recorded for this function.

### OnRep_ActiveModularMounts

Replication notification for Active Modular Mounts. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25183.

No parameter properties were recorded for this function.

### OnRep_CargoSealed

Replication notification for Cargo Sealed. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25184.

| Exposed property | Reflection type |
| --- | --- |
| `bPrevCargoSealed` | `BoolProperty` |

### OnRep_FuelTank

Replication notification for Fuel Tank. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25186.

| Exposed property | Reflection type |
| --- | --- |
| `PreviousFuelTank` | `StructProperty` |

### OnRep_FuelTankerInfo

Replication notification for Fuel Tanker Info. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25188.

No parameter properties were recorded for this function.

### OnRep_Health

Replication notification for Health. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25189.

No parameter properties were recorded for this function.

### OnRep_IsCommanderHatchOpen

Replication notification for Is Commander Hatch Open. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25190.

No parameter properties were recorded for this function.

### OnRep_IsVehicleOn

Replication notification for Is Vehicle On. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25191.

No parameter properties were recorded for this function.

### OnRep_ItemHolderItems

Replication notification for Item Holder Items. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25192.

No parameter properties were recorded for this function.

### OnRep_Subsystems

Replication notification for Subsystems. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25193.

| Exposed property | Reflection type |
| --- | --- |
| `PreviousSubsystems` | `ByteProperty` |

### OnRep_TankArmour

Replication notification for Tank Armour. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25195.

No parameter properties were recorded for this function.

### OnRep_TeamID

Replication notification for Team ID. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25196.

No parameter properties were recorded for this function.

### OnRep_Tier

Replication notification for Tier. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25197.

No parameter properties were recorded for this function.

### ServerDeployGunner

Server-directed request concerning Deploy Gunner. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25198.

No parameter properties were recorded for this function.

### ServerFire

Server-directed request concerning Fire. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25199.

No parameter properties were recorded for this function.

### ServerOnMount

Server-directed request concerning On Mount. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25200.

| Exposed property | Reflection type |
| --- | --- |
| `PlayerCharacter` | `ObjectProperty` |

### ServerStartBoost

Server-directed request concerning Start Boost. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25202.

No parameter properties were recorded for this function.

### ServerSwitchSeats

Server-directed request concerning Switch Seats. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25203.

| Exposed property | Reflection type |
| --- | --- |
| `NewSeatIndex` | `IntProperty` |

### VehicleCollisionTouched

Name suggests: Vehicle Collision Touched. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 25205.

| Exposed property | Reflection type |
| --- | --- |
| `SweepResult` | `StructProperty` |
| `bFromSweep` | `BoolProperty` |
| `OtherBodyIndex` | `IntProperty` |
| `OtherComp` | `ObjectProperty` |
| `Other` | `ObjectProperty` |
| `OverlappedComp` | `ObjectProperty` |

## War.SimVehicleGunnerSupportAnimInstance

### AnimNotify_OnAlt02FiringOver

Name suggests: Anim Notify On Alt02 Firing Over. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 30144.

| Exposed property | Reflection type |
| --- | --- |
| `Notify` | `ObjectProperty` |

### AnimNotify_OnAlt03FiringOver

Name suggests: Anim Notify On Alt03 Firing Over. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 30146.

| Exposed property | Reflection type |
| --- | --- |
| `Notify` | `ObjectProperty` |

### AnimNotify_OnAlt04FiringOver

Name suggests: Anim Notify On Alt04 Firing Over. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 30148.

| Exposed property | Reflection type |
| --- | --- |
| `Notify` | `ObjectProperty` |

### AnimNotify_OnAltFiringOver

Name suggests: Anim Notify On Alt Firing Over. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 30150.

| Exposed property | Reflection type |
| --- | --- |
| `Notify` | `ObjectProperty` |

### AnimNotify_OnFiringOver

Name suggests: Anim Notify On Firing Over. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 30152.

| Exposed property | Reflection type |
| --- | --- |
| `Notify` | `ObjectProperty` |

## War.SkySphere

### BP_UpdateSunDirection

Name suggests: BP Update Sun Direction. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 32520.

No parameter properties were recorded for this function.

## War.SoldierItemComponent

### OnRep_SoldierVisuals

Replication notification for Soldier Visuals. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 30206.

No parameter properties were recorded for this function.

## War.SoulstoneComponent

### OnRep_IsEquipped

Refreshes the component state associated with the equipped flag. Used when initializing the native hammer component.

Evidence: **Observed in explorer testing**. Source: Historical object dump, line 32529.

No parameter properties were recorded for this function.

### ServerUseSoulstone

Server-directed request concerning Use Soulstone. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32530.

| Exposed property | Reflection type |
| --- | --- |
| `ActivityStateChange` | `StructProperty` |

## War.SpecializedFactoryComponent

### IsProducing

Queries whether Producing holds. The exact predicate is unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32547.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `BoolProperty` |

## War.SpoolProjectile

### OnRep_InitialVelocity

Replication notification for Initial Velocity. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32637.

No parameter properties were recorded for this function.

## War.StaticBase

### OnRep_IsVictoryTown

Replication notification for Is Victory Town. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 31728.

No parameter properties were recorded for this function.

## War.StaticCrane

### OnRep_PowerGridInfo

Replication notification for Power Grid Info. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32651.

No parameter properties were recorded for this function.

## War.StickyBombProjectile

### CallDetonateWithLastHitResult

Name suggests: Call Detonate With Last Hit Result. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 32673.

No parameter properties were recorded for this function.

## War.StockpileUserComponent

### OnRep_Items

Replication notification for Items. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32677.

No parameter properties were recorded for this function.

### OnRep_ReservableItemCrates

Replication notification for Reservable Item Crates. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32678.

No parameter properties were recorded for this function.

### OnRep_StructureCrates

Replication notification for Structure Crates. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32679.

No parameter properties were recorded for this function.

### OnRep_Structures

Replication notification for Structures. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32680.

No parameter properties were recorded for this function.

### OnRep_VehicleCrates

Replication notification for Vehicle Crates. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32681.

No parameter properties were recorded for this function.

### OnRep_Vehicles

Replication notification for Vehicles. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32682.

No parameter properties were recorded for this function.

## War.Structure

### BPOnFireIntensityIncreased

Name suggests: BP On Fire Intensity Increased. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 25452.

| Exposed property | Reflection type |
| --- | --- |
| `NewIntensity` | `IntProperty` |
| `OldIntensity` | `IntProperty` |

### BPOnFireIntensityReduced

Name suggests: BP On Fire Intensity Reduced. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 25455.

| Exposed property | Reflection type |
| --- | --- |
| `NewIntensity` | `IntProperty` |
| `OldIntensity` | `IntProperty` |

### BPOnVehicleDrivingOverDamage

Name suggests: BP On Vehicle Driving Over Damage. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 25458.

No parameter properties were recorded for this function.

### GetTechTreeComponent

Retrieves or computes Tech Tree Component. Consult the recorded properties for available result fields; exact semantics are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25459.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `ObjectProperty` |

### IsCollidingWithDuplicate

Queries whether Colliding With Duplicate holds. The exact predicate is unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25461.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `BoolProperty` |

### MulticastOnVehicleDrivingOverDamage

Operation named as a multicast concerning On Vehicle Driving Over Damage. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25463.

No parameter properties were recorded for this function.

### OnRep_BuildStepProgress

Replication notification for Build Step Progress. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25464.

No parameter properties were recorded for this function.

### OnRep_DynamicTier

Replication notification for Dynamic Tier. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25465.

No parameter properties were recorded for this function.

### OnRep_FireIntensity

Replication notification for Fire Intensity. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25466.

| Exposed property | Reflection type |
| --- | --- |
| `Previous` | `EnumProperty` |

### OnRep_Health

Replication notification for Health. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25469.

No parameter properties were recorded for this function.

### OnRep_IsPrototype

Replication notification for Is Prototype. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25470.

No parameter properties were recorded for this function.

### OnRep_QuantizedRainfall

Replication notification for Quantized Rainfall. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25471.

No parameter properties were recorded for this function.

### OnRep_RecentExtinguishingHit

Replication notification for Recent Extinguishing Hit. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25472.

| Exposed property | Reflection type |
| --- | --- |
| `Previous` | `BoolProperty` |

### Use

Name suggests: Use. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 25474.

| Exposed property | Reflection type |
| --- | --- |
| `UsingPlayer` | `ObjectProperty` |

## War.StructureBuildSite

### OnRep_IsUpgrade

Replication notification for Is Upgrade. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25690.

No parameter properties were recorded for this function.

### OnRep_MigratedModificationMask

Replication notification for Migrated Modification Mask. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25691.

No parameter properties were recorded for this function.

## War.StructureIsland

### OnRep_Structures

Replication notification for Structures. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32701.

No parameter properties were recorded for this function.

## War.StructureSeatComponent

### OnRep_CurrentOccupant

Replication notification for Current Occupant. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32722.

No parameter properties were recorded for this function.

## War.SubmarineDivingMountComponent

### ServerSetDivingPlaneInput

Server-directed request concerning Set Diving Plane Input. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32755.

| Exposed property | Reflection type |
| --- | --- |
| `Input` | `Int8Property` |

## War.SubmarineMountComponent

### ClientSensorPingResponse

Client-directed operation concerning Sensor Ping Response. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32142.

| Exposed property | Reflection type |
| --- | --- |
| `bIsIntel` | `BoolProperty` |
| `Responses` | `ArrayProperty` |

## War.SubmarineVehicle

### CheckDamageDepthWarning

Name suggests: Check Damage Depth Warning. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 32761.

No parameter properties were recorded for this function.

### MulticastPlayCrushFX

Operation named as a multicast concerning Play Crush FX. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32762.

| Exposed property | Reflection type |
| --- | --- |
| `Location` | `StructProperty` |

### OnRep_Ballasts

Replication notification for Ballasts. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32764.

| Exposed property | Reflection type |
| --- | --- |
| `PrevBallastsInfo` | `ArrayProperty` |

### OnRep_ReplicatedElectricity

Replication notification for Replicated Electricity. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32767.

| Exposed property | Reflection type |
| --- | --- |
| `PrevReplicatedElectricity` | `ByteProperty` |

### OnRep_TorpedoTubeStates

Replication notification for Torpedo Tube States. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32769.

No parameter properties were recorded for this function.

### ShowDamageDepthWarning

Name suggests: Show Damage Depth Warning. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 32770.

No parameter properties were recorded for this function.

## War.TankEngineerComponent

### ServerRepair

Server-directed request concerning Repair. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32818.

| Exposed property | Reflection type |
| --- | --- |
| `ActivityStateChange` | `StructProperty` |

### ServerSetDesiredAmmoType

Server-directed request concerning Set Desired Ammo Type. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32820.

| Exposed property | Reflection type |
| --- | --- |
| `InDesiredAmmoType` | `NameProperty` |

## War.TankGunnerMountComponent

### MulticastPlayDebugTrace

Operation named as a multicast concerning Play Debug Trace. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32826.

| Exposed property | Reflection type |
| --- | --- |
| `DamageOuterRadius` | `FloatProperty` |
| `DamageInnerRadius` | `FloatProperty` |
| `HitNormal` | `StructProperty` |
| `HitAngle` | `FloatProperty` |
| `HitLocation` | `StructProperty` |
| `TraceEnd` | `StructProperty` |
| `TraceStart` | `StructProperty` |

### MulticastPlayFiringFX

Operation named as a multicast concerning Play Firing FX. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32834.

No parameter properties were recorded for this function.

### ServerFireShell

Server-directed request concerning Fire Shell. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32835.

| Exposed property | Reflection type |
| --- | --- |
| `InvokeInfo` | `StructProperty` |
| `ActivityStateChange` | `StructProperty` |

## War.TargetingWall

### OnRep_DamageEvents

Replication notification for Damage Events. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32845.

No parameter properties were recorded for this function.

## War.TaskItemComponent

### OnRep_IsEquipped

Refreshes the component state associated with the equipped flag. Used when initializing the native hammer component.

Evidence: **Observed in explorer testing**. Source: Historical object dump, line 28487.

No parameter properties were recorded for this function.

### ServerStopInvokeTask

Server-directed request concerning Stop Invoke Task. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28488.

No parameter properties were recorded for this function.

### ServerTryStartTask

Server-directed request concerning Try Start Task. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28489.

| Exposed property | Reflection type |
| --- | --- |
| `ActivityStateChange` | `StructProperty` |

## War.TeamStructure

### BPSetTeamVisuals

Name suggests: BP Set Team Visuals. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 25661.

| Exposed property | Reflection type |
| --- | --- |
| `VisualTeamId` | `IntProperty` |

### OnRep_TeamIdNotify

Replication notification for Team Id Notify. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25663.

No parameter properties were recorded for this function.

## War.TechTree

### OnRep_TechUnlockBits

Replication notification for Tech Unlock Bits. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32855.

| Exposed property | Reflection type |
| --- | --- |
| `PreviousTechUnlockBits` | `ArrayProperty` |

## War.TechTreeComponent

### OnRep_ItemUnlockBits

Replication notification for Item Unlock Bits. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32867.

| Exposed property | Reflection type |
| --- | --- |
| `PreviousItemUnlockBits` | `IntProperty` |

## War.TechTreeUserComponent

### OnRep_IsActivityBonusActive

Replication notification for Is Activity Bonus Active. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32885.

No parameter properties were recorded for this function.

### ServerSetVote

Server-directed request concerning Set Vote. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32886.

| Exposed property | Reflection type |
| --- | --- |
| `Vote` | `EnumProperty` |
| `SpawnPointCategory` | `EnumProperty` |

## War.TemperatureModifierBoxComponent

### OnBeginOverlap

Event handler or notification concerning Begin Overlap. The trigger and side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32895.

| Exposed property | Reflection type |
| --- | --- |
| `SweepResult` | `StructProperty` |
| `bFromSweep` | `BoolProperty` |
| `OtherBodyIndex` | `IntProperty` |
| `OtherComp` | `ObjectProperty` |
| `OtherActor` | `ObjectProperty` |
| `OverlappedComponent` | `ObjectProperty` |

### OnEndOverlap

Event handler or notification concerning End Overlap. The trigger and side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32902.

| Exposed property | Reflection type |
| --- | --- |
| `OtherBodyIndex` | `IntProperty` |
| `OtherComp` | `ObjectProperty` |
| `OtherActor` | `ObjectProperty` |
| `OverlappedComp` | `ObjectProperty` |

## War.TemperatureModifierSphereComponent

### OnBeginOverlap

Event handler or notification concerning Begin Overlap. The trigger and side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32907.

| Exposed property | Reflection type |
| --- | --- |
| `SweepResult` | `StructProperty` |
| `bFromSweep` | `BoolProperty` |
| `OtherBodyIndex` | `IntProperty` |
| `OtherComp` | `ObjectProperty` |
| `OtherActor` | `ObjectProperty` |
| `OverlappedComponent` | `ObjectProperty` |

### OnEndOverlap

Event handler or notification concerning End Overlap. The trigger and side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32914.

| Exposed property | Reflection type |
| --- | --- |
| `OtherBodyIndex` | `IntProperty` |
| `OtherComp` | `ObjectProperty` |
| `OtherActor` | `ObjectProperty` |
| `OverlappedComp` | `ObjectProperty` |

## War.TorpedoGunnerMountComponent

### ServerCycleRange

Server-directed request concerning Cycle Range. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32926.

No parameter properties were recorded for this function.

### ServerStartInvoke

Server-directed request concerning Start Invoke. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32927.

| Exposed property | Reflection type |
| --- | --- |
| `TargetDepth` | `FloatProperty` |
| `TargetDirection` | `StructProperty` |
| `ActivityStateChange` | `StructProperty` |

## War.TorpedoProjectile

### OnRep_SiblingProjectiles

Replication notification for Sibling Projectiles. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32937.

No parameter properties were recorded for this function.

## War.TrainPassengerMountComponent

### ServerSubmitItems

Server-directed request concerning Submit Items. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32959.

| Exposed property | Reflection type |
| --- | --- |
| `TargetActor` | `ObjectProperty` |

## War.TransportTruck

### OnRep_GunnerYawAndPitch

Replication notification for Gunner Yaw And Pitch. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32964.

No parameter properties were recorded for this function.

### OnRep_StashedAmmo

Replication notification for Stashed Ammo. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 32965.

No parameter properties were recorded for this function.

## War.TravelManager

### ProfileSyncComplete

Name suggests: Profile Sync Complete. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 32972.

| Exposed property | Reflection type |
| --- | --- |
| `PendingTravelId` | `UInt32Property` |
| `bSuccess` | `BoolProperty` |

## War.TunnelNode

### BPSetTunnelConnectionStateVisuals

Name suggests: BP Set Tunnel Connection State Visuals. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 26173.

| Exposed property | Reflection type |
| --- | --- |
| `NewTunnelConnectionState` | `EnumProperty` |

### OnRep_TunnelConnectionState

Replication notification for Tunnel Connection State. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 26176.

No parameter properties were recorded for this function.

## War.UserComponent

### OnRep_AssociatedActor

Replication notification for Associated Actor. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27489.

No parameter properties were recorded for this function.

### OnRep_AssociatedComponent

Replication notification for Associated Component. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27490.

No parameter properties were recorded for this function.

## War.VisibilityToggleAreaComponent

### OnBeginOverlap

Event handler or notification concerning Begin Overlap. The trigger and side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28179.

| Exposed property | Reflection type |
| --- | --- |
| `SweepResult` | `StructProperty` |
| `bFromSweep` | `BoolProperty` |
| `OtherBodyIndex` | `IntProperty` |
| `OtherComp` | `ObjectProperty` |
| `OtherActor` | `ObjectProperty` |
| `OverlappedComponent` | `ObjectProperty` |

### OnEndOverlap

Event handler or notification concerning End Overlap. The trigger and side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28186.

| Exposed property | Reflection type |
| --- | --- |
| `OtherBodyIndex` | `IntProperty` |
| `OtherComp` | `ObjectProperty` |
| `OtherActor` | `ObjectProperty` |
| `OverlappedComp` | `ObjectProperty` |

## War.WarBeaconClient

### ClientJoinQueueResponse

Client-directed operation concerning Join Queue Response. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 33196.

| Exposed property | Reflection type |
| --- | --- |
| `JoinWarResponse` | `EnumProperty` |

### ClientJoinServer

Client-directed operation concerning Join Server. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 33199.

| Exposed property | Reflection type |
| --- | --- |
| `TeamId` | `EnumProperty` |

### ClientOfflineCharacterExpired

Client-directed operation concerning Offline Character Expired. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 33202.

No parameter properties were recorded for this function.

### ClientOnServerTravelling

Client-directed operation concerning On Server Travelling. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 33203.

No parameter properties were recorded for this function.

### ClientPlayerIsBannedResponse

Client-directed operation concerning Player Is Banned Response. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 33204.

| Exposed property | Reflection type |
| --- | --- |
| `BanReasonInfo` | `StructProperty` |
| `BanDurationTicks` | `Int64Property` |
| `IsBanned` | `BoolProperty` |

### ClientUpdateQueueStatus

Client-directed operation concerning Update Queue Status. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 33208.

| Exposed property | Reflection type |
| --- | --- |
| `NumPlayersAhead` | `IntProperty` |

### ServerJoinQueue

Server-directed request concerning Join Queue. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 33210.

| Exposed property | Reflection type |
| --- | --- |
| `JoinRequestData` | `StructProperty` |

### ServerLeaveQueue

Server-directed request concerning Leave Queue. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 33212.

No parameter properties were recorded for this function.

### ServerRequestQueueStatusUpdate

Server-directed request concerning Request Queue Status Update. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 33213.

No parameter properties were recorded for this function.

## War.WarCharacter

### IsPawnVisible

Queries whether Pawn Visible holds. The exact predicate is unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25125.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `BoolProperty` |
| `TargetPawn` | `ObjectProperty` |

### MulticastPerformCallOut

Operation named as a multicast concerning Perform Call Out. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25128.

| Exposed property | Reflection type |
| --- | --- |
| `CalloutInfoIndex` | `Int8Property` |
| `FactionId` | `EnumProperty` |

### MulticastPlaceCalloutMarker

Operation named as a multicast concerning Place Callout Marker. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25132.

| Exposed property | Reflection type |
| --- | --- |
| `Location` | `StructProperty` |
| `CalloutInfoIndex` | `Int8Property` |
| `FactionId` | `EnumProperty` |

### OnRep_Muddyness

Replication notification for Muddyness. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25137.

| Exposed property | Reflection type |
| --- | --- |
| `PreviousMuddyness` | `ByteProperty` |

### OnRep_Temperature

Replication notification for Temperature. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25139.

| Exposed property | Reflection type |
| --- | --- |
| `PreviousTemperature` | `ByteProperty` |

### ServerUnstuck

Server-directed request concerning Unstuck. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25141.

No parameter properties were recorded for this function.

### ServerUseStructure

Server-directed request concerning Use Structure. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 25142.

| Exposed property | Reflection type |
| --- | --- |
| `Structure` | `ObjectProperty` |

## War.WarExplosionEffect

### BPDetonate

Name suggests: BP Detonate. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 28056.

No parameter properties were recorded for this function.

### BPTelegraph

Name suggests: BP Telegraph. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 28057.

No parameter properties were recorded for this function.

### BPTelegraphProjectile

Name suggests: BP Telegraph Projectile. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 28058.

| Exposed property | Reflection type |
| --- | --- |
| `TimeUntilDetonation` | `FloatProperty` |
| `ImpactVelocity` | `StructProperty` |

### GetTimeSinceDetonation

Retrieves or computes Time Since Detonation. Consult the recorded properties for available result fields; exact semantics are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28061.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `FloatProperty` |

### MulticastDetonate

Operation named as a multicast concerning Detonate. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28063.

No parameter properties were recorded for this function.

### MulticastTelegraph

Operation named as a multicast concerning Telegraph. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28064.

| Exposed property | Reflection type |
| --- | --- |
| `TimeUntilDetonation` | `FloatProperty` |

### OnParticleSystemFinished

Event handler or notification concerning Particle System Finished. The trigger and side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 28066.

| Exposed property | Reflection type |
| --- | --- |
| `PSystem` | `ObjectProperty` |

## War.WarGameInstance

### DumpCollisionProfiles

Name suggests: Dump Collision Profiles. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 33254.

| Exposed property | Reflection type |
| --- | --- |
| `ProfileNameFilters` | `ArrayProperty` |
| `BaseClassFilters` | `ArrayProperty` |
| `Type` | `ClassProperty` |
| `OutputFileName` | `StrProperty` |

### DumpComponentOwners

Name suggests: Dump Component Owners. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 33261.

| Exposed property | Reflection type |
| --- | --- |
| `ComponentType` | `ClassProperty` |
| `OutputFileName` | `StrProperty` |

### DumpProperties

Name suggests: Dump Properties. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 33264.

| Exposed property | Reflection type |
| --- | --- |
| `PropertyNameFilter` | `ArrayProperty` |
| `BaseClassFilters` | `ArrayProperty` |
| `Type` | `ClassProperty` |
| `OutputFileName` | `StrProperty` |

### GetLocalNetworkVersion

Retrieves or computes Local Network Version. Consult the recorded properties for available result fields; exact semantics are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 33271.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `UInt32Property` |

### ResetServerTravelStatusOnClient

Name suggests: Reset Server Travel Status On Client. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 33273.

No parameter properties were recorded for this function.

## War.WarPlayerController

### ClientBorderTravelArrived

Client-directed operation concerning Border Travel Arrived. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Current runtime log (parameter metadata unavailable), line 360.

No parameter properties were recorded for this function.

### ClientBorderTravelComplete

Client-directed operation concerning Border Travel Complete. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Current runtime log (parameter metadata unavailable), line 361.

No parameter properties were recorded for this function.

### ClientBorderTravelFailure

Client-directed operation concerning Border Travel Failure. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Current runtime log (parameter metadata unavailable), line 362.

No parameter properties were recorded for this function.

### ClientBorderTravelPending

Client-directed operation concerning Border Travel Pending. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Current runtime log (parameter metadata unavailable), line 363.

No parameter properties were recorded for this function.

### ClientBorderTravelProgress

Client-directed operation concerning Border Travel Progress. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Current runtime log (parameter metadata unavailable), line 364.

No parameter properties were recorded for this function.

### ClientBorderTravelQueueCancelled

Client-directed operation concerning Border Travel Queue Cancelled. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Current runtime log (parameter metadata unavailable), line 365.

No parameter properties were recorded for this function.

### ClientBorderTravelSuccess

Client-directed operation concerning Border Travel Success. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Current runtime log (parameter metadata unavailable), line 366.

No parameter properties were recorded for this function.

### ClientQueueForBorderTravel

Client-directed operation concerning Queue For Border Travel. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Current runtime log (parameter metadata unavailable), line 367.

No parameter properties were recorded for this function.

### ClientQueueForTravel

Client-directed operation concerning Queue For Travel. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29057.

| Exposed property | Reflection type |
| --- | --- |
| `RegionConnectionInfo` | `StructProperty` |
| `DestinationMapId` | `EnumProperty` |

### ClientTravelArrived

Client-directed operation concerning Travel Arrived. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29061.

| Exposed property | Reflection type |
| --- | --- |
| `ReservationLocation` | `StructProperty` |

### ClientTravelComplete

Client-directed operation concerning Travel Complete. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29063.

| Exposed property | Reflection type |
| --- | --- |
| `InvulnerabilityDuration` | `FloatProperty` |
| `TravelId` | `UInt64Property` |

### ClientTravelFailure

Client-directed operation concerning Travel Failure. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29066.

| Exposed property | Reflection type |
| --- | --- |
| `PartySize` | `IntProperty` |
| `Result` | `EnumProperty` |

### ClientTravelPending

Client-directed operation concerning Travel Pending. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29070.

| Exposed property | Reflection type |
| --- | --- |
| `DestinationMapId` | `EnumProperty` |
| `PendingTravelId` | `IntProperty` |

### ClientTravelProgress

Client-directed operation concerning Travel Progress. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29074.

| Exposed property | Reflection type |
| --- | --- |
| `AdditionalDelay` | `FloatProperty` |
| `NumPlayersTotal` | `UInt32Property` |
| `NumPlayersConnected` | `UInt32Property` |

### ClientTravelSuccess

Client-directed operation concerning Travel Success. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29078.

| Exposed property | Reflection type |
| --- | --- |
| `Delay` | `FloatProperty` |
| `RegionConnectionInfo` | `StructProperty` |
| `TravelId` | `UInt64Property` |

### SelectWarDrawDebugWorld

Name suggests: Select War Draw Debug World. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 29082.

No parameter properties were recorded for this function.

### ServerBorderTravelLoadComplete

Server-directed request concerning Border Travel Load Complete. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Current runtime log (parameter metadata unavailable), line 368.

No parameter properties were recorded for this function.

### ServerClientTravelLoadComplete

Server-directed request concerning Client Travel Load Complete. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29083.

No parameter properties were recorded for this function.

### ServerInitiateBorderTravel

Server-directed request concerning Initiate Border Travel. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Current runtime log (parameter metadata unavailable), line 369.

No parameter properties were recorded for this function.

### ServerInitiateTravel

Server-directed request concerning Initiate Travel. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 29084.

No parameter properties were recorded for this function.

## War.WarProjectile

### ApplyExplosiveDamageAndSpawnFx

Name suggests: Apply Explosive Damage And Spawn Fx. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 27447.

| Exposed property | Reflection type |
| --- | --- |
| `HitResult` | `StructProperty` |

### Detonate

Name suggests: Detonate. This snapshot provides no implementation or documentation; its behavior has not been verified.

Evidence: **Unknown; name interpretation only**. Source: Historical object dump, line 27449.

| Exposed property | Reflection type |
| --- | --- |
| `HitResult` | `StructProperty` |

### MulticastExplodeAll

Operation named as a multicast concerning Explode All. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27451.

| Exposed property | Reflection type |
| --- | --- |
| `Impact` | `StructProperty` |

### OnExploded

Event handler or notification concerning Exploded. The trigger and side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27453.

| Exposed property | Reflection type |
| --- | --- |
| `HitResult` | `StructProperty` |

### OnPhysicsVolumeChanged

Event handler or notification concerning Physics Volume Changed. The trigger and side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27455.

| Exposed property | Reflection type |
| --- | --- |
| `NewVolume` | `ObjectProperty` |

### OnProjectileStop

Event handler or notification concerning Projectile Stop. The trigger and side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27457.

| Exposed property | Reflection type |
| --- | --- |
| `HitResult` | `StructProperty` |

### OnRep_Exploded

Replication notification for Exploded. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27459.

No parameter properties were recorded for this function.

### SetHomingTarget

Changes Homing Target on the owner or supplied target. Required callbacks and authority conditions are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 27460.

| Exposed property | Reflection type |
| --- | --- |
| `Target` | `ObjectProperty` |

## War.WarReplicationGraphDebugActor

### ClientActorInfo

Client-directed operation concerning Actor Info. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 33522.

| Exposed property | Reflection type |
| --- | --- |
| `ViewLocation` | `StructProperty` |
| `DebugInfo` | `ArrayProperty` |

### ClientViewTargets

Client-directed operation concerning View Targets. Exact delivery requirements and side effects are not present in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 33526.

| Exposed property | Reflection type |
| --- | --- |
| `NetViewer` | `StructProperty` |

### ServerActorInfo

Server-directed request concerning Actor Info. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 33528.

| Exposed property | Reflection type |
| --- | --- |
| `MatchString` | `StrProperty` |

### ServerViewTargets

Server-directed request concerning View Targets. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 33530.

| Exposed property | Reflection type |
| --- | --- |
| `Delay` | `FloatProperty` |

## War.WarStatics

### IsNight

Queries whether Night holds. The exact predicate is unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 33582.

| Exposed property | Reflection type |
| --- | --- |
| `ReturnValue` | `BoolProperty` |
| `WorldContextObject` | `ObjectProperty` |

## War.WatchTowerMountComponent

### ServerSetRotationDirection

Server-directed request concerning Set Rotation Direction. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 33589.

| Exposed property | Reflection type |
| --- | --- |
| `Direction` | `EnumProperty` |

## War.WaterMineItemComponent

### ServerStartInvoke

Server-directed request concerning Start Invoke. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 33598.

| Exposed property | Reflection type |
| --- | --- |
| `InDetonationDepth` | `FloatProperty` |
| `MouseTraceEnd` | `StructProperty` |
| `MouseTraceStart` | `StructProperty` |
| `ActivityStateChange` | `StructProperty` |

## War.WeaponFireFX

### OnProjectileStop

Event handler or notification concerning Projectile Stop. The trigger and side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 33620.

| Exposed property | Reflection type |
| --- | --- |
| `HitResult` | `StructProperty` |

## War.WeatherIceActor

### OnRep_ReplicatedStates

Replication notification for Replicated States. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 33633.

| Exposed property | Reflection type |
| --- | --- |
| `PreviousReplicatedStates` | `ArrayProperty` |

## War.WeatherStation

### OnRep_State

Replication notification for State. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 33686.

No parameter properties were recorded for this function.

### OnRep_Yaw

Replication notification for Yaw. Usually refreshes local state after that property changes; exact side effects are unknown.

Evidence: **Inferred from naming**. Source: Historical object dump, line 33687.

| Exposed property | Reflection type |
| --- | --- |
| `PreviousYaw` | `FloatProperty` |

## War.WeatherStationMountComponent

### ServerStartPrediction

Server-directed request concerning Start Prediction. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 33720.

No parameter properties were recorded for this function.

## War.WeatherStationUserComponent

### ServerConnectToNetwork

Server-directed request concerning Connect To Network. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 33721.

| Exposed property | Reflection type |
| --- | --- |
| `GlobalID` | `StructProperty` |

### ServerDisconnectFromNetwork

Server-directed request concerning Disconnect From Network. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 33723.

| Exposed property | Reflection type |
| --- | --- |
| `bResetConnectionTo` | `BoolProperty` |

## War.WorkItemComponent

### OnRep_IsEquipped

Refreshes the component state associated with the equipped flag. Used when initializing the native hammer component.

Evidence: **Observed in explorer testing**. Source: Historical object dump, line 33730.

No parameter properties were recorded for this function.

### ServerPerformWork

Server-directed request concerning Perform Work. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 33731.

| Exposed property | Reflection type |
| --- | --- |
| `ActivityStateChange` | `StructProperty` |
| `InTargetActorComponent` | `ObjectProperty` |
| `InTargetActor` | `ObjectProperty` |

## War.ZombieWeaponComponent

### MulticastRangedAttackTriggered

Operation named as a multicast concerning Ranged Attack Triggered. Actual network flags and recipients are not recorded in this dump.

Evidence: **Inferred from naming**. Source: Historical object dump, line 33744.

No parameter properties were recorded for this function.

### OnRep_IsEquipped

Refreshes the component state associated with the equipped flag. Used when initializing the native hammer component.

Evidence: **Observed in explorer testing**. Source: Historical object dump, line 33745.

No parameter properties were recorded for this function.

### ServerInvokeFrontalAOEAttack

Server-directed request concerning Invoke Frontal AOE Attack. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 33746.

| Exposed property | Reflection type |
| --- | --- |
| `ActivityStateChange` | `StructProperty` |

### ServerInvokePrimaryAttack

Server-directed request concerning Invoke Primary Attack. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 33748.

| Exposed property | Reflection type |
| --- | --- |
| `ActivityStateChange` | `StructProperty` |

### ServerInvokeRangedAttack

Server-directed request concerning Invoke Ranged Attack. The name alone does not establish RPC flags, validation or a working standalone implementation.

Evidence: **Inferred from naming**. Source: Historical object dump, line 33750.

| Exposed property | Reflection type |
| --- | --- |
| `ActivityStateChange` | `StructProperty` |
| `WeaponInvokeInfo` | `StructProperty` |
