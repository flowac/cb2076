module Edgerunners2076

// =============================================================================
// Apartments, Safe-Zone Bypass, H10 Pills & MaxTac Raids
// Static domain module for EdgerunnersEncounterSystem (REDscript 1.0.5 safe).
// =============================================================================

public abstract class EdgerunnersEncounterApartments {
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
      if EdgerunnersEncounterApartments.GetPlayerApartmentIndex(gi, player) == strictIdx {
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

  public static func HasLiveRomancePartnerInApartment(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, player: ref<GameObject>, aptIdx: Int32) -> Bool {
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

  public static func HasLiveOzobInApartment(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, qs: ref<QuestsSystem>, castSys: ref<EdgerunnersCastSystem>, aptIdx: Int32) -> Bool {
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
    return EdgerunnersEncounterApartments.GetPlayerApartmentIndex(gi, player) >= 0;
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
    return EdgerunnersEncounterApartments.IsPlayerInAnyApartment(gi, targetPlayer);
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

  public static func SetVendorShopBypassActive(self: ref<EdgerunnersEncounterSystem>, active: Bool) -> Void {
    self.m_inVendorShop = active;
    self.m_safeZoneBypassCacheValid = false;
  }

  public static func InvalidateSafeZoneBypassCache(self: ref<EdgerunnersEncounterSystem>) -> Void {
    self.m_safeZoneBypassCacheValid = false;
  }

  public static func RefreshSafeZoneBypassCache(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, player: ref<GameObject>) -> Bool {
    let val: Bool = false;
    if GameInstance.IsValid(gi) && IsDefined(player) && !EdgerunnersEncounterApartments.IsModWeaponLockoutActive(gi) {
      let playerPuppet: ref<PlayerPuppet> = player as PlayerPuppet;
      if IsDefined(playerPuppet) && PlayerPuppet.GetSceneTier(playerPuppet) <= EnumInt(GameplayTier.Tier2_StagedGameplay) {
        if EdgerunnersEncounterApartments.IsPlayerInMikoshiEscapeCombat(gi)
          || EdgerunnersEncounterApartments.IsPlayerInAnyApartment(gi, player)
          || EdgerunnersEncounterApartments.IsPlayerInStaticShopAnchor(player)
          || self.m_inVendorShop {
          val = true;
        }
      }
    }
    self.m_safeZoneBypassCached = val;
    self.m_safeZoneBypassCacheValid = true;
    return val;
  }

  public static func IsPlayerInVendorShop(gi: GameInstance, player: ref<GameObject>) -> Bool {
    if !GameInstance.IsValid(gi) || !IsDefined(player) {
      return false;
    }
    if EdgerunnersEncounterApartments.IsModWeaponLockoutActive(gi) {
      return false;
    }
    let playerPuppet: ref<PlayerPuppet> = player as PlayerPuppet;
    if !IsDefined(playerPuppet) || PlayerPuppet.GetSceneTier(playerPuppet) > EnumInt(GameplayTier.Tier2_StagedGameplay) {
      return false;
    }

    if EdgerunnersEncounterApartments.IsPlayerInStaticShopAnchor(player) {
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
    if EdgerunnersEncounterApartments.IsModWeaponLockoutActive(gi) {
      return false;
    }
    let playerPuppet: ref<PlayerPuppet> = player as PlayerPuppet;
    if !IsDefined(playerPuppet) || PlayerPuppet.GetSceneTier(playerPuppet) > EnumInt(GameplayTier.Tier2_StagedGameplay) {
      return false;
    }
    if EdgerunnersEncounterApartments.IsPlayerInMikoshiEscapeCombat(gi) {
      return true;
    }
    return EdgerunnersEncounterApartments.IsPlayerInAnyApartment(gi, player)
      || EdgerunnersEncounterApartments.IsPlayerInVendorShop(gi, player);
  }

  public static func IsPlayerInSafeZoneBypassAreaCached(gi: GameInstance, player: ref<GameObject>) -> Bool {
    if !GameInstance.IsValid(gi) || !IsDefined(player) {
      return false;
    }
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
    if !IsDefined(encSys) {
      return false;
    }
    if encSys.m_safeZoneBypassCacheValid {
      if !encSys.m_safeZoneBypassCached {
        return false;
      }
      if encSys.m_spikedBdKnockoutActive {
        return false;
      }
      let playerPuppet: ref<PlayerPuppet> = player as PlayerPuppet;
      if !IsDefined(playerPuppet) || PlayerPuppet.GetSceneTier(playerPuppet) > EnumInt(GameplayTier.Tier2_StagedGameplay) {
        return false;
      }
      return true;
    }
    return encSys.RefreshSafeZoneBypassCache(gi, player);
  }

  public static func ClearSafeZoneRestrictions(gi: GameInstance, player: ref<GameObject>) -> Void {
    if !GameInstance.IsValid(gi) || !IsDefined(player) {
      return;
    }
    if EdgerunnersEncounterApartments.IsModWeaponLockoutActive(gi) {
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
    EdgerunnersEncounterApartments.ClearSafeZoneRestrictions(gi, player);
  }

  public static func PlayerNeedsSafeZoneCleanupSignal(gi: GameInstance, player: ref<GameObject>, playerPuppet: ref<PlayerPuppet>) -> Bool {
    if PlayerPuppet.GetSceneTier(playerPuppet) == 2 {
      return true;
    }
    let psmBB: ref<IBlackboard> = GameInstance.GetBlackboardSystem(gi).GetLocalInstanced(player.GetEntityID(), GetAllBlackboardDefs().PlayerStateMachine);
    if IsDefined(psmBB) && psmBB.GetInt(GetAllBlackboardDefs().PlayerStateMachine.Zones) == EnumInt(gamePSMZones.Safe) {
      return true;
    }
    if StatusEffectSystem.ObjectHasStatusEffect(player, t"GameplayRestriction.NoWeapons")
      || StatusEffectSystem.ObjectHasStatusEffect(player, t"GameplayRestriction.NoCombat")
      || StatusEffectSystem.ObjectHasStatusEffect(player, t"GameplayRestriction.Tier2Locomotion")
      || StatusEffectSystem.ObjectHasStatusEffect(player, t"GameplayRestriction.Tier2LocomotionSlow")
      || StatusEffectSystem.ObjectHasStatusEffect(player, t"GameplayRestriction.Tier2LocomotionFast") {
      return true;
    }
    let uiSafe: ref<UISystem> = GameInstance.GetUISystem(gi);
    if IsDefined(uiSafe) && Equals(uiSafe.GetHudEntryForcedVisibility(n"player_health_bar"), worlduiEntryVisibility.ForceHide) {
      return true;
    }
    return false;
  }

  public static func TickVendorShopSafeZoneBypass(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, player: ref<GameObject>, vPos: Vector4, tickIdx: Int32) -> Void {
    let playerPuppet: ref<PlayerPuppet> = player as PlayerPuppet;
    if !IsDefined(playerPuppet)
      || EdgerunnersEncounterApartments.IsModWeaponLockoutActive(gi)
      || PlayerPuppet.GetSceneTier(playerPuppet) > EnumInt(GameplayTier.Tier2_StagedGameplay) {
      if self.m_inVendorShop {
        self.m_inVendorShop = false;
        self.m_safeZoneBypassCacheValid = false;
      }
      return;
    }

    let needsSignal: Bool = EdgerunnersEncounterApartments.PlayerNeedsSafeZoneCleanupSignal(gi, player, playerPuppet);
    let inShop: Bool = false;

    // 1) Fast O(1) static shop anchors (Vik/Misty) & cached last vendor shop bubble (zero TargetingSystem sweep).
    if EdgerunnersEncounterApartments.IsPlayerInStaticShopAnchor(player) {
      inShop = true;
    } else if self.m_hasLastVendorShopPos {
      if Vector4.Distance2D(vPos, self.m_lastVendorShopPos) <= 22.0
        && AbsF(vPos.Z - self.m_lastVendorShopPos.Z) <= 5.5 {
        inShop = true;
      } else {
        self.m_hasLastVendorShopPos = false;
        self.m_lastVendorShopPos = Vector4(0.0, 0.0, 0.0, 1.0);
      }
    }

    // 2) Only run the 22m TargetingSystem sweep when V actually shows a safe-zone/restriction signal OR on a 2.5s re-check while in a shop.
    if !inShop && (needsSignal || (self.m_inVendorShop && (tickIdx % 5 == 0))) {
      inShop = EdgerunnersEncounterApartments.IsPlayerInVendorShop(gi, player);
    }

    if inShop {
      if !self.m_inVendorShop || needsSignal {
        EdgerunnersEncounterApartments.ClearSafeZoneRestrictions(gi, player);
      }
      if !self.m_inVendorShop {
        self.m_inVendorShop = true;
        self.m_safeZoneBypassCacheValid = false;
        EdgerunnersEncounterMotelAndEndgame.DebugLog(self, s"Entered vendor shop safe-zone bypass at (\(vPos.X), \(vPos.Y), \(vPos.Z)).");
      }
    } else if self.m_inVendorShop {
      self.m_inVendorShop = false;
      self.m_safeZoneBypassCacheValid = false;
      EdgerunnersEncounterMotelAndEndgame.DebugLog(self, "Exited vendor shop safe-zone bypass.");
    }
  }

  public static func IsVanillaReginaCyberpsychoQuestId(id: String) -> Bool {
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
        if EdgerunnersEncounterApartments.IsVanillaReginaCyberpsychoQuestId(qid) && !ArrayContains(matchedIds, qid) {
          ArrayPush(matchedIds, qid);
        }
      }
      i += 1;
    }
    return ArraySize(matchedIds);
  }

  public static func GetVanillaReginaCyberpsychoCount(self: ref<EdgerunnersEncounterSystem>) -> Int32 {
    return EdgerunnersEncounterApartments.CountVanillaReginaCyberpsychos(self.GetGameInstance());
  }

  public static func IsPlayerCurrentlyInApartment(self: ref<EdgerunnersEncounterSystem>) -> Bool {
    return self.m_inApartment;
  }

  public static func GetCurrentApartmentIndex(self: ref<EdgerunnersEncounterSystem>) -> Int32 {
    return self.m_currentApartmentIdx;
  }

  public static func IsApartmentRaidPending(self: ref<EdgerunnersEncounterSystem>) -> Bool {
    return self.m_aptRaidPending;
  }

  public static func GetAliveApartmentRaidMaxTacCount(self: ref<EdgerunnersEncounterSystem>) -> Int32 {
    return EdgerunnersEncounterApartments.CountAliveAptRaidMaxTac(self);
  }

  public static func IsApartmentRaidCooldownActive(self: ref<EdgerunnersEncounterSystem>) -> Bool {
    return EdgerunnersEncounterApartments.IsApartmentRaidOnCooldown(self, self.GetGameInstance());
  }

  public static func GetApartmentRaidCooldownHoursRemaining(self: ref<EdgerunnersEncounterSystem>) -> Float {
    return EdgerunnersEncounterApartments.GetApartmentRaidCooldownRemainingHours(self, self.GetGameInstance());
  }

  public static func ArmApartmentRaidCooldown(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance) -> Void {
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

  public static func IsApartmentRaidOnCooldown(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance) -> Bool {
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

  public static func GetApartmentRaidCooldownRemainingHours(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance) -> Float {
    if !EdgerunnersEncounterApartments.IsApartmentRaidOnCooldown(self, gi) {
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

  public static func DevTriggerApartmentMaxTacRaid(self: ref<EdgerunnersEncounterSystem>) -> Bool {
    let gi: GameInstance = self.GetGameInstance();
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    let aptIdx: Int32 = EdgerunnersEncounterApartments.GetPlayerApartmentIndex(gi, player);
    if aptIdx < 0 {
      FTLog("[Edgerunners2076] DevTriggerApartmentMaxTacRaid: V is not inside any of the 5 Night City apartments.");
      if IsDefined(fb) {
        fb.ShowOnscreenMessage("Enter one of V's 5 Night City apartments first to trigger the MaxTac raid.", 3.5);
      }
      return false;
    }
    EdgerunnersEncounterApartments.CleanupApartmentRaidEncounter(self);
    self.m_inApartment = true;
    self.m_currentApartmentIdx = aptIdx;
    EdgerunnersEncounterApartments.ClearApartmentSafeZoneRestrictions(gi, player);
    EdgerunnersEncounterApartments.SpawnApartmentMaxTacRaid(self, gi, player, aptIdx, fb);
    EdgerunnersEncounterJournalAndDebug.EnsureMonitorRunning(self);
    return true;
  }

  public static func TickApartmentSystem(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, player: ref<GameObject>, vPos: Vector4, fb: ref<EdgerunnersFeedbackSystem>) -> Void {
    let qsApt: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let ozobStage: Int32 = IsDefined(qsApt) ? qsApt.GetFact(EdgerunnersFacts.OzobHangoutStage()) : 0;
    if ozobStage < 2 {
      self.m_ozobAptRaidTriggeredThisVisit = false;
    }
    let aptIdx: Int32 = EdgerunnersEncounterApartments.GetPlayerApartmentIndex(gi, player);
    if aptIdx >= 0 {
      EdgerunnersEncounterApartments.ClearApartmentSafeZoneRestrictions(gi, player);
    }

    // Strict interior apartment sub-district check for MaxTac raid arming & expiry
    // (prevents exterior fast-travel dataterms and hallways from triggering raids).
    let strictIdx: Int32 = EdgerunnersEncounterApartments.GetPlayerStrictApartmentInteriorIndex(gi, player);
    let aptMaxTacDisabled: Bool = IsDefined(qsApt) && qsApt.GetFact(EdgerunnersFacts.CfgAptMaxTacOff()) != 0;

    if strictIdx >= 0 {
      if !self.m_inApartment || self.m_currentApartmentIdx != strictIdx {
        self.m_inApartment = true;
        self.m_currentApartmentIdx = strictIdx;
        self.m_partnerRaidRolledThisVisit = false;
        let psychoLogCount: Int32 = EdgerunnersEncounterApartments.CountVanillaReginaCyberpsychos(gi);
        let onCdLog: Bool = EdgerunnersEncounterApartments.IsApartmentRaidOnCooldown(self, gi);
        let cdRemHrs: Float = onCdLog ? EdgerunnersEncounterApartments.GetApartmentRaidCooldownRemainingHours(self, gi) : 0.0;
        FTLog(s"[Edgerunners2076] Entered V's apartment interior (\(EdgerunnersConfig.PlayerApartmentName(strictIdx))): vanillaCyberpsychos=\(psychoLogCount), raidPending=\(self.m_aptRaidPending), raidActive=\(self.m_aptRaidActive), onCooldown=\(onCdLog) (remH=\(cdRemHrs)), ozobStage=\(ozobStage), ozobRaidDone=\(self.m_ozobAptRaidTriggeredThisVisit), raidCfgOff=\(aptMaxTacDisabled).");
      }

      if !self.m_aptRaidPending && !self.m_aptRaidActive {
        // 1. Ozob Raid: 100% / 10s, NEVER gated by 10-cyberpsycho count, cooldown, or CfgAptMaxTacOff.
        if !self.m_ozobAptRaidTriggeredThisVisit && EdgerunnersEncounterApartments.HasLiveOzobInApartment(self, gi, qsApt, castSys, strictIdx) {
          let ozobRoll: Int32 = RandRange(0, 100);
          if ozobRoll < EdgerunnersConfig.OzobApartmentRaidChancePercent() {
            let simTimeOzob: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
            self.m_aptRaidPending = true;
            self.m_aptRaidIsOzobTriggered = true;
            self.m_aptRaidApartmentIdx = strictIdx;
            self.m_aptRaidTriggerTime = simTimeOzob + EdgerunnersConfig.OzobApartmentRaidDelaySeconds();
            FTLog(s"[Edgerunners2076] Apartment MaxTac raid ARMED (Ozob physically inside: 100%, delay=10s, apt=\(EdgerunnersConfig.PlayerApartmentName(strictIdx))).");
          }
        } else if !aptMaxTacDisabled && !self.m_partnerRaidRolledThisVisit && !EdgerunnersEncounterApartments.IsApartmentRaidOnCooldown(self, gi) {
          // 2. Normal Partner Raid: 30% / 10s, ONLY when a live romance partner (Panam/Judy/River/Kerry)
          // is physically inside the apartment AND >10 vanilla cyberpsychos cleared (ZERO raids when alone).
          let psychoCount: Int32 = EdgerunnersEncounterApartments.CountVanillaReginaCyberpsychos(gi);
          if psychoCount > EdgerunnersConfig.ApartmentRaidMinVanillaCyberpsychos()
            && EdgerunnersEncounterApartments.HasLiveRomancePartnerInApartment(self, gi, player, strictIdx) {
            self.m_partnerRaidRolledThisVisit = true;
            let roll: Int32 = RandRange(0, 100);
            if roll < EdgerunnersConfig.ApartmentRaidChancePercent() {
              let simTime: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
              self.m_aptRaidPending = true;
              self.m_aptRaidIsOzobTriggered = false;
              self.m_aptRaidApartmentIdx = strictIdx;
              self.m_aptRaidTriggerTime = simTime + EdgerunnersConfig.ApartmentRaidDelaySec();
              FTLog(s"[Edgerunners2076] Apartment MaxTac raid ARMED (partner physically inside, apt=\(EdgerunnersConfig.PlayerApartmentName(strictIdx)), roll=\(roll) < 30, cyberpsychos=\(psychoCount) > 10, delay=10s).");
            }
          }
        }
      }
    } else if self.m_inApartment {
      self.m_inApartment = false;
      self.m_currentApartmentIdx = -1;
      self.m_partnerRaidRolledThisVisit = false;
      if self.m_aptRaidPending {
        self.m_aptRaidPending = false;
        self.m_aptRaidIsOzobTriggered = false;
        self.m_aptRaidApartmentIdx = -1;
        self.m_aptRaidTriggerTime = 0.0;
        FTLog("[Edgerunners2076] Apartment MaxTac raid timer cancelled (V left apartment interior before breach).");
      }
    }

    if self.m_aptRaidPending {
      if (aptMaxTacDisabled && !self.m_aptRaidIsOzobTriggered) || strictIdx < 0 || strictIdx != self.m_aptRaidApartmentIdx {
        self.m_aptRaidPending = false;
        self.m_aptRaidIsOzobTriggered = false;
        self.m_aptRaidApartmentIdx = -1;
        self.m_aptRaidTriggerTime = 0.0;
      } else if EngineTime.ToFloat(GameInstance.GetSimTime(gi)) >= self.m_aptRaidTriggerTime {
        let targetApt: Int32 = self.m_aptRaidApartmentIdx;
        let isOzobRaid: Bool = self.m_aptRaidIsOzobTriggered;
        self.m_aptRaidPending = false;
        self.m_aptRaidTriggerTime = 0.0;
        let guestStillInside: Bool = isOzobRaid
          ? EdgerunnersEncounterApartments.HasLiveOzobInApartment(self, gi, qsApt, castSys, targetApt)
          : EdgerunnersEncounterApartments.HasLiveRomancePartnerInApartment(self, gi, player, targetApt);
        if !guestStillInside {
          self.m_aptRaidIsOzobTriggered = false;
          self.m_aptRaidApartmentIdx = -1;
          FTLog("[Edgerunners2076] Apartment MaxTac raid cancelled at timer expiry (guest no longer physically inside).");
        } else {
          if isOzobRaid {
            self.m_ozobAptRaidTriggeredThisVisit = true;
          }
          EdgerunnersEncounterApartments.SpawnApartmentMaxTacRaid(self, gi, player, targetApt, fb);
        }
      }
    }

    EdgerunnersEncounterApartments.TickH10BoxingBot(self, gi, player, vPos, aptIdx, strictIdx, fb);
    EdgerunnersEncounterApartments.TickH10DeskPills(self, gi, player, vPos, aptIdx, qsApt, fb);

    if self.m_aptRaidActive {
      let raidAnchor: Vector4 = EdgerunnersConfig.PlayerApartmentAnchorPosition(self.m_aptRaidApartmentIdx >= 0 ? self.m_aptRaidApartmentIdx : 0);
      if Vector4.Distance2D(vPos, raidAnchor) > EdgerunnersConfig.ApartmentRaidDespawnRadius2D()
        || AbsF(vPos.Z - raidAnchor.Z) > EdgerunnersConfig.ApartmentRaidDespawnHalfHeightZ() {
        FTLog("[Edgerunners2076] V left apartment raid zone; despawning apartment MaxTac raid.");
        EdgerunnersEncounterApartments.CleanupApartmentRaidEncounter(self);
        return;
      }
      if ArraySize(self.m_pendingAptRaidRequests) == 0 && EdgerunnersEncounterApartments.CountAliveAptRaidMaxTac(self) == 0 {
        self.m_aptRaidActive = false;
        self.m_aptRaidApartmentIdx = -1;
        self.m_aptRaidCombatRefreshTicks = 0;
        self.m_ozobAptRaidPromoted = false;
        self.m_aptRaidIsOzobTriggered = false;
        ArrayClear(self.m_aptRaidMaxTac);
        FTLog("[Edgerunners2076] Apartment MaxTac raid neutralized.");
        return;
      }
      self.m_aptRaidCombatRefreshTicks += 1;
      if self.m_aptRaidCombatRefreshTicks >= 4 {
        self.m_aptRaidCombatRefreshTicks = 0;
        EdgerunnersEncounterApartments.RefreshApartmentRaidCombat(self, player);
      }
    }
  }

  public static func DespawnH10BoxingBot(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    if IsDefined(pss) {
      if self.m_h10BoxingBotRequestID != 0u {
        pss.CancelSpawnRequest(self.m_h10BoxingBotRequestID);
      }
      if EntityID.IsDefined(self.m_h10BoxingBotID) {
        self.m_h10BoxingBotPendingDespawnID = self.m_h10BoxingBotID;
        self.m_h10BoxingBotDespawnSimTime = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
        pss.RequestDespawn(self.m_h10BoxingBotID);
      }
    }
    let emptyID: EntityID;
    self.m_h10BoxingBotRequestID = 0u;
    self.m_h10BoxingBot = null;
    self.m_h10BoxingBotID = emptyID;
    self.m_h10BoxingSparActive = false;
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207607);
  }

  public static func TryHandleH10BoxingBotDespawn(self: ref<EdgerunnersEncounterSystem>, entityID: EntityID) -> Bool {
    if EntityID.IsDefined(self.m_h10BoxingBotPendingDespawnID) && Equals(self.m_h10BoxingBotPendingDespawnID, entityID) {
      let emptyPendID: EntityID;
      self.m_h10BoxingBotPendingDespawnID = emptyPendID;
      self.m_h10BoxingBotDespawnSimTime = 0.0;
      return true;
    }
    if EntityID.IsDefined(self.m_h10BoxingBotID) && Equals(self.m_h10BoxingBotID, entityID) {
      let emptyID: EntityID;
      self.m_h10BoxingBot = null;
      self.m_h10BoxingBotID = emptyID;
      self.m_h10BoxingSparActive = false;
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207607);
      return true;
    }
    return false;
  }

  public static func PickH10BoxingBotPad(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, vPos: Vector4, out padPos: Vector4, out padYaw: Float) -> Bool {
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
      if EdgerunnersEncounterJournalAndDebug.ProbeIndoorGroundZHit(self, cx, cy, anchor.Z, hitZ) && AbsF(hitZ - anchor.Z) <= 1.8 {
        let cand: Vector4;
        cand.X = cx; cand.Y = cy; cand.Z = hitZ; cand.W = 1.0;
        let okClear: Bool = EdgerunnersEncounterApartments.HasIndoorHorizontalClearance(self, sqs, anchor, cand);
        let okOzob: Bool = !hasOzob || Vector4.Distance2D(cand, ozobPos) >= 2.0;
        let okPlayer: Bool = Vector4.Distance2D(cand, vPos) >= 2.5;
        if okClear && okOzob && okPlayer {
          padPos = cand;
          let faceRot: EulerAngles = EdgerunnersEncounterCorpoAndFaraday.ComputeFaceEulerAngles(self, cand, anchor);
          padYaw = faceRot.Yaw;
          return true;
        }
      }
      i += 1;
    }

    let fallbackZ: Float = EdgerunnersEncounterJournalAndDebug.ProbeIndoorGroundZ(self, anchor.X + 2.0, anchor.Y + 1.0, anchor.Z);
    padPos.X = anchor.X + 2.0;
    padPos.Y = anchor.Y + 1.0;
    padPos.Z = fallbackZ;
    padPos.W = 1.0;
    let fallbackAng: EulerAngles = EdgerunnersEncounterCorpoAndFaraday.ComputeFaceEulerAngles(self, padPos, anchor);
    padYaw = fallbackAng.Yaw;
    return true;
  }

  public static func SpawnH10BoxingBot(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, vPos: Vector4) -> Void {
    if self.m_h10BoxingBotRequestID != 0u || IsDefined(self.m_h10BoxingBot) {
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
    EdgerunnersEncounterApartments.PickH10BoxingBotPad(self, gi, vPos, padPos, padYaw);
    self.m_h10BoxingPadPos = padPos;
    self.m_h10BoxingPadYaw = padYaw;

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
      self.m_h10BoxingBotRequestID = reqID;
      FTLog(s"[Edgerunners2076] SpawnH10BoxingBot: queued Coach Fred boxing bot at (\(padPos.X), \(padPos.Y), \(padPos.Z)), reqID=\(reqID).");
    }
  }

  public static func TryHandleH10BoxingBotSpawnFinished(self: ref<EdgerunnersEncounterSystem>, requestResult: SpawnRequestResult) -> Bool {
    if self.m_h10BoxingBotRequestID == 0u || requestResult.requestID != self.m_h10BoxingBotRequestID {
      return false;
    }
    self.m_h10BoxingBotRequestID = 0u;
    let gi: GameInstance = self.GetGameInstance();
    let nowSim: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    if !requestResult.success || ArraySize(requestResult.spawnedObjects) == 0 {
      self.m_h10BoxingBotNextSpawnSimTime = nowSim + 5.0;
      FTLog(s"[Edgerunners2076] TryHandleH10BoxingBotSpawnFinished: spawn failed/empty (success=\(requestResult.success), count=\(ArraySize(requestResult.spawnedObjects))); backing off 5.0s.");
      return true;
    }
    let bot: ref<NPCPuppet> = requestResult.spawnedObjects[0] as NPCPuppet;
    if !IsDefined(bot) {
      self.m_h10BoxingBotNextSpawnSimTime = nowSim + 5.0;
      return true;
    }
    if !self.m_inApartment || self.m_currentApartmentIdx != 0 || self.m_aptRaidPending || self.m_aptRaidActive {
      let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
      if IsDefined(pss) {
        self.m_h10BoxingBotPendingDespawnID = bot.GetEntityID();
        self.m_h10BoxingBotDespawnSimTime = nowSim;
        pss.RequestDespawn(bot.GetEntityID());
      }
      return true;
    }

    self.m_h10BoxingBot = bot;
    self.m_h10BoxingBotID = bot.GetEntityID();
    self.m_h10BoxingSparActive = false;

    let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(gi);
    if IsDefined(tp) {
      let padRot: EulerAngles;
      padRot.Pitch = 0.0;
      padRot.Roll = 0.0;
      padRot.Yaw = self.m_h10BoxingPadYaw;
      tp.Teleport(bot, self.m_h10BoxingPadPos, padRot);
    }
    AISquadHelper.LeaveAllSquads(bot);
    bot.SetIsDefeatMechanicActive(false);

    let gms: ref<GodModeSystem> = GameInstance.GetGodModeSystem(gi);
    if IsDefined(gms) {
      gms.AddGodMode(self.m_h10BoxingBotID, gameGodModeType.Invulnerable, n"Edgerunners2076_BoxingStandby");
    }
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
    let botAgent: ref<AttitudeAgent> = bot.GetAttitudeAgent();
    if IsDefined(botAgent) {
      botAgent.SetAttitudeGroup(n"neutral");
      if IsDefined(player) && IsDefined(player.GetAttitudeAgent()) {
        botAgent.SetAttitudeTowards(player.GetAttitudeAgent(), EAIAttitude.AIA_Friendly);
        player.GetAttitudeAgent().SetAttitudeTowards(botAgent, EAIAttitude.AIA_Friendly);
      }
    }
    NPCPuppet.ChangeHighLevelState(bot, gamedataNPCHighLevelState.Relaxed);
    FTLog(s"[Edgerunners2076] TryHandleH10BoxingBotSpawnFinished: H10 Coach Fred boxing bot ready in standby at (\(self.m_h10BoxingPadPos.X), \(self.m_h10BoxingPadPos.Y), \(self.m_h10BoxingPadPos.Z)).");
    return true;
  }

  public static func ShowH10BoxingBotPrompt(self: ref<EdgerunnersEncounterSystem>) -> Void {
    if EdgerunnersEncounterJournalAndDebug.IsCustomDialogLiveOnBlackboard(self, 207607) {
      return;
    }
    let c0: ListChoiceData;
    c0.inputActionName = n"None";
    c0.localizedName = "Start Sparring Match";
    ChoiceTypeWrapper.SetType(c0.type, gameinteractionsChoiceType.QuestImportant);
    let choices: array<ListChoiceData>;
    ArrayPush(choices, c0);
    EdgerunnersEncounterJournalAndDebug.ShowScrollableDialogHub(self, 207607, "Boxing Bot", choices, 0);
  }

  public static func HandleH10BoxingBotChoice(self: ref<EdgerunnersEncounterSystem>, selIdx: Int32) -> Void {
    if selIdx != 0 {
      return;
    }
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207607);
    let gi: GameInstance = self.GetGameInstance();
    let player: ref<GameObject> = EdgerunnersEncounterMotelAndEndgame.GetLocalPlayer(self);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if !IsDefined(player) || !IsDefined(self.m_h10BoxingBot) || self.m_aptRaidPending || self.m_aptRaidActive {
      return;
    }
    EdgerunnersEncounterApartments.StartH10BoxingSpar(self, gi, player, fb);
  }

  public static func StartH10BoxingSpar(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, player: ref<GameObject>, fb: ref<EdgerunnersFeedbackSystem>) -> Void {
    let bot: ref<NPCPuppet> = self.m_h10BoxingBot;
    if !IsDefined(bot) || !IsDefined(player) {
      return;
    }
    let sps: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(gi);
    if IsDefined(sps) {
      sps.RequestSettingStatPoolValue(Cast<StatsObjectID>(self.m_h10BoxingBotID), gamedataStatPoolType.Health, 100.0, null, true, true);
    }
    let gms: ref<GodModeSystem> = GameInstance.GetGodModeSystem(gi);
    if IsDefined(gms) {
      gms.RemoveGodMode(self.m_h10BoxingBotID, gameGodModeType.Invulnerable, n"Edgerunners2076_BoxingStandby");
      gms.AddGodMode(self.m_h10BoxingBotID, gameGodModeType.Immortal, n"Edgerunners2076_BoxingSparring");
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

    self.m_h10BoxingSparActive = true;
    EdgerunnersEncounterJournalAndDebug.EnsureMonitorRunning(self);
    if IsDefined(fb) {
      fb.ShowWarningBanner("SPARRING MATCH STARTED - KNOCK THE BOT DOWN TO 5%!", 3.5, SimpleMessageType.Neutral, false);
    }
    FTLog("[Edgerunners2076] StartH10BoxingSpar: sparring match started with H10 Coach Fred boxing bot.");
  }

  public static func EndH10BoxingSpar(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, player: ref<GameObject>, fb: ref<EdgerunnersFeedbackSystem>, bannerMsg: String, restoreVHp: Bool) -> Void {
    self.m_h10BoxingSparActive = false;
    self.m_h10BoxingMatchEndSimTime = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207607);

    let bot: ref<NPCPuppet> = self.m_h10BoxingBot;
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
        gms.RemoveGodMode(self.m_h10BoxingBotID, gameGodModeType.Immortal, n"Edgerunners2076_BoxingSparring");
        gms.AddGodMode(self.m_h10BoxingBotID, gameGodModeType.Invulnerable, n"Edgerunners2076_BoxingStandby");
      }
      NPCPuppet.ChangeHighLevelState(bot, gamedataNPCHighLevelState.Relaxed);

      let sps: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(gi);
      if IsDefined(sps) {
        sps.RequestSettingStatPoolValue(Cast<StatsObjectID>(self.m_h10BoxingBotID), gamedataStatPoolType.Health, 100.0, null, true, true);
      }

      let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(gi);
      if IsDefined(tp) {
        let padRot: EulerAngles;
        padRot.Pitch = 0.0;
        padRot.Roll = 0.0;
        padRot.Yaw = self.m_h10BoxingPadYaw;
        tp.Teleport(bot, self.m_h10BoxingPadPos, padRot);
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

  public static func TickH10BoxingBot(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, player: ref<GameObject>, vPos: Vector4, aptIdx: Int32, strictIdx: Int32, fb: ref<EdgerunnersFeedbackSystem>) -> Void {
    let nowSim: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    if EntityID.IsDefined(self.m_h10BoxingBotPendingDespawnID) && (nowSim - self.m_h10BoxingBotDespawnSimTime) >= 6.0 {
      let emptyExpID: EntityID;
      self.m_h10BoxingBotPendingDespawnID = emptyExpID;
      self.m_h10BoxingBotDespawnSimTime = 0.0;
    }

    // Despawn on leaving broad apartment zone OR while a MaxTac raid is pending/active.
    if aptIdx != 0 || self.m_aptRaidPending || self.m_aptRaidActive {
      if self.m_h10BoxingSparActive {
        EdgerunnersEncounterApartments.EndH10BoxingSpar(self, gi, player, fb, "SPARRING ABORTED - MAXTAC BREACH!", false);
      }
      if IsDefined(self.m_h10BoxingBot) || self.m_h10BoxingBotRequestID != 0u || self.m_h10BoxingSparActive {
        EdgerunnersEncounterApartments.DespawnH10BoxingBot(self);
      }
      return;
    }

    if !IsDefined(self.m_h10BoxingBot) {
      // Spawn ONLY when strictly inside H10 interior (strictIdx == 0) matching TryHandleH10BoxingBotSpawnFinished!
      if strictIdx == 0
        && self.m_h10BoxingBotRequestID == 0u
        && !EntityID.IsDefined(self.m_h10BoxingBotPendingDespawnID)
        && nowSim >= self.m_h10BoxingBotNextSpawnSimTime {
        EdgerunnersEncounterApartments.SpawnH10BoxingBot(self, gi, vPos);
      }
      return;
    }

    let bot: ref<NPCPuppet> = self.m_h10BoxingBot;
    let botAgent: ref<AttitudeAgent> = bot.GetAttitudeAgent();

    // Keep mutual AIA_Neutral with live Ozob hangout puppet.
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let ozob: ref<NPCPuppet> = IsDefined(castSys) ? castSys.GetLivePuppetForRole(EdgerunnersCastRole.Ozob) : null;
    if IsDefined(ozob) && !ozob.IsDead() && !ScriptedPuppet.IsDefeated(ozob) && IsDefined(botAgent) && IsDefined(ozob.GetAttitudeAgent()) {
      botAgent.SetAttitudeTowards(ozob.GetAttitudeAgent(), EAIAttitude.AIA_Neutral);
      ozob.GetAttitudeAgent().SetAttitudeTowards(botAgent, EAIAttitude.AIA_Neutral);
    }

    // Non-sparring standby pacification: enforce AIA_Friendly + clear player threat + Relaxed every tick.
    if !self.m_h10BoxingSparActive {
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

    if self.m_h10BoxingSparActive {
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207607);
      let sps: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(gi);
      if IsDefined(sps) {
        let botHpPct: Float = sps.GetStatPoolValue(Cast<StatsObjectID>(self.m_h10BoxingBotID), gamedataStatPoolType.Health, true);
        let playerHpPct: Float = sps.GetStatPoolValue(Cast<StatsObjectID>(player.GetEntityID()), gamedataStatPoolType.Health, true);
        if botHpPct <= 6.0 {
          EdgerunnersEncounterApartments.EndH10BoxingSpar(self, gi, player, fb, "SPARRING MATCH WON! - REMATCH READY", true);
          return;
        }
        if playerHpPct <= 16.0 {
          EdgerunnersEncounterApartments.EndH10BoxingSpar(self, gi, player, fb, "BOXING BOT WINS - REMATCH READY!", true);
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
      && !EdgerunnersEncounterJournalAndDebug.IsCustomDialogLiveOnBlackboard(self, 207603) && !ozobCloser
      && (now - self.m_h10BoxingMatchEndSimTime) >= 1.5 {
      EdgerunnersEncounterApartments.ShowH10BoxingBotPrompt(self);
    } else if distBot > EdgerunnersConfig.H10BoxingBotClearHubRadius() || dzBot > 2.5
      || EdgerunnersEncounterJournalAndDebug.IsCustomDialogLiveOnBlackboard(self, 207603) || ozobCloser {
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207607);
    }
  }

  public static func ToggleH10DeskBottleEntityVisible(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, nodeRefStr: String, visible: Bool) -> Void {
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

  public static func ToggleBottleComponentsVisible(self: ref<EdgerunnersEncounterSystem>, ent: ref<Entity>, visible: Bool) -> Void {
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

  public static func OnEdgerunnersH10PillBottleAttachedRequest(self: ref<EdgerunnersEncounterSystem>, request: ref<EdgerunnersH10PillBottleAttachedRequest>) -> Void {
    if !IsDefined(request) || !IsDefined(request.obj) {
      return;
    }
    let obj: ref<GameObject> = request.obj;
    let pos: Vector4 = obj.GetWorldPosition();
    if pos.X < -1385.68 {
      self.m_h10OmegaBottleObj = obj;
    } else {
      self.m_h10PseudoBottleObj = obj;
    }
    let gi: GameInstance = self.GetGameInstance();
    if EdgerunnersStateSystem.IsPostMikoshiJohnnySuppressed(gi) {
      EdgerunnersEncounterApartments.ToggleBottleComponentsVisible(self, obj, false);
    }
  }

  public static func SetH10DeskBottlesVisible(self: ref<EdgerunnersEncounterSystem>, visible: Bool) -> Void {
    let gi: GameInstance = self.GetGameInstance();
    if IsDefined(self.m_h10OmegaBottleObj) {
      EdgerunnersEncounterApartments.ToggleBottleComponentsVisible(self, self.m_h10OmegaBottleObj, visible);
    } else {
      EdgerunnersEncounterApartments.ToggleH10DeskBottleEntityVisible(self, gi, EdgerunnersConfig.H10DeskOmegaBottleNodeRef(), visible);
    }
    if IsDefined(self.m_h10PseudoBottleObj) {
      EdgerunnersEncounterApartments.ToggleBottleComponentsVisible(self, self.m_h10PseudoBottleObj, visible);
    } else {
      EdgerunnersEncounterApartments.ToggleH10DeskBottleEntityVisible(self, gi, EdgerunnersConfig.H10DeskPseudoBottleNodeRef(), visible);
    }
  }

  public static func ShowH10DeskPillsPrompt(self: ref<EdgerunnersEncounterSystem>) -> Void {
    if EdgerunnersEncounterJournalAndDebug.IsCustomDialogLiveOnBlackboard(self, 207609) {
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
    EdgerunnersEncounterJournalAndDebug.ShowScrollableDialogHub(self, 207609, "Misty's Pills", choices, 0);
  }

  public static func HandleH10DeskPillsChoice(self: ref<EdgerunnersEncounterSystem>, selIdx: Int32) -> Void {
    if selIdx != 0 && selIdx != 1 {
      return;
    }
    EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207609);
    let gi: GameInstance = self.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let uiSys: ref<UISystem> = GameInstance.GetUISystem(gi);
    let fb: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    self.m_h10DeskPillsLastUseSimTime = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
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

  public static func TickH10DeskPills(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, player: ref<GameObject>, vPos: Vector4, aptIdx: Int32, qs: ref<QuestsSystem>, fb: ref<EdgerunnersFeedbackSystem>) -> Void {
    if aptIdx != 0 {
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207609);
      return;
    }
    let eligible: Bool = IsDefined(qs)
      && qs.GetFact(n"q101_done") >= 1
      && qs.GetFact(EdgerunnersFacts.MikoshiFirstDone()) == 0
      && !EdgerunnersStateSystem.IsPostMikoshiJohnnySuppressed(gi);
    if !eligible {
      EdgerunnersEncounterApartments.SetH10DeskBottlesVisible(self, false);
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207609);
      return;
    }

    EdgerunnersEncounterApartments.SetH10DeskBottlesVisible(self, true);
    let now: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    let busy: Bool = self.m_aptRaidActive
      || self.m_h10BoxingSparActive
      || EdgerunnersEncounterJournalAndDebug.IsCustomDialogLiveOnBlackboard(self, 207603)
      || EdgerunnersEncounterJournalAndDebug.IsCustomDialogLiveOnBlackboard(self, 207607)
      || (now - self.m_h10DeskPillsLastUseSimTime) < 1.5;
    if busy {
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207609);
      return;
    }

    let deskPos: Vector4 = EdgerunnersConfig.H10DeskPillsAnchorPosition();
    let distDesk: Float = Vector4.Distance2D(vPos, deskPos);
    let dzDesk: Float = AbsF(vPos.Z - 123.07);
    if distDesk <= 1.45 && dzDesk <= 1.6 {
      EdgerunnersEncounterApartments.ShowH10DeskPillsPrompt(self);
    } else if distDesk > 1.70 || dzDesk > 1.6 {
      EdgerunnersEncounterJournalAndDebug.ClearScrollableDialogHub(self, 207609);
    }
  }

  public static func HasIndoorHorizontalClearance(self: ref<EdgerunnersEncounterSystem>, sqs: ref<SpatialQueriesSystem>, anchor: Vector4, cand: Vector4) -> Bool {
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

  public static func PickApartmentRaidSpawnPoints(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, anchor: Vector4, vPos: Vector4) -> array<Vector4> {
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
      if EdgerunnersEncounterJournalAndDebug.ProbeIndoorGroundZHit(self, cx, cy, anchor.Z, hitZ) && AbsF(hitZ - anchor.Z) <= 2.0 {
        let cand: Vector4;
        cand.X = cx; cand.Y = cy; cand.Z = hitZ + 0.05; cand.W = 1.0;
        if EdgerunnersEncounterApartments.HasIndoorHorizontalClearance(self, sqs, anchor, cand) {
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
      if EdgerunnersEncounterApartments.IsPointSpacedFromList(self, preferred[p], chosen, 1.4) {
        ArrayPush(chosen, preferred[p]);
      }
      p += 1;
    }
    let f: Int32 = 0;
    while f < ArraySize(fallback) && ArraySize(chosen) < 4 {
      if EdgerunnersEncounterApartments.IsPointSpacedFromList(self, fallback[f], chosen, 1.2) {
        ArrayPush(chosen, fallback[f]);
      }
      f += 1;
    }
    let anchorZ: Float = EdgerunnersEncounterJournalAndDebug.ProbeIndoorGroundZ(self, anchor.X, anchor.Y, anchor.Z);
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

  public static func IsPointSpacedFromList(self: ref<EdgerunnersEncounterSystem>, pt: Vector4, list: array<Vector4>, minSpacing: Float) -> Bool {
    let i: Int32 = 0;
    while i < ArraySize(list) {
      if Vector4.Distance2D(pt, list[i]) < minSpacing {
        return false;
      }
      i += 1;
    }
    return true;
  }

  public static func TryPickHallwayBreachSpawnPoints(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, player: ref<GameObject>, anchor: Vector4, out points: array<Vector4>, out frontDoor: ref<Door>) -> Bool {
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
              if EdgerunnersEncounterJournalAndDebug.ProbeIndoorGroundZHit(self, cx, cy, doorPos.Z, hitZ) && AbsF(hitZ - doorPos.Z) <= 1.5 {
                let cand: Vector4;
                cand.X = cx;
                cand.Y = cy;
                cand.Z = hitZ + 0.05;
                cand.W = 1.0;
                if EdgerunnersEncounterApartments.HasIndoorHorizontalClearance(self, sqs, clearOrigin, cand)
                  && EdgerunnersEncounterApartments.IsPointSpacedFromList(self, cand, candPts, 1.0) {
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

  public static func SpawnApartmentMaxTacRaid(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, player: ref<GameObject>, aptIdx: Int32, fb: ref<EdgerunnersFeedbackSystem>) -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    if !IsDefined(pss) || !IsDefined(player) {
      return;
    }

    let anchor: Vector4 = EdgerunnersConfig.PlayerApartmentAnchorPosition(aptIdx);
    let vPos: Vector4 = player.GetWorldPosition();
    let points: array<Vector4>;
    let frontDoor: ref<Door>;
    let useHallway: Bool = EdgerunnersEncounterApartments.TryPickHallwayBreachSpawnPoints(self, gi, player, anchor, points, frontDoor);
    if useHallway && IsDefined(frontDoor) {
      EdgerunnersEncounterMotelAndEndgame.ForceOpenDoorHard(self, gi, frontDoor, "AptRaidFrontDoor");
    } else {
      useHallway = false;
      points = EdgerunnersEncounterApartments.PickApartmentRaidSpawnPoints(self, gi, anchor, vPos);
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
        ArrayPush(self.m_pendingAptRaidRequests, pending);
        queuedCount += 1;
      }
      i += 1;
    }

    if queuedCount == 0 {
      self.m_aptRaidIsOzobTriggered = false;
      FTLog(s"[Edgerunners2076] SpawnApartmentMaxTacRaid: 0 spawn requests queued at \(EdgerunnersConfig.PlayerApartmentName(aptIdx)); will retry.");
      return;
    }

    self.m_aptRaidActive = true;
    self.m_aptRaidApartmentIdx = aptIdx;
    self.m_aptRaidCombatRefreshTicks = 0;
    if !self.m_aptRaidIsOzobTriggered {
      EdgerunnersEncounterApartments.ArmApartmentRaidCooldown(self, gi);
    }

    if IsDefined(fb) {
      let castSysApt: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
      let ozobApt: ref<NPCPuppet> = IsDefined(castSysApt) ? castSysApt.GetLivePuppetForRole(EdgerunnersCastRole.Ozob) : null;
      let ozobAliveInApt: Bool = IsDefined(ozobApt) && !ozobApt.IsDead() && !ScriptedPuppet.IsDefeated(ozobApt);
      if (self.m_aptRaidIsOzobTriggered || ozobAliveInApt) && ozobAliveInApt && !self.m_ozobAptBreachVoPlayed {
        self.m_ozobAptBreachVoPlayed = true;
        fb.PlayWave2VoiceLine("Ozob", n"Edgerunners2076_VO_ozob_014", "MaxTac crashed our party, V?! Ha! Nobody ruins dinner night—let's blow 'em back down the hall!", "er2076_050", 5.6);
      } else {
        fb.ShowWarningBanner("MAXTAC BREACH DETECTED — APARTMENT COMPROMISED", 5.5, SimpleMessageType.Boss, true);
      }
    }
    FTLog(s"[Edgerunners2076] SpawnApartmentMaxTacRaid: spawned 4 MaxTac at \(EdgerunnersConfig.PlayerApartmentName(aptIdx)) (hallwayBreach=\(useHallway), pending=\(ArraySize(self.m_pendingAptRaidRequests))).");
  }

  public static func FindPendingAptRaidIndex(self: ref<EdgerunnersEncounterSystem>, requestID: Uint32) -> Int32 {
    let i: Int32 = 0;
    while i < ArraySize(self.m_pendingAptRaidRequests) {
      if IsDefined(self.m_pendingAptRaidRequests[i]) && self.m_pendingAptRaidRequests[i].requestID == requestID {
        return i;
      }
      i += 1;
    }
    return -1;
  }

  public static func TryHandleAptRaidSpawnFinished(self: ref<EdgerunnersEncounterSystem>, requestResult: SpawnRequestResult) -> Bool {
    let idx: Int32 = EdgerunnersEncounterApartments.FindPendingAptRaidIndex(self, requestResult.requestID);
    if idx < 0 {
      return false;
    }
    let pending: ref<EdgerunnersPendingWaveSpawn> = self.m_pendingAptRaidRequests[idx];
    ArrayErase(self.m_pendingAptRaidRequests, idx);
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

        let rec: ref<EdgerunnersWaveEnemy> = new EdgerunnersWaveEnemy();
        rec.entityID = npc.GetEntityID();
        rec.puppet = npc;
        ArrayPush(self.m_aptRaidMaxTac, rec);

        if IsDefined(player) {
          TargetTrackingExtension.InjectThreat(npc, player, 1.0);
          NPCStatesComponent.AlertPuppet(npc);
        }
      }
      i += 1;
    }
    EdgerunnersEncounterApartments.EngageOzobInApartmentRaid(self, gi, player);
    return true;
  }

  public static func EngageOzobInApartmentRaid(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, player: ref<GameObject>) -> Void {
    if !GameInstance.IsValid(gi) || !IsDefined(player) || ArraySize(self.m_aptRaidMaxTac) == 0 {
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
    if !self.m_ozobAptRaidPromoted {
      self.m_ozobAptRaidPromoted = true;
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
    while j < ArraySize(self.m_aptRaidMaxTac) {
      let e: ref<EdgerunnersWaveEnemy> = self.m_aptRaidMaxTac[j];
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

  public static func RefreshApartmentRaidCombat(self: ref<EdgerunnersEncounterSystem>, player: ref<GameObject>) -> Void {
    if !IsDefined(player) {
      return;
    }
    let i: Int32 = 0;
    while i < ArraySize(self.m_aptRaidMaxTac) {
      let e: ref<EdgerunnersWaveEnemy> = self.m_aptRaidMaxTac[i];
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
    EdgerunnersEncounterApartments.EngageOzobInApartmentRaid(self, self.GetGameInstance(), player);
  }

  public static func CountAliveAptRaidMaxTac(self: ref<EdgerunnersEncounterSystem>) -> Int32 {
    let count: Int32 = 0;
    let i: Int32 = 0;
    while i < ArraySize(self.m_aptRaidMaxTac) {
      let e: ref<EdgerunnersWaveEnemy> = self.m_aptRaidMaxTac[i];
      if IsDefined(e) && IsDefined(e.puppet) && !e.puppet.IsDead() && !ScriptedPuppet.IsDefeated(e.puppet) {
        count += 1;
      }
      i += 1;
    }
    return count;
  }

  public static func CleanupApartmentRaidEncounter(self: ref<EdgerunnersEncounterSystem>) -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(self.GetGameInstance());
    let i: Int32 = 0;
    while i < ArraySize(self.m_pendingAptRaidRequests) {
      if IsDefined(pss) && IsDefined(self.m_pendingAptRaidRequests[i]) {
        pss.CancelSpawnRequest(self.m_pendingAptRaidRequests[i].requestID);
      }
      i += 1;
    }
    ArrayClear(self.m_pendingAptRaidRequests);

    let j: Int32 = 0;
    while j < ArraySize(self.m_aptRaidMaxTac) {
      let e: ref<EdgerunnersWaveEnemy> = self.m_aptRaidMaxTac[j];
      if IsDefined(pss) && IsDefined(e) && EntityID.IsDefined(e.entityID)
        && IsDefined(e.puppet) && !e.puppet.IsDead() && !ScriptedPuppet.IsDefeated(e.puppet) {
        pss.RequestDespawn(e.entityID);
      }
      j += 1;
    }
    ArrayClear(self.m_aptRaidMaxTac);

    self.m_aptRaidPending = false;
    self.m_aptRaidIsOzobTriggered = false;
    self.m_aptRaidApartmentIdx = -1;
    self.m_aptRaidTriggerTime = 0.0;
    self.m_aptRaidActive = false;
    self.m_aptRaidCombatRefreshTicks = 0;
    self.m_ozobAptRaidPromoted = false;
  }

  public static func ApplyAptMaxTacToggle(self: ref<EdgerunnersEncounterSystem>, gi: GameInstance, disabled: Bool) -> Void {
    if !disabled || self.m_aptRaidIsOzobTriggered {
      return;
    }
    let wasActive: Bool = self.m_aptRaidActive;
    EdgerunnersEncounterApartments.CleanupApartmentRaidEncounter(self);
    if wasActive && GameInstance.IsValid(gi) {
      let prevSys: ref<PreventionSystem> = GameInstance.GetScriptableSystemsContainer(gi).Get(n"PreventionSystem") as PreventionSystem;
      if IsDefined(prevSys) {
        let req: ref<PreventionForceDeescalateRequest> = new PreventionForceDeescalateRequest();
        req.telemetryInfo = "EdgerunnersCfgRaidCancel";
        prevSys.QueueRequest(req);
      }
    }
  }

}
