param(
    [string]$GameDir = "",
    [string]$OutArchiveDir = ""
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$WkitCli = Join-Path $RepoRoot "tools\WolvenKit.Console\WolvenKit.CLI.exe"

if ([string]::IsNullOrWhiteSpace($OutArchiveDir)) {
    $OutArchiveDir = Join-Path $RepoRoot "archive\pc\mod"
}
$OutArchivePath = Join-Path $OutArchiveDir "Edgerunners2076_WorldCleanup.archive"
$WorkDir = Join-Path $env:TEMP ("cb2076_world_cleanup_build_{0}_{1}" -f $PID, [guid]::NewGuid().ToString("N").Substring(0, 8))

if (-not (Test-Path -LiteralPath $WkitCli)) {
    throw "Missing WolvenKit.CLI.exe at '$WkitCli'."
}

function Test-ValidGameDir {
    param([string]$Candidate)
    if ([string]::IsNullOrWhiteSpace($Candidate)) { return $false }
    if (-not (Test-Path -LiteralPath $Candidate -PathType Container)) { return $false }
    $contentDir = Join-Path $Candidate "archive\pc\content"
    return (Test-Path -LiteralPath $contentDir -PathType Container)
}

function Resolve-Cp2077GameDir {
    param([string]$ExplicitDir)

    $candidates = New-Object System.Collections.Generic.List[string]
    if (-not [string]::IsNullOrWhiteSpace($ExplicitDir)) {
        if (Test-ValidGameDir $ExplicitDir) {
            return (Resolve-Path -LiteralPath $ExplicitDir).Path
        }
        throw "Provided -GameDir does not contain archive\pc\content: '$ExplicitDir'."
    }

    foreach ($envVal in @($env:CP2077_DIR, $env:CYBERPUNK2077_DIR)) {
        if (-not [string]::IsNullOrWhiteSpace($envVal)) {
            $candidates.Add($envVal)
        }
    }

    $regChecks = @(
        @{ Path = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Steam App 1091500"; Name = "InstallLocation" },
        @{ Path = "HKLM:\SOFTWARE\WOW6432Node\GOG.com\Games\1423049311"; Name = "path" }
    )
    foreach ($rc in $regChecks) {
        try {
            if (Test-Path -LiteralPath $rc.Path) {
                $props = Get-ItemProperty -LiteralPath $rc.Path -ErrorAction SilentlyContinue
                if ($null -ne $props -and $null -ne $props.PSObject.Properties[$rc.Name]) {
                    $val = [string]$props.($rc.Name)
                    if (-not [string]::IsNullOrWhiteSpace($val)) {
                        $candidates.Add($val)
                    }
                }
            }
        } catch {
            # Ignore inaccessible registry keys
        }
    }

    $pf86 = ${env:ProgramFiles(x86)}
    $pf64 = $env:ProgramFiles
    if (-not [string]::IsNullOrWhiteSpace($pf86)) {
        $candidates.Add((Join-Path $pf86 "Steam\steamapps\common\Cyberpunk 2077"))
        $candidates.Add((Join-Path $pf86 "GOG Galaxy\Games\Cyberpunk 2077"))
    }
    if (-not [string]::IsNullOrWhiteSpace($pf64)) {
        $candidates.Add((Join-Path $pf64 "Steam\steamapps\common\Cyberpunk 2077"))
        $candidates.Add((Join-Path $pf64 "GOG Galaxy\Games\Cyberpunk 2077"))
        $candidates.Add((Join-Path $pf64 "Epic Games\Cyberpunk2077"))
    }

    foreach ($cand in ($candidates | Select-Object -Unique)) {
        if (Test-ValidGameDir $cand) {
            return (Resolve-Path -LiteralPath $cand).Path
        }
    }

    throw "Unable to locate Cyberpunk 2077 installation with archive\pc\content. Pass -GameDir or set CP2077_DIR."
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

$MeshDepots = @(
    "base\environment\decoration\unique\edgerunners_columbarium_holograms\edgerunners_columbarium_holograms_julio.mesh",
    "base\environment\decoration\unique\edgerunners_columbarium_holograms\edgerunners_columbarium_holograms_kiwi.mesh",
    "base\environment\decoration\unique\edgerunners_columbarium_holograms\edgerunners_columbarium_hologram_rebecca.mesh",
    "base\environment\decoration\unique\edgerunners_columbarium_holograms\edgerunners_columbarium_holograms_gloria.mesh",
    "base\environment\decoration\unique\edgerunners_columbarium_holograms\edgerunners_columbarium_holograms_david.mesh",
    "base\environment\decoration\unique\edgerunners_columbarium_holograms\edgerunners_columbarium_holograms_edgerunners.mesh",
    "base\environment\decoration\unique\edgerunners_columbarium_holograms\edgerunners_columbarium_holograms_valieva.mesh"
)

try {
    $ResolvedGameDir = Resolve-Cp2077GameDir -ExplicitDir $GameDir
    $ContentDir = Join-Path $ResolvedGameDir "archive\pc\content"

    Write-Host "=== Building World Cleanup Archive: Edgerunners2076_WorldCleanup.archive ==="
    Write-Host "    Source game content (read-only): $ContentDir"

    if (Test-Path -LiteralPath $WorkDir) {
        Remove-Item -LiteralPath $WorkDir -Recurse -Force
    }
    $ExtractDir = Join-Path $WorkDir "extracted"
    $JsonDir = Join-Path $WorkDir "json"
    $StageRoot = Join-Path $WorkDir "Edgerunners2076_WorldCleanup"
    $StageMeshDir = Join-Path $StageRoot "base\environment\decoration\unique\edgerunners_columbarium_holograms"
    $VerifyDir = Join-Path $WorkDir "verify"
    New-Item -ItemType Directory -Path $ExtractDir, $JsonDir, $StageMeshDir, $VerifyDir -Force | Out-Null

    Write-Host "[1/4] Extracting 7 vanilla Columbarium Edgerunners hologram meshes (read-only)..."
    Invoke-Wkit -Arguments @("unbundle", $ContentDir, "-w", "*edgerunners_columbarium_hologram*.mesh", "-o", $ExtractDir) | Out-Null

    foreach ($dep in $MeshDepots) {
        $srcMesh = Join-Path $ExtractDir $dep
        if (-not (Test-Path -LiteralPath $srcMesh -PathType Leaf)) {
            throw "Expected extracted vanilla mesh missing at '$srcMesh'."
        }
    }

    Write-Host "[2/4] Disabling rendered geometry (chunkMaterials=[] + lodMask=0) on all 7 hologram meshes via WolvenKit CLI..."
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    foreach ($dep in $MeshDepots) {
        $srcMesh = Join-Path $ExtractDir $dep
        $leafName = Split-Path -Leaf $dep
        $serOut = Invoke-Wkit -Arguments @("convert", "serialize", $srcMesh, "-o", $JsonDir)
        if ($serOut -match "\[\s*\d+:\s*Error") {
            throw "WolvenKit CLI serialize error for '$leafName':`n$serOut"
        }

        $jsonPath = Join-Path $JsonDir "$leafName.json"
        if (-not (Test-Path -LiteralPath $jsonPath -PathType Leaf)) {
            throw "Serialized mesh JSON missing at '$jsonPath'."
        }

        $meshObj = Get-Content -LiteralPath $jsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
        $apps = @($meshObj.Data.RootChunk.appearances)
        if ($apps.Count -lt 1) {
            throw "Mesh '$leafName' has no appearances to clear."
        }
        foreach ($app in $apps) {
            $app.Data.chunkMaterials = @()
        }
        $chunks = @($meshObj.Data.RootChunk.renderResourceBlob.Data.header.renderChunkInfos)
        if ($chunks.Count -lt 1) {
            throw "Mesh '$leafName' has no renderChunkInfos to disable."
        }
        foreach ($chunk in $chunks) {
            $chunk.lodMask = 0
        }

        [System.IO.File]::WriteAllText($jsonPath, ($meshObj | ConvertTo-Json -Depth 100), $utf8NoBom)

        $deserOut = Invoke-Wkit -Arguments @("convert", "deserialize", $jsonPath, "-o", $StageMeshDir)
        if ($deserOut -match "\[\s*\d+:\s*Error") {
            throw "WolvenKit CLI deserialize error for '$leafName':`n$deserOut"
        }

        $cookedMesh = Join-Path $StageMeshDir $leafName
        if (-not (Test-Path -LiteralPath $cookedMesh -PathType Leaf)) {
            throw "Cooked mesh missing at '$cookedMesh'."
        }
    }

    if (-not (Test-Path -LiteralPath $OutArchiveDir)) {
        New-Item -ItemType Directory -Path $OutArchiveDir -Force | Out-Null
    }
    if (Test-Path -LiteralPath $OutArchivePath) {
        Remove-Item -LiteralPath $OutArchivePath -Force
    }

    Write-Host "[3/4] Packing archive into '$OutArchivePath'..."
    Invoke-Wkit -Arguments @("pack", $StageRoot, "-o", $OutArchiveDir) | Out-Null
    if (-not (Test-Path -LiteralPath $OutArchivePath -PathType Leaf)) {
        throw "Expected packed archive not found at '$OutArchivePath'."
    }

    $looseJsons = @(Get-ChildItem -LiteralPath $OutArchiveDir -Filter "*.json" -File -ErrorAction SilentlyContinue)
    if ($looseJsons.Count -gt 0) {
        throw "Unexpected loose .json file(s) in '$OutArchiveDir': $($looseJsons.Name -join ', ')"
    }

    Write-Host "[4/4] Running archiveinfo + extract & CR2W round-trip verification..."
    $infoOut = Invoke-Wkit -Arguments @("archiveinfo", "-l", $OutArchivePath)
    foreach ($dep in $MeshDepots) {
        if ($infoOut -notmatch [regex]::Escape($dep)) {
            throw "archiveinfo -l missing expected depot path '$dep':`n$infoOut"
        }
    }

    $unbundleDir = Join-Path $VerifyDir "unbundled"
    $rtDir = Join-Path $VerifyDir "roundtrip"
    New-Item -ItemType Directory -Path $unbundleDir, $rtDir -Force | Out-Null
    Invoke-Wkit -Arguments @("unbundle", $OutArchivePath, "-o", $unbundleDir) | Out-Null

    foreach ($dep in $MeshDepots) {
        $extractedMesh = Join-Path $unbundleDir $dep
        $leafName = Split-Path -Leaf $dep
        if (-not (Test-Path -LiteralPath $extractedMesh -PathType Leaf)) {
            throw "Round-trip extracted mesh missing at '$extractedMesh'."
        }
        Invoke-Wkit -Arguments @("convert", "serialize", $extractedMesh, "-o", $rtDir) | Out-Null
        $rtJsonPath = Join-Path $rtDir "$leafName.json"
        $rtObj = Get-Content -LiteralPath $rtJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
        $rtApps = @($rtObj.Data.RootChunk.appearances)
        if ($rtApps.Count -lt 1) {
            throw "Round-trip mesh '$leafName' has 0 appearances."
        }
        foreach ($app in $rtApps) {
            $rtMats = @($app.Data.chunkMaterials)
            if ($rtMats.Count -ne 0) {
                throw "Round-trip mesh '$leafName' appearance '$($app.Data.name.'$value')' still has $($rtMats.Count) chunkMaterials."
            }
        }
        $rtChunks = @($rtObj.Data.RootChunk.renderResourceBlob.Data.header.renderChunkInfos)
        if ($rtChunks.Count -lt 1) {
            throw "Round-trip mesh '$leafName' has 0 renderChunkInfos."
        }
        foreach ($chunk in $rtChunks) {
            if ([int]$chunk.lodMask -ne 0) {
                throw "Round-trip mesh '$leafName' renderChunk still has non-zero lodMask='$($chunk.lodMask)'."
            }
        }
    }

    $archSize = (Get-Item -LiteralPath $OutArchivePath).Length
    Write-Host "SUCCESS: Built & verified '$OutArchivePath' ($archSize bytes, $($MeshDepots.Count) Columbarium hologram meshes hidden with chunkMaterials=[] and lodMask=0)." -ForegroundColor Green
} finally {
    $env:DOTNET_ROOT = $prevDotnetRoot
    if (Test-Path -LiteralPath $WorkDir) {
        Remove-Item -LiteralPath $WorkDir -Recurse -Force -ErrorAction SilentlyContinue
    }
}
