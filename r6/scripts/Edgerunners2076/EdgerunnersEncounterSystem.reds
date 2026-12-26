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

public class EdgerunnersWave2VoiceDelayCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersEncounterSystem>;
  private let m_kind: Int32;

  public static func Create(system: ref<EdgerunnersEncounterSystem>, kind: Int32) -> ref<EdgerunnersWave2VoiceDelayCallback> {
    let cb: ref<EdgerunnersWave2VoiceDelayCallback> = new EdgerunnersWave2VoiceDelayCallback();
    cb.m_system = system;
    cb.m_kind = kind;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnWave2VoiceDelayTick(this.m_kind);
    }
  }
}

public class EdgerunnersPostTestKiwiDelayCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersEncounterSystem>;

  public static func Create(system: ref<EdgerunnersEncounterSystem>) -> ref<EdgerunnersPostTestKiwiDelayCallback> {
    let cb: ref<EdgerunnersPostTestKiwiDelayCallback> = new EdgerunnersPostTestKiwiDelayCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnPostTestPanamToKiwiDelayFired();
    }
  }
}

public class EdgerunnersFaradayFlightTickCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersEncounterSystem>;

  public static func Create(system: ref<EdgerunnersEncounterSystem>) -> ref<EdgerunnersFaradayFlightTickCallback> {
    let cb: ref<EdgerunnersFaradayFlightTickCallback> = new EdgerunnersFaradayFlightTickCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnFaradayFlightTick();
    }
  }
}

public class EdgerunnersFaradaySettleCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersEncounterSystem>;

  public static func Create(system: ref<EdgerunnersEncounterSystem>) -> ref<EdgerunnersFaradaySettleCallback> {
    let cb: ref<EdgerunnersFaradaySettleCallback> = new EdgerunnersFaradaySettleCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnFaradaySettleTick();
    }
  }
}

public class EdgerunnersTraumaAvWreckDespawnCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersEncounterSystem>;

  public static func Create(system: ref<EdgerunnersEncounterSystem>) -> ref<EdgerunnersTraumaAvWreckDespawnCallback> {
    let cb: ref<EdgerunnersTraumaAvWreckDespawnCallback> = new EdgerunnersTraumaAvWreckDespawnCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnTraumaAvWreckDespawnTick();
    }
  }
}

public class EdgerunnersRebeccaMotelShootCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersEncounterSystem>;

  public static func Create(system: ref<EdgerunnersEncounterSystem>) -> ref<EdgerunnersRebeccaMotelShootCallback> {
    let cb: ref<EdgerunnersRebeccaMotelShootCallback> = new EdgerunnersRebeccaMotelShootCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnRebeccaMotelShootTick();
    }
  }
}

public class EdgerunnersRebeccaMotelReplyCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersEncounterSystem>;

  public static func Create(system: ref<EdgerunnersEncounterSystem>) -> ref<EdgerunnersRebeccaMotelReplyCallback> {
    let cb: ref<EdgerunnersRebeccaMotelReplyCallback> = new EdgerunnersRebeccaMotelReplyCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnRebeccaMotelReplyTick();
    }
  }
}

public class EdgerunnersLucyMotelReplyCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersEncounterSystem>;

  public static func Create(system: ref<EdgerunnersEncounterSystem>) -> ref<EdgerunnersLucyMotelReplyCallback> {
    let cb: ref<EdgerunnersLucyMotelReplyCallback> = new EdgerunnersLucyMotelReplyCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnLucyMotelReplyTick();
    }
  }
}

public class EdgerunnersKiwiBalconyTrapCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersEncounterSystem>;
  private let m_step: Int32;

  public static func Create(system: ref<EdgerunnersEncounterSystem>, step: Int32) -> ref<EdgerunnersKiwiBalconyTrapCallback> {
    let cb: ref<EdgerunnersKiwiBalconyTrapCallback> = new EdgerunnersKiwiBalconyTrapCallback();
    cb.m_system = system;
    cb.m_step = step;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnKiwiBalconyTrapStep(this.m_step);
    }
  }
}

public class EdgerunnersOzobAptSandwichCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersEncounterSystem>;

  public static func Create(system: ref<EdgerunnersEncounterSystem>) -> ref<EdgerunnersOzobAptSandwichCallback> {
    let cb: ref<EdgerunnersOzobAptSandwichCallback> = new EdgerunnersOzobAptSandwichCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnOzobAptSandwichAttachTick();
    }
  }
}

public class EdgerunnersOzobMotelEatSetupCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersEncounterSystem>;

  public static func Create(system: ref<EdgerunnersEncounterSystem>) -> ref<EdgerunnersOzobMotelEatSetupCallback> {
    let cb: ref<EdgerunnersOzobMotelEatSetupCallback> = new EdgerunnersOzobMotelEatSetupCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnOzobMotelEatSetupTick();
    }
  }
}

public class EdgerunnersSteveStairsSetupCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersEncounterSystem>;

  public static func Create(system: ref<EdgerunnersEncounterSystem>) -> ref<EdgerunnersSteveStairsSetupCallback> {
    let cb: ref<EdgerunnersSteveStairsSetupCallback> = new EdgerunnersSteveStairsSetupCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnSteveStairsSetupTick();
    }
  }
}

public class EdgerunnersSunsetMotelWave1DelayCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersEncounterSystem>;

  public static func Create(system: ref<EdgerunnersEncounterSystem>) -> ref<EdgerunnersSunsetMotelWave1DelayCallback> {
    let cb: ref<EdgerunnersSunsetMotelWave1DelayCallback> = new EdgerunnersSunsetMotelWave1DelayCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnSunsetMotelWave1DelayFired();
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
  private let m_bouncedJournalPinHashes: array<Uint32>;
  private let m_lastDavidBarVisible: Bool;
  private let m_lastKiwiBarVisible: Bool;
  private let m_lastDavidBarText: String;
  private let m_lastKiwiBarText: String;
  private let m_lastFaradayBarVisible: Bool;
  private let m_lastFaradayBarText: String;

  // Corpo Plaza Faraday + Trauma Team AV Extraction (transient only; zero persistent let).
  // States: 0=Idle, 1=Descending, 2=LandedPerimeter, 3=MedicPickup, 4=LiftoffEscape, 5=AbortedEmptyLiftoff, 6=StrandedOnFoot
  private let m_faradayEvacState: Int32;
  private let m_faradayRequestID: Uint32;
  private let m_faradayPuppet: wref<NPCPuppet>;
  private let m_faradayID: EntityID;
  private let m_faradayBoarded: Bool;
  private let m_faradayLimpDispatched: Bool;
  private let m_faradayLastPos: Vector4;
  private let m_faradayLastHpPct: Float;
  private let m_faradayFlightNoAvTicks: Int32;
  private let m_faradaySuppressFootBanner: Bool;
  private let m_traumaMedicReqID: Uint32;
  private let m_traumaMedicPuppet: wref<NPCPuppet>;
  private let m_traumaAvRequestID: Uint32;
  private let m_traumaAvFallbackTried: Bool;
  private let m_attachedTraumaAv: wref<VehicleObject>;
  private let m_h10OmegaBottleObj: wref<GameObject>;
  private let m_h10PseudoBottleObj: wref<GameObject>;
  private let m_questTrackerCtrl: wref<QuestTrackerGameController>;
  private let m_traumaAv: wref<VehicleObject>;
  private let m_traumaAvID: EntityID;
  private let m_traumaAvHp: Float;
  private let m_traumaAvDestroyed: Bool;
  private let m_traumaAvBrakeStalls: Int32;
  private let m_traumaAvBrakePauseUntil: Float;
  private let m_traumaEscortReqIDs: array<Uint32>;
  private let m_traumaEscortPuppets: array<wref<NPCPuppet>>;
  private let m_traumaEscortIDs: array<EntityID>;
  private let m_traumaEscortSpawned: Bool;
  private let m_traumaMedicPickupSent: Bool;
  private let m_traumaAvFlightStartPos: Vector4;
  private let m_traumaAvFlightEndPos: Vector4;
  private let m_traumaAvFlightStartTime: Float;
  private let m_traumaAvFlightDuration: Float;
  private let m_traumaAvYaw: Float;
  private let m_traumaAvAbortedLiftoffAt: Float;
  private let m_faradayFlightDelayID: DelayID;
  private let m_faradaySettleDelayID: DelayID;
  private let m_traumaAvWreckDelayID: DelayID;
  private let m_hasFaradayLiveMappin: Bool;
  private let m_faradayLiveMappinID: NewMappinID;
  private let m_faradayLiveMappinOnAv: Bool;
  private let m_afterlifeKiwiSpawned: Bool;
  private let m_hasAfterlifeKiwiMappin: Bool;
  private let m_afterlifeKiwiMappinID: NewMappinID;
  private let m_afterlifeKiwiPromptIs15Int: Bool;
  private let m_kiwiPreShardLineShown: Bool;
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
  private let m_corpoPlazaMissingBossTicks: Int32;
  private let m_corpoPlazaBossRespawnAttempts: Int32;
  private let m_corpoPlazaCenter: Vector4;
  private let m_corpoPlazaNextTrafficSweepTime: Float;
  private let m_corpoPlazaTrafficSweeps: Int32;
  private let m_corpoPlazaClearedVehicles: Int32;
  private let m_corpoPlazaClearedPeds: Int32;
  private let m_corpoPlazaPanickedPeds: Int32;
  private let m_engageRefreshTicks: Int32;
  private let m_overridePlayerMods: array<ref<gameStatModifierData>>;
  private let m_overrideDavidMods: array<ref<gameStatModifierData>>;
  private let m_overrideDavidEntityID: EntityID;
  private let m_overrideBuffActive: Bool;
  private let m_davidStabilizeAttempted: Bool;
  private let m_davidCybskelStruggleStage: Int32;
  private let m_davidCybskelNextStageTime: Float;
  private let m_davidCybskelLastHpPct: Float;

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

  // Pre-Afterlife Japantown Lucy Fake Cyberpsycho Sighting state (transient only).
  private let m_hasLucyApartmentMappin: Bool;
  private let m_lucyApartmentMappinID: NewMappinID;
  private let m_lucyApartmentSpawned: Bool;
  private let m_lucyApartmentCombatPresetSet: Bool;
  private let m_lucyApartmentHitByPlayer: Bool;
  private let m_lucyApartmentHostile: Bool;
  private let m_lucyApartmentWalkingAway: Bool;
  private let m_lucyApartmentHangAroundElapsed: Float;
  private let m_lucyApartmentMissingTicks: Int32;
  private let m_lucyApartmentRespawnAttempts: Int32;
  private let m_lucyApartmentCombatRefreshTicks: Int32;
  private let m_lucyApartmentHostileRefreshTicks: Int32;
  private let m_lucyApartmentNextHackNetWatchTime: Float;
  private let m_pendingLucyCorpseRequests: array<ref<EdgerunnersPendingWaveSpawn>>;
  private let m_lucyCorpses: array<EntityID>;
  private let m_pendingLucyNetWatchRequests: array<ref<EdgerunnersPendingWaveSpawn>>;
  private let m_lucyNetWatch: array<ref<EdgerunnersWaveEnemy>>;

  // Outdoor prologue terrain-streaming settle counters (2 consecutive 0.5s ticks = 1.0s settle).
  private let m_maineStreamSettleTicks: Int32;
  private let m_lucyStreamSettleTicks: Int32;
  private let m_rebeccaStreamSettleTicks: Int32;
  private let m_constructionStreamSettleTicks: Int32;
  private let m_maineCorpseBatchIndex: Int32;
  private let m_maineSettleStallTicks: Int32;
  private let m_lucySettleStallTicks: Int32;
  private let m_lucySkipDiagLogged: Bool;
  private let m_reginaOpeningSmsCooldownTicks: Int32;

  // Pre-Afterlife All Foods Rebecca Fake Cyberpsycho Sighting state (transient only).
  private let m_hasRebeccaAllFoodsMappin: Bool;
  private let m_rebeccaAllFoodsMappinID: NewMappinID;
  private let m_rebeccaAllFoodsSpawned: Bool;
  private let m_rebeccaAllFoodsCombatPresetSet: Bool;
  private let m_allFoodsRebeccaHitByPlayer: Bool;
  private let m_allFoodsRebeccaHostile: Bool;
  private let m_allFoodsRebeccaKillHandled: Bool;
  private let m_rebeccaAllFoodsWalkingAway: Bool;
  private let m_rebeccaMotelShootActive: Bool;
  private let m_rebeccaMotelReplyDelayID: DelayID;
  private let m_rebeccaMotelShootDelayID: DelayID;
  private let m_kiwiBalconyTrapPhase: Int32;
  private let m_kiwiBalconyTrapDelayID: DelayID;
  private let m_lucyMotelTrapActive: Bool;
  private let m_lucyMotelReplyDelayID: DelayID;
  private let m_kiwiBalconyLastPity: Bool;
  private let m_ozobMotelSandwichDropped: Bool;
  private let m_ozobAptSandwichArmed: Bool;
  private let m_ozobAptSandwichAttached: Bool;
  private let m_ozobAptSandwichAttachRetries: Int32;
  private let m_ozobAptSandwichDropped: Bool;
  private let m_lastOzobSandwichDropZ: Float;
  private let m_lastOzobSandwichDropID: EntityID;
  private let m_lastOzobSandwichDropPos: Vector4;
  private let m_steveStairsSpawned: Bool;
  private let m_lastSteveWorkspotNodeRef: String;
  private let m_steveStairsSetupRetries: Int32;
  private let m_h10BoxingBotNextSpawnSimTime: Float;
  private let m_h10BoxingBotPendingDespawnID: EntityID;
  private let m_h10BoxingBotDespawnSimTime: Float;
  private let m_rebeccaAllFoodsHangAroundElapsed: Float;
  private let m_rebeccaAllFoodsMissingTicks: Int32;
  private let m_rebeccaAllFoodsRespawnAttempts: Int32;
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

  // V's Apartment safe-zone bypass & 30% / 30s 4-MaxTac raid state (transient only; zero persistent fields).
  private let m_inApartment: Bool;
  private let m_currentApartmentIdx: Int32;
  private let m_aptRaidPending: Bool;
  private let m_aptRaidApartmentIdx: Int32;
  private let m_aptRaidTriggerTime: Float;
  private let m_aptRaidActive: Bool;
  private let m_aptRaidCombatRefreshTicks: Int32;
  private let m_pendingAptRaidRequests: array<ref<EdgerunnersPendingWaveSpawn>>;
  private let m_aptRaidMaxTac: array<ref<EdgerunnersWaveEnemy>>;

  // Vendor shop safe-zone bypass state (transient only; zero persistent fields).
  private let m_inVendorShop: Bool;
  private let m_hasLastVendorShopPos: Bool;
  private let m_lastVendorShopPos: Vector4;

  // Mikoshi custom music playback state (transient only; zero persistent fields).
  private let m_mikoshiMusicPlaying: Bool;
  private let m_mikoshiMusicDevOverride: Bool;
  private let m_mikoshiMusicStartSimTime: Float;
  private let m_mikoshiMusicSuppressTicks: Int32;

  // Mikoshi entrance 8-elite Arasaka guard ambush & repeat Data-Heist Raid state (transient only).
  private let m_pendingMikoshiGuardRequests: array<ref<EdgerunnersPendingWaveSpawn>>;
  private let m_mikoshiGuards: array<ref<EdgerunnersWaveEnemy>>;
  private let m_mikoshiGuardsSpawnedThisVisit: Bool;
  private let m_mikoshiGuardsAggroed: Bool;
  private let m_mikoshiGuardCombatRefreshTicks: Int32;
  private let m_mikoshiRaidWaveIndex: Int32;
  private let m_mikoshiRaidNestWaveSpawned: Bool;
  private let m_mikoshiRaidLobbyWaveSpawned: Bool;
  private let m_mikoshiDoorReentryLocked: Bool;
  private let m_firstEscapePhaseListenerID: Uint32;
  private let m_firstEscapeSettleStartSimTime: Float;
  private let m_firstEscapeNestWaveSpawned: Bool;
  private let m_firstEscapeLobbyWaveSpawned: Bool;
  private let m_mikoshiObjectiveMappinID: NewMappinID;
  private let m_hasMikoshiObjectiveMappin: Bool;
  private let m_mikoshiObjectiveMappinMode: Int32;
  private let m_mikoshiDoorPinID: NewMappinID;
  private let m_hasMikoshiDoorPin: Bool;
  private let m_mikoshiVanPinID: NewMappinID;
  private let m_hasMikoshiVanPin: Bool;
  private let m_mikoshiVanRequestID: Uint32;
  private let m_mikoshiVan: wref<VehicleObject>;
  private let m_mikoshiVanID: EntityID;
  private let m_mikoshiVanEscapePending: Bool;
  private let m_mikoshiVanIsFirstRun: Bool;
  private let m_mikoshiVanMounted: Bool;
  private let m_mikoshiVanWaitStartSimTime: Float;
  private let m_mikoshiVanMountedStartSimTime: Float;
  private let m_ozobAptRaidPromoted: Bool;
  private let m_ozobAptRaidTriggeredThisVisit: Bool;
  private let m_aptRaidIsOzobTriggered: Bool;
  private let m_partnerRaidRolledThisVisit: Bool;
  private let m_repeatRaidOp55n1SettlePending: Bool;
  private let m_maineSkipDiagLogged: Bool;
  private let m_h10BoxingBotRequestID: Uint32;
  private let m_h10BoxingBot: wref<NPCPuppet>;
  private let m_h10BoxingBotID: EntityID;
  private let m_h10BoxingPadPos: Vector4;
  private let m_h10BoxingPadYaw: Float;
  private let m_h10BoxingSparActive: Bool;
  private let m_h10BoxingMatchEndSimTime: Float;
  private let m_h10DeskPillsLastUseSimTime: Float;
  private let m_lastJohnnyQuestSweepSimTime: Float;
  private let m_lastApartmentTier1PushSimTime: Float;

  // Infinite Reaper replay launch debounce (transient only).
  private let m_lastReaperLaunchSimTime: Float;

  // Corpo Plaza 4-Elite Ninja swap (when Smasher already defeated; transient only).
  private let m_corpoPlazaUsesNinjas: Bool;
  private let m_pendingCorpoNinjaRequests: array<ref<EdgerunnersPendingWaveSpawn>>;
  private let m_corpoPlazaNinjas: array<ref<EdgerunnersWaveEnemy>>;
  private let m_corpoPlazaNinjasSpawnedCount: Int32;

  // Watson / Little China 6-Scav ambush after 9 INT Kiwi shard inspection (transient only).
  private let m_scavAmbushSpawned: Bool;
  private let m_scavAmbushActive: Bool;
  private let m_scavAmbushSpawnedCount: Int32;
  private let m_pendingScavRequests: array<ref<EdgerunnersPendingWaveSpawn>>;
  private let m_scavAmbushEnemies: array<ref<EdgerunnersWaveEnemy>>;
  private let m_scavCombatRefreshTicks: Int32;

  // Post-test 1-game-day delay + 10s Panam-to-Kiwi separation (transient only).
  private let m_postTestKiwiDelayID: DelayID;

  // Sunset Motel Ozob massive sandwich rig & 5.0s Wave 1 delay (transient only).
  private let m_motelHangoutSpawned: Bool;
  private let m_motelSandwichDropped: Bool;
  private let m_motelWave1Pending: Bool;
  private let m_motelWave1DelayID: DelayID;

  // Corpo Plaza Falco + Lucy 4-Seat Getaway SUV extraction, ambient car hijack & Sunset Motel transit (transient only).
  // 0=Idle, 1=Spawning, 2=Parked, 3=Boarding, 4=DrivingToMotel, 5=JoggingToMotel, 6=ArrivedWalkToPanam
  private let m_getawaySuvState: Int32;
  private let m_getawaySuvRequestID: Uint32;
  private let m_getawaySuv: wref<VehicleObject>;
  private let m_getawaySuvID: EntityID;
  private let m_getawayFalco: wref<NPCPuppet>;
  private let m_getawayFalcoID: EntityID;
  private let m_getawayLucy: wref<NPCPuppet>;
  private let m_getawayLucyID: EntityID;
  private let m_getawayIsHijackedCar: Bool;
  private let m_getawayHijackAttempted: Bool;
  private let m_getawayWaypointIdx: Int32;
  private let m_getawayBoardingStartTime: Float;
  private let m_getawayDriveStartTime: Float;
  private let m_getawayArrivedStartTime: Float;
  private let m_getawayPanicFallbackSent: Bool;
  private let m_getawayHardMountDone: Bool;
  private let m_getawayHardUnmountDone: Bool;
  private let m_getawayWalkDispatched: Bool;
  private let m_getawayStallTicks: Int32;
  private let m_getawayStallCount: Int32;
  private let m_getawaySeatsReleased: Bool;
  private let m_getawayPssArmedByMod: Bool;
  private let m_getawayJogDispatched: Bool;

  // Post-Corpo-Plaza Sunset Motel Crew Reunion Hangout (transient only).
  private let m_reunionSpawned: Bool;
  private let m_reunionHealTicks: Int32;
  private let m_reunionHealAttempts: Int32;
  private let m_reunionSuvRequestID: Uint32;
  private let m_reunionSuv: wref<VehicleObject>;
  private let m_reunionSuvID: EntityID;
  private let m_devForceLucyHoodie: Bool;

  // Ozob Romance Partner (5-apartment interactive hangout; transient UI/pin state only).
  private let m_ozobHangoutMappinID: NewMappinID;
  private let m_hasOzobHangoutMappin: Bool;
  private let m_ozobChatIdx: Int32;
  private let m_ozobFlirtIdx: Int32;
  private let m_ozobCuddleIdx: Int32;
  private let m_ozobSpawnSimTime: Float;

  // Wave-2 Voice Expansion (transient latches, timestamps & tracked DelayIDs only — zero persistent fields).
  private let m_mikoshiAltVoListenerID: Uint32;
  private let m_kiwiInspectReplyDelayID: DelayID;
  private let m_motelPanamGreetDelayID: DelayID;
  private let m_getawayLucyVoDelayID: DelayID;
  private let m_getawayFalcoVoDelayID: DelayID;
  private let m_reunionFalcoVoDelayID: DelayID;
  private let m_embersTraceStartDelayID: DelayID;
  private let m_davidCybskelLastVoTime: Float;
  private let m_corpoVictoryVoPlayed: Bool;
  private let m_corpoVictoryVoTime: Float;
  private let m_getawayLucyVoPlayed: Bool;
  private let m_getawayLucyVoTime: Float;
  private let m_getawaySuvVoPlayed: Bool;
  private let m_gasKiwiOfferVoPlayed: Bool;
  private let m_constructionFallbackVoPlayed: Bool;
  private let m_rebeccaWalkAwayVoPlayed: Bool;
  private let m_revengeDavidVoPlayed: Bool;
  private let m_revengeDavidVoTime: Float;
  private let m_revengeLucyVoPlayed: Bool;
  private let m_maineArrivalVoPlayed: Bool;
  private let m_maineArrivalVoTime: Float;
  private let m_maineSurgeVoPlayed: Bool;
  private let m_motelPanamGreetVoPlayed: Bool;
  private let m_faradayEvacVoPlayed: Bool;
  private let m_faradayAvUnderFireVoPlayed: Bool;
  private let m_reunionDavidGreetPlayed: Bool;
  private let m_reunionFalcoGreetPlayed: Bool;
  private let m_ozobAptBreachVoPlayed: Bool;
  private let m_steveGreetingPlayed: Bool;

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
    this.m_questTrackerCtrl = null;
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
    ArrayClear(this.m_bouncedJournalPinHashes);
    this.m_lastDavidBarVisible = false;
    this.m_lastKiwiBarVisible = false;
    this.m_lastDavidBarText = "";
    this.m_lastKiwiBarText = "";
    this.m_lastFaradayBarVisible = false;
    this.m_lastFaradayBarText = "";
    this.m_attachedTraumaAv = null;
    this.m_h10OmegaBottleObj = null;
    this.m_h10PseudoBottleObj = null;
    this.ClearFaradayEvacTrackingOnly();
    this.m_afterlifeKiwiSpawned = false;
    this.m_hasAfterlifeKiwiMappin = false;
    this.m_afterlifeKiwiPromptIs15Int = false;
    this.m_kiwiPreShardLineShown = false;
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
    this.m_corpoPlazaMissingBossTicks = 0;
    this.m_corpoPlazaBossRespawnAttempts = 0;
    this.m_reunionHealTicks = 0;
    this.m_reunionHealAttempts = 0;
    this.m_corpoPlazaNextTrafficSweepTime = 0.0;
    this.m_corpoPlazaTrafficSweeps = 0;
    this.m_corpoPlazaClearedVehicles = 0;
    this.m_corpoPlazaClearedPeds = 0;
    this.m_corpoPlazaPanickedPeds = 0;
    this.m_engageRefreshTicks = 0;
    this.m_overrideBuffActive = false;
    this.m_davidStabilizeAttempted = false;
    this.m_davidCybskelStruggleStage = 0;
    this.m_davidCybskelNextStageTime = 0.0;
    this.m_davidCybskelLastHpPct = 100.0;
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
    this.m_hasLucyApartmentMappin = false;
    this.m_lucyApartmentSpawned = false;
    this.m_lucyApartmentCombatPresetSet = false;
    this.m_lucyApartmentHitByPlayer = false;
    this.m_lucyApartmentHostile = false;
    this.m_lucyApartmentWalkingAway = false;
    this.m_lucyApartmentHangAroundElapsed = 0.0;
    this.m_lucyApartmentMissingTicks = 0;
    this.m_lucyApartmentCombatRefreshTicks = 0;
    this.m_lucyApartmentHostileRefreshTicks = 0;
    this.m_lucyApartmentNextHackNetWatchTime = 0.0;
    ArrayClear(this.m_pendingLucyCorpseRequests);
    ArrayClear(this.m_lucyCorpses);
    ArrayClear(this.m_pendingLucyNetWatchRequests);
    ArrayClear(this.m_lucyNetWatch);
    this.m_maineStreamSettleTicks = 0;
    this.m_lucyStreamSettleTicks = 0;
    this.m_rebeccaStreamSettleTicks = 0;
    this.m_constructionStreamSettleTicks = 0;
    this.m_maineCorpseBatchIndex = 0;
    this.m_maineSettleStallTicks = 0;
    this.m_lucySettleStallTicks = 0;
    this.m_reginaOpeningSmsCooldownTicks = 0;
    this.m_hasRebeccaAllFoodsMappin = false;
    this.m_rebeccaAllFoodsSpawned = false;
    this.m_rebeccaAllFoodsCombatPresetSet = false;
    this.m_allFoodsRebeccaHitByPlayer = false;
    this.m_allFoodsRebeccaHostile = false;
    this.m_allFoodsRebeccaKillHandled = false;
    this.m_rebeccaAllFoodsWalkingAway = false;
    this.m_rebeccaMotelShootActive = false;
    this.m_rebeccaMotelReplyDelayID = GetInvalidDelayID();
    this.m_rebeccaMotelShootDelayID = GetInvalidDelayID();
    this.m_kiwiBalconyTrapPhase = 0;
    this.m_kiwiBalconyTrapDelayID = GetInvalidDelayID();
    this.m_lucyMotelTrapActive = false;
    this.m_lucyMotelReplyDelayID = GetInvalidDelayID();
    this.m_kiwiBalconyLastPity = false;
    this.m_ozobMotelSandwichDropped = false;
    this.m_ozobAptSandwichArmed = false;
    this.m_ozobAptSandwichAttached = false;
    this.m_ozobAptSandwichAttachRetries = 0;
    this.m_ozobAptSandwichDropped = false;
    this.m_lastOzobSandwichDropZ = -99999.0;
    let emptyOzobDropID: EntityID;
    this.m_lastOzobSandwichDropID = emptyOzobDropID;
    this.m_steveStairsSpawned = false;
    this.m_lastSteveWorkspotNodeRef = "";
    this.m_steveStairsSetupRetries = 0;
    this.m_h10BoxingBotNextSpawnSimTime = 0.0;
    let emptyBoxDespawnID: EntityID;
    this.m_h10BoxingBotPendingDespawnID = emptyBoxDespawnID;
    this.m_h10BoxingBotDespawnSimTime = 0.0;
    this.m_rebeccaAllFoodsHangAroundElapsed = 0.0;
    this.m_rebeccaAllFoodsMissingTicks = 0;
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
    this.m_inApartment = false;
    this.m_currentApartmentIdx = -1;
    this.m_aptRaidPending = false;
    this.m_aptRaidApartmentIdx = -1;
    this.m_aptRaidTriggerTime = 0.0;
    this.m_aptRaidActive = false;
    this.m_aptRaidCombatRefreshTicks = 0;
    ArrayClear(this.m_pendingAptRaidRequests);
    ArrayClear(this.m_aptRaidMaxTac);
    this.m_inVendorShop = false;
    this.m_hasLastVendorShopPos = false;
    this.m_lastVendorShopPos = Vector4(0.0, 0.0, 0.0, 1.0);
    this.m_mikoshiMusicPlaying = false;
    this.m_mikoshiMusicDevOverride = false;
    this.m_mikoshiMusicStartSimTime = 0.0;
    this.m_mikoshiMusicSuppressTicks = 0;
    ArrayClear(this.m_pendingMikoshiGuardRequests);
    ArrayClear(this.m_mikoshiGuards);
    this.m_mikoshiGuardsSpawnedThisVisit = false;
    this.m_mikoshiGuardsAggroed = false;
    this.m_mikoshiGuardCombatRefreshTicks = 0;
    this.m_firstEscapePhaseListenerID = 0u;
    this.m_firstEscapeSettleStartSimTime = -1.0;
    this.m_firstEscapeNestWaveSpawned = false;
    this.m_firstEscapeLobbyWaveSpawned = false;
    this.m_hasMikoshiObjectiveMappin = false;
    this.m_mikoshiObjectiveMappinMode = 0;
    this.m_hasMikoshiDoorPin = false;
    this.m_hasMikoshiVanPin = false;
    this.m_mikoshiVanRequestID = 0u;
    this.m_mikoshiVan = null;
    this.m_mikoshiVanEscapePending = false;
    this.m_mikoshiVanIsFirstRun = false;
    this.m_mikoshiVanMounted = false;
    this.m_mikoshiVanWaitStartSimTime = 0.0;
    this.m_mikoshiVanMountedStartSimTime = 0.0;
    this.m_ozobAptRaidPromoted = false;
    this.m_ozobAptRaidTriggeredThisVisit = false;
    this.m_aptRaidIsOzobTriggered = false;
    this.m_partnerRaidRolledThisVisit = false;
    this.m_lucyApartmentRespawnAttempts = 0;
    this.m_rebeccaAllFoodsRespawnAttempts = 0;
    this.m_repeatRaidOp55n1SettlePending = false;
    this.m_maineSkipDiagLogged = false;
    this.m_h10BoxingBotRequestID = 0u;
    this.m_h10BoxingBot = null;
    this.m_h10BoxingPadYaw = 0.0;
    this.m_h10BoxingSparActive = false;
    this.m_h10BoxingMatchEndSimTime = -999.0;
    this.m_h10DeskPillsLastUseSimTime = -999.0;
    this.m_lastJohnnyQuestSweepSimTime = -999.0;
    this.m_lastApartmentTier1PushSimTime = -999.0;
    this.m_lastReaperLaunchSimTime = -999.0;
    this.m_corpoPlazaUsesNinjas = false;
    ArrayClear(this.m_pendingCorpoNinjaRequests);
    ArrayClear(this.m_corpoPlazaNinjas);
    this.m_corpoPlazaNinjasSpawnedCount = 0;
    this.m_scavAmbushSpawned = false;
    this.m_scavAmbushActive = false;
    this.m_scavAmbushSpawnedCount = 0;
    ArrayClear(this.m_pendingScavRequests);
    ArrayClear(this.m_scavAmbushEnemies);
    this.m_scavCombatRefreshTicks = 0;
    this.m_postTestKiwiDelayID = GetInvalidDelayID();
    this.m_motelHangoutSpawned = false;
    this.m_motelSandwichDropped = false;
    this.m_motelWave1Pending = false;
    this.m_motelWave1DelayID = GetInvalidDelayID();
    this.m_getawaySuvState = 0;
    this.m_getawaySuvRequestID = 0u;
    this.m_getawayIsHijackedCar = false;
    this.m_getawayHijackAttempted = false;
    this.m_getawayWaypointIdx = 0;
    this.m_getawayBoardingStartTime = 0.0;
    this.m_getawayDriveStartTime = 0.0;
    this.m_getawayArrivedStartTime = 0.0;
    this.m_getawayPanicFallbackSent = false;
    this.m_getawayHardMountDone = false;
    this.m_getawayHardUnmountDone = false;
    this.m_getawayWalkDispatched = false;
    this.m_getawayStallTicks = 0;
    this.m_getawayStallCount = 0;
    this.m_getawaySeatsReleased = false;
    this.m_getawayPssArmedByMod = false;
    this.m_getawayJogDispatched = false;
    this.m_reunionSpawned = false;
    this.m_reunionHealTicks = 0;
    this.m_reunionHealAttempts = 0;
    this.m_devForceLucyHoodie = false;
    this.m_ozobMotelSandwichDropped = false;
    this.m_reunionSuvRequestID = 0u;
    this.m_hasOzobHangoutMappin = false;
    this.m_ozobChatIdx = 0;
    this.m_ozobFlirtIdx = 0;
    this.m_ozobCuddleIdx = 0;
    this.m_ozobSpawnSimTime = -999.0;
    this.m_mikoshiAltVoListenerID = 0u;
    this.m_kiwiInspectReplyDelayID = GetInvalidDelayID();
    this.m_motelPanamGreetDelayID = GetInvalidDelayID();
    this.m_getawayLucyVoDelayID = GetInvalidDelayID();
    this.m_getawayFalcoVoDelayID = GetInvalidDelayID();
    this.m_reunionFalcoVoDelayID = GetInvalidDelayID();
    this.m_embersTraceStartDelayID = GetInvalidDelayID();
    this.ResetWave2VoiceLatches();

    let ps: ref<PlayerSystem> = GameInstance.GetPlayerSystem(this.GetGameInstance());
    if IsDefined(ps) {
      this.m_playerAttachedCallbackID = ps.RegisterPlayerPuppetAttachedCallback(this, n"OnPlayerPuppetAttached");
    }
    let qsAttach: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGameInstance());
    if IsDefined(qsAttach) {
      this.m_firstEscapePhaseListenerID = qsAttach.RegisterListener(EdgerunnersFacts.FirstEscapePhase(), this, n"OnFirstEscapePhaseFactChanged");
      this.m_mikoshiAltVoListenerID = qsAttach.RegisterListener(EdgerunnersFacts.MikoshiAltVo(), this, n"OnMikoshiAltVoFactChanged");
    }
  }

  private func ResetWave2VoiceLatches() -> Void {
    this.m_davidCybskelLastVoTime = -999.0;
    this.m_corpoVictoryVoPlayed = false;
    this.m_corpoVictoryVoTime = -999.0;
    this.m_getawayLucyVoPlayed = false;
    this.m_getawayLucyVoTime = -999.0;
    this.m_getawaySuvVoPlayed = false;
    this.m_gasKiwiOfferVoPlayed = false;
    this.m_constructionFallbackVoPlayed = false;
    this.m_rebeccaWalkAwayVoPlayed = false;
    this.m_revengeDavidVoPlayed = false;
    this.m_revengeDavidVoTime = -999.0;
    this.m_revengeLucyVoPlayed = false;
    this.m_maineArrivalVoPlayed = false;
    this.m_maineArrivalVoTime = -999.0;
    this.m_maineSurgeVoPlayed = false;
    this.m_motelPanamGreetVoPlayed = false;
    this.m_faradayEvacVoPlayed = false;
    this.m_faradayAvUnderFireVoPlayed = false;
    this.m_reunionDavidGreetPlayed = false;
    this.m_reunionFalcoGreetPlayed = false;
    this.m_ozobAptBreachVoPlayed = false;
    this.m_steveGreetingPlayed = false;
  }

  private func CancelWave2VoiceDelays() -> Void {
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
    if IsDefined(ds) {
      if this.m_kiwiInspectReplyDelayID != GetInvalidDelayID() { ds.CancelDelay(this.m_kiwiInspectReplyDelayID); }
      if this.m_motelPanamGreetDelayID != GetInvalidDelayID() { ds.CancelDelay(this.m_motelPanamGreetDelayID); }
      if this.m_getawayLucyVoDelayID != GetInvalidDelayID() { ds.CancelDelay(this.m_getawayLucyVoDelayID); }
      if this.m_getawayFalcoVoDelayID != GetInvalidDelayID() { ds.CancelDelay(this.m_getawayFalcoVoDelayID); }
      if this.m_reunionFalcoVoDelayID != GetInvalidDelayID() { ds.CancelDelay(this.m_reunionFalcoVoDelayID); }
      if this.m_embersTraceStartDelayID != GetInvalidDelayID() { ds.CancelDelay(this.m_embersTraceStartDelayID); }
    }
    this.m_kiwiInspectReplyDelayID = GetInvalidDelayID();
    this.m_motelPanamGreetDelayID = GetInvalidDelayID();
    this.m_getawayLucyVoDelayID = GetInvalidDelayID();
    this.m_getawayFalcoVoDelayID = GetInvalidDelayID();
    this.m_reunionFalcoVoDelayID = GetInvalidDelayID();
    this.m_embersTraceStartDelayID = GetInvalidDelayID();
  }

  public func OnMikoshiAltVoFactChanged(val: Int32) -> Void {
    if val >= 1 {
      let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(this.GetGameInstance());
      if IsDefined(fb) {
        fb.PlayWave2VoiceAudioOnly(n"Edgerunners2076_VO_johnny_001", "er2076_055");
      }
    }
  }

  public func OnWave2VoiceDelayTick(kind: Int32) -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if kind == 1 {
      this.m_kiwiInspectReplyDelayID = GetInvalidDelayID();
      if IsDefined(fb) {
        fb.PlayWave2VoiceLine("Kiwi", n"Edgerunners2076_VO_kiwi_004", "Sharp eyes. Fine—skip the BD, grab the headsets from those coords instead.", "er2076_036", 5.5);
      }
    } else if kind == 2 {
      this.m_motelPanamGreetDelayID = GetInvalidDelayID();
      if !this.m_motelPanamGreetVoPlayed && IsDefined(fb) && (!IsDefined(qs) || qs.GetFact(EdgerunnersFacts.PanamDead()) == 0) {
        this.m_motelPanamGreetVoPlayed = true;
        fb.PlayWave2VoiceLine("Panam", n"Edgerunners2076_VO_panam_001", "Finally made it, V! Grab a drink before Ozob drops the rest of his lunch.", "er2076_051", 3.9);
      }
    } else if kind == 3 {
      this.m_getawayLucyVoDelayID = GetInvalidDelayID();
      if !this.m_getawayLucyVoPlayed && IsDefined(fb) && (!IsDefined(qs) || qs.GetFact(EdgerunnersFacts.LucyDead()) == 0) {
        this.m_getawayLucyVoPlayed = true;
        this.m_getawayLucyVoTime = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
        fb.PlayWave2VoiceLine("Lucy", n"Edgerunners2076_VO_lucy_007", "David—hold on, we've got you! Falco, get us out of here!", "er2076_034", 4.6);
      }
    } else if kind == 4 {
      this.m_getawayFalcoVoDelayID = GetInvalidDelayID();
      if !this.m_getawaySuvVoPlayed && IsDefined(fb) && (!IsDefined(qs) || qs.GetFact(EdgerunnersFacts.FalcoDead()) == 0) {
        this.m_getawaySuvVoPlayed = true;
        fb.PlayWave2VoiceLine("Falco", n"Edgerunners2076_VO_falco_001", "Engine's hot—pile in! I'll get the kids out to Sunset Motel.", "er2076_043", 5.8);
      }
    } else if kind == 5 {
      this.m_reunionFalcoVoDelayID = GetInvalidDelayID();
      if !this.m_reunionFalcoGreetPlayed && this.m_reunionSpawned && IsDefined(fb) && (!IsDefined(qs) || qs.GetFact(EdgerunnersFacts.FalcoDead()) == 0) {
        this.m_reunionFalcoGreetPlayed = true;
        fb.PlayWave2VoiceLine("Falco", n"Edgerunners2076_VO_falco_002", "Good to see you in one piece, V. Crew owes you a big one.", "er2076_044", 4.8);
      }
    } else if kind == 6 {
      this.m_embersTraceStartDelayID = GetInvalidDelayID();
      if this.m_embersTrapTriggered && IsDefined(fb) {
        fb.StartFaradayNetrunnerTraceSequence();
      }
    }
  }

  public func OnFirstEscapePhaseFactChanged(val: Int32) -> Void {
    if val >= 1 {
      this.EnsureMonitorRunning();
    }
  }

  public func OnDetach() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    this.m_monitorRunning = false;
    this.CancelMotelRomanceTrapTimers();
    this.CancelWave2VoiceDelays();
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
    if IsDefined(ds) {
      if this.m_monitorDelayID != GetInvalidDelayID() { ds.CancelDelay(this.m_monitorDelayID); }
      if this.m_pendingLaunchDelayID != GetInvalidDelayID() { ds.CancelDelay(this.m_pendingLaunchDelayID); }
      if this.m_spikedBdKnockoutDelayID != GetInvalidDelayID() { ds.CancelDelay(this.m_spikedBdKnockoutDelayID); }
      if this.m_kiwiSosSmsDelayID != GetInvalidDelayID() { ds.CancelDelay(this.m_kiwiSosSmsDelayID); }
      if this.m_falcoLooseEndsSmsDelayID != GetInvalidDelayID() { ds.CancelDelay(this.m_falcoLooseEndsSmsDelayID); }
      if this.m_postTestKiwiDelayID != GetInvalidDelayID() { ds.CancelDelay(this.m_postTestKiwiDelayID); }
      if this.m_motelWave1DelayID != GetInvalidDelayID() { ds.CancelDelay(this.m_motelWave1DelayID); }
    }
    this.m_monitorDelayID = GetInvalidDelayID();
    this.ClearScrollableDialogHub(0);
    this.StopMikoshiMusicIfPlaying(gi);
    let qsDetach: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if IsDefined(qsDetach) && this.m_firstEscapePhaseListenerID != 0u {
      qsDetach.UnregisterListener(EdgerunnersFacts.FirstEscapePhase(), this.m_firstEscapePhaseListenerID);
    }
    this.m_firstEscapePhaseListenerID = 0u;
    if IsDefined(qsDetach) && this.m_mikoshiAltVoListenerID != 0u {
      qsDetach.UnregisterListener(EdgerunnersFacts.MikoshiAltVo(), this.m_mikoshiAltVoListenerID);
    }
    this.m_mikoshiAltVoListenerID = 0u;
    let ps: ref<PlayerSystem> = GameInstance.GetPlayerSystem(gi);
    if IsDefined(ps) && this.m_playerAttachedCallbackID != 0u {
      ps.UnregisterPlayerPuppetAttachedCallback(this.m_playerAttachedCallbackID);
    }
    this.m_playerAttachedCallbackID = 0u;
    // Patch 2.51 teardown safety: NEVER call PreventionSpawnSystem.RequestDespawn* / TogglePreventionActive /
    // VehicleSystem.ResetChaseManager / CastSystem.DespawnAllCast inside OnDetach() — native subsystems are
    // already tearing down (NULL+0x60 spinlock AV). Only UserSettings + QuestsSystem restore and tracking clear.
    this.RestoreCorpoPlazaCrowdDensityIfNeeded();
    this.m_questTrackerCtrl = null;
    this.ClearAllTrackingWithoutDespawn();
  }

  public func OnRestored(saveVersion: Int32, gameVersion: Int32) -> Void {
    this.ClearAfterlifeKiwiPrompt();
    this.ClearGasStationKiwiPrompt();
    this.ClearOzobHangoutPrompt();
    this.ClearScrollableDialogHub(0);
    this.ClearMikoshiObjectivePin();
    let emptyVanIDOnRestore: EntityID;
    this.m_mikoshiVanRequestID = 0u;
    this.m_mikoshiVan = null;
    this.m_mikoshiVanID = emptyVanIDOnRestore;
    this.m_mikoshiVanEscapePending = false;
    this.m_mikoshiVanIsFirstRun = false;
    this.m_mikoshiVanMounted = false;
    this.m_mikoshiVanWaitStartSimTime = 0.0;
    this.m_mikoshiVanMountedStartSimTime = 0.0;
    this.m_ozobAptRaidPromoted = false;
    this.m_ozobAptRaidTriggeredThisVisit = false;
    this.m_aptRaidIsOzobTriggered = false;
    this.m_partnerRaidRolledThisVisit = false;
    this.m_lucyApartmentWalkingAway = false;
    this.m_devForceLucyHoodie = false;
    this.m_lucyApartmentHangAroundElapsed = 0.0;
    this.m_lucyApartmentMissingTicks = 0;
    this.m_lucyApartmentRespawnAttempts = 0;
    this.m_rebeccaAllFoodsWalkingAway = false;
    this.m_rebeccaAllFoodsHangAroundElapsed = 0.0;
    this.m_rebeccaAllFoodsMissingTicks = 0;
    this.m_rebeccaAllFoodsRespawnAttempts = 0;
    this.m_repeatRaidOp55n1SettlePending = false;
    let emptyBoxIDOnRestore: EntityID;
    this.m_h10BoxingBotRequestID = 0u;
    this.m_h10BoxingBot = null;
    this.m_h10BoxingBotID = emptyBoxIDOnRestore;
    this.m_h10BoxingSparActive = false;
    this.m_h10BoxingMatchEndSimTime = -999.0;
    this.m_h10DeskPillsLastUseSimTime = -999.0;
    this.ClearScrollableDialogHub(207607);
    this.ClearScrollableDialogHub(207608);
    this.ClearScrollableDialogHub(207609);
    this.ClearScrollableDialogHub(207610);
    this.ClearScrollableDialogHub(207611);
    this.ClearScrollableDialogHub(207612);
    this.CancelMotelRomanceTrapTimers();
    this.CancelWave2VoiceDelays();
    this.ResetWave2VoiceLatches();
    this.m_allFoodsRebeccaKillHandled = false;
    this.m_firstEscapeSettleStartSimTime = -1.0;
    this.m_firstEscapeNestWaveSpawned = false;
    this.m_firstEscapeLobbyWaveSpawned = false;
    this.CancelSpikedBdKnockout();
    this.CancelKiwiSosSmsTimer();
    this.CancelFaradaySmsTimers();
    this.ResetEndgameTrapState();
    this.RemoveLimiterOverrideBuffs();
    this.ReleaseActiveMissionLock();
    this.CancelPendingLaunch();
    this.CancelMonitorTimer();
    this.DisarmRevengePreventionSpawnIfOwned();
    this.StopMikoshiMusicIfPlaying(this.GetGameInstance());
    this.RestoreCorpoPlazaCrowdDensityIfNeeded();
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
    if !this.m_corpoPlazaActive
      && qs.GetFact(EdgerunnersFacts.SmasherAttempted()) == 1
      && qs.GetFact(EdgerunnersFacts.CorpoPlazaResolved()) == 0
      && qs.GetFact(EdgerunnersFacts.SmasherDefeated()) == 0
      && qs.GetFact(EdgerunnersFacts.DavidDead()) == 0
      && qs.GetFact(EdgerunnersFacts.QuestFailed()) == 0 {
      this.m_corpoPlazaNeedsRespawn = true;
    }
    let directReaperAvail: Bool = this.IsDirectReaperAvailable(qs);
    if directReaperAvail && qs.GetFact(EdgerunnersFacts.NocturneDisabled()) == 0 {
      this.EnsureStormArasakaObjectiveActive();
    }
    if directReaperAvail || this.IsEmbersTrapActive(qs) || this.NeedsMikoshiMonitorActive(qs) {
      this.EnsureMonitorRunning();
    }
    this.RefreshWorldProgressionWatches();
    this.EnsureMonitorRunning();
  }

  // Arms seamless zero-CET world progression waypoints (Badlands -> Corpo Plaza -> Misty's Rooftop)
  // and keeps the 0.5s monitor running whenever an act waypoint is active.
  public func RefreshWorldProgressionWatches() -> Void {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGameInstance());
    if !IsDefined(qs) {
      return;
    }

    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(this.GetGameInstance());
    let kiwiUnlocked: Bool = IsDefined(stateSys) && stateSys.IsKiwiQuestUnlocked();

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

    let plazaComplete: Bool = plazaResolved == 1 || (smasherAttempted == 1 && smasherDefeated == 1);
    let kiwiApologySent: Int32 = qs.GetFact(EdgerunnersFacts.PostTestKiwiApologySent());
    let kiwiGasActive: Int32 = qs.GetFact(EdgerunnersFacts.KiwiGasStationActive());
    let scavTestDone: Int32 = qs.GetFact(EdgerunnersFacts.ScavTestDone());

    if plazaComplete || (davidDead == 1 && smasherAttempted == 0) || questFailed == 1 {
      desiredKind = 0;
    } else if kiwiUnlocked && honeypot == 0 && kiwiFailed == 0 && davidDead == 0 && smasherAttempted == 0 && !this.IsPlayerInAfterlife() {
      desiredKind = 4;
    } else if honeypot == 1 && scavTestDone == 0 && kiwiFailed == 0 && gauntletCleared == 0 && kiwiApologySent == 0 && !plazaComplete && davidDead == 0 && smasherAttempted == 0 {
      desiredKind = 5;
    } else if (gauntletCleared == 1 || extOutcome == 1 || extOutcome == 2 || kiwiApologySent == 1 || kiwiGasActive == 1 || this.m_corpoPlazaNeedsRespawn)
      && davidDead == 0
      && (smasherAttempted == 0 || this.m_corpoPlazaNeedsRespawn)
      && !this.m_corpoPlazaActive {
      desiredKind = 2;
    }

    // Re-sync optional pins for Save Kiwi and Sunset Motel Room 101 Prototype Immunoblocker if still open.
    if !plazaComplete
      && qs.GetFact(EdgerunnersFacts.KiwiGasStationActive()) == 1
      && qs.GetFact(EdgerunnersFacts.KiwiSaved()) == 0
      && qs.GetFact(EdgerunnersFacts.KiwiDead()) == 0
      && !this.m_hasGasStationKiwiMappin {
      this.RegisterGasStationDumpsterMappin();
    }
    if EdgerunnersConfig.ShowTempImmunoblockerMarker()
      && (gauntletCleared == 1 || kiwiApologySent == 1)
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

    // Sync pre-Afterlife Japantown Lucy Fake Cyberpsycho Sighting pin & cleanup on eligibility exit.
    let lucyEligible: Bool = this.IsLucyApartmentEligible();
    if lucyEligible {
      if qs.GetFact(EdgerunnersFacts.LucyPsychoFailed()) == 0 {
        if !this.m_hasLucyApartmentMappin {
          this.RegisterLucyApartmentMappin();
        }
      } else if this.m_hasLucyApartmentMappin {
        this.UnregisterLucyApartmentMappin();
      }
    } else {
      if this.m_hasLucyApartmentMappin {
        this.UnregisterLucyApartmentMappin();
      }
      if this.m_lucyApartmentSpawned && qs.GetFact(EdgerunnersFacts.LucyPsychoFailed()) == 0 && qs.GetFact(EdgerunnersFacts.LucyDead()) == 0 {
        this.CleanupLucyApartmentEncounter();
      }
    }

    // Sync All Foods Rebecca Fake Cyberpsycho Sighting pin & cleanup on eligibility exit.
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
    } else if !revengeEligible && this.m_revengeState == 0 {
      this.DisarmRevengePreventionSpawnIfOwned();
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
      if (kiwiUnlocked && honeypot == 0 && kiwiFailed == 0 && davidDead == 0 && smasherAttempted == 0)
        || maineEligible
        || this.m_mainePsychoSpawned
        || lucyEligible
        || this.m_lucyApartmentSpawned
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
      } else if desiredKind == 5 {
        this.RegisterActWaypointMappin(5, "Pickup some VR headsets", EdgerunnersConfig.WatsonScavAmbushAnchorPosition());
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

  // Reads V's real Intelligence + IntelligenceSkillcheckBonus via StatsSystem (>= 9 INT).
  public func AttemptKiwiBDBreach() -> Bool {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if !IsDefined(player) || !IsDefined(stateSys) {
      return false;
    }

    let effectiveInt: Int32 = this.GetPlayerEffectiveIntelligence();
    let passedInt: Bool = effectiveInt >= EdgerunnersConfig.KiwiInspectIntRequired();
    stateSys.MarkDavidQuestStarted();
    this.CleanupConstructionSiteEncounter();
    this.CleanupRevengeAmbushEncounter();
    this.CleanupApartmentRaidEncounter();
    this.m_reginaOpeningSmsCooldownTicks = 0;
    this.ClearAfterlifeKiwiPrompt();
    this.UnregisterAfterlifeKiwiMappin();
    this.DisableNocturneOp55N1(true);
    this.ActivateEdgerunnersJournalQuest();
    if passedInt {
      stateSys.RecordHoneypotExposed(true);
      this.EnsureMonitorRunning();
      if IsDefined(fb) {
        fb.PlayVInspectShardCallout();
      }
      let dsKiwiReply: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
      if IsDefined(dsKiwiReply) {
        if this.m_kiwiInspectReplyDelayID != GetInvalidDelayID() {
          dsKiwiReply.CancelDelay(this.m_kiwiInspectReplyDelayID);
        }
        this.m_kiwiInspectReplyDelayID = dsKiwiReply.DelayCallback(
          EdgerunnersWave2VoiceDelayCallback.Create(this, 1),
          4.0,
          false
        );
      }
    } else {
      stateSys.RecordKiwiBreachFailed();
      this.ArmPostTestOneDayDelay();
      if IsDefined(fb) {
        fb.ShowWarningBanner("Couldn't crack the ICE — wait for Kiwi's next move", 5.5, SimpleMessageType.Boss, true);
      }
    }
    this.SyncEdgerunnersJournalStage();
    this.SyncHudTrackerIfChanged();
    this.DebugLog(s"Kiwi BD breach resolved: effectiveInt=\(effectiveInt), passedInt=\(passedInt).");
    return passedInt;
  }

  // Choice 2 at Afterlife Kiwi: slot spiked BD without inspecting -> 2.0s knockout glitch
  // -> teleport safely beside Vik's ripperdoc chair -> arm 3-hour post-test delay.
  public func TakeKiwiShardWithoutInspecting() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if IsDefined(stateSys) {
      stateSys.MarkDavidQuestStarted();
    }
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
    this.CleanupConstructionSiteEncounter();
    this.CleanupRevengeAmbushEncounter();
    this.CleanupMainePsychoEncounter();
    this.CleanupLucyApartmentEncounter();
    this.CleanupRebeccaAllFoodsEncounter();
    this.CleanupApartmentRaidEncounter();
    this.m_reginaOpeningSmsCooldownTicks = 0;
    this.ClearAfterlifeKiwiPrompt();
    this.UnregisterAfterlifeKiwiMappin();
    this.DisableNocturneOp55N1(true);
    this.ActivateEdgerunnersJournalQuest();
    this.CancelSpikedBdKnockout();

    this.m_spikedBdKnockoutActive = true;
    if IsDefined(fb) {
      fb.PlayWave2VoiceLine("Kiwi", n"Edgerunners2076_VO_kiwi_003", "Should've checked the ICE, V. Nothing personal.", "er2076_035", 3.8);
      fb.StartSpikedBdKnockoutEffects();
    }
    if IsDefined(ds) {
      this.m_spikedBdKnockoutDelayID = ds.DelayCallback(
        EdgerunnersSpikedBdKnockoutCallback.Create(this, 1),
        3.7,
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
    if IsDefined(stateSys) {
      stateSys.MarkDavidQuestStarted();
      stateSys.RecordKiwiBreachFailed();
    }
    this.ArmPostTestOneDayDelay();
    this.SyncEdgerunnersJournalStage();
    this.SyncHudTrackerIfChanged();
    this.DebugLog("Vik's clinic wakeup complete -> armed 3-hour post-test delay.");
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
      stateSys.EnsurePreEncounterCountdownsArmed();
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
    if this.m_badlandsWave > 0 || Equals(this.m_pendingLaunchKind, EdgerunnersPendingLaunchKind.BadlandsGauntlet) {
      return;
    }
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
    if this.IsCorpoPlazaComplete(qs) {
      this.m_badlandsNeedsRespawn = false;
      this.SetSunsetMotelSandwichVisible(false);
      return;
    }
    if IsDefined(stateSys) {
      stateSys.MarkDavidQuestStarted();
    }

    this.DespawnWaveEnemies();
    this.CleanupConstructionSiteEncounter();
    this.CleanupRevengeAmbushEncounter();
    this.CleanupMainePsychoEncounter();
    this.CleanupLucyApartmentEncounter();
    this.CleanupRebeccaAllFoodsEncounter();
    this.CleanupApartmentRaidEncounter();
    this.m_reginaOpeningSmsCooldownTicks = 0;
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

    // Ensure objectives/timers are armed without resetting already-started countdowns or double-sending Kiwi SOS.
    let apologyAlreadySent: Bool = IsDefined(qs) && qs.GetFact(EdgerunnersFacts.PostTestKiwiApologySent()) == 1;
    if IsDefined(stateSys) {
      stateSys.RecordBadlandsGauntletCleared();
      if !IsDefined(qs) || qs.GetFact(EdgerunnersFacts.DavidCountdownStarted()) == 0 {
        stateSys.StartDavidCountdown();
      }
      if !IsDefined(qs) || qs.GetFact(EdgerunnersFacts.FaradaySmsTimerStarted()) == 0 {
        stateSys.StartFaradaySmsCountdown();
      }
    }
    // Defer the 3D Room 102 injector drop until V approaches within Room101StashSpawnRadius()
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
      if qs.GetFact(EdgerunnersFacts.KiwiCountdownStarted()) == 0 {
        stateSys.StartKiwiCountdown();
      }
      this.RegisterGasStationDumpsterMappin();
      if !alreadyGasActive && !apologyAlreadySent {
        this.SendNativePhoneSms(
          "contacts/edgerunners_kiwi",
          "contacts/edgerunners_kiwi/kiwi_thread",
          "contacts/edgerunners_kiwi/kiwi_thread/msg_kiwi_gas_sos"
        );
      }
    }
    this.RegisterActWaypointMappin(2, "Corpo Plaza", EdgerunnersConfig.CorpoPlazaCenterPosition());
    if IsDefined(stateSys) {
      stateSys.EnsurePreEncounterCountdownsArmed();
    }
    this.SyncEdgerunnersJournalStage();
    this.SyncHudTrackerIfChanged();

    // Sunset Motel hangout gate: Panam, Mitch & mortal Ozob ONLY spawn if edgerunners_panam_motel_hangout_active == 1.
    let motelHangoutActive: Bool = IsDefined(qs) && qs.GetFact(EdgerunnersFacts.PanamMotelHangoutActive()) == 1;
    let ozobEligible: Bool = motelHangoutActive
      && atSunsetMotel
      && IsDefined(qs)
      && qs.GetFact(EdgerunnersFacts.OzobDead()) == 0
      && qs.GetFact(n"mq025_ozob_exploded") == 0;

    if motelHangoutActive && IsDefined(qs) && IsDefined(castSys) {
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

        if qs.GetFact(EdgerunnersFacts.MitchDead()) == 0 {
          let mitchPos: Vector4 = atSunsetMotel
            ? this.MakeGroundPos(1631.0, -772.0, 50.0)
            : this.OffsetGroundPos(vPos, vForward, vRight, -2.5, -5.5);
          castSys.SpawnCastMemberAt(EdgerunnersCastRole.Mitch, mitchPos, enemyCenter, false);
        }
      }

      if ozobEligible {
        let ozobPos: Vector4 = EdgerunnersConfig.SunsetMotelOzobPosition();
        ozobPos.Z = this.ProbeGroundZ(ozobPos.X, ozobPos.Y, ozobPos.Z);
        castSys.SpawnCastMemberAt(EdgerunnersCastRole.Ozob, ozobPos, vPos, false);
        this.m_motelHangoutSpawned = true;
      }
    }

    // If Ozob is present at Sunset Motel, trigger the massive sandwich drop and delay Wave 1 by 5.0s!
    this.m_motelPanamGreetVoPlayed = false;
    if ozobEligible {
      this.SetSunsetMotelSandwichVisible(true);
      this.TriggerSunsetMotelSandwichFall();
      this.m_motelWave1Pending = true;
      let dsMotel: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
      if IsDefined(dsMotel) {
        if motelHangoutActive && IsDefined(qs) && qs.GetFact(EdgerunnersFacts.PanamDead()) == 0 {
          if this.m_motelPanamGreetDelayID != GetInvalidDelayID() {
            dsMotel.CancelDelay(this.m_motelPanamGreetDelayID);
          }
          this.m_motelPanamGreetDelayID = dsMotel.DelayCallback(
            EdgerunnersWave2VoiceDelayCallback.Create(this, 2),
            3.1,
            false
          );
        }
        this.CancelSunsetMotelWave1Delay();
        this.m_motelWave1DelayID = dsMotel.DelayCallback(
          EdgerunnersSunsetMotelWave1DelayCallback.Create(this),
          EdgerunnersConfig.SunsetMotelWave1DelayAfterSandwichSec(),
          false
        );
      } else {
        this.SpawnBadlandsWave1Now(atSunsetMotel);
      }
      this.EnsureMonitorRunning();
      this.DebugLog("Sunset Motel Ozob hangout active -> sandwich fall queued; Wave 1 delayed 5.0s.");
      return;
    }

    if motelHangoutActive && IsDefined(qs) && qs.GetFact(EdgerunnersFacts.PanamDead()) == 0 && IsDefined(fb) && !this.m_motelPanamGreetVoPlayed {
      this.m_motelPanamGreetVoPlayed = true;
      fb.PlayWave2VoiceLine("Panam", n"Edgerunners2076_VO_panam_001", "Finally made it, V! Grab a drink before Ozob drops the rest of his lunch.", "er2076_051", 3.9);
    }

    this.SetSunsetMotelSandwichVisible(false);
    this.SpawnBadlandsWave1Now(atSunsetMotel);
    this.EnsureMonitorRunning();
    this.DebugLog("Started Badlands Double-Gauntlet Wave 1 (Arasaka Hit Squad).");
  }

  private func SpawnBadlandsWave1Now(atSunsetMotel: Bool) -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if !IsDefined(player) {
      return;
    }
    let vPos: Vector4 = player.GetWorldPosition();
    let vForward: Vector4 = player.GetWorldForward();
    let vRight: Vector4 = player.GetWorldRight();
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
      let castSysW1: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
      let panamW1: ref<NPCPuppet> = IsDefined(castSysW1) ? castSysW1.GetLivePuppetForRole(EdgerunnersCastRole.Panam) : null;
      if IsDefined(panamW1) && !panamW1.IsDead() && !ScriptedPuppet.IsDefeated(panamW1) {
        fb.PlayWave2VoiceLine("Panam", n"Edgerunners2076_VO_panam_002", "Eyes up—Arasaka incoming! Take cover and light them up!", "er2076_052", 3.4);
      } else {
        fb.ShowWarningBanner("Arasaka hit squad inbound!", 5.0, SimpleMessageType.Boss, true);
      }
    }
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
      let castSysW3: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
      let mitchW3: ref<NPCPuppet> = IsDefined(castSysW3) ? castSysW3.GetLivePuppetForRole(EdgerunnersCastRole.Mitch) : null;
      if IsDefined(mitchW3) && !mitchW3.IsDead() && !ScriptedPuppet.IsDefeated(mitchW3) {
        fb.PlayWave2VoiceLine("Mitch", n"Edgerunners2076_VO_mitch_001", "MaxTac on the perimeter! Stay sharp, V—we've got your six!", "er2076_053", 3.9);
      } else {
        fb.ShowWarningBanner("MaxTac & NetWatch drop inbound!", 5.5, SimpleMessageType.Negative, true);
      }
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
    if this.m_corpoPlazaActive || Equals(this.m_pendingLaunchKind, EdgerunnersPendingLaunchKind.CorpoPlaza) {
      return;
    }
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
    stateSys.MarkDavidQuestStarted();

    let vPos: Vector4 = player.GetWorldPosition();
    let plazaDefault: Vector4 = EdgerunnersConfig.CorpoPlazaCenterPosition();
    let center: Vector4 = Vector4.Distance(vPos, plazaDefault) <= 120.0 ? plazaDefault : vPos;
    let vForward: Vector4 = player.GetWorldForward();
    let vRight: Vector4 = player.GetWorldRight();

    this.m_corpoPlazaCenter = center;
    this.m_corpoPlazaActive = true;
    this.m_smasherSeenInPlaza = false;
    this.m_corpoPlazaNeedsRespawn = false;
    this.m_corpoPlazaMissingBossTicks = 0;
    this.m_corpoPlazaBossRespawnAttempts = 0;
    this.m_reunionHealTicks = 0;
    this.m_reunionHealAttempts = 0;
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

    // Gate every ally on dead facts; spawn surviving on-foot Edgerunners crew (David, Rebecca)
    // vs Adam Smasher (Lucy stays inside Falco's curbside Getaway SUV; Aldecaldos remain Badlands-only).
    if !IsDefined(qs) || qs.GetFact(EdgerunnersFacts.DavidDead()) == 0 {
      castSys.SetNextDavidHealthPercent(davidStartPct);
      castSys.SpawnCastMemberAt(EdgerunnersCastRole.David, davidPos, smasherPos, false);
    }
    if !stateSys.IsRebeccaDead() {
      let rebeccaPos: Vector4 = this.OffsetGroundPos(vPos, vForward, vRight, 9.5, -7.5);
      castSys.SpawnCastMemberAt(EdgerunnersCastRole.Rebecca, rebeccaPos, smasherPos, false);
    }
    let smasherAlreadyDead: Bool = IsDefined(qs)
      && (qs.GetFact(EdgerunnersFacts.SmasherDefeated()) == 1 || qs.GetFact(n"q116_smasher_defeated") >= 1);
    this.CleanupCorpoPlazaNinjas();
    this.m_corpoPlazaUsesNinjas = smasherAlreadyDead;
    this.m_davidCybskelStruggleStage = smasherAlreadyDead ? 0 : 1;
    this.m_davidCybskelNextStageTime = 0.0;
    this.m_davidCybskelLastHpPct = davidStartPct;

    if smasherAlreadyDead {
      this.SpawnCorpoPlazaEliteNinjas(vPos, vForward, vRight, davidPos);
    } else {
      castSys.SetNextSmasherHealthPercent(smasherPct);
      castSys.SpawnCastMemberAt(EdgerunnersCastRole.Smasher, smasherPos, davidPos, true);
    }
    stateSys.RecordSmasherAttempted();

    // Park Falco + 4-seat Getaway SUV curbside facing the Corpo Plaza exit road.
    this.SpawnCorpoPlazaGetawaySuv();
    // Spawn wounded Faraday + Trauma Team AV extraction on the Arasaka-side plaza.
    this.StartCorpoPlazaFaradayEvac();

    // Reversible ambient traffic & crowd throttle during active Corpo Plaza combat.
    stateSys.ApplyCorpoPlazaCrowdThrottle();
    this.m_corpoPlazaNextTrafficSweepTime = 0.0;
    this.m_corpoPlazaTrafficSweeps = 0;
    this.m_corpoPlazaClearedVehicles = 0;
    this.m_corpoPlazaClearedPeds = 0;
    this.m_corpoPlazaPanickedPeds = 0;
    this.SweepCorpoPlazaTrafficAndCrowds(gi, player, castSys, EngineTime.ToFloat(GameInstance.GetSimTime(gi)));

    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    let pctInt: Int32 = RoundF(smasherPct);
    this.m_corpoVictoryVoPlayed = false;
    this.m_corpoVictoryVoTime = -999.0;
    this.m_getawayLucyVoPlayed = false;
    this.m_getawayLucyVoTime = -999.0;
    this.m_getawaySuvVoPlayed = false;
    this.m_davidCybskelLastVoTime = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    if IsDefined(fb) {
      if smasherAlreadyDead {
        fb.ShowWarningBanner("CORPO PLAZA — ARASAKA ELITE HIT SQUAD ENGAGED (4 NINJAS)", 5.0, SimpleMessageType.Boss, true);
      } else {
        fb.ShowWarningBanner(s"CORPO PLAZA — ADAM SMASHER ENGAGED (INTEGRITY: \(pctInt)%)", 5.0, SimpleMessageType.Boss, true);
        fb.PlayWave2VoiceLine("Adam Smasher", n"Edgerunners2076_VO_smasher_002", "Another piece of meat? Good—I'll tear through both of you.", "er2076_049", 5.6);
      }
    }
    this.EnsureMonitorRunning();
    this.DebugLog(s"Started Corpo Plaza encounter (usesNinjas=\(smasherAlreadyDead), smasherHP=\(pctInt)%, davidHP=\(RoundF(davidStartPct))%).");
  }

  private func RestoreCorpoPlazaCrowdDensityIfNeeded() -> Void {
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(this.GetGameInstance());
    if IsDefined(stateSys) {
      stateSys.RestoreCorpoPlazaCrowdDensity();
    }
  }

  private const func IsProtectedCorpoPlazaActor(npc: ref<NPCPuppet>, castSys: ref<EdgerunnersCastSystem>) -> Bool {
    if !IsDefined(npc) {
      return true;
    }
    if npc.IsPlayer() || npc.IsQuest() || npc.IsVendor() || npc.IsPrevention() {
      return true;
    }
    let id: EntityID = npc.GetEntityID();
    if IsDefined(castSys) && castSys.IsCastMappinEntity(id) {
      return true;
    }
    if this.IsTrackedFaradayEntity(id) {
      return true;
    }
    if IsDefined(this.m_traumaMedicPuppet) && Equals(this.m_traumaMedicPuppet.GetEntityID(), id) {
      return true;
    }
    if (EntityID.IsDefined(this.m_getawayFalcoID) && Equals(this.m_getawayFalcoID, id))
      || (EntityID.IsDefined(this.m_getawayLucyID) && Equals(this.m_getawayLucyID, id)) {
      return true;
    }
    let i: Int32 = 0;
    while i < ArraySize(this.m_traumaEscortIDs) {
      if Equals(this.m_traumaEscortIDs[i], id) {
        return true;
      }
      i += 1;
    }
    i = 0;
    while i < ArraySize(this.m_corpoPlazaNinjas) {
      if IsDefined(this.m_corpoPlazaNinjas[i]) && Equals(this.m_corpoPlazaNinjas[i].entityID, id) {
        return true;
      }
      i += 1;
    }
    return false;
  }

  private const func IsProtectedCorpoPlazaVehicle(
    veh: ref<VehicleObject>,
    vPos: Vector4,
    pss: ref<PreventionSpawnSystem>
  ) -> Bool {
    if !IsDefined(veh) || !veh.IsCrowdVehicle() {
      return true;
    }
    if veh.IsPlayerVehicle() || veh.IsPlayerMounted() || veh.IsPrevention() || veh.IsQuest() {
      return true;
    }
    if IsDefined(veh as AVObject) || this.IsTrackedTraumaAvObject(veh) {
      return true;
    }
    let vehID: EntityID = veh.GetEntityID();
    if IsDefined(this.m_attachedTraumaAv) && Equals(this.m_attachedTraumaAv.GetEntityID(), vehID) {
      return true;
    }
    if this.IsTrackedGetawaySuv(vehID) || this.IsTrackedReunionSuv(vehID) {
      return true;
    }
    if IsDefined(pss) && pss.IsEntityRegistered(vehID) {
      return true;
    }
    if Vector4.Distance(vPos, veh.GetWorldPosition()) < EdgerunnersConfig.CorpoPlazaTrafficMinPlayerClearance() {
      return true;
    }
    // Preserve empty non-traffic/parked ambient cars for Falco-dead hijack fallback (TryHijackNearbyAmbientCar).
    if !veh.HasTrafficSlot() && !veh.HasPassengers() {
      return true;
    }
    return false;
  }

  private func TickCorpoPlazaTrafficSweep(
    gi: GameInstance,
    player: ref<GameObject>,
    castSys: ref<EdgerunnersCastSystem>
  ) -> Void {
    if !this.m_corpoPlazaActive || !IsDefined(player) {
      return;
    }
    let nowSim: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    if nowSim < this.m_corpoPlazaNextTrafficSweepTime {
      return;
    }
    this.SweepCorpoPlazaTrafficAndCrowds(gi, player, castSys, nowSim);
  }

  private func SweepCorpoPlazaTrafficAndCrowds(
    gi: GameInstance,
    player: ref<GameObject>,
    castSys: ref<EdgerunnersCastSystem>,
    nowSim: Float
  ) -> Void {
    this.m_corpoPlazaNextTrafficSweepTime = nowSim + EdgerunnersConfig.CorpoPlazaTrafficSweepIntervalSeconds();
    this.m_corpoPlazaTrafficSweeps += 1;

    if !IsDefined(player) {
      return;
    }
    let ts: ref<TargetingSystem> = GameInstance.GetTargetingSystem(gi);
    if !IsDefined(ts) {
      return;
    }

    let sweepRadius: Float = EdgerunnersConfig.CorpoPlazaTrafficSweepRadius();
    let panicRadius: Float = EdgerunnersConfig.CorpoPlazaCrowdPanicRadius();
    let vPos: Vector4 = player.GetWorldPosition();
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    let ws: ref<WorkspotGameSystem> = GameInstance.GetWorkspotSystem(gi);
    let mf: ref<IMountingFacility> = GameInstance.GetMountingFacility(gi);

    let query: TargetSearchQuery = TSQ_ALL();
    query.testedSet = TargetingSet.Complete;
    query.maxDistance = sweepRadius;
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
        let ent: ref<Entity> = comp.GetEntity();
        let go: ref<GameObject> = ent as GameObject;
        if IsDefined(go) {
          let entID: EntityID = go.GetEntityID();
          if !ArrayContains(seenIds, entID) {
            ArrayPush(seenIds, entID);
            if Vector4.Distance(this.m_corpoPlazaCenter, go.GetWorldPosition()) <= sweepRadius {
              let veh: ref<VehicleObject> = go as VehicleObject;
              if IsDefined(veh) {
                if !this.IsProtectedCorpoPlazaVehicle(veh, vPos, pss) {
                  let occs: array<wref<GameObject>>;
                  VehicleComponent.GetAllPassengers(gi, entID, true, occs);
                  let drv: wref<GameObject> = VehicleComponent.GetDriverMounted(gi, entID);
                  if IsDefined(drv) && !ArrayContains(occs, drv) {
                    ArrayPush(occs, drv);
                  }
                  let crowdOccs: array<ref<NPCPuppet>>;
                  let safeToClear: Bool = true;
                  let j: Int32 = 0;
                  while j < ArraySize(occs) {
                    let occ: ref<GameObject> = occs[j];
                    if IsDefined(occ) {
                      let occNpc: ref<NPCPuppet> = occ as NPCPuppet;
                      if !IsDefined(occNpc) || !occNpc.IsCrowd() || this.IsProtectedCorpoPlazaActor(occNpc, castSys) {
                        safeToClear = false;
                        break;
                      }
                      ArrayPush(crowdOccs, occNpc);
                    }
                    j += 1;
                  }
                  if safeToClear {
                    let k: Int32 = 0;
                    while k < ArraySize(crowdOccs) {
                      let cNpc: ref<NPCPuppet> = crowdOccs[k];
                      if IsDefined(cNpc) {
                        if IsDefined(ws) {
                          ws.UnmountFromVehicle(veh, cNpc, true);
                          ws.StopNpcInWorkspot(cNpc);
                        }
                        if IsDefined(mf) {
                          let info: MountingInfo = mf.GetMountingInfoSingleWithObjects(cNpc);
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
                        EntityGameInterface.Destroy(cNpc.GetEntity());
                      }
                      k += 1;
                    }
                    EntityGameInterface.Destroy(veh.GetEntity());
                    this.m_corpoPlazaClearedVehicles += 1;
                  }
                }
              } else {
                let npc: ref<NPCPuppet> = go as NPCPuppet;
                if IsDefined(npc)
                  && npc.IsCrowd()
                  && !npc.IsDead()
                  && !this.IsProtectedCorpoPlazaActor(npc, castSys)
                  && !VehicleComponent.IsMountedToVehicle(gi, npc) {
                  let distToV: Float = Vector4.Distance(vPos, npc.GetWorldPosition());
                  if distToV <= panicRadius {
                    let cmc: ref<CrowdMemberComponent> = npc.GetCrowdMemberComponent();
                    if IsDefined(cmc) {
                      cmc.ChangeFearStage(gameFearStage.Panic, false);
                      cmc.OnCrowdReaction(gamedataStimType.Gunshot);
                      this.m_corpoPlazaPanickedPeds += 1;
                    }
                  } else {
                    EntityGameInterface.Destroy(npc.GetEntity());
                    this.m_corpoPlazaClearedPeds += 1;
                  }
                }
              }
            }
          }
        }
      }
      i += 1;
    }
  }

  public const func GetCorpoPlazaTrafficDebugState() -> String {
    let gi: GameInstance = this.GetGameInstance();
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let throttled: Bool = IsDefined(stateSys) && stateSys.IsCorpoPlazaCrowdThrottled();
    let gfxIdx: Int32 = IsDefined(stateSys) ? stateSys.GetCrowdDensityIndex(n"/graphics/performance") : -1;
    let gmplIdx: Int32 = IsDefined(stateSys) ? stateSys.GetCrowdDensityIndex(n"/gameplay/performance") : -1;
    let snapGfx: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.SnapCrowdGfx()) : 0;
    let snapGmpl: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.SnapCrowdGmpl()) : 0;
    let suvLive: Bool = IsDefined(this.m_getawaySuv) && !this.m_getawaySuv.IsDestroyed();
    let avLive: Bool = IsDefined(this.m_traumaAv) && !this.m_traumaAv.IsDestroyed() && !this.m_traumaAvDestroyed;
    let faradayLive: Bool = IsDefined(this.m_faradayPuppet) && !this.m_faradayPuppet.IsDead();
    return s"active=\(this.m_corpoPlazaActive) throttled=\(throttled) gfxIdx=\(gfxIdx) gmplIdx=\(gmplIdx) snapGfx=\(snapGfx) snapGmpl=\(snapGmpl) sweeps=\(this.m_corpoPlazaTrafficSweeps) clrVeh=\(this.m_corpoPlazaClearedVehicles) clrPed=\(this.m_corpoPlazaClearedPeds) panicPed=\(this.m_corpoPlazaPanickedPeds) suvLive=\(suvLive) avLive=\(avLive) faradayLive=\(faradayLive)";
  }

  private func DisableCybskelThrusterComponent(david: ref<NPCPuppet>, compName: CName) -> Void {
    if !IsDefined(david) {
      return;
    }
    let comp: ref<IComponent> = david.FindComponentByName(compName);
    if IsDefined(comp) {
      comp.Toggle(false);
    }
    GameObjectEffectHelper.StartEffectEvent(david, n"explosion", false, null);
    GameObjectEffectHelper.StartEffectEvent(david, n"damage_sparks", false, null);
  }

  private func TickCorpoPlazaDavidCybskelStruggle(
    gi: GameInstance,
    david: ref<NPCPuppet>,
    smasher: ref<NPCPuppet>,
    fb: ref<EdgerunnersFeedbackSystem>
  ) -> Void {
    if this.m_davidCybskelStruggleStage <= 0 || this.m_davidCybskelStruggleStage >= 5 {
      return;
    }
    if !IsDefined(david) || david.IsDead() || !IsDefined(smasher) || smasher.IsDead() {
      return;
    }

    let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    let curHpPct: Float = 100.0;
    let sps: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(gi);
    if IsDefined(sps) {
      curHpPct = sps.GetStatPoolValue(Cast<StatsObjectID>(david.GetEntityID()), gamedataStatPoolType.Health, true);
    }

    if this.m_davidCybskelNextStageTime <= 0.0 {
      this.m_davidCybskelNextStageTime = now + 3.2;
      this.m_davidCybskelLastHpPct = curHpPct;
      return;
    }

    let tookHeavyHit: Bool = (this.m_davidCybskelLastHpPct - curHpPct) >= 10.0;
    let minVoGapOk: Bool = (now - this.m_davidCybskelLastVoTime) >= 3.0;
    if now < this.m_davidCybskelNextStageTime && !(tookHeavyHit && minVoGapOk) {
      return;
    }

    this.m_davidCybskelLastHpPct = curHpPct;
    this.m_davidCybskelLastVoTime = now;
    if this.m_davidCybskelStruggleStage == 1 {
      this.DisableCybskelThrusterComponent(david, n"cybskel_thruster_ul");
      this.m_davidCybskelStruggleStage = 2;
      this.m_davidCybskelNextStageTime = now + 3.5;
      if IsDefined(fb) {
        fb.PlayWave2VoiceLine("Adam Smasher", n"Edgerunners2076_VO_smasher_001", "That Militech hardware is wasted on you!", "er2076_048", 3.8);
      }
      this.DebugLog("Corpo Plaza Cyberskeleton: Smasher destroyed cybskel_thruster_ul (1/4).");
    } else if this.m_davidCybskelStruggleStage == 2 {
      this.DisableCybskelThrusterComponent(david, n"cybskel_thruster_ur");
      this.m_davidCybskelStruggleStage = 3;
      this.m_davidCybskelNextStageTime = now + 4.0;
      if IsDefined(fb) {
        fb.PlayWave2VoiceLine("David", n"Edgerunners2076_VO_david_003", "Gah—! Dorsal anti-grav thrusters are blown!", "er2076_027", 4.2);
      }
      this.DebugLog("Corpo Plaza Cyberskeleton: Smasher destroyed cybskel_thruster_ur (2/4).");
    } else if this.m_davidCybskelStruggleStage == 3 {
      this.DisableCybskelThrusterComponent(david, n"cybskel_thruster_ll");
      this.m_davidCybskelStruggleStage = 4;
      this.m_davidCybskelNextStageTime = now + 4.2;
      if IsDefined(fb) {
        fb.PlayWave2VoiceLine("David", n"Edgerunners2076_VO_david_004", "Lower stabilizers failing—can't hold altitude!", "er2076_028", 4.0);
      }
      this.DebugLog("Corpo Plaza Cyberskeleton: Smasher destroyed cybskel_thruster_ll (3/4).");
    } else if this.m_davidCybskelStruggleStage == 4 {
      this.DisableCybskelThrusterComponent(david, n"cybskel_thruster_lr");
      this.m_davidCybskelStruggleStage = 5;
      this.m_davidCybskelNextStageTime = 0.0;
      // Smasher blows off David's final anti-grav thruster and shoots him in the gut -> grounded wounded struggle while V fights Smasher!
      let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
      if IsDefined(ses) {
        if !ses.ApplyStatusEffect(david.GetEntityID(), EdgerunnersRecords.AllyBleedoutEffect()) {
          ses.ApplyStatusEffect(david.GetEntityID(), EdgerunnersRecords.AllyBleedoutFallback());
        }
      }
      if IsDefined(fb) {
        fb.PlayWave2VoiceLine("David", n"Edgerunners2076_VO_david_005", "Agh—! Gut shot... thrusters gone, can't move the chassis... V—take him down!", "er2076_029", 5.8);
      }
      this.DebugLog("Corpo Plaza Cyberskeleton: Smasher destroyed cybskel_thruster_lr (4/4) & grounded David.");
    }
  }

  private func RecoverDavidFromCybskelStruggle(
    gi: GameInstance,
    david: ref<NPCPuppet>,
    castSys: ref<EdgerunnersCastSystem>
  ) -> Void {
    if !IsDefined(david) || david.IsDead() {
      return;
    }
    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
    if IsDefined(ses) {
      ses.RemoveStatusEffect(david.GetEntityID(), EdgerunnersRecords.AllyBleedoutEffect());
      ses.RemoveStatusEffect(david.GetEntityID(), EdgerunnersRecords.AllyBleedoutFallback());
    }
    if IsDefined(castSys) {
      castSys.SetDavidAppearanceOverride(n"david_martinez");
    }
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
    return Vector4.Distance2D(player.GetWorldPosition(), EdgerunnersConfig.CorpoPlazaCenterPosition()) <= 65.0;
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

  private static func BuildGroundQueryFilter() -> QueryFilter {
    let filter: QueryFilter;
    QueryFilter.AddGroup(filter, n"Static");
    QueryFilter.AddGroup(filter, n"Terrain");
    QueryFilter.AddGroup(filter, n"PlayerBlocker");
    QueryFilter.AddGroup(filter, n"Collider");
    return filter;
  }

  private static func RaycastGround(sqs: ref<SpatialQueriesSystem>, top: Vector4, bottom: Vector4, out trace: TraceResult) -> Bool {
    let filter: QueryFilter = EdgerunnersEncounterSystem.BuildGroundQueryFilter();
    if sqs.SyncRaycastByQueryFilter(top, bottom, filter, trace, false, false) && TraceResult.IsValid(trace) {
      return true;
    }
    return sqs.SyncRaycastByCollisionPreset(top, bottom, n"World Static", trace, false, false) && TraceResult.IsValid(trace);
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
    if !EdgerunnersEncounterSystem.RaycastGround(sqs, topA, botA, traceA) {
      return false;
    }

    let topB: Vector4;
    topB.X = vPos.X + vFwd.X * 20.0; topB.Y = vPos.Y + vFwd.Y * 20.0; topB.Z = vPos.Z + 25.0; topB.W = 1.0;
    let botB: Vector4;
    botB.X = topB.X; botB.Y = topB.Y; botB.Z = vPos.Z - 45.0; botB.W = 1.0;
    let traceB: TraceResult;
    return EdgerunnersEncounterSystem.RaycastGround(sqs, topB, botB, traceB);
  }

  private const func HasStaticTerrainHitAt(x: Float, y: Float, topZ: Float, botZ: Float) -> Bool {
    let sqs: ref<SpatialQueriesSystem> = GameInstance.GetSpatialQueriesSystem(this.GetGameInstance());
    if !IsDefined(sqs) {
      return true;
    }
    let topPos: Vector4;
    topPos.X = x; topPos.Y = y; topPos.Z = topZ; topPos.W = 1.0;
    let botPos: Vector4;
    botPos.X = x; botPos.Y = y; botPos.Z = botZ; botPos.W = 1.0;
    let trace: TraceResult;
    return EdgerunnersEncounterSystem.RaycastGround(sqs, topPos, botPos, trace);
  }

  // Checks static World Static collision at both the player's position and the encounter anchor
  // (avoids Ray B misses when V faces an alley gap, overpass, or water edge).
  private const func IsStaticTerrainStreamedAtAnchor(player: ref<GameObject>, anchorPos: Vector4) -> Bool {
    if !IsDefined(player) {
      return false;
    }
    let vPos: Vector4 = player.GetWorldPosition();
    if !this.HasStaticTerrainHitAt(vPos.X, vPos.Y, vPos.Z + 15.0, vPos.Z - 35.0) {
      return false;
    }
    return this.HasStaticTerrainHitAt(anchorPos.X, anchorPos.Y, anchorPos.Z + 25.0, anchorPos.Z - 45.0);
  }

  // Advances an outdoor prologue encounter's 2-tick (1.0s) streaming settle counter only while
  // the player is within spawn range, no ground-snap teleport is active, and static terrain is streamed at player & anchor.
  private const func AdvanceOutdoorStreamSettleTicks(
    player: ref<GameObject>,
    castSys: ref<EdgerunnersCastSystem>,
    anchorPos: Vector4,
    inRange: Bool,
    currentTicks: Int32
  ) -> Int32 {
    if !inRange || !IsDefined(player) || !IsDefined(castSys) {
      return 0;
    }
    if castSys.IsGroundSnapActive() || !this.IsStaticTerrainStreamedAtAnchor(player, anchorPos) {
      return 0;
    }
    return currentTicks + 1;
  }

  // Non-destructive cleanup of stale transient actors/pins before starting a new encounter.
  // Preserves all QuestsSystem story facts AND the 5.0 km Ghost Ping mappin.
  private func ResetTransientEncounterState() -> Void {
    this.ClearAfterlifeKiwiPrompt();
    this.ClearGasStationKiwiPrompt();
    this.ClearOzobHangoutPrompt();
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
    this.CleanupLucyApartmentEncounter();
    this.CleanupRebeccaAllFoodsEncounter();
    this.CleanupApartmentRaidEncounter();
    this.CleanupMikoshiGuardsEncounter();
    this.m_mikoshiDoorReentryLocked = false;
    this.CleanupWatsonScavAmbush();
    this.CleanupCorpoPlazaNinjas();
    this.CleanupCorpoPlazaGetawaySuv();
    this.CleanupFaradayEvacEncounter();
    this.CleanupSunsetMotelReunion();
    this.CancelPostTestKiwiDelay();
    this.CancelSunsetMotelWave1Delay();
    this.m_motelHangoutSpawned = false;
    this.m_motelSandwichDropped = false;
    this.m_motelWave1Pending = false;
    this.StopMikoshiMusicIfPlaying(this.GetGameInstance());
    this.m_reginaOpeningSmsCooldownTicks = 0;
    this.UnregisterExitMappin();
    this.UnregisterOptionalLootMappin();
    this.UnregisterAfterlifeKiwiMappin();
    this.UnregisterGasStationKiwiMappin();
    this.UnregisterActWaypointMappin();
    this.UnregisterOzobHangoutMappin();

    let gi: GameInstance = this.GetGameInstance();
    let qsReset: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if IsDefined(qsReset)
      && qsReset.GetFact(EdgerunnersFacts.OzobHangoutStage()) == 3
      && qsReset.GetFact(EdgerunnersFacts.OzobDead()) == 0 {
      qsReset.SetFact(EdgerunnersFacts.OzobHangoutStage(), 2);
    }
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if IsDefined(stateSys) {
      stateSys.CancelTransientEncounterTimers();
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
    this.RestoreCorpoPlazaCrowdDensityIfNeeded();
    this.m_afterlifeKiwiSpawned = false;
    this.m_gasStationAmbushSpawned = false;
    this.m_gasStationAmbushActive = false;
    this.m_gasStationWraithsSpawned = 0;
    this.m_engageRefreshTicks = 0;
    this.m_davidStabilizeAttempted = false;
    this.m_davidCybskelStruggleStage = 0;
    this.m_davidCybskelNextStageTime = 0.0;
    this.m_davidCybskelLastHpPct = 100.0;
    this.m_kiroshiDetected = false;
    this.m_kiroshiNotified = false;
    this.m_hasTrackedLoot = false;
    this.SyncWatchesFromFacts();
  }

  public func CleanupAllEncounters() -> Void {
    this.ClearAfterlifeKiwiPrompt();
    this.ClearGasStationKiwiPrompt();
    this.ClearOzobHangoutPrompt();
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
    this.CleanupLucyApartmentEncounter();
    this.CleanupRebeccaAllFoodsEncounter();
    this.CleanupApartmentRaidEncounter();
    this.CleanupMikoshiGuardsEncounter();
    this.m_mikoshiDoorReentryLocked = false;
    this.CleanupWatsonScavAmbush();
    this.CleanupCorpoPlazaNinjas();
    this.CleanupCorpoPlazaGetawaySuv();
    this.CleanupFaradayEvacEncounter();
    this.CleanupSunsetMotelReunion();
    this.CancelPostTestKiwiDelay();
    this.CancelSunsetMotelWave1Delay();
    this.m_motelHangoutSpawned = false;
    this.m_motelSandwichDropped = false;
    this.m_motelWave1Pending = false;
    this.StopMikoshiMusicIfPlaying(this.GetGameInstance());
    this.m_reginaOpeningSmsCooldownTicks = 0;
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
    this.m_devForceLucyHoodie = false;
    this.m_smasherSeenInPlaza = false;
    this.m_corpoPlazaNeedsRespawn = false;
    this.RestoreCorpoPlazaCrowdDensityIfNeeded();
    this.m_afterlifeKiwiSpawned = false;
    this.m_gasStationAmbushSpawned = false;
    this.m_gasStationAmbushActive = false;
    this.m_gasStationWraithsSpawned = 0;
    this.m_engageRefreshTicks = 0;
    this.m_davidStabilizeAttempted = false;
    this.m_davidCybskelStruggleStage = 0;
    this.m_davidCybskelNextStageTime = 0.0;
    this.m_davidCybskelLastHpPct = 100.0;
    this.m_afterlifeKiwiSpawned = false;
    this.m_kiroshiDetected = false;
    this.m_kiroshiNotified = false;
    this.m_hasTrackedLoot = false;
    this.m_inVendorShop = false;
    this.m_hasLastVendorShopPos = false;
    this.m_lastVendorShopPos = Vector4(0.0, 0.0, 0.0, 1.0);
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
      if this.TryHandleAllFoodsMaelstromSpawnFinished(requestResult) {
        return true;
      }
      if this.TryHandleLucyCorpseSpawnFinished(requestResult) {
        return true;
      }
      if this.TryHandleLucyNetWatchSpawnFinished(requestResult) {
        return true;
      }
      if this.TryHandleMikoshiGuardSpawnFinished(requestResult) {
        return true;
      }
      if this.TryHandleCorpoPlazaNinjaSpawnFinished(requestResult) {
        return true;
      }
      if this.TryHandleScavAmbushSpawnFinished(requestResult) {
        return true;
      }
      if this.TryHandleH10BoxingBotSpawnFinished(requestResult) {
        return true;
      }
      return this.TryHandleAptRaidSpawnFinished(requestResult);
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
    let j: Int32 = 0;
    while j < ArraySize(this.m_corpoPlazaNinjas) {
      if IsDefined(this.m_corpoPlazaNinjas[j]) && Equals(this.m_corpoPlazaNinjas[j].entityID, entityID) {
        return true;
      }
      j += 1;
    }
    let k: Int32 = 0;
    while k < ArraySize(this.m_scavAmbushEnemies) {
      if IsDefined(this.m_scavAmbushEnemies[k]) && Equals(this.m_scavAmbushEnemies[k].entityID, entityID) {
        return true;
      }
      k += 1;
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

  public static func IsTrackedLucyApartmentNetWatchEntity(gi: GameInstance, entityID: EntityID) -> Bool {
    if !EntityID.IsDefined(entityID) {
      return false;
    }
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
    if !IsDefined(encSys) {
      return false;
    }
    return encSys.HasLucyApartmentNetWatchEntity(entityID);
  }

  public const func HasLucyApartmentNetWatchEntity(entityID: EntityID) -> Bool {
    let i: Int32 = 0;
    while i < ArraySize(this.m_lucyNetWatch) {
      if IsDefined(this.m_lucyNetWatch[i]) && Equals(this.m_lucyNetWatch[i].entityID, entityID) {
        return true;
      }
      i += 1;
    }
    return false;
  }

  public static func IsTrackedAptMaxTacEntity(gi: GameInstance, entityID: EntityID) -> Bool {
    if !EntityID.IsDefined(entityID) {
      return false;
    }
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
    if !IsDefined(encSys) {
      return false;
    }
    return encSys.HasAptMaxTacEntity(entityID);
  }

  public const func HasAptMaxTacEntity(entityID: EntityID) -> Bool {
    let i: Int32 = 0;
    while i < ArraySize(this.m_aptRaidMaxTac) {
      if IsDefined(this.m_aptRaidMaxTac[i]) && Equals(this.m_aptRaidMaxTac[i].entityID, entityID) {
        return true;
      }
      i += 1;
    }
    return false;
  }

  public static func IsTrackedMikoshiGuardEntity(gi: GameInstance, entityID: EntityID) -> Bool {
    if !EntityID.IsDefined(entityID) {
      return false;
    }
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
    if !IsDefined(encSys) {
      return false;
    }
    return encSys.HasMikoshiGuardEntity(entityID);
  }

  public const func HasMikoshiGuardEntity(entityID: EntityID) -> Bool {
    let i: Int32 = 0;
    while i < ArraySize(this.m_mikoshiGuards) {
      if IsDefined(this.m_mikoshiGuards[i]) && Equals(this.m_mikoshiGuards[i].entityID, entityID) {
        return true;
      }
      i += 1;
    }
    return false;
  }

  public static func GetMikoshiGuardDamageMultiplier(gi: GameInstance, entityID: EntityID) -> Float {
    if !EntityID.IsDefined(entityID) {
      return 1.0;
    }
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
    if !IsDefined(encSys) || !encSys.HasMikoshiGuardEntity(entityID) {
      return 1.0;
    }
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if !IsDefined(qs)
      || qs.GetFact(EdgerunnersFacts.MikoshiFirstDone()) < 1
      || qs.GetFact(EdgerunnersFacts.FirstEscapePhase()) >= 1 {
      return 1.0;
    }
    return EdgerunnersConfig.MikoshiRaidDamageMultiplier();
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
    let ni: Int32 = 0;
    while ni < ArraySize(this.m_corpoPlazaNinjas) {
      let ne: ref<EdgerunnersWaveEnemy> = this.m_corpoPlazaNinjas[ni];
      if IsDefined(ne) && IsDefined(ne.puppet) && !ne.puppet.IsDead() && !ScriptedPuppet.IsDefeated(ne.puppet) {
        ArrayPush(enemies, ne.puppet);
      }
      ni += 1;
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
        if IsDefined(cand)
          && !cand.IsDead()
          && !ScriptedPuppet.IsDefeated(cand)
          && !this.IsPuppetMountedInGetawaySuv(gi, cand)
          && !this.IsPuppetReservedInGetawaySuv(cand) {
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
    if this.TryHandleH10BoxingBotDespawn(entityID) {
      return true;
    }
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
    let lc: Int32 = 0;
    while lc < ArraySize(this.m_lucyCorpses) {
      if Equals(this.m_lucyCorpses[lc], entityID) {
        ArrayErase(this.m_lucyCorpses, lc);
        return true;
      }
      lc += 1;
    }
    let lnw: Int32 = 0;
    while lnw < ArraySize(this.m_lucyNetWatch) {
      if IsDefined(this.m_lucyNetWatch[lnw]) && Equals(this.m_lucyNetWatch[lnw].entityID, entityID) {
        ArrayErase(this.m_lucyNetWatch, lnw);
        return true;
      }
      lnw += 1;
    }
    let amt: Int32 = 0;
    while amt < ArraySize(this.m_aptRaidMaxTac) {
      if IsDefined(this.m_aptRaidMaxTac[amt]) && Equals(this.m_aptRaidMaxTac[amt].entityID, entityID) {
        ArrayErase(this.m_aptRaidMaxTac, amt);
        return true;
      }
      amt += 1;
    }
    let mg: Int32 = 0;
    while mg < ArraySize(this.m_mikoshiGuards) {
      if IsDefined(this.m_mikoshiGuards[mg]) && Equals(this.m_mikoshiGuards[mg].entityID, entityID) {
        ArrayErase(this.m_mikoshiGuards, mg);
        return true;
      }
      mg += 1;
    }
    let afc: Int32 = 0;
    while afc < ArraySize(this.m_allFoodsCorpses) {
      if Equals(this.m_allFoodsCorpses[afc], entityID) {
        ArrayErase(this.m_allFoodsCorpses, afc);
        return true;
      }
      afc += 1;
    }
    let afm: Int32 = 0;
    while afm < ArraySize(this.m_allFoodsMaelstrom) {
      if IsDefined(this.m_allFoodsMaelstrom[afm]) && Equals(this.m_allFoodsMaelstrom[afm].entityID, entityID) {
        ArrayErase(this.m_allFoodsMaelstrom, afm);
        return true;
      }
      afm += 1;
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
    // Always keep monitor alive while V is in-world so V's apartment & vendor shop safe-zone bypass tick unconditionally.
    let keepRunning: Bool = true;
    this.TickOzobRomance(gi, player, vPos, qs, castSys, fb);
    this.TickStevePostQ204(gi, vPos, qs, castSys);
    this.TickApartmentSystem(gi, player, vPos, fb);
    this.TickVendorShopSafeZoneBypass(gi, player, vPos);

    // Epilogue opt-out (q203 Mr. Blue Eyes / q204 Johnny Bus) Tier1-settled free-roam restoration watch.
    if IsDefined(fb) && qs.GetFact(EdgerunnersFacts.EpilogueFreeroamRestored()) == 0 {
      let q203Opt: Int32 = qs.GetFact(EdgerunnersFacts.Q203OptOut());
      let q204Opt: Int32 = qs.GetFact(EdgerunnersFacts.Q204OptOut());
      if q203Opt >= 1 || q204Opt >= 1 {
        fb.StartEpilogueOptOutRestorePoll(q204Opt >= 1);
      }
    }
    if qs.GetFact(EdgerunnersFacts.Q203OptOut()) >= 2
      && qs.GetFact(EdgerunnersFacts.Q203LeftAfterlife()) == 0
      && !this.IsPlayerInAfterlife() {
      qs.SetFact(EdgerunnersFacts.Q203LeftAfterlife(), 1);
      FTLog("[Edgerunners2076:Encounter] OnEncounterMonitorTick: V exited Afterlife after q203 opt-out; set edgerunners_q203_left_afterlife = 1.");
    }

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
        this.m_badlandsNeedsRespawn = !this.IsCorpoPlazaComplete(qs);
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
            if this.m_motelHangoutSpawned
              && qs.GetFact(EdgerunnersFacts.OzobDead()) == 0
              && qs.GetFact(n"mq025_ozob_exploded") == 0 {
              qs.SetFact(EdgerunnersFacts.OzobMotelSurvived(), 1);
            }
            if IsDefined(fb) {
              let mitchClear: ref<NPCPuppet> = IsDefined(castSys) ? castSys.GetLivePuppetForRole(EdgerunnersCastRole.Mitch) : null;
              if IsDefined(mitchClear) && !mitchClear.IsDead() && !ScriptedPuppet.IsDefeated(mitchClear) {
                fb.PlayWave2VoiceLine("Mitch", n"Edgerunners2076_VO_mitch_002", "That's the last of 'em. Get to Corpo Plaza, V—we'll hold the dust here.", "er2076_054", 4.8);
              } else {
                fb.ShowOnscreenMessage("Arasaka, MaxTac & NetWatch neutralized", 4.0);
              }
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
      if qs.GetFact(EdgerunnersFacts.BadlandsGauntletCleared()) == 1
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
        if this.m_motelHangoutSpawned
          && qs.GetFact(EdgerunnersFacts.OzobDead()) == 0
          && qs.GetFact(n"mq025_ozob_exploded") == 0 {
          qs.SetFact(EdgerunnersFacts.OzobMotelSurvived(), 1);
        }
        stateSys.CompleteBadlandsExtraction();
      }
    } else if this.m_hasExitMappin {
      this.UnregisterExitMappin();
      if this.m_badlandsWave == 4 {
        this.m_badlandsWave = 0;
      }
    }

    // C. In-World Downed Ally Rescue (<= 3.2m proximity to live downed Mitch)
    if IsDefined(mortSys) && IsDefined(castSys) {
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

      // Self-heal missing David/Smasher during active Corpo Plaza (e.g. post-reload PreventionSpawnSystem drop or wall-facing offset).
      let needDavidHeal: Bool = qs.GetFact(EdgerunnersFacts.DavidDead()) == 0
        && !IsDefined(liveDavid);
      let needSmasherHeal: Bool = !this.m_corpoPlazaUsesNinjas
        && qs.GetFact(EdgerunnersFacts.SmasherDefeated()) == 0
        && qs.GetFact(n"q116_smasher_defeated") == 0
        && !IsDefined(smasher);
      if needDavidHeal || needSmasherHeal {
        this.m_corpoPlazaMissingBossTicks += 1;
        if this.m_corpoPlazaMissingBossTicks >= 10 && this.m_corpoPlazaBossRespawnAttempts < 4 {
          this.m_corpoPlazaMissingBossTicks = 0;
          this.m_corpoPlazaBossRespawnAttempts += 1;
          let healCenter: Vector4 = EdgerunnersConfig.CorpoPlazaCenterPosition();
          let healDavidPos: Vector4 = this.MakeGroundPos(healCenter.X - 4.0, healCenter.Y + 4.0, healCenter.Z);
          let healSmasherPos: Vector4 = this.MakeGroundPos(healCenter.X + 6.0, healCenter.Y - 6.0, healCenter.Z);
          if needDavidHeal {
            castSys.DespawnCastRole(EdgerunnersCastRole.David);
            castSys.SetNextDavidHealthPercent(MaxF(10.0, this.m_davidCybskelLastHpPct));
            castSys.SpawnCastMemberAt(EdgerunnersCastRole.David, healDavidPos, healSmasherPos, false);
          }
          if needSmasherHeal {
            castSys.DespawnCastRole(EdgerunnersCastRole.Smasher);
            castSys.SetNextSmasherHealthPercent(this.ComputeSmasherStartingHealthPercent());
            castSys.SpawnCastMemberAt(EdgerunnersCastRole.Smasher, healSmasherPos, healDavidPos, true);
          }
          FTLog(s"[Edgerunners2076] Corpo Plaza boss self-heal attempt \(this.m_corpoPlazaBossRespawnAttempts)/4 (david=\(needDavidHeal) smasher=\(needSmasherHeal)).");
        }
      } else {
        this.m_corpoPlazaMissingBossTicks = 0;
      }

      if qs.GetFact(EdgerunnersFacts.OverridePickedUp()) == 1 {
        this.ApplyLimiterOverrideBuffs(player, liveDavid);
      }

      if !this.m_corpoPlazaUsesNinjas && this.m_davidCybskelStruggleStage >= 1 {
        this.TickCorpoPlazaDavidCybskelStruggle(gi, liveDavid, smasher, fb);
      }

      if qs.GetFact(EdgerunnersFacts.DavidStabilized()) == 0
        && qs.GetFact(EdgerunnersFacts.DavidDead()) == 0
        && !this.m_davidStabilizeAttempted {
        let closeToDavid: Bool = IsDefined(liveDavid) && !liveDavid.IsDead() && Vector4.Distance(vPos, liveDavid.GetWorldPosition()) <= 2.8;
        if closeToDavid {
          this.m_davidStabilizeAttempted = true;
          if stateSys.RequestDavidStabilization() && IsDefined(fb) {
            fb.PlayWave2VoiceLine("David", n"Edgerunners2076_VO_david_006", "Whoa... static's clearing! Thanks, V—let's finish Smasher!", "er2076_030", 4.2);
          }
        }
      }

      let smasherDown: Bool = false;
      if this.m_corpoPlazaUsesNinjas {
        if this.m_corpoPlazaNinjasSpawnedCount > 0 {
          this.m_smasherSeenInPlaza = true;
        }
        if this.m_corpoPlazaNinjasSpawnedCount > 0
          && ArraySize(this.m_pendingCorpoNinjaRequests) == 0
          && this.CountAliveCorpoPlazaNinjas() == 0 {
          smasherDown = true;
        }
      } else {
        let smasherHpPct: Float = castSys.GetLiveSmasherHealthPercent();
        smasherDown = qs.GetFact(EdgerunnersFacts.SmasherDefeated()) == 1;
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
      }

      let davidDeadNow: Bool = qs.GetFact(EdgerunnersFacts.DavidDead()) == 1
        || (IsDefined(liveDavid) && liveDavid.IsDead());

      if smasherDown {
        this.RecoverDavidFromCybskelStruggle(gi, liveDavid, castSys);
        if !this.m_corpoVictoryVoPlayed && qs.GetFact(EdgerunnersFacts.RebeccaDead()) == 0 && IsDefined(fb) {
          this.m_corpoVictoryVoPlayed = true;
          this.m_corpoVictoryVoTime = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
          fb.PlayWave2VoiceLine("Rebecca", n"Edgerunners2076_VO_rebecca_005", "WOO! Eat shit, tin can! David, we're still breathing!", "er2076_040", 5.4);
        }
        this.RemoveLimiterOverrideBuffs();
        this.ReleaseActiveMissionLock();
        this.m_corpoPlazaActive = false;
        this.m_smasherSeenInPlaza = false;
        this.m_corpoPlazaNeedsRespawn = false;
        this.m_corpoPlazaUsesNinjas = false;
        this.m_davidCybskelStruggleStage = 0;
        this.m_davidCybskelNextStageTime = 0.0;
        this.RestoreCorpoPlazaCrowdDensityIfNeeded();
        this.CleanupCorpoPlazaNinjas();
        stateSys.RecordSmasherDefeated();
        this.SyncEdgerunnersJournalStage();
        if this.m_getawaySuvState == 5 {
          this.OnGetawaySuvDestroyed();
        } else if this.m_getawaySuvState == 2 || this.m_getawaySuvState == 3 {
          let driverWin: ref<NPCPuppet> = this.ResolveLiveGetawayDriver(castSys);
          if !this.HasAnyLivingEdgerunnersCrew(qs, castSys) {
            qs.SetFact(EdgerunnersFacts.CrewArrivedMotel(), 1);
            this.CleanupCorpoPlazaGetawaySuv();
          } else if this.AreAllLivingCrewMountedInSuv(castSys)
            && IsDefined(driverWin)
            && IsDefined(this.m_getawaySuv)
            && !this.m_getawaySuv.IsDestroyed() {
            this.DispatchGetawaySuvDriveOff(EngineTime.ToFloat(GameInstance.GetSimTime(gi)));
          } else {
            this.BeginCorpoPlazaGetawayBoarding();
          }
        } else if this.m_getawaySuvState == 0 && !this.HasAnyLivingEdgerunnersCrew(qs, castSys) {
          qs.SetFact(EdgerunnersFacts.CrewArrivedMotel(), 1);
        }
      } else if davidDeadNow {
        this.m_davidCybskelStruggleStage = 0;
        this.m_davidCybskelNextStageTime = 0.0;
        if qs.GetFact(EdgerunnersFacts.DavidDead()) == 0 {
          stateSys.RecordDavidDeath();
        }
        castSys.DespawnCastRole(EdgerunnersCastRole.Smasher);
        this.CleanupCorpoPlazaNinjas();
        this.RemoveLimiterOverrideBuffs();
        this.ReleaseActiveMissionLock();
        this.m_corpoPlazaActive = false;
        this.m_smasherSeenInPlaza = false;
        this.m_corpoPlazaNeedsRespawn = false;
        this.m_corpoPlazaUsesNinjas = false;
        this.RestoreCorpoPlazaCrowdDensityIfNeeded();
        stateSys.RecordCorpoPlazaResolved();
        this.SyncEdgerunnersJournalStage();
        if this.m_getawaySuvState == 5 {
          this.OnGetawaySuvDestroyed();
        } else if !this.HasAnyLivingEdgerunnersCrew(qs, castSys) {
          qs.SetFact(EdgerunnersFacts.CrewArrivedMotel(), 1);
          this.CleanupCorpoPlazaGetawaySuv();
        } else if IsDefined(this.m_getawaySuv) && !this.m_getawaySuv.IsDestroyed() {
          let driverFail: ref<NPCPuppet> = this.ResolveLiveGetawayDriver(castSys);
          if IsDefined(driverFail) && this.AreAllLivingCrewMountedInSuv(castSys) {
            this.DispatchGetawaySuvDriveOff(EngineTime.ToFloat(GameInstance.GetSimTime(gi)));
          } else {
            this.BeginCorpoPlazaGetawayBoarding();
          }
        } else if this.m_getawaySuvState != 1 {
          this.BeginPostFightFallbackExtraction(qs, castSys);
        }
      } else if this.m_smasherSeenInPlaza && Vector4.Distance(vPos, this.m_corpoPlazaCenter) > 120.0 {
        this.RemoveLimiterOverrideBuffs();
        this.ReleaseActiveMissionLock();
        this.CleanupCorpoPlazaNinjas();
        this.CleanupCorpoPlazaGetawaySuv();
        castSys.DespawnAllCast();
        this.m_corpoPlazaActive = false;
        this.m_smasherSeenInPlaza = false;
        this.m_corpoPlazaNeedsRespawn = true;
        this.m_corpoPlazaUsesNinjas = false;
        this.m_davidCybskelStruggleStage = 0;
        this.m_davidCybskelNextStageTime = 0.0;
        this.RestoreCorpoPlazaCrowdDensityIfNeeded();
        this.RefreshWorldProgressionWatches();
      } else {
        this.TickCorpoPlazaTrafficSweep(gi, player, castSys);
      }
    }

    // D-ext. Bidirectional Smasher sync (Mikoshi -> Mod), Watson 6-Scav test, 1-day post-test delay,
    // Sunset Motel sandwich visibility/hide, and Corpo Plaza Falco Getaway SUV extraction.
    if qs.GetFact(n"q116_smasher_defeated") >= 1 && qs.GetFact(EdgerunnersFacts.SmasherDefeated()) == 0 {
      stateSys.RecordSmasherDeadGlobally();
    }
    if this.TickWatsonScavAmbush(vPos, player, qs, stateSys, fb) {
      keepRunning = true;
    }
    if this.TickPostTestDelay(gi, qs, stateSys) {
      keepRunning = true;
    }
    if this.TickSunsetMotelSandwichRig(vPos, qs) {
      keepRunning = true;
    }
    if this.TickCorpoPlazaGetawaySuv(vPos, player, qs, castSys) {
      keepRunning = true;
    }
    if this.TickFaradayEvacEncounter(vPos, player, qs, stateSys) {
      keepRunning = true;
    }
    if this.TickSunsetMotelReunion(vPos, player, qs, stateSys, castSys) {
      keepRunning = true;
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

    // Shared stagger cooldown for simultaneous Regina opening SMS alerts (1.0s = 2 monitor ticks).
    if this.m_reginaOpeningSmsCooldownTicks > 0 {
      this.m_reginaOpeningSmsCooldownTicks -= 1;
    }

    // D0a. Pre-Afterlife Arroyo West Maine Cyberpsycho Sighting
    if this.TickMainePsychoEncounter(vPos, player, qs, stateSys, castSys) {
      keepRunning = true;
    }

    // D0a2. Pre-Afterlife Japantown Lucy Fake Cyberpsycho Sighting
    if this.TickLucyApartmentEncounter(vPos, player, qs, stateSys, castSys, fb) {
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
    if IsDefined(stateSys)
      && stateSys.IsKiwiQuestUnlocked()
      && qs.GetFact(EdgerunnersFacts.HoneypotExposed()) == 0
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
      if this.m_afterlifeKiwiSpawned {
        if this.m_gasStationAmbushSpawned
          || this.m_gasStationAmbushActive
          || qs.GetFact(EdgerunnersFacts.KiwiSaved()) == 1
          || qs.GetFact(EdgerunnersFacts.KiwiGasStationActive()) == 1 {
          this.m_afterlifeKiwiSpawned = false;
        } else if !this.IsPlayerInAfterlife() {
          if IsDefined(castSys) {
            castSys.DespawnCastRole(EdgerunnersCastRole.Kiwi);
          }
          this.m_afterlifeKiwiSpawned = false;
        } else {
          keepRunning = true;
        }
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
    let plazaCompleteD2: Bool = this.IsCorpoPlazaComplete(qs);
    if plazaCompleteD2 {
      this.m_badlandsNeedsRespawn = false;
      this.m_corpoPlazaNeedsRespawn = false;
    }
    let corpoPlazaEligibleD2: Bool = !plazaCompleteD2
      && !this.m_corpoPlazaActive
      && qs.GetFact(EdgerunnersFacts.DavidDead()) == 0
      && (qs.GetFact(EdgerunnersFacts.SmasherAttempted()) == 0 || this.m_corpoPlazaNeedsRespawn)
      && (qs.GetFact(EdgerunnersFacts.BadlandsGauntletCleared()) == 1
        || qs.GetFact(EdgerunnersFacts.ExtractionOutcome()) == 1
        || qs.GetFact(EdgerunnersFacts.ExtractionOutcome()) == 2
        || qs.GetFact(EdgerunnersFacts.PostTestKiwiApologySent()) == 1
        || qs.GetFact(EdgerunnersFacts.KiwiGasStationActive()) == 1
        || this.m_corpoPlazaNeedsRespawn);
    if corpoPlazaEligibleD2 {
      keepRunning = true;
      if Equals(this.m_pendingLaunchKind, EdgerunnersPendingLaunchKind.None)
        && Vector4.Distance2D(vPos, EdgerunnersConfig.CorpoPlazaCenterPosition()) <= 65.0 {
        this.m_corpoPlazaNeedsRespawn = false;
        this.UnregisterActWaypointMappin();
        if this.IsStaticTerrainStreamedAtPlayer(player) {
          this.LaunchCorpoPlazaEncounterNow();
        } else {
          this.QueuePendingLaunch(EdgerunnersPendingLaunchKind.CorpoPlaza);
        }
      }
    }
    if this.m_badlandsNeedsRespawn
      && !plazaCompleteD2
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
    if !plazaCompleteD2
      && (qs.GetFact(EdgerunnersFacts.PostTestKiwiApologySent()) == 1
      || (qs.GetFact(EdgerunnersFacts.HoneypotExposed()) == 1 && qs.GetFact(EdgerunnersFacts.ScavTestDone()) == 1))
      && qs.GetFact(EdgerunnersFacts.BadlandsGauntletCleared()) == 0
      && qs.GetFact(EdgerunnersFacts.SmasherAttempted()) == 0
      && this.m_badlandsWave == 0
      && !this.m_corpoPlazaActive
      && Equals(this.m_pendingLaunchKind, EdgerunnersPendingLaunchKind.None)
      && distBadlands <= EdgerunnersConfig.BadlandsArrivalTriggerRadius() {
      this.UnregisterActWaypointMappin();
      this.StartBadlandsDoubleGauntlet();
    }
    this.SyncAllActiveNativeQuestMappinPositions();
    if this.m_hasActWaypointMappin {
      if this.HasActiveNativeJournalPinPosition() {
        this.UnregisterActWaypointMappin();
      }
      keepRunning = true;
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
        && !this.m_mikoshiDoorReentryLocked
        && !this.m_corpoPlazaActive
        && !VehicleComponent.IsMountedToVehicle(gi, player.GetEntityID()) {
        if vPos.X >= -1454.0 && vPos.X <= -1437.0
          && vPos.Y >= 103.0 && vPos.Y <= 128.0
          && vPos.Z >= 11.0 && vPos.Z <= 21.0 {
          this.TriggerDirectReaperAssault();
        }
      }
    }

    if this.m_mikoshiDoorReentryLocked {
      keepRunning = true;
      if !EdgerunnersConfig.IsInsideArasakaReentryHysteresisBox(vPos) {
        this.m_mikoshiDoorReentryLocked = false;
        FTLog("[Edgerunners2076] Cleared Arasaka Tower front-door re-entry hysteresis latch.");
      }
    }

    if this.NeedsMikoshiMonitorActive(qs) {
      keepRunning = true;
      if this.NeedsMikoshiDoorFallback(qs) {
        this.TryOpenMikoshiDoorsFallback(gi, player);
      }
    }

    this.TickMikoshiMusic(gi, qs, player);
    if this.m_mikoshiMusicPlaying {
      keepRunning = true;
    }
    if IsDefined(qs) && IsDefined(player)
      && qs.GetFact(EdgerunnersFacts.MikoshiFirstDone()) == 0
      && qs.GetFact(EdgerunnersFacts.FirstEscapePhase()) == 0
      && qs.GetFact(EdgerunnersFacts.Q116CyberspaceActive()) == 0 {
      let fbSnap: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
      if IsDefined(fbSnap) {
        fbSnap.SnapshotPlayerWeaponLoadout(player);
      }
    }
    this.TickMikoshiVanEscape(gi, qs, player);
    if this.m_repeatRaidOp55n1SettlePending {
      if IsDefined(qs) && qs.GetFact(EdgerunnersFacts.ReaperRaidExtractDone()) >= 2 {
        this.m_repeatRaidOp55n1SettlePending = false;
        this.RespawnNocturneOp55N1AfterRepeatRaid(gi, qs, false);
      } else {
        keepRunning = true;
      }
    }
    this.TickMikoshiGuards(gi, qs, player);
    if this.m_mikoshiGuardsSpawnedThisVisit
      || ArraySize(this.m_pendingMikoshiGuardRequests) > 0
      || ArraySize(this.m_mikoshiGuards) > 0
      || this.m_mikoshiVanEscapePending
      || this.m_h10BoxingSparActive
      || qs.GetFact(EdgerunnersFacts.MikoshiRaidPhase()) >= 1
      || qs.GetFact(EdgerunnersFacts.FirstEscapePhase()) >= 1
      || qs.GetFact(EdgerunnersFacts.MikoshiChoicePending()) >= 1
      || qs.GetFact(EdgerunnersFacts.Q116CyberspaceActive()) >= 1 {
      keepRunning = true;
    }

    if IsDefined(qs) && qs.GetFact(EdgerunnersFacts.MikoshiFirstDone()) >= 1 {
      let nowSweep: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
      if nowSweep - this.m_lastJohnnyQuestSweepSimTime >= 10.0 {
        this.m_lastJohnnyQuestSweepSimTime = nowSweep;
        let stateSysSweep: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
        if IsDefined(stateSysSweep) {
          stateSysSweep.DisableUncompletedJohnnyQuests();
        }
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
    if !IsDefined(qs) {
      return false;
    }
    if qs.GetFact(EdgerunnersFacts.MikoshiRaidPhase()) >= 1
      || qs.GetFact(EdgerunnersFacts.FirstEscapePhase()) >= 1
      || qs.GetFact(EdgerunnersFacts.Q116CyberspaceActive()) >= 1 {
      return true;
    }
    return qs.GetFact(EdgerunnersFacts.SmasherDefeated()) == 1
      && qs.GetFact(n"q115_done") == 0
      && qs.GetFact(n"q115_did_it_solo") == 0
      && (qs.GetFact(n"q116_smasher_defeated") == 1
        || qs.GetFact(EdgerunnersFacts.TriggerDirectReaper()) >= 1);
  }

  private const func IsMikoshiObjectiveActive(gi: GameInstance) -> Bool {
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    if !IsDefined(jm) {
      return false;
    }
    let accessEntry: wref<JournalEntry> = jm.GetEntryByString("quests/meta/09_solo/404/03_get_to_access", "gameJournalQuestObjective");
    if IsDefined(accessEntry) && Equals(jm.GetEntryState(accessEntry), gameJournalEntryState.Active) {
      return true;
    }
    let jackInEntry: wref<JournalEntry> = jm.GetEntryByString("quests/meta/09_solo/404/04_jack_in", "gameJournalQuestObjective");
    if IsDefined(jackInEntry) && Equals(jm.GetEntryState(jackInEntry), gameJournalEntryState.Active) {
      return true;
    }
    return false;
  }

  private func SuppressConflictingMikoshiMusic(audioSys: ref<AudioSystem>) -> Void {
    if !IsDefined(audioSys) {
      return;
    }
    audioSys.Play(n"mus_q115_going_solo_adam_smasher_STOP");
    audioSys.Play(n"mus_q115_inside_mikoshi_02_STOP");
    audioSys.Play(n"mus_no_exploration_music_STOP");
    audioSys.Play(n"mus_ow_arasaka_STOP");
  }

  private func StopMikoshiMusicIfPlaying(gi: GameInstance) -> Void {
    if !this.m_mikoshiMusicPlaying && !this.m_mikoshiMusicDevOverride {
      return;
    }
    if GameInstance.IsValid(gi) {
      let audioSys: ref<AudioSystem> = GameInstance.GetAudioSystem(gi);
      if IsDefined(audioSys) {
        audioSys.Play(n"mus_q115_mikoshi_STOP");
      }
    }
    this.m_mikoshiMusicPlaying = false;
    this.m_mikoshiMusicDevOverride = false;
    this.m_mikoshiMusicStartSimTime = 0.0;
    this.m_mikoshiMusicSuppressTicks = 0;
    FTLog("[Edgerunners2076] Mikoshi music stopped (mus_q115_mikoshi_STOP).");
  }

  private func TickMikoshiMusic(gi: GameInstance, qs: ref<QuestsSystem>, player: ref<GameObject>) -> Void {
    let inMikoshi: Bool = false;
    if IsDefined(player) && IsDefined(qs) {
      let firstEscPhase: Int32 = qs.GetFact(EdgerunnersFacts.FirstEscapePhase());
      if firstEscPhase >= 1 {
        inMikoshi = (firstEscPhase == 3 || firstEscPhase == 4);
      } else if qs.GetFact(n"q115_done") == 0 && qs.GetFact(n"q115_did_it_solo") == 0 {
        let vPos: Vector4 = player.GetWorldPosition();
        let raidPhase: Int32 = qs.GetFact(EdgerunnersFacts.MikoshiRaidPhase());
        if (this.IsPlayerInArasakaTowerNest(gi) && vPos.Z <= -15.0)
          || (vPos.X >= -1324.0 && this.IsMikoshiObjectiveActive(gi))
          || raidPhase == 4 {
          inMikoshi = true;
        }
      }
    }

    if inMikoshi {
      if !this.m_mikoshiMusicPlaying {
        let audioSys: ref<AudioSystem> = GameInstance.GetAudioSystem(gi);
        if IsDefined(audioSys) {
          this.SuppressConflictingMikoshiMusic(audioSys);
          audioSys.Play(n"mus_q115_mikoshi_START");
          this.m_mikoshiMusicPlaying = true;
          this.m_mikoshiMusicDevOverride = false;
          this.m_mikoshiMusicStartSimTime = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
          this.m_mikoshiMusicSuppressTicks = 0;
          FTLog("[Edgerunners2076] Mikoshi music started (mus_q115_mikoshi_START).");
        }
      }
    } else if this.m_mikoshiMusicPlaying && !this.m_mikoshiMusicDevOverride {
      let audioSys: ref<AudioSystem> = GameInstance.GetAudioSystem(gi);
      if IsDefined(audioSys) {
        audioSys.Play(n"mus_q115_mikoshi_STOP");
      }
      this.m_mikoshiMusicPlaying = false;
      this.m_mikoshiMusicStartSimTime = 0.0;
      this.m_mikoshiMusicSuppressTicks = 0;
      FTLog("[Edgerunners2076] Mikoshi music stopped (exited Mikoshi / q115 resolved).");
      return;
    }

    if this.m_mikoshiMusicPlaying {
      this.m_mikoshiMusicSuppressTicks += 1;
      if this.m_mikoshiMusicSuppressTicks >= 4 {
        this.m_mikoshiMusicSuppressTicks = 0;
        let audioSys: ref<AudioSystem> = GameInstance.GetAudioSystem(gi);
        this.SuppressConflictingMikoshiMusic(audioSys);
      }

      let nowSim: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
      if this.m_mikoshiMusicStartSimTime > 0.0 && (nowSim - this.m_mikoshiMusicStartSimTime) >= 481.0 {
        let audioSys: ref<AudioSystem> = GameInstance.GetAudioSystem(gi);
        if IsDefined(audioSys) {
          this.SuppressConflictingMikoshiMusic(audioSys);
          audioSys.Play(n"mus_q115_mikoshi_START");
          this.m_mikoshiMusicStartSimTime = nowSim;
          this.m_mikoshiMusicSuppressTicks = 0;
          FTLog("[Edgerunners2076] Mikoshi music looped seamlessly (mus_q115_mikoshi_START).");
        }
      }
    }
  }

  public const func IsMikoshiMusicPlaying() -> Bool {
    return this.m_mikoshiMusicPlaying;
  }

  public func DevToggleMikoshiMusic() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if this.m_mikoshiMusicPlaying {
      this.StopMikoshiMusicIfPlaying(gi);
      if IsDefined(fb) {
        fb.ShowOnscreenMessage("Mikoshi Music: STOPPED", 3.0);
      }
      return;
    }

    let audioSys: ref<AudioSystem> = GameInstance.GetAudioSystem(gi);
    if !IsDefined(audioSys) {
      if IsDefined(fb) {
        fb.ShowOnscreenMessage("Mikoshi Music: AudioSystem unavailable", 3.0);
      }
      return;
    }
    this.SuppressConflictingMikoshiMusic(audioSys);
    audioSys.Play(n"mus_q115_mikoshi_START");
    this.m_mikoshiMusicPlaying = true;
    this.m_mikoshiMusicDevOverride = true;
    this.m_mikoshiMusicStartSimTime = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    this.m_mikoshiMusicSuppressTicks = 0;
    if IsDefined(fb) {
      fb.ShowOnscreenMessage("Mikoshi Music: PLAYING (mus_q115_mikoshi_START)", 3.0);
    }
    FTLog("[Edgerunners2076] DevToggleMikoshiMusic: started mus_q115_mikoshi_START (dev override active).");
  }

  private func TickMikoshiGuards(gi: GameInstance, qs: ref<QuestsSystem>, player: ref<GameObject>) -> Void {
    if IsDefined(qs) && qs.GetFact(EdgerunnersFacts.MikoshiChoicePending()) == 1 && qs.GetFact(EdgerunnersFacts.MikoshiChoice()) == 0 {
      this.ClearScrollableDialogHub(207604);
      this.ClearScrollableDialogHub(207605);
      this.ClearScrollableDialogHub(207606);
      this.ShowMikoshiChoicePrompt();
      return;
    }
    this.ClearScrollableDialogHub(207608);
    let firstEscPhase: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.FirstEscapePhase()) : 0;
    if firstEscPhase >= 2 && firstEscPhase <= 5 {
      this.TickMikoshiFirstEscape(gi, qs, player, firstEscPhase);
      return;
    }
    if firstEscPhase == 1 || firstEscPhase >= 6 {
      this.ClearScrollableDialogHub(207604);
      this.ClearScrollableDialogHub(207605);
      this.ClearScrollableDialogHub(207606);
      this.ClearMikoshiObjectivePin();
      return;
    }
    if IsDefined(qs) && qs.GetFact(EdgerunnersFacts.MikoshiFirstDone()) >= 1 {
      this.TickMikoshiRepeatRaid(gi, qs, player);
      return;
    }

    let inNest: Bool = IsDefined(player) && this.IsPlayerInArasakaTowerNest(gi);
    let q115Active: Bool = IsDefined(qs)
      && qs.GetFact(n"q115_done") == 0
      && qs.GetFact(n"q115_did_it_solo") == 0;

    if !inNest || !q115Active {
      if this.m_mikoshiGuardsSpawnedThisVisit
        || ArraySize(this.m_pendingMikoshiGuardRequests) > 0
        || ArraySize(this.m_mikoshiGuards) > 0 {
        this.CleanupMikoshiGuardsEncounter();
      }
      return;
    }

    let vPos: Vector4 = player.GetWorldPosition();
    let guardsEligible: Bool = qs.GetFact(EdgerunnersFacts.SmasherDefeated()) == 1
      && qs.GetFact(n"q116_smasher_defeated") == 1
      && vPos.Z <= -15.0;

    if !guardsEligible {
      return;
    }

    if !this.m_mikoshiGuardsSpawnedThisVisit {
      if this.SpawnMikoshiGuards(gi) {
        this.m_mikoshiGuardsSpawnedThisVisit = true;
      }
      return;
    }

    if ArraySize(this.m_mikoshiGuards) == 0 {
      return;
    }

    this.TickMikoshiGuardAggro(gi, player, vPos);
  }

  private func TickMikoshiGuardAggro(gi: GameInstance, player: ref<GameObject>, vPos: Vector4) -> Void {
    if ArraySize(this.m_mikoshiGuards) == 0 || !IsDefined(player) {
      return;
    }
    if !this.m_mikoshiGuardsAggroed {
      let senseMgr: ref<SenseManager> = GameInstance.GetSenseManager(gi);
      let sps: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(gi);
      let playerID: EntityID = player.GetEntityID();
      let playerEye: Vector4 = vPos;
      playerEye.Z += 1.6;

      let triggered: Bool = false;
      let i: Int32 = 0;
      while i < ArraySize(this.m_mikoshiGuards) {
        let rec: ref<EdgerunnersWaveEnemy> = this.m_mikoshiGuards[i];
        if IsDefined(rec) && IsDefined(rec.puppet) && !rec.puppet.IsDead() && !ScriptedPuppet.IsDefeated(rec.puppet) {
          let guard: ref<NPCPuppet> = rec.puppet;
          let guardID: EntityID = guard.GetEntityID();
          let guardPos: Vector4 = guard.GetWorldPosition();
          let guardEye: Vector4 = guardPos;
          guardEye.Z += 1.6;

          let seesPlayer: Bool = IsDefined(senseMgr)
            && (senseMgr.IsObjectVisible(guardID, playerID)
              || senseMgr.IsPositionVisible(guardEye, playerEye, true));
          let closeRange: Bool = Vector4.Distance(guardPos, vPos) <= 25.0;
          let damaged: Bool = IsDefined(sps)
            && sps.GetStatPoolValue(Cast<StatsObjectID>(guardID), gamedataStatPoolType.Health, true) < 99.5;
          let inCombat: Bool = Equals(guard.GetHighLevelStateFromBlackboard(), gamedataNPCHighLevelState.Combat);
          if seesPlayer || closeRange || damaged || inCombat {
            triggered = true;
            break;
          }
        }
        i += 1;
      }

      if triggered {
        this.m_mikoshiGuardsAggroed = true;
        this.m_mikoshiGuardCombatRefreshTicks = 0;
        this.AggroAllMikoshiGuards(player);
        FTLog("[Edgerunners2076] Mikoshi entrance guards spotted V -> full combat aggro.");
      }
    } else {
      this.m_mikoshiGuardCombatRefreshTicks += 1;
      if this.m_mikoshiGuardCombatRefreshTicks >= 4 {
        this.m_mikoshiGuardCombatRefreshTicks = 0;
        this.AggroAllMikoshiGuards(player);
      }
    }
  }

  private const func CountLivingMikoshiGuards() -> Int32 {
    let alive: Int32 = 0;
    let i: Int32 = 0;
    while i < ArraySize(this.m_mikoshiGuards) {
      let rec: ref<EdgerunnersWaveEnemy> = this.m_mikoshiGuards[i];
      if IsDefined(rec) && IsDefined(rec.puppet) && !rec.puppet.IsDead() && !ScriptedPuppet.IsDefeated(rec.puppet) {
        alive += 1;
      }
      i += 1;
    }
    return alive;
  }

  private func ClearMikoshiObjectivePin() -> Void {
    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(this.GetGameInstance());
    if this.m_hasMikoshiObjectiveMappin {
      if IsDefined(ms) {
        ms.UnregisterMappin(this.m_mikoshiObjectiveMappinID);
      }
      this.m_hasMikoshiObjectiveMappin = false;
    }
    if this.m_hasMikoshiDoorPin {
      if IsDefined(ms) {
        ms.UnregisterMappin(this.m_mikoshiDoorPinID);
      }
      this.m_hasMikoshiDoorPin = false;
    }
    if this.m_hasMikoshiVanPin {
      if IsDefined(ms) {
        ms.UnregisterMappin(this.m_mikoshiVanPinID);
      }
      this.m_hasMikoshiVanPin = false;
    }
    this.m_mikoshiObjectiveMappinMode = 0;
  }

  private func EnsureMikoshiObjectivePin(gi: GameInstance, mode: Int32) -> Void {
    if mode == 1 && this.m_hasMikoshiDoorPin && this.m_hasMikoshiVanPin && this.m_mikoshiObjectiveMappinMode == 1 {
      return;
    }
    if mode != 1 && this.m_hasMikoshiObjectiveMappin && this.m_mikoshiObjectiveMappinMode == mode {
      return;
    }
    this.ClearMikoshiObjectivePin();
    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(gi);
    if !IsDefined(ms) {
      return;
    }
    if mode == 1 {
      let doorData: MappinData;
      doorData.mappinType = t"Mappins.DefaultStaticMappin";
      doorData.variant = gamedataMappinVariant.DefaultQuestVariant;
      doorData.visibleThroughWalls = true;
      doorData.scriptData = EdgerunnersWorldPinData.Create("SERVICE EXIT — OUTSIDE", false, false, true);
      let doorPos: Vector4 = EdgerunnersConfig.MikoshiEscapeDoorPosition();
      doorPos.Z += 1.5;
      this.m_mikoshiDoorPinID = ms.RegisterMappin(doorData, doorPos);
      this.m_hasMikoshiDoorPin = true;

      let vanData: MappinData;
      vanData.mappinType = t"Mappins.DefaultStaticMappin";
      vanData.variant = gamedataMappinVariant.DefaultQuestVariant;
      vanData.visibleThroughWalls = true;
      vanData.scriptData = EdgerunnersWorldPinData.Create("ARASAKA VAN — ESCAPE", false, false, true);
      let vanPos: Vector4 = EdgerunnersConfig.MikoshiEscapeVanPosition();
      vanPos.Z += 1.5;
      this.m_mikoshiVanPinID = ms.RegisterMappin(vanData, vanPos);
      this.m_hasMikoshiVanPin = true;
      this.m_mikoshiObjectiveMappinMode = 1;
      return;
    }
    let data: MappinData;
    data.mappinType = t"Mappins.DefaultStaticMappin";
    data.variant = gamedataMappinVariant.DefaultQuestVariant;
    data.visibleThroughWalls = true;
    data.scriptData = EdgerunnersWorldPinData.Create("ESCAPE ARASAKA TOWER", false, false, true);
    let targetPos: Vector4 = EdgerunnersConfig.ArasakaFrontDoorPinPosition();
    targetPos.Z += 1.5;
    this.m_mikoshiObjectiveMappinID = ms.RegisterMappin(data, targetPos);
    this.m_hasMikoshiObjectiveMappin = true;
    this.m_mikoshiObjectiveMappinMode = mode;
  }

  private func EnsureMikoshiCombatUnlocked(gi: GameInstance, player: ref<GameObject>, force: Bool) -> Void {
    if !GameInstance.IsValid(gi) || !IsDefined(player) {
      return;
    }
    let playerPuppet: ref<PlayerPuppet> = player as PlayerPuppet;
    if !IsDefined(playerPuppet) {
      return;
    }
    if !force {
      if VehicleComponent.IsMountedToVehicle(gi, player) {
        return;
      }
      if PlayerPuppet.GetSceneTier(playerPuppet) != 2 {
        return;
      }
    }
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if IsDefined(fb) {
      fb.StripEpilogueRestrictions();
      fb.ForceSceneTier1FullGameplay(player);
      fb.RestoreFullHudVisibility(gi, true);
    }
    EdgerunnersMortalitySystem.SweepWeaponBlockingRestrictions(gi, player, "MikoshiEscape");
    StatusEffectHelper.RemoveStatusEffect(player, t"GameplayRestriction.Tier2Locomotion", 999u);
    StatusEffectHelper.RemoveStatusEffect(player, t"GameplayRestriction.Tier2LocomotionSlow", 999u);
    StatusEffectHelper.RemoveStatusEffect(player, t"GameplayRestriction.Tier2LocomotionFast", 999u);
    StatusEffectHelper.RemoveStatusEffect(player, t"GameplayRestriction.DriverCombatFirearms", 999u);
    StatusEffectHelper.RemoveStatusEffect(player, t"BaseStatusEffect.JohnnySicknessLow", 999u);
    StatusEffectHelper.RemoveStatusEffect(player, t"BaseStatusEffect.JohnnySicknessMedium", 999u);
    StatusEffectHelper.RemoveStatusEffect(player, t"BaseStatusEffect.BreathingSick", 999u);
  }

  private func UpdateMikoshiEscapePromptsAndPins(gi: GameInstance, vPos: Vector4) -> Void {
    this.EnsureMikoshiObjectivePin(gi, 1);

    let doorPos: Vector4 = EdgerunnersConfig.MikoshiEscapeDoorPosition();
    let distDoor: Float = Vector4.Distance2D(vPos, doorPos);
    let dzDoor: Float = AbsF(vPos.Z - doorPos.Z);
    let inDoor: Bool = distDoor <= 4.5 && dzDoor <= 3.5;
    let outDoor: Bool = distDoor > 5.5 || dzDoor > 4.5;

    let vanPos: Vector4 = EdgerunnersConfig.MikoshiEscapeVanPosition();
    let distVan: Float = Vector4.Distance2D(vPos, vanPos);
    let dzVan: Float = AbsF(vPos.Z - vanPos.Z);
    let inVan: Bool = distVan <= 4.5 && dzVan <= 3.5;
    let outVan: Bool = distVan > 5.5 || dzVan > 4.5;

    if inDoor {
      this.ClearScrollableDialogHub(207606);
      this.ShowMikoshiDoorEscapePrompt();
    } else if inVan {
      this.ClearScrollableDialogHub(207605);
      this.ShowMikoshiVanEscapePrompt();
    } else {
      if outDoor {
        this.ClearScrollableDialogHub(207605);
      }
      if outVan {
        this.ClearScrollableDialogHub(207606);
      }
    }
  }

  private func TickMikoshiFirstEscape(gi: GameInstance, qs: ref<QuestsSystem>, player: ref<GameObject>, phase: Int32) -> Void {
    if !IsDefined(player) || !IsDefined(qs) {
      return;
    }
    if this.m_mikoshiVanEscapePending {
      return;
    }
    let vPos: Vector4 = player.GetWorldPosition();
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);

    if phase == 2 {
      this.ClearScrollableDialogHub(207604);
      this.ClearScrollableDialogHub(207605);
      this.ClearScrollableDialogHub(207606);
      let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
      if this.m_firstEscapeSettleStartSimTime < 0.0 {
        this.m_firstEscapeSettleStartSimTime = now;
      }
      let termPos: Vector4 = EdgerunnersConfig.MikoshiTerminalPosition();
      let sqs: ref<SpatialQueriesSystem> = GameInstance.GetSpatialQueriesSystem(gi);
      let hitFloor: Bool = false;
      let targetZ: Float = termPos.Z;
      if IsDefined(sqs) {
        let startPt: Vector4 = termPos;
        startPt.Z += 2.0;
        let endPt: Vector4 = termPos;
        endPt.Z -= 4.0;
        let hit: TraceResult;
        if sqs.SyncRaycastByCollisionPreset(startPt, endPt, n"World Static", hit, false, false) {
          hitFloor = true;
          targetZ = hit.position.Z + 0.15;
        }
      }
      if !hitFloor && (now - this.m_firstEscapeSettleStartSimTime) < 2.0 {
        return;
      }

      // Strip lingering Cyberspace status effects and restore full Tier 1 combat before revealing Mikoshi chamber.
      let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
      let pid: EntityID = player.GetEntityID();
      if IsDefined(ses) {
        ses.RemoveStatusEffect(pid, t"BaseStatusEffect.Cyberspace");
        ses.RemoveStatusEffect(pid, t"BaseStatusEffect.CyberspacePresence");
        ses.RemoveStatusEffect(pid, t"BaseStatusEffect.JohnnySicknessHeavy");
        ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoWeapons");
        ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoCombat");
        ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoMovement");
      }
      this.EnsureMikoshiCombatUnlocked(gi, player, true);
      if IsDefined(fb) {
        fb.RestorePlayerWeaponLoadout(player);
        fb.RefillPlayerAmmoTo9999(player);
      }

      let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(gi);
      if IsDefined(tp) {
        let destPos: Vector4 = termPos;
        destPos.Z = targetZ;
        let faceWest: Vector4 = Vector4(-1.0, 0.0, 0.0, 0.0);
        let destRot: EulerAngles = Vector4.ToRotation(faceWest);
        destRot.Pitch = 0.0;
        destRot.Roll = 0.0;
        tp.Teleport(player, destPos, destRot);
      }

      this.ForceOpenMikoshiReturnDoors(gi);
      this.CleanupMikoshiGuardsEncounter();
      this.m_firstEscapeNestWaveSpawned = true;
      this.m_mikoshiGuardsAggroed = true;
      this.m_mikoshiGuardCombatRefreshTicks = 0;
      this.SpawnMikoshiNestCounterWave(gi, false);

      let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
      if IsDefined(stateSys) {
        stateSys.SyncPostMikoshiJohnnySuppression();
      }

      this.m_firstEscapeSettleStartSimTime = -1.0;
      // Setting FirstEscapePhase = 3 unblocks Patch K Barrier #1 -> fade-in + checkpoint!
      qs.SetFact(EdgerunnersFacts.FirstEscapePhase(), 3);
      if IsDefined(fb) {
        fb.ShowWarningBanner("ARASAKA TOWER LOCKDOWN — Fight to the Service Exit or Arasaka Van!", 5.0, SimpleMessageType.Neutral, false);
      }
      FTLog(s"[Edgerunners2076] 1st-run Mikoshi fight-out Phase 2 -> 3 (hitFloor=\(hitFloor), z=\(targetZ)).");
      return;
    }

    if phase == 3 {
      this.ClearScrollableDialogHub(207604);
      this.EnsureMikoshiCombatUnlocked(gi, player, false);
      if !this.m_firstEscapeNestWaveSpawned {
        this.ForceOpenMikoshiReturnDoors(gi);
        this.m_firstEscapeNestWaveSpawned = true;
        this.m_mikoshiGuardsAggroed = true;
        this.m_mikoshiGuardCombatRefreshTicks = 0;
        this.SpawnMikoshiNestCounterWave(gi, false);
      }
      this.TickMikoshiGuardAggro(gi, player, vPos);
      this.UpdateMikoshiEscapePromptsAndPins(gi, vPos);
      return;
    }

    if phase == 4 {
      this.ClearScrollableDialogHub(207604);
      this.ClearScrollableDialogHub(207605);
      this.ClearScrollableDialogHub(207606);
      this.EnsureMikoshiCombatUnlocked(gi, player, false);
      this.EnsureMikoshiObjectivePin(gi, 2);
      if !this.m_firstEscapeLobbyWaveSpawned {
        this.m_firstEscapeLobbyWaveSpawned = true;
        this.m_mikoshiGuardsAggroed = true;
        this.m_mikoshiGuardCombatRefreshTicks = 0;
        this.SpawnMikoshiLobbyAmbushWave(gi, false);
      }
      this.TickMikoshiGuardAggro(gi, player, vPos);

      if EdgerunnersConfig.IsInsideArasakaFrontDoorExitZone(vPos) {
        qs.SetFact(EdgerunnersFacts.FirstEscapePhase(), 5);
        this.m_mikoshiDoorReentryLocked = true;
        this.ClearMikoshiObjectivePin();
        this.StopMikoshiMusicIfPlaying(gi);
        if IsDefined(fb) {
          fb.StartMikoshiSurfaceWhiteFlash();
        } else {
          this.FinalizeMikoshiFirstSurfaceFlash();
        }
        FTLog("[Edgerunners2076] 1st-run Mikoshi fight-out reached front doors -> Phase 5 (white flash started).");
      }
      return;
    }

    if phase == 5 {
      this.ClearScrollableDialogHub(207604);
      this.ClearScrollableDialogHub(207605);
      this.ClearScrollableDialogHub(207606);
      this.ClearMikoshiObjectivePin();
      return;
    }
  }

  public func FinalizeMikoshiFirstSurfaceFlash() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if !IsDefined(qs) || qs.GetFact(EdgerunnersFacts.FirstEscapePhase()) != 5 {
      return;
    }
    this.ClearScrollableDialogHub(207604);
    this.ClearScrollableDialogHub(207605);
    this.ClearScrollableDialogHub(207606);
    this.ClearMikoshiObjectivePin();
    this.CleanupMikoshiGuardsEncounter();
    this.StopMikoshiMusicIfPlaying(gi);
    this.m_firstEscapeNestWaveSpawned = false;
    this.m_firstEscapeLobbyWaveSpawned = false;
    this.m_mikoshiVanEscapePending = false;
    this.m_mikoshiVanMounted = false;

    let player: ref<GameObject> = this.GetLocalPlayer();
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if IsDefined(player) {
      if IsDefined(fb) {
        fb.ForceUnmountPlayerFromVehicleIfMounted(player);
      }
      this.EnsureMikoshiCombatUnlocked(gi, player, true);
      if IsDefined(fb) {
        fb.RestorePlayerWeaponLoadout(player);
        fb.RefillPlayerAmmoTo9999(player);
      }
    }

    // Ordering invariant: set FirstEscapePhase = 6 FIRST, MikoshiFirstDone = 1 SECOND, then sync Johnny suppression!
    qs.SetFact(EdgerunnersFacts.FirstEscapePhase(), 6);
    qs.SetFact(EdgerunnersFacts.MikoshiFirstDone(), 1);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if IsDefined(stateSys) {
      stateSys.SyncPostMikoshiJohnnySuppression();
    }
    FTLog("[Edgerunners2076] FinalizeMikoshiFirstSurfaceFlash: phase=6 & MikoshiFirstDone=1 latched -> Patch K Barrier #2 unblocked.");
  }

  private func TickMikoshiRepeatRaid(gi: GameInstance, qs: ref<QuestsSystem>, player: ref<GameObject>) -> Void {
    if !IsDefined(player) || !IsDefined(qs) {
      return;
    }
    if this.m_mikoshiVanEscapePending {
      return;
    }
    let raidPhase: Int32 = qs.GetFact(EdgerunnersFacts.MikoshiRaidPhase());
    let inNest: Bool = this.IsPlayerInArasakaTowerNest(gi);
    let vPos: Vector4 = player.GetWorldPosition();

    // Fallback: if player reached Smasher's Hall on a repeat run while phase is still 0, enter Phase 1.
    if raidPhase == 0 {
      if inNest && vPos.Z <= -15.0
        && qs.GetFact(EdgerunnersFacts.SmasherDefeated()) == 1
        && qs.GetFact(n"q116_smasher_defeated") == 1
        && qs.GetFact(n"q115_done") == 0
        && qs.GetFact(n"q115_did_it_solo") == 0 {
        raidPhase = 1;
        qs.SetFact(EdgerunnersFacts.MikoshiRaidPhase(), 1);
      } else {
        this.ClearScrollableDialogHub(207604);
        this.ClearScrollableDialogHub(207605);
        this.ClearScrollableDialogHub(207606);
        this.ClearMikoshiObjectivePin();
        if this.m_mikoshiGuardsSpawnedThisVisit
          || ArraySize(this.m_pendingMikoshiGuardRequests) > 0
          || ArraySize(this.m_mikoshiGuards) > 0 {
          this.CleanupMikoshiGuardsEncounter();
        }
        return;
      }
    }

    // Phases 1..3 live in Arasaka Tower Nest; Phase 4 is explicitly exempt (Lobby Ambush).
    if raidPhase >= 1 && raidPhase <= 3 && !inNest {
      this.ClearScrollableDialogHub(207604);
      this.ClearScrollableDialogHub(207605);
      this.ClearScrollableDialogHub(207606);
      this.ClearMikoshiObjectivePin();
      if this.m_mikoshiGuardsSpawnedThisVisit
        || ArraySize(this.m_pendingMikoshiGuardRequests) > 0
        || ArraySize(this.m_mikoshiGuards) > 0 {
        this.CleanupMikoshiGuardsEncounter();
      }
      return;
    }

    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    this.EnsureMikoshiCombatUnlocked(gi, player, false);

    if raidPhase == 1 {
      this.ClearScrollableDialogHub(207604);
      this.ClearScrollableDialogHub(207605);
      this.ClearScrollableDialogHub(207606);
      this.ClearMikoshiObjectivePin();

      // Door lock state machine with soft-lock guard: lock Mikoshi door ONLY when V is west of the door (X <= -1322.12).
      if vPos.X <= -1322.12 {
        this.TryForceLockDoorByNodeRef(gi, "#q116_dvc_mikoshi_room_door");
      }

      let totalWaves: Int32 = EdgerunnersConfig.MikoshiRaidTotalWaves();
      if !this.m_mikoshiGuardsSpawnedThisVisit {
        if this.SpawnMikoshiRepeatWave(gi, 1) {
          this.m_mikoshiGuardsSpawnedThisVisit = true;
          this.m_mikoshiRaidWaveIndex = 1;
          this.m_mikoshiGuardsAggroed = false;
          if IsDefined(fb) {
            fb.ShowWarningBanner(s"ARASAKA SECURITY LOCKDOWN — Wave 1/\(totalWaves)", 4.0, SimpleMessageType.Neutral, false);
          }
        }
        return;
      }

      this.TickMikoshiGuardAggro(gi, player, vPos);

      if ArraySize(this.m_pendingMikoshiGuardRequests) == 0 && this.CountLivingMikoshiGuards() == 0 {
        if this.m_mikoshiRaidWaveIndex < totalWaves {
          let nextWave: Int32 = this.m_mikoshiRaidWaveIndex + 1;
          ArrayClear(this.m_mikoshiGuards);
          this.m_mikoshiGuardsAggroed = true;
          this.m_mikoshiGuardCombatRefreshTicks = 0;
          if this.SpawnMikoshiRepeatWave(gi, nextWave) {
            this.m_mikoshiRaidWaveIndex = nextWave;
            if IsDefined(fb) {
              fb.ShowWarningBanner(s"ARASAKA REINFORCEMENTS — Wave \(this.m_mikoshiRaidWaveIndex)/\(totalWaves)", 4.0, SimpleMessageType.Neutral, false);
            }
          }
        } else {
          qs.SetFact(EdgerunnersFacts.MikoshiRaidPhase(), 2);
          this.TryForceOpenDoorByNodeRef(gi, "#q116_dvc_mikoshi_room_door");
          if IsDefined(fb) {
            fb.ShowWarningBanner("SMASHER'S HALL CLEARED — Jack in to the Mikoshi Access Point", 5.0, SimpleMessageType.Neutral, false);
          }
          FTLog(s"[Edgerunners2076] Repeat Raid Phase 1 complete (\(totalWaves) waves cleared) -> Phase 2.");
        }
      }
      return;
    }

    if raidPhase == 2 {
      this.ClearScrollableDialogHub(207605);
      this.ClearScrollableDialogHub(207606);
      this.ClearMikoshiObjectivePin();
      let termPos: Vector4 = EdgerunnersConfig.MikoshiTerminalPosition();
      let distTerm: Float = Vector4.Distance2D(vPos, termPos);
      if distTerm <= 4.5 {
        this.ShowMikoshiTerminalPrompt();
      } else if distTerm > 5.5 {
        this.ClearScrollableDialogHub(207604);
      }
      return;
    }

    if raidPhase == 3 {
      this.ClearScrollableDialogHub(207604);
      if !this.m_mikoshiRaidNestWaveSpawned {
        this.m_mikoshiRaidNestWaveSpawned = true;
        this.m_mikoshiGuardsAggroed = true;
        this.m_mikoshiGuardCombatRefreshTicks = 0;
        this.SpawnMikoshiNestCounterWave(gi, true);
      }
      this.TickMikoshiGuardAggro(gi, player, vPos);
      this.UpdateMikoshiEscapePromptsAndPins(gi, vPos);
      return;
    }

    if raidPhase == 4 {
      this.ClearScrollableDialogHub(207604);
      this.ClearScrollableDialogHub(207605);
      this.ClearScrollableDialogHub(207606);
      this.EnsureMikoshiObjectivePin(gi, 2);
      if !this.m_mikoshiRaidLobbyWaveSpawned {
        this.m_mikoshiRaidLobbyWaveSpawned = true;
        this.m_mikoshiGuardsAggroed = true;
        this.m_mikoshiGuardCombatRefreshTicks = 0;
        this.SpawnMikoshiLobbyAmbushWave(gi, true);
      }
      this.TickMikoshiGuardAggro(gi, player, vPos);

      if EdgerunnersConfig.IsInsideArasakaFrontDoorExitZone(vPos) {
        this.CompleteMikoshiRepeatRaidExtraction(gi, qs, player);
      }
      return;
    }
  }

  private func ShowMikoshiTerminalPrompt() -> Void {
    if this.IsCustomDialogLiveOnBlackboard(207604) {
      return;
    }
    let c0: ListChoiceData;
    c0.inputActionName = n"None";
    c0.localizedName = "Jack In — Steal Arasaka Black-Op Data";
    ChoiceTypeWrapper.SetType(c0.type, gameinteractionsChoiceType.QuestImportant);
    let choices: array<ListChoiceData>;
    ArrayPush(choices, c0);
    this.ShowScrollableDialogHub(207604, "Mikoshi Access Point", choices, 0);
  }

  private func ShowMikoshiDoorEscapePrompt() -> Void {
    if this.IsCustomDialogLiveOnBlackboard(207605) {
      return;
    }
    let c0: ListChoiceData;
    c0.inputActionName = n"None";
    c0.localizedName = "Take Service Exit Outside";
    ChoiceTypeWrapper.SetType(c0.type, gameinteractionsChoiceType.QuestImportant);
    let choices: array<ListChoiceData>;
    ArrayPush(choices, c0);
    this.ShowScrollableDialogHub(207605, "Service Exit", choices, 0);
  }

  private func ShowMikoshiVanEscapePrompt() -> Void {
    if this.IsCustomDialogLiveOnBlackboard(207606) {
      return;
    }
    let c0: ListChoiceData;
    c0.inputActionName = n"None";
    c0.localizedName = "Escape via Arasaka Van";
    ChoiceTypeWrapper.SetType(c0.type, gameinteractionsChoiceType.QuestImportant);
    let choices: array<ListChoiceData>;
    ArrayPush(choices, c0);
    this.ShowScrollableDialogHub(207606, "Arasaka Van", choices, 0);
  }

  private func ShowMikoshiChoicePrompt() -> Void {
    if this.IsCustomDialogLiveOnBlackboard(207608) {
      return;
    }
    let c0: ListChoiceData;
    c0.inputActionName = n"None";
    c0.localizedName = "Jack In";
    ChoiceTypeWrapper.SetType(c0.type, gameinteractionsChoiceType.QuestImportant);

    let c1: ListChoiceData;
    c1.inputActionName = n"None";
    c1.localizedName = "Leave as Johnny";
    ChoiceTypeWrapper.SetType(c1.type, gameinteractionsChoiceType.QuestImportant);

    let c2: ListChoiceData;
    c2.inputActionName = n"None";
    c2.localizedName = "Leave as V";
    ChoiceTypeWrapper.SetType(c2.type, gameinteractionsChoiceType.QuestImportant);

    let choices: array<ListChoiceData>;
    ArrayPush(choices, c0);
    ArrayPush(choices, c1);
    ArrayPush(choices, c2);
    this.ShowScrollableDialogHub(207608, "Mikoshi", choices, 0);
  }

  private func HandleMikoshiChoiceSelection(selIdx: Int32) -> Void {
    if selIdx < 0 || selIdx > 2 {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let player: ref<GameObject> = this.GetLocalPlayer();
    this.ClearScrollableDialogHub(207608);
    if !IsDefined(qs) || !IsDefined(player) {
      return;
    }
    if qs.GetFact(EdgerunnersFacts.MikoshiChoicePending()) != 1 || qs.GetFact(EdgerunnersFacts.MikoshiChoice()) != 0 {
      return;
    }

    if selIdx == 0 {
      // Option 0: Jack In -> full vanilla Mikoshi Cyberspace sequence ([30] -> [11] -> [4] -> [55]/[56] -> [2]/[3]).
      qs.SetFact(n"isPlayerPossessedByJohnny", 0);
      let uiJackIn: ref<UISystem> = GameInstance.GetUISystem(gi);
      if IsDefined(uiJackIn) {
        uiJackIn.ClearGlobalThemeOverride();
      }
      qs.SetFact(EdgerunnersFacts.MikoshiChoice(), 3);
      qs.SetFact(EdgerunnersFacts.MikoshiChoicePending(), 0);
      qs.SetFact(EdgerunnersFacts.Q116CyberspaceActive(), 1);
      FTLog("[Edgerunners2076] HandleMikoshiChoiceSelection: choice=3 (Jack In) -> routing to full vanilla Mikoshi Cyberspace.");
      return;
    }

    // Option 1: Leave as Johnny (choiceVal=2 -> q204); Option 2: Leave as V (choiceVal=1 -> q203).
    let choiceVal: Int32 = selIdx == 1 ? 2 : 1;
    if choiceVal == 1 {
      qs.SetFact(n"isPlayerPossessedByJohnny", 0);
      let uiLeaveV: ref<UISystem> = GameInstance.GetUISystem(gi);
      if IsDefined(uiLeaveV) {
        uiLeaveV.ClearGlobalThemeOverride();
      }
    }
    qs.SetFact(EdgerunnersFacts.MikoshiChoice(), choiceVal);
    qs.SetFact(EdgerunnersFacts.MikoshiChoicePending(), 0);

    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if IsDefined(fb) {
      fb.StartMikoshiChoiceBlackTransition(1.0);
    }

    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
    let pid: EntityID = player.GetEntityID();
    if IsDefined(ses) {
      ses.RemoveStatusEffect(pid, t"BaseStatusEffect.Cyberspace");
      ses.RemoveStatusEffect(pid, t"BaseStatusEffect.CyberspacePresence");
      ses.RemoveStatusEffect(pid, t"BaseStatusEffect.JohnnySicknessHeavy");
      ses.RemoveStatusEffect(pid, t"BaseStatusEffect.JohnnySicknessLow");
      ses.RemoveStatusEffect(pid, t"BaseStatusEffect.JohnnySicknessMedium");
      ses.RemoveStatusEffect(pid, t"BaseStatusEffect.BreathingSick");
      ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoWeapons");
      ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoCombat");
      ses.RemoveStatusEffect(pid, t"GameplayRestriction.NoMovement");
    }
    this.EnsureMikoshiCombatUnlocked(gi, player, true);
    if IsDefined(fb) {
      fb.RestoreFullHudVisibility(gi, true);
      fb.RefillPlayerAmmoTo9999(player);
    }

    this.ForceOpenMikoshiReturnDoors(gi);
    this.CleanupMikoshiGuardsEncounter();
    this.m_firstEscapeNestWaveSpawned = true;
    this.m_mikoshiGuardsAggroed = true;
    this.m_mikoshiGuardCombatRefreshTicks = 0;
    this.SpawnMikoshiNestCounterWave(gi, false);
    this.EnsureMikoshiObjectivePin(gi, 1);

    // M3 ordering invariant: set FirstEscapePhase = 3 BEFORE SyncPostMikoshiJohnnySuppression so suppression fires immediately.
    qs.SetFact(EdgerunnersFacts.FirstEscapePhase(), 3);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if IsDefined(stateSys) {
      stateSys.SyncPostMikoshiJohnnySuppression();
    }
    if IsDefined(fb) {
      fb.ShowWarningBanner("ARASAKA TOWER LOCKDOWN — Fight to the Service Exit or Arasaka Van!", 5.0, SimpleMessageType.Neutral, false);
    }
    FTLog(s"[Edgerunners2076] HandleMikoshiChoiceSelection: choice=\(choiceVal) (1=Well/V, 2=Bridge/Johnny) -> 1.0s black fade & FirstEscapePhase=3.");
  }

  private func HandleMikoshiTerminalChoice(selIdx: Int32) -> Void {
    if selIdx != 0 {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    this.ClearScrollableDialogHub(207604);
    if !IsDefined(qs) || qs.GetFact(EdgerunnersFacts.MikoshiRaidPhase()) != 2 {
      return;
    }
    qs.SetFact(EdgerunnersFacts.MikoshiRaidPhase(), 3);
    this.ForceOpenMikoshiReturnDoors(gi);

    ArrayClear(this.m_mikoshiGuards);
    this.m_mikoshiRaidNestWaveSpawned = true;
    this.m_mikoshiGuardsAggroed = true;
    this.m_mikoshiGuardCombatRefreshTicks = 0;
    this.SpawnMikoshiNestCounterWave(gi, true);
    this.EnsureMikoshiObjectivePin(gi, 1);

    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if IsDefined(fb) {
      fb.ShowWarningBanner("BLACK-OP DATA STOLEN — Fight to the Service Exit or Arasaka Van!", 5.0, SimpleMessageType.Neutral, false);
    }
    FTLog("[Edgerunners2076] Mikoshi Access Point jack-in complete -> Phase 3 (Nest counter-assault spawned).");
  }

  private func TriggerMikoshiFirstPlaythroughEnding(gi: GameInstance, qs: ref<QuestsSystem>, player: ref<GameObject>) -> Void {
    this.ClearScrollableDialogHub(207604);
    this.ClearScrollableDialogHub(207605);
    this.ClearScrollableDialogHub(207606);
    this.ClearMikoshiObjectivePin();
    this.CleanupMikoshiGuardsEncounter();
    this.EnsureMikoshiCombatUnlocked(gi, player, true);
    this.StopMikoshiMusicIfPlaying(gi);
    qs.SetFact(EdgerunnersFacts.FirstEscapePhase(), 5);
    this.m_mikoshiDoorReentryLocked = true;
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if IsDefined(fb) {
      fb.StartMikoshiSurfaceWhiteFlash();
    } else {
      this.FinalizeMikoshiFirstSurfaceFlash();
    }
    FTLog("[Edgerunners2076] TriggerMikoshiFirstPlaythroughEnding: 1st-run exit chosen -> Phase 5 white flash straight to ending sequence.");
  }

  private func HandleMikoshiDoorEscapeChoice(selIdx: Int32) -> Void {
    if selIdx != 0 {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let player: ref<GameObject> = this.GetLocalPlayer();
    this.ClearScrollableDialogHub(207604);
    this.ClearScrollableDialogHub(207605);
    this.ClearScrollableDialogHub(207606);
    if !IsDefined(qs) || !IsDefined(player) {
      return;
    }
    let isFirstEscape: Bool = qs.GetFact(EdgerunnersFacts.FirstEscapePhase()) == 3 && qs.GetFact(EdgerunnersFacts.MikoshiFirstDone()) == 0;
    let isRepeatRaid: Bool = qs.GetFact(EdgerunnersFacts.MikoshiRaidPhase()) == 3;
    if !isFirstEscape && !isRepeatRaid {
      return;
    }
    if isFirstEscape {
      this.TriggerMikoshiFirstPlaythroughEnding(gi, qs, player);
      return;
    }

    this.ClearMikoshiObjectivePin();
    this.CleanupMikoshiGuardsEncounter();
    this.EnsureMikoshiCombatUnlocked(gi, player, true);

    let alleyPos: Vector4 = EdgerunnersConfig.ArasakaTowerSideAlleyExitPosition();
    let alleyYaw: Float = EdgerunnersConfig.ArasakaTowerSideAlleyExitYaw();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    if IsDefined(castSys) {
      castSys.TeleportToGroundSafe(alleyPos.X, alleyPos.Y, alleyPos.Z, alleyYaw);
    }

    qs.SetFact(EdgerunnersFacts.MikoshiRaidPhase(), 4);
    this.CompleteMikoshiRepeatRaidExtraction(gi, qs, player);
    FTLog(s"[Edgerunners2076] Service Exit -> outdoor east side-alley TeleportToGroundSafe(\(alleyPos.X), \(alleyPos.Y), \(alleyPos.Z)); repeat raid completed & op55n1 respawned.");
  }

  private func HandleMikoshiVanEscapeChoice(selIdx: Int32) -> Void {
    if selIdx != 0 {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let player: ref<GameObject> = this.GetLocalPlayer();
    this.ClearScrollableDialogHub(207604);
    this.ClearScrollableDialogHub(207605);
    this.ClearScrollableDialogHub(207606);
    if !IsDefined(qs) || !IsDefined(player) {
      return;
    }
    let isFirstEscape: Bool = qs.GetFact(EdgerunnersFacts.FirstEscapePhase()) == 3 && qs.GetFact(EdgerunnersFacts.MikoshiFirstDone()) == 0;
    let isRepeatRaid: Bool = qs.GetFact(EdgerunnersFacts.MikoshiRaidPhase()) == 3;
    if !isFirstEscape && !isRepeatRaid {
      return;
    }
    if isFirstEscape {
      this.TriggerMikoshiFirstPlaythroughEnding(gi, qs, player);
      return;
    }

    this.ClearMikoshiObjectivePin();
    this.CleanupMikoshiGuardsEncounter();
    this.EnsureMikoshiCombatUnlocked(gi, player, true);

    let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    this.m_mikoshiVanEscapePending = true;
    this.m_mikoshiVanIsFirstRun = false;
    this.m_mikoshiVanMounted = false;
    this.m_mikoshiVanWaitStartSimTime = now;
    this.m_mikoshiVanMountedStartSimTime = 0.0;

    let vanPos: Vector4 = EdgerunnersConfig.ArasakaTowerFrontVanPosition();
    let vanYaw: Float = EdgerunnersConfig.ArasakaTowerFrontVanYaw();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    if IsDefined(castSys) {
      castSys.TeleportToGroundSafe(vanPos.X, vanPos.Y, vanPos.Z, vanYaw);
    }

    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    if IsDefined(pss) {
      this.ArmRevengePreventionSpawnIfNeeded(pss, now);
      let vehRec: TweakDBID = EdgerunnersConfig.MikoshiEscapeVanVehicleRecord();
      if !IsDefined(TweakDBInterface.GetVehicleRecord(vehRec)) {
        vehRec = t"Vehicle.v_standard25_villefort_columbus";
      }
      let throwawayRec: TweakDBID = t"Character.ncpd_police_pistol_ma";
      if !IsDefined(TweakDBInterface.GetCharacterRecord(throwawayRec)) && IsDefined(castSys) {
        throwawayRec = castSys.ResolveSpawnRecordID(EdgerunnersCastRole.Falco);
      }
      let passengers: array<TweakDBID>;
      ArrayPush(passengers, throwawayRec);
      let distRange: Vector2;
      distRange.X = 25.0;
      distRange.Y = 75.0;
      let strategy: ref<BaseStrategyRequest> = GetToPlayerFromAnywhereStrategyRequest.Create(distRange, 25.0);
      let reqID: Uint32 = pss.RequestChaseVehicle(vehRec, passengers, strategy);
      if reqID != 0u {
        this.m_mikoshiVanRequestID = reqID;
        FTLog(s"[Edgerunners2076] HandleMikoshiVanEscapeChoice: RequestChaseVehicle issued (reqID=\(reqID)).");
      }
    }

    this.EnsureMonitorRunning();
  }

  private func TickMikoshiVanEscape(gi: GameInstance, qs: ref<QuestsSystem>, player: ref<GameObject>) -> Void {
    if !this.m_mikoshiVanEscapePending || !IsDefined(qs) || !IsDefined(player) {
      return;
    }
    let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    if !this.m_mikoshiVanMounted && (now - this.m_mikoshiVanWaitStartSimTime) >= 5.0 {
      FTLog("[Edgerunners2076] TickMikoshiVanEscape: 5.0s fail-safe timeout reached -> finalizing repeat raid extraction cleanly.");
      this.m_mikoshiVanEscapePending = false;
      this.m_mikoshiVanRequestID = 0u;
      qs.SetFact(EdgerunnersFacts.MikoshiRaidPhase(), 4);
      this.CompleteMikoshiRepeatRaidExtraction(gi, qs, player);
    }
  }

  public func TryHandleMikoshiVanSpawnFinished(requestResult: SpawnRequestResult) -> Bool {
    if this.m_mikoshiVanRequestID == 0u || requestResult.requestID != this.m_mikoshiVanRequestID {
      return false;
    }
    this.m_mikoshiVanRequestID = 0u;
    if !requestResult.success || ArraySize(requestResult.spawnedObjects) == 0 {
      return true;
    }
    let gi: GameInstance = this.GetGameInstance();
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(gi);

    let spawnedVeh: ref<VehicleObject> = null;
    let i: Int32 = 0;
    while i < ArraySize(requestResult.spawnedObjects) {
      let obj: ref<GameObject> = requestResult.spawnedObjects[i];
      if IsDefined(obj) {
        let veh: ref<VehicleObject> = obj as VehicleObject;
        if IsDefined(veh) && !IsDefined(spawnedVeh) {
          spawnedVeh = veh;
        } else {
          let npc: ref<NPCPuppet> = obj as NPCPuppet;
          if IsDefined(npc) && IsDefined(pss) {
            pss.RequestDespawn(npc.GetEntityID());
          }
        }
      }
      i += 1;
    }
    if !IsDefined(spawnedVeh) {
      return true;
    }
    if !this.m_mikoshiVanEscapePending {
      if IsDefined(pss) {
        pss.RequestDespawnVehicleAndPassengers(spawnedVeh);
      }
      return true;
    }

    this.m_mikoshiVan = spawnedVeh;
    this.m_mikoshiVanID = spawnedVeh.GetEntityID();
    if IsDefined(pss) {
      pss.InterruptAllActionAndCommands(spawnedVeh);
    }

    let vanPos: Vector4 = EdgerunnersConfig.ArasakaTowerFrontVanPosition();
    vanPos.Z = this.ProbeGroundZ(vanPos.X, vanPos.Y, vanPos.Z);
    let vanRot: EulerAngles;
    vanRot.Pitch = 0.0;
    vanRot.Roll = 0.0;
    vanRot.Yaw = EdgerunnersConfig.ArasakaTowerFrontVanYaw();
    if IsDefined(tp) {
      tp.Teleport(spawnedVeh, vanPos, vanRot);
    }

    let vps: ref<VehicleComponentPS> = spawnedVeh.GetVehiclePS();
    if IsDefined(vps) {
      vps.SetDoorInteractionState(EVehicleDoor.seat_front_left, VehicleDoorInteractionState.Available, "EdgerunnersMikoshiVan");
      vps.SetDoorInteractionState(EVehicleDoor.seat_front_right, VehicleDoorInteractionState.Available, "EdgerunnersMikoshiVan");
    }
    spawnedVeh.ForceBrakesUntilStoppedOrFor(0.0);
    spawnedVeh.TurnEngineOn(true);

    let player: ref<GameObject> = this.GetLocalPlayer();
    let mf: ref<IMountingFacility> = GameInstance.GetMountingFacility(gi);
    if IsDefined(player) && IsDefined(mf) && !VehicleComponent.IsMountedToVehicle(gi, player) {
      let driverSlot: MountingSlotId = VehicleComponent.GetDriverSlotID();
      let req: ref<MountingRequest> = new MountingRequest();
      let lowInfo: MountingInfo;
      lowInfo.childId = player.GetEntityID();
      lowInfo.parentId = this.m_mikoshiVanID;
      lowInfo.slotId.id = driverSlot.id;
      req.lowLevelMountingInfo = lowInfo;
      let md: ref<MountEventData> = new MountEventData();
      md.slotName = driverSlot.id;
      md.mountParentEntityId = this.m_mikoshiVanID;
      md.isInstant = true;
      md.ignoreHLS = true;
      req.mountData = md;
      mf.Mount(req);
    }

    this.m_mikoshiVanMounted = true;
    this.m_mikoshiVanMountedStartSimTime = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    FTLog(s"[Edgerunners2076] TryHandleMikoshiVanSpawnFinished: mounted V into Arasaka van driver seat at (\(vanPos.X), \(vanPos.Y), \(vanPos.Z)), isFirstRun=\(this.m_mikoshiVanIsFirstRun).");

    if !this.m_mikoshiVanIsFirstRun {
      let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
      this.m_mikoshiVanEscapePending = false;
      if IsDefined(qs) && IsDefined(player) {
        qs.SetFact(EdgerunnersFacts.MikoshiRaidPhase(), 4);
        this.CompleteMikoshiRepeatRaidExtraction(gi, qs, player);
      }
    }
    return true;
  }

  public func TryHandleMikoshiVanDespawn(entityID: EntityID) -> Bool {
    if EntityID.IsDefined(this.m_mikoshiVanID) && Equals(entityID, this.m_mikoshiVanID) {
      let emptyID: EntityID;
      this.m_mikoshiVan = null;
      this.m_mikoshiVanID = emptyID;
      return true;
    }
    return false;
  }

  public const func ShouldSuppressMikoshiVanEarlyInit(vehicleObject: ref<WheeledObject>) -> Bool {
    if !IsDefined(vehicleObject) {
      return false;
    }
    if EntityID.IsDefined(this.m_mikoshiVanID) && Equals(vehicleObject.GetEntityID(), this.m_mikoshiVanID) {
      return true;
    }
    return this.m_mikoshiVanRequestID != 0u
      && vehicleObject.GetRecordID() == EdgerunnersConfig.MikoshiEscapeVanVehicleRecord();
  }

  private func RespawnNocturneOp55N1AfterRepeatRaid(gi: GameInstance, qs: ref<QuestsSystem>, notify: Bool) -> Void {
    if !GameInstance.IsValid(gi) || !IsDefined(qs) {
      return;
    }
    qs.SetFact(EdgerunnersFacts.NocturneDisabled(), 0);
    qs.SetFact(EdgerunnersFacts.NocturneQuestHash(), 0);
    qs.SetFact(n"q115_done", 0);

    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    if !IsDefined(jm) {
      return;
    }
    let notifyOpt: JournalNotifyOption = notify ? JournalNotifyOption.Notify : JournalNotifyOption.DoNotNotify;

    let soloEntry: wref<JournalEntry> = jm.GetEntryByString("quests/meta/09_solo", "gameJournalQuest");
    if IsDefined(soloEntry) {
      jm.ChangeEntryState("quests/meta/09_solo", "gameJournalQuest", gameJournalEntryState.Succeeded, notifyOpt);
    }

    let op55n1Quest: wref<JournalEntry> = jm.GetEntryByString("quests/meta/02_sickness", "gameJournalQuest");
    if IsDefined(op55n1Quest) {
      jm.ChangeEntryState("quests/meta/02_sickness", "gameJournalQuest", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
    }
    let op55n1Phase: wref<JournalEntry> = jm.GetEntryByString("quests/meta/02_sickness/q115", "gameJournalQuestPhase");
    if IsDefined(op55n1Phase) {
      jm.ChangeEntryState("quests/meta/02_sickness/q115", "gameJournalQuestPhase", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
    }
    let hanakoObj: wref<JournalEntry> = jm.GetEntryByString("quests/meta/02_sickness/q115/02_meet_hanako", "gameJournalQuestObjective");
    if IsDefined(hanakoObj) {
      jm.ChangeEntryState("quests/meta/02_sickness/q115/02_meet_hanako", "gameJournalQuestObjective", gameJournalEntryState.Inactive, JournalNotifyOption.DoNotNotify);
    }
    let stormObj: wref<JournalEntry> = jm.GetEntryByString("quests/meta/02_sickness/q115/02b_storm_arasaka_tower", "gameJournalQuestObjective");
    if IsDefined(stormObj) {
      jm.ChangeEntryState("quests/meta/02_sickness/q115/02b_storm_arasaka_tower", "gameJournalQuestObjective", gameJournalEntryState.Active, notifyOpt);
    }
    let stormPin: wref<JournalEntry> = jm.GetEntryByString("quests/meta/02_sickness/q115/02b_storm_arasaka_tower/pin_storm_arasaka_tower", "gameJournalQuestMultiMapPin");
    if IsDefined(stormPin) {
      jm.ChangeEntryState("quests/meta/02_sickness/q115/02b_storm_arasaka_tower/pin_storm_arasaka_tower", "gameJournalQuestMultiMapPin", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
    }
    FTLog(s"[Edgerunners2076] RespawnNocturneOp55N1AfterRepeatRaid: 09_solo=Succeeded, Nocturne Op55N1 (02_sickness + 02b_storm_arasaka_tower) respawned (notify=\(notify)).");
  }

  private func CompleteMikoshiRepeatRaidExtraction(gi: GameInstance, qs: ref<QuestsSystem>, player: ref<GameObject>) -> Void {
    if !IsDefined(qs) || !IsDefined(player) || qs.GetFact(EdgerunnersFacts.MikoshiRaidPhase()) < 4 {
      return;
    }
    // Idempotent latch + doorway re-entry hysteresis BEFORE awarding payout or cutting q115.
    qs.SetFact(EdgerunnersFacts.MikoshiRaidPhase(), 0);
    this.m_mikoshiDoorReentryLocked = true;

    let raidCount: Int32 = qs.GetFact(EdgerunnersFacts.MikoshiRaidCount());
    let eddies: Int32 = EdgerunnersConfig.MikoshiRaidPayoutEddies();
    let itemComps: Int32 = EdgerunnersConfig.MikoshiRaidPayoutItemComponents();
    let qhComps: Int32 = EdgerunnersConfig.MikoshiRaidPayoutQuickhackComponents();

    let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(gi);
    if IsDefined(ts) {
      ts.GiveItem(player, MarketSystem.Money(), eddies);
      ts.GiveItem(player, ItemID.FromTDBID(t"Items.LegendaryMaterial1"), itemComps);
      ts.GiveItem(player, ItemID.FromTDBID(t"Items.QuickHackLegendaryMaterial1"), qhComps);
    }

    let nextCount: Int32 = raidCount + 1;
    qs.SetFact(EdgerunnersFacts.MikoshiRaidCount(), nextCount);

    this.ClearScrollableDialogHub(207604);
    this.ClearScrollableDialogHub(207605);
    this.ClearScrollableDialogHub(207606);
    this.ClearMikoshiObjectivePin();
    this.CleanupMikoshiGuardsEncounter();
    this.StopMikoshiMusicIfPlaying(gi);

    // Trigger CR2W Patch A3 clean q115 cut & free-roam restore + belt-and-braces REDscript restore.
    qs.SetFact(EdgerunnersFacts.ReaperRaidExtractDone(), 1);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if IsDefined(fb) {
      fb.RestoreWorldAfterReaperRaidExtract();
      fb.ShowWarningBanner(s"ARASAKA DATA-HEIST COMPLETE (Raid #\(nextCount)) — +\(eddies) E$, +\(itemComps) Tier-5 Item & +\(qhComps) Tier-5 QH Components", 7.0, SimpleMessageType.Neutral, false);
    }
    this.RespawnNocturneOp55N1AfterRepeatRaid(gi, qs, true);
    this.m_repeatRaidOp55n1SettlePending = true;
    this.EnsureMonitorRunning();
    FTLog(s"[Edgerunners2076] CompleteMikoshiRepeatRaidExtraction: raid #\(nextCount) paid eddies=\(eddies), itemComps=\(itemComps), qhComps=\(qhComps). Door re-entry latched; op55n1 respawn queued.");
  }

  private func QueueMikoshiGuardSpawns(gi: GameInstance, records: array<TweakDBID>, positions: array<Vector4>, faceDir: Vector4) -> Bool {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    if !IsDefined(pss) {
      return false;
    }
    let rot: EulerAngles = Vector4.ToRotation(faceDir);
    rot.Pitch = 0.0;
    rot.Roll = 0.0;

    let queued: Int32 = 0;
    let i: Int32 = 0;
    while i < ArraySize(records) && i < ArraySize(positions) {
      let sp: Vector4 = positions[i];
      let xform: WorldTransform;
      WorldTransform.SetPosition(xform, sp);
      WorldTransform.SetOrientationFromDir(xform, faceDir);

      let reqID: Uint32 = pss.RequestUnitSpawn(records[i], xform);
      if reqID != 0u {
        let pending: ref<EdgerunnersPendingWaveSpawn> = new EdgerunnersPendingWaveSpawn();
        pending.requestID = reqID;
        pending.targetPos = sp;
        pending.targetRot = rot;
        pending.hasTargetTransform = true;
        ArrayPush(this.m_pendingMikoshiGuardRequests, pending);
        queued += 1;
      }
      i += 1;
    }
    return queued > 0;
  }

  private func SpawnMikoshiRepeatWave(gi: GameInstance, waveIdx: Int32) -> Bool {
    let records: array<TweakDBID>;
    let positions: array<Vector4>;
    let faceDir: Vector4 = Vector4(-1.0, 0.0, 0.0, 0.0);

    if waveIdx == 1 {
      // Wave 1 (12 elites): Flanks #q116_dvc_mikoshi_room_door (-1322.12, 141.50, -26.65) + 4 east-hall coords
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiNinja_Mantis");
      ArrayPush(positions, Vector4(-1329.5, 146.0, -26.65, 1.0));
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiHeavy_HMG");
      ArrayPush(positions, Vector4(-1332.5, 147.8, -26.65, 1.0));
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiNinja_Mantis");
      ArrayPush(positions, Vector4(-1335.5, 149.2, -26.65, 1.0));
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiNetrunner_Ma");
      ArrayPush(positions, Vector4(-1327.5, 148.5, -26.65, 1.0));

      ArrayPush(records, t"Character.Edgerunners2076_MikoshiNinja_Katana");
      ArrayPush(positions, Vector4(-1329.5, 137.0, -26.65, 1.0));
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiHeavy_Terminator");
      ArrayPush(positions, Vector4(-1332.5, 135.2, -26.65, 1.0));
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiNinja_Katana");
      ArrayPush(positions, Vector4(-1335.5, 133.8, -26.65, 1.0));
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiNetrunner_Wa");
      ArrayPush(positions, Vector4(-1327.5, 134.5, -26.65, 1.0));

      ArrayPush(records, t"Character.Edgerunners2076_MikoshiHeavy_HMG");
      ArrayPush(positions, Vector4(-1342.0, 151.0, -26.65, 1.0));
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiHeavy_Terminator");
      ArrayPush(positions, Vector4(-1342.0, 132.0, -26.65, 1.0));
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiNinja_Mantis");
      ArrayPush(positions, Vector4(-1346.0, 146.0, -26.65, 1.0));
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiNinja_Katana");
      ArrayPush(positions, Vector4(-1346.0, 137.0, -26.65, 1.0));
    } else if waveIdx == 2 {
      // Wave 2 (12 elites): Smasher's Hall mid/west flank with Heavy, Mech & Netrunners
      faceDir = Vector4(1.0, 0.0, 0.0, 0.0);
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiHeavy_HMG");
      ArrayPush(positions, Vector4(-1386.0, 154.0, -26.65, 1.0));
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiHeavy_Terminator");
      ArrayPush(positions, Vector4(-1386.0, 134.0, -26.65, 1.0));
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiMech_Minotaur");
      ArrayPush(positions, Vector4(-1372.0, 144.0, -26.65, 1.0));
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiNinja_Mantis");
      ArrayPush(positions, Vector4(-1360.0, 158.0, -26.65, 1.0));
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiNinja_Katana");
      ArrayPush(positions, Vector4(-1360.0, 130.0, -26.65, 1.0));
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiNetrunner_Ma");
      ArrayPush(positions, Vector4(-1350.0, 152.0, -26.65, 1.0));
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiNetrunner_Wa");
      ArrayPush(positions, Vector4(-1350.0, 136.0, -26.65, 1.0));

      ArrayPush(records, t"Character.Edgerunners2076_MikoshiHeavy_HMG");
      ArrayPush(positions, Vector4(-1380.0, 160.0, -26.65, 1.0));
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiHeavy_Terminator");
      ArrayPush(positions, Vector4(-1380.0, 129.0, -26.65, 1.0));
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiNinja_Mantis");
      ArrayPush(positions, Vector4(-1368.0, 154.0, -26.65, 1.0));
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiNinja_Katana");
      ArrayPush(positions, Vector4(-1368.0, 134.0, -26.65, 1.0));
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiHeavy_HMG");
      ArrayPush(positions, Vector4(-1355.0, 144.0, -26.65, 1.0));
    } else {
      // Wave 3 (12 elites): Full Arasaka Heavy + Dual Minotaur Mech Drop across Smasher's Hall
      faceDir = Vector4(1.0, 0.0, 0.0, 0.0);
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiMech_Minotaur");
      ArrayPush(positions, Vector4(-1388.0, 152.0, -26.65, 1.0));
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiMech_Minotaur");
      ArrayPush(positions, Vector4(-1388.0, 134.0, -26.65, 1.0));
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiHeavy_HMG");
      ArrayPush(positions, Vector4(-1374.0, 160.0, -26.65, 1.0));
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiHeavy_HMG");
      ArrayPush(positions, Vector4(-1374.0, 129.0, -26.65, 1.0));
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiHeavy_Terminator");
      ArrayPush(positions, Vector4(-1362.0, 150.0, -26.65, 1.0));
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiHeavy_Terminator");
      ArrayPush(positions, Vector4(-1362.0, 138.0, -26.65, 1.0));
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiNinja_Mantis");
      ArrayPush(positions, Vector4(-1348.0, 154.0, -26.65, 1.0));
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiNetrunner_Wa");
      ArrayPush(positions, Vector4(-1348.0, 134.0, -26.65, 1.0));

      ArrayPush(records, t"Character.Edgerunners2076_MikoshiHeavy_HMG");
      ArrayPush(positions, Vector4(-1382.0, 143.0, -26.65, 1.0));
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiNinja_Katana");
      ArrayPush(positions, Vector4(-1370.0, 152.0, -26.65, 1.0));
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiNinja_Mantis");
      ArrayPush(positions, Vector4(-1370.0, 136.0, -26.65, 1.0));
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiNetrunner_Ma");
      ArrayPush(positions, Vector4(-1354.0, 144.0, -26.65, 1.0));
    }

    let ok: Bool = this.QueueMikoshiGuardSpawns(gi, records, positions, faceDir);
    FTLog(s"[Edgerunners2076] SpawnMikoshiRepeatWave: wave=\(waveIdx), queued=\(ArraySize(records)), ok=\(ok).");
    return ok;
  }

  private func SpawnMikoshiNestCounterWave(gi: GameInstance, isRepeat: Bool) -> Bool {
    let records: array<TweakDBID>;
    let positions: array<Vector4>;
    let faceEast: Vector4 = Vector4(1.0, 0.0, 0.0, 0.0);

    // 1st-run escape = 12 main-floor units; Repeat raid = 16 main-floor units (Z=-26.65, ProbeIndoorGroundZ settled)
    // covering the initial Nest chokepoint, shared west corridor, Van branch, and Door branch.
    // 1) Initial Nest chokepoint (X = -1412..-1428)
    ArrayPush(records, t"Character.Edgerunners2076_MikoshiHeavy_Terminator");
    ArrayPush(positions, Vector4(-1412.0, 147.0, this.ProbeIndoorGroundZ(-1412.0, 147.0, -26.65), 1.0));
    ArrayPush(records, t"Character.Edgerunners2076_MikoshiNinja_Mantis");
    ArrayPush(positions, Vector4(-1415.0, 143.0, this.ProbeIndoorGroundZ(-1415.0, 143.0, -26.65), 1.0));
    ArrayPush(records, t"Character.Edgerunners2076_MikoshiNetrunner_Ma");
    ArrayPush(positions, Vector4(-1420.0, 150.0, this.ProbeIndoorGroundZ(-1420.0, 150.0, -26.65), 1.0));

    // 2) Shared west corridor (X = -1436..-1452)
    ArrayPush(records, t"Character.Edgerunners2076_MikoshiHeavy_HMG");
    ArrayPush(positions, Vector4(-1438.0, 146.0, this.ProbeIndoorGroundZ(-1438.0, 146.0, -26.65), 1.0));
    ArrayPush(records, t"Character.Edgerunners2076_MikoshiNinja_Mantis");
    ArrayPush(positions, Vector4(-1446.0, 150.0, this.ProbeIndoorGroundZ(-1446.0, 150.0, -26.65), 1.0));
    ArrayPush(records, t"Character.Edgerunners2076_MikoshiNetrunner_Ma");
    ArrayPush(positions, Vector4(-1452.0, 142.0, this.ProbeIndoorGroundZ(-1452.0, 142.0, -26.65), 1.0));

    // 3) Van branch (X = -1462..-1480, Y = 150..158)
    ArrayPush(records, t"Character.Edgerunners2076_MikoshiHeavy_Terminator");
    ArrayPush(positions, Vector4(-1464.0, 152.0, this.ProbeIndoorGroundZ(-1464.0, 152.0, -26.65), 1.0));
    ArrayPush(records, t"Character.Edgerunners2076_MikoshiNinja_Katana");
    ArrayPush(positions, Vector4(-1472.0, 155.0, this.ProbeIndoorGroundZ(-1472.0, 155.0, -26.65), 1.0));
    ArrayPush(records, t"Character.Edgerunners2076_MikoshiHeavy_HMG");
    ArrayPush(positions, Vector4(-1478.0, 157.0, this.ProbeIndoorGroundZ(-1478.0, 157.0, -26.65), 1.0));

    // 4) Door branch (X = -1454..-1470, Y = 104..132)
    ArrayPush(records, t"Character.Edgerunners2076_MikoshiHeavy_Terminator");
    ArrayPush(positions, Vector4(-1456.0, 128.0, this.ProbeIndoorGroundZ(-1456.0, 128.0, -26.65), 1.0));
    ArrayPush(records, t"Character.Edgerunners2076_MikoshiNinja_Mantis");
    ArrayPush(positions, Vector4(-1463.0, 116.0, this.ProbeIndoorGroundZ(-1463.0, 116.0, -26.65), 1.0));
    ArrayPush(records, t"Character.Edgerunners2076_MikoshiNetrunner_Wa");
    ArrayPush(positions, Vector4(-1469.0, 106.0, this.ProbeIndoorGroundZ(-1469.0, 106.0, -26.65), 1.0));

    if isRepeat {
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiHeavy_HMG");
      ArrayPush(positions, Vector4(-1424.0, 147.0, this.ProbeIndoorGroundZ(-1424.0, 147.0, -26.65), 1.0));
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiNinja_Katana");
      ArrayPush(positions, Vector4(-1428.0, 144.0, this.ProbeIndoorGroundZ(-1428.0, 144.0, -26.65), 1.0));
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiNetrunner_Wa");
      ArrayPush(positions, Vector4(-1475.0, 154.0, this.ProbeIndoorGroundZ(-1475.0, 154.0, -26.65), 1.0));
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiHeavy_HMG");
      ArrayPush(positions, Vector4(-1466.0, 110.0, this.ProbeIndoorGroundZ(-1466.0, 110.0, -26.65), 1.0));
    }

    let ok: Bool = this.QueueMikoshiGuardSpawns(gi, records, positions, faceEast);
    FTLog(s"[Edgerunners2076] SpawnMikoshiNestCounterWave: isRepeat=\(isRepeat), queued=\(ArraySize(records)), ok=\(ok).");
    return ok;
  }

  private func SpawnMikoshiLobbyAmbushWave(gi: GameInstance, isRepeat: Bool) -> Bool {
    let records: array<TweakDBID>;
    let positions: array<Vector4>;
    // Facing North (+Y) toward V arriving in the Lobby near the elevators at (-1443.5, 148.0, 15.35)
    let faceNorth: Vector4 = Vector4(0.0, 1.0, 0.0, 0.0);

    // 1st-run escape = 6 baseline units; Repeat raid = 9 plateau units.
    ArrayPush(records, t"Character.Edgerunners2076_MikoshiHeavy_HMG");
    ArrayPush(positions, Vector4(-1449.0, 150.0, 15.35, 1.0));
    ArrayPush(records, t"Character.Edgerunners2076_MikoshiHeavy_Terminator");
    ArrayPush(positions, Vector4(-1438.0, 150.0, 15.35, 1.0));
    ArrayPush(records, t"Character.Edgerunners2076_MikoshiNinja_Mantis");
    ArrayPush(positions, Vector4(-1450.5, 141.0, 15.35, 1.0));
    ArrayPush(records, t"Character.Edgerunners2076_MikoshiNinja_Katana");
    ArrayPush(positions, Vector4(-1437.0, 141.0, 15.35, 1.0));
    ArrayPush(records, t"Character.Edgerunners2076_MikoshiNetrunner_Ma");
    ArrayPush(positions, Vector4(-1448.0, 130.0, 15.35, 1.0));
    ArrayPush(records, t"Character.Edgerunners2076_MikoshiNetrunner_Wa");
    ArrayPush(positions, Vector4(-1439.0, 130.0, 15.35, 1.0));
    if isRepeat {
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiMech_Minotaur");
      ArrayPush(positions, Vector4(-1443.5, 136.0, 15.35, 1.0));
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiHeavy_HMG");
      ArrayPush(positions, Vector4(-1443.5, 128.0, 15.35, 1.0));
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiHeavy_Terminator");
      ArrayPush(positions, Vector4(-1443.5, 145.0, 15.35, 1.0));
    }

    let ok: Bool = this.QueueMikoshiGuardSpawns(gi, records, positions, faceNorth);
    FTLog(s"[Edgerunners2076] SpawnMikoshiLobbyAmbushWave: isRepeat=\(isRepeat), queued=\(ArraySize(records)), ok=\(ok).");
    return ok;
  }

  private func SpawnMikoshiGuards(gi: GameInstance) -> Bool {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    if !IsDefined(pss) {
      return false;
    }

    let records: array<TweakDBID>;
    let positions: array<Vector4>;

    // Left (+Y) flank of #q116_dvc_mikoshi_room_door (-1322.12, 141.50, -26.65): 3 Ninjas + 1 Netrunner
    ArrayPush(records, t"Character.Edgerunners2076_MikoshiNinja_Mantis");
    ArrayPush(positions, Vector4(-1329.5, 146.0, -26.65, 1.0));
    ArrayPush(records, t"Character.Edgerunners2076_MikoshiNinja_Katana");
    ArrayPush(positions, Vector4(-1332.5, 147.8, -26.65, 1.0));
    ArrayPush(records, t"Character.Edgerunners2076_MikoshiNinja_Mantis");
    ArrayPush(positions, Vector4(-1335.5, 149.2, -26.65, 1.0));
    ArrayPush(records, t"Character.Edgerunners2076_MikoshiNetrunner_Ma");
    ArrayPush(positions, Vector4(-1327.5, 148.5, -26.65, 1.0));

    // Right (-Y) flank of #q116_dvc_mikoshi_room_door (-1322.12, 141.50, -26.65): 3 Ninjas + 1 Netrunner
    ArrayPush(records, t"Character.Edgerunners2076_MikoshiNinja_Katana");
    ArrayPush(positions, Vector4(-1329.5, 137.0, -26.65, 1.0));
    ArrayPush(records, t"Character.Edgerunners2076_MikoshiNinja_Mantis");
    ArrayPush(positions, Vector4(-1332.5, 135.2, -26.65, 1.0));
    ArrayPush(records, t"Character.Edgerunners2076_MikoshiNinja_Katana");
    ArrayPush(positions, Vector4(-1335.5, 133.8, -26.65, 1.0));
    ArrayPush(records, t"Character.Edgerunners2076_MikoshiNetrunner_Wa");
    ArrayPush(positions, Vector4(-1327.5, 134.5, -26.65, 1.0));

    let faceWest: Vector4 = Vector4(-1.0, 0.0, 0.0, 0.0);
    let westRot: EulerAngles = Vector4.ToRotation(faceWest);
    westRot.Pitch = 0.0;
    westRot.Roll = 0.0;

    let i: Int32 = 0;
    while i < ArraySize(records) {
      let sp: Vector4 = positions[i];
      let xform: WorldTransform;
      WorldTransform.SetPosition(xform, sp);
      WorldTransform.SetOrientationFromDir(xform, faceWest);

      let reqID: Uint32 = pss.RequestUnitSpawn(records[i], xform);
      if reqID != 0u {
        let pending: ref<EdgerunnersPendingWaveSpawn> = new EdgerunnersPendingWaveSpawn();
        pending.requestID = reqID;
        pending.targetPos = sp;
        pending.targetRot = westRot;
        pending.hasTargetTransform = true;
        ArrayPush(this.m_pendingMikoshiGuardRequests, pending);
      }
      i += 1;
    }

    FTLog(s"[Edgerunners2076] SpawnMikoshiGuards: queued \(ArraySize(this.m_pendingMikoshiGuardRequests)) elite Arasaka guards flanking Mikoshi entrance.");
    return ArraySize(this.m_pendingMikoshiGuardRequests) > 0;
  }

  private const func FindPendingMikoshiGuardIndex(requestID: Uint32) -> Int32 {
    let i: Int32 = 0;
    while i < ArraySize(this.m_pendingMikoshiGuardRequests) {
      if IsDefined(this.m_pendingMikoshiGuardRequests[i]) && this.m_pendingMikoshiGuardRequests[i].requestID == requestID {
        return i;
      }
      i += 1;
    }
    return -1;
  }

  private func TryHandleMikoshiGuardSpawnFinished(requestResult: SpawnRequestResult) -> Bool {
    let idx: Int32 = this.FindPendingMikoshiGuardIndex(requestResult.requestID);
    if idx < 0 {
      return false;
    }
    let pending: ref<EdgerunnersPendingWaveSpawn> = this.m_pendingMikoshiGuardRequests[idx];
    ArrayErase(this.m_pendingMikoshiGuardRequests, idx);
    if !requestResult.success {
      return true;
    }

    let gi: GameInstance = this.GetGameInstance();
    let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(gi);
    let player: ref<GameObject> = this.GetLocalPlayer();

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
          agent.SetAttitudeGroup(n"enemyHostile");
          if IsDefined(player) && IsDefined(player.GetAttitudeAgent()) {
            agent.SetAttitudeTowards(player.GetAttitudeAgent(), EAIAttitude.AIA_Hostile);
          }
        }
        NPCStatesComponent.AlertPuppet(npc);

        let rec: ref<EdgerunnersWaveEnemy> = new EdgerunnersWaveEnemy();
        rec.entityID = npc.GetEntityID();
        rec.puppet = npc;
        ArrayPush(this.m_mikoshiGuards, rec);

        // Repeat-raid fixed-tier HP multiplier (applied ONLY on repeat raids, never 1st-run escape).
        let qsHp: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
        if IsDefined(qsHp)
          && qsHp.GetFact(EdgerunnersFacts.MikoshiFirstDone()) >= 1
          && qsHp.GetFact(EdgerunnersFacts.FirstEscapePhase()) == 0 {
          let hpMult: Float = EdgerunnersConfig.MikoshiRaidHpMultiplier();
          if hpMult > 1.0 {
            let ss: ref<StatsSystem> = GameInstance.GetStatsSystem(gi);
            let statsID: StatsObjectID = Cast<StatsObjectID>(npc.GetEntityID());
            if IsDefined(ss) {
              let hpMod: ref<gameStatModifierData> = RPGManager.CreateStatModifier(gamedataStatType.Health, gameStatModifierType.Multiplier, hpMult);
              ss.AddModifier(statsID, hpMod);
            }
            let spsHp: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(gi);
            if IsDefined(spsHp) {
              spsHp.RequestSettingStatPoolValueIgnoreChangeMode(statsID, gamedataStatPoolType.Health, 100.0, null, true);
            }
          }
        }

        if this.m_mikoshiGuardsAggroed && IsDefined(player) {
          this.AggroSingleMikoshiGuard(npc, player);
        }
      }
      i += 1;
    }
    return true;
  }

  private func AggroSingleMikoshiGuard(npc: ref<NPCPuppet>, player: ref<GameObject>) -> Void {
    if !IsDefined(npc) || !IsDefined(player) || npc.IsDead() || ScriptedPuppet.IsDefeated(npc) {
      return;
    }
    let agent: ref<AttitudeAgent> = npc.GetAttitudeAgent();
    if IsDefined(agent) {
      agent.SetAttitudeGroup(n"enemyHostile");
      if IsDefined(player.GetAttitudeAgent()) {
        agent.SetAttitudeTowards(player.GetAttitudeAgent(), EAIAttitude.AIA_Hostile);
      }
    }
    TargetTrackingExtension.InjectThreat(npc, player, 1.0);
    let ttc: ref<TargetTrackerComponent> = npc.GetTargetTrackerComponent();
    if IsDefined(ttc) {
      ttc.AddThreat(player, true, player.GetWorldPosition(), 1.0, 120.0, true);
    }
    TargetTrackingExtension.SetThreatPersistence(npc, player, true, 1u);
    SenseComponent.RequestMainPresetChange(npc, "Combat");
    NPCPuppet.ChangeHighLevelState(npc, gamedataNPCHighLevelState.Combat);
    AIActionHelper.TryStartCombatWithTarget(npc, player);
  }

  private func AggroAllMikoshiGuards(player: ref<GameObject>) -> Void {
    if !IsDefined(player) {
      return;
    }
    let i: Int32 = 0;
    while i < ArraySize(this.m_mikoshiGuards) {
      let rec: ref<EdgerunnersWaveEnemy> = this.m_mikoshiGuards[i];
      if IsDefined(rec) && IsDefined(rec.puppet) && !rec.puppet.IsDead() && !ScriptedPuppet.IsDefeated(rec.puppet) {
        this.AggroSingleMikoshiGuard(rec.puppet, player);
      }
      i += 1;
    }
  }

  public func CleanupMikoshiGuardsEncounter() -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(this.GetGameInstance());
    let i: Int32 = 0;
    while i < ArraySize(this.m_pendingMikoshiGuardRequests) {
      if IsDefined(pss) && IsDefined(this.m_pendingMikoshiGuardRequests[i]) {
        pss.CancelSpawnRequest(this.m_pendingMikoshiGuardRequests[i].requestID);
      }
      i += 1;
    }
    ArrayClear(this.m_pendingMikoshiGuardRequests);

    let j: Int32 = 0;
    while j < ArraySize(this.m_mikoshiGuards) {
      let rec: ref<EdgerunnersWaveEnemy> = this.m_mikoshiGuards[j];
      if IsDefined(pss) && IsDefined(rec) && EntityID.IsDefined(rec.entityID)
        && IsDefined(rec.puppet) && !rec.puppet.IsDead() && !ScriptedPuppet.IsDefeated(rec.puppet) {
        pss.RequestDespawn(rec.entityID);
      }
      j += 1;
    }
    ArrayClear(this.m_mikoshiGuards);

    this.m_mikoshiGuardsSpawnedThisVisit = false;
    this.m_mikoshiGuardsAggroed = false;
    this.m_mikoshiGuardCombatRefreshTicks = 0;
    this.m_mikoshiRaidWaveIndex = 0;
    this.m_mikoshiRaidNestWaveSpawned = false;
    this.m_mikoshiRaidLobbyWaveSpawned = false;
  }

  private const func NeedsMikoshiDoorFallback(qs: ref<QuestsSystem>) -> Bool {
    if !IsDefined(qs) {
      return false;
    }
    if qs.GetFact(EdgerunnersFacts.FirstEscapePhase()) == 3
      || qs.GetFact(EdgerunnersFacts.MikoshiRaidPhase()) >= 2 {
      return true;
    }
    if qs.GetFact(EdgerunnersFacts.MikoshiFirstDone()) >= 1
      && qs.GetFact(EdgerunnersFacts.MikoshiRaidPhase()) <= 1 {
      return false;
    }
    return qs.GetFact(EdgerunnersFacts.SmasherDefeated()) == 1
      && qs.GetFact(n"q116_smasher_defeated") == 1
      && qs.GetFact(n"q115_done") == 0
      && qs.GetFact(n"q115_did_it_solo") == 0;
  }

  private func ForceOpenMikoshiReturnDoors(gi: GameInstance) -> Void {
    this.TryForceOpenDoorByNodeRef(gi, "#q116_dvc_mikoshi_room_door");
    this.TryForceOpenDoorByNodeRef(gi, "#q116_dvc_smasher_lockdown_gate");
    this.TryForceOpenDoorByNodeRef(gi, "#q116_dvc_smasher_lockdown_gate_002");
    this.TryForceOpenDoorByNodeRef(gi, "#q116_dvc_gate_netrunner_basement_03");
    this.TryForceOpenDoorByNodeRef(gi, "#q115_netrunner_nest_big_door_001");
  }

  private func TryOpenMikoshiDoorsFallback(gi: GameInstance, player: ref<GameObject>) -> Void {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if IsDefined(qs)
      && (qs.GetFact(EdgerunnersFacts.FirstEscapePhase()) == 3
        || qs.GetFact(EdgerunnersFacts.MikoshiRaidPhase()) >= 3) {
      this.ForceOpenMikoshiReturnDoors(gi);
      return;
    }
    this.TryForceOpenDoorByNodeRef(gi, "#q116_dvc_mikoshi_room_door");
  }

  private func TryForceLockDoorByNodeRef(gi: GameInstance, nodeRefStr: String) -> Void {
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
    let doorPS: ref<DoorControllerPS> = door.GetDevicePS();
    if !IsDefined(doorPS) {
      return;
    }
    if !doorPS.IsOpen() && doorPS.IsLocked() {
      return;
    }
    let psSys: ref<GamePersistencySystem> = GameInstance.GetPersistencySystem(gi);
    if !IsDefined(psSys) {
      return;
    }
    let typeEvt: ref<SetDoorType> = new SetDoorType();
    typeEvt.doorTypeSideOne = EDoorType.INTERACTIVE;
    typeEvt.doorTypeSideTwo = EDoorType.INTERACTIVE;
    door.QueueEvent(typeEvt);

    let closeEvt: ref<QuestForceClose> = new QuestForceClose();
    closeEvt.clearanceLevel = DefaultActionsParametersHolder.GetQuestClearance();
    closeEvt.SetUp(doorPS);
    closeEvt.SetProperties(1.0);
    psSys.QueuePSDeviceEvent(closeEvt);

    let lockEvt: ref<QuestForceLock> = new QuestForceLock();
    lockEvt.clearanceLevel = DefaultActionsParametersHolder.GetQuestClearance();
    lockEvt.SetUp(doorPS);
    lockEvt.SetProperties();
    psSys.QueuePSDeviceEvent(lockEvt);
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

  private const func IsNocturneQ115JournalActive(qs: ref<QuestsSystem>) -> Bool {
    if !IsDefined(qs) {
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

  private func EnsureStormArasakaObjectiveActive() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if !IsDefined(qs) || qs.GetFact(EdgerunnersFacts.NocturneDisabled()) != 0 || !this.IsNocturneQ115JournalActive(qs) {
      return;
    }
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    if !IsDefined(jm) {
      return;
    }
    let objPath: String = "quests/meta/02_sickness/q115/02b_storm_arasaka_tower";
    let pinPath: String = "quests/meta/02_sickness/q115/02b_storm_arasaka_tower/pin_storm_arasaka_tower";
    let objEntry: wref<JournalEntry> = jm.GetEntryByString(objPath, "gameJournalQuestObjective");
    if IsDefined(objEntry) && !Equals(jm.GetEntryState(objEntry), gameJournalEntryState.Active) {
      jm.ChangeEntryState(objPath, "gameJournalQuestObjective", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
    }
    let pinEntry: wref<JournalEntry> = jm.GetEntryByString(pinPath, "gameJournalQuestMultiMapPin");
    if IsDefined(pinEntry) && !Equals(jm.GetEntryState(pinEntry), gameJournalEntryState.Active) {
      jm.ChangeEntryState(pinPath, "gameJournalQuestMultiMapPin", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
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
      && qs.GetFact(EdgerunnersFacts.CfgEmbersTrapOff()) == 0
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
    let elev: wref<GameObject>;
    if LiftDevice.GetCurrentElevator(gi, elev) && IsDefined(elev) {
      let stopEvt: ref<QuestStopElevator> = new QuestStopElevator();
      stopEvt.SetProperties();
      elev.QueueEvent(stopEvt);
    }
    FTLog("[Edgerunners2076] TriggerEmbersElevatorTrap: Arasaka security override engaged in Embers elevator (lift halted).");
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if IsDefined(fb) {
      fb.PlayWave2VoiceLine("Faraday", n"Edgerunners2076_VO_faraday_003", "You really walked into Embers, V? Arasaka sends its regards.", "er2076_047", 5.0);
      let dsEmbers: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
      if IsDefined(dsEmbers) {
        if this.m_embersTraceStartDelayID != GetInvalidDelayID() {
          dsEmbers.CancelDelay(this.m_embersTraceStartDelayID);
        }
        this.m_embersTraceStartDelayID = dsEmbers.DelayCallback(
          EdgerunnersWave2VoiceDelayCallback.Create(this, 6),
          1.8,
          false
        );
      } else {
        fb.StartFaradayNetrunnerTraceSequence();
      }
    }
  }

  private const func NeedsDirectReaperRecovery(qs: ref<QuestsSystem>) -> Bool {
    return IsDefined(qs)
      && qs.GetFact(EdgerunnersFacts.TriggerDirectReaper()) == 1
      && qs.GetFact(n"im_sorry_little_one") == 0
      && qs.GetFact(n"q115_done") == 0;
  }

  public const func IsDirectReaperAvailable(qs: ref<QuestsSystem>) -> Bool {
    if !IsDefined(qs) {
      return false;
    }
    if qs.GetFact(EdgerunnersFacts.MikoshiRaidPhase()) >= 1
      || qs.GetFact(EdgerunnersFacts.FirstEscapePhase()) >= 1
      || qs.GetFact(EdgerunnersFacts.Q116CyberspaceActive()) >= 1 {
      return false;
    }
    let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(this.GetGameInstance()));
    if now - this.m_lastReaperLaunchSimTime < 10.0 {
      return false;
    }
    let triggerVal: Int32 = qs.GetFact(EdgerunnersFacts.TriggerDirectReaper());
    if triggerVal == 0
      || this.NeedsDirectReaperRecovery(qs)
      || qs.GetFact(n"q115_done") >= 1
      || qs.GetFact(n"q115_did_it_solo") >= 1
      || qs.GetFact(EdgerunnersFacts.Q203OptOut()) >= 2
      || qs.GetFact(EdgerunnersFacts.Q204OptOut()) >= 1
      || (qs.GetFact(n"q115_active") == 0
        && (qs.GetFact(EdgerunnersFacts.MikoshiFirstDone()) >= 1
          || qs.GetFact(EdgerunnersFacts.MikoshiRaidCount()) >= 1)) {
      return true;
    }
    return false;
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
    // Backfill MikoshiFirstDone BEFORE resetting per-run facts on replay.
    EdgerunnersStateSystem.SyncMikoshiFirstDoneBackfill(qs);
    this.m_lastReaperLaunchSimTime = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    let fbReaperSnap: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    let playerReaperSnap: ref<GameObject> = this.GetLocalPlayer();
    if IsDefined(fbReaperSnap) && IsDefined(playerReaperSnap) {
      fbReaperSnap.SnapshotPlayerWeaponLoadout(playerReaperSnap);
    }

    let isReplay: Bool = qs.GetFact(EdgerunnersFacts.TriggerDirectReaper()) != 0
      || qs.GetFact(n"q115_done") >= 1
      || qs.GetFact(n"q115_did_it_solo") >= 1
      || qs.GetFact(EdgerunnersFacts.Q203OptOut()) >= 2
      || qs.GetFact(EdgerunnersFacts.Q204OptOut()) >= 1
      || qs.GetFact(EdgerunnersFacts.MikoshiFirstDone()) >= 1
      || qs.GetFact(EdgerunnersFacts.MikoshiRaidCount()) >= 1;
    if isReplay {
      // Reset per-run Reaper facts while strictly PRESERVING SmasherDefeated, MikoshiFirstDone, MikoshiRaidCount, Q203OptOut, and Q204OptOut.
      qs.SetFact(n"q115_active", 0);
      qs.SetFact(n"q115_done", 0);
      qs.SetFact(n"q115_did_it_solo", 0);
      qs.SetFact(n"q116_smasher_defeated", 0);
      qs.SetFact(EdgerunnersFacts.ReaperDeathCredits(), 0);
      if qs.GetFact(EdgerunnersFacts.Q203OptOut()) == 0 && qs.GetFact(EdgerunnersFacts.Q204OptOut()) == 0 {
        qs.SetFact(EdgerunnersFacts.Q203LeftAfterlife(), 0);
        qs.SetFact(EdgerunnersFacts.EpilogueFreeroamRestored(), 0);
      }
      qs.SetFact(EdgerunnersFacts.MikoshiRaidPhase(), 0);
      qs.SetFact(EdgerunnersFacts.ReaperRaidExtractDone(), 0);
      qs.SetFact(EdgerunnersFacts.FirstEscapePhase(), 0);
      qs.SetFact(EdgerunnersFacts.Q116CyberspaceActive(), 0);
      qs.SetFact(EdgerunnersFacts.MikoshiChoicePending(), 0);
      qs.SetFact(EdgerunnersFacts.MikoshiChoice(), 0);
      this.CleanupMikoshiGuardsEncounter();
    } else {
      qs.SetFact(EdgerunnersFacts.MikoshiRaidPhase(), 0);
      qs.SetFact(EdgerunnersFacts.ReaperRaidExtractDone(), 0);
      qs.SetFact(EdgerunnersFacts.FirstEscapePhase(), 0);
      qs.SetFact(EdgerunnersFacts.MikoshiChoicePending(), 0);
      qs.SetFact(EdgerunnersFacts.MikoshiChoice(), 0);
      qs.SetFact(EdgerunnersFacts.Q116CyberspaceActive(), 0);
    }

    if qs.GetFact(EdgerunnersFacts.MikoshiFirstDone()) >= 1 {
      let stateSysReplay: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
      if IsDefined(stateSysReplay) {
        stateSysReplay.SyncPostMikoshiJohnnySuppression();
      }
    }

    if qs.GetFact(EdgerunnersFacts.NocturneDisabled()) == 1 && qs.GetFact(n"q115_active") == 1 {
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
      if IsDefined(objEntry) && Equals(jm.GetEntryState(objEntry), gameJournalEntryState.Active) {
        jm.ChangeEntryState(objPath, "gameJournalQuestObjective", gameJournalEntryState.Succeeded, JournalNotifyOption.DoNotNotify);
      }
      let pinEntry: wref<JournalEntry> = jm.GetEntryByString(pinPath, "gameJournalQuestMultiMapPin");
      if IsDefined(pinEntry) && Equals(jm.GetEntryState(pinEntry), gameJournalEntryState.Active) {
        jm.ChangeEntryState(pinPath, "gameJournalQuestMultiMapPin", gameJournalEntryState.Succeeded, JournalNotifyOption.DoNotNotify);
      }
      let distractPath: String = "quests/side_quest/edgerunners_2076/phase_main/04c_arasaka_distraction";
      let distractEntry: wref<JournalEntry> = jm.GetEntryByString(distractPath, "gameJournalQuestObjective");
      if IsDefined(distractEntry) && Equals(jm.GetEntryState(distractEntry), gameJournalEntryState.Active) {
        this.SetJournalObjectiveState(jm, "04c_arasaka_distraction", gameJournalEntryState.Succeeded, false);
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
    FTLog(s"[Edgerunners2076] TriggerDirectReaperAssault: launched direct Arasaka Tower solo assault (isReplay=\(isReplay), smasherDefeated=\(qs.GetFact(EdgerunnersFacts.SmasherDefeated()))).");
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
    this.EnsureMonitorRunning();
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
      let pinEntry: wref<JournalEntry> = jm.GetEntryByString(pinPath, "gameJournalQuestMultiMapPin");
      if IsDefined(pinEntry) {
        jm.ChangeEntryState(pinPath, "gameJournalQuestMultiMapPin", gameJournalEntryState.Inactive, JournalNotifyOption.DoNotNotify);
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
    let gi: GameInstance = GetGameInstance();
    if EdgerunnersStateSystem.IsDeadRomanceContactId(gi, NameToString(request.caller)) {
      return true;
    }
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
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
    this.EnsureMonitorRunning();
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
    stateSys.EnsurePreEncounterCountdownsArmed();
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
      let pinEntry: wref<JournalEntry> = jm.GetEntryByString(pinPath, "gameJournalQuestMultiMapPin");
      if IsDefined(pinEntry) {
        jm.ChangeEntryState(pinPath, "gameJournalQuestMultiMapPin", gameJournalEntryState.Inactive, JournalNotifyOption.DoNotNotify);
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
        fb.PlayVAcceptKiwiTrackerLine();
        fb.ShowMysteriousStrangerUnlockedPopup();
      } else {
        fb.PlayWave2VoiceLine("Kiwi", n"Edgerunners2076_VO_kiwi_006", "Suit yourself. Stay clear of Corpo Plaza if you like breathing.", "er2076_038", 4.5);
      }
    }
    this.SyncEdgerunnersJournalStage();
    this.SyncHudTrackerIfChanged();
  }

  private func RegisterGasStationDumpsterMappin() -> Void {
    this.UnregisterGasStationKiwiMappin();
    if this.HasNativeJournalPinPositionForObjective("03b_save_kiwi") {
      return;
    }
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

  // Two-pass Static/Terrain ground probe (+2.5..-6.0 headroom first, then +35..-60 outdoor fallback)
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
    if EdgerunnersEncounterSystem.RaycastGround(sqs, top, bottom, trace) {
      return trace.position.Z + 0.35;
    }

    top.Z = fallbackZ + 35.0;
    bottom.Z = fallbackZ - 60.0;
    if EdgerunnersEncounterSystem.RaycastGround(sqs, top, bottom, trace) {
      return trace.position.Z + 0.35;
    }
    return fallbackZ + 0.35;
  }

  // Single-pass bounded Static/Terrain ground probe (no +35m sky fallback) so NPCs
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
    if EdgerunnersEncounterSystem.RaycastGround(sqs, top, bottom, trace)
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

  public const func GetFirstAliveWaveEnemyPuppet() -> ref<NPCPuppet> {
    let i: Int32 = 0;
    while i < ArraySize(this.m_waveEnemies) {
      let e: ref<EdgerunnersWaveEnemy> = this.m_waveEnemies[i];
      if IsDefined(e) && IsDefined(e.puppet) && e.puppet.IsAttached() && !e.puppet.IsDead() && !ScriptedPuppet.IsDefeated(e.puppet) {
        return e.puppet;
      }
      i += 1;
    }
    return null;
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
    if !this.m_hasContainerPos || !EdgerunnersConfig.ShowTempImmunoblockerMarker() || this.HasNativeJournalPinPositionForObjective("03_badlands_extract") {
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
    if this.HasActiveNativeJournalPinPosition() {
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

  private const func TryGetExpectedObjectiveAnchor(objId: String, out expectedPos: Vector4) -> Bool {
    if Equals(objId, "01_talk_kiwi") {
      expectedPos = EdgerunnersConfig.AfterlifeFrontEntrancePosition();
      return true;
    }
    if Equals(objId, "01b_scav_test") {
      expectedPos = EdgerunnersConfig.WatsonScavAmbushAnchorPosition();
      return true;
    }
    if Equals(objId, "02_badlands_honeypot") {
      expectedPos = EdgerunnersConfig.BadlandsSpawnPosition();
      return true;
    }
    if Equals(objId, "03_badlands_extract") {
      expectedPos = EdgerunnersConfig.BadlandsContainerPosition();
      return true;
    }
    if Equals(objId, "03b_save_kiwi") {
      expectedPos = EdgerunnersConfig.BadlandsGasStationDumpsterPosition();
      return true;
    }
    if Equals(objId, "04_corpo_plaza") {
      expectedPos = EdgerunnersConfig.CorpoPlazaCenterPosition();
      return true;
    }
    if Equals(objId, "04b_meet_hanako_embers") {
      expectedPos.X = -1790.16; expectedPos.Y = -481.79; expectedPos.Z = 12.23; expectedPos.W = 1.0;
      return true;
    }
    if Equals(objId, "04c_arasaka_distraction") || Equals(objId, "02b_storm_arasaka_tower") {
      expectedPos.X = -1445.65; expectedPos.Y = 105.50; expectedPos.Z = 15.35; expectedPos.W = 1.0;
      return true;
    }
    if Equals(objId, "04d_finish_faraday") {
      expectedPos = EdgerunnersConfig.CorpoPlazaFaradaySpawnPosition();
      return true;
    }
    if Equals(objId, "01_head_to_apartment") || Equals(objId, "02_hangout_ozob") {
      expectedPos = EdgerunnersConfig.PlayerApartmentAnchorPosition(0);
      return true;
    }
    return false;
  }

  private const func IsResolvedPinPosValid(objId: String, pos: Vector4) -> Bool {
    if AbsF(pos.X) <= 50.0 && AbsF(pos.Y) <= 50.0 {
      return false;
    }
    let expectedPos: Vector4;
    if this.TryGetExpectedObjectiveAnchor(objId, expectedPos) {
      return Vector4.Distance2D(pos, expectedPos) <= 50.0;
    }
    return true;
  }

  private func TryPinObjectiveToExactPosition(jm: ref<JournalManager>, ms: ref<MappinSystem>, phasePath: String, objPath: String, targetPos: Vector4) -> Bool {
    if !IsDefined(jm) || !IsDefined(ms) {
      return false;
    }
    let phaseEntry: wref<JournalEntry> = jm.GetEntryByString(phasePath, "gameJournalQuestPhase");
    let objEntry: wref<JournalEntry> = jm.GetEntryByString(objPath, "gameJournalQuestObjective");
    if !IsDefined(phaseEntry) || !IsDefined(objEntry) {
      return false;
    }
    if !Equals(jm.GetEntryState(objEntry), gameJournalEntryState.Active) {
      return false;
    }
    let pinObj: wref<IMappin> = ms.GetMappinFromObjective(phaseEntry, objEntry);
    if !IsDefined(pinObj) {
      return false;
    }
    let curPos: Vector4 = pinObj.GetWorldPosition();
    if Vector4.Distance2D(curPos, targetPos) > 15.0 {
      let pinId: NewMappinID = pinObj.GetNewMappinID();
      ms.SetMappinPosition(pinId, targetPos);
      curPos = pinObj.GetWorldPosition();
      if Vector4.Distance2D(curPos, targetPos) > 50.0 || (AbsF(curPos.X) <= 50.0 && AbsF(curPos.Y) <= 50.0) {
        ms.SetMappinActive(pinId, false);
        return false;
      }
    }
    return Vector4.Distance2D(curPos, targetPos) <= 50.0 && (AbsF(curPos.X) > 50.0 || AbsF(curPos.Y) > 50.0);
  }

  public func SyncAllActiveNativeQuestMappinPositions() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(gi);
    if !IsDefined(jm) || !IsDefined(ms) {
      return;
    }
    let mainPhase: String = "quests/side_quest/edgerunners_2076/phase_main";
    let embersPos: Vector4;
    embersPos.X = -1790.16; embersPos.Y = -481.79; embersPos.Z = 12.23; embersPos.W = 1.0;
    let arasakaPos: Vector4;
    arasakaPos.X = -1445.65; arasakaPos.Y = 105.50; arasakaPos.Z = 15.35; arasakaPos.W = 1.0;

    this.TryPinObjectiveToExactPosition(jm, ms, mainPhase, s"\(mainPhase)/01_talk_kiwi", EdgerunnersConfig.AfterlifeFrontEntrancePosition());
    this.TryPinObjectiveToExactPosition(jm, ms, mainPhase, s"\(mainPhase)/01b_scav_test", EdgerunnersConfig.WatsonScavAmbushAnchorPosition());
    this.TryPinObjectiveToExactPosition(jm, ms, mainPhase, s"\(mainPhase)/02_badlands_honeypot", EdgerunnersConfig.BadlandsSpawnPosition());
    this.TryPinObjectiveToExactPosition(jm, ms, mainPhase, s"\(mainPhase)/03_badlands_extract", EdgerunnersConfig.BadlandsContainerPosition());
    this.TryPinObjectiveToExactPosition(jm, ms, mainPhase, s"\(mainPhase)/03b_save_kiwi", EdgerunnersConfig.BadlandsGasStationDumpsterPosition());
    this.TryPinObjectiveToExactPosition(jm, ms, mainPhase, s"\(mainPhase)/04_corpo_plaza", EdgerunnersConfig.CorpoPlazaCenterPosition());
    this.TryPinObjectiveToExactPosition(jm, ms, mainPhase, s"\(mainPhase)/04b_meet_hanako_embers", embersPos);
    this.TryPinObjectiveToExactPosition(jm, ms, mainPhase, s"\(mainPhase)/04c_arasaka_distraction", arasakaPos);
    this.TryPinObjectiveToExactPosition(jm, ms, mainPhase, s"\(mainPhase)/04d_finish_faraday", EdgerunnersConfig.CorpoPlazaFaradaySpawnPosition());

    let ozPhase: String = "quests/side_quest/edgerunners_ozob_hangout/phase_hangout";
    let h10Pos: Vector4 = EdgerunnersConfig.PlayerApartmentAnchorPosition(0);
    this.TryPinObjectiveToExactPosition(jm, ms, ozPhase, s"\(ozPhase)/01_head_to_apartment", h10Pos);
    this.TryPinObjectiveToExactPosition(jm, ms, ozPhase, s"\(ozPhase)/02_hangout_ozob", h10Pos);

    let q115Phase: String = "quests/meta/02_sickness/q115";
    this.TryPinObjectiveToExactPosition(jm, ms, q115Phase, s"\(q115Phase)/02b_storm_arasaka_tower", arasakaPos);
  }

  public const func HasNativeJournalPinPositionForObjective(objId: String) -> Bool {
    let gi: GameInstance = this.GetGameInstance();
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(gi);
    if !IsDefined(jm) || !IsDefined(ms) {
      return false;
    }
    let phaseEntry: wref<JournalEntry> = jm.GetEntryByString("quests/side_quest/edgerunners_2076/phase_main", "gameJournalQuestPhase");
    let objPath: String = s"quests/side_quest/edgerunners_2076/phase_main/\(objId)";
    let objEntry: wref<JournalEntry> = jm.GetEntryByString(objPath, "gameJournalQuestObjective");
    if !IsDefined(objEntry) {
      return false;
    }
    if IsDefined(phaseEntry) {
      let pinObj: wref<IMappin> = ms.GetMappinFromObjective(phaseEntry, objEntry);
      if IsDefined(pinObj) {
        let lp: Vector4 = pinObj.GetWorldPosition();
        if this.IsResolvedPinPosValid(objId, lp) {
          return true;
        }
      }
    }
    let objHash: Uint32 = Cast<Uint32>(jm.GetEntryHash(objEntry));
    let positions: array<Vector3>;
    if ms.GetQuestMappinPositionsByObjective(objHash, positions) && ArraySize(positions) > 0 {
      let p0: Vector3 = positions[0];
      let p0v: Vector4;
      p0v.X = p0.X; p0v.Y = p0.Y; p0v.Z = p0.Z; p0v.W = 1.0;
      if this.IsResolvedPinPosValid(objId, p0v) {
        return true;
      }
    }
    return false;
  }

  public const func HasActiveNativeJournalPinPosition() -> Bool {
    let gi: GameInstance = this.GetGameInstance();
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(gi);
    if !IsDefined(jm) || !IsDefined(ms) {
      return false;
    }
    let tracked: wref<JournalEntry> = jm.GetTrackedEntry();
    if IsDefined(tracked) && this.IsEdgerunnersJournalEntry(jm, tracked) {
      let trackedId: String = tracked.GetId();
      let parentPhase: wref<JournalEntry> = jm.GetParentEntry(tracked);
      if IsDefined(parentPhase) {
        let pinObj: wref<IMappin> = ms.GetMappinFromObjective(parentPhase, tracked);
        if IsDefined(pinObj) {
          let lp: Vector4 = pinObj.GetWorldPosition();
          if this.IsResolvedPinPosValid(trackedId, lp) {
            return true;
          }
        }
      }
      let trackedHash: Uint32 = Cast<Uint32>(jm.GetEntryHash(tracked));
      let positions: array<Vector3>;
      if ms.GetQuestMappinPositionsByObjective(trackedHash, positions) && ArraySize(positions) > 0 {
        let p0: Vector3 = positions[0];
        let p0v: Vector4;
        p0v.X = p0.X; p0v.Y = p0.Y; p0v.Z = p0.Z; p0v.W = 1.0;
        if this.IsResolvedPinPosValid(trackedId, p0v) {
          return true;
        }
      }
    }
    return false;
  }

  public const func HasActWaypointMappinNow() -> Bool {
    return this.m_hasActWaypointMappin;
  }

  public func ActivateEdgerunnersJournalQuest() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if IsDefined(stateSys) && !stateSys.IsKiwiQuestUnlocked() {
      return;
    }
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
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
    let phase: wref<JournalEntry> = jm.GetEntryByString("quests/side_quest/edgerunners_2076/phase_main", "gameJournalQuestPhase");
    if IsDefined(phase) && !Equals(jm.GetEntryState(phase), gameJournalEntryState.Active) {
      jm.ChangeEntryState("quests/side_quest/edgerunners_2076/phase_main", "gameJournalQuestPhase", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
    }
  }

  private const func GetMapPinIdForObjective(objId: String) -> String {
    if Equals(objId, "01_talk_kiwi") { return "pin_talk_kiwi"; }
    if Equals(objId, "01b_scav_test") { return "pin_scav_test"; }
    if Equals(objId, "02_badlands_honeypot") { return "pin_badlands_honeypot"; }
    if Equals(objId, "03_badlands_extract") { return "pin_badlands_extract"; }
    if Equals(objId, "03b_save_kiwi") { return "pin_save_kiwi"; }
    if Equals(objId, "04_corpo_plaza") { return "pin_corpo_plaza"; }
    if Equals(objId, "04b_meet_hanako_embers") { return "pin_meet_hanako_embers"; }
    if Equals(objId, "04c_arasaka_distraction") { return "pin_arasaka_distraction"; }
    if Equals(objId, "04d_finish_faraday") { return "pin_finish_faraday"; }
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
    let pinActivatedNow: Bool = false;
    if NotEquals(pinId, "") {
      let pinPath: String = s"\(path)/\(pinId)";
      let pinEntry: wref<JournalEntry> = jm.GetEntryByString(pinPath, "gameJournalQuestMultiMapPin");
      if IsDefined(pinEntry) {
        let pinTargetState: gameJournalEntryState = targetState;
        if Equals(targetState, gameJournalEntryState.Active) && pinActiveOverride == -1 {
          pinTargetState = gameJournalEntryState.Inactive;
        }
        let prevPinState: gameJournalEntryState = jm.GetEntryState(pinEntry);
        if !Equals(prevPinState, pinTargetState) {
          jm.ChangeEntryState(pinPath, "gameJournalQuestMultiMapPin", pinTargetState, JournalNotifyOption.DoNotNotify);
          if Equals(pinTargetState, gameJournalEntryState.Active) {
            pinActivatedNow = true;
          }
        } else if Equals(pinTargetState, gameJournalEntryState.Active) {
          let msPin: ref<MappinSystem> = GameInstance.GetMappinSystem(this.GetGameInstance());
          let pinHash: Uint32 = Cast<Uint32>(jm.GetEntryHash(pinEntry));
          let tmpPos: Vector3;
          if IsDefined(msPin) && !msPin.GetQuestMappinPosition(pinHash, tmpPos) && !ArrayContains(this.m_bouncedJournalPinHashes, pinHash) {
            ArrayPush(this.m_bouncedJournalPinHashes, pinHash);
            jm.ChangeEntryState(pinPath, "gameJournalQuestMultiMapPin", gameJournalEntryState.Inactive, JournalNotifyOption.DoNotNotify);
            jm.ChangeEntryState(pinPath, "gameJournalQuestMultiMapPin", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
            pinActivatedNow = true;
            let afterPos: Bool = msPin.GetQuestMappinPosition(pinHash, tmpPos);
            FTLog(s"[Edgerunners2076] Bounced journal pin \(pinPath) (hash=\(pinHash)) -> GetQuestMappinPosition=\(afterPos)");
          }
        }
      }
    }
    if trackIfActive && Equals(targetState, gameJournalEntryState.Active) && (!jm.IsEntryTracked(entry) || pinActivatedNow) {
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
    // Suppress vanilla mq049 (Over the Edge) POI '?' mappin when mq049 has not started.
    if qs.GetFact(n"mq049_started") == 0 {
      this.ResetJournalEntryInactive(jm, "points_of_interest/minor_quests/mq049_edgerunners", "gameJournalPointOfInterestMappin");
    }
    let quest: wref<JournalEntry> = jm.GetEntryByString("quests/side_quest/edgerunners_2076", "gameJournalQuest");
    if !IsDefined(quest) {
      return;
    }

    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let kiwiUnlocked: Bool = IsDefined(stateSys) && stateSys.IsKiwiQuestUnlocked();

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
    let scavTestDone: Int32 = qs.GetFact(EdgerunnersFacts.ScavTestDone());
    let kiwiApologySent: Int32 = qs.GetFact(EdgerunnersFacts.PostTestKiwiApologySent());
    let postTestWait: Int32 = qs.GetFact(EdgerunnersFacts.PostTestWaitActive());
    let plazaComplete: Bool = plazaResolved == 1 || (smasherAttempted == 1 && smasherDefeated == 1);

    let started: Bool = act1Path > 0
      || honeypot == 1
      || kiwiFailed == 1
      || gauntletCleared == 1
      || extActive == 1
      || extOutcome > 0
      || questFailed == 1
      || smasherAttempted == 1
      || plazaResolved == 1
      || this.m_badlandsWave > 0
      || this.m_corpoPlazaActive
      || this.m_afterlifeKiwiSpawned
      || (questFailed == 0 && kiwiUnlocked);
    if !started {
      return;
    }

    let phaseMain: wref<JournalEntry> = jm.GetEntryByString("quests/side_quest/edgerunners_2076/phase_main", "gameJournalQuestPhase");
    if IsDefined(phaseMain) && !Equals(jm.GetEntryState(phaseMain), gameJournalEntryState.Active) {
      jm.ChangeEntryState("quests/side_quest/edgerunners_2076/phase_main", "gameJournalQuestPhase", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
    }
    if IsDefined(stateSys) {
      stateSys.EnsurePreEncounterCountdownsArmed();
    }

    let badlandsDone: Bool = extOutcome == 1 || extOutcome == 2;
    let shouldTrack: Bool = true;

    // Optional objective 03b_save_kiwi stays synced independently without blocking 04_corpo_plaza.
    let kiwiGasActive: Int32 = qs.GetFact(EdgerunnersFacts.KiwiGasStationActive());
    let kiwiSaved: Int32 = qs.GetFact(EdgerunnersFacts.KiwiSaved());
    let kiwiDead: Int32 = qs.GetFact(EdgerunnersFacts.KiwiDead());
    let faradayKilled: Int32 = qs.GetFact(EdgerunnersFacts.FaradayKilled());
    let faradayEscaped: Int32 = qs.GetFact(EdgerunnersFacts.FaradayEscaped());
    let kiwiDecided: Bool = qs.GetFact(EdgerunnersFacts.KiwiTrackerAccepted()) == 1 || qs.GetFact(EdgerunnersFacts.KiwiTrackerDeclined()) == 1;
    let kiwiOpen: Bool = kiwiGasActive == 1 && kiwiSaved == 0 && kiwiDead == 0;
    let overridePickedUp: Int32 = qs.GetFact(EdgerunnersFacts.OverridePickedUp());
    let immunoOpen: Bool = (gauntletCleared == 1 || kiwiApologySent == 1) && overridePickedUp == 0 && smasherAttempted == 0;
    let hasOpenLooseEnds: Bool = kiwiOpen || immunoOpen;

    if kiwiDead == 1 {
      this.SetJournalObjectiveState(jm, "03b_save_kiwi", gameJournalEntryState.Failed, false);
    } else if kiwiSaved == 1 || kiwiDecided {
      this.SetJournalObjectiveState(jm, "03b_save_kiwi", gameJournalEntryState.Succeeded, false);
    } else if kiwiGasActive == 1 && !plazaComplete {
      this.SetJournalObjectiveState(jm, "03b_save_kiwi", gameJournalEntryState.Active, false);
    } else {
      this.SetJournalObjectiveState(jm, "03b_save_kiwi", gameJournalEntryState.Inactive, false);
    }

    if questFailed == 1 {
      this.SetJournalObjectiveState(jm, "01_talk_kiwi", gameJournalEntryState.Succeeded, false);
      this.SetJournalObjectiveState(jm, "01b_scav_test", gameJournalEntryState.Inactive, false);
      this.SetJournalObjectiveState(jm, "02_badlands_honeypot", gameJournalEntryState.Succeeded, false);
      this.SetJournalObjectiveState(jm, "03_badlands_extract", gameJournalEntryState.Failed, false);
      this.SetJournalObjectiveState(jm, "04b_meet_hanako_embers", gameJournalEntryState.Inactive, false);
      this.SetJournalObjectiveState(jm, "04c_arasaka_distraction", gameJournalEntryState.Inactive, false);
      this.SetJournalObjectiveState(jm, "04d_finish_faraday", gameJournalEntryState.Inactive, false);
      if !Equals(jm.GetEntryState(quest), gameJournalEntryState.Failed) {
        jm.ChangeEntryState("quests/side_quest/edgerunners_2076", "gameJournalQuest", gameJournalEntryState.Failed, JournalNotifyOption.Notify);
      }
      return;
    }

    if plazaComplete {
      this.SetJournalObjectiveState(jm, "01_talk_kiwi", gameJournalEntryState.Succeeded, false);
      if scavTestDone == 1 {
        this.SetJournalObjectiveState(jm, "01b_scav_test", gameJournalEntryState.Succeeded, false);
      } else {
        this.SetJournalObjectiveState(jm, "01b_scav_test", gameJournalEntryState.Inactive, false);
      }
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
      this.SetJournalObjectiveState(jm, "04c_arasaka_distraction", gameJournalEntryState.Inactive, false);
      if faradayKilled == 1 {
        this.SetJournalObjectiveState(jm, "04d_finish_faraday", gameJournalEntryState.Succeeded, false, -1);
      } else if faradayEscaped == 1 {
        this.SetJournalObjectiveState(jm, "04d_finish_faraday", gameJournalEntryState.Failed, false, -1);
      } else if this.m_faradayEvacState > 0 {
        this.SetJournalObjectiveState(jm, "04d_finish_faraday", gameJournalEntryState.Active, false, -1);
      } else {
        this.SetJournalObjectiveState(jm, "04d_finish_faraday", gameJournalEntryState.Inactive, false);
      }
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

    let fourObjArmed: Bool = kiwiApologySent == 1 || gauntletCleared == 1 || kiwiGasActive == 1 || extOutcome > 0 || this.m_badlandsWave > 0;
    if fourObjArmed {
      let plazaPinMode: Int32 = this.m_corpoPlazaActive ? -1 : 0;
      let immunoPinMode: Int32 = EdgerunnersConfig.ShowTempImmunoblockerMarker() ? 0 : -1;
      let immunoState: gameJournalEntryState = overridePickedUp == 1
        ? gameJournalEntryState.Succeeded
        : gameJournalEntryState.Active;
      this.SetJournalObjectiveState(jm, "01_talk_kiwi", gameJournalEntryState.Succeeded, false);
      if scavTestDone == 1 {
        this.SetJournalObjectiveState(jm, "01b_scav_test", gameJournalEntryState.Succeeded, false);
      } else {
        this.SetJournalObjectiveState(jm, "01b_scav_test", gameJournalEntryState.Inactive, false);
      }
      this.SetJournalObjectiveState(jm, "02_badlands_honeypot", gameJournalEntryState.Inactive, false);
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
      this.SetJournalObjectiveState(jm, "04c_arasaka_distraction", gameJournalEntryState.Active, false);
      let faradayPinMode: Int32 = this.m_faradayEvacState > 0 ? -1 : 0;
      if faradayKilled == 1 {
        this.SetJournalObjectiveState(jm, "04d_finish_faraday", gameJournalEntryState.Succeeded, false, -1);
      } else if faradayEscaped == 1 {
        this.SetJournalObjectiveState(jm, "04d_finish_faraday", gameJournalEntryState.Failed, false, -1);
      } else {
        this.SetJournalObjectiveState(jm, "04d_finish_faraday", gameJournalEntryState.Active, false, faradayPinMode);
      }
      this.SyncAllActiveNativeQuestMappinPositions();
      if this.m_hasActWaypointMappin && this.HasActiveNativeJournalPinPosition() {
        this.UnregisterActWaypointMappin();
      }
      return;
    }

    if postTestWait == 1 {
      this.SetJournalObjectiveState(jm, "01_talk_kiwi", gameJournalEntryState.Succeeded, false);
      if scavTestDone == 1 {
        this.SetJournalObjectiveState(jm, "01b_scav_test", gameJournalEntryState.Succeeded, false);
      } else {
        this.SetJournalObjectiveState(jm, "01b_scav_test", gameJournalEntryState.Inactive, false);
      }
      this.SetJournalObjectiveState(jm, "02_badlands_honeypot", gameJournalEntryState.Inactive, false);
      this.SetJournalObjectiveState(jm, "03_badlands_extract", gameJournalEntryState.Inactive, false);
      this.SetJournalObjectiveState(jm, "04_corpo_plaza", gameJournalEntryState.Inactive, false);
      this.SetJournalObjectiveState(jm, "04b_meet_hanako_embers", gameJournalEntryState.Inactive, false);
      this.SetJournalObjectiveState(jm, "04c_arasaka_distraction", gameJournalEntryState.Inactive, false);
      this.SetJournalObjectiveState(jm, "04d_finish_faraday", gameJournalEntryState.Inactive, false);
      return;
    }

    if this.m_corpoPlazaActive || badlandsDone || kiwiFailed == 1 {
      let plazaPinMode2: Int32 = this.m_corpoPlazaActive ? -1 : 0;
      this.SetJournalObjectiveState(jm, "01_talk_kiwi", gameJournalEntryState.Succeeded, false);
      this.SetJournalObjectiveState(jm, "01b_scav_test", gameJournalEntryState.Inactive, false);
      if honeypot == 1 {
        this.SetJournalObjectiveState(jm, "02_badlands_honeypot", gameJournalEntryState.Succeeded, false);
      }
      if badlandsDone {
        this.SetJournalObjectiveState(jm, "03_badlands_extract", gameJournalEntryState.Succeeded, false);
      }
      this.SetJournalObjectiveState(jm, "04_corpo_plaza", gameJournalEntryState.Active, shouldTrack, plazaPinMode2);
      this.SetJournalObjectiveState(jm, "04b_meet_hanako_embers", gameJournalEntryState.Active, false);
      this.SyncAllActiveNativeQuestMappinPositions();
      if this.m_hasActWaypointMappin && this.HasActiveNativeJournalPinPosition() {
        this.UnregisterActWaypointMappin();
      }
      return;
    }

    if honeypot == 1 && scavTestDone == 0 {
      this.SetJournalObjectiveState(jm, "01_talk_kiwi", gameJournalEntryState.Succeeded, false);
      this.SetJournalObjectiveState(jm, "01b_scav_test", gameJournalEntryState.Active, shouldTrack);
      this.SetJournalObjectiveState(jm, "02_badlands_honeypot", gameJournalEntryState.Inactive, false);
      this.SetJournalObjectiveState(jm, "03_badlands_extract", gameJournalEntryState.Inactive, false);
      this.SetJournalObjectiveState(jm, "04_corpo_plaza", gameJournalEntryState.Inactive, false);
      this.SetJournalObjectiveState(jm, "04b_meet_hanako_embers", gameJournalEntryState.Inactive, false);
      this.SetJournalObjectiveState(jm, "04c_arasaka_distraction", gameJournalEntryState.Inactive, false);
      this.SetJournalObjectiveState(jm, "04d_finish_faraday", gameJournalEntryState.Inactive, false);
      this.SyncAllActiveNativeQuestMappinPositions();
      if this.m_hasActWaypointMappin && this.HasActiveNativeJournalPinPosition() {
        this.UnregisterActWaypointMappin();
      }
      return;
    }

    let kiwiPinMode: Int32 = this.IsPlayerInAfterlife() ? -1 : 0;
    this.SetJournalObjectiveState(jm, "01_talk_kiwi", gameJournalEntryState.Active, shouldTrack, kiwiPinMode);
    this.SetJournalObjectiveState(jm, "02_badlands_honeypot", gameJournalEntryState.Inactive, false);
    this.SetJournalObjectiveState(jm, "03_badlands_extract", gameJournalEntryState.Inactive, false);
    this.SetJournalObjectiveState(jm, "03b_save_kiwi", gameJournalEntryState.Inactive, false);
    this.SetJournalObjectiveState(jm, "04_corpo_plaza", gameJournalEntryState.Inactive, false);
    this.SetJournalObjectiveState(jm, "04b_meet_hanako_embers", gameJournalEntryState.Inactive, false);
    this.SyncAllActiveNativeQuestMappinPositions();
    if this.m_hasActWaypointMappin && this.HasActiveNativeJournalPinPosition() {
      this.UnregisterActWaypointMappin();
    }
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
      this.SetJournalObjectiveState(jm, "01b_scav_test", gameJournalEntryState.Inactive, false);
      this.SetJournalObjectiveState(jm, "02_badlands_honeypot", gameJournalEntryState.Inactive, false);
      this.SetJournalObjectiveState(jm, "03_badlands_extract", gameJournalEntryState.Inactive, false);
      this.SetJournalObjectiveState(jm, "03b_save_kiwi", gameJournalEntryState.Inactive, false);
      this.SetJournalObjectiveState(jm, "04_corpo_plaza", gameJournalEntryState.Inactive, false);
      this.SetJournalObjectiveState(jm, "04b_meet_hanako_embers", gameJournalEntryState.Inactive, false);
      this.SetJournalObjectiveState(jm, "04c_arasaka_distraction", gameJournalEntryState.Inactive, false);
      this.SetJournalObjectiveState(jm, "04d_finish_faraday", gameJournalEntryState.Inactive, false);
      jm.ChangeEntryState("quests/side_quest/edgerunners_2076/phase_main", "gameJournalQuestPhase", gameJournalEntryState.Inactive, JournalNotifyOption.DoNotNotify);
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
    this.ResetJournalEntryInactive(jm, "contacts/edgerunners_kiwi/kiwi_thread/msg_kiwi_apology_sos", "gameJournalPhoneMessage");
    this.ResetJournalEntryInactive(jm, "contacts/edgerunners_kiwi/kiwi_thread/msg_kiwi_room102_charged", "gameJournalPhoneMessage");
    this.ResetJournalEntryInactive(jm, "contacts/edgerunners_kiwi/kiwi_thread/msg_kiwi_room102_pity", "gameJournalPhoneMessage");
    this.ResetJournalEntryInactive(jm, "contacts/edgerunners_kiwi/kiwi_thread", "gameJournalPhoneConversation");
    this.ResetJournalEntryInactive(jm, "contacts/edgerunners_kiwi", "gameJournalContact");
    this.ResetJournalEntryInactive(jm, "quests/meta/02_sickness/q115/02b_storm_arasaka_tower/pin_storm_arasaka_tower", "gameJournalQuestMultiMapPin");
    this.ResetJournalEntryInactive(jm, "quests/meta/02_sickness/q115/02b_storm_arasaka_tower", "gameJournalQuestObjective");
    this.ResetJournalEntryInactive(jm, "contacts/regina_jones/edgerunners_maine_psycho/msg_regina_maine_brief", "gameJournalPhoneMessage");
    this.ResetJournalEntryInactive(jm, "contacts/regina_jones/edgerunners_maine_psycho/msg_regina_maine_peaceful", "gameJournalPhoneMessage");
    this.ResetJournalEntryInactive(jm, "contacts/regina_jones/edgerunners_maine_psycho/msg_regina_maine_lethal", "gameJournalPhoneMessage");
    this.ResetJournalEntryInactive(jm, "contacts/regina_jones/edgerunners_maine_psycho/msg_regina_maine_abandoned", "gameJournalPhoneMessage");
    this.ResetJournalEntryInactive(jm, "contacts/regina_jones/edgerunners_maine_psycho", "gameJournalPhoneConversation");
    this.ResetJournalEntryInactive(jm, "contacts/regina_jones/edgerunners_lucy_japantown/ch_regina_lucy_reply/reply_regina_lucy_not_psycho", "gameJournalPhoneChoiceEntry");
    this.ResetJournalEntryInactive(jm, "contacts/regina_jones/edgerunners_lucy_japantown/ch_regina_lucy_reply", "gameJournalPhoneChoiceGroup");
    this.ResetJournalEntryInactive(jm, "contacts/regina_jones/edgerunners_lucy_japantown/msg_regina_lucy_pin", "gameJournalPhoneMessage");
    this.ResetJournalEntryInactive(jm, "contacts/regina_jones/edgerunners_lucy_japantown/msg_regina_lucy_checkin", "gameJournalPhoneMessage");
    this.ResetJournalEntryInactive(jm, "contacts/regina_jones/edgerunners_lucy_japantown/msg_regina_lucy_closed", "gameJournalPhoneMessage");
    this.ResetJournalEntryInactive(jm, "contacts/regina_jones/edgerunners_lucy_japantown/msg_regina_lucy_killed", "gameJournalPhoneMessage");
    this.ResetJournalEntryInactive(jm, "contacts/regina_jones/edgerunners_lucy_japantown", "gameJournalPhoneConversation");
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
    this.ResetJournalEntryInactive(jm, "quests/side_quest/edgerunners_ozob_hangout/phase_hangout/01_head_to_apartment/pin_ozob_head_to_apt", "gameJournalQuestMultiMapPin");
    this.ResetJournalEntryInactive(jm, "quests/side_quest/edgerunners_ozob_hangout/phase_hangout/01_head_to_apartment", "gameJournalQuestObjective");
    this.ResetJournalEntryInactive(jm, "quests/side_quest/edgerunners_ozob_hangout/phase_hangout/02_hangout_ozob/pin_ozob_hangout", "gameJournalQuestMultiMapPin");
    this.ResetJournalEntryInactive(jm, "quests/side_quest/edgerunners_ozob_hangout/phase_hangout/02_hangout_ozob", "gameJournalQuestObjective");
    this.ResetJournalEntryInactive(jm, "quests/side_quest/edgerunners_ozob_hangout/phase_hangout", "gameJournalQuestPhase");
    this.ResetJournalEntryInactive(jm, "quests/side_quest/edgerunners_ozob_hangout", "gameJournalQuest");
    this.ResetJournalEntryInactive(jm, "contacts/ozob/edgerunners_ozob_romance/ch_ozob_invite_reply/reply_ozob_come_over", "gameJournalPhoneChoiceEntry");
    this.ResetJournalEntryInactive(jm, "contacts/ozob/edgerunners_ozob_romance/ch_ozob_invite_reply/reply_ozob_not_now", "gameJournalPhoneChoiceEntry");
    this.ResetJournalEntryInactive(jm, "contacts/ozob/edgerunners_ozob_romance/ch_ozob_invite_reply", "gameJournalPhoneChoiceGroup");
    this.ResetJournalEntryInactive(jm, "contacts/ozob/edgerunners_ozob_romance/msg_ozob_invite", "gameJournalPhoneMessage");
    this.ResetJournalEntryInactive(jm, "contacts/ozob/edgerunners_ozob_romance/msg_ozob_on_my_way", "gameJournalPhoneMessage");
    this.ResetJournalEntryInactive(jm, "contacts/ozob/edgerunners_ozob_romance/msg_ozob_raincheck", "gameJournalPhoneMessage");
    this.ResetJournalEntryInactive(jm, "contacts/ozob/edgerunners_ozob_romance/msg_ozob_followup", "gameJournalPhoneMessage");
    this.ResetJournalEntryInactive(jm, "contacts/ozob/edgerunners_ozob_romance", "gameJournalPhoneConversation");
  }

  private const func ProbeIndoorGroundZ(x: Float, y: Float, fallbackZ: Float) -> Float {
    let hitZ: Float = fallbackZ;
    if this.ProbeIndoorGroundZHit(x, y, fallbackZ, hitZ) {
      return hitZ + 0.05;
    }
    return fallbackZ + 0.05;
  }

  private const func ProbeIndoorGroundZHit(x: Float, y: Float, fallbackZ: Float, out hitZ: Float) -> Bool {
    let sqs: ref<SpatialQueriesSystem> = GameInstance.GetSpatialQueriesSystem(this.GetGameInstance());
    if !IsDefined(sqs) {
      hitZ = fallbackZ;
      return false;
    }
    let top: Vector4;
    top.X = x; top.Y = y; top.Z = fallbackZ + 1.5; top.W = 1.0;
    let bottom: Vector4;
    bottom.X = x; bottom.Y = y; bottom.Z = fallbackZ - 3.0; bottom.W = 1.0;
    let trace: TraceResult;
    if EdgerunnersEncounterSystem.RaycastGround(sqs, top, bottom, trace) {
      hitZ = trace.position.Z;
      return true;
    }
    hitZ = fallbackZ;
    return false;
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
      let playerPuppetDbg: ref<PlayerPuppet> = player as PlayerPuppet;
      let dbgSceneTier: Int32 = IsDefined(playerPuppetDbg) ? PlayerPuppet.GetSceneTier(playerPuppetDbg) : -1;
      let dbgQhBlocked: Bool = QuickhackModule.IsQuickhackBlockedByScene(player);
      out += s"[Player] pos=(\(vp.X), \(vp.Y), \(vp.Z)) district=\(distName) inAfterlife=\(this.IsPlayerInAfterlife()) sceneTier=\(dbgSceneTier) qhBlockedByScene=\(dbgQhBlocked)\n";
      let sesDbg: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
      if IsDefined(sesDbg) {
        let appliedEffects: array<ref<StatusEffect>>;
        sesDbg.GetAppliedEffects(player.GetEntityID(), appliedEffects);
        let effStr: String = "";
        let ei: Int32 = 0;
        while ei < ArraySize(appliedEffects) {
          let eff: ref<StatusEffect> = appliedEffects[ei];
          if IsDefined(eff) && IsDefined(eff.GetRecord()) {
            if NotEquals(effStr, "") {
              effStr += ", ";
            }
            effStr += TDBID.ToStringDEBUG(eff.GetRecord().GetID());
          }
          ei += 1;
        }
        out += s"[PlayerStatusEffects] count=\(ArraySize(appliedEffects)) ids=[\(effStr)]\n";
      }
    }
    if IsDefined(qs) {
      out += s"[Facts] act1=\(qs.GetFact(EdgerunnersFacts.Act1Path())) honeypot=\(qs.GetFact(EdgerunnersFacts.HoneypotExposed())) kiwiFail=\(qs.GetFact(EdgerunnersFacts.KiwiBreachFailed())) smasherAtt=\(qs.GetFact(EdgerunnersFacts.SmasherAttempted())) nocturneDis=\(qs.GetFact(EdgerunnersFacts.NocturneDisabled())) davidDead=\(qs.GetFact(EdgerunnersFacts.DavidDead())) rebeccaDead=\(qs.GetFact(EdgerunnersFacts.RebeccaDead())) lucyDead=\(qs.GetFact(EdgerunnersFacts.LucyDead())) csDone=\(qs.GetFact(EdgerunnersFacts.ConstructionNcpdDone())) csSpawned=\(this.m_constructionSiteSpawned) crewEsc=\(this.m_crewEscalated) davHostile=\(this.m_davidHostile) lucHostile=\(this.m_lucyHostile)\n";
      out += s"[RevengeAmbush] state=\(this.m_revengeState) attempts=\(qs.GetFact(EdgerunnersFacts.RevengeAmbushAttempts())) done=\(qs.GetFact(EdgerunnersFacts.RevengeAmbushDone())) cdActive=\(qs.GetFact(EdgerunnersFacts.RevengeAmbushCdActive())) cdSec=\(qs.GetFact(EdgerunnersFacts.RevengeAmbushCdSec())) reginaLucyWarnSent=\(qs.GetFact(EdgerunnersFacts.ReginaLucyWarnSent())) mappin=\(this.m_hasRevengeNcpdMappin)\n";
      let castSysDbg: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
      let lucyDbg: ref<NPCPuppet> = IsDefined(castSysDbg) ? castSysDbg.GetLivePuppetForRole(EdgerunnersCastRole.Lucy) : null;
      let rebDbg: ref<NPCPuppet> = IsDefined(castSysDbg) ? castSysDbg.GetLivePuppetForRole(EdgerunnersCastRole.Rebecca) : null;
      out += s"[Stage1Psycho] maineEligible=\(this.IsMainePsychoEligible()) maineDone=\(qs.GetFact(EdgerunnersFacts.MainePsychoDone())) maineDead=\(qs.GetFact(EdgerunnersFacts.MaineDead())) maineSms=\(qs.GetFact(EdgerunnersFacts.MainePsychoSmsSent())) maineSpawned=\(this.m_mainePsychoSpawned) mainePin=\(this.m_hasMainePsychoMappin) maineSettle=\(this.m_maineStreamSettleTicks) maineBatch=\(this.m_maineCorpseBatchIndex) lucyEligible=\(this.IsLucyApartmentEligible()) lucyDone=\(qs.GetFact(EdgerunnersFacts.LucyPsychoDone())) lucyFailed=\(qs.GetFact(EdgerunnersFacts.LucyPsychoFailed())) lucyDead=\(qs.GetFact(EdgerunnersFacts.LucyDead())) lucyBrief=\(qs.GetFact(EdgerunnersFacts.LucyPsychoBriefSent())) lucySpawned=\(this.m_lucyApartmentSpawned) lucyPin=\(this.m_hasLucyApartmentMappin) lucySettle=\(this.m_lucyStreamSettleTicks) lucyLive=\(IsDefined(lucyDbg)) lucyWalk=\(this.m_lucyApartmentWalkingAway) lucyHang=\(this.m_lucyApartmentHangAroundElapsed) rebLive=\(IsDefined(rebDbg)) rebWalk=\(this.m_rebeccaAllFoodsWalkingAway) rebHang=\(this.m_rebeccaAllFoodsHangAroundElapsed)\n";
      out += s"[Mikoshi] smasherDefeated=\(qs.GetFact(EdgerunnersFacts.SmasherDefeated())) q116SmasherDefeated=\(qs.GetFact(n"q116_smasher_defeated")) q115DidItSolo=\(qs.GetFact(n"q115_did_it_solo")) q115Done=\(qs.GetFact(n"q115_done")) directReaper=\(qs.GetFact(EdgerunnersFacts.TriggerDirectReaper())) monitorRunning=\(this.m_monitorRunning)\n";
    }
    out += s"[Apartment] vanilla_cyberpsychos=\(EdgerunnersEncounterSystem.CountVanillaReginaCyberpsychos(gi)) in_apartment=\(this.m_inApartment) aptIdx=\(this.m_currentApartmentIdx) (\(EdgerunnersConfig.PlayerApartmentName(this.m_currentApartmentIdx))) apt_raid_pending=\(this.m_aptRaidPending) apt_raid_active=\(this.m_aptRaidActive) apt_raid_alive=\(this.CountAliveAptRaidMaxTac()) apt_raid_cd=\(this.IsApartmentRaidOnCooldown(gi)) apt_raid_cd_hrs=\(this.GetApartmentRaidCooldownRemainingHours(gi))\n";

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
      ArrayPush(objIds, "01b_scav_test");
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
        let pEnt: wref<JournalEntry> = jm.GetEntryByString(s"\(oPath)/\(pid)", "gameJournalQuestMultiMapPin");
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
    // 8. H10 Boxing Bot, Ozob Sandwich, Motel Reunion & Countdown Timer Diagnostics
    out += "[H10BoxingBot] " + this.GetH10BoxingBotDebugState() + "\n";
    out += "[OzobSandwich] " + this.GetOzobSandwichDebugState() + "\n";
    out += "[MotelReunion] " + this.GetMotelReunionDebugState() + "\n";
    out += "[Timers] " + this.GetCountdownTimerDebugState() + "\n";
    return out;
  }

  public func RecordTrackerBarState(label: String, visible: Bool, text: String) -> Void {
    if Equals(label, "David") {
      this.m_lastDavidBarVisible = visible;
      this.m_lastDavidBarText = visible ? text : "";
    } else if Equals(label, "Kiwi") {
      this.m_lastKiwiBarVisible = visible;
      this.m_lastKiwiBarText = visible ? text : "";
    } else if Equals(label, "Faraday") {
      this.m_lastFaradayBarVisible = visible;
      this.m_lastFaradayBarText = visible ? text : "";
    }
  }

  public const func GetCountdownTimerDebugState() -> String {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGameInstance());
    let dStarted: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.DavidCountdownStarted()) : 0;
    let dActive: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.DavidCountdownActive()) : 0;
    let dSec: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.DavidSecondsLeft()) : 0;
    let dPct: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.DavidStartingHpPct()) : 0;
    let kStarted: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.KiwiCountdownStarted()) : 0;
    let kActive: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.KiwiCountdownActive()) : 0;
    let kSec: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.KiwiSecondsLeft()) : 0;
    let kPct: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.KiwiStartingHpPct()) : 0;
    return s"david(started=\(dStarted),active=\(dActive),sec=\(dSec),pct=\(dPct)) kiwi(started=\(kStarted),active=\(kActive),sec=\(kSec),pct=\(kPct)) davidBarVis=\(this.m_lastDavidBarVisible) kiwiBarVis=\(this.m_lastKiwiBarVisible) faradayBarVis=\(this.m_lastFaradayBarVisible) davidBarText='\(this.m_lastDavidBarText)' kiwiBarText='\(this.m_lastKiwiBarText)' faradayBarText='\(this.m_lastFaradayBarText)'";
  }

  public const func GetH10BoxingBotDebugState() -> String {
    let gi: GameInstance = this.GetGameInstance();
    let exists: Bool = IsDefined(this.m_h10BoxingBot) && this.m_h10BoxingBot.IsAttached() && !this.m_h10BoxingBot.IsDead();
    let attStr: String = "None";
    let player: ref<GameObject> = GameInstance.GetPlayerSystem(gi).GetLocalPlayerMainGameObject();
    if exists && IsDefined(player) {
      let botAgent: ref<AttitudeAgent> = this.m_h10BoxingBot.GetAttitudeAgent();
      let playerAgent: ref<AttitudeAgent> = player.GetAttitudeAgent();
      if IsDefined(botAgent) && IsDefined(playerAgent) {
        let att: EAIAttitude = botAgent.GetAttitudeTowards(playerAgent);
        attStr = EnumValueToString("EAIAttitude", Cast<Int64>(EnumInt(att)));
      }
    }
    let trackedCount: Int32 = 0;
    let dupCount: Int32 = 0;
    let sawTrackedBot: Bool = false;
    let ts: ref<TargetingSystem> = GameInstance.GetTargetingSystem(gi);
    if IsDefined(player) && IsDefined(ts) {
      let query: TargetSearchQuery = TSQ_ALL();
      query.searchFilter = TSF_All(TSFMV.Obj_Puppet);
      query.testedSet = TargetingSet.Complete;
      query.maxDistance = 45.0;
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
          let npc: ref<NPCPuppet> = comp.GetEntity() as NPCPuppet;
          if IsDefined(npc) && !npc.IsDead() && !ArrayContains(seenIds, npc.GetEntityID()) {
            let npcID: EntityID = npc.GetEntityID();
            let isPendingDespawn: Bool = EntityID.IsDefined(this.m_h10BoxingBotPendingDespawnID) && Equals(npcID, this.m_h10BoxingBotPendingDespawnID);
            if !isPendingDespawn {
              let isTracked: Bool = EdgerunnersEncounterSystem.IsTrackedH10BoxingBotEntity(gi, npcID);
              let isBotRec: Bool = (npc.GetRecordID() == t"Character.Edgerunners2076_H10BoxingBot");
              if isTracked || isBotRec {
                ArrayPush(seenIds, npcID);
                if isTracked {
                  trackedCount += 1;
                  sawTrackedBot = true;
                } else {
                  dupCount += 1;
                }
              }
            }
          }
        }
        i += 1;
      }
    }
    if exists && !sawTrackedBot {
      trackedCount = 1;
    }
    return s"exists=\(exists) reqID=\(this.m_h10BoxingBotRequestID) sparActive=\(this.m_h10BoxingSparActive) attitudeToPlayer=\(attStr) trackedCount=\(trackedCount) dupCount=\(dupCount)";
  }

  public const func IsModWeaponLockoutActiveNow() -> Bool {
    return EdgerunnersEncounterSystem.IsModWeaponLockoutActive(this.GetGameInstance());
  }

  public const func GetLastOzobSandwichDropZ() -> Float {
    return this.m_lastOzobSandwichDropZ;
  }

  public const func GetLastOzobSandwichDropActualZ() -> Float {
    let gi: GameInstance = this.GetGameInstance();
    let bigTdbid: TweakDBID = t"Items.Edgerunners2076_OzobSandwichBig";
    let player: ref<GameObject> = GameInstance.GetPlayerSystem(gi).GetLocalPlayerMainGameObject();
    let tgtSys: ref<TargetingSystem> = GameInstance.GetTargetingSystem(gi);
    let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(gi);
    if IsDefined(player) && IsDefined(tgtSys) {
      let query: TargetSearchQuery = TSQ_ALL();
      query.testedSet = TargetingSet.Complete;
      query.maxDistance = 12.0;
      query.filterObjectByDistance = true;
      query.includeSecondaryTargets = true;
      query.ignoreInstigator = true;
      let parts: array<TS_TargetPartInfo>;
      tgtSys.GetTargetParts(player, query, parts);
      let seenIds: array<EntityID>;
      let i: Int32 = 0;
      while i < ArraySize(parts) {
        let comp: ref<TargetingComponent> = TS_TargetPartInfo.GetComponent(parts[i]);
        if IsDefined(comp) {
          let ent: ref<Entity> = comp.GetEntity();
          if IsDefined(ent) && !ArrayContains(seenIds, ent.GetEntityID()) {
            ArrayPush(seenIds, ent.GetEntityID());
            let dropObj: ref<gameItemDropObject> = ent as gameItemDropObject;
            if IsDefined(dropObj) {
              let innerItem: wref<ItemObject> = dropObj.GetItemObject();
              let matched: Bool = IsDefined(innerItem) && ItemID.GetTDBID(innerItem.GetItemID()) == bigTdbid;
              if !matched && IsDefined(ts) {
                let dropItems: array<wref<gameItemData>>;
                ts.GetItemList(dropObj, dropItems);
                let di: Int32 = 0;
                while di < ArraySize(dropItems) {
                  if IsDefined(dropItems[di]) && ItemID.GetTDBID(dropItems[di].GetID()) == bigTdbid {
                    matched = true;
                    break;
                  }
                  di += 1;
                }
              }
              if matched {
                let dPos: Vector4 = dropObj.GetWorldPosition();
                FTLog(s"[Edgerunners2076] GetLastOzobSandwichDropActualZ: found gameItemDropObject at (\(dPos.X), \(dPos.Y), \(dPos.Z)).");
                return dPos.Z;
              }
            }
            let itemObj: ref<ItemObject> = ent as ItemObject;
            if IsDefined(itemObj) && ItemID.GetTDBID(itemObj.GetItemID()) == bigTdbid {
              let iPos: Vector4 = itemObj.GetWorldPosition();
              FTLog(s"[Edgerunners2076] GetLastOzobSandwichDropActualZ: found ItemObject at (\(iPos.X), \(iPos.Y), \(iPos.Z)).");
              return iPos.Z;
            }
          }
        }
        i += 1;
      }
    }
    if EntityID.IsDefined(this.m_lastOzobSandwichDropID) {
      let entFallback: ref<Entity> = GameInstance.FindEntityByID(gi, this.m_lastOzobSandwichDropID);
      if IsDefined(entFallback) {
        let fPos: Vector4 = entFallback.GetWorldPosition();
        return fPos.Z;
      }
    }
    return -99999.0;
  }

  public func DevDropOzobApartmentBigSandwich() -> Bool {
    let gi: GameInstance = this.GetGameInstance();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if !IsDefined(castSys) {
      return false;
    }
    let ozob: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Ozob);
    if !IsDefined(ozob) || !ozob.IsAttached() || ozob.IsDead() {
      return false;
    }
    this.DropOzobApartmentBigSandwich(gi, ozob, fb);
    return this.m_ozobAptSandwichDropped;
  }

  public const func GetOzobSandwichDebugState() -> String {
    let gi: GameInstance = this.GetGameInstance();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(gi);
    let ozob: ref<NPCPuppet> = IsDefined(castSys) ? castSys.GetLivePuppetForRole(EdgerunnersCastRole.Ozob) : null;
    let ozobLive: Bool = IsDefined(ozob) && ozob.IsAttached() && !ozob.IsDead() && !ScriptedPuppet.IsDefeated(ozob);
    let slotHasBig: Bool = false;
    if ozobLive && IsDefined(ts) {
      let heldItem: wref<ItemObject> = ts.GetItemInSlot(ozob, t"AttachmentSlots.WeaponLeft");
      if IsDefined(heldItem) && ItemID.GetTDBID(heldItem.GetItemID()) == t"Items.Edgerunners2076_OzobSandwichBig" {
        slotHasBig = true;
      }
    }
    let player: ref<GameObject> = GameInstance.GetPlayerSystem(gi).GetLocalPlayerMainGameObject();
    let strictIdx: Int32 = IsDefined(player) ? EdgerunnersEncounterSystem.GetPlayerStrictApartmentInteriorIndex(gi, player) : -1;
    return s"armed=\(this.m_ozobAptSandwichArmed) dropped=\(this.m_ozobAptSandwichDropped) ozobLive=\(ozobLive) slotHasBig=\(slotHasBig) strictIdx=\(strictIdx)";
  }

  public const func GetMotelReunionDebugState() -> String {
    let gi: GameInstance = this.GetGameInstance();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let ozob: ref<NPCPuppet> = IsDefined(castSys) ? castSys.GetLivePuppetForRole(EdgerunnersCastRole.Ozob) : null;
    let ozobLive: Bool = IsDefined(ozob) && ozob.IsAttached() && !ozob.IsDead() && !ScriptedPuppet.IsDefeated(ozob);
    let suvSpawned: Bool = IsDefined(this.m_reunionSuv) && !this.m_reunionSuv.IsDestroyed();
    return s"reunionSpawned=\(this.m_reunionSpawned) suvSpawned=\(suvSpawned) ozobLive=\(ozobLive) sandwichDropped=\(this.m_ozobMotelSandwichDropped) motelRigDropped=\(this.m_motelSandwichDropped) kiwiTrapPhase=\(this.m_kiwiBalconyTrapPhase)";
  }

  public const func GetAfterlifeAndLootDebugState() -> String {
    let inAfterlife: Bool = this.IsPlayerInAfterlife();
    let effInt: Int32 = this.GetPlayerEffectiveIntelligence();
    return s"inAfterlife=\(inAfterlife) effInt=\(effInt) kiwiSpawned=\(this.m_afterlifeKiwiSpawned) spikedBdActive=\(this.m_spikedBdKnockoutActive) trackedLoot=\(this.m_hasTrackedLoot) baseQty=\(this.m_baselineLootQty) badlandsWave=\(this.m_badlandsWave) needsCorpoRespawn=\(this.m_corpoPlazaNeedsRespawn)";
  }

  public const func FormatKiwiDynamicSmsPreview(raw: String) -> String {
    let resolved: String = GetLocalizedText(raw);
    if StrLen(resolved) == 0 {
      resolved = raw;
    }
    if !StrContains(resolved, "{AMOUNT}") {
      return resolved;
    }
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGameInstance());
    let amount: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.KiwiNetdriverDelta()) : 0;
    return StrReplaceAll(resolved, "{AMOUNT}", IntToString(amount));
  }

  public func GetGetawaySuvDebugState() -> String {
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let hasId: Bool = EntityID.IsDefined(this.m_getawaySuvID);
    let falco: ref<NPCPuppet> = this.m_getawayFalco;
    let falcoLive: Bool = IsDefined(falco) && falco.IsAttached() && !falco.IsDead() && !ScriptedPuppet.IsDefeated(falco);
    let driverMounted: Bool = hasId && falcoLive && this.IsMountedInExactSlot(gi, falco, this.m_getawaySuvID, n"seat_front_left");
    let lucy: ref<NPCPuppet> = this.m_getawayLucy;
    let lucyLive: Bool = IsDefined(lucy) && lucy.IsAttached() && !lucy.IsDead() && !ScriptedPuppet.IsDefeated(lucy);
    let lucyMounted: Bool = hasId && lucyLive && VehicleComponent.IsMountedToVehicle(gi, lucy);
    let crewArrived: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.CrewArrivedMotel()) : 0;
    return s"state=\(this.m_getawaySuvState) hasId=\(hasId) hijacked=\(this.m_getawayIsHijackedCar) wp=\(this.m_getawayWaypointIdx) falcoLive=\(falcoLive) driverMounted=\(driverMounted) lucyMounted=\(lucyMounted) crewArrived=\(crewArrived)";
  }

  public const func GetMotelTrapsDebugState() -> String {
    let gi: GameInstance = this.GetGameInstance();
    let transmogLocked: Bool = EdgerunnersEncounterSystem.IsDavidJacketTransmogLocked(gi);
    return s"rebeccaShoot=\(this.m_rebeccaMotelShootActive) kiwiPhase=\(this.m_kiwiBalconyTrapPhase) kiwiPity=\(this.m_kiwiBalconyLastPity) lucyTrap=\(this.m_lucyMotelTrapActive) activeHub=\(this.m_activeDialogHubID) transmogLocked=\(transmogLocked)";
  }

  public const func GetLiveRevengeLucyPuppet() -> ref<NPCPuppet> {
    let lucy: ref<NPCPuppet> = this.m_revengeLucy;
    if IsDefined(lucy) && lucy.IsAttached() && !lucy.IsDead() && !ScriptedPuppet.IsDefeated(lucy) {
      return lucy;
    }
    return null;
  }

  public func GetPsychoEdgeDebugState() -> String {
    let csEligible: Bool = this.IsConstructionSiteEligible();
    let revVehLive: Bool = IsDefined(this.m_revengeVehicle) && !this.m_revengeVehicle.IsDestroyed();
    let revLucy: ref<NPCPuppet> = this.m_revengeLucy;
    let revLucyLive: Bool = IsDefined(revLucy) && revLucy.IsAttached() && !revLucy.IsDead() && !ScriptedPuppet.IsDefeated(revLucy);
    let revDavid: ref<NPCPuppet> = this.m_revengeDavid;
    let revDavidLive: Bool = IsDefined(revDavid) && revDavid.IsAttached() && !revDavid.IsDead() && !ScriptedPuppet.IsDefeated(revDavid);
    return s"lucyHostile=\(this.m_lucyApartmentHostile) lucyWalk=\(this.m_lucyApartmentWalkingAway) lucyHang=\(this.m_lucyApartmentHangAroundElapsed) rebHostile=\(this.m_allFoodsRebeccaHostile) rebWalk=\(this.m_rebeccaAllFoodsWalkingAway) rebKillHandled=\(this.m_allFoodsRebeccaKillHandled) csEligible=\(csEligible) csMappin=\(this.m_hasConstructionNcpdMappin) revState=\(this.m_revengeState) revVehLive=\(revVehLive) revLucyLive=\(revLucyLive) revDavidLive=\(revDavidLive)";
  }

  public func GetApartmentRaidDebugState() -> String {
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let player: ref<GameObject> = GameInstance.GetPlayerSystem(gi).GetLocalPlayerMainGameObject();
    let strictIdx: Int32 = IsDefined(player) ? EdgerunnersEncounterSystem.GetPlayerStrictApartmentInteriorIndex(gi, player) : -1;
    let aptIdx: Int32 = IsDefined(player) ? EdgerunnersEncounterSystem.GetPlayerApartmentIndex(gi, player) : -1;
    let aliveMaxTac: Int32 = this.CountAliveAptRaidMaxTac();
    let hasPartner: Bool = strictIdx >= 0 && IsDefined(player) && this.HasLiveRomancePartnerInApartment(gi, player, strictIdx);
    let hasOzob: Bool = strictIdx >= 0 && this.HasLiveOzobInApartment(gi, qs, castSys, strictIdx);
    return s"strictIdx=\(strictIdx) aptIdx=\(aptIdx) raidActive=\(this.m_aptRaidActive) raidPending=\(this.m_aptRaidPending) isOzob=\(this.m_aptRaidIsOzobTriggered) partnerRolled=\(this.m_partnerRaidRolledThisVisit) ozobTriggered=\(this.m_ozobAptRaidTriggeredThisVisit) aliveMaxTac=\(aliveMaxTac) hasPartner=\(hasPartner) hasOzob=\(hasOzob)";
  }

  public const func GetEndgameAndSteveDebugState() -> String {
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let embersActive: Bool = IsDefined(qs) ? this.IsEmbersTrapActive(qs) : false;
    let steveGuitar: String = "none";
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(gi);
    if IsDefined(castSys) && IsDefined(ts) {
      let steve: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Steve);
      if IsDefined(steve) && steve.IsAttached() && !steve.IsDead() {
        let heldItem: wref<ItemObject> = ts.GetItemInSlot(steve, t"AttachmentSlots.WeaponLeft");
        if IsDefined(heldItem) {
          let heldTdbid: TweakDBID = ItemID.GetTDBID(heldItem.GetItemID());
          if heldTdbid == t"Items.Edgerunners2076_SteveGuitarDeluze" {
            steveGuitar = "deluze";
          } else if heldTdbid == t"Items.Edgerunners2076_SteveGuitarTensor" {
            steveGuitar = "tensor";
          }
        }
        if Equals(steveGuitar, "none") {
          if IsDefined(ts.GetItemDataByTDBID(steve, t"Items.Edgerunners2076_SteveGuitarDeluze")) {
            steveGuitar = "deluze";
          } else if IsDefined(ts.GetItemDataByTDBID(steve, t"Items.Edgerunners2076_SteveGuitarTensor")) {
            steveGuitar = "tensor";
          }
        }
      }
    }
    return s"embersActive=\(embersActive) embersTriggered=\(this.m_embersTrapTriggered) steveSpawned=\(this.m_steveStairsSpawned) steveWs=\(this.m_lastSteveWorkspotNodeRef) steveGuitar=\(steveGuitar)";
  }

  // Dispatches a real GoToFloor event onto the active LiftDevice so @wrapMethod(LiftDevice) OnGoToFloor runs organically.
  public func DispatchCurrentElevatorGoToFloor() -> Bool {
    let gi: GameInstance = this.GetGameInstance();
    let elev: wref<GameObject>;
    if LiftDevice.GetCurrentElevator(gi, elev) && IsDefined(elev) {
      let evt: ref<GoToFloor> = new GoToFloor();
      elev.QueueEvent(evt);
      return true;
    }
    let player: ref<GameObject> = GameInstance.GetPlayerSystem(gi).GetLocalPlayerMainGameObject();
    let tgtSys: ref<TargetingSystem> = GameInstance.GetTargetingSystem(gi);
    if IsDefined(player) && IsDefined(tgtSys) {
      let query: TargetSearchQuery = TSQ_ALL();
      query.testedSet = TargetingSet.Complete;
      query.maxDistance = 6.0;
      query.filterObjectByDistance = true;
      query.includeSecondaryTargets = true;
      query.ignoreInstigator = true;
      let parts: array<TS_TargetPartInfo>;
      tgtSys.GetTargetParts(player, query, parts);
      let i: Int32 = 0;
      while i < ArraySize(parts) {
        let comp: ref<TargetingComponent> = TS_TargetPartInfo.GetComponent(parts[i]);
        if IsDefined(comp) {
          let lift: ref<LiftDevice> = comp.GetEntity() as LiftDevice;
          if IsDefined(lift) {
            let evt2: ref<GoToFloor> = new GoToFloor();
            lift.QueueEvent(evt2);
            return true;
          }
        }
        i += 1;
      }
    }
    return false;
  }

  // Read-only inspector verifying that a nearby apartment computer exposes the native er2076_config OS tab.
  public func HasNearbyApartmentConfigTab(radius: Float) -> Bool {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = GameInstance.GetPlayerSystem(gi).GetLocalPlayerMainGameObject();
    let tgtSys: ref<TargetingSystem> = GameInstance.GetTargetingSystem(gi);
    if !IsDefined(player) || !IsDefined(tgtSys) {
      return false;
    }
    let query: TargetSearchQuery = TSQ_ALL();
    query.testedSet = TargetingSet.Complete;
    query.maxDistance = radius > 1.0 ? radius : 15.0;
    query.filterObjectByDistance = true;
    query.includeSecondaryTargets = true;
    query.ignoreInstigator = true;
    let parts: array<TS_TargetPartInfo>;
    tgtSys.GetTargetParts(player, query, parts);
    let seenIds: array<EntityID>;
    let i: Int32 = 0;
    while i < ArraySize(parts) {
      let comp: ref<TargetingComponent> = TS_TargetPartInfo.GetComponent(parts[i]);
      if IsDefined(comp) {
        let ent: ref<Entity> = comp.GetEntity();
        if IsDefined(ent) && !ArrayContains(seenIds, ent.GetEntityID()) {
          ArrayPush(seenIds, ent.GetEntityID());
          let dev: ref<Device> = ent as Device;
          if IsDefined(dev) {
            let compPs: ref<ComputerControllerPS> = dev.GetDevicePS() as ComputerControllerPS;
            if IsDefined(compPs) {
              let pkgs: array<SComputerMenuButtonWidgetPackage> = compPs.GetMenuButtonWidgets();
              let k: Int32 = 0;
              while k < ArraySize(pkgs) {
                if Equals(pkgs[k].widgetName, "er2076_config") {
                  return true;
                }
                k += 1;
              }
            }
          }
        }
      }
      i += 1;
    }
    return false;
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
    this.m_kiwiPreShardLineShown = false;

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
    let reqInt: Int32 = EdgerunnersConfig.KiwiInspectIntRequired();
    let hasReqInt: Bool = effectiveInt >= reqInt;
    let wasLive: Bool = this.IsCustomDialogLiveOnBlackboard(207601);
    if wasLive && Equals(this.m_afterlifeKiwiPromptIs15Int, hasReqInt) {
      return;
    }
    let c0: ListChoiceData;
    c0.inputActionName = n"None";
    c0.localizedName = "Take Shard Without Inspecting";
    ChoiceTypeWrapper.SetType(c0.type, gameinteractionsChoiceType.QuestImportant);

    let c1: ListChoiceData;
    c1.inputActionName = n"None";
    c1.localizedName = s"[\(reqInt) INT] Inspect Shard";
    if hasReqInt {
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
      this.m_afterlifeKiwiPromptIs15Int = hasReqInt;
      if !wasLive && !this.m_kiwiPreShardLineShown {
        this.m_kiwiPreShardLineShown = true;
        let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(this.GetGameInstance());
        if IsDefined(fb) {
          fb.PlayVoiceLine("Kiwi", n"Edgerunners2076_VO_kiwi_001", "Need a Plan B for a job coming up. Shard's got the drop details—gear for the prep.", n"cp_bumpers_temp_sfx_music_start", 5.5);
        }
      }
    }
  }

  public func ClearAfterlifeKiwiPrompt() -> Void {
    this.m_kiwiPreShardLineShown = false;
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
    if !this.m_gasKiwiOfferVoPlayed {
      this.m_gasKiwiOfferVoPlayed = true;
      let fbKiwiGas: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(this.GetGameInstance());
      if IsDefined(fbKiwiGas) {
        fbKiwiGas.PlayWave2VoiceLine("Kiwi", n"Edgerunners2076_VO_kiwi_005", "Faraday burned me. Take this tracking shard—call it even, and don't slow down for me.", "er2076_037", 5.8);
      }
    }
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
      return this.ConfirmLiveDialogHubChoice(this.m_activeDialogHubID, this.m_dialogSelectedIndex);
    }

    return false;
  }

  public func ConfirmLiveDialogHubChoice(expectedHubId: Int32, selIdx: Int32) -> Bool {
    if expectedHubId <= 0 || this.m_activeDialogHubID != expectedHubId {
      return false;
    }
    if !this.IsCustomDialogLiveOnBlackboard(expectedHubId) {
      return false;
    }
    if selIdx < 0 || selIdx >= this.m_dialogChoiceCount {
      return false;
    }
    FTLog(s"[Edgerunners2076] ConfirmLiveDialogHubChoice hubId=\(expectedHubId) selIdx=\(selIdx)");
    if expectedHubId == 207601 {
      if selIdx == 0 {
        this.TakeKiwiShardWithoutInspecting();
        return true;
      }
      if selIdx == 1 {
        if this.GetPlayerEffectiveIntelligence() >= EdgerunnersConfig.KiwiInspectIntRequired() {
          this.ClearAfterlifeKiwiPrompt();
          this.ActivateEdgerunnersJournalQuest();
          this.AttemptKiwiBDBreach();
          return true;
        }
        return false;
      }
      return false;
    }
    if expectedHubId == 207602 {
      this.ResolveKiwiTrackerOffer(selIdx == 0);
      return true;
    }
    if expectedHubId == 207603 {
      this.HandleOzobHangoutChoice(selIdx);
      return true;
    }
    if expectedHubId == 207604 {
      this.HandleMikoshiTerminalChoice(selIdx);
      return true;
    }
    if expectedHubId == 207605 {
      this.HandleMikoshiDoorEscapeChoice(selIdx);
      return true;
    }
    if expectedHubId == 207606 {
      this.HandleMikoshiVanEscapeChoice(selIdx);
      return true;
    }
    if expectedHubId == 207607 {
      this.HandleH10BoxingBotChoice(selIdx);
      return true;
    }
    if expectedHubId == 207608 {
      this.HandleMikoshiChoiceSelection(selIdx);
      return true;
    }
    if expectedHubId == 207609 {
      this.HandleH10DeskPillsChoice(selIdx);
      return true;
    }
    if expectedHubId == 207610 {
      this.HandleRebeccaMotelRomanceChoice(selIdx);
      return true;
    }
    if expectedHubId == 207611 {
      this.HandleKiwiBalconyRomanceChoice(selIdx);
      return true;
    }
    if expectedHubId == 207612 {
      this.HandleLucyMotelRomanceChoice(selIdx);
      return true;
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
    let firstEscPhase: Int32 = qs.GetFact(EdgerunnersFacts.FirstEscapePhase());
    if firstEscPhase == 3 || firstEscPhase == 4 {
      return "Escape Arasaka Tower";
    }
    let raidPhase: Int32 = qs.GetFact(EdgerunnersFacts.MikoshiRaidPhase());
    if raidPhase >= 1 {
      return "Arasaka Data-Heist Raid";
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
    let firstEscPhase: Int32 = qs.GetFact(EdgerunnersFacts.FirstEscapePhase());
    if firstEscPhase == 3 {
      let remEsc3: Int32 = this.CountLivingMikoshiGuards() + ArraySize(this.m_pendingMikoshiGuardRequests);
      if remEsc3 > 0 {
        return s"Fight to the Service Exit or Arasaka Van (\(remEsc3) left)";
      }
      return "Escape via the Service Exit or Arasaka Van";
    }
    if firstEscPhase == 4 {
      let remEsc4: Int32 = this.CountLivingMikoshiGuards() + ArraySize(this.m_pendingMikoshiGuardRequests);
      if remEsc4 > 0 {
        return s"Clear Lobby ambush (\(remEsc4) left) & exit Arasaka Tower";
      }
      return "Exit through the Arasaka Tower front doors";
    }
    let raidPhase: Int32 = qs.GetFact(EdgerunnersFacts.MikoshiRaidPhase());
    if raidPhase == 1 {
      let totalW: Int32 = EdgerunnersConfig.MikoshiRaidTotalWaves();
      let curW: Int32 = Max(1, this.m_mikoshiRaidWaveIndex);
      let remRaid1: Int32 = this.CountLivingMikoshiGuards() + ArraySize(this.m_pendingMikoshiGuardRequests);
      return s"Clear Smasher's Hall — Wave \(curW)/\(totalW) (\(remRaid1) left)";
    }
    if raidPhase == 2 {
      return "Jack in to the Mikoshi Access Point";
    }
    if raidPhase == 3 {
      let remRaid3: Int32 = this.CountLivingMikoshiGuards() + ArraySize(this.m_pendingMikoshiGuardRequests);
      if remRaid3 > 0 {
        return s"Fight to the Service Exit or Arasaka Van (\(remRaid3) left)";
      }
      return "Escape via the Service Exit or Arasaka Van";
    }
    if raidPhase == 4 {
      let remRaid4: Int32 = this.CountLivingMikoshiGuards() + ArraySize(this.m_pendingMikoshiGuardRequests);
      if remRaid4 > 0 {
        return s"Clear Lobby ambush (\(remRaid4) left) & exit Arasaka Tower";
      }
      return "Exit through the Arasaka Tower front doors";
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
      if this.m_actWaypointKind == 5 { return "Pickup some VR headsets"; }
    }
    if this.m_hasAfterlifeKiwiMappin {
      return "Talk to Kiwi at the Afterlife";
    }
    return "";
  }

  public func RegisterQuestTrackerController(ctrl: wref<QuestTrackerGameController>) -> Void {
    if IsDefined(ctrl) {
      this.m_questTrackerCtrl = ctrl;
    }
  }

  public func UnregisterQuestTrackerController(ctrl: wref<QuestTrackerGameController>) -> Void {
    if Equals(this.m_questTrackerCtrl, ctrl) {
      this.m_questTrackerCtrl = null;
    }
  }

  public func PushFaradayHudBarNow() -> Void {
    if IsDefined(this.m_questTrackerCtrl) {
      this.m_questTrackerCtrl.OnEdgerunnersFaradayTimerChanged(0);
    }
  }

  public func SyncHudTrackerIfChanged() -> Void {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGameInstance());
    if !IsDefined(qs) {
      return;
    }
    let sig: String = s"\(this.GetLiveTrackerTitle())|\(this.GetLiveTrackerObjectiveText())|\(qs.GetFact(EdgerunnersFacts.NocturneDisabled()))|\(qs.GetFact(EdgerunnersFacts.FaradayEvacActive()))|\(qs.GetFact(EdgerunnersFacts.FaradayEvacSecondsLeft()))";
    if NotEquals(sig, this.m_lastHudTrackerSig) {
      this.m_lastHudTrackerSig = sig;
      let nextSeq: Int32 = qs.GetFact(EdgerunnersFacts.HudTrackerSeq()) + 1;
      if nextSeq > 1000000 {
        nextSeq = 1;
      }
      qs.SetFact(EdgerunnersFacts.HudTrackerSeq(), nextSeq);
      this.PushFaradayHudBarNow();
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
    if this.HasNativeJournalPinPositionForObjective("01_talk_kiwi") {
      return;
    }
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
    ArrayClear(this.m_bouncedJournalPinHashes);
    this.m_lastDavidBarVisible = false;
    this.m_lastKiwiBarVisible = false;
    this.m_lastDavidBarText = "";
    this.m_lastKiwiBarText = "";
    this.m_lastFaradayBarVisible = false;
    this.m_lastFaradayBarText = "";
    this.m_attachedTraumaAv = null;
    this.m_h10OmegaBottleObj = null;
    this.m_h10PseudoBottleObj = null;
    this.ClearFaradayEvacTrackingOnly();
    this.m_afterlifeKiwiSpawned = false;
    this.m_hasAfterlifeKiwiMappin = false;
    this.m_afterlifeKiwiPromptIs15Int = false;
    this.m_kiwiPreShardLineShown = false;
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
    this.m_devForceLucyHoodie = false;
    this.m_smasherSeenInPlaza = false;
    this.m_corpoPlazaNeedsRespawn = false;
    this.m_corpoPlazaMissingBossTicks = 0;
    this.m_corpoPlazaBossRespawnAttempts = 0;
    this.m_reunionHealTicks = 0;
    this.m_reunionHealAttempts = 0;
    this.m_corpoPlazaNextTrafficSweepTime = 0.0;
    this.m_corpoPlazaTrafficSweeps = 0;
    this.m_corpoPlazaClearedVehicles = 0;
    this.m_corpoPlazaClearedPeds = 0;
    this.m_corpoPlazaPanickedPeds = 0;
    this.m_engageRefreshTicks = 0;
    this.m_overrideBuffActive = false;
    this.m_davidStabilizeAttempted = false;
    this.m_davidCybskelStruggleStage = 0;
    this.m_davidCybskelNextStageTime = 0.0;
    this.m_davidCybskelLastHpPct = 100.0;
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
    this.m_hasLucyApartmentMappin = false;
    this.m_lucyApartmentSpawned = false;
    this.m_lucyApartmentCombatPresetSet = false;
    this.m_lucyApartmentHitByPlayer = false;
    this.m_lucyApartmentHostile = false;
    this.m_lucyApartmentWalkingAway = false;
    this.m_lucyApartmentHangAroundElapsed = 0.0;
    this.m_lucyApartmentMissingTicks = 0;
    this.m_lucyApartmentCombatRefreshTicks = 0;
    this.m_lucyApartmentHostileRefreshTicks = 0;
    this.m_lucyApartmentNextHackNetWatchTime = 0.0;
    ArrayClear(this.m_pendingLucyCorpseRequests);
    ArrayClear(this.m_lucyCorpses);
    ArrayClear(this.m_pendingLucyNetWatchRequests);
    ArrayClear(this.m_lucyNetWatch);
    this.m_maineStreamSettleTicks = 0;
    this.m_lucyStreamSettleTicks = 0;
    this.m_rebeccaStreamSettleTicks = 0;
    this.m_constructionStreamSettleTicks = 0;
    this.m_maineCorpseBatchIndex = 0;
    this.m_maineSettleStallTicks = 0;
    this.m_lucySettleStallTicks = 0;
    this.m_reginaOpeningSmsCooldownTicks = 0;
    this.m_hasRebeccaAllFoodsMappin = false;
    this.m_rebeccaAllFoodsSpawned = false;
    this.m_rebeccaAllFoodsCombatPresetSet = false;
    this.m_allFoodsRebeccaHitByPlayer = false;
    this.m_allFoodsRebeccaHostile = false;
    this.m_allFoodsRebeccaKillHandled = false;
    this.m_rebeccaAllFoodsWalkingAway = false;
    this.m_rebeccaMotelShootActive = false;
    this.m_rebeccaMotelReplyDelayID = GetInvalidDelayID();
    this.m_rebeccaMotelShootDelayID = GetInvalidDelayID();
    this.m_kiwiBalconyTrapPhase = 0;
    this.m_kiwiBalconyTrapDelayID = GetInvalidDelayID();
    this.m_lucyMotelTrapActive = false;
    this.m_lucyMotelReplyDelayID = GetInvalidDelayID();
    this.m_kiwiBalconyLastPity = false;
    this.m_ozobMotelSandwichDropped = false;
    this.m_ozobAptSandwichArmed = false;
    this.m_ozobAptSandwichAttached = false;
    this.m_ozobAptSandwichAttachRetries = 0;
    this.m_ozobAptSandwichDropped = false;
    this.m_lastOzobSandwichDropZ = -99999.0;
    let emptyOzobDropID: EntityID;
    this.m_lastOzobSandwichDropID = emptyOzobDropID;
    this.m_steveStairsSpawned = false;
    this.m_lastSteveWorkspotNodeRef = "";
    this.m_steveStairsSetupRetries = 0;
    this.m_h10BoxingBotNextSpawnSimTime = 0.0;
    let emptyBoxDespawnID: EntityID;
    this.m_h10BoxingBotPendingDespawnID = emptyBoxDespawnID;
    this.m_h10BoxingBotDespawnSimTime = 0.0;
    this.m_rebeccaAllFoodsHangAroundElapsed = 0.0;
    this.m_rebeccaAllFoodsMissingTicks = 0;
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
    this.m_inApartment = false;
    this.m_currentApartmentIdx = -1;
    this.m_aptRaidPending = false;
    this.m_aptRaidApartmentIdx = -1;
    this.m_aptRaidTriggerTime = 0.0;
    this.m_aptRaidActive = false;
    this.m_aptRaidCombatRefreshTicks = 0;
    ArrayClear(this.m_pendingAptRaidRequests);
    ArrayClear(this.m_aptRaidMaxTac);
    this.m_inVendorShop = false;
    this.m_hasLastVendorShopPos = false;
    this.m_lastVendorShopPos = Vector4(0.0, 0.0, 0.0, 1.0);
    this.m_mikoshiMusicPlaying = false;
    this.m_mikoshiMusicDevOverride = false;
    this.m_mikoshiMusicStartSimTime = 0.0;
    this.m_mikoshiMusicSuppressTicks = 0;
    ArrayClear(this.m_pendingMikoshiGuardRequests);
    ArrayClear(this.m_mikoshiGuards);
    this.m_mikoshiGuardsSpawnedThisVisit = false;
    this.m_mikoshiGuardsAggroed = false;
    this.m_mikoshiGuardCombatRefreshTicks = 0;
    this.m_firstEscapePhaseListenerID = 0u;
    this.m_firstEscapeSettleStartSimTime = -1.0;
    this.m_firstEscapeNestWaveSpawned = false;
    this.m_firstEscapeLobbyWaveSpawned = false;
    this.m_hasMikoshiObjectiveMappin = false;
    this.m_mikoshiObjectiveMappinMode = 0;
    this.m_hasMikoshiDoorPin = false;
    this.m_hasMikoshiVanPin = false;
    this.m_mikoshiVanRequestID = 0u;
    this.m_mikoshiVan = null;
    this.m_mikoshiVanEscapePending = false;
    this.m_mikoshiVanIsFirstRun = false;
    this.m_mikoshiVanMounted = false;
    this.m_mikoshiVanWaitStartSimTime = 0.0;
    this.m_mikoshiVanMountedStartSimTime = 0.0;
    this.m_ozobAptRaidPromoted = false;
    this.m_ozobAptRaidTriggeredThisVisit = false;
    this.m_aptRaidIsOzobTriggered = false;
    this.m_partnerRaidRolledThisVisit = false;
    this.m_lucyApartmentRespawnAttempts = 0;
    this.m_rebeccaAllFoodsRespawnAttempts = 0;
    this.m_repeatRaidOp55n1SettlePending = false;
    this.m_maineSkipDiagLogged = false;
    this.m_h10BoxingBotRequestID = 0u;
    this.m_h10BoxingBot = null;
    this.m_h10BoxingPadYaw = 0.0;
    this.m_h10BoxingSparActive = false;
    this.m_h10BoxingMatchEndSimTime = -999.0;
    this.m_h10DeskPillsLastUseSimTime = -999.0;
    this.m_lastJohnnyQuestSweepSimTime = -999.0;
    this.m_lastApartmentTier1PushSimTime = -999.0;
    this.m_lastReaperLaunchSimTime = -999.0;
    this.m_corpoPlazaUsesNinjas = false;
    ArrayClear(this.m_pendingCorpoNinjaRequests);
    ArrayClear(this.m_corpoPlazaNinjas);
    this.m_corpoPlazaNinjasSpawnedCount = 0;
    this.m_scavAmbushSpawned = false;
    this.m_scavAmbushActive = false;
    this.m_scavAmbushSpawnedCount = 0;
    ArrayClear(this.m_pendingScavRequests);
    ArrayClear(this.m_scavAmbushEnemies);
    this.m_scavCombatRefreshTicks = 0;
    this.m_postTestKiwiDelayID = GetInvalidDelayID();
    this.m_motelHangoutSpawned = false;
    this.m_motelSandwichDropped = false;
    this.m_motelWave1Pending = false;
    this.m_motelWave1DelayID = GetInvalidDelayID();
    let emptyGetawayID: EntityID;
    this.m_getawaySuvState = 0;
    this.m_getawaySuvRequestID = 0u;
    this.m_getawaySuv = null;
    this.m_getawaySuvID = emptyGetawayID;
    this.m_getawayFalco = null;
    this.m_getawayFalcoID = emptyGetawayID;
    this.m_getawayLucy = null;
    this.m_getawayLucyID = emptyGetawayID;
    this.m_getawayIsHijackedCar = false;
    this.m_getawayHijackAttempted = false;
    this.m_getawayWaypointIdx = 0;
    this.m_getawayBoardingStartTime = 0.0;
    this.m_getawayDriveStartTime = 0.0;
    this.m_getawayArrivedStartTime = 0.0;
    this.m_getawayPanicFallbackSent = false;
    this.m_getawayHardMountDone = false;
    this.m_getawayHardUnmountDone = false;
    this.m_getawayWalkDispatched = false;
    this.m_getawayStallTicks = 0;
    this.m_getawayStallCount = 0;
    this.m_getawaySeatsReleased = false;
    this.m_getawayPssArmedByMod = false;
    this.m_getawayJogDispatched = false;
    this.m_reunionSpawned = false;
    this.m_ozobMotelSandwichDropped = false;
    this.m_reunionSuvRequestID = 0u;
    this.m_reunionSuv = null;
    this.m_reunionSuvID = emptyGetawayID;
    this.m_hasOzobHangoutMappin = false;
    this.m_ozobChatIdx = 0;
    this.m_ozobFlirtIdx = 0;
    this.m_ozobCuddleIdx = 0;
    this.m_ozobSpawnSimTime = -999.0;
  }

  // ---------------------------------------------------------------------------
  // 8. Pre-Afterlife Kabuki Construction Site NCPD Scanner Hustle
  // ---------------------------------------------------------------------------

  // Eligible pre-Afterlife once Stage 1 (Maine + Lucy) & Stage 2 (Rebecca) are resolved.
  // Launch gate (!spawned): requires Rebecca alive AND >= 2 of {David, Rebecca, Lucy} alive (never spawns solo David).
  // Active fight gate (spawned): requires >= 1 of {David, Rebecca, Lucy} alive so killing Rebecca first mid-fight never aborts combat.
  private const func IsConstructionSiteEligible() -> Bool {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGameInstance());
    if !IsDefined(qs) {
      return false;
    }
    if qs.GetFact(EdgerunnersFacts.HoneypotExposed()) != 0
      || qs.GetFact(EdgerunnersFacts.KiwiBreachFailed()) != 0
      || qs.GetFact(EdgerunnersFacts.SmasherAttempted()) != 0
      || qs.GetFact(EdgerunnersFacts.QuestFailed()) != 0
      || qs.GetFact(EdgerunnersFacts.ConstructionNcpdDone()) != 0 {
      return false;
    }
    let maineResolved: Bool = qs.GetFact(EdgerunnersFacts.MainePsychoDone()) == 1
      || qs.GetFact(EdgerunnersFacts.MaineDead()) == 1;
    let lucyResolved: Bool = qs.GetFact(EdgerunnersFacts.LucyPsychoDone()) == 1
      || qs.GetFact(EdgerunnersFacts.LucyPsychoFailed()) == 1
      || qs.GetFact(EdgerunnersFacts.LucyDead()) == 1;
    let rebeccaResolved: Bool = qs.GetFact(EdgerunnersFacts.RebeccaPsychoDone()) == 1
      || qs.GetFact(EdgerunnersFacts.RebeccaPsychoFailed()) == 1
      || qs.GetFact(EdgerunnersFacts.RebeccaDead()) == 1;
    if !maineResolved || !lucyResolved || !rebeccaResolved {
      return false;
    }
    let aliveCrew: Int32 = 0;
    if qs.GetFact(EdgerunnersFacts.DavidDead()) == 0 {
      aliveCrew += 1;
    }
    if qs.GetFact(EdgerunnersFacts.RebeccaDead()) == 0 {
      aliveCrew += 1;
    }
    if qs.GetFact(EdgerunnersFacts.LucyDead()) == 0 {
      aliveCrew += 1;
    }
    if !this.m_constructionSiteSpawned {
      if qs.GetFact(EdgerunnersFacts.RebeccaDead()) != 0
        || aliveCrew < 2
        || qs.GetFact(EdgerunnersFacts.ReginaLucyWarnActive()) != 0
        || qs.GetFact(EdgerunnersFacts.ReginaLucyWarnSent()) != 0
        || qs.GetFact(EdgerunnersFacts.RevengeAmbushCdActive()) != 0
        || this.IsRevengeAmbushActiveOrDisengaging() {
        return false;
      }
    } else if aliveCrew < 1 {
      return false;
    }
    if this.m_spikedBdKnockoutActive
      || this.m_badlandsWave != 0
      || this.m_corpoPlazaActive
      || this.IsRevengeAmbushActiveOrDisengaging() {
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
    this.m_constructionStreamSettleTicks = 0;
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
    // Clear any leftover All Foods Rebecca or Japantown Lucy actor (e.g. after fast-travel/TP) before spawning the Construction Site crew.
    if this.m_rebeccaAllFoodsSpawned {
      this.DespawnRebeccaAllFoodsActors();
    }
    if this.m_lucyApartmentSpawned {
      this.DespawnLucyApartmentActors();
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
      let stateSysCs: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(this.GetGameInstance());
      if IsDefined(stateSysCs) {
        stateSysCs.MarkDavidQuestStarted();
      }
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
      this.m_constructionStreamSettleTicks = 0;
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
      this.m_constructionStreamSettleTicks = this.AdvanceOutdoorStreamSettleTicks(
        player,
        castSys,
        anchor,
        dist2D <= EdgerunnersConfig.ConstructionSiteSpawnRadius(),
        this.m_constructionStreamSettleTicks
      );
      if this.m_constructionStreamSettleTicks >= 2 && IsDefined(castSys) {
        this.m_constructionStreamSettleTicks = 0;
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
      fb.PlayVoiceLine("Rebecca", n"Edgerunners2076_VO_rebecca_001", "Hey! This salvage is ours, gonk—back the fuck off!", n"mus_e3_spa_place", 4.0);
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
      if (!IsDefined(rebecca) || rebecca.IsDead()) && !this.m_constructionFallbackVoPlayed {
        let fbConst: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
        if IsDefined(fbConst) {
          if IsDefined(david) && !david.IsDead() {
            this.m_constructionFallbackVoPlayed = true;
            fbConst.PlayWave2VoiceLine("David", n"Edgerunners2076_VO_david_001", "Hey! Back off, choom—you don't want any part of this!", "er2076_025", 4.0);
          } else if IsDefined(lucy) && !lucy.IsDead() {
            this.m_constructionFallbackVoPlayed = true;
            fbConst.PlayWave2VoiceLine("Lucy", n"Edgerunners2076_VO_lucy_005", "Wrong yard, merc. Walk away before I fry your optics.", "er2076_032", 4.2);
          }
        }
      }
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
    if qs.GetFact(EdgerunnersFacts.SmasherAttempted()) != 0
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
    FTLog("[Edgerunners2076] RegisterMainePsychoMappin: registered Arroyo West Maine Cyberpsycho native HuntForPsychoVariant map pin.");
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
    this.m_maineStreamSettleTicks = 0;
    this.m_maineCorpseBatchIndex = 0;
    this.m_maineSettleStallTicks = 0;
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
        if !this.m_maineDorioShardDropped || !this.m_maineFaultShardDropped {
          this.TryDropPendingMaineShards(npc, this.GetLocalPlayer());
        }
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
    } else {
      FTLog(s"[Edgerunners2076] SpawnMainePsychoMaxTacAt: RequestUnitSpawn returned 0u at (\(spawnPos.X), \(spawnPos.Y), \(spawnPos.Z)).");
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

  // Atomic GiveItem(owner) -> SpawnItemDropOfManyItems(owner, ..., n"playerDropBag", ...) with SpawnItemDrop fallback & RemoveItem rollback.
  // Never calls GiveItem(player, shardID) because PlayerPuppet.OnItemAddedToInventory auto-consumes Gen_Readable shards into V's journal.
  private func SpawnMainePsychoShardAt(owner: ref<GameObject>, player: ref<GameObject>, itemTdbid: TweakDBID, journalPath: String, x: Float, y: Float, approxZ: Float) -> Bool {
    let gi: GameInstance = this.GetGameInstance();
    let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(gi);
    let lm: ref<LootManager> = GameInstance.GetLootManager(gi);
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    if !IsDefined(owner) || !IsDefined(ts) || !IsDefined(lm) || !IsDefined(TweakDBInterface.GetItemRecord(itemTdbid)) {
      return false;
    }
    let itemID: ItemID = ItemID.FromTDBID(itemTdbid);
    if IsDefined(player) && ts.GetItemQuantity(player, itemID) > 0 {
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

    let qtyBefore: Int32 = ts.GetItemQuantity(owner, itemID);
    ts.GiveItem(owner, itemID, 1);

    let instructions: array<DropInstruction>;
    ArrayPush(instructions, DropInstruction.Create(itemID, 1));
    let spawned: Bool = lm.SpawnItemDropOfManyItems(owner, instructions, n"playerDropBag", dropPos, rot);
    if !spawned {
      spawned = lm.SpawnItemDrop(owner, itemID, dropPos, rot);
    }
    if !spawned {
      if ts.GetItemQuantity(owner, itemID) > qtyBefore {
        ts.RemoveItem(owner, itemID, 1);
      }
      this.DebugLog(s"Maine shard drop spawn failed for \(TDBID.ToStringDEBUG(itemTdbid)); rolled back item on NPC owner.");
      return false;
    }
    return true;
  }

  private func TryDropPendingMaineShards(owner: ref<GameObject>, player: ref<GameObject>) -> Void {
    if !IsDefined(owner) {
      return;
    }
    let anchor: Vector4 = EdgerunnersConfig.MainePsychoAnchorPosition();
    if !this.m_maineDorioShardDropped {
      this.m_maineDorioShardDropped = this.SpawnMainePsychoShardAt(
        owner,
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
        owner,
        player,
        t"Items.Edgerunners2076_Shard_IsThisMyFault",
        "onscreens/emails/edgerunners2076/shard_is_this_my_fault",
        anchor.X + 2.7,
        anchor.Y - 1.4,
        anchor.Z
      );
    }
  }

  private func SpawnMainePsychoScene(player: ref<GameObject>, castSys: ref<EdgerunnersCastSystem>) -> Void {
    let anchor: Vector4 = EdgerunnersConfig.MainePsychoAnchorPosition();
    let approach: Vector4 = EdgerunnersConfig.MainePsychoSafeApproachPosition();

    this.m_mainePsychoSpawned = true;
    this.m_maineCombatRefreshTicks = 0;
    this.m_maineMaxTacProvoked = false;
    this.m_maineMaxTacStoodDown = false;
    this.m_maineCorpseBatchIndex = 0;
    this.m_maineSettleStallTicks = 0;

    let mainePos: Vector4 = this.MakeGroundPos(anchor.X, anchor.Y, anchor.Z);
    castSys.SpawnCastMemberAt(EdgerunnersCastRole.Maine, mainePos, approach, true, false);

    // 4 live MaxTac elites (MeleeMa, ShotgunMa, RifleMa, SniperWa — no HMG GunnerMb) pulled inward
    // around Maine while keeping the WNW approach corridor (-20, +10) completely unobstructed.
    // The 20 corpses (4 Trauma Team + 16 NCPD) stagger in 4 batches of 5 across subsequent 0.5s ticks.
    this.SpawnMainePsychoMaxTacAt(t"Character.Edgerunners2076_MaineMaxTac_MeleeMa", anchor.X + 4.6, anchor.Y + 7.6, anchor.Z, mainePos);
    this.SpawnMainePsychoMaxTacAt(t"Character.Edgerunners2076_MaineMaxTac_ShotgunMa", anchor.X + 8.2, anchor.Y - 1.2, anchor.Z, mainePos);
    this.SpawnMainePsychoMaxTacAt(t"Character.Edgerunners2076_MaineMaxTac_RifleMa", anchor.X - 3.2, anchor.Y + 10.2, anchor.Z, mainePos);
    this.SpawnMainePsychoMaxTacAt(t"Character.Edgerunners2076_MaineMaxTac_SniperWa", anchor.X + 7.8, anchor.Y - 9.2, anchor.Z, mainePos);

    FTLog("[Edgerunners2076] SpawnMainePsychoScene: spawned hostile Maine + 4 MaxTac (Melee/Shotgun/Rifle/Sniper); 20 corpses staggered in 4x5 batches.");
  }

  private func SpawnNextMaineCorpseBatch(anchor: Vector4) -> Void {
    let batch: Int32 = this.m_maineCorpseBatchIndex;
    if batch == 0 {
      // Batch 0: 4 Trauma Team corpses (first finished triggers TryDropPendingMaineShards) + 1st NCPD corpse.
      this.SpawnMainePsychoCorpseAt(t"Character.trauma_soldier_ranged2_dian_ma", anchor.X - 0.4, anchor.Y + 3.6, anchor.Z, anchor);
      this.SpawnMainePsychoCorpseAt(t"Character.trauma_soldier_ranged2_dian_ma", anchor.X + 3.2, anchor.Y + 2.8, anchor.Z, anchor);
      this.SpawnMainePsychoCorpseAt(t"Character.trauma_soldier_shotgun2_zhuo_ma_rare", anchor.X - 3.8, anchor.Y - 1.8, anchor.Z, anchor);
      this.SpawnMainePsychoCorpseAt(t"Character.trauma_rare_officer_chao_ma", anchor.X + 0.8, anchor.Y - 4.4, anchor.Z, anchor);
      this.SpawnMainePsychoCorpseAt(t"Character.ncpd_police_ranged2_lexington_ma", anchor.X - 5.6, anchor.Y + 3.4, anchor.Z, anchor);
    } else if batch == 1 {
      // Batch 1: 5 mid-ring NCPD corpses.
      this.SpawnMainePsychoCorpseAt(t"Character.ncpd_police_ranged2_lexington_wa", anchor.X - 2.8, anchor.Y + 6.2, anchor.Z, anchor);
      this.SpawnMainePsychoCorpseAt(t"Character.ncpd_police_ranged2_saratoga_ma", anchor.X + 2.4, anchor.Y + 6.6, anchor.Z, anchor);
      this.SpawnMainePsychoCorpseAt(t"Character.ncpd_police_ranged2_saratoga_wa", anchor.X + 6.4, anchor.Y + 3.8, anchor.Z, anchor);
      this.SpawnMainePsychoCorpseAt(t"Character.ncpd_police_ranged2_copperhead_ma", anchor.X + 7.2, anchor.Y - 0.8, anchor.Z, anchor);
      this.SpawnMainePsychoCorpseAt(t"Character.ncpd_police_ranged2_copperhead_wa", anchor.X + 5.4, anchor.Y - 5.2, anchor.Z, anchor);
    } else if batch == 2 {
      // Batch 2: 4 mid-ring NCPD corpses + 1st outer-mid NCPD corpse.
      this.SpawnMainePsychoCorpseAt(t"Character.ncpd_police_melee2_baton_ma", anchor.X + 1.2, anchor.Y - 7.8, anchor.Z, anchor);
      this.SpawnMainePsychoCorpseAt(t"Character.ncpd_police_melee2_baton_wa", anchor.X - 3.6, anchor.Y - 6.6, anchor.Z, anchor);
      this.SpawnMainePsychoCorpseAt(t"Character.ncpd_constable_ranged1_lexington_ma", anchor.X - 7.2, anchor.Y - 3.4, anchor.Z, anchor);
      this.SpawnMainePsychoCorpseAt(t"Character.ncpd_inspector_ranged1_lexington_ma", anchor.X - 6.8, anchor.Y + 0.4, anchor.Z, anchor);
      this.SpawnMainePsychoCorpseAt(t"Character.ncpd_police_ranged2_saratoga_ma", anchor.X - 0.8, anchor.Y + 9.4, anchor.Z, anchor);
    } else if batch == 3 {
      // Batch 3: remaining 5 outer-mid NCPD corpses (4 Trauma Team + 16 NCPD = 20 total).
      this.SpawnMainePsychoCorpseAt(t"Character.ncpd_police_ranged2_copperhead_wa", anchor.X + 9.2, anchor.Y + 2.8, anchor.Z, anchor);
      this.SpawnMainePsychoCorpseAt(t"Character.ncpd_police_ranged2_lexington_wa", anchor.X + 8.8, anchor.Y - 4.6, anchor.Z, anchor);
      this.SpawnMainePsychoCorpseAt(t"Character.ncpd_police_melee2_baton_ma", anchor.X + 4.4, anchor.Y - 8.8, anchor.Z, anchor);
      this.SpawnMainePsychoCorpseAt(t"Character.ncpd_constable_melee1_baton_ma", anchor.X - 1.6, anchor.Y - 9.4, anchor.Z, anchor);
      this.SpawnMainePsychoCorpseAt(t"Character.ncpd_inspector_melee1_baton_ma", anchor.X - 7.6, anchor.Y - 6.4, anchor.Z, anchor);
    }
    this.m_maineCorpseBatchIndex += 1;
    if this.m_maineCorpseBatchIndex == 4 {
      FTLog("[Edgerunners2076] SpawnNextMaineCorpseBatch: all 4 staggered corpse batches requested (4 Trauma Team + 16 NCPD = 20 total).");
    }
  }

  private func CompleteMaineCyberpsycho(peaceful: Bool, player: ref<GameObject>, qs: ref<QuestsSystem>, stateSys: ref<EdgerunnersStateSystem>) -> Void {
    if qs.GetFact(EdgerunnersFacts.MainePsychoDone()) != 0 {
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
    FTLog(s"[Edgerunners2076] CompleteMaineCyberpsycho: completed (peaceful=\(peaceful), reward=$\(reward)).");
  }

  private func AbandonMaineCyberpsycho(qs: ref<QuestsSystem>, stateSys: ref<EdgerunnersStateSystem>) -> Void {
    if qs.GetFact(EdgerunnersFacts.MainePsychoDone()) != 0 {
      return;
    }
    stateSys.RecordMainePsychoAbandoned();
    this.UnregisterMainePsychoMappin();
    this.DespawnMainePsychoActors();
    this.SendNativePhoneSms(
      "contacts/regina_jones",
      "contacts/regina_jones/edgerunners_maine_psycho",
      "contacts/regina_jones/edgerunners_maine_psycho/msg_regina_maine_abandoned"
    );
    this.RefreshWorldProgressionWatches();
    FTLog("[Edgerunners2076] AbandonMaineCyberpsycho: V left active Maine scene (>115m) -> MaineDead=1, MainePsychoDone=1, MainePsychoAbandoned=1, 0 payout.");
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
      this.m_maineStreamSettleTicks = 0;
      this.m_maineSettleStallTicks = 0;
      if dist2D <= EdgerunnersConfig.MainePsychoSpawnRadius() && !this.m_maineSkipDiagLogged {
        this.m_maineSkipDiagLogged = true;
        FTLog(s"[Edgerunners2076] TickMainePsychoEncounter: near anchor (dist2D=\(dist2D)m) but ineligible (honeypot=\(qs.GetFact(EdgerunnersFacts.HoneypotExposed())), kiwiFail=\(qs.GetFact(EdgerunnersFacts.KiwiBreachFailed())), done=\(qs.GetFact(EdgerunnersFacts.MainePsychoDone())), dead=\(qs.GetFact(EdgerunnersFacts.MaineDead()))).");
      }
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

    if qs.GetFact(EdgerunnersFacts.MainePsychoSmsSent()) == 0 && this.m_reginaOpeningSmsCooldownTicks <= 0 {
      if this.SendNativePhoneSms(
        "contacts/regina_jones",
        "contacts/regina_jones/edgerunners_maine_psycho",
        "contacts/regina_jones/edgerunners_maine_psycho/msg_regina_maine_brief"
      ) {
        stateSys.RecordMainePsychoSmsSent();
        this.m_reginaOpeningSmsCooldownTicks = 2;
        FTLog("[Edgerunners2076] TickMainePsychoEncounter: sent Regina Maine briefing SMS (msg_regina_maine_brief); set shared SMS stagger cooldown=2.");
      }
    }

    if !this.m_mainePsychoSpawned {
      let inRange: Bool = dist2D <= EdgerunnersConfig.MainePsychoSpawnRadius();
      this.m_maineStreamSettleTicks = this.AdvanceOutdoorStreamSettleTicks(
        player,
        castSys,
        anchor,
        inRange,
        this.m_maineStreamSettleTicks
      );
      if this.m_maineStreamSettleTicks >= 2 && IsDefined(castSys) {
        FTLog(s"[Edgerunners2076] TickMainePsychoEncounter: terrain settle cleared (dist2D=\(dist2D), stallTicks=\(this.m_maineSettleStallTicks)); spawning Maine scene.");
        this.m_maineStreamSettleTicks = 0;
        this.m_maineSettleStallTicks = 0;
        this.SpawnMainePsychoScene(player, castSys);
      } else if inRange {
        this.m_maineSettleStallTicks += 1;
        if this.m_maineSettleStallTicks % 10 == 1 {
          let gSnap: Bool = IsDefined(castSys) && castSys.IsGroundSnapActive();
          let rayP: Bool = IsDefined(player) && this.HasStaticTerrainHitAt(vPos.X, vPos.Y, vPos.Z + 15.0, vPos.Z - 35.0);
          let rayA: Bool = this.HasStaticTerrainHitAt(anchor.X, anchor.Y, anchor.Z + 25.0, anchor.Z - 45.0);
          FTLog(s"[Edgerunners2076] TickMainePsychoEncounter: waiting to settle (dist2D=\(dist2D), groundSnap=\(gSnap), rayPlayer=\(rayP), rayAnchor=\(rayA), settleTicks=\(this.m_maineStreamSettleTicks)).");
        }
      } else {
        this.m_maineSettleStallTicks = 0;
      }
      return true;
    }

    if dist2D > EdgerunnersConfig.MainePsychoDespawnRadius() {
      if qs.GetFact(EdgerunnersFacts.MainePsychoDone()) == 0 {
        this.AbandonMaineCyberpsycho(qs, stateSys);
      } else {
        this.DespawnMainePsychoActors();
      }
      return false;
    }

    if this.m_maineCorpseBatchIndex < 4 {
      this.SpawnNextMaineCorpseBatch(anchor);
    }

    if IsDefined(castSys) && qs.GetFact(EdgerunnersFacts.MainePsychoDone()) == 0 {
      let maine: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Maine);
      if IsDefined(maine) {
        if !this.m_maineDorioShardDropped || !this.m_maineFaultShardDropped {
          this.TryDropPendingMaineShards(maine, player);
        }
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
          let giMaine: GameInstance = this.GetGameInstance();
          let nowMaine: Float = EngineTime.ToFloat(GameInstance.GetSimTime(giMaine));
          let fbMaine: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(giMaine);
          if IsDefined(fbMaine) {
            if !this.m_maineArrivalVoPlayed && dist2D <= 35.0 {
              this.m_maineArrivalVoPlayed = true;
              this.m_maineArrivalVoTime = nowMaine;
              fbMaine.PlayWave2VoiceLine("Maine", n"Edgerunners2076_VO_maine_001", "Dorio?! Where the hell are you—stay back, kid, don't look at me!", "er2076_041", 4.4);
            } else if !this.m_maineSurgeVoPlayed && this.m_maineArrivalVoPlayed && (nowMaine - this.m_maineArrivalVoTime) >= 4.8 {
              let spsMaine: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(giMaine);
              if IsDefined(spsMaine) {
                let maineHp: Float = spsMaine.GetStatPoolValue(Cast<StatsObjectID>(maine.GetEntityID()), gamedataStatPoolType.Health, true);
                if maineHp <= 60.0 {
                  this.m_maineSurgeVoPlayed = true;
                  fbMaine.PlayWave2VoiceLine("Maine", n"Edgerunners2076_VO_maine_002", "Too much chrome... can't stop running—GET OUT OF MY WAY!", "er2076_042", 3.5);
                }
              }
            }
          }
        }
      }
    }
    return true;
  }

  // ---------------------------------------------------------------------------
  // 9B. Pre-Afterlife Japantown Lucy Fake Cyberpsycho Sighting (Stage 1)
  // ---------------------------------------------------------------------------

  private const func IsLucyApartmentEligible() -> Bool {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGameInstance());
    if !IsDefined(qs) {
      return false;
    }
    if qs.GetFact(EdgerunnersFacts.SmasherAttempted()) != 0
      || qs.GetFact(EdgerunnersFacts.QuestFailed()) != 0
      || qs.GetFact(EdgerunnersFacts.LucyPsychoDone()) != 0
      || qs.GetFact(EdgerunnersFacts.LucyDead()) != 0 {
      return false;
    }
    if this.m_spikedBdKnockoutActive || this.m_badlandsWave != 0 || this.m_corpoPlazaActive {
      return false;
    }
    return true;
  }

  // Native Cyberpsycho Sighting POI pin (HuntForPsychoVariant, NO EdgerunnersWorldPinData).
  private func RegisterLucyApartmentMappin() -> Void {
    this.UnregisterLucyApartmentMappin();
    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(this.GetGameInstance());
    if !IsDefined(ms) {
      return;
    }
    let data: MappinData;
    data.mappinType = t"Mappins.StaticPointOfInterestMappinDefinition";
    data.variant = gamedataMappinVariant.HuntForPsychoVariant;
    data.active = true;
    data.visibleThroughWalls = false;
    this.m_lucyApartmentMappinID = ms.RegisterMappin(data, EdgerunnersConfig.LucyApartmentAnchorPosition());
    this.m_hasLucyApartmentMappin = true;
    this.DebugLog("Registered Japantown Lucy fake Cyberpsycho native HuntForPsychoVariant map pin.");
  }

  private func UnregisterLucyApartmentMappin() -> Void {
    if this.m_hasLucyApartmentMappin {
      let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(this.GetGameInstance());
      if IsDefined(ms) {
        ms.UnregisterMappin(this.m_lucyApartmentMappinID);
      }
      this.m_hasLucyApartmentMappin = false;
    }
  }

  public func CleanupLucyApartmentEncounter() -> Void {
    this.UnregisterLucyApartmentMappin();
    this.DespawnLucyApartmentActors();
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    if IsDefined(jm) && (!IsDefined(qs) || qs.GetFact(EdgerunnersFacts.LucyPsychoDone()) == 0) {
      this.ResetJournalEntryInactive(jm, "contacts/regina_jones/edgerunners_lucy_japantown/ch_regina_lucy_reply/reply_regina_lucy_not_psycho", "gameJournalPhoneChoiceEntry");
      this.ResetJournalEntryInactive(jm, "contacts/regina_jones/edgerunners_lucy_japantown/ch_regina_lucy_reply", "gameJournalPhoneChoiceGroup");
    }
  }

  private func DespawnLucyApartmentActors() -> Void {
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(this.GetGameInstance());
    if IsDefined(castSys) && this.m_lucyApartmentSpawned {
      castSys.DespawnCastRole(EdgerunnersCastRole.Lucy);
    }
    this.DespawnLucyApartmentCorpses();
    this.DespawnLucyApartmentNetWatch();
    this.m_lucyApartmentSpawned = false;
    this.m_lucyApartmentCombatPresetSet = false;
    this.m_lucyApartmentHitByPlayer = false;
    this.m_lucyApartmentHostile = false;
    this.m_lucyApartmentWalkingAway = false;
    this.m_lucyApartmentHangAroundElapsed = 0.0;
    this.m_lucyApartmentMissingTicks = 0;
    this.m_lucyApartmentCombatRefreshTicks = 0;
    this.m_lucyApartmentHostileRefreshTicks = 0;
    this.m_lucyApartmentNextHackNetWatchTime = 0.0;
    this.m_lucyStreamSettleTicks = 0;
    this.m_lucySettleStallTicks = 0;
  }

  private func DespawnLucyApartmentCorpses() -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(this.GetGameInstance());
    let i: Int32 = 0;
    while i < ArraySize(this.m_pendingLucyCorpseRequests) {
      if IsDefined(pss) && IsDefined(this.m_pendingLucyCorpseRequests[i]) {
        pss.CancelSpawnRequest(this.m_pendingLucyCorpseRequests[i].requestID);
      }
      i += 1;
    }
    ArrayClear(this.m_pendingLucyCorpseRequests);

    let j: Int32 = 0;
    while j < ArraySize(this.m_lucyCorpses) {
      if IsDefined(pss) && EntityID.IsDefined(this.m_lucyCorpses[j]) {
        pss.RequestDespawn(this.m_lucyCorpses[j]);
      }
      j += 1;
    }
    ArrayClear(this.m_lucyCorpses);
  }

  private func DespawnLucyApartmentNetWatch() -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(this.GetGameInstance());
    let i: Int32 = 0;
    while i < ArraySize(this.m_pendingLucyNetWatchRequests) {
      if IsDefined(pss) && IsDefined(this.m_pendingLucyNetWatchRequests[i]) {
        pss.CancelSpawnRequest(this.m_pendingLucyNetWatchRequests[i].requestID);
      }
      i += 1;
    }
    ArrayClear(this.m_pendingLucyNetWatchRequests);

    let j: Int32 = 0;
    while j < ArraySize(this.m_lucyNetWatch) {
      if IsDefined(pss) && IsDefined(this.m_lucyNetWatch[j]) && EntityID.IsDefined(this.m_lucyNetWatch[j].entityID) {
        pss.RequestDespawn(this.m_lucyNetWatch[j].entityID);
      }
      j += 1;
    }
    ArrayClear(this.m_lucyNetWatch);
  }

  private func SpawnLucyApartmentCorpseAt(recordID: TweakDBID, x: Float, y: Float, approxZ: Float, faceTarget: Vector4) -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(this.GetGameInstance());
    let resolvedRec: TweakDBID = IsDefined(TweakDBInterface.GetCharacterRecord(recordID))
      ? recordID
      : t"Character.arasaka_netrunner_netrunner2_yukimura_ma_rare";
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
      ArrayPush(this.m_pendingLucyCorpseRequests, pending);
    }
  }

  private func SpawnLucyApartmentNetWatchAt(recordID: TweakDBID, fallbackRecordID: TweakDBID, x: Float, y: Float, approxZ: Float, faceTarget: Vector4) -> Void {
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
      ArrayPush(this.m_pendingLucyNetWatchRequests, pending);
    }
  }

  private const func FindPendingLucyCorpseIndex(requestID: Uint32) -> Int32 {
    let i: Int32 = 0;
    while i < ArraySize(this.m_pendingLucyCorpseRequests) {
      if IsDefined(this.m_pendingLucyCorpseRequests[i]) && this.m_pendingLucyCorpseRequests[i].requestID == requestID {
        return i;
      }
      i += 1;
    }
    return -1;
  }

  private const func FindPendingLucyNetWatchIndex(requestID: Uint32) -> Int32 {
    let i: Int32 = 0;
    while i < ArraySize(this.m_pendingLucyNetWatchRequests) {
      if IsDefined(this.m_pendingLucyNetWatchRequests[i]) && this.m_pendingLucyNetWatchRequests[i].requestID == requestID {
        return i;
      }
      i += 1;
    }
    return -1;
  }

  private func TryHandleLucyCorpseSpawnFinished(requestResult: SpawnRequestResult) -> Bool {
    let idx: Int32 = this.FindPendingLucyCorpseIndex(requestResult.requestID);
    if idx < 0 {
      return false;
    }
    let pending: ref<EdgerunnersPendingWaveSpawn> = this.m_pendingLucyCorpseRequests[idx];
    ArrayErase(this.m_pendingLucyCorpseRequests, idx);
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
        ArrayPush(this.m_lucyCorpses, npc.GetEntityID());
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

  private func TryHandleLucyNetWatchSpawnFinished(requestResult: SpawnRequestResult) -> Bool {
    let idx: Int32 = this.FindPendingLucyNetWatchIndex(requestResult.requestID);
    if idx < 0 {
      return false;
    }
    let pending: ref<EdgerunnersPendingWaveSpawn> = this.m_pendingLucyNetWatchRequests[idx];
    ArrayErase(this.m_pendingLucyNetWatchRequests, idx);
    if !requestResult.success {
      return true;
    }
    let gi: GameInstance = this.GetGameInstance();
    let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(gi);
    let ss: ref<StatsSystem> = GameInstance.GetStatsSystem(gi);
    let sps: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(gi);
    let player: ref<GameObject> = this.GetLocalPlayer();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let lucy: ref<NPCPuppet> = IsDefined(castSys) ? castSys.GetLivePuppetForRole(EdgerunnersCastRole.Lucy) : null;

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
          ss.ForceModifier(statsID, RPGManager.CreateStatModifier(gamedataStatType.Health, gameStatModifierType.Additive, EdgerunnersConfig.LucyApartmentNetWatchHealth()));
          ss.ForceModifier(statsID, RPGManager.CreateStatModifier(gamedataStatType.Armor, gameStatModifierType.Additive, EdgerunnersConfig.LucyApartmentNetWatchArmor()));
          ss.ForceModifier(statsID, RPGManager.CreateStatModifier(gamedataStatType.HasSubdermalArmor, gameStatModifierType.Additive, 0.0));
        }
        if IsDefined(sps) {
          sps.RequestSettingStatPoolValue(statsID, gamedataStatPoolType.Health, 100.0, null, true, true);
        }

        let agent: ref<AttitudeAgent> = npc.GetAttitudeAgent();
        if IsDefined(agent) {
          agent.SetAttitudeGroup(n"er2076_lucy_nw");
          if IsDefined(player) && IsDefined(player.GetAttitudeAgent()) {
            agent.SetAttitudeTowards(player.GetAttitudeAgent(), EAIAttitude.AIA_Neutral);
          }
        }

        let rec: ref<EdgerunnersWaveEnemy> = new EdgerunnersWaveEnemy();
        rec.entityID = npc.GetEntityID();
        rec.puppet = npc;
        ArrayPush(this.m_lucyNetWatch, rec);

        if IsDefined(lucy) && !lucy.IsDead() {
          this.PairLucyAndNetWatchCombat(lucy, npc, player);
        }
      }
      i += 1;
    }
    return true;
  }

  private func PairLucyAndNetWatchCombat(lucy: ref<NPCPuppet>, netwatch: ref<NPCPuppet>, player: ref<GameObject>) -> Void {
    if !IsDefined(lucy) || lucy.IsDead() || !IsDefined(netwatch) || netwatch.IsDead() {
      return;
    }
    let lucyAgent: ref<AttitudeAgent> = lucy.GetAttitudeAgent();
    let nwAgent: ref<AttitudeAgent> = netwatch.GetAttitudeAgent();
    let playerAgent: ref<AttitudeAgent> = IsDefined(player) ? player.GetAttitudeAgent() : null;
    if IsDefined(lucyAgent) && IsDefined(nwAgent) {
      lucyAgent.SetAttitudeTowards(nwAgent, EAIAttitude.AIA_Hostile);
      nwAgent.SetAttitudeTowards(lucyAgent, EAIAttitude.AIA_Hostile);
      if IsDefined(playerAgent) {
        if !this.m_lucyApartmentHostile {
          lucyAgent.SetAttitudeTowards(playerAgent, EAIAttitude.AIA_Neutral);
        }
        nwAgent.SetAttitudeTowards(playerAgent, EAIAttitude.AIA_Neutral);
      }
    }
    if !this.m_lucyApartmentCombatPresetSet {
      let lucyRmc: ref<ReactionManagerComponent> = lucy.GetStimReactionComponent();
      if IsDefined(lucyRmc) {
        lucyRmc.EdgerunnersForceAggressivePreset();
      }
      SenseComponent.RequestMainPresetChange(lucy, "Combat");
      this.m_lucyApartmentCombatPresetSet = true;
    }
    let nwRmc: ref<ReactionManagerComponent> = netwatch.GetStimReactionComponent();
    if IsDefined(nwRmc) {
      nwRmc.EdgerunnersForceAggressivePreset();
    }
    SenseComponent.RequestMainPresetChange(netwatch, "Combat");

    let lucyTtc: ref<TargetTrackerComponent> = lucy.GetTargetTrackerComponent();
    if IsDefined(lucyTtc) {
      lucyTtc.AddThreat(netwatch, true, netwatch.GetWorldPosition(), 1.0, 120.0, true);
    }
    let nwTtc: ref<TargetTrackerComponent> = netwatch.GetTargetTrackerComponent();
    if IsDefined(nwTtc) {
      nwTtc.AddThreat(lucy, true, lucy.GetWorldPosition(), 1.0, 120.0, true);
    }
    NPCPuppet.ChangeHighLevelState(lucy, gamedataNPCHighLevelState.Combat);
    NPCPuppet.ChangeHighLevelState(netwatch, gamedataNPCHighLevelState.Combat);
    AIActionHelper.TryStartCombatWithTarget(lucy, netwatch);
    AIActionHelper.TryStartCombatWithTarget(netwatch, lucy);
  }

  private const func CountAliveLucyApartmentNetWatch() -> Int32 {
    let alive: Int32 = 0;
    let i: Int32 = 0;
    while i < ArraySize(this.m_lucyNetWatch) {
      let rec: ref<EdgerunnersWaveEnemy> = this.m_lucyNetWatch[i];
      if IsDefined(rec) && IsDefined(rec.puppet) && !rec.puppet.IsDead() && !ScriptedPuppet.IsDefeated(rec.puppet) {
        alive += 1;
      }
      i += 1;
    }
    return alive;
  }

  private func SpawnLucyApartmentScene(castSys: ref<EdgerunnersCastSystem>) -> Void {
    let anchor: Vector4 = EdgerunnersConfig.LucyApartmentAnchorPosition();

    this.m_lucyApartmentSpawned = true;
    this.m_lucyApartmentCombatPresetSet = false;
    this.m_lucyApartmentHitByPlayer = false;
    this.m_lucyApartmentHostile = false;
    this.m_lucyApartmentWalkingAway = false;
    this.m_lucyApartmentHangAroundElapsed = 0.0;
    this.m_lucyApartmentMissingTicks = 0;
    this.m_lucyApartmentCombatRefreshTicks = 0;
    this.m_lucyApartmentHostileRefreshTicks = 0;
    this.m_lucyApartmentNextHackNetWatchTime = 0.0;

    let lucyPos: Vector4 = this.MakeGroundPos(anchor.X - 1.5, anchor.Y + 1.0, anchor.Z);
    let fightFocus: Vector4 = this.MakeGroundPos(anchor.X + 2.8, anchor.Y + 0.2, anchor.Z);
    castSys.SpawnIsolatedNeutralCastMemberAt(EdgerunnersCastRole.Lucy, lucyPos, fightFocus);

    // 2 dead Arasaka netrunners beside Lucy.
    this.SpawnLucyApartmentCorpseAt(
      t"Character.arasaka_netrunner_netrunner2_yukimura_ma_rare",
      anchor.X - 2.8,
      anchor.Y + 2.2,
      anchor.Z,
      anchor
    );
    this.SpawnLucyApartmentCorpseAt(
      t"Character.arasaka_netrunner_netrunner2_yukimura_wa_rare",
      anchor.X - 2.4,
      anchor.Y - 0.4,
      anchor.Z,
      anchor
    );

    // 2 weak NetWatch agents (120 HP / 0 armor) cornering Lucy.
    this.SpawnLucyApartmentNetWatchAt(
      t"Character.Edgerunners2076_LucyNetWatch_Handgun",
      t"Character.mws_se5_06_netwatch_handgun_ma",
      anchor.X + 2.8,
      anchor.Y + 1.8,
      anchor.Z,
      lucyPos
    );
    this.SpawnLucyApartmentNetWatchAt(
      t"Character.Edgerunners2076_LucyNetWatch_Rifle",
      t"Character.mws_se5_06_netwatch_rifle_ma",
      anchor.X + 3.0,
      anchor.Y - 1.4,
      anchor.Z,
      lucyPos
    );

    this.DebugLog("Spawned Japantown Lucy fake Cyberpsycho scene (Lucy, 2 dead Arasaka netrunners, 2 weak NetWatch agents).");
  }

  private func TriggerLucyApartmentConfrontation(
    lucy: ref<NPCPuppet>,
    vPos: Vector4,
    stateSys: ref<EdgerunnersStateSystem>,
    fb: ref<EdgerunnersFeedbackSystem>,
    opt keepFacingCombat: Bool
  ) -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(gi);
    if !keepFacingCombat && IsDefined(lucy) && IsDefined(tp) {
      let lucyPos: Vector4 = lucy.GetWorldPosition();
      let faceDir: Vector4;
      faceDir.X = vPos.X - lucyPos.X;
      faceDir.Y = vPos.Y - lucyPos.Y;
      faceDir.Z = 0.0;
      faceDir.W = 0.0;
      let faceRot: EulerAngles = Vector4.ToRotation(Vector4.Normalize2D(faceDir));
      faceRot.Pitch = 0.0;
      faceRot.Roll = 0.0;
      tp.Teleport(lucy, lucyPos, faceRot);
      NPCPuppet.ChangeHighLevelState(lucy, gamedataNPCHighLevelState.Alerted);
    }

    stateSys.RecordLucyPsychoFailed();
    this.UnregisterLucyApartmentMappin();

    if IsDefined(fb) {
      fb.PlayVoiceLine("Lucy", n"Edgerunners2076_VO_lucy_001", "Stay back. This has nothing to do with you.", n"mus_e3_asian_market_01", 4.0);
      fb.ShowWarningBanner("CYBERPSYCHO SIGHTING: FAILED — False Alarm", 5.5, SimpleMessageType.Negative, true);
    }

    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    if IsDefined(jm) {
      jm.ChangeEntryState("contacts/regina_jones", "gameJournalContact", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
      jm.ChangeEntryState("contacts/regina_jones/edgerunners_lucy_japantown", "gameJournalPhoneConversation", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
      jm.ChangeEntryState("contacts/regina_jones/edgerunners_lucy_japantown/ch_regina_lucy_reply", "gameJournalPhoneChoiceGroup", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
      jm.ChangeEntryState("contacts/regina_jones/edgerunners_lucy_japantown/ch_regina_lucy_reply/reply_regina_lucy_not_psycho", "gameJournalPhoneChoiceEntry", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
      jm.ChangeEntryState("contacts/regina_jones/edgerunners_lucy_japantown/msg_regina_lucy_checkin", "gameJournalPhoneMessage", gameJournalEntryState.Active, JournalNotifyOption.Notify);
    }
    this.RefreshWorldProgressionWatches();
    FTLog("[Edgerunners2076] TriggerLucyApartmentConfrontation: fake sighting failed + Regina reply SMS armed + world watches refreshed.");
  }

  public const func IsLucyApartmentActive() -> Bool {
    return this.m_lucyApartmentSpawned && !this.m_constructionSiteSpawned && this.m_revengeState == 0;
  }

  public func DevSetForceLucyHoodie(enabled: Bool) -> Void {
    this.m_devForceLucyHoodie = enabled;
  }

  public const func IsLucyHoodieEncounterActive() -> Bool {
    if this.m_devForceLucyHoodie {
      return true;
    }
    return (this.IsLucyApartmentActive() || this.m_constructionSiteSpawned)
      && !this.m_corpoPlazaActive
      && !this.m_reunionSpawned
      && this.m_getawaySuvState == 0
      && this.m_revengeState == 0;
  }

  private func DispatchFakePsychoWalkToSunsetMotel(npc: ref<NPCPuppet>) -> Bool {
    if !IsDefined(npc) || !npc.IsAttached() || npc.IsDead() || ScriptedPuppet.IsDefeated(npc) {
      return false;
    }
    NPCPuppet.ChangeHighLevelState(npc, gamedataNPCHighLevelState.Relaxed);
    let moveCmd: ref<AIMoveToCommand> = new AIMoveToCommand();
    let spec: AIPositionSpec;
    let worldPos: WorldPosition;
    WorldPosition.SetVector4(worldPos, EdgerunnersConfig.BadlandsContainerPosition());
    AIPositionSpec.SetWorldPosition(spec, worldPos);
    moveCmd.movementTarget = spec;
    moveCmd.movementType = moveMovementType.Run;
    moveCmd.ignoreNavigation = false;
    moveCmd.useStart = true;
    moveCmd.useStop = true;
    moveCmd.desiredDistanceFromTarget = 1.5;
    moveCmd.finishWhenDestinationReached = true;
    moveCmd.ignoreInCombat = true;
    moveCmd.removeAfterCombat = false;
    AIComponent.SendCommand(npc, moveCmd);
    return true;
  }

  private func EscalateLucyApartmentHostile(lucy: ref<NPCPuppet>, player: ref<GameObject>, vPos: Vector4, now: Float) -> Void {
    if this.m_lucyApartmentHostile || !IsDefined(lucy) || lucy.IsDead() || !IsDefined(player) {
      return;
    }
    this.m_lucyApartmentHostile = true;
    this.m_lucyApartmentWalkingAway = false;
    this.m_lucyApartmentHangAroundElapsed = 0.0;
    let lucyAgent: ref<AttitudeAgent> = lucy.GetAttitudeAgent();
    let playerAgent: ref<AttitudeAgent> = player.GetAttitudeAgent();
    if IsDefined(lucyAgent) && IsDefined(playerAgent) {
      lucyAgent.SetAttitudeTowards(playerAgent, EAIAttitude.AIA_Hostile);
    }
    let rmc: ref<ReactionManagerComponent> = lucy.GetStimReactionComponent();
    if IsDefined(rmc) {
      rmc.EdgerunnersForceAggressivePreset();
    }
    SenseComponent.RequestMainPresetChange(lucy, "Combat");
    let ttc: ref<TargetTrackerComponent> = lucy.GetTargetTrackerComponent();
    if IsDefined(ttc) {
      ttc.AddThreat(player, true, vPos, 1.0, 10.0, false);
    }
    TargetTrackingExtension.SetThreatPersistence(lucy, player, false, 1u);
    this.m_lucyApartmentHostileRefreshTicks = 0;
    NPCPuppet.ChangeHighLevelState(lucy, gamedataNPCHighLevelState.Combat);
    AIActionHelper.TryStartCombatWithTarget(lucy, player);
    this.TryUploadLucyQuickhack(lucy, player, now);
    FTLog("[Edgerunners2076] EscalateLucyApartmentHostile: V closed within 10m or attacked -> Lucy immediately turned hostile + started quickhacks (leashed).");
  }

  private func DeescalateLucyApartment(lucy: ref<NPCPuppet>, player: ref<GameObject>, aliveNetWatch: Int32) -> Void {
    if !IsDefined(lucy) || lucy.IsDead() {
      return;
    }
    if IsDefined(player) {
      TargetTrackingExtension.SetThreatPersistence(lucy, player, false, 1u);
      let ttc: ref<TargetTrackerComponent> = lucy.GetTargetTrackerComponent();
      if IsDefined(ttc) {
        ttc.RemoveThreat(ttc.MapThreat(player));
      }
      let lucyAgent: ref<AttitudeAgent> = lucy.GetAttitudeAgent();
      let playerAgent: ref<AttitudeAgent> = player.GetAttitudeAgent();
      if IsDefined(lucyAgent) && IsDefined(playerAgent) {
        lucyAgent.SetAttitudeTowards(playerAgent, EAIAttitude.AIA_Neutral);
      }
    }
    NPCPuppet.ChangeHighLevelState(
      lucy,
      aliveNetWatch > 0 ? gamedataNPCHighLevelState.Combat : gamedataNPCHighLevelState.Alerted
    );
    this.m_lucyApartmentHostile = false;
    this.m_lucyApartmentWalkingAway = false;
    this.m_lucyApartmentHangAroundElapsed = 0.0;
    this.m_lucyApartmentMissingTicks = 0;
    this.m_lucyApartmentHitByPlayer = false;
    this.m_lucyApartmentHostileRefreshTicks = 0;
    FTLog("[Edgerunners2076] DeescalateLucyApartment: V left leash range -> Lucy de-aggroed and will not chase.");
  }

  public func OnLucyApartmentDamagedByPlayer(npc: ref<NPCPuppet>) -> Void {
    if !this.IsLucyApartmentActive() || !IsDefined(npc) {
      return;
    }
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(this.GetGameInstance());
    if !IsDefined(castSys) {
      return;
    }
    let liveLucy: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Lucy);
    if IsDefined(liveLucy) && liveLucy.GetEntityID() == npc.GetEntityID() {
      this.m_lucyApartmentHitByPlayer = true;
    }
  }

  public func OnLucyApartmentKilled(npc: ref<NPCPuppet>, killedByPlayer: Bool) -> Void {
    if !this.IsLucyApartmentActive() {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if !IsDefined(qs) || !IsDefined(stateSys) {
      return;
    }
    if qs.GetFact(EdgerunnersFacts.LucyPsychoDone()) == 1 {
      return;
    }

    stateSys.RecordLucyDeath();
    this.UnregisterLucyApartmentMappin();

    // Explicitly deactivate the false-alarm reply BEFORE latching LucyPsychoFailed & LucyPsychoDone.
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    if IsDefined(jm) {
      this.ResetJournalEntryInactive(jm, "contacts/regina_jones/edgerunners_lucy_japantown/ch_regina_lucy_reply/reply_regina_lucy_not_psycho", "gameJournalPhoneChoiceEntry");
      this.ResetJournalEntryInactive(jm, "contacts/regina_jones/edgerunners_lucy_japantown/ch_regina_lucy_reply", "gameJournalPhoneChoiceGroup");
    }

    if qs.GetFact(EdgerunnersFacts.LucyPsychoFailed()) == 0 {
      stateSys.RecordLucyPsychoFailed();
    }
    stateSys.RecordLucyPsychoDone();

    if killedByPlayer || this.m_lucyApartmentHitByPlayer {
      let player: ref<GameObject> = this.GetLocalPlayer();
      let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(gi);
      if IsDefined(player) && IsDefined(ts) {
        ts.GiveItem(player, MarketSystem.Money(), EdgerunnersConfig.LucyApartmentKilledRewardEddies());
      }
      this.SendNativePhoneSms(
        "contacts/regina_jones",
        "contacts/regina_jones/edgerunners_lucy_japantown",
        "contacts/regina_jones/edgerunners_lucy_japantown/msg_regina_lucy_killed"
      );
      FTLog("[Edgerunners2076] OnLucyApartmentKilled: player killed Lucy -> paid 2000eb, sent Regina killed SMS, NO car chase triggered.");
    }

    this.RefreshWorldProgressionWatches();
    this.EnsureMonitorRunning();
  }

  public func OnReginaLucySmsReplySelected() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if !IsDefined(qs) || !IsDefined(stateSys) {
      return;
    }
    if qs.GetFact(EdgerunnersFacts.LucyPsychoDone()) == 1 {
      return;
    }
    stateSys.RecordLucyPsychoDone();
    this.SendNativePhoneSms(
      "contacts/regina_jones",
      "contacts/regina_jones/edgerunners_lucy_japantown",
      "contacts/regina_jones/edgerunners_lucy_japantown/msg_regina_lucy_closed"
    );
    this.RefreshWorldProgressionWatches();
    FTLog("[Edgerunners2076] OnReginaLucySmsReplySelected: Regina Lucy false-alarm reply selected -> LucyPsychoDone=1.");
  }

  private func TickLucyApartmentEncounter(
    vPos: Vector4,
    player: ref<GameObject>,
    qs: ref<QuestsSystem>,
    stateSys: ref<EdgerunnersStateSystem>,
    castSys: ref<EdgerunnersCastSystem>,
    fb: ref<EdgerunnersFeedbackSystem>
  ) -> Bool {
    let eligible: Bool = this.IsLucyApartmentEligible();
    let anchor: Vector4 = EdgerunnersConfig.LucyApartmentAnchorPosition();
    let dist2D: Float = Vector4.Distance2D(vPos, anchor);

    if !eligible {
      this.m_lucyStreamSettleTicks = 0;
      this.m_lucySettleStallTicks = 0;
      if dist2D <= EdgerunnersConfig.LucyApartmentSpawnRadius() && !this.m_lucySkipDiagLogged {
        this.m_lucySkipDiagLogged = true;
        FTLog(s"[Edgerunners2076] TickLucyApartmentEncounter: near anchor (dist2D=\(dist2D)m) but ineligible (honeypot=\(qs.GetFact(EdgerunnersFacts.HoneypotExposed())), kiwiFail=\(qs.GetFact(EdgerunnersFacts.KiwiBreachFailed())), done=\(qs.GetFact(EdgerunnersFacts.LucyPsychoDone())), failed=\(qs.GetFact(EdgerunnersFacts.LucyPsychoFailed())), lucyDead=\(qs.GetFact(EdgerunnersFacts.LucyDead()))).");
      }
      if this.m_hasLucyApartmentMappin {
        this.UnregisterLucyApartmentMappin();
      }
      if this.m_lucyApartmentSpawned {
        if qs.GetFact(EdgerunnersFacts.LucyPsychoFailed()) == 1 || qs.GetFact(EdgerunnersFacts.LucyDead()) == 1 {
          let lucyPost: ref<NPCPuppet> = IsDefined(castSys) ? castSys.GetLivePuppetForRole(EdgerunnersCastRole.Lucy) : null;
          let aliveNwPost: Int32 = this.CountAliveLucyApartmentNetWatch();
          if this.m_lucyApartmentHostile || aliveNwPost > 0 {
            this.m_lucyApartmentHangAroundElapsed = 0.0;
          } else if !this.m_lucyApartmentWalkingAway
            && IsDefined(lucyPost) && lucyPost.IsAttached() && !lucyPost.IsDead() && !ScriptedPuppet.IsDefeated(lucyPost) {
            this.m_lucyApartmentHangAroundElapsed += 0.5;
            if this.m_lucyApartmentHangAroundElapsed >= EdgerunnersConfig.FakePsychoHangAroundSeconds() {
              this.m_lucyApartmentWalkingAway = this.DispatchFakePsychoWalkToSunsetMotel(lucyPost);
            }
          }
          if this.m_lucyApartmentWalkingAway && IsDefined(lucyPost) && !lucyPost.IsDead() {
            if Vector4.Distance2D(vPos, lucyPost.GetWorldPosition()) > EdgerunnersConfig.FakePsychoWalkAwayDespawnRadius() {
              this.DespawnLucyApartmentActors();
              return false;
            }
            return true;
          }
          if dist2D > EdgerunnersConfig.LucyApartmentDespawnRadius() {
            this.m_lucyApartmentRespawnAttempts = 0;
            this.DespawnLucyApartmentActors();
            return false;
          }
          return true;
        }
        this.CleanupLucyApartmentEncounter();
      }
      return false;
    }

    let failed: Bool = qs.GetFact(EdgerunnersFacts.LucyPsychoFailed()) == 1;
    if !failed {
      this.m_lucySkipDiagLogged = false;
      if !this.m_hasLucyApartmentMappin {
        this.RegisterLucyApartmentMappin();
      }
      if qs.GetFact(EdgerunnersFacts.LucyPsychoBriefSent()) == 0 && this.m_reginaOpeningSmsCooldownTicks <= 0 {
        if this.SendNativePhoneSms(
          "contacts/regina_jones",
          "contacts/regina_jones/edgerunners_lucy_japantown",
          "contacts/regina_jones/edgerunners_lucy_japantown/msg_regina_lucy_pin"
        ) {
          stateSys.RecordLucyPsychoBriefSent();
          this.m_reginaOpeningSmsCooldownTicks = 2;
          FTLog("[Edgerunners2076] TickLucyApartmentEncounter: sent Regina Lucy briefing SMS (msg_regina_lucy_pin); set shared SMS stagger cooldown=2.");
        }
      }
      if !this.m_lucyApartmentSpawned {
        let inRange: Bool = dist2D <= EdgerunnersConfig.LucyApartmentSpawnRadius();
        this.m_lucyStreamSettleTicks = this.AdvanceOutdoorStreamSettleTicks(
          player,
          castSys,
          anchor,
          inRange,
          this.m_lucyStreamSettleTicks
        );
        if this.m_lucyStreamSettleTicks >= 2 && IsDefined(castSys) {
          FTLog(s"[Edgerunners2076] TickLucyApartmentEncounter: terrain settle cleared (dist2D=\(dist2D), stallTicks=\(this.m_lucySettleStallTicks)); spawning Lucy scene.");
          this.m_lucyStreamSettleTicks = 0;
          this.m_lucySettleStallTicks = 0;
          this.SpawnLucyApartmentScene(castSys);
        } else if inRange {
          this.m_lucySettleStallTicks += 1;
          if this.m_lucySettleStallTicks % 10 == 1 {
            let gSnap: Bool = IsDefined(castSys) && castSys.IsGroundSnapActive();
            let rayP: Bool = IsDefined(player) && this.HasStaticTerrainHitAt(vPos.X, vPos.Y, vPos.Z + 15.0, vPos.Z - 35.0);
            let rayA: Bool = this.HasStaticTerrainHitAt(anchor.X, anchor.Y, anchor.Z + 25.0, anchor.Z - 45.0);
            FTLog(s"[Edgerunners2076] TickLucyApartmentEncounter: waiting to settle (dist2D=\(dist2D), inRange=\(inRange), groundSnap=\(gSnap), rayPlayer=\(rayP), rayAnchor=\(rayA), settleTicks=\(this.m_lucyStreamSettleTicks)).");
          }
        } else {
          this.m_lucySettleStallTicks = 0;
        }
        return true;
      }
    } else {
      if this.m_hasLucyApartmentMappin {
        this.UnregisterLucyApartmentMappin();
      }
      if !this.m_lucyApartmentSpawned && dist2D <= EdgerunnersConfig.LucyApartmentSpawnRadius() && !this.m_lucySkipDiagLogged {
        this.m_lucySkipDiagLogged = true;
        FTLog(s"[Edgerunners2076] TickLucyApartmentEncounter: near anchor (dist2D=\(dist2D)m) skipping spawn because LucyPsychoFailed=1 (awaiting Regina SMS reply).");
      }
    }

    if !this.m_lucyApartmentSpawned {
      return true;
    }

    let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(this.GetGameInstance()));
    let lucy: ref<NPCPuppet> = IsDefined(castSys) ? castSys.GetLivePuppetForRole(EdgerunnersCastRole.Lucy) : null;
    let aliveNetWatch: Int32 = this.CountAliveLucyApartmentNetWatch();

    if this.m_lucyApartmentWalkingAway && IsDefined(lucy) && !lucy.IsDead() {
      if Vector4.Distance2D(vPos, lucy.GetWorldPosition()) > EdgerunnersConfig.FakePsychoWalkAwayDespawnRadius() {
        this.DespawnLucyApartmentActors();
        return true;
      }
    } else if dist2D > EdgerunnersConfig.LucyApartmentDespawnRadius() {
      this.m_lucyApartmentRespawnAttempts = 0;
      this.DespawnLucyApartmentActors();
      return true;
    }

    if IsDefined(lucy) {
      this.m_lucyApartmentMissingTicks = 0;
    } else if !failed && qs.GetFact(EdgerunnersFacts.LucyDead()) == 0
      && dist2D <= EdgerunnersConfig.LucyApartmentSpawnRadius()
      && IsDefined(castSys) && !castSys.HasPendingSpawnForRole(EdgerunnersCastRole.Lucy) {
      this.m_lucyApartmentMissingTicks += 1;
      if this.m_lucyApartmentMissingTicks >= 6 && this.m_lucyApartmentRespawnAttempts < 3 {
        this.m_lucyApartmentRespawnAttempts += 1;
        FTLog(s"[Edgerunners2076] Self-healing missing Lucy puppet (attempt \(this.m_lucyApartmentRespawnAttempts)/3, dist2D=\(dist2D)m).");
        this.DespawnLucyApartmentActors();
        return true;
      }
    }

    if aliveNetWatch > 0 && IsDefined(lucy) && !lucy.IsDead() {
      this.m_lucyApartmentCombatRefreshTicks += 1;
      if this.m_lucyApartmentCombatRefreshTicks >= 2 {
        this.m_lucyApartmentCombatRefreshTicks = 0;
        let i: Int32 = 0;
        while i < ArraySize(this.m_lucyNetWatch) {
          let rec: ref<EdgerunnersWaveEnemy> = this.m_lucyNetWatch[i];
          if IsDefined(rec) && IsDefined(rec.puppet) && !rec.puppet.IsDead() && !ScriptedPuppet.IsDefeated(rec.puppet) {
            this.PairLucyAndNetWatchCombat(lucy, rec.puppet, player);
            if now >= this.m_lucyApartmentNextHackNetWatchTime {
              let actionRec: wref<ObjectAction_Record> = TweakDBInterface.GetObjectActionRecord(t"AIQuickHack.Edgerunners2076_Lucy_Overload");
              if !IsDefined(actionRec) {
                actionRec = TweakDBInterface.GetObjectActionRecord(t"AIQuickHack.HackOverload");
              }
              if IsDefined(actionRec) {
                let evt: ref<HackTargetEvent> = new HackTargetEvent();
                evt.netrunnerID = lucy.GetEntityID();
                evt.targetID = rec.puppet.GetEntityID();
                evt.objectRecord = actionRec;
                rec.puppet.QueueEvent(evt);
              }
              this.m_lucyApartmentNextHackNetWatchTime = now + 2.0;
            }
          }
          i += 1;
        }
      }
    }

    if IsDefined(lucy) && !lucy.IsDead() {
      let lucyPos: Vector4 = lucy.GetWorldPosition();
      let distToLucy: Float = Vector4.Distance(vPos, lucyPos);
      let distFromAnchor: Float = Vector4.Distance2D(lucyPos, anchor);
      let withinLeash: Bool = distToLucy <= EdgerunnersConfig.LucyApartmentLeashRadius()
        && distFromAnchor <= EdgerunnersConfig.LucyApartmentAnchorLeashRadius();

      if !failed && distToLucy <= EdgerunnersConfig.LucyApartmentSightingEndRadius() {
        this.TriggerLucyApartmentConfrontation(lucy, vPos, stateSys, fb, aliveNetWatch > 0);
        failed = true;
      }

      if this.m_lucyApartmentHostile || aliveNetWatch > 0 {
        this.m_lucyApartmentHangAroundElapsed = 0.0;
      } else if failed && !this.m_lucyApartmentWalkingAway
        && lucy.IsAttached() && !ScriptedPuppet.IsDefeated(lucy) {
        this.m_lucyApartmentHangAroundElapsed += 0.5;
        if this.m_lucyApartmentHangAroundElapsed >= EdgerunnersConfig.FakePsychoHangAroundSeconds() {
          this.m_lucyApartmentWalkingAway = this.DispatchFakePsychoWalkToSunsetMotel(lucy);
        }
      }

      if !this.m_lucyApartmentHostile {
        if (distToLucy <= EdgerunnersConfig.LucyApartmentImmediateAggroRadius() || this.m_lucyApartmentHitByPlayer) && withinLeash {
          this.EscalateLucyApartmentHostile(lucy, player, vPos, now);
        } else {
          let lucyAgent: ref<AttitudeAgent> = lucy.GetAttitudeAgent();
          let playerAgent: ref<AttitudeAgent> = player.GetAttitudeAgent();
          if IsDefined(lucyAgent) && IsDefined(playerAgent)
            && !Equals(lucyAgent.GetAttitudeTowards(playerAgent), EAIAttitude.AIA_Neutral) {
            lucyAgent.SetAttitudeTowards(playerAgent, EAIAttitude.AIA_Neutral);
          }
          let lucyTtc: ref<TargetTrackerComponent> = lucy.GetTargetTrackerComponent();
          if IsDefined(lucyTtc) {
            lucyTtc.RemoveThreat(lucyTtc.MapThreat(player));
          }
        }
      } else {
        if !withinLeash {
          this.DeescalateLucyApartment(lucy, player, aliveNetWatch);
        } else {
          if now >= this.m_lucyNextHackTime {
            this.TryUploadLucyQuickhack(lucy, player, now);
          }
          this.m_lucyApartmentHostileRefreshTicks += 1;
          if this.m_lucyApartmentHostileRefreshTicks >= 4 {
            this.m_lucyApartmentHostileRefreshTicks = 0;
            let hostTtc: ref<TargetTrackerComponent> = lucy.GetTargetTrackerComponent();
            if IsDefined(hostTtc) {
              hostTtc.AddThreat(player, true, vPos, 1.0, 10.0, false);
            }
            TargetTrackingExtension.SetThreatPersistence(lucy, player, false, 1u);
            NPCPuppet.ChangeHighLevelState(lucy, gamedataNPCHighLevelState.Combat);
            AIActionHelper.TryStartCombatWithTarget(lucy, player);
          }
        }
      }
    }
    return true;
  }

  // ---------------------------------------------------------------------------
  // 10. Pre-Afterlife All Foods Rebecca Fake Cyberpsycho Sighting (Stage 2)
  // ---------------------------------------------------------------------------

  private const func IsRebeccaAllFoodsEligible() -> Bool {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGameInstance());
    if !IsDefined(qs) {
      return false;
    }
    if qs.GetFact(EdgerunnersFacts.SmasherAttempted()) != 0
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
    this.m_allFoodsRebeccaKillHandled = false;
    this.m_rebeccaAllFoodsWalkingAway = false;
    this.m_rebeccaMotelShootActive = false;
    this.m_rebeccaMotelReplyDelayID = GetInvalidDelayID();
    this.m_rebeccaMotelShootDelayID = GetInvalidDelayID();
    this.m_kiwiBalconyTrapPhase = 0;
    this.m_kiwiBalconyTrapDelayID = GetInvalidDelayID();
    this.m_lucyMotelTrapActive = false;
    this.m_lucyMotelReplyDelayID = GetInvalidDelayID();
    this.m_kiwiBalconyLastPity = false;
    this.m_ozobMotelSandwichDropped = false;
    this.m_ozobAptSandwichArmed = false;
    this.m_ozobAptSandwichAttached = false;
    this.m_ozobAptSandwichAttachRetries = 0;
    this.m_ozobAptSandwichDropped = false;
    this.m_lastOzobSandwichDropZ = -99999.0;
    let emptyOzobDropID: EntityID;
    this.m_lastOzobSandwichDropID = emptyOzobDropID;
    this.m_steveStairsSpawned = false;
    this.m_lastSteveWorkspotNodeRef = "";
    this.m_steveStairsSetupRetries = 0;
    this.m_h10BoxingBotNextSpawnSimTime = 0.0;
    let emptyBoxDespawnID: EntityID;
    this.m_h10BoxingBotPendingDespawnID = emptyBoxDespawnID;
    this.m_h10BoxingBotDespawnSimTime = 0.0;
    this.m_rebeccaAllFoodsHangAroundElapsed = 0.0;
    this.m_rebeccaAllFoodsMissingTicks = 0;
    this.m_allFoodsRebeccaAlertElapsed = 0.0;
    this.m_allFoodsCombatRefreshTicks = 0;
    this.m_allFoodsRebeccaRefreshTicks = 0;
    this.m_rebeccaStreamSettleTicks = 0;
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
    this.m_allFoodsRebeccaKillHandled = false;
    this.m_rebeccaAllFoodsWalkingAway = false;
    this.m_rebeccaMotelShootActive = false;
    this.m_rebeccaMotelReplyDelayID = GetInvalidDelayID();
    this.m_rebeccaMotelShootDelayID = GetInvalidDelayID();
    this.m_kiwiBalconyTrapPhase = 0;
    this.m_kiwiBalconyTrapDelayID = GetInvalidDelayID();
    this.m_lucyMotelTrapActive = false;
    this.m_lucyMotelReplyDelayID = GetInvalidDelayID();
    this.m_kiwiBalconyLastPity = false;
    this.m_ozobMotelSandwichDropped = false;
    this.m_ozobAptSandwichArmed = false;
    this.m_ozobAptSandwichAttached = false;
    this.m_ozobAptSandwichAttachRetries = 0;
    this.m_ozobAptSandwichDropped = false;
    this.m_lastOzobSandwichDropZ = -99999.0;
    let emptyOzobDropID: EntityID;
    this.m_lastOzobSandwichDropID = emptyOzobDropID;
    this.m_steveStairsSpawned = false;
    this.m_lastSteveWorkspotNodeRef = "";
    this.m_steveStairsSetupRetries = 0;
    this.m_h10BoxingBotNextSpawnSimTime = 0.0;
    let emptyBoxDespawnID: EntityID;
    this.m_h10BoxingBotPendingDespawnID = emptyBoxDespawnID;
    this.m_h10BoxingBotDespawnSimTime = 0.0;
    this.m_rebeccaAllFoodsHangAroundElapsed = 0.0;
    this.m_rebeccaAllFoodsMissingTicks = 0;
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

    // 12 dead Maelstrom corpses scattered across the 16m x 16m All Foods loading apron (east approach lane kept clear).
    this.SpawnAllFoodsCorpseAt(t"Character.maelstrom_grunt1_ranged1_lexington_ma", anchor.X - 4.2, anchor.Y + 3.0, anchor.Z, anchor);
    this.SpawnAllFoodsCorpseAt(t"Character.maelstrom_grunt1_ranged1_lexington_wa", anchor.X + 1.5, anchor.Y + 4.2, anchor.Z, anchor);
    this.SpawnAllFoodsCorpseAt(t"Character.maelstrom_grunt1_ranged1_copperhead_ma", anchor.X - 3.6, anchor.Y - 4.4, anchor.Z, anchor);
    this.SpawnAllFoodsCorpseAt(t"Character.maelstrom_grunt1_ranged1_copperhead_wa", anchor.X + 2.2, anchor.Y - 4.6, anchor.Z, anchor);
    this.SpawnAllFoodsCorpseAt(t"Character.maelstrom_grunt1_melee1_knife_ma", anchor.X + 6.0, anchor.Y + 0.4, anchor.Z, anchor);
    this.SpawnAllFoodsCorpseAt(t"Character.maelstrom_grunt1_melee1_wrench_ma", anchor.X - 0.5, anchor.Y + 1.8, anchor.Z, anchor);
    this.SpawnAllFoodsCorpseAt(t"Character.maelstrom_grunt1_melee1_wrench_wa", anchor.X - 6.2, anchor.Y + 0.6, anchor.Z, anchor);
    this.SpawnAllFoodsCorpseAt(t"Character.maelstrom_grunt1_ranged1_copperhead_wa", anchor.X - 1.6, anchor.Y + 6.2, anchor.Z, anchor);
    this.SpawnAllFoodsCorpseAt(t"Character.maelstrom_grunt1_ranged1_lexington_ma", anchor.X + 4.8, anchor.Y + 5.8, anchor.Z, anchor);
    this.SpawnAllFoodsCorpseAt(t"Character.maelstrom_grunt1_melee1_knife_ma", anchor.X - 6.0, anchor.Y - 3.2, anchor.Z, anchor);
    this.SpawnAllFoodsCorpseAt(t"Character.maelstrom_grunt1_ranged1_lexington_wa", anchor.X - 0.8, anchor.Y - 6.4, anchor.Z, anchor);
    this.SpawnAllFoodsCorpseAt(t"Character.maelstrom_grunt1_ranged1_copperhead_ma", anchor.X + 4.6, anchor.Y - 6.2, anchor.Z, anchor);

    this.DebugLog("Spawned All Foods Rebecca fake Cyberpsycho scene (Rebecca, 2 live Maelstrom, 12 corpses).");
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
      fb.PlayVoiceLine("Rebecca", n"Edgerunners2076_VO_rebecca_002", "Who the hell are you?! You wanna catch some lead too?!", n"mus_custom_radio_off_the_leash", 5.5);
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
    this.m_rebeccaAllFoodsWalkingAway = false;
    this.m_rebeccaAllFoodsHangAroundElapsed = 0.0;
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
    this.m_rebeccaAllFoodsWalkingAway = false;
    this.m_rebeccaAllFoodsHangAroundElapsed = 0.0;
    this.m_rebeccaAllFoodsMissingTicks = 0;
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
    if this.m_allFoodsRebeccaKillHandled
      || qs.GetFact(EdgerunnersFacts.ReginaLucyWarnStarted()) == 1
      || qs.GetFact(EdgerunnersFacts.ReginaLucyWarnSent()) == 1 {
      return;
    }
    this.m_allFoodsRebeccaKillHandled = true;

    let wasPsychoDone: Bool = qs.GetFact(EdgerunnersFacts.RebeccaPsychoDone()) == 1;
    stateSys.RecordRebeccaDeath();
    this.UnregisterRebeccaAllFoodsMappin();

    if !wasPsychoDone {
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
    }

    let playerCaused: Bool = killedByPlayer
      || this.m_allFoodsRebeccaHitByPlayer
      || this.m_rebeccaAllFoodsWalkingAway
      || this.CountAliveAllFoodsMaelstrom() == 0;
    if playerCaused {
      if !wasPsychoDone {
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
      }
      if qs.GetFact(EdgerunnersFacts.LucyDead()) == 0 {
        stateSys.StartReginaLucyWarningCountdown();
        FTLog(s"[Edgerunners2076] OnAllFoodsRebeccaKilled: player killed Rebecca (wasPsychoDone=\(wasPsychoDone), walkingAway=\(this.m_rebeccaAllFoodsWalkingAway)) -> armed 60s Regina angry-Lucy warning.");
      } else {
        FTLog(s"[Edgerunners2076] OnAllFoodsRebeccaKilled: player killed Rebecca (wasPsychoDone=\(wasPsychoDone), Lucy already dead -> NO warning / NO car chase).");
      }
    }

    this.RefreshWorldProgressionWatches();
    this.EnsureMonitorRunning();
  }

  public func TriggerReginaLucyWarningSmsNow() -> Bool {
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if !IsDefined(qs) || !IsDefined(stateSys)
      || qs.GetFact(EdgerunnersFacts.ReginaLucyWarnSent()) == 1
      || qs.GetFact(EdgerunnersFacts.LucyDead()) == 1 {
      return true;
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
      return true;
    }
    return false;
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
      this.m_rebeccaStreamSettleTicks = 0;
      if this.m_hasRebeccaAllFoodsMappin {
        this.UnregisterRebeccaAllFoodsMappin();
      }
      if this.m_rebeccaAllFoodsSpawned {
        if qs.GetFact(EdgerunnersFacts.RebeccaPsychoFailed()) == 1 || qs.GetFact(EdgerunnersFacts.RebeccaDead()) == 1 {
          let rebPost: ref<NPCPuppet> = IsDefined(castSys) ? castSys.GetLivePuppetForRole(EdgerunnersCastRole.Rebecca) : null;
          let aliveMaelPost: Int32 = this.CountAliveAllFoodsMaelstrom();
          if this.m_allFoodsRebeccaHitByPlayer && !this.m_allFoodsRebeccaHostile
            && IsDefined(rebPost) && rebPost.IsAttached() && !rebPost.IsDead() && !ScriptedPuppet.IsDefeated(rebPost) {
            this.EscalateAllFoodsRebeccaHostile(rebPost, player, vPos);
          }
          if this.m_allFoodsRebeccaHostile || aliveMaelPost > 0 {
            this.m_rebeccaAllFoodsHangAroundElapsed = 0.0;
          } else if !this.m_rebeccaAllFoodsWalkingAway
            && IsDefined(rebPost) && rebPost.IsAttached() && !rebPost.IsDead() && !ScriptedPuppet.IsDefeated(rebPost) {
            this.m_rebeccaAllFoodsHangAroundElapsed += 0.5;
            if this.m_rebeccaAllFoodsHangAroundElapsed >= EdgerunnersConfig.FakePsychoHangAroundSeconds() {
              this.m_rebeccaAllFoodsWalkingAway = this.DispatchFakePsychoWalkToSunsetMotel(rebPost);
              if this.m_rebeccaAllFoodsWalkingAway && !this.m_rebeccaWalkAwayVoPlayed && IsDefined(fb) {
                this.m_rebeccaWalkAwayVoPlayed = true;
                fb.PlayWave2VoiceLine("Rebecca", n"Edgerunners2076_VO_rebecca_004", "Yeah, that's what I thought! Don't follow me, psycho-hunter!", "er2076_039", 5.2);
              }
            }
          }
          if this.m_rebeccaAllFoodsWalkingAway && IsDefined(rebPost) && !rebPost.IsDead() {
            if Vector4.Distance2D(vPos, rebPost.GetWorldPosition()) > EdgerunnersConfig.FakePsychoWalkAwayDespawnRadius() {
              this.DespawnRebeccaAllFoodsActors();
              return false;
            }
            return true;
          }
          if dist2D > EdgerunnersConfig.AllFoodsDespawnRadius() {
            this.m_rebeccaAllFoodsRespawnAttempts = 0;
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
      if qs.GetFact(EdgerunnersFacts.RebeccaPsychoBriefSent()) == 0 && this.m_reginaOpeningSmsCooldownTicks <= 0 {
        if this.SendNativePhoneSms(
          "contacts/regina_jones",
          "contacts/regina_jones/edgerunners_rebecca_allfoods",
          "contacts/regina_jones/edgerunners_rebecca_allfoods/msg_regina_allfoods_pin"
        ) {
          stateSys.RecordRebeccaPsychoBriefSent();
          this.m_reginaOpeningSmsCooldownTicks = 2;
          FTLog("[Edgerunners2076] TickRebeccaAllFoodsEncounter: sent Regina Rebecca briefing SMS (msg_regina_allfoods_pin); set shared SMS stagger cooldown=2.");
        }
      }
      if !this.m_rebeccaAllFoodsSpawned {
        this.m_rebeccaStreamSettleTicks = this.AdvanceOutdoorStreamSettleTicks(
          player,
          castSys,
          anchor,
          dist2D <= EdgerunnersConfig.AllFoodsSpawnRadius(),
          this.m_rebeccaStreamSettleTicks
        );
        if this.m_rebeccaStreamSettleTicks >= 2 && IsDefined(castSys) {
          this.m_rebeccaStreamSettleTicks = 0;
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

    let rebecca: ref<NPCPuppet> = IsDefined(castSys) ? castSys.GetLivePuppetForRole(EdgerunnersCastRole.Rebecca) : null;
    let aliveMaelstrom: Int32 = this.CountAliveAllFoodsMaelstrom();

    if this.m_rebeccaAllFoodsWalkingAway && IsDefined(rebecca) && !rebecca.IsDead() {
      if Vector4.Distance2D(vPos, rebecca.GetWorldPosition()) > EdgerunnersConfig.FakePsychoWalkAwayDespawnRadius() {
        this.DespawnRebeccaAllFoodsActors();
        return true;
      }
    } else if dist2D > EdgerunnersConfig.AllFoodsDespawnRadius() {
      this.m_rebeccaAllFoodsRespawnAttempts = 0;
      this.DespawnRebeccaAllFoodsActors();
      return true;
    }

    if IsDefined(rebecca) {
      this.m_rebeccaAllFoodsMissingTicks = 0;
    } else if !failed && qs.GetFact(EdgerunnersFacts.RebeccaDead()) == 0
      && dist2D <= EdgerunnersConfig.AllFoodsSpawnRadius()
      && IsDefined(castSys) && !castSys.HasPendingSpawnForRole(EdgerunnersCastRole.Rebecca) {
      this.m_rebeccaAllFoodsMissingTicks += 1;
      if this.m_rebeccaAllFoodsMissingTicks >= 6 && this.m_rebeccaAllFoodsRespawnAttempts < 3 {
        this.m_rebeccaAllFoodsRespawnAttempts += 1;
        FTLog(s"[Edgerunners2076] Self-healing missing Rebecca puppet (attempt \(this.m_rebeccaAllFoodsRespawnAttempts)/3, dist2D=\(dist2D)m).");
        this.DespawnRebeccaAllFoodsActors();
        return true;
      }
    }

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
        if this.m_allFoodsRebeccaHitByPlayer && withinLeash {
          this.EscalateAllFoodsRebeccaHostile(rebecca, player, vPos);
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

      if this.m_allFoodsRebeccaHostile || aliveMaelstrom > 0 {
        this.m_rebeccaAllFoodsHangAroundElapsed = 0.0;
      } else if failed && !this.m_rebeccaAllFoodsWalkingAway
        && rebecca.IsAttached() && !ScriptedPuppet.IsDefeated(rebecca) {
        this.m_rebeccaAllFoodsHangAroundElapsed += 0.5;
        if this.m_rebeccaAllFoodsHangAroundElapsed >= EdgerunnersConfig.FakePsychoHangAroundSeconds() {
          this.m_rebeccaAllFoodsWalkingAway = this.DispatchFakePsychoWalkToSunsetMotel(rebecca);
          if this.m_rebeccaAllFoodsWalkingAway && !this.m_rebeccaWalkAwayVoPlayed && IsDefined(fb) {
            this.m_rebeccaWalkAwayVoPlayed = true;
            fb.PlayWave2VoiceLine("Rebecca", n"Edgerunners2076_VO_rebecca_004", "Yeah, that's what I thought! Don't follow me, psycho-hunter!", "er2076_039", 5.2);
          }
        }
      }

      if failed && !this.m_allFoodsRebeccaHostile {
        if distToReb <= EdgerunnersConfig.AllFoodsAggroRadius() {
          if aliveMaelstrom == 0 && !this.m_rebeccaAllFoodsWalkingAway {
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
    if this.m_revengeState == 0 && qs.GetFact(EdgerunnersFacts.LucyDead()) == 1 {
      return false;
    }
    if qs.GetFact(EdgerunnersFacts.DavidDead()) == 1
      && qs.GetFact(EdgerunnersFacts.LucyDead()) == 1 {
      return false;
    }
    if this.m_spikedBdKnockoutActive
      || this.m_badlandsWave != 0
      || this.m_corpoPlazaActive
      || this.m_constructionSiteSpawned
      || this.m_lucyApartmentSpawned {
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
      if !inWarmup {
        this.DisarmRevengePreventionSpawnIfOwned();
      }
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
      this.DisarmRevengePreventionSpawnIfOwned();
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
      this.DisarmRevengePreventionSpawnIfOwned();
      this.m_revengeConsecutiveFailures += 1;
      let backoffSec: Float = EdgerunnersConfig.RevengeAmbushRetryBackoffSec();
      this.m_revengeRetryBackoffUntil = now + backoffSec;
      FTLog(s"[Edgerunners2076] RevengeAmbush: spawn request \(requestResult.requestID) failed (success=\(requestResult.success), objs=\(ArraySize(requestResult.spawnedObjects)), failCount=\(this.m_revengeConsecutiveFailures)); retrying in \(backoffSec)s.");
      return true;
    }

    let pssCleanup: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    let player: ref<GameObject> = this.GetLocalPlayer();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    if !IsDefined(player) || !IsDefined(qs) || !IsDefined(stateSys) || !IsDefined(castSys) {
      if IsDefined(pssCleanup) {
        let abortIdx: Int32 = 0;
        while abortIdx < ArraySize(requestResult.spawnedObjects) {
          let abortObj: ref<GameObject> = requestResult.spawnedObjects[abortIdx];
          if IsDefined(abortObj) && EntityID.IsDefined(abortObj.GetEntityID()) {
            pssCleanup.RequestDespawn(abortObj.GetEntityID());
          }
          abortIdx += 1;
        }
      }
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
          if !IsDefined(spawnedVeh) {
            spawnedVeh = veh;
          }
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
      if IsDefined(pssCleanup) {
        let partialIdx: Int32 = 0;
        while partialIdx < ArraySize(requestResult.spawnedObjects) {
          let partialObj: ref<GameObject> = requestResult.spawnedObjects[partialIdx];
          if IsDefined(partialObj) && EntityID.IsDefined(partialObj.GetEntityID()) {
            pssCleanup.RequestDespawn(partialObj.GetEntityID());
          }
          partialIdx += 1;
        }
      }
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

    // Despawn any extra unmatched NPCs or vehicles returned by RequestChaseVehicle.
    if IsDefined(pssCleanup) {
      let extraIdx: Int32 = 0;
      while extraIdx < ArraySize(requestResult.spawnedObjects) {
        let extraObj: ref<GameObject> = requestResult.spawnedObjects[extraIdx];
        if IsDefined(extraObj) {
          let extraID: EntityID = extraObj.GetEntityID();
          if EntityID.IsDefined(extraID)
            && !Equals(extraID, this.m_revengeVehicleID)
            && !Equals(extraID, this.m_revengeLucyID)
            && !Equals(extraID, this.m_revengeDavidID) {
            pssCleanup.RequestDespawn(extraID);
          }
        }
        extraIdx += 1;
      }
    }

    if IsDefined(this.m_revengeLucy) {
      castSys.RegisterExternallySpawnedCastPuppet(this.m_revengeLucy, EdgerunnersCastRole.Lucy, true);
    }
    if IsDefined(this.m_revengeDavid) {
      stateSys.MarkDavidQuestStarted();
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
      let despawnedVehicleAndPassengers: Bool = false;
      if IsDefined(pss) {
        if IsDefined(this.m_revengeVehicle) {
          pss.RequestDespawnVehicleAndPassengers(this.m_revengeVehicle);
          despawnedVehicleAndPassengers = true;
        } else if EntityID.IsDefined(this.m_revengeVehicleID) {
          pss.RequestDespawn(this.m_revengeVehicleID);
        }
      }
      if IsDefined(castSys) {
        if despawnedVehicleAndPassengers {
          // Passengers are already queued for despawn by RequestDespawnVehicleAndPassengers; clear tracking only.
          if EntityID.IsDefined(this.m_revengeDavidID) {
            castSys.ClearCastRoleTrackingWithoutDespawn(EdgerunnersCastRole.David);
          }
          if EntityID.IsDefined(this.m_revengeLucyID) {
            castSys.ClearCastRoleTrackingWithoutDespawn(EdgerunnersCastRole.Lucy);
          }
        } else {
          if EntityID.IsDefined(this.m_revengeDavidID) {
            castSys.DespawnCastRole(EdgerunnersCastRole.David);
          }
          if EntityID.IsDefined(this.m_revengeLucyID) {
            castSys.DespawnCastRole(EdgerunnersCastRole.Lucy);
          }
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
        this.DisarmRevengePreventionSpawnIfOwned();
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
        this.DisarmRevengePreventionSpawnIfOwned();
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
        let fbRev: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
        if IsDefined(fbRev) {
          if davidAlive && !this.m_revengeDavidVoPlayed {
            this.m_revengeDavidVoPlayed = true;
            this.m_revengeDavidVoTime = now;
            fbRev.PlayWave2VoiceLine("David", n"Edgerunners2076_VO_david_002", "You're dead, merc! That was for Rebecca!", "er2076_026", 3.6);
          } else if !davidAlive && lucyAlive && !this.m_revengeLucyVoPlayed {
            this.m_revengeLucyVoPlayed = true;
            fbRev.PlayWave2VoiceLine("Lucy", n"Edgerunners2076_VO_lucy_006", "You zeroed Rebecca. Let's see how fast you run with your chrome burning.", "er2076_033", 4.6);
          }
        }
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
        if !this.m_revengeLucyVoPlayed && (!this.m_revengeDavidVoPlayed || (now - this.m_revengeDavidVoTime) >= 3.8) {
          let fbRevLucy: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
          if IsDefined(fbRevLucy) {
            this.m_revengeLucyVoPlayed = true;
            fbRevLucy.PlayWave2VoiceLine("Lucy", n"Edgerunners2076_VO_lucy_006", "You zeroed Rebecca. Let's see how fast you run with your chrome burning.", "er2076_033", 4.6);
          }
        }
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

  // ===========================================================================
  // V's Apartment Safe-Zone Bypass, Vanilla Cyberpsycho Counter & 4-MaxTac Raid
  // ===========================================================================

  public static func GetPlayerApartmentIndex(gi: GameInstance, player: ref<GameObject>) -> Int32 {
    if !IsDefined(player) {
      return -1;
    }
    let pos: Vector4 = player.GetWorldPosition();
    let maxDist2D: Float = EdgerunnersConfig.PlayerApartmentRadius2D();
    let maxDz: Float = EdgerunnersConfig.PlayerApartmentHalfHeightZ();
    let count: Int32 = EdgerunnersConfig.PlayerApartmentCount();
    let i: Int32 = 0;
    while i < count {
      let anchor: Vector4 = EdgerunnersConfig.PlayerApartmentAnchorPosition(i);
      if Vector4.Distance2D(pos, anchor) <= maxDist2D && AbsF(pos.Z - anchor.Z) <= maxDz {
        return i;
      }
      i += 1;
    }
    return -1;
  }

  // Strict interior apartment detector: prefers PreventionSystem's current district (or 1 parent hop)
  // matching one of the 5 vanilla apartment interior sub-districts cross-verified against the anchor cylinder,
  // with a tight 4.5m / 2.5m-Z inner living-room core fallback for saves loaded directly inside an apartment
  // (where V never crossed the doorway trigger so PreventionSystem still reports the parent district).
  public static func GetPlayerStrictApartmentInteriorIndex(gi: GameInstance, player: ref<GameObject>) -> Int32 {
    if !GameInstance.IsValid(gi) || !IsDefined(player) {
      return -1;
    }
    let strictIdx: Int32 = -1;
    let prevSys: ref<PreventionSystem> = GameInstance.GetScriptableSystemsContainer(gi).Get(n"PreventionSystem") as PreventionSystem;
    if IsDefined(prevSys) {
      let dist: wref<District> = prevSys.GetCurrentDistrict();
      if IsDefined(dist) {
        let rec: wref<District_Record> = dist.GetDistrictRecord();
        let hop: Int32 = 0;
        while IsDefined(rec) && hop <= 1 && strictIdx < 0 {
          let did: TweakDBID = rec.GetID();
          if did == t"Districts.VApartment" { strictIdx = 0; }
          else if did == t"Districts.Corpo_apart" { strictIdx = 1; }
          else if did == t"Districts.Glen_apart" { strictIdx = 2; }
          else if did == t"Districts.NID_apart" { strictIdx = 3; }
          else if did == t"Districts.JPN_apart" { strictIdx = 4; }
          rec = rec.ParentDistrict();
          hop += 1;
        }
      }
    }
    if strictIdx >= 0 {
      if EdgerunnersEncounterSystem.GetPlayerApartmentIndex(gi, player) == strictIdx {
        return strictIdx;
      }
      return -1;
    }

    // Tight inner living-room core fallback (4.5m 2D / 2.5m Z) for reload-inside-apartment.
    let pos: Vector4 = player.GetWorldPosition();
    let count: Int32 = EdgerunnersConfig.PlayerApartmentCount();
    let i: Int32 = 0;
    while i < count {
      let anchor: Vector4 = EdgerunnersConfig.PlayerApartmentAnchorPosition(i);
      if Vector4.Distance2D(pos, anchor) <= 4.5 && AbsF(pos.Z - anchor.Z) <= 2.5 {
        return i;
      }
      i += 1;
    }
    return -1;
  }

  private func HasLiveRomancePartnerInApartment(gi: GameInstance, player: ref<GameObject>, aptIdx: Int32) -> Bool {
    if !GameInstance.IsValid(gi) || !IsDefined(player) || aptIdx < 0 {
      return false;
    }
    let anchor: Vector4 = EdgerunnersConfig.PlayerApartmentAnchorPosition(aptIdx);
    let mortSys: ref<EdgerunnersMortalitySystem> = EdgerunnersMortalitySystem.GetInstance(gi);
    if IsDefined(mortSys) && mortSys.HasLiveTrackedRomanceNear(anchor, 14.0, 4.0) {
      return true;
    }
    let ts: ref<TargetingSystem> = GameInstance.GetTargetingSystem(gi);
    if !IsDefined(ts) {
      return false;
    }
    let query: TargetSearchQuery = TSQ_ALL();
    query.testedSet = TargetingSet.Complete;
    query.searchFilter = TSF_All(TSFMV.Obj_Puppet);
    query.maxDistance = 18.0;
    query.filterObjectByDistance = true;
    query.includeSecondaryTargets = true;
    query.ignoreInstigator = true;
    let parts: array<TS_TargetPartInfo>;
    ts.GetTargetParts(player, query, parts);
    let i: Int32 = 0;
    while i < ArraySize(parts) {
      let comp: ref<TargetingComponent> = TS_TargetPartInfo.GetComponent(parts[i]);
      if IsDefined(comp) {
        let npc: ref<NPCPuppet> = comp.GetEntity() as NPCPuppet;
        if IsDefined(npc)
          && npc.IsAttached()
          && !npc.IsDead()
          && !ScriptedPuppet.IsDefeated(npc)
          && EdgerunnersMortalitySystem.IsMortalRomanceNpc(npc) {
          let npcPos: Vector4 = npc.GetWorldPosition();
          if Vector4.Distance2D(npcPos, anchor) <= 14.0 && AbsF(npcPos.Z - anchor.Z) <= 4.0 {
            return true;
          }
        }
      }
      i += 1;
    }
    return false;
  }

  private func HasLiveOzobInApartment(gi: GameInstance, qs: ref<QuestsSystem>, castSys: ref<EdgerunnersCastSystem>, aptIdx: Int32) -> Bool {
    if !GameInstance.IsValid(gi) || !IsDefined(qs) || !IsDefined(castSys) || aptIdx < 0 {
      return false;
    }
    if qs.GetFact(EdgerunnersFacts.OzobHangoutStage()) != 3 {
      return false;
    }
    let ozob: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Ozob);
    if !IsDefined(ozob) || !ozob.IsAttached() || ozob.IsDead() || ScriptedPuppet.IsDefeated(ozob) {
      return false;
    }
    let anchor: Vector4 = EdgerunnersConfig.PlayerApartmentAnchorPosition(aptIdx);
    let ozPos: Vector4 = ozob.GetWorldPosition();
    return Vector4.Distance2D(ozPos, anchor) <= 16.0 && AbsF(ozPos.Z - anchor.Z) <= 4.5;
  }

  public static func IsPlayerInAnyApartment(gi: GameInstance, player: ref<GameObject>) -> Bool {
    return EdgerunnersEncounterSystem.GetPlayerApartmentIndex(gi, player) >= 0;
  }

  public static func IsLocalPlayerInAnyApartment(gi: GameInstance) -> Bool {
    if !GameInstance.IsValid(gi) {
      return false;
    }
    let ps: ref<PlayerSystem> = GameInstance.GetPlayerSystem(gi);
    if !IsDefined(ps) {
      return false;
    }
    let controlled: ref<GameObject> = ps.GetLocalPlayerControlledGameObject();
    let targetPlayer: ref<GameObject> = IsDefined(controlled) ? controlled : ps.GetLocalPlayerMainGameObject();
    return EdgerunnersEncounterSystem.IsPlayerInAnyApartment(gi, targetPlayer);
  }

  public static func IsModWeaponLockoutActive(gi: GameInstance) -> Bool {
    if !GameInstance.IsValid(gi) {
      return false;
    }
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if IsDefined(fb) && fb.IsWeaponLockoutActive() {
      return true;
    }
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if IsDefined(qs) && qs.GetFact(EdgerunnersFacts.RelicSeizureActive()) == 1 {
      return true;
    }
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
    if IsDefined(encSys) && encSys.m_spikedBdKnockoutActive {
      return true;
    }
    return false;
  }

  public static func IsPlayerInStaticShopAnchor(player: ref<GameObject>) -> Bool {
    if !IsDefined(player) {
      return false;
    }
    let pos: Vector4 = player.GetWorldPosition();
    let maxDist2D: Float = EdgerunnersConfig.StaticShopAnchorRadius2D();
    let maxDz: Float = EdgerunnersConfig.StaticShopAnchorHalfHeightZ();
    let misty: Vector4 = EdgerunnersConfig.MistyShopAnchorPosition();
    if Vector4.Distance2D(pos, misty) <= maxDist2D && AbsF(pos.Z - misty.Z) <= maxDz {
      return true;
    }
    let vik: Vector4 = EdgerunnersConfig.ViktorClinicAnchorPosition();
    if Vector4.Distance2D(pos, vik) <= maxDist2D && AbsF(pos.Z - vik.Z) <= maxDz {
      return true;
    }
    return false;
  }

  public func SetVendorShopBypassActive(active: Bool) -> Void {
    this.m_inVendorShop = active;
  }

  public static func IsPlayerInVendorShop(gi: GameInstance, player: ref<GameObject>) -> Bool {
    if !GameInstance.IsValid(gi) || !IsDefined(player) {
      return false;
    }
    if EdgerunnersEncounterSystem.IsModWeaponLockoutActive(gi) {
      return false;
    }
    let playerPuppet: ref<PlayerPuppet> = player as PlayerPuppet;
    if !IsDefined(playerPuppet) || PlayerPuppet.GetSceneTier(playerPuppet) > EnumInt(GameplayTier.Tier2_StagedGameplay) {
      return false;
    }

    if EdgerunnersEncounterSystem.IsPlayerInStaticShopAnchor(player) {
      return true;
    }

    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
    let ts: ref<TargetingSystem> = GameInstance.GetTargetingSystem(gi);
    let gms: ref<GodModeSystem> = GameInstance.GetGodModeSystem(gi);
    let playerPos: Vector4 = player.GetWorldPosition();
    let foundShopVendor: Bool = false;

    if IsDefined(ts) {
      let query: TargetSearchQuery = TSQ_ALL();
      query.testedSet = TargetingSet.Complete;
      query.searchFilter = TSF_All(TSFMV.Obj_Puppet);
      query.maxDistance = 22.0;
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
          let npc: ref<NPCPuppet> = comp.GetEntity() as NPCPuppet;
          if IsDefined(npc) {
            let eid: EntityID = npc.GetEntityID();
            if !ArrayContains(seenIds, eid) {
              ArrayPush(seenIds, eid);
              if EdgerunnersMortalitySystem.IsShopSafeZoneVendorNpc(npc) {
                let npcPos: Vector4 = npc.GetWorldPosition();
                if Vector4.Distance2D(playerPos, npcPos) <= 22.0 && AbsF(npcPos.Z - playerPos.Z) <= 5.5 {
                  if IsDefined(gms) && (gms.HasGodMode(eid, gameGodModeType.Invulnerable) || gms.HasGodMode(eid, gameGodModeType.Immortal)) {
                    EdgerunnersMortalitySystem.TryStripGodModeForPuppet(npc);
                  }
                  if IsDefined(encSys) {
                    encSys.m_lastVendorShopPos = npcPos;
                    encSys.m_hasLastVendorShopPos = true;
                  }
                  foundShopVendor = true;
                }
              }
            }
          }
        }
        i += 1;
      }
    }

    if foundShopVendor {
      return true;
    }

    if IsDefined(encSys) && encSys.m_hasLastVendorShopPos {
      if Vector4.Distance2D(playerPos, encSys.m_lastVendorShopPos) <= 22.0
        && AbsF(playerPos.Z - encSys.m_lastVendorShopPos.Z) <= 5.5 {
        return true;
      }
      encSys.m_hasLastVendorShopPos = false;
      encSys.m_lastVendorShopPos = Vector4(0.0, 0.0, 0.0, 1.0);
    }

    return false;
  }

  public static func IsPlayerInMikoshiEscapeCombat(gi: GameInstance) -> Bool {
    if !GameInstance.IsValid(gi) {
      return false;
    }
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if !IsDefined(qs) {
      return false;
    }
    if qs.GetFact(EdgerunnersFacts.Q116CyberspaceActive()) != 0 {
      return false;
    }
    let firstEscPhase: Int32 = qs.GetFact(EdgerunnersFacts.FirstEscapePhase());
    if firstEscPhase == 3 || firstEscPhase == 4 {
      return true;
    }
    let raidPhase: Int32 = qs.GetFact(EdgerunnersFacts.MikoshiRaidPhase());
    return raidPhase >= 1 && raidPhase <= 4;
  }

  public static func IsApartmentCombatOrSparActive(gi: GameInstance) -> Bool {
    if !GameInstance.IsValid(gi) {
      return false;
    }
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
    return IsDefined(encSys) && (encSys.m_aptRaidActive || encSys.m_h10BoxingSparActive);
  }

  public static func IsTrackedH10BoxingBotEntity(gi: GameInstance, entID: EntityID) -> Bool {
    if !GameInstance.IsValid(gi) || !EntityID.IsDefined(entID) {
      return false;
    }
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
    return IsDefined(encSys) && EntityID.IsDefined(encSys.m_h10BoxingBotID) && Equals(encSys.m_h10BoxingBotID, entID);
  }

  public static func IsJohnnyOwnedDialogHub(hub: ListChoiceHubData) -> Bool {
    if hub.id >= 207601 && hub.id <= 207699 {
      return false;
    }
    if Equals(hub.title, "") {
      return false;
    }
    // C3 main-quest softlock guard: never strip a hub containing a mandatory QuestImportant choice.
    let c: Int32 = 0;
    while c < ArraySize(hub.choices) {
      if ChoiceTypeWrapper.IsType(hub.choices[c].type, gameinteractionsChoiceType.QuestImportant) {
        return false;
      }
      c += 1;
    }
    let titleLower: String = StrLower(hub.title);
    if Equals(titleLower, "johnny")
      || Equals(titleLower, "johnny silverhand")
      || Equals(titleLower, "lockey#34414")
      || Equals(titleLower, "lockey#34415")
      || Equals(titleLower, "lockey#37907") {
      return true;
    }
    let loc1: String = StrLower(GetLocalizedText("LocKey#34414"));
    if NotEquals(loc1, "") && Equals(titleLower, loc1) {
      return true;
    }
    let loc2: String = StrLower(GetLocalizedText("LocKey#34415"));
    if NotEquals(loc2, "") && Equals(titleLower, loc2) {
      return true;
    }
    let loc3: String = StrLower(GetLocalizedText("LocKey#37907"));
    if NotEquals(loc3, "") && Equals(titleLower, loc3) {
      return true;
    }
    return false;
  }

  public static func IsPlayerInSafeZoneBypassArea(gi: GameInstance, player: ref<GameObject>) -> Bool {
    if !GameInstance.IsValid(gi) || !IsDefined(player) {
      return false;
    }
    if EdgerunnersEncounterSystem.IsModWeaponLockoutActive(gi) {
      return false;
    }
    let playerPuppet: ref<PlayerPuppet> = player as PlayerPuppet;
    if !IsDefined(playerPuppet) || PlayerPuppet.GetSceneTier(playerPuppet) > EnumInt(GameplayTier.Tier2_StagedGameplay) {
      return false;
    }
    if EdgerunnersEncounterSystem.IsPlayerInMikoshiEscapeCombat(gi) {
      return true;
    }
    return EdgerunnersEncounterSystem.IsPlayerInAnyApartment(gi, player)
      || EdgerunnersEncounterSystem.IsPlayerInVendorShop(gi, player);
  }

  // O(1) cached check for per-frame DefaultTransition PSM hooks (zero TargetingSystem queries).
  public static func IsPlayerInSafeZoneBypassAreaCached(gi: GameInstance, player: ref<GameObject>) -> Bool {
    if !GameInstance.IsValid(gi) || !IsDefined(player) {
      return false;
    }
    if EdgerunnersEncounterSystem.IsModWeaponLockoutActive(gi) {
      return false;
    }
    let playerPuppet: ref<PlayerPuppet> = player as PlayerPuppet;
    if !IsDefined(playerPuppet) || PlayerPuppet.GetSceneTier(playerPuppet) > EnumInt(GameplayTier.Tier2_StagedGameplay) {
      return false;
    }
    if EdgerunnersEncounterSystem.IsPlayerInMikoshiEscapeCombat(gi) {
      return true;
    }
    if EdgerunnersEncounterSystem.IsPlayerInAnyApartment(gi, player)
      || EdgerunnersEncounterSystem.IsPlayerInStaticShopAnchor(player) {
      return true;
    }
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
    return IsDefined(encSys) && encSys.m_inVendorShop;
  }

  public static func ClearSafeZoneRestrictions(gi: GameInstance, player: ref<GameObject>) -> Void {
    if !GameInstance.IsValid(gi) || !IsDefined(player) {
      return;
    }
    if EdgerunnersEncounterSystem.IsModWeaponLockoutActive(gi) {
      return;
    }
    let playerPuppet: ref<PlayerPuppet> = player as PlayerPuppet;
    if !IsDefined(playerPuppet) || PlayerPuppet.GetSceneTier(playerPuppet) > EnumInt(GameplayTier.Tier2_StagedGameplay) {
      return;
    }
    if StatusEffectSystem.ObjectHasStatusEffect(player, t"BaseStatusEffect.Braindance")
      || StatusEffectSystem.ObjectHasStatusEffect(player, t"BaseStatusEffect.CyberspacePresence") {
      return;
    }

    StatusEffectHelper.RemoveStatusEffect(player, t"GameplayRestriction.NoCombat", 999u);
    StatusEffectHelper.RemoveStatusEffect(player, t"GameplayRestriction.NoWeapons", 999u);
    StatusEffectHelper.RemoveStatusEffect(player, t"GameplayRestriction.Tier2Locomotion", 999u);
    StatusEffectHelper.RemoveStatusEffect(player, t"GameplayRestriction.Tier2LocomotionSlow", 999u);
    StatusEffectHelper.RemoveStatusEffect(player, t"GameplayRestriction.Tier2LocomotionFast", 999u);
    EdgerunnersMortalitySystem.SweepWeaponBlockingRestrictions(gi, player, "ClearSafeZone");

    let emptyHandsEvent: ref<PSMPostponedParameterBool> = new PSMPostponedParameterBool();
    emptyHandsEvent.id = n"ForceEmptyHandsByZone";
    emptyHandsEvent.value = false;
    emptyHandsEvent.aspect = gamestateMachineParameterAspect.Permanent;
    player.QueueEvent(emptyHandsEvent);

    let safeStateEvent: ref<PSMPostponedParameterBool> = new PSMPostponedParameterBool();
    safeStateEvent.id = n"ForceSafeStateByZone";
    safeStateEvent.value = false;
    safeStateEvent.aspect = gamestateMachineParameterAspect.Permanent;
    player.QueueEvent(safeStateEvent);

    let forceSafeEvent: ref<PSMPostponedParameterBool> = new PSMPostponedParameterBool();
    forceSafeEvent.id = n"ForceSafeState";
    forceSafeEvent.value = false;
    forceSafeEvent.aspect = gamestateMachineParameterAspect.Permanent;
    player.QueueEvent(forceSafeEvent);

    if PlayerPuppet.GetSceneTier(playerPuppet) == 2
      && !VehicleComponent.IsMountedToVehicle(gi, player) {
      let encSysTier: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
      let nowTier: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
      if !IsDefined(encSysTier) || (nowTier - encSysTier.m_lastApartmentTier1PushSimTime) >= 2.0 {
        if IsDefined(encSysTier) {
          encSysTier.m_lastApartmentTier1PushSimTime = nowTier;
        }
        let fbTier: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
        if IsDefined(fbTier) {
          fbTier.ForceSceneTier1FullGameplay(player);
        }
      }
    }

    let publicZoneEvent: ref<PSMPostponedParameterBool> = new PSMPostponedParameterBool();
    publicZoneEvent.id = n"InPublicZone";
    publicZoneEvent.value = true;
    publicZoneEvent.aspect = gamestateMachineParameterAspect.Permanent;
    player.QueueEvent(publicZoneEvent);

    let psmBB: ref<IBlackboard> = GameInstance.GetBlackboardSystem(gi).GetLocalInstanced(player.GetEntityID(), GetAllBlackboardDefs().PlayerStateMachine);
    if IsDefined(psmBB) && psmBB.GetInt(GetAllBlackboardDefs().PlayerStateMachine.Zones) == EnumInt(gamePSMZones.Safe) {
      psmBB.SetInt(GetAllBlackboardDefs().PlayerStateMachine.Zones, EnumInt(gamePSMZones.Public), true);
    }

    let uiSafe: ref<UISystem> = GameInstance.GetUISystem(gi);
    if IsDefined(uiSafe) && Equals(uiSafe.GetHudEntryForcedVisibility(n"player_health_bar"), worlduiEntryVisibility.ForceHide) {
      let fbHud: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
      if IsDefined(fbHud) {
        fbHud.RestoreFullHudVisibility(gi, false);
      }
    }
  }

  public static func ClearApartmentSafeZoneRestrictions(gi: GameInstance, player: ref<GameObject>) -> Void {
    EdgerunnersEncounterSystem.ClearSafeZoneRestrictions(gi, player);
  }

  private func TickVendorShopSafeZoneBypass(gi: GameInstance, player: ref<GameObject>, vPos: Vector4) -> Void {
    let inShop: Bool = EdgerunnersEncounterSystem.IsPlayerInVendorShop(gi, player);
    if inShop {
      EdgerunnersEncounterSystem.ClearSafeZoneRestrictions(gi, player);
      if !this.m_inVendorShop {
        this.m_inVendorShop = true;
        this.DebugLog(s"Entered vendor shop safe-zone bypass at (\(vPos.X), \(vPos.Y), \(vPos.Z)).");
      }
    } else if this.m_inVendorShop {
      this.m_inVendorShop = false;
      this.DebugLog("Exited vendor shop safe-zone bypass.");
    }
  }

  private static func IsVanillaReginaCyberpsychoQuestId(id: String) -> Bool {
    return Equals(id, "ma_bls_ina_se1_07")
      || Equals(id, "ma_bls_ina_se1_08")
      || Equals(id, "ma_bls_ina_se1_22")
      || Equals(id, "ma_cct_dtn_03")
      || Equals(id, "ma_cct_dtn_07")
      || Equals(id, "ma_hey_spr_04")
      || Equals(id, "ma_hey_spr_06")
      || Equals(id, "ma_pac_cvi_08")
      || Equals(id, "ma_pac_cvi_15")
      || Equals(id, "ma_std_arr_06")
      || Equals(id, "ma_std_rcr_11")
      || Equals(id, "ma_wat_kab_02")
      || Equals(id, "ma_wat_kab_08")
      || Equals(id, "ma_wat_lch_06")
      || Equals(id, "ma_wat_nid_03")
      || Equals(id, "ma_wat_nid_15")
      || Equals(id, "ma_wat_nid_22");
  }

  // Strictly counts succeeded vanilla Regina Cyberpsycho Sightings (17 vanilla quest IDs only).
  // Never call inside QuestTracker callbacks; call only from encounter ticks or CET DumpState.
  public static func CountVanillaReginaCyberpsychos(gi: GameInstance) -> Int32 {
    if !GameInstance.IsValid(gi) {
      return 0;
    }
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    if !IsDefined(jm) {
      return 0;
    }
    let filter: JournalRequestStateFilter;
    filter.succeeded = true;
    let context: JournalRequestContext;
    context.stateFilter = filter;
    let entries: array<wref<JournalEntry>>;
    jm.GetQuests(context, entries);

    let matchedIds: array<String>;
    let i: Int32 = 0;
    while i < ArraySize(entries) {
      let entry: wref<JournalEntry> = entries[i];
      if IsDefined(entry)
        && Equals(jm.GetEntryState(entry), gameJournalEntryState.Succeeded)
        && Equals(jm.GetQuestType(entry), gameJournalQuestType.CyberPsycho) {
        let qid: String = entry.GetId();
        if EdgerunnersEncounterSystem.IsVanillaReginaCyberpsychoQuestId(qid) && !ArrayContains(matchedIds, qid) {
          ArrayPush(matchedIds, qid);
        }
      }
      i += 1;
    }
    return ArraySize(matchedIds);
  }

  public const func GetVanillaReginaCyberpsychoCount() -> Int32 {
    return EdgerunnersEncounterSystem.CountVanillaReginaCyberpsychos(this.GetGameInstance());
  }

  public const func IsPlayerCurrentlyInApartment() -> Bool {
    return this.m_inApartment;
  }

  public const func GetCurrentApartmentIndex() -> Int32 {
    return this.m_currentApartmentIdx;
  }

  public const func IsApartmentRaidPending() -> Bool {
    return this.m_aptRaidPending;
  }

  public const func GetAliveApartmentRaidMaxTacCount() -> Int32 {
    return this.CountAliveAptRaidMaxTac();
  }

  public const func IsApartmentRaidCooldownActive() -> Bool {
    return this.IsApartmentRaidOnCooldown(this.GetGameInstance());
  }

  public const func GetApartmentRaidCooldownHoursRemaining() -> Float {
    return this.GetApartmentRaidCooldownRemainingHours(this.GetGameInstance());
  }

  private func ArmApartmentRaidCooldown(gi: GameInstance) -> Void {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let ts: ref<TimeSystem> = GameInstance.GetTimeSystem(gi);
    if !IsDefined(qs) || !IsDefined(ts) {
      return;
    }
    let now: GameTime = ts.GetGameTime();
    let expDay: Int32 = GameTime.Days(now) + EdgerunnersConfig.ApartmentRaidCooldownDays();
    let expSec: Int32 = GameTime.Hours(now) * 3600 + GameTime.Minutes(now) * 60 + GameTime.Seconds(now);
    qs.SetFact(EdgerunnersFacts.AptRaidCdSet(), 1);
    qs.SetFact(EdgerunnersFacts.AptRaidCdDay(), expDay);
    qs.SetFact(EdgerunnersFacts.AptRaidCdSec(), expSec);
    FTLog(s"[Edgerunners2076] ArmApartmentRaidCooldown: armed \(EdgerunnersConfig.ApartmentRaidCooldownDays())-day cooldown until day=\(expDay) sec=\(expSec).");
  }

  public const func IsApartmentRaidOnCooldown(gi: GameInstance) -> Bool {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let ts: ref<TimeSystem> = GameInstance.GetTimeSystem(gi);
    if !IsDefined(qs) || !IsDefined(ts) {
      return false;
    }
    if qs.GetFact(EdgerunnersFacts.AptRaidCdSet()) == 0 {
      return false;
    }
    let expDay: Int32 = qs.GetFact(EdgerunnersFacts.AptRaidCdDay());
    let expSec: Int32 = qs.GetFact(EdgerunnersFacts.AptRaidCdSec());
    let now: GameTime = ts.GetGameTime();
    let nowDay: Int32 = GameTime.Days(now);
    let nowSec: Int32 = GameTime.Hours(now) * 3600 + GameTime.Minutes(now) * 60 + GameTime.Seconds(now);
    if nowDay < expDay || (nowDay == expDay && nowSec < expSec) {
      return true;
    }
    qs.SetFact(EdgerunnersFacts.AptRaidCdSet(), 0);
    qs.SetFact(EdgerunnersFacts.AptRaidCdDay(), 0);
    qs.SetFact(EdgerunnersFacts.AptRaidCdSec(), 0);
    return false;
  }

  public const func GetApartmentRaidCooldownRemainingHours(gi: GameInstance) -> Float {
    if !this.IsApartmentRaidOnCooldown(gi) {
      return 0.0;
    }
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let ts: ref<TimeSystem> = GameInstance.GetTimeSystem(gi);
    if !IsDefined(qs) || !IsDefined(ts) {
      return 0.0;
    }
    let expDay: Int32 = qs.GetFact(EdgerunnersFacts.AptRaidCdDay());
    let expSec: Int32 = qs.GetFact(EdgerunnersFacts.AptRaidCdSec());
    let now: GameTime = ts.GetGameTime();
    let nowDay: Int32 = GameTime.Days(now);
    let nowSec: Int32 = GameTime.Hours(now) * 3600 + GameTime.Minutes(now) * 60 + GameTime.Seconds(now);
    let remSec: Float = Cast<Float>(expDay - nowDay) * 86400.0 + Cast<Float>(expSec - nowSec);
    if remSec <= 0.0 {
      return 0.0;
    }
    return remSec / 3600.0;
  }

  public func DevTriggerApartmentMaxTacRaid() -> Bool {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    let aptIdx: Int32 = EdgerunnersEncounterSystem.GetPlayerApartmentIndex(gi, player);
    if aptIdx < 0 {
      FTLog("[Edgerunners2076] DevTriggerApartmentMaxTacRaid: V is not inside any of the 5 Night City apartments.");
      if IsDefined(fb) {
        fb.ShowOnscreenMessage("Enter one of V's 5 Night City apartments first to trigger the MaxTac raid.", 3.5);
      }
      return false;
    }
    this.CleanupApartmentRaidEncounter();
    this.m_inApartment = true;
    this.m_currentApartmentIdx = aptIdx;
    EdgerunnersEncounterSystem.ClearApartmentSafeZoneRestrictions(gi, player);
    this.SpawnApartmentMaxTacRaid(gi, player, aptIdx, fb);
    this.EnsureMonitorRunning();
    return true;
  }

  private func TickApartmentSystem(gi: GameInstance, player: ref<GameObject>, vPos: Vector4, fb: ref<EdgerunnersFeedbackSystem>) -> Void {
    let qsApt: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let ozobStage: Int32 = IsDefined(qsApt) ? qsApt.GetFact(EdgerunnersFacts.OzobHangoutStage()) : 0;
    if ozobStage < 2 {
      this.m_ozobAptRaidTriggeredThisVisit = false;
    }
    let aptIdx: Int32 = EdgerunnersEncounterSystem.GetPlayerApartmentIndex(gi, player);
    if aptIdx >= 0 {
      EdgerunnersEncounterSystem.ClearApartmentSafeZoneRestrictions(gi, player);
    }

    // Strict interior apartment sub-district check for MaxTac raid arming & expiry
    // (prevents exterior fast-travel dataterms and hallways from triggering raids).
    let strictIdx: Int32 = EdgerunnersEncounterSystem.GetPlayerStrictApartmentInteriorIndex(gi, player);
    let aptMaxTacDisabled: Bool = IsDefined(qsApt) && qsApt.GetFact(EdgerunnersFacts.CfgAptMaxTacOff()) != 0;

    if strictIdx >= 0 {
      if !this.m_inApartment || this.m_currentApartmentIdx != strictIdx {
        this.m_inApartment = true;
        this.m_currentApartmentIdx = strictIdx;
        this.m_partnerRaidRolledThisVisit = false;
        let psychoLogCount: Int32 = EdgerunnersEncounterSystem.CountVanillaReginaCyberpsychos(gi);
        let onCdLog: Bool = this.IsApartmentRaidOnCooldown(gi);
        let cdRemHrs: Float = onCdLog ? this.GetApartmentRaidCooldownRemainingHours(gi) : 0.0;
        FTLog(s"[Edgerunners2076] Entered V's apartment interior (\(EdgerunnersConfig.PlayerApartmentName(strictIdx))): vanillaCyberpsychos=\(psychoLogCount), raidPending=\(this.m_aptRaidPending), raidActive=\(this.m_aptRaidActive), onCooldown=\(onCdLog) (remH=\(cdRemHrs)), ozobStage=\(ozobStage), ozobRaidDone=\(this.m_ozobAptRaidTriggeredThisVisit), raidCfgOff=\(aptMaxTacDisabled).");
      }

      if !this.m_aptRaidPending && !this.m_aptRaidActive {
        // 1. Ozob Raid: 100% / 10s, NEVER gated by 10-cyberpsycho count, cooldown, or CfgAptMaxTacOff.
        if !this.m_ozobAptRaidTriggeredThisVisit && this.HasLiveOzobInApartment(gi, qsApt, castSys, strictIdx) {
          let ozobRoll: Int32 = RandRange(0, 100);
          if ozobRoll < EdgerunnersConfig.OzobApartmentRaidChancePercent() {
            let simTimeOzob: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
            this.m_aptRaidPending = true;
            this.m_aptRaidIsOzobTriggered = true;
            this.m_aptRaidApartmentIdx = strictIdx;
            this.m_aptRaidTriggerTime = simTimeOzob + EdgerunnersConfig.OzobApartmentRaidDelaySeconds();
            FTLog(s"[Edgerunners2076] Apartment MaxTac raid ARMED (Ozob physically inside: 100%, delay=10s, apt=\(EdgerunnersConfig.PlayerApartmentName(strictIdx))).");
          }
        } else if !aptMaxTacDisabled && !this.m_partnerRaidRolledThisVisit && !this.IsApartmentRaidOnCooldown(gi) {
          // 2. Normal Partner Raid: 30% / 10s, ONLY when a live romance partner (Panam/Judy/River/Kerry)
          // is physically inside the apartment AND >10 vanilla cyberpsychos cleared (ZERO raids when alone).
          let psychoCount: Int32 = EdgerunnersEncounterSystem.CountVanillaReginaCyberpsychos(gi);
          if psychoCount > EdgerunnersConfig.ApartmentRaidMinVanillaCyberpsychos()
            && this.HasLiveRomancePartnerInApartment(gi, player, strictIdx) {
            this.m_partnerRaidRolledThisVisit = true;
            let roll: Int32 = RandRange(0, 100);
            if roll < EdgerunnersConfig.ApartmentRaidChancePercent() {
              let simTime: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
              this.m_aptRaidPending = true;
              this.m_aptRaidIsOzobTriggered = false;
              this.m_aptRaidApartmentIdx = strictIdx;
              this.m_aptRaidTriggerTime = simTime + EdgerunnersConfig.ApartmentRaidDelaySec();
              FTLog(s"[Edgerunners2076] Apartment MaxTac raid ARMED (partner physically inside, apt=\(EdgerunnersConfig.PlayerApartmentName(strictIdx)), roll=\(roll) < 30, cyberpsychos=\(psychoCount) > 10, delay=10s).");
            }
          }
        }
      }
    } else if this.m_inApartment {
      this.m_inApartment = false;
      this.m_currentApartmentIdx = -1;
      this.m_partnerRaidRolledThisVisit = false;
      if this.m_aptRaidPending {
        this.m_aptRaidPending = false;
        this.m_aptRaidIsOzobTriggered = false;
        this.m_aptRaidApartmentIdx = -1;
        this.m_aptRaidTriggerTime = 0.0;
        FTLog("[Edgerunners2076] Apartment MaxTac raid timer cancelled (V left apartment interior before breach).");
      }
    }

    if this.m_aptRaidPending {
      if (aptMaxTacDisabled && !this.m_aptRaidIsOzobTriggered) || strictIdx < 0 || strictIdx != this.m_aptRaidApartmentIdx {
        this.m_aptRaidPending = false;
        this.m_aptRaidIsOzobTriggered = false;
        this.m_aptRaidApartmentIdx = -1;
        this.m_aptRaidTriggerTime = 0.0;
      } else if EngineTime.ToFloat(GameInstance.GetSimTime(gi)) >= this.m_aptRaidTriggerTime {
        let targetApt: Int32 = this.m_aptRaidApartmentIdx;
        let isOzobRaid: Bool = this.m_aptRaidIsOzobTriggered;
        this.m_aptRaidPending = false;
        this.m_aptRaidTriggerTime = 0.0;
        let guestStillInside: Bool = isOzobRaid
          ? this.HasLiveOzobInApartment(gi, qsApt, castSys, targetApt)
          : this.HasLiveRomancePartnerInApartment(gi, player, targetApt);
        if !guestStillInside {
          this.m_aptRaidIsOzobTriggered = false;
          this.m_aptRaidApartmentIdx = -1;
          FTLog("[Edgerunners2076] Apartment MaxTac raid cancelled at timer expiry (guest no longer physically inside).");
        } else {
          if isOzobRaid {
            this.m_ozobAptRaidTriggeredThisVisit = true;
          }
          this.SpawnApartmentMaxTacRaid(gi, player, targetApt, fb);
        }
      }
    }

    this.TickH10BoxingBot(gi, player, vPos, aptIdx, strictIdx, fb);
    this.TickH10DeskPills(gi, player, vPos, aptIdx, qsApt, fb);

    if this.m_aptRaidActive {
      let raidAnchor: Vector4 = EdgerunnersConfig.PlayerApartmentAnchorPosition(this.m_aptRaidApartmentIdx >= 0 ? this.m_aptRaidApartmentIdx : 0);
      if Vector4.Distance2D(vPos, raidAnchor) > EdgerunnersConfig.ApartmentRaidDespawnRadius2D()
        || AbsF(vPos.Z - raidAnchor.Z) > EdgerunnersConfig.ApartmentRaidDespawnHalfHeightZ() {
        FTLog("[Edgerunners2076] V left apartment raid zone; despawning apartment MaxTac raid.");
        this.CleanupApartmentRaidEncounter();
        return;
      }
      if ArraySize(this.m_pendingAptRaidRequests) == 0 && this.CountAliveAptRaidMaxTac() == 0 {
        this.m_aptRaidActive = false;
        this.m_aptRaidApartmentIdx = -1;
        this.m_aptRaidCombatRefreshTicks = 0;
        this.m_ozobAptRaidPromoted = false;
        this.m_aptRaidIsOzobTriggered = false;
        ArrayClear(this.m_aptRaidMaxTac);
        FTLog("[Edgerunners2076] Apartment MaxTac raid neutralized.");
        return;
      }
      this.m_aptRaidCombatRefreshTicks += 1;
      if this.m_aptRaidCombatRefreshTicks >= 4 {
        this.m_aptRaidCombatRefreshTicks = 0;
        this.RefreshApartmentRaidCombat(player);
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Infinitely Replayable Copy of Coach Fred's Boxing Bot in V's H10 Apartment
  // ---------------------------------------------------------------------------

  private func DespawnH10BoxingBot() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    if IsDefined(pss) {
      if this.m_h10BoxingBotRequestID != 0u {
        pss.CancelSpawnRequest(this.m_h10BoxingBotRequestID);
      }
      if EntityID.IsDefined(this.m_h10BoxingBotID) {
        this.m_h10BoxingBotPendingDespawnID = this.m_h10BoxingBotID;
        this.m_h10BoxingBotDespawnSimTime = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
        pss.RequestDespawn(this.m_h10BoxingBotID);
      }
    }
    let emptyID: EntityID;
    this.m_h10BoxingBotRequestID = 0u;
    this.m_h10BoxingBot = null;
    this.m_h10BoxingBotID = emptyID;
    this.m_h10BoxingSparActive = false;
    this.ClearScrollableDialogHub(207607);
  }

  public func TryHandleH10BoxingBotDespawn(entityID: EntityID) -> Bool {
    if EntityID.IsDefined(this.m_h10BoxingBotPendingDespawnID) && Equals(this.m_h10BoxingBotPendingDespawnID, entityID) {
      let emptyPendID: EntityID;
      this.m_h10BoxingBotPendingDespawnID = emptyPendID;
      this.m_h10BoxingBotDespawnSimTime = 0.0;
      return true;
    }
    if EntityID.IsDefined(this.m_h10BoxingBotID) && Equals(this.m_h10BoxingBotID, entityID) {
      let emptyID: EntityID;
      this.m_h10BoxingBot = null;
      this.m_h10BoxingBotID = emptyID;
      this.m_h10BoxingSparActive = false;
      this.ClearScrollableDialogHub(207607);
      return true;
    }
    return false;
  }

  private func PickH10BoxingBotPad(gi: GameInstance, vPos: Vector4, out padPos: Vector4, out padYaw: Float) -> Bool {
    let anchor: Vector4 = EdgerunnersConfig.PlayerApartmentAnchorPosition(0);
    let sqs: ref<SpatialQueriesSystem> = GameInstance.GetSpatialQueriesSystem(gi);
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let ozob: ref<NPCPuppet> = IsDefined(castSys) ? castSys.GetLivePuppetForRole(EdgerunnersCastRole.Ozob) : null;
    let hasOzob: Bool = IsDefined(ozob) && !ozob.IsDead() && !ScriptedPuppet.IsDefeated(ozob);
    let ozobPos: Vector4 = hasOzob ? ozob.GetWorldPosition() : Vector4(0.0, 0.0, 0.0, 1.0);

    // Candidate radial offsets inside H10 living room around anchor (-1382.20, 1270.59, 123.06).
    let offsets: array<Vector4>;
    ArrayPush(offsets, Vector4(2.6, 1.6, 0.0, 0.0));
    ArrayPush(offsets, Vector4(-2.6, 1.6, 0.0, 0.0));
    ArrayPush(offsets, Vector4(2.2, -2.0, 0.0, 0.0));
    ArrayPush(offsets, Vector4(-2.2, -2.0, 0.0, 0.0));
    ArrayPush(offsets, Vector4(3.4, 0.2, 0.0, 0.0));
    ArrayPush(offsets, Vector4(-3.4, 0.2, 0.0, 0.0));
    ArrayPush(offsets, Vector4(0.0, 2.8, 0.0, 0.0));
    ArrayPush(offsets, Vector4(0.0, -2.8, 0.0, 0.0));
    ArrayPush(offsets, Vector4(1.8, 0.8, 0.0, 0.0));
    ArrayPush(offsets, Vector4(-1.8, 0.8, 0.0, 0.0));

    let i: Int32 = 0;
    while i < ArraySize(offsets) {
      let cx: Float = anchor.X + offsets[i].X;
      let cy: Float = anchor.Y + offsets[i].Y;
      let hitZ: Float = anchor.Z;
      if this.ProbeIndoorGroundZHit(cx, cy, anchor.Z, hitZ) && AbsF(hitZ - anchor.Z) <= 1.8 {
        let cand: Vector4;
        cand.X = cx; cand.Y = cy; cand.Z = hitZ; cand.W = 1.0;
        let okClear: Bool = this.HasIndoorHorizontalClearance(sqs, anchor, cand);
        let okOzob: Bool = !hasOzob || Vector4.Distance2D(cand, ozobPos) >= 2.0;
        let okPlayer: Bool = Vector4.Distance2D(cand, vPos) >= 2.5;
        if okClear && okOzob && okPlayer {
          padPos = cand;
          let faceRot: EulerAngles = this.ComputeFaceEulerAngles(cand, anchor);
          padYaw = faceRot.Yaw;
          return true;
        }
      }
      i += 1;
    }

    let fallbackZ: Float = this.ProbeIndoorGroundZ(anchor.X + 2.0, anchor.Y + 1.0, anchor.Z);
    padPos.X = anchor.X + 2.0;
    padPos.Y = anchor.Y + 1.0;
    padPos.Z = fallbackZ;
    padPos.W = 1.0;
    let fallbackAng: EulerAngles = this.ComputeFaceEulerAngles(padPos, anchor);
    padYaw = fallbackAng.Yaw;
    return true;
  }

  private func SpawnH10BoxingBot(gi: GameInstance, vPos: Vector4) -> Void {
    if this.m_h10BoxingBotRequestID != 0u || IsDefined(this.m_h10BoxingBot) {
      return;
    }
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    if !IsDefined(pss) {
      return;
    }
    let rec: TweakDBID = t"Character.Edgerunners2076_H10BoxingBot";
    if !IsDefined(TweakDBInterface.GetCharacterRecord(rec)) {
      rec = t"Character.q001_training_robot";
    }
    let padPos: Vector4;
    let padYaw: Float = 0.0;
    this.PickH10BoxingBotPad(gi, vPos, padPos, padYaw);
    this.m_h10BoxingPadPos = padPos;
    this.m_h10BoxingPadYaw = padYaw;

    let faceDir: Vector4 = EdgerunnersConfig.PlayerApartmentAnchorPosition(0) - padPos;
    faceDir.Z = 0.0;
    faceDir.W = 0.0;
    if Vector4.LengthSquared(faceDir) < 0.001 {
      faceDir = Vector4(0.0, 1.0, 0.0, 0.0);
    } else {
      faceDir = Vector4.Normalize2D(faceDir);
    }
    let xform: WorldTransform;
    WorldTransform.SetPosition(xform, padPos);
    WorldTransform.SetOrientationFromDir(xform, faceDir);

    let reqID: Uint32 = pss.RequestUnitSpawn(rec, xform);
    if reqID != 0u {
      this.m_h10BoxingBotRequestID = reqID;
      FTLog(s"[Edgerunners2076] SpawnH10BoxingBot: queued Coach Fred boxing bot at (\(padPos.X), \(padPos.Y), \(padPos.Z)), reqID=\(reqID).");
    }
  }

  public func TryHandleH10BoxingBotSpawnFinished(requestResult: SpawnRequestResult) -> Bool {
    if this.m_h10BoxingBotRequestID == 0u || requestResult.requestID != this.m_h10BoxingBotRequestID {
      return false;
    }
    this.m_h10BoxingBotRequestID = 0u;
    let gi: GameInstance = this.GetGameInstance();
    let nowSim: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    if !requestResult.success || ArraySize(requestResult.spawnedObjects) == 0 {
      this.m_h10BoxingBotNextSpawnSimTime = nowSim + 5.0;
      FTLog(s"[Edgerunners2076] TryHandleH10BoxingBotSpawnFinished: spawn failed/empty (success=\(requestResult.success), count=\(ArraySize(requestResult.spawnedObjects))); backing off 5.0s.");
      return true;
    }
    let bot: ref<NPCPuppet> = requestResult.spawnedObjects[0] as NPCPuppet;
    if !IsDefined(bot) {
      this.m_h10BoxingBotNextSpawnSimTime = nowSim + 5.0;
      return true;
    }
    if !this.m_inApartment || this.m_currentApartmentIdx != 0 || this.m_aptRaidPending || this.m_aptRaidActive {
      let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
      if IsDefined(pss) {
        this.m_h10BoxingBotPendingDespawnID = bot.GetEntityID();
        this.m_h10BoxingBotDespawnSimTime = nowSim;
        pss.RequestDespawn(bot.GetEntityID());
      }
      return true;
    }

    this.m_h10BoxingBot = bot;
    this.m_h10BoxingBotID = bot.GetEntityID();
    this.m_h10BoxingSparActive = false;

    let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(gi);
    if IsDefined(tp) {
      let padRot: EulerAngles;
      padRot.Pitch = 0.0;
      padRot.Roll = 0.0;
      padRot.Yaw = this.m_h10BoxingPadYaw;
      tp.Teleport(bot, this.m_h10BoxingPadPos, padRot);
    }
    AISquadHelper.LeaveAllSquads(bot);
    bot.SetIsDefeatMechanicActive(false);

    let gms: ref<GodModeSystem> = GameInstance.GetGodModeSystem(gi);
    if IsDefined(gms) {
      gms.AddGodMode(this.m_h10BoxingBotID, gameGodModeType.Invulnerable, n"Edgerunners2076_BoxingStandby");
    }
    let player: ref<GameObject> = this.GetLocalPlayer();
    let botAgent: ref<AttitudeAgent> = bot.GetAttitudeAgent();
    if IsDefined(botAgent) {
      botAgent.SetAttitudeGroup(n"neutral");
      if IsDefined(player) && IsDefined(player.GetAttitudeAgent()) {
        botAgent.SetAttitudeTowards(player.GetAttitudeAgent(), EAIAttitude.AIA_Friendly);
        player.GetAttitudeAgent().SetAttitudeTowards(botAgent, EAIAttitude.AIA_Friendly);
      }
    }
    NPCPuppet.ChangeHighLevelState(bot, gamedataNPCHighLevelState.Relaxed);
    FTLog(s"[Edgerunners2076] TryHandleH10BoxingBotSpawnFinished: H10 Coach Fred boxing bot ready in standby at (\(this.m_h10BoxingPadPos.X), \(this.m_h10BoxingPadPos.Y), \(this.m_h10BoxingPadPos.Z)).");
    return true;
  }

  private func ShowH10BoxingBotPrompt() -> Void {
    if this.IsCustomDialogLiveOnBlackboard(207607) {
      return;
    }
    let c0: ListChoiceData;
    c0.inputActionName = n"None";
    c0.localizedName = "Start Sparring Match";
    ChoiceTypeWrapper.SetType(c0.type, gameinteractionsChoiceType.QuestImportant);
    let choices: array<ListChoiceData>;
    ArrayPush(choices, c0);
    this.ShowScrollableDialogHub(207607, "Boxing Bot", choices, 0);
  }

  private func HandleH10BoxingBotChoice(selIdx: Int32) -> Void {
    if selIdx != 0 {
      return;
    }
    this.ClearScrollableDialogHub(207607);
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if !IsDefined(player) || !IsDefined(this.m_h10BoxingBot) || this.m_aptRaidPending || this.m_aptRaidActive {
      return;
    }
    this.StartH10BoxingSpar(gi, player, fb);
  }

  private func StartH10BoxingSpar(gi: GameInstance, player: ref<GameObject>, fb: ref<EdgerunnersFeedbackSystem>) -> Void {
    let bot: ref<NPCPuppet> = this.m_h10BoxingBot;
    if !IsDefined(bot) || !IsDefined(player) {
      return;
    }
    let sps: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(gi);
    if IsDefined(sps) {
      sps.RequestSettingStatPoolValue(Cast<StatsObjectID>(this.m_h10BoxingBotID), gamedataStatPoolType.Health, 100.0, null, true, true);
    }
    let gms: ref<GodModeSystem> = GameInstance.GetGodModeSystem(gi);
    if IsDefined(gms) {
      gms.RemoveGodMode(this.m_h10BoxingBotID, gameGodModeType.Invulnerable, n"Edgerunners2076_BoxingStandby");
      gms.AddGodMode(this.m_h10BoxingBotID, gameGodModeType.Immortal, n"Edgerunners2076_BoxingSparring");
    }
    bot.SetIsDefeatMechanicActive(false);

    let botAgent: ref<AttitudeAgent> = bot.GetAttitudeAgent();
    if IsDefined(botAgent) && IsDefined(player.GetAttitudeAgent()) {
      botAgent.SetAttitudeTowards(player.GetAttitudeAgent(), EAIAttitude.AIA_Hostile);
    }
    TargetTrackingExtension.InjectThreat(bot, player, 1.0);
    TargetTrackingExtension.SetThreatPersistence(bot, player, true, 1u);
    NPCStatesComponent.AlertPuppet(bot);
    NPCPuppet.ChangeHighLevelState(bot, gamedataNPCHighLevelState.Combat);

    this.m_h10BoxingSparActive = true;
    this.EnsureMonitorRunning();
    if IsDefined(fb) {
      fb.ShowWarningBanner("SPARRING MATCH STARTED - KNOCK THE BOT DOWN TO 5%!", 3.5, SimpleMessageType.Neutral, false);
    }
    FTLog("[Edgerunners2076] StartH10BoxingSpar: sparring match started with H10 Coach Fred boxing bot.");
  }

  private func EndH10BoxingSpar(gi: GameInstance, player: ref<GameObject>, fb: ref<EdgerunnersFeedbackSystem>, bannerMsg: String, restoreVHp: Bool) -> Void {
    this.m_h10BoxingSparActive = false;
    this.m_h10BoxingMatchEndSimTime = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    this.ClearScrollableDialogHub(207607);

    let bot: ref<NPCPuppet> = this.m_h10BoxingBot;
    if IsDefined(bot) {
      if IsDefined(player) {
        TargetTrackingExtension.SetThreatPersistence(bot, player, false, 1u);
        let ttc: ref<TargetTrackerComponent> = bot.GetTargetTrackerComponent();
        if IsDefined(ttc) {
          ttc.RemoveThreat(ttc.MapThreat(player));
        }
        let botAgent: ref<AttitudeAgent> = bot.GetAttitudeAgent();
        if IsDefined(botAgent) && IsDefined(player.GetAttitudeAgent()) {
          botAgent.SetAttitudeTowards(player.GetAttitudeAgent(), EAIAttitude.AIA_Friendly);
          player.GetAttitudeAgent().SetAttitudeTowards(botAgent, EAIAttitude.AIA_Friendly);
        }
      }
      let gms: ref<GodModeSystem> = GameInstance.GetGodModeSystem(gi);
      if IsDefined(gms) {
        gms.RemoveGodMode(this.m_h10BoxingBotID, gameGodModeType.Immortal, n"Edgerunners2076_BoxingSparring");
        gms.AddGodMode(this.m_h10BoxingBotID, gameGodModeType.Invulnerable, n"Edgerunners2076_BoxingStandby");
      }
      NPCPuppet.ChangeHighLevelState(bot, gamedataNPCHighLevelState.Relaxed);

      let sps: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(gi);
      if IsDefined(sps) {
        sps.RequestSettingStatPoolValue(Cast<StatsObjectID>(this.m_h10BoxingBotID), gamedataStatPoolType.Health, 100.0, null, true, true);
      }

      let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(gi);
      if IsDefined(tp) {
        let padRot: EulerAngles;
        padRot.Pitch = 0.0;
        padRot.Roll = 0.0;
        padRot.Yaw = this.m_h10BoxingPadYaw;
        tp.Teleport(bot, this.m_h10BoxingPadPos, padRot);
      }
    }

    if restoreVHp && IsDefined(player) {
      let spsV: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(gi);
      if IsDefined(spsV) {
        let vStatsID: StatsObjectID = Cast<StatsObjectID>(player.GetEntityID());
        let vHpPct: Float = spsV.GetStatPoolValue(vStatsID, gamedataStatPoolType.Health, true);
        if vHpPct < 50.0 {
          spsV.RequestSettingStatPoolValue(vStatsID, gamedataStatPoolType.Health, 50.0, null, true, true);
        }
      }
    }

    if IsDefined(fb) && NotEquals(bannerMsg, "") {
      fb.ShowWarningBanner(bannerMsg, 4.0, SimpleMessageType.Neutral, false);
    }
    FTLog(s"[Edgerunners2076] EndH10BoxingSpar: \(bannerMsg).");
  }

  private func TickH10BoxingBot(gi: GameInstance, player: ref<GameObject>, vPos: Vector4, aptIdx: Int32, strictIdx: Int32, fb: ref<EdgerunnersFeedbackSystem>) -> Void {
    let nowSim: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    if EntityID.IsDefined(this.m_h10BoxingBotPendingDespawnID) && (nowSim - this.m_h10BoxingBotDespawnSimTime) >= 6.0 {
      let emptyExpID: EntityID;
      this.m_h10BoxingBotPendingDespawnID = emptyExpID;
      this.m_h10BoxingBotDespawnSimTime = 0.0;
    }

    // Despawn on leaving broad apartment zone OR while a MaxTac raid is pending/active.
    if aptIdx != 0 || this.m_aptRaidPending || this.m_aptRaidActive {
      if this.m_h10BoxingSparActive {
        this.EndH10BoxingSpar(gi, player, fb, "SPARRING ABORTED - MAXTAC BREACH!", false);
      }
      if IsDefined(this.m_h10BoxingBot) || this.m_h10BoxingBotRequestID != 0u || this.m_h10BoxingSparActive {
        this.DespawnH10BoxingBot();
      }
      return;
    }

    if !IsDefined(this.m_h10BoxingBot) {
      // Spawn ONLY when strictly inside H10 interior (strictIdx == 0) matching TryHandleH10BoxingBotSpawnFinished!
      if strictIdx == 0
        && this.m_h10BoxingBotRequestID == 0u
        && !EntityID.IsDefined(this.m_h10BoxingBotPendingDespawnID)
        && nowSim >= this.m_h10BoxingBotNextSpawnSimTime {
        this.SpawnH10BoxingBot(gi, vPos);
      }
      return;
    }

    let bot: ref<NPCPuppet> = this.m_h10BoxingBot;
    let botAgent: ref<AttitudeAgent> = bot.GetAttitudeAgent();

    // Keep mutual AIA_Neutral with live Ozob hangout puppet.
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let ozob: ref<NPCPuppet> = IsDefined(castSys) ? castSys.GetLivePuppetForRole(EdgerunnersCastRole.Ozob) : null;
    if IsDefined(ozob) && !ozob.IsDead() && !ScriptedPuppet.IsDefeated(ozob) && IsDefined(botAgent) && IsDefined(ozob.GetAttitudeAgent()) {
      botAgent.SetAttitudeTowards(ozob.GetAttitudeAgent(), EAIAttitude.AIA_Neutral);
      ozob.GetAttitudeAgent().SetAttitudeTowards(botAgent, EAIAttitude.AIA_Neutral);
    }

    // Non-sparring standby pacification: enforce AIA_Friendly + clear player threat + Relaxed every tick.
    if !this.m_h10BoxingSparActive {
      if IsDefined(botAgent) && IsDefined(player.GetAttitudeAgent()) {
        botAgent.SetAttitudeTowards(player.GetAttitudeAgent(), EAIAttitude.AIA_Friendly);
        player.GetAttitudeAgent().SetAttitudeTowards(botAgent, EAIAttitude.AIA_Friendly);
      }
      let standbyTtc: ref<TargetTrackerComponent> = bot.GetTargetTrackerComponent();
      if IsDefined(standbyTtc) {
        standbyTtc.RemoveThreat(standbyTtc.MapThreat(player));
      }
      NPCPuppet.ChangeHighLevelState(bot, gamedataNPCHighLevelState.Relaxed);
    }

    if this.m_h10BoxingSparActive {
      this.ClearScrollableDialogHub(207607);
      let sps: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(gi);
      if IsDefined(sps) {
        let botHpPct: Float = sps.GetStatPoolValue(Cast<StatsObjectID>(this.m_h10BoxingBotID), gamedataStatPoolType.Health, true);
        let playerHpPct: Float = sps.GetStatPoolValue(Cast<StatsObjectID>(player.GetEntityID()), gamedataStatPoolType.Health, true);
        if botHpPct <= 6.0 {
          this.EndH10BoxingSpar(gi, player, fb, "SPARRING MATCH WON! - REMATCH READY", true);
          return;
        }
        if playerHpPct <= 16.0 {
          this.EndH10BoxingSpar(gi, player, fb, "BOXING BOT WINS - REMATCH READY!", true);
          return;
        }
      }
      if IsDefined(botAgent) && IsDefined(player.GetAttitudeAgent()) {
        botAgent.SetAttitudeTowards(player.GetAttitudeAgent(), EAIAttitude.AIA_Hostile);
      }
      TargetTrackingExtension.InjectThreat(bot, player, 1.0);
      return;
    }

    // Standby prompt (hub 207607): suppress if Ozob hangout prompt (207603) is live or closer.
    let botPos: Vector4 = bot.GetWorldPosition();
    let distBot: Float = Vector4.Distance2D(vPos, botPos);
    let dzBot: Float = AbsF(vPos.Z - botPos.Z);
    let ozobCloser: Bool = IsDefined(ozob) && !ozob.IsDead() && Vector4.Distance2D(vPos, ozob.GetWorldPosition()) < distBot;
    let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    if distBot <= EdgerunnersConfig.H10BoxingBotInteractRadius() && dzBot <= 2.0
      && !this.IsCustomDialogLiveOnBlackboard(207603) && !ozobCloser
      && (now - this.m_h10BoxingMatchEndSimTime) >= 1.5 {
      this.ShowH10BoxingBotPrompt();
    } else if distBot > EdgerunnersConfig.H10BoxingBotClearHubRadius() || dzBot > 2.5
      || this.IsCustomDialogLiveOnBlackboard(207603) || ozobCloser {
      this.ClearScrollableDialogHub(207607);
    }
  }

  // ---------------------------------------------------------------------------
  // V's H10 Desk Misty's Pills (Pure REDscript Johnny Lite Swap, Hub 207609)
  // ---------------------------------------------------------------------------

  private func ToggleH10DeskBottleEntityVisible(gi: GameInstance, nodeRefStr: String, visible: Bool) -> Void {
    let emptyNames: array<CName>;
    let entRef: EntityReference = CreateEntityReference(nodeRefStr, emptyNames);
    let gnr: GlobalNodeRef = ResolveNodeRef(entRef.reference, Cast<GlobalNodeRef>(GlobalNodeID.GetRoot()));
    let entID: EntityID = Cast<EntityID>(gnr);
    if !EntityID.IsDefined(entID) {
      return;
    }
    let ent: ref<Entity> = GameInstance.FindEntityByID(gi, entID);
    if !IsDefined(ent) {
      return;
    }
    let compNames: array<CName>;
    ArrayPush(compNames, n"Mesh8120");
    ArrayPush(compNames, n"HitPhysicalQueryMesh");
    ArrayPush(compNames, n"vision");
    ArrayPush(compNames, n"scanning");
    ArrayPush(compNames, n"gameTargeting0152");
    let i: Int32 = 0;
    while i < ArraySize(compNames) {
      let comp: ref<IComponent> = ent.FindComponentByName(compNames[i]);
      if IsDefined(comp) {
        comp.Toggle(visible);
      }
      i += 1;
    }
  }

  private func ToggleBottleComponentsVisible(ent: ref<Entity>, visible: Bool) -> Void {
    if !IsDefined(ent) {
      return;
    }
    let compNames: array<CName>;
    ArrayPush(compNames, n"Mesh8120");
    ArrayPush(compNames, n"HitPhysicalQueryMesh");
    ArrayPush(compNames, n"vision");
    ArrayPush(compNames, n"scanning");
    ArrayPush(compNames, n"gameTargeting0152");
    let i: Int32 = 0;
    while i < ArraySize(compNames) {
      let comp: ref<IComponent> = ent.FindComponentByName(compNames[i]);
      if IsDefined(comp) {
        comp.Toggle(visible);
      }
      i += 1;
    }
  }

  private func OnEdgerunnersH10PillBottleAttachedRequest(request: ref<EdgerunnersH10PillBottleAttachedRequest>) -> Void {
    if !IsDefined(request) || !IsDefined(request.obj) {
      return;
    }
    let obj: ref<GameObject> = request.obj;
    let pos: Vector4 = obj.GetWorldPosition();
    if pos.Y < 1273.80 {
      this.m_h10OmegaBottleObj = obj;
    } else {
      this.m_h10PseudoBottleObj = obj;
    }
    let gi: GameInstance = this.GetGameInstance();
    if EdgerunnersStateSystem.IsPostMikoshiJohnnySuppressed(gi) {
      this.ToggleBottleComponentsVisible(obj, false);
    }
  }

  private func SetH10DeskBottlesVisible(visible: Bool) -> Void {
    let gi: GameInstance = this.GetGameInstance();
    if IsDefined(this.m_h10OmegaBottleObj) {
      this.ToggleBottleComponentsVisible(this.m_h10OmegaBottleObj, visible);
    } else {
      this.ToggleH10DeskBottleEntityVisible(gi, EdgerunnersConfig.H10DeskOmegaBottleNodeRef(), visible);
    }
    if IsDefined(this.m_h10PseudoBottleObj) {
      this.ToggleBottleComponentsVisible(this.m_h10PseudoBottleObj, visible);
    } else {
      this.ToggleH10DeskBottleEntityVisible(gi, EdgerunnersConfig.H10DeskPseudoBottleNodeRef(), visible);
    }
  }

  private func ShowH10DeskPillsPrompt() -> Void {
    if this.IsCustomDialogLiveOnBlackboard(207609) {
      return;
    }
    let c0: ListChoiceData;
    c0.inputActionName = n"None";
    c0.localizedName = "Take Omega Blocker (V in control)";
    ChoiceTypeWrapper.SetType(c0.type, gameinteractionsChoiceType.QuestImportant);

    let c1: ListChoiceData;
    c1.inputActionName = n"None";
    c1.localizedName = "Take Pseudoendotrizine (Johnny in control)";
    ChoiceTypeWrapper.SetType(c1.type, gameinteractionsChoiceType.QuestImportant);

    let choices: array<ListChoiceData>;
    ArrayPush(choices, c0);
    ArrayPush(choices, c1);
    this.ShowScrollableDialogHub(207609, "Misty's Pills", choices, 0);
  }

  private func HandleH10DeskPillsChoice(selIdx: Int32) -> Void {
    if selIdx != 0 && selIdx != 1 {
      return;
    }
    this.ClearScrollableDialogHub(207609);
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let uiSys: ref<UISystem> = GameInstance.GetUISystem(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    this.m_h10DeskPillsLastUseSimTime = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    if !IsDefined(qs) {
      return;
    }
    if selIdx == 0 {
      if IsDefined(uiSys) {
        uiSys.ClearGlobalThemeOverride();
      }
      qs.SetFact(n"isPlayerPossessedByJohnny", 0);
      if IsDefined(fb) {
        fb.ShowOnscreenMessage("Omega Blocker taken - V is in control.", 3.0);
      }
      FTLog("[Edgerunners2076] HandleH10DeskPillsChoice: Omega Blocker -> ClearGlobalThemeOverride + isPlayerPossessedByJohnny=0.");
    } else {
      if IsDefined(uiSys) {
        uiSys.SetGlobalThemeOverride(n"Possessed");
      }
      qs.SetFact(n"isPlayerPossessedByJohnny", 1);
      if IsDefined(fb) {
        fb.ShowOnscreenMessage("Pseudoendotrizine taken - Johnny is in control.", 3.0);
      }
      FTLog("[Edgerunners2076] HandleH10DeskPillsChoice: Pseudoendotrizine -> SetGlobalThemeOverride(Possessed) + isPlayerPossessedByJohnny=1.");
    }
  }

  private func TickH10DeskPills(gi: GameInstance, player: ref<GameObject>, vPos: Vector4, aptIdx: Int32, qs: ref<QuestsSystem>, fb: ref<EdgerunnersFeedbackSystem>) -> Void {
    if aptIdx != 0 {
      this.ClearScrollableDialogHub(207609);
      return;
    }
    let eligible: Bool = IsDefined(qs)
      && qs.GetFact(n"q101_done") >= 1
      && qs.GetFact(EdgerunnersFacts.MikoshiFirstDone()) == 0
      && !EdgerunnersStateSystem.IsPostMikoshiJohnnySuppressed(gi);
    if !eligible {
      this.SetH10DeskBottlesVisible(false);
      this.ClearScrollableDialogHub(207609);
      return;
    }

    this.SetH10DeskBottlesVisible(true);
    let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    let busy: Bool = this.m_aptRaidActive
      || this.m_h10BoxingSparActive
      || this.IsCustomDialogLiveOnBlackboard(207603)
      || this.IsCustomDialogLiveOnBlackboard(207607)
      || (now - this.m_h10DeskPillsLastUseSimTime) < 1.5;
    if busy {
      this.ClearScrollableDialogHub(207609);
      return;
    }

    let deskPos: Vector4 = EdgerunnersConfig.H10DeskPillsAnchorPosition();
    let distDesk: Float = Vector4.Distance2D(vPos, deskPos);
    let dzDesk: Float = AbsF(vPos.Z - 123.07);
    if distDesk <= 2.2 && dzDesk <= 2.5 {
      this.ShowH10DeskPillsPrompt();
    } else if distDesk > 2.8 || dzDesk > 2.5 {
      this.ClearScrollableDialogHub(207609);
    }
  }

  private const func HasIndoorHorizontalClearance(sqs: ref<SpatialQueriesSystem>, anchor: Vector4, cand: Vector4) -> Bool {
    if !IsDefined(sqs) {
      return true;
    }
    let fromPos: Vector4;
    fromPos.X = anchor.X; fromPos.Y = anchor.Y; fromPos.Z = anchor.Z + 1.0; fromPos.W = 1.0;
    let toPos: Vector4;
    toPos.X = cand.X; toPos.Y = cand.Y; toPos.Z = cand.Z + 1.0; toPos.W = 1.0;
    if Vector4.Distance2D(fromPos, toPos) < 0.5 {
      return true;
    }
    let trace: TraceResult;
    return !EdgerunnersEncounterSystem.RaycastGround(sqs, fromPos, toPos, trace);
  }

  private const func PickApartmentRaidSpawnPoints(gi: GameInstance, anchor: Vector4, vPos: Vector4) -> array<Vector4> {
    let sqs: ref<SpatialQueriesSystem> = GameInstance.GetSpatialQueriesSystem(gi);
    let preferred: array<Vector4>;
    let fallback: array<Vector4>;

    // 16 candidate interior points around anchor within <= 8.0m.
    let offsetsX: array<Float>;
    let offsetsY: array<Float>;
    ArrayPush(offsetsX, 4.5);  ArrayPush(offsetsY, 0.0);
    ArrayPush(offsetsX, -4.5); ArrayPush(offsetsY, 0.0);
    ArrayPush(offsetsX, 0.0);  ArrayPush(offsetsY, 4.5);
    ArrayPush(offsetsX, 0.0);  ArrayPush(offsetsY, -4.5);
    ArrayPush(offsetsX, 4.2);  ArrayPush(offsetsY, 4.2);
    ArrayPush(offsetsX, -4.2); ArrayPush(offsetsY, 4.2);
    ArrayPush(offsetsX, 4.2);  ArrayPush(offsetsY, -4.2);
    ArrayPush(offsetsX, -4.2); ArrayPush(offsetsY, -4.2);
    ArrayPush(offsetsX, 6.5);  ArrayPush(offsetsY, 2.0);
    ArrayPush(offsetsX, -6.5); ArrayPush(offsetsY, -2.0);
    ArrayPush(offsetsX, 2.0);  ArrayPush(offsetsY, 6.5);
    ArrayPush(offsetsX, -2.0); ArrayPush(offsetsY, -6.5);
    ArrayPush(offsetsX, 2.5);  ArrayPush(offsetsY, 1.5);
    ArrayPush(offsetsX, -2.5); ArrayPush(offsetsY, -1.5);
    ArrayPush(offsetsX, 1.5);  ArrayPush(offsetsY, -2.5);
    ArrayPush(offsetsX, -1.5); ArrayPush(offsetsY, 2.5);

    let i: Int32 = 0;
    while i < ArraySize(offsetsX) {
      let cx: Float = anchor.X + offsetsX[i];
      let cy: Float = anchor.Y + offsetsY[i];
      let hitZ: Float = anchor.Z;
      if this.ProbeIndoorGroundZHit(cx, cy, anchor.Z, hitZ) && AbsF(hitZ - anchor.Z) <= 2.0 {
        let cand: Vector4;
        cand.X = cx; cand.Y = cy; cand.Z = hitZ + 0.05; cand.W = 1.0;
        if this.HasIndoorHorizontalClearance(sqs, anchor, cand) {
          if Vector4.Distance2D(cand, vPos) >= 4.0 {
            ArrayPush(preferred, cand);
          } else {
            ArrayPush(fallback, cand);
          }
        }
      }
      i += 1;
    }

    let chosen: array<Vector4>;
    let p: Int32 = 0;
    while p < ArraySize(preferred) && ArraySize(chosen) < 4 {
      if this.IsPointSpacedFromList(preferred[p], chosen, 1.4) {
        ArrayPush(chosen, preferred[p]);
      }
      p += 1;
    }
    let f: Int32 = 0;
    while f < ArraySize(fallback) && ArraySize(chosen) < 4 {
      if this.IsPointSpacedFromList(fallback[f], chosen, 1.2) {
        ArrayPush(chosen, fallback[f]);
      }
      f += 1;
    }
    let anchorZ: Float = this.ProbeIndoorGroundZ(anchor.X, anchor.Y, anchor.Z);
    while ArraySize(chosen) < 4 {
      let idx: Int32 = ArraySize(chosen);
      let fp: Vector4;
      fp.X = anchor.X + (idx == 0 ? 1.0 : (idx == 1 ? -1.0 : 0.0));
      fp.Y = anchor.Y + (idx == 2 ? 1.0 : (idx == 3 ? -1.0 : 0.0));
      fp.Z = anchorZ;
      fp.W = 1.0;
      ArrayPush(chosen, fp);
    }
    return chosen;
  }

  private const func IsPointSpacedFromList(pt: Vector4, list: array<Vector4>, minSpacing: Float) -> Bool {
    let i: Int32 = 0;
    while i < ArraySize(list) {
      if Vector4.Distance2D(pt, list[i]) < minSpacing {
        return false;
      }
      i += 1;
    }
    return true;
  }

  private const func TryPickHallwayBreachSpawnPoints(gi: GameInstance, player: ref<GameObject>, anchor: Vector4, out points: array<Vector4>, out frontDoor: ref<Door>) -> Bool {
    ArrayClear(points);
    frontDoor = null;
    if !GameInstance.IsValid(gi) || !IsDefined(player) {
      return false;
    }
    let ts: ref<TargetingSystem> = GameInstance.GetTargetingSystem(gi);
    let sqs: ref<SpatialQueriesSystem> = GameInstance.GetSpatialQueriesSystem(gi);
    if !IsDefined(ts) {
      return false;
    }

    let query: TargetSearchQuery = TSQ_ALL();
    query.testedSet = TargetingSet.Complete;
    query.searchFilter = TSF_Any(TSFMV.Obj_Device);
    query.maxDistance = 20.0;
    query.filterObjectByDistance = true;
    query.includeSecondaryTargets = true;
    query.ignoreInstigator = true;
    let parts: array<TS_TargetPartInfo>;
    ts.GetTargetParts(player, query, parts);

    let seenIds: array<EntityID>;
    let candDoors: array<ref<Door>>;
    let candScores: array<Float>;

    let i: Int32 = 0;
    while i < ArraySize(parts) {
      let comp: ref<TargetingComponent> = TS_TargetPartInfo.GetComponent(parts[i]);
      if IsDefined(comp) {
        let door: ref<Door> = comp.GetEntity() as Door;
        if IsDefined(door) {
          let eid: EntityID = door.GetEntityID();
          if !ArrayContains(seenIds, eid) {
            ArrayPush(seenIds, eid);
            let doorPos: Vector4 = door.GetWorldPosition();
            let dist2D: Float = Vector4.Distance2D(doorPos, anchor);
            if AbsF(doorPos.Z - anchor.Z) <= 3.5 && dist2D >= 3.5 && dist2D <= 16.5 {
              let inPerimeterBand: Bool = dist2D >= 4.5 && dist2D <= 14.0;
              let score: Float = (inPerimeterBand ? 100.0 : 40.0) - AbsF(dist2D - 8.5);
              ArrayPush(candDoors, door);
              ArrayPush(candScores, score);
            }
          }
        }
      }
      i += 1;
    }

    if ArraySize(candDoors) == 0 {
      return false;
    }

    // Probe candidate doors from highest perimeter score down.
    let usedDoor: array<Bool>;
    let u: Int32 = 0;
    while u < ArraySize(candDoors) {
      ArrayPush(usedDoor, false);
      u += 1;
    }

    let outDists: array<Float>;
    ArrayPush(outDists, 1.8);
    ArrayPush(outDists, 2.7);
    ArrayPush(outDists, 3.6);
    ArrayPush(outDists, 4.5);
    ArrayPush(outDists, 5.0);

    let latOffsets: array<Float>;
    ArrayPush(latOffsets, 0.0);
    ArrayPush(latOffsets, 0.9);
    ArrayPush(latOffsets, -0.9);
    ArrayPush(latOffsets, 1.6);
    ArrayPush(latOffsets, -1.6);

    let attempt: Int32 = 0;
    while attempt < ArraySize(candDoors) {
      let bestIdx: Int32 = -1;
      let bestScore: Float = -999999.0;
      let sIdx: Int32 = 0;
      while sIdx < ArraySize(candDoors) {
        if !usedDoor[sIdx] && candScores[sIdx] > bestScore {
          bestScore = candScores[sIdx];
          bestIdx = sIdx;
        }
        sIdx += 1;
      }
      if bestIdx < 0 {
        break;
      }
      usedDoor[bestIdx] = true;

      let door: ref<Door> = candDoors[bestIdx];
      let doorPos: Vector4 = door.GetWorldPosition();
      let radialVec: Vector4;
      radialVec.X = doorPos.X - anchor.X;
      radialVec.Y = doorPos.Y - anchor.Y;
      radialVec.Z = 0.0;
      radialVec.W = 0.0;
      if Vector4.Length2D(radialVec) > 0.05 {
        let anchorToDoor: Vector4 = Vector4.Normalize(radialVec);
        let doorFwd: Vector4 = door.GetWorldForward();
        doorFwd.Z = 0.0;
        doorFwd.W = 0.0;
        if Vector4.Length2D(doorFwd) > 0.05 {
          doorFwd = Vector4.Normalize(doorFwd);
          if doorFwd.X * anchorToDoor.X + doorFwd.Y * anchorToDoor.Y < 0.0 {
            doorFwd.X = -doorFwd.X;
            doorFwd.Y = -doorFwd.Y;
          }
        } else {
          doorFwd = anchorToDoor;
        }

        let dirPass: Int32 = 0;
        while dirPass < 2 {
          let outDir: Vector4 = dirPass == 0 ? doorFwd : anchorToDoor;
          let rightDir: Vector4;
          rightDir.X = -outDir.Y;
          rightDir.Y = outDir.X;
          rightDir.Z = 0.0;
          rightDir.W = 0.0;

          let clearOrigin: Vector4;
          clearOrigin.X = doorPos.X + outDir.X * 0.7;
          clearOrigin.Y = doorPos.Y + outDir.Y * 0.7;
          clearOrigin.Z = doorPos.Z;
          clearOrigin.W = 1.0;

          let candPts: array<Vector4>;
          let dIdx: Int32 = 0;
          while dIdx < ArraySize(outDists) && ArraySize(candPts) < 4 {
            let lIdx: Int32 = 0;
            while lIdx < ArraySize(latOffsets) && ArraySize(candPts) < 4 {
              let cx: Float = doorPos.X + outDir.X * outDists[dIdx] + rightDir.X * latOffsets[lIdx];
              let cy: Float = doorPos.Y + outDir.Y * outDists[dIdx] + rightDir.Y * latOffsets[lIdx];
              let hitZ: Float = doorPos.Z;
              if this.ProbeIndoorGroundZHit(cx, cy, doorPos.Z, hitZ) && AbsF(hitZ - doorPos.Z) <= 1.5 {
                let cand: Vector4;
                cand.X = cx;
                cand.Y = cy;
                cand.Z = hitZ + 0.05;
                cand.W = 1.0;
                if this.HasIndoorHorizontalClearance(sqs, clearOrigin, cand)
                  && this.IsPointSpacedFromList(cand, candPts, 1.0) {
                  ArrayPush(candPts, cand);
                }
              }
              lIdx += 1;
            }
            dIdx += 1;
          }

          if ArraySize(candPts) >= 4 {
            points = candPts;
            frontDoor = door;
            return true;
          }
          dirPass += 1;
        }
      }
      attempt += 1;
    }

    return false;
  }

  private func SpawnApartmentMaxTacRaid(gi: GameInstance, player: ref<GameObject>, aptIdx: Int32, fb: ref<EdgerunnersFeedbackSystem>) -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    if !IsDefined(pss) || !IsDefined(player) {
      return;
    }

    let anchor: Vector4 = EdgerunnersConfig.PlayerApartmentAnchorPosition(aptIdx);
    let vPos: Vector4 = player.GetWorldPosition();
    let points: array<Vector4>;
    let frontDoor: ref<Door>;
    let useHallway: Bool = this.TryPickHallwayBreachSpawnPoints(gi, player, anchor, points, frontDoor);
    if useHallway && IsDefined(frontDoor) {
      this.ForceOpenDoorHard(gi, frontDoor, "AptRaidFrontDoor");
    } else {
      useHallway = false;
      points = this.PickApartmentRaidSpawnPoints(gi, anchor, vPos);
    }

    let records: array<TweakDBID>;
    ArrayPush(records, t"Character.Edgerunners2076_MaxTac_Melee");
    ArrayPush(records, t"Character.Edgerunners2076_MaxTac_Sniper");
    ArrayPush(records, t"Character.Edgerunners2076_MaxTac_Gunner");
    ArrayPush(records, t"Character.Edgerunners2076_MaxTac_Rifle");

    let lookTarget: Vector4 = useHallway ? anchor : vPos;
    let queuedCount: Int32 = 0;
    let i: Int32 = 0;
    while i < ArraySize(records) {
      let sp: Vector4 = points[i];
      let dx: Float = lookTarget.X - sp.X;
      let dy: Float = lookTarget.Y - sp.Y;
      let dirVec: Vector4;
      dirVec.X = dx; dirVec.Y = dy; dirVec.Z = 0.0; dirVec.W = 0.0;
      let normDir: Vector4 = Vector4.Length2D(dirVec) > 0.01 ? Vector4.Normalize(dirVec) : Vector4(0.0, 1.0, 0.0, 0.0);
      let dirRot: EulerAngles = Vector4.ToRotation(normDir);
      dirRot.Pitch = 0.0;
      dirRot.Roll = 0.0;

      let xform: WorldTransform;
      WorldTransform.SetPosition(xform, sp);
      WorldTransform.SetOrientationFromDir(xform, normDir);

      let reqID: Uint32 = pss.RequestUnitSpawn(records[i], xform);
      if reqID != 0u {
        let pending: ref<EdgerunnersPendingWaveSpawn> = new EdgerunnersPendingWaveSpawn();
        pending.requestID = reqID;
        pending.targetPos = sp;
        pending.targetRot = dirRot;
        pending.hasTargetTransform = true;
        ArrayPush(this.m_pendingAptRaidRequests, pending);
        queuedCount += 1;
      }
      i += 1;
    }

    if queuedCount == 0 {
      this.m_aptRaidIsOzobTriggered = false;
      FTLog(s"[Edgerunners2076] SpawnApartmentMaxTacRaid: 0 spawn requests queued at \(EdgerunnersConfig.PlayerApartmentName(aptIdx)); will retry.");
      return;
    }

    this.m_aptRaidActive = true;
    this.m_aptRaidApartmentIdx = aptIdx;
    this.m_aptRaidCombatRefreshTicks = 0;
    if !this.m_aptRaidIsOzobTriggered {
      this.ArmApartmentRaidCooldown(gi);
    }

    if IsDefined(fb) {
      let castSysApt: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
      let ozobApt: ref<NPCPuppet> = IsDefined(castSysApt) ? castSysApt.GetLivePuppetForRole(EdgerunnersCastRole.Ozob) : null;
      let ozobAliveInApt: Bool = IsDefined(ozobApt) && !ozobApt.IsDead() && !ScriptedPuppet.IsDefeated(ozobApt);
      if (this.m_aptRaidIsOzobTriggered || ozobAliveInApt) && ozobAliveInApt && !this.m_ozobAptBreachVoPlayed {
        this.m_ozobAptBreachVoPlayed = true;
        fb.PlayWave2VoiceLine("Ozob", n"Edgerunners2076_VO_ozob_014", "MaxTac crashed our party, V?! Ha! Nobody ruins dinner night—let's blow 'em back down the hall!", "er2076_050", 5.6);
      } else {
        fb.ShowWarningBanner("MAXTAC BREACH DETECTED — APARTMENT COMPROMISED", 5.5, SimpleMessageType.Boss, true);
      }
    }
    FTLog(s"[Edgerunners2076] SpawnApartmentMaxTacRaid: spawned 4 MaxTac at \(EdgerunnersConfig.PlayerApartmentName(aptIdx)) (hallwayBreach=\(useHallway), pending=\(ArraySize(this.m_pendingAptRaidRequests))).");
  }

  private const func FindPendingAptRaidIndex(requestID: Uint32) -> Int32 {
    let i: Int32 = 0;
    while i < ArraySize(this.m_pendingAptRaidRequests) {
      if IsDefined(this.m_pendingAptRaidRequests[i]) && this.m_pendingAptRaidRequests[i].requestID == requestID {
        return i;
      }
      i += 1;
    }
    return -1;
  }

  private func TryHandleAptRaidSpawnFinished(requestResult: SpawnRequestResult) -> Bool {
    let idx: Int32 = this.FindPendingAptRaidIndex(requestResult.requestID);
    if idx < 0 {
      return false;
    }
    let pending: ref<EdgerunnersPendingWaveSpawn> = this.m_pendingAptRaidRequests[idx];
    ArrayErase(this.m_pendingAptRaidRequests, idx);
    if !requestResult.success {
      return true;
    }

    let gi: GameInstance = this.GetGameInstance();
    let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(gi);
    let player: ref<GameObject> = this.GetLocalPlayer();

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
          agent.SetAttitudeGroup(n"enemyHostile");
          if IsDefined(player) && IsDefined(player.GetAttitudeAgent()) {
            agent.SetAttitudeTowards(player.GetAttitudeAgent(), EAIAttitude.AIA_Hostile);
          }
        }

        let rec: ref<EdgerunnersWaveEnemy> = new EdgerunnersWaveEnemy();
        rec.entityID = npc.GetEntityID();
        rec.puppet = npc;
        ArrayPush(this.m_aptRaidMaxTac, rec);

        if IsDefined(player) {
          TargetTrackingExtension.InjectThreat(npc, player, 1.0);
          NPCStatesComponent.AlertPuppet(npc);
        }
      }
      i += 1;
    }
    this.EngageOzobInApartmentRaid(gi, player);
    return true;
  }

  private func EngageOzobInApartmentRaid(gi: GameInstance, player: ref<GameObject>) -> Void {
    if !GameInstance.IsValid(gi) || !IsDefined(player) || ArraySize(this.m_aptRaidMaxTac) == 0 {
      return;
    }
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    if !IsDefined(castSys) {
      return;
    }
    let ozob: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Ozob);
    if !IsDefined(ozob) || ozob.IsDead() || ScriptedPuppet.IsDefeated(ozob) {
      return;
    }
    if Vector4.Distance(ozob.GetWorldPosition(), player.GetWorldPosition()) > 35.0 {
      return;
    }
    if !this.m_ozobAptRaidPromoted {
      this.m_ozobAptRaidPromoted = true;
      let rmc: ref<ReactionManagerComponent> = ozob.GetStimReactionComponent();
      if IsDefined(rmc) {
        rmc.EdgerunnersForceAggressivePreset();
      }
      SenseComponent.RequestMainPresetChange(ozob, "FollowerCombat");
      FTLog("[Edgerunners2076] EngageOzobInApartmentRaid: promoted live Ozob hangout puppet to FollowerCombat against apartment MaxTac.");
    }
    let ozobAgent: ref<AttitudeAgent> = ozob.GetAttitudeAgent();
    if IsDefined(ozobAgent) && IsDefined(player.GetAttitudeAgent()) {
      ozobAgent.SetAttitudeTowards(player.GetAttitudeAgent(), EAIAttitude.AIA_Friendly);
    }
    NPCStatesComponent.AlertPuppet(ozob);

    let j: Int32 = 0;
    while j < ArraySize(this.m_aptRaidMaxTac) {
      let e: ref<EdgerunnersWaveEnemy> = this.m_aptRaidMaxTac[j];
      if IsDefined(e) && IsDefined(e.puppet) && !e.puppet.IsDead() && !ScriptedPuppet.IsDefeated(e.puppet) {
        let mtAgent: ref<AttitudeAgent> = e.puppet.GetAttitudeAgent();
        if IsDefined(ozobAgent) && IsDefined(mtAgent) {
          ozobAgent.SetAttitudeTowards(mtAgent, EAIAttitude.AIA_Hostile);
          mtAgent.SetAttitudeTowards(ozobAgent, EAIAttitude.AIA_Hostile);
        }
        TargetTrackingExtension.InjectThreat(ozob, e.puppet, 1.0);
        TargetTrackingExtension.InjectThreat(e.puppet, ozob, 1.0);
      }
      j += 1;
    }
  }

  private func RefreshApartmentRaidCombat(player: ref<GameObject>) -> Void {
    if !IsDefined(player) {
      return;
    }
    let i: Int32 = 0;
    while i < ArraySize(this.m_aptRaidMaxTac) {
      let e: ref<EdgerunnersWaveEnemy> = this.m_aptRaidMaxTac[i];
      if IsDefined(e) && IsDefined(e.puppet) && !e.puppet.IsDead() && !ScriptedPuppet.IsDefeated(e.puppet) {
        let agent: ref<AttitudeAgent> = e.puppet.GetAttitudeAgent();
        if IsDefined(agent) && IsDefined(player.GetAttitudeAgent()) {
          agent.SetAttitudeTowards(player.GetAttitudeAgent(), EAIAttitude.AIA_Hostile);
        }
        TargetTrackingExtension.InjectThreat(e.puppet, player, 1.0);
        NPCStatesComponent.AlertPuppet(e.puppet);
      }
      i += 1;
    }
    this.EngageOzobInApartmentRaid(this.GetGameInstance(), player);
  }

  private const func CountAliveAptRaidMaxTac() -> Int32 {
    let count: Int32 = 0;
    let i: Int32 = 0;
    while i < ArraySize(this.m_aptRaidMaxTac) {
      let e: ref<EdgerunnersWaveEnemy> = this.m_aptRaidMaxTac[i];
      if IsDefined(e) && IsDefined(e.puppet) && !e.puppet.IsDead() && !ScriptedPuppet.IsDefeated(e.puppet) {
        count += 1;
      }
      i += 1;
    }
    return count;
  }

  public func CleanupApartmentRaidEncounter() -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(this.GetGameInstance());
    let i: Int32 = 0;
    while i < ArraySize(this.m_pendingAptRaidRequests) {
      if IsDefined(pss) && IsDefined(this.m_pendingAptRaidRequests[i]) {
        pss.CancelSpawnRequest(this.m_pendingAptRaidRequests[i].requestID);
      }
      i += 1;
    }
    ArrayClear(this.m_pendingAptRaidRequests);

    let j: Int32 = 0;
    while j < ArraySize(this.m_aptRaidMaxTac) {
      let e: ref<EdgerunnersWaveEnemy> = this.m_aptRaidMaxTac[j];
      if IsDefined(pss) && IsDefined(e) && EntityID.IsDefined(e.entityID)
        && IsDefined(e.puppet) && !e.puppet.IsDead() && !ScriptedPuppet.IsDefeated(e.puppet) {
        pss.RequestDespawn(e.entityID);
      }
      j += 1;
    }
    ArrayClear(this.m_aptRaidMaxTac);

    this.m_aptRaidPending = false;
    this.m_aptRaidIsOzobTriggered = false;
    this.m_aptRaidApartmentIdx = -1;
    this.m_aptRaidTriggerTime = 0.0;
    this.m_aptRaidActive = false;
    this.m_aptRaidCombatRefreshTicks = 0;
    this.m_ozobAptRaidPromoted = false;
  }

  public func ApplyAptMaxTacToggle(gi: GameInstance, disabled: Bool) -> Void {
    if !disabled || this.m_aptRaidIsOzobTriggered {
      return;
    }
    let wasActive: Bool = this.m_aptRaidActive;
    this.CleanupApartmentRaidEncounter();
    if wasActive && GameInstance.IsValid(gi) {
      let prevSys: ref<PreventionSystem> = GameInstance.GetScriptableSystemsContainer(gi).Get(n"PreventionSystem") as PreventionSystem;
      if IsDefined(prevSys) {
        let req: ref<PreventionForceDeescalateRequest> = new PreventionForceDeescalateRequest();
        req.telemetryInfo = "EdgerunnersCfgRaidCancel";
        prevSys.QueueRequest(req);
      }
    }
  }

  // ===========================================================================
  // Corpo Plaza 4-Elite Arasaka Ninja Swap (When Smasher Already Defeated)
  // ===========================================================================

  private const func ComputeFaceEulerAngles(fromPos: Vector4, toPos: Vector4) -> EulerAngles {
    let dir: Vector4 = toPos - fromPos;
    dir.Z = 0.0;
    dir.W = 0.0;
    let rot: EulerAngles;
    if Vector4.LengthSquared(dir) > 0.0001 {
      rot = Vector4.ToRotation(dir);
      rot.Pitch = 0.0;
      rot.Roll = 0.0;
    }
    return rot;
  }

  private func SpawnCorpoPlazaEliteNinjas(vPos: Vector4, vForward: Vector4, vRight: Vector4, faceTarget: Vector4) -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    if !IsDefined(pss) {
      return;
    }
    let mantisRec: TweakDBID = t"Character.Edgerunners2076_MikoshiNinja_Mantis";
    if !IsDefined(TweakDBInterface.GetCharacterRecord(mantisRec)) {
      mantisRec = t"Character.arasaka_ninja_fmelee3_mantis_ma_elite";
    }
    let katanaRec: TweakDBID = t"Character.Edgerunners2076_MikoshiNinja_Katana";
    if !IsDefined(TweakDBInterface.GetCharacterRecord(katanaRec)) {
      katanaRec = t"Character.arasaka_ninja_fmelee3_katana_wa_elite";
    }

    let records: array<TweakDBID>;
    ArrayPush(records, mantisRec);
    ArrayPush(records, katanaRec);
    ArrayPush(records, mantisRec);
    ArrayPush(records, katanaRec);

    let fwdOffsets: array<Float>;
    ArrayPush(fwdOffsets, 18.0);
    ArrayPush(fwdOffsets, 20.0);
    ArrayPush(fwdOffsets, 21.0);
    ArrayPush(fwdOffsets, 19.0);

    let rightOffsets: array<Float>;
    ArrayPush(rightOffsets, -6.0);
    ArrayPush(rightOffsets, -2.0);
    ArrayPush(rightOffsets, 2.5);
    ArrayPush(rightOffsets, 6.5);

    let i: Int32 = 0;
    while i < 4 {
      let spawnPos: Vector4 = this.OffsetGroundPos(vPos, vForward, vRight, fwdOffsets[i], rightOffsets[i]);
      let rot: EulerAngles = this.ComputeFaceEulerAngles(spawnPos, faceTarget);
      let xform: WorldTransform;
      WorldTransform.SetPosition(xform, spawnPos);
      WorldTransform.SetOrientationEuler(xform, rot);
      let reqID: Uint32 = pss.RequestUnitSpawn(records[i], xform);
      if reqID != 0u {
        let p: ref<EdgerunnersPendingWaveSpawn> = new EdgerunnersPendingWaveSpawn();
        p.requestID = reqID;
        p.targetPos = spawnPos;
        p.targetRot = rot;
        p.hasTargetTransform = true;
        ArrayPush(this.m_pendingCorpoNinjaRequests, p);
      }
      i += 1;
    }
  }

  private func TryHandleCorpoPlazaNinjaSpawnFinished(requestResult: SpawnRequestResult) -> Bool {
    let idx: Int32 = -1;
    let i: Int32 = 0;
    while i < ArraySize(this.m_pendingCorpoNinjaRequests) {
      if IsDefined(this.m_pendingCorpoNinjaRequests[i]) && this.m_pendingCorpoNinjaRequests[i].requestID == requestResult.requestID {
        idx = i;
        break;
      }
      i += 1;
    }
    if idx < 0 {
      return false;
    }
    let pending: ref<EdgerunnersPendingWaveSpawn> = this.m_pendingCorpoNinjaRequests[idx];
    ArrayErase(this.m_pendingCorpoNinjaRequests, idx);
    if !requestResult.success {
      return true;
    }
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(gi);
    let j: Int32 = 0;
    while j < ArraySize(requestResult.spawnedObjects) {
      let npc: ref<NPCPuppet> = requestResult.spawnedObjects[j] as NPCPuppet;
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
        ArrayPush(this.m_corpoPlazaNinjas, rec);
        this.m_corpoPlazaNinjasSpawnedCount += 1;
      }
      j += 1;
    }
    this.CrossEngageEnemiesAndAllies();
    return true;
  }

  private const func CountAliveCorpoPlazaNinjas() -> Int32 {
    let count: Int32 = 0;
    let i: Int32 = 0;
    while i < ArraySize(this.m_corpoPlazaNinjas) {
      let e: ref<EdgerunnersWaveEnemy> = this.m_corpoPlazaNinjas[i];
      if IsDefined(e) && IsDefined(e.puppet) && !e.puppet.IsDead() && !ScriptedPuppet.IsDefeated(e.puppet) {
        count += 1;
      }
      i += 1;
    }
    return count;
  }

  private func CleanupCorpoPlazaNinjas() -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(this.GetGameInstance());
    let i: Int32 = 0;
    while i < ArraySize(this.m_pendingCorpoNinjaRequests) {
      if IsDefined(pss) && IsDefined(this.m_pendingCorpoNinjaRequests[i]) {
        pss.CancelSpawnRequest(this.m_pendingCorpoNinjaRequests[i].requestID);
      }
      i += 1;
    }
    ArrayClear(this.m_pendingCorpoNinjaRequests);
    let j: Int32 = 0;
    while j < ArraySize(this.m_corpoPlazaNinjas) {
      let e: ref<EdgerunnersWaveEnemy> = this.m_corpoPlazaNinjas[j];
      if IsDefined(pss) && IsDefined(e) && EntityID.IsDefined(e.entityID)
        && IsDefined(e.puppet) && !e.puppet.IsDead() && !ScriptedPuppet.IsDefeated(e.puppet) {
        pss.RequestDespawn(e.entityID);
      }
      j += 1;
    }
    ArrayClear(this.m_corpoPlazaNinjas);
    this.m_corpoPlazaNinjasSpawnedCount = 0;
  }

  // ===========================================================================
  // Watson / Little China 6-Scav Ambush (After 9 INT Kiwi Shard Inspection)
  // ===========================================================================

  private func TickWatsonScavAmbush(vPos: Vector4, player: ref<GameObject>, qs: ref<QuestsSystem>, stateSys: ref<EdgerunnersStateSystem>, fb: ref<EdgerunnersFeedbackSystem>) -> Bool {
    if !IsDefined(qs)
      || qs.GetFact(EdgerunnersFacts.HoneypotExposed()) != 1
      || qs.GetFact(EdgerunnersFacts.ScavTestDone()) == 1
      || qs.GetFact(EdgerunnersFacts.PostTestKiwiApologySent()) == 1
      || qs.GetFact(EdgerunnersFacts.CorpoPlazaResolved()) == 1 {
      if this.m_actWaypointKind == 5 {
        this.UnregisterActWaypointMappin();
      }
      if this.m_scavAmbushSpawned || this.m_scavAmbushActive {
        this.CleanupWatsonScavAmbush();
      }
      return false;
    }

    let anchor: Vector4 = EdgerunnersConfig.WatsonScavAmbushAnchorPosition();
    let dist: Float = Vector4.Distance2D(vPos, anchor);

    if this.m_scavAmbushSpawned && dist > EdgerunnersConfig.WatsonScavAmbushDespawnRadius() {
      this.CleanupWatsonScavAmbush();
      return true;
    }

    if !this.m_scavAmbushSpawned && dist <= EdgerunnersConfig.WatsonScavAmbushSpawnRadius() {
      this.SpawnWatsonScavAmbush(anchor, vPos);
      return true;
    }

    if this.m_scavAmbushActive {
      this.m_scavCombatRefreshTicks += 1;
      if this.m_scavCombatRefreshTicks >= 4 {
        this.m_scavCombatRefreshTicks = 0;
        this.RefreshScavAmbushCombat(player);
      }
      if this.m_scavAmbushSpawnedCount > 0
        && ArraySize(this.m_pendingScavRequests) == 0
        && this.CountAliveScavAmbushEnemies() == 0 {
        this.m_scavAmbushActive = false;
        this.m_scavAmbushSpawned = false;
        qs.SetFact(EdgerunnersFacts.ScavTestDone(), 1);
        this.ArmPostTestOneDayDelay();
        if this.m_actWaypointKind == 5 {
          this.UnregisterActWaypointMappin();
        }
        this.RefreshWorldProgressionWatches();
        this.SyncEdgerunnersJournalStage();
        this.SyncHudTrackerIfChanged();
        FTLog("[Edgerunners2076] Watson 6-Scav VR headset pickup cleared -> edgerunners_scav_test_done=1, armed 3-hour delay.");
      }
    }
    return true;
  }

  private func SpawnWatsonScavAmbush(anchor: Vector4, faceTarget: Vector4) -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    if !IsDefined(pss) {
      return;
    }
    this.CleanupWatsonScavAmbush();
    this.m_scavAmbushSpawned = true;
    this.m_scavAmbushActive = true;

    let records: array<TweakDBID>;
    ArrayPush(records, t"Character.scavenger_grunt2_ranged2_copperhead_ma");
    ArrayPush(records, t"Character.scavenger_grunt2_ranged2_pulsar_wa");
    ArrayPush(records, t"Character.scavenger_grunt1_melee1_pipe_ma");
    ArrayPush(records, t"Character.scavenger_grunt2_ranged2_copperhead_ma");
    ArrayPush(records, t"Character.scavenger_grunt2_ranged2_pulsar_wa");
    ArrayPush(records, t"Character.scavenger_grunt1_melee1_pipe_ma");

    let dx: array<Float>;
    ArrayPush(dx, -4.5); ArrayPush(dx, -2.0); ArrayPush(dx, 1.0);
    ArrayPush(dx, 3.5); ArrayPush(dx, -3.0); ArrayPush(dx, 2.5);
    let dy: array<Float>;
    ArrayPush(dy, -3.5); ArrayPush(dy, 2.5); ArrayPush(dy, -2.0);
    ArrayPush(dy, 3.0); ArrayPush(dy, 0.5); ArrayPush(dy, -4.5);

    let i: Int32 = 0;
    while i < 6 {
      let spawnPos: Vector4;
      spawnPos.X = anchor.X + dx[i];
      spawnPos.Y = anchor.Y + dy[i];
      spawnPos.Z = this.ProbeGroundZ(spawnPos.X, spawnPos.Y, anchor.Z);
      spawnPos.W = 1.0;
      let rot: EulerAngles = this.ComputeFaceEulerAngles(spawnPos, faceTarget);
      let xform: WorldTransform;
      WorldTransform.SetPosition(xform, spawnPos);
      WorldTransform.SetOrientationEuler(xform, rot);
      let reqID: Uint32 = pss.RequestUnitSpawn(records[i], xform);
      if reqID != 0u {
        let p: ref<EdgerunnersPendingWaveSpawn> = new EdgerunnersPendingWaveSpawn();
        p.requestID = reqID;
        p.targetPos = spawnPos;
        p.targetRot = rot;
        p.hasTargetTransform = true;
        ArrayPush(this.m_pendingScavRequests, p);
      }
      i += 1;
    }
  }

  private func TryHandleScavAmbushSpawnFinished(requestResult: SpawnRequestResult) -> Bool {
    let idx: Int32 = -1;
    let i: Int32 = 0;
    while i < ArraySize(this.m_pendingScavRequests) {
      if IsDefined(this.m_pendingScavRequests[i]) && this.m_pendingScavRequests[i].requestID == requestResult.requestID {
        idx = i;
        break;
      }
      i += 1;
    }
    if idx < 0 {
      return false;
    }
    let pending: ref<EdgerunnersPendingWaveSpawn> = this.m_pendingScavRequests[idx];
    ArrayErase(this.m_pendingScavRequests, idx);
    if !requestResult.success {
      return true;
    }
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(gi);
    let j: Int32 = 0;
    while j < ArraySize(requestResult.spawnedObjects) {
      let npc: ref<NPCPuppet> = requestResult.spawnedObjects[j] as NPCPuppet;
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
        if IsDefined(player) {
          TargetTrackingExtension.InjectThreat(npc, player, 1.0);
          NPCStatesComponent.AlertPuppet(npc);
        }
        let rec: ref<EdgerunnersWaveEnemy> = new EdgerunnersWaveEnemy();
        rec.entityID = npc.GetEntityID();
        rec.puppet = npc;
        ArrayPush(this.m_scavAmbushEnemies, rec);
        this.m_scavAmbushSpawnedCount += 1;
      }
      j += 1;
    }
    return true;
  }

  private func RefreshScavAmbushCombat(player: ref<GameObject>) -> Void {
    if !IsDefined(player) {
      return;
    }
    let i: Int32 = 0;
    while i < ArraySize(this.m_scavAmbushEnemies) {
      let e: ref<EdgerunnersWaveEnemy> = this.m_scavAmbushEnemies[i];
      if IsDefined(e) && IsDefined(e.puppet) && !e.puppet.IsDead() && !ScriptedPuppet.IsDefeated(e.puppet) {
        let agent: ref<AttitudeAgent> = e.puppet.GetAttitudeAgent();
        if IsDefined(agent) && IsDefined(player.GetAttitudeAgent()) {
          agent.SetAttitudeTowards(player.GetAttitudeAgent(), EAIAttitude.AIA_Hostile);
        }
        TargetTrackingExtension.InjectThreat(e.puppet, player, 1.0);
        NPCStatesComponent.AlertPuppet(e.puppet);
      }
      i += 1;
    }
  }

  private const func CountAliveScavAmbushEnemies() -> Int32 {
    let count: Int32 = 0;
    let i: Int32 = 0;
    while i < ArraySize(this.m_scavAmbushEnemies) {
      let e: ref<EdgerunnersWaveEnemy> = this.m_scavAmbushEnemies[i];
      if IsDefined(e) && IsDefined(e.puppet) && !e.puppet.IsDead() && !ScriptedPuppet.IsDefeated(e.puppet) {
        count += 1;
      }
      i += 1;
    }
    return count;
  }

  private func CleanupWatsonScavAmbush() -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(this.GetGameInstance());
    let i: Int32 = 0;
    while i < ArraySize(this.m_pendingScavRequests) {
      if IsDefined(pss) && IsDefined(this.m_pendingScavRequests[i]) {
        pss.CancelSpawnRequest(this.m_pendingScavRequests[i].requestID);
      }
      i += 1;
    }
    ArrayClear(this.m_pendingScavRequests);
    let j: Int32 = 0;
    while j < ArraySize(this.m_scavAmbushEnemies) {
      let e: ref<EdgerunnersWaveEnemy> = this.m_scavAmbushEnemies[j];
      if IsDefined(pss) && IsDefined(e) && EntityID.IsDefined(e.entityID)
        && IsDefined(e.puppet) && !e.puppet.IsDead() && !ScriptedPuppet.IsDefeated(e.puppet) {
        pss.RequestDespawn(e.entityID);
      }
      j += 1;
    }
    ArrayClear(this.m_scavAmbushEnemies);
    this.m_scavAmbushSpawned = false;
    this.m_scavAmbushActive = false;
    this.m_scavAmbushSpawnedCount = 0;
    this.m_scavCombatRefreshTicks = 0;
  }

  // ===========================================================================
  // 1 In-Game Day Post-Test Delay -> Panam Gate (-10s) -> Kiwi Apology + 4 Objs
  // ===========================================================================

  public func ArmPostTestOneDayDelay() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let ts: ref<TimeSystem> = GameInstance.GetTimeSystem(gi);
    if !IsDefined(qs) || !IsDefined(ts) {
      return;
    }
    if qs.GetFact(EdgerunnersFacts.PostTestKiwiApologySent()) == 1
      || qs.GetFact(EdgerunnersFacts.PostTestWaitActive()) == 1 {
      return;
    }
    let now: GameTime = ts.GetGameTime();
    let totalSec: Int32 = GameTime.Hours(now) * 3600 + GameTime.Minutes(now) * 60 + GameTime.Seconds(now) + EdgerunnersConfig.PostTestDelayHours() * 3600;
    let targetDay: Int32 = GameTime.Days(now) + (totalSec / 86400);
    let targetSec: Int32 = totalSec % 86400;
    qs.SetFact(EdgerunnersFacts.PostTestWaitActive(), 1);
    qs.SetFact(EdgerunnersFacts.PostTestTargetDay(), targetDay);
    qs.SetFact(EdgerunnersFacts.PostTestTargetSec(), targetSec);
    qs.SetFact(EdgerunnersFacts.PostTestPanamSent(), 0);
    qs.SetFact(EdgerunnersFacts.PostTestKiwiApologySent(), 0);
    this.EnsureMonitorRunning();
    FTLog(s"[Edgerunners2076] ArmPostTestOneDayDelay: armed 3-game-hour timer until day=\(targetDay) sec=\(targetSec).");
  }

  private func TickPostTestDelay(gi: GameInstance, qs: ref<QuestsSystem>, stateSys: ref<EdgerunnersStateSystem>) -> Bool {
    if !IsDefined(qs) {
      return false;
    }
    if qs.GetFact(EdgerunnersFacts.PostTestKiwiApologySent()) == 1 {
      return false;
    }
    if qs.GetFact(EdgerunnersFacts.PostTestWaitActive()) == 0 {
      // Reload-safety: if Panam SMS was already sent before a save/load, finish firing Kiwi's SMS.
      if qs.GetFact(EdgerunnersFacts.PostTestPanamSent()) == 1 {
        if this.m_postTestKiwiDelayID == GetInvalidDelayID() {
          this.SchedulePostTestPanamToKiwiDelay();
        }
        return true;
      }
      return false;
    }

    let ts: ref<TimeSystem> = GameInstance.GetTimeSystem(gi);
    if !IsDefined(ts) {
      return true;
    }
    let targetDay: Int32 = qs.GetFact(EdgerunnersFacts.PostTestTargetDay());
    let targetSec: Int32 = qs.GetFact(EdgerunnersFacts.PostTestTargetSec());
    let now: GameTime = ts.GetGameTime();
    let nowDay: Int32 = GameTime.Days(now);
    let nowSec: Int32 = GameTime.Hours(now) * 3600 + GameTime.Minutes(now) * 60 + GameTime.Seconds(now);
    if nowDay < targetDay || (nowDay == targetDay && nowSec < targetSec) {
      return true;
    }

    // 1 in-game day has elapsed!
    let panamEligible: Bool = qs.GetFact(EdgerunnersFacts.PanamDead()) == 0
      && (qs.GetFact(n"q103_active") >= 1 || qs.GetFact(n"q103_done") >= 1);

    if panamEligible && qs.GetFact(EdgerunnersFacts.PostTestPanamSent()) == 0 {
      this.SendNativePhoneSms(
        "contacts/panam",
        "contacts/panam/edgerunners_panam_badlands",
        "contacts/panam/edgerunners_panam_badlands/msg_panam_badlands_drinks"
      );
      qs.SetFact(EdgerunnersFacts.PanamDrinksSmsSent(), 1);
      qs.SetFact(EdgerunnersFacts.PostTestPanamSent(), 1);
      qs.SetFact(EdgerunnersFacts.PanamMotelHangoutActive(), 1);
      qs.SetFact(EdgerunnersFacts.PostTestWaitActive(), 0);
      this.SchedulePostTestPanamToKiwiDelay();
      FTLog("[Edgerunners2076] TickPostTestDelay: Panam eligible -> sent Sunset Motel hangout SMS; Kiwi apology SMS in 10.0s.");
      return true;
    }

    if !panamEligible {
      qs.SetFact(EdgerunnersFacts.PanamMotelHangoutActive(), 0);
      qs.SetFact(EdgerunnersFacts.PostTestWaitActive(), 0);
      this.FireKiwiApologyAndFourObjectives();
      FTLog("[Edgerunners2076] TickPostTestDelay: Panam ineligible -> skipped Panam SMS and fired Kiwi apology + 4 optional objectives.");
      return false;
    }

    if this.m_postTestKiwiDelayID == GetInvalidDelayID() {
      this.SchedulePostTestPanamToKiwiDelay();
    }
    return true;
  }

  private func SchedulePostTestPanamToKiwiDelay() -> Void {
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
    this.CancelPostTestKiwiDelay();
    if IsDefined(ds) {
      this.m_postTestKiwiDelayID = ds.DelayCallback(
        EdgerunnersPostTestKiwiDelayCallback.Create(this),
        EdgerunnersConfig.PostTestPanamToKiwiDelaySec(),
        false
      );
    } else {
      this.OnPostTestPanamToKiwiDelayFired();
    }
  }

  public func OnPostTestPanamToKiwiDelayFired() -> Void {
    this.m_postTestKiwiDelayID = GetInvalidDelayID();
    this.FireKiwiApologyAndFourObjectives();
  }

  private func CancelPostTestKiwiDelay() -> Void {
    if this.m_postTestKiwiDelayID != GetInvalidDelayID() {
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
      if IsDefined(ds) {
        ds.CancelCallback(this.m_postTestKiwiDelayID);
      }
      this.m_postTestKiwiDelayID = GetInvalidDelayID();
    }
  }

  public func FireKiwiApologyAndFourObjectives() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if !IsDefined(qs) || qs.GetFact(EdgerunnersFacts.PostTestKiwiApologySent()) == 1 {
      return;
    }
    qs.SetFact(EdgerunnersFacts.PostTestKiwiApologySent(), 1);
    qs.SetFact(EdgerunnersFacts.PostTestWaitActive(), 0);

    this.SendNativePhoneSms(
      "contacts/edgerunners_kiwi",
      "contacts/edgerunners_kiwi/kiwi_thread",
      "contacts/edgerunners_kiwi/kiwi_thread/msg_kiwi_apology_sos"
    );

    if IsDefined(stateSys) {
      stateSys.MarkDavidQuestStarted();
      if qs.GetFact(EdgerunnersFacts.DavidCountdownStarted()) == 0 {
        stateSys.StartDavidCountdown();
      }
      if qs.GetFact(EdgerunnersFacts.FaradaySmsTimerStarted()) == 0 {
        stateSys.StartFaradaySmsCountdown();
      }
      if qs.GetFact(EdgerunnersFacts.KiwiDead()) == 0
        && qs.GetFact(EdgerunnersFacts.KiwiSaved()) == 0
        && qs.GetFact(EdgerunnersFacts.KiwiTrackerAccepted()) == 0
        && qs.GetFact(EdgerunnersFacts.KiwiTrackerDeclined()) == 0 {
        stateSys.RecordKiwiGasStationActive();
        if qs.GetFact(EdgerunnersFacts.KiwiCountdownStarted()) == 0 {
          stateSys.StartKiwiCountdown();
        }
        this.RegisterGasStationDumpsterMappin();
      }
    }

    if EdgerunnersConfig.ShowTempImmunoblockerMarker() && qs.GetFact(EdgerunnersFacts.OverridePickedUp()) == 0 {
      this.m_containerPos = EdgerunnersConfig.BadlandsContainerPosition();
      this.m_hasContainerPos = true;
      this.RegisterOptionalLootMappin();
    }
    this.RegisterActWaypointMappin(2, "Corpo Plaza", EdgerunnersConfig.CorpoPlazaCenterPosition());
    if IsDefined(stateSys) {
      stateSys.EnsurePreEncounterCountdownsArmed();
    }
    this.SyncEdgerunnersJournalStage();
    this.SyncHudTrackerIfChanged();
    this.EnsureMonitorRunning();
    FTLog("[Edgerunners2076] FireKiwiApologyAndFourObjectives: sent Kiwi apology SMS and armed all 4 optional objectives + unchanged countdowns.");
  }

  // ===========================================================================
  // Sunset Motel Ozob Massive Sandwich Rig (ArchiveXL Entity + Native Fall)
  // ===========================================================================

  private func ResolveSunsetMotelSandwichEntity() -> ref<Entity> {
    let gi: GameInstance = this.GetGameInstance();
    let emptyNames: array<CName>;
    let entRef: EntityReference = CreateEntityReference(EdgerunnersConfig.SunsetMotelSandwichNodeRef(), emptyNames);
    let globalRef: GlobalNodeRef = ResolveNodeRef(entRef.reference, Cast<GlobalNodeRef>(GlobalNodeID.GetRoot()));
    if !GlobalNodeRef.IsDefined(globalRef) {
      return null;
    }
    return GameInstance.FindEntityByID(gi, Cast<EntityID>(globalRef));
  }

  private func SetSunsetMotelSandwichVisible(visible: Bool) -> Void {
    let ent: ref<Entity> = this.ResolveSunsetMotelSandwichEntity();
    if !IsDefined(ent) {
      return;
    }
    let c1: ref<IComponent> = ent.FindComponentByName(n"sandwich1");
    if IsDefined(c1) { c1.Toggle(visible); }
    let c2: ref<IComponent> = ent.FindComponentByName(n"sandwich2");
    if IsDefined(c2) { c2.Toggle(visible); }
    let c3: ref<IComponent> = ent.FindComponentByName(n"sandwich3");
    if IsDefined(c3) { c3.Toggle(visible); }
  }

  private func TriggerSunsetMotelSandwichFall() -> Void {
    if this.m_motelSandwichDropped {
      return;
    }
    let ent: ref<Entity> = this.ResolveSunsetMotelSandwichEntity();
    if !IsDefined(ent) {
      return;
    }
    let resetEvt: ref<gameTransformAnimationResetEvent> = new gameTransformAnimationResetEvent();
    resetEvt.animationName = n"fall";
    ent.QueueEvent(resetEvt);
    let playEvt: ref<gameTransformAnimationPlayEvent> = new gameTransformAnimationPlayEvent();
    playEvt.animationName = n"fall";
    playEvt.timeScale = 1.0;
    playEvt.looping = false;
    playEvt.timesPlayed = 1u;
    playEvt.useEntitySetup = false;
    ent.QueueEvent(playEvt);
    this.m_motelSandwichDropped = true;
    let fbSand: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(this.GetGameInstance());
    if IsDefined(fbSand) {
      fbSand.PlayVoiceLine("Ozob", n"Edgerunners2076_VO_ozob_001", "Whoa! Hey, V—aw, damn it, my sandwich!", n"mus_custom_radio_user_friendly", 4.0);
    }
    FTLog("[Edgerunners2076] TriggerSunsetMotelSandwichFall: queued native reset + 'fall' animation on #edgerunners_ozob_sandwich.");
  }

  public func OnOzobAptSandwichAttachTick() -> Void {
    if !this.m_ozobAptSandwichArmed || this.m_ozobAptSandwichDropped || this.m_ozobAptSandwichAttached {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(gi);
    if !IsDefined(castSys) || !IsDefined(ts) {
      return;
    }
    let ozob: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Ozob);
    if !IsDefined(ozob) || !ozob.IsAttached() || ozob.IsDead() || ScriptedPuppet.IsDefeated(ozob) {
      if this.m_ozobAptSandwichAttachRetries < 8 {
        this.m_ozobAptSandwichAttachRetries += 1;
        let dsRetry: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
        if IsDefined(dsRetry) {
          dsRetry.DelayCallback(EdgerunnersOzobAptSandwichCallback.Create(this), 0.35, false);
        }
      }
      return;
    }
    let slotLeft: TweakDBID = t"AttachmentSlots.WeaponLeft";
    let existingInSlot: wref<ItemObject> = ts.GetItemInSlot(ozob, slotLeft);
    if IsDefined(existingInSlot) && ItemID.GetTDBID(existingInSlot.GetItemID()) == t"Items.Edgerunners2076_OzobSandwichBig" {
      this.m_ozobAptSandwichAttached = true;
      FTLog("[Edgerunners2076] OnOzobAptSandwichAttachTick: confirmed Items.Edgerunners2076_OzobSandwichBig mounted in Ozob WeaponLeft.");
      return;
    }
    if ts.IsSlotSpawningAnyItem(ozob, slotLeft) {
      if this.m_ozobAptSandwichAttachRetries < 8 {
        this.m_ozobAptSandwichAttachRetries += 1;
        let dsSpawning: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
        if IsDefined(dsSpawning) {
          dsSpawning.DelayCallback(EdgerunnersOzobAptSandwichCallback.Create(this), 0.35, false);
        }
      }
      FTLog(s"[Edgerunners2076] OnOzobAptSandwichAttachTick: WeaponLeft already spawning (retry=\(this.m_ozobAptSandwichAttachRetries)).");
      return;
    }
    let bigTdbid: TweakDBID = t"Items.Edgerunners2076_OzobSandwichBig";
    let existingData: wref<gameItemData> = ts.GetItemDataByTDBID(ozob, bigTdbid);
    let bigID: ItemID;
    if IsDefined(existingData) {
      bigID = existingData.GetID();
    } else {
      bigID = ItemID.FromTDBID(bigTdbid);
      ts.GiveItem(ozob, bigID, 1);
      let createdData: wref<gameItemData> = ts.GetItemDataByTDBID(ozob, bigTdbid);
      if IsDefined(createdData) {
        bigID = createdData.GetID();
      }
    }
    let hasItem: Bool = ts.HasItem(ozob, bigID);
    let canPlace: Bool = ts.CanPlaceItemInSlot(ozob, slotLeft, bigID);
    let addOk: Bool = ts.AddItemToSlot(ozob, slotLeft, bigID, true, null, ERenderingPlane.RPl_Scene, false, true);
    let spawningNow: Bool = ts.IsSlotSpawningAnyItem(ozob, slotLeft);
    let nowInSlot: wref<ItemObject> = ts.GetItemInSlot(ozob, slotLeft);
    FTLog(s"[Edgerunners2076] OnOzobAptSandwichAttachTick: canPlace=\(canPlace) hasItem=\(hasItem) addOk=\(addOk) spawning=\(spawningNow) inSlotDefined=\(IsDefined(nowInSlot)) retry=\(this.m_ozobAptSandwichAttachRetries).");
    if IsDefined(nowInSlot) {
      this.m_ozobAptSandwichAttached = true;
    } else if this.m_ozobAptSandwichAttachRetries < 8 {
      this.m_ozobAptSandwichAttachRetries += 1;
      let dsWaitSlot: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
      if IsDefined(dsWaitSlot) {
        dsWaitSlot.DelayCallback(EdgerunnersOzobAptSandwichCallback.Create(this), 0.35, false);
      }
    }
  }

  private func DropOzobApartmentBigSandwich(gi: GameInstance, ozob: ref<NPCPuppet>, fb: ref<EdgerunnersFeedbackSystem>) -> Void {
    if this.m_ozobAptSandwichDropped || !IsDefined(ozob) || ozob.IsDead() {
      return;
    }
    let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(gi);
    let tf: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(gi);
    if !IsDefined(ts) {
      return;
    }
    let slotLeft: TweakDBID = t"AttachmentSlots.WeaponLeft";
    let heldItem: wref<ItemObject> = ts.GetItemInSlot(ozob, slotLeft);
    if !IsDefined(heldItem) {
      // Slot item has not finished streaming/attaching yet; do NOT latch dropped=true so next tick retries cleanly.
      return;
    }
    this.m_ozobAptSandwichDropped = true;
    this.m_ozobAptSandwichArmed = false;
    this.m_ozobAptSandwichAttached = false;
    let dropItemID: ItemID = heldItem.GetItemID();
    let oPos: Vector4 = ozob.GetWorldPosition() + ozob.GetWorldForward() * 0.45;
    let floorZ: Float = this.ProbeIndoorGroundZ(oPos.X, oPos.Y, oPos.Z);
    let floorPos: Vector4;
    floorPos.X = oPos.X;
    floorPos.Y = oPos.Y;
    floorPos.Z = floorZ + 0.03;
    floorPos.W = 1.0;
    this.m_lastOzobSandwichDropPos = floorPos;
    this.m_lastOzobSandwichDropZ = floorPos.Z;
    this.m_lastOzobSandwichDropID = heldItem.GetEntityID();
    ts.RemoveItemFromSlot(ozob, slotLeft, true, false, false);
    let lm: ref<LootManager> = GameInstance.GetLootManager(gi);
    if IsDefined(lm) {
      let dropQuat: Quaternion = ozob.GetWorldOrientation();
      // Patch 2.51: LootManager.SpawnItemDrop spawns the persistent 3D world item even while returning false.
      lm.SpawnItemDrop(ozob, dropItemID, floorPos, dropQuat);
    }
    ts.RemoveItem(ozob, dropItemID, 1);
    FTLog(s"[Edgerunners2076] DropOzobApartmentBigSandwich: SpawnItemDrop at (\(floorPos.X), \(floorPos.Y), \(floorPos.Z)).");
    if IsDefined(fb) {
      fb.PlayVoiceLine("Ozob", n"Edgerunners2076_VO_ozob_001", "Whoa! Hey, V—aw, damn it, my sandwich!", n"mus_custom_radio_user_friendly", 4.0);
    }
  }

  private const func IsCorpoPlazaComplete(qs: ref<QuestsSystem>) -> Bool {
    return IsDefined(qs)
      && (qs.GetFact(EdgerunnersFacts.CorpoPlazaResolved()) == 1
        || (qs.GetFact(EdgerunnersFacts.SmasherAttempted()) == 1 && qs.GetFact(EdgerunnersFacts.SmasherDefeated()) == 1));
  }

  private func TickSunsetMotelSandwichRig(vPos: Vector4, qs: ref<QuestsSystem>) -> Bool {
    if this.IsCorpoPlazaComplete(qs) {
      this.SetSunsetMotelSandwichVisible(false);
      return false;
    }
    let distMotel: Float = Vector4.Distance2D(vPos, EdgerunnersConfig.BadlandsSpawnPosition());
    if distMotel > 95.0 {
      return this.m_motelWave1Pending;
    }
    let hangoutActive: Bool = IsDefined(qs)
      && qs.GetFact(EdgerunnersFacts.PanamMotelHangoutActive()) == 1
      && qs.GetFact(EdgerunnersFacts.OzobDead()) == 0
      && qs.GetFact(n"mq025_ozob_exploded") == 0;
    if !hangoutActive {
      this.SetSunsetMotelSandwichVisible(false);
      return this.m_motelWave1Pending;
    }
    if this.m_motelHangoutSpawned {
      this.SetSunsetMotelSandwichVisible(true);
      if !this.m_motelSandwichDropped && distMotel <= EdgerunnersConfig.SunsetMotelOzobTriggerRadius() {
        this.TriggerSunsetMotelSandwichFall();
      }
    } else {
      this.SetSunsetMotelSandwichVisible(false);
    }
    return this.m_motelWave1Pending;
  }

  public func OnSunsetMotelWave1DelayFired() -> Void {
    this.m_motelWave1DelayID = GetInvalidDelayID();
    this.m_motelWave1Pending = false;
    if this.m_badlandsWave == 1 {
      this.SpawnBadlandsWave1Now(true);
      this.EnsureMonitorRunning();
    }
  }

  private func CancelSunsetMotelWave1Delay() -> Void {
    if this.m_motelWave1DelayID != GetInvalidDelayID() {
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
      if IsDefined(ds) {
        ds.CancelCallback(this.m_motelWave1DelayID);
      }
      this.m_motelWave1DelayID = GetInvalidDelayID();
    }
    this.m_motelWave1Pending = false;
  }

  // ===========================================================================
  // Corpo Plaza Falco + Lucy Getaway SUV, Hijack Fallback & Sunset Motel Transit
  // ===========================================================================

  public const func IsTrackedGetawaySuv(vehID: EntityID) -> Bool {
    return EntityID.IsDefined(vehID)
      && EntityID.IsDefined(this.m_getawaySuvID)
      && Equals(vehID, this.m_getawaySuvID);
  }

  public const func ShouldSuppressGetawaySuvEarlyInit(vehicleObject: ref<WheeledObject>) -> Bool {
    if !IsDefined(vehicleObject) {
      return false;
    }
    if this.IsTrackedGetawaySuv(vehicleObject.GetEntityID()) {
      return true;
    }
    return this.m_getawaySuvState == 1
      && vehicleObject.GetRecordID() == EdgerunnersConfig.GetawaySuvRecordID();
  }

  private const func IsPuppetReservedInGetawaySuv(npc: ref<NPCPuppet>) -> Bool {
    if !IsDefined(npc) || this.m_getawaySuvState < 1 || this.m_getawaySuvState > 4 {
      return false;
    }
    let npcID: EntityID = npc.GetEntityID();
    if (EntityID.IsDefined(this.m_getawayFalcoID) && Equals(npcID, this.m_getawayFalcoID))
      || (EntityID.IsDefined(this.m_getawayLucyID) && Equals(npcID, this.m_getawayLucyID)) {
      return true;
    }
    return false;
  }

  private func ApplyGetawaySeatedLock(npc: ref<NPCPuppet>) -> Void {
    if !IsDefined(npc) || npc.IsDead() {
      return;
    }
    let rmc: ref<ReactionManagerComponent> = npc.GetStimReactionComponent();
    if IsDefined(rmc) {
      rmc.EdgerunnersForceNoReactionPreset();
    }
    let aiComp: ref<AIHumanComponent> = npc.GetAIControllerComponent();
    if IsDefined(aiComp) {
      aiComp.SetBehaviorArgument(n"CombatTarget", ToVariant(null));
    }
    let ttc: ref<TargetTrackerComponent> = npc.GetTargetTrackerComponent();
    if IsDefined(ttc) {
      ttc.ClearThreats();
    }
    let agent: ref<AttitudeAgent> = npc.GetAttitudeAgent();
    if IsDefined(agent) {
      agent.SetAttitudeGroup(n"follower");
    }
    NPCPuppet.ChangeHighLevelState(npc, gamedataNPCHighLevelState.Relaxed);
  }

  private func SetGetawaySuvDoorsLocked(locked: Bool) -> Void {
    if !IsDefined(this.m_getawaySuv) || this.m_getawaySuv.IsDestroyed() {
      return;
    }
    let vps: ref<VehicleComponentPS> = this.m_getawaySuv.GetVehiclePS();
    if !IsDefined(vps) {
      return;
    }
    let doorState: VehicleDoorInteractionState = locked
      ? VehicleDoorInteractionState.Locked
      : VehicleDoorInteractionState.Available;
    vps.SetDoorInteractionState(EVehicleDoor.seat_front_left, doorState, "EdgerunnersGetawaySuv");
    vps.SetDoorInteractionState(EVehicleDoor.seat_front_right, doorState, "EdgerunnersGetawaySuv");
    vps.SetDoorInteractionState(EVehicleDoor.seat_back_left, doorState, "EdgerunnersGetawaySuv");
    vps.SetDoorInteractionState(EVehicleDoor.seat_back_right, doorState, "EdgerunnersGetawaySuv");
  }

  private func EnforceGetawaySeatedWatchdog(gi: GameInstance, castSys: ref<EdgerunnersCastSystem>, includeBackSeats: Bool) -> Bool {
    if !IsDefined(this.m_getawaySuv) || this.m_getawaySuv.IsDestroyed() || !IsDefined(castSys) {
      return false;
    }
    let driverSlot: MountingSlotId = VehicleComponent.GetDriverSlotID();
    let frontPassSlot: MountingSlotId = VehicleComponent.GetFrontPassengerSlotID();
    let backRightSlot: MountingSlotId = VehicleComponent.GetBackRightPassengerSlotID();
    let backLeftSlot: MountingSlotId = VehicleComponent.GetBackLeftPassengerSlotID();
    let driverRemounted: Bool = false;

    let falco: ref<NPCPuppet> = this.ResolveLiveFalcoPuppet(castSys);
    let lucy: ref<NPCPuppet> = this.ResolveLiveLucyPuppet(castSys);
    let driver: ref<NPCPuppet> = IsDefined(falco) ? falco : this.ResolveLiveGetawayDriver(castSys);

    if IsDefined(driver) && !driver.IsDead() && !ScriptedPuppet.IsDefeated(driver) {
      if !this.IsMountedInExactSlot(gi, driver, this.m_getawaySuvID, driverSlot.id) {
        this.ApplyGetawaySeatedLock(driver);
        if VehicleComponent.IsMountedToVehicle(gi, driver) {
          this.ForceHardUnmountPuppetFromVehicle(driver, this.m_getawaySuv);
        }
        this.ForceInstantMountSeat(driver, driverSlot.id);
        driverRemounted = true;
      }
    }
    if IsDefined(lucy) && !lucy.IsDead() && !ScriptedPuppet.IsDefeated(lucy) && lucy != driver {
      if !this.IsMountedInExactSlot(gi, lucy, this.m_getawaySuvID, frontPassSlot.id) {
        this.ApplyGetawaySeatedLock(lucy);
        if VehicleComponent.IsMountedToVehicle(gi, lucy) {
          this.ForceHardUnmountPuppetFromVehicle(lucy, this.m_getawaySuv);
        }
        this.ForceInstantMountSeat(lucy, frontPassSlot.id);
      }
    }
    if includeBackSeats && !this.m_getawayIsHijackedCar {
      let david: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.David);
      if IsDefined(david) && !david.IsDead() && !ScriptedPuppet.IsDefeated(david) && david != driver {
        if !this.IsMountedInExactSlot(gi, david, this.m_getawaySuvID, backRightSlot.id) {
          this.ApplyGetawaySeatedLock(david);
          if VehicleComponent.IsMountedToVehicle(gi, david) {
            this.ForceHardUnmountPuppetFromVehicle(david, this.m_getawaySuv);
          }
          this.ForceInstantMountSeat(david, backRightSlot.id);
        }
      }
      let rebecca: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Rebecca);
      if IsDefined(rebecca) && !rebecca.IsDead() && !ScriptedPuppet.IsDefeated(rebecca) && rebecca != driver {
        if !this.IsMountedInExactSlot(gi, rebecca, this.m_getawaySuvID, backLeftSlot.id) {
          this.ApplyGetawaySeatedLock(rebecca);
          if VehicleComponent.IsMountedToVehicle(gi, rebecca) {
            this.ForceHardUnmountPuppetFromVehicle(rebecca, this.m_getawaySuv);
          }
          this.ForceInstantMountSeat(rebecca, backLeftSlot.id);
        }
      }
    }
    return driverRemounted;
  }

  private const func IsPuppetMountedInGetawaySuv(gi: GameInstance, npc: ref<NPCPuppet>) -> Bool {
    if !IsDefined(npc) || !IsDefined(this.m_getawaySuv) || !VehicleComponent.IsMountedToVehicle(gi, npc) {
      return false;
    }
    let npcID: EntityID = npc.GetEntityID();
    if (EntityID.IsDefined(this.m_getawayFalcoID) && Equals(npcID, this.m_getawayFalcoID))
      || (EntityID.IsDefined(this.m_getawayLucyID) && Equals(npcID, this.m_getawayLucyID)) {
      return true;
    }
    let mf: ref<IMountingFacility> = GameInstance.GetMountingFacility(gi);
    if IsDefined(mf) {
      let info: MountingInfo = mf.GetMountingInfoSingleWithObjects(npc);
      if IMountingFacility.InfoIsComplete(info)
        && EntityID.IsDefined(this.m_getawaySuvID)
        && Equals(info.parentId, this.m_getawaySuvID) {
        return true;
      }
    }
    return false;
  }

  private func SpawnCorpoPlazaGetawaySuv() -> Void {
    if this.m_getawaySuvState != 0 {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if !IsDefined(pss) || !IsDefined(castSys) {
      return;
    }
    let passengers: array<TweakDBID>;
    let falcoAlive: Bool = !IsDefined(qs) || qs.GetFact(EdgerunnersFacts.FalcoDead()) == 0;
    let lucyAlive: Bool = IsDefined(stateSys) ? !stateSys.IsLucyDead() : (!IsDefined(qs) || qs.GetFact(EdgerunnersFacts.LucyDead()) == 0);
    if falcoAlive {
      ArrayPush(passengers, castSys.ResolveSpawnRecordID(EdgerunnersCastRole.Falco));
    }
    if lucyAlive {
      ArrayPush(passengers, castSys.ResolveSpawnRecordID(EdgerunnersCastRole.Lucy));
    }
    if ArraySize(passengers) == 0 {
      FTLog("[Edgerunners2076] SpawnCorpoPlazaGetawaySuv: both Falco and Lucy are dead; skipping SUV spawn.");
      return;
    }
    let vehRec: TweakDBID = EdgerunnersConfig.GetawaySuvRecordID();
    if !IsDefined(TweakDBInterface.GetVehicleRecord(vehRec)) {
      vehRec = t"Vehicle.v_standard3_chevalier_emperor";
    }

    let distRange: Vector2;
    distRange.X = 35.0;
    distRange.Y = 85.0;
    let strategy: ref<BaseStrategyRequest> = GetToPlayerFromAnywhereStrategyRequest.Create(distRange, 35.0);
    let reqID: Uint32 = pss.RequestChaseVehicle(vehRec, passengers, strategy);
    if reqID != 0u {
      this.m_getawaySuvState = 1;
      this.m_getawaySuvRequestID = reqID;
      this.m_getawayIsHijackedCar = false;
      this.m_getawayHijackAttempted = false;
      this.m_getawayWaypointIdx = 0;
      this.m_getawayPanicFallbackSent = false;
      this.m_getawayHardMountDone = false;
      this.m_getawayHardUnmountDone = false;
      this.m_getawayWalkDispatched = false;
      this.m_getawayStallTicks = 0;
      this.m_getawayStallCount = 0;
      this.m_getawaySeatsReleased = false;
      this.m_getawayJogDispatched = false;
      FTLog(s"[Edgerunners2076] SpawnCorpoPlazaGetawaySuv: RequestChaseVehicle issued (reqID=\(reqID), passengers=\(ArraySize(passengers))).");
    }
  }

  private func ForceHardUnmountPuppetFromVehicle(npc: ref<NPCPuppet>, veh: ref<VehicleObject>) -> Void {
    if !IsDefined(npc) || npc.IsDead() {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    if !VehicleComponent.IsMountedToVehicle(gi, npc) {
      return;
    }
    let ws: ref<WorkspotGameSystem> = GameInstance.GetWorkspotSystem(gi);
    if IsDefined(ws) {
      if IsDefined(veh) {
        ws.UnmountFromVehicle(veh, npc, true);
      }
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
  }

  private func IsMountedInExactSlot(gi: GameInstance, npc: ref<NPCPuppet>, vehID: EntityID, expectedSlot: CName) -> Bool {
    if !IsDefined(npc) || !VehicleComponent.IsMountedToVehicle(gi, npc) {
      return false;
    }
    let mf: ref<IMountingFacility> = GameInstance.GetMountingFacility(gi);
    if !IsDefined(mf) {
      return false;
    }
    let info: MountingInfo = mf.GetMountingInfoSingleWithObjects(npc);
    if !IMountingFacility.InfoIsComplete(info) {
      return false;
    }
    return Equals(info.parentId, vehID) && Equals(info.slotId.id, expectedSlot);
  }

  public func TryHandleGetawaySuvSpawnFinished(requestResult: SpawnRequestResult) -> Bool {
    if this.m_getawaySuvState != 1 || this.m_getawaySuvRequestID == 0u || requestResult.requestID != this.m_getawaySuvRequestID {
      return false;
    }
    this.m_getawaySuvRequestID = 0u;
    if !requestResult.success || ArraySize(requestResult.spawnedObjects) == 0 {
      this.m_getawaySuvState = 0;
      return true;
    }

    let gi: GameInstance = this.GetGameInstance();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let qsSpawn: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(gi);
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);

    let expectFalco: Bool = !IsDefined(qsSpawn) || qsSpawn.GetFact(EdgerunnersFacts.FalcoDead()) == 0;
    let expectLucy: Bool = IsDefined(stateSys) ? !stateSys.IsLucyDead() : (!IsDefined(qsSpawn) || qsSpawn.GetFact(EdgerunnersFacts.LucyDead()) == 0);
    let falcoRec: TweakDBID = IsDefined(castSys) ? castSys.ResolveSpawnRecordID(EdgerunnersCastRole.Falco) : t"";
    let lucyRec: TweakDBID = IsDefined(castSys) ? castSys.ResolveSpawnRecordID(EdgerunnersCastRole.Lucy) : t"";

    let spawnedVeh: ref<VehicleObject> = null;
    let spawnedFalco: ref<NPCPuppet> = null;
    let spawnedLucy: ref<NPCPuppet> = null;
    let unmatchedNpcs: array<ref<NPCPuppet>>;

    let i: Int32 = 0;
    while i < ArraySize(requestResult.spawnedObjects) {
      let obj: ref<GameObject> = requestResult.spawnedObjects[i];
      if IsDefined(obj) {
        let veh: ref<VehicleObject> = obj as VehicleObject;
        if IsDefined(veh) && !IsDefined(spawnedVeh) {
          spawnedVeh = veh;
        } else {
          let npc: ref<NPCPuppet> = obj as NPCPuppet;
          if IsDefined(npc) {
            let rec: TweakDBID = npc.GetRecordID();
            if expectFalco && !IsDefined(spawnedFalco) && rec == falcoRec {
              spawnedFalco = npc;
            } else if expectLucy && !IsDefined(spawnedLucy) && rec == lucyRec {
              spawnedLucy = npc;
            } else {
              ArrayPush(unmatchedNpcs, npc);
            }
          }
        }
      }
      i += 1;
    }

    let u: Int32 = 0;
    while u < ArraySize(unmatchedNpcs) {
      let extraNpc: ref<NPCPuppet> = unmatchedNpcs[u];
      if expectFalco && !IsDefined(spawnedFalco) {
        spawnedFalco = extraNpc;
      } else if expectLucy && !IsDefined(spawnedLucy) {
        spawnedLucy = extraNpc;
      } else if IsDefined(pss) && IsDefined(extraNpc) {
        pss.RequestDespawn(extraNpc.GetEntityID());
      }
      u += 1;
    }

    if !IsDefined(spawnedVeh) {
      this.m_getawaySuvState = 0;
      return true;
    }

    this.m_getawaySuv = spawnedVeh;
    this.m_getawaySuvID = spawnedVeh.GetEntityID();
    this.m_getawayFalco = spawnedFalco;
    this.m_getawayLucy = spawnedLucy;
    let emptyID: EntityID;
    this.m_getawayFalcoID = IsDefined(spawnedFalco) ? spawnedFalco.GetEntityID() : emptyID;
    this.m_getawayLucyID = IsDefined(spawnedLucy) ? spawnedLucy.GetEntityID() : emptyID;

    if IsDefined(spawnedFalco) {
      if IsDefined(castSys) {
        castSys.RegisterExternallySpawnedCastPuppet(spawnedFalco, EdgerunnersCastRole.Falco, false, true);
      }
      let fAgent: ref<AttitudeAgent> = spawnedFalco.GetAttitudeAgent();
      if IsDefined(fAgent) {
        fAgent.SetAttitudeGroup(n"follower");
      }
    }
    if IsDefined(spawnedLucy) {
      if IsDefined(castSys) {
        castSys.RegisterExternallySpawnedCastPuppet(spawnedLucy, EdgerunnersCastRole.Lucy, false, true);
      }
      let lAgent: ref<AttitudeAgent> = spawnedLucy.GetAttitudeAgent();
      if IsDefined(lAgent) {
        lAgent.SetAttitudeGroup(n"follower");
      }
    }

    // Snap SUV cleanly to curbside facing exit road and hold brakes while combat is active.
    if IsDefined(pss) {
      pss.InterruptAllActionAndCommands(spawnedVeh);
    }
    let curbPos: Vector4 = EdgerunnersConfig.CorpoPlazaGetawaySuvPosition();
    curbPos.Z = this.ProbeGroundZ(curbPos.X, curbPos.Y, curbPos.Z);
    let curbRot: EulerAngles;
    curbRot.Yaw = EdgerunnersConfig.CorpoPlazaGetawaySuvYaw();
    let wp0: Vector4 = this.GetGetawayRouteWaypoint(0);
    let toWp0: Vector4;
    toWp0.X = wp0.X - curbPos.X;
    toWp0.Y = wp0.Y - curbPos.Y;
    toWp0.Z = 0.0;
    toWp0.W = 0.0;
    if Vector4.Length2D(toWp0) > 1.0 {
      let dirRot: EulerAngles = Vector4.ToRotation(Vector4.Normalize2D(toWp0));
      curbRot.Yaw = dirRot.Yaw;
    }
    if IsDefined(tp) {
      tp.Teleport(spawnedVeh, curbPos, curbRot);
    }
    spawnedVeh.ForceBrakesUntilStoppedOrFor(300.0);
    spawnedVeh.TurnEngineOn(true);

    // Ensure Falco is in seat_front_left and Lucy is in seat_front_right, both Relaxed & NoReaction.
    let driverSlot: MountingSlotId = VehicleComponent.GetDriverSlotID();
    let frontPassSlot: MountingSlotId = VehicleComponent.GetFrontPassengerSlotID();
    let falcoWrongSlot: Bool = IsDefined(spawnedFalco) && !this.IsMountedInExactSlot(gi, spawnedFalco, this.m_getawaySuvID, driverSlot.id);
    let lucyWrongSlot: Bool = IsDefined(spawnedLucy) && !this.IsMountedInExactSlot(gi, spawnedLucy, this.m_getawaySuvID, frontPassSlot.id);
    if falcoWrongSlot {
      this.ForceHardUnmountPuppetFromVehicle(spawnedFalco, spawnedVeh);
    }
    if lucyWrongSlot {
      this.ForceHardUnmountPuppetFromVehicle(spawnedLucy, spawnedVeh);
    }
    if IsDefined(spawnedFalco) {
      if falcoWrongSlot {
        this.ForceInstantMountSeat(spawnedFalco, driverSlot.id);
      }
      this.ApplyGetawaySeatedLock(spawnedFalco);
    }
    if IsDefined(spawnedLucy) {
      if lucyWrongSlot {
        this.ForceInstantMountSeat(spawnedLucy, frontPassSlot.id);
      }
      this.ApplyGetawaySeatedLock(spawnedLucy);
    }
    this.SetGetawaySuvDoorsLocked(true);

    this.m_getawaySuvState = 2; // Parked curbside
    FTLog(s"[Edgerunners2076] Corpo Plaza Getaway SUV parked curbside (falco=\(IsDefined(spawnedFalco)), lucy=\(IsDefined(spawnedLucy))).");

    // If Corpo Plaza already resolved before the SUV finished spawning, begin boarding/drive-off immediately.
    if !this.m_corpoPlazaActive && IsDefined(qsSpawn) && this.IsCorpoPlazaComplete(qsSpawn) && IsDefined(castSys) {
      if !this.HasAnyLivingEdgerunnersCrew(qsSpawn, castSys) {
        qsSpawn.SetFact(EdgerunnersFacts.CrewArrivedMotel(), 1);
        this.CleanupCorpoPlazaGetawaySuv();
      } else if this.AreAllLivingCrewMountedInSuv(castSys) && IsDefined(this.ResolveLiveGetawayDriver(castSys)) {
        this.DispatchGetawaySuvDriveOff(EngineTime.ToFloat(GameInstance.GetSimTime(gi)));
      } else {
        this.BeginCorpoPlazaGetawayBoarding();
      }
    }
    return true;
  }

  public func TryHandleGetawaySuvDespawn(entityID: EntityID) -> Bool {
    let emptyID: EntityID;
    if EntityID.IsDefined(this.m_getawaySuvID) && Equals(entityID, this.m_getawaySuvID) {
      if !this.m_corpoPlazaActive
        && (this.m_getawaySuvState == 4
          || this.m_getawaySuvState == 5
          || (this.m_getawaySuvState == 3 && this.m_getawayIsHijackedCar)) {
        let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGameInstance());
        if IsDefined(qs) {
          qs.SetFact(EdgerunnersFacts.CrewArrivedMotel(), 1);
          FTLog("[Edgerunners2076] TryHandleGetawaySuvDespawn: streaming-bubble despawn during transit -> latched edgerunners_crew_arrived_motel = 1.");
        }
      }
      this.m_getawaySuv = null;
      this.m_getawaySuvID = emptyID;
      return true;
    }
    if EntityID.IsDefined(this.m_getawayFalcoID) && Equals(entityID, this.m_getawayFalcoID) {
      this.m_getawayFalco = null;
      this.m_getawayFalcoID = emptyID;
      return true;
    }
    if EntityID.IsDefined(this.m_getawayLucyID) && Equals(entityID, this.m_getawayLucyID) {
      this.m_getawayLucy = null;
      this.m_getawayLucyID = emptyID;
      return true;
    }
    return false;
  }

  private func ResolveLiveFalcoPuppet(castSys: ref<EdgerunnersCastSystem>) -> ref<NPCPuppet> {
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if IsDefined(qs) && qs.GetFact(EdgerunnersFacts.FalcoDead()) == 1 {
      return null;
    }
    if IsDefined(this.m_getawayFalco)
      && !this.m_getawayFalco.IsDead()
      && !StatusEffectSystem.ObjectHasStatusEffect(this.m_getawayFalco, t"BaseStatusEffect.ForceKill") {
      return this.m_getawayFalco;
    }
    if IsDefined(castSys) {
      let falco: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Falco);
      if IsDefined(falco)
        && !falco.IsDead()
        && !StatusEffectSystem.ObjectHasStatusEffect(falco, t"BaseStatusEffect.ForceKill") {
        return falco;
      }
    }
    return null;
  }

  private func ResolveLiveLucyPuppet(castSys: ref<EdgerunnersCastSystem>) -> ref<NPCPuppet> {
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if IsDefined(qs) && qs.GetFact(EdgerunnersFacts.LucyDead()) == 1 {
      return null;
    }
    if IsDefined(this.m_getawayLucy)
      && !this.m_getawayLucy.IsDead()
      && !StatusEffectSystem.ObjectHasStatusEffect(this.m_getawayLucy, t"BaseStatusEffect.ForceKill") {
      return this.m_getawayLucy;
    }
    if IsDefined(castSys) {
      let lucy: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Lucy);
      if IsDefined(lucy)
        && !lucy.IsDead()
        && !StatusEffectSystem.ObjectHasStatusEffect(lucy, t"BaseStatusEffect.ForceKill") {
        return lucy;
      }
    }
    return null;
  }

  private func ResolveLiveGetawayDriver(castSys: ref<EdgerunnersCastSystem>) -> ref<NPCPuppet> {
    if !this.m_getawayIsHijackedCar {
      let falco: ref<NPCPuppet> = this.ResolveLiveFalcoPuppet(castSys);
      if IsDefined(falco) {
        return falco;
      }
    }
    if !IsDefined(castSys) {
      return null;
    }
    let roles: array<EdgerunnersCastRole>;
    ArrayPush(roles, EdgerunnersCastRole.David);
    ArrayPush(roles, EdgerunnersCastRole.Rebecca);
    ArrayPush(roles, EdgerunnersCastRole.Lucy);
    ArrayPush(roles, EdgerunnersCastRole.Falco);
    let i: Int32 = 0;
    while i < ArraySize(roles) {
      let npc: ref<NPCPuppet> = castSys.GetLivePuppetForRole(roles[i]);
      if IsDefined(npc)
        && !npc.IsDead()
        && !ScriptedPuppet.IsDefeated(npc)
        && !StatusEffectSystem.ObjectHasStatusEffect(npc, t"BaseStatusEffect.ForceKill") {
        return npc;
      }
      i += 1;
    }
    return null;
  }

  private const func HasAnyLivingEdgerunnersCrew(qs: ref<QuestsSystem>, castSys: ref<EdgerunnersCastSystem>) -> Bool {
    if IsDefined(castSys) {
      let roles: array<EdgerunnersCastRole>;
      ArrayPush(roles, EdgerunnersCastRole.Falco);
      ArrayPush(roles, EdgerunnersCastRole.Lucy);
      ArrayPush(roles, EdgerunnersCastRole.David);
      ArrayPush(roles, EdgerunnersCastRole.Rebecca);
      let i: Int32 = 0;
      while i < ArraySize(roles) {
        let npc: ref<NPCPuppet> = castSys.GetLivePuppetForRole(roles[i]);
        if IsDefined(npc)
          && !npc.IsDead()
          && !ScriptedPuppet.IsDefeated(npc)
          && !StatusEffectSystem.ObjectHasStatusEffect(npc, t"BaseStatusEffect.ForceKill") {
          return true;
        }
        i += 1;
      }
    }
    if IsDefined(qs) {
      let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(this.GetGameInstance());
      if qs.GetFact(EdgerunnersFacts.FalcoDead()) == 0 {
        return true;
      }
      if IsDefined(stateSys) ? !stateSys.IsLucyDead() : qs.GetFact(EdgerunnersFacts.LucyDead()) == 0 {
        return true;
      }
      if IsDefined(stateSys) ? !stateSys.IsDavidDead() : qs.GetFact(EdgerunnersFacts.DavidDead()) == 0 {
        return true;
      }
      if IsDefined(stateSys) ? !stateSys.IsRebeccaDead() : qs.GetFact(EdgerunnersFacts.RebeccaDead()) == 0 {
        return true;
      }
    }
    return false;
  }

  private const func IsUnmountedLivingGetawayCrew(gi: GameInstance, npc: ref<NPCPuppet>) -> Bool {
    return IsDefined(npc)
      && !npc.IsDead()
      && !ScriptedPuppet.IsDefeated(npc)
      && !VehicleComponent.IsMountedToVehicle(gi, npc)
      && !StatusEffectSystem.ObjectHasStatusEffect(npc, t"BaseStatusEffect.ForceKill");
  }

  private func GatherUnmountedLivingGetawayCrew(castSys: ref<EdgerunnersCastSystem>) -> array<ref<NPCPuppet>> {
    let result: array<ref<NPCPuppet>>;
    if !IsDefined(castSys) {
      return result;
    }
    let gi: GameInstance = this.GetGameInstance();
    let roles: array<EdgerunnersCastRole>;
    ArrayPush(roles, EdgerunnersCastRole.David);
    ArrayPush(roles, EdgerunnersCastRole.Rebecca);
    ArrayPush(roles, EdgerunnersCastRole.Lucy);
    ArrayPush(roles, EdgerunnersCastRole.Falco);
    let i: Int32 = 0;
    while i < ArraySize(roles) {
      let npc: ref<NPCPuppet> = castSys.GetLivePuppetForRole(roles[i]);
      if this.IsUnmountedLivingGetawayCrew(gi, npc) {
        ArrayPush(result, npc);
      }
      i += 1;
    }
    return result;
  }

  private func BeginCorpoPlazaGetawayBoarding() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    if !IsDefined(this.m_getawaySuv) || this.m_getawaySuv.IsDestroyed() {
      this.BeginPostFightFallbackExtraction(qs, castSys);
      return;
    }
    let driver: ref<NPCPuppet> = this.ResolveLiveGetawayDriver(castSys);
    if !IsDefined(driver) {
      if IsDefined(qs) {
        qs.SetFact(EdgerunnersFacts.CrewArrivedMotel(), 1);
      }
      this.CleanupCorpoPlazaGetawaySuv();
      return;
    }
    if IsDefined(castSys) && this.AreAllLivingCrewMountedInSuv(castSys) {
      this.DispatchGetawaySuvDriveOff(now);
      this.EnsureMonitorRunning();
      return;
    }
    this.m_getawaySuvState = 3; // Boarding
    this.m_getawayBoardingStartTime = now;
    this.m_getawayHardMountDone = false;
    this.m_getawaySeatsReleased = false;
    this.SetGetawaySuvDoorsLocked(false);

    if IsDefined(castSys) {
      this.ClearCrewCombatForExtraction(castSys);
      this.BoardCrewIntoGetawaySuv(castSys);
    }
    if !this.m_getawayLucyVoPlayed && IsDefined(qs) && qs.GetFact(EdgerunnersFacts.LucyDead()) == 0 {
      let gapAfterReb: Float = now - this.m_corpoVictoryVoTime;
      if this.m_corpoVictoryVoPlayed && gapAfterReb < 5.0 {
        let dsLucyGetaway: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
        if IsDefined(dsLucyGetaway) {
          if this.m_getawayLucyVoDelayID != GetInvalidDelayID() {
            dsLucyGetaway.CancelDelay(this.m_getawayLucyVoDelayID);
          }
          this.m_getawayLucyVoDelayID = dsLucyGetaway.DelayCallback(
            EdgerunnersWave2VoiceDelayCallback.Create(this, 3),
            MaxF(0.25, 5.0 - gapAfterReb),
            false
          );
        }
      } else {
        let fbLucyGetaway: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
        if IsDefined(fbLucyGetaway) {
          this.m_getawayLucyVoPlayed = true;
          this.m_getawayLucyVoTime = now;
          fbLucyGetaway.PlayWave2VoiceLine("Lucy", n"Edgerunners2076_VO_lucy_007", "David—hold on, we've got you! Falco, get us out of here!", "er2076_034", 4.6);
        }
      }
    }
    this.EnsureMonitorRunning();
    FTLog("[Edgerunners2076] BeginCorpoPlazaGetawayBoarding: surviving crew boarding getaway vehicle.");
  }

  private func ClearCrewCombatForExtraction(castSys: ref<EdgerunnersCastSystem>) -> Void {
    let roles: array<EdgerunnersCastRole>;
    ArrayPush(roles, EdgerunnersCastRole.Falco);
    ArrayPush(roles, EdgerunnersCastRole.Lucy);
    ArrayPush(roles, EdgerunnersCastRole.David);
    ArrayPush(roles, EdgerunnersCastRole.Rebecca);
    let i: Int32 = 0;
    while i < ArraySize(roles) {
      let npc: ref<NPCPuppet> = castSys.GetLivePuppetForRole(roles[i]);
      if IsDefined(npc) && !npc.IsDead() && !StatusEffectSystem.ObjectHasStatusEffect(npc, t"BaseStatusEffect.ForceKill") {
        this.ApplyGetawaySeatedLock(npc);
      }
      i += 1;
    }
  }

  private func QueueWalkUpMountSeat(npc: ref<NPCPuppet>, slotName: CName) -> Void {
    if !IsDefined(npc) || npc.IsDead() || !IsDefined(this.m_getawaySuv) {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    if VehicleComponent.IsMountedToVehicle(gi, npc) {
      return;
    }
    let vehAI: ref<AIVehicleAgent> = this.m_getawaySuv.GetAIComponent();
    if IsDefined(vehAI) {
      vehAI.TryReserveSeatOrFirstAvailable(npc.GetEntityID(), slotName);
    }
    let mountData: ref<MountEventData> = new MountEventData();
    mountData.slotName = slotName;
    mountData.mountParentEntityId = this.m_getawaySuv.GetEntityID();
    mountData.isInstant = false;
    mountData.ignoreHLS = true;
    let mountCmd: ref<AIMountCommand> = new AIMountCommand();
    mountCmd.mountData = mountData;
    let evt: ref<AICommandEvent> = new AICommandEvent();
    evt.command = mountCmd;
    npc.QueueEvent(evt);
  }

  private func ForceInstantMountSeat(npc: ref<NPCPuppet>, slotName: CName) -> Void {
    if !IsDefined(npc) || npc.IsDead() || !IsDefined(this.m_getawaySuv) {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    if VehicleComponent.IsMountedToVehicle(gi, npc) {
      return;
    }
    let mf: ref<IMountingFacility> = GameInstance.GetMountingFacility(gi);
    if !IsDefined(mf) {
      return;
    }
    let vehID: EntityID = this.m_getawaySuv.GetEntityID();
    let req: ref<MountingRequest> = new MountingRequest();
    let lowInfo: MountingInfo;
    lowInfo.childId = npc.GetEntityID();
    lowInfo.parentId = vehID;
    lowInfo.slotId.id = slotName;
    req.lowLevelMountingInfo = lowInfo;
    let md: ref<MountEventData> = new MountEventData();
    md.slotName = slotName;
    md.mountParentEntityId = vehID;
    md.isInstant = true;
    md.ignoreHLS = true;
    req.mountData = md;
    mf.Mount(req);
    VehicleComponent.SetAnimsetOverrideForPassenger(npc, vehID, slotName, 1.0);
    this.ApplyGetawaySeatedLock(npc);
  }

  private func BoardCrewIntoGetawaySuv(castSys: ref<EdgerunnersCastSystem>) -> Void {
    let driverSlot: MountingSlotId = VehicleComponent.GetDriverSlotID();
    let frontPassSlot: MountingSlotId = VehicleComponent.GetFrontPassengerSlotID();
    let backRightSlot: MountingSlotId = VehicleComponent.GetBackRightPassengerSlotID();
    let backLeftSlot: MountingSlotId = VehicleComponent.GetBackLeftPassengerSlotID();

    if this.m_getawayIsHijackedCar {
      let survivors: array<ref<NPCPuppet>> = this.GatherUnmountedLivingGetawayCrew(castSys);
      if ArraySize(survivors) >= 1 { this.QueueWalkUpMountSeat(survivors[0], driverSlot.id); }
      if ArraySize(survivors) >= 2 { this.QueueWalkUpMountSeat(survivors[1], frontPassSlot.id); }
      if ArraySize(survivors) >= 3 && IsDefined(this.m_getawaySuv) && this.m_getawaySuv.HasOccupantSlot(backRightSlot.id) {
        this.QueueWalkUpMountSeat(survivors[2], backRightSlot.id);
      }
      if ArraySize(survivors) >= 4 && IsDefined(this.m_getawaySuv) && this.m_getawaySuv.HasOccupantSlot(backLeftSlot.id) {
        this.QueueWalkUpMountSeat(survivors[3], backLeftSlot.id);
      }
      return;
    }

    let falco: ref<NPCPuppet> = this.ResolveLiveFalcoPuppet(castSys);
    let lucy: ref<NPCPuppet> = this.ResolveLiveLucyPuppet(castSys);
    let david: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.David);
    let rebecca: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Rebecca);

    if IsDefined(falco) {
      this.QueueWalkUpMountSeat(falco, driverSlot.id);
      this.QueueWalkUpMountSeat(lucy, frontPassSlot.id);
      this.QueueWalkUpMountSeat(david, backRightSlot.id);
      this.QueueWalkUpMountSeat(rebecca, backLeftSlot.id);
    } else {
      // Falco died while original SUV survived: promote first living survivor to driver seat.
      let driver: ref<NPCPuppet> = this.ResolveLiveGetawayDriver(castSys);
      if IsDefined(driver) {
        this.QueueWalkUpMountSeat(driver, driverSlot.id);
      }
      if IsDefined(lucy) && lucy != driver { this.QueueWalkUpMountSeat(lucy, frontPassSlot.id); }
      if IsDefined(david) && david != driver { this.QueueWalkUpMountSeat(david, backRightSlot.id); }
      if IsDefined(rebecca) && rebecca != driver { this.QueueWalkUpMountSeat(rebecca, backLeftSlot.id); }
    }
  }

  private func ForceInstantMountCrewIntoGetawaySuv(castSys: ref<EdgerunnersCastSystem>) -> Void {
    let driverSlot: MountingSlotId = VehicleComponent.GetDriverSlotID();
    let frontPassSlot: MountingSlotId = VehicleComponent.GetFrontPassengerSlotID();
    let backRightSlot: MountingSlotId = VehicleComponent.GetBackRightPassengerSlotID();
    let backLeftSlot: MountingSlotId = VehicleComponent.GetBackLeftPassengerSlotID();

    if this.m_getawayIsHijackedCar {
      let gi: GameInstance = this.GetGameInstance();
      let driverMounted: wref<GameObject> = IsDefined(this.m_getawaySuv) ? VehicleComponent.GetDriverMounted(gi, this.m_getawaySuvID) : null;
      let survivors: array<ref<NPCPuppet>> = this.GatherUnmountedLivingGetawayCrew(castSys);
      let si: Int32 = 0;
      if !IsDefined(driverMounted) && ArraySize(survivors) > 0 {
        this.ForceInstantMountSeat(survivors[0], driverSlot.id);
        si = 1;
      }
      let slotIdx: Int32 = 0;
      while si < ArraySize(survivors) {
        if slotIdx == 0 {
          this.ForceInstantMountSeat(survivors[si], frontPassSlot.id);
        } else if slotIdx == 1 && IsDefined(this.m_getawaySuv) && this.m_getawaySuv.HasOccupantSlot(backRightSlot.id) {
          this.ForceInstantMountSeat(survivors[si], backRightSlot.id);
        } else if slotIdx == 2 && IsDefined(this.m_getawaySuv) && this.m_getawaySuv.HasOccupantSlot(backLeftSlot.id) {
          this.ForceInstantMountSeat(survivors[si], backLeftSlot.id);
        }
        slotIdx += 1;
        si += 1;
      }
      return;
    }

    let falco: ref<NPCPuppet> = this.ResolveLiveFalcoPuppet(castSys);
    let lucy: ref<NPCPuppet> = this.ResolveLiveLucyPuppet(castSys);
    let david: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.David);
    let rebecca: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Rebecca);

    if IsDefined(falco) {
      this.ForceInstantMountSeat(falco, driverSlot.id);
      this.ForceInstantMountSeat(lucy, frontPassSlot.id);
      this.ForceInstantMountSeat(david, backRightSlot.id);
      this.ForceInstantMountSeat(rebecca, backLeftSlot.id);
    } else {
      let driver: ref<NPCPuppet> = this.ResolveLiveGetawayDriver(castSys);
      if IsDefined(driver) {
        this.ForceInstantMountSeat(driver, driverSlot.id);
      }
      if IsDefined(lucy) && lucy != driver { this.ForceInstantMountSeat(lucy, frontPassSlot.id); }
      if IsDefined(david) && david != driver { this.ForceInstantMountSeat(david, backRightSlot.id); }
      if IsDefined(rebecca) && rebecca != driver { this.ForceInstantMountSeat(rebecca, backLeftSlot.id); }
    }
  }

  private func AreAllLivingCrewMountedInSuv(castSys: ref<EdgerunnersCastSystem>) -> Bool {
    let gi: GameInstance = this.GetGameInstance();
    let roles: array<EdgerunnersCastRole>;
    ArrayPush(roles, EdgerunnersCastRole.Falco);
    ArrayPush(roles, EdgerunnersCastRole.Lucy);
    ArrayPush(roles, EdgerunnersCastRole.David);
    ArrayPush(roles, EdgerunnersCastRole.Rebecca);
    let i: Int32 = 0;
    while i < ArraySize(roles) {
      let npc: ref<NPCPuppet> = castSys.GetLivePuppetForRole(roles[i]);
      if IsDefined(npc) && !npc.IsDead() && !ScriptedPuppet.IsDefeated(npc) && !VehicleComponent.IsMountedToVehicle(gi, npc) {
        return false;
      }
      i += 1;
    }
    return true;
  }

  private func ReleaseGetawaySuvReservedSeats() -> Void {
    if !IsDefined(this.m_getawaySuv) {
      return;
    }
    let vehAI: ref<AIVehicleAgent> = this.m_getawaySuv.GetAIComponent();
    if IsDefined(vehAI) {
      let driverSlot: MountingSlotId = VehicleComponent.GetDriverSlotID();
      let frontPassSlot: MountingSlotId = VehicleComponent.GetFrontPassengerSlotID();
      let backRightSlot: MountingSlotId = VehicleComponent.GetBackRightPassengerSlotID();
      let backLeftSlot: MountingSlotId = VehicleComponent.GetBackLeftPassengerSlotID();
      vehAI.ReleaseSeat(driverSlot.id);
      vehAI.ReleaseSeat(frontPassSlot.id);
      vehAI.ReleaseSeat(backRightSlot.id);
      vehAI.ReleaseSeat(backLeftSlot.id);
    }
    this.m_getawaySeatsReleased = true;
  }

  private const func GetGetawayRouteWaypoint(idx: Int32) -> Vector4 {
    return EdgerunnersConfig.CorpoPlazaGetawayRouteWaypoint(idx);
  }

  private func IssueGetawayDriveToWaypoint(wp: Vector4, isUpdate: Bool) -> Void {
    if !IsDefined(this.m_getawaySuv) || this.m_getawaySuv.IsDestroyed() {
      return;
    }
    let vehAI: ref<AIVehicleAgent> = this.m_getawaySuv.GetAIComponent();
    if isUpdate && IsDefined(vehAI) {
      let upd: ref<DriveToPointAutonomousUpdate> = new DriveToPointAutonomousUpdate();
      upd.targetPosition = wp;
      upd.maxSpeed = 18.0;
      upd.minSpeed = 6.0;
      upd.clearTrafficOnPath = true;
      upd.minimumDistanceToTarget = 18.0;
      upd.driveDownTheRoadIndefinitely = false;
      vehAI.SetDriveToPointAutonomousUpdate(upd);
      return;
    }
    let target3: Vector3;
    target3.X = wp.X;
    target3.Y = wp.Y;
    target3.Z = wp.Z;

    let driveCmd: ref<AIVehicleDriveToPointAutonomousCommand> = new AIVehicleDriveToPointAutonomousCommand();
    driveCmd.targetPosition = target3;
    driveCmd.maxSpeed = 18.0;
    driveCmd.minSpeed = 6.0;
    driveCmd.forcedStartSpeed = 4.0;
    driveCmd.minimumDistanceToTarget = 18.0;
    driveCmd.clearTrafficOnPath = true;
    driveCmd.driveDownTheRoadIndefinitely = false;
    driveCmd.needDriver = true;

    if IsDefined(vehAI) {
      vehAI.SetInitCmd(driveCmd);
    }
    let evt: ref<AICommandEvent> = new AICommandEvent();
    evt.command = driveCmd;
    this.m_getawaySuv.QueueEvent(evt);
  }

  private func DispatchGetawaySuvDriveOff(now: Float) -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    if !IsDefined(this.m_getawaySuv) || this.m_getawaySuv.IsDestroyed() {
      this.BeginPostFightFallbackExtraction(qs, castSys);
      return;
    }
    let driver: ref<NPCPuppet> = this.ResolveLiveGetawayDriver(castSys);
    if !IsDefined(driver) {
      this.BeginPostFightFallbackExtraction(qs, castSys);
      return;
    }
    if IsDefined(castSys) {
      this.ClearCrewCombatForExtraction(castSys);
    }
    this.SetGetawaySuvDoorsLocked(true);
    this.ReleaseGetawaySuvReservedSeats();
    this.m_getawaySuv.ForceBrakesUntilStoppedOrFor(0.0);
    this.m_getawaySuv.TurnEngineOn(true);
    this.m_getawaySuv.PhysicsWakeUp();

    this.m_getawayWaypointIdx = 0;
    this.m_getawayStallTicks = 0;
    this.m_getawayStallCount = 0;
    let firstWp: Vector4 = this.GetGetawayRouteWaypoint(0);
    this.IssueGetawayDriveToWaypoint(firstWp, false);

    this.m_getawaySuvState = 4; // DrivingToMotel
    this.m_getawayDriveStartTime = now;
    this.m_getawayPanicFallbackSent = false;
    if !this.m_getawaySuvVoPlayed && IsDefined(qs) && qs.GetFact(EdgerunnersFacts.FalcoDead()) == 0 {
      let gapAfterLucy: Float = now - this.m_getawayLucyVoTime;
      let needDeferFalco: Bool = (this.m_getawayLucyVoDelayID != GetInvalidDelayID()) || (this.m_getawayLucyVoPlayed && gapAfterLucy < 4.7);
      if needDeferFalco {
        let falcoWait: Float = (this.m_getawayLucyVoDelayID != GetInvalidDelayID()) ? 4.7 : MaxF(0.25, 4.7 - gapAfterLucy);
        let dsFalcoGetaway: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
        if IsDefined(dsFalcoGetaway) {
          if this.m_getawayFalcoVoDelayID != GetInvalidDelayID() {
            dsFalcoGetaway.CancelDelay(this.m_getawayFalcoVoDelayID);
          }
          this.m_getawayFalcoVoDelayID = dsFalcoGetaway.DelayCallback(
            EdgerunnersWave2VoiceDelayCallback.Create(this, 4),
            falcoWait,
            false
          );
        }
      } else {
        let fbFalcoGetaway: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
        if IsDefined(fbFalcoGetaway) {
          this.m_getawaySuvVoPlayed = true;
          fbFalcoGetaway.PlayWave2VoiceLine("Falco", n"Edgerunners2076_VO_falco_001", "Engine's hot—pile in! I'll get the kids out to Sunset Motel.", "er2076_043", 5.8);
        }
      }
    }
    FTLog(s"[Edgerunners2076] DispatchGetawaySuvDriveOff: driving toward Sunset Motel (hijacked=\(this.m_getawayIsHijackedCar)).");
  }

  private func EjectAmbientVehicleOccupants(veh: ref<VehicleObject>) -> Void {
    if !IsDefined(veh) {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    let vehID: EntityID = veh.GetEntityID();
    let ws: ref<WorkspotGameSystem> = GameInstance.GetWorkspotSystem(gi);
    let mf: ref<IMountingFacility> = GameInstance.GetMountingFacility(gi);

    let occs: array<wref<GameObject>>;
    VehicleComponent.GetAllPassengers(gi, vehID, false, occs);
    let drv: wref<GameObject> = VehicleComponent.GetDriverMounted(gi, vehID);
    if IsDefined(drv) && !ArrayContains(occs, drv) {
      ArrayPush(occs, drv);
    }

    let i: Int32 = 0;
    while i < ArraySize(occs) {
      let occ: ref<GameObject> = occs[i];
      if IsDefined(occ) && !occ.IsPlayer() {
        let occNpc: ref<NPCPuppet> = occ as NPCPuppet;
        if IsDefined(occNpc) {
          if IsDefined(ws) {
            ws.UnmountFromVehicle(veh, occNpc, true);
            ws.StopNpcInWorkspot(occNpc);
          }
          if IsDefined(mf) {
            let info: MountingInfo = mf.GetMountingInfoSingleWithObjects(occNpc);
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
          let panicEvt: ref<AIEvent> = new AIEvent();
          panicEvt.name = n"ExitVehicleInPanic";
          occNpc.QueueEvent(panicEvt);
        }
      }
      i += 1;
    }
    let noDrvEvt: ref<AIEvent> = new AIEvent();
    noDrvEvt.name = n"NoDriver";
    veh.QueueEvent(noDrvEvt);
  }

  private func TryHijackNearbyAmbientCar(survivors: array<ref<NPCPuppet>>, castSys: ref<EdgerunnersCastSystem>) -> Bool {
    if ArraySize(survivors) == 0 {
      return false;
    }
    let lead: ref<NPCPuppet> = survivors[0];
    if !IsDefined(lead) {
      return false;
    }
    let gi: GameInstance = this.GetGameInstance();
    let ts: ref<TargetingSystem> = GameInstance.GetTargetingSystem(gi);
    if !IsDefined(ts) {
      return false;
    }

    let query: TargetSearchQuery = TSQ_ALL();
    query.testedSet = TargetingSet.Complete;
    query.maxDistance = EdgerunnersConfig.CorpoPlazaHijackSearchRadius();
    query.filterObjectByDistance = true;
    query.includeSecondaryTargets = true;
    query.ignoreInstigator = true;
    let parts: array<TS_TargetPartInfo>;
    ts.GetTargetParts(lead, query, parts);

    let driverSlot: MountingSlotId = VehicleComponent.GetDriverSlotID();
    let frontPassSlot: MountingSlotId = VehicleComponent.GetFrontPassengerSlotID();
    let needFrontPass: Bool = ArraySize(survivors) >= 2;
    let leadPos: Vector4 = lead.GetWorldPosition();

    let bestVeh: ref<VehicleObject> = null;
    let bestScore: Float = 999999.0;
    let seenIds: array<EntityID>;

    let i: Int32 = 0;
    while i < ArraySize(parts) {
      let comp: ref<TargetingComponent> = TS_TargetPartInfo.GetComponent(parts[i]);
      if IsDefined(comp) {
        let veh: ref<VehicleObject> = comp.GetEntity() as VehicleObject;
        if IsDefined(veh) {
          let vehID: EntityID = veh.GetEntityID();
          if !ArrayContains(seenIds, vehID) {
            ArrayPush(seenIds, vehID);
            let valid: Bool = !veh.IsDestroyed()
              && !veh.IsPlayerVehicle()
              && !veh.IsPlayerMounted()
              && !veh.IsPrevention()
              && !veh.IsInAir()
              && !veh.IsFlippedOver()
              && !this.IsTrackedGetawaySuv(vehID)
              && !this.IsTrackedReunionSuv(vehID)
              && !Equals(veh.GetVehicleType(), gamedataVehicleType.Bike)
              && veh.HasOccupantSlot(driverSlot.id)
              && (!needFrontPass || veh.HasOccupantSlot(frontPassSlot.id));
            if valid {
              let vps: ref<VehicleComponentPS> = veh.GetVehiclePS();
              let doorOk: Bool = !IsDefined(vps)
                || Equals(vps.GetDoorInteractionState(EVehicleDoor.seat_front_left), VehicleDoorInteractionState.Available);
              if doorOk {
                let dist: Float = Vector4.Distance2D(leadPos, veh.GetWorldPosition());
                let score: Float = veh.IsCrowdVehicle() ? dist : (dist + 12.0);
                if score < bestScore {
                  bestScore = score;
                  bestVeh = veh;
                }
              }
            }
          }
        }
      }
      i += 1;
    }

    if !IsDefined(bestVeh) {
      return false;
    }

    this.EjectAmbientVehicleOccupants(bestVeh);
    this.m_getawaySuv = bestVeh;
    this.m_getawaySuvID = bestVeh.GetEntityID();
    this.m_getawayIsHijackedCar = true;
    this.m_getawaySuvState = 3; // Boarding hijacked car
    this.m_getawayBoardingStartTime = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    this.m_getawayHardMountDone = false;
    this.m_getawaySeatsReleased = false;
    this.m_getawayJogDispatched = false;
    bestVeh.ForceBrakesUntilStoppedOrFor(15.0);
    bestVeh.TurnEngineOn(true);

    this.ClearCrewCombatForExtraction(castSys);
    this.BoardCrewIntoGetawaySuv(castSys);
    this.EnsureMonitorRunning();
    FTLog(s"[Edgerunners2076] TryHijackNearbyAmbientCar: hijacked ambient vehicle for \(ArraySize(survivors)) survivor(s)!");
    return true;
  }

  private func BeginPostFightFallbackExtraction(qs: ref<QuestsSystem>, castSys: ref<EdgerunnersCastSystem>) -> Void {
    let survivors: array<ref<NPCPuppet>> = this.GatherUnmountedLivingGetawayCrew(castSys);
    if ArraySize(survivors) == 0 {
      if IsDefined(qs) {
        qs.SetFact(EdgerunnersFacts.CrewArrivedMotel(), 1);
      }
      this.CleanupCorpoPlazaGetawaySuv();
      return;
    }
    if !this.m_getawayHijackAttempted {
      this.m_getawayHijackAttempted = true;
      if this.TryHijackNearbyAmbientCar(survivors, castSys) {
        return;
      }
    }
    this.m_getawaySuvState = 5; // JoggingToMotel
    this.m_getawayJogDispatched = true;
    if IsDefined(castSys) {
      this.ClearCrewCombatForExtraction(castSys);
      this.DispatchCrewJogToBadlands(castSys);
    }
    this.EnsureMonitorRunning();
    FTLog("[Edgerunners2076] BeginPostFightFallbackExtraction: no hijackable car within 35m -> survivors jogging toward Sunset Motel.");
  }

  public func OnGetawaySuvDestroyed() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    if !this.m_getawayIsHijackedCar && IsDefined(qs) {
      qs.SetFact(EdgerunnersFacts.GetawaySuvDestroyed(), 1);
    }
    if this.m_getawaySuvState == 5 {
      if !this.m_corpoPlazaActive && !this.m_getawayJogDispatched && IsDefined(castSys) {
        this.BeginPostFightFallbackExtraction(qs, castSys);
      }
      return;
    }
    this.m_getawaySuvState = 5; // Deferred if mid-fight; hijack or jog post-fight
    if this.m_corpoPlazaActive {
      this.m_getawayJogDispatched = false;
      FTLog("[Edgerunners2076] OnGetawaySuvDestroyed: SUV exploded mid-fight; mounted passengers killed, unmounted crew stays in combat.");
    } else {
      this.BeginPostFightFallbackExtraction(qs, castSys);
    }
    this.EnsureMonitorRunning();
  }

  private func DispatchCrewJogToBadlands(castSys: ref<EdgerunnersCastSystem>) -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let motelPos: Vector4 = EdgerunnersConfig.BadlandsSpawnPosition();
    motelPos.Z = this.ProbeGroundZ(motelPos.X, motelPos.Y, motelPos.Z);
    let roles: array<EdgerunnersCastRole>;
    ArrayPush(roles, EdgerunnersCastRole.Falco);
    ArrayPush(roles, EdgerunnersCastRole.Lucy);
    ArrayPush(roles, EdgerunnersCastRole.David);
    ArrayPush(roles, EdgerunnersCastRole.Rebecca);
    let i: Int32 = 0;
    while i < ArraySize(roles) {
      let npc: ref<NPCPuppet> = castSys.GetLivePuppetForRole(roles[i]);
      if this.IsUnmountedLivingGetawayCrew(gi, npc) {
        let moveCmd: ref<AIMoveToCommand> = new AIMoveToCommand();
        let spec: AIPositionSpec;
        let worldPos: WorldPosition;
        WorldPosition.SetVector4(worldPos, motelPos);
        AIPositionSpec.SetWorldPosition(spec, worldPos);
        moveCmd.movementTarget = spec;
        moveCmd.movementType = moveMovementType.Run;
        moveCmd.ignoreNavigation = false;
        moveCmd.useStart = true;
        moveCmd.useStop = true;
        moveCmd.desiredDistanceFromTarget = 4.0;
        moveCmd.finishWhenDestinationReached = true;
        moveCmd.ignoreInCombat = true;
        moveCmd.removeAfterCombat = false;
        AIComponent.SendCommand(npc, moveCmd);
      }
      i += 1;
    }
  }

  private func RequestSoftUnmountGetawayPuppet(npc: ref<NPCPuppet>, veh: ref<VehicleObject>, ws: ref<WorkspotGameSystem>) -> Void {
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
    if IsDefined(veh) {
      mountData.mountParentEntityId = veh.GetEntityID();
    }
    let unmountCmd: ref<AIUnmountCommand> = new AIUnmountCommand();
    unmountCmd.mountData = mountData;
    let cmdEvt: ref<AICommandEvent> = new AICommandEvent();
    cmdEvt.command = unmountCmd;
    npc.QueueEvent(cmdEvt);

    if IsDefined(ws) && IsDefined(veh) {
      let zeroDelta: Vector4;
      let identQuat: Quaternion;
      identQuat.r = 1.0;
      ws.UnmountFromVehicle(veh, npc, false, zeroDelta, identQuat, n"default");
    }
  }

  private func DispatchCrewWalkToReunionSlots(castSys: ref<EdgerunnersCastSystem>) -> Void {
    if !IsDefined(castSys) {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    let roles: array<EdgerunnersCastRole>;
    ArrayPush(roles, EdgerunnersCastRole.Falco);
    ArrayPush(roles, EdgerunnersCastRole.Lucy);
    ArrayPush(roles, EdgerunnersCastRole.David);
    ArrayPush(roles, EdgerunnersCastRole.Rebecca);
    let i: Int32 = 0;
    while i < ArraySize(roles) {
      let npc: ref<NPCPuppet> = castSys.GetLivePuppetForRole(roles[i]);
      if this.IsUnmountedLivingGetawayCrew(gi, npc) {
        let slotPos: Vector4 = this.GetReunionCrewSlotPosition(roles[i]);
        let moveCmd: ref<AIMoveToCommand> = new AIMoveToCommand();
        let spec: AIPositionSpec;
        let worldPos: WorldPosition;
        WorldPosition.SetVector4(worldPos, slotPos);
        AIPositionSpec.SetWorldPosition(spec, worldPos);
        moveCmd.movementTarget = spec;
        moveCmd.movementType = moveMovementType.Walk;
        moveCmd.ignoreNavigation = false;
        moveCmd.useStart = true;
        moveCmd.useStop = true;
        moveCmd.desiredDistanceFromTarget = 1.5;
        moveCmd.finishWhenDestinationReached = true;
        moveCmd.ignoreInCombat = true;
        moveCmd.removeAfterCombat = false;
        AIComponent.SendCommand(npc, moveCmd);
      }
      i += 1;
    }
  }

  private func BeginGetawayMotelArrival(now: Float, qs: ref<QuestsSystem>, castSys: ref<EdgerunnersCastSystem>) -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    let ws: ref<WorkspotGameSystem> = GameInstance.GetWorkspotSystem(gi);

    if IsDefined(this.m_getawaySuv) && !this.m_getawaySuv.IsDestroyed() {
      this.SetGetawaySuvDoorsLocked(false);
      this.m_getawaySuv.ForceBrakesUntilStoppedOrFor(300.0);
      this.m_getawaySuv.TurnEngineOn(false);
      if !this.m_getawayIsHijackedCar && IsDefined(pss) {
        pss.InterruptAllActionAndCommands(this.m_getawaySuv);
      }
    }
    if IsDefined(qs) {
      qs.SetFact(EdgerunnersFacts.CrewArrivedMotel(), 1);
    }

    this.m_getawaySuvState = 6; // ArrivedWalkToPanam
    this.m_getawayArrivedStartTime = now;
    this.m_getawayHardUnmountDone = false;
    this.m_getawayWalkDispatched = false;

    if IsDefined(castSys) {
      let roles: array<EdgerunnersCastRole>;
      ArrayPush(roles, EdgerunnersCastRole.Falco);
      ArrayPush(roles, EdgerunnersCastRole.Lucy);
      ArrayPush(roles, EdgerunnersCastRole.David);
      ArrayPush(roles, EdgerunnersCastRole.Rebecca);
      let i: Int32 = 0;
      while i < ArraySize(roles) {
        let npc: ref<NPCPuppet> = castSys.GetLivePuppetForRole(roles[i]);
        if IsDefined(npc) && !npc.IsDead() {
          this.RequestSoftUnmountGetawayPuppet(npc, this.m_getawaySuv, ws);
        }
        i += 1;
      }
    }
    FTLog("[Edgerunners2076] BeginGetawayMotelArrival: crew physically arrived at Sunset Motel -> dismounting and walking to Panam.");
  }

  private func DespawnLivingTransitRole(castSys: ref<EdgerunnersCastSystem>, role: EdgerunnersCastRole) -> Void {
    if !IsDefined(castSys) {
      return;
    }
    let npc: ref<NPCPuppet> = castSys.GetLivePuppetForRole(role);
    if IsDefined(npc) && !npc.IsDead() && !ScriptedPuppet.IsDefeated(npc) {
      castSys.DespawnCastRole(role);
    }
  }

  private func CompleteTransitViaBubbleLatch(qs: ref<QuestsSystem>, castSys: ref<EdgerunnersCastSystem>) -> Void {
    if IsDefined(qs) {
      qs.SetFact(EdgerunnersFacts.CrewArrivedMotel(), 1);
    }
    this.DespawnLivingTransitRole(castSys, EdgerunnersCastRole.Falco);
    this.DespawnLivingTransitRole(castSys, EdgerunnersCastRole.Lucy);
    this.DespawnLivingTransitRole(castSys, EdgerunnersCastRole.David);
    this.DespawnLivingTransitRole(castSys, EdgerunnersCastRole.Rebecca);
    this.CleanupCorpoPlazaGetawaySuv();
    FTLog("[Edgerunners2076] CompleteTransitViaBubbleLatch: transit exceeded streaming bubble -> latched edgerunners_crew_arrived_motel = 1.");
  }

  private func TickCorpoPlazaGetawaySuv(vPos: Vector4, player: ref<GameObject>, qs: ref<QuestsSystem>, castSys: ref<EdgerunnersCastSystem>) -> Bool {
    if this.m_getawaySuvState == 0 {
      return false;
    }
    let gi: GameInstance = this.GetGameInstance();
    let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    let bubbleDist: Float = EdgerunnersConfig.CorpoPlazaGetawayTransitBubbleDistance();

    if (this.m_getawaySuvState == 2 || this.m_getawaySuvState == 3 || this.m_getawaySuvState == 4)
      && IsDefined(this.m_getawaySuv)
      && this.m_getawaySuv.IsDestroyed() {
      this.OnGetawaySuvDestroyed();
      return true;
    }

    if this.m_getawaySuvState == 2 && IsDefined(castSys) && IsDefined(this.m_getawaySuv) && !this.m_getawaySuv.IsDestroyed() {
      this.EnforceGetawaySeatedWatchdog(gi, castSys, false);
      return true;
    }

    if this.m_getawaySuvState == 3 && IsDefined(castSys) {
      if !IsDefined(this.m_getawaySuv) || this.m_getawaySuv.IsDestroyed() {
        this.BeginPostFightFallbackExtraction(qs, castSys);
        return true;
      }
      this.EnforceGetawaySeatedWatchdog(gi, castSys, false);
      if !this.m_corpoPlazaActive
        && this.m_getawayIsHijackedCar
        && Vector4.Distance2D(vPos, this.m_getawaySuv.GetWorldPosition()) >= bubbleDist {
        this.CompleteTransitViaBubbleLatch(qs, castSys);
        return false;
      }
      let driver: ref<NPCPuppet> = this.ResolveLiveGetawayDriver(castSys);
      if !IsDefined(driver) {
        if IsDefined(qs) {
          qs.SetFact(EdgerunnersFacts.CrewArrivedMotel(), 1);
        }
        this.CleanupCorpoPlazaGetawaySuv();
        return false;
      }
      if this.AreAllLivingCrewMountedInSuv(castSys) {
        this.DispatchGetawaySuvDriveOff(now);
      } else if !this.m_getawayHardMountDone && (now - this.m_getawayBoardingStartTime) >= 8.0 {
        this.m_getawayHardMountDone = true;
        this.ForceInstantMountCrewIntoGetawaySuv(castSys);
      } else if this.m_getawayHardMountDone && (now - this.m_getawayBoardingStartTime) >= 9.5 {
        this.DispatchGetawaySuvDriveOff(now);
      }
      return true;
    }

    if this.m_getawaySuvState == 4 {
      if !IsDefined(this.m_getawaySuv) {
        this.CompleteTransitViaBubbleLatch(qs, castSys);
        return false;
      }
      let vehPos: Vector4 = this.m_getawaySuv.GetWorldPosition();
      let apronPos: Vector4 = EdgerunnersConfig.SunsetMotelRoadApronPosition();
      let motelPos: Vector4 = EdgerunnersConfig.BadlandsSpawnPosition();
      if Vector4.Distance2D(vehPos, apronPos) <= 25.0 || Vector4.Distance2D(vehPos, motelPos) <= 25.0 {
        this.BeginGetawayMotelArrival(now, qs, castSys);
        return true;
      }
      if Vector4.Distance2D(vPos, vehPos) >= bubbleDist {
        this.CompleteTransitViaBubbleLatch(qs, castSys);
        return false;
      }
      // Advance progressive road waypoints toward Sunset Motel.
      let maxWpIdx: Int32 = EdgerunnersConfig.CorpoPlazaGetawayRouteWaypointCount() - 1;
      let curWp: Vector4 = this.GetGetawayRouteWaypoint(this.m_getawayWaypointIdx);
      if IsDefined(castSys) && this.EnforceGetawaySeatedWatchdog(gi, castSys, true) {
        this.IssueGetawayDriveToWaypoint(curWp, false);
      }
      if this.m_getawayWaypointIdx < maxWpIdx && Vector4.Distance2D(vehPos, curWp) <= 40.0 {
        this.m_getawayWaypointIdx += 1;
        let nextWp: Vector4 = this.GetGetawayRouteWaypoint(this.m_getawayWaypointIdx);
        this.IssueGetawayDriveToWaypoint(nextWp, true);
        this.m_getawayStallTicks = 0;
        this.m_getawayStallCount = 0;
      } else if (now - this.m_getawayDriveStartTime) >= 4.0 && this.m_getawaySuv.GetCurrentSpeed() < 1.5 {
        // Multi-stage stall recovery: lane-offset retry -> advance waypoint -> road nudge / bubble latch.
        this.m_getawayStallTicks += 1;
        if this.m_getawayStallTicks >= 6 {
          this.m_getawayStallTicks = 0;
          this.m_getawayStallCount += 1;
          this.m_getawaySuv.PhysicsWakeUp();
          this.m_getawaySuv.ForceBrakesUntilStoppedOrFor(0.0);
          if this.m_getawayStallCount == 1 {
            let dir1: Vector4;
            dir1.X = curWp.X - vehPos.X;
            dir1.Y = curWp.Y - vehPos.Y;
            dir1.Z = 0.0;
            dir1.W = 0.0;
            let retryWp: Vector4 = curWp;
            if Vector4.Length2D(dir1) > 1.0 {
              let fwd1: Vector4 = Vector4.Normalize2D(dir1);
              retryWp.X = curWp.X + fwd1.X * 6.0 + fwd1.Y * 3.0;
              retryWp.Y = curWp.Y + fwd1.Y * 6.0 - fwd1.X * 3.0;
            }
            this.IssueGetawayDriveToWaypoint(retryWp, false);
          } else if this.m_getawayStallCount == 2 && this.m_getawayWaypointIdx < maxWpIdx {
            this.m_getawayWaypointIdx += 1;
            let skipWp: Vector4 = this.GetGetawayRouteWaypoint(this.m_getawayWaypointIdx);
            this.IssueGetawayDriveToWaypoint(skipWp, false);
          } else if this.m_getawayStallCount >= 4 || Vector4.Distance2D(vPos, vehPos) >= 55.0 {
            this.CompleteTransitViaBubbleLatch(qs, castSys);
            return false;
          } else {
            let tpStall: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(gi);
            let nudgeDir: Vector4;
            nudgeDir.X = curWp.X - vehPos.X;
            nudgeDir.Y = curWp.Y - vehPos.Y;
            nudgeDir.Z = 0.0;
            nudgeDir.W = 0.0;
            if IsDefined(tpStall) && Vector4.Length2D(nudgeDir) > 1.0 {
              let nFwd: Vector4 = Vector4.Normalize2D(nudgeDir);
              let nudgePos: Vector4;
              nudgePos.X = vehPos.X + nFwd.X * 10.0;
              nudgePos.Y = vehPos.Y + nFwd.Y * 10.0;
              nudgePos.Z = this.ProbeGroundZ(nudgePos.X, nudgePos.Y, vehPos.Z);
              nudgePos.W = 1.0;
              let nudgeRot: EulerAngles = Vector4.ToRotation(nFwd);
              tpStall.Teleport(this.m_getawaySuv, nudgePos, nudgeRot);
            }
            this.IssueGetawayDriveToWaypoint(curWp, false);
          }
        }
      } else {
        this.m_getawayStallTicks = 0;
        if this.m_getawaySuv.GetCurrentSpeed() >= 3.0 {
          this.m_getawayStallCount = 0;
        }
      }
      return true;
    }

    if this.m_getawaySuvState == 5 && IsDefined(castSys) {
      if this.m_corpoPlazaActive {
        return true;
      }
      if !this.m_getawayJogDispatched {
        this.BeginPostFightFallbackExtraction(qs, castSys);
        return true;
      }
      let motelPos5: Vector4 = EdgerunnersConfig.BadlandsSpawnPosition();
      let anyNear: Bool = false;
      let anyArrivedMotel: Bool = false;
      let roles: array<EdgerunnersCastRole>;
      ArrayPush(roles, EdgerunnersCastRole.Falco);
      ArrayPush(roles, EdgerunnersCastRole.Lucy);
      ArrayPush(roles, EdgerunnersCastRole.David);
      ArrayPush(roles, EdgerunnersCastRole.Rebecca);
      let i: Int32 = 0;
      while i < ArraySize(roles) {
        let npc: ref<NPCPuppet> = castSys.GetLivePuppetForRole(roles[i]);
        if this.IsUnmountedLivingGetawayCrew(gi, npc) {
          let npcPos: Vector4 = npc.GetWorldPosition();
          if Vector4.Distance2D(npcPos, motelPos5) <= 25.0 {
            anyArrivedMotel = true;
          } else if Vector4.Distance2D(vPos, npcPos) < bubbleDist {
            anyNear = true;
          } else {
            this.DespawnLivingTransitRole(castSys, roles[i]);
          }
        }
        i += 1;
      }
      if anyArrivedMotel {
        if IsDefined(qs) {
          qs.SetFact(EdgerunnersFacts.CrewArrivedMotel(), 1);
        }
        this.ClearCrewCombatForExtraction(castSys);
        this.DispatchCrewWalkToReunionSlots(castSys);
        this.CleanupCorpoPlazaGetawaySuv();
        FTLog("[Edgerunners2076] TickCorpoPlazaGetawaySuv: jogging crew reached Sunset Motel -> handing off to reunion hangout.");
        return false;
      }
      if !anyNear {
        this.CompleteTransitViaBubbleLatch(qs, castSys);
        return false;
      }
      return true;
    }

    if this.m_getawaySuvState == 6 && IsDefined(castSys) {
      let elapsed: Float = now - this.m_getawayArrivedStartTime;
      let anyStillMounted: Bool = false;
      let roles6: array<EdgerunnersCastRole>;
      ArrayPush(roles6, EdgerunnersCastRole.Falco);
      ArrayPush(roles6, EdgerunnersCastRole.Lucy);
      ArrayPush(roles6, EdgerunnersCastRole.David);
      ArrayPush(roles6, EdgerunnersCastRole.Rebecca);
      let r6: Int32 = 0;
      while r6 < ArraySize(roles6) {
        let npc6: ref<NPCPuppet> = castSys.GetLivePuppetForRole(roles6[r6]);
        if IsDefined(npc6) && !npc6.IsDead() && VehicleComponent.IsMountedToVehicle(gi, npc6) {
          if !this.m_getawayHardUnmountDone && elapsed >= 2.5 {
            this.ForceHardUnmountPuppetFromVehicle(npc6, this.m_getawaySuv);
          } else {
            anyStillMounted = true;
          }
        }
        r6 += 1;
      }
      if !this.m_getawayHardUnmountDone && elapsed >= 2.5 {
        this.m_getawayHardUnmountDone = true;
        if IsDefined(this.m_getawaySuv) {
          let noDrvEvt6: ref<AIEvent> = new AIEvent();
          noDrvEvt6.name = n"NoDriver";
          this.m_getawaySuv.QueueEvent(noDrvEvt6);
        }
        anyStillMounted = false;
      }
      if !anyStillMounted {
        if !this.m_getawayWalkDispatched {
          this.m_getawayWalkDispatched = true;
          this.ClearCrewCombatForExtraction(castSys);
          this.DispatchCrewWalkToReunionSlots(castSys);
        }
        // Adopt intact non-hijacked SUV into reunion tracking so TickSunsetMotelReunion does not double-spawn it.
        if !this.m_getawayIsHijackedCar && IsDefined(this.m_getawaySuv) && !this.m_getawaySuv.IsDestroyed() {
          this.m_reunionSuv = this.m_getawaySuv;
          this.m_reunionSuvID = this.m_getawaySuvID;
        }
        let emptyID6: EntityID;
        this.m_getawaySuvState = 0;
        this.m_getawaySuvRequestID = 0u;
        this.m_getawaySuv = null;
        this.m_getawaySuvID = emptyID6;
        this.m_getawayFalco = null;
        this.m_getawayFalcoID = emptyID6;
        this.m_getawayLucy = null;
        this.m_getawayLucyID = emptyID6;
        this.m_getawayIsHijackedCar = false;
        this.m_getawayHijackAttempted = false;
        this.m_getawayWaypointIdx = 0;
        this.m_getawayStallTicks = 0;
        this.m_getawayStallCount = 0;
        this.m_getawayHardUnmountDone = false;
        this.m_getawayWalkDispatched = false;
        return false;
      }
      return true;
    }

    return true;
  }

  private func CleanupCorpoPlazaGetawaySuv() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    if IsDefined(pss) {
      if this.m_getawaySuvRequestID != 0u {
        pss.CancelSpawnRequest(this.m_getawaySuvRequestID);
      }
      if !this.m_getawayIsHijackedCar && IsDefined(this.m_getawaySuv) {
        pss.RequestDespawnVehicleAndPassengers(this.m_getawaySuv);
      }
    }
    let emptyID: EntityID;
    this.m_getawaySuvState = 0;
    this.m_getawaySuvRequestID = 0u;
    this.m_getawaySuv = null;
    this.m_getawaySuvID = emptyID;
    this.m_getawayFalco = null;
    this.m_getawayFalcoID = emptyID;
    this.m_getawayLucy = null;
    this.m_getawayLucyID = emptyID;
    this.m_getawayIsHijackedCar = false;
    this.m_getawayHijackAttempted = false;
    this.m_getawayWaypointIdx = 0;
    this.m_getawayBoardingStartTime = 0.0;
    this.m_getawayDriveStartTime = 0.0;
    this.m_getawayArrivedStartTime = 0.0;
    this.m_getawayPanicFallbackSent = false;
    this.m_getawayHardMountDone = false;
    this.m_getawayHardUnmountDone = false;
    this.m_getawayWalkDispatched = false;
    this.m_getawayStallTicks = 0;
    this.m_getawayStallCount = 0;
    this.m_getawaySeatsReleased = false;
    this.m_getawayPssArmedByMod = false;
    this.m_getawayJogDispatched = false;
  }

  // ===========================================================================
  // Corpo Plaza Wounded Faraday + Destructible/Hackable Trauma Team AV Director
  // ===========================================================================

  public static func IsTrackedFaradayOrEscortEntity(gi: GameInstance, id: EntityID) -> Bool {
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
    if !IsDefined(encSys) || !EntityID.IsDefined(id) {
      return false;
    }
    if encSys.IsTrackedFaradayEntity(id) {
      return true;
    }
    let i: Int32 = 0;
    while i < ArraySize(encSys.m_traumaEscortIDs) {
      if Equals(encSys.m_traumaEscortIDs[i], id) {
        return true;
      }
      i += 1;
    }
    return false;
  }

  public const func IsTrackedFaradayEntity(id: EntityID) -> Bool {
    return EntityID.IsDefined(id) && EntityID.IsDefined(this.m_faradayID) && Equals(this.m_faradayID, id);
  }

  public const func IsTrackedTraumaAv(id: EntityID) -> Bool {
    return EntityID.IsDefined(id) && EntityID.IsDefined(this.m_traumaAvID) && Equals(this.m_traumaAvID, id);
  }

  public const func IsTrackedTraumaAvObject(veh: wref<VehicleObject>) -> Bool {
    if !IsDefined(veh) {
      return false;
    }
    if veh.GetRecordID() == t"Vehicle.Edgerunners2076_TraumaAV" {
      return true;
    }
    return this.IsTrackedTraumaAv(veh.GetEntityID());
  }

  private func OnEdgerunnersTraumaAvAttachedRequest(request: ref<EdgerunnersTraumaAvAttachedRequest>) -> Void {
    if !IsDefined(request) || !IsDefined(request.av) {
      return;
    }
    let av: ref<VehicleObject> = request.av;
    this.m_attachedTraumaAv = av;
    if this.m_faradayEvacState == 0 {
      let avObj: ref<AVObject> = av as AVObject;
      if IsDefined(avObj) {
        avObj.TurnOffThrusters();
      }
      let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(this.GetGameInstance());
      if IsDefined(tp) {
        let zeroRot: EulerAngles;
        tp.Teleport(av, EdgerunnersConfig.CorpoPlazaTraumaAvParkPosition(), zeroRot);
      }
      FTLog("[Edgerunners2076] OnEdgerunnersTraumaAvAttachedRequest: cached & parked Trauma Team AV underground (idle).");
    } else if this.m_faradayEvacState == 1 && !IsDefined(this.m_traumaAv) {
      this.InitializeTraumaAvForDescent(av);
    }
  }

  private func CancelFaradayEvacDelays() -> Void {
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
    if this.m_faradayFlightDelayID != GetInvalidDelayID() {
      if IsDefined(ds) { ds.CancelCallback(this.m_faradayFlightDelayID); }
      this.m_faradayFlightDelayID = GetInvalidDelayID();
    }
    if this.m_faradaySettleDelayID != GetInvalidDelayID() {
      if IsDefined(ds) { ds.CancelCallback(this.m_faradaySettleDelayID); }
      this.m_faradaySettleDelayID = GetInvalidDelayID();
    }
    if this.m_traumaAvWreckDelayID != GetInvalidDelayID() {
      if IsDefined(ds) { ds.CancelCallback(this.m_traumaAvWreckDelayID); }
      this.m_traumaAvWreckDelayID = GetInvalidDelayID();
    }
  }

  private func UnregisterFaradayLiveMappin() -> Void {
    if this.m_hasFaradayLiveMappin {
      let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(this.GetGameInstance());
      if IsDefined(ms) {
        ms.UnregisterMappin(this.m_faradayLiveMappinID);
      }
      this.m_hasFaradayLiveMappin = false;
      this.m_faradayLiveMappinOnAv = false;
    }
  }

  private func RegisterFaradayLiveMappinOnObject(targetObj: ref<GameObject>, label: String, onAv: Bool) -> Void {
    this.UnregisterFaradayLiveMappin();
    if !IsDefined(targetObj) {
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
    data.debugCaption = label;
    data.scriptData = EdgerunnersWorldPinData.Create(label, true, true);
    let pos: Vector4 = targetObj.GetWorldPosition();
    pos.Z += onAv ? 3.5 : 2.1;
    this.m_faradayLiveMappinID = ms.RegisterMappin(data, pos);
    this.m_hasFaradayLiveMappin = true;
    this.m_faradayLiveMappinOnAv = onAv;
  }

  private func ClearFaradayEvacTrackingOnly() -> Void {
    this.CancelFaradayEvacDelays();
    let emptyID: EntityID;
    this.m_faradayEvacState = 0;
    this.m_faradayRequestID = 0u;
    this.m_faradayPuppet = null;
    this.m_faradayID = emptyID;
    this.m_faradayBoarded = false;
    this.m_faradayLimpDispatched = false;
    this.m_faradayLastPos = EdgerunnersConfig.CorpoPlazaFaradaySpawnPosition();
    this.m_faradayLastHpPct = 25.0;
    this.m_faradayFlightNoAvTicks = 0;
    this.m_faradaySuppressFootBanner = false;
    this.m_traumaMedicReqID = 0u;
    this.m_traumaMedicPuppet = null;
    this.m_traumaAvRequestID = 0u;
    this.m_traumaAvFallbackTried = false;
    this.m_traumaAv = null;
    this.m_traumaAvID = emptyID;
    this.m_traumaAvHp = EdgerunnersConfig.TraumaAvMaxHp();
    this.m_traumaAvDestroyed = false;
    this.m_traumaAvBrakeStalls = 0;
    this.m_traumaAvBrakePauseUntil = 0.0;
    ArrayClear(this.m_traumaEscortReqIDs);
    ArrayClear(this.m_traumaEscortPuppets);
    ArrayClear(this.m_traumaEscortIDs);
    this.m_traumaEscortSpawned = false;
    this.m_traumaMedicPickupSent = false;
    this.m_traumaAvFlightStartTime = 0.0;
    this.m_traumaAvFlightDuration = 0.0;
    this.m_traumaAvYaw = -125.0;
    this.m_traumaAvAbortedLiftoffAt = 0.0;
    this.m_hasFaradayLiveMappin = false;
    this.m_faradayLiveMappinOnAv = false;
  }

  public func CleanupFaradayEvacEncounter() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    this.CancelFaradayEvacDelays();
    this.UnregisterFaradayLiveMappin();
    if IsDefined(pss) {
      if this.m_faradayRequestID != 0u { pss.CancelSpawnRequest(this.m_faradayRequestID); }
      let ri: Int32 = 0;
      while ri < ArraySize(this.m_traumaEscortReqIDs) {
        if this.m_traumaEscortReqIDs[ri] != 0u {
          pss.CancelSpawnRequest(this.m_traumaEscortReqIDs[ri]);
        }
        ri += 1;
      }
      if EntityID.IsDefined(this.m_faradayID) { pss.RequestDespawn(this.m_faradayID); }
      let ei: Int32 = 0;
      while ei < ArraySize(this.m_traumaEscortIDs) {
        if EntityID.IsDefined(this.m_traumaEscortIDs[ei]) {
          pss.RequestDespawn(this.m_traumaEscortIDs[ei]);
        }
        ei += 1;
      }
    }
    this.ParkCorpoPlazaTraumaAvUnderground();
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if IsDefined(stateSys) {
      stateSys.StopFaradayEvacCountdown();
    }
    this.ClearFaradayEvacTrackingOnly();
  }

  public func StartCorpoPlazaFaradayEvac() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    if !IsDefined(qs) || !IsDefined(stateSys) || !IsDefined(pss) {
      return;
    }
    if qs.GetFact(EdgerunnersFacts.FaradayKilled()) == 1
      || qs.GetFact(EdgerunnersFacts.FaradayEscaped()) == 1
      || this.m_faradayEvacState != 0 {
      return;
    }
    this.ClearFaradayEvacTrackingOnly();
    this.m_faradayEvacState = 1; // Descending
    this.m_traumaAvHp = EdgerunnersConfig.TraumaAvMaxHp();
    this.m_traumaAvDestroyed = false;

    let faradayPos: Vector4 = EdgerunnersConfig.CorpoPlazaFaradaySpawnPosition();
    faradayPos.Z = this.ProbeGroundZ(faradayPos.X, faradayPos.Y, faradayPos.Z);
    this.m_faradayLastPos = faradayPos;
    let landingPos: Vector4 = EdgerunnersConfig.CorpoPlazaTraumaAvLandingPosition();
    landingPos.Z = this.ProbeGroundZ(landingPos.X, landingPos.Y, landingPos.Z);
    let startAvPos: Vector4 = landingPos;
    startAvPos.Z = landingPos.Z + EdgerunnersConfig.TraumaAvDescentHeight();

    this.m_traumaAvFlightStartPos = startAvPos;
    this.m_traumaAvFlightEndPos = landingPos;
    this.m_traumaAvFlightStartTime = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    this.m_traumaAvFlightDuration = EdgerunnersConfig.TraumaAvDescentDuration();
    this.m_traumaAvYaw = -125.0;

    let fRec: TweakDBID = t"Character.Edgerunners2076_Faraday";
    if !IsDefined(TweakDBInterface.GetCharacterRecord(fRec)) {
      fRec = t"Character.q000_corpo_jenkins";
    }
    let fDir: Vector4;
    fDir.X = landingPos.X - faradayPos.X;
    fDir.Y = landingPos.Y - faradayPos.Y;
    fDir.Z = 0.0; fDir.W = 0.0;
    let fXform: WorldTransform;
    WorldTransform.SetPosition(fXform, faradayPos);
    if Vector4.Length2D(fDir) > 0.1 {
      WorldTransform.SetOrientationFromDir(fXform, Vector4.Normalize2D(fDir));
    }
    this.m_faradayRequestID = pss.RequestUnitSpawn(fRec, fXform);

    this.m_traumaAvRequestID = 0u;
    this.m_traumaAvFallbackTried = false;
    let boundAv: Bool = this.TryBindCorpoPlazaTraumaAv();

    stateSys.StartFaradayEvacCountdown();
    this.SyncHudTrackerIfChanged();
    this.PushFaradayHudBarNow();
    this.SyncEdgerunnersJournalStage();
    this.ScheduleNextFaradayFlightTick();
    FTLog(s"[Edgerunners2076] StartCorpoPlazaFaradayEvac: faradayReq=\(this.m_faradayRequestID) avBound=\(boundAv)");
  }

  private func ResolveCorpoPlazaTraumaAv() -> ref<VehicleObject> {
    let gi: GameInstance = this.GetGameInstance();
    let emptyNames: array<CName>;
    let entRef: EntityReference = CreateEntityReference(EdgerunnersConfig.CorpoPlazaTraumaAvNodeRef(), emptyNames);
    let globalRef: GlobalNodeRef = ResolveNodeRef(entRef.reference, Cast<GlobalNodeRef>(GlobalNodeID.GetRoot()));
    if !GlobalNodeRef.IsDefined(globalRef) {
      return null;
    }
    return GameInstance.FindEntityByID(gi, Cast<EntityID>(globalRef)) as VehicleObject;
  }

  private func TryBindCorpoPlazaTraumaAv() -> Bool {
    if IsDefined(this.m_traumaAv) && !this.m_traumaAv.IsDestroyed() && EntityID.IsDefined(this.m_traumaAvID) {
      return true;
    }
    let av: ref<VehicleObject> = this.m_attachedTraumaAv;
    if !IsDefined(av) || av.IsDestroyed() {
      av = this.ResolveCorpoPlazaTraumaAv();
    }
    if !IsDefined(av) || av.IsDestroyed() {
      return false;
    }
    this.InitializeTraumaAvForDescent(av);
    return true;
  }

  private func InitializeTraumaAvForDescent(av: ref<VehicleObject>) -> Void {
    if !IsDefined(av) || av.IsDestroyed() {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    this.m_attachedTraumaAv = av;
    this.m_traumaAv = av;
    this.m_traumaAvID = av.GetEntityID();
    let gm: ref<GodModeSystem> = GameInstance.GetGodModeSystem(gi);
    if IsDefined(gm) {
      gm.ClearGodMode(this.m_traumaAvID, n"EdgerunnersTraumaAv");
    }
    av.SetIsHackable(true);
    let avObj: ref<AVObject> = av as AVObject;
    if IsDefined(avObj) {
      avObj.TurnOnThrusters();
    }
    GameObjectEffectHelper.StartEffectEvent(av, n"thrusters", false, null);
    let audioSys: ref<AudioSystem> = GameInstance.GetAudioSystem(gi);
    if IsDefined(audioSys) {
      audioSys.Play(n"av_maxtac_start_descent");
    }
    this.m_traumaAvFlightStartTime = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(gi);
    if IsDefined(tp) {
      let rot: EulerAngles;
      rot.Yaw = this.m_traumaAvYaw;
      tp.Teleport(av, this.m_traumaAvFlightStartPos, rot);
    }
    FTLog("[Edgerunners2076] Initialized worldPopulationSpawnerNode Trauma Team AV (descending from Z+85m).");
  }

  private func ParkCorpoPlazaTraumaAvUnderground() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let av: ref<VehicleObject> = this.m_traumaAv;
    if !IsDefined(av) {
      av = this.m_attachedTraumaAv;
    }
    if !IsDefined(av) {
      av = this.ResolveCorpoPlazaTraumaAv();
    }
    if IsDefined(av) {
      let avObj: ref<AVObject> = av as AVObject;
      if IsDefined(avObj) {
        avObj.TurnOffThrusters();
      }
      let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(gi);
      if IsDefined(tp) {
        let zeroRot: EulerAngles;
        tp.Teleport(av, EdgerunnersConfig.CorpoPlazaTraumaAvParkPosition(), zeroRot);
      }
    }
  }

  private func ApplyFaradayWoundedSetup(npc: ref<NPCPuppet>) -> Void {
    if !IsDefined(npc) || npc.IsDead() {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    let gm: ref<GodModeSystem> = GameInstance.GetGodModeSystem(gi);
    if IsDefined(gm) {
      gm.ClearGodMode(npc.GetEntityID(), n"EdgerunnersFaraday");
    }
    let rmc: ref<ReactionManagerComponent> = npc.GetStimReactionComponent();
    if IsDefined(rmc) {
      rmc.EdgerunnersForceNoReactionPreset();
    }
    AISquadHelper.LeaveAllSquads(npc);
    let agent: ref<AttitudeAgent> = npc.GetAttitudeAgent();
    if IsDefined(agent) {
      agent.SetAttitudeGroupUnsavable(n"er2076_faraday");
    }
    let sps: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(gi);
    if IsDefined(sps) {
      sps.RequestSettingStatPoolValue(Cast<StatsObjectID>(npc.GetEntityID()), gamedataStatPoolType.Health, ClampF(this.m_faradayLastHpPct, 5.0, 25.0), null);
    }
    StatusEffectHelper.ApplyStatusEffect(npc, t"BaseStatusEffect.CrippledLegLeft");
    this.DispatchFaradayLimpToPad(npc);
  }

  private func DispatchFaradayLimpToPad(npc: ref<NPCPuppet>) -> Void {
    if !IsDefined(npc) || npc.IsDead() {
      return;
    }
    let padPos: Vector4 = EdgerunnersConfig.CorpoPlazaTraumaAvLandingPosition();
    padPos.Z = this.ProbeGroundZ(padPos.X, padPos.Y, padPos.Z);
    let moveCmd: ref<AIMoveToCommand> = new AIMoveToCommand();
    let spec: AIPositionSpec;
    let wp: WorldPosition;
    WorldPosition.SetVector4(wp, padPos);
    AIPositionSpec.SetWorldPosition(spec, wp);
    moveCmd.movementTarget = spec;
    moveCmd.movementType = moveMovementType.Walk;
    moveCmd.ignoreNavigation = false;
    moveCmd.useStart = true;
    moveCmd.useStop = true;
    moveCmd.desiredDistanceFromTarget = 3.0;
    moveCmd.finishWhenDestinationReached = true;
    moveCmd.ignoreInCombat = true;
    moveCmd.removeAfterCombat = false;
    AIComponent.SendCommand(npc, moveCmd);
    this.m_faradayLimpDispatched = true;
  }

  public func OnFaradaySettleTick() -> Void {
    this.m_faradaySettleDelayID = GetInvalidDelayID();
    if IsDefined(this.m_faradayPuppet) && !this.m_faradayPuppet.IsDead() && !this.m_faradayBoarded {
      this.ApplyFaradayWoundedSetup(this.m_faradayPuppet);
    }
  }

  private func SpawnTraumaTeamEscort() -> Void {
    if this.m_traumaEscortSpawned || this.m_traumaAvDestroyed {
      return;
    }
    this.m_traumaEscortSpawned = true;
    let gi: GameInstance = this.GetGameInstance();
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    if !IsDefined(pss) {
      return;
    }
    let padPos: Vector4 = EdgerunnersConfig.CorpoPlazaTraumaAvLandingPosition();
    let guardRec: TweakDBID = t"Character.Edgerunners2076_TraumaGuard";
    if !IsDefined(TweakDBInterface.GetCharacterRecord(guardRec)) {
      guardRec = t"Character.trauma_soldier_ranged2_dian_ma";
    }
    let medicRec: TweakDBID = t"Character.Edgerunners2076_TraumaMedic";
    if !IsDefined(TweakDBInterface.GetCharacterRecord(medicRec)) {
      medicRec = t"Character.trauma_rare_officer_chao_ma";
    }
    let offsetsX: array<Float>;
    let offsetsY: array<Float>;
    ArrayPush(offsetsX, -6.5); ArrayPush(offsetsY, 3.0);
    ArrayPush(offsetsX, 6.5);  ArrayPush(offsetsY, 2.5);
    ArrayPush(offsetsX, -3.5); ArrayPush(offsetsY, 6.0);
    let i: Int32 = 0;
    while i < 3 {
      let sp: Vector4;
      sp.X = padPos.X + offsetsX[i];
      sp.Y = padPos.Y + offsetsY[i];
      sp.Z = this.ProbeGroundZ(sp.X, sp.Y, padPos.Z);
      sp.W = 1.0;
      let xf: WorldTransform;
      WorldTransform.SetPosition(xf, sp);
      let rec: TweakDBID = i == 2 ? medicRec : guardRec;
      let req: Uint32 = pss.RequestUnitSpawn(rec, xf);
      if req != 0u {
        ArrayPush(this.m_traumaEscortReqIDs, req);
        if i == 2 {
          this.m_traumaMedicReqID = req;
        }
      }
      i += 1;
    }
  }

  public func TryHandleFaradayEvacSpawnFinished(requestResult: SpawnRequestResult) -> Bool {
    if this.m_faradayEvacState == 0 {
      return false;
    }
    let gi: GameInstance = this.GetGameInstance();
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    if this.m_faradayRequestID != 0u && requestResult.requestID == this.m_faradayRequestID {
      this.m_faradayRequestID = 0u;
      if requestResult.success && ArraySize(requestResult.spawnedObjects) > 0 {
        let npc: ref<NPCPuppet> = requestResult.spawnedObjects[0] as NPCPuppet;
        if IsDefined(npc) {
          this.m_faradayPuppet = npc;
          this.m_faradayID = npc.GetEntityID();
          this.ApplyFaradayWoundedSetup(npc);
          this.RegisterFaradayLiveMappinOnObject(npc, "Faraday", false);
          let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
          if IsDefined(ds) {
            this.m_faradaySettleDelayID = ds.DelayCallback(EdgerunnersFaradaySettleCallback.Create(this), 0.5, false);
          }
          if !this.m_faradayEvacVoPlayed {
            let fbFarEvac: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
            if IsDefined(fbFarEvac) {
              this.m_faradayEvacVoPlayed = true;
              fbFarEvac.PlayWave2VoiceLine("Faraday", n"Edgerunners2076_VO_faraday_001", "Trauma Team! Platinum priority—get that AV down here NOW!", "er2076_045", 4.5);
            }
          }
          FTLog("[Edgerunners2076] Spawned wounded Faraday on Arasaka-side Corpo Plaza.");
        }
      }
      return true;
    }
    let ei: Int32 = 0;
    while ei < ArraySize(this.m_traumaEscortReqIDs) {
      if this.m_traumaEscortReqIDs[ei] == requestResult.requestID {
        this.m_traumaEscortReqIDs[ei] = 0u;
        if requestResult.success && ArraySize(requestResult.spawnedObjects) > 0 {
          let escort: ref<NPCPuppet> = requestResult.spawnedObjects[0] as NPCPuppet;
          if IsDefined(escort) {
            AISquadHelper.LeaveAllSquads(escort);
            let eAgent: ref<AttitudeAgent> = escort.GetAttitudeAgent();
            if IsDefined(eAgent) {
              eAgent.SetAttitudeGroupUnsavable(n"er2076_trauma_escort");
              if IsDefined(this.m_faradayPuppet) && IsDefined(this.m_faradayPuppet.GetAttitudeAgent()) {
                eAgent.SetAttitudeTowards(this.m_faradayPuppet.GetAttitudeAgent(), EAIAttitude.AIA_Friendly);
              }
            }
            ArrayPush(this.m_traumaEscortPuppets, escort);
            ArrayPush(this.m_traumaEscortIDs, escort.GetEntityID());
            if this.m_traumaMedicReqID != 0u && requestResult.requestID == this.m_traumaMedicReqID {
              this.m_traumaMedicPuppet = escort;
              this.m_traumaMedicReqID = 0u;
            }
          }
        }
        return true;
      }
      ei += 1;
    }
    return false;
  }

  private func ScheduleNextFaradayFlightTick() -> Void {
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
    if !IsDefined(ds) {
      return;
    }
    if this.m_faradayFlightDelayID != GetInvalidDelayID() {
      ds.CancelCallback(this.m_faradayFlightDelayID);
      this.m_faradayFlightDelayID = GetInvalidDelayID();
    }
    this.m_faradayFlightDelayID = ds.DelayCallback(EdgerunnersFaradayFlightTickCallback.Create(this), 0.04, false);
  }

  public func OnFaradayFlightTick() -> Void {
    this.m_faradayFlightDelayID = GetInvalidDelayID();
    if this.m_faradayEvacState == 0 || this.m_traumaAvDestroyed {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    if this.m_faradayEvacState == 5 && now < this.m_traumaAvAbortedLiftoffAt {
      this.ScheduleNextFaradayFlightTick();
      return;
    }
    if this.m_faradayEvacState == 1 || this.m_faradayEvacState == 4 || this.m_faradayEvacState == 5 {
      if this.m_faradayEvacState == 1 && (!IsDefined(this.m_traumaAv) || this.m_traumaAv.IsDestroyed()) {
        this.TryBindCorpoPlazaTraumaAv();
      }
      if IsDefined(this.m_traumaAv) && !this.m_traumaAv.IsDestroyed() {
        this.m_faradayFlightNoAvTicks = 0;
        if this.m_faradayEvacState == 4 && now < this.m_traumaAvBrakePauseUntil {
          this.m_traumaAvFlightStartTime += 0.04;
          this.ScheduleNextFaradayFlightTick();
          return;
        }
        let elapsed: Float = MaxF(0.0, now - this.m_traumaAvFlightStartTime);
        let dur: Float = MaxF(1.0, this.m_traumaAvFlightDuration);
        let t: Float = ClampF(elapsed / dur, 0.0, 1.0);
        let eased: Float = (this.m_faradayEvacState == 1)
          ? (1.0 - (1.0 - t) * (1.0 - t))
          : (t * t);
        let curPos: Vector4;
        curPos.X = this.m_traumaAvFlightStartPos.X + (this.m_traumaAvFlightEndPos.X - this.m_traumaAvFlightStartPos.X) * eased;
        curPos.Y = this.m_traumaAvFlightStartPos.Y + (this.m_traumaAvFlightEndPos.Y - this.m_traumaAvFlightStartPos.Y) * eased;
        curPos.Z = this.m_traumaAvFlightStartPos.Z + (this.m_traumaAvFlightEndPos.Z - this.m_traumaAvFlightStartPos.Z) * eased;
        curPos.W = 1.0;
        let rot: EulerAngles;
        rot.Yaw = this.m_traumaAvYaw;
        let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(gi);
        if IsDefined(tp) {
          tp.Teleport(this.m_traumaAv, curPos, rot);
        }
        if this.m_hasFaradayLiveMappin && this.m_faradayLiveMappinOnAv {
          let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(gi);
          if IsDefined(ms) {
            let pinPos: Vector4 = curPos;
            pinPos.Z += 3.5;
            ms.SetMappinPosition(this.m_faradayLiveMappinID, pinPos);
          }
        }
        if t >= 1.0 {
          if this.m_faradayEvacState == 1 {
            this.m_faradayEvacState = 2; // LandedPerimeter
            let audioSys: ref<AudioSystem> = GameInstance.GetAudioSystem(gi);
            if IsDefined(audioSys) {
              audioSys.Play(n"av_maxtac_hover_idle");
            }
            this.SpawnTraumaTeamEscort();
            FTLog("[Edgerunners2076] Trauma Team AV landed on Arasaka-side plaza; deploying escort.");
          } else if this.m_faradayEvacState == 4 {
            this.OnFaradayAvEscaped();
          } else if this.m_faradayEvacState == 5 {
            this.CleanupFaradayEvacEncounter();
          }
          return;
        }
      } else {
        if this.m_faradayEvacState == 4 {
          this.OnFaradayAvEscaped();
          return;
        }
        if this.m_faradayEvacState == 5 {
          this.CleanupFaradayEvacEncounter();
          return;
        }
        if this.m_faradayEvacState == 1 {
          this.m_faradayFlightNoAvTicks += 1;
          if this.m_faradayFlightNoAvTicks >= 125 {
            this.m_faradayEvacState = 2;
            this.SpawnTraumaTeamEscort();
            FTLog("[Edgerunners2076] OnFaradayFlightTick: AV unavailable after ~5s; falling back to State 2 (on-foot perimeter).");
            return;
          }
        }
      }
      this.ScheduleNextFaradayFlightTick();
    }
  }

  private func BoardFaradayIntoTraumaAv() -> Void {
    if this.m_faradayBoarded {
      return;
    }
    this.m_faradayBoarded = true;
    let gi: GameInstance = this.GetGameInstance();
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    if IsDefined(pss) {
      if EntityID.IsDefined(this.m_faradayID) {
        pss.RequestDespawn(this.m_faradayID);
      }
      let i: Int32 = 0;
      while i < ArraySize(this.m_traumaEscortIDs) {
        if EntityID.IsDefined(this.m_traumaEscortIDs[i]) {
          pss.RequestDespawn(this.m_traumaEscortIDs[i]);
        }
        i += 1;
      }
    }
    let emptyID: EntityID;
    this.m_faradayPuppet = null;
    this.m_faradayID = emptyID;
    ArrayClear(this.m_traumaEscortPuppets);
    ArrayClear(this.m_traumaEscortIDs);
    if IsDefined(this.m_traumaAv) && !this.m_traumaAvDestroyed {
      this.RegisterFaradayLiveMappinOnObject(this.m_traumaAv, "Trauma Team AV (Faraday)", true);
    }
  }

  public func OnFaradayEvacCountdownExpired() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if !IsDefined(qs) || qs.GetFact(EdgerunnersFacts.FaradayKilled()) == 1 || this.m_traumaAvDestroyed || this.m_faradayEvacState == 0 {
      return;
    }
    this.BoardFaradayIntoTraumaAv();
    this.m_faradayEvacState = 4; // LiftoffEscape
    let startPos: Vector4 = IsDefined(this.m_traumaAv) ? this.m_traumaAv.GetWorldPosition() : EdgerunnersConfig.CorpoPlazaTraumaAvLandingPosition();
    let escOff: Vector4 = EdgerunnersConfig.TraumaAvEscapeOffset();
    let endPos: Vector4;
    endPos.X = startPos.X + escOff.X;
    endPos.Y = startPos.Y + escOff.Y;
    endPos.Z = startPos.Z + escOff.Z;
    endPos.W = 1.0;
    this.m_traumaAvFlightStartPos = startPos;
    this.m_traumaAvFlightEndPos = endPos;
    this.m_traumaAvFlightStartTime = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    this.m_traumaAvFlightDuration = EdgerunnersConfig.TraumaAvLiftoffDuration();
    let audioSys: ref<AudioSystem> = GameInstance.GetAudioSystem(gi);
    if IsDefined(audioSys) {
      audioSys.Play(n"av_maxtac_start_ascent");
    }
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if IsDefined(fb) {
      fb.ShowWarningBanner("TRAUMA TEAM AV LIFTING OFF — SHOOT IT DOWN OR SELF-DESTRUCT!", 4.5, SimpleMessageType.Boss, true);
    }
    this.ScheduleNextFaradayFlightTick();
    FTLog("[Edgerunners2076] Faraday Trauma Team AV lifting off (State 4, shootdown still counts as success).");
  }

  private func OnFaradayAvEscaped() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if IsDefined(stateSys) {
      stateSys.RecordFaradayEscaped();
    }
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if IsDefined(fb) {
      fb.ShowWarningBanner("FARADAY ESCAPED VIA TRAUMA TEAM AV — OPTIONAL OBJECTIVE FAILED", 4.5, SimpleMessageType.Negative, true);
    }
    this.CleanupFaradayEvacEncounter();
    this.SyncEdgerunnersJournalStage();
    FTLog("[Edgerunners2076] Faraday escaped via Trauma Team AV -> 04d_finish_faraday Failed.");
  }

  public func ApplyTraumaAvPlayerDamage(dmg: Float, instigator: wref<GameObject>) -> Void {
    if this.m_faradayEvacState == 0 || this.m_traumaAvDestroyed {
      return;
    }
    this.m_traumaAvHp -= MaxF(0.0, dmg);
    let maxHp: Float = EdgerunnersConfig.TraumaAvMaxHp();
    let pct: Float = ClampF((this.m_traumaAvHp / maxHp) * 100.0, 0.0, 100.0);
    if IsDefined(this.m_traumaAv) {
      let sps: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(this.GetGameInstance());
      if IsDefined(sps) {
        sps.RequestSettingStatPoolValue(Cast<StatsObjectID>(this.m_traumaAvID), gamedataStatPoolType.Health, pct, instigator);
      }
    }
    if pct <= 70.0 && this.m_traumaAvHp > 0.0 && !this.m_faradayAvUnderFireVoPlayed {
      let fbFarDmg: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(this.GetGameInstance());
      if IsDefined(fbFarDmg) {
        this.m_faradayAvUnderFireVoPlayed = true;
        fbFarDmg.PlayWave2VoiceLine("Faraday", n"Edgerunners2076_VO_faraday_002", "No, no—override the thrusters! Pull up before that merc shoots us down!", "er2076_046", 5.0);
      }
    }
    if this.m_traumaAvHp <= 0.0 {
      this.DetonateTraumaAv(instigator);
    }
  }

  public func ApplyTraumaAvBrakeStall() -> Int32 {
    if this.m_faradayEvacState == 0 || this.m_faradayEvacState == 5 || this.m_faradayEvacState == 6 || this.m_traumaAvDestroyed {
      return 0;
    }
    let gi: GameInstance = this.GetGameInstance();
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if this.m_traumaAvBrakeStalls >= 2 {
      if IsDefined(fb) {
        fb.ShowOnscreenMessage("TRAUMA AV THRUSTERS ALREADY REBOOTING", 2.5);
      }
      return 0;
    }
    this.m_traumaAvBrakeStalls += 1;
    let addedSec: Int32 = 0;
    let bannerMsg: String = "TRAUMA AV THRUSTERS STALLED (+15s)";
    if this.m_faradayEvacState == 4 {
      this.m_traumaAvBrakePauseUntil = EngineTime.ToFloat(GameInstance.GetSimTime(gi)) + 4.5;
      bannerMsg = "TRAUMA AV THRUSTERS STALLED (4.5s)";
    } else if IsDefined(stateSys) {
      addedSec = stateSys.AddFaradayEvacSeconds(EdgerunnersConfig.FaradayEvacBrakeStallSeconds());
    }
    if IsDefined(this.m_traumaAv) {
      GameObjectEffectHelper.StartEffectEvent(this.m_traumaAv, n"damage_sparks", false, null);
    }
    if IsDefined(fb) {
      fb.ShowWarningBanner(bannerMsg, 3.5, SimpleMessageType.Neutral, true);
      if !this.m_faradayAvUnderFireVoPlayed {
        this.m_faradayAvUnderFireVoPlayed = true;
        fb.PlayWave2VoiceLine("Faraday", n"Edgerunners2076_VO_faraday_002", "No, no—override the thrusters! Pull up before that merc shoots us down!", "er2076_046", 5.0);
      }
    }
    FTLog(s"[Edgerunners2076] ApplyTraumaAvBrakeStall: stalls=\(this.m_traumaAvBrakeStalls) newSecLeft=\(addedSec)");
    return addedSec;
  }

  public func DetonateTraumaAv(instigator: wref<GameObject>) -> Void {
    if this.m_traumaAvDestroyed || this.m_faradayEvacState == 0 {
      return;
    }
    let prevState: Int32 = this.m_faradayEvacState;
    this.m_traumaAvDestroyed = true;
    this.m_traumaAvHp = 0.0;
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let alreadyKilled: Bool = IsDefined(qs) && qs.GetFact(EdgerunnersFacts.FaradayKilled()) == 1;
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
    if this.m_faradayFlightDelayID != GetInvalidDelayID() && IsDefined(ds) {
      ds.CancelCallback(this.m_faradayFlightDelayID);
      this.m_faradayFlightDelayID = GetInvalidDelayID();
    }
    let avPos: Vector4 = EdgerunnersConfig.CorpoPlazaTraumaAvLandingPosition();
    if IsDefined(this.m_traumaAv) {
      avPos = this.m_traumaAv.GetWorldPosition();
      let avObj: ref<AVObject> = this.m_traumaAv as AVObject;
      if IsDefined(avObj) {
        avObj.TurnOffThrusters();
      }
      GameObjectEffectHelper.StartEffectEvent(this.m_traumaAv, n"explosion", false, null);
      let sps: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(gi);
      if IsDefined(sps) {
        sps.RequestSettingStatPoolValue(Cast<StatsObjectID>(this.m_traumaAvID), gamedataStatPoolType.Health, 0.0, instigator);
      }
    }
    let audioSys: ref<AudioSystem> = GameInstance.GetAudioSystem(gi);
    if IsDefined(audioSys) {
      audioSys.Play(n"v_car_explosion");
    }
    if IsDefined(ds) {
      this.m_traumaAvWreckDelayID = ds.DelayCallback(EdgerunnersTraumaAvWreckDespawnCallback.Create(this), 3.5, false);
    }

    if alreadyKilled || prevState == 5 {
      this.m_faradayEvacState = 0;
      this.SyncEdgerunnersJournalStage();
      FTLog("[Edgerunners2076] DetonateTraumaAv: empty Trauma AV destroyed after Faraday already eliminated.");
      return;
    }

    let faradayInBlast: Bool = this.m_faradayBoarded
      || prevState == 4
      || (IsDefined(this.m_faradayPuppet) && !this.m_faradayPuppet.IsDead() && Vector4.Distance(this.m_faradayPuppet.GetWorldPosition(), avPos) <= 14.0);

    if faradayInBlast {
      this.m_faradaySuppressFootBanner = true;
      if IsDefined(this.m_faradayPuppet) && !this.m_faradayPuppet.IsDead() {
        this.m_faradayPuppet.Kill(instigator, false, false);
      }
      this.m_faradaySuppressFootBanner = false;
      if IsDefined(stateSys) {
        stateSys.RecordFaradayKilled();
      }
      this.UnregisterFaradayLiveMappin();
      this.m_faradayEvacState = 0;
      this.SyncEdgerunnersJournalStage();
      if IsDefined(fb) {
        fb.ShowWarningBanner("TRAUMA TEAM AV DESTROYED — FARADAY ELIMINATED!", 4.5, SimpleMessageType.Reveal, true);
      }
      FTLog("[Edgerunners2076] DetonateTraumaAv: Faraday killed in AV explosion -> 04d_finish_faraday Succeeded.");
    } else {
      if IsDefined(stateSys) {
        stateSys.StopFaradayEvacCountdown();
      }
      this.m_faradayEvacState = 6; // StrandedOnFoot
      this.SyncEdgerunnersJournalStage();
      if IsDefined(fb) {
        fb.ShowWarningBanner("TRAUMA TEAM AV DESTROYED — FINISH FARADAY ON FOOT!", 4.0, SimpleMessageType.Neutral, true);
      }
      FTLog("[Edgerunners2076] DetonateTraumaAv: AV destroyed before boarding -> Faraday stranded on foot (State 6).");
    }
  }

  public func OnTraumaAvWreckDespawnTick() -> Void {
    this.m_traumaAvWreckDelayID = GetInvalidDelayID();
    this.ParkCorpoPlazaTraumaAvUnderground();
    let emptyID: EntityID;
    this.m_traumaAv = null;
    this.m_traumaAvID = emptyID;
  }

  public func OnFaradayPuppetDied(entityID: EntityID, killedByPlayer: Bool) -> Void {
    if this.m_faradayBoarded || !this.IsTrackedFaradayEntity(entityID) {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if IsDefined(stateSys) {
      stateSys.RecordFaradayKilled();
    }
    this.UnregisterFaradayLiveMappin();
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if IsDefined(fb) && !this.m_faradaySuppressFootBanner {
      fb.ShowWarningBanner("FARADAY ELIMINATED", 4.0, SimpleMessageType.Reveal, true);
    }
    if IsDefined(this.m_traumaAv) && !this.m_traumaAvDestroyed && this.m_faradayEvacState > 0 && this.m_faradayEvacState < 4 {
      this.m_faradayEvacState = 5; // AbortedEmptyLiftoff
      let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
      this.m_traumaAvAbortedLiftoffAt = now + 2.5;
      let startPos: Vector4 = this.m_traumaAv.GetWorldPosition();
      let escOff: Vector4 = EdgerunnersConfig.TraumaAvEscapeOffset();
      let endPos: Vector4;
      endPos.X = startPos.X + escOff.X;
      endPos.Y = startPos.Y + escOff.Y;
      endPos.Z = startPos.Z + escOff.Z;
      endPos.W = 1.0;
      this.m_traumaAvFlightStartPos = startPos;
      this.m_traumaAvFlightEndPos = endPos;
      this.m_traumaAvFlightStartTime = this.m_traumaAvAbortedLiftoffAt;
      this.m_traumaAvFlightDuration = 12.0;
      this.ScheduleNextFaradayFlightTick();
    } else {
      this.m_faradayEvacState = 0;
    }
    this.SyncEdgerunnersJournalStage();
    FTLog(s"[Edgerunners2076] OnFaradayPuppetDied: Faraday killed on foot (byPlayer=\(killedByPlayer)) -> 04d_finish_faraday Succeeded.");
  }

  public func TryHandleFaradayEvacDespawn(entityID: EntityID) -> Bool {
    if !EntityID.IsDefined(entityID) {
      return false;
    }
    if EntityID.IsDefined(this.m_faradayID) && Equals(this.m_faradayID, entityID) {
      let emptyID: EntityID;
      this.m_faradayPuppet = null;
      this.m_faradayID = emptyID;
      return true;
    }
    let i: Int32 = 0;
    while i < ArraySize(this.m_traumaEscortIDs) {
      if Equals(this.m_traumaEscortIDs[i], entityID) {
        let emptyEscortID: EntityID;
        this.m_traumaEscortIDs[i] = emptyEscortID;
        if i < ArraySize(this.m_traumaEscortPuppets) {
          this.m_traumaEscortPuppets[i] = null;
        }
        return true;
      }
      i += 1;
    }
    return false;
  }

  private func TickFaradayEvacEncounter(vPos: Vector4, player: ref<GameObject>, qs: ref<QuestsSystem>, stateSys: ref<EdgerunnersStateSystem>) -> Bool {
    if this.m_faradayEvacState == 0 {
      return false;
    }
    let gi: GameInstance = this.GetGameInstance();
    let padPos: Vector4 = EdgerunnersConfig.CorpoPlazaTraumaAvLandingPosition();
    let avAliveForEscape: Bool = this.m_faradayEvacState == 4 && IsDefined(this.m_traumaAv) && !this.m_traumaAv.IsDestroyed();
    if Vector4.Distance2D(vPos, padPos) > 150.0 && !avAliveForEscape {
      if qs.GetFact(EdgerunnersFacts.FaradayKilled()) == 0 && qs.GetFact(EdgerunnersFacts.FaradayEscaped()) == 0 {
        if !this.m_traumaAvDestroyed || qs.GetFact(EdgerunnersFacts.CorpoPlazaResolved()) == 1 {
          if IsDefined(stateSys) {
            stateSys.RecordFaradayEscaped();
          }
        }
      }
      this.CleanupFaradayEvacEncounter();
      this.SyncEdgerunnersJournalStage();
      return false;
    }
    if IsDefined(this.m_faradayPuppet) && !this.m_faradayPuppet.IsDead() {
      this.m_faradayLastPos = this.m_faradayPuppet.GetWorldPosition();
      let spsHp: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(gi);
      if IsDefined(spsHp) {
        let curHpPct: Float = spsHp.GetStatPoolValue(Cast<StatsObjectID>(this.m_faradayPuppet.GetEntityID()), gamedataStatPoolType.Health, true);
        if curHpPct > 0.0 && curHpPct < this.m_faradayLastHpPct {
          this.m_faradayLastHpPct = curHpPct;
        }
      }
    } else if !this.m_faradayBoarded
      && this.m_faradayEvacState >= 1
      && this.m_faradayEvacState <= 3
      && !IsDefined(this.m_faradayPuppet)
      && this.m_faradayRequestID == 0u
      && qs.GetFact(EdgerunnersFacts.FaradayKilled()) == 0
      && Vector4.Distance2D(vPos, this.m_faradayLastPos) <= 65.0 {
      let pssRespawn: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
      if IsDefined(pssRespawn) {
        let fRec: TweakDBID = t"Character.Edgerunners2076_Faraday";
        if !IsDefined(TweakDBInterface.GetCharacterRecord(fRec)) {
          fRec = t"Character.q000_corpo_jenkins";
        }
        let fPos: Vector4 = this.m_faradayLastPos;
        fPos.Z = this.ProbeGroundZ(fPos.X, fPos.Y, fPos.Z);
        let fXform: WorldTransform;
        WorldTransform.SetPosition(fXform, fPos);
        this.m_faradayRequestID = pssRespawn.RequestUnitSpawn(fRec, fXform);
        FTLog(s"[Edgerunners2076] TickFaradayEvacEncounter: re-requested Faraday at last pos (req=\(this.m_faradayRequestID)).");
      }
    }
    if this.m_hasFaradayLiveMappin {
      let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(gi);
      if IsDefined(ms) {
        if this.m_faradayLiveMappinOnAv && IsDefined(this.m_traumaAv) {
          let ap: Vector4 = this.m_traumaAv.GetWorldPosition();
          ap.Z += 3.5;
          ms.SetMappinPosition(this.m_faradayLiveMappinID, ap);
        } else if !this.m_faradayLiveMappinOnAv && IsDefined(this.m_faradayPuppet) && !this.m_faradayPuppet.IsDead() {
          let fp: Vector4 = this.m_faradayPuppet.GetWorldPosition();
          fp.Z += 2.1;
          ms.SetMappinPosition(this.m_faradayLiveMappinID, fp);
        }
      }
    }
    // Perimeter guards engage V if V closes within 22m of the landing pad.
    if IsDefined(player) && Vector4.Distance2D(vPos, padPos) <= 22.0 {
      let giIdx: Int32 = 0;
      while giIdx < ArraySize(this.m_traumaEscortPuppets) {
        let ep: ref<NPCPuppet> = this.m_traumaEscortPuppets[giIdx];
        if IsDefined(ep) && !ep.IsDead() && !ScriptedPuppet.IsDefeated(ep) {
          let ea: ref<AttitudeAgent> = ep.GetAttitudeAgent();
          if IsDefined(ea) && IsDefined(player.GetAttitudeAgent()) {
            ea.SetAttitudeTowards(player.GetAttitudeAgent(), EAIAttitude.AIA_Hostile);
          }
          TargetTrackingExtension.InjectThreat(ep, player, 1.0);
        }
        giIdx += 1;
      }
    }
    let secLeft: Int32 = qs.GetFact(EdgerunnersFacts.FaradayEvacSecondsLeft());
    if this.m_faradayEvacState == 2 && secLeft <= 30 {
      this.m_faradayEvacState = 3; // MedicPickup
      if !this.m_traumaMedicPickupSent && IsDefined(this.m_faradayPuppet) && !this.m_faradayPuppet.IsDead() {
        let medic: ref<NPCPuppet> = this.m_traumaMedicPuppet;
        if !IsDefined(medic) || medic.IsDead() {
          let mi: Int32 = 0;
          while mi < ArraySize(this.m_traumaEscortPuppets) {
            let candMedic: ref<NPCPuppet> = this.m_traumaEscortPuppets[mi];
            if IsDefined(candMedic) && !candMedic.IsDead() && !ScriptedPuppet.IsDefeated(candMedic) {
              medic = candMedic;
              break;
            }
            mi += 1;
          }
        }
        if IsDefined(medic) && !medic.IsDead() {
          this.m_traumaMedicPickupSent = true;
          let mCmd: ref<AIMoveToCommand> = new AIMoveToCommand();
          let mSpec: AIPositionSpec;
          let mWp: WorldPosition;
          WorldPosition.SetVector4(mWp, this.m_faradayPuppet.GetWorldPosition());
          AIPositionSpec.SetWorldPosition(mSpec, mWp);
          mCmd.movementTarget = mSpec;
          mCmd.movementType = moveMovementType.Sprint;
          mCmd.desiredDistanceFromTarget = 2.0;
          mCmd.finishWhenDestinationReached = true;
          AIComponent.SendCommand(medic, mCmd);
        }
      }
    }
    if this.m_faradayEvacState == 3 && !this.m_faradayBoarded {
      let nearPad: Bool = IsDefined(this.m_faradayPuppet) && !this.m_faradayPuppet.IsDead() && Vector4.Distance2D(this.m_faradayPuppet.GetWorldPosition(), padPos) <= 4.5;
      if secLeft <= 2 || nearPad {
        this.BoardFaradayIntoTraumaAv();
      }
    }
    return true;
  }

  // CET-safe instance wrappers for live GITL scenario faraday_trauma_av (no leading GameInstance arg).
  public func GetFaradayEvacDebugState() -> String {
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let fKilled: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.FaradayKilled()) : 0;
    let fEscaped: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.FaradayEscaped()) : 0;
    let evacActive: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.FaradayEvacActive()) : 0;
    let secLeft: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.FaradayEvacSecondsLeft()) : 0;
    let fDef: Bool = IsDefined(this.m_faradayPuppet);
    let fDead: Bool = fDef && this.m_faradayPuppet.IsDead();
    let fLive: Bool = fDef && !fDead;
    let fCrippled: Bool = fLive && StatusEffectSystem.ObjectHasStatusEffect(this.m_faradayPuppet, t"BaseStatusEffect.CrippledLegLeft");
    let avLive: Bool = IsDefined(this.m_traumaAv) && !this.m_traumaAvDestroyed;
    let avHack: Bool = avLive && this.m_traumaAv.IsHackable();
    let avZ: Float = 0.0;
    if avLive {
      let avPos: Vector4 = this.m_traumaAv.GetWorldPosition();
      avZ = avPos.Z;
    }
    let avIdDef: Bool = EntityID.IsDefined(this.m_traumaAvID);
    let ctrlReg: Bool = IsDefined(this.m_questTrackerCtrl);
    return s"state=\(this.m_faradayEvacState) killed=\(fKilled) escaped=\(fEscaped) evacActive=\(evacActive) sec=\(secLeft) fDef=\(fDef) fDead=\(fDead) fLive=\(fLive) fCrippled=\(fCrippled) boarded=\(this.m_faradayBoarded) avLive=\(avLive) avIdDef=\(avIdDef) avHack=\(avHack) avHp=\(RoundF(this.m_traumaAvHp)) avZ=\(avZ) ctrlReg=\(ctrlReg) barVis=\(this.m_lastFaradayBarVisible) barText='\(this.m_lastFaradayBarText)'";
  }

  public func TriggerFaradayBrakeStallTest() -> Int32 {
    return this.ApplyTraumaAvBrakeStall();
  }

  public func AdvanceFaradayToLiftoffTest() -> Void {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGameInstance());
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(this.GetGameInstance());
    if IsDefined(stateSys) {
      stateSys.CancelFaradayEvacCountdownTimer();
    }
    if IsDefined(qs) {
      qs.SetFact(EdgerunnersFacts.FaradayEvacSecondsLeft(), 0);
      qs.SetFact(EdgerunnersFacts.FaradayEvacActive(), 2);
    }
    this.OnFaradayEvacCountdownExpired();
    this.PushFaradayHudBarNow();
  }

  public func SelfDestructTraumaAvTest() -> Void {
    this.DetonateTraumaAv(this.GetLocalPlayer());
  }

  public func DamageTraumaAvTest(dmg: Float) -> Float {
    this.ApplyTraumaAvPlayerDamage(dmg, this.GetLocalPlayer());
    return this.m_traumaAvHp;
  }

  public func GetTraumaAvQuickHackDebugState() -> String {
    if !IsDefined(this.m_traumaAv) || this.m_traumaAvDestroyed {
      return "av=missing explode=false explodeActive=false brake=false brakeActive=false count=0";
    }
    let ps: ref<VehicleComponentPS> = this.m_traumaAv.GetVehiclePS();
    if !IsDefined(ps) {
      return "ps=missing explode=false explodeActive=false brake=false brakeActive=false count=0";
    }
    let ctx: GetActionsContext;
    ctx.requestType = gamedeviceRequestType.Remote;
    ctx.processInitiatorObject = this.GetLocalPlayer();
    let actions: array<ref<DeviceAction>>;
    ps.GetQuickHackActions(actions, ctx);
    let hasExplode: Bool = false;
    let explodeActive: Bool = false;
    let expReason: String = "";
    let hasBrake: Bool = false;
    let brakeActive: Bool = false;
    let brkReason: String = "";
    let i: Int32 = 0;
    while i < ArraySize(actions) {
      let sda: ref<ScriptableDeviceAction> = actions[i] as ScriptableDeviceAction;
      if IsDefined(sda) {
        let actId: TweakDBID = sda.GetObjectActionID();
        if actId == t"DeviceAction.VehicleExplodeClassHack" {
          hasExplode = true;
          explodeActive = !sda.IsInactive();
          expReason = sda.GetInactiveReason();
        } else if actId == t"DeviceAction.VehicleForceBrakesClassHack" {
          hasBrake = true;
          brakeActive = !sda.IsInactive();
          brkReason = sda.GetInactiveReason();
        }
      }
      i += 1;
    }
    return s"explode=\(hasExplode) explodeActive=\(explodeActive) expReason='\(expReason)' brake=\(hasBrake) brakeActive=\(brakeActive) brkReason='\(brkReason)' count=\(ArraySize(actions))";
  }

  public func TriggerH10DeskPillsChoiceTest(selIdx: Int32) -> Void {
    this.HandleH10DeskPillsChoice(selIdx);
  }

  public func GetH10DeskPillsDebugState() -> String {
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let emptyNames: array<CName>;
    let omegaEntObj: ref<Entity> = this.m_h10OmegaBottleObj;
    if !IsDefined(omegaEntObj) {
      let omegaRef: EntityReference = CreateEntityReference(EdgerunnersConfig.H10DeskOmegaBottleNodeRef(), emptyNames);
      let omegaGlobal: GlobalNodeRef = ResolveNodeRef(omegaRef.reference, Cast<GlobalNodeRef>(GlobalNodeID.GetRoot()));
      if GlobalNodeRef.IsDefined(omegaGlobal) {
        omegaEntObj = GameInstance.FindEntityByID(gi, Cast<EntityID>(omegaGlobal));
      }
    }
    let omegaEnt: Bool = IsDefined(omegaEntObj);
    let omegaVis: Bool = false;
    if omegaEnt {
      let cOmega: ref<IComponent> = omegaEntObj.FindComponentByName(n"Mesh8120");
      if IsDefined(cOmega) {
        omegaVis = cOmega.IsEnabled();
      }
    }
    let pseudoEntObj: ref<Entity> = this.m_h10PseudoBottleObj;
    if !IsDefined(pseudoEntObj) {
      let pseudoRef: EntityReference = CreateEntityReference(EdgerunnersConfig.H10DeskPseudoBottleNodeRef(), emptyNames);
      let pseudoGlobal: GlobalNodeRef = ResolveNodeRef(pseudoRef.reference, Cast<GlobalNodeRef>(GlobalNodeID.GetRoot()));
      if GlobalNodeRef.IsDefined(pseudoGlobal) {
        pseudoEntObj = GameInstance.FindEntityByID(gi, Cast<EntityID>(pseudoGlobal));
      }
    }
    let pseudoEnt: Bool = IsDefined(pseudoEntObj);
    let pseudoVis: Bool = false;
    if pseudoEnt {
      let cPseudo: ref<IComponent> = pseudoEntObj.FindComponentByName(n"Mesh8120");
      if IsDefined(cPseudo) {
        pseudoVis = cPseudo.IsEnabled();
      }
    }
    let hubLive: Bool = this.IsCustomDialogLiveOnBlackboard(207609);
    let possessed: Int32 = IsDefined(qs) ? qs.GetFact(n"isPlayerPossessedByJohnny") : -1;
    let postSup: Bool = EdgerunnersStateSystem.IsPostMikoshiJohnnySuppressed(gi);
    return s"omegaEnt=\(omegaEnt) pseudoEnt=\(pseudoEnt) omegaVis=\(omegaVis) pseudoVis=\(pseudoVis) hubLive=\(hubLive) possessed=\(possessed) postSup=\(postSup)";
  }

  public func GetPlayabilityAndQuestSpotCheckState() -> String {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let playerPuppet: ref<PlayerPuppet> = player as PlayerPuppet;
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);

    let recStr: String = IsDefined(playerPuppet) ? TDBID.ToStringDEBUG(playerPuppet.GetRecordID()) : "none";
    let poss: Int32 = IsDefined(qs) ? qs.GetFact(n"isPlayerPossessedByJohnny") : -1;
    let postSup: Bool = EdgerunnersStateSystem.IsPostMikoshiJohnnySuppressed(gi);
    let tier: Int32 = IsDefined(playerPuppet) ? PlayerPuppet.GetSceneTier(playerPuppet) : -1;

    let ftSys: ref<FastTravelSystem> = GameInstance.GetScriptableSystemsContainer(gi).Get(n"FastTravelSystem") as FastTravelSystem;
    let ftEnabled: Bool = IsDefined(ftSys) && ftSys.IsFastTravelEnabled();
    let vehRestr: Bool = VehicleSystem.IsSummoningVehiclesRestricted(gi);
    let phoneRestr: Bool = IsDefined(player) && StatusEffectSystem.ObjectHasStatusEffectWithTag(player, n"NoPhone");
    let hubBlocked: Bool = IsDefined(player) && StatusEffectSystem.ObjectHasStatusEffect(player, t"GameplayRestriction.BlockAllHubMenu");
    let noWeapons: Bool = IsDefined(player) && StatusEffectSystem.ObjectHasStatusEffect(player, t"GameplayRestriction.NoWeapons");
    let noCombat: Bool = IsDefined(player) && StatusEffectSystem.ObjectHasStatusEffect(player, t"GameplayRestriction.NoCombat");
    let gm: ref<GodModeSystem> = GameInstance.GetGodModeSystem(gi);
    let godInvuln: Bool = IsDefined(gm) && IsDefined(player) && gm.HasGodMode(player.GetEntityID(), gameGodModeType.Invulnerable);

    let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(gi);
    let ammoHg: Int32 = (IsDefined(ts) && IsDefined(player)) ? ts.GetItemQuantity(player, ItemID.FromTDBID(t"Ammo.HandgunAmmo")) : -1;
    let ammoRf: Int32 = (IsDefined(ts) && IsDefined(player)) ? ts.GetItemQuantity(player, ItemID.FromTDBID(t"Ammo.RifleAmmo")) : -1;
    let ammoSg: Int32 = (IsDefined(ts) && IsDefined(player)) ? ts.GetItemQuantity(player, ItemID.FromTDBID(t"Ammo.ShotgunAmmo")) : -1;
    let ammoSn: Int32 = (IsDefined(ts) && IsDefined(player)) ? ts.GetItemQuantity(player, ItemID.FromTDBID(t"Ammo.SniperRifleAmmo")) : -1;

    let eqSlot0: Bool = false;
    if IsDefined(player) {
      let eqData: ref<EquipmentSystemPlayerData> = EquipmentSystem.GetData(player);
      if IsDefined(eqData) {
        eqSlot0 = ItemID.IsValid(eqData.GetItemInEquipSlot(gamedataEquipmentArea.Weapon, 0));
      }
    }
    let invWeapCount: Int32 = 0;
    if IsDefined(ts) && IsDefined(player) {
      let invItems: array<wref<gameItemData>>;
      ts.GetItemList(player, invItems);
      let invWeapons: array<wref<gameItemData>>;
      RPGManager.ExtractItemsOfEquipArea(gamedataEquipmentArea.Weapon, invItems, invWeapons);
      invWeapCount = ArraySize(invWeapons);
    }

    let activeQuests: Int32 = 0;
    let activeTierAJohnny: Int32 = 0;
    let failedTierAJohnny: Int32 = 0;
    let succeededTierAJohnny: Int32 = 0;
    let activeNonJohnny: Int32 = 0;
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    if IsDefined(jm) {
      let ctxAct: JournalRequestContext;
      ctxAct.stateFilter.active = true;
      let actEntries: array<wref<JournalEntry>>;
      jm.GetQuests(ctxAct, actEntries);
      activeQuests = ArraySize(actEntries);
      let ai: Int32 = 0;
      while ai < activeQuests {
        let ae: wref<JournalEntry> = actEntries[ai];
        if IsDefined(ae) {
          let aqid: String = ae.GetId();
          if IsDefined(stateSys) && stateSys.IsTierAJohnnyQuestId(aqid) {
            activeTierAJohnny += 1;
          } else {
            activeNonJohnny += 1;
          }
        }
        ai += 1;
      }

      let ctxFail: JournalRequestContext;
      ctxFail.stateFilter.failed = true;
      let failEntries: array<wref<JournalEntry>>;
      jm.GetQuests(ctxFail, failEntries);
      let fi: Int32 = 0;
      while fi < ArraySize(failEntries) {
        let fe: wref<JournalEntry> = failEntries[fi];
        if IsDefined(fe) && IsDefined(stateSys) && stateSys.IsTierAJohnnyQuestId(fe.GetId()) {
          failedTierAJohnny += 1;
        }
        fi += 1;
      }

      let ctxSucc: JournalRequestContext;
      ctxSucc.stateFilter.succeeded = true;
      let succEntries: array<wref<JournalEntry>>;
      jm.GetQuests(ctxSucc, succEntries);
      let si: Int32 = 0;
      while si < ArraySize(succEntries) {
        let se: wref<JournalEntry> = succEntries[si];
        if IsDefined(se) && IsDefined(stateSys) && stateSys.IsTierAJohnnyQuestId(se.GetId()) {
          succeededTierAJohnny += 1;
        }
        si += 1;
      }
    }

    let steveLive: Bool = IsDefined(castSys) && IsDefined(castSys.GetLivePuppetForRole(EdgerunnersCastRole.Steve));
    let passengerAway: Int32 = IsDefined(qs) ? qs.GetFact(n"passenger_johnnyisaway") : -1;
    let tourCancelled: Int32 = IsDefined(qs) ? qs.GetFact(n"q101_johnny_tour_cancelled") : -1;

    return s"rec=\(recStr) poss=\(poss) postSup=\(postSup) tier=\(tier) ftEnabled=\(ftEnabled) vehRestr=\(vehRestr) phoneRestr=\(phoneRestr) hubBlocked=\(hubBlocked) noWeapons=\(noWeapons) noCombat=\(noCombat) godInvuln=\(godInvuln) ammoHg=\(ammoHg) ammoRf=\(ammoRf) ammoSg=\(ammoSg) ammoSn=\(ammoSn) eqSlot0=\(eqSlot0) invWeap=\(invWeapCount) activeQuests=\(activeQuests) activeTierAJohnny=\(activeTierAJohnny) failedTierAJohnny=\(failedTierAJohnny) succeededTierAJohnny=\(succeededTierAJohnny) activeNonJohnny=\(activeNonJohnny) steveLive=\(steveLive) steveSpawned=\(this.m_steveStairsSpawned) passengerAway=\(passengerAway) tourCancelled=\(tourCancelled)";
  }

  // ===========================================================================
  // Post-Corpo-Plaza Sunset Motel Crew Reunion Hangout
  // ===========================================================================

  public const func IsTrackedReunionSuv(vehID: EntityID) -> Bool {
    return EntityID.IsDefined(vehID)
      && EntityID.IsDefined(this.m_reunionSuvID)
      && Equals(vehID, this.m_reunionSuvID);
  }

  public const func ShouldSuppressReunionSuvEarlyInit(vehicleObject: ref<WheeledObject>) -> Bool {
    if !IsDefined(vehicleObject) {
      return false;
    }
    if this.IsTrackedReunionSuv(vehicleObject.GetEntityID()) {
      return true;
    }
    return this.m_reunionSuvRequestID != 0u
      && vehicleObject.GetRecordID() == EdgerunnersConfig.GetawaySuvRecordID();
  }

  public func OnReunionSuvDestroyed() -> Void {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGameInstance());
    if IsDefined(qs) {
      qs.SetFact(EdgerunnersFacts.GetawaySuvDestroyed(), 1);
    }
    FTLog("[Edgerunners2076] OnReunionSuvDestroyed: parked Sunset Motel getaway SUV destroyed -> latched edgerunners_getaway_suv_destroyed = 1.");
  }

  private func GetReunionCrewSlotPosition(role: EdgerunnersCastRole) -> Vector4 {
    // Semicircular social positions facing Panam's spot (1633.0, -779.0, 50.0).
    if Equals(role, EdgerunnersCastRole.Falco) {
      return this.MakeGroundPos(1628.8, -778.8, 50.0);
    }
    if Equals(role, EdgerunnersCastRole.Lucy) {
      return this.MakeGroundPos(1629.5, -776.2, 50.0);
    }
    if Equals(role, EdgerunnersCastRole.David) {
      return this.MakeGroundPos(1631.4, -774.6, 50.0);
    }
    if Equals(role, EdgerunnersCastRole.Rebecca) {
      return this.MakeGroundPos(1633.8, -773.8, 50.0);
    }
    return this.MakeGroundPos(1630.0, -776.0, 50.0);
  }

  private func SpawnReunionParkedSuv() -> Void {
    if this.m_reunionSuvRequestID != 0u || (IsDefined(this.m_reunionSuv) && !this.m_reunionSuv.IsDestroyed()) {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    if !IsDefined(pss) {
      return;
    }
    let vehRec: TweakDBID = EdgerunnersConfig.GetawaySuvRecordID();
    if !IsDefined(TweakDBInterface.GetVehicleRecord(vehRec)) {
      vehRec = t"Vehicle.v_standard3_chevalier_emperor";
    }
    let throwawayRec: TweakDBID = t"Character.ncpd_police_pistol_ma";
    if !IsDefined(TweakDBInterface.GetCharacterRecord(throwawayRec)) && IsDefined(castSys) {
      throwawayRec = castSys.ResolveSpawnRecordID(EdgerunnersCastRole.Falco);
    }
    let passengers: array<TweakDBID>;
    ArrayPush(passengers, throwawayRec);

    let distRange: Vector2;
    distRange.X = 35.0;
    distRange.Y = 85.0;
    let strategy: ref<BaseStrategyRequest> = GetToPlayerFromAnywhereStrategyRequest.Create(distRange, 35.0);
    let reqID: Uint32 = pss.RequestChaseVehicle(vehRec, passengers, strategy);
    if reqID != 0u {
      this.m_reunionSuvRequestID = reqID;
      FTLog(s"[Edgerunners2076] SpawnReunionParkedSuv: RequestChaseVehicle issued (reqID=\(reqID)).");
    }
  }

  public func TryHandleReunionSuvSpawnFinished(requestResult: SpawnRequestResult) -> Bool {
    if this.m_reunionSuvRequestID == 0u || requestResult.requestID != this.m_reunionSuvRequestID {
      return false;
    }
    this.m_reunionSuvRequestID = 0u;
    if !requestResult.success || ArraySize(requestResult.spawnedObjects) == 0 {
      return true;
    }
    let gi: GameInstance = this.GetGameInstance();
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(gi);

    let spawnedVeh: ref<VehicleObject> = null;
    let i: Int32 = 0;
    while i < ArraySize(requestResult.spawnedObjects) {
      let obj: ref<GameObject> = requestResult.spawnedObjects[i];
      if IsDefined(obj) {
        let veh: ref<VehicleObject> = obj as VehicleObject;
        if IsDefined(veh) && !IsDefined(spawnedVeh) {
          spawnedVeh = veh;
        } else {
          let npc: ref<NPCPuppet> = obj as NPCPuppet;
          if IsDefined(npc) && IsDefined(pss) {
            pss.RequestDespawn(npc.GetEntityID());
          }
        }
      }
      i += 1;
    }
    if !IsDefined(spawnedVeh) {
      return true;
    }
    if !this.m_reunionSpawned {
      if IsDefined(pss) {
        pss.RequestDespawnVehicleAndPassengers(spawnedVeh);
      }
      return true;
    }
    this.m_reunionSuv = spawnedVeh;
    this.m_reunionSuvID = spawnedVeh.GetEntityID();
    if IsDefined(pss) {
      pss.InterruptAllActionAndCommands(spawnedVeh);
    }
    let parkPos: Vector4 = EdgerunnersConfig.SunsetMotelParkedSuvPosition();
    parkPos.Z = this.ProbeGroundZ(parkPos.X, parkPos.Y, parkPos.Z);
    let parkRot: EulerAngles;
    parkRot.Yaw = EdgerunnersConfig.SunsetMotelParkedSuvYaw();
    if IsDefined(tp) {
      tp.Teleport(spawnedVeh, parkPos, parkRot);
    }
    spawnedVeh.ForceBrakesUntilStoppedOrFor(300.0);
    spawnedVeh.TurnEngineOn(false);
    FTLog("[Edgerunners2076] TryHandleReunionSuvSpawnFinished: parked intact getaway SUV in Sunset Motel courtyard.");
    return true;
  }

  public func TryHandleReunionSuvDespawn(entityID: EntityID) -> Bool {
    if EntityID.IsDefined(this.m_reunionSuvID) && Equals(entityID, this.m_reunionSuvID) {
      let emptyID: EntityID;
      this.m_reunionSuv = null;
      this.m_reunionSuvID = emptyID;
      return true;
    }
    return false;
  }

  private func SpawnOrAdoptReunionMember(castSys: ref<EdgerunnersCastSystem>, role: EdgerunnersCastRole, slotPos: Vector4, facePos: Vector4) -> Void {
    if !IsDefined(castSys) {
      return;
    }
    let motelAnchor: Vector4 = EdgerunnersConfig.BadlandsSpawnPosition();
    let existing: ref<NPCPuppet> = castSys.GetLivePuppetForRole(role);
    if IsDefined(existing) && !existing.IsDead() && !ScriptedPuppet.IsDefeated(existing)
      && Vector4.Distance2D(existing.GetWorldPosition(), motelAnchor) <= 65.0 {
      NPCPuppet.ChangeHighLevelState(existing, gamedataNPCHighLevelState.Relaxed);
      if Equals(role, EdgerunnersCastRole.Lucy) {
        castSys.ApplyLucyAppearanceAndJacket(existing);
      }
      return;
    }
    castSys.SpawnCastMemberAt(role, slotPos, facePos, false, true);
  }

  private func SpawnSunsetMotelReunion(qs: ref<QuestsSystem>, stateSys: ref<EdgerunnersStateSystem>, castSys: ref<EdgerunnersCastSystem>) -> Void {
    if !IsDefined(qs) || !IsDefined(stateSys) || !IsDefined(castSys) {
      return;
    }
    this.m_reunionSpawned = true;
    this.m_reunionHealTicks = 0;
    this.m_reunionHealAttempts = 0;
    let panamPos: Vector4 = this.MakeGroundPos(1633.0, -779.0, 50.0);
    let centerFace: Vector4 = this.MakeGroundPos(1631.0, -776.0, 50.0);

    // Hosts (each checked independently — zero nesting, zero resurrections).
    if qs.GetFact(EdgerunnersFacts.PanamDead()) == 0 {
      this.SpawnOrAdoptReunionMember(castSys, EdgerunnersCastRole.Panam, panamPos, centerFace);
    }
    if qs.GetFact(EdgerunnersFacts.MitchDead()) == 0 {
      let mitchPos: Vector4 = this.MakeGroundPos(1631.0, -772.0, 50.0);
      this.SpawnOrAdoptReunionMember(castSys, EdgerunnersCastRole.Mitch, mitchPos, panamPos);
    }
    if qs.GetFact(EdgerunnersFacts.OzobDead()) == 0
      && qs.GetFact(n"mq025_ozob_exploded") == 0
      && qs.GetFact(EdgerunnersFacts.OzobHangoutStage()) != 3 {
      let ozobPos: Vector4 = EdgerunnersConfig.SunsetMotelOzobWallPosition();
      ozobPos.Z = this.ProbeGroundZ(ozobPos.X, ozobPos.Y, ozobPos.Z);
      this.SpawnOrAdoptReunionMember(castSys, EdgerunnersCastRole.Ozob, ozobPos, centerFace);
      this.m_ozobMotelSandwichDropped = false;
      let dsOzob: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
      if IsDefined(dsOzob) {
        dsOzob.DelayCallback(EdgerunnersOzobMotelEatSetupCallback.Create(this), 0.5, false);
      }
    }

    // Surviving Edgerunners crew (each checked independently — zero resurrections).
    if qs.GetFact(EdgerunnersFacts.FalcoDead()) == 0 {
      this.SpawnOrAdoptReunionMember(castSys, EdgerunnersCastRole.Falco, this.GetReunionCrewSlotPosition(EdgerunnersCastRole.Falco), panamPos);
    }
    if !stateSys.IsLucyDead() {
      this.SpawnOrAdoptReunionMember(castSys, EdgerunnersCastRole.Lucy, this.GetReunionCrewSlotPosition(EdgerunnersCastRole.Lucy), panamPos);
    }
    if !stateSys.IsDavidDead() {
      this.SpawnOrAdoptReunionMember(castSys, EdgerunnersCastRole.David, this.GetReunionCrewSlotPosition(EdgerunnersCastRole.David), panamPos);
    }
    if !stateSys.IsRebeccaDead() {
      this.SpawnOrAdoptReunionMember(castSys, EdgerunnersCastRole.Rebecca, this.GetReunionCrewSlotPosition(EdgerunnersCastRole.Rebecca), panamPos);
    }
    // Saved & living Kiwi on Sunset Motel 2nd-floor balcony (RAW Z — never ground-probe).
    if qs.GetFact(EdgerunnersFacts.KiwiSaved()) == 1 && qs.GetFact(EdgerunnersFacts.KiwiDead()) == 0 {
      this.SpawnOrAdoptReunionMember(
        castSys,
        EdgerunnersCastRole.Kiwi,
        EdgerunnersConfig.SunsetMotelKiwiBalconyPosition(),
        EdgerunnersConfig.SunsetMotelKiwiBalconyLookTarget()
      );
    }

    // Parked intact getaway SUV if not destroyed.
    if qs.GetFact(EdgerunnersFacts.GetawaySuvDestroyed()) == 0 {
      if !IsDefined(this.m_reunionSuv) || this.m_reunionSuv.IsDestroyed() {
        this.SpawnReunionParkedSuv();
      }
    }
    FTLog("[Edgerunners2076] SpawnSunsetMotelReunion: spawned/adopted surviving Sunset Motel crew reunion hangout.");
  }

  private func DespawnSunsetMotelReunionOnLeave(castSys: ref<EdgerunnersCastSystem>) -> Void {
    // Despawn ONLY living, undefeated reunion NPCs so corpses persist if V killed someone.
    let roles: array<EdgerunnersCastRole>;
    ArrayPush(roles, EdgerunnersCastRole.Panam);
    ArrayPush(roles, EdgerunnersCastRole.Mitch);
    ArrayPush(roles, EdgerunnersCastRole.Ozob);
    ArrayPush(roles, EdgerunnersCastRole.Falco);
    ArrayPush(roles, EdgerunnersCastRole.Lucy);
    ArrayPush(roles, EdgerunnersCastRole.David);
    ArrayPush(roles, EdgerunnersCastRole.Rebecca);
    ArrayPush(roles, EdgerunnersCastRole.Kiwi);
    let i: Int32 = 0;
    while i < ArraySize(roles) {
      this.DespawnLivingTransitRole(castSys, roles[i]);
      i += 1;
    }
    this.ClearScrollableDialogHub(207610);
    this.ClearScrollableDialogHub(207611);
    this.ClearScrollableDialogHub(207612);
    this.CancelMotelRomanceTrapTimers();
    this.m_reunionHealTicks = 0;
    this.m_reunionHealAttempts = 0;
    this.CleanupSunsetMotelReunion();
    FTLog("[Edgerunners2076] DespawnSunsetMotelReunionOnLeave: despawned living reunion actors & parked SUV on leave (>125m).");
  }

  private func TickSunsetMotelReunion(vPos: Vector4, player: ref<GameObject>, qs: ref<QuestsSystem>, stateSys: ref<EdgerunnersStateSystem>, castSys: ref<EdgerunnersCastSystem>) -> Bool {
    if !IsDefined(qs) || !IsDefined(stateSys) || !IsDefined(castSys) {
      return false;
    }
    let postCorpoReady: Bool = this.IsCorpoPlazaComplete(qs)
      && !this.m_corpoPlazaActive
      && this.m_badlandsWave == 0
      && this.m_getawaySuvState == 0;
    if !postCorpoReady {
      return false;
    }
    if qs.GetFact(EdgerunnersFacts.CrewArrivedMotel()) == 0 {
      qs.SetFact(EdgerunnersFacts.CrewArrivedMotel(), 1);
    }

    let distMotel: Float = Vector4.Distance2D(vPos, EdgerunnersConfig.BadlandsSpawnPosition());
    if !this.m_reunionSpawned {
      if distMotel <= EdgerunnersConfig.SunsetMotelReunionSpawnRadius()
        && this.IsStaticTerrainStreamedAtPlayer(player) {
        this.SpawnSunsetMotelReunion(qs, stateSys, castSys);
      }
      return true;
    }

    if IsDefined(this.m_reunionSuv) && this.m_reunionSuv.IsDestroyed()
      && qs.GetFact(EdgerunnersFacts.GetawaySuvDestroyed()) == 0 {
      this.OnReunionSuvDestroyed();
    }

    // Bounded missing-member self-heal when PreventionSpawnSystem drops a late spawn in the initial reunion burst.
    if distMotel <= 55.0 {
      let needReb: Bool = !stateSys.IsRebeccaDead() && !IsDefined(castSys.GetLivePuppetForRole(EdgerunnersCastRole.Rebecca));
      let needLucy: Bool = !stateSys.IsLucyDead() && !IsDefined(castSys.GetLivePuppetForRole(EdgerunnersCastRole.Lucy));
      let needDavid: Bool = !stateSys.IsDavidDead() && !IsDefined(castSys.GetLivePuppetForRole(EdgerunnersCastRole.David));
      let needKiwi: Bool = qs.GetFact(EdgerunnersFacts.KiwiSaved()) == 1
        && qs.GetFact(EdgerunnersFacts.KiwiDead()) == 0
        && !IsDefined(castSys.GetLivePuppetForRole(EdgerunnersCastRole.Kiwi));
      if needReb || needLucy || needDavid || needKiwi {
        this.m_reunionHealTicks += 1;
        if this.m_reunionHealTicks >= 8 && this.m_reunionHealAttempts < 3 {
          this.m_reunionHealTicks = 0;
          this.m_reunionHealAttempts += 1;
          let healPanamPos: Vector4 = this.MakeGroundPos(1633.0, -779.0, 50.0);
          if needReb {
            castSys.DespawnCastRole(EdgerunnersCastRole.Rebecca);
            castSys.SpawnCastMemberAt(EdgerunnersCastRole.Rebecca, this.GetReunionCrewSlotPosition(EdgerunnersCastRole.Rebecca), healPanamPos, false, true);
          }
          if needLucy {
            castSys.DespawnCastRole(EdgerunnersCastRole.Lucy);
            castSys.SpawnCastMemberAt(EdgerunnersCastRole.Lucy, this.GetReunionCrewSlotPosition(EdgerunnersCastRole.Lucy), healPanamPos, false, true);
          }
          if needDavid {
            castSys.DespawnCastRole(EdgerunnersCastRole.David);
            castSys.SpawnCastMemberAt(EdgerunnersCastRole.David, this.GetReunionCrewSlotPosition(EdgerunnersCastRole.David), healPanamPos, false, true);
          }
          if needKiwi {
            castSys.DespawnCastRole(EdgerunnersCastRole.Kiwi);
            castSys.SpawnCastMemberAt(EdgerunnersCastRole.Kiwi, EdgerunnersConfig.SunsetMotelKiwiBalconyPosition(), EdgerunnersConfig.SunsetMotelKiwiBalconyLookTarget(), false, true);
          }
          FTLog(s"[Edgerunners2076] Sunset Motel reunion self-heal attempt \(this.m_reunionHealAttempts)/3 (reb=\(needReb) lucy=\(needLucy) david=\(needDavid) kiwi=\(needKiwi)).");
        }
      } else {
        this.m_reunionHealTicks = 0;
      }
    }

    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(this.GetGameInstance());
    this.TickSunsetMotelRomanceTraps(vPos, player, qs, stateSys, castSys, fb);

    let playerPuppetGreet: ref<PlayerPuppet> = player as PlayerPuppet;
    let inCombatReunion: Bool = IsDefined(playerPuppetGreet) && playerPuppetGreet.IsInCombat();
    let romanceHubOpen: Bool = this.m_activeDialogHubID == 207610 || this.m_activeDialogHubID == 207611 || this.m_activeDialogHubID == 207612;
    if distMotel <= 14.0 && !inCombatReunion && !romanceHubOpen && IsDefined(fb) {
      if !this.m_reunionDavidGreetPlayed && qs.GetFact(EdgerunnersFacts.DavidDead()) == 0 {
        this.m_reunionDavidGreetPlayed = true;
        fb.PlayWave2VoiceLine("David", n"Edgerunners2076_VO_david_007", "Still can't believe we walked out of Corpo Plaza. You saved all of us, V.", "er2076_031", 5.2);
        if !this.m_reunionFalcoGreetPlayed && qs.GetFact(EdgerunnersFacts.FalcoDead()) == 0 {
          let dsReuFalco: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
          if IsDefined(dsReuFalco) {
            if this.m_reunionFalcoVoDelayID != GetInvalidDelayID() {
              dsReuFalco.CancelDelay(this.m_reunionFalcoVoDelayID);
            }
            this.m_reunionFalcoVoDelayID = dsReuFalco.DelayCallback(
              EdgerunnersWave2VoiceDelayCallback.Create(this, 5),
              5.3,
              false
            );
          }
        }
      } else if !this.m_reunionFalcoGreetPlayed && qs.GetFact(EdgerunnersFacts.DavidDead()) != 0 && qs.GetFact(EdgerunnersFacts.FalcoDead()) == 0 {
        this.m_reunionFalcoGreetPlayed = true;
        fb.PlayWave2VoiceLine("Falco", n"Edgerunners2076_VO_falco_002", "Good to see you in one piece, V. Crew owes you a big one.", "er2076_044", 4.8);
      }
    }

    // Belt-and-braces proximity + velocity bump fallback for wall-leaning Ozob eating his half-eaten sandwich.
    if !this.m_ozobMotelSandwichDropped {
      let ozobEat: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Ozob);
      let playerPuppet: ref<PlayerPuppet> = player as PlayerPuppet;
      if IsDefined(ozobEat) && ozobEat.IsAttached() && !ozobEat.IsDead() && IsDefined(playerPuppet) {
        let oPos: Vector4 = ozobEat.GetWorldPosition();
        let d2: Float = Vector4.Distance2D(vPos, oPos);
        let dz: Float = AbsF(vPos.Z - oPos.Z);
        let pVel: Vector4 = playerPuppet.GetVelocity();
        if d2 <= 1.05 && dz <= 1.5 && Vector4.Length2D(pVel) >= 1.2 {
          this.OnOzobMotelBumped(ozobEat);
        }
      }
    }

    if distMotel > EdgerunnersConfig.SunsetMotelReunionDespawnRadius() {
      this.DespawnSunsetMotelReunionOnLeave(castSys);
    }
    return true;
  }

  // ===========================================================================
  // Post-Smasher Sunset Motel Romance Traps (Hubs 207610 / 207611 / 207612)
  // & Lucy David's Jacket Transmog/Inventory Theft
  // ===========================================================================

  private func CancelMotelRomanceTrapTimers() -> Void {
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
    if IsDefined(ds) {
      if this.m_rebeccaMotelReplyDelayID != GetInvalidDelayID() {
        ds.CancelCallback(this.m_rebeccaMotelReplyDelayID);
      }
      if this.m_rebeccaMotelShootDelayID != GetInvalidDelayID() {
        ds.CancelCallback(this.m_rebeccaMotelShootDelayID);
      }
      if this.m_kiwiBalconyTrapDelayID != GetInvalidDelayID() {
        ds.CancelCallback(this.m_kiwiBalconyTrapDelayID);
      }
      if this.m_lucyMotelReplyDelayID != GetInvalidDelayID() {
        ds.CancelCallback(this.m_lucyMotelReplyDelayID);
      }
    }
    this.m_rebeccaMotelReplyDelayID = GetInvalidDelayID();
    this.m_rebeccaMotelShootDelayID = GetInvalidDelayID();
    this.m_rebeccaMotelShootActive = false;
    this.m_kiwiBalconyTrapDelayID = GetInvalidDelayID();
    this.m_kiwiBalconyTrapPhase = 0;
    this.m_lucyMotelReplyDelayID = GetInvalidDelayID();
    this.m_lucyMotelTrapActive = false;
  }

  private func TickSunsetMotelRomanceTraps(
    vPos: Vector4,
    player: ref<GameObject>,
    qs: ref<QuestsSystem>,
    stateSys: ref<EdgerunnersStateSystem>,
    castSys: ref<EdgerunnersCastSystem>,
    fb: ref<EdgerunnersFeedbackSystem>
  ) -> Void {
    if !IsDefined(player) || !IsDefined(qs) || !IsDefined(stateSys) || !IsDefined(castSys) {
      return;
    }
    let playerPuppet: ref<PlayerPuppet> = player as PlayerPuppet;
    let inCombat: Bool = IsDefined(playerPuppet) && playerPuppet.IsInCombat();
    let inHighTier: Bool = IsDefined(playerPuppet) && PlayerPuppet.GetSceneTier(playerPuppet) >= 3;
    let busy: Bool = inCombat || inHighTier || this.m_rebeccaMotelShootActive || this.m_kiwiBalconyTrapPhase != 0 || this.m_lucyMotelTrapActive;
    if busy {
      this.ClearScrollableDialogHub(207610);
      this.ClearScrollableDialogHub(207611);
      this.ClearScrollableDialogHub(207612);
      return;
    }

    let reb: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Rebecca);
    let kiwi: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Kiwi);
    let lucy: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Lucy);

    let bestHub: Int32 = 0;
    let bestDist: Float = 2.6;

    if IsDefined(reb) && reb.IsAttached() && !reb.IsDead() && !ScriptedPuppet.IsDefeated(reb) {
      let rp: Vector4 = reb.GetWorldPosition();
      let dR: Float = Vector4.Distance2D(vPos, rp);
      if dR < bestDist && AbsF(vPos.Z - rp.Z) <= 2.2 {
        bestDist = dR;
        bestHub = 207610;
      }
    }
    if IsDefined(kiwi) && kiwi.IsAttached() && !kiwi.IsDead() && !ScriptedPuppet.IsDefeated(kiwi)
      && qs.GetFact(EdgerunnersFacts.KiwiBalconyTrapDone()) == 0 {
      let kp: Vector4 = kiwi.GetWorldPosition();
      let dK: Float = Vector4.Distance2D(vPos, kp);
      if dK < bestDist && AbsF(vPos.Z - kp.Z) <= 2.2 {
        bestDist = dK;
        bestHub = 207611;
      }
    }
    if IsDefined(lucy) && lucy.IsAttached() && !lucy.IsDead() && !ScriptedPuppet.IsDefeated(lucy)
      && qs.GetFact(EdgerunnersFacts.LucyMotelRejected()) == 0 {
      let lp: Vector4 = lucy.GetWorldPosition();
      let dL: Float = Vector4.Distance2D(vPos, lp);
      if dL < bestDist && AbsF(vPos.Z - lp.Z) <= 2.2 {
        bestDist = dL;
        bestHub = 207612;
      }
    }

    if bestHub != 207610 { this.ClearScrollableDialogHub(207610); }
    if bestHub != 207611 { this.ClearScrollableDialogHub(207611); }
    if bestHub != 207612 { this.ClearScrollableDialogHub(207612); }

    let flirtPrompt: String = IsDefined(fb) ? fb.GetMotelFlirtChoiceText() : "Wanna head to Room 102 with me?";
    if bestHub == 207610 && !this.IsCustomDialogLiveOnBlackboard(207610) {
      let cR: ListChoiceData;
      cR.inputActionName = n"None";
      cR.localizedName = flirtPrompt;
      let choicesR: array<ListChoiceData>;
      ArrayPush(choicesR, cR);
      this.ShowScrollableDialogHub(207610, "Rebecca", choicesR, 0);
    } else if bestHub == 207611 && !this.IsCustomDialogLiveOnBlackboard(207611) {
      let cK: ListChoiceData;
      cK.inputActionName = n"None";
      cK.localizedName = flirtPrompt;
      let choicesK: array<ListChoiceData>;
      ArrayPush(choicesK, cK);
      this.ShowScrollableDialogHub(207611, "Kiwi", choicesK, 0);
    } else if bestHub == 207612 && !this.IsCustomDialogLiveOnBlackboard(207612) {
      let cL: ListChoiceData;
      cL.inputActionName = n"None";
      cL.localizedName = flirtPrompt;
      let choicesL: array<ListChoiceData>;
      ArrayPush(choicesL, cL);
      this.ShowScrollableDialogHub(207612, "Lucy", choicesL, 0);
    }
  }

  private func HandleRebeccaMotelRomanceChoice(selIdx: Int32) -> Void {
    if selIdx != 0 || this.m_rebeccaMotelShootActive {
      return;
    }
    this.ClearScrollableDialogHub(207610);
    let gi: GameInstance = this.GetGameInstance();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    let player: ref<GameObject> = this.GetLocalPlayer();
    let reb: ref<NPCPuppet> = IsDefined(castSys) ? castSys.GetLivePuppetForRole(EdgerunnersCastRole.Rebecca) : null;
    if !IsDefined(reb) || reb.IsDead() || !IsDefined(player) {
      return;
    }
    this.m_rebeccaMotelShootActive = true;
    if IsDefined(fb) {
      fb.PlayVFlirtLine();
    }
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
    if IsDefined(ds) {
      this.m_rebeccaMotelReplyDelayID = ds.DelayCallback(
        EdgerunnersRebeccaMotelReplyCallback.Create(this),
        2.1,
        false
      );
    }
  }

  public func OnRebeccaMotelReplyTick() -> Void {
    this.m_rebeccaMotelReplyDelayID = GetInvalidDelayID();
    if !this.m_rebeccaMotelShootActive {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    let player: ref<GameObject> = this.GetLocalPlayer();
    let reb: ref<NPCPuppet> = IsDefined(castSys) ? castSys.GetLivePuppetForRole(EdgerunnersCastRole.Rebecca) : null;
    if !IsDefined(reb) || reb.IsDead() || !IsDefined(player) {
      this.m_rebeccaMotelShootActive = false;
      return;
    }
    if IsDefined(fb) {
      fb.PlayVoiceLine("Rebecca", n"Edgerunners2076_VO_rebecca_003", "...Are you fucking kidding me?", n"mus_custom_radio_ratatata", 2.5);
    }

    // Force Guts draw + Alerted stance + aim directly at V.
    NPCPuppet.ChangeHighLevelState(reb, gamedataNPCHighLevelState.Alerted);
    castSys.EquipRebeccaGutsShotgun(reb);
    let aiComp: ref<AIHumanComponent> = reb.GetAIControllerComponent();
    if IsDefined(aiComp) {
      let eqCmd: ref<AIEquipCommand> = new AIEquipCommand();
      eqCmd.slotId = t"AttachmentSlots.WeaponRight";
      eqCmd.itemId = t"Items.Preset_Carnage_Edgerunners";
      eqCmd.failIfItemNotFound = false;
      aiComp.SendCommand(eqCmd);

      let emptyNames: array<CName>;
      let aimCmd: ref<AIAimAtTargetCommand> = new AIAimAtTargetCommand();
      aimCmd.targetOverridePuppetRef = CreateEntityReference("#player", emptyNames);
      aimCmd.duration = 2.0;
      aiComp.SendCommand(aimCmd);
    }

    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
    if IsDefined(ds) {
      this.m_rebeccaMotelShootDelayID = ds.DelayCallback(
        EdgerunnersRebeccaMotelShootCallback.Create(this),
        1.6,
        false
      );
    }
  }

  public func OnRebeccaMotelShootTick() -> Void {
    this.m_rebeccaMotelShootDelayID = GetInvalidDelayID();
    if !this.m_rebeccaMotelShootActive {
      return;
    }
    this.m_rebeccaMotelShootActive = false;
    let gi: GameInstance = this.GetGameInstance();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    let player: ref<GameObject> = this.GetLocalPlayer();
    let reb: ref<NPCPuppet> = IsDefined(castSys) ? castSys.GetLivePuppetForRole(EdgerunnersCastRole.Rebecca) : null;
    if !IsDefined(player) || !IsDefined(fb) {
      return;
    }
    if IsDefined(reb) && !reb.IsDead() {
      let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(gi);
      if IsDefined(ts) {
        let wpnObj: ref<WeaponObject> = ts.GetItemInSlot(reb, t"AttachmentSlots.WeaponRight") as WeaponObject;
        if IsDefined(wpnObj) {
          WeaponObject.TriggerWeaponEffects(wpnObj, gamedataFxAction.Shoot);
        }
      }
    }
    fb.TriggerRebeccaShotgunFlatline(player);
  }

  private func HandleKiwiBalconyRomanceChoice(selIdx: Int32) -> Void {
    if selIdx != 0 || this.m_kiwiBalconyTrapPhase != 0 {
      return;
    }
    this.ClearScrollableDialogHub(207611);
    this.m_kiwiBalconyTrapPhase = 1;
    let gi: GameInstance = this.GetGameInstance();
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if IsDefined(fb) {
      fb.PlayVFlirtLine();
    }
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
    if IsDefined(ds) {
      this.m_kiwiBalconyTrapDelayID = ds.DelayCallback(
        EdgerunnersKiwiBalconyTrapCallback.Create(this, 1),
        2.1,
        false
      );
    }
  }

  public func OnKiwiBalconyTrapStep(step: Int32) -> Void {
    this.m_kiwiBalconyTrapDelayID = GetInvalidDelayID();
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    let player: ref<GameObject> = this.GetLocalPlayer();
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
    if !IsDefined(qs) || !IsDefined(castSys) || !IsDefined(fb) || !IsDefined(player) {
      this.m_kiwiBalconyTrapPhase = 0;
      return;
    }

    if step == 1 {
      if this.m_kiwiBalconyTrapPhase != 1 {
        return;
      }
      let kiwi1: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Kiwi);
      if !IsDefined(kiwi1) || kiwi1.IsDead() {
        this.m_kiwiBalconyTrapPhase = 0;
        return;
      }
      fb.PlayVoiceLine("Kiwi", n"Edgerunners2076_VO_kiwi_002", "Sure, room 102.", n"cp_intro_temp_sfx_music_start", 4.0);
      this.m_kiwiBalconyTrapPhase = 2;
      if IsDefined(ds) {
        this.m_kiwiBalconyTrapDelayID = ds.DelayCallback(
          EdgerunnersKiwiBalconyTrapCallback.Create(this, 2),
          0.25,
          false
        );
      }
      return;
    }

    if step == 2 {
      if this.m_kiwiBalconyTrapPhase != 2 {
        return;
      }
      let kiwi2: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Kiwi);
      let playerPuppet: ref<PlayerPuppet> = player as PlayerPuppet;
      if !IsDefined(kiwi2) || kiwi2.IsDead() || (IsDefined(playerPuppet) && playerPuppet.IsInCombat()) {
        this.m_kiwiBalconyTrapPhase = 0;
        return;
      }
      let vPos: Vector4 = player.GetWorldPosition();
      let kPos: Vector4 = kiwi2.GetWorldPosition();
      let dist2D: Float = Vector4.Distance2D(vPos, kPos);
      if dist2D > 45.0 {
        this.m_kiwiBalconyTrapPhase = 0;
        return;
      }
      let camSys: ref<CameraSystem> = GameInstance.GetCameraSystem(gi);
      let camFwd: Vector4 = IsDefined(camSys) ? camSys.GetActiveCameraForward() : player.GetWorldForward();
      let toKiwi: Vector4 = kPos - vPos;
      let dot: Float = Vector4.Dot2D(Vector4.Normalize2D(camFwd), Vector4.Normalize2D(toKiwi));
      let turnedAway: Bool = dot < -0.17;
      let walkedAway: Bool = dist2D > 10.0 && dist2D <= 45.0;
      if !turnedAway && !walkedAway {
        if IsDefined(ds) {
          this.m_kiwiBalconyTrapDelayID = ds.DelayCallback(
            EdgerunnersKiwiBalconyTrapCallback.Create(this, 2),
            0.25,
            false
          );
        }
        return;
      }

      // Resolve real-time NetWatch Netdriver buy price BEFORE teleport while Kiwi is alive on balcony (NO level limit).
      this.m_kiwiBalconyTrapPhase = 3;
      let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(gi);
      let mult: Float = qs.GetFact(n"kab_05_bribe_accepted") >= 1 ? 0.8 : 1.0;
      let cost: Int32 = 0;
      if IsDefined(ts) {
        let deckTdbid: TweakDBID = t"Items.AdvancedNetwatchNetdriverMKLegendary";
        ts.GiveItem(kiwi2, ItemID.FromTDBID(deckTdbid), 1);
        let liveDeck: wref<gameItemData> = ts.GetItemDataByTDBID(kiwi2, deckTdbid);
        if IsDefined(liveDeck) {
          cost = RPGManager.CalculateBuyPrice(gi, kiwi2, liveDeck.GetID(), mult);
        }
        ts.RemoveItemByTDBID(kiwi2, deckTdbid, 99, true);
      }
      if cost <= 0 {
        cost = Cast<Int32>(EdgerunnersConfig.KiwiNetdriverFallbackBasePrice() * mult);
      }

      let eddies: Int32 = IsDefined(ts) ? ts.GetItemQuantity(player, MarketSystem.Money()) : 0;
      if cost > (eddies / 2) {
        if IsDefined(ts) {
          ts.GiveItem(player, MarketSystem.Money(), 10);
        }
        qs.SetFact(EdgerunnersFacts.KiwiNetdriverPity(), 1);
        qs.SetFact(EdgerunnersFacts.KiwiNetdriverDelta(), 10);
        this.m_kiwiBalconyLastPity = true;
      } else {
        if IsDefined(ts) && cost > 0 {
          ts.RemoveItem(player, MarketSystem.Money(), cost);
        }
        qs.SetFact(EdgerunnersFacts.KiwiNetdriverPity(), 0);
        qs.SetFact(EdgerunnersFacts.KiwiNetdriverDelta(), cost);
        this.m_kiwiBalconyLastPity = false;
      }

      fb.StartSystemCollapseKnockoutEffects();
      if IsDefined(ds) {
        this.m_kiwiBalconyTrapDelayID = ds.DelayCallback(
          EdgerunnersKiwiBalconyTrapCallback.Create(this, 3),
          2.0,
          false
        );
      }
      FTLog(s"[Edgerunners2076] Kiwi balcony System Collapse triggered (cost=\(cost), eddies=\(eddies), pity=\(this.m_kiwiBalconyLastPity)).");
      return;
    }

    if step == 3 {
      castSys.TeleportToVikClinic();
      fb.ClearSpikedBdKnockoutEffects();
      qs.SetFact(EdgerunnersFacts.KiwiBalconyTrapDone(), 1);
      if IsDefined(ds) {
        this.m_kiwiBalconyTrapDelayID = ds.DelayCallback(
          EdgerunnersKiwiBalconyTrapCallback.Create(this, 4),
          1.5,
          false
        );
      }
      return;
    }

    if step == 4 {
      this.m_kiwiBalconyTrapPhase = 0;
      let isPity: Bool = qs.GetFact(EdgerunnersFacts.KiwiNetdriverPity()) >= 1;
      let msgPath: String = isPity
        ? "contacts/edgerunners_kiwi/kiwi_thread/msg_kiwi_room102_pity"
        : "contacts/edgerunners_kiwi/kiwi_thread/msg_kiwi_room102_charged";
      this.SendNativePhoneSms("contacts/edgerunners_kiwi", "contacts/edgerunners_kiwi/kiwi_thread", msgPath);
      FTLog(s"[Edgerunners2076] Kiwi balcony Room 102 SMS sent (pity=\(isPity), delta=\(qs.GetFact(EdgerunnersFacts.KiwiNetdriverDelta()))).");
    }
  }

  private func PlayerHasDavidJacket(gi: GameInstance, player: ref<GameObject>) -> Bool {
    if !IsDefined(player) {
      return false;
    }
    let jacketTdbid: TweakDBID = t"Items.MQ049_martinez_jacket";
    let eqSys: ref<EquipmentSystem> = EquipmentSystem.GetInstance(player);
    if IsDefined(eqSys) {
      let equipped: ItemID = eqSys.GetItemInEquipSlot(player, gamedataEquipmentArea.OuterChest, 0);
      if ItemID.IsValid(equipped) && ItemID.GetTDBID(equipped) == jacketTdbid {
        return true;
      }
      let activeVis: ItemID = eqSys.GetActiveVisualItem(player, gamedataEquipmentArea.OuterChest);
      if ItemID.IsValid(activeVis) && ItemID.GetTDBID(activeVis) == jacketTdbid {
        return true;
      }
    }
    let ws: ref<WardrobeSystem> = GameInstance.GetWardrobeSystem(gi);
    if IsDefined(ws) {
      let sets: array<ref<ClothingSet>> = ws.GetClothingSets();
      let s: Int32 = 0;
      while s < ArraySize(sets) {
        let cs: ref<ClothingSet> = sets[s];
        if IsDefined(cs) {
          let j: Int32 = 0;
          while j < ArraySize(cs.clothingList) {
            if ItemID.IsValid(cs.clothingList[j].visualItem)
              && ItemID.GetTDBID(cs.clothingList[j].visualItem) == jacketTdbid {
              return true;
            }
            j += 1;
          }
        }
        s += 1;
      }
    }
    let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(gi);
    if IsDefined(ts) {
      let inv: array<wref<gameItemData>>;
      ts.GetItemList(player, inv);
      let i: Int32 = 0;
      while i < ArraySize(inv) {
        if IsDefined(inv[i]) && ItemID.GetTDBID(inv[i].GetID()) == jacketTdbid {
          return true;
        }
        i += 1;
      }
    }
    return false;
  }

  private func StripDavidJacketFromPlayer(gi: GameInstance, player: ref<GameObject>) -> Void {
    if !IsDefined(player) {
      return;
    }
    let jacketTdbid: TweakDBID = t"Items.MQ049_martinez_jacket";
    let eqSys: ref<EquipmentSystem> = EquipmentSystem.GetInstance(player);
    if IsDefined(eqSys) {
      let equipped: ItemID = eqSys.GetItemInEquipSlot(player, gamedataEquipmentArea.OuterChest, 0);
      if ItemID.IsValid(equipped) && ItemID.GetTDBID(equipped) == jacketTdbid {
        EquipmentSystem.RequestUnequipItem(player, gamedataEquipmentArea.OuterChest, 0);
      }
      let activeVis: ItemID = eqSys.GetActiveVisualItem(player, gamedataEquipmentArea.OuterChest);
      if ItemID.IsValid(activeVis) && ItemID.GetTDBID(activeVis) == jacketTdbid {
        let unVisReq: ref<UnequipVisualsRequest> = new UnequipVisualsRequest();
        unVisReq.owner = player;
        unVisReq.area = gamedataEquipmentArea.OuterChest;
        unVisReq.removeItem = false;
        eqSys.QueueRequest(unVisReq);
      }
    }

    let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(gi);
    if IsDefined(ts) {
      let inv: array<wref<gameItemData>>;
      ts.GetItemList(player, inv);
      let i: Int32 = 0;
      while i < ArraySize(inv) {
        if IsDefined(inv[i]) && ItemID.GetTDBID(inv[i].GetID()) == jacketTdbid {
          ts.RemoveItem(player, inv[i].GetID(), inv[i].GetQuantity());
        }
        i += 1;
      }
      ts.RemoveItemByTDBID(player, jacketTdbid, 99, true);
    }

    // Mutate saved Wardrobe ClothingSets via PushBackClothingSet upsert (NEVER DeleteClothingSet on active set!).
    let ws: ref<WardrobeSystem> = GameInstance.GetWardrobeSystem(gi);
    if IsDefined(ws) {
      let activeIdx: gameWardrobeClothingSetIndex = ws.GetActiveClothingSetIndex();
      let sets: array<ref<ClothingSet>> = ws.GetClothingSets();
      let s: Int32 = 0;
      while s < ArraySize(sets) {
        let cs: ref<ClothingSet> = sets[s];
        if IsDefined(cs) {
          let modified: Bool = false;
          let j: Int32 = 0;
          while j < ArraySize(cs.clothingList) {
            if ItemID.IsValid(cs.clothingList[j].visualItem)
              && ItemID.GetTDBID(cs.clothingList[j].visualItem) == jacketTdbid {
              cs.clothingList[j].visualItem = ItemID.None();
              modified = true;
            }
            j += 1;
          }
          if modified {
            ws.PushBackClothingSet(cs);
            if Equals(cs.setID, activeIdx) && IsDefined(eqSys) {
              let eqSetReq: ref<EquipWardrobeSetRequest> = new EquipWardrobeSetRequest();
              eqSetReq.owner = player;
              eqSetReq.setID = activeIdx;
              eqSys.QueueRequest(eqSetReq);
            }
          }
        }
        s += 1;
      }
    }
  }

  private func ApplyDirectShortCircuitZap(gi: GameInstance, player: ref<GameObject>, damagePct: Float, minRemainPct: Float) -> Void {
    if !IsDefined(player) {
      return;
    }
    GameObjectEffectHelper.StartEffectEvent(player, n"hacking_glitch_heavy");
    GameObjectEffectHelper.StartEffectEvent(player, n"hacks_brain_bolt");
    GameObjectEffectHelper.StartEffectEvent(player, n"hacking_interference_shot");
    let sps: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(gi);
    if IsDefined(sps) {
      let pid: StatsObjectID = Cast<StatsObjectID>(player.GetEntityID());
      let curPct: Float = sps.GetStatPoolValue(pid, gamedataStatPoolType.Health, true);
      let targetPct: Float = MaxF(minRemainPct, curPct - damagePct);
      let delta: Float = targetPct - curPct;
      if delta < 0.0 {
        sps.RequestChangingStatPoolValue(pid, gamedataStatPoolType.Health, delta, player, false, true);
      }
    }
  }

  private func HandleLucyMotelRomanceChoice(selIdx: Int32) -> Void {
    if selIdx != 0 || this.m_lucyMotelTrapActive {
      return;
    }
    this.ClearScrollableDialogHub(207612);
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    let player: ref<GameObject> = this.GetLocalPlayer();
    if !IsDefined(qs) || !IsDefined(stateSys) || !IsDefined(player) {
      return;
    }
    this.m_lucyMotelTrapActive = true;
    if IsDefined(fb) {
      fb.PlayVFlirtLine();
    }
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
    if IsDefined(ds) {
      this.m_lucyMotelReplyDelayID = ds.DelayCallback(
        EdgerunnersLucyMotelReplyCallback.Create(this),
        2.1,
        false
      );
    }
  }

  public func OnLucyMotelReplyTick() -> Void {
    this.m_lucyMotelReplyDelayID = GetInvalidDelayID();
    if !this.m_lucyMotelTrapActive {
      return;
    }
    this.m_lucyMotelTrapActive = false;
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    let player: ref<GameObject> = this.GetLocalPlayer();
    if !IsDefined(qs) || !IsDefined(stateSys) || !IsDefined(player) {
      return;
    }

    qs.SetFact(EdgerunnersFacts.LucyMotelRejected(), 1);
    let davidDead: Bool = stateSys.IsDavidDead();
    let hasJacket: Bool = davidDead && this.PlayerHasDavidJacket(gi, player);

    if hasJacket {
      this.ApplyDirectShortCircuitZap(gi, player, 55.0, 15.0);
      if IsDefined(fb) {
        fb.PlayVoiceLine("Lucy", n"Edgerunners2076_VO_lucy_002", "Take his jacket off. You don't get to wear that.", n"mus_e3_asian_market_02", 4.0);
        fb.TriggerRelicSeizure(6.5, "RELIC MALFUNCTION — NEURAL OVERLOAD DETECTED");
      }
      this.StripDavidJacketFromPlayer(gi, player);
      qs.SetFact(EdgerunnersFacts.LucyTookDavidJacket(), 1);
      if IsDefined(castSys) {
        let lucy: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Lucy);
        if IsDefined(lucy) && !lucy.IsDead() {
          castSys.ApplyLucyAppearanceAndJacket(lucy);
        }
      }
      FTLog("[Edgerunners2076] Lucy motel romance trap: David dead + V had David's jacket -> heavy Short Circuit + non-Johnny Relic Seizure + jacket stripped & equipped on Lucy.");
    } else {
      this.ApplyDirectShortCircuitZap(gi, player, 25.0, 20.0);
      if IsDefined(fb) {
        if !davidDead {
          fb.PlayVoiceLine("Lucy", n"Edgerunners2076_VO_lucy_003", "Really? David's standing right there.", n"mus_e3_gomorrah_club_01", 3.5);
        } else {
          fb.PlayVoiceLine("Lucy", n"Edgerunners2076_VO_lucy_004", "Don't. Just... leave me alone, V.", n"mus_e3_gomorrah_club_01_inside_cut", 3.5);
        }
      }
      FTLog(s"[Edgerunners2076] Lucy motel romance trap: normal Short Circuit zap (davidDead=\(davidDead)).");
    }
  }

  public static func FormatKiwiDynamicSms(raw: String) -> String {
    let resolved: String = GetLocalizedText(raw);
    if StrLen(resolved) == 0 {
      resolved = raw;
    }
    if !StrContains(resolved, "{AMOUNT}") {
      return resolved;
    }
    let gi: GameInstance = GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let amount: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.KiwiNetdriverDelta()) : 0;
    return StrReplaceAll(resolved, "{AMOUNT}", IntToString(amount));
  }

  public static func IsDavidJacketTransmogLocked(gi: GameInstance) -> Bool {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if !IsDefined(qs) {
      return false;
    }
    return qs.GetFact(EdgerunnersFacts.LucyTookDavidJacket()) >= 1
      && qs.GetFact(EdgerunnersFacts.LucyDavidJacketDropped()) == 0;
  }

  private func CleanupSunsetMotelReunion() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    if IsDefined(pss) {
      if this.m_reunionSuvRequestID != 0u {
        pss.CancelSpawnRequest(this.m_reunionSuvRequestID);
      }
      if IsDefined(this.m_reunionSuv) {
        pss.RequestDespawnVehicleAndPassengers(this.m_reunionSuv);
      }
    }
    let emptyID: EntityID;
    this.m_reunionSpawned = false;
    this.m_reunionHealTicks = 0;
    this.m_reunionHealAttempts = 0;
    this.m_ozobMotelSandwichDropped = false;
    this.m_reunionSuvRequestID = 0u;
    this.m_reunionSuv = null;
    this.m_reunionSuvID = emptyID;
  }

  // ===========================================================================
  // Final Badlands Ozob Wall-Lean Eating + Bump Drop (C1/C2)
  // ===========================================================================

  public const func IsReunionOzobPuppet(npc: ref<NPCPuppet>) -> Bool {
    if !this.m_reunionSpawned || !IsDefined(npc) {
      return false;
    }
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(this.GetGameInstance());
    if !IsDefined(castSys) {
      return false;
    }
    let liveOzob: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Ozob);
    return IsDefined(liveOzob) && Equals(liveOzob.GetEntityID(), npc.GetEntityID());
  }

  public func OnOzobMotelEatSetupTick() -> Void {
    if !this.m_reunionSpawned || this.m_ozobMotelSandwichDropped {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(gi);
    if !IsDefined(castSys) || !IsDefined(ts) {
      return;
    }
    let ozob: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Ozob);
    if !IsDefined(ozob) || !ozob.IsAttached() || ozob.IsDead() || ScriptedPuppet.IsDefeated(ozob) {
      return;
    }
    let slotLeft: TweakDBID = t"AttachmentSlots.WeaponLeft";
    let sandTdbid: TweakDBID = t"Items.Edgerunners2076_OzobSandwichHalf";
    let curObj: ref<ItemObject> = ts.GetItemInSlot(ozob, slotLeft);
    if !IsDefined(curObj) || ItemID.GetTDBID(curObj.GetItemID()) != sandTdbid {
      let existingData: wref<gameItemData> = ts.GetItemDataByTDBID(ozob, sandTdbid);
      let sandID: ItemID;
      if IsDefined(existingData) {
        sandID = existingData.GetID();
      } else {
        sandID = ItemID.FromTDBID(sandTdbid);
        ts.GiveItem(ozob, sandID, 1);
        let createdData: wref<gameItemData> = ts.GetItemDataByTDBID(ozob, sandTdbid);
        if IsDefined(createdData) {
          sandID = createdData.GetID();
        }
      }
      ts.AddItemToSlot(ozob, slotLeft, sandID, true);
    }

    let aiComp: ref<AIHumanComponent> = ozob.GetAIControllerComponent();
    if IsDefined(aiComp) {
      let emptyNames: array<CName>;
      let entRef: EntityReference = CreateEntityReference(EdgerunnersConfig.SunsetMotelOzobEatWorkspotNodeRef(), emptyNames);
      let wsCmd: ref<AIUseWorkspotCommand> = new AIUseWorkspotCommand();
      wsCmd.workspotNode = entRef.reference;
      wsCmd.moveToWorkspot = false;
      wsCmd.jumpToEntry = true;
      aiComp.SendCommand(wsCmd);
    }
    FTLog("[Edgerunners2076] OnOzobMotelEatSetupTick: attached OzobSandwichHalf (WeaponLeft) & entered #edgerunners_ozob_eat_ws.");
  }

  public func OnOzobMotelBumped(ozob: ref<NPCPuppet>) -> Void {
    if this.m_ozobMotelSandwichDropped || !this.m_reunionSpawned || !IsDefined(ozob) || ozob.IsDead() {
      return;
    }
    this.m_ozobMotelSandwichDropped = true;
    let gi: GameInstance = this.GetGameInstance();
    let ws: ref<WorkspotGameSystem> = GameInstance.GetWorkspotSystem(gi);
    if IsDefined(ws) {
      ws.StopNpcInWorkspot(ozob);
    }
    let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(gi);
    if IsDefined(ts) {
      let slotLeft: TweakDBID = t"AttachmentSlots.WeaponLeft";
      let heldItem: wref<ItemObject> = ts.GetItemInSlot(ozob, slotLeft);
      let dropItemID: ItemID;
      let hasDropID: Bool = false;
      if IsDefined(heldItem) {
        dropItemID = heldItem.GetItemID();
        hasDropID = true;
      } else {
        let halfData: wref<gameItemData> = ts.GetItemDataByTDBID(ozob, t"Items.Edgerunners2076_OzobSandwichHalf");
        if IsDefined(halfData) {
          dropItemID = halfData.GetID();
          hasDropID = true;
        }
      }
      ts.RemoveItemFromSlot(ozob, slotLeft, true, false, false);
      if hasDropID {
        let oPos: Vector4 = ozob.GetWorldPosition() + ozob.GetWorldForward() * 0.42;
        let floorZ: Float = this.ProbeGroundZ(oPos.X, oPos.Y, oPos.Z);
        let floorPos: Vector4;
        floorPos.X = oPos.X;
        floorPos.Y = oPos.Y;
        floorPos.Z = floorZ + 0.03;
        floorPos.W = 1.0;
        let lm: ref<LootManager> = GameInstance.GetLootManager(gi);
        if IsDefined(lm) {
          let dropQuat: Quaternion = ozob.GetWorldOrientation();
          lm.SpawnItemDrop(ozob, dropItemID, floorPos, dropQuat);
        }
        ts.RemoveItem(ozob, dropItemID, 1);
      }
    }
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if IsDefined(fb) {
      fb.PlayVoiceLine("Ozob", n"Edgerunners2076_VO_ozob_002", "Aw, come on—right in the dirt!", n"mus_custom_radio_when_its_war", 4.0);
    }
    FTLog("[Edgerunners2076] OnOzobMotelBumped: exited wall-lean workspot, dropped OzobSandwichHalf & grounded at feet.");
  }

  // ===========================================================================
  // Steve Post-q204 World State (Pacifica West Wind Estate Stairs: Crying vs Guitar)
  // ===========================================================================

  private func TickStevePostQ204(gi: GameInstance, vPos: Vector4, qs: ref<QuestsSystem>, castSys: ref<EdgerunnersCastSystem>) -> Void {
    if !IsDefined(qs) || !IsDefined(castSys) {
      return;
    }
    let eligible: Bool = qs.GetFact(EdgerunnersFacts.Q204OptOut()) >= 1
      && qs.GetFact(EdgerunnersFacts.SteveDead()) == 0;
    let stairsPos: Vector4 = EdgerunnersConfig.SteveStairsPosition();
    let dist2D: Float = Vector4.Distance2D(vPos, stairsPos);

    if !eligible {
      if this.m_steveStairsSpawned {
        this.DespawnLivingTransitRole(castSys, EdgerunnersCastRole.Steve);
        this.m_steveStairsSpawned = false;
        this.m_lastSteveWorkspotNodeRef = "";
      }
      this.m_steveGreetingPlayed = false;
      return;
    }

    if !this.m_steveStairsSpawned {
      if dist2D <= 45.0 {
        let player: ref<GameObject> = this.GetLocalPlayer();
        if IsDefined(player) && this.IsStaticTerrainStreamedAtPlayer(player) {
          this.m_steveStairsSpawned = true;
          this.m_steveStairsSetupRetries = 0;
          this.m_lastSteveWorkspotNodeRef = "";
          castSys.SpawnCastMemberAt(EdgerunnersCastRole.Steve, stairsPos, EdgerunnersConfig.SteveStairsLookTarget(), false, true);
          let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
          if IsDefined(ds) {
            ds.DelayCallback(EdgerunnersSteveStairsSetupCallback.Create(this), 0.5, false);
          }
          FTLog("[Edgerunners2076] TickStevePostQ204: spawned Steve at Pacifica stairs (#q204_ws_dad_outside_building).");
        }
      }
      return;
    }

    if dist2D <= 6.0 && !this.m_steveGreetingPlayed {
      let steveLive: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Steve);
      if IsDefined(steveLive) && !steveLive.IsDead() && !ScriptedPuppet.IsDefeated(steveLive) {
        let fbSteve: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
        if IsDefined(fbSteve) {
          this.m_steveGreetingPlayed = true;
          if qs.GetFact(n"q204_var_guitar_bought") >= 1 {
            fbSteve.PlayWave2VoiceLine("Steve", n"Edgerunners2076_VO_steve_002", "Hey! Still practicing every day—sounds way better than my old one, right?", "er2076_057", 4.8);
          } else {
            fbSteve.PlayWave2VoiceLine("Steve", n"Edgerunners2076_VO_steve_001", "Thought you were gone for good... why'd you even come back?", "er2076_056", 3.8);
          }
        }
      }
    }

    if dist2D > 80.0 {
      this.DespawnLivingTransitRole(castSys, EdgerunnersCastRole.Steve);
      this.m_steveStairsSpawned = false;
      this.m_lastSteveWorkspotNodeRef = "";
      this.m_steveGreetingPlayed = false;
    }
  }

  public func OnSteveStairsSetupTick() -> Void {
    if !this.m_steveStairsSpawned {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(gi);
    if !IsDefined(qs) || !IsDefined(castSys) {
      return;
    }
    let steve: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Steve);
    if !IsDefined(steve) || !steve.IsAttached() {
      if this.m_steveStairsSetupRetries < 24 {
        this.m_steveStairsSetupRetries += 1;
        let dsRetry: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
        if IsDefined(dsRetry) {
          dsRetry.DelayCallback(EdgerunnersSteveStairsSetupCallback.Create(this), 0.5, false);
        }
      }
      return;
    }
    if steve.IsDead() || ScriptedPuppet.IsDefeated(steve) {
      return;
    }

    let boughtGuitar: Bool = qs.GetFact(n"q204_var_guitar_bought") >= 1;
    let wsNodeRefStr: String = boughtGuitar
      ? EdgerunnersConfig.SteveStairsGuitarNodeRef()
      : EdgerunnersConfig.SteveStairsCryNodeRef();

    if boughtGuitar && IsDefined(ts) {
      let guitarTdbid: TweakDBID = qs.GetFact(n"q204_guitar_01_chosen") == 1
        ? t"Items.Edgerunners2076_SteveGuitarDeluze"
        : t"Items.Edgerunners2076_SteveGuitarTensor";
      let slotLeft: TweakDBID = t"AttachmentSlots.WeaponLeft";
      let existingData: wref<gameItemData> = ts.GetItemDataByTDBID(steve, guitarTdbid);
      let guitarID: ItemID;
      if IsDefined(existingData) {
        guitarID = existingData.GetID();
      } else {
        guitarID = ItemID.FromTDBID(guitarTdbid);
        ts.GiveItem(steve, guitarID, 1);
        let createdData: wref<gameItemData> = ts.GetItemDataByTDBID(steve, guitarTdbid);
        if IsDefined(createdData) {
          guitarID = createdData.GetID();
        }
      }
      ts.AddItemToSlot(steve, slotLeft, guitarID, true);
    }

    let aiComp: ref<AIHumanComponent> = steve.GetAIControllerComponent();
    if IsDefined(aiComp) {
      let emptyNames: array<CName>;
      let entRef: EntityReference = CreateEntityReference(wsNodeRefStr, emptyNames);
      let wsCmd: ref<AIUseWorkspotCommand> = new AIUseWorkspotCommand();
      wsCmd.workspotNode = entRef.reference;
      wsCmd.moveToWorkspot = false;
      wsCmd.jumpToEntry = true;
      aiComp.SendCommand(wsCmd);
    }
    this.m_lastSteveWorkspotNodeRef = wsNodeRefStr;
    FTLog(s"[Edgerunners2076] OnSteveStairsSetupTick: dispatched Steve to \(wsNodeRefStr) (boughtGuitar=\(boughtGuitar)).");
  }

  // ===========================================================================
  // Ozob Romance Partner (Native SMS + 5-Apartment Interactive Hangout)
  // ===========================================================================

  public func OnOzobDiedCleanup() -> Void {
    this.ClearOzobHangoutPrompt();
    this.UnregisterOzobHangoutMappin();
  }

  private func ArmOzobRomanceCooldown(gi: GameInstance) -> Void {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let ts: ref<TimeSystem> = GameInstance.GetTimeSystem(gi);
    if !IsDefined(qs) || !IsDefined(ts) {
      return;
    }
    let now: GameTime = ts.GetGameTime();
    let expDay: Int32 = GameTime.Days(now) + EdgerunnersConfig.OzobRomanceCooldownDays();
    let expSec: Int32 = GameTime.Hours(now) * 3600 + GameTime.Minutes(now) * 60 + GameTime.Seconds(now);
    qs.SetFact(EdgerunnersFacts.OzobCdSet(), 1);
    qs.SetFact(EdgerunnersFacts.OzobCdDay(), expDay);
    qs.SetFact(EdgerunnersFacts.OzobCdSec(), expSec);
    FTLog(s"[Edgerunners2076] ArmOzobRomanceCooldown: armed \(EdgerunnersConfig.OzobRomanceCooldownDays())-day cooldown until day=\(expDay) sec=\(expSec).");
  }

  public const func IsOzobRomanceOnCooldown(gi: GameInstance) -> Bool {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let ts: ref<TimeSystem> = GameInstance.GetTimeSystem(gi);
    if !IsDefined(qs) || !IsDefined(ts) {
      return false;
    }
    if qs.GetFact(EdgerunnersFacts.OzobCdSet()) == 0 {
      return false;
    }
    let expDay: Int32 = qs.GetFact(EdgerunnersFacts.OzobCdDay());
    let expSec: Int32 = qs.GetFact(EdgerunnersFacts.OzobCdSec());
    let now: GameTime = ts.GetGameTime();
    let nowDay: Int32 = GameTime.Days(now);
    let nowSec: Int32 = GameTime.Hours(now) * 3600 + GameTime.Minutes(now) * 60 + GameTime.Seconds(now);
    if nowDay < expDay || (nowDay == expDay && nowSec < expSec) {
      return true;
    }
    qs.SetFact(EdgerunnersFacts.OzobCdSet(), 0);
    qs.SetFact(EdgerunnersFacts.OzobCdDay(), 0);
    qs.SetFact(EdgerunnersFacts.OzobCdSec(), 0);
    return false;
  }

  private func SendOzobRomanceInviteSms(gi: GameInstance) -> Bool {
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    if !IsDefined(jm) {
      return false;
    }
    let inviteEntry: wref<JournalEntry> = jm.GetEntryByString("contacts/ozob/edgerunners_ozob_romance/msg_ozob_invite", "gameJournalPhoneMessage");
    if !IsDefined(inviteEntry) {
      return false;
    }
    // Reset prior entries so repeat invites after the 2-day cooldown always trigger a fresh native phone notification.
    this.ResetJournalEntryInactive(jm, "contacts/ozob/edgerunners_ozob_romance/ch_ozob_invite_reply/reply_ozob_come_over", "gameJournalPhoneChoiceEntry");
    this.ResetJournalEntryInactive(jm, "contacts/ozob/edgerunners_ozob_romance/ch_ozob_invite_reply/reply_ozob_not_now", "gameJournalPhoneChoiceEntry");
    this.ResetJournalEntryInactive(jm, "contacts/ozob/edgerunners_ozob_romance/ch_ozob_invite_reply", "gameJournalPhoneChoiceGroup");
    this.ResetJournalEntryInactive(jm, "contacts/ozob/edgerunners_ozob_romance/msg_ozob_invite", "gameJournalPhoneMessage");
    this.ResetJournalEntryInactive(jm, "contacts/ozob/edgerunners_ozob_romance/msg_ozob_on_my_way", "gameJournalPhoneMessage");
    this.ResetJournalEntryInactive(jm, "contacts/ozob/edgerunners_ozob_romance/msg_ozob_raincheck", "gameJournalPhoneMessage");

    jm.ChangeEntryState("contacts/ozob", "gameJournalContact", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
    jm.ChangeEntryState("contacts/ozob/edgerunners_ozob_romance", "gameJournalPhoneConversation", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
    jm.ChangeEntryState("contacts/ozob/edgerunners_ozob_romance/ch_ozob_invite_reply", "gameJournalPhoneChoiceGroup", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
    jm.ChangeEntryState("contacts/ozob/edgerunners_ozob_romance/ch_ozob_invite_reply/reply_ozob_come_over", "gameJournalPhoneChoiceEntry", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
    jm.ChangeEntryState("contacts/ozob/edgerunners_ozob_romance/ch_ozob_invite_reply/reply_ozob_not_now", "gameJournalPhoneChoiceEntry", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
    jm.ChangeEntryState("contacts/ozob/edgerunners_ozob_romance/msg_ozob_invite", "gameJournalPhoneMessage", gameJournalEntryState.Active, JournalNotifyOption.Notify);
    FTLog("[Edgerunners2076] SendOzobRomanceInviteSms: sent Ozob hangout invite SMS.");
    return true;
  }

  public func OnOzobRomanceSmsReplySelected(replyId: String) -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    if IsDefined(jm) {
      // Immediately deactivate choices to prevent double-clicks.
      this.ResetJournalEntryInactive(jm, "contacts/ozob/edgerunners_ozob_romance/ch_ozob_invite_reply/reply_ozob_come_over", "gameJournalPhoneChoiceEntry");
      this.ResetJournalEntryInactive(jm, "contacts/ozob/edgerunners_ozob_romance/ch_ozob_invite_reply/reply_ozob_not_now", "gameJournalPhoneChoiceEntry");
      this.ResetJournalEntryInactive(jm, "contacts/ozob/edgerunners_ozob_romance/ch_ozob_invite_reply", "gameJournalPhoneChoiceGroup");
    }
    if !IsDefined(qs) {
      return;
    }
    if qs.GetFact(EdgerunnersFacts.OzobDead()) == 1 || qs.GetFact(n"mq025_ozob_exploded") >= 1 {
      return;
    }
    if Equals(replyId, "reply_ozob_come_over") {
      this.m_ozobAptRaidTriggeredThisVisit = false;
      qs.SetFact(EdgerunnersFacts.OzobRomanceActive(), 1);
      qs.SetFact(EdgerunnersFacts.OzobHangoutStage(), 2);
      qs.SetFact(EdgerunnersFacts.OzobAptIdx(), -1);
      if IsDefined(jm) {
        this.ResetJournalEntryInactive(jm, "contacts/ozob/edgerunners_ozob_romance/msg_ozob_on_my_way", "gameJournalPhoneMessage");
        jm.ChangeEntryState("contacts/ozob/edgerunners_ozob_romance/msg_ozob_on_my_way", "gameJournalPhoneMessage", gameJournalEntryState.Active, JournalNotifyOption.Notify);

        // Reset quest entries first so repeat visits activate cleanly.
        this.ResetJournalEntryInactive(jm, "quests/side_quest/edgerunners_ozob_hangout/phase_hangout/01_head_to_apartment/pin_ozob_head_to_apt", "gameJournalQuestMultiMapPin");
        this.ResetJournalEntryInactive(jm, "quests/side_quest/edgerunners_ozob_hangout/phase_hangout/01_head_to_apartment", "gameJournalQuestObjective");
        this.ResetJournalEntryInactive(jm, "quests/side_quest/edgerunners_ozob_hangout/phase_hangout/02_hangout_ozob/pin_ozob_hangout", "gameJournalQuestMultiMapPin");
        this.ResetJournalEntryInactive(jm, "quests/side_quest/edgerunners_ozob_hangout/phase_hangout/02_hangout_ozob", "gameJournalQuestObjective");
        this.ResetJournalEntryInactive(jm, "quests/side_quest/edgerunners_ozob_hangout/phase_hangout", "gameJournalQuestPhase");
        this.ResetJournalEntryInactive(jm, "quests/side_quest/edgerunners_ozob_hangout", "gameJournalQuest");
        jm.ChangeEntryState("quests/side_quest/edgerunners_ozob_hangout", "gameJournalQuest", gameJournalEntryState.Active, JournalNotifyOption.Notify);
        jm.ChangeEntryState("quests/side_quest/edgerunners_ozob_hangout/phase_hangout", "gameJournalQuestPhase", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
        jm.ChangeEntryState("quests/side_quest/edgerunners_ozob_hangout/phase_hangout/01_head_to_apartment", "gameJournalQuestObjective", gameJournalEntryState.Active, JournalNotifyOption.Notify);
        jm.ChangeEntryState("quests/side_quest/edgerunners_ozob_hangout/phase_hangout/01_head_to_apartment/pin_ozob_head_to_apt", "gameJournalQuestMultiMapPin", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
        let ozObj1: wref<JournalEntry> = jm.GetEntryByString("quests/side_quest/edgerunners_ozob_hangout/phase_hangout/01_head_to_apartment", "gameJournalQuestObjective");
        if IsDefined(ozObj1) {
          jm.TrackEntry(ozObj1);
        }
      }
      FTLog("[Edgerunners2076] OnOzobRomanceSmsReplySelected: accepted Ozob hangout (stage=2, quest active).");
    } else if Equals(replyId, "reply_ozob_not_now") {
      qs.SetFact(EdgerunnersFacts.OzobRomanceActive(), 0);
      qs.SetFact(EdgerunnersFacts.OzobHangoutStage(), 0);
      qs.SetFact(EdgerunnersFacts.OzobAptIdx(), -1);
      if IsDefined(jm) {
        this.ResetJournalEntryInactive(jm, "contacts/ozob/edgerunners_ozob_romance/msg_ozob_raincheck", "gameJournalPhoneMessage");
        jm.ChangeEntryState("contacts/ozob/edgerunners_ozob_romance/msg_ozob_raincheck", "gameJournalPhoneMessage", gameJournalEntryState.Active, JournalNotifyOption.Notify);
      }
      this.ArmOzobRomanceCooldown(gi);
      FTLog("[Edgerunners2076] OnOzobRomanceSmsReplySelected: raincheck -> 2-day cooldown armed.");
    }
  }

  private func RegisterOzobHangoutMappin(ozob: ref<NPCPuppet>) -> Void {
    this.UnregisterOzobHangoutMappin();
    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(this.GetGameInstance());
    if !IsDefined(ms) || !IsDefined(ozob) {
      return;
    }
    let label: String = "Ozob";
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
    this.m_ozobHangoutMappinID = ms.RegisterMappinWithObject(data, ozob, ozob.GetRoleMappinSlotName(), offset);
    this.m_hasOzobHangoutMappin = true;
  }

  private func UnregisterOzobHangoutMappin() -> Void {
    if this.m_hasOzobHangoutMappin {
      let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(this.GetGameInstance());
      if IsDefined(ms) {
        ms.UnregisterMappin(this.m_ozobHangoutMappinID);
      }
      this.m_hasOzobHangoutMappin = false;
    }
  }

  private func ShowOzobHangoutPrompt() -> Void {
    if this.IsCustomDialogLiveOnBlackboard(207603) {
      return;
    }
    let c0: ListChoiceData;
    c0.inputActionName = n"None";
    c0.localizedName = "Chat";
    ChoiceTypeWrapper.SetType(c0.type, gameinteractionsChoiceType.QuestImportant);

    let c1: ListChoiceData;
    c1.inputActionName = n"None";
    c1.localizedName = "Flirt";
    ChoiceTypeWrapper.SetType(c1.type, gameinteractionsChoiceType.QuestImportant);

    let c2: ListChoiceData;
    c2.inputActionName = n"None";
    c2.localizedName = "Cuddle";
    ChoiceTypeWrapper.SetType(c2.type, gameinteractionsChoiceType.QuestImportant);

    let c3: ListChoiceData;
    c3.inputActionName = n"None";
    c3.localizedName = "Wrap up";
    ChoiceTypeWrapper.SetType(c3.type, gameinteractionsChoiceType.QuestImportant);

    let choices: array<ListChoiceData>;
    ArrayPush(choices, c0);
    ArrayPush(choices, c1);
    ArrayPush(choices, c2);
    ArrayPush(choices, c3);

    this.ShowScrollableDialogHub(207603, "Ozob", choices, 0);
  }

  public func ClearOzobHangoutPrompt() -> Void {
    this.ClearScrollableDialogHub(207603);
  }

  private func HandleOzobHangoutChoice(selIdx: Int32) -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if !IsDefined(qs) {
      return;
    }
    if qs.GetFact(EdgerunnersFacts.OzobDead()) == 1 || qs.GetFact(EdgerunnersFacts.OzobHangoutStage()) != 3 {
      this.ClearOzobHangoutPrompt();
      return;
    }

    if selIdx == 0 {
      this.ClearOzobHangoutPrompt();
      let chatIdx: Int32 = this.m_ozobChatIdx % 4;
      this.m_ozobChatIdx += 1;
      if IsDefined(fb) {
        if chatIdx == 0 {
          fb.PlayVoiceLine("Ozob", n"Edgerunners2076_VO_ozob_003", "Nice digs, V. Way less shrapnel in the drywall than my last place.", n"q014_sc_02a_drift", 5.0);
        } else if chatIdx == 1 {
          fb.PlayVoiceLine("Ozob", n"Edgerunners2076_VO_ozob_004", "You ever notice nobody tries to mug ya when your nose is live ordnance?", n"amb_ext_street_busy_quad_test_I", 5.5);
        } else if chatIdx == 2 {
          fb.PlayVoiceLine("Ozob", n"Edgerunners2076_VO_ozob_005", "Back in Rio, we called nights like this a miracle. In Night City? Just Tuesday.", n"mq049_braindance_start", 6.5);
        } else {
          fb.PlayVoiceLine("Ozob", n"Edgerunners2076_VO_ozob_006", "If Arasaka kicks down that door, I'm headbutting the first one through.", n"q014_sc_02a_destroy_gate", 6.8);
        }
      }
      return;
    }

    if selIdx == 1 {
      this.ClearOzobHangoutPrompt();
      let flirtIdx: Int32 = this.m_ozobFlirtIdx % 3;
      this.m_ozobFlirtIdx += 1;
      if IsDefined(fb) {
        if flirtIdx == 0 {
          fb.PlayVoiceLine("Ozob", n"Edgerunners2076_VO_ozob_007", "Careful leaning in like that, V... pull the pin and we're both going out with a bang.", n"dev_drone_q302_sc_01_octant_arrival", 6.5);
        } else if flirtIdx == 1 {
          fb.PlayVoiceLine("Ozob", n"Edgerunners2076_VO_ozob_008", "You've got a thing for high explosives, huh? Good thing I'm all yours tonight.", n"mus_e3demo_end_long_START", 5.0);
        } else {
          fb.PlayVoiceLine("Ozob", n"Edgerunners2076_VO_ozob_009", "Best face in Night City, and you're looking right past the grenade. I like your style.", n"mus_e3demo_end_START", 7.5);
        }
      }
      return;
    }

    if selIdx == 2 {
      this.ClearOzobHangoutPrompt();
      let cuddleIdx: Int32 = this.m_ozobCuddleIdx % 3;
      this.m_ozobCuddleIdx += 1;
      if IsDefined(fb) {
        if cuddleIdx == 0 {
          fb.PlayVoiceLine("Ozob", n"Edgerunners2076_VO_ozob_010", "Careful of the nose, V... heh, alright, come here.", n"mus_q305_planning_START_TEMP", 4.5);
        } else if cuddleIdx == 1 {
          fb.PlayVoiceLine("Ozob", n"Edgerunners2076_VO_ozob_011", "Easy, V... best kind of quiet in the whole damn city.", n"mus_radio_track1", 6.8);
        } else {
          fb.PlayVoiceLine("Ozob", n"Edgerunners2076_VO_ozob_012", "Forget Night City for a minute. Just stay right here.", n"mus_radio_track2", 4.5);
        }
      }
      return;
    }

    if selIdx == 3 {
      this.FinishOzobHangout(gi, qs, castSys, fb, true);
    }
  }

  private func FindOzobApartmentSpawnPos(gi: GameInstance, vPos: Vector4, anchor: Vector4) -> Vector4 {
    let sqs: ref<SpatialQueriesSystem> = GameInstance.GetSpatialQueriesSystem(gi);
    let offsetsX: array<Float>;
    let offsetsY: array<Float>;
    ArrayPush(offsetsX, 2.4);  ArrayPush(offsetsY, 0.4);
    ArrayPush(offsetsX, -2.4); ArrayPush(offsetsY, 0.4);
    ArrayPush(offsetsX, 0.4);  ArrayPush(offsetsY, 2.4);
    ArrayPush(offsetsX, 0.4);  ArrayPush(offsetsY, -2.4);
    ArrayPush(offsetsX, 2.0);  ArrayPush(offsetsY, 1.8);
    ArrayPush(offsetsX, -2.0); ArrayPush(offsetsY, 1.8);
    ArrayPush(offsetsX, 2.0);  ArrayPush(offsetsY, -1.8);
    ArrayPush(offsetsX, -2.0); ArrayPush(offsetsY, -1.8);

    let i: Int32 = 0;
    while i < ArraySize(offsetsX) {
      let cx: Float = vPos.X + offsetsX[i];
      let cy: Float = vPos.Y + offsetsY[i];
      let hitZ: Float = anchor.Z;
      if this.ProbeIndoorGroundZHit(cx, cy, anchor.Z, hitZ) && AbsF(hitZ - anchor.Z) <= 2.0 {
        let cand: Vector4;
        cand.X = cx;
        cand.Y = cy;
        cand.Z = hitZ + 0.05;
        cand.W = 1.0;
        let distV: Float = Vector4.Distance2D(cand, vPos);
        if distV >= 1.8 && distV <= 3.5 && this.HasIndoorHorizontalClearance(sqs, anchor, cand) {
          return cand;
        }
      }
      i += 1;
    }

    // Fallback: probed anchor offset.
    let fbX: Float = anchor.X + 1.4;
    let fbY: Float = anchor.Y + 1.0;
    let fbZ: Float = anchor.Z;
    if !this.ProbeIndoorGroundZHit(fbX, fbY, anchor.Z, fbZ) || AbsF(fbZ - anchor.Z) > 2.0 {
      fbZ = this.ProbeIndoorGroundZ(anchor.X, anchor.Y, anchor.Z);
    }
    let fallbackPos: Vector4;
    fallbackPos.X = fbX;
    fallbackPos.Y = fbY;
    fallbackPos.Z = fbZ + 0.05;
    fallbackPos.W = 1.0;
    return fallbackPos;
  }

  private func FinishOzobHangout(gi: GameInstance, qs: ref<QuestsSystem>, castSys: ref<EdgerunnersCastSystem>, fb: ref<EdgerunnersFeedbackSystem>, manualWrapUp: Bool) -> Void {
    this.ClearOzobHangoutPrompt();
    this.UnregisterOzobHangoutMappin();
    this.m_ozobAptSandwichArmed = false;
    this.m_ozobAptSandwichAttached = false;
    this.m_ozobAptSandwichAttachRetries = 0;
    this.m_ozobAptSandwichDropped = false;

    // Despawn Ozob ONLY if alive & undefeated so a corpse remains in the apartment if V killed him.
    if IsDefined(castSys) {
      let ozob: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Ozob);
      if IsDefined(ozob) && !ozob.IsDead() && !ScriptedPuppet.IsDefeated(ozob) {
        castSys.DespawnCastRole(EdgerunnersCastRole.Ozob);
      }
    }

    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    if IsDefined(jm) {
      jm.ChangeEntryState("quests/side_quest/edgerunners_ozob_hangout/phase_hangout/01_head_to_apartment/pin_ozob_head_to_apt", "gameJournalQuestMultiMapPin", gameJournalEntryState.Succeeded, JournalNotifyOption.DoNotNotify);
      jm.ChangeEntryState("quests/side_quest/edgerunners_ozob_hangout/phase_hangout/01_head_to_apartment", "gameJournalQuestObjective", gameJournalEntryState.Succeeded, JournalNotifyOption.DoNotNotify);
      jm.ChangeEntryState("quests/side_quest/edgerunners_ozob_hangout/phase_hangout/02_hangout_ozob/pin_ozob_hangout", "gameJournalQuestMultiMapPin", gameJournalEntryState.Succeeded, JournalNotifyOption.DoNotNotify);
      jm.ChangeEntryState("quests/side_quest/edgerunners_ozob_hangout/phase_hangout/02_hangout_ozob", "gameJournalQuestObjective", gameJournalEntryState.Succeeded, JournalNotifyOption.DoNotNotify);
      jm.ChangeEntryState("quests/side_quest/edgerunners_ozob_hangout", "gameJournalQuest", gameJournalEntryState.Succeeded, JournalNotifyOption.Notify);

      if qs.GetFact(EdgerunnersFacts.OzobDead()) == 0 && qs.GetFact(n"mq025_ozob_exploded") == 0 {
        this.ResetJournalEntryInactive(jm, "contacts/ozob/edgerunners_ozob_romance/msg_ozob_followup", "gameJournalPhoneMessage");
        jm.ChangeEntryState("contacts/ozob", "gameJournalContact", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
        jm.ChangeEntryState("contacts/ozob/edgerunners_ozob_romance", "gameJournalPhoneConversation", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
        jm.ChangeEntryState("contacts/ozob/edgerunners_ozob_romance/msg_ozob_followup", "gameJournalPhoneMessage", gameJournalEntryState.Active, JournalNotifyOption.Notify);
      }
    }

    let visits: Int32 = qs.GetFact(EdgerunnersFacts.OzobVisitCount());
    qs.SetFact(EdgerunnersFacts.OzobVisitCount(), visits + 1);
    qs.SetFact(EdgerunnersFacts.OzobHangoutStage(), 0);
    qs.SetFact(EdgerunnersFacts.OzobRomanceActive(), 0);
    qs.SetFact(EdgerunnersFacts.OzobAptIdx(), -1);
    this.ArmOzobRomanceCooldown(gi);

    if manualWrapUp && IsDefined(fb) {
      fb.PlayVoiceLine("Ozob", n"Edgerunners2076_VO_ozob_013", "Catch ya later, V. Don't go gettin' blown up without me.", n"mus_Miles_Davis_Generique_1", 6.2);
    }
    FTLog(s"[Edgerunners2076] FinishOzobHangout: completed (manual=\(manualWrapUp), visits=\(visits + 1), 2-day cooldown armed).");
  }

  private func TickOzobRomance(gi: GameInstance, player: ref<GameObject>, vPos: Vector4, qs: ref<QuestsSystem>, castSys: ref<EdgerunnersCastSystem>, fb: ref<EdgerunnersFeedbackSystem>) -> Void {
    if !IsDefined(qs) || !IsDefined(player) {
      return;
    }

    // Hard gate: if Ozob is dead or exploded, permanently block romance & clean UI/pin.
    if qs.GetFact(EdgerunnersFacts.OzobDead()) == 1 || qs.GetFact(n"mq025_ozob_exploded") >= 1 {
      this.ClearOzobHangoutPrompt();
      this.UnregisterOzobHangoutMappin();
      return;
    }

    // Latch unlock once Ozob survives Sunset Motel OR Send in the Clowns (mq035_done >= 1) while alive.
    if qs.GetFact(EdgerunnersFacts.OzobRomanceUnlocked()) == 0 {
      if qs.GetFact(EdgerunnersFacts.OzobMotelSurvived()) == 1 || qs.GetFact(n"mq035_done") >= 1 {
        qs.SetFact(EdgerunnersFacts.OzobRomanceUnlocked(), 1);
        FTLog("[Edgerunners2076] TickOzobRomance: Ozob romance unlocked.");
      } else {
        return;
      }
    }

    let stage: Int32 = qs.GetFact(EdgerunnersFacts.OzobHangoutStage());
    let pp: ref<PlayerPuppet> = player as PlayerPuppet;
    let inCombat: Bool = IsDefined(pp) && pp.IsInCombat();

    // Stage 0: Send invite SMS when off cooldown and out of combat / major boss encounters.
    if stage == 0 {
      if !inCombat
        && !this.m_corpoPlazaActive
        && this.m_badlandsWave == 0
        && !this.m_aptRaidActive
        && !this.m_gasStationAmbushActive
        && !this.IsOzobRomanceOnCooldown(gi) {
        if this.SendOzobRomanceInviteSms(gi) {
          qs.SetFact(EdgerunnersFacts.OzobHangoutStage(), 1);
        }
      }
      return;
    }

    // Stage 1: Awaiting V's SMS reply.
    if stage == 1 {
      return;
    }

    let aptIdx: Int32 = EdgerunnersEncounterSystem.GetPlayerApartmentIndex(gi, player);

    // Stage 2: Accepted — waiting for V to step strictly inside any of the 5 apartments
    // (never spawns prematurely from exterior fast-travel dataterms or hallways).
    if stage == 2 {
      let strictAptIdx: Int32 = EdgerunnersEncounterSystem.GetPlayerStrictApartmentInteriorIndex(gi, player);
      if strictAptIdx >= 0 && IsDefined(castSys) {
        let anchor: Vector4 = EdgerunnersConfig.PlayerApartmentAnchorPosition(strictAptIdx);
        let ozobPos: Vector4 = this.FindOzobApartmentSpawnPos(gi, vPos, anchor);
        castSys.SpawnCastMemberAt(EdgerunnersCastRole.Ozob, ozobPos, vPos, false, true);
        this.m_ozobSpawnSimTime = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
        qs.SetFact(EdgerunnersFacts.OzobHangoutStage(), 3);
        qs.SetFact(EdgerunnersFacts.OzobAptIdx(), strictAptIdx);

        let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
        if IsDefined(jm) {
          jm.ChangeEntryState("quests/side_quest/edgerunners_ozob_hangout/phase_hangout/01_head_to_apartment/pin_ozob_head_to_apt", "gameJournalQuestMultiMapPin", gameJournalEntryState.Succeeded, JournalNotifyOption.DoNotNotify);
          jm.ChangeEntryState("quests/side_quest/edgerunners_ozob_hangout/phase_hangout/01_head_to_apartment", "gameJournalQuestObjective", gameJournalEntryState.Succeeded, JournalNotifyOption.DoNotNotify);
          jm.ChangeEntryState("quests/side_quest/edgerunners_ozob_hangout/phase_hangout/02_hangout_ozob", "gameJournalQuestObjective", gameJournalEntryState.Active, JournalNotifyOption.Notify);
          jm.ChangeEntryState("quests/side_quest/edgerunners_ozob_hangout/phase_hangout/02_hangout_ozob/pin_ozob_hangout", "gameJournalQuestMultiMapPin", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
          let ozObj2: wref<JournalEntry> = jm.GetEntryByString("quests/side_quest/edgerunners_ozob_hangout/phase_hangout/02_hangout_ozob", "gameJournalQuestObjective");
          if IsDefined(ozObj2) {
            jm.TrackEntry(ozObj2);
          }
        }
        let spawnedOzob: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Ozob);
        if IsDefined(spawnedOzob) {
          this.RegisterOzobHangoutMappin(spawnedOzob);
        }
        this.m_ozobAptSandwichArmed = true;
        this.m_ozobAptSandwichAttached = false;
        this.m_ozobAptSandwichAttachRetries = 0;
        this.m_ozobAptSandwichDropped = false;
        let dsAptSand: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
        if IsDefined(dsAptSand) {
          dsAptSand.DelayCallback(EdgerunnersOzobAptSandwichCallback.Create(this), 0.5, false);
        }
        if IsDefined(fb) {
          fb.ShowOnscreenMessage("Ozob dropped by — go say hi.", 3.5);
        }
        FTLog(s"[Edgerunners2076] TickOzobRomance: spawned mortal Ozob inside \(EdgerunnersConfig.PlayerApartmentName(strictAptIdx)) (aptIdx=\(strictAptIdx)).");
      }
      return;
    }

    // Stage 3: Active indoor hangout.
    if stage == 3 {
      let ozobAptIdx: Int32 = qs.GetFact(EdgerunnersFacts.OzobAptIdx());
      if ozobAptIdx < 0 || ozobAptIdx >= EdgerunnersConfig.PlayerApartmentCount() {
        ozobAptIdx = aptIdx >= 0 ? aptIdx : 0;
      }
      let aptAnchor: Vector4 = EdgerunnersConfig.PlayerApartmentAnchorPosition(ozobAptIdx);
      let leftApartment: Bool = aptIdx < 0
        || Vector4.Distance2D(vPos, aptAnchor) > (EdgerunnersConfig.PlayerApartmentRadius2D() + 5.0)
        || AbsF(vPos.Z - aptAnchor.Z) > 8.0;

      if leftApartment {
        this.FinishOzobHangout(gi, qs, castSys, fb, false);
        return;
      }

      if !IsDefined(castSys) {
        return;
      }
      let ozob: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Ozob);
      if IsDefined(ozob) && ozob.IsAttached() && !ozob.IsDead()
        && this.m_ozobAptSandwichArmed && this.m_ozobAptSandwichAttached && !this.m_ozobAptSandwichDropped
        && Vector4.Distance2D(vPos, ozob.GetWorldPosition()) <= 8.0 {
        this.DropOzobApartmentBigSandwich(gi, ozob, fb);
      }
      if !IsDefined(ozob) {
        let nowSim: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
        if (nowSim - this.m_ozobSpawnSimTime) >= 3.5 {
          // Save/reload resilience: Ozob puppet not loaded — downgrade to stage 2 so he respawns cleanly.
          this.ClearOzobHangoutPrompt();
          this.UnregisterOzobHangoutMappin();
          qs.SetFact(EdgerunnersFacts.OzobHangoutStage(), 2);
        }
        return;
      }
      if ozob.IsDead() {
        this.ClearOzobHangoutPrompt();
        this.UnregisterOzobHangoutMappin();
        return;
      }

      if !this.m_hasOzobHangoutMappin {
        this.RegisterOzobHangoutMappin(ozob);
      }

      let distOzob: Float = Vector4.Distance(vPos, ozob.GetWorldPosition());
      if !inCombat && distOzob <= EdgerunnersConfig.OzobHangoutInteractRadius() {
        this.ShowOzobHangoutPrompt();
      } else if inCombat || distOzob > EdgerunnersConfig.OzobHangoutClearHubRadius() {
        this.ClearOzobHangoutPrompt();
      }
    }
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
    let controlled: ref<GameObject> = ps.GetLocalPlayerControlledGameObject();
    if IsDefined(controlled) {
      return controlled;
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

@wrapMethod(NewHudPhoneGameController)
protected cb func OnPhoneCall(value: Variant) -> Bool {
  let callInfo: PhoneCallInformation = FromVariant<PhoneCallInformation>(value);
  if Equals(callInfo.callPhase, questPhoneCallPhase.EndCall) {
    return wrappedMethod(value);
  }
  if Equals(callInfo.callPhase, questPhoneCallPhase.IncomingCall) && !callInfo.isPlayerCalling {
    if EdgerunnersStateSystem.IsDeadRomanceContactId(GetGameInstance(), NameToString(callInfo.contactName)) {
      return false;
    }
  }
  return wrappedMethod(value);
}

@wrapMethod(NewHudPhoneGameController)
protected cb func OnJournalUpdate(hash: Uint32, className: CName, notifyOption: JournalNotifyOption, changeType: JournalChangeType) -> Bool {
  if (Equals(className, n"gameJournalPhoneMessage") || Equals(className, n"gameJournalPhoneChoiceEntry"))
    && IsDefined(this.m_journalMgr) {
    let entry: wref<JournalEntry> = this.m_journalMgr.GetEntry(hash);
    if IsDefined(entry) {
      let cur: wref<JournalEntry> = entry;
      let contact: wref<JournalContact> = null;
      let hops: Int32 = 0;
      while IsDefined(cur) && hops < 4 {
        contact = cur as JournalContact;
        if IsDefined(contact) {
          break;
        }
        cur = this.m_journalMgr.GetParentEntry(cur);
        hops += 1;
      }
      if IsDefined(contact) && EdgerunnersStateSystem.IsDeadRomanceContactId(GetGameInstance(), contact.GetId()) {
        this.m_journalMgr.SetEntryVisited(entry, true);
        if Equals(className, n"gameJournalPhoneMessage")
          && Equals(this.m_journalMgr.GetEntryState(entry), gameJournalEntryState.Active) {
          this.m_journalMgr.ChangeEntryStateByHash(hash, gameJournalEntryState.Inactive, JournalNotifyOption.DoNotNotify);
        }
        return false;
      }
    }
  }
  return wrappedMethod(hash, className, notifyOption, changeType);
}

@wrapMethod(NewHudPhoneGameController)
public func PushSMSNotification(msgEntry: wref<JournalPhoneMessage>, opt action: ref<GenericNotificationBaseAction>) -> Void {
  if IsDefined(msgEntry) && IsDefined(this.m_journalMgr) {
    let msgConv: wref<JournalPhoneConversation> = this.m_journalMgr.GetParentEntry(msgEntry) as JournalPhoneConversation;
    let msgContact: wref<JournalContact> = IsDefined(msgConv)
      ? this.m_journalMgr.GetParentEntry(msgConv) as JournalContact
      : null;
    if IsDefined(msgContact) && EdgerunnersStateSystem.IsDeadRomanceContactId(GetGameInstance(), msgContact.GetId()) {
      return;
    }
  }
  wrappedMethod(msgEntry, action);
}

@wrapMethod(MessengerUtils)
private static func AddContactData(journal: ref<JournalManager>, contactDataArray: script_ref<array<ref<IScriptable>>>, contactEntry: ref<JournalContact>, const trackedEntriesHashList: script_ref<array<Int32>>, includeUnknown: Bool, skipEmpty: Bool, includeWithNoUnread: Bool, includeWithNoReplies: Bool, opt activeDataSync: wref<MessengerContactSyncData>) -> Void {
  let startIdx: Int32 = ArraySize(Deref(contactDataArray));
  wrappedMethod(journal, contactDataArray, contactEntry, trackedEntriesHashList, includeUnknown, skipEmpty, includeWithNoUnread, includeWithNoReplies, activeDataSync);
  if IsDefined(contactEntry) && EdgerunnersStateSystem.IsDeadRomanceContactId(GetGameInstance(), contactEntry.GetId()) {
    let idx: Int32 = ArraySize(Deref(contactDataArray)) - 1;
    while idx >= startIdx {
      let cd: ref<ContactData> = Deref(contactDataArray)[idx] as ContactData;
      if IsDefined(cd) {
        ArrayClear(cd.unreadMessages);
        cd.playerCanReply = false;
        cd.hasQuestImportantReply = false;
        cd.questRelated = false;
        cd.isCallable = false;
        cd.repliesCount = 0;
        if Equals(cd.id, "mq055_invite") || Equals(cd.id, "mq055_gift") || !includeWithNoUnread {
          ArrayErase(Deref(contactDataArray), idx);
        }
      }
      idx -= 1;
    }
  }
  // C5 Path 5: substitute {AMOUNT} in Kiwi contact preview text.
  let pIdx: Int32 = startIdx;
  while pIdx < ArraySize(Deref(contactDataArray)) {
    let cdP: ref<ContactData> = Deref(contactDataArray)[pIdx] as ContactData;
    if IsDefined(cdP) {
      if StrContains(cdP.lastMesssagePreview, "{AMOUNT}") || StrContains(GetLocalizedText(cdP.lastMesssagePreview), "{AMOUNT}") {
        cdP.lastMesssagePreview = EdgerunnersEncounterSystem.FormatKiwiDynamicSms(cdP.lastMesssagePreview);
      }
      if StrContains(cdP.localizedPreview, "{AMOUNT}") || StrContains(GetLocalizedText(cdP.localizedPreview), "{AMOUNT}") {
        cdP.localizedPreview = EdgerunnersEncounterSystem.FormatKiwiDynamicSms(cdP.localizedPreview);
      }
    }
    pIdx += 1;
  }
}

// C5 Path 1: MessengerNotification toast popup ({AMOUNT} dynamic Kiwi SMS).
@wrapMethod(MessengerNotification)
public func SetNotificationData(notificationData: ref<GenericNotificationViewData>) -> Void {
  let msgData: ref<PhoneMessageNotificationViewData> = notificationData as PhoneMessageNotificationViewData;
  if IsDefined(msgData) {
    let raw: String = StrLen(msgData.SMSLocKey) > 0 ? msgData.SMSLocKey : msgData.SMSText;
    let formatted: String = EdgerunnersEncounterSystem.FormatKiwiDynamicSms(raw);
    if !Equals(formatted, raw) {
      msgData.SMSLocKey = "";
      msgData.SMSText = formatted;
    }
  }
  wrappedMethod(notificationData);
}

// C5 Path 2: Full-screen Phone/Messages thread bubble ({AMOUNT} dynamic Kiwi SMS).
@wrapMethod(MessangerItemRenderer)
protected func OnJournalEntryUpdated(entry: wref<JournalEntry>, extraData: ref<IScriptable>) -> Void {
  wrappedMethod(entry, extraData);
  let msg: wref<JournalPhoneMessage> = entry as JournalPhoneMessage;
  if IsDefined(msg) {
    let raw: String = msg.GetText();
    let formatted: String = EdgerunnersEncounterSystem.FormatKiwiDynamicSms(raw);
    if !Equals(formatted, GetLocalizedText(raw)) && !Equals(formatted, raw) {
      inkTextRef.SetText(this.m_labelPathRef, formatted);
    }
  }
}

// C5 Path 3: HUD Phone Message popup ({AMOUNT} dynamic Kiwi SMS).
@wrapMethod(HudPhoneMessageController)
protected func OnDequeue(message: wref<JournalPhoneMessage>) -> Void {
  wrappedMethod(message);
  if IsDefined(message) {
    let raw: String = message.GetText();
    let formatted: String = EdgerunnersEncounterSystem.FormatKiwiDynamicSms(raw);
    if !Equals(formatted, GetLocalizedText(raw)) && !Equals(formatted, raw) {
      if StrLen(formatted) > this.m_MessageMaxLength {
        formatted = StrLeft(formatted, this.m_MessageMaxLength - StrLen(this.m_MessageTopper)) + this.m_MessageTopper;
      }
      inkTextRef.SetText(this.m_MessageText, formatted);
    }
  }
}

// C5 Path 4: Legacy PhoneMessageNotificationsGameController widget ({AMOUNT} dynamic Kiwi SMS).
@wrapMethod(PhoneMessageNotificationsGameController)
private func ShowNotification() -> Void {
  wrappedMethod();
  if IsDefined(this.m_data) {
    let entry: wref<JournalPhoneMessage> = this.m_data.journalEntry as JournalPhoneMessage;
    if IsDefined(entry) {
      let raw: String = entry.GetText();
      let formatted: String = EdgerunnersEncounterSystem.FormatKiwiDynamicSms(raw);
      if !Equals(formatted, GetLocalizedText(raw)) && !Equals(formatted, raw) {
        if StrLen(formatted) > this.m_maxMessageSize {
          formatted = StrLeft(formatted, this.m_maxMessageSize) + "...";
        }
        inkTextRef.SetText(this.m_text, formatted);
      }
    }
  }
}

// C5 Path 6: JournalManager.GetContactDataArray HUD dialer preview ({AMOUNT} dynamic Kiwi SMS).
@wrapMethod(JournalManager)
public func GetContactDataArray(includeUnknown: Bool, includeNonCallable: Bool) -> array<ref<IScriptable>> {
  let arr: array<ref<IScriptable>> = wrappedMethod(includeUnknown, includeNonCallable);
  let i: Int32 = 0;
  while i < ArraySize(arr) {
    let cd: ref<ContactData> = arr[i] as ContactData;
    if IsDefined(cd) {
      if StrContains(cd.lastMesssagePreview, "{AMOUNT}") || StrContains(GetLocalizedText(cd.lastMesssagePreview), "{AMOUNT}") {
        cd.lastMesssagePreview = EdgerunnersEncounterSystem.FormatKiwiDynamicSms(cd.lastMesssagePreview);
      }
      if StrContains(cd.localizedPreview, "{AMOUNT}") || StrContains(GetLocalizedText(cd.localizedPreview), "{AMOUNT}") {
        cd.localizedPreview = EdgerunnersEncounterSystem.FormatKiwiDynamicSms(cd.localizedPreview);
      }
    }
    i += 1;
  }
  return arr;
}

// M4 Re-Transmog Guard: blocks re-applying David's jacket visual while Lucy has it (lifted once Lucy drops it).
@wrapMethod(EquipmentSystemPlayerData)
private func EquipVisuals(item: ItemID) -> Void {
  if ItemID.IsValid(item) && ItemID.GetTDBID(item) == t"Items.MQ049_martinez_jacket"
    && IsDefined(this.m_owner)
    && EdgerunnersEncounterSystem.IsDavidJacketTransmogLocked(this.m_owner.GetGame()) {
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(this.m_owner.GetGame());
    if IsDefined(fb) {
      fb.ShowOnscreenMessage("Lucy has David's jacket.", 2.5);
    }
    return;
  }
  wrappedMethod(item);
}

@wrapMethod(EquipmentSystemPlayerData)
public func EquipWardrobeSet(setID: gameWardrobeClothingSetIndex) -> Void {
  if IsDefined(this.m_owner) && EdgerunnersEncounterSystem.IsDavidJacketTransmogLocked(this.m_owner.GetGame()) {
    let gi: GameInstance = this.m_owner.GetGame();
    let ws: ref<WardrobeSystem> = GameInstance.GetWardrobeSystem(gi);
    if IsDefined(ws) {
      let sets: array<ref<ClothingSet>> = ws.GetClothingSets();
      let s: Int32 = 0;
      while s < ArraySize(sets) {
        let cs: ref<ClothingSet> = sets[s];
        if IsDefined(cs) && Equals(cs.setID, setID) {
          let modified: Bool = false;
          let j: Int32 = 0;
          while j < ArraySize(cs.clothingList) {
            if ItemID.IsValid(cs.clothingList[j].visualItem)
              && ItemID.GetTDBID(cs.clothingList[j].visualItem) == t"Items.MQ049_martinez_jacket" {
              cs.clothingList[j].visualItem = ItemID.None();
              modified = true;
            }
            j += 1;
          }
          if modified {
            ws.PushBackClothingSet(cs);
            let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
            if IsDefined(fb) {
              fb.ShowOnscreenMessage("Lucy has David's jacket.", 2.5);
            }
          }
        }
        s += 1;
      }
    }
  }
  wrappedMethod(setID);
}

// C2 Bump Hook: runs BEFORE wrappedMethod(evt) (which early-returns on AIA_Friendly) so bumping reunion Ozob drops his sandwich.
@wrapMethod(ReactionManagerComponent)
protected cb func OnBumpEvent(evt: ref<BumpEvent>) -> Bool {
  let owner: ref<NPCPuppet> = this.GetOwner() as NPCPuppet;
  if IsDefined(owner) {
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(owner.GetGame());
    if IsDefined(encSys) && encSys.IsReunionOzobPuppet(owner) {
      encSys.OnOzobMotelBumped(owner);
    }
  }
  return wrappedMethod(evt);
}

@wrapMethod(JournalNotificationQueue)
private func PushQuestNotification(questEntry: wref<JournalQuest>, state: gameJournalEntryState) -> Void {
  if IsDefined(questEntry) && Equals(questEntry.GetId(), "mq055_romance_apartment") {
    let gi: GameInstance = GetGameInstance();
    if EdgerunnersStateSystem.IsAnyRomanceDeadStatic(gi)
      && !EdgerunnersStateSystem.IsAnyLivingRomanceActiveInMq055Static(gi) {
      return;
    }
  }
  wrappedMethod(questEntry, state);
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
public func UpdateEdgerunnersHealthBar(visible: Bool, label: String, hpPct: Int32, secondsLeft: Int32) -> String {
  if !visible {
    if IsDefined(this.m_edgerunnersDavidBarRow) {
      this.m_edgerunnersDavidBarRow.SetVisible(false);
    }
    return "";
  }

  if !IsDefined(this.m_edgerunnersDavidBarRow) {
    let rootComp: ref<inkCompoundWidget> = this.GetRootCompoundWidget();
    let listPanel: ref<inkHorizontalPanel> = IsDefined(rootComp) ? (rootComp.GetWidget(n"list") as inkHorizontalPanel) : null;
    let titleWidget: wref<inkWidget> = inkWidgetRef.Get(this.m_objectiveTitle);
    if !IsDefined(listPanel) || !IsDefined(titleWidget) {
      return "";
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
  let renderedText: String = s"\(label): \(clampedPct)% (\(mins):\(secStr))";
  if IsDefined(this.m_edgerunnersDavidBarText) {
    this.m_edgerunnersDavidBarText.SetText(renderedText);
    this.m_edgerunnersDavidBarText.SetTintColor(fillColor);
  }
  if IsDefined(this.m_edgerunnersDavidBarRow) {
    this.m_edgerunnersDavidBarRow.SetVisible(true);
  }
  return renderedText;
}

@addMethod(QuestTrackerObjectiveLogicController)
public func UpdateEdgerunnersTimerBar(visible: Bool, displayText: String, fillRatio: Float, isUrgent: Bool) -> String {
  if !visible {
    if IsDefined(this.m_edgerunnersDavidBarRow) {
      this.m_edgerunnersDavidBarRow.SetVisible(false);
    }
    return "";
  }
  if !IsDefined(this.m_edgerunnersDavidBarRow) {
    let rootComp: ref<inkCompoundWidget> = this.GetRootCompoundWidget();
    let listPanel: ref<inkHorizontalPanel> = IsDefined(rootComp) ? (rootComp.GetWidget(n"list") as inkHorizontalPanel) : null;
    let titleWidget: wref<inkWidget> = inkWidgetRef.Get(this.m_objectiveTitle);
    if !IsDefined(listPanel) || !IsDefined(titleWidget) {
      return "";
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
    fillRect.SetSize(220.0, 12.0);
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
  let ratio: Float = ClampF(fillRatio, 0.0, 1.0);
  let fillColor: HDRColor;
  if isUrgent {
    fillColor.Red = 1.0; fillColor.Green = 0.22; fillColor.Blue = 0.22; fillColor.Alpha = 1.0;
  } else {
    fillColor.Red = 1.0; fillColor.Green = 0.78; fillColor.Blue = 0.20; fillColor.Alpha = 1.0;
  }
  if IsDefined(this.m_edgerunnersDavidBarFill) {
    this.m_edgerunnersDavidBarFill.SetSize(220.0 * ratio, 12.0);
    this.m_edgerunnersDavidBarFill.SetTintColor(fillColor);
  }
  if IsDefined(this.m_edgerunnersDavidBarText) {
    this.m_edgerunnersDavidBarText.SetText(displayText);
    this.m_edgerunnersDavidBarText.SetTintColor(fillColor);
  }
  if IsDefined(this.m_edgerunnersDavidBarRow) {
    this.m_edgerunnersDavidBarRow.SetVisible(true);
  }
  return displayText;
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
      barLabel = "David";
      let gi: GameInstance = GetGameInstance();
      let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
      let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
      if IsDefined(qs)
        && qs.GetFact(EdgerunnersFacts.DavidCountdownActive()) == 1
        && qs.GetFact(EdgerunnersFacts.DavidDead()) == 0
        && (!IsDefined(encSys) || !encSys.IsCorpoPlazaActive()) {
        showBar = true;
        hpPct = qs.GetFact(EdgerunnersFacts.DavidStartingHpPct());
        secsLeft = qs.GetFact(EdgerunnersFacts.DavidSecondsLeft());
      }
    } else if Equals(objId, "03b_save_kiwi") {
      barLabel = "Kiwi";
      let gi: GameInstance = GetGameInstance();
      let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
      let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
      if IsDefined(qs)
        && qs.GetFact(EdgerunnersFacts.KiwiCountdownActive()) == 1
        && qs.GetFact(EdgerunnersFacts.KiwiDead()) == 0
        && qs.GetFact(EdgerunnersFacts.KiwiSaved()) == 0
        && (!IsDefined(encSys) || !encSys.IsGasStationAmbushRunning()) {
        showBar = true;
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
private let m_edgerunnersFaradayCombatBarRow: ref<inkHorizontalPanel>;

@addField(QuestTrackerGameController)
private let m_edgerunnersFaradayCombatBarFill: ref<inkRectangle>;

@addField(QuestTrackerGameController)
private let m_edgerunnersFaradayCombatBarText: ref<inkText>;

@addField(QuestTrackerGameController)
private let m_edgerunnersTrackerListenerID: Uint32;

@addField(QuestTrackerGameController)
private let m_edgerunnersDavidTimerListenerID: Uint32;

@addField(QuestTrackerGameController)
private let m_edgerunnersDavidActiveListenerID: Uint32;

@addField(QuestTrackerGameController)
private let m_edgerunnersKiwiTimerListenerID: Uint32;

@addField(QuestTrackerGameController)
private let m_edgerunnersKiwiActiveListenerID: Uint32;

@addField(QuestTrackerGameController)
private let m_edgerunnersFaradayActiveListenerID: Uint32;

@addField(QuestTrackerGameController)
private let m_edgerunnersFaradaySecListenerID: Uint32;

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
  let renderedDavid: String = "";
  while i < count {
    let w: wref<inkWidget> = inkCompoundRef.GetWidgetByIndex(this.m_ObjectiveContainer, i);
    if IsDefined(w) {
      let ctrl: wref<QuestTrackerObjectiveLogicController> = w.GetController() as QuestTrackerObjectiveLogicController;
      if IsDefined(ctrl) {
        let entry: wref<JournalQuestObjective> = ctrl.GetObjectiveEntry();
        if IsDefined(entry) && Equals(entry.GetId(), "04_corpo_plaza") {
          renderedDavid = ctrl.UpdateEdgerunnersHealthBar(showBar, "David", hpPct, secsLeft);
        }
      }
    }
    i += 1;
  }
  if IsDefined(encSys) {
    encSys.RecordTrackerBarState("David", showBar && NotEquals(renderedDavid, ""), renderedDavid);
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
  let renderedKiwi: String = "";
  while i < count {
    let w: wref<inkWidget> = inkCompoundRef.GetWidgetByIndex(this.m_ObjectiveContainer, i);
    if IsDefined(w) {
      let ctrl: wref<QuestTrackerObjectiveLogicController> = w.GetController() as QuestTrackerObjectiveLogicController;
      if IsDefined(ctrl) {
        let entry: wref<JournalQuestObjective> = ctrl.GetObjectiveEntry();
        if IsDefined(entry) && Equals(entry.GetId(), "03b_save_kiwi") {
          renderedKiwi = ctrl.UpdateEdgerunnersHealthBar(showBar, "Kiwi", hpPct, secsLeft);
        }
      }
    }
    i += 1;
  }
  if IsDefined(encSys) {
    encSys.RecordTrackerBarState("Kiwi", showBar && NotEquals(renderedKiwi, ""), renderedKiwi);
  }
}

@addMethod(QuestTrackerGameController)
private func UpdateEdgerunnersFaradayCombatBar(gi: GameInstance, showBar: Bool, evacActive: Int32, secsLeft: Int32) -> String {
  let displayText: String = "";
  let fillRatio: Float = 0.0;
  let isUrgent: Bool = false;
  if evacActive == 2 {
    displayText = "AV Leaving!";
    fillRatio = 1.0;
    isUrgent = true;
  } else if evacActive == 1 {
    let mins: Int32 = secsLeft / 60;
    let secs: Int32 = secsLeft % 60;
    let secStr: String = secs < 10 ? s"0\(secs)" : s"\(secs)";
    displayText = s"Faraday Evac: \(mins):\(secStr)";
    fillRatio = ClampF(Cast<Float>(secsLeft) / Cast<Float>(EdgerunnersConfig.FaradayEvacCountdownSeconds()), 0.0, 1.0);
    isUrgent = secsLeft <= 15;
  }
  if !showBar || Equals(displayText, "") {
    if IsDefined(this.m_edgerunnersFaradayCombatBarRow) {
      this.m_edgerunnersFaradayCombatBarRow.SetVisible(false);
    }
    return "";
  }
  if !IsDefined(this.m_edgerunnersFaradayCombatBarRow) {
    let host: ref<inkCompoundWidget> = inkWidgetRef.Get(this.m_questTrackerContainer) as inkCompoundWidget;
    if !IsDefined(host) {
      host = this.GetRootCompoundWidget();
    }
    if IsDefined(host) {
      let row: ref<inkHorizontalPanel> = new inkHorizontalPanel();
      row.SetName(n"EdgerunnersFaradayCombatBarRow");
      row.SetHAlign(inkEHorizontalAlign.Left);
      row.SetVAlign(inkEVerticalAlign.Center);
      row.SetMargin(0.0, 128.0, 0.0, 0.0);
      row.Reparent(host);

      let track: ref<inkCanvas> = new inkCanvas();
      track.SetSize(160.0, 14.0);
      track.SetVAlign(inkEVerticalAlign.Center);
      track.SetMargin(0.0, 0.0, 12.0, 0.0);
      track.Reparent(row);

      let bg: ref<inkRectangle> = new inkRectangle();
      bg.SetSize(160.0, 14.0);
      let bgCol: HDRColor;
      bgCol.Red = 0.14; bgCol.Green = 0.14; bgCol.Blue = 0.16; bgCol.Alpha = 0.85;
      bg.SetTintColor(bgCol);
      bg.Reparent(track);

      let fill: ref<inkRectangle> = new inkRectangle();
      fill.SetSize(160.0, 14.0);
      fill.Reparent(track);

      let label: ref<inkText> = new inkText();
      label.SetFontFamily("base\\gameplay\\gui\\fonts\\blender\\blender.inkfontfamily", n"Medium");
      label.SetFontSize(28);
      label.SetLetterCase(textLetterCase.OriginalCase);
      label.SetFitToContent(true);
      label.Reparent(row);

      this.m_edgerunnersFaradayCombatBarRow = row;
      this.m_edgerunnersFaradayCombatBarFill = fill;
      this.m_edgerunnersFaradayCombatBarText = label;
    }
  }
  if IsDefined(this.m_edgerunnersFaradayCombatBarRow) {
    let barCol: HDRColor;
    if isUrgent {
      barCol.Red = 1.0; barCol.Green = 0.24; barCol.Blue = 0.20; barCol.Alpha = 1.0;
    } else {
      barCol.Red = 0.98; barCol.Green = 0.72; barCol.Blue = 0.18; barCol.Alpha = 1.0;
    }
    if IsDefined(this.m_edgerunnersFaradayCombatBarFill) {
      this.m_edgerunnersFaradayCombatBarFill.SetSize(ClampF(fillRatio, 0.0, 1.0) * 160.0, 14.0);
      this.m_edgerunnersFaradayCombatBarFill.SetTintColor(barCol);
    }
    if IsDefined(this.m_edgerunnersFaradayCombatBarText) {
      this.m_edgerunnersFaradayCombatBarText.SetText(displayText);
      this.m_edgerunnersFaradayCombatBarText.SetTintColor(barCol);
    }
    this.m_edgerunnersFaradayCombatBarRow.SetVisible(true);
    return displayText;
  }
  return "";
}

@addMethod(QuestTrackerGameController)
private func GetEdgerunnersGameInstance() -> GameInstance {
  let playerObj: ref<GameObject> = this.m_player;
  if !IsDefined(playerObj) {
    playerObj = this.GetPlayerControlledObject();
  }
  if IsDefined(playerObj) {
    return playerObj.GetGame();
  }
  return GetGameInstance();
}

@addMethod(QuestTrackerGameController)
private func EnsureEdgerunnersListenersRegistered() -> Void {
  let gi: GameInstance = this.GetEdgerunnersGameInstance();
  let encSysReg: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
  if IsDefined(encSysReg) {
    encSysReg.RegisterQuestTrackerController(this);
  }
  let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
  if !IsDefined(qs) {
    return;
  }
  if this.m_edgerunnersTrackerListenerID == 0u {
    this.m_edgerunnersTrackerListenerID = qs.RegisterListener(EdgerunnersFacts.HudTrackerSeq(), this, n"OnEdgerunnersTrackerSeqChanged");
  }
  if this.m_edgerunnersDavidTimerListenerID == 0u {
    this.m_edgerunnersDavidTimerListenerID = qs.RegisterListener(EdgerunnersFacts.DavidSecondsLeft(), this, n"OnEdgerunnersDavidTimerChanged");
  }
  if this.m_edgerunnersDavidActiveListenerID == 0u {
    this.m_edgerunnersDavidActiveListenerID = qs.RegisterListener(EdgerunnersFacts.DavidCountdownActive(), this, n"OnEdgerunnersDavidTimerChanged");
  }
  if this.m_edgerunnersKiwiTimerListenerID == 0u {
    this.m_edgerunnersKiwiTimerListenerID = qs.RegisterListener(EdgerunnersFacts.KiwiSecondsLeft(), this, n"OnEdgerunnersKiwiTimerChanged");
  }
  if this.m_edgerunnersKiwiActiveListenerID == 0u {
    this.m_edgerunnersKiwiActiveListenerID = qs.RegisterListener(EdgerunnersFacts.KiwiCountdownActive(), this, n"OnEdgerunnersKiwiTimerChanged");
  }
  if this.m_edgerunnersFaradayActiveListenerID == 0u {
    this.m_edgerunnersFaradayActiveListenerID = qs.RegisterListener(EdgerunnersFacts.FaradayEvacActive(), this, n"OnEdgerunnersFaradayTimerChanged");
  }
  if this.m_edgerunnersFaradaySecListenerID == 0u {
    this.m_edgerunnersFaradaySecListenerID = qs.RegisterListener(EdgerunnersFacts.FaradayEvacSecondsLeft(), this, n"OnEdgerunnersFaradayTimerChanged");
  }
}

@addMethod(QuestTrackerGameController)
public func OnEdgerunnersFaradayTimerChanged(value: Int32) -> Void {
  let gi: GameInstance = this.GetEdgerunnersGameInstance();
  let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
  let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
  let evacActive: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.FaradayEvacActive()) : 0;
  let fKilled: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.FaradayKilled()) : 0;
  let fEscaped: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.FaradayEscaped()) : 0;
  let showBar: Bool = (evacActive == 1 || evacActive == 2) && fKilled == 0 && fEscaped == 0;
  let secsLeft: Int32 = IsDefined(qs) ? Max(0, qs.GetFact(EdgerunnersFacts.FaradayEvacSecondsLeft())) : 0;

  let useCombatBar: Bool = (IsDefined(this.m_edgerunnersObjectiveText) && this.m_edgerunnersObjectiveText.IsVisible())
    || (IsDefined(encSys) && encSys.HasActiveHudTrackerStage());
  if useCombatBar {
    let renderedCombat: String = this.UpdateEdgerunnersFaradayCombatBar(gi, showBar, evacActive, secsLeft);
    if IsDefined(encSys) {
      encSys.RecordTrackerBarState("Faraday", showBar && NotEquals(renderedCombat, ""), renderedCombat);
    }
    return;
  }
  if IsDefined(this.m_edgerunnersFaradayCombatBarRow) {
    this.m_edgerunnersFaradayCombatBarRow.SetVisible(false);
  }

  let displayText: String = "";
  let fillRatio: Float = 0.0;
  let isUrgent: Bool = false;
  if evacActive == 2 {
    displayText = "AV Leaving!";
    fillRatio = 1.0;
    isUrgent = true;
  } else if evacActive == 1 {
    let mins: Int32 = secsLeft / 60;
    let secs: Int32 = secsLeft % 60;
    let secStr: String = secs < 10 ? s"0\(secs)" : s"\(secs)";
    displayText = s"Faraday Evac: \(mins):\(secStr)";
    fillRatio = ClampF(Cast<Float>(secsLeft) / Cast<Float>(EdgerunnersConfig.FaradayEvacCountdownSeconds()), 0.0, 1.0);
    isUrgent = secsLeft <= 15;
  }

  let count: Int32 = inkCompoundRef.GetNumChildren(this.m_ObjectiveContainer);
  let i: Int32 = 0;
  let renderedFaraday: String = "";
  while i < count {
    let w: wref<inkWidget> = inkCompoundRef.GetWidgetByIndex(this.m_ObjectiveContainer, i);
    if IsDefined(w) {
      let ctrl: wref<QuestTrackerObjectiveLogicController> = w.GetController() as QuestTrackerObjectiveLogicController;
      if IsDefined(ctrl) {
        let entry: wref<JournalQuestObjective> = ctrl.GetObjectiveEntry();
        if IsDefined(entry) && Equals(entry.GetId(), "04d_finish_faraday") {
          renderedFaraday = ctrl.UpdateEdgerunnersTimerBar(showBar, displayText, fillRatio, isUrgent);
        }
      }
    }
    i += 1;
  }
  if IsDefined(encSys) {
    encSys.RecordTrackerBarState("Faraday", showBar && NotEquals(renderedFaraday, ""), renderedFaraday);
  }
}

@addMethod(QuestTrackerGameController)
private func IsEdgerunnersHudStageActive() -> Bool {
  let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(this.GetEdgerunnersGameInstance());
  return IsDefined(encSys) && encSys.HasActiveHudTrackerStage();
}

@addMethod(QuestTrackerGameController)
private func ApplyEdgerunnersHudTracker() -> Bool {
  this.EnsureEdgerunnersListenersRegistered();
  let gi: GameInstance = this.GetEdgerunnersGameInstance();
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
        txt.SetMargin(0.0, 82.0, 0.0, 0.0);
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
    this.OnEdgerunnersFaradayTimerChanged(0);
    return true;
  }

  if IsDefined(this.m_edgerunnersObjectiveText) {
    this.m_edgerunnersObjectiveText.SetVisible(false);
  }
  if IsDefined(this.m_edgerunnersFaradayCombatBarRow) {
    this.m_edgerunnersFaradayCombatBarRow.SetVisible(false);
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

@addMethod(QuestTrackerGameController)
public func OnEdgerunnersPlayerAttach(playerPuppet: ref<GameObject>) -> Void {
  if !IsDefined(playerPuppet) {
    return;
  }
  if !IsDefined(this.m_player) {
    this.m_player = playerPuppet;
  }
  this.EnsureEdgerunnersListenersRegistered();
  let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(playerPuppet.GetGame());
  if IsDefined(qs) && qs.GetFact(EdgerunnersFacts.FaradayEvacActive()) > 0 {
    this.OnEdgerunnersFaradayTimerChanged(0);
  }
}

@addMethod(QuestTrackerGameController)
protected cb func OnPlayerAttach(playerPuppet: ref<GameObject>) -> Bool {
  this.OnEdgerunnersPlayerAttach(playerPuppet);
  return true;
}

@wrapMethod(QuestTrackerGameController)
protected cb func OnInitialize() -> Bool {
  let res: Bool = wrappedMethod();
  this.EnsureEdgerunnersListenersRegistered();
  this.UpdateTrackerData();
  return res;
}

@wrapMethod(QuestTrackerGameController)
protected cb func OnUninitialize() -> Bool {
  let giUninit: GameInstance = this.GetEdgerunnersGameInstance();
  let encSysUninit: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(giUninit);
  if IsDefined(encSysUninit) {
    encSysUninit.UnregisterQuestTrackerController(this);
  }
  let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(giUninit);
  if IsDefined(qs) {
    if this.m_edgerunnersTrackerListenerID != 0u {
      qs.UnregisterListener(EdgerunnersFacts.HudTrackerSeq(), this.m_edgerunnersTrackerListenerID);
      this.m_edgerunnersTrackerListenerID = 0u;
    }
    if this.m_edgerunnersDavidTimerListenerID != 0u {
      qs.UnregisterListener(EdgerunnersFacts.DavidSecondsLeft(), this.m_edgerunnersDavidTimerListenerID);
      this.m_edgerunnersDavidTimerListenerID = 0u;
    }
    if this.m_edgerunnersDavidActiveListenerID != 0u {
      qs.UnregisterListener(EdgerunnersFacts.DavidCountdownActive(), this.m_edgerunnersDavidActiveListenerID);
      this.m_edgerunnersDavidActiveListenerID = 0u;
    }
    if this.m_edgerunnersKiwiTimerListenerID != 0u {
      qs.UnregisterListener(EdgerunnersFacts.KiwiSecondsLeft(), this.m_edgerunnersKiwiTimerListenerID);
      this.m_edgerunnersKiwiTimerListenerID = 0u;
    }
    if this.m_edgerunnersKiwiActiveListenerID != 0u {
      qs.UnregisterListener(EdgerunnersFacts.KiwiCountdownActive(), this.m_edgerunnersKiwiActiveListenerID);
      this.m_edgerunnersKiwiActiveListenerID = 0u;
    }
    if this.m_edgerunnersFaradayActiveListenerID != 0u {
      qs.UnregisterListener(EdgerunnersFacts.FaradayEvacActive(), this.m_edgerunnersFaradayActiveListenerID);
      this.m_edgerunnersFaradayActiveListenerID = 0u;
    }
    if this.m_edgerunnersFaradaySecListenerID != 0u {
      qs.UnregisterListener(EdgerunnersFacts.FaradayEvacSecondsLeft(), this.m_edgerunnersFaradaySecListenerID);
      this.m_edgerunnersFaradaySecListenerID = 0u;
    }
  }
  return wrappedMethod();
}

@wrapMethod(QuestTrackerGameController)
private func UpdateTrackerData() -> Void {
  this.EnsureEdgerunnersListenersRegistered();
  if this.ApplyEdgerunnersHudTracker() {
    return;
  }
  wrappedMethod();
  this.OnEdgerunnersDavidTimerChanged(0);
  this.OnEdgerunnersKiwiTimerChanged(0);
  this.OnEdgerunnersFaradayTimerChanged(0);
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
    let gi: GameInstance = playerObj.GetGame();
    let incoming: DialogChoiceHubs = FromVariant<DialogChoiceHubs>(value);
    let playerPuppet: ref<PlayerPuppet> = playerObj as PlayerPuppet;
    let inHighSceneTier: Bool = IsDefined(playerPuppet) && PlayerPuppet.GetSceneTier(playerPuppet) >= 3;
    if !inHighSceneTier && EdgerunnersStateSystem.IsPostMikoshiJohnnySuppressed(gi) && ArraySize(incoming.choiceHubs) > 0 {
      let filtered: array<ListChoiceHubData>;
      let strippedAny: Bool = false;
      let i: Int32 = 0;
      while i < ArraySize(incoming.choiceHubs) {
        if EdgerunnersEncounterSystem.IsJohnnyOwnedDialogHub(incoming.choiceHubs[i]) {
          strippedAny = true;
        } else {
          ArrayPush(filtered, incoming.choiceHubs[i]);
        }
        i += 1;
      }
      if strippedAny {
        incoming.choiceHubs = filtered;
        value = ToVariant(incoming);
      }
    }
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
    if IsDefined(encSys) && encSys.HasActiveCustomDialogHub() {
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
  } else if Equals(replyId, "reply_regina_lucy_not_psycho") {
    let encSysL: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(GetGameInstance());
    if IsDefined(encSysL) {
      encSysL.OnReginaLucySmsReplySelected();
    }
  } else if Equals(replyId, "reply_ozob_come_over") || Equals(replyId, "reply_ozob_not_now") {
    let encSysO: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(GetGameInstance());
    if IsDefined(encSysO) {
      encSysO.OnOzobRomanceSmsReplySelected(replyId);
    }
  }
}

@wrapMethod(LiftDevice)
protected cb func OnGoToFloor(evt: ref<GoToFloor>) -> Bool {
  let gi: GameInstance = this.GetGame();
  let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
  let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
  if IsDefined(qs)
    && IsDefined(encSys)
    && encSys.IsEmbersTrapActive(qs)
    && (this.IsPlayerInsideLift()
      || LiftDevice.IsPlayerInsideElevator(gi)
      || Vector4.Distance2D(this.GetWorldPosition(), EdgerunnersConfig.EmbersElevatorCenterPosition()) <= 5.0) {
    let ps: ref<PlayerSystem> = GameInstance.GetPlayerSystem(gi);
    let player: ref<GameObject> = IsDefined(ps) ? ps.GetLocalPlayerControlledGameObject() : null;
    if IsDefined(player) && Vector4.Distance2D(player.GetWorldPosition(), EdgerunnersConfig.EmbersElevatorCenterPosition()) <= 3.0 {
      encSys.TriggerEmbersElevatorTrap();
      return true;
    }
  }
  return wrappedMethod(evt);
}

// =============================================================================
// Conditional Claire Afterlife Bar Menu: Hide David Martinez Drink Until David Dies
// (Vendors.wat_lch_foodshop_01 / Items.TopQualityAlcohol10) on new & existing saves.
// =============================================================================

@addMethod(Vendor)
private func IsEdgerunnersClaireAfterlifeBar() -> Bool {
  if this.m_tweakID == t"Vendors.wat_lch_foodshop_01" {
    return true;
  }
  return IsDefined(this.m_vendorRecord) && this.m_vendorRecord.GetID() == t"Vendors.wat_lch_foodshop_01";
}

@addMethod(Vendor)
private func ShouldHideEdgerunnersDavidDrink() -> Bool {
  return !EdgerunnersStateSystem.IsDavidDead(this.m_gameInstance);
}

@addMethod(Vendor)
private func StripEdgerunnersDavidDrinkFromStock() -> Void {
  if !this.IsEdgerunnersClaireAfterlifeBar() || !this.ShouldHideEdgerunnersDavidDrink() {
    return;
  }
  let removedAny: Bool = false;
  let i: Int32 = ArraySize(this.m_stock) - 1;
  while i >= 0 {
    if ItemID.GetTDBID(this.m_stock[i].itemID) == t"Items.TopQualityAlcohol10" {
      ArrayErase(this.m_stock, i);
      removedAny = true;
    }
    i -= 1;
  }
  if removedAny {
    this.m_inventoryInit = false;
  }
}

@addMethod(Vendor)
private func EnsureEdgerunnersDavidDrinkInStock() -> Void {
  if !this.IsEdgerunnersClaireAfterlifeBar()
    || this.ShouldHideEdgerunnersDavidDrink()
    || !this.m_stockInit
    || !IsDefined(this.m_vendorRecord) {
    return;
  }
  let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.m_gameInstance);
  if !IsDefined(qs) || qs.GetFact(EdgerunnersFacts.ClaireDrinkRestored()) != 0 {
    return;
  }
  let player: ref<PlayerPuppet> = GetPlayer(this.m_gameInstance);
  if !IsDefined(player) {
    return;
  }
  if this.GetItemIndex(ItemID.FromTDBID(t"Items.TopQualityAlcohol10")) != -1 {
    qs.SetFact(EdgerunnersFacts.ClaireDrinkRestored(), 1);
    return;
  }
  let itemPool: array<wref<VendorItem_Record>>;
  this.m_vendorRecord.ItemStock(itemPool);
  let i: Int32 = 0;
  let restoredAny: Bool = false;
  while i < ArraySize(itemPool) {
    let vendorItem: wref<VendorItem_Record> = itemPool[i];
    if IsDefined(vendorItem) && IsDefined(vendorItem.Item()) && vendorItem.Item().GetID() == t"Items.TopQualityAlcohol10" {
      let stacks: array<SItemStack>;
      this.CreateStacksFromVendorItem(stacks, vendorItem, player);
      let j: Int32 = 0;
      while j < ArraySize(stacks) {
        this.AddItemsToStock(stacks[j]);
        restoredAny = true;
        j += 1;
      }
    }
    i += 1;
  }
  if restoredAny {
    this.m_inventoryInit = false;
    qs.SetFact(EdgerunnersFacts.ClaireDrinkRestored(), 1);
  }
}

@wrapMethod(Vendor)
private func CreateStacksFromVendorItem(out outputStacks: array<SItemStack>, vendorItem: wref<VendorItem_Record>, player: ref<PlayerPuppet>) -> Void {
  if this.IsEdgerunnersClaireAfterlifeBar()
    && this.ShouldHideEdgerunnersDavidDrink()
    && IsDefined(vendorItem)
    && IsDefined(vendorItem.Item())
    && vendorItem.Item().GetID() == t"Items.TopQualityAlcohol10" {
    return;
  }
  wrappedMethod(outputStacks, vendorItem, player);
}

@wrapMethod(Vendor)
public func OnRestored(gameInstance: GameInstance, forceReinit: Bool) -> Void {
  wrappedMethod(gameInstance, forceReinit);
  this.StripEdgerunnersDavidDrinkFromStock();
  this.EnsureEdgerunnersDavidDrinkInStock();
}

@wrapMethod(Vendor)
private func FillVendorInventory(allowRegeneration: Bool) -> Void {
  this.StripEdgerunnersDavidDrinkFromStock();
  this.EnsureEdgerunnersDavidDrinkInStock();
  wrappedMethod(allowRegeneration);
  this.StripEdgerunnersDavidDrinkFromStock();
}

@wrapMethod(Vendor)
public func GetItemsForSale(checkPlayerCanBuy: Bool) -> array<SItemStack> {
  this.StripEdgerunnersDavidDrinkFromStock();
  this.EnsureEdgerunnersDavidDrinkInStock();
  let items: array<SItemStack> = wrappedMethod(checkPlayerCanBuy);
  if this.IsEdgerunnersClaireAfterlifeBar() && this.ShouldHideEdgerunnersDavidDrink() {
    let i: Int32 = ArraySize(items) - 1;
    while i >= 0 {
      if ItemID.GetTDBID(items[i].itemID) == t"Items.TopQualityAlcohol10" {
        ArrayErase(items, i);
      }
      i -= 1;
    }
  }
  return items;
}
