module Edgerunners2076

// =============================================================================
// Encounter Monitor Request & Tracking Classes (Zero Persistent Fields)
// =============================================================================

public enum EdgerunnersPendingLaunchKind {
  None = 0,
  BadlandsGauntlet = 1,
  CorpoPlaza = 2
}

public class EdgerunnersEncounterDelayCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersEncounterSystem>;
  private let m_kind: Int32;
  private let m_intArg: Int32;

  public static func Create(system: ref<EdgerunnersEncounterSystem>, kind: Int32, opt intArg: Int32) -> ref<EdgerunnersEncounterDelayCallback> {
    let cb: ref<EdgerunnersEncounterDelayCallback> = new EdgerunnersEncounterDelayCallback();
    cb.m_system = system;
    cb.m_kind = kind;
    cb.m_intArg = intArg;
    return cb;
  }

  public func Call() -> Void {
    if !IsDefined(this.m_system) {
      return;
    }
    switch this.m_kind {
      case 1: this.m_system.OnEncounterMonitorTick(); break;
      case 2: this.m_system.OnPendingLaunchPollTick(); break;
      case 3: this.m_system.OnSpikedBdKnockoutStep(this.m_intArg); break;
      case 4: this.m_system.OnKiwiSosSmsTick(); break;
      case 5: this.m_system.OnFalcoLooseEndsSmsTick(); break;
      case 6: this.m_system.OnWave2VoiceDelayTick(this.m_intArg); break;
      case 7: this.m_system.OnPostTestPanamToKiwiDelayFired(); break;
      case 8: this.m_system.OnFaradayFlightTick(); break;
      case 9: this.m_system.OnFaradaySettleTick(); break;
      case 10: this.m_system.OnTraumaAvWreckDespawnTick(); break;
      case 11: this.m_system.OnRebeccaMotelShootTick(); break;
      case 12: this.m_system.OnRebeccaMotelReplyTick(); break;
      case 13: this.m_system.OnLucyMotelReplyTick(); break;
      case 14: this.m_system.OnKiwiBalconyTrapStep(this.m_intArg); break;
      case 15: this.m_system.OnOzobAptSandwichAttachTick(); break;
      case 16: this.m_system.OnOzobMotelEatSetupTick(); break;
      case 17: this.m_system.OnSteveStairsSetupTick(); break;
      case 18: this.m_system.OnSunsetMotelWave1DelayFired(); break;
      default: break;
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

  public let m_playerAttachedCallbackID: Uint32;
  public let m_monitorDelayID: DelayID;
  public let m_monitorRunning: Bool;

  // Active Badlands 3-wave raid state (0=idle, 1=4 Arasaka, 2=6 Arasaka, 3=4 MaxTac + 4 NetWatch, 4=Extraction).
  public let m_badlandsWave: Int32;
  public let m_badlandsNeedsRespawn: Bool;
  public let m_badlandsLaunchSimTime: Float;
  public let m_pendingWaveRequests: array<ref<EdgerunnersPendingWaveSpawn>>;
  public let m_waveEnemies: array<ref<EdgerunnersWaveEnemy>>;

  // Badlands unmarked container & exit vehicle zone anchors.
  public let m_hasContainerPos: Bool;
  public let m_containerPos: Vector4;
  public let m_hasExitPos: Bool;
  public let m_exitZonePos: Vector4;
  public let m_kiroshiDetected: Bool;
  public let m_kiroshiNotified: Bool;
  public let m_trackedLootItemID: ItemID;
  public let m_baselineLootQty: Int32;
  public let m_hasTrackedLoot: Bool;

  // World mappins (Exit Vehicle, Optional Prototype Immunoblocker,
  // 5.0 km Badlands Ghost Ping, Pulsing Triage Pins & Zero-CET Act Progression Waypoint).
  public let m_hasExitMappin: Bool;
  public let m_exitMappinID: NewMappinID;
  public let m_hasOptionalLootMappin: Bool;
  public let m_optionalLootMappinID: NewMappinID;
  public let m_hasGhostPingMappin: Bool;
  public let m_ghostPingMappinID: NewMappinID;
  public let m_hasActWaypointMappin: Bool;
  public let m_actWaypointMappinID: NewMappinID;
  public let m_actWaypointKind: Int32;
  public let m_bouncedJournalPinHashes: array<Uint32>;
  public let m_lastDavidBarVisible: Bool;
  public let m_lastKiwiBarVisible: Bool;
  public let m_lastDavidBarText: String;
  public let m_lastKiwiBarText: String;
  public let m_lastFaradayBarVisible: Bool;
  public let m_lastFaradayBarText: String;

  // Corpo Plaza Faraday + Trauma Team AV Extraction (transient only; zero persistent let).
  // States: 0=Idle, 1=Descending, 2=LandedPerimeter, 3=MedicPickup, 4=LiftoffEscape, 5=AbortedEmptyLiftoff, 6=StrandedOnFoot
  public let m_faradayEvacState: Int32;
  public let m_faradayRequestID: Uint32;
  public let m_faradayPuppet: wref<NPCPuppet>;
  public let m_faradayID: EntityID;
  public let m_faradayBoarded: Bool;
  public let m_faradayLimpDispatched: Bool;
  public let m_faradayLastPos: Vector4;
  public let m_faradayLastHpPct: Float;
  public let m_faradayFlightNoAvTicks: Int32;
  public let m_faradaySuppressFootBanner: Bool;
  public let m_traumaMedicReqID: Uint32;
  public let m_traumaMedicPuppet: wref<NPCPuppet>;
  public let m_traumaAvRequestID: Uint32;
  public let m_traumaAvFallbackTried: Bool;
  public let m_attachedTraumaAv: wref<VehicleObject>;
  public let m_h10OmegaBottleObj: wref<GameObject>;
  public let m_h10PseudoBottleObj: wref<GameObject>;
  public let m_questTrackerCtrl: wref<QuestTrackerGameController>;
  public let m_traumaAv: wref<VehicleObject>;
  public let m_traumaAvID: EntityID;
  public let m_traumaAvHp: Float;
  public let m_traumaAvDestroyed: Bool;
  public let m_traumaAvBrakeStalls: Int32;
  public let m_traumaAvBrakePauseUntil: Float;
  public let m_traumaEscortReqIDs: array<Uint32>;
  public let m_traumaEscortPuppets: array<wref<NPCPuppet>>;
  public let m_traumaEscortIDs: array<EntityID>;
  public let m_traumaEscortSpawned: Bool;
  public let m_traumaMedicPickupSent: Bool;
  public let m_traumaAvFlightStartPos: Vector4;
  public let m_traumaAvFlightEndPos: Vector4;
  public let m_traumaAvFlightStartTime: Float;
  public let m_traumaAvFlightDuration: Float;
  public let m_traumaAvYaw: Float;
  public let m_traumaAvAbortedLiftoffAt: Float;
  public let m_faradayFlightDelayID: DelayID;
  public let m_faradaySettleDelayID: DelayID;
  public let m_traumaAvWreckDelayID: DelayID;
  public let m_hasFaradayLiveMappin: Bool;
  public let m_faradayLiveMappinID: NewMappinID;
  public let m_faradayLiveMappinOnAv: Bool;
  public let m_afterlifeKiwiSpawned: Bool;
  public let m_hasAfterlifeKiwiMappin: Bool;
  public let m_afterlifeKiwiMappinID: NewMappinID;
  public let m_afterlifeKiwiPromptIs15Int: Bool;
  public let m_kiwiPreShardLineShown: Bool;
  public let m_activeDialogHubID: Int32;
  public let m_activeDialogHubs: DialogChoiceHubs;
  public let m_dialogChoiceCount: Int32;
  public let m_dialogSelectedIndex: Int32;
  public let m_dialogInputRegistered: Bool;
  public let m_spikedBdKnockoutActive: Bool;
  public let m_spikedBdKnockoutDelayID: DelayID;
  public let m_kiwiSosSmsDelayID: DelayID;
  public let m_falcoLooseEndsSmsDelayID: DelayID;
  public let m_embersTrapTriggered: Bool;
  public let m_gasStationAmbushSpawned: Bool;
  public let m_gasStationAmbushActive: Bool;
  public let m_gasStationWraithsSpawned: Int32;
  public let m_hasGasStationKiwiMappin: Bool;
  public let m_gasStationKiwiMappinID: NewMappinID;
  public let m_missionLocked: Bool;
  public let m_lastHudTrackerSig: String;

  // Corpo Plaza encounter tracking, Limiter Override buff handles & periodic combat refresh.
  public let m_corpoPlazaActive: Bool;
  public let m_smasherSeenInPlaza: Bool;
  public let m_corpoPlazaNeedsRespawn: Bool;
  public let m_corpoPlazaMissingBossTicks: Int32;
  public let m_corpoPlazaBossRespawnAttempts: Int32;
  public let m_corpoPlazaCenter: Vector4;
  public let m_corpoPlazaNextTrafficSweepTime: Float;
  public let m_corpoPlazaTrafficSweeps: Int32;
  public let m_corpoPlazaClearedVehicles: Int32;
  public let m_corpoPlazaClearedPeds: Int32;
  public let m_corpoPlazaPanickedPeds: Int32;
  public let m_engageRefreshTicks: Int32;
  public let m_overridePlayerMods: array<ref<gameStatModifierData>>;
  public let m_overrideDavidMods: array<ref<gameStatModifierData>>;
  public let m_overrideDavidEntityID: EntityID;
  public let m_overrideBuffActive: Bool;
  public let m_davidStabilizeAttempted: Bool;
  public let m_davidCybskelStruggleStage: Int32;
  public let m_davidCybskelNextStageTime: Float;
  public let m_davidCybskelLastHpPct: Float;

  // Streaming-safe pending-launch poll state (transient only; never persistent).
  public let m_pendingLaunchKind: EdgerunnersPendingLaunchKind;
  public let m_pendingLaunchDelayID: DelayID;
  public let m_pendingLaunchAttemptsLeft: Int32;
  public let m_pendingLaunchSettleTicks: Int32;

  // Pre-Afterlife Northside Construction Site NCPD Scanner Hustle state (transient only).
  public let m_hasConstructionNcpdMappin: Bool;
  public let m_constructionNcpdMappinID: NewMappinID;
  public let m_constructionSiteSpawned: Bool;
  public let m_rebeccaAggroed: Bool;
  public let m_crewEscalated: Bool;
  public let m_davidHostile: Bool;
  public let m_lucyHostile: Bool;
  public let m_lucyNextHackTime: Float;
  public let m_lucyHackIndex: Int32;
  public let m_davidSandyActive: Bool;
  public let m_davidSandyNextToggleTime: Float;
  public let m_constructionWeaponThreatTicks: Int32;
  public let m_constructionCombatRefreshTicks: Int32;
  public let m_pendingCorpseRequests: array<Uint32>;
  public let m_constructionCorpses: array<EntityID>;

  // Pre-Afterlife Arroyo West Maine Cyberpsycho Sighting state (transient only).
  public let m_hasMainePsychoMappin: Bool;
  public let m_mainePsychoMappinID: NewMappinID;
  public let m_mainePsychoSpawned: Bool;
  public let m_maineDorioShardDropped: Bool;
  public let m_maineFaultShardDropped: Bool;
  public let m_pendingMaineCorpseRequests: array<ref<EdgerunnersPendingWaveSpawn>>;
  public let m_maineCorpses: array<EntityID>;
  public let m_pendingMaineMaxTacRequests: array<ref<EdgerunnersPendingWaveSpawn>>;
  public let m_maineMaxTac: array<ref<EdgerunnersWaveEnemy>>;
  public let m_maineCombatRefreshTicks: Int32;
  public let m_maineMaxTacProvoked: Bool;
  public let m_maineMaxTacStoodDown: Bool;

  // Pre-Afterlife Japantown Lucy Fake Cyberpsycho Sighting state (transient only).
  public let m_hasLucyApartmentMappin: Bool;
  public let m_lucyApartmentMappinID: NewMappinID;
  public let m_lucyApartmentSpawned: Bool;
  public let m_lucyApartmentCombatPresetSet: Bool;
  public let m_lucyApartmentHitByPlayer: Bool;
  public let m_lucyApartmentHostile: Bool;
  public let m_lucyApartmentWalkingAway: Bool;
  public let m_lucyApartmentHangAroundElapsed: Float;
  public let m_lucyApartmentMissingTicks: Int32;
  public let m_lucyApartmentRespawnAttempts: Int32;
  public let m_lucyApartmentCombatRefreshTicks: Int32;
  public let m_lucyApartmentHostileRefreshTicks: Int32;
  public let m_lucyApartmentNextHackNetWatchTime: Float;
  public let m_pendingLucyCorpseRequests: array<ref<EdgerunnersPendingWaveSpawn>>;
  public let m_lucyCorpses: array<EntityID>;
  public let m_pendingLucyNetWatchRequests: array<ref<EdgerunnersPendingWaveSpawn>>;
  public let m_lucyNetWatch: array<ref<EdgerunnersWaveEnemy>>;

  // Outdoor prologue terrain-streaming settle counters (2 consecutive 0.5s ticks = 1.0s settle).
  public let m_maineStreamSettleTicks: Int32;
  public let m_lucyStreamSettleTicks: Int32;
  public let m_rebeccaStreamSettleTicks: Int32;
  public let m_constructionStreamSettleTicks: Int32;
  public let m_maineCorpseBatchIndex: Int32;
  public let m_maineSettleStallTicks: Int32;
  public let m_lucySettleStallTicks: Int32;
  public let m_lucySkipDiagLogged: Bool;
  public let m_reginaOpeningSmsCooldownTicks: Int32;

  // Pre-Afterlife All Foods Rebecca Fake Cyberpsycho Sighting state (transient only).
  public let m_hasRebeccaAllFoodsMappin: Bool;
  public let m_rebeccaAllFoodsMappinID: NewMappinID;
  public let m_rebeccaAllFoodsSpawned: Bool;
  public let m_rebeccaAllFoodsCombatPresetSet: Bool;
  public let m_allFoodsRebeccaHitByPlayer: Bool;
  public let m_allFoodsRebeccaHostile: Bool;
  public let m_allFoodsRebeccaKillHandled: Bool;
  public let m_rebeccaAllFoodsWalkingAway: Bool;
  public let m_rebeccaMotelShootActive: Bool;
  public let m_rebeccaMotelReplyDelayID: DelayID;
  public let m_rebeccaMotelShootDelayID: DelayID;
  public let m_kiwiBalconyTrapPhase: Int32;
  public let m_kiwiBalconyTrapDelayID: DelayID;
  public let m_lucyMotelTrapActive: Bool;
  public let m_lucyMotelReplyDelayID: DelayID;
  public let m_kiwiBalconyLastPity: Bool;
  public let m_ozobMotelSandwichDropped: Bool;
  public let m_ozobAptSandwichArmed: Bool;
  public let m_ozobAptSandwichAttached: Bool;
  public let m_ozobAptSandwichAttachRetries: Int32;
  public let m_ozobAptSandwichDropped: Bool;
  public let m_lastOzobSandwichDropZ: Float;
  public let m_lastOzobSandwichDropID: EntityID;
  public let m_lastOzobSandwichDropPos: Vector4;
  public let m_steveStairsSpawned: Bool;
  public let m_lastSteveWorkspotNodeRef: String;
  public let m_steveStairsSetupRetries: Int32;
  public let m_h10BoxingBotNextSpawnSimTime: Float;
  public let m_h10BoxingBotPendingDespawnID: EntityID;
  public let m_h10BoxingBotDespawnSimTime: Float;
  public let m_rebeccaAllFoodsHangAroundElapsed: Float;
  public let m_rebeccaAllFoodsMissingTicks: Int32;
  public let m_rebeccaAllFoodsRespawnAttempts: Int32;
  public let m_allFoodsRebeccaAlertElapsed: Float;
  public let m_allFoodsCombatRefreshTicks: Int32;
  public let m_allFoodsRebeccaRefreshTicks: Int32;
  public let m_pendingAllFoodsCorpseRequests: array<ref<EdgerunnersPendingWaveSpawn>>;
  public let m_allFoodsCorpses: array<EntityID>;
  public let m_pendingAllFoodsMaelstromRequests: array<ref<EdgerunnersPendingWaveSpawn>>;
  public let m_allFoodsMaelstrom: array<ref<EdgerunnersWaveEnemy>>;

  // Pre-Afterlife Quadra Type-66 Revenge Ambush state (replaces Construction Site when Rebecca died; transient only).
  // 0=Idle, 1=Spawning, 2=Chasing, 3=Dismounting, 4=OnFoot, 5=Disengaging
  public let m_revengeState: Int32;
  public let m_revengeVehicleRequestID: Uint32;
  public let m_revengeSpawnRequestTime: Float;
  public let m_revengeVehicle: wref<VehicleObject>;
  public let m_revengeVehicleID: EntityID;
  public let m_revengeLucy: wref<NPCPuppet>;
  public let m_revengeDavid: wref<NPCPuppet>;
  public let m_revengeLucyID: EntityID;
  public let m_revengeDavidID: EntityID;
  public let m_revengeAmbushStartTime: Float;
  public let m_revengeDismountStartTime: Float;
  public let m_revengeDisengageStartTime: Float;
  public let m_revengeStallElapsed: Float;
  public let m_revengeNextHackTime: Float;
  public let m_revengeCombatRefreshTicks: Int32;
  public let m_revengeWindowOpened: Bool;
  public let m_revengeHardUnmountDone: Bool;
  public let m_hasRevengeNcpdMappin: Bool;
  public let m_revengeNcpdMappinID: NewMappinID;
  public let m_revengeRetryBackoffUntil: Float;
  public let m_revengePssArmedByMod: Bool;
  public let m_revengePssArmTime: Float;
  public let m_revengeConsecutiveFailures: Int32;
  public let m_revengeChaseEngaged: Bool;
  public let m_revengeChaseEngageTime: Float;
  public let m_revengeLastGateLogTime: Float;

  // V's Apartment safe-zone bypass & 30% / 30s 4-MaxTac raid state (transient only; zero persistent fields).
  public let m_inApartment: Bool;
  public let m_currentApartmentIdx: Int32;
  public let m_aptRaidPending: Bool;
  public let m_aptRaidApartmentIdx: Int32;
  public let m_aptRaidTriggerTime: Float;
  public let m_aptRaidActive: Bool;
  public let m_aptRaidCombatRefreshTicks: Int32;
  public let m_pendingAptRaidRequests: array<ref<EdgerunnersPendingWaveSpawn>>;
  public let m_aptRaidMaxTac: array<ref<EdgerunnersWaveEnemy>>;

  // Vendor shop safe-zone bypass & monitor throttle state (transient only; zero persistent fields).
  public let m_inVendorShop: Bool;
  public let m_hasLastVendorShopPos: Bool;
  public let m_lastVendorShopPos: Vector4;
  public let m_monitorTickCount: Int32;
  public let m_safeZoneBypassCached: Bool;
  public let m_safeZoneBypassCacheValid: Bool;

  // Mikoshi custom music playback state (transient only; zero persistent fields).
  public let m_mikoshiMusicPlaying: Bool;
  public let m_mikoshiMusicDevOverride: Bool;
  public let m_mikoshiMusicStartSimTime: Float;
  public let m_mikoshiMusicSuppressTicks: Int32;

  // Mikoshi entrance 8-elite Arasaka guard ambush & repeat Data-Heist Raid state (transient only).
  public let m_pendingMikoshiGuardRequests: array<ref<EdgerunnersPendingWaveSpawn>>;
  public let m_mikoshiGuards: array<ref<EdgerunnersWaveEnemy>>;
  public let m_mikoshiGuardsSpawnedThisVisit: Bool;
  public let m_mikoshiGuardsAggroed: Bool;
  public let m_mikoshiGuardCombatRefreshTicks: Int32;
  public let m_mikoshiRaidWaveIndex: Int32;
  public let m_mikoshiRaidNestWaveSpawned: Bool;
  public let m_mikoshiRaidLobbyWaveSpawned: Bool;
  public let m_mikoshiDoorReentryLocked: Bool;
  public let m_firstEscapePhaseListenerID: Uint32;
  public let m_firstEscapeSettleStartSimTime: Float;
  public let m_firstEscapeNestWaveSpawned: Bool;
  public let m_firstEscapeLobbyWaveSpawned: Bool;
  public let m_mikoshiObjectiveMappinID: NewMappinID;
  public let m_hasMikoshiObjectiveMappin: Bool;
  public let m_mikoshiObjectiveMappinMode: Int32;
  public let m_mikoshiDoorPinID: NewMappinID;
  public let m_hasMikoshiDoorPin: Bool;
  public let m_mikoshiVanPinID: NewMappinID;
  public let m_hasMikoshiVanPin: Bool;
  public let m_mikoshiVanRequestID: Uint32;
  public let m_mikoshiVan: wref<VehicleObject>;
  public let m_mikoshiVanID: EntityID;
  public let m_mikoshiVanEscapePending: Bool;
  public let m_mikoshiVanIsFirstRun: Bool;
  public let m_mikoshiVanMounted: Bool;
  public let m_mikoshiVanWaitStartSimTime: Float;
  public let m_mikoshiVanMountedStartSimTime: Float;
  public let m_ozobAptRaidPromoted: Bool;
  public let m_ozobAptRaidTriggeredThisVisit: Bool;
  public let m_aptRaidIsOzobTriggered: Bool;
  public let m_partnerRaidRolledThisVisit: Bool;
  public let m_repeatRaidOp55n1SettlePending: Bool;
  public let m_maineSkipDiagLogged: Bool;
  public let m_h10BoxingBotRequestID: Uint32;
  public let m_h10BoxingBot: wref<NPCPuppet>;
  public let m_h10BoxingBotID: EntityID;
  public let m_h10BoxingPadPos: Vector4;
  public let m_h10BoxingPadYaw: Float;
  public let m_h10BoxingSparActive: Bool;
  public let m_h10BoxingMatchEndSimTime: Float;
  public let m_h10DeskPillsLastUseSimTime: Float;
  public let m_lastJohnnyQuestSweepSimTime: Float;
  public let m_lastApartmentTier1PushSimTime: Float;

  // Infinite Reaper replay launch debounce (transient only).
  public let m_lastReaperLaunchSimTime: Float;

  // Corpo Plaza 4-Elite Ninja swap (when Smasher already defeated; transient only).
  public let m_corpoPlazaUsesNinjas: Bool;
  public let m_pendingCorpoNinjaRequests: array<ref<EdgerunnersPendingWaveSpawn>>;
  public let m_corpoPlazaNinjas: array<ref<EdgerunnersWaveEnemy>>;
  public let m_corpoPlazaNinjasSpawnedCount: Int32;

  // Watson / Little China 6-Scav ambush after 9 INT Kiwi shard inspection (transient only).
  public let m_scavAmbushSpawned: Bool;
  public let m_scavAmbushActive: Bool;
  public let m_scavAmbushSpawnedCount: Int32;
  public let m_pendingScavRequests: array<ref<EdgerunnersPendingWaveSpawn>>;
  public let m_scavAmbushEnemies: array<ref<EdgerunnersWaveEnemy>>;
  public let m_scavCombatRefreshTicks: Int32;

  // Post-test 1-game-day delay + 10s Panam-to-Kiwi separation (transient only).
  public let m_postTestKiwiDelayID: DelayID;

  // Sunset Motel Ozob massive sandwich rig & 5.0s Wave 1 delay (transient only).
  public let m_motelHangoutSpawned: Bool;
  public let m_motelSandwichDropped: Bool;
  public let m_motelWave1Pending: Bool;
  public let m_motelWave1DelayID: DelayID;

  // Corpo Plaza Falco + Lucy 4-Seat Getaway SUV extraction, ambient car hijack & Sunset Motel transit (transient only).
  // 0=Idle, 1=Spawning, 2=Parked, 3=Boarding, 4=DrivingToMotel, 5=JoggingToMotel, 6=ArrivedWalkToPanam
  public let m_getawaySuvState: Int32;
  public let m_getawaySuvRequestID: Uint32;
  public let m_getawaySuv: wref<VehicleObject>;
  public let m_getawaySuvID: EntityID;
  public let m_getawayFalco: wref<NPCPuppet>;
  public let m_getawayFalcoID: EntityID;
  public let m_getawayLucy: wref<NPCPuppet>;
  public let m_getawayLucyID: EntityID;
  public let m_getawayIsHijackedCar: Bool;
  public let m_getawayHijackAttempted: Bool;
  public let m_getawayWaypointIdx: Int32;
  public let m_getawayBoardingStartTime: Float;
  public let m_getawayDriveStartTime: Float;
  public let m_getawayArrivedStartTime: Float;
  public let m_getawayPanicFallbackSent: Bool;
  public let m_getawayHardMountDone: Bool;
  public let m_getawayHardUnmountDone: Bool;
  public let m_getawayWalkDispatched: Bool;
  public let m_getawayStallTicks: Int32;
  public let m_getawayStallCount: Int32;
  public let m_getawaySeatsReleased: Bool;
  public let m_getawayPssArmedByMod: Bool;
  public let m_getawayJogDispatched: Bool;

  // Post-Corpo-Plaza Sunset Motel Crew Reunion Hangout (transient only).
  public let m_reunionSpawned: Bool;
  public let m_reunionHealTicks: Int32;
  public let m_reunionHealAttempts: Int32;
  public let m_reunionSuvRequestID: Uint32;
  public let m_reunionSuv: wref<VehicleObject>;
  public let m_reunionSuvID: EntityID;
  public let m_devForceLucyHoodie: Bool;

  // Ozob Romance Partner (5-apartment interactive hangout; transient UI/pin state only).
  public let m_ozobHangoutMappinID: NewMappinID;
  public let m_hasOzobHangoutMappin: Bool;
  public let m_ozobChatIdx: Int32;
  public let m_ozobFlirtIdx: Int32;
  public let m_ozobCuddleIdx: Int32;
  public let m_ozobSpawnSimTime: Float;

  // Wave-2 Voice Expansion (transient latches, timestamps & tracked DelayIDs only — zero persistent fields).
  public let m_mikoshiAltVoListenerID: Uint32;
  public let m_kiwiInspectReplyDelayID: DelayID;
  public let m_motelPanamGreetDelayID: DelayID;
  public let m_getawayLucyVoDelayID: DelayID;
  public let m_getawayFalcoVoDelayID: DelayID;
  public let m_reunionFalcoVoDelayID: DelayID;
  public let m_embersTraceStartDelayID: DelayID;
  public let m_davidCybskelLastVoTime: Float;
  public let m_corpoVictoryVoPlayed: Bool;
  public let m_corpoVictoryVoTime: Float;
  public let m_getawayLucyVoPlayed: Bool;
  public let m_getawayLucyVoTime: Float;
  public let m_getawaySuvVoPlayed: Bool;
  public let m_gasKiwiOfferVoPlayed: Bool;
  public let m_constructionFallbackVoPlayed: Bool;
  public let m_rebeccaWalkAwayVoPlayed: Bool;
  public let m_revengeDavidVoPlayed: Bool;
  public let m_revengeDavidVoTime: Float;
  public let m_revengeLucyVoPlayed: Bool;
  public let m_maineArrivalVoPlayed: Bool;
  public let m_maineArrivalVoTime: Float;
  public let m_maineSurgeVoPlayed: Bool;
  public let m_motelPanamGreetVoPlayed: Bool;
  public let m_faradayEvacVoPlayed: Bool;
  public let m_faradayAvUnderFireVoPlayed: Bool;
  public let m_reunionDavidGreetPlayed: Bool;
  public let m_reunionFalcoGreetPlayed: Bool;
  public let m_ozobAptBreachVoPlayed: Bool;
  public let m_steveGreetingPlayed: Bool;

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
    EdgerunnersEncounterCorpoAndFaraday.ClearFaradayEvacTrackingOnly(this);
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
    this.m_monitorTickCount = 0;
    this.m_safeZoneBypassCached = false;
    this.m_safeZoneBypassCacheValid = false;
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

  public func ResetWave2VoiceLatches() -> Void {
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

  public func CancelWave2VoiceDelays() -> Void {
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
      EdgerunnersEncounterJournalAndDebug.EnsureMonitorRunning(this);
    }
  }

  public func OnDetach() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    this.m_monitorRunning = false;
    EdgerunnersEncounterMotelAndEndgame.CancelMotelRomanceTrapTimers(this);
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
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(this, 0);
    EdgerunnersEncounterMotelAndEndgame.StopMikoshiMusicIfPlaying(this, gi);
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
    EdgerunnersEncounterJournalAndDebug.ClearAllTrackingWithoutDespawn(this);
  }

  public func OnRestored(saveVersion: Int32, gameVersion: Int32) -> Void {
    EdgerunnersEncounterJournalAndDebug.ClearAfterlifeKiwiPrompt(this);
    EdgerunnersEncounterJournalAndDebug.ClearGasStationKiwiPrompt(this);
    EdgerunnersEncounterMotelAndEndgame.ClearOzobHangoutPrompt(this);
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(this, 0);
    EdgerunnersEncounterMotelAndEndgame.ClearMikoshiObjectivePin(this);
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
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(this, 207607);
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(this, 207608);
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(this, 207609);
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(this, 207610);
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(this, 207611);
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(this, 207612);
    EdgerunnersEncounterMotelAndEndgame.CancelMotelRomanceTrapTimers(this);
    this.CancelWave2VoiceDelays();
    this.ResetWave2VoiceLatches();
    this.m_allFoodsRebeccaKillHandled = false;
    this.m_firstEscapeSettleStartSimTime = -1.0;
    this.m_firstEscapeNestWaveSpawned = false;
    this.m_firstEscapeLobbyWaveSpawned = false;
    this.CancelSpikedBdKnockout();
    this.CancelKiwiSosSmsTimer();
    EdgerunnersEncounterMotelAndEndgame.CancelFaradaySmsTimers(this);
    EdgerunnersEncounterMotelAndEndgame.ResetEndgameTrapState(this);
    EdgerunnersEncounterJournalAndDebug.RemoveLimiterOverrideBuffs(this);
    EdgerunnersEncounterJournalAndDebug.ReleaseActiveMissionLock(this);
    this.CancelPendingLaunch();
    EdgerunnersEncounterJournalAndDebug.CancelMonitorTimer(this);
    EdgerunnersEncounterStage1.DisarmRevengePreventionSpawnIfOwned(this);
    EdgerunnersEncounterMotelAndEndgame.StopMikoshiMusicIfPlaying(this, this.GetGameInstance());
    this.RestoreCorpoPlazaCrowdDensityIfNeeded();
    EdgerunnersEncounterJournalAndDebug.ClearAllTrackingWithoutDespawn(this);
    this.SyncWatchesFromFacts();
  }

  public func OnPlayerPuppetAttached(playerPuppet: ref<GameObject>) -> Void {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGameInstance());
    let extActive: Bool = IsDefined(qs) && qs.GetFact(EdgerunnersFacts.BadlandsExtractionActive()) == 1;
    if this.m_badlandsWave == 0 && !extActive && !this.m_corpoPlazaActive {
      EdgerunnersEncounterJournalAndDebug.ReleaseActiveMissionLock(this);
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
        EdgerunnersEncounterJournalAndDebug.RegisterGasStationDumpsterMappin(this);
      }
      EdgerunnersEncounterJournalAndDebug.EnsureMonitorRunning(this);
    }
    if !this.m_corpoPlazaActive
      && qs.GetFact(EdgerunnersFacts.SmasherAttempted()) == 1
      && qs.GetFact(EdgerunnersFacts.CorpoPlazaResolved()) == 0
      && qs.GetFact(EdgerunnersFacts.SmasherDefeated()) == 0
      && qs.GetFact(EdgerunnersFacts.DavidDead()) == 0
      && qs.GetFact(EdgerunnersFacts.QuestFailed()) == 0 {
      this.m_corpoPlazaNeedsRespawn = true;
    }
    let directReaperAvail: Bool = EdgerunnersEncounterMotelAndEndgame.IsDirectReaperAvailable(this, qs);
    if directReaperAvail && qs.GetFact(EdgerunnersFacts.NocturneDisabled()) == 0 {
      EdgerunnersEncounterMotelAndEndgame.EnsureStormArasakaObjectiveActive(this);
    }
    if directReaperAvail || EdgerunnersEncounterMotelAndEndgame.IsEmbersTrapActive(this, qs) || EdgerunnersEncounterMotelAndEndgame.NeedsMikoshiMonitorActive(this, qs) {
      EdgerunnersEncounterJournalAndDebug.EnsureMonitorRunning(this);
    }
    this.RefreshWorldProgressionWatches();
    EdgerunnersEncounterJournalAndDebug.EnsureMonitorRunning(this);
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
    } else if kiwiUnlocked && honeypot == 0 && kiwiFailed == 0 && davidDead == 0 && smasherAttempted == 0 && !EdgerunnersEncounterJournalAndDebug.IsPlayerInAfterlife(this) {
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
      EdgerunnersEncounterJournalAndDebug.RegisterGasStationDumpsterMappin(this);
    }
    if EdgerunnersConfig.ShowTempImmunoblockerMarker()
      && (gauntletCleared == 1 || kiwiApologySent == 1)
      && qs.GetFact(EdgerunnersFacts.OverridePickedUp()) == 0
      && smasherAttempted == 0
      && !this.m_hasOptionalLootMappin {
      this.m_containerPos = EdgerunnersConfig.BadlandsContainerPosition();
      this.m_hasContainerPos = true;
      EdgerunnersEncounterJournalAndDebug.RegisterOptionalLootMappin(this);
    }

    // Sync pre-Afterlife Arroyo West Maine Cyberpsycho Sighting pin & cleanup on eligibility exit.
    let maineEligible: Bool = EdgerunnersEncounterStage1.IsMainePsychoEligible(this);
    if maineEligible {
      if !this.m_hasMainePsychoMappin {
        EdgerunnersEncounterStage1.RegisterMainePsychoMappin(this);
      }
    } else {
      if this.m_hasMainePsychoMappin {
        EdgerunnersEncounterStage1.UnregisterMainePsychoMappin(this);
      }
      if this.m_mainePsychoSpawned && qs.GetFact(EdgerunnersFacts.MainePsychoDone()) == 0 {
        EdgerunnersEncounterStage1.CleanupMainePsychoEncounter(this);
      }
    }

    // Sync pre-Afterlife Japantown Lucy Fake Cyberpsycho Sighting pin & cleanup on eligibility exit.
    let lucyEligible: Bool = EdgerunnersEncounterStage1.IsLucyApartmentEligible(this);
    if lucyEligible {
      if qs.GetFact(EdgerunnersFacts.LucyPsychoFailed()) == 0 {
        if !this.m_hasLucyApartmentMappin {
          EdgerunnersEncounterStage1.RegisterLucyApartmentMappin(this);
        }
      } else if this.m_hasLucyApartmentMappin {
        EdgerunnersEncounterStage1.UnregisterLucyApartmentMappin(this);
      }
    } else {
      if this.m_hasLucyApartmentMappin {
        EdgerunnersEncounterStage1.UnregisterLucyApartmentMappin(this);
      }
      if this.m_lucyApartmentSpawned && qs.GetFact(EdgerunnersFacts.LucyPsychoFailed()) == 0 && qs.GetFact(EdgerunnersFacts.LucyDead()) == 0 {
        EdgerunnersEncounterStage1.CleanupLucyApartmentEncounter(this);
      }
    }

    // Sync All Foods Rebecca Fake Cyberpsycho Sighting pin & cleanup on eligibility exit.
    let rebeccaEligible: Bool = EdgerunnersEncounterStage1.IsRebeccaAllFoodsEligible(this);
    if rebeccaEligible {
      if qs.GetFact(EdgerunnersFacts.RebeccaPsychoFailed()) == 0 {
        if !this.m_hasRebeccaAllFoodsMappin {
          EdgerunnersEncounterStage1.RegisterRebeccaAllFoodsMappin(this);
        }
      } else if this.m_hasRebeccaAllFoodsMappin {
        EdgerunnersEncounterStage1.UnregisterRebeccaAllFoodsMappin(this);
      }
    } else {
      if this.m_hasRebeccaAllFoodsMappin {
        EdgerunnersEncounterStage1.UnregisterRebeccaAllFoodsMappin(this);
      }
      if this.m_rebeccaAllFoodsSpawned && qs.GetFact(EdgerunnersFacts.RebeccaPsychoFailed()) == 0 {
        EdgerunnersEncounterStage1.CleanupRebeccaAllFoodsEncounter(this);
      }
    }

    // Sync pre-Afterlife Kabuki Construction Site NCPD Scanner pin & cleanup on eligibility exit.
    let csEligible: Bool = EdgerunnersEncounterStage1.IsConstructionSiteEligible(this);
    if csEligible {
      if !this.m_hasConstructionNcpdMappin {
        EdgerunnersEncounterStage1.RegisterConstructionSiteNcpdMappin(this);
      }
    } else {
      if this.m_hasConstructionNcpdMappin {
        EdgerunnersEncounterStage1.UnregisterConstructionSiteNcpdMappin(this);
      }
      if this.m_constructionSiteSpawned && qs.GetFact(EdgerunnersFacts.ConstructionNcpdDone()) == 0 {
        EdgerunnersEncounterStage1.CleanupConstructionSiteEncounter(this);
      }
    }

    // Sync pre-Afterlife Quadra Type-66 Revenge Ambush (replaces Construction Site when Rebecca died).
    let revengeEligible: Bool = EdgerunnersEncounterStage1.IsRevengeAmbushEligible(this);
    let revengeCanContinue: Bool = EdgerunnersEncounterStage1.CanActiveRevengeAmbushContinue(this);
    if !revengeCanContinue && !EdgerunnersEncounterStage1.IsRevengeAmbushAftermathOnly(this) && this.m_revengeState != 0 {
      EdgerunnersEncounterStage1.CleanupRevengeAmbushEncounter(this);
    } else if !revengeEligible && this.m_revengeState == 0 {
      EdgerunnersEncounterStage1.DisarmRevengePreventionSpawnIfOwned(this);
    }

    let directReaperAvail: Bool = EdgerunnersEncounterMotelAndEndgame.IsDirectReaperAvailable(this, qs);
    if directReaperAvail && qs.GetFact(EdgerunnersFacts.NocturneDisabled()) == 0 {
      EdgerunnersEncounterMotelAndEndgame.EnsureStormArasakaObjectiveActive(this);
    }

    if desiredKind == 0 {
      EdgerunnersEncounterJournalAndDebug.UnregisterActWaypointMappin(this);
      let kiwiGasMonitorNeeded: Bool = qs.GetFact(EdgerunnersFacts.KiwiGasStationActive()) == 1
        && qs.GetFact(EdgerunnersFacts.KiwiDead()) == 0
        && ((plazaResolved == 0 && smasherDefeated == 0 && qs.GetFact(EdgerunnersFacts.KiwiSaved()) == 0)
          || (qs.GetFact(EdgerunnersFacts.KiwiSaved()) == 1
            && qs.GetFact(EdgerunnersFacts.KiwiTrackerAccepted()) == 0
            && qs.GetFact(EdgerunnersFacts.KiwiTrackerDeclined()) == 0));
      let room101MonitorNeeded: Bool = gauntletCleared == 1
        && qs.GetFact(EdgerunnersFacts.OverridePickedUp()) == 0
        && smasherAttempted == 0;
      let endgameMonitorNeeded: Bool = directReaperAvail || EdgerunnersEncounterMotelAndEndgame.IsEmbersTrapActive(this, qs);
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
        || EdgerunnersEncounterStage1.IsRevengeAmbushActiveOrDisengaging(this)
        || kiwiGasMonitorNeeded
        || room101MonitorNeeded
        || endgameMonitorNeeded
        || this.m_badlandsNeedsRespawn {
        EdgerunnersEncounterJournalAndDebug.EnsureMonitorRunning(this);
      }
      EdgerunnersEncounterJournalAndDebug.SyncEdgerunnersJournalStage(this);
      EdgerunnersEncounterJournalAndDebug.SyncHudTrackerIfChanged(this);
      return;
    }

    if !this.m_hasActWaypointMappin || this.m_actWaypointKind != desiredKind {
      if desiredKind == 1 {
        EdgerunnersEncounterJournalAndDebug.RegisterActWaypointMappin(this, 1, "Sunset Motel", EdgerunnersConfig.BadlandsSpawnPosition());
      } else if desiredKind == 2 {
        EdgerunnersEncounterJournalAndDebug.RegisterActWaypointMappin(this, 2, "Corpo Plaza", EdgerunnersConfig.CorpoPlazaCenterPosition());
      } else if desiredKind == 4 {
        EdgerunnersEncounterJournalAndDebug.RegisterActWaypointMappin(this, 4, "Afterlife", EdgerunnersConfig.AfterlifeFrontEntrancePosition());
      } else if desiredKind == 5 {
        EdgerunnersEncounterJournalAndDebug.RegisterActWaypointMappin(this, 5, "Pickup some VR headsets", EdgerunnersConfig.WatsonScavAmbushAnchorPosition());
      }
    }
    EdgerunnersEncounterJournalAndDebug.EnsureMonitorRunning(this);
    EdgerunnersEncounterJournalAndDebug.SyncEdgerunnersJournalStage(this);
    EdgerunnersEncounterJournalAndDebug.SyncHudTrackerIfChanged(this);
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
    EdgerunnersEncounterJournalAndDebug.DisableNocturneOp55N1(this, true);
    EdgerunnersEncounterJournalAndDebug.ActivateEdgerunnersJournalQuest(this);
    EdgerunnersEncounterJournalAndDebug.SyncEdgerunnersJournalStage(this);
    EdgerunnersEncounterJournalAndDebug.SyncHudTrackerIfChanged(this);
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
    EdgerunnersEncounterJournalAndDebug.DisableNocturneOp55N1(this, true);
    EdgerunnersEncounterJournalAndDebug.ActivateEdgerunnersJournalQuest(this);
    EdgerunnersEncounterJournalAndDebug.SyncEdgerunnersJournalStage(this);
    EdgerunnersEncounterJournalAndDebug.SyncHudTrackerIfChanged(this);
    if IsDefined(fb) {
      fb.ShowOnscreenMessage("ACT 1 PATH: RIDE WITH MAINE'S CREW FROM DAY 1", 3.5);
    }
  }



  // Adam Smasher's starting HP in Corpo Plaza: 100% baseline, -20% for each surviving David/Lucy/Rebecca
  // (40% all 3 alive, 60% 2 alive, 80% 1 alive, 100% all 3 dead).
  public func ComputeSmasherStartingHealthPercent() -> Float {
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

  public func GetPlayerEffectiveIntelligence() -> Int32 {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(this);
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
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(this);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if !IsDefined(player) || !IsDefined(stateSys) {
      return false;
    }

    let effectiveInt: Int32 = this.GetPlayerEffectiveIntelligence();
    let passedInt: Bool = effectiveInt >= EdgerunnersConfig.KiwiInspectIntRequired();
    stateSys.MarkDavidQuestStarted();
    EdgerunnersEncounterStage1.CleanupConstructionSiteEncounter(this);
    EdgerunnersEncounterStage1.CleanupRevengeAmbushEncounter(this);
    EdgerunnersEncounterApartments.CleanupApartmentRaidEncounter(this);
    this.m_reginaOpeningSmsCooldownTicks = 0;
    EdgerunnersEncounterJournalAndDebug.ClearAfterlifeKiwiPrompt(this);
    EdgerunnersEncounterJournalAndDebug.UnregisterAfterlifeKiwiMappin(this);
    EdgerunnersEncounterJournalAndDebug.DisableNocturneOp55N1(this, true);
    EdgerunnersEncounterJournalAndDebug.ActivateEdgerunnersJournalQuest(this);
    if passedInt {
      stateSys.RecordHoneypotExposed(true);
      EdgerunnersEncounterJournalAndDebug.EnsureMonitorRunning(this);
      if IsDefined(fb) {
        fb.PlayVInspectShardCallout();
      }
      let dsKiwiReply: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
      if IsDefined(dsKiwiReply) {
        if this.m_kiwiInspectReplyDelayID != GetInvalidDelayID() {
          dsKiwiReply.CancelDelay(this.m_kiwiInspectReplyDelayID);
        }
        this.m_kiwiInspectReplyDelayID = dsKiwiReply.DelayCallback(
          EdgerunnersEncounterDelayCallback.Create(this, 6, 1),
          4.0,
          false
        );
      }
    } else {
      stateSys.RecordKiwiBreachFailed();
      EdgerunnersEncounterCorpoAndFaraday.ArmPostTestOneDayDelay(this);
      if IsDefined(fb) {
        fb.ShowWarningBanner("Couldn't crack the ICE — wait for Kiwi's next move", 5.5, SimpleMessageType.Boss, true);
      }
    }
    EdgerunnersEncounterJournalAndDebug.SyncEdgerunnersJournalStage(this);
    EdgerunnersEncounterJournalAndDebug.SyncHudTrackerIfChanged(this);
    EdgerunnersEncounterMotelAndEndgame.DebugLog(this, s"Kiwi BD breach resolved: effectiveInt=\(effectiveInt), passedInt=\(passedInt).");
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
    EdgerunnersEncounterStage1.CleanupConstructionSiteEncounter(this);
    EdgerunnersEncounterStage1.CleanupRevengeAmbushEncounter(this);
    EdgerunnersEncounterStage1.CleanupMainePsychoEncounter(this);
    EdgerunnersEncounterStage1.CleanupLucyApartmentEncounter(this);
    EdgerunnersEncounterStage1.CleanupRebeccaAllFoodsEncounter(this);
    EdgerunnersEncounterApartments.CleanupApartmentRaidEncounter(this);
    this.m_reginaOpeningSmsCooldownTicks = 0;
    EdgerunnersEncounterJournalAndDebug.ClearAfterlifeKiwiPrompt(this);
    EdgerunnersEncounterJournalAndDebug.UnregisterAfterlifeKiwiMappin(this);
    EdgerunnersEncounterJournalAndDebug.DisableNocturneOp55N1(this, true);
    EdgerunnersEncounterJournalAndDebug.ActivateEdgerunnersJournalQuest(this);
    this.CancelSpikedBdKnockout();

    this.m_spikedBdKnockoutActive = true;
    if IsDefined(fb) {
      fb.PlayWave2VoiceLine("Kiwi", n"Edgerunners2076_VO_kiwi_003", "Should've checked the ICE, V. Nothing personal.", "er2076_035", 3.8);
      fb.StartSpikedBdKnockoutEffects();
    }
    if IsDefined(ds) {
      this.m_spikedBdKnockoutDelayID = ds.DelayCallback(
        EdgerunnersEncounterDelayCallback.Create(this, 3, 1),
        3.7,
        false
      );
    } else {
      this.OnSpikedBdKnockoutStep(1);
    }
    EdgerunnersEncounterMotelAndEndgame.DebugLog(this, "Player slotted Kiwi's spiked BD without inspecting -> knockout sequence started.");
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
          EdgerunnersEncounterDelayCallback.Create(this, 3, 2),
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
    EdgerunnersEncounterCorpoAndFaraday.ArmPostTestOneDayDelay(this);
    EdgerunnersEncounterJournalAndDebug.SyncEdgerunnersJournalStage(this);
    EdgerunnersEncounterJournalAndDebug.SyncHudTrackerIfChanged(this);
    EdgerunnersEncounterMotelAndEndgame.DebugLog(this, "Vik's clinic wakeup complete -> armed 3-hour post-test delay.");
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
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(this);
    if !IsDefined(player) {
      return;
    }

    this.ResetTransientEncounterState();
    EdgerunnersEncounterJournalAndDebug.ActivateEdgerunnersJournalQuest(this);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if IsDefined(stateSys) {
      stateSys.ResetBadlandsExtractionForReplay();
    }
    EdgerunnersEncounterJournalAndDebug.SyncEdgerunnersJournalStage(this);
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

  public func SpawnRoom101ImmunoblockerStash() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(this);
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if !IsDefined(player) {
      return;
    }

    // Place the visible prototype immunoblocker drop cleanly on unobstructed Room 102 floor directly inside doorway.
    let basePos: Vector4 = EdgerunnersConfig.BadlandsContainerPosition();
    let probedZ: Float = EdgerunnersEncounterJournalAndDebug.ProbeIndoorGroundZ(this, basePos.X, basePos.Y, 49.82);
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
      EdgerunnersEncounterMotelAndEndgame.DebugLog(this, "Room 102 Immunoblocker drop spawn returned false; rolled back item and will retry on next monitor tick.");
      return;
    }

    this.m_trackedLootItemID = itemID;
    this.m_baselineLootQty = ts.GetItemQuantity(player, this.m_trackedLootItemID);
    this.m_hasTrackedLoot = true;

    // TEMP_IMMUNOBLOCKER_PIN — temporary marker for Room 102 Prototype Immunoblocker stash.
    if EdgerunnersConfig.ShowTempImmunoblockerMarker()
      && (!IsDefined(qs) || qs.GetFact(EdgerunnersFacts.OverridePickedUp()) == 0) {
      EdgerunnersEncounterJournalAndDebug.RegisterOptionalLootMappin(this);
    }
  }

  public func LaunchBadlandsDoubleGauntletNow() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(this);
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if !IsDefined(player) {
      return;
    }
    if EdgerunnersEncounterCorpoAndFaraday.IsCorpoPlazaComplete(this, qs) {
      this.m_badlandsNeedsRespawn = false;
      EdgerunnersEncounterCorpoAndFaraday.SetSunsetMotelSandwichVisible(this, false);
      return;
    }
    if IsDefined(stateSys) {
      stateSys.MarkDavidQuestStarted();
    }

    EdgerunnersEncounterJournalAndDebug.DespawnWaveEnemies(this);
    EdgerunnersEncounterStage1.CleanupConstructionSiteEncounter(this);
    EdgerunnersEncounterStage1.CleanupRevengeAmbushEncounter(this);
    EdgerunnersEncounterStage1.CleanupMainePsychoEncounter(this);
    EdgerunnersEncounterStage1.CleanupLucyApartmentEncounter(this);
    EdgerunnersEncounterStage1.CleanupRebeccaAllFoodsEncounter(this);
    EdgerunnersEncounterApartments.CleanupApartmentRaidEncounter(this);
    this.m_reginaOpeningSmsCooldownTicks = 0;
    EdgerunnersEncounterJournalAndDebug.UnregisterExitMappin(this);
    EdgerunnersEncounterJournalAndDebug.UnregisterOptionalLootMappin(this);

    let vPos: Vector4 = player.GetWorldPosition();
    let vForward: Vector4 = player.GetWorldForward();
    let vRight: Vector4 = player.GetWorldRight();
    let motelAnchor: Vector4 = EdgerunnersConfig.BadlandsSpawnPosition();
    let atSunsetMotel: Bool = Vector4.Distance2D(vPos, motelAnchor) <= 80.0;

    // Room 101 desk anchor (direct interior Z — never outdoor ProbeGroundZ).
    this.m_containerPos = EdgerunnersConfig.BadlandsContainerPosition();
    this.m_hasContainerPos = true;

    let cfgExit: Vector4 = EdgerunnersConfig.BadlandsExitRoadPosition();
    cfgExit.Z = EdgerunnersEncounterJournalAndDebug.ProbeGroundZ(this, cfgExit.X, cfgExit.Y, cfgExit.Z);
    this.m_exitZonePos = cfgExit;
    this.m_hasExitPos = true;

    this.m_kiroshiDetected = false;
    this.m_kiroshiNotified = false;
    this.m_hasTrackedLoot = false;
    this.m_badlandsWave = 1;
    this.m_badlandsNeedsRespawn = false;
    this.m_badlandsLaunchSimTime = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    EdgerunnersEncounterJournalAndDebug.DisableNocturneOp55N1(this, true);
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
      EdgerunnersEncounterJournalAndDebug.RegisterOptionalLootMappin(this);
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
      EdgerunnersEncounterJournalAndDebug.RegisterGasStationDumpsterMappin(this);
      if !alreadyGasActive && !apologyAlreadySent {
        EdgerunnersEncounterMotelAndEndgame.SendNativePhoneSms(this, 
          "contacts/edgerunners_kiwi",
          "contacts/edgerunners_kiwi/kiwi_thread",
          "contacts/edgerunners_kiwi/kiwi_thread/msg_kiwi_gas_sos"
        );
      }
    }
    EdgerunnersEncounterJournalAndDebug.RegisterActWaypointMappin(this, 2, "Corpo Plaza", EdgerunnersConfig.CorpoPlazaCenterPosition());
    if IsDefined(stateSys) {
      stateSys.EnsurePreEncounterCountdownsArmed();
    }
    EdgerunnersEncounterJournalAndDebug.SyncEdgerunnersJournalStage(this);
    EdgerunnersEncounterJournalAndDebug.SyncHudTrackerIfChanged(this);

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
          ? EdgerunnersEncounterJournalAndDebug.MakeGroundPos(this, 1633.0, -779.0, 50.0)
          : EdgerunnersEncounterJournalAndDebug.OffsetGroundPos(this, vPos, vForward, vRight, 2.0, 6.0);
        castSys.SpawnCastMemberAt(EdgerunnersCastRole.Panam, panamPos, enemyCenter, false);

        if qs.GetFact(EdgerunnersFacts.MitchDead()) == 0 {
          let mitchPos: Vector4 = atSunsetMotel
            ? EdgerunnersEncounterJournalAndDebug.MakeGroundPos(this, 1631.0, -772.0, 50.0)
            : EdgerunnersEncounterJournalAndDebug.OffsetGroundPos(this, vPos, vForward, vRight, -2.5, -5.5);
          castSys.SpawnCastMemberAt(EdgerunnersCastRole.Mitch, mitchPos, enemyCenter, false);
        }
      }

      if ozobEligible {
        let ozobPos: Vector4 = EdgerunnersConfig.SunsetMotelOzobPosition();
        ozobPos.Z = EdgerunnersEncounterJournalAndDebug.ProbeGroundZ(this, ozobPos.X, ozobPos.Y, ozobPos.Z);
        castSys.SpawnCastMemberAt(EdgerunnersCastRole.Ozob, ozobPos, vPos, false);
        this.m_motelHangoutSpawned = true;
      }
    }

    // If Ozob is present at Sunset Motel, trigger the massive sandwich drop and delay Wave 1 by 5.0s!
    this.m_motelPanamGreetVoPlayed = false;
    if ozobEligible {
      EdgerunnersEncounterCorpoAndFaraday.SetSunsetMotelSandwichVisible(this, true);
      EdgerunnersEncounterCorpoAndFaraday.TriggerSunsetMotelSandwichFall(this);
      this.m_motelWave1Pending = true;
      let dsMotel: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
      if IsDefined(dsMotel) {
        if motelHangoutActive && IsDefined(qs) && qs.GetFact(EdgerunnersFacts.PanamDead()) == 0 {
          if this.m_motelPanamGreetDelayID != GetInvalidDelayID() {
            dsMotel.CancelDelay(this.m_motelPanamGreetDelayID);
          }
          this.m_motelPanamGreetDelayID = dsMotel.DelayCallback(
            EdgerunnersEncounterDelayCallback.Create(this, 6, 2),
            3.1,
            false
          );
        }
        EdgerunnersEncounterCorpoAndFaraday.CancelSunsetMotelWave1Delay(this);
        this.m_motelWave1DelayID = dsMotel.DelayCallback(
          EdgerunnersEncounterDelayCallback.Create(this, 18),
          EdgerunnersConfig.SunsetMotelWave1DelayAfterSandwichSec(),
          false
        );
      } else {
        this.SpawnBadlandsWave1Now(atSunsetMotel);
      }
      EdgerunnersEncounterJournalAndDebug.EnsureMonitorRunning(this);
      EdgerunnersEncounterMotelAndEndgame.DebugLog(this, "Sunset Motel Ozob hangout active -> sandwich fall queued; Wave 1 delayed 5.0s.");
      return;
    }

    if motelHangoutActive && IsDefined(qs) && qs.GetFact(EdgerunnersFacts.PanamDead()) == 0 && IsDefined(fb) && !this.m_motelPanamGreetVoPlayed {
      this.m_motelPanamGreetVoPlayed = true;
      fb.PlayWave2VoiceLine("Panam", n"Edgerunners2076_VO_panam_001", "Finally made it, V! Grab a drink before Ozob drops the rest of his lunch.", "er2076_051", 3.9);
    }

    EdgerunnersEncounterCorpoAndFaraday.SetSunsetMotelSandwichVisible(this, false);
    this.SpawnBadlandsWave1Now(atSunsetMotel);
    EdgerunnersEncounterJournalAndDebug.EnsureMonitorRunning(this);
    EdgerunnersEncounterMotelAndEndgame.DebugLog(this, "Started Badlands Double-Gauntlet Wave 1 (Arasaka Hit Squad).");
  }

  public func SpawnBadlandsWave1Now(atSunsetMotel: Bool) -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(this);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if !IsDefined(player) {
      return;
    }
    let vPos: Vector4 = player.GetWorldPosition();
    let vForward: Vector4 = player.GetWorldForward();
    let vRight: Vector4 = player.GetWorldRight();
    if atSunsetMotel {
      EdgerunnersEncounterJournalAndDebug.SpawnWaveUnitAtWorldPos(this, t"Character.arasaka_soldier1_ranged3_masamune_mah_rare", EdgerunnersEncounterJournalAndDebug.MakeGroundPos(this, 1643.0, -763.0, 50.0), vPos);
      EdgerunnersEncounterJournalAndDebug.SpawnWaveUnitAtWorldPos(this, t"Character.arasaka_cyborg_franged3_shingen_wa_elite", EdgerunnersEncounterJournalAndDebug.MakeGroundPos(this, 1647.5, -759.0, 50.0), vPos);
      EdgerunnersEncounterJournalAndDebug.SpawnWaveUnitAtWorldPos(this, t"Character.arasaka_netrunner_netrunner2_yukimura_wa_rare", EdgerunnersEncounterJournalAndDebug.MakeGroundPos(this, 1651.5, -755.5, 50.0), vPos);
      EdgerunnersEncounterJournalAndDebug.SpawnWaveUnitAtWorldPos(this, t"Character.arasaka_ninja_fmelee3_mantis_wa_elite", EdgerunnersEncounterJournalAndDebug.MakeGroundPos(this, 1655.0, -761.0, 50.0), vPos);
    } else {
      EdgerunnersEncounterJournalAndDebug.SpawnWaveUnitAtOffset(this, t"Character.arasaka_soldier1_ranged3_masamune_mah_rare", vPos, vForward, vRight, 20.0, -7.0);
      EdgerunnersEncounterJournalAndDebug.SpawnWaveUnitAtOffset(this, t"Character.arasaka_cyborg_franged3_shingen_wa_elite", vPos, vForward, vRight, 24.0, -2.0);
      EdgerunnersEncounterJournalAndDebug.SpawnWaveUnitAtOffset(this, t"Character.arasaka_netrunner_netrunner2_yukimura_wa_rare", vPos, vForward, vRight, 27.0, 3.0);
      EdgerunnersEncounterJournalAndDebug.SpawnWaveUnitAtOffset(this, t"Character.arasaka_ninja_fmelee3_mantis_wa_elite", vPos, vForward, vRight, 18.0, 7.5);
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

  public func SpawnArasakaWave2() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(this);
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
      EdgerunnersEncounterJournalAndDebug.SpawnWaveUnitAtWorldPos(this, t"Character.arasaka_terminator_shotgun3_zhuo_mah_elite", EdgerunnersEncounterJournalAndDebug.MakeGroundPos(this, 1642.0, -764.0, 50.0), vPos);
      EdgerunnersEncounterJournalAndDebug.SpawnWaveUnitAtWorldPos(this, t"Character.arasaka_tank2_gunner2_defender_mb_rare", EdgerunnersEncounterJournalAndDebug.MakeGroundPos(this, 1646.5, -760.5, 50.0), vPos);
      EdgerunnersEncounterJournalAndDebug.SpawnWaveUnitAtWorldPos(this, t"Character.arasaka_sniper_sniper3_nekomata_ma_elite", EdgerunnersEncounterJournalAndDebug.MakeGroundPos(this, 1656.5, -752.0, 50.0), vPos);
      EdgerunnersEncounterJournalAndDebug.SpawnWaveUnitAtWorldPos(this, t"Character.arasaka_ninja_fmelee3_katana_ma_elite", EdgerunnersEncounterJournalAndDebug.MakeGroundPos(this, 1645.0, -755.5, 50.0), vPos);
      EdgerunnersEncounterJournalAndDebug.SpawnWaveUnitAtWorldPos(this, t"Character.arasaka_cyborg_franged3_shingen_ma_elite", EdgerunnersEncounterJournalAndDebug.MakeGroundPos(this, 1651.5, -756.5, 50.0), vPos);
      EdgerunnersEncounterJournalAndDebug.SpawnWaveUnitAtWorldPos(this, t"Character.arasaka_netrunner_netrunner2_yukimura_ma_rare", EdgerunnersEncounterJournalAndDebug.MakeGroundPos(this, 1655.5, -762.0, 50.0), vPos);
    } else {
      EdgerunnersEncounterJournalAndDebug.SpawnWaveUnitAtOffset(this, t"Character.arasaka_terminator_shotgun3_zhuo_mah_elite", vPos, vForward, vRight, 20.0, -9.0);
      EdgerunnersEncounterJournalAndDebug.SpawnWaveUnitAtOffset(this, t"Character.arasaka_tank2_gunner2_defender_mb_rare", vPos, vForward, vRight, 24.0, -5.0);
      EdgerunnersEncounterJournalAndDebug.SpawnWaveUnitAtOffset(this, t"Character.arasaka_sniper_sniper3_nekomata_ma_elite", vPos, vForward, vRight, 29.0, -1.0);
      EdgerunnersEncounterJournalAndDebug.SpawnWaveUnitAtOffset(this, t"Character.arasaka_ninja_fmelee3_katana_ma_elite", vPos, vForward, vRight, 18.0, 3.0);
      EdgerunnersEncounterJournalAndDebug.SpawnWaveUnitAtOffset(this, t"Character.arasaka_cyborg_franged3_shingen_ma_elite", vPos, vForward, vRight, 24.0, 6.5);
      EdgerunnersEncounterJournalAndDebug.SpawnWaveUnitAtOffset(this, t"Character.arasaka_netrunner_netrunner2_yukimura_ma_rare", vPos, vForward, vRight, 28.0, 10.0);
    }

    if IsDefined(fb) {
      fb.ShowWarningBanner("Arasaka reinforcements inbound!", 5.0, SimpleMessageType.Boss, true);
    }
    EdgerunnersEncounterMotelAndEndgame.DebugLog(this, "Started Badlands Raid Wave 2 (6 Arasaka Reinforcements).");
  }

  public func SpawnMaxTacNetWatchWave3() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(this);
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
    let rMelee: TweakDBID = EdgerunnersEncounterJournalAndDebug.ResolveWaveRecord(this, t"Character.Edgerunners2076_MaxTac_Melee", t"Character.maxtac_melee_ma_elite");
    let rSniper: TweakDBID = EdgerunnersEncounterJournalAndDebug.ResolveWaveRecord(this, t"Character.Edgerunners2076_MaxTac_Sniper", t"Character.maxtac_sniper_wa_elite");
    let rGunner: TweakDBID = EdgerunnersEncounterJournalAndDebug.ResolveWaveRecord(this, t"Character.Edgerunners2076_MaxTac_Gunner", t"Character.maxtac_gunner_mb_elite");
    let rRifle: TweakDBID = EdgerunnersEncounterJournalAndDebug.ResolveWaveRecord(this, t"Character.Edgerunners2076_MaxTac_Rifle", t"Character.maxtac_rifle_ma_elite");
    let rNwNetrunner: TweakDBID = EdgerunnersEncounterJournalAndDebug.ResolveWaveRecord(this, t"Character.Edgerunners2076_NetWatch_Netrunner", t"Character.netwatch_agent_netrunner3_omaha_elite");
    let rNwHandgun: TweakDBID = EdgerunnersEncounterJournalAndDebug.ResolveWaveRecord(this, t"Character.Edgerunners2076_NetWatch_Handgun", t"Character.mws_se5_06_netwatch_handgun_ma");
    let rNwRifle: TweakDBID = EdgerunnersEncounterJournalAndDebug.ResolveWaveRecord(this, t"Character.Edgerunners2076_NetWatch_Rifle", t"Character.mws_se5_06_netwatch_rifle_ma");
    let rNwShotgun: TweakDBID = EdgerunnersEncounterJournalAndDebug.ResolveWaveRecord(this, t"Character.Edgerunners2076_NetWatch_Shotgun", t"Character.mws_se5_06_netwatch_shotgun_ma");
    if Vector4.Distance2D(vPos, motelAnchor) <= 80.0 {
      EdgerunnersEncounterJournalAndDebug.SpawnWaveUnitAtWorldPos(this, rMelee, EdgerunnersEncounterJournalAndDebug.MakeGroundPos(this, 1641.5, -764.5, 50.0), vPos);
      EdgerunnersEncounterJournalAndDebug.SpawnWaveUnitAtWorldPos(this, rSniper, EdgerunnersEncounterJournalAndDebug.MakeGroundPos(this, 1658.0, -751.0, 50.0), vPos);
      EdgerunnersEncounterJournalAndDebug.SpawnWaveUnitAtWorldPos(this, rGunner, EdgerunnersEncounterJournalAndDebug.MakeGroundPos(this, 1646.5, -761.0, 50.0), vPos);
      EdgerunnersEncounterJournalAndDebug.SpawnWaveUnitAtWorldPos(this, rRifle, EdgerunnersEncounterJournalAndDebug.MakeGroundPos(this, 1652.0, -764.0, 50.0), vPos);
      EdgerunnersEncounterJournalAndDebug.SpawnWaveUnitAtWorldPos(this, rNwNetrunner, EdgerunnersEncounterJournalAndDebug.MakeGroundPos(this, 1645.0, -755.5, 50.0), vPos);
      EdgerunnersEncounterJournalAndDebug.SpawnWaveUnitAtWorldPos(this, rNwHandgun, EdgerunnersEncounterJournalAndDebug.MakeGroundPos(this, 1650.0, -757.5, 50.0), vPos);
      EdgerunnersEncounterJournalAndDebug.SpawnWaveUnitAtWorldPos(this, rNwRifle, EdgerunnersEncounterJournalAndDebug.MakeGroundPos(this, 1654.5, -754.5, 50.0), vPos);
      EdgerunnersEncounterJournalAndDebug.SpawnWaveUnitAtWorldPos(this, rNwShotgun, EdgerunnersEncounterJournalAndDebug.MakeGroundPos(this, 1657.0, -760.5, 50.0), vPos);
    } else {
      EdgerunnersEncounterJournalAndDebug.SpawnWaveUnitAtOffset(this, rMelee, vPos, vForward, vRight, 19.0, -10.5);
      EdgerunnersEncounterJournalAndDebug.SpawnWaveUnitAtOffset(this, rSniper, vPos, vForward, vRight, 29.0, -7.5);
      EdgerunnersEncounterJournalAndDebug.SpawnWaveUnitAtOffset(this, rGunner, vPos, vForward, vRight, 22.0, -3.5);
      EdgerunnersEncounterJournalAndDebug.SpawnWaveUnitAtOffset(this, rRifle, vPos, vForward, vRight, 25.0, 0.5);
      EdgerunnersEncounterJournalAndDebug.SpawnWaveUnitAtOffset(this, rNwNetrunner, vPos, vForward, vRight, 28.0, 4.5);
      EdgerunnersEncounterJournalAndDebug.SpawnWaveUnitAtOffset(this, rNwHandgun, vPos, vForward, vRight, 21.0, 7.5);
      EdgerunnersEncounterJournalAndDebug.SpawnWaveUnitAtOffset(this, rNwRifle, vPos, vForward, vRight, 26.0, 11.0);
      EdgerunnersEncounterJournalAndDebug.SpawnWaveUnitAtOffset(this, rNwShotgun, vPos, vForward, vRight, 18.0, 14.0);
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
    EdgerunnersEncounterMotelAndEndgame.DebugLog(this, "Started Badlands Raid Wave 3 (4 MaxTac + 4 NetWatch).");
  }


  public func LootUnmarkedCache() -> Bool {
    let gi: GameInstance = this.GetGameInstance();
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if !IsDefined(stateSys) {
      return false;
    }
    EdgerunnersEncounterJournalAndDebug.UnregisterOptionalLootMappin(this);
    stateSys.NotifyOverrideLooted();
    EdgerunnersEncounterJournalAndDebug.SyncEdgerunnersJournalStage(this);
    if IsDefined(fb) {
      fb.ShowOnscreenMessage("LOOTED: PROTOTYPE IMMUNOBLOCKER & APEX COUNTER-ICE", 4.0);
    }
    return true;
  }

  // ---------------------------------------------------------------------------
  // 3. Real 5.0 km Badlands Ghost-Ping World Mappin
  // ---------------------------------------------------------------------------

  public func ActivateGhostPingMappin() -> Void {
    EdgerunnersEncounterJournalAndDebug.UnregisterGhostPingMappin(this);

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
    EdgerunnersEncounterMotelAndEndgame.DebugLog(this, "Registered infinite-range 5.0 km Badlands ghost-ping quest mappin.");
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
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(this);
    if !IsDefined(player) {
      return;
    }

    this.ResetTransientEncounterState();
    EdgerunnersEncounterJournalAndDebug.ActivateEdgerunnersJournalQuest(this);
    EdgerunnersEncounterJournalAndDebug.SyncEdgerunnersJournalStage(this);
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

  public func LaunchCorpoPlazaEncounterNow() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(this);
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
    EdgerunnersEncounterJournalAndDebug.DisableNocturneOp55N1(this, true);
    EdgerunnersEncounterJournalAndDebug.ApplyActiveMissionLock(this);
    EdgerunnersEncounterJournalAndDebug.SyncHudTrackerIfChanged(this);

    let smasherPos: Vector4 = EdgerunnersEncounterJournalAndDebug.OffsetGroundPos(this, vPos, vForward, vRight, 20.0, 0.0);
    let davidPos: Vector4 = EdgerunnersEncounterJournalAndDebug.OffsetGroundPos(this, vPos, vForward, vRight, 11.0, -3.5);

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
      let rebeccaPos: Vector4 = EdgerunnersEncounterJournalAndDebug.OffsetGroundPos(this, vPos, vForward, vRight, 9.5, -7.5);
      castSys.SpawnCastMemberAt(EdgerunnersCastRole.Rebecca, rebeccaPos, smasherPos, false);
    }
    let smasherAlreadyDead: Bool = IsDefined(qs)
      && (qs.GetFact(EdgerunnersFacts.SmasherDefeated()) == 1 || qs.GetFact(n"q116_smasher_defeated") >= 1);
    EdgerunnersEncounterCorpoAndFaraday.CleanupCorpoPlazaNinjas(this);
    this.m_corpoPlazaUsesNinjas = smasherAlreadyDead;
    this.m_davidCybskelStruggleStage = smasherAlreadyDead ? 0 : 1;
    this.m_davidCybskelNextStageTime = 0.0;
    this.m_davidCybskelLastHpPct = davidStartPct;

    if smasherAlreadyDead {
      EdgerunnersEncounterCorpoAndFaraday.SpawnCorpoPlazaEliteNinjas(this, vPos, vForward, vRight, davidPos);
    } else {
      castSys.SetNextSmasherHealthPercent(smasherPct);
      castSys.SpawnCastMemberAt(EdgerunnersCastRole.Smasher, smasherPos, davidPos, true);
    }
    stateSys.RecordSmasherAttempted();

    // Park Falco + 4-seat Getaway SUV curbside facing the Corpo Plaza exit road.
    EdgerunnersEncounterCorpoAndFaraday.SpawnCorpoPlazaGetawaySuv(this);
    // Spawn wounded Faraday + Trauma Team AV extraction on the Arasaka-side plaza.
    EdgerunnersEncounterCorpoAndFaraday.StartCorpoPlazaFaradayEvac(this);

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
    EdgerunnersEncounterJournalAndDebug.EnsureMonitorRunning(this);
    EdgerunnersEncounterMotelAndEndgame.DebugLog(this, s"Started Corpo Plaza encounter (usesNinjas=\(smasherAlreadyDead), smasherHP=\(pctInt)%, davidHP=\(RoundF(davidStartPct))%).");
  }

  public func RestoreCorpoPlazaCrowdDensityIfNeeded() -> Void {
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(this.GetGameInstance());
    if IsDefined(stateSys) {
      stateSys.RestoreCorpoPlazaCrowdDensity();
    }
  }

  public func IsProtectedCorpoPlazaActor(npc: ref<NPCPuppet>, castSys: ref<EdgerunnersCastSystem>) -> Bool {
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
    if EdgerunnersEncounterCorpoAndFaraday.IsTrackedFaradayEntity(this, id) {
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

  public func IsProtectedCorpoPlazaVehicle(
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
    if IsDefined(veh as AVObject) || EdgerunnersEncounterCorpoAndFaraday.IsTrackedTraumaAvObject(this, veh) {
      return true;
    }
    let vehID: EntityID = veh.GetEntityID();
    if IsDefined(this.m_attachedTraumaAv) && Equals(this.m_attachedTraumaAv.GetEntityID(), vehID) {
      return true;
    }
    if EdgerunnersEncounterCorpoAndFaraday.IsTrackedGetawaySuv(this, vehID) || EdgerunnersEncounterMotelAndEndgame.IsTrackedReunionSuv(this, vehID) {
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

  public func TickCorpoPlazaTrafficSweep(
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

  public func SweepCorpoPlazaTrafficAndCrowds(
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

  public func GetCorpoPlazaTrafficDebugState() -> String {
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

  public func DisableCybskelThrusterComponent(david: ref<NPCPuppet>, compName: CName) -> Void {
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

  public func TickCorpoPlazaDavidCybskelStruggle(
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
      EdgerunnersEncounterMotelAndEndgame.DebugLog(this, "Corpo Plaza Cyberskeleton: Smasher destroyed cybskel_thruster_ul (1/4).");
    } else if this.m_davidCybskelStruggleStage == 2 {
      this.DisableCybskelThrusterComponent(david, n"cybskel_thruster_ur");
      this.m_davidCybskelStruggleStage = 3;
      this.m_davidCybskelNextStageTime = now + 4.0;
      if IsDefined(fb) {
        fb.PlayWave2VoiceLine("David", n"Edgerunners2076_VO_david_003", "Gah—! Dorsal anti-grav thrusters are blown!", "er2076_027", 4.2);
      }
      EdgerunnersEncounterMotelAndEndgame.DebugLog(this, "Corpo Plaza Cyberskeleton: Smasher destroyed cybskel_thruster_ur (2/4).");
    } else if this.m_davidCybskelStruggleStage == 3 {
      this.DisableCybskelThrusterComponent(david, n"cybskel_thruster_ll");
      this.m_davidCybskelStruggleStage = 4;
      this.m_davidCybskelNextStageTime = now + 4.2;
      if IsDefined(fb) {
        fb.PlayWave2VoiceLine("David", n"Edgerunners2076_VO_david_004", "Lower stabilizers failing—can't hold altitude!", "er2076_028", 4.0);
      }
      EdgerunnersEncounterMotelAndEndgame.DebugLog(this, "Corpo Plaza Cyberskeleton: Smasher destroyed cybskel_thruster_ll (3/4).");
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
      EdgerunnersEncounterMotelAndEndgame.DebugLog(this, "Corpo Plaza Cyberskeleton: Smasher destroyed cybskel_thruster_lr (4/4) & grounded David.");
    }
  }

  public func RecoverDavidFromCybskelStruggle(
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
  public func IsPlayerInBadlands() -> Bool {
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

  public func IsPlayerNearCorpoPlaza() -> Bool {
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(this);
    if !IsDefined(player) {
      return false;
    }
    return Vector4.Distance2D(player.GetWorldPosition(), EdgerunnersConfig.CorpoPlazaCenterPosition()) <= 65.0;
  }

  public func GetPendingLaunchName() -> String {
    if Equals(this.m_pendingLaunchKind, EdgerunnersPendingLaunchKind.BadlandsGauntlet) { return "Badlands"; }
    if Equals(this.m_pendingLaunchKind, EdgerunnersPendingLaunchKind.CorpoPlaza) { return "Corpo Plaza"; }
    return "";
  }

  public func QueuePendingLaunch(kind: EdgerunnersPendingLaunchKind) -> Void {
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

  public func SchedulePendingLaunchPoll(delaySeconds: Float) -> Void {
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
    if !IsDefined(ds) {
      return;
    }
    this.m_pendingLaunchDelayID = ds.DelayCallback(
      EdgerunnersEncounterDelayCallback.Create(this, 2),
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
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(this);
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
      EdgerunnersEncounterMotelAndEndgame.DebugLog(this, "Pending launch terrain poll reached cap; launching safely.");
      this.ExecutePendingLaunchNow();
      return;
    }

    this.SchedulePendingLaunchPoll(0.25);
  }

  public func ExecutePendingLaunchNow() -> Void {
    let kind: EdgerunnersPendingLaunchKind = this.m_pendingLaunchKind;
    this.CancelPendingLaunch();

    if Equals(kind, EdgerunnersPendingLaunchKind.BadlandsGauntlet) {
      this.LaunchBadlandsDoubleGauntletNow();
    } else if Equals(kind, EdgerunnersPendingLaunchKind.CorpoPlaza) {
      this.LaunchCorpoPlazaEncounterNow();
    }
  }

  public static func BuildGroundQueryFilter() -> QueryFilter {
    let filter: QueryFilter;
    QueryFilter.AddGroup(filter, n"Static");
    QueryFilter.AddGroup(filter, n"Terrain");
    QueryFilter.AddGroup(filter, n"PlayerBlocker");
    QueryFilter.AddGroup(filter, n"Collider");
    return filter;
  }

  public static func RaycastGround(sqs: ref<SpatialQueriesSystem>, top: Vector4, bottom: Vector4, out trace: TraceResult) -> Bool {
    let filter: QueryFilter = EdgerunnersEncounterSystem.BuildGroundQueryFilter();
    if sqs.SyncRaycastByQueryFilter(top, bottom, filter, trace, false, false) && TraceResult.IsValid(trace) {
      return true;
    }
    return sqs.SyncRaycastByCollisionPreset(top, bottom, n"World Static", trace, false, false) && TraceResult.IsValid(trace);
  }

  public func IsStaticTerrainStreamedAtPlayer(player: ref<GameObject>) -> Bool {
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

  public func HasStaticTerrainHitAt(x: Float, y: Float, topZ: Float, botZ: Float) -> Bool {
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
  public func IsStaticTerrainStreamedAtAnchor(player: ref<GameObject>, anchorPos: Vector4) -> Bool {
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
  public func AdvanceOutdoorStreamSettleTicks(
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
  public func ResetTransientEncounterState() -> Void {
    EdgerunnersEncounterJournalAndDebug.ClearAfterlifeKiwiPrompt(this);
    EdgerunnersEncounterJournalAndDebug.ClearGasStationKiwiPrompt(this);
    EdgerunnersEncounterMotelAndEndgame.ClearOzobHangoutPrompt(this);
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(this, 0);
    this.CancelSpikedBdKnockout();
    this.CancelKiwiSosSmsTimer();
    EdgerunnersEncounterMotelAndEndgame.CancelFaradaySmsTimers(this);
    EdgerunnersEncounterMotelAndEndgame.ResetEndgameTrapState(this);
    this.CancelPendingLaunch();
    EdgerunnersEncounterJournalAndDebug.RemoveLimiterOverrideBuffs(this);
    EdgerunnersEncounterJournalAndDebug.ReleaseActiveMissionLock(this);
    EdgerunnersEncounterJournalAndDebug.DespawnWaveEnemies(this);
    EdgerunnersEncounterStage1.CleanupConstructionSiteEncounter(this);
    EdgerunnersEncounterStage1.CleanupRevengeAmbushEncounter(this);
    EdgerunnersEncounterStage1.CleanupMainePsychoEncounter(this);
    EdgerunnersEncounterStage1.CleanupLucyApartmentEncounter(this);
    EdgerunnersEncounterStage1.CleanupRebeccaAllFoodsEncounter(this);
    EdgerunnersEncounterApartments.CleanupApartmentRaidEncounter(this);
    EdgerunnersEncounterMotelAndEndgame.CleanupMikoshiGuardsEncounter(this);
    this.m_mikoshiDoorReentryLocked = false;
    EdgerunnersEncounterCorpoAndFaraday.CleanupWatsonScavAmbush(this);
    EdgerunnersEncounterCorpoAndFaraday.CleanupCorpoPlazaNinjas(this);
    EdgerunnersEncounterCorpoAndFaraday.CleanupCorpoPlazaGetawaySuv(this);
    EdgerunnersEncounterCorpoAndFaraday.CleanupFaradayEvacEncounter(this);
    EdgerunnersEncounterMotelAndEndgame.CleanupSunsetMotelReunion(this);
    EdgerunnersEncounterCorpoAndFaraday.CancelPostTestKiwiDelay(this);
    EdgerunnersEncounterCorpoAndFaraday.CancelSunsetMotelWave1Delay(this);
    this.m_motelHangoutSpawned = false;
    this.m_motelSandwichDropped = false;
    this.m_motelWave1Pending = false;
    EdgerunnersEncounterMotelAndEndgame.StopMikoshiMusicIfPlaying(this, this.GetGameInstance());
    this.m_reginaOpeningSmsCooldownTicks = 0;
    EdgerunnersEncounterJournalAndDebug.UnregisterExitMappin(this);
    EdgerunnersEncounterJournalAndDebug.UnregisterOptionalLootMappin(this);
    EdgerunnersEncounterJournalAndDebug.UnregisterAfterlifeKiwiMappin(this);
    EdgerunnersEncounterJournalAndDebug.UnregisterGasStationKiwiMappin(this);
    EdgerunnersEncounterJournalAndDebug.UnregisterActWaypointMappin(this);
    EdgerunnersEncounterMotelAndEndgame.UnregisterOzobHangoutMappin(this);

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
    EdgerunnersEncounterJournalAndDebug.ClearAfterlifeKiwiPrompt(this);
    EdgerunnersEncounterJournalAndDebug.ClearGasStationKiwiPrompt(this);
    EdgerunnersEncounterMotelAndEndgame.ClearOzobHangoutPrompt(this);
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(this, 0);
    this.CancelSpikedBdKnockout();
    this.CancelKiwiSosSmsTimer();
    EdgerunnersEncounterMotelAndEndgame.CancelFaradaySmsTimers(this);
    EdgerunnersEncounterMotelAndEndgame.ResetEndgameTrapState(this);
    this.CancelPendingLaunch();
    EdgerunnersEncounterJournalAndDebug.CancelMonitorTimer(this);
    EdgerunnersEncounterJournalAndDebug.RemoveLimiterOverrideBuffs(this);
    EdgerunnersEncounterJournalAndDebug.ReleaseActiveMissionLock(this);
    EdgerunnersEncounterJournalAndDebug.DespawnWaveEnemies(this);
    EdgerunnersEncounterStage1.CleanupConstructionSiteEncounter(this);
    EdgerunnersEncounterStage1.CleanupRevengeAmbushEncounter(this);
    EdgerunnersEncounterStage1.CleanupMainePsychoEncounter(this);
    EdgerunnersEncounterStage1.CleanupLucyApartmentEncounter(this);
    EdgerunnersEncounterStage1.CleanupRebeccaAllFoodsEncounter(this);
    EdgerunnersEncounterApartments.CleanupApartmentRaidEncounter(this);
    EdgerunnersEncounterMotelAndEndgame.CleanupMikoshiGuardsEncounter(this);
    this.m_mikoshiDoorReentryLocked = false;
    EdgerunnersEncounterCorpoAndFaraday.CleanupWatsonScavAmbush(this);
    EdgerunnersEncounterCorpoAndFaraday.CleanupCorpoPlazaNinjas(this);
    EdgerunnersEncounterCorpoAndFaraday.CleanupCorpoPlazaGetawaySuv(this);
    EdgerunnersEncounterCorpoAndFaraday.CleanupFaradayEvacEncounter(this);
    EdgerunnersEncounterMotelAndEndgame.CleanupSunsetMotelReunion(this);
    EdgerunnersEncounterCorpoAndFaraday.CancelPostTestKiwiDelay(this);
    EdgerunnersEncounterCorpoAndFaraday.CancelSunsetMotelWave1Delay(this);
    this.m_motelHangoutSpawned = false;
    this.m_motelSandwichDropped = false;
    this.m_motelWave1Pending = false;
    EdgerunnersEncounterMotelAndEndgame.StopMikoshiMusicIfPlaying(this, this.GetGameInstance());
    this.m_reginaOpeningSmsCooldownTicks = 0;
    EdgerunnersEncounterJournalAndDebug.UnregisterExitMappin(this);
    EdgerunnersEncounterJournalAndDebug.UnregisterOptionalLootMappin(this);
    EdgerunnersEncounterJournalAndDebug.UnregisterAfterlifeKiwiMappin(this);
    EdgerunnersEncounterJournalAndDebug.UnregisterGasStationKiwiMappin(this);
    EdgerunnersEncounterJournalAndDebug.UnregisterActWaypointMappin(this);
    EdgerunnersEncounterJournalAndDebug.UnregisterGhostPingMappin(this);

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
    this.m_safeZoneBypassCached = false;
    this.m_safeZoneBypassCacheValid = false;
    EdgerunnersEncounterMotelAndEndgame.DebugLog(this, "Cleaned up all active Phase 3 encounters, waves, cast, and pins.");
  }

  // ---------------------------------------------------------------------------
  // 6. PreventionSpawnSystem Enemy-Wave Delegation
  // ---------------------------------------------------------------------------

  public func TryHandleWaveSpawnFinished(requestResult: SpawnRequestResult) -> Bool {
    let idx: Int32 = EdgerunnersEncounterMotelAndEndgame.FindPendingWaveIndex(this, requestResult.requestID);
    if idx < 0 {
      if EdgerunnersEncounterStage1.TryHandleConstructionCorpseSpawnFinished(this, requestResult) {
        return true;
      }
      if EdgerunnersEncounterStage1.TryHandleMaineCorpseSpawnFinished(this, requestResult) {
        return true;
      }
      if EdgerunnersEncounterStage1.TryHandleMaineMaxTacSpawnFinished(this, requestResult) {
        return true;
      }
      if EdgerunnersEncounterStage1.TryHandleAllFoodsCorpseSpawnFinished(this, requestResult) {
        return true;
      }
      if EdgerunnersEncounterStage1.TryHandleAllFoodsMaelstromSpawnFinished(this, requestResult) {
        return true;
      }
      if EdgerunnersEncounterStage1.TryHandleLucyCorpseSpawnFinished(this, requestResult) {
        return true;
      }
      if EdgerunnersEncounterStage1.TryHandleLucyNetWatchSpawnFinished(this, requestResult) {
        return true;
      }
      if EdgerunnersEncounterMotelAndEndgame.TryHandleMikoshiGuardSpawnFinished(this, requestResult) {
        return true;
      }
      if EdgerunnersEncounterCorpoAndFaraday.TryHandleCorpoPlazaNinjaSpawnFinished(this, requestResult) {
        return true;
      }
      if EdgerunnersEncounterCorpoAndFaraday.TryHandleScavAmbushSpawnFinished(this, requestResult) {
        return true;
      }
      if EdgerunnersEncounterApartments.TryHandleH10BoxingBotSpawnFinished(this, requestResult) {
        return true;
      }
      return EdgerunnersEncounterApartments.TryHandleAptRaidSpawnFinished(this, requestResult);
    }
    let pending: ref<EdgerunnersPendingWaveSpawn> = this.m_pendingWaveRequests[idx];
    ArrayErase(this.m_pendingWaveRequests, idx);

    if !requestResult.success {
      return true;
    }

    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(this);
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

  public func HasWaveEnemyEntity(entityID: EntityID) -> Bool {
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


  public func HasMaineMaxTacEntity(entityID: EntityID) -> Bool {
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

  public func HasLucyApartmentNetWatchEntity(entityID: EntityID) -> Bool {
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

  public func HasAptMaxTacEntity(entityID: EntityID) -> Bool {
    let i: Int32 = 0;
    while i < ArraySize(this.m_aptRaidMaxTac) {
      if IsDefined(this.m_aptRaidMaxTac[i]) && Equals(this.m_aptRaidMaxTac[i].entityID, entityID) {
        return true;
      }
      i += 1;
    }
    return false;
  }


  public func HasMikoshiGuardEntity(entityID: EntityID) -> Bool {
    let i: Int32 = 0;
    while i < ArraySize(this.m_mikoshiGuards) {
      if IsDefined(this.m_mikoshiGuards[i]) && Equals(this.m_mikoshiGuards[i].entityID, entityID) {
        return true;
      }
      i += 1;
    }
    return false;
  }

  // Consolidated single-lookup check for ScriptedPuppet.IsPrevention() with O(1) empty-array guards.
  public func IsAnyNonPreventionTrackedEntity(entID: EntityID) -> Bool {
    if !EntityID.IsDefined(entID) {
      return false;
    }
    if (ArraySize(this.m_waveEnemies) > 0 || ArraySize(this.m_corpoPlazaNinjas) > 0 || ArraySize(this.m_scavAmbushEnemies) > 0)
      && this.HasWaveEnemyEntity(entID) {
      return true;
    }
    if ArraySize(this.m_maineMaxTac) > 0 && this.HasMaineMaxTacEntity(entID) {
      return true;
    }
    if ArraySize(this.m_lucyNetWatch) > 0 && this.HasLucyApartmentNetWatchEntity(entID) {
      return true;
    }
    if ArraySize(this.m_aptRaidMaxTac) > 0 && this.HasAptMaxTacEntity(entID) {
      return true;
    }
    if EntityID.IsDefined(this.m_h10BoxingBotID) && Equals(this.m_h10BoxingBotID, entID) {
      return true;
    }
    if ArraySize(this.m_mikoshiGuards) > 0 && this.HasMikoshiGuardEntity(entID) {
      return true;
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
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(this);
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
          && !EdgerunnersEncounterCorpoAndFaraday.IsPuppetMountedInGetawaySuv(this, gi, cand)
          && !EdgerunnersEncounterCorpoAndFaraday.IsPuppetReservedInGetawaySuv(this, cand) {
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
    if EdgerunnersEncounterApartments.TryHandleH10BoxingBotDespawn(this, entityID) {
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
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(this);
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let mortSys: ref<EdgerunnersMortalitySystem> = EdgerunnersMortalitySystem.GetInstance(gi);
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);

    if !IsDefined(player) || !IsDefined(qs) || !IsDefined(stateSys) {
      return;
    }

    let vPos: Vector4 = player.GetWorldPosition();
    let tickIdx: Int32 = this.m_monitorTickCount;
    this.m_monitorTickCount += 1;
    // Always keep monitor alive while V is in-world so V's apartment & vendor shop safe-zone bypass tick unconditionally.
    let keepRunning: Bool = true;
    EdgerunnersEncounterMotelAndEndgame.TickOzobRomance(this, gi, player, vPos, qs, castSys, fb);
    EdgerunnersEncounterMotelAndEndgame.TickStevePostQ204(this, gi, vPos, qs, castSys);
    EdgerunnersEncounterApartments.TickApartmentSystem(this, gi, player, vPos, fb);
    EdgerunnersEncounterApartments.TickVendorShopSafeZoneBypass(this, gi, player, vPos, tickIdx);
    EdgerunnersEncounterApartments.RefreshSafeZoneBypassCache(this, gi, player);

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
      && !EdgerunnersEncounterJournalAndDebug.IsPlayerInAfterlife(this) {
      qs.SetFact(EdgerunnersFacts.Q203LeftAfterlife(), 1);
      FTLog("[Edgerunners2076:Encounter] OnEncounterMonitorTick: V exited Afterlife after q203 opt-out; set edgerunners_q203_left_afterlife = 1.");
    }

    // A. Optional Badlands 3-wave raid (W1: 4 Arasaka -> W2: 6 Arasaka -> W3: 4 MaxTac + 4 NetWatch) — NOT required
    if this.m_badlandsWave >= 1 && this.m_badlandsWave <= 3 {
      keepRunning = true;
      if Vector4.Distance2D(vPos, EdgerunnersConfig.BadlandsSpawnPosition()) > 120.0 {
        EdgerunnersEncounterJournalAndDebug.DespawnWaveEnemies(this);
        if IsDefined(mortSys) {
          mortSys.CancelAllBleedoutTimers();
        }
        if IsDefined(castSys) {
          castSys.DespawnCastRole(EdgerunnersCastRole.Panam);
          castSys.DespawnCastRole(EdgerunnersCastRole.Mitch);
        }
        EdgerunnersEncounterJournalAndDebug.ReleaseActiveMissionLock(this);
        this.m_badlandsWave = 0;
        this.m_badlandsNeedsRespawn = !EdgerunnersEncounterCorpoAndFaraday.IsCorpoPlazaComplete(this, qs);
      } else {
        let aliveCount: Int32 = EdgerunnersEncounterJournalAndDebug.CountAliveWaveEnemies(this);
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
        let scannerOn: Bool = EdgerunnersEncounterJournalAndDebug.IsKiroshiScannerActive(this, player);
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
      EdgerunnersEncounterJournalAndDebug.UnregisterOptionalLootMappin(this);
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
      EdgerunnersEncounterJournalAndDebug.UnregisterExitMappin(this);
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
          let healDavidPos: Vector4 = EdgerunnersEncounterJournalAndDebug.MakeGroundPos(this, healCenter.X - 4.0, healCenter.Y + 4.0, healCenter.Z);
          let healSmasherPos: Vector4 = EdgerunnersEncounterJournalAndDebug.MakeGroundPos(this, healCenter.X + 6.0, healCenter.Y - 6.0, healCenter.Z);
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
        EdgerunnersEncounterJournalAndDebug.ApplyLimiterOverrideBuffs(this, player, liveDavid);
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
          && EdgerunnersEncounterCorpoAndFaraday.CountAliveCorpoPlazaNinjas(this) == 0 {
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
        EdgerunnersEncounterJournalAndDebug.RemoveLimiterOverrideBuffs(this);
        EdgerunnersEncounterJournalAndDebug.ReleaseActiveMissionLock(this);
        this.m_corpoPlazaActive = false;
        this.m_smasherSeenInPlaza = false;
        this.m_corpoPlazaNeedsRespawn = false;
        this.m_corpoPlazaUsesNinjas = false;
        this.m_davidCybskelStruggleStage = 0;
        this.m_davidCybskelNextStageTime = 0.0;
        this.RestoreCorpoPlazaCrowdDensityIfNeeded();
        EdgerunnersEncounterCorpoAndFaraday.CleanupCorpoPlazaNinjas(this);
        stateSys.RecordSmasherDefeated();
        EdgerunnersEncounterJournalAndDebug.SyncEdgerunnersJournalStage(this);
        if this.m_getawaySuvState == 5 {
          EdgerunnersEncounterCorpoAndFaraday.OnGetawaySuvDestroyed(this);
        } else if this.m_getawaySuvState == 2 || this.m_getawaySuvState == 3 {
          let driverWin: ref<NPCPuppet> = EdgerunnersEncounterCorpoAndFaraday.ResolveLiveGetawayDriver(this, castSys);
          if !EdgerunnersEncounterCorpoAndFaraday.HasAnyLivingEdgerunnersCrew(this, qs, castSys) {
            qs.SetFact(EdgerunnersFacts.CrewArrivedMotel(), 1);
            EdgerunnersEncounterCorpoAndFaraday.CleanupCorpoPlazaGetawaySuv(this);
          } else if EdgerunnersEncounterCorpoAndFaraday.AreAllLivingCrewMountedInSuv(this, castSys)
            && IsDefined(driverWin)
            && IsDefined(this.m_getawaySuv)
            && !this.m_getawaySuv.IsDestroyed() {
            EdgerunnersEncounterCorpoAndFaraday.DispatchGetawaySuvDriveOff(this, EngineTime.ToFloat(GameInstance.GetSimTime(gi)));
          } else {
            EdgerunnersEncounterCorpoAndFaraday.BeginCorpoPlazaGetawayBoarding(this);
          }
        } else if this.m_getawaySuvState == 0 && !EdgerunnersEncounterCorpoAndFaraday.HasAnyLivingEdgerunnersCrew(this, qs, castSys) {
          qs.SetFact(EdgerunnersFacts.CrewArrivedMotel(), 1);
        }
      } else if davidDeadNow {
        this.m_davidCybskelStruggleStage = 0;
        this.m_davidCybskelNextStageTime = 0.0;
        if qs.GetFact(EdgerunnersFacts.DavidDead()) == 0 {
          stateSys.RecordDavidDeath();
        }
        castSys.DespawnCastRole(EdgerunnersCastRole.Smasher);
        EdgerunnersEncounterCorpoAndFaraday.CleanupCorpoPlazaNinjas(this);
        EdgerunnersEncounterJournalAndDebug.RemoveLimiterOverrideBuffs(this);
        EdgerunnersEncounterJournalAndDebug.ReleaseActiveMissionLock(this);
        this.m_corpoPlazaActive = false;
        this.m_smasherSeenInPlaza = false;
        this.m_corpoPlazaNeedsRespawn = false;
        this.m_corpoPlazaUsesNinjas = false;
        this.RestoreCorpoPlazaCrowdDensityIfNeeded();
        stateSys.RecordCorpoPlazaResolved();
        EdgerunnersEncounterJournalAndDebug.SyncEdgerunnersJournalStage(this);
        if this.m_getawaySuvState == 5 {
          EdgerunnersEncounterCorpoAndFaraday.OnGetawaySuvDestroyed(this);
        } else if !EdgerunnersEncounterCorpoAndFaraday.HasAnyLivingEdgerunnersCrew(this, qs, castSys) {
          qs.SetFact(EdgerunnersFacts.CrewArrivedMotel(), 1);
          EdgerunnersEncounterCorpoAndFaraday.CleanupCorpoPlazaGetawaySuv(this);
        } else if IsDefined(this.m_getawaySuv) && !this.m_getawaySuv.IsDestroyed() {
          let driverFail: ref<NPCPuppet> = EdgerunnersEncounterCorpoAndFaraday.ResolveLiveGetawayDriver(this, castSys);
          if IsDefined(driverFail) && EdgerunnersEncounterCorpoAndFaraday.AreAllLivingCrewMountedInSuv(this, castSys) {
            EdgerunnersEncounterCorpoAndFaraday.DispatchGetawaySuvDriveOff(this, EngineTime.ToFloat(GameInstance.GetSimTime(gi)));
          } else {
            EdgerunnersEncounterCorpoAndFaraday.BeginCorpoPlazaGetawayBoarding(this);
          }
        } else if this.m_getawaySuvState != 1 {
          EdgerunnersEncounterCorpoAndFaraday.BeginPostFightFallbackExtraction(this, qs, castSys);
        }
      } else if this.m_smasherSeenInPlaza && Vector4.Distance(vPos, this.m_corpoPlazaCenter) > 120.0 {
        EdgerunnersEncounterJournalAndDebug.RemoveLimiterOverrideBuffs(this);
        EdgerunnersEncounterJournalAndDebug.ReleaseActiveMissionLock(this);
        EdgerunnersEncounterCorpoAndFaraday.CleanupCorpoPlazaNinjas(this);
        EdgerunnersEncounterCorpoAndFaraday.CleanupCorpoPlazaGetawaySuv(this);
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
    if EdgerunnersEncounterCorpoAndFaraday.TickWatsonScavAmbush(this, vPos, player, qs, stateSys, fb) {
      keepRunning = true;
    }
    if EdgerunnersEncounterCorpoAndFaraday.TickPostTestDelay(this, gi, qs, stateSys) {
      keepRunning = true;
    }
    if EdgerunnersEncounterCorpoAndFaraday.TickSunsetMotelSandwichRig(this, vPos, qs) {
      keepRunning = true;
    }
    if EdgerunnersEncounterCorpoAndFaraday.TickCorpoPlazaGetawaySuv(this, vPos, player, qs, castSys) {
      keepRunning = true;
    }
    if EdgerunnersEncounterCorpoAndFaraday.TickFaradayEvacEncounter(this, vPos, player, qs, stateSys) {
      keepRunning = true;
    }
    if EdgerunnersEncounterMotelAndEndgame.TickSunsetMotelReunion(this, vPos, player, qs, stateSys, castSys) {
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
    if EdgerunnersEncounterStage1.TickMainePsychoEncounter(this, vPos, player, qs, stateSys, castSys) {
      keepRunning = true;
    }

    // D0a2. Pre-Afterlife Japantown Lucy Fake Cyberpsycho Sighting
    if EdgerunnersEncounterStage1.TickLucyApartmentEncounter(this, vPos, player, qs, stateSys, castSys, fb) {
      keepRunning = true;
    }

    // D0b. Pre-Afterlife All Foods Rebecca Fake Cyberpsycho Sighting
    if EdgerunnersEncounterStage1.TickRebeccaAllFoodsEncounter(this, vPos, player, qs, stateSys, castSys, fb) {
      keepRunning = true;
    }

    // D0c. Pre-Afterlife Northside Construction Site NCPD Scanner Hustle (David, Rebecca & Lucy)
    if EdgerunnersEncounterStage1.TickConstructionSiteEncounter(this, vPos, player, qs, stateSys, castSys, fb) {
      keepRunning = true;
    }

    // D0d. Pre-Afterlife Quadra Type-66 Revenge Ambush (Lucy + David when Rebecca died at All Foods)
    if EdgerunnersEncounterStage1.TickRevengeAmbushEncounter(this, vPos, player, qs, stateSys, castSys, fb) {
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
      let inAfterlife: Bool = EdgerunnersEncounterJournalAndDebug.IsPlayerInAfterlife(this);
      if inAfterlife {
        if this.m_actWaypointKind == 4 {
          EdgerunnersEncounterJournalAndDebug.UnregisterActWaypointMappin(this);
          EdgerunnersEncounterJournalAndDebug.SyncEdgerunnersJournalStage(this);
        }
      } else {
        if !this.m_hasActWaypointMappin {
          EdgerunnersEncounterJournalAndDebug.RegisterActWaypointMappin(this, 4, "Afterlife", EdgerunnersConfig.AfterlifeFrontEntrancePosition());
          EdgerunnersEncounterJournalAndDebug.SyncEdgerunnersJournalStage(this);
        }
      }
      if !this.m_afterlifeKiwiSpawned && inAfterlife && IsDefined(castSys) {
        this.m_afterlifeKiwiSpawned = true;
        let boothPos: Vector4 = EdgerunnersConfig.AfterlifeKiwiBoothPosition();
        boothPos.Z = EdgerunnersEncounterJournalAndDebug.ProbeIndoorGroundZ(this, boothPos.X, boothPos.Y, boothPos.Z);
        let lookTarget: Vector4 = EdgerunnersConfig.AfterlifeKiwiBoothLookTarget();
        castSys.SpawnCastMemberAt(EdgerunnersCastRole.Kiwi, boothPos, lookTarget, false, true);
        EdgerunnersEncounterJournalAndDebug.ActivateEdgerunnersJournalQuest(this);
        EdgerunnersEncounterJournalAndDebug.SyncEdgerunnersJournalStage(this);
      }
      if this.m_afterlifeKiwiSpawned && IsDefined(castSys) {
        let liveKiwi: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Kiwi);
        if IsDefined(liveKiwi) && !liveKiwi.IsDead() {
          if !this.m_hasAfterlifeKiwiMappin {
            EdgerunnersEncounterJournalAndDebug.RegisterAfterlifeKiwiMappin(this, liveKiwi);
          }
          let playerPuppet: ref<PlayerPuppet> = player as PlayerPuppet;
          let inCombat: Bool = IsDefined(playerPuppet) && playerPuppet.IsInCombat();
          let distKiwi: Float = Vector4.Distance(vPos, liveKiwi.GetWorldPosition());
          if inAfterlife && !inCombat && distKiwi <= 4.2 {
            EdgerunnersEncounterJournalAndDebug.ShowAfterlifeKiwiPrompt(this, this.GetPlayerEffectiveIntelligence());
          } else if !inAfterlife || inCombat || distKiwi > 4.8 {
            EdgerunnersEncounterJournalAndDebug.ClearAfterlifeKiwiPrompt(this);
          }
        } else {
          EdgerunnersEncounterJournalAndDebug.ClearAfterlifeKiwiPrompt(this);
        }
      } else if !inAfterlife {
        EdgerunnersEncounterJournalAndDebug.ClearAfterlifeKiwiPrompt(this);
      }
    } else {
      EdgerunnersEncounterJournalAndDebug.ClearAfterlifeKiwiPrompt(this);
      if this.m_hasAfterlifeKiwiMappin {
        EdgerunnersEncounterJournalAndDebug.UnregisterAfterlifeKiwiMappin(this);
      }
      if this.m_afterlifeKiwiSpawned {
        if this.m_gasStationAmbushSpawned
          || this.m_gasStationAmbushActive
          || qs.GetFact(EdgerunnersFacts.KiwiSaved()) == 1
          || qs.GetFact(EdgerunnersFacts.KiwiGasStationActive()) == 1 {
          this.m_afterlifeKiwiSpawned = false;
        } else if !EdgerunnersEncounterJournalAndDebug.IsPlayerInAfterlife(this) {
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
        EdgerunnersEncounterJournalAndDebug.DespawnWaveEnemies(this);
        if IsDefined(castSys) {
          castSys.DespawnCastRole(EdgerunnersCastRole.Kiwi);
        }
        this.m_gasStationAmbushSpawned = false;
        this.m_gasStationAmbushActive = false;
        this.m_gasStationWraithsSpawned = 0;
      } else if !this.m_gasStationAmbushSpawned && IsDefined(castSys) {
        if distDumpster <= EdgerunnersConfig.GasStationKiwiTriggerRadius() {
          EdgerunnersEncounterJournalAndDebug.SpawnGasStationKiwiAmbush(this);
        }
      } else if this.m_gasStationAmbushActive && IsDefined(castSys) {
        let liveGasKiwi: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Kiwi);
        if IsDefined(liveGasKiwi) && liveGasKiwi.IsDead() {
          stateSys.RecordKiwiDeath();
        } else if this.m_gasStationWraithsSpawned == 0
          && ArraySize(this.m_pendingWaveRequests) == 0
          && EdgerunnersEncounterJournalAndDebug.GetRemainingWaveEnemies(this) == 0 {
          castSys.DespawnCastRole(EdgerunnersCastRole.Kiwi);
          this.m_gasStationAmbushSpawned = false;
          this.m_gasStationAmbushActive = false;
        } else if this.m_gasStationWraithsSpawned > 0
          && ArraySize(this.m_pendingWaveRequests) == 0
          && EdgerunnersEncounterJournalAndDebug.GetRemainingWaveEnemies(this) == 0
          && IsDefined(liveGasKiwi)
          && !liveGasKiwi.IsDead() {
          this.m_gasStationAmbushActive = false;
          stateSys.RecordKiwiSaved();
          EdgerunnersEncounterJournalAndDebug.UnregisterGasStationKiwiMappin(this);
          EdgerunnersEncounterMotelAndEndgame.SendNativePhoneSms(this, 
            "contacts/edgerunners_kiwi",
            "contacts/edgerunners_kiwi/kiwi_thread",
            "contacts/edgerunners_kiwi/kiwi_thread/msg_kiwi_saved_thanks"
          );
          EdgerunnersEncounterJournalAndDebug.SyncEdgerunnersJournalStage(this);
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
          EdgerunnersEncounterJournalAndDebug.ShowGasStationKiwiPrompt(this);
        } else if inCombat2 || distSavedKiwi > 3.2 {
          EdgerunnersEncounterJournalAndDebug.ClearGasStationKiwiPrompt(this);
        }
      } else {
        EdgerunnersEncounterJournalAndDebug.ClearGasStationKiwiPrompt(this);
      }
    } else {
      EdgerunnersEncounterJournalAndDebug.ClearGasStationKiwiPrompt(this);
    }

    // D2. Seamless Zero-CET Act-to-Act World Proximity Auto-Launches
    let distBadlands: Float = Vector4.Distance2D(vPos, EdgerunnersConfig.BadlandsSpawnPosition());
    let plazaCompleteD2: Bool = EdgerunnersEncounterCorpoAndFaraday.IsCorpoPlazaComplete(this, qs);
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
        EdgerunnersEncounterJournalAndDebug.UnregisterActWaypointMappin(this);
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
      EdgerunnersEncounterJournalAndDebug.UnregisterActWaypointMappin(this);
      this.StartBadlandsDoubleGauntlet();
    }
    if tickIdx % 10 == 0 {
      EdgerunnersEncounterJournalAndDebug.SyncAllActiveNativeQuestMappinPositions(this);
    }
    if this.m_hasActWaypointMappin {
      if EdgerunnersEncounterJournalAndDebug.HasActiveNativeJournalPinPosition(this) {
        EdgerunnersEncounterJournalAndDebug.UnregisterActWaypointMappin(this);
      }
      keepRunning = true;
    }

    // E. Endgame Choice Monitors: Embers Elevator Trap (backup Z >= 13.5 inside lift) & Arasaka Tower Front Entrance/Vestibule Solo Trigger
    let directReaperAvailable: Bool = EdgerunnersEncounterMotelAndEndgame.IsDirectReaperAvailable(this, qs);
    let embersTrapActive: Bool = EdgerunnersEncounterMotelAndEndgame.IsEmbersTrapActive(this, qs);
    if directReaperAvailable || embersTrapActive {
      keepRunning = true;
      if embersTrapActive
        && !this.m_embersTrapTriggered
        && LiftDevice.IsPlayerInsideElevator(gi)
        && Vector4.Distance2D(vPos, EdgerunnersConfig.EmbersElevatorCenterPosition()) <= 3.0
        && vPos.Z >= 13.5 {
        EdgerunnersEncounterMotelAndEndgame.TriggerEmbersElevatorTrap(this);
      }
      if directReaperAvailable
        && !this.m_mikoshiDoorReentryLocked
        && !this.m_corpoPlazaActive
        && !VehicleComponent.IsMountedToVehicle(gi, player.GetEntityID()) {
        if vPos.X >= -1454.0 && vPos.X <= -1437.0
          && vPos.Y >= 103.0 && vPos.Y <= 128.0
          && vPos.Z >= 11.0 && vPos.Z <= 21.0 {
          EdgerunnersEncounterMotelAndEndgame.TriggerDirectReaperAssault(this);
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

    if EdgerunnersEncounterMotelAndEndgame.NeedsMikoshiMonitorActive(this, qs) {
      keepRunning = true;
      if EdgerunnersEncounterMotelAndEndgame.NeedsMikoshiDoorFallback(this, qs) {
        EdgerunnersEncounterMotelAndEndgame.TryOpenMikoshiDoorsFallback(this, gi, player);
      }
    }

    EdgerunnersEncounterMotelAndEndgame.TickMikoshiMusic(this, gi, qs, player);
    if this.m_mikoshiMusicPlaying {
      keepRunning = true;
    }
    if tickIdx % 10 == 0
      && IsDefined(qs) && IsDefined(player)
      && qs.GetFact(EdgerunnersFacts.MikoshiFirstDone()) == 0
      && qs.GetFact(EdgerunnersFacts.FirstEscapePhase()) == 0
      && qs.GetFact(EdgerunnersFacts.Q116CyberspaceActive()) == 0 {
      let fbSnap: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
      if IsDefined(fbSnap) {
        fbSnap.SnapshotPlayerWeaponLoadout(player);
      }
    }
    EdgerunnersEncounterMotelAndEndgame.TickMikoshiVanEscape(this, gi, qs, player);
    if this.m_repeatRaidOp55n1SettlePending {
      if IsDefined(qs) && qs.GetFact(EdgerunnersFacts.ReaperRaidExtractDone()) >= 2 {
        this.m_repeatRaidOp55n1SettlePending = false;
        EdgerunnersEncounterMotelAndEndgame.RespawnNocturneOp55N1AfterRepeatRaid(this, gi, qs, false);
      } else {
        keepRunning = true;
      }
    }
    EdgerunnersEncounterMotelAndEndgame.TickMikoshiGuards(this, gi, qs, player);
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

    EdgerunnersEncounterJournalAndDebug.SyncHudTrackerIfChanged(this);
    if keepRunning {
      EdgerunnersEncounterJournalAndDebug.ScheduleNextMonitorTick(this);
    }
  }


  // ===========================================================================
  // Unified PreventionSpawnSystem Router (called by EdgerunnersCastSystem hooks)
  // ===========================================================================

  public func HandlePreventionSpawnFinished(requestResult: SpawnRequestResult) -> Bool {
    if EdgerunnersEncounterStage1.TryHandleRevengeVehicleSpawnFinished(this, requestResult) { return true; }
    if EdgerunnersEncounterCorpoAndFaraday.TryHandleGetawaySuvSpawnFinished(this, requestResult) { return true; }
    if EdgerunnersEncounterMotelAndEndgame.TryHandleReunionSuvSpawnFinished(this, requestResult) { return true; }
    if EdgerunnersEncounterCorpoAndFaraday.TryHandleFaradayEvacSpawnFinished(this, requestResult) { return true; }
    if EdgerunnersEncounterMotelAndEndgame.TryHandleMikoshiVanSpawnFinished(this, requestResult) { return true; }
    return this.TryHandleWaveSpawnFinished(requestResult);
  }

  public func HandlePreventionDespawnCallback(entityID: EntityID) -> Bool {
    let revengeHandled: Bool = EdgerunnersEncounterStage1.TryHandleRevengeEntityDespawn(this, entityID);
    let suvHandled: Bool = EdgerunnersEncounterCorpoAndFaraday.TryHandleGetawaySuvDespawn(this, entityID);
    let reunionSuvHandled: Bool = EdgerunnersEncounterMotelAndEndgame.TryHandleReunionSuvDespawn(this, entityID);
    let mikoshiVanHandled: Bool = EdgerunnersEncounterMotelAndEndgame.TryHandleMikoshiVanDespawn(this, entityID);
    let faradayHandled: Bool = EdgerunnersEncounterCorpoAndFaraday.TryHandleFaradayEvacDespawn(this, entityID);
    if revengeHandled || suvHandled || reunionSuvHandled || mikoshiVanHandled || faradayHandled { return true; }
    return this.TryHandleWaveDespawnCallback(entityID);
  }

  public func ShouldSuppressPreventionVehicleEarlyInit(vehicleObject: ref<WheeledObject>) -> Bool {
    return EdgerunnersEncounterStage1.ShouldSuppressRevengeVehicleEarlyInit(this, vehicleObject)
      || EdgerunnersEncounterCorpoAndFaraday.ShouldSuppressGetawaySuvEarlyInit(this, vehicleObject)
      || EdgerunnersEncounterMotelAndEndgame.ShouldSuppressReunionSuvEarlyInit(this, vehicleObject)
      || EdgerunnersEncounterMotelAndEndgame.ShouldSuppressMikoshiVanEarlyInit(this, vehicleObject);
  }

  // ===========================================================================
  // External & CET Facades (1-line delegation to domain static modules)
  // ===========================================================================

  public func OnConstructionSiteMemberDamagedByPlayer(target: ref<NPCPuppet>) -> Void { EdgerunnersEncounterStage1.OnConstructionSiteMemberDamagedByPlayer(this, target); }
  public func OnConstructionSiteMemberKilled(npc: ref<NPCPuppet>, role: EdgerunnersCastRole) -> Void { EdgerunnersEncounterStage1.OnConstructionSiteMemberKilled(this, npc, role); }
  public func OnMaineMaxTacDamagedByPlayer(npc: ref<NPCPuppet>) -> Void { EdgerunnersEncounterStage1.OnMaineMaxTacDamagedByPlayer(this, npc); }
  public func OnMaineCyberpsychoKilled(npc: ref<NPCPuppet>) -> Void { EdgerunnersEncounterStage1.OnMaineCyberpsychoKilled(this, npc); }
  public func IsLucyApartmentActive() -> Bool { return EdgerunnersEncounterStage1.IsLucyApartmentActive(this); }
  public func DevSetForceLucyHoodie(enabled: Bool) -> Void { EdgerunnersEncounterStage1.DevSetForceLucyHoodie(this, enabled); }
  public func IsLucyHoodieEncounterActive() -> Bool { return EdgerunnersEncounterStage1.IsLucyHoodieEncounterActive(this); }
  public func OnLucyApartmentDamagedByPlayer(npc: ref<NPCPuppet>) -> Void { EdgerunnersEncounterStage1.OnLucyApartmentDamagedByPlayer(this, npc); }
  public func OnLucyApartmentKilled(npc: ref<NPCPuppet>, killedByPlayer: Bool) -> Void { EdgerunnersEncounterStage1.OnLucyApartmentKilled(this, npc, killedByPlayer); }
  public func OnReginaLucySmsReplySelected() -> Void { EdgerunnersEncounterStage1.OnReginaLucySmsReplySelected(this); }
  public func IsRebeccaAllFoodsActive() -> Bool { return EdgerunnersEncounterStage1.IsRebeccaAllFoodsActive(this); }
  public func OnAllFoodsRebeccaDamagedByPlayer(npc: ref<NPCPuppet>) -> Void { EdgerunnersEncounterStage1.OnAllFoodsRebeccaDamagedByPlayer(this, npc); }
  public func OnAllFoodsRebeccaKilled(npc: ref<NPCPuppet>, killedByPlayer: Bool) -> Void { EdgerunnersEncounterStage1.OnAllFoodsRebeccaKilled(this, npc, killedByPlayer); }
  public func TriggerReginaLucyWarningSmsNow() -> Bool { return EdgerunnersEncounterStage1.TriggerReginaLucyWarningSmsNow(this); }
  public func OnReginaRebeccaSmsReplySelected() -> Void { EdgerunnersEncounterStage1.OnReginaRebeccaSmsReplySelected(this); }
  public func StartRevengeAmbushTest() -> Void { EdgerunnersEncounterStage1.StartRevengeAmbushTest(this); }
  public func OnRevengeAmbushMemberKilled(npc: ref<NPCPuppet>, role: EdgerunnersCastRole) -> Void { EdgerunnersEncounterStage1.OnRevengeAmbushMemberKilled(this, npc, role); }
  public static func GetPlayerApartmentIndex(gi: GameInstance, player: ref<GameObject>) -> Int32 { return EdgerunnersEncounterApartments.GetPlayerApartmentIndex(gi, player); }
  public static func IsPlayerInAnyApartment(gi: GameInstance, player: ref<GameObject>) -> Bool { return EdgerunnersEncounterApartments.IsPlayerInAnyApartment(gi, player); }
  public static func IsLocalPlayerInAnyApartment(gi: GameInstance) -> Bool { return EdgerunnersEncounterApartments.IsLocalPlayerInAnyApartment(gi); }
  public static func IsModWeaponLockoutActive(gi: GameInstance) -> Bool { return EdgerunnersEncounterApartments.IsModWeaponLockoutActive(gi); }
  public func SetVendorShopBypassActive(active: Bool) -> Void { EdgerunnersEncounterApartments.SetVendorShopBypassActive(this, active); }
  public func InvalidateSafeZoneBypassCache() -> Void { EdgerunnersEncounterApartments.InvalidateSafeZoneBypassCache(this); }
  public func RefreshSafeZoneBypassCache(gi: GameInstance, player: ref<GameObject>) -> Bool { return EdgerunnersEncounterApartments.RefreshSafeZoneBypassCache(this, gi, player); }
  public static func IsPlayerInMikoshiEscapeCombat(gi: GameInstance) -> Bool { return EdgerunnersEncounterApartments.IsPlayerInMikoshiEscapeCombat(gi); }
  public static func IsApartmentCombatOrSparActive(gi: GameInstance) -> Bool { return EdgerunnersEncounterApartments.IsApartmentCombatOrSparActive(gi); }
  public static func IsTrackedH10BoxingBotEntity(gi: GameInstance, entID: EntityID) -> Bool { return EdgerunnersEncounterApartments.IsTrackedH10BoxingBotEntity(gi, entID); }
  public static func IsJohnnyOwnedDialogHub(hub: ListChoiceHubData) -> Bool { return EdgerunnersEncounterApartments.IsJohnnyOwnedDialogHub(hub); }
  public static func IsPlayerInSafeZoneBypassArea(gi: GameInstance, player: ref<GameObject>) -> Bool { return EdgerunnersEncounterApartments.IsPlayerInSafeZoneBypassArea(gi, player); }
  public static func IsPlayerInSafeZoneBypassAreaCached(gi: GameInstance, player: ref<GameObject>) -> Bool { return EdgerunnersEncounterApartments.IsPlayerInSafeZoneBypassAreaCached(gi, player); }
  public static func ClearSafeZoneRestrictions(gi: GameInstance, player: ref<GameObject>) -> Void { EdgerunnersEncounterApartments.ClearSafeZoneRestrictions(gi, player); }
  public func GetVanillaReginaCyberpsychoCount() -> Int32 { return EdgerunnersEncounterApartments.GetVanillaReginaCyberpsychoCount(this); }
  public func IsPlayerCurrentlyInApartment() -> Bool { return EdgerunnersEncounterApartments.IsPlayerCurrentlyInApartment(this); }
  public func GetCurrentApartmentIndex() -> Int32 { return EdgerunnersEncounterApartments.GetCurrentApartmentIndex(this); }
  public func IsApartmentRaidPending() -> Bool { return EdgerunnersEncounterApartments.IsApartmentRaidPending(this); }
  public func GetAliveApartmentRaidMaxTacCount() -> Int32 { return EdgerunnersEncounterApartments.GetAliveApartmentRaidMaxTacCount(this); }
  public func IsApartmentRaidCooldownActive() -> Bool { return EdgerunnersEncounterApartments.IsApartmentRaidCooldownActive(this); }
  public func GetApartmentRaidCooldownHoursRemaining() -> Float { return EdgerunnersEncounterApartments.GetApartmentRaidCooldownHoursRemaining(this); }
  public func DevTriggerApartmentMaxTacRaid() -> Bool { return EdgerunnersEncounterApartments.DevTriggerApartmentMaxTacRaid(this); }
  public func OnEdgerunnersH10PillBottleAttachedRequest(request: ref<EdgerunnersH10PillBottleAttachedRequest>) -> Void { EdgerunnersEncounterApartments.OnEdgerunnersH10PillBottleAttachedRequest(this, request); }
  public func CleanupApartmentRaidEncounter() -> Void { EdgerunnersEncounterApartments.CleanupApartmentRaidEncounter(this); }
  public func ApplyAptMaxTacToggle(gi: GameInstance, disabled: Bool) -> Void { EdgerunnersEncounterApartments.ApplyAptMaxTacToggle(this, gi, disabled); }
  public func OnPostTestPanamToKiwiDelayFired() -> Void { EdgerunnersEncounterCorpoAndFaraday.OnPostTestPanamToKiwiDelayFired(this); }
  public func OnOzobAptSandwichAttachTick() -> Void { EdgerunnersEncounterCorpoAndFaraday.OnOzobAptSandwichAttachTick(this); }
  public func OnSunsetMotelWave1DelayFired() -> Void { EdgerunnersEncounterCorpoAndFaraday.OnSunsetMotelWave1DelayFired(this); }
  public func IsTrackedGetawaySuv(vehID: EntityID) -> Bool { return EdgerunnersEncounterCorpoAndFaraday.IsTrackedGetawaySuv(this, vehID); }
  public func OnGetawaySuvDestroyed() -> Void { EdgerunnersEncounterCorpoAndFaraday.OnGetawaySuvDestroyed(this); }
  public static func IsTrackedFaradayOrEscortEntity(gi: GameInstance, id: EntityID) -> Bool { return EdgerunnersEncounterCorpoAndFaraday.IsTrackedFaradayOrEscortEntity(gi, id); }
  public func IsTrackedFaradayEntity(id: EntityID) -> Bool { return EdgerunnersEncounterCorpoAndFaraday.IsTrackedFaradayEntity(this, id); }
  public func IsTrackedTraumaAvObject(veh: wref<VehicleObject>) -> Bool { return EdgerunnersEncounterCorpoAndFaraday.IsTrackedTraumaAvObject(this, veh); }
  public func OnEdgerunnersTraumaAvAttachedRequest(request: ref<EdgerunnersTraumaAvAttachedRequest>) -> Void { EdgerunnersEncounterCorpoAndFaraday.OnEdgerunnersTraumaAvAttachedRequest(this, request); }
  public func CleanupFaradayEvacEncounter() -> Void { EdgerunnersEncounterCorpoAndFaraday.CleanupFaradayEvacEncounter(this); }
  public func OnFaradaySettleTick() -> Void { EdgerunnersEncounterCorpoAndFaraday.OnFaradaySettleTick(this); }
  public func OnFaradayFlightTick() -> Void { EdgerunnersEncounterCorpoAndFaraday.OnFaradayFlightTick(this); }
  public func OnFaradayEvacCountdownExpired() -> Void { EdgerunnersEncounterCorpoAndFaraday.OnFaradayEvacCountdownExpired(this); }
  public func ApplyTraumaAvPlayerDamage(dmg: Float, instigator: wref<GameObject>) -> Void { EdgerunnersEncounterCorpoAndFaraday.ApplyTraumaAvPlayerDamage(this, dmg, instigator); }
  public func ApplyTraumaAvBrakeStall() -> Int32 { return EdgerunnersEncounterCorpoAndFaraday.ApplyTraumaAvBrakeStall(this); }
  public func DetonateTraumaAv(instigator: wref<GameObject>) -> Void { EdgerunnersEncounterCorpoAndFaraday.DetonateTraumaAv(this, instigator); }
  public func OnTraumaAvWreckDespawnTick() -> Void { EdgerunnersEncounterCorpoAndFaraday.OnTraumaAvWreckDespawnTick(this); }
  public func OnFaradayPuppetDied(entityID: EntityID, killedByPlayer: Bool) -> Void { EdgerunnersEncounterCorpoAndFaraday.OnFaradayPuppetDied(this, entityID, killedByPlayer); }
  public func GetFaradayEvacDebugState() -> String { return EdgerunnersEncounterCorpoAndFaraday.GetFaradayEvacDebugState(this); }
  public func TriggerFaradayBrakeStallTest() -> Int32 { return EdgerunnersEncounterCorpoAndFaraday.TriggerFaradayBrakeStallTest(this); }
  public func AdvanceFaradayToLiftoffTest() -> Void { EdgerunnersEncounterCorpoAndFaraday.AdvanceFaradayToLiftoffTest(this); }
  public func SelfDestructTraumaAvTest() -> Void { EdgerunnersEncounterCorpoAndFaraday.SelfDestructTraumaAvTest(this); }
  public func DamageTraumaAvTest(dmg: Float) -> Float { return EdgerunnersEncounterCorpoAndFaraday.DamageTraumaAvTest(this, dmg); }
  public func GetTraumaAvQuickHackDebugState() -> String { return EdgerunnersEncounterCorpoAndFaraday.GetTraumaAvQuickHackDebugState(this); }
  public func TriggerH10DeskPillsChoiceTest(selIdx: Int32) -> Void { EdgerunnersEncounterCorpoAndFaraday.TriggerH10DeskPillsChoiceTest(this, selIdx); }
  public func GetH10DeskPillsDebugState() -> String { return EdgerunnersEncounterCorpoAndFaraday.GetH10DeskPillsDebugState(this); }
  public func GetPlayabilityAndQuestSpotCheckState() -> String { return EdgerunnersEncounterCorpoAndFaraday.GetPlayabilityAndQuestSpotCheckState(this); }
  public func ResetEndgameTrapState() -> Void { EdgerunnersEncounterMotelAndEndgame.ResetEndgameTrapState(this); }
  public func IsMikoshiMusicPlaying() -> Bool { return EdgerunnersEncounterMotelAndEndgame.IsMikoshiMusicPlaying(this); }
  public func DevToggleMikoshiMusic() -> Void { EdgerunnersEncounterMotelAndEndgame.DevToggleMikoshiMusic(this); }
  public func FinalizeMikoshiFirstSurfaceFlash() -> Void { EdgerunnersEncounterMotelAndEndgame.FinalizeMikoshiFirstSurfaceFlash(this); }
  public func IsEmbersTrapActive(qs: ref<QuestsSystem>) -> Bool { return EdgerunnersEncounterMotelAndEndgame.IsEmbersTrapActive(this, qs); }
  public func TriggerEmbersElevatorTrap() -> Void { EdgerunnersEncounterMotelAndEndgame.TriggerEmbersElevatorTrap(this); }
  public func CancelFaradaySmsTimers() -> Void { EdgerunnersEncounterMotelAndEndgame.CancelFaradaySmsTimers(this); }
  public func OnDavidDied() -> Void { EdgerunnersEncounterMotelAndEndgame.OnDavidDied(this); }
  public func OnDavidCountdownExpired() -> Void { EdgerunnersEncounterMotelAndEndgame.OnDavidCountdownExpired(this); }
  public func OnFalcoLooseEndsSmsTick() -> Void { EdgerunnersEncounterMotelAndEndgame.OnFalcoLooseEndsSmsTick(this); }
  public func TriggerFaradayBlackmailSmsNow() -> Void { EdgerunnersEncounterMotelAndEndgame.TriggerFaradayBlackmailSmsNow(this); }
  public func OnFaradaySmsReplySelected(replyId: String) -> Void { EdgerunnersEncounterMotelAndEndgame.OnFaradaySmsReplySelected(this, replyId); }
  public func ForceClosePhoneAndModalUI() -> Void { EdgerunnersEncounterMotelAndEndgame.ForceClosePhoneAndModalUI(this); }
  public func IsTrackedReunionSuv(vehID: EntityID) -> Bool { return EdgerunnersEncounterMotelAndEndgame.IsTrackedReunionSuv(this, vehID); }
  public func OnReunionSuvDestroyed() -> Void { EdgerunnersEncounterMotelAndEndgame.OnReunionSuvDestroyed(this); }
  public func OnRebeccaMotelReplyTick() -> Void { EdgerunnersEncounterMotelAndEndgame.OnRebeccaMotelReplyTick(this); }
  public func OnRebeccaMotelShootTick() -> Void { EdgerunnersEncounterMotelAndEndgame.OnRebeccaMotelShootTick(this); }
  public func OnKiwiBalconyTrapStep(step: Int32) -> Void { EdgerunnersEncounterMotelAndEndgame.OnKiwiBalconyTrapStep(this, step); }
  public func OnLucyMotelReplyTick() -> Void { EdgerunnersEncounterMotelAndEndgame.OnLucyMotelReplyTick(this); }
  public static func FormatKiwiDynamicSms(raw: String) -> String { return EdgerunnersEncounterMotelAndEndgame.FormatKiwiDynamicSms(raw); }
  public static func IsDavidJacketTransmogLocked(gi: GameInstance) -> Bool { return EdgerunnersEncounterMotelAndEndgame.IsDavidJacketTransmogLocked(gi); }
  public func IsReunionOzobPuppet(npc: ref<NPCPuppet>) -> Bool { return EdgerunnersEncounterMotelAndEndgame.IsReunionOzobPuppet(this, npc); }
  public func OnOzobMotelEatSetupTick() -> Void { EdgerunnersEncounterMotelAndEndgame.OnOzobMotelEatSetupTick(this); }
  public func OnOzobMotelBumped(ozob: ref<NPCPuppet>) -> Void { EdgerunnersEncounterMotelAndEndgame.OnOzobMotelBumped(this, ozob); }
  public func OnSteveStairsSetupTick() -> Void { EdgerunnersEncounterMotelAndEndgame.OnSteveStairsSetupTick(this); }
  public func OnOzobDiedCleanup() -> Void { EdgerunnersEncounterMotelAndEndgame.OnOzobDiedCleanup(this); }
  public func OnOzobRomanceSmsReplySelected(replyId: String) -> Void { EdgerunnersEncounterMotelAndEndgame.OnOzobRomanceSmsReplySelected(this, replyId); }
  public func GetLocalPlayer() -> ref<GameObject> { return EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(this); }
  public func DebugLog(msg: String) -> Void { EdgerunnersEncounterMotelAndEndgame.DebugLog(this, msg); }
  public func GetActiveWaveIndex() -> Int32 { return EdgerunnersEncounterJournalAndDebug.GetActiveWaveIndex(this); }
  public func GetRemainingWaveEnemies() -> Int32 { return EdgerunnersEncounterJournalAndDebug.GetRemainingWaveEnemies(this); }
  public func GetDistanceToCacheMeters() -> Int32 { return EdgerunnersEncounterJournalAndDebug.GetDistanceToCacheMeters(this); }
  public func GetDistanceToExitMeters() -> Int32 { return EdgerunnersEncounterJournalAndDebug.GetDistanceToExitMeters(this); }
  public func IsKiroshiCacheDetected() -> Bool { return EdgerunnersEncounterJournalAndDebug.IsKiroshiCacheDetected(this); }
  public func IsOverrideBuffActive() -> Bool { return EdgerunnersEncounterJournalAndDebug.IsOverrideBuffActive(this); }
  public func IsCorpoPlazaActive() -> Bool { return EdgerunnersEncounterJournalAndDebug.IsCorpoPlazaActive(this); }
  public func IsGasStationAmbushRunning() -> Bool { return EdgerunnersEncounterJournalAndDebug.IsGasStationAmbushRunning(this); }
  public static func IsGasStationAmbushActive(gi: GameInstance) -> Bool { return EdgerunnersEncounterJournalAndDebug.IsGasStationAmbushActive(gi); }
  public static func IsBadlandsInitialAggroWindow(gi: GameInstance) -> Bool { return EdgerunnersEncounterJournalAndDebug.IsBadlandsInitialAggroWindow(gi); }
  public static func ShouldBlockIncomingPhoneCall(request: ref<questTriggerCallRequest>) -> Bool { return EdgerunnersEncounterJournalAndDebug.ShouldBlockIncomingPhoneCall(request); }
  public func OnBadlandsExtractionFinished(timedOut: Bool) -> Void { EdgerunnersEncounterJournalAndDebug.OnBadlandsExtractionFinished(this, timedOut); }
  public func OnKiwiSosSmsTick() -> Void { EdgerunnersEncounterJournalAndDebug.OnKiwiSosSmsTick(this); }
  public func OnKiwiDiedInGasStationAmbush() -> Void { EdgerunnersEncounterJournalAndDebug.OnKiwiDiedInGasStationAmbush(this); }
  public func OnKiwiCountdownExpired() -> Void { EdgerunnersEncounterJournalAndDebug.OnKiwiCountdownExpired(this); }
  public func ProbeGroundZ(x: Float, y: Float, fallbackZ: Float) -> Float { return EdgerunnersEncounterJournalAndDebug.ProbeGroundZ(this, x, y, fallbackZ); }
  public func GetFirstAliveWaveEnemyPuppet() -> ref<NPCPuppet> { return EdgerunnersEncounterJournalAndDebug.GetFirstAliveWaveEnemyPuppet(this); }
  public func IsNativeJournalLoaded() -> Bool { return EdgerunnersEncounterJournalAndDebug.IsNativeJournalLoaded(this); }
  public func HasActWaypointMappinNow() -> Bool { return EdgerunnersEncounterJournalAndDebug.HasActWaypointMappinNow(this); }
  public func SyncEdgerunnersJournalStage() -> Void { EdgerunnersEncounterJournalAndDebug.SyncEdgerunnersJournalStage(this); }
  public func ResetEdgerunnersJournalQuest() -> Void { EdgerunnersEncounterJournalAndDebug.ResetEdgerunnersJournalQuest(this); }
  public func BuildLiveDebugSnapshot() -> String { return EdgerunnersEncounterJournalAndDebug.BuildLiveDebugSnapshot(this); }
  public func RecordTrackerBarState(label: String, visible: Bool, text: String) -> Void { EdgerunnersEncounterJournalAndDebug.RecordTrackerBarState(this, label, visible, text); }
  public func GetCountdownTimerDebugState() -> String { return EdgerunnersEncounterJournalAndDebug.GetCountdownTimerDebugState(this); }
  public func GetH10BoxingBotDebugState() -> String { return EdgerunnersEncounterJournalAndDebug.GetH10BoxingBotDebugState(this); }
  public func IsModWeaponLockoutActiveNow() -> Bool { return EdgerunnersEncounterJournalAndDebug.IsModWeaponLockoutActiveNow(this); }
  public func GetLastOzobSandwichDropZ() -> Float { return EdgerunnersEncounterJournalAndDebug.GetLastOzobSandwichDropZ(this); }
  public func GetLastOzobSandwichDropActualZ() -> Float { return EdgerunnersEncounterJournalAndDebug.GetLastOzobSandwichDropActualZ(this); }
  public func DevDropOzobApartmentBigSandwich() -> Bool { return EdgerunnersEncounterJournalAndDebug.DevDropOzobApartmentBigSandwich(this); }
  public func GetOzobSandwichDebugState() -> String { return EdgerunnersEncounterJournalAndDebug.GetOzobSandwichDebugState(this); }
  public func GetMotelReunionDebugState() -> String { return EdgerunnersEncounterJournalAndDebug.GetMotelReunionDebugState(this); }
  public func GetAfterlifeAndLootDebugState() -> String { return EdgerunnersEncounterJournalAndDebug.GetAfterlifeAndLootDebugState(this); }
  public func FormatKiwiDynamicSmsPreview(raw: String) -> String { return EdgerunnersEncounterJournalAndDebug.FormatKiwiDynamicSmsPreview(this, raw); }
  public func GetGetawaySuvDebugState() -> String { return EdgerunnersEncounterJournalAndDebug.GetGetawaySuvDebugState(this); }
  public func GetMotelTrapsDebugState() -> String { return EdgerunnersEncounterJournalAndDebug.GetMotelTrapsDebugState(this); }
  public func GetLiveRevengeLucyPuppet() -> ref<NPCPuppet> { return EdgerunnersEncounterJournalAndDebug.GetLiveRevengeLucyPuppet(this); }
  public func GetPsychoEdgeDebugState() -> String { return EdgerunnersEncounterJournalAndDebug.GetPsychoEdgeDebugState(this); }
  public func GetApartmentRaidDebugState() -> String { return EdgerunnersEncounterJournalAndDebug.GetApartmentRaidDebugState(this); }
  public func GetEndgameAndSteveDebugState() -> String { return EdgerunnersEncounterJournalAndDebug.GetEndgameAndSteveDebugState(this); }
  public func DispatchCurrentElevatorGoToFloor() -> Bool { return EdgerunnersEncounterJournalAndDebug.DispatchCurrentElevatorGoToFloor(this); }
  public func HasNearbyApartmentConfigTab(radius: Float) -> Bool { return EdgerunnersEncounterJournalAndDebug.HasNearbyApartmentConfigTab(this, radius); }
  public func HasActiveCustomDialogHub() -> Bool { return EdgerunnersEncounterJournalAndDebug.HasActiveCustomDialogHub(this); }
  public func GetActiveDialogHubID() -> Int32 { return EdgerunnersEncounterJournalAndDebug.GetActiveDialogHubID(this); }
  public func GetActiveDialogSelectedIndex() -> Int32 { return EdgerunnersEncounterJournalAndDebug.GetActiveDialogSelectedIndex(this); }
  public func GetActiveCustomDialogHubs() -> DialogChoiceHubs { return EdgerunnersEncounterJournalAndDebug.GetActiveCustomDialogHubs(this); }
  public func ConfirmLiveDialogHubChoice(expectedHubId: Int32, selIdx: Int32) -> Bool { return EdgerunnersEncounterJournalAndDebug.ConfirmLiveDialogHubChoice(this, expectedHubId, selIdx); }
  public func HasActiveHudTrackerStage() -> Bool { return EdgerunnersEncounterJournalAndDebug.HasActiveHudTrackerStage(this); }
  public func GetLiveTrackerTitle() -> String { return EdgerunnersEncounterJournalAndDebug.GetLiveTrackerTitle(this); }
  public func GetLiveTrackerObjectiveText() -> String { return EdgerunnersEncounterJournalAndDebug.GetLiveTrackerObjectiveText(this); }
  public func RegisterQuestTrackerController(ctrl: wref<QuestTrackerGameController>) -> Void { EdgerunnersEncounterJournalAndDebug.RegisterQuestTrackerController(this, ctrl); }
  public func UnregisterQuestTrackerController(ctrl: wref<QuestTrackerGameController>) -> Void { EdgerunnersEncounterJournalAndDebug.UnregisterQuestTrackerController(this, ctrl); }
  public func SyncHudTrackerIfChanged() -> Void { EdgerunnersEncounterJournalAndDebug.SyncHudTrackerIfChanged(this); }
  public func ReleaseActiveMissionLock() -> Void { EdgerunnersEncounterJournalAndDebug.ReleaseActiveMissionLock(this); }
  public func RestoreNocturneOp55N1() -> Void { EdgerunnersEncounterJournalAndDebug.RestoreNocturneOp55N1(this); }
  public func ClearAllTrackingWithoutDespawn() -> Void { EdgerunnersEncounterJournalAndDebug.ClearAllTrackingWithoutDespawn(this); }
}
