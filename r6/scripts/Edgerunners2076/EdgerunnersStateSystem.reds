module Edgerunners2076

// =============================================================================
// Enums (serialized to/from QuestsSystem Int32 facts via EnumInt / IntEnum)
// =============================================================================

public enum EdgerunnersAct1Path {
  Unset = 0,
  SmasherSoloFirst = 1,
  MaineCrewDayOne = 2
}

public enum EdgerunnersExtractionOutcome {
  Pending = 0,
  LootedAndExtracted = 1,
  ExtractedWithoutLoot = 2,
  TimedOut = 3
}

public enum EdgerunnersAldecaldoDeployment {
  None = 0,
  BadlandsOnly = 1,
  BadlandsAndCorpoPlaza = 2
}

public enum EdgerunnersTriageChoice {
  Unset = 0,
  SaveDavidFirst = 1,
  SaveRogueFirst = 2
}

public enum EdgerunnersAllyId {
  Panam = 0,
  Mitch = 1,
  Rogue = 2,
  Weyland = 3
}

public enum EdgerunnersRomanceId {
  Panam = 0,
  Judy = 1,
  River = 2,
  Kerry = 3
}

// =============================================================================
// Canonical QuestFact Name Registry
// Single source of truth for all QuestsSystem fact names (no module-level const CName).
// Every derived q115 / credits / trap fact defaults to 0 = vanilla behavior.
// =============================================================================

public final class EdgerunnersFacts {

  // --- Act 1 & Badlands Honeypot (State) ---
  public static func Act1Path() -> CName { return n"edgerunners_act1_path"; }
  public static func HoneypotExposed() -> CName { return n"edgerunners_honeypot_exposed"; }
  public static func HoneypotBypass15Int() -> CName { return n"edgerunners_honeypot_bypass_15int"; }
  public static func KiwiBreachFailed() -> CName { return n"edgerunners_kiwi_breach_failed"; }
  public static func BadlandsGauntletCleared() -> CName { return n"edgerunners_badlands_gauntlet_cleared"; }
  public static func KiwiGasStationActive() -> CName { return n"edgerunners_kiwi_gas_station_active"; }
  public static func KiwiSaved() -> CName { return n"edgerunners_kiwi_saved"; }
  public static func KiwiDead() -> CName { return n"edgerunners_kiwi_dead"; }
  public static func KiwiCountdownActive() -> CName { return n"edgerunners_kiwi_countdown_active"; }
  public static func KiwiCountdownStarted() -> CName { return n"edgerunners_kiwi_countdown_started"; }
  public static func KiwiSecondsLeft() -> CName { return n"edgerunners_kiwi_seconds_left"; }
  public static func KiwiStartingHpPct() -> CName { return n"edgerunners_kiwi_starting_hp_pct"; }
  public static func RebeccaDead() -> CName { return n"edgerunners_rebecca_dead"; }
  public static func LucyDead() -> CName { return n"edgerunners_lucy_dead"; }
  public static func MaineDead() -> CName { return n"edgerunners_maine_dead"; }
  public static func FalcoDead() -> CName { return n"edgerunners_falco_dead"; }
  public static func KiwiTrackerAccepted() -> CName { return n"edgerunners_kiwi_tracker_accepted"; }
  public static func KiwiTrackerDeclined() -> CName { return n"edgerunners_kiwi_tracker_declined"; }
  public static func ConstructionNcpdDone() -> CName { return n"edgerunners_construction_ncpd_done"; }
  public static func MainePsychoSmsSent() -> CName { return n"edgerunners_maine_psycho_sms_sent"; }
  public static func MainePsychoDone() -> CName { return n"edgerunners_maine_psycho_done"; }
  public static func MainePsychoPeaceful() -> CName { return n"edgerunners_maine_psycho_peaceful"; }
  public static func MainePsychoAbandoned() -> CName { return n"edgerunners_maine_psycho_abandoned"; }
  public static func LucyPsychoBriefSent() -> CName { return n"edgerunners_lucy_psycho_brief_sent"; }
  public static func LucyPsychoFailed() -> CName { return n"edgerunners_lucy_psycho_failed"; }
  public static func LucyPsychoDone() -> CName { return n"edgerunners_lucy_psycho_done"; }
  public static func RebeccaPsychoBriefSent() -> CName { return n"edgerunners_rebecca_psycho_brief_sent"; }
  public static func RebeccaPsychoFailed() -> CName { return n"edgerunners_rebecca_psycho_failed"; }
  public static func RebeccaPsychoDone() -> CName { return n"edgerunners_rebecca_psycho_done"; }
  public static func ReginaNcpdAlertSent() -> CName { return n"edgerunners_regina_ncpd_alert_sent"; }
  public static func ReginaLucyWarnStarted() -> CName { return n"edgerunners_regina_lucy_warn_started"; }
  public static func ReginaLucyWarnActive() -> CName { return n"edgerunners_regina_lucy_warn_active"; }
  public static func ReginaLucyWarnSecLeft() -> CName { return n"edgerunners_regina_lucy_warn_sec_left"; }
  public static func ReginaLucyWarnSent() -> CName { return n"edgerunners_regina_lucy_warn_sent"; }
  public static func RevengeAmbushAttempts() -> CName { return n"edgerunners_revenge_ambush_attempts"; }
  public static func RevengeAmbushDone() -> CName { return n"edgerunners_revenge_ambush_done"; }
  public static func RevengeAmbushCdActive() -> CName { return n"edgerunners_revenge_ambush_cd_active"; }
  public static func RevengeAmbushCdSec() -> CName { return n"edgerunners_revenge_ambush_cd_sec"; }
  public static func AptRaidCdSet() -> CName { return n"edgerunners_apt_raid_cd_set"; }
  public static func AptRaidCdDay() -> CName { return n"edgerunners_apt_raid_cd_day"; }
  public static func AptRaidCdSec() -> CName { return n"edgerunners_apt_raid_cd_sec"; }

  // --- Badlands 2-Minute Extraction (Triggers: written by WolvenKit / CET) ---
  public static func TriggerStartExtraction() -> CName { return n"edgerunners_trigger_start_extraction"; }
  public static func TriggerOverrideLooted() -> CName { return n"edgerunners_trigger_override_looted"; }
  public static func TriggerExitReached() -> CName { return n"edgerunners_trigger_exit_reached"; }

  // --- Badlands 2-Minute Extraction (State: written by REDscript) ---
  public static func BadlandsExtractionActive() -> CName { return n"edgerunners_badlands_extraction_active"; }
  public static func ExtractionSecondsLeft() -> CName { return n"edgerunners_extraction_seconds_left"; }
  public static func BadlandsContainerLocked() -> CName { return n"edgerunners_badlands_container_locked"; }
  public static func OverridePickedUp() -> CName { return n"edgerunners_override_picked_up"; }
  public static func GhostPingActive() -> CName { return n"edgerunners_ghost_ping_active"; }
  public static func ExtractionOutcome() -> CName { return n"edgerunners_extraction_outcome"; }
  public static func QuestFailed() -> CName { return n"edgerunners_quest_failed"; }

  // --- Aldecaldo Deployment, Mortal Allies & Runtime Config (State) ---
  public static func AldecaldoDeploy() -> CName { return n"edgerunners_aldec_deploy"; }
  public static func RogueDeploy() -> CName { return n"edgerunners_rogue_deploy"; }
  public static func RogueDeployInit() -> CName { return n"edgerunners_rogue_deploy_init"; }
  public static func MitchDowned() -> CName { return n"edgerunners_mitch_downed"; }
  public static func MitchBleedoutSec() -> CName { return n"edgerunners_mitch_bleedout_sec"; }
  public static func PanamDead() -> CName { return n"edgerunners_panam_dead"; }
  public static func JudyDead() -> CName { return n"edgerunners_judy_dead"; }
  public static func RiverDead() -> CName { return n"edgerunners_river_dead"; }
  public static func KerryDead() -> CName { return n"edgerunners_kerry_dead"; }
  public static func MitchDead() -> CName { return n"edgerunners_mitch_dead"; }
  public static func WeylandDead() -> CName { return n"edgerunners_weyland_dead"; }
  public static func CfgFriendlyFire() -> CName { return n"edgerunners_cfg_friendly_fire"; }
  public static func CfgFriendlyFireInit() -> CName { return n"edgerunners_cfg_friendly_fire_init"; }

  // --- Apartment Terminal Config Toggles (0 = default ON, 1 = disabled/BYPASSED; preserved across story reset) ---
  public static func CfgEmbersTrapOff() -> CName { return n"edgerunners_cfg_embers_trap_off"; }
  public static func CfgMortalRomancesOff() -> CName { return n"edgerunners_cfg_mortal_romances_off"; }
  public static func CfgAptMaxTacOff() -> CName { return n"edgerunners_cfg_apt_maxtac_off"; }
  public static func CfgMortalVendorsOff() -> CName { return n"edgerunners_cfg_mortal_vendors_off"; }

  // --- Pre-Death Romance & Ozob Snapshot Facts (stored as origValue + 1; 0 = no snapshot) ---
  public static func SnapPanamLover() -> CName { return n"edgerunners_snap_panam_lover"; }
  public static func SnapJudyLover() -> CName { return n"edgerunners_snap_judy_lover"; }
  public static func SnapRiverLover() -> CName { return n"edgerunners_snap_river_lover"; }
  public static func SnapKerryRel() -> CName { return n"edgerunners_snap_kerry_rel"; }
  public static func SnapOzobMq035Done() -> CName { return n"edgerunners_snap_ozob_mq035_done"; }
  public static func SnapOzobMq025Exploded() -> CName { return n"edgerunners_snap_ozob_mq025_exploded"; }
  public static func SnapOzobRomanceActive() -> CName { return n"edgerunners_snap_ozob_romance_active"; }
  public static func SnapOzobHangoutStage() -> CName { return n"edgerunners_snap_ozob_hangout_stage"; }

  // --- Corpo Plaza Reversible CrowdDensity Snapshot Facts (stored as origIndex + 1; 0 = not saved) ---
  public static func SnapCrowdGfx() -> CName { return n"edgerunners_snap_crowd_gfx"; }
  public static func SnapCrowdGmpl() -> CName { return n"edgerunners_snap_crowd_gmpl"; }

  // --- Corpo Plaza Triage & Cascade (Triggers: written by WolvenKit / CET) ---
  public static func TriggerStartTriage() -> CName { return n"edgerunners_trigger_start_triage"; }
  public static func TriggerTriageSaveDavid() -> CName { return n"edgerunners_trigger_triage_save_david"; }
  public static func TriggerTriageSaveRogue() -> CName { return n"edgerunners_trigger_triage_save_rogue"; }
  public static func TriggerSmasherEngaged() -> CName { return n"edgerunners_trigger_smasher_engaged"; }

  // --- Corpo Plaza Triage & Cascade (State: written by REDscript) ---
  public static func TriageActive() -> CName { return n"edgerunners_triage_active"; }
  public static func TriageSecondsLeft() -> CName { return n"edgerunners_triage_seconds_left"; }
  public static func TriageChoice() -> CName { return n"edgerunners_triage_choice"; }
  public static func ImmediateMikoshiPush() -> CName { return n"edgerunners_immediate_mikoshi_push"; }
  public static func RogueIncapacitated() -> CName { return n"edgerunners_rogue_incapacitated"; }
  public static func RogueDead() -> CName { return n"edgerunners_rogue_dead"; }
  public static func RelicSeizureActive() -> CName { return n"edgerunners_relic_seizure_active"; }
  public static func DavidStabilized() -> CName { return n"edgerunners_david_stabilized"; }
  public static func DavidDead() -> CName { return n"edgerunners_david_dead"; }
  public static func DavidStatus() -> CName { return n"edgerunners_david_status"; }
  public static func ClaireDrinkRestored() -> CName { return n"edgerunners_claire_drink_restored"; }
  public static func DavidCountdownActive() -> CName { return n"edgerunners_david_countdown_active"; }
  public static func DavidCountdownStarted() -> CName { return n"edgerunners_david_countdown_started"; }
  public static func DavidSecondsLeft() -> CName { return n"edgerunners_david_seconds_left"; }
  public static func DavidStartingHpPct() -> CName { return n"edgerunners_david_starting_hp_pct"; }
  public static func SmasherAttempted() -> CName { return n"edgerunners_smasher_attempted"; }
  public static func SmasherRetreated() -> CName { return n"edgerunners_smasher_retreated"; }
  public static func SmasherDefeated() -> CName { return n"edgerunners_smasher_defeated"; }
  public static func CorpoPlazaResolved() -> CName { return n"edgerunners_corpo_plaza_resolved"; }

  // --- Misty's Rooftop (q115), Credits & Faraday Blackmail SMS (0 = vanilla) ---
  public static func Q115HideCallPanam() -> CName { return n"edgerunners_q115_hide_call_panam"; }
  public static func Q115HideCallRogue() -> CName { return n"edgerunners_q115_hide_call_rogue"; }
  public static func Q115LockoutReaper() -> CName { return n"edgerunners_q115_lockout_reaper"; }
  public static func FaradaySmsSent() -> CName { return n"edgerunners_faraday_sms_sent"; }
  public static func FaradaySmsTimerActive() -> CName { return n"edgerunners_faraday_sms_timer_active"; }
  public static func FaradaySmsTimerStarted() -> CName { return n"edgerunners_faraday_sms_timer_started"; }
  public static func FaradaySmsSecondsLeft() -> CName { return n"edgerunners_faraday_sms_seconds_left"; }
  public static func FaradayReplyChoice() -> CName { return n"edgerunners_faraday_reply_choice"; }
  public static func FaradayTraceKilled() -> CName { return n"edgerunners_faraday_trace_killed"; }
  public static func FaradayTraceLockActive() -> CName { return n"edgerunners_faraday_trace_lock_active"; }
  public static func FaradayKilled() -> CName { return n"edgerunners_faraday_killed"; }
  public static func FaradayEscaped() -> CName { return n"edgerunners_faraday_escaped"; }
  public static func FaradayEvacActive() -> CName { return n"edgerunners_faraday_evac_active"; }
  public static func FaradayEvacSecondsLeft() -> CName { return n"edgerunners_faraday_evac_sec_left"; }
  public static func SpikedBdLockActive() -> CName { return n"edgerunners_spiked_bd_lock_active"; }
  public static func DevilTrapArmed() -> CName { return n"edgerunners_devil_trap_armed"; }
  public static func TriggerDirectReaper() -> CName { return n"edgerunners_trigger_direct_reaper"; }
  public static func ReaperDeathCredits() -> CName { return n"edgerunners_reaper_death_credits"; }
  public static func DevSkipToMikoshi() -> CName { return n"edgerunners_dev_skip_to_mikoshi"; }
  public static func SavedTrackedQuestHash() -> CName { return n"edgerunners_saved_tracked_quest_hash"; }
  public static func NocturneDisabled() -> CName { return n"edgerunners_nocturne_disabled"; }
  public static func NocturneQuestHash() -> CName { return n"edgerunners_nocturne_hash"; }
  public static func HudTrackerSeq() -> CName { return n"edgerunners_hud_tracker_seq"; }
  public static func PanamDrinksSmsSent() -> CName { return n"edgerunners_panam_drinks_sms_sent"; }
  public static func CreditsSkipPanam() -> CName { return n"edgerunners_credits_skip_panam"; }
  public static func CreditsSkipMitch() -> CName { return n"edgerunners_credits_skip_mitch"; }
  public static func CreditsSkipRogue() -> CName { return n"edgerunners_credits_skip_rogue"; }

  // --- Epilogue Opt-Outs (q203 Mr. Blue Eyes & q204 Johnny Bus; 0 = vanilla) ---
  public static func Q203OptOut() -> CName { return n"edgerunners_q203_opt_out"; }
  public static func Q203LeftAfterlife() -> CName { return n"edgerunners_q203_left_afterlife"; }
  public static func Q204OptOut() -> CName { return n"edgerunners_q204_opt_out"; }
  public static func EpilogueFreeroamRestored() -> CName { return n"edgerunners_epilogue_freeroam_restored"; }

  // --- 9 INT Scav Test, 1-Day Post-Test Wait, Panam Motel Hangout & Mortal Ozob ---
  public static func ScavTestDone() -> CName { return n"edgerunners_scav_test_done"; }
  public static func PostTestWaitActive() -> CName { return n"edgerunners_post_test_wait_active"; }
  public static func PostTestTargetDay() -> CName { return n"edgerunners_post_test_target_day"; }
  public static func PostTestTargetSec() -> CName { return n"edgerunners_post_test_target_sec"; }
  public static func PostTestPanamSent() -> CName { return n"edgerunners_post_test_panam_sent"; }
  public static func PostTestKiwiApologySent() -> CName { return n"edgerunners_post_test_kiwi_apology_sent"; }
  public static func PanamMotelHangoutActive() -> CName { return n"edgerunners_panam_motel_hangout_active"; }
  public static func OzobDead() -> CName { return n"edgerunners_ozob_dead"; }

  // --- Ozob Romance Partner (Native SMS + 5-Apartment Hangout) ---
  public static func OzobMotelSurvived() -> CName { return n"edgerunners_ozob_motel_survived"; }
  public static func OzobRomanceUnlocked() -> CName { return n"edgerunners_ozob_romance_unlocked"; }
  public static func OzobRomanceActive() -> CName { return n"edgerunners_ozob_romance_active"; }
  public static func OzobHangoutStage() -> CName { return n"edgerunners_ozob_hangout_stage"; }
  public static func OzobAptIdx() -> CName { return n"edgerunners_ozob_apt_idx"; }
  public static func OzobVisitCount() -> CName { return n"edgerunners_ozob_visit_count"; }
  public static func OzobCdSet() -> CName { return n"edgerunners_ozob_cd_set"; }
  public static func OzobCdDay() -> CName { return n"edgerunners_ozob_cd_day"; }
  public static func OzobCdSec() -> CName { return n"edgerunners_ozob_cd_sec"; }

  // --- Corpo Plaza -> Sunset Motel Transit & Reunion Hangout ---
  public static func CrewArrivedMotel() -> CName { return n"edgerunners_crew_arrived_motel"; }
  public static func GetawaySuvDestroyed() -> CName { return n"edgerunners_getaway_suv_destroyed"; }

  // --- Repeat Arasaka Data-Heist Raid, 1st-Run Fight-Out & Clean Self-Extraction ---
  public static func MikoshiFirstDone() -> CName { return n"edgerunners_mikoshi_first_done"; }
  public static func MikoshiRaidCount() -> CName { return n"edgerunners_mikoshi_raid_count"; }
  public static func MikoshiRaidPhase() -> CName { return n"edgerunners_mikoshi_raid_phase"; }
  public static func ReaperRaidExtractDone() -> CName { return n"edgerunners_reaper_raid_extract_done"; }
  public static func Q116CyberspaceActive() -> CName { return n"edgerunners_q116_cyberspace_active"; }
  public static func FirstEscapePhase() -> CName { return n"edgerunners_first_escape_phase"; }
  public static func FaradayCreditsTrigger() -> CName { return n"edgerunners_faraday_credits_trigger"; }
  public static func MikoshiChoicePending() -> CName { return n"edgerunners_mikoshi_choice_pending"; }
  public static func MikoshiChoice() -> CName { return n"edgerunners_mikoshi_choice"; }

  // --- Post-Smasher Motel Romance Traps & Lucy David's Jacket ---
  public static func LucyTookDavidJacket() -> CName { return n"edgerunners_lucy_took_david_jacket"; }
  public static func LucyDavidJacketDropped() -> CName { return n"edgerunners_lucy_david_jacket_dropped"; }
  public static func LucyMotelRejected() -> CName { return n"edgerunners_lucy_motel_rejected"; }
  public static func KiwiBalconyTrapDone() -> CName { return n"edgerunners_kiwi_balcony_trap_done"; }
  public static func KiwiNetdriverDelta() -> CName { return n"edgerunners_kiwi_netdriver_delta"; }
  public static func KiwiNetdriverPity() -> CName { return n"edgerunners_kiwi_netdriver_pity"; }

  // --- Steve Post-q204 World State ---
  public static func SteveDead() -> CName { return n"edgerunners_steve_dead"; }
}

// =============================================================================
// DelayCallback Subclasses (Weak reference back to system -> zero ref cycle)
// =============================================================================

public class EdgerunnersExtractionTickCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersStateSystem>;

  public static func Create(system: ref<EdgerunnersStateSystem>) -> ref<EdgerunnersExtractionTickCallback> {
    let cb: ref<EdgerunnersExtractionTickCallback> = new EdgerunnersExtractionTickCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnBadlandsExtractionTick();
    }
  }
}

public class EdgerunnersTriageTickCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersStateSystem>;

  public static func Create(system: ref<EdgerunnersStateSystem>) -> ref<EdgerunnersTriageTickCallback> {
    let cb: ref<EdgerunnersTriageTickCallback> = new EdgerunnersTriageTickCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnCorpoPlazaTriageTick();
    }
  }
}

public class EdgerunnersDavidCountdownCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersStateSystem>;

  public static func Create(system: ref<EdgerunnersStateSystem>) -> ref<EdgerunnersDavidCountdownCallback> {
    let cb: ref<EdgerunnersDavidCountdownCallback> = new EdgerunnersDavidCountdownCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnDavidCountdownTick();
    }
  }
}

public class EdgerunnersKiwiCountdownCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersStateSystem>;

  public static func Create(system: ref<EdgerunnersStateSystem>) -> ref<EdgerunnersKiwiCountdownCallback> {
    let cb: ref<EdgerunnersKiwiCountdownCallback> = new EdgerunnersKiwiCountdownCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnKiwiCountdownTick();
    }
  }
}

public class EdgerunnersFaradaySmsCountdownCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersStateSystem>;

  public static func Create(system: ref<EdgerunnersStateSystem>) -> ref<EdgerunnersFaradaySmsCountdownCallback> {
    let cb: ref<EdgerunnersFaradaySmsCountdownCallback> = new EdgerunnersFaradaySmsCountdownCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnFaradaySmsCountdownTick();
    }
  }
}

public class EdgerunnersFaradayEvacCountdownCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersStateSystem>;

  public static func Create(system: ref<EdgerunnersStateSystem>) -> ref<EdgerunnersFaradayEvacCountdownCallback> {
    let cb: ref<EdgerunnersFaradayEvacCountdownCallback> = new EdgerunnersFaradayEvacCountdownCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnFaradayEvacCountdownTick();
    }
  }
}

public class EdgerunnersReginaLucyWarnCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersStateSystem>;

  public static func Create(system: ref<EdgerunnersStateSystem>) -> ref<EdgerunnersReginaLucyWarnCallback> {
    let cb: ref<EdgerunnersReginaLucyWarnCallback> = new EdgerunnersReginaLucyWarnCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnReginaLucyWarningCountdownTick();
    }
  }
}

public class EdgerunnersRevengeAmbushCooldownCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersStateSystem>;

  public static func Create(system: ref<EdgerunnersStateSystem>) -> ref<EdgerunnersRevengeAmbushCooldownCallback> {
    let cb: ref<EdgerunnersRevengeAmbushCooldownCallback> = new EdgerunnersRevengeAmbushCooldownCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnRevengeAmbushCooldownTick();
    }
  }
}

// =============================================================================
// Core State Machine System (Zero persistent fields; QuestsSystem is sole truth)
// =============================================================================

public class EdgerunnersStateSystem extends ScriptableSystem {

  // Transient runtime handles only (never persistent).
  private let m_sessionInitialized: Bool;
  private let m_isSyncing: Bool;
  private let m_playerAttachedCallbackID: Uint32;

  private let m_extractionDelayID: DelayID;
  private let m_triageDelayID: DelayID;
  private let m_davidCountdownDelayID: DelayID;
  private let m_kiwiCountdownDelayID: DelayID;
  private let m_faradaySmsCountdownDelayID: DelayID;
  private let m_faradayEvacCountdownDelayID: DelayID;
  private let m_reginaLucyWarnCountdownDelayID: DelayID;
  private let m_revengeAmbushCdDelayID: DelayID;

  // QuestsSystem listener handles for Trigger facts only.
  private let m_listenStartExtraction: Uint32;
  private let m_listenOverrideLooted: Uint32;
  private let m_listenExitReached: Uint32;
  private let m_listenStartTriage: Uint32;
  private let m_listenTriageSaveDavid: Uint32;
  private let m_listenTriageSaveRogue: Uint32;
  private let m_listenSmasherEngaged: Uint32;

  // Canonical module-qualified lookup name (must match CET dev harness).
  public static func GetSystemName() -> CName {
    return n"Edgerunners2076.EdgerunnersStateSystem";
  }

  public static func GetInstance(gi: GameInstance) -> ref<EdgerunnersStateSystem> {
    if !GameInstance.IsValid(gi) {
      return null;
    }
    return GameInstance.GetScriptableSystemsContainer(gi).Get(EdgerunnersStateSystem.GetSystemName()) as EdgerunnersStateSystem;
  }

  // ---------------------------------------------------------------------------
  // ScriptableSystem Lifecycle (matches 2.51 final.redscripts public overrides)
  // ---------------------------------------------------------------------------

  public func OnAttach() -> Void {
    this.m_sessionInitialized = false;
    this.m_isSyncing = false;
    this.m_extractionDelayID = GetInvalidDelayID();
    this.m_triageDelayID = GetInvalidDelayID();
    this.m_davidCountdownDelayID = GetInvalidDelayID();
    this.m_kiwiCountdownDelayID = GetInvalidDelayID();
    this.m_faradaySmsCountdownDelayID = GetInvalidDelayID();
    this.m_faradayEvacCountdownDelayID = GetInvalidDelayID();
    this.m_reginaLucyWarnCountdownDelayID = GetInvalidDelayID();
    this.m_revengeAmbushCdDelayID = GetInvalidDelayID();

    let gi: GameInstance = this.GetGameInstance();
    let ps: ref<PlayerSystem> = GameInstance.GetPlayerSystem(gi);
    if IsDefined(ps) {
      this.m_playerAttachedCallbackID = ps.RegisterPlayerPuppetAttachedCallback(this, n"OnPlayerPuppetAttached");
    }

    this.RegisterTriggerListeners();
    this.DebugLog("OnAttach complete; waiting for PlayerPuppet attachment.");
  }

  public func OnDetach() -> Void {
    this.CancelExtractionTimer();
    this.CancelTriageTimer();
    this.CancelDavidCountdownTimer();
    this.CancelKiwiCountdownTimer();
    this.CancelFaradaySmsCountdownTimer();
    this.CancelFaradayEvacCountdownTimer();
    this.CancelReginaLucyWarnCountdownTimer();
    this.CancelRevengeAmbushCooldownTimer();
    this.UnregisterTriggerListeners();

    let gi: GameInstance = this.GetGameInstance();
    let ps: ref<PlayerSystem> = GameInstance.GetPlayerSystem(gi);
    if IsDefined(ps) && this.m_playerAttachedCallbackID != 0u {
      ps.UnregisterPlayerPuppetAttachedCallback(this.m_playerAttachedCallbackID);
    }
    this.m_playerAttachedCallbackID = 0u;
    this.m_sessionInitialized = false;
  }

  public func OnRestored(saveVersion: Int32, gameVersion: Int32) -> Void {
    // Cancel any transient timers from a prior session and re-run initialization once
    // QuestsSystem state is restored for the loaded save.
    this.CancelExtractionTimer();
    this.CancelTriageTimer();
    this.CancelDavidCountdownTimer();
    this.CancelKiwiCountdownTimer();
    this.CancelFaradaySmsCountdownTimer();
    this.CancelFaradayEvacCountdownTimer();
    this.CancelReginaLucyWarnCountdownTimer();
    this.CancelRevengeAmbushCooldownTimer();
    this.m_sessionInitialized = false;

    this.BackfillDavidStatusFacts();
    this.SanitizeCyberspaceEscapeFacts();
    EdgerunnersStateSystem.SyncMikoshiFirstDoneBackfill(this.GetQuestsSystem());
    this.SyncPostMikoshiJohnnySuppression();
    this.SyncDeadRomanceStayDeadState();
    this.SyncOzobStayDeadState();
    this.RestoreCorpoPlazaCrowdDensity();
    if this.GetFact(n"q116_smasher_defeated") >= 1 && this.GetFact(EdgerunnersFacts.SmasherDefeated()) == 0 {
      this.RecordSmasherDeadGlobally();
    }

    let gi: GameInstance = this.GetGameInstance();
    let ps: ref<PlayerSystem> = GameInstance.GetPlayerSystem(gi);
    if IsDefined(ps) && IsDefined(ps.GetLocalPlayerMainGameObject()) {
      this.InitializeSessionState();
    }
  }

  private func BackfillDavidStatusFacts() -> Void {
    if this.GetFact(EdgerunnersFacts.DavidDead()) == 1 && this.GetFact(EdgerunnersFacts.DavidStatus()) == 0 {
      let legacyStatus: Int32 = this.GetFact(EdgerunnersFacts.SmasherAttempted()) == 1 ? 3 : 2;
      this.SetFact(EdgerunnersFacts.DavidStatus(), legacyStatus);
    }
    if this.GetFact(EdgerunnersFacts.DavidStabilized()) == 1
      && this.GetFact(EdgerunnersFacts.DavidDead()) == 0
      && this.GetFact(EdgerunnersFacts.DavidStatus()) < 4 {
      this.SetFact(EdgerunnersFacts.DavidStatus(), 4);
    }
  }

  public func SanitizeCyberspaceEscapeFacts() -> Void {
    if this.GetFact(n"q203_active") == 1
      || this.GetFact(n"q204_active") == 1
      || this.GetFact(EdgerunnersFacts.EpilogueFreeroamRestored()) == 1 {
      if this.GetFact(EdgerunnersFacts.Q116CyberspaceActive()) != 0 {
        this.SetFact(EdgerunnersFacts.Q116CyberspaceActive(), 0);
      }
      if this.GetFact(EdgerunnersFacts.FirstEscapePhase()) >= 6 {
        this.SetFact(EdgerunnersFacts.FirstEscapePhase(), 0);
      }
      if this.GetFact(EdgerunnersFacts.MikoshiChoicePending()) != 0 {
        this.SetFact(EdgerunnersFacts.MikoshiChoicePending(), 0);
      }
      if this.GetFact(EdgerunnersFacts.MikoshiChoice()) != 0 {
        this.SetFact(EdgerunnersFacts.MikoshiChoice(), 0);
      }
    }
  }

  public static func SyncMikoshiFirstDoneBackfill(qs: ref<QuestsSystem>) -> Void {
    if !IsDefined(qs) {
      return;
    }
    if qs.GetFact(EdgerunnersFacts.FirstEscapePhase()) >= 1
      || qs.GetFact(EdgerunnersFacts.Q116CyberspaceActive()) >= 1 {
      return;
    }
    if qs.GetFact(EdgerunnersFacts.MikoshiFirstDone()) == 0 {
      if qs.GetFact(n"q115_done") >= 1
        || qs.GetFact(n"q115_did_it_solo") >= 1
        || qs.GetFact(EdgerunnersFacts.Q203OptOut()) >= 1
        || qs.GetFact(EdgerunnersFacts.Q204OptOut()) >= 1
        || qs.GetFact(EdgerunnersFacts.MikoshiRaidCount()) >= 1 {
        qs.SetFact(EdgerunnersFacts.MikoshiFirstDone(), 1);
      }
    }
  }

  public static func IsModSavingLocked(gi: GameInstance) -> Bool {
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    return IsDefined(stateSys) && stateSys.IsSavingLocked();
  }

  public func IsSavingLocked() -> Bool {
    return this.GetFact(EdgerunnersFacts.BadlandsExtractionActive()) == 1
      || this.GetFact(EdgerunnersFacts.TriageActive()) == 1
      || this.GetFact(EdgerunnersFacts.MitchDowned()) == 1;
  }

  // Verified 2.51 PlayerSystem callback signature.
  public func OnPlayerPuppetAttached(playerPuppet: ref<GameObject>) -> Void {
    if !this.m_sessionInitialized {
      this.InitializeSessionState();
    }
  }

  private func InitializeSessionState() -> Void {
    if this.m_sessionInitialized {
      return;
    }
    this.m_sessionInitialized = true;

    // Seed runtime friendly-fire toggle once from EdgerunnersConfig default (v2 -> true).
    if this.GetFact(EdgerunnersFacts.CfgFriendlyFireInit()) < 2 {
      this.SetFact(EdgerunnersFacts.CfgFriendlyFire(), this.BoolToInt(EdgerunnersConfig.DefaultAllyFriendlyFire()));
      this.SetFact(EdgerunnersFacts.CfgFriendlyFireInit(), 2);
    }

    // Keep legacy Rogue Corpo Plaza deployment fact initialized to 0 (Rogue & Weyland removed from Corpo Plaza).
    if this.GetFact(EdgerunnersFacts.RogueDeployInit()) < 1 {
      this.SetFact(EdgerunnersFacts.RogueDeploy(), 0);
      this.SetFact(EdgerunnersFacts.RogueDeployInit(), 1);
    }

    // Backfill legacy saves before computing derived facts.
    this.BackfillDavidStatusFacts();
    this.SanitizeCyberspaceEscapeFacts();
    EdgerunnersStateSystem.SyncMikoshiFirstDoneBackfill(this.GetQuestsSystem());
    this.SyncPostMikoshiJohnnySuppression();

    // Recompute all derived q115 / credits / Embers trap facts from current state.
    this.SyncRooftopAndCreditsFacts();
    this.SyncDeadRomanceStayDeadState();
    this.SyncOzobStayDeadState();
    this.RestoreCorpoPlazaCrowdDensity();
    if this.GetFact(n"q116_smasher_defeated") >= 1 && this.GetFact(EdgerunnersFacts.SmasherDefeated()) == 0 {
      this.RecordSmasherDeadGlobally();
    }

    // Defensive re-arm: if a save somehow occurred during an active countdown, resume from facts.
    if this.GetFact(EdgerunnersFacts.BadlandsExtractionActive()) == 1
      && this.GetFact(EdgerunnersFacts.ExtractionOutcome()) == EnumInt(EdgerunnersExtractionOutcome.Pending) {
      let remaining: Int32 = this.GetFact(EdgerunnersFacts.ExtractionSecondsLeft());
      if remaining <= 0 {
        this.HandleBadlandsExtractionTimeout();
      } else {
        this.ScheduleNextExtractionTick();
        this.DebugLog(s"Re-armed Badlands extraction countdown with \(remaining)s remaining.");
      }
    }

    if this.GetFact(EdgerunnersFacts.TriageActive()) == 1
      && this.GetFact(EdgerunnersFacts.TriageChoice()) == EnumInt(EdgerunnersTriageChoice.Unset) {
      let triageRemaining: Int32 = this.GetFact(EdgerunnersFacts.TriageSecondsLeft());
      if triageRemaining <= 0 {
        this.HandleCorpoPlazaTriageTimeout();
      } else {
        this.ScheduleNextTriageTick();
        this.DebugLog(s"Re-armed Corpo Plaza triage countdown with \(triageRemaining)s remaining.");
      }
    }

    if this.GetFact(EdgerunnersFacts.DavidCountdownActive()) == 1
      && this.GetFact(EdgerunnersFacts.DavidDead()) == 0
      && this.GetFact(EdgerunnersFacts.SmasherAttempted()) == 0 {
      let davidRem: Int32 = this.GetFact(EdgerunnersFacts.DavidSecondsLeft());
      if davidRem <= 0 {
        this.HandleDavidCountdownExpired();
      } else {
        this.ScheduleNextDavidCountdownTick();
        this.DebugLog(s"Re-armed David 8-minute countdown with \(davidRem)s remaining.");
      }
    }

    if this.GetFact(EdgerunnersFacts.KiwiCountdownActive()) == 1
      && this.GetFact(EdgerunnersFacts.KiwiDead()) == 0
      && this.GetFact(EdgerunnersFacts.KiwiSaved()) == 0
      && this.GetFact(EdgerunnersFacts.KiwiTrackerAccepted()) == 0
      && this.GetFact(EdgerunnersFacts.KiwiTrackerDeclined()) == 0 {
      let kiwiRem: Int32 = this.GetFact(EdgerunnersFacts.KiwiSecondsLeft());
      if kiwiRem <= 0 {
        this.HandleKiwiCountdownExpired();
      } else {
        this.ScheduleNextKiwiCountdownTick();
        this.DebugLog(s"Re-armed Kiwi 4-minute countdown with \(kiwiRem)s remaining.");
      }
    }

    if this.GetFact(EdgerunnersFacts.FaradaySmsTimerActive()) == 1
      && this.GetFact(EdgerunnersFacts.FaradaySmsSent()) == 0 {
      let faradayRem: Int32 = this.GetFact(EdgerunnersFacts.FaradaySmsSecondsLeft());
      if faradayRem <= 0 {
        this.SetFact(EdgerunnersFacts.FaradaySmsTimerActive(), 0);
        this.SetFact(EdgerunnersFacts.FaradaySmsSecondsLeft(), 0);
        let encSysF: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(this.GetGameInstance());
        if IsDefined(encSysF) {
          encSysF.TriggerFaradayBlackmailSmsNow();
        }
      } else {
        this.ScheduleNextFaradaySmsCountdownTick();
        this.DebugLog(s"Re-armed Faraday SMS countdown with \(faradayRem)s remaining.");
      }
    }

    if this.GetFact(EdgerunnersFacts.ReginaLucyWarnActive()) == 1
      && this.GetFact(EdgerunnersFacts.ReginaLucyWarnSent()) == 0 {
      let lucyWarnRem: Int32 = this.GetFact(EdgerunnersFacts.ReginaLucyWarnSecLeft());
      if lucyWarnRem <= 0 {
        this.SetFact(EdgerunnersFacts.ReginaLucyWarnActive(), 0);
        this.SetFact(EdgerunnersFacts.ReginaLucyWarnSecLeft(), 0);
        let encSysL: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(this.GetGameInstance());
        if IsDefined(encSysL) {
          encSysL.TriggerReginaLucyWarningSmsNow();
        }
      } else {
        this.ScheduleNextReginaLucyWarnCountdownTick();
        this.DebugLog(s"Re-armed Regina Lucy warning SMS countdown with \(lucyWarnRem)s remaining.");
      }
    }

    if this.GetFact(EdgerunnersFacts.RevengeAmbushCdActive()) == 1
      && this.GetFact(EdgerunnersFacts.RevengeAmbushDone()) == 0 {
      let revengeCdRem: Int32 = this.GetFact(EdgerunnersFacts.RevengeAmbushCdSec());
      if revengeCdRem <= 0 {
        this.SetFact(EdgerunnersFacts.RevengeAmbushCdActive(), 0);
        this.SetFact(EdgerunnersFacts.RevengeAmbushCdSec(), 0);
      } else {
        this.ScheduleNextRevengeAmbushCooldownTick();
        this.DebugLog(s"Re-armed Revenge Ambush cooldown with \(revengeCdRem)s remaining.");
      }
    }

    if this.GetFact(EdgerunnersFacts.FaradayEvacActive()) != 0
      && this.GetFact(EdgerunnersFacts.FaradayKilled()) == 0
      && this.GetFact(EdgerunnersFacts.FaradayEscaped()) == 0 {
      this.StopFaradayEvacCountdown();
      if this.GetFact(EdgerunnersFacts.CorpoPlazaResolved()) == 1 {
        this.RecordFaradayEscaped();
        this.DebugLog("Recovered mid-evac save after Corpo Plaza resolved -> Faraday escaped.");
      } else {
        this.DebugLog("Cleared orphaned mid-evac countdown on load; Corpo Plaza encounter can re-arm it.");
      }
    }

    this.EnsurePreEncounterCountdownsArmed();
  }

  // Safely arms or self-heals David & Kiwi pre-encounter HUD countdowns on pre-fix /
  // post-motel saves (e.g. poison-pilled Started=1, Active=0, SecondsLeft=0) while
  // strictly respecting terminal death/resolution/active-encounter states.
  public func EnsurePreEncounterCountdownsArmed() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
    let gauntletCleared: Int32 = this.GetFact(EdgerunnersFacts.BadlandsGauntletCleared());
    let kiwiApologySent: Int32 = this.GetFact(EdgerunnersFacts.PostTestKiwiApologySent());
    let extOutcome: Int32 = this.GetFact(EdgerunnersFacts.ExtractionOutcome());
    let kiwiGasActive: Int32 = this.GetFact(EdgerunnersFacts.KiwiGasStationActive());
    let questFailed: Int32 = this.GetFact(EdgerunnersFacts.QuestFailed());
    let smasherAttempted: Int32 = this.GetFact(EdgerunnersFacts.SmasherAttempted());
    let smasherDefeated: Int32 = this.GetFact(EdgerunnersFacts.SmasherDefeated());
    let plazaResolved: Int32 = this.GetFact(EdgerunnersFacts.CorpoPlazaResolved());
    let plazaComplete: Bool = plazaResolved == 1 || (smasherAttempted == 1 && smasherDefeated == 1);
    let fourObjArmed: Bool = kiwiApologySent == 1 || gauntletCleared == 1 || kiwiGasActive == 1 || extOutcome > 0;

    // 1. David 8-minute Corpo Plaza countdown
    if (gauntletCleared == 1 || kiwiApologySent == 1 || extOutcome > 0)
      && this.GetFact(EdgerunnersFacts.DavidDead()) == 0
      && smasherAttempted == 0
      && plazaResolved == 0
      && smasherDefeated == 0
      && questFailed == 0
      && (!IsDefined(encSys) || !encSys.IsCorpoPlazaActive()) {
      let dActive: Int32 = this.GetFact(EdgerunnersFacts.DavidCountdownActive());
      let dStarted: Int32 = this.GetFact(EdgerunnersFacts.DavidCountdownStarted());
      let dSec: Int32 = this.GetFact(EdgerunnersFacts.DavidSecondsLeft());
      let dPct: Int32 = this.GetFact(EdgerunnersFacts.DavidStartingHpPct());
      let dTotalF: Float = Cast<Float>(EdgerunnersConfig.DavidCountdownSeconds());
      if dActive == 0 {
        if dStarted == 0 {
          this.StartDavidCountdown();
        } else if dSec > 0 {
          if dPct <= 0 {
            let calcPctD: Int32 = Max(1, RoundF(EdgerunnersConfig.DavidCountdownStartPercent() * Cast<Float>(dSec) / dTotalF));
            this.SetFact(EdgerunnersFacts.DavidStartingHpPct(), calcPctD);
          }
          this.SetFact(EdgerunnersFacts.DavidCountdownActive(), 1);
          this.ScheduleNextDavidCountdownTick();
          FTLog(s"[Edgerunners2076] Self-healed David countdown active state (sec=\(dSec)).");
        } else {
          this.SetFact(EdgerunnersFacts.DavidCountdownStarted(), 0);
          this.StartDavidCountdown();
          FTLog("[Edgerunners2076] Self-healed poison-pilled David countdown (Started=1, Active=0, SecondsLeft=0 -> restarted 480s).");
        }
      } else if dSec > 0 && dPct <= 0 {
        let calcPctD2: Int32 = Max(1, RoundF(EdgerunnersConfig.DavidCountdownStartPercent() * Cast<Float>(dSec) / dTotalF));
        this.SetFact(EdgerunnersFacts.DavidStartingHpPct(), calcPctD2);
      }
    }

    // 2. Kiwi 4-minute Badlands gas station countdown
    if (kiwiGasActive == 1 || fourObjArmed)
      && this.GetFact(EdgerunnersFacts.KiwiDead()) == 0
      && this.GetFact(EdgerunnersFacts.KiwiSaved()) == 0
      && this.GetFact(EdgerunnersFacts.KiwiTrackerAccepted()) == 0
      && this.GetFact(EdgerunnersFacts.KiwiTrackerDeclined()) == 0
      && !plazaComplete
      && questFailed == 0
      && (!IsDefined(encSys) || !encSys.IsGasStationAmbushRunning()) {
      if kiwiGasActive == 0 {
        this.RecordKiwiGasStationActive();
      }
      let kActive: Int32 = this.GetFact(EdgerunnersFacts.KiwiCountdownActive());
      let kStarted: Int32 = this.GetFact(EdgerunnersFacts.KiwiCountdownStarted());
      let kSec: Int32 = this.GetFact(EdgerunnersFacts.KiwiSecondsLeft());
      let kPct: Int32 = this.GetFact(EdgerunnersFacts.KiwiStartingHpPct());
      let kTotalF: Float = Cast<Float>(EdgerunnersConfig.KiwiCountdownSeconds());
      if kActive == 0 {
        if kStarted == 0 {
          this.StartKiwiCountdown();
        } else if kSec > 0 {
          if kPct <= 0 {
            let calcPctK: Int32 = Max(1, RoundF(EdgerunnersConfig.KiwiCountdownStartPercent() * Cast<Float>(kSec) / kTotalF));
            this.SetFact(EdgerunnersFacts.KiwiStartingHpPct(), calcPctK);
          }
          this.SetFact(EdgerunnersFacts.KiwiCountdownActive(), 1);
          this.ScheduleNextKiwiCountdownTick();
          FTLog(s"[Edgerunners2076] Self-healed Kiwi countdown active state (sec=\(kSec)).");
        } else {
          this.SetFact(EdgerunnersFacts.KiwiCountdownStarted(), 0);
          this.StartKiwiCountdown();
          FTLog("[Edgerunners2076] Self-healed poison-pilled Kiwi countdown (Started=1, Active=0, SecondsLeft=0 -> restarted 240s).");
        }
      } else if kSec > 0 && kPct <= 0 {
        let calcPctK2: Int32 = Max(1, RoundF(EdgerunnersConfig.KiwiCountdownStartPercent() * Cast<Float>(kSec) / kTotalF));
        this.SetFact(EdgerunnersFacts.KiwiStartingHpPct(), calcPctK2);
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Trigger Fact Listener Registration (WolvenKit -> REDscript Boundary)
  // Listeners bind ONLY to Trigger facts—never to derived or self-written facts.
  // ---------------------------------------------------------------------------

  private func RegisterTriggerListeners() -> Void {
    let qs: ref<QuestsSystem> = this.GetQuestsSystem();
    if !IsDefined(qs) {
      return;
    }
    // WOLVENKIT_HOOK: .questphase nodes write 1 to these Trigger facts to drive REDscript.
    this.m_listenStartExtraction = qs.RegisterListener(EdgerunnersFacts.TriggerStartExtraction(), this, n"OnTriggerStartExtraction");
    this.m_listenOverrideLooted = qs.RegisterListener(EdgerunnersFacts.TriggerOverrideLooted(), this, n"OnTriggerOverrideLooted");
    this.m_listenExitReached = qs.RegisterListener(EdgerunnersFacts.TriggerExitReached(), this, n"OnTriggerExitReached");
    this.m_listenStartTriage = qs.RegisterListener(EdgerunnersFacts.TriggerStartTriage(), this, n"OnTriggerStartTriage");
    this.m_listenTriageSaveDavid = qs.RegisterListener(EdgerunnersFacts.TriggerTriageSaveDavid(), this, n"OnTriggerTriageSaveDavid");
    this.m_listenTriageSaveRogue = qs.RegisterListener(EdgerunnersFacts.TriggerTriageSaveRogue(), this, n"OnTriggerTriageSaveRogue");
    this.m_listenSmasherEngaged = qs.RegisterListener(EdgerunnersFacts.TriggerSmasherEngaged(), this, n"OnTriggerSmasherEngaged");
  }

  private func UnregisterTriggerListeners() -> Void {
    let qs: ref<QuestsSystem> = this.GetQuestsSystem();
    if !IsDefined(qs) {
      return;
    }
    if this.m_listenStartExtraction != 0u { qs.UnregisterListener(EdgerunnersFacts.TriggerStartExtraction(), this.m_listenStartExtraction); }
    if this.m_listenOverrideLooted != 0u { qs.UnregisterListener(EdgerunnersFacts.TriggerOverrideLooted(), this.m_listenOverrideLooted); }
    if this.m_listenExitReached != 0u { qs.UnregisterListener(EdgerunnersFacts.TriggerExitReached(), this.m_listenExitReached); }
    if this.m_listenStartTriage != 0u { qs.UnregisterListener(EdgerunnersFacts.TriggerStartTriage(), this.m_listenStartTriage); }
    if this.m_listenTriageSaveDavid != 0u { qs.UnregisterListener(EdgerunnersFacts.TriggerTriageSaveDavid(), this.m_listenTriageSaveDavid); }
    if this.m_listenTriageSaveRogue != 0u { qs.UnregisterListener(EdgerunnersFacts.TriggerTriageSaveRogue(), this.m_listenTriageSaveRogue); }
    if this.m_listenSmasherEngaged != 0u { qs.UnregisterListener(EdgerunnersFacts.TriggerSmasherEngaged(), this.m_listenSmasherEngaged); }

    this.m_listenStartExtraction = 0u;
    this.m_listenOverrideLooted = 0u;
    this.m_listenExitReached = 0u;
    this.m_listenStartTriage = 0u;
    this.m_listenTriageSaveDavid = 0u;
    this.m_listenTriageSaveRogue = 0u;
    this.m_listenSmasherEngaged = 0u;
  }

  // Trigger Callbacks (all accept Int32 per QuestsSystem.RegisterListener contract)
  public func OnTriggerStartExtraction(value: Int32) -> Void {
    if value > 0 {
      this.StartBadlandsExtraction();
    }
  }

  public func OnTriggerOverrideLooted(value: Int32) -> Void {
    if value > 0 {
      this.NotifyOverrideLooted();
    }
  }

  public func OnTriggerExitReached(value: Int32) -> Void {
    if value > 0 {
      this.CompleteBadlandsExtraction();
    }
  }

  public func OnTriggerStartTriage(value: Int32) -> Void {
    if value > 0 {
      this.StartCorpoPlazaTriage();
    }
  }

  public func OnTriggerTriageSaveDavid(value: Int32) -> Void {
    if value > 0 {
      this.ResolveTriageSaveDavid(this.GetFact(EdgerunnersFacts.ImmediateMikoshiPush()) == 1);
    }
  }

  public func OnTriggerTriageSaveRogue(value: Int32) -> Void {
    if value > 0 {
      this.ResolveTriageSaveRogue();
    }
  }

  public func OnTriggerSmasherEngaged(value: Int32) -> Void {
    if value > 0 {
      this.RecordSmasherAttempted();
    }
  }

  // ---------------------------------------------------------------------------
  // 1. Act 1 Split, Badlands Honeypot & Aldecaldo Deployment
  // ---------------------------------------------------------------------------

  public func SetAct1Path(path: EdgerunnersAct1Path) -> Void {
    this.SetFact(EdgerunnersFacts.Act1Path(), EnumInt(path));
    this.DebugLog(s"Act 1 path set to \(EnumInt(path)).");
  }

  public func GetAct1Path() -> EdgerunnersAct1Path {
    let raw: Int32 = this.GetFact(EdgerunnersFacts.Act1Path());
    if raw >= 0 && raw <= 2 {
      return IntEnum<EdgerunnersAct1Path>(raw);
    }
    return EdgerunnersAct1Path.Unset;
  }

  public func RecordHoneypotExposed(via15IntBypass: Bool) -> Void {
    this.SetFact(EdgerunnersFacts.HoneypotExposed(), 1);
    this.SetFact(EdgerunnersFacts.KiwiBreachFailed(), 0);
    if via15IntBypass {
      this.SetFact(EdgerunnersFacts.HoneypotBypass15Int(), 1);
    }
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(this.GetGameInstance());
    if IsDefined(encSys) {
      encSys.RefreshWorldProgressionWatches();
    }
    this.DebugLog(s"Badlands honeypot exposed (15 INT bypass: \(via15IntBypass)).");
  }

  public func RecordKiwiBreachFailed() -> Void {
    this.SetFact(EdgerunnersFacts.HoneypotExposed(), 0);
    this.SetFact(EdgerunnersFacts.HoneypotBypass15Int(), 0);
    this.SetFact(EdgerunnersFacts.KiwiBreachFailed(), 1);
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(this.GetGameInstance());
    if IsDefined(encSys) {
      encSys.RefreshWorldProgressionWatches();
    }
    this.DebugLog("Kiwi shard inspection skipped -> spiked-BD Vik wakeup armed 3-hour post-test delay.");
  }

  public func RecordKiwiGasStationActive() -> Void {
    this.SetFact(EdgerunnersFacts.KiwiGasStationActive(), 1);
    this.DebugLog("Optional Save Kiwi gas station encounter armed.");
  }

  public func RecordKiwiSaved() -> Void {
    this.CancelKiwiCountdownTimer();
    this.SetFact(EdgerunnersFacts.KiwiCountdownActive(), 0);
    this.SetFact(EdgerunnersFacts.KiwiSecondsLeft(), 0);
    this.SetFact(EdgerunnersFacts.KiwiGasStationActive(), 0);
    this.SetFact(EdgerunnersFacts.KiwiSaved(), 1);
    this.DebugLog("Kiwi survived the Badlands gas station ambush.");
  }

  public func RecordKiwiDeath() -> Void {
    if this.GetFact(EdgerunnersFacts.KiwiDead()) == 1 {
      return;
    }
    this.CancelKiwiCountdownTimer();
    this.SetFact(EdgerunnersFacts.KiwiCountdownActive(), 0);
    this.SetFact(EdgerunnersFacts.KiwiStartingHpPct(), 0);
    this.SetFact(EdgerunnersFacts.KiwiSecondsLeft(), 0);
    this.SetFact(EdgerunnersFacts.KiwiGasStationActive(), 0);
    this.SetFact(EdgerunnersFacts.KiwiDead(), 1);
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(this.GetGameInstance());
    if IsDefined(encSys) {
      encSys.OnKiwiDiedInGasStationAmbush();
    }
    this.DebugLog("Kiwi died during the Badlands gas station ambush.");
  }

  public const func IsRebeccaDead() -> Bool {
    return this.GetFact(EdgerunnersFacts.RebeccaDead()) == 1;
  }

  public const func IsLucyDead() -> Bool {
    return this.GetFact(EdgerunnersFacts.LucyDead()) == 1;
  }

  public const func IsMaineDead() -> Bool {
    return this.GetFact(EdgerunnersFacts.MaineDead()) == 1;
  }

  public const func IsDavidDead() -> Bool {
    let status: Int32 = this.GetFact(EdgerunnersFacts.DavidStatus());
    return this.GetFact(EdgerunnersFacts.DavidDead()) == 1 || status == 2 || status == 3;
  }

  public static func IsDavidDead(gi: GameInstance) -> Bool {
    if !GameInstance.IsValid(gi) {
      return false;
    }
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if !IsDefined(qs) {
      return false;
    }
    let status: Int32 = qs.GetFact(EdgerunnersFacts.DavidStatus());
    return qs.GetFact(EdgerunnersFacts.DavidDead()) == 1 || status == 2 || status == 3;
  }

  public func MarkDavidQuestStarted() -> Void {
    if this.GetFact(EdgerunnersFacts.DavidStatus()) == 0 && this.GetFact(EdgerunnersFacts.DavidDead()) == 0 {
      this.SetFact(EdgerunnersFacts.DavidStatus(), 1);
    }
  }

  public static func IsPostMikoshiJohnnySuppressed(gi: GameInstance) -> Bool {
    if !GameInstance.IsValid(gi) {
      return false;
    }
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if !IsDefined(qs) {
      return false;
    }

    // Active-q204 guard strictly scoped to genuinely active vanilla q204 (never during replays or 1st-run escape).
    if qs.GetFact(n"q204_active") == 1
      && qs.GetFact(EdgerunnersFacts.Q204OptOut()) == 0
      && qs.GetFact(EdgerunnersFacts.MikoshiRaidPhase()) == 0
      && qs.GetFact(n"q115_active") == 0
      && qs.GetFact(EdgerunnersFacts.FirstEscapePhase()) == 0 {
      return false;
    }

    // Pre-Mikoshi Johnny possession guard strictly scoped (post-q204 opt-out playable johnny_replacer is protected at Layer 3).
    if qs.GetFact(n"isPlayerPossessedByJohnny") != 0
      && qs.GetFact(EdgerunnersFacts.MikoshiFirstDone()) == 0
      && qs.GetFact(EdgerunnersFacts.FirstEscapePhase()) == 0
      && qs.GetFact(EdgerunnersFacts.Q203OptOut()) == 0
      && qs.GetFact(EdgerunnersFacts.Q204OptOut()) == 0
      && qs.GetFact(n"q203_done") == 0
      && qs.GetFact(n"q204_done") == 0 {
      return false;
    }

    return qs.GetFact(EdgerunnersFacts.Q203OptOut()) >= 1
      || qs.GetFact(EdgerunnersFacts.Q204OptOut()) >= 1
      || qs.GetFact(EdgerunnersFacts.EpilogueFreeroamRestored()) >= 1
      || qs.GetFact(EdgerunnersFacts.MikoshiFirstDone()) >= 1
      || qs.GetFact(EdgerunnersFacts.FirstEscapePhase()) >= 2
      || qs.GetFact(n"q201_done") >= 1
      || qs.GetFact(n"q202_done") >= 1
      || qs.GetFact(n"q203_done") >= 1
      || qs.GetFact(n"q204_done") >= 1;
  }

  public func SyncPostMikoshiJohnnySuppression() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    if EdgerunnersStateSystem.IsPostMikoshiJohnnySuppressed(gi) {
      this.SetFact(n"passenger_johnnyisaway", 1);
      this.SetFact(n"q101_johnny_tour_cancelled", 1);
      let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
      if IsDefined(castSys) {
        castSys.DespawnCastRole(EdgerunnersCastRole.Johnny);
      }
      EdgerunnersMortalitySystem.SweepTrackedJohnnyHolograms(gi);
      this.DisableUncompletedJohnnyQuests();
    }
  }

  public const func IsTierAJohnnyQuestId(questId: String) -> Bool {
    return Equals(questId, "sq031_smack_my_bitch_up")
      || Equals(questId, "sq031_rogue")
      || Equals(questId, "sq031_cinema")
      || Equals(questId, "06_samurai_reunited")
      || Equals(questId, "sq011_johnny")
      || Equals(questId, "sq011_kerry")
      || Equals(questId, "sq011_concert")
      || Equals(questId, "sq032_tapeworm")
      || Equals(questId, "11_johnny_business")
      || Equals(questId, "mq023_bootleg")
      || Equals(questId, "mq018_writer")
      || Equals(questId, "mq019_paparazzi")
      || Equals(questId, "mq017_streetkid")
      || Equals(questId, "mq016_bartmoss")
      || Equals(questId, "mq015_wizardbook")
      || Equals(questId, "mq026_conspiracy")
      || Equals(questId, "mq041_corpo")
      || Equals(questId, "mq042_nomad")
      || Equals(questId, "mq003_orbitals");
  }

  private const func IsTierAJohnnyQuestCompletedByFact(qs: ref<QuestsSystem>, questId: String) -> Bool {
    if !IsDefined(qs) {
      return false;
    }
    if Equals(questId, "sq031_smack_my_bitch_up") {
      return qs.GetFact(n"sq031_cool_metal_fire_done") >= 1
        || qs.GetFact(n"sq031_grayson_killed") >= 1
        || qs.GetFact(n"sq031_done") >= 1;
    }
    if Equals(questId, "sq031_rogue") || Equals(questId, "sq031_cinema") {
      return qs.GetFact(n"sq031_rogue_date_done") >= 1 || qs.GetFact(n"sq031_done") >= 1;
    }
    if Equals(questId, "06_samurai_reunited") {
      return qs.GetFact(n"sq031_samurai_concert_done") >= 1
        || (qs.GetFact(n"sq031_done") >= 1 && qs.GetFact(n"sq011_done") >= 1);
    }
    if Equals(questId, "sq011_johnny") || Equals(questId, "sq011_kerry") {
      return qs.GetFact(n"sq031_kerry_reunion_done") >= 1 || qs.GetFact(n"sq011_done") >= 1;
    }
    if Equals(questId, "sq011_concert") {
      return qs.GetFact(n"sq031_samurai_concert_done") >= 1 || qs.GetFact(n"sq011_done") >= 1;
    }
    if Equals(questId, "sq032_tapeworm") || Equals(questId, "11_johnny_business") {
      return qs.GetFact(n"sq032_done") >= 1 || qs.GetFact(n"sq032_finale_done") >= 1;
    }
    if Equals(questId, "mq018_writer") {
      return qs.GetFact(n"mq018_done") >= 1;
    }
    if Equals(questId, "mq026_conspiracy") {
      return qs.GetFact(n"mq026_done") >= 1;
    }
    return false;
  }

  // Idempotent silent failure of uncompleted Tier-A Johnny quests post-Mikoshi (never fakes *_done facts; never called from QuestTrackerGameController).
  public func DisableUncompletedJohnnyQuests() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = this.GetQuestsSystem();
    if !IsDefined(qs) || !EdgerunnersStateSystem.IsPostMikoshiJohnnySuppressed(gi) {
      return;
    }
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    if !IsDefined(jm) {
      return;
    }

    let ctx: JournalRequestContext;
    ctx.stateFilter.active = true;
    let entries: array<wref<JournalEntry>>;
    jm.GetQuests(ctx, entries);

    let i: Int32 = 0;
    while i < ArraySize(entries) {
      let q: wref<JournalEntry> = entries[i];
      if IsDefined(q) {
        let qid: String = q.GetId();
        if this.IsTierAJohnnyQuestId(qid) {
          let st: gameJournalEntryState = jm.GetEntryState(q);
          if !Equals(st, gameJournalEntryState.Succeeded) && !this.IsTierAJohnnyQuestCompletedByFact(qs, qid) {
            let qHash: Int32 = jm.GetEntryHash(q);
            if qHash != 0 {
              this.UntrackIfEntryOrAncestorTracked(jm, q);
              this.DeactivateJournalDescendants(jm, q, 0, "");
              jm.ChangeEntryStateByHash(Cast<Uint32>(qHash), gameJournalEntryState.Failed, JournalNotifyOption.DoNotNotify);
            }
          }
        }
      }
      i += 1;
    }
  }

  public func RecordRebeccaDeath() -> Void {
    if this.GetFact(EdgerunnersFacts.RebeccaDead()) == 1 {
      return;
    }
    this.SetFact(EdgerunnersFacts.RebeccaDead(), 1);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(this.GetGameInstance());
    if IsDefined(fb) {
      fb.ShowAllyKiaBanner("REBECCA", false);
    }
    this.DebugLog("Rebecca killed in action.");
  }

  public func RecordLucyDeath() -> Void {
    if this.GetFact(EdgerunnersFacts.LucyDead()) == 1 {
      return;
    }
    this.SetFact(EdgerunnersFacts.LucyDead(), 1);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(this.GetGameInstance());
    if IsDefined(fb) {
      fb.ShowAllyKiaBanner("LUCY", false);
    }
    this.DebugLog("Lucy killed in action.");
  }

  public func RecordMaineDeath() -> Void {
    if this.GetFact(EdgerunnersFacts.MaineDead()) == 1 {
      return;
    }
    this.SetFact(EdgerunnersFacts.MaineDead(), 1);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(this.GetGameInstance());
    if IsDefined(fb) {
      fb.ShowAllyKiaBanner("MAINE", false);
    }
    this.DebugLog("Maine killed in action.");
  }

  public func RecordSteveDeath() -> Void {
    if this.GetFact(EdgerunnersFacts.SteveDead()) == 1 {
      return;
    }
    this.SetFact(EdgerunnersFacts.SteveDead(), 1);
    this.DebugLog("Recorded Steve death (edgerunners_steve_dead=1).");
  }

  public func RecordFalcoDeath() -> Void {
    if this.GetFact(EdgerunnersFacts.FalcoDead()) == 1 {
      return;
    }
    this.SetFact(EdgerunnersFacts.FalcoDead(), 1);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(this.GetGameInstance());
    if IsDefined(fb) {
      fb.ShowAllyKiaBanner("FALCO", false);
    }
    this.DebugLog("Falco killed in action.");
  }

  public func RecordKiwiTrackerDecision(accepted: Bool) -> Void {
    this.SetFact(EdgerunnersFacts.KiwiGasStationActive(), 0);
    if accepted {
      this.SetFact(EdgerunnersFacts.KiwiTrackerAccepted(), 1);
      this.SetFact(EdgerunnersFacts.KiwiTrackerDeclined(), 0);
      this.GrantKiwiTrackingShardIfLoaded();
    } else {
      this.SetFact(EdgerunnersFacts.KiwiTrackerAccepted(), 0);
      this.SetFact(EdgerunnersFacts.KiwiTrackerDeclined(), 1);
    }
    this.DebugLog(s"Kiwi tracking shard decision recorded: accepted=\(accepted).");
  }

  private func GrantKiwiTrackingShardIfLoaded() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let ps: ref<PlayerSystem> = GameInstance.GetPlayerSystem(gi);
    let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(gi);
    if !IsDefined(ps) || !IsDefined(ts) {
      return;
    }
    let player: ref<GameObject> = ps.GetLocalPlayerMainGameObject();
    if !IsDefined(player) {
      return;
    }
    let shardTdbid: TweakDBID = t"Items.Edgerunners2076_KiwiTrackingShard";
    if IsDefined(TweakDBInterface.GetItemRecord(shardTdbid)) {
      let shardID: ItemID = ItemID.FromTDBID(shardTdbid);
      if ts.GetItemQuantity(player, shardID) <= 0 {
        ts.GiveItem(player, shardID, 1);
      }
    }
  }

  public func RecordBadlandsGauntletCleared() -> Void {
    this.SetFact(EdgerunnersFacts.BadlandsGauntletCleared(), 1);
    this.DebugLog("Badlands Arasaka + MaxTac double-gauntlet cleared.");
  }

  public func SetAldecaldoDeployment(deploy: EdgerunnersAldecaldoDeployment) -> Void {
    this.SetFact(EdgerunnersFacts.AldecaldoDeploy(), EnumInt(deploy));
    this.DebugLog(s"Aldecaldo deployment set to \(EnumInt(deploy)).");
  }

  public func GetAldecaldoDeployment() -> EdgerunnersAldecaldoDeployment {
    let raw: Int32 = this.GetFact(EdgerunnersFacts.AldecaldoDeploy());
    if raw >= 0 && raw <= 2 {
      return IntEnum<EdgerunnersAldecaldoDeployment>(raw);
    }
    return EdgerunnersAldecaldoDeployment.None;
  }

  public func IsAllyFriendlyFireEnabled() -> Bool {
    return this.GetFact(EdgerunnersFacts.CfgFriendlyFire()) == 1;
  }

  public func SetAllyFriendlyFireEnabled(enabled: Bool) -> Void {
    this.SetFact(EdgerunnersFacts.CfgFriendlyFire(), this.BoolToInt(enabled));
    this.SetFact(EdgerunnersFacts.CfgFriendlyFireInit(), 2);
    this.DebugLog(s"Ally friendly fire set to \(enabled).");
  }

  // ---------------------------------------------------------------------------
  // 2. Badlands 2-Minute Unmarked Extraction Gamble (Idempotent First-Outcome-Wins)
  // ---------------------------------------------------------------------------

  // WOLVENKIT_HOOK: Triggered via edgerunners_trigger_start_extraction when MaxTac is wiped.
  // Do NOT run a parallel .questphase TimeLimit node; REDscript owns this 120s clock.
  public func StartBadlandsExtraction() -> Void {
    if this.GetFact(EdgerunnersFacts.ExtractionOutcome()) != EnumInt(EdgerunnersExtractionOutcome.Pending) {
      return;
    }
    if this.GetFact(EdgerunnersFacts.BadlandsExtractionActive()) == 1 {
      return;
    }

    let duration: Int32 = EdgerunnersConfig.BadlandsExtractionSeconds();
    this.SetFact(EdgerunnersFacts.BadlandsGauntletCleared(), 1);
    this.SetFact(EdgerunnersFacts.BadlandsExtractionActive(), 1);
    this.SetFact(EdgerunnersFacts.ExtractionSecondsLeft(), duration);
    this.SetFact(EdgerunnersFacts.BadlandsContainerLocked(), 0);
    this.SetFact(EdgerunnersFacts.GhostPingActive(), 0);

    this.ScheduleNextExtractionTick();
    let feedback: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(this.GetGameInstance());
    if IsDefined(feedback) {
      feedback.ShowExtractionStartBanner(duration);
    }
    this.DebugLog(s"Badlands extraction started (\(duration)s). Container unlocked; no map pin.");
  }

  // WOLVENKIT_HOOK: Triggered via edgerunners_trigger_override_looted when V loots the
  // persistent Badlands LootContainer holding Cyberskeleton Limiter Override & Apex Counter-ICE.
  public func NotifyOverrideLooted() -> Void {
    if this.GetFact(EdgerunnersFacts.OverridePickedUp()) == 1 || this.GetFact(EdgerunnersFacts.BadlandsContainerLocked()) == 1 {
      return;
    }

    this.SetFact(EdgerunnersFacts.OverridePickedUp(), 1);
    this.GrantOverrideQuestItemsIfLoaded();
    this.DebugLog("Prototype Immunoblocker & Apex Counter-ICE looted.");
  }

  private func GrantOverrideQuestItemsIfLoaded() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let ps: ref<PlayerSystem> = GameInstance.GetPlayerSystem(gi);
    let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(gi);
    if !IsDefined(ps) || !IsDefined(ts) {
      return;
    }
    let player: ref<GameObject> = ps.GetLocalPlayerMainGameObject();
    if !IsDefined(player) {
      return;
    }

    let overrideTdbid: TweakDBID = t"Items.Edgerunners2076_CyberskeletonLimiterOverride";
    if IsDefined(TweakDBInterface.GetItemRecord(overrideTdbid)) {
      let overrideID: ItemID = ItemID.FromTDBID(overrideTdbid);
      if ts.GetItemQuantity(player, overrideID) == 0 {
        ts.GiveItem(player, overrideID, 1);
      }
    }

    let daemonTdbid: TweakDBID = t"Items.Edgerunners2076_ApexCounterICEDaemon";
    if IsDefined(TweakDBInterface.GetItemRecord(daemonTdbid)) {
      let daemonID: ItemID = ItemID.FromTDBID(daemonTdbid);
      if ts.GetItemQuantity(player, daemonID) == 0 {
        ts.GiveItem(player, daemonID, 1);
      }
    }
  }

  private func RemoveOverrideQuestItemsIfPresent() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let ps: ref<PlayerSystem> = GameInstance.GetPlayerSystem(gi);
    let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(gi);
    if !IsDefined(ps) || !IsDefined(ts) {
      return;
    }
    let player: ref<GameObject> = ps.GetLocalPlayerMainGameObject();
    if !IsDefined(player) {
      return;
    }

    let overrideTdbid: TweakDBID = t"Items.Edgerunners2076_CyberskeletonLimiterOverride";
    if IsDefined(TweakDBInterface.GetItemRecord(overrideTdbid)) {
      let overrideID: ItemID = ItemID.FromTDBID(overrideTdbid);
      let qty1: Int32 = ts.GetItemQuantity(player, overrideID);
      if qty1 > 0 {
        ts.RemoveItem(player, overrideID, qty1);
      }
    }

    let daemonTdbid: TweakDBID = t"Items.Edgerunners2076_ApexCounterICEDaemon";
    if IsDefined(TweakDBInterface.GetItemRecord(daemonTdbid)) {
      let daemonID: ItemID = ItemID.FromTDBID(daemonTdbid);
      let qty2: Int32 = ts.GetItemQuantity(player, daemonID);
      if qty2 > 0 {
        ts.RemoveItem(player, daemonID, qty2);
      }
    }

    let kiwiShardTdbid: TweakDBID = t"Items.Edgerunners2076_KiwiTrackingShard";
    if IsDefined(TweakDBInterface.GetItemRecord(kiwiShardTdbid)) {
      let kiwiShardID: ItemID = ItemID.FromTDBID(kiwiShardTdbid);
      let qty3: Int32 = ts.GetItemQuantity(player, kiwiShardID);
      if qty3 > 0 {
        ts.RemoveItem(player, kiwiShardID, qty3);
      }
    }
  }

  // WOLVENKIT_HOOK: Triggered via edgerunners_trigger_exit_reached when V reaches the
  // Badlands exit vehicle TriggerArea before 0:00.
  public func CompleteBadlandsExtraction() -> Void {
    if this.GetFact(EdgerunnersFacts.ExtractionOutcome()) != EnumInt(EdgerunnersExtractionOutcome.Pending) {
      return;
    }

    this.CancelExtractionTimer();
    this.SetFact(EdgerunnersFacts.BadlandsExtractionActive(), 0);
    this.SetFact(EdgerunnersFacts.ExtractionSecondsLeft(), 0);
    this.SetFact(EdgerunnersFacts.BadlandsContainerLocked(), 1);

    let outcome: EdgerunnersExtractionOutcome;
    if this.GetFact(EdgerunnersFacts.OverridePickedUp()) == 1 {
      outcome = EdgerunnersExtractionOutcome.LootedAndExtracted;
      this.SetFact(EdgerunnersFacts.ExtractionOutcome(), EnumInt(outcome));
      this.DebugLog("Extraction Outcome 1: Looted & extracted before 0:00.");
    } else {
      outcome = EdgerunnersExtractionOutcome.ExtractedWithoutLoot;
      this.SetFact(EdgerunnersFacts.OverridePickedUp(), 0);
      this.SetFact(EdgerunnersFacts.ExtractionOutcome(), EnumInt(outcome));
      this.DebugLog("Extraction Outcome 2: Extracted without override; container permanently disabled.");
    }

    let feedback: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(this.GetGameInstance());
    if IsDefined(feedback) {
      feedback.ShowExtractionOutcomeBanner(outcome);
    }
    this.SyncRooftopAndCreditsFacts();
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(this.GetGameInstance());
    if IsDefined(encSys) {
      encSys.OnBadlandsExtractionFinished(false);
    }
  }

  public func OnBadlandsExtractionTick() -> Void {
    this.m_extractionDelayID = GetInvalidDelayID();

    if this.GetFact(EdgerunnersFacts.ExtractionOutcome()) != EnumInt(EdgerunnersExtractionOutcome.Pending) {
      return;
    }
    if this.GetFact(EdgerunnersFacts.BadlandsExtractionActive()) == 0 {
      return;
    }

    let nextSeconds: Int32 = this.GetFact(EdgerunnersFacts.ExtractionSecondsLeft()) - 1;
    if nextSeconds <= 0 {
      this.HandleBadlandsExtractionTimeout();
      return;
    }

    this.SetFact(EdgerunnersFacts.ExtractionSecondsLeft(), nextSeconds);
    if nextSeconds == 60 || nextSeconds == 30 || nextSeconds == 15 || nextSeconds == 10 || nextSeconds <= 5 {
      let feedback: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(this.GetGameInstance());
      if IsDefined(feedback) {
        feedback.ShowExtractionCountdownBanner(nextSeconds);
      }
    }
    this.ScheduleNextExtractionTick();
  }

  private func HandleBadlandsExtractionTimeout() -> Void {
    if this.GetFact(EdgerunnersFacts.ExtractionOutcome()) != EnumInt(EdgerunnersExtractionOutcome.Pending) {
      return;
    }

    this.CancelExtractionTimer();
    this.SetFact(EdgerunnersFacts.ExtractionSecondsLeft(), 0);
    this.SetFact(EdgerunnersFacts.BadlandsExtractionActive(), 0);
    this.SetFact(EdgerunnersFacts.BadlandsContainerLocked(), 1);
    this.SetFact(EdgerunnersFacts.ExtractionOutcome(), EnumInt(EdgerunnersExtractionOutcome.TimedOut));
    this.SetFact(EdgerunnersFacts.QuestFailed(), 1);

    // WOLVENKIT_HOOK: .questphase observes edgerunners_extraction_outcome == 3 /
    // edgerunners_quest_failed == 1 to play Lucy's flatline SMS/holo fallout and fail the rescue branch.
    let feedback: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(this.GetGameInstance());
    if IsDefined(feedback) {
      feedback.ShowExtractionOutcomeBanner(EdgerunnersExtractionOutcome.TimedOut);
    }
    this.SyncRooftopAndCreditsFacts();
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(this.GetGameInstance());
    if IsDefined(encSys) {
      encSys.OnBadlandsExtractionFinished(true);
    }
    this.DebugLog("Extraction Outcome 3: Timer expired (0:00). Quest failed; container locked.");
  }

  public func GetExtractionTimeRemaining() -> Int32 {
    return this.GetFact(EdgerunnersFacts.ExtractionSecondsLeft());
  }

  public func GetExtractionOutcome() -> EdgerunnersExtractionOutcome {
    let raw: Int32 = this.GetFact(EdgerunnersFacts.ExtractionOutcome());
    if raw >= 0 && raw <= 3 {
      return IntEnum<EdgerunnersExtractionOutcome>(raw);
    }
    return EdgerunnersExtractionOutcome.Pending;
  }

  // Called during the Corpo Plaza Smasher fight when V attempts to stabilize David.
  // Returns true if David is stabilized (override looted & rescue not failed).
  // Returns false and activates the 5.0 km Badlands ghost ping ONLY if V extracted without looting.
  public func RequestDavidStabilization() -> Bool {
    if this.GetFact(EdgerunnersFacts.DavidDead()) == 1 {
      this.DebugLog("David stabilization denied (David is already dead).");
      return false;
    }
    let questFailed: Int32 = this.GetFact(EdgerunnersFacts.QuestFailed());
    let hasOverride: Int32 = this.GetFact(EdgerunnersFacts.OverridePickedUp());
    let outcome: Int32 = this.GetFact(EdgerunnersFacts.ExtractionOutcome());

    if hasOverride == 1 && questFailed == 0 {
      this.SetFact(EdgerunnersFacts.DavidStabilized(), 1);
      if this.GetFact(EdgerunnersFacts.DavidDead()) == 0 {
        this.SetFact(EdgerunnersFacts.DavidStatus(), 4);
      }
      this.SetFact(EdgerunnersFacts.GhostPingActive(), 0);
      this.SyncRooftopAndCreditsFacts();
      this.DebugLog("David stabilized using Cyberskeleton Limiter Override & Apex Counter-ICE.");
      return true;
    }

    if outcome == EnumInt(EdgerunnersExtractionOutcome.ExtractedWithoutLoot) && questFailed == 0 {
      // WOLVENKIT_HOOK: .questphase observes edgerunners_ghost_ping_active == 1 to activate
      // the dormant journal map pin pointing 5.0 km back to the disabled Badlands container.
      this.SetFact(EdgerunnersFacts.GhostPingActive(), 1);
      let gi: GameInstance = this.GetGameInstance();
      let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
      if IsDefined(encSys) {
        encSys.ActivateGhostPingMappin();
      }
      let feedback: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
      if IsDefined(feedback) {
        feedback.ShowGhostPingAlert();
      }
      this.DebugLog(s"No override in inventory after Badlands exit: armed \(EdgerunnersConfig.BadlandsGhostPingDistanceKm()) km ghost ping.");
      return false;
    }

    // Extraction never completed or rescue failed on timeout -> do not arm ghost ping.
    this.DebugLog("David stabilization denied (rescue failed or extraction incomplete; ghost ping not armed).");
    return false;
  }

  // ---------------------------------------------------------------------------
  // 3. Mortal Allies & Casualty Tracking
  // ---------------------------------------------------------------------------

  public func SetAllyDowned(ally: EdgerunnersAllyId, downed: Bool) -> Void {
    let val: Int32 = this.BoolToInt(downed);
    if Equals(ally, EdgerunnersAllyId.Mitch) {
      this.SetFact(EdgerunnersFacts.MitchDowned(), val);
    }
  }

  public func RecordAllyRescued(ally: EdgerunnersAllyId) -> Void {
    this.SetAllyDowned(ally, false);
    this.DebugLog(s"Ally \(EnumInt(ally)) rescued within bleed-out window.");
  }

  public func RecordAllyDeath(ally: EdgerunnersAllyId) -> Void {
    if (Equals(ally, EdgerunnersAllyId.Panam) || Equals(ally, EdgerunnersAllyId.Mitch))
      && this.GetFact(EdgerunnersFacts.CfgMortalRomancesOff()) != 0 {
      return;
    }
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(this.GetGameInstance());
    if Equals(ally, EdgerunnersAllyId.Panam) {
      if IsDefined(castSys) { castSys.KillCastRole(EdgerunnersCastRole.Panam); }
      this.RecordRomanceDeath(EdgerunnersRomanceId.Panam);
      this.DebugLog("Panam died -> The Star locked out in q115; credits voicemail suppressed.");
    } else if Equals(ally, EdgerunnersAllyId.Mitch) {
      this.SetFact(EdgerunnersFacts.MitchDowned(), 0);
      this.SetFact(EdgerunnersFacts.MitchDead(), 1);
      if IsDefined(castSys) { castSys.KillCastRole(EdgerunnersCastRole.Mitch); }
      this.SyncRooftopAndCreditsFacts();
      this.DebugLog("Mitch died -> The Star locked out in q115; credits voicemail suppressed.");
    } else if Equals(ally, EdgerunnersAllyId.Rogue) {
      this.RecordRogueDeath();
    } else if Equals(ally, EdgerunnersAllyId.Weyland) {
      this.RecordWeylandCrashDeath();
    }
  }

  public func RecordPanamDeath() -> Void {
    this.RecordAllyDeath(EdgerunnersAllyId.Panam);
  }

  public func RecordMitchDeath() -> Void {
    this.RecordAllyDeath(EdgerunnersAllyId.Mitch);
  }

  // ---------------------------------------------------------------------------
  // 3B. Non-Essential Romance Interests (Option B): Permanent Death, Quest-Fail & Stay-Dead
  // ---------------------------------------------------------------------------

  public static func GetRomanceDeathFact(romance: EdgerunnersRomanceId) -> CName {
    if Equals(romance, EdgerunnersRomanceId.Panam) { return EdgerunnersFacts.PanamDead(); }
    if Equals(romance, EdgerunnersRomanceId.Judy) { return EdgerunnersFacts.JudyDead(); }
    if Equals(romance, EdgerunnersRomanceId.River) { return EdgerunnersFacts.RiverDead(); }
    return EdgerunnersFacts.KerryDead();
  }

  public static func ResolveRomanceByContactId(contactId: String, out romance: EdgerunnersRomanceId) -> Bool {
    let lower: String = StrLower(contactId);
    if Equals(lower, "panam") {
      romance = EdgerunnersRomanceId.Panam;
      return true;
    }
    if Equals(lower, "judy") {
      romance = EdgerunnersRomanceId.Judy;
      return true;
    }
    if Equals(lower, "river_ward") {
      romance = EdgerunnersRomanceId.River;
      return true;
    }
    if Equals(lower, "kerry_eurodyne") {
      romance = EdgerunnersRomanceId.Kerry;
      return true;
    }
    return false;
  }

  public const func IsRomanceDead(romance: EdgerunnersRomanceId) -> Bool {
    return this.GetFact(EdgerunnersStateSystem.GetRomanceDeathFact(romance)) == 1;
  }

  public static func IsRomanceDeadStatic(gi: GameInstance, romance: EdgerunnersRomanceId) -> Bool {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if !IsDefined(qs) {
      return false;
    }
    return qs.GetFact(EdgerunnersStateSystem.GetRomanceDeathFact(romance)) == 1;
  }

  public static func IsDeadRomanceContactId(gi: GameInstance, contactId: String) -> Bool {
    let lower: String = StrLower(contactId);
    if (Equals(lower, "ozob") || StrContains(lower, "ozob"))
      && EdgerunnersStateSystem.IsOzobDeadStatic(gi) {
      return true;
    }
    let romance: EdgerunnersRomanceId;
    if !EdgerunnersStateSystem.ResolveRomanceByContactId(contactId, romance) {
      return false;
    }
    return EdgerunnersStateSystem.IsRomanceDeadStatic(gi, romance);
  }

  public static func IsAnyRomanceDeadStatic(gi: GameInstance) -> Bool {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if !IsDefined(qs) {
      return false;
    }
    return qs.GetFact(EdgerunnersFacts.PanamDead()) == 1
      || qs.GetFact(EdgerunnersFacts.JudyDead()) == 1
      || qs.GetFact(EdgerunnersFacts.RiverDead()) == 1
      || qs.GetFact(EdgerunnersFacts.KerryDead()) == 1;
  }

  public static func IsAnyLivingRomanceActiveInMq055Static(gi: GameInstance) -> Bool {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if !IsDefined(qs) {
      return false;
    }
    if qs.GetFact(EdgerunnersFacts.PanamDead()) == 0
      && (qs.GetFact(n"mq055_panam") >= 1 || qs.GetFact(n"mq055_01_panam_active") >= 1) {
      return true;
    }
    if qs.GetFact(EdgerunnersFacts.JudyDead()) == 0
      && (qs.GetFact(n"mq055_judy") >= 1 || qs.GetFact(n"mq055_01_judy_active") >= 1) {
      return true;
    }
    if qs.GetFact(EdgerunnersFacts.RiverDead()) == 0
      && (qs.GetFact(n"mq055_river") >= 1 || qs.GetFact(n"mq055_01_river_active") >= 1) {
      return true;
    }
    if qs.GetFact(EdgerunnersFacts.KerryDead()) == 0
      && (qs.GetFact(n"mq055_kerry") >= 1 || qs.GetFact(n"mq055_01_kerry_active") >= 1) {
      return true;
    }
    return false;
  }

  public func RecordRomanceDeath(romance: EdgerunnersRomanceId) -> Void {
    if this.GetFact(EdgerunnersFacts.CfgMortalRomancesOff()) != 0 {
      return;
    }
    let fact: CName = EdgerunnersStateSystem.GetRomanceDeathFact(romance);
    if this.GetFact(fact) == 1 {
      return;
    }
    // Pre-death snapshot (origValue + 1, so 0 = no snapshot) before SyncDeadRomanceStayDeadState zeroes lover facts.
    if Equals(romance, EdgerunnersRomanceId.Panam) && this.GetFact(EdgerunnersFacts.SnapPanamLover()) == 0 {
      this.SetFact(EdgerunnersFacts.SnapPanamLover(), this.GetFact(n"sq027_panam_lover") + 1);
    } else if Equals(romance, EdgerunnersRomanceId.Judy) && this.GetFact(EdgerunnersFacts.SnapJudyLover()) == 0 {
      this.SetFact(EdgerunnersFacts.SnapJudyLover(), this.GetFact(n"sq030_judy_lover") + 1);
    } else if Equals(romance, EdgerunnersRomanceId.River) && this.GetFact(EdgerunnersFacts.SnapRiverLover()) == 0 {
      this.SetFact(EdgerunnersFacts.SnapRiverLover(), this.GetFact(n"sq029_river_lover") + 1);
    } else if Equals(romance, EdgerunnersRomanceId.Kerry) && this.GetFact(EdgerunnersFacts.SnapKerryRel()) == 0 {
      this.SetFact(EdgerunnersFacts.SnapKerryRel(), this.GetFact(n"sq028_kerry_relationship") + 1);
    }
    this.SetFact(fact, 1);

    if Equals(romance, EdgerunnersRomanceId.Panam) {
      this.SyncRooftopAndCreditsFacts();
    }

    this.SyncDeadRomanceStayDeadState();
    let failedAny: Bool = this.FailActiveQuestsForRomance(romance);

    let gi: GameInstance = this.GetGameInstance();
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if failedAny && IsDefined(fb) {
      fb.CleanupRomanceQuestFailRestrictions();
    }

    // Morrowind severed-thread warning banner: fire ONLY when Panam dies with q104_done != 1
    // OR Judy dies with q105_done != 1.
    if IsDefined(fb) {
      if Equals(romance, EdgerunnersRomanceId.Panam) && this.GetFact(n"q104_done") != 1 {
        fb.ShowSeveredThreadBanner(EdgerunnersRomanceId.Panam);
      } else if Equals(romance, EdgerunnersRomanceId.Judy) && this.GetFact(n"q105_done") != 1 {
        fb.ShowSeveredThreadBanner(EdgerunnersRomanceId.Judy);
      }
    }

    this.DebugLog(s"Recorded permanent romance death (\(EnumInt(romance))); failedActiveQuests=\(failedAny).");
  }

  public const func MatchesRomanceQuestId(romance: EdgerunnersRomanceId, questId: String) -> Bool {
    if Equals(romance, EdgerunnersRomanceId.Panam) {
      return Equals(questId, "q103_warhead")
        || Equals(questId, "q104_01_sabotage")
        || Equals(questId, "q104_02_av_chase")
        || Equals(questId, "q114_01_nomad_initiation")
        || Equals(questId, "q114_02_maglev_line_assault")
        || Equals(questId, "q114_03_attack_on_arasaka_tower")
        || Equals(questId, "q202_nomads")
        || Equals(questId, "sq004_riders_on_the_storm")
        || Equals(questId, "sq027_01_basilisk_convoy")
        || Equals(questId, "sq027_02_raffen_shiv_attack");
    }
    if Equals(romance, EdgerunnersRomanceId.Judy) {
      return Equals(questId, "q004_braindance")
        || Equals(questId, "q105_dollhouse")
        || Equals(questId, "q105_02_jigjig")
        || Equals(questId, "q105_03_braindance_studio")
        || Equals(questId, "q105_04_judys")
        || Equals(questId, "sq026_01_suicide")
        || Equals(questId, "sq026_02_maiko")
        || Equals(questId, "sq026_03_pizza")
        || Equals(questId, "sq026_04_hiromi")
        || Equals(questId, "sq030_judy_romance");
    }
    if Equals(romance, EdgerunnersRomanceId.River) {
      // Explicitly excludes sq006_dream_on (Peralez quest).
      return Equals(questId, "sq012_lost_girl")
        || Equals(questId, "sq021_sick_dreams")
        || Equals(questId, "sq029_sobchak_romance");
    }
    return Equals(questId, "sq011_johnny")
      || Equals(questId, "sq011_kerry")
      || Equals(questId, "sq011_concert")
      || Equals(questId, "sq017_kerry")
      || Equals(questId, "sq017_01_riot_club")
      || Equals(questId, "sq017_02_lounge")
      || Equals(questId, "sq028_kerry_romance");
  }

  private func UntrackIfEntryOrAncestorTracked(jm: ref<JournalManager>, targetEntry: wref<JournalEntry>) -> Void {
    if !IsDefined(jm) || !IsDefined(targetEntry) {
      return;
    }
    if jm.IsEntryTracked(targetEntry) {
      jm.UntrackEntry();
      return;
    }
    let targetHash: Int32 = jm.GetEntryHash(targetEntry);
    if targetHash == 0 {
      return;
    }
    let cur: wref<JournalEntry> = jm.GetTrackedEntry();
    let hops: Int32 = 0;
    while IsDefined(cur) && hops < 6 {
      if jm.GetEntryHash(cur) == targetHash {
        jm.UntrackEntry();
        return;
      }
      cur = jm.GetParentEntry(cur);
      hops += 1;
    }
  }

  private func DeactivateJournalDescendants(jm: ref<JournalManager>, parent: wref<JournalEntry>, depth: Int32, onlyPrefix: String) -> Void {
    if !IsDefined(jm) || !IsDefined(parent) || depth > 4 {
      return;
    }
    let filter: JournalRequestStateFilter;
    filter.active = true;
    let children: array<wref<JournalEntry>>;
    jm.GetChildren(parent, filter, children);
    let i: Int32 = 0;
    while i < ArraySize(children) {
      let child: wref<JournalEntry> = children[i];
      if IsDefined(child) {
        let matchPrefix: Bool = Equals(onlyPrefix, "") || StrContains(StrLower(child.GetId()), onlyPrefix);
        this.DeactivateJournalDescendants(jm, child, depth + 1, matchPrefix ? "" : onlyPrefix);
        if matchPrefix {
          this.UntrackIfEntryOrAncestorTracked(jm, child);
          let chHash: Int32 = jm.GetEntryHash(child);
          if chHash != 0 {
            jm.ChangeEntryStateByHash(Cast<Uint32>(chHash), gameJournalEntryState.Inactive, JournalNotifyOption.DoNotNotify);
          }
        }
      }
      i += 1;
    }
  }

  // Idempotent active quest-fail sweep (never invoked synchronously inside QuestTrackerGameController).
  public func FailActiveQuestsForRomance(romance: EdgerunnersRomanceId) -> Bool {
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(this.GetGameInstance());
    if !IsDefined(jm) {
      return false;
    }
    let ctx: JournalRequestContext;
    ctx.stateFilter.active = true;
    let entries: array<wref<JournalEntry>>;
    jm.GetQuests(ctx, entries);

    let failedAny: Bool = false;
    let i: Int32 = 0;
    while i < ArraySize(entries) {
      let q: wref<JournalEntry> = entries[i];
      if IsDefined(q) && this.MatchesRomanceQuestId(romance, q.GetId()) {
        let qHash: Int32 = jm.GetEntryHash(q);
        if qHash != 0 {
          this.UntrackIfEntryOrAncestorTracked(jm, q);
          this.DeactivateJournalDescendants(jm, q, 0, "");
          jm.ChangeEntryStateByHash(Cast<Uint32>(qHash), gameJournalEntryState.Failed, JournalNotifyOption.Notify);
          failedAny = true;
        }
      }
      i += 1;
    }
    return failedAny;
  }

  private func SuppressDeadContactMq055Conversation(jm: ref<JournalManager>, contactId: String, convId: String) -> Void {
    if !IsDefined(jm) {
      return;
    }
    let conv: wref<JournalEntry> = jm.GetEntryByString(s"contacts/\(contactId)/\(convId)", "gameJournalPhoneConversation");
    if !IsDefined(conv) {
      return;
    }
    let filter: JournalRequestStateFilter;
    filter.active = true;
    let children: array<wref<JournalEntry>>;
    jm.GetChildren(conv, filter, children);
    let i: Int32 = 0;
    while i < ArraySize(children) {
      let msg: wref<JournalEntry> = children[i];
      if IsDefined(msg) {
        jm.SetEntryVisited(msg, true);
        let msgHash: Int32 = jm.GetEntryHash(msg);
        if msgHash != 0 {
          jm.ChangeEntryStateByHash(Cast<Uint32>(msgHash), gameJournalEntryState.Inactive, JournalNotifyOption.DoNotNotify);
        }
      }
      i += 1;
    }
    jm.SetEntryVisited(conv, true);
  }

  // Idempotent per-lover stay-dead & mq055 cleanup (invoked on death and save load).
  public func SyncDeadRomanceStayDeadState() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    let panamDead: Bool = this.GetFact(EdgerunnersFacts.PanamDead()) == 1;
    let judyDead: Bool = this.GetFact(EdgerunnersFacts.JudyDead()) == 1;
    let riverDead: Bool = this.GetFact(EdgerunnersFacts.RiverDead()) == 1;
    let kerryDead: Bool = this.GetFact(EdgerunnersFacts.KerryDead()) == 1;

    if !panamDead && !judyDead && !riverDead && !kerryDead {
      return;
    }

    if panamDead {
      this.SetFact(n"sq027_panam_lover", 0);
      this.SetFact(n"mq055_panam", 0);
      this.SetFact(n"mq055_01_panam_active", 0);
      this.SuppressDeadContactMq055Conversation(jm, "panam", "mq055_invite");
      this.SuppressDeadContactMq055Conversation(jm, "panam", "mq055_gift");
    }
    if judyDead {
      this.SetFact(n"sq030_judy_lover", 0);
      this.SetFact(n"mq055_judy", 0);
      this.SetFact(n"mq055_01_judy_active", 0);
      this.SuppressDeadContactMq055Conversation(jm, "judy", "mq055_invite");
      this.SuppressDeadContactMq055Conversation(jm, "judy", "mq055_gift");
    }
    if riverDead {
      this.SetFact(n"sq029_river_lover", 0);
      this.SetFact(n"mq055_river", 0);
      this.SetFact(n"mq055_01_river_active", 0);
      this.SuppressDeadContactMq055Conversation(jm, "river_ward", "mq055_invite");
      this.SuppressDeadContactMq055Conversation(jm, "river_ward", "mq055_gift");
    }
    if kerryDead {
      this.SetFact(n"sq028_kerry_relationship", 0);
      this.SetFact(n"mq055_kerry", 0);
      this.SetFact(n"mq055_01_kerry_active", 0);
      this.SuppressDeadContactMq055Conversation(jm, "kerry_eurodyne", "mq055_invite");
      this.SuppressDeadContactMq055Conversation(jm, "kerry_eurodyne", "mq055_gift");
    }

    let mq055Quest: wref<JournalEntry> = IsDefined(jm)
      ? jm.GetEntryByString("quests/minor_quest/mq055_romance_apartment", "gameJournalQuest")
      : null;

    if !EdgerunnersStateSystem.IsAnyLivingRomanceActiveInMq055Static(gi) {
      this.SetFact(n"mq055_active", 0);
      this.SetFact(n"mq055_01_active", 0);
      if IsDefined(jm) && IsDefined(mq055Quest) {
        let state: gameJournalEntryState = jm.GetEntryState(mq055Quest);
        if Equals(state, gameJournalEntryState.Active) {
          this.UntrackIfEntryOrAncestorTracked(jm, mq055Quest);
          this.DeactivateJournalDescendants(jm, mq055Quest, 0, "");
          let qHash: Int32 = jm.GetEntryHash(mq055Quest);
          if qHash != 0 {
            jm.ChangeEntryStateByHash(Cast<Uint32>(qHash), gameJournalEntryState.Inactive, JournalNotifyOption.DoNotNotify);
          }
        }
      }
    } else if IsDefined(jm) && IsDefined(mq055Quest) {
      // A living lover's hangout is active: deactivate ONLY dead lovers' mq055 objectives.
      if panamDead { this.DeactivateJournalDescendants(jm, mq055Quest, 0, "panam_"); }
      if judyDead { this.DeactivateJournalDescendants(jm, mq055Quest, 0, "judy_"); }
      if riverDead { this.DeactivateJournalDescendants(jm, mq055Quest, 0, "river_"); }
      if kerryDead { this.DeactivateJournalDescendants(jm, mq055Quest, 0, "kerry_"); }
    }
  }

  public const func IsOzobDead() -> Bool {
    return this.GetFact(EdgerunnersFacts.OzobDead()) == 1;
  }

  public static func IsOzobDeadStatic(gi: GameInstance) -> Bool {
    if !GameInstance.IsValid(gi) {
      return false;
    }
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    return IsDefined(qs) && qs.GetFact(EdgerunnersFacts.OzobDead()) == 1;
  }

  public func RecordOzobDeath() -> Void {
    if this.GetFact(EdgerunnersFacts.CfgMortalRomancesOff()) != 0 {
      return;
    }
    if this.GetFact(EdgerunnersFacts.OzobDead()) == 1 {
      this.SyncOzobStayDeadState();
      return;
    }
    // Pre-death snapshot (origValue + 1, so 0 = no snapshot) before Ozob stay-dead wipes vanilla/romance facts.
    if this.GetFact(EdgerunnersFacts.SnapOzobMq035Done()) == 0 {
      this.SetFact(EdgerunnersFacts.SnapOzobMq035Done(), this.GetFact(n"mq035_done") + 1);
    }
    if this.GetFact(EdgerunnersFacts.SnapOzobMq025Exploded()) == 0 {
      this.SetFact(EdgerunnersFacts.SnapOzobMq025Exploded(), this.GetFact(n"mq025_ozob_exploded") + 1);
    }
    if this.GetFact(EdgerunnersFacts.SnapOzobRomanceActive()) == 0 {
      this.SetFact(EdgerunnersFacts.SnapOzobRomanceActive(), this.GetFact(EdgerunnersFacts.OzobRomanceActive()) + 1);
    }
    if this.GetFact(EdgerunnersFacts.SnapOzobHangoutStage()) == 0 {
      this.SetFact(EdgerunnersFacts.SnapOzobHangoutStage(), this.GetFact(EdgerunnersFacts.OzobHangoutStage()) + 1);
    }
    this.SetFact(EdgerunnersFacts.OzobDead(), 1);
    this.SetFact(n"mq025_ozob_exploded", 1);
    this.SetFact(n"mq035_done", 1);
    this.SetFact(n"mq035_ow_despawn", 1);
    this.SetFact(EdgerunnersFacts.OzobRomanceActive(), 0);
    this.SetFact(EdgerunnersFacts.OzobHangoutStage(), 0);
    this.SetFact(EdgerunnersFacts.OzobAptIdx(), -1);
    this.SetFact(EdgerunnersFacts.OzobCdSet(), 0);
    this.SetFact(EdgerunnersFacts.OzobCdDay(), 0);
    this.SetFact(EdgerunnersFacts.OzobCdSec(), 0);
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(this.GetGameInstance());
    if IsDefined(encSys) {
      encSys.OnOzobDiedCleanup();
    }
    this.SyncOzobStayDeadState();
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(this.GetGameInstance());
    if IsDefined(fb) {
      fb.ShowAllyKiaBanner("OZOB", false);
    }
    this.DebugLog("Ozob died -> persisted edgerunners_ozob_dead=1 + mq025/mq035 stay-dead facts + failed Ozob romance hangout.");
  }

  private func ForceFailOrHideJournalEntry(jm: ref<JournalManager>, path: String, className: String, failIfActive: Bool) -> Void {
    if !IsDefined(jm) {
      return;
    }
    let entry: wref<JournalEntry> = jm.GetEntryByString(path, className);
    if !IsDefined(entry) {
      return;
    }
    let state: gameJournalEntryState = jm.GetEntryState(entry);
    if Equals(state, gameJournalEntryState.Active) {
      this.UntrackIfEntryOrAncestorTracked(jm, entry);
      let targetState: gameJournalEntryState = failIfActive ? gameJournalEntryState.Failed : gameJournalEntryState.Inactive;
      jm.ChangeEntryState(path, className, targetState, JournalNotifyOption.DoNotNotify);
    } else if !failIfActive && !Equals(state, gameJournalEntryState.Inactive) {
      jm.ChangeEntryState(path, className, gameJournalEntryState.Inactive, JournalNotifyOption.DoNotNotify);
    }
  }

  public func SyncOzobStayDeadState() -> Void {
    if this.GetFact(EdgerunnersFacts.OzobDead()) != 1 {
      return;
    }
    this.SetFact(n"mq025_ozob_exploded", 1);
    this.SetFact(n"mq035_done", 1);
    this.SetFact(n"mq035_ow_despawn", 1);
    this.SetFact(EdgerunnersFacts.OzobRomanceActive(), 0);
    this.SetFact(EdgerunnersFacts.OzobHangoutStage(), 0);
    this.SetFact(EdgerunnersFacts.OzobAptIdx(), -1);
    this.SetFact(EdgerunnersFacts.OzobCdSet(), 0);
    this.SetFact(EdgerunnersFacts.OzobCdDay(), 0);
    this.SetFact(EdgerunnersFacts.OzobCdSec(), 0);

    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(this.GetGameInstance());
    if IsDefined(encSys) {
      encSys.OnOzobDiedCleanup();
    }

    let jm: ref<JournalManager> = GameInstance.GetJournalManager(this.GetGameInstance());
    if !IsDefined(jm) {
      return;
    }

    // Fail/hide Beat on the Brat: Pacifica + sub-objectives + finder + POI.
    this.ForceFailOrHideJournalEntry(jm, "quests/minor_quest/mq025_06_pacifica/pacifica/06_talk_announcer", "gameJournalQuestObjective", true);
    this.ForceFailOrHideJournalEntry(jm, "quests/minor_quest/mq025_06_pacifica/pacifica/06_talk_ozob", "gameJournalQuestObjective", true);
    this.ForceFailOrHideJournalEntry(jm, "quests/minor_quest/mq025_06_pacifica/pacifica/06_pacifica_fight", "gameJournalQuestObjective", true);
    this.ForceFailOrHideJournalEntry(jm, "quests/minor_quest/mq025_06_pacifica/pacifica/06_fight_ozob", "gameJournalQuestObjective", true);
    this.ForceFailOrHideJournalEntry(jm, "quests/minor_quest/mq025_06_pacifica", "gameJournalQuest", true);
    this.ForceFailOrHideJournalEntry(jm, "quests/minor_quest/mq025_psycho_brawl/find_fights/find_pacifica", "gameJournalQuestObjective", false);
    this.ForceFailOrHideJournalEntry(jm, "points_of_interest/minor_quests/mq025_pacifica_start", "gameJournalPointOfInterestMappin", false);

    // Fail/hide Send in the Clowns (mq035_ozob) + sub-objectives.
    this.ForceFailOrHideJournalEntry(jm, "quests/minor_quest/mq035_ozob/mq035_ozob/00_call_ozob", "gameJournalQuestObjective", true);
    this.ForceFailOrHideJournalEntry(jm, "quests/minor_quest/mq035_ozob/mq035_ozob/02_meet_ozob", "gameJournalQuestObjective", true);
    this.ForceFailOrHideJournalEntry(jm, "quests/minor_quest/mq035_ozob/mq035_ozob/03_drive_to_casino", "gameJournalQuestObjective", true);
    this.ForceFailOrHideJournalEntry(jm, "quests/minor_quest/mq035_ozob/mq035_ozob/04_wait", "gameJournalQuestObjective", true);
    this.ForceFailOrHideJournalEntry(jm, "quests/minor_quest/mq035_ozob/mq035_ozob/05_drive_to_ambush", "gameJournalQuestObjective", true);
    this.ForceFailOrHideJournalEntry(jm, "quests/minor_quest/mq035_ozob/mq035_ozob/06_kill_enemies", "gameJournalQuestObjective", true);
    this.ForceFailOrHideJournalEntry(jm, "quests/minor_quest/mq035_ozob/mq035_ozob/07_talk_ozob", "gameJournalQuestObjective", true);
    this.ForceFailOrHideJournalEntry(jm, "quests/minor_quest/mq035_ozob/mq035_ozob/wait_for_ozob_to_get_in_car", "gameJournalQuestObjective", true);
    this.ForceFailOrHideJournalEntry(jm, "quests/minor_quest/mq035_ozob/mq035_ozob/return_to_car", "gameJournalQuestObjective", true);
    this.ForceFailOrHideJournalEntry(jm, "quests/minor_quest/mq035_ozob/mq035_ozob/honk", "gameJournalQuestObjective", true);
    this.ForceFailOrHideJournalEntry(jm, "quests/minor_quest/mq035_ozob", "gameJournalQuest", true);

    // Fail/hide Ozob Romance apartment hangout quest + sub-objectives.
    this.ForceFailOrHideJournalEntry(jm, "quests/side_quest/edgerunners_ozob_hangout/phase_hangout/01_head_to_apartment", "gameJournalQuestObjective", true);
    this.ForceFailOrHideJournalEntry(jm, "quests/side_quest/edgerunners_ozob_hangout/phase_hangout/02_hangout_ozob", "gameJournalQuestObjective", true);
    this.ForceFailOrHideJournalEntry(jm, "quests/side_quest/edgerunners_ozob_hangout", "gameJournalQuest", true);

    // Deactivate Ozob Romance SMS conversation/choices and hide Ozob phone contact.
    this.ForceFailOrHideJournalEntry(jm, "contacts/ozob/edgerunners_ozob_romance/ch_ozob_invite_reply/reply_ozob_come_over", "gameJournalPhoneChoiceEntry", false);
    this.ForceFailOrHideJournalEntry(jm, "contacts/ozob/edgerunners_ozob_romance/ch_ozob_invite_reply/reply_ozob_not_now", "gameJournalPhoneChoiceEntry", false);
    this.ForceFailOrHideJournalEntry(jm, "contacts/ozob/edgerunners_ozob_romance/ch_ozob_invite_reply", "gameJournalPhoneChoiceGroup", false);
    this.ForceFailOrHideJournalEntry(jm, "contacts/ozob/edgerunners_ozob_romance/msg_ozob_invite", "gameJournalPhoneMessage", false);
    this.ForceFailOrHideJournalEntry(jm, "contacts/ozob/edgerunners_ozob_romance/msg_ozob_on_my_way", "gameJournalPhoneMessage", false);
    this.ForceFailOrHideJournalEntry(jm, "contacts/ozob/edgerunners_ozob_romance/msg_ozob_raincheck", "gameJournalPhoneMessage", false);
    this.ForceFailOrHideJournalEntry(jm, "contacts/ozob/edgerunners_ozob_romance/msg_ozob_followup", "gameJournalPhoneMessage", false);
    this.ForceFailOrHideJournalEntry(jm, "contacts/ozob/edgerunners_ozob_romance", "gameJournalPhoneConversation", false);
    this.ForceFailOrHideJournalEntry(jm, "contacts/ozob", "gameJournalContact", false);
  }

  private func ReactivateJournalEntryIfInactive(jm: ref<JournalManager>, path: String, className: String) -> Void {
    if !IsDefined(jm) {
      return;
    }
    let entry: wref<JournalEntry> = jm.GetEntryByString(path, className);
    if !IsDefined(entry) {
      return;
    }
    if Equals(jm.GetEntryState(entry), gameJournalEntryState.Inactive) {
      jm.ChangeEntryState(path, className, gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
    }
  }

  // Called when the player disables Mortal Romances & Key NPCs in the apartment config terminal.
  // Restores pre-death romance/Ozob snapshots (when available), clears death flags, and re-syncs
  // rooftop/credits facts so romances & Mitch can respawn via vanilla/mod spawners.
  public func ResurrectDeadRomancesAndKeyNpcs() -> Void {
    let snapPanam: Int32 = this.GetFact(EdgerunnersFacts.SnapPanamLover());
    if snapPanam > 0 {
      this.SetFact(n"sq027_panam_lover", snapPanam - 1);
      this.SetFact(EdgerunnersFacts.SnapPanamLover(), 0);
    }
    let snapJudy: Int32 = this.GetFact(EdgerunnersFacts.SnapJudyLover());
    if snapJudy > 0 {
      this.SetFact(n"sq030_judy_lover", snapJudy - 1);
      this.SetFact(EdgerunnersFacts.SnapJudyLover(), 0);
    }
    let snapRiver: Int32 = this.GetFact(EdgerunnersFacts.SnapRiverLover());
    if snapRiver > 0 {
      this.SetFact(n"sq029_river_lover", snapRiver - 1);
      this.SetFact(EdgerunnersFacts.SnapRiverLover(), 0);
    }
    let snapKerry: Int32 = this.GetFact(EdgerunnersFacts.SnapKerryRel());
    if snapKerry > 0 {
      this.SetFact(n"sq028_kerry_relationship", snapKerry - 1);
      this.SetFact(EdgerunnersFacts.SnapKerryRel(), 0);
    }

    if this.GetFact(EdgerunnersFacts.OzobDead()) == 1 {
      let snapMq035: Int32 = this.GetFact(EdgerunnersFacts.SnapOzobMq035Done());
      if snapMq035 > 0 {
        this.SetFact(n"mq035_done", snapMq035 - 1);
        this.SetFact(EdgerunnersFacts.SnapOzobMq035Done(), 0);
      }
      let snapExpl: Int32 = this.GetFact(EdgerunnersFacts.SnapOzobMq025Exploded());
      if snapExpl > 0 {
        this.SetFact(n"mq025_ozob_exploded", snapExpl - 1);
        this.SetFact(EdgerunnersFacts.SnapOzobMq025Exploded(), 0);
      } else {
        this.SetFact(n"mq025_ozob_exploded", 0);
      }
      let snapRom: Int32 = this.GetFact(EdgerunnersFacts.SnapOzobRomanceActive());
      if snapRom > 0 {
        this.SetFact(EdgerunnersFacts.OzobRomanceActive(), snapRom - 1);
        this.SetFact(EdgerunnersFacts.SnapOzobRomanceActive(), 0);
      }
      let snapStage: Int32 = this.GetFact(EdgerunnersFacts.SnapOzobHangoutStage());
      if snapStage > 0 {
        this.SetFact(EdgerunnersFacts.OzobHangoutStage(), snapStage - 1);
        this.SetFact(EdgerunnersFacts.SnapOzobHangoutStage(), 0);
      }
      this.SetFact(n"mq035_ow_despawn", 0);
      let jm: ref<JournalManager> = GameInstance.GetJournalManager(this.GetGameInstance());
      if IsDefined(jm) {
        this.ReactivateJournalEntryIfInactive(jm, "contacts/ozob", "gameJournalContact");
        this.ReactivateJournalEntryIfInactive(jm, "contacts/ozob/edgerunners_ozob_romance", "gameJournalPhoneConversation");
      }
    }

    this.SetFact(EdgerunnersFacts.PanamDead(), 0);
    this.SetFact(EdgerunnersFacts.JudyDead(), 0);
    this.SetFact(EdgerunnersFacts.RiverDead(), 0);
    this.SetFact(EdgerunnersFacts.KerryDead(), 0);
    this.SetFact(EdgerunnersFacts.MitchDead(), 0);
    this.SetFact(EdgerunnersFacts.MitchDowned(), 0);
    this.SetFact(EdgerunnersFacts.MitchBleedoutSec(), 0);
    this.SetFact(EdgerunnersFacts.OzobDead(), 0);
    this.SyncRooftopAndCreditsFacts();
    this.DebugLog("ResurrectDeadRomancesAndKeyNpcs: cleared dead flags and restored pre-death snapshots.");
  }

  public func RecordWeylandCrashDeath() -> Void {
    this.SetFact(EdgerunnersFacts.WeylandDead(), 1);
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(this.GetGameInstance());
    if IsDefined(castSys) { castSys.KillCastRole(EdgerunnersCastRole.Weyland); }
    this.SyncRooftopAndCreditsFacts();
    this.DebugLog("Crispin Weyland killed in Rogue's AV crash.");
  }

  // Rogue's death immediately triggers Johnny's rage Relic seizure and locks out The Sun + Reaper.
  public func RecordRogueDeath() -> Void {
    if this.GetFact(EdgerunnersFacts.RogueDead()) == 1 {
      return;
    }
    this.SetFact(EdgerunnersFacts.RogueDead(), 1);
    this.SetFact(EdgerunnersFacts.RelicSeizureActive(), 1);
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(this.GetGameInstance());
    if IsDefined(castSys) { castSys.KillCastRole(EdgerunnersCastRole.Rogue); }
    // WOLVENKIT_HOOK: .scene / Phase 2 gameplay hook observes edgerunners_relic_seizure_active == 1
    // to drop V to one knee and lock weapons while Smasher executes David.
    let feedback: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(this.GetGameInstance());
    if IsDefined(feedback) {
      feedback.TriggerRelicSeizure(EdgerunnersConfig.RelicSeizureLockoutSeconds());
    }
    this.SyncRooftopAndCreditsFacts();
    this.DebugLog("Rogue died -> Relic seizure triggered; The Sun and (Don't Fear) The Reaper locked out.");
  }

  public func ClearRelicSeizure() -> Void {
    this.SetFact(EdgerunnersFacts.RelicSeizureActive(), 0);
  }

  public func RecordDavidDeath() -> Void {
    this.RecordDavidDeathWithCause(false);
  }

  public func RecordDavidDeathWithCause(fromCountdown: Bool) -> Void {
    if this.GetFact(EdgerunnersFacts.DavidDead()) == 1 {
      return;
    }
    this.CancelDavidCountdownTimer();
    this.SetFact(EdgerunnersFacts.DavidCountdownActive(), 0);
    this.CancelFaradaySmsCountdownTimer();
    this.CancelFaradayEvacCountdownTimer();
    this.SetFact(EdgerunnersFacts.FaradaySmsTimerActive(), 0);
    this.SetFact(EdgerunnersFacts.FaradaySmsSecondsLeft(), 0);
    this.SetFact(EdgerunnersFacts.DavidDead(), 1);
    if fromCountdown {
      this.SetFact(EdgerunnersFacts.DavidStatus(), 2);
    } else if this.GetFact(EdgerunnersFacts.DavidStatus()) != 2 {
      this.SetFact(EdgerunnersFacts.DavidStatus(), 3);
    }
    let gi: GameInstance = this.GetGameInstance();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    if IsDefined(castSys) { castSys.KillCastRole(EdgerunnersCastRole.David); }
    this.SyncRooftopAndCreditsFacts();
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
    if IsDefined(encSys) {
      encSys.OnDavidDied();
    }
    this.DebugLog(s"David Martinez died (fromCountdown=\(fromCountdown)).");
  }

  public func StartDavidCountdown() -> Void {
    this.MarkDavidQuestStarted();
    if this.GetFact(EdgerunnersFacts.DavidCountdownStarted()) == 1
      || this.GetFact(EdgerunnersFacts.DavidDead()) == 1
      || this.GetFact(EdgerunnersFacts.SmasherAttempted()) == 1 {
      return;
    }
    let totalSec: Int32 = EdgerunnersConfig.DavidCountdownSeconds();
    let startPct: Int32 = RoundF(EdgerunnersConfig.DavidCountdownStartPercent());
    this.SetFact(EdgerunnersFacts.DavidCountdownStarted(), 1);
    this.SetFact(EdgerunnersFacts.DavidCountdownActive(), 1);
    this.SetFact(EdgerunnersFacts.DavidStartingHpPct(), startPct);
    this.SetFact(EdgerunnersFacts.DavidSecondsLeft(), totalSec);
    this.ScheduleNextDavidCountdownTick();
    this.DebugLog(s"Started David 8-minute countdown (\(totalSec)s, \(startPct)% -> 0%).");
  }

  public func OnDavidCountdownTick() -> Void {
    this.m_davidCountdownDelayID = GetInvalidDelayID();
    if this.GetFact(EdgerunnersFacts.DavidCountdownActive()) == 0
      || this.GetFact(EdgerunnersFacts.DavidDead()) == 1
      || this.GetFact(EdgerunnersFacts.SmasherAttempted()) == 1 {
      return;
    }
    let rem: Int32 = this.GetFact(EdgerunnersFacts.DavidSecondsLeft()) - 1;
    if rem <= 0 {
      this.SetFact(EdgerunnersFacts.DavidStartingHpPct(), 0);
      this.SetFact(EdgerunnersFacts.DavidSecondsLeft(), 0);
      this.HandleDavidCountdownExpired();
      return;
    }
    let totalF: Float = Cast<Float>(EdgerunnersConfig.DavidCountdownSeconds());
    let rawPct: Float = EdgerunnersConfig.DavidCountdownStartPercent() * Cast<Float>(rem) / totalF;
    let pctInt: Int32 = Max(1, RoundF(rawPct));
    this.SetFact(EdgerunnersFacts.DavidStartingHpPct(), pctInt);
    this.SetFact(EdgerunnersFacts.DavidSecondsLeft(), rem);
    this.ScheduleNextDavidCountdownTick();
  }

  private func HandleDavidCountdownExpired() -> Void {
    this.CancelDavidCountdownTimer();
    this.SetFact(EdgerunnersFacts.DavidCountdownActive(), 0);
    this.SetFact(EdgerunnersFacts.DavidStartingHpPct(), 0);
    this.SetFact(EdgerunnersFacts.DavidSecondsLeft(), 0);
    if this.GetFact(EdgerunnersFacts.SmasherAttempted()) == 1 || this.GetFact(EdgerunnersFacts.DavidDead()) == 1 {
      return;
    }
    this.RecordDavidDeathWithCause(true);
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(this.GetGameInstance());
    if IsDefined(encSys) {
      encSys.OnDavidCountdownExpired();
    }
    this.DebugLog("David 8-minute countdown expired -> 0% HP, Save David failed, Falco loose-ends SMS scheduled.");
  }

  public func FreezeDavidCountdownForCorpoPlaza() -> Float {
    this.CancelDavidCountdownTimer();
    let wasActive: Bool = this.GetFact(EdgerunnersFacts.DavidCountdownActive()) == 1;
    let started: Bool = this.GetFact(EdgerunnersFacts.DavidCountdownStarted()) == 1;
    this.SetFact(EdgerunnersFacts.DavidCountdownActive(), 0);
    if wasActive {
      let rem: Int32 = this.GetFact(EdgerunnersFacts.DavidSecondsLeft());
      let totalF: Float = Cast<Float>(EdgerunnersConfig.DavidCountdownSeconds());
      let exactPct: Float = ClampF(EdgerunnersConfig.DavidCountdownStartPercent() * Cast<Float>(rem) / totalF, 1.0, EdgerunnersConfig.DavidCountdownStartPercent());
      this.SetFact(EdgerunnersFacts.DavidStartingHpPct(), Max(1, RoundF(exactPct)));
      return exactPct;
    }
    if started {
      let savedPct: Int32 = this.GetFact(EdgerunnersFacts.DavidStartingHpPct());
      if savedPct > 0 {
        return ClampF(Cast<Float>(savedPct), 1.0, EdgerunnersConfig.DavidCountdownStartPercent());
      }
    }
    return EdgerunnersConfig.DavidCountdownStartPercent();
  }

  public func FastForwardDavidCountdown(targetSeconds: Int32) -> Void {
    if this.GetFact(EdgerunnersFacts.DavidDead()) == 1 || this.GetFact(EdgerunnersFacts.SmasherAttempted()) == 1 {
      return;
    }
    let clamped: Int32 = Clamp(targetSeconds, 1, EdgerunnersConfig.DavidCountdownSeconds());
    let totalF: Float = Cast<Float>(EdgerunnersConfig.DavidCountdownSeconds());
    let pctInt: Int32 = Max(1, RoundF(EdgerunnersConfig.DavidCountdownStartPercent() * Cast<Float>(clamped) / totalF));
    this.SetFact(EdgerunnersFacts.DavidCountdownStarted(), 1);
    this.SetFact(EdgerunnersFacts.DavidCountdownActive(), 1);
    this.SetFact(EdgerunnersFacts.DavidStartingHpPct(), pctInt);
    this.SetFact(EdgerunnersFacts.DavidSecondsLeft(), clamped);
    this.ScheduleNextDavidCountdownTick();
    this.DebugLog(s"Fast-forwarded David countdown to \(clamped)s (\(pctInt)%).");
  }

  public func StartKiwiCountdown() -> Void {
    if this.GetFact(EdgerunnersFacts.KiwiCountdownStarted()) == 1
      || this.GetFact(EdgerunnersFacts.KiwiDead()) == 1
      || this.GetFact(EdgerunnersFacts.KiwiSaved()) == 1
      || this.GetFact(EdgerunnersFacts.KiwiTrackerAccepted()) == 1
      || this.GetFact(EdgerunnersFacts.KiwiTrackerDeclined()) == 1 {
      return;
    }
    let totalSec: Int32 = EdgerunnersConfig.KiwiCountdownSeconds();
    let startPct: Int32 = RoundF(EdgerunnersConfig.KiwiCountdownStartPercent());
    this.SetFact(EdgerunnersFacts.KiwiCountdownStarted(), 1);
    this.SetFact(EdgerunnersFacts.KiwiCountdownActive(), 1);
    this.SetFact(EdgerunnersFacts.KiwiStartingHpPct(), startPct);
    this.SetFact(EdgerunnersFacts.KiwiSecondsLeft(), totalSec);
    this.ScheduleNextKiwiCountdownTick();
    this.DebugLog(s"Started Kiwi 4-minute countdown (\(totalSec)s, \(startPct)% -> 0%).");
  }

  public func OnKiwiCountdownTick() -> Void {
    this.m_kiwiCountdownDelayID = GetInvalidDelayID();
    if this.GetFact(EdgerunnersFacts.KiwiCountdownActive()) == 0
      || this.GetFact(EdgerunnersFacts.KiwiDead()) == 1
      || this.GetFact(EdgerunnersFacts.KiwiSaved()) == 1
      || this.GetFact(EdgerunnersFacts.KiwiTrackerAccepted()) == 1
      || this.GetFact(EdgerunnersFacts.KiwiTrackerDeclined()) == 1 {
      return;
    }
    let rem: Int32 = this.GetFact(EdgerunnersFacts.KiwiSecondsLeft()) - 1;
    if rem <= 0 {
      this.SetFact(EdgerunnersFacts.KiwiStartingHpPct(), 0);
      this.SetFact(EdgerunnersFacts.KiwiSecondsLeft(), 0);
      this.HandleKiwiCountdownExpired();
      return;
    }
    let totalF: Float = Cast<Float>(EdgerunnersConfig.KiwiCountdownSeconds());
    let rawPct: Float = EdgerunnersConfig.KiwiCountdownStartPercent() * Cast<Float>(rem) / totalF;
    let pctInt: Int32 = Max(1, RoundF(rawPct));
    this.SetFact(EdgerunnersFacts.KiwiStartingHpPct(), pctInt);
    this.SetFact(EdgerunnersFacts.KiwiSecondsLeft(), rem);
    this.ScheduleNextKiwiCountdownTick();
  }

  private func HandleKiwiCountdownExpired() -> Void {
    this.CancelKiwiCountdownTimer();
    this.SetFact(EdgerunnersFacts.KiwiCountdownActive(), 0);
    this.SetFact(EdgerunnersFacts.KiwiStartingHpPct(), 0);
    this.SetFact(EdgerunnersFacts.KiwiSecondsLeft(), 0);
    if this.GetFact(EdgerunnersFacts.KiwiDead()) == 1
      || this.GetFact(EdgerunnersFacts.KiwiSaved()) == 1
      || this.GetFact(EdgerunnersFacts.KiwiTrackerAccepted()) == 1
      || this.GetFact(EdgerunnersFacts.KiwiTrackerDeclined()) == 1 {
      return;
    }
    // Fail 03b_save_kiwi with JournalNotifyOption.Notify BEFORE RecordKiwiDeath() syncs journal with DoNotNotify.
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(this.GetGameInstance());
    if IsDefined(encSys) {
      encSys.OnKiwiCountdownExpired();
    }
    this.RecordKiwiDeath();
    this.DebugLog("Kiwi 4-minute countdown expired -> 0% HP, Save Kiwi failed.");
  }

  public func FreezeKiwiCountdownForGasStation() -> Float {
    this.CancelKiwiCountdownTimer();
    let wasActive: Bool = this.GetFact(EdgerunnersFacts.KiwiCountdownActive()) == 1;
    let started: Bool = this.GetFact(EdgerunnersFacts.KiwiCountdownStarted()) == 1;
    this.SetFact(EdgerunnersFacts.KiwiCountdownActive(), 0);
    if wasActive {
      let rem: Int32 = this.GetFact(EdgerunnersFacts.KiwiSecondsLeft());
      let totalF: Float = Cast<Float>(EdgerunnersConfig.KiwiCountdownSeconds());
      let exactPct: Float = ClampF(EdgerunnersConfig.KiwiCountdownStartPercent() * Cast<Float>(rem) / totalF, 1.0, EdgerunnersConfig.KiwiCountdownStartPercent());
      this.SetFact(EdgerunnersFacts.KiwiStartingHpPct(), Max(1, RoundF(exactPct)));
      return exactPct;
    }
    if started {
      let savedPct: Int32 = this.GetFact(EdgerunnersFacts.KiwiStartingHpPct());
      if savedPct > 0 {
        return ClampF(Cast<Float>(savedPct), 1.0, EdgerunnersConfig.KiwiCountdownStartPercent());
      }
    }
    return EdgerunnersConfig.KiwiCountdownStartPercent();
  }

  public func FastForwardKiwiCountdown(targetSeconds: Int32) -> Void {
    if this.GetFact(EdgerunnersFacts.KiwiDead()) == 1
      || this.GetFact(EdgerunnersFacts.KiwiSaved()) == 1
      || this.GetFact(EdgerunnersFacts.KiwiTrackerAccepted()) == 1
      || this.GetFact(EdgerunnersFacts.KiwiTrackerDeclined()) == 1 {
      return;
    }
    let clamped: Int32 = Clamp(targetSeconds, 1, EdgerunnersConfig.KiwiCountdownSeconds());
    let totalF: Float = Cast<Float>(EdgerunnersConfig.KiwiCountdownSeconds());
    let pctInt: Int32 = Max(1, RoundF(EdgerunnersConfig.KiwiCountdownStartPercent() * Cast<Float>(clamped) / totalF));
    this.SetFact(EdgerunnersFacts.KiwiCountdownStarted(), 1);
    this.SetFact(EdgerunnersFacts.KiwiCountdownActive(), 1);
    this.SetFact(EdgerunnersFacts.KiwiStartingHpPct(), pctInt);
    this.SetFact(EdgerunnersFacts.KiwiSecondsLeft(), clamped);
    this.ScheduleNextKiwiCountdownTick();
    this.DebugLog(s"Fast-forwarded Kiwi countdown to \(clamped)s (\(pctInt)%).");
  }

  // ---------------------------------------------------------------------------
  // 4. Corpo Plaza AV Crash, 10s Triage & Smasher Engagement
  // ---------------------------------------------------------------------------

  // WOLVENKIT_HOOK: Triggered via edgerunners_trigger_start_triage on Rogue's AV crash.
  public func StartCorpoPlazaTriage() -> Void {
    if this.GetFact(EdgerunnersFacts.TriageChoice()) != EnumInt(EdgerunnersTriageChoice.Unset) {
      return;
    }
    if this.GetFact(EdgerunnersFacts.TriageActive()) == 1 {
      return;
    }

    this.RecordWeylandCrashDeath();
    let duration: Int32 = EdgerunnersConfig.CorpoPlazaTriageSeconds();
    this.SetFact(EdgerunnersFacts.TriageActive(), 1);
    this.SetFact(EdgerunnersFacts.TriageSecondsLeft(), duration);

    this.ScheduleNextTriageTick();
    let feedback: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(this.GetGameInstance());
    if IsDefined(feedback) {
      feedback.ShowTriageStartBanner(duration);
    }
    this.DebugLog(s"Corpo Plaza triage started (\(duration)s). Weyland KIA.");
  }

  public func OnCorpoPlazaTriageTick() -> Void {
    this.m_triageDelayID = GetInvalidDelayID();

    if this.GetFact(EdgerunnersFacts.TriageChoice()) != EnumInt(EdgerunnersTriageChoice.Unset) {
      return;
    }
    if this.GetFact(EdgerunnersFacts.TriageActive()) == 0 {
      return;
    }

    let nextSeconds: Int32 = this.GetFact(EdgerunnersFacts.TriageSecondsLeft()) - 1;
    if nextSeconds <= 0 {
      this.HandleCorpoPlazaTriageTimeout();
      return;
    }

    this.SetFact(EdgerunnersFacts.TriageSecondsLeft(), nextSeconds);
    this.ScheduleNextTriageTick();
  }

  private func HandleCorpoPlazaTriageTimeout() -> Void {
    if this.GetFact(EdgerunnersFacts.TriageChoice()) != EnumInt(EdgerunnersTriageChoice.Unset) {
      return;
    }
    // Hesitating until 0:00 defaults to intercepting Smasher late (Rogue crawls clear wounded).
    this.ResolveTriageSaveDavid(false);
    this.DebugLog("Corpo Plaza triage timer expired; defaulted to SaveDavidFirst (Rogue wounded).");
  }

  public func ResolveTriageSaveDavid(immediateMikoshiPush: Bool) -> Void {
    if this.GetFact(EdgerunnersFacts.TriageChoice()) != EnumInt(EdgerunnersTriageChoice.Unset) {
      return;
    }

    this.CancelTriageTimer();
    this.SetFact(EdgerunnersFacts.TriageActive(), 0);
    this.SetFact(EdgerunnersFacts.TriageSecondsLeft(), 0);
    this.SetFact(EdgerunnersFacts.TriageChoice(), EnumInt(EdgerunnersTriageChoice.SaveDavidFirst));
    this.SetImmediateMikoshiPush(immediateMikoshiPush);
    let feedback: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(this.GetGameInstance());
    if IsDefined(feedback) {
      feedback.ShowTriageResolvedBanner(EdgerunnersTriageChoice.SaveDavidFirst);
    }
    this.DebugLog(s"Triage resolved: Save David First (immediate Mikoshi push: \(immediateMikoshiPush)).");
  }

  // Can also be updated post-fight if V skips the immediate Mikoshi push afterward.
  public func SetImmediateMikoshiPush(pushed: Bool) -> Void {
    this.SetFact(EdgerunnersFacts.ImmediateMikoshiPush(), this.BoolToInt(pushed));
    if this.GetFact(EdgerunnersFacts.TriageChoice()) == EnumInt(EdgerunnersTriageChoice.SaveDavidFirst) {
      if pushed {
        this.SetFact(EdgerunnersFacts.RogueIncapacitated(), 0);
      } else {
        this.SetFact(EdgerunnersFacts.RogueIncapacitated(), 1);
      }
      this.SyncRooftopAndCreditsFacts();
    }
  }

  public func ResolveTriageSaveRogue() -> Void {
    if this.GetFact(EdgerunnersFacts.TriageChoice()) != EnumInt(EdgerunnersTriageChoice.Unset) {
      return;
    }

    this.CancelTriageTimer();
    this.SetFact(EdgerunnersFacts.TriageActive(), 0);
    this.SetFact(EdgerunnersFacts.TriageSecondsLeft(), 0);
    this.SetFact(EdgerunnersFacts.TriageChoice(), EnumInt(EdgerunnersTriageChoice.SaveRogueFirst));

    let feedback: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(this.GetGameInstance());
    if IsDefined(feedback) {
      feedback.ShowTriageResolvedBanner(EdgerunnersTriageChoice.SaveRogueFirst);
    }
    this.SyncRooftopAndCreditsFacts();
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(this.GetGameInstance());
    if IsDefined(encSys) {
      encSys.RefreshWorldProgressionWatches();
    }
  }

  public func GetTriageTimeRemaining() -> Int32 {
    return this.GetFact(EdgerunnersFacts.TriageSecondsLeft());
  }

  public func GetTriageChoice() -> EdgerunnersTriageChoice {
    let raw: Int32 = this.GetFact(EdgerunnersFacts.TriageChoice());
    if raw >= 0 && raw <= 2 {
      return IntEnum<EdgerunnersTriageChoice>(raw);
    }
    return EdgerunnersTriageChoice.Unset;
  }

  // WOLVENKIT_HOOK: Called when V enters / damages / defeats Adam Smasher at Corpo Plaza.
  public func RecordSmasherAttempted() -> Void {
    if this.GetFact(EdgerunnersFacts.SmasherAttempted()) == 1 {
      return;
    }
    this.SetFact(EdgerunnersFacts.SmasherAttempted(), 1);
    this.SyncRooftopAndCreditsFacts();
    this.DebugLog("Corpo Plaza Smasher engagement recorded -> Embers Devil trap armed.");
  }

  // WOLVENKIT_HOOK: Called if V retreats/escapes from Smasher at Corpo Plaza.
  public func RecordSmasherRetreated() -> Void {
    this.SetFact(EdgerunnersFacts.SmasherAttempted(), 1);
    this.SetFact(EdgerunnersFacts.SmasherRetreated(), 1);
    this.SetFact(EdgerunnersFacts.CorpoPlazaResolved(), 1);
    this.SyncRooftopAndCreditsFacts();
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(this.GetGameInstance());
    if IsDefined(encSys) {
      encSys.RefreshWorldProgressionWatches();
    }
    this.DebugLog("Corpo Plaza Smasher retreat recorded -> Embers Devil trap armed.");
  }

  // Bidirectional Smasher sync (Mikoshi-first safe): marks Smasher dead globally WITHOUT
  // setting CorpoPlazaResolved or SmasherAttempted so edgerunners_2076 never completes prematurely.
  public func RecordSmasherDeadGlobally() -> Void {
    if this.GetFact(EdgerunnersFacts.SmasherDefeated()) == 1 {
      return;
    }
    this.SetFact(EdgerunnersFacts.SmasherDefeated(), 1);
    this.SyncRooftopAndCreditsFacts();
    this.DebugLog("Adam Smasher killed globally (Mikoshi/world) -> edgerunners_smasher_defeated=1 (CorpoPlazaResolved untouched).");
  }

  public func RecordSmasherDefeated() -> Void {
    this.SetFact(EdgerunnersFacts.SmasherAttempted(), 1);
    this.SetFact(EdgerunnersFacts.SmasherDefeated(), 1);
    this.SetFact(EdgerunnersFacts.CorpoPlazaResolved(), 1);
    this.SyncRooftopAndCreditsFacts();
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(this.GetGameInstance());
    if IsDefined(encSys) {
      encSys.RefreshWorldProgressionWatches();
    }
    this.DebugLog("Corpo Plaza Adam Smasher defeated -> Embers Devil trap armed & rooftop waypoint unlocked.");
  }

  public func RecordCorpoPlazaResolved() -> Void {
    this.SetFact(EdgerunnersFacts.CorpoPlazaResolved(), 1);
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(this.GetGameInstance());
    if IsDefined(encSys) {
      encSys.RefreshWorldProgressionWatches();
    }
  }

  public const func IsSmasherDefeated() -> Bool {
    return this.GetFact(EdgerunnersFacts.SmasherDefeated()) == 1;
  }

  public const func IsConstructionNcpdDone() -> Bool {
    return this.GetFact(EdgerunnersFacts.ConstructionNcpdDone()) == 1;
  }

  public func RecordConstructionNcpdDone() -> Void {
    this.SetFact(EdgerunnersFacts.ConstructionNcpdDone(), 1);
    this.DebugLog("Pre-Afterlife Kabuki Construction Site NCPD Scanner Hustle completed.");
  }

  public const func IsMainePsychoSmsSent() -> Bool {
    return this.GetFact(EdgerunnersFacts.MainePsychoSmsSent()) == 1;
  }

  public func RecordMainePsychoSmsSent() -> Void {
    this.SetFact(EdgerunnersFacts.MainePsychoSmsSent(), 1);
  }

  public const func IsMainePsychoDone() -> Bool {
    return this.GetFact(EdgerunnersFacts.MainePsychoDone()) == 1;
  }

  public const func IsMainePsychoPeaceful() -> Bool {
    return this.GetFact(EdgerunnersFacts.MainePsychoPeaceful()) == 1;
  }

  public const func IsMainePsychoAbandoned() -> Bool {
    return this.GetFact(EdgerunnersFacts.MainePsychoAbandoned()) == 1;
  }

  public func RecordMainePsychoCompleted(peaceful: Bool) -> Void {
    this.SetFact(EdgerunnersFacts.MainePsychoDone(), 1);
    this.SetFact(EdgerunnersFacts.MainePsychoPeaceful(), this.BoolToInt(peaceful));
    this.SetFact(EdgerunnersFacts.MainePsychoAbandoned(), 0);
    this.DebugLog(s"Maine Cyberpsycho Sighting completed (peaceful=\(peaceful)).");
  }

  public func RecordMainePsychoAbandoned() -> Void {
    this.SetFact(EdgerunnersFacts.MaineDead(), 1);
    this.SetFact(EdgerunnersFacts.MainePsychoDone(), 1);
    this.SetFact(EdgerunnersFacts.MainePsychoPeaceful(), 0);
    this.SetFact(EdgerunnersFacts.MainePsychoAbandoned(), 1);
    this.DebugLog("Maine Cyberpsycho Sighting abandoned: Maine killed by MaxTac (0 payout).");
  }

  // Read-only vanilla Act 1 gate for Kiwi in Afterlife (NEVER touches watson_prolog_lock).
  // Unlocks as soon as V finishes Vik's ripperdoc visit (q001_ripperdoc_done >= 1) and enters
  // Act 1 Watson free-roam (or on later Act 1/2 saves, or if Edgerunners story already progressed).
  public const func IsKiwiQuestUnlocked() -> Bool {
    if this.GetFact(n"q001_ripperdoc_done") >= 1
      || this.GetFact(n"q005_done") >= 1
      || this.GetFact(n"q101_done") >= 1 {
      return true;
    }
    if this.GetFact(EdgerunnersFacts.Act1Path()) > 0
      || this.GetFact(EdgerunnersFacts.HoneypotExposed()) == 1
      || this.GetFact(EdgerunnersFacts.KiwiBreachFailed()) == 1 {
      return true;
    }
    return false;
  }

  public const func IsLucyPsychoBriefSent() -> Bool {
    return this.GetFact(EdgerunnersFacts.LucyPsychoBriefSent()) == 1;
  }

  public func RecordLucyPsychoBriefSent() -> Void {
    this.SetFact(EdgerunnersFacts.LucyPsychoBriefSent(), 1);
  }

  public const func IsLucyPsychoFailed() -> Bool {
    return this.GetFact(EdgerunnersFacts.LucyPsychoFailed()) == 1;
  }

  public func RecordLucyPsychoFailed() -> Void {
    this.SetFact(EdgerunnersFacts.LucyPsychoFailed(), 1);
    this.DebugLog("Lucy Japantown fake Cyberpsycho Sighting failed -> Regina reply thread armed.");
  }

  public const func IsLucyPsychoDone() -> Bool {
    return this.GetFact(EdgerunnersFacts.LucyPsychoDone()) == 1;
  }

  public func RecordLucyPsychoDone() -> Void {
    this.SetFact(EdgerunnersFacts.LucyPsychoDone(), 1);
    this.DebugLog("Lucy Japantown fake Cyberpsycho Sighting resolved.");
  }

  public const func IsRebeccaPsychoBriefSent() -> Bool {
    return this.GetFact(EdgerunnersFacts.RebeccaPsychoBriefSent()) == 1;
  }

  public func RecordRebeccaPsychoBriefSent() -> Void {
    this.SetFact(EdgerunnersFacts.RebeccaPsychoBriefSent(), 1);
  }

  public const func IsRebeccaPsychoFailed() -> Bool {
    return this.GetFact(EdgerunnersFacts.RebeccaPsychoFailed()) == 1;
  }

  public func RecordRebeccaPsychoFailed() -> Void {
    this.SetFact(EdgerunnersFacts.RebeccaPsychoFailed(), 1);
    this.DebugLog("Rebecca All Foods fake Cyberpsycho Sighting failed -> Regina reply thread armed.");
  }

  public const func IsRebeccaPsychoDone() -> Bool {
    return this.GetFact(EdgerunnersFacts.RebeccaPsychoDone()) == 1;
  }

  public func RecordRebeccaPsychoDone() -> Void {
    this.SetFact(EdgerunnersFacts.RebeccaPsychoDone(), 1);
    this.DebugLog("Rebecca All Foods false-alarm SMS sent to Regina.");
  }

  public const func IsReginaNcpdAlertSent() -> Bool {
    return this.GetFact(EdgerunnersFacts.ReginaNcpdAlertSent()) == 1;
  }

  public func RecordReginaNcpdAlertSent() -> Void {
    this.SetFact(EdgerunnersFacts.ReginaNcpdAlertSent(), 1);
    this.DebugLog("Regina high-priority Construction Site NCPD alert SMS delivered.");
  }

  public func RecordReginaLucyWarningSent() -> Void {
    this.CancelReginaLucyWarnCountdownTimer();
    this.SetFact(EdgerunnersFacts.ReginaLucyWarnActive(), 0);
    this.SetFact(EdgerunnersFacts.ReginaLucyWarnSecLeft(), 0);
    this.SetFact(EdgerunnersFacts.ReginaLucyWarnSent(), 1);
  }

  public func StartReginaLucyWarningCountdown() -> Void {
    if this.GetFact(EdgerunnersFacts.ReginaLucyWarnSent()) == 1
      || this.GetFact(EdgerunnersFacts.ReginaLucyWarnStarted()) == 1 {
      return;
    }
    this.SetFact(EdgerunnersFacts.ReginaLucyWarnStarted(), 1);
    this.SetFact(EdgerunnersFacts.ReginaLucyWarnActive(), 1);
    this.SetFact(EdgerunnersFacts.ReginaLucyWarnSecLeft(), 60);
    this.ScheduleNextReginaLucyWarnCountdownTick();
    this.DebugLog("Started Regina 60s Lucy warning SMS countdown.");
  }

  public func OnReginaLucyWarningCountdownTick() -> Void {
    this.m_reginaLucyWarnCountdownDelayID = GetInvalidDelayID();
    if this.GetFact(EdgerunnersFacts.ReginaLucyWarnActive()) == 0
      || this.GetFact(EdgerunnersFacts.ReginaLucyWarnSent()) == 1 {
      this.SetFact(EdgerunnersFacts.ReginaLucyWarnActive(), 0);
      this.SetFact(EdgerunnersFacts.ReginaLucyWarnSecLeft(), 0);
      return;
    }
    let rem: Int32 = this.GetFact(EdgerunnersFacts.ReginaLucyWarnSecLeft()) - 1;
    if rem <= 0 {
      this.SetFact(EdgerunnersFacts.ReginaLucyWarnActive(), 0);
      this.SetFact(EdgerunnersFacts.ReginaLucyWarnSecLeft(), 0);
      let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(this.GetGameInstance());
      if IsDefined(encSys) {
        if !encSys.TriggerReginaLucyWarningSmsNow() {
          // Phone busy or journal dispatch failed — retry cleanly in 5s.
          this.SetFact(EdgerunnersFacts.ReginaLucyWarnActive(), 1);
          this.SetFact(EdgerunnersFacts.ReginaLucyWarnSecLeft(), 5);
          this.ScheduleNextReginaLucyWarnCountdownTick();
        }
      }
      return;
    }
    this.SetFact(EdgerunnersFacts.ReginaLucyWarnSecLeft(), rem);
    this.ScheduleNextReginaLucyWarnCountdownTick();
  }

  public const func GetRevengeAmbushAttempts() -> Int32 {
    return this.GetFact(EdgerunnersFacts.RevengeAmbushAttempts());
  }

  public func IncrementRevengeAmbushAttempts() -> Int32 {
    let next: Int32 = this.GetFact(EdgerunnersFacts.RevengeAmbushAttempts()) + 1;
    this.SetFact(EdgerunnersFacts.RevengeAmbushAttempts(), next);
    this.DebugLog(s"Revenge Ambush attempt count incremented to \(next).");
    return next;
  }

  public const func IsRevengeAmbushDone() -> Bool {
    return this.GetFact(EdgerunnersFacts.RevengeAmbushDone()) == 1;
  }

  public func RecordRevengeAmbushDone() -> Void {
    this.CancelRevengeAmbushCooldown();
    this.SetFact(EdgerunnersFacts.RevengeAmbushDone(), 1);
    this.DebugLog("Revenge Ambush completed (both Lucy & David killed).");
  }

  public const func IsRevengeAmbushCooldownActive() -> Bool {
    return this.GetFact(EdgerunnersFacts.RevengeAmbushCdActive()) == 1;
  }

  public const func GetRevengeAmbushCooldownSec() -> Int32 {
    return this.GetFact(EdgerunnersFacts.RevengeAmbushCdSec());
  }

  public func StartRevengeAmbushCooldown(seconds: Int32) -> Void {
    this.CancelRevengeAmbushCooldownTimer();
    if seconds <= 0 {
      this.SetFact(EdgerunnersFacts.RevengeAmbushCdActive(), 0);
      this.SetFact(EdgerunnersFacts.RevengeAmbushCdSec(), 0);
      return;
    }
    this.SetFact(EdgerunnersFacts.RevengeAmbushCdActive(), 1);
    this.SetFact(EdgerunnersFacts.RevengeAmbushCdSec(), seconds);
    this.ScheduleNextRevengeAmbushCooldownTick();
    this.DebugLog(s"Started Revenge Ambush cooldown (\(seconds)s).");
  }

  public func CancelRevengeAmbushCooldown() -> Void {
    this.CancelRevengeAmbushCooldownTimer();
    this.SetFact(EdgerunnersFacts.RevengeAmbushCdActive(), 0);
    this.SetFact(EdgerunnersFacts.RevengeAmbushCdSec(), 0);
  }

  public func OnRevengeAmbushCooldownTick() -> Void {
    this.m_revengeAmbushCdDelayID = GetInvalidDelayID();
    if this.GetFact(EdgerunnersFacts.RevengeAmbushCdActive()) == 0
      || this.GetFact(EdgerunnersFacts.RevengeAmbushDone()) == 1 {
      this.SetFact(EdgerunnersFacts.RevengeAmbushCdActive(), 0);
      this.SetFact(EdgerunnersFacts.RevengeAmbushCdSec(), 0);
      return;
    }
    let rem: Int32 = this.GetFact(EdgerunnersFacts.RevengeAmbushCdSec()) - 1;
    if rem <= 0 {
      this.SetFact(EdgerunnersFacts.RevengeAmbushCdActive(), 0);
      this.SetFact(EdgerunnersFacts.RevengeAmbushCdSec(), 0);
      let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(this.GetGameInstance());
      if IsDefined(encSys) {
        encSys.RefreshWorldProgressionWatches();
      }
      return;
    }
    this.SetFact(EdgerunnersFacts.RevengeAmbushCdSec(), rem);
    this.ScheduleNextRevengeAmbushCooldownTick();
  }

  public func ClearRevengeAmbushFactsForTest() -> Void {
    this.CancelRevengeAmbushCooldown();
    this.SetFact(EdgerunnersFacts.RevengeAmbushAttempts(), 0);
    this.SetFact(EdgerunnersFacts.RevengeAmbushDone(), 0);
  }

  public func RecordFaradaySmsSent() -> Void {
    this.CancelFaradaySmsCountdownTimer();
    this.CancelFaradayEvacCountdownTimer();
    this.SetFact(EdgerunnersFacts.FaradaySmsTimerActive(), 0);
    this.SetFact(EdgerunnersFacts.FaradaySmsSecondsLeft(), 0);
    this.SetFact(EdgerunnersFacts.FaradaySmsSent(), 1);
  }

  public func StartFaradaySmsCountdown() -> Void {
    if this.GetFact(EdgerunnersFacts.FaradaySmsSent()) == 1
      || this.GetFact(EdgerunnersFacts.FaradaySmsTimerStarted()) == 1 {
      return;
    }
    let delaySec: Int32 = EdgerunnersConfig.FaradaySmsDelaySeconds();
    this.SetFact(EdgerunnersFacts.FaradaySmsTimerStarted(), 1);
    this.SetFact(EdgerunnersFacts.FaradaySmsTimerActive(), 1);
    this.SetFact(EdgerunnersFacts.FaradaySmsSecondsLeft(), delaySec);
    this.ScheduleNextFaradaySmsCountdownTick();
    this.DebugLog(s"Started Faraday SMS countdown (\(delaySec)s).");
  }

  public func OnFaradaySmsCountdownTick() -> Void {
    this.m_faradaySmsCountdownDelayID = GetInvalidDelayID();
    this.m_faradayEvacCountdownDelayID = GetInvalidDelayID();
    if this.GetFact(EdgerunnersFacts.FaradaySmsTimerActive()) == 0
      || this.GetFact(EdgerunnersFacts.FaradaySmsSent()) == 1 {
      this.SetFact(EdgerunnersFacts.FaradaySmsTimerActive(), 0);
      this.SetFact(EdgerunnersFacts.FaradaySmsSecondsLeft(), 0);
      return;
    }
    let rem: Int32 = this.GetFact(EdgerunnersFacts.FaradaySmsSecondsLeft()) - 1;
    if rem <= 0 {
      this.SetFact(EdgerunnersFacts.FaradaySmsTimerActive(), 0);
      this.SetFact(EdgerunnersFacts.FaradaySmsSecondsLeft(), 0);
      let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(this.GetGameInstance());
      if IsDefined(encSys) {
        encSys.TriggerFaradayBlackmailSmsNow();
      }
      return;
    }
    this.SetFact(EdgerunnersFacts.FaradaySmsSecondsLeft(), rem);
    this.ScheduleNextFaradaySmsCountdownTick();
  }

  public const func HasFaradaySmsBeenSent() -> Bool {
    return this.GetFact(EdgerunnersFacts.FaradaySmsSent()) == 1;
  }

  public func RecordFaradayReply(choice: Int32) -> Void {
    this.SetFact(EdgerunnersFacts.FaradayReplyChoice(), choice);
  }

  public func RecordFaradayTraceKilled() -> Void {
    this.SetFact(EdgerunnersFacts.FaradayTraceKilled(), 1);
  }

  public func StartFaradayEvacCountdown() -> Void {
    if this.GetFact(EdgerunnersFacts.FaradayKilled()) == 1
      || this.GetFact(EdgerunnersFacts.FaradayEscaped()) == 1 {
      return;
    }
    let totalSec: Int32 = EdgerunnersConfig.FaradayEvacCountdownSeconds();
    this.SetFact(EdgerunnersFacts.FaradayEvacActive(), 1);
    this.SetFact(EdgerunnersFacts.FaradayEvacSecondsLeft(), totalSec);
    this.ScheduleNextFaradayEvacCountdownTick();
    let encSysHud: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(this.GetGameInstance());
    if IsDefined(encSysHud) {
      encSysHud.SyncHudTrackerIfChanged();
    }
    this.DebugLog(s"Started Faraday Trauma Team AV extraction countdown (\(totalSec)s).");
  }

  public func OnFaradayEvacCountdownTick() -> Void {
    this.m_faradayEvacCountdownDelayID = GetInvalidDelayID();
    if this.GetFact(EdgerunnersFacts.FaradayEvacActive()) != 1
      || this.GetFact(EdgerunnersFacts.FaradayKilled()) == 1
      || this.GetFact(EdgerunnersFacts.FaradayEscaped()) == 1 {
      return;
    }
    let rem: Int32 = this.GetFact(EdgerunnersFacts.FaradayEvacSecondsLeft()) - 1;
    if rem <= 0 {
      this.SetFact(EdgerunnersFacts.FaradayEvacSecondsLeft(), 0);
      this.SetFact(EdgerunnersFacts.FaradayEvacActive(), 2);
      let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(this.GetGameInstance());
      if IsDefined(encSys) {
        encSys.OnFaradayEvacCountdownExpired();
        encSys.SyncHudTrackerIfChanged();
      }
      return;
    }
    this.SetFact(EdgerunnersFacts.FaradayEvacSecondsLeft(), rem);
    let encSysHud: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(this.GetGameInstance());
    if IsDefined(encSysHud) {
      encSysHud.SyncHudTrackerIfChanged();
    }
    this.ScheduleNextFaradayEvacCountdownTick();
  }

  public func AddFaradayEvacSeconds(delta: Int32) -> Int32 {
    if this.GetFact(EdgerunnersFacts.FaradayEvacActive()) != 1 {
      return 0;
    }
    let cur: Int32 = this.GetFact(EdgerunnersFacts.FaradayEvacSecondsLeft());
    let nextSec: Int32 = Clamp(cur + delta, 1, 75);
    this.SetFact(EdgerunnersFacts.FaradayEvacSecondsLeft(), nextSec);
    let encSysHud: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(this.GetGameInstance());
    if IsDefined(encSysHud) {
      encSysHud.SyncHudTrackerIfChanged();
    }
    return nextSec;
  }

  public func StopFaradayEvacCountdown() -> Void {
    this.CancelFaradayEvacCountdownTimer();
    this.SetFact(EdgerunnersFacts.FaradayEvacActive(), 0);
    this.SetFact(EdgerunnersFacts.FaradayEvacSecondsLeft(), 0);
  }

  public func RecordFaradayKilled() -> Void {
    this.CancelFaradayEvacCountdownTimer();
    this.SetFact(EdgerunnersFacts.FaradayEvacActive(), 0);
    this.SetFact(EdgerunnersFacts.FaradayEvacSecondsLeft(), 0);
    this.SetFact(EdgerunnersFacts.FaradayKilled(), 1);
    this.SetFact(EdgerunnersFacts.FaradayEscaped(), 0);
    let encSysHud: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(this.GetGameInstance());
    if IsDefined(encSysHud) {
      encSysHud.SyncHudTrackerIfChanged();
    }
  }

  public func RecordFaradayEscaped() -> Void {
    this.CancelFaradayEvacCountdownTimer();
    this.SetFact(EdgerunnersFacts.FaradayEvacActive(), 0);
    this.SetFact(EdgerunnersFacts.FaradayEvacSecondsLeft(), 0);
    if this.GetFact(EdgerunnersFacts.FaradayKilled()) == 0 {
      this.SetFact(EdgerunnersFacts.FaradayEscaped(), 1);
    }
    let encSysHud: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(this.GetGameInstance());
    if IsDefined(encSysHud) {
      encSysHud.SyncHudTrackerIfChanged();
    }
  }

  public func SetRogueDeployment(join: Bool) -> Void {
    this.SetFact(EdgerunnersFacts.RogueDeploy(), this.BoolToInt(join));
    this.SetFact(EdgerunnersFacts.RogueDeployInit(), 1);
    this.DebugLog(s"Rogue Corpo Plaza deployment set to \(join).");
  }

  public const func IsRogueDeployingToCorpoPlaza() -> Bool {
    return this.GetFact(EdgerunnersFacts.RogueDeploy()) == 1;
  }

  // Cancels only encounter-local transient timers (extraction, triage & Faraday evac) without
  // disturbing live David, Kiwi, or Faraday SMS story countdown clocks.
  public func CancelTransientEncounterTimers() -> Void {
    this.CancelExtractionTimer();
    this.CancelTriageTimer();
    this.CancelFaradayEvacCountdownTimer();
    this.SetFact(EdgerunnersFacts.BadlandsExtractionActive(), 0);
    this.SetFact(EdgerunnersFacts.ExtractionSecondsLeft(), 0);
    this.SetFact(EdgerunnersFacts.TriageActive(), 0);
    this.SetFact(EdgerunnersFacts.TriageSecondsLeft(), 0);
    this.SetFact(EdgerunnersFacts.FaradayEvacActive(), 0);
    this.SetFact(EdgerunnersFacts.FaradayEvacSecondsLeft(), 0);
  }

  // Stops active stage countdown clocks & clears active-timer facts without erasing
  // completed story outcome facts (ExtractionOutcome, SmasherAttempted, ally deaths, etc.).
  public func CancelActiveStageCountdowns() -> Void {
    this.CancelExtractionTimer();
    this.CancelTriageTimer();
    this.CancelDavidCountdownTimer();
    this.CancelKiwiCountdownTimer();
    this.CancelFaradaySmsCountdownTimer();
    this.CancelFaradayEvacCountdownTimer();
    this.CancelReginaLucyWarnCountdownTimer();
    this.CancelRevengeAmbushCooldown();
    this.SetFact(EdgerunnersFacts.BadlandsExtractionActive(), 0);
    this.SetFact(EdgerunnersFacts.ExtractionSecondsLeft(), 0);
    this.SetFact(EdgerunnersFacts.TriageActive(), 0);
    this.SetFact(EdgerunnersFacts.TriageSecondsLeft(), 0);
    this.SetFact(EdgerunnersFacts.DavidCountdownActive(), 0);
    this.SetFact(EdgerunnersFacts.DavidSecondsLeft(), 0);
    this.SetFact(EdgerunnersFacts.KiwiCountdownActive(), 0);
    this.SetFact(EdgerunnersFacts.KiwiSecondsLeft(), 0);
    this.SetFact(EdgerunnersFacts.FaradaySmsTimerActive(), 0);
    this.SetFact(EdgerunnersFacts.FaradaySmsSecondsLeft(), 0);
    this.SetFact(EdgerunnersFacts.ReginaLucyWarnActive(), 0);
    this.SetFact(EdgerunnersFacts.ReginaLucyWarnSecLeft(), 0);
    this.SetFact(EdgerunnersFacts.FaradayEvacActive(), 0);
    this.SetFact(EdgerunnersFacts.FaradayEvacSecondsLeft(), 0);
  }

  // Resets only Badlands extraction facts when replaying the Badlands gauntlet on the same save.
  public func ResetBadlandsExtractionForReplay() -> Void {
    if this.GetFact(EdgerunnersFacts.ExtractionOutcome()) == EnumInt(EdgerunnersExtractionOutcome.Pending) {
      return;
    }
    this.CancelExtractionTimer();
    this.SetFact(EdgerunnersFacts.TriggerStartExtraction(), 0);
    this.SetFact(EdgerunnersFacts.TriggerOverrideLooted(), 0);
    this.SetFact(EdgerunnersFacts.TriggerExitReached(), 0);
    this.SetFact(EdgerunnersFacts.BadlandsExtractionActive(), 0);
    this.SetFact(EdgerunnersFacts.ExtractionSecondsLeft(), 0);
    this.SetFact(EdgerunnersFacts.BadlandsContainerLocked(), 0);
    this.SetFact(EdgerunnersFacts.OverridePickedUp(), 0);
    this.SetFact(EdgerunnersFacts.GhostPingActive(), 0);
    this.SetFact(EdgerunnersFacts.ExtractionOutcome(), EnumInt(EdgerunnersExtractionOutcome.Pending));
    this.SetFact(EdgerunnersFacts.QuestFailed(), 0);
    this.DebugLog("Reset Badlands extraction facts for clean replay.");
  }

  // One-click clean playtest reset: cancels timers, zeroes all story/encounter/death/triage/
  // rooftop facts (keeping RogueDeploy=0), recomputes derived facts, and preserves FF config.
  public func ResetAllStoryFacts() -> Void {
    this.RestoreCorpoPlazaCrowdDensity();
    this.CancelActiveStageCountdowns();
    this.RemoveOverrideQuestItemsIfPresent();

    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(this.GetGameInstance());
    if IsDefined(encSys) {
      encSys.RestoreNocturneOp55N1();
      encSys.ReleaseActiveMissionLock();
    }

    // Act 1 & Badlands
    this.SetFact(EdgerunnersFacts.Act1Path(), 0);
    this.SetFact(EdgerunnersFacts.HoneypotExposed(), 0);
    this.SetFact(EdgerunnersFacts.HoneypotBypass15Int(), 0);
    this.SetFact(EdgerunnersFacts.KiwiBreachFailed(), 0);
    this.SetFact(EdgerunnersFacts.BadlandsGauntletCleared(), 0);
    this.SetFact(EdgerunnersFacts.KiwiGasStationActive(), 0);
    this.SetFact(EdgerunnersFacts.KiwiSaved(), 0);
    this.SetFact(EdgerunnersFacts.KiwiDead(), 0);
    this.CancelKiwiCountdownTimer();
    this.SetFact(EdgerunnersFacts.KiwiCountdownActive(), 0);
    this.SetFact(EdgerunnersFacts.KiwiCountdownStarted(), 0);
    this.SetFact(EdgerunnersFacts.KiwiSecondsLeft(), 0);
    this.SetFact(EdgerunnersFacts.KiwiStartingHpPct(), 0);
    this.SetFact(EdgerunnersFacts.RebeccaDead(), 0);
    this.SetFact(EdgerunnersFacts.LucyDead(), 0);
    this.SetFact(EdgerunnersFacts.MaineDead(), 0);
    this.SetFact(EdgerunnersFacts.FalcoDead(), 0);
    this.SetFact(EdgerunnersFacts.KiwiTrackerAccepted(), 0);
    this.SetFact(EdgerunnersFacts.KiwiTrackerDeclined(), 0);
    this.SetFact(EdgerunnersFacts.ConstructionNcpdDone(), 0);
    this.SetFact(EdgerunnersFacts.MainePsychoSmsSent(), 0);
    this.SetFact(EdgerunnersFacts.MainePsychoDone(), 0);
    this.SetFact(EdgerunnersFacts.MainePsychoPeaceful(), 0);
    this.SetFact(EdgerunnersFacts.MainePsychoAbandoned(), 0);
    this.SetFact(EdgerunnersFacts.LucyPsychoBriefSent(), 0);
    this.SetFact(EdgerunnersFacts.LucyPsychoFailed(), 0);
    this.SetFact(EdgerunnersFacts.LucyPsychoDone(), 0);
    this.SetFact(EdgerunnersFacts.RebeccaPsychoBriefSent(), 0);
    this.SetFact(EdgerunnersFacts.RebeccaPsychoFailed(), 0);
    this.SetFact(EdgerunnersFacts.RebeccaPsychoDone(), 0);
    this.SetFact(EdgerunnersFacts.ReginaNcpdAlertSent(), 0);
    this.SetFact(EdgerunnersFacts.ReginaLucyWarnStarted(), 0);
    this.SetFact(EdgerunnersFacts.ReginaLucyWarnActive(), 0);
    this.SetFact(EdgerunnersFacts.ReginaLucyWarnSecLeft(), 0);
    this.SetFact(EdgerunnersFacts.ReginaLucyWarnSent(), 0);
    this.CancelReginaLucyWarnCountdownTimer();
    this.CancelRevengeAmbushCooldown();
    this.SetFact(EdgerunnersFacts.RevengeAmbushAttempts(), 0);
    this.SetFact(EdgerunnersFacts.RevengeAmbushDone(), 0);
    this.SetFact(EdgerunnersFacts.TriggerStartExtraction(), 0);
    this.SetFact(EdgerunnersFacts.TriggerOverrideLooted(), 0);
    this.SetFact(EdgerunnersFacts.TriggerExitReached(), 0);
    this.SetFact(EdgerunnersFacts.BadlandsContainerLocked(), 0);
    this.SetFact(EdgerunnersFacts.OverridePickedUp(), 0);
    this.SetFact(EdgerunnersFacts.GhostPingActive(), 0);
    this.SetFact(EdgerunnersFacts.ExtractionOutcome(), 0);
    this.SetFact(EdgerunnersFacts.QuestFailed(), 0);

    // Allies & Casualties
    this.SetFact(EdgerunnersFacts.AldecaldoDeploy(), 0);
    this.SetFact(EdgerunnersFacts.MitchDowned(), 0);
    this.SetFact(EdgerunnersFacts.MitchBleedoutSec(), 0);
    this.SetFact(EdgerunnersFacts.PanamDead(), 0);
    this.SetFact(EdgerunnersFacts.JudyDead(), 0);
    this.SetFact(EdgerunnersFacts.RiverDead(), 0);
    this.SetFact(EdgerunnersFacts.KerryDead(), 0);
    this.SetFact(EdgerunnersFacts.MitchDead(), 0);
    this.SetFact(EdgerunnersFacts.WeylandDead(), 0);
    this.SetFact(EdgerunnersFacts.RogueIncapacitated(), 0);
    this.SetFact(EdgerunnersFacts.RogueDead(), 0);
    this.SetFact(EdgerunnersFacts.RelicSeizureActive(), 0);
    this.SetFact(EdgerunnersFacts.DavidStabilized(), 0);
    this.SetFact(EdgerunnersFacts.DavidDead(), 0);
    this.SetFact(EdgerunnersFacts.DavidStatus(), 0);
    this.SetFact(EdgerunnersFacts.ClaireDrinkRestored(), 0);
    this.CancelDavidCountdownTimer();
    this.SetFact(EdgerunnersFacts.DavidCountdownActive(), 0);
    this.SetFact(EdgerunnersFacts.DavidCountdownStarted(), 0);
    this.SetFact(EdgerunnersFacts.DavidSecondsLeft(), 0);
    this.SetFact(EdgerunnersFacts.DavidStartingHpPct(), 0);

    // Corpo Plaza Triage & Smasher
    this.SetFact(EdgerunnersFacts.TriggerStartTriage(), 0);
    this.SetFact(EdgerunnersFacts.TriggerTriageSaveDavid(), 0);
    this.SetFact(EdgerunnersFacts.TriggerTriageSaveRogue(), 0);
    this.SetFact(EdgerunnersFacts.TriggerSmasherEngaged(), 0);
    this.SetFact(EdgerunnersFacts.TriageChoice(), 0);
    this.SetFact(EdgerunnersFacts.ImmediateMikoshiPush(), 0);
    this.SetFact(EdgerunnersFacts.SmasherAttempted(), 0);
    this.SetFact(EdgerunnersFacts.SmasherRetreated(), 0);
    this.SetFact(EdgerunnersFacts.SmasherDefeated(), 0);
    this.SetFact(EdgerunnersFacts.CorpoPlazaResolved(), 0);

    // Rooftop / Faraday SMS & Default Rogue Deploy
    this.CancelFaradaySmsCountdownTimer();
    this.CancelFaradayEvacCountdownTimer();
    this.SetFact(EdgerunnersFacts.FaradaySmsSent(), 0);
    this.SetFact(EdgerunnersFacts.FaradaySmsTimerActive(), 0);
    this.SetFact(EdgerunnersFacts.FaradaySmsTimerStarted(), 0);
    this.SetFact(EdgerunnersFacts.FaradaySmsSecondsLeft(), 0);
    this.SetFact(EdgerunnersFacts.FaradayReplyChoice(), 0);
    this.SetFact(EdgerunnersFacts.FaradayTraceKilled(), 0);
    this.SetFact(EdgerunnersFacts.FaradayTraceLockActive(), 0);
    this.SetFact(EdgerunnersFacts.FaradayKilled(), 0);
    this.SetFact(EdgerunnersFacts.FaradayEscaped(), 0);
    this.SetFact(EdgerunnersFacts.FaradayEvacActive(), 0);
    this.SetFact(EdgerunnersFacts.FaradayEvacSecondsLeft(), 0);
    this.SetFact(EdgerunnersFacts.SpikedBdLockActive(), 0);
    this.SetFact(EdgerunnersFacts.DevilTrapArmed(), 0);
    this.SetFact(EdgerunnersFacts.TriggerDirectReaper(), 0);
    this.SetFact(EdgerunnersFacts.ReaperDeathCredits(), 0);
    this.SetFact(EdgerunnersFacts.DevSkipToMikoshi(), 0);
    this.SetFact(EdgerunnersFacts.SavedTrackedQuestHash(), 0);
    this.SetFact(EdgerunnersFacts.NocturneDisabled(), 0);
    this.SetFact(EdgerunnersFacts.NocturneQuestHash(), 0);
    this.SetFact(EdgerunnersFacts.HudTrackerSeq(), 0);
    this.SetFact(EdgerunnersFacts.Q203OptOut(), 0);
    this.SetFact(EdgerunnersFacts.Q203LeftAfterlife(), 0);
    this.SetFact(EdgerunnersFacts.Q204OptOut(), 0);
    this.SetFact(EdgerunnersFacts.EpilogueFreeroamRestored(), 0);
    this.SetFact(n"passenger_johnnyisaway", 0);
    this.SetFact(EdgerunnersFacts.PanamDrinksSmsSent(), 0);
    this.SetFact(EdgerunnersFacts.AptRaidCdSet(), 0);
    this.SetFact(EdgerunnersFacts.AptRaidCdDay(), 0);
    this.SetFact(EdgerunnersFacts.AptRaidCdSec(), 0);
    this.SetFact(EdgerunnersFacts.ScavTestDone(), 0);
    this.SetFact(EdgerunnersFacts.PostTestWaitActive(), 0);
    this.SetFact(EdgerunnersFacts.PostTestTargetDay(), 0);
    this.SetFact(EdgerunnersFacts.PostTestTargetSec(), 0);
    this.SetFact(EdgerunnersFacts.PostTestPanamSent(), 0);
    this.SetFact(EdgerunnersFacts.PostTestKiwiApologySent(), 0);
    this.SetFact(EdgerunnersFacts.PanamMotelHangoutActive(), 0);
    this.SetFact(EdgerunnersFacts.OzobDead(), 0);
    this.SetFact(EdgerunnersFacts.OzobMotelSurvived(), 0);
    this.SetFact(EdgerunnersFacts.OzobRomanceUnlocked(), 0);
    this.SetFact(EdgerunnersFacts.OzobRomanceActive(), 0);
    this.SetFact(EdgerunnersFacts.OzobHangoutStage(), 0);
    this.SetFact(EdgerunnersFacts.OzobAptIdx(), -1);
    this.SetFact(EdgerunnersFacts.OzobVisitCount(), 0);
    this.SetFact(EdgerunnersFacts.OzobCdSet(), 0);
    this.SetFact(EdgerunnersFacts.OzobCdDay(), 0);
    this.SetFact(EdgerunnersFacts.OzobCdSec(), 0);
    this.SetFact(EdgerunnersFacts.CrewArrivedMotel(), 0);
    this.SetFact(EdgerunnersFacts.GetawaySuvDestroyed(), 0);
    this.SetFact(EdgerunnersFacts.MikoshiFirstDone(), 0);
    this.SetFact(EdgerunnersFacts.MikoshiRaidCount(), 0);
    this.SetFact(EdgerunnersFacts.MikoshiRaidPhase(), 0);
    this.SetFact(EdgerunnersFacts.ReaperRaidExtractDone(), 0);
    this.SetFact(EdgerunnersFacts.Q116CyberspaceActive(), 0);
    this.SetFact(EdgerunnersFacts.FirstEscapePhase(), 0);
    this.SetFact(EdgerunnersFacts.FaradayCreditsTrigger(), 0);
    this.SetFact(EdgerunnersFacts.MikoshiChoicePending(), 0);
    this.SetFact(EdgerunnersFacts.MikoshiChoice(), 0);
    this.SetFact(EdgerunnersFacts.LucyTookDavidJacket(), 0);
    this.SetFact(EdgerunnersFacts.LucyDavidJacketDropped(), 0);
    this.SetFact(EdgerunnersFacts.LucyMotelRejected(), 0);
    this.SetFact(EdgerunnersFacts.KiwiBalconyTrapDone(), 0);
    this.SetFact(EdgerunnersFacts.KiwiNetdriverDelta(), 0);
    this.SetFact(EdgerunnersFacts.KiwiNetdriverPity(), 0);
    this.SetFact(EdgerunnersFacts.SteveDead(), 0);
    // Reset pre-death snapshot facts (preserve user Cfg*Off preferences across story resets).
    this.SetFact(EdgerunnersFacts.SnapPanamLover(), 0);
    this.SetFact(EdgerunnersFacts.SnapJudyLover(), 0);
    this.SetFact(EdgerunnersFacts.SnapRiverLover(), 0);
    this.SetFact(EdgerunnersFacts.SnapKerryRel(), 0);
    this.SetFact(EdgerunnersFacts.SnapOzobMq035Done(), 0);
    this.SetFact(EdgerunnersFacts.SnapOzobMq025Exploded(), 0);
    this.SetFact(EdgerunnersFacts.SnapOzobRomanceActive(), 0);
    this.SetFact(EdgerunnersFacts.SnapOzobHangoutStage(), 0);
    this.SetFact(EdgerunnersFacts.SnapCrowdGfx(), 0);
    this.SetFact(EdgerunnersFacts.SnapCrowdGmpl(), 0);
    this.SetFact(n"q101_johnny_tour_cancelled", 0);
    this.SetFact(EdgerunnersFacts.RogueDeploy(), 0);
    this.SetFact(EdgerunnersFacts.RogueDeployInit(), 1);

    this.SyncRooftopAndCreditsFacts();
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(this.GetGameInstance());
    if IsDefined(encSys) {
      encSys.CancelSpikedBdKnockout();
      encSys.CancelKiwiSosSmsTimer();
      encSys.CancelFaradaySmsTimers();
      encSys.ResetEndgameTrapState();
      encSys.ResetEdgerunnersJournalQuest();
    }
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(this.GetGameInstance());
    if IsDefined(fb) {
      fb.ClearFaradayTraceEffects();
      fb.ClearSpikedBdKnockoutEffects();
    }
    this.DebugLog("Reset all Edgerunners 2076 story facts (preserved Friendly Fire config).");
  }

  // ---------------------------------------------------------------------------
  // 5. Misty's Rooftop (q115) & Credits Suppression (Single Source)
  // ---------------------------------------------------------------------------

  // Computes every derived q115 / credits fact from primary state facts.
  // All derived facts default to 0 = vanilla behavior.
  public func SyncRooftopAndCreditsFacts() -> Void {
    if this.m_isSyncing {
      return;
    }
    this.m_isSyncing = true;

    let panamDead: Int32 = this.GetFact(EdgerunnersFacts.PanamDead());
    let mitchDead: Int32 = this.GetFact(EdgerunnersFacts.MitchDead());
    let rogueDead: Int32 = this.GetFact(EdgerunnersFacts.RogueDead());
    let rogueIncap: Int32 = this.GetFact(EdgerunnersFacts.RogueIncapacitated());

    // The Star: hidden iff Panam OR Mitch died (no surviving Basilisk co-pilot).
    let hideCallPanam: Bool = panamDead == 1 || mitchDead == 1;
    // The Sun: hidden iff Rogue died OR Rogue is incapacitated recovering (Weyland is KIA).
    let hideCallRogue: Bool = rogueDead == 1 || rogueIncap == 1;
    // (Don't Fear) The Reaper: locked out ONLY if Rogue died (stays open if Rogue is incapacitated).
    let lockoutReaper: Bool = rogueDead == 1;

    this.SetFact(EdgerunnersFacts.Q115HideCallPanam(), this.BoolToInt(hideCallPanam));
    this.SetFact(EdgerunnersFacts.Q115HideCallRogue(), this.BoolToInt(hideCallRogue));
    this.SetFact(EdgerunnersFacts.Q115LockoutReaper(), this.BoolToInt(lockoutReaper));

    // End-credits voicemail suppression per dead ally.
    this.SetFact(EdgerunnersFacts.CreditsSkipPanam(), panamDead == 1 ? 1 : 0);
    this.SetFact(EdgerunnersFacts.CreditsSkipMitch(), mitchDead == 1 ? 1 : 0);
    this.SetFact(EdgerunnersFacts.CreditsSkipRogue(), rogueDead == 1 ? 1 : 0);

    // Layer 1 post-Mikoshi Johnny car-passenger suppression.
    this.SyncPostMikoshiJohnnySuppression();

    this.m_isSyncing = false;
  }

  // Clean one-line query helpers reading derived facts (zero duplicated boolean logic).
  public const func ShouldLucyWearDavidJacket() -> Bool {
    if this.GetFact(EdgerunnersFacts.LucyDavidJacketDropped()) >= 1 {
      return false;
    }
    if this.GetFact(EdgerunnersFacts.LucyTookDavidJacket()) >= 1 {
      return true;
    }
    return this.GetFact(EdgerunnersFacts.DavidDead()) == 0
      && (this.GetFact(EdgerunnersFacts.CorpoPlazaResolved()) >= 1 || this.GetFact(EdgerunnersFacts.CrewArrivedMotel()) >= 1);
  }

  public const func ShouldLucyWearNetrunnerSuit() -> Bool {
    if this.ShouldLucyWearDavidJacket() {
      return false;
    }
    return this.GetFact(EdgerunnersFacts.TriageActive()) >= 1
      || this.GetFact(EdgerunnersFacts.SmasherAttempted()) >= 1
      || this.GetFact(EdgerunnersFacts.BadlandsGauntletCleared()) >= 1
      || this.GetFact(EdgerunnersFacts.PostTestKiwiApologySent()) >= 1
      || this.GetFact(EdgerunnersFacts.MikoshiRaidPhase()) >= 1
      || this.GetFact(EdgerunnersFacts.Q116CyberspaceActive()) >= 1;
  }

  public const func ShouldDavidWearFullCyberskeleton() -> Bool {
    if this.GetFact(EdgerunnersFacts.DavidDead()) >= 1
      || this.GetFact(EdgerunnersFacts.CorpoPlazaResolved()) >= 1
      || this.GetFact(EdgerunnersFacts.SmasherDefeated()) >= 1 {
      return false;
    }
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(this.GetGameInstance());
    return IsDefined(encSys) && encSys.IsCorpoPlazaActive();
  }

  public const func ShouldDavidWearExoCyberskeleton() -> Bool {
    if this.GetFact(EdgerunnersFacts.DavidDead()) >= 1
      || this.GetFact(EdgerunnersFacts.CorpoPlazaResolved()) >= 1
      || this.GetFact(EdgerunnersFacts.CrewArrivedMotel()) >= 1
      || this.ShouldDavidWearFullCyberskeleton() {
      return false;
    }
    return this.GetFact(EdgerunnersFacts.BadlandsGauntletCleared()) >= 1
      && this.GetFact(EdgerunnersFacts.SmasherDefeated()) == 0;
  }

  public const func CanCallPanamOnRooftop() -> Bool {
    return this.GetFact(EdgerunnersFacts.Q115HideCallPanam()) == 0;
  }

  public const func CanCallRogueOnRooftop() -> Bool {
    return this.GetFact(EdgerunnersFacts.Q115HideCallRogue()) == 0;
  }

  public const func CanTriggerDontFearTheReaper() -> Bool {
    return this.GetFact(EdgerunnersFacts.Q115LockoutReaper()) == 0;
  }

  public const func ShouldSuppressCreditsVoicemail(ally: EdgerunnersAllyId) -> Bool {
    if Equals(ally, EdgerunnersAllyId.Panam) {
      return this.GetFact(EdgerunnersFacts.CreditsSkipPanam()) == 1;
    }
    if Equals(ally, EdgerunnersAllyId.Mitch) {
      return this.GetFact(EdgerunnersFacts.CreditsSkipMitch()) == 1;
    }
    if Equals(ally, EdgerunnersAllyId.Rogue) {
      return this.GetFact(EdgerunnersFacts.CreditsSkipRogue()) == 1;
    }
    return false;
  }

  // ---------------------------------------------------------------------------
  // Internal Timer & QuestsSystem Helpers
  // ---------------------------------------------------------------------------

  private func ScheduleNextExtractionTick() -> Void {
    this.CancelExtractionTimer();
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
    if !IsDefined(ds) {
      return;
    }
    this.m_extractionDelayID = ds.DelayCallback(
      EdgerunnersExtractionTickCallback.Create(this),
      EdgerunnersConfig.CountdownTickSeconds(),
      EdgerunnersConfig.ExtractionAffectedByTimeDilation()
    );
  }

  private func CancelExtractionTimer() -> Void {
    if this.m_extractionDelayID != GetInvalidDelayID() {
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
      if IsDefined(ds) {
        ds.CancelCallback(this.m_extractionDelayID);
      }
      this.m_extractionDelayID = GetInvalidDelayID();
    }
  }

  private func ScheduleNextTriageTick() -> Void {
    this.CancelTriageTimer();
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
    if !IsDefined(ds) {
      return;
    }
    this.m_triageDelayID = ds.DelayCallback(
      EdgerunnersTriageTickCallback.Create(this),
      EdgerunnersConfig.CountdownTickSeconds(),
      false
    );
  }

  private func CancelTriageTimer() -> Void {
    if this.m_triageDelayID != GetInvalidDelayID() {
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
      if IsDefined(ds) {
        ds.CancelCallback(this.m_triageDelayID);
      }
      this.m_triageDelayID = GetInvalidDelayID();
    }
  }

  private func ScheduleNextDavidCountdownTick() -> Void {
    this.CancelDavidCountdownTimer();
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
    if !IsDefined(ds) {
      return;
    }
    this.m_davidCountdownDelayID = ds.DelayCallback(
      EdgerunnersDavidCountdownCallback.Create(this),
      EdgerunnersConfig.CountdownTickSeconds(),
      false
    );
  }

  private func CancelDavidCountdownTimer() -> Void {
    if this.m_davidCountdownDelayID != GetInvalidDelayID() {
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
      if IsDefined(ds) {
        ds.CancelCallback(this.m_davidCountdownDelayID);
      }
      this.m_davidCountdownDelayID = GetInvalidDelayID();
    }
  }

  private func ScheduleNextKiwiCountdownTick() -> Void {
    this.CancelKiwiCountdownTimer();
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
    if !IsDefined(ds) {
      return;
    }
    this.m_kiwiCountdownDelayID = ds.DelayCallback(
      EdgerunnersKiwiCountdownCallback.Create(this),
      EdgerunnersConfig.CountdownTickSeconds(),
      false
    );
  }

  public func CancelKiwiCountdownTimer() -> Void {
    if this.m_kiwiCountdownDelayID != GetInvalidDelayID() {
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
      if IsDefined(ds) {
        ds.CancelCallback(this.m_kiwiCountdownDelayID);
      }
      this.m_kiwiCountdownDelayID = GetInvalidDelayID();
    }
  }

  private func ScheduleNextFaradayEvacCountdownTick() -> Void {
    this.CancelFaradayEvacCountdownTimer();
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
    if !IsDefined(ds) {
      return;
    }
    this.m_faradayEvacCountdownDelayID = ds.DelayCallback(
      EdgerunnersFaradayEvacCountdownCallback.Create(this),
      EdgerunnersConfig.CountdownTickSeconds(),
      false
    );
  }

  public func CancelFaradayEvacCountdownTimer() -> Void {
    if this.m_faradayEvacCountdownDelayID != GetInvalidDelayID() {
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
      if IsDefined(ds) {
        ds.CancelCallback(this.m_faradayEvacCountdownDelayID);
      }
      this.m_faradayEvacCountdownDelayID = GetInvalidDelayID();
    }
  }

  private func ScheduleNextFaradaySmsCountdownTick() -> Void {
    this.CancelFaradaySmsCountdownTimer();
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
    if !IsDefined(ds) {
      return;
    }
    this.m_faradaySmsCountdownDelayID = ds.DelayCallback(
      EdgerunnersFaradaySmsCountdownCallback.Create(this),
      EdgerunnersConfig.CountdownTickSeconds(),
      false
    );
  }

  private func CancelFaradaySmsCountdownTimer() -> Void {
    if this.m_faradaySmsCountdownDelayID != GetInvalidDelayID() {
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
      if IsDefined(ds) {
        ds.CancelCallback(this.m_faradaySmsCountdownDelayID);
      }
      this.m_faradaySmsCountdownDelayID = GetInvalidDelayID();
    this.m_faradayEvacCountdownDelayID = GetInvalidDelayID();
    }
  }

  private func ScheduleNextReginaLucyWarnCountdownTick() -> Void {
    this.CancelReginaLucyWarnCountdownTimer();
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
    if !IsDefined(ds) {
      return;
    }
    this.m_reginaLucyWarnCountdownDelayID = ds.DelayCallback(
      EdgerunnersReginaLucyWarnCallback.Create(this),
      EdgerunnersConfig.CountdownTickSeconds(),
      false
    );
  }

  private func CancelReginaLucyWarnCountdownTimer() -> Void {
    if this.m_reginaLucyWarnCountdownDelayID != GetInvalidDelayID() {
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
      if IsDefined(ds) {
        ds.CancelCallback(this.m_reginaLucyWarnCountdownDelayID);
      }
      this.m_reginaLucyWarnCountdownDelayID = GetInvalidDelayID();
    }
  }

  private func ScheduleNextRevengeAmbushCooldownTick() -> Void {
    this.CancelRevengeAmbushCooldownTimer();
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
    if !IsDefined(ds) {
      return;
    }
    this.m_revengeAmbushCdDelayID = ds.DelayCallback(
      EdgerunnersRevengeAmbushCooldownCallback.Create(this),
      EdgerunnersConfig.CountdownTickSeconds(),
      false
    );
  }

  private func CancelRevengeAmbushCooldownTimer() -> Void {
    if this.m_revengeAmbushCdDelayID != GetInvalidDelayID() {
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
      if IsDefined(ds) {
        ds.CancelCallback(this.m_revengeAmbushCdDelayID);
      }
      this.m_revengeAmbushCdDelayID = GetInvalidDelayID();
    }
  }

  // ---------------------------------------------------------------------------
  // Corpo Plaza Reversible CrowdDensity Throttling (UserSettings + Fact Snapshots)
  // ---------------------------------------------------------------------------

  public const func GetCrowdDensityIndex(groupPath: CName) -> Int32 {
    let settings: ref<UserSettings> = GameInstance.GetSettingsSystem(this.GetGameInstance());
    if !IsDefined(settings) {
      return -1;
    }
    let crowdVar: ref<ConfigVarListName> = settings.GetVar(groupPath, n"CrowdDensity") as ConfigVarListName;
    if !IsDefined(crowdVar) {
      return -1;
    }
    return crowdVar.GetIndex();
  }

  public const func IsCorpoPlazaCrowdThrottled() -> Bool {
    return this.GetFact(EdgerunnersFacts.SnapCrowdGfx()) > 0
      || this.GetFact(EdgerunnersFacts.SnapCrowdGmpl()) > 0;
  }

  public func SetCrowdDensityForTest(gfxIdx: Int32, gmplIdx: Int32) -> Void {
    let settings: ref<UserSettings> = GameInstance.GetSettingsSystem(this.GetGameInstance());
    if !IsDefined(settings) {
      return;
    }
    let changed: Bool = false;
    if gfxIdx >= 0 {
      let gfxVar: ref<ConfigVarListName> = settings.GetVar(n"/graphics/performance", n"CrowdDensity") as ConfigVarListName;
      if IsDefined(gfxVar) {
        let gfxVals: array<CName> = gfxVar.GetValues();
        let clampedGfx: Int32 = Clamp(gfxIdx, 0, Max(0, ArraySize(gfxVals) - 1));
        if gfxVar.GetIndex() != clampedGfx {
          gfxVar.SetIndex(clampedGfx);
          changed = true;
        }
      }
    }
    if gmplIdx >= 0 {
      let gmplVar: ref<ConfigVarListName> = settings.GetVar(n"/gameplay/performance", n"CrowdDensity") as ConfigVarListName;
      if IsDefined(gmplVar) {
        let gmplVals: array<CName> = gmplVar.GetValues();
        let clampedGmpl: Int32 = Clamp(gmplIdx, 0, Max(0, ArraySize(gmplVals) - 1));
        if gmplVar.GetIndex() != clampedGmpl {
          gmplVar.SetIndex(clampedGmpl);
          changed = true;
        }
      }
    }
    if changed && settings.NeedsConfirmation() {
      settings.ConfirmChanges();
    }
  }

  public func ApplyCorpoPlazaCrowdThrottle() -> Void {
    let settings: ref<UserSettings> = GameInstance.GetSettingsSystem(this.GetGameInstance());
    if !IsDefined(settings) {
      return;
    }
    let changed: Bool = false;

    let gfxVar: ref<ConfigVarListName> = settings.GetVar(n"/graphics/performance", n"CrowdDensity") as ConfigVarListName;
    if IsDefined(gfxVar) {
      if this.GetFact(EdgerunnersFacts.SnapCrowdGfx()) == 0 {
        this.SetFact(EdgerunnersFacts.SnapCrowdGfx(), gfxVar.GetIndex() + 1);
      }
      if gfxVar.GetIndex() != 0 {
        gfxVar.SetIndex(0);
        changed = true;
      }
    }

    let gmplVar: ref<ConfigVarListName> = settings.GetVar(n"/gameplay/performance", n"CrowdDensity") as ConfigVarListName;
    if IsDefined(gmplVar) {
      if this.GetFact(EdgerunnersFacts.SnapCrowdGmpl()) == 0 {
        this.SetFact(EdgerunnersFacts.SnapCrowdGmpl(), gmplVar.GetIndex() + 1);
      }
      if gmplVar.GetIndex() != 0 {
        gmplVar.SetIndex(0);
        changed = true;
      }
    }

    if changed && settings.NeedsConfirmation() {
      settings.ConfirmChanges();
    }
  }

  public func RestoreCorpoPlazaCrowdDensity() -> Void {
    let snapGfx: Int32 = this.GetFact(EdgerunnersFacts.SnapCrowdGfx());
    let snapGmpl: Int32 = this.GetFact(EdgerunnersFacts.SnapCrowdGmpl());
    if snapGfx <= 0 && snapGmpl <= 0 {
      return;
    }

    let settings: ref<UserSettings> = GameInstance.GetSettingsSystem(this.GetGameInstance());
    let changed: Bool = false;

    if snapGfx > 0 {
      if IsDefined(settings) {
        let gfxVar: ref<ConfigVarListName> = settings.GetVar(n"/graphics/performance", n"CrowdDensity") as ConfigVarListName;
        if IsDefined(gfxVar) {
          let gfxVals: array<CName> = gfxVar.GetValues();
          let origGfx: Int32 = Clamp(snapGfx - 1, 0, Max(0, ArraySize(gfxVals) - 1));
          if gfxVar.GetIndex() != origGfx {
            gfxVar.SetIndex(origGfx);
            changed = true;
          }
        }
      }
      this.SetFact(EdgerunnersFacts.SnapCrowdGfx(), 0);
    }

    if snapGmpl > 0 {
      if IsDefined(settings) {
        let gmplVar: ref<ConfigVarListName> = settings.GetVar(n"/gameplay/performance", n"CrowdDensity") as ConfigVarListName;
        if IsDefined(gmplVar) {
          let gmplVals: array<CName> = gmplVar.GetValues();
          let origGmpl: Int32 = Clamp(snapGmpl - 1, 0, Max(0, ArraySize(gmplVals) - 1));
          if gmplVar.GetIndex() != origGmpl {
            gmplVar.SetIndex(origGmpl);
            changed = true;
          }
        }
      }
      this.SetFact(EdgerunnersFacts.SnapCrowdGmpl(), 0);
    }

    if changed && IsDefined(settings) && settings.NeedsConfirmation() {
      settings.ConfirmChanges();
    }
  }

  private const func GetQuestsSystem() -> ref<QuestsSystem> {
    return GameInstance.GetQuestsSystem(this.GetGameInstance());
  }

  private const func GetFact(factName: CName) -> Int32 {
    let qs: ref<QuestsSystem> = this.GetQuestsSystem();
    if !IsDefined(qs) {
      return 0;
    }
    return qs.GetFact(factName);
  }

  private func SetFact(factName: CName, value: Int32) -> Void {
    let qs: ref<QuestsSystem> = this.GetQuestsSystem();
    if !IsDefined(qs) {
      return;
    }
    qs.SetFact(factName, value);
  }

  private const func BoolToInt(value: Bool) -> Int32 {
    return value ? 1 : 0;
  }

  private const func DebugLog(msg: String) -> Void {
    if EdgerunnersConfig.EnableDebugLogging() {
      ScriptLog(s"[Edgerunners2076] \(msg)");
    }
  }
}
