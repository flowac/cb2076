param(
    [switch]$Attach,
    [switch]$LaunchGame,
    [switch]$WarmServe,
    [switch]$WarmSend,
    [switch]$ReloadSave,
    [switch]$WarmStatus,
    [switch]$StopWarm,
    [int]$IdleTimeoutSec = 600,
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
$CpGitlCommonModule = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot "..\..\cp-devkit\tools\CpGitlCommon.psm1"))
if (-not [System.IO.File]::Exists($CpGitlCommonModule)) {
    throw "Missing shared CpGitlCommon module: '$CpGitlCommonModule'."
}
Import-Module $CpGitlCommonModule -DisableNameChecking -ErrorAction Stop
$BrokerPaths = Resolve-CpBrokerPaths
$ResultsRoot = Join-Path $RepoRoot "tools\test_results"
$BrokerRoot = $BrokerPaths.BrokerRoot
$BrokerSavesRoot = $BrokerPaths.SavesDir
$SaveBackupsRoot = $BrokerPaths.BackupsDir
$ActiveJournalPath = $BrokerPaths.ActiveJournalPath
$script:ManagedGamePath = $BrokerPaths.ManagedGamePath
$ManagedGamePath = $script:ManagedGamePath
$HumanActivityPath = $BrokerPaths.HumanActivityPath
$LastManagedExitPath = $BrokerPaths.LastManagedExitPath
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
    Write-CpLastManagedExit -RecordPath $RecordPath -GamePid $GamePid -StartFileTimeTicks $StartFileTimeTicks -RunId $CurrentRunId -ExitUtcTicks $ExitUtcTicks -SavesSettledUtcTicks $SavesSettledUtcTicks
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
    if ($GameIsRunning -and (Test-Path -LiteralPath $JournalPath)) {
        Write-Host "[WARN] Cyberpunk2077.exe is still running in the staged fixture session; preserving '$JournalPath' so save recovery runs automatically on the next invocation after the game exits." -ForegroundColor Yellow
        return $false
    }
    $res = Invoke-CpSaveJournalRecovery `
        -JournalPath $JournalPath `
        -ExpectedSavedGamesDir $ExpectedSavedGamesDir `
        -BrokerStateDir $BrokerStateDir `
        -GameIsRunning $GameIsRunning `
        -WitnessedManagedCleanup $WitnessedManagedCleanup `
        -OnlyRestoreModifiedPreExisting
    return [bool]$res.Recovered
}

function Get-ProcessFileTimeTicks {
    param([System.Diagnostics.Process]$Process)
    if ($null -eq $Process) { return [int64]0 }
    $nativeTicks = Get-CpProcessCreationTicks -TargetPid $Process.Id
    if ($nativeTicks -gt 0) { return $nativeTicks }
    return [int64]$Process.StartTime.ToUniversalTime().ToFileTimeUtc()
}

$script:ManagedHeartbeatPid = 0
$script:ManagedHeartbeatTicks = [int64]0
$script:ManagedHeartbeatExe = ""
$script:ManagedHeartbeatRunId = ""
$script:LastManagedHeartbeatUtc = [datetime]::MinValue

function Invoke-MaybeManagedGameHeartbeat {
    if ($script:ManagedHeartbeatPid -le 0 -or $script:ManagedHeartbeatTicks -le 0) { return }
    $now = [DateTime]::UtcNow
    if (($now - $script:LastManagedHeartbeatUtc).TotalSeconds -lt 5.0) { return }
    $script:LastManagedHeartbeatUtc = $now
    try {
        Update-CpManagedGameHeartbeat -RecordPath $script:ManagedGamePath -GamePid $script:ManagedHeartbeatPid -StartFileTimeTicks $script:ManagedHeartbeatTicks -ExePath $script:ManagedHeartbeatExe -RunId $script:ManagedHeartbeatRunId
    } catch {}
}

function Write-ManagedGameRecord {
    param(
        [string]$RecordPath,
        [int]$GamePid,
        [int64]$StartFileTimeTicks,
        [string]$ExePath,
        [string]$CurrentRunId
    )
    Write-CpManagedGameRecord -RecordPath $RecordPath -GamePid $GamePid -StartFileTimeTicks $StartFileTimeTicks -ExePath $ExePath -RunId $CurrentRunId
}

function Remove-ManagedGameRecord {
    param([string]$RecordPath)
    Remove-CpManagedGameRecord -RecordPath $RecordPath
}

function Stop-ManagedCyberpunkProcess {
    param(
        [int]$ExpectedPid,
        [int64]$ExpectedFileTimeTicks,
        [string]$RecordPath,
        [string]$Reason = "managed cleanup"
    )
    Stop-CpManagedCyberpunkProcess -ExpectedPid $ExpectedPid -ExpectedFileTimeTicks $ExpectedFileTimeTicks -RecordPath $RecordPath -Reason $Reason
}

function Prune-SaveBackupZips {
    param(
        [string]$BackupsDir,
        [string]$JournalPath = "",
        [int]$KeepLatest = 8,
        [string[]]$ProtectPaths = @()
    )
    return (Invoke-CpPruneSaveBackups -BackupsDir $BackupsDir -JournalPath $JournalPath -KeepLatest $KeepLatest -ProtectPaths $ProtectPaths)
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
    # Native Win32 helper CpGitlNativeV1 is compiled once on CpGitlCommon.psm1 import
}

function Capture-GameScreenshot {
    param([string]$OutPngPath)
    $proc = Get-Process -Name "Cyberpunk2077" -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne [IntPtr]::Zero } | Select-Object -First 1
    if ($null -eq $proc) { return $false }
    try {
        $ok = Capture-CpGameWindowPng -Hwnd $proc.MainWindowHandle -OutPath $OutPngPath -MaxAttempts 6 -SleepMs 250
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
        $sent = Send-CpSpacePulse -Hwnd $proc.MainWindowHandle -TryActivate $true
        if (-not $sent -and ($nowUtc - $script:LastSpaceWarnUtc).TotalSeconds -ge 10.0) {
            $script:LastSpaceWarnUtc = $nowUtc
            Write-Host "[WARN] SendSpacePulse could not focus Cyberpunk2077.exe window (PID=$($proc.Id)); loading screen skip pulse was not sent." -ForegroundColor Yellow
        }
    }
}

function Remove-FileWithRetry {
    param([string]$Path)
    Remove-CpFileWithRetry -Path $Path
}

function Write-JsonAtomicHost {
    param(
        [string]$Path,
        [hashtable]$Obj
    )
    Write-CpJsonAtomic -Path $Path -Object $Obj -Depth 15 -Compress
}

function Test-ProcessHangState {
    param(
        [bool]$IsResponding,
        [double]$UnresponsiveSec,
        [bool]$CheckHeartbeat,
        [double]$HeartbeatAgeSec,
        [int]$ThresholdSec = 25
    )
    return (Test-CpProcessHangState -IsResponding $IsResponding -UnresponsiveSec $UnresponsiveSec -CheckHeartbeat $CheckHeartbeat -HeartbeatAgeSec $HeartbeatAgeSec -ThresholdSec $ThresholdSec)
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
    $nowExitTicks = [int64][DateTime]::UtcNow.Ticks
    try {
        $lmePath = Join-Path (Split-Path -Path $RecordPath -Parent) "last_managed_exit.json"
        Write-CpLastManagedExit -RecordPath $lmePath -GamePid $recPid -StartFileTimeTicks $recTicks -ExitUtcTicks $nowExitTicks -SavesSettledUtcTicks $nowExitTicks
    } catch {}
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
        [int]$HangThresholdOverrideSec = 0,
        [bool]$CheckHumanPause = $false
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
        Invoke-MaybeManagedGameHeartbeat
        if ($CheckHumanPause -and [System.IO.File]::Exists($BrokerPaths.HumanPausePath)) {
            throw "HUMAN_PAUSE_TRIGGERED"
        }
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

        if (-not [CpGitlNativeV1]::IsPngFileNearBlack($blackPng)) { throw "SelfTest(5a): black frame not detected." }
        if ([CpGitlNativeV1]::IsPngFileNearBlack($colorPng)) { throw "SelfTest(5b): non-black frame falsely flagged as black." }
        if ([CpGitlNativeV1]::ForceForegroundWindow([IntPtr]::Zero)) { throw "SelfTest(5c): ForceForegroundWindow(IntPtr.Zero) should return false." }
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

        # 10b. Initial default deploy -> DEPLOY_OK and leaves ZERO Edgerunners2076Dev dir
        $dstCetDir10 = Join-Path $fakeDst "bin\x64\plugins\cyber_engine_tweaks\mods\Edgerunners2076Dev"
        $out1 = (& $deployScript -SourceDir $fakeSrc -GameDir $fakeDst -GameProcessName "NoSuchProc_Cb2076" | Out-String).Trim()
        if ($LASTEXITCODE -ne 0 -or $out1 -notmatch '^DEPLOY_OK ') {
            throw "SelfTest(10b): expected DEPLOY_OK, got exit=$LASTEXITCODE out='$out1'."
        }
        if (Test-Path -LiteralPath $dstCetDir10) {
            throw "SelfTest(10b): default deploy must leave zero Edgerunners2076Dev dir."
        }

        # 10b2. Opt-in -IncludeCetDevHarness stages Edgerunners2076Dev; default deploy removes it again
        $outInc = (& $deployScript -SourceDir $fakeSrc -GameDir $fakeDst -GameProcessName "NoSuchProc_Cb2076" -IncludeCetDevHarness | Out-String).Trim()
        if ($LASTEXITCODE -ne 0 -or $outInc -notmatch '^DEPLOY_OK ' -or -not (Test-Path -LiteralPath (Join-Path $dstCetDir10 "init.lua"))) {
            throw "SelfTest(10b2): -IncludeCetDevHarness did not stage Edgerunners2076Dev/init.lua (out='$outInc')."
        }
        $outOff = (& $deployScript -SourceDir $fakeSrc -GameDir $fakeDst -GameProcessName "NoSuchProc_Cb2076" | Out-String).Trim()
        if ($LASTEXITCODE -ne 0 -or $outOff -notmatch '^DEPLOY_OK ' -or (Test-Path -LiteralPath $dstCetDir10)) {
            throw "SelfTest(10b2): toggling off -IncludeCetDevHarness did not remove Edgerunners2076Dev (out='$outOff')."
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

        # 12. Lua loadfile hot-reload contract + Exclusive *Dev lifecycle + Invoke-CpPruneTestResults
        $initLuaText = Get-Content -LiteralPath $HarnessSourceLua -Raw -Encoding UTF8
        if ($initLuaText -notmatch 'loadfile\("scenarios\.lua"\)') {
            throw "SelfTest(12a): init.lua must use loadfile(`"scenarios.lua`") for live hot-reload."
        }
        if ($initLuaText -match 'require\s*\(\s*"scenarios"\s*\)' -or $initLuaText -match 'package\.loaded') {
            throw "SelfTest(12a): init.lua must not use require(`"scenarios`") or package.loaded."
        }
        $t12Game = Join-Path $tmp "t12_game"
        $t12Sib = Join-Path $t12Game "bin\x64\plugins\cyber_engine_tweaks\mods\Edgerunners2078Dev"
        $t12Arch = Join-Path $tmp "t12_arch"
        New-Item -ItemType Directory -Path $t12Sib -Force | Out-Null
        [System.IO.File]::WriteAllText((Join-Path $t12Sib "init.lua"), "-- sibling", (New-Object System.Text.UTF8Encoding($false)))
        $staged12 = Sync-CpExclusiveCetHarness -GameDir $t12Game -SourceHarnessDir (Join-Path $RepoRoot "tools\cet_dev_harness") -ActiveCetModName "Edgerunners2076Dev"
        if (-not (Test-Path -LiteralPath (Join-Path $staged12 "init.lua")) -or (Test-Path -LiteralPath $t12Sib)) {
            throw "SelfTest(12b): Sync-CpExclusiveCetHarness did not exclusively stage Edgerunners2076Dev."
        }
        [System.IO.File]::WriteAllText((Join-Path $staged12 "Edgerunners2076Dev.log"), "log12", (New-Object System.Text.UTF8Encoding($false)))
        $purge12 = Remove-CpAllDevCetHarnesses -GameDir $t12Game -ArchiveLogsToDir $t12Arch -BrokerRoot (Join-Path $tmp "t12_broker") -GameProcessName "NoSuchProc_Cb2076"
        if ((Test-Path -LiteralPath $staged12) -or -not (Test-Path -LiteralPath (Join-Path $t12Arch "Edgerunners2076Dev.log"))) {
            throw "SelfTest(12c): Remove-CpAllDevCetHarnesses did not archive logs & purge Edgerunners2076Dev."
        }
        $t12Res = Join-Path $tmp "t12_results"
        New-Item -ItemType Directory -Path $t12Res -Force | Out-Null
        $t12Base = [DateTime]::UtcNow.AddHours(-5)
        for ($ri = 1; $ri -le 12; $ri++) {
            $rd = Join-Path $t12Res ("20260417_12{0:D2}00" -f $ri)
            New-Item -ItemType Directory -Path $rd -Force | Out-Null
            [System.IO.Directory]::SetCreationTimeUtc($rd, $t12Base.AddMinutes($ri))
        }
        $pr12 = Invoke-CpPruneTestResults -ResultsRoot $t12Res -KeepLatestRuns 10
        if (@($pr12.Deleted).Count -ne 2) {
            throw "SelfTest(12d): Invoke-CpPruneTestResults expected 2 deleted, got $(@($pr12.Deleted).Count)."
        }
        $wsOut12 = (& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $PSCommandPath -WarmStatus | Out-String).Trim()
        if ($LASTEXITCODE -ne 0 -or -not $wsOut12.StartsWith("{")) {
            throw "SelfTest(12e): -WarmStatus must emit pure JSON starting with '{' (got: '$wsOut12')."
        }
        $wsObj12 = $wsOut12 | ConvertFrom-Json
        if ($null -eq $wsObj12 -or $null -eq $wsObj12.PSObject.Properties["isLive"]) {
            throw "SelfTest(12e): -WarmStatus JSON missing isLive property."
        }
        Write-Host "[PASS] Lua loadfile hot-reload, exclusive *Dev staging/purge, test_results pruning & pure-JSON -WarmStatus (SelfTest 12) verified." -ForegroundColor Green

        Write-Host "ALL GITL RUNNER SELF-TESTS PASSED." -ForegroundColor Green
        exit 0
    } finally {
        if (Test-Path -LiteralPath $tmp) {
            Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
}

# -----------------------------------------------------------------------------
# Warm Client Modes (-WarmStatus / -StopWarm / -WarmSend) - Zero <GameDir>/<SavedGames> I/O
# -----------------------------------------------------------------------------
if ($WarmStatus) {
    $ws = Get-CpWarmSessionStatus -BrokerRoot $BrokerRoot -RepoName "cb2076"
    Write-Output ($ws | ConvertTo-Json -Depth 8)
    exit 0
}

if ($StopWarm) {
    $stopRes = Send-CpWarmRequest -BrokerRoot $BrokerRoot -RepoName "cb2076" -Action "stop" -WaitTimeoutSec 120
    if ($stopRes.ExitCode -eq 0) {
        Write-Host "[PASS] Warm GITL session stopped cleanly." -ForegroundColor Green
    } else {
        Write-Host "[FAIL] -StopWarm failed (exit=$($stopRes.ExitCode)): $($stopRes.Error)" -ForegroundColor Red
    }
    exit $stopRes.ExitCode
}

if ($WarmSend) {
    $sendList = @(if (@($Scenarios).Count -gt 0) { $Scenarios } else { Get-SuiteScenarios -SuiteName $Suite })
    $waitSec = [Math]::Max(300, (@($sendList).Count * ($TimeoutSec + 30)) + 120)
    $sendPayload = @{
        scenarios        = @($sendList)
        saveFixture      = $SaveFixture
        reloadSave       = [bool]$ReloadSave
        allowDestructive = [bool]$AllowDestructive
        timeoutSec       = $TimeoutSec
    }
    $sendRes = Send-CpWarmRequest -BrokerRoot $BrokerRoot -RepoName "cb2076" -Action "run" -Payload $sendPayload -WaitTimeoutSec $waitSec
    if ($null -ne $sendRes.Response) {
        $resp = $sendRes.Response
        if ($null -ne $resp.PSObject.Properties["staleBinaryWarning"] -and -not [string]::IsNullOrWhiteSpace([string]$resp.staleBinaryWarning)) {
            Write-Host "[WARN] $($resp.staleBinaryWarning)" -ForegroundColor Yellow
        }
        if ($null -ne $resp.PSObject.Properties["reportPath"] -and -not [string]::IsNullOrWhiteSpace([string]$resp.reportPath)) {
            Write-Host "  Warm Report: $($resp.reportPath)"
        }
    }
    if ($sendRes.ExitCode -eq 0) {
        Write-Host "[PASS] Warm batch completed (mode=warm)." -ForegroundColor Green
    } else {
        Write-Host "[FAIL] Warm batch failed (exit=$($sendRes.ExitCode)): $($sendRes.Error)" -ForegroundColor Red
    }
    exit $sendRes.ExitCode
}

# -----------------------------------------------------------------------------
# Live Execution Mode (-Attach, -LaunchGame, or -WarmServe)
# -----------------------------------------------------------------------------
if (-not $Attach -and -not $LaunchGame -and -not $WarmServe) {
    Write-Host "Usage: .\tools\run_live_tests.ps1 -Attach [-Suite readonly|smoke|all|...] [-Scenarios ...] [-AllowDestructive]"
    Write-Host "   or: .\tools\run_live_tests.ps1 -LaunchGame -SaveFixture <name> [-Suite act1] [-ExitAfterRun]"
    Write-Host "   or: .\tools\run_live_tests.ps1 -WarmServe [-SaveFixture <name>] [-IdleTimeoutSec 600]"
    Write-Host "   or: .\tools\run_live_tests.ps1 -WarmSend [-ReloadSave] [-SaveFixture <name>] [-Scenarios ...]"
    Write-Host "   or: .\tools\run_live_tests.ps1 -WarmStatus | -StopWarm | -SelfTest"
    exit 1
}

if ($WarmServe) {
    $null = Test-CpWarmLeaseHeld
    $LaunchGame = $true
    $ExitAfterRun = $true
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
if (-not $WarmServe) {
    $isUnfixtured = (-not [bool]$LaunchGame) -or [string]::IsNullOrWhiteSpace($SaveFixture)
    Assert-DestructiveGate -ScenarioList $scenarioList -IsUnfixtured $isUnfixtured -AllowDestructiveFlag ([bool]$AllowDestructive)
}

$targetCetModName = if (-not [string]::IsNullOrWhiteSpace($CetModName)) { $CetModName } else { "Edgerunners2076Dev" }
if ($LaunchGame -or $WarmServe) {
    $stagedCetDir = Sync-CpExclusiveCetHarness -GameDir $GameDir -SourceHarnessDir (Join-Path $PSScriptRoot "cet_dev_harness") -ActiveCetModName $targetCetModName
    Write-Host "[INFO] Exclusively staged CET dev harness -> $stagedCetDir"
}

$cetInfo = Resolve-CetHarnessModDir -TargetGameDir $GameDir -ExplicitModName $targetCetModName
$cetModDir = $cetInfo.ModDir
$cetModNameResolved = $cetInfo.ModName

if ($Attach -and -not $LaunchGame) {
    if (-not (Test-Path -LiteralPath (Join-Path $cetModDir "init.lua"))) {
        throw ("-Attach failed: staged CET harness not found at '{0}\init.lua'. Start a warm session with -WarmServe or deploy with -IncludeCetDevHarness before using -Attach." -f $cetModDir)
    }
    if ($SyncHarness) {
        Copy-Item -LiteralPath $HarnessSourceLua -Destination (Join-Path $cetModDir "init.lua") -Force
        Copy-Item -LiteralPath $ScenariosSourceLua -Destination (Join-Path $cetModDir "scenarios.lua") -Force
        Write-Host "[INFO] Synced init.lua + scenarios.lua -> $cetModDir"
    }
}

$runId = (Get-Date).ToString("yyyyMMdd_HHmmss")
$runOutDir = Join-Path $ResultsRoot $runId
New-Item -ItemType Directory -Path $runOutDir -Force | Out-Null
$sessionOutDirs = New-Object System.Collections.Generic.List[string]
$sessionOutDirs.Add($runOutDir) | Out-Null

$baseline = Get-LogBaselineSnapshot -TargetGameDir $GameDir -TargetModName $cetModNameResolved -TargetReportQueueDir $ReportQueueDir
$stagedJournal = $null
$currentFixtureName = $SaveFixture
$currentStagedSlotName = ""
$launchedByRunner = $false
$managedProc = $null
$managedStartTicks = [int64]0
$managedRecordWritten = $false
$zipBackupPath = ""
$scenarioResults = New-Object System.Collections.Generic.List[object]
$overallPass = $true
$exitCodeOverride = -1
$diff = $null

$effLeaseSec = 900
$envLeaseVal = 0
if (-not [string]::IsNullOrWhiteSpace($env:CP_LOCK_MAX_RUN_SECONDS) -and [int]::TryParse($env:CP_LOCK_MAX_RUN_SECONDS, [ref]$envLeaseVal) -and $envLeaseVal -gt 0) {
    $effLeaseSec = $envLeaseVal
}
if ($WarmServe) {
    $MaxRunSeconds = [Math]::Max(120, $effLeaseSec - 75)
} elseif ($MaxRunSeconds -le 0) {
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
            $currentStagedSlotName = [string]$stagedJournal.stagedSlotName
            Write-Host "[INFO] Staged save fixture '$SaveFixture' -> $currentStagedSlotName (autosave backup: $zipBackupPath)"
            $prestagedFixtures = [ordered]@{ $SaveFixture = $currentStagedSlotName }
            if ($WarmServe) {
                $prestagedFixtures = Add-CpWarmPrestagedFixtures -JournalPath $ActiveJournalPath -SavedGamesDir $SavedGamesDir -FixturesRoot $SavesFixtureRoot -PrimaryFixtureName $SaveFixture -PrimarySlotName $currentStagedSlotName -MinSlotNum 900 -MaxSlotNum 999
                Write-Host ("[INFO] Pre-staged {0} warm fixture slot(s) before boot: {1}" -f $prestagedFixtures.Count, (($prestagedFixtures.Keys | ForEach-Object { "$_=$($prestagedFixtures[$_])" }) -join ', '))
            }
        } else {
            $prestagedFixtures = [ordered]@{}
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
            $script:ManagedHeartbeatPid = $managedProc.Id
            $script:ManagedHeartbeatTicks = $managedStartTicks
            $script:ManagedHeartbeatExe = $exePath
            $script:ManagedHeartbeatRunId = $runId
            $script:LastManagedHeartbeatUtc = [DateTime]::UtcNow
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
        Invoke-MaybeManagedGameHeartbeat
        if ($WarmServe -and [System.IO.File]::Exists($BrokerPaths.HumanPausePath)) {
            $exitCodeOverride = 20
            throw "HUMAN_PAUSE_TRIGGERED"
        }
        Invoke-AutoSkipSpaceIfNeeded -ModDir $cetModDir -AllowLoadingSkipPulse $true -BootStartUtc $bootStartUtc
        try {
            $pong = Invoke-CetRpc -ModDir $cetModDir -CommandObj @{ cmd = "ping" } -WaitTimeoutSec 5 -AllowLoadingSkipPulse $true -CheckHumanPause ([bool]$WarmServe)
            if ($pong.ok) {
                $pingOk = $true
                Write-Host "[INFO] CET RPC ready (version=$($pong.rpcVersion), scenariosLoaded=$($pong.scenariosLoaded), gameplayReady=$($pong.gameplayReady))."
                break
            }
        } catch {
            if ($_.Exception.Message -match "wall-clock ceiling|hang detected|HUMAN_PAUSE_TRIGGERED") {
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
    if ($LaunchGame -and -not [string]::IsNullOrWhiteSpace($currentStagedSlotName)) {
        Write-Host "[INFO] Loading staged save '$currentStagedSlotName'..."
        $loadRes = Invoke-CetRpc -ModDir $cetModDir -CommandObj @{ cmd = "load_save"; saveName = $currentStagedSlotName; timeoutSec = $TimeoutSec } -WaitTimeoutSec $loadWaitBudget -AllowLoadingSkipPulse $true -RequireProcessAlive $true -HangThresholdOverrideSec $loadHangThreshold -CheckHumanPause ([bool]$WarmServe)
        if (-not $loadRes.ok) {
            throw "Failed to load staged save ${currentStagedSlotName}: $($loadRes | ConvertTo-Json -Compress)"
        }
        Write-Host "[PASS] Staged save loaded and passed session-transition + readiness barrier." -ForegroundColor Green
    }

    # Pre-focus Cyberpunk2077 window once right after gameplay-ready so DWM/DX12 swapchain is already warm before first screenshot
    try {
        Ensure-WindowCaptureType
        $focusProc = Get-Process -Name "Cyberpunk2077" -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne [IntPtr]::Zero } | Select-Object -First 1
        if ($null -ne $focusProc) {
            $null = Invoke-CpForceForegroundWindow -Hwnd $focusProc.MainWindowHandle
            Start-Sleep -Milliseconds 250
        }
    } catch {}

    if ($WarmServe) {
        Clear-CpWarmIpcDir -BrokerRoot $BrokerRoot
        $bootModStat = Get-CpWorktreeModStat -WorktreeRoot $RepoRoot -ModFolderName "Edgerunners2076" -ArchivePrefix "Edgerunners2076"
        $warmDeadlineUtc = $script:RunnerStartUtc.AddSeconds($MaxRunSeconds)
        $myStartTicks = Get-CpProcessCreationTicks -TargetPid $PID
        $warmSessionData = @{
            sessionId             = $runId
            repoName              = "cb2076"
            cetModName            = $cetModNameResolved
            worktree              = $RepoRoot
            gameDir               = $GameDir
            savedGamesDir         = $SavedGamesDir
            serverPid             = $PID
            serverStartUtcTicks   = $myStartTicks
            gamePid               = if ($null -ne $managedProc) { $managedProc.Id } else { 0 }
            gameStartUtcTicks     = $managedStartTicks
            currentFixture        = $currentFixtureName
            currentStagedSlot     = $currentStagedSlotName
            prestagedFixtures     = $prestagedFixtures
            leaseDeadlineUtcTicks = $warmDeadlineUtc.Ticks
            idleTimeoutSec        = $IdleTimeoutSec
            bootModStat           = $bootModStat
        }
        Write-CpWarmSessionRecord -BrokerRoot $BrokerRoot -SessionData $warmSessionData
        Write-Host "[WARM-SERVE] Ready (session=$runId, fixture='$currentFixtureName', slot='$currentStagedSlotName', idleTTL=${IdleTimeoutSec}s, deadline=$($warmDeadlineUtc.ToString('HH:mm:ss'))Z)" -ForegroundColor Cyan

        $lastActivityUtc = [DateTime]::UtcNow
        $batchNum = 0
        while ($true) {
            Invoke-MaybeManagedGameHeartbeat
            if ([System.IO.File]::Exists($BrokerPaths.HumanPausePath)) {
                Write-Host "[WARM-SERVE] HUMAN_PAUSE detected; tearing down cleanly (exit 20)." -ForegroundColor Yellow
                $exitCodeOverride = 20
                break
            }
            if ($null -ne $managedProc -and $managedProc.HasExited) {
                Write-Host "[WARM-SERVE] Cyberpunk2077.exe exited unexpectedly; stopping warm server." -ForegroundColor Red
                $overallPass = $false
                break
            }
            $nowUtc = [DateTime]::UtcNow
            if ($nowUtc -ge $warmDeadlineUtc) {
                Write-Host "[WARM-SERVE] Graceful teardown margin reached (75s before lease expiry); shutting down cleanly." -ForegroundColor Yellow
                break
            }
            if ($IdleTimeoutSec -gt 0 -and ($nowUtc - $lastActivityUtc).TotalSeconds -ge $IdleTimeoutSec) {
                Write-Host "[WARM-SERVE] Idle timeout (${IdleTimeoutSec}s) reached; shutting down cleanly." -ForegroundColor Yellow
                break
            }

            $req = Read-CpNextWarmRequest -BrokerRoot $BrokerRoot
            if ($null -eq $req) {
                Start-Sleep -Milliseconds 200
                continue
            }
            $lastActivityUtc = [DateTime]::UtcNow
            $reqId = [string]$req.reqId
            $reqAction = [string]$req.action

            if ($reqAction -eq "stop") {
                Write-Host "[WARM-SERVE] Received -StopWarm request ($reqId); shutting down." -ForegroundColor Cyan
                Write-CpWarmResponse -BrokerRoot $BrokerRoot -RequestId $reqId -ResponseObj @{ ok = $true; exitCode = 0; stopped = $true }
                break
            }

            if ($reqAction -eq "run") {
                $batchNum++
                $batchId = "{0}_warm_{1:D3}" -f (Get-Date).ToString("yyyyMMdd_HHmmss"), $batchNum
                $batchOutDir = Join-Path $ResultsRoot $batchId
                New-Item -ItemType Directory -Path $batchOutDir -Force | Out-Null
                $sessionOutDirs.Add($batchOutDir) | Out-Null

                $batchResults = New-Object System.Collections.Generic.List[object]
                $batchPass = $true
                $batchErr = ""
                $staleWarning = ""
                $batchExitCode = 0

                try {
                    # Sync latest worktree scenarios.lua into staged CET dir before live loadfile() reload
                    if ([System.IO.File]::Exists($ScenariosSourceLua)) {
                        $dstScen = Join-Path $cetModDir "scenarios.lua"
                        $tmpScen = "{0}.tmp.{1}.{2}" -f $dstScen, $PID, ([Guid]::NewGuid().ToString("N").Substring(0, 8))
                        [System.IO.File]::Copy($ScenariosSourceLua, $tmpScen, $true)
                        if ([System.IO.File]::Exists($dstScen)) {
                            [System.IO.File]::Replace($tmpScen, $dstScen, [NullString]::Value)
                        } else {
                            [System.IO.File]::Move($tmpScen, $dstScen)
                        }
                    }

                    $curModStat = Get-CpWorktreeModStat -WorktreeRoot $RepoRoot -ModFolderName "Edgerunners2076" -ArchivePrefix "Edgerunners2076"
                    if (Test-CpWorktreeModStatChanged -BootStat $bootModStat -CurrentStat $curModStat) {
                        $staleWarning = "Worktree .reds/.yaml/.archive files changed since warm boot; run -StopWarm, deploy_to_gamedir.ps1, then start a fresh -WarmServe or cold run."
                        Write-Host "[WARN] $staleWarning" -ForegroundColor Yellow
                    }

                    $pl = $req.payload
                    $reqScenarios = [string[]]@(if ($null -ne $pl -and $null -ne $pl.PSObject.Properties["scenarios"]) { @($pl.scenarios) } else { @() })
                    $reqFixture = if ($null -ne $pl -and $null -ne $pl.PSObject.Properties["saveFixture"]) { [string]$pl.saveFixture } else { "" }
                    $reqReload = if ($null -ne $pl -and $null -ne $pl.PSObject.Properties["reloadSave"]) { [bool]$pl.reloadSave } else { $false }
                    $reqAllowDest = if ($null -ne $pl -and $null -ne $pl.PSObject.Properties["allowDestructive"]) { [bool]$pl.allowDestructive } else { $false }
                    $reqTimeout = if ($null -ne $pl -and $null -ne $pl.PSObject.Properties["timeoutSec"] -and [int]$pl.timeoutSec -gt 0) { [int]$pl.timeoutSec } else { $TimeoutSec }

                    $batchUnfixtured = [string]::IsNullOrWhiteSpace($currentStagedSlotName) -and [string]::IsNullOrWhiteSpace($reqFixture)
                    Assert-DestructiveGate -ScenarioList $reqScenarios -IsUnfixtured $batchUnfixtured -AllowDestructiveFlag $reqAllowDest

                    # Handle fixture switch via boot-indexed pre-staged ManualSave-9yy slot or zero-I/O -ReloadSave
                    if (-not [string]::IsNullOrWhiteSpace($reqFixture) -and (-not $reqFixture.Equals($currentFixtureName, [StringComparison]::OrdinalIgnoreCase))) {
                        $matchedSlot = ""
                        foreach ($pk in $prestagedFixtures.Keys) {
                            if ($pk.Equals($reqFixture, [StringComparison]::OrdinalIgnoreCase)) {
                                $matchedSlot = [string]$prestagedFixtures[$pk]
                                break
                            }
                        }
                        if ([string]::IsNullOrWhiteSpace($matchedSlot)) {
                            throw ("Fixture '$reqFixture' was not pre-staged at -WarmServe boot (REDengine 2.51 caches save dirs at boot). Available pre-staged fixtures: {0}. Restart -WarmServe -SaveFixture '$reqFixture'." -f ($prestagedFixtures.Keys -join ', '))
                        }
                        $currentStagedSlotName = $matchedSlot
                        $currentFixtureName = $reqFixture
                        $warmSessionData["currentFixture"] = $currentFixtureName
                        $warmSessionData["currentStagedSlot"] = $currentStagedSlotName
                        Write-CpWarmSessionRecord -BrokerRoot $BrokerRoot -SessionData $warmSessionData
                        Write-Host "[WARM-SERVE] Switching to pre-staged fixture '$currentFixtureName' ($currentStagedSlotName); loading..." -ForegroundColor Cyan
                        $swLoad = Invoke-CetRpc -ModDir $cetModDir -CommandObj @{ cmd = "load_save"; saveName = $currentStagedSlotName; timeoutSec = $reqTimeout } -WaitTimeoutSec $loadWaitBudget -AllowLoadingSkipPulse $true -RequireProcessAlive $true -HangThresholdOverrideSec $loadHangThreshold -CheckHumanPause $true
                        if (-not $swLoad.ok) { throw "Warm fixture switch load_save failed: $($swLoad | ConvertTo-Json -Compress)" }
                    } elseif ($reqReload -and -not [string]::IsNullOrWhiteSpace($currentStagedSlotName)) {
                        Write-Host "[WARM-SERVE] Zero-I/O -ReloadSave '$currentStagedSlotName'..." -ForegroundColor Cyan
                        $rlRes = Invoke-CetRpc -ModDir $cetModDir -CommandObj @{ cmd = "load_save"; saveName = $currentStagedSlotName; timeoutSec = $reqTimeout } -WaitTimeoutSec $loadWaitBudget -AllowLoadingSkipPulse $true -RequireProcessAlive $true -HangThresholdOverrideSec $loadHangThreshold -CheckHumanPause $true
                        if (-not $rlRes.ok) { throw "Warm -ReloadSave failed: $($rlRes | ConvertTo-Json -Compress)" }
                    }

                    $batchBase = Get-LogBaselineSnapshot -TargetGameDir $GameDir -TargetModName $cetModNameResolved -TargetReportQueueDir $ReportQueueDir
                    $batchRanDest = $false
                    foreach ($sc in $reqScenarios) {
                        if ($batchRanDest -and -not [string]::IsNullOrWhiteSpace($currentStagedSlotName)) {
                            $isoRes = Invoke-CetRpc -ModDir $cetModDir -CommandObj @{ cmd = "load_save"; saveName = $currentStagedSlotName; timeoutSec = $reqTimeout } -WaitTimeoutSec $loadWaitBudget -AllowLoadingSkipPulse $true -RequireProcessAlive $true -HangThresholdOverrideSec $loadHangThreshold -CheckHumanPause $true
                            if (-not $isoRes.ok) { throw "Pre-scenario fixture reload failed for '$sc'" }
                            $batchRanDest = $false
                        }
                        $reloadsSave = Test-ScenarioReloadsSave -ScenarioName $sc
                        $scWaitTimeout = if ($reloadsSave) { [Math]::Max($reqTimeout, 180) } else { $reqTimeout }
                        $scHangOverride = if ($reloadsSave) { [Math]::Max($HangThresholdSec, 60) } else { 0 }
                        $res = Invoke-CetRpc -ModDir $cetModDir -CommandObj @{ cmd = "run_scenario"; scenario = $sc } -WaitTimeoutSec $scWaitTimeout -ScreenshotOutDir $batchOutDir -RequireProcessAlive $true -EnableHeartbeatHangCheck $true -AllowLoadingSkipPulse $reloadsSave -HangThresholdOverrideSec $scHangOverride -CheckHumanPause $true
                        $shotPath = if ($null -ne $res.PSObject.Properties["_preCleanupScreenshot"]) { $res._preCleanupScreenshot } else { $null }
                        if ([string]::IsNullOrWhiteSpace($shotPath)) {
                            $fallbackShot = Join-Path $batchOutDir ("${sc}_end.png")
                            if (Capture-GameScreenshot -OutPngPath $fallbackShot) { $shotPath = $fallbackShot }
                        }
                        $resDur = if ($null -ne $res.PSObject.Properties["durationSec"] -and $null -ne $res.durationSec) { [double]$res.durationSec } else { 0.0 }
                        $resChecks = if ($null -ne $res.PSObject.Properties["checks"] -and $null -ne $res.checks) { $res.checks } else { @() }
                        $resMetrics = if ($null -ne $res.PSObject.Properties["metrics"] -and $null -ne $res.metrics) { $res.metrics } else { @{} }
                        $resErr = if ($null -ne $res.PSObject.Properties["error"]) { $res.error } else { $null }
                        $batchResults.Add([ordered]@{
                            scenario    = $sc
                            ok          = [bool]$res.ok
                            duration    = $resDur
                            checks      = $resChecks
                            metrics     = $resMetrics
                            screenshot  = $shotPath
                            screenshots = if ($null -ne $res.PSObject.Properties["_screenshots"]) { @($res._screenshots) } else { @() }
                            error       = $resErr
                        }) | Out-Null
                        if (-not $res.ok) { $batchPass = $false }
                        if (Test-ScenarioIsDestructive -ScenarioName $sc) { $batchRanDest = $true }
                    }
                    $batchDiff = Get-LogAndCrashDiff -Baseline $batchBase -TargetGameDir $GameDir -TargetModName $cetModNameResolved -TargetReportQueueDir $ReportQueueDir
                    if (@($batchDiff.LogErrors).Count -gt 0 -or @($batchDiff.NewCrashes).Count -gt 0) { $batchPass = $false }

                    $batchReport = [ordered]@{
                        runId              = $batchId
                        ok                 = $batchPass
                        mode               = "warm"
                        cetModName         = $cetModNameResolved
                        fixture            = $currentFixtureName
                        stagedSlot         = $currentStagedSlotName
                        staleBinaryWarning = $staleWarning
                        scenarios          = @($batchResults.ToArray())
                        logErrors          = $batchDiff.LogErrors
                        newCrashes         = $batchDiff.NewCrashes
                    }
                    $batchReportPath = Join-Path $batchOutDir "report.json"
                    [System.IO.File]::WriteAllText($batchReportPath, ($batchReport | ConvertTo-Json -Depth 20), (New-Object System.Text.UTF8Encoding($false)))
                    $batchExitCode = if ($batchPass) { 0 } else { 1 }
                    Write-CpWarmResponse -BrokerRoot $BrokerRoot -RequestId $reqId -ResponseObj @{
                        ok                 = $batchPass
                        exitCode           = $batchExitCode
                        mode               = "warm"
                        reportPath         = $batchReportPath
                        staleBinaryWarning = $staleWarning
                        error              = if (-not $batchPass) { "One or more scenarios or log/crash checks failed (see $batchReportPath)" } else { "" }
                    }
                } catch {
                    $batchErr = $_.Exception.Message
                    if ($batchErr -match "HUMAN_PAUSE_TRIGGERED") {
                        try { $null = Invoke-CetRpc -ModDir $cetModDir -CommandObj @{ cmd = "cancel" } -WaitTimeoutSec 5 } catch {}
                        Write-CpWarmResponse -BrokerRoot $BrokerRoot -RequestId $reqId -ResponseObj @{ ok = $false; exitCode = 20; mode = "warm"; error = "Blocked by HUMAN_PAUSE" }
                        $exitCodeOverride = 20
                        break
                    }
                    Write-CpWarmResponse -BrokerRoot $BrokerRoot -RequestId $reqId -ResponseObj @{ ok = $false; exitCode = 1; mode = "warm"; error = $batchErr; staleBinaryWarning = $staleWarning }
                    if ($null -ne $managedProc -and $managedProc.HasExited) {
                        $overallPass = $false
                        break
                    }
                    try { $null = Invoke-CetRpc -ModDir $cetModDir -CommandObj @{ cmd = "cancel" } -WaitTimeoutSec 5 -RequireProcessAlive $true } catch {}
                }
            }
        }
    } else {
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
                $shotPath = if ($null -ne $res.PSObject.Properties["_preCleanupScreenshot"]) { $res._preCleanupScreenshot } else { $null }
                if ([string]::IsNullOrWhiteSpace($shotPath)) {
                    $fallbackShot = Join-Path $runOutDir ("${sc}_end.png")
                    if (Capture-GameScreenshot -OutPngPath $fallbackShot) {
                        $shotPath = $fallbackShot
                    }
                }
                $resDur = if ($null -ne $res.PSObject.Properties["durationSec"] -and $null -ne $res.durationSec) { [double]$res.durationSec } else { 0.0 }
                $resChecks = if ($null -ne $res.PSObject.Properties["checks"] -and $null -ne $res.checks) { $res.checks } else { @() }
                $resMetrics = if ($null -ne $res.PSObject.Properties["metrics"] -and $null -ne $res.metrics) { $res.metrics } else { @{} }
                $resErr = if ($null -ne $res.PSObject.Properties["error"]) { $res.error } else { $null }
                $scenarioResults.Add([ordered]@{
                    scenario    = $sc
                    ok          = [bool]$res.ok
                    duration    = $resDur
                    checks      = $resChecks
                    metrics     = $resMetrics
                    screenshot  = $shotPath
                    screenshots = if ($null -ne $res.PSObject.Properties["_screenshots"]) { @($res._screenshots) } else { @() }
                    error       = $resErr
                }) | Out-Null
                if ($res.ok) {
                    Write-Host "[PASS] $sc ($([math]::Round($resDur, 2))s)" -ForegroundColor Green
                } else {
                    $overallPass = $false
                    if (-not [string]::IsNullOrWhiteSpace([string]$resErr)) {
                        Write-Host "[FAIL] $sc ($resErr)" -ForegroundColor Red
                    } else {
                        Write-Host "[FAIL] $sc" -ForegroundColor Red
                    }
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
    }

    if ($ExitAfterRun -or $WarmServe) {
        try {
            $null = Invoke-CetRpc -ModDir $cetModDir -CommandObj @{ cmd = "exit_game" } -WaitTimeoutSec 10
        } catch {
            # Game may exit before writing response
        }
        $cpProc = @(Get-Process -Name "Cyberpunk2077" -ErrorAction SilentlyContinue)
        if ($cpProc.Count -gt 0) {
            try { Wait-Process -Name "Cyberpunk2077" -Timeout 15 -ErrorAction SilentlyContinue } catch {}
        }
        # If graceful ExitGame() did not close the process, terminate ONLY managed process so save recovery & *Dev purge can complete
        $cpStill = @(Get-Process -Name "Cyberpunk2077" -ErrorAction SilentlyContinue)
        if ($cpStill.Count -gt 0 -and ($null -ne $stagedJournal -or $WarmServe)) {
            Write-Host "[WARN] Cyberpunk2077.exe still alive after 15s ExitGame wait; terminating managed session so teardown completes cleanly..." -ForegroundColor Yellow
            if ($null -ne $managedProc) {
                Stop-ManagedCyberpunkProcess -ExpectedPid $managedProc.Id -ExpectedFileTimeTicks $managedStartTicks -RecordPath $ManagedGamePath -Reason "ExitAfterRun fallback"
                $managedRecordWritten = $false
            } else {
                Stop-CyberpunkProcessForced -Reason "ExitAfterRun fallback (managed_game.json verified)"
            }
        }
    }
} catch {
    if ($_.Exception.Message -notmatch "HUMAN_PAUSE_TRIGGERED") {
        $overallPass = $false
        Write-Host "[ERROR] Runner aborted: $($_.Exception.Message)" -ForegroundColor Red
    }
} finally {
    if ($WarmServe) {
        Remove-CpWarmSessionRecord -BrokerRoot $BrokerRoot
        Clear-CpWarmIpcDir -BrokerRoot $BrokerRoot
    }
    if ($launchedByRunner -or $ExitAfterRun -or $WarmServe) {
        if ($null -ne $managedProc) {
            try {
                if (-not $managedProc.HasExited) {
                    $null = $managedProc.WaitForExit(3000)
                }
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
    # Compute final log & crash diff BEFORE *Dev harness removal
    try {
        $diff = Get-LogAndCrashDiff -Baseline $baseline -TargetGameDir $GameDir -TargetModName $cetModNameResolved -TargetReportQueueDir $ReportQueueDir
    } catch {
        $diff = @{ LogErrors = @(); NewCrashes = @() }
    }
    # Write last_managed_exit.json BEFORE deleting managed_game.json (race-free attribution)
    if ($launchedByRunner -and $null -ne $managedProc) {
        $nowExitTicks = [int64][DateTime]::UtcNow.Ticks
        try {
            Write-LastManagedExitRecord -RecordPath $LastManagedExitPath -GamePid $managedProc.Id -StartFileTimeTicks $managedStartTicks -CurrentRunId $runId -ExitUtcTicks $nowExitTicks -SavesSettledUtcTicks $nowExitTicks
        } catch {}
    }
    if ($managedRecordWritten) {
        Remove-ManagedGameRecord -RecordPath $ManagedGamePath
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
    # Archive CET logs into $runOutDir and purge all Edgerunners207*Dev dirs when game is stopped
    if ($launchedByRunner -or $ExitAfterRun -or $WarmServe) {
        try {
            $null = Remove-CpAllDevCetHarnesses -GameDir $GameDir -ArchiveLogsToDir $runOutDir -BrokerRoot $BrokerRoot -IgnoreServerPid $PID
        } catch {
            Write-Warning "Failed to purge Edgerunners207*Dev harnesses: $($_.Exception.Message)"
        }
    }
    # Prune tools\test_results at teardown only (protecting all session output dirs)
    try {
        $null = Invoke-CpPruneTestResults -ResultsRoot $ResultsRoot -KeepLatestRuns 10 -ProtectDirs @($sessionOutDirs.ToArray())
    } catch {}
}

if ($null -eq $diff) {
    $diff = @{ LogErrors = @(); NewCrashes = @() }
}
if ($diff.LogErrors.Count -gt 0 -or $diff.NewCrashes.Count -gt 0) {
    $overallPass = $false
}

$reportMode = if ($WarmServe) { "warm" } elseif ($LaunchGame) { "LaunchGame" } else { "Attach" }
$report = [ordered]@{
    runId      = $runId
    ok         = $overallPass
    mode       = $reportMode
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

if ($exitCodeOverride -ge 0) {
    exit $exitCodeOverride
}
if (-not $overallPass) {
    exit 1
}
exit 0
