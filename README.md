# Cyberpunk 2077 — Edgerunners 2076 (Parallel Timeline Mod)

An open-source, logic-first parallel-timeline quest mod for *Cyberpunk 2077* (Patch 2.51).

## Architectural Principle
~90% of quest state transitions, countdown timers, mortal-ally tracking, Relic seizure triggers, and Misty's Rooftop (`q115`) / Embers exit-elevator lockouts live inside decoupled **REDscript (`.reds`)** systems. `QuestsSystem` facts are the single source of truth (zero `persistent` fields on `ScriptableSystem`), exposing deterministic Trigger, State, and Derived facts for WolvenKit `.questphase` and `.scene` graphs.

## Repository Layout
- `r6/scripts/Edgerunners2076/` — Core REDscript systems (`EdgerunnersConfig.reds`, `EdgerunnersStateSystem.reds`, `EdgerunnersMortalitySystem.reds`, `EdgerunnersFeedbackSystem.reds`, `EdgerunnersCastSystem.reds`, `EdgerunnersEncounterSystem.reds`).
- `r6/tweaks/Edgerunners2076/` — TweakXL YAML definitions (`edgerunners_items.yaml`, `edgerunners_npcs.yaml`).
- `archive/pc/mod/` — ArchiveXL localization manifest (`edgerunners2076.xl`). Packed `.archive` output lands here.
- `source/archive/edgerunners2076/` — Uncooked WolvenKit CR2W JSON localization sources (`onscreens.json`) for packing into `archive/pc/mod/edgerunners2076.archive`.
- `docs/` — Architecture, complete `QuestFact` registry, `q115` rooftop lockout matrix, and WolvenKit hook checklist (`ARCHITECTURE.md`).
- `tools/` — Non-mutating Phase 1 verification suite (`verify_phase1.ps1`) and dev-only CET test harness (`cet_dev_harness/init.lua`).

## Target Environment & Dependency Matrix

| Component | Target Version | Status | Notes |
| --- | --- | --- | --- |
| Cyberpunk 2077 | `2.51` | Verified | Stock `r6/cache/final.redscripts` compilation target |
| REDscript | `1.0.5` | Verified | Phase 1 compiles with zero Codeware/RED4ext APIs |
| Cyber Engine Tweaks (CET) | `1.39.0` | Verified | Used only by `tools/cet_dev_harness/init.lua` |
| ArchiveXL | `1.29.0-beta.1` | Verified | Loads `archive/pc/mod/edgerunners2076.xl` |
| TweakXL | `1.13.0-beta.1` | Verified | Loads `r6/tweaks/Edgerunners2076/edgerunners_items.yaml` |
| REDmod | `2.51` | Verified | Reference scripts/tweaks only (do not compile `.reds` with REDmod `scc.exe`) |
| WolvenKit / CLI | `10.x nightly` | Installed | Requires `.NET 10` x64 runtime for CLI packing |
| RED4ext | `1.32.0` | Pending | Not required for Phase 1 compilation |
| Codeware | `2.51` | Pending | Not required for Phase 1 compilation |

## Delivery Profile (Phase 1 + Phase 2)
- **Characters**: Mortal clones of Panam, Mitch, Rogue, and Weyland (`Character.Edgerunners2076_*`, stripping `Invulnerable`/`Immortal`/`VeryHighHealth` without mutating vanilla records), plus fixed-appearance Edgerunners crew proxies (`David` -> `mq025_cesar`, `Lucy` -> `songbird` [requires Phantom Liberty / EP1], `Maine` -> `Placide`, `Kiwi` -> `q112_arasaka_netrunner`).
- **Narrative & HUD Beats**: Text-only delivery via vanilla 2.51 `UI_Notifications` banners (with immediate English fallback until `.archive` is packed), real `StatusEffectSystem` Relic seizure / Embers lockdown sequences, and SMS/shard localization entries.

## Packing Localization into `.archive` (WolvenKit)
ArchiveXL loads `onscreens` entries from a cooked CR2W `JsonResource` inside a packed `.archive`, not from a loose `.json` file in `archive/pc/mod/`. Until `source/archive/edgerunners2076/localization/en-us/onscreens.json` is imported and packed into `archive/pc/mod/edgerunners2076.archive`, `LocKey#Edgerunners2076_*` strings in `edgerunners_items.yaml` will display their raw key names in-game.

If `.NET 10` x64 is installed in `%LOCALAPPDATA%\Microsoft\dotnet`:
```powershell
$env:DOTNET_ROOT = "$env:LOCALAPPDATA\Microsoft\dotnet"
.\tools\WolvenKit.Console\WolvenKit.CLI.exe convert deserialize ".\source\archive\edgerunners2076\localization\en-us\onscreens.json" -o ".\build\packed_raw\edgerunners2076\localization\en-us"
.\tools\WolvenKit.Console\WolvenKit.CLI.exe pack ".\build\packed_raw" -o ".\archive\pc\mod"
```
Rename or target the resulting archive as `archive/pc/mod/edgerunners2076.archive`.

## Offline Verification (Non-Mutating)
Run the Phase 1 verification harness (compiles `.reds` against a temporary shadow copy of 2.51 `final.redscripts` via `scc_lib.dll` with zero writes to the game folder):
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\tools\verify_phase1.ps1" -RunNegativeCompileTest -WolvenKitCheck
```

## Dev-Only CET Harness (Live Phase 2 Playtest & World Scouting)
Copy `tools/cet_dev_harness/` to `<Cyberpunk 2077>\bin\x64\plugins\cyber_engine_tweaks\mods\edgerunners2076_dev\` during playtesting (never ship `tools/` in release packages). Open the CET overlay to:
- Trigger and clear **Johnny's 8s Rage Relic Seizure** (live VFX + kneel + weapon/combat lock) and **4s Safe Preview Embers Neural-Kill**.
- Simulate **Panam/Mitch 7s Bleed-Out Countdowns** + Rescue before expiry, test HUD banners (`5.0 km` ghost ping, extraction warnings, triage), and toggle `enableAllyFriendlyFire`.
- Teleport via `TeleportationFacility` to **Badlands (Ground-Safe)** (FastTravel dataterm or terrain-raycasted snap), **Corpo Plaza**, **Misty's Rooftop**, or **Embers**, and click **Print V Position (`Vector4`)** to scout exact world coordinates for Phase 3 `.questphase` hooks.
- Use **Section 5 (Live Cast Spawner)** to spawn David, Lucy, Maine, Kiwi, Panam, Mitch, Rogue, Weyland, and Adam Smasher right in front of V with floating overhead nametags + Kiroshi scanner names, and clean them up with **Despawn All Cast**.
- Use **Section 6 (Playable Encounters)** to run the Act 1 split, real `20 INT` Kiwi BD breach, Badlands Double-Gauntlet (Arasaka -> MaxTac -> 2-minute unmarked drop bag extraction), Corpo Plaza AV-crash Smasher battle with tactical cover anchoring & `5.0 km` Badlands ghost ping, and the Embers exit-elevator trap.
