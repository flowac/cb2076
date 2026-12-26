param(
    [string]$OutArchiveDir = ""
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$WkitCli = Join-Path $RepoRoot "tools\WolvenKit.Console\WolvenKit.CLI.exe"
$SourceOnscreens = Join-Path $RepoRoot "source\archive\edgerunners2076\localization\en-us\onscreens.json"
$XlManifest = Join-Path $RepoRoot "archive\pc\mod\edgerunners2076.xl"

if ([string]::IsNullOrWhiteSpace($OutArchiveDir)) {
    $OutArchiveDir = Join-Path $RepoRoot "archive\pc\mod"
}
$OutArchivePath = Join-Path $OutArchiveDir "Edgerunners2076_Loc.archive"
$WorkDir = Join-Path $env:TEMP ("cb2076_loc_build_{0}_{1}" -f $PID, [guid]::NewGuid().ToString("N").Substring(0, 8))

if (-not (Test-Path -LiteralPath $WkitCli)) {
    throw "Missing WolvenKit.CLI.exe at '$WkitCli'."
}
if (-not (Test-Path -LiteralPath $SourceOnscreens)) {
    throw "Missing source localization JSON at '$SourceOnscreens'."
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
    Write-Host "=== Building ArchiveXL Localization Pack: Edgerunners2076_Loc.archive ==="

    $srcObj = Get-Content -LiteralPath $SourceOnscreens -Raw -Encoding UTF8 | ConvertFrom-Json
    $srcEntries = @()
    if ($null -ne $srcObj.Data.RootChunk.root.PSObject.Properties["Data"] -and $null -ne $srcObj.Data.RootChunk.root.Data) {
        $srcEntries = @($srcObj.Data.RootChunk.root.Data.entries)
    } else {
        $srcEntries = @($srcObj.Data.RootChunk.root.entries)
    }
    if ($srcEntries.Count -lt 1) {
        throw "Source onscreens.json has zero localization entries."
    }
    Write-Host "[1/4] Validated source onscreens.json ($($srcEntries.Count) entries)."

    if (Test-Path -LiteralPath $WorkDir) {
        Remove-Item -LiteralPath $WorkDir -Recurse -Force
    }
    $InDir = Join-Path $WorkDir "in"
    $StageRoot = Join-Path $WorkDir "Edgerunners2076_Loc"
    $StageLocDir = Join-Path $StageRoot "edgerunners2076\localization\en-us"
    $VerifyDir = Join-Path $WorkDir "verify"
    New-Item -ItemType Directory -Path $InDir, $StageLocDir, $VerifyDir -Force | Out-Null

    # Emit exact WolvenKit 10.x CR2W JsonResource DTO (WKitJsonVersion 0.0.9, HandleId "0", string primaryKey "0")
    $wkitEntries = New-Object System.Collections.ArrayList
    foreach ($e in $srcEntries) {
        $wkitEntries.Add([ordered]@{
            '$type' = "localizationPersistenceOnScreenEntry"
            femaleVariant = [string]$e.femaleVariant
            maleVariant = [string]$e.maleVariant
            primaryKey = [string]$e.primaryKey
            secondaryKey = [string]$e.secondaryKey
        }) | Out-Null
    }
    $wkitDto = [ordered]@{
        Header = [ordered]@{
            WKitJsonVersion = "0.0.9"
            GameVersion = 2500
            DataType = "CR2W"
        }
        Data = [ordered]@{
            Version = 195
            BuildVersion = 0
            RootChunk = [ordered]@{
                '$type' = "JsonResource"
                cookingPlatform = "PLATFORM_PC"
                root = [ordered]@{
                    HandleId = "0"
                    Data = [ordered]@{
                        '$type' = "localizationPersistenceOnScreenEntries"
                        entries = @($wkitEntries)
                    }
                }
            }
        }
    }

    # Write as onscreens.json.json so WolvenKit CLI strips outer .json -> cooked binary CR2W onscreens.json
    $inJsonJson = Join-Path $InDir "onscreens.json.json"
    $dtoText = $wkitDto | ConvertTo-Json -Depth 20
    [System.IO.File]::WriteAllText($inJsonJson, $dtoText, (New-Object System.Text.UTF8Encoding($false)))

    Write-Host "[2/4] Cooking CR2W JsonResource via WolvenKit CLI..."
    $deserOut = Invoke-Wkit -Arguments @("convert", "deserialize", $inJsonJson, "-o", $StageLocDir)
    if ($deserOut -match "\[\s*\d+:\s*Error") {
        throw "WolvenKit CLI convert deserialize reported an error:`n$deserOut"
    }

    $cookedPath = Join-Path $StageLocDir "onscreens.json"
    if (-not (Test-Path -LiteralPath $cookedPath)) {
        throw "Cooked CR2W file not found at '$cookedPath'."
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

    # Verify zero loose .json files inside archive/pc/mod/
    $looseJsons = @(Get-ChildItem -LiteralPath $OutArchiveDir -Filter "*.json" -File -ErrorAction SilentlyContinue)
    if ($looseJsons.Count -gt 0) {
        throw "Unexpected loose .json file(s) in '$OutArchiveDir': $($looseJsons.Name -join ', ')"
    }

    Write-Host "[4/4] Running archiveinfo + extract & CR2W round-trip verification..."
    $infoOut = Invoke-Wkit -Arguments @("archiveinfo", "-l", $OutArchivePath)
    $expectedDepotPath = "edgerunners2076\localization\en-us\onscreens.json"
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
        throw "Extracted localization CR2W not found at '$extractedPath'."
    }
    Invoke-Wkit -Arguments @("convert", "serialize", $extractedPath, "-o", $rtDir) | Out-Null

    $rtJsonPath = Join-Path $rtDir "onscreens.json.json"
    if (-not (Test-Path -LiteralPath $rtJsonPath)) {
        throw "Round-trip serialized JSON not found at '$rtJsonPath'."
    }
    $rtObj = Get-Content -LiteralPath $rtJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $rtEntries = @($rtObj.Data.RootChunk.root.Data.entries)
    if ($rtEntries.Count -ne $srcEntries.Count) {
        throw "Round-trip entry count mismatch ($($rtEntries.Count) vs $($srcEntries.Count))."
    }

    $archSize = (Get-Item -LiteralPath $OutArchivePath).Length
    Write-Host "SUCCESS: Built & verified '$OutArchivePath' ($archSize bytes, $($rtEntries.Count) localization entries, depot='$expectedDepotPath')." -ForegroundColor Green
} finally {
    if (Test-Path -LiteralPath $WorkDir) {
        Remove-Item -LiteralPath $WorkDir -Recurse -Force -ErrorAction SilentlyContinue
    }
    $env:DOTNET_ROOT = $prevDotnetRoot
}
