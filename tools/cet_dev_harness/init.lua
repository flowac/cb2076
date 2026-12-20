-- Dev-only Cyber Engine Tweaks (CET 1.39.0) test harness for Edgerunners 2076.
-- Install ONLY during local playtesting at:
--   <Cyberpunk 2077>\bin\x64\plugins\cyber_engine_tweaks\mods\edgerunners2076_dev\init.lua
-- All engine/REDscript calls are queued out of onDraw (D3D12::Present) and executed
-- strictly on the main game tick inside onUpdate (CRunningState::OnTick).

local EdgerunnersDev = {
  overlayOpen = false,
  stateSystemName = "Edgerunners2076.EdgerunnersStateSystem",
  mortalitySystemName = "Edgerunners2076.EdgerunnersMortalitySystem",
  feedbackSystemName = "Edgerunners2076.EdgerunnersFeedbackSystem",
  castSystemName = "Edgerunners2076.EdgerunnersCastSystem",
  encounterSystemName = "Edgerunners2076.EdgerunnersEncounterSystem",
  pendingActions = {},
  refreshTimer = 0.0,
  uiState = {
    ready = false,
    castCount = 0,
    pendingName = "",
    waveIdx = 0,
    waveEnemies = 0,
    cacheDist = -1,
    kiroshiFound = false,
    exitDist = -1,
    extSec = 0,
    extOutcome = 0,
    ghostPing = 0,
    questFailed = 0,
    panamBleed = 0,
    mitchBleed = 0,
    davidClamp = false,
    canPanam = true,
    canRogue = true,
    canReaper = true,
    rogueDeploy = true,
    friendlyFire = true,
    aldecDeploy = 0,
    panamDead = 0,
    mitchDead = 0,
    rogueDead = 0,
    davidDead = 0,
    faradaySms = 0,
    faradayReply = 0,
    faradayKill = 0,
    devilTrapArmed = 0,
    triggerDirectReaper = 0,
    davidCdActive = 0,
    davidSecLeft = 0,
    davidStartPct = 0,
    smasherTargetPct = 80,
    smasherLivePct = -1.0,
    overrideBuff = false,
    smasherDefeated = 0,
    mikoshiMusic = false,
    q203OptOut = 0,
    q204OptOut = 0,
    epilogueRestored = 0,
    sceneTier = 0,
    q204Active = 0,
    airTrafficOff = 0,
    faceDumpStatus = "",
    posX = 0.0,
    posY = 0.0,
    posZ = 0.0
  }
}

local function queueAction(fn)
  table.insert(EdgerunnersDev.pendingActions, fn)
end

local function getSystem(name)
  local container = Game.GetScriptableSystemsContainer()
  if not container then
    return nil
  end
  return container:Get(name)
end

local function getFact(name)
  local qs = Game.GetQuestsSystem()
  if not qs then
    return -1
  end
  return qs:GetFactStr(name)
end

local function teleportPlayer(label, x, y, z, yaw)
  local player = Game.GetPlayer()
  local tp = Game.GetTeleportationFacility()
  if not player or not tp then
    print("[Edgerunners2076] Teleport unavailable.")
    return
  end
  tp:Teleport(player, Vector4.new(x, y, z, 1.0), EulerAngles.new(0.0, 0.0, yaw))
  print(string.format("[Edgerunners2076] Teleported to %s (%.2f, %.2f, %.2f, yaw=%.1f)", label, x, y, z, yaw))
end

local function dumpPlayerFacePreset()
  local castSys = getSystem(EdgerunnersDev.castSystemName)
  if not castSys then
    EdgerunnersDev.uiState.faceDumpStatus = "Dump V Face failed: CastSystem unavailable"
    print("[Edgerunners2076] " .. EdgerunnersDev.uiState.faceDumpStatus)
    return
  end

  local dump = castSys:DumpPlayerAppearancePreset()
  print(dump)

  local lineCount = 0
  for _ in string.gmatch(dump, "[^\r\n]+") do
    lineCount = lineCount + 1
  end

  local outName = "edgerunners2076_v_preset_dump.txt"
  local f, err = io.open(outName, "w")
  if f then
    f:write(dump)
    f:close()
    EdgerunnersDev.uiState.faceDumpStatus = string.format("Saved %d lines -> %s", lineCount, outName)
  else
    EdgerunnersDev.uiState.faceDumpStatus = string.format("Printed %d lines (file write failed: %s)", lineCount, tostring(err))
  end
  print("[Edgerunners2076] " .. EdgerunnersDev.uiState.faceDumpStatus)
end

local function printPlayerPosition()
  local player = Game.GetPlayer()
  if not player then
    print("[Edgerunners2076] Player not available.")
    return
  end
  local pos = player:GetWorldPosition()
  local yaw = player:GetWorldYaw()
  print("=== [Edgerunners2076] World Position ===")
  print(string.format("REDscript: pos.X = %.2f; pos.Y = %.2f; pos.Z = %.2f; pos.W = 1.0;", pos.x, pos.y, pos.z))
  print(string.format("CET Lua  : Vector4.new(%.2f, %.2f, %.2f, 1.0), yaw=%.1f", pos.x, pos.y, pos.z, yaw))
end

function EdgerunnersDev.DumpLive()
  local encSys = getSystem(EdgerunnersDev.encounterSystemName)
  if not encSys then
    print("[Edgerunners2076] EncounterSystem not available.")
    return
  end
  local snap = encSys:BuildLiveDebugSnapshot()
  print(snap)
  local f, err = io.open("live_debug.txt", "w")
  if f then
    f:write(snap)
    f:close()
    print("[Edgerunners2076] Saved live debug snapshot -> live_debug.txt")
  else
    print("[Edgerunners2076] live_debug.txt write failed: " .. tostring(err))
  end
end

function EdgerunnersDev.DumpState()
  local stateSys = getSystem(EdgerunnersDev.stateSystemName)
  local mortSys = getSystem(EdgerunnersDev.mortalitySystemName)
  print("=== [Edgerunners2076] State Dump ===")
  print("extraction_active=" .. tostring(getFact("edgerunners_badlands_extraction_active"))
    .. " seconds_left=" .. tostring(getFact("edgerunners_extraction_seconds_left"))
    .. " outcome=" .. tostring(getFact("edgerunners_extraction_outcome"))
    .. " override=" .. tostring(getFact("edgerunners_override_picked_up"))
    .. " ghost_ping=" .. tostring(getFact("edgerunners_ghost_ping_active"))
    .. " quest_failed=" .. tostring(getFact("edgerunners_quest_failed")))
  print("aldec_deploy=" .. tostring(getFact("edgerunners_aldec_deploy"))
    .. " panam_dead=" .. tostring(getFact("edgerunners_panam_dead"))
    .. " mitch_dead=" .. tostring(getFact("edgerunners_mitch_dead"))
    .. " rogue_incap=" .. tostring(getFact("edgerunners_rogue_incapacitated"))
    .. " rogue_dead=" .. tostring(getFact("edgerunners_rogue_dead"))
    .. " weyland_dead=" .. tostring(getFact("edgerunners_weyland_dead"))
    .. " friendly_fire=" .. tostring(getFact("edgerunners_cfg_friendly_fire")))
  print("triage_choice=" .. tostring(getFact("edgerunners_triage_choice"))
    .. " smasher_attempted=" .. tostring(getFact("edgerunners_smasher_attempted"))
    .. " smasher_retreated=" .. tostring(getFact("edgerunners_smasher_retreated"))
    .. " david_stabilized=" .. tostring(getFact("edgerunners_david_stabilized"))
    .. " david_dead=" .. tostring(getFact("edgerunners_david_dead")))
  print("faraday_sms_sent=" .. tostring(getFact("edgerunners_faraday_sms_sent"))
    .. " faraday_reply_choice=" .. tostring(getFact("edgerunners_faraday_reply_choice"))
    .. " faraday_trace_killed=" .. tostring(getFact("edgerunners_faraday_trace_killed"))
    .. " devil_trap_armed=" .. tostring(getFact("edgerunners_devil_trap_armed"))
    .. " trigger_direct_reaper=" .. tostring(getFact("edgerunners_trigger_direct_reaper")))
  print("smasher_defeated=" .. tostring(getFact("edgerunners_smasher_defeated"))
    .. " q116_smasher_defeated=" .. tostring(getFact("q116_smasher_defeated"))
    .. " q115_did_it_solo=" .. tostring(getFact("q115_did_it_solo"))
    .. " q115_done=" .. tostring(getFact("q115_done")))
  print("maine_psycho_sms=" .. tostring(getFact("edgerunners_maine_psycho_sms_sent"))
    .. " maine_psycho_done=" .. tostring(getFact("edgerunners_maine_psycho_done"))
    .. " maine_psycho_peaceful=" .. tostring(getFact("edgerunners_maine_psycho_peaceful"))
    .. " lucy_psycho_brief=" .. tostring(getFact("edgerunners_lucy_psycho_brief_sent"))
    .. " lucy_psycho_failed=" .. tostring(getFact("edgerunners_lucy_psycho_failed"))
    .. " lucy_psycho_done=" .. tostring(getFact("edgerunners_lucy_psycho_done"))
    .. " rebecca_psycho_brief=" .. tostring(getFact("edgerunners_rebecca_psycho_brief_sent"))
    .. " rebecca_psycho_failed=" .. tostring(getFact("edgerunners_rebecca_psycho_failed"))
    .. " rebecca_psycho_done=" .. tostring(getFact("edgerunners_rebecca_psycho_done"))
    .. " construction_ncpd_done=" .. tostring(getFact("edgerunners_construction_ncpd_done")))
  print("revenge_ambush_attempts=" .. tostring(getFact("edgerunners_revenge_ambush_attempts"))
    .. " revenge_ambush_done=" .. tostring(getFact("edgerunners_revenge_ambush_done"))
    .. " revenge_ambush_cd_active=" .. tostring(getFact("edgerunners_revenge_ambush_cd_active"))
    .. " revenge_ambush_cd_sec=" .. tostring(getFact("edgerunners_revenge_ambush_cd_sec"))
    .. " regina_lucy_warn_sent=" .. tostring(getFact("edgerunners_regina_lucy_warn_sent")))
  if stateSys then
    print("q115 Panam=" .. tostring(stateSys:CanCallPanamOnRooftop())
      .. " Rogue=" .. tostring(stateSys:CanCallRogueOnRooftop())
      .. " Reaper=" .. tostring(stateSys:CanTriggerDontFearTheReaper()))
  end
  if mortSys then
    print("mortality DavidClamp=" .. tostring(mortSys:IsDavidClampActive())
      .. " PanamBleed=" .. tostring(mortSys:GetPanamBleedoutRemaining())
      .. " MitchBleed=" .. tostring(mortSys:GetMitchBleedoutRemaining()))
  end
  local encSys = getSystem(EdgerunnersDev.encounterSystemName)
  if encSys then
    print("apartment vanilla_cyberpsychos=" .. tostring(encSys:GetVanillaReginaCyberpsychoCount())
      .. " in_apartment=" .. tostring(encSys:IsPlayerCurrentlyInApartment())
      .. " apt_idx=" .. tostring(encSys:GetCurrentApartmentIndex())
      .. " apt_raid_pending=" .. tostring(encSys:IsApartmentRaidPending())
      .. " apt_raid_alive=" .. tostring(encSys:GetAliveApartmentRaidMaxTacCount())
      .. " apt_raid_cd=" .. tostring(encSys:IsApartmentRaidCooldownActive())
      .. string.format(" apt_raid_cd_hrs=%.1f", encSys:GetApartmentRaidCooldownHoursRemaining()))
  end
end

local function refreshUiState()
  local stateSys = getSystem(EdgerunnersDev.stateSystemName)
  local mortSys = getSystem(EdgerunnersDev.mortalitySystemName)
  local fbSys = getSystem(EdgerunnersDev.feedbackSystemName)
  local castSys = getSystem(EdgerunnersDev.castSystemName)
  local encSys = getSystem(EdgerunnersDev.encounterSystemName)
  local s = EdgerunnersDev.uiState

  if not stateSys or not mortSys or not fbSys or not castSys or not encSys then
    s.ready = false
    return
  end

  s.ready = true
  s.castCount = castSys:GetSpawnedCastCount()
  s.pendingName = encSys:GetPendingLaunchName()
  s.waveIdx = encSys:GetActiveWaveIndex()
  s.waveEnemies = encSys:GetRemainingWaveEnemies()
  s.cacheDist = encSys:GetDistanceToCacheMeters()
  s.kiroshiFound = encSys:IsKiroshiCacheDetected()
  s.exitDist = encSys:GetDistanceToExitMeters()
  s.extSec = stateSys:GetExtractionTimeRemaining()
  s.extOutcome = getFact("edgerunners_extraction_outcome")
  s.ghostPing = getFact("edgerunners_ghost_ping_active")
  s.questFailed = getFact("edgerunners_quest_failed")
  s.panamBleed = mortSys:GetPanamBleedoutRemaining()
  s.mitchBleed = mortSys:GetMitchBleedoutRemaining()
  s.davidClamp = mortSys:IsDavidClampActive()
  s.canPanam = stateSys:CanCallPanamOnRooftop()
  s.canRogue = stateSys:CanCallRogueOnRooftop()
  s.canReaper = stateSys:CanTriggerDontFearTheReaper()
  s.rogueDeploy = stateSys:IsRogueDeployingToCorpoPlaza()
  s.friendlyFire = stateSys:IsAllyFriendlyFireEnabled()
  s.aldecDeploy = getFact("edgerunners_aldec_deploy")
  s.panamDead = getFact("edgerunners_panam_dead")
  s.mitchDead = getFact("edgerunners_mitch_dead")
  s.rogueDead = getFact("edgerunners_rogue_dead")
  s.davidDead = getFact("edgerunners_david_dead")
  s.faradaySms = getFact("edgerunners_faraday_sms_sent")
  s.faradayReply = getFact("edgerunners_faraday_reply_choice")
  s.faradayKill = getFact("edgerunners_faraday_trace_killed")
  s.devilTrapArmed = getFact("edgerunners_devil_trap_armed")
  s.triggerDirectReaper = getFact("edgerunners_trigger_direct_reaper")
  s.davidCdActive = getFact("edgerunners_david_countdown_active")
  s.davidSecLeft = getFact("edgerunners_david_seconds_left")
  s.davidStartPct = getFact("edgerunners_david_starting_hp_pct")
  s.smasherTargetPct = math.floor(encSys:ComputeSmasherStartingHealthPercent() + 0.5)
  s.smasherLivePct = castSys:GetLiveSmasherHealthPercent()
  s.overrideBuff = encSys:IsOverrideBuffActive()
  s.smasherDefeated = getFact("edgerunners_smasher_defeated")
  s.mikoshiMusic = encSys:IsMikoshiMusicPlaying()
  s.q203OptOut = getFact("edgerunners_q203_opt_out")
  s.q204OptOut = getFact("edgerunners_q204_opt_out")
  s.epilogueRestored = getFact("edgerunners_epilogue_freeroam_restored")
  s.q204Active = getFact("q204_active")
  s.airTrafficOff = getFact("air_traffic_off")

  local player = Game.GetPlayer()
  if player then
    local p = player:GetWorldPosition()
    s.posX, s.posY, s.posZ = p.x, p.y, p.z
    local okTier, tierVal = pcall(function() return PlayerPuppet.GetSceneTier(player) end)
    s.sceneTier = okTier and tonumber(tierVal) or 0
  end
end

registerForEvent("onInit", function()
  print("[Edgerunners2076 Dev] Loaded (main-thread onUpdate queue enabled).")
end)

registerForEvent("onOverlayOpen", function()
  EdgerunnersDev.overlayOpen = true
  EdgerunnersDev.refreshTimer = 1.0
end)

registerForEvent("onOverlayClose", function()
  EdgerunnersDev.overlayOpen = false
end)

-- Executes all queued button actions & refreshes cached UI state safely on the main game tick.
registerForEvent("onUpdate", function(dt)
  if #EdgerunnersDev.pendingActions > 0 then
    local actions = EdgerunnersDev.pendingActions
    EdgerunnersDev.pendingActions = {}
    for _, fn in ipairs(actions) do
      local ok, err = pcall(fn)
      if not ok then
        print("[Edgerunners2076 Dev] Action error: " .. tostring(err))
      end
    end
    refreshUiState()
  end

  if EdgerunnersDev.overlayOpen then
    EdgerunnersDev.refreshTimer = EdgerunnersDev.refreshTimer + dt
    if EdgerunnersDev.refreshTimer >= 0.15 then
      EdgerunnersDev.refreshTimer = 0.0
      refreshUiState()
    end
  end
end)

-- Pure ImGui rendering: ZERO engine/REDscript/physics calls inside onDraw.
registerForEvent("onDraw", function()
  if not EdgerunnersDev.overlayOpen then
    return
  end

  if ImGui.Begin("Edgerunners 2076") then
    local s = EdgerunnersDev.uiState
    if not s.ready then
      ImGui.Text("Waiting for Edgerunners2076 systems...")
      ImGui.End()
      return
    end

    ImGui.Text("1. Story & Encounters")
    if ImGui.Button("Act 1: Solo") then
      queueAction(function() local e = getSystem(EdgerunnersDev.encounterSystemName); if e then e:ChooseAct1Solo() end end)
    end
    ImGui.SameLine()
    if ImGui.Button("Act 1: Maine's Crew") then
      queueAction(function() local e = getSystem(EdgerunnersDev.encounterSystemName); if e then e:ChooseAct1MaineCrew() end end)
    end
    ImGui.SameLine()
    if ImGui.Button("Kiwi BD Breach") then
      queueAction(function() local e = getSystem(EdgerunnersDev.encounterSystemName); if e then e:AttemptKiwiBDBreach() end end)
    end

    if ImGui.Button("Send Faraday SMS") then
      queueAction(function() local e = getSystem(EdgerunnersDev.encounterSystemName); if e then e:TriggerFaradayBlackmailSmsNow() end end)
    end
    ImGui.SameLine()
    if ImGui.Button("David Timer -> 10s") then
      queueAction(function() local st = getSystem(EdgerunnersDev.stateSystemName); if st then st:FastForwardDavidCountdown(10) end end)
    end
    ImGui.SameLine()
    if ImGui.Button("Kiwi Timer -> 10s") then
      queueAction(function() local st = getSystem(EdgerunnersDev.stateSystemName); if st then st:FastForwardKiwiCountdown(10) end end)
    end
    ImGui.SameLine()
    if ImGui.Button("Cleanup Encounters") then
      queueAction(function() local e = getSystem(EdgerunnersDev.encounterSystemName); if e then e:CleanupAllEncounters() end end)
    end
    if ImGui.Button("Trigger Revenge Ambush") then
      queueAction(function() local e = getSystem(EdgerunnersDev.encounterSystemName); if e then e:StartRevengeAmbushTest() end end)
    end
    ImGui.SameLine()
    if ImGui.Button("Trigger Apartment MaxTac Raid") then
      queueAction(function() local e = getSystem(EdgerunnersDev.encounterSystemName); if e then e:DevTriggerApartmentMaxTacRaid() end end)
    end

    ImGui.Separator()
    ImGui.Text("Map Teleports (Safe Offset Outside Triggers)")
    if ImGui.Button("TP: Afterlife") then
      queueAction(function() local c = getSystem(EdgerunnersDev.castSystemName); if c then c:TeleportToGroundSafe(-1479.0, 1048.0, 23.66, -105.0) end end)
    end
    ImGui.SameLine()
    if ImGui.Button("TP: Vik's Clinic") then
      queueAction(function() local c = getSystem(EdgerunnersDev.castSystemName); if c then c:TeleportToIndoorSafe(-1544.5, 1231.0, 11.65, 45.0) end end)
    end
    ImGui.SameLine()
    if ImGui.Button("TP: Sunset Motel") then
      queueAction(function() local c = getSystem(EdgerunnersDev.castSystemName); if c then c:TeleportToGroundSafe(1576.0, -764.0, 49.95, -78.0) end end)
    end
    ImGui.SameLine()
    if ImGui.Button("TP: Gas Station") then
      queueAction(function() local c = getSystem(EdgerunnersDev.castSystemName); if c then c:TeleportToGroundSafe(1523.74, -1365.36, 51.50, 143.0) end end)
    end

    if ImGui.Button("TP: Corpo Plaza") then
      queueAction(function() local c = getSystem(EdgerunnersDev.castSystemName); if c then c:TeleportToIndoorSafe(-1601.04, 339.51, 6.73, -148.0) end end)
    end
    ImGui.SameLine()
    if ImGui.Button("TP: Construction Site") then
      queueAction(function() local c = getSystem(EdgerunnersDev.castSystemName); if c then c:TeleportToGroundSafe(-1134.0, 2662.0, 7.16, -78.0) end end)
    end
    ImGui.SameLine()
    if ImGui.Button("TP: Embers") then
      queueAction(function() local c = getSystem(EdgerunnersDev.castSystemName); if c then c:TeleportToGroundSafe(-1790.16, -481.79, 12.23, 180.0) end end)
    end
    ImGui.SameLine()
    if ImGui.Button("TP: Arasaka Tower") then
      queueAction(function() local c = getSystem(EdgerunnersDev.castSystemName); if c then c:TeleportToGroundSafe(-1445.65, 84.00, 15.35, 0.0) end end)
    end

    if ImGui.Button("TP: Maine Cyberpsycho") then
      queueAction(function() local c = getSystem(EdgerunnersDev.castSystemName); if c then c:TeleportToGroundSafe(-742.0, -1558.0, 7.55, -117.0) end end)
    end
    ImGui.SameLine()
    if ImGui.Button("TP: Japantown (Lucy)") then
      queueAction(function() local c = getSystem(EdgerunnersDev.castSystemName); if c then c:TeleportToLucyApproach() end end)
    end
    ImGui.SameLine()
    if ImGui.Button("TP: All Foods (Rebecca)") then
      queueAction(function() local c = getSystem(EdgerunnersDev.castSystemName); if c then c:TeleportToGroundSafe(-735.5, 2160.0, 53.05, 67.0) end end)
    end
    ImGui.SameLine()
    if ImGui.Button("Dev: Jump to Smasher Skip (Mikoshi)") then
      queueAction(function()
        local qs = Game.GetQuestsSystem()
        local jm = Game.GetJournalManager()
        local fb = getSystem(EdgerunnersDev.feedbackSystemName)
        if not qs or not jm then
          print("[Edgerunners2076] Jump to Smasher Skip aborted: QuestsSystem or JournalManager unavailable.")
          return
        end
        local hanakoEntry = jm:GetEntryByString("quests/meta/02_sickness/q115/02_meet_hanako", "gameJournalQuestObjective")
        local hanakoState = hanakoEntry and jm:GetEntryState(hanakoEntry) or nil
        local isHanakoActive = (hanakoState == gameJournalEntryState.Active)
        local findWayEntry = jm:GetEntryByString("quests/meta/09_solo/404/00b_find_way", "gameJournalQuestObjective")
        local findWayState = findWayEntry and jm:GetEntryState(findWayEntry) or nil
        local toMikoshiEntry = jm:GetEntryByString("quests/meta/09_solo/404/01e_to_mikoshi", "gameJournalQuestObjective")
        local toMikoshiState = toMikoshiEntry and jm:GetEntryState(toMikoshiEntry) or nil
        local isReaperInTower = (findWayState == gameJournalEntryState.Active) or (toMikoshiState == gameJournalEntryState.Active)
        local trigReaper = qs:GetFactStr("edgerunners_trigger_direct_reaper")
        local sorryFact = qs:GetFactStr("im_sorry_little_one")

        if isHanakoActive and trigReaper == 0 and sorryFact == 0 then
          print(string.format("[Edgerunners2076] Jump to Smasher Skip (pre-tower) pre-state: 02_meet_hanako=Active, trigger_direct_reaper=%d, im_sorry_little_one=%d", trigReaper, sorryFact))
          qs:SetFactStr("edgerunners_smasher_defeated", 1)
          qs:SetFactStr("q115_test_def_solo", 3)
          qs:SetFactStr("edgerunners_trigger_direct_reaper", 1)
          qs:SetFactStr("im_sorry_little_one", 1)
          local e = getSystem(EdgerunnersDev.encounterSystemName)
          if e then e:SyncWatchesFromFacts() end
          print(string.format("[Edgerunners2076] Jump to Smasher Skip (pre-tower) post-state: smasher_defeated=%d, q115_test_def_solo=%d, trigger_direct_reaper=%d, im_sorry_little_one=%d",
            qs:GetFactStr("edgerunners_smasher_defeated"),
            qs:GetFactStr("q115_test_def_solo"),
            qs:GetFactStr("edgerunners_trigger_direct_reaper"),
            qs:GetFactStr("im_sorry_little_one")))
          return
        end

        if isReaperInTower or trigReaper >= 1 then
          print(string.format("[Edgerunners2076] Jump to Smasher Skip (in-tower Reaper) pre-state: 00b_find_way=%s, 01e_to_mikoshi=%s, trigger_direct_reaper=%d",
            tostring(findWayState), tostring(toMikoshiState), trigReaper))
          qs:SetFactStr("edgerunners_smasher_defeated", 1)
          qs:SetFactStr("edgerunners_dev_skip_to_mikoshi", 1)
          local e = getSystem(EdgerunnersDev.encounterSystemName)
          if e then e:SyncWatchesFromFacts() end
          if fb then fb:ShowOnscreenMessage("Jumping to Mikoshi (Smasher Skip)...", 3.0) end
          print(string.format("[Edgerunners2076] Jump to Smasher Skip (in-tower Reaper) post-state: smasher_defeated=%d, dev_skip_to_mikoshi=%d",
            qs:GetFactStr("edgerunners_smasher_defeated"),
            qs:GetFactStr("edgerunners_dev_skip_to_mikoshi")))
          return
        end

        local msg = "Requires either 'Meet Hanako at Embers' (Nocturne Op55N1) OR active '(Don't Fear) The Reaper' inside Arasaka Tower."
        print(string.format("[Edgerunners2076] Jump to Smasher Skip blocked: 02_meet_hanako=%s, 00b_find_way=%s, 01e_to_mikoshi=%s, trigger_direct_reaper=%d, im_sorry_little_one=%d — %s",
          tostring(hanakoState), tostring(findWayState), tostring(toMikoshiState), trigReaper, sorryFact, msg))
        if fb then fb:ShowOnscreenMessage(msg, 5.0) end
      end)
    end

    ImGui.Separator()
    ImGui.Text("2. Combat & Recovery")
    if ImGui.Button("Stabilize David") then
      queueAction(function() local st = getSystem(EdgerunnersDev.stateSystemName); if st then st:RequestDavidStabilization() end end)
    end
    ImGui.SameLine()
    if ImGui.Button("Friendly Fire") then
      queueAction(function()
        local st = getSystem(EdgerunnersDev.stateSystemName)
        if st then st:SetAllyFriendlyFireEnabled(not st:IsAllyFriendlyFireEnabled()) end
      end)
    end
    ImGui.SameLine()
    if ImGui.Button("Clear Lockout") then
      queueAction(function()
        local fb = getSystem(EdgerunnersDev.feedbackSystemName)
        if fb then
          fb:ClearRelicSeizureEffects()
          fb:ClearFaradayTraceEffects()
          fb:ClearSpikedBdKnockoutEffects()
        end
      end)
    end

    ImGui.Separator()
    ImGui.Text(string.format("3. Cast Spawner [%d]", s.castCount))
    if ImGui.Button("Edgerunners Crew") then
      queueAction(function() local c = getSystem(EdgerunnersDev.castSystemName); if c then c:SpawnEdgerunnersCrew() end end)
    end
    ImGui.SameLine()
    if ImGui.Button("Rebecca") then
      queueAction(function() local c = getSystem(EdgerunnersDev.castSystemName); if c then c:SpawnRebecca() end end)
    end
    ImGui.SameLine()
    if ImGui.Button("Mortal Allies") then
      queueAction(function() local c = getSystem(EdgerunnersDev.castSystemName); if c then c:SpawnMortalAllies() end end)
    end
    ImGui.SameLine()
    if ImGui.Button("Full Cast") then
      queueAction(function() local c = getSystem(EdgerunnersDev.castSystemName); if c then c:SpawnFullCast() end end)
    end
    ImGui.SameLine()
    if ImGui.Button("Despawn All") then
      queueAction(function() local c = getSystem(EdgerunnersDev.castSystemName); if c then c:DespawnAllCast() end end)
    end

    ImGui.Separator()
    ImGui.Text("4. Utilities & Status")
    if ImGui.Button("Print V Pos") then
      queueAction(printPlayerPosition)
    end
    ImGui.SameLine()
    if ImGui.Button("Dump State") then
      queueAction(EdgerunnersDev.DumpState)
    end
    ImGui.SameLine()
    if ImGui.Button("Dump Live Debug") then
      queueAction(EdgerunnersDev.DumpLive)
    end
    ImGui.SameLine()
    if ImGui.Button("Dump V Face") then
      queueAction(dumpPlayerFacePreset)
    end
    ImGui.SameLine()
    if ImGui.Button("Test Mikoshi Music (Play/Stop)") then
      queueAction(function() local e = getSystem(EdgerunnersDev.encounterSystemName); if e then e:DevToggleMikoshiMusic() end end)
    end
    ImGui.SameLine()
    if ImGui.Button("Reset Story") then
      queueAction(function()
        local e = getSystem(EdgerunnersDev.encounterSystemName)
        local m = getSystem(EdgerunnersDev.mortalitySystemName)
        local fb = getSystem(EdgerunnersDev.feedbackSystemName)
        local st = getSystem(EdgerunnersDev.stateSystemName)
        if e then
          e:RestoreNocturneOp55N1()
          e:ReleaseActiveMissionLock()
          e:CleanupAllEncounters()
        end
        if m then m:CancelAllBleedoutTimers() end
        if fb then
          fb:ClearRelicSeizureEffects()
          fb:ClearFaradayTraceEffects()
          fb:ClearSpikedBdKnockoutEffects()
        end
        if st then st:ResetAllStoryFacts() end
        if fb then fb:ShowOnscreenMessage("EDGERUNNERS 2076: STORY FACTS RESET", 3.5) end
      end)
    end

    if s.pendingName ~= "" then
      ImGui.Text("Streaming: " .. s.pendingName .. "...")
    else
      ImGui.Text(string.format(
        "Wave: %d (%d left) | Cache: %dm (Kiroshi:%s) | Exit: %dm",
        s.waveIdx, s.waveEnemies, s.cacheDist, tostring(s.kiroshiFound), s.exitDist
      ))
    end
    ImGui.Text(string.format(
      "Pos: %.1f, %.1f, %.1f | Ext: %ds (Out:%d Ghost:%d Fail:%d) | Bleed P:%ds M:%ds",
      s.posX, s.posY, s.posZ, s.extSec, s.extOutcome, s.ghostPing, s.questFailed, s.panamBleed, s.mitchBleed
    ))
    ImGui.Text(string.format(
      "q115 Panam:%s Rogue:%s Reaper:%s | DevilTrap:%d DirectReaper:%d | RogueJoin:%s | FF:%s",
      tostring(s.canPanam), tostring(s.canRogue), tostring(s.canReaper),
      s.devilTrapArmed, s.triggerDirectReaper,
      tostring(s.rogueDeploy), tostring(s.friendlyFire)
    ))
    local liveStr = s.smasherLivePct >= 0.0 and string.format("%d%%", math.ceil(s.smasherLivePct)) or "--"
    ImGui.Text(string.format(
      "Aldec:%d | Dead P:%d M:%d R:%d D:%d | David HP:%d%% (%ds) | Faraday SMS:%d Reply:%d Kill:%d | Smasher Target:%d%% Live:%s | OvBuff:%s Dead:%d | MikoshiMusic:%s",
      s.aldecDeploy, s.panamDead, s.mitchDead, s.rogueDead, s.davidDead,
      s.davidStartPct, s.davidSecLeft,
      s.faradaySms, s.faradayReply, s.faradayKill, s.smasherTargetPct, liveStr,
      tostring(s.overrideBuff), s.smasherDefeated, tostring(s.mikoshiMusic)
    ))
    ImGui.Separator()
    ImGui.Text("5. Epilogue Opt-Out (q203/q204)")
    ImGui.Text(string.format(
      "q203_opt_out:%d | q204_opt_out:%d | restored:%d | SceneTier:%d | q204_active:%d | air_traffic_off:%d",
      s.q203OptOut, s.q204OptOut, s.epilogueRestored, s.sceneTier, s.q204Active, s.airTrafficOff
    ))
    if ImGui.Button("Trigger q203 Opt-Out Restore") then
      queueAction(function()
        local qs = Game.GetQuestsSystem()
        if qs then
          qs:SetFactStr("edgerunners_epilogue_freeroam_restored", 0)
          qs:SetFactStr("edgerunners_q203_opt_out", 1)
        end
        local fb = getSystem(EdgerunnersDev.feedbackSystemName)
        if fb then fb:StartEpilogueOptOutRestorePoll(false) end
      end)
    end
    ImGui.SameLine()
    if ImGui.Button("Trigger q204 Opt-Out Restore") then
      queueAction(function()
        local qs = Game.GetQuestsSystem()
        if qs then
          qs:SetFactStr("edgerunners_epilogue_freeroam_restored", 0)
          qs:SetFactStr("edgerunners_q204_opt_out", 1)
        end
        local fb = getSystem(EdgerunnersDev.feedbackSystemName)
        if fb then fb:StartEpilogueOptOutRestorePoll(true) end
      end)
    end
    ImGui.SameLine()
    if ImGui.Button("Run RestoreWorldAfterEndingOptOut") then
      queueAction(function()
        local fb = getSystem(EdgerunnersDev.feedbackSystemName)
        if fb then fb:RestoreWorldAfterEndingOptOut() end
      end)
    end
    ImGui.SameLine()
    if ImGui.Button("Reset Opt-Out Facts") then
      queueAction(function()
        local qs = Game.GetQuestsSystem()
        if qs then
          qs:SetFactStr("edgerunners_q203_opt_out", 0)
          qs:SetFactStr("edgerunners_q204_opt_out", 0)
          qs:SetFactStr("edgerunners_epilogue_freeroam_restored", 0)
        end
      end)
    end

    if s.faceDumpStatus ~= "" then
      ImGui.Text("Face Dump: " .. s.faceDumpStatus)
    end
  end
  ImGui.End()
end)

return EdgerunnersDev
