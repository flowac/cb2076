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
    [int]$TimeoutSec = 120
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$ResultsRoot = Join-Path $RepoRoot "tools\test_results"
$SaveBackupsRoot = Join-Path $ResultsRoot "save_backups"
$ActiveJournalPath = Join-Path $ResultsRoot "active_save_journal.json"
$SavesFixtureRoot = Join-Path $RepoRoot "tools\test_saves"
$HarnessSourceLua = Join-Path $RepoRoot "tools\cet_dev_harness\init.lua"
$ScenariosSourceLua = Join-Path $RepoRoot "tools\cet_dev_harness\scenarios.lua"
$SavedGamesDir = Join-Path $env:USERPROFILE "Saved Games\CD Projekt Red\Cyberpunk 2077"
$ReportQueueDir = Join-Path $env:LOCALAPPDATA "REDEngine\ReportQueue"

# Checked-in allowlist for known pre-existing benign log lines
$BenignLogErrorPatterns = @(
    'Character\.Edgerunners2076_.*Unknown property isPrevention'
)

# Authoritative scenario destructiveness table (mirrors tools/cet_dev_harness/scenarios.lua)
$ScenarioDestructiveMap = @{
    "weapon_lockout_hygiene"          = $false
    "lucy_tp_clearance"               = $false
    "h10_bot_and_raid"                = $true
    "ozob_apt_sandwich"               = $true
    "rebecca_guts_and_revenge"        = $true
    "motel_reunion_and_traps"         = $true
    "config_toggles_and_resurrection" = $true
    "epilogue_optout_restore"         = $true
    "badlands_extraction_timers"      = $true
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
            return @("weapon_lockout_hygiene", "lucy_tp_clearance")
        }
        "act1" {
            return @("weapon_lockout_hygiene", "lucy_tp_clearance", "h10_bot_and_raid", "rebecca_guts_and_revenge", "config_toggles_and_resurrection")
        }
        "post_kiwi" {
            return @("weapon_lockout_hygiene", "ozob_apt_sandwich", "badlands_extraction_timers")
        }
        "reunion" {
            return @("weapon_lockout_hygiene", "motel_reunion_and_traps")
        }
        "endgame" {
            return @("weapon_lockout_hygiene", "epilogue_optout_restore")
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
                "epilogue_optout_restore",
                "badlands_extraction_timers"
            )
        }
        default {
            throw "Unknown -Suite '$SuiteName'. Valid suites: smoke, readonly, act1, post_kiwi, reunion, endgame, all."
        }
    }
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
        [bool]$IsAttachMode,
        [bool]$AllowDestructiveFlag
    )
    if (-not $IsAttachMode -or $AllowDestructiveFlag) {
        return
    }
    $blocked = New-Object System.Collections.Generic.List[string]
    foreach ($sc in $ScenarioList) {
        if (Test-ScenarioIsDestructive -ScenarioName $sc) {
            $blocked.Add($sc) | Out-Null
        }
    }
    if ($blocked.Count -gt 0) {
        throw ("Refusing destructive scenario(s) in -Attach mode without -AllowDestructive: $($blocked -join ', '). " +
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
    if (-not (Test-Path -LiteralPath $Path)) { return ,@() }
    $fs = [System.IO.File]::Open($Path, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
    try {
        $seekPos = $StartOffset
        if ($seekPos -lt 0 -or $fs.Length -lt $seekPos) {
            $seekPos = 0
        } elseif ($fs.Length -eq $seekPos) {
            return ,@()
        }
        $null = $fs.Seek($seekPos, [System.IO.SeekOrigin]::Begin)
        $sr = New-Object System.IO.StreamReader($fs, [System.Text.Encoding]::UTF8, $true)
        try {
            $text = $sr.ReadToEnd()
        } finally {
            $sr.Dispose()
        }
        if ([string]::IsNullOrEmpty($text)) { return ,@() }
        return ,@($text -split "`r?`n" | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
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
    if (-not (Test-Path -LiteralPath $TargetSavedGamesDir)) { return ,@() }
    return ,@(Get-ChildItem -LiteralPath $TargetSavedGamesDir -Directory -ErrorAction SilentlyContinue | Where-Object {
        $_.Name -match '^(AutoSave|QuickSave|EndGameSave)-'
    })
}

function Backup-VolatileSavesToZip {
    param(
        [string]$TargetSavedGamesDir,
        [string]$ZipOutPath
    )
    $volatileDirs = @(Get-VolatileSaveDirs -TargetSavedGamesDir $TargetSavedGamesDir)
    if ($volatileDirs.Count -eq 0) {
        return ,@()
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
    return ,@($names.ToArray())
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

    # Write recovery journal BEFORE copying fixture so crash/Ctrl+C always leaves a replayable record
    $journalParent = Split-Path -Path $JournalPath -Parent
    if (-not (Test-Path -LiteralPath $journalParent)) {
        New-Item -ItemType Directory -Path $journalParent -Force | Out-Null
    }
    $journalObj = [ordered]@{
        runId                    = $RunId
        savedGamesDir            = $TargetSavedGamesDir
        stagedSlotName           = $slotName
        stagedSlotDir            = $destSlotDir
        preExistingVolatileSaves = @($preVolatile)
        backupZipPath            = if ($preVolatile.Count -gt 0) { $BackupZipPath } else { "" }
        runStartUtcTicks         = $runStartUtcTicks
    }
    [System.IO.File]::WriteAllText($JournalPath, ($journalObj | ConvertTo-Json -Depth 10), (New-Object System.Text.UTF8Encoding($false)))

    # Copy fixture verbatim (zero metadata.9.json JSON rewriting)
    Copy-Item -LiteralPath $FixtureDir -Destination $destSlotDir -Recurse -Force

    return $journalObj
}

function Invoke-SaveJournalRecovery {
    param([string]$JournalPath)
    if (-not (Test-Path -LiteralPath $JournalPath)) {
        return $false
    }
    $jObj = Get-Content -LiteralPath $JournalPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $targetDir = [string]$jObj.savedGamesDir
    $stagedDir = [string]$jObj.stagedSlotDir
    $backupZip = [string]$jObj.backupZipPath
    $preSet = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($n in @($jObj.preExistingVolatileSaves)) {
        if (-not [string]::IsNullOrWhiteSpace([string]$n)) {
            $preSet.Add([string]$n) | Out-Null
        }
    }

    # 1. Remove staged ManualSave-9xx slot
    $stagedRemoved = $true
    if (-not [string]::IsNullOrWhiteSpace($stagedDir) -and (Test-Path -LiteralPath $stagedDir)) {
        $stagedRemoved = Remove-DirectoryWithRetry -Path $stagedDir
    }

    # 2. Remove only volatile AutoSave/QuickSave/EndGameSave folders created during the run (not in preSet)
    if (-not [string]::IsNullOrWhiteSpace($targetDir) -and (Test-Path -LiteralPath $targetDir)) {
        foreach ($vd in @(Get-VolatileSaveDirs -TargetSavedGamesDir $targetDir)) {
            if (-not $preSet.Contains($vd.Name)) {
                $null = Remove-DirectoryWithRetry -Path $vd.FullName
            }
        }
    }

    # 3. Restore any pre-existing volatile saves that were rotated out by the game from backupZip
    if (-not [string]::IsNullOrWhiteSpace($backupZip) -and (Test-Path -LiteralPath $backupZip)) {
        $missingPre = New-Object System.Collections.Generic.List[string]
        foreach ($preName in $preSet) {
            if (-not (Test-Path -LiteralPath (Join-Path $targetDir $preName))) {
                $missingPre.Add($preName) | Out-Null
            }
        }
        if ($missingPre.Count -gt 0) {
            Add-Type -AssemblyName System.IO.Compression.FileSystem
            $extractTmp = Join-Path $env:TEMP ("cb2076_ziprestore_" + [guid]::NewGuid().ToString("N"))
            try {
                [System.IO.Compression.ZipFile]::ExtractToDirectory($backupZip, $extractTmp)
                foreach ($mName in $missingPre) {
                    $src = Join-Path $extractTmp $mName
                    if (Test-Path -LiteralPath $src) {
                        Copy-Item -LiteralPath $src -Destination (Join-Path $targetDir $mName) -Recurse -Force
                    }
                }
            } finally {
                if (Test-Path -LiteralPath $extractTmp) {
                    Remove-Item -LiteralPath $extractTmp -Recurse -Force -ErrorAction SilentlyContinue
                }
            }
        }
    }

    if ($stagedRemoved) {
        Remove-Item -LiteralPath $JournalPath -Force -ErrorAction SilentlyContinue
    }
    return $true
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
    public static extern bool SetForegroundWindow(IntPtr hWnd);

    [DllImport("user32.dll")]
    public static extern bool GetWindowRect(IntPtr hWnd, out RECT lpRect);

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

    public static bool CaptureHwndNonBlack(IntPtr hWnd, string outPath) {
        if (hWnd == IntPtr.Zero) return false;
        SetProcessDPIAware();
        SetForegroundWindow(hWnd);
        System.Threading.Thread.Sleep(120);
        RECT r;
        if (!GetWindowRect(hWnd, out r)) return false;
        int w = r.Right - r.Left;
        int h = r.Bottom - r.Top;
        if (w <= 0 || h <= 0) return false;
        using (Bitmap bmp = new Bitmap(w, h, PixelFormat.Format32bppArgb)) {
            using (Graphics g = Graphics.FromImage(bmp)) {
                g.CopyFromScreen(r.Left, r.Top, 0, 0, new Size(w, h), CopyPixelOperation.SourceCopy);
            }
            if (IsBitmapNearBlack(bmp)) {
                return false;
            }
            bmp.Save(outPath, ImageFormat.Png);
            return true;
        }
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

function Write-JsonAtomicHost {
    param(
        [string]$Path,
        [hashtable]$Obj
    )
    $tmpPath = $Path + ".tmp"
    $jsonText = $Obj | ConvertTo-Json -Depth 15 -Compress
    [System.IO.File]::WriteAllText($tmpPath, $jsonText, (New-Object System.Text.UTF8Encoding($false)))
    if (Test-Path -LiteralPath $Path) { Remove-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue }
    Move-Item -LiteralPath $tmpPath -Destination $Path -Force
}

function Invoke-CetRpc {
    param(
        [string]$ModDir,
        [hashtable]$CommandObj,
        [int]$WaitTimeoutSec = 60,
        [string]$ScreenshotOutDir = ""
    )
    $cmdPath = Join-Path $ModDir "gitl_cmd.json"
    $resPath = Join-Path $ModDir "gitl_result.json"
    $shotReqPath = Join-Path $ModDir "gitl_screenshot_req.json"
    $shotAckPath = Join-Path $ModDir "gitl_screenshot_ack.json"

    if (-not $CommandObj.ContainsKey("id")) {
        $CommandObj["id"] = [guid]::NewGuid().ToString("N")
    }
    $reqId = [string]$CommandObj["id"]

    if (Test-Path -LiteralPath $resPath) { Remove-Item -LiteralPath $resPath -Force -ErrorAction SilentlyContinue }
    if (Test-Path -LiteralPath $shotReqPath) { Remove-Item -LiteralPath $shotReqPath -Force -ErrorAction SilentlyContinue }
    if (Test-Path -LiteralPath $shotAckPath) { Remove-Item -LiteralPath $shotAckPath -Force -ErrorAction SilentlyContinue }

    Write-JsonAtomicHost -Path $cmdPath -Obj $CommandObj

    $capturedPreCleanupShot = $null
    $deadline = (Get-Date).AddSeconds($WaitTimeoutSec)
    while ((Get-Date) -lt $deadline) {
        # Service pre-cleanup screenshot request from Lua before teardown runs
        if (-not [string]::IsNullOrWhiteSpace($ScreenshotOutDir) -and (Test-Path -LiteralPath $shotReqPath)) {
            try {
                $reqRaw = Get-Content -LiteralPath $shotReqPath -Raw -Encoding UTF8 -ErrorAction Stop
                $reqObj = $reqRaw | ConvertFrom-Json
                Remove-Item -LiteralPath $shotReqPath -Force -ErrorAction SilentlyContinue
                if ($null -ne $reqObj -and [string]$reqObj.id -eq $reqId) {
                    $phase = if ($null -ne $reqObj.PSObject.Properties["phase"]) { [string]$reqObj.phase } else { "pre_cleanup" }
                    $scName = if ($null -ne $reqObj.PSObject.Properties["scenario"]) { [string]$reqObj.scenario } else { "scenario" }
                    $shotPath = Join-Path $ScreenshotOutDir ("${scName}_${phase}.png")
                    if (Capture-GameScreenshot -OutPngPath $shotPath) {
                        $capturedPreCleanupShot = $shotPath
                    }
                    Write-JsonAtomicHost -Path $shotAckPath -Obj @{ id = $reqId; ok = ($null -ne $capturedPreCleanupShot) }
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
                        Remove-Item -LiteralPath $resPath -Force -ErrorAction SilentlyContinue
                        $parsed | Add-Member -NotePropertyName "_preCleanupScreenshot" -NotePropertyValue $capturedPreCleanupShot -Force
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

        # 2. Log baseline-diff across recreated/truncated files + benign isPrevention allowlist + ReportQueue detection
        $fakeGameLog = Join-Path $tmp "fake_game_log"
        $fakeTweakDir = Join-Path $fakeGameLog "red4ext\plugins\TweakXL"
        $fakeRqDir = Join-Path $tmp "fake_rq"
        New-Item -ItemType Directory -Path $fakeTweakDir, $fakeRqDir -Force | Out-Null

        $tweakLog = Join-Path $fakeTweakDir "TweakXL-2026-12-24-10-08-36.log"
        [System.IO.File]::WriteAllText($tweakLog, "HEADER_RUN_1`r`n[error] Character.Edgerunners2076_David: Unknown property isPrevention.`r`n", (New-Object System.Text.UTF8Encoding($false)))
        $preCrash = Join-Path $fakeRqDir "Cyberpunk2077-20261201-000000-111-222"
        New-Item -ItemType Directory -Path $preCrash -Force | Out-Null

        $baseSnap = Get-LogBaselineSnapshot -TargetGameDir $fakeGameLog -TargetModName "" -TargetReportQueueDir $fakeRqDir
        # Append benign allowlisted line -> must still produce 0 errors
        [System.IO.File]::AppendAllText($tweakLog, "[error] Character.Edgerunners2076_Lucy: Unknown property isPrevention.`r`n", (New-Object System.Text.UTF8Encoding($false)))
        $cleanDiff = Get-LogAndCrashDiff -Baseline $baseSnap -TargetGameDir $fakeGameLog -TargetModName "" -TargetReportQueueDir $fakeRqDir
        if ($cleanDiff.LogErrors.Count -ne 0 -or $cleanDiff.NewCrashes.Count -ne 0) {
            throw "SelfTest(2a): benign isPrevention line or pre-existing crash was falsely flagged."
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
        Write-Host "[PASS] Log diff (truncation/first-line hash reset + benign isPrevention allowlist + ReportQueue) verified." -ForegroundColor Green

        # 3. Zero-overwrite unused ManualSave-9xx selection, AutoSave zip backup, new-autosave deletion, rotated-out restore, & stale journal replay
        $fakeSavedGames = Join-Path $tmp "fake_saved_games"
        $occupied900 = Join-Path $fakeSavedGames "ManualSave-900"
        $preAuto0 = Join-Path $fakeSavedGames "AutoSave-0"
        $fixtureDir = Join-Path $tmp "fixture_S1"
        $journalFile = Join-Path $tmp "active_save_journal.json"
        $zipFile = Join-Path $tmp "backup.zip"
        New-Item -ItemType Directory -Path $occupied900, $preAuto0, $fixtureDir -Force | Out-Null
        [System.IO.File]::WriteAllText((Join-Path $occupied900 "keep.txt"), "USER_900", (New-Object System.Text.UTF8Encoding($false)))
        [System.IO.File]::WriteAllText((Join-Path $preAuto0 "orig_auto.txt"), "USER_AUTO_0", (New-Object System.Text.UTF8Encoding($false)))
        [System.IO.File]::WriteAllText((Join-Path $fixtureDir "sav.dat"), "FIXTURE_SAV", (New-Object System.Text.UTF8Encoding($false)))
        $rawMeta = '{"Data":{"metadata":{"name":"ManualSave-29","timestamp":1234567890123456789}}}'
        [System.IO.File]::WriteAllText((Join-Path $fixtureDir "metadata.9.json"), $rawMeta, (New-Object System.Text.UTF8Encoding($false)))

        $jStage = Stage-DisposableSaveFixtureSafe -FixtureDir $fixtureDir -TargetSavedGamesDir $fakeSavedGames -JournalPath $journalFile -BackupZipPath $zipFile -RunId "selftest"
        if ($jStage.stagedSlotName -ne "ManualSave-901") {
            throw "SelfTest(3a): expected unused ManualSave-901 when 900 is occupied, got $($jStage.stagedSlotName)."
        }
        # Verify metadata.9.json copied verbatim (no rewriting)
        $copiedMeta = Get-Content -LiteralPath (Join-Path $jStage.stagedSlotDir "metadata.9.json") -Raw
        if ($copiedMeta -ne $rawMeta) {
            throw "SelfTest(3b): metadata.9.json was modified instead of copied verbatim."
        }
        # Simulate game creating AutoSave-1 AND rotating out AutoSave-0 during the run, then crashing (leaving journal behind)
        $newAuto1 = Join-Path $fakeSavedGames "AutoSave-1"
        New-Item -ItemType Directory -Path $newAuto1 -Force | Out-Null
        [System.IO.File]::WriteAllText((Join-Path $newAuto1 "new_auto.txt"), "FIXTURE_AUTO_1", (New-Object System.Text.UTF8Encoding($false)))
        Remove-Item -LiteralPath $preAuto0 -Recurse -Force

        # Replay recovery from journal
        $recovered = Invoke-SaveJournalRecovery -JournalPath $journalFile
        if (-not $recovered) { throw "SelfTest(3c): journal recovery returned false." }
        if (Test-Path -LiteralPath $jStage.stagedSlotDir) { throw "SelfTest(3d): staged ManualSave-901 was not deleted." }
        if (Test-Path -LiteralPath $newAuto1) { throw "SelfTest(3e): newly created AutoSave-1 was not deleted." }
        if (-not (Test-Path -LiteralPath (Join-Path $preAuto0 "orig_auto.txt"))) { throw "SelfTest(3f): rotated-out pre-existing AutoSave-0 was not restored from zip backup." }
        if (-not (Test-Path -LiteralPath (Join-Path $occupied900 "keep.txt"))) { throw "SelfTest(3g): existing ManualSave-900 was touched!" }
        if (Test-Path -LiteralPath $journalFile) { throw "SelfTest(3h): recovery journal was not removed after clean recovery." }
        Write-Host "[PASS] Zero-overwrite ManualSave-9xx, AutoSave zip backup/restore, and crash-journal replay verified." -ForegroundColor Green

        # 4. Destructive scenario gate refusal in -Attach without -AllowDestructive
        $gateBlocked = $false
        try {
            Assert-DestructiveGate -ScenarioList @("weapon_lockout_hygiene", "h10_bot_and_raid") -IsAttachMode $true -AllowDestructiveFlag $false
        } catch {
            if ($_.Exception.Message -match "Refusing destructive scenario") { $gateBlocked = $true }
        }
        if (-not $gateBlocked) { throw "SelfTest(4a): destructive gate failed to refuse h10_bot_and_raid in -Attach." }
        Assert-DestructiveGate -ScenarioList @("weapon_lockout_hygiene", "lucy_tp_clearance") -IsAttachMode $true -AllowDestructiveFlag $false
        Assert-DestructiveGate -ScenarioList @("h10_bot_and_raid") -IsAttachMode $true -AllowDestructiveFlag $true
        Write-Host "[PASS] Destructive scenario gate verified (-Attach refuses destructive unless -AllowDestructive)." -ForegroundColor Green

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
        Write-Host "[PASS] 64-pixel black-frame detector verified on synthetic black and non-black PNGs." -ForegroundColor Green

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

# Auto-replay any leftover save recovery journal from a previously interrupted run
if (Test-Path -LiteralPath $ActiveJournalPath) {
    Write-Host "[WARN] Leftover save recovery journal detected; replaying cleanup before starting..." -ForegroundColor Yellow
    $null = Invoke-SaveJournalRecovery -JournalPath $ActiveJournalPath
}

$scenarioList = if ($Scenarios.Count -gt 0) { $Scenarios } else { Get-SuiteScenarios -SuiteName $Suite }
Assert-DestructiveGate -ScenarioList $scenarioList -IsAttachMode ([bool]$Attach -and -not [bool]$LaunchGame) -AllowDestructiveFlag ([bool]$AllowDestructive)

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
$scenarioResults = New-Object System.Collections.Generic.List[object]
$overallPass = $true

try {
    if ($LaunchGame) {
        if (-not [string]::IsNullOrWhiteSpace($SaveFixture)) {
            $fixturePath = Join-Path $SavesFixtureRoot $SaveFixture
            $zipBackupPath = Join-Path $SaveBackupsRoot ($runId + ".zip")
            $stagedJournal = Stage-DisposableSaveFixtureSafe -FixtureDir $fixturePath -TargetSavedGamesDir $SavedGamesDir -JournalPath $ActiveJournalPath -BackupZipPath $zipBackupPath -RunId $runId
            Write-Host "[INFO] Staged save fixture '$SaveFixture' -> $($stagedJournal.stagedSlotName) (autosave backup: $zipBackupPath)"
        }
        $existingProc = Get-Process -Name "Cyberpunk2077" -ErrorAction SilentlyContinue
        if ($null -eq $existingProc) {
            $exePath = Join-Path $GameDir "bin\x64\Cyberpunk2077.exe"
            if (-not (Test-Path -LiteralPath $exePath)) {
                throw "Cyberpunk2077.exe not found at '$exePath'."
            }
            Write-Host "[INFO] Launching Cyberpunk2077.exe..."
            Start-Process -FilePath $exePath -WorkingDirectory (Split-Path $exePath -Parent)
        }
    } else {
        $liveProc = Get-Process -Name "Cyberpunk2077" -ErrorAction SilentlyContinue
        if ($null -eq $liveProc) {
            throw "-Attach specified, but Cyberpunk2077.exe is not running."
        }
    }

    # Wait for CET File-RPC ping
    Write-Host "[INFO] Pinging CET File-RPC in '$cetModDir'..."
    $pingOk = $false
    $pingDeadline = (Get-Date).AddSeconds($TimeoutSec)
    while ((Get-Date) -lt $pingDeadline) {
        try {
            $pong = Invoke-CetRpc -ModDir $cetModDir -CommandObj @{ cmd = "ping" } -WaitTimeoutSec 5
            if ($pong.ok) {
                $pingOk = $true
                Write-Host "[INFO] CET RPC ready (version=$($pong.rpcVersion), scenariosLoaded=$($pong.scenariosLoaded), gameplayReady=$($pong.gameplayReady))."
                break
            }
        } catch {
            Start-Sleep -Milliseconds 500
        }
    }
    if (-not $pingOk) {
        throw "Timed out waiting for CET File-RPC ping response."
    }

    if ($LaunchGame -and $null -ne $stagedJournal) {
        Write-Host "[INFO] Loading staged save '$($stagedJournal.stagedSlotName)'..."
        $loadRes = Invoke-CetRpc -ModDir $cetModDir -CommandObj @{ cmd = "load_save"; saveName = $stagedJournal.stagedSlotName; timeoutSec = $TimeoutSec } -WaitTimeoutSec ($TimeoutSec + 30)
        if (-not $loadRes.ok) {
            throw "Failed to load staged save $($stagedJournal.stagedSlotName): $($loadRes | ConvertTo-Json -Compress)"
        }
        Write-Host "[PASS] Staged save loaded and passed session-transition + readiness barrier." -ForegroundColor Green
    }

    $ranDestructive = $false
    foreach ($sc in $scenarioList) {
        # Isolate destructive scenarios in LaunchGame+SaveFixture mode by reloading the clean fixture save
        if ($LaunchGame -and $null -ne $stagedJournal -and $ranDestructive) {
            Write-Host "[INFO] Reloading clean fixture '$($stagedJournal.stagedSlotName)' for scenario isolation..."
            try {
                $reloadRes = Invoke-CetRpc -ModDir $cetModDir -CommandObj @{ cmd = "load_save"; saveName = $stagedJournal.stagedSlotName; timeoutSec = $TimeoutSec } -WaitTimeoutSec ($TimeoutSec + 30)
                if (-not $reloadRes.ok) {
                    throw "Fixture reload failed: $($reloadRes | ConvertTo-Json -Compress)"
                }
            } catch {
                $overallPass = $false
                $scenarioResults.Add([ordered]@{
                    scenario   = $sc
                    ok         = $false
                    duration   = 0
                    checks     = @()
                    metrics    = @{}
                    screenshot = $null
                    error      = "Pre-scenario fixture reload failed: $($_.Exception.Message)"
                }) | Out-Null
                Write-Host "[FAIL] $sc (pre-scenario fixture reload failed)" -ForegroundColor Red
                try { $null = Invoke-CetRpc -ModDir $cetModDir -CommandObj @{ cmd = "cancel" } -WaitTimeoutSec 5 } catch {}
                continue
            }
            $ranDestructive = $false
        }

        Write-Host "`n--- Running scenario: $sc ---"
        try {
            $res = Invoke-CetRpc -ModDir $cetModDir -CommandObj @{ cmd = "run_scenario"; scenario = $sc } -WaitTimeoutSec $TimeoutSec -ScreenshotOutDir $runOutDir
            $shotPath = $res._preCleanupScreenshot
            if ([string]::IsNullOrWhiteSpace($shotPath)) {
                $fallbackShot = Join-Path $runOutDir ("${sc}_end.png")
                if (Capture-GameScreenshot -OutPngPath $fallbackShot) {
                    $shotPath = $fallbackShot
                }
            }
            $scenarioResults.Add([ordered]@{
                scenario   = $sc
                ok         = [bool]$res.ok
                duration   = $res.durationSec
                checks     = $res.checks
                metrics    = $res.metrics
                screenshot = $shotPath
                error      = if ($null -ne $res.PSObject.Properties["error"]) { $res.error } else { $null }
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
            try { $null = Invoke-CetRpc -ModDir $cetModDir -CommandObj @{ cmd = "cancel" } -WaitTimeoutSec 5 } catch {}
            $scenarioResults.Add([ordered]@{
                scenario   = $sc
                ok         = $false
                duration   = 0
                checks     = @()
                metrics    = @{}
                screenshot = $null
                error      = $errMsg
            }) | Out-Null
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
    }
} catch {
    $overallPass = $false
    Write-Host "[ERROR] Runner aborted: $($_.Exception.Message)" -ForegroundColor Red
} finally {
    if (Test-Path -LiteralPath $ActiveJournalPath) {
        $null = Invoke-SaveJournalRecovery -JournalPath $ActiveJournalPath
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
