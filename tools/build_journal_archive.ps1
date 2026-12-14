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
    Write-Host "=== Building ArchiveXL Journal + Afterlife Seat Pack: Edgerunners2076_Journal.archive ==="

    $srcRaw = Get-Content -LiteralPath $SourceJournal -Raw -Encoding UTF8
    if ($srcRaw -match 'LocKey#') {
        throw "Source edgerunners2076.journal.json must use bare secondaryKeys (no 'LocKey#' prefix so ArchiveXL hashes them)."
    }
    $srcObj = $srcRaw | ConvertFrom-Json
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
    Write-Host "[1/4] Validated source edgerunners2076.journal.json (quest='$($questNode.id)', $srcObjCount objectives, zero LocKey# prefixes)."

    if (Test-Path -LiteralPath $WorkDir) {
        Remove-Item -LiteralPath $WorkDir -Recurse -Force
    }
    $InDir = Join-Path $WorkDir "in"
    $StageRoot = Join-Path $WorkDir "Edgerunners2076_Journal"
    $StageJournalDir = Join-Path $StageRoot "edgerunners2076\journal"
    $StageWorldDir = Join-Path $StageRoot "edgerunners2076\world"
    $StageEntitiesDir = Join-Path $StageRoot "edgerunners2076\entities"
    $VerifyDir = Join-Path $WorkDir "verify"
    New-Item -ItemType Directory -Path $InDir, $StageJournalDir, $StageWorldDir, $StageEntitiesDir, $VerifyDir -Force | Out-Null

    # 1. Stage source journal JSON
    $inJournalJson = Join-Path $InDir "edgerunners2076.journal.json"
    Copy-Item -LiteralPath $SourceJournal -Destination $inJournalJson -Force

    # 2. Emit minimal seat entity (.ent) + ArchiveXL streamingsector + streamingblock for NE Afterlife booth
    $sectorDepot = "edgerunners2076\world\edgerunners2076_afterlife.streamingsector"
    $blockDepot = "edgerunners2076\world\edgerunners2076_afterlife.streamingblock"
    $seatEntDepot = "edgerunners2076\entities\kiwi_booth_seat.ent"
    $seatWorkspot = "base\workspots\master\master_generic__sit_chair__sit_around__01.workspot"
    $seatNodeRef = '$/03_night_city/c_watson/little_china/#edgerunners_kiwi_booth_ws'
    $seatCompId = "9000207600000011"
    $seatCompName = "kiwiSeatWorkspot"
    if (-not ("EdgerunnersFnv1a64" -as [type])) {
        Add-Type -TypeDefinition @"
using System.Text;
public static class EdgerunnersFnv1a64 {
    public static string Compute(string text) {
        unchecked {
            ulong hash = 14695981039346656037UL;
            foreach (byte b in Encoding.UTF8.GetBytes(text)) {
                hash ^= b;
                hash *= 1099511628211UL;
            }
            return hash.ToString();
        }
    }
}
"@
    }
    $seatGlobalNodeHash = [EdgerunnersFnv1a64]::Compute($seatNodeRef)
    if ($seatGlobalNodeHash -ne "4752560078286223889") {
        throw "Unexpected FNV1a-64 hash for '$seatNodeRef': got '$seatGlobalNodeHash', expected '4752560078286223889'."
    }

    # Seat position (-1422.7, 1022.3, 16.90), yaw = 83 deg -> quaternion (0, 0, sin(41.5 deg), cos(41.5 deg))
    $nodeDataEntry = [ordered]@{
        '$type' = "worldCompiledNodeInstanceSetupInfo"
        dataGroup = "Base"
        externalInplaceResourceHash = [ordered]@{
            DepotPath = [ordered]@{ '$type' = "ResourcePath"; '$storage' = "uint64"; '$value' = "0" }
            Flags = "Default"
        }
        globalNodeId = [ordered]@{ '$type' = "worldGlobalNodeID"; hash = $seatGlobalNodeHash }
        instanceIndex = 4294967295
        nodeFlags = "FLAG_AllowForceStreamIn"
        nodeIdx = "0"
        patchedNode = [ordered]@{ '$type' = "NodeRef"; '$storage' = "uint64"; '$value' = "0" }
        preboostStreamingRefPoint = [ordered]@{ '$type' = "Vector3"; X = -1422.7; Y = 1022.3; Z = 16.9 }
        proxyMeshId = [ordered]@{ '$type' = "worldGlobalNodeID"; hash = "0" }
        scale = [ordered]@{ '$type' = "Vector3"; X = 1.0; Y = 1.0; Z = 1.0 }
        secondaryRefPointDistance = 0.0
        secondaryRefPointPosition = [ordered]@{ '$type' = "Vector3"; X = -1422.7; Y = 1022.3; Z = 16.9 }
        streamingDistance = 80.0
        streamingPriority = "1"
        streamingRefPoint = [ordered]@{ '$type' = "Vector3"; X = -1422.7; Y = 1022.3; Z = 16.9 }
        todvisMask = "0"
        transform = [ordered]@{
            '$type' = "Transform"
            orientation = [ordered]@{ '$type' = "Quaternion"; i = 0.0; j = 0.0; k = 0.6626200; r = 0.7489557 }
            position = [ordered]@{ '$type' = "Vector4"; W = 0.0; X = -1422.7; Y = 1022.3; Z = 16.9 }
        }
    }

    $seatEntityChunk = [ordered]@{
        '$type' = "gameObject"
        customCameraTarget = "ECCTV_All"
        renderSceneLayerMask = "Default"
    }

    $seatWorkspotComp = [ordered]@{
        '$type' = "workWorkspotResourceComponent"
        deviceWorkspotResourceSync = [ordered]@{
            DepotPath = [ordered]@{ '$type' = "ResourcePath"; '$storage' = "uint64"; '$value' = "0" }
            Flags = "Default"
        }
        id = $seatCompId
        isReplicable = 0
        localTransform = [ordered]@{
            '$type' = "WorldTransform"
            Orientation = [ordered]@{ '$type' = "Quaternion"; i = 0; j = 0; k = 0; r = 1 }
            Position = [ordered]@{
                '$type' = "WorldPosition"
                x = [ordered]@{ '$type' = "FixedPoint"; Bits = 0 }
                y = [ordered]@{ '$type' = "FixedPoint"; Bits = 0 }
                z = [ordered]@{ '$type' = "FixedPoint"; Bits = 0 }
            }
        }
        name = [ordered]@{ '$type' = "CName"; '$storage' = "string"; '$value' = $seatCompName }
        npcWorkspotResourceSync = [ordered]@{
            DepotPath = [ordered]@{ '$type' = "ResourcePath"; '$storage' = "uint64"; '$value' = "0" }
            Flags = "Default"
        }
        parentTransform = $null
        shouldCrouch = 0
        syncSlotName = [ordered]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "None" }
        workspotResource = [ordered]@{
            DepotPath = [ordered]@{ '$type' = "ResourcePath"; '$storage' = "string"; '$value' = $seatWorkspot }
            Flags = "Default"
        }
    }

    $seatEntJson = [ordered]@{
        Header = [ordered]@{
            WKitJsonVersion = "0.0.9"
            GameVersion = 2500
            DataType = "CR2W"
        }
        Data = [ordered]@{
            Version = 195
            BuildVersion = 0
            RootChunk = [ordered]@{
                '$type' = "entEntityTemplate"
                appearances = @()
                backendDataOverrides = @()
                bindingOverrides = @()
                compiledData = [ordered]@{
                    BufferId = "0"
                    Flags = 7471104
                    Type = "WolvenKit.RED4.Archive.Buffer.RedPackage, WolvenKit.RED4, Version=10.0.0.0, Culture=neutral, PublicKeyToken=null"
                    Data = [ordered]@{
                        Version = 4
                        Sections = 2
                        CruidIndex = 0
                        CruidDict = [ordered]@{
                            "0" = "0"
                            "1" = $seatCompId
                        }
                        Chunks = @($seatEntityChunk, $seatWorkspotComp)
                    }
                }
                compiledEntityLODFlags = 0
                componentResolveSettings = @()
                components = @($seatWorkspotComp)
                cookingPlatform = "PLATFORM_PC"
                defaultAppearance = [ordered]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "default" }
                entity = [ordered]@{
                    HandleId = "0"
                    Data = $seatEntityChunk
                }
                includeInstanceBuffer = $null
                includes = @()
                inplaceResources = @()
                localData = $null
                resolvedDependencies = @()
                visualTagsSchema = $null
            }
            EmbeddedFiles = @()
        }
    }

    $sectorJson = [ordered]@{
        Header = [ordered]@{
            WKitJsonVersion = "0.0.9"
            GameVersion = 2500
            DataType = "CR2W"
        }
        Data = [ordered]@{
            Version = 195
            BuildVersion = 0
            RootChunk = [ordered]@{
                '$type' = "worldStreamingSector"
                category = "Exterior"
                cookingPlatform = "PLATFORM_PC"
                externInplaceResource = [ordered]@{
                    DepotPath = [ordered]@{ '$type' = "ResourcePath"; '$storage' = "uint64"; '$value' = "0" }
                    Flags = "Default"
                }
                level = 0
                localInplaceResource = @()
                nodeData = [ordered]@{
                    BufferId = "0"
                    Flags = 7471104
                    Type = "WolvenKit.RED4.Archive.Buffer.worldNodeDataBuffer, WolvenKit.RED4, Version=10.0.0.0, Culture=neutral, PublicKeyToken=null"
                    Data = @($nodeDataEntry)
                }
                nodeRefs = @(
                    [ordered]@{ '$type' = "NodeRef"; '$storage' = "string"; '$value' = $seatNodeRef }
                )
                nodes = @(
                    [ordered]@{
                        HandleId = "0"
                        Data = [ordered]@{
                            '$type' = "worldEntityNode"
                            appearanceName = [ordered]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "default" }
                            debugName = [ordered]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "edgerunners_kiwi_booth_ws" }
                            entityLod = 0
                            entityTemplate = [ordered]@{
                                DepotPath = [ordered]@{ '$type' = "ResourcePath"; '$storage' = "string"; '$value' = $seatEntDepot }
                                Flags = "Soft"
                            }
                            instanceData = $null
                            ioPriority = "Immediate"
                            isHostOnly = 0
                            isVisibleInGame = 1
                            proxyScale = $null
                            sourcePrefabHash = "0"
                            tag = "None"
                            tagExt = "None"
                        }
                    }
                )
                persistentNodeIndex = 0
                persistentNodes = @($nodeDataEntry)
                variantIndices = @(0)
                variantNodes = @()
                version = 68
            }
            EmbeddedFiles = @()
        }
    }

    $blockJson = [ordered]@{
        Header = [ordered]@{
            WKitJsonVersion = "0.0.9"
            GameVersion = 2500
            DataType = "CR2W"
        }
        Data = [ordered]@{
            Version = 195
            BuildVersion = 0
            RootChunk = [ordered]@{
                '$type' = "worldStreamingBlock"
                cookingPlatform = "PLATFORM_PC"
                descriptors = @(
                    [ordered]@{
                        '$type' = "worldStreamingSectorDescriptor"
                        blockIndex = [ordered]@{ '$type' = "worldStreamingBlockIndex"; oup = "Base"; rldGridCell = 8425321 }
                        category = "Exterior"
                        data = [ordered]@{
                            DepotPath = [ordered]@{ '$type' = "ResourcePath"; '$storage' = "string"; '$value' = $sectorDepot }
                            Flags = "Soft"
                        }
                        level = 0
                        numNodeRanges = 1
                        questPrefabNodeRef = [ordered]@{ '$type' = "NodeRef"; '$storage' = "uint64"; '$value' = "0" }
                        streamingBox = [ordered]@{
                            '$type' = "Box"
                            Max = [ordered]@{ '$type' = "Vector4"; W = 1.0; X = -1380.0; Y = 1070.0; Z = 30.0 }
                            Min = [ordered]@{ '$type' = "Vector4"; W = 1.0; X = -1470.0; Y = 980.0; Z = 10.0 }
                        }
                        variants = @()
                    }
                )
            }
            EmbeddedFiles = @()
        }
    }

    $inSeatEntJson = Join-Path $InDir "kiwi_booth_seat.ent.json"
    $inSectorJson = Join-Path $InDir "edgerunners2076_afterlife.streamingsector.json"
    $inBlockJson = Join-Path $InDir "edgerunners2076_afterlife.streamingblock.json"
    [System.IO.File]::WriteAllText($inSeatEntJson, ($seatEntJson | ConvertTo-Json -Depth 25), (New-Object System.Text.UTF8Encoding($false)))
    [System.IO.File]::WriteAllText($inSectorJson, ($sectorJson | ConvertTo-Json -Depth 25), (New-Object System.Text.UTF8Encoding($false)))
    [System.IO.File]::WriteAllText($inBlockJson, ($blockJson | ConvertTo-Json -Depth 25), (New-Object System.Text.UTF8Encoding($false)))

    Write-Host "[2/4] Cooking CR2W journal + Kiwi seat .ent + Afterlife streamingsector/streamingblock via WolvenKit CLI..."
    $deserOut1 = Invoke-Wkit -Arguments @("convert", "deserialize", $inJournalJson, "-o", $StageJournalDir)
    if ($deserOut1 -match "\[\s*\d+:\s*Error") { throw "WolvenKit CLI journal deserialize error:`n$deserOut1" }

    $deserOutEnt = Invoke-Wkit -Arguments @("convert", "deserialize", $inSeatEntJson, "-o", $StageEntitiesDir)
    if ($deserOutEnt -match "\[\s*\d+:\s*Error") { throw "WolvenKit CLI seat .ent deserialize error:`n$deserOutEnt" }

    $deserOut2 = Invoke-Wkit -Arguments @("convert", "deserialize", $inSectorJson, "-o", $StageWorldDir)
    if ($deserOut2 -match "\[\s*\d+:\s*Error") { throw "WolvenKit CLI streamingsector deserialize error:`n$deserOut2" }

    $deserOut3 = Invoke-Wkit -Arguments @("convert", "deserialize", $inBlockJson, "-o", $StageWorldDir)
    if ($deserOut3 -match "\[\s*\d+:\s*Error") { throw "WolvenKit CLI streamingblock deserialize error:`n$deserOut3" }

    $cookedJournal = Join-Path $StageJournalDir "edgerunners2076.journal"
    $cookedSeatEnt = Join-Path $StageEntitiesDir "kiwi_booth_seat.ent"
    $cookedSector = Join-Path $StageWorldDir "edgerunners2076_afterlife.streamingsector"
    $cookedBlock = Join-Path $StageWorldDir "edgerunners2076_afterlife.streamingblock"
    foreach ($p in @($cookedJournal, $cookedSeatEnt, $cookedSector, $cookedBlock)) {
        if (-not (Test-Path -LiteralPath $p)) { throw "Cooked CR2W file missing at '$p'." }
    }
    Write-Host "      Cooked journal ($((Get-Item -LiteralPath $cookedJournal).Length)B), seat .ent ($((Get-Item -LiteralPath $cookedSeatEnt).Length)B), sector ($((Get-Item -LiteralPath $cookedSector).Length)B), block ($((Get-Item -LiteralPath $cookedBlock).Length)B)."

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
    $expectedJournalDepot = "edgerunners2076\journal\edgerunners2076.journal"
    foreach ($dep in @($expectedJournalDepot, $seatEntDepot, $sectorDepot, $blockDepot)) {
        if ($infoOut -notmatch [regex]::Escape($dep)) {
            throw "archiveinfo -l missing expected depot path '$dep':`n$infoOut"
        }
    }

    $xlRaw = Get-Content -LiteralPath $XlManifest -Raw -Encoding UTF8
    if ($xlRaw -notmatch [regex]::Escape($expectedJournalDepot)) {
        throw "edgerunners2076.xl does not reference '$expectedJournalDepot'."
    }
    if ($xlRaw -notmatch [regex]::Escape($blockDepot)) {
        throw "edgerunners2076.xl does not reference '$blockDepot'."
    }

    $unbundleDir = Join-Path $VerifyDir "unbundled"
    $rtDir = Join-Path $VerifyDir "roundtrip"
    New-Item -ItemType Directory -Path $unbundleDir, $rtDir -Force | Out-Null
    Invoke-Wkit -Arguments @("unbundle", $OutArchivePath, "-o", $unbundleDir) | Out-Null

    $extractedJournal = Join-Path $unbundleDir $expectedJournalDepot
    $extractedSeatEnt = Join-Path $unbundleDir $seatEntDepot
    $extractedSector = Join-Path $unbundleDir $sectorDepot
    $extractedBlock = Join-Path $unbundleDir $blockDepot
    Invoke-Wkit -Arguments @("convert", "serialize", $extractedJournal, "-o", $rtDir) | Out-Null
    Invoke-Wkit -Arguments @("convert", "serialize", $extractedSeatEnt, "-o", $rtDir) | Out-Null
    Invoke-Wkit -Arguments @("convert", "serialize", $extractedSector, "-o", $rtDir) | Out-Null
    Invoke-Wkit -Arguments @("convert", "serialize", $extractedBlock, "-o", $rtDir) | Out-Null

    $rtJournalRaw = Get-Content -LiteralPath (Join-Path $rtDir "edgerunners2076.journal.json") -Raw -Encoding UTF8
    if ($rtJournalRaw -match 'LocKey#') {
        throw "Round-trip journal JSON unexpectedly contains 'LocKey#' prefix."
    }
    $rtObj = $rtJournalRaw | ConvertFrom-Json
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
        if ($null -ne $pins[0].Data.reference -and $pins[0].Data.reference.reference.'$value' -ne "0") {
            throw "Round-trip objective '$($objEntry.Data.id)' GPS mappin reference NodeRef must be 0 for ArchiveXL static offset resolution."
        }
        $off = $pins[0].Data.offset
        if ([math]::Abs([double]$off.X) -lt 1.0 -and [math]::Abs([double]$off.Y) -lt 1.0) {
            throw "Round-trip objective '$($objEntry.Data.id)' GPS mappin has zero offset."
        }
        $gpsPins++
    }

    $rtSeatEntObj = Get-Content -LiteralPath (Join-Path $rtDir "kiwi_booth_seat.ent.json") -Raw -Encoding UTF8 | ConvertFrom-Json
    $rtEntType = $rtSeatEntObj.Data.RootChunk.entity.Data.'$type'
    $rtCompiledEntType = $rtSeatEntObj.Data.RootChunk.compiledData.Data.Chunks[0].'$type'
    $rtComp0 = $rtSeatEntObj.Data.RootChunk.components[0]
    $rtCompType = $rtComp0.'$type'
    $rtCompName = $rtComp0.name.'$value'
    $rtCompWs = $rtComp0.workspotResource.DepotPath.'$value'
    if ($rtEntType -ne "gameObject" -or $rtCompiledEntType -ne "gameObject" -or $rtCompType -ne "workWorkspotResourceComponent" -or $rtCompName -ne $seatCompName -or $rtCompWs -ne $seatWorkspot) {
        throw "Round-trip kiwi_booth_seat.ent mismatch (entType='$rtEntType', compiledEntType='$rtCompiledEntType', compType='$rtCompType', compName='$rtCompName', ws='$rtCompWs')."
    }

    $rtSectorObj = Get-Content -LiteralPath (Join-Path $rtDir "edgerunners2076_afterlife.streamingsector.json") -Raw -Encoding UTF8 | ConvertFrom-Json
    $rtNode = $rtSectorObj.Data.RootChunk.nodes[0].Data
    $rtRef = $rtSectorObj.Data.RootChunk.nodeRefs[0].'$value'
    $rtEntPath = $rtNode.entityTemplate.DepotPath.'$value'
    $rtGlobalHash = $rtSectorObj.Data.RootChunk.nodeData.Data[0].globalNodeId.hash
    $rtPersistentNodes = @($rtSectorObj.Data.RootChunk.persistentNodes)
    $rtPersistentCount = $rtPersistentNodes.Count
    $rtPersistentHash = if ($rtPersistentCount -ge 1) { $rtPersistentNodes[0].globalNodeId.hash } else { "" }
    if ($rtNode.'$type' -ne "worldEntityNode" -or $rtRef -ne $seatNodeRef -or $rtEntPath -ne $seatEntDepot -or $rtGlobalHash -ne $seatGlobalNodeHash -or $rtPersistentCount -lt 1 -or $rtPersistentHash -ne $seatGlobalNodeHash) {
        throw "Round-trip streamingsector mismatch (type='$($rtNode.'$type')', nodeRef='$rtRef', ent='$rtEntPath', globalHash='$rtGlobalHash', persistentNodes=$rtPersistentCount, persistentHash='$rtPersistentHash', expected='$seatGlobalNodeHash')."
    }

    $rtBlockObj = Get-Content -LiteralPath (Join-Path $rtDir "edgerunners2076_afterlife.streamingblock.json") -Raw -Encoding UTF8 | ConvertFrom-Json
    $rtDesc = $rtBlockObj.Data.RootChunk.descriptors[0]
    if ($rtDesc.data.DepotPath.'$value' -ne $sectorDepot -or $rtDesc.blockIndex.oup -ne "Base" -or $rtDesc.blockIndex.rldGridCell -ne 8425321) {
        throw "Round-trip streamingblock descriptor mismatch (depot='$($rtDesc.data.DepotPath.'$value')', oup='$($rtDesc.blockIndex.oup)', cell='$($rtDesc.blockIndex.rldGridCell)')."
    }

    $archSize = (Get-Item -LiteralPath $OutArchivePath).Length
    Write-Host "SUCCESS: Built & verified '$OutArchivePath' ($archSize bytes, quest='$($rtQuest.id)', $gpsPins static-offset GPS pins, Afterlife seat workspot '#edgerunners_kiwi_booth_ws')." -ForegroundColor Green
} finally {
    $env:DOTNET_ROOT = $prevDotnetRoot
}
