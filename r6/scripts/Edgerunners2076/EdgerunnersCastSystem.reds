module Edgerunners2076

// =============================================================================
// Cast Role Enum, Custom Mappin Script Data & Runtime Tracking Structs
// Zero persistent fields; all spawned entities & mappins are transient per session.
// =============================================================================

public enum EdgerunnersCastRole {
  None = 0,
  David = 1,
  Lucy = 2,
  Maine = 3,
  Kiwi = 4,
  Panam = 5,
  Mitch = 6,
  Rogue = 7,
  Weyland = 8,
  Smasher = 9,
  Rebecca = 10,
  Johnny = 11,
  Ozob = 12,
  Falco = 13,
  Steve = 14
}

public class EdgerunnersCastMappinData extends MappinScriptData {
  public let m_label: String;
  public let m_isHostile: Bool;
  public let m_entityID: EntityID;

  public static func Create(label: String, isHostile: Bool, entityID: EntityID) -> ref<EdgerunnersCastMappinData> {
    let d: ref<EdgerunnersCastMappinData> = new EdgerunnersCastMappinData();
    d.m_label = label;
    d.m_isHostile = isHostile;
    d.m_entityID = entityID;
    return d;
  }
}

public class EdgerunnersRebeccaGutsEquipCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersCastSystem>;
  private let m_npc: wref<NPCPuppet>;

  public static func Create(system: ref<EdgerunnersCastSystem>, npc: ref<NPCPuppet>) -> ref<EdgerunnersRebeccaGutsEquipCallback> {
    let cb: ref<EdgerunnersRebeccaGutsEquipCallback> = new EdgerunnersRebeccaGutsEquipCallback();
    cb.m_system = system;
    cb.m_npc = npc;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) && IsDefined(this.m_npc) {
      this.m_system.EquipRebeccaGutsShotgun(this.m_npc);
    }
  }
}

public class EdgerunnersLucyDavidJacketGrantCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersCastSystem>;
  private let m_npc: wref<NPCPuppet>;

  public static func Create(system: ref<EdgerunnersCastSystem>, npc: ref<NPCPuppet>) -> ref<EdgerunnersLucyDavidJacketGrantCallback> {
    let cb: ref<EdgerunnersLucyDavidJacketGrantCallback> = new EdgerunnersLucyDavidJacketGrantCallback();
    cb.m_system = system;
    cb.m_npc = npc;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) && IsDefined(this.m_npc) {
      this.m_system.GrantLucyDavidJacketItem(this.m_npc);
    }
  }
}

public class EdgerunnersWorldPinData extends MappinScriptData {
  public let m_pinLabel: String;
  public let m_isGhostPing: Bool;
  public let m_isOptional: Bool;
  public let m_isPulsing: Bool;

  public static func Create(pinLabel: String, isGhostPing: Bool, isOptional: Bool, opt isPulsing: Bool) -> ref<EdgerunnersWorldPinData> {
    let d: ref<EdgerunnersWorldPinData> = new EdgerunnersWorldPinData();
    d.m_pinLabel = pinLabel;
    d.m_isGhostPing = isGhostPing;
    d.m_isOptional = isOptional;
    d.m_isPulsing = isPulsing;
    return d;
  }
}

public class EdgerunnersPendingSpawn {
  public let requestID: Uint32;
  public let role: EdgerunnersCastRole;
  public let isHostile: Bool;
  public let usedVanillaPanamFallback: Bool;
  public let isPassiveSocial: Bool;
  public let isIsolatedNeutral: Bool;
  public let targetPos: Vector4;
  public let targetRot: EulerAngles;
  public let hasTargetTransform: Bool;
}

public class EdgerunnersSpawnedMember {
  public let entityID: EntityID;
  public let role: EdgerunnersCastRole;
  public let label: String;
  public let isHostile: Bool;
  public let isIsolatedNeutral: Bool;
  public let hasMappin: Bool;
  public let mappinID: NewMappinID;
  public let puppet: wref<NPCPuppet>;
}

public class EdgerunnersGroundSnapCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersCastSystem>;

  public static func Create(system: ref<EdgerunnersCastSystem>) -> ref<EdgerunnersGroundSnapCallback> {
    let cb: ref<EdgerunnersGroundSnapCallback> = new EdgerunnersGroundSnapCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnGroundSnapTick();
    }
  }
}

public class EdgerunnersSmasherHealthSettleCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersCastSystem>;

  public static func Create(system: ref<EdgerunnersCastSystem>) -> ref<EdgerunnersSmasherHealthSettleCallback> {
    let cb: ref<EdgerunnersSmasherHealthSettleCallback> = new EdgerunnersSmasherHealthSettleCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnSmasherHealthSettleTick();
    }
  }
}

// =============================================================================
// Live Cast Spawner, Floating Overhead Nametags & Ground-Safe Teleport System
// =============================================================================

public class EdgerunnersDavidHealthSettleCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersCastSystem>;

  public static func Create(system: ref<EdgerunnersCastSystem>) -> ref<EdgerunnersDavidHealthSettleCallback> {
    let cb: ref<EdgerunnersDavidHealthSettleCallback> = new EdgerunnersDavidHealthSettleCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnDavidHealthSettleTick();
    }
  }
}

public class EdgerunnersKiwiHealthSettleCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersCastSystem>;

  public static func Create(system: ref<EdgerunnersCastSystem>) -> ref<EdgerunnersKiwiHealthSettleCallback> {
    let cb: ref<EdgerunnersKiwiHealthSettleCallback> = new EdgerunnersKiwiHealthSettleCallback();
    cb.m_system = system;
    return cb;
  }

  public func Call() -> Void {
    if IsDefined(this.m_system) {
      this.m_system.OnKiwiHealthSettleTick();
    }
  }
}

public class EdgerunnersCastSystem extends ScriptableSystem {

  private let m_pendingSpawns: array<ref<EdgerunnersPendingSpawn>>;
  private let m_spawnedCast: array<ref<EdgerunnersSpawnedMember>>;

  // Ground-safe teleport snap state (transient only).
  private let m_groundSnapDelayID: DelayID;
  private let m_groundSnapActive: Bool;
  private let m_groundSnapX: Float;
  private let m_groundSnapY: Float;
  private let m_groundSnapApproxZ: Float;
  private let m_groundSnapYaw: Float;
  private let m_groundSnapAttemptsLeft: Int32;
  private let m_groundSnapIndoorOnly: Bool;
  private let m_lastGroundSnapHitZ: Float;
  private let m_lastGroundSnapIndoorOnly: Bool;
  private let m_lastGroundSnapSucceeded: Bool;
  private let m_isKillingPuppet: Bool;

  // Smasher, David & Kiwi starting HP scaling & 3-step post-init settle state (transient only).
  private let m_pendingSmasherHealthPercent: Float;
  private let m_smasherSettleDelayID: DelayID;
  private let m_smasherSettleEntityID: EntityID;
  private let m_smasherSettleTargetPercent: Float;
  private let m_smasherSettleStep: Int32;
  private let m_nextDavidHealthPercent: Float;
  private let m_davidSettleDelayID: DelayID;
  private let m_davidSettleEntityID: EntityID;
  private let m_davidSettleTargetPercent: Float;
  private let m_davidSettleStep: Int32;
  private let m_nextKiwiHealthPercent: Float;
  private let m_kiwiSettleDelayID: DelayID;
  private let m_kiwiSettleEntityID: EntityID;
  private let m_kiwiSettleTargetPercent: Float;
  private let m_kiwiSettleStep: Int32;

  // Transient cache of V's Ripperdoc/Mirror CharacterCustomization preset dump (never persistent).
  private let m_cachedFacePresetDump: String;
  private let m_lucyJacketDelayID: DelayID;
  private let m_rebeccaGutsDelayID: DelayID;

  public static func GetSystemName() -> CName {
    return n"Edgerunners2076.EdgerunnersCastSystem";
  }

  public static func GetInstance(gi: GameInstance) -> ref<EdgerunnersCastSystem> {
    if !GameInstance.IsValid(gi) {
      return null;
    }
    return GameInstance.GetScriptableSystemsContainer(gi).Get(EdgerunnersCastSystem.GetSystemName()) as EdgerunnersCastSystem;
  }

  public func OnAttach() -> Void {
    this.m_groundSnapDelayID = GetInvalidDelayID();
    this.m_groundSnapActive = false;
    this.m_groundSnapIndoorOnly = false;
    this.m_lastGroundSnapHitZ = 0.0;
    this.m_lastGroundSnapIndoorOnly = false;
    this.m_lastGroundSnapSucceeded = false;
    this.m_isKillingPuppet = false;
    this.m_pendingSmasherHealthPercent = 100.0;
    this.m_smasherSettleDelayID = GetInvalidDelayID();
    this.m_smasherSettleTargetPercent = 100.0;
    this.m_smasherSettleStep = 0;
    this.m_nextDavidHealthPercent = 100.0;
    this.m_davidSettleDelayID = GetInvalidDelayID();
    this.m_davidSettleTargetPercent = 100.0;
    this.m_davidSettleStep = 0;
    this.m_nextKiwiHealthPercent = 100.0;
    this.m_kiwiSettleDelayID = GetInvalidDelayID();
    this.m_kiwiSettleTargetPercent = 100.0;
    this.m_kiwiSettleStep = 0;
    this.m_cachedFacePresetDump = "";
    this.m_lucyJacketDelayID = GetInvalidDelayID();
    this.m_rebeccaGutsDelayID = GetInvalidDelayID();
  }

  private func CancelDeferredEquipmentTimers() -> Void {
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
    if IsDefined(ds) {
      if this.m_lucyJacketDelayID != GetInvalidDelayID() {
        ds.CancelDelay(this.m_lucyJacketDelayID);
      }
      if this.m_rebeccaGutsDelayID != GetInvalidDelayID() {
        ds.CancelDelay(this.m_rebeccaGutsDelayID);
      }
    }
    this.m_lucyJacketDelayID = GetInvalidDelayID();
    this.m_rebeccaGutsDelayID = GetInvalidDelayID();
  }

  public func OnDetach() -> Void {
    this.CancelGroundSnap();
    this.CancelSmasherHealthSettle();
    this.CancelDavidHealthSettle();
    this.CancelKiwiHealthSettle();
    this.CancelDeferredEquipmentTimers();
    this.m_cachedFacePresetDump = "";
    // Patch 2.51 teardown safety: never call PreventionSpawnSystem.RequestDespawn/CancelSpawnRequest in OnDetach().
    this.ClearAllTrackingWithoutDespawn();
  }

  public func OnRestored(saveVersion: Int32, gameVersion: Int32) -> Void {
    this.CancelGroundSnap();
    this.CancelSmasherHealthSettle();
    this.CancelDavidHealthSettle();
    this.CancelKiwiHealthSettle();
    this.CancelDeferredEquipmentTimers();
    this.m_cachedFacePresetDump = "";
    this.ClearAllTrackingWithoutDespawn();
  }

  public func ClearCastRoleTrackingWithoutDespawn(role: EdgerunnersCastRole) -> Void {
    this.ResetRoleHealthSettleState(role);
    let i: Int32 = ArraySize(this.m_pendingSpawns) - 1;
    while i >= 0 {
      if Equals(this.m_pendingSpawns[i].role, role) {
        ArrayErase(this.m_pendingSpawns, i);
      }
      i -= 1;
    }
    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(this.GetGameInstance());
    let j: Int32 = ArraySize(this.m_spawnedCast) - 1;
    while j >= 0 {
      let member: ref<EdgerunnersSpawnedMember> = this.m_spawnedCast[j];
      if IsDefined(member) && Equals(member.role, role) {
        if IsDefined(ms) && member.hasMappin {
          ms.UnregisterMappin(member.mappinID);
        }
        ArrayErase(this.m_spawnedCast, j);
      }
      j -= 1;
    }
  }

  // ---------------------------------------------------------------------------
  // 1. Public Zero-Arg Spawner API (CET-Safe, No Bare Lua Enum Indexing)
  // ---------------------------------------------------------------------------

  public func SpawnDavid() -> Void { this.SpawnCastMemberAtSlot(EdgerunnersCastRole.David, false, 0, 1); }
  public func SpawnLucy() -> Void { this.SpawnCastMemberAtSlot(EdgerunnersCastRole.Lucy, false, 0, 1); }
  public func SpawnMaine() -> Void { this.SpawnCastMemberAtSlot(EdgerunnersCastRole.Maine, false, 0, 1); }
  public func SpawnKiwi() -> Void { this.SpawnCastMemberAtSlot(EdgerunnersCastRole.Kiwi, false, 0, 1); }
  public func SpawnRebecca() -> Void { this.SpawnCastMemberAtSlot(EdgerunnersCastRole.Rebecca, false, 0, 1); }
  public func SpawnPanam() -> Void { this.SpawnCastMemberAtSlot(EdgerunnersCastRole.Panam, false, 0, 1); }
  public func SpawnMitch() -> Void { this.SpawnCastMemberAtSlot(EdgerunnersCastRole.Mitch, false, 0, 1); }
  public func SpawnRogue() -> Void { this.SpawnCastMemberAtSlot(EdgerunnersCastRole.Rogue, false, 0, 1); }
  public func SpawnWeyland() -> Void { this.SpawnCastMemberAtSlot(EdgerunnersCastRole.Weyland, false, 0, 1); }
  public func SpawnSmasherNeutral() -> Void { this.SpawnSmasher(false); }
  public func SpawnSmasherHostile() -> Void { this.SpawnSmasher(true); }

  public func SpawnSmasher(hostile: Bool) -> Void {
    this.SpawnCastMemberAtSlot(EdgerunnersCastRole.Smasher, hostile, 0, 1);
  }

  public func SpawnEdgerunnersCrew() -> Void {
    this.SpawnCastMemberAtSlot(EdgerunnersCastRole.David, false, 0, 5);
    this.SpawnCastMemberAtSlot(EdgerunnersCastRole.Lucy, false, 1, 5);
    this.SpawnCastMemberAtSlot(EdgerunnersCastRole.Maine, false, 2, 5);
    this.SpawnCastMemberAtSlot(EdgerunnersCastRole.Kiwi, false, 3, 5);
    this.SpawnCastMemberAtSlot(EdgerunnersCastRole.Rebecca, false, 4, 5);
  }

  public func SpawnMortalAllies() -> Void {
    this.SpawnCastMemberAtSlot(EdgerunnersCastRole.Panam, false, 0, 4);
    this.SpawnCastMemberAtSlot(EdgerunnersCastRole.Mitch, false, 1, 4);
    this.SpawnCastMemberAtSlot(EdgerunnersCastRole.Rogue, false, 2, 4);
    this.SpawnCastMemberAtSlot(EdgerunnersCastRole.Weyland, false, 3, 4);
  }

  public func SpawnFullCast() -> Void {
    this.SpawnCastMemberAtSlot(EdgerunnersCastRole.David, false, 0, 10);
    this.SpawnCastMemberAtSlot(EdgerunnersCastRole.Lucy, false, 1, 10);
    this.SpawnCastMemberAtSlot(EdgerunnersCastRole.Maine, false, 2, 10);
    this.SpawnCastMemberAtSlot(EdgerunnersCastRole.Kiwi, false, 3, 10);
    this.SpawnCastMemberAtSlot(EdgerunnersCastRole.Rebecca, false, 4, 10);
    this.SpawnCastMemberAtSlot(EdgerunnersCastRole.Panam, false, 5, 10);
    this.SpawnCastMemberAtSlot(EdgerunnersCastRole.Mitch, false, 6, 10);
    this.SpawnCastMemberAtSlot(EdgerunnersCastRole.Rogue, false, 7, 10);
    this.SpawnCastMemberAtSlot(EdgerunnersCastRole.Weyland, false, 8, 10);
    this.SpawnCastMemberAtSlot(EdgerunnersCastRole.Smasher, false, 9, 10);
  }

  public func SetNextSmasherHealthPercent(percent: Float) -> Void {
    let clamped: Float = percent;
    if clamped < 1.0 {
      clamped = 1.0;
    } else if clamped > 100.0 {
      clamped = 100.0;
    }
    this.m_pendingSmasherHealthPercent = clamped;
  }

  public func SetNextDavidHealthPercent(percent: Float) -> Void {
    let clamped: Float = percent;
    if clamped < 1.0 {
      clamped = 1.0;
    } else if clamped > 100.0 {
      clamped = 100.0;
    }
    this.m_nextDavidHealthPercent = clamped;
  }

  public func SetNextKiwiHealthPercent(percent: Float) -> Void {
    let clamped: Float = percent;
    if clamped < 1.0 {
      clamped = 1.0;
    } else if clamped > 100.0 {
      clamped = 100.0;
    }
    this.m_nextKiwiHealthPercent = clamped;
  }

  public func DespawnAllCast() -> Void {
    this.CancelSmasherHealthSettle();
    this.CancelDavidHealthSettle();
    this.CancelKiwiHealthSettle();
    this.m_pendingSmasherHealthPercent = 100.0;
    this.m_nextDavidHealthPercent = 100.0;
    this.m_nextKiwiHealthPercent = 100.0;
    let gi: GameInstance = this.GetGameInstance();
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(gi);

    let i: Int32 = 0;
    while i < ArraySize(this.m_pendingSpawns) {
      if IsDefined(pss) {
        pss.CancelSpawnRequest(this.m_pendingSpawns[i].requestID);
      }
      i += 1;
    }
    ArrayClear(this.m_pendingSpawns);

    let j: Int32 = 0;
    while j < ArraySize(this.m_spawnedCast) {
      let member: ref<EdgerunnersSpawnedMember> = this.m_spawnedCast[j];
      if IsDefined(member) {
        if IsDefined(ms) && member.hasMappin {
          ms.UnregisterMappin(member.mappinID);
        }
        if IsDefined(pss) && EntityID.IsDefined(member.entityID) {
          pss.RequestDespawn(member.entityID);
        }
      }
      j += 1;
    }
    ArrayClear(this.m_spawnedCast);
    this.DebugLog("Despawned all tracked Edgerunners 2076 cast members.");
  }

  private func ResetRoleHealthSettleState(role: EdgerunnersCastRole) -> Void {
    if Equals(role, EdgerunnersCastRole.Smasher) {
      this.CancelSmasherHealthSettle();
      this.m_pendingSmasherHealthPercent = 100.0;
    } else if Equals(role, EdgerunnersCastRole.David) {
      this.CancelDavidHealthSettle();
      this.m_nextDavidHealthPercent = 100.0;
    } else if Equals(role, EdgerunnersCastRole.Kiwi) {
      this.CancelKiwiHealthSettle();
      this.m_nextKiwiHealthPercent = 100.0;
    }
  }

  // Targeted despawn for a single cast role (leaves other cast like Afterlife Kiwi untouched).
  public func DespawnCastRole(role: EdgerunnersCastRole) -> Void {
    this.ResetRoleHealthSettleState(role);
    let gi: GameInstance = this.GetGameInstance();
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(gi);

    let i: Int32 = ArraySize(this.m_pendingSpawns) - 1;
    while i >= 0 {
      if IsDefined(this.m_pendingSpawns[i]) && Equals(this.m_pendingSpawns[i].role, role) {
        if IsDefined(pss) {
          pss.CancelSpawnRequest(this.m_pendingSpawns[i].requestID);
        }
        ArrayErase(this.m_pendingSpawns, i);
      }
      i -= 1;
    }

    let j: Int32 = ArraySize(this.m_spawnedCast) - 1;
    while j >= 0 {
      let member: ref<EdgerunnersSpawnedMember> = this.m_spawnedCast[j];
      if IsDefined(member) && Equals(member.role, role) {
        if IsDefined(ms) && member.hasMappin {
          ms.UnregisterMappin(member.mappinID);
        }
        if IsDefined(pss) && EntityID.IsDefined(member.entityID) {
          pss.RequestDespawn(member.entityID);
        }
        ArrayErase(this.m_spawnedCast, j);
      }
      j -= 1;
    }
  }

  // Dynamically flips a spawned cast member's hostile flag (overhead nametag switches cyan <-> red).
  public func SetCastRoleHostile(role: EdgerunnersCastRole, hostile: Bool) -> Void {
    let i: Int32 = 0;
    while i < ArraySize(this.m_spawnedCast) {
      let member: ref<EdgerunnersSpawnedMember> = this.m_spawnedCast[i];
      if IsDefined(member) && Equals(member.role, role) {
        member.isHostile = hostile;
      }
      i += 1;
    }
  }

  public const func GetSpawnedCastCount() -> Int32 {
    return ArraySize(this.m_spawnedCast);
  }

  public const func GetLiveSmasherHealthPercent() -> Float {
    let smasher: ref<NPCPuppet> = this.GetLivePuppetForRole(EdgerunnersCastRole.Smasher);
    if !IsDefined(smasher) || smasher.IsDead() {
      return -1.0;
    }
    let sps: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(this.GetGameInstance());
    if !IsDefined(sps) {
      return -1.0;
    }
    return sps.GetStatPoolValue(Cast<StatsObjectID>(smasher.GetEntityID()), gamedataStatPoolType.Health, true);
  }

  // ---------------------------------------------------------------------------
  // 1B. Ripperdoc / Mirror V Appearance Preset Dumper (Zero Persistent Fields)
  // ---------------------------------------------------------------------------

  public func DumpPlayerAppearancePreset() -> String {
    let ccs: ref<gameuiICharacterCustomizationSystem> = GameInstance.GetCharacterCustomizationSystem(this.GetGameInstance());
    if !IsDefined(ccs) {
      return "=== Edgerunners 2076: V Appearance Preset Dump ===\nERROR: CharacterCustomizationSystem unavailable.";
    }
    return this.BuildAppearancePresetDump(ccs, true);
  }

  public func CachePlayerAppearancePresetFromMenu() -> Void {
    let ccs: ref<gameuiICharacterCustomizationSystem> = GameInstance.GetCharacterCustomizationSystem(this.GetGameInstance());
    if !IsDefined(ccs) {
      return;
    }
    this.BuildAppearancePresetDump(ccs, false);
  }

  public static func CacheMenuPresetForObject(ownerObj: ref<GameObject>) -> Void {
    if !IsDefined(ownerObj) {
      return;
    }
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(ownerObj.GetGame());
    if IsDefined(castSys) {
      castSys.CachePlayerAppearancePresetFromMenu();
    }
  }

  private func BuildAppearancePresetDump(ccs: ref<gameuiICharacterCustomizationSystem>, allowInitFromFinalized: Bool) -> String {
    let out: String = "=== Edgerunners 2076: V Appearance Preset Dump ===\n";

    let state: ref<gameuiICharacterCustomizationState> = ccs.GetState();
    if IsDefined(state) {
      let bodyGender: String = state.IsBodyGenderMale() ? "Male" : "Female";
      let brainGender: String = state.IsBrainGenderMale() ? "Male" : "Female";
      let lp: String = TDBID.ToStringDEBUG(state.GetLifePath());
      let nudity: String = ccs.IsNudityAllowed() ? "Allowed" : "Censored";
      let hairTags: String = "";
      if state.HasTag(n"Short") { hairTags += "Short "; }
      if state.HasTag(n"Long") { hairTags += "Long "; }
      if state.HasTag(n"Dreads") { hairTags += "Dreads "; }
      if state.HasTag(n"Buzz") { hairTags += "Buzz "; }
      if Equals(hairTags, "") { hairTags = "None"; }
      out += s"State: Body=\(bodyGender) | Brain=\(brainGender) | LifePath=\(lp) | Nudity=\(nudity) | HairTags=\(hairTags)\n";
    }

    let options: array<ref<CharacterCustomizationOption>> = ccs.GetUnitedOptions(true, true, true);
    if ArraySize(options) == 0 && allowInitFromFinalized {
      ccs.InitializeOptionsFromFinalizedState();
      options = ccs.GetUnitedOptions(true, true, true);
    }

    if ArraySize(options) == 0 {
      if NotEquals(this.m_cachedFacePresetDump, "") {
        return this.m_cachedFacePresetDump;
      }
      let player: ref<GameObject> = this.GetLocalPlayer();
      if IsDefined(player) {
        out += s"PlayerAppearance: \(NameToString(player.GetCurrentAppearanceName()))\n";
      }
      out += "Options: 0 loaded on this tick. Open Ripperdoc/Mirror UI or click Dump V Face again in 0.5s.\n";
      return out;
    }

    let activeCount: Int32 = 0;
    let i: Int32 = 0;
    while i < ArraySize(options) {
      let opt: ref<CharacterCustomizationOption> = options[i];
      if IsDefined(opt) && opt.isActive && IsDefined(opt.info) {
        let partStr: String = "Head";
        if Equals(opt.bodyPart, gameuiCharacterCustomizationPart.Body) {
          partStr = "Body";
        } else if Equals(opt.bodyPart, gameuiCharacterCustomizationPart.Arms) {
          partStr = "Arms";
        }

        let slotName: String = NameToString(opt.info.name);
        let locLabel: String = this.ResolveCustomizationText(opt.info.localizedName);
        let idx0: Int32 = Cast<Int32>(opt.currIndex);
        let idx1: Int32 = idx0 + 1;
        let valDesc: String = this.FormatCustomizationOptionValue(opt.info, idx0);

        out += s"[\(partStr)] \(slotName) (\(locLabel)): #\(idx1) (idx=\(idx0)) | \(valDesc)\n";
        activeCount += 1;
      }
      i += 1;
    }

    out += s"TotalActiveOptions: \(activeCount)\n";
    this.m_cachedFacePresetDump = out;
    return out;
  }

  private const func ResolveCustomizationText(raw: String) -> String {
    if Equals(raw, "") {
      return "-";
    }
    let resolved: String = GetLocalizedText(raw);
    if Equals(resolved, "") {
      return raw;
    }
    return resolved;
  }

  private const func FormatCustomizationOptionValue(const info: ref<gameuiCharacterCustomizationInfo>, idx: Int32) -> String {
    let appInfo: ref<gameuiAppearanceInfo> = info as gameuiAppearanceInfo;
    if IsDefined(appInfo) {
      if idx >= 0 && idx < ArraySize(appInfo.definitions) {
        let def: gameuiIndexedAppearanceDefinition = appInfo.definitions[idx];
        let defName: String = NameToString(def.name);
        let defLoc: String = this.ResolveCustomizationText(def.localizedName);
        let r: Int32 = Cast<Int32>(def.color.Red);
        let g: Int32 = Cast<Int32>(def.color.Green);
        let b: Int32 = Cast<Int32>(def.color.Blue);
        let rgbStr: String = (r > 0 || g > 0 || b > 0) ? s" [RGB(\(r),\(g),\(b))]" : "";
        return s"\(defName) (\(defLoc))\(rgbStr)";
      }
      return "appearance_out_of_range";
    }

    let morphInfo: ref<gameuiMorphInfo> = info as gameuiMorphInfo;
    if IsDefined(morphInfo) {
      if idx >= 0 && idx < ArraySize(morphInfo.morphNames) {
        let mn: gameuiIndexedMorphName = morphInfo.morphNames[idx];
        let mName: String = NameToString(mn.morphName);
        let mLoc: String = this.ResolveCustomizationText(mn.localizedName);
        return s"\(mName) (\(mLoc))";
      }
      return "morph_out_of_range";
    }

    let switchInfo: ref<gameuiSwitcherInfo> = info as gameuiSwitcherInfo;
    if IsDefined(switchInfo) {
      if idx >= 0 && idx < ArraySize(switchInfo.options) {
        return this.ResolveCustomizationText(switchInfo.options[idx].localizedName);
      }
      return "switcher_out_of_range";
    }

    return "raw_index";
  }

  // ---------------------------------------------------------------------------
  // 2. Tracked Entity Lookup API (Used by MortalitySystem, Nameplates & Scanner)
  // ---------------------------------------------------------------------------

  public const func IsCastMappinEntity(entityID: EntityID) -> Bool {
    if ArraySize(this.m_spawnedCast) == 0 {
      return false;
    }
    return this.FindSpawnedIndex(entityID) >= 0;
  }

  public const func GetCastRoleByEntityID(entityID: EntityID) -> Int32 {
    let idx: Int32 = this.FindSpawnedIndex(entityID);
    if idx < 0 || !IsDefined(this.m_spawnedCast[idx]) {
      return 0;
    }
    return EnumInt(this.m_spawnedCast[idx].role);
  }

  public const func IsCastEntityHostile(entityID: EntityID) -> Bool {
    let idx: Int32 = this.FindSpawnedIndex(entityID);
    if idx < 0 || !IsDefined(this.m_spawnedCast[idx]) {
      return false;
    }
    return this.m_spawnedCast[idx].isHostile;
  }

  public const func IsTrackedFriendlyCastPuppet(npc: ref<NPCPuppet>) -> Bool {
    if !IsDefined(npc) {
      return false;
    }
    let idx: Int32 = this.FindSpawnedIndex(npc.GetEntityID());
    if idx < 0 || !IsDefined(this.m_spawnedCast[idx]) {
      return false;
    }
    return !this.m_spawnedCast[idx].isHostile
      && !this.m_spawnedCast[idx].isIsolatedNeutral
      && !Equals(this.m_spawnedCast[idx].role, EdgerunnersCastRole.Smasher)
      && !Equals(this.m_spawnedCast[idx].role, EdgerunnersCastRole.Johnny);
  }

  public const func GetLiveFriendlyCastPuppets() -> array<ref<NPCPuppet>> {
    let result: array<ref<NPCPuppet>>;
    let i: Int32 = 0;
    while i < ArraySize(this.m_spawnedCast) {
      let member: ref<EdgerunnersSpawnedMember> = this.m_spawnedCast[i];
      if IsDefined(member) && !member.isHostile && !member.isIsolatedNeutral
        && !Equals(member.role, EdgerunnersCastRole.Smasher)
        && !Equals(member.role, EdgerunnersCastRole.Johnny)
        && IsDefined(member.puppet) && !member.puppet.IsDead() {
        ArrayPush(result, member.puppet);
      }
      i += 1;
    }
    return result;
  }

  public const func GetLiveHostileCastPuppets() -> array<ref<NPCPuppet>> {
    let result: array<ref<NPCPuppet>>;
    let i: Int32 = 0;
    while i < ArraySize(this.m_spawnedCast) {
      let member: ref<EdgerunnersSpawnedMember> = this.m_spawnedCast[i];
      if IsDefined(member) && member.isHostile && IsDefined(member.puppet) && !member.puppet.IsDead() {
        ArrayPush(result, member.puppet);
      }
      i += 1;
    }
    return result;
  }

  public const func GetLivePuppetForRole(role: EdgerunnersCastRole) -> ref<NPCPuppet> {
    let i: Int32 = ArraySize(this.m_spawnedCast) - 1;
    while i >= 0 {
      let member: ref<EdgerunnersSpawnedMember> = this.m_spawnedCast[i];
      if IsDefined(member) && Equals(member.role, role) && IsDefined(member.puppet) && !member.puppet.IsDead() {
        return member.puppet;
      }
      i -= 1;
    }
    return null;
  }

  // Computes dynamic status-aware label for a tracked EntityID ([DOWNED Ns] / [DEAD]).
  public const func GetCastLabelByEntityID(entityID: EntityID) -> String {
    let idx: Int32 = this.FindSpawnedIndex(entityID);
    if idx < 0 || !IsDefined(this.m_spawnedCast[idx]) {
      return "";
    }
    let member: ref<EdgerunnersSpawnedMember> = this.m_spawnedCast[idx];
    let isDead: Bool = IsDefined(member.puppet) && member.puppet.IsDead();
    return this.FormatDynamicLabel(member.role, isDead);
  }

  public const func GetCastLabelForEntity(entityID: EntityID) -> String {
    return this.GetCastLabelByEntityID(entityID);
  }

  public const func GetCastLabelByIdAndRecord(entityID: EntityID, recordID: TweakDBID) -> String {
    let label: String = this.GetCastLabelByEntityID(entityID);
    if NotEquals(label, "") {
      return label;
    }
    let role: EdgerunnersCastRole = this.ResolveRoleFromCustomRecord(recordID);
    if !Equals(role, EdgerunnersCastRole.None) {
      return this.FormatDynamicLabel(role, false);
    }
    return "";
  }

  public const func GetCastLabelForPuppet(puppet: ref<GameObject>) -> String {
    if !IsDefined(puppet) {
      return "";
    }
    let label: String = this.GetCastLabelByEntityID(puppet.GetEntityID());
    if NotEquals(label, "") {
      return label;
    }
    let npc: ref<NPCPuppet> = puppet as NPCPuppet;
    if IsDefined(npc) {
      let role: EdgerunnersCastRole = this.ResolveRoleFromCustomRecord(npc.GetRecordID());
      if !Equals(role, EdgerunnersCastRole.None) {
        return this.FormatDynamicLabel(role, npc.IsDead());
      }
    }
    return "";
  }

  // Proper-case Kiroshi Optics Scanner / Quickhack target display names for tracked cast members
  // and custom Edgerunners2076_* records only (returns "" for all vanilla NPCs).
  public const func GetScannerDisplayNameByEntityID(entityID: EntityID) -> String {
    let idx: Int32 = this.FindSpawnedIndex(entityID);
    if idx < 0 || !IsDefined(this.m_spawnedCast[idx]) {
      return "";
    }
    return this.FormatScannerDisplayName(this.m_spawnedCast[idx].role);
  }

  public const func GetScannerDisplayNameForPuppet(puppet: ref<GameObject>) -> String {
    if !IsDefined(puppet) {
      return "";
    }
    let name: String = this.GetScannerDisplayNameByEntityID(puppet.GetEntityID());
    if NotEquals(name, "") {
      return name;
    }
    let npc: ref<NPCPuppet> = puppet as NPCPuppet;
    if IsDefined(npc) {
      let role: EdgerunnersCastRole = this.ResolveRoleFromCustomRecord(npc.GetRecordID());
      if !Equals(role, EdgerunnersCastRole.None) {
        return this.FormatScannerDisplayName(role);
      }
    }
    return "";
  }

  public static func ApplyScannerNameChunkOverride(gi: GameInstance, entID: EntityID, recordID: TweakDBID) -> Void {
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    if !IsDefined(castSys) {
      return;
    }
    let scannerName: String = castSys.GetScannerDisplayNameByEntityID(entID);
    if Equals(scannerName, "") {
      let role: EdgerunnersCastRole = castSys.ResolveRoleFromCustomRecord(recordID);
      if !Equals(role, EdgerunnersCastRole.None) {
        scannerName = castSys.FormatScannerDisplayName(role);
      }
    }
    if Equals(scannerName, "") {
      return;
    }
    let scannerBB: ref<IBlackboard> = GameInstance.GetBlackboardSystem(gi).Get(GetAllBlackboardDefs().UI_ScannerModules);
    if IsDefined(scannerBB) {
      let nameChunk: ref<ScannerName> = new ScannerName();
      nameChunk.Set(scannerName);
      scannerBB.SetVariant(GetAllBlackboardDefs().UI_ScannerModules.ScannerName, ToVariant(nameChunk), true);
    }
  }

  private const func FormatScannerDisplayName(role: EdgerunnersCastRole) -> String {
    if Equals(role, EdgerunnersCastRole.David) { return "David Martinez"; }
    if Equals(role, EdgerunnersCastRole.Lucy) { return "Lucy Kushinada"; }
    if Equals(role, EdgerunnersCastRole.Maine) { return "Maine"; }
    if Equals(role, EdgerunnersCastRole.Kiwi) { return "Kiwi"; }
    if Equals(role, EdgerunnersCastRole.Rebecca) { return "Rebecca"; }
    if Equals(role, EdgerunnersCastRole.Panam) { return "Panam Palmer"; }
    if Equals(role, EdgerunnersCastRole.Mitch) { return "Mitch Anderson"; }
    if Equals(role, EdgerunnersCastRole.Rogue) { return "Rogue Amendiares"; }
    if Equals(role, EdgerunnersCastRole.Weyland) { return "Crispin Weyland"; }
    if Equals(role, EdgerunnersCastRole.Smasher) { return "Adam Smasher"; }
    if Equals(role, EdgerunnersCastRole.Johnny) { return "Johnny Silverhand"; }
    if Equals(role, EdgerunnersCastRole.Ozob) { return "Ozob Bozo"; }
    if Equals(role, EdgerunnersCastRole.Falco) { return "Falco"; }
    if Equals(role, EdgerunnersCastRole.Steve) { return "Steve"; }
    return "";
  }

  private const func FormatDynamicLabel(role: EdgerunnersCastRole, isPuppetDead: Bool) -> String {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGameInstance());

    if Equals(role, EdgerunnersCastRole.Panam) {
      if isPuppetDead || (IsDefined(qs) && qs.GetFact(EdgerunnersFacts.PanamDead()) == 1) {
        return "PANAM [DEAD]";
      }
      return "PANAM";
    }
    if Equals(role, EdgerunnersCastRole.Mitch) {
      if isPuppetDead || (IsDefined(qs) && qs.GetFact(EdgerunnersFacts.MitchDead()) == 1) {
        return "MITCH [DEAD]";
      }
      if IsDefined(qs) && qs.GetFact(EdgerunnersFacts.MitchDowned()) == 1 {
        let sec: Int32 = qs.GetFact(EdgerunnersFacts.MitchBleedoutSec());
        return s"MITCH [DOWNED \(sec)S]";
      }
      return "MITCH";
    }
    if Equals(role, EdgerunnersCastRole.Rogue) {
      if isPuppetDead || (IsDefined(qs) && qs.GetFact(EdgerunnersFacts.RogueDead()) == 1) {
        return "ROGUE [DEAD]";
      }
      return "ROGUE";
    }
    if Equals(role, EdgerunnersCastRole.Weyland) {
      if isPuppetDead || (IsDefined(qs) && qs.GetFact(EdgerunnersFacts.WeylandDead()) == 1) {
        return "WEYLAND [DEAD]";
      }
      return "WEYLAND";
    }
    if Equals(role, EdgerunnersCastRole.David) {
      if isPuppetDead || (IsDefined(qs) && qs.GetFact(EdgerunnersFacts.DavidDead()) == 1) {
        return "DAVID MARTINEZ [DEAD]";
      }
      return "DAVID MARTINEZ";
    }
    if Equals(role, EdgerunnersCastRole.Falco) {
      if isPuppetDead || (IsDefined(qs) && qs.GetFact(EdgerunnersFacts.FalcoDead()) == 1) {
        return "FALCO [DEAD]";
      }
      return "FALCO";
    }
    if Equals(role, EdgerunnersCastRole.Steve) {
      if isPuppetDead || (IsDefined(qs) && qs.GetFact(EdgerunnersFacts.SteveDead()) == 1) {
        return "STEVE [DEAD]";
      }
      return "STEVE";
    }
    if isPuppetDead {
      return s"\(this.GetDisplayLabelForRole(role)) [DEAD]";
    }
    return this.GetDisplayLabelForRole(role);
  }

  // Guaranteed 2.51 lethal teardown for a spawned cast puppet (used by menu Kill buttons & bleed-out expiry).
  public func KillCastRole(role: EdgerunnersCastRole) -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let mortSys: ref<EdgerunnersMortalitySystem> = EdgerunnersMortalitySystem.GetInstance(gi);
    if IsDefined(mortSys) && Equals(role, EdgerunnersCastRole.Mitch) {
      mortSys.CancelBleedoutForAlly(EdgerunnersAllyId.Mitch);
    }

    let i: Int32 = 0;
    while i < ArraySize(this.m_spawnedCast) {
      let member: ref<EdgerunnersSpawnedMember> = this.m_spawnedCast[i];
      if IsDefined(member) && Equals(member.role, role) && IsDefined(member.puppet) {
        this.KillCastPuppet(member.puppet);
      }
      i += 1;
    }
  }

  public func KillCastPuppet(npc: ref<NPCPuppet>) -> Void {
    if !IsDefined(npc) || this.m_isKillingPuppet {
      return;
    }
    this.m_isKillingPuppet = true;

    let gi: GameInstance = this.GetGameInstance();
    let mortSys: ref<EdgerunnersMortalitySystem> = EdgerunnersMortalitySystem.GetInstance(gi);
    if IsDefined(mortSys) {
      mortSys.StripGodMode(npc);
    }

    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
    if IsDefined(ses) {
      let entID: EntityID = npc.GetEntityID();
      ses.RemoveStatusEffect(entID, t"BaseStatusEffect.Invulnerable");
      ses.RemoveStatusEffect(entID, t"BaseStatusEffect.InvulnerableAfterDefeated");
      ses.RemoveStatusEffect(entID, t"BaseStatusEffect.Defeated");
      ses.RemoveStatusEffect(entID, t"BaseStatusEffect.DefeatedWithRecover");
      ses.RemoveStatusEffect(entID, t"BaseStatusEffect.Unconscious");
      ses.RemoveStatusEffect(entID, EdgerunnersRecords.AllyBleedoutEffect());
    }

    npc.SetIsDefeatMechanicActive(false);
    if !npc.IsDead() {
      npc.Kill(null, false, false);
    }
    StatusEffectHelper.ApplyStatusEffect(npc, t"BaseStatusEffect.ForceKill");
    this.m_isKillingPuppet = false;
  }

  public const func GetMortalAllyIndexByEntity(entityID: EntityID) -> Int32 {
    if !EntityID.IsDefined(entityID) {
      return -1;
    }
    let i: Int32 = 0;
    while i < ArraySize(this.m_spawnedCast) {
      if IsDefined(this.m_spawnedCast[i]) && Equals(this.m_spawnedCast[i].entityID, entityID) {
        let role: EdgerunnersCastRole = this.m_spawnedCast[i].role;
        if Equals(role, EdgerunnersCastRole.Panam) { return EnumInt(EdgerunnersAllyId.Panam); }
        if Equals(role, EdgerunnersCastRole.Mitch) { return EnumInt(EdgerunnersAllyId.Mitch); }
        if Equals(role, EdgerunnersCastRole.Rogue) { return EnumInt(EdgerunnersAllyId.Rogue); }
        if Equals(role, EdgerunnersCastRole.Weyland) { return EnumInt(EdgerunnersAllyId.Weyland); }
        return -1;
      }
      i += 1;
    }
    return -1;
  }

  public const func IsSpawnedDavidEntity(entityID: EntityID) -> Bool {
    if !EntityID.IsDefined(entityID) {
      return false;
    }
    let i: Int32 = 0;
    while i < ArraySize(this.m_spawnedCast) {
      if IsDefined(this.m_spawnedCast[i]) && Equals(this.m_spawnedCast[i].entityID, entityID) {
        return Equals(this.m_spawnedCast[i].role, EdgerunnersCastRole.David);
      }
      i += 1;
    }
    return false;
  }

  // ---------------------------------------------------------------------------
  // 3. PreventionSpawnSystem Callback Isolation (Zero Police Interference)
  // ---------------------------------------------------------------------------

  public func TryHandleSpawnFinished(requestResult: SpawnRequestResult) -> Bool {
    let idx: Int32 = this.FindPendingSpawnIndex(requestResult.requestID);
    if idx < 0 {
      return false;
    }

    let pending: ref<EdgerunnersPendingSpawn> = this.m_pendingSpawns[idx];
    ArrayErase(this.m_pendingSpawns, idx);
    if !IsDefined(pending) {
      return true;
    }

    if !requestResult.success || ArraySize(requestResult.spawnedObjects) == 0 {
      this.ResetRoleHealthSettleState(pending.role);
      this.DebugLog(s"Spawn request \(requestResult.requestID) failed for role \(EnumInt(pending.role)).");
      return true;
    }

    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let mortSys: ref<EdgerunnersMortalitySystem> = EdgerunnersMortalitySystem.GetInstance(gi);
    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(gi);
    let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(gi);

    let i: Int32 = 0;
    while i < ArraySize(requestResult.spawnedObjects) {
      let npc: ref<NPCPuppet> = requestResult.spawnedObjects[i] as NPCPuppet;
      if IsDefined(npc) {
        // Lock spawned puppet strictly to the requested coordinates & facing to eliminate PreventionSpawnSystem drift.
        if pending.hasTargetTransform && IsDefined(tp) {
          tp.Teleport(npc, pending.targetPos, pending.targetRot);
        }
        let entID: EntityID = npc.GetEntityID();
        let label: String = this.GetDisplayLabelForRole(pending.role);

        // Configure attitude cleanly: isolated neutral spawns use the vanilla neutral group,
        // leave all squads, and stay AIA_Neutral toward V and peers (zero HelpAlly aggro bleed).
        let agent: ref<AttitudeAgent> = npc.GetAttitudeAgent();
        if IsDefined(agent) && IsDefined(player) {
          let playerAgent: ref<AttitudeAgent> = player.GetAttitudeAgent();
          if pending.isIsolatedNeutral {
            agent.SetAttitudeGroup(n"neutral");
            AISquadHelper.LeaveAllSquads(npc);
            if IsDefined(playerAgent) {
              agent.SetAttitudeTowards(playerAgent, EAIAttitude.AIA_Neutral);
            }
            let pi: Int32 = 0;
            while pi < ArraySize(this.m_spawnedCast) {
              let peer: ref<EdgerunnersSpawnedMember> = this.m_spawnedCast[pi];
              if IsDefined(peer) && peer.isIsolatedNeutral && IsDefined(peer.puppet) {
                let peerAgent: ref<AttitudeAgent> = peer.puppet.GetAttitudeAgent();
                if IsDefined(peerAgent) {
                  agent.SetAttitudeTowards(peerAgent, EAIAttitude.AIA_Neutral);
                  peerAgent.SetAttitudeTowards(agent, EAIAttitude.AIA_Neutral);
                }
              }
              pi += 1;
            }
          } else if pending.isHostile {
            agent.SetAttitudeGroup(n"enemyHostile");
            if IsDefined(playerAgent) {
              agent.SetAttitudeTowards(playerAgent, EAIAttitude.AIA_Hostile);
            }
          } else if Equals(pending.role, EdgerunnersCastRole.Smasher) {
            agent.SetAttitudeGroup(n"neutral");
            if IsDefined(playerAgent) {
              agent.SetAttitudeTowards(playerAgent, EAIAttitude.AIA_Neutral);
            }
          } else {
            agent.SetAttitudeGroup(n"follower");
            if IsDefined(playerAgent) {
              agent.SetAttitudeTowards(playerAgent, EAIAttitude.AIA_Friendly);
              playerAgent.SetAttitudeTowards(agent, EAIAttitude.AIA_Friendly);
            }
          }
        }

        // Push member into m_spawnedCast BEFORE stripping GodMode, normalizing stats, or registering mappin
        // so synchronous lookups and mortality hooks always recognize this EntityID immediately.
        let member: ref<EdgerunnersSpawnedMember> = new EdgerunnersSpawnedMember();
        member.entityID = entID;
        member.role = pending.role;
        member.label = label;
        member.isHostile = pending.isHostile;
        member.isIsolatedNeutral = pending.isIsolatedNeutral;
        member.hasMappin = false;
        member.puppet = npc;
        ArrayPush(this.m_spawnedCast, member);

        // Strip GodMode, normalize stats, and force aggressive combat reaction + FollowerCombat senses
        // on combat-eligible friendly cast puppets (exclude Smasher, Johnny construct, passive social, and isolated neutral NPCs).
        if !Equals(pending.role, EdgerunnersCastRole.Smasher) && !Equals(pending.role, EdgerunnersCastRole.Johnny) {
          let targetInitialPct: Float = 100.0;
          if Equals(pending.role, EdgerunnersCastRole.David) {
            targetInitialPct = this.m_nextDavidHealthPercent;
            this.m_nextDavidHealthPercent = 100.0;
          } else if Equals(pending.role, EdgerunnersCastRole.Kiwi) {
            targetInitialPct = this.m_nextKiwiHealthPercent;
            this.m_nextKiwiHealthPercent = 100.0;
          }
          if IsDefined(mortSys) {
            mortSys.StripGodMode(npc);
            mortSys.ApplyMortalCastStats(npc, pending.role, targetInitialPct);
          }
          if pending.isIsolatedNeutral {
            npc.SetIsDefeatMechanicActive(false);
          }
          if Equals(pending.role, EdgerunnersCastRole.David) && targetInitialPct < 99.5 {
            this.ApplyDavidStartingHealth(entID, targetInitialPct);
          } else if Equals(pending.role, EdgerunnersCastRole.Kiwi) && targetInitialPct < 99.5 {
            this.ApplyKiwiStartingHealth(entID, targetInitialPct);
          }
          if !pending.isPassiveSocial && !pending.isIsolatedNeutral {
            if !npc.IsAggressive() {
              let rmc: ref<ReactionManagerComponent> = npc.GetStimReactionComponent();
              if IsDefined(rmc) {
                rmc.EdgerunnersForceAggressivePreset();
              }
            }
            SenseComponent.RequestMainPresetChange(npc, "FollowerCombat");
          }
        } else if Equals(pending.role, EdgerunnersCastRole.Smasher) {
          npc.SetIsDefeatMechanicActive(false);
          let targetPct: Float = this.m_pendingSmasherHealthPercent;
          this.m_pendingSmasherHealthPercent = 100.0;
          if targetPct < 99.5 {
            this.ApplySmasherStartingHealth(entID, targetPct);
          }
        }
        // Apply tactical cover anchoring & cross-engage active enemies <-> allies (skipped for isolated neutral spawns).
        if !pending.isIsolatedNeutral {
          let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
          if IsDefined(encSys) {
            encSys.ApplyTacticalCoverPreset(npc, pending.role);
            encSys.CrossEngageEnemiesAndAllies();
          }
        }
        // Undo vanilla Character.Panam 25x VeryHighHealth when spawned via fallback record.
        if pending.usedVanillaPanamFallback && IsDefined(ses) {
          ses.ApplyStatusEffect(entID, t"BaseStatusEffect.PanamRestoreDefaultHealth");
        }

        // Register simultaneous overhead floating world mappin.
        if IsDefined(ms) {
          let data: MappinData;
          data.mappinType = t"Mappins.NPCMappinDefinition";
          data.variant = gamedataMappinVariant.NPCVariant;
          data.active = true;
          data.visibleThroughWalls = false;
          data.scriptData = EdgerunnersCastMappinData.Create(label, pending.isHostile, entID);

          let offset: Vector3;
          offset.X = 0.0;
          offset.Y = 0.0;
          if Equals(pending.role, EdgerunnersCastRole.Smasher) {
            offset.Z = 1.25;
          } else if Equals(pending.role, EdgerunnersCastRole.Rebecca) {
            offset.Z = 0.72;
          } else if Equals(pending.role, EdgerunnersCastRole.David) {
            offset.Z = 0.85;
          } else if Equals(pending.role, EdgerunnersCastRole.Lucy) {
            offset.Z = 0.85;
          } else if Equals(pending.role, EdgerunnersCastRole.Maine) {
            offset.Z = 0.92;
          } else if Equals(pending.role, EdgerunnersCastRole.Kiwi) {
            offset.Z = 0.85;
          } else {
            offset.Z = 0.85;
          }
          member.mappinID = ms.RegisterMappinWithObject(data, npc, npc.GetRoleMappinSlotName(), offset);
          member.hasMappin = true;
        }

        // Apply custom Edgerunners 2076 appearances packed in archive/pc/mod/Edgerunners2076.archive
        // (preserves every vanilla NPC appearance untouched).
        if Equals(pending.role, EdgerunnersCastRole.David) {
          this.ApplyDavidAppearance(npc);
        } else if Equals(pending.role, EdgerunnersCastRole.Lucy) {
          this.ApplyLucyAppearanceAndJacket(npc);
        } else if Equals(pending.role, EdgerunnersCastRole.Kiwi) {
          npc.PrefetchAppearanceChange(n"kiwi_edgerunner");
          npc.ScheduleAppearanceChange(n"kiwi_edgerunner");
        } else if Equals(pending.role, EdgerunnersCastRole.Maine) {
          npc.PrefetchAppearanceChange(n"maine_edgerunner");
          npc.ScheduleAppearanceChange(n"maine_edgerunner");
        } else if Equals(pending.role, EdgerunnersCastRole.Rebecca) {
          npc.PrefetchAppearanceChange(n"rebecca_edgerunner");
          npc.ScheduleAppearanceChange(n"rebecca_edgerunner");
          this.ScheduleEquipRebeccaGutsShotgun(npc);
        }

        this.ApplyCastBaseTimeDilation(npc, pending.role);

        // Deferred Weyland KIA on async spawn completion (Corpo Plaza AV crash).
        if Equals(pending.role, EdgerunnersCastRole.Weyland) {
          let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
          if IsDefined(qs) && qs.GetFact(EdgerunnersFacts.WeylandDead()) == 1 {
            this.KillCastPuppet(npc);
          }
        }

        this.DebugLog(s"Spawned cast member: \(label) (hostile=\(pending.isHostile)).");
      }
      i += 1;
    }

    return true;
  }

  // Registers an externally spawned puppet (e.g., from PreventionSpawnSystem.RequestChaseVehicle)
  // with full cast tracking, mortality stats, attitude, overhead tag, and custom appearance WITHOUT teleporting.
  public func RegisterExternallySpawnedCastPuppet(npc: ref<NPCPuppet>, role: EdgerunnersCastRole, isHostile: Bool, opt isPassiveSocial: Bool) -> Void {
    if !IsDefined(npc) {
      return;
    }
    if Equals(role, EdgerunnersCastRole.Johnny)
      && EdgerunnersStateSystem.IsPostMikoshiJohnnySuppressed(this.GetGameInstance()) {
      return;
    }
    let entID: EntityID = npc.GetEntityID();
    if this.FindSpawnedIndex(entID) >= 0 {
      return;
    }

    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let mortSys: ref<EdgerunnersMortalitySystem> = EdgerunnersMortalitySystem.GetInstance(gi);
    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(gi);
    let label: String = this.GetDisplayLabelForRole(role);

    // Push into m_spawnedCast first so IsPrevention(), scanner names, and mortality hooks recognize this EntityID immediately.
    let member: ref<EdgerunnersSpawnedMember> = new EdgerunnersSpawnedMember();
    member.entityID = entID;
    member.role = role;
    member.label = label;
    member.isHostile = isHostile;
    member.isIsolatedNeutral = false;
    member.hasMappin = false;
    member.puppet = npc;
    ArrayPush(this.m_spawnedCast, member);

    // Configure attitude: hostile to V, friendly to hostile cast peers, detached from vanilla police squads.
    let agent: ref<AttitudeAgent> = npc.GetAttitudeAgent();
    if IsDefined(agent) {
      AISquadHelper.LeaveAllSquads(npc);
      let playerAgent: ref<AttitudeAgent> = IsDefined(player) ? player.GetAttitudeAgent() : null;
      if isHostile {
        agent.SetAttitudeGroup(n"enemyHostile");
        if IsDefined(playerAgent) {
          agent.SetAttitudeTowards(playerAgent, EAIAttitude.AIA_Hostile);
        }
        let pi: Int32 = 0;
        while pi < ArraySize(this.m_spawnedCast) {
          let peer: ref<EdgerunnersSpawnedMember> = this.m_spawnedCast[pi];
          if IsDefined(peer) && peer.isHostile && IsDefined(peer.puppet) && !Equals(peer.entityID, entID) {
            let peerAgent: ref<AttitudeAgent> = peer.puppet.GetAttitudeAgent();
            if IsDefined(peerAgent) {
              agent.SetAttitudeTowards(peerAgent, EAIAttitude.AIA_Friendly);
              peerAgent.SetAttitudeTowards(agent, EAIAttitude.AIA_Friendly);
            }
          }
          pi += 1;
        }
      } else {
        agent.SetAttitudeGroup(n"follower");
        if IsDefined(playerAgent) {
          agent.SetAttitudeTowards(playerAgent, EAIAttitude.AIA_Friendly);
          playerAgent.SetAttitudeTowards(agent, EAIAttitude.AIA_Friendly);
        }
      }
    }

    if IsDefined(mortSys) {
      mortSys.StripGodMode(npc);
      mortSys.ApplyMortalCastStats(npc, role, 100.0);
    }
    npc.SetIsDefeatMechanicActive(false);

    if !isPassiveSocial {
      let rmc: ref<ReactionManagerComponent> = npc.GetStimReactionComponent();
      if IsDefined(rmc) {
        rmc.EdgerunnersForceAggressivePreset();
      }
      SenseComponent.RequestMainPresetChange(npc, "Combat");
    }

    if IsDefined(ms) {
      let data: MappinData;
      data.mappinType = t"Mappins.NPCMappinDefinition";
      data.variant = gamedataMappinVariant.NPCVariant;
      data.active = true;
      data.visibleThroughWalls = false;
      data.scriptData = EdgerunnersCastMappinData.Create(label, isHostile, entID);

      let offset: Vector3;
      offset.X = 0.0;
      offset.Y = 0.0;
      offset.Z = 0.85;
      member.mappinID = ms.RegisterMappinWithObject(data, npc, npc.GetRoleMappinSlotName(), offset);
      member.hasMappin = true;
    }

    if Equals(role, EdgerunnersCastRole.David) {
      this.ApplyDavidAppearance(npc);
    } else if Equals(role, EdgerunnersCastRole.Lucy) {
      this.ApplyLucyAppearanceAndJacket(npc);
    } else if Equals(role, EdgerunnersCastRole.Kiwi) {
      npc.PrefetchAppearanceChange(n"kiwi_edgerunner");
      npc.ScheduleAppearanceChange(n"kiwi_edgerunner");
    } else if Equals(role, EdgerunnersCastRole.Maine) {
      npc.PrefetchAppearanceChange(n"maine_edgerunner");
      npc.ScheduleAppearanceChange(n"maine_edgerunner");
    } else if Equals(role, EdgerunnersCastRole.Rebecca) {
      npc.PrefetchAppearanceChange(n"rebecca_edgerunner");
      npc.ScheduleAppearanceChange(n"rebecca_edgerunner");
      this.ScheduleEquipRebeccaGutsShotgun(npc);
    }

    this.ApplyCastBaseTimeDilation(npc, role);

    this.DebugLog(s"Registered externally spawned cast member: \(label) (hostile=\(isHostile)).");
  }

  public func ApplyCastBaseTimeDilation(npc: ref<NPCPuppet>, role: EdgerunnersCastRole) -> Void {
    if !IsDefined(npc) || npc.IsDead() {
      return;
    }
    if Equals(role, EdgerunnersCastRole.David) {
      npc.SetIndividualTimeDilation(n"EdgerunnersDavidBase", EdgerunnersConfig.DavidBaseTimeDilation(), 9999.0, n"None", n"None", true, false);
    } else if Equals(role, EdgerunnersCastRole.Rebecca) {
      npc.SetIndividualTimeDilation(n"EdgerunnersRebeccaBase", EdgerunnersConfig.RebeccaBaseTimeDilation(), 9999.0, n"None", n"None", true, false);
    }
  }

  public func TryHandleDespawnCallback(entityID: EntityID) -> Bool {
    let idx: Int32 = this.FindSpawnedIndex(entityID);
    if idx < 0 {
      return false;
    }

    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(this.GetGameInstance());
    if IsDefined(ms) && IsDefined(this.m_spawnedCast[idx]) && this.m_spawnedCast[idx].hasMappin {
      ms.UnregisterMappin(this.m_spawnedCast[idx].mappinID);
    }
    ArrayErase(this.m_spawnedCast, idx);
    return true;
  }

  // ---------------------------------------------------------------------------
  // 4. Ground-Safe District Teleport Helpers
  // ---------------------------------------------------------------------------

  public const func IsGroundSnapActive() -> Bool {
    return this.m_groundSnapActive;
  }

  public const func GetLastGroundSnapInfo() -> String {
    return s"succeeded=\(this.m_lastGroundSnapSucceeded) indoorOnly=\(this.m_lastGroundSnapIndoorOnly) hitZ=\(this.m_lastGroundSnapHitZ)";
  }

  public const func GetLiveOzobPuppet() -> ref<NPCPuppet> {
    return this.GetLivePuppetForRole(EdgerunnersCastRole.Ozob);
  }

  public const func GetLiveRebeccaPuppet() -> ref<NPCPuppet> {
    return this.GetLivePuppetForRole(EdgerunnersCastRole.Rebecca);
  }

  public const func GetLiveKiwiPuppet() -> ref<NPCPuppet> {
    return this.GetLivePuppetForRole(EdgerunnersCastRole.Kiwi);
  }

  public const func GetLiveLucyPuppet() -> ref<NPCPuppet> {
    return this.GetLivePuppetForRole(EdgerunnersCastRole.Lucy);
  }

  public const func GetLiveDavidPuppet() -> ref<NPCPuppet> {
    return this.GetLivePuppetForRole(EdgerunnersCastRole.David);
  }

  public const func GetLiveSmasherPuppet() -> ref<NPCPuppet> {
    return this.GetLivePuppetForRole(EdgerunnersCastRole.Smasher);
  }

  public const func GetLiveFalcoPuppet() -> ref<NPCPuppet> {
    return this.GetLivePuppetForRole(EdgerunnersCastRole.Falco);
  }

  public const func GetLiveStevePuppet() -> ref<NPCPuppet> {
    return this.GetLivePuppetForRole(EdgerunnersCastRole.Steve);
  }

  // CET-safe zero-enum visual inspection readout:
  // roleIdx: 0=David, 1=Lucy, 2=Kiwi, 3=Rebecca, 4=Smasher
  public const func GetCastVisualDebugState(roleIdx: Int32) -> String {
    let npc: ref<NPCPuppet> = null;
    if roleIdx == 0 {
      npc = this.GetLivePuppetForRole(EdgerunnersCastRole.David);
    } else if roleIdx == 1 {
      npc = this.GetLivePuppetForRole(EdgerunnersCastRole.Lucy);
    } else if roleIdx == 2 {
      npc = this.GetLivePuppetForRole(EdgerunnersCastRole.Kiwi);
    } else if roleIdx == 3 {
      npc = this.GetLivePuppetForRole(EdgerunnersCastRole.Rebecca);
    } else if roleIdx == 4 {
      npc = this.GetLivePuppetForRole(EdgerunnersCastRole.Smasher);
    }
    if !IsDefined(npc) {
      return "live=false app=None";
    }
    let appName: String = NameToString(npc.GetCurrentAppearanceName());
    if roleIdx == 0 {
      let thrusters: Int32 = 0;
      let cUL: ref<IComponent> = npc.FindComponentByName(n"cybskel_thruster_ul");
      let cUR: ref<IComponent> = npc.FindComponentByName(n"cybskel_thruster_ur");
      let cLL: ref<IComponent> = npc.FindComponentByName(n"cybskel_thruster_ll");
      let cLR: ref<IComponent> = npc.FindComponentByName(n"cybskel_thruster_lr");
      if IsDefined(cUL) && cUL.IsEnabled() { thrusters += 1; }
      if IsDefined(cUR) && cUR.IsEnabled() { thrusters += 1; }
      if IsDefined(cLL) && cLL.IsEnabled() { thrusters += 1; }
      if IsDefined(cLR) && cLR.IsEnabled() { thrusters += 1; }
      return s"live=true app=\(appName) thrusters=\(thrusters)/4";
    }
    return s"live=true app=\(appName)";
  }

  // Dev-only GITL locomotion helper: sends vanilla AIMoveToCommand (Run/Sprint) to a live cast NPC.
  public func DevCommandCastMove(npc: ref<NPCPuppet>, destX: Float, destY: Float, destZ: Float, sprint: Bool) -> Bool {
    if !IsDefined(npc) || npc.IsDead() {
      return false;
    }
    let groundZ: Float = this.ProbeGroundZ(destX, destY, destZ);
    let targetPos: Vector4;
    targetPos.X = destX;
    targetPos.Y = destY;
    targetPos.Z = groundZ;
    targetPos.W = 1.0;

    let worldPos: WorldPosition;
    WorldPosition.SetVector4(worldPos, targetPos);
    let spec: AIPositionSpec;
    AIPositionSpec.SetWorldPosition(spec, worldPos);

    let moveCmd: ref<AIMoveToCommand> = new AIMoveToCommand();
    moveCmd.movementTarget = spec;
    moveCmd.movementType = sprint ? moveMovementType.Sprint : moveMovementType.Run;
    moveCmd.ignoreNavigation = false;
    moveCmd.useStart = true;
    moveCmd.useStop = true;
    moveCmd.desiredDistanceFromTarget = 1.0;
    moveCmd.finishWhenDestinationReached = true;
    moveCmd.ignoreInCombat = true;
    moveCmd.removeAfterCombat = false;
    AIComponent.SendCommand(npc, moveCmd);
    return true;
  }

  // Dev-only GITL helper: cancels active move commands and pacifies reaction preset before stealth grapple.
  public func DevCancelCastMove(npc: ref<NPCPuppet>) -> Void {
    if !IsDefined(npc) || npc.IsDead() {
      return;
    }
    let aiComp: ref<AIHumanComponent> = npc.GetAIControllerComponent();
    if IsDefined(aiComp) {
      aiComp.CancelCommandById(0u);
    }
    let reactComp: ref<ReactionManagerComponent> = npc.GetStimReactionComponent();
    if IsDefined(reactComp) {
      reactComp.EdgerunnersForceNoReactionPreset();
    }
  }

  private func StripAllGodModesForDev(npc: ref<NPCPuppet>) -> Void {
    if !IsDefined(npc) {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    let entID: EntityID = npc.GetEntityID();
    let gms: ref<GodModeSystem> = GameInstance.GetGodModeSystem(gi);
    if IsDefined(gms) {
      let invSources: array<CName> = gms.GetGodModeSources(entID, gameGodModeType.Invulnerable);
      let i: Int32 = 0;
      while i < ArraySize(invSources) {
        gms.RemoveGodMode(entID, gameGodModeType.Invulnerable, invSources[i]);
        i += 1;
      }
      let immSources: array<CName> = gms.GetGodModeSources(entID, gameGodModeType.Immortal);
      let j: Int32 = 0;
      while j < ArraySize(immSources) {
        gms.RemoveGodMode(entID, gameGodModeType.Immortal, immSources[j]);
        j += 1;
      }
      gms.RemoveGodMode(entID, gameGodModeType.Invulnerable, n"Default");
      gms.RemoveGodMode(entID, gameGodModeType.Immortal, n"Default");
      gms.ClearGodMode(entID, n"Default");
    }
  }

  // Dev-only GITL real stealth takedown driver: queues vanilla StartTakedownEvent
  // (Phase 1: n"GrappleTarget" -> enemy_grapple_workspot / stealth_takedown_target;
  //  Phase 2: n"Takedown" -> enemy_kill_choice_workspot / enemy_instant_takedown -> real ragdoll).
  public func DevTriggerStealthTakedown(npc: ref<NPCPuppet>, isLethalFinish: Bool) -> Bool {
    let player: ref<GameObject> = this.GetLocalPlayer();
    if !IsDefined(npc) || npc.IsDead() || !IsDefined(player) {
      return false;
    }
    if !isLethalFinish {
      this.StripAllGodModesForDev(npc);
      npc.SetIsDefeatMechanicActive(false);
      AISquadHelper.LeaveAllSquads(npc);
      let reactComp: ref<ReactionManagerComponent> = npc.GetStimReactionComponent();
      if IsDefined(reactComp) {
        reactComp.EdgerunnersForceNoReactionPreset();
      }
      let att: ref<AttitudeAgent> = npc.GetAttitudeAgent();
      let playerAtt: ref<AttitudeAgent> = player.GetAttitudeAgent();
      if IsDefined(att) && IsDefined(playerAtt) {
        att.SetAttitudeGroupUnsavable(n"er2076_dev_takedown");
        att.SetAttitudeTowards(playerAtt, EAIAttitude.AIA_Hostile);
      }
    }
    let evt: ref<StartTakedownEvent> = new StartTakedownEvent();
    evt.slideTime = 0.8;
    evt.target = npc;
    evt.actionName = isLethalFinish ? n"Takedown" : n"GrappleTarget";
    player.QueueEvent(evt);
    return true;
  }

  // Dev-only GITL ragdoll death trigger: strips GodMode/defeat mechanics and kills puppet cleanly.
  public func DevKillCastForRagdoll(npc: ref<NPCPuppet>) -> Bool {
    if !IsDefined(npc) {
      return false;
    }
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    this.StripAllGodModesForDev(npc);
    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
    if IsDefined(ses) {
      ses.RemoveStatusEffect(npc.GetEntityID(), t"BaseStatusEffect.DefeatedWithRecover");
      ses.RemoveStatusEffect(npc.GetEntityID(), t"BaseStatusEffect.InvulnerableAfterDefeated");
    }
    npc.SetIsDefeatMechanicActive(false);
    if !npc.IsDead() {
      npc.Kill(player, false, false);
    }
    return true;
  }

  // CET-safe animation/workspot/takedown/ragdoll inspection readout (works on alive AND dead puppets).
  public const func GetCastAnimDebugState(npc: ref<NPCPuppet>) -> String {
    if !IsDefined(npc) {
      return "valid=false dead=false inWorkspot=false psmTakedown=0 app=None";
    }
    let gi: GameInstance = this.GetGameInstance();
    let isDead: Bool = npc.IsDead();
    let ws: ref<WorkspotGameSystem> = GameInstance.GetWorkspotSystem(gi);
    let inWs: Bool = IsDefined(ws) && ws.IsActorInWorkspot(npc);
    let psmTakedown: Int32 = 0;
    let player: ref<GameObject> = this.GetLocalPlayer();
    if IsDefined(player) {
      let psmBB: ref<IBlackboard> = GameInstance.GetBlackboardSystem(gi).GetLocalInstanced(player.GetEntityID(), GetAllBlackboardDefs().PlayerStateMachine);
      if IsDefined(psmBB) {
        psmTakedown = psmBB.GetInt(GetAllBlackboardDefs().PlayerStateMachine.Takedown);
      }
    }
    let appName: String = NameToString(npc.GetCurrentAppearanceName());
    let cUL: ref<IComponent> = npc.FindComponentByName(n"cybskel_thruster_ul");
    let cUR: ref<IComponent> = npc.FindComponentByName(n"cybskel_thruster_ur");
    let cLL: ref<IComponent> = npc.FindComponentByName(n"cybskel_thruster_ll");
    let cLR: ref<IComponent> = npc.FindComponentByName(n"cybskel_thruster_lr");
    if IsDefined(cUL) || IsDefined(cUR) || IsDefined(cLL) || IsDefined(cLR) {
      let thrusters: Int32 = 0;
      if IsDefined(cUL) && cUL.IsEnabled() { thrusters += 1; }
      if IsDefined(cUR) && cUR.IsEnabled() { thrusters += 1; }
      if IsDefined(cLL) && cLL.IsEnabled() { thrusters += 1; }
      if IsDefined(cLR) && cLR.IsEnabled() { thrusters += 1; }
      return s"valid=true dead=\(isDead) inWorkspot=\(inWs) psmTakedown=\(psmTakedown) app=\(appName) thrusters=\(thrusters)/4";
    }
    return s"valid=true dead=\(isDead) inWorkspot=\(inWs) psmTakedown=\(psmTakedown) app=\(appName)";
  }

  public const func GetLucyAnchorPosition() -> Vector4 {
    return EdgerunnersConfig.LucyApartmentAnchorPosition();
  }

  public func TeleportToCorpoPlaza() -> Void {
    let pos: Vector4 = EdgerunnersConfig.CorpoPlazaCenterPosition();
    this.TeleportToGroundSafe(pos.X, pos.Y, pos.Z, 90.0);
  }

  // Teleports directly to Sunset Motel (NorthBadlands) facing ENE toward open courtyard & highway.
  public func TeleportToBadlands() -> Void {
    let pos: Vector4 = EdgerunnersConfig.BadlandsSpawnPosition();
    this.TeleportToGroundSafe(pos.X, pos.Y, pos.Z, EdgerunnersConfig.BadlandsSpawnYaw());
  }

  // Teleports V safely into Viktor Vektor's basement clinic beside his ripperdoc chair
  // with strict indoor headroom (+2.0m, no +40m sky fallback) so V never snaps up to Misty's floor.
  public func TeleportToVikClinic() -> Void {
    let pos: Vector4 = EdgerunnersConfig.VikClinicWakeupPosition();
    this.TeleportToGroundSafeInternal(pos.X, pos.Y, pos.Z, EdgerunnersConfig.VikClinicWakeupYaw(), true);
  }

  // Teleports V to the Badlands Gas Station NE forecourt approach facing the front dumpster for Save Kiwi.
  public func TeleportToBadlandsGasStation() -> Void {
    this.TeleportToGroundSafe(1523.74, -1365.36, 51.50, 143.0);
  }

  // Teleports V to the nearest non-subway Japantown fast-travel dataterm sidewalk inside Lucy's spawn radius
  // (20..(LucyApartmentSpawnRadius - 10)m), offset 1.5m toward Lucy's building, or falls back to wbr_jpn_food_01 (~91.58m).
  public func TeleportToLucyApproach() -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let lucyAnchor: Vector4 = EdgerunnersConfig.LucyApartmentAnchorPosition();
    let maxDatatermDist2D: Float = EdgerunnersConfig.LucyApartmentSpawnRadius() - 10.0;
    let fts: ref<FastTravelSystem> = GameInstance.GetScriptableSystemsContainer(gi).Get(n"FastTravelSystem") as FastTravelSystem;
    let ms: ref<MappinSystem> = GameInstance.GetMappinSystem(gi);

    let found: Bool = false;
    let bestDist2D: Float = 999999.0;
    let bestPos: Vector4;

    if IsDefined(fts) && IsDefined(ms) {
      let points: array<ref<FastTravelPointData>> = fts.GetFastTravelPoints();
      let entries: array<MappinEntry>;
      ms.GetMappinEntries(gamemappinsMappinTargetType.Map, entries);

      let i: Int32 = 0;
      while i < ArraySize(points) {
        let pt: ref<FastTravelPointData> = points[i];
        if IsDefined(pt) && !pt.IsSubway() && pt.IsValid() {
          let j: Int32 = 0;
          while j < ArraySize(entries) {
            if Equals(entries[j].id, pt.mappinID) {
              let wp: Vector4 = entries[j].worldPosition;
              let dist2D: Float = Vector4.Distance2D(wp, lucyAnchor);
              if dist2D >= 20.0 && dist2D <= maxDatatermDist2D && dist2D < bestDist2D {
                bestDist2D = dist2D;
                bestPos = wp;
                found = true;
              }
              break;
            }
            j += 1;
          }
        }
        i += 1;
      }
    }

    if found {
      let dx: Float = lucyAnchor.X - bestPos.X;
      let dy: Float = lucyAnchor.Y - bestPos.Y;
      let dirVec: Vector4;
      dirVec.X = dx; dirVec.Y = dy; dirVec.Z = 0.0; dirVec.W = 0.0;
      let normDir: Vector4 = Vector4.Length2D(dirVec) > 0.01 ? Vector4.Normalize(dirVec) : Vector4(0.0, 1.0, 0.0, 0.0);
      let rot: EulerAngles = Vector4.ToRotation(normDir);
      let tpX: Float = bestPos.X + normDir.X * 1.5;
      let tpY: Float = bestPos.Y + normDir.Y * 1.5;
      FTLog(s"[Edgerunners2076] TeleportToLucyApproach: dataterm dist2D=\(bestDist2D)m (max=\(maxDatatermDist2D)m) pos=(\(tpX), \(tpY), \(bestPos.Z)) yaw=\(rot.Yaw).");
      this.TeleportToGroundSafeInternal(tpX, tpY, bestPos.Z, rot.Yaw, true);
      return;
    }

    let fallbackPos: Vector4 = EdgerunnersConfig.LucyApartmentSafeApproachPosition();
    let fDx: Float = lucyAnchor.X - fallbackPos.X;
    let fDy: Float = lucyAnchor.Y - fallbackPos.Y;
    let fDir: Vector4;
    fDir.X = fDx; fDir.Y = fDy; fDir.Z = 0.0; fDir.W = 0.0;
    let fNorm: Vector4 = Vector4.Length2D(fDir) > 0.01 ? Vector4.Normalize(fDir) : Vector4(0.0, 1.0, 0.0, 0.0);
    let fRot: EulerAngles = Vector4.ToRotation(fNorm);
    FTLog(s"[Edgerunners2076] TeleportToLucyApproach: no discovered non-subway dataterm within 20..\(maxDatatermDist2D)m; using indoorOnly fallback pos=(\(fallbackPos.X), \(fallbackPos.Y), \(fallbackPos.Z)) yaw=\(fRot.Yaw).");
    this.TeleportToGroundSafeInternal(fallbackPos.X, fallbackPos.Y, fallbackPos.Z, fRot.Yaw, true);
  }

  public func TeleportToGroundSafe(x: Float, y: Float, approxZ: Float, yaw: Float) -> Void {
    this.TeleportToGroundSafeInternal(x, y, approxZ, yaw, false);
  }

  public func TeleportToIndoorSafe(x: Float, y: Float, approxZ: Float, yaw: Float) -> Void {
    this.TeleportToGroundSafeInternal(x, y, approxZ, yaw, true);
  }

  private func TeleportToGroundSafeInternal(x: Float, y: Float, approxZ: Float, yaw: Float, indoorOnly: Bool) -> Void {
    this.m_lastGroundSnapSucceeded = false;
    this.m_lastGroundSnapHitZ = 0.0;
    this.m_lastGroundSnapIndoorOnly = false;
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(gi);
    if !IsDefined(player) || !IsDefined(tp) {
      return;
    }

    this.CancelGroundSnap();

    // Brief temporary Invulnerable fall-guard while destination terrain streams in.
    let gms: ref<GodModeSystem> = GameInstance.GetGodModeSystem(gi);
    if IsDefined(gms) {
      gms.AddGodMode(player.GetEntityID(), gameGodModeType.Invulnerable, n"Edgerunners2076_TeleportGuard");
    }

    let pos: Vector4;
    pos.X = x;
    pos.Y = y;
    pos.Z = approxZ;
    pos.W = 1.0;

    let euler: EulerAngles;
    euler.Roll = 0.0;
    euler.Pitch = 0.0;
    euler.Yaw = yaw;
    tp.Teleport(player, pos, euler);

    this.m_groundSnapActive = true;
    this.m_groundSnapX = x;
    this.m_groundSnapY = y;
    this.m_groundSnapApproxZ = approxZ;
    this.m_groundSnapYaw = yaw;
    this.m_groundSnapAttemptsLeft = 24;
    this.m_groundSnapIndoorOnly = indoorOnly;
    this.m_lastGroundSnapIndoorOnly = indoorOnly;
    this.m_lastGroundSnapSucceeded = false;

    // Quiet 1.0s initial settle before first PhysX static/terrain raycast probe.
    this.ScheduleGroundSnapTick(1.0);
    FTLog(s"[Edgerunners2076] TeleportToGroundSafe: target=(\(x), \(y), approxZ=\(approxZ), indoorOnly=\(indoorOnly)).");
    this.DebugLog(s"TeleportToGroundSafe(\(x), \(y), approxZ=\(approxZ)); waiting 1.0s settle...");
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
    let filter: QueryFilter = EdgerunnersCastSystem.BuildGroundQueryFilter();
    if sqs.SyncRaycastByQueryFilter(top, bottom, filter, trace, false, false) && TraceResult.IsValid(trace) {
      return true;
    }
    return sqs.SyncRaycastByCollisionPreset(top, bottom, n"World Static", trace, false, false) && TraceResult.IsValid(trace);
  }

  public func OnGroundSnapTick() -> Void {
    this.m_groundSnapDelayID = GetInvalidDelayID();
    if !this.m_groundSnapActive {
      return;
    }

    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let sqs: ref<SpatialQueriesSystem> = GameInstance.GetSpatialQueriesSystem(gi);
    let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(gi);

    if !IsDefined(player) || !IsDefined(sqs) || !IsDefined(tp) {
      this.CancelGroundSnap();
      return;
    }

    // Two-pass Static/Terrain probe: indoor headroom (+2.0m, no sky fallback) when indoorOnly=true
    // so basement teleports (e.g. Vik's clinic) never snap up to street floors; outdoor uses +4m -> +40m.
    let top: Vector4;
    top.X = this.m_groundSnapX;
    top.Y = this.m_groundSnapY;
    top.Z = this.m_groundSnapApproxZ + (this.m_groundSnapIndoorOnly ? 2.0 : 4.0);
    top.W = 1.0;

    let bottom: Vector4;
    bottom.X = this.m_groundSnapX;
    bottom.Y = this.m_groundSnapY;
    bottom.Z = this.m_groundSnapApproxZ - (this.m_groundSnapIndoorOnly ? 3.0 : 12.0);
    bottom.W = 1.0;

    let trace: TraceResult;
    let didHit: Bool = EdgerunnersCastSystem.RaycastGround(sqs, top, bottom, trace);
    if !this.m_groundSnapIndoorOnly && !didHit {
      top.Z = this.m_groundSnapApproxZ + 40.0;
      bottom.Z = -50.0;
      didHit = EdgerunnersCastSystem.RaycastGround(sqs, top, bottom, trace);
    }
    if didHit {
      this.m_lastGroundSnapHitZ = trace.position.Z;
      this.m_lastGroundSnapIndoorOnly = this.m_groundSnapIndoorOnly;
      this.m_lastGroundSnapSucceeded = true;
      let currentPos: Vector4 = player.GetWorldPosition();
      let currentZ: Float = currentPos.Z;
      if AbsF(trace.position.Z - currentZ) > 1.2 {
        let snappedPos: Vector4;
        snappedPos.X = this.m_groundSnapX;
        snappedPos.Y = this.m_groundSnapY;
        snappedPos.Z = trace.position.Z + 0.5;
        snappedPos.W = 1.0;

        let euler: EulerAngles;
        euler.Roll = 0.0;
        euler.Pitch = 0.0;
        euler.Yaw = this.m_groundSnapYaw;
        tp.Teleport(player, snappedPos, euler);
        FTLog(s"[Edgerunners2076] OnGroundSnapTick: cleared & snapped V at (\(this.m_groundSnapX), \(this.m_groundSnapY)) to Z=\(snappedPos.Z) (hitZ=\(trace.position.Z)).");
        this.DebugLog(s"Ground-snapped V to Z=\(snappedPos.Z).");
      } else {
        FTLog(s"[Edgerunners2076] OnGroundSnapTick: cleared at (\(this.m_groundSnapX), \(this.m_groundSnapY)) hitZ=\(trace.position.Z) (currentZ=\(currentZ)); no re-TP needed.");
        this.DebugLog("V already within 1.2m of streamed terrain; skipping second teleport.");
      }

      this.CancelGroundSnap();
      return;
    }

    this.m_groundSnapAttemptsLeft -= 1;
    if this.m_groundSnapAttemptsLeft <= 0 {
      this.m_lastGroundSnapIndoorOnly = this.m_groundSnapIndoorOnly;
      this.m_lastGroundSnapSucceeded = false;
      FTLog(s"[Edgerunners2076] OnGroundSnapTick: exhausted retries at (\(this.m_groundSnapX), \(this.m_groundSnapY)); releasing fall-guard.");
      this.DebugLog("Ground-snap raycast exhausted retries; releasing fall-guard.");
      this.CancelGroundSnap();
      return;
    }

    this.ScheduleGroundSnapTick(0.25);
  }

  // ---------------------------------------------------------------------------
  // Internal Spawn & Raycast Helpers
  // ---------------------------------------------------------------------------

  // Spawns a cast member at an explicit world coordinate facing facePos (used by Phase 3 encounters).
  public func SpawnCastMemberAt(role: EdgerunnersCastRole, spawnPos: Vector4, facePos: Vector4, isHostile: Bool, opt isPassiveSocial: Bool) -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(this.GetGameInstance());
    if !IsDefined(pss) {
      return;
    }

    let usedVanillaPanam: Bool = Equals(role, EdgerunnersCastRole.Panam)
      && !IsDefined(TweakDBInterface.GetCharacterRecord(EdgerunnersRecords.Panam()));
    let recordID: TweakDBID = this.ResolveSpawnRecordID(role);
    if !TDBID.IsValid(recordID) {
      return;
    }

    let faceDir: Vector4;
    faceDir.X = facePos.X - spawnPos.X;
    faceDir.Y = facePos.Y - spawnPos.Y;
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
      let pending: ref<EdgerunnersPendingSpawn> = new EdgerunnersPendingSpawn();
      pending.requestID = reqID;
      pending.role = role;
      pending.isHostile = isHostile;
      pending.usedVanillaPanamFallback = usedVanillaPanam;
      pending.isPassiveSocial = isPassiveSocial;
      pending.isIsolatedNeutral = false;
      pending.targetPos = spawnPos;
      pending.targetRot = targetRot;
      pending.hasTargetTransform = true;
      ArrayPush(this.m_pendingSpawns, pending);
    }
  }

  // Spawns a cast member in the vanilla neutral attitude group with squads cleared (zero ally aggro bleed).
  public const func HasPendingSpawnForRole(role: EdgerunnersCastRole) -> Bool {
    let i: Int32 = 0;
    while i < ArraySize(this.m_pendingSpawns) {
      if IsDefined(this.m_pendingSpawns[i]) && Equals(this.m_pendingSpawns[i].role, role) {
        return true;
      }
      i += 1;
    }
    return false;
  }

  public func SpawnIsolatedNeutralCastMemberAt(role: EdgerunnersCastRole, spawnPos: Vector4, facePos: Vector4) -> Void {
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(this.GetGameInstance());
    if !IsDefined(pss) {
      return;
    }

    let recordID: TweakDBID = this.ResolveSpawnRecordID(role);
    if !TDBID.IsValid(recordID) {
      return;
    }

    let faceDir: Vector4;
    faceDir.X = facePos.X - spawnPos.X;
    faceDir.Y = facePos.Y - spawnPos.Y;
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
      let pending: ref<EdgerunnersPendingSpawn> = new EdgerunnersPendingSpawn();
      pending.requestID = reqID;
      pending.role = role;
      pending.isHostile = false;
      pending.usedVanillaPanamFallback = false;
      pending.isPassiveSocial = false;
      pending.isIsolatedNeutral = true;
      pending.targetPos = spawnPos;
      pending.targetRot = targetRot;
      pending.hasTargetTransform = true;
      ArrayPush(this.m_pendingSpawns, pending);
    } else {
      FTLog(s"[Edgerunners2076] SpawnIsolatedNeutralCastMemberAt: RequestUnitSpawn returned 0u for role=\(EnumInt(role)) at (\(spawnPos.X), \(spawnPos.Y), \(spawnPos.Z)).");
    }
  }

  private func SpawnCastMemberAtSlot(role: EdgerunnersCastRole, isHostile: Bool, slotIndex: Int32, totalSlots: Int32) -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let pss: ref<PreventionSpawnSystem> = GameInstance.GetPreventionSpawnSystem(gi);
    if !IsDefined(player) || !IsDefined(pss) {
      return;
    }

    let usedVanillaPanam: Bool = Equals(role, EdgerunnersCastRole.Panam)
      && !IsDefined(TweakDBInterface.GetCharacterRecord(EdgerunnersRecords.Panam()));
    let recordID: TweakDBID = this.ResolveSpawnRecordID(role);
    if !TDBID.IsValid(recordID) {
      return;
    }

    let vPos: Vector4 = player.GetWorldPosition();
    let vForward: Vector4 = player.GetWorldForward();
    let vRight: Vector4 = player.GetWorldRight();

    // Tight front arc in front of V so squads fit cleanly in one close view without overlapping.
    let spreadAngle: Float = 0.0;
    let radius: Float = 3.2;
    if totalSlots > 1 {
      let t: Float = Cast<Float>(slotIndex) / Cast<Float>(totalSlots - 1);
      if totalSlots <= 4 {
        radius = 3.2;
        spreadAngle = (t - 0.5) * 1.14;
      } else if totalSlots == 5 {
        radius = 3.3;
        spreadAngle = (t - 0.5) * 1.44;
      } else {
        radius = 4.6;
        spreadAngle = (t - 0.5) * 2.25;
      }
    }

    let sinA: Float = SinF(spreadAngle);
    let cosA: Float = CosF(spreadAngle);

    let spawnPos: Vector4;
    spawnPos.X = vPos.X + (vForward.X * cosA + vRight.X * sinA) * radius;
    spawnPos.Y = vPos.Y + (vForward.Y * cosA + vRight.Y * sinA) * radius;
    spawnPos.Z = this.ProbeGroundZ(spawnPos.X, spawnPos.Y, vPos.Z);
    spawnPos.W = 1.0;

    let faceDir: Vector4;
    faceDir.X = vPos.X - spawnPos.X;
    faceDir.Y = vPos.Y - spawnPos.Y;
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
      let pending: ref<EdgerunnersPendingSpawn> = new EdgerunnersPendingSpawn();
      pending.requestID = reqID;
      pending.role = role;
      pending.isHostile = isHostile;
      pending.usedVanillaPanamFallback = usedVanillaPanam;
      pending.isPassiveSocial = false;
      pending.targetPos = spawnPos;
      pending.targetRot = targetRot;
      pending.hasTargetTransform = true;
      ArrayPush(this.m_pendingSpawns, pending);
    }
  }

  public const func ResolveSpawnRecordID(role: EdgerunnersCastRole) -> TweakDBID {
    let customID: TweakDBID;
    let fallbackID: TweakDBID;

    if Equals(role, EdgerunnersCastRole.David) {
      customID = EdgerunnersRecords.David();
      fallbackID = t"Character.mq025_cesar";
    } else if Equals(role, EdgerunnersCastRole.Lucy) {
      customID = EdgerunnersRecords.Lucy();
      fallbackID = t"Character.songbird";
    } else if Equals(role, EdgerunnersCastRole.Maine) {
      customID = EdgerunnersRecords.Maine();
      fallbackID = t"Character.Placide";
    } else if Equals(role, EdgerunnersCastRole.Kiwi) {
      customID = EdgerunnersRecords.Kiwi();
      fallbackID = t"Character.q112_arasaka_netrunner";
    } else if Equals(role, EdgerunnersCastRole.Rebecca) {
      customID = EdgerunnersRecords.Rebecca();
      fallbackID = t"Character.tyger_claws_biker3_shotgun2_tactician_wa";
    } else if Equals(role, EdgerunnersCastRole.Panam) {
      customID = EdgerunnersRecords.Panam();
      fallbackID = t"Character.Panam";
    } else if Equals(role, EdgerunnersCastRole.Mitch) {
      customID = EdgerunnersRecords.Mitch();
      fallbackID = t"Character.Mitch";
    } else if Equals(role, EdgerunnersCastRole.Rogue) {
      customID = EdgerunnersRecords.Rogue();
      fallbackID = t"Character.Rogue";
    } else if Equals(role, EdgerunnersCastRole.Weyland) {
      customID = EdgerunnersRecords.Weyland();
      fallbackID = t"Character.Weyland";
    } else if Equals(role, EdgerunnersCastRole.Smasher) {
      customID = t"Character.q113_boss_smasher";
      fallbackID = t"Character.Smasher";
    } else if Equals(role, EdgerunnersCastRole.Johnny) {
      if EdgerunnersStateSystem.IsPostMikoshiJohnnySuppressed(this.GetGameInstance()) {
        return t"";
      }
      customID = t"Character.Silverhand";
      fallbackID = t"Character.johnny_mirror";
    } else if Equals(role, EdgerunnersCastRole.Ozob) {
      customID = EdgerunnersRecords.Ozob();
      fallbackID = t"Character.Ozob";
    } else if Equals(role, EdgerunnersCastRole.Falco) {
      customID = EdgerunnersRecords.Falco();
      fallbackID = t"Character.Cassidy";
    } else if Equals(role, EdgerunnersCastRole.Steve) {
      customID = t"Character.Steve";
      fallbackID = t"Character.Steve";
    } else {
      return t"";
    }

    if IsDefined(TweakDBInterface.GetCharacterRecord(customID)) {
      return customID;
    }
    return fallbackID;
  }

  private const func ResolveRoleFromCustomRecord(recordID: TweakDBID) -> EdgerunnersCastRole {
    if recordID == EdgerunnersRecords.David() { return EdgerunnersCastRole.David; }
    if recordID == EdgerunnersRecords.Lucy() { return EdgerunnersCastRole.Lucy; }
    if recordID == EdgerunnersRecords.Maine() { return EdgerunnersCastRole.Maine; }
    if recordID == EdgerunnersRecords.Kiwi() { return EdgerunnersCastRole.Kiwi; }
    if recordID == EdgerunnersRecords.Rebecca() { return EdgerunnersCastRole.Rebecca; }
    if recordID == EdgerunnersRecords.Panam() { return EdgerunnersCastRole.Panam; }
    if recordID == EdgerunnersRecords.Mitch() { return EdgerunnersCastRole.Mitch; }
    if recordID == EdgerunnersRecords.Rogue() { return EdgerunnersCastRole.Rogue; }
    if recordID == EdgerunnersRecords.Weyland() { return EdgerunnersCastRole.Weyland; }
    if recordID == EdgerunnersRecords.Ozob() { return EdgerunnersCastRole.Ozob; }
    if recordID == EdgerunnersRecords.Falco() { return EdgerunnersCastRole.Falco; }
    if recordID == t"Character.Steve" { return EdgerunnersCastRole.Steve; }
    return EdgerunnersCastRole.None;
  }

  private const func GetDisplayLabelForRole(role: EdgerunnersCastRole) -> String {
    if Equals(role, EdgerunnersCastRole.David) { return "DAVID MARTINEZ"; }
    if Equals(role, EdgerunnersCastRole.Lucy) { return "LUCY"; }
    if Equals(role, EdgerunnersCastRole.Maine) { return "MAINE"; }
    if Equals(role, EdgerunnersCastRole.Kiwi) { return "KIWI"; }
    if Equals(role, EdgerunnersCastRole.Rebecca) { return "REBECCA"; }
    if Equals(role, EdgerunnersCastRole.Panam) { return "PANAM"; }
    if Equals(role, EdgerunnersCastRole.Mitch) { return "MITCH"; }
    if Equals(role, EdgerunnersCastRole.Rogue) { return "ROGUE"; }
    if Equals(role, EdgerunnersCastRole.Weyland) { return "WEYLAND"; }
    if Equals(role, EdgerunnersCastRole.Smasher) { return "ADAM SMASHER"; }
    if Equals(role, EdgerunnersCastRole.Johnny) { return "JOHNNY SILVERHAND"; }
    if Equals(role, EdgerunnersCastRole.Ozob) { return "OZOB"; }
    if Equals(role, EdgerunnersCastRole.Falco) { return "FALCO"; }
    if Equals(role, EdgerunnersCastRole.Steve) { return "STEVE"; }
    return "";
  }

  public func ApplyDavidAppearance(npc: ref<NPCPuppet>) -> Void {
    if !IsDefined(npc) {
      return;
    }
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(this.GetGameInstance());
    if IsDefined(stateSys) && stateSys.ShouldDavidWearFullCyberskeleton() {
      npc.PrefetchAppearanceChange(n"david_cyberskeleton_full");
      npc.ScheduleAppearanceChange(n"david_cyberskeleton_full");
    } else if IsDefined(stateSys) && stateSys.ShouldDavidWearExoCyberskeleton() {
      npc.PrefetchAppearanceChange(n"david_cyberskeleton_exo");
      npc.ScheduleAppearanceChange(n"david_cyberskeleton_exo");
    } else {
      npc.PrefetchAppearanceChange(n"david_martinez");
      npc.ScheduleAppearanceChange(n"david_martinez");
    }
  }

  public func SetDavidAppearanceOverride(appName: CName) -> Void {
    let david: ref<NPCPuppet> = this.GetLivePuppetForRole(EdgerunnersCastRole.David);
    if !IsDefined(david) || david.IsDead() {
      return;
    }
    david.PrefetchAppearanceChange(appName);
    david.ScheduleAppearanceChange(appName);
  }

  public func ApplyLucyAppearanceAndJacket(npc: ref<NPCPuppet>) -> Void {
    if !IsDefined(npc) {
      return;
    }
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(this.GetGameInstance());
    if IsDefined(stateSys) && stateSys.ShouldLucyWearDavidJacket() {
      npc.PrefetchAppearanceChange(n"lucy_david_jacket");
      npc.ScheduleAppearanceChange(n"lucy_david_jacket");
      this.ScheduleGrantLucyDavidJacketItem(npc);
    } else if IsDefined(stateSys) && stateSys.ShouldLucyWearNetrunnerSuit() {
      npc.PrefetchAppearanceChange(n"lucy_netrunner");
      npc.ScheduleAppearanceChange(n"lucy_netrunner");
    } else {
      npc.PrefetchAppearanceChange(n"lucy_edgerunner");
      npc.ScheduleAppearanceChange(n"lucy_edgerunner");
    }
  }

  public func ScheduleGrantLucyDavidJacketItem(npc: ref<NPCPuppet>) -> Void {
    if !IsDefined(npc) {
      return;
    }
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
    if IsDefined(ds) {
      if this.m_lucyJacketDelayID != GetInvalidDelayID() {
        ds.CancelDelay(this.m_lucyJacketDelayID);
      }
      this.m_lucyJacketDelayID = ds.DelayCallback(EdgerunnersLucyDavidJacketGrantCallback.Create(this, npc), 0.35, false);
    }
  }

  public func GrantLucyDavidJacketItem(npc: ref<NPCPuppet>) -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(gi);
    if !IsDefined(ts) || !IsDefined(npc) || !npc.IsAttached() || npc.IsDead() {
      return;
    }
    if !IsDefined(stateSys) || !stateSys.ShouldLucyWearDavidJacket() {
      return;
    }
    let jacketTdbid: TweakDBID = t"Items.MQ049_martinez_jacket";
    if !IsDefined(ts.GetItemDataByTDBID(npc, jacketTdbid)) {
      ts.GiveItemByTDBID(npc, jacketTdbid, 1);
    }
  }

  private func ScheduleEquipRebeccaGutsShotgun(npc: ref<NPCPuppet>) -> Void {
    if !IsDefined(npc) {
      return;
    }
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
    if IsDefined(ds) {
      if this.m_rebeccaGutsDelayID != GetInvalidDelayID() {
        ds.CancelDelay(this.m_rebeccaGutsDelayID);
      }
      this.m_rebeccaGutsDelayID = ds.DelayCallback(EdgerunnersRebeccaGutsEquipCallback.Create(this, npc), 0.35, false);
    }
  }

  public func EquipRebeccaGutsShotgun(npc: ref<NPCPuppet>) -> Void {
    let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(this.GetGameInstance());
    if !IsDefined(ts) || !IsDefined(npc) || !npc.IsAttached() || npc.IsDead() {
      return;
    }
    let slotID: TweakDBID = t"AttachmentSlots.WeaponRight";
    let gutsTdbid: TweakDBID = t"Items.Preset_Carnage_Edgerunners";
    let currentObj: ref<ItemObject> = ts.GetItemInSlot(npc, slotID);
    if IsDefined(currentObj) {
      let curID: ItemID = currentObj.GetItemID();
      if ItemID.GetTDBID(curID) == gutsTdbid {
        return;
      }
      ts.RemoveItemFromSlot(npc, slotID, true);
      NPCPuppet.SetAnimWrapperBasedOnEquippedItem(npc, slotID, curID, 0.0);
    }
    let existingData: wref<gameItemData> = ts.GetItemDataByTDBID(npc, gutsTdbid);
    let gutsID: ItemID;
    if IsDefined(existingData) {
      gutsID = existingData.GetID();
    } else {
      gutsID = ItemID.FromTDBID(gutsTdbid);
      ts.GiveItem(npc, gutsID, 1);
      let createdData: wref<gameItemData> = ts.GetItemDataByTDBID(npc, gutsTdbid);
      if IsDefined(createdData) {
        gutsID = createdData.GetID();
      }
    }
    ts.AddItemToSlot(npc, slotID, gutsID, true);
    NPCPuppet.SetAnimWrapperBasedOnEquippedItem(npc, slotID, gutsID, 1.0);
  }

  private const func IsMortalAllyRole(role: EdgerunnersCastRole) -> Bool {
    return Equals(role, EdgerunnersCastRole.Panam)
      || Equals(role, EdgerunnersCastRole.Mitch)
      || Equals(role, EdgerunnersCastRole.Rogue)
      || Equals(role, EdgerunnersCastRole.Weyland);
  }

  private const func IsPreferredBadlandsPoint(pointRecord: TweakDBID) -> Bool {
    return pointRecord == t"FastTravelPoints.bls_nth_dataterm_01"
      || pointRecord == t"FastTravelPoints.bls_nth_dataterm_02"
      || pointRecord == t"FastTravelPoints.bls_nth_dataterm_03"
      || pointRecord == t"FastTravelPoints.bls_nth_dataterm_04"
      || pointRecord == t"FastTravelPoints.bls_nth_dataterm_05"
      || pointRecord == t"FastTravelPoints.bls_nth_dataterm_06"
      || pointRecord == t"FastTravelPoints.bls_nth_dataterm_07"
      || pointRecord == t"FastTravelPoints.bls_nth_dataterm_08"
      || pointRecord == t"FastTravelPoints.bls_sth_dataterm_01"
      || pointRecord == t"FastTravelPoints.bls_sth_dataterm_02"
      || pointRecord == t"FastTravelPoints.bls_sth_dataterm_03"
      || pointRecord == t"FastTravelPoints.bls_sth_dataterm_04"
      || pointRecord == t"FastTravelPoints.bls_sth_dataterm_05";
  }

  // Two-pass Static/Terrain ground probe (+2.5..-6.0 headroom pass first, then +35..-60 outdoor fallback)
  // with +0.05m floor clearance so NPCs stay grounded under overhangs and never clip underground.
  private const func ProbeGroundZ(x: Float, y: Float, fallbackZ: Float) -> Float {
    let sqs: ref<SpatialQueriesSystem> = GameInstance.GetSpatialQueriesSystem(this.GetGameInstance());
    if !IsDefined(sqs) {
      return fallbackZ + 0.05;
    }

    let top: Vector4;
    top.X = x; top.Y = y; top.Z = fallbackZ + 2.5; top.W = 1.0;
    let bottom: Vector4;
    bottom.X = x; bottom.Y = y; bottom.Z = fallbackZ - 6.0; bottom.W = 1.0;

    let trace: TraceResult;
    if EdgerunnersCastSystem.RaycastGround(sqs, top, bottom, trace) {
      return trace.position.Z + 0.05;
    }

    top.Z = fallbackZ + 35.0;
    bottom.Z = fallbackZ - 60.0;
    if EdgerunnersCastSystem.RaycastGround(sqs, top, bottom, trace) {
      return trace.position.Z + 0.05;
    }
    return fallbackZ + 0.05;
  }

  private func ScheduleGroundSnapTick(delaySeconds: Float) -> Void {
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
    if !IsDefined(ds) {
      return;
    }
    this.m_groundSnapDelayID = ds.DelayCallback(
      EdgerunnersGroundSnapCallback.Create(this),
      delaySeconds,
      false
    );
  }

  public func ClearTeleportGuardIfIdle() -> Void {
    if this.m_groundSnapActive {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let gms: ref<GodModeSystem> = GameInstance.GetGodModeSystem(gi);
    if IsDefined(player) && IsDefined(gms) {
      gms.RemoveGodMode(player.GetEntityID(), gameGodModeType.Invulnerable, n"Edgerunners2076_TeleportGuard");
    }
  }

  private func CancelGroundSnap() -> Void {
    if this.m_groundSnapDelayID != GetInvalidDelayID() {
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
      if IsDefined(ds) {
        ds.CancelCallback(this.m_groundSnapDelayID);
      }
      this.m_groundSnapDelayID = GetInvalidDelayID();
    }
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = this.GetLocalPlayer();
    let gms: ref<GodModeSystem> = GameInstance.GetGodModeSystem(gi);
    if IsDefined(player) && IsDefined(gms) {
      gms.RemoveGodMode(player.GetEntityID(), gameGodModeType.Invulnerable, n"Edgerunners2076_TeleportGuard");
    }
    this.m_groundSnapActive = false;
  }

  private func ApplySmasherStartingHealth(entID: EntityID, targetPct: Float) -> Void {
    this.CancelSmasherHealthSettle();
    this.m_smasherSettleEntityID = entID;
    this.m_smasherSettleTargetPercent = targetPct;
    this.m_smasherSettleStep = 0;

    this.ApplySmasherHealthPercentNow(entID, targetPct, "spawn");
    this.ScheduleSmasherHealthSettle(0.15);
    this.DebugLog(s"Applied Smasher starting HP \(targetPct)% (3-step settle armed: 0.15s, 0.50s, 1.00s).");
  }

  private func ApplySmasherHealthPercentNow(entID: EntityID, targetPct: Float, tag: String) -> Void {
    if !EntityID.IsDefined(entID) || targetPct >= 99.5 {
      return;
    }
    let idx: Int32 = this.FindSpawnedIndex(entID);
    if idx < 0 || !IsDefined(this.m_spawnedCast[idx]) || !IsDefined(this.m_spawnedCast[idx].puppet) {
      return;
    }
    let smasher: ref<NPCPuppet> = this.m_spawnedCast[idx].puppet;
    if smasher.IsDead() {
      return;
    }
    let sps: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(this.GetGameInstance());
    if !IsDefined(sps) {
      return;
    }
    let statsID: StatsObjectID = Cast<StatsObjectID>(entID);
    let currentPct: Float = sps.GetStatPoolValue(statsID, gamedataStatPoolType.Health, true);
    if currentPct > targetPct + 0.5 {
      sps.RequestSettingStatPoolValueIgnoreChangeMode(statsID, gamedataStatPoolType.Health, targetPct, null, true);
      sps.RequestSettingStatPoolValue(statsID, gamedataStatPoolType.Health, targetPct, null, true, true);
      this.DebugLog(s"Smasher HP (\(tag)): \(currentPct)% -> \(targetPct)%.");
    }
  }

  private func ScheduleSmasherHealthSettle(delaySeconds: Float) -> Void {
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
    if !IsDefined(ds) {
      return;
    }
    this.m_smasherSettleDelayID = ds.DelayCallback(
      EdgerunnersSmasherHealthSettleCallback.Create(this),
      delaySeconds,
      false
    );
  }

  public func OnSmasherHealthSettleTick() -> Void {
    this.m_smasherSettleDelayID = GetInvalidDelayID();
    if !EntityID.IsDefined(this.m_smasherSettleEntityID) || this.m_smasherSettleTargetPercent >= 99.5 {
      return;
    }

    this.m_smasherSettleStep += 1;
    if this.m_smasherSettleStep == 1 {
      this.ApplySmasherHealthPercentNow(this.m_smasherSettleEntityID, this.m_smasherSettleTargetPercent, "0.15s");
      this.ScheduleSmasherHealthSettle(0.35); // cumulative 0.50s
    } else if this.m_smasherSettleStep == 2 {
      this.ApplySmasherHealthPercentNow(this.m_smasherSettleEntityID, this.m_smasherSettleTargetPercent, "0.50s");
      this.ScheduleSmasherHealthSettle(0.50); // cumulative 1.00s
    } else {
      this.ApplySmasherHealthPercentNow(this.m_smasherSettleEntityID, this.m_smasherSettleTargetPercent, "1.00s");
    }
  }

  private func CancelSmasherHealthSettle() -> Void {
    if this.m_smasherSettleDelayID != GetInvalidDelayID() {
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
      if IsDefined(ds) {
        ds.CancelCallback(this.m_smasherSettleDelayID);
      }
      this.m_smasherSettleDelayID = GetInvalidDelayID();
    }
    let emptyID: EntityID;
    this.m_smasherSettleEntityID = emptyID;
    this.m_smasherSettleTargetPercent = 100.0;
    this.m_smasherSettleStep = 0;
  }

  private func ApplyDavidStartingHealth(entID: EntityID, targetPct: Float) -> Void {
    this.CancelDavidHealthSettle();
    this.m_davidSettleEntityID = entID;
    this.m_davidSettleTargetPercent = targetPct;
    this.m_davidSettleStep = 0;

    this.ApplyDavidHealthPercentNow(entID, targetPct, "spawn");
    this.ScheduleDavidHealthSettle(0.15);
    this.DebugLog(s"Applied David starting HP \(targetPct)% (3-step settle armed: 0.15s, 0.50s, 1.00s).");
  }

  private func ApplyDavidHealthPercentNow(entID: EntityID, targetPct: Float, tag: String) -> Void {
    if !EntityID.IsDefined(entID) || targetPct >= 99.5 {
      return;
    }
    let idx: Int32 = this.FindSpawnedIndex(entID);
    if idx < 0 || !IsDefined(this.m_spawnedCast[idx]) || !IsDefined(this.m_spawnedCast[idx].puppet) {
      return;
    }
    let david: ref<NPCPuppet> = this.m_spawnedCast[idx].puppet;
    if david.IsDead() {
      return;
    }
    let sps: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(this.GetGameInstance());
    if !IsDefined(sps) {
      return;
    }
    let statsID: StatsObjectID = Cast<StatsObjectID>(entID);
    let currentPct: Float = sps.GetStatPoolValue(statsID, gamedataStatPoolType.Health, true);
    if currentPct > targetPct + 0.5 {
      sps.RequestSettingStatPoolValueIgnoreChangeMode(statsID, gamedataStatPoolType.Health, targetPct, null, true);
      sps.RequestSettingStatPoolValue(statsID, gamedataStatPoolType.Health, targetPct, null, true, true);
      this.DebugLog(s"David HP (\(tag)): \(currentPct)% -> \(targetPct)%.");
    }
  }

  private func ScheduleDavidHealthSettle(delaySeconds: Float) -> Void {
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
    if !IsDefined(ds) {
      return;
    }
    this.m_davidSettleDelayID = ds.DelayCallback(
      EdgerunnersDavidHealthSettleCallback.Create(this),
      delaySeconds,
      false
    );
  }

  public func OnDavidHealthSettleTick() -> Void {
    this.m_davidSettleDelayID = GetInvalidDelayID();
    if !EntityID.IsDefined(this.m_davidSettleEntityID) || this.m_davidSettleTargetPercent >= 99.5 {
      return;
    }

    this.m_davidSettleStep += 1;
    if this.m_davidSettleStep == 1 {
      this.ApplyDavidHealthPercentNow(this.m_davidSettleEntityID, this.m_davidSettleTargetPercent, "0.15s");
      this.ScheduleDavidHealthSettle(0.35);
    } else if this.m_davidSettleStep == 2 {
      this.ApplyDavidHealthPercentNow(this.m_davidSettleEntityID, this.m_davidSettleTargetPercent, "0.50s");
      this.ScheduleDavidHealthSettle(0.50);
    } else {
      this.ApplyDavidHealthPercentNow(this.m_davidSettleEntityID, this.m_davidSettleTargetPercent, "1.00s");
    }
  }

  private func CancelDavidHealthSettle() -> Void {
    if this.m_davidSettleDelayID != GetInvalidDelayID() {
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
      if IsDefined(ds) {
        ds.CancelCallback(this.m_davidSettleDelayID);
      }
      this.m_davidSettleDelayID = GetInvalidDelayID();
    }
    let emptyID: EntityID;
    this.m_davidSettleEntityID = emptyID;
    this.m_davidSettleTargetPercent = 100.0;
    this.m_davidSettleStep = 0;
  }

  private func ApplyKiwiStartingHealth(entID: EntityID, targetPct: Float) -> Void {
    this.CancelKiwiHealthSettle();
    this.m_kiwiSettleEntityID = entID;
    this.m_kiwiSettleTargetPercent = targetPct;
    this.m_kiwiSettleStep = 0;

    this.ApplyKiwiHealthPercentNow(entID, targetPct, "spawn");
    this.ScheduleKiwiHealthSettle(0.15);
    this.DebugLog(s"Applied Kiwi starting HP \(targetPct)% (3-step settle armed: 0.15s, 0.50s, 1.00s).");
  }

  private func ApplyKiwiHealthPercentNow(entID: EntityID, targetPct: Float, tag: String) -> Void {
    if !EntityID.IsDefined(entID) || targetPct >= 99.5 {
      return;
    }
    let idx: Int32 = this.FindSpawnedIndex(entID);
    if idx < 0 || !IsDefined(this.m_spawnedCast[idx]) || !IsDefined(this.m_spawnedCast[idx].puppet) {
      return;
    }
    let kiwi: ref<NPCPuppet> = this.m_spawnedCast[idx].puppet;
    if kiwi.IsDead() {
      return;
    }
    let sps: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(this.GetGameInstance());
    if !IsDefined(sps) {
      return;
    }
    let statsID: StatsObjectID = Cast<StatsObjectID>(entID);
    let currentPct: Float = sps.GetStatPoolValue(statsID, gamedataStatPoolType.Health, true);
    if currentPct > targetPct + 0.5 {
      sps.RequestSettingStatPoolValueIgnoreChangeMode(statsID, gamedataStatPoolType.Health, targetPct, null, true);
      sps.RequestSettingStatPoolValue(statsID, gamedataStatPoolType.Health, targetPct, null, true, true);
      this.DebugLog(s"Kiwi HP (\(tag)): \(currentPct)% -> \(targetPct)%.");
    }
  }

  private func ScheduleKiwiHealthSettle(delaySeconds: Float) -> Void {
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
    if !IsDefined(ds) {
      return;
    }
    this.m_kiwiSettleDelayID = ds.DelayCallback(
      EdgerunnersKiwiHealthSettleCallback.Create(this),
      delaySeconds,
      false
    );
  }

  public func OnKiwiHealthSettleTick() -> Void {
    this.m_kiwiSettleDelayID = GetInvalidDelayID();
    if !EntityID.IsDefined(this.m_kiwiSettleEntityID) || this.m_kiwiSettleTargetPercent >= 99.5 {
      return;
    }

    this.m_kiwiSettleStep += 1;
    if this.m_kiwiSettleStep == 1 {
      this.ApplyKiwiHealthPercentNow(this.m_kiwiSettleEntityID, this.m_kiwiSettleTargetPercent, "0.15s");
      this.ScheduleKiwiHealthSettle(0.35);
    } else if this.m_kiwiSettleStep == 2 {
      this.ApplyKiwiHealthPercentNow(this.m_kiwiSettleEntityID, this.m_kiwiSettleTargetPercent, "0.50s");
      this.ScheduleKiwiHealthSettle(0.50);
    } else {
      this.ApplyKiwiHealthPercentNow(this.m_kiwiSettleEntityID, this.m_kiwiSettleTargetPercent, "1.00s");
    }
  }

  private func CancelKiwiHealthSettle() -> Void {
    if this.m_kiwiSettleDelayID != GetInvalidDelayID() {
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
      if IsDefined(ds) {
        ds.CancelCallback(this.m_kiwiSettleDelayID);
      }
      this.m_kiwiSettleDelayID = GetInvalidDelayID();
    }
    let emptyID: EntityID;
    this.m_kiwiSettleEntityID = emptyID;
    this.m_kiwiSettleTargetPercent = 100.0;
    this.m_kiwiSettleStep = 0;
  }

  private func ClearAllTrackingWithoutDespawn() -> Void {
    ArrayClear(this.m_pendingSpawns);
    ArrayClear(this.m_spawnedCast);
    this.m_pendingSmasherHealthPercent = 100.0;
    this.m_nextDavidHealthPercent = 100.0;
    this.m_nextKiwiHealthPercent = 100.0;
  }

  private const func FindPendingSpawnIndex(requestID: Uint32) -> Int32 {
    let i: Int32 = 0;
    while i < ArraySize(this.m_pendingSpawns) {
      if IsDefined(this.m_pendingSpawns[i]) && this.m_pendingSpawns[i].requestID == requestID {
        return i;
      }
      i += 1;
    }
    return -1;
  }

  private const func FindSpawnedIndex(entityID: EntityID) -> Int32 {
    let i: Int32 = 0;
    while i < ArraySize(this.m_spawnedCast) {
      if IsDefined(this.m_spawnedCast[i]) && Equals(this.m_spawnedCast[i].entityID, entityID) {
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
      ScriptLog(s"[Edgerunners2076:Cast] \(msg)");
    }
  }
}

// =============================================================================
// Vanilla 2.51 @wrapMethod Hooks (Spawner Isolation + Dual-Layer Nametags)
// =============================================================================

@wrapMethod(PreventionSpawnSystem)
protected func SpawnRequestFinished(requestResult: SpawnRequestResult) -> Void {
  let gi: GameInstance = GetGameInstance();
  let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
  if IsDefined(castSys) && castSys.TryHandleSpawnFinished(requestResult) {
    return;
  }
  let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
  if IsDefined(encSys) && encSys.TryHandleRevengeVehicleSpawnFinished(requestResult) {
    return;
  }
  if IsDefined(encSys) && encSys.TryHandleGetawaySuvSpawnFinished(requestResult) {
    return;
  }
  if IsDefined(encSys) && encSys.TryHandleReunionSuvSpawnFinished(requestResult) {
    return;
  }
  if IsDefined(encSys) && encSys.TryHandleFaradayEvacSpawnFinished(requestResult) {
    return;
  }
  if IsDefined(encSys) && encSys.TryHandleMikoshiVanSpawnFinished(requestResult) {
    return;
  }
  if IsDefined(encSys) && encSys.TryHandleWaveSpawnFinished(requestResult) {
    return;
  }
  wrappedMethod(requestResult);
}

@wrapMethod(PreventionSpawnSystem)
protected func DespawnCallback(entityID: EntityID) -> Void {
  let gi: GameInstance = GetGameInstance();
  let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
  let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
  let castHandled: Bool = IsDefined(castSys) && castSys.TryHandleDespawnCallback(entityID);
  let revengeHandled: Bool = IsDefined(encSys) && encSys.TryHandleRevengeEntityDespawn(entityID);
  let suvHandled: Bool = IsDefined(encSys) && encSys.TryHandleGetawaySuvDespawn(entityID);
  let reunionSuvHandled: Bool = IsDefined(encSys) && encSys.TryHandleReunionSuvDespawn(entityID);
  let mikoshiVanHandled: Bool = IsDefined(encSys) && encSys.TryHandleMikoshiVanDespawn(entityID);
  let faradayHandled: Bool = IsDefined(encSys) && encSys.TryHandleFaradayEvacDespawn(entityID);
  if castHandled || revengeHandled || suvHandled || reunionSuvHandled || mikoshiVanHandled || faradayHandled {
    return;
  }
  if IsDefined(encSys) && encSys.TryHandleWaveDespawnCallback(entityID) {
    return;
  }
  wrappedMethod(entityID);
}

@wrapMethod(PreventionSpawnSystem)
protected func VehicleEarlyInit(vehicleObject: ref<WheeledObject>) -> Void {
  let gi: GameInstance = IsDefined(vehicleObject) ? vehicleObject.GetGame() : GetGameInstance();
  let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
  if IsDefined(encSys) && (encSys.ShouldSuppressRevengeVehicleEarlyInit(vehicleObject) || encSys.ShouldSuppressGetawaySuvEarlyInit(vehicleObject) || encSys.ShouldSuppressReunionSuvEarlyInit(vehicleObject) || encSys.ShouldSuppressMikoshiVanEarlyInit(vehicleObject)) {
    return;
  }
  wrappedMethod(vehicleObject);
}

// Layer 1: Simultaneous Floating Overhead World Tags (EntityID-keyed) + Infinite-Range World Pins (5.0 km)
@wrapMethod(WorldMappinsContainerController)
public func CreateMappinUIProfile(mappin: wref<IMappin>, mappinVariant: gamedataMappinVariant, customData: ref<MappinControllerCustomData>) -> MappinUIProfile {
  if IsDefined(mappin) {
    let worldPin: ref<EdgerunnersWorldPinData> = mappin.GetScriptData() as EdgerunnersWorldPinData;
    if IsDefined(worldPin) {
      return MappinUIProfile.Create(
        r"base\\gameplay\\gui\\widgets\\mappins\\quest\\default_mappin.inkwidget",
        t"MappinUISpawnProfile.Always",
        t"WorldMappinUIProfile.Quest"
      );
    }
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(GetGameInstance());
    let isCast: Bool = false;
    if IsDefined(castSys) && castSys.IsCastMappinEntity(mappin.GetEntityID()) {
      isCast = true;
    } else {
      let castData: ref<EdgerunnersCastMappinData> = mappin.GetScriptData() as EdgerunnersCastMappinData;
      if IsDefined(castData) {
        isCast = true;
      }
    }
    if isCast {
      return MappinUIProfile.Create(
        r"base\\gameplay\\gui\\widgets\\mappins\\quest\\default_mappin.inkwidget",
        t"MappinUISpawnProfile.Always",
        t"WorldMappinUIProfile.Interaction"
      );
    }
  }
  return wrappedMethod(mappin, mappinVariant, customData);
}

@addField(QuestMappinController)
private let m_edgerunnersTag: ref<inkText>;

@addField(QuestMappinController)
private let m_er2076CachedMappin: wref<IMappin>;

@addField(QuestMappinController)
private let m_er2076PinKind: Int32;

@addField(QuestMappinController)
private let m_er2076LastEntID: EntityID;

@addField(QuestMappinController)
private let m_er2076LastLabel: String;

@addField(QuestMappinController)
private let m_er2076LastHostile: Bool;

@addField(QuestMappinController)
private let m_er2076LastNameplateVis: Bool;

@addField(QuestMappinController)
private let m_er2076HasNameplateVis: Bool;

@addField(QuestMappinController)
private let m_er2076ChromeHidden: Bool;

@addField(QuestMappinController)
private let m_er2076WorldPinApplied: Bool;

@addMethod(QuestMappinController)
private func ResetEr2076PinCache() -> Void {
  this.m_er2076CachedMappin = null;
  this.m_er2076PinKind = 0;
  let emptyID: EntityID;
  this.m_er2076LastEntID = emptyID;
  this.m_er2076LastLabel = "";
  this.m_er2076LastHostile = false;
  this.m_er2076LastNameplateVis = false;
  this.m_er2076HasNameplateVis = false;
  this.m_er2076ChromeHidden = false;
  this.m_er2076WorldPinApplied = false;
}

@addMethod(QuestMappinController)
private func SyncEr2076PinCacheForCurrentMappin() -> Void {
  if !IsDefined(this.m_mappin) {
    this.ResetEr2076PinCache();
    return;
  }
  let entID: EntityID = this.m_mappin.GetEntityID();
  if this.m_er2076PinKind == 0
    || this.m_mappin != this.m_er2076CachedMappin
    || NotEquals(entID, this.m_er2076LastEntID) {
    this.ResetEr2076PinCache();
    this.m_er2076CachedMappin = this.m_mappin;
    this.m_er2076LastEntID = entID;
    if IsDefined(this.m_mappin.GetScriptData() as EdgerunnersWorldPinData) {
      this.m_er2076PinKind = 3;
      return;
    }
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(GetGameInstance());
    if (IsDefined(castSys) && castSys.IsCastMappinEntity(entID))
      || IsDefined(this.m_mappin.GetScriptData() as EdgerunnersCastMappinData) {
      this.m_er2076PinKind = 2;
      return;
    }
    this.m_er2076PinKind = 1;
  }
}

@addMethod(QuestMappinController)
private func ApplyEdgerunnersCastTag(forceChromeHide: Bool) -> Bool {
  this.SyncEr2076PinCacheForCurrentMappin();
  if this.m_er2076PinKind != 2 || !IsDefined(this.m_mappin) {
    if this.m_er2076PinKind == 1 && IsDefined(this.m_edgerunnersTag) && this.m_edgerunnersTag.IsVisible() {
      this.m_edgerunnersTag.SetVisible(false);
    }
    return false;
  }

  let label: String = "";
  let isHostile: Bool = false;
  let entID: EntityID = this.m_er2076LastEntID;
  let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(GetGameInstance());
  if IsDefined(castSys) && castSys.IsCastMappinEntity(entID) {
    label = castSys.GetCastLabelByEntityID(entID);
    isHostile = castSys.IsCastEntityHostile(entID);
  } else {
    let castData: ref<EdgerunnersCastMappinData> = this.m_mappin.GetScriptData() as EdgerunnersCastMappinData;
    if IsDefined(castData) {
      label = castData.m_label;
      isHostile = castData.m_isHostile;
    }
  }

  if Equals(label, "") {
    if IsDefined(this.m_edgerunnersTag) {
      this.m_edgerunnersTag.SetVisible(false);
    }
    return false;
  }

  // Hide ALL default quest-marker chrome only on first apply or UpdateIcon() so MappinUIUtils 'invalid' sprite never appears.
  if forceChromeHide || !this.m_er2076ChromeHidden {
    if inkWidgetRef.IsValid(this.iconWidget) { inkWidgetRef.SetVisible(this.iconWidget, false); }
    if inkWidgetRef.IsValid(this.playerTrackedWidget) { inkWidgetRef.SetVisible(this.playerTrackedWidget, false); }
    if inkWidgetRef.IsValid(this.m_scanningDiamond) { inkWidgetRef.SetVisible(this.m_scanningDiamond, false); }
    if inkWidgetRef.IsValid(this.m_arrowPart) { inkWidgetRef.SetVisible(this.m_arrowPart, false); }
    if inkWidgetRef.IsValid(this.m_arrowCanvas) { inkWidgetRef.SetVisible(this.m_arrowCanvas, false); }
    if inkWidgetRef.IsValid(this.distanceText) { inkWidgetRef.SetVisible(this.distanceText, false); }
    if inkWidgetRef.IsValid(this.m_portalIcon) { inkWidgetRef.SetVisible(this.m_portalIcon, false); }
    if inkWidgetRef.IsValid(this.displayName) { inkWidgetRef.SetVisible(this.displayName, false); }
    this.m_er2076ChromeHidden = true;
  }

  let createdTag: Bool = false;
  if !IsDefined(this.m_edgerunnersTag) {
    let root: ref<inkCompoundWidget> = this.m_root;
    if !IsDefined(root) {
      root = this.GetRootCompoundWidget();
    }
    if IsDefined(root) {
      let tag: ref<inkText> = new inkText();
      tag.SetName(n"EdgerunnersCastTag");
      tag.SetFontFamily("base\\gameplay\\gui\\fonts\\blender\\blender.inkfontfamily", n"Bold");
      tag.SetFontSize(28);
      tag.SetLetterCase(textLetterCase.UpperCase);
      tag.SetAnchor(inkEAnchor.Centered);
      tag.SetAnchorPoint(0.5, 0.5);
      tag.SetMargin(0.0, -28.0, 0.0, 0.0);
      tag.SetFitToContent(true);
      tag.Reparent(root);
      this.m_edgerunnersTag = tag;
      createdTag = true;
    }
  }

  if IsDefined(this.m_edgerunnersTag) {
    if createdTag || NotEquals(label, this.m_er2076LastLabel) || NotEquals(isHostile, this.m_er2076LastHostile) {
      this.m_edgerunnersTag.SetText(label);
      let tint: HDRColor;
      if StrContains(label, "[DEAD]") {
        tint.Red = 0.55; tint.Green = 0.55; tint.Blue = 0.58; tint.Alpha = 0.85;
      } else if isHostile {
        tint.Red = 1.0; tint.Green = 0.25; tint.Blue = 0.25; tint.Alpha = 1.0;
      } else if StrContains(label, "[DOWNED") {
        tint.Red = 1.0; tint.Green = 0.65; tint.Blue = 0.15; tint.Alpha = 1.0;
      } else {
        tint.Red = 0.32; tint.Green = 0.92; tint.Blue = 1.0; tint.Alpha = 1.0;
      }
      this.m_edgerunnersTag.SetTintColor(tint);
      this.m_er2076LastLabel = label;
      this.m_er2076LastHostile = isHostile;
    }
    if createdTag || !this.m_er2076HasNameplateVis || NotEquals(this.nameplateVisible, this.m_er2076LastNameplateVis) {
      this.m_edgerunnersTag.SetVisible(!this.nameplateVisible);
      this.m_er2076LastNameplateVis = this.nameplateVisible;
      this.m_er2076HasNameplateVis = true;
    }
  }

  return true;
}

@addMethod(QuestMappinController)
private func ApplyEdgerunnersWorldPin() -> Void {
  if this.m_er2076PinKind != 3 || !IsDefined(this.m_mappin) {
    return;
  }
  let worldPin: ref<EdgerunnersWorldPinData> = this.m_mappin.GetScriptData() as EdgerunnersWorldPinData;
  if !IsDefined(worldPin) {
    return;
  }
  if this.m_er2076WorldPinApplied && !worldPin.m_isPulsing {
    return;
  }

  let tint: HDRColor;
  if worldPin.m_isOptional {
    // Cyan/Blue for Optional Objective (Limiter Override, Breach Rogue AV, Epilogue)
    tint.Red = 0.0; tint.Green = 0.92; tint.Blue = 1.0; tint.Alpha = 1.0;
  } else {
    // Yellow/Gold for Primary Objective / Extraction Exit / Save David / Ghost Ping
    tint.Red = 1.0; tint.Green = 0.82; tint.Blue = 0.24; tint.Alpha = 1.0;
  }
  if worldPin.m_isPulsing {
    let simTime: Float = EngineTime.ToFloat(GameInstance.GetSimTime(GetGameInstance()));
    tint.Alpha = 0.45 + 0.55 * (0.5 + 0.5 * SinF(simTime * 6.0));
  }

  if inkWidgetRef.IsValid(this.iconWidget) {
    inkWidgetRef.SetVisible(this.iconWidget, true);
    inkWidgetRef.SetTintColor(this.iconWidget, tint);
  }
  if inkWidgetRef.IsValid(this.distanceText) {
    inkWidgetRef.SetVisible(this.distanceText, true);
    inkWidgetRef.SetTintColor(this.distanceText, tint);
  }

  if !IsDefined(this.m_edgerunnersTag) {
    let root: ref<inkCompoundWidget> = this.m_root;
    if !IsDefined(root) {
      root = this.GetRootCompoundWidget();
    }
    if IsDefined(root) {
      let tag: ref<inkText> = new inkText();
      tag.SetName(n"EdgerunnersWorldPinTag");
      tag.SetFontFamily("base\\gameplay\\gui\\fonts\\blender\\blender.inkfontfamily", n"Bold");
      tag.SetFontSize(22);
      tag.SetLetterCase(textLetterCase.UpperCase);
      tag.SetAnchor(inkEAnchor.Centered);
      tag.SetAnchorPoint(0.5, 0.5);
      tag.SetMargin(0.0, -34.0, 0.0, 0.0);
      tag.SetFitToContent(true);
      tag.Reparent(root);
      this.m_edgerunnersTag = tag;
    }
  }

  if IsDefined(this.m_edgerunnersTag) {
    if !this.m_er2076WorldPinApplied || NotEquals(worldPin.m_pinLabel, this.m_er2076LastLabel) {
      this.m_edgerunnersTag.SetText(worldPin.m_pinLabel);
      this.m_er2076LastLabel = worldPin.m_pinLabel;
    }
    this.m_edgerunnersTag.SetTintColor(tint);
    this.m_edgerunnersTag.SetVisible(true);
  }
  this.m_er2076WorldPinApplied = true;
}

@wrapMethod(QuestMappinController)
protected func UpdateIcon() -> Void {
  if this.ApplyEdgerunnersCastTag(true) {
    return;
  }
  wrappedMethod();
}

@wrapMethod(QuestMappinController)
protected cb func OnIntro() -> Bool {
  this.ResetEr2076PinCache();
  let res: Bool = wrappedMethod();
  if !this.ApplyEdgerunnersCastTag(true) {
    this.ApplyEdgerunnersWorldPin();
  }
  return res;
}

@wrapMethod(QuestMappinController)
protected cb func OnUpdate() -> Bool {
  let res: Bool = wrappedMethod();
  this.SyncEr2076PinCacheForCurrentMappin();
  if this.m_er2076PinKind == 1 {
    return res;
  }
  if this.m_er2076PinKind == 2 {
    this.ApplyEdgerunnersCastTag(false);
  } else if this.m_er2076PinKind == 3 {
    this.ApplyEdgerunnersWorldPin();
  }
  return res;
}

@wrapMethod(QuestMappinController)
protected cb func OnNameplate(isNameplateVisible: Bool, nameplateController: wref<NpcNameplateGameController>) -> Bool {
  let res: Bool = wrappedMethod(isNameplateVisible, nameplateController);
  this.m_er2076HasNameplateVis = false;
  this.ApplyEdgerunnersCastTag(false);
  return res;
}

// Layer 2: Crosshair Nameplate + 35m Range + Kiroshi Scanner Name
@wrapMethod(NameplateVisualsLogicController)
public func SetVisualData(puppet: ref<GameObject>, const incomingData: script_ref<NPCNextToTheCrosshair>, opt isNewNpc: Bool) -> Void {
  wrappedMethod(puppet, incomingData, isNewNpc);

  if !IsDefined(puppet) {
    return;
  }
  let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(puppet.GetGame());
  if IsDefined(castSys) {
    let label: String = castSys.GetCastLabelForPuppet(puppet);
    if NotEquals(label, "") {
      inkTextRef.SetText(this.m_nameTextMain, label);
      inkWidgetRef.SetVisible(this.m_nameTextMain, true);
      if IsDefined(this.m_rootWidget) {
        this.m_rootWidget.SetVisible(!this.m_forceHide && !this.m_npcDefeated);
      }
    }
  }
}

@wrapMethod(NpcNameplateGameController)
private func HelperCheckDistance(entity: ref<Entity>) -> Bool {
  let obj: ref<GameObject> = entity as GameObject;
  if IsDefined(obj) {
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(obj.GetGame());
    if IsDefined(castSys) {
      let label: String = castSys.GetCastLabelForPuppet(obj);
      if NotEquals(label, "") {
        return this.GetDistanceToEntity(entity) < 35.0;
      }
    }
  }
  return wrappedMethod(entity);
}

// Upstream Kiroshi Optics Scanner + Quickhack target display name override (clears Cesar/fallback FullDisplayName).
@wrapMethod(NPCPuppet)
public const func CompileScannerChunks() -> Bool {
  let ok: Bool = wrappedMethod();
  if ok {
    EdgerunnersCastSystem.ApplyScannerNameChunkOverride(this.GetGame(), this.GetEntityID(), this.GetRecordID());
  }
  return ok;
}

@wrapMethod(ScannerNPCHeaderGameController)
protected cb func OnNameChanged(value: Variant) -> Bool {
  let res: Bool = wrappedMethod(value);
  let ownerObj: ref<GameObject> = this.GetOwnerEntity() as GameObject;
  let gi: GameInstance = IsDefined(ownerObj) ? ownerObj.GetGame() : GetGameInstance();
  let scannerBB: ref<IBlackboard> = GameInstance.GetBlackboardSystem(gi).Get(GetAllBlackboardDefs().UI_Scanner);
  if IsDefined(scannerBB) {
    let scannedID: EntityID = scannerBB.GetEntityID(GetAllBlackboardDefs().UI_Scanner.ScannedObject);
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    if IsDefined(castSys) && EntityID.IsDefined(scannedID) {
      let scannerName: String = castSys.GetScannerDisplayNameByEntityID(scannedID);
      if NotEquals(scannerName, "") {
        inkTextRef.SetText(this.m_nameText, scannerName);
        this.m_isValidName = true;
        this.UpdateGlobalVisibility();
      }
    }
  }
  return res;
}

// Exposes ReactionManagerComponent.SetReactionPreset (private in 2.51) so spawned friendly allies
// using vanilla NoReaction fallback records can switch cleanly to Ganger_Aggressive at runtime.
@addMethod(ReactionManagerComponent)
public func EdgerunnersForceAggressivePreset() -> Void {
  let rec: ref<ReactionPreset_Record> = TweakDBInterface.GetReactionPresetRecord(t"ReactionPresets.Ganger_Aggressive");
  if IsDefined(rec) {
    this.SetReactionPreset(rec);
  }
}

@addMethod(ReactionManagerComponent)
public func EdgerunnersForceNoReactionPreset() -> Void {
  let rec: ref<ReactionPreset_Record> = TweakDBInterface.GetReactionPresetRecord(t"ReactionPresets.NoReaction");
  if IsDefined(rec) {
    this.SetReactionPreset(rec);
  }
}

// Automatically keeps V's appearance preset cache fresh while browsing/confirming at a Ripperdoc or Mirror.
@wrapMethod(characterCreationBodyMorphMenu)
protected cb func OnInitializeOptionsList(evt: ref<gameuiCharacterCustomizationSystem_OnInitializeOptionsListEvent>) -> Bool {
  let res: Bool = wrappedMethod(evt);
  EdgerunnersCastSystem.CacheMenuPresetForObject(this.GetPlayerControlledObject());
  return res;
}

@wrapMethod(characterCreationBodyMorphMenu)
protected cb func OnSliderChange(widget: wref<inkWidget>) -> Bool {
  let res: Bool = wrappedMethod(widget);
  EdgerunnersCastSystem.CacheMenuPresetForObject(this.GetPlayerControlledObject());
  return res;
}

@wrapMethod(characterCreationBodyMorphMenu)
protected cb func OnColorSelected(widget: wref<inkWidget>) -> Bool {
  let res: Bool = wrappedMethod(widget);
  EdgerunnersCastSystem.CacheMenuPresetForObject(this.GetPlayerControlledObject());
  return res;
}

@wrapMethod(characterCreationBodyMorphMenu)
public func ConfirmCustomizedCharacter() -> Void {
  EdgerunnersCastSystem.CacheMenuPresetForObject(this.GetPlayerControlledObject());
  wrappedMethod();
}
