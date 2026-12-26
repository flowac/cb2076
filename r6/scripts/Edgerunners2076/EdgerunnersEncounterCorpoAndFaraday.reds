module Edgerunners2076

// =============================================================================
// Corpo Plaza, Watson Scavs, Ozob & Faraday Trauma AV
// Static domain module for EdgerunnersEncounterSystem (REDscript 1.0.5 safe).
// =============================================================================

public abstract class EdgerunnersEncounterCorpoAndFaraday {
  public static func ComputeFaceEulerAngles(self: ref<EdgerunnersEncounterSystem>, fromPos: Vector4, toPos: Vector4) -> EulerAngles {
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

  public static func SpawnCorpoPlazaEliteNinjas(self: ref<EdgerunnersEncounterSystem>, vPos: Vector4, vForward: Vector4, vRight: Vector4, faceTarget: Vector4) -> Void {
    let gi: GameInstance = self.GetGameInstance();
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
      let spawnPos: Vector4 = EdgerunnersEncounterJournalAndDebug.OffsetGroundPos(self, vPos, vForward, vRight, fwdOffsets[i], rightOffsets[i]);
      let rot: EulerAngles = EdgerunnersEncounterCorpoAndFaraday.ComputeFaceEulerAngles(self, spawnPos, faceTarget);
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
        ArrayPush(self.m_pendingCorpoNinjaRequests, p);
      }
      i += 1;
    }
  }

  public static func TryHandleCorpoPlazaNinjaSpawnFinished(self: ref<EdgerunnersEncounterSystem>, requestResult: SpawnRequestResult) -> Bool {
    let idx: Int32 = -1;
    let i: Int32 = 0;
    while i < ArraySize(self.m_pendingCorpoNinjaRequests) {
      if IsDefined(self.m_pendingCorpoNinjaRequests[i]) && self.m_pendingCorpoNinjaRequests[i].requestID == requestResult.requestID {
        idx = i;
        break;
      }
      i += 1;
    }
    if idx < 0 {
      return false;
    }
    let pending: ref<EdgerunnersPendingWaveSpawn> = self.m_pendingCorpoNinjaRequests[idx];
    ArrayErase(self.m_pendingCorpoNinjaRequests, idx);
    if !requestResult.success {
      return true;
    }
    let gi: GameInstance = self.GetGameInstance();
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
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
        ArrayPush(self.m_corpoPlazaNinjas, rec);
        self.m_corpoPlazaNinjasSpawnedCount += 1;
      }
      j += 1;
    }
    self.CrossEngageEnemiesAndAllies();
    return true;
  }

  public static func CountAliveCorpoPlazaNinjas(self: ref<EdgerunnersEncounterSystem>) -> Int32 {
    let count: Int32 = 0;
    let i: Int32 = 0;
    while i < ArraySize(self.m_corpoPlazaNinjas) {
      let e: ref<EdgerunnersWaveEnemy> = self.m_corpoPlazaNinjas[i];
      if IsDefined(e) && IsDefined(e.puppet) && !e.puppet.IsDead() && !ScriptedPuppet.IsDefeated(e.puppet) {
        count += 1;
      }
      i += 1;
    }
    return count;
  }

  public static func CleanupCorpoPlazaNinjas(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(self.GetGameInstance());
    let i: Int32 = 0;
    while i < ArraySize(self.m_pendingCorpoNinjaRequests) {
      if IsDefined(pss) && IsDefined(self.m_pendingCorpoNinjaRequests[i]) {
        pss.CancelSpawnRequest(self.m_pendingCorpoNinjaRequests[i].requestID);
      }
      i += 1;
    }
    ArrayClear(self.m_pendingCorpoNinjaRequests);
    let j: Int32 = 0;
    while j < ArraySize(self.m_corpoPlazaNinjas) {
      let e: ref<EdgerunnersWaveEnemy> = self.m_corpoPlazaNinjas[j];
      if IsDefined(pss) && IsDefined(e) && EntityID.IsDefined(e.entityID)
        && IsDefined(e.puppet) && !e.puppet.IsDead() && !ScriptedPuppet.IsDefeated(e.puppet) {
        pss.RequestDespawn(e.entityID);
      }
      j += 1;
    }
    ArrayClear(self.m_corpoPlazaNinjas);
    self.m_corpoPlazaNinjasSpawnedCount = 0;
  }

  public static func TickWatsonScavAmbush(self: ref<EdgerunnersEncounterSystem>, vPos: Vector4, player: ref<GameObject>, qs: ref<QuestsSystem>, stateSys: ref<EdgerunnersStateSystem>, fb: ref<EdgerunnersFeedbackSystem>) -> Bool {
    if !IsDefined(qs)
      || qs.GetFact(EdgerunnersFacts.HoneypotExposed()) != 1
      || qs.GetFact(EdgerunnersFacts.ScavTestDone()) == 1
      || qs.GetFact(EdgerunnersFacts.PostTestKiwiApologySent()) == 1
      || qs.GetFact(EdgerunnersFacts.CorpoPlazaResolved()) == 1 {
      if self.m_actWaypointKind == 5 {
        EdgerunnersEncounterJournalAndDebug.UnregisterActWaypointMappin(self);
      }
      if self.m_scavAmbushSpawned || self.m_scavAmbushActive {
        EdgerunnersEncounterCorpoAndFaraday.CleanupWatsonScavAmbush(self);
      }
      return false;
    }

    let anchor: Vector4 = EdgerunnersConfig.WatsonScavAmbushAnchorPosition();
    let dist: Float = Vector4.Distance2D(vPos, anchor);

    if self.m_scavAmbushSpawned && dist > EdgerunnersConfig.WatsonScavAmbushDespawnRadius() {
      EdgerunnersEncounterCorpoAndFaraday.CleanupWatsonScavAmbush(self);
      return true;
    }

    if !self.m_scavAmbushSpawned && dist <= EdgerunnersConfig.WatsonScavAmbushSpawnRadius() {
      EdgerunnersEncounterCorpoAndFaraday.SpawnWatsonScavAmbush(self, anchor, vPos);
      return true;
    }

    if self.m_scavAmbushActive {
      self.m_scavCombatRefreshTicks += 1;
      if self.m_scavCombatRefreshTicks >= 4 {
        self.m_scavCombatRefreshTicks = 0;
        EdgerunnersEncounterCorpoAndFaraday.RefreshScavAmbushCombat(self, player);
      }
      if self.m_scavAmbushSpawnedCount > 0
        && ArraySize(self.m_pendingScavRequests) == 0
        && EdgerunnersEncounterCorpoAndFaraday.CountAliveScavAmbushEnemies(self) == 0 {
        self.m_scavAmbushActive = false;
        self.m_scavAmbushSpawned = false;
        qs.SetFact(EdgerunnersFacts.ScavTestDone(), 1);
        EdgerunnersEncounterCorpoAndFaraday.ArmPostTestOneDayDelay(self);
        if self.m_actWaypointKind == 5 {
          EdgerunnersEncounterJournalAndDebug.UnregisterActWaypointMappin(self);
        }
        self.RefreshWorldProgressionWatches();
        EdgerunnersEncounterJournalAndDebug.SyncEdgerunnersJournalStage(self);
        EdgerunnersEncounterJournalAndDebug.SyncHudTrackerIfChanged(self);
        FTLog("[Edgerunners2076] Watson 6-Scav VR headset pickup cleared -> edgerunners_scav_test_done=1, armed 3-hour delay.");
      }
    }
    return true;
  }

  public static func SpawnWatsonScavAmbush(self: ref<EdgerunnersEncounterSystem>, anchor: Vector4, faceTarget: Vector4) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    if !IsDefined(pss) {
      return;
    }
    EdgerunnersEncounterCorpoAndFaraday.CleanupWatsonScavAmbush(self);
    self.m_scavAmbushSpawned = true;
    self.m_scavAmbushActive = true;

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
      spawnPos.Z = EdgerunnersEncounterJournalAndDebug.ProbeGroundZ(self, spawnPos.X, spawnPos.Y, anchor.Z);
      spawnPos.W = 1.0;
      let rot: EulerAngles = EdgerunnersEncounterCorpoAndFaraday.ComputeFaceEulerAngles(self, spawnPos, faceTarget);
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
        ArrayPush(self.m_pendingScavRequests, p);
      }
      i += 1;
    }
  }

  public static func TryHandleScavAmbushSpawnFinished(self: ref<EdgerunnersEncounterSystem>, requestResult: SpawnRequestResult) -> Bool {
    let idx: Int32 = -1;
    let i: Int32 = 0;
    while i < ArraySize(self.m_pendingScavRequests) {
      if IsDefined(self.m_pendingScavRequests[i]) && self.m_pendingScavRequests[i].requestID == requestResult.requestID {
        idx = i;
        break;
      }
      i += 1;
    }
    if idx < 0 {
      return false;
    }
    let pending: ref<EdgerunnersPendingWaveSpawn> = self.m_pendingScavRequests[idx];
    ArrayErase(self.m_pendingScavRequests, idx);
    if !requestResult.success {
      return true;
    }
    let gi: GameInstance = self.GetGameInstance();
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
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
        ArrayPush(self.m_scavAmbushEnemies, rec);
        self.m_scavAmbushSpawnedCount += 1;
      }
      j += 1;
    }
    return true;
  }

  public static func RefreshScavAmbushCombat(self: ref<EdgerunnersEncounterSystem>, player: ref<GameObject>) -> Void {
    if !IsDefined(player) {
      return;
    }
    let i: Int32 = 0;
    while i < ArraySize(self.m_scavAmbushEnemies) {
      let e: ref<EdgerunnersWaveEnemy> = self.m_scavAmbushEnemies[i];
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

  public static func CountAliveScavAmbushEnemies(self: ref<EdgerunnersEncounterSystem>) -> Int32 {
    let count: Int32 = 0;
    let i: Int32 = 0;
    while i < ArraySize(self.m_scavAmbushEnemies) {
      let e: ref<EdgerunnersWaveEnemy> = self.m_scavAmbushEnemies[i];
      if IsDefined(e) && IsDefined(e.puppet) && !e.puppet.IsDead() && !ScriptedPuppet.IsDefeated(e.puppet) {
        count += 1;
      }
      i += 1;
    }
    return count;
  }

  public static func CleanupWatsonScavAmbush(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(self.GetGameInstance());
    let i: Int32 = 0;
    while i < ArraySize(self.m_pendingScavRequests) {
      if IsDefined(pss) && IsDefined(self.m_pendingScavRequests[i]) {
        pss.CancelSpawnRequest(self.m_pendingScavRequests[i].requestID);
      }
      i += 1;
    }
    ArrayClear(self.m_pendingScavRequests);
    let j: Int32 = 0;
    while j < ArraySize(self.m_scavAmbushEnemies) {
      let e: ref<EdgerunnersWaveEnemy> = self.m_scavAmbushEnemies[j];
      if IsDefined(pss) && IsDefined(e) && EntityID.IsDefined(e.entityID)
        && IsDefined(e.puppet) && !e.puppet.IsDead() && !ScriptedPuppet.IsDefeated(e.puppet) {
        pss.RequestDespawn(e.entityID);
      }
      j += 1;
    }
    ArrayClear(self.m_scavAmbushEnemies);
    self.m_scavAmbushSpawned = false;
    self.m_scavAmbushActive = false;
    self.m_scavAmbushSpawnedCount = 0;
    self.m_scavCombatRefreshTicks = 0;
  }

  public static func ArmPostTestOneDayDelay(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let gi: GameInstance = self.GetGameInstance();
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
    EdgerunnersEncounterJournalAndDebug.EnsureMonitorRunning(self);
    FTLog(s"[Edgerunners2076] ArmPostTestOneDayDelay: armed 3-game-hour timer until day=\(targetDay) sec=\(targetSec).");
  }

  public static func TickPostTestDelay(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, qs: ref<QuestsSystem>, stateSys: ref<EdgerunnersStateSystem>) -> Bool {
    if !IsDefined(qs) {
      return false;
    }
    if qs.GetFact(EdgerunnersFacts.PostTestKiwiApologySent()) == 1 {
      return false;
    }
    if qs.GetFact(EdgerunnersFacts.PostTestWaitActive()) == 0 {
      // Reload-safety: if Panam SMS was already sent before a save/load, finish firing Kiwi's SMS.
      if qs.GetFact(EdgerunnersFacts.PostTestPanamSent()) == 1 {
        if self.m_postTestKiwiDelayID == GetInvalidDelayID() {
          EdgerunnersEncounterCorpoAndFaraday.SchedulePostTestPanamToKiwiDelay(self);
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
      EdgerunnersEncounterMotelAndEndgame.SendNativePhoneSms(self, 
        "contacts/panam",
        "contacts/panam/edgerunners_panam_badlands",
        "contacts/panam/edgerunners_panam_badlands/msg_panam_badlands_drinks"
      );
      qs.SetFact(EdgerunnersFacts.PanamDrinksSmsSent(), 1);
      qs.SetFact(EdgerunnersFacts.PostTestPanamSent(), 1);
      qs.SetFact(EdgerunnersFacts.PanamMotelHangoutActive(), 1);
      qs.SetFact(EdgerunnersFacts.PostTestWaitActive(), 0);
      EdgerunnersEncounterCorpoAndFaraday.SchedulePostTestPanamToKiwiDelay(self);
      FTLog("[Edgerunners2076] TickPostTestDelay: Panam eligible -> sent Sunset Motel hangout SMS; Kiwi apology SMS in 10.0s.");
      return true;
    }

    if !panamEligible {
      qs.SetFact(EdgerunnersFacts.PanamMotelHangoutActive(), 0);
      qs.SetFact(EdgerunnersFacts.PostTestWaitActive(), 0);
      EdgerunnersEncounterCorpoAndFaraday.FireKiwiApologyAndFourObjectives(self);
      FTLog("[Edgerunners2076] TickPostTestDelay: Panam ineligible -> skipped Panam SMS and fired Kiwi apology + 4 optional objectives.");
      return false;
    }

    if self.m_postTestKiwiDelayID == GetInvalidDelayID() {
      EdgerunnersEncounterCorpoAndFaraday.SchedulePostTestPanamToKiwiDelay(self);
    }
    return true;
  }

  public static func SchedulePostTestPanamToKiwiDelay(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(self.GetGameInstance());
    EdgerunnersEncounterCorpoAndFaraday.CancelPostTestKiwiDelay(self);
    if IsDefined(ds) {
      self.m_postTestKiwiDelayID = ds.DelayCallback(
        EdgerunnersEncounterDelayCallback.Create(self, 7),
        EdgerunnersConfig.PostTestPanamToKiwiDelaySec(),
        false
      );
    } else {
      EdgerunnersEncounterCorpoAndFaraday.OnPostTestPanamToKiwiDelayFired(self);
    }
  }

  public static func OnPostTestPanamToKiwiDelayFired(self: ref<EdgerunnersEncounterSystem>) -> Void {
    self.m_postTestKiwiDelayID = GetInvalidDelayID();
    EdgerunnersEncounterCorpoAndFaraday.FireKiwiApologyAndFourObjectives(self);
  }

  public static func CancelPostTestKiwiDelay(self: ref<EdgerunnersEncounterSystem>) -> Void {
    if self.m_postTestKiwiDelayID != GetInvalidDelayID() {
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(self.GetGameInstance());
      if IsDefined(ds) {
        ds.CancelCallback(self.m_postTestKiwiDelayID);
      }
      self.m_postTestKiwiDelayID = GetInvalidDelayID();
    }
  }

  public static func FireKiwiApologyAndFourObjectives(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if !IsDefined(qs) || qs.GetFact(EdgerunnersFacts.PostTestKiwiApologySent()) == 1 {
      return;
    }
    qs.SetFact(EdgerunnersFacts.PostTestKiwiApologySent(), 1);
    qs.SetFact(EdgerunnersFacts.PostTestWaitActive(), 0);

    EdgerunnersEncounterMotelAndEndgame.SendNativePhoneSms(self, 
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
        EdgerunnersEncounterJournalAndDebug.RegisterGasStationDumpsterMappin(self);
      }
    }

    if EdgerunnersConfig.ShowTempImmunoblockerMarker() && qs.GetFact(EdgerunnersFacts.OverridePickedUp()) == 0 {
      self.m_containerPos = EdgerunnersConfig.BadlandsContainerPosition();
      self.m_hasContainerPos = true;
      EdgerunnersEncounterJournalAndDebug.RegisterOptionalLootMappin(self);
    }
    EdgerunnersEncounterJournalAndDebug.RegisterActWaypointMappin(self, 2, "Corpo Plaza", EdgerunnersConfig.CorpoPlazaCenterPosition());
    if IsDefined(stateSys) {
      stateSys.EnsurePreEncounterCountdownsArmed();
    }
    EdgerunnersEncounterJournalAndDebug.SyncEdgerunnersJournalStage(self);
    EdgerunnersEncounterJournalAndDebug.SyncHudTrackerIfChanged(self);
    EdgerunnersEncounterJournalAndDebug.EnsureMonitorRunning(self);
    FTLog("[Edgerunners2076] FireKiwiApologyAndFourObjectives: sent Kiwi apology SMS and armed all 4 optional objectives + unchanged countdowns.");
  }

  public static func ResolveSunsetMotelSandwichEntity(self: ref<EdgerunnersEncounterSystem>) -> ref<Entity> {
    let gi: GameInstance = self.GetGameInstance();
    let emptyNames: array<CName>;
    let entRef: EntityReference = CreateEntityReference(EdgerunnersConfig.SunsetMotelSandwichNodeRef(), emptyNames);
    let globalRef: GlobalNodeRef = ResolveNodeRef(entRef.reference, Cast<GlobalNodeRef>(GlobalNodeID.GetRoot()));
    if !GlobalNodeRef.IsDefined(globalRef) {
      return null;
    }
    return GameInstance.FindEntityByID(gi, Cast<EntityID>(globalRef));
  }

  public static func SetSunsetMotelSandwichVisible(self: ref<EdgerunnersEncounterSystem>, visible: Bool) -> Void {
    let ent: ref<Entity> = EdgerunnersEncounterCorpoAndFaraday.ResolveSunsetMotelSandwichEntity(self);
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

  public static func TriggerSunsetMotelSandwichFall(self: ref<EdgerunnersEncounterSystem>) -> Void {
    if self.m_motelSandwichDropped {
      return;
    }
    let ent: ref<Entity> = EdgerunnersEncounterCorpoAndFaraday.ResolveSunsetMotelSandwichEntity(self);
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
    self.m_motelSandwichDropped = true;
    let fbSand: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(self.GetGameInstance());
    if IsDefined(fbSand) {
      fbSand.PlayVoiceLine("Ozob", n"Edgerunners2076_VO_ozob_001", "Whoa! Hey, V—aw, damn it, my sandwich!", n"mus_custom_radio_user_friendly", 4.0);
    }
    FTLog("[Edgerunners2076] TriggerSunsetMotelSandwichFall: queued native reset + 'fall' animation on #edgerunners_ozob_sandwich.");
  }

  public static func OnOzobAptSandwichAttachTick(self: ref<EdgerunnersEncounterSystem>) -> Void {
    if !self.m_ozobAptSandwichArmed || self.m_ozobAptSandwichDropped || self.m_ozobAptSandwichAttached {
      return;
    }
    let gi: GameInstance = self.GetGameInstance();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(gi);
    if !IsDefined(castSys) || !IsDefined(ts) {
      return;
    }
    let ozob: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Ozob);
    if !IsDefined(ozob) || !ozob.IsAttached() || ozob.IsDead() || ScriptedPuppet.IsDefeated(ozob) {
      if self.m_ozobAptSandwichAttachRetries < 8 {
        self.m_ozobAptSandwichAttachRetries += 1;
        let dsRetry: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
        if IsDefined(dsRetry) {
          dsRetry.DelayCallback(EdgerunnersEncounterDelayCallback.Create(self, 15), 0.35, false);
        }
      }
      return;
    }
    let slotLeft: TweakDBID = t"AttachmentSlots.WeaponLeft";
    let existingInSlot: wref<ItemObject> = ts.GetItemInSlot(ozob, slotLeft);
    if IsDefined(existingInSlot) && ItemID.GetTDBID(existingInSlot.GetItemID()) == t"Items.Edgerunners2076_OzobSandwichBig" {
      self.m_ozobAptSandwichAttached = true;
      FTLog("[Edgerunners2076] OnOzobAptSandwichAttachTick: confirmed Items.Edgerunners2076_OzobSandwichBig mounted in Ozob WeaponLeft.");
      return;
    }
    if ts.IsSlotSpawningAnyItem(ozob, slotLeft) {
      if self.m_ozobAptSandwichAttachRetries < 8 {
        self.m_ozobAptSandwichAttachRetries += 1;
        let dsSpawning: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
        if IsDefined(dsSpawning) {
          dsSpawning.DelayCallback(EdgerunnersEncounterDelayCallback.Create(self, 15), 0.35, false);
        }
      }
      FTLog(s"[Edgerunners2076] OnOzobAptSandwichAttachTick: WeaponLeft already spawning (retry=\(self.m_ozobAptSandwichAttachRetries)).");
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
    FTLog(s"[Edgerunners2076] OnOzobAptSandwichAttachTick: canPlace=\(canPlace) hasItem=\(hasItem) addOk=\(addOk) spawning=\(spawningNow) inSlotDefined=\(IsDefined(nowInSlot)) retry=\(self.m_ozobAptSandwichAttachRetries).");
    if IsDefined(nowInSlot) {
      self.m_ozobAptSandwichAttached = true;
    } else if self.m_ozobAptSandwichAttachRetries < 8 {
      self.m_ozobAptSandwichAttachRetries += 1;
      let dsWaitSlot: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
      if IsDefined(dsWaitSlot) {
        dsWaitSlot.DelayCallback(EdgerunnersEncounterDelayCallback.Create(self, 15), 0.35, false);
      }
    }
  }

  public static func DropOzobApartmentBigSandwich(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, ozob: ref<NPCPuppet>, fb: ref<EdgerunnersFeedbackSystem>) -> Void {
    if self.m_ozobAptSandwichDropped || !IsDefined(ozob) || ozob.IsDead() {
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
    self.m_ozobAptSandwichDropped = true;
    self.m_ozobAptSandwichArmed = false;
    self.m_ozobAptSandwichAttached = false;
    let dropItemID: ItemID = heldItem.GetItemID();
    let oPos: Vector4 = ozob.GetWorldPosition() + ozob.GetWorldForward() * 0.45;
    let floorZ: Float = EdgerunnersEncounterJournalAndDebug.ProbeIndoorGroundZ(self, oPos.X, oPos.Y, oPos.Z);
    let floorPos: Vector4;
    floorPos.X = oPos.X;
    floorPos.Y = oPos.Y;
    floorPos.Z = floorZ + 0.03;
    floorPos.W = 1.0;
    self.m_lastOzobSandwichDropPos = floorPos;
    self.m_lastOzobSandwichDropZ = floorPos.Z;
    self.m_lastOzobSandwichDropID = heldItem.GetEntityID();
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

  public static func IsCorpoPlazaComplete(self: ref<EdgerunnersEncounterSystem>, qs: ref<QuestsSystem>) -> Bool {
    return IsDefined(qs)
      && (qs.GetFact(EdgerunnersFacts.CorpoPlazaResolved()) == 1
        || (qs.GetFact(EdgerunnersFacts.SmasherAttempted()) == 1 && qs.GetFact(EdgerunnersFacts.SmasherDefeated()) == 1));
  }

  public static func TickSunsetMotelSandwichRig(self: ref<EdgerunnersEncounterSystem>, vPos: Vector4, qs: ref<QuestsSystem>) -> Bool {
    if EdgerunnersEncounterCorpoAndFaraday.IsCorpoPlazaComplete(self, qs) {
      EdgerunnersEncounterCorpoAndFaraday.SetSunsetMotelSandwichVisible(self, false);
      return false;
    }
    let distMotel: Float = Vector4.Distance2D(vPos, EdgerunnersConfig.BadlandsSpawnPosition());
    if distMotel > 95.0 {
      return self.m_motelWave1Pending;
    }
    let hangoutActive: Bool = IsDefined(qs)
      && qs.GetFact(EdgerunnersFacts.PanamMotelHangoutActive()) == 1
      && qs.GetFact(EdgerunnersFacts.OzobDead()) == 0
      && qs.GetFact(n"mq025_ozob_exploded") == 0;
    if !hangoutActive {
      EdgerunnersEncounterCorpoAndFaraday.SetSunsetMotelSandwichVisible(self, false);
      return self.m_motelWave1Pending;
    }
    if self.m_motelHangoutSpawned {
      EdgerunnersEncounterCorpoAndFaraday.SetSunsetMotelSandwichVisible(self, true);
      if !self.m_motelSandwichDropped && distMotel <= EdgerunnersConfig.SunsetMotelOzobTriggerRadius() {
        EdgerunnersEncounterCorpoAndFaraday.TriggerSunsetMotelSandwichFall(self);
      }
    } else {
      EdgerunnersEncounterCorpoAndFaraday.SetSunsetMotelSandwichVisible(self, false);
    }
    return self.m_motelWave1Pending;
  }

  public static func OnSunsetMotelWave1DelayFired(self: ref<EdgerunnersEncounterSystem>) -> Void {
    self.m_motelWave1DelayID = GetInvalidDelayID();
    self.m_motelWave1Pending = false;
    if self.m_badlandsWave == 1 {
      self.SpawnBadlandsWave1Now(true);
      EdgerunnersEncounterJournalAndDebug.EnsureMonitorRunning(self);
    }
  }

  public static func CancelSunsetMotelWave1Delay(self: ref<EdgerunnersEncounterSystem>) -> Void {
    if self.m_motelWave1DelayID != GetInvalidDelayID() {
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(self.GetGameInstance());
      if IsDefined(ds) {
        ds.CancelCallback(self.m_motelWave1DelayID);
      }
      self.m_motelWave1DelayID = GetInvalidDelayID();
    }
    self.m_motelWave1Pending = false;
  }

  public static func IsTrackedGetawaySuv(self: ref<EdgerunnersEncounterSystem>, vehID: EntityID) -> Bool {
    return EntityID.IsDefined(vehID)
      && EntityID.IsDefined(self.m_getawaySuvID)
      && Equals(vehID, self.m_getawaySuvID);
  }

  public static func ShouldSuppressGetawaySuvEarlyInit(self: ref<EdgerunnersEncounterSystem>, vehicleObject: ref<WheeledObject>) -> Bool {
    if !IsDefined(vehicleObject) {
      return false;
    }
    if EdgerunnersEncounterCorpoAndFaraday.IsTrackedGetawaySuv(self, vehicleObject.GetEntityID()) {
      return true;
    }
    return self.m_getawaySuvState == 1
      && vehicleObject.GetRecordID() == EdgerunnersConfig.GetawaySuvRecordID();
  }

  public static func IsPuppetReservedInGetawaySuv(self: ref<EdgerunnersEncounterSystem>, npc: ref<NPCPuppet>) -> Bool {
    if !IsDefined(npc) || self.m_getawaySuvState < 1 || self.m_getawaySuvState > 4 {
      return false;
    }
    let npcID: EntityID = npc.GetEntityID();
    if (EntityID.IsDefined(self.m_getawayFalcoID) && Equals(npcID, self.m_getawayFalcoID))
      || (EntityID.IsDefined(self.m_getawayLucyID) && Equals(npcID, self.m_getawayLucyID)) {
      return true;
    }
    return false;
  }

  public static func ApplyGetawaySeatedLock(self: ref<EdgerunnersEncounterSystem>, npc: ref<NPCPuppet>) -> Void {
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

  public static func SetGetawaySuvDoorsLocked(self: ref<EdgerunnersEncounterSystem>, locked: Bool) -> Void {
    if !IsDefined(self.m_getawaySuv) || self.m_getawaySuv.IsDestroyed() {
      return;
    }
    let vps: ref<VehicleComponentPS> = self.m_getawaySuv.GetVehiclePS();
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

  public static func EnforceGetawaySeatedWatchdog(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, castSys: ref<EdgerunnersCastSystem>, includeBackSeats: Bool) -> Bool {
    if !IsDefined(self.m_getawaySuv) || self.m_getawaySuv.IsDestroyed() || !IsDefined(castSys) {
      return false;
    }
    let driverSlot: MountingSlotId = VehicleComponent.GetDriverSlotID();
    let frontPassSlot: MountingSlotId = VehicleComponent.GetFrontPassengerSlotID();
    let backRightSlot: MountingSlotId = VehicleComponent.GetBackRightPassengerSlotID();
    let backLeftSlot: MountingSlotId = VehicleComponent.GetBackLeftPassengerSlotID();
    let driverRemounted: Bool = false;

    let falco: ref<NPCPuppet> = EdgerunnersEncounterCorpoAndFaraday.ResolveLiveFalcoPuppet(self, castSys);
    let lucy: ref<NPCPuppet> = EdgerunnersEncounterCorpoAndFaraday.ResolveLiveLucyPuppet(self, castSys);
    let driver: ref<NPCPuppet> = IsDefined(falco) ? falco : EdgerunnersEncounterCorpoAndFaraday.ResolveLiveGetawayDriver(self, castSys);

    if IsDefined(driver) && !driver.IsDead() && !ScriptedPuppet.IsDefeated(driver) {
      if !EdgerunnersEncounterCorpoAndFaraday.IsMountedInExactSlot(self, gi, driver, self.m_getawaySuvID, driverSlot.id) {
        EdgerunnersEncounterCorpoAndFaraday.ApplyGetawaySeatedLock(self, driver);
        if VehicleComponent.IsMountedToVehicle(gi, driver) {
          EdgerunnersEncounterCorpoAndFaraday.ForceHardUnmountPuppetFromVehicle(self, driver, self.m_getawaySuv);
        }
        EdgerunnersEncounterCorpoAndFaraday.ForceInstantMountSeat(self, driver, driverSlot.id);
        driverRemounted = true;
      }
    }
    if IsDefined(lucy) && !lucy.IsDead() && !ScriptedPuppet.IsDefeated(lucy) && lucy != driver {
      if !EdgerunnersEncounterCorpoAndFaraday.IsMountedInExactSlot(self, gi, lucy, self.m_getawaySuvID, frontPassSlot.id) {
        EdgerunnersEncounterCorpoAndFaraday.ApplyGetawaySeatedLock(self, lucy);
        if VehicleComponent.IsMountedToVehicle(gi, lucy) {
          EdgerunnersEncounterCorpoAndFaraday.ForceHardUnmountPuppetFromVehicle(self, lucy, self.m_getawaySuv);
        }
        EdgerunnersEncounterCorpoAndFaraday.ForceInstantMountSeat(self, lucy, frontPassSlot.id);
      }
    }
    if includeBackSeats && !self.m_getawayIsHijackedCar {
      let david: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.David);
      if IsDefined(david) && !david.IsDead() && !ScriptedPuppet.IsDefeated(david) && david != driver {
        if !EdgerunnersEncounterCorpoAndFaraday.IsMountedInExactSlot(self, gi, david, self.m_getawaySuvID, backRightSlot.id) {
          EdgerunnersEncounterCorpoAndFaraday.ApplyGetawaySeatedLock(self, david);
          if VehicleComponent.IsMountedToVehicle(gi, david) {
            EdgerunnersEncounterCorpoAndFaraday.ForceHardUnmountPuppetFromVehicle(self, david, self.m_getawaySuv);
          }
          EdgerunnersEncounterCorpoAndFaraday.ForceInstantMountSeat(self, david, backRightSlot.id);
        }
      }
      let rebecca: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Rebecca);
      if IsDefined(rebecca) && !rebecca.IsDead() && !ScriptedPuppet.IsDefeated(rebecca) && rebecca != driver {
        if !EdgerunnersEncounterCorpoAndFaraday.IsMountedInExactSlot(self, gi, rebecca, self.m_getawaySuvID, backLeftSlot.id) {
          EdgerunnersEncounterCorpoAndFaraday.ApplyGetawaySeatedLock(self, rebecca);
          if VehicleComponent.IsMountedToVehicle(gi, rebecca) {
            EdgerunnersEncounterCorpoAndFaraday.ForceHardUnmountPuppetFromVehicle(self, rebecca, self.m_getawaySuv);
          }
          EdgerunnersEncounterCorpoAndFaraday.ForceInstantMountSeat(self, rebecca, backLeftSlot.id);
        }
      }
    }
    return driverRemounted;
  }

  public static func IsPuppetMountedInGetawaySuv(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, npc: ref<NPCPuppet>) -> Bool {
    if !IsDefined(npc) || !IsDefined(self.m_getawaySuv) || !VehicleComponent.IsMountedToVehicle(gi, npc) {
      return false;
    }
    let npcID: EntityID = npc.GetEntityID();
    if (EntityID.IsDefined(self.m_getawayFalcoID) && Equals(npcID, self.m_getawayFalcoID))
      || (EntityID.IsDefined(self.m_getawayLucyID) && Equals(npcID, self.m_getawayLucyID)) {
      return true;
    }
    let mf: ref<IMountingFacility> = GameInstance.GetMountingFacility(gi);
    if IsDefined(mf) {
      let info: MountingInfo = mf.GetMountingInfoSingleWithObjects(npc);
      if IMountingFacility.InfoIsComplete(info)
        && EntityID.IsDefined(self.m_getawaySuvID)
        && Equals(info.parentId, self.m_getawaySuvID) {
        return true;
      }
    }
    return false;
  }

  public static func SpawnCorpoPlazaGetawaySuv(self: ref<EdgerunnersEncounterSystem>) -> Void {
    if self.m_getawaySuvState != 0 {
      return;
    }
    let gi: GameInstance = self.GetGameInstance();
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
      self.m_getawaySuvState = 1;
      self.m_getawaySuvRequestID = reqID;
      self.m_getawayIsHijackedCar = false;
      self.m_getawayHijackAttempted = false;
      self.m_getawayWaypointIdx = 0;
      self.m_getawayPanicFallbackSent = false;
      self.m_getawayHardMountDone = false;
      self.m_getawayHardUnmountDone = false;
      self.m_getawayWalkDispatched = false;
      self.m_getawayStallTicks = 0;
      self.m_getawayStallCount = 0;
      self.m_getawaySeatsReleased = false;
      self.m_getawayJogDispatched = false;
      FTLog(s"[Edgerunners2076] SpawnCorpoPlazaGetawaySuv: RequestChaseVehicle issued (reqID=\(reqID), passengers=\(ArraySize(passengers))).");
    }
  }

  public static func ForceHardUnmountPuppetFromVehicle(self: ref<EdgerunnersEncounterSystem>, npc: ref<NPCPuppet>, veh: ref<VehicleObject>) -> Void {
    if !IsDefined(npc) || npc.IsDead() {
      return;
    }
    let gi: GameInstance = self.GetGameInstance();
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

  public static func IsMountedInExactSlot(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, npc: ref<NPCPuppet>, vehID: EntityID, expectedSlot: CName) -> Bool {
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

  public static func TryHandleGetawaySuvSpawnFinished(self: ref<EdgerunnersEncounterSystem>, requestResult: SpawnRequestResult) -> Bool {
    if self.m_getawaySuvState != 1 || self.m_getawaySuvRequestID == 0u || requestResult.requestID != self.m_getawaySuvRequestID {
      return false;
    }
    self.m_getawaySuvRequestID = 0u;
    if !requestResult.success || ArraySize(requestResult.spawnedObjects) == 0 {
      self.m_getawaySuvState = 0;
      return true;
    }

    let gi: GameInstance = self.GetGameInstance();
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
      self.m_getawaySuvState = 0;
      return true;
    }

    self.m_getawaySuv = spawnedVeh;
    self.m_getawaySuvID = spawnedVeh.GetEntityID();
    self.m_getawayFalco = spawnedFalco;
    self.m_getawayLucy = spawnedLucy;
    let emptyID: EntityID;
    self.m_getawayFalcoID = IsDefined(spawnedFalco) ? spawnedFalco.GetEntityID() : emptyID;
    self.m_getawayLucyID = IsDefined(spawnedLucy) ? spawnedLucy.GetEntityID() : emptyID;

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
    curbPos.Z = EdgerunnersEncounterJournalAndDebug.ProbeGroundZ(self, curbPos.X, curbPos.Y, curbPos.Z);
    let curbRot: EulerAngles;
    curbRot.Yaw = EdgerunnersConfig.CorpoPlazaGetawaySuvYaw();
    let wp0: Vector4 = EdgerunnersEncounterCorpoAndFaraday.GetGetawayRouteWaypoint(self, 0);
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
    let falcoWrongSlot: Bool = IsDefined(spawnedFalco) && !EdgerunnersEncounterCorpoAndFaraday.IsMountedInExactSlot(self, gi, spawnedFalco, self.m_getawaySuvID, driverSlot.id);
    let lucyWrongSlot: Bool = IsDefined(spawnedLucy) && !EdgerunnersEncounterCorpoAndFaraday.IsMountedInExactSlot(self, gi, spawnedLucy, self.m_getawaySuvID, frontPassSlot.id);
    if falcoWrongSlot {
      EdgerunnersEncounterCorpoAndFaraday.ForceHardUnmountPuppetFromVehicle(self, spawnedFalco, spawnedVeh);
    }
    if lucyWrongSlot {
      EdgerunnersEncounterCorpoAndFaraday.ForceHardUnmountPuppetFromVehicle(self, spawnedLucy, spawnedVeh);
    }
    if IsDefined(spawnedFalco) {
      if falcoWrongSlot {
        EdgerunnersEncounterCorpoAndFaraday.ForceInstantMountSeat(self, spawnedFalco, driverSlot.id);
      }
      EdgerunnersEncounterCorpoAndFaraday.ApplyGetawaySeatedLock(self, spawnedFalco);
    }
    if IsDefined(spawnedLucy) {
      if lucyWrongSlot {
        EdgerunnersEncounterCorpoAndFaraday.ForceInstantMountSeat(self, spawnedLucy, frontPassSlot.id);
      }
      EdgerunnersEncounterCorpoAndFaraday.ApplyGetawaySeatedLock(self, spawnedLucy);
    }
    EdgerunnersEncounterCorpoAndFaraday.SetGetawaySuvDoorsLocked(self, true);

    self.m_getawaySuvState = 2; // Parked curbside
    FTLog(s"[Edgerunners2076] Corpo Plaza Getaway SUV parked curbside (falco=\(IsDefined(spawnedFalco)), lucy=\(IsDefined(spawnedLucy))).");

    // If Corpo Plaza already resolved before the SUV finished spawning, begin boarding/drive-off immediately.
    if !self.m_corpoPlazaActive && IsDefined(qsSpawn) && EdgerunnersEncounterCorpoAndFaraday.IsCorpoPlazaComplete(self, qsSpawn) && IsDefined(castSys) {
      if !EdgerunnersEncounterCorpoAndFaraday.HasAnyLivingEdgerunnersCrew(self, qsSpawn, castSys) {
        qsSpawn.SetFact(EdgerunnersFacts.CrewArrivedMotel(), 1);
        EdgerunnersEncounterCorpoAndFaraday.CleanupCorpoPlazaGetawaySuv(self);
      } else if EdgerunnersEncounterCorpoAndFaraday.AreAllLivingCrewMountedInSuv(self, castSys) && IsDefined(EdgerunnersEncounterCorpoAndFaraday.ResolveLiveGetawayDriver(self, castSys)) {
        EdgerunnersEncounterCorpoAndFaraday.DispatchGetawaySuvDriveOff(self, EngineTime.ToFloat(GameInstance.GetSimTime(gi)));
      } else {
        EdgerunnersEncounterCorpoAndFaraday.BeginCorpoPlazaGetawayBoarding(self);
      }
    }
    return true;
  }

  public static func TryHandleGetawaySuvDespawn(self: ref<EdgerunnersEncounterSystem>, entityID: EntityID) -> Bool {
    let emptyID: EntityID;
    if EntityID.IsDefined(self.m_getawaySuvID) && Equals(entityID, self.m_getawaySuvID) {
      if !self.m_corpoPlazaActive
        && (self.m_getawaySuvState == 4
          || self.m_getawaySuvState == 5
          || (self.m_getawaySuvState == 3 && self.m_getawayIsHijackedCar)) {
        let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(self.GetGameInstance());
        if IsDefined(qs) {
          qs.SetFact(EdgerunnersFacts.CrewArrivedMotel(), 1);
          FTLog("[Edgerunners2076] TryHandleGetawaySuvDespawn: streaming-bubble despawn during transit -> latched edgerunners_crew_arrived_motel = 1.");
        }
      }
      self.m_getawaySuv = null;
      self.m_getawaySuvID = emptyID;
      return true;
    }
    if EntityID.IsDefined(self.m_getawayFalcoID) && Equals(entityID, self.m_getawayFalcoID) {
      self.m_getawayFalco = null;
      self.m_getawayFalcoID = emptyID;
      return true;
    }
    if EntityID.IsDefined(self.m_getawayLucyID) && Equals(entityID, self.m_getawayLucyID) {
      self.m_getawayLucy = null;
      self.m_getawayLucyID = emptyID;
      return true;
    }
    return false;
  }

  public static func ResolveLiveFalcoPuppet(self: ref<EdgerunnersEncounterSystem>, castSys: ref<EdgerunnersCastSystem>) -> ref<NPCPuppet> {
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if IsDefined(qs) && qs.GetFact(EdgerunnersFacts.FalcoDead()) == 1 {
      return null;
    }
    if IsDefined(self.m_getawayFalco)
      && !self.m_getawayFalco.IsDead()
      && !StatusEffectSystem.ObjectHasStatusEffect(self.m_getawayFalco, t"BaseStatusEffect.ForceKill") {
      return self.m_getawayFalco;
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

  public static func ResolveLiveLucyPuppet(self: ref<EdgerunnersEncounterSystem>, castSys: ref<EdgerunnersCastSystem>) -> ref<NPCPuppet> {
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if IsDefined(qs) && qs.GetFact(EdgerunnersFacts.LucyDead()) == 1 {
      return null;
    }
    if IsDefined(self.m_getawayLucy)
      && !self.m_getawayLucy.IsDead()
      && !StatusEffectSystem.ObjectHasStatusEffect(self.m_getawayLucy, t"BaseStatusEffect.ForceKill") {
      return self.m_getawayLucy;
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

  public static func ResolveLiveGetawayDriver(self: ref<EdgerunnersEncounterSystem>, castSys: ref<EdgerunnersCastSystem>) -> ref<NPCPuppet> {
    if !self.m_getawayIsHijackedCar {
      let falco: ref<NPCPuppet> = EdgerunnersEncounterCorpoAndFaraday.ResolveLiveFalcoPuppet(self, castSys);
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

  public static func HasAnyLivingEdgerunnersCrew(self: ref<EdgerunnersEncounterSystem>, qs: ref<QuestsSystem>, castSys: ref<EdgerunnersCastSystem>) -> Bool {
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
      let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(self.GetGameInstance());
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

  public static func IsUnmountedLivingGetawayCrew(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, npc: ref<NPCPuppet>) -> Bool {
    return IsDefined(npc)
      && !npc.IsDead()
      && !ScriptedPuppet.IsDefeated(npc)
      && !VehicleComponent.IsMountedToVehicle(gi, npc)
      && !StatusEffectSystem.ObjectHasStatusEffect(npc, t"BaseStatusEffect.ForceKill");
  }

  public static func GatherUnmountedLivingGetawayCrew(self: ref<EdgerunnersEncounterSystem>, castSys: ref<EdgerunnersCastSystem>) -> array<ref<NPCPuppet>> {
    let result: array<ref<NPCPuppet>>;
    if !IsDefined(castSys) {
      return result;
    }
    let gi: GameInstance = self.GetGameInstance();
    let roles: array<EdgerunnersCastRole>;
    ArrayPush(roles, EdgerunnersCastRole.David);
    ArrayPush(roles, EdgerunnersCastRole.Rebecca);
    ArrayPush(roles, EdgerunnersCastRole.Lucy);
    ArrayPush(roles, EdgerunnersCastRole.Falco);
    let i: Int32 = 0;
    while i < ArraySize(roles) {
      let npc: ref<NPCPuppet> = castSys.GetLivePuppetForRole(roles[i]);
      if EdgerunnersEncounterCorpoAndFaraday.IsUnmountedLivingGetawayCrew(self, gi, npc) {
        ArrayPush(result, npc);
      }
      i += 1;
    }
    return result;
  }

  public static func BeginCorpoPlazaGetawayBoarding(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    if !IsDefined(self.m_getawaySuv) || self.m_getawaySuv.IsDestroyed() {
      EdgerunnersEncounterCorpoAndFaraday.BeginPostFightFallbackExtraction(self, qs, castSys);
      return;
    }
    let driver: ref<NPCPuppet> = EdgerunnersEncounterCorpoAndFaraday.ResolveLiveGetawayDriver(self, castSys);
    if !IsDefined(driver) {
      if IsDefined(qs) {
        qs.SetFact(EdgerunnersFacts.CrewArrivedMotel(), 1);
      }
      EdgerunnersEncounterCorpoAndFaraday.CleanupCorpoPlazaGetawaySuv(self);
      return;
    }
    if IsDefined(castSys) && EdgerunnersEncounterCorpoAndFaraday.AreAllLivingCrewMountedInSuv(self, castSys) {
      EdgerunnersEncounterCorpoAndFaraday.DispatchGetawaySuvDriveOff(self, now);
      EdgerunnersEncounterJournalAndDebug.EnsureMonitorRunning(self);
      return;
    }
    self.m_getawaySuvState = 3; // Boarding
    self.m_getawayBoardingStartTime = now;
    self.m_getawayHardMountDone = false;
    self.m_getawaySeatsReleased = false;
    EdgerunnersEncounterCorpoAndFaraday.SetGetawaySuvDoorsLocked(self, false);

    if IsDefined(castSys) {
      EdgerunnersEncounterCorpoAndFaraday.ClearCrewCombatForExtraction(self, castSys);
      EdgerunnersEncounterCorpoAndFaraday.BoardCrewIntoGetawaySuv(self, castSys);
    }
    if !self.m_getawayLucyVoPlayed && IsDefined(qs) && qs.GetFact(EdgerunnersFacts.LucyDead()) == 0 {
      let gapAfterReb: Float = now - self.m_corpoVictoryVoTime;
      if self.m_corpoVictoryVoPlayed && gapAfterReb < 5.0 {
        let dsLucyGetaway: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
        if IsDefined(dsLucyGetaway) {
          if self.m_getawayLucyVoDelayID != GetInvalidDelayID() {
            dsLucyGetaway.CancelDelay(self.m_getawayLucyVoDelayID);
          }
          self.m_getawayLucyVoDelayID = dsLucyGetaway.DelayCallback(
            EdgerunnersEncounterDelayCallback.Create(self, 6, 3),
            MaxF(0.25, 5.0 - gapAfterReb),
            false
          );
        }
      } else {
        let fbLucyGetaway: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
        if IsDefined(fbLucyGetaway) {
          self.m_getawayLucyVoPlayed = true;
          self.m_getawayLucyVoTime = now;
          fbLucyGetaway.PlayWave2VoiceLine("Lucy", n"Edgerunners2076_VO_lucy_007", "David—hold on, we've got you! Falco, get us out of here!", "er2076_034", 4.6);
        }
      }
    }
    EdgerunnersEncounterJournalAndDebug.EnsureMonitorRunning(self);
    FTLog("[Edgerunners2076] BeginCorpoPlazaGetawayBoarding: surviving crew boarding getaway vehicle.");
  }

  public static func ClearCrewCombatForExtraction(self: ref<EdgerunnersEncounterSystem>, castSys: ref<EdgerunnersCastSystem>) -> Void {
    let roles: array<EdgerunnersCastRole>;
    ArrayPush(roles, EdgerunnersCastRole.Falco);
    ArrayPush(roles, EdgerunnersCastRole.Lucy);
    ArrayPush(roles, EdgerunnersCastRole.David);
    ArrayPush(roles, EdgerunnersCastRole.Rebecca);
    let i: Int32 = 0;
    while i < ArraySize(roles) {
      let npc: ref<NPCPuppet> = castSys.GetLivePuppetForRole(roles[i]);
      if IsDefined(npc) && !npc.IsDead() && !StatusEffectSystem.ObjectHasStatusEffect(npc, t"BaseStatusEffect.ForceKill") {
        EdgerunnersEncounterCorpoAndFaraday.ApplyGetawaySeatedLock(self, npc);
      }
      i += 1;
    }
  }

  public static func QueueWalkUpMountSeat(self: ref<EdgerunnersEncounterSystem>, npc: ref<NPCPuppet>, slotName: CName) -> Void {
    if !IsDefined(npc) || npc.IsDead() || !IsDefined(self.m_getawaySuv) {
      return;
    }
    let gi: GameInstance = self.GetGameInstance();
    if VehicleComponent.IsMountedToVehicle(gi, npc) {
      return;
    }
    let vehAI: ref<AIVehicleAgent> = self.m_getawaySuv.GetAIComponent();
    if IsDefined(vehAI) {
      vehAI.TryReserveSeatOrFirstAvailable(npc.GetEntityID(), slotName);
    }
    let mountData: ref<MountEventData> = new MountEventData();
    mountData.slotName = slotName;
    mountData.mountParentEntityId = self.m_getawaySuv.GetEntityID();
    mountData.isInstant = false;
    mountData.ignoreHLS = true;
    let mountCmd: ref<AIMountCommand> = new AIMountCommand();
    mountCmd.mountData = mountData;
    let evt: ref<AICommandEvent> = new AICommandEvent();
    evt.command = mountCmd;
    npc.QueueEvent(evt);
  }

  public static func ForceInstantMountSeat(self: ref<EdgerunnersEncounterSystem>, npc: ref<NPCPuppet>, slotName: CName) -> Void {
    if !IsDefined(npc) || npc.IsDead() || !IsDefined(self.m_getawaySuv) {
      return;
    }
    let gi: GameInstance = self.GetGameInstance();
    if VehicleComponent.IsMountedToVehicle(gi, npc) {
      return;
    }
    let mf: ref<IMountingFacility> = GameInstance.GetMountingFacility(gi);
    if !IsDefined(mf) {
      return;
    }
    let vehID: EntityID = self.m_getawaySuv.GetEntityID();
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
    EdgerunnersEncounterCorpoAndFaraday.ApplyGetawaySeatedLock(self, npc);
  }

  public static func BoardCrewIntoGetawaySuv(self: ref<EdgerunnersEncounterSystem>, castSys: ref<EdgerunnersCastSystem>) -> Void {
    let driverSlot: MountingSlotId = VehicleComponent.GetDriverSlotID();
    let frontPassSlot: MountingSlotId = VehicleComponent.GetFrontPassengerSlotID();
    let backRightSlot: MountingSlotId = VehicleComponent.GetBackRightPassengerSlotID();
    let backLeftSlot: MountingSlotId = VehicleComponent.GetBackLeftPassengerSlotID();

    if self.m_getawayIsHijackedCar {
      let survivors: array<ref<NPCPuppet>> = EdgerunnersEncounterCorpoAndFaraday.GatherUnmountedLivingGetawayCrew(self, castSys);
      if ArraySize(survivors) >= 1 { EdgerunnersEncounterCorpoAndFaraday.QueueWalkUpMountSeat(self, survivors[0], driverSlot.id); }
      if ArraySize(survivors) >= 2 { EdgerunnersEncounterCorpoAndFaraday.QueueWalkUpMountSeat(self, survivors[1], frontPassSlot.id); }
      if ArraySize(survivors) >= 3 && IsDefined(self.m_getawaySuv) && self.m_getawaySuv.HasOccupantSlot(backRightSlot.id) {
        EdgerunnersEncounterCorpoAndFaraday.QueueWalkUpMountSeat(self, survivors[2], backRightSlot.id);
      }
      if ArraySize(survivors) >= 4 && IsDefined(self.m_getawaySuv) && self.m_getawaySuv.HasOccupantSlot(backLeftSlot.id) {
        EdgerunnersEncounterCorpoAndFaraday.QueueWalkUpMountSeat(self, survivors[3], backLeftSlot.id);
      }
      return;
    }

    let falco: ref<NPCPuppet> = EdgerunnersEncounterCorpoAndFaraday.ResolveLiveFalcoPuppet(self, castSys);
    let lucy: ref<NPCPuppet> = EdgerunnersEncounterCorpoAndFaraday.ResolveLiveLucyPuppet(self, castSys);
    let david: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.David);
    let rebecca: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Rebecca);

    if IsDefined(falco) {
      EdgerunnersEncounterCorpoAndFaraday.QueueWalkUpMountSeat(self, falco, driverSlot.id);
      EdgerunnersEncounterCorpoAndFaraday.QueueWalkUpMountSeat(self, lucy, frontPassSlot.id);
      EdgerunnersEncounterCorpoAndFaraday.QueueWalkUpMountSeat(self, david, backRightSlot.id);
      EdgerunnersEncounterCorpoAndFaraday.QueueWalkUpMountSeat(self, rebecca, backLeftSlot.id);
    } else {
      // Falco died while original SUV survived: promote first living survivor to driver seat.
      let driver: ref<NPCPuppet> = EdgerunnersEncounterCorpoAndFaraday.ResolveLiveGetawayDriver(self, castSys);
      if IsDefined(driver) {
        EdgerunnersEncounterCorpoAndFaraday.QueueWalkUpMountSeat(self, driver, driverSlot.id);
      }
      if IsDefined(lucy) && lucy != driver { EdgerunnersEncounterCorpoAndFaraday.QueueWalkUpMountSeat(self, lucy, frontPassSlot.id); }
      if IsDefined(david) && david != driver { EdgerunnersEncounterCorpoAndFaraday.QueueWalkUpMountSeat(self, david, backRightSlot.id); }
      if IsDefined(rebecca) && rebecca != driver { EdgerunnersEncounterCorpoAndFaraday.QueueWalkUpMountSeat(self, rebecca, backLeftSlot.id); }
    }
  }

  public static func ForceInstantMountCrewIntoGetawaySuv(self: ref<EdgerunnersEncounterSystem>, castSys: ref<EdgerunnersCastSystem>) -> Void {
    let driverSlot: MountingSlotId = VehicleComponent.GetDriverSlotID();
    let frontPassSlot: MountingSlotId = VehicleComponent.GetFrontPassengerSlotID();
    let backRightSlot: MountingSlotId = VehicleComponent.GetBackRightPassengerSlotID();
    let backLeftSlot: MountingSlotId = VehicleComponent.GetBackLeftPassengerSlotID();

    if self.m_getawayIsHijackedCar {
      let gi: GameInstance = self.GetGameInstance();
      let driverMounted: wref<GameObject> = IsDefined(self.m_getawaySuv) ? VehicleComponent.GetDriverMounted(gi, self.m_getawaySuvID) : null;
      let survivors: array<ref<NPCPuppet>> = EdgerunnersEncounterCorpoAndFaraday.GatherUnmountedLivingGetawayCrew(self, castSys);
      let si: Int32 = 0;
      if !IsDefined(driverMounted) && ArraySize(survivors) > 0 {
        EdgerunnersEncounterCorpoAndFaraday.ForceInstantMountSeat(self, survivors[0], driverSlot.id);
        si = 1;
      }
      let slotIdx: Int32 = 0;
      while si < ArraySize(survivors) {
        if slotIdx == 0 {
          EdgerunnersEncounterCorpoAndFaraday.ForceInstantMountSeat(self, survivors[si], frontPassSlot.id);
        } else if slotIdx == 1 && IsDefined(self.m_getawaySuv) && self.m_getawaySuv.HasOccupantSlot(backRightSlot.id) {
          EdgerunnersEncounterCorpoAndFaraday.ForceInstantMountSeat(self, survivors[si], backRightSlot.id);
        } else if slotIdx == 2 && IsDefined(self.m_getawaySuv) && self.m_getawaySuv.HasOccupantSlot(backLeftSlot.id) {
          EdgerunnersEncounterCorpoAndFaraday.ForceInstantMountSeat(self, survivors[si], backLeftSlot.id);
        }
        slotIdx += 1;
        si += 1;
      }
      return;
    }

    let falco: ref<NPCPuppet> = EdgerunnersEncounterCorpoAndFaraday.ResolveLiveFalcoPuppet(self, castSys);
    let lucy: ref<NPCPuppet> = EdgerunnersEncounterCorpoAndFaraday.ResolveLiveLucyPuppet(self, castSys);
    let david: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.David);
    let rebecca: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Rebecca);

    if IsDefined(falco) {
      EdgerunnersEncounterCorpoAndFaraday.ForceInstantMountSeat(self, falco, driverSlot.id);
      EdgerunnersEncounterCorpoAndFaraday.ForceInstantMountSeat(self, lucy, frontPassSlot.id);
      EdgerunnersEncounterCorpoAndFaraday.ForceInstantMountSeat(self, david, backRightSlot.id);
      EdgerunnersEncounterCorpoAndFaraday.ForceInstantMountSeat(self, rebecca, backLeftSlot.id);
    } else {
      let driver: ref<NPCPuppet> = EdgerunnersEncounterCorpoAndFaraday.ResolveLiveGetawayDriver(self, castSys);
      if IsDefined(driver) {
        EdgerunnersEncounterCorpoAndFaraday.ForceInstantMountSeat(self, driver, driverSlot.id);
      }
      if IsDefined(lucy) && lucy != driver { EdgerunnersEncounterCorpoAndFaraday.ForceInstantMountSeat(self, lucy, frontPassSlot.id); }
      if IsDefined(david) && david != driver { EdgerunnersEncounterCorpoAndFaraday.ForceInstantMountSeat(self, david, backRightSlot.id); }
      if IsDefined(rebecca) && rebecca != driver { EdgerunnersEncounterCorpoAndFaraday.ForceInstantMountSeat(self, rebecca, backLeftSlot.id); }
    }
  }

  public static func AreAllLivingCrewMountedInSuv(self: ref<EdgerunnersEncounterSystem>, castSys: ref<EdgerunnersCastSystem>) -> Bool {
    let gi: GameInstance = self.GetGameInstance();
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

  public static func ReleaseGetawaySuvReservedSeats(self: ref<EdgerunnersEncounterSystem>) -> Void {
    if !IsDefined(self.m_getawaySuv) {
      return;
    }
    let vehAI: ref<AIVehicleAgent> = self.m_getawaySuv.GetAIComponent();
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
    self.m_getawaySeatsReleased = true;
  }

  public static func GetGetawayRouteWaypoint(self: ref<EdgerunnersEncounterSystem>, idx: Int32) -> Vector4 {
    return EdgerunnersConfig.CorpoPlazaGetawayRouteWaypoint(idx);
  }

  public static func IssueGetawayDriveToWaypoint(self: ref<EdgerunnersEncounterSystem>, wp: Vector4, isUpdate: Bool) -> Void {
    if !IsDefined(self.m_getawaySuv) || self.m_getawaySuv.IsDestroyed() {
      return;
    }
    let vehAI: ref<AIVehicleAgent> = self.m_getawaySuv.GetAIComponent();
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
    self.m_getawaySuv.QueueEvent(evt);
  }

  public static func DispatchGetawaySuvDriveOff(self: ref<EdgerunnersEncounterSystem>, now: Float) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    if !IsDefined(self.m_getawaySuv) || self.m_getawaySuv.IsDestroyed() {
      EdgerunnersEncounterCorpoAndFaraday.BeginPostFightFallbackExtraction(self, qs, castSys);
      return;
    }
    let driver: ref<NPCPuppet> = EdgerunnersEncounterCorpoAndFaraday.ResolveLiveGetawayDriver(self, castSys);
    if !IsDefined(driver) {
      EdgerunnersEncounterCorpoAndFaraday.BeginPostFightFallbackExtraction(self, qs, castSys);
      return;
    }
    if IsDefined(castSys) {
      EdgerunnersEncounterCorpoAndFaraday.ClearCrewCombatForExtraction(self, castSys);
    }
    EdgerunnersEncounterCorpoAndFaraday.SetGetawaySuvDoorsLocked(self, true);
    EdgerunnersEncounterCorpoAndFaraday.ReleaseGetawaySuvReservedSeats(self);
    self.m_getawaySuv.ForceBrakesUntilStoppedOrFor(0.0);
    self.m_getawaySuv.TurnEngineOn(true);
    self.m_getawaySuv.PhysicsWakeUp();

    self.m_getawayWaypointIdx = 0;
    self.m_getawayStallTicks = 0;
    self.m_getawayStallCount = 0;
    let firstWp: Vector4 = EdgerunnersEncounterCorpoAndFaraday.GetGetawayRouteWaypoint(self, 0);
    EdgerunnersEncounterCorpoAndFaraday.IssueGetawayDriveToWaypoint(self, firstWp, false);

    self.m_getawaySuvState = 4; // DrivingToMotel
    self.m_getawayDriveStartTime = now;
    self.m_getawayPanicFallbackSent = false;
    if !self.m_getawaySuvVoPlayed && IsDefined(qs) && qs.GetFact(EdgerunnersFacts.FalcoDead()) == 0 {
      let gapAfterLucy: Float = now - self.m_getawayLucyVoTime;
      let needDeferFalco: Bool = (self.m_getawayLucyVoDelayID != GetInvalidDelayID()) || (self.m_getawayLucyVoPlayed && gapAfterLucy < 4.7);
      if needDeferFalco {
        let falcoWait: Float = (self.m_getawayLucyVoDelayID != GetInvalidDelayID()) ? 4.7 : MaxF(0.25, 4.7 - gapAfterLucy);
        let dsFalcoGetaway: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
        if IsDefined(dsFalcoGetaway) {
          if self.m_getawayFalcoVoDelayID != GetInvalidDelayID() {
            dsFalcoGetaway.CancelDelay(self.m_getawayFalcoVoDelayID);
          }
          self.m_getawayFalcoVoDelayID = dsFalcoGetaway.DelayCallback(
            EdgerunnersEncounterDelayCallback.Create(self, 6, 4),
            falcoWait,
            false
          );
        }
      } else {
        let fbFalcoGetaway: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
        if IsDefined(fbFalcoGetaway) {
          self.m_getawaySuvVoPlayed = true;
          fbFalcoGetaway.PlayWave2VoiceLine("Falco", n"Edgerunners2076_VO_falco_001", "Engine's hot—pile in! I'll get the kids out to Sunset Motel.", "er2076_043", 5.8);
        }
      }
    }
    FTLog(s"[Edgerunners2076] DispatchGetawaySuvDriveOff: driving toward Sunset Motel (hijacked=\(self.m_getawayIsHijackedCar)).");
  }

  public static func EjectAmbientVehicleOccupants(self: ref<EdgerunnersEncounterSystem>, veh: ref<VehicleObject>) -> Void {
    if !IsDefined(veh) {
      return;
    }
    let gi: GameInstance = self.GetGameInstance();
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

  public static func TryHijackNearbyAmbientCar(self: ref<EdgerunnersEncounterSystem>, survivors: array<ref<NPCPuppet>>, castSys: ref<EdgerunnersCastSystem>) -> Bool {
    if ArraySize(survivors) == 0 {
      return false;
    }
    let lead: ref<NPCPuppet> = survivors[0];
    if !IsDefined(lead) {
      return false;
    }
    let gi: GameInstance = self.GetGameInstance();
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
              && !EdgerunnersEncounterCorpoAndFaraday.IsTrackedGetawaySuv(self, vehID)
              && !EdgerunnersEncounterMotelAndEndgame.IsTrackedReunionSuv(self, vehID)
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

    EdgerunnersEncounterCorpoAndFaraday.EjectAmbientVehicleOccupants(self, bestVeh);
    self.m_getawaySuv = bestVeh;
    self.m_getawaySuvID = bestVeh.GetEntityID();
    self.m_getawayIsHijackedCar = true;
    self.m_getawaySuvState = 3; // Boarding hijacked car
    self.m_getawayBoardingStartTime = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    self.m_getawayHardMountDone = false;
    self.m_getawaySeatsReleased = false;
    self.m_getawayJogDispatched = false;
    bestVeh.ForceBrakesUntilStoppedOrFor(15.0);
    bestVeh.TurnEngineOn(true);

    EdgerunnersEncounterCorpoAndFaraday.ClearCrewCombatForExtraction(self, castSys);
    EdgerunnersEncounterCorpoAndFaraday.BoardCrewIntoGetawaySuv(self, castSys);
    EdgerunnersEncounterJournalAndDebug.EnsureMonitorRunning(self);
    FTLog(s"[Edgerunners2076] TryHijackNearbyAmbientCar: hijacked ambient vehicle for \(ArraySize(survivors)) survivor(s)!");
    return true;
  }

  public static func BeginPostFightFallbackExtraction(self: ref<EdgerunnersEncounterSystem>, qs: ref<QuestsSystem>, castSys: ref<EdgerunnersCastSystem>) -> Void {
    let survivors: array<ref<NPCPuppet>> = EdgerunnersEncounterCorpoAndFaraday.GatherUnmountedLivingGetawayCrew(self, castSys);
    if ArraySize(survivors) == 0 {
      if IsDefined(qs) {
        qs.SetFact(EdgerunnersFacts.CrewArrivedMotel(), 1);
      }
      EdgerunnersEncounterCorpoAndFaraday.CleanupCorpoPlazaGetawaySuv(self);
      return;
    }
    if !self.m_getawayHijackAttempted {
      self.m_getawayHijackAttempted = true;
      if EdgerunnersEncounterCorpoAndFaraday.TryHijackNearbyAmbientCar(self, survivors, castSys) {
        return;
      }
    }
    self.m_getawaySuvState = 5; // JoggingToMotel
    self.m_getawayJogDispatched = true;
    if IsDefined(castSys) {
      EdgerunnersEncounterCorpoAndFaraday.ClearCrewCombatForExtraction(self, castSys);
      EdgerunnersEncounterCorpoAndFaraday.DispatchCrewJogToBadlands(self, castSys);
    }
    EdgerunnersEncounterJournalAndDebug.EnsureMonitorRunning(self);
    FTLog("[Edgerunners2076] BeginPostFightFallbackExtraction: no hijackable car within 35m -> survivors jogging toward Sunset Motel.");
  }

  public static func OnGetawaySuvDestroyed(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    if !self.m_getawayIsHijackedCar && IsDefined(qs) {
      qs.SetFact(EdgerunnersFacts.GetawaySuvDestroyed(), 1);
    }
    if self.m_getawaySuvState == 5 {
      if !self.m_corpoPlazaActive && !self.m_getawayJogDispatched && IsDefined(castSys) {
        EdgerunnersEncounterCorpoAndFaraday.BeginPostFightFallbackExtraction(self, qs, castSys);
      }
      return;
    }
    self.m_getawaySuvState = 5; // Deferred if mid-fight; hijack or jog post-fight
    if self.m_corpoPlazaActive {
      self.m_getawayJogDispatched = false;
      FTLog("[Edgerunners2076] OnGetawaySuvDestroyed: SUV exploded mid-fight; mounted passengers killed, unmounted crew stays in combat.");
    } else {
      EdgerunnersEncounterCorpoAndFaraday.BeginPostFightFallbackExtraction(self, qs, castSys);
    }
    EdgerunnersEncounterJournalAndDebug.EnsureMonitorRunning(self);
  }

  public static func DispatchCrewJogToBadlands(self: ref<EdgerunnersEncounterSystem>, castSys: ref<EdgerunnersCastSystem>) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let motelPos: Vector4 = EdgerunnersConfig.BadlandsSpawnPosition();
    motelPos.Z = EdgerunnersEncounterJournalAndDebug.ProbeGroundZ(self, motelPos.X, motelPos.Y, motelPos.Z);
    let roles: array<EdgerunnersCastRole>;
    ArrayPush(roles, EdgerunnersCastRole.Falco);
    ArrayPush(roles, EdgerunnersCastRole.Lucy);
    ArrayPush(roles, EdgerunnersCastRole.David);
    ArrayPush(roles, EdgerunnersCastRole.Rebecca);
    let i: Int32 = 0;
    while i < ArraySize(roles) {
      let npc: ref<NPCPuppet> = castSys.GetLivePuppetForRole(roles[i]);
      if EdgerunnersEncounterCorpoAndFaraday.IsUnmountedLivingGetawayCrew(self, gi, npc) {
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

  public static func RequestSoftUnmountGetawayPuppet(self: ref<EdgerunnersEncounterSystem>, npc: ref<NPCPuppet>, veh: ref<VehicleObject>, ws: ref<WorkspotGameSystem>) -> Void {
    if !IsDefined(npc) || npc.IsDead() {
      return;
    }
    let gi: GameInstance = self.GetGameInstance();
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

  public static func DispatchCrewWalkToReunionSlots(self: ref<EdgerunnersEncounterSystem>, castSys: ref<EdgerunnersCastSystem>) -> Void {
    if !IsDefined(castSys) {
      return;
    }
    let gi: GameInstance = self.GetGameInstance();
    let roles: array<EdgerunnersCastRole>;
    ArrayPush(roles, EdgerunnersCastRole.Falco);
    ArrayPush(roles, EdgerunnersCastRole.Lucy);
    ArrayPush(roles, EdgerunnersCastRole.David);
    ArrayPush(roles, EdgerunnersCastRole.Rebecca);
    let i: Int32 = 0;
    while i < ArraySize(roles) {
      let npc: ref<NPCPuppet> = castSys.GetLivePuppetForRole(roles[i]);
      if EdgerunnersEncounterCorpoAndFaraday.IsUnmountedLivingGetawayCrew(self, gi, npc) {
        let slotPos: Vector4 = EdgerunnersEncounterMotelAndEndgame.GetReunionCrewSlotPosition(self, roles[i]);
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

  public static func BeginGetawayMotelArrival(self: ref<EdgerunnersEncounterSystem>, now: Float, qs: ref<QuestsSystem>, castSys: ref<EdgerunnersCastSystem>) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    let ws: ref<WorkspotGameSystem> = GameInstance.GetWorkspotSystem(gi);

    if IsDefined(self.m_getawaySuv) && !self.m_getawaySuv.IsDestroyed() {
      EdgerunnersEncounterCorpoAndFaraday.SetGetawaySuvDoorsLocked(self, false);
      self.m_getawaySuv.ForceBrakesUntilStoppedOrFor(300.0);
      self.m_getawaySuv.TurnEngineOn(false);
      if !self.m_getawayIsHijackedCar && IsDefined(pss) {
        pss.InterruptAllActionAndCommands(self.m_getawaySuv);
      }
    }
    if IsDefined(qs) {
      qs.SetFact(EdgerunnersFacts.CrewArrivedMotel(), 1);
    }

    self.m_getawaySuvState = 6; // ArrivedWalkToPanam
    self.m_getawayArrivedStartTime = now;
    self.m_getawayHardUnmountDone = false;
    self.m_getawayWalkDispatched = false;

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
          EdgerunnersEncounterCorpoAndFaraday.RequestSoftUnmountGetawayPuppet(self, npc, self.m_getawaySuv, ws);
        }
        i += 1;
      }
    }
    FTLog("[Edgerunners2076] BeginGetawayMotelArrival: crew physically arrived at Sunset Motel -> dismounting and walking to Panam.");
  }

  public static func DespawnLivingTransitRole(self: ref<EdgerunnersEncounterSystem>, castSys: ref<EdgerunnersCastSystem>, role: EdgerunnersCastRole) -> Void {
    if !IsDefined(castSys) {
      return;
    }
    let npc: ref<NPCPuppet> = castSys.GetLivePuppetForRole(role);
    if IsDefined(npc) && !npc.IsDead() && !ScriptedPuppet.IsDefeated(npc) {
      castSys.DespawnCastRole(role);
    }
  }

  public static func CompleteTransitViaBubbleLatch(self: ref<EdgerunnersEncounterSystem>, qs: ref<QuestsSystem>, castSys: ref<EdgerunnersCastSystem>) -> Void {
    if IsDefined(qs) {
      qs.SetFact(EdgerunnersFacts.CrewArrivedMotel(), 1);
    }
    EdgerunnersEncounterCorpoAndFaraday.DespawnLivingTransitRole(self, castSys, EdgerunnersCastRole.Falco);
    EdgerunnersEncounterCorpoAndFaraday.DespawnLivingTransitRole(self, castSys, EdgerunnersCastRole.Lucy);
    EdgerunnersEncounterCorpoAndFaraday.DespawnLivingTransitRole(self, castSys, EdgerunnersCastRole.David);
    EdgerunnersEncounterCorpoAndFaraday.DespawnLivingTransitRole(self, castSys, EdgerunnersCastRole.Rebecca);
    EdgerunnersEncounterCorpoAndFaraday.CleanupCorpoPlazaGetawaySuv(self);
    FTLog("[Edgerunners2076] CompleteTransitViaBubbleLatch: transit exceeded streaming bubble -> latched edgerunners_crew_arrived_motel = 1.");
  }

  public static func TickCorpoPlazaGetawaySuv(self: ref<EdgerunnersEncounterSystem>, vPos: Vector4, player: ref<GameObject>, qs: ref<QuestsSystem>, castSys: ref<EdgerunnersCastSystem>) -> Bool {
    if self.m_getawaySuvState == 0 {
      return false;
    }
    let gi: GameInstance = self.GetGameInstance();
    let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    let bubbleDist: Float = EdgerunnersConfig.CorpoPlazaGetawayTransitBubbleDistance();

    if (self.m_getawaySuvState == 2 || self.m_getawaySuvState == 3 || self.m_getawaySuvState == 4)
      && IsDefined(self.m_getawaySuv)
      && self.m_getawaySuv.IsDestroyed() {
      EdgerunnersEncounterCorpoAndFaraday.OnGetawaySuvDestroyed(self);
      return true;
    }

    if self.m_getawaySuvState == 2 && IsDefined(castSys) && IsDefined(self.m_getawaySuv) && !self.m_getawaySuv.IsDestroyed() {
      EdgerunnersEncounterCorpoAndFaraday.EnforceGetawaySeatedWatchdog(self, gi, castSys, false);
      return true;
    }

    if self.m_getawaySuvState == 3 && IsDefined(castSys) {
      if !IsDefined(self.m_getawaySuv) || self.m_getawaySuv.IsDestroyed() {
        EdgerunnersEncounterCorpoAndFaraday.BeginPostFightFallbackExtraction(self, qs, castSys);
        return true;
      }
      EdgerunnersEncounterCorpoAndFaraday.EnforceGetawaySeatedWatchdog(self, gi, castSys, false);
      if !self.m_corpoPlazaActive
        && self.m_getawayIsHijackedCar
        && Vector4.Distance2D(vPos, self.m_getawaySuv.GetWorldPosition()) >= bubbleDist {
        EdgerunnersEncounterCorpoAndFaraday.CompleteTransitViaBubbleLatch(self, qs, castSys);
        return false;
      }
      let driver: ref<NPCPuppet> = EdgerunnersEncounterCorpoAndFaraday.ResolveLiveGetawayDriver(self, castSys);
      if !IsDefined(driver) {
        if IsDefined(qs) {
          qs.SetFact(EdgerunnersFacts.CrewArrivedMotel(), 1);
        }
        EdgerunnersEncounterCorpoAndFaraday.CleanupCorpoPlazaGetawaySuv(self);
        return false;
      }
      if EdgerunnersEncounterCorpoAndFaraday.AreAllLivingCrewMountedInSuv(self, castSys) {
        EdgerunnersEncounterCorpoAndFaraday.DispatchGetawaySuvDriveOff(self, now);
      } else if !self.m_getawayHardMountDone && (now - self.m_getawayBoardingStartTime) >= 8.0 {
        self.m_getawayHardMountDone = true;
        EdgerunnersEncounterCorpoAndFaraday.ForceInstantMountCrewIntoGetawaySuv(self, castSys);
      } else if self.m_getawayHardMountDone && (now - self.m_getawayBoardingStartTime) >= 9.5 {
        EdgerunnersEncounterCorpoAndFaraday.DispatchGetawaySuvDriveOff(self, now);
      }
      return true;
    }

    if self.m_getawaySuvState == 4 {
      if !IsDefined(self.m_getawaySuv) {
        EdgerunnersEncounterCorpoAndFaraday.CompleteTransitViaBubbleLatch(self, qs, castSys);
        return false;
      }
      let vehPos: Vector4 = self.m_getawaySuv.GetWorldPosition();
      let apronPos: Vector4 = EdgerunnersConfig.SunsetMotelRoadApronPosition();
      let motelPos: Vector4 = EdgerunnersConfig.BadlandsSpawnPosition();
      if Vector4.Distance2D(vehPos, apronPos) <= 25.0 || Vector4.Distance2D(vehPos, motelPos) <= 25.0 {
        EdgerunnersEncounterCorpoAndFaraday.BeginGetawayMotelArrival(self, now, qs, castSys);
        return true;
      }
      if Vector4.Distance2D(vPos, vehPos) >= bubbleDist {
        EdgerunnersEncounterCorpoAndFaraday.CompleteTransitViaBubbleLatch(self, qs, castSys);
        return false;
      }
      // Advance progressive road waypoints toward Sunset Motel.
      let maxWpIdx: Int32 = EdgerunnersConfig.CorpoPlazaGetawayRouteWaypointCount() - 1;
      let curWp: Vector4 = EdgerunnersEncounterCorpoAndFaraday.GetGetawayRouteWaypoint(self, self.m_getawayWaypointIdx);
      if IsDefined(castSys) && EdgerunnersEncounterCorpoAndFaraday.EnforceGetawaySeatedWatchdog(self, gi, castSys, true) {
        EdgerunnersEncounterCorpoAndFaraday.IssueGetawayDriveToWaypoint(self, curWp, false);
      }
      if self.m_getawayWaypointIdx < maxWpIdx && Vector4.Distance2D(vehPos, curWp) <= 40.0 {
        self.m_getawayWaypointIdx += 1;
        let nextWp: Vector4 = EdgerunnersEncounterCorpoAndFaraday.GetGetawayRouteWaypoint(self, self.m_getawayWaypointIdx);
        EdgerunnersEncounterCorpoAndFaraday.IssueGetawayDriveToWaypoint(self, nextWp, true);
        self.m_getawayStallTicks = 0;
        self.m_getawayStallCount = 0;
      } else if (now - self.m_getawayDriveStartTime) >= 4.0 && self.m_getawaySuv.GetCurrentSpeed() < 1.5 {
        // Multi-stage stall recovery: lane-offset retry -> advance waypoint -> road nudge / bubble latch.
        self.m_getawayStallTicks += 1;
        if self.m_getawayStallTicks >= 6 {
          self.m_getawayStallTicks = 0;
          self.m_getawayStallCount += 1;
          self.m_getawaySuv.PhysicsWakeUp();
          self.m_getawaySuv.ForceBrakesUntilStoppedOrFor(0.0);
          if self.m_getawayStallCount == 1 {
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
            EdgerunnersEncounterCorpoAndFaraday.IssueGetawayDriveToWaypoint(self, retryWp, false);
          } else if self.m_getawayStallCount == 2 && self.m_getawayWaypointIdx < maxWpIdx {
            self.m_getawayWaypointIdx += 1;
            let skipWp: Vector4 = EdgerunnersEncounterCorpoAndFaraday.GetGetawayRouteWaypoint(self, self.m_getawayWaypointIdx);
            EdgerunnersEncounterCorpoAndFaraday.IssueGetawayDriveToWaypoint(self, skipWp, false);
          } else if self.m_getawayStallCount >= 4 || Vector4.Distance2D(vPos, vehPos) >= 55.0 {
            EdgerunnersEncounterCorpoAndFaraday.CompleteTransitViaBubbleLatch(self, qs, castSys);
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
              nudgePos.Z = EdgerunnersEncounterJournalAndDebug.ProbeGroundZ(self, nudgePos.X, nudgePos.Y, vehPos.Z);
              nudgePos.W = 1.0;
              let nudgeRot: EulerAngles = Vector4.ToRotation(nFwd);
              tpStall.Teleport(self.m_getawaySuv, nudgePos, nudgeRot);
            }
            EdgerunnersEncounterCorpoAndFaraday.IssueGetawayDriveToWaypoint(self, curWp, false);
          }
        }
      } else {
        self.m_getawayStallTicks = 0;
        if self.m_getawaySuv.GetCurrentSpeed() >= 3.0 {
          self.m_getawayStallCount = 0;
        }
      }
      return true;
    }

    if self.m_getawaySuvState == 5 && IsDefined(castSys) {
      if self.m_corpoPlazaActive {
        return true;
      }
      if !self.m_getawayJogDispatched {
        EdgerunnersEncounterCorpoAndFaraday.BeginPostFightFallbackExtraction(self, qs, castSys);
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
        if EdgerunnersEncounterCorpoAndFaraday.IsUnmountedLivingGetawayCrew(self, gi, npc) {
          let npcPos: Vector4 = npc.GetWorldPosition();
          if Vector4.Distance2D(npcPos, motelPos5) <= 25.0 {
            anyArrivedMotel = true;
          } else if Vector4.Distance2D(vPos, npcPos) < bubbleDist {
            anyNear = true;
          } else {
            EdgerunnersEncounterCorpoAndFaraday.DespawnLivingTransitRole(self, castSys, roles[i]);
          }
        }
        i += 1;
      }
      if anyArrivedMotel {
        if IsDefined(qs) {
          qs.SetFact(EdgerunnersFacts.CrewArrivedMotel(), 1);
        }
        EdgerunnersEncounterCorpoAndFaraday.ClearCrewCombatForExtraction(self, castSys);
        EdgerunnersEncounterCorpoAndFaraday.DispatchCrewWalkToReunionSlots(self, castSys);
        EdgerunnersEncounterCorpoAndFaraday.CleanupCorpoPlazaGetawaySuv(self);
        FTLog("[Edgerunners2076] TickCorpoPlazaGetawaySuv: jogging crew reached Sunset Motel -> handing off to reunion hangout.");
        return false;
      }
      if !anyNear {
        EdgerunnersEncounterCorpoAndFaraday.CompleteTransitViaBubbleLatch(self, qs, castSys);
        return false;
      }
      return true;
    }

    if self.m_getawaySuvState == 6 && IsDefined(castSys) {
      let elapsed: Float = now - self.m_getawayArrivedStartTime;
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
          if !self.m_getawayHardUnmountDone && elapsed >= 2.5 {
            EdgerunnersEncounterCorpoAndFaraday.ForceHardUnmountPuppetFromVehicle(self, npc6, self.m_getawaySuv);
          } else {
            anyStillMounted = true;
          }
        }
        r6 += 1;
      }
      if !self.m_getawayHardUnmountDone && elapsed >= 2.5 {
        self.m_getawayHardUnmountDone = true;
        if IsDefined(self.m_getawaySuv) {
          let noDrvEvt6: ref<AIEvent> = new AIEvent();
          noDrvEvt6.name = n"NoDriver";
          self.m_getawaySuv.QueueEvent(noDrvEvt6);
        }
        anyStillMounted = false;
      }
      if !anyStillMounted {
        if !self.m_getawayWalkDispatched {
          self.m_getawayWalkDispatched = true;
          EdgerunnersEncounterCorpoAndFaraday.ClearCrewCombatForExtraction(self, castSys);
          EdgerunnersEncounterCorpoAndFaraday.DispatchCrewWalkToReunionSlots(self, castSys);
        }
        // Adopt intact non-hijacked SUV into reunion tracking so TickSunsetMotelReunion does not double-spawn it.
        if !self.m_getawayIsHijackedCar && IsDefined(self.m_getawaySuv) && !self.m_getawaySuv.IsDestroyed() {
          self.m_reunionSuv = self.m_getawaySuv;
          self.m_reunionSuvID = self.m_getawaySuvID;
        }
        let emptyID6: EntityID;
        self.m_getawaySuvState = 0;
        self.m_getawaySuvRequestID = 0u;
        self.m_getawaySuv = null;
        self.m_getawaySuvID = emptyID6;
        self.m_getawayFalco = null;
        self.m_getawayFalcoID = emptyID6;
        self.m_getawayLucy = null;
        self.m_getawayLucyID = emptyID6;
        self.m_getawayIsHijackedCar = false;
        self.m_getawayHijackAttempted = false;
        self.m_getawayWaypointIdx = 0;
        self.m_getawayStallTicks = 0;
        self.m_getawayStallCount = 0;
        self.m_getawayHardUnmountDone = false;
        self.m_getawayWalkDispatched = false;
        return false;
      }
      return true;
    }

    return true;
  }

  public static func CleanupCorpoPlazaGetawaySuv(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    if IsDefined(pss) {
      if self.m_getawaySuvRequestID != 0u {
        pss.CancelSpawnRequest(self.m_getawaySuvRequestID);
      }
      if !self.m_getawayIsHijackedCar && IsDefined(self.m_getawaySuv) {
        pss.RequestDespawnVehicleAndPassengers(self.m_getawaySuv);
      }
    }
    let emptyID: EntityID;
    self.m_getawaySuvState = 0;
    self.m_getawaySuvRequestID = 0u;
    self.m_getawaySuv = null;
    self.m_getawaySuvID = emptyID;
    self.m_getawayFalco = null;
    self.m_getawayFalcoID = emptyID;
    self.m_getawayLucy = null;
    self.m_getawayLucyID = emptyID;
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
  }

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

  public static func IsTrackedFaradayEntity(self: ref<EdgerunnersEncounterSystem>, id: EntityID) -> Bool {
    return EntityID.IsDefined(id) && EntityID.IsDefined(self.m_faradayID) && Equals(self.m_faradayID, id);
  }

  public static func IsTrackedTraumaAv(self: ref<EdgerunnersEncounterSystem>, id: EntityID) -> Bool {
    return EntityID.IsDefined(id) && EntityID.IsDefined(self.m_traumaAvID) && Equals(self.m_traumaAvID, id);
  }

  public static func IsTrackedTraumaAvObject(self: ref<EdgerunnersEncounterSystem>, veh: wref<VehicleObject>) -> Bool {
    if !IsDefined(veh) {
      return false;
    }
    if veh.GetRecordID() == t"Vehicle.Edgerunners2076_TraumaAV" {
      return true;
    }
    return EdgerunnersEncounterCorpoAndFaraday.IsTrackedTraumaAv(self, veh.GetEntityID());
  }

  public static func OnEdgerunnersTraumaAvAttachedRequest(self: ref<EdgerunnersEncounterSystem>, request: ref<EdgerunnersTraumaAvAttachedRequest>) -> Void {
    if !IsDefined(request) || !IsDefined(request.av) {
      return;
    }
    let av: ref<VehicleObject> = request.av;
    self.m_attachedTraumaAv = av;
    if self.m_faradayEvacState == 0 {
      let avObj: ref<AVObject> = av as AVObject;
      if IsDefined(avObj) {
        avObj.TurnOffThrusters();
      }
      let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(self.GetGameInstance());
      if IsDefined(tp) {
        let zeroRot: EulerAngles;
        tp.Teleport(av, EdgerunnersConfig.CorpoPlazaTraumaAvParkPosition(), zeroRot);
      }
      FTLog("[Edgerunners2076] OnEdgerunnersTraumaAvAttachedRequest: cached & parked Trauma Team AV underground (idle).");
    } else if self.m_faradayEvacState == 1 && !IsDefined(self.m_traumaAv) {
      EdgerunnersEncounterCorpoAndFaraday.InitializeTraumaAvForDescent(self, av);
    }
  }

  public static func CancelFaradayEvacDelays(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(self.GetGameInstance());
    if self.m_faradayFlightDelayID != GetInvalidDelayID() {
      if IsDefined(ds) { ds.CancelCallback(self.m_faradayFlightDelayID); }
      self.m_faradayFlightDelayID = GetInvalidDelayID();
    }
    if self.m_faradaySettleDelayID != GetInvalidDelayID() {
      if IsDefined(ds) { ds.CancelCallback(self.m_faradaySettleDelayID); }
      self.m_faradaySettleDelayID = GetInvalidDelayID();
    }
    if self.m_traumaAvWreckDelayID != GetInvalidDelayID() {
      if IsDefined(ds) { ds.CancelCallback(self.m_traumaAvWreckDelayID); }
      self.m_traumaAvWreckDelayID = GetInvalidDelayID();
    }
  }

  public static func UnregisterFaradayLiveMappin(self: ref<EdgerunnersEncounterSystem>) -> Void {
    if self.m_hasFaradayLiveMappin {
      let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(self.GetGameInstance());
      if IsDefined(ms) {
        ms.UnregisterMappin(self.m_faradayLiveMappinID);
      }
      self.m_hasFaradayLiveMappin = false;
      self.m_faradayLiveMappinOnAv = false;
    }
  }

  public static func RegisterFaradayLiveMappinOnObject(self: ref<EdgerunnersEncounterSystem>, targetObj: ref<GameObject>, label: String, onAv: Bool) -> Void {
    EdgerunnersEncounterCorpoAndFaraday.UnregisterFaradayLiveMappin(self);
    if !IsDefined(targetObj) {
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
    data.debugCaption = label;
    data.scriptData = EdgerunnersWorldPinData.Create(label, true, true);
    let pos: Vector4 = targetObj.GetWorldPosition();
    pos.Z += onAv ? 3.5 : 2.1;
    self.m_faradayLiveMappinID = ms.RegisterMappin(data, pos);
    self.m_hasFaradayLiveMappin = true;
    self.m_faradayLiveMappinOnAv = onAv;
  }

  public static func ClearFaradayEvacTrackingOnly(self: ref<EdgerunnersEncounterSystem>) -> Void {
    EdgerunnersEncounterCorpoAndFaraday.CancelFaradayEvacDelays(self);
    let emptyID: EntityID;
    self.m_faradayEvacState = 0;
    self.m_faradayRequestID = 0u;
    self.m_faradayPuppet = null;
    self.m_faradayID = emptyID;
    self.m_faradayBoarded = false;
    self.m_faradayLimpDispatched = false;
    self.m_faradayLastPos = EdgerunnersConfig.CorpoPlazaFaradaySpawnPosition();
    self.m_faradayLastHpPct = 25.0;
    self.m_faradayFlightNoAvTicks = 0;
    self.m_faradaySuppressFootBanner = false;
    self.m_traumaMedicReqID = 0u;
    self.m_traumaMedicPuppet = null;
    self.m_traumaAvRequestID = 0u;
    self.m_traumaAvFallbackTried = false;
    self.m_traumaAv = null;
    self.m_traumaAvID = emptyID;
    self.m_traumaAvHp = EdgerunnersConfig.TraumaAvMaxHp();
    self.m_traumaAvDestroyed = false;
    self.m_traumaAvBrakeStalls = 0;
    self.m_traumaAvBrakePauseUntil = 0.0;
    ArrayClear(self.m_traumaEscortReqIDs);
    ArrayClear(self.m_traumaEscortPuppets);
    ArrayClear(self.m_traumaEscortIDs);
    self.m_traumaEscortSpawned = false;
    self.m_traumaMedicPickupSent = false;
    self.m_traumaAvFlightStartTime = 0.0;
    self.m_traumaAvFlightDuration = 0.0;
    self.m_traumaAvYaw = -125.0;
    self.m_traumaAvAbortedLiftoffAt = 0.0;
    self.m_hasFaradayLiveMappin = false;
    self.m_faradayLiveMappinOnAv = false;
  }

  public static func CleanupFaradayEvacEncounter(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    EdgerunnersEncounterCorpoAndFaraday.CancelFaradayEvacDelays(self);
    EdgerunnersEncounterCorpoAndFaraday.UnregisterFaradayLiveMappin(self);
    if IsDefined(pss) {
      if self.m_faradayRequestID != 0u { pss.CancelSpawnRequest(self.m_faradayRequestID); }
      let ri: Int32 = 0;
      while ri < ArraySize(self.m_traumaEscortReqIDs) {
        if self.m_traumaEscortReqIDs[ri] != 0u {
          pss.CancelSpawnRequest(self.m_traumaEscortReqIDs[ri]);
        }
        ri += 1;
      }
      if EntityID.IsDefined(self.m_faradayID) { pss.RequestDespawn(self.m_faradayID); }
      let ei: Int32 = 0;
      while ei < ArraySize(self.m_traumaEscortIDs) {
        if EntityID.IsDefined(self.m_traumaEscortIDs[ei]) {
          pss.RequestDespawn(self.m_traumaEscortIDs[ei]);
        }
        ei += 1;
      }
    }
    EdgerunnersEncounterCorpoAndFaraday.ParkCorpoPlazaTraumaAvUnderground(self);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if IsDefined(stateSys) {
      stateSys.StopFaradayEvacCountdown();
    }
    EdgerunnersEncounterCorpoAndFaraday.ClearFaradayEvacTrackingOnly(self);
  }

  public static func StartCorpoPlazaFaradayEvac(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    if !IsDefined(qs) || !IsDefined(stateSys) || !IsDefined(pss) {
      return;
    }
    if qs.GetFact(EdgerunnersFacts.FaradayKilled()) == 1
      || qs.GetFact(EdgerunnersFacts.FaradayEscaped()) == 1
      || self.m_faradayEvacState != 0 {
      return;
    }
    EdgerunnersEncounterCorpoAndFaraday.ClearFaradayEvacTrackingOnly(self);
    self.m_faradayEvacState = 1; // Descending
    self.m_traumaAvHp = EdgerunnersConfig.TraumaAvMaxHp();
    self.m_traumaAvDestroyed = false;

    let faradayPos: Vector4 = EdgerunnersConfig.CorpoPlazaFaradaySpawnPosition();
    faradayPos.Z = EdgerunnersEncounterJournalAndDebug.ProbeGroundZ(self, faradayPos.X, faradayPos.Y, faradayPos.Z);
    self.m_faradayLastPos = faradayPos;
    let landingPos: Vector4 = EdgerunnersConfig.CorpoPlazaTraumaAvLandingPosition();
    landingPos.Z = EdgerunnersEncounterJournalAndDebug.ProbeGroundZ(self, landingPos.X, landingPos.Y, landingPos.Z);
    let startAvPos: Vector4 = landingPos;
    startAvPos.Z = landingPos.Z + EdgerunnersConfig.TraumaAvDescentHeight();

    self.m_traumaAvFlightStartPos = startAvPos;
    self.m_traumaAvFlightEndPos = landingPos;
    self.m_traumaAvFlightStartTime = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    self.m_traumaAvFlightDuration = EdgerunnersConfig.TraumaAvDescentDuration();
    self.m_traumaAvYaw = -125.0;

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
    self.m_faradayRequestID = pss.RequestUnitSpawn(fRec, fXform);

    self.m_traumaAvRequestID = 0u;
    self.m_traumaAvFallbackTried = false;
    let boundAv: Bool = EdgerunnersEncounterCorpoAndFaraday.TryBindCorpoPlazaTraumaAv(self);

    stateSys.StartFaradayEvacCountdown();
    EdgerunnersEncounterJournalAndDebug.SyncHudTrackerIfChanged(self);
    EdgerunnersEncounterJournalAndDebug.PushFaradayHudBarNow(self);
    EdgerunnersEncounterJournalAndDebug.SyncEdgerunnersJournalStage(self);
    EdgerunnersEncounterCorpoAndFaraday.ScheduleNextFaradayFlightTick(self);
    FTLog(s"[Edgerunners2076] StartCorpoPlazaFaradayEvac: faradayReq=\(self.m_faradayRequestID) avBound=\(boundAv)");
  }

  public static func ResolveCorpoPlazaTraumaAv(self: ref<EdgerunnersEncounterSystem>) -> ref<VehicleObject> {
    let gi: GameInstance = self.GetGameInstance();
    let emptyNames: array<CName>;
    let entRef: EntityReference = CreateEntityReference(EdgerunnersConfig.CorpoPlazaTraumaAvNodeRef(), emptyNames);
    let globalRef: GlobalNodeRef = ResolveNodeRef(entRef.reference, Cast<GlobalNodeRef>(GlobalNodeID.GetRoot()));
    if !GlobalNodeRef.IsDefined(globalRef) {
      return null;
    }
    return GameInstance.FindEntityByID(gi, Cast<EntityID>(globalRef)) as VehicleObject;
  }

  public static func TryBindCorpoPlazaTraumaAv(self: ref<EdgerunnersEncounterSystem>) -> Bool {
    if IsDefined(self.m_traumaAv) && !self.m_traumaAv.IsDestroyed() && EntityID.IsDefined(self.m_traumaAvID) {
      return true;
    }
    let av: ref<VehicleObject> = self.m_attachedTraumaAv;
    if !IsDefined(av) || av.IsDestroyed() {
      av = EdgerunnersEncounterCorpoAndFaraday.ResolveCorpoPlazaTraumaAv(self);
    }
    if !IsDefined(av) || av.IsDestroyed() {
      return false;
    }
    EdgerunnersEncounterCorpoAndFaraday.InitializeTraumaAvForDescent(self, av);
    return true;
  }

  public static func InitializeTraumaAvForDescent(self: ref<EdgerunnersEncounterSystem>, av: ref<VehicleObject>) -> Void {
    if !IsDefined(av) || av.IsDestroyed() {
      return;
    }
    let gi: GameInstance = self.GetGameInstance();
    self.m_attachedTraumaAv = av;
    self.m_traumaAv = av;
    self.m_traumaAvID = av.GetEntityID();
    let gm: ref<GodModeSystem> = GameInstance.GetGodModeSystem(gi);
    if IsDefined(gm) {
      gm.ClearGodMode(self.m_traumaAvID, n"EdgerunnersTraumaAv");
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
    self.m_traumaAvFlightStartTime = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(gi);
    if IsDefined(tp) {
      let rot: EulerAngles;
      rot.Yaw = self.m_traumaAvYaw;
      tp.Teleport(av, self.m_traumaAvFlightStartPos, rot);
    }
    FTLog("[Edgerunners2076] Initialized worldPopulationSpawnerNode Trauma Team AV (descending from Z+85m).");
  }

  public static func ParkCorpoPlazaTraumaAvUnderground(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let av: ref<VehicleObject> = self.m_traumaAv;
    if !IsDefined(av) {
      av = self.m_attachedTraumaAv;
    }
    if !IsDefined(av) {
      av = EdgerunnersEncounterCorpoAndFaraday.ResolveCorpoPlazaTraumaAv(self);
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

  public static func ApplyFaradayWoundedSetup(self: ref<EdgerunnersEncounterSystem>, npc: ref<NPCPuppet>) -> Void {
    if !IsDefined(npc) || npc.IsDead() {
      return;
    }
    let gi: GameInstance = self.GetGameInstance();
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
      sps.RequestSettingStatPoolValue(Cast<StatsObjectID>(npc.GetEntityID()), gamedataStatPoolType.Health, ClampF(self.m_faradayLastHpPct, 5.0, 25.0), null);
    }
    StatusEffectHelper.ApplyStatusEffect(npc, t"BaseStatusEffect.CrippledLegLeft");
    EdgerunnersEncounterCorpoAndFaraday.DispatchFaradayLimpToPad(self, npc);
  }

  public static func DispatchFaradayLimpToPad(self: ref<EdgerunnersEncounterSystem>, npc: ref<NPCPuppet>) -> Void {
    if !IsDefined(npc) || npc.IsDead() {
      return;
    }
    let padPos: Vector4 = EdgerunnersConfig.CorpoPlazaTraumaAvLandingPosition();
    padPos.Z = EdgerunnersEncounterJournalAndDebug.ProbeGroundZ(self, padPos.X, padPos.Y, padPos.Z);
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
    self.m_faradayLimpDispatched = true;
  }

  public static func OnFaradaySettleTick(self: ref<EdgerunnersEncounterSystem>) -> Void {
    self.m_faradaySettleDelayID = GetInvalidDelayID();
    if IsDefined(self.m_faradayPuppet) && !self.m_faradayPuppet.IsDead() && !self.m_faradayBoarded {
      EdgerunnersEncounterCorpoAndFaraday.ApplyFaradayWoundedSetup(self, self.m_faradayPuppet);
    }
  }

  public static func SpawnTraumaTeamEscort(self: ref<EdgerunnersEncounterSystem>) -> Void {
    if self.m_traumaEscortSpawned || self.m_traumaAvDestroyed {
      return;
    }
    self.m_traumaEscortSpawned = true;
    let gi: GameInstance = self.GetGameInstance();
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
      sp.Z = EdgerunnersEncounterJournalAndDebug.ProbeGroundZ(self, sp.X, sp.Y, padPos.Z);
      sp.W = 1.0;
      let xf: WorldTransform;
      WorldTransform.SetPosition(xf, sp);
      let rec: TweakDBID = i == 2 ? medicRec : guardRec;
      let req: Uint32 = pss.RequestUnitSpawn(rec, xf);
      if req != 0u {
        ArrayPush(self.m_traumaEscortReqIDs, req);
        if i == 2 {
          self.m_traumaMedicReqID = req;
        }
      }
      i += 1;
    }
  }

  public static func TryHandleFaradayEvacSpawnFinished(self: ref<EdgerunnersEncounterSystem>, requestResult: SpawnRequestResult) -> Bool {
    if self.m_faradayEvacState == 0 {
      return false;
    }
    let gi: GameInstance = self.GetGameInstance();
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    if self.m_faradayRequestID != 0u && requestResult.requestID == self.m_faradayRequestID {
      self.m_faradayRequestID = 0u;
      if requestResult.success && ArraySize(requestResult.spawnedObjects) > 0 {
        let npc: ref<NPCPuppet> = requestResult.spawnedObjects[0] as NPCPuppet;
        if IsDefined(npc) {
          self.m_faradayPuppet = npc;
          self.m_faradayID = npc.GetEntityID();
          EdgerunnersEncounterCorpoAndFaraday.ApplyFaradayWoundedSetup(self, npc);
          EdgerunnersEncounterCorpoAndFaraday.RegisterFaradayLiveMappinOnObject(self, npc, "Faraday", false);
          let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
          if IsDefined(ds) {
            self.m_faradaySettleDelayID = ds.DelayCallback(EdgerunnersEncounterDelayCallback.Create(self, 9), 0.5, false);
          }
          if !self.m_faradayEvacVoPlayed {
            let fbFarEvac: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
            if IsDefined(fbFarEvac) {
              self.m_faradayEvacVoPlayed = true;
              fbFarEvac.PlayWave2VoiceLine("Faraday", n"Edgerunners2076_VO_faraday_001", "Trauma Team! Platinum priority—get that AV down here NOW!", "er2076_045", 4.5);
            }
          }
          FTLog("[Edgerunners2076] Spawned wounded Faraday on Arasaka-side Corpo Plaza.");
        }
      }
      return true;
    }
    let ei: Int32 = 0;
    while ei < ArraySize(self.m_traumaEscortReqIDs) {
      if self.m_traumaEscortReqIDs[ei] == requestResult.requestID {
        self.m_traumaEscortReqIDs[ei] = 0u;
        if requestResult.success && ArraySize(requestResult.spawnedObjects) > 0 {
          let escort: ref<NPCPuppet> = requestResult.spawnedObjects[0] as NPCPuppet;
          if IsDefined(escort) {
            AISquadHelper.LeaveAllSquads(escort);
            let eAgent: ref<AttitudeAgent> = escort.GetAttitudeAgent();
            if IsDefined(eAgent) {
              eAgent.SetAttitudeGroupUnsavable(n"er2076_trauma_escort");
              if IsDefined(self.m_faradayPuppet) && IsDefined(self.m_faradayPuppet.GetAttitudeAgent()) {
                eAgent.SetAttitudeTowards(self.m_faradayPuppet.GetAttitudeAgent(), EAIAttitude.AIA_Friendly);
              }
            }
            ArrayPush(self.m_traumaEscortPuppets, escort);
            ArrayPush(self.m_traumaEscortIDs, escort.GetEntityID());
            if self.m_traumaMedicReqID != 0u && requestResult.requestID == self.m_traumaMedicReqID {
              self.m_traumaMedicPuppet = escort;
              self.m_traumaMedicReqID = 0u;
            }
          }
        }
        return true;
      }
      ei += 1;
    }
    return false;
  }

  public static func ScheduleNextFaradayFlightTick(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(self.GetGameInstance());
    if !IsDefined(ds) {
      return;
    }
    if self.m_faradayFlightDelayID != GetInvalidDelayID() {
      ds.CancelCallback(self.m_faradayFlightDelayID);
      self.m_faradayFlightDelayID = GetInvalidDelayID();
    }
    self.m_faradayFlightDelayID = ds.DelayCallback(EdgerunnersEncounterDelayCallback.Create(self, 8), 0.04, false);
  }

  public static func OnFaradayFlightTick(self: ref<EdgerunnersEncounterSystem>) -> Void {
    self.m_faradayFlightDelayID = GetInvalidDelayID();
    if self.m_faradayEvacState == 0 || self.m_traumaAvDestroyed {
      return;
    }
    let gi: GameInstance = self.GetGameInstance();
    let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    if self.m_faradayEvacState == 5 && now < self.m_traumaAvAbortedLiftoffAt {
      EdgerunnersEncounterCorpoAndFaraday.ScheduleNextFaradayFlightTick(self);
      return;
    }
    if self.m_faradayEvacState == 1 || self.m_faradayEvacState == 4 || self.m_faradayEvacState == 5 {
      if self.m_faradayEvacState == 1 && (!IsDefined(self.m_traumaAv) || self.m_traumaAv.IsDestroyed()) {
        EdgerunnersEncounterCorpoAndFaraday.TryBindCorpoPlazaTraumaAv(self);
      }
      if IsDefined(self.m_traumaAv) && !self.m_traumaAv.IsDestroyed() {
        self.m_faradayFlightNoAvTicks = 0;
        if self.m_faradayEvacState == 4 && now < self.m_traumaAvBrakePauseUntil {
          self.m_traumaAvFlightStartTime += 0.04;
          EdgerunnersEncounterCorpoAndFaraday.ScheduleNextFaradayFlightTick(self);
          return;
        }
        let elapsed: Float = MaxF(0.0, now - self.m_traumaAvFlightStartTime);
        let dur: Float = MaxF(1.0, self.m_traumaAvFlightDuration);
        let t: Float = ClampF(elapsed / dur, 0.0, 1.0);
        let eased: Float = (self.m_faradayEvacState == 1)
          ? (1.0 - (1.0 - t) * (1.0 - t))
          : (t * t);
        let curPos: Vector4;
        curPos.X = self.m_traumaAvFlightStartPos.X + (self.m_traumaAvFlightEndPos.X - self.m_traumaAvFlightStartPos.X) * eased;
        curPos.Y = self.m_traumaAvFlightStartPos.Y + (self.m_traumaAvFlightEndPos.Y - self.m_traumaAvFlightStartPos.Y) * eased;
        curPos.Z = self.m_traumaAvFlightStartPos.Z + (self.m_traumaAvFlightEndPos.Z - self.m_traumaAvFlightStartPos.Z) * eased;
        curPos.W = 1.0;
        let rot: EulerAngles;
        rot.Yaw = self.m_traumaAvYaw;
        let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(gi);
        if IsDefined(tp) {
          tp.Teleport(self.m_traumaAv, curPos, rot);
        }
        if self.m_hasFaradayLiveMappin && self.m_faradayLiveMappinOnAv {
          let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(gi);
          if IsDefined(ms) {
            let pinPos: Vector4 = curPos;
            pinPos.Z += 3.5;
            ms.SetMappinPosition(self.m_faradayLiveMappinID, pinPos);
          }
        }
        if t >= 1.0 {
          if self.m_faradayEvacState == 1 {
            self.m_faradayEvacState = 2; // LandedPerimeter
            let audioSys: ref<AudioSystem> = GameInstance.GetAudioSystem(gi);
            if IsDefined(audioSys) {
              audioSys.Play(n"av_maxtac_hover_idle");
            }
            EdgerunnersEncounterCorpoAndFaraday.SpawnTraumaTeamEscort(self);
            FTLog("[Edgerunners2076] Trauma Team AV landed on Arasaka-side plaza; deploying escort.");
          } else if self.m_faradayEvacState == 4 {
            EdgerunnersEncounterCorpoAndFaraday.OnFaradayAvEscaped(self);
          } else if self.m_faradayEvacState == 5 {
            EdgerunnersEncounterCorpoAndFaraday.CleanupFaradayEvacEncounter(self);
          }
          return;
        }
      } else {
        if self.m_faradayEvacState == 4 {
          EdgerunnersEncounterCorpoAndFaraday.OnFaradayAvEscaped(self);
          return;
        }
        if self.m_faradayEvacState == 5 {
          EdgerunnersEncounterCorpoAndFaraday.CleanupFaradayEvacEncounter(self);
          return;
        }
        if self.m_faradayEvacState == 1 {
          self.m_faradayFlightNoAvTicks += 1;
          if self.m_faradayFlightNoAvTicks >= 125 {
            self.m_faradayEvacState = 2;
            EdgerunnersEncounterCorpoAndFaraday.SpawnTraumaTeamEscort(self);
            FTLog("[Edgerunners2076] OnFaradayFlightTick: AV unavailable after ~5s; falling back to State 2 (on-foot perimeter).");
            return;
          }
        }
      }
      EdgerunnersEncounterCorpoAndFaraday.ScheduleNextFaradayFlightTick(self);
    }
  }

  public static func BoardFaradayIntoTraumaAv(self: ref<EdgerunnersEncounterSystem>) -> Void {
    if self.m_faradayBoarded {
      return;
    }
    self.m_faradayBoarded = true;
    let gi: GameInstance = self.GetGameInstance();
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    if IsDefined(pss) {
      if EntityID.IsDefined(self.m_faradayID) {
        pss.RequestDespawn(self.m_faradayID);
      }
      let i: Int32 = 0;
      while i < ArraySize(self.m_traumaEscortIDs) {
        if EntityID.IsDefined(self.m_traumaEscortIDs[i]) {
          pss.RequestDespawn(self.m_traumaEscortIDs[i]);
        }
        i += 1;
      }
    }
    let emptyID: EntityID;
    self.m_faradayPuppet = null;
    self.m_faradayID = emptyID;
    ArrayClear(self.m_traumaEscortPuppets);
    ArrayClear(self.m_traumaEscortIDs);
    if IsDefined(self.m_traumaAv) && !self.m_traumaAvDestroyed {
      EdgerunnersEncounterCorpoAndFaraday.RegisterFaradayLiveMappinOnObject(self, self.m_traumaAv, "Trauma Team AV (Faraday)", true);
    }
  }

  public static func OnFaradayEvacCountdownExpired(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if !IsDefined(qs) || qs.GetFact(EdgerunnersFacts.FaradayKilled()) == 1 || self.m_traumaAvDestroyed || self.m_faradayEvacState == 0 {
      return;
    }
    EdgerunnersEncounterCorpoAndFaraday.BoardFaradayIntoTraumaAv(self);
    self.m_faradayEvacState = 4; // LiftoffEscape
    let startPos: Vector4 = IsDefined(self.m_traumaAv) ? self.m_traumaAv.GetWorldPosition() : EdgerunnersConfig.CorpoPlazaTraumaAvLandingPosition();
    let escOff: Vector4 = EdgerunnersConfig.TraumaAvEscapeOffset();
    let endPos: Vector4;
    endPos.X = startPos.X + escOff.X;
    endPos.Y = startPos.Y + escOff.Y;
    endPos.Z = startPos.Z + escOff.Z;
    endPos.W = 1.0;
    self.m_traumaAvFlightStartPos = startPos;
    self.m_traumaAvFlightEndPos = endPos;
    self.m_traumaAvFlightStartTime = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    self.m_traumaAvFlightDuration = EdgerunnersConfig.TraumaAvLiftoffDuration();
    let audioSys: ref<AudioSystem> = GameInstance.GetAudioSystem(gi);
    if IsDefined(audioSys) {
      audioSys.Play(n"av_maxtac_start_ascent");
    }
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if IsDefined(fb) {
      fb.ShowWarningBanner("TRAUMA TEAM AV LIFTING OFF — SHOOT IT DOWN OR SELF-DESTRUCT!", 4.5, SimpleMessageType.Boss, true);
    }
    EdgerunnersEncounterCorpoAndFaraday.ScheduleNextFaradayFlightTick(self);
    FTLog("[Edgerunners2076] Faraday Trauma Team AV lifting off (State 4, shootdown still counts as success).");
  }

  public static func OnFaradayAvEscaped(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if IsDefined(stateSys) {
      stateSys.RecordFaradayEscaped();
    }
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if IsDefined(fb) {
      fb.ShowWarningBanner("FARADAY ESCAPED VIA TRAUMA TEAM AV — OPTIONAL OBJECTIVE FAILED", 4.5, SimpleMessageType.Negative, true);
    }
    EdgerunnersEncounterCorpoAndFaraday.CleanupFaradayEvacEncounter(self);
    EdgerunnersEncounterJournalAndDebug.SyncEdgerunnersJournalStage(self);
    FTLog("[Edgerunners2076] Faraday escaped via Trauma Team AV -> 04d_finish_faraday Failed.");
  }

  public static func ApplyTraumaAvPlayerDamage(self: ref<EdgerunnersEncounterSystem>, dmg: Float, instigator: wref<GameObject>) -> Void {
    if self.m_faradayEvacState == 0 || self.m_traumaAvDestroyed {
      return;
    }
    self.m_traumaAvHp -= MaxF(0.0, dmg);
    let maxHp: Float = EdgerunnersConfig.TraumaAvMaxHp();
    let pct: Float = ClampF((self.m_traumaAvHp / maxHp) * 100.0, 0.0, 100.0);
    if IsDefined(self.m_traumaAv) {
      let sps: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(self.GetGameInstance());
      if IsDefined(sps) {
        sps.RequestSettingStatPoolValue(Cast<StatsObjectID>(self.m_traumaAvID), gamedataStatPoolType.Health, pct, instigator);
      }
    }
    if pct <= 70.0 && self.m_traumaAvHp > 0.0 && !self.m_faradayAvUnderFireVoPlayed {
      let fbFarDmg: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(self.GetGameInstance());
      if IsDefined(fbFarDmg) {
        self.m_faradayAvUnderFireVoPlayed = true;
        fbFarDmg.PlayWave2VoiceLine("Faraday", n"Edgerunners2076_VO_faraday_002", "No, no—override the thrusters! Pull up before that merc shoots us down!", "er2076_046", 5.0);
      }
    }
    if self.m_traumaAvHp <= 0.0 {
      EdgerunnersEncounterCorpoAndFaraday.DetonateTraumaAv(self, instigator);
    }
  }

  public static func ApplyTraumaAvBrakeStall(self: ref<EdgerunnersEncounterSystem>) -> Int32 {
    if self.m_faradayEvacState == 0 || self.m_faradayEvacState == 5 || self.m_faradayEvacState == 6 || self.m_traumaAvDestroyed {
      return 0;
    }
    let gi: GameInstance = self.GetGameInstance();
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if self.m_traumaAvBrakeStalls >= 2 {
      if IsDefined(fb) {
        fb.ShowOnscreenMessage("TRAUMA AV THRUSTERS ALREADY REBOOTING", 2.5);
      }
      return 0;
    }
    self.m_traumaAvBrakeStalls += 1;
    let addedSec: Int32 = 0;
    let bannerMsg: String = "TRAUMA AV THRUSTERS STALLED (+15s)";
    if self.m_faradayEvacState == 4 {
      self.m_traumaAvBrakePauseUntil = EngineTime.ToFloat(GameInstance.GetSimTime(gi)) + 4.5;
      bannerMsg = "TRAUMA AV THRUSTERS STALLED (4.5s)";
    } else if IsDefined(stateSys) {
      addedSec = stateSys.AddFaradayEvacSeconds(EdgerunnersConfig.FaradayEvacBrakeStallSeconds());
    }
    if IsDefined(self.m_traumaAv) {
      GameObjectEffectHelper.StartEffectEvent(self.m_traumaAv, n"damage_sparks", false, null);
    }
    if IsDefined(fb) {
      fb.ShowWarningBanner(bannerMsg, 3.5, SimpleMessageType.Neutral, true);
      if !self.m_faradayAvUnderFireVoPlayed {
        self.m_faradayAvUnderFireVoPlayed = true;
        fb.PlayWave2VoiceLine("Faraday", n"Edgerunners2076_VO_faraday_002", "No, no—override the thrusters! Pull up before that merc shoots us down!", "er2076_046", 5.0);
      }
    }
    FTLog(s"[Edgerunners2076] ApplyTraumaAvBrakeStall: stalls=\(self.m_traumaAvBrakeStalls) newSecLeft=\(addedSec)");
    return addedSec;
  }

  public static func DetonateTraumaAv(self: ref<EdgerunnersEncounterSystem>, instigator: wref<GameObject>) -> Void {
    if self.m_traumaAvDestroyed || self.m_faradayEvacState == 0 {
      return;
    }
    let prevState: Int32 = self.m_faradayEvacState;
    self.m_traumaAvDestroyed = true;
    self.m_traumaAvHp = 0.0;
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let alreadyKilled: Bool = IsDefined(qs) && qs.GetFact(EdgerunnersFacts.FaradayKilled()) == 1;
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
    if self.m_faradayFlightDelayID != GetInvalidDelayID() && IsDefined(ds) {
      ds.CancelCallback(self.m_faradayFlightDelayID);
      self.m_faradayFlightDelayID = GetInvalidDelayID();
    }
    let avPos: Vector4 = EdgerunnersConfig.CorpoPlazaTraumaAvLandingPosition();
    if IsDefined(self.m_traumaAv) {
      avPos = self.m_traumaAv.GetWorldPosition();
      let avObj: ref<AVObject> = self.m_traumaAv as AVObject;
      if IsDefined(avObj) {
        avObj.TurnOffThrusters();
      }
      GameObjectEffectHelper.StartEffectEvent(self.m_traumaAv, n"explosion", false, null);
      let sps: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(gi);
      if IsDefined(sps) {
        sps.RequestSettingStatPoolValue(Cast<StatsObjectID>(self.m_traumaAvID), gamedataStatPoolType.Health, 0.0, instigator);
      }
    }
    let audioSys: ref<AudioSystem> = GameInstance.GetAudioSystem(gi);
    if IsDefined(audioSys) {
      audioSys.Play(n"v_car_explosion");
    }
    if IsDefined(ds) {
      self.m_traumaAvWreckDelayID = ds.DelayCallback(EdgerunnersEncounterDelayCallback.Create(self, 10), 3.5, false);
    }

    if alreadyKilled || prevState == 5 {
      self.m_faradayEvacState = 0;
      EdgerunnersEncounterJournalAndDebug.SyncEdgerunnersJournalStage(self);
      FTLog("[Edgerunners2076] DetonateTraumaAv: empty Trauma AV destroyed after Faraday already eliminated.");
      return;
    }

    let faradayInBlast: Bool = self.m_faradayBoarded
      || prevState == 4
      || (IsDefined(self.m_faradayPuppet) && !self.m_faradayPuppet.IsDead() && Vector4.Distance(self.m_faradayPuppet.GetWorldPosition(), avPos) <= 14.0);

    if faradayInBlast {
      self.m_faradaySuppressFootBanner = true;
      if IsDefined(self.m_faradayPuppet) && !self.m_faradayPuppet.IsDead() {
        self.m_faradayPuppet.Kill(instigator, false, false);
      }
      self.m_faradaySuppressFootBanner = false;
      if IsDefined(stateSys) {
        stateSys.RecordFaradayKilled();
      }
      EdgerunnersEncounterCorpoAndFaraday.UnregisterFaradayLiveMappin(self);
      self.m_faradayEvacState = 0;
      EdgerunnersEncounterJournalAndDebug.SyncEdgerunnersJournalStage(self);
      if IsDefined(fb) {
        fb.ShowWarningBanner("TRAUMA TEAM AV DESTROYED — FARADAY ELIMINATED!", 4.5, SimpleMessageType.Reveal, true);
      }
      FTLog("[Edgerunners2076] DetonateTraumaAv: Faraday killed in AV explosion -> 04d_finish_faraday Succeeded.");
    } else {
      if IsDefined(stateSys) {
        stateSys.StopFaradayEvacCountdown();
      }
      self.m_faradayEvacState = 6; // StrandedOnFoot
      EdgerunnersEncounterJournalAndDebug.SyncEdgerunnersJournalStage(self);
      if IsDefined(fb) {
        fb.ShowWarningBanner("TRAUMA TEAM AV DESTROYED — FINISH FARADAY ON FOOT!", 4.0, SimpleMessageType.Neutral, true);
      }
      FTLog("[Edgerunners2076] DetonateTraumaAv: AV destroyed before boarding -> Faraday stranded on foot (State 6).");
    }
  }

  public static func OnTraumaAvWreckDespawnTick(self: ref<EdgerunnersEncounterSystem>) -> Void {
    self.m_traumaAvWreckDelayID = GetInvalidDelayID();
    EdgerunnersEncounterCorpoAndFaraday.ParkCorpoPlazaTraumaAvUnderground(self);
    let emptyID: EntityID;
    self.m_traumaAv = null;
    self.m_traumaAvID = emptyID;
  }

  public static func OnFaradayPuppetDied(self: ref<EdgerunnersEncounterSystem>, entityID: EntityID, killedByPlayer: Bool) -> Void {
    if self.m_faradayBoarded || !EdgerunnersEncounterCorpoAndFaraday.IsTrackedFaradayEntity(self, entityID) {
      return;
    }
    let gi: GameInstance = self.GetGameInstance();
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if IsDefined(stateSys) {
      stateSys.RecordFaradayKilled();
    }
    EdgerunnersEncounterCorpoAndFaraday.UnregisterFaradayLiveMappin(self);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if IsDefined(fb) && !self.m_faradaySuppressFootBanner {
      fb.ShowWarningBanner("FARADAY ELIMINATED", 4.0, SimpleMessageType.Reveal, true);
    }
    if IsDefined(self.m_traumaAv) && !self.m_traumaAvDestroyed && self.m_faradayEvacState > 0 && self.m_faradayEvacState < 4 {
      self.m_faradayEvacState = 5; // AbortedEmptyLiftoff
      let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
      self.m_traumaAvAbortedLiftoffAt = now + 2.5;
      let startPos: Vector4 = self.m_traumaAv.GetWorldPosition();
      let escOff: Vector4 = EdgerunnersConfig.TraumaAvEscapeOffset();
      let endPos: Vector4;
      endPos.X = startPos.X + escOff.X;
      endPos.Y = startPos.Y + escOff.Y;
      endPos.Z = startPos.Z + escOff.Z;
      endPos.W = 1.0;
      self.m_traumaAvFlightStartPos = startPos;
      self.m_traumaAvFlightEndPos = endPos;
      self.m_traumaAvFlightStartTime = self.m_traumaAvAbortedLiftoffAt;
      self.m_traumaAvFlightDuration = 12.0;
      EdgerunnersEncounterCorpoAndFaraday.ScheduleNextFaradayFlightTick(self);
    } else {
      self.m_faradayEvacState = 0;
    }
    EdgerunnersEncounterJournalAndDebug.SyncEdgerunnersJournalStage(self);
    FTLog(s"[Edgerunners2076] OnFaradayPuppetDied: Faraday killed on foot (byPlayer=\(killedByPlayer)) -> 04d_finish_faraday Succeeded.");
  }

  public static func TryHandleFaradayEvacDespawn(self: ref<EdgerunnersEncounterSystem>, entityID: EntityID) -> Bool {
    if !EntityID.IsDefined(entityID) {
      return false;
    }
    if EntityID.IsDefined(self.m_faradayID) && Equals(self.m_faradayID, entityID) {
      let emptyID: EntityID;
      self.m_faradayPuppet = null;
      self.m_faradayID = emptyID;
      return true;
    }
    let i: Int32 = 0;
    while i < ArraySize(self.m_traumaEscortIDs) {
      if Equals(self.m_traumaEscortIDs[i], entityID) {
        let emptyEscortID: EntityID;
        self.m_traumaEscortIDs[i] = emptyEscortID;
        if i < ArraySize(self.m_traumaEscortPuppets) {
          self.m_traumaEscortPuppets[i] = null;
        }
        return true;
      }
      i += 1;
    }
    return false;
  }

  public static func TickFaradayEvacEncounter(self: ref<EdgerunnersEncounterSystem>, vPos: Vector4, player: ref<GameObject>, qs: ref<QuestsSystem>, stateSys: ref<EdgerunnersStateSystem>) -> Bool {
    if self.m_faradayEvacState == 0 {
      return false;
    }
    let gi: GameInstance = self.GetGameInstance();
    let padPos: Vector4 = EdgerunnersConfig.CorpoPlazaTraumaAvLandingPosition();
    let avAliveForEscape: Bool = self.m_faradayEvacState == 4 && IsDefined(self.m_traumaAv) && !self.m_traumaAv.IsDestroyed();
    if Vector4.Distance2D(vPos, padPos) > 150.0 && !avAliveForEscape {
      if qs.GetFact(EdgerunnersFacts.FaradayKilled()) == 0 && qs.GetFact(EdgerunnersFacts.FaradayEscaped()) == 0 {
        if !self.m_traumaAvDestroyed || qs.GetFact(EdgerunnersFacts.CorpoPlazaResolved()) == 1 {
          if IsDefined(stateSys) {
            stateSys.RecordFaradayEscaped();
          }
        }
      }
      EdgerunnersEncounterCorpoAndFaraday.CleanupFaradayEvacEncounter(self);
      EdgerunnersEncounterJournalAndDebug.SyncEdgerunnersJournalStage(self);
      return false;
    }
    if IsDefined(self.m_faradayPuppet) && !self.m_faradayPuppet.IsDead() {
      self.m_faradayLastPos = self.m_faradayPuppet.GetWorldPosition();
      let spsHp: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(gi);
      if IsDefined(spsHp) {
        let curHpPct: Float = spsHp.GetStatPoolValue(Cast<StatsObjectID>(self.m_faradayPuppet.GetEntityID()), gamedataStatPoolType.Health, true);
        if curHpPct > 0.0 && curHpPct < self.m_faradayLastHpPct {
          self.m_faradayLastHpPct = curHpPct;
        }
      }
    } else if !self.m_faradayBoarded
      && self.m_faradayEvacState >= 1
      && self.m_faradayEvacState <= 3
      && !IsDefined(self.m_faradayPuppet)
      && self.m_faradayRequestID == 0u
      && qs.GetFact(EdgerunnersFacts.FaradayKilled()) == 0
      && Vector4.Distance2D(vPos, self.m_faradayLastPos) <= 65.0 {
      let pssRespawn: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
      if IsDefined(pssRespawn) {
        let fRec: TweakDBID = t"Character.Edgerunners2076_Faraday";
        if !IsDefined(TweakDBInterface.GetCharacterRecord(fRec)) {
          fRec = t"Character.q000_corpo_jenkins";
        }
        let fPos: Vector4 = self.m_faradayLastPos;
        fPos.Z = EdgerunnersEncounterJournalAndDebug.ProbeGroundZ(self, fPos.X, fPos.Y, fPos.Z);
        let fXform: WorldTransform;
        WorldTransform.SetPosition(fXform, fPos);
        self.m_faradayRequestID = pssRespawn.RequestUnitSpawn(fRec, fXform);
        FTLog(s"[Edgerunners2076] TickFaradayEvacEncounter: re-requested Faraday at last pos (req=\(self.m_faradayRequestID)).");
      }
    }
    if self.m_hasFaradayLiveMappin {
      let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(gi);
      if IsDefined(ms) {
        if self.m_faradayLiveMappinOnAv && IsDefined(self.m_traumaAv) {
          let ap: Vector4 = self.m_traumaAv.GetWorldPosition();
          ap.Z += 3.5;
          ms.SetMappinPosition(self.m_faradayLiveMappinID, ap);
        } else if !self.m_faradayLiveMappinOnAv && IsDefined(self.m_faradayPuppet) && !self.m_faradayPuppet.IsDead() {
          let fp: Vector4 = self.m_faradayPuppet.GetWorldPosition();
          fp.Z += 2.1;
          ms.SetMappinPosition(self.m_faradayLiveMappinID, fp);
        }
      }
    }
    // Perimeter guards engage V if V closes within 22m of the landing pad.
    if IsDefined(player) && Vector4.Distance2D(vPos, padPos) <= 22.0 {
      let giIdx: Int32 = 0;
      while giIdx < ArraySize(self.m_traumaEscortPuppets) {
        let ep: ref<NPCPuppet> = self.m_traumaEscortPuppets[giIdx];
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
    if self.m_faradayEvacState == 2 && secLeft <= 30 {
      self.m_faradayEvacState = 3; // MedicPickup
      if !self.m_traumaMedicPickupSent && IsDefined(self.m_faradayPuppet) && !self.m_faradayPuppet.IsDead() {
        let medic: ref<NPCPuppet> = self.m_traumaMedicPuppet;
        if !IsDefined(medic) || medic.IsDead() {
          let mi: Int32 = 0;
          while mi < ArraySize(self.m_traumaEscortPuppets) {
            let candMedic: ref<NPCPuppet> = self.m_traumaEscortPuppets[mi];
            if IsDefined(candMedic) && !candMedic.IsDead() && !ScriptedPuppet.IsDefeated(candMedic) {
              medic = candMedic;
              break;
            }
            mi += 1;
          }
        }
        if IsDefined(medic) && !medic.IsDead() {
          self.m_traumaMedicPickupSent = true;
          let mCmd: ref<AIMoveToCommand> = new AIMoveToCommand();
          let mSpec: AIPositionSpec;
          let mWp: WorldPosition;
          WorldPosition.SetVector4(mWp, self.m_faradayPuppet.GetWorldPosition());
          AIPositionSpec.SetWorldPosition(mSpec, mWp);
          mCmd.movementTarget = mSpec;
          mCmd.movementType = moveMovementType.Sprint;
          mCmd.desiredDistanceFromTarget = 2.0;
          mCmd.finishWhenDestinationReached = true;
          AIComponent.SendCommand(medic, mCmd);
        }
      }
    }
    if self.m_faradayEvacState == 3 && !self.m_faradayBoarded {
      let nearPad: Bool = IsDefined(self.m_faradayPuppet) && !self.m_faradayPuppet.IsDead() && Vector4.Distance2D(self.m_faradayPuppet.GetWorldPosition(), padPos) <= 4.5;
      if secLeft <= 2 || nearPad {
        EdgerunnersEncounterCorpoAndFaraday.BoardFaradayIntoTraumaAv(self);
      }
    }
    return true;
  }

  public static func GetFaradayEvacDebugState(self: ref<EdgerunnersEncounterSystem>) -> String {
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let fKilled: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.FaradayKilled()) : 0;
    let fEscaped: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.FaradayEscaped()) : 0;
    let evacActive: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.FaradayEvacActive()) : 0;
    let secLeft: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.FaradayEvacSecondsLeft()) : 0;
    let fDef: Bool = IsDefined(self.m_faradayPuppet);
    let fDead: Bool = fDef && self.m_faradayPuppet.IsDead();
    let fLive: Bool = fDef && !fDead;
    let fCrippled: Bool = fLive && StatusEffectSystem.ObjectHasStatusEffect(self.m_faradayPuppet, t"BaseStatusEffect.CrippledLegLeft");
    let avLive: Bool = IsDefined(self.m_traumaAv) && !self.m_traumaAvDestroyed;
    let avHack: Bool = avLive && self.m_traumaAv.IsHackable();
    let avZ: Float = 0.0;
    if avLive {
      let avPos: Vector4 = self.m_traumaAv.GetWorldPosition();
      avZ = avPos.Z;
    }
    let avIdDef: Bool = EntityID.IsDefined(self.m_traumaAvID);
    let ctrlReg: Bool = IsDefined(self.m_questTrackerCtrl);
    return s"state=\(self.m_faradayEvacState) killed=\(fKilled) escaped=\(fEscaped) evacActive=\(evacActive) sec=\(secLeft) fDef=\(fDef) fDead=\(fDead) fLive=\(fLive) fCrippled=\(fCrippled) boarded=\(self.m_faradayBoarded) avLive=\(avLive) avIdDef=\(avIdDef) avHack=\(avHack) avHp=\(RoundF(self.m_traumaAvHp)) avZ=\(avZ) ctrlReg=\(ctrlReg) barVis=\(self.m_lastFaradayBarVisible) barText='\(self.m_lastFaradayBarText)'";
  }

  public static func TriggerFaradayBrakeStallTest(self: ref<EdgerunnersEncounterSystem>) -> Int32 {
    return EdgerunnersEncounterCorpoAndFaraday.ApplyTraumaAvBrakeStall(self);
  }

  public static func AdvanceFaradayToLiftoffTest(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(self.GetGameInstance());
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(self.GetGameInstance());
    if IsDefined(stateSys) {
      stateSys.CancelFaradayEvacCountdownTimer();
    }
    if IsDefined(qs) {
      qs.SetFact(EdgerunnersFacts.FaradayEvacSecondsLeft(), 0);
      qs.SetFact(EdgerunnersFacts.FaradayEvacActive(), 2);
    }
    EdgerunnersEncounterCorpoAndFaraday.OnFaradayEvacCountdownExpired(self);
    EdgerunnersEncounterJournalAndDebug.PushFaradayHudBarNow(self);
  }

  public static func SelfDestructTraumaAvTest(self: ref<EdgerunnersEncounterSystem>) -> Void {
    EdgerunnersEncounterCorpoAndFaraday.DetonateTraumaAv(self, EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self));
  }

  public static func DamageTraumaAvTest(self: ref<EdgerunnersEncounterSystem>, dmg: Float) -> Float {
    EdgerunnersEncounterCorpoAndFaraday.ApplyTraumaAvPlayerDamage(self, dmg, EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self));
    return self.m_traumaAvHp;
  }

  public static func GetTraumaAvQuickHackDebugState(self: ref<EdgerunnersEncounterSystem>) -> String {
    if !IsDefined(self.m_traumaAv) || self.m_traumaAvDestroyed {
      return "av=missing explode=false explodeActive=false brake=false brakeActive=false count=0";
    }
    let ps: ref<VehicleComponentPS> = self.m_traumaAv.GetVehiclePS();
    if !IsDefined(ps) {
      return "ps=missing explode=false explodeActive=false brake=false brakeActive=false count=0";
    }
    let ctx: GetActionsContext;
    ctx.requestType = gamedeviceRequestType.Remote;
    ctx.processInitiatorObject = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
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

  public static func TriggerH10DeskPillsChoiceTest(self: ref<EdgerunnersEncounterSystem>, selIdx: Int32) -> Void {
    EdgerunnersEncounterApartments.HandleH10DeskPillsChoice(self, selIdx);
  }

  public static func GetH10DeskPillsDebugState(self: ref<EdgerunnersEncounterSystem>) -> String {
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let emptyNames: array<CName>;
    let omegaEntObj: ref<Entity> = self.m_h10OmegaBottleObj;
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
    let pseudoEntObj: ref<Entity> = self.m_h10PseudoBottleObj;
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
    let hubLive: Bool = EdgerunnersEncounterJournalAndDebug.IsCustomDialogLiveOnBlackboard(self, 207609);
    let possessed: Int32 = IsDefined(qs) ? qs.GetFact(n"isPlayerPossessedByJohnny") : -1;
    let postSup: Bool = EdgerunnersStateSystem.IsPostMikoshiJohnnySuppressed(gi);
    let dist2D: Float = -1.0;
    let ps: ref<PlayerSystem> = GameInstance.GetPlayerSystem(gi);
    let player: ref<GameObject> = IsDefined(ps) ? ps.GetLocalPlayerMainGameObject() : null;
    if IsDefined(player) {
      dist2D = Vector4.Distance2D(player.GetWorldPosition(), EdgerunnersConfig.H10DeskPillsAnchorPosition());
    }
    return s"omegaEnt=\(omegaEnt) pseudoEnt=\(pseudoEnt) omegaVis=\(omegaVis) pseudoVis=\(pseudoVis) hubLive=\(hubLive) possessed=\(possessed) postSup=\(postSup) dist2D=\(dist2D)";
  }

  public static func GetPlayabilityAndQuestSpotCheckState(self: ref<EdgerunnersEncounterSystem>) -> String {
    let gi: GameInstance = self.GetGameInstance();
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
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

    return s"rec=\(recStr) poss=\(poss) postSup=\(postSup) tier=\(tier) ftEnabled=\(ftEnabled) vehRestr=\(vehRestr) phoneRestr=\(phoneRestr) hubBlocked=\(hubBlocked) noWeapons=\(noWeapons) noCombat=\(noCombat) godInvuln=\(godInvuln) ammoHg=\(ammoHg) ammoRf=\(ammoRf) ammoSg=\(ammoSg) ammoSn=\(ammoSn) eqSlot0=\(eqSlot0) invWeap=\(invWeapCount) activeQuests=\(activeQuests) activeTierAJohnny=\(activeTierAJohnny) failedTierAJohnny=\(failedTierAJohnny) succeededTierAJohnny=\(succeededTierAJohnny) activeNonJohnny=\(activeNonJohnny) steveLive=\(steveLive) steveSpawned=\(self.m_steveStairsSpawned) passengerAway=\(passengerAway) tourCancelled=\(tourCancelled)";
  }

}
