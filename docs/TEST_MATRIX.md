# Edgerunners 2076 — Change-to-Test Matrix

Authoritative map of which offline gates, archive rebuilds, and live Game-in-the-Loop (GITL) scenarios must run whenever a given file or system changes.

> **Auto-Run Dispatcher**: Instead of choosing commands manually, run `tools/run_targeted_tests.ps1`:
> ```powershell
> # Preview exact tests required for current git changes
> powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\run_targeted_tests.ps1 -DryRun
>
> # Run required offline gates only (zero game launch)
> powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\run_targeted_tests.ps1
>
> # Run required offline gates + every matched live S1..S5 GITL batch
> powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\run_targeted_tests.ps1 -RunLive
>
> # Target explicit file path(s)
> powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\run_targeted_tests.ps1 -RunLive -Files r6/scripts/Edgerunners2076/EdgerunnersFeedbackSystem.reds
> ```

---

## 1. Mandatory Offline Gates (Always Non-Mutating)

| Touched Paths | Required Archive Rebuild(s) | Required Offline Gate(s) |
| --- | --- | --- |
| `r6/scripts/Edgerunners2076/*.reds` | *(none)* | `.\tools\verify_phase1.ps1 -RunNegativeCompileTest -WolvenKitCheck` |
| `r6/tweaks/Edgerunners2076/*.yaml` | *(none)* | `.\tools\verify_phase1.ps1 -RunNegativeCompileTest -WolvenKitCheck` |
| `source/archive/edgerunners2076/localization/en-us/onscreens.json` or `tools/build_loc_archive.ps1` | `.\tools\build_loc_archive.ps1` | `.\tools\verify_phase1.ps1 -RunNegativeCompileTest -WolvenKitCheck` |
| `source/archive/edgerunners2076/journal/edgerunners2076.journal.json` or `tools/build_journal_archive.ps1` | `.\tools\build_journal_archive.ps1` | `.\tools\verify_phase1.ps1 -RunNegativeCompileTest -WolvenKitCheck` (enforces Check 3B) |
| `tools/build_cast_archive.ps1` | `.\tools\build_cast_archive.ps1` | `.\tools\verify_phase1.ps1 -RunNegativeCompileTest -WolvenKitCheck` (enforces Check 3A) |
| `tools/build_endgame_archive.ps1` | `.\tools\build_endgame_archive.ps1` | `.\tools\verify_phase1.ps1 -RunNegativeCompileTest -WolvenKitCheck` |
| `tools/build_audio_archive.ps1` | `.\tools\build_audio_archive.ps1` | `.\tools\verify_phase1.ps1 -RunNegativeCompileTest -WolvenKitCheck` (enforces Check 3C `70,840,356 B` `cp_music.bnk`) |
| `tools/build_voice_pack.ps1`, `french-vanilla/`, `voice_mp3/`, `voice_txt/` | `.\tools\build_voice_pack.ps1` (FrenchVanilla -> `archive/pc/mod`, Chatterbox -> `optional_voice_packs`) | `.\tools\verify_phase1.ps1 -RunNegativeCompileTest -WolvenKitCheck` (enforces Check 2 & Check 3C voice pack parity) |
| `docs/ARCHITECTURE.md` (fact registry) | *(none)* | `.\tools\verify_phase1.ps1 -RunNegativeCompileTest -WolvenKitCheck` (100% fact parity) |
| `tools/run_live_tests.ps1`, `tools/run_targeted_tests.ps1`, `tools/cet_dev_harness/{init,scenarios}.lua` | *(none)* | `.\tools\run_live_tests.ps1 -SelfTest` + PS AST / Lua balance + `run_targeted_tests.ps1 -DryRun` |

---

## 2. Live GITL Spot-Check Matrix (`S1`–`S5` Frozen Checkpoints)

Every live run uses `.\tools\run_live_tests.ps1 -LaunchGame -SaveFixture <Fixture> -Scenarios <Scenarios> -ExitAfterRun` (zero-overwrite `ManualSave-9xx` staging + anti-freeze hang checker + baseline-diffed log/crash check).

| Area / Files Changed | Checkpoint(s) | Required Live GITL Scenario(s) | What Is Verified Live |
| --- | --- | --- | --- |
| **H10 Desk Misty's Pills & Pre-Mikoshi Johnny Light Swap** (`EdgerunnersEncounterSystem.reds`, `EdgerunnersConfig.reds`, `EdgerunnersMortalityRequests.reds`, `edgerunners2076_h10_desk`, `build_journal_archive.ps1`) | `S1_Act1_PreAfterlife` | `johnny_pill_vanilla_spotcheck` | Both 3D H10 pill bottles captured & visible (`omegaEnt/pseudoEnt/omegaVis/pseudoVis=true`), `hub 207609` live, Pseudoendotrizine -> blue `'Possessed'` HUD + `poss=1` + `Player_Puppet_Base` + zero hardlocks + all vanilla quests & Viktor vendor intact, Omega Blocker -> `poss=0`. |
| **Post-Ending (`q204`) Playability, Weapon/Ammo Restore, Steve & Post-Mikoshi Johnny Suppression** (`EdgerunnersFeedbackSystem.reds`, `EdgerunnersStateSystem.reds`, `EdgerunnersMortalitySystem.reds`, `build_endgame_archive.ps1`) | `S5_Q204_Bus_Or_StevesDad` (`q204` suite), `S4_PreEmbers_q115` (`endgame` suite) | `post_ending_playability_spotcheck`, `epilogue_optout_restore`, `weapon_lockout_hygiene` | Real `q204` opt-out strips all 9 epilogue restrictions, preserves `poss=1`, refills ammo (`999/999/200/175`), equips Slot-0 weapon (`eqSlot0=true`, Malorian fallback), cleans Tier-A Johnny quests (`activeTierAJohnny=0`), spawns Steve on Pacifica stairs, keeps Viktor accessible, hides H10 pill bottles (`omegaVis=false`, `pseudoVis=false`, `hubLive=false`). |
| **Corpo Plaza "Finish off Faraday" & Destructible/Hackable Trauma Team AV** (`EdgerunnersEncounterSystem.reds`, `EdgerunnersStateSystem.reds`, `EdgerunnersMortalitySystem.reds`, `edgerunners_npcs.yaml`, `build_journal_archive.ps1`) | `S3_PreCorpoPlaza_PostBadlands` | `faraday_trauma_av`, `corpo_plaza_organic_arrival`, `s3_timer_bars` | 11 Faraday/AV checks (`04d_finish_faraday`, wounded/crippled Faraday, `worldPopulationSpawnerNode` Trauma AV, active QuickHacks, 2500->2000 weapon damage, HUD bar, brake stall, mid-air shootdown) + organic ring-road proximity spawn (`corpo_plaza_organic_arrival`, zero `StartCorpoPlazaEncounter()` shortcut) & exact `<= 5m` S3 pin accuracy. |
| **Corpo Plaza Reversible Traffic & Crowd Throttling** (`EdgerunnersEncounterSystem.reds`, `EdgerunnersStateSystem.reds`, `EdgerunnersConfig.reds`) | `S3_PreCorpoPlaza_PostBadlands` | `corpo_plaza_crowd_throttle` | Drops both `/graphics/performance` & `/gameplay/performance` `CrowdDensity` vars to `Low` (`0`) during `m_corpoPlazaActive`, snapshots originals (`edgerunners_snap_crowd_gfx`/`gmpl`), executes organic periodic sweeps (`sweeps >= 1`) with zero wanted stars and all protected actors (Getaway SUV, Trauma AV, Faraday, cast) intact, restores on cleanup, and heals simulated mid-fight save/reload leaks. |
| **David/Kiwi Timers, Journal GPS Pins & Sunset Motel Reunion** (`EdgerunnersEncounterSystem.reds`, `EdgerunnersStateSystem.reds`, `edgerunners2076.journal.json`, `build_journal_archive.ps1`) | `S3_PreCorpoPlaza_PostBadlands` | `weapon_lockout_hygiene`, `s3_timer_bars`, `corpo_plaza_organic_arrival`, `motel_reunion_and_traps` | Every active journal pin verified within `<= 5–10m` of its exact anchor (zero `(0,0,0)` or >1km drift, `04_corpo_plaza` <-> `04d_finish_faraday` `~37.8m`); organic Corpo Plaza proximity arrival without `Start*()` dev shortcuts; David & Kiwi timers decrement live with visible HUD bars; post-Smasher Sunset Motel crew reunion & SUV state match facts. |
| **Stage-1 Cyberpsychos (Lucy Indoor TP, Rebecca Petite Rig & Guts Drop + Revenge Chase)** (`EdgerunnersCastSystem.reds`, `EdgerunnersEncounterSystem.reds`, `build_cast_archive.ps1`) | `S1_Act1_PreAfterlife` | `lucy_tp_clearance`, `rebecca_guts_and_revenge` | Indoor-safe Japantown TP headroom/ground-snap clear; All Foods Rebecca single Guts drop + Regina warning SMS + Revenge Ambush arming. |
| **H10 Apartment Boxing Bot, MaxTac Raids & Ozob Apartment Sandwich** (`EdgerunnersEncounterSystem.reds`, `EdgerunnersCastSystem.reds`, `build_journal_archive.ps1`) | `S1_Act1_PreAfterlife`, `S2_PostKiwi_PreBadlands` | `h10_bot_and_raid`, `ozob_apt_sandwich` | Single friendly H10 boxing bot (`dupCount=0`), despawns cleanly on MaxTac raid; Ozob attaches & drops `Items.Edgerunners2076_OzobSandwichBig` flush on apartment floor. |
| **Badlands Extraction Timers & Ghost Ping** (`EdgerunnersStateSystem.reds`, `EdgerunnersEncounterSystem.reds`) | `S2_PostKiwi_PreBadlands` | `badlands_extraction_timers` | Saving locked during extraction, idempotent outcome latch, Ghost Ping activation. |
| **Mortal Vendors / Romances / `2076 CONFIG` Toggles & Safe-Zone Weapons** (`EdgerunnersMortalitySystem.reds`, `EdgerunnersTerminalConfigUI.reds`) | `S1_Act1_PreAfterlife` | `config_toggles_and_resurrection`, `weapon_lockout_hygiene` | Real vendor protection flips live on toggle and restores cleanly; zero lingering weapon/combat/movement restrictions. |
| **Voice Pack Audio & Subtitle Parity** (`EdgerunnersFeedbackSystem.reds`, `EdgerunnersEncounterSystem.reds`, `build_audio_archive.ps1`, `build_voice_pack.ps1`, `Edgerunners2076_Voices_*.archive`) | `S1_Act1_PreAfterlife` | `voice_pack_parity`, `weapon_lockout_hygiene` | Detects active pack (`FrenchVanilla` or `Chatterbox`), fires representative voice lines across all 5 voices (`kiwi_001`, `lucy_003`/`004`, `rebecca_003`, `ozob_001`/`013`, `v_f_001`/`v_m_001`), verifies exact pack-specific subtitle text + `Edgerunners2076_VO_v_001` motel flirt choice + mounted `EdgerunnersSubtitleRoot` + incrementing `playCount` + zero new log/crash errors. |

---

## 3. Suite Shorthands (`tools/run_live_tests.ps1 -Suite <name>`)

| Suite | Target Fixture | Scenarios Included |
| --- | --- | --- |
| `readonly` | Any live save (`-Attach`) | `weapon_lockout_hygiene`, `voice_pack_parity` |
| `smoke` | `S1_Act1_PreAfterlife` | `weapon_lockout_hygiene`, `lucy_tp_clearance`, `h10_bot_and_raid` |
| `act1` | `S1_Act1_PreAfterlife` | `weapon_lockout_hygiene`, `lucy_tp_clearance`, `h10_bot_and_raid`, `rebecca_guts_and_revenge`, `config_toggles_and_resurrection`, `johnny_pill_vanilla_spotcheck` |
| `post_kiwi` | `S2_PostKiwi_PreBadlands` | `weapon_lockout_hygiene`, `ozob_apt_sandwich`, `badlands_extraction_timers` |
| `reunion` | `S3_PreCorpoPlaza_PostBadlands` | `weapon_lockout_hygiene`, `s3_timer_bars`, `faraday_trauma_av`, `corpo_plaza_organic_arrival`, `corpo_plaza_crowd_throttle`, `motel_reunion_and_traps` |
| `endgame` | `S4_PreEmbers_q115` | `weapon_lockout_hygiene`, `epilogue_optout_restore` |
| `q204` | `S5_Q204_Bus_Or_StevesDad` | `weapon_lockout_hygiene`, `post_ending_playability_spotcheck` |
