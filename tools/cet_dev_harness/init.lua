-- Dev-only Cyber Engine Tweaks (CET 1.39.0) test harness for Edgerunners 2076.
-- Install ONLY during local playtesting at:
--   <Cyberpunk 2077>\bin\x64\plugins\cyber_engine_tweaks\mods\Edgerunners2076Dev\init.lua
--   <Cyberpunk 2077>\bin\x64\plugins\cyber_engine_tweaks\mods\Edgerunners2076Dev\scenarios.lua
-- All engine/REDscript calls are queued out of onDraw (D3D12::Present) and executed
-- strictly on the main game tick inside onUpdate (CRunningState::OnTick).

local Scenarios = nil
local lastScenarioLoadError = nil

local function reloadScenarios()
  local chunk, loadErr = loadfile("scenarios.lua")
  if not chunk then
    Scenarios = nil
    lastScenarioLoadError = "loadfile error: " .. tostring(loadErr)
    print("[Edgerunners2076 Dev] Warning: failed to load scenarios.lua: " .. lastScenarioLoadError)
    return false, lastScenarioLoadError
  end
  local okExec, modOrErr = pcall(chunk)
  if not okExec then
    Scenarios = nil
    lastScenarioLoadError = "exec error: " .. tostring(modOrErr)
    print("[Edgerunners2076 Dev] Warning: failed to execute scenarios.lua: " .. lastScenarioLoadError)
    return false, lastScenarioLoadError
  end
  if type(modOrErr) ~= "table" or type(modOrErr.build) ~= "function" then
    Scenarios = nil
    lastScenarioLoadError = "scenarios.lua did not return a table with a build() function"
    print("[Edgerunners2076 Dev] Warning: " .. lastScenarioLoadError)
    return false, lastScenarioLoadError
  end
  Scenarios = modOrErr
  lastScenarioLoadError = nil
  return true, nil
end

local EdgerunnersDev = {
  overlayOpen = false,
  stateSystemName = "Edgerunners2076.EdgerunnersStateSystem",
  mortalitySystemName = "Edgerunners2076.EdgerunnersMortalitySystem",
  feedbackSystemName = "Edgerunners2076.EdgerunnersFeedbackSystem",
  castSystemName = "Edgerunners2076.EdgerunnersCastSystem",
  encounterSystemName = "Edgerunners2076.EdgerunnersEncounterSystem",
  pendingActions = {},
  refreshTimer = 0.0,
  rpc = {
    version = "2.0.0",
    pollTimer = 0.0,
    pollInterval = 0.15,
    cmdFile = "gitl_cmd.json",
    resultFile = "gitl_result.json",
    readyFile = "gitl_ready.json",
    shotReqFile = "gitl_screenshot_req.json",
    shotAckFile = "gitl_screenshot_ack.json",
    requestsHandler = nil,
    saveController = nil,
    savesList = {},
    savesGen = 0,
    saveMetaByName = {},
    saveMetaByIndex = {},
    activeTask = nil,
    inEngagement = false,
    inInitUser = false,
    inInitialLoading = false,
    loadingSkipReady = false,
    onMainMenu = false,
    simAdvancingTicks = 0,
    simStalledTicks = 0,
    lastSimStamp = -1.0,
    readyWriteTimer = 0.0
  },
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

local function setFact(name, val)
  local qs = Game.GetQuestsSystem()
  if qs then
    qs:SetFactStr(name, tonumber(val) or 0)
    return true
  end
  return false
end

-- Recursive JSON sanitizer so CET's rxi/json.lua never throws on NaN, +/-inf, userdata, Vector4, CName, EntityID, or mixed tables.
local function sanitizeForJson(val, depth)
  depth = depth or 0
  if depth > 8 then
    return tostring(val)
  end
  local t = type(val)
  if t == "nil" or t == "boolean" or t == "string" then
    return val
  elseif t == "number" then
    if val ~= val or val == math.huge or val == -math.huge then
      return 0
    end
    return val
  elseif t == "table" then
    local isArray = true
    local maxIdx = 0
    local count = 0
    for k, _ in pairs(val) do
      count = count + 1
      if type(k) ~= "number" or k < 1 or math.floor(k) ~= k then
        isArray = false
        break
      end
      if k > maxIdx then maxIdx = k end
    end
    if isArray and maxIdx == count then
      local arr = {}
      for i = 1, count do
        arr[i] = sanitizeForJson(val[i], depth + 1)
      end
      return arr
    else
      local obj = {}
      for k, v in pairs(val) do
        obj[tostring(k)] = sanitizeForJson(v, depth + 1)
      end
      return obj
    end
  else
    local okVec, vx, vy, vz = pcall(function() return val.x, val.y, val.z end)
    if okVec and type(vx) == "number" and type(vy) == "number" and type(vz) == "number" then
      return {
        x = sanitizeForJson(vx, depth + 1),
        y = sanitizeForJson(vy, depth + 1),
        z = sanitizeForJson(vz, depth + 1)
      }
    end
    return tostring(val)
  end
end

-- Strictly atomic temp-write + remove + rename (bounded retry, zero non-atomic direct-overwrite fallback).
local function writeJsonAtomic(relPath, payload)
  local safePayload = sanitizeForJson(payload, 0)
  local okEnc, encoded = pcall(json.encode, safePayload)
  if not okEnc then
    encoded = string.format('{"ok":false,"error":"json.encode failed: %s"}', tostring(encoded):gsub('"', "'"))
  end
  local tmpPath = relPath .. ".tmp"
  local f, err = io.open(tmpPath, "w")
  if not f then
    print("[Edgerunners2076 GITL] writeJsonAtomic open failed (" .. relPath .. "): " .. tostring(err))
    return false
  end
  f:write(encoded)
  f:close()
  for _ = 1, 3 do
    os.remove(relPath)
    local okRen = os.rename(tmpPath, relPath)
    if okRen then
      return true
    end
  end
  os.remove(tmpPath)
  print("[Edgerunners2076 GITL] writeJsonAtomic rename failed after retries: " .. relPath)
  return false
end

local function readAndConsumeJsonFile(relPath)
  local f = io.open(relPath, "r")
  if not f then
    return nil
  end
  local raw = f:read("*a")
  f:close()
  os.remove(relPath)
  if not raw or raw == "" then
    return nil
  end
  local okDec, obj = pcall(json.decode, raw)
  if not okDec or type(obj) ~= "table" then
    return { id = "invalid", cmd = "invalid", _parseError = tostring(obj) }
  end
  return obj
end

local writeReadyStatus

local function isInMenuNow()
  local ok, res = pcall(function()
    local bbs = Game.GetBlackboardSystem()
    if not bbs then return false end
    local uiDef = GetAllBlackboardDefs().UI_System
    if not uiDef then return false end
    local bb = bbs:Get(uiDef)
    if not bb then return false end
    return bb:GetBool(uiDef.IsInMenu)
  end)
  return ok and (res == true)
end

local function getLiveRequestsHandler()
  local okG, hG = pcall(function() return Game.GetSystemRequestsHandler() end)
  if okG and hG ~= nil then
    EdgerunnersDev.rpc.requestsHandler = hG
    return hG
  end
  return EdgerunnersDev.rpc.requestsHandler
end

local function isPreGameNow()
  local h = getLiveRequestsHandler()
  if h then
    local ok, res = pcall(function() return h:IsPreGame() end)
    if ok then return res == true end
  end
  return Game.GetPlayer() == nil
end

local function getPlayerEntityIdStr()
  local p = Game.GetPlayer()
  if not p then return "" end
  local ok, idStr = pcall(function() return tostring(p:GetEntityID()) end)
  return ok and idStr or ""
end

local function getAllFiveSystems()
  local st = getSystem(EdgerunnersDev.stateSystemName)
  local m = getSystem(EdgerunnersDev.mortalitySystemName)
  local fb = getSystem(EdgerunnersDev.feedbackSystemName)
  local c = getSystem(EdgerunnersDev.castSystemName)
  local e = getSystem(EdgerunnersDev.encounterSystemName)
  if st and m and fb and c and e then
    return st, m, fb, c, e
  end
  return nil, nil, nil, nil, nil
end

local function isGameplayFullyReady()
  local rpc = EdgerunnersDev.rpc
  if rpc.inInitialLoading or rpc.inEngagement or rpc.inInitUser then
    return false
  end
  if rpc.simAdvancingTicks < 3 then
    return false
  end
  if isPreGameNow() or isInMenuNow() then
    return false
  end
  local player = Game.GetPlayer()
  if not player then
    return false
  end
  local st, m, fb, c, e = getAllFiveSystems()
  if not st then
    return false
  end
  local okSnap, snapActive = pcall(function() return c:IsGroundSnapActive() end)
  if not okSnap or snapActive then
    return false
  end
  local pos = player:GetWorldPosition()
  if not pos then return false end
  if math.abs(pos.x) < 0.01 and math.abs(pos.y) < 0.01 and math.abs(pos.z) < 0.01 then
    return false
  end
  return true
end

local function getGameplayNotReadyReason()
  local rpc = EdgerunnersDev.rpc
  local preGame = isPreGameNow()
  local inMenu = isInMenuNow()
  local player = Game.GetPlayer()
  local hasPlayer = (player ~= nil)
  local st, _, _, c, _ = getAllFiveSystems()
  local hasSys = (st ~= nil)
  local groundSnap = false
  if hasSys then
    local okSnap, snapActive = pcall(function() return c:IsGroundSnapActive() end)
    groundSnap = (not okSnap) or (snapActive == true)
  end
  return string.format(
    "waiting_gameplay_ready(inInitLoad=%s skipReady=%s inEng=%s inInitUser=%s onMainMenu=%s simTicks=%d preGame=%s inMenu=%s hasPlayer=%s hasSys=%s groundSnap=%s)",
    tostring(rpc.inInitialLoading == true),
    tostring(rpc.loadingSkipReady == true),
    tostring(rpc.inEngagement == true),
    tostring(rpc.inInitUser == true),
    tostring(rpc.onMainMenu == true),
    tonumber(rpc.simAdvancingTicks) or 0,
    tostring(preGame),
    tostring(inMenu),
    tostring(hasPlayer),
    tostring(hasSys),
    tostring(groundSnap)
  )
end

-- Strict exact-name (or "latest_quicksave") resolution against SingleplayerMenu/LoadGameMenu savesList.
local function resolveSaveTarget(saveName)
  local rpc = EdgerunnersDev.rpc
  if type(saveName) ~= "string" or saveName == "" then
    return nil, false, nil
  end
  local wantLatestQuick = (saveName == "latest_quicksave")
  for idx, name in ipairs(rpc.savesList) do
    local matched = false
    if wantLatestQuick then
      matched = (type(name) == "string" and string.match(name, "^QuickSave%-") ~= nil)
    else
      matched = (name == saveName)
    end
    if matched then
      local zeroIdx = idx - 1
      local meta = rpc.saveMetaByName[name] or rpc.saveMetaByIndex[zeroIdx]
      local isModded = true
      if meta ~= nil then
        isModded = (meta.isModded == true)
      end
      return zeroIdx, isModded, name
    end
  end
  return nil, false, nil
end

local function dispatchLoadSaveIndex(saveIndex, isModded)
  local rpc = EdgerunnersDev.rpc
  local ctrl = rpc.saveController
  local handler = rpc.requestsHandler
  if ctrl then
    if isModded then
      local okM = pcall(function() ctrl:LoadModdedSave(saveIndex) end)
      if okM then return true, "LoadModdedSave" end
    end
    local okIn = pcall(function() ctrl:LoadSaveInGame(saveIndex) end)
    if okIn then return true, "LoadSaveInGame" end
  end
  if handler then
    if saveIndex == 0 and not isModded then
      local okLast = pcall(function() handler:LoadLastCheckpoint(false) end)
      if okLast then return true, "handler:LoadLastCheckpoint" end
    end
    local okH = pcall(function() handler:LoadSavedGame(saveIndex) end)
    if okH then return true, "handler:LoadSavedGame" end
  end
  return false, "no_save_controller_or_handler"
end

local function addCheck(ctx, name, ok, detail)
  table.insert(ctx.checks, {
    name = tostring(name),
    ok = (ok == true),
    detail = tostring(detail or "")
  })
  if not ok then
    ctx.allOk = false
  end
end

local function buildLoadSaveSteps(targetSelector, readyTimeout)
  local timeoutSec = tonumber(readyTimeout) or 90.0
  return {
    {
      name = "request_and_dispatch_load",
      timeout = 45.0,
      abortOnTimeout = true,
      run = function(ctx, elapsed)
        local rpc = EdgerunnersDev.rpc
        if not ctx.data._lsInit then
          ctx.data._lsInit = true
          ctx.data._lsPreLoadPlayerId = getPlayerEntityIdStr()
          ctx.data._lsGoingToMenu = false
          ctx.data._lsRequestedSaves = false
          rpc.savesList = {}
          rpc.saveMetaByName = {}
          rpc.saveMetaByIndex = {}
          ctx.data._lsRequestedGen = rpc.savesGen
        end
        -- Always exit to Main Menu whenever not in pre-game (do NOT gate on saveController, which can be stale).
        if not isPreGameNow() then
          if not ctx.data._lsGoingToMenu then
            ctx.data._lsGoingToMenu = true
            ctx.data._lsRequestedSaves = false
            rpc.saveController = nil
            rpc.savesList = {}
            rpc.saveMetaByName = {}
            rpc.saveMetaByIndex = {}
            ctx.data._lsRequestedGen = rpc.savesGen
            local hMenu = getLiveRequestsHandler()
            if hMenu then
              pcall(function() hMenu:GotoMainMenu() end)
            end
          end
          return "wait", "waiting_main_menu_transition"
        end

        -- Wait until main menu saveController has initialized in pre-game
        if not rpc.saveController then
          return "wait", "waiting_save_controller"
        end

        -- Once saveController is available in pre-game, request saves if not yet requested in this menu session.
        if not ctx.data._lsRequestedSaves then
          ctx.data._lsRequestedSaves = true
          rpc.savesList = {}
          rpc.saveMetaByName = {}
          rpc.saveMetaByIndex = {}
          ctx.data._lsRequestedGen = rpc.savesGen
          local hSaves = getLiveRequestsHandler()
          if hSaves then
            pcall(function() hSaves:RequestSavesForLoad() end)
          end
          return "wait", "requested_fresh_save_list"
        end

        -- Only resolve after OnSavesForLoadReady has bumped savesGen > requestedGen.
        if rpc.savesGen <= ctx.data._lsRequestedGen then
          return "wait", "waiting_fresh_save_list_gen"
        end

        if targetSelector == "latest_quicksave" then
          -- Collect all QuickSave-* indices and request metadata so we pick the truly newest QuickSave by timestamp (or highest QuickSave-N if metadata unavailable).
          local qsEntries = {}
          for i, name in ipairs(rpc.savesList) do
            if type(name) == "string" and string.match(name, "^QuickSave%-") ~= nil then
              table.insert(qsEntries, { zeroIdx = i - 1, name = name, num = tonumber(string.match(name, "^QuickSave%-(%d+)$")) or -1 })
            end
          end
          if #qsEntries == 0 then
            return "wait", "waiting_for_quicksave_in_fresh_list"
          end
          if not ctx.data._lsMetaRequested then
            ctx.data._lsMetaRequested = true
            ctx.data._lsMetaReqAt = elapsed
            local hMeta = getLiveRequestsHandler()
            for _, qse in ipairs(qsEntries) do
              if hMeta then
                pcall(function() hMeta:RequestSavedGameScreenshot(qse.zeroIdx) end)
              end
            end
            return "wait", "requesting_quicksave_metadata"
          end
          local allHaveMeta = true
          for _, qse in ipairs(qsEntries) do
            if not rpc.saveMetaByIndex[qse.zeroIdx] then
              allHaveMeta = false
              break
            end
          end
          if (not allHaveMeta) and (elapsed - (ctx.data._lsMetaReqAt or 0) < 2.0) then
            return "wait", "waiting_quicksave_metadata"
          end
          local best = qsEntries[1]
          local bestTs = -1
          local bestNum = -1
          local qsSummary = {}
          for _, qse in ipairs(qsEntries) do
            local meta = rpc.saveMetaByIndex[qse.zeroIdx]
            local ts = (meta and tonumber(meta.timestamp)) or -1
            table.insert(qsSummary, string.format("%s@%d(ts=%s)", qse.name, qse.zeroIdx, tostring(ts)))
            if ts > bestTs or (ts == bestTs and bestTs < 0 and (qse.zeroIdx == 0 or qse.num > bestNum)) then
              best = qse
              bestTs = ts
              bestNum = qse.num
            end
          end
          ctx.metrics.quickSaves = table.concat(qsSummary, ",")
          if best.zeroIdx > 3 then
            local msg = string.format("no_fresh_quicksave_found best=%s@%d all=[%s]", tostring(best.name), tonumber(best.zeroIdx) or -1, ctx.metrics.quickSaves)
            addCheck(ctx, "load_dispatched", false, msg)
            return "abort", msg
          end
          local metaBest = rpc.saveMetaByIndex[best.zeroIdx]
          local isModdedBest = (metaBest == nil) or (metaBest.isModded == true)
          local okDisp, method = dispatchLoadSaveIndex(best.zeroIdx, isModdedBest)
          if okDisp then
            rpc.onMainMenu = false
            rpc.simAdvancingTicks = 0
            rpc.lastSimStamp = -1.0
            writeReadyStatus()
            ctx.data._lsSawTransition = false
            ctx.data._lsSettleAccum = 0.0
            ctx.data._lsReadyTicks = 0
            ctx.metrics.saveIndex = best.zeroIdx
            ctx.metrics.saveName = best.name
            ctx.metrics.isModded = isModdedBest
            ctx.metrics.dispatchMethod = method
            addCheck(ctx, "load_dispatched", true, string.format("%s idx=%d name=%s ts=%s all=[%s]", method, best.zeroIdx, best.name, tostring(bestTs), ctx.metrics.quickSaves))
            return "done"
          end
          return "wait", "dispatch_latest_quicksave_retry"
        end

        local idx, isModded, resolvedName = resolveSaveTarget(targetSelector)
        if idx ~= nil then
          local okDisp, method = dispatchLoadSaveIndex(idx, isModded)
          if okDisp then
            rpc.onMainMenu = false
            rpc.simAdvancingTicks = 0
            rpc.lastSimStamp = -1.0
            writeReadyStatus()
            ctx.data._lsSawTransition = false
            ctx.data._lsSettleAccum = 0.0
            ctx.data._lsReadyTicks = 0
            ctx.metrics.saveIndex = idx
            ctx.metrics.saveName = resolvedName
            ctx.metrics.isModded = isModded
            ctx.metrics.dispatchMethod = method
            addCheck(ctx, "load_dispatched", true, string.format("%s idx=%d name=%s modded=%s", method, idx, tostring(resolvedName), tostring(isModded)))
            return "done"
          end
        end
        return "wait", "waiting_for_save_name_in_fresh_list"
      end
    },
    {
      name = "require_session_transition",
      timeout = 20.0,
      abortOnTimeout = true,
      run = function(ctx, elapsed)
        local curId = getPlayerEntityIdStr()
        if isPreGameNow() or isInMenuNow() or Game.GetPlayer() == nil or (ctx.data._lsPreLoadPlayerId ~= "" and curId ~= ctx.data._lsPreLoadPlayerId) then
          ctx.data._lsSawTransition = true
          addCheck(ctx, "session_transition_observed", true, string.format("preGame=%s inMenu=%s", tostring(isPreGameNow()), tostring(isInMenuNow())))
          return "done"
        end
        return "wait", "waiting_session_transition"
      end
    },
    {
      name = "post_load_readiness_barrier",
      timeout = timeoutSec,
      abortOnTimeout = true,
      run = function(ctx, elapsed, dt)
        if isGameplayFullyReady() then
          ctx.data._lsSettleAccum = (ctx.data._lsSettleAccum or 0.0) + dt
          ctx.data._lsReadyTicks = (ctx.data._lsReadyTicks or 0) + 1
          if ctx.data._lsSettleAccum >= 1.5 and ctx.data._lsReadyTicks >= 30 then
            local p = Game.GetPlayer()
            local pos = p and p:GetWorldPosition() or nil
            ctx.metrics.pos = pos and { x = pos.x, y = pos.y, z = pos.z } or nil
            addCheck(ctx, "gameplay_ready_barrier", true, string.format("settled_%.2fs_%dticks", ctx.data._lsSettleAccum, ctx.data._lsReadyTicks))
            ctx.data._lsInit = nil
            return "done"
          end
          return "wait", "settling_coords"
        else
          ctx.data._lsSettleAccum = 0.0
          ctx.data._lsReadyTicks = 0
          return "wait", getGameplayNotReadyReason()
        end
      end
    }
  }
end

local scenarioHelpers = {
  addCheck = addCheck,
  getFact = getFact,
  setFact = setFact,
  getSystem = getSystem,
  getStateSystem = function() return getSystem(EdgerunnersDev.stateSystemName) end,
  getMortalitySystem = function() return getSystem(EdgerunnersDev.mortalitySystemName) end,
  getFeedbackSystem = function() return getSystem(EdgerunnersDev.feedbackSystemName) end,
  getCastSystem = function() return getSystem(EdgerunnersDev.castSystemName) end,
  getEncounterSystem = function() return getSystem(EdgerunnersDev.encounterSystemName) end,
  getLastComputerCtrl = function()
    local c = EdgerunnersDev.rpc.lastComputerCtrl
    if c == nil then return nil end
    local okDef, def = pcall(function() return IsDefined(c) end)
    if not okDef or not def then
      EdgerunnersDev.rpc.lastComputerCtrl = nil
      return nil
    end
    return c
  end,
  triggerQuickSave = function()
    if isPreGameNow() then
      return false, "pregame"
    end
    local player = Game.GetPlayer()
    if not player then
      return false, "no_player"
    end
    local okC, inCombat = pcall(function() return player:IsInCombat() end)
    if not okC or inCombat then
      return false, "in_combat"
    end
    local st = getSystem(EdgerunnersDev.stateSystemName)
    if st then
      local okLock, locked = pcall(function() return st:IsSavingLocked() end)
      if not okLock or locked then
        return false, "saving_locked"
      end
    end
    local okNativeLock, nativeLocked = pcall(function() return Game.IsSavingLocked() == true end)
    if okNativeLock and nativeLocked then
      return false, "engine_save_locked"
    end
    local okSlm, slmLocked = pcall(function()
      local slm = getSystem("SaveLocksManager")
      return slm ~= nil and slm:IsSavingLocked() == true
    end)
    if okSlm and slmLocked then
      return false, "engine_save_locked"
    end
    local okAir, isAirborne = pcall(function()
      local bb = Game.GetBlackboardSystem()
      local defs = GetAllBlackboardDefs()
      if not bb or not defs or not defs.PlayerStateMachine then return false end
      local psmBB = bb:GetLocalInstanced(player:GetEntityID(), defs.PlayerStateMachine)
      if not psmBB then return false end
      local loco = psmBB:GetInt(defs.PlayerStateMachine.Locomotion)
      return (loco == 1 or loco == 2)
    end)
    if okAir and isAirborne then
      return false, "player_airborne"
    end
    local h = getLiveRequestsHandler()
    if not h then
      return false, "no_requests_handler"
    end
    local okQ, errQ = pcall(function() h:QuickSave() end)
    if not okQ then
      return false, tostring(errQ)
    end
    return true, "quicksave_dispatched"
  end,
  appendLoadSaveSteps = function(steps, targetSelector, readyTimeout)
    local lsSteps = buildLoadSaveSteps(targetSelector, readyTimeout)
    for _, s in ipairs(lsSteps) do
      table.insert(steps, s)
    end
  end,
  requestScreenshot = function(taskId, scenarioName, phase)
    os.remove(EdgerunnersDev.rpc.shotAckFile)
    writeJsonAtomic(EdgerunnersDev.rpc.shotReqFile, {
      id = taskId,
      scenario = scenarioName,
      phase = phase
    })
  end,
  consumeScreenshotAck = function(taskId, phase)
    local ack = readAndConsumeJsonFile(EdgerunnersDev.rpc.shotAckFile)
    if ack == nil or ack.id ~= taskId then
      return false
    end
    if phase ~= nil and ack.phase ~= nil and ack.phase ~= phase then
      return false
    end
    return true
  end
}

local function startAsyncTask(id, name, steps)
  EdgerunnersDev.rpc.activeTask = {
    id = id,
    scenario = name,
    steps = steps,
    stepIdx = 1,
    stepElapsed = 0.0,
    stepTicks = 0,
    startedAt = os.clock(),
    ctx = {
      taskId = id,
      allOk = true,
      checks = {},
      metrics = {},
      data = {}
    }
  }
end

local function finishActiveTask(task, forceOk, errorMsg)
  local encSys = getSystem(EdgerunnersDev.encounterSystemName)
  local snap = ""
  if encSys then
    local okS, sVal = pcall(function() return encSys:BuildLiveDebugSnapshot() end)
    if okS and type(sVal) == "string" then
      snap = sVal
    end
  end
  local finalOk = task.ctx.allOk
  if forceOk ~= nil then
    finalOk = forceOk
  end
  local result = {
    id = task.id,
    ok = finalOk,
    scenario = task.scenario,
    durationSec = os.clock() - task.startedAt,
    checks = task.ctx.checks,
    metrics = task.ctx.metrics,
    snapshot = snap
  }
  if errorMsg then
    result.error = tostring(errorMsg)
  end
  writeJsonAtomic(EdgerunnersDev.rpc.resultFile, result)
  EdgerunnersDev.rpc.activeTask = nil
end

local function tickActiveTask(dt)
  local task = EdgerunnersDev.rpc.activeTask
  if not task then
    return
  end
  local step = task.steps[task.stepIdx]
  if not step then
    finishActiveTask(task)
    return
  end
  task.stepElapsed = task.stepElapsed + dt
  task.stepTicks = task.stepTicks + 1
  local okCall, status, detail = pcall(step.run, task.ctx, task.stepElapsed, dt, task.stepTicks)
  if not okCall then
    addCheck(task.ctx, step.name or ("step_" .. tostring(task.stepIdx)), false, "Lua error: " .. tostring(status))
    finishActiveTask(task, false, tostring(status))
    return
  end
  if status == "wait" then
    local timeout = step.timeout or 15.0
    if task.stepElapsed >= timeout then
      addCheck(task.ctx, step.name or ("step_" .. tostring(task.stepIdx)), false,
        "Timeout after " .. string.format("%.1fs", timeout) .. (detail and (" (" .. tostring(detail) .. ")") or ""))
      if step.abortOnTimeout then
        finishActiveTask(task, false, "timeout")
        return
      end
      task.stepIdx = task.stepIdx + 1
      task.stepElapsed = 0.0
      task.stepTicks = 0
    end
  elseif status == "abort" then
    addCheck(task.ctx, step.name or ("step_" .. tostring(task.stepIdx)), false, tostring(detail or "aborted"))
    finishActiveTask(task, false, tostring(detail or "aborted"))
  else
    task.stepIdx = task.stepIdx + 1
    task.stepElapsed = 0.0
    task.stepTicks = 0
    if task.stepIdx > #task.steps then
      finishActiveTask(task)
    end
  end
end

local function handleRpcCommand(cmd)
  local id = cmd.id or "no_id"
  local action = cmd.cmd or ""
  if cmd._parseError then
    writeJsonAtomic(EdgerunnersDev.rpc.resultFile, { id = id, ok = false, error = "JSON parse error: " .. cmd._parseError })
    return
  end

  if action == "ping" or action == "status" then
    local player = Game.GetPlayer()
    local pos = player and player:GetWorldPosition() or nil
    local st = getAllFiveSystems()
    writeJsonAtomic(EdgerunnersDev.rpc.resultFile, {
      id = id,
      ok = true,
      cmd = action,
      rpcVersion = EdgerunnersDev.rpc.version,
      scenariosLoaded = (Scenarios ~= nil),
      scenarioLoadError = lastScenarioLoadError,
      scenarioMeta = (Scenarios and type(Scenarios.metadata) == "function") and Scenarios.metadata() or {},
      isPreGame = isPreGameNow(),
      inMenu = isInMenuNow(),
      playerReady = (player ~= nil),
      systemsReady = (st ~= nil),
      gameplayReady = isGameplayFullyReady(),
      pos = pos and { x = pos.x, y = pos.y, z = pos.z } or nil,
      knownSavesCount = #EdgerunnersDev.rpc.savesList,
      hasRequestsHandler = (EdgerunnersDev.rpc.requestsHandler ~= nil),
      hasSaveController = (EdgerunnersDev.rpc.saveController ~= nil),
      activeScenario = EdgerunnersDev.rpc.activeTask and EdgerunnersDev.rpc.activeTask.scenario or nil
    })
    return
  end

  if action == "cancel" then
    local prev = EdgerunnersDev.rpc.activeTask and EdgerunnersDev.rpc.activeTask.scenario or nil
    EdgerunnersDev.rpc.activeTask = nil
    os.remove(EdgerunnersDev.rpc.shotReqFile)
    os.remove(EdgerunnersDev.rpc.shotAckFile)
    writeJsonAtomic(EdgerunnersDev.rpc.resultFile, {
      id = id,
      ok = true,
      cmd = "cancel",
      cancelled = prev
    })
    return
  end

  if action == "list_saves" then
    local h = getLiveRequestsHandler()
    if h then
      pcall(function() h:RequestSavesForLoad() end)
    end
    writeJsonAtomic(EdgerunnersDev.rpc.resultFile, {
      id = id,
      ok = true,
      cmd = "list_saves",
      saves = EdgerunnersDev.rpc.savesList,
      metadata = EdgerunnersDev.rpc.saveMetaByName
    })
    return
  end

  if action == "set_facts" then
    local facts = cmd.facts or {}
    local count = 0
    for k, v in pairs(facts) do
      if setFact(k, v) then count = count + 1 end
    end
    if cmd.syncWatches ~= false then
      local e = getSystem(EdgerunnersDev.encounterSystemName)
      if e then pcall(function() e:SyncWatchesFromFacts() end) end
    end
    writeJsonAtomic(EdgerunnersDev.rpc.resultFile, { id = id, ok = true, cmd = "set_facts", updated = count })
    return
  end

  if action == "dump_live" then
    local e = getSystem(EdgerunnersDev.encounterSystemName)
    if not e then
      writeJsonAtomic(EdgerunnersDev.rpc.resultFile, { id = id, ok = false, cmd = "dump_live", error = "EncounterSystem unavailable" })
      return
    end
    local snap = e:BuildLiveDebugSnapshot()
    local f = io.open("live_debug.txt", "w")
    if f then f:write(snap); f:close() end
    writeJsonAtomic(EdgerunnersDev.rpc.resultFile, { id = id, ok = true, cmd = "dump_live", snapshot = snap })
    return
  end

  if action == "exit_game" then
    local h = getLiveRequestsHandler()
    if not h then
      writeJsonAtomic(EdgerunnersDev.rpc.resultFile, { id = id, ok = false, cmd = "exit_game", error = "requestsHandler unavailable" })
      return
    end
    local okExit, errExit = pcall(function() h:ExitGame() end)
    writeJsonAtomic(EdgerunnersDev.rpc.resultFile, {
      id = id,
      ok = (okExit == true),
      cmd = "exit_game",
      error = (not okExit) and tostring(errExit) or nil
    })
    return
  end

  if EdgerunnersDev.rpc.activeTask then
    writeJsonAtomic(EdgerunnersDev.rpc.resultFile, {
      id = id,
      ok = false,
      error = "Busy running active task: " .. tostring(EdgerunnersDev.rpc.activeTask.scenario)
    })
    return
  end

  if action == "teleport" then
    local x = tonumber(cmd.x) or 0.0
    local y = tonumber(cmd.y) or 0.0
    local z = tonumber(cmd.z) or 0.0
    local yaw = tonumber(cmd.yaw) or 0.0
    local indoor = (cmd.indoor == true)
    startAsyncTask(id, "teleport", {
      {
        name = "dispatch_teleport",
        run = function(ctx)
          local c = getSystem(EdgerunnersDev.castSystemName)
          if not c then return "abort", "CastSystem unavailable" end
          if indoor then
            c:TeleportToIndoorSafe(x, y, z, yaw)
          else
            c:TeleportToGroundSafe(x, y, z, yaw)
          end
          return "done"
        end
      },
      {
        name = "wait_ground_snap",
        timeout = 12.0,
        run = function(ctx, elapsed, dt, ticks)
          if elapsed < 0.5 or ticks < 10 then return "wait" end
          local c = getSystem(EdgerunnersDev.castSystemName)
          if c and c:IsGroundSnapActive() then return "wait", "ground_snap_active" end
          return "done"
        end
      },
      {
        name = "record_position",
        run = function(ctx)
          local p = Game.GetPlayer()
          if p then
            local pos = p:GetWorldPosition()
            ctx.metrics.pos = { x = pos.x, y = pos.y, z = pos.z }
          end
          addCheck(ctx, "teleport_settled", true, "settled")
          return "done"
        end
      }
    })
    return
  end

  if action == "load_save" then
    local targetName = tostring(cmd.saveName or "")
    if targetName == "" then
      writeJsonAtomic(EdgerunnersDev.rpc.resultFile, { id = id, ok = false, error = "load_save requires saveName" })
      return
    end
    local readyTimeout = tonumber(cmd.timeoutSec) or 90.0
    startAsyncTask(id, "load_save", buildLoadSaveSteps(targetName, readyTimeout))
    return
  end

  if action == "reload_scenarios" then
    local okRel, relErr = reloadScenarios()
    writeJsonAtomic(EdgerunnersDev.rpc.resultFile, {
      id = id,
      ok = (okRel == true),
      cmd = "reload_scenarios",
      scenariosLoaded = (Scenarios ~= nil),
      error = (not okRel) and tostring(relErr) or nil
    })
    return
  end

  if action == "run_scenario" then
    local scName = tostring(cmd.scenario or "")
    local okRel, relErr = reloadScenarios()
    if not okRel or not Scenarios then
      writeJsonAtomic(EdgerunnersDev.rpc.resultFile, { id = id, ok = false, scenario = scName, error = "scenarios.lua reload failed: " .. tostring(relErr or lastScenarioLoadError or "unknown") })
      return
    end
    local okBuild, stepsOrErr = pcall(Scenarios.build, scName, scenarioHelpers, cmd.params)
    if not okBuild then
      writeJsonAtomic(EdgerunnersDev.rpc.resultFile, { id = id, ok = false, scenario = scName, error = "scenarios.lua build error: " .. tostring(stepsOrErr) })
      return
    end
    local steps = stepsOrErr
    if not steps then
      writeJsonAtomic(EdgerunnersDev.rpc.resultFile, { id = id, ok = false, scenario = scName, error = "Unknown scenario: " .. scName })
      return
    end
    startAsyncTask(id, scName, steps)
    return
  end

  writeJsonAtomic(EdgerunnersDev.rpc.resultFile, { id = id, ok = false, error = "Unknown RPC cmd: " .. tostring(action) })
end

writeReadyStatus = function()
  local rpc = EdgerunnersDev.rpc
  writeJsonAtomic(rpc.readyFile, {
    ready = true,
    rpcVersion = rpc.version,
    scenariosLoaded = (Scenarios ~= nil),
    inEngagement = (rpc.inEngagement == true),
    inInitUser = (rpc.inInitUser == true),
    inInitialLoading = (rpc.inInitialLoading == true),
    loadingSkipReady = (rpc.loadingSkipReady == true),
    onMainMenu = (rpc.onMainMenu == true),
    simAdvancing = (rpc.simAdvancingTicks >= 3),
    isPreGame = isPreGameNow(),
    inMenu = isInMenuNow(),
    pidTime = os.time()
  })
end

-- Observe ONLY SingleplayerMenuGameController and LoadGameMenuGameController for savesList/metadata.
-- inGameMenuGameController.OnInitialize is observed solely to capture inkISystemRequestsHandler.
local function registerSaveLoadObservers()
  local function captureHandler(self)
    local ok, h = pcall(function() return self:GetSystemRequestsHandler() end)
    if ok and h then
      EdgerunnersDev.rpc.requestsHandler = h
    end
  end

  local function captureSavesList(saves)
    local list = {}
    if saves then
      for i, s in ipairs(saves) do
        list[i] = tostring(s)
      end
    end
    EdgerunnersDev.rpc.savesList = list
    EdgerunnersDev.rpc.savesGen = EdgerunnersDev.rpc.savesGen + 1
  end

  local function captureSaveMeta(info)
    if not info then return end
    local ok, meta = pcall(function()
      return {
        saveIndex = tonumber(info.saveIndex) or -1,
        internalName = tostring(info.internalName or ""),
        timestamp = tonumber(info.timestamp) or -1,
        isModded = (info.isModded == true),
        isValid = (info.isValid == true)
      }
    end)
    if ok and meta and meta.saveIndex >= 0 then
      if meta.internalName ~= "" then
        EdgerunnersDev.rpc.saveMetaByName[meta.internalName] = meta
      end
      EdgerunnersDev.rpc.saveMetaByIndex[meta.saveIndex] = meta
    end
  end

  ObserveAfter("SingleplayerMenuGameController", "OnInitialize", function(self)
    captureHandler(self)
    local rpc = EdgerunnersDev.rpc
    rpc.saveController = self
    rpc.lastComputerCtrl = nil
    rpc.onMainMenu = true
    rpc.inEngagement = false
    rpc.inInitUser = false
    rpc.inInitialLoading = false
    rpc.loadingSkipReady = false
    rpc.simAdvancingTicks = 0
    rpc.lastSimStamp = -1.0
    writeReadyStatus()
  end)
  Observe("SingleplayerMenuGameController", "OnUninitialize", function(self)
    EdgerunnersDev.rpc.saveController = nil
    EdgerunnersDev.rpc.onMainMenu = false
    writeReadyStatus()
  end)
  ObserveAfter("SingleplayerMenuGameController", "OnSavesForLoadReady", function(self, saves)
    captureHandler(self)
    EdgerunnersDev.rpc.saveController = self
    captureSavesList(saves)
  end)
  ObserveAfter("SingleplayerMenuGameController", "OnSaveMetadataReady", function(self, info)
    captureSaveMeta(info)
  end)

  ObserveAfter("LoadGameMenuGameController", "OnInitialize", function(self)
    captureHandler(self)
    EdgerunnersDev.rpc.saveController = self
  end)
  Observe("LoadGameMenuGameController", "OnUninitialize", function(self)
    EdgerunnersDev.rpc.saveController = nil
  end)
  ObserveAfter("LoadGameMenuGameController", "OnSavesForLoadReady", function(self, saves)
    captureHandler(self)
    EdgerunnersDev.rpc.saveController = self
    captureSavesList(saves)
  end)
  ObserveAfter("LoadGameMenuGameController", "OnSaveMetadataReady", function(self, info)
    captureSaveMeta(info)
  end)

  ObserveAfter("gameuiInGameMenuGameController", "OnInitialize", function(self)
    captureHandler(self)
  end)

  -- Hands-free start & loading screen state observers (consumed by run_live_tests.ps1 for foreground-guarded VK_SPACE auto-skip)
  ObserveAfter("EngagementScreenGameController", "OnInitialize", function(self)
    EdgerunnersDev.rpc.inEngagement = true
    writeReadyStatus()
  end)
  ObserveAfter("EngagementScreenGameController", "OnUninitialize", function(self)
    EdgerunnersDev.rpc.inEngagement = false
    writeReadyStatus()
  end)

  ObserveAfter("InitializeUserScreenGameController", "OnInitialize", function(self)
    EdgerunnersDev.rpc.inInitUser = true
    writeReadyStatus()
  end)
  ObserveAfter("InitializeUserScreenGameController", "OnUninitialize", function(self)
    EdgerunnersDev.rpc.inInitUser = false
    writeReadyStatus()
  end)

  ObserveAfter("InitialLoadingScreenLogicController", "OnInitialize", function(self)
    EdgerunnersDev.rpc.onMainMenu = false
    EdgerunnersDev.rpc.inInitialLoading = true
    EdgerunnersDev.rpc.loadingSkipReady = false
    EdgerunnersDev.rpc.simAdvancingTicks = 0
    EdgerunnersDev.rpc.simStalledTicks = 0
    EdgerunnersDev.rpc.lastSimStamp = -1.0
    writeReadyStatus()
  end)
  ObserveAfter("InitialLoadingScreenLogicController", "OnAnimReadyForLoadingSkipEvent", function(self)
    EdgerunnersDev.rpc.loadingSkipReady = true
    writeReadyStatus()
    pcall(function() self:OnAnimReadyForLoadingSkip() end)
  end)
  ObserveAfter("LoadingScreenLogicController", "OnInitialize", function(self)
    EdgerunnersDev.rpc.onMainMenu = false
    EdgerunnersDev.rpc.inInitialLoading = true
    EdgerunnersDev.rpc.loadingSkipReady = false
    EdgerunnersDev.rpc.simAdvancingTicks = 0
    EdgerunnersDev.rpc.simStalledTicks = 0
    EdgerunnersDev.rpc.lastSimStamp = -1.0
    writeReadyStatus()
  end)
  ObserveAfter("LoadingScreenLogicController", "OnAnimReadyForLoadingSkipEvent", function(self)
    EdgerunnersDev.rpc.loadingSkipReady = true
    writeReadyStatus()
    pcall(function() self:OnAnimReadyForLoadingSkip() end)
  end)

  ObserveAfter("PatchNotesGameController", "OnInitialize", function(self)
    pcall(function() self:Close() end)
  end)

  -- Read-only 2076 CONFIG apartment computer UI observer (cleared on OnUninitialize)
  ObserveAfter("ComputerInkGameController", "OnMainLayoutSpawned", function(self)
    EdgerunnersDev.rpc.lastComputerCtrl = self
  end)
  ObserveAfter("ComputerInkGameController", "TurnOn", function(self)
    EdgerunnersDev.rpc.lastComputerCtrl = self
  end)
  ObserveAfter("ComputerInkGameController", "BuildEdgerunnersConfigPanel", function(self)
    EdgerunnersDev.rpc.lastComputerCtrl = self
  end)
  ObserveAfter("ComputerInkGameController", "RefreshEdgerunnersConfigUI", function(self)
    EdgerunnersDev.rpc.lastComputerCtrl = self
  end)
  Observe("ComputerInkGameController", "OnUninitialize", function(self)
    if EdgerunnersDev.rpc.lastComputerCtrl == self then
      EdgerunnersDev.rpc.lastComputerCtrl = nil
    end
  end)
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
  reloadScenarios()
  registerSaveLoadObservers()
  writeReadyStatus()
  print("[Edgerunners2076 Dev] Loaded (main-thread onUpdate queue + GITL File-RPC v2 + live scenarios.lua reload enabled).")
end)

registerForEvent("onOverlayOpen", function()
  EdgerunnersDev.overlayOpen = true
  EdgerunnersDev.refreshTimer = 1.0
end)

registerForEvent("onOverlayClose", function()
  EdgerunnersDev.overlayOpen = false
end)

-- Executes all queued button actions, ticks active GITL task, and polls File-RPC on the main game tick.
registerForEvent("onUpdate", function(dt)
  local clampedDt = math.min(math.max(dt or 0.0, 0.0), 0.25)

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
    EdgerunnersDev.refreshTimer = EdgerunnersDev.refreshTimer + clampedDt
    if EdgerunnersDev.refreshTimer >= 0.15 then
      EdgerunnersDev.refreshTimer = 0.0
      refreshUiState()
    end
  end

  -- Track live game simulation time progression so loading screens clear unconditionally and gameplay never runs under a paused load screen
  local rpc = EdgerunnersDev.rpc
  if isPreGameNow() then
    rpc.simAdvancingTicks = 0
    rpc.lastSimStamp = -1.0
  else
    if rpc.onMainMenu then
      rpc.onMainMenu = false
      writeReadyStatus()
    end
    if not isInMenuNow() and Game.GetPlayer() ~= nil then
      local okTime, simSec = pcall(function()
        return EngineTime.ToFloat(Game.GetSimTime())
      end)
      if okTime and type(simSec) == "number" then
        if rpc.lastSimStamp >= 0.0 and simSec > (rpc.lastSimStamp + 0.001) then
          rpc.simAdvancingTicks = rpc.simAdvancingTicks + 1
          rpc.simStalledTicks = 0
        elseif rpc.lastSimStamp >= 0.0 then
          rpc.simStalledTicks = (rpc.simStalledTicks or 0) + 1
          if rpc.simStalledTicks >= 10 and rpc.simAdvancingTicks >= 3 then
            rpc.simAdvancingTicks = 0
            writeReadyStatus()
          end
        end
        rpc.lastSimStamp = simSec
      end
      if rpc.simAdvancingTicks >= 3 then
        if rpc.inInitialLoading or rpc.loadingSkipReady or rpc.inEngagement or rpc.inInitUser then
          rpc.inInitialLoading = false
          rpc.loadingSkipReady = false
          rpc.inEngagement = false
          rpc.inInitUser = false
          writeReadyStatus()
        end
      end
    end
  end

  if rpc.activeTask then
    tickActiveTask(clampedDt)
  end

  local heartbeatInterval = (rpc.inEngagement or rpc.inInitUser or rpc.inInitialLoading or rpc.loadingSkipReady or rpc.activeTask ~= nil) and 0.5 or 2.0
  rpc.readyWriteTimer = rpc.readyWriteTimer + clampedDt
  if rpc.readyWriteTimer >= heartbeatInterval then
    rpc.readyWriteTimer = 0.0
    writeReadyStatus()
  end

  EdgerunnersDev.rpc.pollTimer = EdgerunnersDev.rpc.pollTimer + clampedDt
  if EdgerunnersDev.rpc.pollTimer >= EdgerunnersDev.rpc.pollInterval then
    EdgerunnersDev.rpc.pollTimer = 0.0
    local cmd = readAndConsumeJsonFile(EdgerunnersDev.rpc.cmdFile)
    if cmd then
      local okRpc, errRpc = pcall(handleRpcCommand, cmd)
      if not okRpc then
        writeJsonAtomic(EdgerunnersDev.rpc.resultFile, {
          id = cmd.id or "error",
          ok = false,
          error = "Unhandled RPC error: " .. tostring(errRpc)
        })
      end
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
      "Pos: %.1f, %.1f, %.1f | Ext: %ds (Out:%d Ghost:%d Fail:%d) | Bleed M:%ds",
      s.posX, s.posY, s.posZ, s.extSec, s.extOutcome, s.ghostPing, s.questFailed, s.mitchBleed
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

    if ImGui.Button("Reload scenarios.lua") then
      queueAction(function()
        if EdgerunnersDev.rpc.activeTask == nil then
          reloadScenarios()
        end
      end)
    end
    if lastScenarioLoadError then
      ImGui.Text("Scenario load error: " .. tostring(lastScenarioLoadError))
    end

    if s.faceDumpStatus ~= "" then
      ImGui.Text("Face Dump: " .. s.faceDumpStatus)
    end
  end
  ImGui.End()
end)

return EdgerunnersDev
