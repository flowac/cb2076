-- Automated GITL scenario definitions for Edgerunners 2076 (CET 1.39.0).
-- Loaded by tools/cet_dev_harness/init.lua via require("scenarios").
-- Zero module-scoped enum lookups (no EdgerunnersCastRole.*) and zero static-on-instance calls.

local Scenarios = {}

Scenarios.catalog = {
  weapon_lockout_hygiene          = { destructive = false },
  lucy_tp_clearance               = { destructive = true  },
  h10_bot_and_raid                = { destructive = true  },
  ozob_apt_sandwich               = { destructive = true  },
  rebecca_guts_and_revenge        = { destructive = true  },
  motel_reunion_and_traps         = { destructive = true  },
  config_toggles_and_resurrection = { destructive = true  },
  epilogue_optout_restore         = { destructive = true  },
  badlands_extraction_timers      = { destructive = true  },
  s3_timer_bars                   = { destructive = false },
  faraday_trauma_av               = { destructive = true  },
  corpo_plaza_organic_arrival     = { destructive = true  },
  corpo_plaza_crowd_throttle      = { destructive = true  },
  johnny_pill_vanilla_spotcheck   = { destructive = true  },
  post_ending_playability_spotcheck = { destructive = true },
  voice_pack_parity               = { destructive = false },
  char_visual_rebecca             = { destructive = true  },
  char_visual_kiwi                = { destructive = true  },
  char_visual_lucy                = { destructive = true  },
  char_visual_lucy_hoodie         = { destructive = true  },
  char_visual_david_cybskel       = { destructive = true  },
  char_anim_rebecca               = { destructive = true  },
  char_anim_kiwi                  = { destructive = true  },
  char_anim_lucy                  = { destructive = true  },
  char_anim_lucy_hoodie           = { destructive = true  },
  char_anim_david_cybskel         = { destructive = true  },
  kiwi_afterlife_to_vik_loop      = { destructive = true  },
  badlands_gauntlet_to_s3_loop    = { destructive = true  },
  corpo_plaza_full_resolution_loop = { destructive = true },
  motel_romance_traps_edgecases   = { destructive = true  },
  psycho_nonlethal_and_walk_edgecases = { destructive = true },
  apartment_raid_and_config_edgecases = { destructive = true },
  save_reload_mid_encounter_resilience = { destructive = true },
  embers_trap_and_steve_branches  = { destructive = true  }
}

function Scenarios.isDestructive(name)
  local entry = Scenarios.catalog[name]
  if not entry then return true end
  return entry.destructive == true
end

function Scenarios.metadata()
  local out = {}
  for k, v in pairs(Scenarios.catalog) do
    out[k] = { destructive = (v.destructive == true) }
  end
  return out
end

local function hasAnchoredToken(str, token)
  if type(str) ~= "string" then return false end
  local escaped = string.gsub(token, "([%(%)%.%%%+%-%*%?%[%]%^%$])", "%%%1")
  return string.find(str, escaped .. "%f[%s%z]") ~= nil
end

local function parseIntField(str, key)
  if type(str) ~= "string" then return nil end
  local m = string.match(str, key .. "=(-?%d+)")
  return m and tonumber(m) or nil
end

local function waitTeleportArrivalStep(helpers, getTargetFn, maxDist2D, timeoutSec)
  local limitDist = maxDist2D or 120.0
  local effTimeout = timeoutSec or 25.0
  local retriedVoid = false
  local retryAtElapsed = -1.0
  return {
    name = "wait_teleport_arrival",
    timeout = effTimeout,
    run = function(ctx, elapsed, dt, ticks)
      if elapsed < 0.5 or ticks < 15 then
        return "wait", "tp_grace"
      end
      local player = Game.GetPlayer()
      local c = helpers.getCastSystem()
      if not player or not c then return "abort", "Missing player/CastSystem" end
      local tx, ty = getTargetFn(ctx)
      local pos = player:GetWorldPosition()
      local dx = pos.x - tx
      local dy = pos.y - ty
      local dist2D = math.sqrt(dx * dx + dy * dy)
      local targetOriginDist = math.sqrt((tx - 2.0) * (tx - 2.0) + ty * ty)
      local posOriginDist = math.sqrt((pos.x - 2.0) * (pos.x - 2.0) + pos.y * pos.y + pos.z * pos.z)
      if targetOriginDist > 100.0 and posOriginDist < 10.0 then
        if not retriedVoid then
          retriedVoid = true
          retryAtElapsed = elapsed
          pcall(function() c:TeleportToGroundSafe(tx, ty, 50.0, 0.0) end)
          return "wait", string.format("void_origin_retry pos=(%.2f,%.2f,%.2f) target=(%.2f,%.2f)", pos.x, pos.y, pos.z, tx, ty)
        elseif elapsed - retryAtElapsed >= 2.0 then
          return "abort", string.format("void_origin_snap_persisted pos=(%.2f,%.2f,%.2f) target=(%.2f,%.2f)", pos.x, pos.y, pos.z, tx, ty)
        end
      end
      if dist2D > limitDist then
        if elapsed >= (effTimeout - 0.5) then
          return "abort", string.format("teleport_arrival_timeout dist2D=%.1fm pos=(%.2f,%.2f,%.2f) target=(%.2f,%.2f)", dist2D, pos.x, pos.y, pos.z, tx, ty)
        end
        return "wait", string.format("streaming_dist2D=%.1fm", dist2D)
      end
      local okSnap, snapActive = pcall(function() return c:IsGroundSnapActive() end)
      if not okSnap then return "abort", "IsGroundSnapActive error: " .. tostring(snapActive) end
      if snapActive then
        return "wait", "ground_snap_active"
      end
      local okMenu, inMenu = pcall(function()
        local bb = Game.GetBlackboardSystem()
        local defs = GetAllBlackboardDefs()
        if not bb or not defs or not defs.UI_System then return false end
        local uiBb = bb:Get(defs.UI_System)
        if not uiBb then return false end
        return uiBb:GetBool(defs.UI_System.IsInMenu) == true
      end)
      if okMenu and inMenu then
        return "wait", "loading_screen_active"
      end
      return "done"
    end
  }
end

local function waitDelayStep(name, seconds, minTicks)
  local reqTicks = minTicks or math.max(5, math.floor((seconds or 1.0) * 15))
  return {
    name = name or "settle_delay",
    timeout = (seconds or 1.0) + 10.0,
    run = function(ctx, elapsed, dt, ticks)
      if elapsed < (seconds or 1.0) or ticks < reqTicks then
        return "wait"
      end
      return "done"
    end
  }
end

local function capturePhaseScreenshotStep(helpers, scenarioName, phase)
  local shotRequested = false
  return {
    name = "screenshot_" .. tostring(phase or "pre_cleanup"),
    timeout = 8.0,
    run = function(ctx, elapsed)
      if not shotRequested then
        shotRequested = true
        helpers.requestScreenshot(ctx.taskId, scenarioName, phase)
        return "wait", "waiting_screenshot_ack_" .. tostring(phase)
      end
      if helpers.consumeScreenshotAck(ctx.taskId, phase) then
        return "done"
      end
      if elapsed >= 7.0 then
        -- Non-fatal if no runner is listening for phase screenshot
        return "done"
      end
      return "wait", "waiting_screenshot_ack_" .. tostring(phase)
    end
  }
end

local function preCleanupScreenshotStep(helpers, scenarioName)
  return capturePhaseScreenshotStep(helpers, scenarioName, "pre_cleanup")
end

function Scenarios.build(name, helpers, params)
  params = params or {}
  local addCheck = helpers.addCheck
  local getFact = helpers.getFact
  local setFact = helpers.setFact

  -- 1. weapon_lockout_hygiene (read-only)
  if name == "weapon_lockout_hygiene" then
    return {
      {
        name = "check_lockout_hygiene",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          local player = Game.GetPlayer()
          if not e or not player then return "abort", "Missing player/EncounterSystem" end

          local okLock, lockout = pcall(function() return e:IsModWeaponLockoutActiveNow() end)
          if not okLock then
            addCheck(ctx, "no_mod_weapon_lockout", false, "pcall error: " .. tostring(lockout))
          else
            addCheck(ctx, "no_mod_weapon_lockout", lockout == false, "IsModWeaponLockoutActiveNow=" .. tostring(lockout))
          end

          local blockDeath = getFact("block_death_menu")
          addCheck(ctx, "block_death_menu_zero", blockDeath == 0, "block_death_menu=" .. tostring(blockDeath))

          local badEffects = {
            "GameplayRestriction.NoWeapons",
            "GameplayRestriction.NoCombat",
            "GameplayRestriction.ForceCrouch",
            "GameplayRestriction.NoMovement"
          }
          local foundBad = {}
          local probeErrors = {}
          for _, eff in ipairs(badEffects) do
            local okEff, hasEff = pcall(function()
              return StatusEffectSystem.ObjectHasStatusEffect(player, TweakDBID.new(eff))
            end)
            if not okEff then
              table.insert(probeErrors, eff .. ":" .. tostring(hasEff))
            elseif hasEff then
              table.insert(foundBad, eff)
            end
          end
          if #probeErrors > 0 then
            addCheck(ctx, "no_lingering_restrictions", false, "probe errors: " .. table.concat(probeErrors, "; "))
          else
            addCheck(ctx, "no_lingering_restrictions", #foundBad == 0, #foundBad == 0 and "clean" or table.concat(foundBad, ","))
          end

          -- Lightweight native journal GPS pin telemetry check (non-mutating).
          local okGps, gpsPassed, gpsDetail = pcall(function()
            if not e:IsNativeJournalLoaded() then
              return true, "native_journal_not_loaded"
            end
            local jm = Game.GetJournalManager()
            local ms = Game.GetMappinSystem()
            if not jm or not ms then
              return false, "missing_jm_or_ms"
            end
            local phase = jm:GetEntryByString("quests/side_quest/edgerunners_2076/phase_main", "gameJournalQuestPhase")
            if not phase then
              return false, "phase_main_missing"
            end
            local phaseState = tostring(jm:GetEntryState(phase))
            if not string.find(phaseState, "Active", 1, true) then
              return true, "phase_main_" .. phaseState
            end
            local objs = {
              { id = "01_talk_kiwi",            pin = "pin_talk_kiwi",           x = -1479.00, y = 1048.00,  z = 23.66 },
              { id = "01b_scav_test",           pin = "pin_scav_test",           x = -1542.10, y = 993.00,   z = 23.80 },
              { id = "02_badlands_honeypot",    pin = "pin_badlands_honeypot",   x = 1628.26,  y = -775.43,  z = 49.98 },
              { id = "03_badlands_extract",     pin = "pin_badlands_extract",    x = 1661.30,  y = -788.40,  z = 49.82 },
              { id = "03b_save_kiwi",           pin = "pin_save_kiwi",           x = 1480.91,  y = -1392.51, z = 51.21 },
              { id = "04_corpo_plaza",          pin = "pin_corpo_plaza",         x = -1564.00, y = 280.40,   z = 9.80  },
              { id = "04b_meet_hanako_embers",  pin = "pin_meet_hanako_embers",  x = -1790.16, y = -481.79,  z = 12.23 },
              { id = "04c_arasaka_distraction", pin = "pin_arasaka_distraction", x = -1445.65, y = 105.50,   z = 15.35 },
              { id = "04d_finish_faraday",      pin = "pin_finish_faraday",      x = -1543.00, y = 249.00,   z = 10.20 }
            }
            local okActWp, hasActWp = pcall(function() return e:HasActWaypointMappinNow() end)
            local actWpStr = okActWp and tostring(hasActWp) or "err"
            local activeCount = 0
            local allOk = true
            local details = {}
            for _, o in ipairs(objs) do
              local objPath = "quests/side_quest/edgerunners_2076/phase_main/" .. o.id
              local ent = jm:GetEntryByString(objPath, "gameJournalQuestObjective")
              if ent and string.find(tostring(jm:GetEntryState(ent)), "Active", 1, true) then
                activeCount = activeCount + 1
                local hash = jm:GetEntryHash(ent)
                local okPos, hasPos, positions = pcall(function()
                  return ms:GetQuestMappinPositionsByObjective(hash)
                end)
                local cnt = (okPos and hasPos and type(positions) == "table") and #positions or 0
                local px, py, pz = 0, 0, 0
                local hasCooked = false
                if cnt > 0 and positions[1] then
                  px = positions[1].x or 0
                  py = positions[1].y or 0
                  pz = positions[1].z or 0
                  hasCooked = true
                end
                local pinEnt = jm:GetEntryByString(objPath .. "/" .. o.pin, "gameJournalQuestMultiMapPin")
                local pinHash = pinEnt and jm:GetEntryHash(pinEnt) or 0
                local okPinPos, hasPinPos, pinVec = false, false, nil
                if pinEnt then
                  okPinPos, hasPinPos, pinVec = pcall(function()
                    return ms:GetQuestMappinPosition(pinHash)
                  end)
                end
                if (not hasCooked) and okPinPos and hasPinPos and pinVec then
                  px = pinVec.x or 0
                  py = pinVec.y or 0
                  pz = pinVec.z or 0
                  hasCooked = true
                end
                local lx, ly, lz = 0, 0, 0
                local hasLivePin = false
                local livePinActive = false
                local okLive, liveObj = pcall(function() return ms:GetMappinFromObjective(phase, ent) end)
                if okLive and liveObj then
                  hasLivePin = true
                  local okLp, lp = pcall(function() return liveObj:GetWorldPosition() end)
                  if okLp and lp then
                    lx = lp.x or 0
                    ly = lp.y or 0
                    lz = lp.z or 0
                  end
                  local okLa, la = pcall(function() return liveObj:IsActive() end)
                  if okLa and la == true then livePinActive = true end
                end
                local cookedNonZero = hasCooked and (math.abs(px) > 50.0 or math.abs(py) > 50.0)
                local cookedDist = hasCooked and math.sqrt((px - o.x) * (px - o.x) + (py - o.y) * (py - o.y)) or 99999.0
                local liveNonZero = hasLivePin and (math.abs(lx) > 50.0 or math.abs(ly) > 50.0)
                local liveDist = hasLivePin and math.sqrt((lx - o.x) * (lx - o.x) + (ly - o.y) * (ly - o.y)) or 99999.0
                local liveOk = (not livePinActive) or (liveNonZero and liveDist <= 10.0)
                local objOk = cookedNonZero and cookedDist <= 10.0 and liveOk
                if not objOk then
                  allOk = false
                end
                table.insert(details, string.format(
                  "%s[ok=%s cd=%.1fm ld=%.1fm live=(%.1f,%.1f) cooked=(%.1f,%.1f) act=%s]",
                  o.id, tostring(objOk), cookedDist, liveDist, lx, ly, px, py, tostring(livePinActive)))
              end
            end
            if activeCount == 0 then
              return true, "phase_main_active_no_routed_obj_yet actWaypoint=" .. actWpStr
            end
            return allOk, string.format("active=%d actWaypoint=%s %s", activeCount, actWpStr, table.concat(details, "; "))
          end)
          if not okGps then
            addCheck(ctx, "native_journal_gps_pin", false, "pcall error: " .. tostring(gpsPassed))
          else
            addCheck(ctx, "native_journal_gps_pin", gpsPassed == true, tostring(gpsDetail))
          end

          local okSnap, snapStr = pcall(function() return e:BuildLiveDebugSnapshot() end)
          if not okSnap or type(snapStr) ~= "string" then
            addCheck(ctx, "monitor_running", false, "BuildLiveDebugSnapshot error: " .. tostring(snapStr))
          else
            local monOk = string.find(snapStr, "monitorRunning=true", 1, true) ~= nil
            addCheck(ctx, "monitor_running", monOk, monOk and "monitorRunning=true" or "monitorRunning!=true")
          end

          local c = helpers.getCastSystem()
          if not c then
            addCheck(ctx, "spawned_cast_count_bounded", false, "CastSystem unavailable")
          else
            local okCast, castCount = pcall(function() return c:GetSpawnedCastCount() end)
            if not okCast or type(castCount) ~= "number" then
              addCheck(ctx, "spawned_cast_count_bounded", false, "GetSpawnedCastCount error: " .. tostring(castCount))
            else
              addCheck(ctx, "spawned_cast_count_bounded", castCount <= 20, "GetSpawnedCastCount=" .. tostring(castCount))
            end
          end
          return "done"
        end
      }
    }
  end

  -- 2. lucy_tp_clearance (read-only)
  if name == "lucy_tp_clearance" then
    return {
      {
        name = "tp_lucy_approach",
        run = function(ctx)
          local c = helpers.getCastSystem()
          if not c then return "abort", "CastSystem unavailable" end
          local okAnchor, anchor = pcall(function() return c:GetLucyAnchorPosition() end)
          if not okAnchor or not anchor then return "abort", "GetLucyAnchorPosition failed: " .. tostring(anchor) end
          ctx.data.anchor = { x = anchor.x, y = anchor.y, z = anchor.z }
          c:TeleportToLucyApproach()
          return "done"
        end
      },
      waitTeleportArrivalStep(helpers, function(ctx) return ctx.data.anchor.x, ctx.data.anchor.y end, 120.0, 25.0),
      {
        name = "wait_lucy_spawn_when_eligible",
        timeout = 10.0,
        run = function(ctx, elapsed, dt, ticks)
          local lucyEligible = (getFact("edgerunners_lucy_psycho_done") == 0 and getFact("edgerunners_lucy_dead") == 0)
          if not lucyEligible then
            return "done"
          end
          if elapsed < 1.0 or ticks < 15 then
            return "wait", "lucy_settle_grace"
          end
          local e = helpers.getEncounterSystem()
          local c = helpers.getCastSystem()
          if not e or not c then return "abort", "EncounterSystem/CastSystem unavailable" end
          local snap = e:BuildLiveDebugSnapshot()
          if hasAnchoredToken(snap, "lucyLive=true") then
            local okDbg, dbg = pcall(function() return c:GetCastVisualDebugState(1) end)
            if (okDbg and type(dbg) == "string" and hasAnchoredToken(dbg, "app=lucy_edgerunner")) or elapsed >= 8.0 then
              return "done"
            end
            return "wait", "waiting_lucy_hoodie_app"
          end
          return "wait", "waiting_lucy_live"
        end
      },
      {
        name = "assert_lucy_clearance",
        run = function(ctx)
          local player = Game.GetPlayer()
          local c = helpers.getCastSystem()
          local e = helpers.getEncounterSystem()
          if not player or not c or not e then return "abort", "Missing player/systems" end

          local pos = player:GetWorldPosition()
          local anchor = ctx.data.anchor
          local dz = math.abs(pos.z - anchor.z)
          local dx = pos.x - anchor.x
          local dy = pos.y - anchor.y
          local dist2D = math.sqrt(dx * dx + dy * dy)
          ctx.metrics.playerPos = { x = pos.x, y = pos.y, z = pos.z }
          ctx.metrics.lucyDist2D = dist2D
          ctx.metrics.lucyDeltaZ = dz

          addCheck(ctx, "z_no_roof_snap", dz <= 3.5, string.format("z=%.2f anchorZ=%.2f deltaZ=%.2f (<=3.5)", pos.z, anchor.z, dz))
          addCheck(ctx, "approach_dist2d", dist2D >= 15.0 and dist2D <= 105.0, string.format("dist2D=%.2fm", dist2D))

          local okSnap, snapInfo = pcall(function() return c:GetLastGroundSnapInfo() end)
          if not okSnap or type(snapInfo) ~= "string" then
            addCheck(ctx, "ground_snap_indoor_only", false, "GetLastGroundSnapInfo error: " .. tostring(snapInfo))
          else
            ctx.metrics.lastGroundSnap = snapInfo
            addCheck(ctx, "ground_snap_succeeded", hasAnchoredToken(snapInfo, "succeeded=true"), snapInfo)
            addCheck(ctx, "ground_snap_indoor_only", hasAnchoredToken(snapInfo, "indoorOnly=true"), snapInfo)
          end

          -- Upward headroom raycast via SpatialQueriesSystem (fail-closed on nil/error)
          local sqs = Game.GetSpatialQueriesSystem()
          if not sqs then
            addCheck(ctx, "vertical_headroom", false, "SpatialQueriesSystem unavailable")
          else
            local startPos = Vector4.new(pos.x, pos.y, pos.z + 0.5, 1.0)
            local topPos = Vector4.new(pos.x, pos.y, pos.z + 2.2, 1.0)
            local okRay, hit, trace = pcall(function()
              return sqs:SyncRaycastByCollisionPreset(startPos, topPos, "World Static", false, false)
            end)
            if not okRay then
              addCheck(ctx, "vertical_headroom", false, "raycast error: " .. tostring(hit))
            elseif hit and trace and trace.position then
              local clearance = trace.position.z - pos.z
              addCheck(ctx, "vertical_headroom", clearance >= 1.8, string.format("ceiling_at=+%.2fm", clearance))
            else
              addCheck(ctx, "vertical_headroom", true, "clear_above_2.2m")
            end
          end

          local snap = e:BuildLiveDebugSnapshot()
          local lucyEligible = (getFact("edgerunners_lucy_psycho_done") == 0 and getFact("edgerunners_lucy_dead") == 0)
          if lucyEligible then
            local hasLucy = hasAnchoredToken(snap, "lucyLive=true")
            addCheck(ctx, "lucy_live_when_eligible", hasLucy, "lucyLive=" .. tostring(hasLucy))
            if hasLucy then
              local st = helpers.getStateSystem()
              local okHood, hoodVal = pcall(function() return e:IsLucyHoodieEncounterActive() end)
              local okNr, nrVal = pcall(function() return st and st:ShouldLucyWearNetrunnerSuit() end)
              local okDbg, dbg = pcall(function() return c:GetCastVisualDebugState(1) end)
              local dbgStr = okDbg and tostring(dbg) or ("err:" .. tostring(dbg))
              addCheck(ctx, "lucy_sighting_hoodie_routing",
                okHood and hoodVal == true and okNr and nrVal == false,
                string.format("hoodieEnc=%s netrunner=%s", tostring(hoodVal), tostring(nrVal)))
              addCheck(ctx, "lucy_sighting_wears_hoodie",
                okDbg and hasAnchoredToken(dbgStr, "app=lucy_edgerunner"),
                dbgStr)
            end
          else
            addCheck(ctx, "lucy_live_when_eligible", true, "skipped (already done/dead)")
          end
          return "done"
        end
      }
    }
  end

  -- 3. h10_bot_and_raid (destructive)
  if name == "h10_bot_and_raid" then
    return {
      {
        name = "tp_h10_interior",
        run = function(ctx)
          local c = helpers.getCastSystem()
          if not c then return "abort", "CastSystem unavailable" end
          c:TeleportToIndoorSafe(-1382.20, 1270.59, 123.06, 0.0)
          return "done"
        end
      },
      waitTeleportArrivalStep(helpers, function() return -1382.20, 1270.59 end, 120.0, 25.0),
      {
        name = "wait_h10_boxing_bot",
        timeout = 14.0,
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          if not e then return "abort", "EncounterSystem unavailable" end
          local st = e:GetH10BoxingBotDebugState()
          if hasAnchoredToken(st, "exists=true") and hasAnchoredToken(st, "trackedCount=1") then
            ctx.metrics.botPreRaid = st
            addCheck(ctx, "bot_tracked_count_one", hasAnchoredToken(st, "trackedCount=1"), st)
            addCheck(ctx, "bot_zero_dups", hasAnchoredToken(st, "dupCount=0"), st)
            addCheck(ctx, "bot_friendly", hasAnchoredToken(st, "attitudeToPlayer=AIA_Friendly"), st)
            return "done"
          end
          return "wait", st
        end
      },
      {
        name = "trigger_apt_maxtac_raid",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          if not e then return "abort", "EncounterSystem unavailable" end
          e:DevTriggerApartmentMaxTacRaid()
          return "done"
        end
      },
      {
        name = "wait_maxtac_spawn_and_bot_despawn",
        timeout = 16.0,
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          if not e then return "abort", "EncounterSystem unavailable" end
          local alive = e:GetAliveApartmentRaidMaxTacCount()
          local botSt = e:GetH10BoxingBotDebugState()
          if alive >= 4 and hasAnchoredToken(botSt, "exists=false") then
            ctx.metrics.raidAliveCount = alive
            ctx.metrics.botDuringRaid = botSt
            addCheck(ctx, "bot_despawned_during_raid", true, botSt)
            addCheck(ctx, "maxtac_count_4", alive == 4, "alive=" .. tostring(alive))
            local prevSys = helpers.getSystem("PreventionSystem")
            if not prevSys then
              addCheck(ctx, "zero_wanted_stars", false, "PreventionSystem unavailable")
            else
              local okH, hVal = pcall(function() return prevSys:GetHeatStageAsInt() end)
              if not okH or type(hVal) ~= "number" then
                addCheck(ctx, "zero_wanted_stars", false, "GetHeatStageAsInt error: " .. tostring(hVal))
              else
                addCheck(ctx, "zero_wanted_stars", hVal == 0, "heat=" .. tostring(hVal))
              end
            end
            return "done"
          end
          return "wait", string.format("alive=%d %s", alive, botSt)
        end
      },
      preCleanupScreenshotStep(helpers, "h10_bot_and_raid"),
      {
        name = "cleanup_raid",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          if not e then return "abort", "EncounterSystem unavailable" end
          e:CleanupApartmentRaidEncounter()
          return "done"
        end
      },
      waitDelayStep("settle_raid_cleanup", 1.5, 20),
      {
        name = "assert_raid_cleaned",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          local alive = e and e:GetAliveApartmentRaidMaxTacCount() or -1
          addCheck(ctx, "living_maxtac_despawned", alive == 0, "alive=" .. tostring(alive))
          return "done"
        end
      }
    }
  end

  -- 4. ozob_apt_sandwich (destructive)
  if name == "ozob_apt_sandwich" then
    return {
      {
        name = "arm_ozob_h10_and_tp",
        run = function(ctx)
          setFact("edgerunners_ozob_dead", 0)
          setFact("mq025_ozob_exploded", 0)
          setFact("edgerunners_ozob_romance_unlocked", 1)
          setFact("edgerunners_ozob_hangout_stage", 2)
          setFact("edgerunners_ozob_apt_idx", 0)
          local c = helpers.getCastSystem()
          if not c then return "abort", "CastSystem unavailable" end
          c:TeleportToIndoorSafe(-1382.20, 1270.59, 123.06, 0.0)
          return "done"
        end
      },
      waitTeleportArrivalStep(helpers, function() return -1382.20, 1270.59 end, 120.0, 25.0),
      {
        name = "wait_ozob_sandwich_attach",
        timeout = 16.0,
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          if not e then return "abort", "EncounterSystem unavailable" end
          local st = e:GetOzobSandwichDebugState()
          local hasBig = hasAnchoredToken(st, "slotHasBig=true")
          local alreadyDropped = hasAnchoredToken(st, "dropped=true")
          if hasAnchoredToken(st, "ozobLive=true") and (hasBig or alreadyDropped) then
            ctx.metrics.ozobBeforeDrop = st
            addCheck(ctx, "ozob_sandwich_attached_or_autodropped", true, st)
            return "done"
          end
          return "wait", st
        end
      },
      {
        name = "trigger_ozob_dev_drop",
        run = function(ctx)
          local c = helpers.getCastSystem()
          local e = helpers.getEncounterSystem()
          if not c or not e then return "abort", "Missing Cast/EncounterSystem" end
          local ozob = c:GetLiveOzobPuppet()
          if not ozob then return "abort", "GetLiveOzobPuppet returned nil" end
          ctx.data.ozobFloorZ = ozob:GetWorldPosition().z
          local st = e:GetOzobSandwichDebugState()
          if hasAnchoredToken(st, "dropped=true") then
            addCheck(ctx, "dev_drop_invoked", true, "auto_dropped_within_8m")
            return "done"
          end
          local okDrop, dropRet = pcall(function() return e:DevDropOzobApartmentBigSandwich() end)
          if not okDrop then
            return "abort", "DevDropOzobApartmentBigSandwich error: " .. tostring(dropRet)
          end
          addCheck(ctx, "dev_drop_invoked", dropRet == true, "returned=" .. tostring(dropRet))
          return "done"
        end
      },
      waitDelayStep("settle_ozob_drop", 1.0, 15),
      {
        name = "face_ozob_for_screenshot",
        run = function(ctx)
          local c = helpers.getCastSystem()
          local player = Game.GetPlayer()
          local tp = Game.GetTeleportationFacility()
          local ozob = c and c:GetLiveOzobPuppet() or nil
          if player and tp and ozob then
            local pPos = player:GetWorldPosition()
            local oPos = ozob:GetWorldPosition()
            local okYaw, rot = pcall(function()
              return Vector4.ToRotation(Vector4.new(oPos.x - pPos.x, oPos.y - pPos.y, 0.0, 0.0))
            end)
            if okYaw and rot then
              tp:Teleport(player, pPos, EulerAngles.new(0.0, 0.0, rot.yaw))
            end
          end
          return "done"
        end
      },
      waitDelayStep("settle_ozob_camera", 0.3, 6),
      preCleanupScreenshotStep(helpers, "ozob_apt_sandwich"),
      {
        name = "assert_ozob_sandwich_floor_z",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          if not e then return "abort", "EncounterSystem unavailable" end
          local st = e:GetOzobSandwichDebugState()
          ctx.metrics.ozobAfterDrop = st
          addCheck(ctx, "ozob_dropped_true", hasAnchoredToken(st, "dropped=true"), st)
          addCheck(ctx, "ozob_slot_cleared_after_drop", hasAnchoredToken(st, "slotHasBig=false"), st)
          local probeZ = e:GetLastOzobSandwichDropZ()
          local actualZ = e:GetLastOzobSandwichDropActualZ()
          local floorZ = ctx.data.ozobFloorZ
          local dzActualVsProbe = math.abs(actualZ - probeZ)
          local dzActualVsFloor = math.abs(actualZ - floorZ)
          ctx.metrics.probeZ = probeZ
          ctx.metrics.actualZ = actualZ
          ctx.metrics.ozobFloorZ = floorZ
          ctx.metrics.dropDeltaZ = dzActualVsProbe
          addCheck(ctx, "sandwich_entity_present", actualZ > -9999.0, string.format("actualZ=%.2f", actualZ))
          addCheck(ctx, "sandwich_indoor_floor_z", actualZ > -9999.0 and dzActualVsProbe <= 0.35 and dzActualVsFloor <= 0.5,
            string.format("actualZ=%.2f probeZ=%.2f ozobFloorZ=%.2f dProbe=%.2f dFloor=%.2f", actualZ, probeZ, floorZ, dzActualVsProbe, dzActualVsFloor))
          return "done"
        end
      }
    }
  end

  -- 5. rebecca_guts_and_revenge (destructive)
  if name == "rebecca_guts_and_revenge" then
    return {
      {
        name = "tp_all_foods",
        run = function(ctx)
          local c = helpers.getCastSystem()
          if not c then return "abort", "CastSystem unavailable" end
          c:TeleportToGroundSafe(-735.5, 2160.0, 53.05, 67.0)
          return "done"
        end
      },
      waitTeleportArrivalStep(helpers, function() return -735.5, 2160.0 end, 120.0, 25.0),
      {
        name = "wait_rebecca_spawn",
        timeout = 24.0,
        run = function(ctx, elapsed)
          local c = helpers.getCastSystem()
          if not c then return "abort", "CastSystem unavailable" end
          local reb = c:GetLiveRebeccaPuppet()
          if reb and not reb:IsDead() then
            ctx.data.reb = reb
            addCheck(ctx, "rebecca_spawned", true, "live")
            return "done"
          end
          if elapsed and elapsed >= 23.0 then
            local e = helpers.getEncounterSystem()
            local snap = ""
            if e then
              local okS, sVal = pcall(function() return e:BuildLiveDebugSnapshot() end)
              if okS and type(sVal) == "string" then
                snap = string.sub(string.gsub(sVal, "\n", " | "), 1, 500)
              end
            end
            addCheck(ctx, "rebecca_spawned", false, "timeout_24s snap=" .. snap)
            return "abort", "Rebecca did not spawn within 24s: " .. snap
          end
          return "wait", "waiting_rebecca"
        end
      },
      {
        name = "kill_rebecca",
        run = function(ctx)
          local reb = ctx.data.reb
          local player = Game.GetPlayer()
          if not reb or not player then return "abort", "Missing Rebecca/player" end
          reb:Kill(player, false, false)
          return "done"
        end
      },
      waitDelayStep("settle_rebecca_death", 2.0, 25),
      preCleanupScreenshotStep(helpers, "rebecca_guts_and_revenge"),
      {
        name = "assert_guts_and_revenge",
        run = function(ctx)
          local m = helpers.getMortalitySystem()
          local e = helpers.getEncounterSystem()
          if not m or not e then return "abort", "Missing systems" end
          local rebDead = getFact("edgerunners_rebecca_dead")
          local rebDone = getFact("edgerunners_rebecca_psycho_done")
          addCheck(ctx, "rebecca_dead_fact", rebDead >= 1, "edgerunners_rebecca_dead=" .. tostring(rebDead))
          addCheck(ctx, "rebecca_done_fact", rebDone >= 1, "edgerunners_rebecca_psycho_done=" .. tostring(rebDone))
          local lastGutsId = m:GetLastGutsDropEntityID()
          local okDef, gutsIdDef = pcall(function() return EntityID.IsDefined(lastGutsId) end)
          addCheck(ctx, "last_guts_drop_id_defined", okDef and gutsIdDef == true, tostring(lastGutsId))
          e:TriggerReginaLucyWarningSmsNow()
          e:StartRevengeAmbushTest()
          return "done"
        end
      },
      waitDelayStep("settle_revenge_ambush", 2.0, 25),
      {
        name = "assert_revenge_ambush",
        run = function(ctx)
          local attempts = getFact("edgerunners_revenge_ambush_attempts")
          local regWarn = getFact("edgerunners_regina_lucy_warn_sent")
          addCheck(ctx, "regina_lucy_warn_sent", regWarn >= 1, "regina_lucy_warn_sent=" .. tostring(regWarn))
          addCheck(ctx, "revenge_ambush_attempts", attempts >= 1, "attempts=" .. tostring(attempts))
          return "done"
        end
      }
    }
  end

  -- 6. motel_reunion_and_traps (destructive)
  if name == "motel_reunion_and_traps" then
    return {
      {
        name = "setup_reunion_and_tp",
        run = function(ctx)
          setFact("edgerunners_corpo_plaza_resolved", 1)
          setFact("edgerunners_smasher_attempted", 1)
          setFact("edgerunners_smasher_defeated", 1)
          local st = helpers.getStateSystem()
          if st then st:CancelActiveStageCountdowns() end
          local e = helpers.getEncounterSystem()
          if e then e:SyncEdgerunnersJournalStage() end
          local c = helpers.getCastSystem()
          if not c then return "abort", "CastSystem unavailable" end
          c:TeleportToGroundSafe(1628.26, -775.43, 49.98, -53.0)
          return "done"
        end
      },
      waitTeleportArrivalStep(helpers, function() return 1628.26, -775.43 end, 120.0, 25.0),
      waitDelayStep("settle_motel_reunion", 3.5, 40),
      preCleanupScreenshotStep(helpers, "motel_reunion_and_traps"),
      {
        name = "assert_motel_reunion",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          local stSys = helpers.getStateSystem()
          local c = helpers.getCastSystem()
          if not e or not stSys or not c then return "abort", "EncounterSystem/StateSystem/CastSystem unavailable" end
          local st = e:GetMotelReunionDebugState()
          ctx.metrics.motelReunion = st
          addCheck(ctx, "reunion_spawned", hasAnchoredToken(st, "reunionSpawned=true"), st)
          local suvDestroyed = getFact("edgerunners_getaway_suv_destroyed")
          local suvExpected = (suvDestroyed == 0)
          local suvHas = hasAnchoredToken(st, "suvSpawned=true")
          addCheck(ctx, "suv_parity", suvHas == suvExpected, string.format("suvSpawned=%s destroyedFact=%d", tostring(suvHas), suvDestroyed))

          local okHood, hoodVal = pcall(function() return e:IsLucyHoodieEncounterActive() end)
          local okNr, nrVal = pcall(function() return stSys:ShouldLucyWearNetrunnerSuit() end)
          addCheck(ctx, "motel_lucy_netrunner_routing",
            okHood and hoodVal == false and okNr and nrVal == true,
            string.format("hoodieEnc=%s netrunner=%s", tostring(hoodVal), tostring(nrVal)))
          if getFact("edgerunners_lucy_dead") == 0 then
            local okDj, djVal = pcall(function() return stSys:ShouldLucyWearDavidJacket() end)
            local expectedApp = (okDj and djVal == true) and "lucy_david_jacket" or "lucy_netrunner"
            local okDbg, dbg = pcall(function() return c:GetCastVisualDebugState(1) end)
            local dbgStr = okDbg and tostring(dbg) or ("err:" .. tostring(dbg))
            addCheck(ctx, "motel_lucy_appearance_parity",
              okDj and okDbg and hasAnchoredToken(dbgStr, "live=true") and hasAnchoredToken(dbgStr, "app=" .. expectedApp),
              string.format("expected=%s davidJacket=%s %s", expectedApp, tostring(djVal), dbgStr))
          end
          return "done"
        end
      }
    }
  end

  -- 7. config_toggles_and_resurrection (destructive)
  if name == "config_toggles_and_resurrection" then
    return {
      {
        name = "tp_vik_clinic_for_vendor_sample",
        run = function(ctx)
          local c = helpers.getCastSystem()
          if not c then return "abort", "CastSystem unavailable" end
          c:TeleportToVikClinic()
          return "done"
        end
      },
      waitTeleportArrivalStep(helpers, function() return -1544.5, 1231.0 end, 120.0, 25.0),
      waitDelayStep("settle_vik_clinic", 2.0, 25),
      {
        name = "toggle_and_assert_real_protection",
        run = function(ctx)
          local m = helpers.getMortalitySystem()
          local e = helpers.getEncounterSystem()
          local player = Game.GetPlayer()
          if not m or not e or not player then return "abort", "Missing player/Mortality/EncounterSystem" end

          local sampleVendor = m:GetSampleTrackedVendorPuppet()
          if not sampleVendor then
            addCheck(ctx, "sample_vendor_found", false, "No live tracked vendor puppet found near Vik's Clinic")
            return "done"
          end
          addCheck(ctx, "sample_vendor_found", true, "tracked vendor puppet acquired")

          local origVen = getFact("edgerunners_cfg_mortal_vendors_off")
          local origApt = getFact("edgerunners_cfg_apt_maxtac_off")

          -- CET 1.39 auto-injects leading GameInstance on REDscript instance methods (1-arg bool from Lua).
          -- Turn vendor mortality OFF -> vendor MUST become protected
          setFact("edgerunners_cfg_mortal_vendors_off", 1)
          m:ApplyMortalVendorsToggle(true)
          local okProtOn, protWhenOff = pcall(function() return m:IsNpcProtectedByMortality(sampleVendor) end)
          addCheck(ctx, "vendor_protected_when_mortality_off", okProtOn and protWhenOff == true, "protected=" .. tostring(protWhenOff))

          -- Turn vendor mortality ON -> vendor protection MUST be stripped
          setFact("edgerunners_cfg_mortal_vendors_off", 0)
          m:ApplyMortalVendorsToggle(false)
          local okProtOff, protWhenOn = pcall(function() return m:IsNpcProtectedByMortality(sampleVendor) end)
          addCheck(ctx, "vendor_mortal_when_mortality_on", okProtOff and protWhenOn == false, "protected=" .. tostring(protWhenOn))

          -- Restore original config flags ONLY when changed
          if origVen ~= 0 then
            setFact("edgerunners_cfg_mortal_vendors_off", origVen)
            m:ApplyMortalVendorsToggle(origVen == 1)
          end
          -- Verify ApplyAptMaxTacToggle (1-arg bool from Lua) safely and restore
          local testApt = (origApt == 1) and 0 or 1
          setFact("edgerunners_cfg_apt_maxtac_off", testApt)
          local okApt1, errApt1 = pcall(function() e:ApplyAptMaxTacToggle(testApt == 1) end)
          addCheck(ctx, "apt_maxtac_toggle_applied", okApt1, okApt1 and ("set=" .. tostring(testApt)) or tostring(errApt1))
          setFact("edgerunners_cfg_apt_maxtac_off", origApt)
          local okApt2, errApt2 = pcall(function() e:ApplyAptMaxTacToggle(origApt == 1) end)
          addCheck(ctx, "apt_maxtac_toggle_restored", okApt2, okApt2 and ("restored=" .. tostring(origApt)) or tostring(errApt2))
          return "done"
        end
      }
    }
  end

  -- 8. epilogue_optout_restore (destructive)
  if name == "epilogue_optout_restore" then
    return {
      {
        name = "run_epilogue_restore",
        run = function(ctx)
          local fb = helpers.getFeedbackSystem()
          local e = helpers.getEncounterSystem()
          if not fb or not e then return "abort", "Missing Feedback/EncounterSystem" end
          setFact("edgerunners_epilogue_freeroam_restored", 0)
          setFact("edgerunners_q204_opt_out", 1)
          fb:RestoreWorldAfterEndingOptOut()
          local beforeMus = e:IsMikoshiMusicPlaying()
          e:DevToggleMikoshiMusic()
          local midMus = e:IsMikoshiMusicPlaying()
          e:DevToggleMikoshiMusic()
          local afterMus = e:IsMikoshiMusicPlaying()
          addCheck(ctx, "mikoshi_music_roundtrip", (midMus ~= beforeMus) and (afterMus == beforeMus),
            string.format("before=%s mid=%s after=%s", tostring(beforeMus), tostring(midMus), tostring(afterMus)))
          return "done"
        end
      },
      waitDelayStep("settle_epilogue_restore", 1.5, 20),
      preCleanupScreenshotStep(helpers, "epilogue_optout_restore"),
      {
        name = "assert_epilogue_restored",
        run = function(ctx)
          local player = Game.GetPlayer()
          if not player then return "abort", "Player unavailable" end
          local restored = getFact("edgerunners_epilogue_freeroam_restored")
          local cyber = getFact("q116_cyberspace_active")
          local airOff = getFact("air_traffic_off")
          local okTier, tierVal = pcall(function() return PlayerPuppet.GetSceneTier(player) end)
          addCheck(ctx, "epilogue_freeroam_restored", restored == 1, "restored=" .. tostring(restored))
          if not okTier or type(tonumber(tierVal)) ~= "number" then
            addCheck(ctx, "scene_tier_gameplay", false, "GetSceneTier error: " .. tostring(tierVal))
          else
            local sceneTier = tonumber(tierVal)
            addCheck(ctx, "scene_tier_gameplay", sceneTier <= 1, "sceneTier=" .. tostring(sceneTier))
          end
          addCheck(ctx, "cyberspace_inactive", cyber == 0, "q116_cyberspace_active=" .. tostring(cyber))
          addCheck(ctx, "air_traffic_restored", airOff == 0, "air_traffic_off=" .. tostring(airOff))
          return "done"
        end
      }
    }
  end

  -- 9. badlands_extraction_timers (destructive)
  if name == "badlands_extraction_timers" then
    return {
      {
        name = "start_and_complete_extraction",
        run = function(ctx)
          local st = helpers.getStateSystem()
          if not st then return "abort", "StateSystem unavailable" end
          setFact("edgerunners_david_dead", 0)
          setFact("edgerunners_quest_failed", 0)
          setFact("edgerunners_override_picked_up", 0)
          setFact("edgerunners_extraction_outcome", 0)
          setFact("edgerunners_ghost_ping_active", 0)
          st:StartBadlandsExtraction()
          local okLock, savingLocked = pcall(function() return st:IsSavingLocked() end)
          addCheck(ctx, "saving_locked_during_extraction", okLock and savingLocked == true, "IsSavingLocked=" .. tostring(savingLocked))
          st:CompleteBadlandsExtraction()
          local outcome1 = getFact("edgerunners_extraction_outcome")
          st:CompleteBadlandsExtraction()
          local outcome2 = getFact("edgerunners_extraction_outcome")
          addCheck(ctx, "extraction_outcome_idempotent", outcome1 == outcome2 and outcome1 == 2,
            string.format("outcome1=%d outcome2=%d", outcome1, outcome2))
          st:RequestDavidStabilization()
          local ghostPing = getFact("edgerunners_ghost_ping_active")
          addCheck(ctx, "ghost_ping_activated", ghostPing == 1, "ghost_ping=" .. tostring(ghostPing))
          return "done"
        end
      }
    }
  end

  -- 10. s3_timer_bars (read-only: verifies live David & Kiwi countdowns + HUD bars on S3 / post-motel saves)
  if name == "s3_timer_bars" then
    return {
      waitDelayStep("settle_initial", 2.0, 20),
      {
        name = "sample_initial_timers",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          if not e then return "abort", "EncounterSystem unavailable" end
          -- Ensure edgerunners_2076 is tracked in HUD even if a sibling mod auto-tracked its own quest on load
          pcall(function()
            local jm = Game.GetJournalManager()
            if jm then
              local ent = jm:GetEntryByString("quests/side_quest/edgerunners_2076/phase_main/04_corpo_plaza", "gameJournalQuestObjective")
                or jm:GetEntryByString("quests/side_quest/edgerunners_2076", "gameJournalQuest")
              if ent then jm:TrackEntry(ent) end
            end
          end)
          local dActive = getFact("edgerunners_david_countdown_active")
          local dSec1 = getFact("edgerunners_david_seconds_left")
          local dPct1 = getFact("edgerunners_david_starting_hp_pct")
          local kActive = getFact("edgerunners_kiwi_countdown_active")
          local kSec1 = getFact("edgerunners_kiwi_seconds_left")
          local kPct1 = getFact("edgerunners_kiwi_starting_hp_pct")
          ctx.data.dSec1 = dSec1
          ctx.data.kSec1 = kSec1
          addCheck(ctx, "david_countdown_active", dActive == 1 and dSec1 > 0 and dPct1 > 0,
            string.format("active=%d sec=%d pct=%d", dActive, dSec1, dPct1))
          addCheck(ctx, "kiwi_countdown_active", kActive == 1 and kSec1 > 0 and kPct1 > 0,
            string.format("active=%d sec=%d pct=%d", kActive, kSec1, kPct1))
          return "done"
        end
      },
      waitDelayStep("wait_countdown_tick", 2.5, 25),
      {
        name = "verify_timers_decrement_and_bars",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          if not e then return "abort", "EncounterSystem unavailable" end
          local dSec2 = getFact("edgerunners_david_seconds_left")
          local kSec2 = getFact("edgerunners_kiwi_seconds_left")
          addCheck(ctx, "david_countdown_decremented", dSec2 > 0 and dSec2 < (ctx.data.dSec1 or 0),
            string.format("sec1=%s sec2=%d", tostring(ctx.data.dSec1), dSec2))
          addCheck(ctx, "kiwi_countdown_decremented", kSec2 > 0 and kSec2 < (ctx.data.kSec1 or 0),
            string.format("sec1=%s sec2=%d", tostring(ctx.data.kSec1), kSec2))
          local okDbg, dbg = pcall(function() return e:GetCountdownTimerDebugState() end)
          local dbgStr = okDbg and tostring(dbg) or ("err:" .. tostring(dbg))
          local dBarOk = okDbg and string.find(dbgStr, "davidBarVis=true", 1, true) ~= nil
          local kBarOk = okDbg and string.find(dbgStr, "kiwiBarVis=true", 1, true) ~= nil
          addCheck(ctx, "david_hud_bar_visible", dBarOk, dbgStr)
          addCheck(ctx, "kiwi_hud_bar_visible", kBarOk, dbgStr)
          return "done"
        end
      }
    }
  end

  -- 11. faraday_trauma_av (destructive: verifies wounded Faraday + hackable/destructible Trauma Team AV extraction)
  if name == "faraday_trauma_av" then
    return {
      {
        name = "prepare_and_teleport_corpo_plaza",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          local player = Game.GetPlayer()
          if not e or not player then return "abort", "EncounterSystem/Player unavailable" end
          setFact("edgerunners_badlands_gauntlet_cleared", 1)
          setFact("edgerunners_corpo_plaza_complete", 0)
          setFact("edgerunners_faraday_killed", 0)
          setFact("edgerunners_faraday_escaped", 0)
          setFact("edgerunners_faraday_evac_active", 0)
          setFact("edgerunners_faraday_evac_sec_left", 0)
          pcall(function() e:CleanupFaradayEvacEncounter() end)
          pcall(function() e:SyncEdgerunnersJournalStage() end)

          local okJm, objStateStr = pcall(function()
            local jm = Game.GetJournalManager()
            if not jm then return "no_jm" end
            local entry = jm:GetEntryByString("quests/side_quest/edgerunners_2076/phase_main/04d_finish_faraday", "gameJournalQuestObjective")
            if not entry then return "missing_entry" end
            return tostring(jm:GetEntryState(entry))
          end)
          addCheck(ctx, "objective_04d_active_before_encounter",
            okJm and string.find(tostring(objStateStr), "Active", 1, true) ~= nil,
            "state=" .. tostring(objStateStr))

          local tp = Game.GetTeleportationFacility()
          if not tp then return "abort", "TeleportationFacility unavailable" end
          tp:Teleport(player, Vector4.new(-1564.0, 280.4, 10.0, 1.0), EulerAngles.new(0.0, 0.0, -145.0))
          return "done"
        end
      },
      waitTeleportArrivalStep(helpers, function() return -1564.0, 280.4 end, 25.0, 25.0),
      waitDelayStep("settle_corpo_plaza_stream", 2.5, 30),
      {
        name = "launch_corpo_plaza_faraday_evac",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          if not e then return "abort", "EncounterSystem unavailable" end
          e:StartCorpoPlazaEncounter()
          return "done"
        end
      },
      {
        name = "wait_faraday_and_trauma_av_spawn",
        timeout = 18.0,
        run = function(ctx, elapsed)
          local e = helpers.getEncounterSystem()
          if not e then return "abort", "EncounterSystem unavailable" end
          local okDbg, dbg = pcall(function() return e:GetFaradayEvacDebugState() end)
          if not okDbg then return "abort", "GetFaradayEvacDebugState error: " .. tostring(dbg) end
          local dbgStr = tostring(dbg)
          if string.find(dbgStr, "fLive=true", 1, true) ~= nil
             and string.find(dbgStr, "avLive=true", 1, true) ~= nil
             and string.find(dbgStr, "evacActive=1", 1, true) ~= nil then
            ctx.data.spawnDbg = dbgStr
            return "done"
          end
          return "wait", dbgStr
        end
      },
      waitDelayStep("settle_faraday_hud_bar", 3.5, 40),
      {
        name = "verify_spawn_and_brake_stall",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          if not e then return "abort", "EncounterSystem unavailable" end
          local okDbg, dbg = pcall(function() return e:GetFaradayEvacDebugState() end)
          local dbgStr = okDbg and tostring(dbg) or ("err:" .. tostring(dbg))
          addCheck(ctx, "faraday_wounded_crippled",
            okDbg and string.find(dbgStr, "fLive=true", 1, true) ~= nil and string.find(dbgStr, "fCrippled=true", 1, true) ~= nil,
            dbgStr)
          addCheck(ctx, "trauma_av_spawned_and_hackable",
            okDbg and string.find(dbgStr, "avLive=true", 1, true) ~= nil and string.find(dbgStr, "avHack=true", 1, true) ~= nil,
            dbgStr)
          local okQh, qhDbg = pcall(function() return e:GetTraumaAvQuickHackDebugState() end)
          local qhStr = okQh and tostring(qhDbg) or ("err:" .. tostring(qhDbg))
          addCheck(ctx, "trauma_av_quickhacks_active",
            okQh
            and string.find(qhStr, "explode=true", 1, true) ~= nil
            and string.find(qhStr, "explodeActive=true", 1, true) ~= nil
            and string.find(qhStr, "brake=true", 1, true) ~= nil
            and string.find(qhStr, "brakeActive=true", 1, true) ~= nil,
            qhStr)
          local okDmg, hpAfter = pcall(function() return e:DamageTraumaAvTest(500.0) end)
          local hpNum = okDmg and tonumber(hpAfter) or -1
          addCheck(ctx, "trauma_av_weapon_damage_pool",
            okDmg and hpNum >= 1999.0 and hpNum <= 2001.0,
            string.format("hpAfter=%s", tostring(hpAfter)))
          addCheck(ctx, "faraday_evac_hud_bar_visible",
            okDbg and string.find(dbgStr, "barVis=true", 1, true) ~= nil and string.find(dbgStr, "Faraday Evac:", 1, true) ~= nil,
            dbgStr)
          local secBefore = getFact("edgerunners_faraday_evac_sec_left")
          local okStall, secRet = pcall(function() return e:TriggerFaradayBrakeStallTest() end)
          local secAfter = getFact("edgerunners_faraday_evac_sec_left")
          addCheck(ctx, "brake_quickhack_stalls_evac_timer",
            okStall and secAfter > secBefore,
            string.format("before=%d after=%d ret=%s", secBefore, secAfter, tostring(secRet)))
          return "done"
        end
      },
      {
        name = "advance_faraday_to_liftoff",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          if not e then return "abort", "EncounterSystem unavailable" end
          e:AdvanceFaradayToLiftoffTest()
          return "done"
        end
      },
      waitDelayStep("wait_trauma_av_liftoff_climb", 1.8, 20),
      {
        name = "verify_av_liftoff_climb",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          if not e then return "abort", "EncounterSystem unavailable" end
          local okDbg, dbg = pcall(function() return e:GetFaradayEvacDebugState() end)
          local dbgStr = okDbg and tostring(dbg) or ("err:" .. tostring(dbg))
          local avZStr = okDbg and string.match(dbgStr, "avZ=([%-%.%d]+)") or nil
          local avZ = tonumber(avZStr) or 0.0
          addCheck(ctx, "trauma_av_liftoff_climbing",
            okDbg and string.find(dbgStr, "state=4", 1, true) ~= nil and string.find(dbgStr, "evacActive=2", 1, true) ~= nil and avZ > 12.0,
            string.format("avZ=%.2f %s", avZ, dbgStr))
          addCheck(ctx, "hud_bar_shows_av_leaving",
            okDbg and string.find(dbgStr, "AV Leaving!", 1, true) ~= nil,
            dbgStr)
          return "done"
        end
      },
      preCleanupScreenshotStep(helpers, "faraday_trauma_av"),
      {
        name = "self_destruct_av_in_flight",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          if not e then return "abort", "EncounterSystem unavailable" end
          e:SelfDestructTraumaAvTest()
          return "done"
        end
      },
      waitDelayStep("settle_av_self_destruct", 1.5, 18),
      {
        name = "verify_post_timer_shootdown_and_cleanup",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          if not e then return "abort", "EncounterSystem unavailable" end
          local okDbg, dbg = pcall(function() return e:GetFaradayEvacDebugState() end)
          local dbgStr = okDbg and tostring(dbg) or ("err:" .. tostring(dbg))
          local fKilled = getFact("edgerunners_faraday_killed")
          local fEscaped = getFact("edgerunners_faraday_escaped")
          addCheck(ctx, "av_self_destruct_kills_faraday_in_flight",
            fKilled == 1 and fEscaped == 0 and okDbg and string.find(dbgStr, "avLive=false", 1, true) ~= nil,
            string.format("killed=%d escaped=%d %s", fKilled, fEscaped, dbgStr))
          local okJm, objStateStr = pcall(function()
            local jm = Game.GetJournalManager()
            if not jm then return "no_jm" end
            local entry = jm:GetEntryByString("quests/side_quest/edgerunners_2076/phase_main/04d_finish_faraday", "gameJournalQuestObjective")
            if not entry then return "missing_entry" end
            return tostring(jm:GetEntryState(entry))
          end)
          addCheck(ctx, "objective_04d_succeeded_after_shootdown",
            okJm and string.find(tostring(objStateStr), "Succeeded", 1, true) ~= nil,
            "state=" .. tostring(objStateStr))
          pcall(function() e:CleanupFaradayEvacEncounter() end)
          return "done"
        end
      }
    }
  end

  -- 12. johnny_pill_vanilla_spotcheck (destructive: empirically verifies H10 desk pills Johnny swap on S1_Act1_PreAfterlife)
  if name == "johnny_pill_vanilla_spotcheck" then
    return {
      {
        name = "teleport_h10_computer_desk_negative_check",
        run = function(ctx)
          local player = Game.GetPlayer()
          local tp = Game.GetTeleportationFacility()
          if not player or not tp then return "abort", "Player/TeleportationFacility unavailable" end
          tp:Teleport(player, Vector4.new(-1386.20, 1273.10, 123.07, 1.0), EulerAngles.new(0.0, 0.0, 90.0))
          return "done"
        end
      },
      waitTeleportArrivalStep(helpers, function() return -1386.20, 1273.10 end, 25.0, 25.0),
      waitDelayStep("settle_h10_computer_desk", 1.5, 15),
      {
        name = "verify_computer_desk_does_not_trigger_pills_and_move_to_counter",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          local player = Game.GetPlayer()
          local tp = Game.GetTeleportationFacility()
          if not e or not player or not tp then return "abort", "Missing EncounterSystem/Player/TP" end
          local okNeg, negDbg = pcall(function() return e:GetH10DeskPillsDebugState() end)
          local negStr = okNeg and tostring(negDbg) or ("err:" .. tostring(negDbg))
          addCheck(ctx, "h10_computer_desk_no_pills_hub",
            okNeg and string.find(negStr, "hubLive=false", 1, true) ~= nil,
            negStr)
          -- Stand directly in front of open kitchen counter right of chair / left of soda can & microwave facing North (+Y)
          tp:Teleport(player, Vector4.new(-1385.65, 1274.05, 123.07, 1.0), EulerAngles.new(0.0, 0.0, 0.0))
          return "done"
        end
      },
      waitTeleportArrivalStep(helpers, function() return -1385.65, 1274.05 end, 10.0, 15.0),
      {
        name = "wait_h10_desk_stream_and_pills",
        timeout = 12.0,
        run = function(ctx, elapsed)
          local e = helpers.getEncounterSystem()
          if not e then return "abort", "EncounterSystem unavailable" end
          local okP, pillsDbg = pcall(function() return e:GetH10DeskPillsDebugState() end)
          if not okP then return "abort", "GetH10DeskPillsDebugState error: " .. tostring(pillsDbg) end
          local pillsStr = tostring(pillsDbg)
          if elapsed >= 1.5 and string.find(pillsStr, "hubLive=true", 1, true) ~= nil then
            return "done"
          end
          return "wait", pillsStr
        end
      },
      {
        name = "lower_cam_for_pills_counter_shot",
        run = function(ctx)
          local player = Game.GetPlayer()
          if player then
            pcall(function()
              local cam = player:GetFPPCameraComponent()
              if cam then
                cam:SetLocalPosition(Vector4.new(0.0, 0.0, -0.45, 1.0))
              end
            end)
          end
          return "done"
        end
      },
      waitDelayStep("settle_pills_counter_cam", 0.25, 3),
      capturePhaseScreenshotStep(helpers, "johnny_pill_vanilla_spotcheck", "pills_counter"),
      {
        name = "restore_cam_after_pills_counter_shot",
        run = function(ctx)
          local player = Game.GetPlayer()
          if player then
            pcall(function()
              local cam = player:GetFPPCameraComponent()
              if cam then
                cam:SetLocalPosition(Vector4.new(0.0, 0.0, 0.0, 1.0))
              end
            end)
          end
          return "done"
        end
      },
      {
        name = "check_h10_pills_and_trigger_pseudo",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          if not e then return "abort", "EncounterSystem unavailable" end
          local okP, pillsDbg = pcall(function() return e:GetH10DeskPillsDebugState() end)
          local pillsStr = okP and tostring(pillsDbg) or ("err:" .. tostring(pillsDbg))
          addCheck(ctx, "h10_desk_pills_prompt_live",
            okP and string.find(pillsStr, "hubLive=true", 1, true) ~= nil,
            pillsStr)

          local okB, beforeDbg = pcall(function() return e:GetPlayabilityAndQuestSpotCheckState() end)
          local beforeStr = okB and tostring(beforeDbg) or ("err:" .. tostring(beforeDbg))
          ctx.data.beforeActiveNonJohnny = okB and tonumber(string.match(beforeStr, "activeNonJohnny=(%-?%d+)")) or -1
          addCheck(ctx, "h10_baseline_snapshot", okB, beforeStr)

          e:TriggerH10DeskPillsChoiceTest(1)
          return "done"
        end
      },
      waitDelayStep("settle_after_pseudo", 1.5, 18),
      preCleanupScreenshotStep(helpers, "johnny_pill_vanilla_spotcheck"),
      {
        name = "verify_pseudo_possessed_and_teleport_viktor",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          local player = Game.GetPlayer()
          local tp = Game.GetTeleportationFacility()
          if not e or not player or not tp then return "abort", "Missing EncounterSystem/Player/TP" end
          local okM, midDbg = pcall(function() return e:GetPlayabilityAndQuestSpotCheckState() end)
          local midStr = okM and tostring(midDbg) or ("err:" .. tostring(midDbg))
          local midNonJohnny = okM and tonumber(string.match(midStr, "activeNonJohnny=(%-?%d+)")) or -2
          addCheck(ctx, "pseudo_possessed_active",
            okM
            and string.find(midStr, "poss=1", 1, true) ~= nil
            and string.find(midStr, "Player_Puppet_Base", 1, true) ~= nil
            and string.find(midStr, "johnny_replacer", 1, true) == nil
            and string.find(midStr, "postSup=false", 1, true) ~= nil,
            midStr)
          -- Inside H10 apartment, vanilla safe-zone sets vehRestr=true & godInvuln=true (verified outdoors at Viktor's next).
          addCheck(ctx, "pseudo_zero_hardlocks_indoor",
            okM
            and string.find(midStr, "hubBlocked=false", 1, true) ~= nil
            and string.find(midStr, "noWeapons=false", 1, true) ~= nil
            and string.find(midStr, "noCombat=false", 1, true) ~= nil
            and string.find(midStr, "ftEnabled=true", 1, true) ~= nil
            and string.find(midStr, "phoneRestr=false", 1, true) ~= nil,
            midStr)
          addCheck(ctx, "pseudo_vanilla_quests_intact",
            okM and midNonJohnny == (ctx.data.beforeActiveNonJohnny or -1),
            string.format("before=%s mid=%s", tostring(ctx.data.beforeActiveNonJohnny), tostring(midNonJohnny)))

          tp:Teleport(player, Vector4.new(-1544.5, 1231.0, 11.65, 1.0), EulerAngles.new(0.0, 0.0, 0.0))
          return "done"
        end
      },
      waitTeleportArrivalStep(helpers, function() return -1544.5, 1231.0 end, 25.0, 25.0),
      {
        name = "wait_viktor_vendor_stream",
        timeout = 12.0,
        run = function(ctx, elapsed)
          local m = helpers.getMortalitySystem()
          if not m then return "abort", "MortalitySystem unavailable" end
          local okV, vendorObj = pcall(function() return m:GetSampleTrackedVendorPuppet() end)
          if okV and vendorObj ~= nil then
            return "done"
          end
          return "wait", "waiting_viktor_vendor"
        end
      },
      {
        name = "verify_viktor_while_possessed_and_restore_omega",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          local m = helpers.getMortalitySystem()
          if not e or not m then return "abort", "Missing EncounterSystem/MortalitySystem" end
          local okV, vikDbg = pcall(function() return e:GetPlayabilityAndQuestSpotCheckState() end)
          local vikStr = okV and tostring(vikDbg) or ("err:" .. tostring(vikDbg))
          local okVendor, vendorObj = pcall(function() return m:GetSampleTrackedVendorPuppet() end)
          -- Note: Viktor's Clinic interior is a vanilla safe-zone (godInvuln=true is vanilla).
          addCheck(ctx, "pseudo_persists_outdoor_and_vendor_accessible",
            okV
            and string.find(vikStr, "poss=1", 1, true) ~= nil
            and string.find(vikStr, "vehRestr=false", 1, true) ~= nil
            and string.find(vikStr, "hubBlocked=false", 1, true) ~= nil
            and string.find(vikStr, "noWeapons=false", 1, true) ~= nil
            and string.find(vikStr, "noCombat=false", 1, true) ~= nil
            and string.find(vikStr, "ftEnabled=true", 1, true) ~= nil
            and string.find(vikStr, "phoneRestr=false", 1, true) ~= nil
            and okVendor and vendorObj ~= nil,
            string.format("vendor=%s %s", tostring(vendorObj ~= nil), vikStr))

          e:TriggerH10DeskPillsChoiceTest(0)
          return "done"
        end
      },
      waitDelayStep("settle_after_omega", 0.5, 8),
      {
        name = "verify_omega_restored_v",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          if not e then return "abort", "EncounterSystem unavailable" end
          local okA, afterDbg = pcall(function() return e:GetPlayabilityAndQuestSpotCheckState() end)
          local afterStr = okA and tostring(afterDbg) or ("err:" .. tostring(afterDbg))
          addCheck(ctx, "omega_blocker_restores_v",
            okA and string.find(afterStr, "poss=0", 1, true) ~= nil,
            afterStr)
          return "done"
        end
      }
    }
  end

  -- 13. post_ending_playability_spotcheck (destructive: empirically verifies q204 opt-out playability on S5_Q204_Bus_Or_StevesDad)
  if name == "post_ending_playability_spotcheck" then
    return {
      {
        name = "snapshot_q204_and_trigger_optout",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          local fb = helpers.getFeedbackSystem()
          if not e or not fb then return "abort", "EncounterSystem/FeedbackSystem unavailable" end
          local okB, beforeDbg = pcall(function() return e:GetPlayabilityAndQuestSpotCheckState() end)
          local beforeStr = okB and tostring(beforeDbg) or ("err:" .. tostring(beforeDbg))
          addCheck(ctx, "q204_baseline_snapshot", okB, beforeStr)

          setFact("edgerunners_epilogue_freeroam_restored", 0)
          setFact("edgerunners_q204_opt_out", 1)
          fb:RestoreWorldAfterEndingOptOut()
          return "done"
        end
      },
      waitDelayStep("settle_q204_optout", 2.5, 25),
      preCleanupScreenshotStep(helpers, "post_ending_playability_spotcheck"),
      {
        name = "verify_q204_restored_and_teleport_steve",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          local player = Game.GetPlayer()
          local tp = Game.GetTeleportationFacility()
          if not e or not player or not tp then return "abort", "Missing EncounterSystem/Player/TP" end
          local okA, afterDbg = pcall(function() return e:GetPlayabilityAndQuestSpotCheckState() end)
          local afterStr = okA and tostring(afterDbg) or ("err:" .. tostring(afterDbg))
          local restored = getFact("edgerunners_epilogue_freeroam_restored")
          local cyber = getFact("q116_cyberspace_active")
          local airOff = getFact("air_traffic_off")
          local tier = okA and tonumber(string.match(afterStr, "tier=(%-?%d+)")) or 99
          local ammoHg = okA and tonumber(string.match(afterStr, "ammoHg=(%-?%d+)")) or -1
          local ammoRf = okA and tonumber(string.match(afterStr, "ammoRf=(%-?%d+)")) or -1
          local ammoSg = okA and tonumber(string.match(afterStr, "ammoSg=(%-?%d+)")) or -1
          local ammoSn = okA and tonumber(string.match(afterStr, "ammoSn=(%-?%d+)")) or -1

          addCheck(ctx, "post_q204_freeroam_and_johnny_preserved",
            okA
            and restored == 1
            and tier <= 2
            and string.find(afterStr, "poss=1", 1, true) ~= nil
            and string.find(afterStr, "postSup=true", 1, true) ~= nil
            and string.find(afterStr, "passengerAway=1", 1, true) ~= nil
            and string.find(afterStr, "tourCancelled=1", 1, true) ~= nil,
            string.format("restored=%d %s", restored, afterStr))

          addCheck(ctx, "post_q204_subsystems_unlocked",
            okA
            and string.find(afterStr, "hubBlocked=false", 1, true) ~= nil
            and string.find(afterStr, "noWeapons=false", 1, true) ~= nil
            and string.find(afterStr, "noCombat=false", 1, true) ~= nil
            and string.find(afterStr, "ftEnabled=true", 1, true) ~= nil
            and string.find(afterStr, "vehRestr=false", 1, true) ~= nil
            and string.find(afterStr, "phoneRestr=false", 1, true) ~= nil
            and cyber == 0
            and airOff == 0,
            string.format("cyber=%d airOff=%d %s", cyber, airOff, afterStr))

          addCheck(ctx, "post_q204_weapons_and_ammo_restored",
            okA
            and string.find(afterStr, "eqSlot0=true", 1, true) ~= nil
            and ammoHg >= 999
            and ammoRf >= 999
            and ammoSg >= 200
            and ammoSn >= 175,
            string.format("hg=%d rf=%d sg=%d sn=%d %s", ammoHg, ammoRf, ammoSg, ammoSn, afterStr))

          addCheck(ctx, "post_q204_tier_a_johnny_quests_cleaned",
            okA and string.find(afterStr, "activeTierAJohnny=0", 1, true) ~= nil,
            afterStr)

          tp:Teleport(player, Vector4.new(-2460.01, -2445.25, 16.79, 1.0), EulerAngles.new(0.0, 0.0, 0.0))
          return "done"
        end
      },
      waitTeleportArrivalStep(helpers, function() return -2460.01, -2445.25 end, 35.0, 25.0),
      waitDelayStep("settle_steve_stairs", 3.0, 30),
      {
        name = "verify_steve_and_teleport_viktor",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          local player = Game.GetPlayer()
          local tp = Game.GetTeleportationFacility()
          if not e or not player or not tp then return "abort", "Missing EncounterSystem/Player/TP" end
          local okS, stDbg = pcall(function() return e:GetPlayabilityAndQuestSpotCheckState() end)
          local stStr = okS and tostring(stDbg) or ("err:" .. tostring(stDbg))
          addCheck(ctx, "post_q204_steve_on_stairs",
            okS and string.find(stStr, "steveLive=true", 1, true) ~= nil,
            stStr)

          tp:Teleport(player, Vector4.new(-1544.5, 1231.0, 11.65, 1.0), EulerAngles.new(0.0, 0.0, 0.0))
          return "done"
        end
      },
      waitTeleportArrivalStep(helpers, function() return -1544.5, 1231.0 end, 25.0, 25.0),
      {
        name = "wait_q204_viktor_vendor_stream",
        timeout = 12.0,
        run = function(ctx, elapsed)
          local m = helpers.getMortalitySystem()
          if not m then return "abort", "MortalitySystem unavailable" end
          local okV, vendorObj = pcall(function() return m:GetSampleTrackedVendorPuppet() end)
          if okV and vendorObj ~= nil then
            return "done"
          end
          return "wait", "waiting_viktor_vendor"
        end
      },
      {
        name = "verify_viktor_and_teleport_h10",
        run = function(ctx)
          local m = helpers.getMortalitySystem()
          local player = Game.GetPlayer()
          local tp = Game.GetTeleportationFacility()
          if not m or not player or not tp then return "abort", "Missing MortalitySystem/Player/TP" end
          local okVendor, vendorObj = pcall(function() return m:GetSampleTrackedVendorPuppet() end)
          addCheck(ctx, "post_q204_viktor_vendor_accessible",
            okVendor and vendorObj ~= nil,
            "vendor=" .. tostring(vendorObj ~= nil))

          tp:Teleport(player, Vector4.new(-1385.65, 1274.05, 123.07, 1.0), EulerAngles.new(0.0, 0.0, 0.0))
          return "done"
        end
      },
      waitTeleportArrivalStep(helpers, function() return -1385.65, 1274.05 end, 25.0, 25.0),
      waitDelayStep("settle_q204_h10", 4.0, 40),
      {
        name = "verify_h10_pills_hidden_post_q204",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          if not e then return "abort", "EncounterSystem unavailable" end
          local okP, pillsDbg = pcall(function() return e:GetH10DeskPillsDebugState() end)
          local pillsStr = okP and tostring(pillsDbg) or ("err:" .. tostring(pillsDbg))
          addCheck(ctx, "post_q204_h10_pills_hidden",
            okP
            and string.find(pillsStr, "omegaVis=false", 1, true) ~= nil
            and string.find(pillsStr, "pseudoVis=false", 1, true) ~= nil
            and string.find(pillsStr, "hubLive=false", 1, true) ~= nil,
            pillsStr)
          return "done"
        end
      }
    }
  end

  -- 14. corpo_plaza_crowd_throttle (destructive: verifies reversible CrowdDensity throttling + ambient sweep + reload recovery on S3)
  if name == "corpo_plaza_crowd_throttle" then
    local function parseIntField(str, key)
      if type(str) ~= "string" then return nil end
      local m = string.match(str, key .. "=(%-?%d+)")
      if not m then return nil end
      return tonumber(m)
    end

    return {
      {
        name = "prepare_and_teleport_corpo_plaza",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          local st = helpers.getStateSystem()
          local player = Game.GetPlayer()
          local tp = Game.GetTeleportationFacility()
          if not e or not st or not player or not tp then
            return "abort", "EncounterSystem/StateSystem/Player/TeleportationFacility unavailable"
          end

          pcall(function() e:CleanupAllEncounters() end)
          pcall(function() st:RestoreCorpoPlazaCrowdDensity() end)
          setFact("edgerunners_snap_crowd_gfx", 0)
          setFact("edgerunners_snap_crowd_gmpl", 0)

          local okPre, preDbg = pcall(function() return e:GetCorpoPlazaTrafficDebugState() end)
          if not okPre then return "abort", "GetCorpoPlazaTrafficDebugState error: " .. tostring(preDbg) end
          local preStr = tostring(preDbg)
          local origGfx = parseIntField(preStr, "gfxIdx")
          local origGmpl = parseIntField(preStr, "gmplIdx")
          if not origGfx or not origGmpl or origGfx < 0 or origGmpl < 0 then
            return "abort", "CrowdDensity vars unavailable: " .. preStr
          end

          ctx.data.origGfx = origGfx
          ctx.data.origGmpl = origGmpl
          ctx.data.expectedOrigGfx = (origGfx == 0) and 2 or origGfx
          ctx.data.expectedOrigGmpl = (origGmpl == 0) and 2 or origGmpl
          if origGfx == 0 or origGmpl == 0 then
            pcall(function() st:SetCrowdDensityForTest(ctx.data.expectedOrigGfx, ctx.data.expectedOrigGmpl) end)
          end

          setFact("edgerunners_badlands_gauntlet_cleared", 1)
          setFact("edgerunners_corpo_plaza_resolved", 0)
          setFact("edgerunners_faraday_killed", 0)
          setFact("edgerunners_faraday_escaped", 0)
          setFact("edgerunners_faraday_evac_active", 0)
          setFact("edgerunners_faraday_evac_sec_left", 0)
          tp:Teleport(player, Vector4.new(-1564.0, 280.4, 10.0, 1.0), EulerAngles.new(0.0, 0.0, -145.0))
          return "done"
        end
      },
      waitTeleportArrivalStep(helpers, function() return -1564.0, 280.4 end, 25.0, 25.0),
      waitDelayStep("settle_corpo_plaza_stream", 2.5, 30),
      {
        name = "launch_corpo_plaza_for_throttle",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          if not e then return "abort", "EncounterSystem unavailable" end
          e:StartCorpoPlazaEncounter()
          return "done"
        end
      },
      {
        name = "wait_corpo_plaza_active_and_protected",
        timeout = 18.0,
        run = function(ctx, elapsed)
          local e = helpers.getEncounterSystem()
          if not e then return "abort", "EncounterSystem unavailable" end
          local okDbg, dbg = pcall(function() return e:GetCorpoPlazaTrafficDebugState() end)
          if not okDbg then return "abort", "GetCorpoPlazaTrafficDebugState error: " .. tostring(dbg) end
          local dbgStr = tostring(dbg)
          if hasAnchoredToken(dbgStr, "active=true")
             and hasAnchoredToken(dbgStr, "suvLive=true")
             and hasAnchoredToken(dbgStr, "avLive=true")
             and hasAnchoredToken(dbgStr, "faradayLive=true") then
            return "done"
          end
          return "wait", dbgStr
        end
      },
      waitDelayStep("wait_organic_traffic_sweeps", 3.5, 40),
      {
        name = "verify_active_throttle_and_protection",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          local c = helpers.getCastSystem()
          if not e or not c then return "abort", "EncounterSystem/CastSystem unavailable" end
          local okDbg, dbg = pcall(function() return e:GetCorpoPlazaTrafficDebugState() end)
          local dbgStr = okDbg and tostring(dbg) or ("err:" .. tostring(dbg))

          local gfxIdx = parseIntField(dbgStr, "gfxIdx") or -1
          local gmplIdx = parseIntField(dbgStr, "gmplIdx") or -1
          local snapGfx = parseIntField(dbgStr, "snapGfx") or -1
          local snapGmpl = parseIntField(dbgStr, "snapGmpl") or -1
          local sweeps = parseIntField(dbgStr, "sweeps") or 0
          local expSnapGfx = ctx.data.expectedOrigGfx + 1
          local expSnapGmpl = ctx.data.expectedOrigGmpl + 1

          addCheck(ctx, "corpo_plaza_crowd_density_throttled_to_low",
            okDbg
            and hasAnchoredToken(dbgStr, "active=true")
            and hasAnchoredToken(dbgStr, "throttled=true")
            and gfxIdx == 0
            and gmplIdx == 0
            and snapGfx == expSnapGfx
            and snapGmpl == expSnapGmpl,
            string.format("expSnap=(%d,%d) %s", expSnapGfx, expSnapGmpl, dbgStr))

          addCheck(ctx, "corpo_plaza_traffic_sweeps_executed",
            okDbg and sweeps >= 1,
            dbgStr)

          local okCast, castCount = pcall(function() return c:GetSpawnedCastCount() end)
          local castNum = okCast and tonumber(castCount) or 0
          addCheck(ctx, "corpo_plaza_protected_entities_intact",
            okDbg
            and hasAnchoredToken(dbgStr, "suvLive=true")
            and hasAnchoredToken(dbgStr, "avLive=true")
            and hasAnchoredToken(dbgStr, "faradayLive=true")
            and castNum >= 2,
            string.format("castCount=%d %s", castNum, dbgStr))

          local prevSys = helpers.getSystem("PreventionSystem")
          if not prevSys then
            addCheck(ctx, "zero_wanted_stars_after_sweep", false, "PreventionSystem unavailable")
          else
            local okH, hVal = pcall(function() return prevSys:GetHeatStageAsInt() end)
            addCheck(ctx, "zero_wanted_stars_after_sweep", okH and hVal == 0, "heat=" .. tostring(hVal))
          end
          return "done"
        end
      },
      preCleanupScreenshotStep(helpers, "corpo_plaza_crowd_throttle"),
      {
        name = "cleanup_and_verify_restore_and_reload_recovery",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          local st = helpers.getStateSystem()
          if not e or not st then return "abort", "EncounterSystem/StateSystem unavailable" end

          pcall(function() e:CleanupAllEncounters() end)
          local okPost, postDbg = pcall(function() return e:GetCorpoPlazaTrafficDebugState() end)
          local postStr = okPost and tostring(postDbg) or ("err:" .. tostring(postDbg))
          local postGfx = parseIntField(postStr, "gfxIdx") or -1
          local postGmpl = parseIntField(postStr, "gmplIdx") or -1
          local postSnapGfx = parseIntField(postStr, "snapGfx") or -1
          local postSnapGmpl = parseIntField(postStr, "snapGmpl") or -1

          addCheck(ctx, "crowd_density_restored_on_cleanup",
            okPost
            and hasAnchoredToken(postStr, "active=false")
            and hasAnchoredToken(postStr, "throttled=false")
            and postGfx == ctx.data.expectedOrigGfx
            and postGmpl == ctx.data.expectedOrigGmpl
            and postSnapGfx == 0
            and postSnapGmpl == 0,
            string.format("exp=(%d,%d) %s", ctx.data.expectedOrigGfx, ctx.data.expectedOrigGmpl, postStr))

          -- Simulate mid-fight save/reload leak while !active and verify RestoreCorpoPlazaCrowdDensity() heals it.
          pcall(function() st:SetCrowdDensityForTest(0, 0) end)
          setFact("edgerunners_snap_crowd_gfx", ctx.data.expectedOrigGfx + 1)
          setFact("edgerunners_snap_crowd_gmpl", ctx.data.expectedOrigGmpl + 1)
          pcall(function() st:RestoreCorpoPlazaCrowdDensity() end)

          local okHeal, healDbg = pcall(function() return e:GetCorpoPlazaTrafficDebugState() end)
          local healStr = okHeal and tostring(healDbg) or ("err:" .. tostring(healDbg))
          local healGfx = parseIntField(healStr, "gfxIdx") or -1
          local healGmpl = parseIntField(healStr, "gmplIdx") or -1
          local healSnapGfx = parseIntField(healStr, "snapGfx") or -1
          local healSnapGmpl = parseIntField(healStr, "snapGmpl") or -1

          addCheck(ctx, "mid_fight_reload_leak_recovered",
            okHeal
            and hasAnchoredToken(healStr, "throttled=false")
            and healGfx == ctx.data.expectedOrigGfx
            and healGmpl == ctx.data.expectedOrigGmpl
            and healSnapGfx == 0
            and healSnapGmpl == 0,
            string.format("exp=(%d,%d) %s", ctx.data.expectedOrigGfx, ctx.data.expectedOrigGmpl, healStr))

          -- Always restore the user's true original CrowdDensity indices in teardown.
          pcall(function() st:SetCrowdDensityForTest(ctx.data.origGfx, ctx.data.origGmpl) end)
          return "done"
        end
      }
    }
  end

  if name == "voice_pack_parity" then
    local expectedByPack = {
      FrenchVanilla = {
        choice = "Maybe we rent just one room?",
        slots = {
          { idx = 1,  key = "Edgerunners2076_VO_kiwi_001",    evt = "cp_bumpers_temp_sfx_music_start",    text = "Need a Plan B for a job coming up. Shard's got the drop details, gear for the prep." },
          { idx = 5,  key = "Edgerunners2076_VO_lucy_003",    evt = "mus_e3_gomorrah_club_01",            text = "Really? David's standing right there." },
          { idx = 6,  key = "Edgerunners2076_VO_lucy_004",    evt = "mus_e3_gomorrah_club_01_inside_cut", text = "Don't. Just leave me alone, V." },
          { idx = 9,  key = "Edgerunners2076_VO_rebecca_003", evt = "mus_custom_radio_ratatata",          text = "Are you fucking kidding me?" },
          { idx = 10, key = "Edgerunners2076_VO_ozob_001",    evt = "mus_custom_radio_user_friendly",     text = "Oh shit, oh shit, ohhh shit!" },
          { idx = 22, key = "Edgerunners2076_VO_ozob_013",    evt = "mus_Miles_Davis_Generique_1",        text = "Take care, V. And hey... Keep your nose to the ground!" },
          { idx = 23, key = "Edgerunners2076_VO_v_f_001",     evt = "mus_radio_init",                     text = "Maybe we rent just one room?" },
          { idx = 24, key = "Edgerunners2076_VO_v_m_001",     evt = "mus_radio_mute",                     text = "Maybe we rent just one room?" },
          { idx = 25, key = "Edgerunners2076_VO_david_001",   evt = "cp_bumpers_temp_sfx_music_stop", slot = "er2076_025", text = "Hey! Back off, choom\xE2\x80\x94you don't want any part of this!" },
          { idx = 32, key = "Edgerunners2076_VO_lucy_005",    evt = "cp_bumpers_temp_sfx_music_stop", slot = "er2076_032", text = "Wrong yard, merc. Walk away before I fry your optics." },
          { idx = 35, key = "Edgerunners2076_VO_kiwi_003",    evt = "cp_bumpers_temp_sfx_music_stop", slot = "er2076_035", text = "Should've checked the ICE, V. Nothing personal." },
          { idx = 39, key = "Edgerunners2076_VO_rebecca_004", evt = "cp_bumpers_temp_sfx_music_stop", slot = "er2076_039", text = "Yeah, that's what I thought! Don't follow me, psycho-hunter!" },
          { idx = 41, key = "Edgerunners2076_VO_maine_001",   evt = "cp_bumpers_temp_sfx_music_stop", slot = "er2076_041", text = "Dorio?! Where the hell are you\xE2\x80\x94stay back, kid, don't look at me!" },
          { idx = 43, key = "Edgerunners2076_VO_falco_001",   evt = "cp_bumpers_temp_sfx_music_stop", slot = "er2076_043", text = "Engine's hot\xE2\x80\x94pile in! I'll get the kids out to Sunset Motel." },
          { idx = 45, key = "Edgerunners2076_VO_faraday_001", evt = "cp_bumpers_temp_sfx_music_stop", slot = "er2076_045", text = "Trauma Team! Platinum priority\xE2\x80\x94get that AV down here NOW!" },
          { idx = 48, key = "Edgerunners2076_VO_smasher_001", evt = "cp_bumpers_temp_sfx_music_stop", slot = "er2076_048", text = "So insignificant, primitive." },
          { idx = 50, key = "Edgerunners2076_VO_ozob_014",    evt = "cp_bumpers_temp_sfx_music_stop", slot = "er2076_050", text = "You want blood?! Is that why you're here?!" },
          { idx = 51, key = "Edgerunners2076_VO_panam_001",   evt = "cp_bumpers_temp_sfx_music_stop", slot = "er2076_051", text = "To what's to come." },
          { idx = 53, key = "Edgerunners2076_VO_mitch_001",   evt = "cp_bumpers_temp_sfx_music_stop", slot = "er2076_053", text = "Things are about to get real ugly." },
          { idx = 55, key = "Edgerunners2076_VO_johnny_001",  evt = "cp_bumpers_temp_sfx_music_stop", slot = "er2076_055", text = "That's the slot. Let's make Alt at home." },
          { idx = 56, key = "Edgerunners2076_VO_steve_001",   evt = "cp_bumpers_temp_sfx_music_stop", slot = "er2076_056", text = "A real rockerboy \xE2\x80\x93 doubt that'll be me, ever." },
          { idx = 58, key = "Edgerunners2076_VO_v_f_002",     evt = "cp_bumpers_temp_sfx_music_stop", slot = "er2076_058", text = "Credchip was spiked with a virus. But don't worry, I wiped it." },
          { idx = 61, key = "Edgerunners2076_VO_v_m_003",     evt = "cp_bumpers_temp_sfx_music_stop", slot = "er2076_061", text = "All right, let's do this." }
        }
      },
      Chatterbox = {
        choice = "Wanna head to Room 102 with me?",
        slots = {
          { idx = 1,  key = "Edgerunners2076_VO_kiwi_001",    evt = "cp_bumpers_temp_sfx_music_start",    text = "Need a Plan B for a job coming up. Shard's got the drop details\xE2\x80\x94gear for the prep." },
          { idx = 5,  key = "Edgerunners2076_VO_lucy_003",    evt = "mus_e3_gomorrah_club_01",            text = "Really? David's standing right there." },
          { idx = 6,  key = "Edgerunners2076_VO_lucy_004",    evt = "mus_e3_gomorrah_club_01_inside_cut", text = "Don't. Just... leave me alone, V." },
          { idx = 9,  key = "Edgerunners2076_VO_rebecca_003", evt = "mus_custom_radio_ratatata",          text = "...Are you fucking kidding me?" },
          { idx = 10, key = "Edgerunners2076_VO_ozob_001",    evt = "mus_custom_radio_user_friendly",     text = "Whoa! Hey, V\xE2\x80\x94aw, damn it, my sandwich!" },
          { idx = 22, key = "Edgerunners2076_VO_ozob_013",    evt = "mus_Miles_Davis_Generique_1",        text = "Catch ya later, V. Don't go gettin' blown up without me." },
          { idx = 23, key = "Edgerunners2076_VO_v_f_001",     evt = "mus_radio_init",                     text = "Wanna head to Room 102 with me?" },
          { idx = 24, key = "Edgerunners2076_VO_v_m_001",     evt = "mus_radio_mute",                     text = "Wanna head to Room 102 with me?" },
          { idx = 25, key = "Edgerunners2076_VO_david_001",   evt = "cp_bumpers_temp_sfx_music_stop", slot = "er2076_025", text = "Hey! Back off, choom\xE2\x80\x94you don't want any part of this!" },
          { idx = 32, key = "Edgerunners2076_VO_lucy_005",    evt = "cp_bumpers_temp_sfx_music_stop", slot = "er2076_032", text = "Wrong yard, merc. Walk away before I fry your optics." },
          { idx = 35, key = "Edgerunners2076_VO_kiwi_003",    evt = "cp_bumpers_temp_sfx_music_stop", slot = "er2076_035", text = "Should've checked the ICE, V. Nothing personal." },
          { idx = 39, key = "Edgerunners2076_VO_rebecca_004", evt = "cp_bumpers_temp_sfx_music_stop", slot = "er2076_039", text = "Yeah, that's what I thought! Don't follow me, psycho-hunter!" },
          { idx = 41, key = "Edgerunners2076_VO_maine_001",   evt = "cp_bumpers_temp_sfx_music_stop", slot = "er2076_041", text = "Dorio?! Where the hell are you\xE2\x80\x94stay back, kid, don't look at me!" },
          { idx = 43, key = "Edgerunners2076_VO_falco_001",   evt = "cp_bumpers_temp_sfx_music_stop", slot = "er2076_043", text = "Engine's hot\xE2\x80\x94pile in! I'll get the kids out to Sunset Motel." },
          { idx = 45, key = "Edgerunners2076_VO_faraday_001", evt = "cp_bumpers_temp_sfx_music_stop", slot = "er2076_045", text = "Trauma Team! Platinum priority\xE2\x80\x94get that AV down here NOW!" },
          { idx = 48, key = "Edgerunners2076_VO_smasher_001", evt = "cp_bumpers_temp_sfx_music_stop", slot = "er2076_048", text = "That Militech hardware is wasted on you!" },
          { idx = 50, key = "Edgerunners2076_VO_ozob_014",    evt = "cp_bumpers_temp_sfx_music_stop", slot = "er2076_050", text = "MaxTac crashed our party, V?! Ha! Nobody ruins dinner night\xE2\x80\x94let's blow 'em back down the hall!" },
          { idx = 51, key = "Edgerunners2076_VO_panam_001",   evt = "cp_bumpers_temp_sfx_music_stop", slot = "er2076_051", text = "Finally made it, V! Grab a drink before Ozob drops the rest of his lunch." },
          { idx = 53, key = "Edgerunners2076_VO_mitch_001",   evt = "cp_bumpers_temp_sfx_music_stop", slot = "er2076_053", text = "MaxTac on the perimeter! Stay sharp, V\xE2\x80\x94we've got your six!" },
          { idx = 55, key = "Edgerunners2076_VO_johnny_001",  evt = "cp_bumpers_temp_sfx_music_stop", slot = "er2076_055", text = "Looks like we have summoned Alt." },
          { idx = 56, key = "Edgerunners2076_VO_steve_001",   evt = "cp_bumpers_temp_sfx_music_stop", slot = "er2076_056", text = "Thought you were gone for good... why'd you even come back?" },
          { idx = 58, key = "Edgerunners2076_VO_v_f_002",     evt = "cp_bumpers_temp_sfx_music_stop", slot = "er2076_058", text = "Nice try. This shard's loaded with spiked ICE\xE2\x80\x94got a cleaner drop?" },
          { idx = 61, key = "Edgerunners2076_VO_v_m_003",     evt = "cp_bumpers_temp_sfx_music_stop", slot = "er2076_061", text = "Alright, hand it over. Better hope this pays off." }
        }
      }
    }

    return {
      {
        name = "detect_active_voice_pack",
        run = function(ctx)
          local fb = helpers.getFeedbackSystem()
          if not fb then return "abort", "EdgerunnersFeedbackSystem unavailable" end
          local okId, packId = pcall(function() return fb:GetActiveVoicePackId() end)
          local pid = okId and tostring(packId) or ""
          local spec = expectedByPack[pid]
          ctx.data.packId = pid
          ctx.data.spec = spec
          ctx.data.slotCursor = 1
          ctx.data.slotFired = false
          ctx.data.slotStartTime = 0.0
          ctx.data.lastCount = 0

          addCheck(ctx, "active_voice_pack_detected",
            okId and spec ~= nil,
            "pack_id=" .. pid)

          local okCh, chTxt = pcall(function() return fb:GetMotelFlirtChoiceText() end)
          local chStr = okCh and tostring(chTxt) or ""
          addCheck(ctx, "motel_flirt_choice_loc_parity",
            okCh and spec ~= nil and chStr == spec.choice,
            string.format("actual=%q expected=%q", chStr, spec and spec.choice or ""))
          return "done"
        end
      },
      {
        name = "play_and_verify_representative_voice_slots",
        timeout = 45.0,
        run = function(ctx, elapsed)
          local fb = helpers.getFeedbackSystem()
          if not fb then return "abort", "EdgerunnersFeedbackSystem unavailable" end
          local spec = ctx.data.spec
          if not spec then return "done" end

          local cursor = ctx.data.slotCursor
          if cursor > #spec.slots then
            return "done"
          end

          local item = spec.slots[cursor]
          if not ctx.data.slotFired then
            local okDbg0, dbg0 = pcall(function() return fb:GetLastVoiceDebugState() end)
            ctx.data.prevCount = (okDbg0 and parseIntField(tostring(dbg0), "count")) or 0
            pcall(function() fb:DevPlayVoiceSlot(item.idx) end)
            ctx.data.slotFired = true
            ctx.data.slotStartTime = elapsed
            return "wait", "voice_slot_" .. tostring(item.idx)
          end

          if (elapsed - ctx.data.slotStartTime) < 0.35 then
            return "wait", "voice_slot_settle_" .. tostring(item.idx)
          end

          local okDbg, dbg = pcall(function() return fb:GetLastVoiceDebugState() end)
          local dbgStr = okDbg and tostring(dbg) or ("err:" .. tostring(dbg))
          local curCount = parseIntField(dbgStr, "count") or 0
          local expectedTextToken = "text=" .. item.text
          local textOk = string.find(dbgStr, expectedTextToken, 1, true) ~= nil
          local slotOk = (item.slot == nil) or hasAnchoredToken(dbgStr, "slot=" .. item.slot)

          addCheck(ctx, "voice_slot_" .. tostring(item.idx) .. "_parity",
            okDbg
            and curCount == (ctx.data.prevCount + 1)
            and hasAnchoredToken(dbgStr, "key=" .. item.key)
            and hasAnchoredToken(dbgStr, "evt=" .. item.evt)
            and slotOk
            and hasAnchoredToken(dbgStr, "subMounted=true")
            and textOk,
            dbgStr)

          ctx.data.slotCursor = cursor + 1
          ctx.data.slotFired = false
          if ctx.data.slotCursor > #spec.slots then
            return "done"
          end
          return "wait", "voice_slot_next"
        end
      },
      preCleanupScreenshotStep(helpers, "voice_pack_parity"),
      {
        name = "cleanup_voice_pack_parity",
        run = function(ctx)
          local fb = helpers.getFeedbackSystem()
          if fb then
            pcall(function() fb:StopActiveVoiceLine() end)
            pcall(function() fb:ClearSubtitle() end)
          end
          return "done"
        end
      }
    }
  end

  -- Shared helper for single-character outdoor sunlit visual spot checks (Rebecca, Kiwi, Lucy)
  local function framePlayerFacingNpc(npc, dist)
    local player = Game.GetPlayer()
    local tp = Game.GetTeleportationFacility()
    if not player or not tp or not npc then return false end
    local nPos = npc:GetWorldPosition()
    local nFwd = npc:GetWorldForward()
    local fx = nFwd.x
    local fy = nFwd.y
    local flen = math.sqrt(fx * fx + fy * fy)
    if flen < 0.001 then
      fx, fy = 0.0, 1.0
    else
      fx, fy = fx / flen, fy / flen
    end
    local camX = nPos.x + fx * dist
    local camY = nPos.y + fy * dist
    local dx = nPos.x - camX
    local dy = nPos.y - camY
    local atan2 = math.atan2 or math.atan
    local yawDeg = math.deg(atan2(-dx, dy))
    tp:Teleport(player, Vector4.new(camX, camY, nPos.z, 1.0), EulerAngles.new(0.0, 0.0, yawDeg))
    pcall(function()
      local cam = player:GetFPPCameraComponent()
      if cam then
        cam:SetLocalOrientation(Quaternion.new(0.0, 0.0, 0.0, 1.0))
      end
    end)
    return true
  end

  local function framePlayerLookingDownAtNpc(npc, dist, pitchDeg)
    local player = Game.GetPlayer()
    local tp = Game.GetTeleportationFacility()
    if not player or not tp or not npc then return false end
    local nPos = npc:GetWorldPosition()
    local pPos = player:GetWorldPosition()
    local vx = pPos.x - nPos.x
    local vy = pPos.y - nPos.y
    local vlen = math.sqrt(vx * vx + vy * vy)
    if vlen < 0.05 then
      vx, vy = 0.0, 1.0
    else
      vx, vy = vx / vlen, vy / vlen
    end
    local camX = nPos.x + vx * dist
    local camY = nPos.y + vy * dist
    local dx = nPos.x - camX
    local dy = nPos.y - camY
    local atan2 = math.atan2 or math.atan
    local yawDeg = math.deg(atan2(-dx, dy))
    tp:Teleport(player, Vector4.new(camX, camY, nPos.z, 1.0), EulerAngles.new(0.0, 0.0, yawDeg))
    pcall(function()
      local cam = player:GetFPPCameraComponent()
      if cam then
        local q = EulerAngles.new(0.0, pitchDeg or -26.0, 0.0):ToQuat()
        cam:SetLocalOrientation(q)
      end
    end)
    return true
  end

  local function framePlayerBehindNpc(npc, dist)
    local player = Game.GetPlayer()
    local tp = Game.GetTeleportationFacility()
    if not player or not tp or not npc then return false end
    local nPos = npc:GetWorldPosition()
    local nFwd = npc:GetWorldForward()
    local fx = nFwd.x
    local fy = nFwd.y
    local flen = math.sqrt(fx * fx + fy * fy)
    if flen < 0.001 then
      fx, fy = 0.0, 1.0
    else
      fx, fy = fx / flen, fy / flen
    end
    local behindX = nPos.x - fx * dist
    local behindY = nPos.y - fy * dist
    local atan2 = math.atan2 or math.atan
    local yawDeg = math.deg(atan2(-fx, fy))
    tp:Teleport(player, Vector4.new(behindX, behindY, nPos.z, 1.0), EulerAngles.new(0.0, 0.0, yawDeg))
    pcall(function()
      local cam = player:GetFPPCameraComponent()
      if cam then
        cam:SetLocalOrientation(Quaternion.new(0.0, 0.0, 0.0, 1.0))
      end
    end)
    return true
  end

  local function buildCastVisualScenario(scenarioName, roleIdx, expectedApp, spawnMethodName, puppetGetterName, frameDist, extraCheckFn, cleanupFn)
    -- Open sunlit Sunset Motel courtyard (flat ground, clean backdrop, zero indoor ceiling clutter)
    local stageX, stageY, stageZ = 1628.26, -775.43, 49.98
    return {
      {
        name = "prepare_sunlit_stage",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          local c = helpers.getCastSystem()
          local player = Game.GetPlayer()
          local tp = Game.GetTeleportationFacility()
          if not e or not c or not player or not tp then
            return "abort", "EncounterSystem/CastSystem/Player/TeleportationFacility unavailable"
          end
          pcall(function() e:CleanupAllEncounters() end)
          pcall(function() c:DespawnAllCast() end)
          pcall(function() Game.GetTimeSystem():SetGameTimeByHMS(13, 0, 0) end)
          if extraCheckFn then
            extraCheckFn(ctx)
          end
          tp:Teleport(player, Vector4.new(stageX, stageY, stageZ, 1.0), EulerAngles.new(0.0, 0.0, 0.0))
          return "done"
        end
      },
      waitTeleportArrivalStep(helpers, function() return stageX, stageY end, 25.0, 25.0),
      waitDelayStep("settle_sunlit_stream", 1.5, 15),
      {
        name = "spawn_visual_target",
        run = function(ctx)
          local c = helpers.getCastSystem()
          if not c then return "abort", "CastSystem unavailable" end
          local okSp, spErr = pcall(function() c[spawnMethodName](c) end)
          if not okSp then return "abort", spawnMethodName .. " error: " .. tostring(spErr) end
          return "done"
        end
      },
      {
        name = "wait_visual_target_appearance",
        timeout = 15.0,
        run = function(ctx, elapsed)
          local c = helpers.getCastSystem()
          if not c then return "abort", "CastSystem unavailable" end
          local okDbg, dbg = pcall(function() return c:GetCastVisualDebugState(roleIdx) end)
          local dbgStr = okDbg and tostring(dbg) or ("err:" .. tostring(dbg))
          ctx.data.lastDbg = dbgStr
          if okDbg and elapsed >= 1.5
            and hasAnchoredToken(dbgStr, "live=true")
            and hasAnchoredToken(dbgStr, "app=" .. expectedApp) then
            addCheck(ctx, scenarioName .. "_appearance", true, dbgStr)
            return "done"
          end
          if elapsed >= 14.0 then
            addCheck(ctx, scenarioName .. "_appearance", false, dbgStr)
            return "done"
          end
          return "wait", dbgStr
        end
      },
      {
        name = "frame_visual_target",
        run = function(ctx)
          local c = helpers.getCastSystem()
          if not c then return "abort", "CastSystem unavailable" end
          local okNpc, npc = pcall(function() return c[puppetGetterName](c) end)
          if okNpc and npc then
            framePlayerFacingNpc(npc, frameDist)
          end
          return "done"
        end
      },
      waitDelayStep("settle_visual_frame", 1.2, 12),
      preCleanupScreenshotStep(helpers, scenarioName),
      {
        name = "frame_visual_target_back",
        run = function(ctx)
          if scenarioName ~= "char_visual_kiwi" then
            return "done"
          end
          local c = helpers.getCastSystem()
          if not c then return "done" end
          local okNpc, npc = pcall(function() return c[puppetGetterName](c) end)
          if okNpc and npc then
            framePlayerBehindNpc(npc, 3.0)
          end
          return "done"
        end
      },
      waitDelayStep("settle_visual_back_frame", 0.8, 8),
      (scenarioName == "char_visual_kiwi") and capturePhaseScreenshotStep(helpers, scenarioName, "back") or {
        name = "skip_visual_back_non_kiwi",
        run = function() return "done" end
      },
      {
        name = "cleanup_visual_target",
        run = function(ctx)
          if cleanupFn then
            pcall(function() cleanupFn(ctx) end)
          end
          local c = helpers.getCastSystem()
          if c then pcall(function() c:DespawnAllCast() end) end
          return "done"
        end
      }
    }
  end

  -- 16. char_visual_rebecca (destructive: sunlit outdoor visual check on S1)
  if name == "char_visual_rebecca" then
    return buildCastVisualScenario("char_visual_rebecca", 3, "rebecca_edgerunner", "SpawnRebecca", "GetLiveRebeccaPuppet", 1.95, nil)
  end

  -- 17. char_visual_kiwi (destructive: sunlit outdoor visual check on S1)
  if name == "char_visual_kiwi" then
    return buildCastVisualScenario("char_visual_kiwi", 2, "kiwi_edgerunner", "SpawnKiwi", "GetLiveKiwiPuppet", 2.95, nil)
  end

  -- 18. char_visual_lucy (destructive: sunlit outdoor Netrunner suit visual check on S1)
  if name == "char_visual_lucy" then
    return buildCastVisualScenario("char_visual_lucy", 1, "lucy_netrunner", "SpawnLucy", "GetLiveLucyPuppet", 2.15, function(ctx)
      local e = helpers.getEncounterSystem()
      local st = helpers.getStateSystem()
      if not e or not st then
        addCheck(ctx, "lucy_netrunner_enabled", false, "EncounterSystem/StateSystem unavailable")
        return
      end
      local okHood, hoodVal = pcall(function() return e:IsLucyHoodieEncounterActive() end)
      local okNr, nrVal = pcall(function() return st:ShouldLucyWearNetrunnerSuit() end)
      addCheck(ctx, "lucy_netrunner_enabled",
        okHood and hoodVal == false and okNr and nrVal == true,
        string.format("hoodieEnc=%s ShouldLucyWearNetrunnerSuit=%s", tostring(hoodVal), tostring(nrVal)))
    end, nil)
  end

  -- 18b. char_visual_lucy_hoodie (destructive: sunlit outdoor Nightrun hoodie visual check on S1)
  if name == "char_visual_lucy_hoodie" then
    return buildCastVisualScenario("char_visual_lucy_hoodie", 1, "lucy_edgerunner", "SpawnLucy", "GetLiveLucyPuppet", 2.15, function(ctx)
      local e = helpers.getEncounterSystem()
      local st = helpers.getStateSystem()
      if not e or not st then
        addCheck(ctx, "lucy_hoodie_routing_enabled", false, "EncounterSystem/StateSystem unavailable")
        return
      end
      pcall(function() e:DevSetForceLucyHoodie(true) end)
      local okHood, hoodVal = pcall(function() return e:IsLucyHoodieEncounterActive() end)
      local okNr, nrVal = pcall(function() return st:ShouldLucyWearNetrunnerSuit() end)
      addCheck(ctx, "lucy_hoodie_routing_enabled",
        okHood and hoodVal == true and okNr and nrVal == false,
        string.format("hoodieEnc=%s ShouldLucyWearNetrunnerSuit=%s", tostring(hoodVal), tostring(nrVal)))
    end, function(ctx)
      local e = helpers.getEncounterSystem()
      if e then pcall(function() e:DevSetForceLucyHoodie(false) end) end
    end)
  end

  -- 19. char_visual_david_cybskel (destructive: pre-fight gate + Corpo Plaza Cyberskeleton v7 visual check on S3)
  if name == "char_visual_david_cybskel" then
    return {
      {
        name = "check_david_pre_fight_gating",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          local c = helpers.getCastSystem()
          local st = helpers.getStateSystem()
          if not e or not c or not st then
            return "abort", "EncounterSystem/CastSystem/StateSystem unavailable"
          end
          pcall(function() e:CleanupAllEncounters() end)
          pcall(function() c:DespawnAllCast() end)
          pcall(function() Game.GetTimeSystem():SetGameTimeByHMS(13, 0, 0) end)

          local okExo, exoVal = pcall(function() return st:ShouldDavidWearExoCyberskeleton() end)
          local okFull, fullVal = pcall(function() return st:ShouldDavidWearFullCyberskeleton() end)
          addCheck(ctx, "david_cybskel_disabled_outside_corpo_plaza",
            okExo and exoVal == false and okFull and fullVal == false,
            string.format("exo=%s full=%s", tostring(exoVal), tostring(fullVal)))

          c:SpawnDavid()
          return "done"
        end
      },
      {
        name = "wait_pre_fight_david_martinez",
        timeout = 15.0,
        run = function(ctx, elapsed)
          local c = helpers.getCastSystem()
          if not c then return "abort", "CastSystem unavailable" end
          local okDbg, dbg = pcall(function() return c:GetCastVisualDebugState(0) end)
          local dbgStr = okDbg and tostring(dbg) or ("err:" .. tostring(dbg))
          if okDbg and elapsed >= 1.5
            and hasAnchoredToken(dbgStr, "live=true")
            and hasAnchoredToken(dbgStr, "app=david_martinez") then
            addCheck(ctx, "david_pre_fight_wears_martinez_jacket", true, dbgStr)
            pcall(function() c:DespawnAllCast() end)
            return "done"
          end
          if elapsed >= 14.0 then
            addCheck(ctx, "david_pre_fight_wears_martinez_jacket", false, dbgStr)
            pcall(function() c:DespawnAllCast() end)
            return "done"
          end
          return "wait", dbgStr
        end
      },
      {
        name = "teleport_corpo_plaza_for_cybskel",
        run = function(ctx)
          local player = Game.GetPlayer()
          local tp = Game.GetTeleportationFacility()
          if not player or not tp then return "abort", "Player/TeleportationFacility unavailable" end
          setFact("edgerunners_badlands_gauntlet_cleared", 1)
          setFact("edgerunners_corpo_plaza_resolved", 0)
          setFact("edgerunners_smasher_defeated", 0)
          setFact("edgerunners_david_dead", 0)
          pcall(function() Game.GetTimeSystem():SetGameTimeByHMS(13, 0, 0) end)
          tp:Teleport(player, Vector4.new(-1564.0, 280.4, 10.0, 1.0), EulerAngles.new(0.0, 0.0, -145.0))
          return "done"
        end
      },
      waitTeleportArrivalStep(helpers, function() return -1564.0, 280.4 end, 25.0, 25.0),
      waitDelayStep("settle_corpo_plaza_cybskel_stream", 2.0, 20),
      {
        name = "launch_corpo_plaza_cybskel",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          if not e then return "abort", "EncounterSystem unavailable" end
          if not e:IsCorpoPlazaActive() then
            e:StartCorpoPlazaEncounter()
          end
          return "done"
        end
      },
      {
        name = "wait_david_cybskel_full_and_frame",
        timeout = 20.0,
        run = function(ctx, elapsed)
          local e = helpers.getEncounterSystem()
          local c = helpers.getCastSystem()
          local st = helpers.getStateSystem()
          if not e or not c or not st then return "abort", "Missing systems" end
          local okAct, active = pcall(function() return e:IsCorpoPlazaActive() end)
          local okDbg, dbg = pcall(function() return c:GetCastVisualDebugState(0) end)
          local dbgStr = okDbg and tostring(dbg) or ("err:" .. tostring(dbg))

          if okAct and active == true and okDbg
            and hasAnchoredToken(dbgStr, "live=true")
            and hasAnchoredToken(dbgStr, "app=david_cyberskeleton_full")
            and hasAnchoredToken(dbgStr, "thrusters=4/4") then
            local okFull, fullVal = pcall(function() return st:ShouldDavidWearFullCyberskeleton() end)
            addCheck(ctx, "david_corpo_plaza_cybskel_full_active",
              okFull and fullVal == true,
              string.format("active=%s full=%s %s", tostring(active), tostring(fullVal), dbgStr))

            -- Keep Smasher alive (so m_corpoPlazaActive stays true) but move him 55m away & pacify him for an unobstructed David close-up
            local okSm, smasher = pcall(function() return c:GetLiveSmasherPuppet() end)
            if okSm and smasher then
              pcall(function()
                local sp = smasher:GetWorldPosition()
                Game.GetTeleportationFacility():Teleport(smasher, Vector4.new(sp.x + 55.0, sp.y + 55.0, sp.z, 1.0), EulerAngles.new(0.0, 0.0, 0.0))
                local ses = Game.GetStatusEffectSystem()
                if ses then
                  ses:ApplyStatusEffect(smasher:GetEntityID(), TweakDBID.new("GameplayRestriction.NoCombat"))
                  ses:ApplyStatusEffect(smasher:GetEntityID(), TweakDBID.new("GameplayRestriction.NoMovement"))
                end
              end)
            end

            local okDav, david = pcall(function() return c:GetLiveDavidPuppet() end)
            if okDav and david then
              framePlayerFacingNpc(david, 3.8)
            end
            return "done"
          end
          if elapsed >= 19.0 then
            addCheck(ctx, "david_corpo_plaza_cybskel_full_active", false, string.format("active=%s %s", tostring(active), dbgStr))
            return "done"
          end
          return "wait", string.format("active=%s %s", tostring(active), dbgStr)
        end
      },
      waitDelayStep("settle_david_cybskel_frame", 0.9, 9),
      preCleanupScreenshotStep(helpers, "char_visual_david_cybskel"),
      {
        name = "cleanup_corpo_plaza_cybskel",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          local c = helpers.getCastSystem()
          if e then pcall(function() e:CleanupAllEncounters() end) end
          if c then pcall(function() c:DespawnAllCast() end) end
          return "done"
        end
      }
    }
  end

  -- Shared helper for Move -> Real Stealth Takedown -> Ragdoll scenarios (Rebecca, Kiwi, Lucy)
  local function buildCastAnimScenario(scenarioName, roleIdx, expectedApp, spawnMethodName, puppetGetterName, extraCheckFn, cleanupFn)
    local stageX, stageY, stageZ = 1628.26, -775.43, 49.98
    return {
      {
        name = "prepare_anim_sunlit_stage",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          local c = helpers.getCastSystem()
          local player = Game.GetPlayer()
          local tp = Game.GetTeleportationFacility()
          if not e or not c or not player or not tp then
            return "abort", "EncounterSystem/CastSystem/Player/TeleportationFacility unavailable"
          end
          pcall(function() e:CleanupAllEncounters() end)
          pcall(function() c:DespawnAllCast() end)
          pcall(function() Game.GetTimeSystem():SetGameTimeByHMS(13, 0, 0) end)
          if extraCheckFn then
            extraCheckFn(ctx)
          end
          tp:Teleport(player, Vector4.new(stageX, stageY, stageZ, 1.0), EulerAngles.new(0.0, 0.0, 0.0))
          return "done"
        end
      },
      waitTeleportArrivalStep(helpers, function() return stageX, stageY end, 25.0, 25.0),
      waitDelayStep("settle_anim_stream", 1.5, 15),
      {
        name = "spawn_anim_target",
        run = function(ctx)
          local c = helpers.getCastSystem()
          if not c then return "abort", "CastSystem unavailable" end
          local okSp, spErr = pcall(function() c[spawnMethodName](c) end)
          if not okSp then return "abort", spawnMethodName .. " error: " .. tostring(spErr) end
          return "done"
        end
      },
      {
        name = "wait_anim_target_ready",
        timeout = 15.0,
        run = function(ctx, elapsed)
          local c = helpers.getCastSystem()
          if not c then return "abort", "CastSystem unavailable" end
          local okDbg, dbg = pcall(function() return c:GetCastVisualDebugState(roleIdx) end)
          local dbgStr = okDbg and tostring(dbg) or ("err:" .. tostring(dbg))
          if okDbg and elapsed >= 1.5
            and hasAnchoredToken(dbgStr, "live=true")
            and hasAnchoredToken(dbgStr, "app=" .. expectedApp) then
            local okNpc, npc = pcall(function() return c[puppetGetterName](c) end)
            if okNpc and npc then
              ctx.data.targetNpc = npc
              local p = npc:GetWorldPosition()
              ctx.data.moveStartX = p.x
              ctx.data.moveStartY = p.y
              ctx.data.moveStartZ = p.z
              addCheck(ctx, scenarioName .. "_spawn_app", true, dbgStr)
              return "done"
            end
          end
          if elapsed >= 14.0 then
            addCheck(ctx, scenarioName .. "_spawn_app", false, dbgStr)
            return "abort", "Target failed to spawn with expected appearance: " .. dbgStr
          end
          return "wait", dbgStr
        end
      },
      {
        name = "command_target_move",
        run = function(ctx)
          local c = helpers.getCastSystem()
          local npc = ctx.data.targetNpc
          if not c or not npc then return "abort", "Missing CastSystem/targetNpc" end
          local destX = ctx.data.moveStartX + 9.0
          local destY = ctx.data.moveStartY + 4.0
          local destZ = ctx.data.moveStartZ
          local okCmd, sent = pcall(function() return c:DevCommandCastMove(npc, destX, destY, destZ, false) end)
          if not okCmd or not sent then
            addCheck(ctx, scenarioName .. "_move_command", false, "DevCommandCastMove=" .. tostring(sent))
            return "abort", "DevCommandCastMove failed"
          end
          return "done"
        end
      },
      {
        name = "wait_mid_stride_and_frame",
        timeout = 6.0,
        run = function(ctx, elapsed)
          local npc = ctx.data.targetNpc
          if not npc then return "abort", "Missing targetNpc" end
          local p = npc:GetWorldPosition()
          local dx = p.x - ctx.data.moveStartX
          local dy = p.y - ctx.data.moveStartY
          local dist = math.sqrt(dx * dx + dy * dy)
          ctx.data.lastMoveDist = dist
          if (elapsed >= 1.1 and dist >= 2.0) or elapsed >= 4.5 then
            addCheck(ctx, scenarioName .. "_moved_locomotion", dist >= 2.0, string.format("distMoved=%.2fm elapsed=%.2fs", dist, elapsed))
            framePlayerFacingNpc(npc, 3.0)
            return "done"
          end
          return "wait", string.format("moving dist=%.2fm", dist)
        end
      },
      waitDelayStep("settle_move_frame", 0.12, 3),
      {
        name = "reframe_move_centered_before_capture",
        run = function(ctx)
          local npc = ctx.data.targetNpc
          if npc then
            framePlayerFacingNpc(npc, 3.0)
          end
          return "done"
        end
      },
      waitDelayStep("settle_move_reframe", 0.08, 2),
      capturePhaseScreenshotStep(helpers, scenarioName, "move"),
      {
        name = "position_behind_and_calm_for_takedown",
        run = function(ctx)
          local c = helpers.getCastSystem()
          local npc = ctx.data.targetNpc
          if not c or not npc then return "abort", "Missing CastSystem/targetNpc" end
          pcall(function() c:DevCancelCastMove(npc) end)
          framePlayerBehindNpc(npc, 1.05)
          return "done"
        end
      },
      waitDelayStep("settle_behind_target", 0.45, 5),
      {
        name = "trigger_stealth_grapple",
        run = function(ctx)
          local c = helpers.getCastSystem()
          local npc = ctx.data.targetNpc
          if not c or not npc then return "abort", "Missing CastSystem/targetNpc" end
          framePlayerBehindNpc(npc, 1.05)
          local okT, started = pcall(function() return c:DevTriggerStealthTakedown(npc, false) end)
          if not okT or not started then
            addCheck(ctx, scenarioName .. "_grapple_engaged", false, "DevTriggerStealthTakedown(grapple)=" .. tostring(started))
            return "abort", "DevTriggerStealthTakedown(grapple) failed"
          end
          return "done"
        end
      },
      {
        name = "wait_grapple_workspot_active",
        timeout = 7.0,
        run = function(ctx, elapsed)
          local c = helpers.getCastSystem()
          local npc = ctx.data.targetNpc
          if not c or not npc then return "abort", "Missing CastSystem/targetNpc" end
          local okSt, dbg = pcall(function() return c:GetCastAnimDebugState(npc) end)
          local dbgStr = okSt and tostring(dbg) or ("err:" .. tostring(dbg))
          if okSt
            and hasAnchoredToken(dbgStr, "inWorkspot=true")
            and hasAnchoredToken(dbgStr, "psmTakedown=2") then
            addCheck(ctx, scenarioName .. "_grapple_engaged", true, dbgStr)
            return "done"
          end
          if elapsed >= 6.0 then
            addCheck(ctx, scenarioName .. "_grapple_engaged", false, dbgStr)
            return "abort", "Stealth grapple did not engage workspot/PSM: " .. dbgStr
          end
          return "wait", dbgStr
        end
      },
      waitDelayStep("settle_grapple_frame", 0.35, 4),
      capturePhaseScreenshotStep(helpers, scenarioName, "takedown"),
      {
        name = "trigger_lethal_takedown_finish",
        run = function(ctx)
          local c = helpers.getCastSystem()
          local npc = ctx.data.targetNpc
          if not c or not npc then return "abort", "Missing CastSystem/targetNpc" end
          local okF, finished = pcall(function() return c:DevTriggerStealthTakedown(npc, true) end)
          if not okF or not finished then
            addCheck(ctx, scenarioName .. "_takedown_lethal_kill", false, "DevTriggerStealthTakedown(kill)=" .. tostring(finished))
            return "abort", "DevTriggerStealthTakedown(kill) failed"
          end
          return "done"
        end
      },
      {
        name = "wait_takedown_kill_and_exit",
        timeout = 10.0,
        run = function(ctx, elapsed)
          local c = helpers.getCastSystem()
          local npc = ctx.data.targetNpc
          if not c or not npc then return "abort", "Missing CastSystem/targetNpc" end
          local okSt, dbg = pcall(function() return c:GetCastAnimDebugState(npc) end)
          local dbgStr = okSt and tostring(dbg) or ("err:" .. tostring(dbg))
          if okSt
            and hasAnchoredToken(dbgStr, "dead=true")
            and hasAnchoredToken(dbgStr, "psmTakedown=0") then
            addCheck(ctx, scenarioName .. "_takedown_lethal_kill", true, dbgStr)
            return "done"
          end
          if elapsed >= 9.0 then
            addCheck(ctx, scenarioName .. "_takedown_lethal_kill", false, dbgStr)
            return "abort", "Lethal takedown did not complete kill: " .. dbgStr
          end
          return "wait", dbgStr
        end
      },
      waitDelayStep("settle_post_takedown_ragdoll", 1.5, 15),
      {
        name = "frame_ground_ragdoll",
        run = function(ctx)
          local npc = ctx.data.targetNpc
          if npc then
            framePlayerLookingDownAtNpc(npc, 2.1, -26.0)
          end
          return "done"
        end
      },
      waitDelayStep("settle_ragdoll_camera", 0.7, 7),
      capturePhaseScreenshotStep(helpers, scenarioName, "ragdoll"),
      {
        name = "cleanup_anim_target",
        run = function(ctx)
          if cleanupFn then
            pcall(function() cleanupFn(ctx) end)
          end
          local c = helpers.getCastSystem()
          if c then pcall(function() c:DespawnAllCast() end) end
          return "done"
        end
      }
    }
  end

  -- 20. char_anim_rebecca (destructive: Move -> Real Stealth Takedown -> Ground Ragdoll on S1)
  if name == "char_anim_rebecca" then
    return buildCastAnimScenario("char_anim_rebecca", 3, "rebecca_edgerunner", "SpawnRebecca", "GetLiveRebeccaPuppet")
  end

  -- 21. char_anim_kiwi (destructive: Move -> Real Stealth Takedown -> Ground Ragdoll on S1)
  if name == "char_anim_kiwi" then
    return buildCastAnimScenario("char_anim_kiwi", 2, "kiwi_edgerunner", "SpawnKiwi", "GetLiveKiwiPuppet")
  end

  -- 22. char_anim_lucy (destructive: Netrunner Suit Move -> Real Stealth Takedown -> Ground Ragdoll on S1)
  if name == "char_anim_lucy" then
    return buildCastAnimScenario("char_anim_lucy", 1, "lucy_netrunner", "SpawnLucy", "GetLiveLucyPuppet", function(ctx)
      local e = helpers.getEncounterSystem()
      local st = helpers.getStateSystem()
      if not e or not st then
        addCheck(ctx, "lucy_anim_netrunner_enabled", false, "EncounterSystem/StateSystem unavailable")
        return
      end
      local okHood, hoodVal = pcall(function() return e:IsLucyHoodieEncounterActive() end)
      local okNr, nrVal = pcall(function() return st:ShouldLucyWearNetrunnerSuit() end)
      addCheck(ctx, "lucy_anim_netrunner_enabled",
        okHood and hoodVal == false and okNr and nrVal == true,
        string.format("hoodieEnc=%s ShouldLucyWearNetrunnerSuit=%s", tostring(hoodVal), tostring(nrVal)))
    end, nil)
  end

  -- 22b. char_anim_lucy_hoodie (destructive: Nightrun Hoodie Move -> Real Stealth Takedown -> Ground Ragdoll on S1)
  if name == "char_anim_lucy_hoodie" then
    return buildCastAnimScenario("char_anim_lucy_hoodie", 1, "lucy_edgerunner", "SpawnLucy", "GetLiveLucyPuppet", function(ctx)
      local e = helpers.getEncounterSystem()
      local st = helpers.getStateSystem()
      if not e or not st then
        addCheck(ctx, "lucy_anim_hoodie_enabled", false, "EncounterSystem/StateSystem unavailable")
        return
      end
      pcall(function() e:DevSetForceLucyHoodie(true) end)
      local okHood, hoodVal = pcall(function() return e:IsLucyHoodieEncounterActive() end)
      local okNr, nrVal = pcall(function() return st:ShouldLucyWearNetrunnerSuit() end)
      addCheck(ctx, "lucy_anim_hoodie_enabled",
        okHood and hoodVal == true and okNr and nrVal == false,
        string.format("hoodieEnc=%s ShouldLucyWearNetrunnerSuit=%s", tostring(hoodVal), tostring(nrVal)))
    end, function(ctx)
      local e = helpers.getEncounterSystem()
      if e then pcall(function() e:DevSetForceLucyHoodie(false) end) end
    end)
  end

  -- 23. char_anim_david_cybskel (destructive: Corpo Plaza combat move + thruster-strip -> Cyberskeleton ragdoll on S3)
  if name == "char_anim_david_cybskel" then
    return {
      {
        name = "prepare_corpo_plaza_anim",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          local c = helpers.getCastSystem()
          local player = Game.GetPlayer()
          local tp = Game.GetTeleportationFacility()
          if not e or not c or not player or not tp then
            return "abort", "EncounterSystem/CastSystem/Player/TeleportationFacility unavailable"
          end
          pcall(function() e:CleanupAllEncounters() end)
          pcall(function() c:DespawnAllCast() end)
          setFact("edgerunners_badlands_gauntlet_cleared", 1)
          setFact("edgerunners_corpo_plaza_resolved", 0)
          setFact("edgerunners_smasher_defeated", 0)
          setFact("edgerunners_david_dead", 0)
          pcall(function() Game.GetTimeSystem():SetGameTimeByHMS(13, 0, 0) end)
          tp:Teleport(player, Vector4.new(-1564.0, 280.4, 10.0, 1.0), EulerAngles.new(0.0, 0.0, -145.0))
          return "done"
        end
      },
      waitTeleportArrivalStep(helpers, function() return -1564.0, 280.4 end, 25.0, 25.0),
      waitDelayStep("settle_corpo_plaza_anim_stream", 2.0, 20),
      {
        name = "launch_corpo_plaza_anim",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          if not e then return "abort", "EncounterSystem unavailable" end
          if not e:IsCorpoPlazaActive() then
            e:StartCorpoPlazaEncounter()
          end
          return "done"
        end
      },
      {
        name = "wait_david_cybskel_initial_4_thrusters",
        timeout = 20.0,
        run = function(ctx, elapsed)
          local e = helpers.getEncounterSystem()
          local c = helpers.getCastSystem()
          if not e or not c then return "abort", "Missing systems" end
          local okAct, active = pcall(function() return e:IsCorpoPlazaActive() end)
          local okDbg, dbg = pcall(function() return c:GetCastVisualDebugState(0) end)
          local dbgStr = okDbg and tostring(dbg) or ("err:" .. tostring(dbg))
          if okAct and active == true and okDbg
            and hasAnchoredToken(dbgStr, "live=true")
            and hasAnchoredToken(dbgStr, "app=david_cyberskeleton_full")
            and hasAnchoredToken(dbgStr, "thrusters=4/4") then
            local okDav, david = pcall(function() return c:GetLiveDavidPuppet() end)
            if okDav and david then
              ctx.data.davidNpc = david
              local p = david:GetWorldPosition()
              ctx.data.davidStartX = p.x
              ctx.data.davidStartY = p.y
              ctx.data.davidStartZ = p.z
              addCheck(ctx, "david_cybskel_initial_4_thrusters", true, dbgStr)
              pcall(function() c:DevCommandCastMove(david, p.x + 8.0, p.y - 6.0, p.z, false) end)
              return "done"
            end
          end
          if elapsed >= 19.0 then
            addCheck(ctx, "david_cybskel_initial_4_thrusters", false, string.format("active=%s %s", tostring(active), dbgStr))
            return "abort", "David Cyberskeleton failed to start with 4/4 thrusters"
          end
          return "wait", string.format("active=%s %s", tostring(active), dbgStr)
        end
      },
      {
        name = "wait_david_move_and_thruster_strip",
        timeout = 12.0,
        run = function(ctx, elapsed)
          local c = helpers.getCastSystem()
          local david = ctx.data.davidNpc
          if not c or not david then return "abort", "Missing CastSystem/davidNpc" end
          local okSt, dbg = pcall(function() return c:GetCastAnimDebugState(david) end)
          local dbgStr = okSt and tostring(dbg) or ("err:" .. tostring(dbg))
          local thrCount = tonumber(string.match(dbgStr, "thrusters=(%d+)/4")) or 4
          local p = david:GetWorldPosition()
          local dx = p.x - ctx.data.davidStartX
          local dy = p.y - ctx.data.davidStartY
          local dist = math.sqrt(dx * dx + dy * dy)
          if elapsed >= 2.5 and dist < 1.5 and not ctx.data.nudgedMove then
            ctx.data.nudgedMove = true
            pcall(function() c:DevCommandCastMove(david, p.x + 8.0, p.y + 5.0, p.z, false) end)
          end
          if (thrCount < 4 and dist >= 1.5) or elapsed >= 10.0 then
            addCheck(ctx, "david_cybskel_move_and_thruster_strip",
              thrCount < 4 and dist >= 1.0,
              string.format("thrusters=%d/4 distMoved=%.2fm %s", thrCount, dist, dbgStr))
            framePlayerFacingNpc(david, 3.8)
            return "done"
          end
          return "wait", string.format("thrusters=%d/4 dist=%.2fm", thrCount, dist)
        end
      },
      waitDelayStep("settle_david_move_frame", 0.4, 4),
      capturePhaseScreenshotStep(helpers, "char_anim_david_cybskel", "move"),
      {
        name = "relocate_smasher_and_kill_david_for_ragdoll",
        run = function(ctx)
          local c = helpers.getCastSystem()
          local david = ctx.data.davidNpc
          if not c or not david then return "abort", "Missing CastSystem/davidNpc" end
          local okSm, smasher = pcall(function() return c:GetLiveSmasherPuppet() end)
          if okSm and smasher then
            pcall(function()
              local sp = smasher:GetWorldPosition()
              Game.GetTeleportationFacility():Teleport(smasher, Vector4.new(sp.x + 55.0, sp.y + 55.0, sp.z, 1.0), EulerAngles.new(0.0, 0.0, 0.0))
              local ses = Game.GetStatusEffectSystem()
              if ses then
                ses:ApplyStatusEffect(smasher:GetEntityID(), TweakDBID.new("GameplayRestriction.NoCombat"))
                ses:ApplyStatusEffect(smasher:GetEntityID(), TweakDBID.new("GameplayRestriction.NoMovement"))
              end
            end)
          end
          local okK, killed = pcall(function() return c:DevKillCastForRagdoll(david) end)
          if not okK or not killed then
            addCheck(ctx, "david_cybskel_ragdoll_death", false, "DevKillCastForRagdoll=" .. tostring(killed))
            return "abort", "DevKillCastForRagdoll failed"
          end
          return "done"
        end
      },
      {
        name = "wait_david_dead",
        timeout = 6.0,
        run = function(ctx, elapsed)
          local c = helpers.getCastSystem()
          local david = ctx.data.davidNpc
          if not c or not david then return "abort", "Missing CastSystem/davidNpc" end
          local okSt, dbg = pcall(function() return c:GetCastAnimDebugState(david) end)
          local dbgStr = okSt and tostring(dbg) or ("err:" .. tostring(dbg))
          if okSt and hasAnchoredToken(dbgStr, "dead=true") then
            addCheck(ctx, "david_cybskel_ragdoll_death", true, dbgStr)
            return "done"
          end
          if elapsed >= 5.0 then
            addCheck(ctx, "david_cybskel_ragdoll_death", false, dbgStr)
            return "abort", "David did not enter dead state: " .. dbgStr
          end
          return "wait", dbgStr
        end
      },
      waitDelayStep("settle_david_ragdoll", 1.6, 16),
      {
        name = "frame_david_ragdoll",
        run = function(ctx)
          local david = ctx.data.davidNpc
          if david then
            framePlayerLookingDownAtNpc(david, 3.2, -26.0)
          end
          return "done"
        end
      },
      waitDelayStep("settle_david_ragdoll_camera", 0.7, 7),
      capturePhaseScreenshotStep(helpers, "char_anim_david_cybskel", "ragdoll"),
      {
        name = "frame_david_ragdoll_closeup",
        run = function(ctx)
          local david = ctx.data.davidNpc
          if david then
            framePlayerLookingDownAtNpc(david, 1.9, -28.0)
          end
          return "done"
        end
      },
      waitDelayStep("settle_david_ragdoll_closeup_camera", 0.7, 7),
      capturePhaseScreenshotStep(helpers, "char_anim_david_cybskel", "ragdoll_closeup"),
      {
        name = "cleanup_corpo_plaza_anim",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          local c = helpers.getCastSystem()
          if e then pcall(function() e:CleanupAllEncounters() end) end
          if c then pcall(function() c:DespawnAllCast() end) end
          return "done"
        end
      }
    }
  end

  -- 16. corpo_plaza_organic_arrival (destructive: verifies all 5 S3 pin cookedPos <= 5m, Save David <-> Finish Faraday <= 50m,
  --     and organic Corpo Plaza proximity auto-launch from ring road WITHOUT calling StartCorpoPlazaEncounter())
  if name == "corpo_plaza_organic_arrival" then
    return {
      {
        name = "verify_s3_journal_pins_and_separation",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          local jm = Game.GetJournalManager()
          local ms = Game.GetMappinSystem()
          if not e or not jm or not ms then
            return "abort", "EncounterSystem/JournalManager/MappinSystem unavailable"
          end
          pcall(function() e:SyncEdgerunnersJournalStage() end)

          local phase = jm:GetEntryByString("quests/side_quest/edgerunners_2076/phase_main", "gameJournalQuestPhase")
          if not phase then
            addCheck(ctx, "all_5_s3_pins_within_5m", false, "phase_main_missing")
            return "abort", "phase_main missing"
          end

          local expected = {
            { id = "03b_save_kiwi",           pin = "pin_save_kiwi",           x = 1480.91,  y = -1392.51, z = 51.21 },
            { id = "04_corpo_plaza",          pin = "pin_corpo_plaza",         x = -1564.00, y = 280.40,   z = 9.80  },
            { id = "04b_meet_hanako_embers",  pin = "pin_meet_hanako_embers",  x = -1790.16, y = -481.79,  z = 12.23 },
            { id = "04c_arasaka_distraction", pin = "pin_arasaka_distraction", x = -1445.65, y = 105.50,   z = 15.35 },
            { id = "04d_finish_faraday",      pin = "pin_finish_faraday",      x = -1543.00, y = 249.00,   z = 10.20 }
          }

          local allWithin5m = true
          local details = {}
          local resolvedCoords = {}
          for _, o in ipairs(expected) do
            local objPath = "quests/side_quest/edgerunners_2076/phase_main/" .. o.id
            local ent = jm:GetEntryByString(objPath, "gameJournalQuestObjective")
            local stateStr = ent and tostring(jm:GetEntryState(ent)) or "missing"
            local isActive = ent ~= nil and string.find(stateStr, "Active", 1, true) ~= nil
            local px, py, pz = 0, 0, 0
            local hasCooked = false
            if ent then
              local hash = jm:GetEntryHash(ent)
              local okPos, hasPos, positions = pcall(function() return ms:GetQuestMappinPositionsByObjective(hash) end)
              if okPos and hasPos and type(positions) == "table" and #positions > 0 and positions[1] then
                px = positions[1].x or 0
                py = positions[1].y or 0
                pz = positions[1].z or 0
                hasCooked = true
              end
              if not hasCooked then
                local pinEnt = jm:GetEntryByString(objPath .. "/" .. o.pin, "gameJournalQuestMultiMapPin")
                if pinEnt then
                  local okP, hasP, vecP = pcall(function() return ms:GetQuestMappinPosition(jm:GetEntryHash(pinEnt)) end)
                  if okP and hasP and vecP then
                    px = vecP.x or 0
                    py = vecP.y or 0
                    pz = vecP.z or 0
                    hasCooked = true
                  end
                end
              end
            end
            local lx, ly = 0, 0
            local hasLive = false
            local livePinActive = false
            if ent then
              local okL, liveObj = pcall(function() return ms:GetMappinFromObjective(phase, ent) end)
              if okL and liveObj then
                local okLp, lp = pcall(function() return liveObj:GetWorldPosition() end)
                if okLp and lp then
                  lx = lp.x or 0
                  ly = lp.y or 0
                  hasLive = true
                end
                local okLa, la = pcall(function() return liveObj:IsActive() end)
                if okLa and la == true then livePinActive = true end
              end
            end
            local cookedNonZero = hasCooked and (math.abs(px) > 50.0 or math.abs(py) > 50.0)
            local cookedDist = hasCooked and math.sqrt((px - o.x) * (px - o.x) + (py - o.y) * (py - o.y)) or 99999.0
            local liveNonZero = hasLive and (math.abs(lx) > 50.0 or math.abs(ly) > 50.0)
            local liveDist = hasLive and math.sqrt((lx - o.x) * (lx - o.x) + (ly - o.y) * (ly - o.y)) or 99999.0
            local liveOk = (not livePinActive) or (liveNonZero and liveDist <= 5.0)
            local pinOk = isActive and cookedNonZero and cookedDist <= 5.0 and liveOk
            if not pinOk then
              allWithin5m = false
            end
            resolvedCoords[o.id] = { x = px, y = py, ok = cookedNonZero }
            table.insert(details, string.format(
              "%s[act=%s cd=%.2fm ld=%.2fm live=(%.1f,%.1f) liveAct=%s cooked=(%.1f,%.1f,%.1f)]",
              o.id, tostring(isActive), cookedDist, liveDist, lx, ly, tostring(livePinActive), px, py, pz))
          end

          addCheck(ctx, "all_5_s3_pins_within_5m", allWithin5m, table.concat(details, "; "))

          local davidPin = resolvedCoords["04_corpo_plaza"]
          local faradayPin = resolvedCoords["04d_finish_faraday"]
          local sepDist = 99999.0
          if davidPin and faradayPin and davidPin.ok and faradayPin.ok then
            sepDist = math.sqrt((davidPin.x - faradayPin.x) * (davidPin.x - faradayPin.x) + (davidPin.y - faradayPin.y) * (davidPin.y - faradayPin.y))
          end
          addCheck(ctx, "corpo_plaza_faraday_pin_separation", sepDist <= 50.0,
            string.format("dist2D=%.2fm (expected ~37.8m, max 50.0m)", sepDist))

          return "done"
        end
      },
      {
        name = "teleport_corpo_plaza_ring_road_approach",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          local player = Game.GetPlayer()
          local tp = Game.GetTeleportationFacility()
          if not e or not player or not tp then
            return "abort", "EncounterSystem/Player/TeleportationFacility unavailable"
          end
          -- Approach SE ring road (~49.6m from 04_corpo_plaza, ~33.0m from Faraday, ~39.4m from Trauma AV)
          -- WITHOUT calling StartCorpoPlazaEncounter() so OnEncounterMonitorTick() triggers organically.
          tp:Teleport(player, Vector4.new(-1516.0, 268.0, 10.0, 1.0), EulerAngles.new(0.0, 0.0, 105.0))
          return "done"
        end
      },
      waitTeleportArrivalStep(helpers, function() return -1516.0, 268.0 end, 25.0, 25.0),
      waitDelayStep("settle_corpo_plaza_organic_stream", 2.0, 20),
      {
        name = "wait_organic_corpo_plaza_activation",
        timeout = 20.0,
        run = function(ctx, elapsed)
          local e = helpers.getEncounterSystem()
          if not e then return "abort", "EncounterSystem unavailable" end
          local okAct, active = pcall(function() return e:IsCorpoPlazaActive() end)
          if okAct and active == true then
            addCheck(ctx, "organic_corpo_plaza_activation", true, string.format("activated_in=%.2fs", elapsed))
            return "done"
          end
          if elapsed >= 19.0 then
            addCheck(ctx, "organic_corpo_plaza_activation", false, string.format("IsCorpoPlazaActive=%s after %.2fs", tostring(active), elapsed))
            return "abort", "Corpo Plaza did not activate organically within 20s"
          end
          return "wait", string.format("active=%s elapsed=%.2fs", tostring(active), elapsed)
        end
      },
      {
        name = "wait_organic_cast_and_faraday_spawn",
        timeout = 18.0,
        run = function(ctx, elapsed)
          local e = helpers.getEncounterSystem()
          local c = helpers.getCastSystem()
          if not e or not c then return "abort", "EncounterSystem/CastSystem unavailable" end
          local okD, david = pcall(function() return c:GetLiveDavidPuppet() end)
          local okS, smasher = pcall(function() return c:GetLiveSmasherPuppet() end)
          local okF, dbg = pcall(function() return e:GetFaradayEvacDebugState() end)
          local dbgStr = okF and tostring(dbg) or ("err:" .. tostring(dbg))
          local davidLive = okD and david ~= nil
          local smasherLive = okS and smasher ~= nil
          local faradayOk = okF and string.find(dbgStr, "fLive=true", 1, true) ~= nil and string.find(dbgStr, "fCrippled=true", 1, true) ~= nil
          local avLive = okF and string.find(dbgStr, "avLive=true", 1, true) ~= nil
          if davidLive and smasherLive and faradayOk and avLive then
            addCheck(ctx, "organic_david_live", true, "GetLiveDavidPuppet=live")
            addCheck(ctx, "organic_smasher_live", true, "GetLiveSmasherPuppet=live")
            addCheck(ctx, "organic_faraday_wounded_crippled", true, dbgStr)
            addCheck(ctx, "organic_trauma_av_live", true, dbgStr)
            return "done"
          end
          if elapsed >= 17.0 then
            addCheck(ctx, "organic_david_live", davidLive, "davidLive=" .. tostring(davidLive))
            addCheck(ctx, "organic_smasher_live", smasherLive, "smasherLive=" .. tostring(smasherLive))
            addCheck(ctx, "organic_faraday_wounded_crippled", faradayOk, dbgStr)
            addCheck(ctx, "organic_trauma_av_live", avLive, dbgStr)
            return "abort", string.format("incomplete organic spawn david=%s smasher=%s faraday=%s av=%s", tostring(davidLive), tostring(smasherLive), tostring(faradayOk), tostring(avLive))
          end
          return "wait", string.format("david=%s smasher=%s faraday=%s av=%s", tostring(davidLive), tostring(smasherLive), tostring(faradayOk), tostring(avLive))
        end
      },
      preCleanupScreenshotStep(helpers, "corpo_plaza_organic_arrival"),
      {
        name = "cleanup_corpo_plaza_organic_arrival",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          local c = helpers.getCastSystem()
          if e then pcall(function() e:CleanupAllEncounters() end) end
          if c then pcall(function() c:DespawnAllCast() end) end
          return "done"
        end
      }
    }
  end

  -- Shared helpers for closer-to-real-gameplay E2E loops (Loops 1..8)
  local function advanceGameTimeSeconds(deltaSec)
    local ts = Game.GetTimeSystem()
    if not ts then return false, "no_time_system" end
    local ok, err = pcall(function()
      local now = ts:GetGameTime()
      local totalSec = GameTime.GetSeconds(now) + math.floor(deltaSec)
      ts:SetGameTimeBySeconds(totalSec)
    end)
    if ok then return true, "SetGameTimeBySeconds+" .. tostring(deltaSec) end
    -- Fallback to SetGameTimeByHMS if SetGameTimeBySeconds is unavailable
    local ok2, err2 = pcall(function()
      local now = ts:GetGameTime()
      local curH = GameTime.Hours(now)
      local curM = GameTime.Minutes(now)
      local curS = GameTime.Seconds(now)
      local addH = math.floor(deltaSec / 3600)
      local addM = math.floor((deltaSec % 3600) / 60)
      ts:SetGameTimeByHMS((curH + addH) % 24, (curM + addM) % 60, curS)
    end)
    return ok2, ok2 and ("SetGameTimeByHMS+" .. tostring(deltaSec)) or (tostring(err) .. "/" .. tostring(err2))
  end

  local function verifyActiveJournalPins(e, maxDist)
    local limit = maxDist or 10.0
    if not e or not e:IsNativeJournalLoaded() then
      return true, "native_journal_not_loaded", 0
    end
    local jm = Game.GetJournalManager()
    local ms = Game.GetMappinSystem()
    if not jm or not ms then
      return false, "missing_jm_or_ms", 0
    end
    local phase = jm:GetEntryByString("quests/side_quest/edgerunners_2076/phase_main", "gameJournalQuestPhase")
    if not phase then
      return false, "phase_main_missing", 0
    end
    local objs = {
      { id = "01_talk_kiwi",            pin = "pin_talk_kiwi",           x = -1479.00, y = 1048.00,  z = 23.66 },
      { id = "01b_scav_test",           pin = "pin_scav_test",           x = -1542.10, y = 993.00,   z = 23.80 },
      { id = "02_badlands_honeypot",    pin = "pin_badlands_honeypot",   x = 1628.26,  y = -775.43,  z = 49.98 },
      { id = "03_badlands_extract",     pin = "pin_badlands_extract",    x = 1661.30,  y = -788.40,  z = 49.82 },
      { id = "03b_save_kiwi",           pin = "pin_save_kiwi",           x = 1480.91,  y = -1392.51, z = 51.21 },
      { id = "04_corpo_plaza",          pin = "pin_corpo_plaza",         x = -1564.00, y = 280.40,   z = 9.80  },
      { id = "04b_meet_hanako_embers",  pin = "pin_meet_hanako_embers",  x = -1790.16, y = -481.79,  z = 12.23 },
      { id = "04c_arasaka_distraction", pin = "pin_arasaka_distraction", x = -1445.65, y = 105.50,   z = 15.35 },
      { id = "04d_finish_faraday",      pin = "pin_finish_faraday",      x = -1543.00, y = 249.00,   z = 10.20 }
    }
    local activeCount = 0
    local allOk = true
    local details = {}
    for _, o in ipairs(objs) do
      local objPath = "quests/side_quest/edgerunners_2076/phase_main/" .. o.id
      local ent = jm:GetEntryByString(objPath, "gameJournalQuestObjective")
      if ent and string.find(tostring(jm:GetEntryState(ent)), "Active", 1, true) then
        activeCount = activeCount + 1
        local hash = jm:GetEntryHash(ent)
        local okPos, hasPos, positions = pcall(function() return ms:GetQuestMappinPositionsByObjective(hash) end)
        local px, py = 0, 0
        local hasCooked = false
        if okPos and hasPos and type(positions) == "table" and #positions > 0 and positions[1] then
          px = positions[1].x or 0
          py = positions[1].y or 0
          hasCooked = true
        end
        if not hasCooked then
          local pinEnt = jm:GetEntryByString(objPath .. "/" .. o.pin, "gameJournalQuestMultiMapPin")
          if pinEnt then
            local okPinPos, hasPinPos, pinVec = pcall(function() return ms:GetQuestMappinPosition(jm:GetEntryHash(pinEnt)) end)
            if okPinPos and hasPinPos and pinVec then
              px = pinVec.x or 0
              py = pinVec.y or 0
              hasCooked = true
            end
          end
        end
        local cookedDist = hasCooked and math.sqrt((px - o.x) * (px - o.x) + (py - o.y) * (py - o.y)) or 99999.0
        local objOk = hasCooked and cookedDist <= limit
        if not objOk then allOk = false end
        table.insert(details, string.format("%s:%.1fm", o.id, cookedDist))
      end
    end
    return allOk, table.concat(details, ","), activeCount
  end

  local function killNearbyWaveHostiles(player, maxDist, protectedEntityIds)
    local tgt = Game.GetTargetingSystem()
    if not player or not tgt then return 0 end
    local query = TSQ_ALL()
    query.testedSet = TargetingSet.Complete
    query.maxDistance = maxDist or 140.0
    query.filterObjectByDistance = true
    query.includeSecondaryTargets = true
    query.ignoreInstigator = true
    local okParts, parts = pcall(function() return tgt:GetTargetParts(player, query) end)
    if not okParts or type(parts) ~= "table" then return 0 end
    local seen = {}
    local killed = 0
    local playerAtt = player:GetAttitudeAgent()
    for _, part in ipairs(parts) do
      local okEnt, npc = pcall(function()
        local comp = TS_TargetPartInfo.GetComponent(part)
        if not comp then return nil end
        return comp:GetEntity()
      end)
      if okEnt and npc and npc:IsA("NPCPuppet") then
        local idStr = tostring(npc:GetEntityID())
        if not seen[idStr] and not (protectedEntityIds and protectedEntityIds[idStr]) then
          seen[idStr] = true
          local okAlive, isDeadOrDef = pcall(function()
            return npc:IsDead() or ScriptedPuppet.IsDefeated(npc)
          end)
          if okAlive and not isDeadOrDef then
            local isHostile = false
            pcall(function()
              local att = npc:GetAttitudeAgent()
              if att and playerAtt then
                isHostile = (att:GetAttitudeTowards(playerAtt) == EAIAttitude.AIA_Hostile)
              end
            end)
            if isHostile then
              local okKill = pcall(function() npc:Kill(player, false, false) end)
              if okKill then killed = killed + 1 end
            end
          end
        end
      end
    end
    return killed
  end

  -- =========================================================================
  -- 27. kiwi_afterlife_to_vik_loop (Loop 1, S1_Act1_PreAfterlife)
  -- =========================================================================
  if name == "kiwi_afterlife_to_vik_loop" then
    return {
      {
        name = "verify_unlock_and_tp_afterlife_booth",
        run = function(ctx)
          local st = helpers.getStateSystem()
          local c = helpers.getCastSystem()
          local e = helpers.getEncounterSystem()
          if not st or not c or not e then return "abort", "Missing core systems" end
          local okUnl, unlocked = pcall(function() return st:IsKiwiQuestUnlocked() end)
          addCheck(ctx, "kiwi_quest_unlocked", okUnl and unlocked == true, "unlocked=" .. tostring(unlocked))
          c:TeleportToIndoorSafe(-1432.5, 1021.8, 16.50, 90.0)
          return "done"
        end
      },
      waitTeleportArrivalStep(helpers, function() return -1432.5, 1021.8 end, 15.0, 25.0),
      {
        name = "wait_organic_afterlife_kiwi_hub_207601",
        timeout = 18.0,
        run = function(ctx, elapsed)
          local e = helpers.getEncounterSystem()
          local fb = helpers.getFeedbackSystem()
          if not e or not fb then return "abort", "Missing systems" end
          local okDbg, dbg = pcall(function() return e:GetAfterlifeAndLootDebugState() end)
          local dbgStr = okDbg and tostring(dbg) or ""
          local okHub, hubId = pcall(function() return e:GetActiveDialogHubID() end)
          local okVo, voDbg = pcall(function() return fb:GetLastVoiceDebugState() end)
          local voStr = okVo and tostring(voDbg) or ""
          if okDbg and hasAnchoredToken(dbgStr, "inAfterlife=true")
            and hasAnchoredToken(dbgStr, "kiwiSpawned=true")
            and okHub and hubId == 207601 then
            ctx.data.effInt = parseIntField(dbgStr, "effInt") or 0
            addCheck(ctx, "organic_afterlife_kiwi_hub_live", true, dbgStr .. " hub=" .. tostring(hubId))
            addCheck(ctx, "organic_kiwi_vo_001_played",
              string.find(voStr, "Edgerunners2076_VO_kiwi_001", 1, true) ~= nil,
              voStr)
            return "done"
          end
          if elapsed >= 17.0 then
            addCheck(ctx, "organic_afterlife_kiwi_hub_live", false, dbgStr .. " hub=" .. tostring(hubId))
            return "abort", "Afterlife Kiwi hub 207601 did not open organically"
          end
          return "wait", dbgStr .. " hub=" .. tostring(hubId)
        end
      },
      {
        name = "test_low_int_gate_and_confirm_spiked_bd",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          if not e then return "abort", "EncounterSystem unavailable" end
          if (ctx.data.effInt or 0) < 9 then
            local okLow, lowRes = pcall(function() return e:ConfirmLiveDialogHubChoice(207601, 1) end)
            local hpExp = getFact("edgerunners_honeypot_exposed")
            addCheck(ctx, "low_int_inspect_refused",
              okLow and lowRes == false and hpExp == 0,
              string.format("effInt=%d confirm1=%s honeypot=%d", ctx.data.effInt or 0, tostring(lowRes), hpExp))
          end
          local okTake, takeRes = pcall(function() return e:ConfirmLiveDialogHubChoice(207601, 0) end)
          addCheck(ctx, "confirm_hub_207601_choice0", okTake and takeRes == true, "confirm0=" .. tostring(takeRes))
          return "done"
        end
      },
      {
        name = "wait_spiked_bd_vik_wakeup",
        timeout = 14.0,
        run = function(ctx, elapsed)
          local e = helpers.getEncounterSystem()
          local player = Game.GetPlayer()
          if not e or not player then return "abort", "Missing player/EncounterSystem" end
          local breached = getFact("edgerunners_kiwi_breach_failed")
          local waitAct = getFact("edgerunners_post_test_wait_active")
          local bdLock = getFact("edgerunners_spiked_bd_lock_active")
          local pos = player:GetWorldPosition()
          local distVik = math.sqrt((pos.x - (-1544.5)) ^ 2 + (pos.y - 1231.0) ^ 2)
          if breached == 1 and waitAct == 1 and bdLock == 0 and distVik <= 20.0 then
            local okLock, modLock = pcall(function() return e:IsModWeaponLockoutActiveNow() end)
            addCheck(ctx, "vik_clinic_wakeup_complete",
              okLock and modLock == false,
              string.format("distVik=%.1fm breached=%d waitAct=%d bdLock=%d lockout=%s", distVik, breached, waitAct, bdLock, tostring(modLock)))
            return "done"
          end
          if elapsed >= 13.0 then
            addCheck(ctx, "vik_clinic_wakeup_complete", false,
              string.format("distVik=%.1fm breached=%d waitAct=%d bdLock=%d", distVik, breached, waitAct, bdLock))
            return "abort", "Vik clinic wakeup did not complete"
          end
          return "wait", string.format("distVik=%.1fm breached=%d bdLock=%d", distVik, breached, bdLock)
        end
      },
      {
        name = "advance_clock_for_post_test_sms",
        run = function(ctx)
          local okAdv, detail = advanceGameTimeSeconds(3 * 3600 + 10 * 60)
          addCheck(ctx, "clock_advanced_3h10m", okAdv, detail)
          return "done"
        end
      },
      {
        name = "wait_post_test_apology_and_s2_pins",
        timeout = 18.0,
        run = function(ctx, elapsed)
          local e = helpers.getEncounterSystem()
          if not e then return "abort", "EncounterSystem unavailable" end
          local apology = getFact("edgerunners_post_test_kiwi_apology_sent")
          if apology == 1 then
            local panamSent = getFact("edgerunners_post_test_panam_sent")
            local q103 = (getFact("q103_active") >= 1 or getFact("q103_done") >= 1) and getFact("edgerunners_panam_dead") == 0
            addCheck(ctx, "post_test_kiwi_apology_sent", true,
              string.format("apology=%d panamSent=%d q103Eligible=%s", apology, panamSent, tostring(q103)))
            if q103 then
              addCheck(ctx, "post_test_panam_sms_sent", panamSent == 1, "panamSent=" .. tostring(panamSent))
            end
            local pinsOk, pinsDetail, pinCnt = verifyActiveJournalPins(e, 10.0)
            addCheck(ctx, "post_test_active_journal_pins", pinsOk and pinCnt >= 1, string.format("cnt=%d %s", pinCnt, pinsDetail))
            return "done"
          end
          if elapsed >= 17.0 then
            addCheck(ctx, "post_test_kiwi_apology_sent", false, "apology=" .. tostring(apology))
            return "done"
          end
          return "wait", "apology=" .. tostring(apology)
        end
      },
      preCleanupScreenshotStep(helpers, "kiwi_afterlife_to_vik_loop"),
      {
        name = "cleanup_kiwi_afterlife_loop",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          if e then pcall(function() e:CleanupAllEncounters() end) end
          return "done"
        end
      }
    }
  end

  -- =========================================================================
  -- 28. badlands_gauntlet_to_s3_loop (Loop 2, S2_PostKiwi_PreBadlands)
  -- =========================================================================
  if name == "badlands_gauntlet_to_s3_loop" then
    return {
      {
        name = "tp_sunset_motel_organic_badlands",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          local player = Game.GetPlayer()
          local tp = Game.GetTeleportationFacility()
          if not e or not player or not tp then return "abort", "Missing systems" end
          tp:Teleport(player, Vector4.new(1628.26, -775.43, 49.98, 1.0), EulerAngles.new(0.0, 0.0, -53.0))
          return "done"
        end
      },
      waitTeleportArrivalStep(helpers, function() return 1628.26, -775.43 end, 25.0, 25.0),
      waitDelayStep("settle_badlands_stream", 2.0, 20),
      {
        name = "wait_organic_badlands_wave1",
        timeout = 18.0,
        run = function(ctx, elapsed)
          local e = helpers.getEncounterSystem()
          if not e then return "abort", "EncounterSystem unavailable" end
          local cleared = getFact("edgerunners_badlands_gauntlet_cleared")
          local okDbg, dbg = pcall(function() return e:GetAfterlifeAndLootDebugState() end)
          local dbgStr = okDbg and tostring(dbg) or ""
          local wave = parseIntField(dbgStr, "badlandsWave") or 0
          local davidAct = getFact("edgerunners_david_countdown_active")
          local kiwiAct = getFact("edgerunners_kiwi_countdown_active")
          if cleared == 1 and wave >= 1 then
            ctx.data.initDavidSec = getFact("edgerunners_david_seconds_left")
            ctx.data.initKiwiSec = getFact("edgerunners_kiwi_seconds_left")
            addCheck(ctx, "organic_badlands_wave1_launched",
              davidAct == 1 and kiwiAct == 1,
              string.format("cleared=%d wave=%d davidAct=%d kiwiAct=%d", cleared, wave, davidAct, kiwiAct))
            return "done"
          end
          if elapsed >= 17.0 then
            addCheck(ctx, "organic_badlands_wave1_launched", false, dbgStr .. " cleared=" .. tostring(cleared))
            return "abort", "Badlands Wave 1 did not launch organically"
          end
          return "wait", string.format("cleared=%d wave=%d", cleared, wave)
        end
      },
      {
        name = "clear_badlands_waves_1_to_3_organically",
        timeout = 45.0,
        run = function(ctx, elapsed)
          local e = helpers.getEncounterSystem()
          local c = helpers.getCastSystem()
          local player = Game.GetPlayer()
          if not e or not c or not player then return "abort", "Missing systems" end
          local okDbg, dbg = pcall(function() return e:GetAfterlifeAndLootDebugState() end)
          local wave = parseIntField(tostring(dbg or ""), "badlandsWave") or 0
          ctx.data.maxWaveSeen = math.max(ctx.data.maxWaveSeen or 0, wave)
          if wave == 0 and (ctx.data.maxWaveSeen or 0) >= 3 then
            local ozob = nil
            pcall(function() ozob = c:GetLiveOzobPuppet() end)
            local ozobSurv = getFact("edgerunners_ozob_motel_survived")
            addCheck(ctx, "badlands_waves_1_2_3_cleared", true,
              string.format("maxWave=%d ozobLive=%s ozobSurv=%d", ctx.data.maxWaveSeen, tostring(ozob ~= nil), ozobSurv))
            if ozob ~= nil then
              addCheck(ctx, "ozob_motel_survived_fact", ozobSurv == 1, "ozobSurv=" .. tostring(ozobSurv))
            end
            return "done"
          end
          if (ctx.data.lastKillPulse or -99) + 0.5 <= elapsed then
            ctx.data.lastKillPulse = elapsed
            -- Kill tracked wave enemies directly via read-only GetFirstAliveWaveEnemyPuppet() so zero W1/W2/W3 units are missed
            for _ = 1, 10 do
              local okW, wNpc = pcall(function() return e:GetFirstAliveWaveEnemyPuppet() end)
              if not okW or not wNpc then break end
              pcall(function() wNpc:Kill(player, false, false) end)
            end
            local protected = {}
            pcall(function()
              local oz = c:GetLiveOzobPuppet()
              if oz then protected[tostring(oz:GetEntityID())] = true end
            end)
            killNearbyWaveHostiles(player, 140.0, protected)
          end
          if elapsed >= 44.0 then
            addCheck(ctx, "badlands_waves_1_2_3_cleared", false,
              string.format("wave=%d maxWave=%d", wave, ctx.data.maxWaveSeen or 0))
            return "abort", "Badlands waves did not clear through W3"
          end
          return "wait", string.format("wave=%d maxWave=%d", wave, ctx.data.maxWaveSeen or 0)
        end
      },
      {
        name = "move_room102_and_pickup_override",
        run = function(ctx)
          local c = helpers.getCastSystem()
          if not c then return "abort", "CastSystem unavailable" end
          c:TeleportToIndoorSafe(1661.30, -788.40, 49.82, 0.0)
          return "done"
        end
      },
      waitTeleportArrivalStep(helpers, function() return 1661.30, -788.40 end, 14.0, 20.0),
      {
        name = "wait_tracked_loot_and_trigger_organic_pickup",
        timeout = 14.0,
        run = function(ctx, elapsed)
          local e = helpers.getEncounterSystem()
          local player = Game.GetPlayer()
          if not e or not player then return "abort", "Missing player/EncounterSystem" end
          local picked = getFact("edgerunners_override_picked_up")
          if picked == 1 then
            local ts = Game.GetTransactionSystem()
            local hasDaemon = false
            pcall(function()
              hasDaemon = ts:GetItemQuantity(player, ItemID.FromTDBID(TweakDBID.new("Items.Edgerunners2076_ApexCounterICEDaemon"))) >= 1
            end)
            addCheck(ctx, "room102_override_picked_up_and_daemon",
              hasDaemon,
              string.format("picked=%d hasDaemon=%s", picked, tostring(hasDaemon)))
            return "done"
          end
          local okDbg, dbg = pcall(function() return e:GetAfterlifeAndLootDebugState() end)
          local dbgStr = okDbg and tostring(dbg) or ""
          if not ctx.data.gaveOverride and hasAnchoredToken(dbgStr, "trackedLoot=true") then
            ctx.data.gaveOverride = true
            pcall(function()
              Game.GetTransactionSystem():GiveItem(player, ItemID.FromTDBID(TweakDBID.new("Items.Edgerunners2076_CyberskeletonLimiterOverride")), 1)
            end)
          end
          if elapsed >= 13.0 then
            addCheck(ctx, "room102_override_picked_up_and_daemon", false, dbgStr .. " picked=" .. tostring(picked))
            return "done"
          end
          return "wait", dbgStr .. " picked=" .. tostring(picked)
        end
      },
      {
        name = "verify_timers_decrement_and_s3_pins",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          if not e then return "abort", "EncounterSystem unavailable" end
          local curDavid = getFact("edgerunners_david_seconds_left")
          local curKiwi = getFact("edgerunners_kiwi_seconds_left")
          addCheck(ctx, "s3_countdown_timers_ticked",
            curDavid < (ctx.data.initDavidSec or 99999) and curKiwi < (ctx.data.initKiwiSec or 99999),
            string.format("david:%d->%d kiwi:%d->%d", ctx.data.initDavidSec or -1, curDavid, ctx.data.initKiwiSec or -1, curKiwi))
          local pinsOk, pinsDetail, pinCnt = verifyActiveJournalPins(e, 10.0)
          addCheck(ctx, "s3_active_journal_pins_exact", pinsOk and pinCnt >= 3, string.format("cnt=%d %s", pinCnt, pinsDetail))
          return "done"
        end
      },
      preCleanupScreenshotStep(helpers, "badlands_gauntlet_to_s3_loop"),
      {
        name = "cleanup_badlands_loop",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          if e then pcall(function() e:CleanupAllEncounters() end) end
          return "done"
        end
      }
    }
  end

  -- =========================================================================
  -- 29. corpo_plaza_full_resolution_loop (Loop 3, S3_PreCorpoPlaza_PostBadlands)
  -- =========================================================================
  if name == "corpo_plaza_full_resolution_loop" then
    return {
      {
        name = "prepare_crowd_and_tp_ring_road",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          local st = helpers.getStateSystem()
          local player = Game.GetPlayer()
          local tp = Game.GetTeleportationFacility()
          if not e or not st or not player or not tp then return "abort", "Missing systems" end
          local okPre, preDbg = pcall(function() return e:GetCorpoPlazaTrafficDebugState() end)
          local preStr = okPre and tostring(preDbg) or ""
          ctx.data.origGfx = parseIntField(preStr, "gfxIdx") or 2
          ctx.data.origGmpl = parseIntField(preStr, "gmplIdx") or 2
          if ctx.data.origGfx == 0 or ctx.data.origGmpl == 0 then
            pcall(function() st:SetCrowdDensityForTest(2, 2) end)
          end
          tp:Teleport(player, Vector4.new(-1516.0, 268.0, 10.0, 1.0), EulerAngles.new(0.0, 0.0, 105.0))
          return "done"
        end
      },
      waitTeleportArrivalStep(helpers, function() return -1516.0, 268.0 end, 25.0, 25.0),
      waitDelayStep("settle_corpo_plaza_full_stream", 2.0, 20),
      {
        name = "wait_organic_corpo_plaza_cast_and_suv",
        timeout = 22.0,
        run = function(ctx, elapsed)
          local e = helpers.getEncounterSystem()
          local c = helpers.getCastSystem()
          if not e or not c then return "abort", "Missing systems" end
          local okAct, active = pcall(function() return e:IsCorpoPlazaActive() end)
          local okD, david = pcall(function() return c:GetLiveDavidPuppet() end)
          local okS, smasher = pcall(function() return c:GetLiveSmasherPuppet() end)
          local okF, falco = pcall(function() return c:GetLiveFalcoPuppet() end)
          local okSuv, suvDbg = pcall(function() return e:GetGetawaySuvDebugState() end)
          local okTr, trDbg = pcall(function() return e:GetCorpoPlazaTrafficDebugState() end)
          local suvStr = okSuv and tostring(suvDbg) or ""
          local trStr = okTr and tostring(trDbg) or ""
          if okAct and active == true and okD and david and okS and smasher and okF and falco
            and hasAnchoredToken(suvStr, "driverMounted=true")
            and hasAnchoredToken(trStr, "gfxIdx=0") then
            local aliveCrew = 0
            if getFact("edgerunners_david_dead") == 0 then aliveCrew = aliveCrew + 1 end
            if getFact("edgerunners_lucy_dead") == 0 then aliveCrew = aliveCrew + 1 end
            if getFact("edgerunners_rebecca_dead") == 0 then aliveCrew = aliveCrew + 1 end
            local expectedHpPct = math.max(20.0, 100.0 - 20.0 * aliveCrew)
            local actualHpPct = 100.0
            pcall(function()
              actualHpPct = Game.GetStatPoolsSystem():GetStatPoolValue(smasher:GetEntityID(), gamedataStatPoolType.Health, true)
            end)
            addCheck(ctx, "organic_corpo_plaza_cast_suv_throttle", true, suvStr .. " " .. trStr)
            addCheck(ctx, "smasher_hp_scaled_to_alive_crew",
              actualHpPct <= expectedHpPct + 10.0,
              string.format("actual=%.1f%% expected<=%.1f%% aliveCrew=%d", actualHpPct, expectedHpPct, aliveCrew))
            ctx.data.smasher = smasher
            return "done"
          end
          if elapsed >= 21.0 then
            addCheck(ctx, "organic_corpo_plaza_cast_suv_throttle", false, suvStr .. " | " .. trStr)
            return "abort", "Corpo Plaza organic spawn incomplete"
          end
          return "wait", suvStr
        end
      },
      {
        name = "defeat_smasher_and_verify_resolution",
        run = function(ctx)
          local player = Game.GetPlayer()
          local smasher = ctx.data.smasher
          if not player or not smasher then return "abort", "Missing player/Smasher" end
          pcall(function() smasher:Kill(player, false, false) end)
          return "done"
        end
      },
      {
        name = "wait_smasher_defeated_and_suv_boarding",
        timeout = 15.0,
        run = function(ctx, elapsed)
          local e = helpers.getEncounterSystem()
          if not e then return "abort", "EncounterSystem unavailable" end
          local def = getFact("edgerunners_smasher_defeated")
          local res = getFact("edgerunners_corpo_plaza_resolved")
          local snapGfx = getFact("edgerunners_snap_crowd_gfx")
          local snapGmpl = getFact("edgerunners_snap_crowd_gmpl")
          local okSuv, suvDbg = pcall(function() return e:GetGetawaySuvDebugState() end)
          local suvStr = okSuv and tostring(suvDbg) or ""
          local suvState = parseIntField(suvStr, "state") or 0
          if def == 1 and res == 1 and snapGfx == 0 and snapGmpl == 0 and suvState >= 3 then
            addCheck(ctx, "corpo_plaza_resolved_and_suv_boarding", true,
              string.format("def=%d res=%d snap=%d/%d %s", def, res, snapGfx, snapGmpl, suvStr))
            return "done"
          end
          if elapsed >= 14.0 then
            addCheck(ctx, "corpo_plaza_resolved_and_suv_boarding", false,
              string.format("def=%d res=%d snap=%d/%d %s", def, res, snapGfx, snapGmpl, suvStr))
            return "abort", "Corpo Plaza resolution/SUV boarding incomplete"
          end
          return "wait", suvStr
        end
      },
      {
        name = "tp_sunset_motel_bubble_latch_and_reunion",
        run = function(ctx)
          local c = helpers.getCastSystem()
          if not c then return "abort", "CastSystem unavailable" end
          c:TeleportToGroundSafe(1628.26, -775.43, 49.98, -53.0)
          return "done"
        end
      },
      waitTeleportArrivalStep(helpers, function() return 1628.26, -775.43 end, 25.0, 25.0),
      {
        name = "wait_motel_reunion_and_lucy_jacket",
        timeout = 18.0,
        run = function(ctx, elapsed)
          local e = helpers.getEncounterSystem()
          local st = helpers.getStateSystem()
          local c = helpers.getCastSystem()
          if not e or not st or not c then return "abort", "Missing systems" end
          local arrived = getFact("edgerunners_crew_arrived_motel")
          local okRe, reDbg = pcall(function() return e:GetMotelReunionDebugState() end)
          local reStr = okRe and tostring(reDbg) or ""
          local okVis, visDbg = pcall(function() return c:GetCastVisualDebugState(1) end)
          local visStr = okVis and tostring(visDbg) or ""
          local okJkt, shouldJkt = pcall(function() return st:ShouldLucyWearDavidJacket() end)
          if arrived == 1 and hasAnchoredToken(reStr, "reunionSpawned=true")
            and hasAnchoredToken(reStr, "suvSpawned=true")
            and hasAnchoredToken(visStr, "live=true")
            and ((not okJkt) or (shouldJkt ~= true) or hasAnchoredToken(visStr, "app=lucy_david_jacket")) then
            addCheck(ctx, "motel_bubble_latch_and_reunion", true, reStr)
            addCheck(ctx, "motel_lucy_david_jacket",
              okJkt and shouldJkt == true and hasAnchoredToken(visStr, "app=lucy_david_jacket"),
              string.format("shouldJkt=%s %s", tostring(shouldJkt), visStr))
            return "done"
          end
          if elapsed >= 17.0 then
            addCheck(ctx, "motel_bubble_latch_and_reunion", false, string.format("arrived=%d %s | %s", arrived, reStr, visStr))
            return "done"
          end
          return "wait", string.format("arrived=%d %s", arrived, reStr)
        end
      },
      preCleanupScreenshotStep(helpers, "corpo_plaza_full_resolution_loop"),
      {
        name = "cleanup_corpo_plaza_full_loop",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          local st = helpers.getStateSystem()
          if e then pcall(function() e:CleanupAllEncounters() end) end
          if st and ctx.data.origGfx and ctx.data.origGmpl then
            pcall(function() st:SetCrowdDensityForTest(ctx.data.origGfx, ctx.data.origGmpl) end)
          end
          return "done"
        end
      }
    }
  end

  -- =========================================================================
  -- 30. motel_romance_traps_edgecases (Loop 4, S3_PreCorpoPlaza_PostBadlands)
  -- =========================================================================
  if name == "motel_romance_traps_edgecases" then
    return {
      {
        name = "setup_reunion_for_romance_traps",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          local c = helpers.getCastSystem()
          local player = Game.GetPlayer()
          local tp = Game.GetTeleportationFacility()
          if not e or not c or not player or not tp then return "abort", "Missing systems" end
          setFact("edgerunners_badlands_gauntlet_cleared", 1)
          setFact("edgerunners_smasher_defeated", 1)
          setFact("edgerunners_corpo_plaza_resolved", 1)
          setFact("edgerunners_crew_arrived_motel", 1)
          setFact("edgerunners_kiwi_saved", 1)
          setFact("edgerunners_kiwi_dead", 0)
          setFact("edgerunners_rebecca_dead", 0)
          setFact("edgerunners_lucy_dead", 0)
          setFact("edgerunners_david_dead", 1)
          setFact("edgerunners_lucy_motel_rejected", 0)
          setFact("edgerunners_lucy_took_david_jacket", 0)
          setFact("edgerunners_lucy_david_jacket_dropped", 0)
          setFact("edgerunners_kiwi_balcony_trap_done", 0)
          -- Ensure player carries David's jacket for Lucy trap
          pcall(function()
            local ts = Game.GetTransactionSystem()
            local jktId = ItemID.FromTDBID(TweakDBID.new("Items.MQ049_martinez_jacket"))
            if ts:GetItemQuantity(player, jktId) <= 0 then
              ts:GiveItem(player, jktId, 1)
            end
          end)
          tp:Teleport(player, Vector4.new(1628.26, -775.43, 49.98, 1.0), EulerAngles.new(0.0, 0.0, -53.0))
          return "done"
        end
      },
      waitTeleportArrivalStep(helpers, function() return 1628.26, -775.43 end, 25.0, 25.0),
      waitDelayStep("settle_motel_reunion_stream", 2.0, 20),
      {
        name = "wait_motel_reunion_npcs_for_traps",
        timeout = 28.0,
        run = function(ctx, elapsed)
          local c = helpers.getCastSystem()
          local e = helpers.getEncounterSystem()
          if not c or not e then return "abort", "CastSystem/EncounterSystem unavailable" end
          local okL, lucy = pcall(function() return c:GetLiveLucyPuppet() end)
          local okR, reb = pcall(function() return c:GetLiveRebeccaPuppet() end)
          local okK, kiwi = pcall(function() return c:GetLiveKiwiPuppet() end)
          -- If PreventionSpawnSystem dropped Rebecca during 7-NPC reunion burst, retry spawning Rebecca at her reunion slot
          if okL and lucy and okK and kiwi and (not okR or not reb) and elapsed >= 6.0 and not ctx.data.retriedReb then
            ctx.data.retriedReb = true
            pcall(function() c:SpawnRebecca() end)
          end
          if okL and lucy and okR and reb and okK and kiwi then
            ctx.data.lucy = lucy
            ctx.data.rebecca = reb
            ctx.data.kiwi = kiwi
            local lp = lucy:GetWorldPosition()
            Game.GetTeleportationFacility():Teleport(Game.GetPlayer(), Vector4.new(lp.x + 1.4, lp.y, lp.z, 1.0), EulerAngles.new(0.0, 0.0, 180.0))
            return "done"
          end
          if elapsed >= 27.0 then
            addCheck(ctx, "motel_traps_crew_spawned", false, string.format("L=%s R=%s K=%s", tostring(lucy ~= nil), tostring(reb ~= nil), tostring(kiwi ~= nil)))
            return "abort", "Motel reunion NPCs did not spawn"
          end
          return "wait", "waiting_reunion_npcs"
        end
      },
      {
        name = "trigger_lucy_trap_207612",
        timeout = 10.0,
        run = function(ctx, elapsed)
          local e = helpers.getEncounterSystem()
          if not e then return "abort", "EncounterSystem unavailable" end
          local okHub, hubId = pcall(function() return e:GetActiveDialogHubID() end)
          if okHub and hubId == 207612 then
            local okConf, conf = pcall(function() return e:ConfirmLiveDialogHubChoice(207612, 0) end)
            addCheck(ctx, "lucy_hub_207612_confirmed", okConf and conf == true, "conf=" .. tostring(conf))
            return "done"
          end
          if elapsed >= 9.0 then
            addCheck(ctx, "lucy_hub_207612_confirmed", false, "hub=" .. tostring(hubId))
            return "abort", "Lucy hub 207612 did not open"
          end
          return "wait", "hub=" .. tostring(hubId)
        end
      },
      waitDelayStep("wait_lucy_trap_reply_and_seizure", 2.8, 28),
      {
        name = "verify_lucy_trap_and_kill_for_single_jacket_drop",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          local fb = helpers.getFeedbackSystem()
          local c = helpers.getCastSystem()
          local player = Game.GetPlayer()
          if not e or not fb or not c or not player then return "abort", "Missing systems" end
          local rej = getFact("edgerunners_lucy_motel_rejected")
          local took = getFact("edgerunners_lucy_took_david_jacket")
          local okTr, trDbg = pcall(function() return e:GetMotelTrapsDebugState() end)
          local okFb, fbDbg = pcall(function() return fb:GetTrapFeedbackDebugState() end)
          local okVo, voDbg = pcall(function() return fb:GetLastVoiceDebugState() end)
          local okVis, visDbg = pcall(function() return c:GetCastVisualDebugState(1) end)
          local jktQty = 0
          pcall(function()
            jktQty = Game.GetTransactionSystem():GetItemQuantity(player, ItemID.FromTDBID(TweakDBID.new("Items.MQ049_martinez_jacket")))
          end)
          addCheck(ctx, "lucy_trap_jacket_strip_and_seizure",
            rej == 1 and took == 1 and jktQty == 0
              and hasAnchoredToken(tostring(trDbg), "transmogLocked=true")
              and hasAnchoredToken(tostring(fbDbg), "relicSeizure=true")
              and string.find(tostring(voDbg), "Edgerunners2076_VO_lucy_002", 1, true) ~= nil
              and hasAnchoredToken(tostring(visDbg), "app=lucy_david_jacket"),
            string.format("rej=%d took=%d qty=%d %s | %s | %s", rej, took, jktQty, tostring(trDbg), tostring(fbDbg), tostring(visDbg)))
          -- Kill Lucy and verify single jacket drop + transmog unlock
          if ctx.data.lucy then
            pcall(function() ctx.data.lucy:Kill(player, false, false) end)
          end
          return "done"
        end
      },
      waitDelayStep("settle_lucy_jacket_drop", 1.2, 12),
      {
        name = "verify_lucy_single_jacket_drop_and_move_to_kiwi",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          local m = helpers.getMortalitySystem()
          local player = Game.GetPlayer()
          if not e or not m or not player then return "abort", "Missing systems" end
          local dropped = getFact("edgerunners_lucy_david_jacket_dropped")
          local okTr, trDbg = pcall(function() return e:GetMotelTrapsDebugState() end)
          local okCnt, dropCnt = pcall(function() return m:CountNearbyDavidJacketDrops(12.0) end)
          addCheck(ctx, "lucy_death_single_jacket_drop",
            dropped == 1 and hasAnchoredToken(tostring(trDbg), "transmogLocked=false") and okCnt and dropCnt == 1,
            string.format("dropped=%d dropCnt=%s %s", dropped, tostring(dropCnt), tostring(trDbg)))
          -- Normalize eddies < 10000 for deterministic Kiwi pity branch
          pcall(function()
            local ts = Game.GetTransactionSystem()
            local moneyId = MarketSystem.Money()
            local cur = ts:GetItemQuantity(player, moneyId)
            if cur > 5000 then
              ts:RemoveItem(player, moneyId, cur - 5000)
            elseif cur < 1000 then
              ts:GiveItem(player, moneyId, 1000 - cur)
            end
            ctx.data.eddiesBeforeKiwi = ts:GetItemQuantity(player, moneyId)
          end)
          Game.GetTeleportationFacility():Teleport(player, Vector4.new(1657.2, -784.2, 53.84, 1.0), EulerAngles.new(0.0, 0.0, 90.0))
          return "done"
        end
      },
      {
        name = "trigger_kiwi_balcony_trap_207611",
        timeout = 10.0,
        run = function(ctx, elapsed)
          local e = helpers.getEncounterSystem()
          if not e then return "abort", "EncounterSystem unavailable" end
          local okHub, hubId = pcall(function() return e:GetActiveDialogHubID() end)
          if okHub and hubId == 207611 then
            local okConf, conf = pcall(function() return e:ConfirmLiveDialogHubChoice(207611, 0) end)
            addCheck(ctx, "kiwi_hub_207611_confirmed", okConf and conf == true, "conf=" .. tostring(conf))
            return "done"
          end
          if elapsed >= 9.0 then
            addCheck(ctx, "kiwi_hub_207611_confirmed", false, "hub=" .. tostring(hubId))
            return "abort", "Kiwi hub 207611 did not open"
          end
          return "wait", "hub=" .. tostring(hubId)
        end
      },
      waitDelayStep("wait_kiwi_vo_002_phase2", 2.5, 25),
      {
        name = "walk_away_12m_from_kiwi_balcony",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          local fb = helpers.getFeedbackSystem()
          local player = Game.GetPlayer()
          if not e or not fb or not player then return "abort", "Missing systems" end
          local okTr, trDbg = pcall(function() return e:GetMotelTrapsDebugState() end)
          local okVo, voDbg = pcall(function() return fb:GetLastVoiceDebugState() end)
          addCheck(ctx, "kiwi_phase2_vo_002",
            (hasAnchoredToken(tostring(trDbg), "kiwiPhase=2") or hasAnchoredToken(tostring(trDbg), "kiwiPhase=3"))
              and string.find(tostring(voDbg), "Edgerunners2076_VO_kiwi_002", 1, true) ~= nil,
            tostring(trDbg) .. " | " .. tostring(voDbg))
          Game.GetTeleportationFacility():Teleport(player, Vector4.new(1645.0, -784.2, 53.84, 1.0), EulerAngles.new(0.0, 0.0, 180.0))
          return "done"
        end
      },
      {
        name = "wait_kiwi_pity_knockout_vik_tp",
        timeout = 24.0,
        run = function(ctx, elapsed)
          local e = helpers.getEncounterSystem()
          local player = Game.GetPlayer()
          if not e or not player then return "abort", "Missing systems" end
          local done = getFact("edgerunners_kiwi_balcony_trap_done")
          local pity = getFact("edgerunners_kiwi_netdriver_pity")
          local delta = getFact("edgerunners_kiwi_netdriver_delta")
          local okTr, trDbg = pcall(function() return e:GetMotelTrapsDebugState() end)
          local trStr = tostring(trDbg or "")
          local pos = player:GetWorldPosition()
          local distVik = math.sqrt((pos.x - (-1544.5)) ^ 2 + (pos.y - 1231.0) ^ 2)
          if done == 1 and distVik <= 20.0 and hasAnchoredToken(trStr, "kiwiPhase=0") then
            local eddiesAfter = 0
            pcall(function()
              eddiesAfter = Game.GetTransactionSystem():GetItemQuantity(player, MarketSystem.Money())
            end)
            local okFmt, fmt = pcall(function() return e:FormatKiwiDynamicSmsPreview("Delta={AMOUNT}") end)
            addCheck(ctx, "kiwi_pity_vik_and_dynamic_sms",
              pity == 1 and delta == 10 and eddiesAfter == (ctx.data.eddiesBeforeKiwi or 0) + 10
                and okFmt and string.find(tostring(fmt), "10", 1, true) ~= nil,
              string.format("pity=%d delta=%d eddies=%d->%d fmt=%s %s", pity, delta, ctx.data.eddiesBeforeKiwi or -1, eddiesAfter, tostring(fmt), trStr))
            return "done"
          end
          if elapsed >= 22.0 then
            addCheck(ctx, "kiwi_pity_vik_and_dynamic_sms", false, string.format("done=%d distVik=%.1fm %s", done, distVik, trStr))
            return "done"
          end
          return "wait", string.format("done=%d distVik=%.1fm %s", done, distVik, trStr)
        end
      },
      preCleanupScreenshotStep(helpers, "motel_romance_traps_edgecases"),
      {
        name = "return_to_rebecca_for_flatline_trap",
        timeout = 10.0,
        run = function(ctx, elapsed)
          local c = helpers.getCastSystem()
          local player = Game.GetPlayer()
          local tp = Game.GetTeleportationFacility()
          if not c or not player or not tp then return "abort", "CastSystem/Player/TeleportationFacility unavailable" end
          local okSnap, snapActive = pcall(function() return c:IsGroundSnapActive() end)
          if okSnap and snapActive and elapsed < 9.5 then
            return "wait", "waiting_vik_ground_snap_clear"
          end
          tp:Teleport(player, Vector4.new(1628.26, -775.43, 49.98, 1.0), EulerAngles.new(0.0, 0.0, -53.0))
          return "done"
        end
      },
      waitTeleportArrivalStep(helpers, function() return 1628.26, -775.43 end, 25.0, 25.0),
      waitDelayStep("settle_return_to_motel_for_rebecca", 2.0, 20),
      {
        name = "approach_and_confirm_rebecca_207610",
        timeout = 24.0,
        run = function(ctx, elapsed)
          local e = helpers.getEncounterSystem()
          local c = helpers.getCastSystem()
          local player = Game.GetPlayer()
          if not e or not c or not player then return "abort", "Missing systems" end
          local okR, reb = pcall(function() return c:GetLiveRebeccaPuppet() end)
          local rebLive = (okR and reb ~= nil)
          local okAtt, rebAttached = pcall(function() return rebLive and reb:IsAttached() or false end)
          local attached = (okAtt and rebAttached == true)
          local dR, dZ = -1.0, -1.0
          local nearMotel = false
          local rp = nil
          if rebLive then
            local okRp, pos = pcall(function() return reb:GetWorldPosition() end)
            if okRp and pos then
              rp = pos
              local dxM = rp.x - 1628.26
              local dyM = rp.y - (-775.43)
              nearMotel = math.sqrt(dxM * dxM + dyM * dyM) <= 50.0
              local pp = player:GetWorldPosition()
              if pp then
                local dx = pp.x - rp.x
                local dy = pp.y - rp.y
                dR = math.sqrt(dx * dx + dy * dy)
                dZ = math.abs(pp.z - rp.z)
              end
            end
          end

          local okHub, hubId = pcall(function() return e:GetActiveDialogHubID() end)
          if okHub and hubId == 207610 then
            ctx.data.embersBeforeReb = getFact("edgerunners_faraday_trace_killed")
            local okConf, conf = pcall(function() return e:ConfirmLiveDialogHubChoice(207610, 0) end)
            addCheck(ctx, "rebecca_hub_207610_confirmed", okConf and conf == true, "conf=" .. tostring(conf))
            return "done"
          end

          if rebLive and attached and nearMotel and rp then
            if not ctx.data.movedToReb then
              ctx.data.movedToReb = true
              ctx.data.movedToRebAt = elapsed
              Game.GetTeleportationFacility():Teleport(player, Vector4.new(rp.x + 1.1, rp.y, rp.z, 1.0), EulerAngles.new(0.0, 0.0, 180.0))
              return "wait", "moved_to_rebecca"
            elseif not ctx.data.reclosedToReb and (elapsed - (ctx.data.movedToRebAt or 0.0)) >= 2.0 and dR > 2.0 then
              ctx.data.reclosedToReb = true
              Game.GetTeleportationFacility():Teleport(player, Vector4.new(rp.x + 1.1, rp.y, rp.z, 1.0), EulerAngles.new(0.0, 0.0, 180.0))
              return "wait", "reclosed_to_rebecca"
            end
          end

          if elapsed >= 23.0 then
            local okCmb, inCombat = pcall(function() return player:IsInCombat() end)
            local okReu, reuDbg = pcall(function() return e:GetMotelReunionDebugState() end)
            addCheck(ctx, "rebecca_hub_207610_confirmed", false, string.format(
              "rebLive=%s attached=%s nearMotel=%s dR=%.2f dZ=%.2f inCombat=%s hub=%s %s",
              tostring(rebLive), tostring(attached), tostring(nearMotel), dR, dZ,
              tostring(okCmb and inCombat), tostring(hubId), tostring(okReu and reuDbg or "")))
            return "done"
          end
          return "wait", string.format("rebLive=%s attached=%s dR=%.2f hub=%s", tostring(rebLive), tostring(attached), dR, tostring(hubId))
        end
      },
      waitDelayStep("wait_rebecca_shotgun_flatline", 4.3, 40),
      {
        name = "verify_rebecca_flatline_and_cleanup",
        run = function(ctx)
          local fb = helpers.getFeedbackSystem()
          local e = helpers.getEncounterSystem()
          local player = Game.GetPlayer()
          local okVo, voDbg = pcall(function() return fb and fb:GetLastVoiceDebugState() or "" end)
          local okFb, fbDbg = pcall(function() return fb and fb:GetTrapFeedbackDebugState() or "" end)
          local pDead = false
          pcall(function() pDead = player and player:IsDead() or false end)
          local embersAfter = getFact("edgerunners_faraday_trace_killed")
          local rebTriggered = hasAnchoredToken(tostring(fbDbg), "rebCreditsPending=true")
            or hasAnchoredToken(tostring(fbDbg), "faradayCreditsActive=true")
            or pDead
          addCheck(ctx, "rebecca_shotgun_flatline_no_embers_mutation",
            string.find(tostring(voDbg), "Edgerunners2076_VO_rebecca_003", 1, true) ~= nil
              and rebTriggered
              and embersAfter == (ctx.data.embersBeforeReb or 0),
            tostring(fbDbg) .. " dead=" .. tostring(pDead) .. " | " .. tostring(voDbg))
          if fb then pcall(function() fb:ClearFaradayCreditsState() end) end
          if e then pcall(function() e:CleanupAllEncounters() end) end
          return "done"
        end
      }
    }
  end

  -- =========================================================================
  -- 31. psycho_nonlethal_and_walk_edgecases (Loop 5, S1_Act1_PreAfterlife)
  -- =========================================================================
  if name == "psycho_nonlethal_and_walk_edgecases" then
    return {
      {
        name = "tp_lucy_approach_indoor_safe",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          local c = helpers.getCastSystem()
          if not e or not c then return "abort", "Missing systems" end
          c:TeleportToLucyApproach()
          return "done"
        end
      },
      waitTeleportArrivalStep(helpers, function() return -660.01, 850.10 end, 30.0, 25.0),
      {
        name = "step_into_lucy_sighting_and_nonlethal_ko",
        timeout = 18.0,
        run = function(ctx, elapsed)
          local e = helpers.getEncounterSystem()
          local c = helpers.getCastSystem()
          local player = Game.GetPlayer()
          if not e or not c or not player then return "abort", "Missing systems" end
          if not ctx.data.steppedIn and elapsed >= 1.5 then
            ctx.data.steppedIn = true
            c:TeleportToIndoorSafe(-645.0, 884.0, 19.91, -25.0)
            return "wait", "stepped_within_18m"
          end
          local failed = getFact("edgerunners_lucy_psycho_failed")
          local okVis, visDbg = pcall(function() return c:GetCastVisualDebugState(1) end)
          local okL, lucy = pcall(function() return c:GetLiveLucyPuppet() end)
          if failed == 1 and okL and lucy and hasAnchoredToken(tostring(visDbg), "app=lucy_edgerunner") then
            addCheck(ctx, "lucy_sighting_failed_hoodie_app", true, tostring(visDbg))
            pcall(function()
              Game.GetStatusEffectSystem():ApplyStatusEffect(lucy:GetEntityID(), TweakDBID.new("BaseStatusEffect.Unconscious"))
            end)
            local okP, pDbg = pcall(function() return e:GetPsychoEdgeDebugState() end)
            ctx.data.lucyHangAtKo = tonumber(string.match(tostring(pDbg or ""), "lucyHang=([%d%.%-]+)")) or 0.0
            return "done"
          end
          if elapsed >= 17.0 then
            addCheck(ctx, "lucy_sighting_failed_hoodie_app", false, string.format("failed=%d %s", failed, tostring(visDbg)))
            return "abort", "Lucy sighting did not trigger"
          end
          return "wait", string.format("failed=%d %s", failed, tostring(visDbg))
        end
      },
      waitDelayStep("observe_lucy_ko_hang_halts", 2.2, 22),
      {
        name = "verify_lucy_ko_alive_and_move_away_100m",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          local c = helpers.getCastSystem()
          if not e or not c then return "abort", "Missing systems" end
          local dead = getFact("edgerunners_lucy_dead")
          local okP, pDbg = pcall(function() return e:GetPsychoEdgeDebugState() end)
          local pStr = tostring(pDbg or "")
          local hangNow = tonumber(string.match(pStr, "lucyHang=([%d%.%-]+)")) or 0.0
          addCheck(ctx, "lucy_nonlethal_ko_halts_walk_and_alive",
            dead == 0 and hasAnchoredToken(pStr, "lucyWalk=false") and math.abs(hangNow - (ctx.data.lucyHangAtKo or 0.0)) < 0.75,
            string.format("dead=%d hang=%.2f->%.2f %s", dead, ctx.data.lucyHangAtKo or -1, hangNow, pStr))
          c:TeleportToGroundSafe(-754.0, 995.0, 22.0, 0.0)
          return "done"
        end
      },
      waitTeleportArrivalStep(helpers, function() return -754.0, 995.0 end, 30.0, 20.0),
      waitDelayStep("settle_lucy_despawn_95m", 2.0, 20),
      {
        name = "verify_lucy_despawned_and_tp_all_foods_rebecca",
        run = function(ctx)
          local c = helpers.getCastSystem()
          if not c then return "abort", "CastSystem unavailable" end
          local okL, lucy = pcall(function() return c:GetLiveLucyPuppet() end)
          local dead = getFact("edgerunners_lucy_dead")
          addCheck(ctx, "lucy_despawned_beyond_95m_alive",
            (not okL or lucy == nil) and dead == 0,
            string.format("lucyLive=%s dead=%d", tostring(lucy ~= nil), dead))
          c:TeleportToGroundSafe(-735.5, 2160.0, 53.05, 67.0)
          return "done"
        end
      },
      waitTeleportArrivalStep(helpers, function() return -735.5, 2160.0 end, 120.0, 25.0),
      waitDelayStep("settle_all_foods_rebecca_stream", 2.0, 20),
      {
        name = "wait_all_foods_rebecca_and_kill_for_guts",
        timeout = 26.0,
        run = function(ctx, elapsed)
          local e = helpers.getEncounterSystem()
          local c = helpers.getCastSystem()
          local player = Game.GetPlayer()
          if not e or not c or not player then return "abort", "Missing systems" end
          local okR, reb = pcall(function() return c:GetLiveRebeccaPuppet() end)
          local okP, pDbg = pcall(function() return e:GetPsychoEdgeDebugState() end)
          local pStr = tostring(pDbg or "")
          if okR and reb and not reb:IsDead() then
            if not ctx.data.movedNearAllFoodsReb then
              ctx.data.movedNearAllFoodsReb = true
              ctx.data.movedNearRebAt = elapsed
              local rp = reb:GetWorldPosition()
              Game.GetTeleportationFacility():Teleport(player, Vector4.new(rp.x + 2.0, rp.y, rp.z, 1.0), EulerAngles.new(0.0, 0.0, 180.0))
              return "wait", "settling_before_rebecca_kill"
            end
            if elapsed < (ctx.data.movedNearRebAt or 0) + 0.6 then
              return "wait", "waiting_rebecca_guts_equip"
            end
            pcall(function() reb:Kill(player, false, false) end)
            return "done"
          end
          if elapsed >= 25.0 then
            local okS, snap = pcall(function() return e:BuildLiveDebugSnapshot() end)
            local sShort = okS and string.sub(string.gsub(tostring(snap), "\n", " | "), 1, 450) or ""
            addCheck(ctx, "all_foods_rebecca_spawned", false, pStr .. " || " .. sShort)
            return "abort", "All Foods Rebecca did not spawn"
          end
          return "wait", pStr
        end
      },
      waitDelayStep("settle_rebecca_guts_and_regina_warn", 2.0, 20),
      {
        name = "verify_guts_single_drop_and_fastforward_regina_warn",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          local m = helpers.getMortalitySystem()
          local player = Game.GetPlayer()
          if not e or not m or not player then return "abort", "Missing systems" end
          local rebDead = getFact("edgerunners_rebecca_dead")
          local warnAct = getFact("edgerunners_regina_lucy_warn_active")
          local okP, pDbg = pcall(function() return e:GetPsychoEdgeDebugState() end)
          local okCnt, gutsCnt = pcall(function() return m:CountNearbyGutsDrops(25.0) end)
          local okLastId, lastId = pcall(function() return m:GetLastGutsDropEntityID() end)
          local hasDropId = okLastId and lastId ~= nil and EntityID.IsDefined(lastId)
          addCheck(ctx, "rebecca_single_guts_drop_and_regina_warn",
            rebDead == 1 and warnAct == 1 and hasAnchoredToken(tostring(pDbg), "rebKillHandled=true")
              and ((okCnt and gutsCnt == 1) or (hasDropId and (not okCnt or gutsCnt <= 1))),
            string.format("rebDead=%d warnAct=%d gutsCnt=%s hasDropId=%s %s", rebDead, warnAct, tostring(gutsCnt), tostring(hasDropId), tostring(pDbg)))
          -- Fast-forward countdown to 1s so real OnReginaLucyWarningTick fires organically, then move to verified 4-lane ring road (zero PreventionFreeArea, <5m to road) for Revenge Ambush vehicle spawn
          setFact("edgerunners_regina_lucy_warn_sec_left", 1)
          Game.GetTeleportationFacility():Teleport(player, Vector4.new(-1516.0, 268.0, 10.0, 1.0), EulerAngles.new(0.0, 0.0, 105.0))
          return "done"
        end
      },
      waitTeleportArrivalStep(helpers, function() return -1516.0, 268.0 end, 30.0, 20.0),
      {
        name = "wait_organic_revenge_ambush_lucy_netrunner",
        timeout = 28.0,
        run = function(ctx, elapsed)
          local e = helpers.getEncounterSystem()
          if not e then return "abort", "EncounterSystem unavailable" end
          local okP, pDbg = pcall(function() return e:GetPsychoEdgeDebugState() end)
          local pStr = tostring(pDbg or "")
          local revState = parseIntField(pStr, "revState") or 0
          local attempts = getFact("edgerunners_revenge_ambush_attempts")
          local warnSent = getFact("edgerunners_regina_lucy_warn_sent")
          if revState >= 1 and hasAnchoredToken(pStr, "revVehLive=true") and hasAnchoredToken(pStr, "revLucyLive=true") then
            local okH, hoodie = pcall(function() return e:IsLucyHoodieEncounterActive() end)
            local revLucyApp = "None"
            pcall(function()
              local rl = e:GetLiveRevengeLucyPuppet()
              if rl then revLucyApp = NameToString(rl:GetCurrentAppearanceName()) end
            end)
            addCheck(ctx, "organic_revenge_ambush_lucy_netrunner",
              attempts >= 1 and warnSent == 1 and okH and hoodie == false and revLucyApp == "lucy_netrunner",
              string.format("attempts=%d warnSent=%d hoodie=%s revLucyApp=%s %s", attempts, warnSent, tostring(hoodie), revLucyApp, pStr))
            return "done"
          end
          if elapsed >= 27.0 then
            addCheck(ctx, "organic_revenge_ambush_lucy_netrunner", false, string.format("attempts=%d warnSent=%d %s", attempts, warnSent, pStr))
            return "done"
          end
          return "wait", string.format("warnSent=%d %s", warnSent, pStr)
        end
      },
      preCleanupScreenshotStep(helpers, "psycho_nonlethal_and_walk_edgecases"),
      {
        name = "cleanup_psycho_edgecases",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          if e then pcall(function() e:CleanupAllEncounters() end) end
          return "done"
        end
      }
    }
  end

  -- =========================================================================
  -- 32. apartment_raid_and_config_edgecases (Loop 6, S1_Act1_PreAfterlife)
  -- =========================================================================
  if name == "apartment_raid_and_config_edgecases" then
    return {
      {
        name = "tp_h10_exterior_hallway_first",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          local c = helpers.getCastSystem()
          if not e or not c then return "abort", "Missing systems" end
          ctx.data.origAptMaxTacOff = getFact("edgerunners_cfg_apt_maxtac_off")
          ctx.data.origMortalRomOff = getFact("edgerunners_cfg_mortal_romances_off")
          -- H10 exterior hallway outside door
          c:TeleportToIndoorSafe(-1395.0, 1265.0, 123.06, 0.0)
          return "done"
        end
      },
      waitTeleportArrivalStep(helpers, function() return -1395.0, 1265.0 end, 25.0, 20.0),
      waitDelayStep("settle_h10_exterior", 1.5, 15),
      {
        name = "verify_exterior_strict_idx_minus1_and_enter_h10",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          local c = helpers.getCastSystem()
          if not e or not c then return "abort", "Missing systems" end
          local okR, rDbg = pcall(function() return e:GetApartmentRaidDebugState() end)
          local rStr = tostring(rDbg or "")
          addCheck(ctx, "h10_exterior_no_strict_interior_no_raid",
            hasAnchoredToken(rStr, "strictIdx=-1") and hasAnchoredToken(rStr, "raidPending=false"),
            rStr)
          c:TeleportToIndoorSafe(-1382.20, 1270.59, 123.06, 0.0)
          return "done"
        end
      },
      waitTeleportArrivalStep(helpers, function() return -1382.20, 1270.59 end, 12.0, 20.0),
      {
        name = "wait_h10_interior_bot_alone_and_arm_ozob_raid",
        timeout = 15.0,
        run = function(ctx, elapsed)
          local e = helpers.getEncounterSystem()
          local c = helpers.getCastSystem()
          if not e or not c then return "abort", "Missing systems" end
          local okR, rDbg = pcall(function() return e:GetApartmentRaidDebugState() end)
          local okB, bDbg = pcall(function() return e:GetH10BoxingBotDebugState() end)
          local rStr = tostring(rDbg or "")
          local bStr = tostring(bDbg or "")
          if hasAnchoredToken(rStr, "strictIdx=0")
            and hasAnchoredToken(bStr, "exists=true")
            and hasAnchoredToken(bStr, "trackedCount=1") then
            addCheck(ctx, "h10_strict_interior_single_bot_zero_raid_alone",
              hasAnchoredToken(rStr, "hasPartner=false")
                and hasAnchoredToken(rStr, "hasOzob=false")
                and hasAnchoredToken(rStr, "raidPending=false")
                and hasAnchoredToken(bStr, "dupCount=0"),
              rStr .. " | " .. bStr)

            local okTab, hasConfigTab = pcall(function() return e:HasNearbyApartmentConfigTab(15.0) end)
            addCheck(ctx, "h10_computer_2076_config_tab_exposed", okTab and hasConfigTab == true, "tab=" .. tostring(hasConfigTab))
            return "done"
          end
          if elapsed >= 14.0 then
            addCheck(ctx, "h10_strict_interior_single_bot_zero_raid_alone", false, rStr .. " | " .. bStr)
            return "abort", "H10 boxing bot did not spawn inside strict interior"
          end
          return "wait", rStr .. " | " .. bStr
        end
      },
      {
        name = "open_h10_computer_2076_config_from_mails",
        timeout = 10.0,
        run = function(ctx, elapsed)
          local player = Game.GetPlayer()
          local tp = Game.GetTeleportationFacility()
          local lastCtrl = helpers.getLastComputerCtrl and helpers.getLastComputerCtrl() or nil
          if not lastCtrl then
            if elapsed >= 9.0 then
              addCheck(ctx, "h10_computer_2076_config_panel_rendered", false, "lastComputerCtrl=nil")
              return "done"
            end
            return "wait", "waiting_computer_ctrl"
          end
          ctx.data.origCfgEmbers = getFact("edgerunners_cfg_embers_trap_off")
          ctx.data.origCfgVendors = getFact("edgerunners_cfg_mortal_vendors_off")
          -- Frame V directly facing H10's desk computer monitor
          if player and tp then
            local framed = false
            pcall(function()
              local owner = lastCtrl:GetOwner()
              if owner then
                local cPos = owner:GetWorldPosition()
                local camX, camY, camZ = -1385.95, cPos.y, 123.07
                local dx = cPos.x - camX
                local dy = cPos.y - camY
                local atan2 = math.atan2 or math.atan
                local yawDeg = math.deg(atan2(-dx, dy))
                tp:Teleport(player, Vector4.new(camX, camY, camZ, 1.0), EulerAngles.new(0.0, 0.0, yawDeg))
                local cam = player:GetFPPCameraComponent()
                if cam then
                  cam:SetLocalOrientation(EulerAngles.new(0.0, -8.0, 0.0):ToQuat())
                end
                framed = true
              end
            end)
            if not framed then
              tp:Teleport(player, Vector4.new(-1385.95, 1273.15, 123.07, 1.0), EulerAngles.new(0.0, 0.0, 90.0))
            end
          end
          -- Wake H10 computer and open MESSAGES first, then let windowOpen_16x9 complete naturally
          pcall(function() lastCtrl:WakeAndShowMails() end)
          return "done"
        end
      },
      waitDelayStep("wait_mails_window_open_anim", 1.0, 10),
      {
        name = "click_2076_config_tab_from_open_mails",
        run = function(ctx)
          local lastCtrl = helpers.getLastComputerCtrl and helpers.getLastComputerCtrl() or nil
          if lastCtrl then
            pcall(function() lastCtrl:ClickEr2076ConfigTab() end)
          end
          return "done"
        end
      },
      waitDelayStep("wait_2076_config_window_anim", 1.2, 12),
      {
        name = "verify_2076_config_panel_state",
        run = function(ctx)
          local lastCtrl = helpers.getLastComputerCtrl and helpers.getLastComputerCtrl() or nil
          if not lastCtrl then
            addCheck(ctx, "h10_computer_2076_config_panel_rendered", false, "lastComputerCtrl=nil")
            return "done"
          end
          local okUi, uiDbg = pcall(function() return lastCtrl:GetEr2076UiDebugState() end)
          local uiStr = okUi and tostring(uiDbg) or ("err:" .. tostring(uiDbg))
          local rendered = okUi
            and hasAnchoredToken(uiStr, "panelVis=true")
            and hasAnchoredToken(uiStr, "winVis=true")
            and hasAnchoredToken(uiStr, "winOpen=true")
            and hasAnchoredToken(uiStr, "pending=false")
            and hasAnchoredToken(uiStr, "hitCount=6")
            and hasAnchoredToken(uiStr, "panelIdx=0")
            and string.find(uiStr, "panelSize=0x0", 1, true) == nil
            and string.find(uiStr, "frameSize=0x0", 1, true) == nil
            and string.find(uiStr, "hit0Size=0x0", 1, true) == nil
          addCheck(ctx, "h10_computer_2076_config_panel_rendered", rendered, uiStr)
          return "done"
        end
      },
      capturePhaseScreenshotStep(helpers, "apartment_raid_and_config_edgecases", "computer_2076_config"),
      {
        name = "verify_2076_config_live_preset_toggle_and_arm_ozob",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          local c = helpers.getCastSystem()
          local lastCtrl = helpers.getLastComputerCtrl and helpers.getLastComputerCtrl() or nil
          if lastCtrl then
            setFact("edgerunners_cfg_embers_trap_off", 1)
            setFact("edgerunners_cfg_mortal_romances_off", 1)
            setFact("edgerunners_cfg_apt_maxtac_off", 1)
            setFact("edgerunners_cfg_mortal_vendors_off", 1)
            pcall(function() lastCtrl:RefreshEdgerunnersConfigUI() end)
            local okCas, casDbg = pcall(function() return lastCtrl:GetEr2076UiDebugState() end)
            local casStr = okCas and tostring(casDbg) or ("err:" .. tostring(casDbg))
            -- Restore baseline facts
            setFact("edgerunners_cfg_embers_trap_off", ctx.data.origCfgEmbers or 0)
            setFact("edgerunners_cfg_mortal_romances_off", ctx.data.origMortalRomOff or 0)
            setFact("edgerunners_cfg_apt_maxtac_off", ctx.data.origAptMaxTacOff or 0)
            setFact("edgerunners_cfg_mortal_vendors_off", ctx.data.origCfgVendors or 0)
            pcall(function() lastCtrl:RefreshEdgerunnersConfigUI() end)
            addCheck(ctx, "h10_computer_2076_config_preset_live_refresh",
              okCas and string.find(casStr, "MODE: FILTHY CASUAL", 1, true) ~= nil,
              casStr)
          else
            addCheck(ctx, "h10_computer_2076_config_preset_live_refresh", false, "lastComputerCtrl=nil")
          end
          if not e or not c then return "abort", "Missing systems" end
          -- Turn CfgAptMaxTacOff ON, arm Ozob Stage-2 invite for H10, step out & back in
          pcall(function() e:ApplyAptMaxTacToggle(true) end)
          setFact("edgerunners_ozob_dead", 0)
          setFact("edgerunners_ozob_romance_unlocked", 1)
          setFact("edgerunners_ozob_romance_active", 1)
          setFact("edgerunners_ozob_apt_idx", 0)
          setFact("edgerunners_ozob_hangout_stage", 2)
          c:TeleportToIndoorSafe(-1395.0, 1265.0, 123.06, 0.0)
          return "done"
        end
      },
      waitTeleportArrivalStep(helpers, function() return -1395.0, 1265.0 end, 25.0, 15.0),
      waitDelayStep("brief_exit_before_ozob_reenter", 1.0, 10),
      {
        name = "reenter_h10_for_ozob_raid",
        run = function(ctx)
          local c = helpers.getCastSystem()
          if not c then return "abort", "CastSystem unavailable" end
          c:TeleportToIndoorSafe(-1382.20, 1270.59, 123.06, 0.0)
          return "done"
        end
      },
      waitTeleportArrivalStep(helpers, function() return -1382.20, 1270.59 end, 12.0, 15.0),
      {
        name = "wait_ozob_raid_pending_and_verify_toggle_immunity",
        timeout = 12.0,
        run = function(ctx, elapsed)
          local e = helpers.getEncounterSystem()
          if not e then return "abort", "EncounterSystem unavailable" end
          local stage = getFact("edgerunners_ozob_hangout_stage")
          local okR, rDbg = pcall(function() return e:GetApartmentRaidDebugState() end)
          local rStr = tostring(rDbg or "")
          if stage == 3 and hasAnchoredToken(rStr, "hasOzob=true")
            and hasAnchoredToken(rStr, "raidPending=true")
            and hasAnchoredToken(rStr, "isOzob=true") then
            -- Re-applying CfgAptMaxTacOff MUST NOT cancel Ozob's raid
            pcall(function() e:ApplyAptMaxTacToggle(true) end)
            local okR2, rDbg2 = pcall(function() return e:GetApartmentRaidDebugState() end)
            local rStr2 = tostring(rDbg2 or "")
            addCheck(ctx, "ozob_raid_bypasses_cfg_apt_maxtac_off",
              hasAnchoredToken(rStr2, "raidPending=true") and hasAnchoredToken(rStr2, "isOzob=true"),
              rStr2)
            return "done"
          end
          if elapsed >= 11.0 then
            addCheck(ctx, "ozob_raid_bypasses_cfg_apt_maxtac_off", false, string.format("stage=%d %s", stage, rStr))
            return "abort", "Ozob apartment raid did not arm"
          end
          return "wait", string.format("stage=%d %s", stage, rStr)
        end
      },
      {
        name = "wait_ozob_maxtac_breach_10s",
        timeout = 15.0,
        run = function(ctx, elapsed)
          local e = helpers.getEncounterSystem()
          if not e then return "abort", "EncounterSystem unavailable" end
          local okR, rDbg = pcall(function() return e:GetApartmentRaidDebugState() end)
          local okB, bDbg = pcall(function() return e:GetH10BoxingBotDebugState() end)
          local rStr = tostring(rDbg or "")
          local bStr = tostring(bDbg or "")
          local aliveMt = parseIntField(rStr, "aliveMaxTac") or 0
          if hasAnchoredToken(rStr, "raidActive=true") and aliveMt >= 4 and hasAnchoredToken(bStr, "trackedCount=0") then
            local stars = 0
            pcall(function() stars = Game.GetPreventionSystem():GetHeatStageAsInt() end)
            addCheck(ctx, "ozob_raid_breached_4_maxtac_zero_stars_bot_despawned",
              stars == 0,
              string.format("stars=%d %s | %s", stars, rStr, bStr))
            return "done"
          end
          if elapsed >= 14.0 then
            addCheck(ctx, "ozob_raid_breached_4_maxtac_zero_stars_bot_despawned", false, rStr .. " | " .. bStr)
            return "done"
          end
          return "wait", rStr
        end
      },
      preCleanupScreenshotStep(helpers, "apartment_raid_and_config_edgecases"),
      {
        name = "verify_mortal_romances_toggle_and_2day_cd_and_cleanup",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          local m = helpers.getMortalitySystem()
          if e and m then
            -- Mortal romances toggle round-trip (matches ComputerInkGameController: set fact then ApplyMortalRomancesToggle)
            local origPanamDead = getFact("edgerunners_panam_dead")
            setFact("edgerunners_panam_dead", 1)
            setFact("edgerunners_cfg_mortal_romances_off", 1)
            pcall(function() m:ApplyMortalRomancesToggle(true) end)
            local offFlag = getFact("edgerunners_cfg_mortal_romances_off")
            local revivedPanam = getFact("edgerunners_panam_dead")
            setFact("edgerunners_cfg_mortal_romances_off", 0)
            pcall(function() m:ApplyMortalRomancesToggle(false) end)
            local onFlag = getFact("edgerunners_cfg_mortal_romances_off")
            setFact("edgerunners_panam_dead", origPanamDead)
            addCheck(ctx, "mortal_romances_toggle_roundtrip", offFlag == 1 and revivedPanam == 0 and onFlag == 0,
              string.format("off=%d revivedPanam=%d on=%d", offFlag, revivedPanam, onFlag))

            -- 2-day GameTime cooldown expiry check
            local okAdv, advDet = advanceGameTimeSeconds(2 * 86400 + 3600)
            addCheck(ctx, "apt_raid_2day_clock_advance", okAdv, advDet)

            pcall(function() e:ApplyAptMaxTacToggle((ctx.data.origAptMaxTacOff or 0) ~= 0) end)
            pcall(function() m:ApplyMortalRomancesToggle((ctx.data.origMortalRomOff or 0) ~= 0) end)
            pcall(function() e:CleanupApartmentRaidEncounter() end)
            pcall(function() e:CleanupAllEncounters() end)
          end
          return "done"
        end
      }
    }
  end

  -- =========================================================================
  -- 33. save_reload_mid_encounter_resilience (Loop 7, S3_PreCorpoPlaza_PostBadlands)
  -- =========================================================================
  if name == "save_reload_mid_encounter_resilience" then
    local steps = {
      {
        name = "prepare_crowd_and_trigger_corpo_plaza_organically",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          local st = helpers.getStateSystem()
          local player = Game.GetPlayer()
          local tp = Game.GetTeleportationFacility()
          if not e or not st or not player or not tp then return "abort", "Missing systems" end
          local okPre, preDbg = pcall(function() return e:GetCorpoPlazaTrafficDebugState() end)
          local preStr = tostring(preDbg or "")
          ctx.data.origGfx = parseIntField(preStr, "gfxIdx") or 2
          ctx.data.origGmpl = parseIntField(preStr, "gmplIdx") or 2
          if ctx.data.origGfx == 0 or ctx.data.origGmpl == 0 then
            pcall(function() st:SetCrowdDensityForTest(2, 2) end)
          end
          tp:Teleport(player, Vector4.new(-1516.0, 268.0, 10.0, 1.0), EulerAngles.new(0.0, 0.0, 105.0))
          return "done"
        end
      },
      waitTeleportArrivalStep(helpers, function() return -1516.0, 268.0 end, 25.0, 25.0),
      waitDelayStep("settle_save_reload_corpo_stream", 2.0, 20),
      {
        name = "wait_mid_fight_live_then_step_to_72m",
        timeout = 22.0,
        run = function(ctx, elapsed)
          local e = helpers.getEncounterSystem()
          local c = helpers.getCastSystem()
          if not e or not c then return "abort", "Missing systems" end
          local okAct, active = pcall(function() return e:IsCorpoPlazaActive() end)
          local okTr, trDbg = pcall(function() return e:GetCorpoPlazaTrafficDebugState() end)
          local trStr = tostring(trDbg or "")
          local attempted = getFact("edgerunners_smasher_attempted")
          if okAct and active == true and attempted == 1
            and hasAnchoredToken(trStr, "gfxIdx=0")
            and hasAnchoredToken(trStr, "suvLive=true")
            and hasAnchoredToken(trStr, "avLive=true") then
            addCheck(ctx, "pre_quicksave_mid_fight_active", true, trStr)
            -- Pacify Smasher and all nearby Corpo Plaza hostiles, then step ~129m out (< 150m retreat limit) so V exits combat cleanly while Corpo Plaza stays live
            pcall(function()
              local player = Game.GetPlayer()
              local ses = Game.GetStatusEffectSystem()
              local sm = c:GetLiveSmasherPuppet()
              if sm and ses then
                ses:ApplyStatusEffect(sm:GetEntityID(), TweakDBID.new("GameplayRestriction.NoCombat"))
                ses:ApplyStatusEffect(sm:GetEntityID(), TweakDBID.new("GameplayRestriction.NoMovement"))
              end
              local tgt = Game.GetTargetingSystem()
              if player and tgt and ses then
                local q = TSQ_ALL()
                q.testedSet = TargetingSet.Complete
                q.maxDistance = 120.0
                local parts = tgt:GetTargetParts(player, q)
                if type(parts) == "table" then
                  for _, part in ipairs(parts) do
                    local comp = TS_TargetPartInfo.GetComponent(part)
                    local ent = comp and comp:GetEntity() or nil
                    if ent and ent:IsA("NPCPuppet") and not ent:IsDead() then
                      ses:ApplyStatusEffect(ent:GetEntityID(), TweakDBID.new("GameplayRestriction.NoCombat"))
                      ses:ApplyStatusEffect(ent:GetEntityID(), TweakDBID.new("GameplayRestriction.NoMovement"))
                      local ttc = ent:GetTargetTrackerComponent()
                      if ttc then ttc:ClearThreats() end
                    end
                  end
                end
              end
            end)
            c:TeleportToGroundSafe(-1435.0, 268.0, 7.2, 180.0)
            return "done"
          end
          if elapsed >= 21.0 then
            addCheck(ctx, "pre_quicksave_mid_fight_active", false, trStr .. " att=" .. tostring(attempted))
            return "abort", "Mid-fight Corpo Plaza did not activate"
          end
          return "wait", trStr
        end
      },
      waitTeleportArrivalStep(helpers, function() return -1435.0, 268.0 end, 25.0, 15.0),
      {
        name = "wait_out_of_combat_and_quicksave",
        timeout = 22.0,
        run = function(ctx, elapsed)
          local player = Game.GetPlayer()
          local st = helpers.getStateSystem()
          local c = helpers.getCastSystem()
          local e = helpers.getEncounterSystem()
          if not player or not st or not c or not e then return "abort", "Missing systems" end
          if not ctx.data.releasedMissionLock then
            ctx.data.releasedMissionLock = true
            ctx.data.lockReleasedAt = elapsed
            pcall(function() e:ReleaseActiveMissionLock() end)
            return "wait", "released_mission_lock"
          end
          local okSnap, snapAct = pcall(function() return c:IsGroundSnapActive() end)
          if okSnap and snapAct then
            return "wait", "ground_snap_active"
          end
          if elapsed < 2.0 or (elapsed - (ctx.data.lockReleasedAt or 0)) < 1.5 then
            return "wait", "settling_after_lock_release"
          end
          local okC, inCombat = pcall(function() return player:IsInCombat() end)
          local okLock, locked = pcall(function() return st:IsSavingLocked() end)
          if okC and not inCombat and okLock and not locked then
            local okQs, reason = helpers.triggerQuickSave()
            if okQs then
              addCheck(ctx, "mid_encounter_quicksave_dispatched", true, tostring(reason))
              return "done"
            end
            if elapsed >= 21.0 then
              addCheck(ctx, "mid_encounter_quicksave_dispatched", false, tostring(reason))
              return "abort", "QuickSave failed: " .. tostring(reason)
            end
            return "wait", "quicksave_retry:" .. tostring(reason)
          end
          if elapsed >= 21.0 then
            addCheck(ctx, "mid_encounter_quicksave_dispatched", false,
              string.format("inCombat=%s locked=%s", tostring(inCombat), tostring(locked)))
            return "abort", "Could not settle out of combat for QuickSave"
          end
          return "wait", string.format("inCombat=%s locked=%s", tostring(inCombat), tostring(locked))
        end
      },
      waitDelayStep("quicksave_pre_retry_gap", 1.2, 12),
      {
        name = "idempotent_quicksave_safety_retry",
        run = function(ctx)
          pcall(function() helpers.triggerQuickSave() end)
          return "done"
        end
      },
      waitDelayStep("flush_quicksave_to_disk", 3.5, 35)
    }

    -- Reload the freshly written QuickSave while encounter/SUV/AV are live (proves OnDetach() zero crash!)
    helpers.appendLoadSaveSteps(steps, "latest_quicksave", 90.0)

    table.insert(steps, {
      name = "verify_post_reload_onrestored_and_reenter_corpo_plaza",
      run = function(ctx)
        local e = helpers.getEncounterSystem()
        local c = helpers.getCastSystem()
        if not e or not c then return "abort", "Missing systems post-reload" end
        local snapGfx = getFact("edgerunners_snap_crowd_gfx")
        local snapGmpl = getFact("edgerunners_snap_crowd_gmpl")
        local farEvac = getFact("edgerunners_faraday_evac_active")
        local okLock, modLock = pcall(function() return e:IsModWeaponLockoutActiveNow() end)
        local okAl, alDbg = pcall(function() return e:GetAfterlifeAndLootDebugState() end)
        local alStr = tostring(alDbg or "")
        addCheck(ctx, "post_reload_onrestored_clean_and_respawn_armed",
          snapGfx == 0 and snapGmpl == 0 and farEvac == 0
            and okLock and modLock == false
            and hasAnchoredToken(alStr, "needsCorpoRespawn=true"),
          string.format("snap=%d/%d evac=%d lock=%s %s", snapGfx, snapGmpl, farEvac, tostring(modLock), alStr))
        local player = Game.GetPlayer()
        local tp = Game.GetTeleportationFacility()
        if player and tp then
          tp:Teleport(player, Vector4.new(-1548.0, 275.0, 10.0, 1.0), EulerAngles.new(0.0, 0.0, 145.0))
        else
          c:TeleportToGroundSafe(-1548.0, 275.0, 10.0, 145.0)
        end
        return "done"
      end
    })
    table.insert(steps, waitTeleportArrivalStep(helpers, function() return -1548.0, 275.0 end, 25.0, 25.0))
    table.insert(steps, waitDelayStep("settle_post_reload_corpo_relaunch", 2.0, 20))
    table.insert(steps, {
      name = "wait_organic_corpo_plaza_relaunch_after_reload",
      timeout = 24.0,
      run = function(ctx, elapsed)
        local e = helpers.getEncounterSystem()
        local c = helpers.getCastSystem()
        if not e or not c then return "abort", "Missing systems" end
        local okAct, active = pcall(function() return e:IsCorpoPlazaActive() end)
        local okAl, alDbg = pcall(function() return e:GetAfterlifeAndLootDebugState() end)
        local okTr, trDbg = pcall(function() return e:GetCorpoPlazaTrafficDebugState() end)
        local okD, david = pcall(function() return c:GetLiveDavidPuppet() end)
        local okS, smasher = pcall(function() return c:GetLiveSmasherPuppet() end)
        local alStr = tostring(alDbg or "")
        local trStr = tostring(trDbg or "")
        local davidLive = (okD and david ~= nil)
        local smasherLive = (okS and smasher ~= nil)
        if okAct and active == true
          and hasAnchoredToken(alStr, "needsCorpoRespawn=false")
          and hasAnchoredToken(trStr, "gfxIdx=0")
          and hasAnchoredToken(trStr, "suvLive=true")
          and hasAnchoredToken(trStr, "avLive=true")
          and davidLive and smasherLive then
          addCheck(ctx, "post_reload_organic_corpo_plaza_relaunch", true,
            string.format("david=%s smasher=%s %s | %s", tostring(davidLive), tostring(smasherLive), alStr, trStr))
          return "done"
        end
        if elapsed >= 23.0 then
          addCheck(ctx, "post_reload_organic_corpo_plaza_relaunch", false,
            string.format("david=%s smasher=%s %s | %s", tostring(davidLive), tostring(smasherLive), alStr, trStr))
          return "done"
        end
        return "wait", string.format("david=%s smasher=%s %s", tostring(davidLive), tostring(smasherLive), alStr)
      end
    })
    table.insert(steps, preCleanupScreenshotStep(helpers, "save_reload_mid_encounter_resilience"))
    table.insert(steps, {
      name = "cleanup_save_reload_resilience",
      run = function(ctx)
        local e = helpers.getEncounterSystem()
        local st = helpers.getStateSystem()
        if e then pcall(function() e:CleanupAllEncounters() end) end
        if st and ctx.data.origGfx and ctx.data.origGmpl then
          pcall(function() st:SetCrowdDensityForTest(ctx.data.origGfx, ctx.data.origGmpl) end)
        end
        return "done"
      end
    })
    return steps
  end

  -- =========================================================================
  -- 34. embers_trap_and_steve_branches (Loop 8, S4_PreEmbers_q115 / S5_Q204)
  -- =========================================================================
  if name == "embers_trap_and_steve_branches" then
    return {
      {
        name = "detect_branch_and_prepare",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          local c = helpers.getCastSystem()
          if not e or not c then return "abort", "Missing systems" end
          local isS5 = (getFact("q204_active") >= 1 or getFact("edgerunners_q204_opt_out") >= 1)
          ctx.data.branch = isS5 and "s5_steve" or "s4_embers"
          ctx.metrics.branch = ctx.data.branch
          if isS5 then
            setFact("edgerunners_q204_opt_out", 2)
            pcall(function() e:RestoreWorldAfterEndingOptOut() end)
            setFact("edgerunners_steve_dead", 0)
            setFact("q204_var_guitar_bought", 0)
            setFact("q204_guitar_01_chosen", 0)
            c:TeleportToGroundSafe(-2460.01, -2445.25, 16.79, 0.0)
          else
            ctx.data.origEmbersOff = getFact("edgerunners_cfg_embers_trap_off")
            setFact("edgerunners_cfg_embers_trap_off", 1)
            c:TeleportToIndoorSafe(-1793.9, -536.4, 11.45, 0.0)
          end
          return "done"
        end
      },
      waitTeleportArrivalStep(helpers, function(ctx)
        if ctx.data.branch == "s5_steve" then return -2460.01, -2445.25 end
        return -1793.9, -536.4
      end, 25.0, 25.0),
      waitDelayStep("settle_branch_arrival", 2.0, 20),
      {
        name = "run_branch_phase1",
        timeout = 22.0,
        run = function(ctx, elapsed)
          local e = helpers.getEncounterSystem()
          local fb = helpers.getFeedbackSystem()
          local c = helpers.getCastSystem()
          if not e or not fb or not c then return "abort", "Missing systems" end

          if ctx.data.branch == "s4_embers" then
            -- S4 Phase 1: CfgEmbersTrapOff = 1 -> real GoToFloor MUST NOT trigger trap
            local okEs, esDbg = pcall(function() return e:GetEndgameAndSteveDebugState() end)
            local esStr = tostring(esDbg or "")
            local okD1, dispatched = pcall(function() return e:DispatchCurrentElevatorGoToFloor() end)
            local okFb, fbDbg = pcall(function() return fb:GetTrapFeedbackDebugState() end)
            local okEs2, esDbg2 = pcall(function() return e:GetEndgameAndSteveDebugState() end)
            addCheck(ctx, "embers_trap_off_bypasses_gotofloor",
              hasAnchoredToken(esStr, "embersActive=false")
                and hasAnchoredToken(tostring(esDbg2), "embersTriggered=false")
                and hasAnchoredToken(tostring(fbDbg), "traceActive=false"),
              string.format("dispatched=%s %s | %s", tostring(okD1 and dispatched), tostring(esDbg2), tostring(fbDbg)))
            -- Now enable trap and re-dispatch GoToFloor
            setFact("edgerunners_cfg_embers_trap_off", 0)
            local okEsOn, esOn = pcall(function() return e:GetEndgameAndSteveDebugState() end)
            local okD2, dispatchedOn = pcall(function() return e:DispatchCurrentElevatorGoToFloor() end)
            ctx.data.embersDispatchedOn = (okD2 and dispatchedOn == true)
            addCheck(ctx, "embers_trap_armed_and_gotofloor_sent",
              hasAnchoredToken(tostring(esOn), "embersActive=true") and ctx.data.embersDispatchedOn,
              string.format("dispatchedOn=%s %s", tostring(ctx.data.embersDispatchedOn), tostring(esOn)))
            return "done"
          else
            -- S5 Phase 1: Steve crying workspot (no guitar)
            local okEs, esDbg = pcall(function() return e:GetEndgameAndSteveDebugState() end)
            local okSt, steve = pcall(function() return c:GetLiveStevePuppet() end)
            local esStr = tostring(esDbg or "")
            if hasAnchoredToken(esStr, "steveSpawned=true") and okSt and steve
              and string.find(esStr, "#edgerunners_steve_stairs_cry", 1, true) ~= nil then
              addCheck(ctx, "steve_no_guitar_cry_workspot", true, esStr)
              Game.GetTeleportationFacility():Teleport(Game.GetPlayer(), Vector4.new(-2335.0, -2445.0, 18.0, 1.0), EulerAngles.new(0.0, 0.0, 0.0))
              return "done"
            end
            if elapsed >= 21.0 then
              addCheck(ctx, "steve_no_guitar_cry_workspot", false, esStr)
              return "abort", "Steve cry workspot did not spawn"
            end
            return "wait", esStr
          end
        end
      },
      waitDelayStep("branch_phase2_settle", 4.0, 35),
      {
        name = "run_branch_phase2",
        timeout = 22.0,
        run = function(ctx, elapsed)
          local e = helpers.getEncounterSystem()
          local fb = helpers.getFeedbackSystem()
          local c = helpers.getCastSystem()
          if not e or not fb or not c then return "abort", "Missing systems" end

          if ctx.data.branch == "s4_embers" then
            local killed = getFact("edgerunners_faraday_trace_killed")
            local blockDeath = getFact("block_death_menu")
            local trig = getFact("edgerunners_faraday_credits_trigger")
            local okFb, fbDbg = pcall(function() return fb:GetTrapFeedbackDebugState() end)
            local okEs, esDbg = pcall(function() return e:GetEndgameAndSteveDebugState() end)
            local fbStr = tostring(fbDbg or "")
            local armed = (blockDeath == 1) or (trig >= 1) or hasAnchoredToken(fbStr, "faradayCreditsActive=true")
            local okNow = hasAnchoredToken(tostring(esDbg), "embersTriggered=true") and killed == 1 and armed
            if not okNow and elapsed < 10.0 then
              return "wait", string.format("embers_trace_wait killed=%d blockDeath=%d trig=%d", killed, blockDeath, trig)
            end
            addCheck(ctx, "embers_trap_trace_killed_and_burnout_armed",
              okNow,
              string.format("killed=%d blockDeath=%d trig=%d %s | %s", killed, blockDeath, trig, tostring(esDbg), fbStr))
            return "done"
          else
            -- S5 Phase 2: wait for despawn > 80m, then respawn with Deluze guitar
            if not ctx.data.s5ReturnedDeluze then
              local okEs, esDbg = pcall(function() return e:GetEndgameAndSteveDebugState() end)
              local esStr0 = tostring(esDbg or "")
              if not hasAnchoredToken(esStr0, "steveSpawned=false") then
                if elapsed >= 8.0 then
                  addCheck(ctx, "steve_despawned_beyond_90m", false, esStr0)
                  ctx.data.s5ReturnedDeluze = true
                else
                  return "wait", "waiting_steve_despawn " .. esStr0
                end
              else
                addCheck(ctx, "steve_despawned_beyond_90m", true, esStr0)
                ctx.data.s5ReturnedDeluze = true
              end
              setFact("q204_var_guitar_bought", 1)
              setFact("q204_guitar_01_chosen", 1)
              Game.GetTeleportationFacility():Teleport(Game.GetPlayer(), Vector4.new(-2460.01, -2445.25, 16.79, 1.0), EulerAngles.new(0.0, 0.0, 0.0))
              return "wait", "returning_for_deluze"
            end
            local okEs, esDbg = pcall(function() return e:GetEndgameAndSteveDebugState() end)
            local okSt, steve = pcall(function() return c:GetLiveStevePuppet() end)
            local esStr = tostring(esDbg or "")
            if hasAnchoredToken(esStr, "steveSpawned=true") and okSt and steve
              and string.find(esStr, "#edgerunners_steve_stairs_guitar", 1, true) ~= nil
              and hasAnchoredToken(esStr, "steveGuitar=deluze") then
              addCheck(ctx, "steve_deluze_guitar_workspot", true, esStr)
              Game.GetTeleportationFacility():Teleport(Game.GetPlayer(), Vector4.new(-2335.0, -2445.0, 18.0, 1.0), EulerAngles.new(0.0, 0.0, 0.0))
              return "done"
            end
            if elapsed >= 21.0 then
              addCheck(ctx, "steve_deluze_guitar_workspot", false, esStr)
              return "done"
            end
            return "wait", esStr
          end
        end
      },
      waitDelayStep("branch_phase3_settle", 2.0, 20),
      {
        name = "run_branch_phase3_tensor_and_perm_death",
        timeout = 18.0,
        run = function(ctx, elapsed)
          if ctx.data.branch ~= "s5_steve" then return "done" end
          local e = helpers.getEncounterSystem()
          local c = helpers.getCastSystem()
          local player = Game.GetPlayer()
          if not e or not c or not player then return "abort", "Missing systems" end
          if not ctx.data.s5ReturnedTensor then
            local okEs0, esDbg0 = pcall(function() return e:GetEndgameAndSteveDebugState() end)
            if not hasAnchoredToken(tostring(esDbg0 or ""), "steveSpawned=false") and elapsed < 6.0 then
              return "wait", "waiting_deluze_despawn"
            end
            ctx.data.s5ReturnedTensor = true
            setFact("q204_guitar_01_chosen", 0)
            Game.GetTeleportationFacility():Teleport(player, Vector4.new(-2460.01, -2445.25, 16.79, 1.0), EulerAngles.new(0.0, 0.0, 0.0))
            return "wait", "returning_for_tensor"
          end
          local okEs, esDbg = pcall(function() return e:GetEndgameAndSteveDebugState() end)
          local okSt, steve = pcall(function() return c:GetLiveStevePuppet() end)
          local esStr = tostring(esDbg or "")
          if not ctx.data.s5KilledSteve and hasAnchoredToken(esStr, "steveSpawned=true") and okSt and steve
            and string.find(esStr, "#edgerunners_steve_stairs_guitar", 1, true) ~= nil
            and hasAnchoredToken(esStr, "steveGuitar=tensor") then
            addCheck(ctx, "steve_tensor_guitar_workspot", true, esStr)
            ctx.data.s5KilledSteve = true
            pcall(function() steve:Kill(player, false, false) end)
            return "wait", "steve_killed"
          end
          if ctx.data.s5KilledSteve and not ctx.data.s5LeftAfterKill and getFact("edgerunners_steve_dead") == 1 then
            ctx.data.s5LeftAfterKill = true
            ctx.data.s5LeftAt = elapsed
            Game.GetTeleportationFacility():Teleport(player, Vector4.new(-2335.0, -2445.0, 18.0, 1.0), EulerAngles.new(0.0, 0.0, 0.0))
            return "wait", "left_after_steve_kill"
          end
          if ctx.data.s5LeftAfterKill and not ctx.data.s5ReturnedAfterKill and elapsed >= (ctx.data.s5LeftAt or 0) + 2.5 then
            ctx.data.s5ReturnedAfterKill = true
            ctx.data.s5ReturnedAt = elapsed
            Game.GetTeleportationFacility():Teleport(player, Vector4.new(-2460.01, -2445.25, 16.79, 1.0), EulerAngles.new(0.0, 0.0, 0.0))
            return "wait", "returned_after_steve_kill"
          end
          if ctx.data.s5ReturnedAfterKill and elapsed >= (ctx.data.s5ReturnedAt or 0) + 2.5 then
            local sDead = getFact("edgerunners_steve_dead")
            local okSt2, steve2 = pcall(function() return c:GetLiveStevePuppet() end)
            addCheck(ctx, "steve_permanently_dead_after_return",
              sDead == 1 and hasAnchoredToken(esStr, "steveSpawned=false") and (not okSt2 or steve2 == nil),
              string.format("dead=%d live=%s %s", sDead, tostring(steve2 ~= nil), esStr))
            return "done"
          end
          if elapsed >= 17.0 then
            addCheck(ctx, "steve_permanently_dead_after_return", false, esStr)
            return "done"
          end
          return "wait", esStr
        end
      },
      preCleanupScreenshotStep(helpers, "embers_trap_and_steve_branches"),
      {
        name = "cleanup_embers_and_steve_branches",
        run = function(ctx)
          local fb = helpers.getFeedbackSystem()
          local e = helpers.getEncounterSystem()
          if ctx.data.branch == "s4_embers" then
            setFact("edgerunners_cfg_embers_trap_off", ctx.data.origEmbersOff or 0)
            if fb then
              pcall(function() fb:ClearFaradayCreditsState() end)
              pcall(function() fb:SanitizePlayerRestrictionsOnLoad() end)
            end
          end
          if e then pcall(function() e:CleanupAllEncounters() end) end
          return "done"
        end
      }
    }
  end

  return nil
end

return Scenarios
