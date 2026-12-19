module Edgerunners2076

// =============================================================================
// Encounter Monitor Request & Tracking Classes (Zero Persistent Fields)
// =============================================================================

public enum EdgerunnersPendingLaunchKind {
  None = 0,
  BadlandsGauntlet = 1,
  CorpoPlaza = 2
}

public class EdgerunnersEncounterTickCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersEncounterSystem>;

  public static func Create(system: ref<EdgerunnersEncounterSystem>) -> ref<EdgerunnersEncounterTickCallback> {
    let cb: ref<EdgerunnersEncounterTickCallback> = new EdgerunnersEncounterTickCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnEncounterMonitorTick();
    }
  }
}

public class EdgerunnersLaunchPollCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersEncounterSystem>;

  public static func Create(system: ref<EdgerunnersEncounterSystem>) -> ref<EdgerunnersLaunchPollCallback> {
    let cb: ref<EdgerunnersLaunchPollCallback> = new EdgerunnersLaunchPollCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnPendingLaunchPollTick();
    }
  }
}

public class EdgerunnersSpikedBdKnockoutCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersEncounterSystem>;
  private let m_step: Int32;

  public static func Create(system: ref<EdgerunnersEncounterSystem>, step: Int32) -> ref<EdgerunnersSpikedBdKnockoutCallback> {
    let cb: ref<EdgerunnersSpikedBdKnockoutCallback> = new EdgerunnersSpikedBdKnockoutCallback();
    cb.m_system = system;
    cb.m_step = step;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnSpikedBdKnockoutStep(this.m_step);
    }
  }
}

public class EdgerunnersKiwiSosSmsCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersEncounterSystem>;

  public static func Create(system: ref<EdgerunnersEncounterSystem>) -> ref<EdgerunnersKiwiSosSmsCallback> {
    let cb: ref<EdgerunnersKiwiSosSmsCallback> = new EdgerunnersKiwiSosSmsCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnKiwiSosSmsTick();
    }
  }
}

public class EdgerunnersFalcoLooseEndsSmsCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersEncounterSystem>;

  public static func Create(system: ref<EdgerunnersEncounterSystem>) -> ref<EdgerunnersFalcoLooseEndsSmsCallback> {
    let cb: ref<EdgerunnersFalcoLooseEndsSmsCallback> = new EdgerunnersFalcoLooseEndsSmsCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnFalcoLooseEndsSmsTick();
    }
  }
}

public class EdgerunnersWaveEnemy {
  public let entityID: EntityID;
  public let puppet: wref<NPCPuppet>;
}

public class EdgerunnersPendingWaveSpawn {
  public let requestID: Uint32;
  public let targetPos: Vector4;
  public let targetRot: EulerAngles;
  public let hasTargetTransform: Bool;
}

// =============================================================================
// Phase 3 Live Playable Encounters, Room 102 Stash, 5.0 km Mappin & Faraday SMS
// =============================================================================

public class EdgerunnersEncounterSystem extends ScriptableSystem {

  private let m_playerAttachedCallbackID: Uint32;
  private let m_monitorDelayID: DelayID;
  private let m_monitorRunning: Bool;

  // Active Badlands 3-wave raid state (0=idle, 1=4 Arasaka, 2=6 Arasaka, 3=4 MaxTac + 4 NetWatch, 4=Extraction).
  private let m_badlandsWave: Int32;
  private let m_badlandsNeedsRespawn: Bool;
  private let m_badlandsLaunchSimTime: Float;
  private let m_pendingWaveRequests: array<ref<EdgerunnersPendingWaveSpawn>>;
  private let m_waveEnemies: array<ref<EdgerunnersWaveEnemy>>;

  // Badlands unmarked container & exit vehicle zone anchors.
  private let m_hasContainerPos: Bool;
  private let m_containerPos: Vector4;
  private let m_hasExitPos: Bool;
  private let m_exitZonePos: Vector4;
  private let m_kiroshiDetected: Bool;
  private let m_kiroshiNotified: Bool;
  private let m_trackedLootItemID: ItemID;
  private let m_baselineLootQty: Int32;
  private let m_hasTrackedLoot: Bool;

  // World mappins (Exit Vehicle, Optional Prototype Immunoblocker,
  // 5.0 km Badlands Ghost Ping, Pulsing Triage Pins & Zero-CET Act Progression Waypoint).
  private let m_hasExitMappin: Bool;
  private let m_exitMappinID: NewMappinID;
  private let m_hasOptionalLootMappin: Bool;
  private let m_optionalLootMappinID: NewMappinID;
  private let m_hasGhostPingMappin: Bool;
  private let m_ghostPingMappinID: NewMappinID;
  private let m_hasActWaypointMappin: Bool;
  private let m_actWaypointMappinID: NewMappinID;
  private let m_actWaypointKind: Int32;
  private let m_afterlifeKiwiSpawned: Bool;
  private let m_hasAfterlifeKiwiMappin: Bool;
  private let m_afterlifeKiwiMappinID: NewMappinID;
  private let m_afterlifeKiwiPromptIs15Int: Bool;
  private let m_activeDialogHubID: Int32;
  private let m_activeDialogHubs: DialogChoiceHubs;
  private let m_dialogChoiceCount: Int32;
  private let m_dialogSelectedIndex: Int32;
  private let m_dialogInputRegistered: Bool;
  private let m_spikedBdKnockoutActive: Bool;
  private let m_spikedBdKnockoutDelayID: DelayID;
  private let m_kiwiSosSmsDelayID: DelayID;
  private let m_falcoLooseEndsSmsDelayID: DelayID;
  private let m_embersTrapTriggered: Bool;
  private let m_gasStationAmbushSpawned: Bool;
  private let m_gasStationAmbushActive: Bool;
  private let m_gasStationWraithsSpawned: Int32;
  private let m_hasGasStationKiwiMappin: Bool;
  private let m_gasStationKiwiMappinID: NewMappinID;
  private let m_missionLocked: Bool;
  private let m_lastHudTrackerSig: String;

  // Corpo Plaza encounter tracking, Limiter Override buff handles & periodic combat refresh.
  private let m_corpoPlazaActive: Bool;
  private let m_smasherSeenInPlaza: Bool;
  private let m_corpoPlazaNeedsRespawn: Bool;
  private let m_corpoPlazaCenter: Vector4;
  private let m_engageRefreshTicks: Int32;
  private let m_overridePlayerMods: array<ref<gameStatModifierData>>;
  private let m_overrideDavidMods: array<ref<gameStatModifierData>>;
  private let m_overrideDavidEntityID: EntityID;
  private let m_overrideBuffActive: Bool;
  private let m_davidStabilizeAttempted: Bool;

  // Streaming-safe pending-launch poll state (transient only; never persistent).
  private let m_pendingLaunchKind: EdgerunnersPendingLaunchKind;
  private let m_pendingLaunchDelayID: DelayID;
  private let m_pendingLaunchAttemptsLeft: Int32;
  private let m_pendingLaunchSettleTicks: Int32;

  // Pre-Afterlife Northside Construction Site NCPD Scanner Hustle state (transient only).
  private let m_hasConstructionNcpdMappin: Bool;
  private let m_constructionNcpdMappinID: NewMappinID;
  private let m_constructionSiteSpawned: Bool;
  private let m_rebeccaAggroed: Bool;
  private let m_crewEscalated: Bool;
  private let m_davidHostile: Bool;
  private let m_lucyHostile: Bool;
  private let m_lucyNextHackTime: Float;
  private let m_lucyHackIndex: Int32;
  private let m_davidSandyActive: Bool;
  private let m_davidSandyNextToggleTime: Float;
  private let m_constructionWeaponThreatTicks: Int32;
  private let m_constructionCombatRefreshTicks: Int32;
  private let m_pendingCorpseRequests: array<Uint32>;
  private let m_constructionCorpses: array<EntityID>;

  // Pre-Afterlife Arroyo West Maine Cyberpsycho Sighting state (transient only).
  private let m_hasMainePsychoMappin: Bool;
  private let m_mainePsychoMappinID: NewMappinID;
  private let m_mainePsychoSpawned: Bool;
  private let m_maineDorioShardDropped: Bool;
  private let m_maineFaultShardDropped: Bool;
  private let m_pendingMaineCorpseRequests: array<ref<EdgerunnersPendingWaveSpawn>>;
  private let m_maineCorpses: array<EntityID>;
  private let m_pendingMaineMaxTacRequests: array<ref<EdgerunnersPendingWaveSpawn>>;
  private let m_maineMaxTac: array<ref<EdgerunnersWaveEnemy>>;
  private let m_maineCombatRefreshTicks: Int32;
  private let m_maineMaxTacProvoked: Bool;
  private let m_maineMaxTacStoodDown: Bool;

  // Pre-Afterlife All Foods Rebecca Fake Cyberpsycho Sighting state (transient only).
  private let m_hasRebeccaAllFoodsMappin: Bool;
  private let m_rebeccaAllFoodsMappinID: NewMappinID;
  private let m_rebeccaAllFoodsSpawned: Bool;
  private let m_rebeccaAllFoodsCombatPresetSet: Bool;
  private let m_allFoodsRebeccaHitByPlayer: Bool;
  private let m_allFoodsRebeccaHostile: Bool;
  private let m_allFoodsRebeccaAlertElapsed: Float;
  private let m_allFoodsCombatRefreshTicks: Int32;
  private let m_allFoodsRebeccaRefreshTicks: Int32;
  private let m_pendingAllFoodsCorpseRequests: array<ref<EdgerunnersPendingWaveSpawn>>;
  private let m_allFoodsCorpses: array<EntityID>;
  private let m_pendingAllFoodsMaelstromRequests: array<ref<EdgerunnersPendingWaveSpawn>>;
  private let m_allFoodsMaelstrom: array<ref<EdgerunnersWaveEnemy>>;

  // Pre-Afterlife Quadra Type-66 Revenge Ambush state (replaces Construction Site when Rebecca died; transient only).
  // 0=Idle, 1=Spawning, 2=Chasing, 3=Dismounting, 4=OnFoot, 5=Disengaging
  private let m_revengeState: Int32;
  private let m_revengeVehicleRequestID: Uint32;
  private let m_revengeSpawnRequestTime: Float;
  private let m_revengeVehicle: wref<VehicleObject>;
  private let m_revengeVehicleID: EntityID;
  private let m_revengeLucy: wref<NPCPuppet>;
  private let m_revengeDavid: wref<NPCPuppet>;
  private let m_revengeLucyID: EntityID;
  private let m_revengeDavidID: EntityID;
  private let m_revengeAmbushStartTime: Float;
  private let m_revengeDismountStartTime: Float;
  private let m_revengeDisengageStartTime: Float;
  private let m_revengeStallElapsed: Float;
  private let m_revengeNextHackTime: Float;
  private let m_revengeCombatRefreshTicks: Int32;
  private let m_revengeWindowOpened: Bool;
  private let m_revengeHardUnmountDone: Bool;
  private let m_hasRevengeNcpdMappin: Bool;
  private let m_revengeNcpdMappinID: NewMappinID;
  private let m_revengeRetryBackoffUntil: Float;
  private let m_revengePssArmedByMod: Bool;
  private let m_revengePssArmTime: Float;
  private let m_revengeConsecutiveFailures: Int32;
  private let m_revengeChaseEngaged: Bool;
  private let m_revengeChaseEngageTime: Float;
  private let m_revengeLastGateLogTime: Float;

  public static func GetSystemName() -> CName {
    return n"Edgerunners2076.EdgerunnersEncounterSystem";
  }

  public static func GetInstance(gi: GameInstance) -> ref<EdgerunnersEncounterSystem> {
    if !GameInstance.IsValid(gi) {
      return null;
    }
    return GameInstance.GetScriptableSystemsContainer(gi).Get(EdgerunnersEncounterSystem.GetSystemName()) as EdgerunnersEncounterSystem;
  }

  public func OnAttach() -> Void {
    this.m_monitorDelayID = GetInvalidDelayID();
    this.m_monitorRunning = false;
    this.m_badlandsWave = 0;
    this.m_badlandsNeedsRespawn = false;
    this.m_badlandsLaunchSimTime = -999.0;
    this.m_hasContainerPos = false;
    this.m_hasExitPos = false;
    this.m_hasExitMappin = false;
    this.m_hasOptionalLootMappin = false;
    this.m_hasGhostPingMappin = false;
    this.m_hasActWaypointMappin = false;
    this.m_actWaypointKind = 0;
    this.m_afterlifeKiwiSpawned = false;
    this.m_hasAfterlifeKiwiMappin = false;
    this.m_afterlifeKiwiPromptIs15Int = false;
    let emptyDialogHubs: DialogChoiceHubs;
    this.m_activeDialogHubID = 0;
    this.m_activeDialogHubs = emptyDialogHubs;
    this.m_dialogChoiceCount = 0;
    this.m_dialogSelectedIndex = 0;
    this.m_dialogInputRegistered = false;
    this.m_spikedBdKnockoutActive = false;
    this.m_spikedBdKnockoutDelayID = GetInvalidDelayID();
    this.m_kiwiSosSmsDelayID = GetInvalidDelayID();
    this.m_falcoLooseEndsSmsDelayID = GetInvalidDelayID();
    this.m_embersTrapTriggered = false;
    this.m_gasStationAmbushSpawned = false;
    this.m_gasStationAmbushActive = false;
    this.m_gasStationWraithsSpawned = 0;
    this.m_hasGasStationKiwiMappin = false;
    this.m_missionLocked = false;
    this.m_lastHudTrackerSig = "";
    this.m_corpoPlazaActive = false;
    this.m_smasherSeenInPlaza = false;
    this.m_corpoPlazaNeedsRespawn = false;
    this.m_engageRefreshTicks = 0;
    this.m_overrideBuffActive = false;
    this.m_davidStabilizeAttempted = false;
    this.m_hasTrackedLoot = false;
    this.m_pendingLaunchKind = EdgerunnersPendingLaunchKind.None;
    this.m_pendingLaunchDelayID = GetInvalidDelayID();
    this.m_pendingLaunchAttemptsLeft = 0;
    this.m_pendingLaunchSettleTicks = 0;
    this.m_hasConstructionNcpdMappin = false;
    this.m_constructionSiteSpawned = false;
    this.m_rebeccaAggroed = false;
    this.m_crewEscalated = false;
    this.m_davidHostile = false;
    this.m_lucyHostile = false;
    this.m_lucyNextHackTime = 0.0;
    this.m_lucyHackIndex = 0;
    this.m_davidSandyActive = false;
    this.m_davidSandyNextToggleTime = 0.0;
    this.m_constructionWeaponThreatTicks = 0;
    this.m_constructionCombatRefreshTicks = 0;
    this.m_hasMainePsychoMappin = false;
    this.m_mainePsychoSpawned = false;
    this.m_maineDorioShardDropped = false;
    this.m_maineFaultShardDropped = false;
    this.m_maineCombatRefreshTicks = 0;
    this.m_maineMaxTacProvoked = false;
    this.m_maineMaxTacStoodDown = false;
    this.m_hasRebeccaAllFoodsMappin = false;
    this.m_rebeccaAllFoodsSpawned = false;
    this.m_rebeccaAllFoodsCombatPresetSet = false;
    this.m_allFoodsRebeccaHitByPlayer = false;
    this.m_allFoodsRebeccaHostile = false;
    this.m_allFoodsRebeccaAlertElapsed = 0.0;
    this.m_allFoodsCombatRefreshTicks = 0;
    this.m_allFoodsRebeccaRefreshTicks = 0;
    this.m_revengeState = 0;
    this.m_revengeVehicleRequestID = 0u;
    this.m_revengeSpawnRequestTime = 0.0;
    this.m_revengeAmbushStartTime = 0.0;
    this.m_revengeDismountStartTime = 0.0;
    this.m_revengeDisengageStartTime = 0.0;
    this.m_revengeStallElapsed = 0.0;
    this.m_revengeNextHackTime = 0.0;
    this.m_revengeCombatRefreshTicks = 0;
    this.m_revengeWindowOpened = false;
    this.m_revengeHardUnmountDone = false;
    this.m_hasRevengeNcpdMappin = false;
    this.m_revengeRetryBackoffUntil = 0.0;
    this.m_revengePssArmedByMod = false;
    this.m_revengePssArmTime = 0.0;
    this.m_revengeConsecutiveFailures = 0;
    this.m_revengeChaseEngaged = false;
    this.m_revengeChaseEngageTime = 0.0;
    this.m_revengeLastGateLogTime = -999.0;

    let ps: ref<PlayerSystem> = GameInstance.GetPlayerSystem(this.GetGameInstance());
    if IsDefined(ps) {
      this.m_playerAttachedCallbackID = ps.RegisterPlayerPuppetAttachedCallback(this, n"OnPlayerPuppetAttached");
    }
  }

  public func OnDetach() -> Void {
    this.CleanupAllEncounters();
    let ps: ref<PlayerSystem> = GameInstance.GetPlayerSystem(this.GetGameInstance());
    if IsDefined(ps) && this.m_playerAttachedCallbackID != 0u {
      ps.UnregisterPlayerPuppetAttachedCallback(this.m_playerAttachedCallbackID);
    }
    this.m_playerAttachedCallbackID = 0u;
  }

  public func OnRestored(saveVersion: Int32, gameVersion: Int32) -> Void {
    this.ClearAfterlifeKiwiPrompt();
    this.ClearGasStationKiwiPrompt();
    this.ClearScrollableDialogHub(0);
    this.CancelSpikedBdKnockout();
    this.CancelKiwiSosSmsTimer();
    this.CancelFaradaySmsTimers();
    this.ResetEndgameTrapState();
    this.RemoveLimiterOverrideBuffs();
    this.ReleaseActiveMissionLock();
    this.CancelPendingLaunch();
    this.CancelMonitorTimer();
    this.DisarmRevengePreventionSpawnIfOwned();
    this.ClearAllTrackingWithoutDespawn();
    this.SyncWatchesFromFacts();
  }

  public func OnPlayerPuppetAttached(playerPuppet: ref<GameObject>) -> Void {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGameInstance());
    let extActive: Bool = IsDefined(qs) && qs.GetFact(EdgerunnersFacts.BadlandsExtractionActive()) == 1;
    if this.m_badlandsWave == 0 && !extActive && !this.m_corpoPlazaActive {
      this.ReleaseActiveMissionLock();
    }
    this.SyncWatchesFromFacts();
  }

  public func SyncWatchesFromFacts() -> Void {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGameInstance());
    if !IsDefined(qs) {
      return;
    }
    if qs.GetFact(EdgerunnersFacts.GhostPingActive()) == 1 && !this.m_hasGhostPingMappin {
      this.ActivateGhostPingMappin();
    }
    let plazaDone: Bool = qs.GetFact(EdgerunnersFacts.CorpoPlazaResolved()) == 1
      || qs.GetFact(EdgerunnersFacts.SmasherDefeated()) == 1;
    if !plazaDone && qs.GetFact(EdgerunnersFacts.KiwiGasStationActive()) == 1 && qs.GetFact(EdgerunnersFacts.KiwiDead()) == 0 && qs.GetFact(EdgerunnersFacts.KiwiSaved()) == 0 {
      if !this.m_hasGasStationKiwiMappin {
        this.RegisterGasStationDumpsterMappin();
      }
      this.EnsureMonitorRunning();
    }
    let directReaperAvail: Bool = this.IsDirectReaperAvailable(qs);
    if directReaperAvail && qs.GetFact(EdgerunnersFacts.NocturneDisabled()) == 0 {
      this.EnsureStormArasakaObjectiveActive();
    }
    if directReaperAvail || this.IsEmbersTrapActive(qs) || this.NeedsMikoshiMonitorActive(qs) {
      this.EnsureMonitorRunning();
    }
    this.RefreshWorldProgressionWatches();
  }

  // Arms seamless zero-CET world progression waypoints (Badlands -> Corpo Plaza -> Misty's Rooftop)
  // and keeps the 0.5s monitor running whenever an act waypoint is active.
  public func RefreshWorldProgressionWatches() -> Void {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGameInstance());
    if !IsDefined(qs) {
      return;
    }

    let desiredKind: Int32 = 0;
    let honeypot: Int32 = qs.GetFact(EdgerunnersFacts.HoneypotExposed());
    let kiwiFailed: Int32 = qs.GetFact(EdgerunnersFacts.KiwiBreachFailed());
    let gauntletCleared: Int32 = qs.GetFact(EdgerunnersFacts.BadlandsGauntletCleared());
    let extOutcome: Int32 = qs.GetFact(EdgerunnersFacts.ExtractionOutcome());
    let extActive: Int32 = qs.GetFact(EdgerunnersFacts.BadlandsExtractionActive());
    let questFailed: Int32 = qs.GetFact(EdgerunnersFacts.QuestFailed());
    let smasherAttempted: Int32 = qs.GetFact(EdgerunnersFacts.SmasherAttempted());
    let smasherDefeated: Int32 = qs.GetFact(EdgerunnersFacts.SmasherDefeated());
    let plazaResolved: Int32 = qs.GetFact(EdgerunnersFacts.CorpoPlazaResolved());
    let davidDead: Int32 = qs.GetFact(EdgerunnersFacts.DavidDead());

    if plazaResolved == 1 || smasherDefeated == 1 || (davidDead == 1 && smasherAttempted == 0) || questFailed == 1 {
      desiredKind = 0;
    } else if honeypot == 0 && kiwiFailed == 0 && davidDead == 0 && smasherAttempted == 0 && !this.IsPlayerInAfterlife() {
      desiredKind = 4;
    } else if honeypot == 1 && gauntletCleared == 0 && extOutcome == 0 && extActive == 0 && this.m_badlandsWave == 0 {
      desiredKind = 1;
    } else if (gauntletCleared == 1 || extOutcome == 1 || extOutcome == 2 || kiwiFailed == 1) && davidDead == 0 && smasherAttempted == 0 && smasherDefeated == 0 && !this.m_corpoPlazaActive {
      desiredKind = 2;
    }

    // Re-sync optional pins for Save Kiwi and Sunset Motel Room 101 Prototype Immunoblocker if still open.
    if plazaResolved == 0 && smasherDefeated == 0
      && qs.GetFact(EdgerunnersFacts.KiwiGasStationActive()) == 1
      && qs.GetFact(EdgerunnersFacts.KiwiSaved()) == 0
      && qs.GetFact(EdgerunnersFacts.KiwiDead()) == 0
      && !this.m_hasGasStationKiwiMappin {
      this.RegisterGasStationDumpsterMappin();
    }
    if EdgerunnersConfig.ShowTempImmunoblockerMarker()
      && gauntletCleared == 1
      && qs.GetFact(EdgerunnersFacts.OverridePickedUp()) == 0
      && smasherAttempted == 0
      && !this.m_hasOptionalLootMappin {
      this.m_containerPos = EdgerunnersConfig.BadlandsContainerPosition();
      this.m_hasContainerPos = true;
      this.RegisterOptionalLootMappin();
    }

    // Sync pre-Afterlife Arroyo West Maine Cyberpsycho Sighting pin & cleanup on eligibility exit.
    let maineEligible: Bool = this.IsMainePsychoEligible();
    if maineEligible {
      if !this.m_hasMainePsychoMappin {
        this.RegisterMainePsychoMappin();
      }
    } else {
      if this.m_hasMainePsychoMappin {
        this.UnregisterMainePsychoMappin();
      }
      if this.m_mainePsychoSpawned && qs.GetFact(EdgerunnersFacts.MainePsychoDone()) == 0 {
        this.CleanupMainePsychoEncounter();
      }
    }

    // Sync pre-Afterlife All Foods Rebecca Fake Cyberpsycho Sighting pin & cleanup on eligibility exit.
    let rebeccaEligible: Bool = this.IsRebeccaAllFoodsEligible();
    if rebeccaEligible {
      if qs.GetFact(EdgerunnersFacts.RebeccaPsychoFailed()) == 0 {
        if !this.m_hasRebeccaAllFoodsMappin {
          this.RegisterRebeccaAllFoodsMappin();
        }
      } else if this.m_hasRebeccaAllFoodsMappin {
        this.UnregisterRebeccaAllFoodsMappin();
      }
    } else {
      if this.m_hasRebeccaAllFoodsMappin {
        this.UnregisterRebeccaAllFoodsMappin();
      }
      if this.m_rebeccaAllFoodsSpawned && qs.GetFact(EdgerunnersFacts.RebeccaPsychoFailed()) == 0 {
        this.CleanupRebeccaAllFoodsEncounter();
      } else if qs.GetFact(EdgerunnersFacts.HoneypotExposed()) != 0 || qs.GetFact(EdgerunnersFacts.KiwiBreachFailed()) != 0 {
        this.CleanupRebeccaAllFoodsEncounter();
      }
    }

    // Sync pre-Afterlife Kabuki Construction Site NCPD Scanner pin & cleanup on eligibility exit.
    let csEligible: Bool = this.IsConstructionSiteEligible();
    if csEligible {
      if !this.m_hasConstructionNcpdMappin {
        this.RegisterConstructionSiteNcpdMappin();
      }
    } else {
      if this.m_hasConstructionNcpdMappin {
        this.UnregisterConstructionSiteNcpdMappin();
      }
      if this.m_constructionSiteSpawned && qs.GetFact(EdgerunnersFacts.ConstructionNcpdDone()) == 0 {
        this.CleanupConstructionSiteEncounter();
      }
    }

    // Sync pre-Afterlife Quadra Type-66 Revenge Ambush (replaces Construction Site when Rebecca died).
    let revengeEligible: Bool = this.IsRevengeAmbushEligible();
    let revengeCanContinue: Bool = this.CanActiveRevengeAmbushContinue();
    if !revengeCanContinue && !this.IsRevengeAmbushAftermathOnly() && this.m_revengeState != 0 {
      this.CleanupRevengeAmbushEncounter();
    }

    let directReaperAvail: Bool = this.IsDirectReaperAvailable(qs);
    if directReaperAvail && qs.GetFact(EdgerunnersFacts.NocturneDisabled()) == 0 {
      this.EnsureStormArasakaObjectiveActive();
    }

    if desiredKind == 0 {
      this.UnregisterActWaypointMappin();
      let kiwiGasMonitorNeeded: Bool = qs.GetFact(EdgerunnersFacts.KiwiGasStationActive()) == 1
        && qs.GetFact(EdgerunnersFacts.KiwiDead()) == 0
        && ((plazaResolved == 0 && smasherDefeated == 0 && qs.GetFact(EdgerunnersFacts.KiwiSaved()) == 0)
          || (qs.GetFact(EdgerunnersFacts.KiwiSaved()) == 1
            && qs.GetFact(EdgerunnersFacts.KiwiTrackerAccepted()) == 0
            && qs.GetFact(EdgerunnersFacts.KiwiTrackerDeclined()) == 0));
      let room101MonitorNeeded: Bool = gauntletCleared == 1
        && qs.GetFact(EdgerunnersFacts.OverridePickedUp()) == 0
        && smasherAttempted == 0;
      let endgameMonitorNeeded: Bool = directReaperAvail || this.IsEmbersTrapActive(qs);
      if (honeypot == 0 && kiwiFailed == 0 && davidDead == 0 && smasherAttempted == 0)
        || maineEligible
        || this.m_mainePsychoSpawned
        || rebeccaEligible
        || this.m_rebeccaAllFoodsSpawned
        || csEligible
        || this.m_constructionSiteSpawned
        || revengeEligible
        || this.IsRevengeAmbushActiveOrDisengaging()
        || kiwiGasMonitorNeeded
        || room101MonitorNeeded
        || endgameMonitorNeeded
        || this.m_badlandsNeedsRespawn {
        this.EnsureMonitorRunning();
      }
      this.SyncEdgerunnersJournalStage();
      this.SyncHudTrackerIfChanged();
      return;
    }

    if !this.m_hasActWaypointMappin || this.m_actWaypointKind != desiredKind {
      if desiredKind == 1 {
        this.RegisterActWaypointMappin(1, "Sunset Motel", EdgerunnersConfig.BadlandsSpawnPosition());
      } else if desiredKind == 2 {
        this.RegisterActWaypointMappin(2, "Corpo Plaza", EdgerunnersConfig.CorpoPlazaCenterPosition());
      } else if desiredKind == 4 {
        this.RegisterActWaypointMappin(4, "Afterlife", EdgerunnersConfig.AfterlifeFrontEntrancePosition());
      }
    }
    this.EnsureMonitorRunning();
    this.SyncEdgerunnersJournalStage();
    this.SyncHudTrackerIfChanged();
  }

  // ---------------------------------------------------------------------------
  // 1. Act 1 Split, Aldecaldo Deployment & Real 15 INT Kiwi BD Breach
  // ---------------------------------------------------------------------------

  public func ChooseAct1Solo() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if IsDefined(stateSys) {
      stateSys.SetAct1Path(EdgerunnersAct1Path.SmasherSoloFirst);
    }
    this.DisableNocturneOp55N1(true);
    this.ActivateEdgerunnersJournalQuest();
    this.SyncEdgerunnersJournalStage();
    this.SyncHudTrackerIfChanged();
    if IsDefined(fb) {
      fb.ShowOnscreenMessage("ACT 1 PATH: HUNT ADAM SMASHER SOLO", 3.5);
    }
  }

  public func ChooseAct1MaineCrew() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if IsDefined(stateSys) {
      stateSys.SetAct1Path(EdgerunnersAct1Path.MaineCrewDayOne);
    }
    this.DisableNocturneOp55N1(true);
    this.ActivateEdgerunnersJournalQuest();
    this.SyncEdgerunnersJournalStage();
    this.SyncHudTrackerIfChanged();
    if IsDefined(fb) {
      fb.ShowOnscreenMessage("ACT 1 PATH: RIDE WITH MAINE'S CREW FROM DAY 1", 3.5);
    }
  }

  public func SelectAldecaldoBadlandsOnly() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if IsDefined(stateSys) {
      stateSys.SetAldecaldoDeployment(EdgerunnersAldecaldoDeployment.BadlandsOnly);
    }
    if IsDefined(fb) {
      fb.ShowOnscreenMessage("ALDECALDOS: DEPLOYED FOR BADLANDS AMBUSH ONLY", 3.5);
    }
  }

  public func SelectAldecaldoBoth() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if IsDefined(stateSys) {
      stateSys.SetAldecaldoDeployment(EdgerunnersAldecaldoDeployment.BadlandsAndCorpoPlaza);
    }
    if IsDefined(fb) {
      fb.ShowOnscreenMessage("ALDECALDOS: DEPLOYED FOR BADLANDS + CORPO PLAZA", 3.5);
    }
  }

  // Adam Smasher's starting HP in Corpo Plaza: 100% baseline, -20% for each surviving David/Lucy/Rebecca
  // (40% all 3 alive, 60% 2 alive, 80% 1 alive, 100% all 3 dead).
  public const func ComputeSmasherStartingHealthPercent() -> Float {
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(this.GetGameInstance());
    let pct: Float = 100.0;
    if !IsDefined(stateSys) {
      return pct;
    }
    if !stateSys.IsDavidDead() {
      pct -= 20.0;
    }
    if !stateSys.IsLucyDead() {
      pct -= 20.0;
    }
    if !stateSys.IsRebeccaDead() {
      pct -= 20.0;
    }
    return ClampF(pct, 1.0, 100.0);
  }

  private const func GetPlayerEffectiveIntelligence() -> Int32 {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let ss: ref<StatsSystem> = GameInstance.GetStatsSystem(gi);
    if !IsDefined(player) || !IsDefined(ss) {
      return 0;
    }
    let statsID: StatsObjectID = Cast<StatsObjectID>(player.GetEntityID());
    let baseInt: Int32 = Cast<Int32>(ss.GetStatValue(statsID, gamedataStatType.Intelligence));
    let bonusInt: Int32 = Cast<Int32>(ss.GetStatValue(statsID, gamedataStatType.IntelligenceSkillcheckBonus));
    return Min(baseInt + bonusInt, 20);
  }

  // Reads V's real Intelligence + IntelligenceSkillcheckBonus via StatsSystem (>= 15).
  public func AttemptKiwiBDBreach() -> Bool {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if !IsDefined(player) || !IsDefined(stateSys) {
      return false;
    }

    let effectiveInt: Int32 = this.GetPlayerEffectiveIntelligence();
    let via15Int: Bool = effectiveInt >= 15;
    this.CleanupConstructionSiteEncounter();
    this.CleanupRevengeAmbushEncounter();
    this.CleanupMainePsychoEncounter();
    this.CleanupRebeccaAllFoodsEncounter();
    this.ClearAfterlifeKiwiPrompt();
    this.UnregisterAfterlifeKiwiMappin();
    this.DisableNocturneOp55N1(true);
    this.ActivateEdgerunnersJournalQuest();
    if via15Int {
      stateSys.RecordHoneypotExposed(true);
      let qsPanam: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
      if IsDefined(qsPanam) && qsPanam.GetFact(EdgerunnersFacts.PanamDrinksSmsSent()) == 0 {
        this.SendNativePhoneSms(
          "contacts/panam",
          "contacts/panam/edgerunners_panam_badlands",
          "contacts/panam/edgerunners_panam_badlands/msg_panam_badlands_drinks"
        );
        qsPanam.SetFact(EdgerunnersFacts.PanamDrinksSmsSent(), 1);
        FTLog("[Edgerunners2076] AttemptKiwiBDBreach: sent Panam Badlands drinks SMS (contacts/panam/edgerunners_panam_badlands/msg_panam_badlands_drinks).");
      }
      if IsDefined(fb) {
        fb.ShowKiwiBdDecryptedBanner();
      }
    } else {
      stateSys.RecordKiwiBreachFailed();
      stateSys.StartDavidCountdown();
      stateSys.StartFaradaySmsCountdown();
      if IsDefined(fb) {
        fb.ShowWarningBanner("Couldn't crack the ICE — heading straight to Corpo Plaza", 5.5, SimpleMessageType.Boss, true);
      }
    }
    this.SyncEdgerunnersJournalStage();
    this.SyncHudTrackerIfChanged();
    this.DebugLog(s"Kiwi BD breach resolved: effectiveInt=\(effectiveInt), via15Int=\(via15Int).");
    return via15Int;
  }

  // Choice 2 at Afterlife Kiwi: slot spiked BD without inspecting -> 2.0s knockout glitch
  // -> teleport safely beside Vik's ripperdoc chair -> Falco urgent SMS -> Corpo Plaza.
  public func TakeKiwiShardWithoutInspecting() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
    this.CleanupConstructionSiteEncounter();
    this.CleanupRevengeAmbushEncounter();
    this.CleanupMainePsychoEncounter();
    this.CleanupRebeccaAllFoodsEncounter();
    this.ClearAfterlifeKiwiPrompt();
    this.UnregisterAfterlifeKiwiMappin();
    this.DisableNocturneOp55N1(true);
    this.ActivateEdgerunnersJournalQuest();
    this.CancelSpikedBdKnockout();

    this.m_spikedBdKnockoutActive = true;
    if IsDefined(fb) {
      fb.StartSpikedBdKnockoutEffects();
    }
    if IsDefined(ds) {
      this.m_spikedBdKnockoutDelayID = ds.DelayCallback(
        EdgerunnersSpikedBdKnockoutCallback.Create(this, 1),
        2.0,
        false
      );
    } else {
      this.OnSpikedBdKnockoutStep(1);
    }
    this.DebugLog("Player slotted Kiwi's spiked BD without inspecting -> knockout sequence started.");
  }

  public func OnSpikedBdKnockoutStep(step: Int32) -> Void {
    this.m_spikedBdKnockoutDelayID = GetInvalidDelayID();
    let gi: GameInstance = this.GetGameInstance();
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);

    if step == 1 {
      if IsDefined(castSys) {
        castSys.TeleportToVikClinic();
      }
      if IsDefined(fb) {
        fb.ClearSpikedBdKnockoutEffects();
      }
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
      if IsDefined(ds) {
        this.m_spikedBdKnockoutDelayID = ds.DelayCallback(
          EdgerunnersSpikedBdKnockoutCallback.Create(this, 2),
          1.5,
          false
        );
      } else {
        this.OnSpikedBdKnockoutStep(2);
      }
      return;
    }

    this.m_spikedBdKnockoutActive = false;
    if IsDefined(fb) {
      fb.ClearSpikedBdKnockoutEffects();
    }
    this.SendNativePhoneSms(
      "contacts/edgerunners_falco",
      "contacts/edgerunners_falco/falco_loose_ends",
      "contacts/edgerunners_falco/falco_loose_ends/msg_falco_vik_wakeup"
    );
    if IsDefined(stateSys) {
      stateSys.RecordKiwiBreachFailed();
      stateSys.StartDavidCountdown();
      stateSys.StartFaradaySmsCountdown();
    }
    this.SyncEdgerunnersJournalStage();
    this.SyncHudTrackerIfChanged();
    this.DebugLog("Vik's clinic wakeup + Falco urgent SMS complete -> routed to Corpo Plaza.");
  }

  public func CancelSpikedBdKnockout() -> Void {
    if this.m_spikedBdKnockoutDelayID != GetInvalidDelayID() {
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
      if IsDefined(ds) {
        ds.CancelCallback(this.m_spikedBdKnockoutDelayID);
      }
      this.m_spikedBdKnockoutDelayID = GetInvalidDelayID();
    }
    if this.m_spikedBdKnockoutActive {
      let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(this.GetGameInstance());
      if IsDefined(fb) {
        fb.ClearSpikedBdKnockoutEffects();
      }
      this.m_spikedBdKnockoutActive = false;
    }
  }

  public func CancelKiwiSosSmsTimer() -> Void {
    if this.m_kiwiSosSmsDelayID != GetInvalidDelayID() {
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
      if IsDefined(ds) {
        ds.CancelCallback(this.m_kiwiSosSmsDelayID);
      }
      this.m_kiwiSosSmsDelayID = GetInvalidDelayID();
    }
  }

  // Dev/CET helper: arms Save Kiwi gas station encounter immediately and teleports V to the gas station.
  public func StartSaveKiwiTestEncounter() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    this.ResetTransientEncounterState();
    this.ActivateEdgerunnersJournalQuest();
    if IsDefined(stateSys) {
      stateSys.RecordHoneypotExposed(true);
      stateSys.RecordKiwiGasStationActive();
    }
    this.m_gasStationAmbushSpawned = false;
    this.m_gasStationAmbushActive = false;
    this.m_gasStationWraithsSpawned = 0;
    this.OnKiwiSosSmsTick();
    if IsDefined(castSys) {
      castSys.TeleportToBadlandsGasStation();
    }
  }

  // ---------------------------------------------------------------------------
  // 2. Badlands Double-Gauntlet + 2-Minute Unmarked Extraction Director
  // ---------------------------------------------------------------------------

  // Auto-teleports to Badlands if V isn't already there, waits for static terrain
  // streaming + settle, then spawns Wave 1 Arasaka + optional Aldecaldos.
  public func StartBadlandsDoubleGauntlet() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    if !IsDefined(player) {
      return;
    }

    this.ResetTransientEncounterState();
    this.ActivateEdgerunnersJournalQuest();
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if IsDefined(stateSys) {
      stateSys.ResetBadlandsExtractionForReplay();
    }
    this.SyncEdgerunnersJournalStage();
    if this.IsPlayerInBadlands() {
      if this.IsStaticTerrainStreamedAtPlayer(player) {
        this.LaunchBadlandsDoubleGauntletNow();
      } else {
        this.QueuePendingLaunch(EdgerunnersPendingLaunchKind.BadlandsGauntlet);
      }
      return;
    }

    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if !IsDefined(castSys) {
      return;
    }
    if IsDefined(fb) {
      fb.ShowOnscreenMessage("Heading to Sunset Motel...", 3.0);
    }
    castSys.TeleportToBadlands();
    this.QueuePendingLaunch(EdgerunnersPendingLaunchKind.BadlandsGauntlet);
  }

  private func SpawnRoom101ImmunoblockerStash() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if !IsDefined(player) {
      return;
    }

    // Place the visible prototype immunoblocker drop cleanly on unobstructed Room 102 floor directly inside doorway.
    let basePos: Vector4 = EdgerunnersConfig.BadlandsContainerPosition();
    let probedZ: Float = this.ProbeIndoorGroundZ(basePos.X, basePos.Y, 49.82);
    let floorZ: Float = (probedZ >= 49.60 && probedZ <= 50.25) ? probedZ : 49.82;
    let dropPos: Vector4;
    dropPos.X = basePos.X;
    dropPos.Y = basePos.Y;
    dropPos.Z = floorZ + 0.03;
    dropPos.W = 1.0;
    this.m_containerPos = dropPos;
    this.m_hasContainerPos = true;

    let overrideTdbid: TweakDBID = t"Items.Edgerunners2076_CyberskeletonLimiterOverride";
    let fallbackTdbid: TweakDBID = t"Items.sts_wat_kab_01_inhaler";
    let trackedTdbid: TweakDBID = IsDefined(TweakDBInterface.GetItemRecord(overrideTdbid))
      ? overrideTdbid
      : fallbackTdbid;

    let lm: ref<LootManager> = GameInstance.GetLootManager(gi);
    let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(gi);
    if !IsDefined(lm) || !IsDefined(ts) {
      return;
    }

    let rot: Quaternion;
    Quaternion.SetIdentity(rot);
    let itemID: ItemID = ItemID.FromTDBID(trackedTdbid);
    let qtyBefore: Int32 = ts.GetItemQuantity(player, itemID);
    ts.GiveItem(player, itemID, 1);

    let instructions: array<DropInstruction>;
    ArrayPush(instructions, DropInstruction.Create(itemID, 1));
    let spawned: Bool = lm.SpawnItemDropOfManyItems(player, instructions, n"playerDropBag", dropPos, rot);
    if !spawned {
      spawned = lm.SpawnItemDrop(player, itemID, dropPos, rot);
    }
    if !spawned {
      if ts.GetItemQuantity(player, itemID) > qtyBefore {
        ts.RemoveItem(player, itemID, 1);
      }
      this.DebugLog("Room 102 Immunoblocker drop spawn returned false; rolled back item and will retry on next monitor tick.");
      return;
    }

    this.m_trackedLootItemID = itemID;
    this.m_baselineLootQty = ts.GetItemQuantity(player, this.m_trackedLootItemID);
    this.m_hasTrackedLoot = true;

    // TEMP_IMMUNOBLOCKER_PIN — temporary marker for Room 102 Prototype Immunoblocker stash.
    if EdgerunnersConfig.ShowTempImmunoblockerMarker()
      && (!IsDefined(qs) || qs.GetFact(EdgerunnersFacts.OverridePickedUp()) == 0) {
      this.RegisterOptionalLootMappin();
    }
  }

  private func LaunchBadlandsDoubleGauntletNow() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if !IsDefined(player) {
      return;
    }

    this.DespawnWaveEnemies();
    this.CleanupConstructionSiteEncounter();
    this.CleanupRevengeAmbushEncounter();
    this.CleanupMainePsychoEncounter();
    this.CleanupRebeccaAllFoodsEncounter();
    this.UnregisterExitMappin();
    this.UnregisterOptionalLootMappin();

    let vPos: Vector4 = player.GetWorldPosition();
    let vForward: Vector4 = player.GetWorldForward();
    let vRight: Vector4 = player.GetWorldRight();
    let motelAnchor: Vector4 = EdgerunnersConfig.BadlandsSpawnPosition();
    let atSunsetMotel: Bool = Vector4.Distance2D(vPos, motelAnchor) <= 80.0;

    // Room 101 desk anchor (direct interior Z — never outdoor ProbeGroundZ).
    this.m_containerPos = EdgerunnersConfig.BadlandsContainerPosition();
    this.m_hasContainerPos = true;

    let cfgExit: Vector4 = EdgerunnersConfig.BadlandsExitRoadPosition();
    cfgExit.Z = this.ProbeGroundZ(cfgExit.X, cfgExit.Y, cfgExit.Z);
    this.m_exitZonePos = cfgExit;
    this.m_hasExitPos = true;

    this.m_kiroshiDetected = false;
    this.m_kiroshiNotified = false;
    this.m_hasTrackedLoot = false;
    this.m_badlandsWave = 1;
    this.m_badlandsNeedsRespawn = false;
    this.m_badlandsLaunchSimTime = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    this.DisableNocturneOp55N1(true);
    // Do NOT apply mission lock: Arasaka assassins & MaxTac are optional combat pressure.

    // Unlock all 3 simultaneous [Optional] objectives immediately on Badlands arrival:
    // (1) Find prototype immunoblocker (Room 101), (2) Save Kiwi (Gas Station), (3) Save David (Corpo Plaza).
    if IsDefined(stateSys) {
      stateSys.RecordBadlandsGauntletCleared();
      stateSys.StartDavidCountdown();
      stateSys.StartFaradaySmsCountdown();
    }
    // Defer the 3D Room 101 injector drop until V approaches within Room101StashSpawnRadius()
    // so interior desk collision is streamed in; register the optional pin immediately.
    if EdgerunnersConfig.ShowTempImmunoblockerMarker()
      && (!IsDefined(qs) || qs.GetFact(EdgerunnersFacts.OverridePickedUp()) == 0) {
      this.RegisterOptionalLootMappin();
    }
    if IsDefined(qs) && IsDefined(stateSys)
      && qs.GetFact(EdgerunnersFacts.KiwiDead()) == 0
      && qs.GetFact(EdgerunnersFacts.KiwiSaved()) == 0
      && qs.GetFact(EdgerunnersFacts.KiwiTrackerAccepted()) == 0
      && qs.GetFact(EdgerunnersFacts.KiwiTrackerDeclined()) == 0 {
      let alreadyGasActive: Bool = qs.GetFact(EdgerunnersFacts.KiwiGasStationActive()) == 1;
      stateSys.RecordKiwiGasStationActive();
      stateSys.StartKiwiCountdown();
      this.RegisterGasStationDumpsterMappin();
      if !alreadyGasActive {
        this.SendNativePhoneSms(
          "contacts/edgerunners_kiwi",
          "contacts/edgerunners_kiwi/kiwi_thread",
          "contacts/edgerunners_kiwi/kiwi_thread/msg_kiwi_gas_sos"
        );
      }
    }
    this.RegisterActWaypointMappin(2, "Corpo Plaza", EdgerunnersConfig.CorpoPlazaCenterPosition());
    this.SyncEdgerunnersJournalStage();
    this.SyncHudTrackerIfChanged();

    // Aldecaldo Badlands support in shelter flanks beside V (always present when alive).
    if IsDefined(qs) && IsDefined(castSys) {
      let enemyCenter: Vector4;
      if atSunsetMotel {
        enemyCenter.X = 1649.0; enemyCenter.Y = -759.0; enemyCenter.Z = 50.0; enemyCenter.W = 1.0;
      } else {
        enemyCenter.X = vPos.X + vForward.X * 24.0; enemyCenter.Y = vPos.Y + vForward.Y * 24.0; enemyCenter.Z = vPos.Z; enemyCenter.W = 1.0;
      }

      if qs.GetFact(EdgerunnersFacts.PanamDead()) == 0 {
        let panamPos: Vector4 = atSunsetMotel
          ? this.MakeGroundPos(1633.0, -779.0, 50.0)
          : this.OffsetGroundPos(vPos, vForward, vRight, 2.0, 6.0);
        castSys.SpawnCastMemberAt(EdgerunnersCastRole.Panam, panamPos, enemyCenter, false);
      }
      if qs.GetFact(EdgerunnersFacts.MitchDead()) == 0 {
        let mitchPos: Vector4 = atSunsetMotel
          ? this.MakeGroundPos(1631.0, -772.0, 50.0)
          : this.OffsetGroundPos(vPos, vForward, vRight, -2.5, -5.5);
        castSys.SpawnCastMemberAt(EdgerunnersCastRole.Mitch, mitchPos, enemyCenter, false);
      }
    }

    // Spawn Wave 1: 4 Arasaka Hit Squad units in the open NE courtyard/apron.
    if atSunsetMotel {
      this.SpawnWaveUnitAtWorldPos(t"Character.arasaka_soldier1_ranged3_masamune_mah_rare", this.MakeGroundPos(1643.0, -763.0, 50.0), vPos);
      this.SpawnWaveUnitAtWorldPos(t"Character.arasaka_cyborg_franged3_shingen_wa_elite", this.MakeGroundPos(1647.5, -759.0, 50.0), vPos);
      this.SpawnWaveUnitAtWorldPos(t"Character.arasaka_netrunner_netrunner2_yukimura_wa_rare", this.MakeGroundPos(1651.5, -755.5, 50.0), vPos);
      this.SpawnWaveUnitAtWorldPos(t"Character.arasaka_ninja_fmelee3_mantis_wa_elite", this.MakeGroundPos(1655.0, -761.0, 50.0), vPos);
    } else {
      this.SpawnWaveUnitAtOffset(t"Character.arasaka_soldier1_ranged3_masamune_mah_rare", vPos, vForward, vRight, 20.0, -7.0);
      this.SpawnWaveUnitAtOffset(t"Character.arasaka_cyborg_franged3_shingen_wa_elite", vPos, vForward, vRight, 24.0, -2.0);
      this.SpawnWaveUnitAtOffset(t"Character.arasaka_netrunner_netrunner2_yukimura_wa_rare", vPos, vForward, vRight, 27.0, 3.0);
      this.SpawnWaveUnitAtOffset(t"Character.arasaka_ninja_fmelee3_mantis_wa_elite", vPos, vForward, vRight, 18.0, 7.5);
    }

    if IsDefined(fb) {
      fb.ShowWarningBanner("Arasaka hit squad inbound!", 5.0, SimpleMessageType.Boss, true);
    }

    this.EnsureMonitorRunning();
    this.DebugLog("Started Badlands Double-Gauntlet Wave 1 (Arasaka Hit Squad).");
  }

  private func SpawnArasakaWave2() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if !IsDefined(player) {
      return;
    }

    this.m_badlandsWave = 2;
    let vPos: Vector4 = player.GetWorldPosition();
    let vForward: Vector4 = player.GetWorldForward();
    let vRight: Vector4 = player.GetWorldRight();

    // 6 verified 2.51 Arasaka reinforcement units in the open NE courtyard (~4-5m spacing).
    let motelAnchor: Vector4 = EdgerunnersConfig.BadlandsSpawnPosition();
    if Vector4.Distance2D(vPos, motelAnchor) <= 80.0 {
      this.SpawnWaveUnitAtWorldPos(t"Character.arasaka_terminator_shotgun3_zhuo_mah_elite", this.MakeGroundPos(1642.0, -764.0, 50.0), vPos);
      this.SpawnWaveUnitAtWorldPos(t"Character.arasaka_tank2_gunner2_defender_mb_rare", this.MakeGroundPos(1646.5, -760.5, 50.0), vPos);
      this.SpawnWaveUnitAtWorldPos(t"Character.arasaka_sniper_sniper3_nekomata_ma_elite", this.MakeGroundPos(1656.5, -752.0, 50.0), vPos);
      this.SpawnWaveUnitAtWorldPos(t"Character.arasaka_ninja_fmelee3_katana_ma_elite", this.MakeGroundPos(1645.0, -755.5, 50.0), vPos);
      this.SpawnWaveUnitAtWorldPos(t"Character.arasaka_cyborg_franged3_shingen_ma_elite", this.MakeGroundPos(1651.5, -756.5, 50.0), vPos);
      this.SpawnWaveUnitAtWorldPos(t"Character.arasaka_netrunner_netrunner2_yukimura_ma_rare", this.MakeGroundPos(1655.5, -762.0, 50.0), vPos);
    } else {
      this.SpawnWaveUnitAtOffset(t"Character.arasaka_terminator_shotgun3_zhuo_mah_elite", vPos, vForward, vRight, 20.0, -9.0);
      this.SpawnWaveUnitAtOffset(t"Character.arasaka_tank2_gunner2_defender_mb_rare", vPos, vForward, vRight, 24.0, -5.0);
      this.SpawnWaveUnitAtOffset(t"Character.arasaka_sniper_sniper3_nekomata_ma_elite", vPos, vForward, vRight, 29.0, -1.0);
      this.SpawnWaveUnitAtOffset(t"Character.arasaka_ninja_fmelee3_katana_ma_elite", vPos, vForward, vRight, 18.0, 3.0);
      this.SpawnWaveUnitAtOffset(t"Character.arasaka_cyborg_franged3_shingen_ma_elite", vPos, vForward, vRight, 24.0, 6.5);
      this.SpawnWaveUnitAtOffset(t"Character.arasaka_netrunner_netrunner2_yukimura_ma_rare", vPos, vForward, vRight, 28.0, 10.0);
    }

    if IsDefined(fb) {
      fb.ShowWarningBanner("Arasaka reinforcements inbound!", 5.0, SimpleMessageType.Boss, true);
    }
    this.DebugLog("Started Badlands Raid Wave 2 (6 Arasaka Reinforcements).");
  }

  private func SpawnMaxTacNetWatchWave3() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if !IsDefined(player) {
      return;
    }

    this.m_badlandsWave = 3;
    let vPos: Vector4 = player.GetWorldPosition();
    let vForward: Vector4 = player.GetWorldForward();
    let vRight: Vector4 = player.GetWorldRight();

    // 4 non-prevention MaxTac + 4 non-prevention NetWatch units (TweakXL clones with vanilla fallbacks).
    let motelAnchor: Vector4 = EdgerunnersConfig.BadlandsSpawnPosition();
    let rMelee: TweakDBID = this.ResolveWaveRecord(t"Character.Edgerunners2076_MaxTac_Melee", t"Character.maxtac_melee_ma_elite");
    let rSniper: TweakDBID = this.ResolveWaveRecord(t"Character.Edgerunners2076_MaxTac_Sniper", t"Character.maxtac_sniper_wa_elite");
    let rGunner: TweakDBID = this.ResolveWaveRecord(t"Character.Edgerunners2076_MaxTac_Gunner", t"Character.maxtac_gunner_mb_elite");
    let rRifle: TweakDBID = this.ResolveWaveRecord(t"Character.Edgerunners2076_MaxTac_Rifle", t"Character.maxtac_rifle_ma_elite");
    let rNwNetrunner: TweakDBID = this.ResolveWaveRecord(t"Character.Edgerunners2076_NetWatch_Netrunner", t"Character.netwatch_agent_netrunner3_omaha_elite");
    let rNwHandgun: TweakDBID = this.ResolveWaveRecord(t"Character.Edgerunners2076_NetWatch_Handgun", t"Character.mws_se5_06_netwatch_handgun_ma");
    let rNwRifle: TweakDBID = this.ResolveWaveRecord(t"Character.Edgerunners2076_NetWatch_Rifle", t"Character.mws_se5_06_netwatch_rifle_ma");
    let rNwShotgun: TweakDBID = this.ResolveWaveRecord(t"Character.Edgerunners2076_NetWatch_Shotgun", t"Character.mws_se5_06_netwatch_shotgun_ma");
    if Vector4.Distance2D(vPos, motelAnchor) <= 80.0 {
      this.SpawnWaveUnitAtWorldPos(rMelee, this.MakeGroundPos(1641.5, -764.5, 50.0), vPos);
      this.SpawnWaveUnitAtWorldPos(rSniper, this.MakeGroundPos(1658.0, -751.0, 50.0), vPos);
      this.SpawnWaveUnitAtWorldPos(rGunner, this.MakeGroundPos(1646.5, -761.0, 50.0), vPos);
      this.SpawnWaveUnitAtWorldPos(rRifle, this.MakeGroundPos(1652.0, -764.0, 50.0), vPos);
      this.SpawnWaveUnitAtWorldPos(rNwNetrunner, this.MakeGroundPos(1645.0, -755.5, 50.0), vPos);
      this.SpawnWaveUnitAtWorldPos(rNwHandgun, this.MakeGroundPos(1650.0, -757.5, 50.0), vPos);
      this.SpawnWaveUnitAtWorldPos(rNwRifle, this.MakeGroundPos(1654.5, -754.5, 50.0), vPos);
      this.SpawnWaveUnitAtWorldPos(rNwShotgun, this.MakeGroundPos(1657.0, -760.5, 50.0), vPos);
    } else {
      this.SpawnWaveUnitAtOffset(rMelee, vPos, vForward, vRight, 19.0, -10.5);
      this.SpawnWaveUnitAtOffset(rSniper, vPos, vForward, vRight, 29.0, -7.5);
      this.SpawnWaveUnitAtOffset(rGunner, vPos, vForward, vRight, 22.0, -3.5);
      this.SpawnWaveUnitAtOffset(rRifle, vPos, vForward, vRight, 25.0, 0.5);
      this.SpawnWaveUnitAtOffset(rNwNetrunner, vPos, vForward, vRight, 28.0, 4.5);
      this.SpawnWaveUnitAtOffset(rNwHandgun, vPos, vForward, vRight, 21.0, 7.5);
      this.SpawnWaveUnitAtOffset(rNwRifle, vPos, vForward, vRight, 26.0, 11.0);
      this.SpawnWaveUnitAtOffset(rNwShotgun, vPos, vForward, vRight, 18.0, 14.0);
    }

    if IsDefined(fb) {
      fb.ShowWarningBanner("MaxTac & NetWatch drop inbound!", 5.5, SimpleMessageType.Negative, true);
    }
    this.DebugLog("Started Badlands Raid Wave 3 (4 MaxTac + 4 NetWatch).");
  }

  private func BeginUnmarkedExtractionPhase() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if !IsDefined(player) || !IsDefined(stateSys) {
      return;
    }

    this.m_badlandsWave = 4;
    stateSys.RecordBadlandsGauntletCleared();
    stateSys.StartBadlandsExtraction();

    // Delegate Room 101 3D injector spawn to SpawnRoom101ImmunoblockerStash() once V is in interior streaming range.
    if !this.m_hasTrackedLoot
      && Vector4.Distance2D(player.GetWorldPosition(), EdgerunnersConfig.BadlandsContainerPosition()) <= EdgerunnersConfig.Room101StashSpawnRadius() {
      this.SpawnRoom101ImmunoblockerStash();
    }

    // Register primary Highway Extraction Exit pin (Yellow) + Optional Limiter Override pin (Cyan).
    this.RegisterExitMappin();
    if !this.m_hasOptionalLootMappin {
      this.RegisterOptionalLootMappin();
    }
    this.SyncEdgerunnersJournalStage();
    this.EnsureMonitorRunning();
    this.DebugLog("Extraction phase active: drop bag spawned with Cyan optional pin + Yellow highway exit pin.");
  }

  public func LootUnmarkedCache() -> Bool {
    let gi: GameInstance = this.GetGameInstance();
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if !IsDefined(stateSys) {
      return false;
    }
    this.UnregisterOptionalLootMappin();
    stateSys.NotifyOverrideLooted();
    this.SyncEdgerunnersJournalStage();
    if IsDefined(fb) {
      fb.ShowOnscreenMessage("LOOTED: PROTOTYPE IMMUNOBLOCKER & APEX COUNTER-ICE", 4.0);
    }
    return true;
  }

  // ---------------------------------------------------------------------------
  // 3. Real 5.0 km Badlands Ghost-Ping World Mappin
  // ---------------------------------------------------------------------------

  public func ActivateGhostPingMappin() -> Void {
    this.UnregisterGhostPingMappin();

    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(this.GetGameInstance());
    if !IsDefined(ms) {
      return;
    }

    let targetPos: Vector4 = this.m_hasContainerPos
      ? this.m_containerPos
      : EdgerunnersConfig.BadlandsGhostPingFallbackPosition();

    let data: MappinData;
    data.mappinType = t"Mappins.QuestStaticMappinDefinition";
    data.variant = gamedataMappinVariant.DefaultQuestVariant;
    data.active = true;
    data.visibleThroughWalls = true;
    data.debugCaption = "Badlands Cache";
    data.scriptData = EdgerunnersWorldPinData.Create("Badlands Cache", true, false);

    this.m_ghostPingMappinID = ms.RegisterMappin(data, targetPos);
    this.m_hasGhostPingMappin = true;
    this.DebugLog("Registered infinite-range 5.0 km Badlands ghost-ping quest mappin.");
  }

  // ---------------------------------------------------------------------------
  // 4. Corpo Plaza AV Crash Triage, Smasher Boss Fight & Cover Anchoring
  // ---------------------------------------------------------------------------

  // Auto-teleports to Corpo Plaza if V is > 65m away, waits for terrain streaming
  // + settle, then spawns cast + Smasher and starts the 10s AV triage clock.
  public func StartCorpoPlazaEncounter() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    if !IsDefined(player) {
      return;
    }

    this.ResetTransientEncounterState();
    this.ActivateEdgerunnersJournalQuest();
    this.SyncEdgerunnersJournalStage();
    if this.IsPlayerNearCorpoPlaza() {
      this.LaunchCorpoPlazaEncounterNow();
      return;
    }

    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if !IsDefined(castSys) {
      return;
    }
    if IsDefined(fb) {
      fb.ShowOnscreenMessage("Heading to Corpo Plaza...", 3.0);
    }
    castSys.TeleportToCorpoPlaza();
    this.QueuePendingLaunch(EdgerunnersPendingLaunchKind.CorpoPlaza);
  }

  private func LaunchCorpoPlazaEncounterNow() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if !IsDefined(player) || !IsDefined(castSys) || !IsDefined(stateSys) {
      return;
    }

    let vPos: Vector4 = player.GetWorldPosition();
    let plazaDefault: Vector4 = EdgerunnersConfig.CorpoPlazaCenterPosition();
    let center: Vector4 = Vector4.Distance(vPos, plazaDefault) <= 120.0 ? plazaDefault : vPos;
    let vForward: Vector4 = player.GetWorldForward();
    let vRight: Vector4 = player.GetWorldRight();

    this.m_corpoPlazaCenter = center;
    this.m_corpoPlazaActive = true;
    this.m_smasherSeenInPlaza = false;
    this.m_corpoPlazaNeedsRespawn = false;
    this.DisableNocturneOp55N1(true);
    this.ApplyActiveMissionLock();
    this.SyncHudTrackerIfChanged();

    let smasherPos: Vector4 = this.OffsetGroundPos(vPos, vForward, vRight, 20.0, 0.0);
    let davidPos: Vector4 = this.OffsetGroundPos(vPos, vForward, vRight, 11.0, -3.5);

    let alreadyAttempted: Bool = IsDefined(qs) && qs.GetFact(EdgerunnersFacts.SmasherAttempted()) == 1;
    let smasherPct: Float = this.ComputeSmasherStartingHealthPercent();
    let davidStartPct: Float = stateSys.FreezeDavidCountdownForCorpoPlaza();
    if !alreadyAttempted && (!IsDefined(qs) || qs.GetFact(EdgerunnersFacts.OverridePickedUp()) == 0) {
      davidStartPct = MaxF(1.0, davidStartPct * 0.5);
      if IsDefined(qs) {
        qs.SetFact(EdgerunnersFacts.DavidCountdownStarted(), 1);
        qs.SetFact(EdgerunnersFacts.DavidStartingHpPct(), Max(1, RoundF(davidStartPct)));
      }
    }

    // Gate every ally on dead facts; spawn surviving Edgerunners crew (David, Rebecca, Lucy)
    // vs Adam Smasher (Aldecaldos remain Badlands-only; Maine is already KIA).
    if !IsDefined(qs) || qs.GetFact(EdgerunnersFacts.DavidDead()) == 0 {
      castSys.SetNextDavidHealthPercent(davidStartPct);
      castSys.SpawnCastMemberAt(EdgerunnersCastRole.David, davidPos, smasherPos, false);
    }
    if !stateSys.IsRebeccaDead() {
      let rebeccaPos: Vector4 = this.OffsetGroundPos(vPos, vForward, vRight, 9.5, -7.5);
      castSys.SpawnCastMemberAt(EdgerunnersCastRole.Rebecca, rebeccaPos, smasherPos, false);
    }
    if !stateSys.IsLucyDead() {
      let lucyPos: Vector4 = this.OffsetGroundPos(vPos, vForward, vRight, 8.0, 2.5);
      castSys.SpawnCastMemberAt(EdgerunnersCastRole.Lucy, lucyPos, smasherPos, false);
    }
    castSys.SetNextSmasherHealthPercent(smasherPct);
    castSys.SpawnCastMemberAt(EdgerunnersCastRole.Smasher, smasherPos, davidPos, true);
    stateSys.RecordSmasherAttempted();

    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    let pctInt: Int32 = RoundF(smasherPct);
    if IsDefined(fb) {
      fb.ShowWarningBanner(s"CORPO PLAZA — ADAM SMASHER ENGAGED (INTEGRITY: \(pctInt)%)", 5.0, SimpleMessageType.Boss, true);
    }
    this.EnsureMonitorRunning();
    this.DebugLog(s"Started Corpo Plaza Smasher encounter (smasherHP=\(pctInt)%, davidHP=\(RoundF(davidStartPct))%).");
  }

  public func ApplyTacticalCoverPreset(npc: ref<NPCPuppet>, role: EdgerunnersCastRole) -> Void {
    if !IsDefined(npc) {
      return;
    }
    let aiComp: ref<AIHumanComponent> = npc.GetAIControllerComponent();
    if !IsDefined(aiComp) {
      return;
    }

    let presetCmd: ref<AISetCombatPresetCommand> = new AISetCombatPresetCommand();
    if Equals(role, EdgerunnersCastRole.Panam) || Equals(role, EdgerunnersCastRole.Mitch) || Equals(role, EdgerunnersCastRole.Kiwi) {
      presetCmd.combatPreset = EAICombatPreset.IsDefensive;
    } else {
      return;
    }
    aiComp.SendCommand(presetCmd);
  }

  // ---------------------------------------------------------------------------
  // 5. Location Detection, Pending-Launch Streaming Poll & Cleanup
  // ---------------------------------------------------------------------------

  // Checks District.IsBadlands() plus up to 2 ParentDistrict() hops for 2.51 Badlands sub-districts.
  public const func IsPlayerInBadlands() -> Bool {
    let prevSys: ref<PreventionSystem> = GameInstance.GetScriptableSystemsContainer(this.GetGameInstance()).Get(n"PreventionSystem") as PreventionSystem;
    if !IsDefined(prevSys) {
      return false;
    }
    let dist: wref<District> = prevSys.GetCurrentDistrict();
    if !IsDefined(dist) {
      return false;
    }
    if dist.IsBadlands() {
      return true;
    }
    let rec: wref<District_Record> = dist.GetDistrictRecord();
    let hop: Int32 = 0;
    while IsDefined(rec) && hop <= 2 {
      let dtype: gamedataDistrict = rec.Type();
      if Equals(dtype, gamedataDistrict.Badlands)
        || Equals(dtype, gamedataDistrict.NorthBadlands)
        || Equals(dtype, gamedataDistrict.SouthBadlands) {
        return true;
      }
      rec = rec.ParentDistrict();
      hop += 1;
    }
    return false;
  }

  public const func IsPlayerNearCorpoPlaza() -> Bool {
    let player: ref<GameObject> = this.GetLocalPlayer();
    if !IsDefined(player) {
      return false;
    }
    return Vector4.Distance(player.GetWorldPosition(), EdgerunnersConfig.CorpoPlazaCenterPosition()) <= 65.0;
  }

  public const func GetPendingLaunchName() -> String {
    if Equals(this.m_pendingLaunchKind, EdgerunnersPendingLaunchKind.BadlandsGauntlet) { return "Badlands"; }
    if Equals(this.m_pendingLaunchKind, EdgerunnersPendingLaunchKind.CorpoPlaza) { return "Corpo Plaza"; }
    return "";
  }

  private func QueuePendingLaunch(kind: EdgerunnersPendingLaunchKind) -> Void {
    this.CancelPendingLaunch();
    this.m_pendingLaunchKind = kind;
    this.m_pendingLaunchAttemptsLeft = 20; // 5.0s cap @ 0.25s after initial settle
    this.m_pendingLaunchSettleTicks = 2;   // 0.5s settle after static terrain hits
    this.SchedulePendingLaunchPoll(1.0);   // quiet 1.0s initial cross-district settle
  }

  public func CancelPendingLaunch() -> Void {
    if this.m_pendingLaunchDelayID != GetInvalidDelayID() {
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
      if IsDefined(ds) {
        ds.CancelCallback(this.m_pendingLaunchDelayID);
      }
      this.m_pendingLaunchDelayID = GetInvalidDelayID();
    }
    this.m_pendingLaunchKind = EdgerunnersPendingLaunchKind.None;
    this.m_pendingLaunchAttemptsLeft = 0;
    this.m_pendingLaunchSettleTicks = 0;
  }

  private func SchedulePendingLaunchPoll(delaySeconds: Float) -> Void {
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
    if !IsDefined(ds) {
      return;
    }
    this.m_pendingLaunchDelayID = ds.DelayCallback(
      EdgerunnersLaunchPollCallback.Create(this),
      delaySeconds,
      false
    );
  }

  public func OnPendingLaunchPollTick() -> Void {
    this.m_pendingLaunchDelayID = GetInvalidDelayID();
    if Equals(this.m_pendingLaunchKind, EdgerunnersPendingLaunchKind.None) {
      return;
    }

    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    if !IsDefined(player) || !IsDefined(castSys) {
      this.CancelPendingLaunch();
      return;
    }

    let groundReady: Bool = !castSys.IsGroundSnapActive() && this.IsStaticTerrainStreamedAtPlayer(player);
    if groundReady {
      if this.m_pendingLaunchSettleTicks > 0 {
        this.m_pendingLaunchSettleTicks -= 1;
        this.SchedulePendingLaunchPoll(0.25);
        return;
      }
      this.ExecutePendingLaunchNow();
      return;
    }

    this.m_pendingLaunchAttemptsLeft -= 1;
    if this.m_pendingLaunchAttemptsLeft <= 0 {
      this.DebugLog("Pending launch terrain poll reached cap; launching safely.");
      this.ExecutePendingLaunchNow();
      return;
    }

    this.SchedulePendingLaunchPoll(0.25);
  }

  private func ExecutePendingLaunchNow() -> Void {
    let kind: EdgerunnersPendingLaunchKind = this.m_pendingLaunchKind;
    this.CancelPendingLaunch();

    if Equals(kind, EdgerunnersPendingLaunchKind.BadlandsGauntlet) {
      this.LaunchBadlandsDoubleGauntletNow();
    } else if Equals(kind, EdgerunnersPendingLaunchKind.CorpoPlaza) {
      this.LaunchCorpoPlazaEncounterNow();
    }
  }

  private const func IsStaticTerrainStreamedAtPlayer(player: ref<GameObject>) -> Bool {
    let sqs: ref<SpatialQueriesSystem> = GameInstance.GetSpatialQueriesSystem(this.GetGameInstance());
    if !IsDefined(sqs) {
      return true;
    }
    let vPos: Vector4 = player.GetWorldPosition();
    let vFwd: Vector4 = player.GetWorldForward();

    let topA: Vector4;
    topA.X = vPos.X; topA.Y = vPos.Y; topA.Z = vPos.Z + 15.0; topA.W = 1.0;
    let botA: Vector4;
    botA.X = vPos.X; botA.Y = vPos.Y; botA.Z = vPos.Z - 35.0; botA.W = 1.0;
    let traceA: TraceResult;
    let hitA: Bool = sqs.SyncRaycastByCollisionPreset(topA, botA, n"World Static", traceA, true, false);
    if !hitA || !TraceResult.IsValid(traceA) {
      return false;
    }

    let topB: Vector4;
    topB.X = vPos.X + vFwd.X * 20.0; topB.Y = vPos.Y + vFwd.Y * 20.0; topB.Z = vPos.Z + 25.0; topB.W = 1.0;
    let botB: Vector4;
    botB.X = topB.X; botB.Y = topB.Y; botB.Z = vPos.Z - 45.0; botB.W = 1.0;
    let traceB: TraceResult;
    let hitB: Bool = sqs.SyncRaycastByCollisionPreset(topB, botB, n"World Static", traceB, true, false);
    return hitB && TraceResult.IsValid(traceB);
  }

  // Non-destructive cleanup of stale transient actors/pins before starting a new encounter.
  // Preserves all QuestsSystem story facts AND the 5.0 km Ghost Ping mappin.
  private func ResetTransientEncounterState() -> Void {
    this.ClearAfterlifeKiwiPrompt();
    this.ClearGasStationKiwiPrompt();
    this.ClearScrollableDialogHub(0);
    this.CancelSpikedBdKnockout();
    this.CancelKiwiSosSmsTimer();
    this.CancelFaradaySmsTimers();
    this.ResetEndgameTrapState();
    this.CancelPendingLaunch();
    this.RemoveLimiterOverrideBuffs();
    this.ReleaseActiveMissionLock();
    this.DespawnWaveEnemies();
    this.CleanupConstructionSiteEncounter();
    this.CleanupRevengeAmbushEncounter();
    this.CleanupMainePsychoEncounter();
    this.CleanupRebeccaAllFoodsEncounter();
    this.UnregisterExitMappin();
    this.UnregisterOptionalLootMappin();
    this.UnregisterAfterlifeKiwiMappin();
    this.UnregisterGasStationKiwiMappin();
    this.UnregisterActWaypointMappin();

    let gi: GameInstance = this.GetGameInstance();
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if IsDefined(stateSys) {
      stateSys.CancelActiveStageCountdowns();
    }
    let mortSys: ref<EdgerunnersMortalitySystem> = EdgerunnersMortalitySystem.GetInstance(gi);
    if IsDefined(mortSys) {
      mortSys.CancelAllBleedoutTimers();
    }
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    if IsDefined(castSys) {
      castSys.DespawnAllCast();
    }

    this.m_badlandsWave = 0;
    this.m_badlandsNeedsRespawn = false;
    this.m_badlandsLaunchSimTime = -999.0;
    this.m_corpoPlazaActive = false;
    this.m_smasherSeenInPlaza = false;
    this.m_corpoPlazaNeedsRespawn = false;
    this.m_afterlifeKiwiSpawned = false;
    this.m_gasStationAmbushSpawned = false;
    this.m_gasStationAmbushActive = false;
    this.m_gasStationWraithsSpawned = 0;
    this.m_engageRefreshTicks = 0;
    this.m_davidStabilizeAttempted = false;
    this.m_kiroshiDetected = false;
    this.m_kiroshiNotified = false;
    this.m_hasTrackedLoot = false;
    this.SyncWatchesFromFacts();
  }

  public func CleanupAllEncounters() -> Void {
    this.ClearAfterlifeKiwiPrompt();
    this.ClearGasStationKiwiPrompt();
    this.ClearScrollableDialogHub(0);
    this.CancelSpikedBdKnockout();
    this.CancelKiwiSosSmsTimer();
    this.CancelFaradaySmsTimers();
    this.ResetEndgameTrapState();
    this.CancelPendingLaunch();
    this.CancelMonitorTimer();
    this.RemoveLimiterOverrideBuffs();
    this.ReleaseActiveMissionLock();
    this.DespawnWaveEnemies();
    this.CleanupConstructionSiteEncounter();
    this.CleanupRevengeAmbushEncounter();
    this.CleanupMainePsychoEncounter();
    this.CleanupRebeccaAllFoodsEncounter();
    this.UnregisterExitMappin();
    this.UnregisterOptionalLootMappin();
    this.UnregisterAfterlifeKiwiMappin();
    this.UnregisterGasStationKiwiMappin();
    this.UnregisterActWaypointMappin();
    this.UnregisterGhostPingMappin();

    let gi: GameInstance = this.GetGameInstance();
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if IsDefined(stateSys) {
      stateSys.CancelActiveStageCountdowns();
    }
    let mortSys: ref<EdgerunnersMortalitySystem> = EdgerunnersMortalitySystem.GetInstance(gi);
    if IsDefined(mortSys) {
      mortSys.CancelAllBleedoutTimers();
    }
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    if IsDefined(castSys) {
      castSys.DespawnAllCast();
    }

    this.m_badlandsWave = 0;
    this.m_badlandsNeedsRespawn = false;
    this.m_badlandsLaunchSimTime = -999.0;
    this.m_corpoPlazaActive = false;
    this.m_smasherSeenInPlaza = false;
    this.m_corpoPlazaNeedsRespawn = false;
    this.m_afterlifeKiwiSpawned = false;
    this.m_gasStationAmbushSpawned = false;
    this.m_gasStationAmbushActive = false;
    this.m_gasStationWraithsSpawned = 0;
    this.m_engageRefreshTicks = 0;
    this.m_davidStabilizeAttempted = false;
    this.m_afterlifeKiwiSpawned = false;
    this.m_kiroshiDetected = false;
    this.m_kiroshiNotified = false;
    this.m_hasTrackedLoot = false;
    this.DebugLog("Cleaned up all active Phase 3 encounters, waves, cast, and pins.");
  }

  // ---------------------------------------------------------------------------
  // 6. PreventionSpawnSystem Enemy-Wave Delegation
  // ---------------------------------------------------------------------------

  public func TryHandleWaveSpawnFinished(requestResult: SpawnRequestResult) -> Bool {
    let idx: Int32 = this.FindPendingWaveIndex(requestResult.requestID);
    if idx < 0 {
      if this.TryHandleConstructionCorpseSpawnFinished(requestResult) {
        return true;
      }
      if this.TryHandleMaineCorpseSpawnFinished(requestResult) {
        return true;
      }
      if this.TryHandleMaineMaxTacSpawnFinished(requestResult) {
        return true;
      }
      if this.TryHandleAllFoodsCorpseSpawnFinished(requestResult) {
        return true;
      }
      return this.TryHandleAllFoodsMaelstromSpawnFinished(requestResult);
    }
    let pending: ref<EdgerunnersPendingWaveSpawn> = this.m_pendingWaveRequests[idx];
    ArrayErase(this.m_pendingWaveRequests, idx);

    if !requestResult.success {
      return true;
    }

    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(gi);
    let i: Int32 = 0;
    while i < ArraySize(requestResult.spawnedObjects) {
      let npc: ref<NPCPuppet> = requestResult.spawnedObjects[i] as NPCPuppet;
      if IsDefined(npc) {
        if IsDefined(pending) && pending.hasTargetTransform && IsDefined(tp) {
          tp.Teleport(npc, pending.targetPos, pending.targetRot);
        }
        let agent: ref<AttitudeAgent> = npc.GetAttitudeAgent();
        if IsDefined(agent) {
          agent.SetAttitudeGroup(n"enemyHostile");
          if IsDefined(player) && IsDefined(player.GetAttitudeAgent()) {
            agent.SetAttitudeTowards(player.GetAttitudeAgent(), EAIAttitude.AIA_Hostile);
          }
        }
        let rec: ref<EdgerunnersWaveEnemy> = new EdgerunnersWaveEnemy();
        rec.entityID = npc.GetEntityID();
        rec.puppet = npc;
        ArrayPush(this.m_waveEnemies, rec);
        if this.m_gasStationAmbushActive {
          this.m_gasStationWraithsSpawned += 1;
        }
      }
      i += 1;
    }
    this.CrossEngageEnemiesAndAllies();
    return true;
  }

  public static func IsTrackedWaveEnemyEntity(gi: GameInstance, entityID: EntityID) -> Bool {
    if !EntityID.IsDefined(entityID) {
      return false;
    }
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
    if !IsDefined(encSys) {
      return false;
    }
    return encSys.HasWaveEnemyEntity(entityID);
  }

  public const func HasWaveEnemyEntity(entityID: EntityID) -> Bool {
    let i: Int32 = 0;
    while i < ArraySize(this.m_waveEnemies) {
      if IsDefined(this.m_waveEnemies[i]) && Equals(this.m_waveEnemies[i].entityID, entityID) {
        return true;
      }
      i += 1;
    }
    return false;
  }

  public static func IsTrackedMaineMaxTacEntity(gi: GameInstance, entityID: EntityID) -> Bool {
    if !EntityID.IsDefined(entityID) {
      return false;
    }
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
    if !IsDefined(encSys) {
      return false;
    }
    return encSys.HasMaineMaxTacEntity(entityID);
  }

  public const func HasMaineMaxTacEntity(entityID: EntityID) -> Bool {
    let i: Int32 = 0;
    while i < ArraySize(this.m_maineMaxTac) {
      if IsDefined(this.m_maineMaxTac[i]) && Equals(this.m_maineMaxTac[i].entityID, entityID) {
        return true;
      }
      i += 1;
    }
    return false;
  }

  // Cross-pairs all live hostile enemies (waves + hostile Smasher) <-> alive friendly cast + V with
  // mutual AIA_Hostile, persistent bidirectional TargetTrackerComponent threats, FollowerCombat senses,
  // true Combat HighLevelState, and seeded CombatTarget behavior arguments.
  public func CrossEngageEnemiesAndAllies() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);

    let enemies: array<ref<NPCPuppet>>;
    let i: Int32 = 0;
    while i < ArraySize(this.m_waveEnemies) {
      let e: ref<EdgerunnersWaveEnemy> = this.m_waveEnemies[i];
      if IsDefined(e) && IsDefined(e.puppet) && !e.puppet.IsDead() && !ScriptedPuppet.IsDefeated(e.puppet) {
        ArrayPush(enemies, e.puppet);
      }
      i += 1;
    }
    if IsDefined(castSys) {
      let hostileCast: array<ref<NPCPuppet>> = castSys.GetLiveHostileCastPuppets();
      let h: Int32 = 0;
      while h < ArraySize(hostileCast) {
        let hc: ref<NPCPuppet> = hostileCast[h];
        if IsDefined(hc) && !hc.IsDead() && !ScriptedPuppet.IsDefeated(hc) {
          ArrayPush(enemies, hc);
        }
        h += 1;
      }
    }

    if ArraySize(enemies) == 0 {
      return;
    }

    let allies: array<ref<NPCPuppet>>;
    if IsDefined(castSys) {
      let rawAllies: array<ref<NPCPuppet>> = castSys.GetLiveFriendlyCastPuppets();
      let ra: Int32 = 0;
      while ra < ArraySize(rawAllies) {
        let cand: ref<NPCPuppet> = rawAllies[ra];
        if IsDefined(cand) && !cand.IsDead() && !ScriptedPuppet.IsDefeated(cand) {
          ArrayPush(allies, cand);
        }
        ra += 1;
      }
    }

    let ei: Int32 = 0;
    while ei < ArraySize(enemies) {
      let enemy: ref<NPCPuppet> = enemies[ei];
      let enemyAgent: ref<AttitudeAgent> = enemy.GetAttitudeAgent();
      let enemyTtc: ref<TargetTrackerComponent> = enemy.GetTargetTrackerComponent();
      let enemyPos: Vector4 = enemy.GetWorldPosition();

      if IsDefined(player) {
        if IsDefined(enemyAgent) && IsDefined(player.GetAttitudeAgent()) {
          enemyAgent.SetAttitudeTowards(player.GetAttitudeAgent(), EAIAttitude.AIA_Hostile);
        }
        if IsDefined(enemyTtc) {
          enemyTtc.AddThreat(player, true, player.GetWorldPosition(), 1.0, 120.0, true);
        }
        TargetTrackingExtension.SetThreatPersistence(enemy, player, true, 1u);
      }
      NPCPuppet.ChangeHighLevelState(enemy, gamedataNPCHighLevelState.Combat);

      let ai: Int32 = 0;
      while ai < ArraySize(allies) {
        let ally: ref<NPCPuppet> = allies[ai];
        let allyAgent: ref<AttitudeAgent> = ally.GetAttitudeAgent();
        let allyTtc: ref<TargetTrackerComponent> = ally.GetTargetTrackerComponent();
        if IsDefined(enemyAgent) && IsDefined(allyAgent) {
          enemyAgent.SetAttitudeTowards(allyAgent, EAIAttitude.AIA_Hostile);
          allyAgent.SetAttitudeTowards(enemyAgent, EAIAttitude.AIA_Hostile);
        }
        if IsDefined(enemyTtc) {
          enemyTtc.AddThreat(ally, true, ally.GetWorldPosition(), 1.0, 120.0, true);
        }
        TargetTrackingExtension.SetThreatPersistence(enemy, ally, true, 1u);
        if IsDefined(allyTtc) {
          allyTtc.AddThreat(enemy, true, enemyPos, 1.0, 120.0, true);
        }
        TargetTrackingExtension.SetThreatPersistence(ally, enemy, true, 1u);
        ai += 1;
      }
      ei += 1;
    }

    let primaryEnemy: wref<GameObject> = enemies[0];
    let ak: Int32 = 0;
    while ak < ArraySize(allies) {
      let ally2: ref<NPCPuppet> = allies[ak];
      if !ally2.IsAggressive() {
        let rmc: ref<ReactionManagerComponent> = ally2.GetStimReactionComponent();
        if IsDefined(rmc) {
          rmc.EdgerunnersForceAggressivePreset();
        }
      }
      SenseComponent.RequestMainPresetChange(ally2, "FollowerCombat");
      NPCPuppet.ChangeHighLevelState(ally2, gamedataNPCHighLevelState.Combat);

      let aiComp: ref<AIHumanComponent> = ally2.GetAIControllerComponent();
      if IsDefined(aiComp) {
        let curTarget: wref<GameObject> = FromVariant<wref<GameObject>>(aiComp.GetBehaviorArgument(n"CombatTarget"));
        let curTargetNpc: ref<NPCPuppet> = curTarget as NPCPuppet;
        if !IsDefined(curTarget) || (IsDefined(curTargetNpc) && (curTargetNpc.IsDead() || ScriptedPuppet.IsDefeated(curTargetNpc))) {
          aiComp.SetBehaviorArgument(n"CombatTarget", ToVariant(primaryEnemy));
        }
      }
      ak += 1;
    }
  }

  public func TryHandleWaveDespawnCallback(entityID: EntityID) -> Bool {
    let i: Int32 = 0;
    while i < ArraySize(this.m_waveEnemies) {
      if IsDefined(this.m_waveEnemies[i]) && Equals(this.m_waveEnemies[i].entityID, entityID) {
        ArrayErase(this.m_waveEnemies, i);
        return true;
      }
      i += 1;
    }
    let ci: Int32 = 0;
    while ci < ArraySize(this.m_constructionCorpses) {
      if Equals(this.m_constructionCorpses[ci], entityID) {
        ArrayErase(this.m_constructionCorpses, ci);
        return true;
      }
      ci += 1;
    }
    let mc: Int32 = 0;
    while mc < ArraySize(this.m_maineCorpses) {
      if Equals(this.m_maineCorpses[mc], entityID) {
        ArrayErase(this.m_maineCorpses, mc);
        return true;
      }
      mc += 1;
    }
    let mt: Int32 = 0;
    while mt < ArraySize(this.m_maineMaxTac) {
      if IsDefined(this.m_maineMaxTac[mt]) && Equals(this.m_maineMaxTac[mt].entityID, entityID) {
        ArrayErase(this.m_maineMaxTac, mt);
        return true;
      }
      mt += 1;
    }
    return false;
  }

  // ---------------------------------------------------------------------------
  // 7. Idle-Zero-Cost 0.5s Encounter Monitor Tick
  // ---------------------------------------------------------------------------

  public func OnEncounterMonitorTick() -> Void {
    this.m_monitorDelayID = GetInvalidDelayID();
    this.m_monitorRunning = false;

    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let mortSys: ref<EdgerunnersMortalitySystem> = EdgerunnersMortalitySystem.GetInstance(gi);
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);

    if !IsDefined(player) || !IsDefined(qs) || !IsDefined(stateSys) {
      return;
    }

    let vPos: Vector4 = player.GetWorldPosition();
    let keepRunning: Bool = false;

    // A. Optional Badlands 3-wave raid (W1: 4 Arasaka -> W2: 6 Arasaka -> W3: 4 MaxTac + 4 NetWatch) — NOT required
    if this.m_badlandsWave >= 1 && this.m_badlandsWave <= 3 {
      keepRunning = true;
      if Vector4.Distance2D(vPos, EdgerunnersConfig.BadlandsSpawnPosition()) > 120.0 {
        this.DespawnWaveEnemies();
        if IsDefined(mortSys) {
          mortSys.CancelAllBleedoutTimers();
        }
        if IsDefined(castSys) {
          castSys.DespawnCastRole(EdgerunnersCastRole.Panam);
          castSys.DespawnCastRole(EdgerunnersCastRole.Mitch);
        }
        this.ReleaseActiveMissionLock();
        this.m_badlandsWave = 0;
        this.m_badlandsNeedsRespawn = true;
      } else {
        let aliveCount: Int32 = this.CountAliveWaveEnemies();
        if aliveCount == 0 && ArraySize(this.m_pendingWaveRequests) == 0 {
          if this.m_badlandsWave == 1 {
            this.SpawnArasakaWave2();
          } else if this.m_badlandsWave == 2 {
            this.SpawnMaxTacNetWatchWave3();
          } else {
            this.m_badlandsWave = 0;
            this.m_badlandsNeedsRespawn = false;
            if IsDefined(fb) {
              fb.ShowOnscreenMessage("Arasaka, MaxTac & NetWatch neutralized", 4.0);
            }
          }
        }
      }
    }

    // B. Sunset Motel Room 101 Prototype Immunoblocker Stash (save/reload recovery & strict 3D pickup)
    if qs.GetFact(EdgerunnersFacts.OverridePickedUp()) == 0
      && qs.GetFact(EdgerunnersFacts.SmasherAttempted()) == 0
      && (this.m_hasContainerPos || qs.GetFact(EdgerunnersFacts.BadlandsGauntletCleared()) == 1) {
      keepRunning = true;
      let distRoom101: Float = Vector4.Distance2D(vPos, EdgerunnersConfig.BadlandsContainerPosition());
      if this.m_hasTrackedLoot && distRoom101 > EdgerunnersConfig.Room101StashDespawnRadius() {
        this.m_hasTrackedLoot = false;
      } else if qs.GetFact(EdgerunnersFacts.BadlandsGauntletCleared()) == 1
        && !this.m_hasTrackedLoot
        && distRoom101 <= EdgerunnersConfig.Room101StashSpawnRadius() {
        this.SpawnRoom101ImmunoblockerStash();
      }
      if this.m_hasContainerPos {
        let distCache: Float = Vector4.Distance(vPos, this.m_containerPos);
        let scannerOn: Bool = this.IsKiroshiScannerActive(player);
        if scannerOn && distCache <= EdgerunnersConfig.BadlandsContainerScanRadius() {
          this.m_kiroshiDetected = true;
          if !this.m_kiroshiNotified && IsDefined(fb) {
            this.m_kiroshiNotified = true;
            fb.ShowOnscreenMessage("[KIROSHI] PROTOTYPE IMMUNOBLOCKER STASH DETECTED IN ROOM 102", 3.5);
          }
        }
        // Detect real [F] loot pickup strictly via TransactionSystem quantity delta (no proximity auto-pickup).
        if this.m_hasTrackedLoot {
          let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(gi);
          if IsDefined(ts) {
            if ts.GetItemQuantity(player, this.m_trackedLootItemID) > this.m_baselineLootQty {
              let daemonTdbid: TweakDBID = t"Items.Edgerunners2076_ApexCounterICEDaemon";
              if IsDefined(TweakDBInterface.GetItemRecord(daemonTdbid)) {
                let daemonID: ItemID = ItemID.FromTDBID(daemonTdbid);
                if ts.GetItemQuantity(player, daemonID) <= 0 {
                  ts.GiveItem(player, daemonID, 1);
                }
              }
              this.LootUnmarkedCache();
            }
          }
        }
      }
    } else if this.m_hasOptionalLootMappin {
      this.UnregisterOptionalLootMappin();
    }

    if qs.GetFact(EdgerunnersFacts.BadlandsExtractionActive()) == 1 {
      keepRunning = true;
      if this.m_hasExitPos && Vector4.Distance(vPos, this.m_exitZonePos) <= 9.0 {
        stateSys.CompleteBadlandsExtraction();
      }
    } else if this.m_hasExitMappin {
      this.UnregisterExitMappin();
      if this.m_badlandsWave == 4 {
        this.m_badlandsWave = 0;
      }
    }

    // C. In-World Downed Ally Rescue (<= 3.2m proximity to live downed Panam or Mitch)
    if IsDefined(mortSys) && IsDefined(castSys) {
      if qs.GetFact(EdgerunnersFacts.PanamDowned()) == 1 {
        keepRunning = true;
        let panam: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Panam);
        if IsDefined(panam) && Vector4.Distance(vPos, panam.GetWorldPosition()) <= 3.2 {
          mortSys.RescuePanam();
        }
      }
      if qs.GetFact(EdgerunnersFacts.MitchDowned()) == 1 {
        keepRunning = true;
        let mitch: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Mitch);
        if IsDefined(mitch) && Vector4.Distance(vPos, mitch.GetWorldPosition()) <= 3.2 {
          mortSys.RescueMitch();
        }
      }
    }

    // D. Corpo Plaza Limiter Override Payoff, Mid-Fight David Stabilization & Resolution
    if this.m_corpoPlazaActive && IsDefined(castSys) {
      keepRunning = true;
      let smasher: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Smasher);
      let liveDavid: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.David);

      if IsDefined(smasher) {
        this.m_smasherSeenInPlaza = true;
      }

      if qs.GetFact(EdgerunnersFacts.OverridePickedUp()) == 1 {
        this.ApplyLimiterOverrideBuffs(player, liveDavid);
      }

      if qs.GetFact(EdgerunnersFacts.DavidStabilized()) == 0
        && qs.GetFact(EdgerunnersFacts.DavidDead()) == 0
        && !this.m_davidStabilizeAttempted {
        let closeToDavid: Bool = IsDefined(liveDavid) && !liveDavid.IsDead() && Vector4.Distance(vPos, liveDavid.GetWorldPosition()) <= 2.8;
        if closeToDavid {
          this.m_davidStabilizeAttempted = true;
          stateSys.RequestDavidStabilization();
        }
      }

      let smasherHpPct: Float = castSys.GetLiveSmasherHealthPercent();
      let smasherDown: Bool = qs.GetFact(EdgerunnersFacts.SmasherDefeated()) == 1;
      if !smasherDown && IsDefined(smasher) {
        if smasher.IsDead()
          || ScriptedPuppet.IsDefeated(smasher)
          || StatusEffectSystem.ObjectHasStatusEffect(smasher, t"BaseStatusEffect.Defeated")
          || StatusEffectSystem.ObjectHasStatusEffect(smasher, t"BaseStatusEffect.InvulnerableAfterDefeated")
          || (smasherHpPct >= 0.0 && smasherHpPct <= 0.25) {
          smasherDown = true;
          if !smasher.IsDead() {
            smasher.SetIsDefeatMechanicActive(false);
            smasher.Kill(player, true, false);
          }
        }
      }

      let davidDeadNow: Bool = qs.GetFact(EdgerunnersFacts.DavidDead()) == 1
        || (IsDefined(liveDavid) && liveDavid.IsDead());

      if smasherDown {
        this.RemoveLimiterOverrideBuffs();
        this.ReleaseActiveMissionLock();
        this.m_corpoPlazaActive = false;
        this.m_smasherSeenInPlaza = false;
        this.m_corpoPlazaNeedsRespawn = false;
        stateSys.RecordSmasherDefeated();
        this.SyncEdgerunnersJournalStage();
      } else if davidDeadNow {
        if qs.GetFact(EdgerunnersFacts.DavidDead()) == 0 {
          stateSys.RecordDavidDeath();
        }
        this.RemoveLimiterOverrideBuffs();
        this.ReleaseActiveMissionLock();
        this.m_corpoPlazaActive = false;
        this.m_smasherSeenInPlaza = false;
        this.m_corpoPlazaNeedsRespawn = false;
        stateSys.RecordCorpoPlazaResolved();
        this.SyncEdgerunnersJournalStage();
      } else if this.m_smasherSeenInPlaza && Vector4.Distance(vPos, this.m_corpoPlazaCenter) > 120.0 {
        this.RemoveLimiterOverrideBuffs();
        this.ReleaseActiveMissionLock();
        castSys.DespawnAllCast();
        this.m_corpoPlazaActive = false;
        this.m_smasherSeenInPlaza = false;
        this.m_corpoPlazaNeedsRespawn = true;
        this.RefreshWorldProgressionWatches();
      }
    }

    // Periodic ~2.0s combat engagement refresh while Badlands Wave 1..3, Corpo Plaza, or Gas Station ambush is active.
    if (this.m_badlandsWave >= 1 && this.m_badlandsWave <= 3) || this.m_corpoPlazaActive || this.m_gasStationAmbushActive {
      this.m_engageRefreshTicks += 1;
      if this.m_engageRefreshTicks >= 4 {
        this.m_engageRefreshTicks = 0;
        this.CrossEngageEnemiesAndAllies();
      }
    } else {
      this.m_engageRefreshTicks = 0;
    }

    // D0a. Pre-Afterlife Arroyo West Maine Cyberpsycho Sighting
    if this.TickMainePsychoEncounter(vPos, player, qs, stateSys, castSys) {
      keepRunning = true;
    }

    // D0b. Pre-Afterlife All Foods Rebecca Fake Cyberpsycho Sighting
    if this.TickRebeccaAllFoodsEncounter(vPos, player, qs, stateSys, castSys, fb) {
      keepRunning = true;
    }

    // D0c. Pre-Afterlife Northside Construction Site NCPD Scanner Hustle (David, Rebecca & Lucy)
    if this.TickConstructionSiteEncounter(vPos, player, qs, stateSys, castSys, fb) {
      keepRunning = true;
    }

    // D0d. Pre-Afterlife Quadra Type-66 Revenge Ambush (Lucy + David when Rebecca died at All Foods)
    if this.TickRevengeAmbushEncounter(vPos, player, qs, stateSys, castSys, fb) {
      keepRunning = true;
    }

    // D1. In-World Afterlife NE Wall Kiwi Scrollable Conversation (Act 1 15 INT Branch)
    if qs.GetFact(EdgerunnersFacts.HoneypotExposed()) == 0
      && qs.GetFact(EdgerunnersFacts.KiwiBreachFailed()) == 0
      && qs.GetFact(EdgerunnersFacts.DavidDead()) == 0
      && qs.GetFact(EdgerunnersFacts.SmasherAttempted()) == 0
      && !this.m_spikedBdKnockoutActive
      && this.m_badlandsWave == 0
      && !this.m_corpoPlazaActive {
      keepRunning = true;
      let inAfterlife: Bool = this.IsPlayerInAfterlife();
      if inAfterlife {
        if this.m_actWaypointKind == 4 {
          this.UnregisterActWaypointMappin();
          this.SyncEdgerunnersJournalStage();
        }
      } else {
        if !this.m_hasActWaypointMappin {
          this.RegisterActWaypointMappin(4, "Afterlife", EdgerunnersConfig.AfterlifeFrontEntrancePosition());
          this.SyncEdgerunnersJournalStage();
        }
      }
      if !this.m_afterlifeKiwiSpawned && inAfterlife && IsDefined(castSys) {
        this.m_afterlifeKiwiSpawned = true;
        let boothPos: Vector4 = EdgerunnersConfig.AfterlifeKiwiBoothPosition();
        boothPos.Z = this.ProbeIndoorGroundZ(boothPos.X, boothPos.Y, boothPos.Z);
        let lookTarget: Vector4 = EdgerunnersConfig.AfterlifeKiwiBoothLookTarget();
        castSys.SpawnCastMemberAt(EdgerunnersCastRole.Kiwi, boothPos, lookTarget, false, true);
        this.ActivateEdgerunnersJournalQuest();
        this.SyncEdgerunnersJournalStage();
      }
      if this.m_afterlifeKiwiSpawned && IsDefined(castSys) {
        let liveKiwi: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Kiwi);
        if IsDefined(liveKiwi) && !liveKiwi.IsDead() {
          if !this.m_hasAfterlifeKiwiMappin {
            this.RegisterAfterlifeKiwiMappin(liveKiwi);
          }
          let playerPuppet: ref<PlayerPuppet> = player as PlayerPuppet;
          let inCombat: Bool = IsDefined(playerPuppet) && playerPuppet.IsInCombat();
          let distKiwi: Float = Vector4.Distance(vPos, liveKiwi.GetWorldPosition());
          if inAfterlife && !inCombat && distKiwi <= 4.2 {
            this.ShowAfterlifeKiwiPrompt(this.GetPlayerEffectiveIntelligence());
          } else if !inAfterlife || inCombat || distKiwi > 4.8 {
            this.ClearAfterlifeKiwiPrompt();
          }
        } else {
          this.ClearAfterlifeKiwiPrompt();
        }
      } else if !inAfterlife {
        this.ClearAfterlifeKiwiPrompt();
      }
    } else {
      this.ClearAfterlifeKiwiPrompt();
      if this.m_hasAfterlifeKiwiMappin {
        this.UnregisterAfterlifeKiwiMappin();
      }
    }

    // D1b. Optional Post-Badlands "Save Kiwi" Gas Station Dumpster Ambush & 2-Choice Offer
    let kiwiGasActive: Bool = qs.GetFact(EdgerunnersFacts.KiwiGasStationActive()) == 1;
    let kiwiSaved: Bool = qs.GetFact(EdgerunnersFacts.KiwiSaved()) == 1;
    let kiwiDead: Bool = qs.GetFact(EdgerunnersFacts.KiwiDead()) == 1;
    let kiwiDecided: Bool = qs.GetFact(EdgerunnersFacts.KiwiTrackerAccepted()) == 1 || qs.GetFact(EdgerunnersFacts.KiwiTrackerDeclined()) == 1;

    if kiwiGasActive && !kiwiDead && !kiwiSaved && !this.m_corpoPlazaActive {
      keepRunning = true;
      let dumpsterPos: Vector4 = EdgerunnersConfig.BadlandsGasStationDumpsterPosition();
      let distDumpster: Float = Vector4.Distance2D(vPos, dumpsterPos);
      if (this.m_gasStationAmbushSpawned || this.m_gasStationAmbushActive)
        && distDumpster > EdgerunnersConfig.GasStationKiwiDespawnRadius() {
        this.DespawnWaveEnemies();
        if IsDefined(castSys) {
          castSys.DespawnCastRole(EdgerunnersCastRole.Kiwi);
        }
        this.m_gasStationAmbushSpawned = false;
        this.m_gasStationAmbushActive = false;
        this.m_gasStationWraithsSpawned = 0;
      } else if !this.m_gasStationAmbushSpawned && IsDefined(castSys) {
        if distDumpster <= EdgerunnersConfig.GasStationKiwiTriggerRadius() {
          this.SpawnGasStationKiwiAmbush();
        }
      } else if this.m_gasStationAmbushActive && IsDefined(castSys) {
        let liveGasKiwi: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Kiwi);
        if IsDefined(liveGasKiwi) && liveGasKiwi.IsDead() {
          stateSys.RecordKiwiDeath();
        } else if this.m_gasStationWraithsSpawned == 0
          && ArraySize(this.m_pendingWaveRequests) == 0
          && this.GetRemainingWaveEnemies() == 0 {
          castSys.DespawnCastRole(EdgerunnersCastRole.Kiwi);
          this.m_gasStationAmbushSpawned = false;
          this.m_gasStationAmbushActive = false;
        } else if this.m_gasStationWraithsSpawned > 0
          && ArraySize(this.m_pendingWaveRequests) == 0
          && this.GetRemainingWaveEnemies() == 0
          && IsDefined(liveGasKiwi)
          && !liveGasKiwi.IsDead() {
          this.m_gasStationAmbushActive = false;
          stateSys.RecordKiwiSaved();
          this.UnregisterGasStationKiwiMappin();
          this.SendNativePhoneSms(
            "contacts/edgerunners_kiwi",
            "contacts/edgerunners_kiwi/kiwi_thread",
            "contacts/edgerunners_kiwi/kiwi_thread/msg_kiwi_saved_thanks"
          );
          this.SyncEdgerunnersJournalStage();
        }
      }
    } else if kiwiSaved && !kiwiDead && !kiwiDecided && !this.m_corpoPlazaActive && IsDefined(castSys) {
      keepRunning = true;
      let savedKiwi: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Kiwi);
      if IsDefined(savedKiwi) && !savedKiwi.IsDead() {
        let playerPuppet2: ref<PlayerPuppet> = player as PlayerPuppet;
        let inCombat2: Bool = IsDefined(playerPuppet2) && playerPuppet2.IsInCombat();
        let distSavedKiwi: Float = Vector4.Distance(vPos, savedKiwi.GetWorldPosition());
        if !inCombat2 && distSavedKiwi <= 2.8 {
          this.ShowGasStationKiwiPrompt();
        } else if inCombat2 || distSavedKiwi > 3.2 {
          this.ClearGasStationKiwiPrompt();
        }
      } else {
        this.ClearGasStationKiwiPrompt();
      }
    } else {
      this.ClearGasStationKiwiPrompt();
    }

    // D2. Seamless Zero-CET Act-to-Act World Proximity Auto-Launches
    let distBadlands: Float = Vector4.Distance2D(vPos, EdgerunnersConfig.BadlandsSpawnPosition());
    if this.m_corpoPlazaNeedsRespawn
      && !this.m_corpoPlazaActive
      && qs.GetFact(EdgerunnersFacts.CorpoPlazaResolved()) == 0
      && qs.GetFact(EdgerunnersFacts.SmasherDefeated()) == 0
      && qs.GetFact(EdgerunnersFacts.DavidDead()) == 0 {
      keepRunning = true;
      if Equals(this.m_pendingLaunchKind, EdgerunnersPendingLaunchKind.None)
        && Vector4.Distance(vPos, EdgerunnersConfig.CorpoPlazaCenterPosition()) <= 55.0 {
        this.m_corpoPlazaNeedsRespawn = false;
        if this.IsStaticTerrainStreamedAtPlayer(player) {
          this.LaunchCorpoPlazaEncounterNow();
        } else {
          this.QueuePendingLaunch(EdgerunnersPendingLaunchKind.CorpoPlaza);
        }
      }
    }
    if this.m_badlandsNeedsRespawn
      && this.m_badlandsWave == 0
      && !this.m_corpoPlazaActive
      && qs.GetFact(EdgerunnersFacts.SmasherAttempted()) == 0 {
      keepRunning = true;
      if Equals(this.m_pendingLaunchKind, EdgerunnersPendingLaunchKind.None)
        && distBadlands <= EdgerunnersConfig.BadlandsArrivalTriggerRadius() {
        this.m_badlandsNeedsRespawn = false;
        if this.IsStaticTerrainStreamedAtPlayer(player) {
          this.LaunchBadlandsDoubleGauntletNow();
        } else {
          this.QueuePendingLaunch(EdgerunnersPendingLaunchKind.BadlandsGauntlet);
        }
      }
    }
    if (qs.GetFact(EdgerunnersFacts.HoneypotExposed()) == 1 || qs.GetFact(EdgerunnersFacts.KiwiBreachFailed()) == 1)
      && qs.GetFact(EdgerunnersFacts.BadlandsGauntletCleared()) == 0
      && qs.GetFact(EdgerunnersFacts.SmasherAttempted()) == 0
      && this.m_badlandsWave == 0
      && !this.m_corpoPlazaActive
      && Equals(this.m_pendingLaunchKind, EdgerunnersPendingLaunchKind.None)
      && distBadlands <= EdgerunnersConfig.BadlandsArrivalTriggerRadius() {
      this.UnregisterActWaypointMappin();
      this.StartBadlandsDoubleGauntlet();
    } else if this.m_hasActWaypointMappin {
      keepRunning = true;
      if this.m_actWaypointKind == 1 && this.m_badlandsWave == 0 && Equals(this.m_pendingLaunchKind, EdgerunnersPendingLaunchKind.None) {
        if distBadlands <= EdgerunnersConfig.BadlandsArrivalTriggerRadius() {
          this.UnregisterActWaypointMappin();
          this.StartBadlandsDoubleGauntlet();
        }
      } else if this.m_actWaypointKind == 2 && !this.m_corpoPlazaActive && Equals(this.m_pendingLaunchKind, EdgerunnersPendingLaunchKind.None) {
        if qs.GetFact(EdgerunnersFacts.SmasherAttempted()) == 0 && qs.GetFact(EdgerunnersFacts.DavidDead()) == 0 && Vector4.Distance(vPos, EdgerunnersConfig.CorpoPlazaCenterPosition()) <= 55.0 {
          this.UnregisterActWaypointMappin();
          this.StartCorpoPlazaEncounter();
        }
      }
    }

    // E. Endgame Choice Monitors: Embers Elevator Trap (backup Z >= 13.5 inside lift) & Arasaka Tower Front Entrance/Vestibule Solo Trigger
    let directReaperAvailable: Bool = this.IsDirectReaperAvailable(qs);
    let embersTrapActive: Bool = this.IsEmbersTrapActive(qs);
    if directReaperAvailable || embersTrapActive {
      keepRunning = true;
      if embersTrapActive
        && !this.m_embersTrapTriggered
        && LiftDevice.IsPlayerInsideElevator(gi)
        && Vector4.Distance2D(vPos, EdgerunnersConfig.EmbersElevatorCenterPosition()) <= 3.0
        && vPos.Z >= 13.5 {
        this.TriggerEmbersElevatorTrap();
      }
      if directReaperAvailable
        && !this.m_corpoPlazaActive
        && !VehicleComponent.IsMountedToVehicle(gi, player.GetEntityID()) {
        if vPos.X >= -1454.0 && vPos.X <= -1437.0
          && vPos.Y >= 103.0 && vPos.Y <= 128.0
          && vPos.Z >= 11.0 && vPos.Z <= 21.0 {
          this.TriggerDirectReaperAssault();
        }
      }
    }

    if this.NeedsMikoshiMonitorActive(qs) {
      keepRunning = true;
      if this.NeedsMikoshiDoorFallback(qs) {
        this.TryOpenMikoshiDoorsFallback(gi, player);
      }
    }

    this.SyncHudTrackerIfChanged();
    if keepRunning {
      this.ScheduleNextMonitorTick();
    }
  }

  public func ResetEndgameTrapState() -> Void {
    this.m_embersTrapTriggered = false;
  }

  private const func IsPlayerInArasakaTowerNest(gi: GameInstance) -> Bool {
    let prevSys: ref<PreventionSystem> = GameInstance.GetScriptableSystemsContainer(gi).Get(n"PreventionSystem") as PreventionSystem;
    if IsDefined(prevSys) {
      let d: wref<District> = prevSys.GetCurrentDistrict();
      if IsDefined(d) && IsDefined(d.GetDistrictRecord()) {
        return Equals(d.GetDistrictRecord().EnumName(), "CorpoPlaza_ArasakaTowerNest");
      }
    }
    return false;
  }

  private const func NeedsMikoshiMonitorActive(qs: ref<QuestsSystem>) -> Bool {
    return IsDefined(qs)
      && qs.GetFact(EdgerunnersFacts.SmasherDefeated()) == 1
      && qs.GetFact(n"q115_done") == 0
      && qs.GetFact(n"q115_did_it_solo") == 0
      && (qs.GetFact(n"q116_smasher_defeated") == 1
        || qs.GetFact(EdgerunnersFacts.TriggerDirectReaper()) >= 1);
  }

  private const func NeedsMikoshiDoorFallback(qs: ref<QuestsSystem>) -> Bool {
    return IsDefined(qs)
      && qs.GetFact(EdgerunnersFacts.SmasherDefeated()) == 1
      && qs.GetFact(n"q116_smasher_defeated") == 1
      && qs.GetFact(n"q115_done") == 0
      && qs.GetFact(n"q115_did_it_solo") == 0;
  }

  private func TryOpenMikoshiDoorsFallback(gi: GameInstance, player: ref<GameObject>) -> Void {
    this.TryForceOpenDoorByNodeRef(gi, "#q116_dvc_mikoshi_room_door");
    this.TryForceOpenDoorByNodeRef(gi, "#q116_dvc_smasher_lockdown_gate_002");
    this.TryForceOpenDoorByNodeRef(gi, "#q116_dvc_smasher_lockdown_gate");
    this.TryForceOpenDoorByNodeRef(gi, "#q116_dvc_gate_netrunner_basement_03");
    this.TryForceOpenDoorByNodeRef(gi, "#q115_netrunner_nest_big_door_001");

    if !IsDefined(player) || !this.IsPlayerInArasakaTowerNest(gi) {
      return;
    }

    let ts: ref<TargetingSystem> = GameInstance.GetTargetingSystem(gi);
    if !IsDefined(ts) {
      return;
    }
    let query: TargetSearchQuery = TSQ_ALL();
    query.testedSet = TargetingSet.Complete;
    query.searchFilter = TSF_Any(TSFMV.Obj_Device);
    query.maxDistance = 18.0;
    query.filterObjectByDistance = true;
    query.includeSecondaryTargets = true;
    query.ignoreInstigator = true;
    let parts: array<TS_TargetPartInfo>;
    ts.GetTargetParts(player, query, parts);

    let seenIds: array<EntityID>;
    let i: Int32 = 0;
    while i < ArraySize(parts) {
      let comp: ref<TargetingComponent> = TS_TargetPartInfo.GetComponent(parts[i]);
      if IsDefined(comp) {
        let door: ref<Door> = comp.GetEntity() as Door;
        if IsDefined(door) {
          let eid: EntityID = door.GetEntityID();
          if !ArrayContains(seenIds, eid) {
            ArrayPush(seenIds, eid);
            this.ForceOpenDoorHard(gi, door, "ProximityDoor");
          }
        }
      }
      i += 1;
    }
  }

  private func TryForceOpenDoorByNodeRef(gi: GameInstance, nodeRefStr: String) -> Void {
    let emptyNames: array<CName>;
    let entRef: EntityReference = CreateEntityReference(nodeRefStr, emptyNames);
    let globalRef: GlobalNodeRef = ResolveNodeRef(entRef.reference, Cast<GlobalNodeRef>(GlobalNodeID.GetRoot()));
    if !GlobalNodeRef.IsDefined(globalRef) {
      return;
    }
    let door: ref<Door> = GameInstance.FindEntityByID(gi, Cast<EntityID>(globalRef)) as Door;
    if !IsDefined(door) {
      return;
    }
    this.ForceOpenDoorHard(gi, door, nodeRefStr);
  }

  private func ForceOpenDoorHard(gi: GameInstance, door: ref<Door>, label: String) -> Void {
    let doorPS: ref<DoorControllerPS> = door.GetDevicePS();
    if !IsDefined(doorPS) {
      return;
    }
    if doorPS.IsOpen() && !doorPS.IsSealed() && !doorPS.IsLocked() && !doorPS.IsDisabled() && !doorPS.IsUnpowered() {
      return;
    }

    let psSys: ref<GamePersistencySystem> = GameInstance.GetPersistencySystem(gi);
    if !IsDefined(psSys) {
      return;
    }

    let closeEvt: ref<SetCloseItself> = new SetCloseItself();
    closeEvt.automaticallyClosesItself = false;
    door.QueueEvent(closeEvt);

    let typeEvt: ref<SetDoorType> = new SetDoorType();
    typeEvt.doorTypeSideOne = EDoorType.AUTOMATIC;
    typeEvt.doorTypeSideTwo = EDoorType.AUTOMATIC;
    door.QueueEvent(typeEvt);

    if doorPS.IsDisabled() || doorPS.IsUnpowered() {
      let forceOnEvt: ref<QuestForceON> = new QuestForceON();
      forceOnEvt.clearanceLevel = DefaultActionsParametersHolder.GetQuestClearance();
      forceOnEvt.SetUp(doorPS);
      forceOnEvt.SetProperties();
      psSys.QueuePSDeviceEvent(forceOnEvt);

      let setOnEvt: ref<SetDeviceON> = new SetDeviceON();
      setOnEvt.clearanceLevel = DefaultActionsParametersHolder.GetQuestClearance();
      setOnEvt.SetUp(doorPS);
      setOnEvt.SetProperties();
      psSys.QueuePSDeviceEvent(setOnEvt);
    }

    let unsealEvt: ref<QuestForceUnseal> = new QuestForceUnseal();
    unsealEvt.clearanceLevel = DefaultActionsParametersHolder.GetQuestClearance();
    unsealEvt.SetUp(doorPS);
    unsealEvt.SetProperties();
    psSys.QueuePSDeviceEvent(unsealEvt);

    let unlockEvt: ref<QuestForceUnlock> = new QuestForceUnlock();
    unlockEvt.clearanceLevel = DefaultActionsParametersHolder.GetQuestClearance();
    unlockEvt.SetUp(doorPS);
    unlockEvt.SetProperties();
    psSys.QueuePSDeviceEvent(unlockEvt);

    let questOpenEvt: ref<QuestForceOpen> = new QuestForceOpen();
    questOpenEvt.clearanceLevel = DefaultActionsParametersHolder.GetQuestClearance();
    questOpenEvt.SetUp(doorPS);
    questOpenEvt.SetProperties();
    psSys.QueuePSDeviceEvent(questOpenEvt);

    let forceOpenEvt: ref<ForceOpen> = new ForceOpen();
    forceOpenEvt.clearanceLevel = DefaultActionsParametersHolder.GetQuestClearance();
    forceOpenEvt.SetUp(doorPS);
    forceOpenEvt.SetProperties();
    psSys.QueuePSDeviceEvent(forceOpenEvt);

    let dp: Vector4 = door.GetWorldPosition();
    FTLog(s"[Edgerunners2076] Mikoshi ForceOpenDoorHard label=\(label) eid=\(EntityID.ToDebugString(door.GetEntityID())) pos=(\(dp.X), \(dp.Y), \(dp.Z)) isOpen=\(doorPS.IsOpen()) isLocked=\(doorPS.IsLocked()) isSealed=\(doorPS.IsSealed()) isDisabled=\(doorPS.IsDisabled()) isUnpowered=\(doorPS.IsUnpowered()) doorType=\(doorPS.GetDoorType())");
  }

  private func EnsureStormArasakaObjectiveActive() -> Void {
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(this.GetGameInstance());
    if !IsDefined(jm) {
      return;
    }
    let objPath: String = "quests/meta/02_sickness/q115/02b_storm_arasaka_tower";
    let pinPath: String = "quests/meta/02_sickness/q115/02b_storm_arasaka_tower/pin_storm_arasaka_tower";
    let objEntry: wref<JournalEntry> = jm.GetEntryByString(objPath, "gameJournalQuestObjective");
    if IsDefined(objEntry) && !Equals(jm.GetEntryState(objEntry), gameJournalEntryState.Active) {
      jm.ChangeEntryState(objPath, "gameJournalQuestObjective", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
    }
    let pinEntry: wref<JournalEntry> = jm.GetEntryByString(pinPath, "gameJournalQuestMapPin");
    if IsDefined(pinEntry) && !Equals(jm.GetEntryState(pinEntry), gameJournalEntryState.Active) {
      jm.ChangeEntryState(pinPath, "gameJournalQuestMapPin", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
    }
  }

  private func ArmEndgameChoiceAfterCompletion(showCompletionToast: Bool) -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    this.RestoreNocturneOp55N1();
    if IsDefined(qs) && qs.GetFact(EdgerunnersFacts.TriggerDirectReaper()) == 0 {
      qs.SetFact(EdgerunnersFacts.DevilTrapArmed(), 1);
      if this.IsDirectReaperAvailable(qs) {
        this.EnsureStormArasakaObjectiveActive();
      }
      this.EnsureMonitorRunning();
    }
    if showCompletionToast {
      let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
      if IsDefined(fb) {
        fb.ShowOnscreenMessage("Edgerunners 2076 — Completed", 5.5);
      }
    }
  }

  public const func IsEmbersTrapActive(qs: ref<QuestsSystem>) -> Bool {
    return IsDefined(qs)
      && qs.GetFact(EdgerunnersFacts.TriggerDirectReaper()) == 0
      && qs.GetFact(n"q115_done") == 0;
  }

  public func TriggerEmbersElevatorTrap() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if !IsDefined(qs) || !this.IsEmbersTrapActive(qs) || this.m_embersTrapTriggered {
      return;
    }
    this.m_embersTrapTriggered = true;
    FTLog("[Edgerunners2076] TriggerEmbersElevatorTrap: Arasaka security override engaged in Embers elevator.");
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if IsDefined(fb) {
      fb.StartFaradayNetrunnerTraceSequence();
    }
  }

  private const func NeedsDirectReaperRecovery(qs: ref<QuestsSystem>) -> Bool {
    return IsDefined(qs)
      && qs.GetFact(EdgerunnersFacts.TriggerDirectReaper()) == 1
      && qs.GetFact(n"im_sorry_little_one") == 0
      && qs.GetFact(n"q115_done") == 0;
  }

  public const func IsDirectReaperAvailable(qs: ref<QuestsSystem>) -> Bool {
    if !IsDefined(qs) || qs.GetFact(n"q115_done") != 0 {
      return false;
    }
    if qs.GetFact(EdgerunnersFacts.TriggerDirectReaper()) != 0 && !this.NeedsDirectReaperRecovery(qs) {
      return false;
    }
    if qs.GetFact(n"q115_active") == 1 {
      return true;
    }
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(this.GetGameInstance());
    if !IsDefined(jm) {
      return false;
    }
    let phaseEntry: wref<JournalEntry> = jm.GetEntryByString("quests/meta/02_sickness/q115", "gameJournalQuestPhase");
    if IsDefined(phaseEntry) && Equals(jm.GetEntryState(phaseEntry), gameJournalEntryState.Active) {
      return true;
    }
    let hanakoEntry: wref<JournalEntry> = jm.GetEntryByString("quests/meta/02_sickness/q115/02_meet_hanako", "gameJournalQuestObjective");
    return IsDefined(hanakoEntry) && Equals(jm.GetEntryState(hanakoEntry), gameJournalEntryState.Active);
  }

  private func SendNativePhoneSms(contactPath: String, convPath: String, msgPath: String) -> Bool {
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(this.GetGameInstance());
    if !IsDefined(jm) {
      return false;
    }
    let msgEntry: wref<JournalEntry> = jm.GetEntryByString(msgPath, "gameJournalPhoneMessage");
    if !IsDefined(msgEntry) {
      return false;
    }
    if Equals(jm.GetEntryState(msgEntry), gameJournalEntryState.Active) {
      return false;
    }
    jm.ChangeEntryState(contactPath, "gameJournalContact", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
    jm.ChangeEntryState(convPath, "gameJournalPhoneConversation", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
    jm.ChangeEntryState(msgPath, "gameJournalPhoneMessage", gameJournalEntryState.Active, JournalNotifyOption.Notify);
    return true;
  }

  public func TriggerDirectReaperAssault() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if !IsDefined(qs) || !this.IsDirectReaperAvailable(qs) {
      return;
    }
    if qs.GetFact(EdgerunnersFacts.NocturneDisabled()) == 1 {
      this.RestoreNocturneOp55N1();
    }
    qs.SetFact(n"q115_test_def_solo", 1);
    qs.SetFact(EdgerunnersFacts.TriggerDirectReaper(), 1);
    qs.SetFact(n"im_sorry_little_one", 1);
    qs.SetFact(EdgerunnersFacts.DevilTrapArmed(), 0);
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    if IsDefined(jm) {
      let objPath: String = "quests/meta/02_sickness/q115/02b_storm_arasaka_tower";
      let pinPath: String = "quests/meta/02_sickness/q115/02b_storm_arasaka_tower/pin_storm_arasaka_tower";
      let objEntry: wref<JournalEntry> = jm.GetEntryByString(objPath, "gameJournalQuestObjective");
      if IsDefined(objEntry) {
        jm.ChangeEntryState(objPath, "gameJournalQuestObjective", gameJournalEntryState.Succeeded, JournalNotifyOption.DoNotNotify);
      }
      let pinEntry: wref<JournalEntry> = jm.GetEntryByString(pinPath, "gameJournalQuestMapPin");
      if IsDefined(pinEntry) {
        jm.ChangeEntryState(pinPath, "gameJournalQuestMapPin", gameJournalEntryState.Succeeded, JournalNotifyOption.DoNotNotify);
      }
      let hanakoPath: String = "quests/meta/02_sickness/q115/02_meet_hanako";
      let hanakoEntry: wref<JournalEntry> = jm.GetEntryByString(hanakoPath, "gameJournalQuestObjective");
      if IsDefined(hanakoEntry) && Equals(jm.GetEntryState(hanakoEntry), gameJournalEntryState.Active) {
        jm.ChangeEntryState(hanakoPath, "gameJournalQuestObjective", gameJournalEntryState.Inactive, JournalNotifyOption.DoNotNotify);
      }
    }
    if this.NeedsMikoshiMonitorActive(qs) {
      this.EnsureMonitorRunning();
    }
    FTLog("[Edgerunners2076] TriggerDirectReaperAssault: launched direct Arasaka Tower solo assault (q115_test_def_solo=1, edgerunners_trigger_direct_reaper=1, im_sorry_little_one=1).");
  }

  public func CancelFaradaySmsTimers() -> Void {
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
    if this.m_falcoLooseEndsSmsDelayID != GetInvalidDelayID() {
      if IsDefined(ds) {
        ds.CancelCallback(this.m_falcoLooseEndsSmsDelayID);
      }
      this.m_falcoLooseEndsSmsDelayID = GetInvalidDelayID();
    }
  }

  public func OnDavidDied() -> Void {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGameInstance());
    if IsDefined(qs)
      && (qs.GetFact(EdgerunnersFacts.HoneypotExposed()) == 1 || qs.GetFact(EdgerunnersFacts.KiwiBreachFailed()) == 1)
      && qs.GetFact(EdgerunnersFacts.FaradaySmsSent()) == 0 {
      this.TriggerFaradayBlackmailSmsNow();
    }
    this.RefreshWorldProgressionWatches();
  }

  public func OnDavidCountdownExpired() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    if this.m_actWaypointKind == 2 {
      this.UnregisterActWaypointMappin();
    }
    if IsDefined(jm) {
      let objPath: String = "quests/side_quest/edgerunners_2076/phase_main/04_corpo_plaza";
      let objEntry: wref<JournalEntry> = jm.GetEntryByString(objPath, "gameJournalQuestObjective");
      if IsDefined(objEntry) && !Equals(jm.GetEntryState(objEntry), gameJournalEntryState.Failed) {
        jm.ChangeEntryState(objPath, "gameJournalQuestObjective", gameJournalEntryState.Failed, JournalNotifyOption.Notify);
      }
      let pinPath: String = s"\(objPath)/pin_corpo_plaza";
      let pinEntry: wref<JournalEntry> = jm.GetEntryByString(pinPath, "gameJournalQuestMapPin");
      if IsDefined(pinEntry) {
        jm.ChangeEntryState(pinPath, "gameJournalQuestMapPin", gameJournalEntryState.Inactive, JournalNotifyOption.DoNotNotify);
      }
    }
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
    if IsDefined(ds) {
      if this.m_falcoLooseEndsSmsDelayID != GetInvalidDelayID() {
        ds.CancelCallback(this.m_falcoLooseEndsSmsDelayID);
      }
      this.m_falcoLooseEndsSmsDelayID = ds.DelayCallback(
        EdgerunnersFalcoLooseEndsSmsCallback.Create(this),
        2.5,
        false
      );
    } else {
      this.OnFalcoLooseEndsSmsTick();
    }
    this.RefreshWorldProgressionWatches();
    this.SyncEdgerunnersJournalStage();
    this.SyncHudTrackerIfChanged();
  }

  public func OnFalcoLooseEndsSmsTick() -> Void {
    this.m_falcoLooseEndsSmsDelayID = GetInvalidDelayID();
    if this.SendNativePhoneSms(
      "contacts/edgerunners_falco",
      "contacts/edgerunners_falco/falco_loose_ends",
      "contacts/edgerunners_falco/falco_loose_ends/msg_falco_david_lost"
    ) {
      FTLog("[Edgerunners2076] OnFalcoLooseEndsSmsTick: activated Falco loose-ends SMS.");
    }
  }

  public func TriggerFaradayBlackmailSmsNow() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if !IsDefined(jm) {
      return;
    }

    jm.ChangeEntryState("contacts/edgerunners_faraday", "gameJournalContact", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
    jm.ChangeEntryState("contacts/edgerunners_faraday/faraday_blackmail", "gameJournalPhoneConversation", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
    jm.ChangeEntryState("contacts/edgerunners_faraday/faraday_blackmail/ch_faraday_reply", "gameJournalPhoneChoiceGroup", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
    jm.ChangeEntryState("contacts/edgerunners_faraday/faraday_blackmail/ch_faraday_reply/reply_think", "gameJournalPhoneChoiceEntry", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
    jm.ChangeEntryState("contacts/edgerunners_faraday/faraday_blackmail/ch_faraday_reply/reply_no_choice", "gameJournalPhoneChoiceEntry", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
    jm.ChangeEntryState("contacts/edgerunners_faraday/faraday_blackmail/ch_faraday_reply/reply_block", "gameJournalPhoneChoiceEntry", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
    jm.ChangeEntryState("contacts/edgerunners_faraday/faraday_blackmail/msg_faraday_threat", "gameJournalPhoneMessage", gameJournalEntryState.Active, JournalNotifyOption.Notify);

    if IsDefined(stateSys) {
      stateSys.RecordFaradaySmsSent();
    }
    FTLog("[Edgerunners2076] TriggerFaradayBlackmailSmsNow: activated Faraday blackmail SMS with 3 native replies.");
  }

  public func OnFaradaySmsReplySelected(replyId: String) -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);

    if Equals(replyId, "reply_block") {
      if IsDefined(stateSys) {
        stateSys.RecordFaradayReply(3);
      }
      if IsDefined(fb) {
        fb.ShowOnscreenMessage("Unknown number blocked", 3.5);
      }
      FTLog("[Edgerunners2076] Faraday SMS reply: BLOCK NUMBER (safe).");
      return;
    }

    if Equals(replyId, "reply_think") || Equals(replyId, "reply_no_choice") {
      if IsDefined(stateSys) {
        stateSys.RecordFaradayReply(Equals(replyId, "reply_think") ? 1 : 2);
      }
      FTLog(s"[Edgerunners2076] Faraday SMS reply: \(replyId) (narrative-only, non-lethal).");
    }
  }

  public func ForceClosePhoneAndModalUI() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let bbSys: ref<BlackboardSystem> = GameInstance.GetBlackboardSystem(gi);
    let uiSys: ref<UISystem> = GameInstance.GetUISystem(gi);

    if IsDefined(bbSys) {
      let comDefs: ref<UI_ComDeviceDef> = GetAllBlackboardDefs().UI_ComDevice;
      let comBB: ref<IBlackboard> = bbSys.Get(comDefs);
      if IsDefined(comBB) {
        comBB.SetBool(comDefs.ContactsActive, false, true);
        comBB.SetBool(comDefs.SmsMessengerActive, false, true);
        comBB.SetBool(comDefs.isDisplayingMessage, false, true);
      }
      let gdDefs: ref<UIGameDataDef> = GetAllBlackboardDefs().UIGameData;
      let gdBB: ref<IBlackboard> = bbSys.Get(gdDefs);
      if IsDefined(gdBB) && gdBB.GetBool(gdDefs.Popup_IsModal) && IsDefined(uiSys) {
        uiSys.PopGameContext(UIGameContext.ModalPopup, true);
        uiSys.RestorePreviousVisualState(n"inkModalPopupState");
      }
    }

    if IsDefined(player) {
      player.QueueEvent(new RequestSmsMessagerCloseEvent());
      player.QueueEvent(new CloseSmsMessengerEvent());
      player.QueueEvent(new ForceCloseHubMenuEvent());
      TimeDilationHelper.SetTimeDilationWithProfile(player, "radialMenu", false, false);
    }
    if IsDefined(uiSys) {
      uiSys.QueueEvent(new RequestSmsMessagerCloseEvent());
      uiSys.QueueEvent(new CloseSmsMessengerEvent());
      uiSys.QueueEvent(new ForceCloseHubMenuEvent());
    }

    let ts: ref<TimeSystem> = GameInstance.GetTimeSystem(gi);
    if IsDefined(ts) {
      ts.UnsetTimeDilation(n"radial");
      ts.UnsetTimeDilation(n"hubMenu");
    }
  }

  // ---------------------------------------------------------------------------
  // 8. CET Status Readout Helpers
  // ---------------------------------------------------------------------------

  public const func GetActiveWaveIndex() -> Int32 {
    return this.m_badlandsWave;
  }

  public const func GetRemainingWaveEnemies() -> Int32 {
    return this.CountAliveWaveEnemies() + ArraySize(this.m_pendingWaveRequests);
  }

  public const func GetDistanceToCacheMeters() -> Int32 {
    if !this.m_hasContainerPos {
      return -1;
    }
    let player: ref<GameObject> = this.GetLocalPlayer();
    if !IsDefined(player) {
      return -1;
    }
    return RoundF(Vector4.Distance(player.GetWorldPosition(), this.m_containerPos));
  }

  public const func GetDistanceToExitMeters() -> Int32 {
    if !this.m_hasExitPos {
      return -1;
    }
    let player: ref<GameObject> = this.GetLocalPlayer();
    if !IsDefined(player) {
      return -1;
    }
    return RoundF(Vector4.Distance(player.GetWorldPosition(), this.m_exitZonePos));
  }

  public const func IsKiroshiCacheDetected() -> Bool {
    return this.m_kiroshiDetected;
  }

  public const func IsOverrideBuffActive() -> Bool {
    return this.m_overrideBuffActive;
  }

  public const func IsCorpoPlazaActive() -> Bool {
    return this.m_corpoPlazaActive;
  }

  public const func IsGasStationAmbushRunning() -> Bool {
    return this.m_gasStationAmbushActive;
  }

  public static func IsGasStationAmbushActive(gi: GameInstance) -> Bool {
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
    return IsDefined(encSys) && encSys.IsGasStationAmbushRunning();
  }

  public const func IsBadlandsInitialAggroWindowActive() -> Bool {
    if this.m_badlandsWave < 1 || this.m_badlandsWave > 3 {
      return false;
    }
    let simTime: Float = EngineTime.ToFloat(GameInstance.GetSimTime(this.GetGameInstance()));
    return this.m_badlandsLaunchSimTime >= 0.0 && (simTime - this.m_badlandsLaunchSimTime) <= 10.0;
  }

  public static func IsBadlandsInitialAggroWindow(gi: GameInstance) -> Bool {
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
    return IsDefined(encSys) && encSys.IsBadlandsInitialAggroWindowActive();
  }

  public const func IsMissionLocked() -> Bool {
    return this.m_missionLocked;
  }

  public static func ShouldBlockIncomingPhoneCall(request: ref<questTriggerCallRequest>) -> Bool {
    if !IsDefined(request) || Equals(request.callPhase, questPhoneCallPhase.EndCall) {
      return false;
    }
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(GetGameInstance());
    return IsDefined(encSys) && encSys.IsMissionLocked();
  }

  public func OnBadlandsExtractionFinished(timedOut: Bool) -> Void {
    this.ReleaseActiveMissionLock();
    this.UnregisterExitMappin();
    this.UnregisterOptionalLootMappin();
    this.m_badlandsWave = 0;
    this.m_badlandsNeedsRespawn = false;

    let gi: GameInstance = this.GetGameInstance();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    if IsDefined(castSys) {
      castSys.DespawnAllCast();
    }
    if !timedOut {
      let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
      if IsDefined(fb) {
        fb.ShowOnscreenMessage("EXTRACTION COMPLETE — PROCEED TO CORPO PLAZA TO INTERCEPT ADAM SMASHER", 5.5);
      }
      // Schedule optional panicked Kiwi SMS ~2.5s after Badlands ambush completes (only if V inspected shard).
      let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
      if IsDefined(qs)
        && qs.GetFact(EdgerunnersFacts.HoneypotExposed()) == 1
        && qs.GetFact(EdgerunnersFacts.KiwiDead()) == 0
        && qs.GetFact(EdgerunnersFacts.KiwiSaved()) == 0
        && qs.GetFact(EdgerunnersFacts.KiwiTrackerAccepted()) == 0
        && qs.GetFact(EdgerunnersFacts.KiwiTrackerDeclined()) == 0 {
        this.CancelKiwiSosSmsTimer();
        let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
        if IsDefined(ds) {
          this.m_kiwiSosSmsDelayID = ds.DelayCallback(
            EdgerunnersKiwiSosSmsCallback.Create(this),
            2.5,
            false
          );
        }
      }
    }
    this.RefreshWorldProgressionWatches();
  }

  public func OnKiwiSosSmsTick() -> Void {
    this.m_kiwiSosSmsDelayID = GetInvalidDelayID();
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if !IsDefined(qs) || !IsDefined(stateSys) {
      return;
    }
    if (qs.GetFact(EdgerunnersFacts.HoneypotExposed()) == 0 && qs.GetFact(EdgerunnersFacts.KiwiBreachFailed()) == 0)
      || qs.GetFact(EdgerunnersFacts.KiwiDead()) == 1
      || qs.GetFact(EdgerunnersFacts.KiwiSaved()) == 1 {
      return;
    }
    stateSys.RecordKiwiGasStationActive();
    this.RegisterGasStationDumpsterMappin();
    this.SendNativePhoneSms(
      "contacts/edgerunners_kiwi",
      "contacts/edgerunners_kiwi/kiwi_thread",
      "contacts/edgerunners_kiwi/kiwi_thread/msg_kiwi_gas_sos"
    );
    this.SyncEdgerunnersJournalStage();
    this.EnsureMonitorRunning();
  }

  private func SpawnGasStationKiwiAmbush() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    if !IsDefined(castSys) {
      return;
    }
    this.DespawnWaveEnemies();
    castSys.DespawnCastRole(EdgerunnersCastRole.Kiwi);
    this.m_gasStationWraithsSpawned = 0;

    let kiwiPos: Vector4 = EdgerunnersConfig.BadlandsGasStationKiwiPosition();
    kiwiPos.Z = this.ProbeBoundedGroundZ(kiwiPos.X, kiwiPos.Y, kiwiPos.Z);
    let w1Pos: Vector4 = EdgerunnersConfig.BadlandsGasStationWraithPos1();
    w1Pos.Z = this.ProbeBoundedGroundZ(w1Pos.X, w1Pos.Y, w1Pos.Z);
    let w2Pos: Vector4 = EdgerunnersConfig.BadlandsGasStationWraithPos2();
    w2Pos.Z = this.ProbeBoundedGroundZ(w2Pos.X, w2Pos.Y, w2Pos.Z);

    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if IsDefined(stateSys) {
      castSys.SetNextKiwiHealthPercent(stateSys.FreezeKiwiCountdownForGasStation());
    }

    castSys.SpawnCastMemberAt(EdgerunnersCastRole.Kiwi, kiwiPos, w1Pos, false);

    let smgRec: TweakDBID = IsDefined(TweakDBInterface.GetCharacterRecord(t"Character.Edgerunners2076_Wraith_SMG"))
      ? t"Character.Edgerunners2076_Wraith_SMG"
      : t"Character.wraiths_grunt2_ranged2_pulsar_ma";
    let rifleRec: TweakDBID = IsDefined(TweakDBInterface.GetCharacterRecord(t"Character.Edgerunners2076_Wraith_Rifle"))
      ? t"Character.Edgerunners2076_Wraith_Rifle"
      : t"Character.wraiths_grunt2_ranged2_copperhead_wa";

    this.SpawnWaveUnitAtWorldPos(smgRec, w1Pos, kiwiPos);
    this.SpawnWaveUnitAtWorldPos(rifleRec, w2Pos, kiwiPos);

    if ArraySize(this.m_pendingWaveRequests) > 0 {
      this.m_gasStationAmbushSpawned = true;
      this.m_gasStationAmbushActive = true;
      this.SyncHudTrackerIfChanged();
      this.DebugLog("Spawned Badlands gas station Save Kiwi ambush (mortal Kiwi + 2 Wraith goons).");
    } else {
      castSys.DespawnCastRole(EdgerunnersCastRole.Kiwi);
      this.m_gasStationAmbushSpawned = false;
      this.m_gasStationAmbushActive = false;
      this.DebugLog("Gas station Wraith RequestUnitSpawn returned 0 pending requests; will retry on next monitor tick.");
    }
  }

  public func OnKiwiDiedInGasStationAmbush() -> Void {
    this.m_gasStationAmbushActive = false;
    this.ClearGasStationKiwiPrompt();
    this.UnregisterGasStationKiwiMappin();
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(this.GetGameInstance());
    if IsDefined(fb) {
      fb.ShowWarningBanner("KIWI KIA — OPTIONAL OBJECTIVE FAILED (PROCEED TO CORPO PLAZA)", 5.0, SimpleMessageType.Negative, true);
    }
    this.SyncEdgerunnersJournalStage();
  }

  public func OnKiwiCountdownExpired() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    this.m_gasStationAmbushActive = false;
    this.ClearGasStationKiwiPrompt();
    this.UnregisterGasStationKiwiMappin();
    if IsDefined(jm) {
      let objPath: String = "quests/side_quest/edgerunners_2076/phase_main/03b_save_kiwi";
      let objEntry: wref<JournalEntry> = jm.GetEntryByString(objPath, "gameJournalQuestObjective");
      if IsDefined(objEntry) && !Equals(jm.GetEntryState(objEntry), gameJournalEntryState.Failed) {
        jm.ChangeEntryState(objPath, "gameJournalQuestObjective", gameJournalEntryState.Failed, JournalNotifyOption.Notify);
      }
      let pinPath: String = s"\(objPath)/pin_save_kiwi";
      let pinEntry: wref<JournalEntry> = jm.GetEntryByString(pinPath, "gameJournalQuestMapPin");
      if IsDefined(pinEntry) {
        jm.ChangeEntryState(pinPath, "gameJournalQuestMapPin", gameJournalEntryState.Inactive, JournalNotifyOption.DoNotNotify);
      }
    }
    this.SyncEdgerunnersJournalStage();
    this.SyncHudTrackerIfChanged();
  }

  private func ResolveKiwiTrackerOffer(accepted: Bool) -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    this.ClearGasStationKiwiPrompt();
    this.UnregisterGasStationKiwiMappin();
    if IsDefined(stateSys) {
      stateSys.RecordKiwiTrackerDecision(accepted);
    }
    if IsDefined(fb) {
      if accepted {
        fb.ShowMysteriousStrangerUnlockedPopup();
      } else {
        fb.ShowOnscreenMessage("REJECTED KIWI'S TRACKING SHARD — PROCEED TO CORPO PLAZA", 4.5);
      }
    }
    this.SyncEdgerunnersJournalStage();
    this.SyncHudTrackerIfChanged();
  }

  private func RegisterGasStationDumpsterMappin() -> Void {
    this.UnregisterGasStationKiwiMappin();
    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(this.GetGameInstance());
    if !IsDefined(ms) {
      return;
    }
    let label: String = "Help Kiwi";
    let data: MappinData;
    data.mappinType = t"Mappins.QuestStaticMappinDefinition";
    data.variant = gamedataMappinVariant.MinorActivityVariant;
    data.active = true;
    data.visibleThroughWalls = true;
    data.debugCaption = label;
    data.scriptData = EdgerunnersWorldPinData.Create(label, false, true, true);
    this.m_gasStationKiwiMappinID = ms.RegisterMappin(data, EdgerunnersConfig.BadlandsGasStationDumpsterPosition());
    this.m_hasGasStationKiwiMappin = true;
  }

  private func UnregisterGasStationKiwiMappin() -> Void {
    if this.m_hasGasStationKiwiMappin {
      let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(this.GetGameInstance());
      if IsDefined(ms) {
        ms.UnregisterMappin(this.m_gasStationKiwiMappinID);
      }
      this.m_hasGasStationKiwiMappin = false;
    }
  }

  // ---------------------------------------------------------------------------
  // Internal Helpers
  // ---------------------------------------------------------------------------

  private func SpawnWaveUnitAtWorldPos(recordID: TweakDBID, spawnPos: Vector4, faceTarget: Vector4) -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(this.GetGameInstance());
    if !IsDefined(pss) {
      return;
    }
    let faceDir: Vector4;
    faceDir.X = faceTarget.X - spawnPos.X;
    faceDir.Y = faceTarget.Y - spawnPos.Y;
    faceDir.Z = 0.0;
    faceDir.W = 0.0;

    let xform: WorldTransform;
    WorldTransform.SetPosition(xform, spawnPos);
    let targetRot: EulerAngles;
    targetRot.Roll = 0.0;
    targetRot.Pitch = 0.0;
    targetRot.Yaw = 0.0;
    if Vector4.Length2D(faceDir) > 0.001 {
      let normDir: Vector4 = Vector4.Normalize2D(faceDir);
      WorldTransform.SetOrientationFromDir(xform, normDir);
      let dirRot: EulerAngles = Vector4.ToRotation(normDir);
      targetRot.Yaw = dirRot.Yaw;
    }

    let reqID: Uint32 = pss.RequestUnitSpawn(recordID, xform);
    if reqID != 0u {
      let pending: ref<EdgerunnersPendingWaveSpawn> = new EdgerunnersPendingWaveSpawn();
      pending.requestID = reqID;
      pending.targetPos = spawnPos;
      pending.targetRot = targetRot;
      pending.hasTargetTransform = true;
      ArrayPush(this.m_pendingWaveRequests, pending);
    }
  }

  private const func MakeGroundPos(x: Float, y: Float, approxZ: Float) -> Vector4 {
    let pos: Vector4;
    pos.X = x;
    pos.Y = y;
    pos.Z = this.ProbeGroundZ(x, y, approxZ);
    pos.W = 1.0;
    return pos;
  }

  private func SpawnWaveUnitAtOffset(recordID: TweakDBID, origin: Vector4, fwd: Vector4, right: Vector4, fwdDist: Float, rightDist: Float) -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(this.GetGameInstance());
    if !IsDefined(pss) {
      return;
    }
    let spawnPos: Vector4 = this.OffsetGroundPos(origin, fwd, right, fwdDist, rightDist);
    let faceDir: Vector4;
    faceDir.X = origin.X - spawnPos.X;
    faceDir.Y = origin.Y - spawnPos.Y;
    faceDir.Z = 0.0;
    faceDir.W = 0.0;

    let xform: WorldTransform;
    WorldTransform.SetPosition(xform, spawnPos);
    let targetRot: EulerAngles;
    targetRot.Roll = 0.0;
    targetRot.Pitch = 0.0;
    targetRot.Yaw = 0.0;
    if Vector4.Length2D(faceDir) > 0.001 {
      let normDir: Vector4 = Vector4.Normalize2D(faceDir);
      WorldTransform.SetOrientationFromDir(xform, normDir);
      let dirRot: EulerAngles = Vector4.ToRotation(normDir);
      targetRot.Yaw = dirRot.Yaw;
    }

    let reqID: Uint32 = pss.RequestUnitSpawn(recordID, xform);
    if reqID != 0u {
      let pending: ref<EdgerunnersPendingWaveSpawn> = new EdgerunnersPendingWaveSpawn();
      pending.requestID = reqID;
      pending.targetPos = spawnPos;
      pending.targetRot = targetRot;
      pending.hasTargetTransform = true;
      ArrayPush(this.m_pendingWaveRequests, pending);
    }
  }

  private const func OffsetGroundPos(origin: Vector4, fwd: Vector4, right: Vector4, fwdDist: Float, rightDist: Float) -> Vector4 {
    let pos: Vector4;
    pos.X = origin.X + fwd.X * fwdDist + right.X * rightDist;
    pos.Y = origin.Y + fwd.Y * fwdDist + right.Y * rightDist;
    pos.Z = this.ProbeGroundZ(pos.X, pos.Y, origin.Z);
    pos.W = 1.0;
    return pos;
  }

  private const func ResolveWaveRecord(customID: TweakDBID, fallbackID: TweakDBID) -> TweakDBID {
    if IsDefined(TweakDBInterface.GetCharacterRecord(customID)) {
      return customID;
    }
    return fallbackID;
  }

  // Two-pass World Static ground probe (+2.5..-6.0 headroom first, then +35..-60 outdoor fallback)
  // with +0.35m floor clearance so allies stay on floors and never clip underground.
  private const func ProbeGroundZ(x: Float, y: Float, fallbackZ: Float) -> Float {
    let sqs: ref<SpatialQueriesSystem> = GameInstance.GetSpatialQueriesSystem(this.GetGameInstance());
    if !IsDefined(sqs) {
      return fallbackZ + 0.35;
    }
    let top: Vector4;
    top.X = x; top.Y = y; top.Z = fallbackZ + 2.5; top.W = 1.0;
    let bottom: Vector4;
    bottom.X = x; bottom.Y = y; bottom.Z = fallbackZ - 6.0; bottom.W = 1.0;

    let trace: TraceResult;
    let didHit: Bool = sqs.SyncRaycastByCollisionPreset(top, bottom, n"World Static", trace, true, false);
    if didHit && TraceResult.IsValid(trace) {
      return trace.position.Z + 0.35;
    }

    top.Z = fallbackZ + 35.0;
    bottom.Z = fallbackZ - 60.0;
    didHit = sqs.SyncRaycastByCollisionPreset(top, bottom, n"World Static", trace, true, false);
    if didHit && TraceResult.IsValid(trace) {
      return trace.position.Z + 0.35;
    }
    return fallbackZ + 0.35;
  }

  // Single-pass bounded World Static ground probe (no +35m sky fallback) so NPCs
  // near gas station canopies/overhangs never snap onto roofs.
  private const func ProbeBoundedGroundZ(x: Float, y: Float, fallbackZ: Float) -> Float {
    let sqs: ref<SpatialQueriesSystem> = GameInstance.GetSpatialQueriesSystem(this.GetGameInstance());
    if !IsDefined(sqs) {
      return fallbackZ + 0.05;
    }
    let top: Vector4;
    top.X = x; top.Y = y; top.Z = fallbackZ + 1.2; top.W = 1.0;
    let bottom: Vector4;
    bottom.X = x; bottom.Y = y; bottom.Z = fallbackZ - 2.5; bottom.W = 1.0;
    let trace: TraceResult;
    let didHit: Bool = sqs.SyncRaycastByCollisionPreset(top, bottom, n"World Static", trace, true, false);
    if didHit && TraceResult.IsValid(trace)
      && trace.position.Z <= fallbackZ + 1.2
      && trace.position.Z >= fallbackZ - 1.5 {
      return trace.position.Z + 0.05;
    }
    return fallbackZ + 0.05;
  }

  private const func CountAliveWaveEnemies() -> Int32 {
    let count: Int32 = 0;
    let i: Int32 = 0;
    while i < ArraySize(this.m_waveEnemies) {
      let e: ref<EdgerunnersWaveEnemy> = this.m_waveEnemies[i];
      if IsDefined(e) && IsDefined(e.puppet) && !e.puppet.IsDead() && !ScriptedPuppet.IsDefeated(e.puppet) {
        count += 1;
      }
      i += 1;
    }
    return count;
  }

  private func DespawnWaveEnemies() -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(this.GetGameInstance());
    let i: Int32 = 0;
    while i < ArraySize(this.m_pendingWaveRequests) {
      if IsDefined(pss) && IsDefined(this.m_pendingWaveRequests[i]) {
        pss.CancelSpawnRequest(this.m_pendingWaveRequests[i].requestID);
      }
      i += 1;
    }
    ArrayClear(this.m_pendingWaveRequests);

    let j: Int32 = 0;
    while j < ArraySize(this.m_waveEnemies) {
      let e: ref<EdgerunnersWaveEnemy> = this.m_waveEnemies[j];
      if IsDefined(pss) && IsDefined(e) && EntityID.IsDefined(e.entityID) {
        pss.RequestDespawn(e.entityID);
      }
      j += 1;
    }
    ArrayClear(this.m_waveEnemies);
  }

  private func RegisterExitMappin() -> Void {
    this.UnregisterExitMappin();
    if !this.m_hasExitPos {
      return;
    }
    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(this.GetGameInstance());
    if !IsDefined(ms) {
      return;
    }
    let data: MappinData;
    data.mappinType = t"Mappins.QuestStaticMappinDefinition";
    data.variant = gamedataMappinVariant.DefaultQuestVariant;
    data.active = true;
    data.visibleThroughWalls = true;
    data.debugCaption = "Highway Exit";
    data.scriptData = EdgerunnersWorldPinData.Create("Highway Exit", false, false);

    this.m_exitMappinID = ms.RegisterMappin(data, this.m_exitZonePos);
    this.m_hasExitMappin = true;
  }

  private func UnregisterExitMappin() -> Void {
    if this.m_hasExitMappin {
      let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(this.GetGameInstance());
      if IsDefined(ms) {
        ms.UnregisterMappin(this.m_exitMappinID);
      }
      this.m_hasExitMappin = false;
    }
  }

  // TEMP_IMMUNOBLOCKER_PIN — temporary Room 101 Prototype Immunoblocker marker.
  private func RegisterOptionalLootMappin() -> Void {
    this.UnregisterOptionalLootMappin();
    if !this.m_hasContainerPos || !EdgerunnersConfig.ShowTempImmunoblockerMarker() {
      return;
    }
    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(this.GetGameInstance());
    if !IsDefined(ms) {
      return;
    }
    let data: MappinData;
    data.mappinType = t"Mappins.QuestStaticMappinDefinition";
    data.variant = gamedataMappinVariant.MinorActivityVariant;
    data.active = true;
    data.visibleThroughWalls = true;
    data.debugCaption = "Prototype Immunoblocker";
    data.scriptData = EdgerunnersWorldPinData.Create("Prototype Immunoblocker", false, true);

    this.m_optionalLootMappinID = ms.RegisterMappin(data, this.m_containerPos);
    this.m_hasOptionalLootMappin = true;
  }

  private func UnregisterOptionalLootMappin() -> Void {
    if this.m_hasOptionalLootMappin {
      let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(this.GetGameInstance());
      if IsDefined(ms) {
        ms.UnregisterMappin(this.m_optionalLootMappinID);
      }
      this.m_hasOptionalLootMappin = false;
    }
  }

  private func RegisterActWaypointMappin(kind: Int32, caption: String, pos: Vector4) -> Void {
    this.UnregisterActWaypointMappin();
    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(this.GetGameInstance());
    if !IsDefined(ms) {
      return;
    }
    let data: MappinData;
    data.mappinType = t"Mappins.QuestStaticMappinDefinition";
    data.variant = gamedataMappinVariant.DefaultQuestVariant;
    data.active = true;
    data.visibleThroughWalls = true;
    data.debugCaption = caption;
    data.scriptData = EdgerunnersWorldPinData.Create(caption, true, false);

    this.m_actWaypointMappinID = ms.RegisterMappin(data, pos);
    this.m_hasActWaypointMappin = true;
    this.m_actWaypointKind = kind;
  }

  private func UnregisterActWaypointMappin() -> Void {
    if this.m_hasActWaypointMappin {
      let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(this.GetGameInstance());
      if IsDefined(ms) {
        ms.UnregisterMappin(this.m_actWaypointMappinID);
      }
      this.m_hasActWaypointMappin = false;
    }
    this.m_actWaypointKind = 0;
  }

  // Applies tracked Limiter Override / Apex Counter-ICE combat modifiers to V and David during Corpo Plaza.
  // Never calls RemoveAllModifiers on V; every added handle is stored and cleanly removed via RemoveModifier.
  private func ApplyLimiterOverrideBuffs(player: ref<GameObject>, david: ref<NPCPuppet>) -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let ss: ref<StatsSystem> = GameInstance.GetStatsSystem(gi);
    if !IsDefined(ss) {
      return;
    }

    if !this.m_overrideBuffActive && IsDefined(player) {
      let pStatsID: StatsObjectID = Cast<StatsObjectID>(player.GetEntityID());
      let mBoss: ref<gameStatModifierData> = RPGManager.CreateStatModifier(gamedataStatType.BonusDamageAgainstBosses, gameStatModifierType.Additive, 25.0);
      let mCritC: ref<gameStatModifierData> = RPGManager.CreateStatModifier(gamedataStatType.CritChance, gameStatModifierType.Additive, 15.0);
      let mCritD: ref<gameStatModifierData> = RPGManager.CreateStatModifier(gamedataStatType.CritDamage, gameStatModifierType.Additive, 35.0);
      let mQhCd: ref<gameStatModifierData> = RPGManager.CreateStatModifier(gamedataStatType.QuickhacksCooldownReduction, gameStatModifierType.Additive, 25.0);
      let mArmor: ref<gameStatModifierData> = RPGManager.CreateStatModifier(gamedataStatType.Armor, gameStatModifierType.Additive, 150.0);

      ss.AddModifier(pStatsID, mBoss);
      ss.AddModifier(pStatsID, mCritC);
      ss.AddModifier(pStatsID, mCritD);
      ss.AddModifier(pStatsID, mQhCd);
      ss.AddModifier(pStatsID, mArmor);

      ArrayPush(this.m_overridePlayerMods, mBoss);
      ArrayPush(this.m_overridePlayerMods, mCritC);
      ArrayPush(this.m_overridePlayerMods, mCritD);
      ArrayPush(this.m_overridePlayerMods, mQhCd);
      ArrayPush(this.m_overridePlayerMods, mArmor);
      this.m_overrideBuffActive = true;

      let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
      if IsDefined(fb) {
        fb.ShowOnscreenMessage("Apex Counter-ICE active — Cyberskeleton stabilized", 4.5);
      }
    }

    if IsDefined(david) && !david.IsDead() && ArraySize(this.m_overrideDavidMods) == 0 {
      let dEntID: EntityID = david.GetEntityID();
      let dStatsID: StatsObjectID = Cast<StatsObjectID>(dEntID);
      let mNpcDmg: ref<gameStatModifierData> = RPGManager.CreateStatModifier(gamedataStatType.NPCDamage, gameStatModifierType.Multiplier, 1.35);
      let mDArmor: ref<gameStatModifierData> = RPGManager.CreateStatModifier(gamedataStatType.Armor, gameStatModifierType.Additive, 300.0);
      ss.AddModifier(dStatsID, mNpcDmg);
      ss.AddModifier(dStatsID, mDArmor);
      ArrayPush(this.m_overrideDavidMods, mNpcDmg);
      ArrayPush(this.m_overrideDavidMods, mDArmor);
      this.m_overrideDavidEntityID = dEntID;
    }

    let qsHeal: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if IsDefined(david) && !david.IsDead() && IsDefined(qsHeal) && qsHeal.GetFact(EdgerunnersFacts.DavidStabilized()) == 1 {
      let sps: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(gi);
      if IsDefined(sps) {
        let dStatsIDHeal: StatsObjectID = Cast<StatsObjectID>(david.GetEntityID());
        let curHP: Float = sps.GetStatPoolValue(dStatsIDHeal, gamedataStatPoolType.Health, true);
        if curHP < 85.0 {
          sps.RequestSettingStatPoolValueIgnoreChangeMode(dStatsIDHeal, gamedataStatPoolType.Health, 85.0, null, true);
          sps.RequestSettingStatPoolValue(dStatsIDHeal, gamedataStatPoolType.Health, 85.0, null, true, true);
        }
      }
    }
  }

  private func RemoveLimiterOverrideBuffs() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let ss: ref<StatsSystem> = GameInstance.GetStatsSystem(gi);
    let player: ref<GameObject> = this.GetLocalPlayer();

    if IsDefined(ss) && IsDefined(player) && ArraySize(this.m_overridePlayerMods) > 0 {
      let pStatsID: StatsObjectID = Cast<StatsObjectID>(player.GetEntityID());
      let i: Int32 = 0;
      while i < ArraySize(this.m_overridePlayerMods) {
        ss.RemoveModifier(pStatsID, this.m_overridePlayerMods[i]);
        i += 1;
      }
    }
    ArrayClear(this.m_overridePlayerMods);

    if IsDefined(ss) && EntityID.IsDefined(this.m_overrideDavidEntityID) && ArraySize(this.m_overrideDavidMods) > 0 {
      let dStatsID: StatsObjectID = Cast<StatsObjectID>(this.m_overrideDavidEntityID);
      let j: Int32 = 0;
      while j < ArraySize(this.m_overrideDavidMods) {
        ss.RemoveModifier(dStatsID, this.m_overrideDavidMods[j]);
        j += 1;
      }
    }
    ArrayClear(this.m_overrideDavidMods);
    let emptyID: EntityID;
    this.m_overrideDavidEntityID = emptyID;
    this.m_overrideBuffActive = false;
  }

  // ---------------------------------------------------------------------------
  // Phase 5 Native ArchiveXL Journal Lifecycle (edgerunners_2076) & [F] Kiwi UI
  // ---------------------------------------------------------------------------

  public const func IsNativeJournalLoaded() -> Bool {
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(this.GetGameInstance());
    if !IsDefined(jm) {
      return false;
    }
    return IsDefined(jm.GetEntryByString("quests/side_quest/edgerunners_2076", "gameJournalQuest"));
  }

  public func ActivateEdgerunnersJournalQuest() -> Void {
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(this.GetGameInstance());
    if !IsDefined(jm) {
      return;
    }
    let quest: wref<JournalEntry> = jm.GetEntryByString("quests/side_quest/edgerunners_2076", "gameJournalQuest");
    if !IsDefined(quest) {
      return;
    }
    let curState: gameJournalEntryState = jm.GetEntryState(quest);
    if !Equals(curState, gameJournalEntryState.Active)
      && !Equals(curState, gameJournalEntryState.Succeeded)
      && !Equals(curState, gameJournalEntryState.Failed) {
      jm.ChangeEntryState("quests/side_quest/edgerunners_2076", "gameJournalQuest", gameJournalEntryState.Active, JournalNotifyOption.Notify);
    }
  }

  private const func GetMapPinIdForObjective(objId: String) -> String {
    if Equals(objId, "01_talk_kiwi") { return "pin_talk_kiwi"; }
    if Equals(objId, "02_badlands_honeypot") { return "pin_badlands_honeypot"; }
    if Equals(objId, "03_badlands_extract") { return "pin_badlands_extract"; }
    if Equals(objId, "03b_save_kiwi") { return "pin_save_kiwi"; }
    if Equals(objId, "04_corpo_plaza") { return "pin_corpo_plaza"; }
    if Equals(objId, "04b_meet_hanako_embers") { return "pin_meet_hanako_embers"; }
    return "";
  }

  private func SetJournalObjectiveState(jm: ref<JournalManager>, objId: String, targetState: gameJournalEntryState, trackIfActive: Bool, opt pinActiveOverride: Int32) -> Void {
    let path: String = s"quests/side_quest/edgerunners_2076/phase_main/\(objId)";
    let entry: wref<JournalEntry> = jm.GetEntryByString(path, "gameJournalQuestObjective");
    if !IsDefined(entry) {
      return;
    }
    if !Equals(jm.GetEntryState(entry), targetState) {
      jm.ChangeEntryState(path, "gameJournalQuestObjective", targetState, JournalNotifyOption.DoNotNotify);
    }
    let pinId: String = this.GetMapPinIdForObjective(objId);
    if NotEquals(pinId, "") {
      let pinPath: String = s"\(path)/\(pinId)";
      let pinEntry: wref<JournalEntry> = jm.GetEntryByString(pinPath, "gameJournalQuestMapPin");
      if IsDefined(pinEntry) {
        let pinTargetState: gameJournalEntryState = targetState;
        if Equals(targetState, gameJournalEntryState.Active) && pinActiveOverride == -1 {
          pinTargetState = gameJournalEntryState.Inactive;
        }
        if !Equals(jm.GetEntryState(pinEntry), pinTargetState) {
          jm.ChangeEntryState(pinPath, "gameJournalQuestMapPin", pinTargetState, JournalNotifyOption.DoNotNotify);
        }
      }
    }
    if trackIfActive && Equals(targetState, gameJournalEntryState.Active) && !jm.IsEntryTracked(entry) {
      jm.TrackEntry(entry);
    }
  }

  public func SyncEdgerunnersJournalStage() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    if !IsDefined(qs) || !IsDefined(jm) {
      return;
    }
    let quest: wref<JournalEntry> = jm.GetEntryByString("quests/side_quest/edgerunners_2076", "gameJournalQuest");
    if !IsDefined(quest) {
      return;
    }

    let act1Path: Int32 = qs.GetFact(EdgerunnersFacts.Act1Path());
    let honeypot: Int32 = qs.GetFact(EdgerunnersFacts.HoneypotExposed());
    let kiwiFailed: Int32 = qs.GetFact(EdgerunnersFacts.KiwiBreachFailed());
    let gauntletCleared: Int32 = qs.GetFact(EdgerunnersFacts.BadlandsGauntletCleared());
    let extActive: Int32 = qs.GetFact(EdgerunnersFacts.BadlandsExtractionActive());
    let extOutcome: Int32 = qs.GetFact(EdgerunnersFacts.ExtractionOutcome());
    let questFailed: Int32 = qs.GetFact(EdgerunnersFacts.QuestFailed());
    let smasherAttempted: Int32 = qs.GetFact(EdgerunnersFacts.SmasherAttempted());
    let smasherDefeated: Int32 = qs.GetFact(EdgerunnersFacts.SmasherDefeated());
    let plazaResolved: Int32 = qs.GetFact(EdgerunnersFacts.CorpoPlazaResolved());
    let davidDead: Int32 = qs.GetFact(EdgerunnersFacts.DavidDead());

    let started: Bool = act1Path > 0
      || honeypot == 1
      || kiwiFailed == 1
      || gauntletCleared == 1
      || extActive == 1
      || extOutcome > 0
      || questFailed == 1
      || smasherAttempted == 1
      || smasherDefeated == 1
      || plazaResolved == 1
      || this.m_badlandsWave > 0
      || this.m_corpoPlazaActive
      || this.m_afterlifeKiwiSpawned
      || questFailed == 0;
    if !started {
      return;
    }

    let badlandsDone: Bool = extOutcome == 1 || extOutcome == 2;
    let shouldTrack: Bool = true;

    // Optional objective 03b_save_kiwi stays synced independently without blocking 04_corpo_plaza.
    let kiwiGasActive: Int32 = qs.GetFact(EdgerunnersFacts.KiwiGasStationActive());
    let kiwiSaved: Int32 = qs.GetFact(EdgerunnersFacts.KiwiSaved());
    let kiwiDead: Int32 = qs.GetFact(EdgerunnersFacts.KiwiDead());
    let kiwiDecided: Bool = qs.GetFact(EdgerunnersFacts.KiwiTrackerAccepted()) == 1 || qs.GetFact(EdgerunnersFacts.KiwiTrackerDeclined()) == 1;
    let kiwiOpen: Bool = kiwiGasActive == 1 && kiwiSaved == 0 && kiwiDead == 0;
    let overridePickedUp: Int32 = qs.GetFact(EdgerunnersFacts.OverridePickedUp());
    let immunoOpen: Bool = gauntletCleared == 1 && overridePickedUp == 0 && smasherAttempted == 0;
    let hasOpenLooseEnds: Bool = kiwiOpen || immunoOpen;

    if kiwiDead == 1 {
      this.SetJournalObjectiveState(jm, "03b_save_kiwi", gameJournalEntryState.Failed, false);
    } else if kiwiSaved == 1 || kiwiDecided {
      this.SetJournalObjectiveState(jm, "03b_save_kiwi", gameJournalEntryState.Succeeded, false);
    } else if kiwiGasActive == 1 && plazaResolved == 0 && smasherDefeated == 0 {
      this.SetJournalObjectiveState(jm, "03b_save_kiwi", gameJournalEntryState.Active, false);
    } else {
      this.SetJournalObjectiveState(jm, "03b_save_kiwi", gameJournalEntryState.Inactive, false);
    }

    if questFailed == 1 {
      this.SetJournalObjectiveState(jm, "01_talk_kiwi", gameJournalEntryState.Succeeded, false);
      this.SetJournalObjectiveState(jm, "02_badlands_honeypot", gameJournalEntryState.Succeeded, false);
      this.SetJournalObjectiveState(jm, "03_badlands_extract", gameJournalEntryState.Failed, false);
      this.SetJournalObjectiveState(jm, "04b_meet_hanako_embers", gameJournalEntryState.Inactive, false);
      if !Equals(jm.GetEntryState(quest), gameJournalEntryState.Failed) {
        jm.ChangeEntryState("quests/side_quest/edgerunners_2076", "gameJournalQuest", gameJournalEntryState.Failed, JournalNotifyOption.Notify);
      }
      return;
    }

    if plazaResolved == 1 || smasherDefeated == 1 {
      this.SetJournalObjectiveState(jm, "01_talk_kiwi", gameJournalEntryState.Succeeded, false);
      if honeypot == 1 || gauntletCleared == 1 {
        this.SetJournalObjectiveState(jm, "02_badlands_honeypot", gameJournalEntryState.Succeeded, false);
      }
      if badlandsDone || overridePickedUp == 1 {
        this.SetJournalObjectiveState(jm, "03_badlands_extract", gameJournalEntryState.Succeeded, false);
      } else {
        this.SetJournalObjectiveState(jm, "03_badlands_extract", gameJournalEntryState.Inactive, false);
      }
      if davidDead == 1 && smasherDefeated == 0 {
        this.SetJournalObjectiveState(jm, "04_corpo_plaza", gameJournalEntryState.Failed, false, -1);
      } else {
        this.SetJournalObjectiveState(jm, "04_corpo_plaza", gameJournalEntryState.Succeeded, false);
      }
      this.SetJournalObjectiveState(jm, "04b_meet_hanako_embers", gameJournalEntryState.Inactive, false);
      if kiwiOpen {
        this.SetJournalObjectiveState(jm, "03b_save_kiwi", gameJournalEntryState.Inactive, false);
        this.UnregisterGasStationKiwiMappin();
        qs.SetFact(EdgerunnersFacts.KiwiGasStationActive(), 0);
        qs.SetFact(EdgerunnersFacts.KiwiCountdownActive(), 0);
        qs.SetFact(EdgerunnersFacts.KiwiSecondsLeft(), 0);
        let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(this.GetGameInstance());
        if IsDefined(stateSys) {
          stateSys.CancelKiwiCountdownTimer();
        }
      }
      let justSucceeded: Bool = !Equals(jm.GetEntryState(quest), gameJournalEntryState.Succeeded);
      if justSucceeded {
        jm.ChangeEntryState("quests/side_quest/edgerunners_2076", "gameJournalQuest", gameJournalEntryState.Succeeded, JournalNotifyOption.Notify);
      }
      this.ArmEndgameChoiceAfterCompletion(justSucceeded);
      return;
    }

    if davidDead == 1 && smasherAttempted == 0 {
      if honeypot == 0 && kiwiFailed == 0 {
        this.SetJournalObjectiveState(jm, "01_talk_kiwi", gameJournalEntryState.Failed, false, -1);
        this.SetJournalObjectiveState(jm, "02_badlands_honeypot", gameJournalEntryState.Inactive, false);
        this.SetJournalObjectiveState(jm, "03_badlands_extract", gameJournalEntryState.Inactive, false);
        this.SetJournalObjectiveState(jm, "04_corpo_plaza", gameJournalEntryState.Failed, false, -1);
        this.SetJournalObjectiveState(jm, "04b_meet_hanako_embers", gameJournalEntryState.Inactive, false);
        if !Equals(jm.GetEntryState(quest), gameJournalEntryState.Failed) {
          jm.ChangeEntryState("quests/side_quest/edgerunners_2076", "gameJournalQuest", gameJournalEntryState.Failed, JournalNotifyOption.Notify);
        }
        this.RestoreNocturneOp55N1();
        return;
      }
      let immunoPinMode2: Int32 = EdgerunnersConfig.ShowTempImmunoblockerMarker() ? 0 : -1;
      this.SetJournalObjectiveState(jm, "01_talk_kiwi", gameJournalEntryState.Succeeded, false);
      if honeypot == 1 || gauntletCleared == 1 {
        this.SetJournalObjectiveState(jm, "02_badlands_honeypot", gameJournalEntryState.Succeeded, false);
      }
      if gauntletCleared == 1 || overridePickedUp == 1 {
        let immunoState2: gameJournalEntryState = overridePickedUp == 1
          ? gameJournalEntryState.Succeeded
          : gameJournalEntryState.Active;
        this.SetJournalObjectiveState(jm, "03_badlands_extract", immunoState2, !kiwiOpen && immunoOpen && shouldTrack, immunoPinMode2);
      } else {
        this.SetJournalObjectiveState(jm, "03_badlands_extract", gameJournalEntryState.Inactive, false);
      }
      this.SetJournalObjectiveState(jm, "04_corpo_plaza", gameJournalEntryState.Failed, false, -1);
      this.SetJournalObjectiveState(jm, "04b_meet_hanako_embers", gameJournalEntryState.Inactive, false);
      if hasOpenLooseEnds {
        if !Equals(jm.GetEntryState(quest), gameJournalEntryState.Active) {
          jm.ChangeEntryState("quests/side_quest/edgerunners_2076", "gameJournalQuest", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
        }
        if kiwiOpen {
          this.SetJournalObjectiveState(jm, "03b_save_kiwi", gameJournalEntryState.Active, shouldTrack);
        }
        this.ArmEndgameChoiceAfterCompletion(false);
      } else {
        let justSucceeded2: Bool = !Equals(jm.GetEntryState(quest), gameJournalEntryState.Succeeded);
        if justSucceeded2 {
          jm.ChangeEntryState("quests/side_quest/edgerunners_2076", "gameJournalQuest", gameJournalEntryState.Succeeded, JournalNotifyOption.Notify);
        }
        this.ArmEndgameChoiceAfterCompletion(justSucceeded2);
      }
      return;
    }

    if !Equals(jm.GetEntryState(quest), gameJournalEntryState.Active) {
      jm.ChangeEntryState("quests/side_quest/edgerunners_2076", "gameJournalQuest", gameJournalEntryState.Active, JournalNotifyOption.Notify);
    }

    let badlandsReached: Bool = gauntletCleared == 1 || kiwiGasActive == 1 || extOutcome > 0 || this.m_badlandsWave > 0;
    if badlandsReached {
      let plazaPinMode: Int32 = this.m_corpoPlazaActive ? -1 : 0;
      let immunoPinMode: Int32 = EdgerunnersConfig.ShowTempImmunoblockerMarker() ? 0 : -1;
      let immunoState: gameJournalEntryState = overridePickedUp == 1
        ? gameJournalEntryState.Succeeded
        : gameJournalEntryState.Active;
      this.SetJournalObjectiveState(jm, "01_talk_kiwi", gameJournalEntryState.Succeeded, false);
      this.SetJournalObjectiveState(jm, "02_badlands_honeypot", gameJournalEntryState.Succeeded, false);
      if kiwiDead == 1 {
        this.SetJournalObjectiveState(jm, "03b_save_kiwi", gameJournalEntryState.Failed, false);
      } else if kiwiSaved == 1 || kiwiDecided {
        this.SetJournalObjectiveState(jm, "03b_save_kiwi", gameJournalEntryState.Succeeded, false);
      } else {
        this.SetJournalObjectiveState(jm, "03b_save_kiwi", gameJournalEntryState.Active, false);
      }
      this.SetJournalObjectiveState(jm, "03_badlands_extract", immunoState, false, immunoPinMode);
      this.SetJournalObjectiveState(jm, "04_corpo_plaza", gameJournalEntryState.Active, shouldTrack, plazaPinMode);
      this.SetJournalObjectiveState(jm, "04b_meet_hanako_embers", gameJournalEntryState.Active, false);
      return;
    }

    if this.m_corpoPlazaActive || badlandsDone || kiwiFailed == 1 {
      let plazaPinMode2: Int32 = this.m_corpoPlazaActive ? -1 : 0;
      this.SetJournalObjectiveState(jm, "01_talk_kiwi", gameJournalEntryState.Succeeded, false);
      if honeypot == 1 {
        this.SetJournalObjectiveState(jm, "02_badlands_honeypot", gameJournalEntryState.Succeeded, false);
      }
      if badlandsDone {
        this.SetJournalObjectiveState(jm, "03_badlands_extract", gameJournalEntryState.Succeeded, false);
      }
      this.SetJournalObjectiveState(jm, "04_corpo_plaza", gameJournalEntryState.Active, shouldTrack, plazaPinMode2);
      this.SetJournalObjectiveState(jm, "04b_meet_hanako_embers", gameJournalEntryState.Active, false);
      return;
    }

    if honeypot == 1 {
      this.SetJournalObjectiveState(jm, "01_talk_kiwi", gameJournalEntryState.Succeeded, false);
      this.SetJournalObjectiveState(jm, "02_badlands_honeypot", gameJournalEntryState.Active, shouldTrack);
      this.SetJournalObjectiveState(jm, "03_badlands_extract", gameJournalEntryState.Inactive, false);
      this.SetJournalObjectiveState(jm, "04_corpo_plaza", gameJournalEntryState.Inactive, false);
      this.SetJournalObjectiveState(jm, "04b_meet_hanako_embers", gameJournalEntryState.Inactive, false);
      return;
    }

    let kiwiPinMode: Int32 = this.IsPlayerInAfterlife() ? -1 : 0;
    this.SetJournalObjectiveState(jm, "01_talk_kiwi", gameJournalEntryState.Active, shouldTrack, kiwiPinMode);
    this.SetJournalObjectiveState(jm, "02_badlands_honeypot", gameJournalEntryState.Inactive, false);
    this.SetJournalObjectiveState(jm, "03_badlands_extract", gameJournalEntryState.Inactive, false);
    this.SetJournalObjectiveState(jm, "03b_save_kiwi", gameJournalEntryState.Inactive, false);
    this.SetJournalObjectiveState(jm, "04_corpo_plaza", gameJournalEntryState.Inactive, false);
    this.SetJournalObjectiveState(jm, "04b_meet_hanako_embers", gameJournalEntryState.Inactive, false);
  }

  private func ResetJournalEntryInactive(jm: ref<JournalManager>, path: String, typeName: String) -> Void {
    let entry: wref<JournalEntry> = jm.GetEntryByString(path, typeName);
    if IsDefined(entry) {
      jm.SetEntryVisited(entry, false);
      jm.ChangeEntryState(path, typeName, gameJournalEntryState.Inactive, JournalNotifyOption.DoNotNotify);
    }
  }

  public func ResetEdgerunnersJournalQuest() -> Void {
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(this.GetGameInstance());
    if !IsDefined(jm) {
      return;
    }
    let quest: wref<JournalEntry> = jm.GetEntryByString("quests/side_quest/edgerunners_2076", "gameJournalQuest");
    if IsDefined(quest) {
      this.SetJournalObjectiveState(jm, "01_talk_kiwi", gameJournalEntryState.Inactive, false);
      this.SetJournalObjectiveState(jm, "02_badlands_honeypot", gameJournalEntryState.Inactive, false);
      this.SetJournalObjectiveState(jm, "03_badlands_extract", gameJournalEntryState.Inactive, false);
      this.SetJournalObjectiveState(jm, "03b_save_kiwi", gameJournalEntryState.Inactive, false);
      this.SetJournalObjectiveState(jm, "04_corpo_plaza", gameJournalEntryState.Inactive, false);
      this.SetJournalObjectiveState(jm, "04b_meet_hanako_embers", gameJournalEntryState.Inactive, false);
      jm.ChangeEntryState("quests/side_quest/edgerunners_2076", "gameJournalQuest", gameJournalEntryState.Inactive, JournalNotifyOption.DoNotNotify);
    }
    this.ResetJournalEntryInactive(jm, "contacts/edgerunners_faraday/faraday_blackmail/ch_faraday_reply/reply_think", "gameJournalPhoneChoiceEntry");
    this.ResetJournalEntryInactive(jm, "contacts/edgerunners_faraday/faraday_blackmail/ch_faraday_reply/reply_no_choice", "gameJournalPhoneChoiceEntry");
    this.ResetJournalEntryInactive(jm, "contacts/edgerunners_faraday/faraday_blackmail/ch_faraday_reply/reply_block", "gameJournalPhoneChoiceEntry");
    this.ResetJournalEntryInactive(jm, "contacts/edgerunners_faraday/faraday_blackmail/ch_faraday_reply", "gameJournalPhoneChoiceGroup");
    this.ResetJournalEntryInactive(jm, "contacts/edgerunners_faraday/faraday_blackmail/msg_faraday_threat", "gameJournalPhoneMessage");
    this.ResetJournalEntryInactive(jm, "contacts/edgerunners_faraday/faraday_blackmail", "gameJournalPhoneConversation");
    this.ResetJournalEntryInactive(jm, "contacts/edgerunners_faraday", "gameJournalContact");
    this.ResetJournalEntryInactive(jm, "contacts/edgerunners_falco/falco_loose_ends/msg_falco_vik_wakeup", "gameJournalPhoneMessage");
    this.ResetJournalEntryInactive(jm, "contacts/edgerunners_falco/falco_loose_ends/msg_falco_david_lost", "gameJournalPhoneMessage");
    this.ResetJournalEntryInactive(jm, "contacts/edgerunners_falco/falco_loose_ends", "gameJournalPhoneConversation");
    this.ResetJournalEntryInactive(jm, "contacts/edgerunners_falco", "gameJournalContact");
    this.ResetJournalEntryInactive(jm, "contacts/edgerunners_kiwi/kiwi_thread/msg_kiwi_gas_sos", "gameJournalPhoneMessage");
    this.ResetJournalEntryInactive(jm, "contacts/edgerunners_kiwi/kiwi_thread/msg_kiwi_saved_thanks", "gameJournalPhoneMessage");
    this.ResetJournalEntryInactive(jm, "contacts/edgerunners_kiwi/kiwi_thread", "gameJournalPhoneConversation");
    this.ResetJournalEntryInactive(jm, "contacts/edgerunners_kiwi", "gameJournalContact");
    this.ResetJournalEntryInactive(jm, "quests/meta/02_sickness/q115/02b_storm_arasaka_tower/pin_storm_arasaka_tower", "gameJournalQuestMapPin");
    this.ResetJournalEntryInactive(jm, "quests/meta/02_sickness/q115/02b_storm_arasaka_tower", "gameJournalQuestObjective");
    this.ResetJournalEntryInactive(jm, "contacts/regina_jones/edgerunners_maine_psycho/msg_regina_maine_brief", "gameJournalPhoneMessage");
    this.ResetJournalEntryInactive(jm, "contacts/regina_jones/edgerunners_maine_psycho/msg_regina_maine_peaceful", "gameJournalPhoneMessage");
    this.ResetJournalEntryInactive(jm, "contacts/regina_jones/edgerunners_maine_psycho/msg_regina_maine_lethal", "gameJournalPhoneMessage");
    this.ResetJournalEntryInactive(jm, "contacts/regina_jones/edgerunners_maine_psycho", "gameJournalPhoneConversation");
    this.ResetJournalEntryInactive(jm, "contacts/regina_jones/edgerunners_rebecca_allfoods/ch_regina_allfoods_reply/reply_regina_rebecca_not_psycho", "gameJournalPhoneChoiceEntry");
    this.ResetJournalEntryInactive(jm, "contacts/regina_jones/edgerunners_rebecca_allfoods/ch_regina_allfoods_reply", "gameJournalPhoneChoiceGroup");
    this.ResetJournalEntryInactive(jm, "contacts/regina_jones/edgerunners_rebecca_allfoods/msg_regina_allfoods_pin", "gameJournalPhoneMessage");
    this.ResetJournalEntryInactive(jm, "contacts/regina_jones/edgerunners_rebecca_allfoods/msg_regina_allfoods_checkin", "gameJournalPhoneMessage");
    this.ResetJournalEntryInactive(jm, "contacts/regina_jones/edgerunners_rebecca_allfoods/msg_regina_allfoods_closed", "gameJournalPhoneMessage");
    this.ResetJournalEntryInactive(jm, "contacts/regina_jones/edgerunners_rebecca_allfoods/msg_regina_allfoods_killed", "gameJournalPhoneMessage");
    this.ResetJournalEntryInactive(jm, "contacts/regina_jones/edgerunners_rebecca_allfoods/msg_regina_allfoods_lucy_warning", "gameJournalPhoneMessage");
    this.ResetJournalEntryInactive(jm, "contacts/regina_jones/edgerunners_rebecca_allfoods", "gameJournalPhoneConversation");
    this.ResetJournalEntryInactive(jm, "contacts/regina_jones/edgerunners_construction_ncpd/msg_regina_ncpd_alert", "gameJournalPhoneMessage");
    this.ResetJournalEntryInactive(jm, "contacts/regina_jones/edgerunners_construction_ncpd/msg_regina_ncpd_alert_no_rebecca", "gameJournalPhoneMessage");
    this.ResetJournalEntryInactive(jm, "contacts/regina_jones/edgerunners_construction_ncpd", "gameJournalPhoneConversation");
    this.ResetJournalEntryInactive(jm, "contacts/panam/edgerunners_panam_badlands/msg_panam_badlands_drinks", "gameJournalPhoneMessage");
    this.ResetJournalEntryInactive(jm, "contacts/panam/edgerunners_panam_badlands", "gameJournalPhoneConversation");
  }

  private const func ProbeIndoorGroundZ(x: Float, y: Float, fallbackZ: Float) -> Float {
    let sqs: ref<SpatialQueriesSystem> = GameInstance.GetSpatialQueriesSystem(this.GetGameInstance());
    if !IsDefined(sqs) {
      return fallbackZ + 0.05;
    }
    let top: Vector4;
    top.X = x; top.Y = y; top.Z = fallbackZ + 1.5; top.W = 1.0;
    let bottom: Vector4;
    bottom.X = x; bottom.Y = y; bottom.Z = fallbackZ - 3.0; bottom.W = 1.0;
    let trace: TraceResult;
    let didHit: Bool = sqs.SyncRaycastByCollisionPreset(top, bottom, n"World Static", trace, true, false);
    if didHit && TraceResult.IsValid(trace) {
      return trace.position.Z + 0.05;
    }
    return fallbackZ + 0.05;
  }

  private const func IsProtectedAfterlifeNPC(npc: ref<NPCPuppet>, castSys: ref<EdgerunnersCastSystem>) -> Bool {
    if !IsDefined(npc) {
      return true;
    }
    if npc.IsPlayer() || npc.IsPrevention() || npc.IsDead() || npc.IsVendor() || npc.IsQuest() {
      return true;
    }
    if IsDefined(castSys) && castSys.GetCastRoleByEntityID(npc.GetEntityID()) != 0 {
      return true;
    }
    let recStr: String = StrLower(TDBID.ToStringDEBUG(npc.GetRecordID()));
    if StrContains(recStr, "rogue") || StrContains(recStr, "claire") || StrContains(recStr, "nix") || StrContains(recStr, "emmerick") || StrContains(recStr, "weyland") {
      return true;
    }
    return false;
  }

  // On-demand live game state snapshot for CET Dump Live Debug (console + live_debug.txt).
  public func BuildLiveDebugSnapshot() -> String {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let ws: ref<WorkspotGameSystem> = GameInstance.GetWorkspotSystem(gi);
    let ts: ref<TargetingSystem> = GameInstance.GetTargetingSystem(gi);
    let bbSys: ref<BlackboardSystem> = GameInstance.GetBlackboardSystem(gi);
    let out: String = "=== Edgerunners 2076 Live Debug Snapshot ===\n";

    // 1. Player, District & Core Facts
    if IsDefined(player) {
      let vp: Vector4 = player.GetWorldPosition();
      let distName: String = "None";
      let prevSys: ref<PreventionSystem> = GameInstance.GetScriptableSystemsContainer(gi).Get(n"PreventionSystem") as PreventionSystem;
      if IsDefined(prevSys) {
        let d: wref<District> = prevSys.GetCurrentDistrict();
        if IsDefined(d) && IsDefined(d.GetDistrictRecord()) {
          distName = d.GetDistrictRecord().EnumName();
        }
      }
      out += s"[Player] pos=(\(vp.X), \(vp.Y), \(vp.Z)) district=\(distName) inAfterlife=\(this.IsPlayerInAfterlife())\n";
    }
    if IsDefined(qs) {
      out += s"[Facts] act1=\(qs.GetFact(EdgerunnersFacts.Act1Path())) honeypot=\(qs.GetFact(EdgerunnersFacts.HoneypotExposed())) kiwiFail=\(qs.GetFact(EdgerunnersFacts.KiwiBreachFailed())) smasherAtt=\(qs.GetFact(EdgerunnersFacts.SmasherAttempted())) nocturneDis=\(qs.GetFact(EdgerunnersFacts.NocturneDisabled())) davidDead=\(qs.GetFact(EdgerunnersFacts.DavidDead())) rebeccaDead=\(qs.GetFact(EdgerunnersFacts.RebeccaDead())) lucyDead=\(qs.GetFact(EdgerunnersFacts.LucyDead())) csDone=\(qs.GetFact(EdgerunnersFacts.ConstructionNcpdDone())) csSpawned=\(this.m_constructionSiteSpawned) crewEsc=\(this.m_crewEscalated) davHostile=\(this.m_davidHostile) lucHostile=\(this.m_lucyHostile)\n";
      out += s"[RevengeAmbush] state=\(this.m_revengeState) attempts=\(qs.GetFact(EdgerunnersFacts.RevengeAmbushAttempts())) done=\(qs.GetFact(EdgerunnersFacts.RevengeAmbushDone())) cdActive=\(qs.GetFact(EdgerunnersFacts.RevengeAmbushCdActive())) cdSec=\(qs.GetFact(EdgerunnersFacts.RevengeAmbushCdSec())) reginaLucyWarnSent=\(qs.GetFact(EdgerunnersFacts.ReginaLucyWarnSent())) mappin=\(this.m_hasRevengeNcpdMappin)\n";
      out += s"[Mikoshi] smasherDefeated=\(qs.GetFact(EdgerunnersFacts.SmasherDefeated())) q116SmasherDefeated=\(qs.GetFact(n"q116_smasher_defeated")) q115DidItSolo=\(qs.GetFact(n"q115_did_it_solo")) q115Done=\(qs.GetFact(n"q115_done")) directReaper=\(qs.GetFact(EdgerunnersFacts.TriggerDirectReaper())) monitorRunning=\(this.m_monitorRunning)\n";
    }

    // 2. Journal & GPS Pin States
    if IsDefined(jm) {
      let tracked: wref<JournalEntry> = jm.GetTrackedEntry();
      let trackedId: String = IsDefined(tracked) ? tracked.GetId() : "None";
      out += s"[Journal] tracked=\(trackedId)\n";
      let qEnt: wref<JournalEntry> = jm.GetEntryByString("quests/side_quest/edgerunners_2076", "gameJournalQuest");
      let qState: String = IsDefined(qEnt) ? s"\(jm.GetEntryState(qEnt))" : "Missing";
      out += s"  edgerunners_2076=\(qState)\n";
      let objIds: array<String>;
      ArrayPush(objIds, "01_talk_kiwi");
      ArrayPush(objIds, "02_badlands_honeypot");
      ArrayPush(objIds, "03_badlands_extract");
      ArrayPush(objIds, "03b_save_kiwi");
      ArrayPush(objIds, "04_corpo_plaza");
      ArrayPush(objIds, "04b_meet_hanako_embers");
      let oi: Int32 = 0;
      while oi < ArraySize(objIds) {
        let oid: String = objIds[oi];
        let oPath: String = s"quests/side_quest/edgerunners_2076/phase_main/\(oid)";
        let oEnt: wref<JournalEntry> = jm.GetEntryByString(oPath, "gameJournalQuestObjective");
        let oSt: String = IsDefined(oEnt) ? s"\(jm.GetEntryState(oEnt))" : "Missing";
        let pid: String = this.GetMapPinIdForObjective(oid);
        let pEnt: wref<JournalEntry> = jm.GetEntryByString(s"\(oPath)/\(pid)", "gameJournalQuestMapPin");
        let pSt: String = IsDefined(pEnt) ? s"\(jm.GetEntryState(pEnt))" : "Missing";
        out += s"  \(oid)=\(oSt) \(pid)=\(pSt)\n";
        oi += 1;
      }
      let q115: wref<JournalEntry> = jm.GetEntryByString("quests/main_quest/q115", "gameJournalQuest");
      let q115St: String = IsDefined(q115) ? s"\(jm.GetEntryState(q115))" : "Missing";
      out += s"  q115=\(q115St)\n";
    }

    // 3. Mappins
    out += s"[Mappins] actWaypoint=\(this.m_hasActWaypointMappin)(kind=\(this.m_actWaypointKind)) afterlifeKiwiPin=\(this.m_hasAfterlifeKiwiMappin)\n";

    // 4. UIInteractions Blackboard & Dialog State
    if IsDefined(bbSys) {
      let defs: ref<UIInteractionsDef> = GetAllBlackboardDefs().UIInteractions;
      let bb: ref<IBlackboard> = bbSys.Get(defs);
      if IsDefined(bb) {
        let hubs: DialogChoiceHubs = FromVariant<DialogChoiceHubs>(bb.GetVariant(defs.DialogChoiceHubs));
        let bbHubId: Int32 = bb.GetInt(defs.ActiveChoiceHubID);
        let bbSel: Int32 = bb.GetInt(defs.SelectedIndex);
        let firstTitle: String = ArraySize(hubs.choiceHubs) > 0 ? hubs.choiceHubs[0].title : "None";
        out += s"[DialogBB] activeHubID=\(bbHubId) sel=\(bbSel) hubsCount=\(ArraySize(hubs.choiceHubs)) firstTitle=\(firstTitle) | modHubID=\(this.m_activeDialogHubID) inputReg=\(this.m_dialogInputRegistered)\n";
      }
    }

    // 5. Afterlife Kiwi (standing beside NE booth wall)
    if IsDefined(castSys) {
      let liveKiwi: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Kiwi);
      if IsDefined(liveKiwi) {
        let kp: Vector4 = liveKiwi.GetWorldPosition();
        let distV: Float = IsDefined(player) ? Vector4.Distance(player.GetWorldPosition(), kp) : -1.0;
        out += s"[Kiwi] pos=(\(kp.X), \(kp.Y), \(kp.Z)) distToV=\(distV)\n";
      } else {
        out += s"[Kiwi] NOT SPAWNED (afterlifeKiwiSpawned=\(this.m_afterlifeKiwiSpawned))\n";
      }
    }

    // 6. Nearby NPCs within 8.5m of Booth Center (-1425.5, 1022.3, 16.90)
    out += "[BoothNPCs <=8.5m]\n";
    if IsDefined(player) && IsDefined(ts) {
      let boothCenter: Vector4;
      boothCenter.X = -1425.5; boothCenter.Y = 1022.3; boothCenter.Z = 16.90; boothCenter.W = 1.0;
      let query: TargetSearchQuery = TSQ_ALL();
      query.testedSet = TargetingSet.Complete;
      query.maxDistance = 45.0;
      query.filterObjectByDistance = true;
      query.includeSecondaryTargets = true;
      query.ignoreInstigator = true;
      let parts: array<TS_TargetPartInfo>;
      ts.GetTargetParts(player, query, parts);
      let seenIds: array<EntityID>;
      let ni: Int32 = 0;
      while ni < ArraySize(parts) {
        let comp: ref<TargetingComponent> = TS_TargetPartInfo.GetComponent(parts[ni]);
        if IsDefined(comp) {
          let npc: ref<NPCPuppet> = comp.GetEntity() as NPCPuppet;
          if IsDefined(npc) && !ArrayContains(seenIds, npc.GetEntityID()) {
            let np: Vector4 = npc.GetWorldPosition();
            let bd: Float = Vector4.Distance2D(np, boothCenter);
            if bd <= 8.5 && AbsF(np.Z - 16.90) <= 3.0 {
              ArrayPush(seenIds, npc.GetEntityID());
              let recDbg: String = TDBID.ToStringDEBUG(npc.GetRecordID());
              let inW: Bool = IsDefined(ws) && ws.IsActorInWorkspot(npc);
              out += s"  \(recDbg) dist=\(bd) pos=(\(np.X),\(np.Y),\(np.Z)) crowd=\(npc.IsCrowd()) quest=\(npc.IsQuest()) vendor=\(npc.IsVendor()) ws=\(inW)\n";
            }
          }
        }
        ni += 1;
      }
    }
    // 7. Nearby Doors within 18m
    out += "[NearbyDoors <=18m]\n";
    if IsDefined(player) && IsDefined(ts) {
      let dQuery: TargetSearchQuery = TSQ_ALL();
      dQuery.testedSet = TargetingSet.Complete;
      dQuery.searchFilter = TSF_Any(TSFMV.Obj_Device);
      dQuery.maxDistance = 18.0;
      dQuery.filterObjectByDistance = true;
      dQuery.includeSecondaryTargets = true;
      dQuery.ignoreInstigator = true;
      let dParts: array<TS_TargetPartInfo>;
      ts.GetTargetParts(player, dQuery, dParts);
      let seenDoors: array<EntityID>;
      let di: Int32 = 0;
      let vpDoor: Vector4 = player.GetWorldPosition();
      while di < ArraySize(dParts) {
        let dComp: ref<TargetingComponent> = TS_TargetPartInfo.GetComponent(dParts[di]);
        if IsDefined(dComp) {
          let door: ref<Door> = dComp.GetEntity() as Door;
          if IsDefined(door) && !ArrayContains(seenDoors, door.GetEntityID()) {
            ArrayPush(seenDoors, door.GetEntityID());
            let dps: ref<DoorControllerPS> = door.GetDevicePS();
            let dp: Vector4 = door.GetWorldPosition();
            let dDist: Float = Vector4.Distance(vpDoor, dp);
            if IsDefined(dps) {
              out += s"  eid=\(EntityID.ToDebugString(door.GetEntityID())) dist=\(dDist) pos=(\(dp.X),\(dp.Y),\(dp.Z)) open=\(dps.IsOpen()) locked=\(dps.IsLocked()) sealed=\(dps.IsSealed()) disabled=\(dps.IsDisabled()) type=\(dps.GetDoorType())\n";
            }
          }
        }
        di += 1;
      }
    }
    return out;
  }

  public const func HasActiveCustomDialogHub() -> Bool {
    return this.m_activeDialogHubID != 0 && ArraySize(this.m_activeDialogHubs.choiceHubs) > 0;
  }

  public const func GetActiveDialogHubID() -> Int32 {
    return this.m_activeDialogHubID;
  }

  public const func GetActiveDialogSelectedIndex() -> Int32 {
    return this.m_dialogSelectedIndex;
  }

  public const func GetActiveCustomDialogHubs() -> DialogChoiceHubs {
    return this.m_activeDialogHubs;
  }

  private const func IsCustomDialogLiveOnBlackboard(hubId: Int32) -> Bool {
    return this.m_activeDialogHubID == hubId && ArraySize(this.m_activeDialogHubs.choiceHubs) > 0;
  }

  private func ShowScrollableDialogHub(hubId: Int32, title: String, choices: array<ListChoiceData>, initialIndex: Int32) -> Bool {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let bbSys: ref<BlackboardSystem> = GameInstance.GetBlackboardSystem(gi);
    if !IsDefined(player) || !IsDefined(bbSys) || ArraySize(choices) == 0 {
      return false;
    }

    let defs: ref<UIInteractionsDef> = GetAllBlackboardDefs().UIInteractions;
    let bb: ref<IBlackboard> = bbSys.Get(defs);
    if !IsDefined(bb) {
      return false;
    }

    // Defer ONLY if a non-mod vanilla dialog hub is currently open.
    let existing: DialogChoiceHubs = FromVariant<DialogChoiceHubs>(bb.GetVariant(defs.DialogChoiceHubs));
    if this.m_activeDialogHubID != hubId && ArraySize(existing.choiceHubs) > 0 && existing.choiceHubs[0].id != hubId {
      return false;
    }

    if !this.m_dialogInputRegistered {
      player.RegisterInputListener(this, n"ChoiceScrollUp");
      player.RegisterInputListener(this, n"ChoiceScrollDown");
      player.RegisterInputListener(this, n"ChoiceApply");
      this.m_dialogInputRegistered = true;
    }

    let clampedIdx: Int32 = Clamp(initialIndex, 0, ArraySize(choices) - 1);
    let hub: ListChoiceHubData;
    hub.id = hubId;
    hub.activityState = EVisualizerActivityState.Active;
    hub.flags = EVisualizerDefinitionFlags.None;
    hub.isPhoneLockActive = false;
    hub.title = title;
    hub.choices = choices;

    let hubs: DialogChoiceHubs;
    ArrayPush(hubs.choiceHubs, hub);

    let wasAlreadyThisHub: Bool = this.m_activeDialogHubID == hubId;
    this.m_activeDialogHubID = hubId;
    this.m_activeDialogHubs = hubs;
    this.m_dialogChoiceCount = ArraySize(choices);
    if !wasAlreadyThisHub {
      this.m_dialogSelectedIndex = clampedIdx;
    } else {
      this.m_dialogSelectedIndex = Clamp(this.m_dialogSelectedIndex, 0, ArraySize(choices) - 1);
    }

    // Write ActiveChoiceHubID & SelectedIndex BEFORE DialogChoiceHubs so OnInteractionsChanged
    // immediately matches hubData.id == m_activeHubID on frame 1.
    bb.SetInt(defs.ActiveChoiceHubID, hubId, true);
    bb.SetInt(defs.SelectedIndex, this.m_dialogSelectedIndex, true);
    bb.SetVariant(defs.DialogChoiceHubs, ToVariant(hubs), true);

    if !wasAlreadyThisHub {
      FTLog(s"[Edgerunners2076] ShowScrollableDialogHub opened hubId=\(hubId) title=\(title) choices=\(ArraySize(choices)) sel=\(this.m_dialogSelectedIndex)");
    }
    return true;
  }

  public func ClearScrollableDialogHub(expectedHubId: Int32) -> Void {
    if expectedHubId != 0 && this.m_activeDialogHubID != expectedHubId {
      return;
    }
    let closingId: Int32 = this.m_activeDialogHubID;
    if this.m_dialogInputRegistered {
      let player: ref<GameObject> = this.GetLocalPlayer();
      if IsDefined(player) {
        player.UnregisterInputListener(this, n"ChoiceScrollUp");
        player.UnregisterInputListener(this, n"ChoiceScrollDown");
        player.UnregisterInputListener(this, n"ChoiceApply");
      }
      this.m_dialogInputRegistered = false;
    }
    if closingId != 0 {
      let emptyHubs: DialogChoiceHubs;
      this.m_activeDialogHubID = 0;
      this.m_activeDialogHubs = emptyHubs;
      this.m_dialogChoiceCount = 0;
      this.m_dialogSelectedIndex = 0;
      this.m_afterlifeKiwiPromptIs15Int = false;

      let bbSys: ref<BlackboardSystem> = GameInstance.GetBlackboardSystem(this.GetGameInstance());
      if IsDefined(bbSys) {
        let defs: ref<UIInteractionsDef> = GetAllBlackboardDefs().UIInteractions;
        let bb: ref<IBlackboard> = bbSys.Get(defs);
        if IsDefined(bb) {
          let existing: DialogChoiceHubs = FromVariant<DialogChoiceHubs>(bb.GetVariant(defs.DialogChoiceHubs));
          let bbActiveId: Int32 = bb.GetInt(defs.ActiveChoiceHubID);
          let hasForeignHub: Bool = ArraySize(existing.choiceHubs) > 0 && existing.choiceHubs[0].id != closingId && bbActiveId > 0 && bbActiveId != closingId;
          if !hasForeignHub {
            bb.SetVariant(defs.DialogChoiceHubs, ToVariant(emptyHubs), true);
            bb.SetInt(defs.ActiveChoiceHubID, -1, true);
            bb.SetInt(defs.SelectedIndex, 0, true);
            bb.SignalVariant(defs.DialogChoiceHubs);
            bb.SignalInt(defs.ActiveChoiceHubID);
          }
        }
      }
      FTLog(s"[Edgerunners2076] ClearScrollableDialogHub closed hubId=\(closingId)");
    }
  }

  private func ShowAfterlifeKiwiPrompt(effectiveInt: Int32) -> Void {
    let is15Int: Bool = effectiveInt >= 15;
    if this.IsCustomDialogLiveOnBlackboard(207601) && Equals(this.m_afterlifeKiwiPromptIs15Int, is15Int) {
      return;
    }
    let c0: ListChoiceData;
    c0.inputActionName = n"None";
    c0.localizedName = "Take Shard Without Inspecting";
    ChoiceTypeWrapper.SetType(c0.type, gameinteractionsChoiceType.QuestImportant);

    let c1: ListChoiceData;
    c1.inputActionName = n"None";
    c1.localizedName = "[15 INT] Inspect Shard";
    if is15Int {
      ChoiceTypeWrapper.SetType(c1.type, gameinteractionsChoiceType.QuestImportant);
      ChoiceTypeWrapper.SetType(c1.type, gameinteractionsChoiceType.Blueline);
    } else {
      ChoiceTypeWrapper.SetType(c1.type, gameinteractionsChoiceType.CheckFailed);
    }

    let choices: array<ListChoiceData>;
    ArrayPush(choices, c0);
    ArrayPush(choices, c1);

    let defaultIdx: Int32 = 0;
    if this.ShowScrollableDialogHub(207601, "Kiwi", choices, defaultIdx) {
      this.m_afterlifeKiwiPromptIs15Int = is15Int;
    }
  }

  public func ClearAfterlifeKiwiPrompt() -> Void {
    this.ClearScrollableDialogHub(207601);
  }

  private func ShowGasStationKiwiPrompt() -> Void {
    if this.IsCustomDialogLiveOnBlackboard(207602) {
      return;
    }
    let c0: ListChoiceData;
    c0.inputActionName = n"None";
    c0.localizedName = "Accept Tracking Shard";
    ChoiceTypeWrapper.SetType(c0.type, gameinteractionsChoiceType.QuestImportant);

    let c1: ListChoiceData;
    c1.inputActionName = n"None";
    c1.localizedName = "Reject Tracking Shard";
    ChoiceTypeWrapper.SetType(c1.type, gameinteractionsChoiceType.QuestImportant);

    let choices: array<ListChoiceData>;
    ArrayPush(choices, c0);
    ArrayPush(choices, c1);

    this.ShowScrollableDialogHub(207602, "Kiwi", choices, 0);
  }

  public func ClearGasStationKiwiPrompt() -> Void {
    this.ClearScrollableDialogHub(207602);
  }

  protected cb func OnAction(action: ListenerAction, consumer: ListenerActionConsumer) -> Bool {
    if this.m_activeDialogHubID == 0 || this.m_dialogChoiceCount <= 0 {
      return false;
    }

    if ListenerAction.IsAction(action, n"ChoiceScrollUp") && ListenerAction.IsButtonJustPressed(action) {
      let nextUp: Int32 = this.m_dialogSelectedIndex - 1;
      if nextUp < 0 {
        nextUp = this.m_dialogChoiceCount - 1;
      }
      this.m_dialogSelectedIndex = nextUp;
      let defsUp: ref<UIInteractionsDef> = GetAllBlackboardDefs().UIInteractions;
      let bbUp: ref<IBlackboard> = GameInstance.GetBlackboardSystem(this.GetGameInstance()).Get(defsUp);
      if IsDefined(bbUp) {
        bbUp.SetInt(defsUp.SelectedIndex, nextUp, true);
      }
      return true;
    }

    if ListenerAction.IsAction(action, n"ChoiceScrollDown") && ListenerAction.IsButtonJustPressed(action) {
      let nextDown: Int32 = this.m_dialogSelectedIndex + 1;
      if nextDown >= this.m_dialogChoiceCount {
        nextDown = 0;
      }
      this.m_dialogSelectedIndex = nextDown;
      let defsDn: ref<UIInteractionsDef> = GetAllBlackboardDefs().UIInteractions;
      let bbDn: ref<IBlackboard> = GameInstance.GetBlackboardSystem(this.GetGameInstance()).Get(defsDn);
      if IsDefined(bbDn) {
        bbDn.SetInt(defsDn.SelectedIndex, nextDown, true);
      }
      return true;
    }

    if ListenerAction.IsAction(action, n"ChoiceApply") && ListenerAction.IsButtonJustPressed(action) {
      let hubId: Int32 = this.m_activeDialogHubID;
      let selIdx: Int32 = this.m_dialogSelectedIndex;
      FTLog(s"[Edgerunners2076] OnAction ChoiceApply hubId=\(hubId) selIdx=\(selIdx)");
      if hubId == 207601 {
        if selIdx == 0 {
          this.TakeKiwiShardWithoutInspecting();
          return true;
        }
        if selIdx == 1 {
          if this.GetPlayerEffectiveIntelligence() >= 15 {
            this.ClearAfterlifeKiwiPrompt();
            this.ActivateEdgerunnersJournalQuest();
            this.AttemptKiwiBDBreach();
            return true;
          }
          return false;
        }
        return false;
      }
      if hubId == 207602 {
        this.ResolveKiwiTrackerOffer(selIdx == 0);
        return true;
      }
    }

    return false;
  }

  // ---------------------------------------------------------------------------
  // Live Top-Right Vanilla Quest Tracker HUD Data & Sync (Zero Persistent Fields)
  // Native .journal renders static travel/Afterlife/rooftop objectives when loaded;
  // dynamic combat/countdown tickers override the tracker in real time.
  // ---------------------------------------------------------------------------

  public const func HasActiveHudTrackerStage() -> Bool {
    return NotEquals(this.GetLiveTrackerTitle(), "");
  }

  public const func GetLiveTrackerTitle() -> String {
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if !IsDefined(qs) {
      return "";
    }
    if this.IsNativeJournalLoaded() && !this.m_corpoPlazaActive {
      return "";
    }
    if (this.m_badlandsWave >= 1 && this.m_badlandsWave <= 3) || qs.GetFact(EdgerunnersFacts.BadlandsExtractionActive()) == 1 || this.m_corpoPlazaActive {
      return "Edgerunners 2076";
    }
    if this.m_hasActWaypointMappin || this.m_hasAfterlifeKiwiMappin {
      return "Edgerunners 2076";
    }
    return "";
  }

  public const func GetLiveTrackerObjectiveText() -> String {
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if !IsDefined(qs) {
      return "";
    }
    if this.m_badlandsWave == 1 {
      let rem1: Int32 = this.GetRemainingWaveEnemies();
      return s"Neutralize the Arasaka hit squad (\(rem1) left)";
    }
    if this.m_badlandsWave == 2 {
      let rem2: Int32 = this.GetRemainingWaveEnemies();
      return s"Neutralize Arasaka reinforcements (\(rem2) left)";
    }
    if this.m_badlandsWave == 3 {
      let rem3: Int32 = this.GetRemainingWaveEnemies();
      return s"Survive the MaxTac & NetWatch drop (\(rem3) left)";
    }
    if qs.GetFact(EdgerunnersFacts.BadlandsExtractionActive()) == 1 {
      let sec: Int32 = qs.GetFact(EdgerunnersFacts.ExtractionSecondsLeft());
      if qs.GetFact(EdgerunnersFacts.OverridePickedUp()) == 0 {
        return s"Reach the highway exit (\(sec)s) — Optional: Grab the Limiter Override";
      }
      return s"Reach the highway exit (\(sec)s)";
    }
    if this.m_corpoPlazaActive {
      if qs.GetFact(EdgerunnersFacts.TriageActive()) == 1 {
        let tSec: Int32 = qs.GetFact(EdgerunnersFacts.TriageSecondsLeft());
        return s"Save David or breach Rogue's AV (\(tSec)s)";
      }
      let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
      let hpPct: Float = IsDefined(castSys) ? castSys.GetLiveSmasherHealthPercent() : -1.0;
      if hpPct >= 0.0 {
        return s"Defeat Adam Smasher (\(CeilF(hpPct))%)";
      }
      return "Defeat Adam Smasher";
    }
    if this.IsNativeJournalLoaded() {
      return "";
    }
    if this.m_hasActWaypointMappin {
      if this.m_actWaypointKind == 1 { return "Go to Sunset Motel in the Badlands"; }
      if this.m_actWaypointKind == 2 { return "Go to Corpo Plaza to intercept Adam Smasher"; }
      if this.m_actWaypointKind == 4 { return "Talk to Kiwi at the Afterlife"; }
    }
    if this.m_hasAfterlifeKiwiMappin {
      return "Talk to Kiwi at the Afterlife";
    }
    return "";
  }

  public func SyncHudTrackerIfChanged() -> Void {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGameInstance());
    if !IsDefined(qs) {
      return;
    }
    let sig: String = s"\(this.GetLiveTrackerTitle())|\(this.GetLiveTrackerObjectiveText())|\(qs.GetFact(EdgerunnersFacts.NocturneDisabled()))";
    if NotEquals(sig, this.m_lastHudTrackerSig) {
      this.m_lastHudTrackerSig = sig;
      let nextSeq: Int32 = qs.GetFact(EdgerunnersFacts.HudTrackerSeq()) + 1;
      if nextSeq > 1000000 {
        nextSeq = 1;
      }
      qs.SetFact(EdgerunnersFacts.HudTrackerSeq(), nextSeq);
    }
  }

  // ---------------------------------------------------------------------------
  // Active-Mission Quest Isolation, Afterlife Kiwi Pin & Reversible Nocturne Suppression
  // ---------------------------------------------------------------------------

  private const func IsPlayerInAfterlife() -> Bool {
    let prevSys: ref<PreventionSystem> = GameInstance.GetScriptableSystemsContainer(this.GetGameInstance()).Get(n"PreventionSystem") as PreventionSystem;
    if IsDefined(prevSys) {
      let dist: wref<District> = prevSys.GetCurrentDistrict();
      if IsDefined(dist) {
        let rec: wref<District_Record> = dist.GetDistrictRecord();
        let hop: Int32 = 0;
        while IsDefined(rec) && hop <= 2 {
          if Equals(rec.Type(), gamedataDistrict.LittleChina_Afterlife) {
            return true;
          }
          rec = rec.ParentDistrict();
          hop += 1;
        }
      }
    }
    // Position/Z fallback inside Afterlife interior so doorway/stair transitions never flicker.
    let player: ref<GameObject> = this.GetLocalPlayer();
    if IsDefined(player) {
      let vp: Vector4 = player.GetWorldPosition();
      if vp.X >= -1466.0 && vp.X <= -1410.0 && vp.Y >= 995.0 && vp.Y <= 1050.0 && vp.Z >= 14.0 && vp.Z <= 22.0 {
        return true;
      }
    }
    return false;
  }

  private func RegisterAfterlifeKiwiMappin(kiwi: ref<NPCPuppet>) -> Void {
    this.UnregisterAfterlifeKiwiMappin();
    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(this.GetGameInstance());
    if !IsDefined(ms) || !IsDefined(kiwi) {
      return;
    }
    let label: String = "Talk to Kiwi";
    let data: MappinData;
    data.mappinType = t"Mappins.QuestStaticMappinDefinition";
    data.variant = gamedataMappinVariant.MinorActivityVariant;
    data.active = true;
    data.visibleThroughWalls = true;
    data.debugCaption = label;
    data.scriptData = EdgerunnersWorldPinData.Create(label, false, true, true);

    let offset: Vector3;
    offset.X = 0.0;
    offset.Y = 0.0;
    offset.Z = 2.05;
    this.m_afterlifeKiwiMappinID = ms.RegisterMappinWithObject(data, kiwi, kiwi.GetRoleMappinSlotName(), offset);
    this.m_hasAfterlifeKiwiMappin = true;
  }

  private func UnregisterAfterlifeKiwiMappin() -> Void {
    if this.m_hasAfterlifeKiwiMappin {
      let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(this.GetGameInstance());
      if IsDefined(ms) {
        ms.UnregisterMappin(this.m_afterlifeKiwiMappinID);
      }
      this.m_hasAfterlifeKiwiMappin = false;
    }
  }

  private const func IsEdgerunnersJournalEntry(jm: ref<JournalManager>, entry: wref<JournalEntry>) -> Bool {
    let cur: wref<JournalEntry> = entry;
    let hops: Int32 = 0;
    while IsDefined(cur) && hops < 6 {
      if Equals(cur.GetId(), "edgerunners_2076") {
        return true;
      }
      cur = jm.GetParentEntry(cur);
      hops += 1;
    }
    return false;
  }

  public func ApplyActiveMissionLock() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
    if IsDefined(player) && IsDefined(ses) {
      let pid: EntityID = player.GetEntityID();
      ses.ApplyStatusEffect(pid, t"GameplayRestriction.BlockFastTravelQuest");
      ses.ApplyStatusEffect(pid, t"GameplayRestriction.NoPhone");
    }

    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    if IsDefined(qs) && IsDefined(jm) {
      let tracked: wref<JournalEntry> = jm.GetTrackedEntry();
      if IsDefined(tracked) && !this.IsEdgerunnersJournalEntry(jm, tracked) {
        let trackedHash: Int32 = jm.GetEntryHash(tracked);
        let nocturneHash: Int32 = qs.GetFact(EdgerunnersFacts.NocturneQuestHash());
        let nocturneDisabled: Bool = qs.GetFact(EdgerunnersFacts.NocturneDisabled()) == 1;
        if trackedHash != 0 && (!nocturneDisabled || trackedHash != nocturneHash) && qs.GetFact(EdgerunnersFacts.SavedTrackedQuestHash()) == 0 {
          qs.SetFact(EdgerunnersFacts.SavedTrackedQuestHash(), trackedHash);
        }
        jm.UntrackEntry();
      }
    }
    this.m_missionLocked = true;
  }

  public func ReleaseActiveMissionLock() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
    if IsDefined(player) && IsDefined(ses) {
      let pid: EntityID = player.GetEntityID();
      ses.RemoveStatusEffect(pid, t"GameplayRestriction.BlockFastTravelQuest");
      ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoPhone");
    }

    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    if IsDefined(qs) && IsDefined(jm) {
      let savedHash: Int32 = qs.GetFact(EdgerunnersFacts.SavedTrackedQuestHash());
      if savedHash != 0 {
        let nocturneDisabled: Bool = qs.GetFact(EdgerunnersFacts.NocturneDisabled()) == 1;
        if !nocturneDisabled && !this.HasActiveHudTrackerStage() {
          let entry: wref<JournalEntry> = jm.GetEntry(Cast<Uint32>(savedHash));
          if IsDefined(entry) && Equals(jm.GetEntryState(entry), gameJournalEntryState.Active) {
            jm.TrackEntry(entry);
          }
        }
        qs.SetFact(EdgerunnersFacts.SavedTrackedQuestHash(), 0);
      }
    }
    this.m_missionLocked = false;
    this.SyncEdgerunnersJournalStage();
  }

  public func DisableNocturneOp55N1(opt silent: Bool) -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    if !IsDefined(qs) || !IsDefined(jm) {
      return;
    }

    let wasAlreadyDisabled: Bool = qs.GetFact(EdgerunnersFacts.NocturneDisabled()) == 1;
    let ctx: JournalRequestContext;
    ctx.stateFilter.active = true;
    let entries: array<wref<JournalEntry>>;
    jm.GetQuests(ctx, entries);

    let firstHash: Int32 = 0;
    let i: Int32 = 0;
    while i < ArraySize(entries) {
      let q: wref<JournalEntry> = entries[i];
      if IsDefined(q) {
        let qid: String = q.GetId();
        if Equals(qid, "02_sickness") || Equals(qid, "q115") || StrContains(qid, "q115") {
          let hash: Int32 = jm.GetEntryHash(q);
          if hash != 0 {
            if firstHash == 0 {
              firstHash = hash;
            }
            if jm.IsEntryTracked(q) {
              jm.UntrackEntry();
            }
            jm.ChangeEntryStateByHash(Cast<Uint32>(hash), gameJournalEntryState.Inactive, JournalNotifyOption.DoNotNotify);
          }
        }
      }
      i += 1;
    }

    if firstHash != 0 && qs.GetFact(EdgerunnersFacts.NocturneQuestHash()) == 0 {
      qs.SetFact(EdgerunnersFacts.NocturneQuestHash(), firstHash);
    }

    // Explicitly deactivate all known Nocturne Op55N1 (02_sickness / q115) journal paths as belt-and-suspenders.
    jm.ChangeEntryState("quests/meta/02_sickness", "gameJournalQuest", gameJournalEntryState.Inactive, JournalNotifyOption.DoNotNotify);
    jm.ChangeEntryState("quests/meta/02_sickness/q115", "gameJournalQuestPhase", gameJournalEntryState.Inactive, JournalNotifyOption.DoNotNotify);
    jm.ChangeEntryState("quests/main_quest/q115", "gameJournalQuest", gameJournalEntryState.Inactive, JournalNotifyOption.DoNotNotify);
    jm.ChangeEntryState("quests/main_quest/q115_afterlife", "gameJournalQuest", gameJournalEntryState.Inactive, JournalNotifyOption.DoNotNotify);

    // If current tracked entry belongs to 02_sickness / q115, untrack it immediately.
    let tracked: wref<JournalEntry> = jm.GetTrackedEntry();
    let hops: Int32 = 0;
    while IsDefined(tracked) && hops < 5 {
      let tid: String = tracked.GetId();
      if Equals(tid, "02_sickness") || StrContains(tid, "q115") {
        jm.UntrackEntry();
        break;
      }
      tracked = jm.GetParentEntry(tracked);
      hops += 1;
    }

    qs.SetFact(EdgerunnersFacts.NocturneDisabled(), 1);
    if !silent && !wasAlreadyDisabled {
      let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
      if IsDefined(fb) {
        fb.ShowOnscreenMessage("Edgerunners 2076 — Completed", 5.5);
      }
    }
    this.DebugLog("Suppressed all Nocturne Op55N1 (02_sickness / q115*) journal entries.");
  }

  public func RestoreNocturneOp55N1() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    if !IsDefined(qs) || !IsDefined(jm) {
      return;
    }
    if qs.GetFact(EdgerunnersFacts.NocturneDisabled()) == 0 {
      return;
    }

    let hash: Int32 = qs.GetFact(EdgerunnersFacts.NocturneQuestHash());
    if hash != 0 {
      jm.ChangeEntryStateByHash(Cast<Uint32>(hash), gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
    }
    jm.ChangeEntryState("quests/meta/02_sickness", "gameJournalQuest", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
    jm.ChangeEntryState("quests/meta/02_sickness/q115", "gameJournalQuestPhase", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
    jm.ChangeEntryState("quests/main_quest/q115", "gameJournalQuest", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
    jm.ChangeEntryState("quests/main_quest/q115_afterlife", "gameJournalQuest", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);

    qs.SetFact(EdgerunnersFacts.NocturneDisabled(), 0);
    qs.SetFact(EdgerunnersFacts.NocturneQuestHash(), 0);
    if this.IsDirectReaperAvailable(qs) {
      this.EnsureStormArasakaObjectiveActive();
      this.EnsureMonitorRunning();
    }
    this.SyncHudTrackerIfChanged();
    this.DebugLog("Restored Nocturne Op55N1 (02_sickness / q115*) journal entries to Active.");
  }

  private func UnregisterGhostPingMappin() -> Void {
    if this.m_hasGhostPingMappin {
      let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(this.GetGameInstance());
      if IsDefined(ms) {
        ms.UnregisterMappin(this.m_ghostPingMappinID);
      }
      this.m_hasGhostPingMappin = false;
    }
  }

  private const func IsKiroshiScannerActive(player: ref<GameObject>) -> Bool {
    let psmBB: ref<IBlackboard> = GameInstance.GetBlackboardSystem(this.GetGameInstance()).GetLocalInstanced(player.GetEntityID(), GetAllBlackboardDefs().PlayerStateMachine);
    return IsDefined(psmBB) && psmBB.GetInt(GetAllBlackboardDefs().PlayerStateMachine.Vision) == EnumInt(gamePSMVision.Focus);
  }

  private func EnsureMonitorRunning() -> Void {
    if !this.m_monitorRunning {
      this.ScheduleNextMonitorTick();
    }
  }

  private func ScheduleNextMonitorTick() -> Void {
    this.CancelMonitorTimer();
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
    if !IsDefined(ds) {
      return;
    }
    this.m_monitorRunning = true;
    this.m_monitorDelayID = ds.DelayCallback(
      EdgerunnersEncounterTickCallback.Create(this),
      0.5,
      false
    );
  }

  private func CancelMonitorTimer() -> Void {
    if this.m_monitorDelayID != GetInvalidDelayID() {
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
      if IsDefined(ds) {
        ds.CancelCallback(this.m_monitorDelayID);
      }
      this.m_monitorDelayID = GetInvalidDelayID();
    }
    this.m_monitorRunning = false;
  }

  private func ClearAllTrackingWithoutDespawn() -> Void {
    ArrayClear(this.m_pendingWaveRequests);
    ArrayClear(this.m_waveEnemies);
    this.m_badlandsWave = 0;
    this.m_badlandsNeedsRespawn = false;
    this.m_badlandsLaunchSimTime = -999.0;
    this.m_hasExitMappin = false;
    this.m_hasOptionalLootMappin = false;
    this.m_hasGhostPingMappin = false;
    this.m_hasActWaypointMappin = false;
    this.m_actWaypointKind = 0;
    this.m_afterlifeKiwiSpawned = false;
    this.m_hasAfterlifeKiwiMappin = false;
    this.m_afterlifeKiwiPromptIs15Int = false;
    let emptyDialogHubs: DialogChoiceHubs;
    this.m_activeDialogHubID = 0;
    this.m_activeDialogHubs = emptyDialogHubs;
    this.m_dialogChoiceCount = 0;
    this.m_dialogSelectedIndex = 0;
    this.m_dialogInputRegistered = false;
    this.m_spikedBdKnockoutActive = false;
    this.m_spikedBdKnockoutDelayID = GetInvalidDelayID();
    this.m_kiwiSosSmsDelayID = GetInvalidDelayID();
    this.m_falcoLooseEndsSmsDelayID = GetInvalidDelayID();
    this.m_embersTrapTriggered = false;
    this.m_gasStationAmbushSpawned = false;
    this.m_gasStationAmbushActive = false;
    this.m_gasStationWraithsSpawned = 0;
    this.m_hasGasStationKiwiMappin = false;
    this.m_missionLocked = false;
    this.m_lastHudTrackerSig = "";
    this.m_corpoPlazaActive = false;
    this.m_smasherSeenInPlaza = false;
    this.m_corpoPlazaNeedsRespawn = false;
    this.m_engageRefreshTicks = 0;
    this.m_overrideBuffActive = false;
    this.m_davidStabilizeAttempted = false;
    this.m_hasTrackedLoot = false;
    this.m_pendingLaunchKind = EdgerunnersPendingLaunchKind.None;
    this.m_pendingLaunchDelayID = GetInvalidDelayID();
    this.m_pendingLaunchAttemptsLeft = 0;
    this.m_pendingLaunchSettleTicks = 0;
    this.m_hasConstructionNcpdMappin = false;
    this.m_constructionSiteSpawned = false;
    this.m_rebeccaAggroed = false;
    this.m_crewEscalated = false;
    this.m_davidHostile = false;
    this.m_lucyHostile = false;
    this.m_lucyNextHackTime = 0.0;
    this.m_lucyHackIndex = 0;
    this.m_davidSandyActive = false;
    this.m_davidSandyNextToggleTime = 0.0;
    this.m_constructionWeaponThreatTicks = 0;
    this.m_constructionCombatRefreshTicks = 0;
    ArrayClear(this.m_pendingCorpseRequests);
    ArrayClear(this.m_constructionCorpses);
    this.m_hasMainePsychoMappin = false;
    this.m_mainePsychoSpawned = false;
    this.m_maineDorioShardDropped = false;
    this.m_maineFaultShardDropped = false;
    ArrayClear(this.m_pendingMaineCorpseRequests);
    ArrayClear(this.m_maineCorpses);
    ArrayClear(this.m_pendingMaineMaxTacRequests);
    ArrayClear(this.m_maineMaxTac);
    this.m_maineCombatRefreshTicks = 0;
    this.m_maineMaxTacProvoked = false;
    this.m_maineMaxTacStoodDown = false;
    this.m_hasRebeccaAllFoodsMappin = false;
    this.m_rebeccaAllFoodsSpawned = false;
    this.m_rebeccaAllFoodsCombatPresetSet = false;
    this.m_allFoodsRebeccaHitByPlayer = false;
    this.m_allFoodsRebeccaHostile = false;
    this.m_allFoodsRebeccaAlertElapsed = 0.0;
    this.m_allFoodsCombatRefreshTicks = 0;
    this.m_allFoodsRebeccaRefreshTicks = 0;
    ArrayClear(this.m_pendingAllFoodsCorpseRequests);
    ArrayClear(this.m_allFoodsCorpses);
    ArrayClear(this.m_pendingAllFoodsMaelstromRequests);
    ArrayClear(this.m_allFoodsMaelstrom);
    this.m_revengeState = 0;
    this.m_revengeVehicleRequestID = 0u;
    this.m_revengeSpawnRequestTime = 0.0;
    this.m_revengeVehicle = null;
    let emptyRevengeID: EntityID;
    this.m_revengeVehicleID = emptyRevengeID;
    this.m_revengeLucy = null;
    this.m_revengeDavid = null;
    this.m_revengeLucyID = emptyRevengeID;
    this.m_revengeDavidID = emptyRevengeID;
    this.m_revengeAmbushStartTime = 0.0;
    this.m_revengeDismountStartTime = 0.0;
    this.m_revengeDisengageStartTime = 0.0;
    this.m_revengeStallElapsed = 0.0;
    this.m_revengeNextHackTime = 0.0;
    this.m_revengeCombatRefreshTicks = 0;
    this.m_revengeWindowOpened = false;
    this.m_revengeHardUnmountDone = false;
    this.m_hasRevengeNcpdMappin = false;
    this.m_revengeRetryBackoffUntil = 0.0;
    this.m_revengePssArmedByMod = false;
    this.m_revengePssArmTime = 0.0;
    this.m_revengeConsecutiveFailures = 0;
    this.m_revengeChaseEngaged = false;
    this.m_revengeChaseEngageTime = 0.0;
    this.m_revengeLastGateLogTime = -999.0;
  }

  // ---------------------------------------------------------------------------
  // 8. Pre-Afterlife Kabuki Construction Site NCPD Scanner Hustle
  // ---------------------------------------------------------------------------

  // Eligible pre-Afterlife until all 3 crew members are dead or V resolves Kiwi in Afterlife.
  // Intentionally NOT gated on DavidDead == 0 so killing David first keeps the fight & NCPD job live.
  private const func IsConstructionSiteEligible() -> Bool {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGameInstance());
    if !IsDefined(qs) {
      return false;
    }
    if qs.GetFact(EdgerunnersFacts.HoneypotExposed()) != 0
      || qs.GetFact(EdgerunnersFacts.KiwiBreachFailed()) != 0
      || qs.GetFact(EdgerunnersFacts.SmasherAttempted()) != 0
      || qs.GetFact(EdgerunnersFacts.QuestFailed()) != 0
      || qs.GetFact(EdgerunnersFacts.ConstructionNcpdDone()) != 0
      || qs.GetFact(EdgerunnersFacts.RebeccaDead()) != 0
      || qs.GetFact(EdgerunnersFacts.MainePsychoDone()) != 1
      || (qs.GetFact(EdgerunnersFacts.RebeccaPsychoDone()) != 1
        && qs.GetFact(EdgerunnersFacts.RebeccaPsychoFailed()) != 1) {
      return false;
    }
    if qs.GetFact(EdgerunnersFacts.DavidDead()) == 1
      && qs.GetFact(EdgerunnersFacts.RebeccaDead()) == 1
      && qs.GetFact(EdgerunnersFacts.LucyDead()) == 1 {
      return false;
    }
    if this.m_spikedBdKnockoutActive || this.m_badlandsWave != 0 || this.m_corpoPlazaActive {
      return false;
    }
    return true;
  }

  // Native NCPD Scanner Hustle map pin (GangWatchVariant, NO EdgerunnersWorldPinData so vanilla blue NCPD UI renders).
  private func RegisterConstructionSiteNcpdMappin() -> Void {
    this.UnregisterConstructionSiteNcpdMappin();
    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(this.GetGameInstance());
    if !IsDefined(ms) {
      return;
    }
    let data: MappinData;
    data.mappinType = t"Mappins.StaticPointOfInterestMappinDefinition";
    data.variant = gamedataMappinVariant.GangWatchVariant;
    data.active = true;
    data.visibleThroughWalls = false;
    this.m_constructionNcpdMappinID = ms.RegisterMappin(data, EdgerunnersConfig.ConstructionSiteAnchorPosition());
    this.m_hasConstructionNcpdMappin = true;
    this.DebugLog("Registered Kabuki Construction Site native NCPD Scanner map pin.");
  }

  private func UnregisterConstructionSiteNcpdMappin() -> Void {
    if this.m_hasConstructionNcpdMappin {
      let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(this.GetGameInstance());
      if IsDefined(ms) {
        ms.UnregisterMappin(this.m_constructionNcpdMappinID);
      }
      this.m_hasConstructionNcpdMappin = false;
    }
  }

  public func CleanupConstructionSiteEncounter() -> Void {
    this.UnregisterConstructionSiteNcpdMappin();
    this.DespawnConstructionSiteActors();
  }

  private func DespawnConstructionSiteActors() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    if IsDefined(castSys) {
      let liveDavid: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.David);
      if IsDefined(liveDavid) {
        this.DeactivateDavidSandevistan(liveDavid);
      }
      if this.m_constructionSiteSpawned {
        castSys.DespawnCastRole(EdgerunnersCastRole.David);
        castSys.DespawnCastRole(EdgerunnersCastRole.Rebecca);
        castSys.DespawnCastRole(EdgerunnersCastRole.Lucy);
      }
    }
    this.DespawnConstructionCorpses();
    this.m_constructionSiteSpawned = false;
    this.m_rebeccaAggroed = false;
    this.m_crewEscalated = false;
    this.m_davidHostile = false;
    this.m_lucyHostile = false;
    this.m_lucyNextHackTime = 0.0;
    this.m_lucyHackIndex = 0;
    this.m_davidSandyActive = false;
    this.m_davidSandyNextToggleTime = 0.0;
    this.m_constructionWeaponThreatTicks = 0;
    this.m_constructionCombatRefreshTicks = 0;
  }

  private func DespawnConstructionCorpses() -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(this.GetGameInstance());
    let i: Int32 = 0;
    while i < ArraySize(this.m_pendingCorpseRequests) {
      if IsDefined(pss) {
        pss.CancelSpawnRequest(this.m_pendingCorpseRequests[i]);
      }
      i += 1;
    }
    ArrayClear(this.m_pendingCorpseRequests);

    let j: Int32 = 0;
    while j < ArraySize(this.m_constructionCorpses) {
      if IsDefined(pss) && EntityID.IsDefined(this.m_constructionCorpses[j]) {
        pss.RequestDespawn(this.m_constructionCorpses[j]);
      }
      j += 1;
    }
    ArrayClear(this.m_constructionCorpses);
  }

  private func SpawnConstructionCorpseAt(recordID: TweakDBID, x: Float, y: Float, approxZ: Float, faceTarget: Vector4) -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(this.GetGameInstance());
    if !IsDefined(pss) || !IsDefined(TweakDBInterface.GetCharacterRecord(recordID)) {
      return;
    }
    let spawnPos: Vector4 = this.MakeGroundPos(x, y, approxZ);
    let faceDir: Vector4;
    faceDir.X = faceTarget.X - spawnPos.X;
    faceDir.Y = faceTarget.Y - spawnPos.Y;
    faceDir.Z = 0.0;
    faceDir.W = 0.0;

    let xform: WorldTransform;
    WorldTransform.SetPosition(xform, spawnPos);
    WorldTransform.SetOrientationFromDir(xform, Vector4.Normalize2D(faceDir));

    let reqID: Uint32 = pss.RequestUnitSpawn(recordID, xform);
    if reqID != 0u {
      ArrayPush(this.m_pendingCorpseRequests, reqID);
    }
  }

  private func TryHandleConstructionCorpseSpawnFinished(requestResult: SpawnRequestResult) -> Bool {
    let idx: Int32 = this.FindPendingCorpseIndex(requestResult.requestID);
    if idx < 0 {
      return false;
    }
    ArrayErase(this.m_pendingCorpseRequests, idx);
    if !requestResult.success {
      return true;
    }

    let i: Int32 = 0;
    while i < ArraySize(requestResult.spawnedObjects) {
      let npc: ref<NPCPuppet> = requestResult.spawnedObjects[i] as NPCPuppet;
      if IsDefined(npc) {
        ArrayPush(this.m_constructionCorpses, npc.GetEntityID());
        npc.DisableKillReward(true);
        npc.SetIsDefeatMechanicActive(false);
        npc.Kill(null, true, false);
        let vis: ref<VisibleObjectComponent> = npc.GetVisibleObjectComponent();
        if IsDefined(vis) {
          vis.Toggle(false);
        }
      }
      i += 1;
    }
    return true;
  }

  private const func FindPendingCorpseIndex(requestID: Uint32) -> Int32 {
    let i: Int32 = 0;
    while i < ArraySize(this.m_pendingCorpseRequests) {
      if this.m_pendingCorpseRequests[i] == requestID {
        return i;
      }
      i += 1;
    }
    return -1;
  }

  private const func IsTrackedConstructionCorpse(entityID: EntityID) -> Bool {
    let i: Int32 = 0;
    while i < ArraySize(this.m_constructionCorpses) {
      if Equals(this.m_constructionCorpses[i], entityID) {
        return true;
      }
      i += 1;
    }
    return false;
  }

  private func SpawnConstructionSiteScene(qs: ref<QuestsSystem>, castSys: ref<EdgerunnersCastSystem>) -> Void {
    // Clear any leftover All Foods Rebecca actor (e.g. after fast-travel/TP) before spawning the Construction Site trio.
    if this.m_rebeccaAllFoodsSpawned {
      this.DespawnRebeccaAllFoodsActors();
    }
    let anchor: Vector4 = EdgerunnersConfig.ConstructionSiteAnchorPosition();

    this.m_constructionSiteSpawned = true;
    this.m_rebeccaAggroed = false;
    this.m_crewEscalated = false;
    this.m_davidHostile = false;
    this.m_lucyHostile = false;
    this.m_lucyNextHackTime = 0.0;
    this.m_lucyHackIndex = 0;
    this.m_davidSandyActive = false;
    this.m_davidSandyNextToggleTime = 0.0;
    this.m_constructionWeaponThreatTicks = 0;
    this.m_constructionCombatRefreshTicks = 0;

    // Natural chill triangle facing inward toward the Tyger Claw aftermath; Rebecca positioned slightly SW toward entrance.
    if qs.GetFact(EdgerunnersFacts.RebeccaDead()) == 0 {
      let rebPos: Vector4 = this.MakeGroundPos(anchor.X - 1.8, anchor.Y - 2.6, anchor.Z);
      castSys.SpawnIsolatedNeutralCastMemberAt(EdgerunnersCastRole.Rebecca, rebPos, anchor);
    }
    if qs.GetFact(EdgerunnersFacts.DavidDead()) == 0 {
      let davPos: Vector4 = this.MakeGroundPos(anchor.X + 1.6, anchor.Y + 1.4, anchor.Z);
      castSys.SpawnIsolatedNeutralCastMemberAt(EdgerunnersCastRole.David, davPos, anchor);
    }
    if qs.GetFact(EdgerunnersFacts.LucyDead()) == 0 {
      let lucPos: Vector4 = this.MakeGroundPos(anchor.X - 1.2, anchor.Y + 1.8, anchor.Z);
      castSys.SpawnIsolatedNeutralCastMemberAt(EdgerunnersCastRole.Lucy, lucPos, anchor);
    }

    // 4 scattered dead Tyger Claws (2.0-4.5m beside the trio).
    this.SpawnConstructionCorpseAt(t"Character.tyger_claws_biker1_ranged1_nue_ma", anchor.X + 2.4, anchor.Y - 1.8, anchor.Z, anchor);
    this.SpawnConstructionCorpseAt(t"Character.tyger_claws_gangster1_ranged1_copperhead_ma", anchor.X - 2.6, anchor.Y - 0.2, anchor.Z, anchor);
    this.SpawnConstructionCorpseAt(t"Character.tyger_claws_gangster1_ranged1_nue_wa", anchor.X + 0.6, anchor.Y + 3.6, anchor.Z, anchor);
    this.SpawnConstructionCorpseAt(t"Character.tyger_claws_gangster1_melee1_knife_ma", anchor.X + 3.2, anchor.Y + 0.8, anchor.Z, anchor);

    FTLog("[Edgerunners2076] SpawnConstructionSiteScene: spawned Northside Construction Site trio (David, Rebecca, Lucy + 4 dead Tyger Claws).");
  }

  private func TickConstructionSiteEncounter(
    vPos: Vector4,
    player: ref<GameObject>,
    qs: ref<QuestsSystem>,
    stateSys: ref<EdgerunnersStateSystem>,
    castSys: ref<EdgerunnersCastSystem>,
    fb: ref<EdgerunnersFeedbackSystem>
  ) -> Bool {
    let eligible: Bool = this.IsConstructionSiteEligible();
    let anchor: Vector4 = EdgerunnersConfig.ConstructionSiteAnchorPosition();
    let dist2D: Float = Vector4.Distance2D(vPos, anchor);

    // If the hustle already finished (all 3 dead), keep bodies on concrete until V leaves > 110m.
    if !eligible {
      if this.m_hasConstructionNcpdMappin {
        this.UnregisterConstructionSiteNcpdMappin();
      }
      if this.m_constructionSiteSpawned {
        if qs.GetFact(EdgerunnersFacts.ConstructionNcpdDone()) == 1 {
          if dist2D > EdgerunnersConfig.ConstructionSiteDespawnRadius() {
            this.DespawnConstructionSiteActors();
            return false;
          }
          return true;
        }
        this.CleanupConstructionSiteEncounter();
      }
      return false;
    }

    if !this.m_hasConstructionNcpdMappin {
      this.RegisterConstructionSiteNcpdMappin();
    }

    if qs.GetFact(EdgerunnersFacts.ReginaNcpdAlertSent()) == 0 {
      let alertMsgPath: String = stateSys.IsRebeccaDead()
        ? "contacts/regina_jones/edgerunners_construction_ncpd/msg_regina_ncpd_alert_no_rebecca"
        : "contacts/regina_jones/edgerunners_construction_ncpd/msg_regina_ncpd_alert";
      if this.SendNativePhoneSms(
        "contacts/regina_jones",
        "contacts/regina_jones/edgerunners_construction_ncpd",
        alertMsgPath
      ) {
        stateSys.RecordReginaNcpdAlertSent();
      }
    }

    if !this.m_constructionSiteSpawned {
      if dist2D <= EdgerunnersConfig.ConstructionSiteSpawnRadius() && IsDefined(castSys) {
        this.SpawnConstructionSiteScene(qs, castSys);
      }
      return true;
    }

    // Distance despawn (> 110m) leaves NCPD pin active while still eligible.
    if dist2D > EdgerunnersConfig.ConstructionSiteDespawnRadius() {
      this.DespawnConstructionSiteActors();
      return true;
    }

    // Safety check for completion in case all 3 died between ticks.
    this.TryCompleteConstructionSiteNcpd(player, qs, stateSys);
    if qs.GetFact(EdgerunnersFacts.ConstructionNcpdDone()) == 1 {
      return true;
    }

    if !IsDefined(castSys) {
      return true;
    }

    let gi: GameInstance = this.GetGameInstance();
    let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    let rebecca: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Rebecca);
    let david: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.David);
    let lucy: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Lucy);

    // Phase 1: Rebecca-only proximity aggro (<= 12m); David & Lucy stay chill while V is holstered/unarmed.
    if !this.m_rebeccaAggroed && IsDefined(rebecca) && !rebecca.IsDead() {
      if Vector4.Distance(vPos, rebecca.GetWorldPosition()) <= EdgerunnersConfig.ConstructionSiteRebeccaAggroRadius() {
        this.AggroConstructionSiteRebecca(rebecca, player, castSys, fb);
      }
    }

    // Natural weapon-threat escalation: ADS with a drawn non-fist weapon <= 6.0m of David/Lucy
    // escalates immediately; holding a drawn non-fist weapon <= 4.5m escalates after ~1.5s (3 ticks).
    if !this.m_crewEscalated {
      let activeWep: ref<WeaponObject> = ScriptedPuppet.GetActiveWeapon(player);
      let hasDrawnNonFistWeapon: Bool = IsDefined(activeWep) && !WeaponObject.IsFists(activeWep.GetItemID());
      if hasDrawnNonFistWeapon {
        let nearestCrewDist: Float = 999.0;
        if IsDefined(david) && !david.IsDead() {
          let dDav: Float = Vector4.Distance(vPos, david.GetWorldPosition());
          if dDav < nearestCrewDist {
            nearestCrewDist = dDav;
          }
        }
        if IsDefined(lucy) && !lucy.IsDead() {
          let dLuc: Float = Vector4.Distance(vPos, lucy.GetWorldPosition());
          if dLuc < nearestCrewDist {
            nearestCrewDist = dLuc;
          }
        }
        let psmBB: ref<IBlackboard> = GameInstance.GetBlackboardSystem(gi).GetLocalInstanced(player.GetEntityID(), GetAllBlackboardDefs().PlayerStateMachine);
        let isAiming: Bool = IsDefined(psmBB) && psmBB.GetInt(GetAllBlackboardDefs().PlayerStateMachine.UpperBody) == EnumInt(gamePSMUpperBodyStates.Aim);
        if isAiming && nearestCrewDist <= 6.0 {
          this.m_constructionWeaponThreatTicks = 0;
          this.EscalateConstructionSiteCrew(player);
        } else if nearestCrewDist <= 4.5 {
          this.m_constructionWeaponThreatTicks += 1;
          if this.m_constructionWeaponThreatTicks >= 3 {
            this.m_constructionWeaponThreatTicks = 0;
            this.EscalateConstructionSiteCrew(player);
          }
        } else {
          this.m_constructionWeaponThreatTicks = 0;
        }
      } else {
        this.m_constructionWeaponThreatTicks = 0;
      }
    }

    // Keep un-escalated David & Lucy strictly neutral against accidental alert drift.
    let playerAgent: ref<AttitudeAgent> = player.GetAttitudeAgent();
    if !this.m_davidHostile && IsDefined(david) && !david.IsDead() && IsDefined(playerAgent) {
      let davAgent: ref<AttitudeAgent> = david.GetAttitudeAgent();
      if IsDefined(davAgent) && !Equals(davAgent.GetAttitudeTowards(playerAgent), EAIAttitude.AIA_Neutral) {
        davAgent.SetAttitudeTowards(playerAgent, EAIAttitude.AIA_Neutral);
      }
    }
    if !this.m_lucyHostile && IsDefined(lucy) && !lucy.IsDead() && IsDefined(playerAgent) {
      let lucAgent: ref<AttitudeAgent> = lucy.GetAttitudeAgent();
      if IsDefined(lucAgent) && !Equals(lucAgent.GetAttitudeTowards(playerAgent), EAIAttitude.AIA_Neutral) {
        lucAgent.SetAttitudeTowards(playerAgent, EAIAttitude.AIA_Neutral);
      }
    }

    // Path 3 (redundant fallback): HP-drop check on Rebecca -> escalate Lucy & David.
    if !this.m_crewEscalated && IsDefined(rebecca) && !rebecca.IsDead() {
      let sps: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(gi);
      if IsDefined(sps) {
        let rebHpPct: Float = sps.GetStatPoolValue(Cast<StatsObjectID>(rebecca.GetEntityID()), gamedataStatPoolType.Health, true);
        if rebHpPct < 99.5 {
          this.EscalateConstructionSiteCrew(player);
        }
      }
    }

    // Periodic (~2.0s) combat target & threat refresh so hostile crew never lose aggro or drift passive.
    if this.m_rebeccaAggroed || this.m_davidHostile || this.m_lucyHostile {
      this.m_constructionCombatRefreshTicks += 1;
      if this.m_constructionCombatRefreshTicks >= 4 {
        this.m_constructionCombatRefreshTicks = 0;
        if this.m_rebeccaAggroed && IsDefined(rebecca) && !rebecca.IsDead() && !ScriptedPuppet.IsDefeated(rebecca) {
          this.RefreshConstructionMemberCombatTarget(rebecca, player, vPos);
        }
        if this.m_davidHostile && IsDefined(david) && !david.IsDead() && !ScriptedPuppet.IsDefeated(david) {
          this.RefreshConstructionMemberCombatTarget(david, player, vPos);
        }
        if this.m_lucyHostile && IsDefined(lucy) && !lucy.IsDead() && !ScriptedPuppet.IsDefeated(lucy) {
          this.RefreshConstructionMemberCombatTarget(lucy, player, vPos);
        }
      }
    } else {
      this.m_constructionCombatRefreshTicks = 0;
    }

    // Phase 2 active loops: Lucy enemy quickhack cycle & David Sandevistan burst cadence.
    if this.m_lucyHostile && IsDefined(lucy) && !lucy.IsDead() && !ScriptedPuppet.IsDefeated(lucy) {
      if now >= this.m_lucyNextHackTime {
        this.TryUploadLucyQuickhack(lucy, player, now);
      }
    }
    if this.m_davidHostile && IsDefined(david) && !david.IsDead() && !ScriptedPuppet.IsDefeated(david) {
      if this.m_davidSandyActive && now >= this.m_davidSandyNextToggleTime {
        this.DeactivateDavidSandevistan(david);
        this.m_davidSandyNextToggleTime = now + EdgerunnersConfig.ConstructionSiteDavidSandyCooldownSec();
      } else if !this.m_davidSandyActive && now >= this.m_davidSandyNextToggleTime {
        this.ActivateDavidSandevistan(david, now);
      }
    }

    return true;
  }

  private func RefreshConstructionMemberCombatTarget(npc: ref<NPCPuppet>, player: ref<GameObject>, vPos: Vector4) -> Void {
    if !IsDefined(npc) || npc.IsDead() || !IsDefined(player) {
      return;
    }
    NPCPuppet.ChangeHighLevelState(npc, gamedataNPCHighLevelState.Combat);
    let ttc: ref<TargetTrackerComponent> = npc.GetTargetTrackerComponent();
    if IsDefined(ttc) {
      ttc.AddThreat(player, true, vPos, 1.0, 120.0, true);
    }
    TargetTrackingExtension.SetThreatPersistence(npc, player, true, 1u);
    AIActionHelper.TryStartCombatWithTarget(npc, player);
  }

  private func EngageSingleConstructionMember(npc: ref<NPCPuppet>, role: EdgerunnersCastRole, player: ref<GameObject>, castSys: ref<EdgerunnersCastSystem>) -> Void {
    if !IsDefined(npc) || npc.IsDead() || !IsDefined(player) {
      return;
    }
    npc.SetIsDefeatMechanicActive(false);
    let agent: ref<AttitudeAgent> = npc.GetAttitudeAgent();
    let playerAgent: ref<AttitudeAgent> = player.GetAttitudeAgent();
    if IsDefined(agent) {
      agent.SetAttitudeGroup(n"enemyHostile");
      if IsDefined(playerAgent) {
        agent.SetAttitudeTowards(playerAgent, EAIAttitude.AIA_Hostile);
      }
    }
    if IsDefined(castSys) {
      castSys.SetCastRoleHostile(role, true);
    }
    let rmc: ref<ReactionManagerComponent> = npc.GetStimReactionComponent();
    if IsDefined(rmc) {
      rmc.EdgerunnersForceAggressivePreset();
    }
    SenseComponent.RequestMainPresetChange(npc, "Combat");
    let ttc: ref<TargetTrackerComponent> = npc.GetTargetTrackerComponent();
    if IsDefined(ttc) {
      ttc.AddThreat(player, true, player.GetWorldPosition(), 1.0, 120.0, true);
    }
    TargetTrackingExtension.SetThreatPersistence(npc, player, true, 1u);
    NPCPuppet.ChangeHighLevelState(npc, gamedataNPCHighLevelState.Combat);
    AIActionHelper.TryStartCombatWithTarget(npc, player);
  }

  private func AggroConstructionSiteRebecca(
    rebecca: ref<NPCPuppet>,
    player: ref<GameObject>,
    castSys: ref<EdgerunnersCastSystem>,
    fb: ref<EdgerunnersFeedbackSystem>
  ) -> Void {
    if this.m_rebeccaAggroed {
      return;
    }
    this.m_rebeccaAggroed = true;
    this.EngageSingleConstructionMember(rebecca, EdgerunnersCastRole.Rebecca, player, castSys);
    if IsDefined(fb) {
      fb.ShowOnscreenMessage("REBECCA: \"Hey! This salvage is ours, choom — back off!\"", 3.5);
    }
    this.DebugLog("Construction Site Phase 1: Rebecca aggroed solo on proximity.");
  }

  // Called synchronously from DamageSystem.SendDamageEvents when V damages an NPC.
  public func OnConstructionSiteMemberDamagedByPlayer(target: ref<NPCPuppet>) -> Void {
    if !this.m_constructionSiteSpawned || !IsDefined(target) {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let player: ref<GameObject> = this.GetLocalPlayer();
    if !IsDefined(castSys) || !IsDefined(player) {
      return;
    }
    let roleIdx: Int32 = castSys.GetCastRoleByEntityID(target.GetEntityID());
    if roleIdx == EnumInt(EdgerunnersCastRole.Rebecca)
      || roleIdx == EnumInt(EdgerunnersCastRole.David)
      || roleIdx == EnumInt(EdgerunnersCastRole.Lucy) {
      this.EscalateConstructionSiteCrew(player);
    }
  }

  // Called synchronously from NPCPuppet.OnDeath (handles one-shots + David VFX cleanup + $2076 completion).
  public func OnConstructionSiteMemberKilled(npc: ref<NPCPuppet>, role: EdgerunnersCastRole) -> Void {
    if Equals(role, EdgerunnersCastRole.David) && IsDefined(npc) {
      this.DeactivateDavidSandevistan(npc);
    }
    if !this.m_constructionSiteSpawned {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);

    if Equals(role, EdgerunnersCastRole.Rebecca)
      || Equals(role, EdgerunnersCastRole.David)
      || Equals(role, EdgerunnersCastRole.Lucy) {
      if IsDefined(player) {
        this.EscalateConstructionSiteCrew(player);
      }
      if IsDefined(player) && IsDefined(qs) && IsDefined(stateSys) {
        this.TryCompleteConstructionSiteNcpd(player, qs, stateSys);
      }
    }
  }

  private func EscalateConstructionSiteCrew(player: ref<GameObject>) -> Void {
    if !this.m_constructionSiteSpawned || !IsDefined(player) {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    if !IsDefined(castSys) {
      return;
    }
    let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    let newlyEscalated: Bool = !this.m_crewEscalated;
    this.m_crewEscalated = true;

    let rebecca: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Rebecca);
    if !this.m_rebeccaAggroed && IsDefined(rebecca) && !rebecca.IsDead() {
      this.m_rebeccaAggroed = true;
      this.EngageSingleConstructionMember(rebecca, EdgerunnersCastRole.Rebecca, player, castSys);
    }

    let lucy: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Lucy);
    if !this.m_lucyHostile && IsDefined(lucy) && !lucy.IsDead() {
      this.m_lucyHostile = true;
      this.EngageSingleConstructionMember(lucy, EdgerunnersCastRole.Lucy, player, castSys);
      this.TryUploadLucyQuickhack(lucy, player, now);
    }

    let david: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.David);
    if !this.m_davidHostile && IsDefined(david) && !david.IsDead() {
      this.m_davidHostile = true;
      this.EngageSingleConstructionMember(david, EdgerunnersCastRole.David, player, castSys);
      this.ActivateDavidSandevistan(david, now);
    }

    if newlyEscalated {
      this.DebugLog("Construction Site Phase 2: Escalated Lucy (quickhacks) & David (Sandevistan) against V.");
    }
  }

  private func TryUploadLucyQuickhack(lucy: ref<NPCPuppet>, player: ref<GameObject>, now: Float) -> Void {
    if !IsDefined(lucy) || lucy.IsDead() || !IsDefined(player) {
      return;
    }
    if Vector4.Distance(player.GetWorldPosition(), lucy.GetWorldPosition()) > EdgerunnersConfig.ConstructionSiteLucyHackMaxRange() {
      return;
    }
    if StatusEffectSystem.ObjectHasStatusEffect(player, t"AIQuickHackStatusEffect.BeingHacked") {
      this.m_lucyNextHackTime = now + 0.5;
      return;
    }

    let hackID: TweakDBID = t"AIQuickHack.Edgerunners2076_Lucy_Overheat";
    let fallbackID: TweakDBID = t"AIQuickHack.HackOverheat";
    let slot: Int32 = this.m_lucyHackIndex % 5;
    if slot == 1 {
      hackID = t"AIQuickHack.Edgerunners2076_Lucy_Overload";
      fallbackID = t"AIQuickHack.HackOverload";
    } else if slot == 2 {
      hackID = t"AIQuickHack.Edgerunners2076_Lucy_WeaponMalfunction";
      fallbackID = t"AIQuickHack.HackWeaponMalfunction";
    } else if slot == 3 {
      hackID = t"AIQuickHack.Edgerunners2076_Lucy_Blind";
      fallbackID = t"AIQuickHack.HackBlind";
    } else if slot == 4 {
      hackID = t"AIQuickHack.Edgerunners2076_Lucy_Cyberware";
      fallbackID = t"AIQuickHack.HackCyberware";
    }
    this.m_lucyHackIndex += 1;

    let actionRec: wref<ObjectAction_Record> = TweakDBInterface.GetObjectActionRecord(hackID);
    if !IsDefined(actionRec) {
      actionRec = TweakDBInterface.GetObjectActionRecord(fallbackID);
    }
    if !IsDefined(actionRec) {
      actionRec = TweakDBInterface.GetObjectActionRecord(t"AIQuickHack.HackOverheat");
    }
    if IsDefined(actionRec) {
      let evt: ref<HackTargetEvent> = new HackTargetEvent();
      evt.netrunnerID = lucy.GetEntityID();
      evt.targetID = player.GetEntityID();
      evt.objectRecord = actionRec;
      player.QueueEvent(evt);
    }
    this.m_lucyNextHackTime = now + EdgerunnersConfig.ConstructionSiteLucyHackIntervalSec();
  }

  private func ActivateDavidSandevistan(david: ref<NPCPuppet>, now: Float) -> Void {
    if !IsDefined(david) || david.IsDead() {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
    let dur: Float = EdgerunnersConfig.ConstructionSiteDavidSandyDurationSec();
    let dil: Float = EdgerunnersConfig.ConstructionSiteDavidSandyDilation();
    if IsDefined(ses) {
      ses.ApplyStatusEffect(david.GetEntityID(), t"BaseStatusEffect.SandevistanBuff");
    }
    david.UnsetIndividualTimeDilation(n"None");
    david.SetIndividualTimeDilation(n"EdgerunnersDavidSandevistan", dil, 9999.0, n"None", n"None", true, false);
    GameObjectEffectHelper.StartEffectEvent(david, n"sandevistan_high_02");
    this.m_davidSandyActive = true;
    this.m_davidSandyNextToggleTime = now + dur;
  }

  private func DeactivateDavidSandevistan(david: ref<NPCPuppet>) -> Void {
    this.m_davidSandyActive = false;
    if !IsDefined(david) {
      return;
    }
    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(this.GetGameInstance());
    if IsDefined(ses) {
      ses.RemoveStatusEffect(david.GetEntityID(), t"BaseStatusEffect.SandevistanBuff");
    }
    david.UnsetIndividualTimeDilation(n"None");
    GameObjectEffectHelper.StopEffectEvent(david, n"sandevistan_high_02");
    if !david.IsDead() {
      david.SetIndividualTimeDilation(n"EdgerunnersDavidBase", EdgerunnersConfig.DavidBaseTimeDilation(), 9999.0, n"None", n"None", true, false);
    }
  }

  // Strictly fires once when ALL THREE (David, Rebecca, Lucy) are dead pre-Afterlife.
  private func TryCompleteConstructionSiteNcpd(player: ref<GameObject>, qs: ref<QuestsSystem>, stateSys: ref<EdgerunnersStateSystem>) -> Void {
    if qs.GetFact(EdgerunnersFacts.ConstructionNcpdDone()) != 0 {
      return;
    }
    if qs.GetFact(EdgerunnersFacts.HoneypotExposed()) != 0 || qs.GetFact(EdgerunnersFacts.KiwiBreachFailed()) != 0 {
      return;
    }
    if qs.GetFact(EdgerunnersFacts.DavidDead()) != 1
      || qs.GetFact(EdgerunnersFacts.RebeccaDead()) != 1
      || qs.GetFact(EdgerunnersFacts.LucyDead()) != 1 {
      return;
    }

    stateSys.RecordConstructionNcpdDone();
    this.UnregisterConstructionSiteNcpdMappin();

    let gi: GameInstance = this.GetGameInstance();
    let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(gi);
    if IsDefined(ts) && IsDefined(player) {
      ts.GiveItem(player, MarketSystem.Money(), EdgerunnersConfig.ConstructionSiteRewardEddies());
    }
    let uiSys: ref<UISystem> = GameInstance.GetUISystem(gi);
    if IsDefined(uiSys) {
      let doneEvt: ref<NCPDJobDoneEvent> = new NCPDJobDoneEvent();
      doneEvt.levelXPAwarded = 250;
      doneEvt.streetCredXPAwarded = 150;
      uiSys.QueueEvent(doneEvt);
    }
    this.RefreshWorldProgressionWatches();
    this.DebugLog("Kabuki Construction Site NCPD Scanner Hustle completed: paid $2076 + queued NCPDJobDoneEvent.");
  }

  // ---------------------------------------------------------------------------
  // 9. Pre-Afterlife Arroyo West Maine Cyberpsycho Sighting
  // ---------------------------------------------------------------------------

  private const func IsMainePsychoEligible() -> Bool {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGameInstance());
    if !IsDefined(qs) {
      return false;
    }
    if qs.GetFact(EdgerunnersFacts.HoneypotExposed()) != 0
      || qs.GetFact(EdgerunnersFacts.KiwiBreachFailed()) != 0
      || qs.GetFact(EdgerunnersFacts.SmasherAttempted()) != 0
      || qs.GetFact(EdgerunnersFacts.QuestFailed()) != 0
      || qs.GetFact(EdgerunnersFacts.MainePsychoDone()) != 0
      || qs.GetFact(EdgerunnersFacts.MaineDead()) != 0 {
      return false;
    }
    if this.m_spikedBdKnockoutActive || this.m_badlandsWave != 0 || this.m_corpoPlazaActive {
      return false;
    }
    return true;
  }

  // Native Cyberpsycho Sighting POI pin (HuntForPsychoVariant, NO EdgerunnersWorldPinData).
  private func RegisterMainePsychoMappin() -> Void {
    this.UnregisterMainePsychoMappin();
    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(this.GetGameInstance());
    if !IsDefined(ms) {
      return;
    }
    let data: MappinData;
    data.mappinType = t"Mappins.StaticPointOfInterestMappinDefinition";
    data.variant = gamedataMappinVariant.HuntForPsychoVariant;
    data.active = true;
    data.visibleThroughWalls = false;
    this.m_mainePsychoMappinID = ms.RegisterMappin(data, EdgerunnersConfig.MainePsychoAnchorPosition());
    this.m_hasMainePsychoMappin = true;
    this.DebugLog("Registered Arroyo West Maine Cyberpsycho native HuntForPsychoVariant map pin.");
  }

  private func UnregisterMainePsychoMappin() -> Void {
    if this.m_hasMainePsychoMappin {
      let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(this.GetGameInstance());
      if IsDefined(ms) {
        ms.UnregisterMappin(this.m_mainePsychoMappinID);
      }
      this.m_hasMainePsychoMappin = false;
    }
  }

  public func CleanupMainePsychoEncounter() -> Void {
    this.UnregisterMainePsychoMappin();
    this.DespawnMainePsychoActors();
  }

  private func DespawnMainePsychoActors() -> Void {
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(this.GetGameInstance());
    if IsDefined(castSys) && this.m_mainePsychoSpawned {
      castSys.DespawnCastRole(EdgerunnersCastRole.Maine);
    }
    this.DespawnMainePsychoCorpses();
    this.DespawnMainePsychoMaxTac();
    this.m_mainePsychoSpawned = false;
  }

  private func DespawnMainePsychoMaxTac() -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(this.GetGameInstance());
    let i: Int32 = 0;
    while i < ArraySize(this.m_pendingMaineMaxTacRequests) {
      if IsDefined(pss) && IsDefined(this.m_pendingMaineMaxTacRequests[i]) {
        pss.CancelSpawnRequest(this.m_pendingMaineMaxTacRequests[i].requestID);
      }
      i += 1;
    }
    ArrayClear(this.m_pendingMaineMaxTacRequests);

    let j: Int32 = 0;
    while j < ArraySize(this.m_maineMaxTac) {
      if IsDefined(pss) && IsDefined(this.m_maineMaxTac[j]) && EntityID.IsDefined(this.m_maineMaxTac[j].entityID) {
        pss.RequestDespawn(this.m_maineMaxTac[j].entityID);
      }
      j += 1;
    }
    ArrayClear(this.m_maineMaxTac);
    this.m_maineCombatRefreshTicks = 0;
    this.m_maineMaxTacProvoked = false;
    this.m_maineMaxTacStoodDown = false;
  }

  private func DespawnMainePsychoCorpses() -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(this.GetGameInstance());
    let i: Int32 = 0;
    while i < ArraySize(this.m_pendingMaineCorpseRequests) {
      if IsDefined(pss) && IsDefined(this.m_pendingMaineCorpseRequests[i]) {
        pss.CancelSpawnRequest(this.m_pendingMaineCorpseRequests[i].requestID);
      }
      i += 1;
    }
    ArrayClear(this.m_pendingMaineCorpseRequests);

    let j: Int32 = 0;
    while j < ArraySize(this.m_maineCorpses) {
      if IsDefined(pss) && EntityID.IsDefined(this.m_maineCorpses[j]) {
        pss.RequestDespawn(this.m_maineCorpses[j]);
      }
      j += 1;
    }
    ArrayClear(this.m_maineCorpses);
  }

  private func SpawnMainePsychoCorpseAt(recordID: TweakDBID, x: Float, y: Float, approxZ: Float, faceTarget: Vector4) -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(this.GetGameInstance());
    if !IsDefined(pss) || !IsDefined(TweakDBInterface.GetCharacterRecord(recordID)) {
      return;
    }
    let spawnPos: Vector4 = this.MakeGroundPos(x, y, approxZ);
    let faceDir: Vector4;
    faceDir.X = faceTarget.X - spawnPos.X;
    faceDir.Y = faceTarget.Y - spawnPos.Y;
    faceDir.Z = 0.0;
    faceDir.W = 0.0;
    let normDir: Vector4 = Vector4.Normalize2D(faceDir);
    let dirRot: EulerAngles = Vector4.ToRotation(normDir);
    dirRot.Pitch = 0.0;
    dirRot.Roll = 0.0;

    let xform: WorldTransform;
    WorldTransform.SetPosition(xform, spawnPos);
    WorldTransform.SetOrientationFromDir(xform, normDir);

    let reqID: Uint32 = pss.RequestUnitSpawn(recordID, xform);
    if reqID != 0u {
      let pending: ref<EdgerunnersPendingWaveSpawn> = new EdgerunnersPendingWaveSpawn();
      pending.requestID = reqID;
      pending.targetPos = spawnPos;
      pending.targetRot = dirRot;
      pending.hasTargetTransform = true;
      ArrayPush(this.m_pendingMaineCorpseRequests, pending);
    }
  }

  private const func FindPendingMaineCorpseIndex(requestID: Uint32) -> Int32 {
    let i: Int32 = 0;
    while i < ArraySize(this.m_pendingMaineCorpseRequests) {
      if IsDefined(this.m_pendingMaineCorpseRequests[i]) && this.m_pendingMaineCorpseRequests[i].requestID == requestID {
        return i;
      }
      i += 1;
    }
    return -1;
  }

  private func TryHandleMaineCorpseSpawnFinished(requestResult: SpawnRequestResult) -> Bool {
    let idx: Int32 = this.FindPendingMaineCorpseIndex(requestResult.requestID);
    if idx < 0 {
      return false;
    }
    let pending: ref<EdgerunnersPendingWaveSpawn> = this.m_pendingMaineCorpseRequests[idx];
    ArrayErase(this.m_pendingMaineCorpseRequests, idx);
    if !requestResult.success {
      return true;
    }
    let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(this.GetGameInstance());
    let i: Int32 = 0;
    while i < ArraySize(requestResult.spawnedObjects) {
      let npc: ref<NPCPuppet> = requestResult.spawnedObjects[i] as NPCPuppet;
      if IsDefined(npc) {
        if IsDefined(pending) && pending.hasTargetTransform && IsDefined(tp) {
          tp.Teleport(npc, pending.targetPos, pending.targetRot);
        }
        ArrayPush(this.m_maineCorpses, npc.GetEntityID());
        npc.DisableKillReward(true);
        npc.SetIsDefeatMechanicActive(false);
        npc.Kill(null, true, false);
        let vis: ref<VisibleObjectComponent> = npc.GetVisibleObjectComponent();
        if IsDefined(vis) {
          vis.Toggle(false);
        }
      }
      i += 1;
    }
    return true;
  }

  private func SpawnMainePsychoMaxTacAt(recordID: TweakDBID, x: Float, y: Float, approxZ: Float, faceTarget: Vector4) -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(this.GetGameInstance());
    if !IsDefined(pss) || !IsDefined(TweakDBInterface.GetCharacterRecord(recordID)) {
      return;
    }
    let spawnPos: Vector4 = this.MakeGroundPos(x, y, approxZ);
    let faceDir: Vector4;
    faceDir.X = faceTarget.X - spawnPos.X;
    faceDir.Y = faceTarget.Y - spawnPos.Y;
    faceDir.Z = 0.0;
    faceDir.W = 0.0;
    let normDir: Vector4 = Vector4.Normalize2D(faceDir);
    let dirRot: EulerAngles = Vector4.ToRotation(normDir);
    dirRot.Pitch = 0.0;
    dirRot.Roll = 0.0;

    let xform: WorldTransform;
    WorldTransform.SetPosition(xform, spawnPos);
    WorldTransform.SetOrientationFromDir(xform, normDir);

    let reqID: Uint32 = pss.RequestUnitSpawn(recordID, xform);
    if reqID != 0u {
      let pending: ref<EdgerunnersPendingWaveSpawn> = new EdgerunnersPendingWaveSpawn();
      pending.requestID = reqID;
      pending.targetPos = spawnPos;
      pending.targetRot = dirRot;
      pending.hasTargetTransform = true;
      ArrayPush(this.m_pendingMaineMaxTacRequests, pending);
    }
  }

  private const func FindPendingMaineMaxTacIndex(requestID: Uint32) -> Int32 {
    let i: Int32 = 0;
    while i < ArraySize(this.m_pendingMaineMaxTacRequests) {
      if IsDefined(this.m_pendingMaineMaxTacRequests[i]) && this.m_pendingMaineMaxTacRequests[i].requestID == requestID {
        return i;
      }
      i += 1;
    }
    return -1;
  }

  private func TryHandleMaineMaxTacSpawnFinished(requestResult: SpawnRequestResult) -> Bool {
    let idx: Int32 = this.FindPendingMaineMaxTacIndex(requestResult.requestID);
    if idx < 0 {
      return false;
    }
    let pending: ref<EdgerunnersPendingWaveSpawn> = this.m_pendingMaineMaxTacRequests[idx];
    ArrayErase(this.m_pendingMaineMaxTacRequests, idx);
    if !requestResult.success {
      return true;
    }

    let gi: GameInstance = this.GetGameInstance();
    let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(gi);
    let player: ref<GameObject> = this.GetLocalPlayer();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let maine: ref<NPCPuppet> = IsDefined(castSys) ? castSys.GetLivePuppetForRole(EdgerunnersCastRole.Maine) : null;
    let maineActive: Bool = IsDefined(qs)
      && qs.GetFact(EdgerunnersFacts.MainePsychoDone()) == 0
      && IsDefined(maine)
      && !maine.IsDead()
      && !ScriptedPuppet.IsDefeated(maine);

    let i: Int32 = 0;
    while i < ArraySize(requestResult.spawnedObjects) {
      let npc: ref<NPCPuppet> = requestResult.spawnedObjects[i] as NPCPuppet;
      if IsDefined(npc) {
        if IsDefined(pending) && pending.hasTargetTransform && IsDefined(tp) {
          tp.Teleport(npc, pending.targetPos, pending.targetRot);
        }
        AISquadHelper.LeaveAllSquads(npc);

        let agent: ref<AttitudeAgent> = npc.GetAttitudeAgent();
        if IsDefined(agent) {
          agent.SetAttitudeGroup(n"neutral");
          if !this.m_maineMaxTacProvoked && IsDefined(player) && IsDefined(player.GetAttitudeAgent()) {
            agent.SetAttitudeTowards(player.GetAttitudeAgent(), EAIAttitude.AIA_Neutral);
          }
        }

        let rec: ref<EdgerunnersWaveEnemy> = new EdgerunnersWaveEnemy();
        rec.entityID = npc.GetEntityID();
        rec.puppet = npc;
        ArrayPush(this.m_maineMaxTac, rec);

        if maineActive {
          this.PairMaineAndMaxTacCombat(maine, npc, player);
        }
      }
      i += 1;
    }
    return true;
  }

  private func PairMaineAndMaxTacCombat(maine: ref<NPCPuppet>, maxtac: ref<NPCPuppet>, player: ref<GameObject>) -> Void {
    if !IsDefined(maine) || maine.IsDead() || ScriptedPuppet.IsDefeated(maine)
      || !IsDefined(maxtac) || maxtac.IsDead() || ScriptedPuppet.IsDefeated(maxtac) {
      return;
    }
    let maineAgent: ref<AttitudeAgent> = maine.GetAttitudeAgent();
    let mtAgent: ref<AttitudeAgent> = maxtac.GetAttitudeAgent();
    let playerAgent: ref<AttitudeAgent> = IsDefined(player) ? player.GetAttitudeAgent() : null;
    if IsDefined(maineAgent) && IsDefined(mtAgent) {
      maineAgent.SetAttitudeTowards(mtAgent, EAIAttitude.AIA_Hostile);
      mtAgent.SetAttitudeTowards(maineAgent, EAIAttitude.AIA_Hostile);
      if !this.m_maineMaxTacProvoked && IsDefined(playerAgent) {
        mtAgent.SetAttitudeTowards(playerAgent, EAIAttitude.AIA_Neutral);
      }
    }

    if !maine.IsAggressive() {
      let maineRmc: ref<ReactionManagerComponent> = maine.GetStimReactionComponent();
      if IsDefined(maineRmc) {
        maineRmc.EdgerunnersForceAggressivePreset();
      }
    }
    if !maxtac.IsAggressive() {
      let mtRmc: ref<ReactionManagerComponent> = maxtac.GetStimReactionComponent();
      if IsDefined(mtRmc) {
        mtRmc.EdgerunnersForceAggressivePreset();
      }
    }

    let maineInCombat: Bool = Equals(maine.GetHighLevelStateFromBlackboard(), gamedataNPCHighLevelState.Combat);
    let mtInCombat: Bool = Equals(maxtac.GetHighLevelStateFromBlackboard(), gamedataNPCHighLevelState.Combat);

    if !maineInCombat {
      SenseComponent.RequestMainPresetChange(maine, "Combat");
      let maineTtc: ref<TargetTrackerComponent> = maine.GetTargetTrackerComponent();
      if IsDefined(maineTtc) {
        maineTtc.AddThreat(maxtac, true, maxtac.GetWorldPosition(), 1.0, 120.0, true);
      }
      TargetTrackingExtension.SetThreatPersistence(maine, maxtac, true, 1u);
      NPCPuppet.ChangeHighLevelState(maine, gamedataNPCHighLevelState.Combat);
      AIActionHelper.TryStartCombatWithTarget(maine, maxtac);
      let maineAi: ref<AIHumanComponent> = maine.GetAIControllerComponent();
      if IsDefined(maineAi) {
        let curMaineTarget: wref<GameObject> = FromVariant<wref<GameObject>>(maineAi.GetBehaviorArgument(n"CombatTarget"));
        let curMaineTargetNpc: ref<NPCPuppet> = curMaineTarget as NPCPuppet;
        if !IsDefined(curMaineTarget) || (IsDefined(curMaineTargetNpc) && (curMaineTargetNpc.IsDead() || ScriptedPuppet.IsDefeated(curMaineTargetNpc))) {
          let mtObj: wref<GameObject> = maxtac;
          maineAi.SetBehaviorArgument(n"CombatTarget", ToVariant(mtObj));
        }
      }
    }

    if !mtInCombat {
      SenseComponent.RequestMainPresetChange(maxtac, "Combat");
      let maineTtc2: ref<TargetTrackerComponent> = maine.GetTargetTrackerComponent();
      if IsDefined(maineTtc2) {
        maineTtc2.AddThreat(maxtac, true, maxtac.GetWorldPosition(), 1.0, 120.0, true);
      }
      TargetTrackingExtension.SetThreatPersistence(maine, maxtac, true, 1u);
      let mtTtc: ref<TargetTrackerComponent> = maxtac.GetTargetTrackerComponent();
      if IsDefined(mtTtc) {
        mtTtc.AddThreat(maine, true, maine.GetWorldPosition(), 1.0, 120.0, true);
      }
      TargetTrackingExtension.SetThreatPersistence(maxtac, maine, true, 1u);
      NPCPuppet.ChangeHighLevelState(maxtac, gamedataNPCHighLevelState.Combat);
      AIActionHelper.TryStartCombatWithTarget(maxtac, maine);
      let mtAi: ref<AIHumanComponent> = maxtac.GetAIControllerComponent();
      if IsDefined(mtAi) {
        let curMtTarget: wref<GameObject> = FromVariant<wref<GameObject>>(mtAi.GetBehaviorArgument(n"CombatTarget"));
        let curMtTargetNpc: ref<NPCPuppet> = curMtTarget as NPCPuppet;
        if !IsDefined(curMtTarget) || (IsDefined(curMtTargetNpc) && (curMtTargetNpc.IsDead() || ScriptedPuppet.IsDefeated(curMtTargetNpc))) {
          let maineObj: wref<GameObject> = maine;
          mtAi.SetBehaviorArgument(n"CombatTarget", ToVariant(maineObj));
        }
      }
    }
  }

  private func RefreshMaineAndMaxTacCombat(maine: ref<NPCPuppet>, player: ref<GameObject>) -> Void {
    if !IsDefined(maine) || maine.IsDead() || ScriptedPuppet.IsDefeated(maine) {
      return;
    }
    let i: Int32 = 0;
    while i < ArraySize(this.m_maineMaxTac) {
      let rec: ref<EdgerunnersWaveEnemy> = this.m_maineMaxTac[i];
      if IsDefined(rec) && IsDefined(rec.puppet) && !rec.puppet.IsDead() && !ScriptedPuppet.IsDefeated(rec.puppet) {
        this.PairMaineAndMaxTacCombat(maine, rec.puppet, player);
      }
      i += 1;
    }
  }

  public func OnMaineMaxTacDamagedByPlayer(npc: ref<NPCPuppet>) -> Void {
    if !this.m_mainePsychoSpawned || !IsDefined(npc) {
      return;
    }
    if !this.HasMaineMaxTacEntity(npc.GetEntityID()) {
      return;
    }
    this.m_maineMaxTacProvoked = true;
    let player: ref<GameObject> = this.GetLocalPlayer();
    let playerAgent: ref<AttitudeAgent> = IsDefined(player) ? player.GetAttitudeAgent() : null;
    if !IsDefined(player) || !IsDefined(playerAgent) {
      return;
    }
    let vPos: Vector4 = player.GetWorldPosition();
    let i: Int32 = 0;
    while i < ArraySize(this.m_maineMaxTac) {
      let rec: ref<EdgerunnersWaveEnemy> = this.m_maineMaxTac[i];
      if IsDefined(rec) && IsDefined(rec.puppet) && !rec.puppet.IsDead() && !ScriptedPuppet.IsDefeated(rec.puppet) {
        let mtAgent: ref<AttitudeAgent> = rec.puppet.GetAttitudeAgent();
        if IsDefined(mtAgent) {
          mtAgent.SetAttitudeTowards(playerAgent, EAIAttitude.AIA_Hostile);
        }
        let mtTtc: ref<TargetTrackerComponent> = rec.puppet.GetTargetTrackerComponent();
        if IsDefined(mtTtc) {
          mtTtc.AddThreat(player, true, vPos, 1.0, 120.0, true);
        }
        NPCPuppet.ChangeHighLevelState(rec.puppet, gamedataNPCHighLevelState.Combat);
        AIActionHelper.TryStartCombatWithTarget(rec.puppet, player);
      }
      i += 1;
    }
  }

  private func StandDownMaineMaxTac(player: ref<GameObject>, castSys: ref<EdgerunnersCastSystem>) -> Void {
    if this.m_maineMaxTacStoodDown {
      return;
    }
    this.m_maineMaxTacStoodDown = true;
    let maine: ref<NPCPuppet> = IsDefined(castSys) ? castSys.GetLivePuppetForRole(EdgerunnersCastRole.Maine) : null;
    let playerAgent: ref<AttitudeAgent> = IsDefined(player) ? player.GetAttitudeAgent() : null;

    let i: Int32 = 0;
    while i < ArraySize(this.m_maineMaxTac) {
      let rec: ref<EdgerunnersWaveEnemy> = this.m_maineMaxTac[i];
      if IsDefined(rec) && IsDefined(rec.puppet) && !rec.puppet.IsDead() && !ScriptedPuppet.IsDefeated(rec.puppet) {
        let mtTtc: ref<TargetTrackerComponent> = rec.puppet.GetTargetTrackerComponent();
        if IsDefined(maine) {
          if IsDefined(mtTtc) {
            mtTtc.RemoveThreat(mtTtc.MapThreat(maine));
          }
          TargetTrackingExtension.SetThreatPersistence(rec.puppet, maine, false, 1u);
        }
        if !this.m_maineMaxTacProvoked {
          let mtAgent: ref<AttitudeAgent> = rec.puppet.GetAttitudeAgent();
          if IsDefined(mtAgent) && IsDefined(playerAgent) {
            mtAgent.SetAttitudeTowards(playerAgent, EAIAttitude.AIA_Neutral);
          }
          if IsDefined(player) && IsDefined(mtTtc) {
            mtTtc.RemoveThreat(mtTtc.MapThreat(player));
          }
          NPCPuppet.ChangeHighLevelState(rec.puppet, gamedataNPCHighLevelState.Alerted);
        }
      }
      i += 1;
    }
  }

  // Atomic GiveItem -> SpawnItemDropOfManyItems(..., n"playerDropBag", ...) with SpawnItemDrop fallback & RemoveItem rollback.
  private func SpawnMainePsychoShardAt(player: ref<GameObject>, itemTdbid: TweakDBID, journalPath: String, x: Float, y: Float, approxZ: Float) -> Bool {
    let gi: GameInstance = this.GetGameInstance();
    let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(gi);
    let lm: ref<LootManager> = GameInstance.GetLootManager(gi);
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    if !IsDefined(player) || !IsDefined(ts) || !IsDefined(lm) || !IsDefined(TweakDBInterface.GetItemRecord(itemTdbid)) {
      return false;
    }
    let itemID: ItemID = ItemID.FromTDBID(itemTdbid);
    if ts.GetItemQuantity(player, itemID) > 0 {
      return true;
    }
    if IsDefined(jm) {
      let jEntry: wref<JournalEntry> = jm.GetEntryByString(journalPath, "gameJournalOnscreen");
      if IsDefined(jEntry) && !Equals(jm.GetEntryState(jEntry), gameJournalEntryState.Inactive) {
        return true;
      }
    }

    let dropPos: Vector4 = this.MakeGroundPos(x, y, approxZ);
    dropPos.Z += 0.04;
    let rot: Quaternion;
    Quaternion.SetIdentity(rot);

    let qtyBefore: Int32 = ts.GetItemQuantity(player, itemID);
    ts.GiveItem(player, itemID, 1);

    let instructions: array<DropInstruction>;
    ArrayPush(instructions, DropInstruction.Create(itemID, 1));
    let spawned: Bool = lm.SpawnItemDropOfManyItems(player, instructions, n"playerDropBag", dropPos, rot);
    if !spawned {
      spawned = lm.SpawnItemDrop(player, itemID, dropPos, rot);
    }
    if !spawned {
      if ts.GetItemQuantity(player, itemID) > qtyBefore {
        ts.RemoveItem(player, itemID, 1);
      }
      this.DebugLog(s"Maine shard drop spawn failed for \(TDBID.ToStringDEBUG(itemTdbid)); rolled back item.");
      return false;
    }
    return true;
  }

  private func SpawnMainePsychoScene(player: ref<GameObject>, castSys: ref<EdgerunnersCastSystem>) -> Void {
    let anchor: Vector4 = EdgerunnersConfig.MainePsychoAnchorPosition();
    let approach: Vector4 = EdgerunnersConfig.MainePsychoSafeApproachPosition();

    this.m_mainePsychoSpawned = true;
    this.m_maineCombatRefreshTicks = 0;
    this.m_maineMaxTacProvoked = false;
    this.m_maineMaxTacStoodDown = false;

    let mainePos: Vector4 = this.MakeGroundPos(anchor.X, anchor.Y, anchor.Z);
    castSys.SpawnCastMemberAt(EdgerunnersCastRole.Maine, mainePos, approach, true, false);

    // 4 fallen Trauma Team corpses in the inner kill zone (~2.8m-5.8m, clear of both shard spots).
    this.SpawnMainePsychoCorpseAt(t"Character.trauma_soldier_ranged2_dian_ma", anchor.X - 0.4, anchor.Y + 3.6, anchor.Z, anchor);
    this.SpawnMainePsychoCorpseAt(t"Character.trauma_soldier_ranged2_dian_ma", anchor.X + 3.2, anchor.Y + 2.8, anchor.Z, anchor);
    this.SpawnMainePsychoCorpseAt(t"Character.trauma_soldier_shotgun2_zhuo_ma_rare", anchor.X - 3.8, anchor.Y - 1.8, anchor.Z, anchor);
    this.SpawnMainePsychoCorpseAt(t"Character.trauma_rare_officer_chao_ma", anchor.X + 0.8, anchor.Y - 4.4, anchor.Z, anchor);

    // 10 fallen normal NCPD cop corpses fanned in a non-overlapping mid-ring (~6.5m-8.0m, >=3.2m separation).
    this.SpawnMainePsychoCorpseAt(t"Character.ncpd_police_ranged2_lexington_ma", anchor.X - 5.6, anchor.Y + 3.4, anchor.Z, anchor);
    this.SpawnMainePsychoCorpseAt(t"Character.ncpd_police_ranged2_lexington_wa", anchor.X - 2.8, anchor.Y + 6.2, anchor.Z, anchor);
    this.SpawnMainePsychoCorpseAt(t"Character.ncpd_police_ranged2_saratoga_ma", anchor.X + 2.4, anchor.Y + 6.6, anchor.Z, anchor);
    this.SpawnMainePsychoCorpseAt(t"Character.ncpd_police_ranged2_saratoga_wa", anchor.X + 6.4, anchor.Y + 3.8, anchor.Z, anchor);
    this.SpawnMainePsychoCorpseAt(t"Character.ncpd_police_ranged2_copperhead_ma", anchor.X + 7.2, anchor.Y - 0.8, anchor.Z, anchor);
    this.SpawnMainePsychoCorpseAt(t"Character.ncpd_police_ranged2_copperhead_wa", anchor.X + 5.4, anchor.Y - 5.2, anchor.Z, anchor);
    this.SpawnMainePsychoCorpseAt(t"Character.ncpd_police_melee2_baton_ma", anchor.X + 1.2, anchor.Y - 7.8, anchor.Z, anchor);
    this.SpawnMainePsychoCorpseAt(t"Character.ncpd_police_melee2_baton_wa", anchor.X - 3.6, anchor.Y - 6.6, anchor.Z, anchor);
    this.SpawnMainePsychoCorpseAt(t"Character.ncpd_constable_ranged1_lexington_ma", anchor.X - 7.2, anchor.Y - 3.4, anchor.Z, anchor);
    this.SpawnMainePsychoCorpseAt(t"Character.ncpd_inspector_ranged1_lexington_ma", anchor.X - 6.8, anchor.Y + 0.4, anchor.Z, anchor);

    // 6 additional fallen normal NCPD cop corpses in the outer-mid ring (~9.4m-10.0m, WNW corridor clear; 16 NCPD + 4 Trauma Team = 20 total).
    this.SpawnMainePsychoCorpseAt(t"Character.ncpd_police_ranged2_saratoga_ma", anchor.X - 0.8, anchor.Y + 9.4, anchor.Z, anchor);
    this.SpawnMainePsychoCorpseAt(t"Character.ncpd_police_ranged2_copperhead_wa", anchor.X + 9.2, anchor.Y + 2.8, anchor.Z, anchor);
    this.SpawnMainePsychoCorpseAt(t"Character.ncpd_police_ranged2_lexington_wa", anchor.X + 8.8, anchor.Y - 4.6, anchor.Z, anchor);
    this.SpawnMainePsychoCorpseAt(t"Character.ncpd_police_melee2_baton_ma", anchor.X + 4.4, anchor.Y - 8.8, anchor.Z, anchor);
    this.SpawnMainePsychoCorpseAt(t"Character.ncpd_constable_melee1_baton_ma", anchor.X - 1.6, anchor.Y - 9.4, anchor.Z, anchor);
    this.SpawnMainePsychoCorpseAt(t"Character.ncpd_inspector_melee1_baton_ma", anchor.X - 7.6, anchor.Y - 6.4, anchor.Z, anchor);

    // 8 live MaxTac elites (all 6 Edgerunners2076_MaineMaxTac_* archetypes) in a well-spaced outer tactical ring (~11.5m-18.0m)
    // facing Maine, leaving the WNW approach corridor toward MainePsychoSafeApproachPosition (-742, -1558) unobstructed.
    this.SpawnMainePsychoMaxTacAt(t"Character.Edgerunners2076_MaineMaxTac_MeleeMa", anchor.X + 6.5, anchor.Y + 9.5, anchor.Z, mainePos);
    this.SpawnMainePsychoMaxTacAt(t"Character.Edgerunners2076_MaineMaxTac_ShotgunMa", anchor.X + 11.8, anchor.Y - 3.2, anchor.Z, mainePos);
    this.SpawnMainePsychoMaxTacAt(t"Character.Edgerunners2076_MaineMaxTac_ShotgunMa", anchor.X - 10.8, anchor.Y - 6.2, anchor.Z, mainePos);
    this.SpawnMainePsychoMaxTacAt(t"Character.Edgerunners2076_MaineMaxTac_RifleMa", anchor.X - 3.5, anchor.Y + 14.2, anchor.Z, mainePos);
    this.SpawnMainePsychoMaxTacAt(t"Character.Edgerunners2076_MaineMaxTac_RifleWa", anchor.X + 12.8, anchor.Y + 7.6, anchor.Z, mainePos);
    this.SpawnMainePsychoMaxTacAt(t"Character.Edgerunners2076_MaineMaxTac_GunnerMb", anchor.X + 14.8, anchor.Y + 1.5, anchor.Z, mainePos);
    this.SpawnMainePsychoMaxTacAt(t"Character.Edgerunners2076_MaineMaxTac_GunnerMb", anchor.X + 2.2, anchor.Y - 15.2, anchor.Z, mainePos);
    this.SpawnMainePsychoMaxTacAt(t"Character.Edgerunners2076_MaineMaxTac_SniperWa", anchor.X + 7.8, anchor.Y - 16.8, anchor.Z, mainePos);

    // Drop the 2 readable shards at distinct ground spots near the fallen corpses (guarded against duplicate drops).
    if !this.m_maineDorioShardDropped {
      this.m_maineDorioShardDropped = this.SpawnMainePsychoShardAt(
        player,
        t"Items.Edgerunners2076_Shard_MaineDorio",
        "onscreens/emails/edgerunners2076/shard_maine_dorio",
        anchor.X - 2.6,
        anchor.Y + 1.8,
        anchor.Z
      );
    }
    if !this.m_maineFaultShardDropped {
      this.m_maineFaultShardDropped = this.SpawnMainePsychoShardAt(
        player,
        t"Items.Edgerunners2076_Shard_IsThisMyFault",
        "onscreens/emails/edgerunners2076/shard_is_this_my_fault",
        anchor.X + 2.7,
        anchor.Y - 1.4,
        anchor.Z
      );
    }

    this.DebugLog("Spawned Arroyo West Maine Cyberpsycho scene (hostile Maine, 4 Trauma Team + 16 NCPD corpses, 8 live MaxTac, 2 readable shards).");
  }

  private func CompleteMaineCyberpsycho(peaceful: Bool, player: ref<GameObject>, qs: ref<QuestsSystem>, stateSys: ref<EdgerunnersStateSystem>) -> Void {
    if qs.GetFact(EdgerunnersFacts.MainePsychoDone()) != 0 {
      return;
    }
    if qs.GetFact(EdgerunnersFacts.HoneypotExposed()) != 0 || qs.GetFact(EdgerunnersFacts.KiwiBreachFailed()) != 0 {
      return;
    }

    stateSys.RecordMainePsychoCompleted(peaceful);
    this.UnregisterMainePsychoMappin();

    let gi: GameInstance = this.GetGameInstance();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    this.StandDownMaineMaxTac(player, castSys);
    let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(gi);
    let reward: Int32 = peaceful
      ? EdgerunnersConfig.MainePsychoPeacefulRewardEddies()
      : EdgerunnersConfig.MainePsychoLethalRewardEddies();
    if IsDefined(ts) && IsDefined(player) {
      ts.GiveItem(player, MarketSystem.Money(), reward);
    }

    let uiSys: ref<UISystem> = GameInstance.GetUISystem(gi);
    if IsDefined(uiSys) {
      let doneEvt: ref<NCPDJobDoneEvent> = new NCPDJobDoneEvent();
      doneEvt.levelXPAwarded = peaceful ? 350 : 250;
      doneEvt.streetCredXPAwarded = peaceful ? 250 : 150;
      uiSys.QueueEvent(doneEvt);
    }

    let msgPath: String = peaceful
      ? "contacts/regina_jones/edgerunners_maine_psycho/msg_regina_maine_peaceful"
      : "contacts/regina_jones/edgerunners_maine_psycho/msg_regina_maine_lethal";
    this.SendNativePhoneSms(
      "contacts/regina_jones",
      "contacts/regina_jones/edgerunners_maine_psycho",
      msgPath
    );

    this.RefreshWorldProgressionWatches();
    this.DebugLog(s"Maine Cyberpsycho completed (peaceful=\(peaceful), reward=$\(reward)).");
  }

  public func OnMaineCyberpsychoKilled(npc: ref<NPCPuppet>) -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let player: ref<GameObject> = this.GetLocalPlayer();
    if !IsDefined(qs) || !IsDefined(stateSys) {
      return;
    }
    if this.m_mainePsychoSpawned && qs.GetFact(EdgerunnersFacts.MainePsychoDone()) == 0 {
      this.CompleteMaineCyberpsycho(false, player, qs, stateSys);
    }
  }

  private func TickMainePsychoEncounter(
    vPos: Vector4,
    player: ref<GameObject>,
    qs: ref<QuestsSystem>,
    stateSys: ref<EdgerunnersStateSystem>,
    castSys: ref<EdgerunnersCastSystem>
  ) -> Bool {
    let eligible: Bool = this.IsMainePsychoEligible();
    let anchor: Vector4 = EdgerunnersConfig.MainePsychoAnchorPosition();
    let dist2D: Float = Vector4.Distance2D(vPos, anchor);

    if !eligible {
      if this.m_hasMainePsychoMappin {
        this.UnregisterMainePsychoMappin();
      }
      if this.m_mainePsychoSpawned {
        if qs.GetFact(EdgerunnersFacts.MainePsychoDone()) == 1 {
          if !this.m_maineMaxTacStoodDown {
            this.StandDownMaineMaxTac(player, castSys);
          }
          if dist2D > EdgerunnersConfig.MainePsychoDespawnRadius() {
            this.DespawnMainePsychoActors();
            return false;
          }
          return true;
        }
        this.CleanupMainePsychoEncounter();
      }
      return false;
    }

    if !this.m_hasMainePsychoMappin {
      this.RegisterMainePsychoMappin();
    }

    if qs.GetFact(EdgerunnersFacts.MainePsychoSmsSent()) == 0 {
      if this.SendNativePhoneSms(
        "contacts/regina_jones",
        "contacts/regina_jones/edgerunners_maine_psycho",
        "contacts/regina_jones/edgerunners_maine_psycho/msg_regina_maine_brief"
      ) {
        stateSys.RecordMainePsychoSmsSent();
      }
    }

    if !this.m_mainePsychoSpawned {
      if dist2D <= EdgerunnersConfig.MainePsychoSpawnRadius() && IsDefined(castSys) {
        this.SpawnMainePsychoScene(player, castSys);
      }
      return true;
    }

    if dist2D > EdgerunnersConfig.MainePsychoDespawnRadius() {
      this.DespawnMainePsychoActors();
      return true;
    }

    if IsDefined(castSys) && qs.GetFact(EdgerunnersFacts.MainePsychoDone()) == 0 {
      let maine: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Maine);
      if IsDefined(maine) {
        if maine.IsDead() {
          this.CompleteMaineCyberpsycho(false, player, qs, stateSys);
        } else if ScriptedPuppet.IsDefeated(maine)
          || StatusEffectSystem.ObjectHasStatusEffect(maine, t"BaseStatusEffect.Defeated")
          || StatusEffectSystem.ObjectHasStatusEffect(maine, t"BaseStatusEffect.Unconscious") {
          this.CompleteMaineCyberpsycho(true, player, qs, stateSys);
        } else {
          this.m_maineCombatRefreshTicks += 1;
          if this.m_maineCombatRefreshTicks == 1 || this.m_maineCombatRefreshTicks % 2 == 1 {
            this.RefreshMaineAndMaxTacCombat(maine, player);
          }
        }
      }
    }
    return true;
  }

  // ---------------------------------------------------------------------------
  // 10. Pre-Afterlife All Foods Rebecca Fake Cyberpsycho Sighting
  // ---------------------------------------------------------------------------

  private const func IsRebeccaAllFoodsEligible() -> Bool {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGameInstance());
    if !IsDefined(qs) {
      return false;
    }
    if qs.GetFact(EdgerunnersFacts.HoneypotExposed()) != 0
      || qs.GetFact(EdgerunnersFacts.KiwiBreachFailed()) != 0
      || qs.GetFact(EdgerunnersFacts.SmasherAttempted()) != 0
      || qs.GetFact(EdgerunnersFacts.QuestFailed()) != 0
      || qs.GetFact(EdgerunnersFacts.RebeccaPsychoDone()) != 0
      || qs.GetFact(EdgerunnersFacts.RebeccaDead()) != 0 {
      return false;
    }
    if this.m_spikedBdKnockoutActive || this.m_badlandsWave != 0 || this.m_corpoPlazaActive {
      return false;
    }
    return true;
  }

  // Native Cyberpsycho Sighting POI pin (HuntForPsychoVariant, NO EdgerunnersWorldPinData).
  private func RegisterRebeccaAllFoodsMappin() -> Void {
    this.UnregisterRebeccaAllFoodsMappin();
    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(this.GetGameInstance());
    if !IsDefined(ms) {
      return;
    }
    let data: MappinData;
    data.mappinType = t"Mappins.StaticPointOfInterestMappinDefinition";
    data.variant = gamedataMappinVariant.HuntForPsychoVariant;
    data.active = true;
    data.visibleThroughWalls = false;
    this.m_rebeccaAllFoodsMappinID = ms.RegisterMappin(data, EdgerunnersConfig.AllFoodsAnchorPosition());
    this.m_hasRebeccaAllFoodsMappin = true;
    this.DebugLog("Registered All Foods Rebecca fake Cyberpsycho native HuntForPsychoVariant map pin.");
  }

  private func UnregisterRebeccaAllFoodsMappin() -> Void {
    if this.m_hasRebeccaAllFoodsMappin {
      let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(this.GetGameInstance());
      if IsDefined(ms) {
        ms.UnregisterMappin(this.m_rebeccaAllFoodsMappinID);
      }
      this.m_hasRebeccaAllFoodsMappin = false;
    }
  }

  public func CleanupRebeccaAllFoodsEncounter() -> Void {
    this.UnregisterRebeccaAllFoodsMappin();
    this.DespawnRebeccaAllFoodsActors();
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    if IsDefined(jm) && (!IsDefined(qs) || qs.GetFact(EdgerunnersFacts.RebeccaPsychoDone()) == 0) {
      this.ResetJournalEntryInactive(jm, "contacts/regina_jones/edgerunners_rebecca_allfoods/ch_regina_allfoods_reply/reply_regina_rebecca_not_psycho", "gameJournalPhoneChoiceEntry");
      this.ResetJournalEntryInactive(jm, "contacts/regina_jones/edgerunners_rebecca_allfoods/ch_regina_allfoods_reply", "gameJournalPhoneChoiceGroup");
    }
  }

  private func DespawnRebeccaAllFoodsActors() -> Void {
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(this.GetGameInstance());
    if IsDefined(castSys) && this.m_rebeccaAllFoodsSpawned {
      castSys.DespawnCastRole(EdgerunnersCastRole.Rebecca);
    }
    this.DespawnAllFoodsCorpses();
    this.DespawnAllFoodsMaelstrom();
    this.m_rebeccaAllFoodsSpawned = false;
    this.m_rebeccaAllFoodsCombatPresetSet = false;
    this.m_allFoodsRebeccaHitByPlayer = false;
    this.m_allFoodsRebeccaHostile = false;
    this.m_allFoodsRebeccaAlertElapsed = 0.0;
    this.m_allFoodsCombatRefreshTicks = 0;
    this.m_allFoodsRebeccaRefreshTicks = 0;
  }

  private func DespawnAllFoodsCorpses() -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(this.GetGameInstance());
    let i: Int32 = 0;
    while i < ArraySize(this.m_pendingAllFoodsCorpseRequests) {
      if IsDefined(pss) && IsDefined(this.m_pendingAllFoodsCorpseRequests[i]) {
        pss.CancelSpawnRequest(this.m_pendingAllFoodsCorpseRequests[i].requestID);
      }
      i += 1;
    }
    ArrayClear(this.m_pendingAllFoodsCorpseRequests);

    let j: Int32 = 0;
    while j < ArraySize(this.m_allFoodsCorpses) {
      if IsDefined(pss) && EntityID.IsDefined(this.m_allFoodsCorpses[j]) {
        pss.RequestDespawn(this.m_allFoodsCorpses[j]);
      }
      j += 1;
    }
    ArrayClear(this.m_allFoodsCorpses);
  }

  private func DespawnAllFoodsMaelstrom() -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(this.GetGameInstance());
    let i: Int32 = 0;
    while i < ArraySize(this.m_pendingAllFoodsMaelstromRequests) {
      if IsDefined(pss) && IsDefined(this.m_pendingAllFoodsMaelstromRequests[i]) {
        pss.CancelSpawnRequest(this.m_pendingAllFoodsMaelstromRequests[i].requestID);
      }
      i += 1;
    }
    ArrayClear(this.m_pendingAllFoodsMaelstromRequests);

    let j: Int32 = 0;
    while j < ArraySize(this.m_allFoodsMaelstrom) {
      if IsDefined(pss) && IsDefined(this.m_allFoodsMaelstrom[j]) && EntityID.IsDefined(this.m_allFoodsMaelstrom[j].entityID) {
        pss.RequestDespawn(this.m_allFoodsMaelstrom[j].entityID);
      }
      j += 1;
    }
    ArrayClear(this.m_allFoodsMaelstrom);
  }

  private func SpawnAllFoodsCorpseAt(recordID: TweakDBID, x: Float, y: Float, approxZ: Float, faceTarget: Vector4) -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(this.GetGameInstance());
    let resolvedRec: TweakDBID = IsDefined(TweakDBInterface.GetCharacterRecord(recordID))
      ? recordID
      : t"Character.maelstrom_grunt1_ranged1_lexington_ma";
    if !IsDefined(pss) || !IsDefined(TweakDBInterface.GetCharacterRecord(resolvedRec)) {
      return;
    }
    let spawnPos: Vector4 = this.MakeGroundPos(x, y, approxZ);
    let faceDir: Vector4;
    faceDir.X = faceTarget.X - spawnPos.X;
    faceDir.Y = faceTarget.Y - spawnPos.Y;
    faceDir.Z = 0.0;
    faceDir.W = 0.0;
    let normDir: Vector4 = Vector4.Normalize2D(faceDir);
    let dirRot: EulerAngles = Vector4.ToRotation(normDir);
    dirRot.Pitch = 0.0;
    dirRot.Roll = 0.0;

    let xform: WorldTransform;
    WorldTransform.SetPosition(xform, spawnPos);
    WorldTransform.SetOrientationFromDir(xform, normDir);

    let reqID: Uint32 = pss.RequestUnitSpawn(resolvedRec, xform);
    if reqID != 0u {
      let pending: ref<EdgerunnersPendingWaveSpawn> = new EdgerunnersPendingWaveSpawn();
      pending.requestID = reqID;
      pending.targetPos = spawnPos;
      pending.targetRot = dirRot;
      pending.hasTargetTransform = true;
      ArrayPush(this.m_pendingAllFoodsCorpseRequests, pending);
    }
  }

  private func SpawnAllFoodsLiveMaelstromAt(recordID: TweakDBID, fallbackRecordID: TweakDBID, x: Float, y: Float, approxZ: Float, faceTarget: Vector4) -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(this.GetGameInstance());
    let resolvedRec: TweakDBID = IsDefined(TweakDBInterface.GetCharacterRecord(recordID))
      ? recordID
      : fallbackRecordID;
    if !IsDefined(pss) || !IsDefined(TweakDBInterface.GetCharacterRecord(resolvedRec)) {
      return;
    }
    let spawnPos: Vector4 = this.MakeGroundPos(x, y, approxZ);
    let faceDir: Vector4;
    faceDir.X = faceTarget.X - spawnPos.X;
    faceDir.Y = faceTarget.Y - spawnPos.Y;
    faceDir.Z = 0.0;
    faceDir.W = 0.0;
    let normDir: Vector4 = Vector4.Normalize2D(faceDir);
    let dirRot: EulerAngles = Vector4.ToRotation(normDir);
    dirRot.Pitch = 0.0;
    dirRot.Roll = 0.0;

    let xform: WorldTransform;
    WorldTransform.SetPosition(xform, spawnPos);
    WorldTransform.SetOrientationFromDir(xform, normDir);

    let reqID: Uint32 = pss.RequestUnitSpawn(resolvedRec, xform);
    if reqID != 0u {
      let pending: ref<EdgerunnersPendingWaveSpawn> = new EdgerunnersPendingWaveSpawn();
      pending.requestID = reqID;
      pending.targetPos = spawnPos;
      pending.targetRot = dirRot;
      pending.hasTargetTransform = true;
      ArrayPush(this.m_pendingAllFoodsMaelstromRequests, pending);
    }
  }

  private const func FindPendingAllFoodsCorpseIndex(requestID: Uint32) -> Int32 {
    let i: Int32 = 0;
    while i < ArraySize(this.m_pendingAllFoodsCorpseRequests) {
      if IsDefined(this.m_pendingAllFoodsCorpseRequests[i]) && this.m_pendingAllFoodsCorpseRequests[i].requestID == requestID {
        return i;
      }
      i += 1;
    }
    return -1;
  }

  private const func FindPendingAllFoodsMaelstromIndex(requestID: Uint32) -> Int32 {
    let i: Int32 = 0;
    while i < ArraySize(this.m_pendingAllFoodsMaelstromRequests) {
      if IsDefined(this.m_pendingAllFoodsMaelstromRequests[i]) && this.m_pendingAllFoodsMaelstromRequests[i].requestID == requestID {
        return i;
      }
      i += 1;
    }
    return -1;
  }

  private func TryHandleAllFoodsCorpseSpawnFinished(requestResult: SpawnRequestResult) -> Bool {
    let idx: Int32 = this.FindPendingAllFoodsCorpseIndex(requestResult.requestID);
    if idx < 0 {
      return false;
    }
    let pending: ref<EdgerunnersPendingWaveSpawn> = this.m_pendingAllFoodsCorpseRequests[idx];
    ArrayErase(this.m_pendingAllFoodsCorpseRequests, idx);
    if !requestResult.success {
      return true;
    }
    let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(this.GetGameInstance());
    let i: Int32 = 0;
    while i < ArraySize(requestResult.spawnedObjects) {
      let npc: ref<NPCPuppet> = requestResult.spawnedObjects[i] as NPCPuppet;
      if IsDefined(npc) {
        if IsDefined(pending) && pending.hasTargetTransform && IsDefined(tp) {
          tp.Teleport(npc, pending.targetPos, pending.targetRot);
        }
        ArrayPush(this.m_allFoodsCorpses, npc.GetEntityID());
        npc.DisableKillReward(true);
        npc.SetIsDefeatMechanicActive(false);
        npc.Kill(null, true, false);
        let vis: ref<VisibleObjectComponent> = npc.GetVisibleObjectComponent();
        if IsDefined(vis) {
          vis.Toggle(false);
        }
      }
      i += 1;
    }
    return true;
  }

  private func TryHandleAllFoodsMaelstromSpawnFinished(requestResult: SpawnRequestResult) -> Bool {
    let idx: Int32 = this.FindPendingAllFoodsMaelstromIndex(requestResult.requestID);
    if idx < 0 {
      return false;
    }
    let pending: ref<EdgerunnersPendingWaveSpawn> = this.m_pendingAllFoodsMaelstromRequests[idx];
    ArrayErase(this.m_pendingAllFoodsMaelstromRequests, idx);
    if !requestResult.success {
      return true;
    }
    let gi: GameInstance = this.GetGameInstance();
    let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(gi);
    let ss: ref<StatsSystem> = GameInstance.GetStatsSystem(gi);
    let sps: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(gi);
    let player: ref<GameObject> = this.GetLocalPlayer();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let rebecca: ref<NPCPuppet> = IsDefined(castSys) ? castSys.GetLivePuppetForRole(EdgerunnersCastRole.Rebecca) : null;

    let i: Int32 = 0;
    while i < ArraySize(requestResult.spawnedObjects) {
      let npc: ref<NPCPuppet> = requestResult.spawnedObjects[i] as NPCPuppet;
      if IsDefined(npc) {
        if IsDefined(pending) && pending.hasTargetTransform && IsDefined(tp) {
          tp.Teleport(npc, pending.targetPos, pending.targetRot);
        }
        AISquadHelper.LeaveAllSquads(npc);
        npc.SetIsDefeatMechanicActive(false);

        let statsID: StatsObjectID = Cast<StatsObjectID>(npc.GetEntityID());
        if IsDefined(ss) {
          ss.ForceModifier(statsID, RPGManager.CreateStatModifier(gamedataStatType.Health, gameStatModifierType.Additive, EdgerunnersConfig.AllFoodsMaelstromHealth()));
          ss.ForceModifier(statsID, RPGManager.CreateStatModifier(gamedataStatType.Armor, gameStatModifierType.Additive, EdgerunnersConfig.AllFoodsMaelstromArmor()));
          ss.ForceModifier(statsID, RPGManager.CreateStatModifier(gamedataStatType.HasSubdermalArmor, gameStatModifierType.Additive, 0.0));
        }
        if IsDefined(sps) {
          sps.RequestSettingStatPoolValue(statsID, gamedataStatPoolType.Health, 100.0, null, true, true);
        }

        let agent: ref<AttitudeAgent> = npc.GetAttitudeAgent();
        if IsDefined(agent) {
          agent.SetAttitudeGroup(n"er2076_af_maelstrom");
          if IsDefined(player) && IsDefined(player.GetAttitudeAgent()) {
            agent.SetAttitudeTowards(player.GetAttitudeAgent(), EAIAttitude.AIA_Neutral);
          }
        }

        let rec: ref<EdgerunnersWaveEnemy> = new EdgerunnersWaveEnemy();
        rec.entityID = npc.GetEntityID();
        rec.puppet = npc;
        ArrayPush(this.m_allFoodsMaelstrom, rec);

        if IsDefined(rebecca) && !rebecca.IsDead() {
          this.PairRebeccaAndMaelstromCombat(rebecca, npc, player);
        }
      }
      i += 1;
    }
    return true;
  }

  private func PairRebeccaAndMaelstromCombat(rebecca: ref<NPCPuppet>, maelstrom: ref<NPCPuppet>, player: ref<GameObject>) -> Void {
    if !IsDefined(rebecca) || rebecca.IsDead() || !IsDefined(maelstrom) || maelstrom.IsDead() {
      return;
    }
    let rebAgent: ref<AttitudeAgent> = rebecca.GetAttitudeAgent();
    let mAgent: ref<AttitudeAgent> = maelstrom.GetAttitudeAgent();
    let playerAgent: ref<AttitudeAgent> = IsDefined(player) ? player.GetAttitudeAgent() : null;
    if IsDefined(rebAgent) && IsDefined(mAgent) {
      rebAgent.SetAttitudeTowards(mAgent, EAIAttitude.AIA_Hostile);
      mAgent.SetAttitudeTowards(rebAgent, EAIAttitude.AIA_Hostile);
      if IsDefined(playerAgent) {
        if !this.m_allFoodsRebeccaHostile {
          rebAgent.SetAttitudeTowards(playerAgent, EAIAttitude.AIA_Neutral);
        }
        mAgent.SetAttitudeTowards(playerAgent, EAIAttitude.AIA_Neutral);
      }
    }
    if !this.m_rebeccaAllFoodsCombatPresetSet {
      let rebRmc: ref<ReactionManagerComponent> = rebecca.GetStimReactionComponent();
      if IsDefined(rebRmc) {
        rebRmc.EdgerunnersForceAggressivePreset();
      }
      SenseComponent.RequestMainPresetChange(rebecca, "Combat");
      this.m_rebeccaAllFoodsCombatPresetSet = true;
    }
    let mRmc: ref<ReactionManagerComponent> = maelstrom.GetStimReactionComponent();
    if IsDefined(mRmc) {
      mRmc.EdgerunnersForceAggressivePreset();
    }
    SenseComponent.RequestMainPresetChange(maelstrom, "Combat");

    let rebTtc: ref<TargetTrackerComponent> = rebecca.GetTargetTrackerComponent();
    if IsDefined(rebTtc) {
      rebTtc.AddThreat(maelstrom, true, maelstrom.GetWorldPosition(), 1.0, 120.0, true);
    }
    let mTtc: ref<TargetTrackerComponent> = maelstrom.GetTargetTrackerComponent();
    if IsDefined(mTtc) {
      mTtc.AddThreat(rebecca, true, rebecca.GetWorldPosition(), 1.0, 120.0, true);
    }
    NPCPuppet.ChangeHighLevelState(rebecca, gamedataNPCHighLevelState.Combat);
    NPCPuppet.ChangeHighLevelState(maelstrom, gamedataNPCHighLevelState.Combat);
    AIActionHelper.TryStartCombatWithTarget(rebecca, maelstrom);
    AIActionHelper.TryStartCombatWithTarget(maelstrom, rebecca);
  }

  private const func CountAliveAllFoodsMaelstrom() -> Int32 {
    let alive: Int32 = 0;
    let i: Int32 = 0;
    while i < ArraySize(this.m_allFoodsMaelstrom) {
      let rec: ref<EdgerunnersWaveEnemy> = this.m_allFoodsMaelstrom[i];
      if IsDefined(rec) && IsDefined(rec.puppet) && !rec.puppet.IsDead() && !ScriptedPuppet.IsDefeated(rec.puppet) {
        alive += 1;
      }
      i += 1;
    }
    return alive;
  }

  private func SpawnRebeccaAllFoodsScene(castSys: ref<EdgerunnersCastSystem>) -> Void {
    let anchor: Vector4 = EdgerunnersConfig.AllFoodsAnchorPosition();

    this.m_rebeccaAllFoodsSpawned = true;
    this.m_rebeccaAllFoodsCombatPresetSet = false;
    this.m_allFoodsRebeccaHitByPlayer = false;
    this.m_allFoodsRebeccaHostile = false;
    this.m_allFoodsRebeccaAlertElapsed = 0.0;
    this.m_allFoodsCombatRefreshTicks = 0;

    let rebPos: Vector4 = this.MakeGroundPos(anchor.X - 2.0, anchor.Y - 1.5, anchor.Z);
    let fightFocus: Vector4 = this.MakeGroundPos(anchor.X + 4.0, anchor.Y + 2.0, anchor.Z);
    castSys.SpawnIsolatedNeutralCastMemberAt(EdgerunnersCastRole.Rebecca, rebPos, fightFocus);

    // 2 live Maelstrom fighters (160 HP / 0 armor) engaging strictly with Rebecca.
    this.SpawnAllFoodsLiveMaelstromAt(
      t"Character.maelstrom_grunt1_ranged1_copperhead_ma",
      t"Character.maelstrom_grunt1_ranged1_lexington_ma",
      anchor.X + 4.5,
      anchor.Y + 2.5,
      anchor.Z,
      rebPos
    );
    this.SpawnAllFoodsLiveMaelstromAt(
      t"Character.maelstrom_grunt1_ranged1_lexington_wa",
      t"Character.maelstrom_grunt1_ranged1_lexington_ma",
      anchor.X + 5.2,
      anchor.Y - 1.8,
      anchor.Z,
      rebPos
    );

    // 6 dead Maelstrom corpses scattered across the 16m x 16m All Foods loading apron.
    this.SpawnAllFoodsCorpseAt(t"Character.maelstrom_grunt1_ranged1_lexington_ma", anchor.X - 4.2, anchor.Y + 3.0, anchor.Z, anchor);
    this.SpawnAllFoodsCorpseAt(t"Character.maelstrom_grunt1_ranged1_lexington_wa", anchor.X + 1.5, anchor.Y + 4.2, anchor.Z, anchor);
    this.SpawnAllFoodsCorpseAt(t"Character.maelstrom_grunt1_ranged1_copperhead_ma", anchor.X - 3.6, anchor.Y - 4.4, anchor.Z, anchor);
    this.SpawnAllFoodsCorpseAt(t"Character.maelstrom_grunt1_ranged1_copperhead_wa", anchor.X + 2.2, anchor.Y - 4.6, anchor.Z, anchor);
    this.SpawnAllFoodsCorpseAt(t"Character.maelstrom_grunt1_melee1_knife_ma", anchor.X + 6.0, anchor.Y + 0.4, anchor.Z, anchor);
    this.SpawnAllFoodsCorpseAt(t"Character.maelstrom_grunt1_melee1_wrench_ma", anchor.X - 0.5, anchor.Y + 1.8, anchor.Z, anchor);

    this.DebugLog("Spawned All Foods Rebecca fake Cyberpsycho scene (Rebecca, 2 live Maelstrom, 6 corpses).");
  }

  private func TriggerRebeccaAllFoodsConfrontation(
    rebecca: ref<NPCPuppet>,
    vPos: Vector4,
    stateSys: ref<EdgerunnersStateSystem>,
    fb: ref<EdgerunnersFeedbackSystem>,
    opt keepFacingCombat: Bool
  ) -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(gi);
    if !keepFacingCombat && IsDefined(rebecca) && IsDefined(tp) {
      let rebPos: Vector4 = rebecca.GetWorldPosition();
      let faceDir: Vector4;
      faceDir.X = vPos.X - rebPos.X;
      faceDir.Y = vPos.Y - rebPos.Y;
      faceDir.Z = 0.0;
      faceDir.W = 0.0;
      let faceRot: EulerAngles = Vector4.ToRotation(Vector4.Normalize2D(faceDir));
      faceRot.Pitch = 0.0;
      faceRot.Roll = 0.0;
      tp.Teleport(rebecca, rebPos, faceRot);
      NPCPuppet.ChangeHighLevelState(rebecca, gamedataNPCHighLevelState.Alerted);
    }
    this.m_allFoodsRebeccaAlertElapsed = 0.0;

    stateSys.RecordRebeccaPsychoFailed();
    this.UnregisterRebeccaAllFoodsMappin();

    if IsDefined(fb) {
      fb.ShowOnscreenMessage("Rebecca: Who the hell are you? Do you want to get shot too?", 6.0);
      fb.ShowWarningBanner("CYBERPSYCHO SIGHTING: FAILED — False Alarm", 5.5, SimpleMessageType.Negative, true);
    }

    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    if IsDefined(jm) {
      jm.ChangeEntryState("contacts/regina_jones", "gameJournalContact", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
      jm.ChangeEntryState("contacts/regina_jones/edgerunners_rebecca_allfoods", "gameJournalPhoneConversation", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
      jm.ChangeEntryState("contacts/regina_jones/edgerunners_rebecca_allfoods/ch_regina_allfoods_reply", "gameJournalPhoneChoiceGroup", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
      jm.ChangeEntryState("contacts/regina_jones/edgerunners_rebecca_allfoods/ch_regina_allfoods_reply/reply_regina_rebecca_not_psycho", "gameJournalPhoneChoiceEntry", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
      jm.ChangeEntryState("contacts/regina_jones/edgerunners_rebecca_allfoods/msg_regina_allfoods_checkin", "gameJournalPhoneMessage", gameJournalEntryState.Active, JournalNotifyOption.Notify);
    }
    this.RefreshWorldProgressionWatches();
    FTLog("[Edgerunners2076] TriggerRebeccaAllFoodsConfrontation: fake sighting failed + Regina reply SMS armed + world watches refreshed.");
  }

  public const func IsRebeccaAllFoodsActive() -> Bool {
    return this.m_rebeccaAllFoodsSpawned && !this.m_constructionSiteSpawned;
  }

  private func EscalateAllFoodsRebeccaHostile(rebecca: ref<NPCPuppet>, player: ref<GameObject>, vPos: Vector4) -> Void {
    if this.m_allFoodsRebeccaHostile || !IsDefined(rebecca) || rebecca.IsDead() || !IsDefined(player) {
      return;
    }
    this.m_allFoodsRebeccaHostile = true;
    let rebAgent: ref<AttitudeAgent> = rebecca.GetAttitudeAgent();
    let playerAgent: ref<AttitudeAgent> = player.GetAttitudeAgent();
    if IsDefined(rebAgent) && IsDefined(playerAgent) {
      rebAgent.SetAttitudeTowards(playerAgent, EAIAttitude.AIA_Hostile);
    }
    let rmc: ref<ReactionManagerComponent> = rebecca.GetStimReactionComponent();
    if IsDefined(rmc) {
      rmc.EdgerunnersForceAggressivePreset();
    }
    SenseComponent.RequestMainPresetChange(rebecca, "Combat");
    let ttc: ref<TargetTrackerComponent> = rebecca.GetTargetTrackerComponent();
    if IsDefined(ttc) {
      ttc.AddThreat(player, true, vPos, 1.0, 10.0, false);
    }
    TargetTrackingExtension.SetThreatPersistence(rebecca, player, false, 1u);
    this.m_allFoodsRebeccaRefreshTicks = 0;
    NPCPuppet.ChangeHighLevelState(rebecca, gamedataNPCHighLevelState.Combat);
    AIActionHelper.TryStartCombatWithTarget(rebecca, player);
    FTLog("[Edgerunners2076] EscalateAllFoodsRebeccaHostile: V stayed within 10m for 10s or attacked -> Rebecca turned hostile (leashed, non-persistent).");
  }

  private func DeescalateAllFoodsRebecca(rebecca: ref<NPCPuppet>, player: ref<GameObject>, aliveMaelstrom: Int32) -> Void {
    if !IsDefined(rebecca) || rebecca.IsDead() {
      return;
    }
    if IsDefined(player) {
      TargetTrackingExtension.SetThreatPersistence(rebecca, player, false, 1u);
      let ttc: ref<TargetTrackerComponent> = rebecca.GetTargetTrackerComponent();
      if IsDefined(ttc) {
        ttc.RemoveThreat(ttc.MapThreat(player));
      }
      let rebAgent: ref<AttitudeAgent> = rebecca.GetAttitudeAgent();
      let playerAgent: ref<AttitudeAgent> = player.GetAttitudeAgent();
      if IsDefined(rebAgent) && IsDefined(playerAgent) {
        rebAgent.SetAttitudeTowards(playerAgent, EAIAttitude.AIA_Neutral);
      }
    }
    NPCPuppet.ChangeHighLevelState(
      rebecca,
      aliveMaelstrom > 0 ? gamedataNPCHighLevelState.Combat : gamedataNPCHighLevelState.Alerted
    );
    this.m_allFoodsRebeccaHostile = false;
    this.m_allFoodsRebeccaHitByPlayer = false;
    this.m_allFoodsRebeccaAlertElapsed = 0.0;
    this.m_allFoodsRebeccaRefreshTicks = 0;
    FTLog("[Edgerunners2076] DeescalateAllFoodsRebecca: V left leash range -> Rebecca de-aggroed and will not chase.");
  }

  public func OnAllFoodsRebeccaDamagedByPlayer(npc: ref<NPCPuppet>) -> Void {
    if !this.IsRebeccaAllFoodsActive() || !IsDefined(npc) {
      return;
    }
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(this.GetGameInstance());
    if !IsDefined(castSys) {
      return;
    }
    let liveReb: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Rebecca);
    if IsDefined(liveReb) && liveReb.GetEntityID() == npc.GetEntityID() {
      this.m_allFoodsRebeccaHitByPlayer = true;
    }
  }

  public func OnAllFoodsRebeccaKilled(npc: ref<NPCPuppet>, killedByPlayer: Bool) -> Void {
    if !this.IsRebeccaAllFoodsActive() {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if !IsDefined(qs) || !IsDefined(stateSys) {
      return;
    }
    if qs.GetFact(EdgerunnersFacts.RebeccaPsychoDone()) == 1 {
      return;
    }

    stateSys.RecordRebeccaDeath();
    this.UnregisterRebeccaAllFoodsMappin();

    // Explicitly deactivate the false-alarm reply BEFORE latching RebeccaPsychoDone = 1.
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    if IsDefined(jm) {
      this.ResetJournalEntryInactive(jm, "contacts/regina_jones/edgerunners_rebecca_allfoods/ch_regina_allfoods_reply/reply_regina_rebecca_not_psycho", "gameJournalPhoneChoiceEntry");
      this.ResetJournalEntryInactive(jm, "contacts/regina_jones/edgerunners_rebecca_allfoods/ch_regina_allfoods_reply", "gameJournalPhoneChoiceGroup");
    }

    if qs.GetFact(EdgerunnersFacts.RebeccaPsychoFailed()) == 0 {
      stateSys.RecordRebeccaPsychoFailed();
    }
    stateSys.RecordRebeccaPsychoDone();

    if killedByPlayer || this.m_allFoodsRebeccaHitByPlayer {
      let player: ref<GameObject> = this.GetLocalPlayer();
      let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(gi);
      if IsDefined(player) && IsDefined(ts) {
        ts.GiveItem(player, MarketSystem.Money(), 2000);
      }
      this.SendNativePhoneSms(
        "contacts/regina_jones",
        "contacts/regina_jones/edgerunners_rebecca_allfoods",
        "contacts/regina_jones/edgerunners_rebecca_allfoods/msg_regina_allfoods_killed"
      );
      stateSys.StartReginaLucyWarningCountdown();
      FTLog("[Edgerunners2076] OnAllFoodsRebeccaKilled: player killed Rebecca -> paid 2000eb, sent Regina killed SMS, armed 60s Lucy warning.");
    }

    this.RefreshWorldProgressionWatches();
  }

  public func TriggerReginaLucyWarningSmsNow() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if !IsDefined(qs) || !IsDefined(stateSys) || qs.GetFact(EdgerunnersFacts.ReginaLucyWarnSent()) == 1 {
      return;
    }
    if this.SendNativePhoneSms(
      "contacts/regina_jones",
      "contacts/regina_jones/edgerunners_rebecca_allfoods",
      "contacts/regina_jones/edgerunners_rebecca_allfoods/msg_regina_allfoods_lucy_warning"
    ) {
      stateSys.RecordReginaLucyWarningSent();
      if qs.GetFact(EdgerunnersFacts.RebeccaDead()) == 1
        && qs.GetFact(EdgerunnersFacts.RevengeAmbushDone()) == 0
        && qs.GetFact(EdgerunnersFacts.RevengeAmbushAttempts()) < EdgerunnersConfig.RevengeAmbushMaxAttempts() {
        stateSys.StartRevengeAmbushCooldown(EdgerunnersConfig.RevengeAmbushInitialDelaySec());
      }
      this.RefreshWorldProgressionWatches();
      FTLog("[Edgerunners2076] TriggerReginaLucyWarningSmsNow: delivered Regina 60s Lucy warning SMS & armed Revenge Ambush grace cooldown.");
    }
  }

  public func OnReginaRebeccaSmsReplySelected() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if !IsDefined(qs) || !IsDefined(stateSys) {
      return;
    }
    if qs.GetFact(EdgerunnersFacts.RebeccaPsychoDone()) == 1 {
      return;
    }
    stateSys.RecordRebeccaPsychoDone();
    this.SendNativePhoneSms(
      "contacts/regina_jones",
      "contacts/regina_jones/edgerunners_rebecca_allfoods",
      "contacts/regina_jones/edgerunners_rebecca_allfoods/msg_regina_allfoods_closed"
    );
    this.RefreshWorldProgressionWatches();
    FTLog("[Edgerunners2076] OnReginaRebeccaSmsReplySelected: Regina Rebecca false-alarm reply selected -> RebeccaPsychoDone=1.");
  }

  private func TickRebeccaAllFoodsEncounter(
    vPos: Vector4,
    player: ref<GameObject>,
    qs: ref<QuestsSystem>,
    stateSys: ref<EdgerunnersStateSystem>,
    castSys: ref<EdgerunnersCastSystem>,
    fb: ref<EdgerunnersFeedbackSystem>
  ) -> Bool {
    let eligible: Bool = this.IsRebeccaAllFoodsEligible();
    let anchor: Vector4 = EdgerunnersConfig.AllFoodsAnchorPosition();
    let dist2D: Float = Vector4.Distance2D(vPos, anchor);

    if !eligible {
      if this.m_hasRebeccaAllFoodsMappin {
        this.UnregisterRebeccaAllFoodsMappin();
      }
      if this.m_rebeccaAllFoodsSpawned {
        if (qs.GetFact(EdgerunnersFacts.RebeccaPsychoFailed()) == 1 || qs.GetFact(EdgerunnersFacts.RebeccaDead()) == 1)
          && qs.GetFact(EdgerunnersFacts.HoneypotExposed()) == 0
          && qs.GetFact(EdgerunnersFacts.KiwiBreachFailed()) == 0 {
          if dist2D > EdgerunnersConfig.AllFoodsDespawnRadius() {
            this.DespawnRebeccaAllFoodsActors();
            return false;
          }
          return true;
        }
        this.CleanupRebeccaAllFoodsEncounter();
      }
      return false;
    }

    let failed: Bool = qs.GetFact(EdgerunnersFacts.RebeccaPsychoFailed()) == 1;
    if !failed {
      if !this.m_hasRebeccaAllFoodsMappin {
        this.RegisterRebeccaAllFoodsMappin();
      }
      if qs.GetFact(EdgerunnersFacts.RebeccaPsychoBriefSent()) == 0 {
        if this.SendNativePhoneSms(
          "contacts/regina_jones",
          "contacts/regina_jones/edgerunners_rebecca_allfoods",
          "contacts/regina_jones/edgerunners_rebecca_allfoods/msg_regina_allfoods_pin"
        ) {
          stateSys.RecordRebeccaPsychoBriefSent();
        }
      }
      if !this.m_rebeccaAllFoodsSpawned {
        if dist2D <= EdgerunnersConfig.AllFoodsSpawnRadius() && IsDefined(castSys) {
          this.SpawnRebeccaAllFoodsScene(castSys);
        }
        return true;
      }
    } else if this.m_hasRebeccaAllFoodsMappin {
      this.UnregisterRebeccaAllFoodsMappin();
    }

    if !this.m_rebeccaAllFoodsSpawned {
      return true;
    }

    if dist2D > EdgerunnersConfig.AllFoodsDespawnRadius() {
      this.DespawnRebeccaAllFoodsActors();
      return true;
    }

    let rebecca: ref<NPCPuppet> = IsDefined(castSys) ? castSys.GetLivePuppetForRole(EdgerunnersCastRole.Rebecca) : null;
    let aliveMaelstrom: Int32 = this.CountAliveAllFoodsMaelstrom();

    if aliveMaelstrom > 0 && IsDefined(rebecca) && !rebecca.IsDead() {
      this.m_allFoodsCombatRefreshTicks += 1;
      if this.m_allFoodsCombatRefreshTicks >= 2 {
        this.m_allFoodsCombatRefreshTicks = 0;
        let i: Int32 = 0;
        while i < ArraySize(this.m_allFoodsMaelstrom) {
          let rec: ref<EdgerunnersWaveEnemy> = this.m_allFoodsMaelstrom[i];
          if IsDefined(rec) && IsDefined(rec.puppet) && !rec.puppet.IsDead() && !ScriptedPuppet.IsDefeated(rec.puppet) {
            this.PairRebeccaAndMaelstromCombat(rebecca, rec.puppet, player);
          }
          i += 1;
        }
      }
    }

    if IsDefined(rebecca) && !rebecca.IsDead() {
      let rebPos: Vector4 = rebecca.GetWorldPosition();
      let distToReb: Float = Vector4.Distance(vPos, rebPos);
      let distFromAnchor: Float = Vector4.Distance2D(rebPos, anchor);
      let withinLeash: Bool = distToReb <= EdgerunnersConfig.AllFoodsLeashRadius()
        && distFromAnchor <= EdgerunnersConfig.AllFoodsAnchorLeashRadius();

      // Keep Rebecca strictly neutral to V until standoff expires or V attacks her within leash range.
      if !this.m_allFoodsRebeccaHostile {
        if this.m_allFoodsRebeccaHitByPlayer {
          if withinLeash {
            this.EscalateAllFoodsRebeccaHostile(rebecca, player, vPos);
          } else {
            this.m_allFoodsRebeccaHitByPlayer = false;
          }
        } else {
          let rebAgent: ref<AttitudeAgent> = rebecca.GetAttitudeAgent();
          let playerAgent: ref<AttitudeAgent> = player.GetAttitudeAgent();
          if IsDefined(rebAgent) && IsDefined(playerAgent)
            && !Equals(rebAgent.GetAttitudeTowards(playerAgent), EAIAttitude.AIA_Neutral) {
            rebAgent.SetAttitudeTowards(playerAgent, EAIAttitude.AIA_Neutral);
          }
          let rebTtc: ref<TargetTrackerComponent> = rebecca.GetTargetTrackerComponent();
          if IsDefined(rebTtc) {
            rebTtc.RemoveThreat(rebTtc.MapThreat(player));
          }
        }
      }

      if !failed && distToReb <= EdgerunnersConfig.AllFoodsSightingEndRadius() {
        this.TriggerRebeccaAllFoodsConfrontation(rebecca, vPos, stateSys, fb, aliveMaelstrom > 0);
        failed = true;
      }

      if failed && !this.m_allFoodsRebeccaHostile {
        if distToReb <= EdgerunnersConfig.AllFoodsAggroRadius() {
          if aliveMaelstrom == 0 {
            NPCPuppet.ChangeHighLevelState(rebecca, gamedataNPCHighLevelState.Alerted);
          }
          this.m_allFoodsRebeccaAlertElapsed += 0.5;
          if this.m_allFoodsRebeccaAlertElapsed >= EdgerunnersConfig.AllFoodsWarningDurationSec() {
            this.EscalateAllFoodsRebeccaHostile(rebecca, player, vPos);
          }
        } else {
          this.m_allFoodsRebeccaAlertElapsed = 0.0;
        }
      } else if this.m_allFoodsRebeccaHostile {
        if !withinLeash {
          this.DeescalateAllFoodsRebecca(rebecca, player, aliveMaelstrom);
        } else {
          this.m_allFoodsRebeccaRefreshTicks += 1;
          if this.m_allFoodsRebeccaRefreshTicks >= 4 {
            this.m_allFoodsRebeccaRefreshTicks = 0;
            let hostTtc: ref<TargetTrackerComponent> = rebecca.GetTargetTrackerComponent();
            if IsDefined(hostTtc) {
              hostTtc.AddThreat(player, true, vPos, 1.0, 10.0, false);
            }
            TargetTrackingExtension.SetThreatPersistence(rebecca, player, false, 1u);
            NPCPuppet.ChangeHighLevelState(rebecca, gamedataNPCHighLevelState.Combat);
            AIActionHelper.TryStartCombatWithTarget(rebecca, player);
          }
        }
      }
    }
    return true;
  }

  // ---------------------------------------------------------------------------
  // 10B. Pre-Afterlife Quadra Type-66 Revenge Ambush (Lucy + David When Rebecca Died)
  // ---------------------------------------------------------------------------

  // Pre-Afterlife / unresolved / alive gate shared by active ambush continuation & new launch eligibility.
  private const func CanActiveRevengeAmbushContinue() -> Bool {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGameInstance());
    if !IsDefined(qs) {
      return false;
    }
    if qs.GetFact(EdgerunnersFacts.RebeccaDead()) != 1
      || qs.GetFact(EdgerunnersFacts.ReginaLucyWarnSent()) != 1 {
      return false;
    }
    if qs.GetFact(EdgerunnersFacts.HoneypotExposed()) != 0
      || qs.GetFact(EdgerunnersFacts.KiwiBreachFailed()) != 0
      || qs.GetFact(EdgerunnersFacts.SmasherAttempted()) != 0
      || qs.GetFact(EdgerunnersFacts.QuestFailed()) != 0
      || qs.GetFact(EdgerunnersFacts.RevengeAmbushDone()) != 0 {
      return false;
    }
    if qs.GetFact(EdgerunnersFacts.DavidDead()) == 1
      && qs.GetFact(EdgerunnersFacts.LucyDead()) == 1 {
      return false;
    }
    if this.m_spikedBdKnockoutActive || this.m_badlandsWave != 0 || this.m_corpoPlazaActive {
      return false;
    }
    return true;
  }

  private const func IsRevengeAmbushEligible() -> Bool {
    if !this.CanActiveRevengeAmbushContinue() {
      return false;
    }
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGameInstance());
    if !IsDefined(qs) {
      return false;
    }
    return qs.GetFact(EdgerunnersFacts.RevengeAmbushAttempts()) < EdgerunnersConfig.RevengeAmbushMaxAttempts();
  }

  private const func IsRevengeAmbushActiveOrDisengaging() -> Bool {
    return this.m_revengeState != 0;
  }

  private const func IsRevengeAmbushAftermathOnly() -> Bool {
    return this.m_revengeState == 5;
  }

  public const func ShouldSuppressRevengeVehicleEarlyInit(vehicleObject: ref<WheeledObject>) -> Bool {
    if !IsDefined(vehicleObject) {
      return false;
    }
    if this.m_revengeState == 1
      && this.m_revengeVehicleRequestID != 0u
      && vehicleObject.GetRecordID() == EdgerunnersConfig.RevengeAmbushVehicleRecordID() {
      return true;
    }
    if EntityID.IsDefined(this.m_revengeVehicleID)
      && Equals(vehicleObject.GetEntityID(), this.m_revengeVehicleID) {
      return true;
    }
    return false;
  }

  // CET dev test entry point: prepares RebeccaDead + ReginaLucyWarnSent, clears prior ambush state,
  // and immediately spawns a Quadra Type-66 Revenge Ambush on the nearest road.
  public func StartRevengeAmbushTest() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if !IsDefined(player) || !IsDefined(qs) || !IsDefined(stateSys) || !IsDefined(castSys) {
      return;
    }

    qs.SetFact(EdgerunnersFacts.RebeccaDead(), 1);
    qs.SetFact(EdgerunnersFacts.ReginaLucyWarnSent(), 1);
    qs.SetFact(EdgerunnersFacts.DavidDead(), 0);
    qs.SetFact(EdgerunnersFacts.LucyDead(), 0);
    stateSys.ClearRevengeAmbushFactsForTest();
    this.CleanupConstructionSiteEncounter();
    this.CleanupRevengeAmbushEncounter();
    this.m_revengeRetryBackoffUntil = 0.0;
    this.m_revengeConsecutiveFailures = 0;
    this.EnsureMonitorRunning();

    if this.TryLaunchRevengeAmbush(player, qs, stateSys, castSys, true) {
      if IsDefined(fb) {
        fb.ShowOnscreenMessage("REVENGE AMBUSH: QUADRA TYPE-66 INBOUND (LUCY & DAVID)", 3.5);
      }
    } else if IsDefined(fb) {
      fb.ShowOnscreenMessage("REVENGE AMBUSH: MOVE TO AN OUTDOOR ROAD TO SPAWN", 3.5);
    }
  }

  private func RegisterRevengeNcpdMappin(targetObj: ref<GameObject>) -> Void {
    this.UnregisterRevengeNcpdMappin();
    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(this.GetGameInstance());
    if !IsDefined(ms) || !IsDefined(targetObj) {
      return;
    }
    let data: MappinData;
    data.mappinType = t"Mappins.AutofixerPointOfInterestMappinDefinition";
    data.variant = gamedataMappinVariant.GangWatchVariant;
    data.active = true;
    data.visibleThroughWalls = false;

    let offset: Vector3;
    offset.X = 0.0;
    offset.Y = 0.0;
    offset.Z = 1.6;
    this.m_revengeNcpdMappinID = ms.RegisterMappinWithObject(data, targetObj, n"vehMappin", offset);
    this.m_hasRevengeNcpdMappin = true;
  }

  private func UnregisterRevengeNcpdMappin() -> Void {
    if this.m_hasRevengeNcpdMappin {
      let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(this.GetGameInstance());
      if IsDefined(ms) {
        ms.UnregisterMappin(this.m_revengeNcpdMappinID);
      }
      this.m_hasRevengeNcpdMappin = false;
    }
  }

  private func UpdateRevengeNcpdMappinPosition(vPos: Vector4) -> Void {
    if !this.m_hasRevengeNcpdMappin {
      return;
    }
    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(this.GetGameInstance());
    if !IsDefined(ms) {
      return;
    }
    let trackPos: Vector4;
    let hasPos: Bool = false;
    if this.m_revengeState == 2 && IsDefined(this.m_revengeVehicle) && !this.m_revengeVehicle.IsDestroyed() {
      trackPos = this.m_revengeVehicle.GetWorldPosition();
      trackPos.Z += 1.6;
      hasPos = true;
    } else {
      let lucyLive: Bool = IsDefined(this.m_revengeLucy) && !this.m_revengeLucy.IsDead();
      let davidLive: Bool = IsDefined(this.m_revengeDavid) && !this.m_revengeDavid.IsDead();
      if lucyLive && davidLive {
        let dL: Float = Vector4.Distance(vPos, this.m_revengeLucy.GetWorldPosition());
        let dD: Float = Vector4.Distance(vPos, this.m_revengeDavid.GetWorldPosition());
        trackPos = dL <= dD ? this.m_revengeLucy.GetWorldPosition() : this.m_revengeDavid.GetWorldPosition();
        trackPos.Z += 1.6;
        hasPos = true;
      } else if davidLive {
        trackPos = this.m_revengeDavid.GetWorldPosition();
        trackPos.Z += 1.6;
        hasPos = true;
      } else if lucyLive {
        trackPos = this.m_revengeLucy.GetWorldPosition();
        trackPos.Z += 1.6;
        hasPos = true;
      }
    }
    if hasPos {
      ms.SetMappinPosition(this.m_revengeNcpdMappinID, trackPos);
    }
  }

  private func LogRevengeGateBlocked(gateName: String, now: Float, isManualTest: Bool) -> Void {
    if isManualTest || (now - this.m_revengeLastGateLogTime >= 5.0) {
      this.m_revengeLastGateLogTime = now;
      FTLog(s"[Edgerunners2076] RevengeAmbush: launch gated by \(gateName).");
    }
  }

  private func ArmRevengePreventionSpawnIfNeeded(pss: ref<PreventionSpawnSystem>, now: Float) -> Bool {
    if !IsDefined(pss) {
      return false;
    }
    let gi: GameInstance = this.GetGameInstance();
    let ps: ref<PreventionSystem> = GameInstance.GetScriptableSystemsContainer(gi).Get(n"PreventionSystem") as PreventionSystem;
    let isZeroHeat: Bool = !IsDefined(ps) || Equals(ps.GetHeatStage(), EPreventionHeatStage.Heat_0);
    if !isZeroHeat {
      return false;
    }
    if this.m_revengePssArmedByMod && pss.IsAnyStrategyAvailable() {
      return false;
    }

    let rTowards: Vector2;
    rTowards.X = 60.0;
    rTowards.Y = 95.0;
    let rAway: Vector2;
    rAway.X = 60.0;
    rAway.Y = 100.0;
    let rIntercept: Vector2;
    rIntercept.X = 100.0;
    rIntercept.Y = 200.0;
    let rAnywhere: Vector2;
    rAnywhere.X = 65.0;
    rAnywhere.Y = 110.0;
    let fullAngle: Vector2;
    fullAngle.X = -180.0;
    fullAngle.Y = 180.0;

    let preCheckRequests: array<ref<BaseStrategyRequest>>;
    ArrayPush(preCheckRequests, DriveTowardsPlayerStrategyRequest.Create(rTowards, 35.0));
    ArrayPush(preCheckRequests, DriveAwayFromPlayerStrategyRequest.Create(rAway, 35.0));
    ArrayPush(preCheckRequests, InterceptAtNextIntersectionStrategyRequest.Create(rIntercept, 35.0));
    ArrayPush(preCheckRequests, GetToPlayerFromAnywhereStrategyRequest.Create(rAnywhere, 35.0));
    ArrayPush(preCheckRequests, InitialSearchStrategyRequest.Create(rAnywhere, 35.0));
    ArrayPush(preCheckRequests, SearchFromAnywhereStrategyRequest.Create(rAnywhere, fullAngle));
    ArrayPush(preCheckRequests, PatrolNearbyStrategyRequest.Create(rAnywhere, fullAngle));

    let newlyArmed: Bool = !this.m_revengePssArmedByMod;
    pss.TogglePreventionActive(true);
    pss.SetStrategyPreCheckRequests(preCheckRequests);
    let vs: ref<VehicleSystem> = GameInstance.GetVehicleSystem(gi);
    if IsDefined(vs) {
      vs.SetChaseManagerLimit(4);
    }
    this.m_revengePssArmedByMod = true;
    if newlyArmed {
      this.m_revengePssArmTime = now;
    }
    FTLog(s"[Edgerunners2076] RevengeAmbush: armed PreventionSpawnSystem at Heat_0 (newlyArmed=\(newlyArmed), anyStratNow=\(pss.IsAnyStrategyAvailable())).");
    return newlyArmed;
  }

  private func DisarmRevengePreventionSpawnIfOwned() -> Void {
    if !this.m_revengePssArmedByMod {
      return;
    }
    this.m_revengePssArmedByMod = false;
    this.m_revengePssArmTime = 0.0;

    let gi: GameInstance = this.GetGameInstance();
    let ps: ref<PreventionSystem> = GameInstance.GetScriptableSystemsContainer(gi).Get(n"PreventionSystem") as PreventionSystem;
    let isZeroHeat: Bool = !IsDefined(ps) || Equals(ps.GetHeatStage(), EPreventionHeatStage.Heat_0);
    if !isZeroHeat {
      FTLog("[Edgerunners2076] RevengeAmbush: skipped PSS disarm because player has active wanted heat.");
      return;
    }
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    if IsDefined(pss) {
      pss.ClearStrategyPreCheckRequests();
      pss.TogglePreventionActive(false);
    }
    let vs: ref<VehicleSystem> = GameInstance.GetVehicleSystem(gi);
    if IsDefined(vs) {
      vs.ResetChaseManager();
    }
    FTLog("[Edgerunners2076] RevengeAmbush: disarmed mod-owned PreventionSpawnSystem & reset chase manager at Heat_0.");
  }

  private func CanAttemptRevengeAmbushOutdoors(
    player: ref<GameObject>,
    vPos: Vector4,
    now: Float,
    isManualTest: Bool
  ) -> Bool {
    let gi: GameInstance = this.GetGameInstance();
    let playerPuppet: ref<PlayerPuppet> = player as PlayerPuppet;
    if !IsDefined(playerPuppet) || playerPuppet.IsDead() {
      this.LogRevengeGateBlocked("PlayerDeadOrMissing", now, isManualTest);
      return false;
    }
    if this.IsPlayerInAfterlife() {
      this.LogRevengeGateBlocked("InAfterlife", now, isManualTest);
      return false;
    }
    if PlayerPuppet.GetSceneTier(playerPuppet) > EnumInt(GameplayTier.Tier1_FullGameplay) {
      this.LogRevengeGateBlocked("SceneTierAboveTier1", now, isManualTest);
      return false;
    }
    if StatusEffectSystem.ObjectHasStatusEffectWithTag(player, n"NoCombat") {
      this.LogRevengeGateBlocked("NoCombatStatus", now, isManualTest);
      return false;
    }
    let psmBB: ref<IBlackboard> = GameInstance.GetBlackboardSystem(gi).GetLocalInstanced(player.GetEntityID(), GetAllBlackboardDefs().PlayerStateMachine);
    if IsDefined(psmBB) && psmBB.GetInt(GetAllBlackboardDefs().PlayerStateMachine.Zones) == EnumInt(gamePSMZones.Safe) {
      this.LogRevengeGateBlocked("SafeZone", now, isManualTest);
      return false;
    }

    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    if !IsDefined(pss) {
      this.LogRevengeGateBlocked("NoPreventionSpawnSystem", now, isManualTest);
      return false;
    }
    if pss.IsPointInPreventionFreeArea(vPos) {
      this.LogRevengeGateBlocked("PreventionFreeArea", now, isManualTest);
      return false;
    }
    return true;
  }

  private func CheckRevengeAmbushRoadInfo(
    pss: ref<PreventionSpawnSystem>,
    vPos: Vector4,
    now: Float,
    isManualTest: Bool,
    suppressLog: Bool,
    out outRoadLen: Float,
    out outRoadDZ: Float
  ) -> Bool {
    outRoadLen = -1.0;
    outRoadDZ = -1.0;
    let roadInfo: NearestRoadFromPlayerInfo;
    pss.GetNearestRoadFromPlayerInfo(roadInfo);
    if Vector4.IsXYZZero(roadInfo.point) {
      if !suppressLog {
        this.LogRevengeGateBlocked("NoNearestRoadPoint", now, isManualTest);
      }
      return false;
    }
    outRoadLen = roadInfo.pathLength;
    outRoadDZ = AbsF(vPos.Z - roadInfo.point.Z);
    if roadInfo.pathLength < 0.0 || roadInfo.pathLength > 80.0 {
      if !suppressLog {
        this.LogRevengeGateBlocked(s"RoadTooFar(pathLength=\(roadInfo.pathLength))", now, isManualTest);
      }
      return false;
    }
    if outRoadDZ > 20.0 {
      if !suppressLog {
        this.LogRevengeGateBlocked(s"RoadDeltaZTooHigh(dZ=\(outRoadDZ))", now, isManualTest);
      }
      return false;
    }
    return true;
  }

  private func TryLaunchRevengeAmbush(
    player: ref<GameObject>,
    qs: ref<QuestsSystem>,
    stateSys: ref<EdgerunnersStateSystem>,
    castSys: ref<EdgerunnersCastSystem>,
    isManualTest: Bool
  ) -> Bool {
    if this.m_revengeState != 0 {
      return false;
    }
    let gi: GameInstance = this.GetGameInstance();
    let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    let vPos: Vector4 = player.GetWorldPosition();
    if !this.CanAttemptRevengeAmbushOutdoors(player, vPos, now, isManualTest) {
      this.DisarmRevengePreventionSpawnIfOwned();
      return false;
    }

    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    if !IsDefined(pss) {
      return false;
    }

    let passengers: array<TweakDBID>;
    let lucyAlive: Bool = qs.GetFact(EdgerunnersFacts.LucyDead()) == 0;
    let davidAlive: Bool = qs.GetFact(EdgerunnersFacts.DavidDead()) == 0;
    if lucyAlive {
      let lucyRec: TweakDBID = castSys.ResolveSpawnRecordID(EdgerunnersCastRole.Lucy);
      if TDBID.IsValid(lucyRec) {
        ArrayPush(passengers, lucyRec);
      }
    }
    if davidAlive {
      let davidRec: TweakDBID = castSys.ResolveSpawnRecordID(EdgerunnersCastRole.David);
      if TDBID.IsValid(davidRec) {
        ArrayPush(passengers, davidRec);
      }
    }
    if ArraySize(passengers) == 0 {
      this.DisarmRevengePreventionSpawnIfOwned();
      return false;
    }

    // Arm PreventionSpawnSystem at 0 stars BEFORE querying GetNearestRoadFromPlayerInfo / strategies.
    let justArmed: Bool = this.ArmRevengePreventionSpawnIfNeeded(pss, now);
    let inWarmup: Bool = justArmed || (this.m_revengePssArmedByMod && (now - this.m_revengePssArmTime < 1.0));

    let roadLen: Float = 0.0;
    let roadDZ: Float = 0.0;
    let roadOk: Bool = this.CheckRevengeAmbushRoadInfo(pss, vPos, now, isManualTest, inWarmup && !isManualTest, roadLen, roadDZ);
    if !roadOk {
      return false;
    }
    if inWarmup && !isManualTest && !pss.IsAnyStrategyAvailable() {
      return false;
    }

    let strategy: ref<BaseStrategyRequest>;
    let chosenStratName: String = "";
    let distRange: Vector2;
    let angleRange: Vector2;
    angleRange.X = -180.0;
    angleRange.Y = 180.0;

    if this.m_revengeConsecutiveFailures >= 1 {
      let rot: Int32 = this.m_revengeConsecutiveFailures % 4;
      if rot == 1 {
        distRange.X = 60.0;
        distRange.Y = 95.0;
        strategy = DriveTowardsPlayerStrategyRequest.Create(distRange, 35.0);
        chosenStratName = "DriveTowardsPlayer(fallback)";
      } else if rot == 2 {
        distRange.X = 60.0;
        distRange.Y = 100.0;
        strategy = DriveAwayFromPlayerStrategyRequest.Create(distRange, 35.0);
        chosenStratName = "DriveAwayFromPlayer(fallback)";
      } else if rot == 3 {
        distRange.X = 65.0;
        distRange.Y = 110.0;
        strategy = SearchFromAnywhereStrategyRequest.Create(distRange, angleRange);
        chosenStratName = "SearchFromAnywhere(fallback)";
      } else {
        distRange.X = 65.0;
        distRange.Y = 110.0;
        strategy = GetToPlayerFromAnywhereStrategyRequest.Create(distRange, 35.0);
        chosenStratName = "GetToPlayerFromAnywhere(fallback)";
      }
    } else if pss.IsStrategyAvailable(vehiclePoliceStrategy.DriveTowardsPlayer) {
      distRange.X = 60.0;
      distRange.Y = 95.0;
      strategy = DriveTowardsPlayerStrategyRequest.Create(distRange, 35.0);
      chosenStratName = "DriveTowardsPlayer";
    } else if pss.IsStrategyAvailable(vehiclePoliceStrategy.DriveAwayFromPlayer) {
      distRange.X = 60.0;
      distRange.Y = 100.0;
      strategy = DriveAwayFromPlayerStrategyRequest.Create(distRange, 35.0);
      chosenStratName = "DriveAwayFromPlayer";
    } else if pss.IsStrategyAvailable(vehiclePoliceStrategy.InterceptAtNextIntersection) {
      distRange.X = 100.0;
      distRange.Y = 200.0;
      strategy = InterceptAtNextIntersectionStrategyRequest.Create(distRange, 35.0);
      chosenStratName = "InterceptAtNextIntersection";
    } else if pss.IsStrategyAvailable(vehiclePoliceStrategy.GetToPlayerFromAnywhere) {
      distRange.X = 65.0;
      distRange.Y = 110.0;
      strategy = GetToPlayerFromAnywhereStrategyRequest.Create(distRange, 35.0);
      chosenStratName = "GetToPlayerFromAnywhere";
    } else if pss.IsStrategyAvailable(vehiclePoliceStrategy.SearchFromAnywhere) {
      distRange.X = 65.0;
      distRange.Y = 110.0;
      strategy = SearchFromAnywhereStrategyRequest.Create(distRange, angleRange);
      chosenStratName = "SearchFromAnywhere";
    } else {
      distRange.X = 65.0;
      distRange.Y = 110.0;
      strategy = GetToPlayerFromAnywhereStrategyRequest.Create(distRange, 35.0);
      chosenStratName = "GetToPlayerFromAnywhere(default)";
    }

    let anyStratAvail: Bool = pss.IsAnyStrategyAvailable();
    let reqID: Uint32 = pss.RequestChaseVehicle(EdgerunnersConfig.RevengeAmbushVehicleRecordID(), passengers, strategy);
    if reqID == 0u {
      this.m_revengeConsecutiveFailures += 1;
      let backoffSec: Float = EdgerunnersConfig.RevengeAmbushRetryBackoffSec();
      this.m_revengeRetryBackoffUntil = now + backoffSec;
      FTLog(s"[Edgerunners2076] RevengeAmbush: RequestChaseVehicle returned 0 (strategy=\(chosenStratName), anyStrat=\(anyStratAvail), failCount=\(this.m_revengeConsecutiveFailures), pathLen=\(roadLen), dZ=\(roadDZ)); backing off \(backoffSec)s.");
      return false;
    }

    this.m_revengeVehicleRequestID = reqID;
    this.m_revengeSpawnRequestTime = now;
    this.m_revengeState = 1; // Spawning
    FTLog(s"[Edgerunners2076] RevengeAmbush: RequestChaseVehicle issued (reqID=\(reqID), strategy=\(chosenStratName), anyStrat=\(anyStratAvail), passengers=\(ArraySize(passengers)), pathLen=\(roadLen), dZ=\(roadDZ)).");
    return true;
  }

  public func TryHandleRevengeVehicleSpawnFinished(requestResult: SpawnRequestResult) -> Bool {
    if this.m_revengeVehicleRequestID == 0u || requestResult.requestID != this.m_revengeVehicleRequestID {
      return false;
    }
    this.m_revengeVehicleRequestID = 0u;

    let gi: GameInstance = this.GetGameInstance();
    let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    if !requestResult.success || ArraySize(requestResult.spawnedObjects) == 0 {
      this.m_revengeState = 0;
      this.m_revengeConsecutiveFailures += 1;
      let backoffSec: Float = EdgerunnersConfig.RevengeAmbushRetryBackoffSec();
      this.m_revengeRetryBackoffUntil = now + backoffSec;
      FTLog(s"[Edgerunners2076] RevengeAmbush: spawn request \(requestResult.requestID) failed (success=\(requestResult.success), objs=\(ArraySize(requestResult.spawnedObjects)), failCount=\(this.m_revengeConsecutiveFailures)); retrying in \(backoffSec)s.");
      return true;
    }

    let player: ref<GameObject> = this.GetLocalPlayer();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    if !IsDefined(player) || !IsDefined(qs) || !IsDefined(stateSys) || !IsDefined(castSys) {
      this.CleanupRevengeAmbushEncounter();
      return true;
    }

    let lucyRec: TweakDBID = castSys.ResolveSpawnRecordID(EdgerunnersCastRole.Lucy);
    let davidRec: TweakDBID = castSys.ResolveSpawnRecordID(EdgerunnersCastRole.David);
    let lucyAlive: Bool = qs.GetFact(EdgerunnersFacts.LucyDead()) == 0;
    let davidAlive: Bool = qs.GetFact(EdgerunnersFacts.DavidDead()) == 0;

    let spawnedVeh: ref<VehicleObject> = null;
    let spawnedNpcs: array<ref<NPCPuppet>>;
    let i: Int32 = 0;
    while i < ArraySize(requestResult.spawnedObjects) {
      let obj: ref<GameObject> = requestResult.spawnedObjects[i];
      if IsDefined(obj) {
        let veh: ref<VehicleObject> = obj as VehicleObject;
        if IsDefined(veh) {
          spawnedVeh = veh;
        } else {
          let npc: ref<NPCPuppet> = obj as NPCPuppet;
          if IsDefined(npc) {
            ArrayPush(spawnedNpcs, npc);
          }
        }
      }
      i += 1;
    }

    if !IsDefined(spawnedVeh) || ArraySize(spawnedNpcs) == 0 {
      this.m_revengeConsecutiveFailures += 1;
      let backoffSec: Float = EdgerunnersConfig.RevengeAmbushRetryBackoffSec();
      this.CleanupRevengeAmbushEncounter();
      this.m_revengeRetryBackoffUntil = now + backoffSec;
      FTLog(s"[Edgerunners2076] RevengeAmbush: spawn request \(requestResult.requestID) missing vehicle or NPCs (hasVeh=\(IsDefined(spawnedVeh)), npcs=\(ArraySize(spawnedNpcs)), failCount=\(this.m_revengeConsecutiveFailures)); retrying in \(backoffSec)s.");
      return true;
    }

    this.m_revengeVehicle = spawnedVeh;
    this.m_revengeVehicleID = spawnedVeh.GetEntityID();
    this.m_revengeLucy = null;
    this.m_revengeDavid = null;
    let emptyID: EntityID;
    this.m_revengeLucyID = emptyID;
    this.m_revengeDavidID = emptyID;

    // Identify Lucy vs David by record ID, with index fallback.
    let n: Int32 = 0;
    while n < ArraySize(spawnedNpcs) {
      let cand: ref<NPCPuppet> = spawnedNpcs[n];
      let recID: TweakDBID = cand.GetRecordID();
      if !IsDefined(this.m_revengeLucy) && (recID == lucyRec || recID == EdgerunnersRecords.Lucy()) {
        this.m_revengeLucy = cand;
        this.m_revengeLucyID = cand.GetEntityID();
      } else if !IsDefined(this.m_revengeDavid) && (recID == davidRec || recID == EdgerunnersRecords.David()) {
        this.m_revengeDavid = cand;
        this.m_revengeDavidID = cand.GetEntityID();
      }
      n += 1;
    }
    // Index fallback if any spawned NPC wasn't matched by record ID.
    n = 0;
    while n < ArraySize(spawnedNpcs) {
      let cand2: ref<NPCPuppet> = spawnedNpcs[n];
      let cid: EntityID = cand2.GetEntityID();
      if !Equals(cid, this.m_revengeLucyID) && !Equals(cid, this.m_revengeDavidID) {
        if lucyAlive && !IsDefined(this.m_revengeLucy) {
          this.m_revengeLucy = cand2;
          this.m_revengeLucyID = cid;
        } else if davidAlive && !IsDefined(this.m_revengeDavid) {
          this.m_revengeDavid = cand2;
          this.m_revengeDavidID = cid;
        }
      }
      n += 1;
    }

    if IsDefined(this.m_revengeLucy) {
      castSys.RegisterExternallySpawnedCastPuppet(this.m_revengeLucy, EdgerunnersCastRole.Lucy, true);
    }
    if IsDefined(this.m_revengeDavid) {
      castSys.RegisterExternallySpawnedCastPuppet(this.m_revengeDavid, EdgerunnersCastRole.David, true);
    }

    // Ensure mutual friendliness, hostility to V, alerted state, and immediate threat injection.
    if IsDefined(this.m_revengeLucy) && IsDefined(this.m_revengeDavid) {
      let la: ref<AttitudeAgent> = this.m_revengeLucy.GetAttitudeAgent();
      let da: ref<AttitudeAgent> = this.m_revengeDavid.GetAttitudeAgent();
      if IsDefined(la) && IsDefined(da) {
        la.SetAttitudeTowards(da, EAIAttitude.AIA_Friendly);
        da.SetAttitudeTowards(la, EAIAttitude.AIA_Friendly);
      }
    }
    if IsDefined(this.m_revengeLucy) {
      NPCStatesComponent.AlertPuppet(this.m_revengeLucy);
      TargetTrackingExtension.InjectThreat(this.m_revengeLucy, player, 1.0);
    }
    if IsDefined(this.m_revengeDavid) {
      NPCStatesComponent.AlertPuppet(this.m_revengeDavid);
      TargetTrackingExtension.InjectThreat(this.m_revengeDavid, player, 1.0);
    }

    let attemptNum: Int32 = stateSys.IncrementRevengeAmbushAttempts();
    this.m_revengeConsecutiveFailures = 0;
    this.m_revengeAmbushStartTime = now;
    this.m_revengeChaseEngaged = false;
    this.m_revengeChaseEngageTime = 0.0;
    this.m_revengeDismountStartTime = 0.0;
    this.m_revengeDisengageStartTime = 0.0;
    this.m_revengeStallElapsed = 0.0;
    this.m_revengeNextHackTime = now + 2.0;
    this.m_revengeCombatRefreshTicks = 0;
    this.m_revengeWindowOpened = false;
    this.m_revengeHardUnmountDone = false;
    this.m_revengeState = 2; // Chasing

    this.SendRevengeVehicleChaseCommand(spawnedVeh, player);
    if IsDefined(this.m_revengeLucy) && IsDefined(this.m_revengeDavid) {
      this.OpenRevengePassengerWindow(spawnedVeh);
    }
    this.RegisterRevengeNcpdMappin(spawnedVeh);

    FTLog(s"[Edgerunners2076] RevengeAmbush: spawned & chasing (attempt=\(attemptNum)/\(EdgerunnersConfig.RevengeAmbushMaxAttempts()), reqID=\(requestResult.requestID), success=\(requestResult.success), objs=\(ArraySize(requestResult.spawnedObjects)), hasLucy=\(IsDefined(this.m_revengeLucy)), hasDavid=\(IsDefined(this.m_revengeDavid))).");
    return true;
  }

  public func TryHandleRevengeEntityDespawn(entityID: EntityID) -> Bool {
    if !EntityID.IsDefined(entityID) {
      return false;
    }
    let matched: Bool = false;
    let emptyID: EntityID;
    if EntityID.IsDefined(this.m_revengeVehicleID) && Equals(this.m_revengeVehicleID, entityID) {
      this.m_revengeVehicle = null;
      this.m_revengeVehicleID = emptyID;
      matched = true;
    }
    if EntityID.IsDefined(this.m_revengeLucyID) && Equals(this.m_revengeLucyID, entityID) {
      this.m_revengeLucy = null;
      this.m_revengeLucyID = emptyID;
      matched = true;
    }
    if EntityID.IsDefined(this.m_revengeDavidID) && Equals(this.m_revengeDavidID, entityID) {
      this.m_revengeDavid = null;
      this.m_revengeDavidID = emptyID;
      matched = true;
    }
    return matched;
  }

  private func SendRevengeVehicleChaseCommand(vehicle: ref<VehicleObject>, player: ref<GameObject>) -> Void {
    if !IsDefined(vehicle) || !IsDefined(player) {
      return;
    }
    let cmd: ref<AIVehicleChaseCommand> = new AIVehicleChaseCommand();
    cmd.target = player;
    cmd.distanceMin = 4.0;
    cmd.distanceMax = 14.0;
    cmd.aggressiveRamming = true;
    cmd.boostDrivingStats = true;
    cmd.ignoreChaseVehiclesLimit = true;
    cmd.forcedStartSpeed = 12.0;
    cmd.needDriver = true;

    let vehAI: ref<AIVehicleAgent> = vehicle.GetAIComponent();
    if IsDefined(vehAI) {
      vehAI.SetInitCmd(cmd);
    }
    let evt: ref<AICommandEvent> = new AICommandEvent();
    evt.command = cmd;
    vehicle.QueueEvent(evt);
  }

  private func OpenRevengePassengerWindow(vehicle: ref<VehicleObject>) -> Void {
    if !IsDefined(vehicle) {
      return;
    }
    let winEvt: ref<VehicleExternalWindowRequestEvent> = new VehicleExternalWindowRequestEvent();
    winEvt.slotName = n"seat_front_right";
    winEvt.shouldOpen = true;
    winEvt.speed = n"Fast";
    vehicle.QueueEvent(winEvt);
    this.m_revengeWindowOpened = true;
  }

  private func BeginRevengeDismount(now: Float) -> Void {
    if this.m_revengeState == 3 || this.m_revengeState == 4 {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    let ws: ref<WorkspotGameSystem> = GameInstance.GetWorkspotSystem(gi);

    this.m_revengeState = 3; // Dismounting
    this.m_revengeDismountStartTime = now;
    this.m_revengeHardUnmountDone = false;

    if IsDefined(this.m_revengeVehicle) {
      let vehAI: ref<AIVehicleAgent> = this.m_revengeVehicle.GetAIComponent();
      if IsDefined(vehAI) {
        vehAI.CancelOrInterruptCommand(n"AIVehicleChaseCommand", false, true);
        vehAI.SetInitCmd(null);
      }
      if IsDefined(pss) {
        pss.InterruptAllActionAndCommands(this.m_revengeVehicle);
      }
      this.m_revengeVehicle.ForceBrakesUntilStoppedOrFor(2.0);
    }

    this.RequestSoftUnmountRevengePuppet(this.m_revengeLucy, ws);
    this.RequestSoftUnmountRevengePuppet(this.m_revengeDavid, ws);
    this.DebugLog("Revenge Ambush: braking Type-66 & dismounting attackers to fight on foot.");
  }

  private func RequestSoftUnmountRevengePuppet(npc: ref<NPCPuppet>, ws: ref<WorkspotGameSystem>) -> Void {
    if !IsDefined(npc) || npc.IsDead() {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    if !VehicleComponent.IsMountedToVehicle(gi, npc) {
      return;
    }
    let mountData: ref<MountEventData> = new MountEventData();
    mountData.isInstant = false;
    mountData.ignoreHLS = true;
    if IsDefined(this.m_revengeVehicle) {
      mountData.mountParentEntityId = this.m_revengeVehicle.GetEntityID();
    }
    let unmountCmd: ref<AIUnmountCommand> = new AIUnmountCommand();
    unmountCmd.mountData = mountData;
    let cmdEvt: ref<AICommandEvent> = new AICommandEvent();
    cmdEvt.command = unmountCmd;
    npc.QueueEvent(cmdEvt);

    if IsDefined(ws) && IsDefined(this.m_revengeVehicle) {
      let zeroDelta: Vector4;
      let identQuat: Quaternion;
      identQuat.r = 1.0;
      ws.UnmountFromVehicle(this.m_revengeVehicle, npc, false, zeroDelta, identQuat, n"combat");
    }
  }

  private func ForceHardUnmountRevengePuppet(npc: ref<NPCPuppet>) -> Void {
    if !IsDefined(npc) || npc.IsDead() {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    if !VehicleComponent.IsMountedToVehicle(gi, npc) {
      return;
    }
    let ws: ref<WorkspotGameSystem> = GameInstance.GetWorkspotSystem(gi);
    if IsDefined(ws) {
      ws.UnmountFromVehicle(this.m_revengeVehicle, npc, true);
      ws.StopNpcInWorkspot(npc);
    }
    let mf: ref<IMountingFacility> = GameInstance.GetMountingFacility(gi);
    if IsDefined(mf) {
      let info: MountingInfo = mf.GetMountingInfoSingleWithObjects(npc);
      if IMountingFacility.InfoIsComplete(info) {
        let req: ref<UnmountingRequest> = new UnmountingRequest();
        req.lowLevelMountingInfo = info;
        let md: ref<MountEventData> = new MountEventData();
        md.isInstant = true;
        md.ignoreHLS = true;
        req.mountData = md;
        mf.Unmount(req);
      }
    }
    if IsDefined(this.m_revengeVehicle) {
      let noDrvEvt: ref<AIEvent> = new AIEvent();
      noDrvEvt.name = n"NoDriver";
      this.m_revengeVehicle.QueueEvent(noDrvEvt);
    }
  }

  private func BeginRevengeDisengage(player: ref<GameObject>, now: Float) -> Void {
    if this.m_revengeState == 5 {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);

    this.m_revengeState = 5; // Disengaging
    this.m_revengeDisengageStartTime = now;
    this.UnregisterRevengeNcpdMappin();

    if IsDefined(this.m_revengeDavid) {
      this.DeactivateDavidSandevistan(this.m_revengeDavid);
    }

    let playerAgent: ref<AttitudeAgent> = IsDefined(player) ? player.GetAttitudeAgent() : null;
    if IsDefined(this.m_revengeLucy) && !this.m_revengeLucy.IsDead() && IsDefined(playerAgent) {
      let la: ref<AttitudeAgent> = this.m_revengeLucy.GetAttitudeAgent();
      if IsDefined(la) {
        la.SetAttitudeTowards(playerAgent, EAIAttitude.AIA_Neutral);
      }
    }
    if IsDefined(this.m_revengeDavid) && !this.m_revengeDavid.IsDead() && IsDefined(playerAgent) {
      let da: ref<AttitudeAgent> = this.m_revengeDavid.GetAttitudeAgent();
      if IsDefined(da) {
        da.SetAttitudeTowards(playerAgent, EAIAttitude.AIA_Neutral);
      }
    }

    // If intact car + a living occupant is still mounted, send panic / drive-away command so they peel off.
    let lucyMounted: Bool = IsDefined(this.m_revengeLucy) && !this.m_revengeLucy.IsDead() && VehicleComponent.IsMountedToVehicle(gi, this.m_revengeLucy);
    let davidMounted: Bool = IsDefined(this.m_revengeDavid) && !this.m_revengeDavid.IsDead() && VehicleComponent.IsMountedToVehicle(gi, this.m_revengeDavid);
    if IsDefined(this.m_revengeVehicle) && !this.m_revengeVehicle.IsDestroyed() && (lucyMounted || davidMounted) {
      let vehAI: ref<AIVehicleAgent> = this.m_revengeVehicle.GetAIComponent();
      if IsDefined(vehAI) {
        vehAI.CancelOrInterruptCommand(n"AIVehicleChaseCommand", false, true);
        vehAI.SetInitCmd(null);
      }
      if IsDefined(pss) {
        pss.InterruptAllActionAndCommands(this.m_revengeVehicle);
      }

      let panicCmd: ref<AIVehiclePanicCommand> = new AIVehiclePanicCommand();
      panicCmd.tryDriveAwayFromPlayer = true;
      panicCmd.allowSimplifiedMovement = true;
      panicCmd.ignoreTickets = true;
      panicCmd.needDriver = true;
      if IsDefined(vehAI) {
        vehAI.SetInitCmd(panicCmd);
      }
      let panicEvt: ref<AICommandEvent> = new AICommandEvent();
      panicEvt.command = panicCmd;
      this.m_revengeVehicle.QueueEvent(panicEvt);

      if !IsDefined(vehAI) && IsDefined(player) {
        let awayDir: Vector4 = Vector4.Normalize2D(this.m_revengeVehicle.GetWorldPosition() - player.GetWorldPosition());
        let vehPos: Vector4 = this.m_revengeVehicle.GetWorldPosition();
        let awayPos: Vector3;
        awayPos.X = vehPos.X + awayDir.X * 160.0;
        awayPos.Y = vehPos.Y + awayDir.Y * 160.0;
        awayPos.Z = vehPos.Z;
        let driveCmd: ref<AIVehicleDriveToPointAutonomousCommand> = new AIVehicleDriveToPointAutonomousCommand();
        driveCmd.targetPosition = awayPos;
        driveCmd.maxSpeed = 28.0;
        driveCmd.minSpeed = 12.0;
        driveCmd.forcedStartSpeed = 14.0;
        driveCmd.clearTrafficOnPath = true;
        driveCmd.driveDownTheRoadIndefinitely = true;
        driveCmd.needDriver = true;
        let driveEvt: ref<AICommandEvent> = new AICommandEvent();
        driveEvt.command = driveCmd;
        this.m_revengeVehicle.QueueEvent(driveEvt);
      }
    }

    FTLog("[Edgerunners2076] RevengeAmbush: 30s engaged chase elapsed -> disengaging and peeling off.");
  }

  private func FinishRevengeDisengageAndArmRetry(qs: ref<QuestsSystem>, stateSys: ref<EdgerunnersStateSystem>) -> Void {
    this.CleanupRevengeAmbushEncounter();
    if IsDefined(stateSys) {
      stateSys.CancelRevengeAmbushCooldown();
    }
    FTLog("[Edgerunners2076] RevengeAmbush: despawned cleanly -> one-time event complete.");
  }

  public func OnRevengeAmbushMemberKilled(npc: ref<NPCPuppet>, role: EdgerunnersCastRole) -> Void {
    if Equals(role, EdgerunnersCastRole.David) && IsDefined(npc) {
      this.DeactivateDavidSandevistan(npc);
    }
    if this.m_revengeState == 0 {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if IsDefined(player) && IsDefined(qs) && IsDefined(stateSys) {
      this.TryCompleteRevengeAmbush(player, qs, stateSys);
    }
  }

  private func TryCompleteRevengeAmbush(player: ref<GameObject>, qs: ref<QuestsSystem>, stateSys: ref<EdgerunnersStateSystem>) -> Void {
    if qs.GetFact(EdgerunnersFacts.RevengeAmbushDone()) != 0 {
      return;
    }
    if qs.GetFact(EdgerunnersFacts.DavidDead()) != 1 || qs.GetFact(EdgerunnersFacts.LucyDead()) != 1 {
      return;
    }

    stateSys.RecordRevengeAmbushDone();
    this.UnregisterRevengeNcpdMappin();

    let gi: GameInstance = this.GetGameInstance();
    let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(gi);
    if IsDefined(ts) && IsDefined(player) {
      ts.GiveItem(player, MarketSystem.Money(), EdgerunnersConfig.ConstructionSiteRewardEddies());
    }
    let uiSys: ref<UISystem> = GameInstance.GetUISystem(gi);
    if IsDefined(uiSys) {
      let doneEvt: ref<NCPDJobDoneEvent> = new NCPDJobDoneEvent();
      doneEvt.levelXPAwarded = 250;
      doneEvt.streetCredXPAwarded = 150;
      uiSys.QueueEvent(doneEvt);
    }

    // Transition back to Idle while leaving the car wreck naturally in the world.
    this.m_revengeState = 0;
    this.m_revengeVehicleRequestID = 0u;
    this.m_revengeVehicle = null;
    this.m_revengeLucy = null;
    this.m_revengeDavid = null;
    let emptyID: EntityID;
    this.m_revengeVehicleID = emptyID;
    this.m_revengeLucyID = emptyID;
    this.m_revengeDavidID = emptyID;
    this.m_revengeAmbushStartTime = 0.0;
    this.m_revengeChaseEngaged = false;
    this.m_revengeChaseEngageTime = 0.0;
    this.m_revengeDismountStartTime = 0.0;
    this.m_revengeDisengageStartTime = 0.0;
    this.m_revengeStallElapsed = 0.0;
    this.m_revengeNextHackTime = 0.0;
    this.m_revengeCombatRefreshTicks = 0;
    this.m_revengeWindowOpened = false;
    this.m_revengeHardUnmountDone = false;
    this.m_revengeConsecutiveFailures = 0;

    this.DisarmRevengePreventionSpawnIfOwned();
    this.RefreshWorldProgressionWatches();
    FTLog("[Edgerunners2076] RevengeAmbush: completed (both Lucy & David killed) -> paid $2076 + queued NCPDJobDoneEvent.");
  }

  public func CleanupRevengeAmbushEncounter() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);

    if this.m_revengeVehicleRequestID != 0u {
      if IsDefined(pss) {
        pss.CancelSpawnRequest(this.m_revengeVehicleRequestID);
      }
      this.m_revengeVehicleRequestID = 0u;
    }

    this.UnregisterRevengeNcpdMappin();

    if IsDefined(this.m_revengeDavid) {
      this.DeactivateDavidSandevistan(this.m_revengeDavid);
    }

    let hadRevengeActors: Bool = this.m_revengeState != 0
      || EntityID.IsDefined(this.m_revengeVehicleID)
      || EntityID.IsDefined(this.m_revengeLucyID)
      || EntityID.IsDefined(this.m_revengeDavidID);

    if hadRevengeActors {
      if IsDefined(pss) {
        if IsDefined(this.m_revengeVehicle) {
          pss.RequestDespawnVehicleAndPassengers(this.m_revengeVehicle);
        }
        if EntityID.IsDefined(this.m_revengeVehicleID) {
          pss.RequestDespawn(this.m_revengeVehicleID);
        }
      }
      if IsDefined(castSys) {
        if EntityID.IsDefined(this.m_revengeDavidID) {
          castSys.DespawnCastRole(EdgerunnersCastRole.David);
        }
        if EntityID.IsDefined(this.m_revengeLucyID) {
          castSys.DespawnCastRole(EdgerunnersCastRole.Lucy);
        }
      }
    }

    this.m_revengeState = 0;
    this.m_revengeSpawnRequestTime = 0.0;
    this.m_revengeVehicle = null;
    this.m_revengeLucy = null;
    this.m_revengeDavid = null;
    let emptyID: EntityID;
    this.m_revengeVehicleID = emptyID;
    this.m_revengeLucyID = emptyID;
    this.m_revengeDavidID = emptyID;
    this.m_revengeAmbushStartTime = 0.0;
    this.m_revengeChaseEngaged = false;
    this.m_revengeChaseEngageTime = 0.0;
    this.m_revengeDismountStartTime = 0.0;
    this.m_revengeDisengageStartTime = 0.0;
    this.m_revengeStallElapsed = 0.0;
    this.m_revengeNextHackTime = 0.0;
    this.m_revengeCombatRefreshTicks = 0;
    this.m_revengeWindowOpened = false;
    this.m_revengeHardUnmountDone = false;
    this.DisarmRevengePreventionSpawnIfOwned();
  }

  private func TickRevengeAmbushEncounter(
    vPos: Vector4,
    player: ref<GameObject>,
    qs: ref<QuestsSystem>,
    stateSys: ref<EdgerunnersStateSystem>,
    castSys: ref<EdgerunnersCastSystem>,
    fb: ref<EdgerunnersFeedbackSystem>
  ) -> Bool {
    let gi: GameInstance = this.GetGameInstance();
    let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    let eligible: Bool = this.IsRevengeAmbushEligible();

    // State 0: Idle
    if this.m_revengeState == 0 {
      if !eligible {
        return false;
      }
      if stateSys.IsRevengeAmbushCooldownActive() || now < this.m_revengeRetryBackoffUntil {
        return true;
      }
      if IsDefined(castSys) {
        this.TryLaunchRevengeAmbush(player, qs, stateSys, castSys, false);
      }
      return true;
    }

    // If Afterlife/reset invalidated continuation while active (not disengaging), clean up immediately.
    // Uses CanActiveRevengeAmbushContinue() so incrementing attempts 0 -> 1 never aborts the active 1st ambush.
    let canContinue: Bool = this.CanActiveRevengeAmbushContinue();
    if !canContinue && this.m_revengeState != 5 {
      if qs.GetFact(EdgerunnersFacts.DavidDead()) == 1 && qs.GetFact(EdgerunnersFacts.LucyDead()) == 1 {
        this.TryCompleteRevengeAmbush(player, qs, stateSys);
      } else {
        this.CleanupRevengeAmbushEncounter();
      }
      return false;
    }

    // State 1: Spawning (10s timeout fallback)
    if this.m_revengeState == 1 {
      if now - this.m_revengeSpawnRequestTime >= 10.0 {
        let pssTimeout: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
        if IsDefined(pssTimeout) && this.m_revengeVehicleRequestID != 0u {
          pssTimeout.CancelSpawnRequest(this.m_revengeVehicleRequestID);
        }
        this.m_revengeVehicleRequestID = 0u;
        this.m_revengeState = 0;
        this.m_revengeConsecutiveFailures += 1;
        let backoffSec: Float = EdgerunnersConfig.RevengeAmbushRetryBackoffSec();
        this.m_revengeRetryBackoffUntil = now + backoffSec;
        FTLog(s"[Edgerunners2076] RevengeAmbush: spawn timed out after 10s (failCount=\(this.m_revengeConsecutiveFailures)); retrying in \(backoffSec)s.");
      }
      return true;
    }

    // Safety completion check for states 2/3/4
    if this.m_revengeState >= 2 && this.m_revengeState <= 4 {
      this.TryCompleteRevengeAmbush(player, qs, stateSys);
      if this.m_revengeState == 0 {
        return false;
      }
    }

    let lucyAlive: Bool = IsDefined(this.m_revengeLucy) && !this.m_revengeLucy.IsDead();
    let davidAlive: Bool = IsDefined(this.m_revengeDavid) && !this.m_revengeDavid.IsDead();

    // State 5: Disengaging (peel off -> despawn once >85m or 12s grace expires)
    if this.m_revengeState == 5 {
      let despawnRange: Float = EdgerunnersConfig.RevengeAmbushDespawnRange();
      let allFar: Bool = true;
      if IsDefined(this.m_revengeVehicle) && Vector4.Distance(vPos, this.m_revengeVehicle.GetWorldPosition()) <= despawnRange {
        allFar = false;
      }
      if lucyAlive && Vector4.Distance(vPos, this.m_revengeLucy.GetWorldPosition()) <= despawnRange {
        allFar = false;
      }
      if davidAlive && Vector4.Distance(vPos, this.m_revengeDavid.GetWorldPosition()) <= despawnRange {
        allFar = false;
      }
      if allFar || (now - this.m_revengeDisengageStartTime >= EdgerunnersConfig.RevengeAmbushDisengageGraceSec()) {
        this.FinishRevengeDisengageAndArmRetry(qs, stateSys);
        return this.IsRevengeAmbushEligible();
      }
      return true;
    }

    // Active combat states (2=Chasing, 3=Dismounting, 4=OnFoot): gate 30s give-up timer on engagement (<=55m or 10s approach cap).
    if (!lucyAlive && !davidAlive) {
      // Both puppets vanished or dead without triggering completion yet.
      this.CleanupRevengeAmbushEncounter();
      return this.IsRevengeAmbushEligible();
    }
    if !this.m_revengeChaseEngaged {
      let withinEngageDist: Bool = false;
      if IsDefined(this.m_revengeVehicle) && Vector4.Distance(vPos, this.m_revengeVehicle.GetWorldPosition()) <= 55.0 {
        withinEngageDist = true;
      }
      if !withinEngageDist && lucyAlive && Vector4.Distance(vPos, this.m_revengeLucy.GetWorldPosition()) <= 55.0 {
        withinEngageDist = true;
      }
      if !withinEngageDist && davidAlive && Vector4.Distance(vPos, this.m_revengeDavid.GetWorldPosition()) <= 55.0 {
        withinEngageDist = true;
      }
      if withinEngageDist || (now - this.m_revengeAmbushStartTime >= 10.0) {
        this.m_revengeChaseEngaged = true;
        this.m_revengeChaseEngageTime = now;
        FTLog(s"[Edgerunners2076] RevengeAmbush: engagement timer armed (within55m=\(withinEngageDist), approachElapsed=\(now - this.m_revengeAmbushStartTime)s).");
      }
    }
    if this.m_revengeChaseEngaged && (now - this.m_revengeChaseEngageTime >= EdgerunnersConfig.RevengeAmbushActiveDurationSec()) {
      this.BeginRevengeDisengage(player, now);
      return true;
    }

    this.UpdateRevengeNcpdMappinPosition(vPos);

    // State 2: Chasing in Quadra Type-66
    if this.m_revengeState == 2 {
      let playerOnFoot: Bool = !VehicleComponent.IsMountedToVehicle(gi, player);
      let vehMissingOrWrecked: Bool = !IsDefined(this.m_revengeVehicle) || this.m_revengeVehicle.IsDestroyed();
      let distVeh: Float = IsDefined(this.m_revengeVehicle) ? Vector4.Distance(vPos, this.m_revengeVehicle.GetWorldPosition()) : 0.0;
      let driverDeadWithPassenger: Bool = IsDefined(this.m_revengeLucy) && this.m_revengeLucy.IsDead() && davidAlive && VehicleComponent.IsMountedToVehicle(gi, this.m_revengeDavid);

      if !vehMissingOrWrecked && playerOnFoot && distVeh <= 40.0 && this.m_revengeVehicle.GetCurrentSpeed() < 1.5 {
        this.m_revengeStallElapsed += 0.5;
      } else {
        this.m_revengeStallElapsed = 0.0;
      }

      let shouldDismount: Bool = vehMissingOrWrecked
        || (playerOnFoot && distVeh <= EdgerunnersConfig.RevengeAmbushDismountRange())
        || driverDeadWithPassenger
        || (this.m_revengeStallElapsed > 6.0);

      if shouldDismount {
        this.BeginRevengeDismount(now);
        return true;
      }

      // Ensure David's passenger window stays open for drive-by shooting.
      if !this.m_revengeWindowOpened && davidAlive && IsDefined(this.m_revengeVehicle) {
        this.OpenRevengePassengerWindow(this.m_revengeVehicle);
      }

      // Periodic threat refresh so drive-by shooting stays aggressive.
      this.m_revengeCombatRefreshTicks += 1;
      if this.m_revengeCombatRefreshTicks >= 4 {
        this.m_revengeCombatRefreshTicks = 0;
        if lucyAlive {
          TargetTrackingExtension.InjectThreat(this.m_revengeLucy, player, 1.0);
        }
        if davidAlive {
          TargetTrackingExtension.InjectThreat(this.m_revengeDavid, player, 1.0);
        }
      }

      // Lucy quickhacks V from the car every 5.0s within 45m.
      if lucyAlive && now >= this.m_revengeNextHackTime {
        this.TryUploadLucyQuickhack(this.m_revengeLucy, player, now);
        this.m_revengeNextHackTime = now + EdgerunnersConfig.RevengeAmbushLucyCarHackIntervalSec();
      }
      return true;
    }

    // State 3: Dismounting (with 2.5s stuck-exit fallback)
    if this.m_revengeState == 3 {
      let lucyStillMounted: Bool = lucyAlive && VehicleComponent.IsMountedToVehicle(gi, this.m_revengeLucy);
      let davidStillMounted: Bool = davidAlive && VehicleComponent.IsMountedToVehicle(gi, this.m_revengeDavid);

      if !lucyStillMounted && !davidStillMounted {
        this.m_revengeState = 4; // OnFoot
        this.m_revengeCombatRefreshTicks = 0;
        if lucyAlive {
          this.RefreshConstructionMemberCombatTarget(this.m_revengeLucy, player, vPos);
        }
        if davidAlive {
          this.RefreshConstructionMemberCombatTarget(this.m_revengeDavid, player, vPos);
          this.ActivateDavidSandevistan(this.m_revengeDavid, now);
        }
        this.DebugLog("Revenge Ambush: attackers dismounted -> OnFoot combat active.");
        return true;
      }

      if !this.m_revengeHardUnmountDone && (now - this.m_revengeDismountStartTime >= 2.5) {
        this.m_revengeHardUnmountDone = true;
        if lucyStillMounted {
          this.ForceHardUnmountRevengePuppet(this.m_revengeLucy);
        }
        if davidStillMounted {
          this.ForceHardUnmountRevengePuppet(this.m_revengeDavid);
        }
        this.m_revengeState = 4; // OnFoot
        if lucyAlive {
          this.RefreshConstructionMemberCombatTarget(this.m_revengeLucy, player, vPos);
        }
        if davidAlive {
          this.RefreshConstructionMemberCombatTarget(this.m_revengeDavid, player, vPos);
          this.ActivateDavidSandevistan(this.m_revengeDavid, now);
        }
        this.DebugLog("Revenge Ambush: 2.5s hard-unmount fallback executed -> OnFoot combat active.");
      }
      return true;
    }

    // State 4: OnFoot combat (David Sandevistan + Lucy quickhacks)
    if this.m_revengeState == 4 {
      this.m_revengeCombatRefreshTicks += 1;
      if this.m_revengeCombatRefreshTicks >= 4 {
        this.m_revengeCombatRefreshTicks = 0;
        if lucyAlive {
          this.RefreshConstructionMemberCombatTarget(this.m_revengeLucy, player, vPos);
        }
        if davidAlive {
          this.RefreshConstructionMemberCombatTarget(this.m_revengeDavid, player, vPos);
        }
      }
      if lucyAlive && now >= this.m_revengeNextHackTime {
        this.TryUploadLucyQuickhack(this.m_revengeLucy, player, now);
        this.m_revengeNextHackTime = now + EdgerunnersConfig.ConstructionSiteLucyHackIntervalSec();
      }
      if davidAlive {
        if this.m_davidSandyActive && now >= this.m_davidSandyNextToggleTime {
          this.DeactivateDavidSandevistan(this.m_revengeDavid);
          this.m_davidSandyNextToggleTime = now + EdgerunnersConfig.ConstructionSiteDavidSandyCooldownSec();
        } else if !this.m_davidSandyActive && now >= this.m_davidSandyNextToggleTime {
          this.ActivateDavidSandevistan(this.m_revengeDavid, now);
        }
      }
      return true;
    }

    return true;
  }

  private const func FindPendingWaveIndex(requestID: Uint32) -> Int32 {
    let i: Int32 = 0;
    while i < ArraySize(this.m_pendingWaveRequests) {
      if IsDefined(this.m_pendingWaveRequests[i]) && this.m_pendingWaveRequests[i].requestID == requestID {
        return i;
      }
      i += 1;
    }
    return -1;
  }

  private const func GetLocalPlayer() -> ref<GameObject> {
    let ps: ref<PlayerSystem> = GameInstance.GetPlayerSystem(this.GetGameInstance());
    if !IsDefined(ps) {
      return null;
    }
    return ps.GetLocalPlayerMainGameObject();
  }

  private const func DebugLog(msg: String) -> Void {
    if EdgerunnersConfig.EnableDebugLogging() {
      ScriptLog(s"[Edgerunners2076:Encounter] \(msg)");
    }
  }
}

// =============================================================================
// Active-Mission Phone Call Suppression & Save Lock Hooks (Pure 2.51 REDscript)
// =============================================================================

@wrapMethod(PhoneSystem)
private func OnTriggerCall(request: ref<questTriggerCallRequest>) -> Void {
  if EdgerunnersEncounterSystem.ShouldBlockIncomingPhoneCall(request) {
    return;
  }
  wrappedMethod(request);
}

@wrapMethod(SaveLocksManager)
private func IsSavingLocked() -> Bool {
  if EdgerunnersStateSystem.IsModSavingLocked(this.GetGameInstance()) {
    return true;
  }
  return wrappedMethod();
}

// =============================================================================
// Live Top-Right Vanilla Quest Tracker HUD Override (QuestTrackerGameController)
// Displays live Edgerunners 2076 mission title & objective instead of Nocturne Op55N1.
// Custom inkText attaches to m_questTrackerContainer (never m_ObjectiveContainer) so
// vanilla QuestTrackerObjectiveLogicController casts can never fail.
// =============================================================================

@addField(QuestTrackerObjectiveLogicController)
private let m_edgerunnersTitleCol: ref<inkVerticalPanel>;

@addField(QuestTrackerObjectiveLogicController)
private let m_edgerunnersDavidBarRow: ref<inkHorizontalPanel>;

@addField(QuestTrackerObjectiveLogicController)
private let m_edgerunnersDavidBarFill: ref<inkRectangle>;

@addField(QuestTrackerObjectiveLogicController)
private let m_edgerunnersDavidBarText: ref<inkText>;

@addMethod(QuestTrackerObjectiveLogicController)
public func UpdateEdgerunnersHealthBar(visible: Bool, label: String, hpPct: Int32, secondsLeft: Int32) -> Void {
  if !visible {
    if IsDefined(this.m_edgerunnersDavidBarRow) {
      this.m_edgerunnersDavidBarRow.SetVisible(false);
    }
    return;
  }

  if !IsDefined(this.m_edgerunnersDavidBarRow) {
    let rootComp: ref<inkCompoundWidget> = this.GetRootCompoundWidget();
    let listPanel: ref<inkHorizontalPanel> = IsDefined(rootComp) ? (rootComp.GetWidget(n"list") as inkHorizontalPanel) : null;
    let titleWidget: wref<inkWidget> = inkWidgetRef.Get(this.m_objectiveTitle);
    if !IsDefined(listPanel) || !IsDefined(titleWidget) {
      return;
    }

    let titleCol: ref<inkVerticalPanel> = new inkVerticalPanel();
    titleCol.SetName(n"EdgerunnersTitleCol");
    titleCol.SetFitToContent(true);
    titleCol.SetChildOrder(inkEChildOrder.Forward);
    titleCol.SetHAlign(inkEHorizontalAlign.Left);
    titleCol.Reparent(listPanel);
    titleWidget.Reparent(titleCol, 0);
    this.m_edgerunnersTitleCol = titleCol;

    let barRow: ref<inkHorizontalPanel> = new inkHorizontalPanel();
    barRow.SetName(n"EdgerunnersDavidBarRow");
    barRow.SetFitToContent(true);
    barRow.SetMargin(0.0, 6.0, 0.0, 0.0);
    barRow.Reparent(titleCol, 1);

    let trackCanvas: ref<inkCanvas> = new inkCanvas();
    trackCanvas.SetName(n"EdgerunnersDavidBarTrack");
    trackCanvas.SetSize(220.0, 12.0);
    trackCanvas.SetVAlign(inkEVerticalAlign.Center);
    trackCanvas.Reparent(barRow);

    let bgRect: ref<inkRectangle> = new inkRectangle();
    bgRect.SetName(n"EdgerunnersDavidBarBg");
    bgRect.SetSize(220.0, 12.0);
    let bgColor: HDRColor;
    bgColor.Red = 0.12; bgColor.Green = 0.12; bgColor.Blue = 0.14; bgColor.Alpha = 0.85;
    bgRect.SetTintColor(bgColor);
    bgRect.Reparent(trackCanvas);

    let fillRect: ref<inkRectangle> = new inkRectangle();
    fillRect.SetName(n"EdgerunnersDavidBarFill");
    fillRect.SetSize(132.0, 12.0);
    fillRect.Reparent(trackCanvas);

    let txt: ref<inkText> = new inkText();
    txt.SetName(n"EdgerunnersDavidBarText");
    txt.SetFontFamily("base\\gameplay\\gui\\fonts\\blender\\blender.inkfontfamily", n"Medium");
    txt.SetFontSize(26);
    txt.SetLetterCase(textLetterCase.OriginalCase);
    txt.SetFitToContent(true);
    txt.SetMargin(10.0, 0.0, 0.0, 0.0);
    txt.SetVAlign(inkEVerticalAlign.Center);
    txt.Reparent(barRow);

    this.m_edgerunnersDavidBarRow = barRow;
    this.m_edgerunnersDavidBarFill = fillRect;
    this.m_edgerunnersDavidBarText = txt;
  }

  let clampedPct: Int32 = Clamp(hpPct, 0, 100);
  let clampedSec: Int32 = Max(0, secondsLeft);
  let mins: Int32 = clampedSec / 60;
  let secs: Int32 = clampedSec % 60;
  let secStr: String = secs < 10 ? s"0\(secs)" : s"\(secs)";
  let ratio: Float = ClampF(Cast<Float>(clampedPct) / 100.0, 0.0, 1.0);

  let fillColor: HDRColor;
  if clampedPct <= 25 {
    fillColor.Red = 1.0; fillColor.Green = 0.22; fillColor.Blue = 0.22; fillColor.Alpha = 1.0;
  } else {
    fillColor.Red = 1.0; fillColor.Green = 0.78; fillColor.Blue = 0.20; fillColor.Alpha = 1.0;
  }

  if IsDefined(this.m_edgerunnersDavidBarFill) {
    this.m_edgerunnersDavidBarFill.SetSize(220.0 * ratio, 12.0);
    this.m_edgerunnersDavidBarFill.SetTintColor(fillColor);
  }
  if IsDefined(this.m_edgerunnersDavidBarText) {
    this.m_edgerunnersDavidBarText.SetText(s"\(label): \(clampedPct)% (\(mins):\(secStr))");
    this.m_edgerunnersDavidBarText.SetTintColor(fillColor);
  }
  if IsDefined(this.m_edgerunnersDavidBarRow) {
    this.m_edgerunnersDavidBarRow.SetVisible(true);
  }
}

@wrapMethod(QuestTrackerObjectiveLogicController)
public func SetData(const objectiveTitle: script_ref<String>, isTracked: Bool, isOptional: Bool, currentCounter: Int32, totalCounter: Int32, objectiveEntry: wref<JournalQuestObjective>, isQuestType: Bool) -> Void {
  wrappedMethod(objectiveTitle, isTracked, isOptional, currentCounter, totalCounter, objectiveEntry, isQuestType);
  let showBar: Bool = false;
  let barLabel: String = "";
  let hpPct: Int32 = 0;
  let secsLeft: Int32 = 0;
  if IsDefined(objectiveEntry) {
    let objId: String = objectiveEntry.GetId();
    if Equals(objId, "04_corpo_plaza") {
      let gi: GameInstance = GetGameInstance();
      let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
      let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
      if IsDefined(qs)
        && qs.GetFact(EdgerunnersFacts.DavidCountdownActive()) == 1
        && qs.GetFact(EdgerunnersFacts.DavidDead()) == 0
        && (!IsDefined(encSys) || !encSys.IsCorpoPlazaActive()) {
        showBar = true;
        barLabel = "David";
        hpPct = qs.GetFact(EdgerunnersFacts.DavidStartingHpPct());
        secsLeft = qs.GetFact(EdgerunnersFacts.DavidSecondsLeft());
      }
    } else if Equals(objId, "03b_save_kiwi") {
      let gi: GameInstance = GetGameInstance();
      let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
      let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
      if IsDefined(qs)
        && qs.GetFact(EdgerunnersFacts.KiwiCountdownActive()) == 1
        && qs.GetFact(EdgerunnersFacts.KiwiDead()) == 0
        && qs.GetFact(EdgerunnersFacts.KiwiSaved()) == 0
        && (!IsDefined(encSys) || !encSys.IsGasStationAmbushRunning()) {
        showBar = true;
        barLabel = "Kiwi";
        hpPct = qs.GetFact(EdgerunnersFacts.KiwiStartingHpPct());
        secsLeft = qs.GetFact(EdgerunnersFacts.KiwiSecondsLeft());
      }
    }
  }
  this.UpdateEdgerunnersHealthBar(showBar, barLabel, hpPct, secsLeft);
}

@addField(QuestTrackerGameController)
private let m_edgerunnersObjectiveText: ref<inkText>;

@addField(QuestTrackerGameController)
private let m_edgerunnersTrackerListenerID: Uint32;

@addField(QuestTrackerGameController)
private let m_edgerunnersDavidTimerListenerID: Uint32;

@addField(QuestTrackerGameController)
private let m_edgerunnersKiwiTimerListenerID: Uint32;

@addMethod(QuestTrackerGameController)
public func OnEdgerunnersTrackerSeqChanged(value: Int32) -> Void {
  this.UpdateTrackerData();
}

@addMethod(QuestTrackerGameController)
public func OnEdgerunnersDavidTimerChanged(value: Int32) -> Void {
  if !IsDefined(this.m_player) {
    return;
  }
  let gi: GameInstance = this.m_player.GetGame();
  let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
  let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
  let showBar: Bool = IsDefined(qs)
    && qs.GetFact(EdgerunnersFacts.DavidCountdownActive()) == 1
    && qs.GetFact(EdgerunnersFacts.DavidDead()) == 0
    && (!IsDefined(encSys) || !encSys.IsCorpoPlazaActive());
  let hpPct: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.DavidStartingHpPct()) : 0;
  let secsLeft: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.DavidSecondsLeft()) : 0;

  let count: Int32 = inkCompoundRef.GetNumChildren(this.m_ObjectiveContainer);
  let i: Int32 = 0;
  while i < count {
    let w: wref<inkWidget> = inkCompoundRef.GetWidgetByIndex(this.m_ObjectiveContainer, i);
    if IsDefined(w) {
      let ctrl: wref<QuestTrackerObjectiveLogicController> = w.GetController() as QuestTrackerObjectiveLogicController;
      if IsDefined(ctrl) {
        let entry: wref<JournalQuestObjective> = ctrl.GetObjectiveEntry();
        if IsDefined(entry) && Equals(entry.GetId(), "04_corpo_plaza") {
          ctrl.UpdateEdgerunnersHealthBar(showBar, "David", hpPct, secsLeft);
        }
      }
    }
    i += 1;
  }
}

@addMethod(QuestTrackerGameController)
public func OnEdgerunnersKiwiTimerChanged(value: Int32) -> Void {
  if !IsDefined(this.m_player) {
    return;
  }
  let gi: GameInstance = this.m_player.GetGame();
  let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
  let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
  let showBar: Bool = IsDefined(qs)
    && qs.GetFact(EdgerunnersFacts.KiwiCountdownActive()) == 1
    && qs.GetFact(EdgerunnersFacts.KiwiDead()) == 0
    && qs.GetFact(EdgerunnersFacts.KiwiSaved()) == 0
    && (!IsDefined(encSys) || !encSys.IsGasStationAmbushRunning());
  let hpPct: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.KiwiStartingHpPct()) : 0;
  let secsLeft: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.KiwiSecondsLeft()) : 0;

  let count: Int32 = inkCompoundRef.GetNumChildren(this.m_ObjectiveContainer);
  let i: Int32 = 0;
  while i < count {
    let w: wref<inkWidget> = inkCompoundRef.GetWidgetByIndex(this.m_ObjectiveContainer, i);
    if IsDefined(w) {
      let ctrl: wref<QuestTrackerObjectiveLogicController> = w.GetController() as QuestTrackerObjectiveLogicController;
      if IsDefined(ctrl) {
        let entry: wref<JournalQuestObjective> = ctrl.GetObjectiveEntry();
        if IsDefined(entry) && Equals(entry.GetId(), "03b_save_kiwi") {
          ctrl.UpdateEdgerunnersHealthBar(showBar, "Kiwi", hpPct, secsLeft);
        }
      }
    }
    i += 1;
  }
}

@addMethod(QuestTrackerGameController)
private func IsEdgerunnersHudStageActive() -> Bool {
  if !IsDefined(this.m_player) {
    return false;
  }
  let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(this.m_player.GetGame());
  return IsDefined(encSys) && encSys.HasActiveHudTrackerStage();
}

@addMethod(QuestTrackerGameController)
private func ApplyEdgerunnersHudTracker() -> Bool {
  if !IsDefined(this.m_player) {
    return false;
  }
  let gi: GameInstance = this.m_player.GetGame();
  let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
  if !IsDefined(encSys) {
    return false;
  }

  let title: String = encSys.GetLiveTrackerTitle();
  if NotEquals(title, "") {
    let objText: String = encSys.GetLiveTrackerObjectiveText();
    inkCompoundRef.RemoveAllChildren(this.m_ObjectiveContainer);
    this.m_bufferedEntry = null;
    this.m_bufferedPhase = null;
    this.m_bufferedQuest = null;

    inkWidgetRef.SetVisible(this.m_questTrackerContainer, true);
    inkTextRef.SetText(this.m_QuestTitle, title);
    inkWidgetRef.SetState(this.m_QuestTitle, n"Quest");

    if !IsDefined(this.m_edgerunnersObjectiveText) {
      let host: ref<inkCompoundWidget> = inkWidgetRef.Get(this.m_questTrackerContainer) as inkCompoundWidget;
      if !IsDefined(host) {
        host = this.GetRootCompoundWidget();
      }
      if IsDefined(host) {
        let txt: ref<inkText> = new inkText();
        txt.SetName(n"EdgerunnersObjectiveText");
        txt.SetFontFamily("base\\gameplay\\gui\\fonts\\blender\\blender.inkfontfamily", n"Medium");
        txt.SetFontSize(34);
        txt.SetLetterCase(textLetterCase.OriginalCase);
        txt.SetFitToContent(true);
        txt.SetMargin(0.0, 6.0, 0.0, 0.0);
        let tint: HDRColor;
        tint.Red = 1.0; tint.Green = 0.85; tint.Blue = 0.30; tint.Alpha = 1.0;
        txt.SetTintColor(tint);
        txt.Reparent(host);
        this.m_edgerunnersObjectiveText = txt;
      }
    }

    if IsDefined(this.m_edgerunnersObjectiveText) {
      this.m_edgerunnersObjectiveText.SetText(objText);
      this.m_edgerunnersObjectiveText.SetVisible(NotEquals(objText, ""));
    }
    return true;
  }

  if IsDefined(this.m_edgerunnersObjectiveText) {
    this.m_edgerunnersObjectiveText.SetVisible(false);
  }

  // If Nocturne Op55N1 is disabled and still tracked, hide tracker container visually ONLY.
  // NEVER call m_journalManager.UntrackEntry()/TrackEntry()/ChangeEntryState() synchronously
  // inside QuestTrackerGameController callbacks (prevents native JournalManager mutex deadlock!).
  let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
  if IsDefined(qs) && qs.GetFact(EdgerunnersFacts.NocturneDisabled()) == 1 && IsDefined(this.m_journalManager) {
    let tracked: wref<JournalEntry> = this.m_journalManager.GetTrackedEntry();
    let cur: wref<JournalEntry> = tracked;
    let hops: Int32 = 0;
    while IsDefined(cur) && hops < 5 {
      let cid: String = cur.GetId();
      if Equals(cid, "02_sickness") || StrContains(cid, "q115") {
        inkCompoundRef.RemoveAllChildren(this.m_ObjectiveContainer);
        inkWidgetRef.SetVisible(this.m_questTrackerContainer, false);
        inkTextRef.SetText(this.m_QuestTitle, "");
        return true;
      }
      cur = this.m_journalManager.GetParentEntry(cur);
      hops += 1;
    }
  }

  return false;
}

@wrapMethod(QuestTrackerGameController)
protected cb func OnInitialize() -> Bool {
  let res: Bool = wrappedMethod();
  if IsDefined(this.m_player) {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.m_player.GetGame());
    if IsDefined(qs) {
      this.m_edgerunnersTrackerListenerID = qs.RegisterListener(EdgerunnersFacts.HudTrackerSeq(), this, n"OnEdgerunnersTrackerSeqChanged");
      this.m_edgerunnersDavidTimerListenerID = qs.RegisterListener(EdgerunnersFacts.DavidSecondsLeft(), this, n"OnEdgerunnersDavidTimerChanged");
      this.m_edgerunnersKiwiTimerListenerID = qs.RegisterListener(EdgerunnersFacts.KiwiSecondsLeft(), this, n"OnEdgerunnersKiwiTimerChanged");
    }
  }
  this.UpdateTrackerData();
  return res;
}

@wrapMethod(QuestTrackerGameController)
protected cb func OnUninitialize() -> Bool {
  if IsDefined(this.m_player) {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.m_player.GetGame());
    if IsDefined(qs) {
      if this.m_edgerunnersTrackerListenerID != 0u {
        qs.UnregisterListener(EdgerunnersFacts.HudTrackerSeq(), this.m_edgerunnersTrackerListenerID);
        this.m_edgerunnersTrackerListenerID = 0u;
      }
      if this.m_edgerunnersDavidTimerListenerID != 0u {
        qs.UnregisterListener(EdgerunnersFacts.DavidSecondsLeft(), this.m_edgerunnersDavidTimerListenerID);
        this.m_edgerunnersDavidTimerListenerID = 0u;
      }
      if this.m_edgerunnersKiwiTimerListenerID != 0u {
        qs.UnregisterListener(EdgerunnersFacts.KiwiSecondsLeft(), this.m_edgerunnersKiwiTimerListenerID);
        this.m_edgerunnersKiwiTimerListenerID = 0u;
      }
    }
  }
  return wrappedMethod();
}

@wrapMethod(QuestTrackerGameController)
private func UpdateTrackerData() -> Void {
  if this.ApplyEdgerunnersHudTracker() {
    return;
  }
  wrappedMethod();
}

@wrapMethod(QuestTrackerGameController)
protected cb func OnStateChanges(hash: Uint32, className: CName, notifyOption: JournalNotifyOption, changeType: JournalChangeType) -> Bool {
  if this.IsEdgerunnersHudStageActive() {
    this.UpdateTrackerData();
    return true;
  }
  return wrappedMethod(hash, className, notifyOption, changeType);
}

@wrapMethod(QuestTrackerGameController)
protected cb func OnTrackedEntryChanges(hash: Uint32, className: CName, notifyOption: JournalNotifyOption, changeType: JournalChangeType) -> Bool {
  if this.IsEdgerunnersHudStageActive() {
    this.UpdateTrackerData();
    return true;
  }
  return wrappedMethod(hash, className, notifyOption, changeType);
}

// =============================================================================
// Bulletproof Native DialogChoiceHubs Injection (InteractionUIBase / dialogWidgetGameController)
// Prevents C++ DialogVisualizerLogic (0x01CCE8D0) from wiping active custom dialog hubs
// to empty/-1 while always deferring 100% to any real vanilla .scene dialog or chair prompt.
// =============================================================================

@wrapMethod(InteractionUIBase)
protected cb func OnDialogsData(value: Variant) -> Bool {
  let playerObj: ref<GameObject> = this.GetPlayerControlledObject();
  if IsDefined(playerObj) {
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(playerObj.GetGame());
    if IsDefined(encSys) && encSys.HasActiveCustomDialogHub() {
      let incoming: DialogChoiceHubs = FromVariant<DialogChoiceHubs>(value);
      if ArraySize(incoming.choiceHubs) == 0 {
        let customHubs: DialogChoiceHubs = encSys.GetActiveCustomDialogHubs();
        value = ToVariant(customHubs);
      }
    }
  }
  return wrappedMethod(value);
}

@wrapMethod(dialogWidgetGameController)
protected cb func OnDialogsActivateHub(activeHubId: Int32) -> Bool {
  if activeHubId <= 0 {
    let playerObj: ref<GameObject> = this.GetPlayerControlledObject();
    if IsDefined(playerObj) {
      let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(playerObj.GetGame());
      if IsDefined(encSys) && encSys.HasActiveCustomDialogHub() {
        let customId: Int32 = encSys.GetActiveDialogHubID();
        let hubCount: Int32 = ArraySize(this.m_data.choiceHubs);
        if hubCount == 0 || (hubCount == 1 && this.m_data.choiceHubs[0].id == customId) {
          activeHubId = customId;
        }
      }
    }
  }
  return wrappedMethod(activeHubId);
}

@wrapMethod(dialogWidgetGameController)
protected cb func OnDialogsSelectIndex(index: Int32) -> Bool {
  if index < 0 {
    let playerObj: ref<GameObject> = this.GetPlayerControlledObject();
    if IsDefined(playerObj) {
      let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(playerObj.GetGame());
      if IsDefined(encSys) && encSys.HasActiveCustomDialogHub() {
        let customId: Int32 = encSys.GetActiveDialogHubID();
        let hubCount: Int32 = ArraySize(this.m_data.choiceHubs);
        if hubCount == 0 || (hubCount == 1 && this.m_data.choiceHubs[0].id == customId) {
          index = encSys.GetActiveDialogSelectedIndex();
        }
      }
    }
  }
  return wrappedMethod(index);
}

@wrapMethod(MessengerDialogViewController)
private func ActivateReply(target: ref<ListItemController>) -> Void {
  let replyId: String = "";
  if IsDefined(target) {
    let data: ref<JournalEntryListItemData> = target.GetData() as JournalEntryListItemData;
    if IsDefined(data) && IsDefined(data.m_entry) {
      replyId = data.m_entry.GetId();
    }
  }
  wrappedMethod(target);
  if Equals(replyId, "reply_think") || Equals(replyId, "reply_no_choice") || Equals(replyId, "reply_block") {
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(GetGameInstance());
    if IsDefined(encSys) {
      encSys.OnFaradaySmsReplySelected(replyId);
    }
  } else if Equals(replyId, "reply_regina_rebecca_not_psycho") {
    let encSysR: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(GetGameInstance());
    if IsDefined(encSysR) {
      encSysR.OnReginaRebeccaSmsReplySelected();
    }
  }
}

@wrapMethod(LiftDevice)
protected cb func OnGoToFloor(evt: ref<GoToFloor>) -> Bool {
  let res: Bool = wrappedMethod(evt);
  let gi: GameInstance = this.GetGame();
  let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
  let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
  if IsDefined(qs)
    && IsDefined(encSys)
    && encSys.IsEmbersTrapActive(qs)
    && (this.IsPlayerInsideLift() || LiftDevice.IsPlayerInsideElevator(gi)) {
    let ps: ref<PlayerSystem> = GameInstance.GetPlayerSystem(gi);
    let player: ref<GameObject> = IsDefined(ps) ? ps.GetLocalPlayerControlledGameObject() : null;
    if IsDefined(player) && Vector4.Distance2D(player.GetWorldPosition(), EdgerunnersConfig.EmbersElevatorCenterPosition()) <= 3.0 {
      encSys.TriggerEmbersElevatorTrap();
    }
  }
  return res;
}
