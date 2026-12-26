module Edgerunners2076

// =============================================================================
// DelayCallback Subclasses (Weak reference back to system -> zero ref cycle)
// =============================================================================

public class EdgerunnersTvCreditsData extends CreditsData {
  public let isFaradayTrap: Bool;
}

public class EdgerunnersRelicSeizureClearCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersFeedbackSystem>;

  public static func Create(system: ref<EdgerunnersFeedbackSystem>) -> ref<EdgerunnersRelicSeizureClearCallback> {
    let cb: ref<EdgerunnersRelicSeizureClearCallback> = new EdgerunnersRelicSeizureClearCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.ClearRelicSeizureEffects();
    }
  }
}

public class EdgerunnersWhiteFlashTickCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersFeedbackSystem>;

  public static func Create(system: ref<EdgerunnersFeedbackSystem>) -> ref<EdgerunnersWhiteFlashTickCallback> {
    let cb: ref<EdgerunnersWhiteFlashTickCallback> = new EdgerunnersWhiteFlashTickCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnMikoshiWhiteFlashTick();
    }
  }
}

public class EdgerunnersFaradayTraceTickCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersFeedbackSystem>;

  public static func Create(system: ref<EdgerunnersFeedbackSystem>) -> ref<EdgerunnersFaradayTraceTickCallback> {
    let cb: ref<EdgerunnersFaradayTraceTickCallback> = new EdgerunnersFaradayTraceTickCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnFaradayTraceTick();
    }
  }
}

public class EdgerunnersFlatlineRetryCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersFeedbackSystem>;

  public static func Create(system: ref<EdgerunnersFeedbackSystem>) -> ref<EdgerunnersFlatlineRetryCallback> {
    let cb: ref<EdgerunnersFlatlineRetryCallback> = new EdgerunnersFlatlineRetryCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnFlatlineRetryTick();
    }
  }
}

public class EdgerunnersPostUnmountFlatlineCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersFeedbackSystem>;

  public static func Create(system: ref<EdgerunnersFeedbackSystem>) -> ref<EdgerunnersPostUnmountFlatlineCallback> {
    let cb: ref<EdgerunnersPostUnmountFlatlineCallback> = new EdgerunnersPostUnmountFlatlineCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnPostUnmountFlatlineTick();
    }
  }
}

public class EdgerunnersFaradayEndingDelayCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersFeedbackSystem>;

  public static func Create(system: ref<EdgerunnersFeedbackSystem>) -> ref<EdgerunnersFaradayEndingDelayCallback> {
    let cb: ref<EdgerunnersFaradayEndingDelayCallback> = new EdgerunnersFaradayEndingDelayCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnFaradayEndingDelayTick();
    }
  }
}

public class EdgerunnersFaradayUnlockPulseCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersFeedbackSystem>;

  public static func Create(system: ref<EdgerunnersFeedbackSystem>) -> ref<EdgerunnersFaradayUnlockPulseCallback> {
    let cb: ref<EdgerunnersFaradayUnlockPulseCallback> = new EdgerunnersFaradayUnlockPulseCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnFaradayUnlockPulseTick();
    }
  }
}

public class EdgerunnersFaradayEndingWatchdogCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersFeedbackSystem>;

  public static func Create(system: ref<EdgerunnersFeedbackSystem>) -> ref<EdgerunnersFaradayEndingWatchdogCallback> {
    let cb: ref<EdgerunnersFaradayEndingWatchdogCallback> = new EdgerunnersFaradayEndingWatchdogCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnFaradayEndingWatchdogTick();
    }
  }
}

public class EdgerunnersFaradayFadeTickCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersFeedbackSystem>;

  public static func Create(system: ref<EdgerunnersFeedbackSystem>) -> ref<EdgerunnersFaradayFadeTickCallback> {
    let cb: ref<EdgerunnersFaradayFadeTickCallback> = new EdgerunnersFaradayFadeTickCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnFaradayBlackFadeTick();
    }
  }
}

public class EdgerunnersEpilogueRestorePollCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersFeedbackSystem>;

  public static func Create(system: ref<EdgerunnersFeedbackSystem>) -> ref<EdgerunnersEpilogueRestorePollCallback> {
    let cb: ref<EdgerunnersEpilogueRestorePollCallback> = new EdgerunnersEpilogueRestorePollCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnEpilogueRestorePollTick();
    }
  }
}

public class EdgerunnersEpilogueRestoreSettleCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersFeedbackSystem>;

  public static func Create(system: ref<EdgerunnersFeedbackSystem>) -> ref<EdgerunnersEpilogueRestoreSettleCallback> {
    let cb: ref<EdgerunnersEpilogueRestoreSettleCallback> = new EdgerunnersEpilogueRestoreSettleCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnEpilogueRestoreSettleTick();
    }
  }
}

public class EdgerunnersDeferredWeaponRestoreCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersFeedbackSystem>;

  public static func Create(system: ref<EdgerunnersFeedbackSystem>) -> ref<EdgerunnersDeferredWeaponRestoreCallback> {
    let cb: ref<EdgerunnersDeferredWeaponRestoreCallback> = new EdgerunnersDeferredWeaponRestoreCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnDeferredWeaponRestoreTick();
    }
  }
}

public class EdgerunnersMikoshiChoiceFadeTickCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersFeedbackSystem>;

  public static func Create(system: ref<EdgerunnersFeedbackSystem>) -> ref<EdgerunnersMikoshiChoiceFadeTickCallback> {
    let cb: ref<EdgerunnersMikoshiChoiceFadeTickCallback> = new EdgerunnersMikoshiChoiceFadeTickCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnMikoshiChoiceBlackFadeTick();
    }
  }
}

public class EdgerunnersSubtitleHideCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersFeedbackSystem>;
  private let m_gen: Int32;

  public static func Create(system: ref<EdgerunnersFeedbackSystem>, gen: Int32) -> ref<EdgerunnersSubtitleHideCallback> {
    let cb: ref<EdgerunnersSubtitleHideCallback> = new EdgerunnersSubtitleHideCallback();
    cb.m_system = system;
    cb.m_gen = gen;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnSubtitleHideTimeout(this.m_gen);
    }
  }
}

// =============================================================================
// Feedback, Relic Seizure, Faraday 3s Trace -> Synapse Burnout & HUD Presentation
// Zero persistent fields; QuestsSystem facts remain sole persisted state.
// =============================================================================

public class EdgerunnersFeedbackSystem extends ScriptableSystem {

  private let m_playerAttachedCallbackID: Uint32;
  private let m_relicSeizureClearDelayID: DelayID;
  private let m_faradayTraceActive: Bool;
  private let m_faradayTraceStartTime: Float;
  private let m_faradayTraceElapsed: Float;
  private let m_faradayTraceDelayID: DelayID;
  private let m_postUnmountFlatlineDelayID: DelayID;
  private let m_flatlineRetryDelayID: DelayID;
  private let m_faradayEndingDelayID: DelayID;
  private let m_faradayUnlockPulseDelayID: DelayID;
  private let m_faradaySafetyWatchdogDelayID: DelayID;
  private let m_faradaySuicideEndingPending: Bool;
  private let m_rebeccaDeathCreditsPending: Bool;
  private let m_faradayCreditsActive: Bool;
  private let m_faradayCreditsShown: Bool;
  private let m_faradayFinalBoardsEntered: Bool;
  private let m_faradayCr2wTriggered: Bool;
  private let m_faradayPulsedImSorry: Bool;
  private let m_reaperDeathCreditsActive: Bool;
  private let m_epilogueRestorePollDelayID: DelayID;
  private let m_epilogueRestoreSettleDelayID: DelayID;
  private let m_deferredWeaponRestoreDelayID: DelayID;
  private let m_epilogueRestoreAttemptsLeft: Int32;
  private let m_epilogueRestorePolling: Bool;
  private let m_epilogueRestoreWasQ204: Bool;
  private let m_whiteFlashHudRoot: wref<inkCompoundWidget>;
  private let m_whiteFlashRect: ref<inkRectangle>;
  private let m_whiteFlashDelayID: DelayID;
  private let m_whiteFlashElapsed: Float;
  private let m_whiteFlashFinalized: Bool;
  private let m_faradayFadeRect: ref<inkRectangle>;
  private let m_faradayFadeDelayID: DelayID;
  private let m_faradayFadeElapsed: Float;
  private let m_mikoshiChoiceFadeRect: ref<inkRectangle>;
  private let m_mikoshiChoiceFadeDelayID: DelayID;
  private let m_mikoshiChoiceFadeElapsed: Float;
  private let m_mikoshiChoiceFadeHoldSec: Float;
  private let m_lastSavedWeaponSlots: array<ItemID>;
  private let m_subtitleRoot: ref<inkCanvas>;
  private let m_subtitleDelayID: DelayID;
  private let m_subtitleGen: Int32;
  private let m_lastVoiceEvent: CName;
  private let m_lastVoiceSlotState: String;
  private let m_lastVoiceWasWave2: Bool;
  private let m_lastVoiceLocKey: CName;
  private let m_lastVoiceSpeaker: String;
  private let m_lastVoiceText: String;
  private let m_lastVoiceDuration: Float;
  private let m_voicePlayCount: Int32;

  public static func GetSystemName() -> CName {
    return n"Edgerunners2076.EdgerunnersFeedbackSystem";
  }

  public static func GetInstance(gi: GameInstance) -> ref<EdgerunnersFeedbackSystem> {
    if !GameInstance.IsValid(gi) {
      return null;
    }
    return GameInstance.GetScriptableSystemsContainer(gi).Get(EdgerunnersFeedbackSystem.GetSystemName()) as EdgerunnersFeedbackSystem;
  }

  public const func IsWeaponLockoutActive() -> Bool {
    return this.m_faradayTraceActive
      || this.m_faradaySuicideEndingPending
      || this.m_faradayCreditsActive
      || this.m_relicSeizureClearDelayID != GetInvalidDelayID();
  }

  public func OnAttach() -> Void {
    this.m_relicSeizureClearDelayID = GetInvalidDelayID();
    this.m_faradayTraceActive = false;
    this.m_faradayTraceStartTime = 0.0;
    this.m_faradayTraceElapsed = 0.0;
    this.m_faradayTraceDelayID = GetInvalidDelayID();
    this.m_postUnmountFlatlineDelayID = GetInvalidDelayID();
    this.m_flatlineRetryDelayID = GetInvalidDelayID();
    this.m_faradayEndingDelayID = GetInvalidDelayID();
    this.m_faradayUnlockPulseDelayID = GetInvalidDelayID();
    this.m_faradaySafetyWatchdogDelayID = GetInvalidDelayID();
    this.m_faradaySuicideEndingPending = false;
    this.m_rebeccaDeathCreditsPending = false;
    this.m_faradayCreditsActive = false;
    this.m_faradayCreditsShown = false;
    this.m_faradayFinalBoardsEntered = false;
    this.m_faradayCr2wTriggered = false;
    this.m_faradayPulsedImSorry = false;
    this.m_reaperDeathCreditsActive = false;
    this.m_epilogueRestorePollDelayID = GetInvalidDelayID();
    this.m_epilogueRestoreSettleDelayID = GetInvalidDelayID();
    this.m_deferredWeaponRestoreDelayID = GetInvalidDelayID();
    this.m_epilogueRestoreAttemptsLeft = 0;
    this.m_epilogueRestorePolling = false;
    this.m_epilogueRestoreWasQ204 = false;
    this.m_whiteFlashHudRoot = null;
    this.m_whiteFlashRect = null;
    this.m_whiteFlashDelayID = GetInvalidDelayID();
    this.m_whiteFlashElapsed = 0.0;
    this.m_whiteFlashFinalized = false;
    this.m_faradayFadeRect = null;
    this.m_faradayFadeDelayID = GetInvalidDelayID();
    this.m_faradayFadeElapsed = 0.0;
    this.m_subtitleRoot = null;
    this.m_subtitleDelayID = GetInvalidDelayID();
    this.m_subtitleGen = 0;
    this.m_lastVoiceEvent = n"None";
    this.m_lastVoiceSlotState = "";
    this.m_lastVoiceWasWave2 = false;
    this.m_lastVoiceLocKey = n"None";
    this.m_lastVoiceSpeaker = "";
    this.m_lastVoiceText = "";
    this.m_lastVoiceDuration = 0.0;
    this.m_voicePlayCount = 0;

    let ps: ref<PlayerSystem> = GameInstance.GetPlayerSystem(this.GetGameInstance());
    if IsDefined(ps) {
      this.m_playerAttachedCallbackID = ps.RegisterPlayerPuppetAttachedCallback(this, n"OnPlayerPuppetAttached");
    }
  }

  public func OnDetach() -> Void {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGameInstance());
    let ownsRelic: Bool = this.m_relicSeizureClearDelayID != GetInvalidDelayID()
      || (IsDefined(qs) && qs.GetFact(EdgerunnersFacts.RelicSeizureActive()) == 1);
    let ownsFaraday: Bool = this.m_faradayTraceActive
      || (IsDefined(qs) && qs.GetFact(EdgerunnersFacts.FaradayTraceLockActive()) == 1);
    this.CancelRelicClearTimer();
    this.CancelEpilogueRestoreTimers();
    this.DestroyMikoshiWhiteFlashWidget();
    this.DestroyFaradayBlackFadeWidget();
    this.DestroyMikoshiChoiceBlackTransition();
    this.StopActiveVoiceLine();
    this.ClearSubtitle();
    this.SetFaradayWorldVoMuted(false);
    ArrayClear(this.m_lastSavedWeaponSlots);
    if ownsFaraday {
      this.ClearFaradayTraceEffects();
    } else {
      this.CancelFaradayTraceTimersAndFlags();
    }
    if ownsRelic {
      this.RemoveRelicSeizureStatusEffects();
    }

    let ps: ref<PlayerSystem> = GameInstance.GetPlayerSystem(this.GetGameInstance());
    if IsDefined(ps) && this.m_playerAttachedCallbackID != 0u {
      ps.UnregisterPlayerPuppetAttachedCallback(this.m_playerAttachedCallbackID);
    }
    this.m_playerAttachedCallbackID = 0u;
  }

  public func OnRestored(saveVersion: Int32, gameVersion: Int32) -> Void {
    this.CancelRelicClearTimer();
    this.CancelEpilogueRestoreTimers();
    this.CancelFaradayTraceTimersAndFlags();
    this.DestroyMikoshiWhiteFlashWidget();
    this.DestroyFaradayBlackFadeWidget();
    this.DestroyMikoshiChoiceBlackTransition();
    this.StopActiveVoiceLine();
    this.ClearSubtitle();
    this.SetFaradayWorldVoMuted(false);
    ArrayClear(this.m_lastSavedWeaponSlots);
    this.SanitizePlayerRestrictionsOnLoad();
    this.RecoverPendingFirstSurfaceFlashIfNeeded();
  }

  public func OnPlayerPuppetAttached(playerPuppet: ref<GameObject>) -> Void {
    this.CancelFaradayEndingTimer();
    this.CancelFaradayUnlockPulseTimer();
    this.CancelFaradaySafetyWatchdogTimer();
    this.CancelEpilogueRestoreTimers();
    this.DestroyMikoshiWhiteFlashWidget();
    this.DestroyFaradayBlackFadeWidget();
    this.DestroyMikoshiChoiceBlackTransition();
    this.m_faradaySuicideEndingPending = false;
    this.m_rebeccaDeathCreditsPending = false;
    this.m_faradayCreditsActive = false;
    this.m_faradayCreditsShown = false;
    this.m_faradayFinalBoardsEntered = false;
    this.m_faradayCr2wTriggered = false;
    this.m_faradayPulsedImSorry = false;
    this.m_reaperDeathCreditsActive = false;
    let qsAttach: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGameInstance());
    if IsDefined(qsAttach) && qsAttach.GetFact(EdgerunnersFacts.FaradayCreditsTrigger()) != 0 {
      qsAttach.SetFact(EdgerunnersFacts.FaradayCreditsTrigger(), 0);
    }
    this.SanitizePlayerRestrictionsOnLoad();
    this.RecoverPendingFirstSurfaceFlashIfNeeded();
  }

  private func RecoverPendingFirstSurfaceFlashIfNeeded() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if IsDefined(qs) && qs.GetFact(EdgerunnersFacts.FirstEscapePhase()) == 5 {
      let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
      if IsDefined(encSys) {
        encSys.FinalizeMikoshiFirstSurfaceFlash();
      }
    }
  }

  // Ensures V is never soft-locked with mod-owned movement/weapon/glitch/ForceKill restrictions across reloads,
  // while never stripping vanilla quest restrictions when our mod does not own the lock.
  private func SanitizePlayerRestrictionsOnLoad() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if IsDefined(qs) && qs.GetFact(EdgerunnersFacts.RelicSeizureActive()) == 1 {
      this.ClearRelicSeizureEffects();
    }
    if !this.m_faradayTraceActive && !this.m_faradayCreditsActive {
      this.SetFaradayWorldVoMuted(false);
      if IsDefined(qs) && qs.GetFact(EdgerunnersFacts.FaradayTraceLockActive()) == 1 {
        this.ClearFaradayTraceEffects();
      } else {
        let playerClean: ref<GameObject> = this.GetLocalPlayer();
        if IsDefined(playerClean) {
          let gmsClean: ref<GodModeSystem> = GameInstance.GetGodModeSystem(gi);
          if IsDefined(gmsClean) {
            gmsClean.RemoveGodMode(playerClean.GetEntityID(), gameGodModeType.Invulnerable, n"EdgerunnersFaradayTrap");
          }
        }
        if IsDefined(qs) && qs.GetFact(n"block_death_menu") != 0 && qs.GetFact(n"q115_active") == 0 {
          qs.SetFact(n"block_death_menu", 0);
        }
      }
    }
    if IsDefined(qs) && qs.GetFact(EdgerunnersFacts.SpikedBdLockActive()) == 1 {
      this.ClearSpikedBdKnockoutEffects();
    }
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    if IsDefined(castSys) {
      castSys.ClearTeleportGuardIfIdle();
    }
    if IsDefined(qs) {
      let q203Out: Int32 = qs.GetFact(EdgerunnersFacts.Q203OptOut());
      let q204Out: Int32 = qs.GetFact(EdgerunnersFacts.Q204OptOut());
      if q203Out >= 1 {
        this.CompleteEpilogueJournalQuest(gi, "quests/main_quest/epilogues/q203_legend", true, false);
      }
      if q204Out >= 1 {
        this.CompleteEpilogueJournalQuest(gi, "quests/main_quest/epilogues/q204_reborn", true, false);
      }
      if q203Out >= 1 || q204Out >= 1 {
        let player: ref<GameObject> = this.GetLocalPlayer();
        let playerPuppet: ref<PlayerPuppet> = player as PlayerPuppet;
        if IsDefined(playerPuppet) && PlayerPuppet.GetSceneTier(playerPuppet) > 1 {
          this.StripEpilogueRestrictions();
          this.ForceSceneTier1FullGameplay(player);
        }
        if qs.GetFact(EdgerunnersFacts.EpilogueFreeroamRestored()) == 0 {
          this.StripEpilogueRestrictions();
          this.StartEpilogueOptOutRestorePoll(q204Out >= 1);
        }
      }
      let firstEscPhase: Int32 = qs.GetFact(EdgerunnersFacts.FirstEscapePhase());
      let raidPhase: Int32 = qs.GetFact(EdgerunnersFacts.MikoshiRaidPhase());
      if (firstEscPhase == 3 || firstEscPhase == 4 || (raidPhase >= 1 && raidPhase <= 4))
        && qs.GetFact(EdgerunnersFacts.Q116CyberspaceActive()) == 0 {
        let playerEsc: ref<GameObject> = this.GetLocalPlayer();
        let playerEscPuppet: ref<PlayerPuppet> = playerEsc as PlayerPuppet;
        if IsDefined(playerEscPuppet)
          && !VehicleComponent.IsMountedToVehicle(gi, playerEsc)
          && PlayerPuppet.GetSceneTier(playerEscPuppet) == 2 {
          this.StripEpilogueRestrictions();
          this.ForceSceneTier1FullGameplay(playerEsc);
          EdgerunnersMortalitySystem.SweepWeaponBlockingRestrictions(gi, playerEsc, "MikoshiEscapeLoad");
          StatusEffectHelper.RemoveStatusEffect(playerEsc, t"GameplayRestriction.Tier2Locomotion", 999u);
          StatusEffectHelper.RemoveStatusEffect(playerEsc, t"GameplayRestriction.Tier2LocomotionSlow", 999u);
          StatusEffectHelper.RemoveStatusEffect(playerEsc, t"GameplayRestriction.Tier2LocomotionFast", 999u);
          StatusEffectHelper.RemoveStatusEffect(playerEsc, t"GameplayRestriction.DriverCombatFirearms", 999u);
        }
      }
      if qs.GetFact(EdgerunnersFacts.Q116CyberspaceActive()) == 0 {
        let uiLoad: ref<UISystem> = GameInstance.GetUISystem(gi);
        if IsDefined(uiLoad) && Equals(uiLoad.GetHudEntryForcedVisibility(n"player_health_bar"), worlduiEntryVisibility.ForceHide) {
          this.RestoreFullHudVisibility(gi, false);
        }
      }
    }
  }

  // ---------------------------------------------------------------------------
  // 1. Johnny's Rage Relic Seizure (Real 2.51 StatusEffectSystem Stack)
  // ---------------------------------------------------------------------------

  // Drops V to a crouch/kneel, locks weapons & combat cyberware, and triggers heavy Relic malfunction.
  public func TriggerRelicSeizure(durationSeconds: Float, opt customBanner: String) -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
    if !IsDefined(player) || !IsDefined(ses) {
      return;
    }

    // Latch RelicSeizureActive BEFORE applying restrictions so SanitizePlayerRestrictionsOnLoad clears them on mid-seizure reload.
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if IsDefined(qs) {
      qs.SetFact(EdgerunnersFacts.RelicSeizureActive(), 1);
    }
    let encSysLock: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
    if IsDefined(encSysLock) {
      encSysLock.InvalidateSafeZoneBypassCache();
    }

    let pid: EntityID = player.GetEntityID();
    ses.ApplyStatusEffect(pid, t"BaseStatusEffect.JohnnySicknessHeavy");
    ses.ApplyStatusEffect(pid, t"GameplayRestriction.NoWeapons");
    ses.ApplyStatusEffect(pid, t"GameplayRestriction.NoCombat");
    ses.ApplyStatusEffect(pid, t"GameplayRestriction.ForceCrouch");
    ses.ApplyStatusEffect(pid, t"GameplayRestriction.NoMovement");

    let banner: String = StrLen(customBanner) > 0
      ? customBanner
      : this.ResolveLocalizedOrFallback(
          n"Edgerunners2076_HUD_RelicSeizure",
          "RELIC MALFUNCTION — JOHNNY RAGE SEIZURE: WEAPONS LOCKED"
        );
    this.ShowWarningBanner(banner, durationSeconds > 0.0 ? durationSeconds : EdgerunnersConfig.RelicSeizureLockoutSeconds(), SimpleMessageType.Relic, true);

    let clearDuration: Float = durationSeconds > 0.0 ? durationSeconds : EdgerunnersConfig.RelicSeizureLockoutSeconds();
    this.CancelRelicClearTimer();
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
    if IsDefined(ds) {
      this.m_relicSeizureClearDelayID = ds.DelayCallback(
        EdgerunnersRelicSeizureClearCallback.Create(this),
        clearDuration,
        false
      );
    }

    this.DebugLog(s"Triggered Johnny rage Relic seizure for \(clearDuration)s.");
  }

  public func ClearRelicSeizureEffects() -> Void {
    this.CancelRelicClearTimer();
    this.RemoveRelicSeizureStatusEffects();
    let encSysUnlock: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(this.GetGameInstance());
    if IsDefined(encSysUnlock) {
      encSysUnlock.InvalidateSafeZoneBypassCache();
    }

    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(this.GetGameInstance());
    if IsDefined(stateSys) {
      stateSys.ClearRelicSeizure();
    }
    this.DebugLog("Cleared Johnny rage Relic seizure effects.");
  }

  private func RemoveRelicSeizureStatusEffects() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
    if !IsDefined(player) || !IsDefined(ses) {
      return;
    }

    let pid: EntityID = player.GetEntityID();
    ses.RemoveStatusEffect(pid, t"BaseStatusEffect.JohnnySicknessHeavy");
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoWeapons");
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoCombat");
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.ForceCrouch");
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoMovement");
  }

  // ---------------------------------------------------------------------------
  // 2. Faraday Blackmail SMS -> 3.0s Enemy Netrunner Trace -> Lethal Synapse Burnout
  // ---------------------------------------------------------------------------

  public func StartFaradayNetrunnerTraceSequence() -> Void {
    if this.m_faradayTraceActive {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    if !IsDefined(player) {
      return;
    }

    this.m_faradayTraceActive = true;
    this.m_faradayTraceStartTime = EngineTime.ToFloat(GameInstance.GetEngineTime(gi));
    this.m_faradayTraceElapsed = 0.0;
    SaveLocksManager.RequestSaveLockAdd(gi, n"PlayerBeingHacked");

    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if IsDefined(qs) {
      qs.SetFact(EdgerunnersFacts.FaradayTraceLockActive(), 1);
    }
    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
    if IsDefined(ses) {
      ses.ApplyStatusEffect(player.GetEntityID(), t"GameplayRestriction.NoPhone");
    }

    let bbSys: ref<BlackboardSystem> = GameInstance.GetBlackboardSystem(gi);
    if IsDefined(bbSys) {
      let defs: ref<UI_HUDProgressBarDef> = GetAllBlackboardDefs().UI_HUDProgressBar;
      let bb: ref<IBlackboard> = bbSys.Get(defs);
      if IsDefined(bb) {
        bb.SetString(defs.Header, "ENEMY NETRUNNER TRACE", true);
        bb.SetString(defs.BottomText, "SYNAPSE BURNOUT", true);
        bb.SetString(defs.CompletedText, "TRACE COMPLETE", true);
        bb.SetString(defs.FailedText, "", true);
        bb.SetVariant(defs.MessageType, ToVariant(SimpleMessageType.Reveal), true);
        bb.SetFloat(defs.Progress, 0.0, true);
        bb.SetBool(defs.Active, true, true);
      }
    }

    GameObject.PlaySoundEvent(player, n"ui_focus_mode_scanning_qh");
    GameObjectEffectHelper.StartEffectEvent(player, n"hacking_glitch_low");

    this.ScheduleNextFaradayTraceTick();
    FTLog("[Edgerunners2076:Feedback] StartFaradayNetrunnerTraceSequence: 3.0s netrunner trace started.");
  }

  private func ScheduleNextFaradayTraceTick() -> Void {
    this.CancelFaradayTraceTimer();
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
    if IsDefined(ds) {
      this.m_faradayTraceDelayID = ds.DelayCallback(
        EdgerunnersFaradayTraceTickCallback.Create(this),
        0.05,
        false
      );
    }
  }

  public func OnFaradayTraceTick() -> Void {
    this.m_faradayTraceDelayID = GetInvalidDelayID();
    if !this.m_faradayTraceActive {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    let now: Float = EngineTime.ToFloat(GameInstance.GetEngineTime(gi));
    this.m_faradayTraceElapsed = now - this.m_faradayTraceStartTime;
    let progress: Float = ClampF(this.m_faradayTraceElapsed / 3.0, 0.0, 1.0);

    let bbSys: ref<BlackboardSystem> = GameInstance.GetBlackboardSystem(gi);
    if IsDefined(bbSys) {
      let defs: ref<UI_HUDProgressBarDef> = GetAllBlackboardDefs().UI_HUDProgressBar;
      let bb: ref<IBlackboard> = bbSys.Get(defs);
      if IsDefined(bb) {
        bb.SetFloat(defs.Progress, progress, true);
      }
    }

    if this.m_faradayTraceElapsed >= 3.0 {
      this.FinalizeFaradaySynapseBurnout();
    } else {
      this.ScheduleNextFaradayTraceTick();
    }
  }

  public func ForceUnmountPlayerFromVehicleIfMounted(player: ref<GameObject>) -> Bool {
    if !IsDefined(player) {
      return false;
    }
    let gi: GameInstance = this.GetGameInstance();
    if !VehicleComponent.IsMountedToVehicle(gi, player) {
      return false;
    }

    let mf: ref<IMountingFacility> = GameInstance.GetMountingFacility(gi);
    let ws: ref<WorkspotGameSystem> = GameInstance.GetWorkspotSystem(gi);
    if IsDefined(mf) {
      let info: MountingInfo = mf.GetMountingInfoSingleWithObjects(player);
      let veh: ref<VehicleObject> = GameInstance.FindEntityByID(gi, info.parentId) as VehicleObject;
      if IsDefined(veh) {
        veh.ForceBrakesUntilStoppedOrFor(2.0);
        if IsDefined(ws) {
          ws.UnmountFromVehicle(veh, player, true);
        }
      }
      if IsDefined(ws) {
        ws.StopNpcInWorkspot(player);
      }
      let req: ref<UnmountingRequest> = new UnmountingRequest();
      req.lowLevelMountingInfo = info;
      let md: ref<MountEventData> = new MountEventData();
      md.isInstant = true;
      req.mountData = md;
      mf.Unmount(req);
    } else if IsDefined(ws) {
      ws.StopNpcInWorkspot(player);
    }

    let playerPuppet: ref<PlayerPuppet> = player as PlayerPuppet;
    if IsDefined(playerPuppet) {
      let psmBB: ref<IBlackboard> = playerPuppet.GetPlayerStateMachineBlackboard();
      if IsDefined(psmBB) {
        let psmDefs: ref<PlayerStateMachineDef> = GetAllBlackboardDefs().PlayerStateMachine;
        psmBB.SetInt(psmDefs.Vehicle, EnumInt(gamePSMVehicle.Default), true);
        psmBB.SetBool(psmDefs.MountedToVehicle, false, true);
        psmBB.SetBool(psmDefs.MountedToVehicleInDriverSeat, false, true);
      }
    }
    this.DebugLog("Force-unmounted V from vehicle prior to Faraday Synapse Burnout flatline.");
    return true;
  }

  private func FinalizeFaradaySynapseBurnout() -> Void {
    this.m_faradayTraceActive = false;
    this.CancelFaradayTraceTimer();
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();

    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
    if IsDefined(encSys) {
      encSys.ForceClosePhoneAndModalUI();
    }
    let ts: ref<TimeSystem> = GameInstance.GetTimeSystem(gi);
    if IsDefined(ts) {
      ts.UnsetTimeDilation(n"radial");
      ts.UnsetTimeDilation(n"hubMenu");
    }

    let bbSys: ref<BlackboardSystem> = GameInstance.GetBlackboardSystem(gi);
    if IsDefined(bbSys) {
      let defs: ref<UI_HUDProgressBarDef> = GetAllBlackboardDefs().UI_HUDProgressBar;
      let bb: ref<IBlackboard> = bbSys.Get(defs);
      if IsDefined(bb) {
        bb.SetBool(defs.Active, false, true);
      }
    }
    SaveLocksManager.RequestSaveLockRemove(gi, n"PlayerBeingHacked");

    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if IsDefined(stateSys) {
      stateSys.RecordFaradayTraceKilled();
    }

    if !IsDefined(player) {
      return;
    }

    GameObjectEffectHelper.StopEffectEvent(player, n"hacking_glitch_low");
    GameObject.PlaySoundEvent(player, n"quickhack_synapse_burnout");
    GameObject.PlaySoundEvent(player, n"ui_death_hacked");
    GameObjectEffectHelper.StartEffectEvent(player, n"hacks_brain_bolt");
    GameObjectEffectHelper.StartEffectEvent(player, n"hacks_brain_bolt_kill");
    GameObjectEffectHelper.StartEffectEvent(player, n"hacking_interference_shot");

    this.m_faradaySuicideEndingPending = true;

    let wasMounted: Bool = this.ForceUnmountPlayerFromVehicleIfMounted(player);
    if wasMounted {
      this.CancelPostUnmountFlatlineTimer();
      let dsUnmount: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
      if IsDefined(dsUnmount) {
        this.m_postUnmountFlatlineDelayID = dsUnmount.DelayCallback(
          EdgerunnersPostUnmountFlatlineCallback.Create(this),
          0.15,
          false
        );
        this.DebugLog("Faraday Synapse Burnout: V unmounted from vehicle; flatline scheduled in 0.15s.");
        return;
      }
    }

    this.ApplyBurnoutAndFlatlineNow(player);
  }

  public func OnPostUnmountFlatlineTick() -> Void {
    this.m_postUnmountFlatlineDelayID = GetInvalidDelayID();
    let player: ref<GameObject> = this.GetLocalPlayer();
    if IsDefined(player) {
      this.ApplyBurnoutAndFlatlineNow(player);
    }
  }

  public func SetFaradayWorldVoMuted(muted: Bool) -> Void {
    let audioSys: ref<AudioSystem> = GameInstance.GetAudioSystem(this.GetGameInstance());
    if IsDefined(audioSys) {
      audioSys.Play(muted ? n"ST_Loading_Screen_On_Set_State" : n"ST_Loading_Screen_Off_Set_State");
    }
  }

  private func ApplyBurnoutAndFlatlineNow(player: ref<GameObject>) -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let qsLock: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if IsDefined(qsLock) {
      qsLock.SetFact(EdgerunnersFacts.FaradayTraceLockActive(), 1);
      qsLock.SetFact(n"block_death_menu", 1);
    }
    let pid: EntityID = player.GetEntityID();
    let gms: ref<GodModeSystem> = GameInstance.GetGodModeSystem(gi);
    if IsDefined(gms) {
      gms.AddGodMode(pid, gameGodModeType.Invulnerable, n"EdgerunnersFaradayTrap");
    }
    let sps: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(gi);
    if IsDefined(sps) {
      sps.RequestSettingStatPoolValue(Cast<StatsObjectID>(pid), gamedataStatPoolType.Health, 1.0, player, true, true);
    }
    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
    if IsDefined(ses) {
      ses.ApplyStatusEffect(pid, t"GameplayRestriction.NoWeapons");
      ses.ApplyStatusEffect(pid, t"GameplayRestriction.NoMovement");
      ses.ApplyStatusEffect(pid, t"GameplayRestriction.NoCombat");
      ses.ApplyStatusEffect(pid, t"GameplayRestriction.NoPhone");
      ses.ApplyStatusEffect(pid, t"GameplayRestriction.BlockFastTravelQuest");
    }

    GameObjectEffectHelper.StartEffectEvent(player, n"dying");
    this.SetFaradayWorldVoMuted(true);
    this.StartFaradayBlackFadeOut();

    // Mirror vanilla q115_death: keep V alive at 1% HP + Invulnerable so QuestsSystem ticks
    // q115_00_hanako [40] / cyberpunk2077 immediately at +2.0s and opens MenuScenario_FinalBoards.
    this.CancelFaradayEndingTimer();
    this.CancelFaradayUnlockPulseTimer();
    this.CancelFlatlineRetryTimer();
    this.CancelFaradaySafetyWatchdogTimer();
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
    if IsDefined(ds) {
      this.m_faradayEndingDelayID = ds.DelayCallback(
        EdgerunnersFaradayEndingDelayCallback.Create(this),
        2.0,
        false
      );
    }
    FTLog("[Edgerunners2076:Feedback] ApplyBurnoutAndFlatlineNow: alive-at-1%-HP burnout + black fade started (q115_death pattern); CR2W FinalBoards trigger scheduled in +2.0s.");
  }

  public func ArmFaradayEndingWatchdog() -> Void {
    this.CancelFaradaySafetyWatchdogTimer();
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
    if IsDefined(ds) {
      this.m_faradaySafetyWatchdogDelayID = ds.DelayCallback(
        EdgerunnersFaradayEndingWatchdogCallback.Create(this),
        7.5,
        false
      );
    }
  }

  public func OnFaradayEndingDelayTick() -> Void {
    this.m_faradayEndingDelayID = GetInvalidDelayID();
    if (!this.m_faradaySuicideEndingPending && !this.m_faradayCreditsActive) || this.m_faradayCr2wTriggered || this.m_faradayFinalBoardsEntered || this.m_faradayCreditsShown {
      return;
    }
    let player: ref<GameObject> = this.GetLocalPlayer();
    this.FireFaradayCr2wCreditsNow(player);
  }

  private const func IsHanakoPauseNodeLive(gi: GameInstance, qs: ref<QuestsSystem>) -> Bool {
    if !IsDefined(qs) || qs.GetFact(n"q115_done") != 0 || qs.GetFact(n"im_sorry_little_one") != 0 {
      return false;
    }
    if qs.GetFact(n"q115_active") == 1 {
      return true;
    }
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    if IsDefined(jm) {
      let hanakoObj: wref<JournalEntry> = jm.GetEntryByString("quests/meta/02_sickness/q115/02_meet_hanako", "gameJournalQuestObjective");
      if IsDefined(hanakoObj) && Equals(jm.GetEntryState(hanakoObj), gameJournalEntryState.Active) {
        return true;
      }
    }
    return false;
  }

  public func FireFaradayCr2wCreditsNow(player: ref<GameObject>) -> Void {
    if this.m_faradayCr2wTriggered || this.m_faradayCreditsShown || this.m_faradayFinalBoardsEntered {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    this.m_faradayCr2wTriggered = true;
    this.m_faradayCreditsActive = true;
    this.m_faradaySuicideEndingPending = false;
    this.m_faradayPulsedImSorry = false;
    this.CancelFaradayEndingTimer();
    this.CancelFaradayUnlockPulseTimer();
    this.CancelFaradaySafetyWatchdogTimer();

    if IsDefined(player) {
      let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
      if IsDefined(ses) {
        ses.RemoveStatusEffect(player.GetEntityID(), t"GameplayRestriction.BlockAllMenu", 999u);
      }
      GameObjectEffectHelper.StopEffectEvent(player, n"dying");
      GameObjectEffectHelper.StopEffectEvent(player, n"hacks_brain_bolt");
      GameObjectEffectHelper.StopEffectEvent(player, n"hacks_brain_bolt_kill");
      GameObjectEffectHelper.StopEffectEvent(player, n"hacking_interference_shot");
    }
    let ts: ref<TimeSystem> = GameInstance.GetTimeSystem(gi);
    if IsDefined(ts) {
      ts.UnsetTimeDilation(n"radial");
      ts.UnsetTimeDilation(n"hubMenu");
    }

    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if IsDefined(qs) {
      qs.SetFact(EdgerunnersFacts.FaradayCreditsTrigger(), 1);
      if this.IsHanakoPauseNodeLive(gi, qs) {
        this.m_faradayPulsedImSorry = true;
        qs.SetFact(n"im_sorry_little_one", 1);
      }
    }

    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
    if IsDefined(ds) {
      this.m_faradayUnlockPulseDelayID = ds.DelayCallback(
        EdgerunnersFaradayUnlockPulseCallback.Create(this),
        1.5,
        false
      );
      this.m_faradaySafetyWatchdogDelayID = ds.DelayCallback(
        EdgerunnersFaradayEndingWatchdogCallback.Create(this),
        5.0,
        false
      );
    }
    FTLog(s"[Edgerunners2076:Feedback] FireFaradayCr2wCreditsNow: set edgerunners_faraday_credits_trigger=1, pulsedImSorry=\(this.m_faradayPulsedImSorry) (CR2W forceOpenDuringFadeout=1), armed +1.5s fallback and +5.0s watchdog.");
  }

  public func OnFaradayUnlockPulseTick() -> Void {
    this.m_faradayUnlockPulseDelayID = GetInvalidDelayID();
    if this.m_faradayFinalBoardsEntered || this.m_faradayCreditsShown || !this.m_faradayCreditsActive {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if IsDefined(qs) && qs.GetFact(EdgerunnersFacts.FaradayCreditsTrigger()) >= 1 {
      if this.m_faradayPulsedImSorry {
        qs.SetFact(n"im_sorry_little_one", 0);
      }
      qs.SetFact(EdgerunnersFacts.FaradayCreditsTrigger(), 0);
    }
    this.m_faradayPulsedImSorry = false;
    let player: ref<GameObject> = this.GetLocalPlayer();
    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
    if IsDefined(ses) && IsDefined(player) {
      ses.RemoveStatusEffect(player.GetEntityID(), t"GameplayRestriction.BlockAllMenu", 999u);
    }
    let uiSys: ref<UISystem> = GameInstance.GetUISystem(gi);
    let queuedShow: Bool = false;
    if IsDefined(uiSys) {
      let tvData: ref<EdgerunnersTvCreditsData> = new EdgerunnersTvCreditsData();
      tvData.isFaradayTrap = true;
      tvData.isFinalBoards = false;
      tvData.showRewardPrompt = false;
      let showEvt: ref<inkMenuInstance_SpawnEvent> = new inkMenuInstance_SpawnEvent();
      showEvt.Init(n"OnShowFaradayDeathCredits", tvData);
      uiSys.QueueEvent(showEvt);
      queuedShow = true;
    }
    FTLog(s"[Edgerunners2076:Feedback] OnFaradayUnlockPulseTick (fallback): queuedShow=\(queuedShow).");
  }

  public func OnFaradayEndingWatchdogTick() -> Void {
    this.m_faradaySafetyWatchdogDelayID = GetInvalidDelayID();
    if this.m_faradayCreditsShown || (!this.m_faradayCreditsActive && !this.m_faradaySuicideEndingPending) {
      return;
    }
    FTLog(s"[Edgerunners2076:Feedback] WARNING: FinalBoards did not appear within 5.0s (finalBoardsEntered=\(this.m_faradayFinalBoardsEntered)); falling back to vanilla DeathMenu.");
    let wasPulsedImSorry: Bool = this.m_faradayPulsedImSorry;
    this.m_faradaySuicideEndingPending = false;
    this.m_faradayCreditsActive = false;
    this.m_faradayFinalBoardsEntered = false;
    this.m_faradayCr2wTriggered = false;
    this.m_faradayPulsedImSorry = false;
    this.DestroyFaradayBlackFadeWidget();
    this.SetFaradayWorldVoMuted(false);
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if IsDefined(qs) {
      if qs.GetFact(EdgerunnersFacts.FaradayCreditsTrigger()) >= 1 {
        if wasPulsedImSorry {
          qs.SetFact(n"im_sorry_little_one", 0);
        }
        qs.SetFact(EdgerunnersFacts.FaradayCreditsTrigger(), 0);
      }
      qs.SetFact(n"block_death_menu", 0);
    }
    let player: ref<GameObject> = this.GetLocalPlayer();
    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
    if IsDefined(ses) && IsDefined(player) {
      ses.RemoveStatusEffect(player.GetEntityID(), t"GameplayRestriction.BlockAllMenu", 999u);
    }
    let uiSys: ref<UISystem> = GameInstance.GetUISystem(gi);
    if IsDefined(uiSys) {
      let unlockEvt: ref<inkMenuInstance_SpawnAddressedEvent> = new inkMenuInstance_SpawnAddressedEvent();
      unlockEvt.Init(n"MenuScenario_Idle", n"OnUnlockAll");
      uiSys.QueueEvent(unlockEvt);

      let deathEvt: ref<inkMenuInstance_SpawnEvent> = new inkMenuInstance_SpawnEvent();
      deathEvt.Init(n"OnShowDeathMenu");
      uiSys.QueueEvent(deathEvt);
    }
  }

  public func MarkFaradayFinalBoardsEntered() -> Void {
    this.m_faradayFinalBoardsEntered = true;
  }

  public const func IsFaradayCreditsShown() -> Bool {
    return this.m_faradayCreditsShown;
  }

  public func SetRebeccaDeathCreditsPending(pending: Bool) -> Void {
    this.m_rebeccaDeathCreditsPending = pending;
  }

  public const func IsRebeccaDeathCreditsPending() -> Bool {
    return this.m_rebeccaDeathCreditsPending;
  }

  public func TriggerRebeccaShotgunFlatline(player: ref<GameObject>) -> Void {
    if !IsDefined(player) {
      return;
    }
    this.m_rebeccaDeathCreditsPending = true;
    this.ExecutePlayerFlatlineNow(player);
  }

  // Opens WNS TV end-credits directly for Rebecca's motel shotgun flatline without mutating any Embers/Faraday quest facts.
  public func FireRebeccaTvCreditsNow(player: ref<GameObject>) -> Void {
    if this.m_faradayCreditsShown || this.m_faradayFinalBoardsEntered {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    this.m_rebeccaDeathCreditsPending = false;
    this.m_faradayCreditsActive = true;
    this.CancelFaradayEndingTimer();
    this.CancelFaradayUnlockPulseTimer();
    this.CancelFaradaySafetyWatchdogTimer();

    if IsDefined(player) {
      let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
      if IsDefined(ses) {
        ses.RemoveStatusEffect(player.GetEntityID(), t"GameplayRestriction.BlockAllMenu", 999u);
      }
      GameObjectEffectHelper.StopEffectEvent(player, n"dying");
    }
    let ts: ref<TimeSystem> = GameInstance.GetTimeSystem(gi);
    if IsDefined(ts) {
      ts.UnsetTimeDilation(n"radial");
      ts.UnsetTimeDilation(n"hubMenu");
    }
    let uiSys: ref<UISystem> = GameInstance.GetUISystem(gi);
    if IsDefined(uiSys) {
      let tvData: ref<EdgerunnersTvCreditsData> = new EdgerunnersTvCreditsData();
      tvData.isFaradayTrap = true;
      tvData.isFinalBoards = false;
      tvData.showRewardPrompt = false;
      let showEvt: ref<inkMenuInstance_SpawnEvent> = new inkMenuInstance_SpawnEvent();
      showEvt.Init(n"OnShowFaradayDeathCredits", tvData);
      uiSys.QueueEvent(showEvt);
    }
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
    if IsDefined(ds) {
      this.m_faradaySafetyWatchdogDelayID = ds.DelayCallback(
        EdgerunnersFaradayEndingWatchdogCallback.Create(this),
        5.0,
        false
      );
    }
    FTLog("[Edgerunners2076:Feedback] FireRebeccaTvCreditsNow: queued OnShowFaradayDeathCredits (zero Embers fact mutation) + 5.0s watchdog.");
  }

  public func MarkFaradayCreditsShown() -> Void {
    this.m_faradayCreditsShown = true;
    this.m_faradaySuicideEndingPending = false;
    this.m_rebeccaDeathCreditsPending = false;
    this.CancelFaradayUnlockPulseTimer();
    this.CancelFaradaySafetyWatchdogTimer();
  }

  public func ClearFaradayCreditsState() -> Void {
    let wasPulsedImSorry: Bool = this.m_faradayPulsedImSorry;
    this.m_faradaySuicideEndingPending = false;
    this.m_rebeccaDeathCreditsPending = false;
    this.m_faradayCreditsActive = false;
    this.m_faradayCreditsShown = false;
    this.m_faradayFinalBoardsEntered = false;
    this.m_faradayCr2wTriggered = false;
    this.m_faradayPulsedImSorry = false;
    this.m_reaperDeathCreditsActive = false;
    this.DestroyFaradayBlackFadeWidget();
    this.SetFaradayWorldVoMuted(false);
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGameInstance());
    if IsDefined(qs) && qs.GetFact(EdgerunnersFacts.FaradayCreditsTrigger()) >= 1 {
      if wasPulsedImSorry {
        qs.SetFact(n"im_sorry_little_one", 0);
      }
      qs.SetFact(EdgerunnersFacts.FaradayCreditsTrigger(), 0);
    }
    this.CancelFaradayEndingTimer();
    this.CancelFaradayUnlockPulseTimer();
    this.CancelFaradaySafetyWatchdogTimer();
  }

  public const func IsReaperDeathCreditsActive() -> Bool {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGameInstance());
    if IsDefined(qs) && qs.GetFact(EdgerunnersFacts.FirstEscapePhase()) >= 1 {
      return false;
    }
    if this.m_reaperDeathCreditsActive {
      return true;
    }
    return IsDefined(qs)
      && qs.GetFact(EdgerunnersFacts.ReaperDeathCredits()) == 1
      && qs.GetFact(n"q115_done") == 0
      && qs.GetFact(n"q115_did_it_solo") == 0;
  }

  public func SetReaperDeathCreditsActive(active: Bool) -> Void {
    this.m_reaperDeathCreditsActive = active;
  }

  public func ClearReaperDeathCreditsState() -> Void {
    this.m_reaperDeathCreditsActive = false;
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGameInstance());
    if IsDefined(qs) && qs.GetFact(EdgerunnersFacts.ReaperDeathCredits()) != 0 {
      qs.SetFact(EdgerunnersFacts.ReaperDeathCredits(), 0);
    }
  }

  public func OnFlatlineRetryTick() -> Void {
    this.m_flatlineRetryDelayID = GetInvalidDelayID();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let playerPuppet: ref<PlayerPuppet> = player as PlayerPuppet;
    if IsDefined(playerPuppet) && !playerPuppet.IsDead() {
      this.ExecutePlayerFlatlineNow(player);
      this.DebugLog("Faraday Synapse Burnout 0.25s retry executed.");
    }
  }

  public const func IsFaradaySuicideEndingPending() -> Bool {
    return this.m_faradaySuicideEndingPending;
  }

  public func ConsumeFaradaySuicideEndingPending() -> Bool {
    if this.m_faradaySuicideEndingPending {
      this.m_faradaySuicideEndingPending = false;
      return true;
    }
    return false;
  }

  public func SetFaradayCreditsActive(active: Bool) -> Void {
    this.m_faradayCreditsActive = active;
  }

  public const func IsFaradayCreditsActive() -> Bool {
    return this.m_faradayCreditsActive;
  }

  public const func IsFaradayFinalBoardsEntered() -> Bool {
    return this.m_faradayFinalBoardsEntered;
  }

  public const func GetTrapFeedbackDebugState() -> String {
    let relicSeizure: Bool = this.m_relicSeizureClearDelayID != GetInvalidDelayID();
    return s"traceActive=\(this.m_faradayTraceActive) traceElapsed=\(this.m_faradayTraceElapsed) relicSeizure=\(relicSeizure) rebCreditsPending=\(this.m_rebeccaDeathCreditsPending) faradayCreditsActive=\(this.m_faradayCreditsActive) faradayFinalBoards=\(this.m_faradayFinalBoardsEntered)";
  }

  private func ExecutePlayerFlatlineNow(player: ref<GameObject>) -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let pid: EntityID = player.GetEntityID();
    let statsID: StatsObjectID = Cast<StatsObjectID>(pid);

    // Clear DebugCheatsSystem God flags if active.
    let dcs: ref<DebugCheatsSystem> = GameInstance.GetDebugCheatsSystem(gi);
    if IsDefined(dcs) {
      dcs.EnableCheat(player, gamecheatsystemFlag.God_Immortal, false);
      dcs.EnableCheat(player, gamecheatsystemFlag.God_Invulnerable, false);
    }

    // Strip ALL player Invulnerable/Immortal sources and disable GodMode override.
    let gms: ref<GodModeSystem> = GameInstance.GetGodModeSystem(gi);
    if IsDefined(gms) {
      let invSources: array<CName> = gms.GetGodModeSources(pid, gameGodModeType.Invulnerable);
      let i: Int32 = 0;
      while i < ArraySize(invSources) {
        gms.RemoveGodMode(pid, gameGodModeType.Invulnerable, invSources[i]);
        i += 1;
      }
      let immSources: array<CName> = gms.GetGodModeSources(pid, gameGodModeType.Immortal);
      let j: Int32 = 0;
      while j < ArraySize(immSources) {
        gms.RemoveGodMode(pid, gameGodModeType.Immortal, immSources[j]);
        j += 1;
      }
      gms.DisableOverride(pid, n"Default");
      gms.ClearGodMode(pid, n"Default");
    }

    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
    if IsDefined(ses) {
      ses.RemoveStatusEffect(pid, t"BaseStatusEffect.Invulnerable");
      ses.RemoveStatusEffect(pid, t"BaseStatusEffect.InvulnerableAfterDefeated");
    }

    // Multiply IsInvulnerable by 0.0, block Second Heart self-resurrection, and ensure death menu is unblocked.
    let ss: ref<StatsSystem> = GameInstance.GetStatsSystem(gi);
    if IsDefined(ss) {
      ss.RemoveAllModifiers(statsID, gamedataStatType.IsInvulnerable, true);
      ss.ForceModifier(statsID, RPGManager.CreateStatModifier(gamedataStatType.IsInvulnerable, gameStatModifierType.Multiplier, 0.0));
      ss.ForceModifier(statsID, RPGManager.CreateStatModifier(gamedataStatType.ForcePreventResurrect, gameStatModifierType.Additive, 1.0));
    }

    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if IsDefined(qs) {
      qs.SetFact(n"block_death_menu", 0);
    }

    // Bypass all StatPool custom limits and zero Health directly.
    let sps: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(gi);
    if IsDefined(sps) {
      sps.RequestSettingStatPoolValueCustomLimit(statsID, gamedataStatPoolType.Health, 0.0, null, true);
      sps.RequestSettingStatPoolMinValue(statsID, gamedataStatPoolType.Health, null);
      sps.RequestSettingStatPoolValue(statsID, gamedataStatPoolType.Health, 0.0, null, true, true);
      sps.RequestSettingStatPoolValueIgnoreChangeMode(statsID, gamedataStatPoolType.Health, 0.0, null, true);
    }

    StatusEffectHelper.ApplyStatusEffect(player, t"BaseStatusEffect.ForceKill");
    let playerPuppet: ref<PlayerPuppet> = player as PlayerPuppet;
    if IsDefined(playerPuppet) {
      let ps: ref<ScriptedPuppetPS> = playerPuppet.GetPuppetPS();
      if IsDefined(ps) {
        ps.SetIsDead(true);
      }
      playerPuppet.Kill(null, false, false);
    }
  }

  private func CancelFaradayTraceTimersAndFlags() -> Void {
    this.m_faradayTraceActive = false;
    this.m_faradayTraceStartTime = 0.0;
    this.m_faradayTraceElapsed = 0.0;
    this.m_faradaySuicideEndingPending = false;
    this.m_rebeccaDeathCreditsPending = false;
    this.m_faradayCreditsActive = false;
    this.m_faradayCreditsShown = false;
    this.m_faradayFinalBoardsEntered = false;
    this.m_faradayCr2wTriggered = false;
    this.m_faradayPulsedImSorry = false;
    this.m_reaperDeathCreditsActive = false;
    this.CancelFaradayTraceTimer();
    this.CancelPostUnmountFlatlineTimer();
    this.CancelFlatlineRetryTimer();
    this.CancelFaradayEndingTimer();
    this.CancelFaradayUnlockPulseTimer();
    this.CancelFaradaySafetyWatchdogTimer();
  }

  public func ClearFaradayTraceEffects() -> Void {
    this.CancelFaradayTraceTimersAndFlags();
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if IsDefined(qs) {
      qs.SetFact(EdgerunnersFacts.FaradayTraceLockActive(), 0);
    }
    let bbSys: ref<BlackboardSystem> = GameInstance.GetBlackboardSystem(gi);
    if IsDefined(bbSys) {
      let defs: ref<UI_HUDProgressBarDef> = GetAllBlackboardDefs().UI_HUDProgressBar;
      let bb: ref<IBlackboard> = bbSys.Get(defs);
      if IsDefined(bb) {
        bb.SetBool(defs.Active, false, true);
      }
    }
    SaveLocksManager.RequestSaveLockRemove(gi, n"PlayerBeingHacked");
    this.RemoveFaradayTraceStatusEffects();
    this.DebugLog("Cleared Faraday netrunner trace effects.");
  }

  private func RemoveFaradayTraceStatusEffects() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
    if !IsDefined(player) {
      return;
    }

    GameObjectEffectHelper.StopEffectEvent(player, n"dying");
    GameObjectEffectHelper.StopEffectEvent(player, n"hacking_glitch_low");
    GameObjectEffectHelper.StopEffectEvent(player, n"hacks_brain_bolt");
    GameObjectEffectHelper.StopEffectEvent(player, n"hacks_brain_bolt_kill");
    let pid: EntityID = player.GetEntityID();
    let gms: ref<GodModeSystem> = GameInstance.GetGodModeSystem(gi);
    if IsDefined(gms) {
      gms.RemoveGodMode(pid, gameGodModeType.Invulnerable, n"EdgerunnersFaradayTrap");
    }
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if IsDefined(qs) && qs.GetFact(n"block_death_menu") != 0 {
      qs.SetFact(n"block_death_menu", 0);
    }
    if IsDefined(ses) {
      ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoPhone");
      ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoWeapons");
      ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoMovement");
      ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoCombat");
      ses.RemoveStatusEffect(pid, t"GameplayRestriction.BlockFastTravelQuest");
      ses.RemoveStatusEffect(pid, t"BaseStatusEffect.BrainMeltQuestForceKill");
      ses.RemoveStatusEffect(pid, t"BaseStatusEffect.ForceKill");
    }
    let ss: ref<StatsSystem> = GameInstance.GetStatsSystem(gi);
    if IsDefined(ss) {
      ss.RemoveAllModifiers(Cast<StatsObjectID>(pid), gamedataStatType.ForcePreventResurrect, true);
    }
  }

  // ---------------------------------------------------------------------------
  // 3. Text-Only HUD Presentation Helpers (Localized + Immediate English Fallback)
  // ---------------------------------------------------------------------------

  public func ShowExtractionStartBanner(totalSeconds: Int32) -> Void {
    let baseText: String = this.ResolveLocalizedOrFallback(
      n"Edgerunners2076_HUD_ExtractionStart",
      "BADLANDS EXTRACTION: REACH EXIT VEHICLE BEFORE 0:00 (UNMARKED CACHE NEARBY)"
    );
    this.ShowWarningBanner(s"\(baseText) [\(totalSeconds)s]", 5.0, SimpleMessageType.Boss, true);
  }

  public func ShowExtractionCountdownBanner(secondsLeft: Int32) -> Void {
    let prefix: String = this.ResolveLocalizedOrFallback(
      n"Edgerunners2076_HUD_ExtractionCountdown",
      "BADLANDS EXTRACTION TIME REMAINING"
    );
    let msgType: SimpleMessageType = secondsLeft <= 15 ? SimpleMessageType.Negative : SimpleMessageType.Boss;
    this.ShowWarningBanner(s"\(prefix): \(secondsLeft)s", secondsLeft <= 5 ? 1.2 : 3.0, msgType, true);
  }

  public func ShowExtractionOutcomeBanner(outcome: EdgerunnersExtractionOutcome) -> Void {
    if Equals(outcome, EdgerunnersExtractionOutcome.LootedAndExtracted) {
      let text: String = this.ResolveLocalizedOrFallback(
        n"Edgerunners2076_HUD_ExtractionLooted",
        "EXTRACTED WITH CYBERSKELETON LIMITER OVERRIDE & APEX COUNTER-ICE"
      );
      this.ShowOnscreenMessage(text, 4.5);
    } else if Equals(outcome, EdgerunnersExtractionOutcome.ExtractedWithoutLoot) {
      let text: String = this.ResolveLocalizedOrFallback(
        n"Edgerunners2076_HUD_ExtractionNoLoot",
        "EXTRACTED WITHOUT OVERRIDE — BADLANDS CACHE SEALED"
      );
      this.ShowWarningBanner(text, 5.0, SimpleMessageType.Negative, true);
    } else if Equals(outcome, EdgerunnersExtractionOutcome.TimedOut) {
      let text: String = this.ResolveLocalizedOrFallback(
        n"Edgerunners2076_HUD_ExtractionTimeout",
        "TIME EXPIRED (0:00) — LUCY FLATLINE SIGNAL RECEIVED, RESCUE FAILED"
      );
      this.ShowWarningBanner(text, 6.0, SimpleMessageType.Negative, true);
    }
  }

  public func ShowGhostPingAlert() -> Void {
    let text: String = this.ResolveLocalizedOrFallback(
      n"Edgerunners2076_HUD_GhostPingAlert",
      "STABILIZATION FAILED: OVERRIDE MISSING — LAST KNOWN CACHE 5.0 KM (BADLANDS)"
    );
    this.ShowWarningBanner(text, 6.0, SimpleMessageType.Relic, true);
  }

  public func ShowTriageStartBanner(secondsLeft: Int32) -> Void {
    let prefix: String = this.ResolveLocalizedOrFallback(
      n"Edgerunners2076_HUD_TriageStart",
      "AV DOWN — WEYLAND KIA! TRIAGE: SAVE DAVID OR BREACH ROGUE'S HATCH"
    );
    this.ShowWarningBanner(s"\(prefix) [\(secondsLeft)s]", 5.0, SimpleMessageType.Boss, true);
  }

  public func ShowTriageResolvedBanner(choice: EdgerunnersTriageChoice) -> Void {
    if Equals(choice, EdgerunnersTriageChoice.SaveDavidFirst) {
      let text: String = this.ResolveLocalizedOrFallback(
        n"Edgerunners2076_HUD_TriageSaveDavid",
        "INTERCEPTING SMASHER — ROGUE CRAWLING CLEAR OF WRECKAGE"
      );
      this.ShowOnscreenMessage(text, 4.0);
    } else if Equals(choice, EdgerunnersTriageChoice.SaveRogueFirst) {
      let text: String = this.ResolveLocalizedOrFallback(
        n"Edgerunners2076_HUD_TriageSaveRogue",
        "BREACHING ROGUE'S AV HATCH — DAVID HOLDING AT 10% INTEGRITY"
      );
      this.ShowWarningBanner(text, 4.5, SimpleMessageType.Boss, true);
    }
  }

  public func ShowAllyBleedoutBanner(allyName: String, secondsLeft: Int32) -> Void {
    let prefix: String = this.ResolveLocalizedOrFallback(
      n"Edgerunners2076_HUD_AllyBleedout",
      "Ally critically wounded"
    );
    this.ShowWarningBanner(s"\(allyName) — \(prefix) (\(secondsLeft)s)", 1.5, SimpleMessageType.Negative, true);
  }

  public func ShowAllyRescuedBanner(allyName: String) -> Void {
    let prefix: String = this.ResolveLocalizedOrFallback(
      n"Edgerunners2076_HUD_AllyRescued",
      "Ally stabilized"
    );
    this.ShowOnscreenMessage(s"\(allyName) — \(prefix)", 3.5);
  }

  public func ShowAllyKiaBanner(allyName: String, locksStar: Bool) -> Void {
    let baseText: String = this.ResolveLocalizedOrFallback(
      n"Edgerunners2076_HUD_AllyKia",
      "Flatlined"
    );
    this.ShowWarningBanner(s"\(allyName) — \(baseText)", 4.5, SimpleMessageType.Negative, true);
  }

  public func ShowKiwiBdDecryptedBanner() -> Void {
    let text: String = this.ResolveLocalizedOrFallback(
      n"Edgerunners2076_HUD_KiwiBdDecrypted",
      "Spiked BD defused — retrieve the experimental immunoblockers in the Badlands and deliver them to David"
    );
    this.ShowWarningBanner(text, 5.0, SimpleMessageType.Relic, true);
  }

  public func ShowSeveredThreadBanner(romance: EdgerunnersRomanceId) -> Void {
    if Equals(romance, EdgerunnersRomanceId.Panam) {
      let text: String = this.ResolveLocalizedOrFallback(
        n"Edgerunners2076_HUD_SeveredThread_Panam",
        "With Panam Palmer's death, the thread of fate is severed. Restore a saved game, or persist in the doomed world you have created."
      );
      this.ShowWarningBanner(text, 10.0, SimpleMessageType.Negative, true);
    } else if Equals(romance, EdgerunnersRomanceId.Judy) {
      let text: String = this.ResolveLocalizedOrFallback(
        n"Edgerunners2076_HUD_SeveredThread_Judy",
        "With Judy Alvarez's death, the thread of fate is severed. Restore a saved game, or persist in the doomed world you have created."
      );
      this.ShowWarningBanner(text, 10.0, SimpleMessageType.Negative, true);
    }
  }

  // Strips lingering quest locks, clears scene/dialog time dilations, and closes modal UI
  // after an active romance quest fails (only when V is not in an unrelated Tier3+ scene).
  public func CleanupRomanceQuestFailRestrictions() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let playerPuppet: ref<PlayerPuppet> = player as PlayerPuppet;
    if !IsDefined(player) || !IsDefined(playerPuppet) {
      return;
    }
    if PlayerPuppet.GetSceneTier(playerPuppet) > EnumInt(GameplayTier.Tier2_StagedGameplay) {
      return;
    }
    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
    if IsDefined(ses) {
      let pid: EntityID = player.GetEntityID();
      ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoWeapons");
      ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoCombat");
      ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoMovement");
      ses.RemoveStatusEffect(pid, t"GameplayRestriction.ForceCrouch");
      ses.RemoveStatusEffect(pid, t"GameplayRestriction.BlockFastTravelQuest");
      ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoPhone");
      ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoDriving");
      ses.RemoveStatusEffect(pid, t"GameplayRestriction.BlockAllHubMenu");
    }
    let ts: ref<TimeSystem> = GameInstance.GetTimeSystem(gi);
    if IsDefined(ts) {
      ts.UnsetTimeDilation(n"scene");
      ts.UnsetTimeDilation(n"dialog");
    }
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
    if IsDefined(encSys) {
      encSys.ForceClosePhoneAndModalUI();
    }
  }

  // Raw text banner via UI_Notifications.WarningMessage (always pass pre-resolved string).
  public func ShowWarningBanner(text: String, duration: Float, msgType: SimpleMessageType, isInstant: Bool) -> Void {
    let bb: ref<IBlackboard> = GameInstance.GetBlackboardSystem(this.GetGameInstance()).Get(GetAllBlackboardDefs().UI_Notifications);
    if !IsDefined(bb) {
      return;
    }
    let msg: SimpleScreenMessage;
    msg.isShown = true;
    msg.duration = duration;
    msg.message = text;
    msg.isInstant = isInstant;
    msg.type = msgType;
    bb.SetVariant(GetAllBlackboardDefs().UI_Notifications.WarningMessage, ToVariant(msg), true);
  }

    // Cinematic onscreen text banner via UI_Notifications.OnscreenMessage.
  public func ShowOnscreenMessage(text: String, duration: Float) -> Void {
    let bb: ref<IBlackboard> = GameInstance.GetBlackboardSystem(this.GetGameInstance()).Get(GetAllBlackboardDefs().UI_Notifications);
    if !IsDefined(bb) {
      return;
    }
    let msg: SimpleScreenMessage;
    msg.isShown = true;
    msg.duration = duration;
    msg.message = text;
    msg.isInstant = true;
    msg.type = SimpleMessageType.Neutral;
    bb.SetVariant(GetAllBlackboardDefs().UI_Notifications.OnscreenMessage, ToVariant(msg), true);
  }

  // Native left-HUD notification card via UI_CustomQuestNotification (zero Codeware).
  public func ShowCustomQuestPopup(header: String, desc: String, fluffHeader: String, opt playSmsSound: Bool) -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let defs: ref<UI_CustomQuestNotificationDef> = GetAllBlackboardDefs().UI_CustomQuestNotification;
    let bb: ref<IBlackboard> = GameInstance.GetBlackboardSystem(gi).Get(defs);
    if IsDefined(bb) {
      let data: CustomQuestNotificationData;
      data.header = header;
      data.desc = desc;
      data.fluffHeader = fluffHeader;
      bb.SetVariant(defs.data, ToVariant(data), true);
    }
    if playSmsSound {
      let player: ref<GameObject> = this.GetLocalPlayer();
      if IsDefined(player) {
        GameObject.PlaySoundEvent(player, n"ui_phone_sms");
      }
    }
  }

  public func ShowSmsNotification(sender: String, body: String) -> Void {
    this.ShowCustomQuestPopup(s"SMS // \(sender)", body, "INCOMING MESSAGE", true);
  }

  // Bottom-center character dialogue subtitle renderer mounted on m_whiteFlashHudRoot.
  // Never falls back to a toast/banner; auto-hides via generation-guarded DelayCallback.
  public func ShowSubtitle(speaker: String, line: String, opt duration: Float) -> Void {
    this.ClearSubtitle();
    if !IsDefined(this.m_whiteFlashHudRoot) || Equals(line, "") {
      return;
    }
    this.m_subtitleGen += 1;
    let gen: Int32 = this.m_subtitleGen;

    let root: ref<inkCanvas> = new inkCanvas();
    root.SetName(n"EdgerunnersSubtitleRoot");
    root.SetAnchor(inkEAnchor.BottomCenter);
    let anchorPt: Vector2;
    anchorPt.X = 0.5;
    anchorPt.Y = 1.0;
    root.SetAnchorPoint(anchorPt);
    let rootMargin: inkMargin;
    rootMargin.bottom = 220.0;
    root.SetMargin(rootMargin);
    root.SetFitToContent(true);
    root.SetInteractive(false);

    let bg: ref<inkRectangle> = new inkRectangle();
    bg.SetAnchor(inkEAnchor.Fill);
    let bgCol: HDRColor;
    bgCol.Red = 0.02;
    bgCol.Green = 0.03;
    bgCol.Blue = 0.04;
    bgCol.Alpha = 0.78;
    bg.SetTintColor(bgCol);
    bg.SetInteractive(false);
    bg.Reparent(root);

    let row: ref<inkHorizontalPanel> = new inkHorizontalPanel();
    row.SetAnchor(inkEAnchor.Centered);
    let rowAnchor: Vector2;
    rowAnchor.X = 0.5;
    rowAnchor.Y = 0.5;
    row.SetAnchorPoint(rowAnchor);
    let rowPad: inkMargin;
    rowPad.left = 26.0;
    rowPad.top = 12.0;
    rowPad.right = 26.0;
    rowPad.bottom = 12.0;
    row.SetMargin(rowPad);
    row.SetFitToContent(true);
    row.SetInteractive(false);
    row.Reparent(root);

    if !Equals(speaker, "") {
      let spkText: ref<inkText> = new inkText();
      spkText.SetFontFamily("base\\gameplay\\gui\\fonts\\blender\\blender.inkfontfamily");
      spkText.SetFontStyle(n"Bold");
      spkText.SetFontSize(34);
      let spkCol: HDRColor;
      spkCol.Red = 0.36;
      spkCol.Green = 0.92;
      spkCol.Blue = 0.98;
      spkCol.Alpha = 1.0;
      spkText.SetTintColor(spkCol);
      spkText.SetText(s"\(speaker): ");
      spkText.SetInteractive(false);
      spkText.Reparent(row);
    }

    let lineText: ref<inkText> = new inkText();
    lineText.SetFontFamily("base\\gameplay\\gui\\fonts\\blender\\blender.inkfontfamily");
    lineText.SetFontStyle(n"Medium");
    lineText.SetFontSize(34);
    let lineCol: HDRColor;
    lineCol.Red = 0.96;
    lineCol.Green = 0.96;
    lineCol.Blue = 0.92;
    lineCol.Alpha = 1.0;
    lineText.SetTintColor(lineCol);
    lineText.SetText(line);
    lineText.SetWrapping(true, 1100.0);
    lineText.SetInteractive(false);
    lineText.Reparent(row);

    this.m_whiteFlashHudRoot.AddChildWidget(root);
    root.SetVisible(true);
    root.SetOpacity(1.0);
    this.m_subtitleRoot = root;

    let dur: Float = duration > 0.0 ? duration : 4.5;
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
    if IsDefined(ds) {
      this.m_subtitleDelayID = ds.DelayCallback(
        EdgerunnersSubtitleHideCallback.Create(this, gen),
        dur,
        false
      );
    }
  }

  public func OnSubtitleHideTimeout(gen: Int32) -> Void {
    if gen != this.m_subtitleGen {
      return;
    }
    this.m_subtitleDelayID = GetInvalidDelayID();
    this.ClearSubtitle();
  }

  public func ClearSubtitle() -> Void {
    if this.m_subtitleDelayID != GetInvalidDelayID() {
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
      if IsDefined(ds) {
        ds.CancelCallback(this.m_subtitleDelayID);
      }
      this.m_subtitleDelayID = GetInvalidDelayID();
    }
    if IsDefined(this.m_subtitleRoot) {
      let parent: wref<inkCompoundWidget> = this.m_subtitleRoot.GetParentWidget() as inkCompoundWidget;
      if IsDefined(parent) {
        parent.RemoveChild(this.m_subtitleRoot);
      }
      this.m_subtitleRoot = null;
    }
  }

  public func StopActiveVoiceLine() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let audioSys: ref<AudioSystem> = GameInstance.IsValid(gi) ? GameInstance.GetAudioSystem(gi) : null;
    if this.m_lastVoiceWasWave2 {
      if IsDefined(audioSys) {
        audioSys.Play(n"cp_intro_temp_sfx_music_stop");
        audioSys.Stop(n"cp_bumpers_temp_sfx_music_stop");
      }
      this.m_lastVoiceWasWave2 = false;
      this.m_lastVoiceSlotState = "";
      this.m_lastVoiceEvent = n"None";
      return;
    }
    if IsNameValid(this.m_lastVoiceEvent) && NotEquals(this.m_lastVoiceEvent, n"None") {
      if IsDefined(audioSys) {
        audioSys.Stop(this.m_lastVoiceEvent);
      }
      this.m_lastVoiceEvent = n"None";
    }
  }

  public func PlayVoiceLine(speaker: String, locKey: CName, fallbackText: String, soundEvent: CName, opt duration: Float) -> Void {
    this.StopActiveVoiceLine();
    let resolved: String = this.ResolveLocalizedOrFallback(locKey, fallbackText);
    let dur: Float = duration > 0.0 ? duration : 4.5;
    this.ShowSubtitle(speaker, resolved, dur);
    let gi: GameInstance = this.GetGameInstance();
    if GameInstance.IsValid(gi) && IsNameValid(soundEvent) && NotEquals(soundEvent, n"None") {
      let audioSys: ref<AudioSystem> = GameInstance.GetAudioSystem(gi);
      if IsDefined(audioSys) {
        audioSys.Play(soundEvent);
      }
    }
    this.m_lastVoiceEvent = soundEvent;
    this.m_lastVoiceSlotState = "";
    this.m_lastVoiceWasWave2 = false;
    this.m_lastVoiceLocKey = locKey;
    this.m_lastVoiceSpeaker = speaker;
    this.m_lastVoiceText = resolved;
    this.m_lastVoiceDuration = dur;
    this.m_voicePlayCount += 1;
  }

  public func PlayWave2VoiceLine(speaker: String, locKey: CName, fallbackText: String, slotState: String, opt duration: Float) -> Void {
    this.StopActiveVoiceLine();
    let resolved: String = this.ResolveLocalizedOrFallback(locKey, fallbackText);
    let dur: Float = duration > 0.0 ? duration : 4.5;
    this.ShowSubtitle(speaker, resolved, dur);
    let gi: GameInstance = this.GetGameInstance();
    if GameInstance.IsValid(gi) && StrLen(slotState) > 0 {
      let audioSys: ref<AudioSystem> = GameInstance.GetAudioSystem(gi);
      if IsDefined(audioSys) {
        audioSys.State("er2076_vo_slot", slotState);
        audioSys.Play(n"cp_bumpers_temp_sfx_music_stop");
      }
    }
    this.m_lastVoiceEvent = n"cp_bumpers_temp_sfx_music_stop";
    this.m_lastVoiceSlotState = slotState;
    this.m_lastVoiceWasWave2 = true;
    this.m_lastVoiceLocKey = locKey;
    this.m_lastVoiceSpeaker = speaker;
    this.m_lastVoiceText = resolved;
    this.m_lastVoiceDuration = dur;
    this.m_voicePlayCount += 1;
  }

  public func PlayWave2VoiceAudioOnly(locKey: CName, slotState: String) -> Void {
    this.StopActiveVoiceLine();
    let resolved: String = this.ResolveLocalizedOrFallback(locKey, "");
    let gi: GameInstance = this.GetGameInstance();
    if GameInstance.IsValid(gi) && StrLen(slotState) > 0 {
      let audioSys: ref<AudioSystem> = GameInstance.GetAudioSystem(gi);
      if IsDefined(audioSys) {
        audioSys.State("er2076_vo_slot", slotState);
        audioSys.Play(n"cp_bumpers_temp_sfx_music_stop");
      }
    }
    this.m_lastVoiceEvent = n"cp_bumpers_temp_sfx_music_stop";
    this.m_lastVoiceSlotState = slotState;
    this.m_lastVoiceWasWave2 = true;
    this.m_lastVoiceLocKey = locKey;
    this.m_lastVoiceSpeaker = "Johnny";
    this.m_lastVoiceText = resolved;
    this.m_lastVoiceDuration = 3.1;
    this.m_voicePlayCount += 1;
  }

  public func PlayVFlirtLine() -> Void {
    let player: ref<GameObject> = this.GetLocalPlayer();
    let puppet: ref<PlayerPuppet> = player as PlayerPuppet;
    let isFemale: Bool = IsDefined(puppet) && Equals(puppet.GetResolvedGenderName(), n"Female");
    if isFemale {
      this.PlayVoiceLine("V", n"Edgerunners2076_VO_v_f_001", "Wanna head to Room 102 with me?", n"mus_radio_init", 2.2);
    } else {
      this.PlayVoiceLine("V", n"Edgerunners2076_VO_v_m_001", "Wanna head to Room 102 with me?", n"mus_radio_mute", 2.2);
    }
  }

  public func PlayVInspectShardCallout() -> Void {
    let player: ref<GameObject> = this.GetLocalPlayer();
    let puppet: ref<PlayerPuppet> = player as PlayerPuppet;
    let isFemale: Bool = IsDefined(puppet) && Equals(puppet.GetResolvedGenderName(), n"Female");
    if isFemale {
      this.PlayWave2VoiceLine("V", n"Edgerunners2076_VO_v_f_002", "Nice try. This shard's loaded with spiked ICE—got a cleaner drop?", "er2076_058", 4.0);
    } else {
      this.PlayWave2VoiceLine("V", n"Edgerunners2076_VO_v_m_002", "Nice try. This shard's loaded with spiked ICE—got a cleaner drop?", "er2076_059", 4.0);
    }
  }

  public func PlayVAcceptKiwiTrackerLine() -> Void {
    let player: ref<GameObject> = this.GetLocalPlayer();
    let puppet: ref<PlayerPuppet> = player as PlayerPuppet;
    let isFemale: Bool = IsDefined(puppet) && Equals(puppet.GetResolvedGenderName(), n"Female");
    if isFemale {
      this.PlayWave2VoiceLine("V", n"Edgerunners2076_VO_v_f_003", "Alright, hand it over. Better hope this pays off.", "er2076_060", 2.8);
    } else {
      this.PlayWave2VoiceLine("V", n"Edgerunners2076_VO_v_m_003", "Alright, hand it over. Better hope this pays off.", "er2076_061", 2.8);
    }
  }

  public const func GetMotelFlirtChoiceText() -> String {
    return this.ResolveLocalizedOrFallback(n"Edgerunners2076_VO_v_001", "Wanna head to Room 102 with me?");
  }

  public const func GetActiveVoicePackId() -> String {
    return this.ResolveLocalizedOrFallback(n"Edgerunners2076_VO_pack_id", "");
  }

  public const func GetLastVoiceDebugState() -> String {
    let subMounted: Bool = IsDefined(this.m_subtitleRoot);
    return s"pack=\(this.GetActiveVoicePackId()) count=\(this.m_voicePlayCount) spk=\(this.m_lastVoiceSpeaker) key=\(NameToString(this.m_lastVoiceLocKey)) evt=\(NameToString(this.m_lastVoiceEvent)) slot=\(this.m_lastVoiceSlotState) dur=\(this.m_lastVoiceDuration) subMounted=\(subMounted) text=\(this.m_lastVoiceText)";
  }

  public func DevPlayVoiceSlot(slotIdx: Int32) -> Void {
    if slotIdx == 0 {
      this.PlayVFlirtLine();
    } else if slotIdx == 1 {
      this.PlayVoiceLine("Kiwi", n"Edgerunners2076_VO_kiwi_001", "Need a Plan B for a job coming up. Shard's got the drop details—gear for the prep.", n"cp_bumpers_temp_sfx_music_start", 5.5);
    } else if slotIdx == 5 {
      this.PlayVoiceLine("Lucy", n"Edgerunners2076_VO_lucy_003", "Really? David's standing right there.", n"mus_e3_gomorrah_club_01", 3.5);
    } else if slotIdx == 6 {
      this.PlayVoiceLine("Lucy", n"Edgerunners2076_VO_lucy_004", "Don't. Just... leave me alone, V.", n"mus_e3_gomorrah_club_01_inside_cut", 3.5);
    } else if slotIdx == 9 {
      this.PlayVoiceLine("Rebecca", n"Edgerunners2076_VO_rebecca_003", "...Are you fucking kidding me?", n"mus_custom_radio_ratatata", 2.5);
    } else if slotIdx == 10 {
      this.PlayVoiceLine("Ozob", n"Edgerunners2076_VO_ozob_001", "Whoa! Hey, V—aw, damn it, my sandwich!", n"mus_custom_radio_user_friendly", 4.0);
    } else if slotIdx == 22 {
      this.PlayVoiceLine("Ozob", n"Edgerunners2076_VO_ozob_013", "Catch ya later, V. Don't go gettin' blown up without me.", n"mus_Miles_Davis_Generique_1", 6.2);
    } else if slotIdx == 23 {
      this.PlayVoiceLine("V", n"Edgerunners2076_VO_v_f_001", "Wanna head to Room 102 with me?", n"mus_radio_init", 2.2);
    } else if slotIdx == 24 {
      this.PlayVoiceLine("V", n"Edgerunners2076_VO_v_m_001", "Wanna head to Room 102 with me?", n"mus_radio_mute", 2.2);
    } else if slotIdx == 25 {
      this.PlayWave2VoiceLine("David", n"Edgerunners2076_VO_david_001", "Hey! Back off, choom—you don't want any part of this!", "er2076_025", 4.0);
    } else if slotIdx == 26 {
      this.PlayWave2VoiceLine("David", n"Edgerunners2076_VO_david_002", "You're dead, merc! That was for Rebecca!", "er2076_026", 3.6);
    } else if slotIdx == 27 {
      this.PlayWave2VoiceLine("David", n"Edgerunners2076_VO_david_003", "Gah—! Dorsal anti-grav thrusters are blown!", "er2076_027", 4.2);
    } else if slotIdx == 28 {
      this.PlayWave2VoiceLine("David", n"Edgerunners2076_VO_david_004", "Lower stabilizers failing—can't hold altitude!", "er2076_028", 4.0);
    } else if slotIdx == 29 {
      this.PlayWave2VoiceLine("David", n"Edgerunners2076_VO_david_005", "Agh—! Gut shot... thrusters gone, can't move the chassis... V—take him down!", "er2076_029", 5.8);
    } else if slotIdx == 30 {
      this.PlayWave2VoiceLine("David", n"Edgerunners2076_VO_david_006", "Whoa... static's clearing! Thanks, V—let's finish Smasher!", "er2076_030", 4.2);
    } else if slotIdx == 31 {
      this.PlayWave2VoiceLine("David", n"Edgerunners2076_VO_david_007", "Still can't believe we walked out of Corpo Plaza. You saved all of us, V.", "er2076_031", 5.2);
    } else if slotIdx == 32 {
      this.PlayWave2VoiceLine("Lucy", n"Edgerunners2076_VO_lucy_005", "Wrong yard, merc. Walk away before I fry your optics.", "er2076_032", 4.2);
    } else if slotIdx == 33 {
      this.PlayWave2VoiceLine("Lucy", n"Edgerunners2076_VO_lucy_006", "You zeroed Rebecca. Let's see how fast you run with your chrome burning.", "er2076_033", 4.6);
    } else if slotIdx == 34 {
      this.PlayWave2VoiceLine("Lucy", n"Edgerunners2076_VO_lucy_007", "David—hold on, we've got you! Falco, get us out of here!", "er2076_034", 4.6);
    } else if slotIdx == 35 {
      this.PlayWave2VoiceLine("Kiwi", n"Edgerunners2076_VO_kiwi_003", "Should've checked the ICE, V. Nothing personal.", "er2076_035", 3.8);
    } else if slotIdx == 36 {
      this.PlayWave2VoiceLine("Kiwi", n"Edgerunners2076_VO_kiwi_004", "Sharp eyes. Fine—skip the BD, grab the headsets from those coords instead.", "er2076_036", 5.5);
    } else if slotIdx == 37 {
      this.PlayWave2VoiceLine("Kiwi", n"Edgerunners2076_VO_kiwi_005", "Faraday burned me. Take this tracking shard—call it even, and don't slow down for me.", "er2076_037", 5.8);
    } else if slotIdx == 38 {
      this.PlayWave2VoiceLine("Kiwi", n"Edgerunners2076_VO_kiwi_006", "Suit yourself. Stay clear of Corpo Plaza if you like breathing.", "er2076_038", 4.5);
    } else if slotIdx == 39 {
      this.PlayWave2VoiceLine("Rebecca", n"Edgerunners2076_VO_rebecca_004", "Yeah, that's what I thought! Don't follow me, psycho-hunter!", "er2076_039", 5.2);
    } else if slotIdx == 40 {
      this.PlayWave2VoiceLine("Rebecca", n"Edgerunners2076_VO_rebecca_005", "WOO! Eat shit, tin can! David, we're still breathing!", "er2076_040", 5.4);
    } else if slotIdx == 41 {
      this.PlayWave2VoiceLine("Maine", n"Edgerunners2076_VO_maine_001", "Dorio?! Where the hell are you—stay back, kid, don't look at me!", "er2076_041", 4.4);
    } else if slotIdx == 42 {
      this.PlayWave2VoiceLine("Maine", n"Edgerunners2076_VO_maine_002", "Too much chrome... can't stop running—GET OUT OF MY WAY!", "er2076_042", 3.5);
    } else if slotIdx == 43 {
      this.PlayWave2VoiceLine("Falco", n"Edgerunners2076_VO_falco_001", "Engine's hot—pile in! I'll get the kids out to Sunset Motel.", "er2076_043", 5.8);
    } else if slotIdx == 44 {
      this.PlayWave2VoiceLine("Falco", n"Edgerunners2076_VO_falco_002", "Good to see you in one piece, V. Crew owes you a big one.", "er2076_044", 4.8);
    } else if slotIdx == 45 {
      this.PlayWave2VoiceLine("Faraday", n"Edgerunners2076_VO_faraday_001", "Trauma Team! Platinum priority—get that AV down here NOW!", "er2076_045", 4.5);
    } else if slotIdx == 46 {
      this.PlayWave2VoiceLine("Faraday", n"Edgerunners2076_VO_faraday_002", "No, no—override the thrusters! Pull up before that merc shoots us down!", "er2076_046", 5.0);
    } else if slotIdx == 47 {
      this.PlayWave2VoiceLine("Faraday", n"Edgerunners2076_VO_faraday_003", "You really walked into Embers, V? Arasaka sends its regards.", "er2076_047", 5.0);
    } else if slotIdx == 48 {
      this.PlayWave2VoiceLine("Adam Smasher", n"Edgerunners2076_VO_smasher_001", "That Militech hardware is wasted on you!", "er2076_048", 3.8);
    } else if slotIdx == 49 {
      this.PlayWave2VoiceLine("Adam Smasher", n"Edgerunners2076_VO_smasher_002", "Another piece of meat? Good—I'll tear through both of you.", "er2076_049", 5.6);
    } else if slotIdx == 50 {
      this.PlayWave2VoiceLine("Ozob", n"Edgerunners2076_VO_ozob_014", "MaxTac crashed our party, V?! Ha! Nobody ruins dinner night—let's blow 'em back down the hall!", "er2076_050", 5.6);
    } else if slotIdx == 51 {
      this.PlayWave2VoiceLine("Panam", n"Edgerunners2076_VO_panam_001", "Finally made it, V! Grab a drink before Ozob drops the rest of his lunch.", "er2076_051", 3.9);
    } else if slotIdx == 52 {
      this.PlayWave2VoiceLine("Panam", n"Edgerunners2076_VO_panam_002", "Eyes up—Arasaka incoming! Take cover and light them up!", "er2076_052", 3.4);
    } else if slotIdx == 53 {
      this.PlayWave2VoiceLine("Mitch", n"Edgerunners2076_VO_mitch_001", "MaxTac on the perimeter! Stay sharp, V—we've got your six!", "er2076_053", 3.9);
    } else if slotIdx == 54 {
      this.PlayWave2VoiceLine("Mitch", n"Edgerunners2076_VO_mitch_002", "That's the last of 'em. Get to Corpo Plaza, V—we'll hold the dust here.", "er2076_054", 4.8);
    } else if slotIdx == 55 {
      this.PlayWave2VoiceLine("Johnny", n"Edgerunners2076_VO_johnny_001", "Looks like we have summoned Alt.", "er2076_055", 3.1);
    } else if slotIdx == 56 {
      this.PlayWave2VoiceLine("Steve", n"Edgerunners2076_VO_steve_001", "Thought you were gone for good... why'd you even come back?", "er2076_056", 3.8);
    } else if slotIdx == 57 {
      this.PlayWave2VoiceLine("Steve", n"Edgerunners2076_VO_steve_002", "Hey! Still practicing every day—sounds way better than my old one, right?", "er2076_057", 4.8);
    } else if slotIdx == 58 {
      this.PlayWave2VoiceLine("V", n"Edgerunners2076_VO_v_f_002", "Nice try. This shard's loaded with spiked ICE—got a cleaner drop?", "er2076_058", 4.6);
    } else if slotIdx == 59 {
      this.PlayWave2VoiceLine("V", n"Edgerunners2076_VO_v_m_002", "Nice try. This shard's loaded with spiked ICE—got a cleaner drop?", "er2076_059", 3.8);
    } else if slotIdx == 60 {
      this.PlayWave2VoiceLine("V", n"Edgerunners2076_VO_v_f_003", "Alright, hand it over. Better hope this pays off.", "er2076_060", 2.8);
    } else if slotIdx == 61 {
      this.PlayWave2VoiceLine("V", n"Edgerunners2076_VO_v_m_003", "Alright, hand it over. Better hope this pays off.", "er2076_061", 2.8);
    }
  }

  public func ShowMysteriousStrangerUnlockedPopup() -> Void {
    this.ShowCustomQuestPopup("Mysterious Stranger", "Kiwi's tracking shard synced.", "Edgerunners 2076", true);
    this.ShowWarningBanner("Mysterious Stranger unlocked", 5.5, SimpleMessageType.Relic, true);
  }

  public func StartSpikedBdKnockoutEffects() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
    if !IsDefined(player) || !IsDefined(ses) {
      return;
    }
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if IsDefined(qs) {
      qs.SetFact(EdgerunnersFacts.SpikedBdLockActive(), 1);
    }
    let pid: EntityID = player.GetEntityID();
    ses.ApplyStatusEffect(pid, t"BaseStatusEffect.JohnnySicknessHeavy");
    ses.ApplyStatusEffect(pid, t"GameplayRestriction.NoWeapons");
    ses.ApplyStatusEffect(pid, t"GameplayRestriction.NoMovement");
    GameObjectEffectHelper.StartEffectEvent(player, n"hacking_glitch_heavy");
    this.ShowWarningBanner("Spiked braindance — neural feedback spiking...", 2.5, SimpleMessageType.Negative, true);
  }

  // Dedicated Kiwi balcony System Collapse knockout (reload-safe via SpikedBdLockActive, never touches Kiwi's shard).
  public func StartSystemCollapseKnockoutEffects() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
    if !IsDefined(player) || !IsDefined(ses) {
      return;
    }
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if IsDefined(qs) {
      qs.SetFact(EdgerunnersFacts.SpikedBdLockActive(), 1);
    }
    let pid: EntityID = player.GetEntityID();
    ses.ApplyStatusEffect(pid, t"BaseStatusEffect.JohnnySicknessHeavy");
    ses.ApplyStatusEffect(pid, t"GameplayRestriction.NoWeapons");
    ses.ApplyStatusEffect(pid, t"GameplayRestriction.NoMovement");
    GameObjectEffectHelper.StartEffectEvent(player, n"hacking_glitch_heavy");
    this.ShowWarningBanner("SYSTEM COLLAPSE — NEURAL SHUTDOWN", 2.5, SimpleMessageType.Negative, true);
  }

  public func ClearSpikedBdKnockoutEffects() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if IsDefined(qs) {
      qs.SetFact(EdgerunnersFacts.SpikedBdLockActive(), 0);
    }
    let player: ref<GameObject> = this.GetLocalPlayer();
    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
    if !IsDefined(player) || !IsDefined(ses) {
      return;
    }
    let pid: EntityID = player.GetEntityID();
    ses.RemoveStatusEffect(pid, t"BaseStatusEffect.JohnnySicknessHeavy");
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoWeapons");
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoMovement");
    GameObjectEffectHelper.StopEffectEvent(player, n"hacking_glitch_heavy");
  }

  // ---------------------------------------------------------------------------
  // 5. Epilogue Opt-Out Free-Roam Restoration (q203 Mr. Blue Eyes & q204 Johnny Bus)
  // Belt-and-braces Tier1-settled cleanup paired with CR2W Patches F-I.
  // ---------------------------------------------------------------------------

  public func StartEpilogueOptOutRestorePoll(isQ204: Bool) -> Void {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGameInstance());
    if IsDefined(qs) && qs.GetFact(EdgerunnersFacts.EpilogueFreeroamRestored()) >= 1 {
      return;
    }
    if this.m_epilogueRestorePolling {
      if isQ204 {
        this.m_epilogueRestoreWasQ204 = true;
      }
      return;
    }
    this.m_epilogueRestorePolling = true;
    this.m_epilogueRestoreWasQ204 = isQ204;
    this.m_epilogueRestoreAttemptsLeft = 24;
    this.ScheduleNextEpilogueRestorePoll();
  }

  private func ScheduleNextEpilogueRestorePoll() -> Void {
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
    if !IsDefined(ds) {
      this.m_epilogueRestorePolling = false;
      return;
    }
    this.m_epilogueRestorePollDelayID = ds.DelayCallback(
      EdgerunnersEpilogueRestorePollCallback.Create(this),
      0.25,
      false
    );
  }

  public func OnEpilogueRestorePollTick() -> Void {
    this.m_epilogueRestorePollDelayID = GetInvalidDelayID();
    let gi: GameInstance = this.GetGameInstance();
    let playerObj: ref<GameObject> = this.GetLocalPlayer();
    let playerPuppet: ref<PlayerPuppet> = playerObj as PlayerPuppet;
    if !IsDefined(playerPuppet) {
      this.m_epilogueRestorePolling = false;
      return;
    }

    let tier: Int32 = PlayerPuppet.GetSceneTier(playerPuppet);
    this.m_epilogueRestoreAttemptsLeft -= 1;
    if tier <= 1 || this.m_epilogueRestoreAttemptsLeft <= 0 {
      this.m_epilogueRestorePolling = false;
      this.RestoreWorldAfterEndingOptOut();
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
      if IsDefined(ds) {
        this.m_epilogueRestoreSettleDelayID = ds.DelayCallback(
          EdgerunnersEpilogueRestoreSettleCallback.Create(this),
          1.0,
          false
        );
      }
      return;
    }
    this.ScheduleNextEpilogueRestorePoll();
  }

  public func OnEpilogueRestoreSettleTick() -> Void {
    this.m_epilogueRestoreSettleDelayID = GetInvalidDelayID();
    this.StripEpilogueRestrictions();
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    if IsDefined(player) {
      this.ForceSceneTier1FullGameplay(player);
    }
    let ts: ref<TimeSystem> = GameInstance.GetTimeSystem(gi);
    if IsDefined(ts) {
      ts.UnsetTimeDilation(n"radial");
      ts.UnsetTimeDilation(n"hubMenu");
      ts.UnsetTimeDilation(n"scene");
      ts.UnsetTimeDilation(n"dialog");
    }
  }

  private const func IsPlayerInMenuOrHubUI(gi: GameInstance) -> Bool {
    let bbSys: ref<BlackboardSystem> = GameInstance.GetBlackboardSystem(gi);
    if !IsDefined(bbSys) {
      return false;
    }
    let uiDef: ref<UI_SystemDef> = GetAllBlackboardDefs().UI_System;
    let uiBB: ref<IBlackboard> = bbSys.Get(uiDef);
    return IsDefined(uiBB) && uiBB.GetBool(uiDef.IsInMenu);
  }

  public func ForceSceneTier1FullGameplay(player: ref<GameObject>) -> Void {
    let gi: GameInstance = this.GetGameInstance();
    if this.IsPlayerInMenuOrHubUI(gi) {
      return;
    }
    let playerPuppet: ref<PlayerPuppet> = player as PlayerPuppet;
    if !IsDefined(playerPuppet) {
      return;
    }
    let curTier: Int32 = PlayerPuppet.GetSceneTier(playerPuppet);
    if curTier <= 1 {
      return;
    }
    let tierData: ref<SceneTier1Data> = new SceneTier1Data();
    tierData.emptyHands = false;
    let sceneTier: ref<SceneTier> = new SceneTier();
    sceneTier.SetTierData(tierData);
    let tierEvt: ref<PSMPostponedParameterScriptable> = new PSMPostponedParameterScriptable();
    tierEvt.id = n"SceneTier";
    tierEvt.value = sceneTier;
    tierEvt.aspect = gamestateMachineParameterAspect.Permanent;
    player.QueueEvent(tierEvt);

    let forceSafeEvt: ref<PSMPostponedParameterBool> = new PSMPostponedParameterBool();
    forceSafeEvt.id = n"ForceSafeState";
    forceSafeEvt.value = false;
    forceSafeEvt.aspect = gamestateMachineParameterAspect.Permanent;
    player.QueueEvent(forceSafeEvt);
    FTLog(s"[Edgerunners2076:Feedback] ForceSceneTier1FullGameplay queued (prevSceneTier=\(curTier) -> SceneTier/Tier1_FullGameplay, ForceSafeState=false).");
  }

  private func UntrackIfEpilogueEntryTracked(jm: ref<JournalManager>, targetEntry: wref<JournalEntry>) -> Void {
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

  private func DeactivateEpilogueJournalDescendants(jm: ref<JournalManager>, parent: wref<JournalEntry>, depth: Int32) -> Void {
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
        this.DeactivateEpilogueJournalDescendants(jm, child, depth + 1);
        this.UntrackIfEpilogueEntryTracked(jm, child);
        let chHash: Int32 = jm.GetEntryHash(child);
        if chHash != 0 {
          jm.ChangeEntryStateByHash(Cast<Uint32>(chHash), gameJournalEntryState.Inactive, JournalNotifyOption.DoNotNotify);
        }
      }
      i += 1;
    }
  }

  public func CompleteEpilogueJournalQuest(gi: GameInstance, questPath: String, markSucceeded: Bool, notify: Bool) -> Void {
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    if !IsDefined(jm) {
      return;
    }
    let qEntry: wref<JournalEntry> = jm.GetEntryByString(questPath, "gameJournalQuest");
    if !IsDefined(qEntry) {
      return;
    }
    let curState: gameJournalEntryState = jm.GetEntryState(qEntry);
    if markSucceeded && Equals(curState, gameJournalEntryState.Succeeded) {
      return;
    }
    if !markSucceeded && Equals(curState, gameJournalEntryState.Inactive) {
      return;
    }
    this.UntrackIfEpilogueEntryTracked(jm, qEntry);
    this.DeactivateEpilogueJournalDescendants(jm, qEntry, 0);
    let targetState: gameJournalEntryState = markSucceeded ? gameJournalEntryState.Succeeded : gameJournalEntryState.Inactive;
    let notifyOpt: JournalNotifyOption = notify ? JournalNotifyOption.Notify : JournalNotifyOption.DoNotNotify;
    jm.ChangeEntryState(questPath, "gameJournalQuest", targetState, notifyOpt);
    FTLog(s"[Edgerunners2076:Feedback] CompleteEpilogueJournalQuest: path=\(questPath) state=\(targetState) notify=\(notify).");
  }

  public func StripEpilogueRestrictions() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
    if !IsDefined(player) || !IsDefined(ses) {
      return;
    }
    let pid: EntityID = player.GetEntityID();
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoTimeDisplay", 999u);
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.BlockFastTravel", 999u);
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.BlockFastTravelQuest", 999u);
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoPhone", 999u);
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoTimeSkip", 999u);
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoRadialMenus", 999u);
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoCombat", 999u);
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoWeapons", 999u);
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoMovement", 999u);
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.ForceCrouch", 999u);
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoJump", 999u);
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoDriving", 999u);
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.VehicleSummoning", 999u);
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.VehicleNoSummoning", 999u);
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.VehicleNoInteraction", 999u);
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.VehicleScene", 999u);
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.BlockAllHubMenu", 999u);
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.BlockAllMenu", 999u);
    ses.RemoveStatusEffect(pid, t"BaseStatusEffect.JohnnySicknessLow", 999u);
    ses.RemoveStatusEffect(pid, t"BaseStatusEffect.JohnnySicknessMedium", 999u);
    ses.RemoveStatusEffect(pid, t"BaseStatusEffect.BreathingSick", 999u);
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.SpaceShuttleInterior", 999u);
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.BlockDeviceInteractions", 999u);
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoPhotoMode", 999u);
    ses.RemoveStatusEffect(pid, t"BaseStatusEffect.JohnnySicknessHeavy", 999u);
    ses.RemoveStatusEffect(pid, t"BaseStatusEffect.NoCombatWithQuickhacks", 999u);
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoCyberware", 999u);
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoScanning", 999u);
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoZooming", 999u);
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoGrenadeOrGadget", 999u);
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoQuickMelee", 999u);
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.Tier2Locomotion", 999u);
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.Tier2LocomotionSlow", 999u);
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.Tier2LocomotionFast", 999u);
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.VehicleSceneFpp", 999u);
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.VehicleOnlyForward", 999u);
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.VehicleSceneFppOnlyForward", 999u);
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.BodyCarryingActionRestriction", 999u);
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.FirearmsNoUnequipNoSwitch", 999u);
    ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoWorldInteractions", 999u);
    EdgerunnersMortalitySystem.SweepWeaponBlockingRestrictions(gi, player, "StripEpilogue");
  }

  private const func GetMountedVehicle(player: ref<GameObject>) -> ref<VehicleObject> {
    if !IsDefined(player) {
      return null;
    }
    let gi: GameInstance = this.GetGameInstance();
    if !VehicleComponent.IsMountedToVehicle(gi, player) {
      return null;
    }
    let mf: ref<IMountingFacility> = GameInstance.GetMountingFacility(gi);
    if !IsDefined(mf) {
      return null;
    }
    let info: MountingInfo = mf.GetMountingInfoSingleWithObjects(player);
    return GameInstance.FindEntityByID(gi, info.parentId) as VehicleObject;
  }

  private const func IsPlayerMountedInQ204Bus(player: ref<GameObject>) -> Bool {
    let veh: ref<VehicleObject> = this.GetMountedVehicle(player);
    if !IsDefined(veh) || veh.IsPlayerVehicle() {
      return false;
    }
    let recId: TweakDBID = veh.GetRecordID();
    if recId == t"Vehicle.q204_bus" || recId == t"Vehicle.v_utility4_mahir_mt28_basic_coach" {
      return true;
    }
    let recStr: String = StrLower(TDBID.ToStringDEBUG(recId));
    return StrContains(recStr, "mahir_mt28") || StrContains(recStr, "coach") || StrContains(recStr, "bus");
  }

  // ---------------------------------------------------------------------------
  // Pre-Mikoshi Weapon Loadout Snapshot/Restore & Post-Ending Ammo Refill (9999)
  // Uses native persistent SLoadout.equipmentSets (zero mod persistent fields).
  // ---------------------------------------------------------------------------

  public func SnapshotPlayerWeaponLoadout(player: ref<GameObject>) -> Void {
    if !IsDefined(player) {
      return;
    }
    let playerPuppet: ref<PlayerPuppet> = player as PlayerPuppet;
    if IsDefined(playerPuppet) && playerPuppet.IsReplacer() {
      return;
    }
    let curWeapons: array<ItemID> = EquipmentSystem.GetItemsInArea(player, gamedataEquipmentArea.Weapon);
    let validCount: Int32 = 0;
    let i: Int32 = 0;
    while i < ArraySize(curWeapons) {
      if ItemID.IsValid(curWeapons[i]) {
        validCount += 1;
      }
      i += 1;
    }
    if validCount == 0 {
      return;
    }
    if ArraySize(curWeapons) == ArraySize(this.m_lastSavedWeaponSlots) {
      let same: Bool = true;
      let j: Int32 = 0;
      while j < ArraySize(curWeapons) {
        if curWeapons[j] != this.m_lastSavedWeaponSlots[j] {
          same = false;
          break;
        }
        j += 1;
      }
      if same {
        return;
      }
    }
    let gi: GameInstance = this.GetGameInstance();
    let equipSys: ref<EquipmentSystem> = GameInstance.GetScriptableSystemsContainer(gi).Get(n"EquipmentSystem") as EquipmentSystem;
    if !IsDefined(equipSys) {
      return;
    }
    this.m_lastSavedWeaponSlots = curWeapons;
    let delReq: ref<DeleteEquipmentSetRequest> = new DeleteEquipmentSetRequest();
    delReq.owner = player;
    delReq.setName = "Edgerunners2076_PreMikoshi";
    equipSys.QueueRequest(delReq);

    let saveReq: ref<SaveEquipmentSetRequest> = new SaveEquipmentSetRequest();
    saveReq.owner = player;
    saveReq.setName = "Edgerunners2076_PreMikoshi";
    saveReq.setType = EEquipmentSetType.Offensive;
    equipSys.QueueRequest(saveReq);
    FTLog(s"[Edgerunners2076:Feedback] SnapshotPlayerWeaponLoadout: saved \(validCount) equipped weapon slot(s) to Edgerunners2076_PreMikoshi.");
  }

  public func RestorePlayerWeaponLoadout(player: ref<GameObject>) -> Void {
    if !IsDefined(player) {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    let equipSys: ref<EquipmentSystem> = GameInstance.GetScriptableSystemsContainer(gi).Get(n"EquipmentSystem") as EquipmentSystem;
    let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(gi);
    if !IsDefined(equipSys) || !IsDefined(ts) {
      return;
    }
    let playerPuppet: ref<PlayerPuppet> = player as PlayerPuppet;
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let isReplacer: Bool = IsDefined(playerPuppet) && playerPuppet.IsReplacer();
    let isJohnny: Bool = isReplacer || (IsDefined(qs) && qs.GetFact(n"isPlayerPossessedByJohnny") != 0);
    let equipData: ref<EquipmentSystemPlayerData> = EquipmentSystem.GetData(player);

    if !isJohnny && IsDefined(equipData) && equipData.EdgerunnersHasEquipmentSet(n"Edgerunners2076_PreMikoshi") {
      let loadReq: ref<LoadEquipmentSetRequest> = new LoadEquipmentSetRequest();
      loadReq.owner = player;
      loadReq.setName = "Edgerunners2076_PreMikoshi";
      equipSys.QueueRequest(loadReq);
      FTLog("[Edgerunners2076:Feedback] RestorePlayerWeaponLoadout: queued LoadEquipmentSetRequest(Edgerunners2076_PreMikoshi) for V.");
      return;
    }

    // Fallback (q204 Johnny OR save loaded inside q116/q203 without a saved set):
    // only equip owned weapons if all Weapon slots are currently empty.
    let curWeapons: array<ItemID> = EquipmentSystem.GetItemsInArea(player, gamedataEquipmentArea.Weapon);
    let i: Int32 = 0;
    while i < ArraySize(curWeapons) {
      if ItemID.IsValid(curWeapons[i]) {
        return;
      }
      i += 1;
    }

    let nextSlot: Int32 = 0;
    let malorianID: ItemID;
    let hasMalorianEquipped: Bool = false;
    if isJohnny {
      let malorianQuery: ItemID = ItemID.CreateQuery(t"Items.Preset_Silverhand_3516");
      let malorianData: wref<gameItemData> = ts.GetItemData(player, malorianQuery);
      if IsDefined(malorianData) {
        malorianID = malorianData.GetID();
        if ItemID.IsValid(malorianID) {
          let eqMal: ref<EquipRequest> = new EquipRequest();
          eqMal.owner = player;
          eqMal.itemID = malorianID;
          eqMal.slotIndex = nextSlot;
          eqMal.addToInventory = false;
          eqMal.equipToCurrentActiveSlot = false;
          equipSys.QueueRequest(eqMal);
          nextSlot += 1;
          hasMalorianEquipped = true;
        }
      }
    }

    let allItems: array<wref<gameItemData>>;
    ts.GetItemList(player, allItems);
    let weapons: array<wref<gameItemData>>;
    RPGManager.ExtractItemsOfEquipArea(gamedataEquipmentArea.Weapon, allItems, weapons);
    if isJohnny && !hasMalorianEquipped && ArraySize(weapons) == 0 {
      ts.GiveItemByTDBID(player, t"Items.Preset_Silverhand_3516", 1);
      let grantedMalData: wref<gameItemData> = ts.GetItemData(player, ItemID.CreateQuery(t"Items.Preset_Silverhand_3516"));
      let grantedMalID: ItemID = IsDefined(grantedMalData) ? grantedMalData.GetID() : ItemID.FromTDBID(t"Items.Preset_Silverhand_3516");
      if ItemID.IsValid(grantedMalID) {
        let eqGrant: ref<EquipRequest> = new EquipRequest();
        eqGrant.owner = player;
        eqGrant.itemID = grantedMalID;
        eqGrant.slotIndex = 0;
        eqGrant.addToInventory = false;
        eqGrant.equipToCurrentActiveSlot = false;
        equipSys.QueueRequest(eqGrant);
        nextSlot = 1;
        hasMalorianEquipped = true;
        FTLog("[Edgerunners2076:Feedback] RestorePlayerWeaponLoadout: inventory empty on q204 Johnny -> granted & equipped Items.Preset_Silverhand_3516.");
      }
    }
    let k: Int32 = 0;
    while k < ArraySize(weapons) && nextSlot < 3 {
      let wData: wref<gameItemData> = weapons[k];
      if IsDefined(wData) {
        let wid: ItemID = wData.GetID();
        if ItemID.IsValid(wid) && (!hasMalorianEquipped || wid != malorianID) && ts.HasItem(player, wid) {
          let eqReq: ref<EquipRequest> = new EquipRequest();
          eqReq.owner = player;
          eqReq.itemID = wid;
          eqReq.slotIndex = nextSlot;
          eqReq.addToInventory = false;
          eqReq.equipToCurrentActiveSlot = false;
          equipSys.QueueRequest(eqReq);
          nextSlot += 1;
        }
      }
      k += 1;
    }
    FTLog(s"[Edgerunners2076:Feedback] RestorePlayerWeaponLoadout: fallback equipped \(nextSlot) owned weapon(s) (isJohnny=\(isJohnny), invWeapons=\(ArraySize(weapons))).");
  }

  public func OnDeferredWeaponRestoreTick() -> Void {
    this.m_deferredWeaponRestoreDelayID = GetInvalidDelayID();
    this.RestorePlayerWeaponLoadout(this.GetLocalPlayer());
  }

  public func RefillPlayerAmmoTo9999(player: ref<GameObject>) -> Void {
    if !IsDefined(player) {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(gi);
    if !IsDefined(ts) {
      return;
    }
    let ammoTypes: array<TweakDBID>;
    ArrayPush(ammoTypes, t"Ammo.HandgunAmmo");
    ArrayPush(ammoTypes, t"Ammo.RifleAmmo");
    ArrayPush(ammoTypes, t"Ammo.ShotgunAmmo");
    ArrayPush(ammoTypes, t"Ammo.SniperRifleAmmo");

    let targetAmmo: Int32 = 9999;
    let grantedTotal: Int32 = 0;
    let i: Int32 = 0;
    while i < ArraySize(ammoTypes) {
      let ammoId: TweakDBID = ammoTypes[i];
      let cur: Int32 = ts.GetItemQuantity(player, ItemID.CreateQuery(ammoId));
      if cur < targetAmmo {
        let delta: Int32 = targetAmmo - cur;
        ts.GiveItemByTDBID(player, ammoId, delta);
        grantedTotal += delta;
      }
      i += 1;
    }
    if grantedTotal > 0 {
      FTLog(s"[Edgerunners2076:Feedback] RefillPlayerAmmoTo9999: topped up standard ammo pools (grantedTotal=\(grantedTotal)).");
    }
  }

  public func RestoreWorldAfterEndingOptOut() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if !IsDefined(player) {
      return;
    }
    if IsDefined(qs) && qs.GetFact(EdgerunnersFacts.EpilogueFreeroamRestored()) >= 1 {
      return;
    }
    // Strictly one-shot: latch unconditionally so monitor ticks never re-fire ForceCloseHubMenuEvent or spam the banner.
    if IsDefined(qs) {
      qs.SetFact(EdgerunnersFacts.EpilogueFreeroamRestored(), 1);
    }

    this.StripEpilogueRestrictions();
    this.ForceSceneTier1FullGameplay(player);
    this.RestoreFullHudVisibility(gi, true);
    this.RestorePlayerWeaponLoadout(player);
    let dsWeap: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
    if IsDefined(dsWeap) {
      if this.m_deferredWeaponRestoreDelayID != GetInvalidDelayID() {
        dsWeap.CancelCallback(this.m_deferredWeaponRestoreDelayID);
      }
      this.m_deferredWeaponRestoreDelayID = dsWeap.DelayCallback(EdgerunnersDeferredWeaponRestoreCallback.Create(this), 0.45, false);
    }
    this.RefillPlayerAmmoTo9999(player);

    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
    if IsDefined(encSys) {
      encSys.ReleaseActiveMissionLock();
      encSys.ForceClosePhoneAndModalUI();
    }

    let ts: ref<TimeSystem> = GameInstance.GetTimeSystem(gi);
    if IsDefined(ts) {
      ts.UnsetTimeDilation(n"radial");
      ts.UnsetTimeDilation(n"hubMenu");
      ts.UnsetTimeDilation(n"scene");
      ts.UnsetTimeDilation(n"dialog");
    }

    SaveLocksManager.RequestSaveLockRemove(gi, n"PlayerBeingHacked");
    SaveLocksManager.RequestSaveLockRemove(gi, n"EdgerunnersActiveMission");

    // Ensure PreventionSystem is active/unfrozen.
    let prevSys: ref<PreventionSystem> = GameInstance.GetScriptableSystemsContainer(gi).Get(n"PreventionSystem") as PreventionSystem;
    if IsDefined(prevSys) {
      let toggleReq: ref<TogglePreventionSystem> = new TogglePreventionSystem();
      toggleReq.isActive = true;
      toggleReq.sourceName = n"Edgerunners2076_EpilogueOptOut";
      prevSys.QueueRequest(toggleReq);
    }

    // Complete any lingering epilogue journal quests so tracker returns to open world.
    let isQ204: Bool = this.m_epilogueRestoreWasQ204 || (IsDefined(qs) && qs.GetFact(EdgerunnersFacts.Q204OptOut()) >= 1);
    if isQ204 {
      this.CompleteEpilogueJournalQuest(gi, "quests/main_quest/epilogues/q204_reborn", true, true);
    } else {
      this.CompleteEpilogueJournalQuest(gi, "quests/main_quest/epilogues/q203_legend", true, true);
    }

    // q204 [189]/[191] Bus-Interior Safety: unmount and curb-snap ONLY when mounted in the non-player q204 bus coach
    // (never yank the player out of a summoned player vehicle, and never fire on foot at Steve's dad).
    let mountedVeh: ref<VehicleObject> = this.GetMountedVehicle(player);
    let wasMounted: Bool = IsDefined(mountedVeh);
    let vehRecId: String = wasMounted ? TDBID.ToStringDEBUG(mountedVeh.GetRecordID()) : "none";
    let isQ204Bus: Bool = this.IsPlayerMountedInQ204Bus(player);
    if isQ204 && isQ204Bus {
      if this.ForceUnmountPlayerFromVehicleIfMounted(player) {
        let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
        if IsDefined(castSys) {
          let curPos: Vector4 = player.GetWorldPosition();
          let rightVec: Vector4 = player.GetWorldRight();
          let curbX: Float = curPos.X + (rightVec.X * 3.0);
          let curbY: Float = curPos.Y + (rightVec.Y * 3.0);
          castSys.TeleportToGroundSafe(curbX, curbY, curPos.Z + 0.5, player.GetWorldYaw());
        }
      }
    }

    let playerPuppet: ref<PlayerPuppet> = player as PlayerPuppet;
    let sceneTier: Int32 = IsDefined(playerPuppet) ? PlayerPuppet.GetSceneTier(playerPuppet) : -1;

    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if IsDefined(stateSys) {
      stateSys.SyncPostMikoshiJohnnySuppression();
    }
    let castSysJohnny: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    if IsDefined(castSysJohnny) {
      castSysJohnny.DespawnCastRole(EdgerunnersCastRole.Johnny);
    }

    let banner: String = this.ResolveLocalizedOrFallback(
      n"Edgerunners2076_HUD_EndingOptOutRestored",
      "NIGHT CITY FREE-ROAM RESTORED"
    );
    this.ShowWarningBanner(banner, 5.0, SimpleMessageType.Neutral, false);
    FTLog(s"[Edgerunners2076:Feedback] RestoreWorldAfterEndingOptOut completed (isQ204=\(isQ204), sceneTier=\(sceneTier), wasMounted=\(wasMounted), isQ204Bus=\(isQ204Bus), vehRecId=\(vehRecId)).");
  }

  public func RestoreWorldAfterReaperRaidExtract() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    if !IsDefined(player) {
      return;
    }

    this.StripEpilogueRestrictions();
    this.ForceSceneTier1FullGameplay(player);
    this.RestoreFullHudVisibility(gi, true);

    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
    if IsDefined(encSys) {
      encSys.ReleaseActiveMissionLock();
      encSys.ForceClosePhoneAndModalUI();
    }

    let ts: ref<TimeSystem> = GameInstance.GetTimeSystem(gi);
    if IsDefined(ts) {
      ts.UnsetTimeDilation(n"radial");
      ts.UnsetTimeDilation(n"hubMenu");
      ts.UnsetTimeDilation(n"scene");
      ts.UnsetTimeDilation(n"dialog");
    }

    SaveLocksManager.RequestSaveLockRemove(gi, n"PlayerBeingHacked");
    SaveLocksManager.RequestSaveLockRemove(gi, n"EdgerunnersActiveMission");

    let prevSys: ref<PreventionSystem> = GameInstance.GetScriptableSystemsContainer(gi).Get(n"PreventionSystem") as PreventionSystem;
    if IsDefined(prevSys) {
      let toggleReq: ref<TogglePreventionSystem> = new TogglePreventionSystem();
      toggleReq.isActive = true;
      toggleReq.sourceName = n"Edgerunners2076_ReaperRaidExtract";
      prevSys.QueueRequest(toggleReq);
    }

    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    if IsDefined(jm) {
      let soloEntry: wref<JournalEntry> = jm.GetEntryByString("quests/meta/09_solo", "gameJournalQuest");
      if IsDefined(soloEntry) {
        jm.ChangeEntryState("quests/meta/09_solo", "gameJournalQuest", gameJournalEntryState.Succeeded, JournalNotifyOption.DoNotNotify);
      }
    }

    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if IsDefined(stateSys) {
      stateSys.SyncPostMikoshiJohnnySuppression();
    }
    let castSysJohnny: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    if IsDefined(castSysJohnny) {
      castSysJohnny.DespawnCastRole(EdgerunnersCastRole.Johnny);
    }

    let playerPuppet: ref<PlayerPuppet> = player as PlayerPuppet;
    let sceneTier: Int32 = IsDefined(playerPuppet) ? PlayerPuppet.GetSceneTier(playerPuppet) : -1;
    FTLog(s"[Edgerunners2076:Feedback] RestoreWorldAfterReaperRaidExtract completed (sceneTier=\(sceneTier)).");
  }

  public func RegisterWhiteFlashHudRoot(root: wref<inkCompoundWidget>) -> Void {
    if !IsDefined(root) {
      return;
    }
    let top: wref<inkCompoundWidget> = root;
    let hops: Int32 = 0;
    while hops < 16 {
      let parent: wref<inkCompoundWidget> = top.GetParentWidget() as inkCompoundWidget;
      if !IsDefined(parent) {
        break;
      }
      top = parent;
      hops += 1;
    }
    if hops == 0 && IsDefined(this.m_whiteFlashHudRoot) {
      return;
    }
    this.m_whiteFlashHudRoot = top;
  }

  public func EnsureWhiteFlashHudRootRegistered(root: wref<inkCompoundWidget>) -> Void {
    if !IsDefined(this.m_whiteFlashHudRoot) && IsDefined(root) {
      this.RegisterWhiteFlashHudRoot(root);
    }
  }

  public func DestroyFaradayBlackFadeWidget() -> Void {
    if this.m_faradayFadeDelayID != GetInvalidDelayID() {
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
      if IsDefined(ds) {
        ds.CancelCallback(this.m_faradayFadeDelayID);
      }
      this.m_faradayFadeDelayID = GetInvalidDelayID();
    }
    if IsDefined(this.m_faradayFadeRect) {
      let parent: wref<inkCompoundWidget> = this.m_faradayFadeRect.GetParentWidget() as inkCompoundWidget;
      if IsDefined(parent) {
        parent.RemoveChild(this.m_faradayFadeRect);
      }
      this.m_faradayFadeRect = null;
    }
    this.m_faradayFadeElapsed = 0.0;
  }

  public func StartFaradayBlackFadeOut() -> Void {
    this.DestroyFaradayBlackFadeWidget();
    if IsDefined(this.m_whiteFlashHudRoot) {
      let rect: ref<inkRectangle> = new inkRectangle();
      rect.SetName(n"EdgerunnersFaradayBlackFade");
      rect.SetAnchor(inkEAnchor.Fill);
      rect.SetSize(3840.0, 2160.0);
      rect.SetInteractive(false);
      let blackColor: HDRColor;
      blackColor.Red = 0.0;
      blackColor.Green = 0.0;
      blackColor.Blue = 0.0;
      blackColor.Alpha = 1.0;
      rect.SetTintColor(blackColor);
      rect.SetOpacity(0.0);
      this.m_whiteFlashHudRoot.AddChildWidget(rect);
      this.m_faradayFadeRect = rect;
      this.m_faradayFadeElapsed = 0.0;
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
      if IsDefined(ds) {
        this.m_faradayFadeDelayID = ds.DelayCallback(
          EdgerunnersFaradayFadeTickCallback.Create(this),
          0.03,
          false
        );
      }
    }
  }

  public func OnFaradayBlackFadeTick() -> Void {
    this.m_faradayFadeDelayID = GetInvalidDelayID();
    if !IsDefined(this.m_faradayFadeRect) {
      return;
    }
    this.m_faradayFadeElapsed += 0.03;
    let alpha: Float = ClampF(this.m_faradayFadeElapsed / 0.60, 0.0, 1.0);
    this.m_faradayFadeRect.SetOpacity(alpha);
    if alpha < 1.0 {
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
      if IsDefined(ds) {
        this.m_faradayFadeDelayID = ds.DelayCallback(
          EdgerunnersFaradayFadeTickCallback.Create(this),
          0.03,
          false
        );
      }
    }
  }

  public func RestoreFullHudVisibility(gi: GameInstance, hideBriefing: Bool) -> Void {
    if !GameInstance.IsValid(gi) {
      return;
    }
    let uiSys: ref<UISystem> = GameInstance.GetUISystem(gi);
    if !IsDefined(uiSys) {
      return;
    }
    let presetRec: wref<HUD_Preset_Entry_Record> = TweakDBInterface.GetHUD_Preset_EntryRecord(t"HUDPreset.T5");
    if IsDefined(presetRec) {
      let entries: array<CName> = presetRec.HudEntries();
      let i: Int32 = 0;
      while i < ArraySize(entries) {
        uiSys.SetHudEntryForcedVisibility(entries[i], worlduiEntryVisibility.TierVisibility);
        i += 1;
      }
    }
    uiSys.SetHudEntryForcedVisibility(n"player_health_bar", worlduiEntryVisibility.TierVisibility);
    uiSys.SetHudEntryForcedVisibility(n"root_top_left", worlduiEntryVisibility.TierVisibility);
    if !EdgerunnersStateSystem.IsPostMikoshiJohnnySuppressed(gi) {
      uiSys.SetHudEntryForcedVisibility(n"hud_johnny", worlduiEntryVisibility.TierVisibility);
    }
    uiSys.SetHudEntryForcedVisibility(n"new_phone", worlduiEntryVisibility.TierVisibility);
    if hideBriefing {
      uiSys.SetHudEntryForcedVisibility(n"briefing_sequence_player", worlduiEntryVisibility.TierVisibility);
    }
  }

  public func DestroyMikoshiChoiceBlackTransition() -> Void {
    if this.m_mikoshiChoiceFadeDelayID != GetInvalidDelayID() {
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
      if IsDefined(ds) {
        ds.CancelCallback(this.m_mikoshiChoiceFadeDelayID);
      }
      this.m_mikoshiChoiceFadeDelayID = GetInvalidDelayID();
    }
    if IsDefined(this.m_mikoshiChoiceFadeRect) {
      let parent: wref<inkCompoundWidget> = this.m_mikoshiChoiceFadeRect.GetParentWidget() as inkCompoundWidget;
      if IsDefined(parent) {
        parent.RemoveChild(this.m_mikoshiChoiceFadeRect);
      }
      this.m_mikoshiChoiceFadeRect = null;
    }
    this.m_mikoshiChoiceFadeElapsed = 0.0;
    this.m_mikoshiChoiceFadeHoldSec = 1.0;
  }

  public func StartMikoshiChoiceBlackTransition(holdSeconds: Float) -> Void {
    this.DestroyMikoshiChoiceBlackTransition();
    if !IsDefined(this.m_whiteFlashHudRoot) {
      return;
    }
    let rect: ref<inkRectangle> = new inkRectangle();
    rect.SetName(n"EdgerunnersMikoshiChoiceBlackFade");
    rect.SetAnchor(inkEAnchor.Fill);
    rect.SetSize(3840.0, 2160.0);
    rect.SetInteractive(false);
    let blackColor: HDRColor;
    blackColor.Red = 0.0;
    blackColor.Green = 0.0;
    blackColor.Blue = 0.0;
    blackColor.Alpha = 1.0;
    rect.SetTintColor(blackColor);
    rect.SetOpacity(0.0);
    this.m_whiteFlashHudRoot.AddChildWidget(rect);
    this.m_mikoshiChoiceFadeRect = rect;
    this.m_mikoshiChoiceFadeElapsed = 0.0;
    this.m_mikoshiChoiceFadeHoldSec = holdSeconds > 0.1 ? holdSeconds : 1.0;
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
    if IsDefined(ds) {
      this.m_mikoshiChoiceFadeDelayID = ds.DelayCallback(
        EdgerunnersMikoshiChoiceFadeTickCallback.Create(this),
        0.03,
        false
      );
    }
  }

  public func OnMikoshiChoiceBlackFadeTick() -> Void {
    this.m_mikoshiChoiceFadeDelayID = GetInvalidDelayID();
    if !IsDefined(this.m_mikoshiChoiceFadeRect) {
      return;
    }
    this.m_mikoshiChoiceFadeElapsed += 0.03;
    let fadeInDur: Float = 0.25;
    let holdEnd: Float = fadeInDur + this.m_mikoshiChoiceFadeHoldSec;
    let fadeOutDur: Float = 0.35;
    let totalDur: Float = holdEnd + fadeOutDur;

    let alpha: Float = 0.0;
    if this.m_mikoshiChoiceFadeElapsed < fadeInDur {
      alpha = ClampF(this.m_mikoshiChoiceFadeElapsed / fadeInDur, 0.0, 1.0);
    } else if this.m_mikoshiChoiceFadeElapsed < holdEnd {
      alpha = 1.0;
    } else if this.m_mikoshiChoiceFadeElapsed < totalDur {
      alpha = ClampF(1.0 - ((this.m_mikoshiChoiceFadeElapsed - holdEnd) / fadeOutDur), 0.0, 1.0);
    } else {
      this.DestroyMikoshiChoiceBlackTransition();
      return;
    }
    this.m_mikoshiChoiceFadeRect.SetOpacity(alpha);
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
    if IsDefined(ds) {
      this.m_mikoshiChoiceFadeDelayID = ds.DelayCallback(
        EdgerunnersMikoshiChoiceFadeTickCallback.Create(this),
        0.03,
        false
      );
    }
  }

  public func DestroyMikoshiWhiteFlashWidget() -> Void {
    if this.m_whiteFlashDelayID != GetInvalidDelayID() {
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
      if IsDefined(ds) {
        ds.CancelCallback(this.m_whiteFlashDelayID);
      }
      this.m_whiteFlashDelayID = GetInvalidDelayID();
    }
    if IsDefined(this.m_whiteFlashRect) {
      let parent: wref<inkCompoundWidget> = this.m_whiteFlashRect.GetParentWidget() as inkCompoundWidget;
      if IsDefined(parent) {
        parent.RemoveChild(this.m_whiteFlashRect);
      }
      this.m_whiteFlashRect = null;
    }
    this.m_whiteFlashElapsed = 0.0;
    this.m_whiteFlashFinalized = false;
  }

  public func StartMikoshiSurfaceWhiteFlash() -> Void {
    this.DestroyMikoshiWhiteFlashWidget();

    let gi: GameInstance = this.GetGameInstance();
    let audioSys: ref<AudioSystem> = GameInstance.GetAudioSystem(gi);
    if IsDefined(audioSys) {
      audioSys.Play(n"ui_jingle_quest_success");
    }

    if IsDefined(this.m_whiteFlashHudRoot) {
      let rect: ref<inkRectangle> = new inkRectangle();
      rect.SetName(n"EdgerunnersMikoshiWhiteFlash");
      rect.SetAnchor(inkEAnchor.Fill);
      rect.SetSize(3840.0, 2160.0);
      rect.SetInteractive(false);
      let whiteColor: HDRColor;
      whiteColor.Red = 1.0;
      whiteColor.Green = 1.0;
      whiteColor.Blue = 1.0;
      whiteColor.Alpha = 1.0;
      rect.SetTintColor(whiteColor);
      rect.SetOpacity(0.0);
      rect.SetVisible(true);
      rect.Reparent(this.m_whiteFlashHudRoot);
      this.m_whiteFlashRect = rect;
    }

    this.m_whiteFlashElapsed = 0.0;
    this.m_whiteFlashFinalized = false;
    this.ScheduleNextWhiteFlashTick();
    FTLog("[Edgerunners2076:Feedback] StartMikoshiSurfaceWhiteFlash started.");
  }

  private func ScheduleNextWhiteFlashTick() -> Void {
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
    if !IsDefined(ds) {
      return;
    }
    this.m_whiteFlashDelayID = ds.DelayCallback(
      EdgerunnersWhiteFlashTickCallback.Create(this),
      0.03,
      false
    );
  }

  public func OnMikoshiWhiteFlashTick() -> Void {
    this.m_whiteFlashDelayID = GetInvalidDelayID();
    this.m_whiteFlashElapsed += 0.03;

    let alpha: Float = 0.0;
    if this.m_whiteFlashElapsed < 0.35 {
      alpha = ClampF(this.m_whiteFlashElapsed / 0.35, 0.0, 1.0);
    } else if this.m_whiteFlashElapsed < 1.25 {
      alpha = 1.0;
    } else if this.m_whiteFlashElapsed < 2.25 {
      alpha = ClampF(1.0 - ((this.m_whiteFlashElapsed - 1.25) / 1.0), 0.0, 1.0);
    } else {
      if !this.m_whiteFlashFinalized {
        this.m_whiteFlashFinalized = true;
        let encSysEnd: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(this.GetGameInstance());
        if IsDefined(encSysEnd) {
          encSysEnd.FinalizeMikoshiFirstSurfaceFlash();
        }
      }
      this.DestroyMikoshiWhiteFlashWidget();
      return;
    }

    if IsDefined(this.m_whiteFlashRect) {
      this.m_whiteFlashRect.SetOpacity(alpha);
    }

    if !this.m_whiteFlashFinalized && this.m_whiteFlashElapsed >= 0.40 {
      this.m_whiteFlashFinalized = true;
      let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(this.GetGameInstance());
      if IsDefined(encSys) {
        encSys.FinalizeMikoshiFirstSurfaceFlash();
      }
    }

    this.ScheduleNextWhiteFlashTick();
  }

  private func CancelEpilogueRestoreTimers() -> Void {
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
    if this.m_epilogueRestorePollDelayID != GetInvalidDelayID() {
      if IsDefined(ds) {
        ds.CancelCallback(this.m_epilogueRestorePollDelayID);
      }
      this.m_epilogueRestorePollDelayID = GetInvalidDelayID();
    }
    if this.m_epilogueRestoreSettleDelayID != GetInvalidDelayID() {
      if IsDefined(ds) {
        ds.CancelCallback(this.m_epilogueRestoreSettleDelayID);
      }
      this.m_epilogueRestoreSettleDelayID = GetInvalidDelayID();
    }
    if this.m_deferredWeaponRestoreDelayID != GetInvalidDelayID() {
      if IsDefined(ds) {
        ds.CancelCallback(this.m_deferredWeaponRestoreDelayID);
      }
      this.m_deferredWeaponRestoreDelayID = GetInvalidDelayID();
    }
    this.m_epilogueRestorePolling = false;
  }

  // Resolves ArchiveXL secondaryKey via GetLocalizedTextByKey; falls back to English
  // text whenever the packed .archive is not yet installed.
  public const func ResolveLocalizedOrFallback(locKey: CName, fallbackText: String) -> String {
    let resolved: String = GetLocalizedTextByKey(locKey);
    if Equals(resolved, "") || Equals(resolved, NameToString(locKey)) {
      return fallbackText;
    }
    return resolved;
  }

  // ---------------------------------------------------------------------------
  // Internal Helpers
  // ---------------------------------------------------------------------------

  private const func GetLocalPlayer() -> ref<GameObject> {
    let ps: ref<PlayerSystem> = GameInstance.GetPlayerSystem(this.GetGameInstance());
    if !IsDefined(ps) {
      return null;
    }
    let controlled: ref<GameObject> = ps.GetLocalPlayerControlledGameObject();
    if IsDefined(controlled) {
      return controlled;
    }
    return ps.GetLocalPlayerMainGameObject();
  }

  private func CancelRelicClearTimer() -> Void {
    if this.m_relicSeizureClearDelayID != GetInvalidDelayID() {
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
      if IsDefined(ds) {
        ds.CancelCallback(this.m_relicSeizureClearDelayID);
      }
      this.m_relicSeizureClearDelayID = GetInvalidDelayID();
    }
  }

  private func CancelFaradayTraceTimer() -> Void {
    if this.m_faradayTraceDelayID != GetInvalidDelayID() {
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
      if IsDefined(ds) {
        ds.CancelCallback(this.m_faradayTraceDelayID);
      }
      this.m_faradayTraceDelayID = GetInvalidDelayID();
    }
  }

  private func CancelPostUnmountFlatlineTimer() -> Void {
    if this.m_postUnmountFlatlineDelayID != GetInvalidDelayID() {
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
      if IsDefined(ds) {
        ds.CancelCallback(this.m_postUnmountFlatlineDelayID);
      }
      this.m_postUnmountFlatlineDelayID = GetInvalidDelayID();
    }
  }

  private func CancelFlatlineRetryTimer() -> Void {
    if this.m_flatlineRetryDelayID != GetInvalidDelayID() {
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
      if IsDefined(ds) {
        ds.CancelCallback(this.m_flatlineRetryDelayID);
      }
      this.m_flatlineRetryDelayID = GetInvalidDelayID();
    }
  }

  private func CancelFaradayEndingTimer() -> Void {
    if this.m_faradayEndingDelayID != GetInvalidDelayID() {
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
      if IsDefined(ds) {
        ds.CancelCallback(this.m_faradayEndingDelayID);
      }
      this.m_faradayEndingDelayID = GetInvalidDelayID();
    }
  }

  private func CancelFaradayUnlockPulseTimer() -> Void {
    if this.m_faradayUnlockPulseDelayID != GetInvalidDelayID() {
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
      if IsDefined(ds) {
        ds.CancelCallback(this.m_faradayUnlockPulseDelayID);
      }
      this.m_faradayUnlockPulseDelayID = GetInvalidDelayID();
    }
  }

  private func CancelFaradaySafetyWatchdogTimer() -> Void {
    if this.m_faradaySafetyWatchdogDelayID != GetInvalidDelayID() {
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
      if IsDefined(ds) {
        ds.CancelCallback(this.m_faradaySafetyWatchdogDelayID);
      }
      this.m_faradaySafetyWatchdogDelayID = GetInvalidDelayID();
    }
  }

  private const func DebugLog(msg: String) -> Void {
    if EdgerunnersConfig.EnableDebugLogging() {
      ScriptLog(s"[Edgerunners2076:Feedback] \(msg)");
    }
  }
}

// =============================================================================
// Vanilla "V Suicide" Ending Screen Wiring (Strictly Gated on Faraday Death Flag)
// Normal deaths stay 100% vanilla; closing FinalBoards routes safely to DeathMenu.
// =============================================================================

@wrapMethod(gameuiInGameMenuGameController)
protected cb func OnDisplayDeathMenu(value: Bool) -> Bool {
  if value {
    let player: ref<GameObject> = this.GetPlayerControlledObject();
    if IsDefined(player) {
      let gi: GameInstance = player.GetGame();
      let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
      if IsDefined(fb) && fb.IsRebeccaDeathCreditsPending() {
        fb.SetFaradayCreditsActive(true);
        fb.ArmFaradayEndingWatchdog();
        let dsR: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
        if IsDefined(dsR) {
          let delayEvtR: ref<DeathMenuDelayEvent> = new DeathMenuDelayEvent();
          dsR.DelayEvent(player, delayEvtR, 1.5);
        }
        FTLog("[Edgerunners2076:Feedback] OnDisplayDeathMenu: armed Rebecca motel TV credits via native DeathMenuDelayEvent (+1.5s).");
        return true;
      }
      if IsDefined(fb) && fb.IsFaradaySuicideEndingPending() {
        fb.SetFaradayCreditsActive(true);
        fb.ArmFaradayEndingWatchdog();
        let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
        if IsDefined(ds) {
          let delayEvt: ref<DeathMenuDelayEvent> = new DeathMenuDelayEvent();
          ds.DelayEvent(player, delayEvt, 2.0);
        }
        FTLog("[Edgerunners2076:Feedback] OnDisplayDeathMenu: armed Faraday WNS credits via native DeathMenuDelayEvent (+2.0s).");
        return true;
      }
      if IsDefined(fb) && fb.IsFaradayCreditsActive() && !fb.IsFaradayFinalBoardsEntered() {
        return true;
      }
    }
  }
  return wrappedMethod(value);
}

@wrapMethod(gameuiInGameMenuGameController)
protected cb func OnDeathScreenDelayEvent(evt: ref<DeathMenuDelayEvent>) -> Bool {
  let player: ref<GameObject> = this.GetPlayerControlledObject();
  if IsDefined(player) {
    let gi: GameInstance = player.GetGame();
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if IsDefined(fb) && fb.IsRebeccaDeathCreditsPending() {
      fb.FireRebeccaTvCreditsNow(player);
      return true;
    }
    if IsDefined(fb) && (fb.IsFaradaySuicideEndingPending() || (fb.IsFaradayCreditsActive() && !fb.IsFaradayFinalBoardsEntered())) {
      fb.FireFaradayCr2wCreditsNow(player);
      return true;
    }
  }
  return wrappedMethod(evt);
}

@addMethod(MenuScenario_Idle)
protected cb func OnShowFaradayDeathCredits(userData: ref<IScriptable>) -> Bool {
  FTLog("[Edgerunners2076:Feedback] MenuScenario_Idle.OnShowFaradayDeathCredits -> MenuScenario_DeathMenu.");
  this.SwitchToScenario(n"MenuScenario_DeathMenu", userData);
  return true;
}

@addMethod(MenuScenario_BaseMenu)
protected cb func OnShowFaradayDeathCredits(userData: ref<IScriptable>) -> Bool {
  FTLog("[Edgerunners2076:Feedback] MenuScenario_BaseMenu.OnShowFaradayDeathCredits -> CloseMenu + MenuScenario_DeathMenu.");
  this.CloseMenu();
  this.SwitchToScenario(n"MenuScenario_DeathMenu", userData);
  return true;
}

@addField(MenuScenario_DeathMenu)
private let m_edgerunnersShowingTvCredits: Bool;

@wrapMethod(MenuScenario_DeathMenu)
protected cb func OnEnterScenario(prevScenario: CName, userData: ref<IScriptable>) -> Bool {
  let tvData: ref<EdgerunnersTvCreditsData> = userData as EdgerunnersTvCreditsData;
  if IsDefined(tvData) {
    this.m_edgerunnersShowingTvCredits = true;
    let menuState: wref<inkMenusState> = this.GetMenusState();
    if IsDefined(menuState) {
      menuState.ShowMenus(true);
    }
    this.SwitchMenu(n"finalboards_credits", tvData);
    FTLog(s"[Edgerunners2076:Feedback] MenuScenario_DeathMenu.OnEnterScenario -> finalboards_credits (unpaused, ShowMenus=true; prev=\(NameToString(prevScenario))).");
    return true;
  }
  this.m_edgerunnersShowingTvCredits = false;
  return wrappedMethod(prevScenario, userData);
}

@addMethod(MenuScenario_DeathMenu)
protected cb func OnCloseFinalBoardsRequest() -> Bool {
  if this.m_edgerunnersShowingTvCredits || Equals(this.m_currMenuName, n"finalboards_credits") {
    this.m_edgerunnersShowingTvCredits = false;
    this.CloseMenu();
    let menuState: wref<inkMenusState> = this.GetMenusState();
    if IsDefined(menuState) {
      menuState.OpenMenu(n"pause_menu_background");
    }
    let deathData: ref<DeathMenuUserData> = new DeathMenuUserData();
    this.SwitchMenu(n"death_menu", deathData);
    FTLog("[Edgerunners2076:Feedback] MenuScenario_DeathMenu.OnCloseFinalBoardsRequest -> death_menu.");
    return true;
  }
  return false;
}

@wrapMethod(MenuScenario_DeathMenu)
protected cb func OnBack() -> Bool {
  if this.m_edgerunnersShowingTvCredits || Equals(this.m_currMenuName, n"finalboards_credits") {
    this.m_edgerunnersShowingTvCredits = false;
    this.CloseMenu();
    let menuState: wref<inkMenusState> = this.GetMenusState();
    if IsDefined(menuState) {
      menuState.OpenMenu(n"pause_menu_background");
    }
    let deathData: ref<DeathMenuUserData> = new DeathMenuUserData();
    this.SwitchMenu(n"death_menu", deathData);
    FTLog("[Edgerunners2076:Feedback] MenuScenario_DeathMenu.OnBack -> death_menu.");
    return true;
  }
  return wrappedMethod();
}

@addField(MenuScenario_FinalBoards)
private let m_edgerunnersTvCredits: Bool;

@addMethod(MenuScenario_FinalBoards)
protected cb func OnMarkEdgerunnersTvCredits() -> Bool {
  this.m_edgerunnersTvCredits = true;
  return true;
}

@wrapMethod(MenuScenario_FinalBoards)
protected cb func OnEnterScenario(prevScenario: CName, userData: ref<IScriptable>) -> Bool {
  this.m_edgerunnersTvCredits = false;
  return wrappedMethod(prevScenario, userData);
}

@addMethod(MenuScenario_FinalBoards)
protected cb func OnOpenPauseMenu() -> Bool {
  if this.m_edgerunnersTvCredits {
    this.m_edgerunnersTvCredits = false;
    FTLog("[Edgerunners2076:Feedback] MenuScenario_FinalBoards.OnOpenPauseMenu -> MenuScenario_DeathMenu.");
    this.CloseMenu();
    this.SwitchToScenario(n"MenuScenario_DeathMenu");
    return true;
  }
  return false;
}

@addField(CreditsGameController)
private let m_edgerunnersTvCreditsMode: Bool;

@addField(CreditsGameController)
private let m_edgerunnersBroadcastMenuMode: Bool;

@addField(CreditsGameController)
private let m_edgerunnersNewsPlaylistIndex: Int32;

@addField(CreditsGameController)
private let m_edgerunnersNewsPlaylistDone: Bool;

@addField(CreditsGameController)
private let m_edgerunnersNewsCallbackRegistered: Bool;

@addField(CreditsGameController)
private let m_edgerunnersWnsAudioPending: Bool;

@addField(CreditsGameController)
private let m_edgerunnersWnsAudioStarted: Bool;

@addField(CreditsGameController)
private let m_edgerunnersWnsLastTimeMs: Uint32;

@addField(CreditsGameController)
private let m_edgerunnersWnsWaitElapsed: Float;

@addMethod(CreditsGameController)
private func GetEdgerunnersFeedbackSystem() -> ref<EdgerunnersFeedbackSystem> {
  let player: ref<GameObject> = this.GetPlayerControlledObject();
  if !IsDefined(player) {
    return null;
  }
  return EdgerunnersFeedbackSystem.GetInstance(player.GetGame());
}

@addMethod(CreditsGameController)
private const func GetEdgerunnersNewsVideoPath(index: Int32) -> ResRef {
  if index == 0 {
    return r"base\\movies\\tv\\n54_news\\tv_n54_news_05.bk2";
  }
  if index == 1 {
    return r"base\\movies\\tv\\n54_news\\tv_n54_news_07.bk2";
  }
  let invalidPath: ResRef;
  return invalidPath;
}

@addMethod(EquipmentSystemPlayerData)
public const func EdgerunnersHasEquipmentSet(setName: CName) -> Bool {
  let i: Int32 = 0;
  while i < ArraySize(this.m_equipment.equipmentSets) {
    if Equals(this.m_equipment.equipmentSets[i].setName, setName) {
      return true;
    }
    i += 1;
  }
  return false;
}

@addMethod(CreditsGameController)
private const func GetEdgerunnersNewsPlayEvent(index: Int32) -> CName {
  if index == 0 {
    return n"q004_placeholder_ambient_on";
  }
  return n"mus_e3demo_end_short_01_START";
}

@addMethod(CreditsGameController)
private func StopOtherEdgerunnersNewsAudio(audioSys: ref<AudioSystem>, skipIndex: Int32) -> Void {
  if !IsDefined(audioSys) {
    return;
  }
  if skipIndex != 0 {
    audioSys.Play(n"q004_placeholder_ambient_off");
    audioSys.Stop(n"q004_placeholder_ambient_on");
  }
  if skipIndex != 1 {
    audioSys.Play(n"mus_e3demo_end_short_02_STOP");
    audioSys.Stop(n"mus_e3demo_end_short_01_START");
  }
}

@addMethod(CreditsGameController)
private func StopAllEdgerunnersNewsAudio(audioSys: ref<AudioSystem>) -> Void {
  this.StopOtherEdgerunnersNewsAudio(audioSys, -1);
}

@addMethod(CreditsGameController)
private func StartEdgerunnersNewsClip(index: Int32) -> Void {
  let player: ref<GameObject> = this.GetPlayerControlledObject();
  if IsDefined(player) {
    let audioSys: ref<AudioSystem> = GameInstance.GetAudioSystem(player.GetGame());
    if index < 0 || index >= 2 {
      this.StopAllEdgerunnersNewsAudio(audioSys);
    } else {
      this.StopOtherEdgerunnersNewsAudio(audioSys, index);
    }
  }
  if index < 0 || index >= 2 {
    this.m_edgerunnersNewsPlaylistDone = true;
    this.m_edgerunnersWnsAudioPending = false;
    this.m_edgerunnersWnsAudioStarted = false;
    this.m_edgerunnersWnsLastTimeMs = 0u;
    this.m_edgerunnersWnsWaitElapsed = 0.0;
    if inkWidgetRef.IsValid(this.m_binkVideo) {
      let invalidEndPath: ResRef;
      inkVideoRef.Stop(this.m_binkVideo);
      inkVideoRef.SetVideoPath(this.m_binkVideo, invalidEndPath);
      inkWidgetRef.SetVisible(this.m_binkVideo, false);
    }
    FTLog("[Edgerunners2076:Feedback] CreditsGameController: 2-report news playlist completed; hid m_binkVideo cleanly (no loop).");
    return;
  }

  this.m_edgerunnersNewsPlaylistIndex = index;
  this.m_edgerunnersNewsPlaylistDone = false;
  this.m_edgerunnersWnsAudioPending = true;
  this.m_edgerunnersWnsAudioStarted = false;
  this.m_edgerunnersWnsLastTimeMs = 0u;
  this.m_edgerunnersWnsWaitElapsed = 0.0;

  if inkWidgetRef.IsValid(this.m_binkVideo) {
    let invalidPath: ResRef;
    inkVideoRef.Stop(this.m_binkVideo);
    inkVideoRef.SetVideoPath(this.m_binkVideo, invalidPath);
    inkVideoRef.SetVideoPath(this.m_binkVideo, this.GetEdgerunnersNewsVideoPath(index));
    inkVideoRef.SetLoop(this.m_binkVideo, false);
    inkWidgetRef.SetSize(this.m_binkVideo, 1280.0, 720.0);
    inkWidgetRef.SetTranslation(this.m_binkVideo, 0.0, -340.0);
    inkWidgetRef.SetVisible(this.m_binkVideo, true);
    inkWidgetRef.SetOpacity(this.m_binkVideo, 1.0);
    inkVideoRef.Play(this.m_binkVideo);
    if index + 1 < 2 {
      inkVideoRef.PreloadNextVideo(this.m_binkVideo, this.GetEdgerunnersNewsVideoPath(index + 1));
    }
    FTLog(s"[Edgerunners2076:Feedback] StartEdgerunnersNewsClip: started report #\(index + 1)/2 (non-looping, audio deferred to exact first decoded frame).");
  }
}

@addMethod(CreditsGameController)
protected cb func OnEdgerunnersNewsVideoFinished(target: wref<inkVideo>) -> Bool {
  if !this.m_edgerunnersTvCreditsMode || this.m_edgerunnersNewsPlaylistDone || !this.m_edgerunnersWnsAudioStarted {
    return false;
  }
  FTLog(s"[Edgerunners2076:Feedback] OnEdgerunnersNewsVideoFinished: report #\(this.m_edgerunnersNewsPlaylistIndex + 1)/2 finished -> advancing.");
  this.StartEdgerunnersNewsClip(this.m_edgerunnersNewsPlaylistIndex + 1);
  return true;
}

@addMethod(CreditsGameController)
private func ApplyFaradaySuicideVideoOverride() -> Void {
  this.isInFinalBoardsMode = false;
  this.isPreVideoFinished = true;
  if inkWidgetRef.IsValid(this.m_sceneTexture) {
    inkWidgetRef.SetVisible(this.m_sceneTexture, false);
  }
  if inkWidgetRef.IsValid(this.m_backgroundVideo) {
    inkVideoRef.Stop(this.m_backgroundVideo);
    inkWidgetRef.SetVisible(this.m_backgroundVideo, false);
  }
  if inkWidgetRef.IsValid(this.m_musicVideoEp1) {
    inkVideoRef.Stop(this.m_musicVideoEp1);
    inkWidgetRef.SetVisible(this.m_musicVideoEp1, false);
  }
  if inkWidgetRef.IsValid(this.m_creditsAnimEp1) {
    inkWidgetRef.SetVisible(this.m_creditsAnimEp1, false);
  }
  if inkWidgetRef.IsValid(this.m_videoContainer) {
    inkWidgetRef.SetVisible(this.m_videoContainer, true);
  }
  if this.m_edgerunnersBroadcastMenuMode {
    let modeEvt: ref<inkMenuLayer_SetMenuModeEvent> = new inkMenuLayer_SetMenuModeEvent();
    modeEvt.Init(inkMenuMode.PauseMenu, inkMenuState.Enabled);
    this.QueueBroadcastEvent(modeEvt);
  }
  let player: ref<GameObject> = this.GetPlayerControlledObject();
  if IsDefined(player) {
    GameObjectEffectHelper.StopEffectEvent(player, n"dying");
    GameObjectEffectHelper.StopEffectEvent(player, n"hacking_glitch_low");
    GameObjectEffectHelper.StopEffectEvent(player, n"hacks_brain_bolt");
    GameObjectEffectHelper.StopEffectEvent(player, n"hacks_brain_bolt_kill");
    GameObjectEffectHelper.StopEffectEvent(player, n"hacking_interference_shot");
    GameObject.StopSoundEvent(player, n"ui_focus_mode_scanning_qh");
    GameObject.StopSoundEvent(player, n"quickhack_synapse_burnout");
    GameObject.StopSoundEvent(player, n"ui_death_hacked");
    let audioSys: ref<AudioSystem> = GameInstance.GetAudioSystem(player.GetGame());
    if IsDefined(audioSys) {
      audioSys.Play(n"global_death_exit");
      audioSys.Play(n"mus_finalcredits_STOP");
      audioSys.Stop(n"mus_finalboards_START");
      audioSys.Stop(n"mus_finalcredits");
      audioSys.Play(n"ST_Loading_Screen_On_Set_State");
    }
  }
  if inkWidgetRef.IsValid(this.m_binkVideo) {
    if !this.m_edgerunnersNewsCallbackRegistered {
      inkWidgetRef.RegisterToCallback(this.m_binkVideo, n"OnVideoFinished", this, n"OnEdgerunnersNewsVideoFinished");
      this.m_edgerunnersNewsCallbackRegistered = true;
    }
    this.m_edgerunnersNewsPlaylistDone = false;
    this.StartEdgerunnersNewsClip(0);
  } else {
    FTLog("[Edgerunners2076:Feedback] ApplyFaradaySuicideVideoOverride: m_binkVideo ref invalid.");
  }
  if inkWidgetRef.IsValid(this.exitTooltipContainer) {
    inkWidgetRef.SetVisible(this.exitTooltipContainer, true);
  }
}

@wrapMethod(CreditsGameController)
protected cb func OnSetUserData(data: ref<IScriptable>) -> Bool {
  let res: Bool = wrappedMethod(data);
  let fb: ref<EdgerunnersFeedbackSystem> = this.GetEdgerunnersFeedbackSystem();
  let isFaradayMarker: Bool = IsDefined(data as EdgerunnersTvCreditsData);
  let isFaraday: Bool = isFaradayMarker || (IsDefined(fb) && fb.IsFaradayCreditsActive());
  let isReaper: Bool = IsDefined(fb) && fb.IsReaperDeathCreditsActive();
  if isFaraday || isReaper {
    this.m_edgerunnersTvCreditsMode = true;
    this.m_edgerunnersBroadcastMenuMode = isFaradayMarker;
    this.isInFinalBoardsMode = false;
    if inkWidgetRef.IsValid(this.m_sceneTexture) {
      inkWidgetRef.SetVisible(this.m_sceneTexture, false);
    }
    if inkWidgetRef.IsValid(this.m_binkVideo) {
      inkVideoRef.PreloadNextVideo(this.m_binkVideo, this.GetEdgerunnersNewsVideoPath(0));
    }
    if isFaraday && IsDefined(fb) {
      fb.DestroyFaradayBlackFadeWidget();
      fb.MarkFaradayFinalBoardsEntered();
      fb.MarkFaradayCreditsShown();
    }
    if isReaper && IsDefined(fb) {
      fb.SetReaperDeathCreditsActive(true);
    }
    let player: ref<GameObject> = this.GetPlayerControlledObject();
    if IsDefined(player) {
      let uiSys: ref<UISystem> = GameInstance.GetUISystem(player.GetGame());
      if IsDefined(uiSys) {
        let markEvt: ref<inkMenuInstance_SpawnEvent> = new inkMenuInstance_SpawnEvent();
        markEvt.Init(n"OnMarkEdgerunnersTvCredits");
        uiSys.QueueEvent(markEvt);
      }
    }
    FTLog(s"[Edgerunners2076:Feedback] CreditsGameController.OnSetUserData: armed 2-report news credits mode (isFaraday=\(isFaraday), isReaper=\(isReaper); single-start deferred to PlayCredits).");
  }
  return res;
}

@wrapMethod(CreditsGameController)
private func PlayCredits() -> Void {
  wrappedMethod();
  if this.m_edgerunnersTvCreditsMode {
    this.ApplyFaradaySuicideVideoOverride();
    FTLog("[Edgerunners2076:Feedback] CreditsGameController.PlayCredits: started right-side 1280x720 2-report news playlist.");
  }
}

@wrapMethod(CreditsGameController)
private func PlayNextVideo() -> Void {
  if this.m_edgerunnersTvCreditsMode {
    return;
  }
  wrappedMethod();
}

@wrapMethod(CreditsGameController)
protected cb func OnUpdate(timeDelta: Float) -> Bool {
  let res: Bool = wrappedMethod(timeDelta);
  if this.m_edgerunnersTvCreditsMode && !this.m_edgerunnersNewsPlaylistDone && inkWidgetRef.IsValid(this.m_binkVideo) {
    let isPlaying: Bool = inkVideoRef.IsPlayingVideo(this.m_binkVideo);
    let summary: VideoWidgetSummary = inkVideoRef.GetVideoWidgetSummary(this.m_binkVideo);
    let summaryValid: Bool = summary.width > 0u && summary.width < 8192u && summary.height > 0u && summary.height < 8192u && summary.currentTimeMs < 600000u;
    if this.m_edgerunnersWnsAudioPending && !this.m_edgerunnersWnsAudioStarted {
      this.m_edgerunnersWnsWaitElapsed += timeDelta;
      if (isPlaying && summaryValid) || this.m_edgerunnersWnsWaitElapsed >= 1.0 {
        let player: ref<GameObject> = this.GetPlayerControlledObject();
        if IsDefined(player) {
          let audioSys: ref<AudioSystem> = GameInstance.GetAudioSystem(player.GetGame());
          if IsDefined(audioSys) {
            audioSys.Play(this.GetEdgerunnersNewsPlayEvent(this.m_edgerunnersNewsPlaylistIndex));
          }
        }
        this.m_edgerunnersWnsAudioStarted = true;
        this.m_edgerunnersWnsAudioPending = false;
        this.m_edgerunnersWnsLastTimeMs = summaryValid ? summary.currentTimeMs : 0u;
        FTLog(s"[Edgerunners2076:Feedback] CreditsGameController.OnUpdate: synced report #\(this.m_edgerunnersNewsPlaylistIndex + 1)/2 audio start (valid=\(summaryValid), size=\(summary.width)x\(summary.height), frame=\(summary.currentFrame), timeMs=\(this.m_edgerunnersWnsLastTimeMs), wait=\(this.m_edgerunnersWnsWaitElapsed)s).");
      }
    } else if this.m_edgerunnersWnsAudioStarted {
      if isPlaying {
        if summary.currentTimeMs < 600000u && summary.currentTimeMs > this.m_edgerunnersWnsLastTimeMs {
          this.m_edgerunnersWnsLastTimeMs = summary.currentTimeMs;
        }
      } else if this.m_edgerunnersWnsLastTimeMs > 500u {
        FTLog(s"[Edgerunners2076:Feedback] CreditsGameController.OnUpdate: dual-guard detected end of report #\(this.m_edgerunnersNewsPlaylistIndex + 1)/2 (lastMs=\(this.m_edgerunnersWnsLastTimeMs)) -> advancing.");
        this.StartEdgerunnersNewsClip(this.m_edgerunnersNewsPlaylistIndex + 1);
      }
    }
  }
  return res;
}

@wrapMethod(CreditsGameController)
protected cb func OnUninitialize() -> Bool {
  if this.m_edgerunnersNewsCallbackRegistered && inkWidgetRef.IsValid(this.m_binkVideo) {
    inkWidgetRef.UnregisterFromCallback(this.m_binkVideo, n"OnVideoFinished", this, n"OnEdgerunnersNewsVideoFinished");
  }
  this.m_edgerunnersNewsCallbackRegistered = false;
  this.m_edgerunnersNewsPlaylistIndex = 0;
  this.m_edgerunnersNewsPlaylistDone = false;
  this.m_edgerunnersWnsAudioPending = false;
  this.m_edgerunnersWnsAudioStarted = false;
  this.m_edgerunnersWnsLastTimeMs = 0u;
  this.m_edgerunnersWnsWaitElapsed = 0.0;
  if this.m_edgerunnersBroadcastMenuMode {
    this.m_edgerunnersBroadcastMenuMode = false;
    let modeEvt: ref<inkMenuLayer_SetMenuModeEvent> = new inkMenuLayer_SetMenuModeEvent();
    modeEvt.Init(inkMenuMode.PauseMenu, inkMenuState.Disabled);
    this.QueueBroadcastEvent(modeEvt);
  }
  if this.m_edgerunnersTvCreditsMode {
    this.m_edgerunnersTvCreditsMode = false;
    if inkWidgetRef.IsValid(this.m_binkVideo) {
      let invalidPath: ResRef;
      inkVideoRef.Stop(this.m_binkVideo);
      inkVideoRef.SetVideoPath(this.m_binkVideo, invalidPath);
    }
    let player: ref<GameObject> = this.GetPlayerControlledObject();
    if IsDefined(player) {
      let gi: GameInstance = player.GetGame();
      let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
      if IsDefined(qs) && qs.GetFact(n"block_death_menu") != 0 {
        qs.SetFact(n"block_death_menu", 0);
      }
      let audioSys: ref<AudioSystem> = GameInstance.GetAudioSystem(gi);
      if IsDefined(audioSys) {
        this.StopAllEdgerunnersNewsAudio(audioSys);
        audioSys.Play(n"mus_finalcredits_STOP");
        audioSys.Stop(n"mus_finalboards_START");
        audioSys.Stop(n"mus_finalcredits");
        audioSys.Play(n"ST_Loading_Screen_Off_Set_State");
      }
    }
    let fb: ref<EdgerunnersFeedbackSystem> = this.GetEdgerunnersFeedbackSystem();
    if IsDefined(fb) {
      fb.SetFaradayWorldVoMuted(false);
      fb.ClearFaradayCreditsState();
      fb.ClearReaperDeathCreditsState();
    }
  }
  return wrappedMethod();
}

@wrapMethod(MenuScenario_FinalBoards)
protected cb func OnCloseFinalBoardsRequest() -> Bool {
  if this.m_edgerunnersTvCredits {
    this.m_edgerunnersTvCredits = false;
    FTLog("[Edgerunners2076:Feedback] MenuScenario_FinalBoards.OnCloseFinalBoardsRequest -> MenuScenario_DeathMenu.");
    this.CloseMenu();
    this.SwitchToScenario(n"MenuScenario_DeathMenu");
    return true;
  }
  return wrappedMethod();
}

@wrapMethod(HUDProgressBarController)
protected cb func OnInitialize() -> Bool {
  let res: Bool = wrappedMethod();
  let player: ref<GameObject> = this.GetPlayerControlledObject();
  if IsDefined(player) {
    let gi: GameInstance = player.GetGame();
    if GameInstance.IsValid(gi) {
      let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
      if IsDefined(fb) {
        fb.RegisterWhiteFlashHudRoot(this.GetRootCompoundWidget());
      }
    }
  }
  return res;
}

@wrapMethod(BaseSubtitlesGameController)
protected cb func OnPlayerAttach(playerPuppet: ref<GameObject>) -> Bool {
  let res: Bool = wrappedMethod(playerPuppet);
  if IsDefined(playerPuppet) {
    let gi: GameInstance = playerPuppet.GetGame();
    if GameInstance.IsValid(gi) {
      let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
      if IsDefined(fb) {
        fb.RegisterWhiteFlashHudRoot(this.GetRootCompoundWidget());
      }
    }
  }
  return res;
}

@wrapMethod(MenuScenario_FinalBoards)
protected cb func OnBack() -> Bool {
  if this.m_edgerunnersTvCredits {
    this.m_edgerunnersTvCredits = false;
    FTLog("[Edgerunners2076:Feedback] MenuScenario_FinalBoards.OnBack -> MenuScenario_DeathMenu.");
    this.CloseMenu();
    this.SwitchToScenario(n"MenuScenario_DeathMenu");
    return true;
  }
  return wrappedMethod();
}

@wrapMethod(healthbarWidgetGameController)
protected cb func OnUpdateHealthBarVisibility() -> Bool {
  let res: Bool = wrappedMethod();
  if !IsDefined(this.m_playerObject) {
    return res;
  }
  if this.m_isAutodriveEnabled || this.m_isControllingDevice || NotEquals(this.m_currentVisionPSM, gamePSMVision.Default) {
    return res;
  }
  let gi: GameInstance = this.m_playerObject.GetGame();
  if !GameInstance.IsValid(gi) {
    return res;
  }
  let fbHud: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
  if IsDefined(fbHud) {
    fbHud.EnsureWhiteFlashHudRootRegistered(this.GetRootCompoundWidget());
  }
  let inBypassArmed: Bool = EdgerunnersEncounterSystem.IsPlayerInSafeZoneBypassAreaCached(gi, this.m_playerObject) && !this.IsUnarmed();
  let inAptCombatOrSpar: Bool = EdgerunnersEncounterSystem.IsApartmentCombatOrSparActive(gi);
  let inMikoshiCombat: Bool = EdgerunnersEncounterSystem.IsPlayerInMikoshiEscapeCombat(gi);
  if inBypassArmed || inAptCombatOrSpar || inMikoshiCombat {
    this.ShowRequest();
  }
  return res;
}
