param(
    [string]$GameDir = "C:\Program Files (x86)\Steam\steamapps\common\Cyberpunk 2077"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$WkitCli = Join-Path $RepoRoot "tools\WolvenKit.Console\WolvenKit.CLI.exe"
$BaseAppArchive = Join-Path $GameDir "archive\pc\content\basegame_4_appearance.archive"
$BaseGameDataArchive = Join-Path $GameDir "archive\pc\content\basegame_4_gamedata.archive"
$MemGeneralArchive = Join-Path $GameDir "archive\pc\content\memoryresident_1_general.archive"
$Ep1GameDataArchive = Join-Path $GameDir "archive\pc\ep1\ep1_2_gamedata.archive"
$ContentArchiveDir = Join-Path $GameDir "archive\pc\content"
$OutArchiveDir = Join-Path $RepoRoot "archive\pc\mod"
$OutArchivePath = Join-Path $OutArchiveDir "Edgerunners2076.archive"
$WorkDir = Join-Path $env:TEMP "cb2076_cast_build"

if (-not (Test-Path -LiteralPath $WkitCli)) {
    throw "Missing WolvenKit.CLI.exe at '$WkitCli'."
}
if (-not (Test-Path -LiteralPath $BaseAppArchive)) {
    throw "Missing game archive '$BaseAppArchive'."
}
if (-not (Test-Path -LiteralPath $BaseGameDataArchive)) {
    throw "Missing game archive '$BaseGameDataArchive'."
}
if (-not (Test-Path -LiteralPath $MemGeneralArchive)) {
    throw "Missing game archive '$MemGeneralArchive'."
}
if (-not (Test-Path -LiteralPath $Ep1GameDataArchive)) {
    throw "Missing Phantom Liberty archive '$Ep1GameDataArchive'."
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

# Fast C# helper to slice a single appearance entry from large basegame *.app.json files
# without loading 50-150 MB JSONs into PowerShell 5.1 ConvertFrom-Json.
$slicerType = "Cb2076CastAppJsonSlicer"
if (-not ([System.Management.Automation.PSTypeName]$slicerType).Type) {
    Add-Type -TypeDefinition @'
using System;
using System.IO;
using System.Text;

public static class Cb2076CastAppJsonSlicer {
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
        if (targetIdx < 0) throw new Exception("Could not find appearance '" + targetAppearanceName + "' in " + appJsonPath);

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

# Reusable C# static morph baker: applies Ripperdoc facial morph targets from a CP2077
# rendRenderMorphTargetMeshBlob directly onto a static .mesh's Int16-quantized vertex buffer.
$bakerType = "Cb2076PwaMorphBaker"
if (-not ([System.Management.Automation.PSTypeName]$bakerType).Type) {
    Add-Type -TypeDefinition @'
using System;
using System.Collections.Generic;

public static class Cb2076PwaMorphBaker {
    public struct BakeResult {
        public int ModifiedVerts;
        public double MaxDeltaMm;
    }

    public static BakeResult Bake(
        byte[] renderBytes,
        double qScaleX, double qScaleY, double qScaleZ,
        double qOffX, double qOffY, double qOffZ,
        int[] chunkVerts,
        int[] chunkLodMasks,
        int[] chunkPosOffsets,
        int[] chunkPosStrides,
        byte[] diffsBytes,
        byte[] mappingBytes,
        int[] targetStartDiffs,
        int[] targetStartMaps,
        double[] targetScaleX, double[] targetScaleY, double[] targetScaleZ,
        double[] targetOffX, double[] targetOffY, double[] targetOffZ,
        int[][] targetChunkDiffCounts,
        int[][] targetChunkMapCounts
    ) {
        var acc = new Dictionary<long, double[]>();

        for (int t = 0; t < targetStartDiffs.Length; t++) {
            int curDiff = targetStartDiffs[t];
            int curMapU32 = targetStartMaps[t];
            double scX = targetScaleX[t], scY = targetScaleY[t], scZ = targetScaleZ[t];
            double ofX = targetOffX[t], ofY = targetOffY[t], ofZ = targetOffZ[t];
            int[] cDiffs = targetChunkDiffCounts[t];
            int[] cMaps = targetChunkMapCounts[t];

            for (int mc = 0; mc < cDiffs.Length; mc++) {
                int diffCount = cDiffs[mc];
                int mapU32Count = cMaps[mc];
                if (diffCount <= 0) {
                    curMapU32 += mapU32Count;
                    continue;
                }

                // Determine matching mesh chunk for this morph submesh.
                int maxV = 0;
                int mapByteBase = curMapU32 * 4;
                for (int k = 0; k < diffCount; k++) {
                    int mOff = mapByteBase + k * 2;
                    if (mOff + 2 > mappingBytes.Length) break;
                    int vIdx = BitConverter.ToUInt16(mappingBytes, mOff);
                    if (vIdx > maxV) maxV = vIdx;
                }

                int targetMeshChunk = -1;
                if (mc < chunkVerts.Length && maxV < chunkVerts[mc]) {
                    targetMeshChunk = mc;
                } else {
                    int bestVerts = int.MaxValue;
                    for (int c = 0; c < chunkVerts.Length; c++) {
                        if ((chunkLodMasks[c] & 1) != 0 && chunkVerts[c] > maxV && chunkVerts[c] < bestVerts) {
                            bestVerts = chunkVerts[c];
                            targetMeshChunk = c;
                        }
                    }
                    if (targetMeshChunk < 0 && mc < chunkVerts.Length) {
                        targetMeshChunk = mc;
                    }
                }

                if (targetMeshChunk >= 0) {
                    int vLimit = chunkVerts[targetMeshChunk];
                    for (int k = 0; k < diffCount; k++) {
                        int mOff = mapByteBase + k * 2;
                        int dOff = (curDiff + k) * 12;
                        if (mOff + 2 > mappingBytes.Length || dOff + 4 > diffsBytes.Length) break;
                        int vIdx = BitConverter.ToUInt16(mappingBytes, mOff);
                        if (vIdx >= vLimit) continue;

                        uint u = BitConverter.ToUInt32(diffsBytes, dOff);
                        double dx = ((u & 0x3FFu) / 1023.0) * scX + ofX;
                        double dy = (((u >> 10) & 0x3FFu) / 1023.0) * scY + ofY;
                        double dz = (((u >> 20) & 0x3FFu) / 1023.0) * scZ + ofZ;

                        long key = ((long)targetMeshChunk << 32) | (uint)vIdx;
                        double[] sum;
                        if (!acc.TryGetValue(key, out sum)) {
                            sum = new double[3];
                            acc[key] = sum;
                        }
                        sum[0] += dx;
                        sum[1] += dy;
                        sum[2] += dz;
                    }
                }

                curDiff += diffCount;
                curMapU32 += mapU32Count;
            }
        }

        int modified = 0;
        double maxDeltaMm = 0.0;

        foreach (var kv in acc) {
            int c = (int)(kv.Key >> 32);
            int v = (int)(kv.Key & 0xFFFFFFFFL);
            double dx = kv.Value[0], dy = kv.Value[1], dz = kv.Value[2];
            double deltaMm = Math.Sqrt(dx * dx + dy * dy + dz * dz) * 1000.0;
            if (deltaMm < 1e-6) continue;
            if (deltaMm > maxDeltaMm) maxDeltaMm = deltaMm;

            int byteOff = chunkPosOffsets[c] + v * chunkPosStrides[c];
            if (byteOff + 6 > renderBytes.Length) continue;

            short px = BitConverter.ToInt16(renderBytes, byteOff);
            short py = BitConverter.ToInt16(renderBytes, byteOff + 2);
            short pz = BitConverter.ToInt16(renderBytes, byteOff + 4);

            double x = (px / 32767.0) * qScaleX + qOffX + dx;
            double y = (py / 32767.0) * qScaleY + qOffY + dy;
            double z = (pz / 32767.0) * qScaleZ + qOffZ + dz;

            short npx = (short)Math.Max(-32767, Math.Min(32767, (int)Math.Round(((x - qOffX) / qScaleX) * 32767.0)));
            short npy = (short)Math.Max(-32767, Math.Min(32767, (int)Math.Round(((y - qOffY) / qScaleY) * 32767.0)));
            short npz = (short)Math.Max(-32767, Math.Min(32767, (int)Math.Round(((z - qOffZ) / qScaleZ) * 32767.0)));

            Buffer.BlockCopy(BitConverter.GetBytes(npx), 0, renderBytes, byteOff, 2);
            Buffer.BlockCopy(BitConverter.GetBytes(npy), 0, renderBytes, byteOff + 2, 2);
            Buffer.BlockCopy(BitConverter.GetBytes(npz), 0, renderBytes, byteOff + 4, 2);
            modified++;
        }

        return new BakeResult { ModifiedVerts = modified, MaxDeltaMm = maxDeltaMm };
    }
}
'@ -Language CSharp
}

# Reusable C# hood hair-tuck baker: preserves front bangs while smoothly tucking rear/crown/outer-side
# hair vertices inside an up-hood volume across all LOD chunks (Int16 quantized renderBuffer).
$tuckType = "Cb2076HoodHairTuckBaker"
if (-not ([System.Management.Automation.PSTypeName]$tuckType).Type) {
    Add-Type -TypeDefinition @'
using System;

public static class Cb2076HoodHairTuckBaker {
    public struct TuckResult {
        public int ModifiedVerts;
        public double Lod0MinY;
        public double Lod0MaxZ;
        public double Lod0MaxAbsX;
    }

    private static double Clamp01(double v) {
        if (v < 0.0) return 0.0;
        if (v > 1.0) return 1.0;
        return v;
    }

    public static TuckResult Tuck(
        byte[] renderBytes,
        double qScaleX, double qScaleY, double qScaleZ,
        double qOffX, double qOffY, double qOffZ,
        int[] chunkVerts,
        int[] chunkLodMasks,
        int[] chunkPosOffsets,
        int[] chunkPosStrides
    ) {
        int modified = 0;
        double lod0MinY = 999.0;
        double lod0MaxZ = -999.0;
        double lod0MaxAbsX = 0.0;

        const double cx = 0.0;
        const double cy = -0.02;
        const double cz = 1.63;

        for (int c = 0; c < chunkVerts.Length; c++) {
            int nVerts = chunkVerts[c];
            int baseOff = chunkPosOffsets[c];
            int stride = chunkPosStrides[c];
            bool isLod0 = (chunkLodMasks[c] & 1) != 0;

            for (int v = 0; v < nVerts; v++) {
                int byteOff = baseOff + v * stride;
                if (byteOff + 6 > renderBytes.Length) continue;

                short px = BitConverter.ToInt16(renderBytes, byteOff);
                short py = BitConverter.ToInt16(renderBytes, byteOff + 2);
                short pz = BitConverter.ToInt16(renderBytes, byteOff + 4);

                double x = (px / 32767.0) * qScaleX + qOffX;
                double y = (py / 32767.0) * qScaleY + qOffY;
                double z = (pz / 32767.0) * qScaleZ + qOffZ;

                double tRear = Clamp01((-0.01 - y) / 0.03);
                double tTop = Clamp01((z - 1.72) / 0.03);
                double tSide = Clamp01((Math.Abs(x) - 0.092) / 0.03);
                double t = Math.Max(tRear, Math.Max(tTop, tSide));

                if (t > 0.0) {
                    double pull = 1.0 - 0.32 * t;
                    double nx = cx + (x - cx) * pull;
                    double ny = cy + (y - cy) * pull;
                    double nz = cz + (z - cz) * pull;

                    if (ny < -0.145) ny = -0.145;
                    if (nz > 1.760) nz = 1.760;
                    if (nx > 0.110) nx = 0.110;
                    if (nx < -0.110) nx = -0.110;

                    short npx = (short)Math.Max(-32767, Math.Min(32767, (int)Math.Round(((nx - qOffX) / qScaleX) * 32767.0)));
                    short npy = (short)Math.Max(-32767, Math.Min(32767, (int)Math.Round(((ny - qOffY) / qScaleY) * 32767.0)));
                    short npz = (short)Math.Max(-32767, Math.Min(32767, (int)Math.Round(((nz - qOffZ) / qScaleZ) * 32767.0)));

                    if (npx != px || npy != py || npz != pz) {
                        Buffer.BlockCopy(BitConverter.GetBytes(npx), 0, renderBytes, byteOff, 2);
                        Buffer.BlockCopy(BitConverter.GetBytes(npy), 0, renderBytes, byteOff + 2, 2);
                        Buffer.BlockCopy(BitConverter.GetBytes(npz), 0, renderBytes, byteOff + 4, 2);
                        modified++;
                    }
                    x = (npx / 32767.0) * qScaleX + qOffX;
                    y = (npy / 32767.0) * qScaleY + qOffY;
                    z = (npz / 32767.0) * qScaleZ + qOffZ;
                }

                if (isLod0) {
                    if (y < lod0MinY) lod0MinY = y;
                    if (z > lod0MaxZ) lod0MaxZ = z;
                    double ax = Math.Abs(x);
                    if (ax > lod0MaxAbsX) lod0MaxAbsX = ax;
                }
            }
        }

        return new TuckResult {
            ModifiedVerts = modified,
            Lod0MinY = lod0MinY,
            Lod0MaxZ = lod0MaxZ,
            Lod0MaxAbsX = lod0MaxAbsX
        };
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

function Set-BindName {
    param($Wrapper, [string]$TargetBindName = "root")
    if ($null -eq $Wrapper) { return }
    if ($null -ne $Wrapper.PSObject.Properties["Data"] -and $null -ne $Wrapper.Data) {
        if ($null -ne $Wrapper.Data.PSObject.Properties["bindName"] -and $null -ne $Wrapper.Data.bindName) {
            $Wrapper.Data.bindName.'$value' = $TargetBindName
        }
    } elseif ($null -ne $Wrapper.PSObject.Properties["bindName"] -and $null -ne $Wrapper.bindName) {
        $Wrapper.bindName.'$value' = $TargetBindName
    }
}

function Set-BindNameRoot {
    param($Wrapper)
    Set-BindName -Wrapper $Wrapper -TargetBindName "root"
}

function Get-MaxHandleId {
    param($AppDef)
    $raw = $AppDef | ConvertTo-Json -Depth 50 -Compress
    $maxId = 1000
    foreach ($m in [regex]::Matches($raw, '"Handle(?:Ref)?Id":"(\d+)"')) {
        $val = [int]$m.Groups[1].Value
        if ($val -gt $maxId) { $maxId = $val }
    }
    return $maxId
}

function New-ClonedGarmentPair {
    param(
        $TemplateComp,
        $TemplateChunk,
        [string]$CompName,
        [string]$MeshPath,
        [string]$MeshApp,
        [string]$ChunkMask,
        [string]$Cruid,
        [ref]$NextHandleId,
        [bool]$BindToRoot = $true,
        [string]$BindNameOverride = ""
    )
    $c = Deep-Clone $TemplateComp
    $ch = Deep-Clone $TemplateChunk

    foreach ($obj in @($c, $ch)) {
        $obj.name.'$value' = $CompName
        $obj.id = $Cruid
        $obj.mesh.DepotPath.'$value' = $MeshPath
        $obj.mesh.DepotPath.'$storage' = "string"
        $obj.meshAppearance.'$value' = $MeshApp
        $obj.chunkMask = $ChunkMask
        if (-not [string]::IsNullOrWhiteSpace($BindNameOverride)) {
            if ($null -ne $obj.PSObject.Properties["parentTransform"]) {
                Set-BindName -Wrapper $obj.parentTransform -TargetBindName $BindNameOverride
            }
            if ($null -ne $obj.PSObject.Properties["skinning"]) {
                Set-BindName -Wrapper $obj.skinning -TargetBindName $BindNameOverride
            }
        } elseif ($BindToRoot) {
            if ($null -ne $obj.PSObject.Properties["parentTransform"]) {
                Set-BindNameRoot -Wrapper $obj.parentTransform
            }
            if ($null -ne $obj.PSObject.Properties["skinning"]) {
                Set-BindNameRoot -Wrapper $obj.skinning
            }
        }
    }

    # Assign fresh unique HandleRefId / HandleId pairs when the template uses handle indirection.
    foreach ($bindProp in @("parentTransform", "skinning")) {
        $hasCompProp = ($null -ne $c.PSObject.Properties[$bindProp] -and $null -ne $c.$bindProp)
        $hasChunkProp = ($null -ne $ch.PSObject.Properties[$bindProp] -and $null -ne $ch.$bindProp)
        if ($hasCompProp -and $hasChunkProp) {
            if ($null -ne $c.$bindProp.PSObject.Properties["HandleRefId"] -and $null -ne $ch.$bindProp.PSObject.Properties["HandleId"]) {
                $NextHandleId.Value++
                $hid = [string]$NextHandleId.Value
                $c.$bindProp.HandleRefId = $hid
                $ch.$bindProp.HandleId = $hid
            }
        }
    }

    return @($c, $ch)
}

function Set-MeshVisibilityProps {
    param(
        $Comp,
        $Chunk,
        [int]$AutoHideDistance = 0,
        [string]$LODMode = "",
        [Nullable[int]]$ForceLODLevel = $null
    )
    foreach ($obj in @($Comp, $Chunk)) {
        Set-JsonProp -Obj $obj -Name "autoHideDistance" -Value $AutoHideDistance
        if (-not [string]::IsNullOrWhiteSpace($LODMode)) {
            Set-JsonProp -Obj $obj -Name "LODMode" -Value $LODMode
        }
        if ($null -ne $ForceLODLevel) {
            Set-JsonProp -Obj $obj -Name "forceLODLevel" -Value ([int]$ForceLODLevel)
        }
    }
}

function Get-HairDangleTemplateFromArasakaApp {
    param([string]$ArasakaWaAppJsonPath)
    $sliced = [Cb2076CastAppJsonSlicer]::ExtractSingleAppearanceAppJson($ArasakaWaAppJsonPath, "agent__lvl2_03")
    $appObj = $sliced | ConvertFrom-Json
    $appDef = $appObj.Data.RootChunk.appearances[0].Data
    $comps = @($appDef.components)
    $chunks = @($appDef.compiledData.Data.Chunks)
    for ($i = 0; $i -lt $comps.Count; $i++) {
        if ($null -ne $comps[$i].PSObject.Properties["name"] -and [string]$comps[$i].name.'$value' -eq "hair_dangle") {
            return @{ Comp = (Deep-Clone $comps[$i]); Chunk = (Deep-Clone $chunks[$i]) }
        }
    }
    throw "Could not find hair_dangle entAnimatedComponent template in agent__lvl2_03."
}

function New-HairDanglePair {
    param(
        $TemplateComp,
        $TemplateChunk,
        [string]$RigDepotPath,
        [string]$GraphDepotPath,
        [string]$ParentBindName,
        [string]$Cruid,
        [ref]$NextHandleId
    )
    $c = Deep-Clone $TemplateComp
    $ch = Deep-Clone $TemplateChunk
    foreach ($o in @($c, $ch)) {
        $o.name.'$value' = "hair_dangle"
        $o.id = $Cruid
        $o.rig.DepotPath.'$value' = $RigDepotPath
        $o.rig.DepotPath.'$storage' = "string"
        $o.rig.Flags = "Obligatory"
        $o.graph.DepotPath.'$value' = $GraphDepotPath
        $o.graph.DepotPath.'$storage' = "string"
        $o.graph.Flags = "Obligatory"
        if ($null -ne $o.PSObject.Properties["facialSetup"] -and $null -ne $o.facialSetup) {
            $o.facialSetup.DepotPath.'$storage' = "uint64"
            $o.facialSetup.DepotPath.'$value' = "0"
        }
        if ($null -ne $o.PSObject.Properties["parentTransform"]) {
            Set-BindName -Wrapper $o.parentTransform -TargetBindName $ParentBindName
        }
        if ($null -ne $o.PSObject.Properties["controlBinding"]) {
            Set-BindName -Wrapper $o.controlBinding -TargetBindName $ParentBindName
        }
    }
    foreach ($bindProp in @("controlBinding", "parentTransform")) {
        $hasCompProp = ($null -ne $c.PSObject.Properties[$bindProp] -and $null -ne $c.$bindProp)
        $hasChunkProp = ($null -ne $ch.PSObject.Properties[$bindProp] -and $null -ne $ch.$bindProp)
        if ($hasCompProp -and $hasChunkProp) {
            if ($null -ne $c.$bindProp.PSObject.Properties["HandleRefId"] -and $null -ne $ch.$bindProp.PSObject.Properties["HandleId"]) {
                $NextHandleId.Value++
                $hid = [string]$NextHandleId.Value
                $c.$bindProp.HandleRefId = $hid
                $ch.$bindProp.HandleId = $hid
            }
        }
    }
    return @($c, $ch)
}

function Finalize-AppAppearance {
    param(
        $AppObj,
        [string]$TargetAppearanceName,
        [System.Collections.ArrayList]$KeptComponents,
        [System.Collections.ArrayList]$KeptChunks,
        [int]$VisualCtrlIndex
    )
    $appDef = $AppObj.Data.RootChunk.appearances[0].Data
    $appDef.name.'$value' = $TargetAppearanceName

    if ($null -ne $appDef.PSObject.Properties["parametersBuffer"] -and $null -ne $appDef.parametersBuffer) {
        Set-JsonProp -Obj $appDef.parametersBuffer -Name "parameterBuffers" -Value @()
    }

    if ($KeptComponents.Count -ne $KeptChunks.Count) {
        throw "[$TargetAppearanceName] Final component/chunk count mismatch ($($KeptComponents.Count) vs $($KeptChunks.Count))."
    }

    $newCruidDict = [ordered]@{}
    $seenCruids = New-Object 'System.Collections.Generic.HashSet[string]'
    $seenCompHandleRefs = New-Object 'System.Collections.Generic.HashSet[string]'
    $seenChunkHandleIds = New-Object 'System.Collections.Generic.HashSet[string]'
    $depPaths = New-Object 'System.Collections.Generic.HashSet[string]'
    $resolvedDeps = New-Object System.Collections.ArrayList
    $vcDeps = New-Object System.Collections.ArrayList

    for ($i = 0; $i -lt $KeptComponents.Count; $i++) {
        $c = $KeptComponents[$i]
        $ch = $KeptChunks[$i]
        $cid = [string]$c.id
        if (-not $seenCruids.Add($cid)) {
            throw "[$TargetAppearanceName] Duplicate CRUID '$cid' at component index $i."
        }
        $newCruidDict[$i.ToString()] = $cid

        foreach ($bp in @("parentTransform", "skinning", "controlBinding")) {
            if ($null -ne $c.PSObject.Properties[$bp] -and $null -ne $c.$bp -and $null -ne $c.$bp.PSObject.Properties["HandleRefId"]) {
                $href = [string]$c.$bp.HandleRefId
                if (-not $seenCompHandleRefs.Add($href)) {
                    throw "[$TargetAppearanceName] Duplicate HandleRefId '$href' on component[$i].$bp."
                }
            }
            if ($null -ne $ch.PSObject.Properties[$bp] -and $null -ne $ch.$bp -and $null -ne $ch.$bp.PSObject.Properties["HandleId"]) {
                $hid = [string]$ch.$bp.HandleId
                if (-not $seenChunkHandleIds.Add($hid)) {
                    throw "[$TargetAppearanceName] Duplicate HandleId '$hid' on chunk[$i].$bp."
                }
            }
        }

        # Also include rig, graph & facialSetup dependencies on entAnimatedComponent so custom/swapped rigs resolve cleanly.
        foreach ($depProp in @("rig", "graph", "facialSetup")) {
            if ($null -ne $c.PSObject.Properties[$depProp] -and $null -ne $c.$depProp -and $null -ne $c.$depProp.DepotPath) {
                $rp = [string]$c.$depProp.DepotPath.'$value'
                if (-not [string]::IsNullOrWhiteSpace($rp) -and $rp -ne "0") {
                    if ($depPaths.Add($rp)) {
                        $resolvedDeps.Add([ordered]@{
                            DepotPath = [ordered]@{ '$type' = "ResourcePath"; '$storage' = "string"; '$value' = $rp }
                            Flags = "Soft"
                        }) | Out-Null
                    }
                }
            }
        }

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

    if ($VisualCtrlIndex -ge 0) {
        foreach ($vc in @($KeptComponents[$VisualCtrlIndex], $KeptChunks[$VisualCtrlIndex])) {
            Set-JsonProp -Obj $vc -Name "appearanceDependency" -Value @($vcDeps)
            Set-JsonProp -Obj $vc -Name "meshProxy" -Value ([ordered]@{
                DepotPath = [ordered]@{ '$type' = "ResourcePath"; '$storage' = "uint64"; '$value' = "0" }
                Flags = "Soft"
            })
        }
    }

    $appDef.components = @($KeptComponents)
    $appDef.compiledData.Data.Chunks = @($KeptChunks)
    $appDef.compiledData.Data.CruidDict = $newCruidDict
    $appDef.resolvedDependencies = @($resolvedDeps)
}

function Patch-EntJson {
    param(
        [string]$SourceEntJsonPath,
        [string]$OutEntJsonPath,
        [string]$NewAppearanceName,
        [string]$AppDepotPath
    )
    $entObj = Get-Content -LiteralPath $SourceEntJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $apps = @($entObj.Data.RootChunk.appearances)
    if ($apps.Count -lt 1) {
        throw "Source .ent '$SourceEntJsonPath' has no appearances."
    }

    # Preserve every vanilla appearance entry; append new custom appearance.
    $newEntApp = Deep-Clone $apps[0]
    $newEntApp.name.'$value' = $NewAppearanceName
    $newEntApp.appearanceName.'$value' = $NewAppearanceName
    $newEntApp.appearanceResource.DepotPath.'$value' = $AppDepotPath
    $newEntApp.appearanceResource.DepotPath.'$storage' = "string"

    $newApps = New-Object System.Collections.ArrayList
    foreach ($a in $apps) { $newApps.Add($a) | Out-Null }
    $newApps.Add($newEntApp) | Out-Null
    $entObj.Data.RootChunk.appearances = @($newApps)

    $jsonOut = $entObj | ConvertTo-Json -Depth 100
    [System.IO.File]::WriteAllText($OutEntJsonPath, $jsonOut, (New-Object System.Text.UTF8Encoding($false)))
    return @{ VanillaCount = $apps.Count; TotalCount = $newApps.Count }
}

function Build-RebeccaEntJson {
    param(
        [string]$SourceEntJsonPath,
        [string]$OutEntJsonPath
    )
    $entObj = Get-Content -LiteralPath $SourceEntJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $rc = $entObj.Data.RootChunk
    $apps = @($rc.appearances)
    if ($apps.Count -lt 1) {
        throw "Source .ent '$SourceEntJsonPath' has no appearances."
    }

    # Dedicated native woman_small combat .ent for Rebecca (keeps real animated root + AnimationControllerComponent).
    $rc.defaultAppearance.'$value' = "rebecca_edgerunner"

    $newEntApp = Deep-Clone $apps[0]
    $newEntApp.name.'$value' = "rebecca_edgerunner"
    $newEntApp.appearanceName.'$value' = "rebecca_edgerunner"
    $newEntApp.appearanceResource.DepotPath.'$value' = "base\characters\appearances\edgerunners2076\rebecca_edgerunner.app"
    $newEntApp.appearanceResource.DepotPath.'$storage' = "string"

    $newApps = New-Object System.Collections.ArrayList
    foreach ($a in $apps) { $newApps.Add($a) | Out-Null }
    $newApps.Add($newEntApp) | Out-Null
    $rc.appearances = @($newApps)

    $wsRig = "base\characters\appearances\edgerunners2076\rebecca_woman_small.rig"
    $wsDefRig = "base\characters\base_entities\woman_small\deformations_rigs\woman_small_deformations.rig"
    $wsDefGraph = "base\characters\base_entities\woman_small\deformations_rigs\woman_small_deformations.animgraph"

    $rootCompUpdated = $false; $rootChunkUpdated = $false
    $defCompUpdated = $false;  $defChunkUpdated = $false

    foreach ($c in @($rc.components)) {
        $cname = if ($null -ne $c.PSObject.Properties["name"] -and $null -ne $c.name) { [string]$c.name.'$value' } else { "" }
        if ($cname -eq "root" -and [string]$c.'$type' -eq "entAnimatedComponent") {
            $c.rig.DepotPath.'$value' = $wsRig
            $c.rig.DepotPath.'$storage' = "string"
            $rootCompUpdated = $true
        } elseif ($cname -eq "deformations" -and [string]$c.'$type' -eq "entAnimatedComponent") {
            $c.rig.DepotPath.'$value' = $wsDefRig
            $c.rig.DepotPath.'$storage' = "string"
            $c.graph.DepotPath.'$value' = $wsDefGraph
            $c.graph.DepotPath.'$storage' = "string"
            $defCompUpdated = $true
        }
    }
    foreach ($ch in @($rc.compiledData.Data.Chunks)) {
        $cname = if ($null -ne $ch.PSObject.Properties["name"] -and $null -ne $ch.name) { [string]$ch.name.'$value' } else { "" }
        if ($cname -eq "root" -and [string]$ch.'$type' -eq "entAnimatedComponent") {
            $ch.rig.DepotPath.'$value' = $wsRig
            $ch.rig.DepotPath.'$storage' = "string"
            $rootChunkUpdated = $true
        } elseif ($cname -eq "deformations" -and [string]$ch.'$type' -eq "entAnimatedComponent") {
            $ch.rig.DepotPath.'$value' = $wsDefRig
            $ch.rig.DepotPath.'$storage' = "string"
            $ch.graph.DepotPath.'$value' = $wsDefGraph
            $ch.graph.DepotPath.'$storage' = "string"
            $defChunkUpdated = $true
        }
    }

    if (-not ($rootCompUpdated -and $rootChunkUpdated -and $defCompUpdated -and $defChunkUpdated)) {
        throw "Failed to update root/deformations in rebecca.ent (rootComp=$rootCompUpdated, rootChunk=$rootChunkUpdated, defComp=$defCompUpdated, defChunk=$defChunkUpdated)."
    }

    foreach ($dep in @($rc.resolvedDependencies)) {
        if ($null -ne $dep.PSObject.Properties["DepotPath"] -and $null -ne $dep.DepotPath) {
            $dp = [string]$dep.DepotPath.'$value'
            if ($dp -eq "base\characters\base_entities\woman_base\woman_base.rig") { $dep.DepotPath.'$value' = $wsRig }
            elseif ($dp -eq "base\characters\base_entities\woman_base\deformations_rigs\woman_base_deformations.rig") { $dep.DepotPath.'$value' = $wsDefRig }
            elseif ($dp -eq "base\characters\base_entities\woman_base\deformations_rigs\woman_base_deformations.animgraph") { $dep.DepotPath.'$value' = $wsDefGraph }
        }
    }

    $jsonOut = $entObj | ConvertTo-Json -Depth 100
    [System.IO.File]::WriteAllText($OutEntJsonPath, $jsonOut, (New-Object System.Text.UTF8Encoding($false)))
    return @{ VanillaCount = $apps.Count; TotalCount = $newApps.Count }
}

function Build-RebeccaSmallRigJson {
    param(
        [string]$WomanSmallRigJsonPath,
        [string]$WomanBaseRigJsonPath,
        [string]$OutRigJsonPath
    )
    $smallObj = Get-Content -LiteralPath $WomanSmallRigJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $baseObj = Get-Content -LiteralPath $WomanBaseRigJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $srcSmall = $smallObj.Data.RootChunk
    $srcBase = $baseObj.Data.RootChunk

    $sBones = @($srcSmall.boneNames)
    $bBones = @($srcBase.boneNames)
    if ($sBones.Count -ne 71 -or $bBones.Count -ne 71) {
        throw "Build-RebeccaSmallRigJson: unexpected boneNames count (small=$($sBones.Count), base=$($bBones.Count))."
    }
    for ($i = 0; $i -lt 71; $i++) {
        if ([string]$sBones[$i].'$value' -ne [string]$bBones[$i].'$value') {
            throw "Build-RebeccaSmallRigJson: boneNames[$i] mismatch ('$($sBones[$i].'$value')' vs '$($bBones[$i].'$value')')."
        }
    }

    $sTracks = @($srcSmall.trackNames)
    $bTracks = @($srcBase.trackNames)
    if ($sTracks.Count -ne 13 -or $bTracks.Count -ne 13) {
        throw "Build-RebeccaSmallRigJson: unexpected trackNames count (small=$($sTracks.Count), base=$($bTracks.Count))."
    }
    for ($i = 0; $i -lt 13; $i++) {
        if ([string]$sTracks[$i].'$value' -ne [string]$bTracks[$i].'$value') {
            throw "Build-RebeccaSmallRigJson: trackNames[$i] mismatch ('$($sTracks[$i].'$value')' vs '$($bTracks[$i].'$value')')."
        }
    }

    $scale = 0.85
    $ragdollDesc = Deep-Clone $srcBase.ragdollDesc
    foreach ($body in @($ragdollDesc)) {
        if ($null -ne $body.PSObject.Properties["ShapeRadius"] -and $null -ne $body.ShapeRadius) {
            $body.ShapeRadius = [double]$body.ShapeRadius * $scale
        }
        if ($null -ne $body.PSObject.Properties["HalfHeight"] -and $null -ne $body.HalfHeight) {
            $body.HalfHeight = [double]$body.HalfHeight * $scale
        }
        if ($null -ne $body.PSObject.Properties["ShapeLocalTranslation"] -and $null -ne $body.ShapeLocalTranslation) {
            $body.ShapeLocalTranslation.X = [double]$body.ShapeLocalTranslation.X * $scale
            $body.ShapeLocalTranslation.Y = [double]$body.ShapeLocalTranslation.Y * $scale
            $body.ShapeLocalTranslation.Z = [double]$body.ShapeLocalTranslation.Z * $scale
        }
    }

    Set-JsonProp -Obj $srcSmall -Name "ragdollDesc" -Value @($ragdollDesc)
    Set-JsonProp -Obj $srcSmall -Name "ragdollNames" -Value @((Deep-Clone $srcBase.ragdollNames))
    Set-JsonProp -Obj $srcSmall -Name "parts" -Value @((Deep-Clone $srcBase.parts))
    Set-JsonProp -Obj $srcSmall -Name "ikSetups" -Value @((Deep-Clone $srcBase.ikSetups))
    # Force ArrayList wrapper so PowerShell 5.1 ConvertTo-Json never unwraps a 1-element retargets array into a bare object.
    $retargetsArr = New-Object System.Collections.ArrayList
    foreach ($rt in @($srcBase.retargets)) { [void]$retargetsArr.Add((Deep-Clone $rt)) }
    Set-JsonProp -Obj $srcSmall -Name "retargets" -Value $retargetsArr
    Set-JsonProp -Obj $srcSmall -Name "rigExtraTracks" -Value @((Deep-Clone $srcBase.rigExtraTracks))

    $jsonOut = $smallObj | ConvertTo-Json -Depth 100
    [System.IO.File]::WriteAllText($OutRigJsonPath, $jsonOut, (New-Object System.Text.UTF8Encoding($false)))
    Write-Host ("  - Synthesized rebecca_woman_small.rig: bones={0}, ragdollDesc={1}, parts={2}, ikSetups={3}, retargets={4}, extraTracks={5}" -f `
        @($srcSmall.boneNames).Count, @($srcSmall.ragdollDesc).Count, @($srcSmall.parts).Count, @($srcSmall.ikSetups).Count, @($srcSmall.retargets).Count, @($srcSmall.rigExtraTracks).Count)
}

function Build-DavidAppJson {
    param([string]$ValAppJsonPath, [string]$OutAppJsonPath)
    $sliced = [Cb2076CastAppJsonSlicer]::ExtractSingleAppearanceAppJson($ValAppJsonPath, "_mq025__el_cesar")
    $appObj = $sliced | ConvertFrom-Json
    $appDef = $appObj.Data.RootChunk.appearances[0].Data
    $origComponents = @($appDef.components)
    $origChunks = @($appDef.compiledData.Data.Chunks)
    if ($origComponents.Count -ne $origChunks.Count) {
        throw "Component/Chunk mismatch in _mq025__el_cesar ($($origComponents.Count) vs $($origChunks.Count))."
    }

    [uint64]$bodySkinMask = 0
    foreach ($bit in @(0,1,9,10, 11,12,20,21, 22,23,31,32, 33,34,42,43)) {
        $bodySkinMask = $bodySkinMask -bor ([uint64]1 -shl $bit)
    }

    $nextHandleId = (Get-MaxHandleId -AppDef $appDef) + 100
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
        $meshPath = if ($null -ne $comp.PSObject.Properties["mesh"] -and $null -ne $comp.mesh -and $null -ne $comp.mesh.DepotPath) { [string]$comp.mesh.DepotPath.'$value' } else { "" }

        if ($null -eq $garmentTemplateComp -and $ctype -eq "entGarmentSkinnedMeshComponent" -and $meshPath -match "(t1_|t2_|l1_|s1_)") {
            $garmentTemplateComp = Deep-Clone $comp
            $garmentTemplateChunk = Deep-Clone $chunk
        }

        if ($cname -eq "AppearanceProxyMesh" -or $meshPath -match "gang__valentinos_ma__mq025__el_cesar") { continue }
        if ($meshPath -match "(i1_090_|i1_092_|i1_108_|cyberware|a0_005_|hx_755_|t1_|t2_|l1_|s1_)") { continue }

        if ($meshPath -match "hh_036_ma__high_tight") {
            foreach ($o in @($comp, $chunk)) {
                $o.mesh.DepotPath.'$value' = "base\characters\common\hair\hh_045_ma__short_spiked\hh_045_ma__short_spiked.mesh"
                $o.mesh.DepotPath.'$storage' = "string"
                $o.meshAppearance.'$value' = "black_carbon"
            }
        }

        if ($meshPath -match "t0_000_ma_base__full\.mesh") {
            $hasBaseBody = $true
            foreach ($o in @($comp, $chunk)) {
                $o.meshAppearance.'$value' = "npc_07_pale_valentino"
                $o.chunkMask = $bodySkinMask.ToString()
            }
        }

        $newIdx = $keptComponents.Add($comp)
        $keptChunks.Add($chunk) | Out-Null
        if ($ctype -eq "entVisualControllerComponent") { $visualCtrlIndex = $newIdx }
    }

    if ($null -eq $garmentTemplateComp) { throw "No garment template found in _mq025__el_cesar." }

    $garments = @()
    if (-not $hasBaseBody) {
        $garments += @{ Name = "david_body_base"; Mesh = "base\characters\common\base_bodies\man_average\t0_000_ma_base__full.mesh"; App = "npc_07_pale_valentino"; Mask = $bodySkinMask.ToString(); Cruid = "920760000000000101" }
    }
    $garments += @(
        @{ Name = "david_edgerunners_jacket"; Mesh = "base\characters\garment\player_equipment\torso\t2_161_jacket__edgerunners\t2_161_pma_jacket__edgerunners.mesh"; App = "default"; Mask = "18446744073709551615"; Cruid = "920760000000000102" },
        @{ Name = "david_black_shirt";        Mesh = "base\characters\garment\citizen_casual\torso\t1_041_tshirt__sleeveless\t1_041_ma_tshirt__sleeveless.mesh"; App = "black";   Mask = "18446744073709551615"; Cruid = "920760000000000103" },
        @{ Name = "david_black_pants";        Mesh = "base\characters\garment\citizen_casual\legs\l1_091_pants__silverhand\l1_091_ma_pants__silverhand.mesh";    App = "black";   Mask = "18446744073709551615"; Cruid = "920760000000000104" },
        @{ Name = "david_black_boots";        Mesh = "base\characters\garment\gang_wraiths\feet\s1_066_boot__bovver\s1_066_ma_boot__bovver.mesh";               App = "black";   Mask = "18446744073709551615"; Cruid = "920760000000000105" }
    )

    foreach ($g in $garments) {
        $pair = New-ClonedGarmentPair -TemplateComp $garmentTemplateComp -TemplateChunk $garmentTemplateChunk `
            -CompName $g.Name -MeshPath $g.Mesh -MeshApp $g.App -ChunkMask $g.Mask -Cruid $g.Cruid -NextHandleId ([ref]$nextHandleId) -BindToRoot $true
        $keptComponents.Add($pair[0]) | Out-Null
        $keptChunks.Add($pair[1]) | Out-Null
    }

    Finalize-AppAppearance -AppObj $appObj -TargetAppearanceName "david_martinez" `
        -KeptComponents $keptComponents -KeptChunks $keptChunks -VisualCtrlIndex $visualCtrlIndex

    $jsonOut = $appObj | ConvertTo-Json -Depth 100
    [System.IO.File]::WriteAllText($OutAppJsonPath, $jsonOut, (New-Object System.Text.UTF8Encoding($false)))
}

function Build-SolidWhiteMlsetupJson {
    param(
        [string]$SourceMlsetupJsonPath,
        [string]$OutMlsetupJsonPath,
        [string]$ColorScale = "2898f2_null"
    )
    $mlObj = Get-Content -LiteralPath $SourceMlsetupJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $layers = @($mlObj.Data.RootChunk.layers)
    if ($layers.Count -lt 1) { throw "No layers in '$SourceMlsetupJsonPath'." }

    # Layer 0 = full-coverage plain solid fabric ($ColorScale); disable all overlay/camo/stripe/logo/dirt layers.
    $l0 = $layers[0]
    $l0.opacity = 1
    $l0.material.DepotPath.'$value' = "base\surfaces\materials\fabric\cotton_shirt\cotton_shirt_clean_02_30.mltemplate"
    $l0.material.DepotPath.'$storage' = "string"
    $l0.colorScale.'$value' = $ColorScale
    $l0.microblend.DepotPath.'$value' = "base\surfaces\microblends\default.xbm"
    $l0.microblend.DepotPath.'$storage' = "string"
    for ($i = 1; $i -lt $layers.Count; $i++) {
        $layers[$i].opacity = 0
        $layers[$i].microblend.DepotPath.'$value' = "base\surfaces\microblends\default.xbm"
        $layers[$i].microblend.DepotPath.'$storage' = "string"
    }

    $jsonOut = $mlObj | ConvertTo-Json -Depth 100
    [System.IO.File]::WriteAllText($OutMlsetupJsonPath, $jsonOut, (New-Object System.Text.UTF8Encoding($false)))
}

function Bake-HoodTuckedHairMeshJson {
    param([string]$MeshJsonPath)
    $meshObj = Get-Content -LiteralPath $MeshJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $blob = $meshObj.Data.RootChunk.renderResourceBlob.Data
    $h = $blob.header
    $renderBytes = [Convert]::FromBase64String([string]$blob.renderBuffer.Bytes)

    $chunkInfos = @($h.renderChunkInfos)
    $nChunks = $chunkInfos.Count
    $chunkVerts = New-Object 'int[]' $nChunks
    $chunkLodMasks = New-Object 'int[]' $nChunks
    $chunkPosOffsets = New-Object 'int[]' $nChunks
    $chunkPosStrides = New-Object 'int[]' $nChunks
    for ($c = 0; $c -lt $nChunks; $c++) {
        $ci = $chunkInfos[$c]
        $chunkVerts[$c] = [int]$ci.numVertices
        $chunkLodMasks[$c] = [int]$ci.lodMask
        $chunkPosOffsets[$c] = [int]$ci.chunkVertices.byteOffsets.Elements[0]
        $chunkPosStrides[$c] = [int]$ci.chunkVertices.vertexLayout.slotStrides.Elements[0]
    }

    $res = [Cb2076HoodHairTuckBaker]::Tuck(
        $renderBytes,
        [double]$h.quantizationScale.X, [double]$h.quantizationScale.Y, [double]$h.quantizationScale.Z,
        [double]$h.quantizationOffset.X, [double]$h.quantizationOffset.Y, [double]$h.quantizationOffset.Z,
        $chunkVerts, $chunkLodMasks, $chunkPosOffsets, $chunkPosStrides
    )

    Write-Host ("  - Hood-tucked lucy_hair.mesh: modifiedVerts={0}, LOD0 minY={1:F4}, maxZ={2:F4}, maxAbsX={3:F4}" -f $res.ModifiedVerts, $res.Lod0MinY, $res.Lod0MaxZ, $res.Lod0MaxAbsX)
    if ($res.ModifiedVerts -le 0) {
        throw "Hood hair tuck produced 0 modified vertices."
    }
    if ($res.Lod0MinY -lt -0.146 -or $res.Lod0MaxZ -gt 1.761 -or $res.Lod0MaxAbsX -gt 0.111) {
        throw ("Hood hair tuck LOD0 bounds exceeded target (minY={0:F4}, maxZ={1:F4}, maxAbsX={2:F4})." -f $res.Lod0MinY, $res.Lod0MaxZ, $res.Lod0MaxAbsX)
    }

    $blob.renderBuffer.Bytes = [Convert]::ToBase64String($renderBytes)
    $jsonOut = $meshObj | ConvertTo-Json -Depth 100
    [System.IO.File]::WriteAllText($MeshJsonPath, $jsonOut, (New-Object System.Text.UTF8Encoding($false)))
}

function Build-PureBlackMaineJacketMlsetupJson {
    param([string]$SourceMlsetupJsonPath, [string]$OutMlsetupJsonPath)
    $mlObj = Get-Content -LiteralPath $SourceMlsetupJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $layers = @($mlObj.Data.RootChunk.layers)
    if ($layers.Count -lt 1) { throw "No layers in '$SourceMlsetupJsonPath'." }

    for ($i = 0; $i -lt $layers.Count; $i++) {
        $l = $layers[$i]
        $matPath = [string]$l.material.DepotPath.'$value'
        if ($matPath -match "denim_camo_01_30") {
            $l.material.DepotPath.'$value' = "base\surfaces\materials\fabric\denim\denim_clean_01_30.mltemplate"
            $l.material.DepotPath.'$storage' = "string"
        }
        if ($matPath -match "(dust_light|dirt_universal)") {
            $l.opacity = 0
        } elseif ($l.opacity -gt 0) {
            $l.colorScale.'$value' = "3eaf77_null"
        }
    }

    $jsonOut = $mlObj | ConvertTo-Json -Depth 100
    [System.IO.File]::WriteAllText($OutMlsetupJsonPath, $jsonOut, (New-Object System.Text.UTF8Encoding($false)))
}

function Build-PatchedMlsetupMeshJson {
    param(
        [string]$SourceMeshJsonPath,
        [string]$OutMeshJsonPath,
        [int]$MaterialIndex,
        [string]$NewMlsetupDepotPath
    )
    $meshObj = Get-Content -LiteralPath $SourceMeshJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $mats = @($meshObj.Data.RootChunk.localMaterialBuffer.materials)
    if ($MaterialIndex -ge $mats.Count) {
        throw "MaterialIndex $MaterialIndex out of range ($($mats.Count)) in '$SourceMeshJsonPath'."
    }
    $patched = $false
    foreach ($v in @($mats[$MaterialIndex].values)) {
        if ($null -ne $v.PSObject.Properties["MultilayerSetup"] -and $null -ne $v.MultilayerSetup) {
            $v.MultilayerSetup.DepotPath.'$value' = $NewMlsetupDepotPath
            $v.MultilayerSetup.DepotPath.'$storage' = "string"
            $patched = $true
        }
    }
    if (-not $patched) {
        throw "Could not find MultilayerSetup parameter on material[$MaterialIndex] in '$SourceMeshJsonPath'."
    }
    $jsonOut = $meshObj | ConvertTo-Json -Depth 100
    [System.IO.File]::WriteAllText($OutMeshJsonPath, $jsonOut, (New-Object System.Text.UTF8Encoding($false)))
}

function Set-PorcelainSkinTintValues {
    param(
        $MaterialObj,
        [int]$Red = 255,
        [int]$Green = 242,
        [int]$Blue = 236,
        [int]$Alpha = 255,
        [double]$TintScale = -0.72
    )
    $vals = New-Object System.Collections.ArrayList
    if ($null -ne $MaterialObj.PSObject.Properties["values"] -and $null -ne $MaterialObj.values) {
        foreach ($v in @($MaterialObj.values)) {
            if ($null -ne $v.PSObject.Properties["TintColor"] -or $null -ne $v.PSObject.Properties["TintScale"]) {
                continue
            }
            $vals.Add($v) | Out-Null
        }
    }
    $vals.Add([ordered]@{
        '$type' = "Color"
        TintColor = [ordered]@{
            '$type' = "Color"
            Alpha = $Alpha
            Blue = $Blue
            Green = $Green
            Red = $Red
        }
    }) | Out-Null
    $vals.Add([ordered]@{
        '$type' = "Float"
        TintScale = $TintScale
    }) | Out-Null
    Set-JsonProp -Obj $MaterialObj -Name "values" -Value @($vals)
}

function Build-PaleBodyMeshJson {
    param(
        [string]$SourceMeshJsonPath,
        [string]$OutMeshJsonPath,
        [string]$AlbedoDepotPath = ""
    )
    $meshObj = Get-Content -LiteralPath $SourceMeshJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $rc = $meshObj.Data.RootChunk
    $me = @($rc.materialEntries) | Where-Object { [string]$_.name.'$value' -eq "01_ca_pale" -and [int]$_.isLocalInstance -eq 1 } | Select-Object -First 1
    if ($null -eq $me) { throw "Could not find local materialEntry '01_ca_pale' in '$SourceMeshJsonPath'." }
    $mat = $rc.localMaterialBuffer.materials[[int]$me.index]
    Set-PorcelainSkinTintValues -MaterialObj $mat
    if (-not [string]::IsNullOrWhiteSpace($AlbedoDepotPath)) {
        $vals = New-Object System.Collections.ArrayList
        foreach ($v in @($mat.values)) {
            if ($null -ne $v.PSObject.Properties["Albedo"]) { continue }
            $vals.Add($v) | Out-Null
        }
        $vals.Add([ordered]@{
            '$type' = "rRef:ITexture"
            Albedo = [ordered]@{
                DepotPath = [ordered]@{ '$type' = "ResourcePath"; '$storage' = "string"; '$value' = $AlbedoDepotPath }
                Flags = "Default"
            }
        }) | Out-Null
        Set-JsonProp -Obj $mat -Name "values" -Value @($vals)
    }
    $jsonOut = $meshObj | ConvertTo-Json -Depth 100
    [System.IO.File]::WriteAllText($OutMeshJsonPath, $jsonOut, (New-Object System.Text.UTF8Encoding($false)))
}

function Build-HairProfileJson {
    param(
        [string]$SourceHpJsonPath,
        [string]$OutHpJsonPath,
        [array]$RootToTipStops,
        [array]$IdStops
    )
    $hpObj = Get-Content -LiteralPath $SourceHpJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $rc = $hpObj.Data.RootChunk
    $rc.sampleCount = 127

    $rtt = New-Object System.Collections.ArrayList
    foreach ($s in $RootToTipStops) {
        $rtt.Add([ordered]@{
            '$type' = "rendGradientEntry"
            color = [ordered]@{ '$type' = "Color"; Alpha = 255; Blue = [int]$s.B; Green = [int]$s.G; Red = [int]$s.R }
            value = [double]$s.V
        }) | Out-Null
    }
    $ids = New-Object System.Collections.ArrayList
    foreach ($s in $IdStops) {
        $ids.Add([ordered]@{
            '$type' = "rendGradientEntry"
            color = [ordered]@{ '$type' = "Color"; Alpha = 255; Blue = [int]$s.B; Green = [int]$s.G; Red = [int]$s.R }
            value = [double]$s.V
        }) | Out-Null
    }
    Set-JsonProp -Obj $rc -Name "gradientEntriesRootToTip" -Value @($rtt)
    Set-JsonProp -Obj $rc -Name "gradientEntriesID" -Value @($ids)

    $jsonOut = $hpObj | ConvertTo-Json -Depth 100
    [System.IO.File]::WriteAllText($OutHpJsonPath, $jsonOut, (New-Object System.Text.UTF8Encoding($false)))
}

function Build-CustomHairMeshJson {
    param(
        [string]$SourceMeshJsonPath,
        [string]$OutMeshJsonPath,
        [string]$MaterialEntryName,
        [string]$HairProfileDepotPath
    )
    $meshObj = Get-Content -LiteralPath $SourceMeshJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $rc = $meshObj.Data.RootChunk
    $me = @($rc.materialEntries) | Where-Object { [string]$_.name.'$value' -eq $MaterialEntryName } | Select-Object -First 1
    if ($null -eq $me) { throw "Could not find materialEntry '$MaterialEntryName' in '$SourceMeshJsonPath'." }

    $mats = New-Object System.Collections.ArrayList
    foreach ($m in @($rc.localMaterialBuffer.materials)) { $mats.Add($m) | Out-Null }
    $newIdx = $mats.Count
    $mats.Add([ordered]@{
        '$type' = "CMaterialInstance"
        audioTag = [ordered]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "None" }
        baseMaterial = [ordered]@{
            DepotPath = [ordered]@{ '$type' = "ResourcePath"; '$storage' = "string"; '$value' = "base\characters\common\hair\textures\hair_profiles\_master__long_bright.mi" }
            Flags = "Default"
        }
        cookingPlatform = "PLATFORM_None"
        enableMask = 0
        metadata = $null
        resourceVersion = 4
        values = @(
            [ordered]@{
                '$type' = "rRef:CHairProfile"
                HairProfile = [ordered]@{
                    DepotPath = [ordered]@{ '$type' = "ResourcePath"; '$storage' = "string"; '$value' = $HairProfileDepotPath }
                    Flags = "Default"
                }
            }
        )
    }) | Out-Null

    $rc.localMaterialBuffer.materials = @($mats)
    $me.isLocalInstance = 1
    $me.index = $newIdx

    $jsonOut = $meshObj | ConvertTo-Json -Depth 100
    [System.IO.File]::WriteAllText($OutMeshJsonPath, $jsonOut, (New-Object System.Text.UTF8Encoding($false)))
}

function Build-RebeccaJacketMlsetupJson {
    param([string]$SourceMlsetupJsonPath, [string]$OutMlsetupJsonPath)
    $mlObj = Get-Content -LiteralPath $SourceMlsetupJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $layers = @($mlObj.Data.RootChunk.layers)
    if ($layers.Count -lt 20) { throw "Expected 20 layers in '$SourceMlsetupJsonPath', got $($layers.Count)." }

    # Zero grime, scratches, edgewear & dirt (L3, L16, L18, L19).
    foreach ($zi in @(3, 16, 18, 19)) {
        $layers[$zi].opacity = 0
    }
    # Clean charcoal trim & padding (L0, L2, L4, L13).
    foreach ($ci in @(0, 2, 4, 13)) {
        $layers[$ci].opacity = 1
        $layers[$ci].colorScale.'$value' = "3eaf77_null"
    }
    # Bright clean teal-cyan outer jacket shell (L5, L6, L7, L8, L9, L15, L17).
    foreach ($ti in @(5, 7, 9, 15)) {
        $layers[$ti].opacity = 1
        $layers[$ti].colorScale.'$value' = "fcf1b4_null"
    }
    foreach ($ti in @(6, 8, 17)) {
        $layers[$ti].opacity = 1
        $layers[$ti].colorScale.'$value' = "4f3b25_null"
    }
    # Vivid crimson accent panels/straps (L1, L11).
    foreach ($ai in @(1, 11)) {
        $layers[$ai].opacity = 1
        $layers[$ai].colorScale.'$value' = "c2162c_null"
    }

    $jsonOut = $mlObj | ConvertTo-Json -Depth 100
    [System.IO.File]::WriteAllText($OutMlsetupJsonPath, $jsonOut, (New-Object System.Text.UTF8Encoding($false)))
}

function Build-LucyEyesTextureXbm {
    param(
        [string]$SourceXbmPath,
        [string]$TexWorkDir,
        [string]$OutXbmPath
    )
    if (-not (Test-Path -LiteralPath $TexWorkDir)) { New-Item -ItemType Directory -Path $TexWorkDir -Force | Out-Null }
    $workXbm = Join-Path $TexWorkDir "lucy_eyes_d01.xbm"
    $workPng = Join-Path $TexWorkDir "lucy_eyes_d01.png"
    Copy-Item -LiteralPath $SourceXbmPath -Destination $workXbm -Force

    Invoke-Wkit -Arguments @("export", $workXbm, "-o", $TexWorkDir, "--uext", "png", "--gamepath", $GameDir) | Out-Null
    if (-not (Test-Path -LiteralPath $workPng)) { throw "Failed to export '$workXbm' to PNG." }

    Add-Type -AssemblyName System.Drawing
    $bmp = [System.Drawing.Bitmap]::new($workPng)
    try {
        $cx = 255.0; $cy = 255.0
        for ($y = 0; $y -lt $bmp.Height; $y++) {
            for ($x = 0; $x -lt $bmp.Width; $x++) {
                $dx = $x - $cx; $dy = $y - $cy
                $r = [Math]::Sqrt($dx * $dx + $dy * $dy)
                if ($r -gt 172.0) { continue }
                if ($r -le 28.0) {
                    $bmp.SetPixel($x, $y, [System.Drawing.Color]::FromArgb(255, 16, 12, 28))
                } elseif ($r -le 88.0) {
                    # Original bright anime gradient: luminous cyan upper/inner -> pastel lavender mid -> bright rose-pink lower/outer + deep limbal ring.
                    $tRad = ($r - 28.0) / 60.0
                    $tVert = [Math]::Max(0.0, [Math]::Min(1.0, ($dy + 88.0) / 176.0))
                    $mix = 0.55 * $tVert + 0.45 * $tRad
                    if ($mix -lt 0.5) {
                        $u = $mix * 2.0
                        $rr = [int][Math]::Round(96 + (192 - 96) * $u)
                        $gg = [int][Math]::Round(240 + (158 - 240) * $u)
                        $bb = [int][Math]::Round(255 + (255 - 255) * $u)
                    } else {
                        $u = ($mix - 0.5) * 2.0
                        $rr = [int][Math]::Round(192 + (255 - 192) * $u)
                        $gg = [int][Math]::Round(158 + (154 - 158) * $u)
                        $bb = [int][Math]::Round(255 + (218 - 255) * $u)
                    }
                    if ($r -gt 81.0) {
                        $lim = ($r - 81.0) / 7.0
                        $rr = [int][Math]::Round($rr * (1.0 - 0.55 * $lim) + 52 * 0.55 * $lim)
                        $gg = [int][Math]::Round($gg * (1.0 - 0.55 * $lim) + 36 * 0.55 * $lim)
                        $bb = [int][Math]::Round($bb * (1.0 - 0.55 * $lim) + 92 * 0.55 * $lim)
                    }
                    $bmp.SetPixel($x, $y, [System.Drawing.Color]::FromArgb(255, $rr, $gg, $bb))
                } else {
                    # Crisp bright clean white sclera with soft outer edge shading.
                    $sFade = [Math]::Max(0.0, ($r - 150.0) / 22.0)
                    $sv = [int][Math]::Round(248 - 18 * $sFade)
                    $bmp.SetPixel($x, $y, [System.Drawing.Color]::FromArgb(255, $sv, $sv, [Math]::Min(255, $sv + 4)))
                }
            }
        }
        $g = [System.Drawing.Graphics]::FromImage($bmp)
        $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
        $wBrush = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(245, 255, 255, 255))
        $g.FillEllipse($wBrush, 236, 234, 15, 15)
        $g.FillEllipse($wBrush, 263, 261, 7, 7)
        $wBrush.Dispose()
        $g.Dispose()

        $tmpPng = Join-Path $TexWorkDir "lucy_eyes_d01_painted.png"
        $bmp.Save($tmpPng, [System.Drawing.Imaging.ImageFormat]::Png)
    } finally {
        $bmp.Dispose()
    }
    Move-Item -LiteralPath (Join-Path $TexWorkDir "lucy_eyes_d01_painted.png") -Destination $workPng -Force
    Invoke-Wkit -Arguments @("import", $workPng, "-o", $TexWorkDir, "-k") | Out-Null
    Copy-Item -LiteralPath $workXbm -Destination $OutXbmPath -Force
    Write-Host "  - Built lucy_eyes_d01.xbm (512x512 luminous cyan-lavender-pink iris + crisp white sclera, r<=172)"
}

function Build-LucyMakeupEyesTextureXbm {
    param(
        [string]$SourceXbmPath,
        [string]$TexWorkDir,
        [string]$OutXbmPath
    )
    if (-not (Test-Path -LiteralPath $TexWorkDir)) { New-Item -ItemType Directory -Path $TexWorkDir -Force | Out-Null }
    $workXbm = Join-Path $TexWorkDir "lucy_makeup_eyes_d01.xbm"
    $workPng = Join-Path $TexWorkDir "lucy_makeup_eyes_d01.png"
    Copy-Item -LiteralPath $SourceXbmPath -Destination $workXbm -Force

    Invoke-Wkit -Arguments @("export", $workXbm, "-o", $TexWorkDir, "--uext", "png", "--gamepath", $GameDir) | Out-Null
    if (-not (Test-Path -LiteralPath $workPng)) { throw "Failed to export '$workXbm' to PNG." }

    Add-Type -AssemblyName System.Drawing
    $bmp = [System.Drawing.Bitmap]::new(256, 256, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    try {
        # Paint crisp bright crimson-magenta anime under-eye/lower-lid curve inside X=[76..204], Y=[126..166] (zero black upper cat-eye wing).
        for ($y = 126; $y -le 166; $y++) {
            for ($x = 76; $x -le 204; $x++) {
                $u = ($x - 140.0) / 64.0
                $curveY = 152.0 - 14.0 * ($u * $u)
                $dist = [Math]::Abs($y - $curveY)
                $halfW = 7.5 * (1.0 - 0.55 * ($u * $u))
                if ($dist -lt $halfW) {
                    $alphaF = [Math]::Pow(1.0 - ($dist / $halfW), 0.75) * (1.0 - 0.35 * ($u * $u))
                    $a = [Math]::Max(0, [Math]::Min(255, [int][Math]::Round($alphaF * 235.0)))
                    $bmp.SetPixel($x, $y, [System.Drawing.Color]::FromArgb($a, 220, 28, 62))
                }
            }
        }
        $bmp.Save($workPng, [System.Drawing.Imaging.ImageFormat]::Png)
    } finally {
        $bmp.Dispose()
    }
    Invoke-Wkit -Arguments @("import", $workPng, "-o", $TexWorkDir, "-k") | Out-Null
    Copy-Item -LiteralPath $workXbm -Destination $OutXbmPath -Force
    Write-Host "  - Built lucy_makeup_eyes_d01.xbm (256x256 crimson-magenta RGB(220,28,62) under-eye liner, zero black wing)"
}

function Build-RebeccaBodyTextureXbm {
    param(
        [string]$SourceXbmPath,
        [string]$TexWorkDir,
        [string]$OutXbmPath
    )
    if (-not (Test-Path -LiteralPath $TexWorkDir)) { New-Item -ItemType Directory -Path $TexWorkDir -Force | Out-Null }
    $workXbm = Join-Path $TexWorkDir "rebecca_body_d01.xbm"
    $workPng = Join-Path $TexWorkDir "rebecca_body_d01.png"
    Copy-Item -LiteralPath $SourceXbmPath -Destination $workXbm -Force

    Invoke-Wkit -Arguments @("export", $workXbm, "-o", $TexWorkDir, "--uext", "png", "--gamepath", $GameDir) | Out-Null
    if (-not (Test-Path -LiteralPath $workPng)) { throw "Failed to export '$workXbm' to PNG." }

    Add-Type -AssemblyName System.Drawing
    $bmp = [System.Drawing.Bitmap]::new($workPng)
    try {
        $g = [System.Drawing.Graphics]::FromImage($bmp)
        $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
        $neonPink = [System.Drawing.Color]::FromArgb(245, 235, 20, 125)
        $penThin = [System.Drawing.Pen]::new($neonPink, 3.0)
        $penBold = [System.Drawing.Pen]::new($neonPink, 4.0)
        $brush = [System.Drawing.SolidBrush]::new($neonPink)

        # Front collarbone minimalist cyber-circuit accents (verified UV X=[320..491], Y=[108..158]).
        $g.DrawLine($penBold, 342, 126, 384, 134)
        $g.DrawLine($penBold, 468, 126, 426, 134)
        $g.DrawLine($penThin, 355, 138, 392, 145)
        $g.DrawLine($penThin, 455, 138, 418, 145)
        $g.FillEllipse($brush, 382, 131, 6, 6)
        $g.FillEllipse($brush, 422, 131, 6, 6)

        # Right forearm minimalist cyber-circuit stripes (verified UV X=[37..216], Y=[178..371]).
        $g.DrawLine($penBold, 78, 236, 174, 248)
        $g.DrawLine($penThin, 82, 252, 166, 262)
        $g.DrawLine($penThin, 118, 256, 118, 294)
        $g.FillEllipse($brush, 115, 292, 7, 7)

        # Left forearm minimalist cyber-circuit stripes (verified UV X=[39..218], Y=[690..882]).
        $g.DrawLine($penBold, 80, 748, 176, 760)
        $g.DrawLine($penThin, 84, 764, 168, 774)
        $g.DrawLine($penThin, 120, 768, 120, 806)
        $g.FillEllipse($brush, 117, 804, 7, 7)

        # Right outer thigh minimalist cyber-circuit chevron (verified UV X=[811..875], Y=[93..189]).
        $g.DrawLine($penBold, 824, 116, 862, 134)
        $g.DrawLine($penBold, 862, 134, 828, 166)
        $g.DrawLine($penThin, 834, 112, 864, 126)
        $g.FillEllipse($brush, 825, 163, 7, 7)

        # Left outer thigh minimalist cyber-circuit chevron (verified UV X=[721..785], Y=[605..701]).
        $g.DrawLine($penBold, 734, 628, 772, 646)
        $g.DrawLine($penBold, 772, 646, 738, 678)
        $g.DrawLine($penThin, 744, 624, 774, 638)
        $g.FillEllipse($brush, 735, 675, 7, 7)

        $penThin.Dispose(); $penBold.Dispose(); $brush.Dispose(); $g.Dispose()
        $tmpPng = Join-Path $TexWorkDir "rebecca_body_d01_painted.png"
        $bmp.Save($tmpPng, [System.Drawing.Imaging.ImageFormat]::Png)
    } finally {
        $bmp.Dispose()
    }
    Move-Item -LiteralPath (Join-Path $TexWorkDir "rebecca_body_d01_painted.png") -Destination $workPng -Force
    Invoke-Wkit -Arguments @("import", $workPng, "-o", $TexWorkDir, "-k") | Out-Null
    Copy-Item -LiteralPath $workXbm -Destination $OutXbmPath -Force
    Write-Host "  - Built rebecca_body_d01.xbm (1024x1024 neon-pink RGB(235,20,125) minimalist cyber-circuit accents)"
}

function Build-PaleSeamfixMeshJson {
    param([string]$SourceMeshJsonPath, [string]$OutMeshJsonPath)
    $meshObj = Get-Content -LiteralPath $SourceMeshJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $rc = $meshObj.Data.RootChunk
    $preloads = @($rc.preloadLocalMaterialInstances)
    if ($preloads.Count -lt 2) { throw "Expected at least 2 preloadLocalMaterialInstances in '$SourceMeshJsonPath', got $($preloads.Count)." }
    for ($i = 0; $i -lt $preloads.Count; $i++) {
        $d = $preloads[$i].Data
        $d.baseMaterial.DepotPath.'$value' = "base\characters\common\skin\character_mat_instance\female\body\female_01_ca_pale.mi"
        $d.baseMaterial.DepotPath.'$storage' = "string"
        Set-PorcelainSkinTintValues -MaterialObj $d
    }
    $jsonOut = $meshObj | ConvertTo-Json -Depth 100
    [System.IO.File]::WriteAllText($OutMeshJsonPath, $jsonOut, (New-Object System.Text.UTF8Encoding($false)))
}

function Build-KiwiEyeTextureXbm {
    param(
        [string]$SourceXbmPath,
        [string]$EyeTexWorkDir,
        [string]$OutXbmPath
    )
    if (-not (Test-Path -LiteralPath $EyeTexWorkDir)) {
        New-Item -ItemType Directory -Path $EyeTexWorkDir -Force | Out-Null
    }
    $workXbm = Join-Path $EyeTexWorkDir "kiwi_eyes_d01.xbm"
    $workPng = Join-Path $EyeTexWorkDir "kiwi_eyes_d01.png"
    Copy-Item -LiteralPath $SourceXbmPath -Destination $workXbm -Force

    Invoke-Wkit -Arguments @("export", $workXbm, "-o", $EyeTexWorkDir, "--uext", "png", "--gamepath", $GameDir) | Out-Null
    if (-not (Test-Path -LiteralPath $workPng)) {
        throw "Failed to export '$workXbm' to PNG at '$workPng'."
    }

    Add-Type -AssemblyName System.Drawing
    $bmp = [System.Drawing.Bitmap]::new($workPng)
    $scleraCount = 0
    $scleraRSum = 0L; $scleraGSum = 0L; $scleraBSum = 0L
    $pinkIrisCount = 0
    $pupilCount = 0
    try {
        for ($y = 0; $y -lt $bmp.Height; $y++) {
            for ($x = 0; $x -lt $bmp.Width; $x++) {
                $px = $bmp.GetPixel($x, $y)
                $r = [int]$px.R; $g = [int]$px.G; $b = [int]$px.B
                if ($r -lt 25 -and $g -lt 25 -and $b -lt 25) {
                    $pupilCount++
                } elseif ($r -gt 150 -and $b -gt 120 -and ($r - $g) -gt 60) {
                    $pinkIrisCount++
                } elseif ($r -gt 90 -and $g -gt 85 -and $b -gt 75 -and [Math]::Abs($r - $b) -lt 45 -and ($r - $g) -lt 35) {
                    # Shift ONLY neutral sclera pixels to bright light pastel yellow (~rgb(235, 228, 165)), leaving pink iris & pupil untouched.
                    $nr = [Math]::Min(255, [int][Math]::Round($r * 1.66))
                    $ng = [Math]::Min(255, [int][Math]::Round($g * 1.61))
                    $nb = [Math]::Min(255, [int][Math]::Round($b * 1.15))
                    $bmp.SetPixel($x, $y, [System.Drawing.Color]::FromArgb($px.A, $nr, $ng, $nb))
                    $scleraCount++
                    $scleraRSum += $nr; $scleraGSum += $ng; $scleraBSum += $nb
                }
            }
        }
        $tmpPng = Join-Path $EyeTexWorkDir "kiwi_eyes_d01_tinted.png"
        $bmp.Save($tmpPng, [System.Drawing.Imaging.ImageFormat]::Png)
    } finally {
        $bmp.Dispose()
    }
    Move-Item -LiteralPath (Join-Path $EyeTexWorkDir "kiwi_eyes_d01_tinted.png") -Destination $workPng -Force

    if ($scleraCount -lt 1000 -or $pinkIrisCount -lt 100 -or $pupilCount -lt 100) {
        throw "Unexpected kiwi_eyes_d01 pixel counts (sclera=$scleraCount, pinkIris=$pinkIrisCount, pupil=$pupilCount)."
    }
    $avgR = [int]($scleraRSum / $scleraCount)
    $avgG = [int]($scleraGSum / $scleraCount)
    $avgB = [int]($scleraBSum / $scleraCount)
    Write-Host ("  - kiwi_eyes_d01.xbm tinted: scleraAvg=rgb({0},{1},{2}) ({3} px), pinkIris={4} px untouched, pupil={5} px untouched" -f $avgR, $avgG, $avgB, $scleraCount, $pinkIrisCount, $pupilCount)

    Invoke-Wkit -Arguments @("import", $workPng, "-o", $EyeTexWorkDir, "-k") | Out-Null
    Copy-Item -LiteralPath $workXbm -Destination $OutXbmPath -Force
}

function Build-LucyAppJson {
    param([string]$ArasakaWaAppJsonPath, [string]$OutAppJsonPath, $HairDangleTemplate, [switch]$WearDavidJacket)
    $sliced = [Cb2076CastAppJsonSlicer]::ExtractSingleAppearanceAppJson($ArasakaWaAppJsonPath, "netrunner__lvl2_01")
    $appObj = $sliced | ConvertFrom-Json
    $appDef = $appObj.Data.RootChunk.appearances[0].Data
    $origComponents = @($appDef.components)
    $origChunks = @($appDef.compiledData.Data.Chunks)
    if ($origComponents.Count -ne $origChunks.Count) {
        throw "Component/Chunk mismatch in netrunner__lvl2_01 ($($origComponents.Count) vs $($origChunks.Count))."
    }

    $nextHandleId = (Get-MaxHandleId -AppDef $appDef) + 100
    $keptComponents = New-Object System.Collections.ArrayList
    $keptChunks = New-Object System.Collections.ArrayList
    $garmentTemplateComp = $null
    $garmentTemplateChunk = $null
    $faceSkinnedTemplateComp = $null
    $faceSkinnedTemplateChunk = $null
    $visualCtrlIndex = -1

    for ($idx = 0; $idx -lt $origComponents.Count; $idx++) {
        $comp = $origComponents[$idx]
        $chunk = $origChunks[$idx]
        $ctype = [string]$comp.'$type'
        $cname = if ($null -ne $comp.PSObject.Properties["name"] -and $null -ne $comp.name) { [string]$comp.name.'$value' } else { "" }
        $meshPath = if ($null -ne $comp.PSObject.Properties["mesh"] -and $null -ne $comp.mesh -and $null -ne $comp.mesh.DepotPath) { [string]$comp.mesh.DepotPath.'$value' } else { "" }

        if ($null -eq $garmentTemplateComp -and $ctype -eq "entGarmentSkinnedMeshComponent" -and $meshPath -match "t0_005_wa_body__t_bug") {
            $garmentTemplateComp = Deep-Clone $comp
            $garmentTemplateChunk = Deep-Clone $chunk
        }
        if ($null -eq $faceSkinnedTemplateComp -and $ctype -eq "entSkinnedMeshComponent" -and $meshPath -match "he_096_wa_a__young\.mesh") {
            $faceSkinnedTemplateComp = Deep-Clone $comp
            $faceSkinnedTemplateChunk = Deep-Clone $chunk
        }

        # Drop proxy mesh, Arasaka cyberdeck rig/meshes, visor/headgear, gloves, sneakers, and old t_bug suit.
        if ($cname -eq "AppearanceProxyMesh" -or $cname -eq "cyberdeck_setup" -or $cname -eq "Slot0008") { continue }
        if ($meshPath -match "(proxy\\|q108_cyberdeck|i1_121_|h1_048_|h1_015_|s1_068_|g1_014_|t0_005_wa_body__t_bug)") { continue }

        # Swap face_rig + head/eyes/teeth/brows to Western/European pwa head stack (h081, h072, h073, h154, h105).
        if ($cname -eq "face_rig") {
            foreach ($o in @($comp, $chunk)) {
                $o.rig.DepotPath.'$value' = "base\characters\head\player_base_heads\player_female_average\h0_000_pwa_c__basehead\h0_000_pwa_c__basehead_skeleton.rig"
                $o.rig.DepotPath.'$storage' = "string"
                $o.facialSetup.DepotPath.'$value' = "base\characters\head\pma\h0_001_ma_c__player\h0_001_ma_c__player_rigsetup.facialsetup"
                $o.facialSetup.DepotPath.'$storage' = "string"
            }
        }
        if ($meshPath -match "h0_096_wa_a__young\.mesh") {
            foreach ($o in @($comp, $chunk)) {
                $o.name.'$value' = "lucy_head"
                $o.mesh.DepotPath.'$value' = "base\characters\appearances\edgerunners2076\lucy_head.mesh"
                $o.mesh.DepotPath.'$storage' = "string"
                $o.meshAppearance.'$value' = "01_ca_pale"
            }
        }
        if ($meshPath -match "he_096_wa_a__young\.mesh") {
            foreach ($o in @($comp, $chunk)) {
                $o.name.'$value' = "lucy_eyes"
                $o.mesh.DepotPath.'$value' = "base\characters\appearances\edgerunners2076\lucy_eyes.mesh"
                $o.mesh.DepotPath.'$storage' = "string"
                $o.meshAppearance.'$value' = "gradient_grey"
            }
        }
        if ($meshPath -match "ht_096_wa_a__young\.mesh") {
            foreach ($o in @($comp, $chunk)) {
                $o.name.'$value' = "lucy_teeth"
                $o.mesh.DepotPath.'$value' = "base\characters\appearances\edgerunners2076\lucy_teeth.mesh"
                $o.mesh.DepotPath.'$storage' = "string"
                $o.meshAppearance.'$value' = "teeth_001"
            }
        }
        if ($meshPath -match "heb_096_wa_a__young\.mesh") {
            foreach ($o in @($comp, $chunk)) {
                $o.name.'$value' = "lucy_brows"
                $o.mesh.DepotPath.'$value' = "base\characters\appearances\edgerunners2076\lucy_brows.mesh"
                $o.mesh.DepotPath.'$storage' = "string"
                $o.meshAppearance.'$value' = "blue_sapphire__03"
            }
        }
        if ($meshPath -match "t0_000_wa_base__full\.mesh") {
            foreach ($o in @($comp, $chunk)) {
                $o.mesh.DepotPath.'$value' = "base\characters\appearances\edgerunners2076\edgerunners_wa_body_pale.mesh"
                $o.mesh.DepotPath.'$storage' = "string"
                $o.meshAppearance.'$value' = "01_ca_pale"
                # Zero-clipping Night Run body mask: keeps ONLY neck (1) + hands (10) across all 4 LODs (hides chest/torso/hips/thighs/calves/ankles/feet/arms).
                $o.chunkMask = "18446735299101856770"
            }
        }

        $newIdx = $keptComponents.Add($comp)
        $keptChunks.Add($chunk) | Out-Null
        if ($ctype -eq "entVisualControllerComponent") { $visualCtrlIndex = $newIdx }
    }

    if ($null -eq $garmentTemplateComp) { throw "No garment template found in netrunner__lvl2_01." }
    if ($null -eq $faceSkinnedTemplateComp) { throw "No entSkinnedMeshComponent template found in netrunner__lvl2_01." }

    # Lucy hair_dangle rig (bound to real animated root so hair never vanishes < 3m) + Hairstyle #16 + 35_silver_rose.
    $hdPair = New-HairDanglePair -TemplateComp $HairDangleTemplate.Comp -TemplateChunk $HairDangleTemplate.Chunk `
        -RigDepotPath "base\characters\common\hair\hh_011_wa__demo\hh_011_wa__demo_dangle_skeleton.rig" `
        -GraphDepotPath "base\characters\common\hair\hh_011_wa__demo\hh_011_wa__demo_dangle.animgraph" `
        -ParentBindName "root" -Cruid "920760000000000210" -NextHandleId ([ref]$nextHandleId)
    $keptComponents.Add($hdPair[0]) | Out-Null
    $keptChunks.Add($hdPair[1]) | Out-Null

    $hairMeshDepot = if ($WearDavidJacket) {
        "base\characters\appearances\edgerunners2076\lucy_hair_open.mesh"
    } else {
        "base\characters\appearances\edgerunners2076\lucy_hair.mesh"
    }
    $hairPair = New-ClonedGarmentPair -TemplateComp $faceSkinnedTemplateComp -TemplateChunk $faceSkinnedTemplateChunk `
        -CompName "lucy_hair_demo" `
        -MeshPath $hairMeshDepot `
        -MeshApp "silver_rose" -ChunkMask "18446744073709551615" -Cruid "920760000000000201" `
        -NextHandleId ([ref]$nextHandleId) -BindToRoot $false -BindNameOverride "hair_dangle"
    Set-MeshVisibilityProps -Comp $hairPair[0] -Chunk $hairPair[1] -AutoHideDistance 50 -LODMode "AlwaysVisible" -ForceLODLevel 0
    $keptComponents.Add($hairPair[0]) | Out-Null
    $keptChunks.Add($hairPair[1]) | Out-Null

    $faceMakeups = @(
        @{ Name = "lucy_makeup_eyes"; Mesh = "base\characters\appearances\edgerunners2076\lucy_makeup_eyes.mesh"; App = "red_05";  Mask = "18446744073709551615"; Cruid = "920760000000000206" },
        @{ Name = "lucy_makeup_lips"; Mesh = "base\characters\appearances\edgerunners2076\lucy_makeup_lips.mesh"; App = "pink_01"; Mask = "18446744073709551615"; Cruid = "920760000000000207" }
    )
    foreach ($mk in $faceMakeups) {
        $pair = New-ClonedGarmentPair -TemplateComp $faceSkinnedTemplateComp -TemplateChunk $faceSkinnedTemplateChunk `
            -CompName $mk.Name -MeshPath $mk.Mesh -MeshApp $mk.App -ChunkMask $mk.Mask -Cruid $mk.Cruid `
            -NextHandleId ([ref]$nextHandleId) -BindToRoot $false
        Set-MeshVisibilityProps -Comp $pair[0] -Chunk $pair[1] -AutoHideDistance 0
        $keptComponents.Add($pair[0]) | Out-Null
        $keptChunks.Add($pair[1]) | Out-Null
    }

    $seamPair = New-ClonedGarmentPair -TemplateComp $faceSkinnedTemplateComp -TemplateChunk $faceSkinnedTemplateChunk `
        -CompName "lucy_neck_seamfix" `
        -MeshPath "base\characters\appearances\edgerunners2076\edgerunners_wa_seamfix_pale.mesh" `
        -MeshApp "default" -ChunkMask "18446744073709551615" -Cruid "920760000000000209" `
        -NextHandleId ([ref]$nextHandleId) -BindToRoot $true
    Set-MeshVisibilityProps -Comp $seamPair[0] -Chunk $seamPair[1] -AutoHideDistance 0
    $keptComponents.Add($seamPair[0]) | Out-Null
    $keptChunks.Add($seamPair[1]) | Out-Null

    if ($WearDavidJacket) {
        # Lucy wearing David's Edgerunners jacket (hood-down un-tucked hair + fitted white inner top, no hoodie collar clip).
        $garments = @(
            @{ Name = "lucy_david_jacket"; Mesh = "base\characters\garment\player_equipment\torso\t2_161_jacket__edgerunners\t2_161_pwa_jacket__edgerunners.mesh"; App = "default"; Mask = "18446744073709551615"; Cruid = "920760000000000212" },
            @{ Name = "lucy_inner_top";    Mesh = "base\characters\appearances\edgerunners2076\lucy_top.mesh";                                                     App = "white";   Mask = "18446744073709551615"; Cruid = "920760000000000213" },
            @{ Name = "lucy_trackpants";   Mesh = "base\characters\appearances\edgerunners2076\lucy_trackpants.mesh";                                              App = "white";   Mask = "18446744073709551615"; Cruid = "920760000000000203" },
            @{ Name = "lucy_sneakers";     Mesh = "base\characters\garment\citizen_casual\feet\s1_068_shoe__sneakers\s1_068_wa_shoe__sneakers.mesh";               App = "white";   Mask = "18446744073709551615"; Cruid = "920760000000000205" }
        )
    } else {
        # Lucy Season 1 Night Run look: pastel lavender hood-up loose pullover (decal chunks 1,4,7,10 masked) + matching pastel lavender track pants + clean white sneakers.
        $garments = @(
            @{ Name = "lucy_hoodie";     Mesh = "base\characters\appearances\edgerunners2076\lucy_hoodie.mesh";                                             App = "purple"; Mask = "18446744073709550445"; Cruid = "920760000000000202" },
            @{ Name = "lucy_trackpants"; Mesh = "base\characters\appearances\edgerunners2076\lucy_trackpants.mesh";                                         App = "white";  Mask = "18446744073709551615"; Cruid = "920760000000000203" },
            @{ Name = "lucy_sneakers";   Mesh = "base\characters\garment\citizen_casual\feet\s1_068_shoe__sneakers\s1_068_wa_shoe__sneakers.mesh";          App = "white";  Mask = "18446744073709551615"; Cruid = "920760000000000205" }
        )
    }

    foreach ($g in $garments) {
        $pair = New-ClonedGarmentPair -TemplateComp $garmentTemplateComp -TemplateChunk $garmentTemplateChunk `
            -CompName $g.Name -MeshPath $g.Mesh -MeshApp $g.App -ChunkMask $g.Mask -Cruid $g.Cruid -NextHandleId ([ref]$nextHandleId) -BindToRoot $true
        $keptComponents.Add($pair[0]) | Out-Null
        $keptChunks.Add($pair[1]) | Out-Null
    }

    $targetAppName = if ($WearDavidJacket) { "lucy_david_jacket" } else { "lucy_edgerunner" }
    Finalize-AppAppearance -AppObj $appObj -TargetAppearanceName $targetAppName `
        -KeptComponents $keptComponents -KeptChunks $keptChunks -VisualCtrlIndex $visualCtrlIndex

    $jsonOut = $appObj | ConvertTo-Json -Depth 100
    [System.IO.File]::WriteAllText($OutAppJsonPath, $jsonOut, (New-Object System.Text.UTF8Encoding($false)))
}

function Bake-PwaMorphMesh {
    param(
        [string]$MeshJsonPath,
        [string]$MorphTargetJsonPath,
        [string]$OutMeshJsonPath,
        [string[]]$TargetNames,
        [double]$MinExpectedDeltaMm = 0.2,
        [double]$MaxExpectedDeltaMm = 45.0,
        [scriptblock]$PostPatchMeshObj = $null
    )
    $meshObj = Get-Content -LiteralPath $MeshJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $mtObj = Get-Content -LiteralPath $MorphTargetJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json

    $blob = $meshObj.Data.RootChunk.renderResourceBlob.Data
    $h = $blob.header
    $renderBytes = [Convert]::FromBase64String([string]$blob.renderBuffer.Bytes)

    $chunkInfos = @($h.renderChunkInfos)
    $nChunks = $chunkInfos.Count
    $chunkVerts = New-Object 'int[]' $nChunks
    $chunkLodMasks = New-Object 'int[]' $nChunks
    $chunkPosOffsets = New-Object 'int[]' $nChunks
    $chunkPosStrides = New-Object 'int[]' $nChunks
    for ($c = 0; $c -lt $nChunks; $c++) {
        $ci = $chunkInfos[$c]
        $chunkVerts[$c] = [int]$ci.numVertices
        $chunkLodMasks[$c] = [int]$ci.lodMask
        $chunkPosOffsets[$c] = [int]$ci.chunkVertices.byteOffsets.Elements[0]
        $chunkPosStrides[$c] = [int]$ci.chunkVertices.vertexLayout.slotStrides.Elements[0]
    }

    $mtb = $mtObj.Data.RootChunk.blob.Data
    $diffsBytes = [Convert]::FromBase64String([string]$mtb.diffsBuffer.Bytes)
    $mappingBytes = [Convert]::FromBase64String([string]$mtb.mappingBuffer.Bytes)

    $allTargets = @($mtObj.Data.RootChunk.targets)
    $matchedIndices = New-Object System.Collections.ArrayList
    $matchedNames = New-Object System.Collections.ArrayList
    foreach ($tn in $TargetNames) {
        $found = -1
        for ($i = 0; $i -lt $allTargets.Count; $i++) {
            if ([string]$allTargets[$i].name.'$value' -eq $tn) {
                $found = $i
                break
            }
        }
        if ($found -ge 0) {
            $matchedIndices.Add($found) | Out-Null
            $matchedNames.Add($tn) | Out-Null
        }
    }
    if ($matchedIndices.Count -eq 0) {
        throw "None of requested morph targets ($($TargetNames -join ',')) found in '$MorphTargetJsonPath'."
    }

    $nT = $matchedIndices.Count
    $tStartDiffs = New-Object 'int[]' $nT
    $tStartMaps = New-Object 'int[]' $nT
    $tScaleX = New-Object 'double[]' $nT
    $tScaleY = New-Object 'double[]' $nT
    $tScaleZ = New-Object 'double[]' $nT
    $tOffX = New-Object 'double[]' $nT
    $tOffY = New-Object 'double[]' $nT
    $tOffZ = New-Object 'double[]' $nT
    $tChunkDiffs = New-Object 'int[][]' $nT
    $tChunkMaps = New-Object 'int[][]' $nT

    function Convert-SafeDouble {
        param($Val)
        if ($null -eq $Val) { return 0.0 }
        $s = [string]$Val
        if ($s -match "^[+-]?(inf|infinity|nan)$") { return 0.0 }
        return [double]$Val
    }

    for ($k = 0; $k -lt $nT; $k++) {
        $ti = [int]$matchedIndices[$k]
        $tStartDiffs[$k] = [int]$mtb.header.targetStartsInVertexDiffs[$ti]
        $tStartMaps[$k] = [int]$mtb.header.targetStartsInVertexDiffsMapping[$ti]
        $tScaleX[$k] = Convert-SafeDouble $mtb.header.targetPositionDiffScale[$ti].X
        $tScaleY[$k] = Convert-SafeDouble $mtb.header.targetPositionDiffScale[$ti].Y
        $tScaleZ[$k] = Convert-SafeDouble $mtb.header.targetPositionDiffScale[$ti].Z
        $tOffX[$k] = Convert-SafeDouble $mtb.header.targetPositionDiffOffset[$ti].X
        $tOffY[$k] = Convert-SafeDouble $mtb.header.targetPositionDiffOffset[$ti].Y
        $tOffZ[$k] = Convert-SafeDouble $mtb.header.targetPositionDiffOffset[$ti].Z

        $rawDiffArr = @($mtb.header.numVertexDiffsInEachChunk[$ti])
        $rawMapArr = @($mtb.header.numVertexDiffsMappingInEachChunk[$ti])
        $dArr = New-Object 'int[]' $rawDiffArr.Count
        $mArr = New-Object 'int[]' $rawMapArr.Count
        for ($j = 0; $j -lt $rawDiffArr.Count; $j++) { $dArr[$j] = [int]$rawDiffArr[$j] }
        for ($j = 0; $j -lt $rawMapArr.Count; $j++) { $mArr[$j] = [int]$rawMapArr[$j] }
        $tChunkDiffs[$k] = $dArr
        $tChunkMaps[$k] = $mArr
    }

    $res = [Cb2076PwaMorphBaker]::Bake(
        $renderBytes,
        [double]$h.quantizationScale.X, [double]$h.quantizationScale.Y, [double]$h.quantizationScale.Z,
        [double]$h.quantizationOffset.X, [double]$h.quantizationOffset.Y, [double]$h.quantizationOffset.Z,
        $chunkVerts, $chunkLodMasks, $chunkPosOffsets, $chunkPosStrides,
        $diffsBytes, $mappingBytes,
        $tStartDiffs, $tStartMaps,
        $tScaleX, $tScaleY, $tScaleZ,
        $tOffX, $tOffY, $tOffZ,
        $tChunkDiffs, $tChunkMaps
    )

    $outName = [System.IO.Path]::GetFileNameWithoutExtension($OutMeshJsonPath)
    Write-Host ("  - Baked {0}: modifiedVerts={1}, maxDeltaMm={2:F2} mm (matched: {3})" -f $outName, $res.ModifiedVerts, $res.MaxDeltaMm, ($matchedNames -join ","))

    if ($res.ModifiedVerts -le 0) {
        throw "Morph bake produced 0 modified vertices for '$outName'."
    }
    if ($res.MaxDeltaMm -lt $MinExpectedDeltaMm -or $res.MaxDeltaMm -gt $MaxExpectedDeltaMm) {
        throw "Morph bake maxDeltaMm=$($res.MaxDeltaMm) mm out of expected bounds [$MinExpectedDeltaMm, $MaxExpectedDeltaMm] for '$outName'."
    }

    $blob.renderBuffer.Bytes = [Convert]::ToBase64String($renderBytes)

    if ($null -ne $PostPatchMeshObj) {
        & $PostPatchMeshObj $meshObj
    }

    $jsonOut = $meshObj | ConvertTo-Json -Depth 100
    [System.IO.File]::WriteAllText($OutMeshJsonPath, $jsonOut, (New-Object System.Text.UTF8Encoding($false)))
}

function Build-KiwiAppJson {
    param([string]$ArasakaWaAppJsonPath, [string]$OutAppJsonPath)
    $sliced = [Cb2076CastAppJsonSlicer]::ExtractSingleAppearanceAppJson($ArasakaWaAppJsonPath, "agent__lvl2_03")
    $appObj = $sliced | ConvertFrom-Json
    $appDef = $appObj.Data.RootChunk.appearances[0].Data
    $origComponents = @($appDef.components)
    $origChunks = @($appDef.compiledData.Data.Chunks)
    if ($origComponents.Count -ne $origChunks.Count) {
        throw "Component/Chunk mismatch in agent__lvl2_03 ($($origComponents.Count) vs $($origChunks.Count))."
    }

    $nextHandleId = (Get-MaxHandleId -AppDef $appDef) + 100
    $keptComponents = New-Object System.Collections.ArrayList
    $keptChunks = New-Object System.Collections.ArrayList
    $garmentTemplateComp = $null
    $garmentTemplateChunk = $null
    $faceSkinnedTemplateComp = $null
    $faceSkinnedTemplateChunk = $null
    $visualCtrlIndex = -1

    for ($idx = 0; $idx -lt $origComponents.Count; $idx++) {
        $comp = $origComponents[$idx]
        $chunk = $origChunks[$idx]
        $ctype = [string]$comp.'$type'
        $cname = if ($null -ne $comp.PSObject.Properties["name"] -and $null -ne $comp.name) { [string]$comp.name.'$value' } else { "" }
        $meshPath = if ($null -ne $comp.PSObject.Properties["mesh"] -and $null -ne $comp.mesh -and $null -ne $comp.mesh.DepotPath) { [string]$comp.mesh.DepotPath.'$value' } else { "" }

        if ($null -eq $garmentTemplateComp -and $ctype -eq "entGarmentSkinnedMeshComponent" -and $meshPath -match "l1_050_wa_pants__high_boots") {
            $garmentTemplateComp = Deep-Clone $comp
            $garmentTemplateChunk = Deep-Clone $chunk
        }
        if ($null -eq $faceSkinnedTemplateComp -and $ctype -eq "entSkinnedMeshComponent" -and $meshPath -match "he_023_wa_a__middle\.mesh") {
            $faceSkinnedTemplateComp = Deep-Clone $comp
            $faceSkinnedTemplateChunk = Deep-Clone $chunk
        }

        # Drop proxy mesh, Judy's hair shadow, goggles, collar rig, agent jacket/pants, and Arasaka facial cyberware (Ripperdoc cyberware: OFF).
        # Keep hair_dangle and retarget it to hh_078_wa__evelyn_dangle_skeleton.rig + .animgraph bound to real animated root.
        if ($cname -eq "AppearanceProxyMesh" -or $cname -eq "collar") { continue }
        if ($meshPath -match "(proxy\\|h1_055_ma_specs__googles|hh_051_wa__judy_shadow_npc|l1_050_wa_pants__high_boots|t2_103_wa_jacket__agent|h1_023_wa_a__middle_arasaka_cyberware)") { continue }

        if ($cname -eq "hair_dangle") {
            foreach ($o in @($comp, $chunk)) {
                $o.rig.DepotPath.'$value' = "base\characters\common\hair\hh_078_wa__evelyn\hh_078_wa__evelyn_dangle_skeleton.rig"
                $o.rig.DepotPath.'$storage' = "string"
                $o.rig.Flags = "Obligatory"
                $o.graph.DepotPath.'$value' = "base\characters\common\hair\hh_078_wa__evelyn\hh_078_wa__evelyn_dangle.animgraph"
                $o.graph.DepotPath.'$storage' = "string"
                $o.graph.Flags = "Obligatory"
                if ($null -ne $o.PSObject.Properties["parentTransform"]) { Set-BindNameRoot -Wrapper $o.parentTransform }
                if ($null -ne $o.PSObject.Properties["controlBinding"]) { Set-BindNameRoot -Wrapper $o.controlBinding }
            }
        }

        # Swap face_rig to player female basehead rig + facialsetup matching baked pwa head meshes.
        if ($cname -eq "face_rig") {
            foreach ($o in @($comp, $chunk)) {
                $o.rig.DepotPath.'$value' = "base\characters\head\player_base_heads\player_female_average\h0_000_pwa_c__basehead\h0_000_pwa_c__basehead_skeleton.rig"
                $o.rig.DepotPath.'$storage' = "string"
                $o.facialSetup.DepotPath.'$value' = "base\characters\head\pma\h0_001_ma_c__player\h0_001_ma_c__player_rigsetup.facialsetup"
                $o.facialSetup.DepotPath.'$storage' = "string"
            }
        }

        # Swap head/eyes/teeth/brows to baked Ripperdoc pwa static meshes (h041, h172, h073, h154, h105).
        if ($meshPath -match "h0_023_wa_a__middle_arasaka_cyberware\.mesh") {
            foreach ($o in @($comp, $chunk)) {
                $o.name.'$value' = "kiwi_head"
                $o.mesh.DepotPath.'$value' = "base\characters\appearances\edgerunners2076\kiwi_head.mesh"
                $o.mesh.DepotPath.'$storage' = "string"
                $o.meshAppearance.'$value' = "01_ca_pale"
            }
        }
        if ($meshPath -match "he_023_wa_a__middle\.mesh") {
            foreach ($o in @($comp, $chunk)) {
                $o.name.'$value' = "kiwi_eyes"
                $o.mesh.DepotPath.'$value' = "base\characters\appearances\edgerunners2076\kiwi_eyes.mesh"
                $o.mesh.DepotPath.'$storage' = "string"
                $o.meshAppearance.'$value' = "gradient_red"
            }
        }
        if ($meshPath -match "ht_023_wa_a__middle\.mesh") {
            foreach ($o in @($comp, $chunk)) {
                $o.name.'$value' = "kiwi_teeth"
                $o.mesh.DepotPath.'$value' = "base\characters\appearances\edgerunners2076\kiwi_teeth.mesh"
                $o.mesh.DepotPath.'$storage' = "string"
                $o.meshAppearance.'$value' = "teeth_001"
            }
        }
        if ($meshPath -match "heb_023_wa_a__middle\.mesh") {
            foreach ($o in @($comp, $chunk)) {
                $o.name.'$value' = "kiwi_brows"
                $o.mesh.DepotPath.'$value' = "base\characters\appearances\edgerunners2076\kiwi_brows.mesh"
                $o.mesh.DepotPath.'$storage' = "string"
                $o.meshAppearance.'$value' = "ginger_copper__03"
            }
        }

        # Ripperdoc Hairstyle #6 + 07_blonde_golden bound to hair_dangle (supplies LOD0 dyng_* bones < 3m).
        if ($meshPath -match "hh_051_wa__judy_common") {
            foreach ($o in @($comp, $chunk)) {
                $o.name.'$value' = "kiwi_hair_evelyn"
                $o.mesh.DepotPath.'$value' = "base\characters\common\hair\hh_078_wa__evelyn\hh_078_wa__evelyn_common.mesh"
                $o.mesh.DepotPath.'$storage' = "string"
                $o.meshAppearance.'$value' = "blonde_golden"
                if ($null -ne $o.PSObject.Properties["parentTransform"]) { Set-BindName -Wrapper $o.parentTransform -TargetBindName "hair_dangle" }
                if ($null -ne $o.PSObject.Properties["skinning"]) { Set-BindName -Wrapper $o.skinning -TargetBindName "hair_dangle" }
            }
            Set-MeshVisibilityProps -Comp $comp -Chunk $chunk -AutoHideDistance 50 -LODMode "AlwaysVisible" -ForceLODLevel 0
        }

        # Standard woman_average body + porcelain-pale skin; hide chest/torso/legs under t1_091 catsuit (keep neck + ankle seam + hands).
        if ($meshPath -match "t0_000_wa_base__full\.mesh") {
            foreach ($o in @($comp, $chunk)) {
                $o.mesh.DepotPath.'$value' = "base\characters\appearances\edgerunners2076\edgerunners_wa_body_pale.mesh"
                $o.mesh.DepotPath.'$storage' = "string"
                $o.meshAppearance.'$value' = "01_ca_pale"
                $o.chunkMask = "18446735849126237250"
            }
        }

        $newIdx = $keptComponents.Add($comp)
        $keptChunks.Add($chunk) | Out-Null
        if ($ctype -eq "entVisualControllerComponent") { $visualCtrlIndex = $newIdx }
    }

    if ($null -eq $garmentTemplateComp) { throw "No garment template found in agent__lvl2_03." }
    if ($null -eq $faceSkinnedTemplateComp) { throw "No face entSkinnedMeshComponent template found in agent__lvl2_03." }

    # Ripperdoc Eye Makeup (19 + 01_black) and Lip Makeup (glossy 01 + 07_violet), bound to face_rig.
    $faceMakeups = @(
        @{ Name = "kiwi_makeup_eyes"; Mesh = "base\characters\appearances\edgerunners2076\kiwi_makeup_eyes.mesh"; App = "black_19";  Mask = "18446744073709551615"; Cruid = "920760000000000305" },
        @{ Name = "kiwi_makeup_lips"; Mesh = "base\characters\appearances\edgerunners2076\kiwi_makeup_lips.mesh"; App = "violet_01"; Mask = "18446744073709551615"; Cruid = "920760000000000306" }
    )
    foreach ($mk in $faceMakeups) {
        $pair = New-ClonedGarmentPair -TemplateComp $faceSkinnedTemplateComp -TemplateChunk $faceSkinnedTemplateChunk `
            -CompName $mk.Name -MeshPath $mk.Mesh -MeshApp $mk.App -ChunkMask $mk.Mask -Cruid $mk.Cruid `
            -NextHandleId ([ref]$nextHandleId) -BindToRoot $false
        Set-MeshVisibilityProps -Comp $pair[0] -Chunk $pair[1] -AutoHideDistance 0
        $keptComponents.Add($pair[0]) | Out-Null
        $keptChunks.Add($pair[1]) | Out-Null
    }

    # Neck seamfix for pwa basehead -> porcelain-pale body (bound to real animated root).
    $seamPair = New-ClonedGarmentPair -TemplateComp $faceSkinnedTemplateComp -TemplateChunk $faceSkinnedTemplateChunk `
        -CompName "kiwi_neck_seamfix" `
        -MeshPath "base\characters\appearances\edgerunners2076\edgerunners_wa_seamfix_pale.mesh" `
        -MeshApp "default" -ChunkMask "18446744073709551615" -Cruid "920760000000000307" `
        -NextHandleId ([ref]$nextHandleId) -BindToRoot $true
    Set-MeshVisibilityProps -Comp $seamPair[0] -Chunk $seamPair[1] -AutoHideDistance 0
    $keptComponents.Add($seamPair[0]) | Out-Null
    $keptChunks.Add($seamPair[1]) | Out-Null

    # Keep Kiwi's existing RED outfit + pink samurai mask untouched (bound to real animated root).
    $garments = @(
        @{ Name = "kiwi_pink_mask";    Mesh = "base\characters\garment\gang_tyger_claws\head\h1_056_mask__samurai\h1_056_wa_mask__samurai.mesh";        App = "pink";        Mask = "18446744073709551615"; Cruid = "920760000000000301" },
        @{ Name = "kiwi_red_bodysuit"; Mesh = "base\characters\garment\gang_tyger_claws\torso\t1_091_full__jumpsuit\t1_091_wa_full__jumpsuit.mesh";     App = "red2";        Mask = "18446744073709551615"; Cruid = "920760000000000302" },
        @{ Name = "kiwi_red_coat";     Mesh = "base\characters\garment\citizen_casual\torso\t2_127_jacket__evelyn\t2_127_wa_jacket__evelyn.mesh";       App = "red_leather"; Mask = "18446744073709551615"; Cruid = "920760000000000303" },
        @{ Name = "kiwi_red_boots";    Mesh = "base\characters\garment\corp_arasaka\feet\s1_072_boot__ninja_boots\s1_072_wa_boot__ninja_boots.mesh";    App = "red";         Mask = "18446744073709551615"; Cruid = "920760000000000304" }
    )

    foreach ($g in $garments) {
        $pair = New-ClonedGarmentPair -TemplateComp $garmentTemplateComp -TemplateChunk $garmentTemplateChunk `
            -CompName $g.Name -MeshPath $g.Mesh -MeshApp $g.App -ChunkMask $g.Mask -Cruid $g.Cruid -NextHandleId ([ref]$nextHandleId) -BindToRoot $true
        $keptComponents.Add($pair[0]) | Out-Null
        $keptChunks.Add($pair[1]) | Out-Null
    }

    Finalize-AppAppearance -AppObj $appObj -TargetAppearanceName "kiwi_edgerunner" `
        -KeptComponents $keptComponents -KeptChunks $keptChunks -VisualCtrlIndex $visualCtrlIndex

    $jsonOut = $appObj | ConvertTo-Json -Depth 100
    [System.IO.File]::WriteAllText($OutAppJsonPath, $jsonOut, (New-Object System.Text.UTF8Encoding($false)))
}

function Build-MaineAppJson {
    param([string]$GenericMbAppJsonPath, [string]$OutAppJsonPath)
    $sliced = [Cb2076CastAppJsonSlicer]::ExtractSingleAppearanceAppJson($GenericMbAppJsonPath, "strongarms__lvl3_01")
    $appObj = $sliced | ConvertFrom-Json
    $appDef = $appObj.Data.RootChunk.appearances[0].Data
    $origComponents = @($appDef.components)
    $origChunks = @($appDef.compiledData.Data.Chunks)
    if ($origComponents.Count -ne $origChunks.Count) {
        throw "Component/Chunk mismatch in strongarms__lvl3_01 ($($origComponents.Count) vs $($origChunks.Count))."
    }

    $nextHandleId = (Get-MaxHandleId -AppDef $appDef) + 100
    $keptComponents = New-Object System.Collections.ArrayList
    $keptChunks = New-Object System.Collections.ArrayList
    $garmentTemplateComp = $null
    $garmentTemplateChunk = $null
    $visualCtrlIndex = -1

    for ($idx = 0; $idx -lt $origComponents.Count; $idx++) {
        $comp = $origComponents[$idx]
        $chunk = $origChunks[$idx]
        $ctype = [string]$comp.'$type'
        $cname = if ($null -ne $comp.PSObject.Properties["name"] -and $null -ne $comp.name) { [string]$comp.name.'$value' } else { "" }
        $meshPath = if ($null -ne $comp.PSObject.Properties["mesh"] -and $null -ne $comp.mesh -and $null -ne $comp.mesh.DepotPath) { [string]$comp.mesh.DepotPath.'$value' } else { "" }

        if ($null -eq $garmentTemplateComp -and $ctype -eq "entGarmentSkinnedMeshComponent" -and $meshPath -match "t1_052_mb_tshirt__holsters") {
            $garmentTemplateComp = Deep-Clone $comp
            $garmentTemplateChunk = Deep-Clone $chunk
        }

        # Drop proxy mesh, mohawk shadow/rig, NCPD holster shirt, sunglasses, biological nails, and all 6 strongarms meshes (replaced by full-length chrome arms).
        if ($cname -eq "AppearanceProxyMesh" -or $cname -eq "hair") { continue }
        if ($meshPath -match "(proxy\\|hh_035_ma__mohawk_tall_shadow_npc|t1_052_mb_tshirt__holsters|h1_064_ma_specs__sunglasses_01|a0_009_mb_arms__strongarms|a0_000_mb_base__nails)") { continue }

        # Swap mohawk to true light blonde flat-top (blonde_platinum).
        if ($meshPath -match "hh_035_mb__mohawk_tall") {
            foreach ($o in @($comp, $chunk)) {
                $o.name.'$value' = "maine_hair_flat_top"
                $o.mesh.DepotPath.'$value' = "base\characters\common\hair\hh_143_ma__flat_top\hh_143_mb__flat_top.mesh"
                $o.mesh.DepotPath.'$storage' = "string"
                $o.meshAppearance.'$value' = "blonde_platinum"
                if ($null -ne $o.PSObject.Properties["parentTransform"]) { Set-BindNameRoot -Wrapper $o.parentTransform }
                if ($null -ne $o.PSObject.Properties["skinning"]) { Set-BindNameRoot -Wrapper $o.skinning }
            }
        }

        # Gold cyberware faceplate (replaces odd white faceplate).
        if ($meshPath -match "h0_794_mb_c__ma_776_cyberware_03\.mesh") {
            foreach ($o in @($comp, $chunk)) {
                $o.meshAppearance.'$value' = "golden"
            }
        }

        # Warm dark-tan skin tone (04_ca_almond) on head and base body + exact _sq031__brawler_02 chunkMask hiding biological arms across all 4 LODs.
        if ($meshPath -match "h0_794_mb_c__ma_776\.mesh") {
            foreach ($o in @($comp, $chunk)) {
                $o.meshAppearance.'$value' = "04_ca_almond"
            }
        }
        if ($meshPath -match "t0_000_mb_base__full\.mesh") {
            foreach ($o in @($comp, $chunk)) {
                $o.meshAppearance.'$value' = "04_ca_almond"
                $o.chunkMask = "18446727057330280515"
            }
        }

        # Dark Militech combat pants (black_tc).
        if ($meshPath -match "l1_078_mb_pants__militech\.mesh") {
            foreach ($o in @($comp, $chunk)) {
                $o.meshAppearance.'$value' = "black_tc"
            }
        }

        $newIdx = $keptComponents.Add($comp)
        $keptChunks.Add($chunk) | Out-Null
        if ($ctype -eq "entVisualControllerComponent") { $visualCtrlIndex = $newIdx }
    }

    if ($null -eq $garmentTemplateComp) { throw "No garment template found in strongarms__lvl3_01." }

    # Maine Edgerunners look: full-length chrome arms + pure black David-style high-collar Crystaljock bomber jacket + black sleeveless shirt (bound to real animated root).
    $garments = @(
        @{ Name = "maine_chrome_arms_body";  Mesh = "base\characters\garment\citizen_casual\arms\a0_004_arms__cyber_mlstrm\a0_004_mb_arms__body_mlstrm.mesh";   App = "ml_chrome_doll"; Mask = "18446744073709551615"; Cruid = "920760000000000403" },
        @{ Name = "maine_chrome_arms_cyber"; Mesh = "base\characters\garment\citizen_casual\arms\a0_004_arms__cyber_mlstrm\a0_004_mb_arms__cyber_mlstrm.mesh";  App = "clean";          Mask = "18446744073709551615"; Cruid = "920760000000000404" },
        @{ Name = "maine_edgerunner_jacket"; Mesh = "base\characters\appearances\edgerunners2076\maine_jacket.mesh";                                             App = "default";        Mask = "18446744073709551615"; Cruid = "920760000000000401" },
        @{ Name = "maine_black_tshirt";      Mesh = "base\characters\garment\citizen_casual\torso\t1_041_tshirt__sleeveless\t1_041_mb_tshirt__sleeveless.mesh"; App = "black";          Mask = "18446744073709551615"; Cruid = "920760000000000402" }
    )

    foreach ($g in $garments) {
        $pair = New-ClonedGarmentPair -TemplateComp $garmentTemplateComp -TemplateChunk $garmentTemplateChunk `
            -CompName $g.Name -MeshPath $g.Mesh -MeshApp $g.App -ChunkMask $g.Mask -Cruid $g.Cruid -NextHandleId ([ref]$nextHandleId) -BindToRoot $true
        $keptComponents.Add($pair[0]) | Out-Null
        $keptChunks.Add($pair[1]) | Out-Null
    }

    Finalize-AppAppearance -AppObj $appObj -TargetAppearanceName "maine_edgerunner" `
        -KeptComponents $keptComponents -KeptChunks $keptChunks -VisualCtrlIndex $visualCtrlIndex

    $jsonOut = $appObj | ConvertTo-Json -Depth 100
    [System.IO.File]::WriteAllText($OutAppJsonPath, $jsonOut, (New-Object System.Text.UTF8Encoding($false)))
}

function Build-RebeccaAppJson {
    param([string]$ArasakaWaAppJsonPath, [string]$OutAppJsonPath, $HairDangleTemplate)
    $sliced = [Cb2076CastAppJsonSlicer]::ExtractSingleAppearanceAppJson($ArasakaWaAppJsonPath, "netrunner__lvl2_01")
    $appObj = $sliced | ConvertFrom-Json
    $appDef = $appObj.Data.RootChunk.appearances[0].Data
    $origComponents = @($appDef.components)
    $origChunks = @($appDef.compiledData.Data.Chunks)
    if ($origComponents.Count -ne $origChunks.Count) {
        throw "Component/Chunk mismatch in netrunner__lvl2_01 ($($origComponents.Count) vs $($origChunks.Count))."
    }

    $nextHandleId = (Get-MaxHandleId -AppDef $appDef) + 100
    $keptComponents = New-Object System.Collections.ArrayList
    $keptChunks = New-Object System.Collections.ArrayList
    $garmentTemplateComp = $null
    $garmentTemplateChunk = $null
    $faceSkinnedTemplateComp = $null
    $faceSkinnedTemplateChunk = $null
    $visualCtrlIndex = -1

    for ($idx = 0; $idx -lt $origComponents.Count; $idx++) {
        $comp = $origComponents[$idx]
        $chunk = $origChunks[$idx]
        $ctype = [string]$comp.'$type'
        $cname = if ($null -ne $comp.PSObject.Properties["name"] -and $null -ne $comp.name) { [string]$comp.name.'$value' } else { "" }
        $meshPath = if ($null -ne $comp.PSObject.Properties["mesh"] -and $null -ne $comp.mesh -and $null -ne $comp.mesh.DepotPath) { [string]$comp.mesh.DepotPath.'$value' } else { "" }

        if ($null -eq $garmentTemplateComp -and $ctype -eq "entGarmentSkinnedMeshComponent" -and $meshPath -match "t0_005_wa_body__t_bug") {
            $garmentTemplateComp = Deep-Clone $comp
            $garmentTemplateChunk = Deep-Clone $chunk
        }
        if ($null -eq $faceSkinnedTemplateComp -and $ctype -eq "entSkinnedMeshComponent" -and $meshPath -match "he_096_wa_a__young\.mesh") {
            $faceSkinnedTemplateComp = Deep-Clone $comp
            $faceSkinnedTemplateChunk = Deep-Clone $chunk
        }

        # Drop proxy mesh, Arasaka cyberdeck rig/meshes, visor/headgear, gloves, sneakers, and old t_bug suit.
        if ($cname -eq "AppearanceProxyMesh" -or $cname -eq "cyberdeck_setup" -or $cname -eq "Slot0008") { continue }
        if ($meshPath -match "(proxy\\|q108_cyberdeck|i1_121_|h1_048_|h1_015_|s1_068_|g1_014_|t0_005_wa_body__t_bug)") { continue }

        # Swap face_rig to pwa basehead rig (bound to real animated root in rebecca.ent woman_small.rig).
        if ($cname -eq "face_rig") {
            foreach ($o in @($comp, $chunk)) {
                $o.rig.DepotPath.'$value' = "base\characters\head\player_base_heads\player_female_average\h0_000_pwa_c__basehead\h0_000_pwa_c__basehead_skeleton.rig"
                $o.rig.DepotPath.'$storage' = "string"
                $o.facialSetup.DepotPath.'$value' = "base\characters\head\pma\h0_001_ma_c__player\h0_001_ma_c__player_rigsetup.facialsetup"
                $o.facialSetup.DepotPath.'$storage' = "string"
            }
        }
        if ($meshPath -match "h0_096_wa_a__young\.mesh") {
            foreach ($o in @($comp, $chunk)) {
                $o.name.'$value' = "rebecca_head"
                $o.mesh.DepotPath.'$value' = "base\characters\appearances\edgerunners2076\rebecca_head.mesh"
                $o.mesh.DepotPath.'$storage' = "string"
                $o.meshAppearance.'$value' = "01_ca_pale"
            }
        }
        if ($meshPath -match "he_096_wa_a__young\.mesh") {
            foreach ($o in @($comp, $chunk)) {
                $o.name.'$value' = "rebecca_eyes"
                $o.mesh.DepotPath.'$value' = "base\characters\appearances\edgerunners2076\rebecca_eyes.mesh"
                $o.mesh.DepotPath.'$storage' = "string"
                $o.meshAppearance.'$value' = "rebecca_baby_pink"
            }
        }
        if ($meshPath -match "ht_096_wa_a__young\.mesh") {
            foreach ($o in @($comp, $chunk)) {
                $o.name.'$value' = "rebecca_teeth"
                $o.mesh.DepotPath.'$value' = "base\characters\appearances\edgerunners2076\rebecca_teeth.mesh"
                $o.mesh.DepotPath.'$storage' = "string"
                $o.meshAppearance.'$value' = "teeth_001"
            }
        }
        if ($meshPath -match "heb_096_wa_a__young\.mesh") {
            foreach ($o in @($comp, $chunk)) {
                $o.name.'$value' = "rebecca_brows"
                $o.mesh.DepotPath.'$value' = "base\characters\appearances\edgerunners2076\rebecca_brows.mesh"
                $o.mesh.DepotPath.'$storage' = "string"
                $o.meshAppearance.'$value' = "teal_ash__03"
            }
        }
        # Matched porcelain-pale skin + minimalist neon-pink cyber-circuit accents (seamless with 01_ca_pale head) + standard body hiding feet (7) under chunky shoes.
        if ($meshPath -match "t0_000_wa_base__full\.mesh") {
            foreach ($o in @($comp, $chunk)) {
                $o.mesh.DepotPath.'$value' = "base\characters\appearances\edgerunners2076\rebecca_body.mesh"
                $o.mesh.DepotPath.'$storage' = "string"
                $o.meshAppearance.'$value' = "01_ca_pale"
                $o.chunkMask = "18446742973660790655"
            }
        }

        $newIdx = $keptComponents.Add($comp)
        $keptChunks.Add($chunk) | Out-Null
        if ($ctype -eq "entVisualControllerComponent") { $visualCtrlIndex = $newIdx }
    }

    if ($null -eq $garmentTemplateComp) { throw "No garment template found for Rebecca." }
    if ($null -eq $faceSkinnedTemplateComp) { throw "No face entSkinnedMeshComponent template found for Rebecca." }

    # Rebecca hair_dangle rig (bound to real animated root in rebecca.ent so ponytails never vanish < 3m).
    $hdPair = New-HairDanglePair -TemplateComp $HairDangleTemplate.Comp -TemplateChunk $HairDangleTemplate.Chunk `
        -RigDepotPath "base\characters\common\hair\hh_106_wa__ponytails\hh_106_wa__ponytails_dangle_skeleton.rig" `
        -GraphDepotPath "base\characters\common\hair\hh_106_wa__ponytails\hh_106_wa__ponytails_dangle_skeleton.animgraph" `
        -ParentBindName "root" -Cruid "920760000000000511" -NextHandleId ([ref]$nextHandleId)
    $keptComponents.Add($hdPair[0]) | Out-Null
    $keptChunks.Add($hdPair[1]) | Out-Null

    # Rebecca twin high pigtails (bright neon-mint custom hair, bound to hair_dangle) + hair bands & neck seamfix (bound to real animated root).
    $ponyPair = New-ClonedGarmentPair -TemplateComp $faceSkinnedTemplateComp -TemplateChunk $faceSkinnedTemplateChunk `
        -CompName "rebecca_hair_ponytails" `
        -MeshPath "base\characters\appearances\edgerunners2076\rebecca_hair.mesh" `
        -MeshApp "teal_ombre" -ChunkMask "18446744073709551615" -Cruid "920760000000000501" `
        -NextHandleId ([ref]$nextHandleId) -BindToRoot $false -BindNameOverride "hair_dangle"
    Set-MeshVisibilityProps -Comp $ponyPair[0] -Chunk $ponyPair[1] -AutoHideDistance 50 -LODMode "AlwaysVisible" -ForceLODLevel 0
    $keptComponents.Add($ponyPair[0]) | Out-Null
    $keptChunks.Add($ponyPair[1]) | Out-Null

    $bandsPair = New-ClonedGarmentPair -TemplateComp $faceSkinnedTemplateComp -TemplateChunk $faceSkinnedTemplateChunk `
        -CompName "rebecca_hair_bands" `
        -MeshPath "base\characters\common\hair\hh_106_wa__ponytails\hh_106_wa__ponytails_bands.mesh" `
        -MeshApp "default" -ChunkMask "18446744073709551615" -Cruid "920760000000000502" `
        -NextHandleId ([ref]$nextHandleId) -BindToRoot $true
    Set-MeshVisibilityProps -Comp $bandsPair[0] -Chunk $bandsPair[1] -AutoHideDistance 50 -LODMode "AlwaysVisible" -ForceLODLevel 0
    $keptComponents.Add($bandsPair[0]) | Out-Null
    $keptChunks.Add($bandsPair[1]) | Out-Null

    $seamPair = New-ClonedGarmentPair -TemplateComp $faceSkinnedTemplateComp -TemplateChunk $faceSkinnedTemplateChunk `
        -CompName "rebecca_neck_seamfix" `
        -MeshPath "base\characters\appearances\edgerunners2076\edgerunners_wa_seamfix_pale.mesh" `
        -MeshApp "default" -ChunkMask "18446744073709551615" -Cruid "920760000000000503" `
        -NextHandleId ([ref]$nextHandleId) -BindToRoot $true
    Set-MeshVisibilityProps -Comp $seamPair[0] -Chunk $seamPair[1] -AutoHideDistance 0
    $keptComponents.Add($seamPair[0]) | Out-Null
    $keptChunks.Add($seamPair[1]) | Out-Null

    # Rebecca natural cute makeup: black_01 eyeliner + pink_03 lips (bound to face_rig).
    $faceMakeups = @(
        @{ Name = "rebecca_makeup_lips"; Mesh = "base\characters\appearances\edgerunners2076\rebecca_makeup_lips.mesh"; App = "pink_03";  Mask = "18446744073709551615"; Cruid = "920760000000000505" }
    )
    foreach ($mk in $faceMakeups) {
        $pair = New-ClonedGarmentPair -TemplateComp $faceSkinnedTemplateComp -TemplateChunk $faceSkinnedTemplateChunk `
            -CompName $mk.Name -MeshPath $mk.Mesh -MeshApp $mk.App -ChunkMask $mk.Mask -Cruid $mk.Cruid `
            -NextHandleId ([ref]$nextHandleId) -BindToRoot $false
        Set-MeshVisibilityProps -Comp $pair[0] -Chunk $pair[1] -AutoHideDistance 0
        $keptComponents.Add($pair[0]) | Out-Null
        $keptChunks.Add($pair[1]) | Out-Null
    }

    # Rebecca iconic outfit: clean bright teal/charcoal/crimson oversized bomber jacket + black cropped bra top + black shorts + chunky black/gold shoes (bound to real animated root).
    $garments = @(
        @{ Name = "rebecca_jacket";  Mesh = "base\characters\appearances\edgerunners2076\rebecca_jacket.mesh";                                             App = "green_blue"; Mask = "18446744073709551615"; Cruid = "920760000000000506" },
        @{ Name = "rebecca_bra_top"; Mesh = "base\characters\garment\citizen_prostitute\torso\t1_098_tank__bra_doll\t1_098_wa_tank__bra_doll.mesh";        App = "black";      Mask = "18446744073709551615"; Cruid = "920760000000000507" },
        @{ Name = "rebecca_shorts";  Mesh = "base\characters\garment\citizen_casual\legs\l1_019_shorts__teen\l1_019_wa_shorts__teen.mesh";                  App = "black";      Mask = "18446744073709551615"; Cruid = "920760000000000508" },
        @{ Name = "rebecca_shoes";   Mesh = "base\characters\garment\citizen_casual\feet\s1_038_shoe__thick_sole\s1_038_wa_shoe__thick_sole.mesh";          App = "black_gold"; Mask = "18446744073709551615"; Cruid = "920760000000000509" }
    )
    foreach ($g in $garments) {
        $pair = New-ClonedGarmentPair -TemplateComp $garmentTemplateComp -TemplateChunk $garmentTemplateChunk `
            -CompName $g.Name -MeshPath $g.Mesh -MeshApp $g.App -ChunkMask $g.Mask -Cruid $g.Cruid `
            -NextHandleId ([ref]$nextHandleId) -BindToRoot $true
        $keptComponents.Add($pair[0]) | Out-Null
        $keptChunks.Add($pair[1]) | Out-Null
    }

    Finalize-AppAppearance -AppObj $appObj -TargetAppearanceName "rebecca_edgerunner" `
        -KeptComponents $keptComponents -KeptChunks $keptChunks -VisualCtrlIndex $visualCtrlIndex

    $jsonOut = $appObj | ConvertTo-Json -Depth 100
    [System.IO.File]::WriteAllText($OutAppJsonPath, $jsonOut, (New-Object System.Text.UTF8Encoding($false)))
}

try {
    Write-Host "=== Building Unified 5-Character archive/pc/mod/Edgerunners2076.archive ==="
    if (Test-Path -LiteralPath $WorkDir) {
        Remove-Item -LiteralPath $WorkDir -Recurse -Force
    }

    $ExtractDir = Join-Path $WorkDir "extract"
    $JsonDir = Join-Path $WorkDir "json"
    $StageRoot = Join-Path $WorkDir "Edgerunners2076"
    $StageCesarDir = Join-Path $StageRoot "base\quest\minor_quests\mq025\characters"
    $StageSongbirdDir = Join-Path $StageRoot "ep1\quest\primary_characters"
    $StageKiwiDir = Join-Path $StageRoot "base\quest\main_quests\part1\q112\characters"
    $StagePlacideDir = Join-Path $StageRoot "base\quest\tertiary_characters"
    $StageRebeccaDir = Join-Path $StageRoot "ep1\characters\entities\gang"
    $StageAppDir = Join-Path $StageRoot "base\characters\appearances\edgerunners2076"
    $RoundTripExtractDir = Join-Path $WorkDir "roundtrip_extract"
    $RoundTripJsonDir = Join-Path $WorkDir "roundtrip_json"

    New-Item -ItemType Directory -Path $ExtractDir, $JsonDir, $StageCesarDir, $StageSongbirdDir, $StageKiwiDir, $StagePlacideDir, $StageRebeccaDir, $StageAppDir, $RoundTripExtractDir, $RoundTripJsonDir -Force | Out-Null

    Write-Host "[1/6] Extracting 5 base .ent files, 3 template .app files, shared pwa morph/skin/hair/texture/garment templates (read-only)..."
    $appExtractRegex = "((gang__valentinos_ma|corpo__arasaka_wa|corpo__generic_mb)\.app|(woman_base\\woman_base|woman_small\\woman_small)\.rig|(woman_average\\t0_000_wa_base__full|player_female_average\\t0_000_pwa_base__full_seamfix|h0_000_pwa_c__basehead|he_000_pwa_c__basehead|heb_000_pwa_c__basehead|ht_000_pwa_c__basehead|hx_000_pwa_c__basehead_makeup_eyes_01|hx_000_pwa_c__basehead_makeup_lips_01|hh_011_wa__demo|hh_106_wa__ponytails|t2_064_mb_jacket__t2_player_heavy|t2_064_pwa_jacket__t2_player_heavy|t2_139_wa_jacket__bolero|t1_082_wa_tank__casual|t2_006_wa_hood__loose|l1_004_wa_pants__sweatpants)\.mesh|(h0_000_pwa__morphs|he_000_pwa__morphs|heb_000_pwa__morphs|ht_000_pwa__morphs|hx_000_pwa__morphs_makeup_eyes_01|hx_000_pwa__morphs_makeup_lips_01)\.morphtarget|(silver_rose|teal_ombre)\.hp|(ml_t2_064_pma_jacket__t2_player_heavy|ml_t2_064_pma_jacket__t2_player_heavy_green_blue|ml_t2_139_wa_jacket__white|ml_t1_082_wa_tank__casual|t2_006_hood__loose\\textures\\purple|ml_l1_004_ma_pants__sweatpants_white)\.mlsetup|(he_000_base_d02|hx_eyes_makeup_01_d05|t0_000_wa__c_base_d02)\.xbm)$"
    Invoke-Wkit -Arguments @("unbundle", $BaseAppArchive, "-o", $ExtractDir, "-r", $appExtractRegex) | Out-Null
    Invoke-Wkit -Arguments @("unbundle", $BaseGameDataArchive, "-o", $ExtractDir, "-r", "(mq025_cesar|q112_arasaka_netrunner|tertiary_characters\\placide)\.ent$") | Out-Null
    Invoke-Wkit -Arguments @("unbundle", $Ep1GameDataArchive, "-o", $ExtractDir, "-r", "(ep1\\quest\\primary_characters\\songbird|ep1\\characters\\entities\\gang\\gang__ep1_tyger_wa)\.ent$") | Out-Null

    $CesarEntPath = Join-Path $ExtractDir "base\quest\minor_quests\mq025\characters\mq025_cesar.ent"
    $SongbirdEntPath = Join-Path $ExtractDir "ep1\quest\primary_characters\songbird.ent"
    $KiwiEntPath = Join-Path $ExtractDir "base\quest\main_quests\part1\q112\characters\q112_arasaka_netrunner.ent"
    $PlacideEntPath = Join-Path $ExtractDir "base\quest\tertiary_characters\placide.ent"
    $RebeccaEntPath = Join-Path $ExtractDir "ep1\characters\entities\gang\gang__ep1_tyger_wa.ent"
    $ValAppPath = Join-Path $ExtractDir "base\characters\appearances\gang\gang__valentinos_ma.app"
    $ArasakaWaAppPath = Join-Path $ExtractDir "base\characters\appearances\corpo\corpo__arasaka_wa.app"
    $GenericMbAppPath = Join-Path $ExtractDir "base\characters\appearances\corpo\corpo__generic_mb.app"
    $WomanBaseRigPath = Join-Path $ExtractDir "base\characters\base_entities\woman_base\woman_base.rig"
    $WomanSmallRigPath = Join-Path $ExtractDir "base\characters\base_entities\woman_small\woman_small.rig"

    $PwaHeadDir = Join-Path $ExtractDir "base\characters\head\player_base_heads\player_female_average\h0_000_pwa_c__basehead"
    $PwaMorphDir = Join-Path $ExtractDir "base\characters\head\player_base_heads\player_female_average"
    $PwaHeadMeshPath = Join-Path $PwaHeadDir "h0_000_pwa_c__basehead.mesh"
    $PwaEyesMeshPath = Join-Path $PwaHeadDir "he_000_pwa_c__basehead.mesh"
    $PwaBrowsMeshPath = Join-Path $PwaHeadDir "heb_000_pwa_c__basehead.mesh"
    $PwaTeethMeshPath = Join-Path $PwaHeadDir "ht_000_pwa_c__basehead.mesh"
    $PwaMakeupEyesMeshPath = Join-Path $PwaHeadDir "hx_000_pwa_c__basehead_makeup_eyes_01.mesh"
    $PwaMakeupLipsMeshPath = Join-Path $PwaHeadDir "hx_000_pwa_c__basehead_makeup_lips_01.mesh"
    $PwaHeadMorphPath = Join-Path $PwaMorphDir "h0_000_pwa__morphs.morphtarget"
    $PwaEyesMorphPath = Join-Path $PwaMorphDir "he_000_pwa__morphs.morphtarget"
    $PwaBrowsMorphPath = Join-Path $PwaMorphDir "heb_000_pwa__morphs.morphtarget"
    $PwaTeethMorphPath = Join-Path $PwaMorphDir "ht_000_pwa__morphs.morphtarget"
    $PwaMakeupEyesMorphPath = Join-Path $PwaMorphDir "hx_000_pwa__morphs_makeup_eyes_01.morphtarget"
    $PwaMakeupLipsMorphPath = Join-Path $PwaMorphDir "hx_000_pwa__morphs_makeup_lips_01.morphtarget"

    $MaineJacketMeshPath = Join-Path $ExtractDir "base\characters\garment\citizen_casual\torso\t2_064_jacket__t2_player_heavy\t2_064_mb_jacket__t2_player_heavy.mesh"
    $MaineJacketMlPath = Join-Path $ExtractDir "base\characters\garment\player_equipment\torso\t2_064_jacket__t2_player_heavy\textures\ml_t2_064_pma_jacket__t2_player_heavy.mlsetup"
    $LucyBoleroMeshPath = Join-Path $ExtractDir "base\characters\garment\citizen_formal\torso\t2_139_jacket__bolero\t2_139_wa_jacket__bolero.mesh"
    $LucyBoleroMlPath = Join-Path $ExtractDir "base\characters\garment\citizen_formal\torso\t2_139_jacket__bolero\textures\ml_t2_139_wa_jacket__white.mlsetup"
    $LucyTopMeshPath = Join-Path $ExtractDir "base\characters\garment\citizen_casual\torso\t1_082_tank__casual\t1_082_wa_tank__casual.mesh"
    $LucyTopMlPath = Join-Path $ExtractDir "base\characters\garment\citizen_casual\torso\t1_082_tank__casual\textures\ml_t1_082_wa_tank__casual.mlsetup"
    $LucyHoodieMeshPath = Join-Path $ExtractDir "base\characters\garment\citizen_casual\torso\t2_006_hood__loose\t2_006_wa_hood__loose.mesh"
    $LucyHoodieMlPath = Join-Path $ExtractDir "base\characters\garment\citizen_casual\torso\t2_006_hood__loose\textures\purple.mlsetup"
    $LucyTrackpantsMeshPath = Join-Path $ExtractDir "base\characters\garment\citizen_casual\legs\l1_004_pants__sweatpants\l1_004_wa_pants__sweatpants.mesh"
    $LucyTrackpantsMlPath = Join-Path $ExtractDir "base\characters\garment\citizen_casual\legs\l1_004_pants__sweatpants\textures\ml_l1_004_ma_pants__sweatpants_white.mlsetup"
    $WaBodyMeshPath = Join-Path $ExtractDir "base\characters\common\base_bodies\woman_average\t0_000_wa_base__full.mesh"
    $PwaSeamfixMeshPath = Join-Path $ExtractDir "base\characters\common\player_base_bodies\player_female_average\t0_000_pwa_base__full_seamfix.mesh"
    $LucyHairMeshPath = Join-Path $ExtractDir "base\characters\common\hair\hh_011_wa__demo\hh_011_wa__demo.mesh"
    $LucyHairHpPath = Join-Path $ExtractDir "base\characters\common\hair\textures\hair_profiles\silver_rose.hp"
    $RebeccaHairMeshPath = Join-Path $ExtractDir "base\characters\common\hair\hh_106_wa__ponytails\hh_106_wa__ponytails.mesh"
    $RebeccaHairHpPath = Join-Path $ExtractDir "base\characters\common\hair\textures\hair_profiles\teal_ombre.hp"
    $RebeccaJacketMeshPath = Join-Path $ExtractDir "base\characters\garment\player_equipment\torso\t2_064_jacket__t2_player_heavy\t2_064_pwa_jacket__t2_player_heavy.mesh"
    $RebeccaJacketMlPath = Join-Path $ExtractDir "base\characters\garment\player_equipment\torso\t2_064_jacket__t2_player_heavy\textures\ml_t2_064_pma_jacket__t2_player_heavy_green_blue.mlsetup"
    $BaseEyeXbmPath = Join-Path $ExtractDir "base\characters\common\eyes\textures\he_000_base_d02.xbm"
    $BaseEyeMakeupXbmPath = Join-Path $ExtractDir "base\characters\common\character_customisation_items\makeup\eyes\textures\hx_eyes_makeup_01_d05.xbm"
    $BaseWaBodyXbmPath = Join-Path $ExtractDir "base\characters\common\base_bodies\woman_average\textures\t0_000_wa__c_base_d02.xbm"

    if (-not (Test-Path -LiteralPath $CesarEntPath)) {
        Invoke-Wkit -Arguments @("unbundle", $ContentArchiveDir, "-o", $ExtractDir, "-r", "mq025_cesar\.ent$") | Out-Null
    }

    $requiredExtracted = @(
        $CesarEntPath, $SongbirdEntPath, $KiwiEntPath, $PlacideEntPath, $RebeccaEntPath,
        $ValAppPath, $ArasakaWaAppPath, $GenericMbAppPath,
        $WomanBaseRigPath, $WomanSmallRigPath,
        $WaBodyMeshPath, $PwaSeamfixMeshPath,
        $LucyHairMeshPath, $LucyHairHpPath, $RebeccaHairMeshPath, $RebeccaHairHpPath,
        $RebeccaJacketMeshPath, $RebeccaJacketMlPath,
        $PwaHeadMeshPath, $PwaEyesMeshPath, $PwaBrowsMeshPath, $PwaTeethMeshPath, $PwaMakeupEyesMeshPath, $PwaMakeupLipsMeshPath,
        $PwaHeadMorphPath, $PwaEyesMorphPath, $PwaBrowsMorphPath, $PwaTeethMorphPath, $PwaMakeupEyesMorphPath, $PwaMakeupLipsMorphPath,
        $MaineJacketMeshPath, $MaineJacketMlPath,
        $LucyBoleroMeshPath, $LucyBoleroMlPath,
        $LucyTopMeshPath, $LucyTopMlPath,
        $LucyHoodieMeshPath, $LucyHoodieMlPath,
        $LucyTrackpantsMeshPath, $LucyTrackpantsMlPath
    )
    $requiredXbmExtracted = @($BaseEyeXbmPath, $BaseEyeMakeupXbmPath, $BaseWaBodyXbmPath)
    foreach ($req in ($requiredExtracted + $requiredXbmExtracted)) {
        if (-not (Test-Path -LiteralPath $req)) {
            throw "Failed to extract required basegame file '$req'."
        }
    }

    Write-Host "[2/6] Serializing extracted CR2W files to JSON in TEMP..."
    foreach ($f in $requiredExtracted) {
        Invoke-Wkit -Arguments @("convert", "serialize", $f, "-o", $JsonDir) | Out-Null
    }

    Write-Host "[3/6] Patching all 5 vanilla .ent files + building dedicated native woman_small rebecca.ent..."
    $entSpecs = @(
        @{ Src = (Join-Path $JsonDir "mq025_cesar.ent.json");            Out = (Join-Path $JsonDir "mq025_cesar_patched.ent.json");            StageDir = $StageCesarDir;    FinalName = "mq025_cesar.ent";            AppName = "david_martinez";     AppPath = "base\characters\appearances\edgerunners2076\david_martinez.app" },
        @{ Src = (Join-Path $JsonDir "songbird.ent.json");               Out = (Join-Path $JsonDir "songbird_patched.ent.json");               StageDir = $StageSongbirdDir; FinalName = "songbird.ent";               AppName = "lucy_edgerunner";    AppPath = "base\characters\appearances\edgerunners2076\lucy_edgerunner.app" },
        @{ Src = (Join-Path $JsonDir "q112_arasaka_netrunner.ent.json"); Out = (Join-Path $JsonDir "q112_arasaka_netrunner_patched.ent.json"); StageDir = $StageKiwiDir;     FinalName = "q112_arasaka_netrunner.ent"; AppName = "kiwi_edgerunner";    AppPath = "base\characters\appearances\edgerunners2076\kiwi_edgerunner.app" },
        @{ Src = (Join-Path $JsonDir "placide.ent.json");                Out = (Join-Path $JsonDir "placide_patched.ent.json");                StageDir = $StagePlacideDir;  FinalName = "placide.ent";                AppName = "maine_edgerunner";   AppPath = "base\characters\appearances\edgerunners2076\maine_edgerunner.app" },
        @{ Src = (Join-Path $JsonDir "gang__ep1_tyger_wa.ent.json");     Out = (Join-Path $JsonDir "gang__ep1_tyger_wa_patched.ent.json");     StageDir = $StageRebeccaDir;  FinalName = "gang__ep1_tyger_wa.ent";     AppName = "rebecca_edgerunner"; AppPath = "base\characters\appearances\edgerunners2076\rebecca_edgerunner.app" }
    )

    $expectedEntTotals = @{}
    foreach ($spec in $entSpecs) {
        $counts = Patch-EntJson -SourceEntJsonPath $spec.Src -OutEntJsonPath $spec.Out -NewAppearanceName $spec.AppName -AppDepotPath $spec.AppPath
        if ($spec.FinalName -eq "songbird.ent") {
            $counts = Patch-EntJson -SourceEntJsonPath $spec.Out -OutEntJsonPath $spec.Out -NewAppearanceName "lucy_david_jacket" -AppDepotPath "base\characters\appearances\edgerunners2076\lucy_david_jacket.app"
            Write-Host ("  - {0}: preserved vanilla -> {1} total (+ lucy_edgerunner, + lucy_david_jacket)" -f $spec.FinalName, $counts.TotalCount)
        } else {
            Write-Host ("  - {0}: preserved {1} vanilla -> {2} total (+ {3})" -f $spec.FinalName, $counts.VanillaCount, $counts.TotalCount, $spec.AppName)
        }
        $expectedEntTotals[$spec.FinalName] = $counts
    }

    $RebeccaDedicatedEntJson = Join-Path $JsonDir "rebecca.ent.json"
    $rebeccaDedicatedCounts = Build-RebeccaEntJson -SourceEntJsonPath (Join-Path $JsonDir "gang__ep1_tyger_wa.ent.json") -OutEntJsonPath $RebeccaDedicatedEntJson
    $expectedEntTotals["rebecca.ent"] = $rebeccaDedicatedCounts
    Write-Host ("  - rebecca.ent: native woman_small.rig + woman_small_deformations, defaultAppearance=rebecca_edgerunner ({0} total appearances)" -f $rebeccaDedicatedCounts.TotalCount)

    Write-Host "[4/6] Building all 5 standalone .app JSONs + baking 18 pwa head meshes (Kiwi, Lucy, Rebecca) + custom garments..."
    $DavidAppJson = Join-Path $JsonDir "david_martinez.app.json"
    $LucyAppJson = Join-Path $JsonDir "lucy_edgerunner.app.json"
    $LucyDavidJacketAppJson = Join-Path $JsonDir "lucy_david_jacket.app.json"
    $KiwiAppJson = Join-Path $JsonDir "kiwi_edgerunner.app.json"
    $MaineAppJson = Join-Path $JsonDir "maine_edgerunner.app.json"
    $RebeccaAppJson = Join-Path $JsonDir "rebecca_edgerunner.app.json"
    $KiwiHeadMeshJson = Join-Path $JsonDir "kiwi_head.mesh.json"
    $KiwiEyesMeshJson = Join-Path $JsonDir "kiwi_eyes.mesh.json"
    $KiwiBrowsMeshJson = Join-Path $JsonDir "kiwi_brows.mesh.json"
    $KiwiTeethMeshJson = Join-Path $JsonDir "kiwi_teeth.mesh.json"
    $KiwiMakeupEyesMeshJson = Join-Path $JsonDir "kiwi_makeup_eyes.mesh.json"
    $KiwiMakeupLipsMeshJson = Join-Path $JsonDir "kiwi_makeup_lips.mesh.json"
    $LucyHeadMeshJson = Join-Path $JsonDir "lucy_head.mesh.json"
    $LucyEyesMeshJson = Join-Path $JsonDir "lucy_eyes.mesh.json"
    $LucyBrowsMeshJson = Join-Path $JsonDir "lucy_brows.mesh.json"
    $LucyTeethMeshJson = Join-Path $JsonDir "lucy_teeth.mesh.json"
    $LucyMakeupEyesMeshJson = Join-Path $JsonDir "lucy_makeup_eyes.mesh.json"
    $LucyMakeupLipsMeshJson = Join-Path $JsonDir "lucy_makeup_lips.mesh.json"
    $RebeccaHeadMeshJson = Join-Path $JsonDir "rebecca_head.mesh.json"
    $RebeccaEyesMeshJson = Join-Path $JsonDir "rebecca_eyes.mesh.json"
    $RebeccaBrowsMeshJson = Join-Path $JsonDir "rebecca_brows.mesh.json"
    $RebeccaTeethMeshJson = Join-Path $JsonDir "rebecca_teeth.mesh.json"
    $RebeccaMakeupEyesMeshJson = Join-Path $JsonDir "rebecca_makeup_eyes.mesh.json"
    $RebeccaMakeupLipsMeshJson = Join-Path $JsonDir "rebecca_makeup_lips.mesh.json"
    $MaineJacketMlJson = Join-Path $JsonDir "maine_jacket.mlsetup.json"
    $MaineJacketMeshJson = Join-Path $JsonDir "maine_jacket.mesh.json"
    $LucyBoleroMlJson = Join-Path $JsonDir "lucy_bolero_white.mlsetup.json"
    $LucyBoleroMeshJson = Join-Path $JsonDir "lucy_bolero.mesh.json"
    $LucyTopMlJson = Join-Path $JsonDir "lucy_top_white.mlsetup.json"
    $LucyTopMeshJson = Join-Path $JsonDir "lucy_top.mesh.json"
    $LucyHoodieMlJson = Join-Path $JsonDir "lucy_hoodie_lavender.mlsetup.json"
    $LucyHoodieMeshJson = Join-Path $JsonDir "lucy_hoodie.mesh.json"
    $LucyTrackpantsMlJson = Join-Path $JsonDir "lucy_trackpants_lavender.mlsetup.json"
    $LucyTrackpantsMeshJson = Join-Path $JsonDir "lucy_trackpants.mesh.json"
    $PaleBodyMeshJson = Join-Path $JsonDir "edgerunners_wa_body_pale.mesh.json"
    $PaleSeamfixMeshJson = Join-Path $JsonDir "edgerunners_wa_seamfix_pale.mesh.json"
    $LucyHairHpJson = Join-Path $JsonDir "lucy_hair_pastel.hp.json"
    $LucyHairMeshJson = Join-Path $JsonDir "lucy_hair.mesh.json"
    $LucyHairOpenMeshJson = Join-Path $JsonDir "lucy_hair_open.mesh.json"
    $RebeccaHairHpJson = Join-Path $JsonDir "rebecca_hair_mint.hp.json"
    $RebeccaHairMeshJson = Join-Path $JsonDir "rebecca_hair.mesh.json"
    $RebeccaBodyMeshJson = Join-Path $JsonDir "rebecca_body.mesh.json"
    $RebeccaJacketMlJson = Join-Path $JsonDir "rebecca_jacket.mlsetup.json"
    $RebeccaJacketMeshJson = Join-Path $JsonDir "rebecca_jacket.mesh.json"
    $RebeccaSmallRigJson = Join-Path $JsonDir "rebecca_woman_small.rig.json"

    $hairDangleTemplate = Get-HairDangleTemplateFromArasakaApp -ArasakaWaAppJsonPath (Join-Path $JsonDir "corpo__arasaka_wa.app.json")
    Build-DavidAppJson   -ValAppJsonPath (Join-Path $JsonDir "gang__valentinos_ma.app.json") -OutAppJsonPath $DavidAppJson
    Build-LucyAppJson    -ArasakaWaAppJsonPath (Join-Path $JsonDir "corpo__arasaka_wa.app.json") -OutAppJsonPath $LucyAppJson -HairDangleTemplate $hairDangleTemplate
    Build-LucyAppJson    -ArasakaWaAppJsonPath (Join-Path $JsonDir "corpo__arasaka_wa.app.json") -OutAppJsonPath $LucyDavidJacketAppJson -HairDangleTemplate $hairDangleTemplate -WearDavidJacket
    Build-KiwiAppJson    -ArasakaWaAppJsonPath (Join-Path $JsonDir "corpo__arasaka_wa.app.json") -OutAppJsonPath $KiwiAppJson
    Build-MaineAppJson   -GenericMbAppJsonPath (Join-Path $JsonDir "corpo__generic_mb.app.json") -OutAppJsonPath $MaineAppJson
    Build-RebeccaAppJson -ArasakaWaAppJsonPath (Join-Path $JsonDir "corpo__arasaka_wa.app.json") -OutAppJsonPath $RebeccaAppJson -HairDangleTemplate $hairDangleTemplate

    $patchPorcelainHeadSkin = {
        param($mObj)
        $rc = $mObj.Data.RootChunk
        $me = @($rc.materialEntries) | Where-Object { [string]$_.name.'$value' -eq "01_ca_pale" -and [int]$_.isLocalInstance -eq 1 } | Select-Object -First 1
        if ($null -eq $me) { throw "Could not find local materialEntry '01_ca_pale' on head mesh." }
        Set-PorcelainSkinTintValues -MaterialObj $rc.localMaterialBuffer.materials[[int]$me.index]
    }

    $kiwiAllTargets = @("h041", "h172", "h073", "h154", "h105")
    Bake-PwaMorphMesh -MeshJsonPath (Join-Path $JsonDir "h0_000_pwa_c__basehead.mesh.json") `
        -MorphTargetJsonPath (Join-Path $JsonDir "h0_000_pwa__morphs.morphtarget.json") `
        -OutMeshJsonPath $KiwiHeadMeshJson -TargetNames $kiwiAllTargets -PostPatchMeshObj $patchPorcelainHeadSkin

    Bake-PwaMorphMesh -MeshJsonPath (Join-Path $JsonDir "he_000_pwa_c__basehead.mesh.json") `
        -MorphTargetJsonPath (Join-Path $JsonDir "he_000_pwa__morphs.morphtarget.json") `
        -OutMeshJsonPath $KiwiEyesMeshJson -TargetNames @("h041") -MinExpectedDeltaMm 0.1 `
        -PostPatchMeshObj {
            param($mObj)
            foreach ($a in @($mObj.Data.RootChunk.appearances)) {
                if ([string]$a.Data.name.'$value' -eq "gradient_red") {
                    foreach ($cm in @($a.Data.chunkMaterials)) {
                        if ([string]$cm.'$value' -eq "eyelashes_MAT") {
                            $cm.'$value' = "eyelashes__ginger_copper"
                        }
                    }
                }
            }
        }

    Bake-PwaMorphMesh -MeshJsonPath (Join-Path $JsonDir "heb_000_pwa_c__basehead.mesh.json") `
        -MorphTargetJsonPath (Join-Path $JsonDir "heb_000_pwa__morphs.morphtarget.json") `
        -OutMeshJsonPath $KiwiBrowsMeshJson -TargetNames $kiwiAllTargets -MinExpectedDeltaMm 0.1

    Bake-PwaMorphMesh -MeshJsonPath (Join-Path $JsonDir "ht_000_pwa_c__basehead.mesh.json") `
        -MorphTargetJsonPath (Join-Path $JsonDir "ht_000_pwa__morphs.morphtarget.json") `
        -OutMeshJsonPath $KiwiTeethMeshJson -TargetNames $kiwiAllTargets -MinExpectedDeltaMm 0.1

    Bake-PwaMorphMesh -MeshJsonPath (Join-Path $JsonDir "hx_000_pwa_c__basehead_makeup_eyes_01.mesh.json") `
        -MorphTargetJsonPath (Join-Path $JsonDir "hx_000_pwa__morphs_makeup_eyes_01.morphtarget.json") `
        -OutMeshJsonPath $KiwiMakeupEyesMeshJson -TargetNames $kiwiAllTargets -MinExpectedDeltaMm 0.1

    Bake-PwaMorphMesh -MeshJsonPath (Join-Path $JsonDir "hx_000_pwa_c__basehead_makeup_lips_01.mesh.json") `
        -MorphTargetJsonPath (Join-Path $JsonDir "hx_000_pwa__morphs_makeup_lips_01.morphtarget.json") `
        -OutMeshJsonPath $KiwiMakeupLipsMeshJson -TargetNames $kiwiAllTargets -MinExpectedDeltaMm 0.1

    # Reuse the already-extracted pwa basehead meshes & morphtargets in TEMP for Lucy's Western/European face (h081 deep-set eyes + h072 straight high-bridge nose).
    $lucyAllTargets = @("h081", "h072", "h073", "h154", "h105")
    Bake-PwaMorphMesh -MeshJsonPath (Join-Path $JsonDir "h0_000_pwa_c__basehead.mesh.json") `
        -MorphTargetJsonPath (Join-Path $JsonDir "h0_000_pwa__morphs.morphtarget.json") `
        -OutMeshJsonPath $LucyHeadMeshJson -TargetNames $lucyAllTargets -PostPatchMeshObj $patchPorcelainHeadSkin

    Bake-PwaMorphMesh -MeshJsonPath (Join-Path $JsonDir "he_000_pwa_c__basehead.mesh.json") `
        -MorphTargetJsonPath (Join-Path $JsonDir "he_000_pwa__morphs.morphtarget.json") `
        -OutMeshJsonPath $LucyEyesMeshJson -TargetNames @("h081") -MinExpectedDeltaMm 0.1 `
        -PostPatchMeshObj {
            param($mObj)
            $rc = $mObj.Data.RootChunk
            foreach ($a in @($rc.appearances)) {
                if ([string]$a.Data.name.'$value' -eq "gradient_grey") {
                    foreach ($cm in @($a.Data.chunkMaterials)) {
                        if ([string]$cm.'$value' -eq "eyelashes_MAT") {
                            $cm.'$value' = "eyelashes__ginger_copper"
                        }
                    }
                }
            }
            # Override gradient_grey material to direct-Albedo eye.mt (circle_pink_eye.mi) using lucy_eyes_d01.xbm (prevents grey gradient desaturation).
            $eyeMe = @($rc.materialEntries) | Where-Object { [string]$_.name.'$value' -eq "gradient_grey" -and [int]$_.isLocalInstance -eq 1 } | Select-Object -First 1
            if ($null -eq $eyeMe) { throw "Could not find local materialEntry 'gradient_grey' in lucy_eyes.mesh." }
            $eyeMat = $rc.localMaterialBuffer.materials[[int]$eyeMe.index]
            $eyeMat.baseMaterial.DepotPath.'$value' = "base\characters\common\eyes\circle_pink_eye.mi"
            $eyeMat.baseMaterial.DepotPath.'$storage' = "string"
            Set-JsonProp -Obj $eyeMat -Name "values" -Value @(
                [ordered]@{
                    '$type' = "rRef:ITexture"
                    Albedo = [ordered]@{
                        DepotPath = [ordered]@{ '$type' = "ResourcePath"; '$storage' = "string"; '$value' = "base\characters\appearances\edgerunners2076\lucy_eyes_d01.xbm" }
                        Flags = "Default"
                    }
                }
            )
        }

    Bake-PwaMorphMesh -MeshJsonPath (Join-Path $JsonDir "heb_000_pwa_c__basehead.mesh.json") `
        -MorphTargetJsonPath (Join-Path $JsonDir "heb_000_pwa__morphs.morphtarget.json") `
        -OutMeshJsonPath $LucyBrowsMeshJson -TargetNames $lucyAllTargets -MinExpectedDeltaMm 0.1

    Bake-PwaMorphMesh -MeshJsonPath (Join-Path $JsonDir "ht_000_pwa_c__basehead.mesh.json") `
        -MorphTargetJsonPath (Join-Path $JsonDir "ht_000_pwa__morphs.morphtarget.json") `
        -OutMeshJsonPath $LucyTeethMeshJson -TargetNames @("h073") -MinExpectedDeltaMm 0.1

    Bake-PwaMorphMesh -MeshJsonPath (Join-Path $JsonDir "hx_000_pwa_c__basehead_makeup_eyes_01.mesh.json") `
        -MorphTargetJsonPath (Join-Path $JsonDir "hx_000_pwa__morphs_makeup_eyes_01.morphtarget.json") `
        -OutMeshJsonPath $LucyMakeupEyesMeshJson -TargetNames $lucyAllTargets -MinExpectedDeltaMm 0.1 `
        -PostPatchMeshObj {
            param($mObj)
            $rc = $mObj.Data.RootChunk
            $mkMe = @($rc.materialEntries) | Where-Object { [string]$_.name.'$value' -eq "red_05" -and [int]$_.isLocalInstance -eq 1 } | Select-Object -First 1
            if ($null -eq $mkMe) { throw "Could not find local materialEntry 'red_05' in lucy_makeup_eyes.mesh." }
            $mkMat = $rc.localMaterialBuffer.materials[[int]$mkMe.index]
            Set-JsonProp -Obj $mkMat -Name "values" -Value @(
                [ordered]@{
                    '$type' = "rRef:ITexture"
                    DiffuseTexture = [ordered]@{
                        DepotPath = [ordered]@{ '$type' = "ResourcePath"; '$storage' = "string"; '$value' = "base\characters\appearances\edgerunners2076\lucy_makeup_eyes_d01.xbm" }
                        Flags = "Default"
                    }
                }
            )
        }

    Bake-PwaMorphMesh -MeshJsonPath (Join-Path $JsonDir "hx_000_pwa_c__basehead_makeup_lips_01.mesh.json") `
        -MorphTargetJsonPath (Join-Path $JsonDir "hx_000_pwa__morphs_makeup_lips_01.morphtarget.json") `
        -OutMeshJsonPath $LucyMakeupLipsMeshJson -TargetNames $lucyAllTargets -MinExpectedDeltaMm 0.1

    # Reuse the shared pwa basehead meshes & morphtargets in TEMP for Rebecca's natural cute petite face.
    $rebeccaAllTargets = @("h041", "h052", "h043", "h054", "h105")
    Bake-PwaMorphMesh -MeshJsonPath (Join-Path $JsonDir "h0_000_pwa_c__basehead.mesh.json") `
        -MorphTargetJsonPath (Join-Path $JsonDir "h0_000_pwa__morphs.morphtarget.json") `
        -OutMeshJsonPath $RebeccaHeadMeshJson -TargetNames $rebeccaAllTargets -PostPatchMeshObj $patchPorcelainHeadSkin

    Bake-PwaMorphMesh -MeshJsonPath (Join-Path $JsonDir "he_000_pwa_c__basehead.mesh.json") `
        -MorphTargetJsonPath (Join-Path $JsonDir "he_000_pwa__morphs.morphtarget.json") `
        -OutMeshJsonPath $RebeccaEyesMeshJson -TargetNames @("h041") -MinExpectedDeltaMm 0.1 `
        -PostPatchMeshObj {
            param($mObj)
            foreach ($a in @($mObj.Data.RootChunk.appearances)) {
                if ([string]$a.Data.name.'$value' -eq "rebecca_baby_pink") {
                    foreach ($cm in @($a.Data.chunkMaterials)) {
                        if ([string]$cm.'$value' -eq "eyelashes_MAT") {
                            $cm.'$value' = "eyelashes__black_carbon"
                        }
                    }
                }
            }
        }

    Bake-PwaMorphMesh -MeshJsonPath (Join-Path $JsonDir "heb_000_pwa_c__basehead.mesh.json") `
        -MorphTargetJsonPath (Join-Path $JsonDir "heb_000_pwa__morphs.morphtarget.json") `
        -OutMeshJsonPath $RebeccaBrowsMeshJson -TargetNames $rebeccaAllTargets -MinExpectedDeltaMm 0.1

    Bake-PwaMorphMesh -MeshJsonPath (Join-Path $JsonDir "ht_000_pwa_c__basehead.mesh.json") `
        -MorphTargetJsonPath (Join-Path $JsonDir "ht_000_pwa__morphs.morphtarget.json") `
        -OutMeshJsonPath $RebeccaTeethMeshJson -TargetNames @("h043") -MinExpectedDeltaMm 0.1

    Bake-PwaMorphMesh -MeshJsonPath (Join-Path $JsonDir "hx_000_pwa_c__basehead_makeup_eyes_01.mesh.json") `
        -MorphTargetJsonPath (Join-Path $JsonDir "hx_000_pwa__morphs_makeup_eyes_01.morphtarget.json") `
        -OutMeshJsonPath $RebeccaMakeupEyesMeshJson -TargetNames $rebeccaAllTargets -MinExpectedDeltaMm 0.1

    Bake-PwaMorphMesh -MeshJsonPath (Join-Path $JsonDir "hx_000_pwa_c__basehead_makeup_lips_01.mesh.json") `
        -MorphTargetJsonPath (Join-Path $JsonDir "hx_000_pwa__morphs_makeup_lips_01.morphtarget.json") `
        -OutMeshJsonPath $RebeccaMakeupLipsMeshJson -TargetNames $rebeccaAllTargets -MinExpectedDeltaMm 0.1

    Build-PureBlackMaineJacketMlsetupJson -SourceMlsetupJsonPath (Join-Path $JsonDir "ml_t2_064_pma_jacket__t2_player_heavy.mlsetup.json") `
        -OutMlsetupJsonPath $MaineJacketMlJson
    Build-PatchedMlsetupMeshJson -SourceMeshJsonPath (Join-Path $JsonDir "t2_064_mb_jacket__t2_player_heavy.mesh.json") `
        -OutMeshJsonPath $MaineJacketMeshJson -MaterialIndex 0 `
        -NewMlsetupDepotPath "base\characters\appearances\edgerunners2076\maine_jacket.mlsetup"

    Build-SolidWhiteMlsetupJson -SourceMlsetupJsonPath (Join-Path $JsonDir "ml_t2_139_wa_jacket__white.mlsetup.json") `
        -OutMlsetupJsonPath $LucyBoleroMlJson
    Build-PatchedMlsetupMeshJson -SourceMeshJsonPath (Join-Path $JsonDir "t2_139_wa_jacket__bolero.mesh.json") `
        -OutMeshJsonPath $LucyBoleroMeshJson -MaterialIndex 2 `
        -NewMlsetupDepotPath "base\characters\appearances\edgerunners2076\lucy_bolero_white.mlsetup"

    Build-SolidWhiteMlsetupJson -SourceMlsetupJsonPath (Join-Path $JsonDir "ml_t1_082_wa_tank__casual.mlsetup.json") `
        -OutMlsetupJsonPath $LucyTopMlJson
    Build-PatchedMlsetupMeshJson -SourceMeshJsonPath (Join-Path $JsonDir "t1_082_wa_tank__casual.mesh.json") `
        -OutMeshJsonPath $LucyTopMeshJson -MaterialIndex 0 `
        -NewMlsetupDepotPath "base\characters\appearances\edgerunners2076\lucy_top_white.mlsetup"

    Build-SolidWhiteMlsetupJson -SourceMlsetupJsonPath (Join-Path $JsonDir "purple.mlsetup.json") `
        -OutMlsetupJsonPath $LucyHoodieMlJson -ColorScale "f9cb05_69039f"
    Build-PatchedMlsetupMeshJson -SourceMeshJsonPath (Join-Path $JsonDir "t2_006_wa_hood__loose.mesh.json") `
        -OutMeshJsonPath $LucyHoodieMeshJson -MaterialIndex 9 `
        -NewMlsetupDepotPath "base\characters\appearances\edgerunners2076\lucy_hoodie_lavender.mlsetup"

    Build-SolidWhiteMlsetupJson -SourceMlsetupJsonPath (Join-Path $JsonDir "ml_l1_004_ma_pants__sweatpants_white.mlsetup.json") `
        -OutMlsetupJsonPath $LucyTrackpantsMlJson -ColorScale "f9cb05_69039f"
    Build-PatchedMlsetupMeshJson -SourceMeshJsonPath (Join-Path $JsonDir "l1_004_wa_pants__sweatpants.mesh.json") `
        -OutMeshJsonPath $LucyTrackpantsMeshJson -MaterialIndex 2 `
        -NewMlsetupDepotPath "base\characters\appearances\edgerunners2076\lucy_trackpants_lavender.mlsetup"

    Build-PaleBodyMeshJson -SourceMeshJsonPath (Join-Path $JsonDir "t0_000_wa_base__full.mesh.json") -OutMeshJsonPath $PaleBodyMeshJson
    Build-PaleSeamfixMeshJson -SourceMeshJsonPath (Join-Path $JsonDir "t0_000_pwa_base__full_seamfix.mesh.json") -OutMeshJsonPath $PaleSeamfixMeshJson

    # Original brighter Lucy & Rebecca hair profiles (.hp) + custom hair meshes (keeping hair_dangle!).
    Build-HairProfileJson -SourceHpJsonPath (Join-Path $JsonDir "silver_rose.hp.json") -OutHpJsonPath $LucyHairHpJson `
        -RootToTipStops @(
            @{ V = 0.00; R = 245; G = 248; B = 255 },
            @{ V = 0.38; R = 238; G = 242; B = 252 },
            @{ V = 0.72; R = 255; G = 196; B = 226 },
            @{ V = 1.00; R = 168; G = 250; B = 242 }
        ) `
        -IdStops @(
            @{ V = 0.00; R = 248; G = 250; B = 255 },
            @{ V = 0.35; R = 255; G = 212; B = 235 },
            @{ V = 0.70; R = 185; G = 252; B = 244 },
            @{ V = 1.00; R = 255; G = 180; B = 220 }
        )
    Build-CustomHairMeshJson -SourceMeshJsonPath (Join-Path $JsonDir "hh_011_wa__demo.mesh.json") -OutMeshJsonPath $LucyHairMeshJson `
        -MaterialEntryName "silver_rose_cards" -HairProfileDepotPath "base\characters\appearances\edgerunners2076\lucy_hair_pastel.hp"
    Bake-HoodTuckedHairMeshJson -MeshJsonPath $LucyHairMeshJson
    # Un-tucked full-volume Lucy hair for hood-down lucy_david_jacket appearance (keeps hair_dangle!).
    Build-CustomHairMeshJson -SourceMeshJsonPath (Join-Path $JsonDir "hh_011_wa__demo.mesh.json") -OutMeshJsonPath $LucyHairOpenMeshJson `
        -MaterialEntryName "silver_rose_cards" -HairProfileDepotPath "base\characters\appearances\edgerunners2076\lucy_hair_pastel.hp"

    Build-HairProfileJson -SourceHpJsonPath (Join-Path $JsonDir "teal_ombre.hp.json") -OutHpJsonPath $RebeccaHairHpJson `
        -RootToTipStops @(
            @{ V = 0.00; R = 72;  G = 190; B = 172 },
            @{ V = 0.25; R = 110; G = 235; B = 212 },
            @{ V = 0.65; R = 120; G = 255; B = 228 },
            @{ V = 1.00; R = 165; G = 255; B = 238 }
        ) `
        -IdStops @(
            @{ V = 0.00; R = 120; G = 255; B = 228 },
            @{ V = 0.50; R = 145; G = 255; B = 234 },
            @{ V = 1.00; R = 170; G = 255; B = 242 }
        )
    Build-CustomHairMeshJson -SourceMeshJsonPath (Join-Path $JsonDir "hh_106_wa__ponytails.mesh.json") -OutMeshJsonPath $RebeccaHairMeshJson `
        -MaterialEntryName "teal_ombre_cards" -HairProfileDepotPath "base\characters\appearances\edgerunners2076\rebecca_hair_mint.hp"

    # Original Rebecca porcelain body + neon-pink cyber-circuit accents + clean bright oversized jacket.
    Build-PaleBodyMeshJson -SourceMeshJsonPath (Join-Path $JsonDir "t0_000_wa_base__full.mesh.json") -OutMeshJsonPath $RebeccaBodyMeshJson `
        -AlbedoDepotPath "base\characters\appearances\edgerunners2076\rebecca_body_d01.xbm"
    Build-RebeccaJacketMlsetupJson -SourceMlsetupJsonPath (Join-Path $JsonDir "ml_t2_064_pma_jacket__t2_player_heavy_green_blue.mlsetup.json") -OutMlsetupJsonPath $RebeccaJacketMlJson
    Build-PatchedMlsetupMeshJson -SourceMeshJsonPath (Join-Path $JsonDir "t2_064_pwa_jacket__t2_player_heavy.mesh.json") -OutMeshJsonPath $RebeccaJacketMeshJson `
        -MaterialIndex 9 -NewMlsetupDepotPath "base\characters\appearances\edgerunners2076\rebecca_jacket.mlsetup"
    Build-RebeccaSmallRigJson -WomanSmallRigJsonPath (Join-Path $JsonDir "woman_small.rig.json") `
        -WomanBaseRigJsonPath (Join-Path $JsonDir "woman_base.rig.json") `
        -OutRigJsonPath $RebeccaSmallRigJson

    # Procedural original .xbm textures staged directly into $StageAppDir.
    $TexWorkRoot = Join-Path $WorkDir "tex_work"
    Build-LucyEyesTextureXbm -SourceXbmPath $BaseEyeXbmPath -TexWorkDir (Join-Path $TexWorkRoot "lucy_eyes") -OutXbmPath (Join-Path $StageAppDir "lucy_eyes_d01.xbm")
    Build-LucyMakeupEyesTextureXbm -SourceXbmPath $BaseEyeMakeupXbmPath -TexWorkDir (Join-Path $TexWorkRoot "lucy_makeup") -OutXbmPath (Join-Path $StageAppDir "lucy_makeup_eyes_d01.xbm")
    Build-RebeccaBodyTextureXbm -SourceXbmPath $BaseWaBodyXbmPath -TexWorkDir (Join-Path $TexWorkRoot "rebecca_body") -OutXbmPath (Join-Path $StageAppDir "rebecca_body_d01.xbm")

    Write-Host "[5/6] Deserializing all CR2W files & packing 54 files into archive/pc/mod/Edgerunners2076.archive..."
    foreach ($spec in $entSpecs) {
        Invoke-Wkit -Arguments @("convert", "deserialize", $spec.Out, "-o", $spec.StageDir) | Out-Null
        $patchedName = [System.IO.Path]::GetFileNameWithoutExtension($spec.Out)
        $deserPath = Join-Path $spec.StageDir $patchedName
        $finalPath = Join-Path $spec.StageDir $spec.FinalName
        if (Test-Path -LiteralPath $finalPath) { Remove-Item -LiteralPath $finalPath -Force }
        Move-Item -LiteralPath $deserPath -Destination $finalPath -Force
    }

    $customAssetJsons = @(
        $RebeccaDedicatedEntJson, $RebeccaSmallRigJson,
        $DavidAppJson, $LucyAppJson, $LucyDavidJacketAppJson, $KiwiAppJson, $MaineAppJson, $RebeccaAppJson,
        $KiwiHeadMeshJson, $KiwiEyesMeshJson, $KiwiBrowsMeshJson, $KiwiTeethMeshJson, $KiwiMakeupEyesMeshJson, $KiwiMakeupLipsMeshJson,
        $LucyHeadMeshJson, $LucyEyesMeshJson, $LucyBrowsMeshJson, $LucyTeethMeshJson, $LucyMakeupEyesMeshJson, $LucyMakeupLipsMeshJson,
        $RebeccaHeadMeshJson, $RebeccaEyesMeshJson, $RebeccaBrowsMeshJson, $RebeccaTeethMeshJson, $RebeccaMakeupEyesMeshJson, $RebeccaMakeupLipsMeshJson,
        $PaleBodyMeshJson, $PaleSeamfixMeshJson,
        $LucyHairHpJson, $LucyHairMeshJson, $LucyHairOpenMeshJson,
        $RebeccaHairHpJson, $RebeccaHairMeshJson,
        $RebeccaBodyMeshJson,
        $RebeccaJacketMlJson, $RebeccaJacketMeshJson,
        $MaineJacketMlJson, $MaineJacketMeshJson,
        $LucyBoleroMlJson, $LucyBoleroMeshJson,
        $LucyTopMlJson, $LucyTopMeshJson,
        $LucyHoodieMlJson, $LucyHoodieMeshJson,
        $LucyTrackpantsMlJson, $LucyTrackpantsMeshJson
    )
    foreach ($assetJson in $customAssetJsons) {
        Invoke-Wkit -Arguments @("convert", "deserialize", $assetJson, "-o", $StageAppDir) | Out-Null
    }

    # Patch enemy takedown & disposal .workspot files so petite rebecca_woman_small.rig matches woman_base.rig animsets.
    $WorkspotExtractDir = Join-Path $WorkDir "workspot_extract"
    $WorkspotJsonDir = Join-Path $WorkDir "workspot_json"
    New-Item -ItemType Directory -Path $WorkspotExtractDir, $WorkspotJsonDir -Force | Out-Null
    $wsRegex = "(base\\gameplay\\workspots\\takedowns\\(.*enemy.*|stealth_takedown_target)|base\\gameplay\\workspots\\devices\\npc\\npc_disposal_takedown_.*)\.workspot$"
    Invoke-Wkit -Arguments @("unbundle", $MemGeneralArchive, "-o", $WorkspotExtractDir, "-r", $wsRegex) | Out-Null
    $extractedWorkspots = @(Get-ChildItem -Path $WorkspotExtractDir -Recurse -Filter "*.workspot" -File)
    $patchedWorkspotDepotPaths = New-Object System.Collections.Generic.List[string]
    $womanBaseRigDepot = "base\characters\base_entities\woman_base\woman_base.rig"
    $rebeccaSmallRigDepot = "base\characters\appearances\edgerunners2076\rebecca_woman_small.rig"
    foreach ($wsFile in $extractedWorkspots) {
        $relDepot = $wsFile.FullName.Substring($WorkspotExtractDir.Length + 1)
        if ($relDepot -match "(boss\\|player_|animal_boss_|t_flathead_)") { continue }
        Invoke-Wkit -Arguments @("convert", "serialize", $wsFile.FullName, "-o", $WorkspotJsonDir) | Out-Null
        $wsJsonPath = Join-Path $WorkspotJsonDir ($wsFile.Name + ".json")
        if (-not (Test-Path -LiteralPath $wsJsonPath)) { continue }
        $wsObj = Get-Content -LiteralPath $wsJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
        $tree = $wsObj.Data.RootChunk.workspotTree.Data
        if ($null -eq $tree -or $null -eq $tree.PSObject.Properties["finalAnimsets"]) { continue }
        $animsets = @($tree.finalAnimsets)
        $wbEntry = $null
        $alreadyHasReb = $false
        foreach ($as in $animsets) {
            if ($null -ne $as.PSObject.Properties["rig"] -and $null -ne $as.rig -and $null -ne $as.rig.DepotPath) {
                $rPath = [string]$as.rig.DepotPath.'$value'
                if ($rPath -eq $womanBaseRigDepot -and $null -eq $wbEntry) { $wbEntry = $as }
                if ($rPath -eq $rebeccaSmallRigDepot) { $alreadyHasReb = $true }
            }
        }
        if ($null -eq $wbEntry) { continue }
        if (-not $alreadyHasReb) {
            $rebEntry = Deep-Clone $wbEntry
            $rebEntry.rig.DepotPath.'$value' = $rebeccaSmallRigDepot
            $rebEntry.rig.DepotPath.'$storage' = "string"
            $newAnimsets = New-Object System.Collections.ArrayList
            foreach ($as in $animsets) { [void]$newAnimsets.Add($as) }
            [void]$newAnimsets.Add($rebEntry)
            $tree.finalAnimsets = $newAnimsets
        }
        $patchedWsJson = Join-Path $WorkspotJsonDir ($wsFile.Name + ".patched.json")
        [System.IO.File]::WriteAllText($patchedWsJson, ($wsObj | ConvertTo-Json -Depth 100), (New-Object System.Text.UTF8Encoding($false)))
        $destDir = Split-Path -Path (Join-Path $StageRoot $relDepot) -Parent
        if (-not (Test-Path -LiteralPath $destDir)) { New-Item -ItemType Directory -Path $destDir -Force | Out-Null }
        $deserWsOut = Invoke-Wkit -Arguments @("convert", "deserialize", $patchedWsJson, "-o", $destDir)
        if ($deserWsOut -match "\[\s*\d+:\s*Error") { throw "Failed to deserialize patched workspot '$relDepot':`n$deserWsOut" }
        $deserWsFile = Join-Path $destDir ($wsFile.Name + ".patched")
        $finalWsFile = Join-Path $destDir $wsFile.Name
        if (Test-Path -LiteralPath $finalWsFile) { Remove-Item -LiteralPath $finalWsFile -Force }
        Move-Item -LiteralPath $deserWsFile -Destination $finalWsFile -Force
        [void]$patchedWorkspotDepotPaths.Add($relDepot)
    }
    if ($patchedWorkspotDepotPaths.Count -lt 12) {
        throw "Expected >= 12 patched takedown/disposal workspots, got $($patchedWorkspotDepotPaths.Count)."
    }
    foreach ($reqWs in @("enemy_grapple_workspot.workspot", "stealth_takedown_target.workspot", "enemy_kill_choice_workspot.workspot", "enemy_spare_choice_workspot.workspot", "enemy_instant_takedown.workspot")) {
        if (-not ($patchedWorkspotDepotPaths | Where-Object { $_ -like "*$reqWs" })) {
            throw "Required takedown workspot '$reqWs' was not patched."
        }
    }
    Write-Host ("  - Patched {0} enemy takedown/disposal .workspot files with rebecca_woman_small.rig." -f $patchedWorkspotDepotPaths.Count)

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

    Write-Host "[6/6] Running built-in archiveinfo & CR2W serialize round-trip check on all 54 packed files..."
    $archiveListOut = Invoke-Wkit -Arguments @("archiveinfo", $OutArchivePath, "-l")
    $expectedDepotPaths = @(
        "base\quest\minor_quests\mq025\characters\mq025_cesar.ent",
        "ep1\quest\primary_characters\songbird.ent",
        "base\quest\main_quests\part1\q112\characters\q112_arasaka_netrunner.ent",
        "base\quest\tertiary_characters\placide.ent",
        "ep1\characters\entities\gang\gang__ep1_tyger_wa.ent",
        "base\characters\appearances\edgerunners2076\rebecca.ent",
        "base\characters\appearances\edgerunners2076\rebecca_woman_small.rig",
        "base\characters\appearances\edgerunners2076\david_martinez.app",
        "base\characters\appearances\edgerunners2076\lucy_edgerunner.app",
        "base\characters\appearances\edgerunners2076\lucy_david_jacket.app",
        "base\characters\appearances\edgerunners2076\kiwi_edgerunner.app",
        "base\characters\appearances\edgerunners2076\maine_edgerunner.app",
        "base\characters\appearances\edgerunners2076\rebecca_edgerunner.app",
        "base\characters\appearances\edgerunners2076\kiwi_head.mesh",
        "base\characters\appearances\edgerunners2076\kiwi_eyes.mesh",
        "base\characters\appearances\edgerunners2076\kiwi_brows.mesh",
        "base\characters\appearances\edgerunners2076\kiwi_teeth.mesh",
        "base\characters\appearances\edgerunners2076\kiwi_makeup_eyes.mesh",
        "base\characters\appearances\edgerunners2076\kiwi_makeup_lips.mesh",
        "base\characters\appearances\edgerunners2076\lucy_head.mesh",
        "base\characters\appearances\edgerunners2076\lucy_eyes.mesh",
        "base\characters\appearances\edgerunners2076\lucy_brows.mesh",
        "base\characters\appearances\edgerunners2076\lucy_teeth.mesh",
        "base\characters\appearances\edgerunners2076\lucy_makeup_eyes.mesh",
        "base\characters\appearances\edgerunners2076\lucy_makeup_lips.mesh",
        "base\characters\appearances\edgerunners2076\rebecca_head.mesh",
        "base\characters\appearances\edgerunners2076\rebecca_eyes.mesh",
        "base\characters\appearances\edgerunners2076\rebecca_brows.mesh",
        "base\characters\appearances\edgerunners2076\rebecca_teeth.mesh",
        "base\characters\appearances\edgerunners2076\rebecca_makeup_eyes.mesh",
        "base\characters\appearances\edgerunners2076\rebecca_makeup_lips.mesh",
        "base\characters\appearances\edgerunners2076\edgerunners_wa_body_pale.mesh",
        "base\characters\appearances\edgerunners2076\edgerunners_wa_seamfix_pale.mesh",
        "base\characters\appearances\edgerunners2076\lucy_hair.mesh",
        "base\characters\appearances\edgerunners2076\lucy_hair_open.mesh",
        "base\characters\appearances\edgerunners2076\lucy_hair_pastel.hp",
        "base\characters\appearances\edgerunners2076\lucy_eyes_d01.xbm",
        "base\characters\appearances\edgerunners2076\lucy_makeup_eyes_d01.xbm",
        "base\characters\appearances\edgerunners2076\rebecca_hair.mesh",
        "base\characters\appearances\edgerunners2076\rebecca_hair_mint.hp",
        "base\characters\appearances\edgerunners2076\rebecca_body.mesh",
        "base\characters\appearances\edgerunners2076\rebecca_body_d01.xbm",
        "base\characters\appearances\edgerunners2076\rebecca_jacket.mesh",
        "base\characters\appearances\edgerunners2076\rebecca_jacket.mlsetup",
        "base\characters\appearances\edgerunners2076\maine_jacket.mesh",
        "base\characters\appearances\edgerunners2076\maine_jacket.mlsetup",
        "base\characters\appearances\edgerunners2076\lucy_bolero.mesh",
        "base\characters\appearances\edgerunners2076\lucy_bolero_white.mlsetup",
        "base\characters\appearances\edgerunners2076\lucy_top.mesh",
        "base\characters\appearances\edgerunners2076\lucy_top_white.mlsetup",
        "base\characters\appearances\edgerunners2076\lucy_hoodie.mesh",
        "base\characters\appearances\edgerunners2076\lucy_hoodie_lavender.mlsetup",
        "base\characters\appearances\edgerunners2076\lucy_trackpants.mesh",
        "base\characters\appearances\edgerunners2076\lucy_trackpants_lavender.mlsetup"
    ) + @($patchedWorkspotDepotPaths)
    foreach ($dp in $expectedDepotPaths) {
        if ($archiveListOut -notmatch [regex]::Escape($dp)) {
            throw "Round-trip check failed: missing '$dp' in packed archive."
        }
    }

    Invoke-Wkit -Arguments @("unbundle", $OutArchivePath, "-o", $RoundTripExtractDir) | Out-Null
    $extractedFiles = @(Get-ChildItem -Path $RoundTripExtractDir -Recurse -File)
    if ($extractedFiles.Count -ne $expectedDepotPaths.Count) {
        throw "Round-trip check failed: expected $($expectedDepotPaths.Count) extracted files, got $($extractedFiles.Count)."
    }

    foreach ($ef in $extractedFiles) {
        Invoke-Wkit -Arguments @("convert", "serialize", $ef.FullName, "-o", $RoundTripJsonDir) | Out-Null
        $rtJsonPath = Join-Path $RoundTripJsonDir ($ef.Name + ".json")
        if (-not (Test-Path -LiteralPath $rtJsonPath)) {
            throw "Round-trip serialize failed for '$($ef.Name)'."
        }
        $rtObj = Get-Content -LiteralPath $rtJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($ef.Extension -eq ".ent") {
            $rtApps = @($rtObj.Data.RootChunk.appearances)
            $expTotal = $expectedEntTotals[$ef.Name].TotalCount
            if ($rtApps.Count -ne $expTotal) {
                throw "Round-trip .ent check failed for '$($ef.Name)': expected $expTotal appearances, got $($rtApps.Count)."
            }
            if ($ef.Name -eq "rebecca.ent") {
                if ([string]$rtObj.Data.RootChunk.defaultAppearance.'$value' -ne "rebecca_edgerunner") {
                    throw "Round-trip rebecca.ent defaultAppearance is not 'rebecca_edgerunner'."
                }
                $rtRootChunk = @($rtObj.Data.RootChunk.compiledData.Data.Chunks) | Where-Object { $null -ne $_.PSObject.Properties["name"] -and [string]$_.name.'$value' -eq "root" } | Select-Object -First 1
                $rtDefChunk = @($rtObj.Data.RootChunk.compiledData.Data.Chunks) | Where-Object { $null -ne $_.PSObject.Properties["name"] -and [string]$_.name.'$value' -eq "deformations" } | Select-Object -First 1
                if ($null -eq $rtRootChunk -or [string]$rtRootChunk.rig.DepotPath.'$value' -ne "base\characters\appearances\edgerunners2076\rebecca_woman_small.rig") {
                    throw "Round-trip rebecca.ent root chunk missing custom full-ragdoll rebecca_woman_small.rig."
                }
                if ([string]$rtRootChunk.controlBinding.Data.bindName.'$value' -ne "AnimationControllerComponent") {
                    throw "Round-trip rebecca.ent root chunk controlBinding is not AnimationControllerComponent."
                }
                if ($null -eq $rtDefChunk -or
                    [string]$rtDefChunk.rig.DepotPath.'$value' -ne "base\characters\base_entities\woman_small\deformations_rigs\woman_small_deformations.rig" -or
                    [string]$rtDefChunk.graph.DepotPath.'$value' -ne "base\characters\base_entities\woman_small\deformations_rigs\woman_small_deformations.animgraph") {
                    throw "Round-trip rebecca.ent deformations chunk missing native woman_small_deformations rig/animgraph."
                }
            }
        } elseif ($ef.Extension -eq ".app") {
            $rtDef = $rtObj.Data.RootChunk.appearances[0].Data
            $rtComps = @($rtDef.components)
            $rtChunks = @($rtDef.compiledData.Data.Chunks)
            if ($rtComps.Count -ne $rtChunks.Count -or $rtComps.Count -lt 5) {
                throw "Round-trip .app check failed for '$($ef.Name)': invalid component/chunk counts ($($rtComps.Count) vs $($rtChunks.Count))."
            }
            $proxyFound = $rtComps | Where-Object { $null -ne $_.PSObject.Properties["name"] -and $_.name.'$value' -eq "AppearanceProxyMesh" }
            if ($proxyFound) {
                throw "Round-trip .app check failed for '$($ef.Name)': AppearanceProxyMesh was not stripped."
            }
            $fakeRootFound = $rtComps | Where-Object { $null -ne $_.PSObject.Properties["name"] -and [string]$_.name.'$value' -match "_root$" }
            if ($fakeRootFound) {
                throw "Round-trip .app check failed for '$($ef.Name)': fake *_root component '$($fakeRootFound[0].name.'$value')' must not exist in .app."
            }
            $rtRaw = Get-Content -LiteralPath $rtJsonPath -Raw -Encoding UTF8

            if ($ef.Name -in @("lucy_edgerunner.app", "lucy_david_jacket.app", "kiwi_edgerunner.app", "rebecca_edgerunner.app")) {
                $hdComp = $rtComps | Where-Object { $null -ne $_.PSObject.Properties["name"] -and [string]$_.name.'$value' -eq "hair_dangle" -and [string]$_.'$type' -eq "entAnimatedComponent" }
                if (-not $hdComp) { throw "Round-trip $($ef.Name) missing hair_dangle entAnimatedComponent." }

                $hairCompName = if ($ef.Name -in @("lucy_edgerunner.app", "lucy_david_jacket.app")) { "lucy_hair_demo" } elseif ($ef.Name -eq "kiwi_edgerunner.app") { "kiwi_hair_evelyn" } else { "rebecca_hair_ponytails" }
                $hairChunk = $rtChunks | Where-Object { $null -ne $_.PSObject.Properties["name"] -and [string]$_.name.'$value' -eq $hairCompName } | Select-Object -First 1
                if ($null -eq $hairChunk) { throw "Round-trip $($ef.Name) missing hair chunk '$hairCompName'." }
                if ([string]$hairChunk.skinning.Data.bindName.'$value' -ne "hair_dangle") { throw "Round-trip $($ef.Name) hair '$hairCompName' skinning not bound to hair_dangle." }
                if ([int]$hairChunk.autoHideDistance -ne 50 -or [string]$hairChunk.LODMode -ne "AlwaysVisible") { throw "Round-trip $($ef.Name) hair '$hairCompName' missing autoHideDistance=50 / LODMode=AlwaysVisible." }

                foreach ($chCheck in $rtChunks) {
                    $chn = if ($null -ne $chCheck.PSObject.Properties["name"] -and $null -ne $chCheck.name) { [string]$chCheck.name.'$value' } else { "" }
                    if ($chn -match "(makeup_eyes|makeup_lips|neck_seamfix)$" -and [int]$chCheck.autoHideDistance -ne 0) {
                        throw "Round-trip $($ef.Name) component '$chn' has autoHideDistance=$($chCheck.autoHideDistance) (expected 0)."
                    }
                }
            }
            if ($ef.Name -eq "lucy_edgerunner.app") {
                foreach ($req in @("hh_011_wa__demo_dangle_skeleton.rig", "hh_011_wa__demo_dangle.animgraph", "h0_000_pwa_c__basehead_skeleton.rig", "h0_001_ma_c__player_rigsetup.facialsetup", "lucy_head.mesh", "01_ca_pale", "lucy_eyes.mesh", "gradient_grey", "lucy_brows.mesh", "blue_sapphire__03", "lucy_teeth.mesh", "teeth_001", "lucy_makeup_eyes.mesh", "red_05", "lucy_makeup_lips.mesh", "pink_01", "edgerunners_wa_seamfix_pale.mesh", "edgerunners_wa_body_pale.mesh", "18446735299101856770", "18446744073709550445", "lucy_hair.mesh", "silver_rose", "lucy_hoodie.mesh", "lucy_trackpants.mesh", "s1_068_wa_shoe__sneakers.mesh")) {
                    if ($rtRaw -notmatch [regex]::Escape($req)) { throw "Round-trip lucy_edgerunner.app missing expected token '$req'." }
                }
                foreach ($forbid in @("t0_000_wa_base__full_breast_big.mesh", "t1_091_wa_full__jumpsuit.mesh", "l1_047_wa_shorts__panties.mesh", "l0_001_wa_tights__stockings.mesh")) {
                    if ($rtRaw -match [regex]::Escape($forbid)) {
                        throw "Round-trip lucy_edgerunner.app still references forbidden mesh '$forbid'."
                    }
                }
            } elseif ($ef.Name -eq "lucy_david_jacket.app") {
                foreach ($req in @("hh_011_wa__demo_dangle_skeleton.rig", "hh_011_wa__demo_dangle.animgraph", "h0_000_pwa_c__basehead_skeleton.rig", "h0_001_ma_c__player_rigsetup.facialsetup", "lucy_head.mesh", "01_ca_pale", "lucy_eyes.mesh", "gradient_grey", "lucy_brows.mesh", "blue_sapphire__03", "lucy_teeth.mesh", "teeth_001", "lucy_makeup_eyes.mesh", "red_05", "lucy_makeup_lips.mesh", "pink_01", "edgerunners_wa_seamfix_pale.mesh", "edgerunners_wa_body_pale.mesh", "18446735299101856770", "lucy_hair_open.mesh", "silver_rose", "t2_161_pwa_jacket__edgerunners.mesh", "lucy_top.mesh", "lucy_trackpants.mesh", "s1_068_wa_shoe__sneakers.mesh")) {
                    if ($rtRaw -notmatch [regex]::Escape($req)) { throw "Round-trip lucy_david_jacket.app missing expected token '$req'." }
                }
                foreach ($forbid in @("lucy_hoodie.mesh", "lucy_hair.mesh", "t0_000_wa_base__full_breast_big.mesh")) {
                    if ($rtRaw -match [regex]::Escape($forbid)) {
                        throw "Round-trip lucy_david_jacket.app still references forbidden mesh '$forbid'."
                    }
                }
            } elseif ($ef.Name -eq "kiwi_edgerunner.app") {
                foreach ($req in @("hh_078_wa__evelyn_dangle_skeleton.rig", "hh_078_wa__evelyn_dangle.animgraph", "h0_000_pwa_c__basehead_skeleton.rig", "h0_001_ma_c__player_rigsetup.facialsetup", "kiwi_head.mesh", "01_ca_pale", "kiwi_eyes.mesh", "gradient_red", "kiwi_brows.mesh", "ginger_copper__03", "kiwi_teeth.mesh", "teeth_001", "kiwi_makeup_eyes.mesh", "black_19", "kiwi_makeup_lips.mesh", "violet_01", "edgerunners_wa_seamfix_pale.mesh", "edgerunners_wa_body_pale.mesh", "18446735849126237250", "blonde_golden", "t2_127_wa_jacket__evelyn.mesh", "red_leather", "t1_091_wa_full__jumpsuit.mesh", "red2", "h1_056_wa_mask__samurai.mesh")) {
                    if ($rtRaw -notmatch [regex]::Escape($req)) { throw "Round-trip kiwi_edgerunner.app missing expected token '$req'." }
                }
                if ($rtRaw -match [regex]::Escape("t0_000_wa_base__full_breast_big.mesh")) {
                    throw "Round-trip kiwi_edgerunner.app still references breast_big mesh."
                }
                $cybComp = $rtComps | Where-Object { $null -ne $_.PSObject.Properties["mesh"] -and $null -ne $_.mesh -and $null -ne $_.mesh.DepotPath -and [string]$_.mesh.DepotPath.'$value' -match "h1_023_wa_a__middle_arasaka_cyberware" }
                if ($cybComp) {
                    throw "Round-trip kiwi_edgerunner.app still contains Arasaka cyberware mesh component."
                }
            } elseif ($ef.Name -eq "rebecca_edgerunner.app") {
                foreach ($req in @("hh_106_wa__ponytails_dangle_skeleton.rig", "hh_106_wa__ponytails_dangle_skeleton.animgraph", "rebecca_head.mesh", "01_ca_pale", "rebecca_eyes.mesh", "rebecca_baby_pink", "rebecca_brows.mesh", "teal_ash__03", "rebecca_teeth.mesh", "rebecca_makeup_lips.mesh", "pink_03", "edgerunners_wa_seamfix_pale.mesh", "rebecca_body.mesh", "18446742973660790655", "rebecca_hair.mesh", "teal_ombre", "rebecca_jacket.mesh", "green_blue", "t1_098_wa_tank__bra_doll.mesh", "l1_019_wa_shorts__teen.mesh", "s1_038_wa_shoe__thick_sole.mesh")) {
                    if ($rtRaw -notmatch [regex]::Escape($req)) { throw "Round-trip rebecca_edgerunner.app missing expected token '$req'." }
                }
                if ($rtRaw -match [regex]::Escape("rebecca_makeup_eyes.mesh")) {
                    throw "Round-trip rebecca_edgerunner.app still references removed rebecca_makeup_eyes.mesh."
                }
            } elseif ($ef.Name -eq "maine_edgerunner.app") {
                foreach ($req in @("blonde_platinum", "golden", "04_ca_almond", "maine_jacket.mesh", "a0_004_mb_arms__body_mlstrm.mesh", "a0_004_mb_arms__cyber_mlstrm.mesh", "ml_chrome_doll", "18446727057330280515")) {
                    if ($rtRaw -notmatch [regex]::Escape($req)) { throw "Round-trip maine_edgerunner.app missing expected token '$req'." }
                }
            }
        } elseif ($ef.Extension -eq ".mesh") {
            $rtRaw = Get-Content -LiteralPath $rtJsonPath -Raw -Encoding UTF8
            if ($ef.Name -in @("lucy_head.mesh", "kiwi_head.mesh", "rebecca_head.mesh", "edgerunners_wa_body_pale.mesh", "edgerunners_wa_seamfix_pale.mesh", "rebecca_body.mesh")) {
                if ($rtRaw -notmatch '"TintScale"\s*:\s*-0\.72' -or $rtRaw -notmatch '"Blue"\s*:\s*236') {
                    throw "Round-trip $($ef.Name) missing porcelain TintScale=-0.72 or TintColor(255,242,236)."
                }
                if ($ef.Name -eq "edgerunners_wa_seamfix_pale.mesh" -and $rtRaw -notmatch [regex]::Escape("female_01_ca_pale.mi")) {
                    throw "Round-trip edgerunners_wa_seamfix_pale.mesh missing female_01_ca_pale.mi baseMaterial."
                }
                if ($ef.Name -eq "rebecca_body.mesh" -and $rtRaw -notmatch [regex]::Escape("rebecca_body_d01.xbm")) {
                    throw "Round-trip rebecca_body.mesh missing rebecca_body_d01.xbm."
                }
            }
            if ($ef.Name -in @("lucy_hair.mesh", "lucy_hair_open.mesh") -and ($rtRaw -notmatch [regex]::Escape("lucy_hair_pastel.hp") -or $rtRaw -notmatch [regex]::Escape("_master__long_bright.mi"))) {
                throw "Round-trip $($ef.Name) missing lucy_hair_pastel.hp or _master__long_bright.mi."
            }
            if ($ef.Name -eq "rebecca_hair.mesh" -and ($rtRaw -notmatch [regex]::Escape("rebecca_hair_mint.hp") -or $rtRaw -notmatch [regex]::Escape("_master__long_bright.mi"))) {
                throw "Round-trip rebecca_hair.mesh missing rebecca_hair_mint.hp or _master__long_bright.mi."
            }
            if ($ef.Name -eq "lucy_eyes.mesh" -and ($rtRaw -notmatch [regex]::Escape("lucy_eyes_d01.xbm") -or $rtRaw -notmatch [regex]::Escape("circle_pink_eye.mi"))) {
                throw "Round-trip lucy_eyes.mesh missing lucy_eyes_d01.xbm or circle_pink_eye.mi."
            }
            if ($ef.Name -eq "lucy_makeup_eyes.mesh" -and $rtRaw -notmatch [regex]::Escape("lucy_makeup_eyes_d01.xbm")) {
                throw "Round-trip lucy_makeup_eyes.mesh missing lucy_makeup_eyes_d01.xbm."
            }
            if (($ef.Name -eq "kiwi_eyes.mesh" -or $ef.Name -eq "lucy_eyes.mesh") -and $rtRaw -notmatch [regex]::Escape("eyelashes__ginger_copper")) {
                throw "Round-trip $($ef.Name) missing eyelashes__ginger_copper."
            }
            if ($ef.Name -eq "rebecca_eyes.mesh" -and ($rtRaw -notmatch [regex]::Escape("rebecca_baby_pink") -or $rtRaw -notmatch [regex]::Escape("eyelashes__black_carbon"))) {
                throw "Round-trip rebecca_eyes.mesh missing rebecca_baby_pink or eyelashes__black_carbon."
            }
            if ($ef.Name -eq "rebecca_jacket.mesh" -and $rtRaw -notmatch [regex]::Escape("rebecca_jacket.mlsetup")) {
                throw "Round-trip rebecca_jacket.mesh missing rebecca_jacket.mlsetup."
            }
            if ($ef.Name -eq "maine_jacket.mesh" -and $rtRaw -notmatch [regex]::Escape("maine_jacket.mlsetup")) {
                throw "Round-trip maine_jacket.mesh missing maine_jacket.mlsetup."
            }
            if ($ef.Name -eq "lucy_bolero.mesh" -and $rtRaw -notmatch [regex]::Escape("lucy_bolero_white.mlsetup")) {
                throw "Round-trip lucy_bolero.mesh missing lucy_bolero_white.mlsetup."
            }
            if ($ef.Name -eq "lucy_top.mesh" -and $rtRaw -notmatch [regex]::Escape("lucy_top_white.mlsetup")) {
                throw "Round-trip lucy_top.mesh missing lucy_top_white.mlsetup."
            }
            if ($ef.Name -eq "lucy_hoodie.mesh" -and $rtRaw -notmatch [regex]::Escape("lucy_hoodie_lavender.mlsetup")) {
                throw "Round-trip lucy_hoodie.mesh missing lucy_hoodie_lavender.mlsetup."
            }
            if ($ef.Name -eq "lucy_trackpants.mesh" -and $rtRaw -notmatch [regex]::Escape("lucy_trackpants_lavender.mlsetup")) {
                throw "Round-trip lucy_trackpants.mesh missing lucy_trackpants_lavender.mlsetup."
            }
        } elseif ($ef.Extension -eq ".mlsetup") {
            $rtRaw = Get-Content -LiteralPath $rtJsonPath -Raw -Encoding UTF8
            if ($ef.Name -match "lucy_.*_white\.mlsetup" -and $rtRaw -notmatch [regex]::Escape("2898f2_null")) {
                throw "Round-trip $($ef.Name) missing solid white colorScale 2898f2_null."
            }
            if ($ef.Name -match "lucy_.*_lavender\.mlsetup" -and $rtRaw -notmatch [regex]::Escape("f9cb05_69039f")) {
                throw "Round-trip $($ef.Name) missing pastel lavender colorScale f9cb05_69039f."
            }
            if ($ef.Name -eq "maine_jacket.mlsetup" -and $rtRaw -notmatch [regex]::Escape("3eaf77_null")) {
                throw "Round-trip maine_jacket.mlsetup missing pure black colorScale 3eaf77_null."
            }
            if ($ef.Name -eq "rebecca_jacket.mlsetup" -and ($rtRaw -notmatch [regex]::Escape("fcf1b4_null") -or $rtRaw -notmatch [regex]::Escape("c2162c_null"))) {
                throw "Round-trip rebecca_jacket.mlsetup missing teal/crimson colorScales."
            }
        } elseif ($ef.Extension -eq ".hp") {
            if ([string]$rtObj.Data.RootChunk.'$type' -ne "CHairProfile" -or @($rtObj.Data.RootChunk.gradientEntriesRootToTip).Count -lt 3) {
                throw "Round-trip $($ef.Name) invalid CHairProfile."
            }
        } elseif ($ef.Extension -eq ".rig") {
            $rtRig = $rtObj.Data.RootChunk
            if ([string]$rtRig.'$type' -ne "animRig" -or
                @($rtRig.boneNames).Count -ne 71 -or @($rtRig.trackNames).Count -ne 13 -or
                @($rtRig.ragdollDesc).Count -ne 22 -or @($rtRig.ragdollNames).Count -ne 22 -or
                @($rtRig.parts).Count -ne 37 -or @($rtRig.ikSetups).Count -ne 3 -or
                @($rtRig.retargets).Count -ne 1 -or @($rtRig.rigExtraTracks).Count -ne 24) {
                throw "Round-trip $($ef.Name) failed full-ragdoll animRig assertions."
            }
        } elseif ($ef.Extension -eq ".workspot") {
            $rtTree = $rtObj.Data.RootChunk.workspotTree.Data
            $rtFinal = @($rtTree.finalAnimsets)
            $hasWb = $false; $hasReb = $false
            foreach ($as in $rtFinal) {
                if ($null -ne $as.PSObject.Properties["rig"] -and $null -ne $as.rig -and $null -ne $as.rig.DepotPath) {
                    $rp = [string]$as.rig.DepotPath.'$value'
                    if ($rp -eq "base\characters\base_entities\woman_base\woman_base.rig") { $hasWb = $true }
                    if ($rp -eq "base\characters\appearances\edgerunners2076\rebecca_woman_small.rig") { $hasReb = $true }
                }
            }
            if (-not $hasWb -or -not $hasReb) {
                throw "Round-trip $($ef.Name) missing woman_base.rig ($hasWb) or rebecca_woman_small.rig ($hasReb) in finalAnimsets."
            }
        } elseif ($ef.Extension -eq ".xbm") {
            if ([string]$rtObj.Data.RootChunk.'$type' -ne "CBitmapTexture") {
                throw "Round-trip $($ef.Name) invalid CBitmapTexture."
            }
        }
    }

    $len = (Get-Item -LiteralPath $OutArchivePath).Length
    Write-Host "[PASS] Built & round-trip verified '$OutArchivePath' ($len bytes, $($expectedDepotPaths.Count)/$($expectedDepotPaths.Count) CR2W files valid)." -ForegroundColor Green
} finally {
    $env:DOTNET_ROOT = $prevDotnetRoot
}
