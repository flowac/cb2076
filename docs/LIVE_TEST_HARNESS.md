# Edgerunners 2076 — Live Game-in-the-Loop (GITL) Test Harness

Automated live verification harness for **Cyberpunk 2077 (Patch 2.51)** combining:
1. **Offline Static Gates** (`tools/verify_phase1.ps1`) — zero game launch required, zero `<GameDir>` mutation. Includes brace-aware Check 0 indoor `TeleportToGroundSafe` / `ProbeGroundZ` guards and Check 3A/3B/3C packed Cast, Journal, and Voice-Pack archive round-trips (non-silent skip warning if `.NET 10` is absent).
2. **Modular CET 1.39 File-RPC & Scenario Engine** (`tools/cet_dev_harness/init.lua` + `tools/cet_dev_harness/scenarios.lua`) — dev-only, preserves all 39 existing manual ImGui overlay controls while isolating automated scenarios in `scenarios.lua` hot-reloaded live via pure `loadfile("scenarios.lua")()` on every `run_scenario` and `reload_scenarios` RPC (zero `require("scenarios")` / `package.loaded`).
3. **Hardened PowerShell Live Runner & Targeted Dispatcher** (`tools/run_live_tests.ps1` + `tools/run_targeted_tests.ps1`, see `docs/TEST_MATRIX.md`) — supports `-Attach`, `-LaunchGame -SaveFixture <name>`, `-WarmServe [-IdleTimeoutSec 600]` / `-WarmSend [-ReloadSave]` / `-WarmStatus` / `-StopWarm`, `-AllowDestructive`, `-SelfTest`, `-SyncHarness`, exclusive `Edgerunners207*Dev` staging from worktree + teardown purge (archiving logs into `test_results\<runId>\`), `Invoke-CpPruneTestResults -KeepLatestRuns 10`, `-HangThresholdSec` (default `25`s during scenarios, automatically raised to `Max(25, 60)`s during slow save loads/boot), `-MaxRunSeconds` (default `0` = auto-scaled `Max(360, 240 + N*(TimeoutSec+60))`), zero-overwrite `ManualSave-9xx` staging with `AutoSave`/`QuickSave`/`EndGameSave` zip backup & crash-recovery journal, `$launchedByRunner` safety guard (never force-kills a pre-existing user game unless `-ExitAfterRun`), `REDEngineErrorReporter`/`CrashReporter` cleanup, DPI-aware `CopyFromScreen` screenshots (with 64-pixel black-frame rejection captured before cleanup), `CreationTimeUtc` + first-line hash log diffing with benign allowlist, and `ReportQueue` crash detection. `init.lua`'s post-load readiness barrier tracks `EngineTime.ToFloat(Game.GetSimTime())` (instead of `GetGameTimeStamp()`) so time-of-day-frozen epilogue saves (`S5_Q204_Bus_Or_StevesDad`) load cleanly.

> **Runtime Dependency Guardrail**: The mod itself (`r6/scripts/Edgerunners2076/*.reds`, TweakXL, ArchiveXL, RED4ext) has **zero runtime dependency on CET**. The CET harness lives strictly in `tools/cet_dev_harness/` for local testing.

---

## 1. Setup & Prerequisites

1. **Duplicate CET Mod Folder Cleanup**:
   - Check `<GameDir>\bin\x64\plugins\cyber_engine_tweaks\mods\`. Ensure only **one** copy of the Edgerunners dev harness exists (e.g., `Edgerunners2076Dev\`, removing any older duplicate `Edgerunners2076\`).
   - `tools/run_live_tests.ps1` automatically detects duplicate harness folders and fails fast with remediation guidance unless `-CetModName <name>` is passed explicitly.
2. **Syncing the Harness**:
   - Pass `-SyncHarness` to copy both `tools/cet_dev_harness/init.lua` and `tools/cet_dev_harness/scenarios.lua` into the target CET mod directory before running tests.
3. **DPI-Aware Borderless Screenshots**:
   - Run Cyberpunk 2077 in **Windowed Borderless** mode on an unoccluded display. The runner calls `SetProcessDPIAware()` + `SetForegroundWindow()` + `Graphics.CopyFromScreen`, captures **before** scenario teardown/cleanup, and rejects near-black frames via an 8x8 (64-pixel) sample check.
4. **Save Safety, Shared Host Lock & Recovery Journal (`schemaVersion: 1`)**:
   - All live game runs (`run_live_tests.ps1 -LaunchGame` / `run_targeted_tests.ps1 -RunLive`) MUST be wrapped through the shared host lock broker `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tools\cp_lock.ps1 run -LockProfile gitl_live_test -Worktree <Worktree> -AcquireTimeoutSeconds 600 -MaxRunSeconds 900 -Command ...` (thin shim to `..\cp-devkit\tools\cp_lock.ps1`) so concurrent worktrees never contend for `Cyberpunk2077.exe` or `Saved Games`. Option 1 direct-launch autodetect blocks `gitl_live_test` (and `blender_mcp_session`/`tts_gpu_gen`/`deploy_to_gamedir.ps1`) with exit `21` whenever an unmanaged `Cyberpunk2077.exe` is running or within its 30s post-exit Steam Cloud cooldown (`%LOCALAPPDATA%\cp_broker\state\human_activity.json`).
   - `-LaunchGame -SaveFixture <name>` picks the first **unused** `ManualSave-900..ManualSave-999` slot (never overwrites existing user saves), copies fixture files verbatim (no `metadata.9.json` rewriting), zip-backups existing `AutoSave-*`/`QuickSave-*`/`PointOfNoReturnSave-*`/`EndGameSave-*` into `%LOCALAPPDATA%\cp_broker\saves\backups\<run_id>.zip`, atomically writes `%LOCALAPPDATA%\cp_broker\saves\active_save_journal.json` (`schemaVersion: 1`, with `runMaxEndUtcTicks`) before launch, and **forces `-ExitAfterRun`** so the fixture session exits before recovery runs.
   - Scenarios listed in `$ScenarioReloadsSaveMap` (e.g., `save_reload_mid_encounter_resilience`) can safely trigger `QuickSave()` via `scenarioHelpers.triggerQuickSave()` and reload `"latest_quicksave"` mid-scenario (`init.lua` shared `buildLoadSaveSteps` with `-AllowLoadingSkipPulse $true`, `Max($HangThresholdSec, 60)`, and `Max($TimeoutSec, 180)`): `active_save_journal.json` deletes newly created `QuickSave-*` folders and restores any overwritten-in-place `QuickSave-*` from zip on exit (verified offline by `-SelfTest`).
   - If `Cyberpunk2077.exe` is already running when `-LaunchGame -SaveFixture` is invoked, the runner refuses unless `-AllowDestructive` is passed (preventing accidental `GotoMainMenu` on an unsaved playthrough).
   - If a run is killed or the game outlives exit wait, `active_save_journal.json` is preserved (never overwritten by a second run — staging throws until the game closes and recovery completes). Once the game exits, the next invocation automatically replays the journal to remove the staged `ManualSave-9xx` and newly created volatile autosaves while restoring any rotated-out or in-place overwritten pre-existing autosaves from the zip backup — subject to the fail-closed `HUMAN_SAVE_GUARD` (exit `23`), which refuses replay without touching human saves if `human_activity.json`, post-run `ManualSave-0..899`, or post-`runMaxEndUtcTicks` volatile saves indicate intervening human play.
5. **Anti-Freeze Hang Checker & Streaming Settle Timing**:
   - Inside `Invoke-CetRpc`, `Test-ProcessHangState` monitors both Windows `Process.Responding` and `gitl_ready.json` heartbeat freshness (CET writes heartbeats every `0.5s` while a task is active). Active scenarios enforce `-HangThresholdSec` (`25s` default); initial boot and `load_save` use `Max($HangThresholdSec, 60)` to avoid false positives on heavy modded loads. If a hang or `-MaxRunSeconds` ceiling hits, `Stop-CyberpunkProcessForced` terminates `Cyberpunk2077.exe` (and any `REDEngineErrorReporter`/`CrashReporter` processes) in `finally` before save-journal recovery—only when `$launchedByRunner -or $ExitAfterRun` so pre-existing manual sessions are protected.
   - Cross-map teleport scenarios wait for `UI_System.IsInMenu == false` inside `waitTeleportArrivalStep` (so long-distance loading screens finish before scenario timers tick) and include a `~2.0–2.5s` world-streaming settle delay after arrival (and `~3.5s` when asserting freshly mounted `QuestTrackerGameController` HUD bars).

---

## 2. CLI Examples

Run from the repository root in Windows PowerShell. *(Note: when passing multiple comma-separated names to `-Scenarios a,b`, invoke `.\tools\run_live_tests.ps1 ... -Scenarios a,b` directly inside PowerShell—not via `powershell.exe -File ... -Scenarios a,b`, which coerces `a,b` into a single string instead of a `string[]`.)*

### Offline Verification (No Game Required)
```powershell
# Full offline REDscript + TweakXL + ArchiveXL + packed Cast/Journal round-trip check
.\tools\verify_phase1.ps1 -RunNegativeCompileTest -WolvenKitCheck

# Offline self-test (Resolve-CetHarnessModDir, log truncation/allowlist diff, save staging/journal recovery, destructive gate, black-frame detector, dead-process fail-fast, hang detector)
.\tools\run_live_tests.ps1 -SelfTest
```

### Attach Mode (Game Already Running)
```powershell
# Read-only scenarios only (safe on any save — default destructive gate protects your playthrough)
.\tools\run_live_tests.ps1 -Attach -Suite readonly

# Sync init.lua + scenarios.lua and run destructive scenarios explicitly on a disposable save
.\tools\run_live_tests.ps1 -Attach -SyncHarness -AllowDestructive -Suite smoke
```

### Cold-Boot Mode (`-LaunchGame` + Disposable `ManualSave-9xx` + Per-Scenario Isolation)
```powershell
# Stage gitignored tools/test_saves/S1_Act1_PreAfterlife into an unused ManualSave-9xx slot,
# boot, reload clean fixture between destructive scenarios, and restore Saved Games on exit
.\tools\run_live_tests.ps1 -LaunchGame -SaveFixture S1_Act1_PreAfterlife -Suite act1 -ExitAfterRun

# Auto-select & run required offline gates + live S1..S5 spot checks for current git changes (see docs/TEST_MATRIX.md)
.\tools\run_targeted_tests.ps1 -DryRun
.\tools\run_targeted_tests.ps1 -RunLive
```

### Warm Inner-Loop Mode (`-WarmServe` / `-WarmSend` / `-WarmStatus` / `-StopWarm`)
```powershell
# 1. Start one warm session inside a single outer cp_lock gitl_live_test lease (reserves 75s graceful teardown margin)
.\tools\cp_lock.ps1 run -LockProfile gitl_live_test -AcquireTimeoutSeconds 600 -MaxRunSeconds 900 -Command powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tools\run_live_tests.ps1 -WarmServe -SaveFixture S1_Act1_PreAfterlife

# 2. Iterate rapidly (~2-8s per batch, live scenarios.lua hot-reload, mode="warm" in report.json)
.\tools\run_live_tests.ps1 -WarmStatus
.\tools\run_live_tests.ps1 -WarmSend -Scenarios weapon_lockout_hygiene
.\tools\run_live_tests.ps1 -WarmSend -ReloadSave -Scenarios lucy_tp_clearance
.\tools\run_live_tests.ps1 -WarmSend -SaveFixture S3_PreCorpoPlaza_PostBadlands -Scenarios s3_timer_bars

# 3. Stop cleanly (archives logs, recovers save journal, purges all Edgerunners207*Dev dirs, prunes test_results to 10)
# Note: binary changes (.reds/.yaml/.archive) require -StopWarm -> deploy_to_gamedir.ps1 -> fresh run; final sign-off requires cold -LaunchGame -ExitAfterRun.
.\tools\run_live_tests.ps1 -StopWarm
```

---

## 3. Built-In Automated Scenarios (`tools/cet_dev_harness/scenarios.lua`)

| Scenario | Destructive | Suite(s) | What It Verifies |
| --- | --- | --- | --- |
| `weapon_lockout_hygiene` | No | `readonly`, `smoke`, `act1`, `post_kiwi`, `reunion`, `endgame`, `all` | `IsModWeaponLockoutActiveNow() == false`, `block_death_menu == 0`, zero lingering `NoWeapons`/`NoCombat`/`ForceCrouch`/`NoMovement` status effects (fails closed on `pcall` errors), and exact `Distance2D <= 10.0m` across **every** active `phase_main` journal pin (all 9 objectives including `04d_finish_faraday`, zero `(0,0,0)` or >1km drift). |
| `lucy_tp_clearance` | Yes | `smoke`, `act1`, `all` | `TeleportToLucyApproach()` settles within `<= 3.5m` Z of `GetLucyAnchorPosition()`, fresh `GetLastGroundSnapInfo()` (`succeeded=true`, `indoorOnly=true`), upward `SpatialQueriesSystem` headroom clear, and when eligible verifies `lucyLive=true`, `IsLucyHoodieEncounterActive() == true`, `ShouldLucyWearNetrunnerSuit() == false`, and `app=lucy_edgerunner`. |
| `h10_bot_and_raid` | Yes | `smoke`, `act1`, `all` | H10 interior spawns exactly `trackedCount=1`, `dupCount=0`, `AIA_Friendly` boxing bot (`GetH10BoxingBotDebugState()`), `DevTriggerApartmentMaxTacRaid()` despawns bot + spawns `4` zero-star MaxTac, captures pre-cleanup screenshot, then `CleanupApartmentRaidEncounter()` clears living units. |
| `ozob_apt_sandwich` | Yes | `post_kiwi`, `all` | Stage-2 Ozob in H10 attaches `Items.Edgerunners2076_OzobSandwichBig` (`slotHasBig=true`), `DevDropOzobApartmentBigSandwich()` drops it (`dropped=true`, `slotHasBig=false`), and `GetLastOzobSandwichDropZ()` is within `<= 0.35m` of Ozob's floor Z. |
| `rebecca_guts_and_revenge` | Yes | `act1`, `all` | All Foods Rebecca (`GetLiveRebeccaPuppet()`) kill sets dead/done facts, records `GetLastGutsDropEntityID()`, and fires `TriggerReginaLucyWarningSmsNow()` + `StartRevengeAmbushTest()`. |
| `motel_reunion_and_traps` | Yes | `reunion`, `all` | Post-Corpo-Plaza Sunset Motel reunion spawns crew, matches SUV state against `edgerunners_getaway_suv_destroyed` (`GetMotelReunionDebugState()`), asserts `IsLucyHoodieEncounterActive() == false` & `ShouldLucyWearNetrunnerSuit() == true`, and verifies live Lucy's appearance matches `ShouldLucyWearDavidJacket()` (`lucy_david_jacket` vs `lucy_netrunner`). |
| `s3_timer_bars` | No | `reunion` | Read-only check verifying `DavidCountdownActive/SecondsLeft` and `KiwiCountdownActive/SecondsLeft` tick down over `2.5s` and both HUD timer bars (`davidBarVis=true`, `kiwiBarVis=true` via `GetCountdownTimerDebugState()`) render before `motel_reunion_and_traps`. |
| `faraday_trauma_av` | Yes | `reunion`, `all` | 11 live checks: optional objective `04d_finish_faraday` (`Active` -> `Succeeded`), wounded/crippled Faraday + hackable Trauma Team AV (`Vehicle.Edgerunners2076_TraumaAV`) at Arasaka-side Corpo Plaza, real `VehicleComponentPS.GetQuickHackActions` returning active `VehicleExplodeClassHack` & `VehicleForceBrakesClassHack` (`explodeActive=true`, `brakeActive=true`), `DamageTraumaAvTest(500.0)` reducing the `2500 -> 2000` HP pool, live HUD countdown bar (`Faraday Evac: 0:XX` -> `AV Leaving!`), brake-stall `+15s` handler (`TriggerFaradayBrakeStallTest`), liftoff climb (`state=4`, `avZ > 12m`), and post-timer mid-flight detonation handler (`SelfDestructTraumaAvTest`) recording `edgerunners_faraday_killed == 1`. |
| `corpo_plaza_organic_arrival` | Yes | `reunion`, `all` | On `S3_PreCorpoPlaza_PostBadlands`, asserts all 5 active objectives (`03b_save_kiwi`, `04_corpo_plaza`, `04b_meet_hanako_embers`, `04c_arasaka_distraction`, `04d_finish_faraday`) report exact `cookedPos` & live pin within `<= 5.0m` of target anchors and `Distance2D(04_corpo_plaza, 04d_finish_faraday) <= 50.0m` (`~37.8m`), then teleports V to the SE ring road `(-1516, 268, 10)` **without calling `StartCorpoPlazaEncounter()`** and verifies `OnEncounterMonitorTick()` organically activates Corpo Plaza (`IsCorpoPlazaActive() == true`) and spawns live David, Adam Smasher, wounded/crippled Faraday, and Trauma Team AV before cleanup. |
| `corpo_plaza_crowd_throttle` | Yes | `reunion`, `all` | On `S3_PreCorpoPlaza_PostBadlands`, launches Corpo Plaza combat and verifies both `/graphics/performance` & `/gameplay/performance` `CrowdDensity` indices drop to `Low` (`0`) with `orig + 1` snapshot facts (`edgerunners_snap_crowd_gfx`/`gmpl`), organic traffic/ped sweeps run (`sweeps >= 1`) with zero wanted stars and all protected entities (Getaway SUV, Trauma AV, Faraday, cast) untouched, cleanup restores original indices + zeroes snapshots, and simulated mid-fight save/reload leaks recover via `RestoreCorpoPlazaCrowdDensity()`. |
| `config_toggles_and_resurrection` | Yes | `act1`, `all` | Teleports to Vik's Clinic, acquires live tracked vendor (`GetSampleTrackedVendorPuppet()`), flips `edgerunners_cfg_mortal_vendors_off`, asserts real `IsNpcProtectedByMortality(npc)` transitions (`true` -> `false`), then restores original flags. |
| `epilogue_optout_restore` | Yes | `endgame`, `all` | `RestoreWorldAfterEndingOptOut()` + `DevToggleMikoshiMusic()` round-trip; asserts `edgerunners_epilogue_freeroam_restored == 1`, `SceneTier <= 1`, `q116_cyberspace_active == 0`, `air_traffic_off == 0`. |
| `badlands_extraction_timers` | Yes | `post_kiwi`, `all` | `StartBadlandsExtraction()` locks saving (`IsSavingLocked() == true`), `CompleteBadlandsExtraction()` latches idempotent `edgerunners_extraction_outcome == 2`, and `RequestDavidStabilization()` activates `edgerunners_ghost_ping_active == 1`. |
| `johnny_pill_vanilla_spotcheck` | Yes | `act1`, `all` | On `S1_Act1_PreAfterlife`, verifies both 3D H10 desk pill bottles (`omegaEnt/pseudoEnt/omegaVis/pseudoVis=true`) and `hub 207609` live, triggers Pseudoendotrizine (`poss=1`, `Character.Player_Puppet_Base`, `postSup=false`), asserts zero hardlocks & all vanilla quests intact, persists `poss=1` across teleport to Viktor's Clinic (`vendor=true`, `vehRestr=false`), and restores `poss=0` via Omega Blocker. |
| `post_ending_playability_spotcheck` | Yes | `q204` | On `S5_Q204_Bus_Or_StevesDad` (`ManualSave-36`), snapshots real vanilla `q204` restrictions, runs `RestoreWorldAfterEndingOptOut()` + `0.45s` deferred weapon restore, asserts all 9 epilogue restrictions cleared, `poss=1` preserved, full vanilla ammo caps (`999/999/200/175`), Slot-0 weapon equipped (`eqSlot0=true`, Malorian fallback), Tier-A Johnny quests cleaned (`activeTierAJohnny=0`), Steve live on Pacifica stairs, Viktor accessible, and H10 desk pill bottles hidden (`omegaVis=false`, `pseudoVis=false`, `hubLive=false`). |
| `voice_pack_parity` | No | `readonly` | Detects active voice pack (`FrenchVanilla` or `Chatterbox`) via `GetActiveVoicePackId()`, verifies `GetMotelFlirtChoiceText()` (`Edgerunners2076_VO_v_001`), plays representative slots across all 5 voices (`kiwi_001`, `lucy_003`/`004`, `rebecca_003`, `ozob_001`/`013`, `v_f_001`/`v_m_001`), and asserts exact pack-specific subtitle text, sound event name, incrementing `count`, and mounted `EdgerunnersSubtitleRoot` (`subMounted=true`). |
| `char_visual_rebecca`, `char_visual_kiwi`, `char_visual_lucy`, `char_visual_lucy_hoodie`, `char_visual_david_cybskel` | Yes | explicit `-Scenarios` | Sunlit outdoor cast visual verification (`S1` for Rebecca/Kiwi/Lucy Netrunner/Lucy Hoodie via `DevSetForceLucyHoodie`, `S3` for David Cyberskeleton v7 + pre-fight `david_martinez` gate) asserting exact `app=*` + outfit routing flags and capturing pre-cleanup visual screenshots. |
| `char_anim_rebecca`, `char_anim_kiwi`, `char_anim_lucy`, `char_anim_lucy_hoodie`, `char_anim_david_cybskel` | Yes | explicit `-Scenarios` | Sunlit outdoor Move -> Real Stealth Grapple/Takedown -> Ground Ragdoll animation & skinning checks (`S1` for Rebecca/Kiwi/Lucy Netrunner/Lucy Hoodie) plus Corpo Plaza 4/4 thruster-strip -> Cyberskeleton ragdoll + close-up forearm shot (`ragdoll_closeup`) on `S3` for David. |
| `kiwi_afterlife_to_vik_loop` | Yes | `act1`, `e2e_act1`, `all` | Organic Afterlife booth arrival -> hub `207601` + `VO_kiwi_001` -> low-INT refusal check -> `ConfirmLiveDialogHubChoice(207601, 0)` -> spiked-BD knockout -> indoor Vik Clinic wakeup -> `+3h10m` clock advance -> organic `edgerunners_post_test_kiwi_apology_sent == 1` + exact `<= 10m` active journal pins. |
| `badlands_gauntlet_to_s3_loop` | Yes | `post_kiwi`, `e2e_post_kiwi`, `all` | Organic Sunset Motel courtyard arrival (`<= 26m`, zero `StartBadlandsDoubleGauntlet()`) -> organic W1 -> W2 -> W3 clear -> Room 102 `CyberskeletonLimiterOverride` pickup -> `ApexCounterICEDaemon` -> live David/Kiwi countdown decrement + exact `<= 10m` S3 journal pins. |
| `corpo_plaza_full_resolution_loop` | Yes | `reunion`, `e2e_reunion`, `all` | Organic SE ring road arrival (`<= 65m`) -> `CrowdDensity == 0`, live David/Smasher/Falco SUV (`driverMounted=true`), Smasher HP scaling -> Smasher defeat -> `CrowdDensity` restore + SUV boarding (`state >= 3`) -> Sunset Motel `>= 130m` bubble latch -> reunion spawn + Lucy `lucy_david_jacket`. |
| `motel_romance_traps_edgecases` | Yes | `reunion`, `e2e_reunion`, `all` | Post-Corpo-Plaza Sunset Motel reunion romance traps via organic hubs: Lucy (`207612`, jacket strip + transmog lock + Relic seizure + single jacket drop on death `CountNearbyDavidJacketDrops == 1`), Kiwi (`207611`, `VO_kiwi_002`, 12m walk-away -> Vik Clinic TP + `+10` pity eddies + `FormatKiwiDynamicSmsPreview`), Rebecca (`207610`, `VO_rebecca_003` -> shotgun flatline with zero Embers fact mutation). |
| `psycho_nonlethal_and_walk_edgecases` | Yes | `act1`, `e2e_act1`, `all` | Lucy indoor approach (`app=lucy_edgerunner`) -> non-lethal KO halts `lucyHang` without setting `edgerunners_lucy_dead` -> `> 95m` despawn alive; All Foods Rebecca kill -> `CountNearbyGutsDrops(12.0) == 1` + Regina warning countdown -> organic Revenge Ambush launch with `GetLiveRevengeLucyPuppet()` wearing `lucy_netrunner`. |
| `apartment_raid_and_config_edgecases` | Yes | `act1`, `e2e_act1`, `all` | H10 exterior (`strictIdx=-1`, no raid) vs strict interior (`strictIdx=0`, single friendly boxing bot, no raid alone); H10 computer `er2076_config` tab exposure; Ozob raid bypasses `CfgAptMaxTacOff == 1` (4 MaxTac at 0 stars, bot despawned); `ApplyMortalRomancesToggle` round-trip & 2-day `GameTime` cooldown advance. |
| `save_reload_mid_encounter_resilience` | Yes | `reunion`, `e2e_reunion`, `all` | Organic Corpo Plaza launch -> step `~72m` out of combat -> `triggerQuickSave()` -> reload `"latest_quicksave"` while encounter/SUV/AV are live (proves `OnDetach()` zero crash!) -> `OnRestored()` restores `CrowdDensity` + arms `needsCorpoRespawn=true` -> re-enter `<= 65m` for clean organic relaunch. |
| `embers_trap_and_steve_branches` | Yes | `endgame`, `q204`, `e2e_endgame`, `e2e_q204`, `all` | Fixture-adaptive: on `S4` tests real Embers lift `GoToFloor` bypass (`CfgEmbersTrapOff=1`) vs Faraday trace/burnout (`CfgEmbersTrapOff=0`); on `S5` tests Pacifica stairs Steve cry workspot, `> 90m` despawn, Deluze & Tensor `WeaponLeft` guitar workspots, and permanent death on kill + return. |

---

## 4. Frozen Manual Save Checkpoints (`tools/test_saves/`, gitignored)

Copy these 5 frozen manual saves from `%USERPROFILE%\Saved Games\CD Projekt Red\Cyberpunk 2077\` into `tools/test_saves/<CheckpointName>/` (gitignored) to cover the full mod matrix:

| Checkpoint Folder | Source Save | State & Coverage |
| --- | --- | --- |
| **`S1_Act1_PreAfterlife`** | `ManualSave-29` | Act 1 free-roam (`q101_done>=1` / `q001_ripperdoc_done>=1`), `edgerunners_* == 0`. Covers: Afterlife Kiwi, All Foods Rebecca Guts drop + Regina SMS/Revenge Chase, Japantown Lucy TP, Maine Arroyo psycho, Construction Site NCPD, H10 Desk pills & Boxing Bot, `2076 CONFIG`, weapon unlock. |
| **`S2_PostKiwi_PreBadlands`** | `ManualSave-34` | Post-Kiwi shard inspect (3h wait done in apt), `q103` started. Covers: Ozob apt sandwich & raids, Sunset Motel sandwich rig, Badlands 3-wave gauntlet + extraction/Ghost Ping, Save Kiwi gas station. |
| **`S3_PreCorpoPlaza_PostBadlands`** | `ManualSave-35` | Post-Badlands (`edgerunners_badlands_gauntlet_cleared=1`), pre-Corpo Plaza. Covers: Corpo Plaza Smasher HP scaling, 10s AV triage, David clamp/Mitch bleed-out, getaway SUV -> Sunset Motel crew reunion & romance traps. |
| **`S4_PreEmbers_q115`** | `PointOfNoReturnSave-9` | `02_meet_hanako` Active (`q115` open), `q110_done>=1`. Covers: Faraday 3s trace -> burnout -> `MenuScenario_FinalBoards`, `EmbersTrapOff` bypass, direct Reaper assault, Smasher Skip -> Mikoshi 1st-run & Repeat Raid, `q203`/`q204` opt-out. |
| **`S5_Q204_Bus_Or_StevesDad`** | `ManualSave-36` | Inside Johnny's apartment in `q204`. Covers: real CR2W `q204` bail-out without replaying Mikoshi. |
