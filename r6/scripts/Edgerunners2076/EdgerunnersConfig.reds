module Edgerunners2076

// Pure static default configuration for the Edgerunners 2076 parallel-timeline mod.
// No mutable static state is stored here; runtime toggles (such as ally friendly fire)
// are persisted exclusively via QuestsSystem facts managed by EdgerunnersStateSystem.
public abstract class EdgerunnersConfig {

  // ---------------------------------------------------------------------------
  // Timers & Countdown Windows
  // ---------------------------------------------------------------------------

  // Badlands extraction race duration after clearing the MaxTac drop (02:00).
  public static func BadlandsExtractionSeconds() -> Int32 {
    return 120;
  }

  // Heartbeat interval (in seconds) for REDscript-owned countdown clocks.
  public static func CountdownTickSeconds() -> Float {
    return 1.0;
  }

  // Intentionally true so Sandevistan time dilation aids the 2-minute Badlands gamble.
  public static func ExtractionAffectedByTimeDilation() -> Bool {
    return true;
  }

  // Panam and Mitch downed/bleed-out rescue window bounds (seconds).
  public static func AllyBleedoutMinSeconds() -> Float {
    return 12.0;
  }

  public static func AllyBleedoutMaxSeconds() -> Float {
    return 18.0;
  }

  public static func AllyBleedoutDefaultSeconds() -> Float {
    return 15.0;
  }

  // Corpo Plaza AV crash triage decision window (Save David First vs Save Rogue First).
  public static func CorpoPlazaTriageSeconds() -> Int32 {
    return 10;
  }

  // Johnny rage Relic seizure weapon-lock duration when Rogue dies at Corpo Plaza.
  public static func RelicSeizureLockoutSeconds() -> Float {
    return 8.0;
  }

  // Pre-Corpo-Plaza David survival drain duration (8 minutes: 60% -> 0%).
  public static func DavidCountdownSeconds() -> Int32 {
    return 480;
  }

  public static func DavidCountdownStartPercent() -> Float {
    return 60.0;
  }

  // Pre-Gas-Station Kiwi survival drain duration (4 minutes: 60% -> 0%).
  public static func KiwiCountdownSeconds() -> Int32 {
    return 240;
  }

  public static func KiwiCountdownStartPercent() -> Float {
    return 60.0;
  }

  // Delay (seconds) before Faraday sends his blackmail SMS after Badlands arrival.
  public static func FaradaySmsDelaySeconds() -> Int32 {
    return 30;
  }

  // Afterlife Kiwi shard inspection INT requirement (lowered from 15 -> 9).
  public static func KiwiInspectIntRequired() -> Int32 {
    return 9;
  }

  // Post-test wait duration (3 in-game hours) and Panam-to-Kiwi real-time separation (10s).
  public static func PostTestDelayHours() -> Int32 {
    return 3;
  }

  public static func PostTestPanamToKiwiDelaySec() -> Float {
    return 10.0;
  }

  // Delay (seconds) after Ozob drops his massive sandwich before Arasaka Wave 1 spawns.
  public static func SunsetMotelWave1DelayAfterSandwichSec() -> Float {
    return 5.0;
  }

  // ---------------------------------------------------------------------------
  // Spatial & Quest-Anchor Constants
  // ---------------------------------------------------------------------------

  // Kiroshi scanner highlight radius (meters) for the unmarked Badlands loot container.
  public static func BadlandsContainerScanRadius() -> Float {
    return 18.0;
  }

  // Display distance (km) for the dormant Badlands ghost-ping waypoint when V exits
  // without looting the Cyberskeleton Limiter Override and tries to stabilize David.
  public static func BadlandsGhostPingDistanceKm() -> Float {
    return 5.0;
  }

  // Sunset Motel (NorthBadlands) courtyard spawn facing ENE toward open lot & highway.
  public static func BadlandsSpawnPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = 1628.26;
    pos.Y = -775.43;
    pos.Z = 49.98;
    pos.W = 1.0;
    return pos;
  }

  public static func BadlandsSpawnYaw() -> Float {
    return -53.0;
  }

  // Sunset Motel Ozob hangout spot beside Panam & Mitch + ArchiveXL sandwich rig NodeRef.
  public static func SunsetMotelOzobPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = 1635.0;
    pos.Y = -775.5;
    pos.Z = 49.98;
    pos.W = 1.0;
    return pos;
  }

  public static func SunsetMotelSandwichNodeRef() -> String {
    return "$/03_night_city/c_badlands/sunset_motel/#edgerunners_ozob_sandwich";
  }

  public static func SunsetMotelOzobEatWorkspotNodeRef() -> String {
    return "$/03_night_city/c_badlands/sunset_motel/#edgerunners_ozob_eat_ws";
  }

  public static func SunsetMotelOzobWallPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = 1648.0;
    pos.Y = -789.6;
    pos.Z = 49.84;
    pos.W = 1.0;
    return pos;
  }

  public static func OzobApartmentSandwichNodeRef(aptIdx: Int32) -> String {
    if aptIdx == 0 { return "$/03_night_city/c_watson/little_china/#edgerunners_ozob_sandwich_apt_0"; }
    if aptIdx == 1 { return "$/03_night_city/c_city_center/corpo_plaza/#edgerunners_ozob_sandwich_apt_1"; }
    if aptIdx == 2 { return "$/03_night_city/c_heywood/gle/#edgerunners_ozob_sandwich_apt_2"; }
    if aptIdx == 3 { return "$/03_night_city/c_watson/nid/#edgerunners_ozob_sandwich_apt_3"; }
    return "$/03_night_city/c_westbrook/jpn/#edgerunners_ozob_sandwich_apt_4";
  }

  // Verified Steve post-q204 stairs spot (#q204_ws_dad_outside_building, Pacifica West Wind Estate, zero free-roam NPCs).
  public static func SteveStairsPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = -2460.0095;
    pos.Y = -2445.2481;
    pos.Z = 16.7861;
    pos.W = 1.0;
    return pos;
  }

  public static func SteveStairsLookTarget() -> Vector4 {
    let pos: Vector4;
    pos.X = -2459.0603;
    pos.Y = -2444.9356;
    pos.Z = 16.6038;
    pos.W = 1.0;
    return pos;
  }

  public static func SteveStairsCryNodeRef() -> String {
    return "$/03_night_city/c_pacifica/wwd/#edgerunners_steve_stairs_cry";
  }

  public static func SteveStairsGuitarNodeRef() -> String {
    return "$/03_night_city/c_pacifica/wwd/#edgerunners_steve_stairs_guitar";
  }

  public static func SunsetMotelOzobTriggerRadius() -> Float {
    return 28.0;
  }

  // Watson / Little China "Pickup some VR headsets" (6-Scav ambush) anchor.
  public static func WatsonScavAmbushAnchorPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = -1542.1;
    pos.Y = 993.0;
    pos.Z = 23.8;
    pos.W = 1.0;
    return pos;
  }

  public static func WatsonScavAmbushSpawnRadius() -> Float {
    return 60.0;
  }

  public static func WatsonScavAmbushDespawnRadius() -> Float {
    return 110.0;
  }

  // Corpo Plaza Falco 4-seat Getaway SUV (Chevalier Emperor yellow/amber, curbside facing exit road).
  public static func GetawaySuvRecordID() -> TweakDBID {
    return t"Vehicle.Edgerunners2076_GetawaySUV";
  }

  public static func CorpoPlazaGetawaySuvPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = -1542.0;
    pos.Y = 266.0;
    pos.Z = 9.8;
    pos.W = 1.0;
    return pos;
  }

  public static func CorpoPlazaGetawaySuvYaw() -> Float {
    return -125.0;
  }

  public static func CorpoPlazaGetawayRouteWaypointCount() -> Int32 {
    return 11;
  }

  public static func CorpoPlazaGetawayRouteWaypoint(idx: Int32) -> Vector4 {
    let pos: Vector4;
    pos.W = 1.0;
    if idx <= 0 {
      pos.X = -1420.0; pos.Y = 180.0; pos.Z = 11.0;
    } else if idx == 1 {
      pos.X = -1180.0; pos.Y = 40.0; pos.Z = 12.0;
    } else if idx == 2 {
      pos.X = -860.0; pos.Y = -75.0; pos.Z = 14.0;
    } else if idx == 3 {
      pos.X = -520.0; pos.Y = -165.0; pos.Z = 16.0;
    } else if idx == 4 {
      pos.X = -180.0; pos.Y = -250.0; pos.Z = 19.0;
    } else if idx == 5 {
      pos.X = 160.0; pos.Y = -340.0; pos.Z = 23.0;
    } else if idx == 6 {
      pos.X = 520.0; pos.Y = -455.0; pos.Z = 31.0;
    } else if idx == 7 {
      pos.X = 920.0; pos.Y = -580.0; pos.Z = 41.0;
    } else if idx == 8 {
      pos.X = 1320.0; pos.Y = -700.0; pos.Z = 48.0;
    } else if idx == 9 {
      return EdgerunnersConfig.BadlandsExitRoadPosition();
    } else {
      return EdgerunnersConfig.SunsetMotelRoadApronPosition();
    }
    return pos;
  }

  // Intermediate road waypoint ~150m SE along Corpo Plaza exit route toward Badlands.
  public static func CorpoPlazaExitIntermediateWaypoint() -> Vector4 {
    let pos: Vector4;
    pos.X = -1420.0;
    pos.Y = 180.0;
    pos.Z = 11.0;
    pos.W = 1.0;
    return pos;
  }

  // Mid-route Badlands highway approach waypoint between Corpo Plaza and Sunset Motel.
  public static func CorpoPlazaBadlandsMidWaypoint() -> Vector4 {
    let pos: Vector4;
    pos.X = 100.0;
    pos.Y = -320.0;
    pos.Z = 22.0;
    pos.W = 1.0;
    return pos;
  }

  // Sunset Motel road apron arrival point for autonomous getaway vehicle dismount.
  public static func SunsetMotelRoadApronPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = 1615.0;
    pos.Y = -772.0;
    pos.Z = 50.0;
    pos.W = 1.0;
    return pos;
  }

  // Open Sunset Motel courtyard parking spot for the intact getaway SUV during reunion hangout.
  public static func SunsetMotelParkedSuvPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = 1622.0;
    pos.Y = -776.0;
    pos.Z = 50.0;
    pos.W = 1.0;
    return pos;
  }

  public static func SunsetMotelParkedSuvYaw() -> Float {
    return -53.0;
  }

  public static func CorpoPlazaHijackSearchRadius() -> Float {
    return 35.0;
  }

  public static func CorpoPlazaTrafficSweepIntervalSeconds() -> Float {
    return 2.25;
  }

  public static func CorpoPlazaTrafficSweepRadius() -> Float {
    return 65.0;
  }

  public static func CorpoPlazaCrowdPanicRadius() -> Float {
    return 28.0;
  }

  public static func CorpoPlazaTrafficMinPlayerClearance() -> Float {
    return 4.0;
  }

  public static func CorpoPlazaGetawayDespawnDistance() -> Float {
    return 100.0;
  }

  public static func CorpoPlazaGetawayTransitBubbleDistance() -> Float {
    return 130.0;
  }

  public static func SunsetMotelReunionSpawnRadius() -> Float {
    return 85.0;
  }

  public static func SunsetMotelReunionDespawnRadius() -> Float {
    return 125.0;
  }

  // Verified Sunset Motel 2nd-floor balcony anchor for saved/living Kiwi (RAW Z — never ground-probe).
  public static func SunsetMotelKiwiBalconyPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = 1658.0;
    pos.Y = -784.2;
    pos.Z = 53.84;
    pos.W = 1.0;
    return pos;
  }

  public static func SunsetMotelKiwiBalconyLookTarget() -> Vector4 {
    let pos: Vector4;
    pos.X = 1631.0;
    pos.Y = -776.0;
    pos.Z = 50.0;
    pos.W = 1.0;
    return pos;
  }

  public static func KiwiNetdriverFallbackBasePrice() -> Float {
    return 42000.0;
  }

  // Tight Sunset Motel courtyard arrival trigger radius (meters) so allies do not engage before V arrives.
  public static func BadlandsArrivalTriggerRadius() -> Float {
    return 26.0;
  }

  // Verified open/enterable Sunset Motel Room 102 unobstructed floor directly inside doorway (1661.67, -786.52, 49.84).
  public static func BadlandsContainerPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = 1661.30;
    pos.Y = -788.40;
    pos.Z = 49.82;
    pos.W = 1.0;
    return pos;
  }

  // Deferred Room 102 pickup spawn/reset radii (meters) so interior floor geometry is streamed in first.
  public static func Room101StashSpawnRadius() -> Float {
    return 14.0;
  }

  public static func Room101StashDespawnRadius() -> Float {
    return 35.0;
  }

  // TEMP_IMMUNOBLOCKER_PIN — flip to false later to remove the temporary immunoblocker marker.
  public static func ShowTempImmunoblockerMarker() -> Bool {
    return true;
  }

  // Verified closer Westbound (Night City side) Badlands highway exit (~72m WSW from Sunset Motel).
  public static func BadlandsExitRoadPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = 1557.94;
    pos.Y = -761.49;
    pos.Z = 49.95;
    pos.W = 1.0;
    return pos;
  }

  // Verified scouted Corpo Plaza Memorial Park center coordinate.
  public static func CorpoPlazaCenterPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = -1564.0;
    pos.Y = 280.4;
    pos.Z = 9.8;
    pos.W = 1.0;
    return pos;
  }

  // Open Arasaka-side Corpo Plaza anchors for wounded Faraday & Trauma Team AV extraction (~38-58m SE of center).
  public static func CorpoPlazaFaradaySpawnPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = -1543.0;
    pos.Y = 249.0;
    pos.Z = 10.2;
    pos.W = 1.0;
    return pos;
  }

  public static func CorpoPlazaTraumaAvLandingPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = -1532.0;
    pos.Y = 232.0;
    pos.Z = 10.6;
    pos.W = 1.0;
    return pos;
  }

  public static func CorpoPlazaTraumaAvNodeRef() -> String {
    return "$/03_night_city/c_city_center/corpo_plaza/#edgerunners_trauma_av";
  }

  public static func CorpoPlazaTraumaAvParkPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = -1532.0;
    pos.Y = 232.0;
    pos.Z = -45.0;
    pos.W = 1.0;
    return pos;
  }

  public static func FaradayEvacCountdownSeconds() -> Int32 {
    return 60;
  }

  public static func FaradayEvacBrakeStallSeconds() -> Int32 {
    return 15;
  }

  public static func TraumaAvMaxHp() -> Float {
    return 2500.0;
  }

  public static func TraumaAvDescentHeight() -> Float {
    return 85.0;
  }

  public static func TraumaAvDescentDuration() -> Float {
    return 8.0;
  }

  public static func TraumaAvLiftoffDuration() -> Float {
    return 19.0;
  }

  public static func TraumaAvEscapeOffset() -> Vector4 {
    let pos: Vector4;
    pos.X = 95.0;
    pos.Y = -75.0;
    pos.Z = 115.0;
    pos.W = 0.0;
    return pos;
  }

  // Verified vanilla 2.51 Embers ground-floor elevator cab center (#q115_dvc_elevator_to_restaurant).
  public static func EmbersElevatorCenterPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = -1793.9;
    pos.Y = -536.4;
    pos.Z = 11.45;
    pos.W = 1.0;
    return pos;
  }

  // Verified exterior Arasaka Tower front-entrance podium (2.25m outside {arasaka_tower_tall} at (-1445.65, 107.75, 15.35), clear of free-roam door barrier).
  public static func ArasakaTowerLobbyPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = -1445.65;
    pos.Y = 105.50;
    pos.Z = 15.35;
    pos.W = 1.0;
    return pos;
  }

  // --- Fixed-Tier Repeat Arasaka Data-Heist Raid Tuning & Verified Anchor Coordinates ---

  public static func MikoshiRaidTotalWaves() -> Int32 {
    return 3;
  }

  public static func MikoshiRaidHpMultiplier() -> Float {
    return 1.5;
  }

  public static func MikoshiRaidDamageMultiplier() -> Float {
    return 1.35;
  }

  public static func MikoshiRaidPayoutEddies() -> Int32 {
    return 2077;
  }

  public static func MikoshiRaidPayoutItemComponents() -> Int32 {
    return 10;
  }

  public static func MikoshiRaidPayoutQuickhackComponents() -> Int32 {
    return 5;
  }

  // Verified Mikoshi terminal / port anchor (interior_-21_2_-1_1, floor level Z=-26.65).
  public static func MikoshiTerminalPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = -1301.01;
    pos.Y = 140.67;
    pos.Z = -26.65;
    pos.W = 1.0;
    return pos;
  }

  // Verified Mikoshi basement Service Door escape anchor (Z=-26.6, teleports to Lobby near elevators).
  public static func MikoshiEscapeDoorPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = -1472.2;
    pos.Y = 100.4;
    pos.Z = -26.6;
    pos.W = 1.0;
    return pos;
  }

  // Verified Mikoshi basement Arasaka Van escape anchor (Z=-26.7, teleports into Arasaka van outside Tower).
  public static func MikoshiEscapeVanPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = -1483.9;
    pos.Y = 156.2;
    pos.Z = -26.7;
    pos.W = 1.0;
    return pos;
  }

  // Verified Arasaka Tower front-door escape world pin anchor (ground-floor Lobby exit).
  public static func ArasakaFrontDoorPinPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = -1445.5;
    pos.Y = 104.0;
    pos.Z = 15.35;
    pos.W = 1.0;
    return pos;
  }

  // Verified solid ground-floor Lobby hall near elevators facing South toward the front doors (Yaw 180).
  public static func MikoshiLobbyElevatorExitPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = -1443.5;
    pos.Y = 148.0;
    pos.Z = 15.35;
    pos.W = 1.0;
    return pos;
  }

  public static func MikoshiLobbyElevatorExitYaw() -> Float {
    return 180.0;
  }

  // Verified outdoor east side-street / alleyway exit next to Arasaka Tower (52m+ clear of front-door Reaper trigger).
  public static func ArasakaTowerSideAlleyExitPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = -1420.0;
    pos.Y = 180.0;
    pos.Z = 11.0;
    pos.W = 1.0;
    return pos;
  }

  public static func ArasakaTowerSideAlleyExitYaw() -> Float {
    return 180.0;
  }

  // Verified outdoor front-of-Arasaka-Tower street/plaza anchor for the Arasaka Van escape.
  public static func ArasakaTowerFrontVanPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = -1445.65;
    pos.Y = 84.00;
    pos.Z = 15.35;
    pos.W = 1.0;
    return pos;
  }

  public static func ArasakaTowerFrontVanYaw() -> Float {
    return 180.0;
  }

  // Verified 2.51 Arasaka Villefort Columbus van TweakDBID.
  public static func MikoshiEscapeVanVehicleRecord() -> TweakDBID {
    return t"Vehicle.v_standard25_villefort_columbus_arasaka";
  }

  public static func IsInsideArasakaFrontDoorExitZone(pos: Vector4) -> Bool {
    return pos.X >= -1456.0 && pos.X <= -1435.0
      && pos.Y <= 105.5
      && pos.Z >= 11.0 && pos.Z <= 21.0;
  }

  public static func IsInsideArasakaReentryHysteresisBox(pos: Vector4) -> Bool {
    return pos.X >= -1458.0 && pos.X <= -1433.0
      && pos.Y >= 99.0 && pos.Y <= 132.0
      && pos.Z >= 9.0 && pos.Z <= 24.0;
  }

  // Verified open Afterlife main hall floor spot beside the NE booth (standing, facing WSW into bar hall).
  public static func AfterlifeKiwiBoothPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = -1429.0;
    pos.Y = 1021.8;
    pos.Z = 16.50;
    pos.W = 1.0;
    return pos;
  }

  public static func AfterlifeKiwiBoothLookTarget() -> Vector4 {
    let pos: Vector4;
    pos.X = -1433.0;
    pos.Y = 1021.5;
    pos.Z = 16.50;
    pos.W = 1.0;
    return pos;
  }

  // Street-level Afterlife front entrance marker (used before V enters Afterlife).
  public static func AfterlifeFrontEntrancePosition() -> Vector4 {
    let pos: Vector4;
    pos.X = -1479.0;
    pos.Y = 1048.0;
    pos.Z = 23.66;
    pos.W = 1.0;
    return pos;
  }

  // Verified Viktor Vektor's clinic basement floor right beside his ripperdoc chair (Z ~ 11.6m,
  // safely below Misty's Esoterica street floor at Z ~ 16.9m).
  public static func VikClinicWakeupPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = -1544.5;
    pos.Y = 1231.0;
    pos.Z = 11.65;
    pos.W = 1.0;
    return pos;
  }

  public static func VikClinicWakeupYaw() -> Float {
    return 45.0;
  }

  // Verified Badlands Gas Station front-NW dumpster (medium_dumpster_b_001, ~645m SSW of Sunset Motel) for optional Save Kiwi encounter.
  public static func BadlandsGasStationDumpsterPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = 1480.91;
    pos.Y = -1392.51;
    pos.Z = 51.21;
    pos.W = 1.0;
    return pos;
  }

  // Open forecourt ground ~2.5m NW of the front dumpster with direct LOS to the 2 Wraiths and NE highway.
  public static func BadlandsGasStationKiwiPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = 1479.0;
    pos.Y = -1390.8;
    pos.Z = 51.22;
    pos.W = 1.0;
    return pos;
  }

  // Forecourt-range trigger & leave-area despawn radii (meters) for the gas station Save Kiwi ambush.
  public static func GasStationKiwiTriggerRadius() -> Float {
    return 35.0;
  }

  public static func GasStationKiwiDespawnRadius() -> Float {
    return 110.0;
  }

  public static func BadlandsGasStationWraithPos1() -> Vector4 {
    let pos: Vector4;
    pos.X = 1484.0;
    pos.Y = -1389.5;
    pos.Z = 51.28;
    pos.W = 1.0;
    return pos;
  }

  public static func BadlandsGasStationWraithPos2() -> Vector4 {
    let pos: Vector4;
    pos.X = 1488.0;
    pos.Y = -1391.5;
    pos.Z = 51.28;
    pos.W = 1.0;
    return pos;
  }

  // Fallback Badlands anchor (Sunset Motel courtyard) for the ghost-ping world mappin.
  public static func BadlandsGhostPingFallbackPosition() -> Vector4 {
    return EdgerunnersConfig.BadlandsContainerPosition();
  }

  // Verified Watson/Northside Industrial Crane Dockyard (exterior_-18_41_0_0; flat concrete Z=7.16,
  // zero vanilla NCPD POI overlap) for pre-Afterlife NCPD Scanner Hustle.
  public static func ConstructionSiteAnchorPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = -1115.0;
    pos.Y = 2666.0;
    pos.Z = 7.16;
    pos.W = 1.0;
    return pos;
  }

  // Flat concrete approach ~19.4m WSW of anchor facing ENE (inside 65m spawn radius, safely outside 12m aggro).
  public static func ConstructionSiteSafeApproachPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = -1134.0;
    pos.Y = 2662.0;
    pos.Z = 7.16;
    pos.W = 1.0;
    return pos;
  }

  public static func ConstructionSiteSafeApproachYaw() -> Float {
    return -78.0;
  }

  public static func ConstructionSiteSpawnRadius() -> Float {
    return 65.0;
  }

  public static func ConstructionSiteDespawnRadius() -> Float {
    return 110.0;
  }

  public static func ConstructionSiteRebeccaAggroRadius() -> Float {
    return 12.0;
  }

  public static func ConstructionSiteRewardEddies() -> Int32 {
    return 2076;
  }

  public static func ConstructionSiteLucyHackIntervalSec() -> Float {
    return 1.5;
  }

  public static func ConstructionSiteLucyHackMaxRange() -> Float {
    return 45.0;
  }

  public static func ConstructionSiteDavidSandyDurationSec() -> Float {
    return 7.0;
  }

  public static func ConstructionSiteDavidSandyCooldownSec() -> Float {
    return 6.0;
  }

  public static func ConstructionSiteDavidSandyDilation() -> Float {
    return 1.5;
  }

  public static func DavidBaseTimeDilation() -> Float {
    return 1.2;
  }

  public static func RebeccaBaseTimeDilation() -> Float {
    return 1.3;
  }

  // Quadra Type-66 Revenge Ambush (replaces Construction Site NCPD when Rebecca died at All Foods).
  public static func RevengeAmbushVehicleRecordID() -> TweakDBID {
    return t"Vehicle.v_sport2_quadra_type66_sport";
  }

  public static func RevengeAmbushMaxAttempts() -> Int32 {
    return 1;
  }

  public static func RevengeAmbushActiveDurationSec() -> Float {
    return 30.0;
  }

  public static func RevengeAmbushCooldownMinSec() -> Int32 {
    return 90;
  }

  public static func RevengeAmbushCooldownMaxSec() -> Int32 {
    return 210;
  }

  public static func RevengeAmbushInitialDelaySec() -> Int32 {
    return 3;
  }

  public static func RevengeAmbushRetryBackoffSec() -> Float {
    return 3.0;
  }

  public static func RevengeAmbushDismountRange() -> Float {
    return 28.0;
  }

  public static func RevengeAmbushDespawnRange() -> Float {
    return 85.0;
  }

  public static func RevengeAmbushDisengageGraceSec() -> Float {
    return 12.0;
  }

  public static func RevengeAmbushLucyCarHackIntervalSec() -> Float {
    return 1.5;
  }

  // Verified Arroyo West industrial alley/warehouse yard (exterior_-12_-25_0_0; flat Z=7.55,
  // >246m from nearest vanilla HuntForPsychoVariant) for Maine Cyberpsycho Sighting.
  public static func MainePsychoAnchorPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = -722.0;
    pos.Y = -1568.0;
    pos.Z = 7.55;
    pos.W = 1.0;
    return pos;
  }

  public static func MainePsychoSafeApproachPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = -742.0;
    pos.Y = -1558.0;
    pos.Z = 7.55;
    pos.W = 1.0;
    return pos;
  }

  public static func MainePsychoSafeApproachYaw() -> Float {
    return -117.0;
  }

  public static func MainePsychoSpawnRadius() -> Float {
    return 65.0;
  }

  public static func MainePsychoSmsApproachRadius() -> Float {
    return 75.0;
  }

  public static func MainePsychoDespawnRadius() -> Float {
    return 115.0;
  }

  public static func MainePsychoMaxHealth() -> Float {
    return 3200.0;
  }

  public static func MainePsychoArmor() -> Float {
    return 180.0;
  }

  public static func MainePsychoPeacefulRewardEddies() -> Int32 {
    return 3000;
  }

  public static func MainePsychoLethalRewardEddies() -> Int32 {
    return 2076;
  }

  public static func MainePsychoMaxTacDamageScale() -> Float {
    return 1.0;
  }

  public static func MainePsychoMaxTacMinHpPercent() -> Float {
    return 0.0;
  }

  public static func MainePsychoDamageMultiplier() -> Float {
    return 10.0;
  }

  // Verified Northside Watson All Foods Factory exterior loading apron (exterior_-12_33_0_0; flat Z=52.85,
  // >30m E of q003 locked exit door) for Rebecca's fake Cyberpsycho Sighting.
  public static func AllFoodsAnchorPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = -754.0;
    pos.Y = 2168.0;
    pos.Z = 52.85;
    pos.W = 1.0;
    return pos;
  }

  public static func AllFoodsSafeApproachPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = -735.5;
    pos.Y = 2160.0;
    pos.Z = 53.05;
    pos.W = 1.0;
    return pos;
  }

  public static func AllFoodsSafeApproachYaw() -> Float {
    return 67.0;
  }

  public static func AllFoodsSpawnRadius() -> Float {
    return 50.0;
  }

  public static func AllFoodsDespawnRadius() -> Float {
    return 95.0;
  }

  public static func AllFoodsConfrontationRadius() -> Float {
    return 7.0;
  }

  public static func AllFoodsSightingEndRadius() -> Float {
    return 20.0;
  }

  public static func AllFoodsAggroRadius() -> Float {
    return 10.0;
  }

  public static func AllFoodsWarningDurationSec() -> Float {
    return 10.0;
  }

  public static func AllFoodsLeashRadius() -> Float {
    return 18.0;
  }

  public static func AllFoodsAnchorLeashRadius() -> Float {
    return 22.0;
  }

  public static func AllFoodsMaelstromHealth() -> Float {
    return 160.0;
  }

  public static func AllFoodsMaelstromArmor() -> Float {
    return 0.0;
  }

  // Verified open-street Japantown coordinate (87m+ from nearest vanilla ma_* NCPD scanner,
  // 36.8m+ from nearest POI, solid ground hitZ=19.80) for Stage 1 Lucy Fake Cyberpsycho Sighting.
  public static func LucyApartmentAnchorPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = -642.24;
    pos.Y = 887.50;
    pos.Z = 19.91;
    pos.W = 1.0;
    return pos;
  }

  // Verified open Jig-Jig Street walkway POI (wbr_jpn_poor_prostitute_male, 41.41m SW of Lucy's anchor — inside 50m spawn, outside 20m false-alarm).
  public static func LucyApartmentSafeApproachPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = -660.01;
    pos.Y = 850.10;
    pos.Z = 20.55;
    pos.W = 1.0;
    return pos;
  }

  public static func LucyApartmentSafeApproachYaw() -> Float {
    return -25.0;
  }

  public static func LucyApartmentSpawnRadius() -> Float {
    return 50.0;
  }

  public static func LucyApartmentDespawnRadius() -> Float {
    return 95.0;
  }

  public static func FakePsychoWalkAwayDespawnRadius() -> Float {
    return 65.0;
  }

  public static func FakePsychoHangAroundSeconds() -> Float {
    return 30.0;
  }

  public static func LucyApartmentSightingEndRadius() -> Float {
    return 20.0;
  }

  public static func LucyApartmentImmediateAggroRadius() -> Float {
    return 10.0;
  }

  public static func LucyApartmentLeashRadius() -> Float {
    return 18.0;
  }

  public static func LucyApartmentAnchorLeashRadius() -> Float {
    return 22.0;
  }

  public static func LucyApartmentNetWatchHealth() -> Float {
    return 120.0;
  }

  public static func LucyApartmentNetWatchArmor() -> Float {
    return 0.0;
  }

  public static func LucyApartmentNetWatchDamageScaleVsLucy() -> Float {
    return 0.25;
  }

  public static func LucyApartmentLucyMinHpPctVsNetWatch() -> Float {
    return 25.0;
  }

  public static func LucyApartmentKilledRewardEddies() -> Int32 {
    return 2000;
  }

  // ---------------------------------------------------------------------------
  // V's 5 Night City Apartments (Safe-Zone Bypass, No Wanted Wipe & 4-MaxTac Raid)
  // ---------------------------------------------------------------------------

  public static func PlayerApartmentCount() -> Int32 {
    return 5;
  }

  // Verified Night City apartment interior anchors (nightcity_pois.csv):
  // 0=H10, 1=Corpo Plaza, 2=The Glen, 3=Northside, 4=Japantown.
  public static func PlayerApartmentAnchorPosition(index: Int32) -> Vector4 {
    let pos: Vector4;
    pos.W = 1.0;
    if index == 0 {
      pos.X = -1382.20;
      pos.Y = 1270.59;
      pos.Z = 123.06;
    } else if index == 1 {
      pos.X = -1606.57;
      pos.Y = 359.04;
      pos.Z = 49.42;
    } else if index == 2 {
      pos.X = -1525.41;
      pos.Y = -969.75;
      pos.Z = 87.37;
    } else if index == 3 {
      pos.X = -1504.78;
      pos.Y = 2228.61;
      pos.Z = 22.27;
    } else {
      pos.X = -784.79;
      pos.Y = 978.12;
      pos.Z = 28.21;
    }
    return pos;
  }

  public static func PlayerApartmentName(index: Int32) -> String {
    if index == 0 { return "H10"; }
    if index == 1 { return "Corpo Plaza"; }
    if index == 2 { return "The Glen"; }
    if index == 3 { return "Northside"; }
    if index == 4 { return "Japantown"; }
    return "None";
  }

  public static func PlayerApartmentRadius2D() -> Float {
    return 18.0;
  }

  public static func PlayerApartmentHalfHeightZ() -> Float {
    return 6.5;
  }

  public static func ApartmentRaidDelaySec() -> Float {
    return 10.0;
  }

  public static func ApartmentRaidChancePercent() -> Int32 {
    return 30;
  }

  public static func ApartmentRaidMinVanillaCyberpsychos() -> Int32 {
    return 10;
  }

  public static func ApartmentRaidDespawnRadius2D() -> Float {
    return 35.0;
  }

  public static func ApartmentRaidDespawnHalfHeightZ() -> Float {
    return 10.0;
  }

  public static func ApartmentRaidCooldownDays() -> Int32 {
    return 2;
  }

  public static func OzobApartmentRaidDelaySeconds() -> Float {
    return 10.0;
  }

  public static func OzobApartmentRaidChancePercent() -> Int32 {
    return 100;
  }

  public static func H10DeskOmegaBottleNodeRef() -> String {
    return "$/03_night_city/c_watson/little_china/#edgerunners_h10_omega_bottle";
  }

  public static func H10DeskPseudoBottleNodeRef() -> String {
    return "$/03_night_city/c_watson/little_china/#edgerunners_h10_pseudo_bottle";
  }

  public static func H10DeskPillsAnchorPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = -1386.80;
    pos.Y = 1273.80;
    pos.Z = 123.865;
    pos.W = 1.0;
    return pos;
  }

  public static func H10BoxingBotInteractRadius() -> Float {
    return 1.7;
  }

  public static func H10BoxingBotClearHubRadius() -> Float {
    return 2.2;
  }

  public static func OzobRomanceCooldownDays() -> Int32 {
    return 2;
  }

  public static func OzobHangoutInteractRadius() -> Float {
    return 3.2;
  }

  public static func OzobHangoutClearHubRadius() -> Float {
    return 3.8;
  }

  // Static frame-0 safe-zone bypass anchors for Misty's Esoterica & Viktor's Clinic
  // so weapons can be drawn immediately on entry even before Misty/Vik stream in.
  public static func MistyShopAnchorPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = -1546.81;
    pos.Y = 1231.62;
    pos.Z = 16.90;
    pos.W = 1.0;
    return pos;
  }

  public static func ViktorClinicAnchorPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = -1546.81;
    pos.Y = 1231.62;
    pos.Z = 11.58;
    pos.W = 1.0;
    return pos;
  }

  public static func StaticShopAnchorRadius2D() -> Float {
    return 18.0;
  }

  public static func StaticShopAnchorHalfHeightZ() -> Float {
    return 4.2;
  }

  // ---------------------------------------------------------------------------
  // Mortal Ally Health Pools & Combat Clamps (Phase 2 Stat/Damage Integration)
  // ---------------------------------------------------------------------------

  // Aldecaldo ally health & armor for Panam & Mitch (higher durability in Badlands courtyard).
  public static func AldecaldoAllyMaxHealth() -> Float {
    return 2400.0;
  }

  public static func AldecaldoAllyArmor() -> Float {
    return 180.0;
  }

  // Normal human merc health tuning (clearly mortal under Smasher focus without single-burst 1-taps).
  public static func RogueMaxHealth() -> Float {
    return 1800.0;
  }

  // Crispin Weyland baseline HP prior to scripted AV crash death.
  public static func WeylandMaxHealth() -> Float {
    return 500.0;
  }

  // Edgerunners crew proxy Max HP pools (David uses Cyberskeleton powerhouse stats).
  public static func DavidMaxHealth() -> Float {
    return 2750.0;
  }

  public static func DavidCyberskeletonArmor() -> Float {
    return 400.0;
  }

  public static func DavidExplosionResistance() -> Float {
    return 0.50;
  }

  public static func LucyMaxHealth() -> Float {
    return 500.0;
  }

  public static func KiwiMaxHealth() -> Float {
    return 2800.0;
  }

  public static func KiwiArmor() -> Float {
    return 280.0;
  }

  public static func RebeccaMaxHealth() -> Float {
    return 550.0;
  }

  public static func OzobMaxHealth() -> Float {
    return 900.0;
  }

  public static func FalcoMaxHealth() -> Float {
    return 800.0;
  }

  // Human-merc armor for mortal cast NPCs (strips Elite subdermal tanking while preventing 1-taps).
  public static func MortalCastArmor() -> Float {
    return 60.0;
  }

  // David's minimum HP ratio clamp (10%) during the "Save Rogue First" hatch-breach window.
  public static func DavidRescueHealthClampRatio() -> Float {
    return 0.10;
  }

  // ---------------------------------------------------------------------------
  // Vanilla Romance Interest Level-Scaled HP Multipliers (Option B)
  // Applied once transiently atop 1x vanilla level-scaled HP (VeryHighHealth stripped).
  // ---------------------------------------------------------------------------

  public static func RomancePanamHealthMultiplier() -> Float {
    return 3.2;
  }

  public static func RomanceRiverHealthMultiplier() -> Float {
    return 3.0;
  }

  public static func RomanceJudyHealthMultiplier() -> Float {
    return 2.5;
  }

  public static func RomanceKerryHealthMultiplier() -> Float {
    return 2.2;
  }

  // ---------------------------------------------------------------------------
  // Default Runtime Toggles
  // ---------------------------------------------------------------------------

  // Default state for player gunfire / melee / grenade friendly fire against mortal allies.
  // Seeded once into QuestsSystem fact edgerunners_cfg_friendly_fire on session init.
  public static func DefaultAllyFriendlyFire() -> Bool {
    return true;
  }

  // Controls ScriptLog diagnostic output for state transitions and WolvenKit hook traces.
  public static func EnableDebugLogging() -> Bool {
    return true;
  }
}
