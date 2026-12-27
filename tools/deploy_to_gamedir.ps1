<#
.SYNOPSIS
    Guarded, content-hashed mod deployment helper for Cyberpunk 2077 (Patch 2.51).

.DESCRIPTION
    Mirrors r6\scripts\<ModFolderName> and r6\tweaks\<ModFolderName>, syncs allowlisted
    <ArchivePrefix>*.archive and <ArchivePrefix>.xl files (skipping unchanged SHA-256),
    removes stale <ArchivePrefix>*.archive files without touching other mods, and copies
    only init.lua + scenarios.lua into the CET dev harness folder while preserving
    db.sqlite3, live_debug.txt, config.json, and *.log.
#>

[CmdletBinding()]
param(
    [string]$SourceDir = '',
    [string]$GameDir = '',

    [string]$ModFolderName = 'Edgerunners2076',
    [string]$CetModName = 'Edgerunners2076Dev',
    [string]$ArchivePrefix = '',
    [string]$GameProcessName = 'Cyberpunk2077',
    [string]$BrokerRoot = '',
    [string]$SavedGamesDir = '',
    [int]$CooldownSeconds = 30,
    [switch]$Force,
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if ([string]::IsNullOrWhiteSpace($SourceDir)) {
    $SourceDir = Split-Path -Parent $PSScriptRoot
}

if ([string]::IsNullOrWhiteSpace($ArchivePrefix)) {
    $ArchivePrefix = $ModFolderName
}

function Assert-SafeToken {
    param(
        [string]$Value,
        [string]$ParamName
    )
    if ([string]::IsNullOrWhiteSpace($Value) -or ($Value -notmatch '^[A-Za-z0-9_]+$')) {
        throw "Invalid -$ParamName '$Value': must be non-empty and match ^[A-Za-z0-9_]+$."
    }
}

function Normalize-FullDir {
    param([string]$Path)
    return [System.IO.Path]::GetFullPath($Path).TrimEnd('\', '/')
}

function Assert-StrictChildDir {
    param(
        [string]$ParentDir,
        [string]$ChildDir,
        [string]$Label
    )
    $pNorm = Normalize-FullDir $ParentDir
    $cNorm = Normalize-FullDir $ChildDir
    $cParent = Normalize-FullDir ([System.IO.Path]::GetDirectoryName($cNorm))
    if (-not $cParent.Equals($pNorm, [StringComparison]::OrdinalIgnoreCase)) {
        throw "Path safety violation for ${Label}: '$cNorm' is not a direct child of '$pNorm'."
    }
}

function Get-FileSha256Hex {
    param([string]$Path)
    $sha = [System.Security.Cryptography.SHA256]::Create()
    $fs = [System.IO.File]::OpenRead($Path)
    try {
        $hash = $sha.ComputeHash($fs)
        return ([System.BitConverter]::ToString($hash)).Replace('-', '').ToUpperInvariant()
    } finally {
        $fs.Dispose()
        $sha.Dispose()
    }
}

function Get-StringSha256Hex {
    param([string]$Text)
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try {
        $hash = $sha.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($Text))
        return ([System.BitConverter]::ToString($hash)).Replace('-', '').ToUpperInvariant()
    } finally {
        $sha.Dispose()
    }
}

function Write-AtomicFileCopy {
    param(
        [string]$SrcPath,
        [string]$DstPath
    )
    $parent = [System.IO.Path]::GetDirectoryName($DstPath)
    if (-not [System.IO.Directory]::Exists($parent)) {
        [System.IO.Directory]::CreateDirectory($parent) | Out-Null
    }
    $tmp = "{0}.tmp.{1}.{2}" -f $DstPath, $PID, ([Guid]::NewGuid().ToString('N').Substring(0, 8))
    [System.IO.File]::Copy($SrcPath, $tmp, $true)
    try {
        $maxAttempts = 5
        for ($attempt = 1; $attempt -le $maxAttempts; $attempt++) {
            try {
                if ([System.IO.File]::Exists($DstPath)) {
                    [System.IO.File]::Replace($tmp, $DstPath, [NullString]::Value)
                } else {
                    [System.IO.File]::Move($tmp, $DstPath)
                }
                return
            } catch [System.IO.IOException] {
                if ($attempt -eq $maxAttempts) { throw }
                Start-Sleep -Milliseconds (50 * $attempt)
            }
        }
    } finally {
        if ([System.IO.File]::Exists($tmp)) {
            try { [System.IO.File]::Delete($tmp) } catch {}
        }
    }
}

function Write-AtomicText {
    param(
        [string]$DstPath,
        [string]$Content
    )
    $parent = [System.IO.Path]::GetDirectoryName($DstPath)
    if (-not [System.IO.Directory]::Exists($parent)) {
        [System.IO.Directory]::CreateDirectory($parent) | Out-Null
    }
    $tmp = "{0}.tmp.{1}.{2}" -f $DstPath, $PID, ([Guid]::NewGuid().ToString('N').Substring(0, 8))
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($tmp, $Content, $utf8NoBom)
    try {
        $maxAttempts = 5
        for ($attempt = 1; $attempt -le $maxAttempts; $attempt++) {
            try {
                if ([System.IO.File]::Exists($DstPath)) {
                    [System.IO.File]::Replace($tmp, $DstPath, [NullString]::Value)
                } else {
                    [System.IO.File]::Move($tmp, $DstPath)
                }
                return
            } catch [System.IO.IOException] {
                if ($attempt -eq $maxAttempts) { throw }
                Start-Sleep -Milliseconds (50 * $attempt)
            }
        }
    } finally {
        if ([System.IO.File]::Exists($tmp)) {
            try { [System.IO.File]::Delete($tmp) } catch {}
        }
    }
}

function Get-JsonProp {
    param([object]$Obj, [string]$Name, [object]$Default = $null)
    if ($null -eq $Obj) { return $Default }
    $p = $Obj.PSObject.Properties[$Name]
    if ($null -eq $p) { return $Default }
    return $p.Value
}

function Invoke-RobocopyMirror {
    param(
        [string]$SrcDir,
        [string]$DstDir
    )
    if (-not [System.IO.Directory]::Exists($DstDir)) {
        [System.IO.Directory]::CreateDirectory($DstDir) | Out-Null
    }
    $null = & robocopy.exe $SrcDir $DstDir /MIR /NFL /NDL /NJH /NJS /NC /NS /NP
    $rc = $LASTEXITCODE
    if ($rc -ge 8) {
        throw "robocopy failed ($rc) mirroring '$SrcDir' -> '$DstDir'."
    }
}

# ---------------------------------------------------------------------------
# 1. Safety Guards
# ---------------------------------------------------------------------------
Assert-SafeToken -Value $ModFolderName -ParamName 'ModFolderName'
Assert-SafeToken -Value $CetModName -ParamName 'CetModName'
Assert-SafeToken -Value $ArchivePrefix -ParamName 'ArchivePrefix'

if ([string]::IsNullOrWhiteSpace($GameDir)) {
    throw 'Missing required -GameDir parameter.'
}

$SourceFull = Normalize-FullDir $SourceDir
$GameFull   = Normalize-FullDir $GameDir

if (-not [System.IO.Directory]::Exists($SourceFull)) {
    throw "SourceDir does not exist: $SourceFull"
}
if (-not [System.IO.Directory]::Exists($GameFull)) {
    throw "GameDir does not exist: $GameFull"
}

function Get-DeploySaveDirNewestTicks {
    param([string]$DirPath)
    if ([string]::IsNullOrWhiteSpace($DirPath) -or -not [System.IO.Directory]::Exists($DirPath)) { return [long]0 }
    $newest = [long]0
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

function Invoke-DeployBrokerGuards {
    $effBroker = $BrokerRoot
    if ([string]::IsNullOrWhiteSpace($effBroker)) { $effBroker = [string]$env:CP_LOCK_BROKER_ROOT }
    if ([string]::IsNullOrWhiteSpace($effBroker)) { $effBroker = Join-Path $env:LOCALAPPDATA 'cp_broker' }
    $effBroker = Normalize-FullDir $effBroker
    $pausePath = Join-Path $effBroker 'HUMAN_PAUSE'
    if ([System.IO.File]::Exists($pausePath)) {
        [Console]::Error.WriteLine("Refusing deploy: blocked by HUMAN_PAUSE ($pausePath).")
        exit 20
    }

    $stateDir = Join-Path $effBroker 'state'
    $mgPath   = Join-Path $stateDir 'managed_game.json'
    $haPath   = Join-Path $stateDir 'human_activity.json'
    $lmePath  = Join-Path $stateDir 'last_managed_exit.json'

    $managedPid = 0
    $managedTicks = [long]0
    $hasManaged = $false
    if ([System.IO.File]::Exists($mgPath)) {
        try {
            $mg = Get-Content -LiteralPath $mgPath -Raw -Encoding UTF8 | ConvertFrom-Json
            $managedPid = [int](Get-JsonProp $mg 'pid' 0)
            $managedTicks = [long](Get-JsonProp $mg 'start_time_utc_ticks' 0)
            if ($managedPid -gt 0 -and $managedTicks -gt 0) { $hasManaged = $true }
        } catch {}
    }

    $existingHa = $null
    if ([System.IO.File]::Exists($haPath)) {
        try { $existingHa = Get-Content -LiteralPath $haPath -Raw -Encoding UTF8 | ConvertFrom-Json } catch {}
    }

    $nowUtc = [DateTime]::UtcNow
    $nowTicks = $nowUtc.Ticks
    $cooldownTicks = [long]([Math]::Max(0, $CooldownSeconds)) * 10000000L
    $graceTicks = 50000000L

    $runningGame = @(Get-Process -Name $GameProcessName -ErrorAction SilentlyContinue)
    if ($runningGame.Count -gt 0) {
        $unmProc = $null
        foreach ($p in $runningGame) {
            $pTicks = [long]0
            try { $pTicks = $p.StartTime.ToUniversalTime().ToFileTimeUtc() } catch {}
            if (-not ($hasManaged -and $p.Id -eq $managedPid -and $pTicks -eq $managedTicks)) {
                $unmProc = @{ Id = [int]$p.Id; Ticks = $pTicks }
                break
            }
        }
        if ($null -ne $unmProc) {
            $prevUntil = [long](Get-JsonProp $existingHa 'cooldown_until_utc_ticks' 0)
            $actObj = [ordered]@{
                schemaVersion                   = 1
                last_seen_unmanaged_pid         = $unmProc.Id
                last_seen_unmanaged_start_ticks = $unmProc.Ticks
                last_seen_unmanaged_utc_ticks   = $nowTicks
                last_seen_unmanaged_utc         = $nowUtc.ToString('o')
                cooldown_until_utc_ticks        = [Math]::Max($prevUntil, $nowTicks + $cooldownTicks)
                last_source                     = 'process'
            }
            try { Write-AtomicText -Path $haPath -Content ($actObj | ConvertTo-Json -Depth 4) } catch {}
        }
        [Console]::Error.WriteLine("Refusing deploy: process '$GameProcessName' is currently running (PID $($runningGame[0].Id)).")
        exit 21
    }

    $recUntil = [long](Get-JsonProp $existingHa 'cooldown_until_utc_ticks' 0)
    if ($recUntil -gt $nowTicks) {
        $remSec = [Math]::Round(($recUntil - $nowTicks) / 10000000.0, 2)
        [Console]::Error.WriteLine("Refusing deploy: post-exit human cooldown active (${remSec}s remaining).")
        exit 21
    }

    if ($cooldownTicks -gt 0) {
        $savesExplicit = -not [string]::IsNullOrWhiteSpace($SavedGamesDir)
        $effSaves = $SavedGamesDir
        if (-not $savesExplicit -and ($GameProcessName -ieq 'Cyberpunk2077') -and -not [string]::IsNullOrWhiteSpace($env:USERPROFILE)) {
            $defSaves = Join-Path (Join-Path (Join-Path $env:USERPROFILE 'Saved Games') 'CD Projekt Red') 'Cyberpunk 2077'
            if ([System.IO.Directory]::Exists($defSaves)) { $effSaves = $defSaves }
        }

        if (($savesExplicit -or ($GameProcessName -ieq 'Cyberpunk2077')) -and -not [string]::IsNullOrWhiteSpace($effSaves) -and [System.IO.Directory]::Exists($effSaves)) {
            $managedSettleTicks = [long]0
            if ([System.IO.File]::Exists($lmePath)) {
                try {
                    $lme = Get-Content -LiteralPath $lmePath -Raw -Encoding UTF8 | ConvertFrom-Json
                    $managedSettleTicks = [Math]::Max([long](Get-JsonProp $lme 'exit_utc_ticks' 0), [long](Get-JsonProp $lme 'saves_settled_utc_ticks' 0))
                } catch {}
            }

            $newestSaveTicks = [long]0
            try {
                foreach ($sd in @(Get-ChildItem -LiteralPath $effSaves -Directory -ErrorAction SilentlyContinue)) {
                    if ($sd.Name -match '^ManualSave-9\d\d$') { continue }
                    $t = Get-DeploySaveDirNewestTicks $sd.FullName
                    if ($t -gt $newestSaveTicks) { $newestSaveTicks = $t }
                }
                foreach ($gf in @(Get-ChildItem -LiteralPath $effSaves -Filter 'user.gls*' -File -ErrorAction SilentlyContinue)) {
                    $t = $gf.LastWriteTimeUtc.Ticks
                    if ($t -gt $newestSaveTicks) { $newestSaveTicks = $t }
                }
            } catch {}

            if ($newestSaveTicks -gt 0 -and ($nowTicks - $newestSaveTicks) -lt $cooldownTicks -and $newestSaveTicks -le ($nowTicks + $graceTicks)) {
                $attributable = ($managedSettleTicks -gt 0 -and $newestSaveTicks -le ($managedSettleTicks + $graceTicks))
                if (-not $attributable) {
                    $fbUntil = $newestSaveTicks + $cooldownTicks
                    if ($fbUntil -gt $nowTicks) {
                        $actObj = [ordered]@{
                            schemaVersion                   = 1
                            last_seen_unmanaged_pid         = [int](Get-JsonProp $existingHa 'last_seen_unmanaged_pid' 0)
                            last_seen_unmanaged_start_ticks = [long](Get-JsonProp $existingHa 'last_seen_unmanaged_start_ticks' 0)
                            last_seen_unmanaged_utc_ticks   = $newestSaveTicks
                            last_seen_unmanaged_utc         = (New-Object DateTime($newestSaveTicks, [DateTimeKind]::Utc)).ToString('o')
                            cooldown_until_utc_ticks        = $fbUntil
                            last_source                     = 'saved_games_mtime'
                        }
                        try { Write-AtomicText -Path $haPath -Content ($actObj | ConvertTo-Json -Depth 4) } catch {}
                        $remSec = [Math]::Round(($fbUntil - $nowTicks) / 10000000.0, 2)
                        [Console]::Error.WriteLine("Refusing deploy: post-exit human cooldown active via saved_games_mtime (${remSec}s remaining).")
                        exit 21
                    }
                }
            }
        }
    }
}

Invoke-DeployBrokerGuards

$DstScriptsParent = Join-Path (Join-Path $GameFull 'r6') 'scripts'
$DstTweaksParent  = Join-Path (Join-Path $GameFull 'r6') 'tweaks'
$DstArchiveDir    = Join-Path (Join-Path (Join-Path $GameFull 'archive') 'pc') 'mod'
$DstCetParent     = Join-Path (Join-Path (Join-Path (Join-Path (Join-Path $GameFull 'bin') 'x64') 'plugins') 'cyber_engine_tweaks') 'mods'

$DstScriptsDir = Join-Path $DstScriptsParent $ModFolderName
$DstTweaksDir  = Join-Path $DstTweaksParent $ModFolderName
$DstCetDir     = Join-Path $DstCetParent $CetModName

Assert-StrictChildDir -ParentDir $DstScriptsParent -ChildDir $DstScriptsDir -Label 'r6/scripts'
Assert-StrictChildDir -ParentDir $DstTweaksParent -ChildDir $DstTweaksDir -Label 'r6/tweaks'
Assert-StrictChildDir -ParentDir $DstCetParent -ChildDir $DstCetDir -Label 'CET mods'

$SrcScriptsDir = Join-Path (Join-Path (Join-Path $SourceFull 'r6') 'scripts') $ModFolderName
$SrcTweaksDir  = Join-Path (Join-Path (Join-Path $SourceFull 'r6') 'tweaks') $ModFolderName
$SrcArchiveDir = Join-Path (Join-Path (Join-Path $SourceFull 'archive') 'pc') 'mod'
$SrcCetDir     = Join-Path (Join-Path $SourceFull 'tools') 'cet_dev_harness'

# ---------------------------------------------------------------------------
# 2. Collect Source Payload, Expected Destinations & Deterministic Content SHA-256
# ---------------------------------------------------------------------------
$manifestLines = New-Object System.Collections.ArrayList
$expectedDestFiles = New-Object System.Collections.ArrayList
$expectedScriptsSet = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
$expectedTweaksSet  = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)

foreach ($pair in @(
    @{ Root = $SrcScriptsDir; DstRoot = $DstScriptsDir; Tag = "scripts/$ModFolderName"; RelSet = $expectedScriptsSet },
    @{ Root = $SrcTweaksDir;  DstRoot = $DstTweaksDir;  Tag = "tweaks/$ModFolderName";  RelSet = $expectedTweaksSet }
)) {
    if ([System.IO.Directory]::Exists($pair.Root)) {
        $rootPrefix = (Normalize-FullDir $pair.Root) + '\'
        $files = @(Get-ChildItem -LiteralPath $pair.Root -Recurse -File | Sort-Object FullName)
        foreach ($f in $files) {
            $relWin = $f.FullName.Substring($rootPrefix.Length)
            $rel = $relWin.Replace('\', '/')
            $h = Get-FileSha256Hex $f.FullName
            [void]$manifestLines.Add(("{0}/{1}:{2}" -f $pair.Tag, $rel, $h))
            $dstPath = Join-Path $pair.DstRoot $relWin
            [void]$pair.RelSet.Add($relWin)
            [void]$expectedDestFiles.Add(@{ Path = $dstPath; Size = $f.Length; Sha256 = $h })
        }
    }
}

$allowlistedArchives = New-Object System.Collections.ArrayList
$allowSet = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
$voicePackArchives = New-Object System.Collections.ArrayList
if ([System.IO.Directory]::Exists($SrcArchiveDir)) {
    $archCandidates = @(Get-ChildItem -LiteralPath $SrcArchiveDir -File | Sort-Object Name)
    foreach ($af in $archCandidates) {
        $isMatchingArchive = ($af.Name -like ($ArchivePrefix + '*.archive'))
        $isMatchingXl      = ($af.Name -like ($ArchivePrefix + '*.xl'))
        if ($isMatchingArchive -or $isMatchingXl) {
            if ($af.Name -like ($ArchivePrefix + '_Voices_*.archive')) {
                [void]$voicePackArchives.Add($af.Name)
            }
            [void]$allowlistedArchives.Add($af)
            [void]$allowSet.Add($af.Name)
            $h = Get-FileSha256Hex $af.FullName
            [void]$manifestLines.Add(("archive/{0}:{1}" -f $af.Name.ToLowerInvariant(), $h))
            [void]$expectedDestFiles.Add(@{ Path = (Join-Path $DstArchiveDir $af.Name); Size = $af.Length; Sha256 = $h })
        }
    }
}
if ($voicePackArchives.Count -gt 1) {
    throw "Refusing deploy: multiple competing voice packs found in '$SrcArchiveDir': $($voicePackArchives -join ', '). Keep only one ${ArchivePrefix}_Voices_*.archive in archive/pc/mod/."
}

$cetFilesToCopy = New-Object System.Collections.ArrayList
if ([System.IO.Directory]::Exists($SrcCetDir)) {
    foreach ($cfName in @('init.lua', 'scenarios.lua')) {
        $cfPath = Join-Path $SrcCetDir $cfName
        if ([System.IO.File]::Exists($cfPath)) {
            [void]$cetFilesToCopy.Add($cfPath)
            $cfInfo = Get-Item -LiteralPath $cfPath
            $h = Get-FileSha256Hex $cfPath
            [void]$manifestLines.Add(("cet/{0}:{1}" -f $cfName, $h))
            [void]$expectedDestFiles.Add(@{ Path = (Join-Path $DstCetDir $cfName); Size = $cfInfo.Length; Sha256 = $h })
        }
    }
}

$manifestArray = @($manifestLines)
[Array]::Sort($manifestArray, [StringComparer]::Ordinal)
$contentHash = Get-StringSha256Hex ($manifestArray -join "`n")

$markerPath = Join-Path $GameFull (".cp_deployed_marker_{0}.json" -f $ModFolderName)
if (-not $Force -and [System.IO.File]::Exists($markerPath)) {
    try {
        $existingMarker = Get-Content -LiteralPath $markerPath -Raw -Encoding UTF8 | ConvertFrom-Json
        $prevHash = [string](Get-JsonProp $existingMarker 'content_sha256' '')
        $prevMod  = [string](Get-JsonProp $existingMarker 'mod_folder_name' '')
        if ($prevHash.Equals($contentHash, [StringComparison]::OrdinalIgnoreCase) -and $prevMod.Equals($ModFolderName, [StringComparison]::OrdinalIgnoreCase)) {
            $allDestValid = $true
            foreach ($exp in $expectedDestFiles) {
                if (-not [System.IO.File]::Exists($exp.Path)) {
                    $allDestValid = $false
                    break
                }
                $dstItem = Get-Item -LiteralPath $exp.Path
                if ($dstItem.Length -ne $exp.Size) {
                    $allDestValid = $false
                    break
                }
                if (-not (Get-FileSha256Hex $exp.Path).Equals($exp.Sha256, [StringComparison]::OrdinalIgnoreCase)) {
                    $allDestValid = $false
                    break
                }
            }
            if ($allDestValid -and [System.IO.Directory]::Exists($DstScriptsDir)) {
                $dstScriptsPrefix = (Normalize-FullDir $DstScriptsDir) + '\'
                foreach ($df in @(Get-ChildItem -LiteralPath $DstScriptsDir -Recurse -File -ErrorAction SilentlyContinue)) {
                    $relWin = $df.FullName.Substring($dstScriptsPrefix.Length)
                    if (-not $expectedScriptsSet.Contains($relWin)) {
                        $allDestValid = $false
                        break
                    }
                }
            }
            if ($allDestValid -and [System.IO.Directory]::Exists($DstTweaksDir)) {
                $dstTweaksPrefix = (Normalize-FullDir $DstTweaksDir) + '\'
                foreach ($df in @(Get-ChildItem -LiteralPath $DstTweaksDir -Recurse -File -ErrorAction SilentlyContinue)) {
                    $relWin = $df.FullName.Substring($dstTweaksPrefix.Length)
                    if (-not $expectedTweaksSet.Contains($relWin)) {
                        $allDestValid = $false
                        break
                    }
                }
            }
            if ($allDestValid -and [System.IO.Directory]::Exists($DstArchiveDir)) {
                foreach ($pat in @(($ArchivePrefix + '*.archive'), ($ArchivePrefix + '*.xl'))) {
                    foreach ($ef in @(Get-ChildItem -LiteralPath $DstArchiveDir -Filter $pat -File -ErrorAction SilentlyContinue)) {
                        if (-not $allowSet.Contains($ef.Name)) {
                            $allDestValid = $false
                            break
                        }
                    }
                    if (-not $allDestValid) { break }
                }
            }
            if ($allDestValid) {
                Write-Output "DEPLOY_SKIPPED content_sha256=$contentHash copies=0"
                exit 0
            }
        }
    } catch {}
}

if ($DryRun) {
    Write-Output "DEPLOY_DRYRUN content_sha256=$contentHash archives=$($allowlistedArchives.Count) cet_files=$($cetFilesToCopy.Count)"
    exit 0
}

# Delete any stale marker BEFORE mutating <GameDir> so an interrupted deploy never leaves a valid marker
if ([System.IO.File]::Exists($markerPath)) {
    [System.IO.File]::Delete($markerPath)
}

# ---------------------------------------------------------------------------
# 3. Mirror Scripts & Tweaks
# ---------------------------------------------------------------------------
$copiedCount = 0
if ([System.IO.Directory]::Exists($SrcScriptsDir)) {
    Invoke-RobocopyMirror -SrcDir $SrcScriptsDir -DstDir $DstScriptsDir
    $copiedCount++
}
if ([System.IO.Directory]::Exists($SrcTweaksDir)) {
    Invoke-RobocopyMirror -SrcDir $SrcTweaksDir -DstDir $DstTweaksDir
    $copiedCount++
}

# ---------------------------------------------------------------------------
# 4. Sync Allowlisted Archives & .xl (SHA-256 skip + stale cleanup)
# ---------------------------------------------------------------------------
if (-not [System.IO.Directory]::Exists($DstArchiveDir)) {
    [System.IO.Directory]::CreateDirectory($DstArchiveDir) | Out-Null
}

foreach ($af in $allowlistedArchives) {
    $dstFile = Join-Path $DstArchiveDir $af.Name
    $needsCopy = $true
    if ([System.IO.File]::Exists($dstFile)) {
        $srcH = Get-FileSha256Hex $af.FullName
        $dstH = Get-FileSha256Hex $dstFile
        if ($srcH.Equals($dstH, [StringComparison]::OrdinalIgnoreCase)) {
            $needsCopy = $false
        }
    }
    if ($needsCopy) {
        Write-AtomicFileCopy -SrcPath $af.FullName -DstPath $dstFile
        $copiedCount++
    }
}

# Remove stale <ArchivePrefix>*.archive and <ArchivePrefix>*.xl not in allowlist (other mods untouched)
foreach ($stalePat in @(($ArchivePrefix + '*.archive'), ($ArchivePrefix + '*.xl'))) {
    $existingStale = @(Get-ChildItem -LiteralPath $DstArchiveDir -Filter $stalePat -File -ErrorAction SilentlyContinue)
    foreach ($ef in $existingStale) {
        if (-not $allowSet.Contains($ef.Name)) {
            [System.IO.File]::Delete($ef.FullName)
        }
    }
}

# ---------------------------------------------------------------------------
# 5. Copy ONLY init.lua & scenarios.lua into CET Mod Dir (preserve state)
# ---------------------------------------------------------------------------
if ($cetFilesToCopy.Count -gt 0) {
    if (-not [System.IO.Directory]::Exists($DstCetDir)) {
        [System.IO.Directory]::CreateDirectory($DstCetDir) | Out-Null
    }
    foreach ($cfPath in $cetFilesToCopy) {
        $cfName = [System.IO.Path]::GetFileName($cfPath)
        $dstCetFile = Join-Path $DstCetDir $cfName
        $needsCopy = $true
        if ([System.IO.File]::Exists($dstCetFile)) {
            if ((Get-FileSha256Hex $cfPath).Equals((Get-FileSha256Hex $dstCetFile), [StringComparison]::OrdinalIgnoreCase)) {
                $needsCopy = $false
            }
        }
        if ($needsCopy) {
            Write-AtomicFileCopy -SrcPath $cfPath -DstPath $dstCetFile
            $copiedCount++
        }
    }
}

# ---------------------------------------------------------------------------
# 6. Write Atomic Per-Mod Marker
# ---------------------------------------------------------------------------
$markerObj = [ordered]@{
    source_path     = $SourceFull
    mod_folder_name = $ModFolderName
    archive_prefix  = $ArchivePrefix
    cet_mod_name    = $CetModName
    content_sha256  = $contentHash
    deployed_utc    = [DateTime]::UtcNow.ToString('o')
}
Write-AtomicText -DstPath $markerPath -Content ($markerObj | ConvertTo-Json -Depth 4)
Write-Output "DEPLOY_OK content_sha256=$contentHash copies=$copiedCount"
exit 0
