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
$OutArchivePath = Join-Path $OutArchiveDir "Edgerunners2076_Endgame.archive"
$WorkDir = Join-Path $env:TEMP "cb2076_endgame"

if (-not (Test-Path -LiteralPath $WkitCli)) {
    throw "Missing WolvenKit.CLI.exe at '$WkitCli'."
}

function Test-ValidGameDir {
    param([string]$Candidate)
    if ([string]::IsNullOrWhiteSpace($Candidate)) { return $false }
    if (-not (Test-Path -LiteralPath $Candidate -PathType Container)) { return $false }
    $gamedataArch = Join-Path $Candidate "archive\pc\content\basegame_4_gamedata.archive"
    return (Test-Path -LiteralPath $gamedataArch -PathType Leaf)
}

function Resolve-Cp2077GameDir {
    param([string]$ExplicitDir)

    $candidates = New-Object System.Collections.Generic.List[string]

    if (-not [string]::IsNullOrWhiteSpace($ExplicitDir)) {
        if (Test-ValidGameDir $ExplicitDir) {
            return (Resolve-Path -LiteralPath $ExplicitDir).Path
        }
        throw "Provided -GameDir does not contain archive\pc\content\basegame_4_gamedata.archive: '$ExplicitDir'."
    }

    foreach ($envVal in @($env:CP2077_DIR, $env:CYBERPUNK2077_DIR)) {
        if (-not [string]::IsNullOrWhiteSpace($envVal)) {
            $candidates.Add($envVal)
        }
    }

    # Registry: Steam App 1091500 & GOG 1423049311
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

    # Registry: Steam root + libraryfolders.vdf
    $steamRoots = New-Object System.Collections.Generic.List[string]
    $steamRegChecks = @(
        @{ Path = "HKCU:\Software\Valve\Steam"; Name = "SteamPath" },
        @{ Path = "HKLM:\SOFTWARE\WOW6432Node\Valve\Steam"; Name = "InstallPath" },
        @{ Path = "HKLM:\SOFTWARE\Valve\Steam"; Name = "InstallPath" }
    )
    foreach ($sr in $steamRegChecks) {
        try {
            if (Test-Path -LiteralPath $sr.Path) {
                $props = Get-ItemProperty -LiteralPath $sr.Path -ErrorAction SilentlyContinue
                if ($null -ne $props -and $null -ne $props.PSObject.Properties[$sr.Name]) {
                    $val = ([string]$props.($sr.Name)) -replace '/', '\'
                    if (-not [string]::IsNullOrWhiteSpace($val) -and (Test-Path -LiteralPath $val -PathType Container)) {
                        $steamRoots.Add($val)
                    }
                }
            }
        } catch {
            # Ignore inaccessible registry keys
        }
    }

    foreach ($sRoot in ($steamRoots | Select-Object -Unique)) {
        $candidates.Add((Join-Path $sRoot "steamapps\common\Cyberpunk 2077"))
        $vdfPath = Join-Path $sRoot "steamapps\libraryfolders.vdf"
        if (Test-Path -LiteralPath $vdfPath -PathType Leaf) {
            try {
                $vdfText = Get-Content -LiteralPath $vdfPath -Raw -Encoding UTF8
                $matches = [regex]::Matches($vdfText, '"path"\s+"([^"]+)"')
                foreach ($m in $matches) {
                    $libPath = $m.Groups[1].Value -replace '\\\\', '\'
                    if (-not [string]::IsNullOrWhiteSpace($libPath)) {
                        $candidates.Add((Join-Path $libPath "steamapps\common\Cyberpunk 2077"))
                    }
                }
            } catch {
                # Ignore VDF parse errors
            }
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

    throw "Unable to locate a Cyberpunk 2077 installation with archive\pc\content\basegame_4_gamedata.archive. Pass -GameDir or set CP2077_DIR."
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

# =============================================================================
# CR2W Quest Graph Helper Utilities (HandleId / HandleRefId Safe)
# =============================================================================

function Build-GraphContext {
    param([PSCustomObject]$JsonObj)

    $handles = @{}
    $maxHandle = 0

    function Visit-Obj($obj) {
        if ($null -eq $obj) { return }
        if ($obj -is [System.Collections.IEnumerable] -and -not ($obj -is [string])) {
            foreach ($item in $obj) { Visit-Obj $item }
            return
        }
        if ($obj -is [PSCustomObject]) {
            if ($obj.PSObject.Properties['HandleId']) {
                $hidStr = [string]$obj.HandleId
                $hidInt = 0
                if ([int]::TryParse($hidStr, [ref]$hidInt) -and $hidInt -gt $script:__maxH) {
                    $script:__maxH = $hidInt
                }
                if ($obj.PSObject.Properties['Data']) {
                    $handles[$hidStr] = $obj
                }
            }
            foreach ($p in $obj.PSObject.Properties) {
                Visit-Obj $p.Value
            }
        }
    }

    $script:__maxH = 0
    Visit-Obj $JsonObj.Data.RootChunk
    $maxHandle = $script:__maxH

    $maxNodeId = 0
    foreach ($n in @($JsonObj.Data.RootChunk.graph.Data.nodes)) {
        $nid = [int]$n.Data.id
        if ($nid -gt $maxNodeId) { $maxNodeId = $nid }
    }

    return [PSCustomObject]@{
        JsonObj = $JsonObj
        Handles = $handles
        NextHandleId = $maxHandle + 10
        NextNodeId = $maxNodeId + 10
    }
}

function Alloc-HandleId {
    param([PSCustomObject]$Ctx)
    $id = [string]$Ctx.NextHandleId
    $Ctx.NextHandleId++
    return $id
}

function Alloc-NodeId {
    param([PSCustomObject]$Ctx)
    $id = [int]$Ctx.NextNodeId
    $Ctx.NextNodeId++
    return $id
}

function Resolve-HandleObj {
    param([PSCustomObject]$Ctx, $Entry)
    if ($null -eq $Entry) { return $null }
    if ($Entry.PSObject.Properties['Data'] -and $null -ne $Entry.Data) { return $Entry }
    if ($Entry.PSObject.Properties['HandleRefId']) {
        $k = [string]$Entry.HandleRefId
        if ($Ctx.Handles.ContainsKey($k)) { return $Ctx.Handles[$k] }
    }
    return $null
}

function Get-NodeById {
    param([PSCustomObject]$Ctx, [int]$NodeId)
    foreach ($n in @($Ctx.JsonObj.Data.RootChunk.graph.Data.nodes)) {
        if ([int]$n.Data.id -eq $NodeId) { return $n }
    }
    return $null
}

function Get-NodeSocket {
    param([PSCustomObject]$Ctx, $NodeObj, [string]$SockName, [string]$SockType)
    foreach ($s in @($NodeObj.Data.sockets)) {
        $resolved = Resolve-HandleObj $Ctx $s
        if ($null -ne $resolved -and $resolved.Data.name.'$value' -eq $SockName -and $resolved.Data.type -eq $SockType) {
            return $resolved
        }
    }
    return $null
}

function New-SocketObj {
    param([PSCustomObject]$Ctx, [string]$Name, [string]$Type)
    $hid = Alloc-HandleId $Ctx
    $sock = [PSCustomObject]@{
        HandleId = $hid
        Data = [PSCustomObject]@{
            '$type' = "questSocketDefinition"
            connections = @()
            name = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = $Name }
            type = $Type
        }
    }
    $Ctx.Handles[$hid] = $sock
    return $sock
}

function Connect-Sockets {
    param([PSCustomObject]$Ctx, $SrcSock, $DstSock)
    $connHId = Alloc-HandleId $Ctx
    $srcHId = [string]$SrcSock.HandleId
    $dstHId = [string]$DstSock.HandleId
    $connObj = [PSCustomObject]@{
        HandleId = $connHId
        Data = [PSCustomObject]@{
            '$type' = "graphGraphConnectionDefinition"
            destination = [PSCustomObject]@{ HandleRefId = $dstHId }
            source = [PSCustomObject]@{ HandleRefId = $srcHId }
        }
    }
    $Ctx.Handles[$connHId] = $connObj

    $srcList = New-Object System.Collections.ArrayList
    foreach ($c in @($SrcSock.Data.connections)) { [void]$srcList.Add($c) }
    [void]$srcList.Add($connObj)
    $SrcSock.Data.connections = @($srcList)

    $dstList = New-Object System.Collections.ArrayList
    foreach ($c in @($DstSock.Data.connections)) { [void]$dstList.Add($c) }
    [void]$dstList.Add([PSCustomObject]@{ HandleRefId = $connHId })
    $DstSock.Data.connections = @($dstList)
}

function Add-GraphNode {
    param([PSCustomObject]$Ctx, $NodeObj)
    $list = New-Object System.Collections.ArrayList
    foreach ($n in @($Ctx.JsonObj.Data.RootChunk.graph.Data.nodes)) { [void]$list.Add($n) }
    [void]$list.Add($NodeObj)
    $Ctx.JsonObj.Data.RootChunk.graph.Data.nodes = @($list)
    $Ctx.Handles[[string]$NodeObj.HandleId] = $NodeObj
}

function New-FactsConditionObj {
    param([PSCustomObject]$Ctx, [string]$FactName, [string]$ComparisonType, [int]$Value)
    $condHId = Alloc-HandleId $Ctx
    $typeHId = Alloc-HandleId $Ctx
    return [PSCustomObject]@{
        HandleId = $condHId
        Data = [PSCustomObject]@{
            '$type' = "questFactsDBCondition"
            type = [PSCustomObject]@{
                HandleId = $typeHId
                Data = [PSCustomObject]@{
                    '$type' = "questVarComparison_ConditionType"
                    comparisonType = $ComparisonType
                    factName = $FactName
                    value = $Value
                }
            }
        }
    }
}

function New-SetFactNode {
    param([PSCustomObject]$Ctx, [string]$FactName, [int]$Value)
    $nodeHId = Alloc-HandleId $Ctx
    $nodeId = Alloc-NodeId $Ctx
    $typeHId = Alloc-HandleId $Ctx
    $sCut = New-SocketObj $Ctx "CutDestination" "CutDestination"
    $sIn = New-SocketObj $Ctx "In" "Input"
    $sOut = New-SocketObj $Ctx "Out" "Output"
    $node = [PSCustomObject]@{
        HandleId = $nodeHId
        Data = [PSCustomObject]@{
            '$type' = "questFactsDBManagerNodeDefinition"
            id = $nodeId
            sockets = @($sCut, $sIn, $sOut)
            type = [PSCustomObject]@{
                HandleId = $typeHId
                Data = [PSCustomObject]@{
                    '$type' = "questSetVar_NodeType"
                    factName = $FactName
                    setExactValue = 1
                    value = $Value
                }
            }
        }
    }
    Add-GraphNode $Ctx $node
    return $node
}

function New-JournalEntryNode {
    param(
        [PSCustomObject]$Ctx,
        [string]$RealPath,
        [string]$ClassName,
        [int]$SendNotification,
        [int]$TrackQuest
    )
    $nodeHId = Alloc-HandleId $Ctx
    $nodeId = Alloc-NodeId $Ctx
    $typeHId = Alloc-HandleId $Ctx
    $pathHId = Alloc-HandleId $Ctx
    $sCut = New-SocketObj $Ctx "CutDestination" "CutDestination"
    $sActive = New-SocketObj $Ctx "Active" "Input"
    $sInactive = New-SocketObj $Ctx "Inactive" "Input"
    $sSucceeded = New-SocketObj $Ctx "Succeeded" "Input"
    $sFailed = New-SocketObj $Ctx "Failed" "Input"
    $sOut = New-SocketObj $Ctx "Out" "Output"
    $node = [PSCustomObject]@{
        HandleId = $nodeHId
        Data = [PSCustomObject]@{
            '$type' = "questJournalNodeDefinition"
            id = $nodeId
            sockets = @($sCut, $sActive, $sInactive, $sSucceeded, $sFailed, $sOut)
            type = [PSCustomObject]@{
                HandleId = $typeHId
                Data = [PSCustomObject]@{
                    '$type' = "questJournalQuestEntry_NodeType"
                    optional = 0
                    path = [PSCustomObject]@{
                        HandleId = $pathHId
                        Data = [PSCustomObject]@{
                            '$type' = "gameJournalPath"
                            className = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = $ClassName }
                            editorPath = ""
                            fileEntryIndex = 2
                            realPath = $RealPath
                        }
                    }
                    sendNotification = $SendNotification
                    trackQuest = $TrackQuest
                    version = "Initial"
                }
            }
        }
    }
    Add-GraphNode $Ctx $node
    return $node
}

function Normalize-HandleOrder {
    param([PSCustomObject]$JsonObj, [hashtable]$SeedHandles = $null)

    $dataMap = @{}
    if ($null -ne $SeedHandles) {
        foreach ($k in $SeedHandles.Keys) {
            $v = $SeedHandles[$k]
            if ($null -ne $v -and $v.PSObject.Properties['Data'] -and $null -ne $v.Data) {
                $dataMap[[string]$k] = $v.Data
            }
        }
    }
    function Collect-HandleData($obj) {
        if ($null -eq $obj) { return }
        if ($obj -is [System.Collections.IList]) {
            foreach ($item in $obj) { Collect-HandleData $item }
            return
        }
        if ($obj -is [PSCustomObject]) {
            if ($obj.PSObject.Properties['HandleId'] -and $obj.PSObject.Properties['Data'] -and $null -ne $obj.Data) {
                $dataMap[[string]$obj.HandleId] = $obj.Data
            }
            foreach ($p in $obj.PSObject.Properties) {
                Collect-HandleData $p.Value
            }
        }
    }
    Collect-HandleData $JsonObj.Data.RootChunk

    $seen = New-Object 'System.Collections.Generic.HashSet[string]'
    function Rewrite-Tree($obj) {
        if ($null -eq $obj) { return $null }
        if ($obj -is [string] -or $obj -is [ValueType]) { return $obj }
        if ($obj -is [System.Collections.IList]) {
            $arr = New-Object System.Collections.ArrayList
            foreach ($item in $obj) {
                [void]$arr.Add((Rewrite-Tree $item))
            }
            return ,($arr.ToArray())
        }
        if ($obj -is [PSCustomObject]) {
            $isHandleDef = $obj.PSObject.Properties['HandleId'] -and $obj.PSObject.Properties['Data']
            $isHandleRef = $obj.PSObject.Properties['HandleRefId']
            if ($isHandleDef -or $isHandleRef) {
                $hid = if ($isHandleDef) { [string]$obj.HandleId } else { [string]$obj.HandleRefId }
                if ($seen.Add($hid)) {
                    $ht = [ordered]@{}
                    $ht["HandleId"] = $hid
                    $ht["Data"] = Rewrite-Tree $dataMap[$hid]
                    return $ht
                } else {
                    $ht = [ordered]@{}
                    $ht["HandleRefId"] = $hid
                    return $ht
                }
            }
            $out = [ordered]@{}
            foreach ($p in $obj.PSObject.Properties) {
                $out[$p.Name] = Rewrite-Tree $p.Value
            }
            return $out
        }
        return $obj
    }

    $normalized = [ordered]@{}
    $normalized["Header"] = $JsonObj.Header
    $normalized["Data"] = [ordered]@{
        Version = $JsonObj.Data.Version
        BuildVersion = $JsonObj.Data.BuildVersion
        RootChunk = Rewrite-Tree $JsonObj.Data.RootChunk
        EmbeddedFiles = $JsonObj.Data.EmbeddedFiles
    }
    return $normalized
}

function Build-ResolvedEdgeList {
    param([PSCustomObject]$JsonObj)
    $ctx = Build-GraphContext $JsonObj
    $sockOwner = @{}
    foreach ($n in @($JsonObj.Data.RootChunk.graph.Data.nodes)) {
        $nd = $n.Data
        foreach ($s in @($nd.sockets)) {
            $rs = Resolve-HandleObj $ctx $s
            if ($null -ne $rs) {
                $sockOwner[[string]$rs.HandleId] = [PSCustomObject]@{
                    NodeId = [int]$nd.id
                    NodeType = [string]$nd.'$type'
                    SockName = [string]$rs.Data.name.'$value'
                    SockType = [string]$rs.Data.type
                }
            }
        }
    }
    $edges = New-Object System.Collections.Generic.List[PSCustomObject]
    foreach ($n in @($JsonObj.Data.RootChunk.graph.Data.nodes)) {
        $nd = $n.Data
        foreach ($s in @($nd.sockets)) {
            $rs = Resolve-HandleObj $ctx $s
            if ($null -ne $rs -and ($rs.Data.type -eq "Output" -or $rs.Data.type -eq "CutSource")) {
                foreach ($c in @($rs.Data.connections)) {
                    $rc = Resolve-HandleObj $ctx $c
                    if ($null -ne $rc) {
                        $srcH = if ($rc.Data.source.PSObject.Properties['HandleId']) { [string]$rc.Data.source.HandleId } else { [string]$rc.Data.source.HandleRefId }
                        $dstH = if ($rc.Data.destination.PSObject.Properties['HandleId']) { [string]$rc.Data.destination.HandleId } else { [string]$rc.Data.destination.HandleRefId }
                        if ($sockOwner.ContainsKey($srcH) -and $sockOwner.ContainsKey($dstH)) {
                            $edges.Add([PSCustomObject]@{
                                Src = $sockOwner[$srcH]
                                Dst = $sockOwner[$dstH]
                            }) | Out-Null
                        }
                    }
                }
            }
        }
    }
    return $edges
}

try {
    Write-Host "=== Building Endgame Questphase Override Pack: Edgerunners2076_Endgame.archive ==="
    $ResolvedGameDir = Resolve-Cp2077GameDir -ExplicitDir $GameDir
    $GamedataArchive = Join-Path $ResolvedGameDir "archive\pc\content\basegame_4_gamedata.archive"
    Write-Host "[1/5] Located read-only Cyberpunk 2077 archive: '$GamedataArchive'."

    if (Test-Path -LiteralPath $WorkDir) {
        Remove-Item -LiteralPath $WorkDir -Recurse -Force
    }
    $UnbDir = Join-Path $WorkDir "unb"
    $SerDir = Join-Path $WorkDir "ser"
    $PatchDir = Join-Path $WorkDir "patched"
    $StageRoot = Join-Path $WorkDir "Edgerunners2076_Endgame"
    $VerifyDir = Join-Path $WorkDir "verify"
    New-Item -ItemType Directory -Path $UnbDir, $SerDir, $PatchDir, $StageRoot, $VerifyDir -Force | Out-Null

    $AfterlifeDepot = "base\quest\main_quests\part1\q115\q115_afterlife.questphase"
    $HanakoDepot = "base\quest\main_quests\part1\q115\phases\q115_00_hanako.questphase"
    $SmasherDepot = "base\quest\main_quests\part1\q115\phases\q115_solo_smasher.questphase"

    Write-Host "[2/5] Unbundling vanilla q115_afterlife, q115_00_hanako & q115_solo_smasher questphases into TEMP..."
    Invoke-Wkit -Arguments @("unbundle", $GamedataArchive, "-o", $UnbDir, "-r", "q115_afterlife\.questphase$|q115_00_hanako\.questphase$|q115_solo_smasher\.questphase$") | Out-Null

    $AfterlifeRaw = Join-Path $UnbDir $AfterlifeDepot
    $HanakoRaw = Join-Path $UnbDir $HanakoDepot
    $SmasherRaw = Join-Path $UnbDir $SmasherDepot
    if (-not (Test-Path -LiteralPath $AfterlifeRaw)) { throw "Failed to extract '$AfterlifeDepot'." }
    if (-not (Test-Path -LiteralPath $HanakoRaw)) { throw "Failed to extract '$HanakoDepot'." }
    if (-not (Test-Path -LiteralPath $SmasherRaw)) { throw "Failed to extract '$SmasherDepot'." }

    Invoke-Wkit -Arguments @("convert", "serialize", $AfterlifeRaw, "-o", $SerDir) | Out-Null
    Invoke-Wkit -Arguments @("convert", "serialize", $HanakoRaw, "-o", $SerDir) | Out-Null
    Invoke-Wkit -Arguments @("convert", "serialize", $SmasherRaw, "-o", $SerDir) | Out-Null

    $AfterlifeJsonPath = Join-Path $SerDir "q115_afterlife.questphase.json"
    $HanakoJsonPath = Join-Path $SerDir "q115_00_hanako.questphase.json"
    $SmasherJsonPath = Join-Path $SerDir "q115_solo_smasher.questphase.json"

    # -------------------------------------------------------------------------
    # Patch A: q115_afterlife.questphase (Direct Arasaka Tower Solo Assault Jump)
    # -------------------------------------------------------------------------
    Write-Host "[3/5] Patching q115_afterlife, q115_00_hanako (Existing-Save Direct Reaper) & q115_solo_smasher (Smasher Skip)..."
    $aftObj = Get-Content -LiteralPath $AfterlifeJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $aftCtx = Build-GraphContext $aftObj

    $aftN62 = Get-NodeById $aftCtx 62
    $aftN69 = Get-NodeById $aftCtx 69
    $aftN70 = Get-NodeById $aftCtx 70
    if ($null -eq $aftN62 -or $null -eq $aftN69 -or $null -eq $aftN70) {
        throw "q115_afterlife.questphase structural assertion failed: missing nodes [62], [69], or [70]."
    }
    if ($aftN69.Data.phaseResource.DepotPath.'$value' -ne "base\quest\main_quests\part1\q115\phases\q115_00_hanako.questphase") {
        throw "q115_afterlife [69] expected q115_00_hanako.questphase, found '$($aftN69.Data.phaseResource.DepotPath.'$value')'."
    }
    if ($aftN70.Data.phaseResource.DepotPath.'$value' -ne "base\quest\main_quests\part1\q115\phases\q115_02_ripperdoc.questphase") {
        throw "q115_afterlife [70] expected q115_02_ripperdoc.questphase, found '$($aftN70.Data.phaseResource.DepotPath.'$value')'."
    }

    $aft62Out1 = Get-NodeSocket $aftCtx $aftN62 "Out1" "Output"
    $aft69CutDest = Get-NodeSocket $aftCtx $aftN69 "CutDestination" "CutDestination"
    $aft70InSolo = Get-NodeSocket $aftCtx $aftN70 "InSolo" "Input"
    if ($null -eq $aft62Out1 -or $null -eq $aft69CutDest -or $null -eq $aft70InSolo) {
        throw "q115_afterlife.questphase missing expected sockets ([62].Out1, [69].CutDestination, or [70].InSolo)."
    }

    # Add Output socket "OutSolo" to [69] (q115_00_hanako.questphase) and wire [69].OutSolo -> [70].InSolo
    $aft69OutSolo = New-SocketObj $aftCtx "OutSolo" "Output"
    $aft69SockList = New-Object System.Collections.ArrayList
    foreach ($s in @($aftN69.Data.sockets)) { [void]$aft69SockList.Add($s) }
    [void]$aft69SockList.Add($aft69OutSolo)
    $aftN69.Data.sockets = @($aft69SockList)
    Connect-Sockets $aftCtx $aft69OutSolo $aft70InSolo

    # New node A1: questPauseConditionNodeDefinition (edgerunners_trigger_direct_reaper == 1)
    $pauseHId = Alloc-HandleId $aftCtx
    $pauseId = Alloc-NodeId $aftCtx
    $pauseCut = New-SocketObj $aftCtx "CutDestination" "CutDestination"
    $pauseIn = New-SocketObj $aftCtx "In" "Input"
    $pauseOut = New-SocketObj $aftCtx "Out" "Output"
    $pauseNode = [PSCustomObject]@{
        HandleId = $pauseHId
        Data = [PSCustomObject]@{
            '$type' = "questPauseConditionNodeDefinition"
            condition = New-FactsConditionObj $aftCtx "edgerunners_trigger_direct_reaper" "Equal" 1
            id = $pauseId
            sockets = @($pauseCut, $pauseIn, $pauseOut)
        }
    }
    Add-GraphNode $aftCtx $pauseNode

    # New node A1b: at-most-once guard (edgerunners_trigger_direct_reaper == 1 -> setFact = 2) so fresh saves never double-enter [70].InSolo
    $aftGuardHId = Alloc-HandleId $aftCtx
    $aftGuardId = Alloc-NodeId $aftCtx
    $aftGuardCut = New-SocketObj $aftCtx "CutDestination" "CutDestination"
    $aftGuardIn = New-SocketObj $aftCtx "In" "Input"
    $aftGuardTrue = New-SocketObj $aftCtx "True" "Output"
    $aftGuardFalse = New-SocketObj $aftCtx "False" "Output"
    $aftGuardNode = [PSCustomObject]@{
        HandleId = $aftGuardHId
        Data = [PSCustomObject]@{
            '$type' = "questConditionNodeDefinition"
            condition = New-FactsConditionObj $aftCtx "edgerunners_trigger_direct_reaper" "Equal" 1
            id = $aftGuardId
            sockets = @($aftGuardCut, $aftGuardIn, $aftGuardTrue, $aftGuardFalse)
        }
    }
    Add-GraphNode $aftCtx $aftGuardNode

    $aftMarkUsedNode = New-SetFactNode $aftCtx "edgerunners_trigger_direct_reaper" 2
    $aftMarkUsedIn = Get-NodeSocket $aftCtx $aftMarkUsedNode "In" "Input"
    $aftMarkUsedOut = Get-NodeSocket $aftCtx $aftMarkUsedNode "Out" "Output"

    # New node A2: questFactsDBManagerNodeDefinition (q115_test_def_solo = 1)
    $setSoloNode = New-SetFactNode $aftCtx "q115_test_def_solo" 1
    $setSoloIn = Get-NodeSocket $aftCtx $setSoloNode "In" "Input"
    $setSoloOut = Get-NodeSocket $aftCtx $setSoloNode "Out" "Output"

    # New node A3: questCutControlNodeDefinition (cuts [69] q115_00_hanako.questphase cleanly)
    $cutHId = Alloc-HandleId $aftCtx
    $cutId = Alloc-NodeId $aftCtx
    $cutDest = New-SocketObj $aftCtx "CutDestination" "CutDestination"
    $cutIn = New-SocketObj $aftCtx "In" "Input"
    $cutOut = New-SocketObj $aftCtx "Out" "Output"
    $cutSrc = New-SocketObj $aftCtx "CutSource" "CutSource"
    $cutHanakoNode = [PSCustomObject]@{
        HandleId = $cutHId
        Data = [PSCustomObject]@{
            '$type' = "questCutControlNodeDefinition"
            id = $cutId
            permanent = 0
            sockets = @($cutDest, $cutIn, $cutOut, $cutSrc)
        }
    }
    Add-GraphNode $aftCtx $cutHanakoNode

    # New node A4: questJournalNodeDefinition (marks quests/meta/02_sickness/q115/02_meet_hanako Inactive)
    $closeHanakoNode = New-JournalEntryNode $aftCtx "quests/meta/02_sickness/q115/02_meet_hanako" "gameJournalQuestObjective" 0 0
    $closeHanakoInactive = Get-NodeSocket $aftCtx $closeHanakoNode "Inactive" "Input"
    $closeHanakoOut = Get-NodeSocket $aftCtx $closeHanakoNode "Out" "Output"

    # Wire parallel Direct Reaper path off [62].Out1 -> [70].InSolo (vanilla [62].Out1 -> [69].In1 preserved)
    Connect-Sockets $aftCtx $aft62Out1 $pauseIn
    Connect-Sockets $aftCtx $pauseOut $aftGuardIn
    Connect-Sockets $aftCtx $aftGuardTrue $aftMarkUsedIn
    Connect-Sockets $aftCtx $aftMarkUsedOut $setSoloIn
    Connect-Sockets $aftCtx $setSoloOut $cutIn
    Connect-Sockets $aftCtx $cutSrc $aft69CutDest
    Connect-Sockets $aftCtx $cutOut $closeHanakoInactive
    Connect-Sockets $aftCtx $closeHanakoOut $aft70InSolo

    # -------------------------------------------------------------------------
    # Patch A2: q115_00_hanako.questphase (Existing-Save Direct Reaper Hook via [40])
    # -------------------------------------------------------------------------
    $hanObj = Get-Content -LiteralPath $HanakoJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $hanCtx = Build-GraphContext $hanObj

    $hanN3 = Get-NodeById $hanCtx 3
    $hanN36 = Get-NodeById $hanCtx 36
    $hanN40 = Get-NodeById $hanCtx 40
    if ($null -eq $hanN3 -or $null -eq $hanN36 -or $null -eq $hanN40) {
        throw "q115_00_hanako.questphase structural assertion failed: missing nodes [3], [36], or [40]."
    }
    $han40CondType = $hanN40.Data.condition.Data.type.Data
    if ($han40CondType.factName -ne "im_sorry_little_one" -or $han40CondType.comparisonType -ne "Greater" -or [int]$han40CondType.value -ne 0) {
        throw "q115_00_hanako [40] unexpected condition (fact='$($han40CondType.factName)', op='$($han40CondType.comparisonType)', val=$($han40CondType.value))."
    }

    $han3CutDest = Get-NodeSocket $hanCtx $hanN3 "CutDestination" "CutDestination"
    $han36In1 = Get-NodeSocket $hanCtx $hanN36 "In1" "Input"
    $han40Out = Get-NodeSocket $hanCtx $hanN40 "Out" "Output"
    if ($null -eq $han3CutDest -or $null -eq $han36In1 -or $null -eq $han40Out) {
        throw "q115_00_hanako.questphase missing expected sockets ([3].CutDestination, [36].In1, or [40].Out)."
    }

    # Cleanly detach [40].Out -> [36].In1 from both sockets (keep [40]'s im_sorry_little_one > 0 condition untouched!)
    $han40OldConnHIds = New-Object 'System.Collections.Generic.HashSet[string]'
    $han40OrigDstSocks = New-Object System.Collections.ArrayList
    foreach ($c in @($han40Out.Data.connections)) {
        $rc = Resolve-HandleObj $hanCtx $c
        if ($null -eq $rc) { throw "Unresolved connection on q115_00_hanako [40].Out." }
        [void]$han40OldConnHIds.Add([string]$rc.HandleId)
        $dstSock = Resolve-HandleObj $hanCtx $rc.Data.destination
        if ($null -eq $dstSock) { throw "Unresolved destination socket on q115_00_hanako [40].Out." }
        [void]$han40OrigDstSocks.Add($dstSock)
    }
    if ($han40OrigDstSocks.Count -ne 1 -or [string]$han40OrigDstSocks[0].HandleId -ne [string]$han36In1.HandleId) {
        throw "Expected 1 vanilla outgoing edge [40].Out -> [36].In1, found $($han40OrigDstSocks.Count)."
    }
    $han40Out.Data.connections = @()
    $kept36 = New-Object System.Collections.ArrayList
    foreach ($c in @($han36In1.Data.connections)) {
        $cid = if ($c.PSObject.Properties['HandleId']) { [string]$c.HandleId } elseif ($c.PSObject.Properties['HandleRefId']) { [string]$c.HandleRefId } else { "" }
        if (-not $han40OldConnHIds.Contains($cid)) {
            [void]$kept36.Add($c)
        }
    }
    $han36In1.Data.connections = @($kept36)

    # New node H1: questConditionNodeDefinition (edgerunners_trigger_direct_reaper == 1)
    $hanCondHId = Alloc-HandleId $hanCtx
    $hanCondId = Alloc-NodeId $hanCtx
    $hanCondCut = New-SocketObj $hanCtx "CutDestination" "CutDestination"
    $hanCondIn = New-SocketObj $hanCtx "In" "Input"
    $hanCondTrue = New-SocketObj $hanCtx "True" "Output"
    $hanCondFalse = New-SocketObj $hanCtx "False" "Output"
    $hanCondNode = [PSCustomObject]@{
        HandleId = $hanCondHId
        Data = [PSCustomObject]@{
            '$type' = "questConditionNodeDefinition"
            condition = New-FactsConditionObj $hanCtx "edgerunners_trigger_direct_reaper" "Equal" 1
            id = $hanCondId
            sockets = @($hanCondCut, $hanCondIn, $hanCondTrue, $hanCondFalse)
        }
    }
    Add-GraphNode $hanCtx $hanCondNode

    # New node H2 (True): setFact(edgerunners_trigger_direct_reaper = 2) at-most-once guard
    $hanMarkUsedNode = New-SetFactNode $hanCtx "edgerunners_trigger_direct_reaper" 2
    $hanMarkUsedIn = Get-NodeSocket $hanCtx $hanMarkUsedNode "In" "Input"
    $hanMarkUsedOut = Get-NodeSocket $hanCtx $hanMarkUsedNode "Out" "Output"

    # New node H3 (True): questCutControlNodeDefinition cutting [3].CutDestination
    $hanCutHId = Alloc-HandleId $hanCtx
    $hanCutId = Alloc-NodeId $hanCtx
    $hanCutDest = New-SocketObj $hanCtx "CutDestination" "CutDestination"
    $hanCutIn = New-SocketObj $hanCtx "In" "Input"
    $hanCutOut = New-SocketObj $hanCtx "Out" "Output"
    $hanCutSrc = New-SocketObj $hanCtx "CutSource" "CutSource"
    $hanCutNode = [PSCustomObject]@{
        HandleId = $hanCutHId
        Data = [PSCustomObject]@{
            '$type' = "questCutControlNodeDefinition"
            id = $hanCutId
            permanent = 0
            sockets = @($hanCutDest, $hanCutIn, $hanCutOut, $hanCutSrc)
        }
    }
    Add-GraphNode $hanCtx $hanCutNode

    # New node H4 (True): setFact(q115_test_def_solo = 1)
    $hanSetSoloNode = New-SetFactNode $hanCtx "q115_test_def_solo" 1
    $hanSetSoloIn = Get-NodeSocket $hanCtx $hanSetSoloNode "In" "Input"
    $hanSetSoloOut = Get-NodeSocket $hanCtx $hanSetSoloNode "Out" "Output"

    # New node H5 (True): mark quests/meta/02_sickness/q115/02_meet_hanako Inactive
    $hanCloseNode = New-JournalEntryNode $hanCtx "quests/meta/02_sickness/q115/02_meet_hanako" "gameJournalQuestObjective" 0 0
    $hanCloseInactive = Get-NodeSocket $hanCtx $hanCloseNode "Inactive" "Input"
    $hanCloseOut = Get-NodeSocket $hanCtx $hanCloseNode "Out" "Output"

    # New node H6 (True): questOutputNodeDefinition (socketName="OutSolo", type="Terminating")
    $hanOutSoloHId = Alloc-HandleId $hanCtx
    $hanOutSoloId = Alloc-NodeId $hanCtx
    $hanOutSoloCut = New-SocketObj $hanCtx "CutDestination" "CutDestination"
    $hanOutSoloIn = New-SocketObj $hanCtx "In" "Input"
    $hanOutSoloNode = [PSCustomObject]@{
        HandleId = $hanOutSoloHId
        Data = [PSCustomObject]@{
            '$type' = "questOutputNodeDefinition"
            id = $hanOutSoloId
            socketName = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "OutSolo" }
            sockets = @($hanOutSoloCut, $hanOutSoloIn)
            type = "Terminating"
        }
    }
    Add-GraphNode $hanCtx $hanOutSoloNode

    # Wire [40].Out -> hanCond; False -> [36].In1; True -> markUsed -> cut([3]) -> setSolo -> closeHanako -> OutSolo
    Connect-Sockets $hanCtx $han40Out $hanCondIn
    Connect-Sockets $hanCtx $hanCondFalse $han36In1
    Connect-Sockets $hanCtx $hanCondTrue $hanMarkUsedIn
    Connect-Sockets $hanCtx $hanMarkUsedOut $hanCutIn
    Connect-Sockets $hanCtx $hanCutSrc $han3CutDest
    Connect-Sockets $hanCtx $hanCutOut $hanSetSoloIn
    Connect-Sockets $hanCtx $hanSetSoloOut $hanCloseInactive
    Connect-Sockets $hanCtx $hanCloseOut $hanOutSoloIn

    # -------------------------------------------------------------------------
    # Patch B: q115_solo_smasher.questphase (Skip Smasher if edgerunners_smasher_defeated == 1)
    # -------------------------------------------------------------------------
    $smObj = Get-Content -LiteralPath $SmasherJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $smCtx = Build-GraphContext $smObj

    $smN6 = Get-NodeById $smCtx 6
    $smN1 = Get-NodeById $smCtx 1
    if ($null -eq $smN6 -or $null -eq $smN1) {
        throw "q115_solo_smasher.questphase structural assertion failed: missing nodes [6] or [1]."
    }
    if ($smN6.Data.condition.Data.triggerAreaRef.'$value' -ne "#q116_tr_smasher_appears") {
        throw "q115_solo_smasher [6] expected #q116_tr_smasher_appears trigger."
    }

    $sm6Out = Get-NodeSocket $smCtx $smN6 "Out" "Output"
    $sm1In = Get-NodeSocket $smCtx $smN1 "In" "Input"
    if ($null -eq $sm6Out -or $null -eq $sm1In) {
        throw "q115_solo_smasher.questphase missing expected sockets ([6].Out or [1].In)."
    }

    # Collect original destination sockets of [6].Out and cleanly detach old edges from both sides
    $origSm6DstSocks = New-Object System.Collections.ArrayList
    $oldConnHIds = New-Object 'System.Collections.Generic.HashSet[string]'
    foreach ($c in @($sm6Out.Data.connections)) {
        $rc = Resolve-HandleObj $smCtx $c
        if ($null -eq $rc) { throw "Unresolved connection on q115_solo_smasher [6].Out." }
        [void]$oldConnHIds.Add([string]$rc.HandleId)
        $dstSock = Resolve-HandleObj $smCtx $rc.Data.destination
        if ($null -eq $dstSock) { throw "Unresolved destination socket on q115_solo_smasher [6].Out." }
        [void]$origSm6DstSocks.Add($dstSock)
    }
    if ($origSm6DstSocks.Count -ne 4) {
        throw "Expected 4 vanilla outgoing edges from q115_solo_smasher [6].Out, found $($origSm6DstSocks.Count)."
    }

    # Remove old connections from [6].Out and from each vanilla destination socket
    $sm6Out.Data.connections = @()
    foreach ($dstSock in $origSm6DstSocks) {
        $kept = New-Object System.Collections.ArrayList
        foreach ($c in @($dstSock.Data.connections)) {
            $cid = if ($c.PSObject.Properties['HandleId']) { [string]$c.HandleId } elseif ($c.PSObject.Properties['HandleRefId']) { [string]$c.HandleRefId } else { "" }
            if (-not $oldConnHIds.Contains($cid)) {
                [void]$kept.Add($c)
            }
        }
        $dstSock.Data.connections = @($kept)
    }

    # New node B1: questConditionNodeDefinition (edgerunners_smasher_defeated == 1)
    $condHId = Alloc-HandleId $smCtx
    $condId = Alloc-NodeId $smCtx
    $condCut = New-SocketObj $smCtx "CutDestination" "CutDestination"
    $condIn = New-SocketObj $smCtx "In" "Input"
    $condTrue = New-SocketObj $smCtx "True" "Output"
    $condFalse = New-SocketObj $smCtx "False" "Output"
    $condNode = [PSCustomObject]@{
        HandleId = $condHId
        Data = [PSCustomObject]@{
            '$type' = "questConditionNodeDefinition"
            condition = New-FactsConditionObj $smCtx "edgerunners_smasher_defeated" "Equal" 1
            id = $condId
            sockets = @($condCut, $condIn, $condTrue, $condFalse)
        }
    }
    Add-GraphNode $smCtx $condNode

    # New node B2 (True branch): dedicated isolated prefab toggle (ONLY mikoshi_port_bottom=1, NO smasher_first_door_blocker!)
    $prefabHId = Alloc-HandleId $smCtx
    $prefabId = Alloc-NodeId $smCtx
    $prefabTypeHId = Alloc-HandleId $smCtx
    $prefabCut = New-SocketObj $smCtx "CutDestination" "CutDestination"
    $prefabIn = New-SocketObj $smCtx "In" "Input"
    $prefabOut = New-SocketObj $smCtx "Out" "Output"
    $prefabNode = [PSCustomObject]@{
        HandleId = $prefabHId
        Data = [PSCustomObject]@{
            '$type' = "questWorldDataManagerNodeDefinition"
            id = $prefabId
            sockets = @($prefabCut, $prefabIn, $prefabOut)
            type = [PSCustomObject]@{
                HandleId = $prefabTypeHId
                Data = [PSCustomObject]@{
                    '$type' = "questTogglePrefabVariant_NodeType"
                    params = @(
                        [PSCustomObject]@{
                            '$type' = "questTogglePrefabVariant_NodeTypeParams"
                            prefabNodeRef = [PSCustomObject]@{ '$type' = "NodeRef"; '$storage' = "string"; '$value' = "#loc_arasaka_tower" }
                            variantStates = @(
                                [PSCustomObject]@{
                                    '$type' = "questVariantState"
                                    name = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "mikoshi_port_bottom" }
                                    show = 1
                                }
                            )
                        }
                    )
                }
            }
        }
    }
    Add-GraphNode $smCtx $prefabNode

    # New node B3 (True branch): dedicated isolated setFact (q116_smasher_defeated = 1)
    $setDefeatedNode = New-SetFactNode $smCtx "q116_smasher_defeated" 1
    $setDefeatedIn = Get-NodeSocket $smCtx $setDefeatedNode "In" "Input"
    $setDefeatedOut = Get-NodeSocket $smCtx $setDefeatedNode "Out" "Output"

    # New node B4 (True branch): dedicated isolated ForceUnseal on #q116_dvc_mikoshi_room_door
    $doorHId = Alloc-HandleId $smCtx
    $doorId = Alloc-NodeId $smCtx
    $doorTypeHId = Alloc-HandleId $smCtx
    $doorParamHId = Alloc-HandleId $smCtx
    $doorCut = New-SocketObj $smCtx "CutDestination" "CutDestination"
    $doorIn = New-SocketObj $smCtx "In" "Input"
    $doorOut = New-SocketObj $smCtx "Out" "Output"
    $unsealDoorNode = [PSCustomObject]@{
        HandleId = $doorHId
        Data = [PSCustomObject]@{
            '$type' = "questInteractiveObjectManagerNodeDefinition"
            id = $doorId
            sockets = @($doorCut, $doorIn, $doorOut)
            type = [PSCustomObject]@{
                HandleId = $doorTypeHId
                Data = [PSCustomObject]@{
                    '$type' = "questDeviceManager_NodeType"
                    params = @(
                        [PSCustomObject]@{
                            HandleId = $doorParamHId
                            Data = [PSCustomObject]@{
                                '$type' = "questDeviceManager_NodeTypeParams"
                                actionProperties = @()
                                deviceAction = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "ForceUnseal" }
                                deviceControllerClass = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "DoorControllerPS" }
                                entityRef = [PSCustomObject]@{
                                    '$type' = "gameEntityReference"
                                    dynamicEntityUniqueName = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "None" }
                                    names = @()
                                    reference = [PSCustomObject]@{ '$type' = "NodeRef"; '$storage' = "uint64"; '$value' = "0" }
                                    sceneActorContextName = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "None" }
                                    slotName = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "None" }
                                    type = "EntityRef"
                                }
                                objectRef = [PSCustomObject]@{ '$type' = "NodeRef"; '$storage' = "string"; '$value' = "#q116_dvc_mikoshi_room_door" }
                                slotName = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "None" }
                            }
                        }
                    )
                }
            }
        }
    }
    Add-GraphNode $smCtx $unsealDoorNode

    # New node B5 (True branch): dedicated isolated journal objective Succeeded (01e_to_mikoshi)
    $jDoneNode = New-JournalEntryNode $smCtx "quests/meta/09_solo/404/01e_to_mikoshi" "gameJournalQuestObjective" 1 1
    $jDoneSucceeded = Get-NodeSocket $smCtx $jDoneNode "Succeeded" "Input"
    $jDoneOut = Get-NodeSocket $smCtx $jDoneNode "Out" "Output"

    # Wire [6].Out -> condNode.In
    Connect-Sockets $smCtx $sm6Out $condIn
    # False branch -> 100% untouched vanilla targets ([26], [27], [32], [35])
    foreach ($dstSock in $origSm6DstSocks) {
        Connect-Sockets $smCtx $condFalse $dstSock
    }
    # True branch -> isolated sequential chain strictly ending at [1].In (Out1)
    Connect-Sockets $smCtx $condTrue $prefabIn
    Connect-Sockets $smCtx $prefabOut $setDefeatedIn
    Connect-Sockets $smCtx $setDefeatedOut $doorIn
    Connect-Sockets $smCtx $doorOut $jDoneSucceeded
    Connect-Sockets $smCtx $jDoneOut $sm1In

    # Normalize HandleId/HandleRefId DFS document order (WolvenKit ReferenceResolver requires definitions before refs)
    $normAft = Normalize-HandleOrder $aftObj $aftCtx.Handles
    $normHan = Normalize-HandleOrder $hanObj $hanCtx.Handles
    $normSm = Normalize-HandleOrder $smObj $smCtx.Handles

    # Write patched JSON files
    $patchedAftJson = Join-Path $PatchDir "q115_afterlife.questphase.json"
    $patchedHanJson = Join-Path $PatchDir "q115_00_hanako.questphase.json"
    $patchedSmJson = Join-Path $PatchDir "q115_solo_smasher.questphase.json"
    [System.IO.File]::WriteAllText($patchedAftJson, ($normAft | ConvertTo-Json -Depth 100), (New-Object System.Text.UTF8Encoding($false)))
    [System.IO.File]::WriteAllText($patchedHanJson, ($normHan | ConvertTo-Json -Depth 100), (New-Object System.Text.UTF8Encoding($false)))
    [System.IO.File]::WriteAllText($patchedSmJson, ($normSm | ConvertTo-Json -Depth 100), (New-Object System.Text.UTF8Encoding($false)))

    # Deserialize back to CR2W into exact vanilla depot hierarchy
    $StageAftDir = Join-Path $StageRoot "base\quest\main_quests\part1\q115"
    $StagePhasesDir = Join-Path $StageRoot "base\quest\main_quests\part1\q115\phases"
    New-Item -ItemType Directory -Path $StageAftDir, $StagePhasesDir -Force | Out-Null

    Write-Host "[4/5] Cooking patched CR2W questphases & packing '$OutArchivePath'..."
    $d1 = Invoke-Wkit -Arguments @("convert", "deserialize", $patchedAftJson, "-o", $StageAftDir)
    if ($d1 -match "\[\s*\d+:\s*Error") { throw "WolvenKit CLI q115_afterlife deserialize error:`n$d1" }
    $d2 = Invoke-Wkit -Arguments @("convert", "deserialize", $patchedHanJson, "-o", $StagePhasesDir)
    if ($d2 -match "\[\s*\d+:\s*Error") { throw "WolvenKit CLI q115_00_hanako deserialize error:`n$d2" }
    $d3 = Invoke-Wkit -Arguments @("convert", "deserialize", $patchedSmJson, "-o", $StagePhasesDir)
    if ($d3 -match "\[\s*\d+:\s*Error") { throw "WolvenKit CLI q115_solo_smasher deserialize error:`n$d3" }

    $cookedAft = Join-Path $StageAftDir "q115_afterlife.questphase"
    $cookedHan = Join-Path $StagePhasesDir "q115_00_hanako.questphase"
    $cookedSm = Join-Path $StagePhasesDir "q115_solo_smasher.questphase"
    if (-not (Test-Path -LiteralPath $cookedAft)) { throw "Missing cooked '$cookedAft'." }
    if (-not (Test-Path -LiteralPath $cookedHan)) { throw "Missing cooked '$cookedHan'." }
    if (-not (Test-Path -LiteralPath $cookedSm)) { throw "Missing cooked '$cookedSm'." }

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
    $looseJsons = @(Get-ChildItem -LiteralPath $OutArchiveDir -Filter "*.json" -File -ErrorAction SilentlyContinue)
    if ($looseJsons.Count -gt 0) {
        throw "Unexpected loose .json file(s) in '$OutArchiveDir': $($looseJsons.Name -join ', ')"
    }

    # -------------------------------------------------------------------------
    # Round-Trip CR2W Verification (archiveinfo + unbundle + serialize + graph invariants)
    # -------------------------------------------------------------------------
    Write-Host "[5/5] Running archiveinfo + unbundle + CR2W serialize round-trip verification..."
    $infoOut = Invoke-Wkit -Arguments @("archiveinfo", "-l", $OutArchivePath)
    foreach ($dep in @($AfterlifeDepot, $HanakoDepot, $SmasherDepot)) {
        if ($infoOut -notmatch [regex]::Escape($dep)) {
            throw "archiveinfo -l missing expected depot path '$dep':`n$infoOut"
        }
    }

    $rtUnb = Join-Path $VerifyDir "unb"
    $rtSer = Join-Path $VerifyDir "ser"
    New-Item -ItemType Directory -Path $rtUnb, $rtSer -Force | Out-Null
    Invoke-Wkit -Arguments @("unbundle", $OutArchivePath, "-o", $rtUnb) | Out-Null
    Invoke-Wkit -Arguments @("convert", "serialize", (Join-Path $rtUnb $AfterlifeDepot), "-o", $rtSer) | Out-Null
    Invoke-Wkit -Arguments @("convert", "serialize", (Join-Path $rtUnb $HanakoDepot), "-o", $rtSer) | Out-Null
    Invoke-Wkit -Arguments @("convert", "serialize", (Join-Path $rtUnb $SmasherDepot), "-o", $rtSer) | Out-Null

    # Verify round-tripped q115_afterlife.questphase
    $rtAftRaw = Get-Content -LiteralPath (Join-Path $rtSer "q115_afterlife.questphase.json") -Raw -Encoding UTF8
    if ($rtAftRaw -notmatch '"edgerunners_trigger_direct_reaper"' -or $rtAftRaw -notmatch '"q115_test_def_solo"' -or $rtAftRaw -notmatch 'quests/meta/02_sickness/q115/02_meet_hanako') {
        throw "Round-trip q115_afterlife.questphase missing injected fact or journal strings."
    }
    $rtAftObj = $rtAftRaw | ConvertFrom-Json
    $rtAftEdges = Build-ResolvedEdgeList $rtAftObj
    $has62ToPause = @($rtAftEdges | Where-Object { $_.Src.NodeId -eq 62 -and $_.Dst.NodeId -eq $pauseId }).Count -eq 1
    $hasPauseToGuard = @($rtAftEdges | Where-Object { $_.Src.NodeId -eq $pauseId -and $_.Dst.NodeId -eq $aftGuardId }).Count -eq 1
    $hasGuardTrueToMark = @($rtAftEdges | Where-Object { $_.Src.NodeId -eq $aftGuardId -and $_.Src.SockName -eq "True" -and $_.Dst.NodeId -eq $aftMarkUsedNode.Data.id }).Count -eq 1
    $has62To69 = @($rtAftEdges | Where-Object { $_.Src.NodeId -eq 62 -and $_.Dst.NodeId -eq 69 }).Count -eq 1
    $has69OutSoloTo70 = @($rtAftEdges | Where-Object { $_.Src.NodeId -eq 69 -and $_.Src.SockName -eq "OutSolo" -and $_.Dst.NodeId -eq 70 -and $_.Dst.SockName -eq "InSolo" }).Count -eq 1
    $hasCutTo69 = @($rtAftEdges | Where-Object { $_.Src.NodeId -eq $cutId -and $_.Dst.NodeId -eq 69 -and $_.Dst.SockName -eq "CutDestination" }).Count -eq 1
    $hasCloseTo70Solo = @($rtAftEdges | Where-Object { $_.Src.NodeId -eq $closeHanakoNode.Data.id -and $_.Dst.NodeId -eq 70 -and $_.Dst.SockName -eq "InSolo" }).Count -eq 1
    if (-not ($has62ToPause -and $hasPauseToGuard -and $hasGuardTrueToMark -and $has62To69 -and $has69OutSoloTo70 -and $hasCutTo69 -and $hasCloseTo70Solo)) {
        throw "Round-trip q115_afterlife.questphase edge verification failed (62->pause=$has62ToPause, pause->guard=$hasPauseToGuard, guardTrue->mark=$hasGuardTrueToMark, 62->69=$has62To69, 69.OutSolo->70.InSolo=$has69OutSoloTo70, cut->69=$hasCutTo69, close->70.InSolo=$hasCloseTo70Solo)."
    }

    # Verify round-tripped q115_00_hanako.questphase
    $rtHanRaw = Get-Content -LiteralPath (Join-Path $rtSer "q115_00_hanako.questphase.json") -Raw -Encoding UTF8
    if ($rtHanRaw -notmatch '"im_sorry_little_one"' -or $rtHanRaw -notmatch '"edgerunners_trigger_direct_reaper"' -or $rtHanRaw -notmatch '"OutSolo"') {
        throw "Round-trip q115_00_hanako.questphase missing expected fact or OutSolo strings."
    }
    $rtHanObj = $rtHanRaw | ConvertFrom-Json
    $rtHanCtx = Build-GraphContext $rtHanObj
    $rtHanN40 = Get-NodeById $rtHanCtx 40
    if ($null -eq $rtHanN40 -or $rtHanN40.Data.condition.Data.type.Data.factName -ne "im_sorry_little_one" -or $rtHanN40.Data.condition.Data.type.Data.comparisonType -ne "Greater" -or [int]$rtHanN40.Data.condition.Data.type.Data.value -ne 0) {
        throw "Round-trip q115_00_hanako [40] im_sorry_little_one > 0 condition was unexpectedly modified."
    }
    $rtHanOutSoloNode = Get-NodeById $rtHanCtx $hanOutSoloId
    if ($null -eq $rtHanOutSoloNode -or $rtHanOutSoloNode.Data.'$type' -ne "questOutputNodeDefinition" -or $rtHanOutSoloNode.Data.socketName.'$value' -ne "OutSolo" -or $rtHanOutSoloNode.Data.type -ne "Terminating") {
        throw "Round-trip q115_00_hanako OutSolo output node mismatch."
    }
    $rtHanEdges = Build-ResolvedEdgeList $rtHanObj
    $han40Outs = @($rtHanEdges | Where-Object { $_.Src.NodeId -eq 40 })
    if ($han40Outs.Count -ne 1 -or $han40Outs[0].Dst.NodeId -ne $hanCondId) {
        throw "Round-trip q115_00_hanako [40].Out must connect solely to hanCond [$hanCondId] (found $($han40Outs.Count) edge(s))."
    }
    $hanFalseTo36 = @($rtHanEdges | Where-Object { $_.Src.NodeId -eq $hanCondId -and $_.Src.SockName -eq "False" -and $_.Dst.NodeId -eq 36 -and $_.Dst.SockName -eq "In1" }).Count -eq 1
    $hanTrueToMark = @($rtHanEdges | Where-Object { $_.Src.NodeId -eq $hanCondId -and $_.Src.SockName -eq "True" -and $_.Dst.NodeId -eq $hanMarkUsedNode.Data.id }).Count -eq 1
    $hanCutTo3 = @($rtHanEdges | Where-Object { $_.Src.NodeId -eq $hanCutId -and $_.Dst.NodeId -eq 3 -and $_.Dst.SockName -eq "CutDestination" }).Count -eq 1
    $hanCloseToOutSolo = @($rtHanEdges | Where-Object { $_.Src.NodeId -eq $hanCloseNode.Data.id -and $_.Dst.NodeId -eq $hanOutSoloId }).Count -eq 1
    if (-not ($hanFalseTo36 -and $hanTrueToMark -and $hanCutTo3 -and $hanCloseToOutSolo)) {
        throw "Round-trip q115_00_hanako.questphase edge verification failed (false->36=$hanFalseTo36, true->mark=$hanTrueToMark, cut->3=$hanCutTo3, close->OutSolo=$hanCloseToOutSolo)."
    }

    # Verify round-tripped q115_solo_smasher.questphase + strict True-branch edge isolation
    $rtSmRaw = Get-Content -LiteralPath (Join-Path $rtSer "q115_solo_smasher.questphase.json") -Raw -Encoding UTF8
    if ($rtSmRaw -notmatch '"edgerunners_smasher_defeated"') {
        throw "Round-trip q115_solo_smasher.questphase missing 'edgerunners_smasher_defeated' condition."
    }
    $rtSmObj = $rtSmRaw | ConvertFrom-Json
    $rtSmEdges = Build-ResolvedEdgeList $rtSmObj
    $sm6Outs = @($rtSmEdges | Where-Object { $_.Src.NodeId -eq 6 })
    if ($sm6Outs.Count -ne 1 -or $sm6Outs[0].Dst.NodeId -ne $condId) {
        throw "Round-trip q115_solo_smasher [6].Out must connect solely to condNode [$condId] (found $($sm6Outs.Count) edge(s))."
    }
    $falseTargets = @($rtSmEdges | Where-Object { $_.Src.NodeId -eq $condId -and $_.Src.SockName -eq "False" } | ForEach-Object { $_.Dst.NodeId } | Sort-Object)
    if (($falseTargets -join ",") -ne "26,27,32,35") {
        throw "Round-trip q115_solo_smasher False branch targets mismatch: got '$($falseTargets -join ',')', expected '26,27,32,35'."
    }
    # Walk True branch BFS and assert it reaches [1] (Out1) and NEVER touches vanilla fight/post-boss nodes [2, 3, 4, 9, 10, 11, 17, 26, 40]
    $trueVisited = New-Object 'System.Collections.Generic.HashSet[int]'
    $q = New-Object System.Collections.Generic.Queue[int]
    foreach ($e in @($rtSmEdges | Where-Object { $_.Src.NodeId -eq $condId -and $_.Src.SockName -eq "True" })) {
        if ($trueVisited.Add($e.Dst.NodeId)) { $q.Enqueue($e.Dst.NodeId) }
    }
    while ($q.Count -gt 0) {
        $cur = $q.Dequeue()
        foreach ($e in @($rtSmEdges | Where-Object { $_.Src.NodeId -eq $cur })) {
            if ($trueVisited.Add($e.Dst.NodeId)) { $q.Enqueue($e.Dst.NodeId) }
        }
    }
    if (-not $trueVisited.Contains(1)) {
        throw "Round-trip q115_solo_smasher True branch failed to reach [1] (Out1)."
    }
    foreach ($forbidden in @(2, 3, 4, 9, 10, 11, 17, 26, 40)) {
        if ($trueVisited.Contains($forbidden)) {
            throw "Round-trip q115_solo_smasher edge-isolation violation: True branch reached forbidden vanilla node [$forbidden]."
        }
    }

    $archSize = (Get-Item -LiteralPath $OutArchivePath).Length
    Write-Host "SUCCESS: Built & verified '$OutArchivePath' ($archSize bytes, q115_afterlife + q115_00_hanako Direct Reaper + q115_solo_smasher isolated Smasher skip)." -ForegroundColor Green
} finally {
    $env:DOTNET_ROOT = $prevDotnetRoot
}
