# Cyberpunk 2077 2.51 — Vanilla Reference Handbook

Concise reference of verified Cyberpunk 2077 2.51 archive layouts, deconstructed vanilla quest/world slices, and proven REDscript engine API recipes used by Edgerunners 2076. For cross-repo Patch 2.51 REDscript, UI, audio, vehicle, and CET guardrails, also see [`../cp-devkit/docs/REDENGINE_251_QUIRKS.md`](../cp-devkit/docs/REDENGINE_251_QUIRKS.md).

> **Local Index Workflow**: Generate searchable local indexes (Night City POIs, NPCs, status/quickhacks, items/weapons/clothing/props, abilities/rigs, and mappins/vehicles/stats) into `tools/refs/vanilla_index/` (gitignored) with:
> `powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build_vanilla_index.ps1`

---

## 1. Vanilla 2.51 Source & Archive Map

| Logical Depot / Install Path | Contents & Modding Relevance |
| --- | --- |
| `<GameDir>/archive/pc/content/basegame_3_nightcity.archive` | Compiled Night City world data, including `base\worlds\03_night_city\_compiled\default\03_night_city.poimappins` (and `03_night_city.mappins`) plus `.streamingsector` files. **Note**: `.poimappins` lives here, NOT in `basegame_4_gamedata.archive`. |
| `<GameDir>/archive/pc/content/basegame_4_gamedata.archive` | `base\journal\cooked_journal.journal` (all vanilla quest/POI/contact journal paths), `.questphase`, `.community`, NCPD hustle definitions, and workspot assets. |
| `<GameDir>/archive/pc/ep1/ep1_2_gamedata.archive` | Phantom Liberty gameplay data (does not contain `.poimappins` or `cooked_journal.journal`). |
| `<GameDir>/tools/redmod/scripts/` | Official 2.51 REDscript sources as `.script` files (`mappins.script`, `timeSystem.script`, `damageSystem.script`) — authoritative class/method signatures. |
| `<GameDir>/tools/redmod/tweaks/base/gameplay/static_data/database/` | Base-game `.tweak` records (`characters/`, `items/`, `loot/`, `props/`, `status_effect/`, `object_actions/`, `gmpl_abilities/`, `mappins/`, `factions/`, `fasttravel/`, `vehicles/`, `attack/`, `effectors/`, `prereqs/`, `stats/`). Note the vanilla filename typo `prevenetion_system.tweak`. |
| `<GameDir>/tools/redmod/tweaks/ep1/gameplay/static_data/database/` | Phantom Liberty `.tweak` records (Dogtown NPCs, EP1 items/weapons/vehicles, Cerberus/EP1 status effects, EP1 actions). |

### WolvenKit.CLI 2-Step Inspection Pattern
- Ensure `.NET 10` x64 is visible via `DOTNET_ROOT` (`$env:LOCALAPPDATA\Microsoft\dotnet`) before invoking `tools\WolvenKit.Console\WolvenKit.CLI.exe`.
- Always unbundle into `$env:TEMP` (strictly read-only against `<GameDir>`):
  1. `WolvenKit.CLI.exe unbundle <ArchivePath> -o <TempExtractDir> -r "<regex>"`
  2. `WolvenKit.CLI.exe convert serialize <ExtractedFile> -o <TempJsonDir>` -> `<filename>.<ext>.json` (`Header` + `Data.RootChunk`).
- For large CR2W JSONs (such as `cooked_journal.journal.json`), use a streaming C# `StreamReader` parser (`Add-Type`) rather than Windows PowerShell 5.1 `ConvertFrom-Json`.

### Querying Generated Local Indexes (`tools/refs/vanilla_index/`)

| File | Coverage / Columns | Typical Lookup |
| --- | --- | --- |
| `nightcity_pois.csv` | `journalPathHash,entityID,x,y,z,journal_path,mappin_id,variant` | Check if new encounter `(x, y)` collides with vanilla NCPD hustles or fast-travel pins, and inspect POI variants. |
| `npc_records_by_faction.txt` | `Character.*` across `base/` & `ep1/` (`arasaka`, `tyger_claws`, `wraiths`, `prevenetion_system`, `bosses`, quests) | Pick verified `Character.*` base records with `baseAttitudeGroup` / `affiliation` / `rarity` (crowd noise filtered out). |
| `status_effects_and_quickhacks.txt` | `status_effect/` (`BaseStatusEffect.*`, `GameplayRestriction.*`, `AIQuickHackStatusEffect.*`) & hack actions (`QuickHack.*`, `AIQuickHack.*`, `DeviceAction.*`, `MinigameAction.*`) | Pick exact `t"..."` TweakDBIDs for `StatusEffectHelper` or `HackTargetEvent`. |
| `items_weapons_clothing.txt` | `items/` (weapons, clothing, cyberware, quest, consumables, misc), `loot/`, `props/` | Find `$base` templates, `entityName`, `appearanceName`, `iconPath`, `itemType`, and `quality`. |
| `abilities_and_archetypes.txt` | `gmpl_abilities/`, `characters/bases/`, `characters/rigs.tweak`, `characters/npcs/stats/` | Pick Sandevistan/cyberware abilities, NPC archetypes, rigs, and stat presets. |
| `world_mappins_vehicles_stats.txt` | `mappins/`, `factions/`, `fasttravel/`, `vehicles/`, `attack/`, `effectors/`, `prereqs/`, `stats/` | Pick mappin definitions, faction/district IDs, vehicles, and TweakXL stat/effector/prereq records. |

---

## 2. Deconstructed Vanilla Quest & World Slices

### 2.1 `q005` — Afterlife (`LittleChina_Afterlife`)
- **Verified Coordinates**:
  - NE booth anchor (`AfterlifeKiwiBoothPosition()`): `(-1422.7, 1022.3, 16.90)` facing `AfterlifeKiwiBoothLookTarget()` `(-1428.0, 1022.3, 16.90)`.
  - Front entrance waypoint: `(-1479.0, 1048.0, 23.66)`.
- **Indoor Raycast Discipline**: Afterlife is multi-level underground; always use `ProbeIndoorGroundZ` (`+1.5m..-3.0m`) or `TeleportToIndoorSafe` (`+2.0m..-3.0m`) so spawns never snap onto the entrance stairs or street above.
- **Custom Booth Seat Workspot**: Packed via `tools/build_journal_archive.ps1` as an ArchiveXL `worldStreamingSector` + `worldStreamingBlock` containing a `worldAISpotNode` (`$/03_night_city/c_watson/little_china/#edgerunners_kiwi_booth_ws`) bound to `base\workspots\master\master_generic__sit_chair__sit_around__01.workspot`.

### 2.2 `q112` — Sunset Motel & Badlands
- **Verified Coordinates**:
  - Sunset Motel open courtyard anchor: `(1628.26, -775.43, 49.98)` (yaw `-53.0` facing ENE).
  - Unlocked Room 102 floor anchor (`BadlandsContainerPosition()`): `(1661.30, -788.40, 49.82)` — use `ProbeIndoorGroundZ` (`+1.5m..-3.0m`) for interior loot props, never outdoor `ProbeGroundZ`.
  - Westbound highway extraction exit: `(1557.94, -761.49, 49.95)` (~72m WSW of courtyard).
  - Badlands gas station front-NW dumpster (Save Kiwi): `(1480.91, -1392.51, 51.21)`.
- **District Detection**: Fetch `PreventionSystem` via `GetScriptableSystemsContainer(gi).Get(n"PreventionSystem")`, call `prevSys.GetCurrentDistrict()`, and walk up to `hop <= 2` (3 levels) via `ParentDistrict()`.
- **Character Base**: `Character.q112_arasaka_netrunner` serves as the verified base entity (`q112_arasaka_netrunner.ent`) for Kiwi's custom appearance.

### 2.3 `q115` — Nocturne Suppression, Derived Flags & Ending Boards
- **Nocturne Op55N1 Suppression**: `DisableNocturneOp55N1()` records the `q115` journal hash (`edgerunners_nocturne_hash`) and suppresses it cleanly across the Edgerunners chain; `RestoreNocturneOp55N1()` restores it on `Reset Story`.
- **Derived `q115` / Credits Flags**: `SyncRooftopAndCreditsFacts()` writes zero-default `edgerunners_q115_*` and `edgerunners_credits_skip_*` facts from live mortality state. Writing `QuestsSystem` facts in REDscript alone cannot jump vanilla `q115` `.questphase` graph edges — full `q115` graph patching remains Phase-5 WolvenKit work.
- **Active Ending-Board Path**: Faraday's blackmail SMS -> 3s netrunner trace -> vehicle unmount + alive-at-1%-HP burnout fade (`Invulnerable`, `block_death_menu = 1`, `0.60s` black overlay, `'dying'` FX, `ST_Loading_Screen_On_Set_State` `-108 dB` VO mute) -> CR2W `MenuScenario_FinalBoards(forceOpenDuringFadeout = 1)` right-side 2-report N54 News playlist on `BUS_Music_FinalBoards` -> `MenuScenario_DeathMenu`.

### 2.4 `ma_wat_*` — Watson NCPD Scanner Hustles
- **Verified Examples**: `ma_wat_kab_05`, `ma_wat_kab_06`, `ma_wat_lch_05`, `ma_wat_nid_09`.
- **Cooked POI Schema**: `03_night_city.poimappins` stores `gamePointOfInterestMappinResource.cookedData` (`journalPathHash: uint32`, `entityID`, `position: Vector3`).
- **Hash Join & Variant Field**: `journalPathHash` equals **Murmur3_32 (seed `0x5EEDBA5E`)** over the `/`-separated journal entry path in `cooked_journal.journal` (e.g., `points_of_interest/minor_activities/ma_wat_kab_05`). Each `gameJournalPointOfInterestMappin` stores its variant under `mappinData.typedVariant.Data.variant` (with `staticMappinDef` fallback). WolvenKit serializes CR2W JSON keys alphabetically, so `"entries"` appears *before* `"id"`.
- **Native Variants**: `GangWatchVariant`, `OutpostVariant`, `HiddenStashVariant` on `Mappins.StaticPointOfInterestMappinDefinition`. Always check `tools/refs/vanilla_index/nightcity_pois.csv` before choosing new encounter coordinates.

### 2.5 `ce_wat_*` — Watson Random Combat Events
- **Verified Example (`ce_wat_kab_02`)**: Defined by `ce_wat_kab_02_phase.questphase` and `.community`, using `RandomSpawn` Tyger Claws at the Kabuki construction/salvage lot `(-1134.0, 2026.0, 11.98)`.
- **Stray-NPC Mitigation**: When placing a custom encounter over a `ce_*` lot, proactively neutralize/cleanup stray ambient gang spawns within the lot radius so they do not interfere with scripted attitude-isolated actors.

---

## 3. Verified 2.51 Engine API Recipes

> **REDscript 1.0.5 Struct & Enum Rule**: Never use `new` on RED4 `struct` types (`Vector2/3/4`, `EulerAngles`, `Quaternion`, `WorldPosition`, `WorldTransform`, `MountingSlotId`, `AIPositionSpec`, `MappinData`, `ListChoiceHubData`, `ListChoiceData`, `SimpleScreenMessage`, etc.) — `new` on a struct triggers REDscript 1.0.5's blocking `"REDscript migration"` popup. Construct structs without `new` or field-initialize `let s: StructName;`, always declare `public enum`, and bind struct return values to locals before reading fields (`.id`).

### 3.1 Native NCPD Mappin & Completion Payout
```swift
let mappinData: MappinData;
mappinData.mappinType = t"Mappins.StaticPointOfInterestMappinDefinition";
mappinData.variant = gamedataMappinVariant.GangWatchVariant;
mappinData.active = true;
mappinData.visibleThroughWalls = false;
// Do NOT assign EdgerunnersWorldPinData to mappinData.scriptData!
let pinId: NewMappinID = GameInstance.GetMappinSystem(gi).RegisterMappin(mappinData, worldPos);
// On clear (gated by one-shot fact):
GameInstance.GetMappinSystem(gi).UnregisterMappin(pinId);
GameInstance.GetTransactionSystem(gi).GiveItem(player, MarketSystem.Money(), 2076);
let evt: ref<NCPDJobDoneEvent> = new NCPDJobDoneEvent();
GameInstance.GetUISystem(gi).QueueEvent(evt);
```

### 3.2 Attitude Isolation & Selective Aggro
```swift
let att: ref<AttitudeAgent> = npc.GetAttitudeAgent();
att.SetAttitudeGroupUnsavable(n"er2076_cs_rebecca");
AISquadHelper.LeaveAllSquads(npc); // prevents HelpAlly() aggro bleed to nearby peers
att.SetAttitudeTowards(peerNpc.GetAttitudeAgent(), EAIAttitude.AIA_Neutral);
// Escalate a single actor against player:
att.SetAttitudeTowards(player.GetAttitudeAgent(), EAIAttitude.AIA_Hostile);
TargetTrackingExtension.InjectThreat(npc, player, 1.0);
NPCStatesComponent.AlertPuppet(npc);
```

### 3.3 NPC Quickhack Upload (`HackTargetEvent`)
```swift
if !StatusEffectSystem.ObjectHasStatusEffect(player, t"AIQuickHackStatusEffect.BeingHacked") {
  let hackEvt: ref<HackTargetEvent> = new HackTargetEvent();
  hackEvt.targetID = player.GetEntityID();
  hackEvt.netrunnerID = netrunnerNpc.GetEntityID();
  hackEvt.objectRecord = TweakDBInterface.GetObjectActionRecord(t"AIQuickHack.HackOverheat");
  player.QueueEvent(hackEvt); // queue directly onto player!
}
```

### 3.4 NPC Sandevistan Activation
```swift
StatusEffectHelper.ApplyStatusEffect(npc, t"BaseStatusEffect.SandevistanBuff");
npc.SetIndividualTimeDilation(n"edgerunners_sandy", 2.5, 4.0, n"None", n"None", true, false);
GameObjectEffectHelper.StartEffectEvent(npc, n"sandevistan_high_02", false, null);
// To clear early: npc.UnsetIndividualTimeDilation(n"None");
```
- `SetIndividualTimeDilation` / `UnsetIndividualTimeDilation` are `GameObject` / `gamePuppet` methods (not `TimeSystem`). Verify the NPC's TweakXL record includes `Ability.HasSandevistanTier1`..`Tier3`.

### 3.5 Silent Corpse Spawn (Zero XP / Bounty / Panic)
```swift
npc.DisableKillReward(true);
npc.SetIsDefeatMechanicActive(false);
npc.Kill(null, true, false);
npc.GetVisibleObjectComponent().Toggle(false);
```
- Produces an ambient crime-scene body without granting street cred/XP, triggering NCPD wanted stars, or broadcasting civilian panic.

### 3.6 QuestTracker HUD Injection & Live Progress Bar
- Listen to `QuestsSystem` fact counters (`edgerunners_hud_tracker_seq`, `edgerunners_david_seconds_left`) on `QuestTrackerGameController`.
- Attach custom `inkText` widgets to `m_questTrackerContainer` (never `m_ObjectiveContainer`).
- Wrap `QuestTrackerObjectiveLogicController.SetData` + `UpdateEdgerunnersDavidBar` to inject an `inkVerticalPanel`/`inkHorizontalPanel` progress bar directly under a native `.journal` objective.
- Hide `q115` visually inside tracker updates without calling `JournalManager` synchronously (avoids native mutex deadlock).

### 3.7 Vehicle Unmount, Alive-at-1%-HP Burnout & `MenuScenario_FinalBoards`
- **Vehicle Unmount (`ForceUnmountPlayerFromVehicleIfMounted`)**: Check `VehicleComponent.IsMountedToVehicle` -> `ForceBrakesUntilStoppedOrFor(2.0)` -> `WorkspotGameSystem.UnmountFromVehicle` + `StopNpcInWorkspot` -> `IMountingFacility.Unmount` (`isInstant = true`) -> reset `PlayerStateMachine` blackboard (`Vehicle`, `MountedToVehicle*`) -> wait `0.15s` before burnout.
- **Alive-at-1%-HP Burnout (Mirroring Vanilla `q115_death`)**:
  1. Keep V alive so `QuestsSystem` continues ticking CR2W graphs: add `GodModeSystem.AddGodMode(pid, gameGodModeType.Invulnerable, n"EdgerunnersFaradayTrap")` and set `block_death_menu = 1`.
  2. Drop Health visually to `1%` (`RequestSettingStatPoolValue(Health, 1.0)`), apply `NoWeapons`/`NoMovement`/`NoCombat`/`NoPhone`/`BlockFastTravelQuest`, start `'dying'` FX + `0.60s` fullscreen black HUD overlay, and mute world/scene VO via `audioSys.Play(n"ST_Loading_Screen_On_Set_State")` (`-108 dB`).
  3. At `+2.0s` (with V alive), pulse CR2W `questSwitchToScenario_NodeType(MenuScenario_FinalBoards, forceOpenDuringFadeout = 1)` (`q115_00_hanako [40]` / `cyberpunk2077.questphase`).
- **Credits Broadcast & Sync Flow**: In `CreditsGameController`, resolve `GameInstance` via `this.GetPlayerControlledObject().GetGame()` (never bare `GetGameInstance()`), play the right-side `1280x720` non-looping 2-report N54 News playlist (`tv_n54_news_05` -> `tv_n54_news_07`) with `OnUpdate(timeDelta)` first-frame audio sync on immune `BUS_Music_FinalBoards (0x2B4B8920)`, advance via `inkWidgetRef.RegisterToCallback(n"OnVideoFinished")` + `OnUpdate` dual-guard, hide `m_binkVideo` after report #2, and exit via `MenuScenario_FinalBoards.OnCloseFinalBoardsRequest`/`OnBack`/`OnOpenPauseMenu` -> `MenuScenario_DeathMenu` (restoring `block_death_menu = 0` and `ST_Loading_Screen_Off_Set_State`).
- **Load/Exit Hygiene**: Call `ForceClosePhoneAndModalUI()` before teleports/cutscenes and `SanitizePlayerRestrictionsOnLoad()` to clear `NoWeapons`/`NoCombat`/`ForceCrouch`/`NoMovement`/`JohnnySicknessHeavy`/`EdgerunnersFaradayTrap`/`block_death_menu`/`ST_Loading_Screen_Off_Set_State`.

### 3.8 Ground Raycast (`QueryFilter`), `GameTime` Cooldown & Apartment Hooks
- **Verified `QueryFilter` Raycast Pattern** (`SyncRaycastByQueryFilter` with `staticOnly = false` + `World Static` `staticOnly = false` fallback — hits terrain meshes in Arroyo West that `World Static` `staticOnly = true` misses):
  ```swift
  let filter: QueryFilter;
  QueryFilter.AddGroup(filter, n"Static");
  QueryFilter.AddGroup(filter, n"Terrain");
  QueryFilter.AddGroup(filter, n"PlayerBlocker");
  QueryFilter.AddGroup(filter, n"Collider");
  let didHit: Bool = sqs.SyncRaycastByQueryFilter(top, bottom, filter, trace, false, false) && TraceResult.IsValid(trace);
  ```
  - `CastSystem.ProbeGroundZ`: adds `+0.05m` clearance.
  - `EncounterSystem.ProbeGroundZ`: adds `+0.35m` clearance.
  - `TeleportToGroundSafeInternal`: `+4.0m..-12.0m` outdoor (`+2.0m..-3.0m` when `indoorOnly`) with `+40.0m..-50.0m` absolute Z fallback.
  - `ProbeIndoorGroundZ` / `ProbeIndoorGroundZHit`: `+1.5m..-3.0m` tight interior probe.
- **Overflow-Safe Multi-Day `GameTime` Cooldown (`QuestsSystem` Facts)**:
  ```swift
  let now: GameTime = GameInstance.GetTimeSystem(gi).GetGameTime();
  let expDay: Int32 = GameTime.Days(now) + 2;
  let expSec: Int32 = GameTime.Hours(now) * 3600 + GameTime.Minutes(now) * 60 + GameTime.Seconds(now);
  // Compare (nowDay < expDay || (nowDay == expDay && nowSec < expSec)) to avoid Int32 overflow.
  ```
- **Apartment & Vendor Safe-Zone Combat Unlock + Wanted-Wipe Suppression (`PlayerPuppet` + `EquipmentSystem` + `PreventionSystem`)**:
  - Wrap `PlayerPuppet.OnZoneFactChanged(val)`, `OnEnterSafeZone()`, and `OnStatusEffectApplied(evt)` to suppress `SafeZone` / `ForceEmptyHandsByZone`.
  - Unlock firearms & melee in apartments and vendor shops via `EquipmentSystemPlayerData.CheckWeaponAgainstGameplayRestrictions`, `WeaponReadyListenerTransition`, `DefaultTransition.IsInSafeSceneTier`, `Tier2Locomotion*` / `ForceSafeState = false`, and `SweepWeaponBlockingRestrictions` (stripping tags `NoCombat`/`NoWeapons`/`Fists`/`Melee`/`OneHandedFirearms`/`DriverCombat*` while excluding `Berserk`/`Braindance`/`CyberspacePresence`/`VehicleScene`).
  - Wrap `PreventionSystem` (`StartSecurityAreaResetRequest`, `OnSecurityAreaResetRequest`, `OnPreventionSecurityAreaRequest`, `OnPreventionForceDeescalateRequest`, `UpdatePreventionFreeAreas`, `OnTryResetPreventionFreeArea`, `execInstructionSafe`) to prevent apartment entry from wiping wanted stars, plus `OnCombatStartedRequest` & `ScriptedPuppet.IsPrevention()` for zero-star scripted MaxTac raids.
- **Cross-Map Settle**: After `TeleportToBadlands` / `TeleportToCorpoPlaza`, poll via `EdgerunnersLaunchPollRequest` (`0.25s`, max `20` attempts) until `!castSys.IsGroundSnapActive()` and terrain raycasts hit + `2` settle ticks (`0.5s`).
- **Badlands District Check**:
```swift
let prevSys: ref<PreventionSystem> = GameInstance.GetScriptableSystemsContainer(gi).Get(n"PreventionSystem") as PreventionSystem;
let district: wref<District_Record> = prevSys.GetCurrentDistrict().GetDistrictRecord();
// Walk district.IsBadlands() + ParentDistrict() up to hop <= 2 (3 levels).
```

### 3.9 Workspots & TweakXL Record Patterns
- **Workspots**: Pack a `worldStreamingSector` + `worldStreamingBlock` with FNV1a-64 `globalNodeId` and `worldAISpotNode` (see `tools/build_journal_archive.ps1`); play via `GameInstance.GetWorkspotSystem(gi)`.
- **TweakXL Record Patterns**: Consult `items_weapons_clothing.txt`, `abilities_and_archetypes.txt`, and `world_mappins_vehicles_stats.txt` for `$base` templates (`Items.QuestItem`, `Weapon.*`, `Character.*`), `entityName`/`appearanceName`/`iconPath`, `Ability.HasSandevistanTier1..3`, rigs (`woman_small.rig`), and `Mappins.*`/`Factions.*` IDs.

### 3.10 Verified Patch 2.51 Gotchas
1. **`GetGameInstance()` inside `inkMenuScenario` & `CreditsGameController`**: Bare `GetGameInstance()` returns invalid/null inside `MenuScenario_*` and `CreditsGameController`. Use `userData` markers or `this.GetPlayerControlledObject().GetGame()` instead.
2. **`SceneTier` Wrapper for `PSMPostponedParameterScriptable(n"SceneTier")`**: Always wrap `SceneTier1Data` inside `SceneTier` (`tier.SetTierData(tierData)`) rather than passing raw `SceneTier1Data`.
3. **CR2W Journal `fileEntryIndex` (`3` vs `2`)**: `q203`/`q204` journal nodes require `fileEntryIndex = 3` (whereas `q115` uses `2`).
4. **Wwise `ST_Bink` Mute, `BUS_Music_FinalBoards (0x2B4B8920)`, `cp_music.bnk` `HIRC` Tail-Append + State-Driven `CAkSwitchCntr` Multiplexer (`61` Live Slots, Zero Audioware) & `vo` Bus (`0x5B770C24`)**: Playing any `.bk2` sets `ST_Bink = ST_Bink_Playing` (`-204 dB` mute on `SFX_SP` + `Ambiences_SP`), while `BUS_Music_FinalBoards (0x2B4B8920)` is completely immune to `ST_Bink`, `ST_Loading_Screen`, `Dead_Yes`, `st_menu`, and `st_pause`. Avoid `mus_e3_amb_music_play` (`scn_q001_megabuilding_ambient` fires it during loading screens!) and `SND 893033778` (live in PL `q306`); verified dead slots are `q004_placeholder_ambient_on`/`off` -> `SND 52671480` (`248854244.wem`) and `mus_e3demo_end_short_01_START`/`02_STOP` -> `SND 470267292` (`4407377.wem`). For custom dialogue voice slots (`207600001..207600061.wem`, 61 live slots), `tools/build_audio_archive.ps1` tail-appends: (1) 24 Wave-1 pure-2D `AkPCM` `CAkSound` objects (`207600001..207600024`, cloned from `Sound 94701693`, routed to root `vo` bus `0x5B770C24` with `directParentId = 0`, wired to 24 dead/cut/E3/dev Play actions with unshared extra actions neutered to `207699999u`), plus (2) 37 Wave-2 `CAkSound` objects (`207600025..207600061`, `directParentId = 207690001u`) owned by a tail-appended State-driven (`eGroupType = 1`) `CAkSwitchCntr` (`207690001u`, modeled on vanilla `805573957`, `ulGroupID = FNV1_32("er2076_vo_slot")`, states `er2076_025..er2076_061`), triggered by repurposed 1-action dead events `cp_bumpers_temp_sfx_music_stop` (`Event 359033821` -> Play Action `207690002u`) and `cp_intro_temp_sfx_music_stop` (`Event 2471362451` -> Stop Action `207690003u`, 50ms fade), yielding deterministic `70,843,579 B` (`17,363` HIRC objects, verified by Check 3C). Voice `.wem`s and `onscreens_voice.json` (63 LocKeys) live in separate drop-in `Edgerunners2076_Voices_<Pack>.archive` bundles (ASCII-earlier filename wins; never put `Edgerunners2076_VO_*` keys into `Edgerunners2076_Loc.archive` because `'L' < 'V'`). `tools\WolvenKit.Console\wwtools.dll` exports `get_wem_to_ogg_size` and `wem_to_ogg` (returns `1` on success, `0` on failure).
5. **`PlayerPuppet.Kill` Blocks CR2W `questSwitchToScenario_NodeType`**: Keep the player alive at `1%` HP + `Invulnerable` + `block_death_menu = 1` (mirroring vanilla `q115_death`) before firing a CR2W scenario switch to `MenuScenario_FinalBoards`.
6. **Safe-Zone Firearm Unlock (`EquipmentSystemPlayerData` + `WeaponReadyListenerTransition`)**: Wrapping `DefaultTransition` alone does not unlock firearms in safe zones; also wrap `EquipmentSystemPlayerData.CheckWeaponAgainstGameplayRestrictions` and `WeaponReadyListenerTransition`.
7. **`redDispatcher` Multi-Threaded `NPCPuppet` Hooks & Global-Namespace `ScriptableSystemRequest` RTTI Rule**:
   - `NPCPuppet.OnGameAttached`, `OnPostInitialize`, `OnAppearanceChangeFinishEvent`, and `OnGodModeChanged` execute concurrently across `redDispatcher*` worker threads during `Updating population...`.
   - **Never** mutate singleton `ScriptableSystem` `DynArray`s / `wref` arrays / `Bool` flags or call `DelaySystem` directly from those hooks (corrupts `DynArray` headers and `RefCount` slabs -> `0xC0000005`). Instead, run a pure read-only fast filter (`GetRecordID()`, `IsVendor()`) and marshal mutations onto the main thread via `mortSys.QueueRequest(req)`.
   - **CRITICAL RTTI rule**: `ScriptableSystem::QueueRequest` resolves `"On" + req.GetClassName()` in C++. Any `ScriptableSystemRequest` declared inside `module Edgerunners2076` gets a module-prefixed RTTI name that silently drops! Declare request classes in a **global-namespace** file with NO `module` header (`r6/scripts/Edgerunners2076/EdgerunnersMortalityRequests.reds`).
8. **`PreventionSpawnSystem` `OnSpawnFinished` `TransactionSystem` Hazard**:
   - A newly spawned NPC's `gameInventory+0xF0` pointer is still NULL inside `PreventionSpawnSystem`'s `OnSpawnFinished` callback (`0xC0000005` at `+0x22A8558`). Always defer `TransactionSystem` calls (`GetItemDataByTDBID`, `GiveItem`, `AddItemToSlot`, etc.) via a `DelayCallback` (`~0.35s`) that re-checks `IsDefined(npc) && npc.IsAttached() && !npc.IsDead()`.
9. **Native Computer OS Tabs & World-Space Cursor Clicks**:
   - Inject apartment computer tabs via `@wrapMethod(ComputerControllerPS) GetMenuButtonWidgets()` (cloning `pkgs[0]`, inserting before `"internet"`), reorder async-spawned buttons in `ComputerMainLayoutWidgetController.OnMenuButtonWidgetSpawned` via `ReorderChild`, and manage window transitions via `ResolveWindowClose()` + `Show*` wraps (`HideWindow()` must **NOT** clear `m_er2076PendingOpen` before `ResolveWindowClose()`!).
   - Exact vanilla controller types: `GetFileMenuController() : ComputerMenuWidgetController`, `GetMailMenuController() : ComputerMenuWidgetController`, `GetNewsFeedController() : NewsFeedMenuWidgetController`. `ComputerInkGameController.OnUninitialize()` already exists in vanilla -> use `@wrapMethod`.
   - World-space computer clicks (mouse + gamepad) require `evt.IsAction(n"click") || evt.IsAction(n"click_devices") || evt.IsAction(n"tap")` (plus `!this.IsInteractivityBlocked()`) bound to **rendered `inkRectangle` hit targets** (`SetInteractive(true)`, children `SetInteractive(false)`), NOT bare `inkCanvas`. `inkBorder` is `importonly abstract` (never `new inkBorder()`), and `PlaySound` exists only on `inkLogicController`/`inkGameController`.
10. **Resurrection & `ScriptedPuppetPS` Limits**:
    - Calling `SendResurrectEvent` on a dead ragdolled corpse creates a dead-AI ragdoll/T-pose zombie (`OnResurrected` never restarts AI or clears ragdoll).
    - Romances/Mitch respawn via vanilla/mod spawners once death facts are cleared (snapshot vanilla lover/Ozob facts as `origValue + 1` before stay-dead wipes so toggling mortality OFF restores them). Dead Ozob/named shop vendors reset `ScriptedPuppetPS` (`SetIsDead`/`SetWasIncapacitated`/`SetIsIncapacitated(false)` + clear `Dead`/`Defeated`/`Unconscious`/`DefeatedWithRecover` + `Health = 100.0`) **before** `wrappedMethod()` in `NPCPuppet.OnGameAttached` on revisit/reload.
    - Restore vanilla-style protection with `gameGodModeType.Immortal` + `SetIsDefeatMechanicActive(true)` + recursion guard (`m_isStrippingGodMode`), and **never** protect `Character.mq025_ozob_fist_fight` (keeps *Beat on the Brat: Pacifica* winnable).
11. **ArchiveXL `streamingsector` `variantIndices` Trap**:
    - For non-variant sectors (`variants = @()`, `numNodeRanges = 1`), **always** use `variantIndices = @(0)` (never `@(0, 0)` — duplicating `0` cooks nodes into inactive `variantNodes[0]` with `persistentNodes = []`, making entities invisible!). Always assert `persistentNodes.Count == N && variantNodes.Count == 0` in round-trip checks, and match the real world cell (`Exterior`, `rldGridCell = 8491882` for H10 computer desk props).
12. **Strict Apartment Interior Sub-Districts**:
    - `PreventionSystem.GetCurrentDistrict().GetDistrictRecord()` (checked up to 1 `ParentDistrict()` hop) maps V's 5 apartment interiors cleanly (`Districts.VApartment`, `Districts.Corpo_apart`, `Districts.Glen_apart`, `Districts.NID_apart`, `Districts.JPN_apart`), separating true interior entry from exterior fast-travel dataterms and hallways.
13. **Cast Mesh / Hair / Recolor Rules**:
    - Never drop `hair_dangle` on `dyng_*`-skinned hairs (`hh_011_wa__demo.mesh`) or hair vanishes `< 3m`; use Int16 vertex tucking (`Cb2076HoodHairTuckBaker`) to keep front bangs while clearing up-hood volumes.
    - Exact `t0_000_wa_base__full.mesh` `chunkMask`s: `18446735299101856770` (neck + hands only; zero ankle/arm/torso clipping under hoodies + track pants) and `18446735849126237250` (neck + ankles + hands).
    - Solid pastel `.mlsetup` recoloring: Layer 0 `cotton_shirt_clean_02_30.mltemplate` (`f9cb05_69039f` = `#D5ADE0` pastel lavender, `2898f2_null` = solid white) with Layers `1..N` `opacity = 0`; `t2_006_wa_hood__loose.mesh` `chunkMask = "18446744073709550445"` masks out `garment_decals` chunks `1, 4, 7, 10`; `hx_000_pwa_c__basehead_makeup_eyes_01.mesh` `black_01` adds under-eye dots (omit for a clean face).
14. **`LootManager.SpawnItemDrop` Always Returns `false` in Patch 2.51**:
    - `LootManager.SpawnItemDrop(...)` spawns the 3D world item drop even while returning `false` (no vanilla script in 2.51 branches on its `Bool` return). Never fall through to a player-seeded fallback when `SpawnItemDrop` returns `false` on a live NPC item, or the item will double-drop!
15. **Vanilla `woman_small.rig` Has Zero Ragdoll / Parts / IK / Retargets & Takedown Workspot Exact-Rig Matching**:
    - Vanilla `base\characters\base_entities\woman_small\woman_small.rig` is a crowd/vendor rig with `0` `ragdollDesc`, `0` `ragdollNames`, `0` `parts`, `0` `ikSetups`, `0` `retargets`, and `9` missing foot-IK `rigExtraTracks` — combat NPCs using it snap into a T-pose on lethal stealth takedown/ragdoll. Synthesize a custom `.rig` (`rebecca_woman_small.rig`) keeping `woman_small.rig`'s petite `boneTransforms` (71/71 bones and 13/13 tracks match `woman_base.rig` 1-to-1) and copying `ragdollDesc` (22, scaling `ShapeRadius`/`HalfHeight`/`ShapeLocalTranslation` by `0.85`), `ragdollNames` (22), `parts` (37), `ikSetups` (3), `retargets` (1), and `rigExtraTracks` (24) from `woman_base.rig`.
    - Furthermore, vanilla takedown/disposal `.workspot` files in `memoryresident_1_general.archive` (all 23 enemy takedown & disposal `.workspot`s including `enemy_grapple_workspot`, `stealth_takedown_target`, `enemy_kill_choice_workspot`, `enemy_spare_choice_workspot`, `enemy_instant_takedown`, aerial & `npc_disposal_takedown_*`) match `workspotTree.Data.finalAnimsets[]` strictly by **exact `root.rig` depot path** (no `retargets` fallback); clone the `woman_base.rig` `workWorkspotAnimsetEntry` with `rebecca_woman_small.rig` into each patched `.workspot` (enforced offline by `verify_phase1.ps1` Check 3A).
16. **Multi-Tier / Indoor Teleports & Floor Probes (`TeleportToGroundSafeInternal`, `ProbeIndoorGroundZ`)**:
    - `TeleportToGroundSafe` (`indoorOnly = false`) falls back to a `+40.0m` sky ray, which snaps onto upper roofs/overpasses in multi-tier districts like Japantown / Jig-Jig Street; outdoor `ProbeGroundZ` similarly misses apartment floors. Always use `TeleportToIndoorSafe` / `TeleportToGroundSafeInternal(..., true)` (`+2.0m..-3.0m` headroom, zero `+40m` sky ray) for indoor/street-under-overpass approaches and `ProbeIndoorGroundZ` / `ProbeIndoorGroundZHit` (`+1.5m..-3.0m`) for interior floor drops (enforced unconditionally by `verify_phase1.ps1` Check 0 brace-depth + nested-paren static guards).
17. **Multi-District Props (Never Fabricate One `rldGridCell` Across 5 Districts)**:
    - Never pack props for 5 different Night City apartment districts into a single fabricated `rldGridCell` `worldStreamingSector` — the engine will not stream out-of-cell nodes reliably. Instead, spawn a `gameItemObject` (`Items.Edgerunners2076_OzobSandwichBig`) attached via `TransactionSystem.AddItemToSlot(..., t"AttachmentSlots.WeaponLeft", ...)` after a `~0.5s` settle tick, drop it via `DropItemFromSlot`, and place it flush on the floor with `ProbeIndoorGroundZ` (while real single-cell streamingsectors/blocks are verified by `verify_phase1.ps1` Check 3B).
18. **H10 Boxing Bot Strict-Interior Alignment & Standby Pacification**:
    - Gate H10 boxing bot spawns strictly on `strictIdx == 0` (matching `TryHandleH10BoxingBotSpawnFinished`), assign `ReactionPresets.NoReaction` so ambient gunfire/combat never spooks it, enforce retry backoff + `m_h10BoxingBotPendingDespawnID` tracking so duplicate bots never stack, keep it `AIA_Friendly`/`Relaxed` while not sparring, and despawn it cleanly whenever an apartment MaxTac raid is pending or active.
19. **Dev-Only CET 1.39 Save-Loading & Scripting Gotchas (`tools/cet_dev_harness/`)**:
    - In vanilla REDscript, `GetSystemRequestsHandler()` exists only on `inkIGameController` / `inkMenuScenario`; CET 1.39 also registers a global Lua alias `Game.GetSystemRequestsHandler()` (`RTTIMapper.cpp:225`). Capture the controller handler via `onInit` `ObserveAfter` hooks on `SingleplayerMenuGameController`, `LoadGameMenuGameController`, and **`gameuiInGameMenuGameController`** (native RTTI name — NOT bare `inGameMenuGameController`), with `Game.GetSystemRequestsHandler()` fallback for `GotoMainMenu()` / `ExitGame()`.
    - Never let `OnQuickLoadSavesReady` overwrite `savesList`, clear `saveController = nil` unconditionally on `OnUninitialize`, and always `GotoMainMenu()` whenever `not isPreGameNow()` before requesting fresh saves (`savesGen > requestedGen`) from `OnSavesForLoadReady` and requiring an observed session transition (`isPreGame`/`inMenu`/`GetPlayer() == nil`/player EntityID change) before passing the readiness barrier.
    - Never reference REDscript module-scoped enums (e.g. `EdgerunnersCastRole.*`) or call `public static func(gi)` on a system instance from CET Lua — expose pure-REDscript instance wrappers (`GetLiveOzobPuppet()`, `GetLiveRebeccaPuppet()`, `IsModWeaponLockoutActiveNow()`). Note also that CET 1.39 auto-injects a leading `GameInstance` parameter on REDscript instance methods (e.g. `ApplyMortalVendorsToggle(gi, disabled)` is called with 1 arg `m:ApplyMortalVendorsToggle(true)` from Lua). Clamp `dt <= 0.25` in `onUpdate` so loading-screen hitches never burn timeouts in one tick, and pair `-skipStartScreen --launcher-skip` with `EngagementScreenGameController` / `InitialLoadingScreenLogicController` observers plus hands-free "Press Space to Continue" pulses: CP2077 ignores plain `keybd_event(VK_SPACE, 0, ...)` and unfocused windows, so always call `ShowWindow(hWnd, SW_RESTORE)` + `SetForegroundWindow(hWnd)` + `50ms` sleep and send `SendInput` with hardware scancode `0x39` + `KEYEVENTF_SCANCODE` (`0x0008`) / `KEYEVENTF_SCANCODE | KEYEVENTF_KEYUP` (`0x000A`), gated strictly on `!simAdvancing && !onMainMenu` across `inEngagement || inInitUser || loadingSkipReady || inInitialLoading || (AllowLoadingSkipPulse && !isPreGame)` (plus `>= 8s` boot fallback, `>= 1.5s` throttle) during both initial boot AND every `load_save` RPC so `isGameplayFullyReady()` waits until the loading screen actually dismisses.
20. **`ScriptableSystem.OnDetach()` Native Teardown Crash (`NULL+0x60` Spinlock AV)**:
    - During `ScriptableSystem.OnDetach()` (Main Menu transition / save reload / game exit), native subsystems (`PreventionSpawnSystem`, `VehicleSystem`, `MountingFacility`) are already tearing down. **Never** call `PreventionSpawnSystem.RequestDespawn*` / `CancelSpawnRequest` / `TogglePreventionActive` / `ClearStrategyPreCheckRequests`, `VehicleSystem.ResetChaseManager`, or `DespawnAllCast()` inside `OnDetach()` (causes `0xC0000005` spinlock read at `NULL+0x60` when vehicles/mounted NPCs are live). Only cancel tracked `DelaySystem` timers, unregister listeners, and call `ClearAllTrackingWithoutDespawn()`. In live-gameplay `CleanupRevengeAmbushEncounter()`, never double-despawn passengers already queued by `RequestDespawnVehicleAndPassengers()`.
21. **ArchiveXL 1.29.0 `Extension.cpp:247` `ResolveNodeRef` Bug, `gameJournalQuestMultiMapPin` Direct World-Coord Pins & `inkLogicController` `GetGameInstance()`**:
    - In Patch 2.51 + ArchiveXL 1.29.0, `JournalExtension::ResolveMappinReference()` (`Extension.cpp:247`) discards the return value of `Red::ResolveNodeRef(aMappin.reference, aMappin.resolved)` and passes `resolved = 0`, logging `[Journal] Can't resolve mappin #... reference.` and failing **every** non-zero `#...` `NodeRef` on `gameJournalQuestMapPin` (while setting `reference.hash = 0` on `gameJournalQuestMapPin` or leaving `references: []` empty causes native `MappinSystem` to skip `GetMappinData(hash)`).
    - **Verified Fix (`Extension.cpp:520-526` -> `Extension.cpp:255`)**: Author all 12 quest pins as **`gameJournalQuestMultiMapPin`** with a 1-element registered `GlobalNodeIDPathRegistry` NodeRef `references: [ "#mq033_the_star" ]` (far south in Biotechnica Flats `>2 km` from every Edgerunners objective) and exact Night City world `(X, Y, Z)` coordinates directly in `offset` (enforced by `tools/build_journal_archive.ps1` round-trip checks; query via `"gameJournalQuestMultiMapPin"` in REDscript/Lua). Native `MappinSystem` validates `references[0]` against `GlobalNodeIDPathRegistry` before calling `GetMappinData(hash)` (an unregistered synthetic ref or empty `references[]` gets skipped), while ArchiveXL `Extension.cpp:520-526` ignores `references` on `gameJournalQuestMultiMapPin` (which inherits from `gameJournalQuestMapPinBase`, not `gameJournalQuestMapPin`), inserts `{hash, {aPath, 0ull, entry->offset, false}}`, bypasses `Extension.cpp:247`, and resolves `aResult = aMappin.offset` directly (`0.00m` drift from anywhere in Night City, zero ArchiveXL errors, and `#mq033_the_star` never streams in near any objective). Pair with `TryPinObjectiveToExactPosition` (`Distance2D > 15.0m` snap + `> 50.0m` deactivation fallback) and anchor-validated `HasActiveNativeJournalPinPosition()` (`Distance2D <= 50.0m`).
    - **GITL Pin, Teleport & Organic Arrival Rules**: Always assert exact `Distance2D <= 5–10m` on `cookedPos` (and on `livePos` when `livePinActive == true`) across **every** active journal objective (never `!= (0,0,0)` on only the first active objective); wait for `UI_System.IsInMenu == false` inside `waitTeleportArrivalStep` so cross-map loading screens finish before timers start; and always include an organic proximity-arrival GITL test (`corpo_plaza_organic_arrival`) that approaches the trigger radius without calling `Start*()` dev shortcuts.
    - Bare `GetGameInstance()` inside `inkLogicController` (e.g., `QuestTrackerObjectiveLogicController.UpdateEdgerunnersHealthBar`) returns an invalid instance; pass/record telemetry from the owning `inkGameController` (`QuestTrackerGameController`) using `this.m_player.GetGame()`.
22. **`PreventionSpawnSystem` & `worldEntityNode` AV Spawn Hazards (`RequestAVSpawnAtLocation`, `RequestChaseVehicle`, Bare `worldEntityNode`)**:
    - `PreventionSpawnSystem.RequestAVSpawnAtLocation(avRecordID, loc)` is strictly hardcoded in C++ for `Vehicle.max_tac_av*` records carrying `preventionPassengers` (4 MaxTac NPCs) and `["Av", "MaxTac"]` tags; calling it on non-MaxTac AVs crashes C++ `PreventionSpawnSystem` with `0xC0000005`.
    - `PreventionSpawnSystem.RequestChaseVehicle(avRec, ...)` on an `AVObject` triggers a 120-second engine deadlock (`engineWatchdog.cpp(224)`) because `PreventionSpawnSystem.VehicleEarlyInit` requires a `WheeledObject`.
    - Spawning a `vehicleAVBaseObject` (e.g. `av_zetatech_atlus_basic_02.ent`) via a bare `worldEntityNode` leaves `GetRecord() == NULL`, crashing `VehicleComponent::OnGameAttached` at `NULL + 0xB5` (`0xC0000005`).
    - **Verified Zero-Crash Pattern**: Place non-MaxTac AVs in an ArchiveXL **`worldPopulationSpawnerNode`** (`isVehicle = 1`, `objectRecordId = "Vehicle.Edgerunners2076_TraumaAV"` inheriting `Vehicle.av_zetatech_atlus`, `appearanceName = "zetatech_atlus_trama_team"`, `alwaysSpawned = "true"`, `spawnOnStart = 1`, parked underground at `Z = -45.0`), capture the spawned `VehicleObject` thread-safely in `VehicleObject.OnGameAttached()` via a global-namespace `ScriptableSystemRequest`, match by `recordID` + `EntityID`, reject destroyed AVs (`!av.IsDestroyed()`), animate kinematically via `TeleportationFacility.Teleport`, and park underground on cleanup (never `pss.RequestDespawn` on a world node).
    - **AV QuickHacks & Weapon Damage**: Vanilla `ScriptableDeviceComponentPS.FinalizeGetQuickHackActions` marks vehicle hacks inactive on unpowered AVs or players without the Carhacker perk (`LocKey#53826`). Call `this.ExposeQuickHacks(true)` inside `VehicleComponentPS.GetQuickHackActions` for the tracked AV, run `FinalizeGetQuickHackActions` once (never twice), then call `action.SetActive()` on the injected `VehicleForceBrakesClassHack` and `VehicleExplodeClassHack` actions. Clamp weapon damage monotonically (`ClampF(dmg, 45.0, 600.0)`) in `VehicleObject.OnHit`. Use native `BaseStatusEffect.CrippledLegLeft` + `AIMoveToCommand(Walk)` for wounded NPC limping (2.51 has no script-driven crawl task).
23. **`PreventionSpawnSystem` ~60–65m Auto-Despawn Bubble for Non-Combat NPCs**:
    - Non-combat / non-aggroed `RequestUnitSpawn` NPCs spawned ~65m+ from V (or walking away past ~65m) are silently despawned by `PreventionSpawnSystem` within ~1s without firing `NPCPuppet.OnDeath`. Keep quest targets inside ~40–60m of the trigger anchor (e.g., Faraday at `(-1543.0, 249.0, 10.2)` ~38m SE and Trauma AV pad at `(-1532.0, 232.0, 10.6)` ~58m SE of Corpo Plaza center), isolate their `EntityID` in `PreventionSpawnSystem.DespawnCallback`, and track `m_faradayLastPos` + `m_faradayLastHpPct` for respawn recovery without healing.
24. **`QuestTrackerGameController` Lifecycle, Stacked HUD Margins & REDscript 1.0.5 `wref`/`ref` Ternary**:
    - During save load, `QuestTrackerGameController.OnInitialize()` can run before `this.m_player` / `GetPlayerControlledObject()` attaches (and bare `GetGameInstance()` inside `inkGameController` returns invalid), while `ScriptableSystem.OnRestored()` runs *after* `OnInitialize()`. Register `wref<QuestTrackerGameController>` + `QuestsSystem` listeners lazily in `OnPlayerAttach`, `OnInitialize`, and `UpdateTrackerData`, and **never** null `m_questTrackerCtrl` inside `OnRestored()` or `ClearAllTrackingWithoutDespawn()` (only in `OnAttach()`, `OnDetach()`, and `OnUninitialize()`).
    - Custom widgets reparented to `m_questTrackerContainer` require explicit top margins (`82.0` for `m_edgerunnersObjectiveText`, `128.0` for `m_edgerunnersFaradayCombatBarRow`) to clear `m_QuestTitle` cleanly without overlapping.
    - REDscript 1.0.5 forbids mixing `wref<T>` and `ref<T>` in a single ternary (`TYPE_ERR`); assign to a `ref<T>` local and branch with `if !IsDefined(local)`.
25. **`HUDProgressBarController.OnInitialize()` Bare `GetGameInstance()` Trap & Full-Screen HUD Root Registration (`ShowSubtitle` / Screen Fades)**:
    - Bare `GetGameInstance()` inside `HUDProgressBarController.OnInitialize()` returns invalid during save load, silently leaving `m_whiteFlashHudRoot` null so `ShowSubtitle()` and full-screen fades return early without mounting widgets.
    - **Verified Pattern**: Resolve `this.GetPlayerControlledObject().GetGame()` in `OnInitialize()`, register primarily from `@wrapMethod(BaseSubtitlesGameController) OnPlayerAttach(playerPuppet)` using `playerPuppet.GetGame()`, keep a belt-and-suspenders `EnsureWhiteFlashHudRootRegistered(this.GetRootCompoundWidget())` fallback in `healthbarWidgetGameController.OnUpdateHealthBarVisibility()`, and walk up to 16 parent hops in `RegisterWhiteFlashHudRoot` so overlays always mount on the topmost full-screen HUD layer root (never overwriting a full-screen root with an unparented `hops == 0` widget).
26. **Reversible `CrowdDensity` Throttling & Crash-Free Ambient Crowd Disposal (`EntityGameInterface.Destroy`)**:
    - Patch 2.51 PC `r6/config/settings/platform/pc/options.json` defines **two** `CrowdDensity` `ConfigVarListName` vars (`0=Low, 1=Medium, 2=High`, `update_policy: "immediately"`): visible `/graphics/performance` and legacy `/gameplay/performance`. Persist both original indices (`orig + 1` in `QuestsSystem` facts `edgerunners_snap_crowd_gfx` / `edgerunners_snap_crowd_gmpl`) before dropping to `0` (`Low`), and restore on fight exit, `OnRestored()`, `InitializeSessionState()`, `ResetAllStoryFacts()`, and teardown-safe `OnDetach()` (`UserSettings` + `QuestsSystem` only — zero `PreventionSpawnSystem` calls in `OnDetach()`).
    - Vanilla REDscript has **no** `Entity.Dispose()` (CET-only); use native `EntityGameInterface.Destroy(ent.GetEntity())` on the main thread (`OnEncounterMonitorTick`) strictly for verified ambient crowd entities (`veh.IsCrowdVehicle()` / `npc.IsCrowd()`). Before destroying a crowd vehicle, pre-scan `VehicleComponent.GetAllPassengers` + `GetDriverMounted`, abort if any occupant is non-crowd/protected, cleanly unmount (`WorkspotGameSystem.UnmountFromVehicle` + `StopNpcInWorkspot` + instant `IMountingFacility.Unmount`), and destroy crowd occupants first (`0` wanted stars, `0` floating drivers, `0` crashes). Spare empty non-traffic parked cars (`!veh.HasTrafficSlot() && !veh.HasPassengers()`) so the Falco-dead hijack fallback remains viable, and panic close bystanders (`<= 28m`) via `CrowdMemberComponent.ChangeFearStage(gameFearStage.Panic, false)` + `OnCrowdReaction(gamedataStimType.Gunshot)`.
27. **`CMesh.preloadLocalMaterialInstances` OOB Crash (`Cyberpunk2077.exe+0xDA3207`) & Dedicated `faraday.ent`**:
    - Patch 2.51's mesh material loader (`Cyberpunk2077.exe+0xDA3207`, `lock inc dword ptr [rax]`) iterates `CMesh.materialEntries` (`isLocalInstance == 1`) and indexes directly into `preloadLocalMaterialInstances[index]` whenever `preloadLocalMaterialInstances` is non-empty. If a GLB-imported mesh leaves stale `preloadLocalMaterialInstances` (e.g., `Count = 1`) while `localMaterialBuffer.materials` and `materialEntries` are replaced with `N > 1` slots (e.g., `faraday_triple_eye.mesh` with 4 slots `index = 0..3`), indices `1..3` read out-of-bounds heap memory and crash with `0xC0000005`.
    - **Verified Fix**: Always clear `$rc.preloadLocalMaterialInstances = @()` and `$rc.preloadExternalMaterials = @()` whenever replacing/appending `$rc.localMaterialBuffer.materials` in `tools/build_cast_archive.ps1`, and enforce in `[6/6]` round-trip checks that every `.mesh` with `preloadLocalMaterialInstances.Count > 0` satisfies `index < preloadLocalMaterialInstances.Count` for all local `materialEntries`. Also keep Faraday on dedicated `base\characters\appearances\edgerunners2076\faraday.ent` via `Character.Edgerunners2076_Faraday.entityTemplatePath` (avoiding in-place overrides of vanilla `q000_corpo_jenkins.ent`).

---

## 4. Quick-Lookup Verified 2.51 Records

| Category | Verified Vanilla 2.51 Records |
| --- | --- |
| **Cast Bases** | `Character.mq025_cesar` (David), `Character.songbird` (Lucy), `Character.q112_arasaka_netrunner` (Kiwi), `Character.Placide` (Maine), `Character.Panam`, `Character.Mitch`, `Character.Rogue`, `Character.Weyland`, `Character.q113_boss_smasher`, `Character.Silverhand` |
| **Wave Enemies** | `Character.arasaka_soldier1_ranged3_masamune_mah_rare`, `Character.arasaka_cyborg_franged3_shingen_wa_elite`, `Character.arasaka_netrunner_netrunner2_yukimura_wa_rare`, `Character.arasaka_ninja_fmelee3_mantis_wa_elite`, `Character.maxtac_melee_ma_elite`, `Character.maxtac_sniper_wa_elite`, `Character.maxtac_gunner_mb_elite`, `Character.maxtac_rifle_ma_elite` |
| **Status / Hacks** | `BaseStatusEffect.SandevistanBuff`, `BaseStatusEffect.JohnnySicknessHeavy`, `BaseStatusEffect.DefeatedWithRecover`, `BaseStatusEffect.BrainMeltQuestForceKill`, `BaseStatusEffect.ForceKill`, `GameplayRestriction.NoWeapons`, `GameplayRestriction.NoCombat`, `GameplayRestriction.ForceCrouch`, `GameplayRestriction.NoMovement`, `AIQuickHackStatusEffect.BeingHacked`, `AIQuickHack.HackOverheat` |
| **Loot Fallbacks** | `Items.sts_wat_kab_01_inhaler` (visible 3D injector prop), `MarketSystem.Money()` |
