# Edgerunners 2076 — Phase 1 Architecture, QuestFact Registry & q115 Matrix

## 1. Logic-First Architecture & Core Invariants

1. **Single Source of Truth (`QuestsSystem`)**:
   - `EdgerunnersStateSystem` stores **zero `persistent` fields** and **zero persisted `DelayID`s**.
   - All quest progression, countdown state, ally mortality, runtime config (`edgerunners_cfg_friendly_fire`), and ending lockouts are stored exclusively as `Int32` `QuestsSystem` facts.
2. **Zero-Default Vanilla Compatibility**:
   - Every derived `q115`, credits-suppression, and Embers trap fact defaults to `0 = vanilla behavior` (`1` = hide/lockout/skip/arm). Unplayed or pre-mod saves behave identically to stock Cyberpunk 2077.
3. **Timer Ownership & Save Locking Contract**:
   - **REDscript owns both countdown clocks** (120s Badlands extraction and 10s Corpo Plaza AV triage) via `DelaySystem` 1-second `DelayCallback` ticks writing `edgerunners_extraction_seconds_left` / `edgerunners_triage_seconds_left`.
   - Future WolvenKit `.questphase` graphs MUST **only write Trigger facts** and **read Derived/State facts**—never run a parallel `TimeLimit` node that could race REDscript.
   - `EdgerunnersStateSystem.IsSavingLocked()` returns `true` while either countdown is active. On session restore (`OnPlayerPuppetAttached` / `OnRestored`), active countdowns defensively re-arm from their saved `*_seconds_left` fact.
   - `isAffectedByTimeDilation = true` is intentionally enabled on the Badlands extraction clock so Sandevistan time dilation aids the 2-minute gamble.
4. **Vanilla 2.51 Zero-Dependency Compilation**:
   - Phase 1 `.reds` compiles cleanly against stock Cyberpunk 2077 2.51 `final.redscripts` using only `ScriptableSystem`, `QuestsSystem`, `DelaySystem`, and `PlayerSystem` (no Codeware or RED4ext runtime APIs).
   - Canonical module-qualified system lookup: `n"Edgerunners2076.EdgerunnersStateSystem"`.

---

## 2. Complete `QuestFact` Registry

Facts are strictly partitioned into **Trigger** (written by WolvenKit `.questphase` / CET harness; listened to by REDscript), **State** (written by REDscript transitions), and **Derived** (computed solely by `SyncRooftopAndCreditsFacts()`, read by `.questphase`).

### 2.1 Act 1 Split & Badlands Honeypot

| Fact Name | Category | Values | Writer | Purpose |
| --- | --- | --- | --- | --- |
| `edgerunners_act1_path` | State | `0` unset, `1` solo Smasher first, `2` Maine's crew Day 1 | REDscript | Act 1 binary timeline split |
| `edgerunners_honeypot_exposed` | State | `0` / `1` | REDscript | Kiwi spiked BD or 15 INT inspection revealed Badlands trap |
| `edgerunners_honeypot_bypass_15int` | State | `0` / `1` | REDscript | Player used 15 Intelligence netrunner inspection on Kiwi's shard |
| `edgerunners_kiwi_breach_failed` | State | `0` / `1` | REDscript | `1` when player slotted Kiwi's shard without inspecting or failed 15 INT check (knocks V out -> Vik's clinic -> Falco SMS -> Corpo Plaza without override) |
| `edgerunners_badlands_gauntlet_cleared` | State | `0` / `1` | REDscript | Arasaka hit squad + MaxTac drop cleared |
| `edgerunners_kiwi_gas_station_active` | State | `0` / `1` | REDscript | `1` while optional post-Badlands Save Kiwi gas station dumpster ambush is armed |
| `edgerunners_kiwi_saved` | State | `0` / `1` | REDscript | `1` once V defeats the 2 Badlands Wraith goons while Kiwi survives |
| `edgerunners_kiwi_dead` | State | `0` / `1` | REDscript | `1` if Kiwi dies during the Badlands gas station ambush or her 4-minute countdown expires |
| `edgerunners_kiwi_countdown_active` | State | `0` / `1` | REDscript | `1` while 4-minute (`240s`) pre-Gas-Station Kiwi HP drain (`60% -> 0%`) is ticking |
| `edgerunners_kiwi_countdown_started` | State | `0` / `1` | REDscript | One-shot sentinel (`1`) once Kiwi's pre-Gas-Station countdown has started |
| `edgerunners_kiwi_seconds_left` | State | `0..240` | REDscript | Remaining seconds in Kiwi's 4-minute pre-Gas-Station HP drain |
| `edgerunners_kiwi_starting_hp_pct` | State | `0..60` | REDscript | Exact readout HP percentage (`1..60%`) transferred to Kiwi on Gas Station spawn |
| `edgerunners_rebecca_dead` | State | `0` / `1` | REDscript | `1` if Rebecca is killed in action (gates Corpo Plaza & rooftop spawns) |
| `edgerunners_lucy_dead` | State | `0` / `1` | REDscript | `1` if Lucy is killed in action (gates Corpo Plaza & rooftop spawns) |
| `edgerunners_maine_dead` | State | `0` / `1` | REDscript | `1` if Maine is killed in action (gates Corpo Plaza & rooftop spawns) |
| `edgerunners_falco_dead` | State | `0` / `1` | REDscript | `1` if Falco is killed in action (e.g., inside exploding Corpo Plaza getaway SUV or combat; gates solo-Falco drive-away and driverless fallback) |
| `edgerunners_kiwi_tracker_accepted` | State | `0` / `1` | REDscript | `1` when V accepts Kiwi's Tracking Shard (unlocks Mysterious Stranger) |
| `edgerunners_kiwi_tracker_declined` | State | `0` / `1` | REDscript | `1` when V rejects Kiwi's Tracking Shard |
| `edgerunners_construction_ncpd_done` | State | `0` / `1` | REDscript | `1` once V completes the pre-Afterlife Northside Industrial Crane Dockyard Construction Site NCPD Scanner Hustle (all 3 of David, Rebecca & Lucy killed -> `$2076` + `NCPDJobDoneEvent`, latches against double payout) |
| `edgerunners_maine_psycho_sms_sent` | State | `0` / `1` | REDscript | `1` once Regina Jones's Arroyo West Maine Cyberpsycho briefing SMS (`msg_regina_maine_brief`) has been delivered |
| `edgerunners_maine_psycho_done` | State | `0` / `1` | REDscript | `1` once the pre-Afterlife Arroyo West Maine Cyberpsycho Sighting is completed (peacefully, lethally, or abandoned) |
| `edgerunners_maine_psycho_peaceful` | State | `0` / `1` | REDscript | `1` if Maine was neutralized non-lethally (`Defeated` / `Unconscious` -> `$3000` + peaceful SMS), `0` if killed lethally (`$2076` + lethal SMS) or abandoned (`$0`) |
| `edgerunners_maine_psycho_abandoned` | State | `0` / `1` | REDscript | `1` if V left the active Maine Cyberpsycho scene (`> 115m`) before resolution, causing MaxTac to kill Maine (`edgerunners_maine_dead = 1`, `edgerunners_maine_psycho_done = 1`, `$0` payout, `msg_regina_maine_abandoned`) |
| `edgerunners_lucy_psycho_brief_sent` | State | `0` / `1` | REDscript | `1` once Regina Jones's Japantown Lucy Fake Cyberpsycho Sighting pin SMS (`msg_regina_lucy_pin`) has been delivered |
| `edgerunners_lucy_psycho_failed` | State | `0` / `1` | REDscript | `1` once V approaches within `20m` of Lucy in Japantown (`ma_wbr_jpn_16`), triggering the false-alarm sighting failure banner and opening Regina's interactive SMS reply thread |
| `edgerunners_lucy_psycho_done` | State | `0` / `1` | REDscript | `1` once V texts Regina back (`reply_regina_lucy_not_psycho`) or kills Lucy in Japantown, resolving the Lucy sighting (available simultaneously with Maine and Rebecca; all 3 resolved unlocks the Construction Site NCPD Scanner Hustle) |
| `edgerunners_rebecca_psycho_brief_sent` | State | `0` / `1` | REDscript | `1` once Regina Jones's All Foods Cyberpsycho Sighting pin SMS (`msg_regina_allfoods_pin`) has been delivered |
| `edgerunners_rebecca_psycho_failed` | State | `0` / `1` | REDscript | `1` once V approaches Rebecca after she clears the 2 live Maelstrom at All Foods, triggering the fake sighting failure banner and opening Regina's interactive SMS reply thread |
| `edgerunners_rebecca_psycho_done` | State | `0` / `1` | REDscript | `1` once V texts Regina back (`reply_regina_rebecca_not_psycho`) explaining it was Rebecca, closing the false alarm (available simultaneously with Maine and Lucy; all 3 resolved unlocks the Construction Site NCPD Scanner Hustle) |
| `edgerunners_regina_ncpd_alert_sent` | State | `0` / `1` | REDscript | `1` once Regina Jones's post-both high-priority NCPD scanner alert SMS (`msg_regina_ncpd_alert` / `msg_regina_ncpd_alert_no_rebecca`) for the Northside construction yard has been delivered |
| `edgerunners_regina_lucy_warn_started` | State | `0` / `1` | REDscript | One-shot sentinel (`1`) once Regina's 60-second Lucy warning SMS countdown starts after V accidentally kills Rebecca at All Foods |
| `edgerunners_regina_lucy_warn_active` | State | `0` / `1` | REDscript | `1` while Regina's 60-second Lucy warning SMS countdown is ticking |
| `edgerunners_regina_lucy_warn_sec_left` | State | `0..60` | REDscript | Remaining seconds before Regina's follow-up Lucy warning SMS (`msg_regina_allfoods_lucy_warning`) fires |
| `edgerunners_regina_lucy_warn_sent` | State | `0` / `1` | REDscript | `1` once Regina's follow-up Lucy warning SMS has been delivered |
| `edgerunners_revenge_ambush_attempts` | State | `0..1` | REDscript | Number of Quadra Type-66 Revenge Ambush attempts launched when Rebecca died (`1` max: one-time event, no retries) |
| `edgerunners_revenge_ambush_done` | State | `0` / `1` | REDscript | `1` once both Lucy and David are killed during the Revenge Ambush (`€$2076` + `NCPDJobDoneEvent`, latches against double payout) |
| `edgerunners_revenge_ambush_cd_active` | State | `0` / `1` | REDscript | `1` while the save/reload-safe Revenge Ambush initial grace (`3s`) is ticking |
| `edgerunners_revenge_ambush_cd_sec` | State | `0..3` | REDscript | Remaining seconds in the Revenge Ambush initial grace before the one-time road ambush can launch |
| `edgerunners_apt_raid_cd_set` | State | `0` / `1` | REDscript | `1` while the 2 in-game day V's Apartment MaxTac raid cooldown is armed (auto-clears to `0` on expiry) |
| `edgerunners_apt_raid_cd_day` | State | `Int32` day | REDscript | `GameTime.Days(now) + 2` expiry day for the V's Apartment MaxTac raid cooldown (zero `Int32` overflow) |
| `edgerunners_apt_raid_cd_sec` | State | `0..86399` | REDscript | Expiry time-of-day in seconds (`Hours*3600 + Minutes*60 + Seconds`) paired with `edgerunners_apt_raid_cd_day` |

### 2.2 Badlands 2-Minute Unmarked Extraction Gamble

| Fact Name | Category | Values | Writer | Purpose |
| --- | --- | --- | --- | --- |
| `edgerunners_trigger_start_extraction` | **Trigger** | `0` -> `1` | WolvenKit / CET | Starts 120s extraction clock & unlocks container |
| `edgerunners_trigger_override_looted` | **Trigger** | `0` -> `1` | WolvenKit / CET | Fired when V loots the unmarked Badlands `LootContainer` |
| `edgerunners_trigger_exit_reached` | **Trigger** | `0` -> `1` | WolvenKit / CET | Fired when V enters exit vehicle `TriggerArea` |
| `edgerunners_badlands_extraction_active` | State | `0` / `1` | REDscript | `1` while 120s extraction clock is ticking (locks saving) |
| `edgerunners_extraction_seconds_left` | State | `0..120` | REDscript | Remaining extraction seconds (updated once per 1s tick) |
| `edgerunners_badlands_container_locked` | State | `0` / `1` | REDscript | `1` once extracted or timed out (permanently disables container) |
| `edgerunners_override_picked_up` | State | `0` / `1` | REDscript | `1` iff Limiter Override & Apex Counter-ICE were looted before exit |
| `edgerunners_ghost_ping_active` | State | `0` / `1` | REDscript | `1` iff V exited without loot (`outcome == 2`) and tries to stabilize David (`5.0 km` dormant pin) |
| `edgerunners_extraction_outcome` | State | `0` pending, `1` looted+extracted, `2` extracted without loot, `3` timed out | REDscript | Idempotent first-outcome-wins latch preventing exit/timeout race |
| `edgerunners_quest_failed` | State | `0` / `1` | REDscript | `1` on `0:00` timeout in Badlands (triggers Lucy flatline fallout) |

### 2.3 Split Aldecaldo Deployment, Mortal Allies & Runtime Config

| Fact Name | Category | Values | Writer | Purpose |
| --- | --- | --- | --- | --- |
| `edgerunners_aldec_deploy` | State | `0` none, `1` Badlands only, `2` Badlands + Corpo Plaza | REDscript | Two-step Aldecaldo call-in commitment |
| `edgerunners_rogue_deploy` | State | `0` (disabled/legacy) | REDscript | Legacy toggle kept at `0` (Rogue & Weyland removed from Corpo Plaza assault) |
| `edgerunners_rogue_deploy_init` | State | `0` / `1` | REDscript | One-time init sentinel (`1`) keeping `edgerunners_rogue_deploy = 0` on session init |
| `edgerunners_mitch_downed` | State | `0` / `1` | REDscript | Mitch currently in 12–18s (default 15s) downed bleed-out rescue window (locks saving) |
| `edgerunners_mitch_bleedout_sec` | State | `0..18` | REDscript | Remaining seconds in Mitch's bleed-out rescue window |
| `edgerunners_panam_dead` | State | `0` / `1` | REDscript | Panam permanently dead (unified across vanilla `Character.Panam` and `Character.Edgerunners2076_Panam`) |
| `edgerunners_judy_dead` | State | `0` / `1` | REDscript | Judy Alvarez permanently dead (non-essential romance interest) |
| `edgerunners_river_dead` | State | `0` / `1` | REDscript | River Ward (`Character.Sobchak`) permanently dead (non-essential romance interest) |
| `edgerunners_kerry_dead` | State | `0` / `1` | REDscript | Kerry Eurodyne permanently dead (non-essential romance interest) |
| `edgerunners_mitch_dead` | State | `0` / `1` | REDscript | Mitch permanently dead |
| `edgerunners_weyland_dead` | State | `0` / `1` | REDscript | Crispin Weyland killed in Rogue's AV crash |
| `edgerunners_cfg_friendly_fire` | State | `0` / `1` | REDscript | Runtime toggle for player gunfire/melee/grenade ally friendly fire (defaults to `1` = ON) |
| `edgerunners_cfg_friendly_fire_init` | State | `0` / `2` | REDscript | One-time init sentinel (`2`) so `EdgerunnersConfig.DefaultAllyFriendlyFire()` (`true`) seeds cleanly |

### 2.4 Corpo Plaza AV Crash, 10s Triage & Smasher Cascade

| Fact Name | Category | Values | Writer | Purpose |
| --- | --- | --- | --- | --- |
| `edgerunners_trigger_start_triage` | **Trigger** | `0` -> `1` | WolvenKit / CET | Starts 10s AV-crash triage clock & records Weyland KIA |
| `edgerunners_trigger_triage_save_david` | **Trigger** | `0` -> `1` | WolvenKit / CET | Resolves triage as Save David First (intercept Smasher) |
| `edgerunners_trigger_triage_save_rogue` | **Trigger** | `0` -> `1` | WolvenKit / CET | Resolves triage as Save Rogue First (breach AV hatch) |
| `edgerunners_trigger_smasher_engaged` | **Trigger** | `0` -> `1` | WolvenKit / CET | Marks that V actually engaged Smasher at Corpo Plaza |
| `edgerunners_triage_active` | State | `0` / `1` | REDscript | `1` while 10s triage clock is active (locks saving) |
| `edgerunners_triage_seconds_left` | State | `0..10` | REDscript | Remaining triage seconds (if `0`, defaults to Save David First, Rogue wounded) |
| `edgerunners_triage_choice` | State | `0` unset, `1` save David, `2` save Rogue | REDscript | Idempotent triage choice latch |
| `edgerunners_immediate_mikoshi_push` | State | `0` / `1` | REDscript | `1` if V pushed Mikoshi immediately after saving David |
| `edgerunners_rogue_incapacitated` | State | `0` / `1` | REDscript | `1` if Save David First + skipped immediate Mikoshi push |
| `edgerunners_rogue_dead` | State | `0` / `1` | REDscript | `1` if Rogue died at Corpo Plaza |
| `edgerunners_relic_seizure_active` | State | `0` / `1` | REDscript | `1` immediately on Rogue's death (drops V to knee, locks weapons) |
| `edgerunners_david_stabilized` | State | `0` / `1` | REDscript | `1` if `RequestDavidStabilization()` succeeded with override |
| `edgerunners_david_dead` | State | `0` / `1` | REDscript | `1` if David died at Corpo Plaza or pre-Plaza 8-minute countdown expired |
| `edgerunners_david_status` | State | `0..4` | REDscript | Minimal David lifecycle status (`0` untouched/alive, `1` quest/encounter triggered, `2` dead via 8-min countdown expiry, `3` dead via real/combat death, `4` stabilized/saved) |
| `edgerunners_claire_drink_restored` | State | `0` / `1` | REDscript | One-shot sentinel (`1`) once David Martinez's drink (`Items.TopQualityAlcohol10`) is restored to Claire's Afterlife bar (`Vendors.wat_lch_foodshop_01`) after David's death |
| `edgerunners_david_countdown_active` | State | `0` / `1` | REDscript | `1` while 8-minute (`480s`) pre-Corpo-Plaza David HP drain (`60% -> 0%`) is ticking |
| `edgerunners_david_countdown_started` | State | `0` / `1` | REDscript | One-shot sentinel (`1`) once David's pre-Corpo-Plaza countdown has started |
| `edgerunners_david_seconds_left` | State | `0..480` | REDscript | Remaining seconds in David's 8-minute pre-Corpo-Plaza HP drain |
| `edgerunners_david_starting_hp_pct` | State | `0..60` | REDscript | Exact readout HP percentage (`1..60%`) transferred to David on Corpo Plaza spawn |
| `edgerunners_smasher_attempted` | State | `0` / `1` | REDscript | `1` iff V engaged Adam Smasher at Corpo Plaza |
| `edgerunners_smasher_retreated` | State | `0` / `1` | REDscript | `1` if V retreated/escaped from Smasher at Corpo Plaza |
| `edgerunners_smasher_defeated` | State | `0` / `1` | REDscript | `1` once Adam Smasher is defeated at Corpo Plaza |
| `edgerunners_corpo_plaza_resolved` | State | `0` / `1` | REDscript | `1` once Corpo Plaza ends via Smasher defeat or retreat (unlocks Misty's Rooftop waypoint) |

### 2.5 Misty's Rooftop (`q115`), Credits & Embers Trap (Derived — `0 = Vanilla`)

| Fact Name | Category | Values | Writer | Formula |
| --- | --- | --- | --- | --- |
| `edgerunners_q115_hide_call_panam` | **Derived** | `0` show, `1` hide | `SyncRooftopAndCreditsFacts()` | `panam_dead == 1 \|\| mitch_dead == 1` |
| `edgerunners_q115_hide_call_rogue` | **Derived** | `0` show, `1` hide | `SyncRooftopAndCreditsFacts()` | `rogue_dead == 1 \|\| rogue_incapacitated == 1` |
| `edgerunners_q115_lockout_reaper` | **Derived** | `0` open, `1` locked | `SyncRooftopAndCreditsFacts()` | `rogue_dead == 1` |
| `edgerunners_faraday_sms_sent` | State | `0` / `1` | `RecordFaradaySmsSent()` | `1` once Faraday's blackmail SMS has been sent |
| `edgerunners_faraday_sms_timer_active` | State | `0` / `1` | `StartFaradaySmsCountdown()` | `1` while the 30-second Faraday SMS timer is ticking after Badlands arrival or Vik's Clinic wakeup |
| `edgerunners_faraday_sms_timer_started` | State | `0` / `1` | `StartFaradaySmsCountdown()` | One-shot sentinel (`1`) once the 30-second Faraday SMS timer has been armed |
| `edgerunners_faraday_sms_seconds_left` | State | `0..30` | `OnFaradaySmsCountdownTick()` | Remaining seconds before Faraday's blackmail SMS fires (`0..30`) |
| `edgerunners_faraday_reply_choice` | State | `0` none, `1` think, `2` no way, `3` block | `RecordFaradayReply()` | Player's purely narrative reply to Faraday's blackmail SMS (`1` = `I'll think about it`, `2` = `No way`, `3` = `BLOCK NUMBER`; non-lethal) |
| `edgerunners_faraday_trace_killed` | State | `0` / `1` | `RecordFaradayTraceKilled()` | `1` once the 3s Arasaka netrunner trace (Embers elevator trap) executes lethal Synapse Burnout on V |
| `edgerunners_faraday_trace_lock_active` | State | `0` / `1` | `EdgerunnersFeedbackSystem` | Mod-ownership latch (`1` while Faraday trace gameplay restrictions are applied; scopes load-time cleanup so vanilla quest restrictions are never stripped) |
| `edgerunners_faraday_credits_trigger` | **Trigger** | `0` / `1` | `EdgerunnersFeedbackSystem` / CR2W Patch A0 (`cyberpunk2077.questphase`) | `1` when Embers/Faraday death screen triggers; wakes Patch A0 `questSwitchToScenario_NodeType(MenuScenario_FinalBoards, forceOpenDuringFadeout=1)` to open WNS credits automatically over death fadeout and immediately resets to `0` |
| `edgerunners_spiked_bd_lock_active` | State | `0` / `1` | `EdgerunnersFeedbackSystem` | Mod-ownership latch (`1` while Spiked BD knockout gameplay restrictions are applied; scopes load-time cleanup so vanilla quest restrictions are never stripped) |
| `edgerunners_devil_trap_armed` | State | `0` / `1` | `ArmEndgameChoiceAfterCompletion()` | `1` once `edgerunners_2076` completes and `Nocturne Op55N1` is restored; arms Embers elevator trap & Arasaka Tower lobby solo assault trigger (disarmed when direct Reaper fires) |
| `edgerunners_trigger_direct_reaper` | **Trigger** | `0` / `1` / `2` | `TriggerDirectReaperAssault()` / CR2W latch | `1` when V walks up to the Arasaka Tower front doors on foot from **any Act or level** (new or existing saves); triggers patched `cyberpunk2077.questphase` -> `act_1.questphase` (`[161]`) -> `q115_afterlife.InSolo` (or Patch A/A2 when `q115` is already active), latching `= 2` at-most-once to launch `q115_death.questphase` (`InSolo` -> `In2`) |
| `edgerunners_reaper_death_credits` | State | `0` / `1` | CR2W Patch D2 (`q115_death.questphase`) / `EdgerunnersFeedbackSystem` | `1` when V dies during *(Don't Fear) The Reaper* (`q115_death [30].Out1 -> [46] dead_out`); suppresses companion voicemails in `final_boards.questphase` `[12]` and rolls the fullscreen looping `tv_n54_news_01.bk2` N54 News credits screen, resetting to `0` on exit to `MenuScenario_DeathMenu` |
| `edgerunners_dev_skip_to_mikoshi` | **Trigger** | `0` / `1` / `2` | CET Dev Harness | `1` when `Dev: Jump to Smasher Skip (Mikoshi)` is clicked while already inside Arasaka Tower (`(Don't Fear) The Reaper` active); triggers patched `q115_death.questphase` (Patch D) to cut `q115_solo_lobby` & `q115_solo_nest`, latch `= 2`, and jump directly into `q115_solo_smasher.In2` (Mikoshi floor) |
| `edgerunners_saved_tracked_quest_hash` | State | `Int32` hash | `ApplyActiveMissionLock()` | Saved vanilla tracked journal entry hash restored when active-mission lock releases |
| `edgerunners_nocturne_disabled` | State | `0` / `1` | `DisableNocturneOp55N1()` | `1` once `Nocturne Op55N1` (`q115*`) is suppressed across the Edgerunners chain (reversible via `Reset Story`) |
| `edgerunners_nocturne_hash` | State | `Int32` hash | `DisableNocturneOp55N1()` | Saved `q115` journal entry hash for clean restoration on `Reset Story` |
| `edgerunners_hud_tracker_seq` | State | `Int32` counter | `SyncHudTrackerIfChanged()` | Sequence counter listened to by `QuestTrackerGameController` to refresh the live top-right Edgerunners HUD tracker |
| `edgerunners_panam_drinks_sms_sent` | State | `0` unsent, `1` sent | `AttemptKiwiBDBreach()` | One-shot latch for Panam's Badlands drinks SMS (`contacts/panam/edgerunners_panam_badlands/msg_panam_badlands_drinks`) fired right after V inspects Kiwi's shard |
| `edgerunners_credits_skip_panam` | **Derived** | `0` play, `1` skip | `SyncRooftopAndCreditsFacts()` | `panam_dead == 1` |
| `edgerunners_credits_skip_mitch` | **Derived** | `0` play, `1` skip | `SyncRooftopAndCreditsFacts()` | `mitch_dead == 1` |
| `edgerunners_credits_skip_rogue` | **Derived** | `0` play, `1` skip | `SyncRooftopAndCreditsFacts()` | `rogue_dead == 1` |
| `edgerunners_q203_opt_out` | State | `0` vanilla, `1` scene triggered, `2` afterlife cleanup done, `3` legend Stage A latched | CR2W Patch F/H1/H2 (`q203_05_afterlife.scene` / `q203_afterlife.questphase` / `q203_legend.questphase`) | Player chose `"Actually, I changed my mind."` at Mr. Blue Eyes' standing couch prompt `[369]`; terminates scene, cuts `q203_cosmos`, restores world immediately (Stage A), and skips `final_boards` |
| `edgerunners_q203_left_afterlife` | State | `0` in Afterlife, `1` exited Afterlife | `EdgerunnersEncounterSystem.OnEncounterMonitorTick()` | Set to `1` once V exits Afterlife after `edgerunners_q203_opt_out >= 2`; unblocks `q203_legend` Stage B to cut `q203_afterlife` `[5]` and deactivate Mr. Blue Eyes & Afterlife epilogue actors |
| `edgerunners_q204_opt_out` | State | `0` vanilla, `1` scene triggered, `2` questphase cleanup latched | CR2W Patch G/G2/I0/I1/I2 (`q204_03_steves_dad.scene`, `q204_09_bus_station.scene`, `q204_02_corridor.questphase`, `q204_05_bus_station.questphase`, `q204_reborn.questphase`) | Player chose `"Actually, I changed my mind."` at either of Johnny's 2 Temperance bail points — Steve's dad `[160]` or bus ticket machine `[189]` / seat `[191]`; runs scene-level undo chain (`Tier1_FullGameplay`, `playerWalkType=Normal`, HUD/restrictions/wardrobe), terminates scene, gates corridor/bus exits (Patch I0/I1), cuts all 6 `q204` phases `[3, 9, 4, 11, 5, 6]` in `q204_reborn` (Patch I2), restores world/time/crowds/doors/boundaries while preserving `playerPossesion=Johnny`, and skips `final_boards` |
| `edgerunners_epilogue_freeroam_restored` | State | `0` pending, `1` completed | `RestoreWorldAfterEndingOptOut()` | One-shot sentinel set once REDscript's `Tier1`-settled epilogue opt-out free-roam cleanup & banner have completed (bus unmount + curb-snap strictly guarded by `IsPlayerMountedInQ204Bus` so player-owned vehicles and on-foot bail points like Steve's dad are never yanked/teleported) |
| `edgerunners_scav_test_done` | State | `0` / `1` | `EdgerunnersEncounterSystem.TickWatsonScavAmbush()` | `1` once V clears all 6 Scavengers in the Watson / Little China ambush triggered by passing the 9 INT Afterlife Kiwi shard inspection |
| `edgerunners_post_test_wait_active` | State | `0` / `1` | `ArmPostTestOneDayDelay()` / `TickPostTestDelay()` | `1` while the 1 in-game day (`86400s` `GameTime`) post-test delay is active before Panam / Kiwi SMS delivery |
| `edgerunners_post_test_target_day` | State | `Int32` day | `ArmPostTestOneDayDelay()` | Target `GameTime.Days(now) + 1` expiry day for the post-test delay |
| `edgerunners_post_test_target_sec` | State | `0..86399` | `ArmPostTestOneDayDelay()` | Target time-of-day in seconds (`Hours*3600 + Minutes*60 + Seconds`) for the post-test delay |
| `edgerunners_post_test_panam_sent` | State | `0` / `1` | `TickPostTestDelay()` | `1` once Panam's Sunset Motel hangout SMS (`msg_panam_badlands_drinks`) is sent (10s real-time before Kiwi's apology SMS) |
| `edgerunners_post_test_kiwi_apology_sent` | State | `0` / `1` | `FireKiwiApologyAndFourObjectives()` | `1` once Kiwi's panicked apology SMS (`msg_kiwi_apology_sos`) fires and arms all 4 simultaneous optional objectives (`03_badlands_extract`, `04c_arasaka_distraction`, `03b_save_kiwi`, `04_corpo_plaza`) |
| `edgerunners_panam_motel_hangout_active` | State | `0` / `1` | `TickPostTestDelay()` | `1` iff Panam is alive AND V started Panam's questline (`q103_active >= 1 || q103_done >= 1`); gates Panam, Mitch, and mortal Ozob + massive sandwich rig at Sunset Motel |
| `edgerunners_ozob_dead` | State | `0` / `1` | `EdgerunnersStateSystem.RecordOzobDeath()` | `1` once mortal Ozob (clone or vanilla) dies; persists `mq025_ozob_exploded = 1`, `mq035_done = 1`, `mq035_ow_despawn = 1`, fails/hides `mq025_06_pacifica`, `mq035_ozob`, and `edgerunners_ozob_hangout`, suppresses respawned vanilla Ozob, and blocks `contacts/ozob` phone/SMS |
| `edgerunners_ozob_motel_survived` | State | `0` / `1` | `EdgerunnersEncounterSystem.OnEncounterMonitorTick()` | `1` once Sunset Motel Ozob survives Badlands Wave 3 clear or extraction completion while alive |
| `edgerunners_ozob_romance_unlocked` | State | `0` / `1` | `EdgerunnersEncounterSystem.TickOzobRomance()` | `1` once Ozob is alive (`edgerunners_ozob_dead == 0 && mq025_ozob_exploded == 0`) AND (`edgerunners_ozob_motel_survived == 1 || mq035_done >= 1`) |
| `edgerunners_ozob_romance_active` | State | `0` / `1` | `EdgerunnersEncounterSystem` | `1` while an accepted Ozob apartment hangout invite/visit is active |
| `edgerunners_ozob_hangout_stage` | State | `0..3` | `EdgerunnersEncounterSystem` | `0` idle, `1` invite SMS awaiting reply, `2` accepted / awaiting apartment entry, `3` mortal Ozob spawned indoors |
| `edgerunners_ozob_apt_idx` | State | `-1` or `0..4` | `EdgerunnersEncounterSystem` | Index of V's apartment (`0` H10, `1` Corpo Plaza, `2` The Glen, `3` Northside, `4` Japantown) hosting the active Ozob hangout |
| `edgerunners_ozob_visit_count` | State | `0..N` | `EdgerunnersEncounterSystem.FinishOzobHangout()` | Completed Ozob apartment hangout count |
| `edgerunners_ozob_cd_set` | State | `0` / `1` | `ArmOzobRomanceCooldown()` / `IsOzobRomanceOnCooldown()` | `1` while the 2 in-game day Ozob romance hangout cooldown is armed (auto-clears on expiry or death) |
| `edgerunners_ozob_cd_day` | State | `Int32` day | `ArmOzobRomanceCooldown()` | `GameTime.Days(now) + 2` expiry day for the Ozob romance cooldown (zero `Int32` overflow) |
| `edgerunners_ozob_cd_sec` | State | `0..86399` | `ArmOzobRomanceCooldown()` | Expiry time-of-day in seconds (`Hours*3600 + Minutes*60 + Seconds`) paired with `edgerunners_ozob_cd_day` |
| `edgerunners_crew_arrived_motel` | State | `0` / `1` | `EdgerunnersEncounterSystem` | `1` once surviving Edgerunners crew physically reaches Sunset Motel, leaves V's streaming bubble (`>= 130m`) during post-Corpo-Plaza transit, or Corpo Plaza resolves with zero living crew; unlocks the Sunset Motel crew reunion hangout |
| `edgerunners_getaway_suv_destroyed` | State | `0` / `1` | `EdgerunnersEncounterSystem` | `1` once Falco's original Corpo Plaza getaway SUV (or its parked Sunset Motel reunion instance) is destroyed; prevents respawning the parked SUV at Sunset Motel |
| `edgerunners_mikoshi_first_done` | State | `0` / `1` | `FinalizeMikoshiFirstSurfaceFlash()` / `SyncMikoshiFirstDoneBackfill()` | Permanent gate (`0` = first-run vanilla `q115_12d_mikoshi.scene -> q116 -> 1st-run fight-out -> white flash -> q203/q204`; `1` = completed Mikoshi once, routing all subsequent Arasaka solo runs into the fixed-tier Repeat Data-Heist Raid) |
| `edgerunners_mikoshi_raid_count` | State | `0..N` | `EdgerunnersEncounterSystem.CompleteMikoshiRepeatRaidExtraction()` | Completed repeat Arasaka Data-Heist Raid counter (informational raid count; repeat raids use a fixed-tier plateau of 3 waves, 1.5x HP, 1.35x damage, flat `2077` eddies + `10` Tier-5 Item / `5` Tier-5 Quickhack components) |
| `edgerunners_mikoshi_raid_phase` | State | `0..4` | CR2W Patch C2 / `EdgerunnersEncounterSystem` / CR2W Patch A3 | Active repeat Arasaka Data-Heist Raid state (`0` idle, `1` Smasher's Hall 3-wave defense with `#q116_dvc_mikoshi_room_door` locked, `2` Mikoshi Access Point hub `207604`, `3` Nest backtrack & Service Lift hub `207605`, `4` Lobby ambush & front-door extraction) |
| `edgerunners_reaper_raid_extract_done` | State | `0` / `1` / `2` | `CompleteMikoshiRepeatRaidExtraction()` / CR2W Patch A3 (`q115_afterlife.questphase`) | `1` when V exits the Arasaka Tower front doors in Phase 4; wakes Patch A3 pause barrier to latch `= 2`, `CutControl([70])`, and run the full `q115` free-roam restore without touching player possession or `edgerunners_trigger_direct_reaper` |
| `edgerunners_q116_cyberspace_active` | State | `0` / `1` | CR2W Patch K (`q116_cyberspace.questphase`) / Patch H2/I2 / REDscript | `1` while 1st-run Reaper Cyberspace (`q116_cyberspace [9].In2` gated on `edgerunners_first_escape_phase == 1`) through epilogue handoff is active; cleared to `0` after `q203_legend [11]` or `q204_reborn [0]` starts (plus REDscript safety clear on `q203_active == 1 \|\| q204_active == 1 \|\| EpilogueFreeroamRestored() == 1`) |
| `edgerunners_first_escape_phase` | State | `0..6` | CR2W Patch C2 / Patch K / `EdgerunnersEncounterSystem` / Patch H2/I2 | Monotonic 1st-run Mikoshi fight-out state (`0` idle, `1` armed on 1st Reaper jack-in while Johnny stays visible in Cyberspace, `2` awaiting floor-raycast-verified Mikoshi-room teleport/settle, `3` Nest fight-out active unblocking Patch K Barrier #1 `>= 3` fade-in + checkpoint, `4` Lobby ambush active, `5` surface white flash latched at front doors, `6` handoff ready set before `mikoshi_first_done = 1` unblocking Patch K Barrier #2 `>= 6`, cleared to `0` when `q203_legend`/`q204_reborn` starts) |

---

## 3. Misty's Rooftop (`q115`) Lockout & Credits Suppression Matrix

| Ending / Option | Condition to Lock Out / Suppress | Derived Fact (`1` = Lock/Skip) | Notes |
| --- | --- | --- | --- |
| **Call Panam** (*The Star*) | `edgerunners_panam_dead == 1` OR `edgerunners_mitch_dead == 1` | `edgerunners_q115_hide_call_panam` | No surviving Basilisk co-pilot |
| **Call Rogue** (*The Sun*) | `edgerunners_rogue_dead == 1` OR `edgerunners_rogue_incapacitated == 1` | `edgerunners_q115_hide_call_rogue` | Weyland is KIA in AV crash; Rogue dead or recovering |
| **(Don't Fear) The Reaper** | `edgerunners_rogue_dead == 1` ONLY | `edgerunners_q115_lockout_reaper` | Remains **open** if Rogue is only `incapacitated` |
| **Trust Arasaka** (*The Devil*) | Selectable on rooftop (`PointOfNoReturn` intact); trap arms iff `smasher_attempted == 1` (win, lose, or retreat against Smasher) | `edgerunners_devil_trap_armed` | Badlands `0:00` timeout does **not** arm trap (`smasher_attempted == 0`). Any Corpo Plaza Smasher engagement turns Hanako's deal into an Embers exit-elevator trap routing to `Path of Least Resistance`. |
| **End-Credits Voicemails** | Dead ally (`panam_dead`, `mitch_dead`, `rogue_dead`) | `edgerunners_credits_skip_*` | Suppresses posthumous voicemails cleanly |

> **Phase 2 Compatibility Note (`q115`)**: Patching vanilla `q115` `.questphase` condition nodes in Phase 2 may conflict with other mods that modify Misty's Rooftop `.questphase` graphs. Keep all condition checks bound strictly to the single-fact `edgerunners_q115_*` / `edgerunners_credits_skip_*` flags so patches remain minimal and mergeable.

---

## 4. WolvenKit `// WOLVENKIT_HOOK:` Wiring Checklist & CR2W Pack Workflow

### Hook Boundaries Marked in REDscript
1. `EdgerunnersConfig.BadlandsContainerPosition()` — Replace placeholder Badlands `Vector4` once Phase 2 `.streamingsector` places the persistent unmarked `LootContainer` (no `JournalQuestMapPin`, Kiroshi scan radius ~18m).
2. `RegisterTriggerListeners()` — `.questphase` nodes write `1` to `edgerunners_trigger_*` facts (never mirror REDscript timers).
3. `StartBadlandsExtraction()` / `NotifyOverrideLooted()` / `CompleteBadlandsExtraction()` — Bound to MaxTac wipe, persistent container loot, and exit vehicle `TriggerArea`.
4. `HandleBadlandsExtractionTimeout()` — `.questphase` reads `edgerunners_extraction_outcome == 3` / `edgerunners_quest_failed == 1` to fire Lucy's flatline SMS (`Edgerunners2076_SMS_Lucy_BadlandsTimeout`) and fail the rescue branch.
5. `RequestDavidStabilization()` — `.questphase` reads `edgerunners_ghost_ping_active == 1` to activate the dormant `5.0 km` Badlands journal waypoint when V extracted without looting.
6. `RecordRogueDeath()` — `.scene` / Phase 2 gameplay hook reads `edgerunners_relic_seizure_active == 1` to drop V to one knee and lock weapons while Smasher executes David.
7. `ResolveTriageSaveRogue()` — `.scene` triggers the Aldecaldo heroic charge sacrifice & clamps David's HP at `10%` when `edgerunners_aldec_deploy == 2`.
8. `TriggerDevilElevatorTrap()` — Embers exit-elevator `.questphase` checks `edgerunners_devil_trap_armed == 1`, calls `TriggerDevilElevatorTrap()`, plays `Edgerunners2076_SMS_Embers_ArasakaTrapAlert`, and routes into `Path of Least Resistance`.

### CR2W Packing Workflow (`source/archive/` -> `archive/pc/mod/`)
1. Edit `source/archive/edgerunners2076/localization/en-us/onscreens.json` (WolvenKit CR2W `JsonResource`, `primaryKey: 0`).
2. Import to cooked `.json` resource and pack into `archive/pc/mod/edgerunners2076.archive` using `WolvenKit.CLI.exe` (with `DOTNET_ROOT=%LOCALAPPDATA%\Microsoft\dotnet` when `.NET 10` x64 is installed) or WolvenKit GUI.
3. Keep `archive/pc/mod/edgerunners2076.xl` alongside the packed `.archive`; never place loose `.json` files directly inside `archive/pc/mod/`.

---

## 5. Phase 2 Module Boundaries (Mortality, Relic/Embers Effects & HUD)

### 5.1 `EdgerunnersMortalitySystem` (`Edgerunners2076.EdgerunnersMortalitySystem`)
- **Scoped Strictly to Clones**: All `@wrapMethod` hooks (`NPCPuppet.OnGameAttached`, `NPCPuppet.OnPotentialDeath`, `NPCPuppet.OnDeath`, `DamageSystem.ModifyHitFlagsForPlayer`, `DamageSystem.PreProcess`) check `EdgerunnersRecords.ResolveMortalAllyId` or `IsEdgerunnersDavid` (`Character.Edgerunners2076_*`). Vanilla quest NPCs are never altered.
- **Friendly-Fire Hook Order**: `PlayerPuppet.IsTargetFriendlyNPC` unlocks aiming/firing without flipping `AttitudeAgent`; `IgnoreFriendlyTargets.Process` unblocks `GameEffectSystem` bullet/projectile filtering; `DamageSystem.ModifyHitFlagsForPlayer` re-adds `hitFlag.FriendlyFire` after `wrappedMethod` iff target is a friendly-fire cast puppet and `edgerunners_cfg_friendly_fire == 1`; `ScriptedPuppetPS.IsQuickHacksExposed`, `ScriptedPuppet.IsQuickHackAble`, `HUDManager.CanShowHintMessage`, `NPCPuppet.OnNonStealthQuickHackVictimEvent`, and `DamageSystem.ProcessStatusEffects` unlock full quickhacking (including Overheat/Contagion/System Collapse without triggering a friendly trace alert); `NPCPuppet.OnPostInitialize`, `OnGameAttached`, and `ApplyMortalCastStats` strip all `GodModeSystem` sources, `Invulnerable`/`InvulnerableAfterDefeated` effects, Elite subdermal armor, and quickhack immunities, enforcing `EdgerunnersConfig` Max HP & armor pools (`Aldecaldo allies Panam & Mitch 2400 / 180`, `Kiwi 2800 / 280`, `David 2750 / 400`, `Rogue 1800 / 60`, `Arroyo cyberpsycho Maine 3200 / 180`, `Rebecca 550 / 60`, `Lucy 500 / 60`, `Weyland 500 / 60`).
- **12–18s (Default 15s) Mitch Bleed-Out Rescue Window**: `NPCPuppet.OnPotentialDeath` intercepts lethal hits on Mitch, applies `BaseStatusEffect.Edgerunners2076_AllyBleedout` (falling back to `BaseStatusEffect.DefeatedWithRecover`), clamps HP to `1%`, starts a 1s `DelayCallback` countdown (`edgerunners_mitch_bleedout_sec`), and kills permanently via `npc.Kill(null, false, false)` + `RecordAllyDeath` if the timer reaches `0`. Panam dies immediately like all romance interests (`PanamDead()` stays strictly separate from `MitchDead()`).
- **David 10% HP Clamp**: `DamageSystem.PreProcess` sets `hitEvent.attackData.SetMinimumHealthPercent(10.0)` while `TriageChoice == SaveRogueFirst && DavidStabilized == 0 && DavidDead == 0 && RelicSeizureActive == 0`.
- **Soft-Lock-Safe Post-Mikoshi Johnny Hologram Suppression**: When `EdgerunnersStateSystem.IsPostMikoshiJohnnySuppressed(gi)` is true (post-Mikoshi epilogue opt-out or ending done, strictly excluding active `q204` and playable `Character.johnny_replacer`), Layer 1 sets `passenger_johnnyisaway = 1`, Layer 2 blocks/despawns `EdgerunnersCastRole.Johnny`, and Layer 3 (`NPCPuppet.OnPostInitialize` / `OnGameAttached` + self-stopping `0.25s` `DelayCallback`) hides whitelisted hologram puppets (`Character.Silverhand` via `silverhand_invisible`, `Character.johnny_mirror` / `Character.q115_suicide_johnny` via Z-offset) and toggles off lights/FX/audio/senses without ever killing or despawning quest-owned puppets.

### 5.2 `EdgerunnersFeedbackSystem` (`Edgerunners2076.EdgerunnersFeedbackSystem`)
- **Johnny's Rage Relic Seizure**: Applies `BaseStatusEffect.JohnnySicknessHeavy`, `GameplayRestriction.NoWeapons`, `GameplayRestriction.NoCombat`, `GameplayRestriction.ForceCrouch`, `GameplayRestriction.NoMovement` via `StatusEffectSystem` with timed auto-clear (`DelayCallback`) and load-time cleanup (`SanitizePlayerRestrictionsOnLoad`) so V can never be soft-locked across reloads.
- **Faraday 3s Netrunner Trace & Guaranteed Flatline**: Unmounts V cleanly via `ForceUnmountPlayerFromVehicleIfMounted()`, strips `GodModeSystem` / `DebugCheatsSystem` (`God_Immortal`, `God_Invulnerable`), applies `BaseStatusEffect.BrainMeltQuestForceKill`, `GameplayRestriction.NoWeapons`, `GameplayRestriction.NoMovement`, forces `Health = 0.0`, and routes into `MenuScenario_FinalBoards` ending movie -> `MenuScenario_DeathMenu`.
- **Epilogue Opt-Out Restoration (`RestoreWorldAfterEndingOptOut`)**: Polls until `SceneTier <= 1`, strips lingering epilogue restrictions/save-locks/journals, and guards `q204` bus unmount + 3m curb-snap with `IsPlayerMountedInQ204Bus(player)` (returns `false` when unmounted or `veh.IsPlayerVehicle()`, matching only the non-player `q204` bus coach) while logging `isQ204`, `sceneTier`, `wasMounted`, `isQ204Bus`, and `vehRecId` via `FTLog`.
- **HUD Localization Fallback Contract**: `ResolveLocalizedOrFallback(locKey, fallbackText)` resolves ArchiveXL keys via `GetLocalizedTextByKey(locKey)` (pre-localized for `UI_Notifications.WarningMessage`, which displays raw text) and falls back to clean English strings whenever `edgerunners2076.archive` is not yet packed.

### 5.3 `EdgerunnersCastSystem` (`Edgerunners2076.EdgerunnersCastSystem`)
- **Native 2.51 Cast Spawner (`PreventionSpawnSystem`)**: Spawns story NPCs in a ground-raycasted semicircle facing V via `RequestUnitSpawn` and isolates our `requestID`/`entityID` tickets inside `@wrapMethod(PreventionSpawnSystem)` (`SpawnRequestFinished` / `DespawnCallback`) so vanilla `PreventionSystem` police logic is untouched.
- **Automatic Vanilla/EP1 Fallback**: Checks `TweakDBInterface.GetCharacterRecord(Character.Edgerunners2076_*)` and falls back to fixed-appearance 2.51/EP1 records (`Character.Panam` + `PanamRestoreDefaultHealth`, `Mitch`, `Rogue`, `Weyland`, `q113_boss_smasher`, plus `mq025_cesar` [David], `songbird` [Lucy], `Placide` [Maine], `q112_arasaka_netrunner` [Kiwi]) before RED4ext/TweakXL loads; `EdgerunnersMortalitySystem` checks tracked spawned `EntityID`s so mortal ally rules, friendly fire, 7s bleed-out, Relic seizure, and David's 10% clamp work live on spawned NPCs without touching vanilla NPCs elsewhere.
- **Dual-Layer Floating Nametags**:
  1. Simultaneous overhead world tags via `MappinSystem.RegisterMappinWithObject` carrying `EdgerunnersCastMappinData`, styled via `@wrapMethod(WorldMappinsContainerController) CreateMappinUIProfile` (`WorldMappinUIProfile.Interaction`) + `@wrapMethod(QuestMappinController)` (`OnIntro` / `OnUpdate`).
  2. Crosshair nameplate + 35m range + Kiroshi scanner name via `@wrapMethod(NameplateVisualsLogicController) SetVisualData`, `@wrapMethod(NpcNameplateGameController) HelperCheckDistance`, and `@wrapMethod(NPCPuppet) CompileScannerChunks`.
- **Ground-Safe Badlands Teleport**: `TeleportToBadlands()` teleports via `TeleportToGroundSafe` (temporary `Invulnerable` fall-guard + delayed `SpatialQueriesSystem.SyncRaycastByCollisionPreset(..., n"World Static", ...)` terrain snap).

---

## 6. Phase 3 Playable Encounter Director (`Edgerunners2076.EdgerunnersEncounterSystem`)

- **Act 1 & Real `15 INT` Inspection**: `AttemptKiwiBDBreach()` reads V's real `gamedataStatType.Intelligence` + `IntelligenceSkillcheckBonus` via `StatsSystem` (`Min(base + bonus, 20) >= 15`) and calls `stateSys.RecordHoneypotExposed(via15Int)`.
- **Badlands Double-Gauntlet + Extraction (Sunset Motel Courtyard & 4-Lane Highway)**:
  - Anchored at **Sunset Motel** (`1628.26, -775.43, 49.98`, `yaw = -53.0` facing ENE across open courtyard), with static drop bag anchor at `(1640.0, -766.0, 50.0)` and closer **Westbound (Night City side)** Highway Extraction Exit at `(1557.94, -761.49, 49.95)` (`~72m` WSW along the highway, `9.0m` trigger radius). Uses two-pass `SyncRaycastByCollisionPreset(..., n"World Static", ...)` ground probing (`+2.5..-6.0` headroom pass first, `+35..-60` outdoor fallback, `+0.35m` clearance).
  - Friendly cast uses `n"follower"` (`Attitudes.Group_Follower`) and enemies use `n"enemyHostile"` (`Attitudes.Group_EnemyHostile`); `CrossEngageEnemiesAndAllies()` pairs live enemies <-> friendly cast + V with mutual `AIA_Hostile`, bidirectional `TargetTrackingExtension.InjectThreat(..., 1.0)`, and `NPCStatesComponent.AlertPuppet(...)`. `@wrapMethod(ScriptedPuppet) IsPrevention()` returns `false` for tracked wave enemies so MaxTac Wave 2 never de-aggros at 0 wanted stars.
  - `@wrapMethod(AIActionTarget) UpdateThreatsValue` invokes both `RebalanceSmasherThreats(puppet)` and `RebalanceWaveEnemyThreats(puppet)` (strictly guarded on `IsTrackedWaveEnemyEntity`), deterministically splitting Badlands Wave 1/2 enemies ~50/50 via `EntityID.GetHash` so half actively pressure Mitch & Panam (`4.0` focus / `2.5` secondary vs `1.5` V baseline, jumping V to `5.5` if V damaged the enemy within `3.0s` via `GetLastDamageTimeFrom` or stands within `5.0m`). Mitch `(1631.0, -772.0, 50.0)` and Panam `(1633.0, -779.0, 50.0)` spawn on the open Sunset Motel apron with unobstructed LOS.
  - Wave 1 spawns 4 verified `arasaka.tweak` units in the open NE courtyard; Wave 2 spawns 6 verified `arasaka.tweak` reinforcement units; Wave 3 spawns 4 non-prevention MaxTac (`Edgerunners2076_MaxTac_*`) + 4 non-prevention NetWatch (`Edgerunners2076_NetWatch_*`) units with vanilla fallbacks and deterministic post-spawn `TeleportationFacility.Teleport` coordinate locks. Panam/Mitch/Rogue/David encounter spawns are gated on their respective `*_dead == 0` facts.
  - On Badlands arrival / extraction, spawns a visible 3D loot drop (`LootManager.SpawnItemDropOfManyItems` `playerDropBag` with `SpawnItemDrop` fallback, `entityName: base_inhaler_item` / `appearanceName: medical_1`) on the verified open Room 102 floor `(1661.30, -788.40, 49.82)` via `ProbeIndoorGroundZ` for `Edgerunners2076_CyberskeletonLimiterOverride` (falling back to `Items.sts_wat_kab_01_inhaler` when TweakXL isn't loaded), starts the extraction clock when triggered, and tracks pickup via `TransactionSystem.GetItemQuantity`.
- **Custom 4-Character Edgerunners Outfits (`archive/pc/mod/Edgerunners2076.archive`)**:
  - Unified `.archive` packing custom appearances for **David** (`david_martinez` on `mq025_cesar.ent`), **Lucy** (`lucy_edgerunner` on `ep1\quest\primary_characters\songbird.ent`), **Kiwi** (`kiwi_edgerunner` on `q112_arasaka_netrunner.ent`), and **Maine** (`maine_edgerunner` on `placide.ent`) without overwriting any vanilla NPC appearance. Activated on spawn via `PrefetchAppearanceChange` + `ScheduleAppearanceChange` in `EdgerunnersCastSystem.TryHandleSpawnFinished` and mirrored in `edgerunners_npcs.yaml`.
- **Phase 4B In-World Quest Flow, Triage Rescue, Limiter Override Payoff & Zero-CET Progression**:
  - **10s Corpo Plaza AV Triage Proximity Rescue**: Pulsing world pins (`EdgerunnersWorldPinData.m_isPulsing`, `offset.Z = 2.05`) attach to live David (`"SAVE DAVID [<2.8M]"`, Yellow) and live Rogue (`"BREACH ROGUE AV [<2.8M]"`, Cyan) during `TriageActive == 1`; stepping within `<= 2.8m` resolves triage immediately while keeping CET buttons as shortcuts.
  - **Limiter Override Combat Payoff**: When `edgerunners_override_picked_up == 1` in Corpo Plaza, tracked `gameStatModifierData` handles buff V (`BonusDamageAgainstBosses +25`, `CritChance +15`, `CritDamage +35`, `QuickhacksCooldownReduction +25`, `Armor +150`) and David (`NPCDamage 1.35x`, `Armor +300`, HP restore `>= 85%`), removed strictly by handle via `StatsSystem.RemoveModifier` on encounter end. Stepping within `<= 2.8m` of David post-triage (or auto on `SaveDavidFirst` with override) triggers `RequestDavidStabilization()` / `5.0 km` Ghost Ping once.
  - **Zero-CET Act-to-Act Waypoints & Rooftop Epilogue**: `RefreshWorldProgressionWatches()` guides V via `"BADLANDS HONEYPOT"` (`<= 45m` auto-start) -> `"INTERCEPT ADAM SMASHER"` (`<= 55m` auto-start) -> `"MISTY'S ROOFTOP: FINAL CHOICE"` (auto-launch on arrival), exposing both `"ARASAKA DEAL — TAKE ELEVATOR"` (descending shaft auto-selects Arasaka & fires Devil flatline if armed) and `"FINAL CHOICE: CREW EPILOGUE"` at `(-1541.5, 1201.5, 57.1)` (`<= 2.2m` displays survivors + unlocked `q115` paths).
- **Real `5.0 km` Ghost-Ping World Mappin**: `EdgerunnersWorldPinData` routes through `WorldMappinsContainerController.CreateMappinUIProfile` (`MappinUISpawnProfile.Always` + `WorldMappinUIProfile.Quest`) so the Badlands ghost-ping pin renders at infinite range with edge clamping when V tries to stabilize David without the override.
- **Corpo Plaza Triage, Optional Rogue, Smasher HP Scaling & Misty's Rooftop Elevator Trap**:
  - `StartCorpoPlazaEncounter()` spawns live David (`2750` HP, `400` Armor, `50%` explosion resistance), Hostile Smasher (V-first aggro `5.5`/`8.0`, David `4.5`/`3.0`, Aldecaldos `3.5`/`2.0`, Rogue `1.2`–`1.5`), optional Rogue (`1800` HP) + Weyland (when `edgerunners_rogue_deploy == 1 && edgerunners_rogue_dead == 0`, triggering AV crash Weyland KIA + 10s triage; skipped when `edgerunners_rogue_deploy == 0`), and optional Panam (`2400` HP, `180` Armor) & Mitch (`2200` HP, `180` Armor) gated strictly on `edgerunners_aldec_deploy == 2 && edgerunners_panam_dead == 0 && edgerunners_mitch_dead == 0`.
  - **Smasher Starting HP Scaling**: `ComputeSmasherStartingHealthPercent()` starts from a **`100%`** baseline and subtracts **`20%`** for each surviving David, Lucy, and Rebecca (**`40%`** all 3 alive, **`60%`** 2 alive, **`80%`** 1 alive, **`100%`** all 3 dead) via `StatPoolsSystem.RequestSettingStatPoolValue` on spawn plus `0.15s`/`0.50s`/`1.00s` `DelayCallback` settle checks (`EdgerunnersSmasherHealthSettleCallback`).
  - **Phase-5 `q115` Endgame Integration**: `Edgerunners2076_Endgame.archive` patches `cyberpunk2077.questphase`, `act_1.questphase` (including embedded `[161]`), `q115_afterlife.questphase`, `q115_00_hanako.questphase`, `q115_solo_smasher.questphase`, `q115_solo_the_mikoshi.questphase`, `q115_death.questphase`, and `final_boards.questphase` (embedded `[12]`). The Embers elevator trap (`IsEmbersTrapActive`) is armed while `edgerunners_trigger_direct_reaper == 0 && q115_done == 0` (triggering the 3s Faraday netrunner trace -> `MenuScenario_FinalBoards` N54 TV flatline), while the solo Arasaka Tower front-door trigger (`IsDirectReaperAvailable`) is ungated across **any Act or level** (Prologue/Act 1/Act 2/Act 3, new and existing saves) without prematurely lighting up `02b_storm_arasaka_tower` or `Nocturne Op55N1`. Dying during *(Don't Fear) The Reaper* sets `edgerunners_reaper_death_credits = 1` on `q115_death [30].Out1 -> [46] dead_out`, gates off companion voicemails in `final_boards [12]`, and rolls the identical fullscreen looping `tv_n54_news_01.bk2` N54 News credits screen (exiting to `MenuScenario_DeathMenu`) while leaving vanilla rooftop suicide and normal epilogue credits (`isFinalBoards = true`) untouched.
- **Streaming-Safe Auto-Teleport & Pending-Launch Wiring**:
  - `StartBadlandsDoubleGauntlet()` and `StartCorpoPlazaEncounter()` run non-destructive `ResetTransientEncounterState()` (cancelling stale pending launches/waves/cast while preserving `QuestsSystem` story facts and the `5.0 km` Ghost Ping mappin).
  - Location detection uses `IsPlayerInBadlands()` (`PreventionSystem.GetCurrentDistrict()` + `District.IsBadlands()` + up to 2 `ParentDistrict()` hops for `Badlands` / `NorthBadlands` / `SouthBadlands`) and `IsPlayerNearCorpoPlaza()` (`<= 65m`).
  - When V is outside the target zone, the encounter calls `TeleportToBadlands()` / `TeleportToCorpoPlaza()` and polls via `EdgerunnersLaunchPollRequest` (`0.25s`, max `20` attempts) until `!castSys.IsGroundSnapActive()` and static terrain raycasts hit + `2` settle ticks (`0.5s`), ensuring NPCs spawn on streamed ground and the 10s Corpo Plaza triage clock never ticks during cross-map loading.

---

## 7. Phase 5 Native ArchiveXL `.journal` & Interactive Afterlife `[F]` Prompt

- **Native ArchiveXL Quest Resource (`archive/pc/mod/Edgerunners2076_Journal.archive`)**:
  - Authored in `source/archive/edgerunners2076/journal/edgerunners2076.journal.json`, cooked and packed via `tools/build_journal_archive.ps1`, and registered under `journal:` in `archive/pc/mod/edgerunners2076.xl` (`edgerunners2076\journal\edgerunners2076.journal`).
  - Quest path: `quests/side_quest/edgerunners_2076` (`SideQuest`, `LocKey#Edgerunners2076_Journal_QuestTitle` / `LocKey#Edgerunners2076_Journal_QuestDesc`), with `phase_main` objectives:
    - `01_talk_kiwi` (`LocKey#Edgerunners2076_Journal_Obj_TalkKiwi`)
    - `02_badlands_honeypot` (`LocKey#Edgerunners2076_Journal_Obj_BadlandsHoneypot`)
    - `03_badlands_extract` (`LocKey#Edgerunners2076_Journal_Obj_BadlandsExtract`)
    - `03b_save_kiwi` (`optional: 1`, `LocKey#Edgerunners2076_Journal_Obj_SaveKiwi`)
    - `04_corpo_plaza` (`LocKey#Edgerunners2076_Journal_Obj_CorpoPlaza`)
  - Every objective owns a child `gameJournalQuestMapPin` (`enableGPS: 1`, `Mappins.QuestStaticMappinDefinition`, `DefaultQuestVariant`, `offset: Vector3`) so Cyberpunk 2077 draws the native yellow dotted minimap GPS route automatically; `ApplyActiveMissionLock()` only untracks non-Edgerunners vanilla quests so `edgerunners_2076` GPS routing stays active during Badlands extraction and act travel.
  - `EdgerunnersEncounterSystem` (`ActivateEdgerunnersJournalQuest()`, `SyncEdgerunnersJournalStage()`, `ResetEdgerunnersJournalQuest()`) drives `JournalManager.ChangeEntryState` + `TrackEntry` across all in-world transitions and CET shortcuts, and resets all entries to `Inactive` inside `EdgerunnersStateSystem.ResetAllStoryFacts()`.
  - **HUD Coordination & Re-Entrancy Safety**: When `IsNativeJournalLoaded()` is true, static travel/Afterlife/rooftop objectives render natively via `JournalManager`, while `QuestTrackerGameController`'s live override remains active for real-time combat and countdown tickers (Wave 1/2 remaining enemies, 120s extraction timer, 10s AV triage timer, Smasher live HP %). `QuestTrackerGameController` hooks NEVER call `UntrackEntry()`/`TrackEntry()`/`ChangeEntryState()` synchronously (preventing native `JournalManager` mutex deadlock near Misty's rooftop chair).
- **Reusable Native Scrollable Conversation UI (`UIInteractions.DialogChoiceHubs`)**:
  - Uses `DialogChoiceHubs` -> `ListChoiceHubData` -> `ListChoiceData` (`inputActionName = n"None"`) with `ChoiceScrollUp` / `ChoiceScrollDown` / `ChoiceApply` (`IsButtonJustPressed`), strict `ActiveChoiceHubID` collision & cleanup guards (`207601` Afterlife Kiwi, `207602` Gas Station Kiwi), writing `ActiveChoiceHubID` & `SelectedIndex` before `DialogChoiceHubs`.
  - **Afterlife NE Booth Kiwi (`207601`)**: Gated on read-only `EdgerunnersStateSystem.IsKiwiQuestUnlocked()` (`q001_ripperdoc_done >= 1 || q005_done >= 1 || q101_done >= 1`, or existing Edgerunners story progression — NEVER touches `watson_prolog_lock`), keeping `edgerunners_2076` inactive during the Lifepath/*Rescue* opening and unlocking immediately upon entering Act 1 Watson free-roam with Watson lockdown intact. Entering `LittleChina_Afterlife` spawns Kiwi inside the verified NE Afterlife booth `(-1422.7, 1022.3, 16.90)` facing `(-1428.0, 1022.3, 16.90)` (tight `+1.5m..-3.0m` indoor ground probe, never on the entrance stairs). Approaching within `<= 2.8m` opens the scrollable conversation (`[15 INT] Inspect Shard` with `Blueline` when `>= 15` or dimmed `CheckFailed` when `< 15`, defaulting `SelectedIndex = 1` when `< 15`; and `Take Shard Without Inspecting` -> 2.0s spiked-BD knockout -> Viktor's basement clinic `(-1544.5, 1231.0, 11.65)` -> Falco urgent SMS -> `04_corpo_plaza`).
  - **Corpo Plaza Crew**: `LaunchCorpoPlazaEncounterNow()` spawns surviving `Rebecca` (with Guts shotgun), `Lucy`, and `Maine` flanking `David` against Adam Smasher.
- **Optional Post-Badlands "Save Kiwi" Gas Station Encounter**:
  - Triggers ONLY if `edgerunners_honeypot_exposed == 1` AND Badlands extraction completes (`!timedOut`): ~2.5s later, Kiwi sends a panicked SMS (`UI_CustomQuestNotification` + `ui_phone_sms`), activating optional `03b_save_kiwi` + a Cyan pin at the Badlands gas station front-NW dumpster `(1480.91, -1392.51, 51.21)` while keeping `04_corpo_plaza` active.
- **Pre-Afterlife Cyberpsycho Sightings & Construction Site Progression**:
  - **Simultaneous 3-Psycho Sightings (Maine, Lucy & Rebecca)**: All three pre-Afterlife sightings (`Maine` in Arroyo West, `Lucy` in Japantown `ma_wbr_jpn_16` with `105m`/`155m` spawn/despawn radii, and `Rebecca` at All Foods exterior yard) are available simultaneously prior to resolving Kiwi in Afterlife, with Regina's opening briefing SMS alerts staggered via a shared 2-tick (`1.0s`) cooldown (`m_reginaOpeningSmsCooldownTicks`) to prevent SMS bursts.
  - **Maine Cyberpsycho Sighting (Arroyo West)**: Active pre-Afterlife (`honeypot_exposed == 0 && kiwi_breach_failed == 0 && maine_psycho_done == 0 && maine_dead == 0`), pinned with native `Mappins.StaticPointOfInterestMappinDefinition` + `HuntForPsychoVariant` (no `EdgerunnersWorldPinData`) at `(-722.0, -1568.0, 7.55)`. Approaching `<= 65m` lazy-spawns hostile `Maine` (`3200` HP, `180` armor, `TranquilizerImmunity=0`, `UnconsciousImmunity=0`, `SetIsDefeatMechanicActive(true)`), 4 MaxTac units dealing full unscaled damage (`1.0x`, `0%` HP floor), 3 fallen NCPD/Arasaka corpses, and 2 readable in-game shards (`Items.Edgerunners2076_Shard_MaineDorio`, `Items.Edgerunners2076_Shard_IsThisMyFault` backed by `onscreens/emails/edgerunners2076/*`). Non-lethal takedown pays `$3000` + `NCPDJobDoneEvent(350, 250)` + `msg_regina_maine_peaceful` without setting `edgerunners_maine_dead`; lethal kill pays `$2076` + `NCPDJobDoneEvent(250, 150)` + `msg_regina_maine_lethal`; leaving the active scene (`> 115m`) before resolution triggers `AbandonMaineCyberpsycho()` (`edgerunners_maine_dead = 1`, `edgerunners_maine_psycho_done = 1`, `edgerunners_maine_psycho_abandoned = 1`, `$0` payout, no XP, `msg_regina_maine_abandoned`).
  - **Rebecca & Lucy Fake Cyberpsycho Sightings**: Both spawn isolated neutral cast scenes (`Rebecca` + 2 live Maelstrom at All Foods `<= 60m`; `Lucy` + NetWatch in Japantown `<= 105m`) and fail as false alarms within `<= 20m` with interactive Regina SMS replies (`reply_regina_rebecca_not_psycho`, `reply_regina_lucy_not_psycho`). Accidentally killing Rebecca at All Foods latches `edgerunners_rebecca_dead = 1` & `edgerunners_rebecca_psycho_done = 1`, pays `€$ 2000`, sends `msg_regina_allfoods_killed`, and starts a save/reload-safe 60-second countdown (`edgerunners_regina_lucy_warn_*`) delivering `msg_regina_allfoods_lucy_warning`.
  - **Pre-Afterlife Northside Industrial Crane Dockyard NCPD Scanner Hustle & Quadra Type-66 Revenge Ambush (Mutually Exclusive at Runtime)**:
  - Once **all 3** sightings (Maine, Lucy, and Rebecca) are resolved (`Done || Failed || Dead`), the **Northside Industrial Crane Dockyard Construction Site NCPD Scanner Hustle** (`exterior_-18_41_0_0`, `(-1115.0, 2666.0, 7.16)`, native `GangWatchVariant`) unlocks whenever at least one of Rebecca or Lucy is alive alongside David (`(edgerunners_rebecca_dead == 0 || edgerunners_lucy_dead == 0) && aliveCrew >= 2`) and the Quadra Revenge Ambush is not active (`m_revengeState == 0`). Regina delivers `msg_regina_ncpd_alert` (Rebecca alive) or `msg_regina_ncpd_alert_no_rebecca` (Rebecca dead).
  - When Rebecca **died** at All Foods (`edgerunners_rebecca_dead == 1`) and Regina's Lucy warning SMS fires (`edgerunners_regina_lucy_warn_sent == 1`), the one-time **Quadra Type-66 Revenge Ambush** can launch whenever Construction Site is not actively spawned (`!m_constructionSiteSpawned`): strict runtime mutual exclusion prevents both encounters from ever contending for `EdgerunnersCastRole.David` / `EdgerunnersCastRole.Lucy`. Spawns a `Vehicle.v_sport2_quadra_type66_sport` via `PreventionSpawnSystem.RequestChaseVehicle` (suppressed from vanilla `PreventionSystem` via `@wrapMethod(PreventionSpawnSystem) VehicleEarlyInit`) with Lucy driving + quickhacking V (`1.2s` upload, fast `1.5s` cadence) and David shooting out the open passenger window, tracked by a live moving blue NCPD marker (`Mappins.AutofixerPointOfInterestMappinDefinition` + `GangWatchVariant`). Dismounts when V is on foot `<= 28m` or car is wrecked/stalled/driver dies; disengages after `30s` with no retries (`1` max attempt persisted via `edgerunners_revenge_ambush_*` facts); killing both pays `€$ 2076` + `NCPDJobDoneEvent`; resolving Kiwi in Afterlife cleanly cancels and despawns all pre-Afterlife encounters.
  - Lazy-spawns surviving David, Rebecca (Guts), and Lucy at `<= 65m` in isolated unsavable neutral attitude groups (`er2076_cs_rebecca`, `er2076_cs_david`, `er2076_cs_lucy`) with `AISquadHelper.LeaveAllSquads` + mutual `AIA_Neutral` beside 4 dead Tyger Claws (`DisableKillReward(true)`, `Kill(null, true, false)`, hidden `VisibleObjectComponent`).
  - Walking within `<= 12m` of Rebecca aggros only Rebecca; hurting/one-shotting Rebecca (or attacking David/Lucy) escalates Lucy (`HackTargetEvent` quickhack loop) and David (`BaseStatusEffect.SandevistanBuff` + `SetIndividualTimeDilation` + `sandevistan_high_02` trail VFX). Killing all 3 latches `edgerunners_construction_ncpd_done = 1`, grants `€$ 2076` (`MarketSystem.Money()`), and queues native `NCPDJobDoneEvent`. Pre-Afterlife David death suppresses Faraday SMS & Afterlife Kiwi and fails `edgerunners_2076` cleanly while letting V finish the construction site fight; resolving Kiwi in Afterlife cleanly removes the pin and despawns the scene.
  - Arriving within `<= 45m` spawns mortal Kiwi + 2 non-prevention Badlands Wraith goons (`Edgerunners2076_Wraith_SMG`, `Edgerunners2076_Wraith_Rifle`). Saving Kiwi unlocks a 2-choice `[F/R]` dialogue (`id = 207602`): `[F] Accept Tracking Shard` grants `Items.Edgerunners2076_KiwiTrackingShard` and displays `"Mysterious Stranger unlocked"`; `[R] Reject Tracking Shard` closes the optional objective cleanly.

---

## 8. V's 5 Night City Apartments (Safe-Zone Bypass, No Wanted Wipe & 4-MaxTac Raid)

- **Apartment Anchors & Detection (`EdgerunnersConfig` + `EdgerunnersEncounterSystem`)**:
  - Covers all 5 Night City apartments (`2D <= 18.0m` and `|dz| <= 6.5m`): **H10** `(-1382.20, 1270.59, 123.06)`, **Corpo Plaza** `(-1606.57, 359.04, 49.42)`, **The Glen** `(-1525.41, -969.75, 87.37)`, **Northside** `(-1504.78, 2228.61, 22.27)`, and **Japantown** `(-784.79, 978.12, 28.21)`.
  - Exposed via static `GetPlayerApartmentIndex(gi, player)`, `IsPlayerInAnyApartment(gi, player)`, and `IsLocalPlayerInAnyApartment(gi)`. `OnEncounterMonitorTick()` keeps `keepRunning = true` unconditionally so `TickApartmentSystem()` always runs even after all Edgerunners quests finish.
- **Safe-Zone Bypass (`EdgerunnersMortalitySystem.reds`)**:
  - `@wrapMethod(PlayerPuppet)` on `OnZoneFactChanged(val)`, `OnEnterSafeZone()`, and `OnStatusEffectApplied(evt)` suppresses `SafeZone` / `ForceEmptyHandsByZone`, keeps `PlayerStateMachine.Zones` at `gamePSMZones.Public`, and removes `GameplayRestriction.NoCombat` & `GameplayRestriction.NoWeapons` while inside any of V's 5 apartments.
- **No Wanted-Level Wipe on Apartment Entry (`EdgerunnersMortalitySystem.reds`)**:
  - `@wrapMethod(PreventionSystem)` wraps `StartSecurityAreaResetRequest`, `OnSecurityAreaResetRequest`, `OnPreventionSecurityAreaRequest`, `OnPreventionForceDeescalateRequest`, `UpdatePreventionFreeAreas`, `OnTryResetPreventionFreeArea`, and `execInstructionSafe` while `IsLocalPlayerInAnyApartment(gi)` is true so entering an apartment never wipes active wanted stars (while preserving intentional clears like `MaskCyberware` and `ResetOnPlayerChoice`).
- **30% / 30s 4-MaxTac Apartment Raid (Zero Wanted Stars, Persistent Corpses, 2-Day Cooldown)**:
  - `CountVanillaReginaCyberpsychos(gi)` queries `JournalManager.GetQuests` (`stateFilter.succeeded = true`, `gameJournalQuestType.CyberPsycho`) and matches strictly against the 17 vanilla Regina cyberpsycho quest IDs (excluding mod sightings).
  - On apartment entry when count `> 10`, `!IsApartmentRaidOnCooldown(gi)`, and no raid is pending/active, rolls `RandRange(0, 100) < 30` to arm a non-persistent `30.0s` timer (cancelled if V leaves before 30s).
  - Spawns 4 hostile MaxTac (`Character.Edgerunners2076_MaxTac_{Melee,Sniper,Gunner,Rifle}`) on interior `ProbeIndoorGroundZHit` floor candidates with horizontal wall-clearance (`HasIndoorHorizontalClearance`), firing a HUD breach warning banner and engaging immediately (`AISquadHelper.LeaveAllSquads`, `AIA_Hostile`, `InjectThreat`, `AlertPuppet`).
  - **3-Layer Zero-Wanted-Star Guard**: (1) `isPrevention: false` + `tags: [!append-once DoNotTriggerPrevention]` in `edgerunners_npcs.yaml`, (2) `ScriptedPuppet.IsPrevention() -> false` for `IsTrackedAptMaxTacEntity(gi, entID)`, (3) `PreventionSystem.OnCombatStartedRequest` early-return for tracked raid MaxTac.
  - **Persistent Corpses**: `CleanupApartmentRaidEncounter()` cancels pending requests and calls `pss.RequestDespawn` **only** for living, undefeated units (`!IsDead() && !IsDefeated`), leaving dead/defeated MaxTac corpses in V's apartment.
  - **2 In-Game Day Cooldown**: `ArmApartmentRaidCooldown(gi)` writes `edgerunners_apt_raid_cd_set = 1`, `edgerunners_apt_raid_cd_day = GameTime.Days(now) + 2`, and `edgerunners_apt_raid_cd_sec` (`0..86399`) when the raid spawns; `IsApartmentRaidOnCooldown(gi)` auto-clears all 3 facts on expiry. `DevTriggerApartmentMaxTacRaid()` bypasses cooldown & count checks for CET testing.
