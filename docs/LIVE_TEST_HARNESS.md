# Edgerunners 2076 — Live Game-in-the-Loop (GITL) Test Harness

Automated live verification harness for **Cyberpunk 2077 (Patch 2.51)** combining:
1. **Offline Static Gates** (`tools/verify_phase1.ps1`) — zero game launch required, zero `<GameDir>` mutation. Includes brace-aware Check 0 indoor `TeleportToGroundSafe` / `ProbeGroundZ` guards and Check 3A/3B/3C packed Cast, Journal, and Voice-Pack archive round-trips (non-silent skip warning if `.NET 10` is absent).
2. **Modular CET 1.39 File-RPC & Scenario Engine** (`tools/cet_dev_harness/init.lua` + `tools/cet_dev_harness/scenarios.lua`) — dev-only, preserves all 39 existing manual ImGui overlay controls while isolating automated scenarios in `scenarios.lua` (`require("scenarios")`).
3. **Hardened PowerShell Live Runner & Targeted Dispatcher** (`tools/run_live_tests.ps1` + `tools/run_targeted_tests.ps1`, see `docs/TEST_MATRIX.md`) — supports `-Attach`, `-LaunchGame -SaveFixture <name>`, `-AllowDestructive`, `-SelfTest`, `-SyncHarness`, `-HangThresholdSec` (default `25`s during scenarios, automatically raised to `Max(25, 60)`s during slow save loads/boot), `-MaxRunSeconds` (default `0` = auto-scaled `Max(360, 240 + N*(TimeoutSec+60))`), zero-overwrite `ManualSave-9xx` staging with `AutoSave`/`QuickSave`/`EndGameSave` zip backup & crash-recovery journal, `$launchedByRunner` safety guard (never force-kills a pre-existing user game unless `-ExitAfterRun`), `REDEngineErrorReporter`/`CrashReporter` cleanup, DPI-aware `CopyFromScreen` screenshots (with 64-pixel black-frame rejection captured before cleanup), `CreationTimeUtc` + first-line hash log diffing with benign allowlist, and `ReportQueue` crash detection. `init.lua`'s post-load readiness barrier tracks `EngineTime.ToFloat(Game.GetSimTime())` (instead of `GetGameTimeStamp()`) so time-of-day-frozen epilogue saves (`S5_Q204_Bus_Or_StevesDad`) load cleanly.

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
4. **Save Safety & Recovery Journal**:
   - `-LaunchGame -SaveFixture <name>` picks the first **unused** `ManualSave-900..ManualSave-999` slot (never overwrites existing user saves), copies fixture files verbatim (no `metadata.9.json` rewriting), zip-backups existing `AutoSave-*`/`QuickSave-*`/`EndGameSave-*` into `tools/test_results/save_backups/<run_id>.zip`, writes `tools/test_results/active_save_journal.json` before launch, and **forces `-ExitAfterRun`** so the fixture session exits before recovery runs.
   - If `Cyberpunk2077.exe` is already running when `-LaunchGame -SaveFixture` is invoked, the runner refuses unless `-AllowDestructive` is passed (preventing accidental `GotoMainMenu` on an unsaved playthrough).
   - If a run is killed or the game outlives exit wait, `active_save_journal.json` is preserved (never overwritten by a second run — staging throws until the game closes and recovery completes). Once the game exits, the next invocation automatically replays the journal to remove the staged `ManualSave-9xx` and newly created volatile autosaves while restoring any rotated-out or in-place overwritten pre-existing autosaves from the zip backup.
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

---

## 3. Built-In Automated Scenarios (`tools/cet_dev_harness/scenarios.lua`)

| Scenario | Destructive | Suite(s) | What It Verifies |
| --- | --- | --- | --- |
| `weapon_lockout_hygiene` | No | `readonly`, `smoke`, `act1`, `post_kiwi`, `reunion`, `endgame`, `all` | `IsModWeaponLockoutActiveNow() == false`, `block_death_menu == 0`, zero lingering `NoWeapons`/`NoCombat`/`ForceCrouch`/`NoMovement` status effects (fails closed on `pcall` errors), and exact `Distance2D <= 10.0m` across **every** active `phase_main` journal pin (all 9 objectives including `04d_finish_faraday`, zero `(0,0,0)` or >1km drift). |
| `lucy_tp_clearance` | Yes | `smoke`, `act1`, `all` | `TeleportToLucyApproach()` settles within `<= 3.5m` Z of `GetLucyAnchorPosition()`, fresh `GetLastGroundSnapInfo()` (`succeeded=true`, `indoorOnly=true`), upward `SpatialQueriesSystem` headroom clear, and `lucyLive=true` when eligible. |
| `h10_bot_and_raid` | Yes | `smoke`, `act1`, `all` | H10 interior spawns exactly `trackedCount=1`, `dupCount=0`, `AIA_Friendly` boxing bot (`GetH10BoxingBotDebugState()`), `DevTriggerApartmentMaxTacRaid()` despawns bot + spawns `4` zero-star MaxTac, captures pre-cleanup screenshot, then `CleanupApartmentRaidEncounter()` clears living units. |
| `ozob_apt_sandwich` | Yes | `post_kiwi`, `all` | Stage-2 Ozob in H10 attaches `Items.Edgerunners2076_OzobSandwichBig` (`slotHasBig=true`), `DevDropOzobApartmentBigSandwich()` drops it (`dropped=true`, `slotHasBig=false`), and `GetLastOzobSandwichDropZ()` is within `<= 0.35m` of Ozob's floor Z. |
| `rebecca_guts_and_revenge` | Yes | `act1`, `all` | All Foods Rebecca (`GetLiveRebeccaPuppet()`) kill sets dead/done facts, records `GetLastGutsDropEntityID()`, and fires `TriggerReginaLucyWarningSmsNow()` + `StartRevengeAmbushTest()`. |
| `motel_reunion_and_traps` | Yes | `reunion`, `all` | Post-Corpo-Plaza Sunset Motel reunion spawns crew and matches SUV state against `edgerunners_getaway_suv_destroyed` (`GetMotelReunionDebugState()`). |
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
