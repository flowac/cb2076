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
  private let m_faradayCreditsActive: Bool;
  private let m_faradayCreditsShown: Bool;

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
    this.m_faradayCreditsActive = false;
    this.m_faradayCreditsShown = false;

    let ps: ref<PlayerSystem> = GameInstance.GetPlayerSystem(this.GetGameInstance());
    if IsDefined(ps) {
      this.m_playerAttachedCallbackID = ps.RegisterPlayerPuppetAttachedCallback(this, n"OnPlayerPuppetAttached");
    }
  }

  public func OnDetach() -> Void {
    this.CancelRelicClearTimer();
    this.ClearFaradayTraceEffects();
    this.RemoveRelicSeizureStatusEffects();

    let ps: ref<PlayerSystem> = GameInstance.GetPlayerSystem(this.GetGameInstance());
    if IsDefined(ps) && this.m_playerAttachedCallbackID != 0u {
      ps.UnregisterPlayerPuppetAttachedCallback(this.m_playerAttachedCallbackID);
    }
    this.m_playerAttachedCallbackID = 0u;
  }

  public func OnRestored(saveVersion: Int32, gameVersion: Int32) -> Void {
    this.CancelRelicClearTimer();
    this.ClearFaradayTraceEffects();
    this.SanitizePlayerRestrictionsOnLoad();
  }

  public func OnPlayerPuppetAttached(playerPuppet: ref<GameObject>) -> Void {
    this.CancelFaradayEndingTimer();
    this.CancelFaradayUnlockPulseTimer();
    this.CancelFaradaySafetyWatchdogTimer();
    this.m_faradaySuicideEndingPending = false;
    this.m_faradayCreditsActive = false;
    this.m_faradayCreditsShown = false;
    this.SanitizePlayerRestrictionsOnLoad();
  }

  // Ensures V is never soft-locked with movement/weapon/glitch/ForceKill restrictions across reloads.
  private func SanitizePlayerRestrictionsOnLoad() -> Void {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGameInstance());
    if IsDefined(qs) && qs.GetFact(EdgerunnersFacts.RelicSeizureActive()) == 0 {
      this.RemoveRelicSeizureStatusEffects();
    }
    if !this.m_faradayTraceActive {
      this.RemoveFaradayTraceStatusEffects();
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

  private func ApplyBurnoutAndFlatlineNow(player: ref<GameObject>) -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let pid: EntityID = player.GetEntityID();
    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
    if IsDefined(ses) {
      ses.ApplyStatusEffect(pid, t"GameplayRestriction.NoWeapons");
      ses.ApplyStatusEffect(pid, t"GameplayRestriction.NoMovement");
      ses.ApplyStatusEffect(pid, t"BaseStatusEffect.BrainMeltQuestForceKill");
    }

    this.ExecutePlayerFlatlineNow(player);

    // Wait 2.0s after Synapse Burnout flatline before launching the N54 TV News end screen,
    // while keeping a 0.25s flatline retry fallback active.
    this.CancelFaradayEndingTimer();
    this.CancelFaradayUnlockPulseTimer();
    this.CancelFlatlineRetryTimer();
    this.CancelFaradaySafetyWatchdogTimer();
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
    if IsDefined(ds) {
      this.m_flatlineRetryDelayID = ds.DelayCallback(
        EdgerunnersFlatlineRetryCallback.Create(this),
        0.25,
        false
      );
      this.m_faradayEndingDelayID = ds.DelayCallback(
        EdgerunnersFaradayEndingDelayCallback.Create(this),
        2.0,
        false
      );
    }
    FTLog("[Edgerunners2076:Feedback] ApplyBurnoutAndFlatlineNow: V flatlined at 3.0s; FinalBoards ending scheduled in +2.0s.");
  }

  public func OnFaradayEndingDelayTick() -> Void {
    this.m_faradayEndingDelayID = GetInvalidDelayID();
    if !this.m_faradaySuicideEndingPending {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    this.TriggerFaradaySuicideEndingNow(player);

    // Schedule a 0.15s unlock pulse (countering deferred PlayerPuppet.OnDeath BlockAllMenu)
    // and a 2.0s fail-safe watchdog to vanilla DeathMenu.
    this.CancelFaradayUnlockPulseTimer();
    this.CancelFaradaySafetyWatchdogTimer();
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
    if IsDefined(ds) {
      this.m_faradayUnlockPulseDelayID = ds.DelayCallback(
        EdgerunnersFaradayUnlockPulseCallback.Create(this),
        0.15,
        false
      );
      this.m_faradaySafetyWatchdogDelayID = ds.DelayCallback(
        EdgerunnersFaradayEndingWatchdogCallback.Create(this),
        2.0,
        false
      );
    }
  }

  private func TriggerFaradaySuicideEndingNow(player: ref<GameObject>) -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
    if IsDefined(ses) && IsDefined(player) {
      ses.RemoveStatusEffect(player.GetEntityID(), t"GameplayRestriction.BlockAllMenu");
    }
    let ts: ref<TimeSystem> = GameInstance.GetTimeSystem(gi);
    if IsDefined(ts) {
      ts.UnsetTimeDilation(n"radial");
      ts.UnsetTimeDilation(n"hubMenu");
    }

    this.m_faradayCreditsActive = true;
    this.m_faradayCreditsShown = false;

    let uiSys: ref<UISystem> = GameInstance.GetUISystem(gi);
    if IsDefined(uiSys) {
      let unlockEvt: ref<inkMenuInstance_SpawnAddressedEvent> = new inkMenuInstance_SpawnAddressedEvent();
      unlockEvt.Init(n"MenuScenario_Idle", n"OnUnlockAll");
      uiSys.QueueEvent(unlockEvt);

      let creditsData: ref<CreditsData> = new CreditsData();
      creditsData.isFinalBoards = false;
      creditsData.showRewardPrompt = false;
      let showEvt: ref<inkMenuInstance_SpawnEvent> = new inkMenuInstance_SpawnEvent();
      showEvt.Init(n"OnShowFaradaySuicideEnding", creditsData);
      uiSys.QueueEvent(showEvt);
    }
    FTLog("[Edgerunners2076:Feedback] TriggerFaradaySuicideEndingNow: removed BlockAllMenu and queued OnUnlockAll + OnShowFaradaySuicideEnding.");
  }

  public func OnFaradayUnlockPulseTick() -> Void {
    this.m_faradayUnlockPulseDelayID = GetInvalidDelayID();
    if !this.m_faradayCreditsActive && !this.m_faradaySuicideEndingPending {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
    if IsDefined(ses) && IsDefined(player) {
      ses.RemoveStatusEffect(player.GetEntityID(), t"GameplayRestriction.BlockAllMenu");
    }
    let uiSys: ref<UISystem> = GameInstance.GetUISystem(gi);
    if IsDefined(uiSys) {
      let unlockEvt: ref<inkMenuInstance_SpawnAddressedEvent> = new inkMenuInstance_SpawnAddressedEvent();
      unlockEvt.Init(n"MenuScenario_Idle", n"OnUnlockAll");
      uiSys.QueueEvent(unlockEvt);

      if !this.m_faradayCreditsShown {
        let creditsData: ref<CreditsData> = new CreditsData();
        creditsData.isFinalBoards = false;
        creditsData.showRewardPrompt = false;
        let showEvt: ref<inkMenuInstance_SpawnEvent> = new inkMenuInstance_SpawnEvent();
        showEvt.Init(n"OnShowFaradaySuicideEnding", creditsData);
        uiSys.QueueEvent(showEvt);
      }
    }
    FTLog(s"[Edgerunners2076:Feedback] OnFaradayUnlockPulseTick: unlocked menus (creditsShown=\(this.m_faradayCreditsShown)).");
  }

  public func OnFaradayEndingWatchdogTick() -> Void {
    this.m_faradaySafetyWatchdogDelayID = GetInvalidDelayID();
    if this.m_faradayCreditsShown || (!this.m_faradayCreditsActive && !this.m_faradaySuicideEndingPending) {
      return;
    }
    FTLog("[Edgerunners2076:Feedback] WARNING: FinalBoards did not appear within 2.0s; falling back to vanilla DeathMenu.");
    this.m_faradaySuicideEndingPending = false;
    this.m_faradayCreditsActive = false;
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
    if IsDefined(ses) && IsDefined(player) {
      ses.RemoveStatusEffect(player.GetEntityID(), t"GameplayRestriction.BlockAllMenu");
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

  public func MarkFaradayCreditsShown() -> Void {
    this.m_faradayCreditsShown = true;
    this.m_faradaySuicideEndingPending = false;
    this.CancelFaradaySafetyWatchdogTimer();
  }

  public func ClearFaradayCreditsState() -> Void {
    this.m_faradaySuicideEndingPending = false;
    this.m_faradayCreditsActive = false;
    this.m_faradayCreditsShown = false;
    this.CancelFaradayEndingTimer();
    this.CancelFaradayUnlockPulseTimer();
    this.CancelFaradaySafetyWatchdogTimer();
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

  public func ClearFaradayTraceEffects() -> Void {
    this.m_faradayTraceActive = false;
    this.m_faradayTraceStartTime = 0.0;
    this.m_faradayTraceElapsed = 0.0;
    this.m_faradaySuicideEndingPending = false;
    this.m_faradayCreditsActive = false;
    this.m_faradayCreditsShown = false;
    this.CancelFaradayTraceTimer();
    this.CancelPostUnmountFlatlineTimer();
    this.CancelFlatlineRetryTimer();
    this.CancelFaradayEndingTimer();
    this.CancelFaradayUnlockPulseTimer();
    this.CancelFaradaySafetyWatchdogTimer();
    let gi: GameInstance = this.GetGameInstance();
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

    GameObjectEffectHelper.StopEffectEvent(player, n"hacking_glitch_low");
    GameObjectEffectHelper.StopEffectEvent(player, n"hacks_brain_bolt");
    GameObjectEffectHelper.StopEffectEvent(player, n"hacks_brain_bolt_kill");
    let pid: EntityID = player.GetEntityID();
    if IsDefined(ses) {
      ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoPhone");
      ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoWeapons");
      ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoMovement");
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
    let pid: EntityID = player.GetEntityID();
    ses.ApplyStatusEffect(pid, t"BaseStatusEffect.JohnnySicknessHeavy");
    ses.ApplyStatusEffect(pid, t"GameplayRestriction.NoWeapons");
    ses.ApplyStatusEffect(pid, t"GameplayRestriction.NoMovement");
    GameObjectEffectHelper.StartEffectEvent(player, n"hacking_glitch_heavy");
    this.ShowWarningBanner("Spiked braindance — neural feedback spiking...", 2.5, SimpleMessageType.Negative, true);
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
      let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(player.GetGame());
      if IsDefined(fb) && (fb.IsFaradaySuicideEndingPending() || fb.IsFaradayCreditsActive()) {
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
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(player.GetGame());
    if IsDefined(fb) && (fb.IsFaradaySuicideEndingPending() || fb.IsFaradayCreditsActive()) {
      return true;
    }
  }
  return wrappedMethod(evt);
}

@addMethod(MenuScenario_Idle)
protected cb func OnShowFaradaySuicideEnding(userData: ref<IScriptable>) -> Bool {
  FTLog("[Edgerunners2076:Feedback] MenuScenario_Idle.OnShowFaradaySuicideEnding -> MenuScenario_FinalBoards.");
  this.SwitchToScenario(n"MenuScenario_FinalBoards", userData);
  return true;
}

@addMethod(MenuScenario_BaseMenu)
protected cb func OnShowFaradaySuicideEnding(userData: ref<IScriptable>) -> Bool {
  FTLog("[Edgerunners2076:Feedback] MenuScenario_BaseMenu.OnShowFaradaySuicideEnding -> CloseMenu + MenuScenario_FinalBoards.");
  this.CloseMenu();
  this.SwitchToScenario(n"MenuScenario_FinalBoards", userData);
  return true;
}

@addMethod(CreditsGameController)
private func ApplyFaradaySuicideVideoOverride() -> Void {
  this.isInFinalBoardsMode = false;
  this.isPreVideoFinished = true;
  inkWidgetRef.SetVisible(this.m_sceneTexture, false);
  inkVideoRef.Stop(this.m_backgroundVideo);
  inkWidgetRef.SetVisible(this.m_backgroundVideo, false);
  inkVideoRef.Stop(this.m_musicVideoEp1);
  inkWidgetRef.SetVisible(this.m_musicVideoEp1, false);
  inkWidgetRef.SetVisible(this.m_creditsAnimEp1, false);
  inkWidgetRef.SetVisible(this.m_binkVideo, true);
  inkWidgetRef.SetTranslation(this.m_binkVideo, 0.0, 0.0);
  let containerSize: Vector2 = inkWidgetRef.GetSize(this.m_videoContainer);
  if containerSize.X > 0.0 {
    inkWidgetRef.SetSize(this.m_binkVideo, containerSize.X, containerSize.X / (16.0 / 9.0));
  }
  inkVideoRef.SetVideoPath(this.m_binkVideo, r"base\\movies\\tv\\n54_news\\tv_n54_news_01.bk2");
  inkVideoRef.SetLoop(this.m_binkVideo, true);
  if !inkVideoRef.IsPlayingVideo(this.m_binkVideo) {
    inkVideoRef.Play(this.m_binkVideo);
  }
  inkWidgetRef.SetVisible(this.exitTooltipContainer, true);
}

@wrapMethod(CreditsGameController)
protected cb func OnSetUserData(data: ref<IScriptable>) -> Bool {
  let res: Bool = wrappedMethod(data);
  let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(GetGameInstance());
  if IsDefined(fb) && fb.IsFaradayCreditsActive() {
    fb.MarkFaradayCreditsShown();
    this.ApplyFaradaySuicideVideoOverride();
    FTLog("[Edgerunners2076:Feedback] CreditsGameController.OnSetUserData: playing tv_n54_news_01.bk2 fullscreen.");
  }
  return res;
}

@wrapMethod(CreditsGameController)
private func PlayCredits() -> Void {
  wrappedMethod();
  let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(GetGameInstance());
  if IsDefined(fb) && fb.IsFaradayCreditsActive() {
    fb.MarkFaradayCreditsShown();
    this.ApplyFaradaySuicideVideoOverride();
    FTLog("[Edgerunners2076:Feedback] CreditsGameController.PlayCredits: enforced fullscreen tv_n54_news_01.bk2 layout.");
  }
}

@wrapMethod(MenuScenario_FinalBoards)
protected cb func OnCloseFinalBoardsRequest() -> Bool {
  let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(GetGameInstance());
  if IsDefined(fb) && fb.IsFaradayCreditsActive() {
    fb.ClearFaradayCreditsState();
    FTLog("[Edgerunners2076:Feedback] MenuScenario_FinalBoards.OnCloseFinalBoardsRequest -> MenuScenario_DeathMenu.");
    this.CloseMenu();
    this.SwitchToScenario(n"MenuScenario_DeathMenu");
    return true;
  }
  return wrappedMethod();
}

@wrapMethod(MenuScenario_FinalBoards)
protected cb func OnBack() -> Bool {
  let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(GetGameInstance());
  if IsDefined(fb) && fb.IsFaradayCreditsActive() {
    fb.ClearFaradayCreditsState();
    FTLog("[Edgerunners2076:Feedback] MenuScenario_FinalBoards.OnBack -> MenuScenario_DeathMenu.");
    this.CloseMenu();
    this.SwitchToScenario(n"MenuScenario_DeathMenu");
    return true;
  }
  return wrappedMethod();
}
