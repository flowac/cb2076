# Cyberpunk 2077 — Edgerunners 2076

A parallel-timeline quest, encounter, and world-reactivity mod for *Cyberpunk 2077* (Patch 2.51).

## Requirements
- **RED4ext** `1.32.0+`
- **REDscript** `1.0.5+`
- **TweakXL** `1.13.0+`
- **ArchiveXL** `1.29.0+`
- *(Zero Codeware or Audioware dependencies. Cyber Engine Tweaks is optional and dev-harness only.)*

## Repository Layout
- `r6/scripts/Edgerunners2076/` — 8 REDscript files: 5 `ScriptableSystem`s (`State`, `Mortality`, `Feedback`, `Cast`, `Encounter`), `Config`, `TerminalConfigUI` (native `2076 CONFIG` tab between `MESSAGES` and `NET` on all 5 apartment computers — `[ MASOCHIST ]` / `[ FILTHY CASUAL ]` presets & 4 live toggles), and global-namespace `MortalityRequests` (thread-safe `QueueRequest` marshaling). Zero `persistent let` fields; all persisted state lives in `QuestsSystem` facts (`edgerunners_*`).
- `r6/tweaks/Edgerunners2076/` — TweakXL NPC, vehicle, loot, H10 boxing bot, and item records.
- `archive/pc/mod/` — ArchiveXL manifest (`edgerunners2076.xl`) and packed `.archive` bundles (`Edgerunners2076` custom cast, `_Loc`, `_Journal` incl. H10 desk pill bottles & workspots, `_Endgame`, `_Audio` [Mikoshi + N54 News + 24 voice Wwise slots], `_Voices_FrenchVanilla` [default Nexus-safe hybrid voice pack: 9 offline text-prompted Qwen3-TTS VoiceDesign lines for Kiwi/Lucy/Rebecca + 15 vanilla basegame lines for Ozob/V], `_WorldCleanup`).
- `optional_voice_packs/` — Optional drop-in voice pack overrides (e.g., `Edgerunners2076_Voices_Chatterbox.archive` — ASCII `'C' < 'F'` automatically overrides `FrenchVanilla` when dropped into `archive/pc/mod/`).
- `source/archive/edgerunners2076/` — Uncooked localization (`onscreens.json`) and native `.journal` (`edgerunners2076.journal.json`) sources.
- `docs/` — [ARCHITECTURE.md](docs/ARCHITECTURE.md) (14-file module map & `q115`/endgame architecture), [QUESTFACT_REGISTRY.md](docs/QUESTFACT_REGISTRY.md) (authoritative `edgerunners_*` fact registry), [MISSION_WORKFLOW.md](docs/MISSION_WORKFLOW.md) (authoring playbook & REDscript 1.0.5 rules), [VANILLA_251_REF.md](docs/VANILLA_251_REF.md) (2.51 engine recipes), [LIVE_TEST_HARNESS.md](docs/LIVE_TEST_HARNESS.md) (dev-only GITL test harness & 5 save checkpoints), [TEST_MATRIX.md](docs/TEST_MATRIX.md) (change-to-test matrix), and [design.txt](design.txt) (narrative & feature spec).
- `tools/` — Archive builders (`build_*_archive.ps1`), non-mutating verification suite (`verify_phase1.ps1`), dev-only Game-in-the-Loop runner (`run_live_tests.ps1`), git-diff-aware auto-test dispatcher (`run_targeted_tests.ps1`), and optional CET dev harness (`tools/cet_dev_harness/{init,scenarios}.lua`).

## Recent Highlights
- **Petite Cast Rig & Takedowns**: Rebecca's custom `rebecca_woman_small.rig` preserves petite proportions with full ragdoll/parts/IK/retargets and exact-rig `finalAnimsets[]` entries across all 23 enemy takedown & disposal `.workspot` files.
- **Apartment Sandbox Polish**: H10 Coach Fred's boxing bot spawns strictly inside H10 (`strictIdx == 0`), stays `AIA_Friendly`/`Relaxed` (`ReactionPresets.NoReaction`), and despawns cleanly during MaxTac raids; Ozob holds and drops `Items.Edgerunners2076_OzobSandwichBig` onto apartment floors via `ProbeIndoorGroundZ`; Lucy's Japantown approach uses indoor-safe raycasting so V never snaps onto Jig-Jig Street overpasses.
- **Corpo Plaza "Finish off Faraday" & Trauma Team AV Extraction**: Optional objective `04d_finish_faraday` spawns wounded/crippled Faraday on the Arasaka-tower side of Corpo Plaza with a 60-second HUD countdown, Trauma Team escort/30s medic pickup, and a destructible + quickhackable Trauma Team AV (Emergency Brake stall & Self-Destruct, with post-timer mid-air shootdowns still counting as `Succeeded`).
- **Drop-In Multi-Pack Voice Acting (Zero Extra Deps)**: All 24 spoken character lines (Kiwi, Lucy, Rebecca, Ozob, Female/Male V) play natively on Wwise's root `vo` bus (`0x5B770C24`, controlled by Dialogue Volume) via 24 tail-appended pure-2D `CAkSound` slots (`207600001..207600024`) in `cp_music.bnk`. Ships with Nexus-safe hybrid `Edgerunners2076_Voices_FrenchVanilla.archive` by default (9 offline text-prompted `Qwen3-TTS-12Hz-1.7B-VoiceDesign` lines for Kiwi/Lucy/Rebecca + 15 vanilla Cyberpunk 2077 lines for Ozob/V), optional `Edgerunners2076_Voices_Chatterbox.archive`, and reusable `tools/build_voice_pack.ps1` so any custom voice pack can be built and dropped into `archive/pc/mod/` with zero REDscript or soundbank edits.
- **Dev-Only Game-in-the-Loop (GITL) Test Harness**: Automated offline gates (`verify_phase1.ps1` Check 0 indoor guards + Check 3A/3B/3C archive round-trips) paired with an optional CET 1.39 File-RPC harness (`tools/cet_dev_harness/{init,scenarios}.lua`), PowerShell runner (`tools/run_live_tests.ps1`), and git-diff-aware dispatcher (`tools/run_targeted_tests.ps1`) supporting `-SelfTest`, `-Attach -Suite readonly`, `-LaunchGame -SaveFixture`, and an anti-freeze hang checker across 16 automated scenarios and 5 frozen checkpoints (`S1`–`S5`). Zero end-user CET dependency.

## Build & Verify (Non-Mutating)
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build_loc_archive.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build_journal_archive.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build_endgame_archive.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build_audio_archive.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build_voice_pack.ps1 -VoiceDir french-vanilla -PackName FrenchVanilla -SubtitleMode FrenchVanilla -OutArchiveDir archive\pc\mod
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build_voice_pack.ps1 -VoiceDir voice_mp3 -PackName Chatterbox -SubtitleMode Script -OutArchiveDir optional_voice_packs
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\verify_phase1.ps1 -RunNegativeCompileTest -WolvenKitCheck
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\run_live_tests.ps1 -SelfTest
```
*(Building a custom 3rd voice pack: drop 24 MP3s named `kiwi_001.mp3..v_m_001.mp3` into a folder and run `.\tools\build_voice_pack.ps1 -VoiceDir <dir> -PackName <Name> -SubtitleMode Script` [or `-SubtitleMode CustomJson -SubtitleManifest <path.json>`], adding `-ArchivePrefix "!"` if co-installed alongside `FrenchVanilla` so ASCII load order prioritizes it.)*
*(All REDscript sources must target REDscript 1.0.5 syntax — never use `new` on structs and always declare `public enum`.)*
