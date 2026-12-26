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
    [string]$SourceDir = (Split-Path -Parent $PSScriptRoot),

    [Parameter(Mandatory = $true)]
    [string]$GameDir,

    [string]$ModFolderName = 'Edgerunners2076',
    [string]$CetModName = 'Edgerunners2076Dev',
    [string]$ArchivePrefix = '',
    [string]$GameProcessName = 'Cyberpunk2077',
    [switch]$Force,
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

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

$SourceFull = Normalize-FullDir $SourceDir
$GameFull   = Normalize-FullDir $GameDir

if (-not [System.IO.Directory]::Exists($SourceFull)) {
    throw "SourceDir does not exist: $SourceFull"
}
if (-not [System.IO.Directory]::Exists($GameFull)) {
    throw "GameDir does not exist: $GameFull"
}

$runningGame = @(Get-Process -Name $GameProcessName -ErrorAction SilentlyContinue)
if ($runningGame.Count -gt 0) {
    [Console]::Error.WriteLine("Refusing deploy: process '$GameProcessName' is currently running (PID $($runningGame[0].Id)).")
    exit 21
}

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
