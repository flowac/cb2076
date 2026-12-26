module Edgerunners2076

// =============================================================================
// Stage 1 Sightings & Revenge Ambush
// Static domain module for EdgerunnersEncounterSystem (REDscript 1.0.5 safe).
// =============================================================================

public abstract class EdgerunnersEncounterStage1 {
  public static func IsConstructionSiteEligible(self: ref<EdgerunnersEncounterSystem>) -> Bool {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(self.GetGameInstance());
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
    if !self.m_constructionSiteSpawned {
      if qs.GetFact(EdgerunnersFacts.RebeccaDead()) != 0
        || aliveCrew < 2
        || qs.GetFact(EdgerunnersFacts.ReginaLucyWarnActive()) != 0
        || qs.GetFact(EdgerunnersFacts.ReginaLucyWarnSent()) != 0
        || qs.GetFact(EdgerunnersFacts.RevengeAmbushCdActive()) != 0
        || EdgerunnersEncounterStage1.IsRevengeAmbushActiveOrDisengaging(self) {
        return false;
      }
    } else if aliveCrew < 1 {
      return false;
    }
    if self.m_spikedBdKnockoutActive
      || self.m_badlandsWave != 0
      || self.m_corpoPlazaActive
      || EdgerunnersEncounterStage1.IsRevengeAmbushActiveOrDisengaging(self) {
      return false;
    }
    return true;
  }

  public static func RegisterConstructionSiteNcpdMappin(self: ref<EdgerunnersEncounterSystem>) -> Void {
    EdgerunnersEncounterStage1.UnregisterConstructionSiteNcpdMappin(self);
    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(self.GetGameInstance());
    if !IsDefined(ms) {
      return;
    }
    let data: MappinData;
    data.mappinType = t"Mappins.StaticPointOfInterestMappinDefinition";
    data.variant = gamedataMappinVariant.GangWatchVariant;
    data.active = true;
    data.visibleThroughWalls = false;
    self.m_constructionNcpdMappinID = ms.RegisterMappin(data, EdgerunnersConfig.ConstructionSiteAnchorPosition());
    self.m_hasConstructionNcpdMappin = true;
    EdgerunnersEncounterMotelAndEndgame.DebugLog(self, "Registered Kabuki Construction Site native NCPD Scanner map pin.");
  }

  public static func UnregisterConstructionSiteNcpdMappin(self: ref<EdgerunnersEncounterSystem>) -> Void {
    if self.m_hasConstructionNcpdMappin {
      let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(self.GetGameInstance());
      if IsDefined(ms) {
        ms.UnregisterMappin(self.m_constructionNcpdMappinID);
      }
      self.m_hasConstructionNcpdMappin = false;
    }
  }

  public static func CleanupConstructionSiteEncounter(self: ref<EdgerunnersEncounterSystem>) -> Void {
    EdgerunnersEncounterStage1.UnregisterConstructionSiteNcpdMappin(self);
    EdgerunnersEncounterStage1.DespawnConstructionSiteActors(self);
  }

  public static func DespawnConstructionSiteActors(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    if IsDefined(castSys) {
      let liveDavid: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.David);
      if IsDefined(liveDavid) {
        EdgerunnersEncounterStage1.DeactivateDavidSandevistan(self, liveDavid);
      }
      if self.m_constructionSiteSpawned {
        castSys.DespawnCastRole(EdgerunnersCastRole.David);
        castSys.DespawnCastRole(EdgerunnersCastRole.Rebecca);
        castSys.DespawnCastRole(EdgerunnersCastRole.Lucy);
      }
    }
    EdgerunnersEncounterStage1.DespawnConstructionCorpses(self);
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
    self.m_constructionStreamSettleTicks = 0;
  }

  public static func DespawnConstructionCorpses(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(self.GetGameInstance());
    let i: Int32 = 0;
    while i < ArraySize(self.m_pendingCorpseRequests) {
      if IsDefined(pss) {
        pss.CancelSpawnRequest(self.m_pendingCorpseRequests[i]);
      }
      i += 1;
    }
    ArrayClear(self.m_pendingCorpseRequests);

    let j: Int32 = 0;
    while j < ArraySize(self.m_constructionCorpses) {
      if IsDefined(pss) && EntityID.IsDefined(self.m_constructionCorpses[j]) {
        pss.RequestDespawn(self.m_constructionCorpses[j]);
      }
      j += 1;
    }
    ArrayClear(self.m_constructionCorpses);
  }

  public static func SpawnConstructionCorpseAt(self: ref<EdgerunnersEncounterSystem>, recordID: TweakDBID, x: Float, y: Float, approxZ: Float, faceTarget: Vector4) -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(self.GetGameInstance());
    if !IsDefined(pss) || !IsDefined(TweakDBInterface.GetCharacterRecord(recordID)) {
      return;
    }
    let spawnPos: Vector4 = EdgerunnersEncounterJournalAndDebug.MakeGroundPos(self, x, y, approxZ);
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
      ArrayPush(self.m_pendingCorpseRequests, reqID);
    }
  }

  public static func TryHandleConstructionCorpseSpawnFinished(self: ref<EdgerunnersEncounterSystem>, requestResult: SpawnRequestResult) -> Bool {
    let idx: Int32 = EdgerunnersEncounterStage1.FindPendingCorpseIndex(self, requestResult.requestID);
    if idx < 0 {
      return false;
    }
    ArrayErase(self.m_pendingCorpseRequests, idx);
    if !requestResult.success {
      return true;
    }

    let i: Int32 = 0;
    while i < ArraySize(requestResult.spawnedObjects) {
      let npc: ref<NPCPuppet> = requestResult.spawnedObjects[i] as NPCPuppet;
      if IsDefined(npc) {
        ArrayPush(self.m_constructionCorpses, npc.GetEntityID());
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

  public static func FindPendingCorpseIndex(self: ref<EdgerunnersEncounterSystem>, requestID: Uint32) -> Int32 {
    let i: Int32 = 0;
    while i < ArraySize(self.m_pendingCorpseRequests) {
      if self.m_pendingCorpseRequests[i] == requestID {
        return i;
      }
      i += 1;
    }
    return -1;
  }

  public static func SpawnConstructionSiteScene(self: ref<EdgerunnersEncounterSystem>, qs: ref<QuestsSystem>, castSys: ref<EdgerunnersCastSystem>) -> Void {
    // Clear any leftover All Foods Rebecca or Japantown Lucy actor (e.g. after fast-travel/TP) before spawning the Construction Site crew.
    if self.m_rebeccaAllFoodsSpawned {
      EdgerunnersEncounterStage1.DespawnRebeccaAllFoodsActors(self);
    }
    if self.m_lucyApartmentSpawned {
      EdgerunnersEncounterStage1.DespawnLucyApartmentActors(self);
    }
    let anchor: Vector4 = EdgerunnersConfig.ConstructionSiteAnchorPosition();

    self.m_constructionSiteSpawned = true;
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

    // Natural chill triangle facing inward toward the Tyger Claw aftermath; Rebecca positioned slightly SW toward entrance.
    if qs.GetFact(EdgerunnersFacts.RebeccaDead()) == 0 {
      let rebPos: Vector4 = EdgerunnersEncounterJournalAndDebug.MakeGroundPos(self, anchor.X - 1.8, anchor.Y - 2.6, anchor.Z);
      castSys.SpawnIsolatedNeutralCastMemberAt(EdgerunnersCastRole.Rebecca, rebPos, anchor);
    }
    if qs.GetFact(EdgerunnersFacts.DavidDead()) == 0 {
      let stateSysCs: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(self.GetGameInstance());
      if IsDefined(stateSysCs) {
        stateSysCs.MarkDavidQuestStarted();
      }
      let davPos: Vector4 = EdgerunnersEncounterJournalAndDebug.MakeGroundPos(self, anchor.X + 1.6, anchor.Y + 1.4, anchor.Z);
      castSys.SpawnIsolatedNeutralCastMemberAt(EdgerunnersCastRole.David, davPos, anchor);
    }
    if qs.GetFact(EdgerunnersFacts.LucyDead()) == 0 {
      let lucPos: Vector4 = EdgerunnersEncounterJournalAndDebug.MakeGroundPos(self, anchor.X - 1.2, anchor.Y + 1.8, anchor.Z);
      castSys.SpawnIsolatedNeutralCastMemberAt(EdgerunnersCastRole.Lucy, lucPos, anchor);
    }

    // 4 scattered dead Tyger Claws (2.0-4.5m beside the trio).
    EdgerunnersEncounterStage1.SpawnConstructionCorpseAt(self, t"Character.tyger_claws_biker1_ranged1_nue_ma", anchor.X + 2.4, anchor.Y - 1.8, anchor.Z, anchor);
    EdgerunnersEncounterStage1.SpawnConstructionCorpseAt(self, t"Character.tyger_claws_gangster1_ranged1_copperhead_ma", anchor.X - 2.6, anchor.Y - 0.2, anchor.Z, anchor);
    EdgerunnersEncounterStage1.SpawnConstructionCorpseAt(self, t"Character.tyger_claws_gangster1_ranged1_nue_wa", anchor.X + 0.6, anchor.Y + 3.6, anchor.Z, anchor);
    EdgerunnersEncounterStage1.SpawnConstructionCorpseAt(self, t"Character.tyger_claws_gangster1_melee1_knife_ma", anchor.X + 3.2, anchor.Y + 0.8, anchor.Z, anchor);

    FTLog("[Edgerunners2076] SpawnConstructionSiteScene: spawned Northside Construction Site trio (David, Rebecca, Lucy + 4 dead Tyger Claws).");
  }

  public static func TickConstructionSiteEncounter(self: ref<EdgerunnersEncounterSystem>, vPos: Vector4, player: ref<GameObject>, qs: ref<QuestsSystem>, stateSys: ref<EdgerunnersStateSystem>, castSys: ref<EdgerunnersCastSystem>, fb: ref<EdgerunnersFeedbackSystem>) -> Bool {
    let eligible: Bool = EdgerunnersEncounterStage1.IsConstructionSiteEligible(self);
    let anchor: Vector4 = EdgerunnersConfig.ConstructionSiteAnchorPosition();
    let dist2D: Float = Vector4.Distance2D(vPos, anchor);

    // If the hustle already finished (all 3 dead), keep bodies on concrete until V leaves > 110m.
    if !eligible {
      self.m_constructionStreamSettleTicks = 0;
      if self.m_hasConstructionNcpdMappin {
        EdgerunnersEncounterStage1.UnregisterConstructionSiteNcpdMappin(self);
      }
      if self.m_constructionSiteSpawned {
        if qs.GetFact(EdgerunnersFacts.ConstructionNcpdDone()) == 1 {
          if dist2D > EdgerunnersConfig.ConstructionSiteDespawnRadius() {
            EdgerunnersEncounterStage1.DespawnConstructionSiteActors(self);
            return false;
          }
          return true;
        }
        EdgerunnersEncounterStage1.CleanupConstructionSiteEncounter(self);
      }
      return false;
    }

    if !self.m_hasConstructionNcpdMappin {
      EdgerunnersEncounterStage1.RegisterConstructionSiteNcpdMappin(self);
    }

    if qs.GetFact(EdgerunnersFacts.ReginaNcpdAlertSent()) == 0 {
      let alertMsgPath: String = stateSys.IsRebeccaDead()
        ? "contacts/regina_jones/edgerunners_construction_ncpd/msg_regina_ncpd_alert_no_rebecca"
        : "contacts/regina_jones/edgerunners_construction_ncpd/msg_regina_ncpd_alert";
      if EdgerunnersEncounterMotelAndEndgame.SendNativePhoneSms(self, 
        "contacts/regina_jones",
        "contacts/regina_jones/edgerunners_construction_ncpd",
        alertMsgPath
      ) {
        stateSys.RecordReginaNcpdAlertSent();
      }
    }

    if !self.m_constructionSiteSpawned {
      self.m_constructionStreamSettleTicks = self.AdvanceOutdoorStreamSettleTicks(
        player,
        castSys,
        anchor,
        dist2D <= EdgerunnersConfig.ConstructionSiteSpawnRadius(),
        self.m_constructionStreamSettleTicks
      );
      if self.m_constructionStreamSettleTicks >= 2 && IsDefined(castSys) {
        self.m_constructionStreamSettleTicks = 0;
        EdgerunnersEncounterStage1.SpawnConstructionSiteScene(self, qs, castSys);
      }
      return true;
    }

    // Distance despawn (> 110m) leaves NCPD pin active while still eligible.
    if dist2D > EdgerunnersConfig.ConstructionSiteDespawnRadius() {
      EdgerunnersEncounterStage1.DespawnConstructionSiteActors(self);
      return true;
    }

    // Safety check for completion in case all 3 died between ticks.
    EdgerunnersEncounterStage1.TryCompleteConstructionSiteNcpd(self, player, qs, stateSys);
    if qs.GetFact(EdgerunnersFacts.ConstructionNcpdDone()) == 1 {
      return true;
    }

    if !IsDefined(castSys) {
      return true;
    }

    let gi: GameInstance = self.GetGameInstance();
    let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    let rebecca: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Rebecca);
    let david: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.David);
    let lucy: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Lucy);

    // Phase 1: Rebecca-only proximity aggro (<= 12m); David & Lucy stay chill while V is holstered/unarmed.
    if !self.m_rebeccaAggroed && IsDefined(rebecca) && !rebecca.IsDead() {
      if Vector4.Distance(vPos, rebecca.GetWorldPosition()) <= EdgerunnersConfig.ConstructionSiteRebeccaAggroRadius() {
        EdgerunnersEncounterStage1.AggroConstructionSiteRebecca(self, rebecca, player, castSys, fb);
      }
    }

    // Natural weapon-threat escalation: ADS with a drawn non-fist weapon <= 6.0m of David/Lucy
    // escalates immediately; holding a drawn non-fist weapon <= 4.5m escalates after ~1.5s (3 ticks).
    if !self.m_crewEscalated {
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
          self.m_constructionWeaponThreatTicks = 0;
          EdgerunnersEncounterStage1.EscalateConstructionSiteCrew(self, player);
        } else if nearestCrewDist <= 4.5 {
          self.m_constructionWeaponThreatTicks += 1;
          if self.m_constructionWeaponThreatTicks >= 3 {
            self.m_constructionWeaponThreatTicks = 0;
            EdgerunnersEncounterStage1.EscalateConstructionSiteCrew(self, player);
          }
        } else {
          self.m_constructionWeaponThreatTicks = 0;
        }
      } else {
        self.m_constructionWeaponThreatTicks = 0;
      }
    }

    // Keep un-escalated David & Lucy strictly neutral against accidental alert drift.
    let playerAgent: ref<AttitudeAgent> = player.GetAttitudeAgent();
    if !self.m_davidHostile && IsDefined(david) && !david.IsDead() && IsDefined(playerAgent) {
      let davAgent: ref<AttitudeAgent> = david.GetAttitudeAgent();
      if IsDefined(davAgent) && !Equals(davAgent.GetAttitudeTowards(playerAgent), EAIAttitude.AIA_Neutral) {
        davAgent.SetAttitudeTowards(playerAgent, EAIAttitude.AIA_Neutral);
      }
    }
    if !self.m_lucyHostile && IsDefined(lucy) && !lucy.IsDead() && IsDefined(playerAgent) {
      let lucAgent: ref<AttitudeAgent> = lucy.GetAttitudeAgent();
      if IsDefined(lucAgent) && !Equals(lucAgent.GetAttitudeTowards(playerAgent), EAIAttitude.AIA_Neutral) {
        lucAgent.SetAttitudeTowards(playerAgent, EAIAttitude.AIA_Neutral);
      }
    }

    // Path 3 (redundant fallback): HP-drop check on Rebecca -> escalate Lucy & David.
    if !self.m_crewEscalated && IsDefined(rebecca) && !rebecca.IsDead() {
      let sps: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(gi);
      if IsDefined(sps) {
        let rebHpPct: Float = sps.GetStatPoolValue(Cast<StatsObjectID>(rebecca.GetEntityID()), gamedataStatPoolType.Health, true);
        if rebHpPct < 99.5 {
          EdgerunnersEncounterStage1.EscalateConstructionSiteCrew(self, player);
        }
      }
    }

    // Periodic (~2.0s) combat target & threat refresh so hostile crew never lose aggro or drift passive.
    if self.m_rebeccaAggroed || self.m_davidHostile || self.m_lucyHostile {
      self.m_constructionCombatRefreshTicks += 1;
      if self.m_constructionCombatRefreshTicks >= 4 {
        self.m_constructionCombatRefreshTicks = 0;
        if self.m_rebeccaAggroed && IsDefined(rebecca) && !rebecca.IsDead() && !ScriptedPuppet.IsDefeated(rebecca) {
          EdgerunnersEncounterStage1.RefreshConstructionMemberCombatTarget(self, rebecca, player, vPos);
        }
        if self.m_davidHostile && IsDefined(david) && !david.IsDead() && !ScriptedPuppet.IsDefeated(david) {
          EdgerunnersEncounterStage1.RefreshConstructionMemberCombatTarget(self, david, player, vPos);
        }
        if self.m_lucyHostile && IsDefined(lucy) && !lucy.IsDead() && !ScriptedPuppet.IsDefeated(lucy) {
          EdgerunnersEncounterStage1.RefreshConstructionMemberCombatTarget(self, lucy, player, vPos);
        }
      }
    } else {
      self.m_constructionCombatRefreshTicks = 0;
    }

    // Phase 2 active loops: Lucy enemy quickhack cycle & David Sandevistan burst cadence.
    if self.m_lucyHostile && IsDefined(lucy) && !lucy.IsDead() && !ScriptedPuppet.IsDefeated(lucy) {
      if now >= self.m_lucyNextHackTime {
        EdgerunnersEncounterStage1.TryUploadLucyQuickhack(self, lucy, player, now);
      }
    }
    if self.m_davidHostile && IsDefined(david) && !david.IsDead() && !ScriptedPuppet.IsDefeated(david) {
      if self.m_davidSandyActive && now >= self.m_davidSandyNextToggleTime {
        EdgerunnersEncounterStage1.DeactivateDavidSandevistan(self, david);
        self.m_davidSandyNextToggleTime = now + EdgerunnersConfig.ConstructionSiteDavidSandyCooldownSec();
      } else if !self.m_davidSandyActive && now >= self.m_davidSandyNextToggleTime {
        EdgerunnersEncounterStage1.ActivateDavidSandevistan(self, david, now);
      }
    }

    return true;
  }

  public static func RefreshConstructionMemberCombatTarget(self: ref<EdgerunnersEncounterSystem>, npc: ref<NPCPuppet>, player: ref<GameObject>, vPos: Vector4) -> Void {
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

  public static func EngageSingleConstructionMember(self: ref<EdgerunnersEncounterSystem>, npc: ref<NPCPuppet>, role: EdgerunnersCastRole, player: ref<GameObject>, castSys: ref<EdgerunnersCastSystem>) -> Void {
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

  public static func AggroConstructionSiteRebecca(self: ref<EdgerunnersEncounterSystem>, rebecca: ref<NPCPuppet>, player: ref<GameObject>, castSys: ref<EdgerunnersCastSystem>, fb: ref<EdgerunnersFeedbackSystem>) -> Void {
    if self.m_rebeccaAggroed {
      return;
    }
    self.m_rebeccaAggroed = true;
    EdgerunnersEncounterStage1.EngageSingleConstructionMember(self, rebecca, EdgerunnersCastRole.Rebecca, player, castSys);
    if IsDefined(fb) {
      fb.PlayVoiceLine("Rebecca", n"Edgerunners2076_VO_rebecca_001", "Hey! This salvage is ours, gonk—back the fuck off!", n"mus_e3_spa_place", 4.0);
    }
    EdgerunnersEncounterMotelAndEndgame.DebugLog(self, "Construction Site Phase 1: Rebecca aggroed solo on proximity.");
  }

  public static func OnConstructionSiteMemberDamagedByPlayer(self: ref<EdgerunnersEncounterSystem>, target: ref<NPCPuppet>) -> Void {
    if !self.m_constructionSiteSpawned || !IsDefined(target) {
      return;
    }
    let gi: GameInstance = self.GetGameInstance();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
    if !IsDefined(castSys) || !IsDefined(player) {
      return;
    }
    let roleIdx: Int32 = castSys.GetCastRoleByEntityID(target.GetEntityID());
    if roleIdx == EnumInt(EdgerunnersCastRole.Rebecca)
      || roleIdx == EnumInt(EdgerunnersCastRole.David)
      || roleIdx == EnumInt(EdgerunnersCastRole.Lucy) {
      EdgerunnersEncounterStage1.EscalateConstructionSiteCrew(self, player);
    }
  }

  public static func OnConstructionSiteMemberKilled(self: ref<EdgerunnersEncounterSystem>, npc: ref<NPCPuppet>, role: EdgerunnersCastRole) -> Void {
    if Equals(role, EdgerunnersCastRole.David) && IsDefined(npc) {
      EdgerunnersEncounterStage1.DeactivateDavidSandevistan(self, npc);
    }
    if !self.m_constructionSiteSpawned {
      return;
    }
    let gi: GameInstance = self.GetGameInstance();
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);

    if Equals(role, EdgerunnersCastRole.Rebecca)
      || Equals(role, EdgerunnersCastRole.David)
      || Equals(role, EdgerunnersCastRole.Lucy) {
      if IsDefined(player) {
        EdgerunnersEncounterStage1.EscalateConstructionSiteCrew(self, player);
      }
      if IsDefined(player) && IsDefined(qs) && IsDefined(stateSys) {
        EdgerunnersEncounterStage1.TryCompleteConstructionSiteNcpd(self, player, qs, stateSys);
      }
    }
  }

  public static func EscalateConstructionSiteCrew(self: ref<EdgerunnersEncounterSystem>, player: ref<GameObject>) -> Void {
    if !self.m_constructionSiteSpawned || !IsDefined(player) {
      return;
    }
    let gi: GameInstance = self.GetGameInstance();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    if !IsDefined(castSys) {
      return;
    }
    let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    let newlyEscalated: Bool = !self.m_crewEscalated;
    self.m_crewEscalated = true;

    let rebecca: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Rebecca);
    if !self.m_rebeccaAggroed && IsDefined(rebecca) && !rebecca.IsDead() {
      self.m_rebeccaAggroed = true;
      EdgerunnersEncounterStage1.EngageSingleConstructionMember(self, rebecca, EdgerunnersCastRole.Rebecca, player, castSys);
    }

    let lucy: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Lucy);
    if !self.m_lucyHostile && IsDefined(lucy) && !lucy.IsDead() {
      self.m_lucyHostile = true;
      EdgerunnersEncounterStage1.EngageSingleConstructionMember(self, lucy, EdgerunnersCastRole.Lucy, player, castSys);
      EdgerunnersEncounterStage1.TryUploadLucyQuickhack(self, lucy, player, now);
    }

    let david: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.David);
    if !self.m_davidHostile && IsDefined(david) && !david.IsDead() {
      self.m_davidHostile = true;
      EdgerunnersEncounterStage1.EngageSingleConstructionMember(self, david, EdgerunnersCastRole.David, player, castSys);
      EdgerunnersEncounterStage1.ActivateDavidSandevistan(self, david, now);
    }

    if newlyEscalated {
      if (!IsDefined(rebecca) || rebecca.IsDead()) && !self.m_constructionFallbackVoPlayed {
        let fbConst: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
        if IsDefined(fbConst) {
          if IsDefined(david) && !david.IsDead() {
            self.m_constructionFallbackVoPlayed = true;
            fbConst.PlayWave2VoiceLine("David", n"Edgerunners2076_VO_david_001", "Hey! Back off, choom—you don't want any part of this!", "er2076_025", 4.0);
          } else if IsDefined(lucy) && !lucy.IsDead() {
            self.m_constructionFallbackVoPlayed = true;
            fbConst.PlayWave2VoiceLine("Lucy", n"Edgerunners2076_VO_lucy_005", "Wrong yard, merc. Walk away before I fry your optics.", "er2076_032", 4.2);
          }
        }
      }
      EdgerunnersEncounterMotelAndEndgame.DebugLog(self, "Construction Site Phase 2: Escalated Lucy (quickhacks) & David (Sandevistan) against V.");
    }
  }

  public static func TryUploadLucyQuickhack(self: ref<EdgerunnersEncounterSystem>, lucy: ref<NPCPuppet>, player: ref<GameObject>, now: Float) -> Void {
    if !IsDefined(lucy) || lucy.IsDead() || !IsDefined(player) {
      return;
    }
    if Vector4.Distance(player.GetWorldPosition(), lucy.GetWorldPosition()) > EdgerunnersConfig.ConstructionSiteLucyHackMaxRange() {
      return;
    }
    if StatusEffectSystem.ObjectHasStatusEffect(player, t"AIQuickHackStatusEffect.BeingHacked") {
      self.m_lucyNextHackTime = now + 0.5;
      return;
    }

    let hackID: TweakDBID = t"AIQuickHack.Edgerunners2076_Lucy_Overheat";
    let fallbackID: TweakDBID = t"AIQuickHack.HackOverheat";
    let slot: Int32 = self.m_lucyHackIndex % 5;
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
    self.m_lucyHackIndex += 1;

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
    self.m_lucyNextHackTime = now + EdgerunnersConfig.ConstructionSiteLucyHackIntervalSec();
  }

  public static func ActivateDavidSandevistan(self: ref<EdgerunnersEncounterSystem>, david: ref<NPCPuppet>, now: Float) -> Void {
    if !IsDefined(david) || david.IsDead() {
      return;
    }
    let gi: GameInstance = self.GetGameInstance();
    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
    let dur: Float = EdgerunnersConfig.ConstructionSiteDavidSandyDurationSec();
    let dil: Float = EdgerunnersConfig.ConstructionSiteDavidSandyDilation();
    if IsDefined(ses) {
      ses.ApplyStatusEffect(david.GetEntityID(), t"BaseStatusEffect.SandevistanBuff");
    }
    david.UnsetIndividualTimeDilation(n"None");
    david.SetIndividualTimeDilation(n"EdgerunnersDavidSandevistan", dil, 9999.0, n"None", n"None", true, false);
    GameObjectEffectHelper.StartEffectEvent(david, n"sandevistan_high_02");
    self.m_davidSandyActive = true;
    self.m_davidSandyNextToggleTime = now + dur;
  }

  public static func DeactivateDavidSandevistan(self: ref<EdgerunnersEncounterSystem>, david: ref<NPCPuppet>) -> Void {
    self.m_davidSandyActive = false;
    if !IsDefined(david) {
      return;
    }
    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(self.GetGameInstance());
    if IsDefined(ses) {
      ses.RemoveStatusEffect(david.GetEntityID(), t"BaseStatusEffect.SandevistanBuff");
    }
    david.UnsetIndividualTimeDilation(n"None");
    GameObjectEffectHelper.StopEffectEvent(david, n"sandevistan_high_02");
    if !david.IsDead() {
      david.SetIndividualTimeDilation(n"EdgerunnersDavidBase", EdgerunnersConfig.DavidBaseTimeDilation(), 9999.0, n"None", n"None", true, false);
    }
  }

  public static func TryCompleteConstructionSiteNcpd(self: ref<EdgerunnersEncounterSystem>, player: ref<GameObject>, qs: ref<QuestsSystem>, stateSys: ref<EdgerunnersStateSystem>) -> Void {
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
    EdgerunnersEncounterStage1.UnregisterConstructionSiteNcpdMappin(self);

    let gi: GameInstance = self.GetGameInstance();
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
    self.RefreshWorldProgressionWatches();
    EdgerunnersEncounterMotelAndEndgame.DebugLog(self, "Kabuki Construction Site NCPD Scanner Hustle completed: paid $2076 + queued NCPDJobDoneEvent.");
  }

  public static func IsMainePsychoEligible(self: ref<EdgerunnersEncounterSystem>) -> Bool {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(self.GetGameInstance());
    if !IsDefined(qs) {
      return false;
    }
    if qs.GetFact(EdgerunnersFacts.SmasherAttempted()) != 0
      || qs.GetFact(EdgerunnersFacts.QuestFailed()) != 0
      || qs.GetFact(EdgerunnersFacts.MainePsychoDone()) != 0
      || qs.GetFact(EdgerunnersFacts.MaineDead()) != 0 {
      return false;
    }
    if self.m_spikedBdKnockoutActive || self.m_badlandsWave != 0 || self.m_corpoPlazaActive {
      return false;
    }
    return true;
  }

  public static func RegisterMainePsychoMappin(self: ref<EdgerunnersEncounterSystem>) -> Void {
    EdgerunnersEncounterStage1.UnregisterMainePsychoMappin(self);
    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(self.GetGameInstance());
    if !IsDefined(ms) {
      return;
    }
    let data: MappinData;
    data.mappinType = t"Mappins.StaticPointOfInterestMappinDefinition";
    data.variant = gamedataMappinVariant.HuntForPsychoVariant;
    data.active = true;
    data.visibleThroughWalls = false;
    self.m_mainePsychoMappinID = ms.RegisterMappin(data, EdgerunnersConfig.MainePsychoAnchorPosition());
    self.m_hasMainePsychoMappin = true;
    FTLog("[Edgerunners2076] RegisterMainePsychoMappin: registered Arroyo West Maine Cyberpsycho native HuntForPsychoVariant map pin.");
  }

  public static func UnregisterMainePsychoMappin(self: ref<EdgerunnersEncounterSystem>) -> Void {
    if self.m_hasMainePsychoMappin {
      let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(self.GetGameInstance());
      if IsDefined(ms) {
        ms.UnregisterMappin(self.m_mainePsychoMappinID);
      }
      self.m_hasMainePsychoMappin = false;
    }
  }

  public static func CleanupMainePsychoEncounter(self: ref<EdgerunnersEncounterSystem>) -> Void {
    EdgerunnersEncounterStage1.UnregisterMainePsychoMappin(self);
    EdgerunnersEncounterStage1.DespawnMainePsychoActors(self);
  }

  public static func DespawnMainePsychoActors(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(self.GetGameInstance());
    if IsDefined(castSys) && self.m_mainePsychoSpawned {
      castSys.DespawnCastRole(EdgerunnersCastRole.Maine);
    }
    EdgerunnersEncounterStage1.DespawnMainePsychoCorpses(self);
    EdgerunnersEncounterStage1.DespawnMainePsychoMaxTac(self);
    self.m_mainePsychoSpawned = false;
    self.m_maineStreamSettleTicks = 0;
    self.m_maineCorpseBatchIndex = 0;
    self.m_maineSettleStallTicks = 0;
  }

  public static func DespawnMainePsychoMaxTac(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(self.GetGameInstance());
    let i: Int32 = 0;
    while i < ArraySize(self.m_pendingMaineMaxTacRequests) {
      if IsDefined(pss) && IsDefined(self.m_pendingMaineMaxTacRequests[i]) {
        pss.CancelSpawnRequest(self.m_pendingMaineMaxTacRequests[i].requestID);
      }
      i += 1;
    }
    ArrayClear(self.m_pendingMaineMaxTacRequests);

    let j: Int32 = 0;
    while j < ArraySize(self.m_maineMaxTac) {
      if IsDefined(pss) && IsDefined(self.m_maineMaxTac[j]) && EntityID.IsDefined(self.m_maineMaxTac[j].entityID) {
        pss.RequestDespawn(self.m_maineMaxTac[j].entityID);
      }
      j += 1;
    }
    ArrayClear(self.m_maineMaxTac);
    self.m_maineCombatRefreshTicks = 0;
    self.m_maineMaxTacProvoked = false;
    self.m_maineMaxTacStoodDown = false;
  }

  public static func DespawnMainePsychoCorpses(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(self.GetGameInstance());
    let i: Int32 = 0;
    while i < ArraySize(self.m_pendingMaineCorpseRequests) {
      if IsDefined(pss) && IsDefined(self.m_pendingMaineCorpseRequests[i]) {
        pss.CancelSpawnRequest(self.m_pendingMaineCorpseRequests[i].requestID);
      }
      i += 1;
    }
    ArrayClear(self.m_pendingMaineCorpseRequests);

    let j: Int32 = 0;
    while j < ArraySize(self.m_maineCorpses) {
      if IsDefined(pss) && EntityID.IsDefined(self.m_maineCorpses[j]) {
        pss.RequestDespawn(self.m_maineCorpses[j]);
      }
      j += 1;
    }
    ArrayClear(self.m_maineCorpses);
  }

  public static func RequestStage1PendingSpawn(self: ref<EdgerunnersEncounterSystem>, recordID: TweakDBID, fallbackRecordID: TweakDBID, x: Float, y: Float, approxZ: Float, faceTarget: Vector4, logLabel: String) -> ref<EdgerunnersPendingWaveSpawn> {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(self.GetGameInstance());
    let resolvedRec: TweakDBID = IsDefined(TweakDBInterface.GetCharacterRecord(recordID))
      ? recordID
      : fallbackRecordID;
    if !IsDefined(pss) || !TDBID.IsValid(resolvedRec) || !IsDefined(TweakDBInterface.GetCharacterRecord(resolvedRec)) {
      return null;
    }
    let spawnPos: Vector4 = EdgerunnersEncounterJournalAndDebug.MakeGroundPos(self, x, y, approxZ);
    let normDir: Vector4 = EdgerunnersCastSystem.ComputeFlatFacingDir(spawnPos, faceTarget);
    let dirRot: EulerAngles = EdgerunnersCastSystem.ComputeFlatFacingRot(spawnPos, faceTarget);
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
      return pending;
    }
    if NotEquals(logLabel, "") {
      FTLog(s"[Edgerunners2076] \(logLabel): RequestUnitSpawn returned 0u at (\(spawnPos.X), \(spawnPos.Y), \(spawnPos.Z)).");
    }
    return null;
  }

  public static func SpawnMainePsychoCorpseAt(self: ref<EdgerunnersEncounterSystem>, recordID: TweakDBID, x: Float, y: Float, approxZ: Float, faceTarget: Vector4) -> Void {
    let emptyFallback: TweakDBID;
    let pending: ref<EdgerunnersPendingWaveSpawn> = EdgerunnersEncounterStage1.RequestStage1PendingSpawn(self, recordID, emptyFallback, x, y, approxZ, faceTarget, "");
    if IsDefined(pending) {
      ArrayPush(self.m_pendingMaineCorpseRequests, pending);
    }
  }

  public static func FindPendingMaineCorpseIndex(self: ref<EdgerunnersEncounterSystem>, requestID: Uint32) -> Int32 {
    let i: Int32 = 0;
    while i < ArraySize(self.m_pendingMaineCorpseRequests) {
      if IsDefined(self.m_pendingMaineCorpseRequests[i]) && self.m_pendingMaineCorpseRequests[i].requestID == requestID {
        return i;
      }
      i += 1;
    }
    return -1;
  }

  public static func TryHandleMaineCorpseSpawnFinished(self: ref<EdgerunnersEncounterSystem>, requestResult: SpawnRequestResult) -> Bool {
    let idx: Int32 = EdgerunnersEncounterStage1.FindPendingMaineCorpseIndex(self, requestResult.requestID);
    if idx < 0 {
      return false;
    }
    let pending: ref<EdgerunnersPendingWaveSpawn> = self.m_pendingMaineCorpseRequests[idx];
    ArrayErase(self.m_pendingMaineCorpseRequests, idx);
    if !requestResult.success {
      return true;
    }
    let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(self.GetGameInstance());
    let i: Int32 = 0;
    while i < ArraySize(requestResult.spawnedObjects) {
      let npc: ref<NPCPuppet> = requestResult.spawnedObjects[i] as NPCPuppet;
      if IsDefined(npc) {
        if IsDefined(pending) && pending.hasTargetTransform && IsDefined(tp) {
          tp.Teleport(npc, pending.targetPos, pending.targetRot);
        }
        ArrayPush(self.m_maineCorpses, npc.GetEntityID());
        if !self.m_maineDorioShardDropped || !self.m_maineFaultShardDropped {
          EdgerunnersEncounterStage1.TryDropPendingMaineShards(self, npc, EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self));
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

  public static func SpawnMainePsychoMaxTacAt(self: ref<EdgerunnersEncounterSystem>, recordID: TweakDBID, x: Float, y: Float, approxZ: Float, faceTarget: Vector4) -> Void {
    let emptyFallback: TweakDBID;
    let pending: ref<EdgerunnersPendingWaveSpawn> = EdgerunnersEncounterStage1.RequestStage1PendingSpawn(self, recordID, emptyFallback, x, y, approxZ, faceTarget, "SpawnMainePsychoMaxTacAt");
    if IsDefined(pending) {
      ArrayPush(self.m_pendingMaineMaxTacRequests, pending);
    }
  }

  public static func FindPendingMaineMaxTacIndex(self: ref<EdgerunnersEncounterSystem>, requestID: Uint32) -> Int32 {
    let i: Int32 = 0;
    while i < ArraySize(self.m_pendingMaineMaxTacRequests) {
      if IsDefined(self.m_pendingMaineMaxTacRequests[i]) && self.m_pendingMaineMaxTacRequests[i].requestID == requestID {
        return i;
      }
      i += 1;
    }
    return -1;
  }

  public static func TryHandleMaineMaxTacSpawnFinished(self: ref<EdgerunnersEncounterSystem>, requestResult: SpawnRequestResult) -> Bool {
    let idx: Int32 = EdgerunnersEncounterStage1.FindPendingMaineMaxTacIndex(self, requestResult.requestID);
    if idx < 0 {
      return false;
    }
    let pending: ref<EdgerunnersPendingWaveSpawn> = self.m_pendingMaineMaxTacRequests[idx];
    ArrayErase(self.m_pendingMaineMaxTacRequests, idx);
    if !requestResult.success {
      return true;
    }

    let gi: GameInstance = self.GetGameInstance();
    let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(gi);
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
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
          if !self.m_maineMaxTacProvoked && IsDefined(player) && IsDefined(player.GetAttitudeAgent()) {
            agent.SetAttitudeTowards(player.GetAttitudeAgent(), EAIAttitude.AIA_Neutral);
          }
        }

        let rec: ref<EdgerunnersWaveEnemy> = new EdgerunnersWaveEnemy();
        rec.entityID = npc.GetEntityID();
        rec.puppet = npc;
        ArrayPush(self.m_maineMaxTac, rec);

        if maineActive {
          EdgerunnersEncounterStage1.PairMaineAndMaxTacCombat(self, maine, npc, player);
        }
      }
      i += 1;
    }
    return true;
  }

  public static func PairMaineAndMaxTacCombat(self: ref<EdgerunnersEncounterSystem>, maine: ref<NPCPuppet>, maxtac: ref<NPCPuppet>, player: ref<GameObject>) -> Void {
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
      if !self.m_maineMaxTacProvoked && IsDefined(playerAgent) {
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

  public static func RefreshMaineAndMaxTacCombat(self: ref<EdgerunnersEncounterSystem>, maine: ref<NPCPuppet>, player: ref<GameObject>) -> Void {
    if !IsDefined(maine) || maine.IsDead() || ScriptedPuppet.IsDefeated(maine) {
      return;
    }
    let i: Int32 = 0;
    while i < ArraySize(self.m_maineMaxTac) {
      let rec: ref<EdgerunnersWaveEnemy> = self.m_maineMaxTac[i];
      if IsDefined(rec) && IsDefined(rec.puppet) && !rec.puppet.IsDead() && !ScriptedPuppet.IsDefeated(rec.puppet) {
        EdgerunnersEncounterStage1.PairMaineAndMaxTacCombat(self, maine, rec.puppet, player);
      }
      i += 1;
    }
  }

  public static func OnMaineMaxTacDamagedByPlayer(self: ref<EdgerunnersEncounterSystem>, npc: ref<NPCPuppet>) -> Void {
    if !self.m_mainePsychoSpawned || !IsDefined(npc) {
      return;
    }
    if !self.HasMaineMaxTacEntity(npc.GetEntityID()) {
      return;
    }
    self.m_maineMaxTacProvoked = true;
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
    let playerAgent: ref<AttitudeAgent> = IsDefined(player) ? player.GetAttitudeAgent() : null;
    if !IsDefined(player) || !IsDefined(playerAgent) {
      return;
    }
    let vPos: Vector4 = player.GetWorldPosition();
    let i: Int32 = 0;
    while i < ArraySize(self.m_maineMaxTac) {
      let rec: ref<EdgerunnersWaveEnemy> = self.m_maineMaxTac[i];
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

  public static func StandDownMaineMaxTac(self: ref<EdgerunnersEncounterSystem>, player: ref<GameObject>, castSys: ref<EdgerunnersCastSystem>) -> Void {
    if self.m_maineMaxTacStoodDown {
      return;
    }
    self.m_maineMaxTacStoodDown = true;
    let maine: ref<NPCPuppet> = IsDefined(castSys) ? castSys.GetLivePuppetForRole(EdgerunnersCastRole.Maine) : null;
    let playerAgent: ref<AttitudeAgent> = IsDefined(player) ? player.GetAttitudeAgent() : null;

    let i: Int32 = 0;
    while i < ArraySize(self.m_maineMaxTac) {
      let rec: ref<EdgerunnersWaveEnemy> = self.m_maineMaxTac[i];
      if IsDefined(rec) && IsDefined(rec.puppet) && !rec.puppet.IsDead() && !ScriptedPuppet.IsDefeated(rec.puppet) {
        let mtTtc: ref<TargetTrackerComponent> = rec.puppet.GetTargetTrackerComponent();
        if IsDefined(maine) {
          if IsDefined(mtTtc) {
            mtTtc.RemoveThreat(mtTtc.MapThreat(maine));
          }
          TargetTrackingExtension.SetThreatPersistence(rec.puppet, maine, false, 1u);
        }
        if !self.m_maineMaxTacProvoked {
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

  public static func SpawnMainePsychoShardAt(self: ref<EdgerunnersEncounterSystem>, owner: ref<GameObject>, player: ref<GameObject>, itemTdbid: TweakDBID, journalPath: String, x: Float, y: Float, approxZ: Float) -> Bool {
    let gi: GameInstance = self.GetGameInstance();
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

    let dropPos: Vector4 = EdgerunnersEncounterJournalAndDebug.MakeGroundPos(self, x, y, approxZ);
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
      EdgerunnersEncounterMotelAndEndgame.DebugLog(self, s"Maine shard drop spawn failed for \(TDBID.ToStringDEBUG(itemTdbid)); rolled back item on NPC owner.");
      return false;
    }
    return true;
  }

  public static func TryDropPendingMaineShards(self: ref<EdgerunnersEncounterSystem>, owner: ref<GameObject>, player: ref<GameObject>) -> Void {
    if !IsDefined(owner) {
      return;
    }
    let anchor: Vector4 = EdgerunnersConfig.MainePsychoAnchorPosition();
    if !self.m_maineDorioShardDropped {
      self.m_maineDorioShardDropped = EdgerunnersEncounterStage1.SpawnMainePsychoShardAt(self, 
        owner,
        player,
        t"Items.Edgerunners2076_Shard_MaineDorio",
        "onscreens/emails/edgerunners2076/shard_maine_dorio",
        anchor.X - 2.6,
        anchor.Y + 1.8,
        anchor.Z
      );
    }
    if !self.m_maineFaultShardDropped {
      self.m_maineFaultShardDropped = EdgerunnersEncounterStage1.SpawnMainePsychoShardAt(self, 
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

  public static func SpawnMainePsychoScene(self: ref<EdgerunnersEncounterSystem>, player: ref<GameObject>, castSys: ref<EdgerunnersCastSystem>) -> Void {
    let anchor: Vector4 = EdgerunnersConfig.MainePsychoAnchorPosition();
    let approach: Vector4 = EdgerunnersConfig.MainePsychoSafeApproachPosition();

    self.m_mainePsychoSpawned = true;
    self.m_maineCombatRefreshTicks = 0;
    self.m_maineMaxTacProvoked = false;
    self.m_maineMaxTacStoodDown = false;
    self.m_maineCorpseBatchIndex = 0;
    self.m_maineSettleStallTicks = 0;

    let mainePos: Vector4 = EdgerunnersEncounterJournalAndDebug.MakeGroundPos(self, anchor.X, anchor.Y, anchor.Z);
    castSys.SpawnCastMemberAt(EdgerunnersCastRole.Maine, mainePos, approach, true, false);

    // 4 live MaxTac elites (MeleeMa, ShotgunMa, RifleMa, SniperWa — no HMG GunnerMb) pulled inward
    // around Maine while keeping the WNW approach corridor (-20, +10) completely unobstructed.
    // The 20 corpses (4 Trauma Team + 16 NCPD) stagger in 4 batches of 5 across subsequent 0.5s ticks.
    EdgerunnersEncounterStage1.SpawnMainePsychoMaxTacAt(self, t"Character.Edgerunners2076_MaineMaxTac_MeleeMa", anchor.X + 4.6, anchor.Y + 7.6, anchor.Z, mainePos);
    EdgerunnersEncounterStage1.SpawnMainePsychoMaxTacAt(self, t"Character.Edgerunners2076_MaineMaxTac_ShotgunMa", anchor.X + 8.2, anchor.Y - 1.2, anchor.Z, mainePos);
    EdgerunnersEncounterStage1.SpawnMainePsychoMaxTacAt(self, t"Character.Edgerunners2076_MaineMaxTac_RifleMa", anchor.X - 3.2, anchor.Y + 10.2, anchor.Z, mainePos);
    EdgerunnersEncounterStage1.SpawnMainePsychoMaxTacAt(self, t"Character.Edgerunners2076_MaineMaxTac_SniperWa", anchor.X + 7.8, anchor.Y - 9.2, anchor.Z, mainePos);

    FTLog("[Edgerunners2076] SpawnMainePsychoScene: spawned hostile Maine + 4 MaxTac (Melee/Shotgun/Rifle/Sniper); 20 corpses staggered in 4x5 batches.");
  }

  public static func SpawnNextMaineCorpseBatch(self: ref<EdgerunnersEncounterSystem>, anchor: Vector4) -> Void {
    let batch: Int32 = self.m_maineCorpseBatchIndex;
    if batch == 0 {
      // Batch 0: 4 Trauma Team corpses (first finished triggers TryDropPendingMaineShards) + 1st NCPD corpse.
      EdgerunnersEncounterStage1.SpawnMainePsychoCorpseAt(self, t"Character.trauma_soldier_ranged2_dian_ma", anchor.X - 0.4, anchor.Y + 3.6, anchor.Z, anchor);
      EdgerunnersEncounterStage1.SpawnMainePsychoCorpseAt(self, t"Character.trauma_soldier_ranged2_dian_ma", anchor.X + 3.2, anchor.Y + 2.8, anchor.Z, anchor);
      EdgerunnersEncounterStage1.SpawnMainePsychoCorpseAt(self, t"Character.trauma_soldier_shotgun2_zhuo_ma_rare", anchor.X - 3.8, anchor.Y - 1.8, anchor.Z, anchor);
      EdgerunnersEncounterStage1.SpawnMainePsychoCorpseAt(self, t"Character.trauma_rare_officer_chao_ma", anchor.X + 0.8, anchor.Y - 4.4, anchor.Z, anchor);
      EdgerunnersEncounterStage1.SpawnMainePsychoCorpseAt(self, t"Character.ncpd_police_ranged2_lexington_ma", anchor.X - 5.6, anchor.Y + 3.4, anchor.Z, anchor);
    } else if batch == 1 {
      // Batch 1: 5 mid-ring NCPD corpses.
      EdgerunnersEncounterStage1.SpawnMainePsychoCorpseAt(self, t"Character.ncpd_police_ranged2_lexington_wa", anchor.X - 2.8, anchor.Y + 6.2, anchor.Z, anchor);
      EdgerunnersEncounterStage1.SpawnMainePsychoCorpseAt(self, t"Character.ncpd_police_ranged2_saratoga_ma", anchor.X + 2.4, anchor.Y + 6.6, anchor.Z, anchor);
      EdgerunnersEncounterStage1.SpawnMainePsychoCorpseAt(self, t"Character.ncpd_police_ranged2_saratoga_wa", anchor.X + 6.4, anchor.Y + 3.8, anchor.Z, anchor);
      EdgerunnersEncounterStage1.SpawnMainePsychoCorpseAt(self, t"Character.ncpd_police_ranged2_copperhead_ma", anchor.X + 7.2, anchor.Y - 0.8, anchor.Z, anchor);
      EdgerunnersEncounterStage1.SpawnMainePsychoCorpseAt(self, t"Character.ncpd_police_ranged2_copperhead_wa", anchor.X + 5.4, anchor.Y - 5.2, anchor.Z, anchor);
    } else if batch == 2 {
      // Batch 2: 4 mid-ring NCPD corpses + 1st outer-mid NCPD corpse.
      EdgerunnersEncounterStage1.SpawnMainePsychoCorpseAt(self, t"Character.ncpd_police_melee2_baton_ma", anchor.X + 1.2, anchor.Y - 7.8, anchor.Z, anchor);
      EdgerunnersEncounterStage1.SpawnMainePsychoCorpseAt(self, t"Character.ncpd_police_melee2_baton_wa", anchor.X - 3.6, anchor.Y - 6.6, anchor.Z, anchor);
      EdgerunnersEncounterStage1.SpawnMainePsychoCorpseAt(self, t"Character.ncpd_constable_ranged1_lexington_ma", anchor.X - 7.2, anchor.Y - 3.4, anchor.Z, anchor);
      EdgerunnersEncounterStage1.SpawnMainePsychoCorpseAt(self, t"Character.ncpd_inspector_ranged1_lexington_ma", anchor.X - 6.8, anchor.Y + 0.4, anchor.Z, anchor);
      EdgerunnersEncounterStage1.SpawnMainePsychoCorpseAt(self, t"Character.ncpd_police_ranged2_saratoga_ma", anchor.X - 0.8, anchor.Y + 9.4, anchor.Z, anchor);
    } else if batch == 3 {
      // Batch 3: remaining 5 outer-mid NCPD corpses (4 Trauma Team + 16 NCPD = 20 total).
      EdgerunnersEncounterStage1.SpawnMainePsychoCorpseAt(self, t"Character.ncpd_police_ranged2_copperhead_wa", anchor.X + 9.2, anchor.Y + 2.8, anchor.Z, anchor);
      EdgerunnersEncounterStage1.SpawnMainePsychoCorpseAt(self, t"Character.ncpd_police_ranged2_lexington_wa", anchor.X + 8.8, anchor.Y - 4.6, anchor.Z, anchor);
      EdgerunnersEncounterStage1.SpawnMainePsychoCorpseAt(self, t"Character.ncpd_police_melee2_baton_ma", anchor.X + 4.4, anchor.Y - 8.8, anchor.Z, anchor);
      EdgerunnersEncounterStage1.SpawnMainePsychoCorpseAt(self, t"Character.ncpd_constable_melee1_baton_ma", anchor.X - 1.6, anchor.Y - 9.4, anchor.Z, anchor);
      EdgerunnersEncounterStage1.SpawnMainePsychoCorpseAt(self, t"Character.ncpd_inspector_melee1_baton_ma", anchor.X - 7.6, anchor.Y - 6.4, anchor.Z, anchor);
    }
    self.m_maineCorpseBatchIndex += 1;
    if self.m_maineCorpseBatchIndex == 4 {
      FTLog("[Edgerunners2076] SpawnNextMaineCorpseBatch: all 4 staggered corpse batches requested (4 Trauma Team + 16 NCPD = 20 total).");
    }
  }

  public static func CompleteMaineCyberpsycho(self: ref<EdgerunnersEncounterSystem>, peaceful: Bool, player: ref<GameObject>, qs: ref<QuestsSystem>, stateSys: ref<EdgerunnersStateSystem>) -> Void {
    if qs.GetFact(EdgerunnersFacts.MainePsychoDone()) != 0 {
      return;
    }

    stateSys.RecordMainePsychoCompleted(peaceful);
    EdgerunnersEncounterStage1.UnregisterMainePsychoMappin(self);

    let gi: GameInstance = self.GetGameInstance();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    EdgerunnersEncounterStage1.StandDownMaineMaxTac(self, player, castSys);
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
    EdgerunnersEncounterMotelAndEndgame.SendNativePhoneSms(self, 
      "contacts/regina_jones",
      "contacts/regina_jones/edgerunners_maine_psycho",
      msgPath
    );

    self.RefreshWorldProgressionWatches();
    FTLog(s"[Edgerunners2076] CompleteMaineCyberpsycho: completed (peaceful=\(peaceful), reward=$\(reward)).");
  }

  public static func AbandonMaineCyberpsycho(self: ref<EdgerunnersEncounterSystem>, qs: ref<QuestsSystem>, stateSys: ref<EdgerunnersStateSystem>) -> Void {
    if qs.GetFact(EdgerunnersFacts.MainePsychoDone()) != 0 {
      return;
    }
    stateSys.RecordMainePsychoAbandoned();
    EdgerunnersEncounterStage1.UnregisterMainePsychoMappin(self);
    EdgerunnersEncounterStage1.DespawnMainePsychoActors(self);
    EdgerunnersEncounterMotelAndEndgame.SendNativePhoneSms(self, 
      "contacts/regina_jones",
      "contacts/regina_jones/edgerunners_maine_psycho",
      "contacts/regina_jones/edgerunners_maine_psycho/msg_regina_maine_abandoned"
    );
    self.RefreshWorldProgressionWatches();
    FTLog("[Edgerunners2076] AbandonMaineCyberpsycho: V left active Maine scene (>115m) -> MaineDead=1, MainePsychoDone=1, MainePsychoAbandoned=1, 0 payout.");
  }

  public static func OnMaineCyberpsychoKilled(self: ref<EdgerunnersEncounterSystem>, npc: ref<NPCPuppet>) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
    if !IsDefined(qs) || !IsDefined(stateSys) {
      return;
    }
    if self.m_mainePsychoSpawned && qs.GetFact(EdgerunnersFacts.MainePsychoDone()) == 0 {
      EdgerunnersEncounterStage1.CompleteMaineCyberpsycho(self, false, player, qs, stateSys);
    }
  }

  public static func TickMainePsychoEncounter(self: ref<EdgerunnersEncounterSystem>, vPos: Vector4, player: ref<GameObject>, qs: ref<QuestsSystem>, stateSys: ref<EdgerunnersStateSystem>, castSys: ref<EdgerunnersCastSystem>) -> Bool {
    let eligible: Bool = EdgerunnersEncounterStage1.IsMainePsychoEligible(self);
    let anchor: Vector4 = EdgerunnersConfig.MainePsychoAnchorPosition();
    let dist2D: Float = Vector4.Distance2D(vPos, anchor);

    if !eligible {
      self.m_maineStreamSettleTicks = 0;
      self.m_maineSettleStallTicks = 0;
      if dist2D <= EdgerunnersConfig.MainePsychoSpawnRadius() && !self.m_maineSkipDiagLogged {
        self.m_maineSkipDiagLogged = true;
        FTLog(s"[Edgerunners2076] TickMainePsychoEncounter: near anchor (dist2D=\(dist2D)m) but ineligible (honeypot=\(qs.GetFact(EdgerunnersFacts.HoneypotExposed())), kiwiFail=\(qs.GetFact(EdgerunnersFacts.KiwiBreachFailed())), done=\(qs.GetFact(EdgerunnersFacts.MainePsychoDone())), dead=\(qs.GetFact(EdgerunnersFacts.MaineDead()))).");
      }
      if self.m_hasMainePsychoMappin {
        EdgerunnersEncounterStage1.UnregisterMainePsychoMappin(self);
      }
      if self.m_mainePsychoSpawned {
        if qs.GetFact(EdgerunnersFacts.MainePsychoDone()) == 1 {
          if !self.m_maineMaxTacStoodDown {
            EdgerunnersEncounterStage1.StandDownMaineMaxTac(self, player, castSys);
          }
          if dist2D > EdgerunnersConfig.MainePsychoDespawnRadius() {
            EdgerunnersEncounterStage1.DespawnMainePsychoActors(self);
            return false;
          }
          return true;
        }
        EdgerunnersEncounterStage1.CleanupMainePsychoEncounter(self);
      }
      return false;
    }

    if !self.m_hasMainePsychoMappin {
      EdgerunnersEncounterStage1.RegisterMainePsychoMappin(self);
    }

    if qs.GetFact(EdgerunnersFacts.MainePsychoSmsSent()) == 0 && self.m_reginaOpeningSmsCooldownTicks <= 0 {
      if EdgerunnersEncounterMotelAndEndgame.SendNativePhoneSms(self, 
        "contacts/regina_jones",
        "contacts/regina_jones/edgerunners_maine_psycho",
        "contacts/regina_jones/edgerunners_maine_psycho/msg_regina_maine_brief"
      ) {
        stateSys.RecordMainePsychoSmsSent();
        self.m_reginaOpeningSmsCooldownTicks = 2;
        FTLog("[Edgerunners2076] TickMainePsychoEncounter: sent Regina Maine briefing SMS (msg_regina_maine_brief); set shared SMS stagger cooldown=2.");
      }
    }

    if !self.m_mainePsychoSpawned {
      let inRange: Bool = dist2D <= EdgerunnersConfig.MainePsychoSpawnRadius();
      self.m_maineStreamSettleTicks = self.AdvanceOutdoorStreamSettleTicks(
        player,
        castSys,
        anchor,
        inRange,
        self.m_maineStreamSettleTicks
      );
      if self.m_maineStreamSettleTicks >= 2 && IsDefined(castSys) {
        FTLog(s"[Edgerunners2076] TickMainePsychoEncounter: terrain settle cleared (dist2D=\(dist2D), stallTicks=\(self.m_maineSettleStallTicks)); spawning Maine scene.");
        self.m_maineStreamSettleTicks = 0;
        self.m_maineSettleStallTicks = 0;
        EdgerunnersEncounterStage1.SpawnMainePsychoScene(self, player, castSys);
      } else if inRange {
        self.m_maineSettleStallTicks += 1;
        if self.m_maineSettleStallTicks % 10 == 1 {
          let gSnap: Bool = IsDefined(castSys) && castSys.IsGroundSnapActive();
          let rayP: Bool = IsDefined(player) && self.HasStaticTerrainHitAt(vPos.X, vPos.Y, vPos.Z + 15.0, vPos.Z - 35.0);
          let rayA: Bool = self.HasStaticTerrainHitAt(anchor.X, anchor.Y, anchor.Z + 25.0, anchor.Z - 45.0);
          FTLog(s"[Edgerunners2076] TickMainePsychoEncounter: waiting to settle (dist2D=\(dist2D), groundSnap=\(gSnap), rayPlayer=\(rayP), rayAnchor=\(rayA), settleTicks=\(self.m_maineStreamSettleTicks)).");
        }
      } else {
        self.m_maineSettleStallTicks = 0;
      }
      return true;
    }

    if dist2D > EdgerunnersConfig.MainePsychoDespawnRadius() {
      if qs.GetFact(EdgerunnersFacts.MainePsychoDone()) == 0 {
        EdgerunnersEncounterStage1.AbandonMaineCyberpsycho(self, qs, stateSys);
      } else {
        EdgerunnersEncounterStage1.DespawnMainePsychoActors(self);
      }
      return false;
    }

    if self.m_maineCorpseBatchIndex < 4 {
      EdgerunnersEncounterStage1.SpawnNextMaineCorpseBatch(self, anchor);
    }

    if IsDefined(castSys) && qs.GetFact(EdgerunnersFacts.MainePsychoDone()) == 0 {
      let maine: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Maine);
      if IsDefined(maine) {
        if !self.m_maineDorioShardDropped || !self.m_maineFaultShardDropped {
          EdgerunnersEncounterStage1.TryDropPendingMaineShards(self, maine, player);
        }
        if maine.IsDead() {
          EdgerunnersEncounterStage1.CompleteMaineCyberpsycho(self, false, player, qs, stateSys);
        } else if ScriptedPuppet.IsDefeated(maine)
          || StatusEffectSystem.ObjectHasStatusEffect(maine, t"BaseStatusEffect.Defeated")
          || StatusEffectSystem.ObjectHasStatusEffect(maine, t"BaseStatusEffect.Unconscious") {
          EdgerunnersEncounterStage1.CompleteMaineCyberpsycho(self, true, player, qs, stateSys);
        } else {
          self.m_maineCombatRefreshTicks += 1;
          if self.m_maineCombatRefreshTicks == 1 || self.m_maineCombatRefreshTicks % 2 == 1 {
            EdgerunnersEncounterStage1.RefreshMaineAndMaxTacCombat(self, maine, player);
          }
          let giMaine: GameInstance = self.GetGameInstance();
          let nowMaine: Float = EngineTime.ToFloat(GameInstance.GetSimTime(giMaine));
          let fbMaine: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(giMaine);
          if IsDefined(fbMaine) {
            if !self.m_maineArrivalVoPlayed && dist2D <= 35.0 {
              self.m_maineArrivalVoPlayed = true;
              self.m_maineArrivalVoTime = nowMaine;
              fbMaine.PlayWave2VoiceLine("Maine", n"Edgerunners2076_VO_maine_001", "Dorio?! Where the hell are you—stay back, kid, don't look at me!", "er2076_041", 4.4);
            } else if !self.m_maineSurgeVoPlayed && self.m_maineArrivalVoPlayed && (nowMaine - self.m_maineArrivalVoTime) >= 4.8 {
              let spsMaine: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(giMaine);
              if IsDefined(spsMaine) {
                let maineHp: Float = spsMaine.GetStatPoolValue(Cast<StatsObjectID>(maine.GetEntityID()), gamedataStatPoolType.Health, true);
                if maineHp <= 60.0 {
                  self.m_maineSurgeVoPlayed = true;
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

  public static func IsLucyApartmentEligible(self: ref<EdgerunnersEncounterSystem>) -> Bool {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(self.GetGameInstance());
    if !IsDefined(qs) {
      return false;
    }
    if qs.GetFact(EdgerunnersFacts.SmasherAttempted()) != 0
      || qs.GetFact(EdgerunnersFacts.QuestFailed()) != 0
      || qs.GetFact(EdgerunnersFacts.LucyPsychoDone()) != 0
      || qs.GetFact(EdgerunnersFacts.LucyDead()) != 0 {
      return false;
    }
    if self.m_spikedBdKnockoutActive || self.m_badlandsWave != 0 || self.m_corpoPlazaActive {
      return false;
    }
    return true;
  }

  public static func RegisterLucyApartmentMappin(self: ref<EdgerunnersEncounterSystem>) -> Void {
    EdgerunnersEncounterStage1.UnregisterLucyApartmentMappin(self);
    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(self.GetGameInstance());
    if !IsDefined(ms) {
      return;
    }
    let data: MappinData;
    data.mappinType = t"Mappins.StaticPointOfInterestMappinDefinition";
    data.variant = gamedataMappinVariant.HuntForPsychoVariant;
    data.active = true;
    data.visibleThroughWalls = false;
    self.m_lucyApartmentMappinID = ms.RegisterMappin(data, EdgerunnersConfig.LucyApartmentAnchorPosition());
    self.m_hasLucyApartmentMappin = true;
    EdgerunnersEncounterMotelAndEndgame.DebugLog(self, "Registered Japantown Lucy fake Cyberpsycho native HuntForPsychoVariant map pin.");
  }

  public static func UnregisterLucyApartmentMappin(self: ref<EdgerunnersEncounterSystem>) -> Void {
    if self.m_hasLucyApartmentMappin {
      let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(self.GetGameInstance());
      if IsDefined(ms) {
        ms.UnregisterMappin(self.m_lucyApartmentMappinID);
      }
      self.m_hasLucyApartmentMappin = false;
    }
  }

  public static func CleanupLucyApartmentEncounter(self: ref<EdgerunnersEncounterSystem>) -> Void {
    EdgerunnersEncounterStage1.UnregisterLucyApartmentMappin(self);
    EdgerunnersEncounterStage1.DespawnLucyApartmentActors(self);
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    if IsDefined(jm) && (!IsDefined(qs) || qs.GetFact(EdgerunnersFacts.LucyPsychoDone()) == 0) {
      EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/regina_jones/edgerunners_lucy_japantown/ch_regina_lucy_reply/reply_regina_lucy_not_psycho", "gameJournalPhoneChoiceEntry");
      EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/regina_jones/edgerunners_lucy_japantown/ch_regina_lucy_reply", "gameJournalPhoneChoiceGroup");
    }
  }

  public static func DespawnLucyApartmentActors(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(self.GetGameInstance());
    if IsDefined(castSys) && self.m_lucyApartmentSpawned {
      castSys.DespawnCastRole(EdgerunnersCastRole.Lucy);
    }
    EdgerunnersEncounterStage1.DespawnLucyApartmentCorpses(self);
    EdgerunnersEncounterStage1.DespawnLucyApartmentNetWatch(self);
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
    self.m_lucyStreamSettleTicks = 0;
    self.m_lucySettleStallTicks = 0;
  }

  public static func DespawnLucyApartmentCorpses(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(self.GetGameInstance());
    let i: Int32 = 0;
    while i < ArraySize(self.m_pendingLucyCorpseRequests) {
      if IsDefined(pss) && IsDefined(self.m_pendingLucyCorpseRequests[i]) {
        pss.CancelSpawnRequest(self.m_pendingLucyCorpseRequests[i].requestID);
      }
      i += 1;
    }
    ArrayClear(self.m_pendingLucyCorpseRequests);

    let j: Int32 = 0;
    while j < ArraySize(self.m_lucyCorpses) {
      if IsDefined(pss) && EntityID.IsDefined(self.m_lucyCorpses[j]) {
        pss.RequestDespawn(self.m_lucyCorpses[j]);
      }
      j += 1;
    }
    ArrayClear(self.m_lucyCorpses);
  }

  public static func DespawnLucyApartmentNetWatch(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(self.GetGameInstance());
    let i: Int32 = 0;
    while i < ArraySize(self.m_pendingLucyNetWatchRequests) {
      if IsDefined(pss) && IsDefined(self.m_pendingLucyNetWatchRequests[i]) {
        pss.CancelSpawnRequest(self.m_pendingLucyNetWatchRequests[i].requestID);
      }
      i += 1;
    }
    ArrayClear(self.m_pendingLucyNetWatchRequests);

    let j: Int32 = 0;
    while j < ArraySize(self.m_lucyNetWatch) {
      if IsDefined(pss) && IsDefined(self.m_lucyNetWatch[j]) && EntityID.IsDefined(self.m_lucyNetWatch[j].entityID) {
        pss.RequestDespawn(self.m_lucyNetWatch[j].entityID);
      }
      j += 1;
    }
    ArrayClear(self.m_lucyNetWatch);
  }

  public static func SpawnLucyApartmentCorpseAt(self: ref<EdgerunnersEncounterSystem>, recordID: TweakDBID, x: Float, y: Float, approxZ: Float, faceTarget: Vector4) -> Void {
    let pending: ref<EdgerunnersPendingWaveSpawn> = EdgerunnersEncounterStage1.RequestStage1PendingSpawn(self, recordID, t"Character.arasaka_netrunner_netrunner2_yukimura_ma_rare", x, y, approxZ, faceTarget, "");
    if IsDefined(pending) {
      ArrayPush(self.m_pendingLucyCorpseRequests, pending);
    }
  }

  public static func SpawnLucyApartmentNetWatchAt(self: ref<EdgerunnersEncounterSystem>, recordID: TweakDBID, fallbackRecordID: TweakDBID, x: Float, y: Float, approxZ: Float, faceTarget: Vector4) -> Void {
    let pending: ref<EdgerunnersPendingWaveSpawn> = EdgerunnersEncounterStage1.RequestStage1PendingSpawn(self, recordID, fallbackRecordID, x, y, approxZ, faceTarget, "");
    if IsDefined(pending) {
      ArrayPush(self.m_pendingLucyNetWatchRequests, pending);
    }
  }

  public static func FindPendingLucyCorpseIndex(self: ref<EdgerunnersEncounterSystem>, requestID: Uint32) -> Int32 {
    let i: Int32 = 0;
    while i < ArraySize(self.m_pendingLucyCorpseRequests) {
      if IsDefined(self.m_pendingLucyCorpseRequests[i]) && self.m_pendingLucyCorpseRequests[i].requestID == requestID {
        return i;
      }
      i += 1;
    }
    return -1;
  }

  public static func FindPendingLucyNetWatchIndex(self: ref<EdgerunnersEncounterSystem>, requestID: Uint32) -> Int32 {
    let i: Int32 = 0;
    while i < ArraySize(self.m_pendingLucyNetWatchRequests) {
      if IsDefined(self.m_pendingLucyNetWatchRequests[i]) && self.m_pendingLucyNetWatchRequests[i].requestID == requestID {
        return i;
      }
      i += 1;
    }
    return -1;
  }

  public static func TryHandleLucyCorpseSpawnFinished(self: ref<EdgerunnersEncounterSystem>, requestResult: SpawnRequestResult) -> Bool {
    let idx: Int32 = EdgerunnersEncounterStage1.FindPendingLucyCorpseIndex(self, requestResult.requestID);
    if idx < 0 {
      return false;
    }
    let pending: ref<EdgerunnersPendingWaveSpawn> = self.m_pendingLucyCorpseRequests[idx];
    ArrayErase(self.m_pendingLucyCorpseRequests, idx);
    if !requestResult.success {
      return true;
    }
    let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(self.GetGameInstance());
    let i: Int32 = 0;
    while i < ArraySize(requestResult.spawnedObjects) {
      let npc: ref<NPCPuppet> = requestResult.spawnedObjects[i] as NPCPuppet;
      if IsDefined(npc) {
        if IsDefined(pending) && pending.hasTargetTransform && IsDefined(tp) {
          tp.Teleport(npc, pending.targetPos, pending.targetRot);
        }
        ArrayPush(self.m_lucyCorpses, npc.GetEntityID());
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

  public static func TryHandleLucyNetWatchSpawnFinished(self: ref<EdgerunnersEncounterSystem>, requestResult: SpawnRequestResult) -> Bool {
    let idx: Int32 = EdgerunnersEncounterStage1.FindPendingLucyNetWatchIndex(self, requestResult.requestID);
    if idx < 0 {
      return false;
    }
    let pending: ref<EdgerunnersPendingWaveSpawn> = self.m_pendingLucyNetWatchRequests[idx];
    ArrayErase(self.m_pendingLucyNetWatchRequests, idx);
    if !requestResult.success {
      return true;
    }
    let gi: GameInstance = self.GetGameInstance();
    let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(gi);
    let ss: ref<StatsSystem> = GameInstance.GetStatsSystem(gi);
    let sps: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(gi);
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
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
        ArrayPush(self.m_lucyNetWatch, rec);

        if IsDefined(lucy) && !lucy.IsDead() {
          EdgerunnersEncounterStage1.PairLucyAndNetWatchCombat(self, lucy, npc, player);
        }
      }
      i += 1;
    }
    return true;
  }

  public static func PairLucyAndNetWatchCombat(self: ref<EdgerunnersEncounterSystem>, lucy: ref<NPCPuppet>, netwatch: ref<NPCPuppet>, player: ref<GameObject>) -> Void {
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
        if !self.m_lucyApartmentHostile {
          lucyAgent.SetAttitudeTowards(playerAgent, EAIAttitude.AIA_Neutral);
        }
        nwAgent.SetAttitudeTowards(playerAgent, EAIAttitude.AIA_Neutral);
      }
    }
    if !self.m_lucyApartmentCombatPresetSet {
      let lucyRmc: ref<ReactionManagerComponent> = lucy.GetStimReactionComponent();
      if IsDefined(lucyRmc) {
        lucyRmc.EdgerunnersForceAggressivePreset();
      }
      SenseComponent.RequestMainPresetChange(lucy, "Combat");
      self.m_lucyApartmentCombatPresetSet = true;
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

  public static func CountAliveLucyApartmentNetWatch(self: ref<EdgerunnersEncounterSystem>) -> Int32 {
    let alive: Int32 = 0;
    let i: Int32 = 0;
    while i < ArraySize(self.m_lucyNetWatch) {
      let rec: ref<EdgerunnersWaveEnemy> = self.m_lucyNetWatch[i];
      if IsDefined(rec) && IsDefined(rec.puppet) && !rec.puppet.IsDead() && !ScriptedPuppet.IsDefeated(rec.puppet) {
        alive += 1;
      }
      i += 1;
    }
    return alive;
  }

  public static func SpawnLucyApartmentScene(self: ref<EdgerunnersEncounterSystem>, castSys: ref<EdgerunnersCastSystem>) -> Void {
    let anchor: Vector4 = EdgerunnersConfig.LucyApartmentAnchorPosition();

    self.m_lucyApartmentSpawned = true;
    self.m_lucyApartmentCombatPresetSet = false;
    self.m_lucyApartmentHitByPlayer = false;
    self.m_lucyApartmentHostile = false;
    self.m_lucyApartmentWalkingAway = false;
    self.m_lucyApartmentHangAroundElapsed = 0.0;
    self.m_lucyApartmentMissingTicks = 0;
    self.m_lucyApartmentCombatRefreshTicks = 0;
    self.m_lucyApartmentHostileRefreshTicks = 0;
    self.m_lucyApartmentNextHackNetWatchTime = 0.0;

    let lucyPos: Vector4 = EdgerunnersEncounterJournalAndDebug.MakeGroundPos(self, anchor.X - 1.5, anchor.Y + 1.0, anchor.Z);
    let fightFocus: Vector4 = EdgerunnersEncounterJournalAndDebug.MakeGroundPos(self, anchor.X + 2.8, anchor.Y + 0.2, anchor.Z);
    castSys.SpawnIsolatedNeutralCastMemberAt(EdgerunnersCastRole.Lucy, lucyPos, fightFocus);

    // 2 dead Arasaka netrunners beside Lucy.
    EdgerunnersEncounterStage1.SpawnLucyApartmentCorpseAt(self, 
      t"Character.arasaka_netrunner_netrunner2_yukimura_ma_rare",
      anchor.X - 2.8,
      anchor.Y + 2.2,
      anchor.Z,
      anchor
    );
    EdgerunnersEncounterStage1.SpawnLucyApartmentCorpseAt(self, 
      t"Character.arasaka_netrunner_netrunner2_yukimura_wa_rare",
      anchor.X - 2.4,
      anchor.Y - 0.4,
      anchor.Z,
      anchor
    );

    // 2 weak NetWatch agents (120 HP / 0 armor) cornering Lucy.
    EdgerunnersEncounterStage1.SpawnLucyApartmentNetWatchAt(self, 
      t"Character.Edgerunners2076_LucyNetWatch_Handgun",
      t"Character.mws_se5_06_netwatch_handgun_ma",
      anchor.X + 2.8,
      anchor.Y + 1.8,
      anchor.Z,
      lucyPos
    );
    EdgerunnersEncounterStage1.SpawnLucyApartmentNetWatchAt(self, 
      t"Character.Edgerunners2076_LucyNetWatch_Rifle",
      t"Character.mws_se5_06_netwatch_rifle_ma",
      anchor.X + 3.0,
      anchor.Y - 1.4,
      anchor.Z,
      lucyPos
    );

    EdgerunnersEncounterMotelAndEndgame.DebugLog(self, "Spawned Japantown Lucy fake Cyberpsycho scene (Lucy, 2 dead Arasaka netrunners, 2 weak NetWatch agents).");
  }

  public static func TriggerLucyApartmentConfrontation(self: ref<EdgerunnersEncounterSystem>, lucy: ref<NPCPuppet>, vPos: Vector4, stateSys: ref<EdgerunnersStateSystem>, fb: ref<EdgerunnersFeedbackSystem>, opt keepFacingCombat: Bool) -> Void {
    let gi: GameInstance = self.GetGameInstance();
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
    EdgerunnersEncounterStage1.UnregisterLucyApartmentMappin(self);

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
    self.RefreshWorldProgressionWatches();
    FTLog("[Edgerunners2076] TriggerLucyApartmentConfrontation: fake sighting failed + Regina reply SMS armed + world watches refreshed.");
  }

  public static func IsLucyApartmentActive(self: ref<EdgerunnersEncounterSystem>) -> Bool {
    return self.m_lucyApartmentSpawned && !self.m_constructionSiteSpawned && self.m_revengeState == 0;
  }

  public static func DevSetForceLucyHoodie(self: ref<EdgerunnersEncounterSystem>, enabled: Bool) -> Void {
    self.m_devForceLucyHoodie = enabled;
  }

  public static func IsLucyHoodieEncounterActive(self: ref<EdgerunnersEncounterSystem>) -> Bool {
    if self.m_devForceLucyHoodie {
      return true;
    }
    return (EdgerunnersEncounterStage1.IsLucyApartmentActive(self) || self.m_constructionSiteSpawned)
      && !self.m_corpoPlazaActive
      && !self.m_reunionSpawned
      && self.m_getawaySuvState == 0
      && self.m_revengeState == 0;
  }

  public static func DispatchFakePsychoWalkToSunsetMotel(self: ref<EdgerunnersEncounterSystem>, npc: ref<NPCPuppet>) -> Bool {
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

  public static func EscalateLucyApartmentHostile(self: ref<EdgerunnersEncounterSystem>, lucy: ref<NPCPuppet>, player: ref<GameObject>, vPos: Vector4, now: Float) -> Void {
    if self.m_lucyApartmentHostile || !IsDefined(lucy) || lucy.IsDead() || !IsDefined(player) {
      return;
    }
    self.m_lucyApartmentHostile = true;
    self.m_lucyApartmentWalkingAway = false;
    self.m_lucyApartmentHangAroundElapsed = 0.0;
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
    self.m_lucyApartmentHostileRefreshTicks = 0;
    NPCPuppet.ChangeHighLevelState(lucy, gamedataNPCHighLevelState.Combat);
    AIActionHelper.TryStartCombatWithTarget(lucy, player);
    EdgerunnersEncounterStage1.TryUploadLucyQuickhack(self, lucy, player, now);
    FTLog("[Edgerunners2076] EscalateLucyApartmentHostile: V closed within 10m or attacked -> Lucy immediately turned hostile + started quickhacks (leashed).");
  }

  public static func DeescalateLucyApartment(self: ref<EdgerunnersEncounterSystem>, lucy: ref<NPCPuppet>, player: ref<GameObject>, aliveNetWatch: Int32) -> Void {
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
    self.m_lucyApartmentHostile = false;
    self.m_lucyApartmentWalkingAway = false;
    self.m_lucyApartmentHangAroundElapsed = 0.0;
    self.m_lucyApartmentMissingTicks = 0;
    self.m_lucyApartmentHitByPlayer = false;
    self.m_lucyApartmentHostileRefreshTicks = 0;
    FTLog("[Edgerunners2076] DeescalateLucyApartment: V left leash range -> Lucy de-aggroed and will not chase.");
  }

  public static func OnLucyApartmentDamagedByPlayer(self: ref<EdgerunnersEncounterSystem>, npc: ref<NPCPuppet>) -> Void {
    if !EdgerunnersEncounterStage1.IsLucyApartmentActive(self) || !IsDefined(npc) {
      return;
    }
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(self.GetGameInstance());
    if !IsDefined(castSys) {
      return;
    }
    let liveLucy: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Lucy);
    if IsDefined(liveLucy) && liveLucy.GetEntityID() == npc.GetEntityID() {
      self.m_lucyApartmentHitByPlayer = true;
    }
  }

  public static func OnLucyApartmentKilled(self: ref<EdgerunnersEncounterSystem>, npc: ref<NPCPuppet>, killedByPlayer: Bool) -> Void {
    if !EdgerunnersEncounterStage1.IsLucyApartmentActive(self) {
      return;
    }
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if !IsDefined(qs) || !IsDefined(stateSys) {
      return;
    }
    if qs.GetFact(EdgerunnersFacts.LucyPsychoDone()) == 1 {
      return;
    }

    stateSys.RecordLucyDeath();
    EdgerunnersEncounterStage1.UnregisterLucyApartmentMappin(self);

    // Explicitly deactivate the false-alarm reply BEFORE latching LucyPsychoFailed & LucyPsychoDone.
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    if IsDefined(jm) {
      EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/regina_jones/edgerunners_lucy_japantown/ch_regina_lucy_reply/reply_regina_lucy_not_psycho", "gameJournalPhoneChoiceEntry");
      EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/regina_jones/edgerunners_lucy_japantown/ch_regina_lucy_reply", "gameJournalPhoneChoiceGroup");
    }

    if qs.GetFact(EdgerunnersFacts.LucyPsychoFailed()) == 0 {
      stateSys.RecordLucyPsychoFailed();
    }
    stateSys.RecordLucyPsychoDone();

    if killedByPlayer || self.m_lucyApartmentHitByPlayer {
      let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
      let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(gi);
      if IsDefined(player) && IsDefined(ts) {
        ts.GiveItem(player, MarketSystem.Money(), EdgerunnersConfig.LucyApartmentKilledRewardEddies());
      }
      EdgerunnersEncounterMotelAndEndgame.SendNativePhoneSms(self, 
        "contacts/regina_jones",
        "contacts/regina_jones/edgerunners_lucy_japantown",
        "contacts/regina_jones/edgerunners_lucy_japantown/msg_regina_lucy_killed"
      );
      FTLog("[Edgerunners2076] OnLucyApartmentKilled: player killed Lucy -> paid 2000eb, sent Regina killed SMS, NO car chase triggered.");
    }

    self.RefreshWorldProgressionWatches();
    EdgerunnersEncounterJournalAndDebug.EnsureMonitorRunning(self);
  }

  public static func OnReginaLucySmsReplySelected(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if !IsDefined(qs) || !IsDefined(stateSys) {
      return;
    }
    if qs.GetFact(EdgerunnersFacts.LucyPsychoDone()) == 1 {
      return;
    }
    stateSys.RecordLucyPsychoDone();
    EdgerunnersEncounterMotelAndEndgame.SendNativePhoneSms(self, 
      "contacts/regina_jones",
      "contacts/regina_jones/edgerunners_lucy_japantown",
      "contacts/regina_jones/edgerunners_lucy_japantown/msg_regina_lucy_closed"
    );
    self.RefreshWorldProgressionWatches();
    FTLog("[Edgerunners2076] OnReginaLucySmsReplySelected: Regina Lucy false-alarm reply selected -> LucyPsychoDone=1.");
  }

  public static func TickLucyApartmentEncounter(self: ref<EdgerunnersEncounterSystem>, vPos: Vector4, player: ref<GameObject>, qs: ref<QuestsSystem>, stateSys: ref<EdgerunnersStateSystem>, castSys: ref<EdgerunnersCastSystem>, fb: ref<EdgerunnersFeedbackSystem>) -> Bool {
    let eligible: Bool = EdgerunnersEncounterStage1.IsLucyApartmentEligible(self);
    let anchor: Vector4 = EdgerunnersConfig.LucyApartmentAnchorPosition();
    let dist2D: Float = Vector4.Distance2D(vPos, anchor);

    if !eligible {
      self.m_lucyStreamSettleTicks = 0;
      self.m_lucySettleStallTicks = 0;
      if dist2D <= EdgerunnersConfig.LucyApartmentSpawnRadius() && !self.m_lucySkipDiagLogged {
        self.m_lucySkipDiagLogged = true;
        FTLog(s"[Edgerunners2076] TickLucyApartmentEncounter: near anchor (dist2D=\(dist2D)m) but ineligible (honeypot=\(qs.GetFact(EdgerunnersFacts.HoneypotExposed())), kiwiFail=\(qs.GetFact(EdgerunnersFacts.KiwiBreachFailed())), done=\(qs.GetFact(EdgerunnersFacts.LucyPsychoDone())), failed=\(qs.GetFact(EdgerunnersFacts.LucyPsychoFailed())), lucyDead=\(qs.GetFact(EdgerunnersFacts.LucyDead()))).");
      }
      if self.m_hasLucyApartmentMappin {
        EdgerunnersEncounterStage1.UnregisterLucyApartmentMappin(self);
      }
      if self.m_lucyApartmentSpawned {
        if qs.GetFact(EdgerunnersFacts.LucyPsychoFailed()) == 1 || qs.GetFact(EdgerunnersFacts.LucyDead()) == 1 {
          let lucyPost: ref<NPCPuppet> = IsDefined(castSys) ? castSys.GetLivePuppetForRole(EdgerunnersCastRole.Lucy) : null;
          let aliveNwPost: Int32 = EdgerunnersEncounterStage1.CountAliveLucyApartmentNetWatch(self);
          if self.m_lucyApartmentHostile || aliveNwPost > 0 {
            self.m_lucyApartmentHangAroundElapsed = 0.0;
          } else if !self.m_lucyApartmentWalkingAway
            && IsDefined(lucyPost) && lucyPost.IsAttached() && !lucyPost.IsDead() && !ScriptedPuppet.IsDefeated(lucyPost) {
            self.m_lucyApartmentHangAroundElapsed += 0.5;
            if self.m_lucyApartmentHangAroundElapsed >= EdgerunnersConfig.FakePsychoHangAroundSeconds() {
              self.m_lucyApartmentWalkingAway = EdgerunnersEncounterStage1.DispatchFakePsychoWalkToSunsetMotel(self, lucyPost);
            }
          }
          if self.m_lucyApartmentWalkingAway && IsDefined(lucyPost) && !lucyPost.IsDead() {
            if Vector4.Distance2D(vPos, lucyPost.GetWorldPosition()) > EdgerunnersConfig.FakePsychoWalkAwayDespawnRadius() {
              EdgerunnersEncounterStage1.DespawnLucyApartmentActors(self);
              return false;
            }
            return true;
          }
          if dist2D > EdgerunnersConfig.LucyApartmentDespawnRadius() {
            self.m_lucyApartmentRespawnAttempts = 0;
            EdgerunnersEncounterStage1.DespawnLucyApartmentActors(self);
            return false;
          }
          return true;
        }
        EdgerunnersEncounterStage1.CleanupLucyApartmentEncounter(self);
      }
      return false;
    }

    let failed: Bool = qs.GetFact(EdgerunnersFacts.LucyPsychoFailed()) == 1;
    if !failed {
      self.m_lucySkipDiagLogged = false;
      if !self.m_hasLucyApartmentMappin {
        EdgerunnersEncounterStage1.RegisterLucyApartmentMappin(self);
      }
      if qs.GetFact(EdgerunnersFacts.LucyPsychoBriefSent()) == 0 && self.m_reginaOpeningSmsCooldownTicks <= 0 {
        if EdgerunnersEncounterMotelAndEndgame.SendNativePhoneSms(self, 
          "contacts/regina_jones",
          "contacts/regina_jones/edgerunners_lucy_japantown",
          "contacts/regina_jones/edgerunners_lucy_japantown/msg_regina_lucy_pin"
        ) {
          stateSys.RecordLucyPsychoBriefSent();
          self.m_reginaOpeningSmsCooldownTicks = 2;
          FTLog("[Edgerunners2076] TickLucyApartmentEncounter: sent Regina Lucy briefing SMS (msg_regina_lucy_pin); set shared SMS stagger cooldown=2.");
        }
      }
      if !self.m_lucyApartmentSpawned {
        let inRange: Bool = dist2D <= EdgerunnersConfig.LucyApartmentSpawnRadius();
        self.m_lucyStreamSettleTicks = self.AdvanceOutdoorStreamSettleTicks(
          player,
          castSys,
          anchor,
          inRange,
          self.m_lucyStreamSettleTicks
        );
        if self.m_lucyStreamSettleTicks >= 2 && IsDefined(castSys) {
          FTLog(s"[Edgerunners2076] TickLucyApartmentEncounter: terrain settle cleared (dist2D=\(dist2D), stallTicks=\(self.m_lucySettleStallTicks)); spawning Lucy scene.");
          self.m_lucyStreamSettleTicks = 0;
          self.m_lucySettleStallTicks = 0;
          EdgerunnersEncounterStage1.SpawnLucyApartmentScene(self, castSys);
        } else if inRange {
          self.m_lucySettleStallTicks += 1;
          if self.m_lucySettleStallTicks % 10 == 1 {
            let gSnap: Bool = IsDefined(castSys) && castSys.IsGroundSnapActive();
            let rayP: Bool = IsDefined(player) && self.HasStaticTerrainHitAt(vPos.X, vPos.Y, vPos.Z + 15.0, vPos.Z - 35.0);
            let rayA: Bool = self.HasStaticTerrainHitAt(anchor.X, anchor.Y, anchor.Z + 25.0, anchor.Z - 45.0);
            FTLog(s"[Edgerunners2076] TickLucyApartmentEncounter: waiting to settle (dist2D=\(dist2D), inRange=\(inRange), groundSnap=\(gSnap), rayPlayer=\(rayP), rayAnchor=\(rayA), settleTicks=\(self.m_lucyStreamSettleTicks)).");
          }
        } else {
          self.m_lucySettleStallTicks = 0;
        }
        return true;
      }
    } else {
      if self.m_hasLucyApartmentMappin {
        EdgerunnersEncounterStage1.UnregisterLucyApartmentMappin(self);
      }
      if !self.m_lucyApartmentSpawned && dist2D <= EdgerunnersConfig.LucyApartmentSpawnRadius() && !self.m_lucySkipDiagLogged {
        self.m_lucySkipDiagLogged = true;
        FTLog(s"[Edgerunners2076] TickLucyApartmentEncounter: near anchor (dist2D=\(dist2D)m) skipping spawn because LucyPsychoFailed=1 (awaiting Regina SMS reply).");
      }
    }

    if !self.m_lucyApartmentSpawned {
      return true;
    }

    let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(self.GetGameInstance()));
    let lucy: ref<NPCPuppet> = IsDefined(castSys) ? castSys.GetLivePuppetForRole(EdgerunnersCastRole.Lucy) : null;
    let aliveNetWatch: Int32 = EdgerunnersEncounterStage1.CountAliveLucyApartmentNetWatch(self);

    if self.m_lucyApartmentWalkingAway && IsDefined(lucy) && !lucy.IsDead() {
      if Vector4.Distance2D(vPos, lucy.GetWorldPosition()) > EdgerunnersConfig.FakePsychoWalkAwayDespawnRadius() {
        EdgerunnersEncounterStage1.DespawnLucyApartmentActors(self);
        return true;
      }
    } else if dist2D > EdgerunnersConfig.LucyApartmentDespawnRadius() {
      self.m_lucyApartmentRespawnAttempts = 0;
      EdgerunnersEncounterStage1.DespawnLucyApartmentActors(self);
      return true;
    }

    if IsDefined(lucy) {
      self.m_lucyApartmentMissingTicks = 0;
    } else if !failed && qs.GetFact(EdgerunnersFacts.LucyDead()) == 0
      && dist2D <= EdgerunnersConfig.LucyApartmentSpawnRadius()
      && IsDefined(castSys) && !castSys.HasPendingSpawnForRole(EdgerunnersCastRole.Lucy) {
      self.m_lucyApartmentMissingTicks += 1;
      if self.m_lucyApartmentMissingTicks >= 6 && self.m_lucyApartmentRespawnAttempts < 3 {
        self.m_lucyApartmentRespawnAttempts += 1;
        FTLog(s"[Edgerunners2076] Self-healing missing Lucy puppet (attempt \(self.m_lucyApartmentRespawnAttempts)/3, dist2D=\(dist2D)m).");
        EdgerunnersEncounterStage1.DespawnLucyApartmentActors(self);
        return true;
      }
    }

    if aliveNetWatch > 0 && IsDefined(lucy) && !lucy.IsDead() {
      self.m_lucyApartmentCombatRefreshTicks += 1;
      if self.m_lucyApartmentCombatRefreshTicks >= 2 {
        self.m_lucyApartmentCombatRefreshTicks = 0;
        let i: Int32 = 0;
        while i < ArraySize(self.m_lucyNetWatch) {
          let rec: ref<EdgerunnersWaveEnemy> = self.m_lucyNetWatch[i];
          if IsDefined(rec) && IsDefined(rec.puppet) && !rec.puppet.IsDead() && !ScriptedPuppet.IsDefeated(rec.puppet) {
            EdgerunnersEncounterStage1.PairLucyAndNetWatchCombat(self, lucy, rec.puppet, player);
            if now >= self.m_lucyApartmentNextHackNetWatchTime {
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
              self.m_lucyApartmentNextHackNetWatchTime = now + 2.0;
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
        EdgerunnersEncounterStage1.TriggerLucyApartmentConfrontation(self, lucy, vPos, stateSys, fb, aliveNetWatch > 0);
        failed = true;
      }

      if self.m_lucyApartmentHostile || aliveNetWatch > 0 {
        self.m_lucyApartmentHangAroundElapsed = 0.0;
      } else if failed && !self.m_lucyApartmentWalkingAway
        && lucy.IsAttached() && !ScriptedPuppet.IsDefeated(lucy) {
        self.m_lucyApartmentHangAroundElapsed += 0.5;
        if self.m_lucyApartmentHangAroundElapsed >= EdgerunnersConfig.FakePsychoHangAroundSeconds() {
          self.m_lucyApartmentWalkingAway = EdgerunnersEncounterStage1.DispatchFakePsychoWalkToSunsetMotel(self, lucy);
        }
      }

      if !self.m_lucyApartmentHostile {
        if (distToLucy <= EdgerunnersConfig.LucyApartmentImmediateAggroRadius() || self.m_lucyApartmentHitByPlayer) && withinLeash {
          EdgerunnersEncounterStage1.EscalateLucyApartmentHostile(self, lucy, player, vPos, now);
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
          EdgerunnersEncounterStage1.DeescalateLucyApartment(self, lucy, player, aliveNetWatch);
        } else {
          if now >= self.m_lucyNextHackTime {
            EdgerunnersEncounterStage1.TryUploadLucyQuickhack(self, lucy, player, now);
          }
          self.m_lucyApartmentHostileRefreshTicks += 1;
          if self.m_lucyApartmentHostileRefreshTicks >= 4 {
            self.m_lucyApartmentHostileRefreshTicks = 0;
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

  public static func IsRebeccaAllFoodsEligible(self: ref<EdgerunnersEncounterSystem>) -> Bool {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(self.GetGameInstance());
    if !IsDefined(qs) {
      return false;
    }
    if qs.GetFact(EdgerunnersFacts.SmasherAttempted()) != 0
      || qs.GetFact(EdgerunnersFacts.QuestFailed()) != 0
      || qs.GetFact(EdgerunnersFacts.RebeccaPsychoDone()) != 0
      || qs.GetFact(EdgerunnersFacts.RebeccaDead()) != 0 {
      return false;
    }
    if self.m_spikedBdKnockoutActive || self.m_badlandsWave != 0 || self.m_corpoPlazaActive {
      return false;
    }
    return true;
  }

  public static func RegisterRebeccaAllFoodsMappin(self: ref<EdgerunnersEncounterSystem>) -> Void {
    EdgerunnersEncounterStage1.UnregisterRebeccaAllFoodsMappin(self);
    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(self.GetGameInstance());
    if !IsDefined(ms) {
      return;
    }
    let data: MappinData;
    data.mappinType = t"Mappins.StaticPointOfInterestMappinDefinition";
    data.variant = gamedataMappinVariant.HuntForPsychoVariant;
    data.active = true;
    data.visibleThroughWalls = false;
    self.m_rebeccaAllFoodsMappinID = ms.RegisterMappin(data, EdgerunnersConfig.AllFoodsAnchorPosition());
    self.m_hasRebeccaAllFoodsMappin = true;
    EdgerunnersEncounterMotelAndEndgame.DebugLog(self, "Registered All Foods Rebecca fake Cyberpsycho native HuntForPsychoVariant map pin.");
  }

  public static func UnregisterRebeccaAllFoodsMappin(self: ref<EdgerunnersEncounterSystem>) -> Void {
    if self.m_hasRebeccaAllFoodsMappin {
      let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(self.GetGameInstance());
      if IsDefined(ms) {
        ms.UnregisterMappin(self.m_rebeccaAllFoodsMappinID);
      }
      self.m_hasRebeccaAllFoodsMappin = false;
    }
  }

  public static func CleanupRebeccaAllFoodsEncounter(self: ref<EdgerunnersEncounterSystem>) -> Void {
    EdgerunnersEncounterStage1.UnregisterRebeccaAllFoodsMappin(self);
    EdgerunnersEncounterStage1.DespawnRebeccaAllFoodsActors(self);
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    if IsDefined(jm) && (!IsDefined(qs) || qs.GetFact(EdgerunnersFacts.RebeccaPsychoDone()) == 0) {
      EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/regina_jones/edgerunners_rebecca_allfoods/ch_regina_allfoods_reply/reply_regina_rebecca_not_psycho", "gameJournalPhoneChoiceEntry");
      EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/regina_jones/edgerunners_rebecca_allfoods/ch_regina_allfoods_reply", "gameJournalPhoneChoiceGroup");
    }
  }

  public static func DespawnRebeccaAllFoodsActors(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(self.GetGameInstance());
    if IsDefined(castSys) && self.m_rebeccaAllFoodsSpawned {
      castSys.DespawnCastRole(EdgerunnersCastRole.Rebecca);
    }
    EdgerunnersEncounterStage1.DespawnAllFoodsCorpses(self);
    EdgerunnersEncounterStage1.DespawnAllFoodsMaelstrom(self);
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
    self.m_rebeccaStreamSettleTicks = 0;
  }

  public static func DespawnAllFoodsCorpses(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(self.GetGameInstance());
    let i: Int32 = 0;
    while i < ArraySize(self.m_pendingAllFoodsCorpseRequests) {
      if IsDefined(pss) && IsDefined(self.m_pendingAllFoodsCorpseRequests[i]) {
        pss.CancelSpawnRequest(self.m_pendingAllFoodsCorpseRequests[i].requestID);
      }
      i += 1;
    }
    ArrayClear(self.m_pendingAllFoodsCorpseRequests);

    let j: Int32 = 0;
    while j < ArraySize(self.m_allFoodsCorpses) {
      if IsDefined(pss) && EntityID.IsDefined(self.m_allFoodsCorpses[j]) {
        pss.RequestDespawn(self.m_allFoodsCorpses[j]);
      }
      j += 1;
    }
    ArrayClear(self.m_allFoodsCorpses);
  }

  public static func DespawnAllFoodsMaelstrom(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(self.GetGameInstance());
    let i: Int32 = 0;
    while i < ArraySize(self.m_pendingAllFoodsMaelstromRequests) {
      if IsDefined(pss) && IsDefined(self.m_pendingAllFoodsMaelstromRequests[i]) {
        pss.CancelSpawnRequest(self.m_pendingAllFoodsMaelstromRequests[i].requestID);
      }
      i += 1;
    }
    ArrayClear(self.m_pendingAllFoodsMaelstromRequests);

    let j: Int32 = 0;
    while j < ArraySize(self.m_allFoodsMaelstrom) {
      if IsDefined(pss) && IsDefined(self.m_allFoodsMaelstrom[j]) && EntityID.IsDefined(self.m_allFoodsMaelstrom[j].entityID) {
        pss.RequestDespawn(self.m_allFoodsMaelstrom[j].entityID);
      }
      j += 1;
    }
    ArrayClear(self.m_allFoodsMaelstrom);
  }

  public static func SpawnAllFoodsCorpseAt(self: ref<EdgerunnersEncounterSystem>, recordID: TweakDBID, x: Float, y: Float, approxZ: Float, faceTarget: Vector4) -> Void {
    let pending: ref<EdgerunnersPendingWaveSpawn> = EdgerunnersEncounterStage1.RequestStage1PendingSpawn(self, recordID, t"Character.maelstrom_grunt1_ranged1_lexington_ma", x, y, approxZ, faceTarget, "");
    if IsDefined(pending) {
      ArrayPush(self.m_pendingAllFoodsCorpseRequests, pending);
    }
  }

  public static func SpawnAllFoodsLiveMaelstromAt(self: ref<EdgerunnersEncounterSystem>, recordID: TweakDBID, fallbackRecordID: TweakDBID, x: Float, y: Float, approxZ: Float, faceTarget: Vector4) -> Void {
    let pending: ref<EdgerunnersPendingWaveSpawn> = EdgerunnersEncounterStage1.RequestStage1PendingSpawn(self, recordID, fallbackRecordID, x, y, approxZ, faceTarget, "");
    if IsDefined(pending) {
      ArrayPush(self.m_pendingAllFoodsMaelstromRequests, pending);
    }
  }

  public static func FindPendingAllFoodsCorpseIndex(self: ref<EdgerunnersEncounterSystem>, requestID: Uint32) -> Int32 {
    let i: Int32 = 0;
    while i < ArraySize(self.m_pendingAllFoodsCorpseRequests) {
      if IsDefined(self.m_pendingAllFoodsCorpseRequests[i]) && self.m_pendingAllFoodsCorpseRequests[i].requestID == requestID {
        return i;
      }
      i += 1;
    }
    return -1;
  }

  public static func FindPendingAllFoodsMaelstromIndex(self: ref<EdgerunnersEncounterSystem>, requestID: Uint32) -> Int32 {
    let i: Int32 = 0;
    while i < ArraySize(self.m_pendingAllFoodsMaelstromRequests) {
      if IsDefined(self.m_pendingAllFoodsMaelstromRequests[i]) && self.m_pendingAllFoodsMaelstromRequests[i].requestID == requestID {
        return i;
      }
      i += 1;
    }
    return -1;
  }

  public static func TryHandleAllFoodsCorpseSpawnFinished(self: ref<EdgerunnersEncounterSystem>, requestResult: SpawnRequestResult) -> Bool {
    let idx: Int32 = EdgerunnersEncounterStage1.FindPendingAllFoodsCorpseIndex(self, requestResult.requestID);
    if idx < 0 {
      return false;
    }
    let pending: ref<EdgerunnersPendingWaveSpawn> = self.m_pendingAllFoodsCorpseRequests[idx];
    ArrayErase(self.m_pendingAllFoodsCorpseRequests, idx);
    if !requestResult.success {
      return true;
    }
    let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(self.GetGameInstance());
    let i: Int32 = 0;
    while i < ArraySize(requestResult.spawnedObjects) {
      let npc: ref<NPCPuppet> = requestResult.spawnedObjects[i] as NPCPuppet;
      if IsDefined(npc) {
        if IsDefined(pending) && pending.hasTargetTransform && IsDefined(tp) {
          tp.Teleport(npc, pending.targetPos, pending.targetRot);
        }
        ArrayPush(self.m_allFoodsCorpses, npc.GetEntityID());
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

  public static func TryHandleAllFoodsMaelstromSpawnFinished(self: ref<EdgerunnersEncounterSystem>, requestResult: SpawnRequestResult) -> Bool {
    let idx: Int32 = EdgerunnersEncounterStage1.FindPendingAllFoodsMaelstromIndex(self, requestResult.requestID);
    if idx < 0 {
      return false;
    }
    let pending: ref<EdgerunnersPendingWaveSpawn> = self.m_pendingAllFoodsMaelstromRequests[idx];
    ArrayErase(self.m_pendingAllFoodsMaelstromRequests, idx);
    if !requestResult.success {
      return true;
    }
    let gi: GameInstance = self.GetGameInstance();
    let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(gi);
    let ss: ref<StatsSystem> = GameInstance.GetStatsSystem(gi);
    let sps: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(gi);
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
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
        ArrayPush(self.m_allFoodsMaelstrom, rec);

        if IsDefined(rebecca) && !rebecca.IsDead() {
          EdgerunnersEncounterStage1.PairRebeccaAndMaelstromCombat(self, rebecca, npc, player);
        }
      }
      i += 1;
    }
    return true;
  }

  public static func PairRebeccaAndMaelstromCombat(self: ref<EdgerunnersEncounterSystem>, rebecca: ref<NPCPuppet>, maelstrom: ref<NPCPuppet>, player: ref<GameObject>) -> Void {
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
        if !self.m_allFoodsRebeccaHostile {
          rebAgent.SetAttitudeTowards(playerAgent, EAIAttitude.AIA_Neutral);
        }
        mAgent.SetAttitudeTowards(playerAgent, EAIAttitude.AIA_Neutral);
      }
    }
    if !self.m_rebeccaAllFoodsCombatPresetSet {
      let rebRmc: ref<ReactionManagerComponent> = rebecca.GetStimReactionComponent();
      if IsDefined(rebRmc) {
        rebRmc.EdgerunnersForceAggressivePreset();
      }
      SenseComponent.RequestMainPresetChange(rebecca, "Combat");
      self.m_rebeccaAllFoodsCombatPresetSet = true;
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

  public static func CountAliveAllFoodsMaelstrom(self: ref<EdgerunnersEncounterSystem>) -> Int32 {
    let alive: Int32 = 0;
    let i: Int32 = 0;
    while i < ArraySize(self.m_allFoodsMaelstrom) {
      let rec: ref<EdgerunnersWaveEnemy> = self.m_allFoodsMaelstrom[i];
      if IsDefined(rec) && IsDefined(rec.puppet) && !rec.puppet.IsDead() && !ScriptedPuppet.IsDefeated(rec.puppet) {
        alive += 1;
      }
      i += 1;
    }
    return alive;
  }

  public static func SpawnRebeccaAllFoodsScene(self: ref<EdgerunnersEncounterSystem>, castSys: ref<EdgerunnersCastSystem>) -> Void {
    let anchor: Vector4 = EdgerunnersConfig.AllFoodsAnchorPosition();

    self.m_rebeccaAllFoodsSpawned = true;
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

    let rebPos: Vector4 = EdgerunnersEncounterJournalAndDebug.MakeGroundPos(self, anchor.X - 2.0, anchor.Y - 1.5, anchor.Z);
    let fightFocus: Vector4 = EdgerunnersEncounterJournalAndDebug.MakeGroundPos(self, anchor.X + 4.0, anchor.Y + 2.0, anchor.Z);
    castSys.SpawnIsolatedNeutralCastMemberAt(EdgerunnersCastRole.Rebecca, rebPos, fightFocus);

    // 2 live Maelstrom fighters (160 HP / 0 armor) engaging strictly with Rebecca.
    EdgerunnersEncounterStage1.SpawnAllFoodsLiveMaelstromAt(self, 
      t"Character.maelstrom_grunt1_ranged1_copperhead_ma",
      t"Character.maelstrom_grunt1_ranged1_lexington_ma",
      anchor.X + 4.5,
      anchor.Y + 2.5,
      anchor.Z,
      rebPos
    );
    EdgerunnersEncounterStage1.SpawnAllFoodsLiveMaelstromAt(self, 
      t"Character.maelstrom_grunt1_ranged1_lexington_wa",
      t"Character.maelstrom_grunt1_ranged1_lexington_ma",
      anchor.X + 5.2,
      anchor.Y - 1.8,
      anchor.Z,
      rebPos
    );

    // 12 dead Maelstrom corpses scattered across the 16m x 16m All Foods loading apron (east approach lane kept clear).
    EdgerunnersEncounterStage1.SpawnAllFoodsCorpseAt(self, t"Character.maelstrom_grunt1_ranged1_lexington_ma", anchor.X - 4.2, anchor.Y + 3.0, anchor.Z, anchor);
    EdgerunnersEncounterStage1.SpawnAllFoodsCorpseAt(self, t"Character.maelstrom_grunt1_ranged1_lexington_wa", anchor.X + 1.5, anchor.Y + 4.2, anchor.Z, anchor);
    EdgerunnersEncounterStage1.SpawnAllFoodsCorpseAt(self, t"Character.maelstrom_grunt1_ranged1_copperhead_ma", anchor.X - 3.6, anchor.Y - 4.4, anchor.Z, anchor);
    EdgerunnersEncounterStage1.SpawnAllFoodsCorpseAt(self, t"Character.maelstrom_grunt1_ranged1_copperhead_wa", anchor.X + 2.2, anchor.Y - 4.6, anchor.Z, anchor);
    EdgerunnersEncounterStage1.SpawnAllFoodsCorpseAt(self, t"Character.maelstrom_grunt1_melee1_knife_ma", anchor.X + 6.0, anchor.Y + 0.4, anchor.Z, anchor);
    EdgerunnersEncounterStage1.SpawnAllFoodsCorpseAt(self, t"Character.maelstrom_grunt1_melee1_wrench_ma", anchor.X - 0.5, anchor.Y + 1.8, anchor.Z, anchor);
    EdgerunnersEncounterStage1.SpawnAllFoodsCorpseAt(self, t"Character.maelstrom_grunt1_melee1_wrench_wa", anchor.X - 6.2, anchor.Y + 0.6, anchor.Z, anchor);
    EdgerunnersEncounterStage1.SpawnAllFoodsCorpseAt(self, t"Character.maelstrom_grunt1_ranged1_copperhead_wa", anchor.X - 1.6, anchor.Y + 6.2, anchor.Z, anchor);
    EdgerunnersEncounterStage1.SpawnAllFoodsCorpseAt(self, t"Character.maelstrom_grunt1_ranged1_lexington_ma", anchor.X + 4.8, anchor.Y + 5.8, anchor.Z, anchor);
    EdgerunnersEncounterStage1.SpawnAllFoodsCorpseAt(self, t"Character.maelstrom_grunt1_melee1_knife_ma", anchor.X - 6.0, anchor.Y - 3.2, anchor.Z, anchor);
    EdgerunnersEncounterStage1.SpawnAllFoodsCorpseAt(self, t"Character.maelstrom_grunt1_ranged1_lexington_wa", anchor.X - 0.8, anchor.Y - 6.4, anchor.Z, anchor);
    EdgerunnersEncounterStage1.SpawnAllFoodsCorpseAt(self, t"Character.maelstrom_grunt1_ranged1_copperhead_ma", anchor.X + 4.6, anchor.Y - 6.2, anchor.Z, anchor);

    EdgerunnersEncounterMotelAndEndgame.DebugLog(self, "Spawned All Foods Rebecca fake Cyberpsycho scene (Rebecca, 2 live Maelstrom, 12 corpses).");
  }

  public static func TriggerRebeccaAllFoodsConfrontation(self: ref<EdgerunnersEncounterSystem>, rebecca: ref<NPCPuppet>, vPos: Vector4, stateSys: ref<EdgerunnersStateSystem>, fb: ref<EdgerunnersFeedbackSystem>, opt keepFacingCombat: Bool) -> Void {
    let gi: GameInstance = self.GetGameInstance();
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
    self.m_allFoodsRebeccaAlertElapsed = 0.0;

    stateSys.RecordRebeccaPsychoFailed();
    EdgerunnersEncounterStage1.UnregisterRebeccaAllFoodsMappin(self);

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
    self.RefreshWorldProgressionWatches();
    FTLog("[Edgerunners2076] TriggerRebeccaAllFoodsConfrontation: fake sighting failed + Regina reply SMS armed + world watches refreshed.");
  }

  public static func IsRebeccaAllFoodsActive(self: ref<EdgerunnersEncounterSystem>) -> Bool {
    return self.m_rebeccaAllFoodsSpawned && !self.m_constructionSiteSpawned;
  }

  public static func EscalateAllFoodsRebeccaHostile(self: ref<EdgerunnersEncounterSystem>, rebecca: ref<NPCPuppet>, player: ref<GameObject>, vPos: Vector4) -> Void {
    if self.m_allFoodsRebeccaHostile || !IsDefined(rebecca) || rebecca.IsDead() || !IsDefined(player) {
      return;
    }
    self.m_allFoodsRebeccaHostile = true;
    self.m_rebeccaAllFoodsWalkingAway = false;
    self.m_rebeccaAllFoodsHangAroundElapsed = 0.0;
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
    self.m_allFoodsRebeccaRefreshTicks = 0;
    NPCPuppet.ChangeHighLevelState(rebecca, gamedataNPCHighLevelState.Combat);
    AIActionHelper.TryStartCombatWithTarget(rebecca, player);
    FTLog("[Edgerunners2076] EscalateAllFoodsRebeccaHostile: V stayed within 10m for 10s or attacked -> Rebecca turned hostile (leashed, non-persistent).");
  }

  public static func DeescalateAllFoodsRebecca(self: ref<EdgerunnersEncounterSystem>, rebecca: ref<NPCPuppet>, player: ref<GameObject>, aliveMaelstrom: Int32) -> Void {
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
    self.m_allFoodsRebeccaHostile = false;
    self.m_rebeccaAllFoodsWalkingAway = false;
    self.m_rebeccaAllFoodsHangAroundElapsed = 0.0;
    self.m_rebeccaAllFoodsMissingTicks = 0;
    self.m_allFoodsRebeccaHitByPlayer = false;
    self.m_allFoodsRebeccaAlertElapsed = 0.0;
    self.m_allFoodsRebeccaRefreshTicks = 0;
    FTLog("[Edgerunners2076] DeescalateAllFoodsRebecca: V left leash range -> Rebecca de-aggroed and will not chase.");
  }

  public static func OnAllFoodsRebeccaDamagedByPlayer(self: ref<EdgerunnersEncounterSystem>, npc: ref<NPCPuppet>) -> Void {
    if !EdgerunnersEncounterStage1.IsRebeccaAllFoodsActive(self) || !IsDefined(npc) {
      return;
    }
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(self.GetGameInstance());
    if !IsDefined(castSys) {
      return;
    }
    let liveReb: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Rebecca);
    if IsDefined(liveReb) && liveReb.GetEntityID() == npc.GetEntityID() {
      self.m_allFoodsRebeccaHitByPlayer = true;
    }
  }

  public static func OnAllFoodsRebeccaKilled(self: ref<EdgerunnersEncounterSystem>, npc: ref<NPCPuppet>, killedByPlayer: Bool) -> Void {
    if !EdgerunnersEncounterStage1.IsRebeccaAllFoodsActive(self) {
      return;
    }
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if !IsDefined(qs) || !IsDefined(stateSys) {
      return;
    }
    if self.m_allFoodsRebeccaKillHandled
      || qs.GetFact(EdgerunnersFacts.ReginaLucyWarnStarted()) == 1
      || qs.GetFact(EdgerunnersFacts.ReginaLucyWarnSent()) == 1 {
      return;
    }
    self.m_allFoodsRebeccaKillHandled = true;

    let wasPsychoDone: Bool = qs.GetFact(EdgerunnersFacts.RebeccaPsychoDone()) == 1;
    stateSys.RecordRebeccaDeath();
    EdgerunnersEncounterStage1.UnregisterRebeccaAllFoodsMappin(self);

    if !wasPsychoDone {
      // Explicitly deactivate the false-alarm reply BEFORE latching RebeccaPsychoDone = 1.
      let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
      if IsDefined(jm) {
        EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/regina_jones/edgerunners_rebecca_allfoods/ch_regina_allfoods_reply/reply_regina_rebecca_not_psycho", "gameJournalPhoneChoiceEntry");
        EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/regina_jones/edgerunners_rebecca_allfoods/ch_regina_allfoods_reply", "gameJournalPhoneChoiceGroup");
      }
      if qs.GetFact(EdgerunnersFacts.RebeccaPsychoFailed()) == 0 {
        stateSys.RecordRebeccaPsychoFailed();
      }
      stateSys.RecordRebeccaPsychoDone();
    }

    let playerCaused: Bool = killedByPlayer
      || self.m_allFoodsRebeccaHitByPlayer
      || self.m_rebeccaAllFoodsWalkingAway
      || EdgerunnersEncounterStage1.CountAliveAllFoodsMaelstrom(self) == 0;
    if playerCaused {
      if !wasPsychoDone {
        let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
        let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(gi);
        if IsDefined(player) && IsDefined(ts) {
          ts.GiveItem(player, MarketSystem.Money(), 2000);
        }
        EdgerunnersEncounterMotelAndEndgame.SendNativePhoneSms(self, 
          "contacts/regina_jones",
          "contacts/regina_jones/edgerunners_rebecca_allfoods",
          "contacts/regina_jones/edgerunners_rebecca_allfoods/msg_regina_allfoods_killed"
        );
      }
      if qs.GetFact(EdgerunnersFacts.LucyDead()) == 0 {
        stateSys.StartReginaLucyWarningCountdown();
        FTLog(s"[Edgerunners2076] OnAllFoodsRebeccaKilled: player killed Rebecca (wasPsychoDone=\(wasPsychoDone), walkingAway=\(self.m_rebeccaAllFoodsWalkingAway)) -> armed 60s Regina angry-Lucy warning.");
      } else {
        FTLog(s"[Edgerunners2076] OnAllFoodsRebeccaKilled: player killed Rebecca (wasPsychoDone=\(wasPsychoDone), Lucy already dead -> NO warning / NO car chase).");
      }
    }

    self.RefreshWorldProgressionWatches();
    EdgerunnersEncounterJournalAndDebug.EnsureMonitorRunning(self);
  }

  public static func TriggerReginaLucyWarningSmsNow(self: ref<EdgerunnersEncounterSystem>) -> Bool {
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if !IsDefined(qs) || !IsDefined(stateSys)
      || qs.GetFact(EdgerunnersFacts.ReginaLucyWarnSent()) == 1
      || qs.GetFact(EdgerunnersFacts.LucyDead()) == 1 {
      return true;
    }
    if EdgerunnersEncounterMotelAndEndgame.SendNativePhoneSms(self, 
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
      self.RefreshWorldProgressionWatches();
      FTLog("[Edgerunners2076] TriggerReginaLucyWarningSmsNow: delivered Regina 60s Lucy warning SMS & armed Revenge Ambush grace cooldown.");
      return true;
    }
    return false;
  }

  public static func OnReginaRebeccaSmsReplySelected(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if !IsDefined(qs) || !IsDefined(stateSys) {
      return;
    }
    if qs.GetFact(EdgerunnersFacts.RebeccaPsychoDone()) == 1 {
      return;
    }
    stateSys.RecordRebeccaPsychoDone();
    EdgerunnersEncounterMotelAndEndgame.SendNativePhoneSms(self, 
      "contacts/regina_jones",
      "contacts/regina_jones/edgerunners_rebecca_allfoods",
      "contacts/regina_jones/edgerunners_rebecca_allfoods/msg_regina_allfoods_closed"
    );
    self.RefreshWorldProgressionWatches();
    FTLog("[Edgerunners2076] OnReginaRebeccaSmsReplySelected: Regina Rebecca false-alarm reply selected -> RebeccaPsychoDone=1.");
  }

  public static func TickRebeccaAllFoodsEncounter(self: ref<EdgerunnersEncounterSystem>, vPos: Vector4, player: ref<GameObject>, qs: ref<QuestsSystem>, stateSys: ref<EdgerunnersStateSystem>, castSys: ref<EdgerunnersCastSystem>, fb: ref<EdgerunnersFeedbackSystem>) -> Bool {
    let eligible: Bool = EdgerunnersEncounterStage1.IsRebeccaAllFoodsEligible(self);
    let anchor: Vector4 = EdgerunnersConfig.AllFoodsAnchorPosition();
    let dist2D: Float = Vector4.Distance2D(vPos, anchor);

    if !eligible {
      self.m_rebeccaStreamSettleTicks = 0;
      if self.m_hasRebeccaAllFoodsMappin {
        EdgerunnersEncounterStage1.UnregisterRebeccaAllFoodsMappin(self);
      }
      if self.m_rebeccaAllFoodsSpawned {
        if qs.GetFact(EdgerunnersFacts.RebeccaPsychoFailed()) == 1 || qs.GetFact(EdgerunnersFacts.RebeccaDead()) == 1 {
          let rebPost: ref<NPCPuppet> = IsDefined(castSys) ? castSys.GetLivePuppetForRole(EdgerunnersCastRole.Rebecca) : null;
          let aliveMaelPost: Int32 = EdgerunnersEncounterStage1.CountAliveAllFoodsMaelstrom(self);
          if self.m_allFoodsRebeccaHitByPlayer && !self.m_allFoodsRebeccaHostile
            && IsDefined(rebPost) && rebPost.IsAttached() && !rebPost.IsDead() && !ScriptedPuppet.IsDefeated(rebPost) {
            EdgerunnersEncounterStage1.EscalateAllFoodsRebeccaHostile(self, rebPost, player, vPos);
          }
          if self.m_allFoodsRebeccaHostile || aliveMaelPost > 0 {
            self.m_rebeccaAllFoodsHangAroundElapsed = 0.0;
          } else if !self.m_rebeccaAllFoodsWalkingAway
            && IsDefined(rebPost) && rebPost.IsAttached() && !rebPost.IsDead() && !ScriptedPuppet.IsDefeated(rebPost) {
            self.m_rebeccaAllFoodsHangAroundElapsed += 0.5;
            if self.m_rebeccaAllFoodsHangAroundElapsed >= EdgerunnersConfig.FakePsychoHangAroundSeconds() {
              self.m_rebeccaAllFoodsWalkingAway = EdgerunnersEncounterStage1.DispatchFakePsychoWalkToSunsetMotel(self, rebPost);
              if self.m_rebeccaAllFoodsWalkingAway && !self.m_rebeccaWalkAwayVoPlayed && IsDefined(fb) {
                self.m_rebeccaWalkAwayVoPlayed = true;
                fb.PlayWave2VoiceLine("Rebecca", n"Edgerunners2076_VO_rebecca_004", "Yeah, that's what I thought! Don't follow me, psycho-hunter!", "er2076_039", 5.2);
              }
            }
          }
          if self.m_rebeccaAllFoodsWalkingAway && IsDefined(rebPost) && !rebPost.IsDead() {
            if Vector4.Distance2D(vPos, rebPost.GetWorldPosition()) > EdgerunnersConfig.FakePsychoWalkAwayDespawnRadius() {
              EdgerunnersEncounterStage1.DespawnRebeccaAllFoodsActors(self);
              return false;
            }
            return true;
          }
          if dist2D > EdgerunnersConfig.AllFoodsDespawnRadius() {
            self.m_rebeccaAllFoodsRespawnAttempts = 0;
            EdgerunnersEncounterStage1.DespawnRebeccaAllFoodsActors(self);
            return false;
          }
          return true;
        }
        EdgerunnersEncounterStage1.CleanupRebeccaAllFoodsEncounter(self);
      }
      return false;
    }

    let failed: Bool = qs.GetFact(EdgerunnersFacts.RebeccaPsychoFailed()) == 1;
    if !failed {
      if !self.m_hasRebeccaAllFoodsMappin {
        EdgerunnersEncounterStage1.RegisterRebeccaAllFoodsMappin(self);
      }
      if qs.GetFact(EdgerunnersFacts.RebeccaPsychoBriefSent()) == 0 && self.m_reginaOpeningSmsCooldownTicks <= 0 {
        if EdgerunnersEncounterMotelAndEndgame.SendNativePhoneSms(self, 
          "contacts/regina_jones",
          "contacts/regina_jones/edgerunners_rebecca_allfoods",
          "contacts/regina_jones/edgerunners_rebecca_allfoods/msg_regina_allfoods_pin"
        ) {
          stateSys.RecordRebeccaPsychoBriefSent();
          self.m_reginaOpeningSmsCooldownTicks = 2;
          FTLog("[Edgerunners2076] TickRebeccaAllFoodsEncounter: sent Regina Rebecca briefing SMS (msg_regina_allfoods_pin); set shared SMS stagger cooldown=2.");
        }
      }
      if !self.m_rebeccaAllFoodsSpawned {
        self.m_rebeccaStreamSettleTicks = self.AdvanceOutdoorStreamSettleTicks(
          player,
          castSys,
          anchor,
          dist2D <= EdgerunnersConfig.AllFoodsSpawnRadius(),
          self.m_rebeccaStreamSettleTicks
        );
        if self.m_rebeccaStreamSettleTicks >= 2 && IsDefined(castSys) {
          self.m_rebeccaStreamSettleTicks = 0;
          EdgerunnersEncounterStage1.SpawnRebeccaAllFoodsScene(self, castSys);
        }
        return true;
      }
    } else if self.m_hasRebeccaAllFoodsMappin {
      EdgerunnersEncounterStage1.UnregisterRebeccaAllFoodsMappin(self);
    }

    if !self.m_rebeccaAllFoodsSpawned {
      return true;
    }

    let rebecca: ref<NPCPuppet> = IsDefined(castSys) ? castSys.GetLivePuppetForRole(EdgerunnersCastRole.Rebecca) : null;
    let aliveMaelstrom: Int32 = EdgerunnersEncounterStage1.CountAliveAllFoodsMaelstrom(self);

    if self.m_rebeccaAllFoodsWalkingAway && IsDefined(rebecca) && !rebecca.IsDead() {
      if Vector4.Distance2D(vPos, rebecca.GetWorldPosition()) > EdgerunnersConfig.FakePsychoWalkAwayDespawnRadius() {
        EdgerunnersEncounterStage1.DespawnRebeccaAllFoodsActors(self);
        return true;
      }
    } else if dist2D > EdgerunnersConfig.AllFoodsDespawnRadius() {
      self.m_rebeccaAllFoodsRespawnAttempts = 0;
      EdgerunnersEncounterStage1.DespawnRebeccaAllFoodsActors(self);
      return true;
    }

    if IsDefined(rebecca) {
      self.m_rebeccaAllFoodsMissingTicks = 0;
    } else if !failed && qs.GetFact(EdgerunnersFacts.RebeccaDead()) == 0
      && dist2D <= EdgerunnersConfig.AllFoodsSpawnRadius()
      && IsDefined(castSys) && !castSys.HasPendingSpawnForRole(EdgerunnersCastRole.Rebecca) {
      self.m_rebeccaAllFoodsMissingTicks += 1;
      if self.m_rebeccaAllFoodsMissingTicks >= 6 && self.m_rebeccaAllFoodsRespawnAttempts < 3 {
        self.m_rebeccaAllFoodsRespawnAttempts += 1;
        FTLog(s"[Edgerunners2076] Self-healing missing Rebecca puppet (attempt \(self.m_rebeccaAllFoodsRespawnAttempts)/3, dist2D=\(dist2D)m).");
        EdgerunnersEncounterStage1.DespawnRebeccaAllFoodsActors(self);
        return true;
      }
    }

    if aliveMaelstrom > 0 && IsDefined(rebecca) && !rebecca.IsDead() {
      self.m_allFoodsCombatRefreshTicks += 1;
      if self.m_allFoodsCombatRefreshTicks >= 2 {
        self.m_allFoodsCombatRefreshTicks = 0;
        let i: Int32 = 0;
        while i < ArraySize(self.m_allFoodsMaelstrom) {
          let rec: ref<EdgerunnersWaveEnemy> = self.m_allFoodsMaelstrom[i];
          if IsDefined(rec) && IsDefined(rec.puppet) && !rec.puppet.IsDead() && !ScriptedPuppet.IsDefeated(rec.puppet) {
            EdgerunnersEncounterStage1.PairRebeccaAndMaelstromCombat(self, rebecca, rec.puppet, player);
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
      if !self.m_allFoodsRebeccaHostile {
        if self.m_allFoodsRebeccaHitByPlayer && withinLeash {
          EdgerunnersEncounterStage1.EscalateAllFoodsRebeccaHostile(self, rebecca, player, vPos);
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
        EdgerunnersEncounterStage1.TriggerRebeccaAllFoodsConfrontation(self, rebecca, vPos, stateSys, fb, aliveMaelstrom > 0);
        failed = true;
      }

      if self.m_allFoodsRebeccaHostile || aliveMaelstrom > 0 {
        self.m_rebeccaAllFoodsHangAroundElapsed = 0.0;
      } else if failed && !self.m_rebeccaAllFoodsWalkingAway
        && rebecca.IsAttached() && !ScriptedPuppet.IsDefeated(rebecca) {
        self.m_rebeccaAllFoodsHangAroundElapsed += 0.5;
        if self.m_rebeccaAllFoodsHangAroundElapsed >= EdgerunnersConfig.FakePsychoHangAroundSeconds() {
          self.m_rebeccaAllFoodsWalkingAway = EdgerunnersEncounterStage1.DispatchFakePsychoWalkToSunsetMotel(self, rebecca);
          if self.m_rebeccaAllFoodsWalkingAway && !self.m_rebeccaWalkAwayVoPlayed && IsDefined(fb) {
            self.m_rebeccaWalkAwayVoPlayed = true;
            fb.PlayWave2VoiceLine("Rebecca", n"Edgerunners2076_VO_rebecca_004", "Yeah, that's what I thought! Don't follow me, psycho-hunter!", "er2076_039", 5.2);
          }
        }
      }

      if failed && !self.m_allFoodsRebeccaHostile {
        if distToReb <= EdgerunnersConfig.AllFoodsAggroRadius() {
          if aliveMaelstrom == 0 && !self.m_rebeccaAllFoodsWalkingAway {
            NPCPuppet.ChangeHighLevelState(rebecca, gamedataNPCHighLevelState.Alerted);
          }
          self.m_allFoodsRebeccaAlertElapsed += 0.5;
          if self.m_allFoodsRebeccaAlertElapsed >= EdgerunnersConfig.AllFoodsWarningDurationSec() {
            EdgerunnersEncounterStage1.EscalateAllFoodsRebeccaHostile(self, rebecca, player, vPos);
          }
        } else {
          self.m_allFoodsRebeccaAlertElapsed = 0.0;
        }
      } else if self.m_allFoodsRebeccaHostile {
        if !withinLeash {
          EdgerunnersEncounterStage1.DeescalateAllFoodsRebecca(self, rebecca, player, aliveMaelstrom);
        } else {
          self.m_allFoodsRebeccaRefreshTicks += 1;
          if self.m_allFoodsRebeccaRefreshTicks >= 4 {
            self.m_allFoodsRebeccaRefreshTicks = 0;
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

  public static func CanActiveRevengeAmbushContinue(self: ref<EdgerunnersEncounterSystem>) -> Bool {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(self.GetGameInstance());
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
    if self.m_revengeState == 0 && qs.GetFact(EdgerunnersFacts.LucyDead()) == 1 {
      return false;
    }
    if qs.GetFact(EdgerunnersFacts.DavidDead()) == 1
      && qs.GetFact(EdgerunnersFacts.LucyDead()) == 1 {
      return false;
    }
    if self.m_spikedBdKnockoutActive
      || self.m_badlandsWave != 0
      || self.m_corpoPlazaActive
      || self.m_constructionSiteSpawned
      || self.m_lucyApartmentSpawned {
      return false;
    }
    return true;
  }

  public static func IsRevengeAmbushEligible(self: ref<EdgerunnersEncounterSystem>) -> Bool {
    if !EdgerunnersEncounterStage1.CanActiveRevengeAmbushContinue(self) {
      return false;
    }
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(self.GetGameInstance());
    if !IsDefined(qs) {
      return false;
    }
    return qs.GetFact(EdgerunnersFacts.RevengeAmbushAttempts()) < EdgerunnersConfig.RevengeAmbushMaxAttempts();
  }

  public static func IsRevengeAmbushActiveOrDisengaging(self: ref<EdgerunnersEncounterSystem>) -> Bool {
    return self.m_revengeState != 0;
  }

  public static func IsRevengeAmbushAftermathOnly(self: ref<EdgerunnersEncounterSystem>) -> Bool {
    return self.m_revengeState == 5;
  }

  public static func ShouldSuppressRevengeVehicleEarlyInit(self: ref<EdgerunnersEncounterSystem>, vehicleObject: ref<WheeledObject>) -> Bool {
    if !IsDefined(vehicleObject) {
      return false;
    }
    if self.m_revengeState == 1
      && self.m_revengeVehicleRequestID != 0u
      && vehicleObject.GetRecordID() == EdgerunnersConfig.RevengeAmbushVehicleRecordID() {
      return true;
    }
    if EntityID.IsDefined(self.m_revengeVehicleID)
      && Equals(vehicleObject.GetEntityID(), self.m_revengeVehicleID) {
      return true;
    }
    return false;
  }

  public static func StartRevengeAmbushTest(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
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
    EdgerunnersEncounterStage1.CleanupConstructionSiteEncounter(self);
    EdgerunnersEncounterStage1.CleanupRevengeAmbushEncounter(self);
    self.m_revengeRetryBackoffUntil = 0.0;
    self.m_revengeConsecutiveFailures = 0;
    EdgerunnersEncounterJournalAndDebug.EnsureMonitorRunning(self);

    if EdgerunnersEncounterStage1.TryLaunchRevengeAmbush(self, player, qs, stateSys, castSys, true) {
      if IsDefined(fb) {
        fb.ShowOnscreenMessage("REVENGE AMBUSH: QUADRA TYPE-66 INBOUND (LUCY & DAVID)", 3.5);
      }
    } else if IsDefined(fb) {
      fb.ShowOnscreenMessage("REVENGE AMBUSH: MOVE TO AN OUTDOOR ROAD TO SPAWN", 3.5);
    }
  }

  public static func RegisterRevengeNcpdMappin(self: ref<EdgerunnersEncounterSystem>, targetObj: ref<GameObject>) -> Void {
    EdgerunnersEncounterStage1.UnregisterRevengeNcpdMappin(self);
    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(self.GetGameInstance());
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
    self.m_revengeNcpdMappinID = ms.RegisterMappinWithObject(data, targetObj, n"vehMappin", offset);
    self.m_hasRevengeNcpdMappin = true;
  }

  public static func UnregisterRevengeNcpdMappin(self: ref<EdgerunnersEncounterSystem>) -> Void {
    if self.m_hasRevengeNcpdMappin {
      let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(self.GetGameInstance());
      if IsDefined(ms) {
        ms.UnregisterMappin(self.m_revengeNcpdMappinID);
      }
      self.m_hasRevengeNcpdMappin = false;
    }
  }

  public static func UpdateRevengeNcpdMappinPosition(self: ref<EdgerunnersEncounterSystem>, vPos: Vector4) -> Void {
    if !self.m_hasRevengeNcpdMappin {
      return;
    }
    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(self.GetGameInstance());
    if !IsDefined(ms) {
      return;
    }
    let trackPos: Vector4;
    let hasPos: Bool = false;
    if self.m_revengeState == 2 && IsDefined(self.m_revengeVehicle) && !self.m_revengeVehicle.IsDestroyed() {
      trackPos = self.m_revengeVehicle.GetWorldPosition();
      trackPos.Z += 1.6;
      hasPos = true;
    } else {
      let lucyLive: Bool = IsDefined(self.m_revengeLucy) && !self.m_revengeLucy.IsDead();
      let davidLive: Bool = IsDefined(self.m_revengeDavid) && !self.m_revengeDavid.IsDead();
      if lucyLive && davidLive {
        let dL: Float = Vector4.Distance(vPos, self.m_revengeLucy.GetWorldPosition());
        let dD: Float = Vector4.Distance(vPos, self.m_revengeDavid.GetWorldPosition());
        trackPos = dL <= dD ? self.m_revengeLucy.GetWorldPosition() : self.m_revengeDavid.GetWorldPosition();
        trackPos.Z += 1.6;
        hasPos = true;
      } else if davidLive {
        trackPos = self.m_revengeDavid.GetWorldPosition();
        trackPos.Z += 1.6;
        hasPos = true;
      } else if lucyLive {
        trackPos = self.m_revengeLucy.GetWorldPosition();
        trackPos.Z += 1.6;
        hasPos = true;
      }
    }
    if hasPos {
      ms.SetMappinPosition(self.m_revengeNcpdMappinID, trackPos);
    }
  }

  public static func LogRevengeGateBlocked(self: ref<EdgerunnersEncounterSystem>, gateName: String, now: Float, isManualTest: Bool) -> Void {
    if isManualTest || (now - self.m_revengeLastGateLogTime >= 5.0) {
      self.m_revengeLastGateLogTime = now;
      FTLog(s"[Edgerunners2076] RevengeAmbush: launch gated by \(gateName).");
    }
  }

  public static func ArmRevengePreventionSpawnIfNeeded(self: ref<EdgerunnersEncounterSystem>, pss: ref<PreventionSpawnSystem>, now: Float) -> Bool {
    if !IsDefined(pss) {
      return false;
    }
    let gi: GameInstance = self.GetGameInstance();
    let ps: ref<PreventionSystem> = GameInstance.GetScriptableSystemsContainer(gi).Get(n"PreventionSystem") as PreventionSystem;
    let isZeroHeat: Bool = !IsDefined(ps) || Equals(ps.GetHeatStage(), EPreventionHeatStage.Heat_0);
    if !isZeroHeat {
      return false;
    }
    if self.m_revengePssArmedByMod && pss.IsAnyStrategyAvailable() {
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

    let newlyArmed: Bool = !self.m_revengePssArmedByMod;
    pss.TogglePreventionActive(true);
    pss.SetStrategyPreCheckRequests(preCheckRequests);
    let vs: ref<VehicleSystem> = GameInstance.GetVehicleSystem(gi);
    if IsDefined(vs) {
      vs.SetChaseManagerLimit(4);
    }
    self.m_revengePssArmedByMod = true;
    if newlyArmed {
      self.m_revengePssArmTime = now;
    }
    FTLog(s"[Edgerunners2076] RevengeAmbush: armed PreventionSpawnSystem at Heat_0 (newlyArmed=\(newlyArmed), anyStratNow=\(pss.IsAnyStrategyAvailable())).");
    return newlyArmed;
  }

  public static func DisarmRevengePreventionSpawnIfOwned(self: ref<EdgerunnersEncounterSystem>) -> Void {
    if !self.m_revengePssArmedByMod {
      return;
    }
    self.m_revengePssArmedByMod = false;
    self.m_revengePssArmTime = 0.0;

    let gi: GameInstance = self.GetGameInstance();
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

  public static func CanAttemptRevengeAmbushOutdoors(self: ref<EdgerunnersEncounterSystem>, player: ref<GameObject>, vPos: Vector4, now: Float, isManualTest: Bool) -> Bool {
    let gi: GameInstance = self.GetGameInstance();
    let playerPuppet: ref<PlayerPuppet> = player as PlayerPuppet;
    if !IsDefined(playerPuppet) || playerPuppet.IsDead() {
      EdgerunnersEncounterStage1.LogRevengeGateBlocked(self, "PlayerDeadOrMissing", now, isManualTest);
      return false;
    }
    if EdgerunnersEncounterJournalAndDebug.IsPlayerInAfterlife(self) {
      EdgerunnersEncounterStage1.LogRevengeGateBlocked(self, "InAfterlife", now, isManualTest);
      return false;
    }
    if PlayerPuppet.GetSceneTier(playerPuppet) > EnumInt(GameplayTier.Tier1_FullGameplay) {
      EdgerunnersEncounterStage1.LogRevengeGateBlocked(self, "SceneTierAboveTier1", now, isManualTest);
      return false;
    }
    if StatusEffectSystem.ObjectHasStatusEffectWithTag(player, n"NoCombat") {
      EdgerunnersEncounterStage1.LogRevengeGateBlocked(self, "NoCombatStatus", now, isManualTest);
      return false;
    }
    let psmBB: ref<IBlackboard> = GameInstance.GetBlackboardSystem(gi).GetLocalInstanced(player.GetEntityID(), GetAllBlackboardDefs().PlayerStateMachine);
    if IsDefined(psmBB) && psmBB.GetInt(GetAllBlackboardDefs().PlayerStateMachine.Zones) == EnumInt(gamePSMZones.Safe) {
      EdgerunnersEncounterStage1.LogRevengeGateBlocked(self, "SafeZone", now, isManualTest);
      return false;
    }

    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    if !IsDefined(pss) {
      EdgerunnersEncounterStage1.LogRevengeGateBlocked(self, "NoPreventionSpawnSystem", now, isManualTest);
      return false;
    }
    if pss.IsPointInPreventionFreeArea(vPos) {
      EdgerunnersEncounterStage1.LogRevengeGateBlocked(self, "PreventionFreeArea", now, isManualTest);
      return false;
    }
    return true;
  }

  public static func CheckRevengeAmbushRoadInfo(self: ref<EdgerunnersEncounterSystem>, pss: ref<PreventionSpawnSystem>, vPos: Vector4, now: Float, isManualTest: Bool, suppressLog: Bool, out outRoadLen: Float, out outRoadDZ: Float) -> Bool {
    outRoadLen = -1.0;
    outRoadDZ = -1.0;
    let roadInfo: NearestRoadFromPlayerInfo;
    pss.GetNearestRoadFromPlayerInfo(roadInfo);
    if Vector4.IsXYZZero(roadInfo.point) {
      if !suppressLog {
        EdgerunnersEncounterStage1.LogRevengeGateBlocked(self, "NoNearestRoadPoint", now, isManualTest);
      }
      return false;
    }
    outRoadLen = roadInfo.pathLength;
    outRoadDZ = AbsF(vPos.Z - roadInfo.point.Z);
    if roadInfo.pathLength < 0.0 || roadInfo.pathLength > 80.0 {
      if !suppressLog {
        EdgerunnersEncounterStage1.LogRevengeGateBlocked(self, s"RoadTooFar(pathLength=\(roadInfo.pathLength))", now, isManualTest);
      }
      return false;
    }
    if outRoadDZ > 20.0 {
      if !suppressLog {
        EdgerunnersEncounterStage1.LogRevengeGateBlocked(self, s"RoadDeltaZTooHigh(dZ=\(outRoadDZ))", now, isManualTest);
      }
      return false;
    }
    return true;
  }

  public static func TryLaunchRevengeAmbush(self: ref<EdgerunnersEncounterSystem>, player: ref<GameObject>, qs: ref<QuestsSystem>, stateSys: ref<EdgerunnersStateSystem>, castSys: ref<EdgerunnersCastSystem>, isManualTest: Bool) -> Bool {
    if self.m_revengeState != 0 {
      return false;
    }
    let gi: GameInstance = self.GetGameInstance();
    let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    let vPos: Vector4 = player.GetWorldPosition();
    if !EdgerunnersEncounterStage1.CanAttemptRevengeAmbushOutdoors(self, player, vPos, now, isManualTest) {
      EdgerunnersEncounterStage1.DisarmRevengePreventionSpawnIfOwned(self);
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
      EdgerunnersEncounterStage1.DisarmRevengePreventionSpawnIfOwned(self);
      return false;
    }

    // Arm PreventionSpawnSystem at 0 stars BEFORE querying GetNearestRoadFromPlayerInfo / strategies.
    let justArmed: Bool = EdgerunnersEncounterStage1.ArmRevengePreventionSpawnIfNeeded(self, pss, now);
    let inWarmup: Bool = justArmed || (self.m_revengePssArmedByMod && (now - self.m_revengePssArmTime < 1.0));

    let roadLen: Float = 0.0;
    let roadDZ: Float = 0.0;
    let roadOk: Bool = EdgerunnersEncounterStage1.CheckRevengeAmbushRoadInfo(self, pss, vPos, now, isManualTest, inWarmup && !isManualTest, roadLen, roadDZ);
    if !roadOk {
      if !inWarmup {
        EdgerunnersEncounterStage1.DisarmRevengePreventionSpawnIfOwned(self);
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

    if self.m_revengeConsecutiveFailures >= 1 {
      let rot: Int32 = self.m_revengeConsecutiveFailures % 4;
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
      EdgerunnersEncounterStage1.DisarmRevengePreventionSpawnIfOwned(self);
      self.m_revengeConsecutiveFailures += 1;
      let backoffSec: Float = EdgerunnersConfig.RevengeAmbushRetryBackoffSec();
      self.m_revengeRetryBackoffUntil = now + backoffSec;
      FTLog(s"[Edgerunners2076] RevengeAmbush: RequestChaseVehicle returned 0 (strategy=\(chosenStratName), anyStrat=\(anyStratAvail), failCount=\(self.m_revengeConsecutiveFailures), pathLen=\(roadLen), dZ=\(roadDZ)); backing off \(backoffSec)s.");
      return false;
    }

    self.m_revengeVehicleRequestID = reqID;
    self.m_revengeSpawnRequestTime = now;
    self.m_revengeState = 1; // Spawning
    FTLog(s"[Edgerunners2076] RevengeAmbush: RequestChaseVehicle issued (reqID=\(reqID), strategy=\(chosenStratName), anyStrat=\(anyStratAvail), passengers=\(ArraySize(passengers)), pathLen=\(roadLen), dZ=\(roadDZ)).");
    return true;
  }

  public static func TryHandleRevengeVehicleSpawnFinished(self: ref<EdgerunnersEncounterSystem>, requestResult: SpawnRequestResult) -> Bool {
    if self.m_revengeVehicleRequestID == 0u || requestResult.requestID != self.m_revengeVehicleRequestID {
      return false;
    }
    self.m_revengeVehicleRequestID = 0u;

    let gi: GameInstance = self.GetGameInstance();
    let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    if !requestResult.success || ArraySize(requestResult.spawnedObjects) == 0 {
      self.m_revengeState = 0;
      EdgerunnersEncounterStage1.DisarmRevengePreventionSpawnIfOwned(self);
      self.m_revengeConsecutiveFailures += 1;
      let backoffSec: Float = EdgerunnersConfig.RevengeAmbushRetryBackoffSec();
      self.m_revengeRetryBackoffUntil = now + backoffSec;
      FTLog(s"[Edgerunners2076] RevengeAmbush: spawn request \(requestResult.requestID) failed (success=\(requestResult.success), objs=\(ArraySize(requestResult.spawnedObjects)), failCount=\(self.m_revengeConsecutiveFailures)); retrying in \(backoffSec)s.");
      return true;
    }

    let pssCleanup: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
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
      EdgerunnersEncounterStage1.CleanupRevengeAmbushEncounter(self);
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
      self.m_revengeConsecutiveFailures += 1;
      let backoffSec: Float = EdgerunnersConfig.RevengeAmbushRetryBackoffSec();
      EdgerunnersEncounterStage1.CleanupRevengeAmbushEncounter(self);
      self.m_revengeRetryBackoffUntil = now + backoffSec;
      FTLog(s"[Edgerunners2076] RevengeAmbush: spawn request \(requestResult.requestID) missing vehicle or NPCs (hasVeh=\(IsDefined(spawnedVeh)), npcs=\(ArraySize(spawnedNpcs)), failCount=\(self.m_revengeConsecutiveFailures)); retrying in \(backoffSec)s.");
      return true;
    }

    self.m_revengeVehicle = spawnedVeh;
    self.m_revengeVehicleID = spawnedVeh.GetEntityID();
    self.m_revengeLucy = null;
    self.m_revengeDavid = null;
    let emptyID: EntityID;
    self.m_revengeLucyID = emptyID;
    self.m_revengeDavidID = emptyID;

    // Identify Lucy vs David by record ID, with index fallback.
    let n: Int32 = 0;
    while n < ArraySize(spawnedNpcs) {
      let cand: ref<NPCPuppet> = spawnedNpcs[n];
      let recID: TweakDBID = cand.GetRecordID();
      if !IsDefined(self.m_revengeLucy) && (recID == lucyRec || recID == EdgerunnersRecords.Lucy()) {
        self.m_revengeLucy = cand;
        self.m_revengeLucyID = cand.GetEntityID();
      } else if !IsDefined(self.m_revengeDavid) && (recID == davidRec || recID == EdgerunnersRecords.David()) {
        self.m_revengeDavid = cand;
        self.m_revengeDavidID = cand.GetEntityID();
      }
      n += 1;
    }
    // Index fallback if any spawned NPC wasn't matched by record ID.
    n = 0;
    while n < ArraySize(spawnedNpcs) {
      let cand2: ref<NPCPuppet> = spawnedNpcs[n];
      let cid: EntityID = cand2.GetEntityID();
      if !Equals(cid, self.m_revengeLucyID) && !Equals(cid, self.m_revengeDavidID) {
        if lucyAlive && !IsDefined(self.m_revengeLucy) {
          self.m_revengeLucy = cand2;
          self.m_revengeLucyID = cid;
        } else if davidAlive && !IsDefined(self.m_revengeDavid) {
          self.m_revengeDavid = cand2;
          self.m_revengeDavidID = cid;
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
            && !Equals(extraID, self.m_revengeVehicleID)
            && !Equals(extraID, self.m_revengeLucyID)
            && !Equals(extraID, self.m_revengeDavidID) {
            pssCleanup.RequestDespawn(extraID);
          }
        }
        extraIdx += 1;
      }
    }

    if IsDefined(self.m_revengeLucy) {
      castSys.RegisterExternallySpawnedCastPuppet(self.m_revengeLucy, EdgerunnersCastRole.Lucy, true);
    }
    if IsDefined(self.m_revengeDavid) {
      stateSys.MarkDavidQuestStarted();
      castSys.RegisterExternallySpawnedCastPuppet(self.m_revengeDavid, EdgerunnersCastRole.David, true);
    }

    // Ensure mutual friendliness, hostility to V, alerted state, and immediate threat injection.
    if IsDefined(self.m_revengeLucy) && IsDefined(self.m_revengeDavid) {
      let la: ref<AttitudeAgent> = self.m_revengeLucy.GetAttitudeAgent();
      let da: ref<AttitudeAgent> = self.m_revengeDavid.GetAttitudeAgent();
      if IsDefined(la) && IsDefined(da) {
        la.SetAttitudeTowards(da, EAIAttitude.AIA_Friendly);
        da.SetAttitudeTowards(la, EAIAttitude.AIA_Friendly);
      }
    }
    if IsDefined(self.m_revengeLucy) {
      NPCStatesComponent.AlertPuppet(self.m_revengeLucy);
      TargetTrackingExtension.InjectThreat(self.m_revengeLucy, player, 1.0);
    }
    if IsDefined(self.m_revengeDavid) {
      NPCStatesComponent.AlertPuppet(self.m_revengeDavid);
      TargetTrackingExtension.InjectThreat(self.m_revengeDavid, player, 1.0);
    }

    let attemptNum: Int32 = stateSys.IncrementRevengeAmbushAttempts();
    self.m_revengeConsecutiveFailures = 0;
    self.m_revengeAmbushStartTime = now;
    self.m_revengeChaseEngaged = false;
    self.m_revengeChaseEngageTime = 0.0;
    self.m_revengeDismountStartTime = 0.0;
    self.m_revengeDisengageStartTime = 0.0;
    self.m_revengeStallElapsed = 0.0;
    self.m_revengeNextHackTime = now + 2.0;
    self.m_revengeCombatRefreshTicks = 0;
    self.m_revengeWindowOpened = false;
    self.m_revengeHardUnmountDone = false;
    self.m_revengeState = 2; // Chasing

    EdgerunnersEncounterStage1.SendRevengeVehicleChaseCommand(self, spawnedVeh, player);
    if IsDefined(self.m_revengeLucy) && IsDefined(self.m_revengeDavid) {
      EdgerunnersEncounterStage1.OpenRevengePassengerWindow(self, spawnedVeh);
    }
    EdgerunnersEncounterStage1.RegisterRevengeNcpdMappin(self, spawnedVeh);

    FTLog(s"[Edgerunners2076] RevengeAmbush: spawned & chasing (attempt=\(attemptNum)/\(EdgerunnersConfig.RevengeAmbushMaxAttempts()), reqID=\(requestResult.requestID), success=\(requestResult.success), objs=\(ArraySize(requestResult.spawnedObjects)), hasLucy=\(IsDefined(self.m_revengeLucy)), hasDavid=\(IsDefined(self.m_revengeDavid))).");
    return true;
  }

  public static func TryHandleRevengeEntityDespawn(self: ref<EdgerunnersEncounterSystem>, entityID: EntityID) -> Bool {
    if !EntityID.IsDefined(entityID) {
      return false;
    }
    let matched: Bool = false;
    let emptyID: EntityID;
    if EntityID.IsDefined(self.m_revengeVehicleID) && Equals(self.m_revengeVehicleID, entityID) {
      self.m_revengeVehicle = null;
      self.m_revengeVehicleID = emptyID;
      matched = true;
    }
    if EntityID.IsDefined(self.m_revengeLucyID) && Equals(self.m_revengeLucyID, entityID) {
      self.m_revengeLucy = null;
      self.m_revengeLucyID = emptyID;
      matched = true;
    }
    if EntityID.IsDefined(self.m_revengeDavidID) && Equals(self.m_revengeDavidID, entityID) {
      self.m_revengeDavid = null;
      self.m_revengeDavidID = emptyID;
      matched = true;
    }
    return matched;
  }

  public static func SendRevengeVehicleChaseCommand(self: ref<EdgerunnersEncounterSystem>, vehicle: ref<VehicleObject>, player: ref<GameObject>) -> Void {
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

  public static func OpenRevengePassengerWindow(self: ref<EdgerunnersEncounterSystem>, vehicle: ref<VehicleObject>) -> Void {
    if !IsDefined(vehicle) {
      return;
    }
    let winEvt: ref<VehicleExternalWindowRequestEvent> = new VehicleExternalWindowRequestEvent();
    winEvt.slotName = n"seat_front_right";
    winEvt.shouldOpen = true;
    winEvt.speed = n"Fast";
    vehicle.QueueEvent(winEvt);
    self.m_revengeWindowOpened = true;
  }

  public static func BeginRevengeDismount(self: ref<EdgerunnersEncounterSystem>, now: Float) -> Void {
    if self.m_revengeState == 3 || self.m_revengeState == 4 {
      return;
    }
    let gi: GameInstance = self.GetGameInstance();
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    let ws: ref<WorkspotGameSystem> = GameInstance.GetWorkspotSystem(gi);

    self.m_revengeState = 3; // Dismounting
    self.m_revengeDismountStartTime = now;
    self.m_revengeHardUnmountDone = false;

    if IsDefined(self.m_revengeVehicle) {
      let vehAI: ref<AIVehicleAgent> = self.m_revengeVehicle.GetAIComponent();
      if IsDefined(vehAI) {
        vehAI.CancelOrInterruptCommand(n"AIVehicleChaseCommand", false, true);
        vehAI.SetInitCmd(null);
      }
      if IsDefined(pss) {
        pss.InterruptAllActionAndCommands(self.m_revengeVehicle);
      }
      self.m_revengeVehicle.ForceBrakesUntilStoppedOrFor(2.0);
    }

    EdgerunnersEncounterStage1.RequestSoftUnmountRevengePuppet(self, self.m_revengeLucy, ws);
    EdgerunnersEncounterStage1.RequestSoftUnmountRevengePuppet(self, self.m_revengeDavid, ws);
    EdgerunnersEncounterMotelAndEndgame.DebugLog(self, "Revenge Ambush: braking Type-66 & dismounting attackers to fight on foot.");
  }

  public static func RequestSoftUnmountRevengePuppet(self: ref<EdgerunnersEncounterSystem>, npc: ref<NPCPuppet>, ws: ref<WorkspotGameSystem>) -> Void {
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
    if IsDefined(self.m_revengeVehicle) {
      mountData.mountParentEntityId = self.m_revengeVehicle.GetEntityID();
    }
    let unmountCmd: ref<AIUnmountCommand> = new AIUnmountCommand();
    unmountCmd.mountData = mountData;
    let cmdEvt: ref<AICommandEvent> = new AICommandEvent();
    cmdEvt.command = unmountCmd;
    npc.QueueEvent(cmdEvt);

    if IsDefined(ws) && IsDefined(self.m_revengeVehicle) {
      let zeroDelta: Vector4;
      let identQuat: Quaternion;
      identQuat.r = 1.0;
      ws.UnmountFromVehicle(self.m_revengeVehicle, npc, false, zeroDelta, identQuat, n"combat");
    }
  }

  public static func ForceHardUnmountRevengePuppet(self: ref<EdgerunnersEncounterSystem>, npc: ref<NPCPuppet>) -> Void {
    if !IsDefined(npc) || npc.IsDead() {
      return;
    }
    let gi: GameInstance = self.GetGameInstance();
    if !VehicleComponent.IsMountedToVehicle(gi, npc) {
      return;
    }
    let ws: ref<WorkspotGameSystem> = GameInstance.GetWorkspotSystem(gi);
    if IsDefined(ws) {
      ws.UnmountFromVehicle(self.m_revengeVehicle, npc, true);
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
    if IsDefined(self.m_revengeVehicle) {
      let noDrvEvt: ref<AIEvent> = new AIEvent();
      noDrvEvt.name = n"NoDriver";
      self.m_revengeVehicle.QueueEvent(noDrvEvt);
    }
  }

  public static func BeginRevengeDisengage(self: ref<EdgerunnersEncounterSystem>, player: ref<GameObject>, now: Float) -> Void {
    if self.m_revengeState == 5 {
      return;
    }
    let gi: GameInstance = self.GetGameInstance();
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);

    self.m_revengeState = 5; // Disengaging
    self.m_revengeDisengageStartTime = now;
    EdgerunnersEncounterStage1.UnregisterRevengeNcpdMappin(self);

    if IsDefined(self.m_revengeDavid) {
      EdgerunnersEncounterStage1.DeactivateDavidSandevistan(self, self.m_revengeDavid);
    }

    let playerAgent: ref<AttitudeAgent> = IsDefined(player) ? player.GetAttitudeAgent() : null;
    if IsDefined(self.m_revengeLucy) && !self.m_revengeLucy.IsDead() && IsDefined(playerAgent) {
      let la: ref<AttitudeAgent> = self.m_revengeLucy.GetAttitudeAgent();
      if IsDefined(la) {
        la.SetAttitudeTowards(playerAgent, EAIAttitude.AIA_Neutral);
      }
    }
    if IsDefined(self.m_revengeDavid) && !self.m_revengeDavid.IsDead() && IsDefined(playerAgent) {
      let da: ref<AttitudeAgent> = self.m_revengeDavid.GetAttitudeAgent();
      if IsDefined(da) {
        da.SetAttitudeTowards(playerAgent, EAIAttitude.AIA_Neutral);
      }
    }

    // If intact car + a living occupant is still mounted, send panic / drive-away command so they peel off.
    let lucyMounted: Bool = IsDefined(self.m_revengeLucy) && !self.m_revengeLucy.IsDead() && VehicleComponent.IsMountedToVehicle(gi, self.m_revengeLucy);
    let davidMounted: Bool = IsDefined(self.m_revengeDavid) && !self.m_revengeDavid.IsDead() && VehicleComponent.IsMountedToVehicle(gi, self.m_revengeDavid);
    if IsDefined(self.m_revengeVehicle) && !self.m_revengeVehicle.IsDestroyed() && (lucyMounted || davidMounted) {
      let vehAI: ref<AIVehicleAgent> = self.m_revengeVehicle.GetAIComponent();
      if IsDefined(vehAI) {
        vehAI.CancelOrInterruptCommand(n"AIVehicleChaseCommand", false, true);
        vehAI.SetInitCmd(null);
      }
      if IsDefined(pss) {
        pss.InterruptAllActionAndCommands(self.m_revengeVehicle);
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
      self.m_revengeVehicle.QueueEvent(panicEvt);

      if !IsDefined(vehAI) && IsDefined(player) {
        let awayDir: Vector4 = Vector4.Normalize2D(self.m_revengeVehicle.GetWorldPosition() - player.GetWorldPosition());
        let vehPos: Vector4 = self.m_revengeVehicle.GetWorldPosition();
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
        self.m_revengeVehicle.QueueEvent(driveEvt);
      }
    }

    FTLog("[Edgerunners2076] RevengeAmbush: 30s engaged chase elapsed -> disengaging and peeling off.");
  }

  public static func FinishRevengeDisengageAndArmRetry(self: ref<EdgerunnersEncounterSystem>, qs: ref<QuestsSystem>, stateSys: ref<EdgerunnersStateSystem>) -> Void {
    EdgerunnersEncounterStage1.CleanupRevengeAmbushEncounter(self);
    if IsDefined(stateSys) {
      stateSys.CancelRevengeAmbushCooldown();
    }
    FTLog("[Edgerunners2076] RevengeAmbush: despawned cleanly -> one-time event complete.");
  }

  public static func OnRevengeAmbushMemberKilled(self: ref<EdgerunnersEncounterSystem>, npc: ref<NPCPuppet>, role: EdgerunnersCastRole) -> Void {
    if Equals(role, EdgerunnersCastRole.David) && IsDefined(npc) {
      EdgerunnersEncounterStage1.DeactivateDavidSandevistan(self, npc);
    }
    if self.m_revengeState == 0 {
      return;
    }
    let gi: GameInstance = self.GetGameInstance();
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if IsDefined(player) && IsDefined(qs) && IsDefined(stateSys) {
      EdgerunnersEncounterStage1.TryCompleteRevengeAmbush(self, player, qs, stateSys);
    }
  }

  public static func TryCompleteRevengeAmbush(self: ref<EdgerunnersEncounterSystem>, player: ref<GameObject>, qs: ref<QuestsSystem>, stateSys: ref<EdgerunnersStateSystem>) -> Void {
    if qs.GetFact(EdgerunnersFacts.RevengeAmbushDone()) != 0 {
      return;
    }
    if qs.GetFact(EdgerunnersFacts.DavidDead()) != 1 || qs.GetFact(EdgerunnersFacts.LucyDead()) != 1 {
      return;
    }

    stateSys.RecordRevengeAmbushDone();
    EdgerunnersEncounterStage1.UnregisterRevengeNcpdMappin(self);

    let gi: GameInstance = self.GetGameInstance();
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
    self.m_revengeState = 0;
    self.m_revengeVehicleRequestID = 0u;
    self.m_revengeVehicle = null;
    self.m_revengeLucy = null;
    self.m_revengeDavid = null;
    let emptyID: EntityID;
    self.m_revengeVehicleID = emptyID;
    self.m_revengeLucyID = emptyID;
    self.m_revengeDavidID = emptyID;
    self.m_revengeAmbushStartTime = 0.0;
    self.m_revengeChaseEngaged = false;
    self.m_revengeChaseEngageTime = 0.0;
    self.m_revengeDismountStartTime = 0.0;
    self.m_revengeDisengageStartTime = 0.0;
    self.m_revengeStallElapsed = 0.0;
    self.m_revengeNextHackTime = 0.0;
    self.m_revengeCombatRefreshTicks = 0;
    self.m_revengeWindowOpened = false;
    self.m_revengeHardUnmountDone = false;
    self.m_revengeConsecutiveFailures = 0;

    EdgerunnersEncounterStage1.DisarmRevengePreventionSpawnIfOwned(self);
    self.RefreshWorldProgressionWatches();
    FTLog("[Edgerunners2076] RevengeAmbush: completed (both Lucy & David killed) -> paid $2076 + queued NCPDJobDoneEvent.");
  }

  public static func CleanupRevengeAmbushEncounter(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);

    if self.m_revengeVehicleRequestID != 0u {
      if IsDefined(pss) {
        pss.CancelSpawnRequest(self.m_revengeVehicleRequestID);
      }
      self.m_revengeVehicleRequestID = 0u;
    }

    EdgerunnersEncounterStage1.UnregisterRevengeNcpdMappin(self);

    if IsDefined(self.m_revengeDavid) {
      EdgerunnersEncounterStage1.DeactivateDavidSandevistan(self, self.m_revengeDavid);
    }

    let hadRevengeActors: Bool = self.m_revengeState != 0
      || EntityID.IsDefined(self.m_revengeVehicleID)
      || EntityID.IsDefined(self.m_revengeLucyID)
      || EntityID.IsDefined(self.m_revengeDavidID);

    if hadRevengeActors {
      let despawnedVehicleAndPassengers: Bool = false;
      if IsDefined(pss) {
        if IsDefined(self.m_revengeVehicle) {
          pss.RequestDespawnVehicleAndPassengers(self.m_revengeVehicle);
          despawnedVehicleAndPassengers = true;
        } else if EntityID.IsDefined(self.m_revengeVehicleID) {
          pss.RequestDespawn(self.m_revengeVehicleID);
        }
      }
      if IsDefined(castSys) {
        if despawnedVehicleAndPassengers {
          // Passengers are already queued for despawn by RequestDespawnVehicleAndPassengers; clear tracking only.
          if EntityID.IsDefined(self.m_revengeDavidID) {
            castSys.ClearCastRoleTrackingWithoutDespawn(EdgerunnersCastRole.David);
          }
          if EntityID.IsDefined(self.m_revengeLucyID) {
            castSys.ClearCastRoleTrackingWithoutDespawn(EdgerunnersCastRole.Lucy);
          }
        } else {
          if EntityID.IsDefined(self.m_revengeDavidID) {
            castSys.DespawnCastRole(EdgerunnersCastRole.David);
          }
          if EntityID.IsDefined(self.m_revengeLucyID) {
            castSys.DespawnCastRole(EdgerunnersCastRole.Lucy);
          }
        }
      }
    }

    self.m_revengeState = 0;
    self.m_revengeSpawnRequestTime = 0.0;
    self.m_revengeVehicle = null;
    self.m_revengeLucy = null;
    self.m_revengeDavid = null;
    let emptyID: EntityID;
    self.m_revengeVehicleID = emptyID;
    self.m_revengeLucyID = emptyID;
    self.m_revengeDavidID = emptyID;
    self.m_revengeAmbushStartTime = 0.0;
    self.m_revengeChaseEngaged = false;
    self.m_revengeChaseEngageTime = 0.0;
    self.m_revengeDismountStartTime = 0.0;
    self.m_revengeDisengageStartTime = 0.0;
    self.m_revengeStallElapsed = 0.0;
    self.m_revengeNextHackTime = 0.0;
    self.m_revengeCombatRefreshTicks = 0;
    self.m_revengeWindowOpened = false;
    self.m_revengeHardUnmountDone = false;
    EdgerunnersEncounterStage1.DisarmRevengePreventionSpawnIfOwned(self);
  }

  public static func TickRevengeAmbushEncounter(self: ref<EdgerunnersEncounterSystem>, vPos: Vector4, player: ref<GameObject>, qs: ref<QuestsSystem>, stateSys: ref<EdgerunnersStateSystem>, castSys: ref<EdgerunnersCastSystem>, fb: ref<EdgerunnersFeedbackSystem>) -> Bool {
    let gi: GameInstance = self.GetGameInstance();
    let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    let eligible: Bool = EdgerunnersEncounterStage1.IsRevengeAmbushEligible(self);

    // State 0: Idle
    if self.m_revengeState == 0 {
      if !eligible {
        EdgerunnersEncounterStage1.DisarmRevengePreventionSpawnIfOwned(self);
        return false;
      }
      if stateSys.IsRevengeAmbushCooldownActive() || now < self.m_revengeRetryBackoffUntil {
        return true;
      }
      if IsDefined(castSys) {
        EdgerunnersEncounterStage1.TryLaunchRevengeAmbush(self, player, qs, stateSys, castSys, false);
      }
      return true;
    }

    // If Afterlife/reset invalidated continuation while active (not disengaging), clean up immediately.
    // Uses CanActiveRevengeAmbushContinue() so incrementing attempts 0 -> 1 never aborts the active 1st ambush.
    let canContinue: Bool = EdgerunnersEncounterStage1.CanActiveRevengeAmbushContinue(self);
    if !canContinue && self.m_revengeState != 5 {
      if qs.GetFact(EdgerunnersFacts.DavidDead()) == 1 && qs.GetFact(EdgerunnersFacts.LucyDead()) == 1 {
        EdgerunnersEncounterStage1.TryCompleteRevengeAmbush(self, player, qs, stateSys);
      } else {
        EdgerunnersEncounterStage1.CleanupRevengeAmbushEncounter(self);
      }
      return false;
    }

    // State 1: Spawning (10s timeout fallback)
    if self.m_revengeState == 1 {
      if now - self.m_revengeSpawnRequestTime >= 10.0 {
        let pssTimeout: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
        if IsDefined(pssTimeout) && self.m_revengeVehicleRequestID != 0u {
          pssTimeout.CancelSpawnRequest(self.m_revengeVehicleRequestID);
        }
        self.m_revengeVehicleRequestID = 0u;
        self.m_revengeState = 0;
        EdgerunnersEncounterStage1.DisarmRevengePreventionSpawnIfOwned(self);
        self.m_revengeConsecutiveFailures += 1;
        let backoffSec: Float = EdgerunnersConfig.RevengeAmbushRetryBackoffSec();
        self.m_revengeRetryBackoffUntil = now + backoffSec;
        FTLog(s"[Edgerunners2076] RevengeAmbush: spawn timed out after 10s (failCount=\(self.m_revengeConsecutiveFailures)); retrying in \(backoffSec)s.");
      }
      return true;
    }

    // Safety completion check for states 2/3/4
    if self.m_revengeState >= 2 && self.m_revengeState <= 4 {
      EdgerunnersEncounterStage1.TryCompleteRevengeAmbush(self, player, qs, stateSys);
      if self.m_revengeState == 0 {
        return false;
      }
    }

    let lucyAlive: Bool = IsDefined(self.m_revengeLucy) && !self.m_revengeLucy.IsDead();
    let davidAlive: Bool = IsDefined(self.m_revengeDavid) && !self.m_revengeDavid.IsDead();

    // State 5: Disengaging (peel off -> despawn once >85m or 12s grace expires)
    if self.m_revengeState == 5 {
      let despawnRange: Float = EdgerunnersConfig.RevengeAmbushDespawnRange();
      let allFar: Bool = true;
      if IsDefined(self.m_revengeVehicle) && Vector4.Distance(vPos, self.m_revengeVehicle.GetWorldPosition()) <= despawnRange {
        allFar = false;
      }
      if lucyAlive && Vector4.Distance(vPos, self.m_revengeLucy.GetWorldPosition()) <= despawnRange {
        allFar = false;
      }
      if davidAlive && Vector4.Distance(vPos, self.m_revengeDavid.GetWorldPosition()) <= despawnRange {
        allFar = false;
      }
      if allFar || (now - self.m_revengeDisengageStartTime >= EdgerunnersConfig.RevengeAmbushDisengageGraceSec()) {
        EdgerunnersEncounterStage1.FinishRevengeDisengageAndArmRetry(self, qs, stateSys);
        return EdgerunnersEncounterStage1.IsRevengeAmbushEligible(self);
      }
      return true;
    }

    // Active combat states (2=Chasing, 3=Dismounting, 4=OnFoot): gate 30s give-up timer on engagement (<=55m or 10s approach cap).
    if (!lucyAlive && !davidAlive) {
      // Both puppets vanished or dead without triggering completion yet.
      EdgerunnersEncounterStage1.CleanupRevengeAmbushEncounter(self);
      return EdgerunnersEncounterStage1.IsRevengeAmbushEligible(self);
    }
    if !self.m_revengeChaseEngaged {
      let withinEngageDist: Bool = false;
      if IsDefined(self.m_revengeVehicle) && Vector4.Distance(vPos, self.m_revengeVehicle.GetWorldPosition()) <= 55.0 {
        withinEngageDist = true;
      }
      if !withinEngageDist && lucyAlive && Vector4.Distance(vPos, self.m_revengeLucy.GetWorldPosition()) <= 55.0 {
        withinEngageDist = true;
      }
      if !withinEngageDist && davidAlive && Vector4.Distance(vPos, self.m_revengeDavid.GetWorldPosition()) <= 55.0 {
        withinEngageDist = true;
      }
      if withinEngageDist || (now - self.m_revengeAmbushStartTime >= 10.0) {
        self.m_revengeChaseEngaged = true;
        self.m_revengeChaseEngageTime = now;
        let fbRev: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
        if IsDefined(fbRev) {
          if davidAlive && !self.m_revengeDavidVoPlayed {
            self.m_revengeDavidVoPlayed = true;
            self.m_revengeDavidVoTime = now;
            fbRev.PlayWave2VoiceLine("David", n"Edgerunners2076_VO_david_002", "You're dead, merc! That was for Rebecca!", "er2076_026", 3.6);
          } else if !davidAlive && lucyAlive && !self.m_revengeLucyVoPlayed {
            self.m_revengeLucyVoPlayed = true;
            fbRev.PlayWave2VoiceLine("Lucy", n"Edgerunners2076_VO_lucy_006", "You zeroed Rebecca. Let's see how fast you run with your chrome burning.", "er2076_033", 4.6);
          }
        }
        FTLog(s"[Edgerunners2076] RevengeAmbush: engagement timer armed (within55m=\(withinEngageDist), approachElapsed=\(now - self.m_revengeAmbushStartTime)s).");
      }
    }
    if self.m_revengeChaseEngaged && (now - self.m_revengeChaseEngageTime >= EdgerunnersConfig.RevengeAmbushActiveDurationSec()) {
      EdgerunnersEncounterStage1.BeginRevengeDisengage(self, player, now);
      return true;
    }

    EdgerunnersEncounterStage1.UpdateRevengeNcpdMappinPosition(self, vPos);

    // State 2: Chasing in Quadra Type-66
    if self.m_revengeState == 2 {
      let playerOnFoot: Bool = !VehicleComponent.IsMountedToVehicle(gi, player);
      let vehMissingOrWrecked: Bool = !IsDefined(self.m_revengeVehicle) || self.m_revengeVehicle.IsDestroyed();
      let distVeh: Float = IsDefined(self.m_revengeVehicle) ? Vector4.Distance(vPos, self.m_revengeVehicle.GetWorldPosition()) : 0.0;
      let driverDeadWithPassenger: Bool = IsDefined(self.m_revengeLucy) && self.m_revengeLucy.IsDead() && davidAlive && VehicleComponent.IsMountedToVehicle(gi, self.m_revengeDavid);

      if !vehMissingOrWrecked && playerOnFoot && distVeh <= 40.0 && self.m_revengeVehicle.GetCurrentSpeed() < 1.5 {
        self.m_revengeStallElapsed += 0.5;
      } else {
        self.m_revengeStallElapsed = 0.0;
      }

      let shouldDismount: Bool = vehMissingOrWrecked
        || (playerOnFoot && distVeh <= EdgerunnersConfig.RevengeAmbushDismountRange())
        || driverDeadWithPassenger
        || (self.m_revengeStallElapsed > 6.0);

      if shouldDismount {
        EdgerunnersEncounterStage1.BeginRevengeDismount(self, now);
        return true;
      }

      // Ensure David's passenger window stays open for drive-by shooting.
      if !self.m_revengeWindowOpened && davidAlive && IsDefined(self.m_revengeVehicle) {
        EdgerunnersEncounterStage1.OpenRevengePassengerWindow(self, self.m_revengeVehicle);
      }

      // Periodic threat refresh so drive-by shooting stays aggressive.
      self.m_revengeCombatRefreshTicks += 1;
      if self.m_revengeCombatRefreshTicks >= 4 {
        self.m_revengeCombatRefreshTicks = 0;
        if lucyAlive {
          TargetTrackingExtension.InjectThreat(self.m_revengeLucy, player, 1.0);
        }
        if davidAlive {
          TargetTrackingExtension.InjectThreat(self.m_revengeDavid, player, 1.0);
        }
      }

      // Lucy quickhacks V from the car every 5.0s within 45m.
      if lucyAlive && now >= self.m_revengeNextHackTime {
        if !self.m_revengeLucyVoPlayed && (!self.m_revengeDavidVoPlayed || (now - self.m_revengeDavidVoTime) >= 3.8) {
          let fbRevLucy: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
          if IsDefined(fbRevLucy) {
            self.m_revengeLucyVoPlayed = true;
            fbRevLucy.PlayWave2VoiceLine("Lucy", n"Edgerunners2076_VO_lucy_006", "You zeroed Rebecca. Let's see how fast you run with your chrome burning.", "er2076_033", 4.6);
          }
        }
        EdgerunnersEncounterStage1.TryUploadLucyQuickhack(self, self.m_revengeLucy, player, now);
        self.m_revengeNextHackTime = now + EdgerunnersConfig.RevengeAmbushLucyCarHackIntervalSec();
      }
      return true;
    }

    // State 3: Dismounting (with 2.5s stuck-exit fallback)
    if self.m_revengeState == 3 {
      let lucyStillMounted: Bool = lucyAlive && VehicleComponent.IsMountedToVehicle(gi, self.m_revengeLucy);
      let davidStillMounted: Bool = davidAlive && VehicleComponent.IsMountedToVehicle(gi, self.m_revengeDavid);

      if !lucyStillMounted && !davidStillMounted {
        self.m_revengeState = 4; // OnFoot
        self.m_revengeCombatRefreshTicks = 0;
        if lucyAlive {
          EdgerunnersEncounterStage1.RefreshConstructionMemberCombatTarget(self, self.m_revengeLucy, player, vPos);
        }
        if davidAlive {
          EdgerunnersEncounterStage1.RefreshConstructionMemberCombatTarget(self, self.m_revengeDavid, player, vPos);
          EdgerunnersEncounterStage1.ActivateDavidSandevistan(self, self.m_revengeDavid, now);
        }
        EdgerunnersEncounterMotelAndEndgame.DebugLog(self, "Revenge Ambush: attackers dismounted -> OnFoot combat active.");
        return true;
      }

      if !self.m_revengeHardUnmountDone && (now - self.m_revengeDismountStartTime >= 2.5) {
        self.m_revengeHardUnmountDone = true;
        if lucyStillMounted {
          EdgerunnersEncounterStage1.ForceHardUnmountRevengePuppet(self, self.m_revengeLucy);
        }
        if davidStillMounted {
          EdgerunnersEncounterStage1.ForceHardUnmountRevengePuppet(self, self.m_revengeDavid);
        }
        self.m_revengeState = 4; // OnFoot
        if lucyAlive {
          EdgerunnersEncounterStage1.RefreshConstructionMemberCombatTarget(self, self.m_revengeLucy, player, vPos);
        }
        if davidAlive {
          EdgerunnersEncounterStage1.RefreshConstructionMemberCombatTarget(self, self.m_revengeDavid, player, vPos);
          EdgerunnersEncounterStage1.ActivateDavidSandevistan(self, self.m_revengeDavid, now);
        }
        EdgerunnersEncounterMotelAndEndgame.DebugLog(self, "Revenge Ambush: 2.5s hard-unmount fallback executed -> OnFoot combat active.");
      }
      return true;
    }

    // State 4: OnFoot combat (David Sandevistan + Lucy quickhacks)
    if self.m_revengeState == 4 {
      self.m_revengeCombatRefreshTicks += 1;
      if self.m_revengeCombatRefreshTicks >= 4 {
        self.m_revengeCombatRefreshTicks = 0;
        if lucyAlive {
          EdgerunnersEncounterStage1.RefreshConstructionMemberCombatTarget(self, self.m_revengeLucy, player, vPos);
        }
        if davidAlive {
          EdgerunnersEncounterStage1.RefreshConstructionMemberCombatTarget(self, self.m_revengeDavid, player, vPos);
        }
      }
      if lucyAlive && now >= self.m_revengeNextHackTime {
        EdgerunnersEncounterStage1.TryUploadLucyQuickhack(self, self.m_revengeLucy, player, now);
        self.m_revengeNextHackTime = now + EdgerunnersConfig.ConstructionSiteLucyHackIntervalSec();
      }
      if davidAlive {
        if self.m_davidSandyActive && now >= self.m_davidSandyNextToggleTime {
          EdgerunnersEncounterStage1.DeactivateDavidSandevistan(self, self.m_revengeDavid);
          self.m_davidSandyNextToggleTime = now + EdgerunnersConfig.ConstructionSiteDavidSandyCooldownSec();
        } else if !self.m_davidSandyActive && now >= self.m_davidSandyNextToggleTime {
          EdgerunnersEncounterStage1.ActivateDavidSandevistan(self, self.m_revengeDavid, now);
        }
      }
      return true;
    }

    return true;
  }

}
