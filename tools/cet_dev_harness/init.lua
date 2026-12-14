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
    embersWatch = false,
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
    devilTrap = false,
    rogueDeploy = true,
    friendlyFire = true,
    aldecDeploy = 0,
    panamDead = 0,
    mitchDead = 0,
    rogueDead = 0,
    davidDead = 0,
    trapArmed = 0,
    arasakaChosen = 0,
    trapTriggered = 0,
    smasherTargetPct = 80,
    smasherLivePct = -1.0,
    overrideBuff = false,
    smasherDefeated = 0,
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
  print("devil_trap_armed=" .. tostring(getFact("edgerunners_devil_trap_armed"))
    .. " rooftop_arasaka_chosen=" .. tostring(getFact("edgerunners_rooftop_arasaka_chosen"))
    .. " devil_trap_triggered=" .. tostring(getFact("edgerunners_devil_trap_triggered")))
  if stateSys then
    print("q115 Panam=" .. tostring(stateSys:CanCallPanamOnRooftop())
      .. " Rogue=" .. tostring(stateSys:CanCallRogueOnRooftop())
      .. " Reaper=" .. tostring(stateSys:CanTriggerDontFearTheReaper())
      .. " DevilTrap=" .. tostring(stateSys:ShouldArmDevilElevatorTrap()))
  end
  if mortSys then
    print("mortality DavidClamp=" .. tostring(mortSys:IsDavidClampActive())
      .. " PanamBleed=" .. tostring(mortSys:GetPanamBleedoutRemaining())
      .. " MitchBleed=" .. tostring(mortSys:GetMitchBleedoutRemaining()))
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
  s.embersWatch = encSys:IsEmbersWatchActive()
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
  s.devilTrap = stateSys:ShouldArmDevilElevatorTrap()
  s.rogueDeploy = stateSys:IsRogueDeployingToCorpoPlaza()
  s.friendlyFire = stateSys:IsAllyFriendlyFireEnabled()
  s.aldecDeploy = getFact("edgerunners_aldec_deploy")
  s.panamDead = getFact("edgerunners_panam_dead")
  s.mitchDead = getFact("edgerunners_mitch_dead")
  s.rogueDead = getFact("edgerunners_rogue_dead")
  s.davidDead = getFact("edgerunners_david_dead")
  s.trapArmed = getFact("edgerunners_devil_trap_armed")
  s.arasakaChosen = getFact("edgerunners_rooftop_arasaka_chosen")
  s.trapTriggered = getFact("edgerunners_devil_trap_triggered")
  s.smasherTargetPct = math.floor(encSys:ComputeSmasherStartingHealthPercent() + 0.5)
  s.smasherLivePct = castSys:GetLiveSmasherHealthPercent()
  s.overrideBuff = encSys:IsOverrideBuffActive()
  s.smasherDefeated = getFact("edgerunners_smasher_defeated")

  local player = Game.GetPlayer()
  if player then
    local p = player:GetWorldPosition()
    s.posX, s.posY, s.posZ = p.x, p.y, p.z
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

    if ImGui.Button("Aldecaldos: Badlands") then
      queueAction(function() local e = getSystem(EdgerunnersDev.encounterSystemName); if e then e:SelectAldecaldoBadlandsOnly() end end)
    end
    ImGui.SameLine()
    if ImGui.Button("Aldecaldos: Both") then
      queueAction(function() local e = getSystem(EdgerunnersDev.encounterSystemName); if e then e:SelectAldecaldoBoth() end end)
    end
    ImGui.SameLine()
    if ImGui.Button(s.rogueDeploy and "Rogue: Join" or "Rogue: Skip") then
      queueAction(function()
        local e = getSystem(EdgerunnersDev.encounterSystemName)
        local st = getSystem(EdgerunnersDev.stateSystemName)
        if e and st then
          if st:IsRogueDeployingToCorpoPlaza() then
            e:SelectRogueSkip()
          else
            e:SelectRogueJoin()
          end
        end
      end)
    end

    if ImGui.Button("Side With Arasaka") then
      queueAction(function() local e = getSystem(EdgerunnersDev.encounterSystemName); if e then e:ChooseArasakaOnRooftop() end end)
    end
    ImGui.SameLine()
    if ImGui.Button("Cleanup Encounters") then
      queueAction(function() local e = getSystem(EdgerunnersDev.encounterSystemName); if e then e:CleanupAllEncounters() end end)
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
    if ImGui.Button("TP: Misty's Rooftop") then
      queueAction(function() local c = getSystem(EdgerunnersDev.castSystemName); if c then c:TeleportToIndoorSafe(-1550.06, 1204.86, 17.20, 0.0) end end)
    end
    ImGui.SameLine()
    if ImGui.Button("TP: Embers") then
      queueAction(function() local c = getSystem(EdgerunnersDev.castSystemName); if c then c:TeleportToIndoorSafe(-1794.0, -536.5, 11.4, -75.0) end end)
    end

    ImGui.Separator()
    ImGui.Text("2. Triage & Combat")
    if ImGui.Button("Save David") then
      queueAction(function() local st = getSystem(EdgerunnersDev.stateSystemName); if st then st:ResolveTriageSaveDavid(false) end end)
    end
    ImGui.SameLine()
    if ImGui.Button("Save Rogue") then
      queueAction(function() local st = getSystem(EdgerunnersDev.stateSystemName); if st then st:ResolveTriageSaveRogue() end end)
    end
    ImGui.SameLine()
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
          fb:ClearDevilElevatorTrapEffects()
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
          fb:ClearDevilElevatorTrapEffects()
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
        "Wave: %d (%d left) | Cache: %dm (Kiroshi:%s) | Exit: %dm | Embers:%s",
        s.waveIdx, s.waveEnemies, s.cacheDist, tostring(s.kiroshiFound), s.exitDist, tostring(s.embersWatch)
      ))
    end
    ImGui.Text(string.format(
      "Pos: %.1f, %.1f, %.1f | Ext: %ds (Out:%d Ghost:%d Fail:%d) | Bleed P:%ds M:%ds",
      s.posX, s.posY, s.posZ, s.extSec, s.extOutcome, s.ghostPing, s.questFailed, s.panamBleed, s.mitchBleed
    ))
    ImGui.Text(string.format(
      "q115 Panam:%s Rogue:%s Reaper:%s DevilTrap:%s | RogueJoin:%s | FF:%s",
      tostring(s.canPanam), tostring(s.canRogue), tostring(s.canReaper), tostring(s.devilTrap),
      tostring(s.rogueDeploy), tostring(s.friendlyFire)
    ))
    local liveStr = s.smasherLivePct >= 0.0 and string.format("%d%%", math.ceil(s.smasherLivePct)) or "--"
    ImGui.Text(string.format(
      "Aldec:%d | Dead P:%d M:%d R:%d D:%d | Trap Arm:%d Ara:%d Trig:%d | Smasher Target:%d%% Live:%s | OvBuff:%s Dead:%d",
      s.aldecDeploy, s.panamDead, s.mitchDead, s.rogueDead, s.davidDead,
      s.trapArmed, s.arasakaChosen, s.trapTriggered, s.smasherTargetPct, liveStr,
      tostring(s.overrideBuff), s.smasherDefeated
    ))
    if s.faceDumpStatus ~= "" then
      ImGui.Text("Face Dump: " .. s.faceDumpStatus)
    end
  end
  ImGui.End()
end)

return EdgerunnersDev
