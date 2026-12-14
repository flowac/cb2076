module Edgerunners2076

// =============================================================================
// DelayCallback Subclasses (Weak reference back to system -> zero ref cycle)
// =============================================================================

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

public class EdgerunnersDevilFlatlineCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersFeedbackSystem>;

  public static func Create(system: ref<EdgerunnersFeedbackSystem>) -> ref<EdgerunnersDevilFlatlineCallback> {
    let cb: ref<EdgerunnersDevilFlatlineCallback> = new EdgerunnersDevilFlatlineCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnDevilTrapTimerExpired();
    }
  }
}

public class EdgerunnersDevilFlatlineRetryCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersFeedbackSystem>;

  public static func Create(system: ref<EdgerunnersFeedbackSystem>) -> ref<EdgerunnersDevilFlatlineRetryCallback> {
    let cb: ref<EdgerunnersDevilFlatlineRetryCallback> = new EdgerunnersDevilFlatlineRetryCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnDevilFlatlineRetryTick();
    }
  }
}

// =============================================================================
// Feedback, Relic Seizure, Embers Neural-Kill & Text-Only HUD Presentation
// Zero persistent fields; QuestsSystem facts remain sole persisted state.
// =============================================================================

public class EdgerunnersFeedbackSystem extends ScriptableSystem {

  private let m_playerAttachedCallbackID: Uint32;
  private let m_relicSeizureClearDelayID: DelayID;
  private let m_devilFlatlineDelayID: DelayID;
  private let m_devilFlatlineRetryDelayID: DelayID;
  private let m_devilTrapPreviewOnly: Bool;

  public static func GetSystemName() -> CName {
    return n"Edgerunners2076.EdgerunnersFeedbackSystem";
  }

  public static func GetInstance(gi: GameInstance) -> ref<EdgerunnersFeedbackSystem> {
    if !GameInstance.IsValid(gi) {
      return null;
    }
    return GameInstance.GetScriptableSystemsContainer(gi).Get(EdgerunnersFeedbackSystem.GetSystemName()) as EdgerunnersFeedbackSystem;
  }

  public func OnAttach() -> Void {
    this.m_relicSeizureClearDelayID = GetInvalidDelayID();
    this.m_devilFlatlineDelayID = GetInvalidDelayID();
    this.m_devilFlatlineRetryDelayID = GetInvalidDelayID();
    this.m_devilTrapPreviewOnly = false;

    let ps: ref<PlayerSystem> = GameInstance.GetPlayerSystem(this.GetGameInstance());
    if IsDefined(ps) {
      this.m_playerAttachedCallbackID = ps.RegisterPlayerPuppetAttachedCallback(this, n"OnPlayerPuppetAttached");
    }
  }

  public func OnDetach() -> Void {
    this.CancelRelicClearTimer();
    this.CancelDevilFlatlineTimer();
    this.RemoveRelicSeizureStatusEffects();
    this.RemoveEmbersTrapStatusEffects();

    let ps: ref<PlayerSystem> = GameInstance.GetPlayerSystem(this.GetGameInstance());
    if IsDefined(ps) && this.m_playerAttachedCallbackID != 0u {
      ps.UnregisterPlayerPuppetAttachedCallback(this.m_playerAttachedCallbackID);
    }
    this.m_playerAttachedCallbackID = 0u;
  }

  public func OnRestored(saveVersion: Int32, gameVersion: Int32) -> Void {
    this.CancelRelicClearTimer();
    this.CancelDevilFlatlineTimer();
    this.SanitizePlayerRestrictionsOnLoad();
  }

  public func OnPlayerPuppetAttached(playerPuppet: ref<GameObject>) -> Void {
    this.SanitizePlayerRestrictionsOnLoad();
  }

  // Ensures V is never soft-locked with movement/weapon/glitch/ForceKill restrictions across reloads.
  private func SanitizePlayerRestrictionsOnLoad() -> Void {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGameInstance());
    if IsDefined(qs) && qs.GetFact(EdgerunnersFacts.RelicSeizureActive()) == 0 {
      this.RemoveRelicSeizureStatusEffects();
    }
    if this.m_devilFlatlineDelayID == GetInvalidDelayID() {
      this.RemoveEmbersTrapStatusEffects();
      this.ClearSpikedBdKnockoutEffects();
    }
  }

  // ---------------------------------------------------------------------------
  // 1. Johnny's Rage Relic Seizure (Real 2.51 StatusEffectSystem Stack)
  // ---------------------------------------------------------------------------

  // Drops V to a crouch/kneel, locks weapons & combat cyberware, and triggers heavy Relic malfunction.
  public func TriggerRelicSeizure(durationSeconds: Float) -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
    if !IsDefined(player) || !IsDefined(ses) {
      return;
    }

    let pid: EntityID = player.GetEntityID();
    ses.ApplyStatusEffect(pid, t"BaseStatusEffect.JohnnySicknessHeavy");
    ses.ApplyStatusEffect(pid, t"GameplayRestriction.NoWeapons");
    ses.ApplyStatusEffect(pid, t"GameplayRestriction.NoCombat");
    ses.ApplyStatusEffect(pid, t"GameplayRestriction.ForceCrouch");
    ses.ApplyStatusEffect(pid, t"GameplayRestriction.NoMovement");

    let banner: String = this.ResolveLocalizedOrFallback(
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
  // 2. Rooftop Elevator 5s Cyberware Malfunction Glitch -> Flatline (The Devil Trap)
  // ---------------------------------------------------------------------------

  // Plays a 5.0s cyberware malfunction glitch + lockout, then executes ForceKill + Kill (FLATLINED).
  // previewOnly = true clears effects cleanly at 5.0s instead of killing V.
  public func ExecuteDevilElevatorTrapSequence(previewOnly: Bool) -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
    if !IsDefined(player) || !IsDefined(ses) {
      return;
    }

    let pid: EntityID = player.GetEntityID();
    ses.ApplyStatusEffect(pid, t"BaseStatusEffect.JohnnySicknessHeavy");
    ses.ApplyStatusEffect(pid, t"BaseStatusEffect.EmpCyberwareTurnedOff");
    ses.ApplyStatusEffect(pid, t"GameplayRestriction.NoWeapons");
    ses.ApplyStatusEffect(pid, t"GameplayRestriction.NoMovement");
    GameObjectEffectHelper.StartEffectEvent(player, n"hacking_glitch_heavy");

    let banner: String = this.ResolveLocalizedOrFallback(
      n"Edgerunners2076_HUD_EmbersTrap",
      "ARASAKA NEURAL OVERRIDE — CYBERWARE MALFUNCTION DETECTED"
    );
    this.ShowWarningBanner(banner, 5.0, SimpleMessageType.Negative, true);

    this.m_devilTrapPreviewOnly = previewOnly;
    this.CancelDevilFlatlineTimer();
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
    if IsDefined(ds) {
      this.m_devilFlatlineDelayID = ds.DelayCallback(
        EdgerunnersDevilFlatlineCallback.Create(this),
        5.0,
        false
      );
    }
    this.DebugLog(s"Arasaka elevator neural-override glitch started (5.0s -> flatline, previewOnly=\(previewOnly)).");
  }

  public func OnDevilTrapTimerExpired() -> Void {
    this.m_devilFlatlineDelayID = GetInvalidDelayID();
    if this.m_devilTrapPreviewOnly {
      this.ClearDevilElevatorTrapEffects();
      return;
    }
    this.FinalizeDevilTrapFlatline();
  }

  private func FinalizeDevilTrapFlatline() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    if !IsDefined(player) {
      return;
    }

    GameObjectEffectHelper.StopEffectEvent(player, n"hacking_glitch_heavy");
    this.ExecutePlayerFlatlineNow(player);

    // Schedule a 0.25s retry fallback in case a transient guard (e.g. TeleportGuard) overlapped.
    this.CancelDevilFlatlineRetryTimer();
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
    if IsDefined(ds) {
      this.m_devilFlatlineRetryDelayID = ds.DelayCallback(
        EdgerunnersDevilFlatlineRetryCallback.Create(this),
        0.25,
        false
      );
    }
    this.DebugLog("Arasaka elevator neural-kill executed -> V FLATLINED.");
  }

  public func OnDevilFlatlineRetryTick() -> Void {
    this.m_devilFlatlineRetryDelayID = GetInvalidDelayID();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let playerPuppet: ref<PlayerPuppet> = player as PlayerPuppet;
    if IsDefined(playerPuppet) && !playerPuppet.IsDead() {
      this.ExecutePlayerFlatlineNow(player);
      this.DebugLog("Arasaka elevator neural-kill 0.25s retry executed.");
    }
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

  public func ClearDevilElevatorTrapEffects() -> Void {
    this.CancelDevilFlatlineTimer();
    this.RemoveEmbersTrapStatusEffects();
    this.DebugLog("Cleared Arasaka elevator trap effects.");
  }

  private func RemoveEmbersTrapStatusEffects() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
    if !IsDefined(player) {
      return;
    }

    GameObjectEffectHelper.StopEffectEvent(player, n"hacking_glitch_heavy");
    let pid: EntityID = player.GetEntityID();
    if IsDefined(ses) {
      ses.RemoveStatusEffect(pid, t"BaseStatusEffect.JohnnySicknessHeavy");
      ses.RemoveStatusEffect(pid, t"BaseStatusEffect.EmpCyberwareTurnedOff");
      ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoWeapons");
      ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoMovement");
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
      "ALLY DOWN — BLEED-OUT WINDOW"
    );
    this.ShowWarningBanner(s"\(prefix): \(allyName) (\(secondsLeft)s)", 1.5, SimpleMessageType.Negative, true);
  }

  public func ShowAllyRescuedBanner(allyName: String) -> Void {
    let prefix: String = this.ResolveLocalizedOrFallback(
      n"Edgerunners2076_HUD_AllyRescued",
      "ALLY STABILIZED"
    );
    this.ShowOnscreenMessage(s"\(prefix): \(allyName)", 3.5);
  }

  public func ShowAllyKiaBanner(allyName: String, locksStar: Bool) -> Void {
    let baseText: String = this.ResolveLocalizedOrFallback(
      n"Edgerunners2076_HUD_AllyKia",
      "ALLY KIA"
    );
    if locksStar {
      this.ShowWarningBanner(s"\(baseText): \(allyName) — THE STAR ENDING LOCKED OUT", 5.5, SimpleMessageType.Negative, true);
    } else {
      this.ShowWarningBanner(s"\(baseText): \(allyName)", 4.5, SimpleMessageType.Negative, true);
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
    this.ShowOnscreenMessage(s"[\(sender)] \(body)", 6.5);
  }

  public func ShowMysteriousStrangerUnlockedPopup() -> Void {
    this.ShowCustomQuestPopup("MYSTERIOUS STRANGER UNLOCKED", "Kiwi's Tracking Shard synced — backup unlocked.", "EDGERUNNERS 2076", true);
    this.ShowWarningBanner("MYSTERIOUS STRANGER UNLOCKED", 5.5, SimpleMessageType.Relic, true);
  }

  public func StartSpikedBdKnockoutEffects() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
    if !IsDefined(player) || !IsDefined(ses) {
      return;
    }
    let pid: EntityID = player.GetEntityID();
    ses.ApplyStatusEffect(pid, t"BaseStatusEffect.JohnnySicknessHeavy");
    ses.ApplyStatusEffect(pid, t"GameplayRestriction.NoWeapons");
    ses.ApplyStatusEffect(pid, t"GameplayRestriction.NoMovement");
    GameObjectEffectHelper.StartEffectEvent(player, n"hacking_glitch_heavy");
    this.ShowWarningBanner("SPIKED BD NEURAL FEEDBACK — BLACKING OUT...", 2.5, SimpleMessageType.Negative, true);
  }

  public func ClearSpikedBdKnockoutEffects() -> Void {
    let gi: GameInstance = this.GetGameInstance();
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

  private func CancelDevilFlatlineTimer() -> Void {
    if this.m_devilFlatlineDelayID != GetInvalidDelayID() {
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
      if IsDefined(ds) {
        ds.CancelCallback(this.m_devilFlatlineDelayID);
      }
      this.m_devilFlatlineDelayID = GetInvalidDelayID();
    }
    this.CancelDevilFlatlineRetryTimer();
  }

  private func CancelDevilFlatlineRetryTimer() -> Void {
    if this.m_devilFlatlineRetryDelayID != GetInvalidDelayID() {
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
      if IsDefined(ds) {
        ds.CancelCallback(this.m_devilFlatlineRetryDelayID);
      }
      this.m_devilFlatlineRetryDelayID = GetInvalidDelayID();
    }
  }

  private const func DebugLog(msg: String) -> Void {
    if EdgerunnersConfig.EnableDebugLogging() {
      ScriptLog(s"[Edgerunners2076:Feedback] \(msg)");
    }
  }
}
