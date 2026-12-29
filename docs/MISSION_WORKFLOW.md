# Edgerunners 2076 — Mission Authoring Playbook

Practical workflow for adding or modifying encounters, mappins, journal objectives, SMS/dialogues, loot props, NPCs, custom characters, TweakXL records, HUD widgets, ending hooks, and CET dev shortcuts. Complements [docs/ARCHITECTURE.md](ARCHITECTURE.md) (module map & phase specification) and [docs/QUESTFACT_REGISTRY.md](QUESTFACT_REGISTRY.md) (authoritative `edgerunners_*` QuestFact Registry).

> **Portability Rule**: Use relative repository paths only in tracked docs and scripts. Generated vanilla 2.51 indexes live locally under `tools/refs/vanilla_index/` (gitignored).

---

## 1. Repository & System File Map

| Relative Path | Ownership & Responsibility |
| --- | --- |
| `r6/scripts/Edgerunners2076/EdgerunnersConfig.reds` | Static tunables: timers, world `Vector4` anchors, trigger radii, HP/armor/resistances, defaults. |
| `r6/scripts/Edgerunners2076/EdgerunnersStateSystem.reds` | Enums, `EdgerunnersFacts` (`n"edgerunners_*"`), countdown `DelayCallback`s, `QuestsSystem` state transitions, `ResetAllStoryFacts()`, derived `q115`/credits facts. |
| `r6/scripts/Edgerunners2076/EdgerunnersMortalitySystem.reds` | `EdgerunnersRecords`, mortal cast stats/godmode stripping (marshaled onto main thread via `QueueRequest`), Panam/Mitch bleed-out, David 10% clamp, friendly-fire & quickhack hooks, `IsPrevention()`, threat rebalancing, and V's apartment safe-zone/wanted-wipe hooks. |
| `r6/scripts/Edgerunners2076/EdgerunnersMortalityRequests.reds` | Global-namespace (NO `module` header) `ScriptableSystemRequest` classes (`EdgerunnersPuppetStripGodModeRequest`, `EdgerunnersJohnnySuppressRequest`) required for REDengine C++ `"On" + GetClassName()` RTTI handler dispatch. |
| `r6/scripts/Edgerunners2076/EdgerunnersFeedbackSystem.reds` | Relic seizure, Faraday 3s netrunner trace/vehicle unmount/flatline, `ResolveLocalizedOrFallback`, centralized `PlayVoiceLine` / `StopActiveVoiceLine` + bottom-center `ShowSubtitle` (full-screen HUD root via `BaseSubtitlesGameController.OnPlayerAttach`), HUD warnings/popups/SMS, `MenuScenario_FinalBoards` hooks. |
| `r6/scripts/Edgerunners2076/EdgerunnersCastSystem.reds` | `PreventionSpawnSystem` cast spawner, attitude-isolated spawns, custom appearance scheduling, overhead/world mappin styling, nameplates/scanner, V preset dump, `QueryFilter` ground-safe teleports. |
| `r6/scripts/Edgerunners2076/EdgerunnersEncounterSystem.reds` | Encounter director: world progression watches, lazy proximity spawn/despawn, Badlands/Corpo Plaza/Afterlife/Gas Station/Maine/Lucy/Rebecca/Northside NCPD/Revenge Chase/V's Apartments scenes, `DialogChoiceHubs`, native `.journal` sync, QuestTracker HUD & Nocturne suppression. |
| `r6/scripts/Edgerunners2076/EdgerunnersTerminalConfigUI.reds` | Pure-REDscript `ComputerControllerPS` + `ComputerMainLayoutWidgetController` + `ComputerInkGameController` extension adding the `2076 CONFIG` OS tab between `MESSAGES` and `NET` on computers in all 5 of V's apartments (`MASOCHIST`/`FILTHY CASUAL` presets + 4 live toggles, rendered `inkRectangle` hit targets, zero `ScriptableSystem`). |
| `r6/tweaks/Edgerunners2076/edgerunners_npcs.yaml` | TweakXL character records (`Character.Edgerunners2076_*`), equipment groups, abilities, and custom appearance bindings. |
| `r6/tweaks/Edgerunners2076/edgerunners_items.yaml` | TweakXL quest/loot items (`Items.Edgerunners2076_*`) with `entityName`, `appearanceName`, and `LocKey#` refs. |
| `source/archive/edgerunners2076/localization/en-us/onscreens.json` | CR2W localization source (`secondaryKey` -> English text) packed into `Edgerunners2076_Loc.archive`. |
| `source/archive/edgerunners2076/journal/edgerunners2076.journal.json` | Native ArchiveXL quest objectives, map pins, and SMS contacts packed into `Edgerunners2076_Journal.archive`. |
| `source/archive/edgerunners2076/CUSTOM_ASSETS_BUILD_NOTES.txt` | Authoring notes for custom character `.ent`/`.app`/rig/hair/morph assets. |
| `archive/pc/mod/edgerunners2076.xl` | ArchiveXL manifest registering localization, journal, and world streaming resources alongside packed `.archive` bundles. |
| `tools/build_loc_archive.ps1` | Builds `archive/pc/mod/Edgerunners2076_Loc.archive` from `onscreens.json`. |
| `tools/build_journal_archive.ps1` | Validates `.journal.json`, emits Afterlife seat & H10 desk pill bottles (`edgerunners2076_h10_desk.streamingblock`) `worldStreamingSector`/`worldStreamingBlock`, packs `Edgerunners2076_Journal.archive`. |
| `tools/build_cast_archive.ps1` | Unified 5-character outfit/rig/morph/texture builder producing `archive/pc/mod/Edgerunners2076.archive`. |
| `tools/build_endgame_archive.ps1` | Patches vanilla `cyberpunk2077`, `act_1`, `q115_*` (incl. `q115_12c/11/12b/12d`), `q116_cyberspace`, `q203_*`, `q204_*`, and `final_boards` CR2W graphs/scenes into `archive/pc/mod/Edgerunners2076_Endgame.archive`. |
| `tools/build_audio_archive.ps1` | Builds `archive/pc/mod/Edgerunners2076_Audio.archive` (`cp_music.bnk` `70,843,579 B` with Mikoshi `445148059.wem`, 2 dead-event synced N54 News broadcasts `248854244`/`4407377.wem` on `BUS_Music_FinalBoards`, 24 Wave-1 direct pure-2D `vo`-bus `CAkSound` slots `207600001..207600024`, and 37 Wave-2 `CAkSound` slots `207600025..207600061` multiplexed under State-driven `CAkSwitchCntr 207690001`). |
| `tools/build_voice_pack.ps1` | Reusable multi-pack voice builder converting any 61-MP3 folder (`french-vanilla/`, `voice_mp3/`, or future Pack 3+) into a drop-in `Edgerunners2076_Voices_<Pack>.archive` (`207600001..207600061.wem` + 63-entry `onscreens_voice.json`). |
| `tools/build_vanilla_index.ps1` | Portable local-only generator writing 6 vanilla 2.51 indexes to `tools/refs/vanilla_index/`. |
| `tools/verify_phase1.ps1` | CI/verification gate checking REDscript (incl. Check 0 indoor teleport/probe guards), TweakXL, `.journal.json`, `.xl`, `.archive` (incl. Check 3A/3B/3C Cast, Journal, and Voice-Pack round-trips), fact registry parity, and CET harness system names. |
| `tools/run_live_tests.ps1` | Dev-only PowerShell 5.1 Game-in-the-Loop (GITL) live test runner (`-SelfTest`, `-Attach -Suite readonly`, `-LaunchGame -SaveFixture`, zero-overwrite save staging + zip backup + recovery journal, DPI-aware screenshots, log/crash diff). |
| `tools/cet_dev_harness/init.lua` + `scenarios.lua` | Dev-only Cyber Engine Tweaks overlay (39 buttons), sandboxed File-RPC v2, save-load controller capture, and 16 automated GITL scenarios (see `docs/TEST_MATRIX.md` & `tools/run_targeted_tests.ps1`). |
| `tools/refs/vanilla_index/` | Local-only (gitignored) Night City POIs, NPCs, status/quickhacks, items/weapons/clothing/props, abilities/rigs, and mappins/vehicles/stats. |

---

## 2. Build & Verification Loop

Run from repository root in Windows PowerShell (`powershell -NoProfile -ExecutionPolicy Bypass -File ...`):

| Command | When Required |
| --- | --- |
| `.\tools\build_loc_archive.ps1` | After any edit to `source/archive/edgerunners2076/localization/en-us/onscreens.json`. |
| `.\tools\build_journal_archive.ps1` | After any edit to `source/archive/edgerunners2076/journal/edgerunners2076.journal.json` or the Afterlife seat workspot. |
| `.\tools\build_cast_archive.ps1` | After any custom cast appearance, mesh, rig, morph, or texture change. |
| `.\tools\build_endgame_archive.ps1` | After any endgame/epilogue `.questphase` or `.scene` patch change (`Edgerunners2076_Endgame.archive`). |
| `.\tools\build_audio_archive.ps1` | After any Mikoshi soundtrack, news VO cue mix, or `cp_music.bnk` patch change (`Edgerunners2076_Audio.archive`). |
| `.\tools\build_voice_pack.ps1` | After any edit to `french-vanilla/`, `voice_mp3/`, `voice_txt/`, or when building a new drop-in voice pack `.archive` (`-VoiceDir`, `-PackName`, `-SubtitleMode`, `-OutArchiveDir`). |
| `.\tools\verify_phase1.ps1 -RunNegativeCompileTest -WolvenKitCheck` | **Always** before finishing any code, tweak, journal, loc, or CET harness change (must report `Completed with 0 warnings and 0 errors.` / `ALL PHASE 1 CHECKS PASSED.`). |
| `.\tools\run_live_tests.ps1 -SelfTest` | After any edit to `tools/run_live_tests.ps1` or `tools/cet_dev_harness/` (offline self-test against temp dirs; zero touch to `Saved Games` or `<GameDir>`). |
| `.\tools\run_live_tests.ps1 -Attach -Suite readonly` / `-LaunchGame -SaveFixture S1_Act1_PreAfterlife` | Optional live Game-in-the-Loop verification against the 5 frozen checkpoints (`S1`–`S5`; see `docs/LIVE_TEST_HARNESS.md`). |
| `.\tools\build_vanilla_index.ps1` | On-demand (or after a game patch) to refresh local `tools/refs/vanilla_index/` lookups. |

> **Archive Discipline**: Never drop loose `.json` files directly into `archive/pc/mod/`. Always edit under `source/archive/` and rebuild the corresponding `.archive`.

---

## 3. Step-by-Step Edit Checklists

### 3.1 New Encounter / World Scene
1. **Coordinates & Tunables (`EdgerunnersConfig.reds`)**: Add static `Vector4` anchors, trigger/spawn/despawn radii, and combat/timer constants. Check `tools/refs/vanilla_index/nightcity_pois.csv` first to avoid overlapping vanilla NCPD hustles or fast-travel terminals.
2. **State & Facts (`EdgerunnersStateSystem.reds`)**: Define every new `n"edgerunners_*"` fact helper in `EdgerunnersFacts`, reset it to `0` inside `ResetAllStoryFacts()`, and store all persistent state in `QuestsSystem` facts only (**zero `persistent let` fields**).
3. **Fact Registry Parity (`docs/QUESTFACT_REGISTRY.md`)**: Document every new `edgerunners_*` fact in `docs/QUESTFACT_REGISTRY.md` (enforced by `tools/verify_phase1.ps1`).
4. **Director Lifecycle (`EdgerunnersEncounterSystem.reds`)**:

| Lifecycle Hook | Responsibility |
| --- | --- |
| `RefreshWorldProgressionWatches()` | Registers/unregisters act waypoints and NCPD/optional pins from current `QuestsSystem` facts. |
| `OnEncounterMonitorTick()` | Polls player distance for lazy proximity spawns, objective triggers, HP-drop escalation, and out-of-range despawns. |
| `ResetTransientEncounterState()` | Cancels pending launches, despawns active wave/cast actors, clears choice hubs; preserves story facts & Ghost Ping. |
| `CleanupAllEncounters()` | Full scene teardown on reload/reset without leaving orphan mappins or stat modifiers. |
| `ResetAllStoryFacts()` | Resets every `edgerunners_*` fact to `0`, resets `.journal` entries to `Inactive`, restores Nocturne Op55N1. |

### 3.2 Mappin / NCPD Scanner Hustle / Native Journal Objective
- **Native NCPD Scanner POI Pin** (e.g., Northside Industrial Crane Dockyard Construction Site):
  1. Register via `MappinSystem.RegisterMappin(mappinData, worldPos)` with `mappinType = t"Mappins.StaticPointOfInterestMappinDefinition"`, `variant = gamedataMappinVariant.GangWatchVariant` (or `OutpostVariant` / `HiddenStashVariant`), and **`mappinData.active = true;`**.
  2. Leave `mappinData.scriptData` unset — **do NOT attach `EdgerunnersWorldPinData`**, or `CreateMappinUIProfile` will hijack its NCPD styling into a custom quest pin.
  3. On completion, unregister the pin, grant eddies via `MarketSystem.Money()`, and queue `NCPDJobDoneEvent`.
- **Custom World Quest Pin**: Attach `EdgerunnersWorldPinData` (`m_isPulsing`, custom label/color) so `CreateMappinUIProfile` routes it to `MappinUISpawnProfile.Always` + `WorldMappinUIProfile.Quest`.
- **Native ArchiveXL Journal Objective (with minimap GPS)**:
  1. Add the objective node and child `gameJournalQuestMapPin` (`enableGPS: 1`, verified permanent vanilla `#...` `NodeRef` in `reference.reference` with `offset = targetPos - vanillaNodePos`, `slotName: "UI_Interaction"`, `Mappins.QuestStaticMappinDefinition`) to `source/archive/edgerunners2076/journal/edgerunners2076.journal.json` and `tools/build_journal_archive.ps1`.
  2. Use **bare `secondaryKey` strings** (no `LocKey#` prefix) inside `.journal.json`; add matching entries to `onscreens.json`, wire `SyncEdgerunnersJournalStage()` / `ResetEdgerunnersJournalQuest()`, and rebuild both `Edgerunners2076_Journal.archive` and `Edgerunners2076_Loc.archive`.

### 3.3 SMS / Scrollable Conversation (`DialogChoiceHubs`)
1. **SMS Messages**: Add `contacts` -> conversation -> message/choice nodes in `edgerunners2076.journal.json` (bare keys) + `onscreens.json`, then rebuild Journal & Loc archives; or call `ShowSmsNotification()` / `ShowCustomQuestPopup()` with `ResolveLocalizedOrFallback()`.
2. **Scrollable In-World Conversation (`UIInteractions.DialogChoiceHubs`)**:
   - Allocate a unique `ActiveChoiceHubID` (active IDs: `207601` Afterlife Kiwi, `207602` Gas Station Kiwi, `207603` Ozob Apartment Hangout, `207604` Mikoshi Access Point, `207605` Mikoshi Service Exit at `(-1472.2, 100.4, -26.6)`, `207606` Mikoshi Arasaka Van Escape at `(-1483.9, 156.2, -26.7)`, `207607` H10 Coach Fred Boxing Bot Sparring, `207608` Mikoshi 3-Option Ending Choice (`Jack In` / `Leave as Johnny` / `Leave as V`), `207609` H10 Desk Misty's Pills (`Take Omega Blocker` / `Take Pseudoendotrizine`), `207610` Sunset Motel Rebecca Romance Trap, `207611` Sunset Motel Balcony Kiwi Romance Trap, `207612` Sunset Motel Lucy Romance Trap).
   - Build `ListChoiceHubData` (`activityState = EVisualizerActivityState.Active`) -> `ListChoiceData` (`inputActionName = n"None"`).
   - **Critical Order**: Write `ActiveChoiceHubID` and `SelectedIndex` to `UIInteractions` **before** writing `DialogChoiceHubs`, and keep the `InteractionUIBase.OnDialogsData` + `dialogWidgetGameController` wraps so C++ `DialogVisualizerLogic` does not wipe injected hubs:
     ```swift
     let hub: ListChoiceHubData;
     hub.id = 207604; // unique hub ID
     hub.activityState = EVisualizerActivityState.Active;
     let uiBb: ref<IBlackboard> = GameInstance.GetBlackboardSystem(gi).Get(GetAllBlackboardDefs().UIInteractions);
     uiBb.SetInt(GetAllBlackboardDefs().UIInteractions.ActiveChoiceHubID, hub.id, true);
     uiBb.SetInt(GetAllBlackboardDefs().UIInteractions.SelectedIndex, selectedIdx, true);
     uiBb.SetVariant(GetAllBlackboardDefs().UIInteractions.DialogChoiceHubs, ToVariant(hubsData), true);
     ```
   - Handle `ChoiceScrollUp` / `ChoiceScrollDown` / `ChoiceApply` inside `OnAction` (`IsButtonJustPressed`), and tear down on exit radius, choice selection, death, teleport, or `ResetTransientEncounterState()`.

### 3.4 Loot Prop / Container / Reward
1. **TweakXL Item Definition (`r6/tweaks/Edgerunners2076/edgerunners_items.yaml`)**:
   - Inherit from `$base: Items.QuestItem` with `LocKey#<secondaryKey>` for `displayName` / `localizedDescription`.
   - For **visible interactive 3D world loot props**, bind the verified medical injector mesh/appearance (do **not** use retired `SpawnItemDropOfManyItems` drop-bag presets — they fail to render reliably in 2.51):
     ```yaml
     Items.Edgerunners2076_CyberskeletonLimiterOverride:
       $base: Items.QuestItem
       entityName: base_injector_item
       appearanceName: injector___6
     ```
2. **World Prop Spawning (`EdgerunnersEncounterSystem.reds`)**:
   - Raycast the exact surface (`ProbeIndoorGroundZ` for Sunset Motel Room 102 floor `(1661.30, -788.40, 49.82)`; `ProbeGroundZ` for outdoor terrain via `SyncRaycastByQueryFilter` `Static`/`Terrain`/`PlayerBlocker`/`Collider`).
   - Spawn via `LootManager.SpawnItemDrop(player, ItemID.FromTDBID(trackedTdbid), dropPos, rot)` with `Quaternion.SetIdentity(rot)` and vanilla fallback `t"Items.sts_wat_kab_01_inhaler"`; snapshot `TransactionSystem.GetItemQuantity(player, trackedItemID)` at spawn to detect pickup.
3. **Rewards & Idempotency**: Grant items with `TransactionSystem.GiveItem`, eddies with `MarketSystem.Money()`, queue `NCPDJobDoneEvent` for NCPD payouts, and gate behind a one-shot `QuestsSystem` latch fact.

### 3.5 NPC Spawn / Attitude Isolation / Mortality
1. **Records & Outfits**: Define TweakXL clones in `r6/tweaks/Edgerunners2076/edgerunners_npcs.yaml` (check `tools/refs/vanilla_index/npc_records_by_faction.txt`), pack custom appearances via `build_cast_archive.ps1`, and add a vanilla fallback in `EdgerunnersCastSystem.ResolveSpawnRecordID()`.
2. **Spawning & Mortality**: Spawn via `PreventionSpawnSystem.RequestUnitSpawn` (`SpawnCastMemberAt`), call `StripGodMode()` + `ApplyMortalCastStats()`, and register roles in `EdgerunnersRecords` / `IsFriendlyFireTargetPuppet()`.
3. **Selective Aggro**: Use `SpawnIsolatedNeutralCastMemberAt()` (`SetAttitudeGroupUnsavable` + `AISquadHelper.LeaveAllSquads()` + mutual `EAIAttitude.AIA_Neutral`) to prevent `HelpAlly()` aggro bleed.

### 3.6 CET Dev Shortcut (`tools/cet_dev_harness/init.lua`)
1. Always defer mutations through 1-argument `queueAction(fn)` executed on `onUpdate` (never mutate game state directly inside ImGui draw callbacks):
   ```lua
   if ImGui.Button("Badlands Gauntlet") then
     queueAction(function()
       local enc = getSystem(EdgerunnersDev.encounterSystemName)
       if enc then enc:StartBadlandsDoubleGauntlet() end
     end)
   end
   ```
2. Use `EdgerunnersCastSystem` methods `TeleportToGroundSafe` (outdoors) or `TeleportToIndoorSafe` (interiors); use `DumpLive()` (`live_debug.txt`) and `Dump V Face` (`castSys:DumpPlayerAppearancePreset()`) for live diagnostics.
3. Keep the 5 module-qualified system names (`Edgerunners2076.Edgerunners{State,Mortality,Feedback,Cast,Encounter}System`) exact — `verify_phase1.ps1` validates them.

### 3.7 Custom Character / `.ent` / `.app` / Rig / Hair Dangle / Morphs
Reference: `tools/build_cast_archive.ps1` & `source/archive/edgerunners2076/CUSTOM_ASSETS_BUILD_NOTES.txt`.
- **Zero Fake `*_root` in `.app` (`Finalize-AppAppearance`)**: Bind components directly to the `.ent`'s real animated `root` (`controlBinding="AnimationControllerComponent"`), strip `AppearanceProxyMesh`, clear `parametersBuffer.parameterBuffers`, zero `meshProxy`, and rebuild `CruidDict`, `resolvedDependencies`, `AppearanceVisualController.appearanceDependency`, and unique `HandleId`/`HandleRefId`.
- **Petite / Body Scale Rig Swap (`Build-RebeccaEntJson`)**: Repoint `.ent` `root` to `woman_small.rig` and `deformations` + `resolvedDependencies` to `woman_small_deformations.rig`/`.animgraph` while keeping `AnimationControllerComponent`.
- **Dangle Hair & Close-Range LOD**: Parent hair `.mesh` to a `hair_dangle` `entAnimatedComponent` with `autoHideDistance: 50`, `LODMode: AlwaysVisible`, and `forceLODLevel: 0` (prevents hair vanishing `< 3m`); set `autoHideDistance: 0` on face makeup/seamfix meshes.
- **Morph Baking, Skin/Seamfix & Procedural Textures**: Use `Cb2076PwaMorphBaker` to bake `.morphtarget` onto Int16 mesh vertex buffers; pair porcelain skin with `t0_000_pwa_base__full_seamfix.mesh` (`female_01_ca_pale.mi`, `RGB(255,242,236)`, `TintScale: -0.72`); edit `.xbm` via WolvenKit `export` -> `System.Drawing` -> `import -k`; keep `.hp` `sampleCount = 127`.
- **Ripperdoc / Mirror V Preset Dump**: `EdgerunnersCastSystem.DumpPlayerAppearancePreset()` (+ `characterCreationBodyMorphMenu` wraps) dumps V's exact face/hair morph indices for cast authoring.

### 3.8 TweakXL YAML Patterns & Gotchas (`r6/tweaks/Edgerunners2076/*.yaml`)
- Clone vanilla records with `$base:` so vanilla NPCs/items stay untouched; consult `tools/refs/vanilla_index/{items_weapons_clothing,abilities_and_archetypes,world_mappins_vehicles_stats}.txt`.
- Use `!remove` to strip `Invulnerable`, `Immortal`, or `NPCStatPreset.VeryHighHealth`; use `!append-once` to add `Ability.HasSandevistanTier1` safely.
- Define custom loadouts inline via `$type: gamedataNPCEquipmentGroup_Record` / `gamedataNPCEquipmentItem_Record`.
- Use `LocKey#<key>` in YAML, `uiNameplate: UINameplate.QuestSettings`, `alternativeDisplayName` for custom cast names, and `buyPrice: []` for unsellable quest items. Always guard REDscript consumers with `TweakDBInterface.GetCharacterRecord`/`GetItemRecord` fallbacks.

### 3.9 QuestTracker HUD Injection & Live Progress Bar
- Listen to `QuestsSystem` fact counters (`edgerunners_hud_tracker_seq`, `edgerunners_david_seconds_left`, `edgerunners_kiwi_seconds_left`, `edgerunners_faraday_evac_active`, `edgerunners_faraday_evac_sec_left`) on `QuestTrackerGameController`, registering listeners + a weak `m_questTrackerCtrl` reference in `OnPlayerAttach`, `OnInitialize`, and `UpdateTrackerData` (never null `m_questTrackerCtrl` inside `ScriptableSystem.OnRestored()` or `ClearAllTrackingWithoutDespawn()`, which run after `OnInitialize()`).
- Attach custom `inkText` (`SetMargin(0.0, 82.0, 0.0, 0.0)`) and stacked combat timer bars (`m_edgerunnersFaradayCombatBarRow`, `SetMargin(0.0, 128.0, 0.0, 0.0)`) to `m_questTrackerContainer` (never `m_ObjectiveContainer`), and wrap `QuestTrackerObjectiveLogicController.SetData` + `UpdateEdgerunnersHealthBar`/`UpdateEdgerunnersTimerBar` to inject progress bars under `.journal` objectives.
- Hide `q115` visually without calling `JournalManager` synchronously inside tracker hooks.

### 3.10 Vehicle Unmount & Ending Movie (`MenuScenario_FinalBoards`) Hooks
- Before Embers burnout sequences (`EdgerunnersFeedbackSystem.reds`), call `ForceUnmountPlayerFromVehicleIfMounted()` (brake -> `WorkspotGameSystem.UnmountFromVehicle` + `StopNpcInWorkspot` -> `IMountingFacility.Unmount(isInstant=true)` -> reset `PlayerStateMachine` blackboard -> `0.15s` delay).
- For auto-opening ending credits over a fadeout without Escape, mirror vanilla `q115_death`: keep V alive at `1%` HP + `GodMode(Invulnerable)` + `block_death_menu = 1` + `0.60s` black overlay + `'dying'` FX + `ST_Loading_Screen_On_Set_State` (`-108 dB` VO mute), then trigger CR2W `questSwitchToScenario_NodeType(MenuScenario_FinalBoards, forceOpenDuringFadeout = 1)`. In `CreditsGameController`, resolve `GameInstance` via `this.GetPlayerControlledObject().GetGame()`, defer audio start to the exact first decoded video frame in `OnUpdate(timeDelta)`, advance the 2-report non-looping N54 News playlist via `inkWidgetRef.RegisterToCallback(n"OnVideoFinished")` + `OnUpdate` dual-guard, and exit via `MenuScenario_FinalBoards.OnCloseFinalBoardsRequest`/`OnBack`/`OnOpenPauseMenu` -> `MenuScenario_DeathMenu` (restoring `ST_Loading_Screen_Off_Set_State`).

---

## 4. 2.51 "Do Not Repeat" Engine Gotchas

- **REDscript 1.0.5 No-Migration Syntax (prevents modal migration popups)**: REDscript 1.0.5's `migration.rs` triggers a blocking modal dialog on only two patterns: (1) using `new StructName(...)` on a `struct` (such as `Vector2/3/4`, `EulerAngles`, `Quaternion`, `WorldPosition`, `WorldTransform`, `MountingSlotId`, `AIPositionSpec`, `MappinData`, `ListChoiceHubData`, `ListChoiceData`, `SimpleScreenMessage`) — use `StructName(...)` without `new` or field-initialize `let s: StructName;` (`new` is for `class` / `ref<T>` only); (2) referencing a non-`public` `enum` across modules — always declare `public enum`. Also assign struct return values (e.g., `let slot: MountingSlotId = VehicleComponent.GetDriverSlotID();`) to a local variable before accessing `.id` to avoid `INVALID_TEMP`.
- **Zero `persistent let` fields**: Persist everything as `Int32` `QuestsSystem` facts (`n"edgerunners_*"`) and document every fact in `docs/QUESTFACT_REGISTRY.md`.
- **Bare keys in `.journal.json`, `LocKey#` in `.yaml`**: ArchiveXL hashes bare `secondaryKey` strings in `.journal.json`; adding `LocKey#` there breaks lookup and fails `build_journal_archive.ps1`.
- **No synchronous `JournalManager` mutation inside `QuestTrackerGameController` hooks**: Causes a native `JournalManager` mutex deadlock.
- **Never attach `EdgerunnersWorldPinData` to native NCPD pins**: `CreateMappinUIProfile` hijacks NCPD styling into a custom quest pin.
- **Never mutate global `'friendly'` / `'neutral'` / `'hostile'` attitude groups**: Isolate selective-aggro NPCs with unique unsavable groups (`SetAttitudeGroupUnsavable`) + `AISquadHelper.LeaveAllSquads()`.
- **Wire `DamageSystem.SendDamageEvents`, `NPCPuppet.OnDeath`, AND HP-drop polling (`OnEncounterMonitorTick`) for escalation**: Guarantees 1-shots and rapid burst kills cannot bypass escalation triggers.
- **Override `ScriptedPuppet.IsPrevention()` -> `false` for tracked wave enemies**: Prevents MaxTac/prevention-tagged enemies from de-aggroing at 0 wanted stars.
- **Use `QueryFilter` (`Static`/`Terrain`/`PlayerBlocker`/`Collider`, `staticOnly = false`) + tight indoor raycasts + streaming settle polling**: Prefer `SyncRaycastByQueryFilter` (with `World Static` `staticOnly = false` fallback) over `World Static` `staticOnly = true` so Arroyo West terrain meshes hit on frame 1; use `+1.5m..-3.0m` (`ProbeIndoorGroundZ`) or `+2.0m..-3.0m` (`TeleportToIndoorSafe`) indoors, and poll terrain hits (`EdgerunnersLaunchPollRequest`) after cross-map teleports before spawning NPCs or starting clocks.
- **Keep Dead Apartment Corpses & Use Split `GameTime` Cooldown Facts**: When cleaning up V's apartment MaxTac raids on exit/reset, only call `pss.RequestDespawn` on living, undefeated units (`!IsDead() && !IsDefeated`) so corpses remain in V's apartment (`edgerunners_cfg_apt_maxtac_off` gates only high-cyberpsycho `>10` raids; Ozob's apartment raid always stays active). Store multi-day in-game cooldowns as split `(edgerunners_*_cd_set, _cd_day, _cd_sec)` `Int32` facts (`GameTime.Days` + `Hours*3600 + Minutes*60 + Seconds`) to avoid `Int32` overflow and `persistent let` fields.
- **Guard pre-Afterlife `edgerunners_david_dead` fallout**: `IsConstructionSiteEligible()` stays active until all 3 (`David`, `Rebecca`, `Lucy`) die or Kiwi resolves; pre-Afterlife `OnDavidDied()` skips Faraday SMS when `HoneypotExposed == 0 && KiwiBreachFailed == 0`.
- **Bare `GetGameInstance()` is invalid/null inside `inkMenuScenario` (`MenuScenario_*`) and `CreditsGameController`**: Never call bare `GetGameInstance()` in menu scenarios or `CreditsGameController`; pass `userData` markers or resolve `this.GetPlayerControlledObject().GetGame()` instead.
- **`PSMPostponedParameterScriptable(n"SceneTier")` requires wrapper `SceneTier`**: Always wrap `SceneTier1Data` in `let tier: ref<SceneTier> = new SceneTier(); tier.SetTierData(tierData);` — passing raw `SceneTier1Data` silently fails to drop `SceneTier`.
- **CR2W Journal `fileEntryIndex` (`3` vs `2`)**: `q203`/`q204` journal nodes require `fileEntryIndex = 3`, whereas `q115` uses `fileEntryIndex = 2`.
- **Wwise `ST_Bink` Mute & `BUS_Music_FinalBoards` (`0x2B4B8920`) + `wwtools.dll`**: Playing any `.bk2` sets Wwise `ST_Bink = ST_Bink_Playing` (`-204 dB` mute on `SFX_SP` + `Ambiences_SP`), whereas `BUS_Music_FinalBoards (0x2B4B8920)` is completely immune to `ST_Bink`, `ST_Loading_Screen`, `Dead_Yes`, `st_menu`, and `st_pause`. `tools\WolvenKit.Console\wwtools.dll` exports `get_wem_to_ogg_size` and `wem_to_ogg` (returns `1` on success, `0` on failure — use `get_wem_to_ogg_size` for exact byte length).
- **`PlayerPuppet.Kill` blocks CR2W `questSwitchToScenario_NodeType`**: Actual player death prevents CR2W scenario-switch nodes from opening `MenuScenario_FinalBoards`; keep the player alive at `1%` HP + `Invulnerable` + `block_death_menu = 1` (mirroring vanilla `q115_death`) before pulsing the CR2W trigger.
- **Safe-Zone Firearm Unlock requires `EquipmentSystemPlayerData` + `WeaponReadyListenerTransition`**: Wrapping `DefaultTransition` alone leaves firearms blocked in safe zones; also wrap `EquipmentSystemPlayerData.CheckWeaponAgainstGameplayRestrictions`, `WeaponReadyListenerTransition`, `DefaultTransition.IsInSafeSceneTier`, and `Tier2Locomotion*` / `ForceSafeState = false`.
- **Character Dialogue MUST Use `PlayVoiceLine` / `ShowSubtitle`, Never Toasts**: All 24 added character dialogue / spoken lines (Kiwi, Rebecca, Lucy, Ozob, Female/Male V) MUST route through `EdgerunnersFeedbackSystem.PlayVoiceLine(...)` -> `ShowSubtitle(...)` (mounted on the full-screen HUD layer root registered via `BaseSubtitlesGameController.OnPlayerAttach(playerPuppet)`, NOT bare `GetGameInstance()` in `HUDProgressBarController.OnInitialize()`!) — never `ShowOnscreenMessage` or `ShowWarningBanner`. Keep `Edgerunners2076_VO_*` LocKeys strictly in each drop-in voice pack's `onscreens_voice.json` (never in `Edgerunners2076_Loc.archive`, because `'L' < 'V'` in RED4 ASCII `.archive` priority), add `2.1s` anti-overlap delays before Rebecca/Lucy motel replies so V's gendered flirt line finishes cleanly, and keep Kiwi's Afterlife prompt gated on `!wasLive && !m_kiwiPreShardLineShown`.
- **Corpo Plaza Reversible Traffic & Crowd Throttling**: On `LaunchCorpoPlazaEncounterNow()`, snapshot both PC `CrowdDensity` vars (`/graphics/performance` and `/gameplay/performance`) into `edgerunners_snap_crowd_gfx`/`gmpl` (`orig + 1`) before dropping to `Low` (`0`), run periodic main-thread sweeps (`2.25s`, `65m`) that cleanly unmount crowd occupants before `EntityGameInterface.Destroy` (sparing parked cars for Falco-dead hijack fallback, panicking close peds `<= 28m`, protecting all cast/quest/prevention/AV/SUV entities), and restore on victory, defeat, retreat, cleanup, `OnRestored()`, `InitializeSessionState()`, `ResetAllStoryFacts()`, and teardown-safe `OnDetach()`.
- **Sighting Anchors, Radii, Self-Heal & 30s Hang-Around Jog**: Never place custom sighting anchors on vanilla `ma_*` NCPD Scanner Hustles (Lucy is relocated to open-street Japantown `(-642.24, 887.50, 19.91)`, clear of `ma_wbr_jpn_16`). Both Lucy and Rebecca use `50m`/`95m` spawn/despawn radii with 3-attempt missing-puppet self-heal (`6` ticks / `3.0s`, `!HasPendingSpawnForRole(role)`), wait `30.0s` (`FakePsychoHangAroundSeconds()`) strictly after `failed && !hostile && aliveSkirmish == 0`, then jog (`moveMovementType.Run`) toward Sunset Motel Room 102 and despawn at `> 65.0m` from V.
- **Strict Apartment Interior Sub-District Gating & H10 Extras**: Use `GetPlayerStrictApartmentInteriorIndex` (5 vanilla apartment sub-districts) for MaxTac raid arming/validation and Stage-2 Ozob spawning (preventing exterior fast-travel/hallway triggers). Normal partner raids (`30% / 10.0s`) require a live romance partner physically inside + `>10` vanilla cyberpsychos + not on cooldown + `CfgAptMaxTacOff == 0` (zero raids when alone); Ozob's raid (`100% / 10.0s`) requires only V + live Ozob strictly inside and is NEVER gated by cyberpsycho count, cooldown, or `CfgAptMaxTacOff`. H10 Boxing Bot spawns strictly when `strictIdx == 0` with `ReactionPresets.NoReaction`, `1.7m` / `2.2m` + `dZ <= 2.0m` prompt range, retry backoff, and immediate despawn on MaxTac raid; Ozob's apartment big sandwich uses `Items.Edgerunners2076_OzobSandwichBig` attached to `WeaponLeft` and dropped with `ProbeIndoorGroundZ` (never outdoor `ProbeGroundZ` or cross-district fabricated streamingsectors); H10 desk pills sit beside the ashtray (`Exterior`, `rldGridCell = 8491882`, `variantIndices = @(0)`, `persistentNodes.Count == 2 && variantNodes.Count == 0`).
- **Rebecca 23-Workspot Petite Rig & Lucy Indoor-Safe Approach**: `rebecca.ent` binds `rebecca_woman_small.rig` (ragdoll/parts/IK/retargets copied from `woman_base.rig`) and all 23 patched enemy takedown/disposal `.workspot`s include `rebecca_woman_small.rig` in `finalAnimsets[]` (enforced by Check 3A); `TeleportToLucyApproach()` uses `TeleportToGroundSafeInternal(..., true)` so V never snaps onto Japantown/Jig-Jig Street overpasses (enforced by Check 0).
- **Thread-Safe `NPCPuppet` Hooks & Deferred Spawn `TransactionSystem`**: Never mutate `ScriptableSystem` arrays/fields or call `DelaySystem` from `NPCPuppet.OnGameAttached`/`OnPostInitialize`/`OnAppearanceChangeFinishEvent`/`OnGodModeChanged` (`redDispatcher` worker threads) — marshal via global-namespace `ScriptableSystemRequest` (`EdgerunnersMortalityRequests.reds`). Never call `TransactionSystem` synchronously inside `PreventionSpawnSystem` `OnSpawnFinished` (`gameInventory+0xF0` is NULL) — defer via `DelayCallback` (`0.35s`).
- **Corpo Plaza Faraday & Destructible/Hackable Trauma Team AV (`04d_finish_faraday`)**: Keep Faraday (`(-1543.0, 249.0, 10.2)`, `25%` HP, `BaseStatusEffect.CrippledLegLeft`, non-player AoE suppressed) and the Trauma Team AV pad (`(-1532.0, 232.0, 10.6)`) within `~38–58m` of Corpo Plaza center so `PreventionSpawnSystem` does not auto-despawn Faraday (`DespawnCallback` isolated + `m_faradayLastPos`/`m_faradayLastHpPct` respawn recovery). Spawn `Vehicle.Edgerunners2076_TraumaAV` exclusively via an ArchiveXL `worldPopulationSpawnerNode` (`isVehicle = 1`, parked at `Z = -45.0` when idle—never `pss.RequestDespawn` on a world node and never `RequestAVSpawnAtLocation`/`RequestChaseVehicle`), track the Trauma medic by `m_traumaMedicReqID`, call `ExposeQuickHacks(true)` + post-finalization `SetActive()` once in `VehicleComponentPS.GetQuickHackActions`, clamp weapon damage monotonically (`45..600`) in `VehicleObject.OnHit`, guard State-5 AV destruction against entering State 6, and clear orphaned `edgerunners_faraday_evac_active` in `InitializeSessionState()` on mid-evac reload.
- **`gameJournalQuestMultiMapPin` Static-Offset Pins, Unconditional Proximity Triggers & Organic GITL Coverage**: Because ArchiveXL 1.29.0 `Extension.cpp:247` breaks non-zero `NodeRef`s on `gameJournalQuestMapPin` and native `MappinSystem` validates `references[0]` against `GlobalNodeIDPathRegistry` before calling `GetMappinData(hash)`, author all 12 quest map pins as **`gameJournalQuestMultiMapPin`** with `references: ["#mq033_the_star"]` (registered vanilla NodeRef far south in Biotechnica Flats `>2 km` from all Edgerunners objectives) and exact world `(X, Y, Z)` coordinates directly in `offset` (hits `Extension.cpp:520` -> `0ull` -> `Extension.cpp:255` static offset with `0.00m` drift and zero errors; enforced by `build_journal_archive.ps1`). Never gate organic encounter proximity auto-launches (such as Corpo Plaza `<= 65.0m` `Distance2D` in `OnEncounterMonitorTick()`) behind `m_hasActWaypointMappin` (which clears as soon as any native journal pin resolves). In GITL tests, assert exact `Distance2D <= 5–10m` on `cookedPos` (and active `livePos`) across **every** active objective pin (never `!= (0,0,0)` on 1 pin), wait for `UI_System.IsInMenu == false` after cross-map teleports so loading screens finish cleanly, and test organic proximity arrival (`corpo_plaza_organic_arrival`) without calling `Start*()` dev shortcuts.
