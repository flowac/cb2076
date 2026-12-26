module Edgerunners2076

// =============================================================================
// Canonical TweakDB Record Registry for Edgerunners 2076 Mortal Clones & Proxies
// =============================================================================

public abstract class EdgerunnersRecords {

  // Mortal ally clones (stripped of Invulnerable / Immortal / VeryHighHealth)
  public static func Panam() -> TweakDBID { return t"Character.Edgerunners2076_Panam"; }
  public static func Mitch() -> TweakDBID { return t"Character.Edgerunners2076_Mitch"; }
  public static func Rogue() -> TweakDBID { return t"Character.Edgerunners2076_Rogue"; }
  public static func Weyland() -> TweakDBID { return t"Character.Edgerunners2076_Weyland"; }

  // Vanilla/EP1 proxy Edgerunners crew records
  public static func David() -> TweakDBID { return t"Character.Edgerunners2076_David"; }
  public static func Lucy() -> TweakDBID { return t"Character.Edgerunners2076_Lucy"; }
  public static func Maine() -> TweakDBID { return t"Character.Edgerunners2076_Maine"; }
  public static func Kiwi() -> TweakDBID { return t"Character.Edgerunners2076_Kiwi"; }
  public static func Rebecca() -> TweakDBID { return t"Character.Edgerunners2076_Rebecca"; }
  public static func Ozob() -> TweakDBID { return t"Character.Edgerunners2076_Ozob"; }
  public static func Falco() -> TweakDBID { return t"Character.Edgerunners2076_Falco"; }

  // Bleed-out status effect (with vanilla DefeatedWithRecover fallback)
  public static func AllyBleedoutEffect() -> TweakDBID { return t"BaseStatusEffect.Edgerunners2076_AllyBleedout"; }
  public static func AllyBleedoutFallback() -> TweakDBID { return t"BaseStatusEffect.DefeatedWithRecover"; }

  public static func ResolveMortalAllyId(recordID: TweakDBID, out ally: EdgerunnersAllyId) -> Bool {
    if recordID == EdgerunnersRecords.Panam() {
      ally = EdgerunnersAllyId.Panam;
      return true;
    }
    if recordID == EdgerunnersRecords.Mitch() {
      ally = EdgerunnersAllyId.Mitch;
      return true;
    }
    if recordID == EdgerunnersRecords.Rogue() {
      ally = EdgerunnersAllyId.Rogue;
      return true;
    }
    if recordID == EdgerunnersRecords.Weyland() {
      ally = EdgerunnersAllyId.Weyland;
      return true;
    }
    return false;
  }

  public static func IsAnyEdgerunnersRecord(recordID: TweakDBID) -> Bool {
    return recordID == EdgerunnersRecords.Panam()
      || recordID == EdgerunnersRecords.Mitch()
      || recordID == EdgerunnersRecords.Rogue()
      || recordID == EdgerunnersRecords.Weyland()
      || recordID == EdgerunnersRecords.David()
      || recordID == EdgerunnersRecords.Lucy()
      || recordID == EdgerunnersRecords.Maine()
      || recordID == EdgerunnersRecords.Kiwi()
      || recordID == EdgerunnersRecords.Rebecca()
      || recordID == EdgerunnersRecords.Ozob()
      || recordID == EdgerunnersRecords.Falco();
  }

  public static func IsAnyOzobRecord(recordID: TweakDBID) -> Bool {
    return recordID == EdgerunnersRecords.Ozob()
      || recordID == t"Character.Ozob"
      || recordID == t"Character.mq025_ozob_fist_fight";
  }

  public static func IsSmasherRecord(recordID: TweakDBID) -> Bool {
    return recordID == t"Character.q113_boss_smasher"
      || recordID == t"Character.q116_boss_smasher"
      || recordID == t"Character.Smasher"
      || recordID == t"Character.main_boss_adam_smasher";
  }

  public static func IsEdgerunnersDavid(recordID: TweakDBID) -> Bool {
    return recordID == EdgerunnersRecords.David();
  }

  // Strict hologram whitelist for post-Mikoshi Johnny suppression (never matches playable johnny_replacer).
  public static func IsJohnnyHologramRecord(recordID: TweakDBID) -> Bool {
    return recordID == t"Character.Silverhand"
      || recordID == t"Character.johnny_mirror"
      || recordID == t"Character.q115_suicide_johnny";
  }

  // Strict vanilla romance interest whitelist (excludes sq027_panam_fpp, sq029_sobchak_vr,
  // sq011_kerry_bot, and Character.Edgerunners2076_Panam).
  public static func ResolveMortalRomanceId(recordID: TweakDBID, out romance: EdgerunnersRomanceId) -> Bool {
    if recordID == t"Character.Panam" {
      romance = EdgerunnersRomanceId.Panam;
      return true;
    }
    if recordID == t"Character.Judy" {
      romance = EdgerunnersRomanceId.Judy;
      return true;
    }
    if recordID == t"Character.Sobchak" {
      romance = EdgerunnersRomanceId.River;
      return true;
    }
    if recordID == t"Character.Kerry" {
      romance = EdgerunnersRomanceId.Kerry;
      return true;
    }
    return false;
  }

  public static func IsMortalRomanceRecord(recordID: TweakDBID) -> Bool {
    let romance: EdgerunnersRomanceId;
    return EdgerunnersRecords.ResolveMortalRomanceId(recordID, romance);
  }
}

// =============================================================================
// Bleed-Out Countdown DelayCallback (Weak Ref -> Zero Cycle)
// =============================================================================

public class EdgerunnersMortalityDelayCallback extends DelayCallback {
  private let m_system: wref<EdgerunnersMortalitySystem>;
  private let m_kind: Int32;
  private let m_ally: EdgerunnersAllyId;

  public static func Create(system: ref<EdgerunnersMortalitySystem>, kind: Int32, opt ally: EdgerunnersAllyId) -> ref<EdgerunnersMortalityDelayCallback> {
    let cb: ref<EdgerunnersMortalityDelayCallback> = new EdgerunnersMortalityDelayCallback();
    cb.m_system = system;
    cb.m_kind = kind;
    cb.m_ally = ally;
    return cb;
  }

  public func Call() -> Void {
    if !IsDefined(this.m_system) {
      return;
    }
    switch this.m_kind {
      case 1: this.m_system.OnAllyBleedoutTick(this.m_ally); break;
      case 2: this.m_system.OnJohnnySuppressTick(); break;
      case 3: this.m_system.OnDeferredDeadRomanceTick(); break;
      default: break;
    }
  }
}

// =============================================================================
// Mortal Ally Combat, 6-8s Bleed-Out Rescue Window & David 10% Clamp System
// Zero persistent fields; QuestsSystem facts remain sole persisted truth.
// =============================================================================

public class EdgerunnersMortalitySystem extends ScriptableSystem {

  // Transient handles only (never persistent).
  private let m_panamPuppet: wref<NPCPuppet>;
  private let m_mitchPuppet: wref<NPCPuppet>;
  private let m_mitchBleedoutDelayID: DelayID;
  private let m_lastPlayerHitSmasherTime: Float;
  private let m_isKillingSmasher: Bool;
  private let m_isStrippingGodMode: Bool;
  private let m_lastGutsDropEntityID: EntityID;
  private let m_lastLucyJacketDropEntityID: EntityID;
  private let m_suppressedJohnnyPuppets: array<wref<NPCPuppet>>;
  private let m_suppressedJohnnyIDs: array<EntityID>;
  private let m_johnnySuppressDelayID: DelayID;
  private let m_scaledRomanceEntities: array<EntityID>;
  private let m_deferredDeadRomancePuppets: array<wref<NPCPuppet>>;
  private let m_deferredDeadRomanceIDs: array<EntityID>;
  private let m_romanceSuppressDelayID: DelayID;
  private let m_trackedRomancePuppets: array<wref<NPCPuppet>>;
  private let m_trackedVendorPuppets: array<wref<NPCPuppet>>;

  public static func GetSystemName() -> CName {
    return n"Edgerunners2076.EdgerunnersMortalitySystem";
  }

  public static func GetInstance(gi: GameInstance) -> ref<EdgerunnersMortalitySystem> {
    if !GameInstance.IsValid(gi) {
      return null;
    }
    return GameInstance.GetScriptableSystemsContainer(gi).Get(EdgerunnersMortalitySystem.GetSystemName()) as EdgerunnersMortalitySystem;
  }

  public func OnAttach() -> Void {
    this.m_mitchBleedoutDelayID = GetInvalidDelayID();
    this.m_lastPlayerHitSmasherTime = -999.0;
    this.m_isKillingSmasher = false;
    this.m_isStrippingGodMode = false;
    let emptyGutsID: EntityID;
    this.m_lastGutsDropEntityID = emptyGutsID;
    this.m_lastLucyJacketDropEntityID = emptyGutsID;
    this.m_johnnySuppressDelayID = GetInvalidDelayID();
    this.m_romanceSuppressDelayID = GetInvalidDelayID();
    ArrayClear(this.m_suppressedJohnnyPuppets);
    ArrayClear(this.m_suppressedJohnnyIDs);
    ArrayClear(this.m_scaledRomanceEntities);
    ArrayClear(this.m_deferredDeadRomancePuppets);
    ArrayClear(this.m_deferredDeadRomanceIDs);
    ArrayClear(this.m_trackedRomancePuppets);
    ArrayClear(this.m_trackedVendorPuppets);
  }

  public func OnDetach() -> Void {
    this.CancelBleedoutTimer(EdgerunnersAllyId.Mitch);
    this.CancelJohnnySuppressTimer();
    this.CancelRomanceSuppressTimer();
    ArrayClear(this.m_suppressedJohnnyPuppets);
    ArrayClear(this.m_suppressedJohnnyIDs);
    ArrayClear(this.m_scaledRomanceEntities);
    ArrayClear(this.m_deferredDeadRomancePuppets);
    ArrayClear(this.m_deferredDeadRomanceIDs);
    ArrayClear(this.m_trackedRomancePuppets);
    ArrayClear(this.m_trackedVendorPuppets);
    this.m_panamPuppet = null;
    this.m_mitchPuppet = null;
    this.m_lastPlayerHitSmasherTime = -999.0;
    this.m_isKillingSmasher = false;
    this.m_isStrippingGodMode = false;
    let emptyGutsID: EntityID;
    this.m_lastGutsDropEntityID = emptyGutsID;
    this.m_lastLucyJacketDropEntityID = emptyGutsID;
  }

  public func OnRestored(saveVersion: Int32, gameVersion: Int32) -> Void {
    this.CancelBleedoutTimer(EdgerunnersAllyId.Mitch);
    this.CancelJohnnySuppressTimer();
    this.CancelRomanceSuppressTimer();
    ArrayClear(this.m_suppressedJohnnyPuppets);
    ArrayClear(this.m_suppressedJohnnyIDs);
    ArrayClear(this.m_scaledRomanceEntities);
    ArrayClear(this.m_deferredDeadRomancePuppets);
    ArrayClear(this.m_deferredDeadRomanceIDs);
    ArrayClear(this.m_trackedRomancePuppets);
    ArrayClear(this.m_trackedVendorPuppets);
    this.m_panamPuppet = null;
    this.m_mitchPuppet = null;
    this.m_lastPlayerHitSmasherTime = -999.0;
    this.m_isKillingSmasher = false;
    this.m_isStrippingGodMode = false;
    let emptyGutsID: EntityID;
    this.m_lastGutsDropEntityID = emptyGutsID;
    this.m_lastLucyJacketDropEntityID = emptyGutsID;
  }

  // ---------------------------------------------------------------------------
  // 1. David 10% HP Clamp Query (Save-Rogue-First Aldecaldo Heroic Charge)
  // ---------------------------------------------------------------------------

  // Active while V chose Save Rogue First and David is not yet stabilized or dead,
  // and clears automatically if Rogue dies (Relic seizure -> Smasher executes David).
  public const func IsDavidClampActive() -> Bool {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGameInstance());
    if !IsDefined(qs) {
      return false;
    }
    return qs.GetFact(EdgerunnersFacts.TriageChoice()) == EnumInt(EdgerunnersTriageChoice.SaveRogueFirst)
      && qs.GetFact(EdgerunnersFacts.DavidStabilized()) == 0
      && qs.GetFact(EdgerunnersFacts.DavidDead()) == 0
      && qs.GetFact(EdgerunnersFacts.RelicSeizureActive()) == 0;
  }

  // ---------------------------------------------------------------------------
  // 2. Panam & Mitch 6-8s Downed / Bleed-Out Rescue Window
  // ---------------------------------------------------------------------------

  public func BeginAllyBleedout(ally: EdgerunnersAllyId, npc: ref<NPCPuppet>) -> Bool {
    // Only Mitch retains the downed/bleed-out rescue window; Panam dies immediately like all romance interests.
    if !Equals(ally, EdgerunnersAllyId.Mitch) {
      return false;
    }

    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if !IsDefined(qs) || !IsDefined(stateSys) {
      return false;
    }

    // Already dead or already bleeding out -> do not restart window.
    if this.IsAllyDead(qs, ally) || this.IsAllyDowned(qs, ally) {
      return false;
    }

    this.m_mitchPuppet = npc;

    if IsDefined(npc) {
      this.ApplyBleedoutEffectToPuppet(npc);
      let sps: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(gi);
      if IsDefined(sps) {
        sps.RequestSettingStatPoolValue(Cast<StatsObjectID>(npc.GetEntityID()), gamedataStatPoolType.Health, 1.0, null, true);
      }
    }

    let durationSec: Int32 = RoundF(EdgerunnersConfig.AllyBleedoutDefaultSeconds());
    stateSys.SetAllyDowned(ally, true);
    this.SetBleedoutSecondsFact(qs, ally, durationSec);
    this.ScheduleNextBleedoutTick(ally);

    let feedback: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if IsDefined(feedback) {
      feedback.ShowAllyBleedoutBanner(this.GetAllyDisplayName(ally), durationSec);
    }

    this.DebugLog(s"\(this.GetAllyDisplayName(ally)) downed; \(durationSec)s bleed-out rescue window started.");
    return true;
  }

  public func RescueDownedAlly(ally: EdgerunnersAllyId) -> Bool {
    if !Equals(ally, EdgerunnersAllyId.Panam) && !Equals(ally, EdgerunnersAllyId.Mitch) {
      return false;
    }

    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if !IsDefined(qs) || !IsDefined(stateSys) {
      return false;
    }
    if !this.IsAllyDowned(qs, ally) || this.IsAllyDead(qs, ally) {
      return false;
    }

    this.CancelBleedoutTimer(ally);
    this.SetBleedoutSecondsFact(qs, ally, 0);

    let npc: ref<NPCPuppet> = this.GetTrackedPuppet(ally);
    if IsDefined(npc) {
      this.RemoveBleedoutEffectFromPuppet(npc);
      let sps: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(gi);
      if IsDefined(sps) {
        sps.RequestSettingStatPoolValue(Cast<StatsObjectID>(npc.GetEntityID()), gamedataStatPoolType.Health, 40.0, null, true);
      }
    }

    stateSys.RecordAllyRescued(ally);
    let feedback: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if IsDefined(feedback) {
      feedback.ShowAllyRescuedBanner(this.GetAllyDisplayName(ally));
    }

    this.DebugLog(s"\(this.GetAllyDisplayName(ally)) rescued before bleed-out expiry.");
    return true;
  }

  public func OnAllyBleedoutTick(ally: EdgerunnersAllyId) -> Void {
    this.ClearBleedoutDelayHandle(ally);

    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if !IsDefined(qs) {
      return;
    }
    if !this.IsAllyDowned(qs, ally) || this.IsAllyDead(qs, ally) {
      return;
    }

    let nextSec: Int32 = this.GetBleedoutSecondsFact(qs, ally) - 1;
    if nextSec <= 0 {
      this.FinalizeAllyBleedoutDeath(ally);
      return;
    }

    this.SetBleedoutSecondsFact(qs, ally, nextSec);
    let feedback: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if IsDefined(feedback) {
      feedback.ShowAllyBleedoutBanner(this.GetAllyDisplayName(ally), nextSec);
    }
    this.ScheduleNextBleedoutTick(ally);
  }

  private func FinalizeAllyBleedoutDeath(ally: EdgerunnersAllyId) -> Void {
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if !IsDefined(qs) || !IsDefined(stateSys) {
      return;
    }

    this.CancelBleedoutTimer(ally);
    this.SetBleedoutSecondsFact(qs, ally, 0);

    let npc: ref<NPCPuppet> = this.GetTrackedPuppet(ally);
    if !IsDefined(npc) {
      let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
      if IsDefined(castSys) {
        npc = castSys.GetLivePuppetForRole(Equals(ally, EdgerunnersAllyId.Panam) ? EdgerunnersCastRole.Panam : EdgerunnersCastRole.Mitch);
      }
    }
    if IsDefined(npc) {
      this.RemoveBleedoutEffectFromPuppet(npc);
      let castSys2: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
      if IsDefined(castSys2) {
        castSys2.KillCastPuppet(npc);
      } else {
        this.StripGodMode(npc);
        npc.SetIsDefeatMechanicActive(false);
        if !npc.IsDead() {
          npc.Kill(null, false, false);
        }
        StatusEffectHelper.ApplyStatusEffect(npc, t"BaseStatusEffect.ForceKill");
      }
    }

    stateSys.RecordAllyDeath(ally);
    let feedback: ref<EdgerunnersFeedbackSystem> = EdgerunnersFeedbackSystem.GetInstance(gi);
    if IsDefined(feedback) {
      feedback.ShowAllyKiaBanner(this.GetAllyDisplayName(ally), true);
    }

    this.DebugLog(s"\(this.GetAllyDisplayName(ally)) bled out (0s) -> permanent KIA.");
  }

  // Cancels active Mitch bleed-out rescue timer and clears downed state without marking dead.
  public func CancelAllBleedoutTimers() -> Void {
    this.CancelBleedoutTimer(EdgerunnersAllyId.Mitch);
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGameInstance());
    if IsDefined(qs) {
      qs.SetFact(EdgerunnersFacts.MitchDowned(), 0);
      qs.SetFact(EdgerunnersFacts.MitchBleedoutSec(), 0);
    }
  }

  // ---------------------------------------------------------------------------
  // 3. CET-Safe Zero-Arg Simulation & Query Helpers (No Lua Enum Indexing)
  // ---------------------------------------------------------------------------

  public func CancelBleedoutForAlly(ally: EdgerunnersAllyId) -> Void {
    this.CancelBleedoutTimer(ally);
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGameInstance());
    if IsDefined(qs) {
      this.SetBleedoutSecondsFact(qs, ally, 0);
    }
  }

  public func RescueMitch() -> Bool {
    return this.RescueDownedAlly(EdgerunnersAllyId.Mitch);
  }

  public const func GetMitchBleedoutRemaining() -> Int32 {
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(this.GetGameInstance());
    return IsDefined(qs) ? qs.GetFact(EdgerunnersFacts.MitchBleedoutSec()) : 0;
  }

  // ---------------------------------------------------------------------------
  // 4. Belt-and-Suspenders GodMode Stripping & Potential-Death / Death Routing
  // ---------------------------------------------------------------------------

  public func StripGodMode(npc: ref<NPCPuppet>) -> Void {
    if !IsDefined(npc) {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    let entID: EntityID = npc.GetEntityID();
    let statsID: StatsObjectID = Cast<StatsObjectID>(entID);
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
      gms.DisableOverride(entID, n"Default");
    }

    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
    if IsDefined(ses) {
      ses.RemoveStatusEffect(entID, t"BaseStatusEffect.Invulnerable");
      ses.RemoveStatusEffect(entID, t"BaseStatusEffect.InvulnerableAfterDefeated");
    }

    let ss: ref<StatsSystem> = GameInstance.GetStatsSystem(gi);
    if IsDefined(ss) {
      ss.RemoveAllModifiers(statsID, gamedataStatType.IsInvulnerable, true);
      ss.ForceModifier(statsID, RPGManager.CreateStatModifier(gamedataStatType.IsInvulnerable, gameStatModifierType.Additive, 0.0));
    }

    let hrc: ref<HitReactionComponent> = npc.GetHitReactionComponent();
    if IsDefined(hrc) {
      hrc.UpdateOwnerIsInvulnerableData(0.0);
    }
  }

  // Normalizes runtime Max HP, Armor, subdermal tanking, and quickhack immunities on spawned cast
  // puppets (overrides vanilla NPCRarity.Elite / VeryHighHealth / HasSubdermalArmor* curves).
  public func ApplyMortalCastStats(npc: ref<NPCPuppet>, role: EdgerunnersCastRole, opt initialHpPct: Float) -> Void {
    if !IsDefined(npc) || Equals(role, EdgerunnersCastRole.Smasher) {
      return;
    }

    let gi: GameInstance = this.GetGameInstance();
    let entID: EntityID = npc.GetEntityID();
    let statsID: StatsObjectID = Cast<StatsObjectID>(entID);

    let castSysStats: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let isHostileMaine: Bool = Equals(role, EdgerunnersCastRole.Maine)
      && IsDefined(castSysStats)
      && castSysStats.IsCastEntityHostile(entID);

    let targetHP: Float = 550.0;
    if Equals(role, EdgerunnersCastRole.Panam) || Equals(role, EdgerunnersCastRole.Mitch) {
      targetHP = EdgerunnersConfig.AldecaldoAllyMaxHealth();
    }
    else if Equals(role, EdgerunnersCastRole.Rogue) { targetHP = EdgerunnersConfig.RogueMaxHealth(); }
    else if Equals(role, EdgerunnersCastRole.Weyland) { targetHP = EdgerunnersConfig.WeylandMaxHealth(); }
    else if Equals(role, EdgerunnersCastRole.David) { targetHP = EdgerunnersConfig.DavidMaxHealth(); }
    else if Equals(role, EdgerunnersCastRole.Lucy) { targetHP = EdgerunnersConfig.LucyMaxHealth(); }
    else if Equals(role, EdgerunnersCastRole.Maine) {
      if isHostileMaine {
        targetHP = EdgerunnersConfig.MainePsychoMaxHealth();
      }
    }
    else if Equals(role, EdgerunnersCastRole.Kiwi) { targetHP = EdgerunnersConfig.KiwiMaxHealth(); }
    else if Equals(role, EdgerunnersCastRole.Rebecca) { targetHP = EdgerunnersConfig.RebeccaMaxHealth(); }
    else if Equals(role, EdgerunnersCastRole.Falco) { targetHP = EdgerunnersConfig.FalcoMaxHealth(); }
    else if Equals(role, EdgerunnersCastRole.Ozob) { targetHP = EdgerunnersConfig.OzobMaxHealth(); }

    let targetArmor: Float = EdgerunnersConfig.MortalCastArmor();
    if Equals(role, EdgerunnersCastRole.David) {
      targetArmor = EdgerunnersConfig.DavidCyberskeletonArmor();
    } else if Equals(role, EdgerunnersCastRole.Kiwi) {
      targetArmor = EdgerunnersConfig.KiwiArmor();
    } else if isHostileMaine {
      targetArmor = EdgerunnersConfig.MainePsychoArmor();
    } else if Equals(role, EdgerunnersCastRole.Panam) || Equals(role, EdgerunnersCastRole.Mitch) {
      targetArmor = EdgerunnersConfig.AldecaldoAllyArmor();
    }
    let targetExpRed: Float = Equals(role, EdgerunnersCastRole.David)
      ? EdgerunnersConfig.DavidExplosionResistance()
      : 0.0;
    let ss: ref<StatsSystem> = GameInstance.GetStatsSystem(gi);
    if IsDefined(ss) {
      ss.ForceModifier(statsID, RPGManager.CreateStatModifier(gamedataStatType.Health, gameStatModifierType.Additive, targetHP));
      ss.ForceModifier(statsID, RPGManager.CreateStatModifier(gamedataStatType.HasSubdermalArmor, gameStatModifierType.Additive, 0.0));
      ss.ForceModifier(statsID, RPGManager.CreateStatModifier(gamedataStatType.BonusHealth, gameStatModifierType.Additive, 0.0));
      ss.ForceModifier(statsID, RPGManager.CreateStatModifier(gamedataStatType.Armor, gameStatModifierType.Additive, targetArmor));
      ss.ForceModifier(statsID, RPGManager.CreateStatModifier(gamedataStatType.HitShapeArmor, gameStatModifierType.Additive, 0.0));
      ss.ForceModifier(statsID, RPGManager.CreateStatModifier(gamedataStatType.DamageReductionExplosion, gameStatModifierType.Additive, targetExpRed));
      ss.ForceModifier(statsID, RPGManager.CreateStatModifier(gamedataStatType.IsInvulnerable, gameStatModifierType.Additive, 0.0));
      ss.ForceModifier(statsID, RPGManager.CreateStatModifier(gamedataStatType.BurningImmunity, gameStatModifierType.Additive, 0.0));
      ss.ForceModifier(statsID, RPGManager.CreateStatModifier(gamedataStatType.SystemCollapseImmunity, gameStatModifierType.Additive, 0.0));
      if isHostileMaine {
        // Clear Placide's inherited non-lethal immunities so Pax/blunt/quickhack/non-lethal takedowns work reliably.
        ss.ForceModifier(statsID, RPGManager.CreateStatModifier(gamedataStatType.TranquilizerImmunity, gameStatModifierType.Additive, 0.0));
        ss.ForceModifier(statsID, RPGManager.CreateStatModifier(gamedataStatType.UnconsciousImmunity, gameStatModifierType.Additive, 0.0));
      }
    }

    let startPct: Float = (initialHpPct > 0.0 && initialHpPct <= 100.0) ? initialHpPct : 100.0;
    let sps: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(gi);
    if IsDefined(sps) {
      sps.RequestSettingStatPoolValue(statsID, gamedataStatPoolType.Health, startPct, null, true, true);
    }

    // Panam (romance interest), Rogue, and Weyland die cleanly without a bleed-out window; disable 0.1% defeat clamp.
    // Mitch retains bleed-out rescue; Hostile Cyberpsycho Maine explicitly keeps SetIsDefeatMechanicActive(true).
    if Equals(role, EdgerunnersCastRole.Panam)
      || Equals(role, EdgerunnersCastRole.Rogue)
      || Equals(role, EdgerunnersCastRole.Weyland) {
      npc.SetIsDefeatMechanicActive(false);
    } else if isHostileMaine {
      npc.SetIsDefeatMechanicActive(true);
    }

    this.DebugLog(s"Applied mortal stats to role \(EnumInt(role)): MaxHP=\(targetHP), Armor=\(targetArmor).");
  }

  public const func IsFriendlyFireTargetPuppet(npc: ref<NPCPuppet>) -> Bool {
    if !IsDefined(npc) {
      return false;
    }
    let gi: GameInstance = this.GetGameInstance();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    if IsDefined(castSys) && castSys.IsCastEntityHostile(npc.GetEntityID()) {
      return false;
    }
    let player: ref<GameObject> = GameInstance.GetPlayerSystem(gi).GetLocalPlayerMainGameObject();
    if IsDefined(player) && Equals(GameObject.GetAttitudeBetween(player, npc), EAIAttitude.AIA_Hostile) {
      return false;
    }
    if EdgerunnersRecords.IsAnyEdgerunnersRecord(npc.GetRecordID()) {
      return true;
    }
    if IsDefined(castSys) {
      return castSys.IsTrackedFriendlyCastPuppet(npc);
    }
    return false;
  }

  public const func IsSmasherPuppet(npc: ref<NPCPuppet>) -> Bool {
    if !IsDefined(npc) {
      return false;
    }
    if EdgerunnersRecords.IsSmasherRecord(npc.GetRecordID()) {
      return true;
    }
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(this.GetGameInstance());
    return IsDefined(castSys) && castSys.GetCastRoleByEntityID(npc.GetEntityID()) == EnumInt(EdgerunnersCastRole.Smasher);
  }

  public const func IsHostileMainePuppet(npc: ref<NPCPuppet>) -> Bool {
    if !IsDefined(npc) {
      return false;
    }
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(this.GetGameInstance());
    if !IsDefined(castSys) {
      return false;
    }
    let entID: EntityID = npc.GetEntityID();
    return castSys.GetCastRoleByEntityID(entID) == EnumInt(EdgerunnersCastRole.Maine)
      && castSys.IsCastEntityHostile(entID);
  }

  public const func IsLucyPuppet(npc: ref<NPCPuppet>) -> Bool {
    if !IsDefined(npc) {
      return false;
    }
    if npc.GetRecordID() == EdgerunnersRecords.Lucy() {
      return true;
    }
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(this.GetGameInstance());
    if IsDefined(castSys) {
      return castSys.GetCastRoleByEntityID(npc.GetEntityID()) == EnumInt(EdgerunnersCastRole.Lucy);
    }
    return false;
  }

  public func RecordPlayerHitSmasher() -> Void {
    this.m_lastPlayerHitSmasherTime = EngineTime.ToFloat(GameInstance.GetSimTime(this.GetGameInstance()));
  }

  public const func GetLastPlayerHitSmasherTime() -> Float {
    return this.m_lastPlayerHitSmasherTime;
  }

  public static func TryRecordSmasherEngagement(npc: ref<NPCPuppet>) -> Void {
    if !IsDefined(npc) {
      return;
    }
    let gi: GameInstance = npc.GetGame();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let isCorpoPlazaSmasher: Bool = IsDefined(castSys)
      && castSys.GetCastRoleByEntityID(npc.GetEntityID()) == EnumInt(EdgerunnersCastRole.Smasher);
    if !isCorpoPlazaSmasher {
      return;
    }
    let mortSys: ref<EdgerunnersMortalitySystem> = EdgerunnersMortalitySystem.GetInstance(gi);
    if !IsDefined(mortSys) {
      return;
    }
    mortSys.RecordPlayerHitSmasher();
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if IsDefined(stateSys) {
      stateSys.RecordSmasherAttempted();
    }
  }

  // V-first Smasher threat rebalance: V is Smasher's primary target (5.5 baseline, 8.0 when V hits
  // within 3.0s or closes <= 8.0m), David gets periodic pressure (4.5 / 3.0), Aldecaldos pull 3.5
  // during SaveRogueFirst heroic charge (2.0 otherwise), and Rogue stays low (1.2-1.5) to prevent 1-taps.
  public static func RebalanceSmasherThreats(puppet: ref<NPCPuppet>) -> Void {
    if !IsDefined(puppet) {
      return;
    }
    let gi: GameInstance = puppet.GetGame();
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    if !IsDefined(castSys) {
      return;
    }
    if castSys.GetCastRoleByEntityID(puppet.GetEntityID()) != EnumInt(EdgerunnersCastRole.Smasher) {
      return;
    }

    let ttc: ref<TargetTrackerComponent> = puppet.GetTargetTrackerComponent();
    if !IsDefined(ttc) {
      return;
    }
    let allThreats: array<TrackedLocation> = ttc.GetHostileThreats(false);
    if ArraySize(allThreats) == 0 {
      return;
    }

    let mortSys: ref<EdgerunnersMortalitySystem> = EdgerunnersMortalitySystem.GetInstance(gi);
    let simTime: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    let bucket: Int32 = Cast<Int32>(simTime / 6.0);
    if bucket < 0 {
      bucket = 0;
    }

    let smasherPos: Vector4 = puppet.GetWorldPosition();
    let lastPlayerHit: Float = IsDefined(mortSys) ? mortSys.GetLastPlayerHitSmasherTime() : -999.0;
    let davidClamp: Bool = IsDefined(mortSys) && mortSys.IsDavidClampActive();

    let playerObj: ref<GameObject> = GameInstance.GetPlayerSystem(gi).GetLocalPlayerMainGameObject();
    let distToV: Float = IsDefined(playerObj) ? Vector4.Distance(smasherPos, playerObj.GetWorldPosition()) : 999.0;
    let vPulledBack: Bool = distToV > 14.0;
    let davidFocusWindow: Bool = (bucket % 2) == 0;

    let j: Int32 = 0;
    while j < ArraySize(allThreats) {
      let threatObj: ref<GameObject> = allThreats[j].entity as GameObject;
      if IsDefined(threatObj) {
        if threatObj.IsPlayerControlled() {
          let playerAggroPull: Bool = (simTime - lastPlayerHit) <= 3.0 || distToV <= 8.0;
          ttc.SetThreatBaseMul(threatObj, playerAggroPull ? 8.0 : 5.5);
        } else {
          let threatNpc2: ref<NPCPuppet> = threatObj as NPCPuppet;
          if IsDefined(threatNpc2) && !threatNpc2.IsDead() && castSys.IsTrackedFriendlyCastPuppet(threatNpc2) {
            let role: Int32 = castSys.GetCastRoleByEntityID(threatNpc2.GetEntityID());
            if role == EnumInt(EdgerunnersCastRole.David) {
              ttc.SetThreatBaseMul(threatObj, (davidFocusWindow || vPulledBack) ? 4.5 : 3.0);
            } else if role == EnumInt(EdgerunnersCastRole.Panam) || role == EnumInt(EdgerunnersCastRole.Mitch) {
              ttc.SetThreatBaseMul(threatObj, davidClamp ? 3.5 : 2.0);
            } else if role == EnumInt(EdgerunnersCastRole.Rogue) {
              ttc.SetThreatBaseMul(threatObj, vPulledBack ? 1.5 : 1.2);
            } else {
              ttc.SetThreatBaseMul(threatObj, 2.0);
            }
          }
        }
      }
      j += 1;
    }
  }

  // Overrides RegularThreatCalculation's 1.0 vs 0.01 (100x) player bias on tracked Badlands
  // Wave 1 Arasaka and Wave 2 MaxTac enemies: keeps initial engagement V-biased (first 10s
  // after Badlands launch or while V is > 18m away), then pressures Mitch & Panam moderately
  // while letting V pull aggro by dealing damage within 3.0s or closing within 15.0m.
  public static func RebalanceWaveEnemyThreats(puppet: ref<NPCPuppet>) -> Void {
    if !IsDefined(puppet) {
      return;
    }
    let gi: GameInstance = puppet.GetGame();
    if !EdgerunnersEncounterSystem.IsTrackedWaveEnemyEntity(gi, puppet.GetEntityID()) {
      return;
    }
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let ttc: ref<TargetTrackerComponent> = puppet.GetTargetTrackerComponent();
    if !IsDefined(castSys) || !IsDefined(ttc) {
      return;
    }

    let allThreats: array<TrackedLocation> = ttc.GetHostileThreats(false);
    let allyIndices: array<Int32>;
    let i: Int32 = 0;
    while i < ArraySize(allThreats) {
      let threatNpc: ref<NPCPuppet> = allThreats[i].entity as NPCPuppet;
      if IsDefined(threatNpc) && !threatNpc.IsDead() && !ScriptedPuppet.IsDefeated(threatNpc)
        && castSys.IsTrackedFriendlyCastPuppet(threatNpc) {
        ArrayPush(allyIndices, i);
      }
      i += 1;
    }

    let allyCount: Int32 = ArraySize(allyIndices);
    if allyCount == 0 {
      return;
    }

    let h: Uint32 = EntityID.GetHash(puppet.GetEntityID());
    let allyFocused: Bool = (h % 2u) == 0u;
    let focusAllySlot: Int32 = Cast<Int32>((h / 2u) % Cast<Uint32>(allyCount));
    let focusThreatIdx: Int32 = allyIndices[focusAllySlot];

    let enemyPos: Vector4 = puppet.GetWorldPosition();
    let simTime: Float = EngineTime.ToFloat(GameInstance.GetSimTime(gi));
    let gasStationAmbush: Bool = EdgerunnersEncounterSystem.IsGasStationAmbushActive(gi);
    let playerObj: ref<GameObject> = GameInstance.GetPlayerSystem(gi).GetLocalPlayerMainGameObject();
    let distToV: Float = IsDefined(playerObj) ? Vector4.Distance(enemyPos, playerObj.GetWorldPosition()) : 999.0;
    let initialVFocus: Bool = !gasStationAmbush
      && (EdgerunnersEncounterSystem.IsBadlandsInitialAggroWindow(gi) || distToV > 18.0);

    let j: Int32 = 0;
    while j < ArraySize(allThreats) {
      let threatObj: ref<GameObject> = allThreats[j].entity as GameObject;
      if IsDefined(threatObj) {
        if threatObj.IsPlayerControlled() {
          if gasStationAmbush {
            ttc.SetThreatBaseMul(threatObj, distToV <= 25.0 ? 8.0 : 4.0);
          } else if initialVFocus {
            ttc.SetThreatBaseMul(threatObj, 6.0);
          } else if allyFocused {
            let isMelee: Bool = false;
            let lastHitTime: Float = puppet.GetLastDamageTimeFrom(threatObj, isMelee);
            let recentlyDamagedByV: Bool = lastHitTime >= 0.0 && (simTime - lastHitTime) <= 3.0;
            let playerAggroPull: Bool = recentlyDamagedByV || distToV <= 15.0;
            ttc.SetThreatBaseMul(threatObj, playerAggroPull ? 6.0 : 3.5);
          } else {
            ttc.SetThreatBaseMul(threatObj, 4.0);
          }
        } else {
          let threatNpc2: ref<NPCPuppet> = threatObj as NPCPuppet;
          if IsDefined(threatNpc2) && !threatNpc2.IsDead() && !ScriptedPuppet.IsDefeated(threatNpc2)
            && castSys.IsTrackedFriendlyCastPuppet(threatNpc2) {
            if gasStationAmbush && castSys.GetCastRoleByEntityID(threatNpc2.GetEntityID()) == EnumInt(EdgerunnersCastRole.Kiwi) {
              ttc.SetThreatBaseMul(threatObj, 0.8);
            } else if initialVFocus {
              ttc.SetThreatBaseMul(threatObj, 1.0);
            } else if allyFocused {
              ttc.SetThreatBaseMul(threatObj, j == focusThreatIdx ? 2.0 : 1.2);
            } else {
              ttc.SetThreatBaseMul(threatObj, 1.2);
            }
          }
        }
      }
      j += 1;
    }
  }

  public static func IsMortalRomancesDisabledStatic(gi: GameInstance) -> Bool {
    if !GameInstance.IsValid(gi) {
      return false;
    }
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    return IsDefined(qs) && qs.GetFact(EdgerunnersFacts.CfgMortalRomancesOff()) != 0;
  }

  public static func IsMortalVendorsDisabledStatic(gi: GameInstance) -> Bool {
    if !GameInstance.IsValid(gi) {
      return false;
    }
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    return IsDefined(qs) && qs.GetFact(EdgerunnersFacts.CfgMortalVendorsOff()) != 0;
  }

  public static func IsNonFistFightOzobRecord(recID: TweakDBID) -> Bool {
    return EdgerunnersRecords.IsAnyOzobRecord(recID) && recID != t"Character.mq025_ozob_fist_fight";
  }

  public static func IsVendorRecord(npc: ref<NPCPuppet>) -> Bool {
    if !IsDefined(npc) {
      return false;
    }
    if npc.IsVendor() {
      return true;
    }
    let recID: TweakDBID = npc.GetRecordID();
    return recID == t"Character.Victor_Vector"
      || recID == t"Character.Misty"
      || recID == t"Character.q307_misty";
  }

  public static func IsMortalVendorNpc(npc: ref<NPCPuppet>) -> Bool {
    if !IsDefined(npc) {
      return false;
    }
    if EdgerunnersMortalitySystem.IsMortalVendorsDisabledStatic(npc.GetGame()) {
      return false;
    }
    return EdgerunnersMortalitySystem.IsVendorRecord(npc);
  }

  public static func IsShopSafeZoneVendorNpc(npc: ref<NPCPuppet>) -> Bool {
    if !IsDefined(npc) {
      return false;
    }
    if !npc.IsCrowd() && npc.IsVendor() {
      return true;
    }
    let recID: TweakDBID = npc.GetRecordID();
    return recID == t"Character.Victor_Vector"
      || recID == t"Character.Misty"
      || recID == t"Character.q307_misty";
  }

  public static func IsMortalRomanceNpc(npc: ref<NPCPuppet>) -> Bool {
    if !IsDefined(npc) {
      return false;
    }
    return EdgerunnersRecords.IsMortalRomanceRecord(npc.GetRecordID());
  }

  public static func IsRomanceNpcProtected(npc: ref<NPCPuppet>) -> Bool {
    if !IsDefined(npc) {
      return true;
    }
    let gi: GameInstance = npc.GetGame();
    if EdgerunnersMortalitySystem.IsMortalRomancesDisabledStatic(gi) {
      return true;
    }
    let ps: ref<PlayerSystem> = GameInstance.GetPlayerSystem(gi);
    let player: ref<GameObject> = IsDefined(ps) ? ps.GetLocalPlayerMainGameObject() : null;
    let playerPuppet: ref<PlayerPuppet> = player as PlayerPuppet;
    if IsDefined(playerPuppet) {
      if PlayerPuppet.GetSceneTier(playerPuppet) > EnumInt(GameplayTier.Tier2_StagedGameplay) {
        return true;
      }
      if StatusEffectSystem.ObjectHasStatusEffect(player, t"BaseStatusEffect.Braindance")
        || StatusEffectSystem.ObjectHasStatusEffect(player, t"BaseStatusEffect.CyberspacePresence")
        || StatusEffectSystem.ObjectHasStatusEffectWithTag(player, n"VehicleScene") {
        return true;
      }
    }
    if VehicleComponent.IsMountedToVehicle(gi, npc) {
      return true;
    }
    return false;
  }

  public func ApplyRomanceHealthMultiplierIfNeeded(npc: ref<NPCPuppet>, romance: EdgerunnersRomanceId) -> Void {
    if !IsDefined(npc) {
      return;
    }
    let entID: EntityID = npc.GetEntityID();
    let i: Int32 = 0;
    while i < ArraySize(this.m_scaledRomanceEntities) {
      if Equals(this.m_scaledRomanceEntities[i], entID) {
        return;
      }
      i += 1;
    }
    ArrayPush(this.m_scaledRomanceEntities, entID);

    let mult: Float = EdgerunnersConfig.RomanceKerryHealthMultiplier();
    if Equals(romance, EdgerunnersRomanceId.Panam) {
      mult = EdgerunnersConfig.RomancePanamHealthMultiplier();
    } else if Equals(romance, EdgerunnersRomanceId.River) {
      mult = EdgerunnersConfig.RomanceRiverHealthMultiplier();
    } else if Equals(romance, EdgerunnersRomanceId.Judy) {
      mult = EdgerunnersConfig.RomanceJudyHealthMultiplier();
    }

    let ss: ref<StatsSystem> = GameInstance.GetStatsSystem(this.GetGameInstance());
    if IsDefined(ss) {
      let statsID: StatsObjectID = Cast<StatsObjectID>(entID);
      ss.AddModifier(statsID, RPGManager.CreateStatModifier(gamedataStatType.Health, gameStatModifierType.Multiplier, mult));
    }
  }

  private func RemoveScaledRomanceEntity(entID: EntityID) -> Void {
    let i: Int32 = ArraySize(this.m_scaledRomanceEntities) - 1;
    while i >= 0 {
      if Equals(this.m_scaledRomanceEntities[i], entID) {
        ArrayErase(this.m_scaledRomanceEntities, i);
      }
      i -= 1;
    }
  }

  public func DeferDeadRomanceSuppression(npc: ref<NPCPuppet>) -> Void {
    if !IsDefined(npc) {
      return;
    }
    let entID: EntityID = npc.GetEntityID();
    let found: Bool = false;
    let i: Int32 = 0;
    while i < ArraySize(this.m_deferredDeadRomanceIDs) {
      if Equals(this.m_deferredDeadRomanceIDs[i], entID) {
        this.m_deferredDeadRomancePuppets[i] = npc;
        found = true;
        break;
      }
      i += 1;
    }
    if !found {
      ArrayPush(this.m_deferredDeadRomanceIDs, entID);
      ArrayPush(this.m_deferredDeadRomancePuppets, npc);
    }
    if this.m_romanceSuppressDelayID == GetInvalidDelayID() {
      this.ScheduleNextRomanceSuppressTick();
    }
  }

  public func OnDeferredDeadRomanceTick() -> Void {
    this.m_romanceSuppressDelayID = GetInvalidDelayID();
    let gi: GameInstance = this.GetGameInstance();
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);

    let i: Int32 = ArraySize(this.m_deferredDeadRomancePuppets) - 1;
    while i >= 0 {
      let npc: ref<NPCPuppet> = this.m_deferredDeadRomancePuppets[i];
      let romance: EdgerunnersRomanceId;
      if !IsDefined(npc) || !npc.IsAttached() || !EdgerunnersRecords.ResolveMortalRomanceId(npc.GetRecordID(), romance) {
        ArrayErase(this.m_deferredDeadRomancePuppets, i);
        ArrayErase(this.m_deferredDeadRomanceIDs, i);
      } else if !EdgerunnersStateSystem.IsRomanceDeadStatic(gi, romance) {
        ArrayErase(this.m_deferredDeadRomancePuppets, i);
        ArrayErase(this.m_deferredDeadRomanceIDs, i);
      } else if !EdgerunnersMortalitySystem.IsRomanceNpcProtected(npc) {
        if IsDefined(stateSys) {
          stateSys.SyncDeadRomanceStayDeadState();
          stateSys.FailActiveQuestsForRomance(romance);
        }
        npc.ApplyEdgerunnersDeadRomanceSuppression();
        ArrayErase(this.m_deferredDeadRomancePuppets, i);
        ArrayErase(this.m_deferredDeadRomanceIDs, i);
      }
      i -= 1;
    }

    if ArraySize(this.m_deferredDeadRomancePuppets) > 0 {
      this.ScheduleNextRomanceSuppressTick();
    }
  }

  private func ScheduleNextRomanceSuppressTick() -> Void {
    this.CancelRomanceSuppressTimer();
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
    if !IsDefined(ds) {
      return;
    }
    this.m_romanceSuppressDelayID = ds.DelayCallback(
      EdgerunnersMortalityDelayCallback.Create(this, 3),
      0.5,
      false
    );
  }

  private func CancelRomanceSuppressTimer() -> Void {
    if this.m_romanceSuppressDelayID != GetInvalidDelayID() {
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
      if IsDefined(ds) {
        ds.CancelCallback(this.m_romanceSuppressDelayID);
      }
      this.m_romanceSuppressDelayID = GetInvalidDelayID();
    }
  }

  public func HasLiveTrackedRomanceNear(anchor: Vector4, maxDist2D: Float, maxHalfZ: Float) -> Bool {
    let i: Int32 = ArraySize(this.m_trackedRomancePuppets) - 1;
    while i >= 0 {
      let npc: ref<NPCPuppet> = this.m_trackedRomancePuppets[i];
      if !IsDefined(npc) || !npc.IsAttached() {
        ArrayErase(this.m_trackedRomancePuppets, i);
      } else if EdgerunnersMortalitySystem.IsMortalRomanceNpc(npc)
        && !npc.IsDead()
        && !ScriptedPuppet.IsDefeated(npc) {
        let pos: Vector4 = npc.GetWorldPosition();
        if Vector4.Distance2D(pos, anchor) <= maxDist2D && AbsF(pos.Z - anchor.Z) <= maxHalfZ {
          return true;
        }
      }
      i -= 1;
    }
    return false;
  }

  private func TrackRomancePuppet(npc: ref<NPCPuppet>) -> Void {
    if !IsDefined(npc) {
      return;
    }
    let entID: EntityID = npc.GetEntityID();
    let i: Int32 = ArraySize(this.m_trackedRomancePuppets) - 1;
    let found: Bool = false;
    while i >= 0 {
      let existing: ref<NPCPuppet> = this.m_trackedRomancePuppets[i];
      if !IsDefined(existing) || !existing.IsAttached() {
        ArrayErase(this.m_trackedRomancePuppets, i);
      } else if Equals(existing.GetEntityID(), entID) {
        found = true;
      }
      i -= 1;
    }
    if !found {
      ArrayPush(this.m_trackedRomancePuppets, npc);
    }
  }

  private func TrackVendorPuppet(npc: ref<NPCPuppet>) -> Void {
    if !IsDefined(npc) || npc.IsCrowd() {
      return;
    }
    let entID: EntityID = npc.GetEntityID();
    let i: Int32 = ArraySize(this.m_trackedVendorPuppets) - 1;
    let found: Bool = false;
    while i >= 0 {
      let existing: ref<NPCPuppet> = this.m_trackedVendorPuppets[i];
      if !IsDefined(existing) || !existing.IsAttached() {
        ArrayErase(this.m_trackedVendorPuppets, i);
      } else if Equals(existing.GetEntityID(), entID) {
        found = true;
      }
      i -= 1;
    }
    if !found {
      ArrayPush(this.m_trackedVendorPuppets, npc);
    }
  }

  // Recursion-free, fist-fight-safe vanilla-style protection (Immortal + defeat mechanic).
  // Never touches dead corpses or Character.mq025_ozob_fist_fight.
  public func EnsureProtectedPuppet(npc: ref<NPCPuppet>) -> Void {
    if !IsDefined(npc) || !npc.IsAttached() || npc.IsDead() || ScriptedPuppet.IsDefeated(npc) {
      return;
    }
    if npc.GetRecordID() == t"Character.mq025_ozob_fist_fight" {
      return;
    }
    if this.m_isStrippingGodMode {
      return;
    }
    this.m_isStrippingGodMode = true;
    let gi: GameInstance = this.GetGameInstance();
    let entID: EntityID = npc.GetEntityID();
    let statsID: StatsObjectID = Cast<StatsObjectID>(entID);
    let gms: ref<GodModeSystem> = GameInstance.GetGodModeSystem(gi);
    if IsDefined(gms) && !gms.HasGodMode(entID, gameGodModeType.Immortal) {
      gms.AddGodMode(entID, gameGodModeType.Immortal, n"Edgerunners2076_CfgProtect");
    }
    let ss: ref<StatsSystem> = GameInstance.GetStatsSystem(gi);
    if IsDefined(ss) {
      ss.RemoveAllModifiers(statsID, gamedataStatType.IsInvulnerable, true);
    }
    npc.SetIsDefeatMechanicActive(true);
    this.m_isStrippingGodMode = false;
  }

  private func RemoveCfgProtectionAndStrip(npc: ref<NPCPuppet>) -> Void {
    if !IsDefined(npc) || !npc.IsAttached() || npc.IsDead() || ScriptedPuppet.IsDefeated(npc) {
      return;
    }
    if this.m_isStrippingGodMode {
      return;
    }
    this.m_isStrippingGodMode = true;
    let gi: GameInstance = this.GetGameInstance();
    let gms: ref<GodModeSystem> = GameInstance.GetGodModeSystem(gi);
    if IsDefined(gms) {
      gms.RemoveGodMode(npc.GetEntityID(), gameGodModeType.Immortal, n"Edgerunners2076_CfgProtect");
    }
    this.m_isStrippingGodMode = false;
    EdgerunnersMortalitySystem.TryStripGodModeForPuppet(npc);
  }

  // Called in NPCPuppet.OnGameAttached BEFORE wrappedMethod() so vanilla OnGameAttached runs full
  // AI/loadout/vendor setup when a killed Ozob or named/shop vendor streams back in with mortality OFF.
  public static func TryPreAttachReviveIfMortalityDisabled(npc: ref<NPCPuppet>) -> Void {
    if !IsDefined(npc) {
      return;
    }
    let ps: ref<ScriptedPuppetPS> = npc.GetPuppetPS();
    if !IsDefined(ps) || (!ps.GetIsDead() && !ps.GetWasIncapacitated() && !ps.GetIsIncapacitated()) {
      return;
    }
    let gi: GameInstance = npc.GetGame();
    let recID: TweakDBID = npc.GetRecordID();
    let reviveOzob: Bool = EdgerunnersMortalitySystem.IsNonFistFightOzobRecord(recID)
      && EdgerunnersMortalitySystem.IsMortalRomancesDisabledStatic(gi);
    let reviveVendor: Bool = EdgerunnersMortalitySystem.IsShopSafeZoneVendorNpc(npc)
      && EdgerunnersMortalitySystem.IsMortalVendorsDisabledStatic(gi);
    if !reviveOzob && !reviveVendor {
      return;
    }
    ps.SetIsDead(false);
    ps.SetWasIncapacitated(false);
    ps.SetIsIncapacitated(false);
    let mortSys: ref<EdgerunnersMortalitySystem> = EdgerunnersMortalitySystem.GetInstance(gi);
    if IsDefined(mortSys) {
      let req: ref<EdgerunnersPreAttachReviveRequest> = new EdgerunnersPreAttachReviveRequest();
      req.puppet = npc;
      mortSys.QueueRequest(req);
    }
  }

  public func ApplyMortalRomancesToggle(gi: GameInstance, disabled: Bool) -> Void {
    if disabled {
      this.CancelRomanceSuppressTimer();
      ArrayClear(this.m_deferredDeadRomancePuppets);
      ArrayClear(this.m_deferredDeadRomanceIDs);
      let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
      if IsDefined(stateSys) {
        stateSys.ResurrectDeadRomancesAndKeyNpcs();
      }
    }
    let i: Int32 = ArraySize(this.m_trackedRomancePuppets) - 1;
    while i >= 0 {
      let npc: ref<NPCPuppet> = this.m_trackedRomancePuppets[i];
      if !IsDefined(npc) || !npc.IsAttached() {
        ArrayErase(this.m_trackedRomancePuppets, i);
      } else if !npc.IsDead() && !ScriptedPuppet.IsDefeated(npc) {
        if disabled {
          this.EnsureProtectedPuppet(npc);
        } else {
          this.RemoveCfgProtectionAndStrip(npc);
        }
      }
      i -= 1;
    }
  }

  public func ApplyMortalVendorsToggle(gi: GameInstance, disabled: Bool) -> Void {
    let i: Int32 = ArraySize(this.m_trackedVendorPuppets) - 1;
    while i >= 0 {
      let npc: ref<NPCPuppet> = this.m_trackedVendorPuppets[i];
      if !IsDefined(npc) || !npc.IsAttached() {
        ArrayErase(this.m_trackedVendorPuppets, i);
      } else if !npc.IsDead() && !ScriptedPuppet.IsDefeated(npc) {
        if disabled {
          this.EnsureProtectedPuppet(npc);
        } else {
          this.RemoveCfgProtectionAndStrip(npc);
        }
      }
      i -= 1;
    }
  }

  // Pure read-only fast filter safe to run on redDispatcher worker threads
  // (ZERO writes and ZERO ScriptableSystem array reads).
  public static func ShouldQueueStripGodModeForPuppet(npc: ref<NPCPuppet>) -> Bool {
    if !IsDefined(npc) || npc.IsPlayer() {
      return false;
    }
    if npc.IsCrowd() && !npc.IsVendor() {
      return false;
    }
    let recID: TweakDBID = npc.GetRecordID();
    if EdgerunnersRecords.IsMortalRomanceRecord(recID)
      || EdgerunnersRecords.IsAnyOzobRecord(recID)
      || EdgerunnersRecords.IsAnyEdgerunnersRecord(recID)
      || EdgerunnersMortalitySystem.IsVendorRecord(npc) {
      return true;
    }
    return recID == t"Character.Panam"
      || recID == t"Character.Mitch"
      || recID == t"Character.Rogue"
      || recID == t"Character.Weyland"
      || recID == t"Character.mq025_cesar"
      || recID == t"Character.songbird"
      || recID == t"Character.Placide"
      || recID == t"Character.q112_arasaka_netrunner";
  }

  public static func QueuePuppetStripGodModeRequest(npc: ref<NPCPuppet>) -> Void {
    if !EdgerunnersMortalitySystem.ShouldQueueStripGodModeForPuppet(npc) {
      return;
    }
    let mortSys: ref<EdgerunnersMortalitySystem> = EdgerunnersMortalitySystem.GetInstance(npc.GetGame());
    if !IsDefined(mortSys) {
      return;
    }
    let req: ref<EdgerunnersPuppetStripGodModeRequest> = new EdgerunnersPuppetStripGodModeRequest();
    req.puppet = npc;
    mortSys.QueueRequest(req);
  }

  public static func QueueJohnnyHologramSuppressRequest(npc: ref<NPCPuppet>) -> Void {
    if !IsDefined(npc) || npc.IsPlayer() || npc.IsCrowd() {
      return;
    }
    if !EdgerunnersRecords.IsJohnnyHologramRecord(npc.GetRecordID()) {
      return;
    }
    let gi: GameInstance = npc.GetGame();
    if !EdgerunnersStateSystem.IsPostMikoshiJohnnySuppressed(gi) {
      return;
    }
    let mortSys: ref<EdgerunnersMortalitySystem> = EdgerunnersMortalitySystem.GetInstance(gi);
    if !IsDefined(mortSys) {
      return;
    }
    let req: ref<EdgerunnersJohnnySuppressRequest> = new EdgerunnersJohnnySuppressRequest();
    req.puppet = npc;
    mortSys.QueueRequest(req);
  }

  private func OnEdgerunnersPuppetStripGodModeRequest(request: ref<EdgerunnersPuppetStripGodModeRequest>) -> Void {
    let npc: ref<NPCPuppet> = IsDefined(request) ? request.puppet : null;
    if IsDefined(npc) && npc.IsAttached() {
      EdgerunnersMortalitySystem.TryStripGodModeForPuppet(npc);
    }
  }

  private func OnEdgerunnersJohnnySuppressRequest(request: ref<EdgerunnersJohnnySuppressRequest>) -> Void {
    let npc: ref<NPCPuppet> = IsDefined(request) ? request.puppet : null;
    if IsDefined(npc) && npc.IsAttached() {
      EdgerunnersMortalitySystem.TrySuppressPostMikoshiJohnnyHologram(npc);
    }
  }

  private func OnEdgerunnersPreAttachReviveRequest(request: ref<EdgerunnersPreAttachReviveRequest>) -> Void {
    let npc: ref<NPCPuppet> = IsDefined(request) ? request.puppet : null;
    if !IsDefined(npc) || !npc.IsAttached() {
      return;
    }
    let gi: GameInstance = npc.GetGame();
    let entID: EntityID = npc.GetEntityID();
    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
    if IsDefined(ses) {
      ses.RemoveStatusEffect(entID, t"BaseStatusEffect.Dead");
      ses.RemoveStatusEffect(entID, t"BaseStatusEffect.Defeated");
      ses.RemoveStatusEffect(entID, t"BaseStatusEffect.Unconscious");
      ses.RemoveStatusEffect(entID, t"BaseStatusEffect.DefeatedWithRecover");
    }
    let sps: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(gi);
    if IsDefined(sps) {
      sps.RequestSettingStatPoolValue(Cast<StatsObjectID>(entID), gamedataStatPoolType.Health, 100.0, null, true);
    }
  }

  public static func TryStripGodModeForPuppet(npc: ref<NPCPuppet>) -> Void {
    if !IsDefined(npc) {
      return;
    }
    let gi: GameInstance = npc.GetGame();
    let mortSys: ref<EdgerunnersMortalitySystem> = EdgerunnersMortalitySystem.GetInstance(gi);
    if !IsDefined(mortSys) {
      return;
    }
    let recID: TweakDBID = npc.GetRecordID();
    let romancesOff: Bool = EdgerunnersMortalitySystem.IsMortalRomancesDisabledStatic(gi);
    let romance: EdgerunnersRomanceId;
    if EdgerunnersRecords.ResolveMortalRomanceId(recID, romance) {
      mortSys.TrackRomancePuppet(npc);
      if romancesOff {
        mortSys.EnsureProtectedPuppet(npc);
        return;
      }
      if EdgerunnersStateSystem.IsRomanceDeadStatic(gi, romance) {
        if !EdgerunnersMortalitySystem.IsRomanceNpcProtected(npc) {
          let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
          if IsDefined(stateSys) {
            stateSys.SyncDeadRomanceStayDeadState();
            stateSys.FailActiveQuestsForRomance(romance);
          }
          npc.ApplyEdgerunnersDeadRomanceSuppression();
        } else {
          mortSys.DeferDeadRomanceSuppression(npc);
        }
        return;
      }
      if !EdgerunnersMortalitySystem.IsRomanceNpcProtected(npc) {
        if mortSys.m_isStrippingGodMode {
          return;
        }
        mortSys.m_isStrippingGodMode = true;
        mortSys.StripGodMode(npc);
        npc.SetIsDefeatMechanicActive(false);
        mortSys.ApplyRomanceHealthMultiplierIfNeeded(npc, romance);
        mortSys.m_isStrippingGodMode = false;
      }
      return;
    }
    if EdgerunnersRecords.IsAnyOzobRecord(recID) {
      let isFistFightOzob: Bool = recID == t"Character.mq025_ozob_fist_fight";
      if !isFistFightOzob {
        mortSys.TrackRomancePuppet(npc);
      }
      if romancesOff {
        if !isFistFightOzob {
          mortSys.EnsureProtectedPuppet(npc);
        }
        return;
      }
      if EdgerunnersStateSystem.IsOzobDeadStatic(gi) {
        let stateSysOz: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
        if IsDefined(stateSysOz) {
          stateSysOz.SyncOzobStayDeadState();
        }
        npc.ApplyEdgerunnersDeadRomanceSuppression();
        return;
      }
      if mortSys.m_isStrippingGodMode {
        return;
      }
      mortSys.m_isStrippingGodMode = true;
      mortSys.StripGodMode(npc);
      StatusEffectHelper.RemoveStatusEffect(npc, t"BaseStatusEffect.Invulnerable");
      StatusEffectHelper.RemoveStatusEffect(npc, t"BaseStatusEffect.InvulnerableAfterDefeated");
      npc.SetIsDefeatMechanicActive(false);
      mortSys.m_isStrippingGodMode = false;
      return;
    }
    if EdgerunnersMortalitySystem.IsVendorRecord(npc) {
      mortSys.TrackVendorPuppet(npc);
      if EdgerunnersMortalitySystem.IsMortalVendorsDisabledStatic(gi) {
        mortSys.EnsureProtectedPuppet(npc);
        return;
      }
      if mortSys.m_isStrippingGodMode {
        return;
      }
      mortSys.m_isStrippingGodMode = true;
      mortSys.StripGodMode(npc);
      npc.SetIsDefeatMechanicActive(false);
      mortSys.m_isStrippingGodMode = false;
      return;
    }
    let allyIdx: Int32 = mortSys.GetMortalAllyIndexForPuppet(npc);
    if allyIdx == EnumInt(EdgerunnersAllyId.Panam) || allyIdx == EnumInt(EdgerunnersAllyId.Mitch) {
      mortSys.TrackRomancePuppet(npc);
      if romancesOff {
        mortSys.EnsureProtectedPuppet(npc);
        return;
      }
    }
    if mortSys.IsFriendlyFireTargetPuppet(npc) {
      mortSys.StripGodMode(npc);
    }
  }

  // Soft-lock-safe post-Mikoshi Johnny hologram suppression (never kills or despawns quest puppets).
  public static func TrySuppressPostMikoshiJohnnyHologram(npc: ref<NPCPuppet>) -> Void {
    if !IsDefined(npc) || npc.IsPlayer() {
      return;
    }
    if !EdgerunnersRecords.IsJohnnyHologramRecord(npc.GetRecordID()) {
      return;
    }
    let gi: GameInstance = npc.GetGame();
    if !EdgerunnersStateSystem.IsPostMikoshiJohnnySuppressed(gi) {
      return;
    }
    let mortSys: ref<EdgerunnersMortalitySystem> = EdgerunnersMortalitySystem.GetInstance(gi);
    if IsDefined(mortSys) {
      mortSys.TrackAndSuppressJohnnyHologram(npc);
    }
  }

  public static func SweepWeaponBlockingRestrictions(gi: GameInstance, player: ref<GameObject>, sourceLabel: String) -> Int32 {
    if !GameInstance.IsValid(gi) || !IsDefined(player) {
      return 0;
    }
    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
    if !IsDefined(ses) {
      return 0;
    }
    let pid: EntityID = player.GetEntityID();
    let mounted: Bool = VehicleComponent.IsMountedToVehicle(gi, player);
    let applied: array<ref<StatusEffect>>;
    ses.GetAppliedEffects(pid, applied);
    let removed: Int32 = 0;
    let i: Int32 = 0;
    while i < ArraySize(applied) {
      let eff: ref<StatusEffect> = applied[i];
      if IsDefined(eff) && IsDefined(eff.GetRecord()) {
        let rec: ref<StatusEffect_Record> = eff.GetRecord();
        let recID: TweakDBID = rec.GetID();
        if recID != t"BaseStatusEffect.Braindance"
          && recID != t"BaseStatusEffect.CyberspacePresence"
          && !rec.GameplayTagsContains(n"Berserk")
          && !rec.GameplayTagsContains(n"VehicleScene") {
          let isBaseBlock: Bool = rec.GameplayTagsContains(n"NoCombat")
            || rec.GameplayTagsContains(n"NoWeapons")
            || rec.GameplayTagsContains(n"Fists")
            || rec.GameplayTagsContains(n"Melee");
          let isVehicleWeaponBlock: Bool = !mounted
            && (rec.GameplayTagsContains(n"OneHandedFirearms")
              || rec.GameplayTagsContains(n"DriverCombatFirearms")
              || rec.GameplayTagsContains(n"DriverCombatBikeWeapons"));
          if isBaseBlock || isVehicleWeaponBlock {
            ses.RemoveStatusEffect(pid, recID, 999u);
            removed += 1;
            FTLog(s"[Edgerunners2076:WeaponUnlock] Stripped \(TDBID.ToStringDEBUG(recID)) via \(sourceLabel).");
          }
        }
      }
      i += 1;
    }
    return removed;
  }

  public static func LogActivePlayerStatusEffects(gi: GameInstance, player: ref<GameObject>, context: String) -> Void {
    if !GameInstance.IsValid(gi) || !IsDefined(player) {
      return;
    }
    let playerPuppet: ref<PlayerPuppet> = player as PlayerPuppet;
    let sceneTier: Int32 = IsDefined(playerPuppet) ? PlayerPuppet.GetSceneTier(playerPuppet) : -1;
    let inBypass: Bool = EdgerunnersEncounterSystem.IsPlayerInSafeZoneBypassAreaCached(gi, player);
    let lockout: Bool = EdgerunnersEncounterSystem.IsModWeaponLockoutActive(gi);
    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(gi);
    let listStr: String = "";
    if IsDefined(ses) {
      let applied: array<ref<StatusEffect>>;
      ses.GetAppliedEffects(player.GetEntityID(), applied);
      let i: Int32 = 0;
      while i < ArraySize(applied) {
        let eff: ref<StatusEffect> = applied[i];
        if IsDefined(eff) && IsDefined(eff.GetRecord()) {
          let rec: ref<StatusEffect_Record> = eff.GetRecord();
          let tagStr: String = "";
          let tags: array<CName> = rec.GameplayTags();
          let ti: Int32 = 0;
          while ti < ArraySize(tags) {
            if NotEquals(tagStr, "") {
              tagStr += ",";
            }
            tagStr += NameToString(tags[ti]);
            ti += 1;
          }
          if NotEquals(listStr, "") {
            listStr += "; ";
          }
          listStr += s"\(TDBID.ToStringDEBUG(rec.GetID()))[\(tagStr)]";
        }
        i += 1;
      }
    }
    FTLog(s"[Edgerunners2076:WeaponUnlock] \(context): sceneTier=\(sceneTier) inBypass=\(inBypass) lockout=\(lockout) effects=[\(listStr)]");
  }

  public static func SweepTrackedJohnnyHolograms(gi: GameInstance) -> Void {
    if !GameInstance.IsValid(gi) || !EdgerunnersStateSystem.IsPostMikoshiJohnnySuppressed(gi) {
      return;
    }
    let mortSys: ref<EdgerunnersMortalitySystem> = EdgerunnersMortalitySystem.GetInstance(gi);
    if !IsDefined(mortSys) {
      return;
    }
    let i: Int32 = ArraySize(mortSys.m_suppressedJohnnyPuppets) - 1;
    while i >= 0 {
      let npc: ref<NPCPuppet> = mortSys.m_suppressedJohnnyPuppets[i];
      if !IsDefined(npc) || !npc.IsAttached() {
        ArrayErase(mortSys.m_suppressedJohnnyPuppets, i);
        ArrayErase(mortSys.m_suppressedJohnnyIDs, i);
      } else {
        npc.ApplyEdgerunnersJohnnyHologramSuppression(true);
      }
      i -= 1;
    }
    if ArraySize(mortSys.m_suppressedJohnnyPuppets) > 0 && mortSys.m_johnnySuppressDelayID == GetInvalidDelayID() {
      mortSys.ScheduleNextJohnnySuppressTick();
    }
  }

  public func TrackAndSuppressJohnnyHologram(npc: ref<NPCPuppet>) -> Void {
    if !IsDefined(npc) {
      return;
    }
    npc.ApplyEdgerunnersJohnnyHologramSuppression(true);

    let entID: EntityID = npc.GetEntityID();
    let found: Bool = false;
    let i: Int32 = 0;
    while i < ArraySize(this.m_suppressedJohnnyIDs) {
      if Equals(this.m_suppressedJohnnyIDs[i], entID) {
        this.m_suppressedJohnnyPuppets[i] = npc;
        found = true;
        break;
      }
      i += 1;
    }
    if !found {
      ArrayPush(this.m_suppressedJohnnyIDs, entID);
      ArrayPush(this.m_suppressedJohnnyPuppets, npc);
    }

    if this.m_johnnySuppressDelayID == GetInvalidDelayID() {
      this.ScheduleNextJohnnySuppressTick();
    }
  }

  public func OnJohnnySuppressTick() -> Void {
    this.m_johnnySuppressDelayID = GetInvalidDelayID();
    let gi: GameInstance = this.GetGameInstance();
    if !EdgerunnersStateSystem.IsPostMikoshiJohnnySuppressed(gi) {
      ArrayClear(this.m_suppressedJohnnyPuppets);
      ArrayClear(this.m_suppressedJohnnyIDs);
      return;
    }

    let i: Int32 = ArraySize(this.m_suppressedJohnnyPuppets) - 1;
    while i >= 0 {
      let npc: ref<NPCPuppet> = this.m_suppressedJohnnyPuppets[i];
      if !IsDefined(npc) || !npc.IsAttached() {
        ArrayErase(this.m_suppressedJohnnyPuppets, i);
        ArrayErase(this.m_suppressedJohnnyIDs, i);
      } else {
        npc.ApplyEdgerunnersJohnnyHologramSuppression(false);
      }
      i -= 1;
    }

    if ArraySize(this.m_suppressedJohnnyPuppets) > 0 {
      this.ScheduleNextJohnnySuppressTick();
    }
  }

  private func ScheduleNextJohnnySuppressTick() -> Void {
    this.CancelJohnnySuppressTimer();
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
    if !IsDefined(ds) {
      return;
    }
    this.m_johnnySuppressDelayID = ds.DelayCallback(
      EdgerunnersMortalityDelayCallback.Create(this, 2),
      0.25,
      false
    );
  }

  private func CancelJohnnySuppressTimer() -> Void {
    if this.m_johnnySuppressDelayID != GetInvalidDelayID() {
      let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
      if IsDefined(ds) {
        ds.CancelCallback(this.m_johnnySuppressDelayID);
      }
      this.m_johnnySuppressDelayID = GetInvalidDelayID();
    }
  }

  public static func IsQuickHackAllowedOnFriendlyPuppet(puppet: ref<ScriptedPuppet>) -> Bool {
    let npc: ref<NPCPuppet> = puppet as NPCPuppet;
    if !IsDefined(npc) {
      return false;
    }
    if EdgerunnersMortalitySystem.IsMortalRomanceNpc(npc) && !EdgerunnersMortalitySystem.IsRomanceNpcProtected(npc) {
      EdgerunnersMortalitySystem.TryStripGodModeForPuppet(npc);
    }
    if !EdgerunnersMortalitySystem.IsFriendlyFireAllowedOnNpc(npc) {
      return false;
    }
    if !puppet.IsActive() {
      return false;
    }
    let gi: GameInstance = puppet.GetGame();
    let player: ref<GameObject> = GameInstance.GetPlayerSystem(gi).GetLocalPlayerMainGameObject();
    if !IsDefined(player) || !EquipmentSystem.IsCyberdeckEquipped(player) {
      return false;
    }
    if QuickhackModule.IsQuickhackBlockedByScene(player) {
      return false;
    }
    let rec: ref<Character_Record> = puppet.GetRecord();
    return IsDefined(rec) && rec.GetObjectActionsCount() > 0;
  }

  public static func ShouldSuppressFriendlyQuickHackAlert(npc: ref<NPCPuppet>) -> Bool {
    if !IsDefined(npc) || !EdgerunnersMortalitySystem.IsFriendlyFireAllowedOnNpc(npc) {
      return false;
    }
    let player: ref<GameObject> = GameInstance.GetPlayerSystem(npc.GetGame()).GetLocalPlayerMainGameObject();
    if !IsDefined(player) {
      return false;
    }
    return Equals(GameObject.GetAttitudeTowards(npc, player), EAIAttitude.AIA_Friendly);
  }

  public static func IsFriendlyFireAllowedOnNpc(npc: ref<NPCPuppet>) -> Bool {
    if !IsDefined(npc) {
      return false;
    }
    let gi: GameInstance = npc.GetGame();
    let recID: TweakDBID = npc.GetRecordID();
    if EdgerunnersRecords.IsAnyOzobRecord(recID) {
      if EdgerunnersMortalitySystem.IsNonFistFightOzobRecord(recID)
        && EdgerunnersMortalitySystem.IsMortalRomancesDisabledStatic(gi) {
        return false;
      }
      return true;
    }
    if EdgerunnersMortalitySystem.IsMortalVendorNpc(npc) {
      return true;
    }
    if EdgerunnersMortalitySystem.IsMortalRomanceNpc(npc) && !EdgerunnersMortalitySystem.IsRomanceNpcProtected(npc) {
      return true;
    }
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if !IsDefined(stateSys) {
      return false;
    }
    if !stateSys.IsAllyFriendlyFireEnabled() {
      return false;
    }
    let mortSys: ref<EdgerunnersMortalitySystem> = EdgerunnersMortalitySystem.GetInstance(gi);
    if !IsDefined(mortSys) {
      return false;
    }
    if EdgerunnersMortalitySystem.IsMortalRomancesDisabledStatic(gi) {
      let allyIdx: Int32 = mortSys.GetMortalAllyIndexForPuppet(npc);
      if allyIdx == EnumInt(EdgerunnersAllyId.Panam) || allyIdx == EnumInt(EdgerunnersAllyId.Mitch) {
        return false;
      }
    }
    return mortSys.IsFriendlyFireTargetPuppet(npc);
  }

  public static func TryInterceptPotentialDeath(npc: ref<NPCPuppet>) -> Bool {
    if !IsDefined(npc) {
      return false;
    }
    let gi: GameInstance = npc.GetGame();
    let recID: TweakDBID = npc.GetRecordID();
    let shouldGuardHp1: Bool = (EdgerunnersMortalitySystem.IsMortalRomanceNpc(npc) && EdgerunnersMortalitySystem.IsRomanceNpcProtected(npc))
      || (EdgerunnersMortalitySystem.IsNonFistFightOzobRecord(recID) && EdgerunnersMortalitySystem.IsMortalRomancesDisabledStatic(gi))
      || (EdgerunnersMortalitySystem.IsVendorRecord(npc) && EdgerunnersMortalitySystem.IsMortalVendorsDisabledStatic(gi));
    if shouldGuardHp1 {
      let sps: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(gi);
      if IsDefined(sps) {
        sps.RequestSettingStatPoolValue(Cast<StatsObjectID>(npc.GetEntityID()), gamedataStatPoolType.Health, 1.0, null, true);
      }
      return true;
    }
    let mortSys: ref<EdgerunnersMortalitySystem> = EdgerunnersMortalitySystem.GetInstance(gi);
    if !IsDefined(mortSys) {
      return false;
    }
    if mortSys.IsSmasherPuppet(npc) {
      EdgerunnersMortalitySystem.TryRecordSmasherEngagement(npc);
      if !mortSys.m_isKillingSmasher {
        mortSys.m_isKillingSmasher = true;
        let gi: GameInstance = npc.GetGame();
        npc.SetIsDefeatMechanicActive(false);
        let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
        if IsDefined(stateSys) {
          stateSys.RecordSmasherDefeated();
        }
        let playerObj: ref<GameObject> = GameInstance.GetPlayerSystem(gi).GetLocalPlayerMainGameObject();
        npc.Kill(playerObj, true, false);
        mortSys.m_isKillingSmasher = false;
      }
      return true;
    }
    let allyIdx: Int32 = mortSys.GetMortalAllyIndexForPuppet(npc);
    if allyIdx < 0 {
      return false;
    }
    return mortSys.HandleAllyPotentialDeathByIndex(npc, allyIdx);
  }

  public func HandleAllyPotentialDeathByIndex(npc: ref<NPCPuppet>, allyIdx: Int32) -> Bool {
    if allyIdx == 0 { return this.HandleAllyPotentialDeath(npc, EdgerunnersAllyId.Panam); }
    if allyIdx == 1 { return this.HandleAllyPotentialDeath(npc, EdgerunnersAllyId.Mitch); }
    if allyIdx == 2 { return this.HandleAllyPotentialDeath(npc, EdgerunnersAllyId.Rogue); }
    if allyIdx == 3 { return this.HandleAllyPotentialDeath(npc, EdgerunnersAllyId.Weyland); }
    return false;
  }

  // Returns true if this system intercepted potential death to enter 7s bleed-out.
  public func HandleAllyPotentialDeath(npc: ref<NPCPuppet>, ally: EdgerunnersAllyId) -> Bool {
    let gi: GameInstance = this.GetGameInstance();
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if !IsDefined(qs) || !IsDefined(stateSys) {
      return false;
    }

    // Mitch keeps the downed bleed-out rescue window before permanent death (unless Mortal Romances/Key NPCs is OFF).
    if Equals(ally, EdgerunnersAllyId.Mitch) {
      if qs.GetFact(EdgerunnersFacts.CfgMortalRomancesOff()) != 0 {
        let spsM: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(gi);
        if IsDefined(spsM) {
          spsM.RequestSettingStatPoolValue(Cast<StatsObjectID>(npc.GetEntityID()), gamedataStatPoolType.Health, 100.0, null, true);
        }
        return true;
      }
      if !this.IsAllyDead(qs, ally) && !this.IsAllyDowned(qs, ally) {
        return this.BeginAllyBleedout(ally, npc);
      }
      // If already bleeding out with time remaining, keep them downed until timer hits 0.
      if this.IsAllyDowned(qs, ally) && this.GetBleedoutSecondsFact(qs, ally) > 0 {
        return true;
      }
      return false;
    }

    // Panam (romance interest) dies immediately without a bleed-out window (unless Mortal Romances/Key NPCs is OFF).
    if Equals(ally, EdgerunnersAllyId.Panam) {
      if qs.GetFact(EdgerunnersFacts.CfgMortalRomancesOff()) != 0 {
        let spsP: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(gi);
        if IsDefined(spsP) {
          spsP.RequestSettingStatPoolValue(Cast<StatsObjectID>(npc.GetEntityID()), gamedataStatPoolType.Health, 100.0, null, true);
        }
        return true;
      }
      if qs.GetFact(EdgerunnersFacts.PanamDead()) == 0 {
        stateSys.RecordAllyDeath(EdgerunnersAllyId.Panam);
      } else {
        let castSysP: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
        if IsDefined(castSysP) {
          castSysP.KillCastPuppet(npc);
        }
      }
      return true;
    }

    // Rogue has no bleed-out window: record death once (guarded) and let KillCastRole finish teardown.
    if Equals(ally, EdgerunnersAllyId.Rogue) {
      if qs.GetFact(EdgerunnersFacts.RogueDead()) == 0 {
        stateSys.RecordRogueDeath();
      } else {
        let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
        if IsDefined(castSys) {
          castSys.KillCastPuppet(npc);
        }
      }
      return true;
    }

    // Weyland has no bleed-out window: record death once (guarded) and let KillCastRole finish teardown.
    if Equals(ally, EdgerunnersAllyId.Weyland) {
      if qs.GetFact(EdgerunnersFacts.WeylandDead()) == 0 {
        stateSys.RecordAllyDeath(EdgerunnersAllyId.Weyland);
      } else {
        let castSys2: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
        if IsDefined(castSys2) {
          castSys2.KillCastPuppet(npc);
        }
      }
      return true;
    }

    return false;
  }

  // Resolves mortal ally index (-1 if none, else EnumInt(EdgerunnersAllyId)) by either
  // custom TweakDB record OR tracked spawned cast EntityID.
  public const func GetMortalAllyIndexForPuppet(npc: ref<NPCPuppet>) -> Int32 {
    if !IsDefined(npc) {
      return -1;
    }
    let recID: TweakDBID = npc.GetRecordID();
    if recID == EdgerunnersRecords.Panam() { return EnumInt(EdgerunnersAllyId.Panam); }
    if recID == EdgerunnersRecords.Mitch() { return EnumInt(EdgerunnersAllyId.Mitch); }
    if recID == EdgerunnersRecords.Rogue() { return EnumInt(EdgerunnersAllyId.Rogue); }
    if recID == EdgerunnersRecords.Weyland() { return EnumInt(EdgerunnersAllyId.Weyland); }

    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(this.GetGameInstance());
    if IsDefined(castSys) {
      return castSys.GetMortalAllyIndexByEntity(npc.GetEntityID());
    }
    return -1;
  }

  public const func IsDavidPuppet(npc: ref<NPCPuppet>) -> Bool {
    if !IsDefined(npc) {
      return false;
    }
    if EdgerunnersRecords.IsEdgerunnersDavid(npc.GetRecordID()) {
      return true;
    }
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(this.GetGameInstance());
    if IsDefined(castSys) {
      return castSys.IsSpawnedDavidEntity(npc.GetEntityID());
    }
    return false;
  }

  public func HandlePuppetDeath(npc: ref<NPCPuppet>, opt killedByPlayer: Bool) -> Void {
    if !IsDefined(npc) {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if !IsDefined(stateSys) {
      return;
    }

    let allyIdx: Int32 = this.GetMortalAllyIndexForPuppet(npc);
    if allyIdx >= 0 && allyIdx <= 3 {
      stateSys.RecordAllyDeath(IntEnum<EdgerunnersAllyId>(allyIdx));
      return;
    }
    let romance: EdgerunnersRomanceId;
    if EdgerunnersRecords.ResolveMortalRomanceId(npc.GetRecordID(), romance) {
      this.RemoveScaledRomanceEntity(npc.GetEntityID());
      stateSys.RecordRomanceDeath(romance);
      return;
    }
    if this.IsDavidPuppet(npc) {
      stateSys.RecordDavidDeath();
      let encSysD: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
      if IsDefined(encSysD) {
        encSysD.OnConstructionSiteMemberKilled(npc, EdgerunnersCastRole.David);
        encSysD.OnRevengeAmbushMemberKilled(npc, EdgerunnersCastRole.David);
      }
      return;
    }
    if this.IsSmasherPuppet(npc) {
      let castSysSm: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
      let isCorpoPlazaSmasher: Bool = IsDefined(castSysSm)
        && castSysSm.GetCastRoleByEntityID(npc.GetEntityID()) == EnumInt(EdgerunnersCastRole.Smasher);
      if isCorpoPlazaSmasher {
        stateSys.RecordSmasherDefeated();
      } else {
        stateSys.RecordSmasherDeadGlobally();
      }
      return;
    }
    let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
    let roleIdx: Int32 = IsDefined(castSys) ? castSys.GetCastRoleByEntityID(npc.GetEntityID()) : 0;
    let recID: TweakDBID = npc.GetRecordID();
    if EdgerunnersRecords.IsAnyOzobRecord(recID) || roleIdx == EnumInt(EdgerunnersCastRole.Ozob) {
      stateSys.RecordOzobDeath();
      return;
    }
    if recID == EdgerunnersRecords.Kiwi() || roleIdx == EnumInt(EdgerunnersCastRole.Kiwi) {
      stateSys.RecordKiwiDeath();
      return;
    }
    if recID == EdgerunnersRecords.Rebecca() || roleIdx == EnumInt(EdgerunnersCastRole.Rebecca) {
      stateSys.RecordRebeccaDeath();
      this.DropRebeccaGutsOnGround(npc);
      let encSysR: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
      if IsDefined(encSysR) {
        if encSysR.IsRebeccaAllFoodsActive() {
          encSysR.OnAllFoodsRebeccaKilled(npc, killedByPlayer);
        } else {
          encSysR.OnConstructionSiteMemberKilled(npc, EdgerunnersCastRole.Rebecca);
        }
      }
      return;
    }
    if recID == EdgerunnersRecords.Lucy() || roleIdx == EnumInt(EdgerunnersCastRole.Lucy) {
      stateSys.RecordLucyDeath();
      this.DropLucyDavidJacketOnGround(npc);
      let encSysL: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
      if IsDefined(encSysL) {
        if encSysL.IsLucyApartmentActive() {
          encSysL.OnLucyApartmentKilled(npc, killedByPlayer);
        } else {
          encSysL.OnConstructionSiteMemberKilled(npc, EdgerunnersCastRole.Lucy);
          encSysL.OnRevengeAmbushMemberKilled(npc, EdgerunnersCastRole.Lucy);
        }
      }
      return;
    }
    if recID == EdgerunnersRecords.Maine() || roleIdx == EnumInt(EdgerunnersCastRole.Maine) {
      stateSys.RecordMaineDeath();
      let encSysM: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
      if IsDefined(encSysM) {
        encSysM.OnMaineCyberpsychoKilled(npc);
      }
      return;
    }
    if recID == EdgerunnersRecords.Falco() || roleIdx == EnumInt(EdgerunnersCastRole.Falco) {
      stateSys.RecordFalcoDeath();
      return;
    }
    if recID == t"Character.Steve" || roleIdx == EnumInt(EdgerunnersCastRole.Steve) {
      stateSys.RecordSteveDeath();
    }
  }

  // ---------------------------------------------------------------------------
  // Internal Helpers
  // ---------------------------------------------------------------------------

  public const func GetLastGutsDropEntityID() -> EntityID {
    return this.m_lastGutsDropEntityID;
  }

  private const func CountNearbyItemDropsByTDBID(targetTdbid: TweakDBID, radius: Float) -> Int32 {
    let gi: GameInstance = this.GetGameInstance();
    let player: ref<GameObject> = GameInstance.GetPlayerSystem(gi).GetLocalPlayerMainGameObject();
    let tgtSys: ref<TargetingSystem> = GameInstance.GetTargetingSystem(gi);
    let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(gi);
    if !IsDefined(player) || !IsDefined(tgtSys) {
      return 0;
    }
    let query: TargetSearchQuery = TSQ_ALL();
    query.testedSet = TargetingSet.Complete;
    query.maxDistance = radius > 0.5 ? radius : 12.0;
    query.filterObjectByDistance = true;
    query.includeSecondaryTargets = true;
    query.ignoreInstigator = true;
    let parts: array<TS_TargetPartInfo>;
    tgtSys.GetTargetParts(player, query, parts);
    let seenIds: array<EntityID>;
    let count: Int32 = 0;
    let i: Int32 = 0;
    while i < ArraySize(parts) {
      let comp: ref<TargetingComponent> = TS_TargetPartInfo.GetComponent(parts[i]);
      if IsDefined(comp) {
        let ent: ref<Entity> = comp.GetEntity();
        if IsDefined(ent) && !ArrayContains(seenIds, ent.GetEntityID()) {
          ArrayPush(seenIds, ent.GetEntityID());
          let matched: Bool = false;
          let dropObj: ref<gameItemDropObject> = ent as gameItemDropObject;
          if IsDefined(dropObj) {
            let innerItem: wref<ItemObject> = dropObj.GetItemObject();
            if IsDefined(innerItem) && ItemID.GetTDBID(innerItem.GetItemID()) == targetTdbid {
              matched = true;
            }
            if !matched && IsDefined(ts) {
              let dropItems: array<wref<gameItemData>>;
              ts.GetItemList(dropObj, dropItems);
              let di: Int32 = 0;
              while di < ArraySize(dropItems) {
                if IsDefined(dropItems[di]) && ItemID.GetTDBID(dropItems[di].GetID()) == targetTdbid {
                  matched = true;
                  break;
                }
                di += 1;
              }
            }
          } else {
            let itemObj: ref<ItemObject> = ent as ItemObject;
            if IsDefined(itemObj) && ItemID.GetTDBID(itemObj.GetItemID()) == targetTdbid {
              matched = true;
            }
          }
          if matched {
            count += 1;
          }
        }
      }
      i += 1;
    }
    return count;
  }

  public const func CountNearbyGutsDrops(radius: Float) -> Int32 {
    return this.CountNearbyItemDropsByTDBID(t"Items.Preset_Carnage_Edgerunners", radius);
  }

  public const func CountNearbyDavidJacketDrops(radius: Float) -> Int32 {
    return this.CountNearbyItemDropsByTDBID(t"Items.MQ049_martinez_jacket", radius);
  }

  public const func IsNpcProtectedByMortality(npc: ref<NPCPuppet>) -> Bool {
    if !IsDefined(npc) || !npc.IsAttached() {
      return false;
    }
    let gms: ref<GodModeSystem> = GameInstance.GetGodModeSystem(this.GetGameInstance());
    if !IsDefined(gms) {
      return false;
    }
    let entID: EntityID = npc.GetEntityID();
    return gms.HasGodMode(entID, gameGodModeType.Immortal) || gms.HasGodMode(entID, gameGodModeType.Invulnerable);
  }

  public const func GetSampleTrackedVendorPuppet() -> ref<NPCPuppet> {
    let i: Int32 = 0;
    while i < ArraySize(this.m_trackedVendorPuppets) {
      let npc: ref<NPCPuppet> = this.m_trackedVendorPuppets[i];
      if IsDefined(npc) && npc.IsAttached() && !npc.IsDead() && !ScriptedPuppet.IsDefeated(npc) {
        return npc;
      }
      i += 1;
    }
    return null;
  }

  public const func GetSampleTrackedRomancePuppet() -> ref<NPCPuppet> {
    let i: Int32 = 0;
    while i < ArraySize(this.m_trackedRomancePuppets) {
      let npc: ref<NPCPuppet> = this.m_trackedRomancePuppets[i];
      if IsDefined(npc) && npc.IsAttached() && !npc.IsDead() && !ScriptedPuppet.IsDefeated(npc) {
        return npc;
      }
      i += 1;
    }
    return null;
  }

  // Guarantees Rebecca always drops exactly 1 3D Guts shotgun onto the ground beside her body (zero corpse duplication).
  public func DropRebeccaGutsOnGround(npc: ref<NPCPuppet>) -> Void {
    if !IsDefined(npc) {
      return;
    }
    let npcID: EntityID = npc.GetEntityID();
    if EntityID.IsDefined(this.m_lastGutsDropEntityID) && Equals(this.m_lastGutsDropEntityID, npcID) {
      return;
    }
    this.m_lastGutsDropEntityID = npcID;

    let gi: GameInstance = this.GetGameInstance();
    let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(gi);
    let lm: ref<LootManager> = GameInstance.GetLootManager(gi);
    if !IsDefined(ts) || !IsDefined(lm) {
      FTLog("[Edgerunners2076] DropRebeccaGutsOnGround: failed (TransactionSystem or LootManager unavailable).");
      return;
    }

    let gutsTdbid: TweakDBID = t"Items.Preset_Carnage_Edgerunners";
    let dropPos: Vector4 = npc.GetWorldPosition() + npc.GetWorldForward() * 0.45 + npc.GetWorldRight() * 0.25;
    dropPos.Z += 0.35;
    dropPos.W = 1.0;
    let rot: Quaternion = npc.GetWorldOrientation() * Quaternion.Rand(0.0, 360.0);

    // Prefer Rebecca's live seeded Guts ItemID (unslotting cleanly and stripping any duplicate copies).
    let slotItem: ref<ItemObject> = ts.GetItemInSlot(npc, t"AttachmentSlots.WeaponRight");
    if IsDefined(slotItem) && ItemID.GetTDBID(slotItem.GetItemID()) == gutsTdbid {
      ts.RemoveItemFromSlot(npc, t"AttachmentSlots.WeaponRight", true);
    }

    let npcItems: array<wref<gameItemData>>;
    let liveGutsID: ItemID;
    let liveFound: Bool = false;
    ts.GetItemList(npc, npcItems);
    let i: Int32 = 0;
    while i < ArraySize(npcItems) {
      let itemData: wref<gameItemData> = npcItems[i];
      if IsDefined(itemData) && ItemID.GetTDBID(itemData.GetID()) == gutsTdbid {
        if !liveFound {
          liveGutsID = itemData.GetID();
          liveFound = true;
        } else {
          ts.RemoveItem(npc, itemData.GetID(), itemData.GetQuantity());
        }
      }
      i += 1;
    }

    let npcDropOk: Bool = false;
    if liveFound {
      npcDropOk = lm.SpawnItemDrop(npc, liveGutsID, dropPos, rot);
      // Unconditionally remove all Guts copies from Rebecca's inventory so vanilla corpse loot never duplicates it.
      ts.RemoveItemByTDBID(npc, gutsTdbid, 99, true);
      // Patch 2.51: LootManager.SpawnItemDrop spawns the world drop even when returning false (no vanilla caller branches on it).
      // Unconditionally return here so we NEVER fall through to the player-seeded fallback and double-drop Guts!
      FTLog(s"[Edgerunners2076] DropRebeccaGutsOnGround: path=npc liveFound=true npcDropOk=\(npcDropOk) pos=(\(dropPos.X), \(dropPos.Y), \(dropPos.Z)).");
      return;
    }

    // Seeded atomic player fallback: snapshot player's existing Guts IDs, GiveItemByTDBID, locate newly seeded ID, drop, rollback on failure.
    let ps: ref<PlayerSystem> = GameInstance.GetPlayerSystem(gi);
    let player: ref<GameObject> = IsDefined(ps) ? ps.GetLocalPlayerMainGameObject() : null;
    let playerGiveOk: Bool = false;
    let playerDropOk: Bool = false;
    if IsDefined(player) {
      let beforeItems: array<wref<gameItemData>>;
      let beforeGutsIDs: array<ItemID>;
      ts.GetItemList(player, beforeItems);
      let b: Int32 = 0;
      while b < ArraySize(beforeItems) {
        let bData: wref<gameItemData> = beforeItems[b];
        if IsDefined(bData) && ItemID.GetTDBID(bData.GetID()) == gutsTdbid {
          ArrayPush(beforeGutsIDs, bData.GetID());
        }
        b += 1;
      }

      playerGiveOk = ts.GiveItemByTDBID(player, gutsTdbid, 1);
      if playerGiveOk {
        let afterItems: array<wref<gameItemData>>;
        ts.GetItemList(player, afterItems);
        let newSeededID: ItemID;
        let foundNew: Bool = false;
        let a: Int32 = 0;
        while a < ArraySize(afterItems) {
          let aData: wref<gameItemData> = afterItems[a];
          if IsDefined(aData) && ItemID.GetTDBID(aData.GetID()) == gutsTdbid {
            let candID: ItemID = aData.GetID();
            let existedBefore: Bool = false;
            let k: Int32 = 0;
            while k < ArraySize(beforeGutsIDs) {
              if Equals(beforeGutsIDs[k], candID) {
                existedBefore = true;
                break;
              }
              k += 1;
            }
            if !existedBefore {
              newSeededID = candID;
              foundNew = true;
              break;
            }
          }
          a += 1;
        }
        if foundNew {
          playerDropOk = lm.SpawnItemDrop(player, newSeededID, dropPos, rot);
          if ts.HasItem(player, newSeededID) {
            ts.RemoveItem(player, newSeededID, 1);
          }
          FTLog(s"[Edgerunners2076] DropRebeccaGutsOnGround: path=player-fallback liveFound=false playerGiveOk=true playerDropOk=\(playerDropOk) pos=(\(dropPos.X), \(dropPos.Y), \(dropPos.Z)).");
          return;
        } else {
          ts.RemoveItemByTDBID(player, gutsTdbid, 1, true);
        }
      }
    }

    FTLog(s"[Edgerunners2076] DropRebeccaGutsOnGround: path=failed liveFound=\(liveFound) npcDropOk=\(npcDropOk) playerGiveOk=\(playerGiveOk) playerDropOk=\(playerDropOk) pos=(\(dropPos.X), \(dropPos.Y), \(dropPos.Z)).");
  }

  // Guarantees Lucy drops exactly 1 David's Edgerunners jacket onto the ground when killed while wearing it,
  // latching edgerunners_lucy_david_jacket_dropped=1 (which also lifts V's transmog lock).
  public func DropLucyDavidJacketOnGround(npc: ref<NPCPuppet>) -> Void {
    if !IsDefined(npc) {
      return;
    }
    let gi: GameInstance = this.GetGameInstance();
    let stateSys: ref<EdgerunnersStateSystem> = EdgerunnersStateSystem.GetInstance(gi);
    if !IsDefined(stateSys) || !stateSys.ShouldLucyWearDavidJacket() {
      return;
    }
    let npcID: EntityID = npc.GetEntityID();
    if EntityID.IsDefined(this.m_lastLucyJacketDropEntityID) && Equals(this.m_lastLucyJacketDropEntityID, npcID) {
      return;
    }
    this.m_lastLucyJacketDropEntityID = npcID;

    let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(gi);
    let lm: ref<LootManager> = GameInstance.GetLootManager(gi);
    let qs: ref<QuestsSystem> = GameInstance.GetQuestsSystem(gi);
    if !IsDefined(ts) || !IsDefined(lm) {
      return;
    }

    let jacketTdbid: TweakDBID = t"Items.MQ049_martinez_jacket";
    let dropPos: Vector4 = npc.GetWorldPosition() + npc.GetWorldForward() * 0.45 + npc.GetWorldRight() * 0.20;
    dropPos.Z += 0.35;
    dropPos.W = 1.0;
    let rot: Quaternion = npc.GetWorldOrientation() * Quaternion.Rand(0.0, 360.0);

    let npcItems: array<wref<gameItemData>>;
    let liveJacketID: ItemID;
    let liveFound: Bool = false;
    ts.GetItemList(npc, npcItems);
    let i: Int32 = 0;
    while i < ArraySize(npcItems) {
      let itemData: wref<gameItemData> = npcItems[i];
      if IsDefined(itemData) && ItemID.GetTDBID(itemData.GetID()) == jacketTdbid {
        if !liveFound {
          liveJacketID = itemData.GetID();
          liveFound = true;
        } else {
          ts.RemoveItem(npc, itemData.GetID(), itemData.GetQuantity());
        }
      }
      i += 1;
    }

    if liveFound {
      let npcDropOk: Bool = lm.SpawnItemDrop(npc, liveJacketID, dropPos, rot);
      ts.RemoveItemByTDBID(npc, jacketTdbid, 99, true);
      // Patch 2.51: SpawnItemDrop spawns even when returning false — latch dropped fact & return unconditionally!
      if IsDefined(qs) {
        qs.SetFact(EdgerunnersFacts.LucyDavidJacketDropped(), 1);
      }
      FTLog(s"[Edgerunners2076] DropLucyDavidJacketOnGround: path=npc liveFound=true npcDropOk=\(npcDropOk) pos=(\(dropPos.X), \(dropPos.Y), \(dropPos.Z)).");
      return;
    }

    // Seeded atomic player fallback if Lucy had not yet received her deferred inventory copy.
    let ps: ref<PlayerSystem> = GameInstance.GetPlayerSystem(gi);
    let player: ref<GameObject> = IsDefined(ps) ? ps.GetLocalPlayerMainGameObject() : null;
    if IsDefined(player) {
      let beforeItems: array<wref<gameItemData>>;
      let beforeIDs: array<ItemID>;
      ts.GetItemList(player, beforeItems);
      let b: Int32 = 0;
      while b < ArraySize(beforeItems) {
        let bData: wref<gameItemData> = beforeItems[b];
        if IsDefined(bData) && ItemID.GetTDBID(bData.GetID()) == jacketTdbid {
          ArrayPush(beforeIDs, bData.GetID());
        }
        b += 1;
      }
      if ts.GiveItemByTDBID(player, jacketTdbid, 1) {
        let afterItems: array<wref<gameItemData>>;
        ts.GetItemList(player, afterItems);
        let newSeededID: ItemID;
        let foundNew: Bool = false;
        let a: Int32 = 0;
        while a < ArraySize(afterItems) {
          let aData: wref<gameItemData> = afterItems[a];
          if IsDefined(aData) && ItemID.GetTDBID(aData.GetID()) == jacketTdbid {
            let candID: ItemID = aData.GetID();
            let existed: Bool = false;
            let k: Int32 = 0;
            while k < ArraySize(beforeIDs) {
              if Equals(beforeIDs[k], candID) {
                existed = true;
                break;
              }
              k += 1;
            }
            if !existed {
              newSeededID = candID;
              foundNew = true;
              break;
            }
          }
          a += 1;
        }
        if foundNew {
          let playerDropOk: Bool = lm.SpawnItemDrop(player, newSeededID, dropPos, rot);
          if ts.HasItem(player, newSeededID) {
            ts.RemoveItem(player, newSeededID, 1);
          }
          if IsDefined(qs) {
            qs.SetFact(EdgerunnersFacts.LucyDavidJacketDropped(), 1);
          }
          FTLog(s"[Edgerunners2076] DropLucyDavidJacketOnGround: path=player-fallback liveFound=false playerDropOk=\(playerDropOk) pos=(\(dropPos.X), \(dropPos.Y), \(dropPos.Z)).");
          return;
        } else {
          ts.RemoveItemByTDBID(player, jacketTdbid, 1, true);
        }
      }
    }
  }

  private func ApplyBleedoutEffectToPuppet(npc: ref<NPCPuppet>) -> Void {
    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(this.GetGameInstance());
    if !IsDefined(ses) || !IsDefined(npc) {
      return;
    }
    if !ses.ApplyStatusEffect(npc.GetEntityID(), EdgerunnersRecords.AllyBleedoutEffect()) {
      ses.ApplyStatusEffect(npc.GetEntityID(), EdgerunnersRecords.AllyBleedoutFallback());
    }
  }

  private func RemoveBleedoutEffectFromPuppet(npc: ref<NPCPuppet>) -> Void {
    let ses: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(this.GetGameInstance());
    if !IsDefined(ses) || !IsDefined(npc) {
      return;
    }
    ses.RemoveStatusEffect(npc.GetEntityID(), EdgerunnersRecords.AllyBleedoutEffect());
    ses.RemoveStatusEffect(npc.GetEntityID(), EdgerunnersRecords.AllyBleedoutFallback());
  }

  private func ScheduleNextBleedoutTick(ally: EdgerunnersAllyId) -> Void {
    this.CancelBleedoutTimer(ally);
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
    if !IsDefined(ds) {
      return;
    }
    let delayID: DelayID = ds.DelayCallback(
      EdgerunnersMortalityDelayCallback.Create(this, 1, ally),
      EdgerunnersConfig.CountdownTickSeconds(),
      false
    );
    if Equals(ally, EdgerunnersAllyId.Mitch) {
      this.m_mitchBleedoutDelayID = delayID;
    }
  }

  private func CancelBleedoutTimer(ally: EdgerunnersAllyId) -> Void {
    let ds: ref<DelaySystem> = GameInstance.GetDelaySystem(this.GetGameInstance());
    if Equals(ally, EdgerunnersAllyId.Mitch) {
      if this.m_mitchBleedoutDelayID != GetInvalidDelayID() {
        if IsDefined(ds) {
          ds.CancelCallback(this.m_mitchBleedoutDelayID);
        }
        this.m_mitchBleedoutDelayID = GetInvalidDelayID();
      }
    }
  }

  private func ClearBleedoutDelayHandle(ally: EdgerunnersAllyId) -> Void {
    if Equals(ally, EdgerunnersAllyId.Mitch) {
      this.m_mitchBleedoutDelayID = GetInvalidDelayID();
    }
  }

  private const func GetTrackedPuppet(ally: EdgerunnersAllyId) -> ref<NPCPuppet> {
    if Equals(ally, EdgerunnersAllyId.Panam) {
      return this.m_panamPuppet;
    }
    if Equals(ally, EdgerunnersAllyId.Mitch) {
      return this.m_mitchPuppet;
    }
    return null;
  }

  private const func IsAllyDowned(qs: ref<QuestsSystem>, ally: EdgerunnersAllyId) -> Bool {
    if Equals(ally, EdgerunnersAllyId.Mitch) {
      return qs.GetFact(EdgerunnersFacts.MitchDowned()) == 1;
    }
    return false;
  }

  private const func IsAllyDead(qs: ref<QuestsSystem>, ally: EdgerunnersAllyId) -> Bool {
    if Equals(ally, EdgerunnersAllyId.Panam) {
      return qs.GetFact(EdgerunnersFacts.PanamDead()) == 1;
    }
    if Equals(ally, EdgerunnersAllyId.Mitch) {
      return qs.GetFact(EdgerunnersFacts.MitchDead()) == 1;
    }
    return false;
  }

  private const func GetBleedoutSecondsFact(qs: ref<QuestsSystem>, ally: EdgerunnersAllyId) -> Int32 {
    if Equals(ally, EdgerunnersAllyId.Mitch) {
      return qs.GetFact(EdgerunnersFacts.MitchBleedoutSec());
    }
    return 0;
  }

  private func SetBleedoutSecondsFact(qs: ref<QuestsSystem>, ally: EdgerunnersAllyId, sec: Int32) -> Void {
    if Equals(ally, EdgerunnersAllyId.Mitch) {
      qs.SetFact(EdgerunnersFacts.MitchBleedoutSec(), sec);
    }
  }

  private const func GetAllyDisplayName(ally: EdgerunnersAllyId) -> String {
    if Equals(ally, EdgerunnersAllyId.Panam) {
      return "PANAM";
    }
    if Equals(ally, EdgerunnersAllyId.Mitch) {
      return "MITCH";
    }
    if Equals(ally, EdgerunnersAllyId.Rogue) {
      return "ROGUE";
    }
    return "WEYLAND";
  }

  private const func DebugLog(msg: String) -> Void {
    if EdgerunnersConfig.EnableDebugLogging() {
      ScriptLog(s"[Edgerunners2076:Mortality] \(msg)");
    }
  }
}

// =============================================================================
// Vanilla 2.51 @wrapMethod Hooks (Scoped Strictly to Character.Edgerunners2076_*)
// =============================================================================

@addMethod(NPCPuppet)
private func DisableEdgerunnersComponentByName(compName: CName) -> Void {
  let comp: ref<IComponent> = this.FindComponentByName(compName);
  if IsDefined(comp) {
    comp.Toggle(false);
  }
}

@addMethod(NPCPuppet)
private func StripEdgerunnersSlotItem(ts: ref<TransactionSystem>, slotID: TweakDBID) -> Void {
  if !IsDefined(ts) {
    return;
  }
  let itemObj: ref<ItemObject> = ts.GetItemInSlot(this, slotID);
  if IsDefined(itemObj) {
    let compNames: array<CName>;
    ArrayPush(compNames, n"mesh");
    ArrayPush(compNames, n"Mesh");
    ArrayPush(compNames, n"ItemMesh");
    ArrayPush(compNames, n"fx");
    ArrayPush(compNames, n"effects");
    ArrayPush(compNames, n"EffectSpawner");
    ArrayPush(compNames, n"cigarette");
    ArrayPush(compNames, n"smoke");
    let i: Int32 = 0;
    while i < ArraySize(compNames) {
      let comp: ref<IComponent> = itemObj.FindComponentByName(compNames[i]);
      if IsDefined(comp) {
        comp.Toggle(false);
      }
      i += 1;
    }
    ts.RemoveItemFromSlot(this, slotID, true, false, true);
  }
}

@addMethod(NPCPuppet)
public func ApplyEdgerunnersJohnnyHologramSuppression(forceAppearance: Bool) -> Void {
  let recID: TweakDBID = this.GetRecordID();
  if this.IsPlayer() || recID == t"Character.johnny_replacer" {
    return;
  }
  if recID != t"Character.Silverhand" && recID != t"Character.johnny_mirror" && recID != t"Character.q115_suicide_johnny" {
    return;
  }
  if recID == t"Character.Silverhand" {
    if forceAppearance || NotEquals(this.GetCurrentAppearanceName(), n"silverhand_invisible") {
      this.PrefetchAppearanceChange(n"silverhand_invisible");
      this.ScheduleAppearanceChange(n"silverhand_invisible");
    }
  }

  // Strip attached cigarette / hand / prop items so zero floating props remain.
  let giStrip: GameInstance = this.GetGame();
  let tsStrip: ref<TransactionSystem> = GameInstance.GetTransactionSystem(giStrip);
  if IsDefined(tsStrip) {
    this.StripEdgerunnersSlotItem(tsStrip, t"AttachmentSlots.RightHand");
    this.StripEdgerunnersSlotItem(tsStrip, t"AttachmentSlots.LeftHand");
    this.StripEdgerunnersSlotItem(tsStrip, t"AttachmentSlots.WeaponRight");
    this.StripEdgerunnersSlotItem(tsStrip, t"AttachmentSlots.WeaponLeft");
    this.StripEdgerunnersSlotItem(tsStrip, t"AttachmentSlots.Hands");
    this.StripEdgerunnersSlotItem(tsStrip, t"AttachmentSlots.Consumable");
    this.StripEdgerunnersSlotItem(tsStrip, t"AttachmentSlots.Face");
    this.StripEdgerunnersSlotItem(tsStrip, t"AttachmentSlots.Head");
    this.StripEdgerunnersSlotItem(tsStrip, t"AttachmentSlots.PersonalLink");
    this.StripEdgerunnersSlotItem(tsStrip, t"AttachmentSlots.RightWrist");
    this.StripEdgerunnersSlotItem(tsStrip, t"AttachmentSlots.Splinter");
    tsStrip.ClearAllSlots(this);
    tsStrip.RemoveAllItems(this);
  }

  // Toggle off hologram lights, FX, audio, UI, senses, interaction, and collision components.
  this.DisableEdgerunnersComponentByName(n"cyberspace_character_light");
  this.DisableEdgerunnersComponentByName(n"RimLight");
  this.DisableEdgerunnersComponentByName(n"blue_light");
  this.DisableEdgerunnersComponentByName(n"silverhand_ep1_idles");
  this.DisableEdgerunnersComponentByName(n"effects_johnny_silverhand");
  this.DisableEdgerunnersComponentByName(n"EffectSpawner0111");
  this.DisableEdgerunnersComponentByName(n"fx_man_base");
  this.DisableEdgerunnersComponentByName(n"fx_npc_base");
  this.DisableEdgerunnersComponentByName(n"fx_communities");
  this.DisableEdgerunnersComponentByName(n"fx_status_effects");
  this.DisableEdgerunnersComponentByName(n"fx_status_effects_extra");
  this.DisableEdgerunnersComponentByName(n"VoicesetComponent");
  this.DisableEdgerunnersComponentByName(n"SoundComponent");
  this.DisableEdgerunnersComponentByName(n"scanning");
  this.DisableEdgerunnersComponentByName(n"VisibleObject");
  this.DisableEdgerunnersComponentByName(n"PhantomEntity7436");
  this.DisableEdgerunnersComponentByName(n"HitPhysicalQueryMesh");

  // C3 main-quest softlock guard: keep visual invisibility & cigarette stripping active,
  // but skip disabling interaction components / choices while the player is in SceneTier >= 3.
  let psTier: ref<PlayerSystem> = GameInstance.GetPlayerSystem(giStrip);
  let localPlayer: ref<GameObject> = IsDefined(psTier) ? psTier.GetLocalPlayerControlledGameObject() : null;
  let localPlayerPuppet: ref<PlayerPuppet> = localPlayer as PlayerPuppet;
  let inHighSceneTier: Bool = IsDefined(localPlayerPuppet) && PlayerPuppet.GetSceneTier(localPlayerPuppet) >= 3;
  if !inHighSceneTier {
    this.DisableEdgerunnersComponentByName(n"Interaction");
    this.DisableEdgerunnersComponentByName(n"interaction");
    this.DisableEdgerunnersComponentByName(n"interactions");
    this.DisableEdgerunnersComponentByName(n"InteractionComp");
    this.DisableEdgerunnersComponentByName(n"choice");

    let ic1: ref<InteractionComponent> = this.FindComponentByName(n"Interaction") as InteractionComponent;
    if IsDefined(ic1) { ic1.ResetChoices(n"None", true); }
    let ic2: ref<InteractionComponent> = this.FindComponentByName(n"interaction") as InteractionComponent;
    if IsDefined(ic2) { ic2.ResetChoices(n"None", true); }
    let ic3: ref<InteractionComponent> = this.FindComponentByName(n"interactions") as InteractionComponent;
    if IsDefined(ic3) { ic3.ResetChoices(n"None", true); }

    let disableTalkEvt: ref<InteractionSetEnableEvent> = new InteractionSetEnableEvent();
    disableTalkEvt.enable = false;
    disableTalkEvt.layer = n"GenericTalk";
    this.QueueEvent(disableTalkEvt);
    let disableDefEvt: ref<InteractionSetEnableEvent> = new InteractionSetEnableEvent();
    disableDefEvt.enable = false;
    disableDefEvt.layer = n"Default";
    this.QueueEvent(disableDefEvt);
  }

  // Mirror & suicide Johnny .ent lack silverhand_invisible: keep alive and offset out of camera/mirror view.
  if recID == t"Character.johnny_mirror" || recID == t"Character.q115_suicide_johnny" {
    let gi: GameInstance = this.GetGame();
    let ps: ref<PlayerSystem> = GameInstance.GetPlayerSystem(gi);
    let player: ref<GameObject> = IsDefined(ps) ? ps.GetLocalPlayerMainGameObject() : null;
    if IsDefined(player) {
      let pos: Vector4 = this.GetWorldPosition();
      let playerPos: Vector4 = player.GetWorldPosition();
      if pos.Z > playerPos.Z - 200.0 {
        let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(gi);
        if IsDefined(tp) {
          let hidePos: Vector4;
          hidePos.X = pos.X;
          hidePos.Y = pos.Y;
          hidePos.Z = playerPos.Z - 500.0;
          hidePos.W = 1.0;
          let rot: EulerAngles;
          tp.Teleport(this, hidePos, rot);
        }
      }
    }
  }
}

@addMethod(NPCPuppet)
public func ApplyEdgerunnersDeadRomanceSuppression() -> Void {
  this.DisableEdgerunnersComponentByName(n"VisibleObject");
  this.DisableEdgerunnersComponentByName(n"Interaction");
  this.DisableEdgerunnersComponentByName(n"scanning");
  this.DisableEdgerunnersComponentByName(n"VoicesetComponent");
  this.DisableEdgerunnersComponentByName(n"SoundComponent");
  this.DisableEdgerunnersComponentByName(n"HitPhysicalQueryMesh");

  let gi: GameInstance = this.GetGame();
  let ps: ref<PlayerSystem> = GameInstance.GetPlayerSystem(gi);
  let player: ref<GameObject> = IsDefined(ps) ? ps.GetLocalPlayerMainGameObject() : null;
  if IsDefined(player) {
    let pos: Vector4 = this.GetWorldPosition();
    let playerPos: Vector4 = player.GetWorldPosition();
    if pos.Z > playerPos.Z - 200.0 {
      let tp: ref<TeleportationFacility> = GameInstance.GetTeleportationFacility(gi);
      if IsDefined(tp) {
        let hidePos: Vector4;
        hidePos.X = pos.X;
        hidePos.Y = pos.Y;
        hidePos.Z = playerPos.Z - 500.0;
        hidePos.W = 1.0;
        let rot: EulerAngles;
        tp.Teleport(this, hidePos, rot);
      }
    }
  }
}

@wrapMethod(NPCPuppet)
protected cb func OnPostInitialize(evt: ref<entPostInitializeEvent>) -> Bool {
  let result: Bool = wrappedMethod(evt);
  EdgerunnersMortalitySystem.QueuePuppetStripGodModeRequest(this);
  EdgerunnersMortalitySystem.QueueJohnnyHologramSuppressRequest(this);
  return result;
}

@wrapMethod(NPCPuppet)
protected cb func OnGameAttached() -> Bool {
  EdgerunnersMortalitySystem.TryPreAttachReviveIfMortalityDisabled(this);
  let result: Bool = wrappedMethod();
  EdgerunnersMortalitySystem.QueuePuppetStripGodModeRequest(this);
  EdgerunnersMortalitySystem.QueueJohnnyHologramSuppressRequest(this);
  return result;
}

@addMethod(NPCPuppet)
protected cb func OnAppearanceChangeFinishEvent(evt: ref<entAppearanceChangeFinishEvent>) -> Bool {
  EdgerunnersMortalitySystem.QueueJohnnyHologramSuppressRequest(this);
  return true;
}

@wrapMethod(NPCPuppet)
public func OnGodModeChanged() -> Void {
  EdgerunnersMortalitySystem.QueuePuppetStripGodModeRequest(this);
  wrappedMethod();
}

@wrapMethod(NPCPuppet)
protected cb func OnPotentialDeath(evt: ref<gamePotentialDeathEvent>) -> Bool {
  if EdgerunnersEncounterSystem.IsTrackedH10BoxingBotEntity(this.GetGame(), this.GetEntityID()) {
    return true;
  }
  if EdgerunnersMortalitySystem.TryInterceptPotentialDeath(this) {
    return true;
  }
  return wrappedMethod(evt);
}

@wrapMethod(NPCPuppet)
protected cb func OnDeath(evt: ref<gameDeathEvent>) -> Bool {
  let mortSysPre: ref<EdgerunnersMortalitySystem> = EdgerunnersMortalitySystem.GetInstance(this.GetGame());
  if IsDefined(mortSysPre) {
    let recPre: TweakDBID = this.GetRecordID();
    if recPre == EdgerunnersRecords.Rebecca() {
      // Unslot & drop Guts BEFORE vanilla OnDeath/loot generation so Rebecca never double-drops Guts.
      mortSysPre.DropRebeccaGutsOnGround(this);
    } else if recPre == EdgerunnersRecords.Lucy() {
      // Drop David's jacket BEFORE vanilla OnDeath/loot generation when Lucy is wearing it.
      mortSysPre.DropLucyDavidJacketOnGround(this);
    }
  }
  let result: Bool = wrappedMethod(evt);
  let mortSys: ref<EdgerunnersMortalitySystem> = EdgerunnersMortalitySystem.GetInstance(this.GetGame());
  if IsDefined(mortSys) {
    let killedByPlayer: Bool = IsDefined(evt) && IsDefined(evt.instigator) && evt.instigator.IsPlayer();
    mortSys.HandlePuppetDeath(this, killedByPlayer);
    let encSysDeath: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(this.GetGame());
    if IsDefined(encSysDeath) && encSysDeath.IsTrackedFaradayEntity(this.GetEntityID()) {
      encSysDeath.OnFaradayPuppetDied(this.GetEntityID(), killedByPlayer);
    }
  }
  return result;
}

// Unlocks aiming, firing, crosshair, melee & cyberware on friendly cast NPCs (when Friendly Fire is ON)
// and on all mortal vendors / Viktor / Misty unconditionally without flipping AttitudeAgent.
@wrapMethod(PlayerPuppet)
public static func IsTargetFriendlyNPC(player: ref<PlayerPuppet>, target: ref<Entity>) -> Bool {
  if IsDefined(player) && IsDefined(target) {
    let resolvedTarget: ref<Entity> = target;
    let ws: ref<WeakspotObject> = target as WeakspotObject;
    if IsDefined(ws) {
      resolvedTarget = ws.GetOwner();
    }
    let npc: ref<NPCPuppet> = resolvedTarget as NPCPuppet;
    if IsDefined(npc) && EdgerunnersMortalitySystem.IsFriendlyFireAllowedOnNpc(npc) {
      return false;
    }
  }
  return wrappedMethod(player, target);
}

@wrapMethod(DamageSystem)
private func ModifyHitFlagsForPlayer(hitEvent: ref<gameHitEvent>, cache: ref<CacheData>) -> Void {
  wrappedMethod(hitEvent, cache);

  if !IsDefined(hitEvent) || !IsDefined(hitEvent.attackData) || !IsDefined(hitEvent.target) {
    return;
  }
  let instigator: wref<GameObject> = hitEvent.attackData.GetInstigator();
  if !IsDefined(instigator) || !instigator.IsPlayer() {
    return;
  }
  let targetPuppet: ref<NPCPuppet> = hitEvent.target as NPCPuppet;
  if !IsDefined(targetPuppet) {
    return;
  }

  if EdgerunnersMortalitySystem.IsFriendlyFireAllowedOnNpc(targetPuppet) {
    hitEvent.attackData.AddFlag(hitFlag.FriendlyFire, n"Edgerunners2076_FriendlyFire");
  }
}

// Unblocks GameEffectSystem bullet/projectile targeting on friendly cast puppets when Friendly Fire is ON.
@replaceMethod(IgnoreFriendlyTargets)
public func Process(ctx: EffectScriptContext, filterCtx: EffectSingleFilterScriptContext) -> Bool {
  let target: wref<GameObject> = EffectSingleFilterScriptContext.GetEntity(filterCtx) as GameObject;
  let targetAsWeakspot: ref<WeakspotObject> = target as WeakspotObject;
  if IsDefined(targetAsWeakspot) {
    target = targetAsWeakspot.GetOwner();
  }
  let instigator: wref<GameObject> = EffectScriptContext.GetInstigator(ctx) as GameObject;
  if IsDefined(instigator) && instigator.IsPlayer() {
    let npc: ref<NPCPuppet> = target as NPCPuppet;
    if IsDefined(npc) && EdgerunnersMortalitySystem.IsFriendlyFireAllowedOnNpc(npc) {
      return true;
    }
  }
  if Equals(GameObject.GetAttitudeBetween(target, instigator), EAIAttitude.AIA_Friendly) {
    return false;
  }
  return true;
}

@wrapMethod(DamageSystem)
private func SendDamageEvents(hitEvent: ref<gameHitEvent>, const resourcesLost: script_ref<array<SDamageDealt>>) -> Void {
  wrappedMethod(hitEvent, resourcesLost);

  if IsDefined(hitEvent) && IsDefined(hitEvent.attackData) && IsDefined(hitEvent.target) {
    let instigator: wref<GameObject> = hitEvent.attackData.GetInstigator();
    let targetPuppet: ref<NPCPuppet> = hitEvent.target as NPCPuppet;
    if IsDefined(instigator) && instigator.IsPlayer() && IsDefined(targetPuppet) {
      EdgerunnersMortalitySystem.TryRecordSmasherEngagement(targetPuppet);
      let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(targetPuppet.GetGame());
      if IsDefined(encSys) {
        encSys.OnConstructionSiteMemberDamagedByPlayer(targetPuppet);
        encSys.OnAllFoodsRebeccaDamagedByPlayer(targetPuppet);
        encSys.OnLucyApartmentDamagedByPlayer(targetPuppet);
        encSys.OnMaineMaxTacDamagedByPlayer(targetPuppet);
      }
    }
  }
}

@wrapMethod(DamageSystem)
private func PreProcess(hitEvent: ref<gameHitEvent>, cache: ref<CacheData>) -> Bool {
  if IsDefined(hitEvent) && IsDefined(hitEvent.target) {
    let preTargetPuppet: ref<NPCPuppet> = hitEvent.target as NPCPuppet;
    if IsDefined(preTargetPuppet) {
      let preGi: GameInstance = preTargetPuppet.GetGame();
      let encSysPre: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(preGi);
      if IsDefined(encSysPre) && encSysPre.IsTrackedFaradayEntity(preTargetPuppet.GetEntityID()) {
        let fInst: wref<GameObject> = IsDefined(hitEvent.attackData) ? hitEvent.attackData.GetInstigator() : null;
        if !IsDefined(fInst) || !fInst.IsPlayer() {
          return false;
        }
      }
      let preRecID: TweakDBID = preTargetPuppet.GetRecordID();
      if EdgerunnersMortalitySystem.IsMortalRomanceNpc(preTargetPuppet) {
        if EdgerunnersMortalitySystem.IsRomanceNpcProtected(preTargetPuppet) {
          return false;
        }
        EdgerunnersMortalitySystem.TryStripGodModeForPuppet(preTargetPuppet);
      } else if EdgerunnersMortalitySystem.IsNonFistFightOzobRecord(preRecID)
        && EdgerunnersMortalitySystem.IsMortalRomancesDisabledStatic(preGi) {
        return false;
      } else if EdgerunnersMortalitySystem.IsVendorRecord(preTargetPuppet) {
        if EdgerunnersMortalitySystem.IsMortalVendorsDisabledStatic(preGi) {
          return false;
        }
        EdgerunnersMortalitySystem.TryStripGodModeForPuppet(preTargetPuppet);
      } else if EdgerunnersMortalitySystem.IsMortalRomancesDisabledStatic(preGi) {
        let preMortSys: ref<EdgerunnersMortalitySystem> = EdgerunnersMortalitySystem.GetInstance(preGi);
        if IsDefined(preMortSys) {
          let preAllyIdx: Int32 = preMortSys.GetMortalAllyIndexForPuppet(preTargetPuppet);
          if preAllyIdx == EnumInt(EdgerunnersAllyId.Panam) || preAllyIdx == EnumInt(EdgerunnersAllyId.Mitch) {
            return false;
          }
        }
      }
    }
    let preTargetVeh: ref<VehicleObject> = hitEvent.target as VehicleObject;
    if IsDefined(preTargetVeh) {
      let encSysVeh: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(preTargetVeh.GetGame());
      if IsDefined(encSysVeh) && encSysVeh.IsTrackedTraumaAvObject(preTargetVeh) {
        let vInst: wref<GameObject> = IsDefined(hitEvent.attackData) ? hitEvent.attackData.GetInstigator() : null;
        if !IsDefined(vInst) || !vInst.IsPlayer() {
          return false;
        }
      }
    }
  }
  let shouldContinue: Bool = wrappedMethod(hitEvent, cache);
  if !shouldContinue || !IsDefined(hitEvent) || !IsDefined(hitEvent.attackData) || !IsDefined(hitEvent.target) {
    return shouldContinue;
  }

  let targetPuppet: ref<NPCPuppet> = hitEvent.target as NPCPuppet;
  if IsDefined(targetPuppet) {
    let gi: GameInstance = targetPuppet.GetGame();
    let mortSys: ref<EdgerunnersMortalitySystem> = EdgerunnersMortalitySystem.GetInstance(gi);
    if IsDefined(mortSys) && mortSys.IsDavidPuppet(targetPuppet) && mortSys.IsDavidClampActive() {
      let clampPercent: Float = EdgerunnersConfig.DavidRescueHealthClampRatio() * 100.0;
      if hitEvent.attackData.GetMinimumHealthPercent() < clampPercent {
        hitEvent.attackData.SetMinimumHealthPercent(clampPercent);
      }
    }
    let instigator: wref<GameObject> = hitEvent.attackData.GetInstigator();
    if IsDefined(instigator)
      && EdgerunnersEncounterSystem.IsTrackedLucyApartmentNetWatchEntity(gi, instigator.GetEntityID())
      && IsDefined(mortSys)
      && mortSys.IsLucyPuppet(targetPuppet) {
      let lucyMinPct: Float = EdgerunnersConfig.LucyApartmentLucyMinHpPctVsNetWatch();
      if hitEvent.attackData.GetMinimumHealthPercent() < lucyMinPct {
        hitEvent.attackData.SetMinimumHealthPercent(lucyMinPct);
      }
    }
    if EdgerunnersEncounterSystem.IsTrackedH10BoxingBotEntity(gi, targetPuppet.GetEntityID()) {
      if hitEvent.attackData.GetMinimumHealthPercent() < 5.0 {
        hitEvent.attackData.SetMinimumHealthPercent(5.0);
      }
    }
  } else {
    let targetPlayer: ref<PlayerPuppet> = hitEvent.target as PlayerPuppet;
    let instigatorBot: wref<GameObject> = hitEvent.attackData.GetInstigator();
    if IsDefined(targetPlayer) && IsDefined(instigatorBot)
      && EdgerunnersEncounterSystem.IsTrackedH10BoxingBotEntity(targetPlayer.GetGame(), instigatorBot.GetEntityID()) {
      if hitEvent.attackData.GetMinimumHealthPercent() < 15.0 {
        hitEvent.attackData.SetMinimumHealthPercent(15.0);
      }
    }
  }

  return shouldContinue;
}

@wrapMethod(DamageSystem)
private func CalculateGlobalModifiers(hitEvent: ref<gameHitEvent>, cache: ref<CacheData>) -> Void {
  wrappedMethod(hitEvent, cache);
  if !IsDefined(hitEvent) || !IsDefined(hitEvent.attackData) || !IsDefined(hitEvent.attackComputed) || !IsDefined(hitEvent.target) {
    return;
  }
  let instigator: wref<GameObject> = hitEvent.attackData.GetInstigator();
  if !IsDefined(instigator) {
    return;
  }
  let gi: GameInstance = hitEvent.target.GetGame();
  let mortSys: ref<EdgerunnersMortalitySystem> = EdgerunnersMortalitySystem.GetInstance(gi);
  if !IsDefined(mortSys) {
    return;
  }
  let instigatorNpc: ref<NPCPuppet> = instigator as NPCPuppet;
  if IsDefined(instigatorNpc) {
    if mortSys.IsHostileMainePuppet(instigatorNpc) {
      hitEvent.attackComputed.MultAttackValue(EdgerunnersConfig.MainePsychoDamageMultiplier());
    }
    let mikoshiDmgMult: Float = EdgerunnersEncounterSystem.GetMikoshiGuardDamageMultiplier(gi, instigatorNpc.GetEntityID());
    if mikoshiDmgMult > 1.0 {
      hitEvent.attackComputed.MultAttackValue(mikoshiDmgMult);
    }
  }
  let targetPuppet: ref<NPCPuppet> = hitEvent.target as NPCPuppet;
  if !IsDefined(targetPuppet) {
    return;
  }
  if EdgerunnersEncounterSystem.IsTrackedLucyApartmentNetWatchEntity(gi, instigator.GetEntityID()) && mortSys.IsLucyPuppet(targetPuppet) {
    hitEvent.attackComputed.MultAttackValue(EdgerunnersConfig.LucyApartmentNetWatchDamageScaleVsLucy());
  }
}

// Prevent vanilla disarm/finisher/death-anim paths from double-dropping or breaking Rebecca's Guts.
@wrapMethod(ScriptedPuppet)
public static func DropItemFromSlot(obj: wref<GameObject>, slot: TweakDBID) -> Void {
  let npc: ref<NPCPuppet> = obj as NPCPuppet;
  if IsDefined(npc) && npc.GetRecordID() == EdgerunnersRecords.Rebecca() {
    return;
  }
  wrappedMethod(obj, slot);
}

@wrapMethod(ScriptedPuppet)
public static func DropWeaponFromSlot(obj: wref<GameObject>, slot: TweakDBID) -> Void {
  let npc: ref<NPCPuppet> = obj as NPCPuppet;
  if IsDefined(npc) && npc.GetRecordID() == EdgerunnersRecords.Rebecca() {
    return;
  }
  wrappedMethod(obj, slot);
}

// =============================================================================
// Quickhack Friendly-Fire Hooks (Strictly Gated on IsFriendlyFireAllowedOnNpc)
// =============================================================================

@wrapMethod(ScriptedPuppetPS)
public const func IsQuickHacksExposed() -> Bool {
  if wrappedMethod() {
    return true;
  }
  let ownerNpc: ref<NPCPuppet> = this.GetOwnerEntity() as NPCPuppet;
  if IsDefined(ownerNpc) && EdgerunnersMortalitySystem.IsFriendlyFireAllowedOnNpc(ownerNpc) {
    return true;
  }
  return false;
}

@wrapMethod(ScriptedPuppet)
public const func IsQuickHackAble() -> Bool {
  if wrappedMethod() {
    return true;
  }
  let selfObj: ref<GameObject> = GameInstance.FindEntityByID(this.GetGame(), this.GetEntityID()) as GameObject;
  let selfPuppet: ref<ScriptedPuppet> = selfObj as ScriptedPuppet;
  if IsDefined(selfPuppet) && EdgerunnersMortalitySystem.IsQuickHackAllowedOnFriendlyPuppet(selfPuppet) {
    return true;
  }
  return false;
}

@wrapMethod(HUDManager)
private func CanShowHintMessage() -> Bool {
  if wrappedMethod() {
    return true;
  }
  if IsDefined(this.m_currentTarget) && Equals(this.m_currentTarget.GetType(), HUDActorType.PUPPET) {
    let targetNpc: ref<NPCPuppet> = GameInstance.FindEntityByID(this.GetGameInstance(), this.m_currentTarget.GetEntityID()) as NPCPuppet;
    if IsDefined(targetNpc) && EdgerunnersMortalitySystem.IsFriendlyFireAllowedOnNpc(targetNpc) {
      return this.IsCyberdeckEquipped();
    }
  }
  return false;
}

@wrapMethod(NPCPuppet)
protected cb func OnNonStealthQuickHackVictimEvent(evt: ref<NonStealthQuickHackVictimEvent>) -> Bool {
  if EdgerunnersMortalitySystem.ShouldSuppressFriendlyQuickHackAlert(this) {
    return true;
  }
  return wrappedMethod(evt);
}

// Mirrors 2.51 damageSystem.script:1797-1872, bypassing ONLY the AIA_Friendly early-return
// when Friendly Fire is ON for a tracked friendly cast puppet so quickhack/weapon status effects apply.
@replaceMethod(DamageSystem)
private func ProcessStatusEffects(hitEvent: ref<gameHitEvent>) -> Void {
  let attackData: ref<AttackData> = hitEvent.attackData;
  let target: ref<GameObject> = hitEvent.target;
  if !IsDefined(attackData) || !IsDefined(target) {
    return;
  }
  let targetId: EntityID = target.GetEntityID();
  let targetPuppet: ref<ScriptedPuppet> = target as ScriptedPuppet;
  let statusEffectSystem: ref<StatusEffectSystem> = GameInstance.GetStatusEffectSystem(target.GetGame());
  let instigator: ref<GameObject> = attackData.GetInstigator();
  let hasInstigator: Bool = IsDefined(instigator);
  let instigatorIsPlayer: Bool = hasInstigator && instigator.IsPlayer();
  let hasPerkPurchased: Bool = hasInstigator && RPGManager.HasStatFlag(instigator, gamedataStatType.CanDoGrandFinaleWithMantisBlades);
  let playerJustLeaped: Bool = hasInstigator && StatusEffectSystem.ObjectHasStatusEffectWithTag(instigator, n"JustLeaped");
  let isMechanical: Bool = IsDefined(targetPuppet) && targetPuppet.IsMechanical();
  let isExo: Bool = IsDefined(targetPuppet) && AIActionHelper.CheckAbility(targetPuppet, TweakDBInterface.GetGameplayAbilityRecord(t"Ability.IsExo"));

  if (attackData.WasBlocked() || (!instigatorIsPlayer && attackData.WasDeflectedAny())) || attackData.HasFlag(hitFlag.FriendlyFireIgnored) {
    return;
  }
  if GameObject.IsVehicle(hitEvent.target) && !this.ShouldProcessStatusEffectsOnVehicleDriver(hitEvent, targetId) {
    return;
  }
  let statusEffectTargetNpc: ref<NPCPuppet> = target as NPCPuppet;
  if IsDefined(statusEffectTargetNpc) && EdgerunnersMortalitySystem.IsMortalRomanceNpc(statusEffectTargetNpc) {
    if EdgerunnersMortalitySystem.IsRomanceNpcProtected(statusEffectTargetNpc) {
      return;
    }
    EdgerunnersMortalitySystem.TryStripGodModeForPuppet(statusEffectTargetNpc);
  }
  if !target.IsPlayer() && instigatorIsPlayer && Equals(GameObject.GetAttitudeTowards(target, instigator), EAIAttitude.AIA_Friendly) {
    let targetNpc: ref<NPCPuppet> = target as NPCPuppet;
    if !IsDefined(targetNpc) || !EdgerunnersMortalitySystem.IsFriendlyFireAllowedOnNpc(targetNpc) {
      return;
    }
  }

  let instigatorTdbId: TweakDBID = hasInstigator ? GameObject.GetTDBID(instigator) : t"";
  let instigatorEntityId: EntityID;
  if hasInstigator {
    instigatorEntityId = instigator.GetEntityID();
  }

  let instantEffects: array<SHitStatusEffect> = hitEvent.attackData.GetStatusEffects();
  let i: Int32 = 0;
  while i < ArraySize(instantEffects) {
    let statusEffectID: TweakDBID = instantEffects[i].id;
    if !this.IsImmune(target, statusEffectID, attackData) {
      statusEffectSystem.ApplyStatusEffect(targetId, statusEffectID, instigatorTdbId, instigatorEntityId, Cast<Uint32>(instantEffects[i].stacks), hitEvent.hitDirection);
    }
    i += 1;
  }

  let effectDamages: array<wref<StatusEffectAttackData_Record>>;
  attackData.GetAttackDefinition().GetRecord().StatusEffects(effectDamages);
  i = 0;
  while i < ArraySize(effectDamages) {
    let statusEffectID2: TweakDBID = effectDamages[i].StatusEffect().GetID();
    if !this.IsImmune(target, statusEffectID2, attackData) {
      if effectDamages[i].ApplyImmediately() {
        statusEffectSystem.ApplyStatusEffect(targetId, statusEffectID2, instigatorTdbId, instigatorEntityId, 1u, hitEvent.hitDirection);
      } else {
        StatPoolsManager.ApplyStatusEffectDamage(hitEvent, effectDamages[i].ResistPool(), statusEffectID2);
      }
    }
    i += 1;
  }

  if instigatorIsPlayer && statusEffectSystem.HasStatusEffectWithTag(targetId, n"GagOpportunity") {
    statusEffectSystem.RemoveStatusEffect(targetId, t"BaseStatusEffect.GagOpportunity");
    statusEffectSystem.ApplyStatusEffect(targetId, t"BaseStatusEffect.Gag");
  }
  if !target.IsPlayer() && instigatorIsPlayer && hasPerkPurchased && playerJustLeaped && !isMechanical && !isExo {
    StatusEffectHelper.ApplyStatusEffect(target, t"BaseStatusEffect.MantisBladesRelicDismemberment");
  }
  this.ProcessStatusEffectApplicationStats(hitEvent);
}

// Disables NCPD prevention de-aggro at 0 wanted stars for our spawned wave enemies, apartment raid MaxTac, and tracked cast puppets.
@wrapMethod(ScriptedPuppet)
public const func IsPrevention() -> Bool {
  let gi: GameInstance = this.GetGame();
  let entID: EntityID = this.GetEntityID();
  let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
  if IsDefined(encSys) && encSys.IsAnyNonPreventionTrackedEntity(entID) {
    return false;
  }
  let castSys: ref<EdgerunnersCastSystem> = EdgerunnersCastSystem.GetInstance(gi);
  if IsDefined(castSys) && castSys.IsCastMappinEntity(entID) {
    return false;
  }
  let selfNpc: ref<NPCPuppet> = this as NPCPuppet;
  if IsDefined(selfNpc)
    && EdgerunnersMortalitySystem.IsMortalRomanceNpc(selfNpc)
    && !EdgerunnersMortalitySystem.IsRomanceNpcProtected(selfNpc) {
    return false;
  }
  return wrappedMethod();
}

// Rebalances threat weights on tracked Corpo Plaza Smasher and Badlands wave enemies so they
// actively pressure allies & V dynamically.
@wrapMethod(AIActionTarget)
public static func UpdateThreatsValue(puppet: ref<NPCPuppet>, newTargetObject: ref<GameObject>, timeSinceTargetChange: Float) -> Void {
  wrappedMethod(puppet, newTargetObject, timeSinceTargetChange);
  EdgerunnersMortalitySystem.RebalanceSmasherThreats(puppet);
  EdgerunnersMortalitySystem.RebalanceWaveEnemyThreats(puppet);
}

// =============================================================================
// V's Apartment & Vendor Shop Safe-Zone Bypass, No Wanted-Level Wipe & Zero-Star Raid Guards
// =============================================================================

@wrapMethod(PlayerPuppet)
public func OnZoneFactChanged(val: Int32) -> Void {
  let gi: GameInstance = this.GetGame();
  let encSysZone: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
  if IsDefined(encSysZone) {
    encSysZone.InvalidateSafeZoneBypassCache();
  }
  if EdgerunnersEncounterSystem.IsPlayerInSafeZoneBypassArea(gi, this)
    && Equals(this.GetCurrentZoneType(val), gameCityAreaType.SafeZone) {
    if !EdgerunnersEncounterSystem.IsPlayerInAnyApartment(gi, this) {
      if IsDefined(encSysZone) {
        encSysZone.SetVendorShopBypassActive(true);
      }
    }
    this.OnExitSafeZone();
    this.OnEnterPublicZone();
    EdgerunnersEncounterSystem.ClearSafeZoneRestrictions(gi, this);
    if IsDefined(encSysZone) {
      encSysZone.RefreshSafeZoneBypassCache(gi, this);
    }
    return;
  }
  wrappedMethod(val);
}

@wrapMethod(PlayerPuppet)
private func OnEnterSafeZone() -> Void {
  let gi: GameInstance = this.GetGame();
  let encSysSafe: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
  if IsDefined(encSysSafe) {
    encSysSafe.InvalidateSafeZoneBypassCache();
  }
  if EdgerunnersEncounterSystem.IsPlayerInSafeZoneBypassArea(gi, this) {
    if !EdgerunnersEncounterSystem.IsPlayerInAnyApartment(gi, this) {
      if IsDefined(encSysSafe) {
        encSysSafe.SetVendorShopBypassActive(true);
      }
    }
    this.OnExitSafeZone();
    this.OnEnterPublicZone();
    EdgerunnersEncounterSystem.ClearSafeZoneRestrictions(gi, this);
    if IsDefined(encSysSafe) {
      encSysSafe.RefreshSafeZoneBypassCache(gi, this);
    }
    return;
  }
  wrappedMethod();
}

@wrapMethod(PlayerPuppet)
protected cb func OnStatusEffectApplied(evt: ref<ApplyStatusEffectEvent>) -> Bool {
  let result: Bool = wrappedMethod(evt);
  if IsDefined(evt) && IsDefined(evt.staticData) {
    let rec: ref<StatusEffect_Record> = evt.staticData;
    let effID: TweakDBID = rec.GetID();
    let gi: GameInstance = this.GetGame();
    let isExact: Bool = effID == t"GameplayRestriction.NoCombat" || effID == t"GameplayRestriction.NoWeapons";
    let isTaggedBlock: Bool = rec.GameplayTagsContains(n"GameplayRestriction")
      && (rec.GameplayTagsContains(n"NoWeapons")
        || rec.GameplayTagsContains(n"NoCombat")
        || rec.GameplayTagsContains(n"Fists")
        || rec.GameplayTagsContains(n"Melee"));
    if (isExact || isTaggedBlock)
      && effID != t"BaseStatusEffect.Braindance"
      && effID != t"BaseStatusEffect.CyberspacePresence"
      && !rec.GameplayTagsContains(n"Berserk")
      && !rec.GameplayTagsContains(n"VehicleScene")
      && !VehicleComponent.IsMountedToVehicle(gi, this)
      && !EdgerunnersEncounterSystem.IsModWeaponLockoutActive(gi)
      && EdgerunnersEncounterSystem.IsPlayerInSafeZoneBypassArea(gi, this) {
      StatusEffectHelper.RemoveStatusEffect(this, effID, 999u);
      FTLog(s"[Edgerunners2076:WeaponUnlock] OnStatusEffectApplied stripped \(TDBID.ToStringDEBUG(effID)) in safe-zone bypass.");
    }
  }
  return result;
}

@wrapMethod(EquipmentSystemPlayerData)
public func CheckWeaponAgainstGameplayRestrictions(weaponItem: ItemID, opt suppressDriverWarnings: Bool, opt isLeftWeapon: Bool) -> Bool {
  let canBypass: Bool = false;
  let gi: GameInstance;
  if IsDefined(this.m_owner) {
    gi = this.m_owner.GetGame();
    let inBypass: Bool = EdgerunnersEncounterSystem.IsPlayerInSafeZoneBypassAreaCached(gi, this.m_owner);
    let lockout: Bool = EdgerunnersEncounterSystem.IsModWeaponLockoutActive(gi);
    let mounted: Bool = VehicleComponent.IsMountedToVehicle(gi, this.m_owner);
    let hasBerserk: Bool = StatusEffectSystem.ObjectHasStatusEffectWithTag(this.m_owner, n"Berserk");
    let hasProtectedScene: Bool = StatusEffectSystem.ObjectHasStatusEffect(this.m_owner, t"BaseStatusEffect.Braindance")
      || StatusEffectSystem.ObjectHasStatusEffect(this.m_owner, t"BaseStatusEffect.CyberspacePresence")
      || StatusEffectSystem.ObjectHasStatusEffectWithTag(this.m_owner, n"VehicleScene");
    canBypass = inBypass && !lockout && !mounted && !hasBerserk && !hasProtectedScene;
    if canBypass {
      EdgerunnersMortalitySystem.SweepWeaponBlockingRestrictions(gi, this.m_owner, "CheckWeapon");
    }
  }
  let allowed: Bool = wrappedMethod(weaponItem, suppressDriverWarnings, isLeftWeapon);
  if !allowed && IsDefined(this.m_owner) {
    let itemRecStr: String = TDBID.ToStringDEBUG(ItemID.GetTDBID(weaponItem));
    EdgerunnersMortalitySystem.LogActivePlayerStatusEffects(gi, this.m_owner, s"CheckWeaponBlocked(\(itemRecStr))");
    if canBypass && !isLeftWeapon {
      return true;
    }
  }
  return allowed;
}

@wrapMethod(UpperBodyEventsTransition)
protected func QueueActionBlocked(scriptInterface: ref<StateGameScriptInterface>) -> Void {
  if IsDefined(scriptInterface) && IsDefined(scriptInterface.executionOwner) {
    let owner: ref<GameObject> = scriptInterface.executionOwner;
    let gi: GameInstance = owner.GetGame();
    if EdgerunnersEncounterSystem.IsPlayerInSafeZoneBypassAreaCached(gi, owner) {
      EdgerunnersMortalitySystem.LogActivePlayerStatusEffects(gi, owner, "QueueActionBlocked");
      if !EdgerunnersEncounterSystem.IsModWeaponLockoutActive(gi)
        && !VehicleComponent.IsMountedToVehicle(gi, owner)
        && !StatusEffectSystem.ObjectHasStatusEffectWithTag(owner, n"Berserk")
        && !StatusEffectSystem.ObjectHasStatusEffect(owner, t"BaseStatusEffect.Braindance")
        && !StatusEffectSystem.ObjectHasStatusEffect(owner, t"BaseStatusEffect.CyberspacePresence")
        && !StatusEffectSystem.ObjectHasStatusEffectWithTag(owner, n"VehicleScene") {
        EdgerunnersMortalitySystem.SweepWeaponBlockingRestrictions(gi, owner, "QueueActionBlocked");
        return;
      }
    }
  }
  wrappedMethod(scriptInterface);
}

// =============================================================================
// PSM DefaultTransition Safe-Zone & Weapon-Draw Bypass Hooks (O(1) Cached)
// =============================================================================

@wrapMethod(DefaultTransition)
protected const func IsNoCombatActionsForced(const scriptInterface: ref<StateGameScriptInterface>) -> Bool {
  if IsDefined(scriptInterface) && IsDefined(scriptInterface.executionOwner) {
    let owner: ref<GameObject> = scriptInterface.executionOwner;
    let gi: GameInstance = owner.GetGame();
    if EdgerunnersEncounterSystem.IsPlayerInSafeZoneBypassAreaCached(gi, owner)
      && !EdgerunnersEncounterSystem.IsModWeaponLockoutActive(gi) {
      if StatusEffectSystem.ObjectHasStatusEffect(owner, t"BaseStatusEffect.Braindance")
        || StatusEffectSystem.ObjectHasStatusEffect(owner, t"BaseStatusEffect.CyberspacePresence")
        || StatusEffectSystem.ObjectHasStatusEffectWithTag(owner, n"VehicleScene") {
        return wrappedMethod(scriptInterface);
      }
      return false;
    }
  }
  return wrappedMethod(scriptInterface);
}

@wrapMethod(WeaponReadyListenerTransition)
protected func UpdateWeaponReadyListenerReturnValue() -> Void {
  wrappedMethod();
  if !this.m_beingCreated && !this.m_weaponReadyListenerReturnValue && IsDefined(this.m_executionOwner) {
    let hasNonSafeBlocker: Bool = (this.m_isVaulting && !this.m_canWeaponShootWhileVaulting)
      || (this.m_isDodging && !this.m_canShootWhileDodging)
      || this.m_hasStatusEffectVehicleScene
      || this.m_hasStunnedStatusEffect
      || this.m_isInTakedown
      || this.m_isUsingCombatGadget
      || this.m_hasJamStatusEffect
      || (!this.m_canWeaponShootWhileSliding && this.m_isSliding);
    if !hasNonSafeBlocker {
      let gi: GameInstance = this.m_executionOwner.GetGame();
      let playerPuppet: ref<PlayerPuppet> = this.m_executionOwner as PlayerPuppet;
      if IsDefined(playerPuppet)
        && PlayerPuppet.GetSceneTier(playerPuppet) <= 2
        && EdgerunnersEncounterSystem.IsPlayerInSafeZoneBypassAreaCached(gi, this.m_executionOwner)
        && !EdgerunnersEncounterSystem.IsModWeaponLockoutActive(gi)
        && !StatusEffectSystem.ObjectHasStatusEffect(this.m_executionOwner, t"BaseStatusEffect.Braindance")
        && !StatusEffectSystem.ObjectHasStatusEffect(this.m_executionOwner, t"BaseStatusEffect.CyberspacePresence") {
        this.m_weaponReadyListenerReturnValue = true;
      }
    }
  }
}

@wrapMethod(DefaultTransition)
protected const func IsInSafeSceneTier(const scriptInterface: ref<StateGameScriptInterface>) -> Bool {
  if IsDefined(scriptInterface) && IsDefined(scriptInterface.executionOwner) {
    let owner: ref<GameObject> = scriptInterface.executionOwner;
    let gi: GameInstance = owner.GetGame();
    let playerPuppet: ref<PlayerPuppet> = owner as PlayerPuppet;
    if IsDefined(playerPuppet)
      && PlayerPuppet.GetSceneTier(playerPuppet) <= 2
      && EdgerunnersEncounterSystem.IsPlayerInSafeZoneBypassAreaCached(gi, owner)
      && !EdgerunnersEncounterSystem.IsModWeaponLockoutActive(gi)
      && !StatusEffectSystem.ObjectHasStatusEffect(owner, t"BaseStatusEffect.Braindance")
      && !StatusEffectSystem.ObjectHasStatusEffect(owner, t"BaseStatusEffect.CyberspacePresence")
      && !StatusEffectSystem.ObjectHasStatusEffectWithTag(owner, n"VehicleScene") {
      return false;
    }
  }
  return wrappedMethod(scriptInterface);
}

@wrapMethod(DefaultTransition)
public const func IsEmptyHandsForced(const stateContext: ref<StateContext>, const scriptInterface: ref<StateGameScriptInterface>) -> Bool {
  if IsDefined(scriptInterface) && IsDefined(scriptInterface.executionOwner) {
    let owner: ref<GameObject> = scriptInterface.executionOwner;
    let gi: GameInstance = owner.GetGame();
    if EdgerunnersEncounterSystem.IsPlayerInSafeZoneBypassAreaCached(gi, owner)
      && !EdgerunnersEncounterSystem.IsModWeaponLockoutActive(gi)
      && !this.IsNoCombatActionsForced(scriptInterface) {
      return false;
    }
  }
  return wrappedMethod(stateContext, scriptInterface);
}

@wrapMethod(DefaultTransition)
public const func IsSafeStateForced(const stateContext: ref<StateContext>, const scriptInterface: ref<StateGameScriptInterface>) -> Bool {
  if IsDefined(scriptInterface) && IsDefined(scriptInterface.executionOwner) {
    let owner: ref<GameObject> = scriptInterface.executionOwner;
    let gi: GameInstance = owner.GetGame();
    if EdgerunnersEncounterSystem.IsPlayerInSafeZoneBypassAreaCached(gi, owner)
      && !EdgerunnersEncounterSystem.IsModWeaponLockoutActive(gi) {
      return false;
    }
  }
  return wrappedMethod(stateContext, scriptInterface);
}

@wrapMethod(DefaultTransition)
protected const func IsInSafeZone(const scriptInterface: ref<StateGameScriptInterface>) -> Bool {
  if IsDefined(scriptInterface) && IsDefined(scriptInterface.executionOwner) {
    let owner: ref<GameObject> = scriptInterface.executionOwner;
    let gi: GameInstance = owner.GetGame();
    if EdgerunnersEncounterSystem.IsPlayerInSafeZoneBypassAreaCached(gi, owner)
      && !EdgerunnersEncounterSystem.IsModWeaponLockoutActive(gi) {
      return false;
    }
  }
  return wrappedMethod(scriptInterface);
}

@wrapMethod(DefaultTransition)
protected const func ShouldIgnoreWeaponSafe(const scriptInterface: ref<StateGameScriptInterface>) -> Bool {
  if IsDefined(scriptInterface) && IsDefined(scriptInterface.executionOwner) {
    let owner: ref<GameObject> = scriptInterface.executionOwner;
    let gi: GameInstance = owner.GetGame();
    if EdgerunnersEncounterSystem.IsPlayerInSafeZoneBypassAreaCached(gi, owner)
      && !EdgerunnersEncounterSystem.IsModWeaponLockoutActive(gi) {
      return true;
    }
  }
  return wrappedMethod(scriptInterface);
}

@wrapMethod(PreventionSystem)
private func StartSecurityAreaResetRequest(opt resetDelay: Float) -> Void {
  if EdgerunnersEncounterSystem.IsLocalPlayerInAnyApartment(this.GetGameInstance()) {
    return;
  }
  wrappedMethod(resetDelay);
}

@wrapMethod(PreventionSystem)
private func OnSecurityAreaResetRequest(request: ref<SecurityAreaResetRequest>) -> Void {
  if EdgerunnersEncounterSystem.IsLocalPlayerInAnyApartment(this.GetGameInstance()) {
    this.m_securityAreaResetCheck = false;
    return;
  }
  wrappedMethod(request);
}

@wrapMethod(PreventionSystem)
protected func OnPreventionSecurityAreaRequest(request: ref<PreventionSecurityAreaRequest>) -> Void {
  if IsDefined(request) && request.playerIsIn
    && EdgerunnersEncounterSystem.IsLocalPlayerInAnyApartment(this.GetGameInstance()) {
    return;
  }
  wrappedMethod(request);
}

@wrapMethod(PreventionSystem)
private func OnPreventionForceDeescalateRequest(evt: ref<PreventionForceDeescalateRequest>) -> Void {
  if EdgerunnersEncounterSystem.IsLocalPlayerInAnyApartment(this.GetGameInstance()) {
    let info: String = IsDefined(evt) ? evt.telemetryInfo : "";
    let infoLower: String = StrLower(info);
    if Equals(info, "QuestPreventionTriggerForceDeescalation")
      || Equals(info, "")
      || StrContains(infoLower, "safe")
      || StrContains(infoLower, "area")
      || StrContains(infoLower, "quest") {
      return;
    }
  }
  wrappedMethod(evt);
}

@wrapMethod(PreventionSystem)
private func UpdatePreventionFreeAreas(isPlayerInFreeArea: Bool) -> Void {
  if isPlayerInFreeArea && EdgerunnersEncounterSystem.IsLocalPlayerInAnyApartment(this.GetGameInstance()) {
    return;
  }
  wrappedMethod(isPlayerInFreeArea);
}

@wrapMethod(PreventionSystem)
protected func OnTryResetPreventionFreeArea(request: ref<TryResetPreventionFreeArea>) -> Void {
  if EdgerunnersEncounterSystem.IsLocalPlayerInAnyApartment(this.GetGameInstance()) {
    this.m_freeAreaResetDelayID = GetInvalidDelayID();
    return;
  }
  wrappedMethod(request);
}

@wrapMethod(PreventionSystem)
private func execInstructionSafe(heatChangeReason: String) -> Void {
  if EdgerunnersEncounterSystem.IsLocalPlayerInAnyApartment(this.GetGameInstance()) {
    if Equals(heatChangeReason, "SecurityAreaReset")
      || Equals(heatChangeReason, "QuestPreventionTriggerForceDeescalation") {
      return;
    }
  }
  wrappedMethod(heatChangeReason);
}

@wrapMethod(PreventionSystem)
protected func OnCombatStartedRequest(request: ref<PreventionCombatStartedRequest>) -> Void {
  if IsDefined(request) && IsDefined(request.requester) {
    let giPrev: GameInstance = this.GetGameInstance();
    let reqID: EntityID = request.requester.GetEntityID();
    if EdgerunnersEncounterSystem.IsTrackedAptMaxTacEntity(giPrev, reqID)
      || EdgerunnersEncounterSystem.IsTrackedH10BoxingBotEntity(giPrev, reqID)
      || EdgerunnersEncounterSystem.IsTrackedFaradayOrEscortEntity(giPrev, reqID) {
      return;
    }
  }
  wrappedMethod(request);
}

// Allows vanilla BaseStatusEffect.ForceKill to kill all mounted passengers in our tracked Corpo Plaza
// getaway SUV, then notifies EdgerunnersEncounterSystem so unmounted living survivors jog on foot.
@wrapMethod(VehicleComponent)
protected func KillPassengers(instigator: wref<GameObject>) -> Void {
  wrappedMethod(instigator);
  let veh: ref<VehicleObject> = this.GetVehicle();
  if IsDefined(veh) {
    let gi: GameInstance = veh.GetGame();
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
    if IsDefined(encSys) {
      let vehID: EntityID = veh.GetEntityID();
      if encSys.IsTrackedGetawaySuv(vehID) {
        encSys.OnGetawaySuvDestroyed();
      } else if encSys.IsTrackedReunionSuv(vehID) {
        encSys.OnReunionSuvDestroyed();
      }
    }
  }
}

@wrapMethod(GameObject)
protected cb func OnGameAttached() -> Bool {
  let res: Bool = wrappedMethod();
  if !this.IsPlayer() && !this.IsPuppet() && !this.IsVehicle() {
    let pos: Vector4 = this.GetWorldPosition();
    let anchor: Vector4 = EdgerunnersConfig.H10DeskPillsAnchorPosition();
    if AbsF(pos.X - anchor.X) <= 0.6
      && AbsF(pos.Y - anchor.Y) <= 0.6
      && AbsF(pos.Z - anchor.Z) <= 0.6
      && Vector4.Distance(pos, anchor) <= 0.5
      && IsDefined(this.FindComponentByName(n"Mesh8120")) {
      let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(this.GetGame());
      if IsDefined(encSys) {
        let req: ref<EdgerunnersH10PillBottleAttachedRequest> = new EdgerunnersH10PillBottleAttachedRequest();
        req.obj = this;
        encSys.QueueRequest(req);
      }
    }
  }
  return res;
}

@wrapMethod(VehicleObject)
protected cb func OnGameAttached() -> Bool {
  let res: Bool = wrappedMethod();
  if this.GetRecordID() == t"Vehicle.Edgerunners2076_TraumaAV" {
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(this.GetGame());
    if IsDefined(encSys) {
      let req: ref<EdgerunnersTraumaAvAttachedRequest> = new EdgerunnersTraumaAvAttachedRequest();
      req.av = this;
      encSys.QueueRequest(req);
    }
  }
  return res;
}

@wrapMethod(VehicleObject)
protected cb func OnHit(evt: ref<gameHitEvent>) -> Bool {
  let res: Bool = wrappedMethod(evt);
  let gi: GameInstance = this.GetGame();
  let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
  if IsDefined(encSys) && encSys.IsTrackedTraumaAvObject(this) {
    let inst: wref<GameObject> = (IsDefined(evt) && IsDefined(evt.attackData)) ? evt.attackData.GetInstigator() : null;
    if IsDefined(inst) && inst.IsPlayer() {
      let dmg: Float = IsDefined(evt.attackComputed) ? evt.attackComputed.GetTotalAttackValue(gamedataStatPoolType.Health) : 0.0;
      dmg = ClampF(dmg, 45.0, 600.0);
      encSys.ApplyTraumaAvPlayerDamage(dmg, inst);
    }
  }
  return res;
}

@wrapMethod(VehicleComponent)
protected cb func OnExplodeEvent(evt: ref<VehicleExplodeEvent>) -> Bool {
  let veh: ref<VehicleObject> = this.GetVehicle();
  if IsDefined(veh) {
    let gi: GameInstance = veh.GetGame();
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
    if IsDefined(encSys) && encSys.IsTrackedTraumaAvObject(veh) {
      encSys.DetonateTraumaAv(GetPlayer(gi));
    }
  }
  return wrappedMethod(evt);
}

@wrapMethod(VehicleComponent)
protected cb func OnDeath(evt: ref<gameDeathEvent>) -> Bool {
  let veh: ref<VehicleObject> = this.GetVehicle();
  if IsDefined(veh) {
    let gi: GameInstance = veh.GetGame();
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
    if IsDefined(encSys) && encSys.IsTrackedTraumaAvObject(veh) {
      encSys.DetonateTraumaAv(GetPlayer(gi));
    }
  }
  return wrappedMethod(evt);
}

@wrapMethod(VehicleComponentPS)
protected func GetQuickHackActions(out outActions: array<ref<DeviceAction>>, const context: script_ref<GetActionsContext>) -> Void {
  let ownerVeh: ref<VehicleObject> = this.GetOwnerEntity();
  if IsDefined(ownerVeh) && !this.GetIsDestroyed() {
    let gi: GameInstance = ownerVeh.GetGame();
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
    if IsDefined(encSys) && encSys.IsTrackedTraumaAvObject(ownerVeh) {
      this.ExposeQuickHacks(true);
      let player: ref<GameObject> = GetPlayer(gi);
      let brakeAct: ref<ScriptableDeviceAction> = this.ActionVehicleOverrideForceBrakes();
      brakeAct.SetObjectActionID(t"DeviceAction.VehicleForceBrakesClassHack");
      brakeAct.SetExecutor(player);
      brakeAct.SetDurationValue(1.5);
      ArrayPush(outActions, brakeAct);

      let expAct: ref<ScriptableDeviceAction> = this.ActionVehicleOverrideExplode();
      expAct.SetObjectActionID(t"DeviceAction.VehicleExplodeClassHack");
      expAct.SetExecutor(player);
      expAct.SetDurationValue(expAct.GetDurationTime());
      ArrayPush(outActions, expAct);

      this.FinalizeGetQuickHackActions(outActions, context);
      brakeAct.SetActive();
      expAct.SetActive();
      return;
    }
  }
  wrappedMethod(outActions, context);
}

@wrapMethod(VehicleComponentPS)
protected func OnVehicleOverrideForceBrakes(evt: ref<VehicleOverrideForceBrakes>) -> EntityNotificationType {
  let ownerVeh: ref<VehicleObject> = this.GetOwnerEntity();
  if IsDefined(ownerVeh) {
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(ownerVeh.GetGame());
    if IsDefined(encSys) && encSys.IsTrackedTraumaAvObject(ownerVeh) {
      encSys.ApplyTraumaAvBrakeStall();
      return EntityNotificationType.DoNotNotifyEntity;
    }
  }
  return wrappedMethod(evt);
}

@wrapMethod(VehicleComponentPS)
protected func OnVehicleOverrideExplode(evt: ref<VehicleOverrideExplode>) -> EntityNotificationType {
  let ownerVeh: ref<VehicleObject> = this.GetOwnerEntity();
  if IsDefined(ownerVeh) {
    let gi: GameInstance = ownerVeh.GetGame();
    let encSys: ref<EdgerunnersEncounterSystem> = EdgerunnersEncounterSystem.GetInstance(gi);
    if IsDefined(encSys) && encSys.IsTrackedTraumaAvObject(ownerVeh) {
      encSys.DetonateTraumaAv(GetPlayer(gi));
      return EntityNotificationType.DoNotNotifyEntity;
    }
  }
  return wrappedMethod(evt);
}
