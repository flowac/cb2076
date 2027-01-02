# Targeted Offline & Live GITL Test Selector for Edgerunners 2076 (Windows PowerShell 5.1)
param(
    [string[]]$Files = @(),
    [switch]$RunLive,
    [switch]$DryRun,
    [switch]$SkipOffline,
    [string]$GameDir = "C:\Program Files (x86)\Steam\steamapps\common\Cyberpunk 2077",
    [string]$SavedGamesDir = (Join-Path $env:USERPROFILE "Saved Games\CD Projekt Red\Cyberpunk 2077"),
    [string]$CetModName = ""
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Path $PSScriptRoot -Parent

function Get-NormalizedChangedFiles {
    param([string[]]$ExplicitFiles)
    $rawList = New-Object System.Collections.Generic.List[string]
    if ($null -ne $ExplicitFiles -and $ExplicitFiles.Count -gt 0) {
        foreach ($entry in $ExplicitFiles) {
            if ([string]::IsNullOrWhiteSpace($entry)) { continue }
            foreach ($part in ($entry -split ",")) {
                $trimmed = $part.Trim()
                if (-not [string]::IsNullOrWhiteSpace($trimmed)) {
                    $rawList.Add(($trimmed -replace "\\", "/")) | Out-Null
                }
            }
        }
    } else {
        try {
            $gitOut = & git -C $RepoRoot status --porcelain 2>$null
            if ($LASTEXITCODE -eq 0 -and $null -ne $gitOut) {
                foreach ($line in @($gitOut)) {
                    if ([string]::IsNullOrWhiteSpace($line) -or $line.Length -lt 4) { continue }
                    $pathPart = $line.Substring(3).Trim()
                    if ($pathPart -match " -> ") {
                        $pathPart = ($pathPart -split " -> ")[-1].Trim()
                    }
                    $pathPart = $pathPart.Trim('"') -replace "\\", "/"
                    if (-not [string]::IsNullOrWhiteSpace($pathPart)) {
                        $rawList.Add($pathPart) | Out-Null
                    }
                }
            }
        } catch {
            Write-Warning "git status unavailable; pass -Files explicitly to target specific paths."
        }
    }
    return @($rawList | Select-Object -Unique)
}

function Add-BatchScenarios {
    param(
        [System.Collections.IDictionary]$Batches,
        [string]$Fixture,
        [string[]]$Scenarios
    )
    if (-not $Batches.Contains($Fixture)) {
        $Batches[$Fixture] = New-Object System.Collections.Generic.List[string]
    }
    foreach ($sc in $Scenarios) {
        if (-not $Batches[$Fixture].Contains($sc)) {
            $Batches[$Fixture].Add($sc) | Out-Null
        }
    }
}

$changedFiles = @(Get-NormalizedChangedFiles -ExplicitFiles $Files)
$needPhase1 = $false
$needSelfTest = $false
$liveBatches = [ordered]@{}

if ($changedFiles.Count -eq 0) {
    Write-Host "[TARGETED] No changed files detected (or none passed). Defaulting to offline verification gates."
    $needPhase1 = $true
    $needSelfTest = $true
}

foreach ($f in $changedFiles) {
    $fl = $f.ToLowerInvariant()

    if ($fl -match "\.reds$|\.yaml$|\.xl$|\.archive$|onscreens\.json$|edgerunners2076\.journal\.json$|build_.*archive\.ps1$|build_voice_pack\.ps1$|verify_phase1\.ps1$|check_repo_hygiene\.ps1$|\.gitignore$|agents\.md$|docs/.*\.md$") {
        $needPhase1 = $true
    }
    if ($fl -match "run_live_tests\.ps1$|run_targeted_tests\.ps1$|cet_dev_harness/") {
        $needSelfTest = $true
    }

    if ($fl -match "edgerunnersencountersystem\.reds$|edgerunnersconfig\.reds$|edgerunners2076_h10_desk") {
        Add-BatchScenarios -Batches $liveBatches -Fixture "S1_Act1_PreAfterlife" -Scenarios @("weapon_lockout_hygiene", "lucy_tp_clearance", "h10_bot_and_raid", "rebecca_guts_and_revenge", "johnny_pill_vanilla_spotcheck", "kiwi_afterlife_to_vik_loop", "psycho_nonlethal_and_walk_edgecases", "apartment_raid_and_config_edgecases")
        Add-BatchScenarios -Batches $liveBatches -Fixture "S2_PostKiwi_PreBadlands" -Scenarios @("ozob_apt_sandwich", "badlands_extraction_timers", "badlands_gauntlet_to_s3_loop")
        Add-BatchScenarios -Batches $liveBatches -Fixture "S3_PreCorpoPlaza_PostBadlands" -Scenarios @("s3_timer_bars", "faraday_trauma_av", "corpo_plaza_organic_arrival", "corpo_plaza_crowd_throttle", "motel_reunion_and_traps", "corpo_plaza_full_resolution_loop", "motel_romance_traps_edgecases", "save_reload_mid_encounter_resilience")
        Add-BatchScenarios -Batches $liveBatches -Fixture "S4_PreEmbers_q115" -Scenarios @("embers_trap_and_steve_branches")
        Add-BatchScenarios -Batches $liveBatches -Fixture "S5_Q204_Bus_Or_StevesDad" -Scenarios @("embers_trap_and_steve_branches")
    }
    if ($fl -match "edgerunnersencounterstage1\.reds$") {
        Add-BatchScenarios -Batches $liveBatches -Fixture "S1_Act1_PreAfterlife" -Scenarios @("weapon_lockout_hygiene", "lucy_tp_clearance", "rebecca_guts_and_revenge", "psycho_nonlethal_and_walk_edgecases")
    }
    if ($fl -match "edgerunnersencounterapartments\.reds$") {
        Add-BatchScenarios -Batches $liveBatches -Fixture "S1_Act1_PreAfterlife" -Scenarios @("weapon_lockout_hygiene", "h10_bot_and_raid", "johnny_pill_vanilla_spotcheck", "apartment_raid_and_config_edgecases")
    }
    if ($fl -match "edgerunnersencountercorpoandfaraday\.reds$") {
        Add-BatchScenarios -Batches $liveBatches -Fixture "S2_PostKiwi_PreBadlands" -Scenarios @("ozob_apt_sandwich", "badlands_gauntlet_to_s3_loop")
        Add-BatchScenarios -Batches $liveBatches -Fixture "S3_PreCorpoPlaza_PostBadlands" -Scenarios @("s3_timer_bars", "faraday_trauma_av", "corpo_plaza_organic_arrival", "corpo_plaza_crowd_throttle", "corpo_plaza_full_resolution_loop")
    }
    if ($fl -match "edgerunnersencountermotelandendgame\.reds$") {
        Add-BatchScenarios -Batches $liveBatches -Fixture "S3_PreCorpoPlaza_PostBadlands" -Scenarios @("motel_reunion_and_traps", "motel_romance_traps_edgecases")
        Add-BatchScenarios -Batches $liveBatches -Fixture "S4_PreEmbers_q115" -Scenarios @("embers_trap_and_steve_branches")
        Add-BatchScenarios -Batches $liveBatches -Fixture "S5_Q204_Bus_Or_StevesDad" -Scenarios @("post_ending_playability_spotcheck", "embers_trap_and_steve_branches")
    }
    if ($fl -match "edgerunnersencounterjournalanddebug\.reds$|edgerunnersworldhooks\.reds$") {
        Add-BatchScenarios -Batches $liveBatches -Fixture "S1_Act1_PreAfterlife" -Scenarios @("weapon_lockout_hygiene", "kiwi_afterlife_to_vik_loop", "johnny_pill_vanilla_spotcheck")
        Add-BatchScenarios -Batches $liveBatches -Fixture "S3_PreCorpoPlaza_PostBadlands" -Scenarios @("s3_timer_bars", "corpo_plaza_organic_arrival")
        Add-BatchScenarios -Batches $liveBatches -Fixture "S4_PreEmbers_q115" -Scenarios @("embers_trap_and_steve_branches")
    }
    if ($fl -match "edgerunnersterminalconfigui\.reds$") {
        Add-BatchScenarios -Batches $liveBatches -Fixture "S1_Act1_PreAfterlife" -Scenarios @("weapon_lockout_hygiene", "config_toggles_and_resurrection", "apartment_raid_and_config_edgecases")
    }
    if ($fl -match "edgerunnerscastsystem\.reds$|build_cast_archive\.ps1$|edgerunners_npcs\.yaml$") {
        Add-BatchScenarios -Batches $liveBatches -Fixture "S1_Act1_PreAfterlife" -Scenarios @("weapon_lockout_hygiene", "lucy_tp_clearance", "h10_bot_and_raid", "rebecca_guts_and_revenge", "psycho_nonlethal_and_walk_edgecases")
        Add-BatchScenarios -Batches $liveBatches -Fixture "S3_PreCorpoPlaza_PostBadlands" -Scenarios @("faraday_trauma_av", "motel_reunion_and_traps", "corpo_plaza_full_resolution_loop", "motel_romance_traps_edgecases")
    }
    if ($fl -match "edgerunnersfeedbacksystem\.reds$|edgerunnersstatesystem\.reds$|edgerunnersmortalitysystem\.reds$|edgerunnersmortalityrequests\.reds$|build_endgame_archive\.ps1$") {
        Add-BatchScenarios -Batches $liveBatches -Fixture "S1_Act1_PreAfterlife" -Scenarios @("weapon_lockout_hygiene", "voice_pack_parity", "config_toggles_and_resurrection", "johnny_pill_vanilla_spotcheck", "kiwi_afterlife_to_vik_loop", "apartment_raid_and_config_edgecases")
        Add-BatchScenarios -Batches $liveBatches -Fixture "S2_PostKiwi_PreBadlands" -Scenarios @("badlands_extraction_timers", "badlands_gauntlet_to_s3_loop")
        Add-BatchScenarios -Batches $liveBatches -Fixture "S3_PreCorpoPlaza_PostBadlands" -Scenarios @("s3_timer_bars", "faraday_trauma_av", "corpo_plaza_crowd_throttle", "corpo_plaza_full_resolution_loop", "motel_romance_traps_edgecases", "save_reload_mid_encounter_resilience")
        Add-BatchScenarios -Batches $liveBatches -Fixture "S4_PreEmbers_q115" -Scenarios @("weapon_lockout_hygiene", "epilogue_optout_restore", "embers_trap_and_steve_branches")
        Add-BatchScenarios -Batches $liveBatches -Fixture "S5_Q204_Bus_Or_StevesDad" -Scenarios @("weapon_lockout_hygiene", "post_ending_playability_spotcheck", "embers_trap_and_steve_branches")
    }
    if ($fl -match "build_audio_archive\.ps1$|build_voice_pack\.ps1$|edgerunners2076_voices_.*\.archive$|french-vanilla/|voice_mp3/|voice_txt/") {
        Add-BatchScenarios -Batches $liveBatches -Fixture "S1_Act1_PreAfterlife" -Scenarios @("weapon_lockout_hygiene", "voice_pack_parity")
    }
    if ($fl -match "build_journal_archive\.ps1$|edgerunners2076\.journal\.json$|onscreens\.json$|build_loc_archive\.ps1$|edgerunners2076\.xl$") {
        Add-BatchScenarios -Batches $liveBatches -Fixture "S1_Act1_PreAfterlife" -Scenarios @("lucy_tp_clearance", "johnny_pill_vanilla_spotcheck", "kiwi_afterlife_to_vik_loop")
        Add-BatchScenarios -Batches $liveBatches -Fixture "S2_PostKiwi_PreBadlands" -Scenarios @("badlands_gauntlet_to_s3_loop")
        Add-BatchScenarios -Batches $liveBatches -Fixture "S3_PreCorpoPlaza_PostBadlands" -Scenarios @("s3_timer_bars", "faraday_trauma_av", "corpo_plaza_organic_arrival")
        Add-BatchScenarios -Batches $liveBatches -Fixture "S5_Q204_Bus_Or_StevesDad" -Scenarios @("post_ending_playability_spotcheck")
    }
    if ($fl -match "cet_dev_harness/scenarios\.lua$|cet_dev_harness/init\.lua$") {
        Add-BatchScenarios -Batches $liveBatches -Fixture "S1_Act1_PreAfterlife" -Scenarios @("weapon_lockout_hygiene", "johnny_pill_vanilla_spotcheck", "kiwi_afterlife_to_vik_loop", "psycho_nonlethal_and_walk_edgecases", "apartment_raid_and_config_edgecases")
        Add-BatchScenarios -Batches $liveBatches -Fixture "S2_PostKiwi_PreBadlands" -Scenarios @("badlands_gauntlet_to_s3_loop")
        Add-BatchScenarios -Batches $liveBatches -Fixture "S3_PreCorpoPlaza_PostBadlands" -Scenarios @("faraday_trauma_av", "corpo_plaza_organic_arrival", "corpo_plaza_crowd_throttle", "corpo_plaza_full_resolution_loop", "motel_romance_traps_edgecases", "save_reload_mid_encounter_resilience")
        Add-BatchScenarios -Batches $liveBatches -Fixture "S4_PreEmbers_q115" -Scenarios @("embers_trap_and_steve_branches")
        Add-BatchScenarios -Batches $liveBatches -Fixture "S5_Q204_Bus_Or_StevesDad" -Scenarios @("post_ending_playability_spotcheck", "embers_trap_and_steve_branches")
    }
}

Write-Host "=== Edgerunners 2076 Targeted Test Plan ===" -ForegroundColor Cyan
Write-Host ("Changed files ({0}): {1}" -f $changedFiles.Count, $(if ($changedFiles.Count -gt 0) { $changedFiles -join ", " } else { "(none)" }))
Write-Host ("Offline gates: verify_phase1={0}, live_tests_selftest={1}" -f $needPhase1, $needSelfTest)
if ($liveBatches.Count -eq 0) {
    Write-Host "Live GITL batches: (none)"
} else {
    Write-Host "Live GITL batches:"
    foreach ($fx in $liveBatches.Keys) {
        Write-Host ("  - {0}: {1}" -f $fx, ($liveBatches[$fx] -join ", "))
    }
}

if ($DryRun) {
    Write-Host "[DRY-RUN] Plan computed cleanly; exiting 0." -ForegroundColor Green
    exit 0
}

if (-not $SkipOffline) {
    if ($needPhase1) {
        Write-Host "`n[OFFLINE] Running verify_phase1.ps1 -RunNegativeCompileTest -WolvenKitCheck..." -ForegroundColor Cyan
        & (Join-Path $PSScriptRoot "verify_phase1.ps1") -RunNegativeCompileTest -WolvenKitCheck
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    }
    if ($needSelfTest) {
        Write-Host "`n[OFFLINE] Running run_live_tests.ps1 -SelfTest..." -ForegroundColor Cyan
        & (Join-Path $PSScriptRoot "run_live_tests.ps1") -SelfTest
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    }
}

if ($RunLive -and $liveBatches.Count -gt 0) {
    $runnerPath = Join-Path $PSScriptRoot "run_live_tests.ps1"
    $cetModNameResolved = if (-not [string]::IsNullOrWhiteSpace($CetModName)) { $CetModName } else { "Edgerunners2076Dev" }
    $cetHarnessDir = Join-Path $GameDir ("bin\x64\plugins\cyber_engine_tweaks\mods\" + $cetModNameResolved)
    $heldResources = @()
    if (-not [string]::IsNullOrWhiteSpace($env:CP_LOCK_HELD_RESOURCES)) {
        $heldResources = @($env:CP_LOCK_HELD_RESOURCES -split "," | ForEach-Object { $_.Trim().ToLowerInvariant() } | Where-Object { $_ -ne "" })
    }
    $expectedBroker = [System.IO.Path]::GetFullPath((Join-Path $env:LOCALAPPDATA "cp_broker")).TrimEnd('\', '/')
    $alreadyHoldingAllLiveLocks = $false
    if (-not [string]::IsNullOrWhiteSpace($env:CP_LOCK_BROKER_ROOT) -and $heldResources.Count -gt 0) {
        $normHeldBroker = [System.IO.Path]::GetFullPath($env:CP_LOCK_BROKER_ROOT).TrimEnd('\', '/')
        if ($normHeldBroker.Equals($expectedBroker, [System.StringComparison]::OrdinalIgnoreCase)) {
            $sha = [System.Security.Cryptography.SHA256]::Create()
            try {
                $wtBytes = [System.Text.Encoding]::UTF8.GetBytes($RepoRoot.TrimEnd('\', '/').ToLowerInvariant())
                $wtHash = ([System.BitConverter]::ToString($sha.ComputeHash($wtBytes))).Replace('-', '').ToLowerInvariant().Substring(0, 16)
            } finally {
                $sha.Dispose()
            }
            $requiredLiveLocks = @("workspace:$wtHash", "desktop_ui", "game_runtime", "gpu_exclusive")
            $alreadyHoldingAllLiveLocks = $true
            foreach ($reqLock in $requiredLiveLocks) {
                if (-not ($heldResources -contains $reqLock)) {
                    $alreadyHoldingAllLiveLocks = $false
                    break
                }
            }
        }
    }
    $cpLockPath = [System.IO.Path]::GetFullPath((Join-Path $RepoRoot "tools\cp_lock.ps1"))
    if (-not $alreadyHoldingAllLiveLocks -and -not (Test-Path -LiteralPath $cpLockPath)) {
        throw "Shared host lock broker not found at '$cpLockPath'. Cannot run -RunLive without gitl_live_test locks."
    }

    if (-not $alreadyHoldingAllLiveLocks) {
        $cmdArgs = New-Object System.Collections.Generic.List[string]
        $cmdArgs.Add("C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe") | Out-Null
        $cmdArgs.Add("-NoProfile") | Out-Null
        $cmdArgs.Add("-NonInteractive") | Out-Null
        $cmdArgs.Add("-ExecutionPolicy") | Out-Null
        $cmdArgs.Add("Bypass") | Out-Null
        $cmdArgs.Add("-File") | Out-Null
        $cmdArgs.Add($PSCommandPath) | Out-Null
        $cmdArgs.Add("-RunLive") | Out-Null
        $cmdArgs.Add("-SkipOffline") | Out-Null
        $cmdArgs.Add("-GameDir") | Out-Null
        $cmdArgs.Add($GameDir) | Out-Null
        $cmdArgs.Add("-SavedGamesDir") | Out-Null
        $cmdArgs.Add($SavedGamesDir) | Out-Null
        $cmdArgs.Add("-Files") | Out-Null
        $cmdArgs.Add(($changedFiles -join ",")) | Out-Null
        if (-not [string]::IsNullOrWhiteSpace($CetModName)) {
            $cmdArgs.Add("-CetModName") | Out-Null
            $cmdArgs.Add($CetModName) | Out-Null
        }
        $cmdJson = ConvertTo-Json -InputObject @($cmdArgs) -Compress
        $cmdB64  = [System.Convert]::ToBase64String([System.Text.Encoding]::UTF8.GetBytes($cmdJson))
        Write-Host ("`n[LIVE] Acquiring gitl_live_test lock once for {0} fixture batch(es)..." -f $liveBatches.Count) -ForegroundColor Cyan
        & $cpLockPath run `
            -LockProfile "gitl_live_test" `
            -Worktree $RepoRoot `
            -GameDir $GameDir `
            -SavedGamesDir $SavedGamesDir `
            -CetHarnessDir $cetHarnessDir `
            -AcquireTimeoutSeconds 600 `
            -MaxRunSeconds 900 `
            -CommandBase64 $cmdB64
        if ($LASTEXITCODE -ne 0) {
            Write-Host ("[FAIL] Locked live test run failed (exit {0})." -f $LASTEXITCODE) -ForegroundColor Red
            exit $LASTEXITCODE
        }
    } else {
        foreach ($fx in $liveBatches.Keys) {
            $scList = @($liveBatches[$fx])
            Write-Host ("`n[LIVE] Running fixture '{0}' scenarios: {1}" -f $fx, ($scList -join ", ")) -ForegroundColor Cyan
            $invokeArgs = @{
                LaunchGame    = $true
                SaveFixture   = $fx
                Scenarios     = $scList
                ExitAfterRun  = $true
                GameDir       = $GameDir
                SavedGamesDir = $SavedGamesDir
            }
            if (-not [string]::IsNullOrWhiteSpace($CetModName)) {
                $invokeArgs["CetModName"] = $CetModName
            }
            & $runnerPath @invokeArgs
            if ($LASTEXITCODE -ne 0) {
                Write-Host ("[FAIL] Live batch failed for fixture '{0}' (exit {1})." -f $fx, $LASTEXITCODE) -ForegroundColor Red
                exit $LASTEXITCODE
            }
        }
    }
}

Write-Host "`nALL TARGETED TESTS PASSED." -ForegroundColor Green
exit 0
