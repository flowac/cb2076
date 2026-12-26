module Edgerunners2076

// =============================================================================
// Journal, GPS Pins, HUD Tracker & CET Debug Snapshots
// Static domain module for EdgerunnersEncounterSystem (REDscript 1.0.5 safe).
// =============================================================================

public abstract class EdgerunnersEncounterJournalAndDebug {
  public static func GetActiveWaveIndex(self: ref<EdgerunnersEncounterSystem>) -> Int32 {
    return self.m_badlandsWave;
  }

  public static func GetRemainingWaveEnemies(self: ref<EdgerunnersEncounterSystem>) -> Int32 {
    return EdgerunnersEncounterJournalAndDebug.CountAliveWaveEnemies(self) + ArraySize(self.m_pendingWaveRequests);
  }

  public static func GetDistanceToCacheMeters(self: ref<EdgerunnersEncounterSystem>) -> Int32 {
    if !self.m_hasContainerPos {
      return -1;
    }
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
    if !IsDefined(player) {
      return -1;
    }
    return RoundF(Vector4.Distance(player.GetWorldPosition(), self.m_containerPos));
  }

  public static func GetDistanceToExitMeters(self: ref<EdgerunnersEncounterSystem>) -> Int32 {
    if !self.m_hasExitPos {
      return -1;
    }
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
    if !IsDefined(player) {
      return -1;
    }
    return RoundF(Vector4.Distance(player.GetWorldPosition(), self.m_exitZonePos));
  }

  public static func IsKiroshiCacheDetected(self: ref<EdgerunnersEncounterSystem>) -> Bool {
    return self.m_kiroshiDetected;
  }

  public static func IsOverrideBuffActive(self: ref<EdgerunnersEncounterSystem>) -> Bool {
    return self.m_overrideBuffActive;
  }

  public static func IsCorpoPlazaActive(self: ref<EdgerunnersEncounterSystem>) -> Bool {
    return self.m_corpoPlazaActive;
  }

  public static func IsGasStationAmbushRunning(self: ref<EdgerunnersEncounterSystem>) -> Bool {
    return self.m_gasStationAmbushActive;
  }

  public static func IsGasStationAmbushActive(gi: GameInstance) -> Bool {
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
    return IsDefined(encSys) && encSys.IsGasStationAmbushRunning();
  }

  public static func IsBadlandsInitialAggroWindowActive(self: ref<EdgerunnersEncounterSystem>) -> Bool {
    if self.m_badlandsWave < 1 || self.m_badlandsWave > 3 {
      return false;
    }
    let simTime: Float = EngineTime.ToFloat(GameInstance.GetSimTime(self.GetGameInstance()));
    return self.m_badlandsLaunchSimTime >= 0.0 && (simTime - self.m_badlandsLaunchSimTime) <= 10.0;
  }

  public static func IsBadlandsInitialAggroWindow(gi: GameInstance) -> Bool {
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
    return IsDefined(encSys) && EdgerunnersEncounterJournalAndDebug.IsBadlandsInitialAggroWindowActive(encSys);
  }

  public static func IsMissionLocked(self: ref<EdgerunnersEncounterSystem>) -> Bool {
    return self.m_missionLocked;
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
    return IsDefined(encSys) && EdgerunnersEncounterJournalAndDebug.IsMissionLocked(encSys);
  }

  public static func OnBadlandsExtractionFinished(self: ref<EdgerunnersEncounterSystem>, timedOut: Bool) -> Void {
    EdgerunnersEncounterJournalAndDebug.ReleaseActiveMissionLock(self);
    EdgerunnersEncounterJournalAndDebug.UnregisterExitMappin(self);
    EdgerunnersEncounterJournalAndDebug.UnregisterOptionalLootMappin(self);
    self.m_badlandsWave = 0;
    self.m_badlandsNeedsRespawn = false;

    let gi: GameInstance = self.GetGameInstance();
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
        self.CancelKiwiSosSmsTimer();
        let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
        if IsDefined(ds) {
          self.m_kiwiSosSmsDelayID = ds.DelayCallback(
            EdgerunnersEncounterDelayCallback.Create(self, 4),
            2.5,
            false
          );
        }
      }
    }
    self.RefreshWorldProgressionWatches();
    EdgerunnersEncounterJournalAndDebug.EnsureMonitorRunning(self);
  }

  public static func OnKiwiSosSmsTick(self: ref<EdgerunnersEncounterSystem>) -> Void {
    self.m_kiwiSosSmsDelayID = GetInvalidDelayID();
    let gi: GameInstance = self.GetGameInstance();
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
    EdgerunnersEncounterJournalAndDebug.RegisterGasStationDumpsterMappin(self);
    EdgerunnersEncounterMotelAndEndgame.SendNativePhoneSms(self, 
      "contacts/edgerunners_kiwi",
      "contacts/edgerunners_kiwi/kiwi_thread",
      "contacts/edgerunners_kiwi/kiwi_thread/msg_kiwi_gas_sos"
    );
    EdgerunnersEncounterJournalAndDebug.SyncEdgerunnersJournalStage(self);
    EdgerunnersEncounterJournalAndDebug.EnsureMonitorRunning(self);
  }

  public static func SpawnGasStationKiwiAmbush(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    if !IsDefined(castSys) {
      return;
    }
    EdgerunnersEncounterJournalAndDebug.DespawnWaveEnemies(self);
    castSys.DespawnCastRole(EdgerunnersCastRole.Kiwi);
    self.m_gasStationWraithsSpawned = 0;

    let kiwiPos: Vector4 = EdgerunnersConfig.BadlandsGasStationKiwiPosition();
    kiwiPos.Z = EdgerunnersEncounterJournalAndDebug.ProbeBoundedGroundZ(self, kiwiPos.X, kiwiPos.Y, kiwiPos.Z);
    let w1Pos: Vector4 = EdgerunnersConfig.BadlandsGasStationWraithPos1();
    w1Pos.Z = EdgerunnersEncounterJournalAndDebug.ProbeBoundedGroundZ(self, w1Pos.X, w1Pos.Y, w1Pos.Z);
    let w2Pos: Vector4 = EdgerunnersConfig.BadlandsGasStationWraithPos2();
    w2Pos.Z = EdgerunnersEncounterJournalAndDebug.ProbeBoundedGroundZ(self, w2Pos.X, w2Pos.Y, w2Pos.Z);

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

    EdgerunnersEncounterJournalAndDebug.SpawnWaveUnitAtWorldPos(self, smgRec, w1Pos, kiwiPos);
    EdgerunnersEncounterJournalAndDebug.SpawnWaveUnitAtWorldPos(self, rifleRec, w2Pos, kiwiPos);

    if ArraySize(self.m_pendingWaveRequests) > 0 {
      self.m_gasStationAmbushSpawned = true;
      self.m_gasStationAmbushActive = true;
      EdgerunnersEncounterJournalAndDebug.SyncHudTrackerIfChanged(self);
      EdgerunnersEncounterMotelAndEndgame.DebugLog(self, "Spawned Badlands gas station Save Kiwi ambush (mortal Kiwi + 2 Wraith goons).");
    } else {
      castSys.DespawnCastRole(EdgerunnersCastRole.Kiwi);
      self.m_gasStationAmbushSpawned = false;
      self.m_gasStationAmbushActive = false;
      EdgerunnersEncounterMotelAndEndgame.DebugLog(self, "Gas station Wraith RequestUnitSpawn returned 0 pending requests; will retry on next monitor tick.");
    }
  }

  public static func OnKiwiDiedInGasStationAmbush(self: ref<EdgerunnersEncounterSystem>) -> Void {
    self.m_gasStationAmbushActive = false;
    EdgerunnersEncounterJournalAndDebug.ClearGasStationKiwiPrompt(self);
    EdgerunnersEncounterJournalAndDebug.UnregisterGasStationKiwiMappin(self);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(self.GetGameInstance());
    if IsDefined(fb) {
      fb.ShowWarningBanner("KIWI KIA — OPTIONAL OBJECTIVE FAILED (PROCEED TO CORPO PLAZA)", 5.0, SimpleMessageType.Negative, true);
    }
    EdgerunnersEncounterJournalAndDebug.SyncEdgerunnersJournalStage(self);
  }

  public static func OnKiwiCountdownExpired(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    self.m_gasStationAmbushActive = false;
    EdgerunnersEncounterJournalAndDebug.ClearGasStationKiwiPrompt(self);
    EdgerunnersEncounterJournalAndDebug.UnregisterGasStationKiwiMappin(self);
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
    EdgerunnersEncounterJournalAndDebug.SyncEdgerunnersJournalStage(self);
    EdgerunnersEncounterJournalAndDebug.SyncHudTrackerIfChanged(self);
  }

  public static func ResolveKiwiTrackerOffer(self: ref<EdgerunnersEncounterSystem>, accepted: Bool) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    EdgerunnersEncounterJournalAndDebug.ClearGasStationKiwiPrompt(self);
    EdgerunnersEncounterJournalAndDebug.UnregisterGasStationKiwiMappin(self);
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
    EdgerunnersEncounterJournalAndDebug.SyncEdgerunnersJournalStage(self);
    EdgerunnersEncounterJournalAndDebug.SyncHudTrackerIfChanged(self);
  }

  public static func RegisterGasStationDumpsterMappin(self: ref<EdgerunnersEncounterSystem>) -> Void {
    EdgerunnersEncounterJournalAndDebug.UnregisterGasStationKiwiMappin(self);
    if EdgerunnersEncounterJournalAndDebug.HasNativeJournalPinPositionForObjective(self, "03b_save_kiwi") {
      return;
    }
    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(self.GetGameInstance());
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
    self.m_gasStationKiwiMappinID = ms.RegisterMappin(data, EdgerunnersConfig.BadlandsGasStationDumpsterPosition());
    self.m_hasGasStationKiwiMappin = true;
  }

  public static func UnregisterGasStationKiwiMappin(self: ref<EdgerunnersEncounterSystem>) -> Void {
    if self.m_hasGasStationKiwiMappin {
      let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(self.GetGameInstance());
      if IsDefined(ms) {
        ms.UnregisterMappin(self.m_gasStationKiwiMappinID);
      }
      self.m_hasGasStationKiwiMappin = false;
    }
  }

  public static func SpawnWaveUnitAtWorldPos(self: ref<EdgerunnersEncounterSystem>, recordID: TweakDBID, spawnPos: Vector4, faceTarget: Vector4) -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(self.GetGameInstance());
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
      ArrayPush(self.m_pendingWaveRequests, pending);
    }
  }

  public static func MakeGroundPos(self: ref<EdgerunnersEncounterSystem>, x: Float, y: Float, approxZ: Float) -> Vector4 {
    let pos: Vector4;
    pos.X = x;
    pos.Y = y;
    pos.Z = EdgerunnersEncounterJournalAndDebug.ProbeGroundZ(self, x, y, approxZ);
    pos.W = 1.0;
    return pos;
  }

  public static func SpawnWaveUnitAtOffset(self: ref<EdgerunnersEncounterSystem>, recordID: TweakDBID, origin: Vector4, fwd: Vector4, right: Vector4, fwdDist: Float, rightDist: Float) -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(self.GetGameInstance());
    if !IsDefined(pss) {
      return;
    }
    let spawnPos: Vector4 = EdgerunnersEncounterJournalAndDebug.OffsetGroundPos(self, origin, fwd, right, fwdDist, rightDist);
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
      ArrayPush(self.m_pendingWaveRequests, pending);
    }
  }

  public static func OffsetGroundPos(self: ref<EdgerunnersEncounterSystem>, origin: Vector4, fwd: Vector4, right: Vector4, fwdDist: Float, rightDist: Float) -> Vector4 {
    let pos: Vector4;
    pos.X = origin.X + fwd.X * fwdDist + right.X * rightDist;
    pos.Y = origin.Y + fwd.Y * fwdDist + right.Y * rightDist;
    pos.Z = EdgerunnersEncounterJournalAndDebug.ProbeGroundZ(self, pos.X, pos.Y, origin.Z);
    pos.W = 1.0;
    return pos;
  }

  public static func ResolveWaveRecord(self: ref<EdgerunnersEncounterSystem>, customID: TweakDBID, fallbackID: TweakDBID) -> TweakDBID {
    if IsDefined(TweakDBInterface.GetCharacterRecord(customID)) {
      return customID;
    }
    return fallbackID;
  }

  public static func ProbeGroundZ(self: ref<EdgerunnersEncounterSystem>, x: Float, y: Float, fallbackZ: Float) -> Float {
    let sqs: ref<SpatialQueriesSystem> = GameInstance.GetSpatialQueriesSystem(self.GetGameInstance());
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

  public static func ProbeBoundedGroundZ(self: ref<EdgerunnersEncounterSystem>, x: Float, y: Float, fallbackZ: Float) -> Float {
    let sqs: ref<SpatialQueriesSystem> = GameInstance.GetSpatialQueriesSystem(self.GetGameInstance());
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

  public static func CountAliveWaveEnemies(self: ref<EdgerunnersEncounterSystem>) -> Int32 {
    let count: Int32 = 0;
    let i: Int32 = 0;
    while i < ArraySize(self.m_waveEnemies) {
      let e: ref<EdgerunnersWaveEnemy> = self.m_waveEnemies[i];
      if IsDefined(e) && IsDefined(e.puppet) && !e.puppet.IsDead() && !ScriptedPuppet.IsDefeated(e.puppet) {
        count += 1;
      }
      i += 1;
    }
    return count;
  }

  public static func GetFirstAliveWaveEnemyPuppet(self: ref<EdgerunnersEncounterSystem>) -> ref<NPCPuppet> {
    let i: Int32 = 0;
    while i < ArraySize(self.m_waveEnemies) {
      let e: ref<EdgerunnersWaveEnemy> = self.m_waveEnemies[i];
      if IsDefined(e) && IsDefined(e.puppet) && e.puppet.IsAttached() && !e.puppet.IsDead() && !ScriptedPuppet.IsDefeated(e.puppet) {
        return e.puppet;
      }
      i += 1;
    }
    return null;
  }

  public static func DespawnWaveEnemies(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(self.GetGameInstance());
    let i: Int32 = 0;
    while i < ArraySize(self.m_pendingWaveRequests) {
      if IsDefined(pss) && IsDefined(self.m_pendingWaveRequests[i]) {
        pss.CancelSpawnRequest(self.m_pendingWaveRequests[i].requestID);
      }
      i += 1;
    }
    ArrayClear(self.m_pendingWaveRequests);

    let j: Int32 = 0;
    while j < ArraySize(self.m_waveEnemies) {
      let e: ref<EdgerunnersWaveEnemy> = self.m_waveEnemies[j];
      if IsDefined(pss) && IsDefined(e) && EntityID.IsDefined(e.entityID) {
        pss.RequestDespawn(e.entityID);
      }
      j += 1;
    }
    ArrayClear(self.m_waveEnemies);
  }

  public static func RegisterExitMappin(self: ref<EdgerunnersEncounterSystem>) -> Void {
    EdgerunnersEncounterJournalAndDebug.UnregisterExitMappin(self);
    if !self.m_hasExitPos {
      return;
    }
    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(self.GetGameInstance());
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

    self.m_exitMappinID = ms.RegisterMappin(data, self.m_exitZonePos);
    self.m_hasExitMappin = true;
  }

  public static func UnregisterExitMappin(self: ref<EdgerunnersEncounterSystem>) -> Void {
    if self.m_hasExitMappin {
      let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(self.GetGameInstance());
      if IsDefined(ms) {
        ms.UnregisterMappin(self.m_exitMappinID);
      }
      self.m_hasExitMappin = false;
    }
  }

  public static func RegisterOptionalLootMappin(self: ref<EdgerunnersEncounterSystem>) -> Void {
    EdgerunnersEncounterJournalAndDebug.UnregisterOptionalLootMappin(self);
    if !self.m_hasContainerPos || !EdgerunnersConfig.ShowTempImmunoblockerMarker() || EdgerunnersEncounterJournalAndDebug.HasNativeJournalPinPositionForObjective(self, "03_badlands_extract") {
      return;
    }
    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(self.GetGameInstance());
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

    self.m_optionalLootMappinID = ms.RegisterMappin(data, self.m_containerPos);
    self.m_hasOptionalLootMappin = true;
  }

  public static func UnregisterOptionalLootMappin(self: ref<EdgerunnersEncounterSystem>) -> Void {
    if self.m_hasOptionalLootMappin {
      let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(self.GetGameInstance());
      if IsDefined(ms) {
        ms.UnregisterMappin(self.m_optionalLootMappinID);
      }
      self.m_hasOptionalLootMappin = false;
    }
  }

  public static func RegisterActWaypointMappin(self: ref<EdgerunnersEncounterSystem>, kind: Int32, caption: String, pos: Vector4) -> Void {
    EdgerunnersEncounterJournalAndDebug.UnregisterActWaypointMappin(self);
    if EdgerunnersEncounterJournalAndDebug.HasActiveNativeJournalPinPosition(self) {
      return;
    }
    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(self.GetGameInstance());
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

    self.m_actWaypointMappinID = ms.RegisterMappin(data, pos);
    self.m_hasActWaypointMappin = true;
    self.m_actWaypointKind = kind;
  }

  public static func UnregisterActWaypointMappin(self: ref<EdgerunnersEncounterSystem>) -> Void {
    if self.m_hasActWaypointMappin {
      let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(self.GetGameInstance());
      if IsDefined(ms) {
        ms.UnregisterMappin(self.m_actWaypointMappinID);
      }
      self.m_hasActWaypointMappin = false;
    }
    self.m_actWaypointKind = 0;
  }

  public static func ApplyLimiterOverrideBuffs(self: ref<EdgerunnersEncounterSystem>, player: ref<GameObject>, david: ref<NPCPuppet>) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let ss: ref<StatsSystem> = GameInstance.GetStatsSystem(gi);
    if !IsDefined(ss) {
      return;
    }

    if !self.m_overrideBuffActive && IsDefined(player) {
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

      ArrayPush(self.m_overridePlayerMods, mBoss);
      ArrayPush(self.m_overridePlayerMods, mCritC);
      ArrayPush(self.m_overridePlayerMods, mCritD);
      ArrayPush(self.m_overridePlayerMods, mQhCd);
      ArrayPush(self.m_overridePlayerMods, mArmor);
      self.m_overrideBuffActive = true;

      let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
      if IsDefined(fb) {
        fb.ShowOnscreenMessage("Apex Counter-ICE active — Cyberskeleton stabilized", 4.5);
      }
    }

    if IsDefined(david) && !david.IsDead() && ArraySize(self.m_overrideDavidMods) == 0 {
      let dEntID: EntityID = david.GetEntityID();
      let dStatsID: StatsObjectID = Cast<StatsObjectID>(dEntID);
      let mNpcDmg: ref<gameStatModifierData> = RPGManager.CreateStatModifier(gamedataStatType.NPCDamage, gameStatModifierType.Multiplier, 1.35);
      let mDArmor: ref<gameStatModifierData> = RPGManager.CreateStatModifier(gamedataStatType.Armor, gameStatModifierType.Additive, 300.0);
      ss.AddModifier(dStatsID, mNpcDmg);
      ss.AddModifier(dStatsID, mDArmor);
      ArrayPush(self.m_overrideDavidMods, mNpcDmg);
      ArrayPush(self.m_overrideDavidMods, mDArmor);
      self.m_overrideDavidEntityID = dEntID;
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

  public static func RemoveLimiterOverrideBuffs(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let ss: ref<StatsSystem> = GameInstance.GetStatsSystem(gi);
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);

    if IsDefined(ss) && IsDefined(player) && ArraySize(self.m_overridePlayerMods) > 0 {
      let pStatsID: StatsObjectID = Cast<StatsObjectID>(player.GetEntityID());
      let i: Int32 = 0;
      while i < ArraySize(self.m_overridePlayerMods) {
        ss.RemoveModifier(pStatsID, self.m_overridePlayerMods[i]);
        i += 1;
      }
    }
    ArrayClear(self.m_overridePlayerMods);

    if IsDefined(ss) && EntityID.IsDefined(self.m_overrideDavidEntityID) && ArraySize(self.m_overrideDavidMods) > 0 {
      let dStatsID: StatsObjectID = Cast<StatsObjectID>(self.m_overrideDavidEntityID);
      let j: Int32 = 0;
      while j < ArraySize(self.m_overrideDavidMods) {
        ss.RemoveModifier(dStatsID, self.m_overrideDavidMods[j]);
        j += 1;
      }
    }
    ArrayClear(self.m_overrideDavidMods);
    let emptyID: EntityID;
    self.m_overrideDavidEntityID = emptyID;
    self.m_overrideBuffActive = false;
  }

  public static func IsNativeJournalLoaded(self: ref<EdgerunnersEncounterSystem>) -> Bool {
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(self.GetGameInstance());
    if !IsDefined(jm) {
      return false;
    }
    return IsDefined(jm.GetEntryByString("quests/side_quest/edgerunners_2076", "gameJournalQuest"));
  }

  public static func TryGetExpectedObjectiveAnchor(self: ref<EdgerunnersEncounterSystem>, objId: String, out expectedPos: Vector4) -> Bool {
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

  public static func IsResolvedPinPosValid(self: ref<EdgerunnersEncounterSystem>, objId: String, pos: Vector4) -> Bool {
    if AbsF(pos.X) <= 50.0 && AbsF(pos.Y) <= 50.0 {
      return false;
    }
    let expectedPos: Vector4;
    if EdgerunnersEncounterJournalAndDebug.TryGetExpectedObjectiveAnchor(self, objId, expectedPos) {
      return Vector4.Distance2D(pos, expectedPos) <= 50.0;
    }
    return true;
  }

  public static func TryPinObjectiveToExactPosition(self: ref<EdgerunnersEncounterSystem>, jm: ref<JournalManager>, ms: ref<MappinSystem>, phasePath: String, objPath: String, targetPos: Vector4) -> Bool {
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

  public static func SyncAllActiveNativeQuestMappinPositions(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let gi: GameInstance = self.GetGameInstance();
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

    EdgerunnersEncounterJournalAndDebug.TryPinObjectiveToExactPosition(self, jm, ms, mainPhase, s"\(mainPhase)/01_talk_kiwi", EdgerunnersConfig.AfterlifeFrontEntrancePosition());
    EdgerunnersEncounterJournalAndDebug.TryPinObjectiveToExactPosition(self, jm, ms, mainPhase, s"\(mainPhase)/01b_scav_test", EdgerunnersConfig.WatsonScavAmbushAnchorPosition());
    EdgerunnersEncounterJournalAndDebug.TryPinObjectiveToExactPosition(self, jm, ms, mainPhase, s"\(mainPhase)/02_badlands_honeypot", EdgerunnersConfig.BadlandsSpawnPosition());
    EdgerunnersEncounterJournalAndDebug.TryPinObjectiveToExactPosition(self, jm, ms, mainPhase, s"\(mainPhase)/03_badlands_extract", EdgerunnersConfig.BadlandsContainerPosition());
    EdgerunnersEncounterJournalAndDebug.TryPinObjectiveToExactPosition(self, jm, ms, mainPhase, s"\(mainPhase)/03b_save_kiwi", EdgerunnersConfig.BadlandsGasStationDumpsterPosition());
    EdgerunnersEncounterJournalAndDebug.TryPinObjectiveToExactPosition(self, jm, ms, mainPhase, s"\(mainPhase)/04_corpo_plaza", EdgerunnersConfig.CorpoPlazaCenterPosition());
    EdgerunnersEncounterJournalAndDebug.TryPinObjectiveToExactPosition(self, jm, ms, mainPhase, s"\(mainPhase)/04b_meet_hanako_embers", embersPos);
    EdgerunnersEncounterJournalAndDebug.TryPinObjectiveToExactPosition(self, jm, ms, mainPhase, s"\(mainPhase)/04c_arasaka_distraction", arasakaPos);
    EdgerunnersEncounterJournalAndDebug.TryPinObjectiveToExactPosition(self, jm, ms, mainPhase, s"\(mainPhase)/04d_finish_faraday", EdgerunnersConfig.CorpoPlazaFaradaySpawnPosition());

    let ozPhase: String = "quests/side_quest/edgerunners_ozob_hangout/phase_hangout";
    let h10Pos: Vector4 = EdgerunnersConfig.PlayerApartmentAnchorPosition(0);
    EdgerunnersEncounterJournalAndDebug.TryPinObjectiveToExactPosition(self, jm, ms, ozPhase, s"\(ozPhase)/01_head_to_apartment", h10Pos);
    EdgerunnersEncounterJournalAndDebug.TryPinObjectiveToExactPosition(self, jm, ms, ozPhase, s"\(ozPhase)/02_hangout_ozob", h10Pos);

    let q115Phase: String = "quests/meta/02_sickness/q115";
    EdgerunnersEncounterJournalAndDebug.TryPinObjectiveToExactPosition(self, jm, ms, q115Phase, s"\(q115Phase)/02b_storm_arasaka_tower", arasakaPos);
  }

  public static func HasNativeJournalPinPositionForObjective(self: ref<EdgerunnersEncounterSystem>, objId: String) -> Bool {
    let gi: GameInstance = self.GetGameInstance();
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
        if EdgerunnersEncounterJournalAndDebug.IsResolvedPinPosValid(self, objId, lp) {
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
      if EdgerunnersEncounterJournalAndDebug.IsResolvedPinPosValid(self, objId, p0v) {
        return true;
      }
    }
    return false;
  }

  public static func HasActiveNativeJournalPinPosition(self: ref<EdgerunnersEncounterSystem>) -> Bool {
    let gi: GameInstance = self.GetGameInstance();
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(gi);
    if !IsDefined(jm) || !IsDefined(ms) {
      return false;
    }
    let tracked: wref<JournalEntry> = jm.GetTrackedEntry();
    if IsDefined(tracked) && EdgerunnersEncounterJournalAndDebug.IsEdgerunnersJournalEntry(self, jm, tracked) {
      let trackedId: String = tracked.GetId();
      let parentPhase: wref<JournalEntry> = jm.GetParentEntry(tracked);
      if IsDefined(parentPhase) {
        let pinObj: wref<IMappin> = ms.GetMappinFromObjective(parentPhase, tracked);
        if IsDefined(pinObj) {
          let lp: Vector4 = pinObj.GetWorldPosition();
          if EdgerunnersEncounterJournalAndDebug.IsResolvedPinPosValid(self, trackedId, lp) {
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
        if EdgerunnersEncounterJournalAndDebug.IsResolvedPinPosValid(self, trackedId, p0v) {
          return true;
        }
      }
    }
    return false;
  }

  public static func HasActWaypointMappinNow(self: ref<EdgerunnersEncounterSystem>) -> Bool {
    return self.m_hasActWaypointMappin;
  }

  public static func ActivateEdgerunnersJournalQuest(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let gi: GameInstance = self.GetGameInstance();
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

  public static func GetMapPinIdForObjective(self: ref<EdgerunnersEncounterSystem>, objId: String) -> String {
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

  public static func SetJournalObjectiveState(self: ref<EdgerunnersEncounterSystem>, jm: ref<JournalManager>, objId: String, targetState: gameJournalEntryState, trackIfActive: Bool, opt pinActiveOverride: Int32) -> Void {
    let path: String = s"quests/side_quest/edgerunners_2076/phase_main/\(objId)";
    let entry: wref<JournalEntry> = jm.GetEntryByString(path, "gameJournalQuestObjective");
    if !IsDefined(entry) {
      return;
    }
    if !Equals(jm.GetEntryState(entry), targetState) {
      jm.ChangeEntryState(path, "gameJournalQuestObjective", targetState, JournalNotifyOption.DoNotNotify);
    }
    let pinId: String = EdgerunnersEncounterJournalAndDebug.GetMapPinIdForObjective(self, objId);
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
          let msPin: ref<MappinSystem> = GameInstance.GetMappinSystem(self.GetGameInstance());
          let pinHash: Uint32 = Cast<Uint32>(jm.GetEntryHash(pinEntry));
          let tmpPos: Vector3;
          if IsDefined(msPin) && !msPin.GetQuestMappinPosition(pinHash, tmpPos) && !ArrayContains(self.m_bouncedJournalPinHashes, pinHash) {
            ArrayPush(self.m_bouncedJournalPinHashes, pinHash);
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

  public static func SyncEdgerunnersJournalStage(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    if !IsDefined(qs) || !IsDefined(jm) {
      return;
    }
    // Suppress vanilla mq049 (Over the Edge) POI '?' mappin when mq049 has not started.
    if qs.GetFact(n"mq049_started") == 0 {
      EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "points_of_interest/minor_quests/mq049_edgerunners", "gameJournalPointOfInterestMappin");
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
      || self.m_badlandsWave > 0
      || self.m_corpoPlazaActive
      || self.m_afterlifeKiwiSpawned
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
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "03b_save_kiwi", gameJournalEntryState.Failed, false);
    } else if kiwiSaved == 1 || kiwiDecided {
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "03b_save_kiwi", gameJournalEntryState.Succeeded, false);
    } else if kiwiGasActive == 1 && !plazaComplete {
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "03b_save_kiwi", gameJournalEntryState.Active, false);
    } else {
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "03b_save_kiwi", gameJournalEntryState.Inactive, false);
    }

    if questFailed == 1 {
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "01_talk_kiwi", gameJournalEntryState.Succeeded, false);
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "01b_scav_test", gameJournalEntryState.Inactive, false);
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "02_badlands_honeypot", gameJournalEntryState.Succeeded, false);
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "03_badlands_extract", gameJournalEntryState.Failed, false);
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "04b_meet_hanako_embers", gameJournalEntryState.Inactive, false);
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "04c_arasaka_distraction", gameJournalEntryState.Inactive, false);
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "04d_finish_faraday", gameJournalEntryState.Inactive, false);
      if !Equals(jm.GetEntryState(quest), gameJournalEntryState.Failed) {
        jm.ChangeEntryState("quests/side_quest/edgerunners_2076", "gameJournalQuest", gameJournalEntryState.Failed, JournalNotifyOption.Notify);
      }
      return;
    }

    if plazaComplete {
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "01_talk_kiwi", gameJournalEntryState.Succeeded, false);
      if scavTestDone == 1 {
        EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "01b_scav_test", gameJournalEntryState.Succeeded, false);
      } else {
        EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "01b_scav_test", gameJournalEntryState.Inactive, false);
      }
      if honeypot == 1 || gauntletCleared == 1 {
        EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "02_badlands_honeypot", gameJournalEntryState.Succeeded, false);
      }
      if badlandsDone || overridePickedUp == 1 {
        EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "03_badlands_extract", gameJournalEntryState.Succeeded, false);
      } else {
        EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "03_badlands_extract", gameJournalEntryState.Inactive, false);
      }
      if davidDead == 1 && smasherDefeated == 0 {
        EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "04_corpo_plaza", gameJournalEntryState.Failed, false, -1);
      } else {
        EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "04_corpo_plaza", gameJournalEntryState.Succeeded, false);
      }
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "04b_meet_hanako_embers", gameJournalEntryState.Inactive, false);
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "04c_arasaka_distraction", gameJournalEntryState.Inactive, false);
      if faradayKilled == 1 {
        EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "04d_finish_faraday", gameJournalEntryState.Succeeded, false, -1);
      } else if faradayEscaped == 1 {
        EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "04d_finish_faraday", gameJournalEntryState.Failed, false, -1);
      } else if self.m_faradayEvacState > 0 {
        EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "04d_finish_faraday", gameJournalEntryState.Active, false, -1);
      } else {
        EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "04d_finish_faraday", gameJournalEntryState.Inactive, false);
      }
      if kiwiOpen {
        EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "03b_save_kiwi", gameJournalEntryState.Inactive, false);
        EdgerunnersEncounterJournalAndDebug.UnregisterGasStationKiwiMappin(self);
        qs.SetFact(EdgerunnersFacts.KiwiGasStationActive(), 0);
        qs.SetFact(EdgerunnersFacts.KiwiCountdownActive(), 0);
        qs.SetFact(EdgerunnersFacts.KiwiSecondsLeft(), 0);
        let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(self.GetGameInstance());
        if IsDefined(stateSys) {
          stateSys.CancelKiwiCountdownTimer();
        }
      }
      let justSucceeded: Bool = !Equals(jm.GetEntryState(quest), gameJournalEntryState.Succeeded);
      if justSucceeded {
        jm.ChangeEntryState("quests/side_quest/edgerunners_2076", "gameJournalQuest", gameJournalEntryState.Succeeded, JournalNotifyOption.Notify);
      }
      EdgerunnersEncounterMotelAndEndgame.ArmEndgameChoiceAfterCompletion(self, justSucceeded);
      return;
    }

    if davidDead == 1 && smasherAttempted == 0 {
      if honeypot == 0 && kiwiFailed == 0 {
        EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "01_talk_kiwi", gameJournalEntryState.Failed, false, -1);
        EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "02_badlands_honeypot", gameJournalEntryState.Inactive, false);
        EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "03_badlands_extract", gameJournalEntryState.Inactive, false);
        EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "04_corpo_plaza", gameJournalEntryState.Failed, false, -1);
        EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "04b_meet_hanako_embers", gameJournalEntryState.Inactive, false);
        if !Equals(jm.GetEntryState(quest), gameJournalEntryState.Failed) {
          jm.ChangeEntryState("quests/side_quest/edgerunners_2076", "gameJournalQuest", gameJournalEntryState.Failed, JournalNotifyOption.Notify);
        }
        EdgerunnersEncounterJournalAndDebug.RestoreNocturneOp55N1(self);
        return;
      }
      let immunoPinMode2: Int32 = EdgerunnersConfig.ShowTempImmunoblockerMarker() ? 0 : -1;
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "01_talk_kiwi", gameJournalEntryState.Succeeded, false);
      if honeypot == 1 || gauntletCleared == 1 {
        EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "02_badlands_honeypot", gameJournalEntryState.Succeeded, false);
      }
      if gauntletCleared == 1 || overridePickedUp == 1 {
        let immunoState2: gameJournalEntryState = overridePickedUp == 1
          ? gameJournalEntryState.Succeeded
          : gameJournalEntryState.Active;
        EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "03_badlands_extract", immunoState2, !kiwiOpen && immunoOpen && shouldTrack, immunoPinMode2);
      } else {
        EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "03_badlands_extract", gameJournalEntryState.Inactive, false);
      }
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "04_corpo_plaza", gameJournalEntryState.Failed, false, -1);
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "04b_meet_hanako_embers", gameJournalEntryState.Inactive, false);
      if hasOpenLooseEnds {
        if !Equals(jm.GetEntryState(quest), gameJournalEntryState.Active) {
          jm.ChangeEntryState("quests/side_quest/edgerunners_2076", "gameJournalQuest", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
        }
        if kiwiOpen {
          EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "03b_save_kiwi", gameJournalEntryState.Active, shouldTrack);
        }
        EdgerunnersEncounterMotelAndEndgame.ArmEndgameChoiceAfterCompletion(self, false);
      } else {
        let justSucceeded2: Bool = !Equals(jm.GetEntryState(quest), gameJournalEntryState.Succeeded);
        if justSucceeded2 {
          jm.ChangeEntryState("quests/side_quest/edgerunners_2076", "gameJournalQuest", gameJournalEntryState.Succeeded, JournalNotifyOption.Notify);
        }
        EdgerunnersEncounterMotelAndEndgame.ArmEndgameChoiceAfterCompletion(self, justSucceeded2);
      }
      return;
    }

    if !Equals(jm.GetEntryState(quest), gameJournalEntryState.Active) {
      jm.ChangeEntryState("quests/side_quest/edgerunners_2076", "gameJournalQuest", gameJournalEntryState.Active, JournalNotifyOption.Notify);
    }

    let fourObjArmed: Bool = kiwiApologySent == 1 || gauntletCleared == 1 || kiwiGasActive == 1 || extOutcome > 0 || self.m_badlandsWave > 0;
    if fourObjArmed {
      let plazaPinMode: Int32 = self.m_corpoPlazaActive ? -1 : 0;
      let immunoPinMode: Int32 = EdgerunnersConfig.ShowTempImmunoblockerMarker() ? 0 : -1;
      let immunoState: gameJournalEntryState = overridePickedUp == 1
        ? gameJournalEntryState.Succeeded
        : gameJournalEntryState.Active;
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "01_talk_kiwi", gameJournalEntryState.Succeeded, false);
      if scavTestDone == 1 {
        EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "01b_scav_test", gameJournalEntryState.Succeeded, false);
      } else {
        EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "01b_scav_test", gameJournalEntryState.Inactive, false);
      }
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "02_badlands_honeypot", gameJournalEntryState.Inactive, false);
      if kiwiDead == 1 {
        EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "03b_save_kiwi", gameJournalEntryState.Failed, false);
      } else if kiwiSaved == 1 || kiwiDecided {
        EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "03b_save_kiwi", gameJournalEntryState.Succeeded, false);
      } else {
        EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "03b_save_kiwi", gameJournalEntryState.Active, false);
      }
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "03_badlands_extract", immunoState, false, immunoPinMode);
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "04_corpo_plaza", gameJournalEntryState.Active, shouldTrack, plazaPinMode);
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "04b_meet_hanako_embers", gameJournalEntryState.Active, false);
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "04c_arasaka_distraction", gameJournalEntryState.Active, false);
      let faradayPinMode: Int32 = self.m_faradayEvacState > 0 ? -1 : 0;
      if faradayKilled == 1 {
        EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "04d_finish_faraday", gameJournalEntryState.Succeeded, false, -1);
      } else if faradayEscaped == 1 {
        EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "04d_finish_faraday", gameJournalEntryState.Failed, false, -1);
      } else {
        EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "04d_finish_faraday", gameJournalEntryState.Active, false, faradayPinMode);
      }
      EdgerunnersEncounterJournalAndDebug.SyncAllActiveNativeQuestMappinPositions(self);
      if self.m_hasActWaypointMappin && EdgerunnersEncounterJournalAndDebug.HasActiveNativeJournalPinPosition(self) {
        EdgerunnersEncounterJournalAndDebug.UnregisterActWaypointMappin(self);
      }
      return;
    }

    if postTestWait == 1 {
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "01_talk_kiwi", gameJournalEntryState.Succeeded, false);
      if scavTestDone == 1 {
        EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "01b_scav_test", gameJournalEntryState.Succeeded, false);
      } else {
        EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "01b_scav_test", gameJournalEntryState.Inactive, false);
      }
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "02_badlands_honeypot", gameJournalEntryState.Inactive, false);
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "03_badlands_extract", gameJournalEntryState.Inactive, false);
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "04_corpo_plaza", gameJournalEntryState.Inactive, false);
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "04b_meet_hanako_embers", gameJournalEntryState.Inactive, false);
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "04c_arasaka_distraction", gameJournalEntryState.Inactive, false);
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "04d_finish_faraday", gameJournalEntryState.Inactive, false);
      return;
    }

    if self.m_corpoPlazaActive || badlandsDone || kiwiFailed == 1 {
      let plazaPinMode2: Int32 = self.m_corpoPlazaActive ? -1 : 0;
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "01_talk_kiwi", gameJournalEntryState.Succeeded, false);
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "01b_scav_test", gameJournalEntryState.Inactive, false);
      if honeypot == 1 {
        EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "02_badlands_honeypot", gameJournalEntryState.Succeeded, false);
      }
      if badlandsDone {
        EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "03_badlands_extract", gameJournalEntryState.Succeeded, false);
      }
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "04_corpo_plaza", gameJournalEntryState.Active, shouldTrack, plazaPinMode2);
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "04b_meet_hanako_embers", gameJournalEntryState.Active, false);
      EdgerunnersEncounterJournalAndDebug.SyncAllActiveNativeQuestMappinPositions(self);
      if self.m_hasActWaypointMappin && EdgerunnersEncounterJournalAndDebug.HasActiveNativeJournalPinPosition(self) {
        EdgerunnersEncounterJournalAndDebug.UnregisterActWaypointMappin(self);
      }
      return;
    }

    if honeypot == 1 && scavTestDone == 0 {
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "01_talk_kiwi", gameJournalEntryState.Succeeded, false);
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "01b_scav_test", gameJournalEntryState.Active, shouldTrack);
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "02_badlands_honeypot", gameJournalEntryState.Inactive, false);
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "03_badlands_extract", gameJournalEntryState.Inactive, false);
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "04_corpo_plaza", gameJournalEntryState.Inactive, false);
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "04b_meet_hanako_embers", gameJournalEntryState.Inactive, false);
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "04c_arasaka_distraction", gameJournalEntryState.Inactive, false);
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "04d_finish_faraday", gameJournalEntryState.Inactive, false);
      EdgerunnersEncounterJournalAndDebug.SyncAllActiveNativeQuestMappinPositions(self);
      if self.m_hasActWaypointMappin && EdgerunnersEncounterJournalAndDebug.HasActiveNativeJournalPinPosition(self) {
        EdgerunnersEncounterJournalAndDebug.UnregisterActWaypointMappin(self);
      }
      return;
    }

    let kiwiPinMode: Int32 = EdgerunnersEncounterJournalAndDebug.IsPlayerInAfterlife(self) ? -1 : 0;
    EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "01_talk_kiwi", gameJournalEntryState.Active, shouldTrack, kiwiPinMode);
    EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "02_badlands_honeypot", gameJournalEntryState.Inactive, false);
    EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "03_badlands_extract", gameJournalEntryState.Inactive, false);
    EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "03b_save_kiwi", gameJournalEntryState.Inactive, false);
    EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "04_corpo_plaza", gameJournalEntryState.Inactive, false);
    EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "04b_meet_hanako_embers", gameJournalEntryState.Inactive, false);
    EdgerunnersEncounterJournalAndDebug.SyncAllActiveNativeQuestMappinPositions(self);
    if self.m_hasActWaypointMappin && EdgerunnersEncounterJournalAndDebug.HasActiveNativeJournalPinPosition(self) {
      EdgerunnersEncounterJournalAndDebug.UnregisterActWaypointMappin(self);
    }
  }

  public static func ResetJournalEntryInactive(self: ref<EdgerunnersEncounterSystem>, jm: ref<JournalManager>, path: String, typeName: String) -> Void {
    let entry: wref<JournalEntry> = jm.GetEntryByString(path, typeName);
    if IsDefined(entry) {
      jm.SetEntryVisited(entry, false);
      jm.ChangeEntryState(path, typeName, gameJournalEntryState.Inactive, JournalNotifyOption.DoNotNotify);
    }
  }

  public static func ResetEdgerunnersJournalQuest(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(self.GetGameInstance());
    if !IsDefined(jm) {
      return;
    }
    let quest: wref<JournalEntry> = jm.GetEntryByString("quests/side_quest/edgerunners_2076", "gameJournalQuest");
    if IsDefined(quest) {
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "01_talk_kiwi", gameJournalEntryState.Inactive, false);
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "01b_scav_test", gameJournalEntryState.Inactive, false);
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "02_badlands_honeypot", gameJournalEntryState.Inactive, false);
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "03_badlands_extract", gameJournalEntryState.Inactive, false);
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "03b_save_kiwi", gameJournalEntryState.Inactive, false);
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "04_corpo_plaza", gameJournalEntryState.Inactive, false);
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "04b_meet_hanako_embers", gameJournalEntryState.Inactive, false);
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "04c_arasaka_distraction", gameJournalEntryState.Inactive, false);
      EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "04d_finish_faraday", gameJournalEntryState.Inactive, false);
      jm.ChangeEntryState("quests/side_quest/edgerunners_2076/phase_main", "gameJournalQuestPhase", gameJournalEntryState.Inactive, JournalNotifyOption.DoNotNotify);
      jm.ChangeEntryState("quests/side_quest/edgerunners_2076", "gameJournalQuest", gameJournalEntryState.Inactive, JournalNotifyOption.DoNotNotify);
    }
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/edgerunners_faraday/faraday_blackmail/ch_faraday_reply/reply_think", "gameJournalPhoneChoiceEntry");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/edgerunners_faraday/faraday_blackmail/ch_faraday_reply/reply_no_choice", "gameJournalPhoneChoiceEntry");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/edgerunners_faraday/faraday_blackmail/ch_faraday_reply/reply_block", "gameJournalPhoneChoiceEntry");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/edgerunners_faraday/faraday_blackmail/ch_faraday_reply", "gameJournalPhoneChoiceGroup");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/edgerunners_faraday/faraday_blackmail/msg_faraday_threat", "gameJournalPhoneMessage");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/edgerunners_faraday/faraday_blackmail", "gameJournalPhoneConversation");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/edgerunners_faraday", "gameJournalContact");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/edgerunners_falco/falco_loose_ends/msg_falco_vik_wakeup", "gameJournalPhoneMessage");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/edgerunners_falco/falco_loose_ends/msg_falco_david_lost", "gameJournalPhoneMessage");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/edgerunners_falco/falco_loose_ends", "gameJournalPhoneConversation");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/edgerunners_falco", "gameJournalContact");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/edgerunners_kiwi/kiwi_thread/msg_kiwi_gas_sos", "gameJournalPhoneMessage");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/edgerunners_kiwi/kiwi_thread/msg_kiwi_saved_thanks", "gameJournalPhoneMessage");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/edgerunners_kiwi/kiwi_thread/msg_kiwi_apology_sos", "gameJournalPhoneMessage");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/edgerunners_kiwi/kiwi_thread/msg_kiwi_room102_charged", "gameJournalPhoneMessage");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/edgerunners_kiwi/kiwi_thread/msg_kiwi_room102_pity", "gameJournalPhoneMessage");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/edgerunners_kiwi/kiwi_thread", "gameJournalPhoneConversation");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/edgerunners_kiwi", "gameJournalContact");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "quests/meta/02_sickness/q115/02b_storm_arasaka_tower/pin_storm_arasaka_tower", "gameJournalQuestMultiMapPin");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "quests/meta/02_sickness/q115/02b_storm_arasaka_tower", "gameJournalQuestObjective");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/regina_jones/edgerunners_maine_psycho/msg_regina_maine_brief", "gameJournalPhoneMessage");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/regina_jones/edgerunners_maine_psycho/msg_regina_maine_peaceful", "gameJournalPhoneMessage");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/regina_jones/edgerunners_maine_psycho/msg_regina_maine_lethal", "gameJournalPhoneMessage");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/regina_jones/edgerunners_maine_psycho/msg_regina_maine_abandoned", "gameJournalPhoneMessage");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/regina_jones/edgerunners_maine_psycho", "gameJournalPhoneConversation");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/regina_jones/edgerunners_lucy_japantown/ch_regina_lucy_reply/reply_regina_lucy_not_psycho", "gameJournalPhoneChoiceEntry");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/regina_jones/edgerunners_lucy_japantown/ch_regina_lucy_reply", "gameJournalPhoneChoiceGroup");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/regina_jones/edgerunners_lucy_japantown/msg_regina_lucy_pin", "gameJournalPhoneMessage");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/regina_jones/edgerunners_lucy_japantown/msg_regina_lucy_checkin", "gameJournalPhoneMessage");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/regina_jones/edgerunners_lucy_japantown/msg_regina_lucy_closed", "gameJournalPhoneMessage");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/regina_jones/edgerunners_lucy_japantown/msg_regina_lucy_killed", "gameJournalPhoneMessage");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/regina_jones/edgerunners_lucy_japantown", "gameJournalPhoneConversation");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/regina_jones/edgerunners_rebecca_allfoods/ch_regina_allfoods_reply/reply_regina_rebecca_not_psycho", "gameJournalPhoneChoiceEntry");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/regina_jones/edgerunners_rebecca_allfoods/ch_regina_allfoods_reply", "gameJournalPhoneChoiceGroup");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/regina_jones/edgerunners_rebecca_allfoods/msg_regina_allfoods_pin", "gameJournalPhoneMessage");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/regina_jones/edgerunners_rebecca_allfoods/msg_regina_allfoods_checkin", "gameJournalPhoneMessage");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/regina_jones/edgerunners_rebecca_allfoods/msg_regina_allfoods_closed", "gameJournalPhoneMessage");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/regina_jones/edgerunners_rebecca_allfoods/msg_regina_allfoods_killed", "gameJournalPhoneMessage");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/regina_jones/edgerunners_rebecca_allfoods/msg_regina_allfoods_lucy_warning", "gameJournalPhoneMessage");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/regina_jones/edgerunners_rebecca_allfoods", "gameJournalPhoneConversation");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/regina_jones/edgerunners_construction_ncpd/msg_regina_ncpd_alert", "gameJournalPhoneMessage");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/regina_jones/edgerunners_construction_ncpd/msg_regina_ncpd_alert_no_rebecca", "gameJournalPhoneMessage");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/regina_jones/edgerunners_construction_ncpd", "gameJournalPhoneConversation");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/panam/edgerunners_panam_badlands/msg_panam_badlands_drinks", "gameJournalPhoneMessage");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/panam/edgerunners_panam_badlands", "gameJournalPhoneConversation");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "quests/side_quest/edgerunners_ozob_hangout/phase_hangout/01_head_to_apartment/pin_ozob_head_to_apt", "gameJournalQuestMultiMapPin");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "quests/side_quest/edgerunners_ozob_hangout/phase_hangout/01_head_to_apartment", "gameJournalQuestObjective");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "quests/side_quest/edgerunners_ozob_hangout/phase_hangout/02_hangout_ozob/pin_ozob_hangout", "gameJournalQuestMultiMapPin");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "quests/side_quest/edgerunners_ozob_hangout/phase_hangout/02_hangout_ozob", "gameJournalQuestObjective");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "quests/side_quest/edgerunners_ozob_hangout/phase_hangout", "gameJournalQuestPhase");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "quests/side_quest/edgerunners_ozob_hangout", "gameJournalQuest");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/ozob/edgerunners_ozob_romance/ch_ozob_invite_reply/reply_ozob_come_over", "gameJournalPhoneChoiceEntry");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/ozob/edgerunners_ozob_romance/ch_ozob_invite_reply/reply_ozob_not_now", "gameJournalPhoneChoiceEntry");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/ozob/edgerunners_ozob_romance/ch_ozob_invite_reply", "gameJournalPhoneChoiceGroup");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/ozob/edgerunners_ozob_romance/msg_ozob_invite", "gameJournalPhoneMessage");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/ozob/edgerunners_ozob_romance/msg_ozob_on_my_way", "gameJournalPhoneMessage");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/ozob/edgerunners_ozob_romance/msg_ozob_raincheck", "gameJournalPhoneMessage");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/ozob/edgerunners_ozob_romance/msg_ozob_followup", "gameJournalPhoneMessage");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/ozob/edgerunners_ozob_romance", "gameJournalPhoneConversation");
  }

  public static func ProbeIndoorGroundZ(self: ref<EdgerunnersEncounterSystem>, x: Float, y: Float, fallbackZ: Float) -> Float {
    let hitZ: Float = fallbackZ;
    if EdgerunnersEncounterJournalAndDebug.ProbeIndoorGroundZHit(self, x, y, fallbackZ, hitZ) {
      return hitZ + 0.05;
    }
    return fallbackZ + 0.05;
  }

  public static func ProbeIndoorGroundZHit(self: ref<EdgerunnersEncounterSystem>, x: Float, y: Float, fallbackZ: Float, out hitZ: Float) -> Bool {
    let sqs: ref<SpatialQueriesSystem> = GameInstance.GetSpatialQueriesSystem(self.GetGameInstance());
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

  public static func BuildLiveDebugSnapshot(self: ref<EdgerunnersEncounterSystem>) -> String {
    let gi: GameInstance = self.GetGameInstance();
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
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
      out += s"[Player] pos=(\(vp.X), \(vp.Y), \(vp.Z)) district=\(distName) inAfterlife=\(EdgerunnersEncounterJournalAndDebug.IsPlayerInAfterlife(self)) sceneTier=\(dbgSceneTier) qhBlockedByScene=\(dbgQhBlocked)\n";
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
      out += s"[Facts] act1=\(qs.GetFact(EdgerunnersFacts.Act1Path())) honeypot=\(qs.GetFact(EdgerunnersFacts.HoneypotExposed())) kiwiFail=\(qs.GetFact(EdgerunnersFacts.KiwiBreachFailed())) smasherAtt=\(qs.GetFact(EdgerunnersFacts.SmasherAttempted())) nocturneDis=\(qs.GetFact(EdgerunnersFacts.NocturneDisabled())) davidDead=\(qs.GetFact(EdgerunnersFacts.DavidDead())) rebeccaDead=\(qs.GetFact(EdgerunnersFacts.RebeccaDead())) lucyDead=\(qs.GetFact(EdgerunnersFacts.LucyDead())) csDone=\(qs.GetFact(EdgerunnersFacts.ConstructionNcpdDone())) csSpawned=\(self.m_constructionSiteSpawned) crewEsc=\(self.m_crewEscalated) davHostile=\(self.m_davidHostile) lucHostile=\(self.m_lucyHostile)\n";
      out += s"[RevengeAmbush] state=\(self.m_revengeState) attempts=\(qs.GetFact(EdgerunnersFacts.RevengeAmbushAttempts())) done=\(qs.GetFact(EdgerunnersFacts.RevengeAmbushDone())) cdActive=\(qs.GetFact(EdgerunnersFacts.RevengeAmbushCdActive())) cdSec=\(qs.GetFact(EdgerunnersFacts.RevengeAmbushCdSec())) reginaLucyWarnSent=\(qs.GetFact(EdgerunnersFacts.ReginaLucyWarnSent())) mappin=\(self.m_hasRevengeNcpdMappin)\n";
      let castSysDbg: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
      let lucyDbg: ref<NPCPuppet> = IsDefined(castSysDbg) ? castSysDbg.GetLivePuppetForRole(EdgerunnersCastRole.Lucy) : null;
      let rebDbg: ref<NPCPuppet> = IsDefined(castSysDbg) ? castSysDbg.GetLivePuppetForRole(EdgerunnersCastRole.Rebecca) : null;
      out += s"[Stage1Psycho] maineEligible=\(EdgerunnersEncounterStage1.IsMainePsychoEligible(self)) maineDone=\(qs.GetFact(EdgerunnersFacts.MainePsychoDone())) maineDead=\(qs.GetFact(EdgerunnersFacts.MaineDead())) maineSms=\(qs.GetFact(EdgerunnersFacts.MainePsychoSmsSent())) maineSpawned=\(self.m_mainePsychoSpawned) mainePin=\(self.m_hasMainePsychoMappin) maineSettle=\(self.m_maineStreamSettleTicks) maineBatch=\(self.m_maineCorpseBatchIndex) lucyEligible=\(EdgerunnersEncounterStage1.IsLucyApartmentEligible(self)) lucyDone=\(qs.GetFact(EdgerunnersFacts.LucyPsychoDone())) lucyFailed=\(qs.GetFact(EdgerunnersFacts.LucyPsychoFailed())) lucyDead=\(qs.GetFact(EdgerunnersFacts.LucyDead())) lucyBrief=\(qs.GetFact(EdgerunnersFacts.LucyPsychoBriefSent())) lucySpawned=\(self.m_lucyApartmentSpawned) lucyPin=\(self.m_hasLucyApartmentMappin) lucySettle=\(self.m_lucyStreamSettleTicks) lucyLive=\(IsDefined(lucyDbg)) lucyWalk=\(self.m_lucyApartmentWalkingAway) lucyHang=\(self.m_lucyApartmentHangAroundElapsed) rebLive=\(IsDefined(rebDbg)) rebWalk=\(self.m_rebeccaAllFoodsWalkingAway) rebHang=\(self.m_rebeccaAllFoodsHangAroundElapsed)\n";
      out += s"[Mikoshi] smasherDefeated=\(qs.GetFact(EdgerunnersFacts.SmasherDefeated())) q116SmasherDefeated=\(qs.GetFact(n"q116_smasher_defeated")) q115DidItSolo=\(qs.GetFact(n"q115_did_it_solo")) q115Done=\(qs.GetFact(n"q115_done")) directReaper=\(qs.GetFact(EdgerunnersFacts.TriggerDirectReaper())) monitorRunning=\(self.m_monitorRunning)\n";
    }
    out += s"[Apartment] vanilla_cyberpsychos=\(EdgerunnersEncounterApartments.CountVanillaReginaCyberpsychos(gi)) in_apartment=\(self.m_inApartment) aptIdx=\(self.m_currentApartmentIdx) (\(EdgerunnersConfig.PlayerApartmentName(self.m_currentApartmentIdx))) apt_raid_pending=\(self.m_aptRaidPending) apt_raid_active=\(self.m_aptRaidActive) apt_raid_alive=\(EdgerunnersEncounterApartments.CountAliveAptRaidMaxTac(self)) apt_raid_cd=\(EdgerunnersEncounterApartments.IsApartmentRaidOnCooldown(self, gi)) apt_raid_cd_hrs=\(EdgerunnersEncounterApartments.GetApartmentRaidCooldownRemainingHours(self, gi))\n";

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
        let pid: String = EdgerunnersEncounterJournalAndDebug.GetMapPinIdForObjective(self, oid);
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
    out += s"[Mappins] actWaypoint=\(self.m_hasActWaypointMappin)(kind=\(self.m_actWaypointKind)) afterlifeKiwiPin=\(self.m_hasAfterlifeKiwiMappin)\n";

    // 4. UIInteractions Blackboard & Dialog State
    if IsDefined(bbSys) {
      let defs: ref<UIInteractionsDef> = GetAllBlackboardDefs().UIInteractions;
      let bb: ref<IBlackboard> = bbSys.Get(defs);
      if IsDefined(bb) {
        let hubs: DialogChoiceHubs = FromVariant<DialogChoiceHubs>(bb.GetVariant(defs.DialogChoiceHubs));
        let bbHubId: Int32 = bb.GetInt(defs.ActiveChoiceHubID);
        let bbSel: Int32 = bb.GetInt(defs.SelectedIndex);
        let firstTitle: String = ArraySize(hubs.choiceHubs) > 0 ? hubs.choiceHubs[0].title : "None";
        out += s"[DialogBB] activeHubID=\(bbHubId) sel=\(bbSel) hubsCount=\(ArraySize(hubs.choiceHubs)) firstTitle=\(firstTitle) | modHubID=\(self.m_activeDialogHubID) inputReg=\(self.m_dialogInputRegistered)\n";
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
        out += s"[Kiwi] NOT SPAWNED (afterlifeKiwiSpawned=\(self.m_afterlifeKiwiSpawned))\n";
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
    out += "[H10BoxingBot] " + EdgerunnersEncounterJournalAndDebug.GetH10BoxingBotDebugState(self) + "\n";
    out += "[OzobSandwich] " + EdgerunnersEncounterJournalAndDebug.GetOzobSandwichDebugState(self) + "\n";
    out += "[MotelReunion] " + EdgerunnersEncounterJournalAndDebug.GetMotelReunionDebugState(self) + "\n";
    out += "[Timers] " + EdgerunnersEncounterJournalAndDebug.GetCountdownTimerDebugState(self) + "\n";
    return out;
  }

  public static func RecordTrackerBarState(self: ref<EdgerunnersEncounterSystem>, label: String, visible: Bool, text: String) -> Void {
    if Equals(label, "David") {
      self.m_lastDavidBarVisible = visible;
      self.m_lastDavidBarText = visible ? text : "";
    } else if Equals(label, "Kiwi") {
      self.m_lastKiwiBarVisible = visible;
      self.m_lastKiwiBarText = visible ? text : "";
    } else if Equals(label, "Faraday") {
      self.m_lastFaradayBarVisible = visible;
      self.m_lastFaradayBarText = visible ? text : "";
    }
  }

  public static func GetCountdownTimerDebugState(self: ref<EdgerunnersEncounterSystem>) -> String {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(self.GetGameInstance());
    let dStarted: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.DavidCountdownStarted()) : 0;
    let dActive: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.DavidCountdownActive()) : 0;
    let dSec: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.DavidSecondsLeft()) : 0;
    let dPct: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.DavidStartingHpPct()) : 0;
    let kStarted: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.KiwiCountdownStarted()) : 0;
    let kActive: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.KiwiCountdownActive()) : 0;
    let kSec: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.KiwiSecondsLeft()) : 0;
    let kPct: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.KiwiStartingHpPct()) : 0;
    return s"david(started=\(dStarted),active=\(dActive),sec=\(dSec),pct=\(dPct)) kiwi(started=\(kStarted),active=\(kActive),sec=\(kSec),pct=\(kPct)) davidBarVis=\(self.m_lastDavidBarVisible) kiwiBarVis=\(self.m_lastKiwiBarVisible) faradayBarVis=\(self.m_lastFaradayBarVisible) davidBarText='\(self.m_lastDavidBarText)' kiwiBarText='\(self.m_lastKiwiBarText)' faradayBarText='\(self.m_lastFaradayBarText)'";
  }

  public static func GetH10BoxingBotDebugState(self: ref<EdgerunnersEncounterSystem>) -> String {
    let gi: GameInstance = self.GetGameInstance();
    let exists: Bool = IsDefined(self.m_h10BoxingBot) && self.m_h10BoxingBot.IsAttached() && !self.m_h10BoxingBot.IsDead();
    let attStr: String = "None";
    let player: ref<GameObject> = GameInstance.GetPlayerSystem(gi).GetLocalPlayerMainGameObject();
    if exists && IsDefined(player) {
      let botAgent: ref<AttitudeAgent> = self.m_h10BoxingBot.GetAttitudeAgent();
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
            let isPendingDespawn: Bool = EntityID.IsDefined(self.m_h10BoxingBotPendingDespawnID) && Equals(npcID, self.m_h10BoxingBotPendingDespawnID);
            if !isPendingDespawn {
              let isTracked: Bool = EdgerunnersEncounterApartments.IsTrackedH10BoxingBotEntity(gi, npcID);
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
    return s"exists=\(exists) reqID=\(self.m_h10BoxingBotRequestID) sparActive=\(self.m_h10BoxingSparActive) attitudeToPlayer=\(attStr) trackedCount=\(trackedCount) dupCount=\(dupCount)";
  }

  public static func IsModWeaponLockoutActiveNow(self: ref<EdgerunnersEncounterSystem>) -> Bool {
    return EdgerunnersEncounterApartments.IsModWeaponLockoutActive(self.GetGameInstance());
  }

  public static func GetLastOzobSandwichDropZ(self: ref<EdgerunnersEncounterSystem>) -> Float {
    return self.m_lastOzobSandwichDropZ;
  }

  public static func GetLastOzobSandwichDropActualZ(self: ref<EdgerunnersEncounterSystem>) -> Float {
    let gi: GameInstance = self.GetGameInstance();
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
    if EntityID.IsDefined(self.m_lastOzobSandwichDropID) {
      let entFallback: ref<Entity> = GameInstance.FindEntityByID(gi, self.m_lastOzobSandwichDropID);
      if IsDefined(entFallback) {
        let fPos: Vector4 = entFallback.GetWorldPosition();
        return fPos.Z;
      }
    }
    return -99999.0;
  }

  public static func DevDropOzobApartmentBigSandwich(self: ref<EdgerunnersEncounterSystem>) -> Bool {
    let gi: GameInstance = self.GetGameInstance();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if !IsDefined(castSys) {
      return false;
    }
    let ozob: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Ozob);
    if !IsDefined(ozob) || !ozob.IsAttached() || ozob.IsDead() {
      return false;
    }
    EdgerunnersEncounterCorpoAndFaraday.DropOzobApartmentBigSandwich(self, gi, ozob, fb);
    return self.m_ozobAptSandwichDropped;
  }

  public static func GetOzobSandwichDebugState(self: ref<EdgerunnersEncounterSystem>) -> String {
    let gi: GameInstance = self.GetGameInstance();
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
    let strictIdx: Int32 = IsDefined(player) ? EdgerunnersEncounterApartments.GetPlayerStrictApartmentInteriorIndex(gi, player) : -1;
    return s"armed=\(self.m_ozobAptSandwichArmed) dropped=\(self.m_ozobAptSandwichDropped) ozobLive=\(ozobLive) slotHasBig=\(slotHasBig) strictIdx=\(strictIdx)";
  }

  public static func GetMotelReunionDebugState(self: ref<EdgerunnersEncounterSystem>) -> String {
    let gi: GameInstance = self.GetGameInstance();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let ozob: ref<NPCPuppet> = IsDefined(castSys) ? castSys.GetLivePuppetForRole(EdgerunnersCastRole.Ozob) : null;
    let ozobLive: Bool = IsDefined(ozob) && ozob.IsAttached() && !ozob.IsDead() && !ScriptedPuppet.IsDefeated(ozob);
    let suvSpawned: Bool = IsDefined(self.m_reunionSuv) && !self.m_reunionSuv.IsDestroyed();
    return s"reunionSpawned=\(self.m_reunionSpawned) suvSpawned=\(suvSpawned) ozobLive=\(ozobLive) sandwichDropped=\(self.m_ozobMotelSandwichDropped) motelRigDropped=\(self.m_motelSandwichDropped) kiwiTrapPhase=\(self.m_kiwiBalconyTrapPhase)";
  }

  public static func GetAfterlifeAndLootDebugState(self: ref<EdgerunnersEncounterSystem>) -> String {
    let inAfterlife: Bool = EdgerunnersEncounterJournalAndDebug.IsPlayerInAfterlife(self);
    let effInt: Int32 = self.GetPlayerEffectiveIntelligence();
    return s"inAfterlife=\(inAfterlife) effInt=\(effInt) kiwiSpawned=\(self.m_afterlifeKiwiSpawned) spikedBdActive=\(self.m_spikedBdKnockoutActive) trackedLoot=\(self.m_hasTrackedLoot) baseQty=\(self.m_baselineLootQty) badlandsWave=\(self.m_badlandsWave) needsCorpoRespawn=\(self.m_corpoPlazaNeedsRespawn)";
  }

  public static func FormatKiwiDynamicSmsPreview(self: ref<EdgerunnersEncounterSystem>, raw: String) -> String {
    let resolved: String = GetLocalizedText(raw);
    if StrLen(resolved) == 0 {
      resolved = raw;
    }
    if !StrContains(resolved, "{AMOUNT}") {
      return resolved;
    }
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(self.GetGameInstance());
    let amount: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.KiwiNetdriverDelta()) : 0;
    return StrReplaceAll(resolved, "{AMOUNT}", IntToString(amount));
  }

  public static func GetGetawaySuvDebugState(self: ref<EdgerunnersEncounterSystem>) -> String {
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let hasId: Bool = EntityID.IsDefined(self.m_getawaySuvID);
    let falco: ref<NPCPuppet> = self.m_getawayFalco;
    let falcoLive: Bool = IsDefined(falco) && falco.IsAttached() && !falco.IsDead() && !ScriptedPuppet.IsDefeated(falco);
    let driverMounted: Bool = hasId && falcoLive && EdgerunnersEncounterCorpoAndFaraday.IsMountedInExactSlot(self, gi, falco, self.m_getawaySuvID, n"seat_front_left");
    let lucy: ref<NPCPuppet> = self.m_getawayLucy;
    let lucyLive: Bool = IsDefined(lucy) && lucy.IsAttached() && !lucy.IsDead() && !ScriptedPuppet.IsDefeated(lucy);
    let lucyMounted: Bool = hasId && lucyLive && VehicleComponent.IsMountedToVehicle(gi, lucy);
    let crewArrived: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.CrewArrivedMotel()) : 0;
    return s"state=\(self.m_getawaySuvState) hasId=\(hasId) hijacked=\(self.m_getawayIsHijackedCar) wp=\(self.m_getawayWaypointIdx) falcoLive=\(falcoLive) driverMounted=\(driverMounted) lucyMounted=\(lucyMounted) crewArrived=\(crewArrived)";
  }

  public static func GetMotelTrapsDebugState(self: ref<EdgerunnersEncounterSystem>) -> String {
    let gi: GameInstance = self.GetGameInstance();
    let transmogLocked: Bool = EdgerunnersEncounterMotelAndEndgame.IsDavidJacketTransmogLocked(gi);
    return s"rebeccaShoot=\(self.m_rebeccaMotelShootActive) kiwiPhase=\(self.m_kiwiBalconyTrapPhase) kiwiPity=\(self.m_kiwiBalconyLastPity) lucyTrap=\(self.m_lucyMotelTrapActive) activeHub=\(self.m_activeDialogHubID) transmogLocked=\(transmogLocked)";
  }

  public static func GetLiveRevengeLucyPuppet(self: ref<EdgerunnersEncounterSystem>) -> ref<NPCPuppet> {
    let lucy: ref<NPCPuppet> = self.m_revengeLucy;
    if IsDefined(lucy) && lucy.IsAttached() && !lucy.IsDead() && !ScriptedPuppet.IsDefeated(lucy) {
      return lucy;
    }
    return null;
  }

  public static func GetPsychoEdgeDebugState(self: ref<EdgerunnersEncounterSystem>) -> String {
    let csEligible: Bool = EdgerunnersEncounterStage1.IsConstructionSiteEligible(self);
    let revVehLive: Bool = IsDefined(self.m_revengeVehicle) && !self.m_revengeVehicle.IsDestroyed();
    let revLucy: ref<NPCPuppet> = self.m_revengeLucy;
    let revLucyLive: Bool = IsDefined(revLucy) && revLucy.IsAttached() && !revLucy.IsDead() && !ScriptedPuppet.IsDefeated(revLucy);
    let revDavid: ref<NPCPuppet> = self.m_revengeDavid;
    let revDavidLive: Bool = IsDefined(revDavid) && revDavid.IsAttached() && !revDavid.IsDead() && !ScriptedPuppet.IsDefeated(revDavid);
    return s"lucyHostile=\(self.m_lucyApartmentHostile) lucyWalk=\(self.m_lucyApartmentWalkingAway) lucyHang=\(self.m_lucyApartmentHangAroundElapsed) rebHostile=\(self.m_allFoodsRebeccaHostile) rebWalk=\(self.m_rebeccaAllFoodsWalkingAway) rebKillHandled=\(self.m_allFoodsRebeccaKillHandled) csEligible=\(csEligible) csMappin=\(self.m_hasConstructionNcpdMappin) revState=\(self.m_revengeState) revVehLive=\(revVehLive) revLucyLive=\(revLucyLive) revDavidLive=\(revDavidLive)";
  }

  public static func GetApartmentRaidDebugState(self: ref<EdgerunnersEncounterSystem>) -> String {
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let player: ref<GameObject> = GameInstance.GetPlayerSystem(gi).GetLocalPlayerMainGameObject();
    let strictIdx: Int32 = IsDefined(player) ? EdgerunnersEncounterApartments.GetPlayerStrictApartmentInteriorIndex(gi, player) : -1;
    let aptIdx: Int32 = IsDefined(player) ? EdgerunnersEncounterApartments.GetPlayerApartmentIndex(gi, player) : -1;
    let aliveMaxTac: Int32 = EdgerunnersEncounterApartments.CountAliveAptRaidMaxTac(self);
    let hasPartner: Bool = strictIdx >= 0 && IsDefined(player) && EdgerunnersEncounterApartments.HasLiveRomancePartnerInApartment(self, gi, player, strictIdx);
    let hasOzob: Bool = strictIdx >= 0 && EdgerunnersEncounterApartments.HasLiveOzobInApartment(self, gi, qs, castSys, strictIdx);
    return s"strictIdx=\(strictIdx) aptIdx=\(aptIdx) raidActive=\(self.m_aptRaidActive) raidPending=\(self.m_aptRaidPending) isOzob=\(self.m_aptRaidIsOzobTriggered) partnerRolled=\(self.m_partnerRaidRolledThisVisit) ozobTriggered=\(self.m_ozobAptRaidTriggeredThisVisit) aliveMaxTac=\(aliveMaxTac) hasPartner=\(hasPartner) hasOzob=\(hasOzob)";
  }

  public static func GetEndgameAndSteveDebugState(self: ref<EdgerunnersEncounterSystem>) -> String {
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let embersActive: Bool = IsDefined(qs) ? EdgerunnersEncounterMotelAndEndgame.IsEmbersTrapActive(self, qs) : false;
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
    return s"embersActive=\(embersActive) embersTriggered=\(self.m_embersTrapTriggered) steveSpawned=\(self.m_steveStairsSpawned) steveWs=\(self.m_lastSteveWorkspotNodeRef) steveGuitar=\(steveGuitar)";
  }

  public static func DispatchCurrentElevatorGoToFloor(self: ref<EdgerunnersEncounterSystem>) -> Bool {
    let gi: GameInstance = self.GetGameInstance();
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

  public static func HasNearbyApartmentConfigTab(self: ref<EdgerunnersEncounterSystem>, radius: Float) -> Bool {
    let gi: GameInstance = self.GetGameInstance();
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

  public static func HasActiveCustomDialogHub(self: ref<EdgerunnersEncounterSystem>) -> Bool {
    return self.m_activeDialogHubID != 0 && ArraySize(self.m_activeDialogHubs.choiceHubs) > 0;
  }

  public static func GetActiveDialogHubID(self: ref<EdgerunnersEncounterSystem>) -> Int32 {
    return self.m_activeDialogHubID;
  }

  public static func GetActiveDialogSelectedIndex(self: ref<EdgerunnersEncounterSystem>) -> Int32 {
    return self.m_dialogSelectedIndex;
  }

  public static func GetActiveCustomDialogHubs(self: ref<EdgerunnersEncounterSystem>) -> DialogChoiceHubs {
    return self.m_activeDialogHubs;
  }

  public static func IsCustomDialogLiveOnBlackboard(self: ref<EdgerunnersEncounterSystem>, hubId: Int32) -> Bool {
    return self.m_activeDialogHubID == hubId && ArraySize(self.m_activeDialogHubs.choiceHubs) > 0;
  }

  public static func ShowScrollableDialogHub(self: ref<EdgerunnersEncounterSystem>, hubId: Int32, title: String, choices: array<ListChoiceData>, initialIndex: Int32) -> Bool {
    let gi: GameInstance = self.GetGameInstance();
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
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
    if self.m_activeDialogHubID != hubId && ArraySize(existing.choiceHubs) > 0 && existing.choiceHubs[0].id != hubId {
      return false;
    }

    if !self.m_dialogInputRegistered {
      player.RegisterInputListener(self, n"ChoiceScrollUp");
      player.RegisterInputListener(self, n"ChoiceScrollDown");
      player.RegisterInputListener(self, n"ChoiceApply");
      self.m_dialogInputRegistered = true;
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

    let wasAlreadyThisHub: Bool = self.m_activeDialogHubID == hubId;
    self.m_activeDialogHubID = hubId;
    self.m_activeDialogHubs = hubs;
    self.m_dialogChoiceCount = ArraySize(choices);
    if !wasAlreadyThisHub {
      self.m_dialogSelectedIndex = clampedIdx;
    } else {
      self.m_dialogSelectedIndex = Clamp(self.m_dialogSelectedIndex, 0, ArraySize(choices) - 1);
    }

    // Write ActiveChoiceHubID & SelectedIndex BEFORE DialogChoiceHubs so OnInteractionsChanged
    // immediately matches hubData.id == m_activeHubID on frame 1.
    bb.SetInt(defs.ActiveChoiceHubID, hubId, true);
    bb.SetInt(defs.SelectedIndex, self.m_dialogSelectedIndex, true);
    bb.SetVariant(defs.DialogChoiceHubs, ToVariant(hubs), true);

    if !wasAlreadyThisHub {
      FTLog(s"[Edgerunners2076] ShowScrollableDialogHub opened hubId=\(hubId) title=\(title) choices=\(ArraySize(choices)) sel=\(self.m_dialogSelectedIndex)");
    }
    return true;
  }

  public static func ClearScrollableDialogHub(self: ref<EdgerunnersEncounterSystem>, expectedHubId: Int32) -> Void {
    if expectedHubId != 0 && self.m_activeDialogHubID != expectedHubId {
      return;
    }
    let closingId: Int32 = self.m_activeDialogHubID;
    if self.m_dialogInputRegistered {
      let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
      if IsDefined(player) {
        player.UnregisterInputListener(self, n"ChoiceScrollUp");
        player.UnregisterInputListener(self, n"ChoiceScrollDown");
        player.UnregisterInputListener(self, n"ChoiceApply");
      }
      self.m_dialogInputRegistered = false;
    }
    if closingId != 0 {
      let emptyHubs: DialogChoiceHubs;
      self.m_activeDialogHubID = 0;
      self.m_activeDialogHubs = emptyHubs;
      self.m_dialogChoiceCount = 0;
      self.m_dialogSelectedIndex = 0;
      self.m_afterlifeKiwiPromptIs15Int = false;
    self.m_kiwiPreShardLineShown = false;

      let bbSys: ref<BlackboardSystem> = GameInstance.GetBlackboardSystem(self.GetGameInstance());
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

  public static func ShowAfterlifeKiwiPrompt(self: ref<EdgerunnersEncounterSystem>, effectiveInt: Int32) -> Void {
    let reqInt: Int32 = EdgerunnersConfig.KiwiInspectIntRequired();
    let hasReqInt: Bool = effectiveInt >= reqInt;
    let wasLive: Bool = EdgerunnersEncounterJournalAndDebug.IsCustomDialogLiveOnBlackboard(self, 207601);
    if wasLive && Equals(self.m_afterlifeKiwiPromptIs15Int, hasReqInt) {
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
    if EdgerunnersEncounterJournalAndDebug.ShowScrollableDialogHub(self, 207601, "Kiwi", choices, defaultIdx) {
      self.m_afterlifeKiwiPromptIs15Int = hasReqInt;
      if !wasLive && !self.m_kiwiPreShardLineShown {
        self.m_kiwiPreShardLineShown = true;
        let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(self.GetGameInstance());
        if IsDefined(fb) {
          fb.PlayVoiceLine("Kiwi", n"Edgerunners2076_VO_kiwi_001", "Need a Plan B for a job coming up. Shard's got the drop details—gear for the prep.", n"cp_bumpers_temp_sfx_music_start", 5.5);
        }
      }
    }
  }

  public static func ClearAfterlifeKiwiPrompt(self: ref<EdgerunnersEncounterSystem>) -> Void {
    self.m_kiwiPreShardLineShown = false;
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207601);
  }

  public static func ShowGasStationKiwiPrompt(self: ref<EdgerunnersEncounterSystem>) -> Void {
    if EdgerunnersEncounterJournalAndDebug.IsCustomDialogLiveOnBlackboard(self, 207602) {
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

    EdgerunnersEncounterJournalAndDebug.ShowScrollableDialogHub(self, 207602, "Kiwi", choices, 0);
    if !self.m_gasKiwiOfferVoPlayed {
      self.m_gasKiwiOfferVoPlayed = true;
      let fbKiwiGas: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(self.GetGameInstance());
      if IsDefined(fbKiwiGas) {
        fbKiwiGas.PlayWave2VoiceLine("Kiwi", n"Edgerunners2076_VO_kiwi_005", "Faraday burned me. Take self tracking shard—call it even, and don't slow down for me.", "er2076_037", 5.8);
      }
    }
  }

  public static func ClearGasStationKiwiPrompt(self: ref<EdgerunnersEncounterSystem>) -> Void {
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207602);
  }

  public static func OnAction(self: ref<EdgerunnersEncounterSystem>, action: ListenerAction, consumer: ListenerActionConsumer) -> Bool {
    if self.m_activeDialogHubID == 0 || self.m_dialogChoiceCount <= 0 {
      return false;
    }

    if ListenerAction.IsAction(action, n"ChoiceScrollUp") && ListenerAction.IsButtonJustPressed(action) {
      let nextUp: Int32 = self.m_dialogSelectedIndex - 1;
      if nextUp < 0 {
        nextUp = self.m_dialogChoiceCount - 1;
      }
      self.m_dialogSelectedIndex = nextUp;
      let defsUp: ref<UIInteractionsDef> = GetAllBlackboardDefs().UIInteractions;
      let bbUp: ref<IBlackboard> = GameInstance.GetBlackboardSystem(self.GetGameInstance()).Get(defsUp);
      if IsDefined(bbUp) {
        bbUp.SetInt(defsUp.SelectedIndex, nextUp, true);
      }
      return true;
    }

    if ListenerAction.IsAction(action, n"ChoiceScrollDown") && ListenerAction.IsButtonJustPressed(action) {
      let nextDown: Int32 = self.m_dialogSelectedIndex + 1;
      if nextDown >= self.m_dialogChoiceCount {
        nextDown = 0;
      }
      self.m_dialogSelectedIndex = nextDown;
      let defsDn: ref<UIInteractionsDef> = GetAllBlackboardDefs().UIInteractions;
      let bbDn: ref<IBlackboard> = GameInstance.GetBlackboardSystem(self.GetGameInstance()).Get(defsDn);
      if IsDefined(bbDn) {
        bbDn.SetInt(defsDn.SelectedIndex, nextDown, true);
      }
      return true;
    }

    if ListenerAction.IsAction(action, n"ChoiceApply") && ListenerAction.IsButtonJustPressed(action) {
      return EdgerunnersEncounterJournalAndDebug.ConfirmLiveDialogHubChoice(self, self.m_activeDialogHubID, self.m_dialogSelectedIndex);
    }

    return false;
  }

  public static func ConfirmLiveDialogHubChoice(self: ref<EdgerunnersEncounterSystem>, expectedHubId: Int32, selIdx: Int32) -> Bool {
    if expectedHubId <= 0 || self.m_activeDialogHubID != expectedHubId {
      return false;
    }
    if !EdgerunnersEncounterJournalAndDebug.IsCustomDialogLiveOnBlackboard(self, expectedHubId) {
      return false;
    }
    if selIdx < 0 || selIdx >= self.m_dialogChoiceCount {
      return false;
    }
    FTLog(s"[Edgerunners2076] ConfirmLiveDialogHubChoice hubId=\(expectedHubId) selIdx=\(selIdx)");
    if expectedHubId == 207601 {
      if selIdx == 0 {
        self.TakeKiwiShardWithoutInspecting();
        return true;
      }
      if selIdx == 1 {
        if self.GetPlayerEffectiveIntelligence() >= EdgerunnersConfig.KiwiInspectIntRequired() {
          EdgerunnersEncounterJournalAndDebug.ClearAfterlifeKiwiPrompt(self);
          EdgerunnersEncounterJournalAndDebug.ActivateEdgerunnersJournalQuest(self);
          self.AttemptKiwiBDBreach();
          return true;
        }
        return false;
      }
      return false;
    }
    if expectedHubId == 207602 {
      EdgerunnersEncounterJournalAndDebug.ResolveKiwiTrackerOffer(self, selIdx == 0);
      return true;
    }
    if expectedHubId == 207603 {
      EdgerunnersEncounterMotelAndEndgame.HandleOzobHangoutChoice(self, selIdx);
      return true;
    }
    if expectedHubId == 207604 {
      EdgerunnersEncounterMotelAndEndgame.HandleMikoshiTerminalChoice(self, selIdx);
      return true;
    }
    if expectedHubId == 207605 {
      EdgerunnersEncounterMotelAndEndgame.HandleMikoshiDoorEscapeChoice(self, selIdx);
      return true;
    }
    if expectedHubId == 207606 {
      EdgerunnersEncounterMotelAndEndgame.HandleMikoshiVanEscapeChoice(self, selIdx);
      return true;
    }
    if expectedHubId == 207607 {
      EdgerunnersEncounterApartments.HandleH10BoxingBotChoice(self, selIdx);
      return true;
    }
    if expectedHubId == 207608 {
      EdgerunnersEncounterMotelAndEndgame.HandleMikoshiChoiceSelection(self, selIdx);
      return true;
    }
    if expectedHubId == 207609 {
      EdgerunnersEncounterApartments.HandleH10DeskPillsChoice(self, selIdx);
      return true;
    }
    if expectedHubId == 207610 {
      EdgerunnersEncounterMotelAndEndgame.HandleRebeccaMotelRomanceChoice(self, selIdx);
      return true;
    }
    if expectedHubId == 207611 {
      EdgerunnersEncounterMotelAndEndgame.HandleKiwiBalconyRomanceChoice(self, selIdx);
      return true;
    }
    if expectedHubId == 207612 {
      EdgerunnersEncounterMotelAndEndgame.HandleLucyMotelRomanceChoice(self, selIdx);
      return true;
    }
    return false;
  }

  public static func HasActiveHudTrackerStage(self: ref<EdgerunnersEncounterSystem>) -> Bool {
    return NotEquals(EdgerunnersEncounterJournalAndDebug.GetLiveTrackerTitle(self), "");
  }

  public static func GetLiveTrackerTitle(self: ref<EdgerunnersEncounterSystem>) -> String {
    let gi: GameInstance = self.GetGameInstance();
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
    if EdgerunnersEncounterJournalAndDebug.IsNativeJournalLoaded(self) && !self.m_corpoPlazaActive {
      return "";
    }
    if (self.m_badlandsWave >= 1 && self.m_badlandsWave <= 3) || qs.GetFact(EdgerunnersFacts.BadlandsExtractionActive()) == 1 || self.m_corpoPlazaActive {
      return "Edgerunners 2076";
    }
    if self.m_hasActWaypointMappin || self.m_hasAfterlifeKiwiMappin {
      return "Edgerunners 2076";
    }
    return "";
  }

  public static func GetLiveTrackerObjectiveText(self: ref<EdgerunnersEncounterSystem>) -> String {
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if !IsDefined(qs) {
      return "";
    }
    let firstEscPhase: Int32 = qs.GetFact(EdgerunnersFacts.FirstEscapePhase());
    if firstEscPhase == 3 {
      let remEsc3: Int32 = EdgerunnersEncounterMotelAndEndgame.CountLivingMikoshiGuards(self) + ArraySize(self.m_pendingMikoshiGuardRequests);
      if remEsc3 > 0 {
        return s"Fight to the Service Exit or Arasaka Van (\(remEsc3) left)";
      }
      return "Escape via the Service Exit or Arasaka Van";
    }
    if firstEscPhase == 4 {
      let remEsc4: Int32 = EdgerunnersEncounterMotelAndEndgame.CountLivingMikoshiGuards(self) + ArraySize(self.m_pendingMikoshiGuardRequests);
      if remEsc4 > 0 {
        return s"Clear Lobby ambush (\(remEsc4) left) & exit Arasaka Tower";
      }
      return "Exit through the Arasaka Tower front doors";
    }
    let raidPhase: Int32 = qs.GetFact(EdgerunnersFacts.MikoshiRaidPhase());
    if raidPhase == 1 {
      let totalW: Int32 = EdgerunnersConfig.MikoshiRaidTotalWaves();
      let curW: Int32 = Max(1, self.m_mikoshiRaidWaveIndex);
      let remRaid1: Int32 = EdgerunnersEncounterMotelAndEndgame.CountLivingMikoshiGuards(self) + ArraySize(self.m_pendingMikoshiGuardRequests);
      return s"Clear Smasher's Hall — Wave \(curW)/\(totalW) (\(remRaid1) left)";
    }
    if raidPhase == 2 {
      return "Jack in to the Mikoshi Access Point";
    }
    if raidPhase == 3 {
      let remRaid3: Int32 = EdgerunnersEncounterMotelAndEndgame.CountLivingMikoshiGuards(self) + ArraySize(self.m_pendingMikoshiGuardRequests);
      if remRaid3 > 0 {
        return s"Fight to the Service Exit or Arasaka Van (\(remRaid3) left)";
      }
      return "Escape via the Service Exit or Arasaka Van";
    }
    if raidPhase == 4 {
      let remRaid4: Int32 = EdgerunnersEncounterMotelAndEndgame.CountLivingMikoshiGuards(self) + ArraySize(self.m_pendingMikoshiGuardRequests);
      if remRaid4 > 0 {
        return s"Clear Lobby ambush (\(remRaid4) left) & exit Arasaka Tower";
      }
      return "Exit through the Arasaka Tower front doors";
    }
    if self.m_badlandsWave == 1 {
      let rem1: Int32 = EdgerunnersEncounterJournalAndDebug.GetRemainingWaveEnemies(self);
      return s"Neutralize the Arasaka hit squad (\(rem1) left)";
    }
    if self.m_badlandsWave == 2 {
      let rem2: Int32 = EdgerunnersEncounterJournalAndDebug.GetRemainingWaveEnemies(self);
      return s"Neutralize Arasaka reinforcements (\(rem2) left)";
    }
    if self.m_badlandsWave == 3 {
      let rem3: Int32 = EdgerunnersEncounterJournalAndDebug.GetRemainingWaveEnemies(self);
      return s"Survive the MaxTac & NetWatch drop (\(rem3) left)";
    }
    if qs.GetFact(EdgerunnersFacts.BadlandsExtractionActive()) == 1 {
      let sec: Int32 = qs.GetFact(EdgerunnersFacts.ExtractionSecondsLeft());
      if qs.GetFact(EdgerunnersFacts.OverridePickedUp()) == 0 {
        return s"Reach the highway exit (\(sec)s) — Optional: Grab the Limiter Override";
      }
      return s"Reach the highway exit (\(sec)s)";
    }
    if self.m_corpoPlazaActive {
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
    if EdgerunnersEncounterJournalAndDebug.IsNativeJournalLoaded(self) {
      return "";
    }
    if self.m_hasActWaypointMappin {
      if self.m_actWaypointKind == 1 { return "Go to Sunset Motel in the Badlands"; }
      if self.m_actWaypointKind == 2 { return "Go to Corpo Plaza to intercept Adam Smasher"; }
      if self.m_actWaypointKind == 4 { return "Talk to Kiwi at the Afterlife"; }
      if self.m_actWaypointKind == 5 { return "Pickup some VR headsets"; }
    }
    if self.m_hasAfterlifeKiwiMappin {
      return "Talk to Kiwi at the Afterlife";
    }
    return "";
  }

  public static func RegisterQuestTrackerController(self: ref<EdgerunnersEncounterSystem>, ctrl: wref<QuestTrackerGameController>) -> Void {
    if IsDefined(ctrl) {
      self.m_questTrackerCtrl = ctrl;
    }
  }

  public static func UnregisterQuestTrackerController(self: ref<EdgerunnersEncounterSystem>, ctrl: wref<QuestTrackerGameController>) -> Void {
    if Equals(self.m_questTrackerCtrl, ctrl) {
      self.m_questTrackerCtrl = null;
    }
  }

  public static func PushFaradayHudBarNow(self: ref<EdgerunnersEncounterSystem>) -> Void {
    if IsDefined(self.m_questTrackerCtrl) {
      self.m_questTrackerCtrl.OnEdgerunnersFaradayTimerChanged(0);
    }
  }

  public static func SyncHudTrackerIfChanged(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(self.GetGameInstance());
    if !IsDefined(qs) {
      return;
    }
    let sig: String = s"\(EdgerunnersEncounterJournalAndDebug.GetLiveTrackerTitle(self))|\(EdgerunnersEncounterJournalAndDebug.GetLiveTrackerObjectiveText(self))|\(qs.GetFact(EdgerunnersFacts.NocturneDisabled()))|\(qs.GetFact(EdgerunnersFacts.FaradayEvacActive()))|\(qs.GetFact(EdgerunnersFacts.FaradayEvacSecondsLeft()))";
    if NotEquals(sig, self.m_lastHudTrackerSig) {
      self.m_lastHudTrackerSig = sig;
      let nextSeq: Int32 = qs.GetFact(EdgerunnersFacts.HudTrackerSeq()) + 1;
      if nextSeq > 1000000 {
        nextSeq = 1;
      }
      qs.SetFact(EdgerunnersFacts.HudTrackerSeq(), nextSeq);
      EdgerunnersEncounterJournalAndDebug.PushFaradayHudBarNow(self);
    }
  }

  public static func IsPlayerInAfterlife(self: ref<EdgerunnersEncounterSystem>) -> Bool {
    let prevSys: ref<PreventionSystem> = GameInstance.GetScriptableSystemsContainer(self.GetGameInstance()).Get(n"PreventionSystem") as PreventionSystem;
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
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
    if IsDefined(player) {
      let vp: Vector4 = player.GetWorldPosition();
      if vp.X >= -1466.0 && vp.X <= -1410.0 && vp.Y >= 995.0 && vp.Y <= 1050.0 && vp.Z >= 14.0 && vp.Z <= 22.0 {
        return true;
      }
    }
    return false;
  }

  public static func RegisterAfterlifeKiwiMappin(self: ref<EdgerunnersEncounterSystem>, kiwi: ref<NPCPuppet>) -> Void {
    EdgerunnersEncounterJournalAndDebug.UnregisterAfterlifeKiwiMappin(self);
    if EdgerunnersEncounterJournalAndDebug.HasNativeJournalPinPositionForObjective(self, "01_talk_kiwi") {
      return;
    }
    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(self.GetGameInstance());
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
    self.m_afterlifeKiwiMappinID = ms.RegisterMappinWithObject(data, kiwi, kiwi.GetRoleMappinSlotName(), offset);
    self.m_hasAfterlifeKiwiMappin = true;
  }

  public static func UnregisterAfterlifeKiwiMappin(self: ref<EdgerunnersEncounterSystem>) -> Void {
    if self.m_hasAfterlifeKiwiMappin {
      let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(self.GetGameInstance());
      if IsDefined(ms) {
        ms.UnregisterMappin(self.m_afterlifeKiwiMappinID);
      }
      self.m_hasAfterlifeKiwiMappin = false;
    }
  }

  public static func IsEdgerunnersJournalEntry(self: ref<EdgerunnersEncounterSystem>, jm: ref<JournalManager>, entry: wref<JournalEntry>) -> Bool {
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

  public static func ApplyActiveMissionLock(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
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
      if IsDefined(tracked) && !EdgerunnersEncounterJournalAndDebug.IsEdgerunnersJournalEntry(self, jm, tracked) {
        let trackedHash: Int32 = jm.GetEntryHash(tracked);
        let nocturneHash: Int32 = qs.GetFact(EdgerunnersFacts.NocturneQuestHash());
        let nocturneDisabled: Bool = qs.GetFact(EdgerunnersFacts.NocturneDisabled()) == 1;
        if trackedHash != 0 && (!nocturneDisabled || trackedHash != nocturneHash) && qs.GetFact(EdgerunnersFacts.SavedTrackedQuestHash()) == 0 {
          qs.SetFact(EdgerunnersFacts.SavedTrackedQuestHash(), trackedHash);
        }
        jm.UntrackEntry();
      }
    }
    self.m_missionLocked = true;
  }

  public static func ReleaseActiveMissionLock(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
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
        if !nocturneDisabled && !EdgerunnersEncounterJournalAndDebug.HasActiveHudTrackerStage(self) {
          let entry: wref<JournalEntry> = jm.GetEntry(Cast<Uint32>(savedHash));
          if IsDefined(entry) && Equals(jm.GetEntryState(entry), gameJournalEntryState.Active) {
            jm.TrackEntry(entry);
          }
        }
        qs.SetFact(EdgerunnersFacts.SavedTrackedQuestHash(), 0);
      }
    }
    self.m_missionLocked = false;
    EdgerunnersEncounterJournalAndDebug.SyncEdgerunnersJournalStage(self);
  }

  public static func DisableNocturneOp55N1(self: ref<EdgerunnersEncounterSystem>, opt silent: Bool) -> Void {
    let gi: GameInstance = self.GetGameInstance();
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
    EdgerunnersEncounterMotelAndEndgame.DebugLog(self, "Suppressed all Nocturne Op55N1 (02_sickness / q115*) journal entries.");
  }

  public static func RestoreNocturneOp55N1(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let gi: GameInstance = self.GetGameInstance();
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
    if EdgerunnersEncounterMotelAndEndgame.IsDirectReaperAvailable(self, qs) {
      EdgerunnersEncounterMotelAndEndgame.EnsureStormArasakaObjectiveActive(self);
      EdgerunnersEncounterJournalAndDebug.EnsureMonitorRunning(self);
    }
    EdgerunnersEncounterJournalAndDebug.SyncHudTrackerIfChanged(self);
    EdgerunnersEncounterMotelAndEndgame.DebugLog(self, "Restored Nocturne Op55N1 (02_sickness / q115*) journal entries to Active.");
  }

  public static func UnregisterGhostPingMappin(self: ref<EdgerunnersEncounterSystem>) -> Void {
    if self.m_hasGhostPingMappin {
      let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(self.GetGameInstance());
      if IsDefined(ms) {
        ms.UnregisterMappin(self.m_ghostPingMappinID);
      }
      self.m_hasGhostPingMappin = false;
    }
  }

  public static func IsKiroshiScannerActive(self: ref<EdgerunnersEncounterSystem>, player: ref<GameObject>) -> Bool {
    let psmBB: ref<IBlackboard> = GameInstance.GetBlackboardSystem(self.GetGameInstance()).GetLocalInstanced(player.GetEntityID(), GetAllBlackboardDefs().PlayerStateMachine);
    return IsDefined(psmBB) && psmBB.GetInt(GetAllBlackboardDefs().PlayerStateMachine.Vision) == EnumInt(gamePSMVision.Focus);
  }

  public static func EnsureMonitorRunning(self: ref<EdgerunnersEncounterSystem>) -> Void {
    if !self.m_monitorRunning {
      EdgerunnersEncounterJournalAndDebug.ScheduleNextMonitorTick(self);
    }
  }

  public static func ScheduleNextMonitorTick(self: ref<EdgerunnersEncounterSystem>) -> Void {
    EdgerunnersEncounterJournalAndDebug.CancelMonitorTimer(self);
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(self.GetGameInstance());
    if !IsDefined(ds) {
      return;
    }
    self.m_monitorRunning = true;
    self.m_monitorDelayID = ds.DelayCallback(
      EdgerunnersEncounterDelayCallback.Create(self, 1),
      0.5,
      false
    );
  }

  public static func CancelMonitorTimer(self: ref<EdgerunnersEncounterSystem>) -> Void {
    if self.m_monitorDelayID != GetInvalidDelayID() {
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(self.GetGameInstance());
      if IsDefined(ds) {
        ds.CancelCallback(self.m_monitorDelayID);
      }
      self.m_monitorDelayID = GetInvalidDelayID();
    }
    self.m_monitorRunning = false;
  }

  public static func ClearAllTrackingWithoutDespawn(self: ref<EdgerunnersEncounterSystem>) -> Void {
    ArrayClear(self.m_pendingWaveRequests);
    ArrayClear(self.m_waveEnemies);
    self.m_badlandsWave = 0;
    self.m_badlandsNeedsRespawn = false;
    self.m_badlandsLaunchSimTime = -999.0;
    self.m_hasExitMappin = false;
    self.m_hasOptionalLootMappin = false;
    self.m_hasGhostPingMappin = false;
    self.m_hasActWaypointMappin = false;
    self.m_actWaypointKind = 0;
    ArrayClear(self.m_bouncedJournalPinHashes);
    self.m_lastDavidBarVisible = false;
    self.m_lastKiwiBarVisible = false;
    self.m_lastDavidBarText = "";
    self.m_lastKiwiBarText = "";
    self.m_lastFaradayBarVisible = false;
    self.m_lastFaradayBarText = "";
    self.m_attachedTraumaAv = null;
    self.m_h10OmegaBottleObj = null;
    self.m_h10PseudoBottleObj = null;
    EdgerunnersEncounterCorpoAndFaraday.ClearFaradayEvacTrackingOnly(self);
    self.m_afterlifeKiwiSpawned = false;
    self.m_hasAfterlifeKiwiMappin = false;
    self.m_afterlifeKiwiPromptIs15Int = false;
    self.m_kiwiPreShardLineShown = false;
    let emptyDialogHubs: DialogChoiceHubs;
    self.m_activeDialogHubID = 0;
    self.m_activeDialogHubs = emptyDialogHubs;
    self.m_dialogChoiceCount = 0;
    self.m_dialogSelectedIndex = 0;
    self.m_dialogInputRegistered = false;
    self.m_spikedBdKnockoutActive = false;
    self.m_spikedBdKnockoutDelayID = GetInvalidDelayID();
    self.m_kiwiSosSmsDelayID = GetInvalidDelayID();
    self.m_falcoLooseEndsSmsDelayID = GetInvalidDelayID();
    self.m_embersTrapTriggered = false;
    self.m_gasStationAmbushSpawned = false;
    self.m_gasStationAmbushActive = false;
    self.m_gasStationWraithsSpawned = 0;
    self.m_hasGasStationKiwiMappin = false;
    self.m_missionLocked = false;
    self.m_lastHudTrackerSig = "";
    self.m_corpoPlazaActive = false;
    self.m_devForceLucyHoodie = false;
    self.m_smasherSeenInPlaza = false;
    self.m_corpoPlazaNeedsRespawn = false;
    self.m_corpoPlazaMissingBossTicks = 0;
    self.m_corpoPlazaBossRespawnAttempts = 0;
    self.m_reunionHealTicks = 0;
    self.m_reunionHealAttempts = 0;
    self.m_corpoPlazaNextTrafficSweepTime = 0.0;
    self.m_corpoPlazaTrafficSweeps = 0;
    self.m_corpoPlazaClearedVehicles = 0;
    self.m_corpoPlazaClearedPeds = 0;
    self.m_corpoPlazaPanickedPeds = 0;
    self.m_engageRefreshTicks = 0;
    self.m_overrideBuffActive = false;
    self.m_davidStabilizeAttempted = false;
    self.m_davidCybskelStruggleStage = 0;
    self.m_davidCybskelNextStageTime = 0.0;
    self.m_davidCybskelLastHpPct = 100.0;
    self.m_hasTrackedLoot = false;
    self.m_pendingLaunchKind = EdgerunnersPendingLaunchKind.None;
    self.m_pendingLaunchDelayID = GetInvalidDelayID();
    self.m_pendingLaunchAttemptsLeft = 0;
    self.m_pendingLaunchSettleTicks = 0;
    self.m_hasConstructionNcpdMappin = false;
    self.m_constructionSiteSpawned = false;
    self.m_rebeccaAggroed = false;
    self.m_crewEscalated = false;
    self.m_davidHostile = false;
    self.m_lucyHostile = false;
    self.m_lucyNextHackTime = 0.0;
    self.m_lucyHackIndex = 0;
    self.m_davidSandyActive = false;
    self.m_davidSandyNextToggleTime = 0.0;
    self.m_constructionWeaponThreatTicks = 0;
    self.m_constructionCombatRefreshTicks = 0;
    ArrayClear(self.m_pendingCorpseRequests);
    ArrayClear(self.m_constructionCorpses);
    self.m_hasMainePsychoMappin = false;
    self.m_mainePsychoSpawned = false;
    self.m_maineDorioShardDropped = false;
    self.m_maineFaultShardDropped = false;
    ArrayClear(self.m_pendingMaineCorpseRequests);
    ArrayClear(self.m_maineCorpses);
    ArrayClear(self.m_pendingMaineMaxTacRequests);
    ArrayClear(self.m_maineMaxTac);
    self.m_maineCombatRefreshTicks = 0;
    self.m_maineMaxTacProvoked = false;
    self.m_maineMaxTacStoodDown = false;
    self.m_hasLucyApartmentMappin = false;
    self.m_lucyApartmentSpawned = false;
    self.m_lucyApartmentCombatPresetSet = false;
    self.m_lucyApartmentHitByPlayer = false;
    self.m_lucyApartmentHostile = false;
    self.m_lucyApartmentWalkingAway = false;
    self.m_lucyApartmentHangAroundElapsed = 0.0;
    self.m_lucyApartmentMissingTicks = 0;
    self.m_lucyApartmentCombatRefreshTicks = 0;
    self.m_lucyApartmentHostileRefreshTicks = 0;
    self.m_lucyApartmentNextHackNetWatchTime = 0.0;
    ArrayClear(self.m_pendingLucyCorpseRequests);
    ArrayClear(self.m_lucyCorpses);
    ArrayClear(self.m_pendingLucyNetWatchRequests);
    ArrayClear(self.m_lucyNetWatch);
    self.m_maineStreamSettleTicks = 0;
    self.m_lucyStreamSettleTicks = 0;
    self.m_rebeccaStreamSettleTicks = 0;
    self.m_constructionStreamSettleTicks = 0;
    self.m_maineCorpseBatchIndex = 0;
    self.m_maineSettleStallTicks = 0;
    self.m_lucySettleStallTicks = 0;
    self.m_reginaOpeningSmsCooldownTicks = 0;
    self.m_hasRebeccaAllFoodsMappin = false;
    self.m_rebeccaAllFoodsSpawned = false;
    self.m_rebeccaAllFoodsCombatPresetSet = false;
    self.m_allFoodsRebeccaHitByPlayer = false;
    self.m_allFoodsRebeccaHostile = false;
    self.m_allFoodsRebeccaKillHandled = false;
    self.m_rebeccaAllFoodsWalkingAway = false;
    self.m_rebeccaMotelShootActive = false;
    self.m_rebeccaMotelReplyDelayID = GetInvalidDelayID();
    self.m_rebeccaMotelShootDelayID = GetInvalidDelayID();
    self.m_kiwiBalconyTrapPhase = 0;
    self.m_kiwiBalconyTrapDelayID = GetInvalidDelayID();
    self.m_lucyMotelTrapActive = false;
    self.m_lucyMotelReplyDelayID = GetInvalidDelayID();
    self.m_kiwiBalconyLastPity = false;
    self.m_ozobMotelSandwichDropped = false;
    self.m_ozobAptSandwichArmed = false;
    self.m_ozobAptSandwichAttached = false;
    self.m_ozobAptSandwichAttachRetries = 0;
    self.m_ozobAptSandwichDropped = false;
    self.m_lastOzobSandwichDropZ = -99999.0;
    let emptyOzobDropID: EntityID;
    self.m_lastOzobSandwichDropID = emptyOzobDropID;
    self.m_steveStairsSpawned = false;
    self.m_lastSteveWorkspotNodeRef = "";
    self.m_steveStairsSetupRetries = 0;
    self.m_h10BoxingBotNextSpawnSimTime = 0.0;
    let emptyBoxDespawnID: EntityID;
    self.m_h10BoxingBotPendingDespawnID = emptyBoxDespawnID;
    self.m_h10BoxingBotDespawnSimTime = 0.0;
    self.m_rebeccaAllFoodsHangAroundElapsed = 0.0;
    self.m_rebeccaAllFoodsMissingTicks = 0;
    self.m_allFoodsRebeccaAlertElapsed = 0.0;
    self.m_allFoodsCombatRefreshTicks = 0;
    self.m_allFoodsRebeccaRefreshTicks = 0;
    ArrayClear(self.m_pendingAllFoodsCorpseRequests);
    ArrayClear(self.m_allFoodsCorpses);
    ArrayClear(self.m_pendingAllFoodsMaelstromRequests);
    ArrayClear(self.m_allFoodsMaelstrom);
    self.m_revengeState = 0;
    self.m_revengeVehicleRequestID = 0u;
    self.m_revengeSpawnRequestTime = 0.0;
    self.m_revengeVehicle = null;
    let emptyRevengeID: EntityID;
    self.m_revengeVehicleID = emptyRevengeID;
    self.m_revengeLucy = null;
    self.m_revengeDavid = null;
    self.m_revengeLucyID = emptyRevengeID;
    self.m_revengeDavidID = emptyRevengeID;
    self.m_revengeAmbushStartTime = 0.0;
    self.m_revengeDismountStartTime = 0.0;
    self.m_revengeDisengageStartTime = 0.0;
    self.m_revengeStallElapsed = 0.0;
    self.m_revengeNextHackTime = 0.0;
    self.m_revengeCombatRefreshTicks = 0;
    self.m_revengeWindowOpened = false;
    self.m_revengeHardUnmountDone = false;
    self.m_hasRevengeNcpdMappin = false;
    self.m_revengeRetryBackoffUntil = 0.0;
    self.m_revengePssArmedByMod = false;
    self.m_revengePssArmTime = 0.0;
    self.m_revengeConsecutiveFailures = 0;
    self.m_revengeChaseEngaged = false;
    self.m_revengeChaseEngageTime = 0.0;
    self.m_revengeLastGateLogTime = -999.0;
    self.m_inApartment = false;
    self.m_currentApartmentIdx = -1;
    self.m_aptRaidPending = false;
    self.m_aptRaidApartmentIdx = -1;
    self.m_aptRaidTriggerTime = 0.0;
    self.m_aptRaidActive = false;
    self.m_aptRaidCombatRefreshTicks = 0;
    ArrayClear(self.m_pendingAptRaidRequests);
    ArrayClear(self.m_aptRaidMaxTac);
    self.m_inVendorShop = false;
    self.m_hasLastVendorShopPos = false;
    self.m_lastVendorShopPos = Vector4(0.0, 0.0, 0.0, 1.0);
    self.m_monitorTickCount = 0;
    self.m_safeZoneBypassCached = false;
    self.m_safeZoneBypassCacheValid = false;
    self.m_mikoshiMusicPlaying = false;
    self.m_mikoshiMusicDevOverride = false;
    self.m_mikoshiMusicStartSimTime = 0.0;
    self.m_mikoshiMusicSuppressTicks = 0;
    ArrayClear(self.m_pendingMikoshiGuardRequests);
    ArrayClear(self.m_mikoshiGuards);
    self.m_mikoshiGuardsSpawnedThisVisit = false;
    self.m_mikoshiGuardsAggroed = false;
    self.m_mikoshiGuardCombatRefreshTicks = 0;
    self.m_firstEscapePhaseListenerID = 0u;
    self.m_firstEscapeSettleStartSimTime = -1.0;
    self.m_firstEscapeNestWaveSpawned = false;
    self.m_firstEscapeLobbyWaveSpawned = false;
    self.m_hasMikoshiObjectiveMappin = false;
    self.m_mikoshiObjectiveMappinMode = 0;
    self.m_hasMikoshiDoorPin = false;
    self.m_hasMikoshiVanPin = false;
    self.m_mikoshiVanRequestID = 0u;
    self.m_mikoshiVan = null;
    self.m_mikoshiVanEscapePending = false;
    self.m_mikoshiVanIsFirstRun = false;
    self.m_mikoshiVanMounted = false;
    self.m_mikoshiVanWaitStartSimTime = 0.0;
    self.m_mikoshiVanMountedStartSimTime = 0.0;
    self.m_ozobAptRaidPromoted = false;
    self.m_ozobAptRaidTriggeredThisVisit = false;
    self.m_aptRaidIsOzobTriggered = false;
    self.m_partnerRaidRolledThisVisit = false;
    self.m_lucyApartmentRespawnAttempts = 0;
    self.m_rebeccaAllFoodsRespawnAttempts = 0;
    self.m_repeatRaidOp55n1SettlePending = false;
    self.m_maineSkipDiagLogged = false;
    self.m_h10BoxingBotRequestID = 0u;
    self.m_h10BoxingBot = null;
    self.m_h10BoxingPadYaw = 0.0;
    self.m_h10BoxingSparActive = false;
    self.m_h10BoxingMatchEndSimTime = -999.0;
    self.m_h10DeskPillsLastUseSimTime = -999.0;
    self.m_lastJohnnyQuestSweepSimTime = -999.0;
    self.m_lastApartmentTier1PushSimTime = -999.0;
    self.m_lastReaperLaunchSimTime = -999.0;
    self.m_corpoPlazaUsesNinjas = false;
    ArrayClear(self.m_pendingCorpoNinjaRequests);
    ArrayClear(self.m_corpoPlazaNinjas);
    self.m_corpoPlazaNinjasSpawnedCount = 0;
    self.m_scavAmbushSpawned = false;
    self.m_scavAmbushActive = false;
    self.m_scavAmbushSpawnedCount = 0;
    ArrayClear(self.m_pendingScavRequests);
    ArrayClear(self.m_scavAmbushEnemies);
    self.m_scavCombatRefreshTicks = 0;
    self.m_postTestKiwiDelayID = GetInvalidDelayID();
    self.m_motelHangoutSpawned = false;
    self.m_motelSandwichDropped = false;
    self.m_motelWave1Pending = false;
    self.m_motelWave1DelayID = GetInvalidDelayID();
    let emptyGetawayID: EntityID;
    self.m_getawaySuvState = 0;
    self.m_getawaySuvRequestID = 0u;
    self.m_getawaySuv = null;
    self.m_getawaySuvID = emptyGetawayID;
    self.m_getawayFalco = null;
    self.m_getawayFalcoID = emptyGetawayID;
    self.m_getawayLucy = null;
    self.m_getawayLucyID = emptyGetawayID;
    self.m_getawayIsHijackedCar = false;
    self.m_getawayHijackAttempted = false;
    self.m_getawayWaypointIdx = 0;
    self.m_getawayBoardingStartTime = 0.0;
    self.m_getawayDriveStartTime = 0.0;
    self.m_getawayArrivedStartTime = 0.0;
    self.m_getawayPanicFallbackSent = false;
    self.m_getawayHardMountDone = false;
    self.m_getawayHardUnmountDone = false;
    self.m_getawayWalkDispatched = false;
    self.m_getawayStallTicks = 0;
    self.m_getawayStallCount = 0;
    self.m_getawaySeatsReleased = false;
    self.m_getawayPssArmedByMod = false;
    self.m_getawayJogDispatched = false;
    self.m_reunionSpawned = false;
    self.m_ozobMotelSandwichDropped = false;
    self.m_reunionSuvRequestID = 0u;
    self.m_reunionSuv = null;
    self.m_reunionSuvID = emptyGetawayID;
    self.m_hasOzobHangoutMappin = false;
    self.m_ozobChatIdx = 0;
    self.m_ozobFlirtIdx = 0;
    self.m_ozobCuddleIdx = 0;
    self.m_ozobSpawnSimTime = -999.0;
  }

}
