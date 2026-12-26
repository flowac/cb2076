module Edgerunners2076

// =============================================================================
// Endgame SMS, Mikoshi/Embers/Reaper & Sunset Motel
// Static domain module for EdgerunnersEncounterSystem (REDscript 1.0.5 safe).
// =============================================================================

public abstract class EdgerunnersEncounterMotelAndEndgame {
  public static func ResetEndgameTrapState(self: ref<EdgerunnersEncounterSystem>) -> Void {
    self.m_embersTrapTriggered = false;
  }

  public static func IsPlayerInArasakaTowerNest(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance) -> Bool {
    let prevSys: ref<PreventionSystem> = GameInstance.GetScriptableSystemsContainer(gi).Get(n"PreventionSystem") as PreventionSystem;
    if IsDefined(prevSys) {
      let d: wref<District> = prevSys.GetCurrentDistrict();
      if IsDefined(d) && IsDefined(d.GetDistrictRecord()) {
        return Equals(d.GetDistrictRecord().EnumName(), "CorpoPlaza_ArasakaTowerNest");
      }
    }
    return false;
  }

  public static func NeedsMikoshiMonitorActive(self: ref<EdgerunnersEncounterSystem>, qs: ref<QuestsSystem>) -> Bool {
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

  public static func IsMikoshiObjectiveActive(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance) -> Bool {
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

  public static func SuppressConflictingMikoshiMusic(self: ref<EdgerunnersEncounterSystem>, audioSys: ref<AudioSystem>) -> Void {
    if !IsDefined(audioSys) {
      return;
    }
    audioSys.Play(n"mus_q115_going_solo_adam_smasher_STOP");
    audioSys.Play(n"mus_q115_inside_mikoshi_02_STOP");
    audioSys.Play(n"mus_no_exploration_music_STOP");
    audioSys.Play(n"mus_ow_arasaka_STOP");
  }

  public static func StopMikoshiMusicIfPlaying(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance) -> Void {
    if !self.m_mikoshiMusicPlaying && !self.m_mikoshiMusicDevOverride {
      return;
    }
    if GameInstance.IsValid(gi) {
      let audioSys: ref<AudioSystem> = GameInstance.GetAudioSystem(gi);
      if IsDefined(audioSys) {
        audioSys.Play(n"mus_q115_mikoshi_STOP");
      }
    }
    self.m_mikoshiMusicPlaying = false;
    self.m_mikoshiMusicDevOverride = false;
    self.m_mikoshiMusicStartSimTime = 0.0;
    self.m_mikoshiMusicSuppressTicks = 0;
    FTLog("[Edgerunners2076] Mikoshi music stopped (mus_q115_mikoshi_STOP).");
  }

  public static func TickMikoshiMusic(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, qs: ref<QuestsSystem>, player: ref<GameObject>) -> Void {
    let inMikoshi: Bool = false;
    if IsDefined(player) && IsDefined(qs) {
      let firstEscPhase: Int32 = qs.GetFact(EdgerunnersFacts.FirstEscapePhase());
      if firstEscPhase >= 1 {
        inMikoshi = (firstEscPhase == 3 || firstEscPhase == 4);
      } else if qs.GetFact(n"q115_done") == 0 && qs.GetFact(n"q115_did_it_solo") == 0 {
        let vPos: Vector4 = player.GetWorldPosition();
        let raidPhase: Int32 = qs.GetFact(EdgerunnersFacts.MikoshiRaidPhase());
        if (EdgerunnersEncounterMotelAndEndgame.IsPlayerInArasakaTowerNest(self, gi) && vPos.Z <= -15.0)
          || (vPos.X >= -1324.0 && EdgerunnersEncounterMotelAndEndgame.IsMikoshiObjectiveActive(self, gi))
          || raidPhase == 4 {
          inMikoshi = true;
        }
      }
    }

    if inMikoshi {
      if !self.m_mikoshiMusicPlaying {
        let audioSys: ref<AudioSystem> = GameInstance.GetAudioSystem(gi);
        if IsDefined(audioSys) {
          EdgerunnersEncounterMotelAndEndgame.SuppressConflictingMikoshiMusic(self, audioSys);
          audioSys.Play(n"mus_q115_mikoshi_START");
          self.m_mikoshiMusicPlaying = true;
          self.m_mikoshiMusicDevOverride = false;
          self.m_mikoshiMusicStartSimTime = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
          self.m_mikoshiMusicSuppressTicks = 0;
          FTLog("[Edgerunners2076] Mikoshi music started (mus_q115_mikoshi_START).");
        }
      }
    } else if self.m_mikoshiMusicPlaying && !self.m_mikoshiMusicDevOverride {
      let audioSys: ref<AudioSystem> = GameInstance.GetAudioSystem(gi);
      if IsDefined(audioSys) {
        audioSys.Play(n"mus_q115_mikoshi_STOP");
      }
      self.m_mikoshiMusicPlaying = false;
      self.m_mikoshiMusicStartSimTime = 0.0;
      self.m_mikoshiMusicSuppressTicks = 0;
      FTLog("[Edgerunners2076] Mikoshi music stopped (exited Mikoshi / q115 resolved).");
      return;
    }

    if self.m_mikoshiMusicPlaying {
      self.m_mikoshiMusicSuppressTicks += 1;
      if self.m_mikoshiMusicSuppressTicks >= 4 {
        self.m_mikoshiMusicSuppressTicks = 0;
        let audioSys: ref<AudioSystem> = GameInstance.GetAudioSystem(gi);
        EdgerunnersEncounterMotelAndEndgame.SuppressConflictingMikoshiMusic(self, audioSys);
      }

      let nowSim: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
      if self.m_mikoshiMusicStartSimTime > 0.0 && (nowSim - self.m_mikoshiMusicStartSimTime) >= 481.0 {
        let audioSys: ref<AudioSystem> = GameInstance.GetAudioSystem(gi);
        if IsDefined(audioSys) {
          EdgerunnersEncounterMotelAndEndgame.SuppressConflictingMikoshiMusic(self, audioSys);
          audioSys.Play(n"mus_q115_mikoshi_START");
          self.m_mikoshiMusicStartSimTime = nowSim;
          self.m_mikoshiMusicSuppressTicks = 0;
          FTLog("[Edgerunners2076] Mikoshi music looped seamlessly (mus_q115_mikoshi_START).");
        }
      }
    }
  }

  public static func IsMikoshiMusicPlaying(self: ref<EdgerunnersEncounterSystem>) -> Bool {
    return self.m_mikoshiMusicPlaying;
  }

  public static func DevToggleMikoshiMusic(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if self.m_mikoshiMusicPlaying {
      EdgerunnersEncounterMotelAndEndgame.StopMikoshiMusicIfPlaying(self, gi);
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
    EdgerunnersEncounterMotelAndEndgame.SuppressConflictingMikoshiMusic(self, audioSys);
    audioSys.Play(n"mus_q115_mikoshi_START");
    self.m_mikoshiMusicPlaying = true;
    self.m_mikoshiMusicDevOverride = true;
    self.m_mikoshiMusicStartSimTime = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    self.m_mikoshiMusicSuppressTicks = 0;
    if IsDefined(fb) {
      fb.ShowOnscreenMessage("Mikoshi Music: PLAYING (mus_q115_mikoshi_START)", 3.0);
    }
    FTLog("[Edgerunners2076] DevToggleMikoshiMusic: started mus_q115_mikoshi_START (dev override active).");
  }

  public static func TickMikoshiGuards(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, qs: ref<QuestsSystem>, player: ref<GameObject>) -> Void {
    if IsDefined(qs) && qs.GetFact(EdgerunnersFacts.MikoshiChoicePending()) == 1 && qs.GetFact(EdgerunnersFacts.MikoshiChoice()) == 0 {
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207604);
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207605);
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207606);
      EdgerunnersEncounterMotelAndEndgame.ShowMikoshiChoicePrompt(self);
      return;
    }
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207608);
    let firstEscPhase: Int32 = IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.FirstEscapePhase()) : 0;
    if firstEscPhase >= 2 && firstEscPhase <= 5 {
      EdgerunnersEncounterMotelAndEndgame.TickMikoshiFirstEscape(self, gi, qs, player, firstEscPhase);
      return;
    }
    if firstEscPhase == 1 || firstEscPhase >= 6 {
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207604);
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207605);
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207606);
      EdgerunnersEncounterMotelAndEndgame.ClearMikoshiObjectivePin(self);
      return;
    }
    if IsDefined(qs) && qs.GetFact(EdgerunnersFacts.MikoshiFirstDone()) >= 1 {
      EdgerunnersEncounterMotelAndEndgame.TickMikoshiRepeatRaid(self, gi, qs, player);
      return;
    }

    let inNest: Bool = IsDefined(player) && EdgerunnersEncounterMotelAndEndgame.IsPlayerInArasakaTowerNest(self, gi);
    let q115Active: Bool = IsDefined(qs)
      && qs.GetFact(n"q115_done") == 0
      && qs.GetFact(n"q115_did_it_solo") == 0;

    if !inNest || !q115Active {
      if self.m_mikoshiGuardsSpawnedThisVisit
        || ArraySize(self.m_pendingMikoshiGuardRequests) > 0
        || ArraySize(self.m_mikoshiGuards) > 0 {
        EdgerunnersEncounterMotelAndEndgame.CleanupMikoshiGuardsEncounter(self);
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

    if !self.m_mikoshiGuardsSpawnedThisVisit {
      if EdgerunnersEncounterMotelAndEndgame.SpawnMikoshiGuards(self, gi) {
        self.m_mikoshiGuardsSpawnedThisVisit = true;
      }
      return;
    }

    if ArraySize(self.m_mikoshiGuards) == 0 {
      return;
    }

    EdgerunnersEncounterMotelAndEndgame.TickMikoshiGuardAggro(self, gi, player, vPos);
  }

  public static func TickMikoshiGuardAggro(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, player: ref<GameObject>, vPos: Vector4) -> Void {
    if ArraySize(self.m_mikoshiGuards) == 0 || !IsDefined(player) {
      return;
    }
    if !self.m_mikoshiGuardsAggroed {
      let senseMgr: ref<SenseManager> = GameInstance.GetSenseManager(gi);
      let sps: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(gi);
      let playerID: EntityID = player.GetEntityID();
      let playerEye: Vector4 = vPos;
      playerEye.Z += 1.6;

      let triggered: Bool = false;
      let i: Int32 = 0;
      while i < ArraySize(self.m_mikoshiGuards) {
        let rec: ref<EdgerunnersWaveEnemy> = self.m_mikoshiGuards[i];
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
        self.m_mikoshiGuardsAggroed = true;
        self.m_mikoshiGuardCombatRefreshTicks = 0;
        EdgerunnersEncounterMotelAndEndgame.AggroAllMikoshiGuards(self, player);
        FTLog("[Edgerunners2076] Mikoshi entrance guards spotted V -> full combat aggro.");
      }
    } else {
      self.m_mikoshiGuardCombatRefreshTicks += 1;
      if self.m_mikoshiGuardCombatRefreshTicks >= 4 {
        self.m_mikoshiGuardCombatRefreshTicks = 0;
        EdgerunnersEncounterMotelAndEndgame.AggroAllMikoshiGuards(self, player);
      }
    }
  }

  public static func CountLivingMikoshiGuards(self: ref<EdgerunnersEncounterSystem>) -> Int32 {
    let alive: Int32 = 0;
    let i: Int32 = 0;
    while i < ArraySize(self.m_mikoshiGuards) {
      let rec: ref<EdgerunnersWaveEnemy> = self.m_mikoshiGuards[i];
      if IsDefined(rec) && IsDefined(rec.puppet) && !rec.puppet.IsDead() && !ScriptedPuppet.IsDefeated(rec.puppet) {
        alive += 1;
      }
      i += 1;
    }
    return alive;
  }

  public static func ClearMikoshiObjectivePin(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(self.GetGameInstance());
    if self.m_hasMikoshiObjectiveMappin {
      if IsDefined(ms) {
        ms.UnregisterMappin(self.m_mikoshiObjectiveMappinID);
      }
      self.m_hasMikoshiObjectiveMappin = false;
    }
    if self.m_hasMikoshiDoorPin {
      if IsDefined(ms) {
        ms.UnregisterMappin(self.m_mikoshiDoorPinID);
      }
      self.m_hasMikoshiDoorPin = false;
    }
    if self.m_hasMikoshiVanPin {
      if IsDefined(ms) {
        ms.UnregisterMappin(self.m_mikoshiVanPinID);
      }
      self.m_hasMikoshiVanPin = false;
    }
    self.m_mikoshiObjectiveMappinMode = 0;
  }

  public static func EnsureMikoshiObjectivePin(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, mode: Int32) -> Void {
    if mode == 1 && self.m_hasMikoshiDoorPin && self.m_hasMikoshiVanPin && self.m_mikoshiObjectiveMappinMode == 1 {
      return;
    }
    if mode != 1 && self.m_hasMikoshiObjectiveMappin && self.m_mikoshiObjectiveMappinMode == mode {
      return;
    }
    EdgerunnersEncounterMotelAndEndgame.ClearMikoshiObjectivePin(self);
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
      self.m_mikoshiDoorPinID = ms.RegisterMappin(doorData, doorPos);
      self.m_hasMikoshiDoorPin = true;

      let vanData: MappinData;
      vanData.mappinType = t"Mappins.DefaultStaticMappin";
      vanData.variant = gamedataMappinVariant.DefaultQuestVariant;
      vanData.visibleThroughWalls = true;
      vanData.scriptData = EdgerunnersWorldPinData.Create("ARASAKA VAN — ESCAPE", false, false, true);
      let vanPos: Vector4 = EdgerunnersConfig.MikoshiEscapeVanPosition();
      vanPos.Z += 1.5;
      self.m_mikoshiVanPinID = ms.RegisterMappin(vanData, vanPos);
      self.m_hasMikoshiVanPin = true;
      self.m_mikoshiObjectiveMappinMode = 1;
      return;
    }
    let data: MappinData;
    data.mappinType = t"Mappins.DefaultStaticMappin";
    data.variant = gamedataMappinVariant.DefaultQuestVariant;
    data.visibleThroughWalls = true;
    data.scriptData = EdgerunnersWorldPinData.Create("ESCAPE ARASAKA TOWER", false, false, true);
    let targetPos: Vector4 = EdgerunnersConfig.ArasakaFrontDoorPinPosition();
    targetPos.Z += 1.5;
    self.m_mikoshiObjectiveMappinID = ms.RegisterMappin(data, targetPos);
    self.m_hasMikoshiObjectiveMappin = true;
    self.m_mikoshiObjectiveMappinMode = mode;
  }

  public static func EnsureMikoshiCombatUnlocked(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, player: ref<GameObject>, force: Bool) -> Void {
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

  public static func UpdateMikoshiEscapePromptsAndPins(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, vPos: Vector4) -> Void {
    EdgerunnersEncounterMotelAndEndgame.EnsureMikoshiObjectivePin(self, gi, 1);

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
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207606);
      EdgerunnersEncounterMotelAndEndgame.ShowMikoshiDoorEscapePrompt(self);
    } else if inVan {
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207605);
      EdgerunnersEncounterMotelAndEndgame.ShowMikoshiVanEscapePrompt(self);
    } else {
      if outDoor {
        EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207605);
      }
      if outVan {
        EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207606);
      }
    }
  }

  public static func TickMikoshiFirstEscape(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, qs: ref<QuestsSystem>, player: ref<GameObject>, phase: Int32) -> Void {
    if !IsDefined(player) || !IsDefined(qs) {
      return;
    }
    if self.m_mikoshiVanEscapePending {
      return;
    }
    let vPos: Vector4 = player.GetWorldPosition();
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);

    if phase == 2 {
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207604);
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207605);
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207606);
      let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
      if self.m_firstEscapeSettleStartSimTime < 0.0 {
        self.m_firstEscapeSettleStartSimTime = now;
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
      if !hitFloor && (now - self.m_firstEscapeSettleStartSimTime) < 2.0 {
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
      EdgerunnersEncounterMotelAndEndgame.EnsureMikoshiCombatUnlocked(self, gi, player, true);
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

      EdgerunnersEncounterMotelAndEndgame.ForceOpenMikoshiReturnDoors(self, gi);
      EdgerunnersEncounterMotelAndEndgame.CleanupMikoshiGuardsEncounter(self);
      self.m_firstEscapeNestWaveSpawned = true;
      self.m_mikoshiGuardsAggroed = true;
      self.m_mikoshiGuardCombatRefreshTicks = 0;
      EdgerunnersEncounterMotelAndEndgame.SpawnMikoshiNestCounterWave(self, gi, false);

      let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
      if IsDefined(stateSys) {
        stateSys.SyncPostMikoshiJohnnySuppression();
      }

      self.m_firstEscapeSettleStartSimTime = -1.0;
      // Setting FirstEscapePhase = 3 unblocks Patch K Barrier #1 -> fade-in + checkpoint!
      qs.SetFact(EdgerunnersFacts.FirstEscapePhase(), 3);
      if IsDefined(fb) {
        fb.ShowWarningBanner("ARASAKA TOWER LOCKDOWN — Fight to the Service Exit or Arasaka Van!", 5.0, SimpleMessageType.Neutral, false);
      }
      FTLog(s"[Edgerunners2076] 1st-run Mikoshi fight-out Phase 2 -> 3 (hitFloor=\(hitFloor), z=\(targetZ)).");
      return;
    }

    if phase == 3 {
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207604);
      EdgerunnersEncounterMotelAndEndgame.EnsureMikoshiCombatUnlocked(self, gi, player, false);
      if !self.m_firstEscapeNestWaveSpawned {
        EdgerunnersEncounterMotelAndEndgame.ForceOpenMikoshiReturnDoors(self, gi);
        self.m_firstEscapeNestWaveSpawned = true;
        self.m_mikoshiGuardsAggroed = true;
        self.m_mikoshiGuardCombatRefreshTicks = 0;
        EdgerunnersEncounterMotelAndEndgame.SpawnMikoshiNestCounterWave(self, gi, false);
      }
      EdgerunnersEncounterMotelAndEndgame.TickMikoshiGuardAggro(self, gi, player, vPos);
      EdgerunnersEncounterMotelAndEndgame.UpdateMikoshiEscapePromptsAndPins(self, gi, vPos);
      return;
    }

    if phase == 4 {
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207604);
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207605);
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207606);
      EdgerunnersEncounterMotelAndEndgame.EnsureMikoshiCombatUnlocked(self, gi, player, false);
      EdgerunnersEncounterMotelAndEndgame.EnsureMikoshiObjectivePin(self, gi, 2);
      if !self.m_firstEscapeLobbyWaveSpawned {
        self.m_firstEscapeLobbyWaveSpawned = true;
        self.m_mikoshiGuardsAggroed = true;
        self.m_mikoshiGuardCombatRefreshTicks = 0;
        EdgerunnersEncounterMotelAndEndgame.SpawnMikoshiLobbyAmbushWave(self, gi, false);
      }
      EdgerunnersEncounterMotelAndEndgame.TickMikoshiGuardAggro(self, gi, player, vPos);

      if EdgerunnersConfig.IsInsideArasakaFrontDoorExitZone(vPos) {
        qs.SetFact(EdgerunnersFacts.FirstEscapePhase(), 5);
        self.m_mikoshiDoorReentryLocked = true;
        EdgerunnersEncounterMotelAndEndgame.ClearMikoshiObjectivePin(self);
        EdgerunnersEncounterMotelAndEndgame.StopMikoshiMusicIfPlaying(self, gi);
        if IsDefined(fb) {
          fb.StartMikoshiSurfaceWhiteFlash();
        } else {
          EdgerunnersEncounterMotelAndEndgame.FinalizeMikoshiFirstSurfaceFlash(self);
        }
        FTLog("[Edgerunners2076] 1st-run Mikoshi fight-out reached front doors -> Phase 5 (white flash started).");
      }
      return;
    }

    if phase == 5 {
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207604);
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207605);
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207606);
      EdgerunnersEncounterMotelAndEndgame.ClearMikoshiObjectivePin(self);
      return;
    }
  }

  public static func FinalizeMikoshiFirstSurfaceFlash(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if !IsDefined(qs) || qs.GetFact(EdgerunnersFacts.FirstEscapePhase()) != 5 {
      return;
    }
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207604);
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207605);
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207606);
    EdgerunnersEncounterMotelAndEndgame.ClearMikoshiObjectivePin(self);
    EdgerunnersEncounterMotelAndEndgame.CleanupMikoshiGuardsEncounter(self);
    EdgerunnersEncounterMotelAndEndgame.StopMikoshiMusicIfPlaying(self, gi);
    self.m_firstEscapeNestWaveSpawned = false;
    self.m_firstEscapeLobbyWaveSpawned = false;
    self.m_mikoshiVanEscapePending = false;
    self.m_mikoshiVanMounted = false;

    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if IsDefined(player) {
      if IsDefined(fb) {
        fb.ForceUnmountPlayerFromVehicleIfMounted(player);
      }
      EdgerunnersEncounterMotelAndEndgame.EnsureMikoshiCombatUnlocked(self, gi, player, true);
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

  public static func TickMikoshiRepeatRaid(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, qs: ref<QuestsSystem>, player: ref<GameObject>) -> Void {
    if !IsDefined(player) || !IsDefined(qs) {
      return;
    }
    if self.m_mikoshiVanEscapePending {
      return;
    }
    let raidPhase: Int32 = qs.GetFact(EdgerunnersFacts.MikoshiRaidPhase());
    let inNest: Bool = EdgerunnersEncounterMotelAndEndgame.IsPlayerInArasakaTowerNest(self, gi);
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
        EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207604);
        EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207605);
        EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207606);
        EdgerunnersEncounterMotelAndEndgame.ClearMikoshiObjectivePin(self);
        if self.m_mikoshiGuardsSpawnedThisVisit
          || ArraySize(self.m_pendingMikoshiGuardRequests) > 0
          || ArraySize(self.m_mikoshiGuards) > 0 {
          EdgerunnersEncounterMotelAndEndgame.CleanupMikoshiGuardsEncounter(self);
        }
        return;
      }
    }

    // Phases 1..3 live in Arasaka Tower Nest; Phase 4 is explicitly exempt (Lobby Ambush).
    if raidPhase >= 1 && raidPhase <= 3 && !inNest {
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207604);
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207605);
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207606);
      EdgerunnersEncounterMotelAndEndgame.ClearMikoshiObjectivePin(self);
      if self.m_mikoshiGuardsSpawnedThisVisit
        || ArraySize(self.m_pendingMikoshiGuardRequests) > 0
        || ArraySize(self.m_mikoshiGuards) > 0 {
        EdgerunnersEncounterMotelAndEndgame.CleanupMikoshiGuardsEncounter(self);
      }
      return;
    }

    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    EdgerunnersEncounterMotelAndEndgame.EnsureMikoshiCombatUnlocked(self, gi, player, false);

    if raidPhase == 1 {
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207604);
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207605);
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207606);
      EdgerunnersEncounterMotelAndEndgame.ClearMikoshiObjectivePin(self);

      // Door lock state machine with soft-lock guard: lock Mikoshi door ONLY when V is west of the door (X <= -1322.12).
      if vPos.X <= -1322.12 {
        EdgerunnersEncounterMotelAndEndgame.TryForceLockDoorByNodeRef(self, gi, "#q116_dvc_mikoshi_room_door");
      }

      let totalWaves: Int32 = EdgerunnersConfig.MikoshiRaidTotalWaves();
      if !self.m_mikoshiGuardsSpawnedThisVisit {
        if EdgerunnersEncounterMotelAndEndgame.SpawnMikoshiRepeatWave(self, gi, 1) {
          self.m_mikoshiGuardsSpawnedThisVisit = true;
          self.m_mikoshiRaidWaveIndex = 1;
          self.m_mikoshiGuardsAggroed = false;
          if IsDefined(fb) {
            fb.ShowWarningBanner(s"ARASAKA SECURITY LOCKDOWN — Wave 1/\(totalWaves)", 4.0, SimpleMessageType.Neutral, false);
          }
        }
        return;
      }

      EdgerunnersEncounterMotelAndEndgame.TickMikoshiGuardAggro(self, gi, player, vPos);

      if ArraySize(self.m_pendingMikoshiGuardRequests) == 0 && EdgerunnersEncounterMotelAndEndgame.CountLivingMikoshiGuards(self) == 0 {
        if self.m_mikoshiRaidWaveIndex < totalWaves {
          let nextWave: Int32 = self.m_mikoshiRaidWaveIndex + 1;
          ArrayClear(self.m_mikoshiGuards);
          self.m_mikoshiGuardsAggroed = true;
          self.m_mikoshiGuardCombatRefreshTicks = 0;
          if EdgerunnersEncounterMotelAndEndgame.SpawnMikoshiRepeatWave(self, gi, nextWave) {
            self.m_mikoshiRaidWaveIndex = nextWave;
            if IsDefined(fb) {
              fb.ShowWarningBanner(s"ARASAKA REINFORCEMENTS — Wave \(self.m_mikoshiRaidWaveIndex)/\(totalWaves)", 4.0, SimpleMessageType.Neutral, false);
            }
          }
        } else {
          qs.SetFact(EdgerunnersFacts.MikoshiRaidPhase(), 2);
          EdgerunnersEncounterMotelAndEndgame.TryForceOpenDoorByNodeRef(self, gi, "#q116_dvc_mikoshi_room_door");
          if IsDefined(fb) {
            fb.ShowWarningBanner("SMASHER'S HALL CLEARED — Jack in to the Mikoshi Access Point", 5.0, SimpleMessageType.Neutral, false);
          }
          FTLog(s"[Edgerunners2076] Repeat Raid Phase 1 complete (\(totalWaves) waves cleared) -> Phase 2.");
        }
      }
      return;
    }

    if raidPhase == 2 {
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207605);
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207606);
      EdgerunnersEncounterMotelAndEndgame.ClearMikoshiObjectivePin(self);
      let termPos: Vector4 = EdgerunnersConfig.MikoshiTerminalPosition();
      let distTerm: Float = Vector4.Distance2D(vPos, termPos);
      if distTerm <= 4.5 {
        EdgerunnersEncounterMotelAndEndgame.ShowMikoshiTerminalPrompt(self);
      } else if distTerm > 5.5 {
        EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207604);
      }
      return;
    }

    if raidPhase == 3 {
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207604);
      if !self.m_mikoshiRaidNestWaveSpawned {
        self.m_mikoshiRaidNestWaveSpawned = true;
        self.m_mikoshiGuardsAggroed = true;
        self.m_mikoshiGuardCombatRefreshTicks = 0;
        EdgerunnersEncounterMotelAndEndgame.SpawnMikoshiNestCounterWave(self, gi, true);
      }
      EdgerunnersEncounterMotelAndEndgame.TickMikoshiGuardAggro(self, gi, player, vPos);
      EdgerunnersEncounterMotelAndEndgame.UpdateMikoshiEscapePromptsAndPins(self, gi, vPos);
      return;
    }

    if raidPhase == 4 {
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207604);
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207605);
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207606);
      EdgerunnersEncounterMotelAndEndgame.EnsureMikoshiObjectivePin(self, gi, 2);
      if !self.m_mikoshiRaidLobbyWaveSpawned {
        self.m_mikoshiRaidLobbyWaveSpawned = true;
        self.m_mikoshiGuardsAggroed = true;
        self.m_mikoshiGuardCombatRefreshTicks = 0;
        EdgerunnersEncounterMotelAndEndgame.SpawnMikoshiLobbyAmbushWave(self, gi, true);
      }
      EdgerunnersEncounterMotelAndEndgame.TickMikoshiGuardAggro(self, gi, player, vPos);

      if EdgerunnersConfig.IsInsideArasakaFrontDoorExitZone(vPos) {
        EdgerunnersEncounterMotelAndEndgame.CompleteMikoshiRepeatRaidExtraction(self, gi, qs, player);
      }
      return;
    }
  }

  public static func ShowMikoshiTerminalPrompt(self: ref<EdgerunnersEncounterSystem>) -> Void {
    if EdgerunnersEncounterJournalAndDebug.IsCustomDialogLiveOnBlackboard(self, 207604) {
      return;
    }
    let c0: ListChoiceData;
    c0.inputActionName = n"None";
    c0.localizedName = "Jack In — Steal Arasaka Black-Op Data";
    ChoiceTypeWrapper.SetType(c0.type, gameinteractionsChoiceType.QuestImportant);
    let choices: array<ListChoiceData>;
    ArrayPush(choices, c0);
    EdgerunnersEncounterJournalAndDebug.ShowScrollableDialogHub(self, 207604, "Mikoshi Access Point", choices, 0);
  }

  public static func ShowMikoshiDoorEscapePrompt(self: ref<EdgerunnersEncounterSystem>) -> Void {
    if EdgerunnersEncounterJournalAndDebug.IsCustomDialogLiveOnBlackboard(self, 207605) {
      return;
    }
    let c0: ListChoiceData;
    c0.inputActionName = n"None";
    c0.localizedName = "Take Service Exit Outside";
    ChoiceTypeWrapper.SetType(c0.type, gameinteractionsChoiceType.QuestImportant);
    let choices: array<ListChoiceData>;
    ArrayPush(choices, c0);
    EdgerunnersEncounterJournalAndDebug.ShowScrollableDialogHub(self, 207605, "Service Exit", choices, 0);
  }

  public static func ShowMikoshiVanEscapePrompt(self: ref<EdgerunnersEncounterSystem>) -> Void {
    if EdgerunnersEncounterJournalAndDebug.IsCustomDialogLiveOnBlackboard(self, 207606) {
      return;
    }
    let c0: ListChoiceData;
    c0.inputActionName = n"None";
    c0.localizedName = "Escape via Arasaka Van";
    ChoiceTypeWrapper.SetType(c0.type, gameinteractionsChoiceType.QuestImportant);
    let choices: array<ListChoiceData>;
    ArrayPush(choices, c0);
    EdgerunnersEncounterJournalAndDebug.ShowScrollableDialogHub(self, 207606, "Arasaka Van", choices, 0);
  }

  public static func ShowMikoshiChoicePrompt(self: ref<EdgerunnersEncounterSystem>) -> Void {
    if EdgerunnersEncounterJournalAndDebug.IsCustomDialogLiveOnBlackboard(self, 207608) {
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
    EdgerunnersEncounterJournalAndDebug.ShowScrollableDialogHub(self, 207608, "Mikoshi", choices, 0);
  }

  public static func HandleMikoshiChoiceSelection(self: ref<EdgerunnersEncounterSystem>, selIdx: Int32) -> Void {
    if selIdx < 0 || selIdx > 2 {
      return;
    }
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207608);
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
    EdgerunnersEncounterMotelAndEndgame.EnsureMikoshiCombatUnlocked(self, gi, player, true);
    if IsDefined(fb) {
      fb.RestoreFullHudVisibility(gi, true);
      fb.RefillPlayerAmmoTo9999(player);
    }

    EdgerunnersEncounterMotelAndEndgame.ForceOpenMikoshiReturnDoors(self, gi);
    EdgerunnersEncounterMotelAndEndgame.CleanupMikoshiGuardsEncounter(self);
    self.m_firstEscapeNestWaveSpawned = true;
    self.m_mikoshiGuardsAggroed = true;
    self.m_mikoshiGuardCombatRefreshTicks = 0;
    EdgerunnersEncounterMotelAndEndgame.SpawnMikoshiNestCounterWave(self, gi, false);
    EdgerunnersEncounterMotelAndEndgame.EnsureMikoshiObjectivePin(self, gi, 1);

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

  public static func HandleMikoshiTerminalChoice(self: ref<EdgerunnersEncounterSystem>, selIdx: Int32) -> Void {
    if selIdx != 0 {
      return;
    }
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207604);
    if !IsDefined(qs) || qs.GetFact(EdgerunnersFacts.MikoshiRaidPhase()) != 2 {
      return;
    }
    qs.SetFact(EdgerunnersFacts.MikoshiRaidPhase(), 3);
    EdgerunnersEncounterMotelAndEndgame.ForceOpenMikoshiReturnDoors(self, gi);

    ArrayClear(self.m_mikoshiGuards);
    self.m_mikoshiRaidNestWaveSpawned = true;
    self.m_mikoshiGuardsAggroed = true;
    self.m_mikoshiGuardCombatRefreshTicks = 0;
    EdgerunnersEncounterMotelAndEndgame.SpawnMikoshiNestCounterWave(self, gi, true);
    EdgerunnersEncounterMotelAndEndgame.EnsureMikoshiObjectivePin(self, gi, 1);

    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if IsDefined(fb) {
      fb.ShowWarningBanner("BLACK-OP DATA STOLEN — Fight to the Service Exit or Arasaka Van!", 5.0, SimpleMessageType.Neutral, false);
    }
    FTLog("[Edgerunners2076] Mikoshi Access Point jack-in complete -> Phase 3 (Nest counter-assault spawned).");
  }

  public static func TriggerMikoshiFirstPlaythroughEnding(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, qs: ref<QuestsSystem>, player: ref<GameObject>) -> Void {
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207604);
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207605);
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207606);
    EdgerunnersEncounterMotelAndEndgame.ClearMikoshiObjectivePin(self);
    EdgerunnersEncounterMotelAndEndgame.CleanupMikoshiGuardsEncounter(self);
    EdgerunnersEncounterMotelAndEndgame.EnsureMikoshiCombatUnlocked(self, gi, player, true);
    EdgerunnersEncounterMotelAndEndgame.StopMikoshiMusicIfPlaying(self, gi);
    qs.SetFact(EdgerunnersFacts.FirstEscapePhase(), 5);
    self.m_mikoshiDoorReentryLocked = true;
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if IsDefined(fb) {
      fb.StartMikoshiSurfaceWhiteFlash();
    } else {
      EdgerunnersEncounterMotelAndEndgame.FinalizeMikoshiFirstSurfaceFlash(self);
    }
    FTLog("[Edgerunners2076] TriggerMikoshiFirstPlaythroughEnding: 1st-run exit chosen -> Phase 5 white flash straight to ending sequence.");
  }

  public static func HandleMikoshiDoorEscapeChoice(self: ref<EdgerunnersEncounterSystem>, selIdx: Int32) -> Void {
    if selIdx != 0 {
      return;
    }
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207604);
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207605);
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207606);
    if !IsDefined(qs) || !IsDefined(player) {
      return;
    }
    let isFirstEscape: Bool = qs.GetFact(EdgerunnersFacts.FirstEscapePhase()) == 3 && qs.GetFact(EdgerunnersFacts.MikoshiFirstDone()) == 0;
    let isRepeatRaid: Bool = qs.GetFact(EdgerunnersFacts.MikoshiRaidPhase()) == 3;
    if !isFirstEscape && !isRepeatRaid {
      return;
    }
    if isFirstEscape {
      EdgerunnersEncounterMotelAndEndgame.TriggerMikoshiFirstPlaythroughEnding(self, gi, qs, player);
      return;
    }

    EdgerunnersEncounterMotelAndEndgame.ClearMikoshiObjectivePin(self);
    EdgerunnersEncounterMotelAndEndgame.CleanupMikoshiGuardsEncounter(self);
    EdgerunnersEncounterMotelAndEndgame.EnsureMikoshiCombatUnlocked(self, gi, player, true);

    let alleyPos: Vector4 = EdgerunnersConfig.ArasakaTowerSideAlleyExitPosition();
    let alleyYaw: Float = EdgerunnersConfig.ArasakaTowerSideAlleyExitYaw();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    if IsDefined(castSys) {
      castSys.TeleportToGroundSafe(alleyPos.X, alleyPos.Y, alleyPos.Z, alleyYaw);
    }

    qs.SetFact(EdgerunnersFacts.MikoshiRaidPhase(), 4);
    EdgerunnersEncounterMotelAndEndgame.CompleteMikoshiRepeatRaidExtraction(self, gi, qs, player);
    FTLog(s"[Edgerunners2076] Service Exit -> outdoor east side-alley TeleportToGroundSafe(\(alleyPos.X), \(alleyPos.Y), \(alleyPos.Z)); repeat raid completed & op55n1 respawned.");
  }

  public static func HandleMikoshiVanEscapeChoice(self: ref<EdgerunnersEncounterSystem>, selIdx: Int32) -> Void {
    if selIdx != 0 {
      return;
    }
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207604);
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207605);
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207606);
    if !IsDefined(qs) || !IsDefined(player) {
      return;
    }
    let isFirstEscape: Bool = qs.GetFact(EdgerunnersFacts.FirstEscapePhase()) == 3 && qs.GetFact(EdgerunnersFacts.MikoshiFirstDone()) == 0;
    let isRepeatRaid: Bool = qs.GetFact(EdgerunnersFacts.MikoshiRaidPhase()) == 3;
    if !isFirstEscape && !isRepeatRaid {
      return;
    }
    if isFirstEscape {
      EdgerunnersEncounterMotelAndEndgame.TriggerMikoshiFirstPlaythroughEnding(self, gi, qs, player);
      return;
    }

    EdgerunnersEncounterMotelAndEndgame.ClearMikoshiObjectivePin(self);
    EdgerunnersEncounterMotelAndEndgame.CleanupMikoshiGuardsEncounter(self);
    EdgerunnersEncounterMotelAndEndgame.EnsureMikoshiCombatUnlocked(self, gi, player, true);

    let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    self.m_mikoshiVanEscapePending = true;
    self.m_mikoshiVanIsFirstRun = false;
    self.m_mikoshiVanMounted = false;
    self.m_mikoshiVanWaitStartSimTime = now;
    self.m_mikoshiVanMountedStartSimTime = 0.0;

    let vanPos: Vector4 = EdgerunnersConfig.ArasakaTowerFrontVanPosition();
    let vanYaw: Float = EdgerunnersConfig.ArasakaTowerFrontVanYaw();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    if IsDefined(castSys) {
      castSys.TeleportToGroundSafe(vanPos.X, vanPos.Y, vanPos.Z, vanYaw);
    }

    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    if IsDefined(pss) {
      EdgerunnersEncounterStage1.ArmRevengePreventionSpawnIfNeeded(self, pss, now);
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
        self.m_mikoshiVanRequestID = reqID;
        FTLog(s"[Edgerunners2076] HandleMikoshiVanEscapeChoice: RequestChaseVehicle issued (reqID=\(reqID)).");
      }
    }

    EdgerunnersEncounterJournalAndDebug.EnsureMonitorRunning(self);
  }

  public static func TickMikoshiVanEscape(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, qs: ref<QuestsSystem>, player: ref<GameObject>) -> Void {
    if !self.m_mikoshiVanEscapePending || !IsDefined(qs) || !IsDefined(player) {
      return;
    }
    let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    if !self.m_mikoshiVanMounted && (now - self.m_mikoshiVanWaitStartSimTime) >= 5.0 {
      FTLog("[Edgerunners2076] TickMikoshiVanEscape: 5.0s fail-safe timeout reached -> finalizing repeat raid extraction cleanly.");
      self.m_mikoshiVanEscapePending = false;
      self.m_mikoshiVanRequestID = 0u;
      qs.SetFact(EdgerunnersFacts.MikoshiRaidPhase(), 4);
      EdgerunnersEncounterMotelAndEndgame.CompleteMikoshiRepeatRaidExtraction(self, gi, qs, player);
    }
  }

  public static func TryHandleMikoshiVanSpawnFinished(self: ref<EdgerunnersEncounterSystem>, requestResult: SpawnRequestResult) -> Bool {
    if self.m_mikoshiVanRequestID == 0u || requestResult.requestID != self.m_mikoshiVanRequestID {
      return false;
    }
    self.m_mikoshiVanRequestID = 0u;
    if !requestResult.success || ArraySize(requestResult.spawnedObjects) == 0 {
      return true;
    }
    let gi: GameInstance = self.GetGameInstance();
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
    if !self.m_mikoshiVanEscapePending {
      if IsDefined(pss) {
        pss.RequestDespawnVehicleAndPassengers(spawnedVeh);
      }
      return true;
    }

    self.m_mikoshiVan = spawnedVeh;
    self.m_mikoshiVanID = spawnedVeh.GetEntityID();
    if IsDefined(pss) {
      pss.InterruptAllActionAndCommands(spawnedVeh);
    }

    let vanPos: Vector4 = EdgerunnersConfig.ArasakaTowerFrontVanPosition();
    vanPos.Z = EdgerunnersEncounterJournalAndDebug.ProbeGroundZ(self, vanPos.X, vanPos.Y, vanPos.Z);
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

    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
    let mf: ref<IMountingFacility> = GameInstance.GetMountingFacility(gi);
    if IsDefined(player) && IsDefined(mf) && !VehicleComponent.IsMountedToVehicle(gi, player) {
      let driverSlot: MountingSlotId = VehicleComponent.GetDriverSlotID();
      let req: ref<MountingRequest> = new MountingRequest();
      let lowInfo: MountingInfo;
      lowInfo.childId = player.GetEntityID();
      lowInfo.parentId = self.m_mikoshiVanID;
      lowInfo.slotId.id = driverSlot.id;
      req.lowLevelMountingInfo = lowInfo;
      let md: ref<MountEventData> = new MountEventData();
      md.slotName = driverSlot.id;
      md.mountParentEntityId = self.m_mikoshiVanID;
      md.isInstant = true;
      md.ignoreHLS = true;
      req.mountData = md;
      mf.Mount(req);
    }

    self.m_mikoshiVanMounted = true;
    self.m_mikoshiVanMountedStartSimTime = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    FTLog(s"[Edgerunners2076] TryHandleMikoshiVanSpawnFinished: mounted V into Arasaka van driver seat at (\(vanPos.X), \(vanPos.Y), \(vanPos.Z)), isFirstRun=\(self.m_mikoshiVanIsFirstRun).");

    if !self.m_mikoshiVanIsFirstRun {
      let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
      self.m_mikoshiVanEscapePending = false;
      if IsDefined(qs) && IsDefined(player) {
        qs.SetFact(EdgerunnersFacts.MikoshiRaidPhase(), 4);
        EdgerunnersEncounterMotelAndEndgame.CompleteMikoshiRepeatRaidExtraction(self, gi, qs, player);
      }
    }
    return true;
  }

  public static func TryHandleMikoshiVanDespawn(self: ref<EdgerunnersEncounterSystem>, entityID: EntityID) -> Bool {
    if EntityID.IsDefined(self.m_mikoshiVanID) && Equals(entityID, self.m_mikoshiVanID) {
      let emptyID: EntityID;
      self.m_mikoshiVan = null;
      self.m_mikoshiVanID = emptyID;
      return true;
    }
    return false;
  }

  public static func ShouldSuppressMikoshiVanEarlyInit(self: ref<EdgerunnersEncounterSystem>, vehicleObject: ref<WheeledObject>) -> Bool {
    if !IsDefined(vehicleObject) {
      return false;
    }
    if EntityID.IsDefined(self.m_mikoshiVanID) && Equals(vehicleObject.GetEntityID(), self.m_mikoshiVanID) {
      return true;
    }
    return self.m_mikoshiVanRequestID != 0u
      && vehicleObject.GetRecordID() == EdgerunnersConfig.MikoshiEscapeVanVehicleRecord();
  }

  public static func RespawnNocturneOp55N1AfterRepeatRaid(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, qs: ref<QuestsSystem>, notify: Bool) -> Void {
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

  public static func CompleteMikoshiRepeatRaidExtraction(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, qs: ref<QuestsSystem>, player: ref<GameObject>) -> Void {
    if !IsDefined(qs) || !IsDefined(player) || qs.GetFact(EdgerunnersFacts.MikoshiRaidPhase()) < 4 {
      return;
    }
    // Idempotent latch + doorway re-entry hysteresis BEFORE awarding payout or cutting q115.
    qs.SetFact(EdgerunnersFacts.MikoshiRaidPhase(), 0);
    self.m_mikoshiDoorReentryLocked = true;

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

    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207604);
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207605);
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207606);
    EdgerunnersEncounterMotelAndEndgame.ClearMikoshiObjectivePin(self);
    EdgerunnersEncounterMotelAndEndgame.CleanupMikoshiGuardsEncounter(self);
    EdgerunnersEncounterMotelAndEndgame.StopMikoshiMusicIfPlaying(self, gi);

    // Trigger CR2W Patch A3 clean q115 cut & free-roam restore + belt-and-braces REDscript restore.
    qs.SetFact(EdgerunnersFacts.ReaperRaidExtractDone(), 1);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if IsDefined(fb) {
      fb.RestoreWorldAfterReaperRaidExtract();
      fb.ShowWarningBanner(s"ARASAKA DATA-HEIST COMPLETE (Raid #\(nextCount)) — +\(eddies) E$, +\(itemComps) Tier-5 Item & +\(qhComps) Tier-5 QH Components", 7.0, SimpleMessageType.Neutral, false);
    }
    EdgerunnersEncounterMotelAndEndgame.RespawnNocturneOp55N1AfterRepeatRaid(self, gi, qs, true);
    self.m_repeatRaidOp55n1SettlePending = true;
    EdgerunnersEncounterJournalAndDebug.EnsureMonitorRunning(self);
    FTLog(s"[Edgerunners2076] CompleteMikoshiRepeatRaidExtraction: raid #\(nextCount) paid eddies=\(eddies), itemComps=\(itemComps), qhComps=\(qhComps). Door re-entry latched; op55n1 respawn queued.");
  }

  public static func QueueMikoshiGuardSpawns(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, records: array<TweakDBID>, positions: array<Vector4>, faceDir: Vector4) -> Bool {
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
        ArrayPush(self.m_pendingMikoshiGuardRequests, pending);
        queued += 1;
      }
      i += 1;
    }
    return queued > 0;
  }

  public static func SpawnMikoshiRepeatWave(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, waveIdx: Int32) -> Bool {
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

    let ok: Bool = EdgerunnersEncounterMotelAndEndgame.QueueMikoshiGuardSpawns(self, gi, records, positions, faceDir);
    FTLog(s"[Edgerunners2076] SpawnMikoshiRepeatWave: wave=\(waveIdx), queued=\(ArraySize(records)), ok=\(ok).");
    return ok;
  }

  public static func SpawnMikoshiNestCounterWave(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, isRepeat: Bool) -> Bool {
    let records: array<TweakDBID>;
    let positions: array<Vector4>;
    let faceEast: Vector4 = Vector4(1.0, 0.0, 0.0, 0.0);

    // 1st-run escape = 12 main-floor units; Repeat raid = 16 main-floor units (Z=-26.65, 4 zone-representative ProbeIndoorGroundZ probes)
    // covering the initial Nest chokepoint, shared west corridor, Van branch, and Door branch.
    let zChoke: Float = EdgerunnersEncounterJournalAndDebug.ProbeIndoorGroundZ(self, -1415.0, 147.0, -26.65);
    let zWest: Float = EdgerunnersEncounterJournalAndDebug.ProbeIndoorGroundZ(self, -1446.0, 146.0, -26.65);
    let zVan: Float = EdgerunnersEncounterJournalAndDebug.ProbeIndoorGroundZ(self, -1472.0, 155.0, -26.65);
    let zDoor: Float = EdgerunnersEncounterJournalAndDebug.ProbeIndoorGroundZ(self, -1463.0, 116.0, -26.65);

    // 1) Initial Nest chokepoint (X = -1412..-1428)
    ArrayPush(records, t"Character.Edgerunners2076_MikoshiHeavy_Terminator");
    ArrayPush(positions, Vector4(-1412.0, 147.0, zChoke, 1.0));
    ArrayPush(records, t"Character.Edgerunners2076_MikoshiNinja_Mantis");
    ArrayPush(positions, Vector4(-1415.0, 143.0, zChoke, 1.0));
    ArrayPush(records, t"Character.Edgerunners2076_MikoshiNetrunner_Ma");
    ArrayPush(positions, Vector4(-1420.0, 150.0, zChoke, 1.0));

    // 2) Shared west corridor (X = -1436..-1452)
    ArrayPush(records, t"Character.Edgerunners2076_MikoshiHeavy_HMG");
    ArrayPush(positions, Vector4(-1438.0, 146.0, zWest, 1.0));
    ArrayPush(records, t"Character.Edgerunners2076_MikoshiNinja_Mantis");
    ArrayPush(positions, Vector4(-1446.0, 150.0, zWest, 1.0));
    ArrayPush(records, t"Character.Edgerunners2076_MikoshiNetrunner_Ma");
    ArrayPush(positions, Vector4(-1452.0, 142.0, zWest, 1.0));

    // 3) Van branch (X = -1462..-1480, Y = 150..158)
    ArrayPush(records, t"Character.Edgerunners2076_MikoshiHeavy_Terminator");
    ArrayPush(positions, Vector4(-1464.0, 152.0, zVan, 1.0));
    ArrayPush(records, t"Character.Edgerunners2076_MikoshiNinja_Katana");
    ArrayPush(positions, Vector4(-1472.0, 155.0, zVan, 1.0));
    ArrayPush(records, t"Character.Edgerunners2076_MikoshiHeavy_HMG");
    ArrayPush(positions, Vector4(-1478.0, 157.0, zVan, 1.0));

    // 4) Door branch (X = -1454..-1470, Y = 104..132)
    ArrayPush(records, t"Character.Edgerunners2076_MikoshiHeavy_Terminator");
    ArrayPush(positions, Vector4(-1456.0, 128.0, zDoor, 1.0));
    ArrayPush(records, t"Character.Edgerunners2076_MikoshiNinja_Mantis");
    ArrayPush(positions, Vector4(-1463.0, 116.0, zDoor, 1.0));
    ArrayPush(records, t"Character.Edgerunners2076_MikoshiNetrunner_Wa");
    ArrayPush(positions, Vector4(-1469.0, 106.0, zDoor, 1.0));

    if isRepeat {
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiHeavy_HMG");
      ArrayPush(positions, Vector4(-1424.0, 147.0, zChoke, 1.0));
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiNinja_Katana");
      ArrayPush(positions, Vector4(-1428.0, 144.0, zChoke, 1.0));
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiNetrunner_Wa");
      ArrayPush(positions, Vector4(-1475.0, 154.0, zVan, 1.0));
      ArrayPush(records, t"Character.Edgerunners2076_MikoshiHeavy_HMG");
      ArrayPush(positions, Vector4(-1466.0, 110.0, zDoor, 1.0));
    }

    let ok: Bool = EdgerunnersEncounterMotelAndEndgame.QueueMikoshiGuardSpawns(self, gi, records, positions, faceEast);
    FTLog(s"[Edgerunners2076] SpawnMikoshiNestCounterWave: isRepeat=\(isRepeat), queued=\(ArraySize(records)), ok=\(ok).");
    return ok;
  }

  public static func SpawnMikoshiLobbyAmbushWave(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, isRepeat: Bool) -> Bool {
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

    let ok: Bool = EdgerunnersEncounterMotelAndEndgame.QueueMikoshiGuardSpawns(self, gi, records, positions, faceNorth);
    FTLog(s"[Edgerunners2076] SpawnMikoshiLobbyAmbushWave: isRepeat=\(isRepeat), queued=\(ArraySize(records)), ok=\(ok).");
    return ok;
  }

  public static func SpawnMikoshiGuards(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance) -> Bool {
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
        ArrayPush(self.m_pendingMikoshiGuardRequests, pending);
      }
      i += 1;
    }

    FTLog(s"[Edgerunners2076] SpawnMikoshiGuards: queued \(ArraySize(self.m_pendingMikoshiGuardRequests)) elite Arasaka guards flanking Mikoshi entrance.");
    return ArraySize(self.m_pendingMikoshiGuardRequests) > 0;
  }

  public static func FindPendingMikoshiGuardIndex(self: ref<EdgerunnersEncounterSystem>, requestID: Uint32) -> Int32 {
    let i: Int32 = 0;
    while i < ArraySize(self.m_pendingMikoshiGuardRequests) {
      if IsDefined(self.m_pendingMikoshiGuardRequests[i]) && self.m_pendingMikoshiGuardRequests[i].requestID == requestID {
        return i;
      }
      i += 1;
    }
    return -1;
  }

  public static func TryHandleMikoshiGuardSpawnFinished(self: ref<EdgerunnersEncounterSystem>, requestResult: SpawnRequestResult) -> Bool {
    let idx: Int32 = EdgerunnersEncounterMotelAndEndgame.FindPendingMikoshiGuardIndex(self, requestResult.requestID);
    if idx < 0 {
      return false;
    }
    let pending: ref<EdgerunnersPendingWaveSpawn> = self.m_pendingMikoshiGuardRequests[idx];
    ArrayErase(self.m_pendingMikoshiGuardRequests, idx);
    if !requestResult.success {
      return true;
    }

    let gi: GameInstance = self.GetGameInstance();
    let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(gi);
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);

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
        ArrayPush(self.m_mikoshiGuards, rec);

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

        if self.m_mikoshiGuardsAggroed && IsDefined(player) {
          EdgerunnersEncounterMotelAndEndgame.AggroSingleMikoshiGuard(self, npc, player);
        }
      }
      i += 1;
    }
    return true;
  }

  public static func AggroSingleMikoshiGuard(self: ref<EdgerunnersEncounterSystem>, npc: ref<NPCPuppet>, player: ref<GameObject>) -> Void {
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

  public static func AggroAllMikoshiGuards(self: ref<EdgerunnersEncounterSystem>, player: ref<GameObject>) -> Void {
    if !IsDefined(player) {
      return;
    }
    let i: Int32 = 0;
    while i < ArraySize(self.m_mikoshiGuards) {
      let rec: ref<EdgerunnersWaveEnemy> = self.m_mikoshiGuards[i];
      if IsDefined(rec) && IsDefined(rec.puppet) && !rec.puppet.IsDead() && !ScriptedPuppet.IsDefeated(rec.puppet) {
        EdgerunnersEncounterMotelAndEndgame.AggroSingleMikoshiGuard(self, rec.puppet, player);
      }
      i += 1;
    }
  }

  public static func CleanupMikoshiGuardsEncounter(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(self.GetGameInstance());
    let i: Int32 = 0;
    while i < ArraySize(self.m_pendingMikoshiGuardRequests) {
      if IsDefined(pss) && IsDefined(self.m_pendingMikoshiGuardRequests[i]) {
        pss.CancelSpawnRequest(self.m_pendingMikoshiGuardRequests[i].requestID);
      }
      i += 1;
    }
    ArrayClear(self.m_pendingMikoshiGuardRequests);

    let j: Int32 = 0;
    while j < ArraySize(self.m_mikoshiGuards) {
      let rec: ref<EdgerunnersWaveEnemy> = self.m_mikoshiGuards[j];
      if IsDefined(pss) && IsDefined(rec) && EntityID.IsDefined(rec.entityID)
        && IsDefined(rec.puppet) && !rec.puppet.IsDead() && !ScriptedPuppet.IsDefeated(rec.puppet) {
        pss.RequestDespawn(rec.entityID);
      }
      j += 1;
    }
    ArrayClear(self.m_mikoshiGuards);

    self.m_mikoshiGuardsSpawnedThisVisit = false;
    self.m_mikoshiGuardsAggroed = false;
    self.m_mikoshiGuardCombatRefreshTicks = 0;
    self.m_mikoshiRaidWaveIndex = 0;
    self.m_mikoshiRaidNestWaveSpawned = false;
    self.m_mikoshiRaidLobbyWaveSpawned = false;
  }

  public static func NeedsMikoshiDoorFallback(self: ref<EdgerunnersEncounterSystem>, qs: ref<QuestsSystem>) -> Bool {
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

  public static func ForceOpenMikoshiReturnDoors(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance) -> Void {
    EdgerunnersEncounterMotelAndEndgame.TryForceOpenDoorByNodeRef(self, gi, "#q116_dvc_mikoshi_room_door");
    EdgerunnersEncounterMotelAndEndgame.TryForceOpenDoorByNodeRef(self, gi, "#q116_dvc_smasher_lockdown_gate");
    EdgerunnersEncounterMotelAndEndgame.TryForceOpenDoorByNodeRef(self, gi, "#q116_dvc_smasher_lockdown_gate_002");
    EdgerunnersEncounterMotelAndEndgame.TryForceOpenDoorByNodeRef(self, gi, "#q116_dvc_gate_netrunner_basement_03");
    EdgerunnersEncounterMotelAndEndgame.TryForceOpenDoorByNodeRef(self, gi, "#q115_netrunner_nest_big_door_001");
  }

  public static func TryOpenMikoshiDoorsFallback(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, player: ref<GameObject>) -> Void {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if IsDefined(qs)
      && (qs.GetFact(EdgerunnersFacts.FirstEscapePhase()) == 3
        || qs.GetFact(EdgerunnersFacts.MikoshiRaidPhase()) >= 3) {
      EdgerunnersEncounterMotelAndEndgame.ForceOpenMikoshiReturnDoors(self, gi);
      return;
    }
    EdgerunnersEncounterMotelAndEndgame.TryForceOpenDoorByNodeRef(self, gi, "#q116_dvc_mikoshi_room_door");
  }

  public static func TryForceLockDoorByNodeRef(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, nodeRefStr: String) -> Void {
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

  public static func TryForceOpenDoorByNodeRef(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, nodeRefStr: String) -> Void {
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
    EdgerunnersEncounterMotelAndEndgame.ForceOpenDoorHard(self, gi, door, nodeRefStr);
  }

  public static func ForceOpenDoorHard(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, door: ref<Door>, label: String) -> Void {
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

  public static func IsNocturneQ115JournalActive(self: ref<EdgerunnersEncounterSystem>, qs: ref<QuestsSystem>) -> Bool {
    if !IsDefined(qs) {
      return false;
    }
    if qs.GetFact(n"q115_active") == 1 {
      return true;
    }
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(self.GetGameInstance());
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

  public static func EnsureStormArasakaObjectiveActive(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if !IsDefined(qs) || qs.GetFact(EdgerunnersFacts.NocturneDisabled()) != 0 || !EdgerunnersEncounterMotelAndEndgame.IsNocturneQ115JournalActive(self, qs) {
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

  public static func ArmEndgameChoiceAfterCompletion(self: ref<EdgerunnersEncounterSystem>, showCompletionToast: Bool) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    EdgerunnersEncounterJournalAndDebug.RestoreNocturneOp55N1(self);
    if IsDefined(qs) && qs.GetFact(EdgerunnersFacts.TriggerDirectReaper()) == 0 {
      qs.SetFact(EdgerunnersFacts.DevilTrapArmed(), 1);
      if EdgerunnersEncounterMotelAndEndgame.IsDirectReaperAvailable(self, qs) {
        EdgerunnersEncounterMotelAndEndgame.EnsureStormArasakaObjectiveActive(self);
      }
      EdgerunnersEncounterJournalAndDebug.EnsureMonitorRunning(self);
    }
    if showCompletionToast {
      let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
      if IsDefined(fb) {
        fb.ShowOnscreenMessage("Edgerunners 2076 — Completed", 5.5);
      }
    }
  }

  public static func IsEmbersTrapActive(self: ref<EdgerunnersEncounterSystem>, qs: ref<QuestsSystem>) -> Bool {
    return IsDefined(qs)
      && qs.GetFact(EdgerunnersFacts.CfgEmbersTrapOff()) == 0
      && qs.GetFact(EdgerunnersFacts.TriggerDirectReaper()) == 0
      && qs.GetFact(n"q115_done") == 0;
  }

  public static func TriggerEmbersElevatorTrap(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if !IsDefined(qs) || !EdgerunnersEncounterMotelAndEndgame.IsEmbersTrapActive(self, qs) || self.m_embersTrapTriggered {
      return;
    }
    self.m_embersTrapTriggered = true;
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
        if self.m_embersTraceStartDelayID != GetInvalidDelayID() {
          dsEmbers.CancelDelay(self.m_embersTraceStartDelayID);
        }
        self.m_embersTraceStartDelayID = dsEmbers.DelayCallback(
          EdgerunnersEncounterDelayCallback.Create(self, 6, 6),
          1.8,
          false
        );
      } else {
        fb.StartFaradayNetrunnerTraceSequence();
      }
    }
  }

  public static func NeedsDirectReaperRecovery(self: ref<EdgerunnersEncounterSystem>, qs: ref<QuestsSystem>) -> Bool {
    return IsDefined(qs)
      && qs.GetFact(EdgerunnersFacts.TriggerDirectReaper()) == 1
      && qs.GetFact(n"im_sorry_little_one") == 0
      && qs.GetFact(n"q115_done") == 0;
  }

  public static func IsDirectReaperAvailable(self: ref<EdgerunnersEncounterSystem>, qs: ref<QuestsSystem>) -> Bool {
    if !IsDefined(qs) {
      return false;
    }
    if qs.GetFact(EdgerunnersFacts.MikoshiRaidPhase()) >= 1
      || qs.GetFact(EdgerunnersFacts.FirstEscapePhase()) >= 1
      || qs.GetFact(EdgerunnersFacts.Q116CyberspaceActive()) >= 1 {
      return false;
    }
    let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(self.GetGameInstance()));
    if now - self.m_lastReaperLaunchSimTime < 10.0 {
      return false;
    }
    let triggerVal: Int32 = qs.GetFact(EdgerunnersFacts.TriggerDirectReaper());
    if triggerVal == 0
      || EdgerunnersEncounterMotelAndEndgame.NeedsDirectReaperRecovery(self, qs)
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

  public static func SendNativePhoneSms(self: ref<EdgerunnersEncounterSystem>, contactPath: String, convPath: String, msgPath: String) -> Bool {
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(self.GetGameInstance());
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

  public static func TriggerDirectReaperAssault(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if !IsDefined(qs) || !EdgerunnersEncounterMotelAndEndgame.IsDirectReaperAvailable(self, qs) {
      return;
    }
    // Backfill MikoshiFirstDone BEFORE resetting per-run facts on replay.
    EdgerunnersStateSystem.SyncMikoshiFirstDoneBackfill(qs);
    self.m_lastReaperLaunchSimTime = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    let fbReaperSnap: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    let playerReaperSnap: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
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
      EdgerunnersEncounterMotelAndEndgame.CleanupMikoshiGuardsEncounter(self);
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
      EdgerunnersEncounterJournalAndDebug.RestoreNocturneOp55N1(self);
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
        EdgerunnersEncounterJournalAndDebug.SetJournalObjectiveState(self, jm, "04c_arasaka_distraction", gameJournalEntryState.Succeeded, false);
      }
      let hanakoPath: String = "quests/meta/02_sickness/q115/02_meet_hanako";
      let hanakoEntry: wref<JournalEntry> = jm.GetEntryByString(hanakoPath, "gameJournalQuestObjective");
      if IsDefined(hanakoEntry) && Equals(jm.GetEntryState(hanakoEntry), gameJournalEntryState.Active) {
        jm.ChangeEntryState(hanakoPath, "gameJournalQuestObjective", gameJournalEntryState.Inactive, JournalNotifyOption.DoNotNotify);
      }
    }
    if EdgerunnersEncounterMotelAndEndgame.NeedsMikoshiMonitorActive(self, qs) {
      EdgerunnersEncounterJournalAndDebug.EnsureMonitorRunning(self);
    }
    FTLog(s"[Edgerunners2076] TriggerDirectReaperAssault: launched direct Arasaka Tower solo assault (isReplay=\(isReplay), smasherDefeated=\(qs.GetFact(EdgerunnersFacts.SmasherDefeated()))).");
  }

  public static func CancelFaradaySmsTimers(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(self.GetGameInstance());
    if self.m_falcoLooseEndsSmsDelayID != GetInvalidDelayID() {
      if IsDefined(ds) {
        ds.CancelCallback(self.m_falcoLooseEndsSmsDelayID);
      }
      self.m_falcoLooseEndsSmsDelayID = GetInvalidDelayID();
    }
  }

  public static func OnDavidDied(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(self.GetGameInstance());
    if IsDefined(qs)
      && (qs.GetFact(EdgerunnersFacts.HoneypotExposed()) == 1 || qs.GetFact(EdgerunnersFacts.KiwiBreachFailed()) == 1)
      && qs.GetFact(EdgerunnersFacts.FaradaySmsSent()) == 0 {
      EdgerunnersEncounterMotelAndEndgame.TriggerFaradayBlackmailSmsNow(self);
    }
    self.RefreshWorldProgressionWatches();
    EdgerunnersEncounterJournalAndDebug.EnsureMonitorRunning(self);
  }

  public static func OnDavidCountdownExpired(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    if self.m_actWaypointKind == 2 {
      EdgerunnersEncounterJournalAndDebug.UnregisterActWaypointMappin(self);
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
      if self.m_falcoLooseEndsSmsDelayID != GetInvalidDelayID() {
        ds.CancelCallback(self.m_falcoLooseEndsSmsDelayID);
      }
      self.m_falcoLooseEndsSmsDelayID = ds.DelayCallback(
        EdgerunnersEncounterDelayCallback.Create(self, 5),
        2.5,
        false
      );
    } else {
      EdgerunnersEncounterMotelAndEndgame.OnFalcoLooseEndsSmsTick(self);
    }
    self.RefreshWorldProgressionWatches();
    EdgerunnersEncounterJournalAndDebug.SyncEdgerunnersJournalStage(self);
    EdgerunnersEncounterJournalAndDebug.SyncHudTrackerIfChanged(self);
  }

  public static func OnFalcoLooseEndsSmsTick(self: ref<EdgerunnersEncounterSystem>) -> Void {
    self.m_falcoLooseEndsSmsDelayID = GetInvalidDelayID();
    if EdgerunnersEncounterMotelAndEndgame.SendNativePhoneSms(self, 
      "contacts/edgerunners_falco",
      "contacts/edgerunners_falco/falco_loose_ends",
      "contacts/edgerunners_falco/falco_loose_ends/msg_falco_david_lost"
    ) {
      FTLog("[Edgerunners2076] OnFalcoLooseEndsSmsTick: activated Falco loose-ends SMS.");
    }
  }

  public static func TriggerFaradayBlackmailSmsNow(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let gi: GameInstance = self.GetGameInstance();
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

  public static func OnFaradaySmsReplySelected(self: ref<EdgerunnersEncounterSystem>, replyId: String) -> Void {
    let gi: GameInstance = self.GetGameInstance();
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

  public static func ForceClosePhoneAndModalUI(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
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

  public static func IsTrackedReunionSuv(self: ref<EdgerunnersEncounterSystem>, vehID: EntityID) -> Bool {
    return EntityID.IsDefined(vehID)
      && EntityID.IsDefined(self.m_reunionSuvID)
      && Equals(vehID, self.m_reunionSuvID);
  }

  public static func ShouldSuppressReunionSuvEarlyInit(self: ref<EdgerunnersEncounterSystem>, vehicleObject: ref<WheeledObject>) -> Bool {
    if !IsDefined(vehicleObject) {
      return false;
    }
    if EdgerunnersEncounterMotelAndEndgame.IsTrackedReunionSuv(self, vehicleObject.GetEntityID()) {
      return true;
    }
    return self.m_reunionSuvRequestID != 0u
      && vehicleObject.GetRecordID() == EdgerunnersConfig.GetawaySuvRecordID();
  }

  public static func OnReunionSuvDestroyed(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(self.GetGameInstance());
    if IsDefined(qs) {
      qs.SetFact(EdgerunnersFacts.GetawaySuvDestroyed(), 1);
    }
    FTLog("[Edgerunners2076] OnReunionSuvDestroyed: parked Sunset Motel getaway SUV destroyed -> latched edgerunners_getaway_suv_destroyed = 1.");
  }

  public static func GetReunionCrewSlotPosition(self: ref<EdgerunnersEncounterSystem>, role: EdgerunnersCastRole) -> Vector4 {
    // Semicircular social positions facing Panam's spot (1633.0, -779.0, 50.0).
    if Equals(role, EdgerunnersCastRole.Falco) {
      return EdgerunnersEncounterJournalAndDebug.MakeGroundPos(self, 1628.8, -778.8, 50.0);
    }
    if Equals(role, EdgerunnersCastRole.Lucy) {
      return EdgerunnersEncounterJournalAndDebug.MakeGroundPos(self, 1629.5, -776.2, 50.0);
    }
    if Equals(role, EdgerunnersCastRole.David) {
      return EdgerunnersEncounterJournalAndDebug.MakeGroundPos(self, 1631.4, -774.6, 50.0);
    }
    if Equals(role, EdgerunnersCastRole.Rebecca) {
      return EdgerunnersEncounterJournalAndDebug.MakeGroundPos(self, 1633.8, -773.8, 50.0);
    }
    return EdgerunnersEncounterJournalAndDebug.MakeGroundPos(self, 1630.0, -776.0, 50.0);
  }

  public static func SpawnReunionParkedSuv(self: ref<EdgerunnersEncounterSystem>) -> Void {
    if self.m_reunionSuvRequestID != 0u || (IsDefined(self.m_reunionSuv) && !self.m_reunionSuv.IsDestroyed()) {
      return;
    }
    let gi: GameInstance = self.GetGameInstance();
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
      self.m_reunionSuvRequestID = reqID;
      FTLog(s"[Edgerunners2076] SpawnReunionParkedSuv: RequestChaseVehicle issued (reqID=\(reqID)).");
    }
  }

  public static func TryHandleReunionSuvSpawnFinished(self: ref<EdgerunnersEncounterSystem>, requestResult: SpawnRequestResult) -> Bool {
    if self.m_reunionSuvRequestID == 0u || requestResult.requestID != self.m_reunionSuvRequestID {
      return false;
    }
    self.m_reunionSuvRequestID = 0u;
    if !requestResult.success || ArraySize(requestResult.spawnedObjects) == 0 {
      return true;
    }
    let gi: GameInstance = self.GetGameInstance();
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
    if !self.m_reunionSpawned {
      if IsDefined(pss) {
        pss.RequestDespawnVehicleAndPassengers(spawnedVeh);
      }
      return true;
    }
    self.m_reunionSuv = spawnedVeh;
    self.m_reunionSuvID = spawnedVeh.GetEntityID();
    if IsDefined(pss) {
      pss.InterruptAllActionAndCommands(spawnedVeh);
    }
    let parkPos: Vector4 = EdgerunnersConfig.SunsetMotelParkedSuvPosition();
    parkPos.Z = EdgerunnersEncounterJournalAndDebug.ProbeGroundZ(self, parkPos.X, parkPos.Y, parkPos.Z);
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

  public static func TryHandleReunionSuvDespawn(self: ref<EdgerunnersEncounterSystem>, entityID: EntityID) -> Bool {
    if EntityID.IsDefined(self.m_reunionSuvID) && Equals(entityID, self.m_reunionSuvID) {
      let emptyID: EntityID;
      self.m_reunionSuv = null;
      self.m_reunionSuvID = emptyID;
      return true;
    }
    return false;
  }

  public static func SpawnOrAdoptReunionMember(self: ref<EdgerunnersEncounterSystem>, castSys: ref<EdgerunnersCastSystem>, role: EdgerunnersCastRole, slotPos: Vector4, facePos: Vector4) -> Void {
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

  public static func SpawnSunsetMotelReunion(self: ref<EdgerunnersEncounterSystem>, qs: ref<QuestsSystem>, stateSys: ref<EdgerunnersStateSystem>, castSys: ref<EdgerunnersCastSystem>) -> Void {
    if !IsDefined(qs) || !IsDefined(stateSys) || !IsDefined(castSys) {
      return;
    }
    self.m_reunionSpawned = true;
    self.m_reunionHealTicks = 0;
    self.m_reunionHealAttempts = 0;
    let panamPos: Vector4 = EdgerunnersEncounterJournalAndDebug.MakeGroundPos(self, 1633.0, -779.0, 50.0);
    let centerFace: Vector4 = EdgerunnersEncounterJournalAndDebug.MakeGroundPos(self, 1631.0, -776.0, 50.0);

    // Hosts (each checked independently — zero nesting, zero resurrections).
    if qs.GetFact(EdgerunnersFacts.PanamDead()) == 0 {
      EdgerunnersEncounterMotelAndEndgame.SpawnOrAdoptReunionMember(self, castSys, EdgerunnersCastRole.Panam, panamPos, centerFace);
    }
    if qs.GetFact(EdgerunnersFacts.MitchDead()) == 0 {
      let mitchPos: Vector4 = EdgerunnersEncounterJournalAndDebug.MakeGroundPos(self, 1631.0, -772.0, 50.0);
      EdgerunnersEncounterMotelAndEndgame.SpawnOrAdoptReunionMember(self, castSys, EdgerunnersCastRole.Mitch, mitchPos, panamPos);
    }
    if qs.GetFact(EdgerunnersFacts.OzobDead()) == 0
      && qs.GetFact(n"mq025_ozob_exploded") == 0
      && qs.GetFact(EdgerunnersFacts.OzobHangoutStage()) != 3 {
      let ozobPos: Vector4 = EdgerunnersConfig.SunsetMotelOzobWallPosition();
      ozobPos.Z = EdgerunnersEncounterJournalAndDebug.ProbeGroundZ(self, ozobPos.X, ozobPos.Y, ozobPos.Z);
      EdgerunnersEncounterMotelAndEndgame.SpawnOrAdoptReunionMember(self, castSys, EdgerunnersCastRole.Ozob, ozobPos, centerFace);
      self.m_ozobMotelSandwichDropped = false;
      let dsOzob: ref<DelaySystem> = GameInstance.GetDelaySystem(self.GetGameInstance());
      if IsDefined(dsOzob) {
        dsOzob.DelayCallback(EdgerunnersEncounterDelayCallback.Create(self, 16), 0.5, false);
      }
    }

    // Surviving Edgerunners crew (each checked independently — zero resurrections).
    if qs.GetFact(EdgerunnersFacts.FalcoDead()) == 0 {
      EdgerunnersEncounterMotelAndEndgame.SpawnOrAdoptReunionMember(self, castSys, EdgerunnersCastRole.Falco, EdgerunnersEncounterMotelAndEndgame.GetReunionCrewSlotPosition(self, EdgerunnersCastRole.Falco), panamPos);
    }
    if !stateSys.IsLucyDead() {
      EdgerunnersEncounterMotelAndEndgame.SpawnOrAdoptReunionMember(self, castSys, EdgerunnersCastRole.Lucy, EdgerunnersEncounterMotelAndEndgame.GetReunionCrewSlotPosition(self, EdgerunnersCastRole.Lucy), panamPos);
    }
    if !stateSys.IsDavidDead() {
      EdgerunnersEncounterMotelAndEndgame.SpawnOrAdoptReunionMember(self, castSys, EdgerunnersCastRole.David, EdgerunnersEncounterMotelAndEndgame.GetReunionCrewSlotPosition(self, EdgerunnersCastRole.David), panamPos);
    }
    if !stateSys.IsRebeccaDead() {
      EdgerunnersEncounterMotelAndEndgame.SpawnOrAdoptReunionMember(self, castSys, EdgerunnersCastRole.Rebecca, EdgerunnersEncounterMotelAndEndgame.GetReunionCrewSlotPosition(self, EdgerunnersCastRole.Rebecca), panamPos);
    }
    // Saved & living Kiwi on Sunset Motel 2nd-floor balcony (RAW Z — never ground-probe).
    if qs.GetFact(EdgerunnersFacts.KiwiSaved()) == 1 && qs.GetFact(EdgerunnersFacts.KiwiDead()) == 0 {
      EdgerunnersEncounterMotelAndEndgame.SpawnOrAdoptReunionMember(self, 
        castSys,
        EdgerunnersCastRole.Kiwi,
        EdgerunnersConfig.SunsetMotelKiwiBalconyPosition(),
        EdgerunnersConfig.SunsetMotelKiwiBalconyLookTarget()
      );
    }

    // Parked intact getaway SUV if not destroyed.
    if qs.GetFact(EdgerunnersFacts.GetawaySuvDestroyed()) == 0 {
      if !IsDefined(self.m_reunionSuv) || self.m_reunionSuv.IsDestroyed() {
        EdgerunnersEncounterMotelAndEndgame.SpawnReunionParkedSuv(self);
      }
    }
    FTLog("[Edgerunners2076] SpawnSunsetMotelReunion: spawned/adopted surviving Sunset Motel crew reunion hangout.");
  }

  public static func DespawnSunsetMotelReunionOnLeave(self: ref<EdgerunnersEncounterSystem>, castSys: ref<EdgerunnersCastSystem>) -> Void {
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
      EdgerunnersEncounterCorpoAndFaraday.DespawnLivingTransitRole(self, castSys, roles[i]);
      i += 1;
    }
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207610);
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207611);
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207612);
    EdgerunnersEncounterMotelAndEndgame.CancelMotelRomanceTrapTimers(self, true);
    self.m_reunionHealTicks = 0;
    self.m_reunionHealAttempts = 0;
    EdgerunnersEncounterMotelAndEndgame.CleanupSunsetMotelReunion(self);
    FTLog("[Edgerunners2076] DespawnSunsetMotelReunionOnLeave: despawned living reunion actors & parked SUV on leave (>125m).");
  }

  public static func TickSunsetMotelReunion(self: ref<EdgerunnersEncounterSystem>, vPos: Vector4, player: ref<GameObject>, qs: ref<QuestsSystem>, stateSys: ref<EdgerunnersStateSystem>, castSys: ref<EdgerunnersCastSystem>) -> Bool {
    if !IsDefined(qs) || !IsDefined(stateSys) || !IsDefined(castSys) {
      return false;
    }
    let postCorpoReady: Bool = EdgerunnersEncounterCorpoAndFaraday.IsCorpoPlazaComplete(self, qs)
      && !self.m_corpoPlazaActive
      && self.m_badlandsWave == 0
      && self.m_getawaySuvState == 0;
    if !postCorpoReady {
      return false;
    }
    if qs.GetFact(EdgerunnersFacts.CrewArrivedMotel()) == 0 {
      qs.SetFact(EdgerunnersFacts.CrewArrivedMotel(), 1);
    }

    let distMotel: Float = Vector4.Distance2D(vPos, EdgerunnersConfig.BadlandsSpawnPosition());
    if !self.m_reunionSpawned {
      if distMotel <= EdgerunnersConfig.SunsetMotelReunionSpawnRadius()
        && self.IsStaticTerrainStreamedAtPlayer(player) {
        EdgerunnersEncounterMotelAndEndgame.SpawnSunsetMotelReunion(self, qs, stateSys, castSys);
      }
      return true;
    }

    if IsDefined(self.m_reunionSuv) && self.m_reunionSuv.IsDestroyed()
      && qs.GetFact(EdgerunnersFacts.GetawaySuvDestroyed()) == 0 {
      EdgerunnersEncounterMotelAndEndgame.OnReunionSuvDestroyed(self);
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
        self.m_reunionHealTicks += 1;
        if self.m_reunionHealTicks >= 8 && self.m_reunionHealAttempts < 3 {
          self.m_reunionHealTicks = 0;
          self.m_reunionHealAttempts += 1;
          let healPanamPos: Vector4 = EdgerunnersEncounterJournalAndDebug.MakeGroundPos(self, 1633.0, -779.0, 50.0);
          if needReb {
            castSys.DespawnCastRole(EdgerunnersCastRole.Rebecca);
            castSys.SpawnCastMemberAt(EdgerunnersCastRole.Rebecca, EdgerunnersEncounterMotelAndEndgame.GetReunionCrewSlotPosition(self, EdgerunnersCastRole.Rebecca), healPanamPos, false, true);
          }
          if needLucy {
            castSys.DespawnCastRole(EdgerunnersCastRole.Lucy);
            castSys.SpawnCastMemberAt(EdgerunnersCastRole.Lucy, EdgerunnersEncounterMotelAndEndgame.GetReunionCrewSlotPosition(self, EdgerunnersCastRole.Lucy), healPanamPos, false, true);
          }
          if needDavid {
            castSys.DespawnCastRole(EdgerunnersCastRole.David);
            castSys.SpawnCastMemberAt(EdgerunnersCastRole.David, EdgerunnersEncounterMotelAndEndgame.GetReunionCrewSlotPosition(self, EdgerunnersCastRole.David), healPanamPos, false, true);
          }
          if needKiwi {
            castSys.DespawnCastRole(EdgerunnersCastRole.Kiwi);
            castSys.SpawnCastMemberAt(EdgerunnersCastRole.Kiwi, EdgerunnersConfig.SunsetMotelKiwiBalconyPosition(), EdgerunnersConfig.SunsetMotelKiwiBalconyLookTarget(), false, true);
          }
          FTLog(s"[Edgerunners2076] Sunset Motel reunion self-heal attempt \(self.m_reunionHealAttempts)/3 (reb=\(needReb) lucy=\(needLucy) david=\(needDavid) kiwi=\(needKiwi)).");
        }
      } else {
        self.m_reunionHealTicks = 0;
      }
    }

    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(self.GetGameInstance());
    EdgerunnersEncounterMotelAndEndgame.TickSunsetMotelRomanceTraps(self, vPos, player, qs, stateSys, castSys, fb);

    let playerPuppetGreet: ref<PlayerPuppet> = player as PlayerPuppet;
    let inCombatReunion: Bool = IsDefined(playerPuppetGreet) && playerPuppetGreet.IsInCombat();
    let romanceHubOpen: Bool = self.m_activeDialogHubID == 207610 || self.m_activeDialogHubID == 207611 || self.m_activeDialogHubID == 207612;
    if distMotel <= 14.0 && !inCombatReunion && !romanceHubOpen && IsDefined(fb) {
      if !self.m_reunionDavidGreetPlayed && qs.GetFact(EdgerunnersFacts.DavidDead()) == 0 {
        self.m_reunionDavidGreetPlayed = true;
        fb.PlayWave2VoiceLine("David", n"Edgerunners2076_VO_david_007", "Still can't believe we walked out of Corpo Plaza. You saved all of us, V.", "er2076_031", 5.2);
        if !self.m_reunionFalcoGreetPlayed && qs.GetFact(EdgerunnersFacts.FalcoDead()) == 0 {
          let dsReuFalco: ref<DelaySystem> = GameInstance.GetDelaySystem(self.GetGameInstance());
          if IsDefined(dsReuFalco) {
            if self.m_reunionFalcoVoDelayID != GetInvalidDelayID() {
              dsReuFalco.CancelDelay(self.m_reunionFalcoVoDelayID);
            }
            self.m_reunionFalcoVoDelayID = dsReuFalco.DelayCallback(
              EdgerunnersEncounterDelayCallback.Create(self, 6, 5),
              5.3,
              false
            );
          }
        }
      } else if !self.m_reunionFalcoGreetPlayed && qs.GetFact(EdgerunnersFacts.DavidDead()) != 0 && qs.GetFact(EdgerunnersFacts.FalcoDead()) == 0 {
        self.m_reunionFalcoGreetPlayed = true;
        fb.PlayWave2VoiceLine("Falco", n"Edgerunners2076_VO_falco_002", "Good to see you in one piece, V. Crew owes you a big one.", "er2076_044", 4.8);
      }
    }

    // Belt-and-braces proximity + velocity bump fallback for wall-leaning Ozob eating his half-eaten sandwich.
    if !self.m_ozobMotelSandwichDropped {
      let ozobEat: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Ozob);
      let playerPuppet: ref<PlayerPuppet> = player as PlayerPuppet;
      if IsDefined(ozobEat) && ozobEat.IsAttached() && !ozobEat.IsDead() && IsDefined(playerPuppet) {
        let oPos: Vector4 = ozobEat.GetWorldPosition();
        let d2: Float = Vector4.Distance2D(vPos, oPos);
        let dz: Float = AbsF(vPos.Z - oPos.Z);
        let pVel: Vector4 = playerPuppet.GetVelocity();
        if d2 <= 1.05 && dz <= 1.5 && Vector4.Length2D(pVel) >= 1.2 {
          EdgerunnersEncounterMotelAndEndgame.OnOzobMotelBumped(self, ozobEat);
        }
      }
    }

    if distMotel > EdgerunnersConfig.SunsetMotelReunionDespawnRadius() {
      EdgerunnersEncounterMotelAndEndgame.DespawnSunsetMotelReunionOnLeave(self, castSys);
    }
    return true;
  }

  public static func CancelMotelRomanceTrapTimers(self: ref<EdgerunnersEncounterSystem>, opt preserveKiwiPostTeleportSms: Bool) -> Void {
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(self.GetGameInstance());
    let keepKiwiSms: Bool = preserveKiwiPostTeleportSms && self.m_kiwiBalconyTrapPhase == 3;
    if IsDefined(ds) {
      if self.m_rebeccaMotelReplyDelayID != GetInvalidDelayID() {
        ds.CancelCallback(self.m_rebeccaMotelReplyDelayID);
      }
      if self.m_rebeccaMotelShootDelayID != GetInvalidDelayID() {
        ds.CancelCallback(self.m_rebeccaMotelShootDelayID);
      }
      if !keepKiwiSms && self.m_kiwiBalconyTrapDelayID != GetInvalidDelayID() {
        ds.CancelCallback(self.m_kiwiBalconyTrapDelayID);
      }
      if self.m_lucyMotelReplyDelayID != GetInvalidDelayID() {
        ds.CancelCallback(self.m_lucyMotelReplyDelayID);
      }
    }
    self.m_rebeccaMotelReplyDelayID = GetInvalidDelayID();
    self.m_rebeccaMotelShootDelayID = GetInvalidDelayID();
    self.m_rebeccaMotelShootActive = false;
    if !keepKiwiSms {
      self.m_kiwiBalconyTrapDelayID = GetInvalidDelayID();
      self.m_kiwiBalconyTrapPhase = 0;
    }
    self.m_lucyMotelReplyDelayID = GetInvalidDelayID();
    self.m_lucyMotelTrapActive = false;
  }

  public static func TickSunsetMotelRomanceTraps(self: ref<EdgerunnersEncounterSystem>, vPos: Vector4, player: ref<GameObject>, qs: ref<QuestsSystem>, stateSys: ref<EdgerunnersStateSystem>, castSys: ref<EdgerunnersCastSystem>, fb: ref<EdgerunnersFeedbackSystem>) -> Void {
    if !IsDefined(player) || !IsDefined(qs) || !IsDefined(stateSys) || !IsDefined(castSys) {
      return;
    }
    let playerPuppet: ref<PlayerPuppet> = player as PlayerPuppet;
    let inCombat: Bool = IsDefined(playerPuppet) && playerPuppet.IsInCombat();
    let inHighTier: Bool = IsDefined(playerPuppet) && PlayerPuppet.GetSceneTier(playerPuppet) >= 3;
    let busy: Bool = inCombat || inHighTier || self.m_rebeccaMotelShootActive || self.m_kiwiBalconyTrapPhase != 0 || self.m_lucyMotelTrapActive;
    if busy {
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207610);
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207611);
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207612);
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
      && (qs.GetFact(EdgerunnersFacts.LucyMotelRejected()) == 0
        || (IsDefined(stateSys) && stateSys.IsDavidDead()
          && qs.GetFact(EdgerunnersFacts.LucyTookDavidJacket()) == 0
          && qs.GetFact(EdgerunnersFacts.LucyDavidJacketDropped()) == 0
          && EdgerunnersEncounterMotelAndEndgame.PlayerHasDavidJacket(self, self.GetGameInstance(), player))) {
      let lp: Vector4 = lucy.GetWorldPosition();
      let dL: Float = Vector4.Distance2D(vPos, lp);
      if dL < bestDist && AbsF(vPos.Z - lp.Z) <= 2.2 {
        bestDist = dL;
        bestHub = 207612;
      }
    }

    if bestHub != 207610 { EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207610); }
    if bestHub != 207611 { EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207611); }
    if bestHub != 207612 { EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207612); }

    let flirtPrompt: String = IsDefined(fb) ? fb.GetMotelFlirtChoiceText() : "Wanna head to Room 102 with me?";
    if bestHub == 207610 && !EdgerunnersEncounterJournalAndDebug.IsCustomDialogLiveOnBlackboard(self, 207610) {
      let cR: ListChoiceData;
      cR.inputActionName = n"None";
      cR.localizedName = flirtPrompt;
      let choicesR: array<ListChoiceData>;
      ArrayPush(choicesR, cR);
      EdgerunnersEncounterJournalAndDebug.ShowScrollableDialogHub(self, 207610, "Rebecca", choicesR, 0);
    } else if bestHub == 207611 && !EdgerunnersEncounterJournalAndDebug.IsCustomDialogLiveOnBlackboard(self, 207611) {
      let cK: ListChoiceData;
      cK.inputActionName = n"None";
      cK.localizedName = flirtPrompt;
      let choicesK: array<ListChoiceData>;
      ArrayPush(choicesK, cK);
      EdgerunnersEncounterJournalAndDebug.ShowScrollableDialogHub(self, 207611, "Kiwi", choicesK, 0);
    } else if bestHub == 207612 && !EdgerunnersEncounterJournalAndDebug.IsCustomDialogLiveOnBlackboard(self, 207612) {
      let cL: ListChoiceData;
      cL.inputActionName = n"None";
      cL.localizedName = flirtPrompt;
      let choicesL: array<ListChoiceData>;
      ArrayPush(choicesL, cL);
      EdgerunnersEncounterJournalAndDebug.ShowScrollableDialogHub(self, 207612, "Lucy", choicesL, 0);
    }
  }

  public static func HandleRebeccaMotelRomanceChoice(self: ref<EdgerunnersEncounterSystem>, selIdx: Int32) -> Void {
    if selIdx != 0 || self.m_rebeccaMotelShootActive {
      return;
    }
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207610);
    let gi: GameInstance = self.GetGameInstance();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
    let reb: ref<NPCPuppet> = IsDefined(castSys) ? castSys.GetLivePuppetForRole(EdgerunnersCastRole.Rebecca) : null;
    if !IsDefined(reb) || reb.IsDead() || !IsDefined(player) {
      return;
    }
    self.m_rebeccaMotelShootActive = true;
    if IsDefined(fb) {
      fb.PlayVFlirtLine();
    }
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
    if IsDefined(ds) {
      self.m_rebeccaMotelReplyDelayID = ds.DelayCallback(
        EdgerunnersEncounterDelayCallback.Create(self, 12),
        2.1,
        false
      );
    }
  }

  public static func OnRebeccaMotelReplyTick(self: ref<EdgerunnersEncounterSystem>) -> Void {
    self.m_rebeccaMotelReplyDelayID = GetInvalidDelayID();
    if !self.m_rebeccaMotelShootActive {
      return;
    }
    let gi: GameInstance = self.GetGameInstance();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
    let reb: ref<NPCPuppet> = IsDefined(castSys) ? castSys.GetLivePuppetForRole(EdgerunnersCastRole.Rebecca) : null;
    if !IsDefined(reb) || reb.IsDead() || !IsDefined(player) {
      self.m_rebeccaMotelShootActive = false;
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
      self.m_rebeccaMotelShootDelayID = ds.DelayCallback(
        EdgerunnersEncounterDelayCallback.Create(self, 11),
        1.6,
        false
      );
    }
  }

  public static func OnRebeccaMotelShootTick(self: ref<EdgerunnersEncounterSystem>) -> Void {
    self.m_rebeccaMotelShootDelayID = GetInvalidDelayID();
    if !self.m_rebeccaMotelShootActive {
      return;
    }
    self.m_rebeccaMotelShootActive = false;
    let gi: GameInstance = self.GetGameInstance();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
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

  public static func HandleKiwiBalconyRomanceChoice(self: ref<EdgerunnersEncounterSystem>, selIdx: Int32) -> Void {
    let giCheck: GameInstance = self.GetGameInstance();
    let qsCheck: ref<QuestsSystem> = GameInstance.GetQuestsSystem(giCheck);
    if selIdx != 0 || self.m_kiwiBalconyTrapPhase != 0
      || (IsDefined(qsCheck) && qsCheck.GetFact(EdgerunnersFacts.KiwiBalconyTrapDone()) != 0) {
      return;
    }
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207611);
    self.m_kiwiBalconyTrapPhase = 1;
    let gi: GameInstance = self.GetGameInstance();
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if IsDefined(fb) {
      fb.PlayVFlirtLine();
    }
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
    if IsDefined(ds) {
      self.m_kiwiBalconyTrapDelayID = ds.DelayCallback(
        EdgerunnersEncounterDelayCallback.Create(self, 14, 1),
        2.1,
        false
      );
    }
  }

  public static func OnKiwiBalconyTrapStep(self: ref<EdgerunnersEncounterSystem>, step: Int32) -> Void {
    self.m_kiwiBalconyTrapDelayID = GetInvalidDelayID();
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
    if !IsDefined(qs) || !IsDefined(castSys) || !IsDefined(fb) || !IsDefined(player) {
      self.m_kiwiBalconyTrapPhase = 0;
      return;
    }

    if step == 1 {
      if self.m_kiwiBalconyTrapPhase != 1 {
        return;
      }
      let kiwi1: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Kiwi);
      if !IsDefined(kiwi1) || kiwi1.IsDead() {
        self.m_kiwiBalconyTrapPhase = 0;
        return;
      }
      fb.PlayVoiceLine("Kiwi", n"Edgerunners2076_VO_kiwi_002", "Sure, room 102.", n"cp_intro_temp_sfx_music_start", 4.0);
      self.m_kiwiBalconyTrapPhase = 2;
      if IsDefined(ds) {
        self.m_kiwiBalconyTrapDelayID = ds.DelayCallback(
          EdgerunnersEncounterDelayCallback.Create(self, 14, 2),
          0.25,
          false
        );
      }
      return;
    }

    if step == 2 {
      if self.m_kiwiBalconyTrapPhase != 2 {
        return;
      }
      let kiwi2: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Kiwi);
      let playerPuppet: ref<PlayerPuppet> = player as PlayerPuppet;
      if !IsDefined(kiwi2) || kiwi2.IsDead() || (IsDefined(playerPuppet) && playerPuppet.IsInCombat()) {
        self.m_kiwiBalconyTrapPhase = 0;
        return;
      }
      let vPos: Vector4 = player.GetWorldPosition();
      let kPos: Vector4 = kiwi2.GetWorldPosition();
      let dist2D: Float = Vector4.Distance2D(vPos, kPos);
      if dist2D > 45.0 {
        self.m_kiwiBalconyTrapPhase = 0;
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
          self.m_kiwiBalconyTrapDelayID = ds.DelayCallback(
            EdgerunnersEncounterDelayCallback.Create(self, 14, 2),
            0.25,
            false
          );
        }
        return;
      }

      // Resolve real-time NetWatch Netdriver buy price BEFORE teleport while Kiwi is alive on balcony (NO level limit).
      self.m_kiwiBalconyTrapPhase = 3;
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
        self.m_kiwiBalconyLastPity = true;
      } else {
        if IsDefined(ts) && cost > 0 {
          ts.RemoveItem(player, MarketSystem.Money(), cost);
        }
        qs.SetFact(EdgerunnersFacts.KiwiNetdriverPity(), 0);
        qs.SetFact(EdgerunnersFacts.KiwiNetdriverDelta(), cost);
        self.m_kiwiBalconyLastPity = false;
      }

      // Latch KiwiBalconyTrapDone atomically alongside the eddy transfer so a mid-knockout reload cannot double-charge V.
      qs.SetFact(EdgerunnersFacts.KiwiBalconyTrapDone(), 1);
      fb.StartSystemCollapseKnockoutEffects();
      if IsDefined(ds) {
        self.m_kiwiBalconyTrapDelayID = ds.DelayCallback(
          EdgerunnersEncounterDelayCallback.Create(self, 14, 3),
          2.0,
          false
        );
      }
      FTLog(s"[Edgerunners2076] Kiwi balcony System Collapse triggered (cost=\(cost), eddies=\(eddies), pity=\(self.m_kiwiBalconyLastPity)).");
      return;
    }

    if step == 3 {
      castSys.TeleportToVikClinic();
      fb.ClearSpikedBdKnockoutEffects();
      qs.SetFact(EdgerunnersFacts.KiwiBalconyTrapDone(), 1);
      if IsDefined(ds) {
        self.m_kiwiBalconyTrapDelayID = ds.DelayCallback(
          EdgerunnersEncounterDelayCallback.Create(self, 14, 4),
          1.5,
          false
        );
      }
      return;
    }

    if step == 4 {
      self.m_kiwiBalconyTrapPhase = 0;
      let isPity: Bool = qs.GetFact(EdgerunnersFacts.KiwiNetdriverPity()) >= 1;
      let msgPath: String = isPity
        ? "contacts/edgerunners_kiwi/kiwi_thread/msg_kiwi_room102_pity"
        : "contacts/edgerunners_kiwi/kiwi_thread/msg_kiwi_room102_charged";
      EdgerunnersEncounterMotelAndEndgame.SendNativePhoneSms(self, "contacts/edgerunners_kiwi", "contacts/edgerunners_kiwi/kiwi_thread", msgPath);
      FTLog(s"[Edgerunners2076] Kiwi balcony Room 102 SMS sent (pity=\(isPity), delta=\(qs.GetFact(EdgerunnersFacts.KiwiNetdriverDelta()))).");
    }
  }

  public static func PlayerHasDavidJacket(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, player: ref<GameObject>) -> Bool {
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

  public static func StripDavidJacketFromPlayer(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, player: ref<GameObject>) -> Void {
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

  public static func ApplyDirectShortCircuitZap(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, player: ref<GameObject>, damagePct: Float, minRemainPct: Float) -> Void {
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

  public static func HandleLucyMotelRomanceChoice(self: ref<EdgerunnersEncounterSystem>, selIdx: Int32) -> Void {
    if selIdx != 0 || self.m_lucyMotelTrapActive {
      return;
    }
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207612);
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
    if !IsDefined(qs) || !IsDefined(stateSys) || !IsDefined(player) {
      return;
    }
    self.m_lucyMotelTrapActive = true;
    if IsDefined(fb) {
      fb.PlayVFlirtLine();
    }
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
    if IsDefined(ds) {
      self.m_lucyMotelReplyDelayID = ds.DelayCallback(
        EdgerunnersEncounterDelayCallback.Create(self, 13),
        2.1,
        false
      );
    }
  }

  public static func OnLucyMotelReplyTick(self: ref<EdgerunnersEncounterSystem>) -> Void {
    self.m_lucyMotelReplyDelayID = GetInvalidDelayID();
    if !self.m_lucyMotelTrapActive {
      return;
    }
    self.m_lucyMotelTrapActive = false;
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
    if !IsDefined(qs) || !IsDefined(stateSys) || !IsDefined(player) {
      return;
    }

    qs.SetFact(EdgerunnersFacts.LucyMotelRejected(), 1);
    let davidDead: Bool = stateSys.IsDavidDead();
    let hasJacket: Bool = davidDead && EdgerunnersEncounterMotelAndEndgame.PlayerHasDavidJacket(self, gi, player);

    if hasJacket {
      EdgerunnersEncounterMotelAndEndgame.ApplyDirectShortCircuitZap(self, gi, player, 55.0, 15.0);
      if IsDefined(fb) {
        fb.PlayVoiceLine("Lucy", n"Edgerunners2076_VO_lucy_002", "Take his jacket off. You don't get to wear that.", n"mus_e3_asian_market_02", 4.0);
        fb.TriggerRelicSeizure(6.5, "RELIC MALFUNCTION — NEURAL OVERLOAD DETECTED");
      }
      EdgerunnersEncounterMotelAndEndgame.StripDavidJacketFromPlayer(self, gi, player);
      qs.SetFact(EdgerunnersFacts.LucyTookDavidJacket(), 1);
      if IsDefined(castSys) {
        let lucy: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Lucy);
        if IsDefined(lucy) && !lucy.IsDead() {
          castSys.ApplyLucyAppearanceAndJacket(lucy);
        }
      }
      FTLog("[Edgerunners2076] Lucy motel romance trap: David dead + V had David's jacket -> heavy Short Circuit + non-Johnny Relic Seizure + jacket stripped & equipped on Lucy.");
    } else {
      EdgerunnersEncounterMotelAndEndgame.ApplyDirectShortCircuitZap(self, gi, player, 25.0, 20.0);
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

  public static func CleanupSunsetMotelReunion(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    if IsDefined(pss) {
      if self.m_reunionSuvRequestID != 0u {
        pss.CancelSpawnRequest(self.m_reunionSuvRequestID);
      }
      if IsDefined(self.m_reunionSuv) {
        pss.RequestDespawnVehicleAndPassengers(self.m_reunionSuv);
      }
    }
    let emptyID: EntityID;
    self.m_reunionSpawned = false;
    self.m_reunionHealTicks = 0;
    self.m_reunionHealAttempts = 0;
    self.m_ozobMotelSandwichDropped = false;
    self.m_reunionSuvRequestID = 0u;
    self.m_reunionSuv = null;
    self.m_reunionSuvID = emptyID;
  }

  public static func IsReunionOzobPuppet(self: ref<EdgerunnersEncounterSystem>, npc: ref<NPCPuppet>) -> Bool {
    if !self.m_reunionSpawned || !IsDefined(npc) {
      return false;
    }
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(self.GetGameInstance());
    if !IsDefined(castSys) {
      return false;
    }
    let liveOzob: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Ozob);
    return IsDefined(liveOzob) && Equals(liveOzob.GetEntityID(), npc.GetEntityID());
  }

  public static func OnOzobMotelEatSetupTick(self: ref<EdgerunnersEncounterSystem>) -> Void {
    if !self.m_reunionSpawned || self.m_ozobMotelSandwichDropped {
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

  public static func OnOzobMotelBumped(self: ref<EdgerunnersEncounterSystem>, ozob: ref<NPCPuppet>) -> Void {
    if self.m_ozobMotelSandwichDropped || !self.m_reunionSpawned || !IsDefined(ozob) || ozob.IsDead() {
      return;
    }
    self.m_ozobMotelSandwichDropped = true;
    let gi: GameInstance = self.GetGameInstance();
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
        let floorZ: Float = EdgerunnersEncounterJournalAndDebug.ProbeGroundZ(self, oPos.X, oPos.Y, oPos.Z);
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

  public static func TickStevePostQ204(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, vPos: Vector4, qs: ref<QuestsSystem>, castSys: ref<EdgerunnersCastSystem>) -> Void {
    if !IsDefined(qs) || !IsDefined(castSys) {
      return;
    }
    let eligible: Bool = qs.GetFact(EdgerunnersFacts.Q204OptOut()) >= 1
      && qs.GetFact(EdgerunnersFacts.SteveDead()) == 0;
    let stairsPos: Vector4 = EdgerunnersConfig.SteveStairsPosition();
    let dist2D: Float = Vector4.Distance2D(vPos, stairsPos);

    if !eligible {
      if self.m_steveStairsSpawned {
        EdgerunnersEncounterCorpoAndFaraday.DespawnLivingTransitRole(self, castSys, EdgerunnersCastRole.Steve);
        self.m_steveStairsSpawned = false;
        self.m_lastSteveWorkspotNodeRef = "";
      }
      self.m_steveGreetingPlayed = false;
      return;
    }

    if !self.m_steveStairsSpawned {
      if dist2D <= 45.0 {
        let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
        if IsDefined(player) && self.IsStaticTerrainStreamedAtPlayer(player) {
          self.m_steveStairsSpawned = true;
          self.m_steveStairsSetupRetries = 0;
          self.m_lastSteveWorkspotNodeRef = "";
          castSys.SpawnCastMemberAt(EdgerunnersCastRole.Steve, stairsPos, EdgerunnersConfig.SteveStairsLookTarget(), false, true);
          let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
          if IsDefined(ds) {
            ds.DelayCallback(EdgerunnersEncounterDelayCallback.Create(self, 17), 0.5, false);
          }
          FTLog("[Edgerunners2076] TickStevePostQ204: spawned Steve at Pacifica stairs (#q204_ws_dad_outside_building).");
        }
      }
      return;
    }

    if dist2D <= 6.0 && !self.m_steveGreetingPlayed {
      let steveLive: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Steve);
      if IsDefined(steveLive) && !steveLive.IsDead() && !ScriptedPuppet.IsDefeated(steveLive) {
        let fbSteve: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
        if IsDefined(fbSteve) {
          self.m_steveGreetingPlayed = true;
          if qs.GetFact(n"q204_var_guitar_bought") >= 1 {
            fbSteve.PlayWave2VoiceLine("Steve", n"Edgerunners2076_VO_steve_002", "Hey! Still practicing every day—sounds way better than my old one, right?", "er2076_057", 4.8);
          } else {
            fbSteve.PlayWave2VoiceLine("Steve", n"Edgerunners2076_VO_steve_001", "Thought you were gone for good... why'd you even come back?", "er2076_056", 3.8);
          }
        }
      }
    }

    if dist2D > 80.0 {
      EdgerunnersEncounterCorpoAndFaraday.DespawnLivingTransitRole(self, castSys, EdgerunnersCastRole.Steve);
      self.m_steveStairsSpawned = false;
      self.m_lastSteveWorkspotNodeRef = "";
      self.m_steveGreetingPlayed = false;
    }
  }

  public static func OnSteveStairsSetupTick(self: ref<EdgerunnersEncounterSystem>) -> Void {
    if !self.m_steveStairsSpawned {
      return;
    }
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(gi);
    if !IsDefined(qs) || !IsDefined(castSys) {
      return;
    }
    let steve: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Steve);
    if !IsDefined(steve) || !steve.IsAttached() {
      if self.m_steveStairsSetupRetries < 24 {
        self.m_steveStairsSetupRetries += 1;
        let dsRetry: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
        if IsDefined(dsRetry) {
          dsRetry.DelayCallback(EdgerunnersEncounterDelayCallback.Create(self, 17), 0.5, false);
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
    self.m_lastSteveWorkspotNodeRef = wsNodeRefStr;
    FTLog(s"[Edgerunners2076] OnSteveStairsSetupTick: dispatched Steve to \(wsNodeRefStr) (boughtGuitar=\(boughtGuitar)).");
  }

  public static func OnOzobDiedCleanup(self: ref<EdgerunnersEncounterSystem>) -> Void {
    EdgerunnersEncounterMotelAndEndgame.ClearOzobHangoutPrompt(self);
    EdgerunnersEncounterMotelAndEndgame.UnregisterOzobHangoutMappin(self);
  }

  public static func ArmOzobRomanceCooldown(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance) -> Void {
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

  public static func IsOzobRomanceOnCooldown(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance) -> Bool {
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

  public static func SendOzobRomanceInviteSms(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance) -> Bool {
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    if !IsDefined(jm) {
      return false;
    }
    let inviteEntry: wref<JournalEntry> = jm.GetEntryByString("contacts/ozob/edgerunners_ozob_romance/msg_ozob_invite", "gameJournalPhoneMessage");
    if !IsDefined(inviteEntry) {
      return false;
    }
    // Reset prior entries so repeat invites after the 2-day cooldown always trigger a fresh native phone notification.
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/ozob/edgerunners_ozob_romance/ch_ozob_invite_reply/reply_ozob_come_over", "gameJournalPhoneChoiceEntry");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/ozob/edgerunners_ozob_romance/ch_ozob_invite_reply/reply_ozob_not_now", "gameJournalPhoneChoiceEntry");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/ozob/edgerunners_ozob_romance/ch_ozob_invite_reply", "gameJournalPhoneChoiceGroup");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/ozob/edgerunners_ozob_romance/msg_ozob_invite", "gameJournalPhoneMessage");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/ozob/edgerunners_ozob_romance/msg_ozob_on_my_way", "gameJournalPhoneMessage");
    EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/ozob/edgerunners_ozob_romance/msg_ozob_raincheck", "gameJournalPhoneMessage");

    jm.ChangeEntryState("contacts/ozob", "gameJournalContact", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
    jm.ChangeEntryState("contacts/ozob/edgerunners_ozob_romance", "gameJournalPhoneConversation", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
    jm.ChangeEntryState("contacts/ozob/edgerunners_ozob_romance/ch_ozob_invite_reply", "gameJournalPhoneChoiceGroup", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
    jm.ChangeEntryState("contacts/ozob/edgerunners_ozob_romance/ch_ozob_invite_reply/reply_ozob_come_over", "gameJournalPhoneChoiceEntry", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
    jm.ChangeEntryState("contacts/ozob/edgerunners_ozob_romance/ch_ozob_invite_reply/reply_ozob_not_now", "gameJournalPhoneChoiceEntry", gameJournalEntryState.Active, JournalNotifyOption.DoNotNotify);
    jm.ChangeEntryState("contacts/ozob/edgerunners_ozob_romance/msg_ozob_invite", "gameJournalPhoneMessage", gameJournalEntryState.Active, JournalNotifyOption.Notify);
    FTLog("[Edgerunners2076] SendOzobRomanceInviteSms: sent Ozob hangout invite SMS.");
    return true;
  }

  public static func OnOzobRomanceSmsReplySelected(self: ref<EdgerunnersEncounterSystem>, replyId: String) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let jm: ref<JournalManager> = GameInstance.GetJournalManager(gi);
    if IsDefined(jm) {
      // Immediately deactivate choices to prevent double-clicks.
      EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/ozob/edgerunners_ozob_romance/ch_ozob_invite_reply/reply_ozob_come_over", "gameJournalPhoneChoiceEntry");
      EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/ozob/edgerunners_ozob_romance/ch_ozob_invite_reply/reply_ozob_not_now", "gameJournalPhoneChoiceEntry");
      EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/ozob/edgerunners_ozob_romance/ch_ozob_invite_reply", "gameJournalPhoneChoiceGroup");
    }
    if !IsDefined(qs) {
      return;
    }
    if qs.GetFact(EdgerunnersFacts.OzobDead()) == 1 || qs.GetFact(n"mq025_ozob_exploded") >= 1 {
      return;
    }
    if Equals(replyId, "reply_ozob_come_over") {
      self.m_ozobAptRaidTriggeredThisVisit = false;
      qs.SetFact(EdgerunnersFacts.OzobRomanceActive(), 1);
      qs.SetFact(EdgerunnersFacts.OzobHangoutStage(), 2);
      qs.SetFact(EdgerunnersFacts.OzobAptIdx(), -1);
      if IsDefined(jm) {
        EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/ozob/edgerunners_ozob_romance/msg_ozob_on_my_way", "gameJournalPhoneMessage");
        jm.ChangeEntryState("contacts/ozob/edgerunners_ozob_romance/msg_ozob_on_my_way", "gameJournalPhoneMessage", gameJournalEntryState.Active, JournalNotifyOption.Notify);

        // Reset quest entries first so repeat visits activate cleanly.
        EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "quests/side_quest/edgerunners_ozob_hangout/phase_hangout/01_head_to_apartment/pin_ozob_head_to_apt", "gameJournalQuestMultiMapPin");
        EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "quests/side_quest/edgerunners_ozob_hangout/phase_hangout/01_head_to_apartment", "gameJournalQuestObjective");
        EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "quests/side_quest/edgerunners_ozob_hangout/phase_hangout/02_hangout_ozob/pin_ozob_hangout", "gameJournalQuestMultiMapPin");
        EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "quests/side_quest/edgerunners_ozob_hangout/phase_hangout/02_hangout_ozob", "gameJournalQuestObjective");
        EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "quests/side_quest/edgerunners_ozob_hangout/phase_hangout", "gameJournalQuestPhase");
        EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "quests/side_quest/edgerunners_ozob_hangout", "gameJournalQuest");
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
        EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/ozob/edgerunners_ozob_romance/msg_ozob_raincheck", "gameJournalPhoneMessage");
        jm.ChangeEntryState("contacts/ozob/edgerunners_ozob_romance/msg_ozob_raincheck", "gameJournalPhoneMessage", gameJournalEntryState.Active, JournalNotifyOption.Notify);
      }
      EdgerunnersEncounterMotelAndEndgame.ArmOzobRomanceCooldown(self, gi);
      FTLog("[Edgerunners2076] OnOzobRomanceSmsReplySelected: raincheck -> 2-day cooldown armed.");
    }
  }

  public static func RegisterOzobHangoutMappin(self: ref<EdgerunnersEncounterSystem>, ozob: ref<NPCPuppet>) -> Void {
    EdgerunnersEncounterMotelAndEndgame.UnregisterOzobHangoutMappin(self);
    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(self.GetGameInstance());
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
    self.m_ozobHangoutMappinID = ms.RegisterMappinWithObject(data, ozob, ozob.GetRoleMappinSlotName(), offset);
    self.m_hasOzobHangoutMappin = true;
  }

  public static func UnregisterOzobHangoutMappin(self: ref<EdgerunnersEncounterSystem>) -> Void {
    if self.m_hasOzobHangoutMappin {
      let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(self.GetGameInstance());
      if IsDefined(ms) {
        ms.UnregisterMappin(self.m_ozobHangoutMappinID);
      }
      self.m_hasOzobHangoutMappin = false;
    }
  }

  public static func ShowOzobHangoutPrompt(self: ref<EdgerunnersEncounterSystem>) -> Void {
    if EdgerunnersEncounterJournalAndDebug.IsCustomDialogLiveOnBlackboard(self, 207603) {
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

    EdgerunnersEncounterJournalAndDebug.ShowScrollableDialogHub(self, 207603, "Ozob", choices, 0);
  }

  public static func ClearOzobHangoutPrompt(self: ref<EdgerunnersEncounterSystem>) -> Void {
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207603);
  }

  public static func HandleOzobHangoutChoice(self: ref<EdgerunnersEncounterSystem>, selIdx: Int32) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if !IsDefined(qs) {
      return;
    }
    if qs.GetFact(EdgerunnersFacts.OzobDead()) == 1 || qs.GetFact(EdgerunnersFacts.OzobHangoutStage()) != 3 {
      EdgerunnersEncounterMotelAndEndgame.ClearOzobHangoutPrompt(self);
      return;
    }

    if selIdx == 0 {
      EdgerunnersEncounterMotelAndEndgame.ClearOzobHangoutPrompt(self);
      let chatIdx: Int32 = self.m_ozobChatIdx % 4;
      self.m_ozobChatIdx += 1;
      if IsDefined(fb) {
        if chatIdx == 0 {
          fb.PlayVoiceLine("Ozob", n"Edgerunners2076_VO_ozob_003", "Nice digs, V. Way less shrapnel in the drywall than my last place.", n"q014_sc_02a_drift", 5.0);
        } else if chatIdx == 1 {
          fb.PlayVoiceLine("Ozob", n"Edgerunners2076_VO_ozob_004", "You ever notice nobody tries to mug ya when your nose is live ordnance?", n"amb_ext_street_busy_quad_test_I", 5.5);
        } else if chatIdx == 2 {
          fb.PlayVoiceLine("Ozob", n"Edgerunners2076_VO_ozob_005", "Back in Rio, we called nights like self a miracle. In Night City? Just Tuesday.", n"mq049_braindance_start", 6.5);
        } else {
          fb.PlayVoiceLine("Ozob", n"Edgerunners2076_VO_ozob_006", "If Arasaka kicks down that door, I'm headbutting the first one through.", n"q014_sc_02a_destroy_gate", 6.8);
        }
      }
      return;
    }

    if selIdx == 1 {
      EdgerunnersEncounterMotelAndEndgame.ClearOzobHangoutPrompt(self);
      let flirtIdx: Int32 = self.m_ozobFlirtIdx % 3;
      self.m_ozobFlirtIdx += 1;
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
      EdgerunnersEncounterMotelAndEndgame.ClearOzobHangoutPrompt(self);
      let cuddleIdx: Int32 = self.m_ozobCuddleIdx % 3;
      self.m_ozobCuddleIdx += 1;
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
      EdgerunnersEncounterMotelAndEndgame.FinishOzobHangout(self, gi, qs, castSys, fb, true);
    }
  }

  public static func FindOzobApartmentSpawnPos(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, vPos: Vector4, anchor: Vector4) -> Vector4 {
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
      if EdgerunnersEncounterJournalAndDebug.ProbeIndoorGroundZHit(self, cx, cy, anchor.Z, hitZ) && AbsF(hitZ - anchor.Z) <= 2.0 {
        let cand: Vector4;
        cand.X = cx;
        cand.Y = cy;
        cand.Z = hitZ + 0.05;
        cand.W = 1.0;
        let distV: Float = Vector4.Distance2D(cand, vPos);
        if distV >= 1.8 && distV <= 3.5 && EdgerunnersEncounterApartments.HasIndoorHorizontalClearance(self, sqs, anchor, cand) {
          return cand;
        }
      }
      i += 1;
    }

    // Fallback: probed anchor offset.
    let fbX: Float = anchor.X + 1.4;
    let fbY: Float = anchor.Y + 1.0;
    let fbZ: Float = anchor.Z;
    if !EdgerunnersEncounterJournalAndDebug.ProbeIndoorGroundZHit(self, fbX, fbY, anchor.Z, fbZ) || AbsF(fbZ - anchor.Z) > 2.0 {
      fbZ = EdgerunnersEncounterJournalAndDebug.ProbeIndoorGroundZ(self, anchor.X, anchor.Y, anchor.Z);
    }
    let fallbackPos: Vector4;
    fallbackPos.X = fbX;
    fallbackPos.Y = fbY;
    fallbackPos.Z = fbZ + 0.05;
    fallbackPos.W = 1.0;
    return fallbackPos;
  }

  public static func FinishOzobHangout(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, qs: ref<QuestsSystem>, castSys: ref<EdgerunnersCastSystem>, fb: ref<EdgerunnersFeedbackSystem>, manualWrapUp: Bool) -> Void {
    EdgerunnersEncounterMotelAndEndgame.ClearOzobHangoutPrompt(self);
    EdgerunnersEncounterMotelAndEndgame.UnregisterOzobHangoutMappin(self);
    self.m_ozobAptSandwichArmed = false;
    self.m_ozobAptSandwichAttached = false;
    self.m_ozobAptSandwichAttachRetries = 0;
    self.m_ozobAptSandwichDropped = false;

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
        EdgerunnersEncounterJournalAndDebug.ResetJournalEntryInactive(self, jm, "contacts/ozob/edgerunners_ozob_romance/msg_ozob_followup", "gameJournalPhoneMessage");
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
    EdgerunnersEncounterMotelAndEndgame.ArmOzobRomanceCooldown(self, gi);

    if manualWrapUp && IsDefined(fb) {
      fb.PlayVoiceLine("Ozob", n"Edgerunners2076_VO_ozob_013", "Catch ya later, V. Don't go gettin' blown up without me.", n"mus_Miles_Davis_Generique_1", 6.2);
    }
    FTLog(s"[Edgerunners2076] FinishOzobHangout: completed (manual=\(manualWrapUp), visits=\(visits + 1), 2-day cooldown armed).");
  }

  public static func TickOzobRomance(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, player: ref<GameObject>, vPos: Vector4, qs: ref<QuestsSystem>, castSys: ref<EdgerunnersCastSystem>, fb: ref<EdgerunnersFeedbackSystem>) -> Void {
    if !IsDefined(qs) || !IsDefined(player) {
      return;
    }

    // Hard gate: if Ozob is dead or exploded, permanently block romance & clean UI/pin.
    if qs.GetFact(EdgerunnersFacts.OzobDead()) == 1 || qs.GetFact(n"mq025_ozob_exploded") >= 1 {
      EdgerunnersEncounterMotelAndEndgame.ClearOzobHangoutPrompt(self);
      EdgerunnersEncounterMotelAndEndgame.UnregisterOzobHangoutMappin(self);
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
        && !self.m_corpoPlazaActive
        && self.m_badlandsWave == 0
        && !self.m_aptRaidActive
        && !self.m_gasStationAmbushActive
        && !EdgerunnersEncounterMotelAndEndgame.IsOzobRomanceOnCooldown(self, gi) {
        if EdgerunnersEncounterMotelAndEndgame.SendOzobRomanceInviteSms(self, gi) {
          qs.SetFact(EdgerunnersFacts.OzobHangoutStage(), 1);
        }
      }
      return;
    }

    // Stage 1: Awaiting V's SMS reply.
    if stage == 1 {
      return;
    }

    let aptIdx: Int32 = EdgerunnersEncounterApartments.GetPlayerApartmentIndex(gi, player);

    // Stage 2: Accepted — waiting for V to step strictly inside any of the 5 apartments
    // (never spawns prematurely from exterior fast-travel dataterms or hallways).
    if stage == 2 {
      let strictAptIdx: Int32 = EdgerunnersEncounterApartments.GetPlayerStrictApartmentInteriorIndex(gi, player);
      if strictAptIdx >= 0 && IsDefined(castSys) {
        let anchor: Vector4 = EdgerunnersConfig.PlayerApartmentAnchorPosition(strictAptIdx);
        let ozobPos: Vector4 = EdgerunnersEncounterMotelAndEndgame.FindOzobApartmentSpawnPos(self, gi, vPos, anchor);
        castSys.SpawnCastMemberAt(EdgerunnersCastRole.Ozob, ozobPos, vPos, false, true);
        self.m_ozobSpawnSimTime = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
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
          EdgerunnersEncounterMotelAndEndgame.RegisterOzobHangoutMappin(self, spawnedOzob);
        }
        self.m_ozobAptSandwichArmed = true;
        self.m_ozobAptSandwichAttached = false;
        self.m_ozobAptSandwichAttachRetries = 0;
        self.m_ozobAptSandwichDropped = false;
        let dsAptSand: ref<DelaySystem> = GameInstance.GetDelaySystem(gi);
        if IsDefined(dsAptSand) {
          dsAptSand.DelayCallback(EdgerunnersEncounterDelayCallback.Create(self, 15), 0.5, false);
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
        EdgerunnersEncounterMotelAndEndgame.FinishOzobHangout(self, gi, qs, castSys, fb, false);
        return;
      }

      if !IsDefined(castSys) {
        return;
      }
      let ozob: ref<NPCPuppet> = castSys.GetLivePuppetForRole(EdgerunnersCastRole.Ozob);
      if IsDefined(ozob) && ozob.IsAttached() && !ozob.IsDead()
        && self.m_ozobAptSandwichArmed && self.m_ozobAptSandwichAttached && !self.m_ozobAptSandwichDropped
        && Vector4.Distance2D(vPos, ozob.GetWorldPosition()) <= 8.0 {
        EdgerunnersEncounterCorpoAndFaraday.DropOzobApartmentBigSandwich(self, gi, ozob, fb);
      }
      if !IsDefined(ozob) {
        let nowSim: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
        if (nowSim - self.m_ozobSpawnSimTime) >= 3.5 {
          // Save/reload resilience: Ozob puppet not loaded — downgrade to stage 2 so he respawns cleanly.
          EdgerunnersEncounterMotelAndEndgame.ClearOzobHangoutPrompt(self);
          EdgerunnersEncounterMotelAndEndgame.UnregisterOzobHangoutMappin(self);
          qs.SetFact(EdgerunnersFacts.OzobHangoutStage(), 2);
        }
        return;
      }
      if ozob.IsDead() {
        EdgerunnersEncounterMotelAndEndgame.ClearOzobHangoutPrompt(self);
        EdgerunnersEncounterMotelAndEndgame.UnregisterOzobHangoutMappin(self);
        return;
      }

      if !self.m_hasOzobHangoutMappin {
        EdgerunnersEncounterMotelAndEndgame.RegisterOzobHangoutMappin(self, ozob);
      }

      let distOzob: Float = Vector4.Distance(vPos, ozob.GetWorldPosition());
      if !inCombat && distOzob <= EdgerunnersConfig.OzobHangoutInteractRadius() {
        EdgerunnersEncounterMotelAndEndgame.ShowOzobHangoutPrompt(self);
      } else if inCombat || distOzob > EdgerunnersConfig.OzobHangoutClearHubRadius() {
        EdgerunnersEncounterMotelAndEndgame.ClearOzobHangoutPrompt(self);
      }
    }
  }

  public static func FindPendingWaveIndex(self: ref<EdgerunnersEncounterSystem>, requestID: Uint32) -> Int32 {
    let i: Int32 = 0;
    while i < ArraySize(self.m_pendingWaveRequests) {
      if IsDefined(self.m_pendingWaveRequests[i]) && self.m_pendingWaveRequests[i].requestID == requestID {
        return i;
      }
      i += 1;
    }
    return -1;
  }

  public static func GetLocalPlayer(self: ref<EdgerunnersEncounterSystem>) -> ref<GameObject> {
    let ps: ref<PlayerSystem> = GameInstance.GetPlayerSystem(self.GetGameInstance());
    if !IsDefined(ps) {
      return null;
    }
    let controlled: ref<GameObject> = ps.GetLocalPlayerControlledGameObject();
    if IsDefined(controlled) {
      return controlled;
    }
    return ps.GetLocalPlayerMainGameObject();
  }

  public static func DebugLog(self: ref<EdgerunnersEncounterSystem>, msg: String) -> Void {
    if EdgerunnersConfig.EnableDebugLogging() {
      ScriptLog(s"[Edgerunners2076:Encounter] \(msg)");
    }
  }

}
