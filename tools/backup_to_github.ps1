param(
    [string]$SourceDir = ".",
    [string]$RepoDir = "..\cb2076-master",
    [string]$GitExe = "C:\Program Files\Git\cmd\git.exe",
    [string]$CommitMessage = ""
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path -LiteralPath $GitExe)) {
    $gitCmd = Get-Command git -ErrorAction SilentlyContinue
    if ($gitCmd) { $GitExe = $gitCmd.Source } else { throw "git.exe not found at '$GitExe' or in PATH." }
}
if (-not (Test-Path -LiteralPath $SourceDir)) { throw "SourceDir not found: $SourceDir" }
if (-not (Test-Path -LiteralPath (Join-Path $RepoDir ".git"))) { throw "RepoDir is not a git repo: $RepoDir" }

function Sync-Folder {
    param([string]$RelPath)
    $src = Join-Path $SourceDir $RelPath
    $dst = Join-Path $RepoDir $RelPath
    if (-not (Test-Path -LiteralPath $src)) { return }
    New-Item -ItemType Directory -Path $dst -Force | Out-Null
    & robocopy $src $dst /MIR /R:2 /W:1 /NFL /NDL /NJH /NJS /NP /XF "*.zip" "*.log" "*.tmp" "*.bak" "edgerunners2076_v_preset_dump.txt" "Edgerunners2076_Audio.archive" | Out-Null
    if ($LASTEXITCODE -ge 8) {
        throw "robocopy failed for '$RelPath' with exit code $LASTEXITCODE"
    }
}

# Sync clean mod source, docs, localization, built archives, and CET harness (never WolvenKit binaries or zips).
foreach ($dir in @("docs", "r6", "source", "archive", "tools\cet_dev_harness")) {
    Sync-Folder -RelPath $dir
}

# Sync root mod files (preserves LICENSE and .gitignore in RepoDir).
foreach ($file in @("README.md", "design.txt", "nocop55n1_b5.mp3")) {
    $srcFile = Join-Path $SourceDir $file
    if (Test-Path -LiteralPath $srcFile) {
        Copy-Item -LiteralPath $srcFile -Destination (Join-Path $RepoDir $file) -Force
    }
}

# Sync PowerShell tooling scripts under tools/ without touching WolvenKit directories.
$dstTools = Join-Path $RepoDir "tools"
New-Item -ItemType Directory -Path $dstTools -Force | Out-Null
Get-ChildItem -LiteralPath (Join-Path $SourceDir "tools") -Filter "*.ps1" -File | ForEach-Object {
    Copy-Item -LiteralPath $_.FullName -Destination (Join-Path $dstTools $_.Name) -Force
}

Push-Location -LiteralPath $RepoDir
try {
    if (-not (& $GitExe config user.name)) { & $GitExe config user.name "Alan" }
    if (-not (& $GitExe config user.email)) { & $GitExe config user.email "6239170+flowac@users.noreply.github.com" }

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
