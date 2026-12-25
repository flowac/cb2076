param(
    [string]$SourceDir = "",
    [string]$RepoDir = "",
    [string]$GitExe = "",
    [string]$CommitMessage = ""
)

$ErrorActionPreference = "Stop"

if ([string]::IsNullOrWhiteSpace($SourceDir)) {
    $SourceDir = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
}
if ([string]::IsNullOrWhiteSpace($RepoDir)) {
    $RepoDir = Join-Path (Split-Path -Parent $SourceDir) "cb2076-master"
}
if ([string]::IsNullOrWhiteSpace($GitExe)) {
    $gitCmd = Get-Command git -ErrorAction SilentlyContinue
    if ($gitCmd) {
        $GitExe = $gitCmd.Source
    } elseif (Test-Path -LiteralPath (Join-Path $env:ProgramFiles "Git\cmd\git.exe")) {
        $GitExe = Join-Path $env:ProgramFiles "Git\cmd\git.exe"
    }
}
if ([string]::IsNullOrWhiteSpace($GitExe) -or -not (Test-Path -LiteralPath $GitExe)) {
    throw "git.exe not found in PATH or Program Files."
}
if (-not (Test-Path -LiteralPath $SourceDir)) { throw "SourceDir not found: $SourceDir" }
if (-not (Test-Path -LiteralPath (Join-Path $RepoDir ".git"))) { throw "RepoDir is not a git repo: $RepoDir" }

function Sync-Folder {
    param([string]$RelPath)
    $src = Join-Path $SourceDir $RelPath
    $dst = Join-Path $RepoDir $RelPath
    if (-not (Test-Path -LiteralPath $src)) { return }
    New-Item -ItemType Directory -Path $dst -Force | Out-Null
    & robocopy $src $dst /MIR /R:2 /W:1 /NFL /NDL /NJH /NJS /NP /XF "*.zip" "*.log" "*.tmp" "*.bak" "edgerunners2076_v_preset_dump.txt" "Edgerunners2076_Audio.archive" "Edgerunners2076_Voices_Chatterbox.archive" "gitl_*.json" "live_debug.txt" | Out-Null
    if ($LASTEXITCODE -ge 8) {
        throw "robocopy failed for '$RelPath' with exit code $LASTEXITCODE"
    }
}

# Sync clean mod source, docs, localization, built archives, audio assets, and CET harness (never WolvenKit binaries or zips).
foreach ($dir in @("docs", "r6", "source", "archive", "assets", "tools\cet_dev_harness")) {
    Sync-Folder -RelPath $dir
}

# Sync root mod files (preserves LICENSE and .gitignore in RepoDir).
foreach ($file in @("README.md", "design.txt")) {
    $srcFile = Join-Path $SourceDir $file
    if (Test-Path -LiteralPath $srcFile) {
        Copy-Item -LiteralPath $srcFile -Destination (Join-Path $RepoDir $file) -Force
    }
}

# Remove legacy root nocop55n1_b5.mp3 now that it lives under assets/
$legacyRootMp3 = Join-Path $RepoDir "nocop55n1_b5.mp3"
if (Test-Path -LiteralPath $legacyRootMp3 -PathType Leaf) {
    Remove-Item -LiteralPath $legacyRootMp3 -Force
}

# Sync PowerShell tooling scripts under tools/ without touching WolvenKit directories.
$dstTools = Join-Path $RepoDir "tools"
New-Item -ItemType Directory -Path $dstTools -Force | Out-Null
Get-ChildItem -LiteralPath (Join-Path $SourceDir "tools") -Filter "*.ps1" -File | ForEach-Object {
    Copy-Item -LiteralPath $_.FullName -Destination (Join-Path $dstTools $_.Name) -Force
}

Push-Location -LiteralPath $RepoDir
try {
    if (-not (& $GitExe config user.name) -or -not (& $GitExe config user.email)) {
        throw "Git user.name and user.email must be configured locally or globally before running backup_to_github.ps1."
    }

    & $GitExe add -A
    $status = & $GitExe status --porcelain
    if (-not $status) {
        Write-Output "[Backup] No changes to back up."
        exit 0
    }

    if ([string]::IsNullOrWhiteSpace($CommitMessage)) {
        $CommitMessage = "Backup: $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
    }

    & $GitExe commit -m $CommitMessage
    if ($LASTEXITCODE -ne 0) { throw "git commit failed ($LASTEXITCODE)." }

    & $GitExe push origin master
    if ($LASTEXITCODE -ne 0) { throw "git push origin master failed ($LASTEXITCODE)." }

    $head = & $GitExe rev-parse --short HEAD
    Write-Output "[Backup] Pushed commit $head to origin/master ($($status.Count) paths changed)."
} finally {
    Pop-Location
}
