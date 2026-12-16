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
    return 6.0;
  }

  public static func AllyBleedoutMaxSeconds() -> Float {
    return 8.0;
  }

  public static func AllyBleedoutDefaultSeconds() -> Float {
    return 7.0;
  }

  // Corpo Plaza AV crash triage decision window (Save David First vs Save Rogue First).
  public static func CorpoPlazaTriageSeconds() -> Int32 {
    return 10;
  }

  // Johnny rage Relic seizure weapon-lock duration when Rogue dies at Corpo Plaza.
  public static func RelicSeizureLockoutSeconds() -> Float {
    return 8.0;
  }

  // Pre-Corpo-Plaza David survival drain duration (4 minutes: 60% -> 0%).
  public static func DavidCountdownSeconds() -> Int32 {
    return 240;
  }

  public static func DavidCountdownStartPercent() -> Float {
    return 60.0;
  }

  // Delay (seconds) before Faraday sends his blackmail SMS after Badlands arrival or Vik's Clinic wakeup.
  public static func FaradaySmsDelaySeconds() -> Int32 {
    return 30;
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

  // Verified open/enterable Sunset Motel Room 101 desk anchor (#q112_shotgun_room_door AUTOMATIC/unlocked).
  public static func BadlandsContainerPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = 1658.85;
    pos.Y = -788.15;
    pos.Z = 50.66;
    pos.W = 1.0;
    return pos;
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

  // Verified NE Afterlife booth east bench (seated spot facing west into the booth/bar hall).
  public static func AfterlifeKiwiBoothPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = -1422.7;
    pos.Y = 1022.3;
    pos.Z = 16.90;
    pos.W = 1.0;
    return pos;
  }

  public static func AfterlifeKiwiBoothLookTarget() -> Vector4 {
    let pos: Vector4;
    pos.X = -1428.0;
    pos.Y = 1022.3;
    pos.Z = 16.90;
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

  // Verified Badlands Gas Station dumpster (~645m SSW of Sunset Motel) for optional Save Kiwi encounter.
  public static func BadlandsGasStationDumpsterPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = 1476.99;
    pos.Y = -1399.96;
    pos.Z = 51.24;
    pos.W = 1.0;
    return pos;
  }

  public static func BadlandsGasStationKiwiPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = 1479.8;
    pos.Y = -1399.2;
    pos.Z = 51.3;
    pos.W = 1.0;
    return pos;
  }

  // Close-range trigger radius (meters) so Kiwi & Wraiths only spawn once V reaches the gas station.
  public static func GasStationKiwiTriggerRadius() -> Float {
    return 18.0;
  }

  public static func BadlandsGasStationWraithPos1() -> Vector4 {
    let pos: Vector4;
    pos.X = 1488.5;
    pos.Y = -1394.5;
    pos.Z = 51.3;
    pos.W = 1.0;
    return pos;
  }

  public static func BadlandsGasStationWraithPos2() -> Vector4 {
    let pos: Vector4;
    pos.X = 1489.5;
    pos.Y = -1403.5;
    pos.Z = 51.3;
    pos.W = 1.0;
    return pos;
  }

  // Fallback Badlands anchor (Sunset Motel courtyard) for the ghost-ping world mappin.
  public static func BadlandsGhostPingFallbackPosition() -> Vector4 {
    return EdgerunnersConfig.BadlandsContainerPosition();
  }

  // Verified Kabuki Construction / Salvage Lot (Watson, ce_wat_kab_02 lot; flat concrete Z=11.98,
  // 5.94m clear center, zero vanilla NCPD POI overlap) for pre-Afterlife NCPD Scanner Hustle.
  public static func ConstructionSiteAnchorPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = -1134.0;
    pos.Y = 2026.0;
    pos.Z = 11.98;
    pos.W = 1.0;
    return pos;
  }

  // Flat lot apron ~23m SW of anchor facing NNE (inside 65m spawn radius, safely outside 12m aggro).
  public static func ConstructionSiteSafeApproachPosition() -> Vector4 {
    let pos: Vector4;
    pos.X = -1145.0;
    pos.Y = 2005.0;
    pos.Z = 12.10;
    pos.W = 1.0;
    return pos;
  }

  public static func ConstructionSiteSafeApproachYaw() -> Float {
    return -25.0;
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
    return 6.5;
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
    return 2.8;
  }

  // ---------------------------------------------------------------------------
  // Mortal Ally Health Pools & Combat Clamps (Phase 2 Stat/Damage Integration)
  // ---------------------------------------------------------------------------

  public static func PanamMaxHealth() -> Float {
    return 1200.0;
  }

  public static func MitchMaxHealth() -> Float {
    return 1100.0;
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
    return 5500.0;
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

  public static func MaineMaxHealth() -> Float {
    return 750.0;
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

  // Human-merc armor for mortal cast NPCs (strips Elite subdermal tanking while preventing 1-taps).
  public static func MortalCastArmor() -> Float {
    return 60.0;
  }

  // David's minimum HP ratio clamp (10%) during the "Save Rogue First" hatch-breach window.
  public static func DavidRescueHealthClampRatio() -> Float {
    return 0.10;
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
