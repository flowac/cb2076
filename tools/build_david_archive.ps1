param(
    [string]$GameDir = "C:\Program Files (x86)\Steam\steamapps\common\Cyberpunk 2077"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$WkitCli = Join-Path $RepoRoot "tools\WolvenKit.Console\WolvenKit.CLI.exe"
$BaseAppArchive = Join-Path $GameDir "archive\pc\content\basegame_4_appearance.archive"
$OutArchiveDir = Join-Path $RepoRoot "archive\pc\mod"
$OutArchivePath = Join-Path $OutArchiveDir "Edgerunners2076.archive"
$WorkDir = Join-Path $env:TEMP ("cb2076_david_build_{0}_{1}" -f $PID, [guid]::NewGuid().ToString("N").Substring(0, 8))

if (-not (Test-Path -LiteralPath $WkitCli)) {
    throw "Missing WolvenKit.CLI.exe at '$WkitCli'."
}
if (-not (Test-Path -LiteralPath $BaseAppArchive)) {
    throw "Missing game archive '$BaseAppArchive'."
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

# Fast C# helper to slice a single appearance entry from the 152 MB gang__valentinos_ma.app.json
# without loading the entire 152 MB file into PowerShell 5.1 ConvertFrom-Json.
$slicerType = "Cb2076AppJsonSlicer"
if (-not ([System.Management.Automation.PSTypeName]$slicerType).Type) {
    Add-Type -TypeDefinition @'
using System;
using System.IO;
using System.Text;

public static class Cb2076AppJsonSlicer {
    public static string ExtractSingleAppearanceAppJson(string appJsonPath, string targetAppearanceName) {
        string text = File.ReadAllText(appJsonPath, Encoding.UTF8);

        int appArrKey = text.IndexOf("\"appearances\"", StringComparison.Ordinal);
        if (appArrKey < 0) throw new Exception("Could not find 'appearances' key in " + appJsonPath);
        int appArrOpen = text.IndexOf('[', appArrKey);
        if (appArrOpen < 0) throw new Exception("Could not find '[' after 'appearances'.");

        string needle = "\"$value\": \"" + targetAppearanceName + "\"";
        int targetIdx = text.IndexOf(needle, appArrOpen, StringComparison.Ordinal);
        if (targetIdx < 0) {
            needle = "\"$value\":\"" + targetAppearanceName + "\"";
            targetIdx = text.IndexOf(needle, appArrOpen, StringComparison.Ordinal);
        }
        if (targetIdx < 0) throw new Exception("Could not find appearance '" + targetAppearanceName + "'.");

        // Walk forward from appArrOpen tracking brace depth to locate the top-level element containing targetIdx.
        int depth = 0;
        int elemStart = -1;
        int elemEnd = -1;
        bool inStr = false;
        bool esc = false;

        for (int i = appArrOpen + 1; i < text.Length; i++) {
            char c = text[i];
            if (inStr) {
                if (esc) { esc = false; }
                else if (c == '\\') { esc = true; }
                else if (c == '"') { inStr = false; }
                continue;
            }
            if (c == '"') { inStr = true; continue; }
            if (c == '{') {
                if (depth == 0) elemStart = i;
                depth++;
            } else if (c == '}') {
                depth--;
                if (depth == 0 && elemStart >= 0) {
                    if (elemStart < targetIdx && targetIdx < i) {
                        elemEnd = i;
                        break;
                    }
                    elemStart = -1;
                }
            } else if (c == ']' && depth == 0) {
                break;
            }
        }

        if (elemStart < 0 || elemEnd < 0) {
            throw new Exception("Failed to bound appearance element for '" + targetAppearanceName + "'.");
        }

        // Find matching ']' of the appearances array so we keep the rest of RootChunk intact.
        int arrClose = -1;
        int arrDepth = 1;
        inStr = false;
        esc = false;
        for (int i = appArrOpen + 1; i < text.Length; i++) {
            char c = text[i];
            if (inStr) {
                if (esc) { esc = false; }
                else if (c == '\\') { esc = true; }
                else if (c == '"') { inStr = false; }
                continue;
            }
            if (c == '"') { inStr = true; continue; }
            if (c == '[') arrDepth++;
            else if (c == ']') {
                arrDepth--;
                if (arrDepth == 0) {
                    arrClose = i;
                    break;
                }
            }
        }
        if (arrClose < 0) throw new Exception("Could not find closing ']' for 'appearances'.");

        StringBuilder sb = new StringBuilder(elemEnd - elemStart + 8192);
        sb.Append(text, 0, appArrOpen + 1);
        sb.Append('\n');
        sb.Append(text, elemStart, elemEnd - elemStart + 1);
        sb.Append('\n');
        sb.Append(text, arrClose, text.Length - arrClose);
        return sb.ToString();
    }
}
'@ -Language CSharp
}

function Deep-Clone {
    param($Obj)
    return ($Obj | ConvertTo-Json -Depth 100 -Compress | ConvertFrom-Json)
}

function Set-JsonProp {
    param($Obj, [string]$Name, $Value)
    if ($null -eq $Obj.PSObject.Properties[$Name]) {
        $Obj | Add-Member -NotePropertyName $Name -NotePropertyValue $Value
    } else {
        $Obj.$Name = $Value
    }
}

try {
    Write-Host "=== Building archive/pc/mod/Edgerunners2076.archive (David Martinez Outfit) ==="
    if (Test-Path -LiteralPath $WorkDir) {
        Remove-Item -LiteralPath $WorkDir -Recurse -Force
    }
    $ExtractDir = Join-Path $WorkDir "extract"
    $JsonDir = Join-Path $WorkDir "json"
    $StageRoot = Join-Path $WorkDir "Edgerunners2076"
    $StageEntDir = Join-Path $StageRoot "base\quest\minor_quests\mq025\characters"
    $StageAppDir = Join-Path $StageRoot "base\characters\appearances\edgerunners2076"

    New-Item -ItemType Directory -Path $ExtractDir, $JsonDir, $StageEntDir, $StageAppDir -Force | Out-Null

    Write-Host "[1/5] Extracting mq025_cesar.ent & gang__valentinos_ma.app from basegame archives..."
    $BaseGameDataArchive = Join-Path $GameDir "archive\pc\content\basegame_4_gamedata.archive"
    $ContentArchiveDir = Join-Path $GameDir "archive\pc\content"

    Invoke-Wkit -Arguments @("unbundle", $BaseAppArchive, "-o", $ExtractDir, "-r", "gang__valentinos_ma\.app$") | Out-Null
    if (Test-Path -LiteralPath $BaseGameDataArchive) {
        Invoke-Wkit -Arguments @("unbundle", $BaseGameDataArchive, "-o", $ExtractDir, "-r", "mq025_cesar\.ent$") | Out-Null
    }
    $CesarEntPath = Join-Path $ExtractDir "base\quest\minor_quests\mq025\characters\mq025_cesar.ent"
    if (-not (Test-Path -LiteralPath $CesarEntPath)) {
        Invoke-Wkit -Arguments @("unbundle", $ContentArchiveDir, "-o", $ExtractDir, "-r", "mq025_cesar\.ent$") | Out-Null
    }
    $ValAppPath = Join-Path $ExtractDir "base\characters\appearances\gang\gang__valentinos_ma.app"
    if (-not (Test-Path -LiteralPath $CesarEntPath)) { throw "Failed to extract '$CesarEntPath'." }
    if (-not (Test-Path -LiteralPath $ValAppPath)) { throw "Failed to extract '$ValAppPath'." }

    Write-Host "[2/5] Serializing base CR2W files to JSON in TEMP..."
    Invoke-Wkit -Arguments @("convert", "serialize", $CesarEntPath, "-o", $JsonDir) | Out-Null
    Invoke-Wkit -Arguments @("convert", "serialize", $ValAppPath, "-o", $JsonDir) | Out-Null

    $CesarEntJsonPath = Join-Path $JsonDir "mq025_cesar.ent.json"
    $ValAppJsonPath = Join-Path $JsonDir "gang__valentinos_ma.app.json"

    Write-Host "[3/5] Patching mq025_cesar.ent (preserving Beat-on-the-Brat Cesar + adding david_martinez)..."
    $entObj = Get-Content -LiteralPath $CesarEntJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $apps = @($entObj.Data.RootChunk.appearances)
    if ($apps.Count -lt 1) { throw "mq025_cesar.ent has no appearances." }

    $davidEntApp = Deep-Clone $apps[0]
    $davidEntApp.name.'$value' = "david_martinez"
    $davidEntApp.appearanceName.'$value' = "david_martinez"
    $davidEntApp.appearanceResource.DepotPath.'$value' = "base\characters\appearances\edgerunners2076\david_martinez.app"
    $davidEntApp.appearanceResource.DepotPath.'$storage' = "string"

    $newApps = New-Object System.Collections.ArrayList
    foreach ($a in $apps) { $newApps.Add($a) | Out-Null }
    $newApps.Add($davidEntApp) | Out-Null
    $entObj.Data.RootChunk.appearances = @($newApps)

    $OutEntJson = Join-Path $JsonDir "mq025_cesar_patched.ent.json"
    $entJsonOut = $entObj | ConvertTo-Json -Depth 100
    [System.IO.File]::WriteAllText($OutEntJson, $entJsonOut, (New-Object System.Text.UTF8Encoding($false)))

    Write-Host "[4/5] Building standalone david_martinez.app (Edgerunners yellow EMT jacket + black dark outfit)..."
    $slicedAppJson = [Cb2076AppJsonSlicer]::ExtractSingleAppearanceAppJson($ValAppJsonPath, "_mq025__el_cesar")
    $appObj = $slicedAppJson | ConvertFrom-Json

    $appDef = $appObj.Data.RootChunk.appearances[0].Data
    $appDef.name.'$value' = "david_martinez"

    # Clear stale garment parameter buffers from Cesar's deleted Valentino meshes.
    if ($null -ne $appDef.PSObject.Properties["parametersBuffer"] -and $null -ne $appDef.parametersBuffer) {
        Set-JsonProp -Obj $appDef.parametersBuffer -Name "parameterBuffers" -Value @()
    }

    $origComponents = @($appDef.components)
    $origChunks = @($appDef.compiledData.Data.Chunks)
    if ($origComponents.Count -ne $origChunks.Count) {
        throw "Component/Chunk count mismatch in _mq025__el_cesar ($($origComponents.Count) vs $($origChunks.Count))."
    }

    # Compute base body skin chunkMask: neck + hands + upper chest across all 4 LODs.
    [uint64]$bodySkinMask = 0
    foreach ($bit in @(0,1,9,10, 11,12,20,21, 22,23,31,32, 33,34,42,43)) {
        $bodySkinMask = $bodySkinMask -bor ([uint64]1 -shl $bit)
    }

    $keptComponents = New-Object System.Collections.ArrayList
    $keptChunks = New-Object System.Collections.ArrayList
    $garmentTemplateComp = $null
    $garmentTemplateChunk = $null
    $hasBaseBody = $false
    $visualCtrlIndex = -1

    for ($idx = 0; $idx -lt $origComponents.Count; $idx++) {
        $comp = $origComponents[$idx]
        $chunk = $origChunks[$idx]
        $ctype = [string]$comp.'$type'
        $cname = if ($null -ne $comp.PSObject.Properties["name"] -and $null -ne $comp.name) { [string]$comp.name.'$value' } else { "" }

        $meshPath = ""
        if ($null -ne $comp.PSObject.Properties["mesh"] -and $null -ne $comp.mesh -and $null -ne $comp.mesh.DepotPath) {
            $meshPath = [string]$comp.mesh.DepotPath.'$value'
        }

        # Capture a clean entGarmentSkinnedMeshComponent bound to "root" as template for David's 4 outfit pieces.
        if ($null -eq $garmentTemplateComp -and $ctype -eq "entGarmentSkinnedMeshComponent" -and $meshPath -match "(t1_|t2_|l1_|s1_)") {
            $garmentTemplateComp = Deep-Clone $comp
            $garmentTemplateChunk = Deep-Clone $chunk
        }

        # Always drop AppearanceProxyMesh so David never morphs into Cesar in suspenders at LOD distance.
        if ($cname -eq "AppearanceProxyMesh" -or $meshPath -match "gang__valentinos_ma__mq025__el_cesar") {
            continue
        }

        # Drop Cesar's Valentino jewelry, harness, suspenders, cyberware/cyberarms, makeup & old clothes.
        if ($meshPath -match "(i1_090_|i1_092_|i1_108_|cyberware|a0_005_|hx_755_|t1_|t2_|l1_|s1_)") {
            continue
        }

        # Swap Cesar's hair to black spiked hair (hh_045_ma__short_spiked.mesh).
        if ($meshPath -match "hh_036_ma__high_tight") {
            $comp.mesh.DepotPath.'$value' = "base\characters\common\hair\hh_045_ma__short_spiked\hh_045_ma__short_spiked.mesh"
            $comp.mesh.DepotPath.'$storage' = "string"
            $comp.meshAppearance.'$value' = "black_carbon"
            $chunk.mesh.DepotPath.'$value' = "base\characters\common\hair\hh_045_ma__short_spiked\hh_045_ma__short_spiked.mesh"
            $chunk.mesh.DepotPath.'$storage' = "string"
            $chunk.meshAppearance.'$value' = "black_carbon"
        }

        # Tune base body skin chunkMask (neck + hands + upper chest across all 4 LODs).
        if ($meshPath -match "t0_000_ma_base__full\.mesh") {
            $hasBaseBody = $true
            $comp.meshAppearance.'$value' = "npc_07_pale_valentino"
            $comp.chunkMask = $bodySkinMask.ToString()
            $chunk.meshAppearance.'$value' = "npc_07_pale_valentino"
            $chunk.chunkMask = $bodySkinMask.ToString()
        }

        $newIdx = $keptComponents.Add($comp)
        $keptChunks.Add($chunk) | Out-Null
        if ($ctype -eq "entVisualControllerComponent") {
            $visualCtrlIndex = $newIdx
        }
    }

    if ($null -eq $garmentTemplateComp) {
        throw "Could not find an entGarmentSkinnedMeshComponent template in _mq025__el_cesar."
    }

    function Set-BindNameRoot {
        param($Wrapper)
        if ($null -eq $Wrapper) { return }
        if ($null -ne $Wrapper.PSObject.Properties["Data"] -and $null -ne $Wrapper.Data) {
            if ($null -ne $Wrapper.Data.PSObject.Properties["bindName"] -and $null -ne $Wrapper.Data.bindName) {
                $Wrapper.Data.bindName.'$value' = "root"
            }
        } elseif ($null -ne $Wrapper.PSObject.Properties["bindName"] -and $null -ne $Wrapper.bindName) {
            $Wrapper.bindName.'$value' = "root"
        }
    }

    function Add-DavidGarment {
        param([string]$CompName, [string]$MeshPath, [string]$MeshApp, [string]$ChunkMask, [string]$Cruid)
        $c = Deep-Clone $garmentTemplateComp
        $ch = Deep-Clone $garmentTemplateChunk
        foreach ($obj in @($c, $ch)) {
            $obj.name.'$value' = $CompName
            $obj.id = $Cruid
            $obj.mesh.DepotPath.'$value' = $MeshPath
            $obj.mesh.DepotPath.'$storage' = "string"
            $obj.meshAppearance.'$value' = $MeshApp
            $obj.chunkMask = $ChunkMask
            if ($null -ne $obj.PSObject.Properties["parentTransform"]) {
                Set-BindNameRoot -Wrapper $obj.parentTransform
            }
            if ($null -ne $obj.PSObject.Properties["skinning"]) {
                Set-BindNameRoot -Wrapper $obj.skinning
            }
        }
        $keptComponents.Add($c) | Out-Null
        $keptChunks.Add($ch) | Out-Null
    }

    if (-not $hasBaseBody) {
        Add-DavidGarment -CompName "david_body_base" `
            -MeshPath "base\characters\common\base_bodies\man_average\t0_000_ma_base__full.mesh" `
            -MeshApp "npc_07_pale_valentino" `
            -ChunkMask $bodySkinMask.ToString() `
            -Cruid "920760000000000101"
    }

    # Official David Martinez yellow Edgerunners EMT jacket + black sleeveless shirt + silverhand black pants + black bovver boots.
    Add-DavidGarment -CompName "david_edgerunners_jacket" `
        -MeshPath "base\characters\garment\player_equipment\torso\t2_161_jacket__edgerunners\t2_161_pma_jacket__edgerunners.mesh" `
        -MeshApp "default" `
        -ChunkMask "18446744073709551615" `
        -Cruid "920760000000000102"

    Add-DavidGarment -CompName "david_black_shirt" `
        -MeshPath "base\characters\garment\citizen_casual\torso\t1_041_tshirt__sleeveless\t1_041_ma_tshirt__sleeveless.mesh" `
        -MeshApp "black" `
        -ChunkMask "18446744073709551615" `
        -Cruid "920760000000000103"

    Add-DavidGarment -CompName "david_black_pants" `
        -MeshPath "base\characters\garment\citizen_casual\legs\l1_091_pants__silverhand\l1_091_ma_pants__silverhand.mesh" `
        -MeshApp "black" `
        -ChunkMask "18446744073709551615" `
        -Cruid "920760000000000104"

    Add-DavidGarment -CompName "david_black_boots" `
        -MeshPath "base\characters\garment\gang_wraiths\feet\s1_066_boot__bovver\s1_066_ma_boot__bovver.mesh" `
        -MeshApp "black" `
        -ChunkMask "18446744073709551615" `
        -Cruid "920760000000000105"

    # Rebuild CruidDict, resolvedDependencies, and AppearanceVisualController.appearanceDependencies.
    $newCruidDict = [ordered]@{}
    $depPaths = New-Object 'System.Collections.Generic.HashSet[string]'
    $resolvedDeps = New-Object System.Collections.ArrayList
    $vcDeps = New-Object System.Collections.ArrayList

    for ($i = 0; $i -lt $keptComponents.Count; $i++) {
        $c = $keptComponents[$i]
        $newCruidDict[$i.ToString()] = [string]$c.id

        if ($null -ne $c.PSObject.Properties["mesh"] -and $null -ne $c.mesh -and $null -ne $c.mesh.DepotPath) {
            $mp = [string]$c.mesh.DepotPath.'$value'
            if (-not [string]::IsNullOrWhiteSpace($mp) -and $mp -ne "0") {
                if ($depPaths.Add($mp)) {
                    $resolvedDeps.Add([ordered]@{
                        DepotPath = [ordered]@{ '$type' = "ResourcePath"; '$storage' = "string"; '$value' = $mp }
                        Flags = "Soft"
                    }) | Out-Null
                }
                $mapp = if ($null -ne $c.PSObject.Properties["meshAppearance"] -and $null -ne $c.meshAppearance) { [string]$c.meshAppearance.'$value' } else { "default" }
                $cn = [string]$c.name.'$value'
                $vcDeps.Add([ordered]@{
                    '$type' = "entVisualControllerDependency"
                    appearanceName = [ordered]@{ '$type' = "CName"; '$storage' = "string"; '$value' = $mapp }
                    componentName = [ordered]@{ '$type' = "CName"; '$storage' = "string"; '$value' = $cn }
                    mesh = [ordered]@{
                        DepotPath = [ordered]@{ '$type' = "ResourcePath"; '$storage' = "string"; '$value' = $mp }
                        Flags = "Soft"
                    }
                }) | Out-Null
            }
        }
    }

    if ($visualCtrlIndex -ge 0) {
        foreach ($vc in @($keptComponents[$visualCtrlIndex], $keptChunks[$visualCtrlIndex])) {
            Set-JsonProp -Obj $vc -Name "appearanceDependency" -Value @($vcDeps)
            Set-JsonProp -Obj $vc -Name "meshProxy" -Value ([ordered]@{
                DepotPath = [ordered]@{ '$type' = "ResourcePath"; '$storage' = "uint64"; '$value' = "0" }
                Flags = "Soft"
            })
        }
    }

    $appDef.components = @($keptComponents)
    $appDef.compiledData.Data.Chunks = @($keptChunks)
    $appDef.compiledData.Data.CruidDict = $newCruidDict
    $appDef.resolvedDependencies = @($resolvedDeps)

    $OutAppJson = Join-Path $JsonDir "david_martinez.app.json"
    $appJsonOut = $appObj | ConvertTo-Json -Depth 100
    [System.IO.File]::WriteAllText($OutAppJson, $appJsonOut, (New-Object System.Text.UTF8Encoding($false)))

    Write-Host "[5/5] Deserializing CR2W JSONs and packing archive/pc/mod/Edgerunners2076.archive..."
    Invoke-Wkit -Arguments @("convert", "deserialize", $OutEntJson, "-o", $StageEntDir) | Out-Null
    $deserEnt = Join-Path $StageEntDir "mq025_cesar_patched.ent"
    $finalEnt = Join-Path $StageEntDir "mq025_cesar.ent"
    if (Test-Path -LiteralPath $finalEnt) { Remove-Item -LiteralPath $finalEnt -Force }
    Move-Item -LiteralPath $deserEnt -Destination $finalEnt -Force

    Invoke-Wkit -Arguments @("convert", "deserialize", $OutAppJson, "-o", $StageAppDir) | Out-Null

    if (-not (Test-Path -LiteralPath $OutArchiveDir)) {
        New-Item -ItemType Directory -Path $OutArchiveDir -Force | Out-Null
    }
    if (Test-Path -LiteralPath $OutArchivePath) {
        Remove-Item -LiteralPath $OutArchivePath -Force
    }

    Invoke-Wkit -Arguments @("pack", $StageRoot, "-o", $OutArchiveDir) | Out-Null
    if (-not (Test-Path -LiteralPath $OutArchivePath)) {
        throw "Expected packed archive not found at '$OutArchivePath'."
    }

    $len = (Get-Item -LiteralPath $OutArchivePath).Length
    Write-Host "[PASS] Built '$OutArchivePath' ($len bytes)." -ForegroundColor Green
} finally {
    $env:DOTNET_ROOT = $prevDotnetRoot
    if (Test-Path -LiteralPath $WorkDir) {
        Remove-Item -LiteralPath $WorkDir -Recurse -Force -ErrorAction SilentlyContinue
    }
}
