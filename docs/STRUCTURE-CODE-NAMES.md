# ServerBuildStructure — StructureCodeName values

`StructureCodeName` is an Unreal `FName`, not an enum or a Blueprint asset path. Use the structure default’s `CodeName`: for example, `StorageBox`, not `BPStorageBox` or `BPStorageBox_C`. In UE4SS Lua, construct it as `FName("StorageBox")`.

The primary list contains **256 structure-catalog candidates** extracted from `E:\Foxhole\StructureAssemblies\structures.json`. Catalog membership does not prove that every entry can be placed directly by this RPC: upgrades, connectors, faction/tech requirements, location checks, and loaded assets can affect acceptance. Finished storage-box placement has been observed in the explorer. The full list has not been runtime validated.

[Plain code list](structure-code-names.txt) · [CSV with names and categories](structure-code-names.csv) · [All raw CodeName exports, with catalog membership](structure-code-names-all-raw.json)

## Structure catalog

| StructureCodeName | Display name | Category | Build category | Asset |
| --- | --- | --- | --- | --- |
| `AircraftCrate` | Aircraft Crate | Structures |  | `BPAircraftCrate` |
| `AircraftDepot` | Aircraft Depot | Structures |  | `BPAircraftDepot` |
| `AircraftFactory` | Aircraft Hangar | Structures |  | `BPAircraftFactory` |
| `AircraftRunwayT1` | Aircraft Runway (Tier 1) | Structures |  | `BPAircraftRunwayT1` |
| `AircraftRunwayT2` | Aircraft Runway (Tier 2) | Structures |  | `BPAircraftRunwayT2` |
| `AmmoRoomT2` | Storage Room (Tier 2) | Bunkers | Bunker | `BPAmmoRoomT2` |
| `AmmoRoomT3` | Storage Room (Tier 3) | Bunkers | Bunker | `BPAmmoRoomT3` |
| `ArtilleryAIT1` | Artillery Garrison (Tier 1) | Bunkers | Bunker | `BPArtilleryAIT1` |
| `ArtilleryAIT2` | Artillery Garrison (Tier 2) | Bunkers | Bunker | `BPArtilleryAIT2` |
| `ArtilleryAIT3` | Artillery Garrison (Tier 3) | Bunkers | Bunker | `BPArtilleryAIT3` |
| `ATGunAIT1` | AT Gun Garrison (Tier 1) | Bunkers | Bunker | `BPATGunAIT1` |
| `ATGunAIT2` | AT Gun Garrison (Tier 2) | Bunkers | Bunker | `BPATGunAIT2` |
| `ATGunAIT3` | AT Gun Garrison (Tier 3) | Bunkers | Bunker | `BPATGunAIT3` |
| `ATPillbox` | Anti-Tank Rifle Pillbox | Structures | Defense | `BPATPillbox` |
| `BorderBase` | Border Base | Structures |  | `BPBorderBase` |
| `CoastalGun` | Coastal Gun | Structures |  | `BPCoastalGun` |
| `ConcreteBridge` | Concrete Bridge | Structures |  | `BPConcreteBridge` |
| `ConcreteBridgeNoBlocker` | Concrete Bridge | Structures |  | `BPConcreteBridgeNoBlocker` |
| `ConcreteMixer` | Concrete Mixer | Facilities | Shippables | `BPConcreteMixer` |
| `ConstructionEquipment` | Construction Equipment | Facilities | Shippables | `BPConstructionEquipment` |
| `ConstructionYard` | Construction Yard | Structures |  | `BPConstructionYard` |
| `CraterLarge` | Crater | Structures |  | `BPCraterLarge` |
| `CraterLargeFill` | Fill In | Structures |  | `BPCraterLargeFill` |
| `CraterMedium` | Crater | Structures |  | `BPCraterMedium` |
| `CraterMediumFill` | Fill In | Structures |  | `BPCraterMediumFill` |
| `DeployedATRifleTC` | Deployed Anti-Tank Rifle | Structures | Defense | `BPDeployedATRifleTC` |
| `DeployedATRPGTW` | Deployed R.P.G. | Structures | Defense | `BPDeployedATRPGTW` |
| `DeployedBannerTC` | Legion Vexillum | Structures | Defense | `BPDeployedBannerTC` |
| `DeployedBannerTW` | War Ensign | Structures | Defense | `BPDeployedBannerTW` |
| `DeployedExplosiveTripod` | Havoc Charge | Structures | Defense | `BPDeployedExplosiveTripod` |
| `DeployedGrenadeLauncherTC` | Fissura gd.I | Structures | Defense | `BPDeployedGrenadeLauncherTC` |
| `DeployedISG` | Deployed Infantry Support Gun | Structures | Defense | `BPDeployedISG` |
| `DeployedListeningKit` | Listening Kit | Structures | Defense | `BPDeployedListeningKit` |
| `DeployedMGTC` | Deployed Machinegun | Structures | Defense | `BPDeployedMGTC` |
| `DeployedMGTW` | Deployed Machinegun | Structures | Defense | `BPDeployedMGTW` |
| `DeployedRPGTW` | Deployed RPG | Structures | Defense | `BPDeployedRPGTW` |
| `DeployedSatchelChargeT` | Deployed Havoc Charge | Structures | Defense | `BPDeployedSatchelChargeT` |
| `DeployedTripod` | Deployed Tripod | Structures | Defense | `BPDeployedTripod` |
| `DeployedWindsockT` | Wind Sock | Structures | Defense | `BPDeployedWindsockT` |
| `DrawbridgeA` | Drawbridge | Structures |  | `BPDrawbridgeA` |
| `DrawbridgeB` | Drawbridge | Structures |  | `BPDrawbridgeB` |
| `DrawbridgeC` | Drawbridge | Structures |  | `BPDrawbridgeC` |
| `DroppedItemStash` | Dropped Items | Structures |  | `BPDroppedItemStash` |
| `EmplacedAircraftC` | DAE 5b “Zeal” | Structures | Shippables | `BPEmplacedAircraftC` |
| `EmplacedAircraftW` | Leary AA-70 Bolas | Structures | Shippables | `BPEmplacedAircraftW` |
| `EmplacedATLargeW` | Huber Starbreaker 94.5mm | Structures | Shippables | `BPEmplacedATLargeW` |
| `EmplacedATW` | Leary Shellbore 68mm | Structures | Shippables | `BPEmplacedATW` |
| `EmplacedCannonLargeC` | DAE 2a-1 “Ruptura” | Structures | Shippables | `BPEmplacedCannonLargeC` |
| `EmplacedHeavyArtilleryC` | 50-500 “Thunderbolt” Cannon | Structures | Shippables | `BPEmplacedHeavyArtilleryC` |
| `EmplacedHeavyArtilleryW` | Huber Exalt 150mm | Structures | Shippables | `BPEmplacedHeavyArtilleryW` |
| `EmplacedIndirectC` | DAE 1o-3 “Polybolos” | Structures | Shippables | `BPEmplacedIndirectC` |
| `EmplacedInfantryC` | DAE 1b-2 “Serra” | Structures | Shippables | `BPEmplacedInfantryC` |
| `EmplacedInfantryW` | Leary Snare Trap 20 | Structures | Shippables | `BPEmplacedInfantryW` |
| `EmplacedLightArtilleryW` | Huber Lariat 120mm | Structures | Shippables | `BPEmplacedLightArtilleryW` |
| `EmplacedMultiC` | DAE 3b-2 “Hades’ Net” | Structures | Shippables | `BPEmplacedMultiC` |
| `EngineeringCenter` | Engineering Center | Structures |  | `BPEngineeringCenter` |
| `EngineRoomT2` | Engine Room (Tier 2) | Bunkers | Bunker | `BPEngineRoomT2` |
| `EngineRoomT3` | Engine Room (Tier 3) | Bunkers | Bunker | `BPEngineRoomT3` |
| `FacilityCatwalkPlatform` | Catwalk Platform | Facilities | Facility | `BPFacilityCatwalkPlatform` |
| `FacilityCatwalkStairs` | Catwalk Stairs | Facilities | Facility | `BPFacilityCatwalkStairs` |
| `FacilityCrane` | BMS Foreman Stacker | Facilities | Facility | `BPFacilityCrane` |
| `FacilityFactoryAircraft` | Aircraft Maintenance Factory | Facilities | Facility | `BPFacilityFactoryAircraft` |
| `FacilityFactoryAmmo` | Ammunition Factory | Facilities | Facility | `BPFacilityFactoryAmmo` |
| `FacilityFactorySmallArms` | Infantry Kit Factory | Facilities | Facility | `BPFacilityFactorySmallArms` |
| `FacilityMineOil` | Oil Well | Facilities | Mining | `BPFacilityMineOil` |
| `FacilityMineOilRig` | Offshore Platform | Facilities | Mining | `BPFacilityMineOilRig` |
| `FacilityMineResource1` | Stationary Harvester (Salvage) | Facilities | Mining | `BPFacilityMineResource1` |
| `FacilityMineResource2` | Stationary Harvester (Components) | Facilities | Mining | `BPFacilityMineResource2` |
| `FacilityMineResource3` | Stationary Harvester (Sulfur) | Facilities | Mining | `BPFacilityMineResource3` |
| `FacilityMineResource4` | Stationary Harvester (Coal) | Facilities | Mining | `BPFacilityMineResource4` |
| `FacilityMineWater` | Water Pump | Facilities | Liquids | `BPFacilityMineWater` |
| `FacilityModificationCenter` | Field Modification Center | Facilities | Facility | `BPFacilityModificationCenter` |
| `FacilityPipeValve` | Pipeline Valve | Connections | Liquids | `BPFacilityPipeValve` |
| `FacilityPowerDiesel` | Diesel Power Plant | Facilities | Power | `BPFacilityPowerDiesel` |
| `FacilityPowerOil` | Power Station | Facilities | Power | `BPFacilityPowerOil` |
| `FacilityRefinery1` | Materials Factory | Facilities | Facility | `BPFacilityRefinery1` |
| `FacilityRefinery2` | Metalworks Factory | Facilities | Facility | `BPFacilityRefinery2` |
| `FacilityRefineryCoal` | Coal Refinery | Facilities | Facility | `BPFacilityRefineryCoal` |
| `FacilityRefineryOil` | Oil Refinery | Facilities | Facility | `BPFacilityRefineryOil` |
| `FacilitySiloOil` | Liquid Silo | Facilities | Liquids | `BPFacilitySiloOil` |
| `FacilityTransferCrate` | Crate Transfer Station | Facilities | Facility | `BPFacilityTransferCrate` |
| `FacilityTransferLiquid` | Liquid Transfer Station | Facilities | Liquids | `BPFacilityTransferLiquid` |
| `FacilityTransferMaterial` | Material Transfer Station | Facilities | Facility | `BPFacilityTransferMaterial` |
| `FacilityTransferResource` | Resource Transfer Station | Facilities | Facility | `BPFacilityTransferResource` |
| `FacilityVehicleFactory1` | Small Assembly Station | Facilities | Facility | `BPFacilityVehicleFactory1` |
| `FacilityVehicleFactory2` | Large Assembly Station | Facilities | Facility | `BPFacilityVehicleFactory2` |
| `FacilityVehicleFactory3` | Dry Dock | Facilities | Facility | `BPFacilityVehicleFactory3` |
| `Factory` | Factory | Structures |  | `BPFactory` |
| `FieldHospital` | Field Hospital | Structures |  | `BPFieldHospital` |
| `FirePitT1` | Fire Pit | Structures |  | `BPFirePitT1` |
| `FirePitT2` | Field Range | Structures |  | `BPFirePitT2` |
| `FortArtilleryShelterT1` | Artillery Shelter Room (Tier 1) | Bunkers | Bunker | `BPFortArtilleryShelterT1` |
| `FortArtilleryShelterT2` | Artillery Shelter Room (Tier 2) | Bunkers | Bunker | `BPFortArtilleryShelterT2` |
| `FortArtilleryShelterT3` | Artillery Shelter Room (Tier 3) | Bunkers | Bunker | `BPFortArtilleryShelterT3` |
| `FortBaseT1` | Bunker Base | Bunkers | Bunker | `BPFortBaseT1` |
| `FortBaseT2` | Bunker Base | Bunkers | Bunker | `BPFortBaseT2` |
| `FortBaseT3` | Bunker Base | Bunkers | Bunker | `BPFortBaseT3` |
| `FortConstructionPart` | Construction Parts | Bunkers | Shippables | `BPFortConstructionPart` |
| `FortCornerFill` | Fill In | Bunkers | Bunker | `BPFortCornerFill` |
| `FortCornerT1` | Bunker Corner (Tier 1) | Bunkers | Bunker | `BPFortCornerT1` |
| `FortCornerT2` | Bunker Corner (Tier 2) | Bunkers | Bunker | `BPFortCornerT2` |
| `FortCornerT2Fill` | Fill In | Bunkers | Bunker | `BPFortCornerT2Fill` |
| `FortCornerT3` | Bunker Corner (Tier 3) | Bunkers | Bunker | `BPFortCornerT3` |
| `FortEmpT3` | Large Structure Foundation | Bunkers | Bunker | `BPFortEmpT3` |
| `FortFill` | Fill In | Bunkers | Bunker | `BPFortFill` |
| `FortFirePitT1` | Bunker Hearth (Tier 1) | Bunkers | Bunker | `BPFortFirePitT1` |
| `FortFirePitT2` | Bunker Hearth (Tier 2) | Bunkers | Bunker | `BPFortFirePitT2` |
| `FortFirePitT3` | Bunker Hearth (Tier 3) | Bunkers | Bunker | `BPFortFirePitT3` |
| `FortFlameT2` | Fire Suppression Room (Tier 2) | Bunkers | Bunker | `BPFortFlameT2` |
| `FortFlameT3` | Fire Suppression Room (Tier 3) | Bunkers | Bunker | `BPFortFlameT3` |
| `FortGarrisonStation` | Underground Fortress | Bunkers | Bunker | `BPFortGarrisonStation` |
| `FortGarrisonStationPart` | Underground Fortress Parts | Bunkers | Shippables | `BPFortGarrisonStationPart` |
| `FortIntelCenterPart` | Intelligence Center Parts | Bunkers | Shippables | `BPFortIntelCenterPart` |
| `FortLargeRadar` | SC-3 Aerial Interceptor Array | Bunkers | Bunker | `BPFortLargeRadar` |
| `FortLargeRadarPart` | Aircraft Radar Parts | Bunkers | Shippables | `BPFortLargeRadarPart` |
| `FortLRArtilleryPart` | Storm Cannon Parts | Bunkers | Shippables | `BPFortLRArtilleryPart` |
| `FortRampT1` | Bunker Ramp (Tier 1) | Bunkers | Bunker | `BPFortRampT1` |
| `FortRampT2` | Bunker Ramp (Tier 2) | Bunkers | Bunker | `BPFortRampT2` |
| `FortRampT3` | Bunker Ramp (Tier 3) | Bunkers | Bunker | `BPFortRampT3` |
| `FortStructurePart` | Structure Parts | Bunkers | Shippables | `BPFortStructurePart` |
| `FortT1` | Bunker (Tier 1) | Bunkers | Bunker | `BPFortT1` |
| `FortT2` | Bunker (Tier 2) | Bunkers | Bunker | `BPFortT2` |
| `FortT2Fill` | Fill In | Bunkers | Bunker | `BPFortT2Fill` |
| `FortT3` | Bunker (Tier 3) | Bunkers | Bunker | `BPFortT3` |
| `FortWeatherStationPart` | Weather Station Parts | Bunkers | Shippables | `BPFortWeatherStationPart` |
| `ForwardBase1` | Encampment | Structures |  | `BPForwardBase1` |
| `Foundation011x2T1` | Foundation (1x2) | Foundations | Foundation | `BPFoundation011x2T1` |
| `Foundation011x2T3` | Concrete Foundation (1x2) | Foundations | Foundation | `BPFoundation011x2T3` |
| `Foundation012x2T1` | Foundation (2x2) | Foundations | Foundation | `BPFoundation012x2T1` |
| `Foundation012x2T3` | Concrete Foundation (2x2) | Foundations | Foundation | `BPFoundation012x2T3` |
| `Foundation01T1` | Foundation (1x1) | Foundations | Foundation | `BPFoundation01T1` |
| `Foundation01T3` | Concrete Foundation (1x1) | Foundations | Foundation | `BPFoundation01T3` |
| `Foundation02T1` | Foundation Corner (1x1) | Foundations | Foundation | `BPFoundation02T1` |
| `Foundation02T3` | Concrete Foundation Corner (1x1) | Foundations | Foundation | `BPFoundation02T3` |
| `Foxhole` | Foxhole | Structures | Bunker | `BPFoxhole` |
| `FoxholeFill` | Fill In | Structures | Bunker | `BPFoxholeFill` |
| `GarrisonBarn1` | Garrisoned House | Structures |  | `BPGarrisonBarn` |
| `GarrisonBarn2` | Garrisoned House | Structures |  | `BPGarrisonBarn2` |
| `GarrisonFishHut1` | Garrisoned House | Structures |  | `BPGarrisonFishHut01` |
| `GarrisonFishHut2` | Garrisoned House | Structures |  | `BPGarrisonHouseFishHut2` |
| `GarrisonStation` | Safe House | Structures |  | `TownWLargeGS1` |
| `GarrisonStation2` | Safe House | Structures |  | `UniqueWWarehouseG2` |
| `GateT1` | Gate (Tier 1) | Structures | Defense | `BPGateT1` |
| `GateT2` | Gate (Tier 2) | Structures | Defense | `BPGateT2` |
| `GateT3` | Gate (Tier 3) | Structures | Defense | `BPGateT3` |
| `Hospital` | Hospital | Structures |  | `BPHospital` |
| `InfantryMineProxy` | TBD | Structures | Defense | `BPInfantryMineProxy` |
| `IntelCenter` | Intelligence Center | Structures | Bunker | `BPIntelCenter` |
| `ISGPillbox` | Infantry Support Gun Pillbox | Structures | Defense | `BPISGPillbox` |
| `ItemStash` | Soldier's Backpack | Structures |  | `BPItemStash` |
| `Keep` | Keep | Structures |  | `BPKeep` |
| `LandingDock` | Dock | Structures |  | `BPLandingDock` |
| `LiquidContainer` | Liquid Container | Facilities | Shippables | `BPLiquidContainer` |
| `LRArtillery` | Storm Cannon | Structures | Bunker | `BPLRArtillery` |
| `MagicBox` | Magic Box | Structures |  | `BPMagicBox` |
| `MaintenanceTunnel` | Maintenance Tunnel | Structures |  | `BPMaintenanceTunnel` |
| `MassProduction` | Mass Production Factory | Structures |  | `BPMassProduction` |
| `MaterialPlatform` | Material Pallet | Structures | Shippables | `BPMaterialPlatform` |
| `MedicalRoomT1` | Medical Room (Tier 1) | Bunkers | Bunker | `BPMedicalRoomT1` |
| `MedicalRoomT2` | Medical Room (Tier 2) | Bunkers | Bunker | `BPMedicalRoomT2` |
| `MedicalRoomT3` | Medical Room (Tier 3) | Bunkers | Bunker | `BPMedicalRoomT3` |
| `MGAIT1` | Machine Gun Garrison (Tier 1) | Bunkers | Bunker | `BPMGAIT1` |
| `MGAIT2` | Machine Gun Garrison (Tier 2) | Bunkers | Bunker | `BPMGAIT2` |
| `MGAIT3` | Machine Gun Garrison (Tier 3) | Bunkers | Bunker | `BPMGAIT3` |
| `MGPillbox` | Machine Gun Pillbox | Structures | Defense | `BPMGPillbox` |
| `ObservationBunkerT1` | Observation Bunker (Tier 1) | Bunkers | Bunker | `BPObservationBunkerT1` |
| `ObservationBunkerT2` | Observation Bunker (Tier 2) | Bunkers | Bunker | `BPObservationBunkerT2` |
| `ObservationBunkerT3` | Observation Bunker (Tier 3) | Bunkers | Bunker | `BPObservationBunkerT3` |
| `ObservationTower` | Observation Tower | Structures |  | `BPObservationTower` |
| `PowerBox` | Power Switch | Connections | Power | `BPPowerBox` |
| `PowerPole` | Power Pole | Connections | Power | `BPPowerPole` |
| `Refinery` | Refinery | Structures |  | `BPRefinery` |
| `ResourceBox` | Resource Box | Structures |  | `BPResourceBox` |
| `ResourceContainer` | Resource Container | Structures | Shippables | `BPResourceContainer` |
| `RifleAIT1` | Rifle Garrison (Tier 1) | Bunkers | Bunker | `BPRifleAIT1` |
| `RifleAIT2` | Rifle Garrison (Tier 2) | Bunkers | Bunker | `BPRifleAIT2` |
| `RifleAIT3` | Rifle Garrison (Tier 3) | Bunkers | Bunker | `BPRifleAIT3` |
| `RiflePillbox` | Rifle Pillbox | Structures | Defense | `BPRiflePillbox` |
| `RocketPartBottom` | A0E-9 Rocket Booster | Structures | Shippables | `BPRocketPartBottom` |
| `RocketPartCenter` | A0E-9 Rocket Body | Structures | Shippables | `BPRocketPartCenter` |
| `RocketPartTop` | A0E-9 Rocket Warhead | Structures | Shippables | `BPRocketPartTop` |
| `RocketSite` | A0E-9 Rocket Platform | Structures | Facility | `BPRocketSite` |
| `RockLarge` | Large Rock | Structures |  | `BPRockLarge` |
| `RVT1Room` | Abandoned Armoury | Structures |  | `BPRVT1Room` |
| `RVT2Room` | Abandoned Armoury | Structures |  | `BPRVT2Room` |
| `RVWallT1` | Wall (Tier 1) | Structures |  | `BPRVWallT1` |
| `RVWallT2` | Wall (Tier 2) | Structures |  | `BPRVWallT2` |
| `RVWallT3` | Wall (Tier 3) | Structures |  | `BPRVWallT3` |
| `ScrapMine` | Salvage Mine | Structures |  | `BPScrapMine` |
| `Seaport` | Seaport | Structures |  | `BPSeaport` |
| `ShipPart1` | Naval Hull Segments | Structures | Shippables | `BPShipPart1` |
| `ShipPart2` | Naval Shell Plating | Structures | Shippables | `BPShipPart2` |
| `ShipPart3` | Naval Turbine Components | Structures | Shippables | `BPShipPart3` |
| `ShippingContainer` | Shipping Container | Structures | Shippables | `BPShippingContainer` |
| `Shipyard` | Shipyard | Structures |  | `BPShipyard` |
| `SignPost` | Signpost | Structures |  | `BPSignPost` |
| `StaticCrane` | Stationary Crane | Structures |  | `BPStaticCrane` |
| `StorageBox` | Storage Box | Structures |  | `BPStorageBox` |
| `StorageFacility` | Storage Depot | Structures |  | `BPStorageFacility` |
| `StructureCrate` | Structure Crate | Structures |  | `BPStructureCrate` |
| `StructureItemStash` | Structure Storage | Structures |  | `BPStructureItemStash` |
| `SulfurMine` | Sulfur Mine | Structures |  | `BPSulfurMine` |
| `TankMineProxy` | Abisme AT-99 | Structures | Defense | `BPTankMineProxy` |
| `TankStop` | Tank Trap | Structures | Defense | `BPTankStop` |
| `TownBase1` | Town Base | Structures |  | `BPTownBase1` |
| `TownBase2` | Town Base | Structures |  | `BPTownBase2` |
| `TownBase3` | Town Base | Structures |  | `BPTownBase3` |
| `TownCLargeGarrisonGS1` | Safe House | Structures |  | `TownCLargeGarrisonGS1` |
| `TownCMedGarrisonG1` | Garrisoned House | Structures |  | `TownCMedGarrisonG1` |
| `TownCMedGarrisonG2` | Garrisoned House | Structures |  | `TownCMedGarrisonG2` |
| `TownCSmallG1` | Garrisoned House | Structures |  | `TownCSmallG1` |
| `TownCSmallG2` | Garrisoned House | Structures |  | `TownCSmallG2` |
| `TownWExtraSmallG1` | Garrisoned House | Structures |  | `TownWExtraSmallG1` |
| `TownWLargeG2` | Garrisoned House | Structures |  | `TownWLargeG2` |
| `TownWMedAttachedG1` | Garrisoned House | Structures |  | `TownWMedAttachedG1` |
| `TownWMedAttachedG2` | Garrisoned House | Structures |  | `TownWMedAttachedG2` |
| `TownWMedG1` | Garrisoned House | Structures |  | `TownWMedG1` |
| `TownWSmall1` | Emplacement House | Structures |  | `TownWSmall1` |
| `TrainBridgeA` | Drawbridge | Structures |  | `BPTrainBridgeA` |
| `TrainBridgeC` | Drawbridge | Structures |  | `BPTrainBridgeC` |
| `TrenchEmpFill` | Fill In | Bunkers | Bunker | `BPTrenchEmpFill` |
| `TrenchEmpT1` | Trench Emplacement (Tier 1) | Bunkers | Bunker | `BPTrenchEmpT1` |
| `TrenchEmpT2` | Trench Emplacement (Tier 2) | Bunkers | Bunker | `BPTrenchEmpT2` |
| `TrenchEmpT2Fill` | Fill In | Bunkers | Bunker | `BPTrenchEmpT2Fill` |
| `TrenchEmpT3` | Trench Emplacement (Tier 3) | Bunkers | Bunker | `BPTrenchEmpT3` |
| `TrenchFill` | Fill In | Bunkers | Bunker | `BPTrenchFill` |
| `TrenchIntFill` | Fill In | Bunkers | Bunker | `BPTrenchIntFill` |
| `TrenchIntT1` | Trench Intersection (Tier 1) | Bunkers | Bunker | `BPTrenchIntT1` |
| `TrenchIntT2` | Trench Intersection (Tier 2) | Bunkers | Bunker | `BPTrenchIntT2` |
| `TrenchIntT2Fill` | Fill In | Bunkers | Bunker | `BPTrenchIntT2Fill` |
| `TrenchIntT3` | Trench Intersection (Tier 3) | Bunkers | Bunker | `BPTrenchIntT3` |
| `TrenchT1` | Trench (Tier 1) | Bunkers | Bunker | `BPTrenchT1` |
| `TrenchT2` | Trench (Tier 2) | Bunkers | Bunker | `BPTrenchT2` |
| `TrenchT2Fill` | Fill In | Bunkers | Bunker | `BPTrenchT2Fill` |
| `TrenchT3` | Trench (Tier 3) | Bunkers | Bunker | `BPTrenchT3` |
| `UniqueCChurchG1` | Garrisoned House | Structures |  | `UniqueCChurchG1` |
| `UniqueWBellTowerG1` | Garrisoned House | Structures |  | `UniqueWBellTowerG1` |
| `UniqueWChurchG1` | Garrisoned House | Structures |  | `UniqueWChurchG1` |
| `UniqueWCoalPlantG1` | Garrisoned House | Structures |  | `UniqueWCoalPlantG1` |
| `UniqueWPubG1` | Garrisoned House | Structures |  | `UniqueWPubG1` |
| `UniqueWTrainStationG1` | Garrisoned House | Structures |  | `UniqueWTrainStationG1` |
| `UniqueWWarehouseG1` | Garrisoned House | Structures |  | `UniqueWWarehouseG1` |
| `UniqueWWarehouseG4` | Garrisoned House | Structures |  | `UniqueWWarehouseG4` |
| `UniqueWWaterMillG1` | Garrisoned House | Structures |  | `UniqueWWaterMillG1` |
| `UniqueWWindMillG1` | House | Structures |  | `UniqueWWindMillG1` |
| `VehicleCrate` | Vehicle Crate | Structures |  | `BPVehicleCrate` |
| `VehicleFactory` | Garage | Structures |  | `BPVehicleFactory` |
| `VehicleItemStash` | Vehicle Storage | Structures |  | `BPVehicleItemStash` |
| `VillageWLargeG1` | Garrisoned House | Structures |  | `VillageWLargeG1` |
| `VillageWLargeG2` | Garrisoned House | Structures |  | `VillageWLargeG2` |
| `VillageWMedAttachedG1` | Garrisoned House | Structures |  | `VillageWMedAttachedG1` |
| `VillageWMedAttachedG2` | Garrisoned House | Structures |  | `VillageWMedAttachedG2` |
| `VillageWSmallG1` | Garrisoned House | Structures |  | `VillageWSmallG1` |
| `WatchTower` | Watch Tower | Structures | Defense | `BPWatchTower` |
| `WeaponRack` | Weapon Rack | Structures |  | `BPWeaponRack` |
| `WeatherStation` | Weather Station | Structures | Bunker | `BPWeatherStation` |

## Additional raw exports — not confirmed build-request values

These **236 additional code names** occur on class defaults in the raw assembly exports but are absent from the primary structure catalog. They include destroyed/breached variants, build sites, pickups and other internal objects. Their presence here does **not** establish that `ServerBuildStructure` accepts them.

| Raw CodeName | Exported asset(s) |
| --- | --- |
| `AircraftDepotDestroyed` | `BPAircraftDepotDestroyed` |
| `AircraftFactoryDestroyed` | `BPAircraftFactoryDestroyed` |
| `AircraftRunwayDestroyed` | `BPAircraftRunwayDestroyed` |
| `ArtilleryAIT1Breached` | `BPArtilleryAIT1Breached` |
| `ArtilleryAIT1Destroyed` | `BPArtilleryAIT1Destroyed` |
| `ArtilleryAIT2Breached` | `BPArtilleryAIT2Breached` |
| `ArtilleryAIT2Destroyed` | `BPArtilleryAIT2Destroyed` |
| `ArtilleryAIT3Breached` | `BPArtilleryAIT3Breached` |
| `ArtilleryAIT3Destroyed` | `BPArtilleryAIT3Destroyed` |
| `ATGunAIT1Breached` | `BPATGunAIT1Breached` |
| `ATGunAIT1Destroyed` | `BPATGunAIT1Destroyed` |
| `ATGunAIT2Breached` | `BPATGunAIT2Breached` |
| `ATGunAIT2Destroyed` | `BPATGunAIT2Destroyed` |
| `ATGunAIT3Breached` | `BPATGunAIT3Breached` |
| `ATGunAIT3Destroyed` | `BPATGunAIT3Destroyed` |
| `BannerTC` | `BPBannerTCPickup` |
| `BannerTW` | `BPBannerTWPickup` |
| `BarbedWireSpline` | `BPBarbedWireSpline` |
| `BarbedWireWallSpline` | `BPBarbedWireWallSpline` |
| `ComponentMine` | `BPComponentMine` |
| `ConcreteBridgeBuildSite` | `BPConcreteBridgeBuildSite` |
| `ConcreteBridgeBuildSiteNoBlocker` | `BPConcreteBridgeBuildSiteNoBlocker` |
| `Construction` | `BPConstructionVehicleProxy` |
| `ConstructionYardBuildSite` | `BPConstructionYardBuildSite` |
| `Crane` | `BPCraneVehicleProxy` |
| `CraneRailTrackSpline` | `BPCraneRailTrackSpline` |
| `DestroyedBarn` | `BPDestroyedBarn` |
| `DestroyedBarn2` | `BPDestroyedBarn2` |
| `DestroyedBorderBase` | `BPDestroyedBorderBase` |
| `DestroyedCoastalGun` | `BPDestroyedCoastalGun` |
| `DestroyedComponentMine` | `BPDestroyedComponentMine` |
| `DestroyedConcreteBridge` | `BPDestroyedConcreteBridge` |
| `DestroyedConcreteBridgeNoBlocker` | `BPDestroyedConcreteBridgeNoBlocker` |
| `DestroyedConstructionYard` | `BPDestroyedConstructionYard` |
| `DestroyedDrawbridgeA` | `BPDestroyedDrawbridgeA` |
| `DestroyedDrawbridgeB` | `BPDestroyedDrawbridgeB` |
| `DestroyedDrawbridgeC` | `BPDestroyedDrawbridgeC` |
| `DestroyedEngineeringCenter` | `BPDestroyedEngineeringCenter` |
| `DestroyedFacilityMineOilRig` | `BPDestroyedFacilityMineOilRig` |
| `DestroyedFactory` | `BPDestroyedFactory` |
| `DestroyedFortForwardBaseT1` | `BPDestroyedFortForwardBaseT1` |
| `DestroyedFortForwardBaseT2` | `BPDestroyedFortForwardBaseT2` |
| `DestroyedFortForwardBaseT3` | `BPDestroyedFortForwardBaseT3` |
| `DestroyedForwardBase1` | `BPDestroyedForwardBase1` |
| `DestroyedGarage` | `BPDestroyedGarage` |
| `DestroyedGarrisonFishHut` | `BPDestroyedGarrisonFishHut` |
| `DestroyedGarrisonFishHut2` | `BPDestroyedGarrisonFishHut2` |
| `DestroyedGarrisonOutHouse` | `BPDestroyedGarrisonOutHouse` |
| `DestroyedHospital` | `BPDestroyedHospital` |
| `DestroyedKeep` | `BPDestroyedKeep` |
| `DestroyedLandingDock` | `BPDestroyedLandingDock` |
| `DestroyedMassProduction` | `BPDestroyedMassProduction` |
| `DestroyedObservationTower` | `BPDestroyedObservationTower` |
| `DestroyedRefinery` | `BPDestroyedRefinery` |
| `DestroyedRelicBase1` | `BPDestroyedRelicBase1` |
| `DestroyedRelicBase2` | `BPDestroyedRelicBase2` |
| `DestroyedRelicBase3` | `BPDestroyedRelicBase3` |
| `DestroyedRVWallT1` | `BPDestroyedRVWallT1` |
| `DestroyedRVWallT2` | `BPDestroyedRVWallT2` |
| `DestroyedRVWallT3` | `BPDestroyedRVWallT3` |
| `DestroyedSafeHouse` | `BPDestroyedSafeHouse` |
| `DestroyedScrapMine` | `BPDestroyedScrapMine` |
| `DestroyedSeaport` | `BPDestroyedSeaport` |
| `DestroyedShipyard` | `BPDestroyedShipyard` |
| `DestroyedStaticCrane` | `BPDestroyedStaticCrane` |
| `DestroyedStorageFacility` | `BPDestroyedStorageFacility` |
| `DestroyedSulfurMine` | `BPDestroyedSulfurMine` |
| `DestroyedTownBase1` | `BPDestroyedTownBase1` |
| `DestroyedTownBase2` | `BPDestroyedTownBase2` |
| `DestroyedTownBase3` | `BPDestroyedTownBase3` |
| `DestroyedTrainBridgeA` | `BPDestroyedTrainBridgeA` |
| `DestroyedTrainBridgeC` | `BPDestroyedTrainBridgeC` |
| `DestroyedVehicleFactory` | `BPDestroyedVehicleFactory` |
| `DrawbridgeABuildSite` | `BPDrawbridgeABuildSite` |
| `DrawbridgeBBuildSite` | `BPDrawbridgeBBuildSite` |
| `DrawbridgeCBuildSite` | `BPDrawbridgeCBuildSite` |
| `FacilityCatwalkBridge` | `BPFacilityCatwalkBridge` |
| `FacilityFactoryAircraftDestroyed` | `BPFacilityFactoryAircraftDestroyed` |
| `FacilityFactoryAmmoDestroyed` | `BPFacilityFactoryAmmoDestroyed` |
| `FacilityFactorySmallArmsDestroyed` | `BPFacilityFactorySmallArmsDestroyed` |
| `FacilityMineOilDestroyed` | `BPFacilityMineOilDestroyed` |
| `FacilityMineResource1Destroyed` | `BPFacilityMineResource1Destroyed` |
| `FacilityMineResource2Destroyed` | `BPFacilityMineResource2Destroyed` |
| `FacilityMineResource3Destroyed` | `BPFacilityMineResource3Destroyed` |
| `FacilityMineResource4Destroyed` | `BPFacilityMineResource4Destroyed` |
| `FacilityMineWaterDestroyed` | `BPFacilityMineWaterDestroyed` |
| `FacilityModificationCenterDestroyed` | `BPFacilityModificationCenterDestroyed` |
| `FacilityPipe` | `BPFacilityPipe` |
| `FacilityPipeOverhead` | `BPFacilityPipeOverhead` |
| `FacilityPipeUnderground` | `BPFacilityPipeUnderground` |
| `FacilityPowerDieselDestroyed` | `BPFacilityPowerDieselDestroyed` |
| `FacilityPowerOilDestroyed` | `BPFacilityPowerOilDestroyed` |
| `FacilityRefinery1Destroyed` | `BPFacilityRefinery1Destroyed` |
| `FacilityRefinery2Destroyed` | `BPFacilityRefinery2Destroyed` |
| `FacilityRefineryCoalDestroyed` | `BPFacilityRefineryCoalDestroyed` |
| `FacilityRefineryOilDestroyed` | `BPFacilityRefineryOilDestroyed` |
| `FacilityRoad` | `BPFacilityRoad` |
| `FacilitySiloOilDestroyed` | `BPFacilitySiloOilDestroyed` |
| `FacilityTransferCrateDestroyed` | `BPFacilityTransferCrateDestroyed` |
| `FacilityTransferLiquidDestroyed` | `BPFacilityTransferLiquidDestroyed` |
| `FacilityTransferMaterialDestroyed` | `BPFacilityTransferMaterialDestroyed` |
| `FacilityTransferResourceDestroyed` | `BPFacilityTransferResourceDestroyed` |
| `FacilityVehicleFactory1Destroyed` | `BPFacilityVehicleFactory1Destroyed` |
| `FacilityVehicleFactory2Destroyed` | `BPFacilityVehicleFactory2Destroyed` |
| `FacilityVehicleFactory3Destroyed` | `BPFacilityVehicleFactory3Destroyed` |
| `FactoryBuildSite` | `BPFactoryBuildSite` |
| `FieldBridge` | `BPFieldBridge` |
| `FieldPier` | `BPFieldPier` |
| `FirePitLore` | `BPFirePitLore` |
| `FortCornerBreachedT3` | `BPFortCornerBreachedT3` |
| `FortCornerDestroyedT1` | `BPFortCornerDestroyedT1` |
| `FortCornerDestroyedT2` | `BPFortCornerDestroyedT2` |
| `FortCornerDestroyedT3` | `BPFortCornerDestroyedT3` |
| `FortDestroyedT1` | `BPFortDestroyedT1` |
| `FortDestroyedT2` | `BPFortDestroyedT2` |
| `FortDestroyedT3` | `BPFortDestroyedT3` |
| `FortLargeRadarDestroyed` | `BPFortLargeRadarDestroyed` |
| `ForwardBase1BuildSite` | `BPForwardBase1BuildSite` |
| `GarrisonStation1` | `TownWLargeG1` |
| `HomeRegionBase` | `BPHomeRegionBase` |
| `InfantryMineSpline` | `BPInfantryMineSpline` |
| `KeepBuildSite` | `BPKeepBuildSite` |
| `LandingDockBuildSite` | `BPLandingDockBuildSite` |
| `LargeCrane` | `BPLargeCraneVehicleProxy` |
| `LRArtilleryDestroyed` | `BPLRArtilleryDestroyed` |
| `MGAIT1Breached` | `BPMGAIT1Breached` |
| `MGAIT1Destroyed` | `BPMGAIT1Destroyed` |
| `MGAIT2Breached` | `BPMGAIT2Breached` |
| `MGAIT2Destroyed` | `BPMGAIT2Destroyed` |
| `MGAIT3Breached` | `BPMGAIT3Breached` |
| `MGAIT3Destroyed` | `BPMGAIT3Destroyed` |
| `MineSpline` | `BPMineSpline` |
| `Motorboat` | `BPMotorboatVehicleProxy` |
| `NoVisRailTrackSpline` | `BPNoVisRailTrackSpline` |
| `ObservationBunkerT1Breached` | `BPObservationBunkerT1Breached` |
| `ObservationBunkerT1Destroyed` | `BPObservationBunkerT1Destroyed` |
| `ObservationBunkerT2Breached` | `BPObservationBunkerT2Breached` |
| `ObservationBunkerT2Destroyed` | `BPObservationBunkerT2Destroyed` |
| `ObservationBunkerT3Breached` | `BPObservationBunkerT3Breached` |
| `ObservationBunkerT3Destroyed` | `BPObservationBunkerT3Destroyed` |
| `PowerLine` | `BPPowerLine` |
| `PreplacedRailTrackSplineBiarc` | `BPPreplacedRailTrackSplineBiarc` |
| `PreplacedRailTrackSplineFoundation` | `BPPreplacedRailTrackSplineFoundation` |
| `RailTrackSpline` | `BPRailTrackSpline` |
| `RailTrackSplineBiarc` | `BPRailTrackSplineBiarc` |
| `RailTrackSplineFoundation` | `BPRailTrackSplineFoundation` |
| `RefineryBuildSite` | `BPRefineryBuildSite` |
| `RelicBase1` | `BPRelicBase1` |
| `RelicBase1BuildSite` | `BPRelicBase1BuildSite` |
| `RelicBase2` | `BPRelicBase2` |
| `RelicBase2BuildSite` | `BPRelicBase2BuildSite` |
| `RelicBase3` | `BPRelicBase3` |
| `RelicBase3BuildSite` | `BPRelicBase3BuildSite` |
| `RifleAIT1Breached` | `BPRifleAIT1Breached` |
| `RifleAIT1Destroyed` | `BPRifleAIT1Destroyed` |
| `RifleAIT2Breached` | `BPRifleAIT2Breached` |
| `RifleAIT2Destroyed` | `BPRifleAIT2Destroyed` |
| `RifleAIT3Breached` | `BPRifleAIT3Breached` |
| `RifleAIT3Destroyed` | `BPRifleAIT3Destroyed` |
| `Rocket` | `BPRocket` |
| `RocketGroundZero` | `BPRocketGroundZero` |
| `RocketSiteDestroyed` | `BPRocketSiteDestroyed` |
| `RocketTarget` | `BPRocketTarget` |
| `SandbagFullSpline` | `BPSandbagFullSpline` |
| `SandbagHalfSpline` | `BPSandbagHalfSpline` |
| `SeaportBuildSite` | `BPSeaportBuildSite` |
| `Shippable` | `BPShippable` |
| `ShipyardBuildSite` | `BPShipyardBuildSite` |
| `SignPostBuildSite` | `BPSignPostBuildSite` |
| `SmallRailTrackSpline` | `BPSmallRailTrackSpline` |
| `SmallRailTrackSplineBiarc` | `BPSmallRailTrackSplineBiarc` |
| `SmallRailTrackSplineFoundation` | `BPSmallRailTrackSplineFoundation` |
| `StorageFacilityBuildSite` | `BPStorageFacilityBuildSite` |
| `SurfaceWaterMineSpline` | `BPSurfaceWaterMineSpline` |
| `TankMineSpline` | `BPTankMineSpline` |
| `TankStopSplineT3` | `BPTankStopSplineT3` |
| `TownCLargeGarrisonGS1BuildSite` | `TownCLargeGarrisonGS1BuildSite` |
| `TownCLargeGarrisonGS1Destroyed` | `TownCLargeGarrisonGS1Destroyed` |
| `TownCMedGarrisonG1Destroyed` | `TownCMedGarrisonG1Destroyed` |
| `TownCMedGarrisonG2Destroyed` | `TownCMedGarrisonG2Destroyed` |
| `TownCSmallG1Destroyed` | `TownCSmallG1Destroyed` |
| `TownCSmallG2Destroyed` | `TownCSmallG2Destroyed` |
| `TownWExtraSmallG1Destroyed` | `TownWExtraSmallG1Destroyed` |
| `TownWLargeG1BuildSite` | `TownWLargeG1BuildSite` |
| `TownWLargeG1Destroyed` | `TownWLargeG1Destroyed` |
| `TownWLargeG2Destroyed` | `TownWLargeG2Destroyed` |
| `TownWLargeGS1BuildSite` | `TownWLargeGS1BuildSite` |
| `TownWLargeGS1Destroyed` | `TownWLargeGS1Destroyed` |
| `TownWMedAttachedG1Destroyed` | `TownWMedAttachedG1Destroyed` |
| `TownWMedAttachedG2Destroyed` | `TownWMedAttachedG2Destroyed` |
| `TownWMedG1Destroyed` | `TownWMedG1Destroyed` |
| `TownWSmall1Destroyed` | `TownWSmall1Destroyed` |
| `TrainBridgeABuildSite` | `BPTrainBridgeABuildSite` |
| `TrainBridgeCBuildSite` | `BPTrainBridgeCBuildSite` |
| `TrenchBuildSite` | `BPTrenchBuildSite` |
| `TrenchConnectorBuildSite` | `BPTrenchConnectorBuildSite` |
| `TrenchConnectorDestroyedT1` | `BPTrenchConnectorDestroyedT1` |
| `TrenchConnectorDestroyedT2` | `BPTrenchConnectorDestroyedT2` |
| `TrenchConnectorDestroyedT3` | `BPTrenchConnectorDestroyedT3` |
| `TrenchConnectorFill` | `BPTrenchConnectorFill` |
| `TrenchConnectorT1` | `BPTrenchConnectorT1` |
| `TrenchConnectorT2` | `BPTrenchConnectorT2` |
| `TrenchConnectorT2Fill` | `BPTrenchConnectorT2Fill` |
| `TrenchConnectorT3` | `BPTrenchConnectorT3` |
| `TrenchDestroyedT1` | `BPTrenchDestroyedT1` |
| `TrenchDestroyedT2` | `BPTrenchDestroyedT2` |
| `TrenchDestroyedT3` | `BPTrenchDestroyedT3` |
| `TrenchEmpBuildSite` | `BPTrenchEmpBuildSite` |
| `TrenchEmpDestroyedT1` | `BPTrenchEmpDestroyedT1` |
| `TrenchEmpDestroyedT2` | `BPTrenchEmpDestroyedT2` |
| `TrenchEmpDestroyedT3` | `BPTrenchEmpDestroyedT3` |
| `TrenchIntBuildSite` | `BPTrenchIntBuildSite` |
| `TrenchIntDestroyedT1` | `BPTrenchIntDestroyedT1` |
| `TrenchIntDestroyedT2` | `BPTrenchIntDestroyedT2` |
| `TrenchIntDestroyedT3` | `BPTrenchIntDestroyedT3` |
| `UniqueWBellTowerG1Destroyed` | `UniqueWBellTowerG1Destroyed` |
| `UniqueWChurchG1Destroyed` | `UniqueCChurchG1Destroyed`, `UniqueWChurchG1Destroyed` |
| `UniqueWCoalPlantG1Destroyed` | `UniqueWCoalPlantG1Destroyed` |
| `UniqueWPubG1Destroyed` | `UniqueWPubG1Destroyed` |
| `UniqueWTrainStationG1Destroyed` | `UniqueWTrainStationG1Destroyed` |
| `UniqueWWarehouseG1Destroyed` | `UniqueWWarehouseG1Destroyed` |
| `UniqueWWarehouseG2BuildSite` | `UniqueWWarehouseG2BuildSite` |
| `UniqueWWarehouseG2Destroyed` | `UniqueWWarehouseG2Destroyed` |
| `UniqueWWarehouseG4Destroyed` | `UniqueWWarehouseG4Destroyed` |
| `UniqueWWaterMillG1Destroyed` | `UniqueWWaterMillG1Destroyed` |
| `UniqueWWindMillG1Destroyed` | `UniqueWWindMillG1Destroyed` |
| `VehicleFactoryBuildSite` | `BPVehicleFactoryBuildSite` |
| `VillageWLargeG1Destroyed` | `VillageWLargeG1Destroyed` |
| `VillageWLargeG2Destroyed` | `VillageWLargeG2Destroyed` |
| `VillageWMedAttachedG1Destroyed` | `VillageWMedAttachedG1Destroyed` |
| `VillageWMedAttachedG2Destroyed` | `VillageWMedAttachedG2Destroyed` |
| `VillageWSmallG1Destroyed` | `VillageWSmallG1Destroyed` |
| `WallSplineT1` | `BPWallSplineT1` |
| `WallSplineT2` | `BPWallSplineT2` |
| `WallSplineT3` | `BPWallSplineT3` |
| `WaterMineSpline` | `BPWaterMineSpline` |
