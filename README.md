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
- `archive/pc/mod/` — ArchiveXL manifest (`edgerunners2076.xl`) and packed `.archive` bundles (`Edgerunners2076` custom cast, `_Loc`, `_Journal` incl. H10 desk pill bottles & workspots, `_Endgame`, `_Audio`, `_WorldCleanup`).
- `source/archive/edgerunners2076/` — Uncooked localization (`onscreens.json`) and native `.journal` (`edgerunners2076.journal.json`) sources.
- `docs/` — [ARCHITECTURE.md](docs/ARCHITECTURE.md) (fact registry), [MISSION_WORKFLOW.md](docs/MISSION_WORKFLOW.md) (authoring playbook & REDscript 1.0.5 rules), [VANILLA_251_REF.md](docs/VANILLA_251_REF.md) (2.51 engine recipes), and [design.txt](design.txt) (narrative & feature spec).
- `tools/` — Archive builders (`build_*_archive.ps1`), non-mutating verification suite (`verify_phase1.ps1`), and optional CET dev harness (`tools/cet_dev_harness/init.lua`).

## Build & Verify (Non-Mutating)
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build_loc_archive.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build_journal_archive.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build_endgame_archive.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build_audio_archive.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\verify_phase1.ps1 -RunNegativeCompileTest -WolvenKitCheck
```
*(All REDscript sources must target REDscript 1.0.5 syntax — never use `new` on structs and always declare `public enum`.)*
