param(
    [switch]$Attach,
    [switch]$LaunchGame,
    [switch]$SelfTest,
    [switch]$SyncHarness,
    [switch]$AllowDestructive,
    [switch]$ExitAfterRun,
    [string]$SaveFixture = "",
    [string[]]$Scenarios = @(),
    [string]$Suite = "smoke",
    [string]$CetModName = "",
    [string]$GameDir = "C:\Program Files (x86)\Steam\steamapps\common\Cyberpunk 2077",
    [string]$SavedGamesDir = (Join-Path $env:USERPROFILE "Saved Games\CD Projekt Red\Cyberpunk 2077"),
    [int]$TimeoutSec = 120,
    [int]$HangThresholdSec = 25,
    [int]$MaxRunSeconds = 0
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
$script:RunnerStartUtc = (Get-Date).ToUniversalTime()

if ($null -ne $Scenarios -and $Scenarios.Count -gt 0) {
    $Scenarios = @($Scenarios | ForEach-Object { $_ -split "," } | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne "" })
}

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$ResultsRoot = Join-Path $RepoRoot "tools\test_results"
$BrokerRoot = if (-not [string]::IsNullOrWhiteSpace($env:CP_LOCK_BROKER_ROOT)) { $env:CP_LOCK_BROKER_ROOT } else { Join-Path $env:LOCALAPPDATA "cp_broker" }
$BrokerSavesRoot = Join-Path $BrokerRoot "saves"
$SaveBackupsRoot = Join-Path $BrokerSavesRoot "backups"
$ActiveJournalPath = Join-Path $BrokerSavesRoot "active_save_journal.json"
$script:ManagedGamePath = Join-Path (Join-Path $BrokerRoot "state") "managed_game.json"
$ManagedGamePath = $script:ManagedGamePath
$HumanActivityPath = Join-Path (Join-Path $BrokerRoot "state") "human_activity.json"
$LastManagedExitPath = Join-Path (Join-Path $BrokerRoot "state") "last_managed_exit.json"
$LegacyActiveJournalPath = Join-Path $ResultsRoot "active_save_journal.json"
$SavesFixtureRoot = Join-Path $RepoRoot "tools\test_saves"
$HarnessSourceLua = Join-Path $RepoRoot "tools\cet_dev_harness\init.lua"
$ScenariosSourceLua = Join-Path $RepoRoot "tools\cet_dev_harness\scenarios.lua"
$ReportQueueDir = Join-Path $env:LOCALAPPDATA "REDEngine\ReportQueue"

# Checked-in allowlist for known pre-existing benign log lines
$BenignLogErrorPatterns = @(
    'Character\.Edgerunners2078_.*Unknown property isPrevention',
    '\[Journal\] Can''t resolve mappin #\d+ \(quests/(side_quest/(edgerunners_2076|edgerunners_ozob_hangout)|meta/02_sickness/q115)/[^)]+\) reference\.'
)

# Authoritative scenario destructiveness table (mirrors tools/cet_dev_harness/scenarios.lua)
$ScenarioDestructiveMap = @{
    "weapon_lockout_hygiene"          = $false
    "lucy_tp_clearance"               = $true
    "h10_bot_and_raid"                = $true
    "ozob_apt_sandwich"               = $true
    "rebecca_guts_and_revenge"        = $true
    "motel_reunion_and_traps"         = $true
    "config_toggles_and_resurrection" = $true
    "epilogue_optout_restore"         = $true
    "badlands_extraction_timers"      = $true
    "s3_timer_bars"                   = $false
    "faraday_trauma_av"               = $true
    "corpo_plaza_organic_arrival"     = $true
    "corpo_plaza_crowd_throttle"      = $true
    "johnny_pill_vanilla_spotcheck"   = $true
    "post_ending_playability_spotcheck" = $true
    "voice_pack_parity"               = $false
    "char_visual_rebecca"             = $true
    "char_visual_kiwi"                = $true
    "char_visual_lucy"                = $true
    "char_visual_lucy_hoodie"         = $true
    "char_visual_david_cybskel"       = $true
    "char_anim_rebecca"               = $true
    "char_anim_kiwi"                  = $true
    "char_anim_lucy"                  = $true
    "char_anim_lucy_hoodie"           = $true
    "char_anim_david_cybskel"         = $true
    "kiwi_afterlife_to_vik_loop"      = $true
    "badlands_gauntlet_to_s3_loop"    = $true
    "corpo_plaza_full_resolution_loop" = $true
    "motel_romance_traps_edgecases"   = $true
    "psycho_nonlethal_and_walk_edgecases" = $true
    "apartment_raid_and_config_edgecases" = $true
    "save_reload_mid_encounter_resilience" = $true
    "embers_trap_and_steve_branches"  = $true
}

# Scenarios that perform an in-scenario save reload (require loading-skip pulse & wider hang/timeout budget)
$ScenarioReloadsSaveMap = @{
    "save_reload_mid_encounter_resilience" = $true
}

# -----------------------------------------------------------------------------
# Helper Functions (Windows PowerShell 5.1 compatible)
# -----------------------------------------------------------------------------

function Get-SuiteScenarios {
    param([string]$SuiteName)
    switch ($SuiteName.ToLowerInvariant()) {
        "smoke" {
            return @("weapon_lockout_hygiene", "lucy_tp_clearance", "h10_bot_and_raid")
        }
        "readonly" {
            return @("weapon_lockout_hygiene", "voice_pack_parity")
        }
        "act1" {
            return @(
                "weapon_lockout_hygiene",
                "lucy_tp_clearance",
                "h10_bot_and_raid",
                "rebecca_guts_and_revenge",
                "config_toggles_and_resurrection",
                "johnny_pill_vanilla_spotcheck",
                "kiwi_afterlife_to_vik_loop",
                "psycho_nonlethal_and_walk_edgecases",
                "apartment_raid_and_config_edgecases"
            )
        }
        "post_kiwi" {
            return @(
                "weapon_lockout_hygiene",
                "ozob_apt_sandwich",
                "badlands_extraction_timers",
                "badlands_gauntlet_to_s3_loop"
            )
        }
        "reunion" {
            return @(
                "weapon_lockout_hygiene",
                "s3_timer_bars",
                "faraday_trauma_av",
                "corpo_plaza_organic_arrival",
                "corpo_plaza_crowd_throttle",
                "motel_reunion_and_traps",
                "corpo_plaza_full_resolution_loop",
                "motel_romance_traps_edgecases",
                "save_reload_mid_encounter_resilience"
            )
        }
        "endgame" {
            return @("weapon_lockout_hygiene", "epilogue_optout_restore", "embers_trap_and_steve_branches")
        }
        "q204" {
            return @("weapon_lockout_hygiene", "post_ending_playability_spotcheck", "embers_trap_and_steve_branches")
        }
        "e2e_act1" {
            return @("kiwi_afterlife_to_vik_loop", "psycho_nonlethal_and_walk_edgecases", "apartment_raid_and_config_edgecases")
        }
        "e2e_post_kiwi" {
            return @("badlands_gauntlet_to_s3_loop")
        }
        "e2e_reunion" {
            return @("corpo_plaza_full_resolution_loop", "motel_romance_traps_edgecases", "save_reload_mid_encounter_resilience")
        }
        "e2e_endgame" {
            return @("embers_trap_and_steve_branches")
        }
        "e2e_q204" {
            return @("embers_trap_and_steve_branches")
        }
        "all" {
            return @(
                "weapon_lockout_hygiene",
                "lucy_tp_clearance",
                "h10_bot_and_raid",
                "ozob_apt_sandwich",
                "rebecca_guts_and_revenge",
                "motel_reunion_and_traps",
                "config_toggles_and_resurrection",
                "johnny_pill_vanilla_spotcheck",
                "epilogue_optout_restore",
                "badlands_extraction_timers",
                "faraday_trauma_av",
                "corpo_plaza_organic_arrival",
                "corpo_plaza_crowd_throttle",
                "kiwi_afterlife_to_vik_loop",
                "badlands_gauntlet_to_s3_loop",
                "corpo_plaza_full_resolution_loop",
                "motel_romance_traps_edgecases",
                "psycho_nonlethal_and_walk_edgecases",
                "apartment_raid_and_config_edgecases",
                "save_reload_mid_encounter_resilience",
                "embers_trap_and_steve_branches"
            )
        }
        default {
            throw "Unknown -Suite '$SuiteName'. Valid suites: smoke, readonly, act1, post_kiwi, reunion, endgame, q204, e2e_act1, e2e_post_kiwi, e2e_reunion, e2e_endgame, e2e_q204, all."
        }
    }
}

function Test-ScenarioReloadsSave {
    param([string]$ScenarioName)
    if ($ScenarioReloadsSaveMap.ContainsKey($ScenarioName)) {
        return [bool]$ScenarioReloadsSaveMap[$ScenarioName]
    }
    return $false
}

function Test-ScenarioIsDestructive {
    param([string]$ScenarioName)
    if ($ScenarioDestructiveMap.ContainsKey($ScenarioName)) {
        return [bool]$ScenarioDestructiveMap[$ScenarioName]
    }
    return $true
}

function Assert-DestructiveGate {
    param(
        [string[]]$ScenarioList,
        [bool]$IsUnfixtured,
        [bool]$AllowDestructiveFlag
    )
    if (-not $IsUnfixtured -or $AllowDestructiveFlag) {
        return
    }
    $blocked = New-Object System.Collections.Generic.List[string]
    foreach ($sc in $ScenarioList) {
        if (Test-ScenarioIsDestructive -ScenarioName $sc) {
            $blocked.Add($sc) | Out-Null
        }
    }
    if ($blocked.Count -gt 0) {
        throw ("Refusing destructive scenario(s) without a staged -SaveFixture or -AllowDestructive: $($blocked -join ', '). " +
               "Pass -AllowDestructive (on a disposable save) or use -LaunchGame -SaveFixture <name>.")
    }
}

function Get-NewestMatchingFile {
    param(
        [string]$Directory,
        [string]$Filter
    )
    if (-not (Test-Path -LiteralPath $Directory)) { return $null }
    $items = @(Get-ChildItem -LiteralPath $Directory -Filter $Filter -File -ErrorAction SilentlyContinue | Sort-Object LastWriteTimeUtc -Descending)
    if ($items.Count -gt 0) { return $items[0].FullName }
    return $null
}

function Get-FileFirstLineHash {
    param([string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) { return "" }
    $firstLine = ""
    $fs = [System.IO.File]::Open($Path, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
    try {
        $sr = New-Object System.IO.StreamReader($fs, [System.Text.Encoding]::UTF8, $true)
        try {
            $ln = $sr.ReadLine()
            if ($null -ne $ln) { $firstLine = $ln }
        } finally {
            $sr.Dispose()
        }
    } finally {
        $fs.Dispose()
    }
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try {
        $bytes = [System.Text.Encoding]::UTF8.GetBytes($firstLine)
        return ([System.BitConverter]::ToString($sha.ComputeHash($bytes))).Replace("-", "")
    } finally {
        $sha.Dispose()
    }
}

function Get-LogBaselineSnapshot {
    param(
        [string]$TargetGameDir,
        [string]$TargetModName,
        [string]$TargetReportQueueDir
    )
    $logFiles = @{}
    $candidates = @(
        @{ Label = "redscript"; Path = (Join-Path $TargetGameDir "r6\logs\redscript_rCURRENT.log") },
        @{ Label = "red4ext";   Path = (Get-NewestMatchingFile -Directory (Join-Path $TargetGameDir "red4ext\logs") -Filter "red4ext-*.log") },
        @{ Label = "tweakxl";   Path = (Get-NewestMatchingFile -Directory (Join-Path $TargetGameDir "red4ext\plugins\TweakXL") -Filter "TweakXL-*.log") },
        @{ Label = "archivexl"; Path = (Get-NewestMatchingFile -Directory (Join-Path $TargetGameDir "red4ext\plugins\ArchiveXL") -Filter "ArchiveXL-*.log") },
        @{ Label = "cet_main";  Path = (Join-Path $TargetGameDir "bin\x64\plugins\cyber_engine_tweaks\cyber_engine_tweaks.log") },
        @{ Label = "cet_scr";   Path = (Join-Path $TargetGameDir "bin\x64\plugins\cyber_engine_tweaks\scripting.log") }
    )
    if (-not [string]::IsNullOrWhiteSpace($TargetModName)) {
        $candidates += @{
            Label = "cet_mod"
            Path  = (Join-Path $TargetGameDir ("bin\x64\plugins\cyber_engine_tweaks\mods\" + $TargetModName + "\" + $TargetModName + ".log"))
        }
    }

    foreach ($c in $candidates) {
        if (-not [string]::IsNullOrWhiteSpace($c.Path) -and (Test-Path -LiteralPath $c.Path)) {
            $fi = Get-Item -LiteralPath $c.Path
            $logFiles[$c.Label] = @{
                Path                 = $c.Path
                Length               = [int64]$fi.Length
                CreationTimeUtcTicks = [int64]$fi.CreationTimeUtc.Ticks
                FirstLineHash        = (Get-FileFirstLineHash -Path $c.Path)
            }
        }
    }

    $existingCrashes = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
    if (-not [string]::IsNullOrWhiteSpace($TargetReportQueueDir) -and (Test-Path -LiteralPath $TargetReportQueueDir)) {
        foreach ($d in @(Get-ChildItem -LiteralPath $TargetReportQueueDir -Directory -Filter "Cyberpunk2077-*" -ErrorAction SilentlyContinue)) {
            $existingCrashes.Add($d.Name) | Out-Null
        }
    }

    return @{
        LogFiles        = $logFiles
        ExistingCrashes = $existingCrashes
    }
}

function Read-AppendedLogLines {
    param(
        [string]$Path,
        [int64]$StartOffset
    )
    if (-not (Test-Path -LiteralPath $Path)) { return @() }
    $fs = [System.IO.File]::Open($Path, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
    try {
        $seekPos = $StartOffset
        if ($seekPos -lt 0 -or $fs.Length -lt $seekPos) {
            $seekPos = 0
        } elseif ($fs.Length -eq $seekPos) {
            return @()
        }
        $null = $fs.Seek($seekPos, [System.IO.SeekOrigin]::Begin)
        $sr = New-Object System.IO.StreamReader($fs, [System.Text.Encoding]::UTF8, $true)
        try {
            $text = $sr.ReadToEnd()
        } finally {
            $sr.Dispose()
        }
        if ([string]::IsNullOrEmpty($text)) { return @() }
        return @($text -split "`r?`n" | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
    } finally {
        $fs.Dispose()
    }
}

function Test-IsBenignLogLine {
    param([string]$Line)
    foreach ($pat in $BenignLogErrorPatterns) {
        if ($Line -match $pat) {
            return $true
        }
    }
    return $false
}

function Get-LogAndCrashDiff {
    param(
        [hashtable]$Baseline,
        [string]$TargetGameDir,
        [string]$TargetModName,
        [string]$TargetReportQueueDir
    )
    $errorPattern = '(?i)(\[error\]|\[critical\]|unhandled exception|script compilation failed|failed to compile|fatal error|lua error|action error:|stack traceback:)'
    $logErrors = New-Object System.Collections.Generic.List[object]

    $afterSnap = Get-LogBaselineSnapshot -TargetGameDir $TargetGameDir -TargetModName $TargetModName -TargetReportQueueDir $TargetReportQueueDir
    foreach ($label in $afterSnap.LogFiles.Keys) {
        $afterEntry = $afterSnap.LogFiles[$label]
        $startOffset = [int64]0
        if ($Baseline.LogFiles.ContainsKey($label)) {
            $baseEntry = $Baseline.LogFiles[$label]
            $sameFile = ($baseEntry.Path -eq $afterEntry.Path) -and
                        ($baseEntry.CreationTimeUtcTicks -eq $afterEntry.CreationTimeUtcTicks) -and
                        ($baseEntry.FirstLineHash -eq $afterEntry.FirstLineHash) -and
                        ($afterEntry.Length -ge $baseEntry.Length)
            if ($sameFile) {
                $startOffset = [int64]$baseEntry.Length
            } else {
                # Recreated, rotated, or truncated file -> scan from byte 0
                $startOffset = [int64]0
            }
        }
        $newLines = @(Read-AppendedLogLines -Path $afterEntry.Path -StartOffset $startOffset)
        foreach ($ln in $newLines) {
            if (($ln -match $errorPattern) -and (-not (Test-IsBenignLogLine -Line $ln))) {
                $logErrors.Add([ordered]@{
                    log  = $label
                    path = $afterEntry.Path
                    line = $ln
                }) | Out-Null
            }
        }
    }

    $newCrashes = New-Object System.Collections.Generic.List[object]
    if (-not [string]::IsNullOrWhiteSpace($TargetReportQueueDir) -and (Test-Path -LiteralPath $TargetReportQueueDir)) {
        foreach ($d in @(Get-ChildItem -LiteralPath $TargetReportQueueDir -Directory -Filter "Cyberpunk2077-*" -ErrorAction SilentlyContinue)) {
            if (-not $Baseline.ExistingCrashes.Contains($d.Name)) {
                $excerpt = ""
                $stackFile = Join-Path $d.FullName "stacktrace.txt"
                $repFile = Join-Path $d.FullName "report.txt"
                if (Test-Path -LiteralPath $stackFile) {
                    $excerpt = (Get-Content -LiteralPath $stackFile -TotalCount 20 -ErrorAction SilentlyContinue) -join "`n"
                } elseif (Test-Path -LiteralPath $repFile) {
                    $excerpt = (Get-Content -LiteralPath $repFile -TotalCount 20 -ErrorAction SilentlyContinue) -join "`n"
                }
                $newCrashes.Add([ordered]@{
                    folder  = $d.Name
                    path    = $d.FullName
                    excerpt = $excerpt
                }) | Out-Null
            }
        }
    }

    return [ordered]@{
        LogErrors  = @($logErrors.ToArray())
        NewCrashes = @($newCrashes.ToArray())
    }
}

# -----------------------------------------------------------------------------
# Zero-Overwrite Disposable Save Staging, Zip Backup & Recovery Journal
# -----------------------------------------------------------------------------

function Find-UnusedManualSaveSlot {
    param([string]$TargetSavedGamesDir)
    for ($n = 900; $n -le 999; $n++) {
        $candidate = "ManualSave-$n"
        $candidatePath = Join-Path $TargetSavedGamesDir $candidate
        if (-not (Test-Path -LiteralPath $candidatePath)) {
            return $candidate
        }
    }
    throw "No unused ManualSave-900..ManualSave-999 slot available in '$TargetSavedGamesDir'."
}

function Get-VolatileSaveDirs {
    param([string]$TargetSavedGamesDir)
    if (-not (Test-Path -LiteralPath $TargetSavedGamesDir)) { return @() }
    return @(Get-ChildItem -LiteralPath $TargetSavedGamesDir -Directory -ErrorAction SilentlyContinue | Where-Object {
        $_.Name -match '^(AutoSave|QuickSave|PointOfNoReturnSave|EndGameSave)-\d+$'
    })
}

function Get-SaveDirNewestWriteUtcTicks {
    param([string]$DirPath)
    if ([string]::IsNullOrWhiteSpace($DirPath) -or -not (Test-Path -LiteralPath $DirPath)) { return [int64]0 }
    $newest = [int64]0
    try {
        foreach ($f in [System.IO.Directory]::GetFiles($DirPath, '*', [System.IO.SearchOption]::AllDirectories)) {
            try {
                $t = [System.IO.File]::GetLastWriteTimeUtc($f).Ticks
                if ($t -gt $newest) { $newest = $t }
            } catch {}
        }
    } catch {}
    if ($newest -le 0) {
        try { $newest = [System.IO.Directory]::GetLastWriteTimeUtc($DirPath).Ticks } catch {}
    }
    return $newest
}

function Write-LastManagedExitRecord {
    param(
        [string]$RecordPath = $LastManagedExitPath,
        [int]$GamePid = 0,
        [int64]$StartFileTimeTicks = 0,
        [string]$CurrentRunId = "",
        [int64]$ExitUtcTicks = 0,
        [int64]$SavesSettledUtcTicks = 0
    )
    if ([string]::IsNullOrWhiteSpace($RecordPath)) { return }
    $existing = $null
    if (Test-Path -LiteralPath $RecordPath) {
        try { $existing = Get-Content -LiteralPath $RecordPath -Raw -Encoding UTF8 | ConvertFrom-Json } catch {}
    }
    $nowTicks = [int64][DateTime]::UtcNow.Ticks
    if ($GamePid -le 0 -and $null -ne $existing -and $null -ne $existing.PSObject.Properties["pid"]) { $GamePid = [int]$existing.pid }
    if ($StartFileTimeTicks -le 0 -and $null -ne $existing -and $null -ne $existing.PSObject.Properties["start_time_utc_ticks"]) { $StartFileTimeTicks = [int64]$existing.start_time_utc_ticks }
    if ([string]::IsNullOrWhiteSpace($CurrentRunId) -and $null -ne $existing -and $null -ne $existing.PSObject.Properties["run_id"]) { $CurrentRunId = [string]$existing.run_id }
    if ($ExitUtcTicks -le 0) {
        $prevExit = if ($null -ne $existing -and $null -ne $existing.PSObject.Properties["exit_utc_ticks"]) { [int64]$existing.exit_utc_ticks } else { [int64]0 }
        $ExitUtcTicks = if ($prevExit -gt 0) { $prevExit } else { $nowTicks }
    }
    if ($SavesSettledUtcTicks -le 0) {
        $prevSettle = if ($null -ne $existing -and $null -ne $existing.PSObject.Properties["saves_settled_utc_ticks"]) { [int64]$existing.saves_settled_utc_ticks } else { [int64]0 }
        $SavesSettledUtcTicks = [Math]::Max($prevSettle, $ExitUtcTicks)
    }
    $parent = Split-Path -Path $RecordPath -Parent
    if (-not [string]::IsNullOrWhiteSpace($parent) -and -not (Test-Path -LiteralPath $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }
    $rec = [ordered]@{
        schemaVersion           = 1
        pid                     = $GamePid
        start_time_utc_ticks    = $StartFileTimeTicks
        run_id                  = $CurrentRunId
        exit_utc_ticks          = $ExitUtcTicks
        saves_settled_utc_ticks = $SavesSettledUtcTicks
    }
    $tmpPath = "$RecordPath.tmp.$PID.$([guid]::NewGuid().ToString('N').Substring(0, 8))"
    [System.IO.File]::WriteAllText($tmpPath, ($rec | ConvertTo-Json -Depth 4), (New-Object System.Text.UTF8Encoding($false)))
    if ([System.IO.File]::Exists($RecordPath)) {
        [System.IO.File]::Replace($tmpPath, $RecordPath, [NullString]::Value)
    } else {
        [System.IO.File]::Move($tmpPath, $RecordPath)
    }
}

function Assert-HumanSaveGuardSafe {
    param(
        [object]$JournalObj,
        [string]$SavedGamesDirNorm,
        [string]$BrokerStateDir = (Join-Path $BrokerRoot "state"),
        [bool]$WitnessedManagedCleanup = $false
    )
    $runStartTicks = if ($null -ne $JournalObj.PSObject.Properties["runStartUtcTicks"]) { [int64]$JournalObj.runStartUtcTicks } else { [int64]0 }
    if ($runStartTicks -le 0) { return }

    $haFile = Join-Path $BrokerStateDir "human_activity.json"
    if (Test-Path -LiteralPath $haFile) {
        try {
            $haObj = Get-Content -LiteralPath $haFile -Raw -Encoding UTF8 | ConvertFrom-Json
            $lastUnm = if ($null -ne $haObj.PSObject.Properties["last_seen_unmanaged_utc_ticks"]) { [int64]$haObj.last_seen_unmanaged_utc_ticks } else { [int64]0 }
            if ($lastUnm -ge $runStartTicks) {
                throw "HUMAN_SAVE_GUARD: human_activity.json recorded unmanaged session ($lastUnm >= runStartUtcTicks $runStartTicks). Refusing save-journal replay."
            }
        } catch {
            if ($_.Exception.Message -match 'HUMAN_SAVE_GUARD') { throw }
            throw "HUMAN_SAVE_GUARD: failed to parse human_activity.json (fail-closed): $($_.Exception.Message)"
        }
    }

    if ($WitnessedManagedCleanup) { return }

    $runMaxEndTicks = if ($null -ne $JournalObj.PSObject.Properties["runMaxEndUtcTicks"]) { [int64]$JournalObj.runMaxEndUtcTicks } else { [int64]0 }
    $jRunId = if ($null -ne $JournalObj.PSObject.Properties["runId"]) { [string]$JournalObj.runId } else { "" }
    $matchedExitTicks = [int64]0
    $lmeFile = Join-Path $BrokerStateDir "last_managed_exit.json"
    if (-not [string]::IsNullOrWhiteSpace($jRunId) -and (Test-Path -LiteralPath $lmeFile)) {
        try {
            $lmeObj = Get-Content -LiteralPath $lmeFile -Raw -Encoding UTF8 | ConvertFrom-Json
            $lmeRun = if ($null -ne $lmeObj.PSObject.Properties["run_id"]) { [string]$lmeObj.run_id } else { "" }
            $lmeEx  = if ($null -ne $lmeObj.PSObject.Properties["exit_utc_ticks"]) { [int64]$lmeObj.exit_utc_ticks } else { [int64]0 }
            if ($lmeRun -eq $jRunId -and $lmeEx -gt 0) { $matchedExitTicks = $lmeEx }
        } catch {}
    }

    if (Test-Path -LiteralPath $SavedGamesDirNorm) {
        foreach ($sd in @(Get-ChildItem -LiteralPath $SavedGamesDirNorm -Directory -ErrorAction SilentlyContinue)) {
            if ($sd.Name -match '^ManualSave-9\d\d$') { continue }
            $isVol = ($sd.Name -match '^(AutoSave|QuickSave|PointOfNoReturnSave|EndGameSave)-\d+$')
            $newest = Get-SaveDirNewestWriteUtcTicks -DirPath $sd.FullName
            if (-not $isVol) {
                if ($newest -gt $runStartTicks) {
                    throw "HUMAN_SAVE_GUARD: non-volatile save '$($sd.Name)' modified after runStartUtcTicks ($newest > $runStartTicks). Refusing orphaned save-journal replay."
                }
            } else {
                if ($runMaxEndTicks -gt 0 -and $newest -gt $runMaxEndTicks) {
                    throw "HUMAN_SAVE_GUARD: volatile save '$($sd.Name)' modified after runMaxEndUtcTicks ($newest > $runMaxEndTicks). Refusing orphaned save-journal replay."
                }
                if ($matchedExitTicks -gt 0 -and $newest -gt ($matchedExitTicks + 50000000L)) {
                    throw "HUMAN_SAVE_GUARD: volatile save '$($sd.Name)' modified >5s after managed exit ($newest > $matchedExitTicks). Refusing orphaned save-journal replay."
                }
            }
        }
    }
}

function Backup-VolatileSavesToZip {
    param(
        [string]$TargetSavedGamesDir,
        [string]$ZipOutPath
    )
    $volatileDirs = @(Get-VolatileSaveDirs -TargetSavedGamesDir $TargetSavedGamesDir)
    if ($volatileDirs.Count -eq 0) {
        return @()
    }
    $zipParent = Split-Path -Path $ZipOutPath -Parent
    if (-not (Test-Path -LiteralPath $zipParent)) {
        New-Item -ItemType Directory -Path $zipParent -Force | Out-Null
    }
    if (Test-Path -LiteralPath $ZipOutPath) {
        Remove-Item -LiteralPath $ZipOutPath -Force
    }
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $stageTmp = Join-Path $env:TEMP ("cb2076_zipstage_" + [guid]::NewGuid().ToString("N"))
    New-Item -ItemType Directory -Path $stageTmp -Force | Out-Null
    $names = New-Object System.Collections.Generic.List[string]
    try {
        foreach ($vd in $volatileDirs) {
            $names.Add($vd.Name) | Out-Null
            Copy-Item -LiteralPath $vd.FullName -Destination (Join-Path $stageTmp $vd.Name) -Recurse -Force
        }
        [System.IO.Compression.ZipFile]::CreateFromDirectory($stageTmp, $ZipOutPath)
    } finally {
        if (Test-Path -LiteralPath $stageTmp) {
            Remove-Item -LiteralPath $stageTmp -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
    return @($names.ToArray())
}

function Remove-DirectoryWithRetry {
    param(
        [string]$Path,
        [int]$MaxAttempts = 5,
        [int]$DelayMs = 400
    )
    if (-not (Test-Path -LiteralPath $Path)) { return $true }
    for ($i = 1; $i -le $MaxAttempts; $i++) {
        try {
            Remove-Item -LiteralPath $Path -Recurse -Force -ErrorAction Stop
            return $true
        } catch {
            if ($i -eq $MaxAttempts) {
                Write-Host "[WARN] Failed to delete '$Path' after $MaxAttempts attempts: $($_.Exception.Message)" -ForegroundColor Yellow
                return $false
            }
            Start-Sleep -Milliseconds $DelayMs
        }
    }
    return $false
}

function Stage-DisposableSaveFixtureSafe {
    param(
        [string]$FixtureDir,
        [string]$TargetSavedGamesDir,
        [string]$JournalPath,
        [string]$BackupZipPath,
        [string]$RunId
    )
    if (Test-Path -LiteralPath $JournalPath) {
        throw "Previous fixture session still pending recovery (game alive). Exit Cyberpunk 2077 and re-run."
    }
    if (-not (Test-Path -LiteralPath $FixtureDir)) {
        throw "Save fixture directory not found: '$FixtureDir'."
    }
    if (-not (Test-Path -LiteralPath $TargetSavedGamesDir)) {
        New-Item -ItemType Directory -Path $TargetSavedGamesDir -Force | Out-Null
    }
    $slotName = Find-UnusedManualSaveSlot -TargetSavedGamesDir $TargetSavedGamesDir
    $destSlotDir = Join-Path $TargetSavedGamesDir $slotName
    if (Test-Path -LiteralPath $destSlotDir) {
        throw "Refusing to overwrite existing save slot '$destSlotDir'."
    }

    $preVolatile = @(Backup-VolatileSavesToZip -TargetSavedGamesDir $TargetSavedGamesDir -ZipOutPath $BackupZipPath)
    $runStartUtcTicks = [int64](Get-Date).ToUniversalTime().Ticks
    $effMaxRunSec = 900
    $envMaxSec = 0
    if (-not [string]::IsNullOrWhiteSpace($env:CP_LOCK_MAX_RUN_SECONDS) -and [int]::TryParse($env:CP_LOCK_MAX_RUN_SECONDS, [ref]$envMaxSec) -and $envMaxSec -gt 0) {
        $effMaxRunSec = $envMaxSec
    } elseif ($MaxRunSeconds -gt 0) {
        $effMaxRunSec = $MaxRunSeconds
    }
    $runMaxEndUtcTicks = $runStartUtcTicks + ([int64]($effMaxRunSec + 120) * 10000000L)

    # Write recovery journal BEFORE copying fixture so crash/Ctrl+C always leaves a replayable record
    $journalParent = Split-Path -Path $JournalPath -Parent
    if (-not (Test-Path -LiteralPath $journalParent)) {
        New-Item -ItemType Directory -Path $journalParent -Force | Out-Null
    }
    $journalObj = [ordered]@{
        schemaVersion            = 1
        runId                    = $RunId
        savedGamesDir            = $TargetSavedGamesDir
        stagedSlotName           = $slotName
        stagedSlotDir            = $destSlotDir
        preExistingVolatileSaves = @($preVolatile)
        backupZipPath            = if ($preVolatile.Count -gt 0) { $BackupZipPath } else { "" }
        runStartUtcTicks         = $runStartUtcTicks
        runMaxEndUtcTicks        = $runMaxEndUtcTicks
    }
    $tmpJournalPath = "$JournalPath.tmp.$PID.$([guid]::NewGuid().ToString('N').Substring(0, 8))"
    [System.IO.File]::WriteAllText($tmpJournalPath, ($journalObj | ConvertTo-Json -Depth 10), (New-Object System.Text.UTF8Encoding($false)))
    [System.IO.File]::Move($tmpJournalPath, $JournalPath)

    # Copy fixture verbatim (zero metadata.9.json JSON rewriting)
    Copy-Item -LiteralPath $FixtureDir -Destination $destSlotDir -Recurse -Force

    return $journalObj
}

function Invoke-SaveJournalRecovery {
    param(
        [string]$JournalPath,
        [bool]$GameIsRunning = $false,
        [string]$ExpectedSavedGamesDir = "",
        [bool]$WitnessedManagedCleanup = $false,
        [string]$BrokerStateDir = (Join-Path $BrokerRoot "state")
    )
    if (-not (Test-Path -LiteralPath $JournalPath)) {
        return $false
    }
    if ($GameIsRunning) {
        Write-Host "[WARN] Cyberpunk2077.exe is still running in the staged fixture session; preserving '$JournalPath' so save recovery runs automatically on the next invocation after the game exits." -ForegroundColor Yellow
        return $false
    }
    $jObj = Get-Content -LiteralPath $JournalPath -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($null -eq $jObj -or $null -eq $jObj.PSObject.Properties["schemaVersion"] -or ([int]$jObj.schemaVersion -ne 1)) {
        throw "Fail-closed save journal recovery: invalid or missing schemaVersion (expected 1) in '$JournalPath'."
    }
    $targetDir = if ($null -ne $jObj.PSObject.Properties["savedGamesDir"]) { [string]$jObj.savedGamesDir } else { "" }
    $stagedSlotName = if ($null -ne $jObj.PSObject.Properties["stagedSlotName"]) { [string]$jObj.stagedSlotName } else { "" }
    $stagedDir = if ($null -ne $jObj.PSObject.Properties["stagedSlotDir"]) { [string]$jObj.stagedSlotDir } else { "" }
    $backupZip = if ($null -ne $jObj.PSObject.Properties["backupZipPath"]) { [string]$jObj.backupZipPath } else { "" }
    $runStartTicks = if ($null -ne $jObj.PSObject.Properties["runStartUtcTicks"]) { [int64]$jObj.runStartUtcTicks } else { [int64]0 }

    if ([string]::IsNullOrWhiteSpace($targetDir)) {
        throw "Fail-closed save journal recovery: empty savedGamesDir in '$JournalPath'."
    }
    $targetDirNorm = [System.IO.Path]::GetFullPath($targetDir).TrimEnd('\', '/')
    if (-not [string]::IsNullOrWhiteSpace($ExpectedSavedGamesDir)) {
        $expectedNorm = [System.IO.Path]::GetFullPath($ExpectedSavedGamesDir).TrimEnd('\', '/')
        if (-not $targetDirNorm.Equals($expectedNorm, [System.StringComparison]::OrdinalIgnoreCase)) {
            throw "Fail-closed save journal recovery: savedGamesDir '$targetDirNorm' does not match expected '$expectedNorm'."
        }
    }
    if ($stagedSlotName -notmatch '^ManualSave-9\d\d$') {
        throw "Fail-closed save journal recovery: invalid stagedSlotName '$stagedSlotName' (must match ^ManualSave-9\d\d$)."
    }
    if ([string]::IsNullOrWhiteSpace($stagedDir)) {
        throw "Fail-closed save journal recovery: empty stagedSlotDir in '$JournalPath'."
    }
    $stagedDirNorm = [System.IO.Path]::GetFullPath($stagedDir).TrimEnd('\', '/')
    $stagedParentNorm = [System.IO.Path]::GetFullPath([System.IO.Path]::GetDirectoryName($stagedDirNorm)).TrimEnd('\', '/')
    $stagedLeaf = [System.IO.Path]::GetFileName($stagedDirNorm)
    if (-not $stagedParentNorm.Equals($targetDirNorm, [System.StringComparison]::OrdinalIgnoreCase) -or
        -not $stagedLeaf.Equals($stagedSlotName, [System.StringComparison]::OrdinalIgnoreCase)) {
        throw "Fail-closed save journal recovery: stagedSlotDir '$stagedDirNorm' is not strict direct child '$stagedSlotName' of '$targetDirNorm'."
    }

    Assert-HumanSaveGuardSafe -JournalObj $jObj -SavedGamesDirNorm $targetDirNorm -BrokerStateDir $BrokerStateDir -WitnessedManagedCleanup $WitnessedManagedCleanup

    $preSet = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($n in @($jObj.preExistingVolatileSaves)) {
        if (-not [string]::IsNullOrWhiteSpace([string]$n)) {
            $preSet.Add([string]$n) | Out-Null
        }
    }

    $restoreList = New-Object System.Collections.Generic.List[string]
    $extractTmp = $null
    try {
        if (-not [string]::IsNullOrWhiteSpace($backupZip)) {
            if (-not (Test-Path -LiteralPath $backupZip)) {
                throw "Fail-closed save journal recovery: backupZipPath '$backupZip' does not exist."
            }
            $zipInfo = Get-Item -LiteralPath $backupZip -ErrorAction Stop
            if ($zipInfo.Length -le 0) {
                throw "Fail-closed save journal recovery: backupZipPath '$backupZip' is empty (0 bytes)."
            }
            Add-Type -AssemblyName System.IO.Compression.FileSystem
            $extractTmp = Join-Path $env:TEMP ("cb2076_ziprestore_" + [guid]::NewGuid().ToString("N"))
            $extractTmpPrefix = [System.IO.Path]::GetFullPath($extractTmp).TrimEnd('\', '/') + '\'
            $zipHandle = $null
            try {
                $zipHandle = [System.IO.Compression.ZipFile]::OpenRead($backupZip)
                if ($zipHandle.Entries.Count -eq 0) {
                    throw "Fail-closed save journal recovery: backupZipPath '$backupZip' has 0 entries."
                }
                foreach ($entry in $zipHandle.Entries) {
                    $destFull = [System.IO.Path]::GetFullPath((Join-Path $extractTmp $entry.FullName))
                    if (-not $destFull.StartsWith($extractTmpPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
                        throw "Fail-closed save journal recovery: zip-slip entry '$($entry.FullName)' escapes extraction root."
                    }
                }
            } finally {
                if ($null -ne $zipHandle) {
                    $zipHandle.Dispose()
                }
            }

            # Determine restoreList WITHOUT deleting any pre-existing user saves yet
            foreach ($preName in $preSet) {
                $preDir = Join-Path $targetDirNorm $preName
                if (-not (Test-Path -LiteralPath $preDir)) {
                    $restoreList.Add($preName) | Out-Null
                } elseif ($runStartTicks -gt 0) {
                    $newestTicks = [int64]0
                    foreach ($f in @(Get-ChildItem -LiteralPath $preDir -File -Recurse -ErrorAction SilentlyContinue)) {
                        if ($f.LastWriteTimeUtc.Ticks -gt $newestTicks) {
                            $newestTicks = $f.LastWriteTimeUtc.Ticks
                        }
                    }
                    if ($newestTicks -gt $runStartTicks) {
                        $restoreList.Add($preName) | Out-Null
                    }
                }
            }

            # Extract & verify EVERY restoreList entry exists inside $extractTmp BEFORE mutating any saves
            if ($restoreList.Count -gt 0) {
                [System.IO.Compression.ZipFile]::ExtractToDirectory($backupZip, $extractTmp)
                foreach ($mName in $restoreList) {
                    $src = Join-Path $extractTmp $mName
                    if (-not (Test-Path -LiteralPath $src)) {
                        throw "Fail-closed save journal recovery: expected pre-existing save '$mName' missing from backup zip '$backupZip'."
                    }
                }
            }
        }

        # All validations & extractions succeeded: now mutate saves safely
        # 1. Restore modified/rotated-out pre-existing volatile saves
        foreach ($mName in $restoreList) {
            $preDir = Join-Path $targetDirNorm $mName
            $src = Join-Path $extractTmp $mName
            if (Test-Path -LiteralPath $preDir) {
                $null = Remove-DirectoryWithRetry -Path $preDir
            }
            Copy-Item -LiteralPath $src -Destination $preDir -Recurse -Force
        }

        # 2. Remove volatile AutoSave/QuickSave/EndGameSave folders created during the run (not in preSet)
        if (Test-Path -LiteralPath $targetDirNorm) {
            foreach ($vd in @(Get-VolatileSaveDirs -TargetSavedGamesDir $targetDirNorm)) {
                if (-not $preSet.Contains($vd.Name)) {
                    $null = Remove-DirectoryWithRetry -Path $vd.FullName
                }
            }
        }

        # 3. Remove staged ManualSave-9xx slot
        $stagedRemoved = $true
        if (Test-Path -LiteralPath $stagedDirNorm) {
            $stagedRemoved = Remove-DirectoryWithRetry -Path $stagedDirNorm
        }

        if ($stagedRemoved) {
            Remove-Item -LiteralPath $JournalPath -Force -ErrorAction SilentlyContinue
            $jRunId = if ($null -ne $jObj.PSObject.Properties["runId"]) { [string]$jObj.runId } else { "" }
            try {
                Write-LastManagedExitRecord -RecordPath (Join-Path $BrokerStateDir "last_managed_exit.json") -CurrentRunId $jRunId -SavesSettledUtcTicks ([int64][DateTime]::UtcNow.Ticks)
            } catch {}
        }
        return $true
    } finally {
        if (-not [string]::IsNullOrWhiteSpace($extractTmp) -and (Test-Path -LiteralPath $extractTmp)) {
            Remove-Item -LiteralPath $extractTmp -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
}

function Get-ProcessFileTimeTicks {
    param([System.Diagnostics.Process]$Process)
    if ($null -eq $Process) { return [int64]0 }
    return [int64]$Process.StartTime.ToUniversalTime().ToFileTimeUtc()
}

function Write-ManagedGameRecord {
    param(
        [string]$RecordPath,
        [int]$GamePid,
        [int64]$StartFileTimeTicks,
        [string]$ExePath,
        [string]$CurrentRunId
    )
    $parent = Split-Path -Path $RecordPath -Parent
    if (-not (Test-Path -LiteralPath $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }
    $startUtcIso = [DateTime]::FromFileTimeUtc($StartFileTimeTicks).ToString("o")
    $rec = [ordered]@{
        pid                  = $GamePid
        start_time_utc_ticks = $StartFileTimeTicks
        start_time_utc       = $startUtcIso
        exe_path             = $ExePath
        run_id               = $CurrentRunId
    }
    $tmpPath = "$RecordPath.tmp.$PID.$([guid]::NewGuid().ToString('N').Substring(0, 8))"
    [System.IO.File]::WriteAllText($tmpPath, ($rec | ConvertTo-Json -Depth 5), (New-Object System.Text.UTF8Encoding($false)))
    try {
        if (Test-Path -LiteralPath $RecordPath) {
            [System.IO.File]::Replace($tmpPath, $RecordPath, [NullString]::Value)
        } else {
            [System.IO.File]::Move($tmpPath, $RecordPath)
        }
    } finally {
        if (Test-Path -LiteralPath $tmpPath) {
            Remove-Item -LiteralPath $tmpPath -Force -ErrorAction SilentlyContinue
        }
    }
}

function Remove-ManagedGameRecord {
    param([string]$RecordPath)
    if (-not [string]::IsNullOrWhiteSpace($RecordPath) -and (Test-Path -LiteralPath $RecordPath)) {
        Remove-Item -LiteralPath $RecordPath -Force -ErrorAction SilentlyContinue
    }
}

function Stop-ManagedCyberpunkProcess {
    param(
        [int]$ExpectedPid,
        [int64]$ExpectedFileTimeTicks,
        [string]$RecordPath,
        [string]$Reason = "managed cleanup"
    )
    $p = $null
    try {
        $p = Get-Process -Id $ExpectedPid -ErrorAction SilentlyContinue
    } catch {}
    if ($null -ne $p -and -not $p.HasExited) {
        $actualTicks = Get-ProcessFileTimeTicks -Process $p
        if ($ExpectedFileTimeTicks -gt 0 -and $actualTicks -ne $ExpectedFileTimeTicks) {
            throw "Refusing to stop PID ${ExpectedPid}: start_time_utc_ticks mismatch (expected $ExpectedFileTimeTicks, got $actualTicks)."
        }
        Write-Host "[MANAGED-GAME] Stopping Cyberpunk2077.exe PID=$ExpectedPid ($Reason)..." -ForegroundColor Yellow
        try { Stop-Process -Id $ExpectedPid -Force -ErrorAction SilentlyContinue } catch {}
        try { Wait-Process -Id $ExpectedPid -Timeout 15 -ErrorAction SilentlyContinue } catch {}
    }
    Remove-ManagedGameRecord -RecordPath $RecordPath
}

function Prune-SaveBackupZips {
    param(
        [string]$BackupsDir,
        [string]$JournalPath = "",
        [int]$KeepLatest = 8,
        [string[]]$ProtectPaths = @()
    )
    $deleted = 0
    if ([string]::IsNullOrWhiteSpace($BackupsDir) -or -not (Test-Path -LiteralPath $BackupsDir)) {
        return $deleted
    }
    $protected = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($pp in @($ProtectPaths)) {
        if (-not [string]::IsNullOrWhiteSpace($pp)) {
            $protected.Add([System.IO.Path]::GetFullPath($pp)) | Out-Null
        }
    }
    if (-not [string]::IsNullOrWhiteSpace($JournalPath) -and (Test-Path -LiteralPath $JournalPath)) {
        try {
            $jObj = Get-Content -LiteralPath $JournalPath -Raw -Encoding UTF8 | ConvertFrom-Json
            if ($null -eq $jObj) {
                return 0
            }
            if ($null -ne $jObj.PSObject.Properties["backupZipPath"] -and -not [string]::IsNullOrWhiteSpace([string]$jObj.backupZipPath)) {
                $protected.Add([System.IO.Path]::GetFullPath([string]$jObj.backupZipPath)) | Out-Null
            }
        } catch {
            Write-Warning ("Prune-SaveBackupZips: unreadable journal '{0}'; refusing to prune backups (fail-closed)." -f $JournalPath)
            return 0
        }
    }
    $zips = @(Get-ChildItem -LiteralPath $BackupsDir -Filter "*.zip" -File -ErrorAction SilentlyContinue |
        Sort-Object -Property @{ Expression = { $_.LastWriteTimeUtc }; Descending = $true }, @{ Expression = { $_.Name }; Descending = $true })
    $kept = 0
    foreach ($z in $zips) {
        $fullPath = [System.IO.Path]::GetFullPath($z.FullName)
        if ($kept -lt $KeepLatest) {
            $kept++
            continue
        }
        if ($protected.Contains($fullPath)) {
            continue
        }
        try {
            Remove-Item -LiteralPath $z.FullName -Force -ErrorAction Stop
            $deleted++
        } catch {
            Write-Warning ("Prune-SaveBackupZips: could not delete '{0}': {1}" -f $z.Name, $_.Exception.Message)
        }
    }
    return $deleted
}

# -----------------------------------------------------------------------------
# CET Harness Mod Folder Resolver (CRITICAL-1: uses $harnessDirs, never $matches)
# -----------------------------------------------------------------------------

function Resolve-CetHarnessModDir {
    param(
        [string]$TargetGameDir,
        [string]$ExplicitModName
    )
    $modsRoot = Join-Path $TargetGameDir "bin\x64\plugins\cyber_engine_tweaks\mods"
    if (-not (Test-Path -LiteralPath $modsRoot)) {
        throw "CET mods directory not found at '$modsRoot'."
    }
    $harnessDirs = New-Object System.Collections.Generic.List[string]
    foreach ($dir in @(Get-ChildItem -LiteralPath $modsRoot -Directory -ErrorAction SilentlyContinue)) {
        $initFile = Join-Path $dir.FullName "init.lua"
        if (Test-Path -LiteralPath $initFile) {
            $txt = Get-Content -LiteralPath $initFile -Raw -ErrorAction SilentlyContinue
            if ($txt -match 'EdgerunnersDev\b' -and $txt -match 'Edgerunners2076\.EdgerunnersStateSystem') {
                $harnessDirs.Add($dir.Name) | Out-Null
            }
        }
    }

    if ($harnessDirs.Count -gt 1) {
        if ([string]::IsNullOrWhiteSpace($ExplicitModName)) {
            throw ("Duplicate Edgerunners2076 CET harness folders detected: $($harnessDirs -join ', '). " +
                   "Remove the duplicate folder under '$modsRoot' (e.g. keep only 'Edgerunners2076Dev') or pass -CetModName <name>.")
        } else {
            Write-Host "[WARN] Duplicate Edgerunners2076 CET harness folders found ($($harnessDirs -join ', ')); using explicit -CetModName '$ExplicitModName'." -ForegroundColor Yellow
        }
    }

    $chosen = if (-not [string]::IsNullOrWhiteSpace($ExplicitModName)) {
        $ExplicitModName
    } elseif ($harnessDirs.Count -eq 1) {
        $harnessDirs[0]
    } else {
        "Edgerunners2076Dev"
    }

    return @{
        ModName = $chosen
        ModDir  = (Join-Path $modsRoot $chosen)
    }
}

# -----------------------------------------------------------------------------
# DPI-Aware CopyFromScreen Screenshot Capture + 64-Pixel Black-Frame Detector
# -----------------------------------------------------------------------------

function Ensure-WindowCaptureType {
    $typeName = "Cb2076WindowCaptureV2"
    if (-not ([System.Management.Automation.PSTypeName]$typeName).Type) {
        Add-Type -AssemblyName System.Drawing
        $cs = @"
using System;
using System.Drawing;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;

public static class $typeName {
    [StructLayout(LayoutKind.Sequential)]
    public struct RECT { public int Left; public int Top; public int Right; public int Bottom; }

    [DllImport("user32.dll")]
    public static extern bool SetProcessDPIAware();

    [DllImport("user32.dll")]
    public static extern bool IsIconic(IntPtr hWnd);

    [DllImport("user32.dll")]
    public static extern bool ShowWindowAsync(IntPtr hWnd, int nCmdShow);

    [DllImport("user32.dll", SetLastError = true)]
    public static extern IntPtr SendMessageTimeout(IntPtr hWnd, uint Msg, UIntPtr wParam, IntPtr lParam, uint fuFlags, uint uTimeout, out UIntPtr lpdwResult);

    [DllImport("user32.dll")]
    public static extern bool SetForegroundWindow(IntPtr hWnd);

    [DllImport("user32.dll")]
    public static extern IntPtr GetForegroundWindow();

    [DllImport("user32.dll")]
    public static extern bool GetWindowRect(IntPtr hWnd, out RECT lpRect);

    [StructLayout(LayoutKind.Sequential)]
    public struct INPUT {
        public uint type;
        public INPUTUNION u;
    }

    [StructLayout(LayoutKind.Explicit)]
    public struct INPUTUNION {
        [FieldOffset(0)] public MOUSEINPUT mi;
        [FieldOffset(0)] public KEYBDINPUT ki;
    }

    [StructLayout(LayoutKind.Sequential)]
    public struct MOUSEINPUT {
        public int dx; public int dy; public uint mouseData; public uint dwFlags; public uint time; public IntPtr dwExtraInfo;
    }

    [StructLayout(LayoutKind.Sequential)]
    public struct KEYBDINPUT {
        public ushort wVk; public ushort wScan; public uint dwFlags; public uint time; public IntPtr dwExtraInfo;
    }

    [DllImport("kernel32.dll")]
    public static extern uint GetCurrentThreadId();

    [DllImport("user32.dll")]
    public static extern uint GetWindowThreadProcessId(IntPtr hWnd, out uint lpdwProcessId);

    [DllImport("user32.dll")]
    public static extern bool AttachThreadInput(uint idAttach, uint idAttachTo, bool fAttach);

    [DllImport("user32.dll")]
    public static extern bool BringWindowToTop(IntPtr hWnd);

    [DllImport("user32.dll", SetLastError = true)]
    public static extern void SwitchToThisWindow(IntPtr hWnd, bool fAltTab);

    [DllImport("user32.dll", SetLastError = true)]
    public static extern uint SendInput(uint nInputs, INPUT[] pInputs, int cbSize);

    public static bool ForceForegroundWindow(IntPtr hWnd) {
        if (hWnd == IntPtr.Zero) return false;
        if (GetForegroundWindow() == hWnd) return true;
        const uint WM_NULL = 0x0000;
        const uint SMTO_ABORTIFHUNG = 0x0002;
        UIntPtr probeRes;
        if (SendMessageTimeout(hWnd, WM_NULL, UIntPtr.Zero, IntPtr.Zero, SMTO_ABORTIFHUNG, 150, out probeRes) == IntPtr.Zero) {
            return false;
        }
        if (IsIconic(hWnd)) {
            ShowWindowAsync(hWnd, 9); // SW_RESTORE
        } else {
            ShowWindowAsync(hWnd, 5); // SW_SHOW
        }

        uint curThread = GetCurrentThreadId();
        IntPtr fgHwnd = GetForegroundWindow();
        uint fgPid = 0;
        uint fgThread = (fgHwnd != IntPtr.Zero) ? GetWindowThreadProcessId(fgHwnd, out fgPid) : 0;
        uint targetPid = 0;
        uint targetThread = GetWindowThreadProcessId(hWnd, out targetPid);

        bool attachedFg = false;
        bool attachedTarget = false;
        try {
            if (fgThread != 0 && fgThread != curThread) {
                attachedFg = AttachThreadInput(curThread, fgThread, true);
            }
            if (targetThread != 0 && targetThread != curThread && targetThread != fgThread) {
                attachedTarget = AttachThreadInput(curThread, targetThread, true);
            }
            BringWindowToTop(hWnd);
            SetForegroundWindow(hWnd);
        } finally {
            if (attachedTarget) {
                AttachThreadInput(curThread, targetThread, false);
            }
            if (attachedFg) {
                AttachThreadInput(curThread, fgThread, false);
            }
        }
        System.Threading.Thread.Sleep(50);

        if (GetForegroundWindow() != hWnd) {
            SwitchToThisWindow(hWnd, true);
            BringWindowToTop(hWnd);
            SetForegroundWindow(hWnd);
            System.Threading.Thread.Sleep(50);
        }
        return GetForegroundWindow() == hWnd;
    }

    public static bool SendSpacePulse(IntPtr hWnd) {
        if (hWnd == IntPtr.Zero) return false;
        ForceForegroundWindow(hWnd);
        if (GetForegroundWindow() != hWnd) {
            return false;
        }
        const uint INPUT_KEYBOARD = 1;
        const ushort VK_SPACE = 0x20;
        const ushort SCAN_SPACE = 0x39;
        const uint KEYEVENTF_KEYUP = 0x0002;
        const uint KEYEVENTF_SCANCODE = 0x0008;

        INPUT[] down = new INPUT[1];
        down[0].type = INPUT_KEYBOARD;
        down[0].u.ki.wVk = VK_SPACE;
        down[0].u.ki.wScan = SCAN_SPACE;
        down[0].u.ki.dwFlags = KEYEVENTF_SCANCODE;
        if (SendInput(1, down, Marshal.SizeOf(typeof(INPUT))) != 1) {
            return false;
        }

        System.Threading.Thread.Sleep(50);

        INPUT[] up = new INPUT[1];
        up[0].type = INPUT_KEYBOARD;
        up[0].u.ki.wVk = VK_SPACE;
        up[0].u.ki.wScan = SCAN_SPACE;
        up[0].u.ki.dwFlags = KEYEVENTF_SCANCODE | KEYEVENTF_KEYUP;
        if (SendInput(1, up, Marshal.SizeOf(typeof(INPUT))) != 1) {
            return false;
        }
        return true;
    }

    public static bool IsBitmapNearBlack(Bitmap bmp) {
        if (bmp == null || bmp.Width <= 0 || bmp.Height <= 0) return true;
        int grid = 8; // 8x8 = 64 evenly distributed sample points
        for (int gy = 0; gy < grid; gy++) {
            int y = (int)((gy + 0.5) * bmp.Height / grid);
            if (y >= bmp.Height) y = bmp.Height - 1;
            for (int gx = 0; gx < grid; gx++) {
                int x = (int)((gx + 0.5) * bmp.Width / grid);
                if (x >= bmp.Width) x = bmp.Width - 1;
                Color c = bmp.GetPixel(x, y);
                if (c.R >= 10 || c.G >= 10 || c.B >= 10) {
                    return false;
                }
            }
        }
        return true;
    }

    public static bool IsPngFileNearBlack(string pngPath) {
        using (Bitmap bmp = new Bitmap(pngPath)) {
            return IsBitmapNearBlack(bmp);
        }
    }

    public static void FocusGameWindow(IntPtr hWnd) {
        if (hWnd == IntPtr.Zero) return;
        SetProcessDPIAware();
        ForceForegroundWindow(hWnd);
    }

    public static bool CaptureHwndNonBlack(IntPtr hWnd, string outPath) {
        if (hWnd == IntPtr.Zero) return false;
        SetProcessDPIAware();
        ForceForegroundWindow(hWnd);
        System.Threading.Thread.Sleep(250);
        for (int attempt = 0; attempt < 6; attempt++) {
            RECT r;
            if (!GetWindowRect(hWnd, out r)) return false;
            int w = r.Right - r.Left;
            int h = r.Bottom - r.Top;
            if (w <= 0 || h <= 0) return false;
            using (Bitmap bmp = new Bitmap(w, h, PixelFormat.Format32bppArgb)) {
                using (Graphics g = Graphics.FromImage(bmp)) {
                    g.CopyFromScreen(r.Left, r.Top, 0, 0, new Size(w, h), CopyPixelOperation.SourceCopy);
                }
                if (!IsBitmapNearBlack(bmp)) {
                    bmp.Save(outPath, ImageFormat.Png);
                    return true;
                }
            }
            if (attempt < 5) {
                ForceForegroundWindow(hWnd);
                System.Threading.Thread.Sleep(250);
            }
        }
        return false;
    }
}
"@
        Add-Type -TypeDefinition $cs -ReferencedAssemblies System.Drawing -Language CSharp
    }
}

function Capture-GameScreenshot {
    param([string]$OutPngPath)
    Ensure-WindowCaptureType
    $proc = Get-Process -Name "Cyberpunk2077" -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne [IntPtr]::Zero } | Select-Object -First 1
    if ($null -eq $proc) { return $false }
    try {
        $ok = [Cb2076WindowCaptureV2]::CaptureHwndNonBlack($proc.MainWindowHandle, $OutPngPath)
        if (-not $ok) {
            Write-Host "[WARN] Screenshot capture produced a near-black frame (omitted): $OutPngPath" -ForegroundColor Yellow
            if (Test-Path -LiteralPath $OutPngPath) { Remove-Item -LiteralPath $OutPngPath -Force -ErrorAction SilentlyContinue }
        }
        return $ok
    } catch {
        return $false
    }
}

$script:LastSpacePulseUtc = [datetime]::MinValue
$script:LastSpaceWarnUtc = [datetime]::MinValue

function Invoke-AutoSkipSpaceIfNeeded {
    param(
        [string]$ModDir,
        [bool]$AllowLoadingSkipPulse = $false,
        [datetime]$BootStartUtc = [datetime]::MinValue
    )
    $nowUtc = (Get-Date).ToUniversalTime()
    if (($nowUtc - $script:LastSpacePulseUtc).TotalSeconds -lt 1.5) { return }
    $readyPath = Join-Path $ModDir "gitl_ready.json"
    $needsSpace = $false

    if (Test-Path -LiteralPath $readyPath) {
        try {
            $raw = Get-Content -LiteralPath $readyPath -Raw -Encoding UTF8 -ErrorAction Stop
            if ([string]::IsNullOrWhiteSpace($raw)) { return }
            $st = $raw | ConvertFrom-Json
            $simAdvancing = ($null -ne $st.PSObject.Properties["simAdvancing"] -and [bool]$st.simAdvancing)
            $onMainMenu = ($null -ne $st.PSObject.Properties["onMainMenu"] -and [bool]$st.onMainMenu)
            $inMenu = ($null -ne $st.PSObject.Properties["inMenu"] -and [bool]$st.inMenu)
            # NEVER pulse Space once gameplay simulation is advancing, on the main menu, or in pause/inventory menus
            if ($simAdvancing -or $onMainMenu -or $inMenu) { return }

            if ($null -ne $st.PSObject.Properties["inEngagement"] -and [bool]$st.inEngagement) { $needsSpace = $true }
            if ($null -ne $st.PSObject.Properties["inInitUser"] -and [bool]$st.inInitUser) { $needsSpace = $true }
            if ($null -ne $st.PSObject.Properties["loadingSkipReady"] -and [bool]$st.loadingSkipReady) { $needsSpace = $true }
            if ($null -ne $st.PSObject.Properties["inInitialLoading"] -and [bool]$st.inInitialLoading) { $needsSpace = $true }
            if (-not $needsSpace -and $AllowLoadingSkipPulse) {
                $isPreGame = ($null -ne $st.PSObject.Properties["isPreGame"] -and [bool]$st.isPreGame)
                if (-not $isPreGame) {
                    $needsSpace = $true
                } elseif ($BootStartUtc -ne [datetime]::MinValue -and ($nowUtc - $BootStartUtc).TotalSeconds -ge 8.0) {
                    $needsSpace = $true
                }
            }
        } catch {
            # Ignore transient read race while Lua renames gitl_ready.json
            return
        }
    } elseif ($AllowLoadingSkipPulse -and $BootStartUtc -ne [datetime]::MinValue -and ($nowUtc - $BootStartUtc).TotalSeconds -ge 8.0) {
        $needsSpace = $true
    }

    if (-not $needsSpace) { return }
    Ensure-WindowCaptureType
    $proc = Get-Process -Name "Cyberpunk2077" -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne [IntPtr]::Zero } | Select-Object -First 1
    if ($null -ne $proc) {
        $script:LastSpacePulseUtc = $nowUtc
        $sent = [Cb2076WindowCaptureV2]::SendSpacePulse($proc.MainWindowHandle)
        if (-not $sent -and ($nowUtc - $script:LastSpaceWarnUtc).TotalSeconds -ge 10.0) {
            $script:LastSpaceWarnUtc = $nowUtc
            Write-Host "[WARN] SendSpacePulse could not focus Cyberpunk2077.exe window (PID=$($proc.Id)); loading screen skip pulse was not sent." -ForegroundColor Yellow
        }
    }
}

function Remove-FileWithRetry {
    param([string]$Path)
    if ([string]::IsNullOrWhiteSpace($Path)) { return }
    for ($attempt = 1; $attempt -le 6; $attempt++) {
        if (-not (Test-Path -LiteralPath $Path)) { return }
        try {
            Remove-Item -LiteralPath $Path -Force -ErrorAction Stop
            return
        } catch {
            Start-Sleep -Milliseconds (100 * $attempt)
        }
    }
    try { Remove-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue } catch {}
}

function Write-JsonAtomicHost {
    param(
        [string]$Path,
        [hashtable]$Obj
    )
    $jsonText = $Obj | ConvertTo-Json -Depth 15 -Compress
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    $lastErr = $null
    for ($attempt = 1; $attempt -le 8; $attempt++) {
        $tmpPath = "{0}.{1}.tmp" -f $Path, ([guid]::NewGuid().ToString("N"))
        try {
            [System.IO.File]::WriteAllText($tmpPath, $jsonText, $utf8NoBom)
            if (Test-Path -LiteralPath $Path) {
                Remove-FileWithRetry -Path $Path
            }
            Move-Item -LiteralPath $tmpPath -Destination $Path -Force -ErrorAction Stop
            return
        } catch {
            $lastErr = $_
            if (Test-Path -LiteralPath $tmpPath) {
                Remove-Item -LiteralPath $tmpPath -Force -ErrorAction SilentlyContinue
            }
            Start-Sleep -Milliseconds (120 * $attempt)
        }
    }
    throw ("Write-JsonAtomicHost failed for '{0}': {1}" -f $Path, $lastErr.Exception.Message)
}

function Test-ProcessHangState {
    param(
        [bool]$IsResponding,
        [double]$UnresponsiveSec,
        [bool]$CheckHeartbeat,
        [double]$HeartbeatAgeSec,
        [int]$ThresholdSec = 25
    )
    if ($ThresholdSec -le 0) {
        return [ordered]@{ IsHung = $false; Reason = "" }
    }
    if (-not $IsResponding -and $UnresponsiveSec -ge $ThresholdSec) {
        return [ordered]@{ IsHung = $true; Reason = ("Windows process not responding for {0:F1}s (>= {1}s)" -f $UnresponsiveSec, $ThresholdSec) }
    }
    if ($CheckHeartbeat -and $HeartbeatAgeSec -ge $ThresholdSec) {
        return [ordered]@{ IsHung = $true; Reason = ("CET main-loop heartbeat (gitl_ready.json) stale for {0:F1}s (>= {1}s)" -f $HeartbeatAgeSec, $ThresholdSec) }
    }
    return [ordered]@{ IsHung = $false; Reason = "" }
}

function Stop-CyberpunkProcessForced {
    param(
        [string]$Reason = "hang/cleanup safety",
        [string]$RecordPath = $script:ManagedGamePath
    )
    if ([string]::IsNullOrWhiteSpace($RecordPath) -or -not (Test-Path -LiteralPath $RecordPath)) {
        Write-Host "[WARN] Stop-CyberpunkProcessForced refused ($Reason): managed_game.json not found at '$RecordPath' (never killing unmanaged human session)." -ForegroundColor Yellow
        return $false
    }
    $recPid = 0
    $recTicks = [int64]0
    try {
        $recObj = Get-Content -LiteralPath $RecordPath -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($null -eq $recObj -or $null -eq $recObj.PSObject.Properties["pid"] -or $null -eq $recObj.PSObject.Properties["start_time_utc_ticks"]) {
            throw "missing pid or start_time_utc_ticks"
        }
        $recPid = [int]$recObj.pid
        $recTicks = [int64]$recObj.start_time_utc_ticks
        if ($recPid -le 0 -or $recTicks -le 0) {
            throw "invalid pid=$recPid or start_time_utc_ticks=$recTicks"
        }
    } catch {
        Write-Host "[WARN] Stop-CyberpunkProcessForced refused ($Reason): corrupt managed_game.json '$RecordPath' ($($_.Exception.Message))." -ForegroundColor Yellow
        return $false
    }

    $matchedProc = $null
    foreach ($p in @(Get-Process -Name "Cyberpunk2077" -ErrorAction SilentlyContinue)) {
        if ($p.Id -eq $recPid) {
            $actualTicks = [int64]0
            try { $actualTicks = Get-ProcessFileTimeTicks -Process $p } catch {}
            if ($actualTicks -eq $recTicks) {
                $matchedProc = $p
                break
            }
        }
    }
    if ($null -eq $matchedProc) {
        Write-Host "[WARN] Stop-CyberpunkProcessForced refused ($Reason): no Cyberpunk2077.exe matches managed PID=$recPid ticks=$recTicks." -ForegroundColor Yellow
        return $false
    }

    Write-Host "[HANG-GUARD] Force-terminating managed Cyberpunk2077.exe PID=$recPid ($Reason)..." -ForegroundColor Red
    try { Stop-Process -Id $recPid -Force -ErrorAction SilentlyContinue } catch {}
    try { Wait-Process -Id $recPid -Timeout 10 -ErrorAction SilentlyContinue } catch {}
    foreach ($repName in @("REDEngineErrorReporter", "CrashReporter")) {
        $repProcs = @(Get-Process -Name $repName -ErrorAction SilentlyContinue)
        foreach ($rp in $repProcs) {
            try { Stop-Process -Id $rp.Id -Force -ErrorAction SilentlyContinue } catch {}
        }
    }
    Remove-ManagedGameRecord -RecordPath $RecordPath
    return $true
}

function Invoke-CetRpc {
    param(
        [string]$ModDir,
        [hashtable]$CommandObj,
        [int]$WaitTimeoutSec = 60,
        [string]$ScreenshotOutDir = "",
        [bool]$AllowLoadingSkipPulse = $false,
        [bool]$RequireProcessAlive = $false,
        [bool]$EnableHeartbeatHangCheck = $false,
        [int]$HangThresholdOverrideSec = 0
    )
    $cmdPath = Join-Path $ModDir "gitl_cmd.json"
    $resPath = Join-Path $ModDir "gitl_result.json"
    $readyPath = Join-Path $ModDir "gitl_ready.json"
    $shotReqPath = Join-Path $ModDir "gitl_screenshot_req.json"
    $shotAckPath = Join-Path $ModDir "gitl_screenshot_ack.json"

    if (-not $CommandObj.ContainsKey("id")) {
        $CommandObj["id"] = [guid]::NewGuid().ToString("N")
    }
    $reqId = [string]$CommandObj["id"]

    Remove-FileWithRetry -Path $resPath
    Remove-FileWithRetry -Path $shotReqPath
    Remove-FileWithRetry -Path $shotAckPath

    Write-JsonAtomicHost -Path $cmdPath -Obj $CommandObj

    $capturedPreCleanupShot = $null
    $capturedScreenshots = New-Object System.Collections.ArrayList
    $deadline = (Get-Date).AddSeconds($WaitTimeoutSec)
    $unresponsiveSinceUtc = [datetime]::MinValue
    $lastHeartbeatUtc = (Get-Date).ToUniversalTime()
    $initReadyItem = if (Test-Path -LiteralPath $readyPath) { Get-Item -LiteralPath $readyPath -ErrorAction SilentlyContinue } else { $null }
    $lastReadyWriteUtc = if ($null -ne $initReadyItem) { $initReadyItem.LastWriteTimeUtc } else { [datetime]::MinValue }
    while ((Get-Date) -lt $deadline) {
        $nowUtc = (Get-Date).ToUniversalTime()
        if ($MaxRunSeconds -gt 0 -and ($nowUtc - $script:RunnerStartUtc).TotalSeconds -ge $MaxRunSeconds) {
            Stop-CyberpunkProcessForced -Reason ("overall MaxRunSeconds=${MaxRunSeconds}s exceeded")
            throw "Overall runner wall-clock ceiling (${MaxRunSeconds}s) exceeded during RPC '$($CommandObj["cmd"])' (id='$reqId')."
        }

        # Fail fast if Cyberpunk2077 exited/crashed OR froze mid-RPC (never stall overnight!)
        if ($RequireProcessAlive -and ([string]$CommandObj["cmd"] -ne "exit_game")) {
            $aliveProc = Get-Process -Name "Cyberpunk2077" -ErrorAction SilentlyContinue | Select-Object -First 1
            if ($null -eq $aliveProc) {
                throw "Cyberpunk2077.exe exited/crashed during RPC '$($CommandObj["cmd"])' (id='$reqId')."
            }
            $isResp = $true
            try { $isResp = [bool]$aliveProc.Responding } catch { $isResp = $true }
            if (-not $isResp) {
                if ($unresponsiveSinceUtc -eq [datetime]::MinValue) { $unresponsiveSinceUtc = $nowUtc }
            } else {
                $unresponsiveSinceUtc = [datetime]::MinValue
            }
            $unrespSec = if ($unresponsiveSinceUtc -ne [datetime]::MinValue) { ($nowUtc - $unresponsiveSinceUtc).TotalSeconds } else { 0.0 }

            if (Test-Path -LiteralPath $readyPath) {
                $rItem = Get-Item -LiteralPath $readyPath -ErrorAction SilentlyContinue
                if ($null -ne $rItem -and $rItem.LastWriteTimeUtc -ne $lastReadyWriteUtc) {
                    $lastReadyWriteUtc = $rItem.LastWriteTimeUtc
                    $lastHeartbeatUtc = $nowUtc
                }
            }
            $hbAgeSec = ($nowUtc - $lastHeartbeatUtc).TotalSeconds
            $effHangThreshold = if ($HangThresholdOverrideSec -gt 0) { $HangThresholdOverrideSec } else { $HangThresholdSec }
            $hangCheck = Test-ProcessHangState -IsResponding $isResp -UnresponsiveSec $unrespSec -CheckHeartbeat $EnableHeartbeatHangCheck -HeartbeatAgeSec $hbAgeSec -ThresholdSec $effHangThreshold
            if ($hangCheck.IsHung) {
                Stop-CyberpunkProcessForced -Reason $hangCheck.Reason
                throw "Cyberpunk2077.exe hang detected during RPC '$($CommandObj["cmd"])' (id='$reqId'): $($hangCheck.Reason)."
            }
        }

        # Hands-free Space skip ONLY while start/loading screen is active and simAdvancing is false
        Invoke-AutoSkipSpaceIfNeeded -ModDir $ModDir -AllowLoadingSkipPulse $AllowLoadingSkipPulse

        # Service phase / pre-cleanup screenshot request from Lua
        if (-not [string]::IsNullOrWhiteSpace($ScreenshotOutDir) -and (Test-Path -LiteralPath $shotReqPath)) {
            try {
                $reqRaw = Get-Content -LiteralPath $shotReqPath -Raw -Encoding UTF8 -ErrorAction Stop
                $reqObj = $reqRaw | ConvertFrom-Json
                Remove-Item -LiteralPath $shotReqPath -Force -ErrorAction SilentlyContinue
                if ($null -ne $reqObj -and [string]$reqObj.id -eq $reqId) {
                    $phase = if ($null -ne $reqObj.PSObject.Properties["phase"]) { [string]$reqObj.phase } else { "pre_cleanup" }
                    $scName = if ($null -ne $reqObj.PSObject.Properties["scenario"]) { [string]$reqObj.scenario } else { "scenario" }
                    $shotPath = Join-Path $ScreenshotOutDir ("${scName}_${phase}.png")
                    $shotOk = Capture-GameScreenshot -OutPngPath $shotPath
                    if ($shotOk) {
                        $capturedPreCleanupShot = $shotPath
                        $capturedScreenshots.Add([ordered]@{ phase = $phase; path = $shotPath }) | Out-Null
                    }
                    Write-JsonAtomicHost -Path $shotAckPath -Obj @{ id = $reqId; phase = $phase; ok = $shotOk }
                }
            } catch {
                # Retry next poll if still renaming
            }
        }

        if (Test-Path -LiteralPath $resPath) {
            Start-Sleep -Milliseconds 100
            try {
                $raw = Get-Content -LiteralPath $resPath -Raw -Encoding UTF8 -ErrorAction Stop
                if (-not [string]::IsNullOrWhiteSpace($raw)) {
                    $parsed = $raw | ConvertFrom-Json
                    if ($null -ne $parsed -and $null -ne $parsed.PSObject.Properties["id"] -and [string]$parsed.id -eq $reqId) {
                        Remove-FileWithRetry -Path $resPath
                        $parsed | Add-Member -NotePropertyName "_preCleanupScreenshot" -NotePropertyValue $capturedPreCleanupShot -Force
                        $parsed | Add-Member -NotePropertyName "_screenshots" -NotePropertyValue @($capturedScreenshots) -Force
                        return $parsed
                    }
                }
            } catch {
                # Retry if still renaming
            }
        }
        Start-Sleep -Milliseconds 200
    }
    throw "CET File-RPC timeout after ${WaitTimeoutSec}s waiting for response to cmd='$($CommandObj["cmd"])' id='$reqId'."
}

# -----------------------------------------------------------------------------
# Offline Self-Test Mode (-SelfTest): Zero touch to Saved Games or GameDir
# -----------------------------------------------------------------------------
if ($SelfTest) {
    Write-Host "=== Edgerunners 2076 GITL Runner Offline Self-Test ==="
    $tmp = Join-Path $env:TEMP ("cb2076_gitl_selftest_" + [guid]::NewGuid().ToString("N"))
    New-Item -ItemType Directory -Path $tmp -Force | Out-Null
    try {
        # 1. Resolve-CetHarnessModDir with 0, 1, and 2 fake harness folders (proves $harnessDirs fix)
        $fakeGame0 = Join-Path $tmp "fake_game_0"
        $mods0 = Join-Path $fakeGame0 "bin\x64\plugins\cyber_engine_tweaks\mods"
        New-Item -ItemType Directory -Path $mods0 -Force | Out-Null
        $r0 = Resolve-CetHarnessModDir -TargetGameDir $fakeGame0 -ExplicitModName ""
        if ($r0.ModName -ne "Edgerunners2076Dev") { throw "SelfTest(1a): expected fallback Edgerunners2076Dev, got $($r0.ModName)" }

        $dirA = Join-Path $mods0 "Edgerunners2076Dev"
        New-Item -ItemType Directory -Path $dirA -Force | Out-Null
        [System.IO.File]::WriteAllText((Join-Path $dirA "init.lua"), 'local EdgerunnersDev = { stateSystemName = "Edgerunners2076.EdgerunnersStateSystem" }', (New-Object System.Text.UTF8Encoding($false)))
        $r1 = Resolve-CetHarnessModDir -TargetGameDir $fakeGame0 -ExplicitModName ""
        if ($r1.ModName -ne "Edgerunners2076Dev") { throw "SelfTest(1b): expected single match Edgerunners2076Dev, got $($r1.ModName)" }

        $dirB = Join-Path $mods0 "Edgerunners2076"
        New-Item -ItemType Directory -Path $dirB -Force | Out-Null
        [System.IO.File]::WriteAllText((Join-Path $dirB "init.lua"), 'local EdgerunnersDev = { stateSystemName = "Edgerunners2076.EdgerunnersStateSystem" }', (New-Object System.Text.UTF8Encoding($false)))
        $dupThrew = $false
        try {
            $null = Resolve-CetHarnessModDir -TargetGameDir $fakeGame0 -ExplicitModName ""
        } catch {
            if ($_.Exception.Message -match "Duplicate Edgerunners2076 CET harness") { $dupThrew = $true }
        }
        if (-not $dupThrew) { throw "SelfTest(1c): expected duplicate harness folder guard to throw." }
        $r2 = Resolve-CetHarnessModDir -TargetGameDir $fakeGame0 -ExplicitModName "Edgerunners2076Dev"
        if ($r2.ModName -ne "Edgerunners2076Dev") { throw "SelfTest(1d): explicit -CetModName failed." }
        Write-Host "[PASS] Resolve-CetHarnessModDir verified for 0, 1, and 2 harness folders (no `$Matches collision)." -ForegroundColor Green

        # 2. Log baseline-diff across recreated/truncated files + benign allowlist + Edgerunners2076 isPrevention rejection + ReportQueue detection
        $fakeGameLog = Join-Path $tmp "fake_game_log"
        $fakeTweakDir = Join-Path $fakeGameLog "red4ext\plugins\TweakXL"
        $fakeRqDir = Join-Path $tmp "fake_rq"
        New-Item -ItemType Directory -Path $fakeTweakDir, $fakeRqDir -Force | Out-Null

        $tweakLog = Join-Path $fakeTweakDir "TweakXL-2026-12-24-10-08-36.log"
        [System.IO.File]::WriteAllText($tweakLog, "HEADER_RUN_1`r`n[error] Character.Edgerunners2078_David: Unknown property isPrevention.`r`n", (New-Object System.Text.UTF8Encoding($false)))
        $preCrash = Join-Path $fakeRqDir "Cyberpunk2077-20261201-000000-111-222"
        New-Item -ItemType Directory -Path $preCrash -Force | Out-Null

        $baseSnap = Get-LogBaselineSnapshot -TargetGameDir $fakeGameLog -TargetModName "" -TargetReportQueueDir $fakeRqDir
        # Append benign allowlisted sibling line -> must still produce 0 errors
        [System.IO.File]::AppendAllText($tweakLog, "[error] Character.Edgerunners2078_Lucy: Unknown property isPrevention.`r`n", (New-Object System.Text.UTF8Encoding($false)))
        $cleanDiff = Get-LogAndCrashDiff -Baseline $baseSnap -TargetGameDir $fakeGameLog -TargetModName "" -TargetReportQueueDir $fakeRqDir
        if ($cleanDiff.LogErrors.Count -ne 0 -or $cleanDiff.NewCrashes.Count -ne 0) {
            throw "SelfTest(2a): benign allowlisted line or pre-existing crash was falsely flagged."
        }

        # Append Character.Edgerunners2076_* Unknown property isPrevention -> MUST now be flagged as a real error!
        [System.IO.File]::AppendAllText($tweakLog, "[error] Character.Edgerunners2076_Lucy: Unknown property isPrevention.`r`n", (New-Object System.Text.UTF8Encoding($false)))
        $isPrevDiff = Get-LogAndCrashDiff -Baseline $baseSnap -TargetGameDir $fakeGameLog -TargetModName "" -TargetReportQueueDir $fakeRqDir
        if ($isPrevDiff.LogErrors.Count -ne 1) {
            throw "SelfTest(2a-2076): expected Edgerunners2076 isPrevention error to be flagged (got $($isPrevDiff.LogErrors.Count))."
        }

        # Truncate & rewrite file with shorter content + different first line -> must scan from byte 0 and catch new error!
        [System.IO.File]::WriteAllText($tweakLog, "HEADER_RUN_2`r`n[error] Short truncated real failure!`r`n", (New-Object System.Text.UTF8Encoding($false)))
        $newCrash = Join-Path $fakeRqDir "Cyberpunk2077-20261224-120000-333-444"
        New-Item -ItemType Directory -Path $newCrash -Force | Out-Null
        [System.IO.File]::WriteAllText((Join-Path $newCrash "stacktrace.txt"), "Access violation 0xC0000005`r`n", (New-Object System.Text.UTF8Encoding($false)))

        $dirtyDiff = Get-LogAndCrashDiff -Baseline $baseSnap -TargetGameDir $fakeGameLog -TargetModName "" -TargetReportQueueDir $fakeRqDir
        if ($dirtyDiff.LogErrors.Count -ne 1 -or $dirtyDiff.NewCrashes.Count -ne 1) {
            throw "SelfTest(2b): expected 1 new log error & 1 new crash after truncation/recreation, got $($dirtyDiff.LogErrors.Count) / $($dirtyDiff.NewCrashes.Count)."
        }
        Write-Host "[PASS] Log diff (truncation/first-line hash reset + allowlist + Edgerunners2076 isPrevention rejection + ReportQueue) verified." -ForegroundColor Green

        # 3. Zero-overwrite unused ManualSave-9xx selection, AutoSave zip backup, new-autosave deletion, rotated-out restore, & stale journal replay
        $fakeSavedGames = Join-Path $tmp "fake_saved_games"
        $occupied900 = Join-Path $fakeSavedGames "ManualSave-900"
        $preAuto0 = Join-Path $fakeSavedGames "AutoSave-0"
        $preQuick0 = Join-Path $fakeSavedGames "QuickSave-0"
        $fixtureDir = Join-Path $tmp "fixture_S1"
        $journalFile = Join-Path $tmp "active_save_journal.json"
        $zipFile = Join-Path $tmp "backup.zip"
        New-Item -ItemType Directory -Path $occupied900, $preAuto0, $preQuick0, $fixtureDir -Force | Out-Null
        [System.IO.File]::WriteAllText((Join-Path $occupied900 "keep.txt"), "USER_900", (New-Object System.Text.UTF8Encoding($false)))
        [System.IO.File]::WriteAllText((Join-Path $preAuto0 "orig_auto.txt"), "USER_AUTO_0", (New-Object System.Text.UTF8Encoding($false)))
        [System.IO.File]::WriteAllText((Join-Path $preQuick0 "orig_quick.txt"), "USER_QUICK_0", (New-Object System.Text.UTF8Encoding($false)))
        [System.IO.File]::WriteAllText((Join-Path $fixtureDir "sav.dat"), "FIXTURE_SAV", (New-Object System.Text.UTF8Encoding($false)))
        $rawMeta = '{"Data":{"metadata":{"name":"ManualSave-29","timestamp":1234567890123456789}}}'
        [System.IO.File]::WriteAllText((Join-Path $fixtureDir "metadata.9.json"), $rawMeta, (New-Object System.Text.UTF8Encoding($false)))

        $jStage = Stage-DisposableSaveFixtureSafe -FixtureDir $fixtureDir -TargetSavedGamesDir $fakeSavedGames -JournalPath $journalFile -BackupZipPath $zipFile -RunId "selftest"
        if ($jStage.schemaVersion -ne 1) {
            throw "SelfTest(3a-schema): expected schemaVersion=1 on returned journal object, got $($jStage.schemaVersion)."
        }
        $parsedJournal = Get-Content -LiteralPath $journalFile -Raw -Encoding UTF8 | ConvertFrom-Json
        if ([int]$parsedJournal.schemaVersion -ne 1) {
            throw "SelfTest(3a-schema-json): expected written active_save_journal.json schemaVersion=1, got $($parsedJournal.schemaVersion)."
        }
        if ($jStage.stagedSlotName -ne "ManualSave-901") {
            throw "SelfTest(3a): expected unused ManualSave-901 when 900 is occupied, got $($jStage.stagedSlotName)."
        }
        # Verify metadata.9.json copied verbatim (no rewriting)
        $copiedMeta = Get-Content -LiteralPath (Join-Path $jStage.stagedSlotDir "metadata.9.json") -Raw
        if ($copiedMeta -ne $rawMeta) {
            throw "SelfTest(3b): metadata.9.json was modified instead of copied verbatim."
        }
        # Simulate game creating AutoSave-1 & QuickSave-2, and overwriting AutoSave-0 & QuickSave-0 in place
        Start-Sleep -Milliseconds 50
        $newAuto1 = Join-Path $fakeSavedGames "AutoSave-1"
        $newQuick2 = Join-Path $fakeSavedGames "QuickSave-2"
        New-Item -ItemType Directory -Path $newAuto1, $newQuick2 -Force | Out-Null
        [System.IO.File]::WriteAllText((Join-Path $newAuto1 "new_auto.txt"), "FIXTURE_AUTO_1", (New-Object System.Text.UTF8Encoding($false)))
        [System.IO.File]::WriteAllText((Join-Path $newQuick2 "new_quick.txt"), "FIXTURE_QUICK_2", (New-Object System.Text.UTF8Encoding($false)))
        [System.IO.File]::WriteAllText((Join-Path $preAuto0 "orig_auto.txt"), "OVERWRITTEN_BY_FIXTURE", (New-Object System.Text.UTF8Encoding($false)))
        [System.IO.File]::WriteAllText((Join-Path $preQuick0 "orig_quick.txt"), "OVERWRITTEN_QUICK_BY_FIXTURE", (New-Object System.Text.UTF8Encoding($false)))

        # NEW-3 check: when game process is still running, journal MUST be preserved (no premature recovery)
        $deferredRec = Invoke-SaveJournalRecovery -JournalPath $journalFile -GameIsRunning $true -ExpectedSavedGamesDir $fakeSavedGames
        if ($deferredRec -or -not (Test-Path -LiteralPath $journalFile)) {
            throw "SelfTest(3c-alive): journal was prematurely deleted while game was running."
        }

        # Replay recovery once game exits (NEW-4: must restore in-place overwritten AutoSave-0 & QuickSave-0 from zip!)
        $recovered = Invoke-SaveJournalRecovery -JournalPath $journalFile -GameIsRunning $false -ExpectedSavedGamesDir $fakeSavedGames
        if (-not $recovered) { throw "SelfTest(3c): journal recovery returned false." }
        if (Test-Path -LiteralPath $jStage.stagedSlotDir) { throw "SelfTest(3d): staged ManualSave-901 was not deleted." }
        if (Test-Path -LiteralPath $newAuto1) { throw "SelfTest(3e): newly created AutoSave-1 was not deleted." }
        if (Test-Path -LiteralPath $newQuick2) { throw "SelfTest(3e-qs): newly created QuickSave-2 was not deleted." }
        $restoredAutoTxt = Get-Content -LiteralPath (Join-Path $preAuto0 "orig_auto.txt") -Raw
        if ($restoredAutoTxt -ne "USER_AUTO_0") { throw "SelfTest(3f): in-place overwritten AutoSave-0 was not restored from zip backup (got '$restoredAutoTxt')." }
        $restoredQuickTxt = Get-Content -LiteralPath (Join-Path $preQuick0 "orig_quick.txt") -Raw
        if ($restoredQuickTxt -ne "USER_QUICK_0") { throw "SelfTest(3f-qs): in-place overwritten QuickSave-0 was not restored from zip backup (got '$restoredQuickTxt')." }
        if (-not (Test-Path -LiteralPath (Join-Path $occupied900 "keep.txt"))) { throw "SelfTest(3g): existing ManualSave-900 was touched!" }
        if (Test-Path -LiteralPath $journalFile) { throw "SelfTest(3h): recovery journal was not removed after clean recovery." }

        # SelfTest(3i) (R-1): staging while an active journal exists MUST throw
        [System.IO.File]::WriteAllText($journalFile, '{"runId":"pending"}', (New-Object System.Text.UTF8Encoding($false)))
        $journalRefused = $false
        try {
            $null = Stage-DisposableSaveFixtureSafe -FixtureDir $fixtureDir -TargetSavedGamesDir $fakeSavedGames -JournalPath $journalFile -BackupZipPath $zipFile -RunId "selftest_dup"
        } catch {
            if ($_.Exception.Message -match "Previous fixture session still pending recovery") { $journalRefused = $true }
        }
        Remove-Item -LiteralPath $journalFile -Force -ErrorAction SilentlyContinue
        if (-not $journalRefused) { throw "SelfTest(3i): Stage-DisposableSaveFixtureSafe did not refuse when active journal exists." }

        # SelfTest(3j): fail-closed recovery on missing, corrupt, and zip-slip backupZipPath (user saves & journal untouched)
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        $fcStageDir = Join-Path $fakeSavedGames "ManualSave-902"
        New-Item -ItemType Directory -Path $fcStageDir -Force | Out-Null
        [System.IO.File]::WriteAllText((Join-Path $fcStageDir "sav.dat"), "STAGED_902", (New-Object System.Text.UTF8Encoding($false)))
        $corruptZip = Join-Path $tmp "corrupt_backup.zip"
        [System.IO.File]::WriteAllText($corruptZip, "NOT_A_VALID_ZIP", (New-Object System.Text.UTF8Encoding($false)))
        $slipZip = Join-Path $tmp "zipslip_backup.zip"
        $slipArch = [System.IO.Compression.ZipFile]::Open($slipZip, [System.IO.Compression.ZipArchiveMode]::Create)
        try {
            $slipEntry = $slipArch.CreateEntry("..\escaped_zipslip.txt")
            $swSlip = New-Object System.IO.StreamWriter($slipEntry.Open())
            $swSlip.Write("EVIL")
            $swSlip.Dispose()
        } finally {
            $slipArch.Dispose()
        }
        foreach ($badCase in @(
            @{ Label = "missing_zip"; Path = (Join-Path $tmp "does_not_exist.zip") },
            @{ Label = "corrupt_zip"; Path = $corruptZip },
            @{ Label = "zip_slip";    Path = $slipZip }
        )) {
            $fcJournalObj = [ordered]@{
                schemaVersion            = 1
                runId                    = "fc_" + $badCase.Label
                savedGamesDir            = $fakeSavedGames
                stagedSlotName           = "ManualSave-902"
                stagedSlotDir            = $fcStageDir
                preExistingVolatileSaves = @("AutoSave-0")
                backupZipPath            = $badCase.Path
                runStartUtcTicks         = [int64]1
            }
            [System.IO.File]::WriteAllText($journalFile, ($fcJournalObj | ConvertTo-Json -Depth 6), (New-Object System.Text.UTF8Encoding($false)))
            $fcThrew = $false
            try {
                $null = Invoke-SaveJournalRecovery -JournalPath $journalFile -GameIsRunning $false -ExpectedSavedGamesDir $fakeSavedGames
            } catch {
                $fcThrew = $true
            }
            if (-not $fcThrew) {
                throw "SelfTest(3j-$($badCase.Label)): Invoke-SaveJournalRecovery did not fail closed."
            }
            if (-not (Test-Path -LiteralPath $journalFile)) {
                throw "SelfTest(3j-$($badCase.Label)): journal was deleted on fail-closed error!"
            }
            if (-not (Test-Path -LiteralPath (Join-Path $preAuto0 "orig_auto.txt"))) {
                throw "SelfTest(3j-$($badCase.Label)): user AutoSave-0 was deleted on fail-closed error!"
            }
            if (-not (Test-Path -LiteralPath $fcStageDir)) {
                throw "SelfTest(3j-$($badCase.Label)): staged dir was deleted before backup validation!"
            }
        }
        Remove-Item -LiteralPath $journalFile -Force -ErrorAction SilentlyContinue
        Remove-Item -LiteralPath $fcStageDir -Recurse -Force -ErrorAction SilentlyContinue
        Write-Host "[PASS] Zero-overwrite ManualSave-9xx, alive-game journal preservation, in-place AutoSave overwrite restore, fail-closed missing/corrupt/zip-slip recovery (3j), and active-journal refusal (3i) verified." -ForegroundColor Green

        # 4. Destructive scenario gate refusal when unfixtured (both -Attach AND -LaunchGame without -SaveFixture)
        $gateBlocked = $false
        try {
            Assert-DestructiveGate -ScenarioList @("weapon_lockout_hygiene", "lucy_tp_clearance") -IsUnfixtured $true -AllowDestructiveFlag $false
        } catch {
            if ($_.Exception.Message -match "Refusing destructive scenario") { $gateBlocked = $true }
        }
        if (-not $gateBlocked) { throw "SelfTest(4a): destructive gate failed to refuse lucy_tp_clearance without fixture." }
        Assert-DestructiveGate -ScenarioList @("weapon_lockout_hygiene") -IsUnfixtured $true -AllowDestructiveFlag $false
        Assert-DestructiveGate -ScenarioList @("h10_bot_and_raid", "lucy_tp_clearance") -IsUnfixtured $true -AllowDestructiveFlag $true
        Assert-DestructiveGate -ScenarioList @("h10_bot_and_raid", "lucy_tp_clearance") -IsUnfixtured $false -AllowDestructiveFlag $false
        Write-Host "[PASS] Destructive scenario gate verified (unfixtured -Attach/-LaunchGame refuses destructive incl. lucy_tp_clearance unless -AllowDestructive)." -ForegroundColor Green

        # 5. 64-pixel black-frame detector on synthetic black vs non-black bitmaps
        Ensure-WindowCaptureType
        $blackPng = Join-Path $tmp "black.png"
        $colorPng = Join-Path $tmp "color.png"
        $bmpB = New-Object System.Drawing.Bitmap(160, 160)
        $gB = [System.Drawing.Graphics]::FromImage($bmpB)
        $gB.Clear([System.Drawing.Color]::FromArgb(255, 2, 2, 2))
        $gB.Dispose()
        $bmpB.Save($blackPng, [System.Drawing.Imaging.ImageFormat]::Png)
        $bmpB.Dispose()

        $bmpC = New-Object System.Drawing.Bitmap(160, 160)
        $gC = [System.Drawing.Graphics]::FromImage($bmpC)
        $gC.Clear([System.Drawing.Color]::FromArgb(255, 40, 120, 200))
        $gC.Dispose()
        $bmpC.Save($colorPng, [System.Drawing.Imaging.ImageFormat]::Png)
        $bmpC.Dispose()

        if (-not [Cb2076WindowCaptureV2]::IsPngFileNearBlack($blackPng)) { throw "SelfTest(5a): black frame not detected." }
        if ([Cb2076WindowCaptureV2]::IsPngFileNearBlack($colorPng)) { throw "SelfTest(5b): non-black frame falsely flagged as black." }
        if ([Cb2076WindowCaptureV2]::ForceForegroundWindow([IntPtr]::Zero)) { throw "SelfTest(5c): ForceForegroundWindow(IntPtr.Zero) should return false." }
        Write-Host "[PASS] 64-pixel black-frame detector & ForceForegroundWindow(Zero) verified on synthetic black and non-black PNGs." -ForegroundColor Green

        # 6. Runner crash fail-fast check: Invoke-CetRpc -RequireProcessAlive must throw < 2s when Cyberpunk2077 is not running
        $liveCp = Get-Process -Name "Cyberpunk2077" -ErrorAction SilentlyContinue
        if ($null -eq $liveCp) {
            $fakeRpcDir = Join-Path $tmp "fake_rpc"
            New-Item -ItemType Directory -Path $fakeRpcDir -Force | Out-Null
            $sw = [System.Diagnostics.Stopwatch]::StartNew()
            $crashThrew = $false
            try {
                $null = Invoke-CetRpc -ModDir $fakeRpcDir -CommandObj @{ cmd = "load_save"; saveName = "ManualSave-900" } -WaitTimeoutSec 30 -RequireProcessAlive $true
            } catch {
                if ($_.Exception.Message -match "exited/crashed during RPC") { $crashThrew = $true }
            }
            $sw.Stop()
            if (-not $crashThrew -or $sw.Elapsed.TotalSeconds -ge 2.0) {
                throw "SelfTest(6): Invoke-CetRpc fail-fast did not abort cleanly < 2s (threw=$crashThrew, elapsed=$($sw.Elapsed.TotalSeconds)s)."
            }
            Write-Host "[PASS] Invoke-CetRpc dead-process fail-fast verified ($([math]::Round($sw.Elapsed.TotalSeconds, 3))s)." -ForegroundColor Green
        } else {
            Write-Host "[SKIP] SelfTest(6) skipped because Cyberpunk2077.exe is currently running." -ForegroundColor Yellow
        }

        # 7. Hang detector unit checks (Responding + gitl_ready.json heartbeat staleness)
        $hFresh = Test-ProcessHangState -IsResponding $true -UnresponsiveSec 0.0 -CheckHeartbeat $true -HeartbeatAgeSec 4.0 -ThresholdSec 25
        if ($hFresh.IsHung) { throw "SelfTest(7a): fresh process falsely flagged as hung." }
        $hStale = Test-ProcessHangState -IsResponding $true -UnresponsiveSec 0.0 -CheckHeartbeat $true -HeartbeatAgeSec 26.0 -ThresholdSec 25
        if (-not $hStale.IsHung) { throw "SelfTest(7b): stale CET heartbeat not detected as hung." }
        $hUnresp = Test-ProcessHangState -IsResponding $false -UnresponsiveSec 26.0 -CheckHeartbeat $false -HeartbeatAgeSec 0.0 -ThresholdSec 25
        if (-not $hUnresp.IsHung) { throw "SelfTest(7c): unresponsive process not detected as hung." }
        Write-Host "[PASS] Hang detector (Test-ProcessHangState) verified for fresh, stale-heartbeat, and unresponsive states." -ForegroundColor Green

        # 8. managed_game.json atomic write/schema + clean removal
        $fakeManagedPath = Join-Path $tmp "state\managed_game.json"
        $selfProc = Get-Process -Id $PID
        $selfTicks = Get-ProcessFileTimeTicks -Process $selfProc
        Write-ManagedGameRecord -RecordPath $fakeManagedPath -GamePid $PID -StartFileTimeTicks $selfTicks -ExePath "C:\Fake\Cyberpunk2077.exe" -CurrentRunId "selftest_mg"
        if (-not (Test-Path -LiteralPath $fakeManagedPath)) {
            throw "SelfTest(8a): managed_game.json was not written."
        }
        $mgObj = Get-Content -LiteralPath $fakeManagedPath -Raw -Encoding UTF8 | ConvertFrom-Json
        if ([int]$mgObj.pid -ne $PID -or [int64]$mgObj.start_time_utc_ticks -ne $selfTicks -or [string]$mgObj.exe_path -ne "C:\Fake\Cyberpunk2077.exe" -or [string]$mgObj.run_id -ne "selftest_mg" -or [string]::IsNullOrWhiteSpace([string]$mgObj.start_time_utc)) {
            throw "SelfTest(8b): managed_game.json schema/field mismatch."
        }
        Remove-ManagedGameRecord -RecordPath $fakeManagedPath
        if (Test-Path -LiteralPath $fakeManagedPath) {
            throw "SelfTest(8c): managed_game.json was not removed."
        }
        # SelfTest(8d): Stop-CyberpunkProcessForced must refuse when managed_game.json is missing, corrupt, or mismatched
        if (Stop-CyberpunkProcessForced -Reason "selftest missing" -RecordPath $fakeManagedPath) {
            throw "SelfTest(8d-missing): Stop-CyberpunkProcessForced should return false when record is missing."
        }
        [System.IO.File]::WriteAllText($fakeManagedPath, "{bad json", (New-Object System.Text.UTF8Encoding($false)))
        if (Stop-CyberpunkProcessForced -Reason "selftest corrupt" -RecordPath $fakeManagedPath) {
            throw "SelfTest(8d-corrupt): Stop-CyberpunkProcessForced should return false when record is corrupt."
        }
        Write-ManagedGameRecord -RecordPath $fakeManagedPath -GamePid 999999 -StartFileTimeTicks 123456789 -ExePath "C:\Fake\Cyberpunk2077.exe" -CurrentRunId "selftest_mismatch"
        if (Stop-CyberpunkProcessForced -Reason "selftest mismatch" -RecordPath $fakeManagedPath) {
            throw "SelfTest(8d-mismatch): Stop-CyberpunkProcessForced should return false when PID/ticks do not match."
        }
        Remove-ManagedGameRecord -RecordPath $fakeManagedPath
        Write-Host "[PASS] managed_game.json atomic write/schema, cleanup, & Stop-CyberpunkProcessForced guard (SelfTest 8) verified." -ForegroundColor Green

        # 9. Prune-SaveBackupZips retention + active-journal protection + fail-closed on corrupt journal
        $fakeBackupsDir = Join-Path $tmp "backups_prune"
        New-Item -ItemType Directory -Path $fakeBackupsDir -Force | Out-Null
        $baseTime = (Get-Date).ToUniversalTime().AddHours(-12)
        $zipPaths = New-Object System.Collections.Generic.List[string]
        for ($zi = 1; $zi -le 11; $zi++) {
            $zp = Join-Path $fakeBackupsDir ("backup_{0:D2}.zip" -f $zi)
            [System.IO.File]::WriteAllText($zp, "ZIP_$zi", (New-Object System.Text.UTF8Encoding($false)))
            [System.IO.File]::SetLastWriteTimeUtc($zp, $baseTime.AddMinutes($zi * 10))
            $zipPaths.Add($zp) | Out-Null
        }
        $fakePruneJournal = Join-Path $tmp "prune_active_journal.json"
        # Corrupt journal MUST fail closed (return 0 and delete 0 zips)
        [System.IO.File]::WriteAllText($fakePruneJournal, "{CORRUPT_JSON", (New-Object System.Text.UTF8Encoding($false)))
        $corruptPruned = Prune-SaveBackupZips -BackupsDir $fakeBackupsDir -JournalPath $fakePruneJournal -KeepLatest 8
        if ($corruptPruned -ne 0 -or @(Get-ChildItem -LiteralPath $fakeBackupsDir -Filter "*.zip" -File).Count -ne 11) {
            throw "SelfTest(9-corrupt): Prune-SaveBackupZips did not fail closed on corrupt journal (deleted=$corruptPruned)."
        }
        $pjObj = [ordered]@{ schemaVersion = 1; backupZipPath = $zipPaths[0] }
        [System.IO.File]::WriteAllText($fakePruneJournal, ($pjObj | ConvertTo-Json -Depth 4), (New-Object System.Text.UTF8Encoding($false)))
        $prunedCount = Prune-SaveBackupZips -BackupsDir $fakeBackupsDir -JournalPath $fakePruneJournal -KeepLatest 8
        $remainingZips = @(Get-ChildItem -LiteralPath $fakeBackupsDir -Filter "*.zip" -File | Sort-Object Name)
        if ($prunedCount -ne 2 -or $remainingZips.Count -ne 9) {
            throw "SelfTest(9a): expected 2 deleted & 9 surviving zips (8 newest + 1 journal-protected oldest), got deleted=$prunedCount remaining=$($remainingZips.Count)."
        }
        if (-not (Test-Path -LiteralPath $zipPaths[0])) {
            throw "SelfTest(9b): journal-protected oldest backup zip was deleted."
        }
        if ((Test-Path -LiteralPath $zipPaths[1]) -or (Test-Path -LiteralPath $zipPaths[2])) {
            throw "SelfTest(9c): unprotected old backup zips (02/03) were not pruned."
        }
        Write-Host "[PASS] Prune-SaveBackupZips retention, active-journal protection, & corrupt-journal fail-closed (SelfTest 9) verified." -ForegroundColor Green

        # 10. deploy_to_gamedir.ps1 end-to-end verification in throwaway temp dirs
        $deployScript = Join-Path $PSScriptRoot "deploy_to_gamedir.ps1"
        $fakeSrc = Join-Path $tmp "deploy_src"
        $fakeDst = Join-Path $tmp "deploy_dst"
        New-Item -ItemType Directory -Path (Join-Path $fakeSrc "r6\scripts\Edgerunners2076"), (Join-Path $fakeSrc "r6\tweaks\Edgerunners2076"), (Join-Path $fakeSrc "archive\pc\mod"), (Join-Path $fakeSrc "tools\cet_dev_harness"), $fakeDst -Force | Out-Null
        [System.IO.File]::WriteAllText((Join-Path $fakeSrc "r6\scripts\Edgerunners2076\TestA.reds"), "module Edgerunners2076`n// A", (New-Object System.Text.UTF8Encoding($false)))
        [System.IO.File]::WriteAllText((Join-Path $fakeSrc "r6\tweaks\Edgerunners2076\test.yaml"), "Test.Key: 1`n", (New-Object System.Text.UTF8Encoding($false)))
        [System.IO.File]::WriteAllText((Join-Path $fakeSrc "archive\pc\mod\Edgerunners2076_Core.archive"), "ARC_CORE", (New-Object System.Text.UTF8Encoding($false)))
        [System.IO.File]::WriteAllText((Join-Path $fakeSrc "archive\pc\mod\Edgerunners2076_Voices_FrenchVanilla.archive"), "ARC_VO_1", (New-Object System.Text.UTF8Encoding($false)))
        [System.IO.File]::WriteAllText((Join-Path $fakeSrc "archive\pc\mod\Edgerunners2076.xl"), "journal: []`n", (New-Object System.Text.UTF8Encoding($false)))
        [System.IO.File]::WriteAllText((Join-Path $fakeSrc "tools\cet_dev_harness\init.lua"), "-- init", (New-Object System.Text.UTF8Encoding($false)))
        [System.IO.File]::WriteAllText((Join-Path $fakeSrc "tools\cet_dev_harness\scenarios.lua"), "-- scenarios", (New-Object System.Text.UTF8Encoding($false)))

        # 10a. Mandatory -GameDir enforcement (via non-interactive child powershell.exe)
        $p10a = Start-Process -FilePath "powershell.exe" -ArgumentList @("-NoProfile", "-NonInteractive", "-ExecutionPolicy", "Bypass", "-File", $deployScript, "-SourceDir", $fakeSrc, "-GameProcessName", "NoSuchProc_Cb2076") -WindowStyle Hidden -Wait -PassThru
        if ($p10a.ExitCode -eq 0) {
            throw "SelfTest(10a): deploy_to_gamedir.ps1 succeeded without mandatory -GameDir!"
        }

        # 10b. Initial deploy -> DEPLOY_OK
        $out1 = (& $deployScript -SourceDir $fakeSrc -GameDir $fakeDst -GameProcessName "NoSuchProc_Cb2076" | Out-String).Trim()
        if ($LASTEXITCODE -ne 0 -or $out1 -notmatch '^DEPLOY_OK ') {
            throw "SelfTest(10b): expected DEPLOY_OK, got exit=$LASTEXITCODE out='$out1'."
        }

        # 10c. Unchanged re-deploy -> DEPLOY_SKIPPED
        $out2 = (& $deployScript -SourceDir $fakeSrc -GameDir $fakeDst -GameProcessName "NoSuchProc_Cb2076" | Out-String).Trim()
        if ($LASTEXITCODE -ne 0 -or $out2 -notmatch '^DEPLOY_SKIPPED ') {
            throw "SelfTest(10c): expected DEPLOY_SKIPPED, got exit=$LASTEXITCODE out='$out2'."
        }

        # 10d. Deleted destination file triggers re-deploy (no stale skip)
        $dstRedsA = Join-Path $fakeDst "r6\scripts\Edgerunners2076\TestA.reds"
        Remove-Item -LiteralPath $dstRedsA -Force
        $out3 = (& $deployScript -SourceDir $fakeSrc -GameDir $fakeDst -GameProcessName "NoSuchProc_Cb2076" | Out-String).Trim()
        if ($LASTEXITCODE -ne 0 -or $out3 -notmatch '^DEPLOY_OK ' -or -not (Test-Path -LiteralPath $dstRedsA)) {
            throw "SelfTest(10d): deleted destination file did not trigger re-deploy (out='$out3')."
        }

        # 10e. Modified destination file (same length!) triggers re-deploy via SHA-256 verification
        [System.IO.File]::WriteAllText($dstRedsA, "module Edgerunners2076`n// X", (New-Object System.Text.UTF8Encoding($false)))
        $out4 = (& $deployScript -SourceDir $fakeSrc -GameDir $fakeDst -GameProcessName "NoSuchProc_Cb2076" | Out-String).Trim()
        if ($LASTEXITCODE -ne 0 -or $out4 -notmatch '^DEPLOY_OK ' -or (Get-Content -LiteralPath $dstRedsA -Raw) -ne "module Edgerunners2076`n// A") {
            throw "SelfTest(10e): modified destination file did not trigger re-deploy (out='$out4')."
        }

        # 10f. Stale .reds/.archive/.xl cleanup without touching sibling Edgerunners2078* files
        $staleReds = Join-Path $fakeDst "r6\scripts\Edgerunners2076\StaleOld.reds"
        $staleArc = Join-Path $fakeDst "archive\pc\mod\Edgerunners2076_Stale.archive"
        $staleXl = Join-Path $fakeDst "archive\pc\mod\Edgerunners2076_Stale.xl"
        $sibArc = Join-Path $fakeDst "archive\pc\mod\Edgerunners2078_Core.archive"
        $sibXl = Join-Path $fakeDst "archive\pc\mod\Edgerunners2078.xl"
        [System.IO.File]::WriteAllText($staleReds, "// stale", (New-Object System.Text.UTF8Encoding($false)))
        [System.IO.File]::WriteAllText($staleArc, "STALE_ARC", (New-Object System.Text.UTF8Encoding($false)))
        [System.IO.File]::WriteAllText($staleXl, "stale: true", (New-Object System.Text.UTF8Encoding($false)))
        [System.IO.File]::WriteAllText($sibArc, "SIBLING_ARC", (New-Object System.Text.UTF8Encoding($false)))
        [System.IO.File]::WriteAllText($sibXl, "sibling: true", (New-Object System.Text.UTF8Encoding($false)))
        $out5 = (& $deployScript -SourceDir $fakeSrc -GameDir $fakeDst -GameProcessName "NoSuchProc_Cb2076" | Out-String).Trim()
        if ($LASTEXITCODE -ne 0 -or $out5 -notmatch '^DEPLOY_OK ') {
            throw "SelfTest(10f): stale files did not trigger re-deploy (out='$out5')."
        }
        if ((Test-Path -LiteralPath $staleReds) -or (Test-Path -LiteralPath $staleArc) -or (Test-Path -LiteralPath $staleXl)) {
            throw "SelfTest(10f): stale .reds/.archive/.xl files were not cleaned up."
        }
        if (-not (Test-Path -LiteralPath $sibArc) -or -not (Test-Path -LiteralPath $sibXl)) {
            throw "SelfTest(10f): sibling Edgerunners2078* files were touched!"
        }

        # 10g. Competing voice-pack refusal
        [System.IO.File]::WriteAllText((Join-Path $fakeSrc "archive\pc\mod\Edgerunners2076_Voices_Chatterbox.archive"), "ARC_VO_2", (New-Object System.Text.UTF8Encoding($false)))
        $competingThrew = $false
        try {
            $null = & $deployScript -SourceDir $fakeSrc -GameDir $fakeDst -GameProcessName "NoSuchProc_Cb2076" -Force
        } catch {
            if ($_.Exception.Message -match "multiple competing voice packs") { $competingThrew = $true }
        }
        if (-not $competingThrew) {
            throw "SelfTest(10g): deploy_to_gamedir.ps1 did not refuse competing voice packs."
        }
        Write-Host "[PASS] deploy_to_gamedir.ps1 (mandatory -GameDir, DEPLOY_OK/SKIPPED, delete/modify re-deploy, stale .reds/.archive/.xl cleanup, sibling preservation, competing voice-pack refusal) (SelfTest 10) verified." -ForegroundColor Green

        # 11. Human-Save Guard on unwitnessed orphaned save journal (refuses deletion/overwrite when human_activity or post-run ManualSave exists)
        $hsgSaves = Join-Path $tmp "hsg_saves"
        $hsgState = Join-Path $tmp "hsg_state"
        $hsgAuto0 = Join-Path $hsgSaves "AutoSave-0"
        $hsgMan0  = Join-Path $hsgSaves "ManualSave-0"
        $hsgMan901 = Join-Path $hsgSaves "ManualSave-901"
        foreach ($d in @($hsgSaves, $hsgState, $hsgAuto0, $hsgMan0, $hsgMan901)) { New-Item -ItemType Directory -Path $d -Force | Out-Null }
        [System.IO.File]::WriteAllText((Join-Path $hsgAuto0 "sav.dat"), "HUMAN_AUTOSAVE", (New-Object System.Text.UTF8Encoding($false)))
        [System.IO.File]::WriteAllText((Join-Path $hsgMan0 "sav.dat"), "HUMAN_MANUAL", (New-Object System.Text.UTF8Encoding($false)))
        [System.IO.File]::WriteAllText((Join-Path $hsgMan901 "sav.dat"), "STAGED", (New-Object System.Text.UTF8Encoding($false)))
        $hsgJ = Join-Path $tmp "hsg_journal.json"
        $tOld = [DateTime]::UtcNow.AddMinutes(-20)
        [System.IO.File]::SetLastWriteTimeUtc((Join-Path $hsgMan0 "sav.dat"), [DateTime]::UtcNow.AddMinutes(-5))
        $hsgObj = [ordered]@{
            schemaVersion = 1; runId = "hsg1"; savedGamesDir = $hsgSaves; stagedSlotName = "ManualSave-901"; stagedSlotDir = $hsgMan901;
            preExistingVolatileSaves = @(); backupZipPath = ""; runStartUtcTicks = $tOld.Ticks; runMaxEndUtcTicks = $tOld.AddMinutes(5).Ticks
        }
        [System.IO.File]::WriteAllText($hsgJ, ($hsgObj | ConvertTo-Json -Depth 6), (New-Object System.Text.UTF8Encoding($false)))
        $hsgThrew = $false
        try {
            $null = Invoke-SaveJournalRecovery -JournalPath $hsgJ -GameIsRunning $false -ExpectedSavedGamesDir $hsgSaves -WitnessedManagedCleanup $false -BrokerStateDir $hsgState
        } catch {
            if ($_.Exception.Message -match 'HUMAN_SAVE_GUARD') { $hsgThrew = $true }
        }
        if (-not $hsgThrew -or -not (Test-Path -LiteralPath (Join-Path $hsgAuto0 "sav.dat")) -or -not (Test-Path -LiteralPath $hsgJ)) {
            throw "SelfTest(11): Human-Save Guard did not fail closed or mutated saves/journal."
        }
        Write-Host "[PASS] Human-Save Guard on orphaned save journal (SelfTest 11) verified." -ForegroundColor Green

        Write-Host "ALL GITL RUNNER SELF-TESTS PASSED." -ForegroundColor Green
        exit 0
    } finally {
        if (Test-Path -LiteralPath $tmp) {
            Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
}

# -----------------------------------------------------------------------------
# Live Execution Mode (-Attach or -LaunchGame)
# -----------------------------------------------------------------------------
if (-not $Attach -and -not $LaunchGame) {
    Write-Host "Usage: .\tools\run_live_tests.ps1 -Attach [-Suite readonly|smoke|all|...] [-Scenarios ...] [-AllowDestructive] [-SyncHarness]"
    Write-Host "   or: .\tools\run_live_tests.ps1 -LaunchGame -SaveFixture <name> [-Suite act1] [-ExitAfterRun]"
    Write-Host "   or: .\tools\run_live_tests.ps1 -SelfTest"
    exit 1
}

# Auto-replay any leftover save recovery journal from a previously interrupted run (only if game is not running)
foreach ($jPath in @($ActiveJournalPath, $LegacyActiveJournalPath)) {
    if (Test-Path -LiteralPath $jPath) {
        $runningAtStart = ($null -ne (Get-Process -Name "Cyberpunk2077" -ErrorAction SilentlyContinue))
        Write-Host "[WARN] Leftover save recovery journal detected ($jPath)..." -ForegroundColor Yellow
        $null = Invoke-SaveJournalRecovery -JournalPath $jPath -GameIsRunning $runningAtStart -ExpectedSavedGamesDir $SavedGamesDir
    }
}

$scenarioList = if ($Scenarios.Count -gt 0) { $Scenarios } else { Get-SuiteScenarios -SuiteName $Suite }
$isUnfixtured = (-not [bool]$LaunchGame) -or [string]::IsNullOrWhiteSpace($SaveFixture)
Assert-DestructiveGate -ScenarioList $scenarioList -IsUnfixtured $isUnfixtured -AllowDestructiveFlag ([bool]$AllowDestructive)

$cetInfo = Resolve-CetHarnessModDir -TargetGameDir $GameDir -ExplicitModName $CetModName
$cetModDir = $cetInfo.ModDir
$cetModNameResolved = $cetInfo.ModName

if ($SyncHarness) {
    if (-not (Test-Path -LiteralPath $cetModDir)) {
        New-Item -ItemType Directory -Path $cetModDir -Force | Out-Null
    }
    Copy-Item -LiteralPath $HarnessSourceLua -Destination (Join-Path $cetModDir "init.lua") -Force
    Copy-Item -LiteralPath $ScenariosSourceLua -Destination (Join-Path $cetModDir "scenarios.lua") -Force
    Write-Host "[INFO] Synced init.lua + scenarios.lua -> $cetModDir"
}

$runId = (Get-Date).ToString("yyyyMMdd_HHmmss")
$runOutDir = Join-Path $ResultsRoot $runId
New-Item -ItemType Directory -Path $runOutDir -Force | Out-Null

$baseline = Get-LogBaselineSnapshot -TargetGameDir $GameDir -TargetModName $cetModNameResolved -TargetReportQueueDir $ReportQueueDir
$stagedJournal = $null
$launchedByRunner = $false
$managedProc = $null
$managedStartTicks = [int64]0
$managedRecordWritten = $false
$zipBackupPath = ""
$scenarioResults = New-Object System.Collections.Generic.List[object]
$overallPass = $true
if ($MaxRunSeconds -le 0) {
    $MaxRunSeconds = [Math]::Max(360, 240 + (@($scenarioList).Count * ($TimeoutSec + 60)))
}

try {
    if ($LaunchGame) {
        $existingProc = Get-Process -Name "Cyberpunk2077" -ErrorAction SilentlyContinue
        if (-not [string]::IsNullOrWhiteSpace($SaveFixture)) {
            if (Test-Path -LiteralPath $ActiveJournalPath) {
                throw "Previous fixture session still pending recovery (game alive). Exit Cyberpunk 2077 and re-run."
            }
            if ($null -ne $existingProc -and -not $AllowDestructive) {
                throw "Cyberpunk2077.exe is already running; refusing to stage -SaveFixture and exit your live session to Main Menu without -AllowDestructive. Close the game first or pass -AllowDestructive."
            }
            if (-not $ExitAfterRun) {
                $ExitAfterRun = $true
                Write-Host "[INFO] -SaveFixture specified; forcing -ExitAfterRun so staged saves & autosave backups recover cleanly after exit."
            }
            $fixturePath = Join-Path $SavesFixtureRoot $SaveFixture
            $zipBackupPath = Join-Path $SaveBackupsRoot ($runId + ".zip")
            $stagedJournal = Stage-DisposableSaveFixtureSafe -FixtureDir $fixturePath -TargetSavedGamesDir $SavedGamesDir -JournalPath $ActiveJournalPath -BackupZipPath $zipBackupPath -RunId $runId
            Write-Host "[INFO] Staged save fixture '$SaveFixture' -> $($stagedJournal.stagedSlotName) (autosave backup: $zipBackupPath)"
        }
        if ($null -eq $existingProc) {
            $exePath = Join-Path $GameDir "bin\x64\Cyberpunk2077.exe"
            if (-not (Test-Path -LiteralPath $exePath)) {
                throw "Cyberpunk2077.exe not found at '$exePath'."
            }
            Write-Host "[INFO] Launching Cyberpunk2077.exe (-skipStartScreen --launcher-skip)..."
            $managedProc = Start-Process -FilePath $exePath -ArgumentList @("-skipStartScreen", "--launcher-skip") -WorkingDirectory (Split-Path $exePath -Parent) -PassThru
            $managedStartTicks = Get-ProcessFileTimeTicks -Process $managedProc
            Write-ManagedGameRecord -RecordPath $ManagedGamePath -GamePid $managedProc.Id -StartFileTimeTicks $managedStartTicks -ExePath $exePath -CurrentRunId $runId
            $managedRecordWritten = $true
            $launchedByRunner = $true
        }
    } else {
        $liveProc = Get-Process -Name "Cyberpunk2077" -ErrorAction SilentlyContinue
        if ($null -eq $liveProc) {
            throw "-Attach specified, but Cyberpunk2077.exe is not running."
        }
    }

    # Wait for CET File-RPC ping
    Write-Host "[INFO] Pinging CET File-RPC in '$cetModDir'..."
    $bootStartUtc = (Get-Date).ToUniversalTime()
    $pingOk = $false
    $pingDeadline = (Get-Date).AddSeconds($TimeoutSec)
    while ((Get-Date) -lt $pingDeadline) {
        Invoke-AutoSkipSpaceIfNeeded -ModDir $cetModDir -AllowLoadingSkipPulse $true -BootStartUtc $bootStartUtc
        try {
            $pong = Invoke-CetRpc -ModDir $cetModDir -CommandObj @{ cmd = "ping" } -WaitTimeoutSec 5 -AllowLoadingSkipPulse $true
            if ($pong.ok) {
                $pingOk = $true
                Write-Host "[INFO] CET RPC ready (version=$($pong.rpcVersion), scenariosLoaded=$($pong.scenariosLoaded), gameplayReady=$($pong.gameplayReady))."
                break
            }
        } catch {
            if ($_.Exception.Message -match "wall-clock ceiling|hang detected") {
                throw
            }
            Start-Sleep -Milliseconds 500
        }
    }
    if (-not $pingOk) {
        throw "Timed out waiting for CET File-RPC ping response."
    }

    $loadWaitBudget = 45 + 20 + $TimeoutSec + 15
    $loadHangThreshold = [Math]::Max($HangThresholdSec, 60)
    if ($LaunchGame -and $null -ne $stagedJournal) {
        Write-Host "[INFO] Loading staged save '$($stagedJournal.stagedSlotName)'..."
        $loadRes = Invoke-CetRpc -ModDir $cetModDir -CommandObj @{ cmd = "load_save"; saveName = $stagedJournal.stagedSlotName; timeoutSec = $TimeoutSec } -WaitTimeoutSec $loadWaitBudget -AllowLoadingSkipPulse $true -RequireProcessAlive $true -HangThresholdOverrideSec $loadHangThreshold
        if (-not $loadRes.ok) {
            throw "Failed to load staged save $($stagedJournal.stagedSlotName): $($loadRes | ConvertTo-Json -Compress)"
        }
        Write-Host "[PASS] Staged save loaded and passed session-transition + readiness barrier." -ForegroundColor Green
    }

    # Pre-focus Cyberpunk2077 window once right after gameplay-ready so DWM/DX12 swapchain is already warm before first screenshot
    try {
        Ensure-WindowCaptureType
        $focusProc = Get-Process -Name "Cyberpunk2077" -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne [IntPtr]::Zero } | Select-Object -First 1
        if ($null -ne $focusProc) {
            [Cb2076WindowCaptureV2]::FocusGameWindow($focusProc.MainWindowHandle)
            Start-Sleep -Milliseconds 250
        }
    } catch {}

    $ranDestructive = $false
    foreach ($sc in $scenarioList) {
        if ($null -eq (Get-Process -Name "Cyberpunk2077" -ErrorAction SilentlyContinue)) {
            $overallPass = $false
            Write-Host "[FAIL] Cyberpunk2077.exe is no longer running; aborting remaining scenarios." -ForegroundColor Red
            break
        }
        # Isolate destructive scenarios in LaunchGame+SaveFixture mode by reloading the clean fixture save
        if ($LaunchGame -and $null -ne $stagedJournal -and $ranDestructive) {
            Write-Host "[INFO] Reloading clean fixture '$($stagedJournal.stagedSlotName)' for scenario isolation..."
            try {
                $reloadRes = Invoke-CetRpc -ModDir $cetModDir -CommandObj @{ cmd = "load_save"; saveName = $stagedJournal.stagedSlotName; timeoutSec = $TimeoutSec } -WaitTimeoutSec $loadWaitBudget -AllowLoadingSkipPulse $true -RequireProcessAlive $true -HangThresholdOverrideSec $loadHangThreshold
                if (-not $reloadRes.ok) {
                    throw "Fixture reload failed: $($reloadRes | ConvertTo-Json -Compress)"
                }
            } catch {
                $overallPass = $false
                $errReload = $_.Exception.Message
                $scenarioResults.Add([ordered]@{
                    scenario   = $sc
                    ok         = $false
                    duration   = 0
                    checks     = @()
                    metrics    = @{}
                    screenshot = $null
                    error      = "Pre-scenario fixture reload failed: $errReload"
                }) | Out-Null
                Write-Host "[FAIL] $sc (pre-scenario fixture reload failed: $errReload)" -ForegroundColor Red
                if ($null -eq (Get-Process -Name "Cyberpunk2077" -ErrorAction SilentlyContinue)) {
                    break
                }
                try { $null = Invoke-CetRpc -ModDir $cetModDir -CommandObj @{ cmd = "cancel" } -WaitTimeoutSec 5 -RequireProcessAlive $true } catch {}
                continue
            }
            $ranDestructive = $false
        }

        Write-Host "`n--- Running scenario: $sc ---"
        try {
            $reloadsSave = Test-ScenarioReloadsSave -ScenarioName $sc
            $scWaitTimeout = if ($reloadsSave) { [Math]::Max($TimeoutSec, 180) } else { $TimeoutSec }
            $scHangOverride = if ($reloadsSave) { [Math]::Max($HangThresholdSec, 60) } else { 0 }
            $res = Invoke-CetRpc -ModDir $cetModDir -CommandObj @{ cmd = "run_scenario"; scenario = $sc } -WaitTimeoutSec $scWaitTimeout -ScreenshotOutDir $runOutDir -RequireProcessAlive $true -EnableHeartbeatHangCheck $true -AllowLoadingSkipPulse $reloadsSave -HangThresholdOverrideSec $scHangOverride
            $shotPath = $res._preCleanupScreenshot
            if ([string]::IsNullOrWhiteSpace($shotPath)) {
                $fallbackShot = Join-Path $runOutDir ("${sc}_end.png")
                if (Capture-GameScreenshot -OutPngPath $fallbackShot) {
                    $shotPath = $fallbackShot
                }
            }
            $scenarioResults.Add([ordered]@{
                scenario    = $sc
                ok          = [bool]$res.ok
                duration    = $res.durationSec
                checks      = $res.checks
                metrics     = $res.metrics
                screenshot  = $shotPath
                screenshots = if ($null -ne $res.PSObject.Properties["_screenshots"]) { @($res._screenshots) } else { @() }
                error       = if ($null -ne $res.PSObject.Properties["error"]) { $res.error } else { $null }
            }) | Out-Null
            if ($res.ok) {
                Write-Host "[PASS] $sc ($([math]::Round([double]$res.durationSec, 2))s)" -ForegroundColor Green
            } else {
                $overallPass = $false
                Write-Host "[FAIL] $sc" -ForegroundColor Red
            }
        } catch {
            $overallPass = $false
            $errMsg = $_.Exception.Message
            Write-Host "[FAIL] $sc (RPC/runner error: $errMsg)" -ForegroundColor Red
            $scenarioResults.Add([ordered]@{
                scenario   = $sc
                ok         = $false
                duration   = 0
                checks     = @()
                metrics    = @{}
                screenshot = $null
                error      = $errMsg
            }) | Out-Null
            if ($null -eq (Get-Process -Name "Cyberpunk2077" -ErrorAction SilentlyContinue)) {
                break
            }
            try { $null = Invoke-CetRpc -ModDir $cetModDir -CommandObj @{ cmd = "cancel" } -WaitTimeoutSec 5 -RequireProcessAlive $true } catch {}
        }

        if (Test-ScenarioIsDestructive -ScenarioName $sc) {
            $ranDestructive = $true
        }
    }

    if ($ExitAfterRun) {
        try {
            $null = Invoke-CetRpc -ModDir $cetModDir -CommandObj @{ cmd = "exit_game" } -WaitTimeoutSec 10
        } catch {
            # Game may exit before writing response
        }
        $cpProc = @(Get-Process -Name "Cyberpunk2077" -ErrorAction SilentlyContinue)
        if ($cpProc.Count -gt 0) {
            try { Wait-Process -Name "Cyberpunk2077" -Timeout 20 -ErrorAction SilentlyContinue } catch {}
        }
        # If a fixture was staged and graceful ExitGame() did not close the process, terminate ONLY managed process so save recovery can complete
        $cpStill = @(Get-Process -Name "Cyberpunk2077" -ErrorAction SilentlyContinue)
        if ($cpStill.Count -gt 0 -and $null -ne $stagedJournal) {
            Write-Host "[WARN] Cyberpunk2077.exe still alive after 20s ExitGame wait; terminating managed fixture session so save recovery completes cleanly..." -ForegroundColor Yellow
            if ($null -ne $managedProc) {
                Stop-ManagedCyberpunkProcess -ExpectedPid $managedProc.Id -ExpectedFileTimeTicks $managedStartTicks -RecordPath $ManagedGamePath -Reason "ExitAfterRun fallback"
                $managedRecordWritten = $false
            } else {
                Stop-CyberpunkProcessForced -Reason "ExitAfterRun fallback (managed_game.json verified)"
            }
        }
    }
} catch {
    $overallPass = $false
    Write-Host "[ERROR] Runner aborted: $($_.Exception.Message)" -ForegroundColor Red
} finally {
    if ($launchedByRunner -or $ExitAfterRun) {
        if ($null -ne $managedProc) {
            try {
                Stop-ManagedCyberpunkProcess -ExpectedPid $managedProc.Id -ExpectedFileTimeTicks $managedStartTicks -RecordPath $ManagedGamePath -Reason "finally safety net"
            } catch {
                Write-Warning $_.Exception.Message
            }
            $managedRecordWritten = $false
        } else {
            $cpLeftover = @(Get-Process -Name "Cyberpunk2077" -ErrorAction SilentlyContinue)
            if ($cpLeftover.Count -gt 0) {
                Stop-CyberpunkProcessForced -Reason "finally overnight-freeze safety net"
            }
        }
    }
    if ($managedRecordWritten) {
        Remove-ManagedGameRecord -RecordPath $ManagedGamePath
    }
    if ($launchedByRunner -and $null -ne $managedProc) {
        $nowExitTicks = [int64][DateTime]::UtcNow.Ticks
        try {
            Write-LastManagedExitRecord -RecordPath $LastManagedExitPath -GamePid $managedProc.Id -StartFileTimeTicks $managedStartTicks -CurrentRunId $runId -ExitUtcTicks $nowExitTicks -SavesSettledUtcTicks $nowExitTicks
        } catch {}
    }
    if (Test-Path -LiteralPath $ActiveJournalPath) {
        $stillRunning = ($null -ne (Get-Process -Name "Cyberpunk2077" -ErrorAction SilentlyContinue))
        $null = Invoke-SaveJournalRecovery -JournalPath $ActiveJournalPath -GameIsRunning $stillRunning -ExpectedSavedGamesDir $SavedGamesDir -WitnessedManagedCleanup ($null -ne $stagedJournal)
    }
    if (-not (Test-Path -LiteralPath $ActiveJournalPath)) {
        $protect = if (-not [string]::IsNullOrWhiteSpace($zipBackupPath)) { @($zipBackupPath) } else { @() }
        $pruned = Prune-SaveBackupZips -BackupsDir $SaveBackupsRoot -JournalPath $ActiveJournalPath -KeepLatest 8 -ProtectPaths $protect
        if ($pruned -gt 0) {
            Write-Host "[INFO] Pruned $pruned old save backup zip(s) from '$SaveBackupsRoot' (kept latest 8)."
        }
    }
}

$diff = Get-LogAndCrashDiff -Baseline $baseline -TargetGameDir $GameDir -TargetModName $cetModNameResolved -TargetReportQueueDir $ReportQueueDir
if ($diff.LogErrors.Count -gt 0 -or $diff.NewCrashes.Count -gt 0) {
    $overallPass = $false
}

$report = [ordered]@{
    runId      = $runId
    ok         = $overallPass
    mode       = if ($LaunchGame) { "LaunchGame" } else { "Attach" }
    cetModName = $cetModNameResolved
    scenarios  = @($scenarioResults.ToArray())
    logErrors  = $diff.LogErrors
    newCrashes = $diff.NewCrashes
}
$reportPath = Join-Path $runOutDir "report.json"
[System.IO.File]::WriteAllText($reportPath, ($report | ConvertTo-Json -Depth 20), (New-Object System.Text.UTF8Encoding($false)))

Write-Host "`n=== GITL Live Test Summary ==="
foreach ($sr in $scenarioResults) {
    $tag = if ($sr.ok) { "PASS" } else { "FAIL" }
    $color = if ($sr.ok) { "Green" } else { "Red" }
    Write-Host ("  [{0}] {1}" -f $tag, $sr.scenario) -ForegroundColor $color
}
Write-Host "  New Log Errors : $($diff.LogErrors.Count)"
Write-Host "  New Crash Dumps: $($diff.NewCrashes.Count)"
Write-Host "  Report         : $reportPath"

if (-not $overallPass) {
    exit 1
}
exit 0
