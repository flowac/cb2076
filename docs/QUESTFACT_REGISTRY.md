# Edgerunners 2076 — Authoritative `QuestFact` Registry

Authoritative registry of all `edgerunners_*` `QuestsSystem` facts synced 100% with `r6/scripts/Edgerunners2076/EdgerunnersStateSystem.reds` (enforced by `tools/verify_phase1.ps1`). For module boundaries, invariants, encounter architecture, and `q115`/endgame matrices, see [docs/ARCHITECTURE.md](ARCHITECTURE.md).

## 2. Complete `QuestFact` Registry

Facts are strictly partitioned into **Trigger** (written by WolvenKit `.questphase` / CET harness; listened to by REDscript), **State** (written by REDscript transitions), and **Derived** (computed solely by `SyncRooftopAndCreditsFacts()`, read by `.questphase`).

### 2.1 Act 1 Split & Badlands Honeypot

| Fact Name | Category | Values | Writer | Purpose |
| --- | --- | --- | --- | --- |
| `edgerunners_act1_path` | State | `0` unset, `1` solo Smasher first, `2` Maine's crew Day 1 | REDscript | Act 1 binary timeline split |
| `edgerunners_honeypot_exposed` | State | `0` / `1` | REDscript | Kiwi spiked BD or 9 INT inspection revealed Badlands trap |
| `edgerunners_honeypot_bypass_15int` | State | `0` / `1` | REDscript | Player used 9 Intelligence (`KiwiInspectIntRequired() = 9`) netrunner inspection on Kiwi's shard |
| `edgerunners_kiwi_breach_failed` | State | `0` / `1` | REDscript | `1` when player slotted Kiwi's shard without inspecting or failed 9 INT check (knocks V out -> Vik's clinic -> 3 in-game hour delay -> Panam/Kiwi SMS -> 5 simultaneous objectives) |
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
| `edgerunners_lucy_psycho_failed` | State | `0` / `1` | REDscript | `1` once V approaches within `20m` of Lucy on open-street Japantown `(-642.24, 887.50, 19.91)`, triggering the false-alarm sighting failure banner and opening Regina's interactive SMS reply thread |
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
| `edgerunners_faraday_killed` | State | `0` / `1` | `RecordFaradayKilled()` | `1` once V kills Faraday on foot or shoots down / Self-Destructs the Trauma Team AV carrying him (`04d_finish_faraday` -> `Succeeded`) |
| `edgerunners_faraday_escaped` | State | `0` / `1` | `RecordFaradayEscaped()` | `1` if Faraday's Trauma Team AV reaches escape altitude before destruction, or if V leaves `> 150m` / reloads after Corpo Plaza resolves without killing Faraday (`04d_finish_faraday` -> `Failed`) |
| `edgerunners_faraday_evac_active` | State | `0` idle, `1` 60s countdown, `2` liftoff | `StartFaradayEvacCountdown()` / `OnFaradayEvacCountdownTick()` | Live state of the Corpo Plaza Faraday Trauma Team AV extraction timer (`1` = `Faraday Evac: 0:XX`, `2` = post-60s `AV Leaving!` shootdown window; cleared cleanly on mid-evac reload in `InitializeSessionState()`) |
| `edgerunners_faraday_evac_sec_left` | State | `0..75` | `OnFaradayEvacCountdownTick()` / `AddFaradayEvacSeconds()` | Remaining seconds before Faraday's Trauma Team AV lifts off (`60`s base, `+15`s per Emergency Brake quickhack during countdown; `4.5`s ascent pause during liftoff; max `2` stalls) |
| `edgerunners_faraday_credits_trigger` | **Trigger** | `0` / `1` | `EdgerunnersFeedbackSystem` / CR2W Patch A0 (`cyberpunk2077.questphase`) | `1` when Embers/Faraday death screen triggers; wakes Patch A0 `questSwitchToScenario_NodeType(MenuScenario_FinalBoards, forceOpenDuringFadeout=1)` to open WNS credits automatically over death fadeout and immediately resets to `0` |
| `edgerunners_spiked_bd_lock_active` | State | `0` / `1` | `EdgerunnersFeedbackSystem` | Mod-ownership latch (`1` while Spiked BD knockout gameplay restrictions are applied; scopes load-time cleanup so vanilla quest restrictions are never stripped) |
| `edgerunners_devil_trap_armed` | State | `0` / `1` | `ArmEndgameChoiceAfterCompletion()` | `1` once `edgerunners_2076` completes and `Nocturne Op55N1` is restored; arms Embers elevator trap & Arasaka Tower lobby solo assault trigger (disarmed when direct Reaper fires) |
| `edgerunners_trigger_direct_reaper` | **Trigger** | `0` / `1` / `2` | `TriggerDirectReaperAssault()` / CR2W latch | `1` when V walks up to the Arasaka Tower front doors on foot from **any Act or level** (new or existing saves); triggers patched `cyberpunk2077.questphase` -> `act_1.questphase` (`[161]`) -> `q115_afterlife.InSolo` (or Patch A/A2 when `q115` is already active), latching `= 2` at-most-once to launch `q115_death.questphase` (`InSolo` -> `In2`) |
| `edgerunners_reaper_death_credits` | State | `0` / `1` | CR2W Patch D2 (`q115_death.questphase`) / `EdgerunnersFeedbackSystem` | `1` when V dies during *(Don't Fear) The Reaper* (`q115_death [30].Out1 -> [46] dead_out`); suppresses companion voicemails in `final_boards.questphase` `[12]` and rolls the right-side `1280x720` non-looping 2-report N54 News credits playlist (`tv_n54_news_05` -> `tv_n54_news_07`) on immune `BUS_Music_FinalBoards (0x2B4B8920)`, resetting to `0` on exit to `MenuScenario_DeathMenu` |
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
| `edgerunners_post_test_wait_active` | State | `0` / `1` | `ArmPostTestOneDayDelay()` / `TickPostTestDelay()` | `1` while the 3 in-game hour (`PostTestDelayHours() = 3`, `10800s` `GameTime`) post-test delay is active before Panam / Kiwi SMS delivery |
| `edgerunners_post_test_target_day` | State | `Int32` day | `ArmPostTestOneDayDelay()` | Target expiry day for the 3 in-game hour post-test delay (handles midnight rollover) |
| `edgerunners_post_test_target_sec` | State | `0..86399` | `ArmPostTestOneDayDelay()` | Target time-of-day in seconds (`Hours*3600 + Minutes*60 + Seconds`) for the 3 in-game hour post-test delay |
| `edgerunners_post_test_panam_sent` | State | `0` / `1` | `TickPostTestDelay()` | `1` once Panam's Sunset Motel hangout SMS (`msg_panam_badlands_drinks`) is sent (10s real-time before Kiwi's apology SMS) |
| `edgerunners_post_test_kiwi_apology_sent` | State | `0` / `1` | `FireKiwiApologyAndFourObjectives()` | `1` once Kiwi's panicked apology SMS (`msg_kiwi_apology_sos`) fires and arms all 5 simultaneous optional objectives (`03_badlands_extract`, `04c_arasaka_distraction`, `03b_save_kiwi`, `04_corpo_plaza`, `04d_finish_faraday`) |
| `edgerunners_panam_motel_hangout_active` | State | `0` / `1` | `TickPostTestDelay()` | `1` iff Panam is alive AND V started Panam's questline (`q103_active >= 1 || q103_done >= 1`); gates Panam, Mitch, and mortal Ozob + massive sandwich rig at Sunset Motel |
| `edgerunners_ozob_dead` | State | `0` / `1` | `EdgerunnersStateSystem.RecordOzobDeath()` | `1` once mortal Ozob (clone or vanilla) dies; persists `mq025_ozob_exploded = 1`, `mq035_done = 1`, `mq035_ow_despawn = 1`, fails/hides `mq025_06_pacifica`, `mq035_ozob`, and `edgerunners_ozob_hangout`, suppresses respawned vanilla Ozob, and blocks `contacts/ozob` phone/SMS |
| `edgerunners_ozob_motel_survived` | State | `0` / `1` | `EdgerunnersEncounterSystem.OnEncounterMonitorTick()` | `1` once Sunset Motel Ozob survives Badlands Wave 3 clear or extraction completion while alive |
| `edgerunners_ozob_romance_unlocked` | State | `0` / `1` | `EdgerunnersEncounterSystem.TickOzobRomance()` | `1` once Ozob is alive (`edgerunners_ozob_dead == 0 && mq025_ozob_exploded == 0`) AND (`edgerunners_ozob_motel_survived == 1 || mq035_done >= 1`) |
| `edgerunners_ozob_romance_active` | State | `0` / `1` | `EdgerunnersEncounterSystem` | `1` while an accepted Ozob apartment hangout invite/visit is active |
| `edgerunners_ozob_hangout_stage` | State | `0..3` | `EdgerunnersEncounterSystem` | `0` idle, `1` invite SMS awaiting reply, `2` accepted / awaiting apartment entry, `3` mortal Ozob spawned indoors (walking into V's apartment during stage `2`/`3` triggers a guaranteed **100% / 10s** MaxTac breach once per visit, bypassing normal 30%/30s/cooldown/`>10` cyberpsycho gates) |
| `edgerunners_ozob_apt_idx` | State | `-1` or `0..4` | `EdgerunnersEncounterSystem` | Index of V's apartment (`0` H10, `1` Corpo Plaza, `2` The Glen, `3` Northside, `4` Japantown) hosting the active Ozob hangout |
| `edgerunners_ozob_visit_count` | State | `0..N` | `EdgerunnersEncounterSystem.FinishOzobHangout()` | Completed Ozob apartment hangout count |
| `edgerunners_ozob_cd_set` | State | `0` / `1` | `ArmOzobRomanceCooldown()` / `IsOzobRomanceOnCooldown()` | `1` while the 2 in-game day Ozob romance hangout cooldown is armed (auto-clears on expiry or death) |
| `edgerunners_ozob_cd_day` | State | `Int32` day | `ArmOzobRomanceCooldown()` | `GameTime.Days(now) + 2` expiry day for the Ozob romance cooldown (zero `Int32` overflow) |
| `edgerunners_ozob_cd_sec` | State | `0..86399` | `ArmOzobRomanceCooldown()` | Expiry time-of-day in seconds (`Hours*3600 + Minutes*60 + Seconds`) paired with `edgerunners_ozob_cd_day` |
| `edgerunners_crew_arrived_motel` | State | `0` / `1` | `EdgerunnersEncounterSystem` | `1` once surviving Edgerunners crew physically reaches Sunset Motel, leaves V's streaming bubble (`>= 130m`) during post-Corpo-Plaza transit, or Corpo Plaza resolves with zero living crew; unlocks the Sunset Motel crew reunion hangout |
| `edgerunners_getaway_suv_destroyed` | State | `0` / `1` | `EdgerunnersEncounterSystem` | `1` once Falco's original Corpo Plaza getaway SUV (or its parked Sunset Motel reunion instance) is destroyed; prevents respawning the parked SUV at Sunset Motel |
| `edgerunners_mikoshi_first_done` | State | `0` / `1` | `FinalizeMikoshiFirstSurfaceFlash()` / `SyncMikoshiFirstDoneBackfill()` | Permanent gate (`0` = first-run vanilla `q115_12d_mikoshi.scene -> q116 -> 1st-run fight-out -> white flash -> q203/q204`; `1` = completed Mikoshi once, routing all subsequent Arasaka solo runs into the fixed-tier Repeat Data-Heist Raid) |
| `edgerunners_mikoshi_raid_count` | State | `0..N` | `EdgerunnersEncounterSystem.CompleteMikoshiRepeatRaidExtraction()` | Completed repeat Arasaka Data-Heist Raid counter (informational raid count; repeat raids use a fixed-tier plateau of 3 waves × `12` elites in Smasher's Hall, `16` main-floor Nest/corridor/branch counter-wave guards, `9` Lobby ambush, 1.5x HP, 1.35x damage, flat `2077` eddies + `10` Tier-5 Item / `5` Tier-5 Quickhack components) |
| `edgerunners_mikoshi_raid_phase` | State | `0..4` | CR2W Patch C2 / `EdgerunnersEncounterSystem` / CR2W Patch A3 | Active repeat Arasaka Data-Heist Raid state (`0` idle, `1` Smasher's Hall 3-wave × 12 defense with `#q116_dvc_mikoshi_room_door` locked, `2` Mikoshi Access Point hub `207604`, `3` Nest/corridor fight-out to dual exits: Service Exit hub `207605` at `(-1472.2, 100.4, -26.6)` -> `TeleportToGroundSafe` to outdoor east side-alley `(-1420.0, 180.0, 11.0)` OR Arasaka Van hub `207606` at `(-1483.9, 156.2, -26.7)` -> `Vehicle.v_standard25_villefort_columbus_arasaka` outside Tower at `(-1445.65, 84.00, 15.35)`, `4` immediate repeat extraction, `09_solo` `Succeeded`, and *Nocturne Op55N1* (`02_sickness` / `02b_storm_arasaka_tower`) respawn) |
| `edgerunners_reaper_raid_extract_done` | State | `0` / `1` / `2` | `CompleteMikoshiRepeatRaidExtraction()` / CR2W Patch A3 (`q115_afterlife.questphase`) | `1` when V exits the Arasaka Tower front doors in Phase 4; wakes Patch A3 pause barrier to latch `= 2`, `CutControl([70])`, and run the full `q115` free-roam restore without touching player possession or `edgerunners_trigger_direct_reaper` |
| `edgerunners_q116_cyberspace_active` | State | `0` / `1` | CR2W Patch K (`q116_cyberspace.questphase`) / Patch H2/I2 / REDscript | `1` while 1st-run Reaper Cyberspace (`q116_cyberspace [9].In2` gated on `edgerunners_first_escape_phase == 1`) through epilogue handoff is active; cleared to `0` after `q203_legend [11]` or `q204_reborn [0]` starts (plus REDscript safety clear on `q203_active == 1 \|\| q204_active == 1 \|\| EpilogueFreeroamRestored() == 1`) |
| `edgerunners_first_escape_phase` | State | `0..6` | CR2W Patch C2 / Patch K / `EdgerunnersEncounterSystem` / Patch H2/I2 | Monotonic 1st-run Mikoshi fight-out state (`0` idle, `1` armed on 1st Reaper jack-in, `2` legacy settle path, `3` Nest fight-out active after Well/Bridge choice, `4` legacy Lobby phase, `5` surface white flash latched at Service Exit / Arasaka Van, `6` handoff ready set before `mikoshi_first_done = 1` unblocking Patch K Barrier #2 `>= 6`, cleared to `0` when `q203_legend`/`q204_reborn` starts) |
| `edgerunners_mikoshi_choice_pending` | State | `0` / `1` | CR2W Patch K (`q116_cyberspace.questphase`) / `EdgerunnersEncounterSystem` / Patch H2/I2 | `1` while Patch K awaits the player's 3-option Mikoshi choice (`hub 207608`: `Jack In` / `Leave as Johnny` / `Leave as V`); cleared to `0` on selection and on `q203_legend`/`q204_reborn` entry |
| `edgerunners_mikoshi_choice` | State | `0` / `1` / `2` / `3` | `EdgerunnersEncounterSystem.HandleMikoshiChoiceSelection()` / CR2W Patch K / Patch H2/I2 | Player's 1st-run Mikoshi choice (`0` unset, `1` = Leave as V -> `[2]` `q203_out`, `2` = Leave as Johnny -> `[3]` `q204_out`, `3` = Jack In -> full vanilla Cyberspace `[30]` -> `[11]` -> `[4]` -> `[55]/[56]` -> `[2]/[3]`); cleared to `0` on `q203_legend`/`q204_reborn` entry and replay |
| `edgerunners_mikoshi_alt_vo` | State | `0` / `1` | CR2W Patch L2 (`q115_12c_tower_nest.scene`) / `EdgerunnersEncounterSystem.OnMikoshiAltVoFactChanged()` | Set to `1` immediately before `$nestJohnnySec` (`3100ms`) on Option B1 (`q110_done == 0 && edgerunners_mikoshi_first_done == 0`) to trigger audio-only Wave-2 `johnny_001` (`er2076_055`) without duplicate subtitles; reset to `0` by `ResetAllStoryFacts()` |
| `edgerunners_cfg_embers_trap_off` | Config | `0` ON (default), `1` OFF | `EdgerunnersTerminalConfigUI` (`NETdir://edgerunners2076.sys`) | User toggle preserved across `ResetAllStoryFacts()`; `1` disables the Embers elevator trap (`IsEmbersTrapActive` returns `false`) so V can ride normally to Hanako |
| `edgerunners_cfg_mortal_romances_off` | Config | `0` ON (default), `1` OFF | `EdgerunnersTerminalConfigUI` (`NETdir://edgerunners2076.sys`) | User toggle preserved across `ResetAllStoryFacts()`; `1` protects Panam, Judy, River, Kerry, Mitch & non-fist-fight Ozob (`Immortal` + `PreProcess`/`OnPotentialDeath` guards), clears dead flags, restores pre-death snapshots, and enables pre-`OnGameAttached` PS reset for dead Ozob |
| `edgerunners_cfg_apt_maxtac_off` | Config | `0` ON (default), `1` OFF | `EdgerunnersTerminalConfigUI` (`NETdir://edgerunners2076.sys`) | User toggle preserved across `ResetAllStoryFacts()`; `1` prevents high-cyberpsycho (`>10`) apartment MaxTac raids and immediately cancels pending/active non-Ozob raids (Ozob's 100%/10s raid always stays active) |
| `edgerunners_cfg_mortal_vendors_off` | Config | `0` ON (default), `1` OFF | `EdgerunnersTerminalConfigUI` (`NETdir://edgerunners2076.sys`) | User toggle preserved across `ResetAllStoryFacts()`; `1` protects vendors (Viktor, Misty, ripperdocs, shop vendors) with `Immortal` + pre-`OnGameAttached` PS reset while keeping apartment/shop safe-zone firearm unlock intact |
| `edgerunners_snap_panam_lover` | State | `0` none, `orig + 1` | `RecordRomanceDeath()` / `ResurrectDeadRomancesAndKeyNpcs()` | Pre-death snapshot of `sq027_panam_lover` written before stay-dead cleanup; restored when Mortal Romances is toggled OFF |
| `edgerunners_snap_judy_lover` | State | `0` none, `orig + 1` | `RecordRomanceDeath()` / `ResurrectDeadRomancesAndKeyNpcs()` | Pre-death snapshot of `sq030_judy_lover` written before stay-dead cleanup; restored when Mortal Romances is toggled OFF |
| `edgerunners_snap_river_lover` | State | `0` none, `orig + 1` | `RecordRomanceDeath()` / `ResurrectDeadRomancesAndKeyNpcs()` | Pre-death snapshot of `sq029_river_lover` written before stay-dead cleanup; restored when Mortal Romances is toggled OFF |
| `edgerunners_snap_kerry_rel` | State | `0` none, `orig + 1` | `RecordRomanceDeath()` / `ResurrectDeadRomancesAndKeyNpcs()` | Pre-death snapshot of `sq028_kerry_relationship` written before stay-dead cleanup; restored when Mortal Romances is toggled OFF |
| `edgerunners_snap_ozob_mq035_done` | State | `0` none, `orig + 1` | `RecordOzobDeath()` / `ResurrectDeadRomancesAndKeyNpcs()` | Pre-death snapshot of `mq035_done` written before Ozob stay-dead cleanup |
| `edgerunners_snap_ozob_mq025_exploded` | State | `0` none, `orig + 1` | `RecordOzobDeath()` / `ResurrectDeadRomancesAndKeyNpcs()` | Pre-death snapshot of `mq025_ozob_exploded` written before Ozob stay-dead cleanup |
| `edgerunners_snap_ozob_romance_active` | State | `0` none, `orig + 1` | `RecordOzobDeath()` / `ResurrectDeadRomancesAndKeyNpcs()` | Pre-death snapshot of `edgerunners_ozob_romance_active` written before Ozob stay-dead cleanup |
| `edgerunners_snap_ozob_hangout_stage` | State | `0` none, `orig + 1` | `RecordOzobDeath()` / `ResurrectDeadRomancesAndKeyNpcs()` | Pre-death snapshot of `edgerunners_ozob_hangout_stage` written before Ozob stay-dead cleanup |
| `edgerunners_snap_crowd_gfx` | State | `0` none, `orig + 1` | `ApplyCorpoPlazaCrowdThrottle()` / `RestoreCorpoPlazaCrowdDensity()` | Pre-fight snapshot of PC `/graphics/performance` `CrowdDensity` index (`0=Low, 1=Medium, 2=High`) saved when Corpo Plaza combat starts; automatically restored on fight exit, cleanup, `OnDetach()`, or mid-fight save/reload |
| `edgerunners_snap_crowd_gmpl` | State | `0` none, `orig + 1` | `ApplyCorpoPlazaCrowdThrottle()` / `RestoreCorpoPlazaCrowdDensity()` | Pre-fight snapshot of legacy `/gameplay/performance` `CrowdDensity` index (`0=Low, 1=Medium, 2=High`) saved when Corpo Plaza combat starts; automatically restored on fight exit, cleanup, `OnDetach()`, or mid-fight save/reload |
| `edgerunners_lucy_took_david_jacket` | State | `0` / `1` | `EdgerunnersEncounterSystem.HandleLucyMotelRomanceChoice()` | `1` after Lucy strips David's jacket (`Items.MQ049_martinez_jacket`) from V's equipment/inventory/wardrobe when David is dead; locks V from re-transmogging it until Lucy drops it |
| `edgerunners_lucy_david_jacket_dropped` | State | `0` / `1` | `EdgerunnersMortalitySystem.DropLucyDavidJacketOnGround()` | `1` once Lucy drops David's jacket onto the ground on death (guarantees 1-drop loot and lifts V's transmog lock) |
| `edgerunners_lucy_motel_rejected` | State | `0` / `1` | `EdgerunnersEncounterSystem.HandleLucyMotelRomanceChoice()` | `1` after V attempts the Sunset Motel romance prompt (`hub 207612`) with Lucy; suppresses further motel romance prompts |
| `edgerunners_kiwi_balcony_trap_done` | State | `0` / `1` | `EdgerunnersEncounterSystem.OnKiwiBalconyTrapStep()` | `1` after Kiwi's Sunset Motel 2nd-floor balcony "Room 102" System Collapse trap completes (`hub 207611`) |
| `edgerunners_kiwi_netdriver_delta` | State | `0` or eddy amount | `EdgerunnersEncounterSystem.OnKiwiBalconyTrapStep()` / `FormatKiwiDynamicSms()` | Exact eddies deducted (NetWatch Netdriver real-time buy price) or `+10` pity fare, substituted for `{AMOUNT}` across all 6 phone/SMS UI render paths |
| `edgerunners_kiwi_netdriver_pity` | State | `0` charged, `1` pity | `EdgerunnersEncounterSystem.OnKiwiBalconyTrapStep()` | `1` when NetWatch Netdriver price exceeded `eddies / 2` (Kiwi leaves `+10` eddies + sends `msg_kiwi_room102_pity`); `0` when charged (`msg_kiwi_room102_charged`) |
| `edgerunners_steve_dead` | State | `0` / `1` | `EdgerunnersMortalitySystem.HandlePuppetDeath()` / `EdgerunnersStateSystem.RecordSteveDeath()` | `1` if Steve (`Character.Steve`, post-`q204` Pacifica stairs) is killed so he stays permanently dead on revisit |

