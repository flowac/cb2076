param(
    [string]$OutArchiveDir = ""
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$WkitCli = Join-Path $RepoRoot "tools\WolvenKit.Console\WolvenKit.CLI.exe"
$SourceJournal = Join-Path $RepoRoot "source\archive\edgerunners2076\journal\edgerunners2076.journal.json"
$XlManifest = Join-Path $RepoRoot "archive\pc\mod\edgerunners2076.xl"

if ([string]::IsNullOrWhiteSpace($OutArchiveDir)) {
    $OutArchiveDir = Join-Path $RepoRoot "archive\pc\mod"
}
$OutArchivePath = Join-Path $OutArchiveDir "Edgerunners2076_Journal.archive"
$WorkDir = Join-Path $env:TEMP "cb2076_journal_build"

if (-not (Test-Path -LiteralPath $WkitCli)) {
    throw "Missing WolvenKit.CLI.exe at '$WkitCli'."
}
if (-not (Test-Path -LiteralPath $SourceJournal)) {
    throw "Missing source journal JSON at '$SourceJournal'."
}
if (-not (Test-Path -LiteralPath $XlManifest)) {
    throw "Missing ArchiveXL manifest at '$XlManifest'."
}

$localDotnet = Join-Path $env:LOCALAPPDATA "Microsoft\dotnet"
$prevDotnetRoot = $env:DOTNET_ROOT
if ([string]::IsNullOrWhiteSpace($env:DOTNET_ROOT) -and (Test-Path -LiteralPath $localDotnet)) {
    $env:DOTNET_ROOT = $localDotnet
}

function Invoke-Wkit {
    param([string[]]$Arguments)
    $prevEap = $ErrorActionPreference
    try {
        $ErrorActionPreference = "Continue"
        $out = & $WkitCli @Arguments 2>&1 | Out-String
        $code = $LASTEXITCODE
        if ($code -ne 0) {
            throw "WolvenKit.CLI.exe ($($Arguments -join ' ')) failed with exit $code`:`n$out"
        }
        return $out
    } finally {
        $ErrorActionPreference = $prevEap
    }
}

try {
    Write-Host "=== Building ArchiveXL Journal Pack: Edgerunners2076_Journal.archive ==="

    $srcObj = Get-Content -LiteralPath $SourceJournal -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($srcObj.Data.RootChunk.'$type' -ne "gameJournalResource") {
        throw "Source journal JSON RootChunk.`$type must be 'gameJournalResource'."
    }
    $questNode = $srcObj.Data.RootChunk.entry.Data.entries[0].Data.entries[0].Data.entries[0].Data
    if ($questNode.id -ne "edgerunners_2076") {
        throw "Expected quest id 'edgerunners_2076', found '$($questNode.id)'."
    }
    $phaseNode = $questNode.entries[1].Data
    $srcObjCount = @($phaseNode.entries).Count
    if ($srcObjCount -ne 6) {
        throw "Expected 6 quest objectives under '$($phaseNode.id)', found $srcObjCount."
    }
    Write-Host "[1/4] Validated source edgerunners2076.journal.json (quest='$($questNode.id)', phase='$($phaseNode.id)', $srcObjCount objectives)."

    if (Test-Path -LiteralPath $WorkDir) {
        Remove-Item -LiteralPath $WorkDir -Recurse -Force
    }
    $InDir = Join-Path $WorkDir "in"
    $StageRoot = Join-Path $WorkDir "Edgerunners2076_Journal"
    $StageJournalDir = Join-Path $StageRoot "edgerunners2076\journal"
    $VerifyDir = Join-Path $WorkDir "verify"
    New-Item -ItemType Directory -Path $InDir, $StageJournalDir, $VerifyDir -Force | Out-Null

    # Copy source CR2W JSON into temp input as edgerunners2076.journal.json -> cooked binary edgerunners2076.journal
    $inJournalJson = Join-Path $InDir "edgerunners2076.journal.json"
    Copy-Item -LiteralPath $SourceJournal -Destination $inJournalJson -Force

    Write-Host "[2/4] Cooking CR2W gameJournalResource via WolvenKit CLI..."
    $deserOut = Invoke-Wkit -Arguments @("convert", "deserialize", $inJournalJson, "-o", $StageJournalDir)
    if ($deserOut -match "\[\s*\d+:\s*Error") {
        throw "WolvenKit CLI convert deserialize reported an error:`n$deserOut"
    }

    $cookedPath = Join-Path $StageJournalDir "edgerunners2076.journal"
    if (-not (Test-Path -LiteralPath $cookedPath)) {
        throw "Cooked CR2W journal file not found at '$cookedPath'."
    }
    $cookedBytes = (Get-Item -LiteralPath $cookedPath).Length
    Write-Host "      Cooked '$cookedPath' ($cookedBytes bytes)."

    if (-not (Test-Path -LiteralPath $OutArchiveDir)) {
        New-Item -ItemType Directory -Path $OutArchiveDir -Force | Out-Null
    }
    if (Test-Path -LiteralPath $OutArchivePath) {
        Remove-Item -LiteralPath $OutArchivePath -Force
    }

    Write-Host "[3/4] Packing archive into '$OutArchivePath'..."
    Invoke-Wkit -Arguments @("pack", $StageRoot, "-o", $OutArchiveDir) | Out-Null
    if (-not (Test-Path -LiteralPath $OutArchivePath)) {
        throw "Expected packed archive not found at '$OutArchivePath'."
    }

    $looseJsons = @(Get-ChildItem -LiteralPath $OutArchiveDir -Filter "*.json" -File -ErrorAction SilentlyContinue)
    if ($looseJsons.Count -gt 0) {
        throw "Unexpected loose .json file(s) in '$OutArchiveDir': $($looseJsons.Name -join ', ')"
    }

    Write-Host "[4/4] Running archiveinfo + extract & CR2W round-trip verification..."
    $infoOut = Invoke-Wkit -Arguments @("archiveinfo", "-l", $OutArchivePath)
    $expectedDepotPath = "edgerunners2076\journal\edgerunners2076.journal"
    if ($infoOut -notmatch [regex]::Escape($expectedDepotPath)) {
        throw "archiveinfo -l did not list expected depot path '$expectedDepotPath':`n$infoOut"
    }

    $xlRaw = Get-Content -LiteralPath $XlManifest -Raw -Encoding UTF8
    if ($xlRaw -notmatch [regex]::Escape($expectedDepotPath)) {
        throw "edgerunners2076.xl does not reference '$expectedDepotPath'."
    }

    $unbundleDir = Join-Path $VerifyDir "unbundled"
    $rtDir = Join-Path $VerifyDir "roundtrip"
    New-Item -ItemType Directory -Path $unbundleDir, $rtDir -Force | Out-Null
    Invoke-Wkit -Arguments @("unbundle", $OutArchivePath, "-o", $unbundleDir) | Out-Null

    $extractedPath = Join-Path $unbundleDir $expectedDepotPath
    if (-not (Test-Path -LiteralPath $extractedPath)) {
        throw "Extracted journal CR2W not found at '$extractedPath'."
    }
    Invoke-Wkit -Arguments @("convert", "serialize", $extractedPath, "-o", $rtDir) | Out-Null

    $rtJsonPath = Join-Path $rtDir "edgerunners2076.journal.json"
    if (-not (Test-Path -LiteralPath $rtJsonPath)) {
        throw "Round-trip serialized journal JSON not found at '$rtJsonPath'."
    }
    $rtObj = Get-Content -LiteralPath $rtJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $rtQuest = $rtObj.Data.RootChunk.entry.Data.entries[0].Data.entries[0].Data.entries[0].Data
    $rtObjectives = @($rtQuest.entries[1].Data.entries)
    if ($rtQuest.id -ne "edgerunners_2076" -or $rtObjectives.Count -ne $srcObjCount) {
        throw "Round-trip journal mismatch (quest='$($rtQuest.id)', objectives=$($rtObjectives.Count) vs $srcObjCount)."
    }
    $gpsPins = 0
    foreach ($objEntry in $rtObjectives) {
        $pins = @($objEntry.Data.entries)
        if ($pins.Count -lt 1 -or $pins[0].Data.'$type' -ne "gameJournalQuestMapPin" -or $pins[0].Data.enableGPS -ne 1) {
            throw "Round-trip objective '$($objEntry.Data.id)' missing gameJournalQuestMapPin with enableGPS=1."
        }
        $off = $pins[0].Data.offset
        if ([math]::Abs([double]$off.X) -lt 1.0 -and [math]::Abs([double]$off.Y) -lt 1.0) {
            throw "Round-trip objective '$($objEntry.Data.id)' GPS mappin has zero offset."
        }
        $gpsPins++
    }

    $archSize = (Get-Item -LiteralPath $OutArchivePath).Length
    Write-Host "SUCCESS: Built & verified '$OutArchivePath' ($archSize bytes, quest='$($rtQuest.id)', $($rtObjectives.Count) objectives, $gpsPins GPS mappins, depot='$expectedDepotPath')." -ForegroundColor Green
} finally {
    $env:DOTNET_ROOT = $prevDotnetRoot
}
