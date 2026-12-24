-- Automated GITL scenario definitions for Edgerunners 2076 (CET 1.39.0).
-- Loaded by tools/cet_dev_harness/init.lua via require("scenarios").
-- Zero module-scoped enum lookups (no EdgerunnersCastRole.*) and zero static-on-instance calls.

local Scenarios = {}

Scenarios.catalog = {
  weapon_lockout_hygiene          = { destructive = false },
  lucy_tp_clearance               = { destructive = false },
  h10_bot_and_raid                = { destructive = true  },
  ozob_apt_sandwich               = { destructive = true  },
  rebecca_guts_and_revenge        = { destructive = true  },
  motel_reunion_and_traps         = { destructive = true  },
  config_toggles_and_resurrection = { destructive = true  },
  epilogue_optout_restore         = { destructive = true  },
  badlands_extraction_timers      = { destructive = true  }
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
  return string.find(str, token .. "%f[%s%z]") ~= nil
end

local function waitGroundSnapStep(helpers, timeoutSec)
  return {
    name = "wait_ground_snap",
    timeout = timeoutSec or 12.0,
    run = function(ctx, elapsed, dt, ticks)
      if elapsed < 0.5 or ticks < 10 then
        return "wait", "snap_grace"
      end
      local c = helpers.getCastSystem()
      if not c then return "abort", "CastSystem unavailable" end
      local okSnap, snapActive = pcall(function() return c:IsGroundSnapActive() end)
      if not okSnap then return "abort", "IsGroundSnapActive error: " .. tostring(snapActive) end
      if snapActive then
        return "wait", "ground_snap_active"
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

local function preCleanupScreenshotStep(helpers, scenarioName)
  return {
    name = "pre_cleanup_screenshot",
    timeout = 5.0,
    run = function(ctx, elapsed)
      if not ctx.data.shotRequested then
        ctx.data.shotRequested = true
        helpers.requestScreenshot(ctx.taskId, scenarioName, "pre_cleanup")
        return "wait", "waiting_screenshot_ack"
      end
      if helpers.consumeScreenshotAck(ctx.taskId) then
        return "done"
      end
      if elapsed >= 4.0 then
        -- Non-fatal if no runner is listening for pre-cleanup screenshot
        return "done"
      end
      return "wait", "waiting_screenshot_ack"
    end
  }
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
      waitGroundSnapStep(helpers, 12.0),
      waitDelayStep("settle_lucy", 2.0, 25),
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
      waitGroundSnapStep(helpers, 10.0),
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
          setFact("edgerunners_ozob_hangout_stage", 2)
          setFact("edgerunners_ozob_apt_idx", 0)
          local c = helpers.getCastSystem()
          if not c then return "abort", "CastSystem unavailable" end
          c:TeleportToIndoorSafe(-1382.20, 1270.59, 123.06, 0.0)
          return "done"
        end
      },
      waitGroundSnapStep(helpers, 10.0),
      {
        name = "wait_ozob_sandwich_attach",
        timeout = 16.0,
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          if not e then return "abort", "EncounterSystem unavailable" end
          local st = e:GetOzobSandwichDebugState()
          if hasAnchoredToken(st, "ozobLive=true") and hasAnchoredToken(st, "slotHasBig=true") then
            ctx.metrics.ozobBeforeDrop = st
            addCheck(ctx, "ozob_slot_has_big_sandwich", true, st)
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
          local okDrop, dropRet = pcall(function() return e:DevDropOzobApartmentBigSandwich() end)
          if not okDrop then
            return "abort", "DevDropOzobApartmentBigSandwich error: " .. tostring(dropRet)
          end
          addCheck(ctx, "dev_drop_invoked", dropRet == true, "returned=" .. tostring(dropRet))
          return "done"
        end
      },
      waitDelayStep("settle_ozob_drop", 1.0, 15),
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
          local dropZ = e:GetLastOzobSandwichDropZ()
          local floorZ = ctx.data.ozobFloorZ
          local dz = math.abs(dropZ - floorZ)
          ctx.metrics.dropZ = dropZ
          ctx.metrics.ozobFloorZ = floorZ
          ctx.metrics.dropDeltaZ = dz
          addCheck(ctx, "sandwich_indoor_floor_z", dropZ > -90000.0 and dz <= 0.35,
            string.format("dropZ=%.2f ozobFloorZ=%.2f deltaZ=%.2f (<=0.35)", dropZ, floorZ, dz))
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
      waitGroundSnapStep(helpers, 12.0),
      {
        name = "wait_rebecca_spawn",
        timeout = 16.0,
        run = function(ctx)
          local c = helpers.getCastSystem()
          if not c then return "abort", "CastSystem unavailable" end
          local reb = c:GetLiveRebeccaPuppet()
          if reb and not reb:IsDead() then
            ctx.data.reb = reb
            addCheck(ctx, "rebecca_spawned", true, "live")
            return "done"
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
          local c = helpers.getCastSystem()
          if not c then return "abort", "CastSystem unavailable" end
          c:TeleportToGroundSafe(1628.26, -775.43, 49.98, -53.0)
          return "done"
        end
      },
      waitGroundSnapStep(helpers, 12.0),
      waitDelayStep("settle_motel_reunion", 3.5, 40),
      preCleanupScreenshotStep(helpers, "motel_reunion_and_traps"),
      {
        name = "assert_motel_reunion",
        run = function(ctx)
          local e = helpers.getEncounterSystem()
          if not e then return "abort", "EncounterSystem unavailable" end
          local st = e:GetMotelReunionDebugState()
          ctx.metrics.motelReunion = st
          addCheck(ctx, "reunion_spawned", hasAnchoredToken(st, "reunionSpawned=true"), st)
          local suvDestroyed = getFact("edgerunners_getaway_suv_destroyed")
          local suvExpected = (suvDestroyed == 0)
          local suvHas = hasAnchoredToken(st, "suvSpawned=true")
          addCheck(ctx, "suv_parity", suvHas == suvExpected, string.format("suvSpawned=%s destroyedFact=%d", tostring(suvHas), suvDestroyed))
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
      waitGroundSnapStep(helpers, 10.0),
      waitDelayStep("settle_vik_clinic", 2.0, 25),
      {
        name = "toggle_and_assert_real_protection",
        run = function(ctx)
          local m = helpers.getMortalitySystem()
          local e = helpers.getEncounterSystem()
          local player = Game.GetPlayer()
          if not m or not e or not player then return "abort", "Missing player/Mortality/EncounterSystem" end
          local gi = player:GetGame()

          local sampleVendor = m:GetSampleTrackedVendorPuppet()
          if not sampleVendor then
            addCheck(ctx, "sample_vendor_found", false, "No live tracked vendor puppet found near Vik's Clinic")
            return "done"
          end
          addCheck(ctx, "sample_vendor_found", true, "tracked vendor puppet acquired")

          local origRom = getFact("edgerunners_cfg_mortal_romances_off")
          local origVen = getFact("edgerunners_cfg_mortal_vendors_off")
          local origApt = getFact("edgerunners_cfg_apt_maxtac_off")

          -- Turn vendor mortality OFF -> vendor MUST become protected
          setFact("edgerunners_cfg_mortal_vendors_off", 1)
          m:ApplyMortalVendorsToggle(gi, true)
          local okProtOn, protWhenOff = pcall(function() return m:IsNpcProtectedByMortality(sampleVendor) end)
          addCheck(ctx, "vendor_protected_when_mortality_off", okProtOn and protWhenOff == true, "protected=" .. tostring(protWhenOff))

          -- Turn vendor mortality ON -> vendor protection MUST be stripped
          setFact("edgerunners_cfg_mortal_vendors_off", 0)
          m:ApplyMortalVendorsToggle(gi, false)
          local okProtOff, protWhenOn = pcall(function() return m:IsNpcProtectedByMortality(sampleVendor) end)
          addCheck(ctx, "vendor_mortal_when_mortality_on", okProtOff and protWhenOn == false, "protected=" .. tostring(protWhenOn))

          -- Restore original config flags
          setFact("edgerunners_cfg_mortal_romances_off", origRom)
          setFact("edgerunners_cfg_mortal_vendors_off", origVen)
          setFact("edgerunners_cfg_apt_maxtac_off", origApt)
          m:ApplyMortalRomancesToggle(gi, origRom == 1)
          m:ApplyMortalVendorsToggle(gi, origVen == 1)
          e:ApplyAptMaxTacToggle(origApt == 1)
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
          setFact("edgerunners_override_picked_up", 0)
          setFact("edgerunners_extraction_outcome", 0)
          setFact("edgerunners_ghost_ping_active", 0)
          st:StartBadlandsExtraction()
          local okLock, savingLocked = pcall(function() return st:IsSavingLocked() end)
          addCheck(ctx, "saving_locked_during_extraction", okLock and savingLocked == true, "IsSavingLocked=" .. tostring(savingLocked))
          st:CompleteBadlandsExtraction()
          local ghostPing = getFact("edgerunners_ghost_ping_active")
          local outcome1 = getFact("edgerunners_extraction_outcome")
          st:CompleteBadlandsExtraction()
          local outcome2 = getFact("edgerunners_extraction_outcome")
          addCheck(ctx, "ghost_ping_activated", ghostPing == 1, "ghost_ping=" .. tostring(ghostPing))
          addCheck(ctx, "extraction_outcome_idempotent", outcome1 == outcome2 and outcome1 ~= 0,
            string.format("outcome1=%d outcome2=%d", outcome1, outcome2))
          return "done"
        end
      }
    }
  end

  return nil
end

return Scenarios
