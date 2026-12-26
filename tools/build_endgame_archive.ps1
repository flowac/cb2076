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
$WorkDir = Join-Path $env:TEMP ("cb2076_endgame_{0}_{1}" -f $PID, [guid]::NewGuid().ToString("N").Substring(0, 8))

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

    $handleAlloc = [PSCustomObject]@{ Next = $maxHandle + 10 }
    return [PSCustomObject]@{
        JsonObj = $JsonObj
        GraphObj = $JsonObj.Data.RootChunk.graph
        Handles = $handles
        HandleAlloc = $handleAlloc
        NextNodeId = $maxNodeId + 10
    }
}

function Build-SubgraphContext {
    param([PSCustomObject]$ParentCtx, $PhaseGraphObj)
    if ($null -eq $PhaseGraphObj -or $null -eq $PhaseGraphObj.Data) {
        throw "Build-SubgraphContext: PhaseGraphObj is null or missing Data."
    }
    $maxNodeId = 0
    foreach ($n in @($PhaseGraphObj.Data.nodes)) {
        $nid = [int]$n.Data.id
        if ($nid -gt $maxNodeId) { $maxNodeId = $nid }
    }
    return [PSCustomObject]@{
        JsonObj = $ParentCtx.JsonObj
        GraphObj = $PhaseGraphObj
        Handles = $ParentCtx.Handles
        HandleAlloc = $ParentCtx.HandleAlloc
        NextNodeId = $maxNodeId + 10
    }
}

function Alloc-HandleId {
    param([PSCustomObject]$Ctx)
    $id = [string]$Ctx.HandleAlloc.Next
    $Ctx.HandleAlloc.Next++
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
    foreach ($n in @($Ctx.GraphObj.Data.nodes)) {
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
    foreach ($n in @($Ctx.GraphObj.Data.nodes)) { [void]$list.Add($n) }
    [void]$list.Add($NodeObj)
    $Ctx.GraphObj.Data.nodes = @($list)
    $Ctx.Handles[[string]$NodeObj.HandleId] = $NodeObj
}

function Add-SocketToNode {
    param([PSCustomObject]$Ctx, $NodeObj, [string]$SockName, [string]$SockType)
    $sock = New-SocketObj $Ctx $SockName $SockType
    $list = New-Object System.Collections.ArrayList
    foreach ($s in @($NodeObj.Data.sockets)) { [void]$list.Add($s) }
    [void]$list.Add($sock)
    $NodeObj.Data.sockets = @($list)
    return $sock
}

function New-InputNode {
    param([PSCustomObject]$Ctx, [string]$SocketName)
    $hid = Alloc-HandleId $Ctx
    $nid = Alloc-NodeId $Ctx
    $sCut = New-SocketObj $Ctx "CutDestination" "CutDestination"
    $sOut = New-SocketObj $Ctx "Out" "Output"
    $node = [PSCustomObject]@{
        HandleId = $hid
        Data = [PSCustomObject]@{
            '$type' = "questInputNodeDefinition"
            id = $nid
            socketName = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = $SocketName }
            sockets = @($sCut, $sOut)
        }
    }
    Add-GraphNode $Ctx $node
    return $node
}

function New-LogicalConditionObj {
    param([PSCustomObject]$Ctx, [string]$Operation, [object[]]$Conditions)
    $hid = Alloc-HandleId $Ctx
    $obj = [PSCustomObject]@{
        HandleId = $hid
        Data = [PSCustomObject]@{
            '$type' = "questLogicalCondition"
            conditions = @($Conditions)
            operation = $Operation
        }
    }
    $Ctx.Handles[$hid] = $obj
    return $obj
}

function New-JournalQuestConditionObj {
    param([PSCustomObject]$Ctx, [string]$RealPath, [string]$State = "Succeeded")
    $condHId = Alloc-HandleId $Ctx
    $typeHId = Alloc-HandleId $Ctx
    $pathHId = Alloc-HandleId $Ctx
    $obj = [PSCustomObject]@{
        HandleId = $condHId
        Data = [PSCustomObject]@{
            '$type' = "questJournalCondition"
            type = [PSCustomObject]@{
                HandleId = $typeHId
                Data = [PSCustomObject]@{
                    '$type' = "questJournalEntryState_ConditionType"
                    inverted = 0
                    path = [PSCustomObject]@{
                        HandleId = $pathHId
                        Data = [PSCustomObject]@{
                            '$type' = "gameJournalPath"
                            className = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "gameJournalQuest" }
                            editorPath = ""
                            fileEntryIndex = 2
                            realPath = $RealPath
                        }
                    }
                    state = $State
                }
            }
        }
    }
    $Ctx.Handles[$condHId] = $obj
    return $obj
}

function New-PauseCustomConditionNode {
    param([PSCustomObject]$Ctx, $ConditionObj)
    $hid = Alloc-HandleId $Ctx
    $nid = Alloc-NodeId $Ctx
    $sCut = New-SocketObj $Ctx "CutDestination" "CutDestination"
    $sIn = New-SocketObj $Ctx "In" "Input"
    $sOut = New-SocketObj $Ctx "Out" "Output"
    $node = [PSCustomObject]@{
        HandleId = $hid
        Data = [PSCustomObject]@{
            '$type' = "questPauseConditionNodeDefinition"
            condition = $ConditionObj
            id = $nid
            sockets = @($sCut, $sIn, $sOut)
        }
    }
    Add-GraphNode $Ctx $node
    return $node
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
        [int]$TrackQuest,
        [int]$FileEntryIndex = 2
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
                            fileEntryIndex = $FileEntryIndex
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

function New-PauseDelayNode {
    param([PSCustomObject]$Ctx, [int]$Seconds, [int]$Milliseconds)
    $hid = Alloc-HandleId $Ctx
    $nid = Alloc-NodeId $Ctx
    $condHId = Alloc-HandleId $Ctx
    $typeHId = Alloc-HandleId $Ctx
    $sCut = New-SocketObj $Ctx "CutDestination" "CutDestination"
    $sIn = New-SocketObj $Ctx "In" "Input"
    $sOut = New-SocketObj $Ctx "Out" "Output"
    $node = [PSCustomObject]@{
        HandleId = $hid
        Data = [PSCustomObject]@{
            '$type' = "questPauseConditionNodeDefinition"
            condition = [PSCustomObject]@{
                HandleId = $condHId
                Data = [PSCustomObject]@{
                    '$type' = "questTimeCondition"
                    type = [PSCustomObject]@{
                        HandleId = $typeHId
                        Data = [PSCustomObject]@{
                            '$type' = "questRealtimeDelay_ConditionType"
                            hours = 0
                            miliseconds = $Milliseconds
                            minutes = 0
                            seconds = $Seconds
                        }
                    }
                }
            }
            id = $nid
            sockets = @($sCut, $sIn, $sOut)
        }
    }
    Add-GraphNode $Ctx $node
    return $node
}

function New-DoorActionNode {
    param(
        [PSCustomObject]$Ctx,
        [string]$ObjectRef,
        [string]$DeviceAction,
        [string]$ControllerClass = "DoorControllerPS"
    )
    $doorHId = Alloc-HandleId $Ctx
    $doorId = Alloc-NodeId $Ctx
    $doorTypeHId = Alloc-HandleId $Ctx
    $doorParamHId = Alloc-HandleId $Ctx
    $doorCut = New-SocketObj $Ctx "CutDestination" "CutDestination"
    $doorIn = New-SocketObj $Ctx "In" "Input"
    $doorOut = New-SocketObj $Ctx "Out" "Output"
    $node = [PSCustomObject]@{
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
                                deviceAction = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = $DeviceAction }
                                deviceControllerClass = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = $ControllerClass }
                                entityRef = [PSCustomObject]@{
                                    '$type' = "gameEntityReference"
                                    dynamicEntityUniqueName = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "None" }
                                    names = @()
                                    reference = [PSCustomObject]@{ '$type' = "NodeRef"; '$storage' = "uint64"; '$value' = "0" }
                                    sceneActorContextName = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "None" }
                                    slotName = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "None" }
                                    type = "EntityRef"
                                }
                                objectRef = [PSCustomObject]@{ '$type' = "NodeRef"; '$storage' = "string"; '$value' = $ObjectRef }
                                slotName = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "None" }
                            }
                        }
                    )
                }
            }
        }
    }
    Add-GraphNode $Ctx $node
    return $node
}

function New-NodeLoadingPauseNode {
    param(
        [PSCustomObject]$Ctx,
        [string]$ObjectRef
    )
    $nodeHId = Alloc-HandleId $Ctx
    $nodeId = Alloc-NodeId $Ctx
    $condHId = Alloc-HandleId $Ctx
    $sCut = New-SocketObj $Ctx "CutDestination" "CutDestination"
    $sIn = New-SocketObj $Ctx "In" "Input"
    $sOut = New-SocketObj $Ctx "Out" "Output"
    $node = [PSCustomObject]@{
        HandleId = $nodeHId
        Data = [PSCustomObject]@{
            '$type' = "questPauseConditionNodeDefinition"
            condition = [PSCustomObject]@{
                HandleId = $condHId
                Data = [PSCustomObject]@{
                    '$type' = "questNodeLoadingCondition"
                    inverted = 0
                    objectRef = [PSCustomObject]@{ '$type' = "NodeRef"; '$storage' = "string"; '$value' = $ObjectRef }
                }
            }
            id = $nodeId
            sockets = @($sCut, $sIn, $sOut)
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
    param([PSCustomObject]$JsonObj, $GraphObj = $null)
    $ctx = Build-GraphContext $JsonObj
    $targetGraph = if ($null -ne $GraphObj) { $GraphObj } else { $JsonObj.Data.RootChunk.graph }
    $sockOwner = @{}
    foreach ($n in @($targetGraph.Data.nodes)) {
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
    foreach ($n in @($targetGraph.Data.nodes)) {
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

# =============================================================================
# Additional CR2W Questphase & Scene Helpers (Patches F-I: Epilogue Opt-Outs)
# =============================================================================

Add-Type -AssemblyName System.Web.Extensions

function New-FastJsonSerializer {
    $jss = New-Object System.Web.Script.Serialization.JavaScriptSerializer
    $jss.MaxJsonLength = 134217728
    $jss.RecursionLimit = 256
    return $jss
}

function New-ConditionNode {
    param([PSCustomObject]$Ctx, [string]$FactName, [string]$ComparisonType, [int]$Value)
    $hid = Alloc-HandleId $Ctx
    $nid = Alloc-NodeId $Ctx
    $sCut = New-SocketObj $Ctx "CutDestination" "CutDestination"
    $sIn = New-SocketObj $Ctx "In" "Input"
    $sTrue = New-SocketObj $Ctx "True" "Output"
    $sFalse = New-SocketObj $Ctx "False" "Output"
    $node = [PSCustomObject]@{
        HandleId = $hid
        Data = [PSCustomObject]@{
            '$type' = "questConditionNodeDefinition"
            condition = New-FactsConditionObj $Ctx $FactName $ComparisonType $Value
            id = $nid
            sockets = @($sCut, $sIn, $sTrue, $sFalse)
        }
    }
    Add-GraphNode $Ctx $node
    return $node
}

function New-PauseFactNode {
    param([PSCustomObject]$Ctx, [string]$FactName, [string]$ComparisonType, [int]$Value)
    $hid = Alloc-HandleId $Ctx
    $nid = Alloc-NodeId $Ctx
    $sCut = New-SocketObj $Ctx "CutDestination" "CutDestination"
    $sIn = New-SocketObj $Ctx "In" "Input"
    $sOut = New-SocketObj $Ctx "Out" "Output"
    $node = [PSCustomObject]@{
        HandleId = $hid
        Data = [PSCustomObject]@{
            '$type' = "questPauseConditionNodeDefinition"
            condition = New-FactsConditionObj $Ctx $FactName $ComparisonType $Value
            id = $nid
            sockets = @($sCut, $sIn, $sOut)
        }
    }
    Add-GraphNode $Ctx $node
    return $node
}

function New-CutControlNode {
    param([PSCustomObject]$Ctx)
    $hid = Alloc-HandleId $Ctx
    $nid = Alloc-NodeId $Ctx
    $sCutDest = New-SocketObj $Ctx "CutDestination" "CutDestination"
    $sIn = New-SocketObj $Ctx "In" "Input"
    $sOut = New-SocketObj $Ctx "Out" "Output"
    $sCutSrc = New-SocketObj $Ctx "CutSource" "CutSource"
    $node = [PSCustomObject]@{
        HandleId = $hid
        Data = [PSCustomObject]@{
            '$type' = "questCutControlNodeDefinition"
            id = $nid
            permanent = 0
            sockets = @($sCutDest, $sIn, $sOut, $sCutSrc)
        }
    }
    Add-GraphNode $Ctx $node
    return $node
}

function New-TimePauseNode {
    param([PSCustomObject]$Ctx, [int]$Pause, [string]$Source)
    $hid = Alloc-HandleId $Ctx
    $nid = Alloc-NodeId $Ctx
    $thid = Alloc-HandleId $Ctx
    $sCut = New-SocketObj $Ctx "CutDestination" "CutDestination"
    $sIn = New-SocketObj $Ctx "In" "Input"
    $sOut = New-SocketObj $Ctx "Out" "Output"
    $node = [PSCustomObject]@{
        HandleId = $hid
        Data = [PSCustomObject]@{
            '$type' = "questTimeManagerNodeDefinition"
            id = $nid
            sockets = @($sCut, $sIn, $sOut)
            type = [PSCustomObject]@{
                HandleId = $thid
                Data = [PSCustomObject]@{
                    '$type' = "questPauseTime_NodeType"
                    pause = $Pause
                    source = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = $Source }
                }
            }
        }
    }
    Add-GraphNode $Ctx $node
    return $node
}

function New-ContentTokenUnblockNode {
    param([PSCustomObject]$Ctx)
    $hid = Alloc-HandleId $Ctx
    $nid = Alloc-NodeId $Ctx
    $thid = Alloc-HandleId $Ctx
    $subhid = Alloc-HandleId $Ctx
    $sCut = New-SocketObj $Ctx "CutDestination" "CutDestination"
    $sIn = New-SocketObj $Ctx "In" "Input"
    $sOut = New-SocketObj $Ctx "Out" "Output"
    $node = [PSCustomObject]@{
        HandleId = $hid
        Data = [PSCustomObject]@{
            '$type' = "questGameManagerNodeDefinition"
            id = $nid
            sockets = @($sCut, $sIn, $sOut)
            type = [PSCustomObject]@{
                HandleId = $thid
                Data = [PSCustomObject]@{
                    '$type' = "questContentTokenManager_NodeType"
                    subtype = [PSCustomObject]@{
                        HandleId = $subhid
                        Data = [PSCustomObject]@{
                            '$type' = "questBlockTokenActivation_NodeSubType"
                            action = "UnblockAll"
                            resetTokenSpawnTimer = 1
                            source = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "None" }
                        }
                    }
                }
            }
        }
    }
    Add-GraphNode $Ctx $node
    return $node
}

function New-RemoveAllRestrictionsNode {
    param([PSCustomObject]$Ctx, [string]$Source)
    $hid = Alloc-HandleId $Ctx
    $nid = Alloc-NodeId $Ctx
    $thid = Alloc-HandleId $Ctx
    $sCut = New-SocketObj $Ctx "CutDestination" "CutDestination"
    $sIn = New-SocketObj $Ctx "In" "Input"
    $sOut = New-SocketObj $Ctx "Out" "Output"
    $node = [PSCustomObject]@{
        HandleId = $hid
        Data = [PSCustomObject]@{
            '$type' = "questGameManagerNodeDefinition"
            id = $nid
            sockets = @($sCut, $sIn, $sOut)
            type = [PSCustomObject]@{
                HandleId = $thid
                Data = [PSCustomObject]@{
                    '$type' = "questGameplayRestrictions_NodeType"
                    action = "RemoveAllRestrictions"
                    restrictionIDs = @()
                    source = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = $Source }
                }
            }
        }
    }
    Add-GraphNode $Ctx $node
    return $node
}

function New-WeatherResetNode {
    param([PSCustomObject]$Ctx, [string]$Source, [int]$BlendTime = 5)
    $hid = Alloc-HandleId $Ctx
    $nid = Alloc-NodeId $Ctx
    $thid = Alloc-HandleId $Ctx
    $sCut = New-SocketObj $Ctx "CutDestination" "CutDestination"
    $sIn = New-SocketObj $Ctx "In" "Input"
    $sOut = New-SocketObj $Ctx "Out" "Output"
    $node = [PSCustomObject]@{
        HandleId = $hid
        Data = [PSCustomObject]@{
            '$type' = "questEnvironmentManagerNodeDefinition"
            id = $nid
            sockets = @($sCut, $sIn, $sOut)
            type = [PSCustomObject]@{
                HandleId = $thid
                Data = [PSCustomObject]@{
                    '$type' = "questPlayEnv_SetWeather"
                    blendTime = $BlendTime
                    priority = 0
                    reset = 1
                    source = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = $Source }
                    weatherID = [PSCustomObject]@{ '$type' = "TweakDBID"; '$storage' = "string"; '$value' = "WeatherPresets.Sunny" }
                }
            }
        }
    }
    Add-GraphNode $Ctx $node
    return $node
}

function New-CrowdEnableNode {
    param([PSCustomObject]$Ctx, [string]$DebugSource)
    $hid = Alloc-HandleId $Ctx
    $nid = Alloc-NodeId $Ctx
    $thid = Alloc-HandleId $Ctx
    $sCut = New-SocketObj $Ctx "CutDestination" "CutDestination"
    $sIn = New-SocketObj $Ctx "In" "Input"
    $sOut = New-SocketObj $Ctx "Out" "Output"
    $node = [PSCustomObject]@{
        HandleId = $hid
        Data = [PSCustomObject]@{
            '$type' = "questCrowdManagerNodeDefinition"
            id = $nid
            sockets = @($sCut, $sIn, $sOut)
            type = [PSCustomObject]@{
                HandleId = $thid
                Data = [PSCustomObject]@{
                    '$type' = "questCrowdManagerNodeType_ControlCrowd"
                    action = "Enable"
                    debugSource = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = $DebugSource }
                    distantCrowdOnly = 0
                }
            }
        }
    }
    Add-GraphNode $Ctx $node
    return $node
}

function New-CrowdNullAreaNode {
    param([PSCustomObject]$Ctx, [string]$AreaRef, [int]$Enable)
    $hid = Alloc-HandleId $Ctx
    $nid = Alloc-NodeId $Ctx
    $thid = Alloc-HandleId $Ctx
    $sCut = New-SocketObj $Ctx "CutDestination" "CutDestination"
    $sIn = New-SocketObj $Ctx "In" "Input"
    $sOut = New-SocketObj $Ctx "Out" "Output"
    $node = [PSCustomObject]@{
        HandleId = $hid
        Data = [PSCustomObject]@{
            '$type' = "questCrowdManagerNodeDefinition"
            id = $nid
            sockets = @($sCut, $sIn, $sOut)
            type = [PSCustomObject]@{
                HandleId = $thid
                Data = [PSCustomObject]@{
                    '$type' = "questCrowdManagerNodeType_EnableNullArea"
                    areaReference = [PSCustomObject]@{ '$type' = "NodeRef"; '$storage' = "string"; '$value' = $AreaRef }
                    enable = $Enable
                }
            }
        }
    }
    Add-GraphNode $Ctx $node
    return $node
}

function New-SpawnDeactivateSetNode {
    param([PSCustomObject]$Ctx, [string]$Reference, [string]$EntryName = "None", [string]$PhaseName = "None")
    $hid = Alloc-HandleId $Ctx
    $nid = Alloc-NodeId $Ctx
    $thid = Alloc-HandleId $Ctx
    $sCut = New-SocketObj $Ctx "CutDestination" "CutDestination"
    $sIn = New-SocketObj $Ctx "In" "Input"
    $sOut = New-SocketObj $Ctx "Out" "Output"
    $node = [PSCustomObject]@{
        HandleId = $hid
        Data = [PSCustomObject]@{
            '$type' = "questSpawnManagerNodeDefinition"
            actions = @(
                [PSCustomObject]@{
                    '$type' = "questSpawnManagerNodeActionEntry"
                    type = [PSCustomObject]@{
                        HandleId = $thid
                        Data = [PSCustomObject]@{
                            '$type' = "questSpawnSet_NodeType"
                            action = "Deactivate"
                            entryName = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = $EntryName }
                            phaseName = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = $PhaseName }
                            reference = [PSCustomObject]@{ '$type' = "NodeRef"; '$storage' = "string"; '$value' = $Reference }
                        }
                    }
                }
            )
            id = $nid
            sockets = @($sCut, $sIn, $sOut)
        }
    }
    Add-GraphNode $Ctx $node
    return $node
}

function New-SpawnDeactivateCommunityNode {
    param([PSCustomObject]$Ctx, [string]$SpawnerRef, [string]$EntryName = "None", [string]$PhaseName = "None")
    $hid = Alloc-HandleId $Ctx
    $nid = Alloc-NodeId $Ctx
    $thid = Alloc-HandleId $Ctx
    $sCut = New-SocketObj $Ctx "CutDestination" "CutDestination"
    $sIn = New-SocketObj $Ctx "In" "Input"
    $sOut = New-SocketObj $Ctx "Out" "Output"
    $node = [PSCustomObject]@{
        HandleId = $hid
        Data = [PSCustomObject]@{
            '$type' = "questSpawnManagerNodeDefinition"
            actions = @(
                [PSCustomObject]@{
                    '$type' = "questSpawnManagerNodeActionEntry"
                    type = [PSCustomObject]@{
                        HandleId = $thid
                        Data = [PSCustomObject]@{
                            '$type' = "questCommunityTemplate_NodeType"
                            action = "Deactivate"
                            communityEntryName = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = $EntryName }
                            communityEntryPhaseName = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = $PhaseName }
                            spawnerReference = [PSCustomObject]@{ '$type' = "NodeRef"; '$storage' = "string"; '$value' = $SpawnerRef }
                        }
                    }
                }
            )
            id = $nid
            sockets = @($sCut, $sIn, $sOut)
        }
    }
    Add-GraphNode $Ctx $node
    return $node
}

function New-TogglePrefabVariantsNode {
    param([PSCustomObject]$Ctx, [string]$PrefabRef, [string[]]$VariantNames, [int]$Show)
    $hid = Alloc-HandleId $Ctx
    $nid = Alloc-NodeId $Ctx
    $thid = Alloc-HandleId $Ctx
    $sCut = New-SocketObj $Ctx "CutDestination" "CutDestination"
    $sIn = New-SocketObj $Ctx "In" "Input"
    $sOut = New-SocketObj $Ctx "Out" "Output"
    $states = @()
    foreach ($vn in $VariantNames) {
        $states += [PSCustomObject]@{
            '$type' = "questVariantState"
            name = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = $vn }
            show = $Show
        }
    }
    $node = [PSCustomObject]@{
        HandleId = $hid
        Data = [PSCustomObject]@{
            '$type' = "questWorldDataManagerNodeDefinition"
            id = $nid
            sockets = @($sCut, $sIn, $sOut)
            type = [PSCustomObject]@{
                HandleId = $thid
                Data = [PSCustomObject]@{
                    '$type' = "questTogglePrefabVariant_NodeType"
                    params = @(
                        [PSCustomObject]@{
                            '$type' = "questTogglePrefabVariant_NodeTypeParams"
                            prefabNodeRef = [PSCustomObject]@{ '$type' = "NodeRef"; '$storage' = "string"; '$value' = $PrefabRef }
                            variantStates = $states
                        }
                    )
                }
            }
        }
    }
    Add-GraphNode $Ctx $node
    return $node
}

function New-ShowWorldNode {
    param([PSCustomObject]$Ctx, [string]$ObjectRef, [int]$Show)
    $hid = Alloc-HandleId $Ctx
    $nid = Alloc-NodeId $Ctx
    $thid = Alloc-HandleId $Ctx
    $sCut = New-SocketObj $Ctx "CutDestination" "CutDestination"
    $sIn = New-SocketObj $Ctx "In" "Input"
    $sOut = New-SocketObj $Ctx "Out" "Output"
    $node = [PSCustomObject]@{
        HandleId = $hid
        Data = [PSCustomObject]@{
            '$type' = "questWorldDataManagerNodeDefinition"
            id = $nid
            sockets = @($sCut, $sIn, $sOut)
            type = [PSCustomObject]@{
                HandleId = $thid
                Data = [PSCustomObject]@{
                    '$type' = "questShowWorldNode_NodeType"
                    componentName = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "None" }
                    isPlayer = 0
                    objectRef = [PSCustomObject]@{ '$type' = "NodeRef"; '$storage' = "string"; '$value' = $ObjectRef }
                    show = $Show
                }
            }
        }
    }
    Add-GraphNode $Ctx $node
    return $node
}

function New-SwitchNameplateNode {
    param([PSCustomObject]$Ctx, [int]$Enable, [int]$AlternativeName)
    $hid = Alloc-HandleId $Ctx
    $nid = Alloc-NodeId $Ctx
    $thid = Alloc-HandleId $Ctx
    $sCut = New-SocketObj $Ctx "CutDestination" "CutDestination"
    $sIn = New-SocketObj $Ctx "In" "Input"
    $sOut = New-SocketObj $Ctx "Out" "Output"
    $node = [PSCustomObject]@{
        HandleId = $hid
        Data = [PSCustomObject]@{
            '$type' = "questUIManagerNodeDefinition"
            id = $nid
            sockets = @($sCut, $sIn, $sOut)
            type = [PSCustomObject]@{
                HandleId = $thid
                Data = [PSCustomObject]@{
                    '$type' = "questSwitchNameplate_NodeType"
                    alternativeName = $AlternativeName
                    enable = $Enable
                    isPlayer = 1
                    puppetRef = [PSCustomObject]@{
                        '$type' = "gameEntityReference"
                        dynamicEntityUniqueName = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "None" }
                        names = @()
                        reference = [PSCustomObject]@{ '$type' = "NodeRef"; '$storage' = "string"; '$value' = "#player" }
                        sceneActorContextName = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "None" }
                        slotName = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "None" }
                        type = "EntityRef"
                    }
                }
            }
        }
    }
    Add-GraphNode $Ctx $node
    return $node
}

function New-WardrobeUnblockNode {
    param([PSCustomObject]$Ctx)
    $hid = Alloc-HandleId $Ctx
    $nid = Alloc-NodeId $Ctx
    $evhid = Alloc-HandleId $Ctx
    $sCut = New-SocketObj $Ctx "CutDestination" "CutDestination"
    $sIn = New-SocketObj $Ctx "In" "Input"
    $sOut = New-SocketObj $Ctx "Out" "Output"
    $node = [PSCustomObject]@{
        HandleId = $hid
        Data = [PSCustomObject]@{
            '$type' = "questEventManagerNodeDefinition"
            PSClassName = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "None" }
            componentName = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "None" }
            event = [PSCustomObject]@{
                HandleId = $evhid
                Data = [PSCustomObject]@{
                    '$type' = "DisableVisualOverride"
                    blockReequipping = 0
                }
            }
            id = $nid
            isObjectPlayer = 1
            isUiEvent = 0
            managerName = "WardrobeManager"
            objectRef = [PSCustomObject]@{
                '$type' = "gameEntityReference"
                dynamicEntityUniqueName = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "None" }
                names = @()
                reference = [PSCustomObject]@{ '$type' = "NodeRef"; '$storage' = "uint64"; '$value' = "0" }
                sceneActorContextName = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "None" }
                slotName = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "None" }
                type = "EntityRef"
            }
            sockets = @($sCut, $sIn, $sOut)
        }
    }
    Add-GraphNode $Ctx $node
    return $node
}

function New-SetTierNode {
    param(
        [PSCustomObject]$Ctx,
        [string]$Tier = "Tier1_FullGameplay",
        [int]$ForceEmptyHands = 0
    )
    $hid = Alloc-HandleId $Ctx
    $nid = Alloc-NodeId $Ctx
    $thid = Alloc-HandleId $Ctx
    $sCut = New-SocketObj $Ctx "CutDestination" "CutDestination"
    $sIn = New-SocketObj $Ctx "In" "Input"
    $sOut = New-SocketObj $Ctx "Out" "Output"
    $node = [PSCustomObject]@{
        HandleId = $hid
        Data = [PSCustomObject]@{
            '$type' = "questSceneManagerNodeDefinition"
            id = $nid
            sockets = @($sCut, $sIn, $sOut)
            type = [PSCustomObject]@{
                HandleId = $thid
                Data = [PSCustomObject]@{
                    '$type' = "questSetTier_NodeType"
                    forceEmptyHands = $ForceEmptyHands
                    motionConstrainedTierDataParams = [PSCustomObject]@{
                        '$type' = "gameMotionConstrainedTierDataParams"
                        adjustingDuration = 0
                        adjustingSpeed = 0
                        notificationBackwardIndex = 0
                        splineRef = [PSCustomObject]@{ '$type' = "NodeRef"; '$storage' = "uint64"; '$value' = "0" }
                        travellingDuration = 0
                        travellingSpeed = 0
                    }
                    tier = $Tier
                    useEnterAnim = 0
                    useExitAnim = 0
                    usePlayerWorkspot = 0
                }
            }
        }
    }
    Add-GraphNode $Ctx $node
    return $node
}

function New-SetTier2WalkTypeNode {
    param(
        [PSCustomObject]$Ctx,
        [string]$PlayerWalkType = "Normal"
    )
    $hid = Alloc-HandleId $Ctx
    $nid = Alloc-NodeId $Ctx
    $thid = Alloc-HandleId $Ctx
    $sCut = New-SocketObj $Ctx "CutDestination" "CutDestination"
    $sIn = New-SocketObj $Ctx "In" "Input"
    $sOut = New-SocketObj $Ctx "Out" "Output"
    $node = [PSCustomObject]@{
        HandleId = $hid
        Data = [PSCustomObject]@{
            '$type' = "questSceneManagerNodeDefinition"
            id = $nid
            sockets = @($sCut, $sIn, $sOut)
            type = [PSCustomObject]@{
                HandleId = $thid
                Data = [PSCustomObject]@{
                    '$type' = "questSetTier2Params_NodeType"
                    playerWalkType = $PlayerWalkType
                    useEnterAnim = 0
                    useExitAnim = 0
                    usePlayerWorkspot = 0
                }
            }
        }
    }
    Add-GraphNode $Ctx $node
    return $node
}

function New-SetHudVisibilityNode {
    param(
        [PSCustomObject]$Ctx,
        [string]$HudVisibilityPreset = "HUDPreset.T3",
        [string[]]$HudEntryNames = @(),
        [int]$UsePreset = 1,
        [string]$Visibility = "TierVisibility"
    )
    $hid = Alloc-HandleId $Ctx
    $nid = Alloc-NodeId $Ctx
    $thid = Alloc-HandleId $Ctx
    $sCut = New-SocketObj $Ctx "CutDestination" "CutDestination"
    $sIn = New-SocketObj $Ctx "In" "Input"
    $sOut = New-SocketObj $Ctx "Out" "Output"
    $entryArr = @()
    foreach ($en in $HudEntryNames) {
        $entryArr += [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = $en }
    }
    $presetStorage = if ($HudVisibilityPreset -eq "0") { "uint64" } else { "string" }
    $node = [PSCustomObject]@{
        HandleId = $hid
        Data = [PSCustomObject]@{
            '$type' = "questUIManagerNodeDefinition"
            id = $nid
            sockets = @($sCut, $sIn, $sOut)
            type = [PSCustomObject]@{
                HandleId = $thid
                Data = [PSCustomObject]@{
                    '$type' = "questSetHUDEntryForcedVisibility_NodeType"
                    hudEntryName = $entryArr
                    hudVisibilityPreset = [PSCustomObject]@{ '$type' = "TweakDBID"; '$storage' = $presetStorage; '$value' = $HudVisibilityPreset }
                    skipAnimation = 0
                    usePreset = $UsePreset
                    visibility = $Visibility
                }
            }
        }
    }
    Add-GraphNode $Ctx $node
    return $node
}

function New-TransferItemsNode {
    param(
        [PSCustomObject]$Ctx,
        [bool]$GiverIsPlayer,
        [string]$GiverNodeRef,
        [bool]$ReceiverIsPlayer,
        [string]$ReceiverNodeRef
    )
    $hid = Alloc-HandleId $Ctx
    $nid = Alloc-NodeId $Ctx
    $thid = Alloc-HandleId $Ctx
    $gHId = Alloc-HandleId $Ctx
    $rHId = Alloc-HandleId $Ctx
    $taHId = Alloc-HandleId $Ctx
    $sCut = New-SocketObj $Ctx "CutDestination" "CutDestination"
    $sIn = New-SocketObj $Ctx "In" "Input"
    $sOut = New-SocketObj $Ctx "Out" "Output"
    $giverObj = [PSCustomObject]@{
        HandleId = $gHId
        Data = [PSCustomObject]@{
            '$type' = "questUniversalRef"
            entityReference = [PSCustomObject]@{
                '$type' = "gameEntityReference"
                dynamicEntityUniqueName = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "None" }
                names = @()
                reference = [PSCustomObject]@{ '$type' = "NodeRef"; '$storage' = "string"; '$value' = $(if ($GiverIsPlayer) { "" } else { $GiverNodeRef }) }
                sceneActorContextName = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "None" }
                slotName = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "None" }
                type = "EntityRef"
            }
            mainPlayerObject = $(if ($GiverIsPlayer) { 1 } else { 0 })
            refLocalPlayer = $(if ($GiverIsPlayer) { 1 } else { 0 })
        }
    }
    $receiverObj = [PSCustomObject]@{
        HandleId = $rHId
        Data = [PSCustomObject]@{
            '$type' = "questUniversalRef"
            entityReference = [PSCustomObject]@{
                '$type' = "gameEntityReference"
                dynamicEntityUniqueName = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "None" }
                names = @()
                reference = [PSCustomObject]@{ '$type' = "NodeRef"; '$storage' = "string"; '$value' = $(if ($ReceiverIsPlayer) { "" } else { $ReceiverNodeRef }) }
                sceneActorContextName = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "None" }
                slotName = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "None" }
                type = "EntityRef"
            }
            mainPlayerObject = $(if ($ReceiverIsPlayer) { 1 } else { 0 })
            refLocalPlayer = $(if ($ReceiverIsPlayer) { 1 } else { 0 })
        }
    }
    $node = [PSCustomObject]@{
        HandleId = $hid
        Data = [PSCustomObject]@{
            '$type' = "questItemManagerNodeDefinition"
            id = $nid
            sockets = @($sCut, $sIn, $sOut)
            type = [PSCustomObject]@{
                HandleId = $thid
                Data = [PSCustomObject]@{
                    '$type' = "questTransferItem_NodeType"
                    params = @(
                        [PSCustomObject]@{
                            '$type' = "questTransferItems_NodeTypeParams"
                            giver = $giverObj
                            itemOperations = @(
                                [PSCustomObject]@{
                                    '$type' = "questTransferItems_NodeTypeParams_OperationData"
                                    itemTDBID = [PSCustomObject]@{ '$type' = "TweakDBID"; '$storage' = "uint64"; '$value' = "0" }
                                    quantity = -1
                                }
                            )
                            receiver = $receiverObj
                            tagOperations = @()
                            transferAllOperation = [PSCustomObject]@{
                                HandleId = $taHId
                                Data = [PSCustomObject]@{
                                    '$type' = "questTransferItems_NodeTypeParams_TransferAllOperationData"
                                    itemIDsToIgnore = @()
                                    tagsToIgnore = @(
                                        [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "Cyberware" }
                                    )
                                }
                            }
                        }
                    )
                }
            }
        }
    }
    Add-GraphNode $Ctx $node
    return $node
}

function New-SwitchToScenarioNode {
    param(
        [PSCustomObject]$Ctx,
        [string]$StartScenarioName = "MenuScenario_FinalBoards",
        [string]$EndScenarioName = "None",
        [int]$ForceOpenDuringFadeout = 1,
        [int]$IsFinalBoards = 0,
        [int]$ShowRewardPrompt = 0
    )
    $hid = Alloc-HandleId $Ctx
    $nid = Alloc-NodeId $Ctx
    $thid = Alloc-HandleId $Ctx
    $udhid = Alloc-HandleId $Ctx
    $sCut = New-SocketObj $Ctx "CutDestination" "CutDestination"
    $sIn = New-SocketObj $Ctx "In" "Input"
    $sOut = New-SocketObj $Ctx "Out" "Output"
    $node = [PSCustomObject]@{
        HandleId = $hid
        Data = [PSCustomObject]@{
            '$type' = "questUIManagerNodeDefinition"
            id = $nid
            sockets = @($sCut, $sIn, $sOut)
            type = [PSCustomObject]@{
                HandleId = $thid
                Data = [PSCustomObject]@{
                    '$type' = "questSwitchToScenario_NodeType"
                    endScenarioName = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = $EndScenarioName }
                    forceOpenDuringFadeout = $ForceOpenDuringFadeout
                    startScenarioName = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = $StartScenarioName }
                    userData = [PSCustomObject]@{
                        HandleId = $udhid
                        Data = [PSCustomObject]@{
                            '$type' = "CreditsData"
                            isFinalBoards = $IsFinalBoards
                            showRewardPrompt = $ShowRewardPrompt
                        }
                    }
                }
            }
        }
    }
    Add-GraphNode $Ctx $node
    return $node
}

function New-SetFadeInOutNode {
    param(
        [PSCustomObject]$Ctx,
        [int]$FadeIn,
        [double]$Duration,
        [int]$Red = 0,
        [int]$Green = 0,
        [int]$Blue = 0,
        [int]$Alpha = 255
    )
    $hid = Alloc-HandleId $Ctx
    $nid = Alloc-NodeId $Ctx
    $thid = Alloc-HandleId $Ctx
    $sCut = New-SocketObj $Ctx "CutDestination" "CutDestination"
    $sIn = New-SocketObj $Ctx "In" "Input"
    $sOut = New-SocketObj $Ctx "Out" "Output"
    $node = [PSCustomObject]@{
        HandleId = $hid
        Data = [PSCustomObject]@{
            '$type' = "questRenderFxManagerNodeDefinition"
            id = $nid
            sockets = @($sCut, $sIn, $sOut)
            type = [PSCustomObject]@{
                HandleId = $thid
                Data = [PSCustomObject]@{
                    '$type' = "questSetFadeInOut_NodeType"
                    duration = $Duration
                    fadeColor = [PSCustomObject]@{
                        '$type' = "Color"
                        Alpha = $Alpha
                        Blue = $Blue
                        Green = $Green
                        Red = $Red
                    }
                    fadeIn = $FadeIn
                }
            }
        }
    }
    Add-GraphNode $Ctx $node
    return $node
}

function New-SetCyberspacePostFXNode {
    param(
        [PSCustomObject]$Ctx,
        [int]$Enabled = 0
    )
    $hid = Alloc-HandleId $Ctx
    $nid = Alloc-NodeId $Ctx
    $thid = Alloc-HandleId $Ctx
    $sCut = New-SocketObj $Ctx "CutDestination" "CutDestination"
    $sIn = New-SocketObj $Ctx "In" "Input"
    $sOut = New-SocketObj $Ctx "Out" "Output"
    $node = [PSCustomObject]@{
        HandleId = $hid
        Data = [PSCustomObject]@{
            '$type' = "questRenderFxManagerNodeDefinition"
            id = $nid
            sockets = @($sCut, $sIn, $sOut)
            type = [PSCustomObject]@{
                HandleId = $thid
                Data = [PSCustomObject]@{
                    '$type' = "questSetCyberspacePostFX_NodeType"
                    enabled = $Enabled
                    fullScreen = 0
                    initialDatamosh = 0
                    initialTreshold = 0
                    targetDatamosh = 0
                    targetTreshold = 0
                    timeBlend = 0
                    vfx = 0
                }
            }
        }
    }
    Add-GraphNode $Ctx $node
    return $node
}

function New-SetPossesionNode {
    param(
        [PSCustomObject]$Ctx,
        [string]$PlayerPossesion = "Default"
    )
    $hid = Alloc-HandleId $Ctx
    $nid = Alloc-NodeId $Ctx
    $thid = Alloc-HandleId $Ctx
    $sCut = New-SocketObj $Ctx "CutDestination" "CutDestination"
    $sIn = New-SocketObj $Ctx "In" "Input"
    $sOut = New-SocketObj $Ctx "Out" "Output"
    $node = [PSCustomObject]@{
        HandleId = $hid
        Data = [PSCustomObject]@{
            '$type' = "questSceneManagerNodeDefinition"
            id = $nid
            sockets = @($sCut, $sIn, $sOut)
            type = [PSCustomObject]@{
                HandleId = $thid
                Data = [PSCustomObject]@{
                    '$type' = "questSetPossesion_NodeType"
                    playerPossesion = $PlayerPossesion
                }
            }
        }
    }
    Add-GraphNode $Ctx $node
    return $node
}

function New-CheckpointNode {
    param([PSCustomObject]$Ctx, [string]$DebugString)
    $hid = Alloc-HandleId $Ctx
    $nid = Alloc-NodeId $Ctx
    $sCut = New-SocketObj $Ctx "CutDestination" "CutDestination"
    $sIn = New-SocketObj $Ctx "In" "Input"
    $sOut = New-SocketObj $Ctx "Out" "Output"
    $node = [PSCustomObject]@{
        HandleId = $hid
        Data = [PSCustomObject]@{
            '$type' = "questCheckpointNodeDefinition"
            additionalEndGameRewardsTweak = @()
            debugString = $DebugString
            endGameSave = 0
            id = $nid
            ignoreSaveLocks = 1
            pointOfNoReturn = 0
            retryOnFailure = 0
            saveLock = 0
            sockets = @($sCut, $sIn, $sOut)
        }
    }
    Add-GraphNode $Ctx $node
    return $node
}

function Connect-LinearChain {
    param([PSCustomObject]$Ctx, $StartOutSock, [object[]]$Nodes)
    $prevOut = $StartOutSock
    foreach ($n in $Nodes) {
        $inSock = Get-NodeSocket $Ctx $n "In" "Input"
        if ($null -eq $inSock) { $inSock = Get-NodeSocket $Ctx $n "Inactive" "Input" }
        if ($null -eq $inSock) { throw "Connect-LinearChain: node [$($n.Data.id)] missing In/Inactive socket." }
        Connect-Sockets $Ctx $prevOut $inSock
        $prevOut = Get-NodeSocket $Ctx $n "Out" "Output"
    }
    return $prevOut
}

function Detach-SocketAll {
    param([PSCustomObject]$Ctx, $OutSock)
    if ($null -eq $OutSock) { throw "Detach-SocketAll: OutSock is null." }
    $origDstSocks = New-Object System.Collections.ArrayList
    $oldConnHIds = New-Object 'System.Collections.Generic.HashSet[string]'
    foreach ($c in @($OutSock.Data.connections)) {
        $rc = Resolve-HandleObj $Ctx $c
        if ($null -eq $rc) { throw "Detach-SocketAll: unresolved connection." }
        [void]$oldConnHIds.Add([string]$rc.HandleId)
        $dstSock = Resolve-HandleObj $Ctx $rc.Data.destination
        if ($null -eq $dstSock) { throw "Detach-SocketAll: unresolved destination socket." }
        [void]$origDstSocks.Add($dstSock)
    }
    $OutSock.Data.connections = @()
    foreach ($dstSock in $origDstSocks) {
        $kept = New-Object System.Collections.ArrayList
        foreach ($c in @($dstSock.Data.connections)) {
            $cid = if ($c.PSObject.Properties['HandleId']) { [string]$c.HandleId } elseif ($c.PSObject.Properties['HandleRefId']) { [string]$c.HandleRefId } else { "" }
            if (-not $oldConnHIds.Contains($cid)) { [void]$kept.Add($c) }
        }
        $dstSock.Data.connections = @($kept)
    }
    return ,$origDstSocks
}

function Get-ConnectedOutputSocket {
    param([PSCustomObject]$Ctx, $NodeObj)
    $found = @()
    foreach ($s in @($NodeObj.Data.sockets)) {
        $rs = Resolve-HandleObj $Ctx $s
        if ($null -ne $rs -and $rs.Data.type -eq "Output" -and @($rs.Data.connections).Count -gt 0) {
            $found += $rs
        }
    }
    if ($found.Count -ne 1) {
        throw "Get-ConnectedOutputSocket on node [$($NodeObj.Data.id)] expected 1 connected Output socket, found $($found.Count)."
    }
    return $found[0]
}

# --- Fast Dictionary-Based Scene Graph Helpers (for ~7.5MB .scene.json files) ---

function New-StrDict {
    return New-Object 'System.Collections.Generic.Dictionary[string,object]'
}

function Build-SceneDictContext {
    param($Doc)
    $script:__scnMaxH = 0
    function Scan-Dict($obj) {
        if ($null -eq $obj -or $obj -is [string] -or $obj -is [ValueType]) { return }
        if ($obj -is [System.Collections.IDictionary]) {
            if ($obj.ContainsKey("HandleId")) {
                $hi = 0
                if ([int]::TryParse([string]$obj["HandleId"], [ref]$hi) -and $hi -gt $script:__scnMaxH) {
                    $script:__scnMaxH = $hi
                }
            }
            foreach ($v in $obj.Values) { Scan-Dict $v }
            return
        }
        if ($obj -is [System.Collections.IEnumerable]) {
            foreach ($item in $obj) { Scan-Dict $item }
        }
    }
    Scan-Dict $Doc["Data"]["RootChunk"]
    $maxNodeId = 0
    foreach ($n in $Doc["Data"]["RootChunk"]["sceneGraph"]["Data"]["graph"]) {
        $nid = [int]$n["Data"]["nodeId"]["id"]
        if ($nid -gt $maxNodeId) { $maxNodeId = $nid }
    }
    return [PSCustomObject]@{
        Doc = $Doc
        NextHandleId = $script:__scnMaxH + 10
        NextNodeId = $maxNodeId + 10
    }
}

function Alloc-SceneHandleId {
    param([PSCustomObject]$SCtx)
    $id = [string]$SCtx.NextHandleId
    $SCtx.NextHandleId++
    return $id
}

function Alloc-SceneNodeId {
    param([PSCustomObject]$SCtx)
    $id = [int]$SCtx.NextNodeId
    $SCtx.NextNodeId++
    return $id
}

function Get-SceneNodeById {
    param([PSCustomObject]$SCtx, [int]$NodeId)
    foreach ($n in $SCtx.Doc["Data"]["RootChunk"]["sceneGraph"]["Data"]["graph"]) {
        if ([int]$n["Data"]["nodeId"]["id"] -eq $NodeId) { return $n }
    }
    return $null
}

function New-SceneCName {
    param([string]$Val)
    $d = New-StrDict
    $d['$type'] = "CName"; $d['$storage'] = "string"; $d['$value'] = $Val
    return $d
}

function New-SceneNodeRef {
    param([string]$Val)
    $d = New-StrDict
    $d['$type'] = "NodeRef"
    if ($Val -eq "0") { $d['$storage'] = "uint64" } else { $d['$storage'] = "string" }
    $d['$value'] = $Val
    return $d
}

function New-SceneTdbid {
    param([string]$Val)
    $d = New-StrDict
    $d['$type'] = "TweakDBID"
    if ($Val -eq "0") { $d['$storage'] = "uint64" } else { $d['$storage'] = "string" }
    $d['$value'] = $Val
    return $d
}

function New-SceneInputSocketId {
    param([int]$NodeId, [int]$Name = 0, [int]$Ordinal = 0)
    $stamp = New-StrDict
    $stamp['$type'] = "scnInputSocketStamp"; $stamp["name"] = $Name; $stamp["ordinal"] = $Ordinal
    $nid = New-StrDict
    $nid['$type'] = "scnNodeId"; $nid["id"] = $NodeId
    $d = New-StrDict
    $d['$type'] = "scnInputSocketId"; $d["isockStamp"] = $stamp; $d["nodeId"] = $nid
    return $d
}

function Add-SceneScreenplayOption {
    param([PSCustomObject]$SCtx, [int]$OptionId, [string]$LocRuid, [string]$VariantRuid, [string]$Text)
    $rc = $SCtx.Doc["Data"]["RootChunk"]
    $opts = New-Object System.Collections.ArrayList
    foreach ($o in $rc["screenplayStore"]["options"]) {
        if ([int]$o["itemId"]["id"] -eq $OptionId) {
            throw "Scene already contains screenplayOptionId $OptionId."
        }
        [void]$opts.Add($o)
    }
    $itemId = New-StrDict; $itemId['$type'] = "scnscreenplayItemId"; $itemId["id"] = $OptionId
    $locId = New-StrDict; $locId['$type'] = "scnlocLocstringId"; $locId["ruid"] = $LocRuid
    $mask = New-StrDict; $mask['$type'] = "scnGenderMask"; $mask["mask"] = 3
    $usage = New-StrDict; $usage['$type'] = "scnscreenplayOptionUsage"; $usage["playerGenderMask"] = $mask
    $newOpt = New-StrDict
    $newOpt['$type'] = "scnscreenplayChoiceOption"
    $newOpt["itemId"] = $itemId
    $newOpt["locstringId"] = $locId
    $newOpt["usage"] = $usage
    [void]$opts.Add($newOpt)
    $rc["screenplayStore"]["options"] = $opts.ToArray()

    # Also add embedded locStore vpEntry + vdEntry for fallback parity
    $vpList = New-Object System.Collections.ArrayList
    foreach ($vp in $rc["locStore"]["vpEntries"]) { [void]$vpList.Add($vp) }
    $vpeIndex = $vpList.Count
    $varId1 = New-StrDict; $varId1['$type'] = "scnlocVariantId"; $varId1["ruid"] = $VariantRuid
    $newVp = New-StrDict
    $newVp['$type'] = "scnlocLocStoreEmbeddedVariantPayloadEntry"
    $newVp["content"] = $Text
    $newVp["variantId"] = $varId1
    [void]$vpList.Add($newVp)
    $rc["locStore"]["vpEntries"] = $vpList.ToArray()

    $vdList = New-Object System.Collections.ArrayList
    foreach ($vd in $rc["locStore"]["vdEntries"]) { [void]$vdList.Add($vd) }
    $locId2 = New-StrDict; $locId2['$type'] = "scnlocLocstringId"; $locId2["ruid"] = $LocRuid
    $sig = New-StrDict; $sig['$type'] = "scnlocSignature"; $sig["val"] = "3"
    $varId2 = New-StrDict; $varId2['$type'] = "scnlocVariantId"; $varId2["ruid"] = $VariantRuid
    $newVd = New-StrDict
    $newVd['$type'] = "scnlocLocStoreEmbeddedVariantDescriptorEntry"
    $newVd["localeId"] = "db_db"
    $newVd["locstringId"] = $locId2
    $newVd["signature"] = $sig
    $newVd["variantId"] = $varId2
    $newVd["vpeIndex"] = $vpeIndex
    [void]$vdList.Add($newVd)
    $rc["locStore"]["vdEntries"] = $vdList.ToArray()
}

function Add-SceneQuestNode {
    param([PSCustomObject]$SCtx, $QuestNodeDataDict, [object[]]$Destinations)
    $nid = Alloc-SceneNodeId $SCtx
    $outerHId = Alloc-SceneHandleId $SCtx
    $innerHId = Alloc-SceneHandleId $SCtx
    $sCutHId = Alloc-SceneHandleId $SCtx
    $sInHId = Alloc-SceneHandleId $SCtx
    $sOutHId = Alloc-SceneHandleId $SCtx

    function Make-QSocket($hid, $name, $type) {
        $sd = New-StrDict
        $sd['$type'] = "questSocketDefinition"
        $sd["connections"] = @()
        $sd["name"] = New-SceneCName $name
        $sd["type"] = $type
        $w = New-StrDict; $w["HandleId"] = $hid; $w["Data"] = $sd
        return $w
    }

    $QuestNodeDataDict["id"] = $nid
    $QuestNodeDataDict["sockets"] = @(
        (Make-QSocket $sCutHId "CutDestination" "CutDestination"),
        (Make-QSocket $sInHId "In" "Input"),
        (Make-QSocket $sOutHId "Out" "Output")
    )
    $qWrap = New-StrDict; $qWrap["HandleId"] = $innerHId; $qWrap["Data"] = $QuestNodeDataDict

    $osStamp = New-StrDict; $osStamp['$type'] = "scnOutputSocketStamp"; $osStamp["name"] = 0; $osStamp["ordinal"] = 0
    $osObj = New-StrDict; $osObj['$type'] = "scnOutputSocket"; $osObj["destinations"] = $Destinations; $osObj["stamp"] = $osStamp
    $nidObj = New-StrDict; $nidObj['$type'] = "scnNodeId"; $nidObj["id"] = $nid

    $scnData = New-StrDict
    $scnData['$type'] = "scnQuestNode"
    $scnData["ffStrategy"] = "automatic"
    $scnData["isockMappings"] = @((New-SceneCName "CutDestination"), (New-SceneCName "In"))
    $scnData["nodeId"] = $nidObj
    $scnData["osockMappings"] = @((New-SceneCName "Out"))
    $scnData["outputSockets"] = @($osObj)
    $scnData["questNode"] = $qWrap

    $outer = New-StrDict; $outer["HandleId"] = $outerHId; $outer["Data"] = $scnData
    $gList = New-Object System.Collections.ArrayList
    foreach ($gn in $SCtx.Doc["Data"]["RootChunk"]["sceneGraph"]["Data"]["graph"]) { [void]$gList.Add($gn) }
    [void]$gList.Add($outer)
    $SCtx.Doc["Data"]["RootChunk"]["sceneGraph"]["Data"]["graph"] = $gList.ToArray()
    return $nid
}

function Add-SceneEndNode {
    param([PSCustomObject]$SCtx, [string]$EndType = "Terminating")
    $nid = Alloc-SceneNodeId $SCtx
    $outerHId = Alloc-SceneHandleId $SCtx
    $nidObj = New-StrDict; $nidObj['$type'] = "scnNodeId"; $nidObj["id"] = $nid
    $scnData = New-StrDict
    $scnData['$type'] = "scnEndNode"
    $scnData["ffStrategy"] = "automatic"
    $scnData["nodeId"] = $nidObj
    $scnData["outputSockets"] = @()
    $scnData["type"] = $EndType
    $outer = New-StrDict; $outer["HandleId"] = $outerHId; $outer["Data"] = $scnData
    $gList = New-Object System.Collections.ArrayList
    foreach ($gn in $SCtx.Doc["Data"]["RootChunk"]["sceneGraph"]["Data"]["graph"]) { [void]$gList.Add($gn) }
    [void]$gList.Add($outer)
    $SCtx.Doc["Data"]["RootChunk"]["sceneGraph"]["Data"]["graph"] = $gList.ToArray()
    return $nid
}

function Serialize-FastJson {
    param($Obj)
    $typeName = "Cb2076FastJsonHelper"
    if (-not ([System.Management.Automation.PSTypeName]$typeName).Type) {
        $cs = @"
using System;
using System.Collections;
using System.Collections.Generic;
using System.Management.Automation;
using System.Web.Script.Serialization;

public static class $typeName {
    public static object Unwrap(object obj) {
        if (obj == null) return null;
        PSObject pso = obj as PSObject;
        if (pso != null) obj = pso.BaseObject;
        if (obj == null || obj is string || obj.GetType().IsValueType) return obj;
        IDictionary dict = obj as IDictionary;
        if (dict != null) {
            Dictionary<string, object> res = new Dictionary<string, object>(dict.Count);
            foreach (DictionaryEntry de in dict) {
                res[Convert.ToString(de.Key)] = Unwrap(de.Value);
            }
            return res;
        }
        IEnumerable en = obj as IEnumerable;
        if (en != null) {
            List<object> list = new List<object>();
            foreach (object item in en) {
                list.Add(Unwrap(item));
            }
            return list.ToArray();
        }
        return obj;
    }

    public static string Serialize(object obj) {
        JavaScriptSerializer jss = new JavaScriptSerializer();
        jss.MaxJsonLength = 134217728;
        jss.RecursionLimit = 256;
        return jss.Serialize(Unwrap(obj));
    }
}
"@
        Add-Type -TypeDefinition $cs -ReferencedAssemblies @("System.Web.Extensions")
    }
    return [Cb2076FastJsonHelper]::Serialize($Obj)
}

function Normalize-SceneDictHandles {
    param($Doc)
    $dataMap = @{}
    function Collect-DictH($obj) {
        if ($null -eq $obj -or $obj -is [string] -or $obj -is [ValueType]) { return }
        if ($obj -is [System.Collections.IDictionary]) {
            if ($obj.ContainsKey("HandleId") -and $obj.ContainsKey("Data") -and $null -ne $obj["Data"]) {
                $dataMap[[string]$obj["HandleId"]] = $obj["Data"]
            }
            foreach ($v in $obj.Values) { Collect-DictH $v }
            return
        }
        if ($obj -is [System.Collections.IEnumerable]) {
            foreach ($item in $obj) { Collect-DictH $item }
        }
    }
    Collect-DictH $Doc["Data"]["RootChunk"]

    $seen = New-Object 'System.Collections.Generic.HashSet[string]'
    function Rewrite-DictH($obj) {
        if ($null -eq $obj -or $obj -is [string] -or $obj -is [ValueType]) { return $obj }
        if ($obj -is [System.Collections.IDictionary]) {
            $isDef = $obj.ContainsKey("HandleId") -and $obj.ContainsKey("Data")
            $isRef = $obj.ContainsKey("HandleRefId")
            if ($isDef -or $isRef) {
                $hid = if ($isDef) { [string]$obj["HandleId"] } else { [string]$obj["HandleRefId"] }
                $out = New-StrDict
                if ($seen.Add($hid)) {
                    $out["HandleId"] = $hid
                    $out["Data"] = Rewrite-DictH $dataMap[$hid]
                } else {
                    $out["HandleRefId"] = $hid
                }
                return $out
            }
            $out = New-StrDict
            foreach ($k in $obj.Keys) {
                $out[$k] = Rewrite-DictH $obj[$k]
            }
            return $out
        }
        if ($obj -is [System.Collections.IEnumerable]) {
            $arr = New-Object System.Collections.ArrayList
            foreach ($item in $obj) { [void]$arr.Add((Rewrite-DictH $item)) }
            return ,($arr.ToArray())
        }
        return $obj
    }

    $Doc["Data"]["RootChunk"] = Rewrite-DictH $Doc["Data"]["RootChunk"]
    return $Doc
}

function Prepend-ChoiceOption {
    param(
        [PSCustomObject]$SCtx,
        $ChoiceNode,
        [int]$NewOptionId,
        [object[]]$NewOptDestinations,
        $ClonedQuestCondition = $null
    )
    $d = $ChoiceNode["Data"]
    $oldOpts = @($d["options"])
    if ($oldOpts.Count -lt 1) {
        throw "Prepend-ChoiceOption expected >= 1 vanilla option on node [$($d['nodeId']['id'])], found $($oldOpts.Count)."
    }

    $captionVal = "Option"
    if ($null -ne $oldOpts[0]["caption"] -and $oldOpts[0]["caption"].ContainsKey('$value')) {
        $captionVal = [string]$oldOpts[0]["caption"]['$value']
    }

    # Build new index-0 option mirroring vanilla choice option schema
    $newOpt = New-StrDict
    $newOpt['$type'] = "scnChoiceNodeOption"
    $newOpt["blueline"] = 0
    $newOpt["bluelineCondition"] = $null
    $newOpt["caption"] = New-SceneCName $captionVal
    $newOpt["emphasisCondition"] = $null
    $newOpt["exDataFlags"] = 0
    $newOpt["gameplayAction"] = New-SceneTdbid "0"
    $newOpt["iconCondition"] = $null
    $newOpt["iconTagIds"] = @()
    $newOpt["isFixedAsRead"] = 0
    $newOpt["isSingleChoice"] = 0
    $mpRef = New-StrDict; $mpRef['$type'] = "scnReferencePointId"; $mpRef["id"] = 4294967295
    $newOpt["mappinReferencePointId"] = $mpRef
    $newOpt["questCondition"] = $ClonedQuestCondition
    $spId = New-StrDict; $spId['$type'] = "scnscreenplayItemId"; $spId["id"] = $NewOptionId
    $newOpt["screenplayOptionId"] = $spId
    $newOpt["timedCondition"] = $null
    $newOpt["timedParams"] = $null
    $newOpt["triggerCondition"] = $null
    $ctw = New-StrDict; $ctw['$type'] = "gameinteractionsChoiceTypeWrapper"; $ctw["properties"] = 1
    $newOpt["type"] = $ctw

    $optList = New-Object System.Collections.ArrayList
    [void]$optList.Add($newOpt)
    foreach ($oo in $oldOpts) { [void]$optList.Add($oo) }
    $d["options"] = $optList.ToArray()

    # Insert new (name=0, ordinal=0) socket ahead of existing name=0 sockets,
    # shift every existing (name=0, ordinal=k) -> ordinal=k+1, and preserve all name!=0 sockets untouched.
    $newSocks = New-Object System.Collections.ArrayList
    $insertedNew = $false
    $shiftedCount = 0
    foreach ($os in @($d["outputSockets"])) {
        $st = $os["stamp"]
        if ([int]$st["name"] -eq 0) {
            if (-not $insertedNew) {
                $s0Stamp = New-StrDict; $s0Stamp['$type'] = "scnOutputSocketStamp"; $s0Stamp["name"] = 0; $s0Stamp["ordinal"] = 0
                $s0 = New-StrDict; $s0['$type'] = "scnOutputSocket"; $s0["destinations"] = $NewOptDestinations; $s0["stamp"] = $s0Stamp
                [void]$newSocks.Add($s0)
                $insertedNew = $true
            }
            $st["ordinal"] = ([int]$st["ordinal"]) + 1
            [void]$newSocks.Add($os)
            $shiftedCount++
        } else {
            [void]$newSocks.Add($os)
        }
    }
    if (-not $insertedNew -or $shiftedCount -ne $oldOpts.Count) {
        throw "Prepend-ChoiceOption on node [$($d['nodeId']['id'])] expected $($oldOpts.Count) shifted (name=0) socket(s), shifted $shiftedCount (insertedNew=$insertedNew)."
    }
    $d["outputSockets"] = $newSocks.ToArray()
}

function New-SceneFactsCondObj {
    param([PSCustomObject]$SCtx, [string]$FactName, [string]$ComparisonType, [int]$Value)
    $tHId = Alloc-SceneHandleId $SCtx
    $cHId = Alloc-SceneHandleId $SCtx
    $tData = New-StrDict
    $tData['$type'] = "questVarComparison_ConditionType"
    $tData["comparisonType"] = $ComparisonType
    $tData["factName"] = $FactName
    $tData["value"] = $Value
    $tWrap = New-StrDict; $tWrap["HandleId"] = $tHId; $tWrap["Data"] = $tData
    $cData = New-StrDict
    $cData['$type'] = "questFactsDBCondition"
    $cData["type"] = $tWrap
    $cWrap = New-StrDict; $cWrap["HandleId"] = $cHId; $cWrap["Data"] = $cData
    return $cWrap
}

function New-SceneLogicalAndCondObj {
    param([PSCustomObject]$SCtx, [object[]]$Conditions)
    $lHId = Alloc-SceneHandleId $SCtx
    $lData = New-StrDict
    $lData['$type'] = "questLogicalCondition"
    $lData["conditions"] = $Conditions
    $lData["operation"] = "AND"
    $lWrap = New-StrDict; $lWrap["HandleId"] = $lHId; $lWrap["Data"] = $lData
    return $lWrap
}

function Add-SceneConditionNode {
    param([PSCustomObject]$SCtx, $CondWrap, [object[]]$TrueDests, [object[]]$FalseDests)
    $nid = Alloc-SceneNodeId $SCtx
    $outerHId = Alloc-SceneHandleId $SCtx
    $innerHId = Alloc-SceneHandleId $SCtx
    $sCutHId = Alloc-SceneHandleId $SCtx
    $sInHId = Alloc-SceneHandleId $SCtx
    $sTrueHId = Alloc-SceneHandleId $SCtx
    $sFalseHId = Alloc-SceneHandleId $SCtx

    function Make-CSock($hid, $name, $type) {
        $sd = New-StrDict
        $sd['$type'] = "questSocketDefinition"
        $sd["connections"] = @()
        $sd["name"] = New-SceneCName $name
        $sd["type"] = $type
        $w = New-StrDict; $w["HandleId"] = $hid; $w["Data"] = $sd
        return $w
    }

    $qData = New-StrDict
    $qData['$type'] = "questConditionNodeDefinition"
    $qData["condition"] = $CondWrap
    $qData["id"] = $nid
    $qData["sockets"] = @(
        (Make-CSock $sCutHId "CutDestination" "CutDestination"),
        (Make-CSock $sInHId "In" "Input"),
        (Make-CSock $sTrueHId "True" "Output"),
        (Make-CSock $sFalseHId "False" "Output")
    )
    $qWrap = New-StrDict; $qWrap["HandleId"] = $innerHId; $qWrap["Data"] = $qData

    $stT = New-StrDict; $stT['$type'] = "scnOutputSocketStamp"; $stT["name"] = 0; $stT["ordinal"] = 0
    $osT = New-StrDict; $osT['$type'] = "scnOutputSocket"; $osT["destinations"] = $TrueDests; $osT["stamp"] = $stT
    $stF = New-StrDict; $stF['$type'] = "scnOutputSocketStamp"; $stF["name"] = 0; $stF["ordinal"] = 1
    $osF = New-StrDict; $osF['$type'] = "scnOutputSocket"; $osF["destinations"] = $FalseDests; $osF["stamp"] = $stF

    $nidObj = New-StrDict; $nidObj['$type'] = "scnNodeId"; $nidObj["id"] = $nid
    $scnData = New-StrDict
    $scnData['$type'] = "scnQuestNode"
    $scnData["ffStrategy"] = "automatic"
    $scnData["isockMappings"] = @((New-SceneCName "CutDestination"), (New-SceneCName "In"))
    $scnData["nodeId"] = $nidObj
    $scnData["osockMappings"] = @((New-SceneCName "True"), (New-SceneCName "False"))
    $scnData["outputSockets"] = @($osT, $osF)
    $scnData["questNode"] = $qWrap

    $outer = New-StrDict; $outer["HandleId"] = $outerHId; $outer["Data"] = $scnData
    $gList = New-Object System.Collections.ArrayList
    foreach ($gn in $SCtx.Doc["Data"]["RootChunk"]["sceneGraph"]["Data"]["graph"]) { [void]$gList.Add($gn) }
    [void]$gList.Add($outer)
    $SCtx.Doc["Data"]["RootChunk"]["sceneGraph"]["Data"]["graph"] = $gList.ToArray()
    return $nid
}

function Add-SceneDelayNode {
    param([PSCustomObject]$SCtx, [int]$Seconds, [int]$Milliseconds, [object[]]$Destinations)
    $tHId = Alloc-SceneHandleId $SCtx
    $cHId = Alloc-SceneHandleId $SCtx
    $tData = New-StrDict
    $tData['$type'] = "questRealtimeDelay_ConditionType"
    $tData["hours"] = 0
    $tData["miliseconds"] = $Milliseconds
    $tData["minutes"] = 0
    $tData["seconds"] = $Seconds
    $tWrap = New-StrDict; $tWrap["HandleId"] = $tHId; $tWrap["Data"] = $tData
    $cData = New-StrDict
    $cData['$type'] = "questTimeCondition"
    $cData["type"] = $tWrap
    $cWrap = New-StrDict; $cWrap["HandleId"] = $cHId; $cWrap["Data"] = $cData
    $pData = New-StrDict
    $pData['$type'] = "questPauseConditionNodeDefinition"
    $pData["condition"] = $cWrap
    return (Add-SceneQuestNode $SCtx $pData $Destinations)
}

function Add-SceneScreenplayLine {
    param(
        [PSCustomObject]$SCtx,
        [int]$LineId,
        [int]$SpeakerActorId,
        [int]$AddresseeActorId,
        [string]$LocRuid,
        [string]$VariantRuid,
        [string]$Text
    )
    $rc = $SCtx.Doc["Data"]["RootChunk"]
    $lines = New-Object System.Collections.ArrayList
    foreach ($l in $rc["screenplayStore"]["lines"]) {
        if ([int]$l["itemId"]["id"] -eq $LineId) {
            throw "Scene already contains screenplayLineId $LineId."
        }
        [void]$lines.Add($l)
    }
    $spObj = New-StrDict; $spObj['$type'] = "scnActorId"; $spObj["id"] = $SpeakerActorId
    $adObj = New-StrDict; $adObj['$type'] = "scnActorId"; $adObj["id"] = $AddresseeActorId
    $itObj = New-StrDict; $itObj['$type'] = "scnscreenplayItemId"; $itObj["id"] = $LineId
    $locObj = New-StrDict; $locObj['$type'] = "scnlocLocstringId"; $locObj["ruid"] = $LocRuid
    $mask = New-StrDict; $mask['$type'] = "scnGenderMask"; $mask["mask"] = 3
    $usage = New-StrDict; $usage['$type'] = "scnscreenplayLineUsage"; $usage["playerGenderMask"] = $mask
    $newLine = New-StrDict
    $newLine['$type'] = "scnscreenplayDialogLine"
    $newLine["addressee"] = $adObj
    $newLine["femaleLipsyncAnimationName"] = New-SceneCName "None"
    $newLine["itemId"] = $itObj
    $newLine["locstringId"] = $locObj
    $newLine["maleLipsyncAnimationName"] = New-SceneCName "None"
    $newLine["speaker"] = $spObj
    $newLine["usage"] = $usage
    [void]$lines.Add($newLine)
    $rc["screenplayStore"]["lines"] = $lines.ToArray()

    $vpList = New-Object System.Collections.ArrayList
    foreach ($vp in $rc["locStore"]["vpEntries"]) { [void]$vpList.Add($vp) }
    $vpeIndex = $vpList.Count
    $varId1 = New-StrDict; $varId1['$type'] = "scnlocVariantId"; $varId1["ruid"] = $VariantRuid
    $newVp = New-StrDict
    $newVp['$type'] = "scnlocLocStoreEmbeddedVariantPayloadEntry"
    $newVp["content"] = $Text
    $newVp["variantId"] = $varId1
    [void]$vpList.Add($newVp)
    $rc["locStore"]["vpEntries"] = $vpList.ToArray()

    $vdList = New-Object System.Collections.ArrayList
    foreach ($vd in $rc["locStore"]["vdEntries"]) { [void]$vdList.Add($vd) }
    $locId2 = New-StrDict; $locId2['$type'] = "scnlocLocstringId"; $locId2["ruid"] = $LocRuid
    $sig = New-StrDict; $sig['$type'] = "scnlocSignature"; $sig["val"] = "3"
    $varId2 = New-StrDict; $varId2['$type'] = "scnlocVariantId"; $varId2["ruid"] = $VariantRuid
    $newVd = New-StrDict
    $newVd['$type'] = "scnlocLocStoreEmbeddedVariantDescriptorEntry"
    $newVd["localeId"] = "db_db"
    $newVd["locstringId"] = $locId2
    $newVd["signature"] = $sig
    $newVd["variantId"] = $varId2
    $newVd["vpeIndex"] = $vpeIndex
    [void]$vdList.Add($newVd)
    $rc["locStore"]["vdEntries"] = $vdList.ToArray()
}

function Gate-SceneNodeOnFirstRun {
    param([PSCustomObject]$SCtx, [int]$TargetNodeId, [object[]]$FalseDests)
    $condWrap = New-SceneFactsCondObj $SCtx "edgerunners_mikoshi_first_done" "Equal" 0
    $gateId = Add-SceneConditionNode $SCtx $condWrap @((New-SceneInputSocketId $TargetNodeId 0 0)) $FalseDests
    $rewired = 0
    foreach ($gn in $SCtx.Doc["Data"]["RootChunk"]["sceneGraph"]["Data"]["graph"]) {
        $nd = $gn["Data"]
        if ([int]$nd["nodeId"]["id"] -eq $gateId) { continue }
        if ($nd.ContainsKey("outputSockets") -and $null -ne $nd["outputSockets"]) {
            foreach ($os in $nd["outputSockets"]) {
                foreach ($dst in $os["destinations"]) {
                    if ([int]$dst["nodeId"]["id"] -eq $TargetNodeId) {
                        $dst["nodeId"]["id"] = $gateId
                        $dst["isockStamp"]["name"] = 0
                        $dst["isockStamp"]["ordinal"] = 1
                        $rewired++
                    }
                }
            }
        }
    }
    if ($rewired -lt 1) {
        throw "Gate-SceneNodeOnFirstRun: found 0 incoming edges to target node [$TargetNodeId]."
    }
    return $gateId
}

try {
    Write-Host "=== Building Endgame Questphase Override Pack: Edgerunners2076_Endgame.archive ==="
    $ResolvedGameDir = Resolve-Cp2077GameDir -ExplicitDir $GameDir
    $GamedataArchive = Join-Path $ResolvedGameDir "archive\pc\content\basegame_4_gamedata.archive"
    $LangEnArchive = Join-Path $ResolvedGameDir "archive\pc\content\lang_en_text.archive"
    if (-not (Test-Path -LiteralPath $LangEnArchive -PathType Leaf)) {
        throw "Missing Cyberpunk 2077 localization archive: '$LangEnArchive'."
    }
    Write-Host "[1/5] Located read-only Cyberpunk 2077 archives: '$GamedataArchive' & '$LangEnArchive'."

    if (Test-Path -LiteralPath $WorkDir) {
        Remove-Item -LiteralPath $WorkDir -Recurse -Force
    }
    $UnbDir = Join-Path $WorkDir "unb"
    $SerDir = Join-Path $WorkDir "ser"
    $PatchDir = Join-Path $WorkDir "patched"
    $StageRoot = Join-Path $WorkDir "Edgerunners2076_Endgame"
    $VerifyDir = Join-Path $WorkDir "verify"
    New-Item -ItemType Directory -Path $UnbDir, $SerDir, $PatchDir, $StageRoot, $VerifyDir -Force | Out-Null

    $Cp2077Depot = "base\quest\cyberpunk2077.questphase"
    $Act1Depot = "base\quest\main_quests\part1\act_1.questphase"
    $FinalBoardsDepot = "base\quest\main_quests\epilogue\final_boards.questphase"
    $AfterlifeDepot = "base\quest\main_quests\part1\q115\q115_afterlife.questphase"
    $HanakoDepot = "base\quest\main_quests\part1\q115\phases\q115_00_hanako.questphase"
    $SmasherDepot = "base\quest\main_quests\part1\q115\phases\q115_solo_smasher.questphase"
    $MikoshiDepot = "base\quest\main_quests\part1\q115\phases\q115_solo_the_mikoshi.questphase"
    $DeathDepot = "base\quest\main_quests\part1\q115\phases\q115_death.questphase"
    $MikoshiSceneDepot = "base\quest\main_quests\part1\q115\scenes\q115_12d_mikoshi.scene"

    # Mikoshi overhaul targets (Patches K & L)
    $CyberspaceDepot = "base\quest\main_quests\part1\q116\phases\q116_cyberspace.questphase"
    $SoloNestDepot = "base\quest\main_quests\part1\q115\phases\q115_solo_nest.questphase"
    $NestSceneDepot = "base\quest\main_quests\part1\q115\scenes\q115_12c_tower_nest.scene"
    $NestSubDepot = "base\localization\en-us\subtitles\quest\q115\q115_12c_tower_nest.json"
    $NetrunnersSceneDepot = "base\quest\main_quests\part1\q115\scenes\q115_11_netrunners_nest.scene"
    $LobbySceneDepot = "base\quest\main_quests\part1\q115\scenes\q115_12b_tower_lobby.scene"

    # Epilogue opt-out targets (Patches F-I)
    $Q203SceneDepot = "base\quest\main_quests\epilogue\q203\scenes\q203_05_afterlife.scene"
    $Q203AfterlifeDepot = "base\quest\main_quests\epilogue\q203\phase\q203_afterlife.questphase"
    $Q203LegendDepot = "base\quest\main_quests\epilogue\q203\q203_legend.questphase"
    $Q204SceneDepot = "base\quest\main_quests\epilogue\q204\scenes\q204_09_bus_station.scene"
    $Q204DadSceneDepot = "base\quest\main_quests\epilogue\q204\scenes\q204_03_steves_dad.scene"
    $Q204CorridorDepot = "base\quest\main_quests\epilogue\q204\phases\q204_02_corridor.questphase"
    $Q204BusDepot = "base\quest\main_quests\epilogue\q204\phases\q204_05_bus_station.questphase"
    $Q204RebornDepot = "base\quest\main_quests\epilogue\q204\q204_reborn.questphase"
    $Q203SubDepot = "base\localization\en-us\subtitles\quest\q203\q203_05_afterlife.json"
    $Q204SubDepot = "base\localization\en-us\subtitles\quest\q204\q204_09_bus_station.json"
    $Q204DadSubDepot = "base\localization\en-us\subtitles\quest\q204\q204_03_steves_dad.json"

    Write-Host "[2/5] Unbundling vanilla cyberpunk2077, act_1, final_boards, q115/q116 + q203/q204 epilogue questphases, scenes & subtitles into TEMP..."
    $unbRegex = "base\\quest\\cyberpunk2077\.questphase$|part1\\act_1\.questphase$|epilogue\\final_boards\.questphase$|q115_afterlife\.questphase$|q115_00_hanako\.questphase$|q115_solo_smasher\.questphase$|q115_solo_the_mikoshi\.questphase$|q115_solo_nest\.questphase$|q115_death\.questphase$|q115\\scenes\\q115_12d_mikoshi\.scene$|q115\\scenes\\q115_12c_tower_nest\.scene$|q115\\scenes\\q115_11_netrunners_nest\.scene$|q115\\scenes\\q115_12b_tower_lobby\.scene$|q116\\phases\\q116_cyberspace\.questphase$|q203\\scenes\\q203_05_afterlife\.scene$|q203\\phase\\q203_afterlife\.questphase$|q203\\q203_legend\.questphase$|q204\\scenes\\q204_09_bus_station\.scene$|q204\\scenes\\q204_03_steves_dad\.scene$|q204\\phases\\q204_02_corridor\.questphase$|q204\\phases\\q204_05_bus_station\.questphase$|q204\\q204_reborn\.questphase$"
    Invoke-Wkit -Arguments @("unbundle", $GamedataArchive, "-o", $UnbDir, "-r", $unbRegex) | Out-Null
    Invoke-Wkit -Arguments @("unbundle", $LangEnArchive, "-o", $UnbDir, "-r", "subtitles\\quest\\q115\\q115_12c_tower_nest\.json$|subtitles\\quest\\q203\\q203_05_afterlife\.json$|subtitles\\quest\\q204\\q204_09_bus_station\.json$|subtitles\\quest\\q204\\q204_03_steves_dad\.json$") | Out-Null

    $Cp2077Raw = Join-Path $UnbDir $Cp2077Depot
    $Act1Raw = Join-Path $UnbDir $Act1Depot
    $FinalBoardsRaw = Join-Path $UnbDir $FinalBoardsDepot
    $AfterlifeRaw = Join-Path $UnbDir $AfterlifeDepot
    $HanakoRaw = Join-Path $UnbDir $HanakoDepot
    $SmasherRaw = Join-Path $UnbDir $SmasherDepot
    $MikoshiRaw = Join-Path $UnbDir $MikoshiDepot
    $DeathRaw = Join-Path $UnbDir $DeathDepot
    $MikoshiSceneRaw = Join-Path $UnbDir $MikoshiSceneDepot
    $CyberspaceRaw = Join-Path $UnbDir $CyberspaceDepot
    $SoloNestRaw = Join-Path $UnbDir $SoloNestDepot
    $NestSceneRaw = Join-Path $UnbDir $NestSceneDepot
    $NestSubRaw = Join-Path $UnbDir $NestSubDepot
    $NetrunnersSceneRaw = Join-Path $UnbDir $NetrunnersSceneDepot
    $LobbySceneRaw = Join-Path $UnbDir $LobbySceneDepot
    $Q203SceneRaw = Join-Path $UnbDir $Q203SceneDepot
    $Q203AfterlifeRaw = Join-Path $UnbDir $Q203AfterlifeDepot
    $Q203LegendRaw = Join-Path $UnbDir $Q203LegendDepot
    $Q204SceneRaw = Join-Path $UnbDir $Q204SceneDepot
    $Q204DadSceneRaw = Join-Path $UnbDir $Q204DadSceneDepot
    $Q204CorridorRaw = Join-Path $UnbDir $Q204CorridorDepot
    $Q204BusRaw = Join-Path $UnbDir $Q204BusDepot
    $Q204RebornRaw = Join-Path $UnbDir $Q204RebornDepot
    $Q203SubRaw = Join-Path $UnbDir $Q203SubDepot
    $Q204SubRaw = Join-Path $UnbDir $Q204SubDepot
    $Q204DadSubRaw = Join-Path $UnbDir $Q204DadSubDepot

    foreach ($pair in @(
        @($Cp2077Depot, $Cp2077Raw),
        @($Act1Depot, $Act1Raw),
        @($FinalBoardsDepot, $FinalBoardsRaw),
        @($AfterlifeDepot, $AfterlifeRaw),
        @($HanakoDepot, $HanakoRaw),
        @($SmasherDepot, $SmasherRaw),
        @($MikoshiDepot, $MikoshiRaw),
        @($DeathDepot, $DeathRaw),
        @($MikoshiSceneDepot, $MikoshiSceneRaw),
        @($CyberspaceDepot, $CyberspaceRaw),
        @($SoloNestDepot, $SoloNestRaw),
        @($NestSceneDepot, $NestSceneRaw),
        @($NestSubDepot, $NestSubRaw),
        @($NetrunnersSceneDepot, $NetrunnersSceneRaw),
        @($LobbySceneDepot, $LobbySceneRaw),
        @($Q203SceneDepot, $Q203SceneRaw),
        @($Q203AfterlifeDepot, $Q203AfterlifeRaw),
        @($Q203LegendDepot, $Q203LegendRaw),
        @($Q204SceneDepot, $Q204SceneRaw),
        @($Q204DadSceneDepot, $Q204DadSceneRaw),
        @($Q204CorridorDepot, $Q204CorridorRaw),
        @($Q204BusDepot, $Q204BusRaw),
        @($Q204RebornDepot, $Q204RebornRaw),
        @($Q203SubDepot, $Q203SubRaw),
        @($Q204SubDepot, $Q204SubRaw),
        @($Q204DadSubDepot, $Q204DadSubRaw)
    )) {
        if (-not (Test-Path -LiteralPath $pair[1])) { throw "Failed to extract '$($pair[0])'." }
    }

    foreach ($rawPath in @(
        $Cp2077Raw, $Act1Raw, $FinalBoardsRaw,
        $AfterlifeRaw, $HanakoRaw, $SmasherRaw, $MikoshiRaw, $DeathRaw, $MikoshiSceneRaw,
        $CyberspaceRaw, $SoloNestRaw, $NestSceneRaw, $NestSubRaw, $NetrunnersSceneRaw, $LobbySceneRaw,
        $Q203SceneRaw, $Q203AfterlifeRaw, $Q203LegendRaw,
        $Q204SceneRaw, $Q204DadSceneRaw, $Q204CorridorRaw, $Q204BusRaw, $Q204RebornRaw,
        $Q203SubRaw, $Q204SubRaw, $Q204DadSubRaw
    )) {
        Invoke-Wkit -Arguments @("convert", "serialize", $rawPath, "-o", $SerDir) | Out-Null
    }

    $Cp2077JsonPath = Join-Path $SerDir "cyberpunk2077.questphase.json"
    $Act1JsonPath = Join-Path $SerDir "act_1.questphase.json"
    $FinalBoardsJsonPath = Join-Path $SerDir "final_boards.questphase.json"
    $AfterlifeJsonPath = Join-Path $SerDir "q115_afterlife.questphase.json"
    $HanakoJsonPath = Join-Path $SerDir "q115_00_hanako.questphase.json"
    $SmasherJsonPath = Join-Path $SerDir "q115_solo_smasher.questphase.json"
    $MikoshiJsonPath = Join-Path $SerDir "q115_solo_the_mikoshi.questphase.json"
    $DeathJsonPath = Join-Path $SerDir "q115_death.questphase.json"
    $MikoshiSceneJsonPath = Join-Path $SerDir "q115_12d_mikoshi.scene.json"
    $CyberspaceJsonPath = Join-Path $SerDir "q116_cyberspace.questphase.json"
    $SoloNestJsonPath = Join-Path $SerDir "q115_solo_nest.questphase.json"
    $NestSceneJsonPath = Join-Path $SerDir "q115_12c_tower_nest.scene.json"
    $NestSubJsonPath = Join-Path $SerDir "q115_12c_tower_nest.json.json"
    $NetrunnersSceneJsonPath = Join-Path $SerDir "q115_11_netrunners_nest.scene.json"
    $LobbySceneJsonPath = Join-Path $SerDir "q115_12b_tower_lobby.scene.json"
    $Q203SceneJsonPath = Join-Path $SerDir "q203_05_afterlife.scene.json"
    $Q203AfterlifeJsonPath = Join-Path $SerDir "q203_afterlife.questphase.json"
    $Q203LegendJsonPath = Join-Path $SerDir "q203_legend.questphase.json"
    $Q204SceneJsonPath = Join-Path $SerDir "q204_09_bus_station.scene.json"
    $Q204DadSceneJsonPath = Join-Path $SerDir "q204_03_steves_dad.scene.json"
    $Q204CorridorJsonPath = Join-Path $SerDir "q204_02_corridor.questphase.json"
    $Q204BusJsonPath = Join-Path $SerDir "q204_05_bus_station.questphase.json"
    $Q204RebornJsonPath = Join-Path $SerDir "q204_reborn.questphase.json"
    $Q203SubJsonPath = Join-Path $SerDir "q203_05_afterlife.json.json"
    $Q204SubJsonPath = Join-Path $SerDir "q204_09_bus_station.json.json"
    $Q204DadSubJsonPath = Join-Path $SerDir "q204_03_steves_dad.json.json"

    # -------------------------------------------------------------------------
    # Patch A0: cyberpunk2077.questphase (Any-Act New + Existing Save Solo Entry)
    # -------------------------------------------------------------------------
    Write-Host "[3/5] Patching cyberpunk2077, act_1, final_boards, q115_afterlife, q115_00_hanako, q115_solo_smasher, q115_solo_the_mikoshi & q115_death..."
    $cpObj = Get-Content -LiteralPath $Cp2077JsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $cpCtx = Build-GraphContext $cpObj

    $cpN0 = Get-NodeById $cpCtx 0
    $cpN33 = Get-NodeById $cpCtx 33
    $cpN106 = Get-NodeById $cpCtx 106
    $cpN109 = Get-NodeById $cpCtx 109
    if ($null -eq $cpN0 -or $null -eq $cpN33 -or $null -eq $cpN106 -or $null -eq $cpN109) {
        throw "cyberpunk2077.questphase structural assertion failed: missing nodes [0], [33], [106], or [109]."
    }
    if ($cpN33.Data.phaseResource.DepotPath.'$value' -ne "base\quest\main_quests\part1\act_1.questphase") {
        throw "cyberpunk2077 [33] expected act_1.questphase, found '$($cpN33.Data.phaseResource.DepotPath.'$value')'."
    }
    $cp106OrigCond = Resolve-HandleObj $cpCtx $cpN106.Data.condition
    if ($null -eq $cp106OrigCond -or $cp106OrigCond.Data.'$type' -ne "questJournalCondition" -or $cp106OrigCond.Data.type.Data.path.Data.realPath -ne "ep1/quests/main_quest/q307_before_tomorrow") {
        throw "cyberpunk2077 [106] expected questJournalCondition on ep1/quests/main_quest/q307_before_tomorrow."
    }

    $cp0Out = Get-NodeSocket $cpCtx $cpN0 "Out" "Output"
    $cp106Out = Get-NodeSocket $cpCtx $cpN106 "Out" "Output"
    $cp109In = Get-NodeSocket $cpCtx $cpN109 "In" "Input"
    if ($null -eq $cp0Out -or $null -eq $cp106Out -or $null -eq $cp109In) {
        throw "cyberpunk2077.questphase missing expected sockets ([0].Out, [106].Out, or [109].In)."
    }

    # Add Input socket "InDirectSolo" on [33] (act_1.questphase)
    $cp33InDirectSolo = Add-SocketToNode $cpCtx $cpN33 "InDirectSolo" "Input"

    # New-save + replay handshake loop:
    # cpNewPauseNode (trigger==1) -> [33].InDirectSolo AND cpRearmWaitNode (trigger==2) -> cpNewPauseNode.In
    # Because re-arm waits for the A1 latch (trigger=2), it can never spin or double-launch.
    $cpNewPauseNode = New-PauseFactNode $cpCtx "edgerunners_trigger_direct_reaper" "Equal" 1
    $cpNewPauseId = [int]$cpNewPauseNode.Data.id
    $cpRearmWaitNode = New-PauseFactNode $cpCtx "edgerunners_trigger_direct_reaper" "Equal" 2
    $cpRearmWaitId = [int]$cpRearmWaitNode.Data.id
    Connect-Sockets $cpCtx $cp0Out (Get-NodeSocket $cpCtx $cpNewPauseNode "In" "Input")
    Connect-Sockets $cpCtx (Get-NodeSocket $cpCtx $cpNewPauseNode "Out" "Output") $cp33InDirectSolo
    Connect-Sockets $cpCtx (Get-NodeSocket $cpCtx $cpNewPauseNode "Out" "Output") (Get-NodeSocket $cpCtx $cpRearmWaitNode "In" "Input")
    Connect-Sockets $cpCtx (Get-NodeSocket $cpCtx $cpRearmWaitNode "Out" "Output") (Get-NodeSocket $cpCtx $cpNewPauseNode "In" "Input")

    # Reusable Faraday / Embers death-credits CR2W chain:
    # Opens MenuScenario_FinalBoards with forceOpenDuringFadeout = 1 automatically over death fadeout (zero Escape press required).
    $cpFaradayPauseNode = New-PauseFactNode $cpCtx "edgerunners_faraday_credits_trigger" "GreaterOrEqual" 1
    $cpFaradayPauseId = [int]$cpFaradayPauseNode.Data.id
    $cpFaradayResetFactNode = New-SetFactNode $cpCtx "edgerunners_faraday_credits_trigger" 0
    $cpFaradayResetFactId = [int]$cpFaradayResetFactNode.Data.id
    $cpFaradayFadeInNode = New-SetFadeInOutNode $cpCtx 1 0.3 0 0 0 255
    $cpFaradayFadeInId = [int]$cpFaradayFadeInNode.Data.id
    $cpFaradaySwitchScenarioNode = New-SwitchToScenarioNode $cpCtx "MenuScenario_FinalBoards" "None" 1 0 0
    $cpFaradaySwitchScenarioId = [int]$cpFaradaySwitchScenarioNode.Data.id

    Connect-Sockets $cpCtx $cp0Out (Get-NodeSocket $cpCtx $cpFaradayPauseNode "In" "Input")
    Connect-Sockets $cpCtx (Get-NodeSocket $cpCtx $cpFaradayPauseNode "Out" "Output") (Get-NodeSocket $cpCtx $cpFaradayResetFactNode "In" "Input")
    Connect-Sockets $cpCtx (Get-NodeSocket $cpCtx $cpFaradayResetFactNode "Out" "Output") (Get-NodeSocket $cpCtx $cpFaradayFadeInNode "In" "Input")
    Connect-Sockets $cpCtx (Get-NodeSocket $cpCtx $cpFaradayFadeInNode "Out" "Output") (Get-NodeSocket $cpCtx $cpFaradaySwitchScenarioNode "In" "Input")
    Connect-Sockets $cpCtx (Get-NodeSocket $cpCtx $cpFaradaySwitchScenarioNode "Out" "Output") (Get-NodeSocket $cpCtx $cpFaradayPauseNode "In" "Input")

    # Existing-save hook: wrap live waiting pause [106] (fed by [108] XOR from [0].Out / [82] / [95]) in
    # OR(q307_before_tomorrow, edgerunners_trigger_direct_reaper == 1, edgerunners_faraday_credits_trigger >= 1)
    $cp106ReaperCond = New-FactsConditionObj $cpCtx "edgerunners_trigger_direct_reaper" "Equal" 1
    $cp106FaradayCond = New-FactsConditionObj $cpCtx "edgerunners_faraday_credits_trigger" "GreaterOrEqual" 1
    $cpN106.Data.condition = New-LogicalConditionObj $cpCtx "OR" @($cp106OrigCond, $cp106ReaperCond, $cp106FaradayCond)

    $orig106Dsts = Detach-SocketAll $cpCtx $cp106Out
    if ($orig106Dsts.Count -ne 1 -or [string]$orig106Dsts[0].HandleId -ne [string]$cp109In.HandleId) {
        throw "cyberpunk2077 [106].Out expected 1 vanilla target ([109].In), found $($orig106Dsts.Count)."
    }
    $cp106CondNode = New-ConditionNode $cpCtx "edgerunners_trigger_direct_reaper" "Equal" 1
    $cp106CondId = [int]$cp106CondNode.Data.id
    $cp106FaradayCondNode = New-ConditionNode $cpCtx "edgerunners_faraday_credits_trigger" "GreaterOrEqual" 1
    $cp106FaradayCondId = [int]$cp106FaradayCondNode.Data.id
    # Re-arm clone of vanilla [106] so Phantom Liberty q307 Tower ending still fires [109] if played later
    $cp106RearmNode = New-PauseCustomConditionNode $cpCtx (New-JournalQuestConditionObj $cpCtx "ep1/quests/main_quest/q307_before_tomorrow" "Succeeded")
    $cp106RearmId = [int]$cp106RearmNode.Data.id

    Connect-Sockets $cpCtx $cp106Out (Get-NodeSocket $cpCtx $cp106CondNode "In" "Input")
    Connect-Sockets $cpCtx (Get-NodeSocket $cpCtx $cp106CondNode "True" "Output") $cp33InDirectSolo
    Connect-Sockets $cpCtx (Get-NodeSocket $cpCtx $cp106CondNode "True" "Output") (Get-NodeSocket $cpCtx $cpRearmWaitNode "In" "Input")
    Connect-Sockets $cpCtx (Get-NodeSocket $cpCtx $cp106CondNode "True" "Output") (Get-NodeSocket $cpCtx $cp106RearmNode "In" "Input")
    Connect-Sockets $cpCtx (Get-NodeSocket $cpCtx $cp106CondNode "True" "Output") (Get-NodeSocket $cpCtx $cpFaradayPauseNode "In" "Input")
    Connect-Sockets $cpCtx (Get-NodeSocket $cpCtx $cp106CondNode "False" "Output") (Get-NodeSocket $cpCtx $cp106FaradayCondNode "In" "Input")
    Connect-Sockets $cpCtx (Get-NodeSocket $cpCtx $cp106FaradayCondNode "True" "Output") (Get-NodeSocket $cpCtx $cpFaradayResetFactNode "In" "Input")
    Connect-Sockets $cpCtx (Get-NodeSocket $cpCtx $cp106FaradayCondNode "True" "Output") (Get-NodeSocket $cpCtx $cp106RearmNode "In" "Input")
    Connect-Sockets $cpCtx (Get-NodeSocket $cpCtx $cp106FaradayCondNode "True" "Output") (Get-NodeSocket $cpCtx $cpNewPauseNode "In" "Input")
    Connect-Sockets $cpCtx (Get-NodeSocket $cpCtx $cp106FaradayCondNode "False" "Output") (Get-NodeSocket $cpCtx $cp106RearmNode "In" "Input")
    Connect-Sockets $cpCtx (Get-NodeSocket $cpCtx $cp106RearmNode "Out" "Output") $cp109In

    # -------------------------------------------------------------------------
    # Patch A1: act_1.questphase + embedded [161] (Canonical Pre-q115 Solo Entry Pipeline)
    # -------------------------------------------------------------------------
    $a1Obj = Get-Content -LiteralPath $Act1JsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $a1Ctx = Build-GraphContext $a1Obj

    $a1N149 = Get-NodeById $a1Ctx 149
    $a1N161 = Get-NodeById $a1Ctx 161
    $a1N160 = Get-NodeById $a1Ctx 160
    if ($null -eq $a1N149 -or $null -eq $a1N161 -or $null -eq $a1N160 -or $null -eq $a1N161.Data.phaseGraph) {
        throw "act_1.questphase structural assertion failed: missing nodes [149], [160], or embedded [161]."
    }
    $a1_149Out1 = Get-NodeSocket $a1Ctx $a1N149 "Out1" "Output"
    $a1_161In1 = Get-NodeSocket $a1Ctx $a1N161 "In1" "Input"
    if ($null -eq $a1_149Out1 -or $null -eq $a1_161In1) {
        throw "act_1.questphase missing expected sockets ([149].Out1 or [161].In1)."
    }

    # Add InDirectSolo input node & wire -> [161].InDirectSolo
    $a1InDirectSoloNode = New-InputNode $a1Ctx "InDirectSolo"
    $a1InDirectSoloId = [int]$a1InDirectSoloNode.Data.id
    $a1_161InDirectSolo = Add-SocketToNode $a1Ctx $a1N161 "InDirectSolo" "Input"
    Connect-Sockets $a1Ctx (Get-NodeSocket $a1Ctx $a1InDirectSoloNode "Out" "Output") $a1_161InDirectSolo

    # Gate [149].Out1 -> [161].In1 on edgerunners_trigger_direct_reaper == 0 so Act 2 completion never double-starts q115_afterlife
    $orig149Dsts = Detach-SocketAll $a1Ctx $a1_149Out1
    if ($orig149Dsts.Count -ne 1 -or [string]$orig149Dsts[0].HandleId -ne [string]$a1_161In1.HandleId) {
        throw "act_1 [149].Out1 expected 1 vanilla target ([161].In1), found $($orig149Dsts.Count)."
    }
    $a1Gate149Node = New-ConditionNode $a1Ctx "edgerunners_trigger_direct_reaper" "Equal" 0
    $a1Gate149Id = [int]$a1Gate149Node.Data.id
    Connect-Sockets $a1Ctx $a1_149Out1 (Get-NodeSocket $a1Ctx $a1Gate149Node "In" "Input")
    Connect-Sockets $a1Ctx (Get-NodeSocket $a1Ctx $a1Gate149Node "True" "Output") $a1_161In1

    # Embedded [161] subgraph: InDirectSolo -> guards (trigger==1, q115_active==0) -> latch=2 -> q115_active=1 -> conditional q115_test_def_solo=1 -> CutControl([4]) -> [4].InSolo
    # q115_done == 0 gate intentionally removed + CutControl([4]) inserted so infinite Reaper replays tear down any prior epilogue instance cleanly.
    $a1SubCtx = Build-SubgraphContext $a1Ctx $a1N161.Data.phaseGraph
    $subN4 = Get-NodeById $a1SubCtx 4
    if ($null -eq $subN4 -or $subN4.Data.phaseResource.DepotPath.'$value' -ne "base\quest\main_quests\part1\q115\q115_afterlife.questphase") {
        throw "act_1 [161] embedded [4] expected q115_afterlife.questphase."
    }
    $sub4InSolo = Get-NodeSocket $a1SubCtx $subN4 "InSolo" "Input"
    $sub4CutDest = Get-NodeSocket $a1SubCtx $subN4 "CutDestination" "CutDestination"
    if ($null -eq $sub4InSolo -or $null -eq $sub4CutDest) {
        throw "act_1 [161] embedded [4] missing InSolo Input or CutDestination socket."
    }

    $subInDirectSoloNode = New-InputNode $a1SubCtx "InDirectSolo"
    $subInDirectSoloId = [int]$subInDirectSoloNode.Data.id
    $subGuardReaperNode = New-ConditionNode $a1SubCtx "edgerunners_trigger_direct_reaper" "Equal" 1
    $subGuardReaperId = [int]$subGuardReaperNode.Data.id
    $subGuardQ115ActiveNode = New-ConditionNode $a1SubCtx "q115_active" "Equal" 0
    $subGuardQ115ActiveId = [int]$subGuardQ115ActiveNode.Data.id
    $subLatchUsedNode = New-SetFactNode $a1SubCtx "edgerunners_trigger_direct_reaper" 2
    $subLatchUsedId = [int]$subLatchUsedNode.Data.id
    $subSetQ115ActiveNode = New-SetFactNode $a1SubCtx "q115_active" 1
    $subSetQ115ActiveId = [int]$subSetQ115ActiveNode.Data.id
    $subGuardSoloDefNode = New-ConditionNode $a1SubCtx "q115_test_def_solo" "Equal" 0
    $subGuardSoloDefId = [int]$subGuardSoloDefNode.Data.id
    $subSetSoloDefNode = New-SetFactNode $a1SubCtx "q115_test_def_solo" 1
    $subSetSoloDefId = [int]$subSetSoloDefNode.Data.id
    $subCutAfterlifeNode = New-CutControlNode $a1SubCtx
    $subCutAfterlifeId = [int]$subCutAfterlifeNode.Data.id

    Connect-Sockets $a1SubCtx (Get-NodeSocket $a1SubCtx $subInDirectSoloNode "Out" "Output") (Get-NodeSocket $a1SubCtx $subGuardReaperNode "In" "Input")
    Connect-Sockets $a1SubCtx (Get-NodeSocket $a1SubCtx $subGuardReaperNode "True" "Output") (Get-NodeSocket $a1SubCtx $subGuardQ115ActiveNode "In" "Input")
    Connect-Sockets $a1SubCtx (Get-NodeSocket $a1SubCtx $subGuardQ115ActiveNode "True" "Output") (Get-NodeSocket $a1SubCtx $subLatchUsedNode "In" "Input")
    Connect-Sockets $a1SubCtx (Get-NodeSocket $a1SubCtx $subLatchUsedNode "Out" "Output") (Get-NodeSocket $a1SubCtx $subSetQ115ActiveNode "In" "Input")
    Connect-Sockets $a1SubCtx (Get-NodeSocket $a1SubCtx $subSetQ115ActiveNode "Out" "Output") (Get-NodeSocket $a1SubCtx $subGuardSoloDefNode "In" "Input")
    Connect-Sockets $a1SubCtx (Get-NodeSocket $a1SubCtx $subGuardSoloDefNode "True" "Output") (Get-NodeSocket $a1SubCtx $subSetSoloDefNode "In" "Input")
    Connect-Sockets $a1SubCtx (Get-NodeSocket $a1SubCtx $subSetSoloDefNode "Out" "Output") (Get-NodeSocket $a1SubCtx $subCutAfterlifeNode "In" "Input")
    Connect-Sockets $a1SubCtx (Get-NodeSocket $a1SubCtx $subGuardSoloDefNode "False" "Output") (Get-NodeSocket $a1SubCtx $subCutAfterlifeNode "In" "Input")
    Connect-Sockets $a1SubCtx (Get-NodeSocket $a1SubCtx $subCutAfterlifeNode "CutSource" "CutSource") $sub4CutDest
    Connect-Sockets $a1SubCtx (Get-NodeSocket $a1SubCtx $subCutAfterlifeNode "Out" "Output") $sub4InSolo

    # -------------------------------------------------------------------------
    # Patch A: q115_afterlife.questphase (Direct Arasaka Tower Solo Assault Jump)
    # -------------------------------------------------------------------------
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

    # New node A2a: guard q115_test_def_solo == 0 so pre-set dev skip values (e.g. 3 -> q115_solo_smasher.In2) are preserved
    $aftSoloCheckHId = Alloc-HandleId $aftCtx
    $aftSoloCheckId = Alloc-NodeId $aftCtx
    $aftSoloCheckCut = New-SocketObj $aftCtx "CutDestination" "CutDestination"
    $aftSoloCheckIn = New-SocketObj $aftCtx "In" "Input"
    $aftSoloCheckTrue = New-SocketObj $aftCtx "True" "Output"
    $aftSoloCheckFalse = New-SocketObj $aftCtx "False" "Output"
    $aftSoloCheckNode = [PSCustomObject]@{
        HandleId = $aftSoloCheckHId
        Data = [PSCustomObject]@{
            '$type' = "questConditionNodeDefinition"
            condition = New-FactsConditionObj $aftCtx "q115_test_def_solo" "Equal" 0
            id = $aftSoloCheckId
            sockets = @($aftSoloCheckCut, $aftSoloCheckIn, $aftSoloCheckTrue, $aftSoloCheckFalse)
        }
    }
    Add-GraphNode $aftCtx $aftSoloCheckNode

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
    Connect-Sockets $aftCtx $aftMarkUsedOut $aftSoloCheckIn
    Connect-Sockets $aftCtx $aftSoloCheckTrue $setSoloIn
    Connect-Sockets $aftCtx $setSoloOut $cutIn
    Connect-Sockets $aftCtx $aftSoloCheckFalse $cutIn
    Connect-Sockets $aftCtx $cutSrc $aft69CutDest
    Connect-Sockets $aftCtx $cutOut $closeHanakoInactive
    Connect-Sockets $aftCtx $closeHanakoOut $aft70InSolo

    # -------------------------------------------------------------------------
    # Patch A3: q115_afterlife.questphase (Clean Repeat-Raid Exit Cut & Free-Roam Restore)
    # -------------------------------------------------------------------------
    $aftInSoloNode = $null
    foreach ($n in @($aftCtx.GraphObj.Data.nodes)) {
        if ($n.Data.'$type' -eq "questInputNodeDefinition" -and $n.Data.socketName.'$value' -eq "InSolo") {
            $aftInSoloNode = $n
            break
        }
    }
    if ($null -eq $aftInSoloNode) {
        throw "q115_afterlife.questphase structural assertion failed: missing InSolo input node."
    }
    $aftInSoloNodeId = [int]$aftInSoloNode.Data.id
    $aftInSoloNodeOut = Get-NodeSocket $aftCtx $aftInSoloNode "Out" "Output"
    $aft70CutDest = Get-NodeSocket $aftCtx $aftN70 "CutDestination" "CutDestination"
    if ($null -eq $aftInSoloNodeOut -or $null -eq $aft70CutDest) {
        throw "q115_afterlife.questphase missing expected sockets (InSolo.Out or [70].CutDestination)."
    }

    $aftRaidExtractPauseNode = New-PauseFactNode $aftCtx "edgerunners_reaper_raid_extract_done" "Equal" 1
    $aftRaidExtractPauseId = [int]$aftRaidExtractPauseNode.Data.id
    $aftRaidExtractPauseIn = Get-NodeSocket $aftCtx $aftRaidExtractPauseNode "In" "Input"
    $aftRaidExtractPauseOut = Get-NodeSocket $aftCtx $aftRaidExtractPauseNode "Out" "Output"

    $aftRaidExtractGuardNode = New-ConditionNode $aftCtx "edgerunners_reaper_raid_extract_done" "Equal" 1
    $aftRaidExtractGuardId = [int]$aftRaidExtractGuardNode.Data.id
    $aftRaidExtractLatchNode = New-SetFactNode $aftCtx "edgerunners_reaper_raid_extract_done" 2
    $aftRaidExtractLatchId = [int]$aftRaidExtractLatchNode.Data.id

    $aftRaidCut70Node = New-CutControlNode $aftCtx
    $aftRaidCut70Id = [int]$aftRaidCut70Node.Data.id
    $aftRaidCut70Src = Get-NodeSocket $aftCtx $aftRaidCut70Node "CutSource" "CutSource"

    $aftRaidRestoreNodes = @(
        $aftRaidExtractLatchNode,
        $aftRaidCut70Node,
        (New-TimePauseNode $aftCtx 0 "q115_ripperdoc"),
        (New-ContentTokenUnblockNode $aftCtx),
        (New-RemoveAllRestrictionsNode $aftCtx "q115_solo_tower_lobby"),
        (New-RemoveAllRestrictionsNode $aftCtx "q115_hanako_scene"),
        (New-RemoveAllRestrictionsNode $aftCtx "default"),
        (New-CrowdEnableNode $aftCtx "q115_solo_lobby_elevator"),
        (New-SetTierNode $aftCtx "Tier1_FullGameplay" 0),
        (New-SetTier2WalkTypeNode $aftCtx "Normal"),
        (New-TogglePrefabVariantsNode $aftCtx "#loc_arasaka_tower" @("mikoshi_port_bottom") 0),
        (New-TogglePrefabVariantsNode $aftCtx "#loc_arasaka_tower_devices_nest" @("q115_normal_elevator") 1),
        (New-TogglePrefabVariantsNode $aftCtx "#loc_arasaka_tower_devices_nest" @("q115_solo_elevator") 0),
        (New-JournalEntryNode $aftCtx "quests/meta/09_solo" "gameJournalQuest" 0 0),
        (New-SetFactNode $aftCtx "air_traffic_off" 0),
        (New-SetFactNode $aftCtx "block_death_menu" 0),
        (New-SetFactNode $aftCtx "q115_solo_health_tick_fx" 0),
        (New-SetFactNode $aftCtx "q115_active" 0),
        (New-SetFactNode $aftCtx "q115_test_def_solo" 0),
        (New-SetFactNode $aftCtx "edgerunners_mikoshi_raid_phase" 0)
    )

    # Tap ALL solo entry paths feeding [70].InSolo in parallel into the repeat-raid exit pause barrier
    Connect-Sockets $aftCtx $aftInSoloNodeOut $aftRaidExtractPauseIn
    Connect-Sockets $aftCtx $closeHanakoOut $aftRaidExtractPauseIn
    Connect-Sockets $aftCtx $aft69OutSolo $aftRaidExtractPauseIn
    Connect-Sockets $aftCtx $aftRaidExtractPauseOut (Get-NodeSocket $aftCtx $aftRaidExtractGuardNode "In" "Input")
    Connect-Sockets $aftCtx $aftRaidCut70Src $aft70CutDest
    [void](Connect-LinearChain $aftCtx (Get-NodeSocket $aftCtx $aftRaidExtractGuardNode "True" "Output") $aftRaidRestoreNodes)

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
    $han40In = Get-NodeSocket $hanCtx $hanN40 "In" "Input"
    $han40Out = Get-NodeSocket $hanCtx $hanN40 "Out" "Output"
    if ($null -eq $han3CutDest -or $null -eq $han36In1 -or $null -eq $han40In -or $null -eq $han40Out) {
        throw "q115_00_hanako.questphase missing expected sockets ([3].CutDestination, [36].In1, [40].In, or [40].Out)."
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

    # New node H4a (True): guard q115_test_def_solo == 0 so pre-set dev skip values (e.g. 3 -> q115_solo_smasher.In2) are preserved
    $hanSoloCheckHId = Alloc-HandleId $hanCtx
    $hanSoloCheckId = Alloc-NodeId $hanCtx
    $hanSoloCheckCut = New-SocketObj $hanCtx "CutDestination" "CutDestination"
    $hanSoloCheckIn = New-SocketObj $hanCtx "In" "Input"
    $hanSoloCheckTrue = New-SocketObj $hanCtx "True" "Output"
    $hanSoloCheckFalse = New-SocketObj $hanCtx "False" "Output"
    $hanSoloCheckNode = [PSCustomObject]@{
        HandleId = $hanSoloCheckHId
        Data = [PSCustomObject]@{
            '$type' = "questConditionNodeDefinition"
            condition = New-FactsConditionObj $hanCtx "q115_test_def_solo" "Equal" 0
            id = $hanSoloCheckId
            sockets = @($hanSoloCheckCut, $hanSoloCheckIn, $hanSoloCheckTrue, $hanSoloCheckFalse)
        }
    }
    Add-GraphNode $hanCtx $hanSoloCheckNode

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

    # Faraday / Embers existing-save death-credits chain spliced onto hanCond.False:
    # hanFaradayCond (edgerunners_faraday_credits_trigger >= 1):
    #   False -> [36].In1 (exact vanilla Meet Hanako at Embers)
    #   True  -> reset trigger=0 -> reset im_sorry_little_one=0 -> fadeIn(1, 0.3) -> MenuScenario_FinalBoards(forceOpenDuringFadeout=1) -> [40].In
    $hanFaradayCondNode = New-ConditionNode $hanCtx "edgerunners_faraday_credits_trigger" "GreaterOrEqual" 1
    $hanFaradayCondId = [int]$hanFaradayCondNode.Data.id
    $hanFaradayResetTrigNode = New-SetFactNode $hanCtx "edgerunners_faraday_credits_trigger" 0
    $hanFaradayResetTrigId = [int]$hanFaradayResetTrigNode.Data.id
    $hanFaradayResetImSorryNode = New-SetFactNode $hanCtx "im_sorry_little_one" 0
    $hanFaradayResetImSorryId = [int]$hanFaradayResetImSorryNode.Data.id
    $hanFaradayFadeInNode = New-SetFadeInOutNode $hanCtx 1 0.3 0 0 0 255
    $hanFaradayFadeInId = [int]$hanFaradayFadeInNode.Data.id
    $hanFaradaySwitchNode = New-SwitchToScenarioNode $hanCtx "MenuScenario_FinalBoards" "None" 1 0 0
    $hanFaradaySwitchId = [int]$hanFaradaySwitchNode.Data.id

    # Wire [40].Out -> hanCond; False -> hanFaradayCond (False -> [36].In1, True -> Faraday CR2W credits -> [40].In);
    # True -> markUsed -> cut([3]) -> soloCheck -> (setSolo) -> closeHanako -> OutSolo
    Connect-Sockets $hanCtx $han40Out $hanCondIn
    Connect-Sockets $hanCtx $hanCondFalse (Get-NodeSocket $hanCtx $hanFaradayCondNode "In" "Input")
    Connect-Sockets $hanCtx (Get-NodeSocket $hanCtx $hanFaradayCondNode "False" "Output") $han36In1
    Connect-Sockets $hanCtx (Get-NodeSocket $hanCtx $hanFaradayCondNode "True" "Output") (Get-NodeSocket $hanCtx $hanFaradayResetTrigNode "In" "Input")
    Connect-Sockets $hanCtx (Get-NodeSocket $hanCtx $hanFaradayResetTrigNode "Out" "Output") (Get-NodeSocket $hanCtx $hanFaradayResetImSorryNode "In" "Input")
    Connect-Sockets $hanCtx (Get-NodeSocket $hanCtx $hanFaradayResetImSorryNode "Out" "Output") (Get-NodeSocket $hanCtx $hanFaradayFadeInNode "In" "Input")
    Connect-Sockets $hanCtx (Get-NodeSocket $hanCtx $hanFaradayFadeInNode "Out" "Output") (Get-NodeSocket $hanCtx $hanFaradaySwitchNode "In" "Input")
    Connect-Sockets $hanCtx (Get-NodeSocket $hanCtx $hanFaradaySwitchNode "Out" "Output") $han40In
    Connect-Sockets $hanCtx $hanCondTrue $hanMarkUsedIn
    Connect-Sockets $hanCtx $hanMarkUsedOut $hanCutIn
    Connect-Sockets $hanCtx $hanCutSrc $han3CutDest
    Connect-Sockets $hanCtx $hanCutOut $hanSoloCheckIn
    Connect-Sockets $hanCtx $hanSoloCheckTrue $hanSetSoloIn
    Connect-Sockets $hanCtx $hanSetSoloOut $hanCloseInactive
    Connect-Sockets $hanCtx $hanSoloCheckFalse $hanCloseInactive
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

    # New node B2 (True branch): dedicated isolated prefab toggle (mikoshi_port_bottom=1, alt_emitters=1, q116_04_mikoshi_intro=1; NO smasher_first_door_blocker!)
    $prefabHId = Alloc-HandleId $smCtx
    $prefabId = Alloc-NodeId $smCtx
    $prefabTypeHId = Alloc-HandleId $smCtx
    $prefabCut = New-SocketObj $smCtx "CutDestination" "CutDestination"
    $prefabIn = New-SocketObj $smCtx "In" "Input"
    $prefabOut = New-SocketObj $smCtx "Out" "Output"
    $mikoshiGameplayPrefabRef = '$/03_night_city/#c_city_center/corpo_plaza/#loc_arasaka_tower/loc_arasaka_tower_mikoshi_port_prefab5Y7BSJY/loc_arasaka_tower_mikoshi_port_gameplay_prefabVZEVRAI'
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
                        },
                        [PSCustomObject]@{
                            '$type' = "questTogglePrefabVariant_NodeTypeParams"
                            prefabNodeRef = [PSCustomObject]@{ '$type' = "NodeRef"; '$storage' = "string"; '$value' = $mikoshiGameplayPrefabRef }
                            variantStates = @(
                                [PSCustomObject]@{
                                    '$type' = "questVariantState"
                                    name = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "q116_04_mikoshi_intro" }
                                    show = 1
                                }
                            )
                        },
                        [PSCustomObject]@{
                            '$type' = "questTogglePrefabVariant_NodeTypeParams"
                            prefabNodeRef = [PSCustomObject]@{ '$type' = "NodeRef"; '$storage' = "string"; '$value' = "#q116_pr_mikoshi_new" }
                            variantStates = @(
                                [PSCustomObject]@{
                                    '$type' = "questVariantState"
                                    name = [PSCustomObject]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "smasher_first_door_blocker" }
                                    show = 0
                                }
                            )
                        }
                    )
                }
            }
        }
    }
    Add-GraphNode $smCtx $prefabNode

    # Gate #loc_arasaka_tower_devices_mikoshi[alt_emitters=1] on edgerunners_mikoshi_first_done == 0
    $smAltFdGate = New-ConditionNode $smCtx "edgerunners_mikoshi_first_done" "Equal" 0
    $smAltFdGateId = [int]$smAltFdGate.Data.id
    $smAltEmittersNode = New-TogglePrefabVariantsNode $smCtx "#loc_arasaka_tower_devices_mikoshi" @("alt_emitters") 1
    $smAltEmittersId = [int]$smAltEmittersNode.Data.id

    # New node B3 (True branch): dedicated isolated setFact (q116_smasher_defeated = 1)
    $setDefeatedNode = New-SetFactNode $smCtx "q116_smasher_defeated" 1
    $setDefeatedIn = Get-NodeSocket $smCtx $setDefeatedNode "In" "Input"
    $setDefeatedOut = Get-NodeSocket $smCtx $setDefeatedNode "Out" "Output"

    # New nodes B4a..B4f (True branch): ForceUnseal + ForceOpen on #q116_dvc_smasher_lockdown_gate, #q116_dvc_smasher_lockdown_gate_002,
    # and first-run-gated (edgerunners_mikoshi_first_done == 0) #q116_dvc_mikoshi_room_door
    $unsealGate1Node = New-DoorActionNode $smCtx "#q116_dvc_smasher_lockdown_gate" "ForceUnseal"
    $unsealGate1In = Get-NodeSocket $smCtx $unsealGate1Node "In" "Input"
    $unsealGate1Out = Get-NodeSocket $smCtx $unsealGate1Node "Out" "Output"

    $openGate1Node = New-DoorActionNode $smCtx "#q116_dvc_smasher_lockdown_gate" "ForceOpen"
    $openGate1In = Get-NodeSocket $smCtx $openGate1Node "In" "Input"
    $openGate1Out = Get-NodeSocket $smCtx $openGate1Node "Out" "Output"

    $unsealGateNode = New-DoorActionNode $smCtx "#q116_dvc_smasher_lockdown_gate_002" "ForceUnseal"
    $unsealGateIn = Get-NodeSocket $smCtx $unsealGateNode "In" "Input"
    $unsealGateOut = Get-NodeSocket $smCtx $unsealGateNode "Out" "Output"

    $openGateNode = New-DoorActionNode $smCtx "#q116_dvc_smasher_lockdown_gate_002" "ForceOpen"
    $openGateIn = Get-NodeSocket $smCtx $openGateNode "In" "Input"
    $openGateOut = Get-NodeSocket $smCtx $openGateNode "Out" "Output"

    $smDoorFdGate = New-ConditionNode $smCtx "edgerunners_mikoshi_first_done" "Equal" 0
    $smDoorFdGateId = [int]$smDoorFdGate.Data.id
    $unsealDoorNode = New-DoorActionNode $smCtx "#q116_dvc_mikoshi_room_door" "ForceUnseal"
    $unsealDoorIn = Get-NodeSocket $smCtx $unsealDoorNode "In" "Input"
    $unsealDoorOut = Get-NodeSocket $smCtx $unsealDoorNode "Out" "Output"

    $openDoorNode = New-DoorActionNode $smCtx "#q116_dvc_mikoshi_room_door" "ForceOpen"
    $openDoorIn = Get-NodeSocket $smCtx $openDoorNode "In" "Input"
    $openDoorOut = Get-NodeSocket $smCtx $openDoorNode "Out" "Output"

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
    Connect-Sockets $smCtx $condTrue (Get-NodeSocket $smCtx $smAltFdGate "In" "Input")
    Connect-Sockets $smCtx (Get-NodeSocket $smCtx $smAltFdGate "True" "Output") (Get-NodeSocket $smCtx $smAltEmittersNode "In" "Input")
    Connect-Sockets $smCtx $prefabOut $setDefeatedIn
    Connect-Sockets $smCtx $setDefeatedOut $unsealGate1In
    Connect-Sockets $smCtx $unsealGate1Out $openGate1In
    Connect-Sockets $smCtx $openGate1Out $unsealGateIn
    Connect-Sockets $smCtx $unsealGateOut $openGateIn
    Connect-Sockets $smCtx $openGateOut (Get-NodeSocket $smCtx $smDoorFdGate "In" "Input")
    Connect-Sockets $smCtx (Get-NodeSocket $smCtx $smDoorFdGate "True" "Output") $unsealDoorIn
    Connect-Sockets $smCtx $unsealDoorOut $openDoorIn
    Connect-Sockets $smCtx $openDoorOut $jDoneSucceeded
    Connect-Sockets $smCtx (Get-NodeSocket $smCtx $smDoorFdGate "False" "Output") $jDoneSucceeded
    Connect-Sockets $smCtx $jDoneOut $sm1In

    # -------------------------------------------------------------------------
    # Patch C: q115_solo_the_mikoshi.questphase (Late-Streaming Safe Door Unseal/Open)
    # -------------------------------------------------------------------------
    $mikObj = Get-Content -LiteralPath $MikoshiJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $mikCtx = Build-GraphContext $mikObj

    $mikN0 = Get-NodeById $mikCtx 0
    if ($null -eq $mikN0 -or $mikN0.Data.'$type' -ne "questInputNodeDefinition") {
        throw "q115_solo_the_mikoshi.questphase structural assertion failed: missing input node [0]."
    }
    $mik0Out = Get-NodeSocket $mikCtx $mikN0 "Out" "Output"
    if ($null -eq $mik0Out) {
        throw "q115_solo_the_mikoshi.questphase missing expected socket [0].Out."
    }

    # New node C1: parallel non-blocking condition (edgerunners_smasher_defeated == 1); False branch no-op
    $mikCondHId = Alloc-HandleId $mikCtx
    $mikCondId = Alloc-NodeId $mikCtx
    $mikCondCut = New-SocketObj $mikCtx "CutDestination" "CutDestination"
    $mikCondIn = New-SocketObj $mikCtx "In" "Input"
    $mikCondTrue = New-SocketObj $mikCtx "True" "Output"
    $mikCondFalse = New-SocketObj $mikCtx "False" "Output"
    $mikCondNode = [PSCustomObject]@{
        HandleId = $mikCondHId
        Data = [PSCustomObject]@{
            '$type' = "questConditionNodeDefinition"
            condition = New-FactsConditionObj $mikCtx "edgerunners_smasher_defeated" "Equal" 1
            id = $mikCondId
            sockets = @($mikCondCut, $mikCondIn, $mikCondTrue, $mikCondFalse)
        }
    }
    Add-GraphNode $mikCtx $mikCondNode

    # Parallel loading-guarded branch 0: #q116_dvc_smasher_lockdown_gate
    $mikWaitGate1Node = New-NodeLoadingPauseNode $mikCtx "#q116_dvc_smasher_lockdown_gate"
    $mikWaitGate1In = Get-NodeSocket $mikCtx $mikWaitGate1Node "In" "Input"
    $mikWaitGate1Out = Get-NodeSocket $mikCtx $mikWaitGate1Node "Out" "Output"
    $mikUnsealGate1Node = New-DoorActionNode $mikCtx "#q116_dvc_smasher_lockdown_gate" "ForceUnseal"
    $mikUnsealGate1In = Get-NodeSocket $mikCtx $mikUnsealGate1Node "In" "Input"
    $mikUnsealGate1Out = Get-NodeSocket $mikCtx $mikUnsealGate1Node "Out" "Output"
    $mikOpenGate1Node = New-DoorActionNode $mikCtx "#q116_dvc_smasher_lockdown_gate" "ForceOpen"
    $mikOpenGate1In = Get-NodeSocket $mikCtx $mikOpenGate1Node "In" "Input"

    # Parallel loading-guarded branch 1: #q116_dvc_smasher_lockdown_gate_002
    $mikWaitGateNode = New-NodeLoadingPauseNode $mikCtx "#q116_dvc_smasher_lockdown_gate_002"
    $mikWaitGateIn = Get-NodeSocket $mikCtx $mikWaitGateNode "In" "Input"
    $mikWaitGateOut = Get-NodeSocket $mikCtx $mikWaitGateNode "Out" "Output"
    $mikUnsealGateNode = New-DoorActionNode $mikCtx "#q116_dvc_smasher_lockdown_gate_002" "ForceUnseal"
    $mikUnsealGateIn = Get-NodeSocket $mikCtx $mikUnsealGateNode "In" "Input"
    $mikUnsealGateOut = Get-NodeSocket $mikCtx $mikUnsealGateNode "Out" "Output"
    $mikOpenGateNode = New-DoorActionNode $mikCtx "#q116_dvc_smasher_lockdown_gate_002" "ForceOpen"
    $mikOpenGateIn = Get-NodeSocket $mikCtx $mikOpenGateNode "In" "Input"

    # Parallel loading-guarded branch 2: #q116_dvc_mikoshi_room_door (gated on edgerunners_mikoshi_first_done == 0)
    $mikDoorFdGate = New-ConditionNode $mikCtx "edgerunners_mikoshi_first_done" "Equal" 0
    $mikDoorFdGateId = [int]$mikDoorFdGate.Data.id
    $mikWaitDoorNode = New-NodeLoadingPauseNode $mikCtx "#q116_dvc_mikoshi_room_door"
    $mikWaitDoorIn = Get-NodeSocket $mikCtx $mikWaitDoorNode "In" "Input"
    $mikWaitDoorOut = Get-NodeSocket $mikCtx $mikWaitDoorNode "Out" "Output"
    $mikUnsealDoorNode = New-DoorActionNode $mikCtx "#q116_dvc_mikoshi_room_door" "ForceUnseal"
    $mikUnsealDoorIn = Get-NodeSocket $mikCtx $mikUnsealDoorNode "In" "Input"
    $mikUnsealDoorOut = Get-NodeSocket $mikCtx $mikUnsealDoorNode "Out" "Output"
    $mikOpenDoorNode = New-DoorActionNode $mikCtx "#q116_dvc_mikoshi_room_door" "ForceOpen"
    $mikOpenDoorIn = Get-NodeSocket $mikCtx $mikOpenDoorNode "In" "Input"

    # Parallel prefab toggle: ensure #loc_arasaka_tower[mikoshi_port_bottom=1] is loaded on In1 entry
    $mikPrefabHId = Alloc-HandleId $mikCtx
    $mikPrefabId = Alloc-NodeId $mikCtx
    $mikPrefabTypeHId = Alloc-HandleId $mikCtx
    $mikPrefabCut = New-SocketObj $mikCtx "CutDestination" "CutDestination"
    $mikPrefabIn = New-SocketObj $mikCtx "In" "Input"
    $mikPrefabOut = New-SocketObj $mikCtx "Out" "Output"
    $mikPrefabNode = [PSCustomObject]@{
        HandleId = $mikPrefabHId
        Data = [PSCustomObject]@{
            '$type' = "questWorldDataManagerNodeDefinition"
            id = $mikPrefabId
            sockets = @($mikPrefabCut, $mikPrefabIn, $mikPrefabOut)
            type = [PSCustomObject]@{
                HandleId = $mikPrefabTypeHId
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
    Add-GraphNode $mikCtx $mikPrefabNode

    # Parallel bidirectional Smasher sync: if vanilla Mikoshi Smasher was defeated (q116_smasher_defeated == 1),
    # sync back to edgerunners_smasher_defeated = 1 so Corpo Plaza & future Reaper runs stay consistent.
    $mikSyncCondNode = New-ConditionNode $mikCtx "q116_smasher_defeated" "Equal" 1
    $mikSyncCondId = [int]$mikSyncCondNode.Data.id
    $mikSyncSetNode = New-SetFactNode $mikCtx "edgerunners_smasher_defeated" 1
    $mikSyncSetId = [int]$mikSyncSetNode.Data.id

    # -------------------------------------------------------------------------
    # Patch C2: q115_solo_the_mikoshi.questphase (First-Run Marker & Repeat-Run Bypass)
    # -------------------------------------------------------------------------
    # 1) Splice SetFact(edgerunners_first_escape_phase = 1) onto vanilla completion chain [27].Out -> [22].In (before [11] mikoshi_out)
    # (Arms 1st-run Cyberspace + post-Cyberspace fight-out; edgerunners_mikoshi_first_done is set later at peak white flash.)
    $mikN27 = Get-NodeById $mikCtx 27
    if ($null -eq $mikN27) {
        throw "q115_solo_the_mikoshi.questphase structural assertion failed: missing node [27]."
    }
    $mik27Out = Get-NodeSocket $mikCtx $mikN27 "Out" "Output"
    if ($null -eq $mik27Out) {
        throw "q115_solo_the_mikoshi.questphase missing expected socket [27].Out."
    }
    $mik27OrigDsts = Detach-SocketAll $mikCtx $mik27Out
    if ($mik27OrigDsts.Count -lt 1) {
        throw "q115_solo_the_mikoshi.questphase [27].Out expected >= 1 vanilla outgoing edge."
    }
    $mikSetFirstDoneNode = New-SetFactNode $mikCtx "edgerunners_first_escape_phase" 1
    $mikSetFirstDoneId = [int]$mikSetFirstDoneNode.Data.id
    $mikClearPossNode = New-SetPossesionNode $mikCtx "Default"
    $mikClearPossId = [int]$mikClearPossNode.Data.id
    $mikClearPossFactNode = New-SetFactNode $mikCtx "isPlayerPossessedByJohnny" 0
    $mikClearPossFactId = [int]$mikClearPossFactNode.Data.id
    $mik27Tail = Connect-LinearChain $mikCtx $mik27Out @($mikSetFirstDoneNode, $mikClearPossNode, $mikClearPossFactNode)
    foreach ($dstSock in $mik27OrigDsts) {
        Connect-Sockets $mikCtx $mik27Tail $dstSock
    }

    # 2) Gate vanilla [0].Out -> [1].Active & [13].q115_12d_to_mikoshi_in on edgerunners_mikoshi_first_done == 0
    $mik0OrigDsts = Detach-SocketAll $mikCtx $mik0Out
    if ($mik0OrigDsts.Count -lt 2) {
        throw "q115_solo_the_mikoshi.questphase [0].Out expected >= 2 vanilla outgoing edges ([1], [13]), found $($mik0OrigDsts.Count)."
    }
    $mikFirstGate0Node = New-ConditionNode $mikCtx "edgerunners_mikoshi_first_done" "Equal" 0
    $mikFirstGate0Id = [int]$mikFirstGate0Node.Data.id
    $mikPhase0GuardNode = New-ConditionNode $mikCtx "edgerunners_mikoshi_raid_phase" "Equal" 0
    $mikPhase0GuardId = [int]$mikPhase0GuardNode.Data.id
    $mikSetPhase1Node = New-SetFactNode $mikCtx "edgerunners_mikoshi_raid_phase" 1
    $mikSetPhase1Id = [int]$mikSetPhase1Node.Data.id

    Connect-Sockets $mikCtx $mik0Out (Get-NodeSocket $mikCtx $mikFirstGate0Node "In" "Input")
    foreach ($dstSock in $mik0OrigDsts) {
        Connect-Sockets $mikCtx (Get-NodeSocket $mikCtx $mikFirstGate0Node "True" "Output") $dstSock
    }
    Connect-Sockets $mikCtx (Get-NodeSocket $mikCtx $mikFirstGate0Node "False" "Output") (Get-NodeSocket $mikCtx $mikPhase0GuardNode "In" "Input")
    Connect-Sockets $mikCtx (Get-NodeSocket $mikCtx $mikPhase0GuardNode "True" "Output") (Get-NodeSocket $mikCtx $mikSetPhase1Node "In" "Input")

    # 3) Gate [18].Out -> [13] (dev In2 path) on edgerunners_mikoshi_first_done == 0
    $mikN18 = Get-NodeById $mikCtx 18
    $mikFirstGate18Id = -1
    if ($null -ne $mikN18) {
        $mik18Out = Get-NodeSocket $mikCtx $mikN18 "Out" "Output"
        if ($null -ne $mik18Out -and @($mik18Out.Data.connections).Count -gt 0) {
            $mik18OrigDsts = Detach-SocketAll $mikCtx $mik18Out
            $mikFirstGate18Node = New-ConditionNode $mikCtx "edgerunners_mikoshi_first_done" "Equal" 0
            $mikFirstGate18Id = [int]$mikFirstGate18Node.Data.id
            Connect-Sockets $mikCtx $mik18Out (Get-NodeSocket $mikCtx $mikFirstGate18Node "In" "Input")
            foreach ($dstSock in $mik18OrigDsts) {
                Connect-Sockets $mikCtx (Get-NodeSocket $mikCtx $mikFirstGate18Node "True" "Output") $dstSock
            }
        }
    }

    # 4) Defense-in-depth: gate [20].Out1 -> [14].q115_12d_mikoshi_room_in on edgerunners_mikoshi_first_done == 0
    $mikN20 = Get-NodeById $mikCtx 20
    if ($null -eq $mikN20) {
        throw "q115_solo_the_mikoshi.questphase structural assertion failed: missing XOR node [20]."
    }
    $mik20Out = Get-ConnectedOutputSocket $mikCtx $mikN20
    $mik20OrigDsts = Detach-SocketAll $mikCtx $mik20Out
    $mikFirstGate20Node = New-ConditionNode $mikCtx "edgerunners_mikoshi_first_done" "Equal" 0
    $mikFirstGate20Id = [int]$mikFirstGate20Node.Data.id
    Connect-Sockets $mikCtx $mik20Out (Get-NodeSocket $mikCtx $mikFirstGate20Node "In" "Input")
    foreach ($dstSock in $mik20OrigDsts) {
        Connect-Sockets $mikCtx (Get-NodeSocket $mikCtx $mikFirstGate20Node "True" "Output") $dstSock
    }

    # Tap [0].Out in parallel for Patch C (Smasher sync, mikoshi_port_bottom=1, door unseal/open)
    Connect-Sockets $mikCtx $mik0Out $mikCondIn
    Connect-Sockets $mikCtx $mik0Out (Get-NodeSocket $mikCtx $mikSyncCondNode "In" "Input")
    Connect-Sockets $mikCtx (Get-NodeSocket $mikCtx $mikSyncCondNode "True" "Output") (Get-NodeSocket $mikCtx $mikSyncSetNode "In" "Input")
    Connect-Sockets $mikCtx $mikCondTrue $mikPrefabIn
    Connect-Sockets $mikCtx $mikCondTrue $mikWaitGate1In
    Connect-Sockets $mikCtx $mikWaitGate1Out $mikUnsealGate1In
    Connect-Sockets $mikCtx $mikUnsealGate1Out $mikOpenGate1In
    Connect-Sockets $mikCtx $mikCondTrue $mikWaitGateIn
    Connect-Sockets $mikCtx $mikWaitGateOut $mikUnsealGateIn
    Connect-Sockets $mikCtx $mikUnsealGateOut $mikOpenGateIn
    Connect-Sockets $mikCtx $mikCondTrue (Get-NodeSocket $mikCtx $mikDoorFdGate "In" "Input")
    Connect-Sockets $mikCtx (Get-NodeSocket $mikCtx $mikDoorFdGate "True" "Output") $mikWaitDoorIn
    Connect-Sockets $mikCtx $mikWaitDoorOut $mikUnsealDoorIn
    Connect-Sockets $mikCtx $mikUnsealDoorOut $mikOpenDoorIn

    # -------------------------------------------------------------------------
    # Patch D: q115_death.questphase (In-Tower Reaper Dev Skip to Mikoshi Floor)
    # -------------------------------------------------------------------------
    $deathObj = Get-Content -LiteralPath $DeathJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $deathCtx = Build-GraphContext $deathObj

    $deathN22 = Get-NodeById $deathCtx 22
    $deathN36 = Get-NodeById $deathCtx 36
    $deathN26 = Get-NodeById $deathCtx 26
    $deathN27 = Get-NodeById $deathCtx 27
    $deathN28 = Get-NodeById $deathCtx 28
    if ($null -eq $deathN22 -or $null -eq $deathN36 -or $null -eq $deathN26 -or $null -eq $deathN27 -or $null -eq $deathN28) {
        throw "q115_death.questphase structural assertion failed: missing nodes [22], [36], [26], [27], or [28]."
    }
    if ($deathN26.Data.phaseResource.DepotPath.'$value' -ne "base\quest\main_quests\part1\q115\phases\q115_solo_lobby.questphase") {
        throw "q115_death [26] expected q115_solo_lobby.questphase, found '$($deathN26.Data.phaseResource.DepotPath.'$value')'."
    }
    if ($deathN27.Data.phaseResource.DepotPath.'$value' -ne "base\quest\main_quests\part1\q115\phases\q115_solo_nest.questphase") {
        throw "q115_death [27] expected q115_solo_nest.questphase, found '$($deathN27.Data.phaseResource.DepotPath.'$value')'."
    }
    if ($deathN28.Data.phaseResource.DepotPath.'$value' -ne "base\quest\main_quests\part1\q115\phases\q115_solo_smasher.questphase") {
        throw "q115_death [28] expected q115_solo_smasher.questphase, found '$($deathN28.Data.phaseResource.DepotPath.'$value')'."
    }

    $death22Out = Get-NodeSocket $deathCtx $deathN22 "Out" "Output"
    $death36Out = Get-NodeSocket $deathCtx $deathN36 "Out" "Output"
    $death26CutDest = Get-NodeSocket $deathCtx $deathN26 "CutDestination" "CutDestination"
    $death27CutDest = Get-NodeSocket $deathCtx $deathN27 "CutDestination" "CutDestination"
    $death28In2 = Get-NodeSocket $deathCtx $deathN28 "In2" "Input"
    if ($null -eq $death22Out -or $null -eq $death36Out -or $null -eq $death26CutDest -or $null -eq $death27CutDest -or $null -eq $death28In2) {
        throw "q115_death.questphase missing expected sockets ([22].Out, [36].Out, [26].CutDestination, [27].CutDestination, or [28].In2)."
    }

    # New node D1: questPauseConditionNodeDefinition (edgerunners_dev_skip_to_mikoshi == 1)
    $deathPauseHId = Alloc-HandleId $deathCtx
    $deathPauseId = Alloc-NodeId $deathCtx
    $deathPauseCut = New-SocketObj $deathCtx "CutDestination" "CutDestination"
    $deathPauseIn = New-SocketObj $deathCtx "In" "Input"
    $deathPauseOut = New-SocketObj $deathCtx "Out" "Output"
    $deathPauseNode = [PSCustomObject]@{
        HandleId = $deathPauseHId
        Data = [PSCustomObject]@{
            '$type' = "questPauseConditionNodeDefinition"
            condition = New-FactsConditionObj $deathCtx "edgerunners_dev_skip_to_mikoshi" "Equal" 1
            id = $deathPauseId
            sockets = @($deathPauseCut, $deathPauseIn, $deathPauseOut)
        }
    }
    Add-GraphNode $deathCtx $deathPauseNode

    # New node D1b: at-most-once guard (edgerunners_dev_skip_to_mikoshi == 1 -> setFact = 2)
    $deathGuardHId = Alloc-HandleId $deathCtx
    $deathGuardId = Alloc-NodeId $deathCtx
    $deathGuardCut = New-SocketObj $deathCtx "CutDestination" "CutDestination"
    $deathGuardIn = New-SocketObj $deathCtx "In" "Input"
    $deathGuardTrue = New-SocketObj $deathCtx "True" "Output"
    $deathGuardFalse = New-SocketObj $deathCtx "False" "Output"
    $deathGuardNode = [PSCustomObject]@{
        HandleId = $deathGuardHId
        Data = [PSCustomObject]@{
            '$type' = "questConditionNodeDefinition"
            condition = New-FactsConditionObj $deathCtx "edgerunners_dev_skip_to_mikoshi" "Equal" 1
            id = $deathGuardId
            sockets = @($deathGuardCut, $deathGuardIn, $deathGuardTrue, $deathGuardFalse)
        }
    }
    Add-GraphNode $deathCtx $deathGuardNode

    # New node D2: questFactsDBManagerNodeDefinition (edgerunners_dev_skip_to_mikoshi = 2)
    $deathMarkUsedNode = New-SetFactNode $deathCtx "edgerunners_dev_skip_to_mikoshi" 2
    $deathMarkUsedIn = Get-NodeSocket $deathCtx $deathMarkUsedNode "In" "Input"
    $deathMarkUsedOut = Get-NodeSocket $deathCtx $deathMarkUsedNode "Out" "Output"

    # New node D3: questFactsDBManagerNodeDefinition (edgerunners_smasher_defeated = 1)
    $deathSetSmasherNode = New-SetFactNode $deathCtx "edgerunners_smasher_defeated" 1
    $deathSetSmasherIn = Get-NodeSocket $deathCtx $deathSetSmasherNode "In" "Input"
    $deathSetSmasherOut = Get-NodeSocket $deathCtx $deathSetSmasherNode "Out" "Output"

    # New node D4: questCutControlNodeDefinition (cuts [26] q115_solo_lobby and [27] q115_solo_nest cleanly)
    $deathCutHId = Alloc-HandleId $deathCtx
    $deathCutId = Alloc-NodeId $deathCtx
    $deathCutDest = New-SocketObj $deathCtx "CutDestination" "CutDestination"
    $deathCutIn = New-SocketObj $deathCtx "In" "Input"
    $deathCutOut = New-SocketObj $deathCtx "Out" "Output"
    $deathCutSrc = New-SocketObj $deathCtx "CutSource" "CutSource"
    $deathCutNode = [PSCustomObject]@{
        HandleId = $deathCutHId
        Data = [PSCustomObject]@{
            '$type' = "questCutControlNodeDefinition"
            id = $deathCutId
            permanent = 0
            sockets = @($deathCutDest, $deathCutIn, $deathCutOut, $deathCutSrc)
        }
    }
    Add-GraphNode $deathCtx $deathCutNode

    # New node D5: questJournalNodeDefinition (marks quests/meta/09_solo/404/00b_find_way Inactive)
    $deathCloseLobbyObjNode = New-JournalEntryNode $deathCtx "quests/meta/09_solo/404/00b_find_way" "gameJournalQuestObjective" 0 0
    $deathCloseLobbyObjInactive = Get-NodeSocket $deathCtx $deathCloseLobbyObjNode "Inactive" "Input"
    $deathCloseLobbyObjOut = Get-NodeSocket $deathCtx $deathCloseLobbyObjNode "Out" "Output"

    # Wire parallel dev-skip branch off both [22].Out (In1) and [36].Out (In2) -> [28:q115_solo_smasher].In2
    Connect-Sockets $deathCtx $death22Out $deathPauseIn
    Connect-Sockets $deathCtx $death36Out $deathPauseIn
    Connect-Sockets $deathCtx $deathPauseOut $deathGuardIn
    Connect-Sockets $deathCtx $deathGuardTrue $deathMarkUsedIn
    Connect-Sockets $deathCtx $deathMarkUsedOut $deathSetSmasherIn
    Connect-Sockets $deathCtx $deathSetSmasherOut $deathCutIn
    Connect-Sockets $deathCtx $deathCutSrc $death26CutDest
    Connect-Sockets $deathCtx $deathCutSrc $death27CutDest
    Connect-Sockets $deathCtx $deathCutOut $deathCloseLobbyObjInactive
    Connect-Sockets $deathCtx $deathCloseLobbyObjOut $death28In2

    # -------------------------------------------------------------------------
    # Patch D2: q115_death.questphase (Reaper Death -> SetFact edgerunners_reaper_death_credits = 1)
    # -------------------------------------------------------------------------
    $deathN30 = Get-NodeById $deathCtx 30
    $deathN46 = Get-NodeById $deathCtx 46
    if ($null -eq $deathN30 -or $null -eq $deathN46 -or $deathN46.Data.socketName.'$value' -ne "dead_out") {
        throw "q115_death.questphase structural assertion failed: missing [30] or [46] (dead_out)."
    }
    $death30Out1 = Get-NodeSocket $deathCtx $deathN30 "Out1" "Output"
    $death46In = Get-NodeSocket $deathCtx $deathN46 "In" "Input"
    if ($null -eq $death30Out1 -or $null -eq $death46In) {
        throw "q115_death.questphase missing expected sockets ([30].Out1 or [46].In)."
    }
    $origDeath30Dsts = Detach-SocketAll $deathCtx $death30Out1
    if ($origDeath30Dsts.Count -ne 1 -or [string]$origDeath30Dsts[0].HandleId -ne [string]$death46In.HandleId) {
        throw "q115_death [30].Out1 expected 1 vanilla target ([46].In), found $($origDeath30Dsts.Count)."
    }
    $deathSetReaperCredNode = New-SetFactNode $deathCtx "edgerunners_reaper_death_credits" 1
    $deathSetReaperCredId = [int]$deathSetReaperCredNode.Data.id
    Connect-Sockets $deathCtx $death30Out1 (Get-NodeSocket $deathCtx $deathSetReaperCredNode "In" "Input")
    Connect-Sockets $deathCtx (Get-NodeSocket $deathCtx $deathSetReaperCredNode "Out" "Output") $death46In

    # -------------------------------------------------------------------------
    # Patch J: final_boards.questphase embedded [12] (Suppress Voicemails on Reaper Death)
    # -------------------------------------------------------------------------
    $fbObj = Get-Content -LiteralPath $FinalBoardsJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $fbCtx = Build-GraphContext $fbObj
    $fbN12 = Get-NodeById $fbCtx 12
    if ($null -eq $fbN12 -or $null -eq $fbN12.Data.phaseGraph) {
        throw "final_boards.questphase structural assertion failed: missing embedded Q115 node [12]."
    }
    $fbSubCtx = Build-SubgraphContext $fbCtx $fbN12.Data.phaseGraph
    foreach ($reqFbId in @(48, 64, 52, 68, 75, 60, 76, 71, 66)) {
        if ($null -eq (Get-NodeById $fbSubCtx $reqFbId)) {
            throw "final_boards.questphase embedded [12] missing expected node [$reqFbId]."
        }
    }
    $fbN60 = Get-NodeById $fbSubCtx 60
    $fbN68 = Get-NodeById $fbSubCtx 68
    $fbN75 = Get-NodeById $fbSubCtx 75
    $fbN76 = Get-NodeById $fbSubCtx 76
    $fb68Out = Get-NodeSocket $fbSubCtx $fbN68 "Out" "Output"
    $fb75Out = Get-NodeSocket $fbSubCtx $fbN75 "Out" "Output"
    $fb60In1 = Get-NodeSocket $fbSubCtx $fbN60 "In1" "Input"
    $fb60Prefetch = Get-NodeSocket $fbSubCtx $fbN60 "Prefetch" "Input"
    $fb76In = Get-NodeSocket $fbSubCtx $fbN76 "In" "Input"
    if ($null -eq $fb68Out -or $null -eq $fb75Out -or $null -eq $fb60In1 -or $null -eq $fb60Prefetch -or $null -eq $fb76In) {
        throw "final_boards.questphase embedded [12] missing expected sockets ([68].Out, [75].Out, [60].In1, [60].Prefetch, or [76].In)."
    }

    # Gate [68].Out -> [60].In1 on edgerunners_reaper_death_credits == 0 while preserving [68].Out -> [76].In untouched
    $origFb68Dsts = Detach-SocketAll $fbSubCtx $fb68Out
    $fb68Had60 = $false; $fb68Had76 = $false
    foreach ($ds in $origFb68Dsts) {
        if ([string]$ds.HandleId -eq [string]$fb60In1.HandleId) { $fb68Had60 = $true }
        elseif ([string]$ds.HandleId -eq [string]$fb76In.HandleId) { $fb68Had76 = $true }
    }
    if ($origFb68Dsts.Count -ne 2 -or -not ($fb68Had60 -and $fb68Had76)) {
        throw "final_boards [12]/[68].Out expected 2 vanilla targets ([60].In1, [76].In), found $($origFb68Dsts.Count)."
    }
    $fbCond68Node = New-ConditionNode $fbSubCtx "edgerunners_reaper_death_credits" "Equal" 0
    $fbCond68Id = [int]$fbCond68Node.Data.id
    Connect-Sockets $fbSubCtx $fb68Out $fb76In
    Connect-Sockets $fbSubCtx $fb68Out (Get-NodeSocket $fbSubCtx $fbCond68Node "In" "Input")
    Connect-Sockets $fbSubCtx (Get-NodeSocket $fbSubCtx $fbCond68Node "True" "Output") $fb60In1

    # Gate [75].Out -> [60].Prefetch on edgerunners_reaper_death_credits == 0
    $origFb75Dsts = Detach-SocketAll $fbSubCtx $fb75Out
    if ($origFb75Dsts.Count -ne 1 -or [string]$origFb75Dsts[0].HandleId -ne [string]$fb60Prefetch.HandleId) {
        throw "final_boards [12]/[75].Out expected 1 vanilla target ([60].Prefetch), found $($origFb75Dsts.Count)."
    }
    $fbCond75Node = New-ConditionNode $fbSubCtx "edgerunners_reaper_death_credits" "Equal" 0
    $fbCond75Id = [int]$fbCond75Node.Data.id
    Connect-Sockets $fbSubCtx $fb75Out (Get-NodeSocket $fbSubCtx $fbCond75Node "In" "Input")
    Connect-Sockets $fbSubCtx (Get-NodeSocket $fbSubCtx $fbCond75Node "True" "Output") $fb60Prefetch

    # -------------------------------------------------------------------------
    # Patch E: q115_12d_mikoshi.scene (Cut Vanilla Alt Speech Lines; Keep Spawn/FX/Door/Jack-In Intact)
    # -------------------------------------------------------------------------
    $sceneObj = Get-Content -LiteralPath $MikoshiSceneJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $sceneGraph = @($sceneObj.Data.RootChunk.sceneGraph.Data.graph)
    $altNode157 = $null
    $altNode170 = $null
    foreach ($sn in $sceneGraph) {
        $snid = [int]$sn.Data.nodeId.id
        if ($snid -eq 157) { $altNode157 = $sn }
        elseif ($snid -eq 170) { $altNode170 = $sn }
    }
    if ($null -eq $altNode157 -or $null -eq $altNode170) {
        throw "q115_12d_mikoshi.scene structural assertion failed: missing section node 157 or 170."
    }
    if ($altNode157.Data.'$type' -ne "scnSectionNode" -or $altNode170.Data.'$type' -ne "scnSectionNode") {
        throw "q115_12d_mikoshi.scene structural assertion failed: nodes 157/170 expected scnSectionNode."
    }

    $node157RemovedIds = New-Object System.Collections.Generic.List[int]
    $node157HasVLine2305 = $false
    $node157Kept = New-Object System.Collections.ArrayList
    foreach ($ev in @($altNode157.Data.events)) {
        if ($ev.Data.'$type' -eq "scnDialogLineEvent") {
            $lid = [int]$ev.Data.screenplayLineId.id
            if ($lid -in @(2561, 2817, 3073)) {
                $node157RemovedIds.Add($lid) | Out-Null
                continue
            }
            if ($lid -eq 2305) {
                $node157HasVLine2305 = $true
            }
        }
        [void]$node157Kept.Add($ev)
    }
    if ($node157RemovedIds.Count -ne 3 -or -not $node157HasVLine2305) {
        throw "q115_12d_mikoshi.scene node 157 assertion failed (removed=$($node157RemovedIds -join ','), hasVLine2305=$node157HasVLine2305)."
    }
    $altNode157.Data.events = @($node157Kept)

    $node170RemovedIds = New-Object System.Collections.Generic.List[int]
    $node170Kept = New-Object System.Collections.ArrayList
    foreach ($ev in @($altNode170.Data.events)) {
        if ($ev.Data.'$type' -eq "scnDialogLineEvent") {
            $lid = [int]$ev.Data.screenplayLineId.id
            if ($lid -eq 4097) {
                $node170RemovedIds.Add($lid) | Out-Null
                continue
            }
        }
        [void]$node170Kept.Add($ev)
    }
    if ($node170RemovedIds.Count -ne 1) {
        throw "q115_12d_mikoshi.scene node 170 assertion failed (removed=$($node170RemovedIds -join ','))."
    }
    $altNode170.Data.events = @($node170Kept)

    # -------------------------------------------------------------------------
    # Patch E2: q115_12d_mikoshi.scene (Remove Coughing / Swaying / Fall-on-Knees While Preserving [346] Timing)
    # -------------------------------------------------------------------------
    $e2Node150 = $null
    $e2Node346 = $null
    $e2Node458 = $null
    foreach ($sn in $sceneGraph) {
        $snid = [int]$sn.Data.nodeId.id
        if ($snid -eq 150) { $e2Node150 = $sn }
        elseif ($snid -eq 346) { $e2Node346 = $sn }
        elseif ($snid -eq 458) { $e2Node458 = $sn }
    }
    if ($null -eq $e2Node150 -or $null -eq $e2Node346 -or $null -eq $e2Node458) {
        throw "q115_12d_mikoshi.scene Patch E2 structural assertion failed: missing node 150, 346, or 458."
    }

    function Remove-SceneNodeDestinations {
        param($SceneNode, [int[]]$DropIds)
        $removed = New-Object System.Collections.Generic.List[int]
        foreach ($sock in @($SceneNode.Data.outputSockets)) {
            $keptDsts = New-Object System.Collections.ArrayList
            foreach ($dst in @($sock.destinations)) {
                $did = [int]$dst.nodeId.id
                if ($did -in $DropIds) {
                    $removed.Add($did) | Out-Null
                    continue
                }
                [void]$keptDsts.Add($dst)
            }
            $sock.destinations = @($keptDsts)
        }
        return $removed
    }

    $e2Rm150 = Remove-SceneNodeDestinations $e2Node150 @(816, 426)
    if (($e2Rm150 -notcontains 816) -or ($e2Rm150 -notcontains 426)) {
        throw "q115_12d_mikoshi.scene Patch E2 failed to detach [150] -> [816]/[426] (removed=$($e2Rm150 -join ','))."
    }
    $e2Rm346 = Remove-SceneNodeDestinations $e2Node346 @(3761)
    if ($e2Rm346 -notcontains 3761) {
        throw "q115_12d_mikoshi.scene Patch E2 failed to detach [346] -> [3761] (removed=$($e2Rm346 -join ','))."
    }
    $e2Node346KeptEvents = New-Object System.Collections.ArrayList
    $e2Node346RemovedEvents = 0
    foreach ($ev in @($e2Node346.Data.events)) {
        $evType = [string]$ev.Data.'$type'
        if ($evType -eq "scnPlaySkAnimEvent" -or $evType -eq "scneventsCameraParamsEvent") {
            $e2Node346RemovedEvents++
            continue
        }
        [void]$e2Node346KeptEvents.Add($ev)
    }
    $e2Node346.Data.events = @($e2Node346KeptEvents)
    $e2Rm458 = Remove-SceneNodeDestinations $e2Node458 @(411, 553)
    if (($e2Rm458 -notcontains 411) -or ($e2Rm458 -notcontains 553)) {
        throw "q115_12d_mikoshi.scene Patch E2 failed to detach [458] -> [411]/[553] (removed=$($e2Rm458 -join ','))."
    }

    # Normalize HandleId/HandleRefId DFS document order (WolvenKit ReferenceResolver requires definitions before refs)
    $normCp = Normalize-HandleOrder $cpObj $cpCtx.Handles
    $normAct1 = Normalize-HandleOrder $a1Obj $a1Ctx.Handles
    $normFb = Normalize-HandleOrder $fbObj $fbCtx.Handles
    $normAft = Normalize-HandleOrder $aftObj $aftCtx.Handles
    $normHan = Normalize-HandleOrder $hanObj $hanCtx.Handles
    $normSm = Normalize-HandleOrder $smObj $smCtx.Handles
    $normMik = Normalize-HandleOrder $mikObj $mikCtx.Handles
    $normDeath = Normalize-HandleOrder $deathObj $deathCtx.Handles
    $normScene = Normalize-HandleOrder $sceneObj

    # -------------------------------------------------------------------------
    # Patch F: q203_05_afterlife.scene (Mr. Blue Eyes Standing Couch [369] Opt-Out; [440] Vanilla)
    # -------------------------------------------------------------------------
    Write-Host "       Patching q203/q204 epilogue scenes, questphases & subtitles (Patches F-I)..."
    $jss = New-FastJsonSerializer
    $optOutText = "Actually, I changed my mind."
    $q203OptRuid = "8076203000000000440"
    $q203OptVarRuid = "8076203000000001440"
    $q204Opt189Ruid = "8076204000000000189"
    $q204Opt189VarRuid = "8076204000000001189"
    $q204Opt191Ruid = "8076204000000000191"
    $q204Opt191VarRuid = "8076204000000001191"
    $q204DadOpt160Ruid = "8076204000000000160"
    $q204DadOpt160VarRuid = "8076204000000001160"

    $q203SceneDoc = $jss.DeserializeObject([System.IO.File]::ReadAllText($Q203SceneJsonPath, [System.Text.Encoding]::UTF8))
    $q203SCtx = Build-SceneDictContext $q203SceneDoc
    $q203Node440 = Get-SceneNodeById $q203SCtx 440
    if ($null -eq $q203Node440 -or $q203Node440["Data"]['$type'] -ne "scnChoiceNode" -or @($q203Node440["Data"]["options"]).Count -ne 1 -or [int]$q203Node440["Data"]["options"][0]["screenplayOptionId"]["id"] -ne 2818) {
        throw "q203_05_afterlife.scene structural assertion failed: expected vanilla scnChoiceNode [440] with single option 2818."
    }
    $q203Node369 = Get-SceneNodeById $q203SCtx 369
    if ($null -eq $q203Node369 -or $q203Node369["Data"]['$type'] -ne "scnChoiceNode") {
        throw "q203_05_afterlife.scene structural assertion failed: missing scnChoiceNode [369]."
    }
    if ([int]$q203Node369["Data"]["options"][0]["screenplayOptionId"]["id"] -ne 1026) {
        throw "q203_05_afterlife.scene [369] expected vanilla screenplayOptionId 1026."
    }
    Add-SceneScreenplayOption $q203SCtx 7426 $q203OptRuid $q203OptVarRuid $optOutText

    # New scnQuestNode: set edgerunners_q203_opt_out = 1 -> [1057]:1:0 (cancel lookAt) + [1246]:0:0 (cut trigger loops) + [246]:0:0 (Terminating scnEndNode)
    $q203SetType = New-StrDict
    $q203SetType['$type'] = "questSetVar_NodeType"
    $q203SetType["factName"] = "edgerunners_q203_opt_out"
    $q203SetType["setExactValue"] = 1
    $q203SetType["value"] = 1
    $q203SetTypeWrap = New-StrDict; $q203SetTypeWrap["HandleId"] = (Alloc-SceneHandleId $q203SCtx); $q203SetTypeWrap["Data"] = $q203SetType
    $q203SetQData = New-StrDict
    $q203SetQData['$type'] = "questFactsDBManagerNodeDefinition"
    $q203SetQData["type"] = $q203SetTypeWrap
    $q203SetFactNodeId = Add-SceneQuestNode $q203SCtx $q203SetQData @(
        (New-SceneInputSocketId 1057 1 0),
        (New-SceneInputSocketId 1246 0 0),
        (New-SceneInputSocketId 246 0 0)
    )
    Prepend-ChoiceOption $q203SCtx $q203Node369 7426 @(
        (New-SceneInputSocketId $q203SetFactNodeId 0 1)
    ) $null
    $q203SceneDoc = Normalize-SceneDictHandles $q203SceneDoc

    # -------------------------------------------------------------------------
    # Patch H1: q203_afterlife.questphase (Gate [135].Out on edgerunners_q203_opt_out >= 1)
    # -------------------------------------------------------------------------
    $q203AftObj = Get-Content -LiteralPath $Q203AfterlifeJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $q203AftCtx = Build-GraphContext $q203AftObj
    $q203Aft135 = Get-NodeById $q203AftCtx 135
    $q203Aft203 = Get-NodeById $q203AftCtx 203
    $q203Aft215 = Get-NodeById $q203AftCtx 215
    if ($null -eq $q203Aft135 -or $null -eq $q203Aft203 -or $null -eq $q203Aft215) {
        throw "q203_afterlife.questphase structural assertion failed: missing nodes [135], [203], or [215]."
    }
    $q203Aft135Out = Get-ConnectedOutputSocket $q203AftCtx $q203Aft135
    $q203Aft203In = Get-NodeSocket $q203AftCtx $q203Aft203 "In" "Input"
    $q203Aft215In = Get-NodeSocket $q203AftCtx $q203Aft215 "In" "Input"
    $q203AftOrigDsts = Detach-SocketAll $q203AftCtx $q203Aft135Out
    if ($q203AftOrigDsts.Count -ne 3) {
        throw "q203_afterlife [135].Out expected 3 vanilla targets ([203],[215],[1]), found $($q203AftOrigDsts.Count)."
    }

    $q203AftCond = New-ConditionNode $q203AftCtx "edgerunners_q203_opt_out" "GreaterOrEqual" 1
    $q203AftCondId = [int]$q203AftCond.Data.id
    Connect-Sockets $q203AftCtx $q203Aft135Out (Get-NodeSocket $q203AftCtx $q203AftCond "In" "Input")
    # False (vanilla) -> exact original targets ([203], [215], [1] Out1 -> q203_cosmos)
    $q203AftCondFalse = Get-NodeSocket $q203AftCtx $q203AftCond "False" "Output"
    foreach ($ds in $q203AftOrigDsts) { Connect-Sockets $q203AftCtx $q203AftCondFalse $ds }
    # True (opt-out) -> [203] audio mix + [215] lighting + unlock Afterlife doors + hide elevator blocker + close journal entries + set edgerunners_q203_opt_out = 2 (NO [1] Out1!)
    $q203AftCondTrue = Get-NodeSocket $q203AftCtx $q203AftCond "True" "Output"
    Connect-Sockets $q203AftCtx $q203AftCondTrue $q203Aft203In
    Connect-Sockets $q203AftCtx $q203AftCondTrue $q203Aft215In
    $q203AftDoneFact = New-SetFactNode $q203AftCtx "edgerunners_q203_opt_out" 2
    $q203AftDoneFactId = [int]$q203AftDoneFact.Data.id
    $q203AftCleanupNodes = @(
        (New-DoorActionNode $q203AftCtx "#q103_dvc_door_afterlife_main" "ForceUnlock"),
        (New-DoorActionNode $q203AftCtx "#q115_dvc_door_afterlife_front" "ForceUnlock"),
        (New-DoorActionNode $q203AftCtx "#q103_dvc_door_afterlife_bar_right" "ForceUnlock"),
        (New-DoorActionNode $q203AftCtx "#q103_dvc_door_afterlife_bar_left" "ForceUnlock"),
        (New-DoorActionNode $q203AftCtx "#q103_dvc_door_afterlife_bar_double" "ForceUnlock"),
        (New-ShowWorldNode $q203AftCtx "#q203_tr_collision_elevator_top_level" 0),
        (New-JournalEntryNode $q203AftCtx "quests/main_quest/epilogues/q203_legend/afterlife/enter_afterlife" "gameJournalQuestObjective" 0 0 3),
        (New-JournalEntryNode $q203AftCtx "quests/main_quest/epilogues/q203_legend/afterlife/meet_contact" "gameJournalQuestObjective" 0 0 3),
        (New-JournalEntryNode $q203AftCtx "quests/main_quest/epilogues/q203_legend/afterlife/drink" "gameJournalQuestObjective" 0 0 3),
        (New-JournalEntryNode $q203AftCtx "quests/main_quest/epilogues/q203_legend/afterlife/sit_with_blue_eye" "gameJournalQuestObjective" 0 0 3),
        (New-JournalEntryNode $q203AftCtx "quests/main_quest/epilogues/q203_legend/afterlife/talk_blue_eyes" "gameJournalQuestObjective" 0 0 3),
        $q203AftDoneFact
    )
    [void](Connect-LinearChain $q203AftCtx $q203AftCondTrue $q203AftCleanupNodes)
    $normQ203Aft = Normalize-HandleOrder $q203AftObj $q203AftCtx.Handles

    # -------------------------------------------------------------------------
    # Patch H2: q203_legend.questphase (Two-Stage Immediate Restore + Exit-Gated Afterlife Despawn; Dead-End)
    # -------------------------------------------------------------------------
    $q203LegObj = Get-Content -LiteralPath $Q203LegendJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $q203LegCtx = Build-GraphContext $q203LegObj
    $q203Leg11 = Get-NodeById $q203LegCtx 11
    $q203Leg16 = Get-NodeById $q203LegCtx 16
    $q203Leg5 = Get-NodeById $q203LegCtx 5
    $q203Leg6 = Get-NodeById $q203LegCtx 6
    if ($null -eq $q203Leg11 -or $null -eq $q203Leg16 -or $null -eq $q203Leg5 -or $null -eq $q203Leg6) {
        throw "q203_legend.questphase structural assertion failed: missing nodes [11], [16], [5], or [6]."
    }

    $q203LegPause = New-PauseFactNode $q203LegCtx "edgerunners_q203_opt_out" "GreaterOrEqual" 2
    $q203LegPauseId = [int]$q203LegPause.Data.id
    $q203LegGuard = New-ConditionNode $q203LegCtx "edgerunners_q203_opt_out" "Equal" 2
    $q203LegGuardId = [int]$q203LegGuard.Data.id
    $q203LegLatch = New-SetFactNode $q203LegCtx "edgerunners_q203_opt_out" 3
    $q203LegLatchId = [int]$q203LegLatch.Data.id

    # Stage A (Immediate): cut ONLY [6] (q203_cosmos) and restore freeroam without cutting [5] or despawning Mr. Blue Eyes yet.
    $q203LegCutCosmos = New-CutControlNode $q203LegCtx
    $q203LegCutCosmosId = [int]$q203LegCutCosmos.Data.id

    # Clear 1st-run cyberspace/escape/choice facts in parallel once q203_legend [11] actually starts
    $q203ClearCyberspace = New-SetFactNode $q203LegCtx "edgerunners_q116_cyberspace_active" 0
    $q203ClearCyberspaceId = [int]$q203ClearCyberspace.Data.id
    $q203ClearEscape = New-SetFactNode $q203LegCtx "edgerunners_first_escape_phase" 0
    $q203ClearEscapeId = [int]$q203ClearEscape.Data.id
    $q203ClearChoicePending = New-SetFactNode $q203LegCtx "edgerunners_mikoshi_choice_pending" 0
    $q203ClearChoicePendingId = [int]$q203ClearChoicePending.Data.id
    $q203ClearChoice = New-SetFactNode $q203LegCtx "edgerunners_mikoshi_choice" 0
    $q203ClearChoiceId = [int]$q203ClearChoice.Data.id
    $q203SetFirstDone = New-SetFactNode $q203LegCtx "edgerunners_mikoshi_first_done" 1
    $q203SetFirstDoneId = [int]$q203SetFirstDone.Data.id
    $q203ClearPossFact = New-SetFactNode $q203LegCtx "isPlayerPossessedByJohnny" 0
    $q203ClearPossFactId = [int]$q203ClearPossFact.Data.id
    Connect-Sockets $q203LegCtx (Get-NodeSocket $q203LegCtx $q203Leg11 "Out" "Output") (Get-NodeSocket $q203LegCtx $q203ClearCyberspace "In" "Input")
    Connect-Sockets $q203LegCtx (Get-NodeSocket $q203LegCtx $q203ClearCyberspace "Out" "Output") (Get-NodeSocket $q203LegCtx $q203ClearEscape "In" "Input")
    Connect-Sockets $q203LegCtx (Get-NodeSocket $q203LegCtx $q203ClearEscape "Out" "Output") (Get-NodeSocket $q203LegCtx $q203ClearChoicePending "In" "Input")
    Connect-Sockets $q203LegCtx (Get-NodeSocket $q203LegCtx $q203ClearChoicePending "Out" "Output") (Get-NodeSocket $q203LegCtx $q203ClearChoice "In" "Input")
    Connect-Sockets $q203LegCtx (Get-NodeSocket $q203LegCtx $q203ClearChoice "Out" "Output") (Get-NodeSocket $q203LegCtx $q203SetFirstDone "In" "Input")
    Connect-Sockets $q203LegCtx (Get-NodeSocket $q203LegCtx $q203SetFirstDone "Out" "Output") (Get-NodeSocket $q203LegCtx $q203ClearPossFact "In" "Input")

    Connect-Sockets $q203LegCtx (Get-NodeSocket $q203LegCtx $q203Leg11 "Out" "Output") (Get-NodeSocket $q203LegCtx $q203LegPause "In" "Input")
    Connect-Sockets $q203LegCtx (Get-NodeSocket $q203LegCtx $q203Leg16 "Out" "Output") (Get-NodeSocket $q203LegCtx $q203LegPause "In" "Input")
    Connect-Sockets $q203LegCtx (Get-NodeSocket $q203LegCtx $q203LegPause "Out" "Output") (Get-NodeSocket $q203LegCtx $q203LegGuard "In" "Input")
    Connect-Sockets $q203LegCtx (Get-NodeSocket $q203LegCtx $q203LegGuard "True" "Output") (Get-NodeSocket $q203LegCtx $q203LegLatch "In" "Input")
    Connect-Sockets $q203LegCtx (Get-NodeSocket $q203LegCtx $q203LegLatch "Out" "Output") (Get-NodeSocket $q203LegCtx $q203LegCutCosmos "In" "Input")
    Connect-Sockets $q203LegCtx (Get-NodeSocket $q203LegCtx $q203LegCutCosmos "CutSource" "CutSource") (Get-NodeSocket $q203LegCtx $q203Leg6 "CutDestination" "CutDestination")

    $q203LegStageAChain = @(
        (New-SetTierNode $q203LegCtx "Tier1_FullGameplay" 0),
        (New-SetTier2WalkTypeNode $q203LegCtx "Normal"),
        (New-TimePauseNode $q203LegCtx 0 "q203"),
        (New-ContentTokenUnblockNode $q203LegCtx),
        (New-RemoveAllRestrictionsNode $q203LegCtx "default"),
        (New-RemoveAllRestrictionsNode $q203LegCtx "q203"),
        (New-RemoveAllRestrictionsNode $q203LegCtx "q203_penthouse"),
        (New-RemoveAllRestrictionsNode $q203LegCtx "q203_legend"),
        (New-RemoveAllRestrictionsNode $q203LegCtx "q203_afterlife"),
        (New-SetFactNode $q203LegCtx "air_traffic_off" 0),
        (New-SetFactNode $q203LegCtx "q203_fact_cosmos_begun" 0),
        (New-SetFactNode $q203LegCtx "claire_default_on" 1),
        (New-WeatherResetNode $q203LegCtx "q203" 5),
        (New-TogglePrefabVariantsNode $q203LegCtx "#q203_loc_prefab_space_shuttle" @("var_q203_space_shuttle", "station_var_a", "station_var_b") 0),
        (New-ShowWorldNode $q203LegCtx "#q203_tr_collision_elevator_top_level" 0),
        (New-PauseDelayNode $q203LegCtx 0 500),
        (New-SetTierNode $q203LegCtx "Tier1_FullGameplay" 0),
        (New-SetTier2WalkTypeNode $q203LegCtx "Normal"),
        (New-RemoveAllRestrictionsNode $q203LegCtx "q203"),
        (New-RemoveAllRestrictionsNode $q203LegCtx "q203_penthouse"),
        (New-RemoveAllRestrictionsNode $q203LegCtx "q203_legend"),
        (New-RemoveAllRestrictionsNode $q203LegCtx "q203_afterlife")
    )
    $q203LegStageATail = Connect-LinearChain $q203LegCtx (Get-NodeSocket $q203LegCtx $q203LegCutCosmos "Out" "Output") $q203LegStageAChain
    # Strict dead-end Succeeded journal node for q203_legend (Out unconnected, fileEntryIndex=3, zero credits/q203_done leak)
    $q203LegQuestSucceededNode = New-JournalEntryNode $q203LegCtx "quests/main_quest/epilogues/q203_legend" "gameJournalQuest" 1 0 3
    $q203LegQuestSucceededId = [int]$q203LegQuestSucceededNode.Data.id
    Connect-Sockets $q203LegCtx $q203LegStageATail (Get-NodeSocket $q203LegCtx $q203LegQuestSucceededNode "Succeeded" "Input")

    # Stage B (Deferred behind edgerunners_q203_left_afterlife >= 1): cut [5] (q203_afterlife) & deactivate Mr. Blue Eyes / Afterlife quest actors once V exits Afterlife.
    $q203LegExitPause = New-PauseFactNode $q203LegCtx "edgerunners_q203_left_afterlife" "GreaterOrEqual" 1
    $q203LegExitPauseId = [int]$q203LegExitPause.Data.id
    $q203LegCutAfterlife = New-CutControlNode $q203LegCtx
    $q203LegCutAfterlifeId = [int]$q203LegCutAfterlife.Data.id

    Connect-Sockets $q203LegCtx $q203LegStageATail (Get-NodeSocket $q203LegCtx $q203LegExitPause "In" "Input")
    Connect-Sockets $q203LegCtx (Get-NodeSocket $q203LegCtx $q203LegExitPause "Out" "Output") (Get-NodeSocket $q203LegCtx $q203LegCutAfterlife "In" "Input")
    Connect-Sockets $q203LegCtx (Get-NodeSocket $q203LegCtx $q203LegCutAfterlife "CutSource" "CutSource") (Get-NodeSocket $q203LegCtx $q203Leg5 "CutDestination" "CutDestination")

    $q203LegStageBChain = @(
        (New-SpawnDeactivateCommunityNode $q203LegCtx "#q203_com_mr_x" "mr_blue_eyes" "q203_meeting"),
        (New-SpawnDeactivateCommunityNode $q203LegCtx "#q203_com_mr_x" "mr_blue_eyes" "q203_cosmos"),
        (New-SpawnDeactivateSetNode $q203LegCtx "#claire" "claire" "q203_behind_bar"),
        (New-SpawnDeactivateSetNode $q203LegCtx "#weyland" "weyland" "q203_at_bar"),
        (New-SpawnDeactivateSetNode $q203LegCtx "#emmerick" "emmerick" "q203_emmerick_front_door"),
        (New-SpawnDeactivateSetNode $q203LegCtx "#delamain_vehicle" "None" "None"),
        (New-SpawnDeactivateCommunityNode $q203LegCtx "#q203_com_afterlife_crowd" "None" "None"),
        (New-TogglePrefabVariantsNode $q203LegCtx "#q203_pr_afterlife" @("active") 0)
    )
    [void](Connect-LinearChain $q203LegCtx (Get-NodeSocket $q203LegCtx $q203LegCutAfterlife "Out" "Output") $q203LegStageBChain)
    $normQ203Leg = Normalize-HandleOrder $q203LegObj $q203LegCtx.Handles

    # -------------------------------------------------------------------------
    # Patch G: q204_09_bus_station.scene (Johnny Bus Ticket Machine [189] + Seat [191] Opt-Outs)
    # -------------------------------------------------------------------------
    $q204SceneDoc = $jss.DeserializeObject([System.IO.File]::ReadAllText($Q204SceneJsonPath, [System.Text.Encoding]::UTF8))
    $q204SCtx = Build-SceneDictContext $q204SceneDoc
    $q204Node189 = Get-SceneNodeById $q204SCtx 189
    $q204Node191 = Get-SceneNodeById $q204SCtx 191
    if ($null -eq $q204Node189 -or $q204Node189["Data"]['$type'] -ne "scnChoiceNode" -or $null -eq $q204Node191 -or $q204Node191["Data"]['$type'] -ne "scnChoiceNode") {
        throw "q204_09_bus_station.scene structural assertion failed: missing scnChoiceNode [189] or [191]."
    }
    if ([int]$q204Node189["Data"]["options"][0]["screenplayOptionId"]["id"] -ne 770) {
        throw "q204_09_bus_station.scene [189] expected vanilla screenplayOptionId 770."
    }
    if ([int]$q204Node191["Data"]["options"][0]["screenplayOptionId"]["id"] -ne 1282) {
        throw "q204_09_bus_station.scene [191] expected vanilla screenplayOptionId 1282."
    }

    Add-SceneScreenplayOption $q204SCtx 1538 $q204Opt189Ruid $q204Opt189VarRuid $optOutText
    Add-SceneScreenplayOption $q204SCtx 1794 $q204Opt191Ruid $q204Opt191VarRuid $optOutText

    # Clone [189]'s #q204_tr_inside_bus trigger questCondition with a fresh HandleId
    $q204Cond189 = $null
    if ($null -ne $q204Node189["Data"]["options"][0]["questCondition"]) {
        $q204Cond189 = $jss.DeserializeObject($jss.Serialize($q204Node189["Data"]["options"][0]["questCondition"]))
        $q204Cond189["HandleId"] = Alloc-SceneHandleId $q204SCtx
    }

    # Shared [189] & [191] opt-out undo chain (built tail-to-head so all 7 scene-level undos execute FIRST,
    # and single tail SetFact edgerunners_q204_opt_out = 1 runs LAST directly before [2] Terminating scnEndNode):
    # 8) Set edgerunners_q204_opt_out = 1 -> [2]
    $q204SetTailType = New-StrDict; $q204SetTailType['$type'] = "questSetVar_NodeType"; $q204SetTailType["factName"] = "edgerunners_q204_opt_out"; $q204SetTailType["setExactValue"] = 1; $q204SetTailType["value"] = 1
    $q204SetTailTypeWrap = New-StrDict; $q204SetTailTypeWrap["HandleId"] = (Alloc-SceneHandleId $q204SCtx); $q204SetTailTypeWrap["Data"] = $q204SetTailType
    $q204SetTailQData = New-StrDict; $q204SetTailQData['$type'] = "questFactsDBManagerNodeDefinition"; $q204SetTailQData["type"] = $q204SetTailTypeWrap
    $q204SetTailNodeId = Add-SceneQuestNode $q204SCtx $q204SetTailQData @((New-SceneInputSocketId 2 0 0))

    # 7) ForceOpen bus door (#q204_spwn_bus seat_front_right) -> setTail
    $q204DoorType = New-StrDict
    $q204DoorType['$type'] = "questToggleDoor_NodeType"
    $q204DoorType["door"] = "seat_front_right"
    $q204DoorType["doorAction"] = "ForceOpen"
    $q204DoorType["doorID"] = New-SceneCName "None"
    $q204DoorType["forceScene"] = 0
    $q204DoorType["toOpen"] = 1
    $q204BusRef = New-StrDict
    $q204BusRef['$type'] = "gameEntityReference"
    $q204BusRef["dynamicEntityUniqueName"] = New-SceneCName "None"
    $q204BusRef["names"] = @()
    $q204BusRef["reference"] = New-SceneNodeRef "#q204_spwn_bus"
    $q204BusRef["sceneActorContextName"] = New-SceneCName "None"
    $q204BusRef["slotName"] = New-SceneCName "None"
    $q204BusRef["type"] = "EntityRef"
    $q204DoorType["vehicleRef"] = $q204BusRef
    $q204DoorWrap = New-StrDict; $q204DoorWrap["HandleId"] = (Alloc-SceneHandleId $q204SCtx); $q204DoorWrap["Data"] = $q204DoorType
    $q204DoorQData = New-StrDict; $q204DoorQData['$type'] = "questVehicleNodeDefinition"; $q204DoorQData["type"] = $q204DoorWrap
    $q204UndoDoorId = Add-SceneQuestNode $q204SCtx $q204DoorQData @((New-SceneInputSocketId $q204SetTailNodeId 0 1))

    # 6) Hide #q204_pr_bus_station var_collision -> door
    $q204ColVs = New-StrDict; $q204ColVs['$type'] = "questVariantState"; $q204ColVs["name"] = New-SceneCName "var_collision"; $q204ColVs["show"] = 0
    $q204ColParam = New-StrDict; $q204ColParam['$type'] = "questTogglePrefabVariant_NodeTypeParams"; $q204ColParam["prefabNodeRef"] = New-SceneNodeRef "#q204_pr_bus_station"; $q204ColParam["variantStates"] = @($q204ColVs)
    $q204ColType = New-StrDict; $q204ColType['$type'] = "questTogglePrefabVariant_NodeType"; $q204ColType["params"] = @($q204ColParam)
    $q204ColWrap = New-StrDict; $q204ColWrap["HandleId"] = (Alloc-SceneHandleId $q204SCtx); $q204ColWrap["Data"] = $q204ColType
    $q204ColQData = New-StrDict; $q204ColQData['$type'] = "questWorldDataManagerNodeDefinition"; $q204ColQData["type"] = $q204ColWrap
    $q204UndoColId = Add-SceneQuestNode $q204SCtx $q204ColQData @((New-SceneInputSocketId $q204UndoDoorId 0 1))

    # 5) Clear WardrobeManager blockReequipping -> col
    $q204WardEv = New-StrDict; $q204WardEv['$type'] = "DisableVisualOverride"; $q204WardEv["blockReequipping"] = 0
    $q204WardEvWrap = New-StrDict; $q204WardEvWrap["HandleId"] = (Alloc-SceneHandleId $q204SCtx); $q204WardEvWrap["Data"] = $q204WardEv
    $q204WardObjRef = New-StrDict; $q204WardObjRef['$type'] = "gameEntityReference"; $q204WardObjRef["dynamicEntityUniqueName"] = New-SceneCName "None"; $q204WardObjRef["names"] = @(); $q204WardObjRef["reference"] = New-SceneNodeRef "0"; $q204WardObjRef["sceneActorContextName"] = New-SceneCName "None"; $q204WardObjRef["slotName"] = New-SceneCName "None"; $q204WardObjRef["type"] = "EntityRef"
    $q204WardQData = New-StrDict
    $q204WardQData['$type'] = "questEventManagerNodeDefinition"
    $q204WardQData["PSClassName"] = New-SceneCName "None"
    $q204WardQData["componentName"] = New-SceneCName "None"
    $q204WardQData["event"] = $q204WardEvWrap
    $q204WardQData["isObjectPlayer"] = 1
    $q204WardQData["isUiEvent"] = 0
    $q204WardQData["managerName"] = "WardrobeManager"
    $q204WardQData["objectRef"] = $q204WardObjRef
    $q204UndoWardId = Add-SceneQuestNode $q204SCtx $q204WardQData @((New-SceneInputSocketId $q204UndoColId 0 1))

    # 4) Reset playerWalkType = Normal -> wardrobe
    $q204WalkType = New-StrDict; $q204WalkType['$type'] = "questSetTier2Params_NodeType"; $q204WalkType["playerWalkType"] = "Normal"; $q204WalkType["useEnterAnim"] = 0; $q204WalkType["useExitAnim"] = 0; $q204WalkType["usePlayerWorkspot"] = 0
    $q204WalkWrap = New-StrDict; $q204WalkWrap["HandleId"] = (Alloc-SceneHandleId $q204SCtx); $q204WalkWrap["Data"] = $q204WalkType
    $q204WalkQData = New-StrDict; $q204WalkQData['$type'] = "questSceneManagerNodeDefinition"; $q204WalkQData["type"] = $q204WalkWrap
    $q204UndoWalkId = Add-SceneQuestNode $q204SCtx $q204WalkQData @((New-SceneInputSocketId $q204UndoWardId 0 1))

    # 3) Reset SceneTier to Tier1_FullGameplay -> walk
    $q204McParams = New-StrDict; $q204McParams['$type'] = "gameMotionConstrainedTierDataParams"; $q204McParams["adjustingDuration"] = 0; $q204McParams["adjustingSpeed"] = 0; $q204McParams["notificationBackwardIndex"] = 0; $q204McParams["splineRef"] = New-SceneNodeRef "0"; $q204McParams["travellingDuration"] = 0; $q204McParams["travellingSpeed"] = 0
    $q204TierType = New-StrDict; $q204TierType['$type'] = "questSetTier_NodeType"; $q204TierType["forceEmptyHands"] = 0; $q204TierType["motionConstrainedTierDataParams"] = $q204McParams; $q204TierType["tier"] = "Tier1_FullGameplay"; $q204TierType["useEnterAnim"] = 0; $q204TierType["useExitAnim"] = 0; $q204TierType["usePlayerWorkspot"] = 0
    $q204TierWrap = New-StrDict; $q204TierWrap["HandleId"] = (Alloc-SceneHandleId $q204SCtx); $q204TierWrap["Data"] = $q204TierType
    $q204TierQData = New-StrDict; $q204TierQData['$type'] = "questSceneManagerNodeDefinition"; $q204TierQData["type"] = $q204TierWrap
    $q204UndoTierId = Add-SceneQuestNode $q204SCtx $q204TierQData @((New-SceneInputSocketId $q204UndoWalkId 0 1))

    # 2) Restore HUD TierVisibility (HUDPreset.T5) -> tier
    $q204HudType = New-StrDict; $q204HudType['$type'] = "questSetHUDEntryForcedVisibility_NodeType"; $q204HudType["hudEntryName"] = @(); $q204HudType["hudVisibilityPreset"] = New-SceneTdbid "HUDPreset.T5"; $q204HudType["skipAnimation"] = 0; $q204HudType["usePreset"] = 1; $q204HudType["visibility"] = "TierVisibility"
    $q204HudWrap = New-StrDict; $q204HudWrap["HandleId"] = (Alloc-SceneHandleId $q204SCtx); $q204HudWrap["Data"] = $q204HudType
    $q204HudQData = New-StrDict; $q204HudQData['$type'] = "questUIManagerNodeDefinition"; $q204HudQData["type"] = $q204HudWrap
    $q204UndoHudId = Add-SceneQuestNode $q204SCtx $q204HudQData @((New-SceneInputSocketId $q204UndoTierId 0 1))

    # 1) RemoveAllRestrictions source "q204_ending" -> hud
    $q204RestrType = New-StrDict; $q204RestrType['$type'] = "questGameplayRestrictions_NodeType"; $q204RestrType["action"] = "RemoveAllRestrictions"; $q204RestrType["restrictionIDs"] = @(); $q204RestrType["source"] = New-SceneCName "q204_ending"
    $q204RestrWrap = New-StrDict; $q204RestrWrap["HandleId"] = (Alloc-SceneHandleId $q204SCtx); $q204RestrWrap["Data"] = $q204RestrType
    $q204RestrQData = New-StrDict; $q204RestrQData['$type'] = "questGameManagerNodeDefinition"; $q204RestrQData["type"] = $q204RestrWrap
    $q204UndoRestrId = Add-SceneQuestNode $q204SCtx $q204RestrQData @((New-SceneInputSocketId $q204UndoHudId 0 1))

    # Route BOTH [189].opt0 and [191].opt0 into the shared 7-node undo chain -> SetFact -> [2]
    Prepend-ChoiceOption $q204SCtx $q204Node189 1538 @(
        (New-SceneInputSocketId $q204UndoRestrId 0 1)
    ) $q204Cond189
    Prepend-ChoiceOption $q204SCtx $q204Node191 1794 @(
        (New-SceneInputSocketId $q204UndoRestrId 0 1)
    ) $null
    $q204SceneDoc = Normalize-SceneDictHandles $q204SceneDoc

    # -------------------------------------------------------------------------
    # Patch G2: q204_03_steves_dad.scene (Johnny Earlier Bail Point at Steve's Dad [160])
    # -------------------------------------------------------------------------
    $q204DadSceneDoc = $jss.DeserializeObject([System.IO.File]::ReadAllText($Q204DadSceneJsonPath, [System.Text.Encoding]::UTF8))
    $q204DadSCtx = Build-SceneDictContext $q204DadSceneDoc
    $q204DadNode160 = Get-SceneNodeById $q204DadSCtx 160
    if ($null -eq $q204DadNode160 -or $q204DadNode160["Data"]['$type'] -ne "scnChoiceNode") {
        throw "q204_03_steves_dad.scene structural assertion failed: missing scnChoiceNode [160]."
    }
    $dadVanillaOptIds = @($q204DadNode160["Data"]["options"] | ForEach-Object { [int]$_["screenplayOptionId"]["id"] })
    if (($dadVanillaOptIds -join ",") -ne "2,258,514") {
        throw "q204_03_steves_dad.scene [160] expected vanilla screenplayOptionIds [2,258,514], found [$($dadVanillaOptIds -join ',')]."
    }

    Add-SceneScreenplayOption $q204DadSCtx 770 $q204DadOpt160Ruid $q204DadOpt160VarRuid $optOutText
    $q204DadEndNodeId = Add-SceneEndNode $q204DadSCtx "Terminating"

    # Build Steve's dad opt-out undo chain tail-to-head:
    # 6) SetFact(edgerunners_q204_opt_out = 1) -> new Terminating scnEndNode
    $dadSetType = New-StrDict; $dadSetType['$type'] = "questSetVar_NodeType"; $dadSetType["factName"] = "edgerunners_q204_opt_out"; $dadSetType["setExactValue"] = 1; $dadSetType["value"] = 1
    $dadSetTypeWrap = New-StrDict; $dadSetTypeWrap["HandleId"] = (Alloc-SceneHandleId $q204DadSCtx); $dadSetTypeWrap["Data"] = $dadSetType
    $dadSetQData = New-StrDict; $dadSetQData['$type'] = "questFactsDBManagerNodeDefinition"; $dadSetQData["type"] = $dadSetTypeWrap
    $q204DadSetFactNodeId = Add-SceneQuestNode $q204DadSCtx $dadSetQData @((New-SceneInputSocketId $q204DadEndNodeId 0 0))

    # 5) WardrobeManager DisableVisualOverride (blockReequipping=0) -> SetFact
    $dadWardEv = New-StrDict; $dadWardEv['$type'] = "DisableVisualOverride"; $dadWardEv["blockReequipping"] = 0
    $dadWardEvWrap = New-StrDict; $dadWardEvWrap["HandleId"] = (Alloc-SceneHandleId $q204DadSCtx); $dadWardEvWrap["Data"] = $dadWardEv
    $dadWardObjRef = New-StrDict; $dadWardObjRef['$type'] = "gameEntityReference"; $dadWardObjRef["dynamicEntityUniqueName"] = New-SceneCName "None"; $dadWardObjRef["names"] = @(); $dadWardObjRef["reference"] = New-SceneNodeRef "0"; $dadWardObjRef["sceneActorContextName"] = New-SceneCName "None"; $dadWardObjRef["slotName"] = New-SceneCName "None"; $dadWardObjRef["type"] = "EntityRef"
    $dadWardQData = New-StrDict
    $dadWardQData['$type'] = "questEventManagerNodeDefinition"
    $dadWardQData["PSClassName"] = New-SceneCName "None"
    $dadWardQData["componentName"] = New-SceneCName "None"
    $dadWardQData["event"] = $dadWardEvWrap
    $dadWardQData["isObjectPlayer"] = 1
    $dadWardQData["isUiEvent"] = 0
    $dadWardQData["managerName"] = "WardrobeManager"
    $dadWardQData["objectRef"] = $dadWardObjRef
    $q204DadUndoWardId = Add-SceneQuestNode $q204DadSCtx $dadWardQData @((New-SceneInputSocketId $q204DadSetFactNodeId 0 1))

    # 4) playerWalkType = Normal -> Wardrobe
    $dadWalkType = New-StrDict; $dadWalkType['$type'] = "questSetTier2Params_NodeType"; $dadWalkType["playerWalkType"] = "Normal"; $dadWalkType["useEnterAnim"] = 0; $dadWalkType["useExitAnim"] = 0; $dadWalkType["usePlayerWorkspot"] = 0
    $dadWalkWrap = New-StrDict; $dadWalkWrap["HandleId"] = (Alloc-SceneHandleId $q204DadSCtx); $dadWalkWrap["Data"] = $dadWalkType
    $dadWalkQData = New-StrDict; $dadWalkQData['$type'] = "questSceneManagerNodeDefinition"; $dadWalkQData["type"] = $dadWalkWrap
    $q204DadUndoWalkId = Add-SceneQuestNode $q204DadSCtx $dadWalkQData @((New-SceneInputSocketId $q204DadUndoWardId 0 1))

    # 3) Tier1_FullGameplay (forceEmptyHands=0) -> Walk
    $dadMcParams = New-StrDict; $dadMcParams['$type'] = "gameMotionConstrainedTierDataParams"; $dadMcParams["adjustingDuration"] = 0; $dadMcParams["adjustingSpeed"] = 0; $dadMcParams["notificationBackwardIndex"] = 0; $dadMcParams["splineRef"] = New-SceneNodeRef "0"; $dadMcParams["travellingDuration"] = 0; $dadMcParams["travellingSpeed"] = 0
    $dadTierType = New-StrDict; $dadTierType['$type'] = "questSetTier_NodeType"; $dadTierType["forceEmptyHands"] = 0; $dadTierType["motionConstrainedTierDataParams"] = $dadMcParams; $dadTierType["tier"] = "Tier1_FullGameplay"; $dadTierType["useEnterAnim"] = 0; $dadTierType["useExitAnim"] = 0; $dadTierType["usePlayerWorkspot"] = 0
    $dadTierWrap = New-StrDict; $dadTierWrap["HandleId"] = (Alloc-SceneHandleId $q204DadSCtx); $dadTierWrap["Data"] = $dadTierType
    $dadTierQData = New-StrDict; $dadTierQData['$type'] = "questSceneManagerNodeDefinition"; $dadTierQData["type"] = $dadTierWrap
    $q204DadUndoTierId = Add-SceneQuestNode $q204DadSCtx $dadTierQData @((New-SceneInputSocketId $q204DadUndoWalkId 0 1))

    # 2b) new_phone (TierVisibility, usePreset=0) -> Tier1
    $dadPhoneType = New-StrDict; $dadPhoneType['$type'] = "questSetHUDEntryForcedVisibility_NodeType"; $dadPhoneType["hudEntryName"] = @((New-SceneCName "new_phone")); $dadPhoneType["hudVisibilityPreset"] = New-SceneTdbid "0"; $dadPhoneType["skipAnimation"] = 0; $dadPhoneType["usePreset"] = 0; $dadPhoneType["visibility"] = "TierVisibility"
    $dadPhoneWrap = New-StrDict; $dadPhoneWrap["HandleId"] = (Alloc-SceneHandleId $q204DadSCtx); $dadPhoneWrap["Data"] = $dadPhoneType
    $dadPhoneQData = New-StrDict; $dadPhoneQData['$type'] = "questUIManagerNodeDefinition"; $dadPhoneQData["type"] = $dadPhoneWrap
    $q204DadUndoPhoneId = Add-SceneQuestNode $q204DadSCtx $dadPhoneQData @((New-SceneInputSocketId $q204DadUndoTierId 0 1))

    # 2a) HUDPreset.T5 (TierVisibility, usePreset=1) -> new_phone
    $dadHudType = New-StrDict; $dadHudType['$type'] = "questSetHUDEntryForcedVisibility_NodeType"; $dadHudType["hudEntryName"] = @(); $dadHudType["hudVisibilityPreset"] = New-SceneTdbid "HUDPreset.T5"; $dadHudType["skipAnimation"] = 0; $dadHudType["usePreset"] = 1; $dadHudType["visibility"] = "TierVisibility"
    $dadHudWrap = New-StrDict; $dadHudWrap["HandleId"] = (Alloc-SceneHandleId $q204DadSCtx); $dadHudWrap["Data"] = $dadHudType
    $dadHudQData = New-StrDict; $dadHudQData['$type'] = "questUIManagerNodeDefinition"; $dadHudQData["type"] = $dadHudWrap
    $q204DadUndoHudId = Add-SceneQuestNode $q204DadSCtx $dadHudQData @((New-SceneInputSocketId $q204DadUndoPhoneId 0 1))

    # 1c) RemoveAllRestrictions("q204_reborn_CYB-677698") -> HUDPreset.T3
    $dadRestr3Type = New-StrDict; $dadRestr3Type['$type'] = "questGameplayRestrictions_NodeType"; $dadRestr3Type["action"] = "RemoveAllRestrictions"; $dadRestr3Type["restrictionIDs"] = @(); $dadRestr3Type["source"] = New-SceneCName "q204_reborn_CYB-677698"
    $dadRestr3Wrap = New-StrDict; $dadRestr3Wrap["HandleId"] = (Alloc-SceneHandleId $q204DadSCtx); $dadRestr3Wrap["Data"] = $dadRestr3Type
    $dadRestr3QData = New-StrDict; $dadRestr3QData['$type'] = "questGameManagerNodeDefinition"; $dadRestr3QData["type"] = $dadRestr3Wrap
    $q204DadUndoRestr3Id = Add-SceneQuestNode $q204DadSCtx $dadRestr3QData @((New-SceneInputSocketId $q204DadUndoHudId 0 1))

    # 1b) RemoveAllRestrictions("q204_reborn_01") -> 1c
    $dadRestr2Type = New-StrDict; $dadRestr2Type['$type'] = "questGameplayRestrictions_NodeType"; $dadRestr2Type["action"] = "RemoveAllRestrictions"; $dadRestr2Type["restrictionIDs"] = @(); $dadRestr2Type["source"] = New-SceneCName "q204_reborn_01"
    $dadRestr2Wrap = New-StrDict; $dadRestr2Wrap["HandleId"] = (Alloc-SceneHandleId $q204DadSCtx); $dadRestr2Wrap["Data"] = $dadRestr2Type
    $dadRestr2QData = New-StrDict; $dadRestr2QData['$type'] = "questGameManagerNodeDefinition"; $dadRestr2QData["type"] = $dadRestr2Wrap
    $q204DadUndoRestr2Id = Add-SceneQuestNode $q204DadSCtx $dadRestr2QData @((New-SceneInputSocketId $q204DadUndoRestr3Id 0 1))

    # 1a) RemoveAllRestrictions("q204_reborn") -> 1b
    $dadRestr1Type = New-StrDict; $dadRestr1Type['$type'] = "questGameplayRestrictions_NodeType"; $dadRestr1Type["action"] = "RemoveAllRestrictions"; $dadRestr1Type["restrictionIDs"] = @(); $dadRestr1Type["source"] = New-SceneCName "q204_reborn"
    $dadRestr1Wrap = New-StrDict; $dadRestr1Wrap["HandleId"] = (Alloc-SceneHandleId $q204DadSCtx); $dadRestr1Wrap["Data"] = $dadRestr1Type
    $dadRestr1QData = New-StrDict; $dadRestr1QData['$type'] = "questGameManagerNodeDefinition"; $dadRestr1QData["type"] = $dadRestr1Wrap
    $q204DadUndoHeadId = Add-SceneQuestNode $q204DadSCtx $dadRestr1QData @((New-SceneInputSocketId $q204DadUndoRestr2Id 0 1))

    Prepend-ChoiceOption $q204DadSCtx $q204DadNode160 770 @(
        (New-SceneInputSocketId $q204DadUndoHeadId 0 1)
    ) $null
    $q204DadSceneDoc = Normalize-SceneDictHandles $q204DadSceneDoc

    # -------------------------------------------------------------------------
    # Patch I0: q204_02_corridor.questphase (Gate [5] Vanilla Exit Sockets on edgerunners_q204_opt_out >= 1)
    # -------------------------------------------------------------------------
    $q204CorObj = Get-Content -LiteralPath $Q204CorridorJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $q204CorCtx = Build-GraphContext $q204CorObj
    $q204Cor5 = Get-NodeById $q204CorCtx 5
    if ($null -eq $q204Cor5) {
        throw "q204_02_corridor.questphase structural assertion failed: missing scene node [5]."
    }
    $q204CorGateIds = @{}
    $q204CorExpectedVanillaDsts = @{}
    foreach ($exitSockName in @("peace_done", "reason_done", "threaten_done", "steve_stands_up_done")) {
        $exitSock = Get-NodeSocket $q204CorCtx $q204Cor5 $exitSockName "Output"
        if ($null -eq $exitSock) {
            throw "q204_02_corridor [5] missing expected Output socket '$exitSockName'."
        }
        $origDsts = Detach-SocketAll $q204CorCtx $exitSock
        if ($origDsts.Count -lt 1) {
            throw "q204_02_corridor [5].$exitSockName expected >= 1 vanilla outgoing connection, found 0."
        }
        $gateCond = New-ConditionNode $q204CorCtx "edgerunners_q204_opt_out" "GreaterOrEqual" 1
        $q204CorGateIds[$exitSockName] = [int]$gateCond.Data.id
        Connect-Sockets $q204CorCtx $exitSock (Get-NodeSocket $q204CorCtx $gateCond "In" "Input")
        $gateFalse = Get-NodeSocket $q204CorCtx $gateCond "False" "Output"
        foreach ($ds in $origDsts) { Connect-Sockets $q204CorCtx $gateFalse $ds }
    }
    $normQ204Cor = Normalize-HandleOrder $q204CorObj $q204CorCtx.Handles

    # -------------------------------------------------------------------------
    # Patch I1: q204_05_bus_station.questphase (Gate [5].Succeeded on edgerunners_q204_opt_out >= 1)
    # -------------------------------------------------------------------------
    $q204BusObj = Get-Content -LiteralPath $Q204BusJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $q204BusCtx = Build-GraphContext $q204BusObj
    $q204Bus5 = Get-NodeById $q204BusCtx 5
    if ($null -eq $q204Bus5) {
        throw "q204_05_bus_station.questphase structural assertion failed: missing scene node [5]."
    }
    $q204Bus5Succ = Get-ConnectedOutputSocket $q204BusCtx $q204Bus5
    $q204BusOrigDsts = @(Detach-SocketAll $q204BusCtx $q204Bus5Succ)
    if ($q204BusOrigDsts.Count -ne 1) {
        throw "q204_05_bus_station [5] expected 1 vanilla target ([6]), found $($q204BusOrigDsts.Count)."
    }
    $q204BusCond = New-ConditionNode $q204BusCtx "edgerunners_q204_opt_out" "GreaterOrEqual" 1
    $q204BusCondId = [int]$q204BusCond.Data.id
    Connect-Sockets $q204BusCtx $q204Bus5Succ (Get-NodeSocket $q204BusCtx $q204BusCond "In" "Input")
    # False (vanilla) -> [6] Journal -> [10] Checkpoint -> [1] Out1; True (opt-out) -> dead-end!
    Connect-Sockets $q204BusCtx (Get-NodeSocket $q204BusCtx $q204BusCond "False" "Output") $q204BusOrigDsts[0]
    $normQ204Bus = Normalize-HandleOrder $q204BusObj $q204BusCtx.Handles

    # -------------------------------------------------------------------------
    # Patch I2: q204_reborn.questphase (Unified Parallel Opt-Out Watcher + Full Engine Restore; Dead-End)
    # -------------------------------------------------------------------------
    $q204RebObj = Get-Content -LiteralPath $Q204RebornJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $q204RebCtx = Build-GraphContext $q204RebObj
    $q204Reb0 = Get-NodeById $q204RebCtx 0
    $q204Reb13 = Get-NodeById $q204RebCtx 13
    $q204Reb33 = Get-NodeById $q204RebCtx 33
    $q204Reb3 = Get-NodeById $q204RebCtx 3
    $q204Reb9 = Get-NodeById $q204RebCtx 9
    $q204Reb4 = Get-NodeById $q204RebCtx 4
    $q204Reb11 = Get-NodeById $q204RebCtx 11
    $q204Reb5 = Get-NodeById $q204RebCtx 5
    $q204Reb6 = Get-NodeById $q204RebCtx 6
    if ($null -eq $q204Reb0 -or $null -eq $q204Reb13 -or $null -eq $q204Reb33 -or $null -eq $q204Reb3 -or $null -eq $q204Reb9 -or $null -eq $q204Reb4 -or $null -eq $q204Reb11 -or $null -eq $q204Reb5 -or $null -eq $q204Reb6) {
        throw "q204_reborn.questphase structural assertion failed: missing one or more required nodes ([0],[13],[33],[3],[9],[4],[11],[5],[6])."
    }

    $q204RebPause = New-PauseFactNode $q204RebCtx "edgerunners_q204_opt_out" "GreaterOrEqual" 1
    $q204RebPauseId = [int]$q204RebPause.Data.id
    $q204RebGuard = New-ConditionNode $q204RebCtx "edgerunners_q204_opt_out" "Equal" 1
    $q204RebGuardId = [int]$q204RebGuard.Data.id
    $q204RebLatch = New-SetFactNode $q204RebCtx "edgerunners_q204_opt_out" 2
    $q204RebCut = New-CutControlNode $q204RebCtx
    $q204RebCutId = [int]$q204RebCut.Data.id

    # Clear 1st-run cyberspace/escape/choice facts in parallel once q204_reborn [0] actually starts
    $q204ClearCyberspace = New-SetFactNode $q204RebCtx "edgerunners_q116_cyberspace_active" 0
    $q204ClearCyberspaceId = [int]$q204ClearCyberspace.Data.id
    $q204ClearEscape = New-SetFactNode $q204RebCtx "edgerunners_first_escape_phase" 0
    $q204ClearEscapeId = [int]$q204ClearEscape.Data.id
    $q204ClearChoicePending = New-SetFactNode $q204RebCtx "edgerunners_mikoshi_choice_pending" 0
    $q204ClearChoicePendingId = [int]$q204ClearChoicePending.Data.id
    $q204ClearChoice = New-SetFactNode $q204RebCtx "edgerunners_mikoshi_choice" 0
    $q204ClearChoiceId = [int]$q204ClearChoice.Data.id
    $q204SetFirstDone = New-SetFactNode $q204RebCtx "edgerunners_mikoshi_first_done" 1
    $q204SetFirstDoneId = [int]$q204SetFirstDone.Data.id
    Connect-Sockets $q204RebCtx (Get-NodeSocket $q204RebCtx $q204Reb0 "Out" "Output") (Get-NodeSocket $q204RebCtx $q204ClearCyberspace "In" "Input")
    Connect-Sockets $q204RebCtx (Get-NodeSocket $q204RebCtx $q204ClearCyberspace "Out" "Output") (Get-NodeSocket $q204RebCtx $q204ClearEscape "In" "Input")
    Connect-Sockets $q204RebCtx (Get-NodeSocket $q204RebCtx $q204ClearEscape "Out" "Output") (Get-NodeSocket $q204RebCtx $q204ClearChoicePending "In" "Input")
    Connect-Sockets $q204RebCtx (Get-NodeSocket $q204RebCtx $q204ClearChoicePending "Out" "Output") (Get-NodeSocket $q204RebCtx $q204ClearChoice "In" "Input")
    Connect-Sockets $q204RebCtx (Get-NodeSocket $q204RebCtx $q204ClearChoice "Out" "Output") (Get-NodeSocket $q204RebCtx $q204SetFirstDone "In" "Input")

    # Entry taps: [0] (In1), [13] (BusStationIn), AND [33] (DadIn)
    Connect-Sockets $q204RebCtx (Get-NodeSocket $q204RebCtx $q204Reb0 "Out" "Output") (Get-NodeSocket $q204RebCtx $q204RebPause "In" "Input")
    Connect-Sockets $q204RebCtx (Get-NodeSocket $q204RebCtx $q204Reb13 "Out" "Output") (Get-NodeSocket $q204RebCtx $q204RebPause "In" "Input")
    Connect-Sockets $q204RebCtx (Get-NodeSocket $q204RebCtx $q204Reb33 "Out" "Output") (Get-NodeSocket $q204RebCtx $q204RebPause "In" "Input")
    Connect-Sockets $q204RebCtx (Get-NodeSocket $q204RebCtx $q204RebPause "Out" "Output") (Get-NodeSocket $q204RebCtx $q204RebGuard "In" "Input")
    Connect-Sockets $q204RebCtx (Get-NodeSocket $q204RebCtx $q204RebGuard "True" "Output") (Get-NodeSocket $q204RebCtx $q204RebLatch "In" "Input")
    Connect-Sockets $q204RebCtx (Get-NodeSocket $q204RebCtx $q204RebLatch "Out" "Output") (Get-NodeSocket $q204RebCtx $q204RebCut "In" "Input")

    # Cut all 6 active q204 phases: [3] corridor, [9] drive_to_music_shop, [4] music_shop, [11] drive_to_columbarium, [5] columbarium, [6] bus_station
    $q204RebCutSrc = Get-NodeSocket $q204RebCtx $q204RebCut "CutSource" "CutSource"
    foreach ($cutPhaseNode in @($q204Reb3, $q204Reb9, $q204Reb4, $q204Reb11, $q204Reb5, $q204Reb6)) {
        Connect-Sockets $q204RebCtx $q204RebCutSrc (Get-NodeSocket $q204RebCtx $cutPhaseNode "CutDestination" "CutDestination")
    }

    # Unified restore chain (keeps playerPossesion = Johnny untouched!)
    $q204RebRestoreChain = @(
        (New-SetTierNode $q204RebCtx "Tier1_FullGameplay" 0),
        (New-SetTier2WalkTypeNode $q204RebCtx "Normal"),
        (New-SetHudVisibilityNode $q204RebCtx "HUDPreset.T5" @() 1 "TierVisibility"),
        (New-SetHudVisibilityNode $q204RebCtx "0" @("root_top_left") 0 "TierVisibility"),
        (New-SetHudVisibilityNode $q204RebCtx "0" @("new_phone") 0 "TierVisibility"),
        (New-TimePauseNode $q204RebCtx 0 "q204_reborn"),
        (New-TimePauseNode $q204RebCtx 0 "q204_05_bus_station"),
        (New-TimePauseNode $q204RebCtx 0 "q204_reborn_setup"),
        (New-CrowdEnableNode $q204RebCtx "q204_05_bus_station"),
        (New-CrowdNullAreaNode $q204RebCtx "#q204_tr_rundown_apartment_cowd_null_area" 0),
        (New-ContentTokenUnblockNode $q204RebCtx),
        (New-RemoveAllRestrictionsNode $q204RebCtx "default"),
        (New-RemoveAllRestrictionsNode $q204RebCtx "q204_reborn"),
        (New-RemoveAllRestrictionsNode $q204RebCtx "q204_reborn_01"),
        (New-RemoveAllRestrictionsNode $q204RebCtx "q204_reborn_CYB-677698"),
        (New-RemoveAllRestrictionsNode $q204RebCtx "q204_04_to_music_store"),
        (New-RemoveAllRestrictionsNode $q204RebCtx "q204_ending"),
        (New-RemoveAllRestrictionsNode $q204RebCtx "q204_04_columbarium"),
        (New-RemoveAllRestrictionsNode $q204RebCtx "q204_05_bus_station"),
        (New-WeatherResetNode $q204RebCtx "q204" 5),
        (New-SwitchNameplateNode $q204RebCtx 1 0),
        (New-WardrobeUnblockNode $q204RebCtx),
        (New-DoorActionNode $q204RebCtx "#q204_dvc_terminal_door_johnny_apartment" "ForceEnabled" "TerminalControllerPS"),
        (New-DoorActionNode $q204RebCtx "#q204_dvc_door_johnny_apartment" "ForceEnabled"),
        (New-DoorActionNode $q204RebCtx "#q204_dvc_door_apartment_building_main" "ForceEnabled"),
        (New-DoorActionNode $q204RebCtx "#pac_wwd_guns_02_door" "ForceEnabled"),
        (New-TogglePrefabVariantsNode $q204RebCtx "#q204_pr_apartment_building" @("var_world_boundaries") 0),
        (New-TogglePrefabVariantsNode $q204RebCtx "#loc_q204_rundown_apartment_devices" @("var_q204_active", "var_mirror", "var_jacket") 0),
        (New-TogglePrefabVariantsNode $q204RebCtx "#q204_pr_columbarium" @("var_world_boundaries") 0),
        (New-TogglePrefabVariantsNode $q204RebCtx "#q204_pr_bus_station" @("var_collision") 0),
        (New-TogglePrefabVariantsNode $q204RebCtx "#pac_wwd_guns_01_devices" @("var_q204_active") 0),
        (New-TogglePrefabVariantsNode $q204RebCtx "#loc_q204_rundown_apartment_exterior_deco" @("var_q204_active") 0),
        (New-SpawnDeactivateCommunityNode $q204RebCtx "#q204_com_rundown_apartment" "None" "None"),
        (New-SpawnDeactivateSetNode $q204RebCtx "#steve" "steve" "q204_01_apartment"),
        (New-SpawnDeactivateCommunityNode $q204RebCtx "#q204_com_steves_mom" "steves_mom" "q204_apartment"),
        (New-SpawnDeactivateCommunityNode $q204RebCtx "#q204_com_steves_dad" "None" "None"),
        (New-SpawnDeactivateSetNode $q204RebCtx "#q204_steves_dad_car" "steves_dad_car" "q204_parking_lot"),
        (New-SpawnDeactivateCommunityNode $q204RebCtx "#q204_com_bus" "bus" "start"),
        (New-SpawnDeactivateCommunityNode $q204RebCtx "#q204_com_bus_station" "None" "None"),
        (New-SpawnDeactivateCommunityNode $q204RebCtx "#q204_spwn_bus" "None" "None"),
        (New-SpawnDeactivateSetNode $q204RebCtx "#steve" "steve" "q204_09_bus_station"),
        (New-SpawnDeactivateSetNode $q204RebCtx "#q204_steves_dad_car" "steves_dad_car" "q204_bus_stop"),
        (New-SpawnDeactivateSetNode $q204RebCtx "#q204_steves_dad_car" "steves_dad_car" "q204_columbarium"),
        (New-SetFactNode $q204RebCtx "q204_active" 0),
        (New-SetFactNode $q204RebCtx "cs_pac_wwd_road_disabled" 0),
        (New-JournalEntryNode $q204RebCtx "quests/main_quest/epilogues/q204_reborn/01_apartment/ring_the_door" "gameJournalQuestObjective" 0 0 3),
        (New-JournalEntryNode $q204RebCtx "quests/main_quest/epilogues/q204_reborn/02_dad/follow_steve" "gameJournalQuestObjective" 0 0 3),
        (New-JournalEntryNode $q204RebCtx "quests/main_quest/epilogues/q204_reborn/02_dad/talk_to_steves_dad" "gameJournalQuestObjective" 0 0 3),
        (New-JournalEntryNode $q204RebCtx "quests/main_quest/epilogues/q204_reborn/02_dad/get_a_ride" "gameJournalQuestObjective" 0 0 3),
        (New-JournalEntryNode $q204RebCtx "quests/main_quest/epilogues/q204_reborn/02_dad/get_into_car" "gameJournalQuestObjective" 0 0 3),
        (New-JournalEntryNode $q204RebCtx "quests/main_quest/epilogues/q204_reborn/03_music_shop/go_to_music_shop_with_steve" "gameJournalQuestObjective" 0 0 3),
        (New-JournalEntryNode $q204RebCtx "quests/main_quest/epilogues/q204_reborn/03_music_shop/02_enter_music_shop" "gameJournalQuestObjective" 0 0 3),
        (New-JournalEntryNode $q204RebCtx "quests/main_quest/epilogues/q204_reborn/04_columbarium/00_car" "gameJournalQuestObjective" 0 0 3),
        (New-JournalEntryNode $q204RebCtx "quests/main_quest/epilogues/q204_reborn/04_columbarium/01_drive_to_the_cementary_with_steve" "gameJournalQuestObjective" 0 0 3),
        (New-JournalEntryNode $q204RebCtx "quests/main_quest/epilogues/q204_reborn/04_columbarium/02_check_map" "gameJournalQuestObjective" 0 0 3),
        (New-JournalEntryNode $q204RebCtx "quests/main_quest/epilogues/q204_reborn/04_columbarium/go_to_the_graves" "gameJournalQuestObjective" 0 0 3),
        (New-JournalEntryNode $q204RebCtx "quests/main_quest/epilogues/q204_reborn/04_columbarium/leave_columbarium" "gameJournalQuestObjective" 0 0 3),
        (New-JournalEntryNode $q204RebCtx "quests/main_quest/epilogues/q204_reborn/04_columbarium/talk_steve" "gameJournalQuestObjective" 0 0 3),
        (New-JournalEntryNode $q204RebCtx "quests/main_quest/epilogues/q204_reborn/04_columbarium/enter_bus" "gameJournalQuestObjective" 0 0 3),
        (New-JournalEntryNode $q204RebCtx "quests/main_quest/epilogues/q204_reborn/04_columbarium/06a_use_ticket" "gameJournalQuestObjective" 0 0 3),
        (New-JournalEntryNode $q204RebCtx "quests/main_quest/epilogues/q204_reborn/04_columbarium/06b_put_bag" "gameJournalQuestObjective" 0 0 3),
        (New-JournalEntryNode $q204RebCtx "quests/main_quest/epilogues/q204_reborn/04_columbarium/06c_sit_down" "gameJournalQuestObjective" 0 0 3),
        (New-PauseDelayNode $q204RebCtx 0 500),
        (New-SetTierNode $q204RebCtx "Tier1_FullGameplay" 0),
        (New-SetTier2WalkTypeNode $q204RebCtx "Normal"),
        (New-RemoveAllRestrictionsNode $q204RebCtx "q204_reborn"),
        (New-RemoveAllRestrictionsNode $q204RebCtx "q204_ending")
    )
    $q204RebRestoreTail = Connect-LinearChain $q204RebCtx (Get-NodeSocket $q204RebCtx $q204RebCut "Out" "Output") $q204RebRestoreChain
    # Strict dead-end Succeeded journal node for q204_reborn (Out unconnected, fileEntryIndex=3, zero credits/q204_done leak)
    $q204RebQuestSucceededNode = New-JournalEntryNode $q204RebCtx "quests/main_quest/epilogues/q204_reborn" "gameJournalQuest" 1 0 3
    $q204RebQuestSucceededId = [int]$q204RebQuestSucceededNode.Data.id
    Connect-Sockets $q204RebCtx $q204RebRestoreTail (Get-NodeSocket $q204RebCtx $q204RebQuestSucceededNode "Succeeded" "Input")
    $normQ204Reb = Normalize-HandleOrder $q204RebObj $q204RebCtx.Handles

    # -------------------------------------------------------------------------
    # Patch Subtitles (q203_05_afterlife.json, q204_09_bus_station.json & q204_03_steves_dad.json)
    # -------------------------------------------------------------------------
    function Add-SubtitleEntry {
        param($SubDoc, [string]$StringId, [string]$Text)
        $entries = New-Object System.Collections.ArrayList
        foreach ($e in $SubDoc["Data"]["RootChunk"]["root"]["Data"]["entries"]) {
            if ([string]$e["stringId"] -eq $StringId) {
                throw "Subtitle JSON already contains stringId '$StringId'."
            }
            [void]$entries.Add($e)
        }
        $ne = New-StrDict
        $ne['$type'] = "localizationPersistenceSubtitleEntry"
        $ne["femaleVariant"] = $Text
        $ne["maleVariant"] = ""
        $ne["stringId"] = $StringId
        [void]$entries.Add($ne)
        $SubDoc["Data"]["RootChunk"]["root"]["Data"]["entries"] = $entries.ToArray()
    }

    $q203SubDoc = $jss.DeserializeObject([System.IO.File]::ReadAllText($Q203SubJsonPath, [System.Text.Encoding]::UTF8))
    Add-SubtitleEntry $q203SubDoc $q203OptRuid $optOutText

    $q204SubDoc = $jss.DeserializeObject([System.IO.File]::ReadAllText($Q204SubJsonPath, [System.Text.Encoding]::UTF8))
    Add-SubtitleEntry $q204SubDoc $q204Opt189Ruid $optOutText
    Add-SubtitleEntry $q204SubDoc $q204Opt191Ruid $optOutText

    $q204DadSubDoc = $jss.DeserializeObject([System.IO.File]::ReadAllText($Q204DadSubJsonPath, [System.Text.Encoding]::UTF8))
    Add-SubtitleEntry $q204DadSubDoc $q204DadOpt160Ruid $optOutText

    # -------------------------------------------------------------------------
    # Patch K: q116_cyberspace.questphase (Option 2 Direct Skip -> Well/Bridge Choice -> Escape -> Direct [2]/[3] Handoff)
    # -------------------------------------------------------------------------
    $q116Obj = Get-Content -LiteralPath $CyberspaceJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $q116Ctx = Build-GraphContext $q116Obj

    $q116N9 = Get-NodeById $q116Ctx 9
    $q116N30 = Get-NodeById $q116Ctx 30
    $q116N2 = Get-NodeById $q116Ctx 2
    $q116N3 = Get-NodeById $q116Ctx 3
    if ($null -eq $q116N9 -or $null -eq $q116N30 -or $null -eq $q116N2 -or $null -eq $q116N3) {
        throw "q116_cyberspace.questphase structural assertion failed: missing nodes [9], [30], [2], or [3]."
    }

    # Splice [9].Out (In2) -> cond(edgerunners_first_escape_phase == 1)
    #   False -> vanilla [30].In1 (preserves non-mod paths 100%)
    #   True  -> bypass [30]/[11]/[4]/[46] completely (no Cyberspace TP, no locker gear strip, no premature replacer)
    $q116N9Out = Get-NodeSocket $q116Ctx $q116N9 "Out" "Output"
    $q116N9OrigDsts = Detach-SocketAll $q116Ctx $q116N9Out
    if ($q116N9OrigDsts.Count -lt 1) {
        throw "q116_cyberspace [9].Out expected >= 1 vanilla destination, found 0."
    }

    $q116In9Gate = New-ConditionNode $q116Ctx "edgerunners_first_escape_phase" "Equal" 1
    $q116In9GateId = [int]$q116In9Gate.Data.id
    Connect-Sockets $q116Ctx $q116N9Out (Get-NodeSocket $q116Ctx $q116In9Gate "In" "Input")
    foreach ($d in $q116N9OrigDsts) {
        Connect-Sockets $q116Ctx (Get-NodeSocket $q116Ctx $q116In9Gate "False" "Output") $d
    }

    $q116PostFxOff = New-SetCyberspacePostFXNode $q116Ctx 0
    $q116PostFxOffId = [int]$q116PostFxOff.Data.id
    $q116HudBriefHide = New-SetHudVisibilityNode $q116Ctx "0" @("briefing_sequence_player") 0 "ForceHide"
    $q116HudT5 = New-SetHudVisibilityNode $q116Ctx "HUDPreset.T5" @() 1 "TierVisibility"
    $q116HudT5Id = [int]$q116HudT5.Data.id
    $q116HudTopLeft = New-SetHudVisibilityNode $q116Ctx "0" @("root_top_left") 0 "TierVisibility"
    $q116HudTopLeftId = [int]$q116HudTopLeft.Data.id
    $q116ClearCyberActive = New-SetFactNode $q116Ctx "edgerunners_q116_cyberspace_active" 0
    $q116FadeIn = New-SetFadeInOutNode $q116Ctx 1 0.5 0 0 0 255
    $q116FadeInId = [int]$q116FadeIn.Data.id
    $q116SetChoicePending = New-SetFactNode $q116Ctx "edgerunners_mikoshi_choice_pending" 1
    $q116SetChoicePendingId = [int]$q116SetChoicePending.Data.id
    $q116WaitChoice = New-PauseFactNode $q116Ctx "edgerunners_mikoshi_choice" "GreaterOrEqual" 1
    $q116WaitChoiceId = [int]$q116WaitChoice.Data.id
    $q116JackInSplit = New-ConditionNode $q116Ctx "edgerunners_mikoshi_choice" "Equal" 3
    $q116JackInSplitId = [int]$q116JackInSplit.Data.id
    $q116ChoiceSplit = New-ConditionNode $q116Ctx "edgerunners_mikoshi_choice" "Equal" 1
    $q116ChoiceSplitId = [int]$q116ChoiceSplit.Data.id

    $q116SkipChain = @(
        $q116PostFxOff,
        (New-TogglePrefabVariantsNode $q116Ctx "#loc_mikoshi_cyberspace_devices" @("q116_05_mikoshi") 0),
        (New-TogglePrefabVariantsNode $q116Ctx "#loc_arasaka_tower" @("mikoshi_port_bottom") 1),
        (New-TogglePrefabVariantsNode $q116Ctx "#loc_arasaka_tower_devices_nest" @("q115_solo_elevator") 1),
        (New-TogglePrefabVariantsNode $q116Ctx "#q116_pr_mikoshi_new" @("smasher_first_door_blocker") 0),
        (New-SetTierNode $q116Ctx "Tier1_FullGameplay" 0),
        (New-SetTier2WalkTypeNode $q116Ctx "Normal"),
        $q116HudBriefHide,
        $q116HudT5,
        $q116HudTopLeft,
        (New-RemoveAllRestrictionsNode $q116Ctx "default"),
        (New-RemoveAllRestrictionsNode $q116Ctx "q115_12d_mikoshi"),
        (New-RemoveAllRestrictionsNode $q116Ctx "q115_solo_tower_lobby"),
        (New-RemoveAllRestrictionsNode $q116Ctx "q116_cyberspace"),
        (New-RemoveAllRestrictionsNode $q116Ctx "q116_05_mikoshi"),
        (New-TimePauseNode $q116Ctx 0 "q116_cyberspace"),
        (New-ContentTokenUnblockNode $q116Ctx),
        (New-SetFactNode $q116Ctx "block_death_menu" 0),
        (New-SetFactNode $q116Ctx "q115_solo_health_tick_fx" 0),
        (New-SetFactNode $q116Ctx "edgerunners_reaper_death_credits" 0),
        $q116ClearCyberActive,
        $q116FadeIn,
        $q116SetChoicePending,
        $q116WaitChoice,
        $q116JackInSplit
    )
    [void](Connect-LinearChain $q116Ctx (Get-NodeSocket $q116Ctx $q116In9Gate "True" "Output") $q116SkipChain)

    # Branch 0 (edgerunners_mikoshi_choice == 3 -> Jack In -> full vanilla Cyberspace [30] -> [11] -> [4] -> [55]/[56] -> [2]/[3])
    $q116JackInClearPoss = New-SetFactNode $q116Ctx "isPlayerPossessedByJohnny" 0
    $q116JackInClearPossId = [int]$q116JackInClearPoss.Data.id
    $q116JackInTail = Connect-LinearChain $q116Ctx (Get-NodeSocket $q116Ctx $q116JackInSplit "True" "Output") @(
        (New-SetFadeInOutNode $q116Ctx 0 0.25 0 0 0 255),
        (New-TogglePrefabVariantsNode $q116Ctx "#loc_mikoshi_cyberspace_devices" @("q116_05_mikoshi") 1),
        $q116JackInClearPoss,
        (New-SetFactNode $q116Ctx "edgerunners_q116_cyberspace_active" 1)
    )
    foreach ($d in $q116N9OrigDsts) {
        Connect-Sockets $q116Ctx $q116JackInTail $d
    }

    # False (!= 3 -> 1=Leave as V | 2=Leave as Johnny) -> existing skip-escape split
    Connect-Sockets $q116Ctx (Get-NodeSocket $q116Ctx $q116JackInSplit "False" "Output") (Get-NodeSocket $q116Ctx $q116ChoiceSplit "In" "Input")

    # Branch 1 (edgerunners_mikoshi_choice == 1 -> Enter the Well / V -> [2] q203_out)
    $q116Q203Barrier = New-PauseFactNode $q116Ctx "edgerunners_first_escape_phase" "GreaterOrEqual" 6
    $q116Q203BarrierId = [int]$q116Q203Barrier.Data.id
    $q116Q203Poss = New-SetPossesionNode $q116Ctx "Default"
    $q116Q203PossId = [int]$q116Q203Poss.Data.id
    $q116Q203ClearPoss = New-SetFactNode $q116Ctx "isPlayerPossessedByJohnny" 0
    $q116Q203ClearPossId = [int]$q116Q203ClearPoss.Data.id
    $q116Q203Tail = Connect-LinearChain $q116Ctx (Get-NodeSocket $q116Ctx $q116ChoiceSplit "True" "Output") @(
        $q116Q203Barrier,
        (New-TogglePrefabVariantsNode $q116Ctx "#loc_arasaka_tower" @("mikoshi_port_bottom") 0),
        (New-TogglePrefabVariantsNode $q116Ctx "#loc_arasaka_tower_devices_nest" @("q115_normal_elevator") 1),
        (New-TogglePrefabVariantsNode $q116Ctx "#loc_arasaka_tower_devices_nest" @("q115_solo_elevator") 0),
        $q116Q203Poss,
        $q116Q203ClearPoss
    )
    Connect-Sockets $q116Ctx $q116Q203Tail (Get-NodeSocket $q116Ctx $q116N2 "In" "Input")

    # Branch 2 (edgerunners_mikoshi_choice != 1 -> Cross the Bridge / Johnny -> [3] q204_out)
    $q116Q204Barrier = New-PauseFactNode $q116Ctx "edgerunners_first_escape_phase" "GreaterOrEqual" 6
    $q116Q204BarrierId = [int]$q116Q204Barrier.Data.id
    $q116Q204Tail = Connect-LinearChain $q116Ctx (Get-NodeSocket $q116Ctx $q116ChoiceSplit "False" "Output") @(
        $q116Q204Barrier,
        (New-TogglePrefabVariantsNode $q116Ctx "#loc_arasaka_tower" @("mikoshi_port_bottom") 0),
        (New-TogglePrefabVariantsNode $q116Ctx "#loc_arasaka_tower_devices_nest" @("q115_normal_elevator") 1),
        (New-TogglePrefabVariantsNode $q116Ctx "#loc_arasaka_tower_devices_nest" @("q115_solo_elevator") 0)
    )
    Connect-Sockets $q116Ctx $q116Q204Tail (Get-NodeSocket $q116Ctx $q116N3 "In" "Input")

    $normQ116 = Normalize-HandleOrder $q116Obj $q116Ctx.Handles

    # -------------------------------------------------------------------------
    # Patch L1: q115_solo_nest.questphase (Gate [124], [125] alt_emitters & [31] Johnny connecting_alt on fd == 0)
    # -------------------------------------------------------------------------
    $soloNestObj = Get-Content -LiteralPath $SoloNestJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $soloNestCtx = Build-GraphContext $soloNestObj

    $snN37 = Get-NodeById $soloNestCtx 37
    $snN124 = Get-NodeById $soloNestCtx 124
    $snN2 = Get-NodeById $soloNestCtx 2
    $snN125 = Get-NodeById $soloNestCtx 125
    $snN112 = Get-NodeById $soloNestCtx 112
    $snN30 = Get-NodeById $soloNestCtx 30
    $snN31 = Get-NodeById $soloNestCtx 31
    if ($null -eq $snN37 -or $null -eq $snN124 -or $null -eq $snN2 -or $null -eq $snN125 -or $null -eq $snN112 -or $null -eq $snN30 -or $null -eq $snN31) {
        throw "q115_solo_nest.questphase structural assertion failed: missing nodes [2],[30],[31],[37],[112],[124],[125]."
    }

    # Gate [37].Out -> [124].In (alt_emitters=1) on fd == 0
    $sn37Out = Get-NodeSocket $soloNestCtx $snN37 "Out" "Output"
    $sn37OrigDsts = Detach-SocketAll $soloNestCtx $sn37Out
    $snGate124 = New-ConditionNode $soloNestCtx "edgerunners_mikoshi_first_done" "Equal" 0
    $snGate124Id = [int]$snGate124.Data.id
    $sn124In = Get-NodeSocket $soloNestCtx $snN124 "In" "Input"
    Connect-Sockets $soloNestCtx $sn37Out (Get-NodeSocket $soloNestCtx $snGate124 "In" "Input")
    Connect-Sockets $soloNestCtx (Get-NodeSocket $soloNestCtx $snGate124 "True" "Output") $sn124In
    foreach ($d in $sn37OrigDsts) {
        if ($d.HandleId -ne $sn124In.HandleId) { Connect-Sockets $soloNestCtx $sn37Out $d }
    }

    # Gate [2].Out -> [125].In (alt_emitters=1, Out -> [112].In) on fd == 0; False bypasses straight to [112].In!
    $sn2Out = Get-NodeSocket $soloNestCtx $snN2 "Out" "Output"
    $sn2OrigDsts = Detach-SocketAll $soloNestCtx $sn2Out
    $snGate125 = New-ConditionNode $soloNestCtx "edgerunners_mikoshi_first_done" "Equal" 0
    $snGate125Id = [int]$snGate125.Data.id
    $sn125In = Get-NodeSocket $soloNestCtx $snN125 "In" "Input"
    $sn112In = Get-NodeSocket $soloNestCtx $snN112 "In" "Input"
    Connect-Sockets $soloNestCtx $sn2Out (Get-NodeSocket $soloNestCtx $snGate125 "In" "Input")
    Connect-Sockets $soloNestCtx (Get-NodeSocket $soloNestCtx $snGate125 "True" "Output") $sn125In
    Connect-Sockets $soloNestCtx (Get-NodeSocket $soloNestCtx $snGate125 "False" "Output") $sn112In
    foreach ($d in $sn2OrigDsts) {
        if ($d.HandleId -ne $sn125In.HandleId) { Connect-Sockets $soloNestCtx $sn2Out $d }
    }

    # Gate [30].Out -> [31].q115_12c_connecting_alt_in (Johnny "Let's make Alt at home") on fd == 0
    $sn30Out = Get-NodeSocket $soloNestCtx $snN30 "Out" "Output"
    $sn30OrigDsts = Detach-SocketAll $soloNestCtx $sn30Out
    $snGate31 = New-ConditionNode $soloNestCtx "edgerunners_mikoshi_first_done" "Equal" 0
    $snGate31Id = [int]$snGate31.Data.id
    $sn31In = Get-NodeSocket $soloNestCtx $snN31 "q115_12c_connecting_alt_in" "Input"
    Connect-Sockets $soloNestCtx $sn30Out (Get-NodeSocket $soloNestCtx $snGate31 "In" "Input")
    Connect-Sockets $soloNestCtx (Get-NodeSocket $soloNestCtx $snGate31 "True" "Output") $sn31In
    foreach ($d in $sn30OrigDsts) {
        if ($d.HandleId -ne $sn31In.HandleId) { Connect-Sockets $soloNestCtx $sn30Out $d }
    }
    $normSoloNest = Normalize-HandleOrder $soloNestObj $soloNestCtx.Handles

    # -------------------------------------------------------------------------
    # Patch L2: q115_12c_tower_nest.scene + q115_12c_tower_nest.json
    #   - Mainframe [149] 3 mutually exclusive options (A / B1 / B2)
    #   - Cloned [182']->[189']->Johnny reaction section ("Looks like we have summoned Alt.")->[76]
    #   - Cloned [146r] (Alt & Johnny lines stripped, exact [106]/[340]/[192] timing preserved)
    #   - Repeat-run Johnny VO suppression on all Johnny sections
    # -------------------------------------------------------------------------
    $nestSceneDoc = $jss.DeserializeObject([System.IO.File]::ReadAllText($NestSceneJsonPath, [System.Text.Encoding]::UTF8))
    $nestSCtx = Build-SceneDictContext $nestSceneDoc

    function Clone-SceneNodeWithFreshIds {
        param([PSCustomObject]$SCtx, $SrcNodeDict)
        $clone = $jss.DeserializeObject($jss.Serialize($SrcNodeDict))
        function Realloc-Handles($o) {
            if ($null -eq $o) { return }
            if ($o -is [System.Collections.Generic.Dictionary[string,object]]) {
                if ($o.ContainsKey("HandleId")) { $o["HandleId"] = Alloc-SceneHandleId $SCtx }
                foreach ($k in @($o.Keys)) { Realloc-Handles $o[$k] }
            } elseif ($o -is [System.Collections.IList]) {
                foreach ($it in $o) { Realloc-Handles $it }
            }
        }
        Realloc-Handles $clone
        $newNid = Alloc-SceneNodeId $SCtx
        $clone["Data"]["nodeId"]["id"] = $newNid
        if ($clone["Data"]['$type'] -eq "scnQuestNode" -and $clone["Data"].ContainsKey("questNode")) {
            $clone["Data"]["questNode"]["Data"]["id"] = $newNid
        }
        $gList = New-Object System.Collections.ArrayList
        foreach ($gn in $SCtx.Doc["Data"]["RootChunk"]["sceneGraph"]["Data"]["graph"]) { [void]$gList.Add($gn) }
        [void]$gList.Add($clone)
        $SCtx.Doc["Data"]["RootChunk"]["sceneGraph"]["Data"]["graph"] = $gList.ToArray()
        return $clone
    }

    $nest149 = Get-SceneNodeById $nestSCtx 149
    $nest182 = Get-SceneNodeById $nestSCtx 182
    $nest189 = Get-SceneNodeById $nestSCtx 189
    $nest146 = Get-SceneNodeById $nestSCtx 146
    $nest62 = Get-SceneNodeById $nestSCtx 62
    if ($null -eq $nest149 -or $null -eq $nest182 -or $null -eq $nest189 -or $null -eq $nest146 -or $null -eq $nest62) {
        throw "q115_12c_tower_nest.scene structural assertion failed: missing nodes [62],[146],[149],[182],[189]."
    }

    $nestOptB1Text = "Insert System Collapse daemon into mainframe"
    $nestOptB1Id = 9001
    $nestOptB1Ruid = "20760011512000001"
    $nestOptB1VarRuid = "20760011512000011"
    $nestOptB2Id = 9002
    $nestOptB2Ruid = "20760011512000003"
    $nestOptB2VarRuid = "20760011512000013"
    $nestJohnnyLineText = "Looks like we have summoned Alt."
    $nestJohnnyLineId = 9001
    $nestJohnnyLineRuid = "20760011512000002"
    $nestJohnnyLineVarRuid = "20760011512000012"

    Add-SceneScreenplayOption $nestSCtx $nestOptB1Id $nestOptB1Ruid $nestOptB1VarRuid $nestOptB1Text
    Add-SceneScreenplayOption $nestSCtx $nestOptB2Id $nestOptB2Ruid $nestOptB2VarRuid $nestOptB1Text
    Add-SceneScreenplayLine $nestSCtx $nestJohnnyLineId 0 14 $nestJohnnyLineRuid $nestJohnnyLineVarRuid $nestJohnnyLineText

    # Clone [62] to build new Johnny reaction section (3100ms) -> [76](0,0)
    $nestJohnnySec = Clone-SceneNodeWithFreshIds $nestSCtx $nest62
    $nestJohnnySecId = [int]$nestJohnnySec["Data"]["nodeId"]["id"]
    $nestJohnnySec["Data"]["sectionDuration"]["stu"] = 3100
    $nestJohnnySec["Data"]["events"][0]["Data"]["startTime"] = 0
    $nestJohnnySec["Data"]["events"][0]["Data"]["duration"] = 3100
    $nestJohnnySec["Data"]["events"][0]["Data"]["id"]["id"] = "20760011512000099"
    $nestJohnnySec["Data"]["events"][0]["Data"]["screenplayLineId"]["id"] = $nestJohnnyLineId
    $nestJohnnySec["Data"]["outputSockets"][0]["destinations"] = @((New-SceneInputSocketId 76 0 0))

    # Insert SetFact (edgerunners_mikoshi_alt_vo = 1) directly before $nestJohnnySecId to trigger Wave-2 johnny_001 audio-only VO
    $nestJohnnyVoType = New-StrDict; $nestJohnnyVoType['$type'] = "questSetVar_NodeType"; $nestJohnnyVoType["factName"] = "edgerunners_mikoshi_alt_vo"; $nestJohnnyVoType["setExactValue"] = 1; $nestJohnnyVoType["value"] = 1
    $nestJohnnyVoWrap = New-StrDict; $nestJohnnyVoWrap["HandleId"] = (Alloc-SceneHandleId $nestSCtx); $nestJohnnyVoWrap["Data"] = $nestJohnnyVoType
    $nestJohnnyVoQData = New-StrDict; $nestJohnnyVoQData['$type'] = "questFactsDBManagerNodeDefinition"; $nestJohnnyVoQData["type"] = $nestJohnnyVoWrap
    $nestJohnnyVoFactNodeId = Add-SceneQuestNode $nestSCtx $nestJohnnyVoQData @((New-SceneInputSocketId $nestJohnnySecId 0 0))

    # Clone [182] -> [182'] and [189] -> [189'] for Option B1 -> SetFact -> $nestJohnnySecId -> [76]
    $nest189Clone = Clone-SceneNodeWithFreshIds $nestSCtx $nest189
    $nest189CloneId = [int]$nest189Clone["Data"]["nodeId"]["id"]
    $nest189Clone["Data"]["outputSockets"][0]["destinations"] = @((New-SceneInputSocketId $nestJohnnyVoFactNodeId 0 1))

    $nest182Clone = Clone-SceneNodeWithFreshIds $nestSCtx $nest182
    $nest182CloneId = [int]$nest182Clone["Data"]["nodeId"]["id"]
    $nest182Clone["Data"]["outputSockets"][0]["destinations"] = @((New-SceneInputSocketId $nest189CloneId 0 1))

    # Clone [146] -> [146r] for Option B2: strip Alt (4097/4353/4609) & Johnny (4865) dialog lines, keep all timing & outputs ([106],[340],[192])
    $nest146r = Clone-SceneNodeWithFreshIds $nestSCtx $nest146
    $nest146rId = [int]$nest146r["Data"]["nodeId"]["id"]
    $kept146rEvs = New-Object System.Collections.ArrayList
    $evSeq = 1
    foreach ($ev in $nest146r["Data"]["events"]) {
        $ed = $ev["Data"]
        if ($ed['$type'] -eq "scnDialogLineEvent" -and ([int]$ed["screenplayLineId"]["id"] -in @(4097, 4353, 4609, 4865))) {
            continue
        }
        if ($ed.ContainsKey("id") -and $ed["id"] -is [System.Collections.Generic.Dictionary[string,object]] -and $ed["id"].ContainsKey("id")) {
            $ed["id"]["id"] = [string](20760011512000100 + $evSeq)
            $evSeq++
        }
        [void]$kept146rEvs.Add($ev)
    }
    $nest146r["Data"]["events"] = $kept146rEvs.ToArray()

    # Configure [149] 3 mutually exclusive options: A (q110>=1 && fd==0), B1 (q110==0 && fd==0), B2 (fd>=1)
    $optA = $nest149["Data"]["options"][0]
    $optBaseJson = $jss.Serialize($optA)

    $optA["questCondition"] = New-SceneLogicalAndCondObj $nestSCtx @(
        (New-SceneFactsCondObj $nestSCtx "q110_done" "GreaterOrEqual" 1),
        (New-SceneFactsCondObj $nestSCtx "edgerunners_mikoshi_first_done" "Equal" 0)
    )

    $optB1 = $jss.DeserializeObject($optBaseJson)
    $optB1["screenplayOptionId"]["id"] = $nestOptB1Id
    $optB1["questCondition"] = New-SceneLogicalAndCondObj $nestSCtx @(
        (New-SceneFactsCondObj $nestSCtx "q110_done" "Equal" 0),
        (New-SceneFactsCondObj $nestSCtx "edgerunners_mikoshi_first_done" "Equal" 0)
    )

    $optB2 = $jss.DeserializeObject($optBaseJson)
    $optB2["screenplayOptionId"]["id"] = $nestOptB2Id
    $optB2["questCondition"] = New-SceneFactsCondObj $nestSCtx "edgerunners_mikoshi_first_done" "GreaterOrEqual" 1

    $nest149["Data"]["options"] = @($optA, $optB1, $optB2)

    # Rebuild [149].outputSockets: (0,0)->A, (0,1)->B1, (0,2)->B2, preserving all name!=0 sockets
    $new149Socks = New-Object System.Collections.ArrayList
    $added149Opts = $false
    foreach ($os in @($nest149["Data"]["outputSockets"])) {
        if ([int]$os["stamp"]["name"] -eq 0) {
            if (-not $added149Opts) {
                [void]$new149Socks.Add($os) # (0,0) Option A -> vanilla [182](0,1), [336](0,1)
                $st1 = New-StrDict; $st1['$type'] = "scnOutputSocketStamp"; $st1["name"] = 0; $st1["ordinal"] = 1
                $os1 = New-StrDict; $os1['$type'] = "scnOutputSocket"; $os1["stamp"] = $st1
                $os1["destinations"] = @((New-SceneInputSocketId 336 0 1), (New-SceneInputSocketId $nest182CloneId 0 1))
                [void]$new149Socks.Add($os1)
                $st2 = New-StrDict; $st2['$type'] = "scnOutputSocketStamp"; $st2["name"] = 0; $st2["ordinal"] = 2
                $os2 = New-StrDict; $os2['$type'] = "scnOutputSocket"; $os2["stamp"] = $st2
                $os2["destinations"] = @((New-SceneInputSocketId 336 0 1), (New-SceneInputSocketId 498 0 1), (New-SceneInputSocketId $nest146rId 0 0))
                [void]$new149Socks.Add($os2)
                $added149Opts = $true
            }
        } else {
            [void]$new149Socks.Add($os)
        }
    }
    $nest149["Data"]["outputSockets"] = $new149Socks.ToArray()

    # Suppress repeat-run Johnny VO sections in q115_12c_tower_nest.scene (preserving all non-Johnny flow/exits)
    $nest36DelayId = Add-SceneDelayNode $nestSCtx 0 500 @((New-SceneInputSocketId 35 0 0))
    $nestJohnnyGates = @{
        6   = (Gate-SceneNodeOnFirstRun $nestSCtx 6   @((New-SceneInputSocketId 157 0 1)))
        23  = (Gate-SceneNodeOnFirstRun $nestSCtx 23  @((New-SceneInputSocketId 161 0 1)))
        36  = (Gate-SceneNodeOnFirstRun $nestSCtx 36  @((New-SceneInputSocketId 196 0 0), (New-SceneInputSocketId $nest36DelayId 0 1)))
        49  = (Gate-SceneNodeOnFirstRun $nestSCtx 49  @((New-SceneInputSocketId 98 0 1)))
        62  = (Gate-SceneNodeOnFirstRun $nestSCtx 62  @())
        100 = (Gate-SceneNodeOnFirstRun $nestSCtx 100 @((New-SceneInputSocketId 167 0 1)))
        127 = (Gate-SceneNodeOnFirstRun $nestSCtx 127 @((New-SceneInputSocketId 118 0 0)))
        138 = (Gate-SceneNodeOnFirstRun $nestSCtx 138 @((New-SceneInputSocketId 133 0 0)))
        143 = (Gate-SceneNodeOnFirstRun $nestSCtx 143 @((New-SceneInputSocketId 86 0 1)))
    }
    Normalize-SceneDictHandles $nestSceneDoc

    # Patch q115_12c_tower_nest.json subtitles
    $nestSubDoc = $jss.DeserializeObject([System.IO.File]::ReadAllText($NestSubJsonPath, [System.Text.Encoding]::UTF8))
    Add-SubtitleEntry $nestSubDoc $nestOptB1Ruid $nestOptB1Text
    Add-SubtitleEntry $nestSubDoc $nestOptB2Ruid $nestOptB1Text
    Add-SubtitleEntry $nestSubDoc $nestJohnnyLineRuid $nestJohnnyLineText

    # -------------------------------------------------------------------------
    # Patch L3: q115_11_netrunners_nest.scene (Skip Alt intro on fd >= 1; [759] + 1.0s delay -> [1205])
    # -------------------------------------------------------------------------
    $netrSceneDoc = $jss.DeserializeObject([System.IO.File]::ReadAllText($NetrunnersSceneJsonPath, [System.Text.Encoding]::UTF8))
    $netrSCtx = Build-SceneDictContext $netrSceneDoc
    $netr1204 = Get-SceneNodeById $netrSCtx 1204
    if ($null -eq $netr1204) { throw "q115_11_netrunners_nest.scene structural assertion failed: missing node [1204]." }

    $netrDelayId = Add-SceneDelayNode $netrSCtx 1 0 @((New-SceneInputSocketId 1205 0 0))
    $netrGateCond = New-SceneFactsCondObj $netrSCtx "edgerunners_mikoshi_first_done" "GreaterOrEqual" 1
    $netrGateId = Add-SceneConditionNode $netrSCtx $netrGateCond @(
        (New-SceneInputSocketId 759 0 0),
        (New-SceneInputSocketId $netrDelayId 0 1)
    ) @(
        (New-SceneInputSocketId 1206 0 1)
    )
    $netr1204["Data"]["outputSockets"][0]["destinations"] = @((New-SceneInputSocketId $netrGateId 0 1))
    Normalize-SceneDictHandles $netrSceneDoc

    # -------------------------------------------------------------------------
    # Patch L4: q115_12b_tower_lobby.scene (Repeat-run Johnny VO suppression on fd == 0)
    # -------------------------------------------------------------------------
    $lobbySceneDoc = $jss.DeserializeObject([System.IO.File]::ReadAllText($LobbySceneJsonPath, [System.Text.Encoding]::UTF8))
    $lobbySCtx = Build-SceneDictContext $lobbySceneDoc
    $lobbyJohnnyGates = @{
        6    = (Gate-SceneNodeOnFirstRun $lobbySCtx 6    @((New-SceneInputSocketId 262 0 0)))
        11   = (Gate-SceneNodeOnFirstRun $lobbySCtx 11   @((New-SceneInputSocketId 276 0 1)))
        31   = (Gate-SceneNodeOnFirstRun $lobbySCtx 31   @((New-SceneInputSocketId 191 0 1)))
        42   = (Gate-SceneNodeOnFirstRun $lobbySCtx 42   @((New-SceneInputSocketId 285 0 1)))
        53   = (Gate-SceneNodeOnFirstRun $lobbySCtx 53   @((New-SceneInputSocketId 194 0 1)))
        75   = (Gate-SceneNodeOnFirstRun $lobbySCtx 75   @((New-SceneInputSocketId 953 0 1)))
        86   = (Gate-SceneNodeOnFirstRun $lobbySCtx 86   @((New-SceneInputSocketId 208 0 1)))
        99   = (Gate-SceneNodeOnFirstRun $lobbySCtx 99   @((New-SceneInputSocketId 208 0 1)))
        100  = (Gate-SceneNodeOnFirstRun $lobbySCtx 100  @((New-SceneInputSocketId 581 0 0)))
        1003 = (Gate-SceneNodeOnFirstRun $lobbySCtx 1003 @())
    }
    Normalize-SceneDictHandles $lobbySceneDoc

    # Write patched JSON files
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    $patchedCpJson = Join-Path $PatchDir "cyberpunk2077.questphase.json"
    $patchedAct1Json = Join-Path $PatchDir "act_1.questphase.json"
    $patchedFbJson = Join-Path $PatchDir "final_boards.questphase.json"
    $patchedAftJson = Join-Path $PatchDir "q115_afterlife.questphase.json"
    $patchedHanJson = Join-Path $PatchDir "q115_00_hanako.questphase.json"
    $patchedSmJson = Join-Path $PatchDir "q115_solo_smasher.questphase.json"
    $patchedMikJson = Join-Path $PatchDir "q115_solo_the_mikoshi.questphase.json"
    $patchedDeathJson = Join-Path $PatchDir "q115_death.questphase.json"
    $patchedSceneJson = Join-Path $PatchDir "q115_12d_mikoshi.scene.json"
    $patchedCyberspaceJson = Join-Path $PatchDir "q116_cyberspace.questphase.json"
    $patchedSoloNestJson = Join-Path $PatchDir "q115_solo_nest.questphase.json"
    $patchedNestSceneJson = Join-Path $PatchDir "q115_12c_tower_nest.scene.json"
    $patchedNestSubJson = Join-Path $PatchDir "q115_12c_tower_nest.json.json"
    $patchedNetrSceneJson = Join-Path $PatchDir "q115_11_netrunners_nest.scene.json"
    $patchedLobbySceneJson = Join-Path $PatchDir "q115_12b_tower_lobby.scene.json"
    $patchedQ203SceneJson = Join-Path $PatchDir "q203_05_afterlife.scene.json"
    $patchedQ203AftJson = Join-Path $PatchDir "q203_afterlife.questphase.json"
    $patchedQ203LegJson = Join-Path $PatchDir "q203_legend.questphase.json"
    $patchedQ204SceneJson = Join-Path $PatchDir "q204_09_bus_station.scene.json"
    $patchedQ204DadSceneJson = Join-Path $PatchDir "q204_03_steves_dad.scene.json"
    $patchedQ204CorJson = Join-Path $PatchDir "q204_02_corridor.questphase.json"
    $patchedQ204BusJson = Join-Path $PatchDir "q204_05_bus_station.questphase.json"
    $patchedQ204RebJson = Join-Path $PatchDir "q204_reborn.questphase.json"
    $patchedQ203SubJson = Join-Path $PatchDir "q203_05_afterlife.json.json"
    $patchedQ204SubJson = Join-Path $PatchDir "q204_09_bus_station.json.json"
    $patchedQ204DadSubJson = Join-Path $PatchDir "q204_03_steves_dad.json.json"

    [System.IO.File]::WriteAllText($patchedCpJson, ($normCp | ConvertTo-Json -Depth 100), $utf8NoBom)
    [System.IO.File]::WriteAllText($patchedAct1Json, ($normAct1 | ConvertTo-Json -Depth 100), $utf8NoBom)
    [System.IO.File]::WriteAllText($patchedFbJson, ($normFb | ConvertTo-Json -Depth 100), $utf8NoBom)
    [System.IO.File]::WriteAllText($patchedAftJson, ($normAft | ConvertTo-Json -Depth 100), $utf8NoBom)
    [System.IO.File]::WriteAllText($patchedHanJson, ($normHan | ConvertTo-Json -Depth 100), $utf8NoBom)
    [System.IO.File]::WriteAllText($patchedSmJson, ($normSm | ConvertTo-Json -Depth 100), $utf8NoBom)
    [System.IO.File]::WriteAllText($patchedMikJson, ($normMik | ConvertTo-Json -Depth 100), $utf8NoBom)
    [System.IO.File]::WriteAllText($patchedDeathJson, ($normDeath | ConvertTo-Json -Depth 100), $utf8NoBom)
    [System.IO.File]::WriteAllText($patchedSceneJson, ($normScene | ConvertTo-Json -Depth 100), $utf8NoBom)
    [System.IO.File]::WriteAllText($patchedCyberspaceJson, ($normQ116 | ConvertTo-Json -Depth 100), $utf8NoBom)
    [System.IO.File]::WriteAllText($patchedSoloNestJson, ($normSoloNest | ConvertTo-Json -Depth 100), $utf8NoBom)
    [System.IO.File]::WriteAllText($patchedNestSceneJson, (Serialize-FastJson $nestSceneDoc), $utf8NoBom)
    [System.IO.File]::WriteAllText($patchedNestSubJson, (Serialize-FastJson $nestSubDoc), $utf8NoBom)
    [System.IO.File]::WriteAllText($patchedNetrSceneJson, (Serialize-FastJson $netrSceneDoc), $utf8NoBom)
    [System.IO.File]::WriteAllText($patchedLobbySceneJson, (Serialize-FastJson $lobbySceneDoc), $utf8NoBom)
    [System.IO.File]::WriteAllText($patchedQ203SceneJson, (Serialize-FastJson $q203SceneDoc), $utf8NoBom)
    [System.IO.File]::WriteAllText($patchedQ203AftJson, ($normQ203Aft | ConvertTo-Json -Depth 100), $utf8NoBom)
    [System.IO.File]::WriteAllText($patchedQ203LegJson, ($normQ203Leg | ConvertTo-Json -Depth 100), $utf8NoBom)
    [System.IO.File]::WriteAllText($patchedQ204SceneJson, (Serialize-FastJson $q204SceneDoc), $utf8NoBom)
    [System.IO.File]::WriteAllText($patchedQ204DadSceneJson, (Serialize-FastJson $q204DadSceneDoc), $utf8NoBom)
    [System.IO.File]::WriteAllText($patchedQ204CorJson, ($normQ204Cor | ConvertTo-Json -Depth 100), $utf8NoBom)
    [System.IO.File]::WriteAllText($patchedQ204BusJson, ($normQ204Bus | ConvertTo-Json -Depth 100), $utf8NoBom)
    [System.IO.File]::WriteAllText($patchedQ204RebJson, ($normQ204Reb | ConvertTo-Json -Depth 100), $utf8NoBom)
    [System.IO.File]::WriteAllText($patchedQ203SubJson, (Serialize-FastJson $q203SubDoc), $utf8NoBom)
    [System.IO.File]::WriteAllText($patchedQ204SubJson, (Serialize-FastJson $q204SubDoc), $utf8NoBom)
    [System.IO.File]::WriteAllText($patchedQ204DadSubJson, (Serialize-FastJson $q204DadSubDoc), $utf8NoBom)

    # Deserialize back to CR2W into exact vanilla depot hierarchy
    $StageQuestDir = Join-Path $StageRoot "base\quest"
    $StagePart1Dir = Join-Path $StageRoot "base\quest\main_quests\part1"
    $StageEpilogueDir = Join-Path $StageRoot "base\quest\main_quests\epilogue"
    $StageAftDir = Join-Path $StageRoot "base\quest\main_quests\part1\q115"
    $StagePhasesDir = Join-Path $StageRoot "base\quest\main_quests\part1\q115\phases"
    $StageScenesDir = Join-Path $StageRoot "base\quest\main_quests\part1\q115\scenes"
    $StageQ116PhasesDir = Join-Path $StageRoot "base\quest\main_quests\part1\q116\phases"
    $StageQ115SubDir = Join-Path $StageRoot "base\localization\en-us\subtitles\quest\q115"
    $StageQ203Dir = Join-Path $StageRoot "base\quest\main_quests\epilogue\q203"
    $StageQ203PhaseDir = Join-Path $StageRoot "base\quest\main_quests\epilogue\q203\phase"
    $StageQ203SceneDir = Join-Path $StageRoot "base\quest\main_quests\epilogue\q203\scenes"
    $StageQ204Dir = Join-Path $StageRoot "base\quest\main_quests\epilogue\q204"
    $StageQ204PhaseDir = Join-Path $StageRoot "base\quest\main_quests\epilogue\q204\phases"
    $StageQ204SceneDir = Join-Path $StageRoot "base\quest\main_quests\epilogue\q204\scenes"
    $StageQ203SubDir = Join-Path $StageRoot "base\localization\en-us\subtitles\quest\q203"
    $StageQ204SubDir = Join-Path $StageRoot "base\localization\en-us\subtitles\quest\q204"
    New-Item -ItemType Directory -Path $StageQuestDir, $StagePart1Dir, $StageEpilogueDir, $StageAftDir, $StagePhasesDir, $StageScenesDir, $StageQ116PhasesDir, $StageQ115SubDir, $StageQ203Dir, $StageQ203PhaseDir, $StageQ203SceneDir, $StageQ204Dir, $StageQ204PhaseDir, $StageQ204SceneDir, $StageQ203SubDir, $StageQ204SubDir -Force | Out-Null

    Write-Host "[4/5] Cooking patched CR2W questphases, scenes & subtitles, packing '$OutArchivePath'..."
    $cookPlan = @(
        @("cyberpunk2077", $patchedCpJson, $StageQuestDir, "cyberpunk2077.questphase"),
        @("act_1", $patchedAct1Json, $StagePart1Dir, "act_1.questphase"),
        @("final_boards", $patchedFbJson, $StageEpilogueDir, "final_boards.questphase"),
        @("q115_afterlife", $patchedAftJson, $StageAftDir, "q115_afterlife.questphase"),
        @("q115_00_hanako", $patchedHanJson, $StagePhasesDir, "q115_00_hanako.questphase"),
        @("q115_solo_smasher", $patchedSmJson, $StagePhasesDir, "q115_solo_smasher.questphase"),
        @("q115_solo_the_mikoshi", $patchedMikJson, $StagePhasesDir, "q115_solo_the_mikoshi.questphase"),
        @("q115_death", $patchedDeathJson, $StagePhasesDir, "q115_death.questphase"),
        @("q115_12d_mikoshi.scene", $patchedSceneJson, $StageScenesDir, "q115_12d_mikoshi.scene"),
        @("q116_cyberspace", $patchedCyberspaceJson, $StageQ116PhasesDir, "q116_cyberspace.questphase"),
        @("q115_solo_nest", $patchedSoloNestJson, $StagePhasesDir, "q115_solo_nest.questphase"),
        @("q115_12c_tower_nest.scene", $patchedNestSceneJson, $StageScenesDir, "q115_12c_tower_nest.scene"),
        @("q115_12c_tower_nest.sub", $patchedNestSubJson, $StageQ115SubDir, "q115_12c_tower_nest.json"),
        @("q115_11_netrunners_nest.scene", $patchedNetrSceneJson, $StageScenesDir, "q115_11_netrunners_nest.scene"),
        @("q115_12b_tower_lobby.scene", $patchedLobbySceneJson, $StageScenesDir, "q115_12b_tower_lobby.scene"),
        @("q203_05_afterlife.scene", $patchedQ203SceneJson, $StageQ203SceneDir, "q203_05_afterlife.scene"),
        @("q203_afterlife", $patchedQ203AftJson, $StageQ203PhaseDir, "q203_afterlife.questphase"),
        @("q203_legend", $patchedQ203LegJson, $StageQ203Dir, "q203_legend.questphase"),
        @("q204_09_bus_station.scene", $patchedQ204SceneJson, $StageQ204SceneDir, "q204_09_bus_station.scene"),
        @("q204_03_steves_dad.scene", $patchedQ204DadSceneJson, $StageQ204SceneDir, "q204_03_steves_dad.scene"),
        @("q204_02_corridor", $patchedQ204CorJson, $StageQ204PhaseDir, "q204_02_corridor.questphase"),
        @("q204_05_bus_station", $patchedQ204BusJson, $StageQ204PhaseDir, "q204_05_bus_station.questphase"),
        @("q204_reborn", $patchedQ204RebJson, $StageQ204Dir, "q204_reborn.questphase"),
        @("q203_05_afterlife.sub", $patchedQ203SubJson, $StageQ203SubDir, "q203_05_afterlife.json"),
        @("q204_09_bus_station.sub", $patchedQ204SubJson, $StageQ204SubDir, "q204_09_bus_station.json"),
        @("q204_03_steves_dad.sub", $patchedQ204DadSubJson, $StageQ204SubDir, "q204_03_steves_dad.json")
    )
    foreach ($item in $cookPlan) {
        $dout = Invoke-Wkit -Arguments @("convert", "deserialize", $item[1], "-o", $item[2])
        if ($dout -match "\[\s*\d+:\s*Error") { throw "WolvenKit CLI $($item[0]) deserialize error:`n$dout" }
        $cookedPath = Join-Path $item[2] $item[3]
        if (-not (Test-Path -LiteralPath $cookedPath)) { throw "Missing cooked '$cookedPath'." }
    }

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
    foreach ($dep in @(
        $Cp2077Depot, $Act1Depot, $FinalBoardsDepot,
        $AfterlifeDepot, $HanakoDepot, $SmasherDepot, $MikoshiDepot, $DeathDepot, $MikoshiSceneDepot,
        $CyberspaceDepot, $SoloNestDepot, $NestSceneDepot, $NestSubDepot, $NetrunnersSceneDepot, $LobbySceneDepot,
        $Q203SceneDepot, $Q203AfterlifeDepot, $Q203LegendDepot,
        $Q204SceneDepot, $Q204DadSceneDepot, $Q204CorridorDepot, $Q204BusDepot, $Q204RebornDepot,
        $Q203SubDepot, $Q204SubDepot, $Q204DadSubDepot
    )) {
        if ($infoOut -notmatch [regex]::Escape($dep)) {
            throw "archiveinfo -l missing expected depot path '$dep':`n$infoOut"
        }
    }

    $rtUnb = Join-Path $VerifyDir "unb"
    $rtSer = Join-Path $VerifyDir "ser"
    New-Item -ItemType Directory -Path $rtUnb, $rtSer -Force | Out-Null
    Invoke-Wkit -Arguments @("unbundle", $OutArchivePath, "-o", $rtUnb) | Out-Null
    foreach ($dep in @(
        $Cp2077Depot, $Act1Depot, $FinalBoardsDepot,
        $AfterlifeDepot, $HanakoDepot, $SmasherDepot, $MikoshiDepot, $DeathDepot, $MikoshiSceneDepot,
        $CyberspaceDepot, $SoloNestDepot, $NestSceneDepot, $NestSubDepot, $NetrunnersSceneDepot, $LobbySceneDepot,
        $Q203SceneDepot, $Q203AfterlifeDepot, $Q203LegendDepot,
        $Q204SceneDepot, $Q204DadSceneDepot, $Q204CorridorDepot, $Q204BusDepot, $Q204RebornDepot,
        $Q203SubDepot, $Q204SubDepot, $Q204DadSubDepot
    )) {
        Invoke-Wkit -Arguments @("convert", "serialize", (Join-Path $rtUnb $dep), "-o", $rtSer) | Out-Null
    }

    # Verify round-tripped Patch A0: cyberpunk2077.questphase (New + Existing Save Any-Act Solo Entry + Faraday Death Credits)
    $rtCpRaw = Get-Content -LiteralPath (Join-Path $rtSer "cyberpunk2077.questphase.json") -Raw -Encoding UTF8
    if ($rtCpRaw -notmatch '"edgerunners_trigger_direct_reaper"' -or $rtCpRaw -notmatch '"edgerunners_faraday_credits_trigger"' -or $rtCpRaw -notmatch '"InDirectSolo"') {
        throw "Round-trip cyberpunk2077.questphase missing injected facts or InDirectSolo socket."
    }
    $rtCpObj = $rtCpRaw | ConvertFrom-Json
    $rtCpCtx = Build-GraphContext $rtCpObj
    $rtCpEdges = Build-ResolvedEdgeList $rtCpObj
    $cpHas0ToNewPause = @($rtCpEdges | Where-Object { $_.Src.NodeId -eq 0 -and $_.Dst.NodeId -eq $cpNewPauseId }).Count -eq 1
    $cpHasNewPauseTo33 = @($rtCpEdges | Where-Object { $_.Src.NodeId -eq $cpNewPauseId -and $_.Dst.NodeId -eq 33 -and $_.Dst.SockName -eq "InDirectSolo" }).Count -eq 1
    $cpHasNewPauseToRearm = @($rtCpEdges | Where-Object { $_.Src.NodeId -eq $cpNewPauseId -and $_.Dst.NodeId -eq $cpRearmWaitId }).Count -eq 1
    $cpHasRearmToNewPause = @($rtCpEdges | Where-Object { $_.Src.NodeId -eq $cpRearmWaitId -and $_.Dst.NodeId -eq $cpNewPauseId }).Count -eq 1
    $cpHas0ToFaradayPause = @($rtCpEdges | Where-Object { $_.Src.NodeId -eq 0 -and $_.Dst.NodeId -eq $cpFaradayPauseId }).Count -eq 1
    $cpHasFaradayPauseToReset = @($rtCpEdges | Where-Object { $_.Src.NodeId -eq $cpFaradayPauseId -and $_.Dst.NodeId -eq $cpFaradayResetFactId }).Count -eq 1
    $cpHasFaradayResetToFade = @($rtCpEdges | Where-Object { $_.Src.NodeId -eq $cpFaradayResetFactId -and $_.Dst.NodeId -eq $cpFaradayFadeInId }).Count -eq 1
    $cpHasFaradayFadeToSwitch = @($rtCpEdges | Where-Object { $_.Src.NodeId -eq $cpFaradayFadeInId -and $_.Dst.NodeId -eq $cpFaradaySwitchScenarioId }).Count -eq 1
    $cpHasFaradaySwitchToPause = @($rtCpEdges | Where-Object { $_.Src.NodeId -eq $cpFaradaySwitchScenarioId -and $_.Dst.NodeId -eq $cpFaradayPauseId }).Count -eq 1
    $rtCpFaradaySwitch = Get-NodeById $rtCpCtx $cpFaradaySwitchScenarioId
    $cpFaradaySwitchOk = (
        $null -ne $rtCpFaradaySwitch -and
        $rtCpFaradaySwitch.Data.'$type' -eq "questUIManagerNodeDefinition" -and
        $rtCpFaradaySwitch.Data.type.Data.'$type' -eq "questSwitchToScenario_NodeType" -and
        $rtCpFaradaySwitch.Data.type.Data.startScenarioName.'$value' -eq "MenuScenario_FinalBoards" -and
        [int]$rtCpFaradaySwitch.Data.type.Data.forceOpenDuringFadeout -eq 1
    )
    $rtCpN106 = Get-NodeById $rtCpCtx 106
    $rtCp106Cond = Resolve-HandleObj $rtCpCtx $rtCpN106.Data.condition
    $cp106IsOr = ($null -ne $rtCp106Cond -and $rtCp106Cond.Data.'$type' -eq "questLogicalCondition" -and $rtCp106Cond.Data.operation -eq "OR" -and @($rtCp106Cond.Data.conditions).Count -eq 3)
    $cpHas106ToCond = @($rtCpEdges | Where-Object { $_.Src.NodeId -eq 106 -and $_.Dst.NodeId -eq $cp106CondId }).Count -eq 1
    $cpHas106CondTrueTo33 = @($rtCpEdges | Where-Object { $_.Src.NodeId -eq $cp106CondId -and $_.Src.SockName -eq "True" -and $_.Dst.NodeId -eq 33 -and $_.Dst.SockName -eq "InDirectSolo" }).Count -eq 1
    $cpHas106CondTrueToRearm = @($rtCpEdges | Where-Object { $_.Src.NodeId -eq $cp106CondId -and $_.Src.SockName -eq "True" -and $_.Dst.NodeId -eq $cpRearmWaitId }).Count -eq 1
    $cpHas106CondTrueToFaradayPause = @($rtCpEdges | Where-Object { $_.Src.NodeId -eq $cp106CondId -and $_.Src.SockName -eq "True" -and $_.Dst.NodeId -eq $cpFaradayPauseId }).Count -eq 1
    $cpHas106CondFalseToFaradayCond = @($rtCpEdges | Where-Object { $_.Src.NodeId -eq $cp106CondId -and $_.Src.SockName -eq "False" -and $_.Dst.NodeId -eq $cp106FaradayCondId }).Count -eq 1
    $cpHas106FaradayTrueToReset = @($rtCpEdges | Where-Object { $_.Src.NodeId -eq $cp106FaradayCondId -and $_.Src.SockName -eq "True" -and $_.Dst.NodeId -eq $cpFaradayResetFactId }).Count -eq 1
    $cpHas106FaradayTrueToRearm = @($rtCpEdges | Where-Object { $_.Src.NodeId -eq $cp106FaradayCondId -and $_.Src.SockName -eq "True" -and $_.Dst.NodeId -eq $cp106RearmId }).Count -eq 1
    $cpHas106FaradayTrueToNewPause = @($rtCpEdges | Where-Object { $_.Src.NodeId -eq $cp106FaradayCondId -and $_.Src.SockName -eq "True" -and $_.Dst.NodeId -eq $cpNewPauseId }).Count -eq 1
    $cpHas106FaradayFalseToRearm = @($rtCpEdges | Where-Object { $_.Src.NodeId -eq $cp106FaradayCondId -and $_.Src.SockName -eq "False" -and $_.Dst.NodeId -eq $cp106RearmId }).Count -eq 1
    $cpHas106FaradayFalseTo109 = @($rtCpEdges | Where-Object { $_.Src.NodeId -eq $cp106FaradayCondId -and $_.Src.SockName -eq "False" -and $_.Dst.NodeId -eq 109 }).Count -eq 0
    $cpHasRearmTo109 = @($rtCpEdges | Where-Object { $_.Src.NodeId -eq $cp106RearmId -and $_.Dst.NodeId -eq 109 }).Count -eq 1
    $cpHas33To91 = @($rtCpEdges | Where-Object { $_.Src.NodeId -eq 33 -and $_.Src.SockName -eq "Q115 Final Boards" -and $_.Dst.NodeId -eq 91 }).Count -eq 1
    $cpHas91To56 = @($rtCpEdges | Where-Object { $_.Src.NodeId -eq 91 -and $_.Dst.NodeId -eq 56 -and $_.Dst.SockName -eq "Q115" }).Count -eq 1
    if (-not ($cpHas0ToNewPause -and $cpHasNewPauseTo33 -and $cpHasNewPauseToRearm -and $cpHasRearmToNewPause -and $cpHas0ToFaradayPause -and $cpHasFaradayPauseToReset -and $cpHasFaradayResetToFade -and $cpHasFaradayFadeToSwitch -and $cpHasFaradaySwitchToPause -and $cpFaradaySwitchOk -and $cp106IsOr -and $cpHas106ToCond -and $cpHas106CondTrueTo33 -and $cpHas106CondTrueToRearm -and $cpHas106CondTrueToFaradayPause -and $cpHas106CondFalseToFaradayCond -and $cpHas106FaradayTrueToReset -and $cpHas106FaradayTrueToRearm -and $cpHas106FaradayTrueToNewPause -and $cpHas106FaradayFalseToRearm -and $cpHas106FaradayFalseTo109 -and $cpHasRearmTo109 -and $cpHas33To91 -and $cpHas91To56)) {
        throw "Round-trip cyberpunk2077.questphase verification failed (0->pause=$cpHas0ToNewPause, pause->33=$cpHasNewPauseTo33, pause->rearm=$cpHasNewPauseToRearm, rearm->pause=$cpHasRearmToNewPause, 0->fPause=$cpHas0ToFaradayPause, fPause->fReset=$cpHasFaradayPauseToReset, fReset->fFade=$cpHasFaradayResetToFade, fFade->fSwitch=$cpHasFaradayFadeToSwitch, fSwitch->fPause=$cpHasFaradaySwitchToPause, fSwitchOk=$cpFaradaySwitchOk, 106OR3=$cp106IsOr, 106->cond=$cpHas106ToCond, condT->33=$cpHas106CondTrueTo33, condT->rearm=$cpHas106CondTrueToRearm, condT->fPause=$cpHas106CondTrueToFaradayPause, condF->fCond=$cpHas106CondFalseToFaradayCond, fCondT->fReset=$cpHas106FaradayTrueToReset, fCondT->rearm=$cpHas106FaradayTrueToRearm, fCondT->newPause=$cpHas106FaradayTrueToNewPause, fCondF->rearm=$cpHas106FaradayFalseToRearm, fCondFNot109=$cpHas106FaradayFalseTo109, rearm->109=$cpHasRearmTo109, 33->91=$cpHas33To91, 91->56=$cpHas91To56)."
    }

    # Verify round-tripped Patch A1: act_1.questphase + embedded [161]
    $rtA1Raw = Get-Content -LiteralPath (Join-Path $rtSer "act_1.questphase.json") -Raw -Encoding UTF8
    if ($rtA1Raw -notmatch '"edgerunners_trigger_direct_reaper"' -or $rtA1Raw -notmatch '"InDirectSolo"') {
        throw "Round-trip act_1.questphase missing injected fact or InDirectSolo socket."
    }
    $rtA1Obj = $rtA1Raw | ConvertFrom-Json
    $rtA1Ctx = Build-GraphContext $rtA1Obj
    $rtA1Edges = Build-ResolvedEdgeList $rtA1Obj
    $a1HasInTo161 = @($rtA1Edges | Where-Object { $_.Src.NodeId -eq $a1InDirectSoloId -and $_.Dst.NodeId -eq 161 -and $_.Dst.SockName -eq "InDirectSolo" }).Count -eq 1
    $a1Has149ToGate = @($rtA1Edges | Where-Object { $_.Src.NodeId -eq 149 -and $_.Dst.NodeId -eq $a1Gate149Id }).Count -eq 1
    $a1Gate149TrueTo161 = @($rtA1Edges | Where-Object { $_.Src.NodeId -eq $a1Gate149Id -and $_.Src.SockName -eq "True" -and $_.Dst.NodeId -eq 161 -and $_.Dst.SockName -eq "In1" }).Count -eq 1
    $a1Gate149FalseCnt = @($rtA1Edges | Where-Object { $_.Src.NodeId -eq $a1Gate149Id -and $_.Src.SockName -eq "False" }).Count
    $a1Has161DeathTo160 = @($rtA1Edges | Where-Object { $_.Src.NodeId -eq 161 -and $_.Src.SockName -eq "death_out" -and $_.Dst.NodeId -eq 160 }).Count -eq 1
    if (-not ($a1HasInTo161 -and $a1Has149ToGate -and $a1Gate149TrueTo161 -and $a1Gate149FalseCnt -eq 0 -and $a1Has161DeathTo160)) {
        throw "Round-trip act_1.questphase top-level verification failed (in->161=$a1HasInTo161, 149->gate=$a1Has149ToGate, gateT->161=$a1Gate149TrueTo161, gateF=$a1Gate149FalseCnt, 161.death_out->160=$a1Has161DeathTo160)."
    }
    $rtA1N161 = Get-NodeById $rtA1Ctx 161
    $rtA1SubCtx = Build-SubgraphContext $rtA1Ctx $rtA1N161.Data.phaseGraph
    $rtA1SubEdges = Build-ResolvedEdgeList $rtA1Obj $rtA1N161.Data.phaseGraph
    $subVis = New-Object 'System.Collections.Generic.HashSet[int]'
    $subQ = New-Object System.Collections.Generic.Queue[int]
    [void]$subVis.Add($subInDirectSoloId); $subQ.Enqueue($subInDirectSoloId)
    $subSawLatch2 = $false; $subSawQ115Act1 = $false; $subSawSoloDef1 = $false; $subSawCut4 = $false; $subCutTo4InSolo = $false; $subReached4InSolo = $false
    while ($subQ.Count -gt 0) {
        $cur = $subQ.Dequeue()
        $nObj = Get-NodeById $rtA1SubCtx $cur
        if ($null -ne $nObj -and $nObj.Data.'$type' -eq "questFactsDBManagerNodeDefinition") {
            if ($nObj.Data.type.Data.factName -eq "edgerunners_trigger_direct_reaper" -and [int]$nObj.Data.type.Data.value -eq 2) { $subSawLatch2 = $true }
            if ($nObj.Data.type.Data.factName -eq "q115_active" -and [int]$nObj.Data.type.Data.value -eq 1) { $subSawQ115Act1 = $true }
            if ($nObj.Data.type.Data.factName -eq "q115_test_def_solo" -and [int]$nObj.Data.type.Data.value -eq 1) { $subSawSoloDef1 = $true }
        }
        foreach ($e in @($rtA1SubEdges | Where-Object { $_.Src.NodeId -eq $cur })) {
            if ($cur -eq $subCutAfterlifeId -and $e.Src.SockName -eq "CutSource" -and $e.Dst.NodeId -eq 4 -and $e.Dst.SockName -eq "CutDestination") { $subSawCut4 = $true }
            if ($cur -eq $subCutAfterlifeId -and $e.Src.SockName -eq "Out" -and $e.Dst.NodeId -eq 4 -and $e.Dst.SockName -eq "InSolo") { $subCutTo4InSolo = $true }
            if ($e.Dst.NodeId -eq 4 -and $e.Dst.SockName -eq "InSolo") { $subReached4InSolo = $true }
            if ($subVis.Add($e.Dst.NodeId)) { $subQ.Enqueue($e.Dst.NodeId) }
        }
    }
    if (-not ($subSawLatch2 -and $subSawQ115Act1 -and $subSawSoloDef1 -and $subSawCut4 -and $subCutTo4InSolo -and $subReached4InSolo)) {
        throw "Round-trip act_1 [161] embedded BFS failed (latch2=$subSawLatch2, q115Act1=$subSawQ115Act1, soloDef1=$subSawSoloDef1, cut4=$subSawCut4, cutTo4InSolo=$subCutTo4InSolo, reached4InSolo=$subReached4InSolo)."
    }

    # Verify round-tripped Patch J: final_boards.questphase embedded [12] (Reaper Death Voicemail Suppression)
    $rtFbRaw = Get-Content -LiteralPath (Join-Path $rtSer "final_boards.questphase.json") -Raw -Encoding UTF8
    if ($rtFbRaw -notmatch '"edgerunners_reaper_death_credits"') {
        throw "Round-trip final_boards.questphase missing edgerunners_reaper_death_credits."
    }
    $rtFbObj = $rtFbRaw | ConvertFrom-Json
    $rtFbCtx = Build-GraphContext $rtFbObj
    $rtFbN12 = Get-NodeById $rtFbCtx 12
    $rtFbSubCtx = Build-SubgraphContext $rtFbCtx $rtFbN12.Data.phaseGraph
    $rtFbSubEdges = Build-ResolvedEdgeList $rtFbObj $rtFbN12.Data.phaseGraph
    $fbHas48To64 = @($rtFbSubEdges | Where-Object { $_.Src.NodeId -eq 48 -and $_.Dst.NodeId -eq 64 }).Count -ge 1
    $fbHas64To52 = @($rtFbSubEdges | Where-Object { $_.Src.NodeId -eq 64 -and $_.Dst.NodeId -eq 52 }).Count -ge 1
    $fbHas68To76 = @($rtFbSubEdges | Where-Object { $_.Src.NodeId -eq 68 -and $_.Dst.NodeId -eq 76 }).Count -eq 1
    $fbHas76To71 = @($rtFbSubEdges | Where-Object { $_.Src.NodeId -eq 76 -and $_.Dst.NodeId -eq 71 }).Count -ge 1
    $fbHas71To66 = @($rtFbSubEdges | Where-Object { $_.Src.NodeId -eq 71 -and $_.Dst.NodeId -eq 66 }).Count -ge 1
    if (-not ($fbHas48To64 -and $fbHas64To52 -and $fbHas68To76 -and $fbHas76To71 -and $fbHas71To66)) {
        throw "Round-trip final_boards [12] vanilla spine verification failed (48->64=$fbHas48To64, 64->52=$fbHas64To52, 68->76=$fbHas68To76, 76->71=$fbHas76To71, 71->66=$fbHas71To66)."
    }
    # Conditional BFS helper for final_boards [12] with edgerunners_reaper_death_credits = $factVal
    function Test-FbVoicemailReach {
        param([int]$StartId, [int]$FactVal)
        $vis = New-Object 'System.Collections.Generic.HashSet[int]'
        $q = New-Object System.Collections.Generic.Queue[int]
        $socksHit = New-Object 'System.Collections.Generic.HashSet[string]'
        [void]$vis.Add($StartId); $q.Enqueue($StartId)
        while ($q.Count -gt 0) {
            $cur = $q.Dequeue()
            $curNode = Get-NodeById $rtFbSubCtx $cur
            foreach ($e in @($rtFbSubEdges | Where-Object { $_.Src.NodeId -eq $cur })) {
                if ($e.Src.SockType -eq "CutSource") { continue }
                if ($null -ne $curNode -and $curNode.Data.'$type' -eq "questConditionNodeDefinition" -and $curNode.Data.condition.Data.'$type' -eq "questFactsDBCondition" -and $curNode.Data.condition.Data.type.Data.factName -eq "edgerunners_reaper_death_credits") {
                    $condMet = ($FactVal -eq [int]$curNode.Data.condition.Data.type.Data.value)
                    if ($condMet -and $e.Src.SockName -ne "True") { continue }
                    if (-not $condMet -and $e.Src.SockName -ne "False") { continue }
                }
                if ($e.Dst.NodeId -eq 60) { [void]$socksHit.Add($e.Dst.SockName) }
                if ($vis.Add($e.Dst.NodeId)) { $q.Enqueue($e.Dst.NodeId) }
            }
        }
        return ,$socksHit
    }
    $fb68When1 = Test-FbVoicemailReach 68 1
    $fb75When1 = Test-FbVoicemailReach 75 1
    $fb68When0 = Test-FbVoicemailReach 68 0
    $fb75When0 = Test-FbVoicemailReach 75 0
    if ($fb68When1.Count -ne 0 -or $fb75When1.Count -ne 0) {
        throw "Round-trip final_boards [12] Reaper-death (fact=1) BFS MUST NOT reach [60] voicemails (from68=$($fb68When1 -join ','), from75=$($fb75When1 -join ','))."
    }
    if (-not $fb68When0.Contains("In1") -or -not $fb75When0.Contains("Prefetch")) {
        throw "Round-trip final_boards [12] vanilla (fact=0) BFS failed to reach [60].In1 and [60].Prefetch (from68=$($fb68When0 -join ','), from75=$($fb75When0 -join ','))."
    }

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

    # Verify round-tripped Patch A3 (q115_afterlife clean repeat-raid exit cut & free-roam restore)
    $rtAftCtx = Build-GraphContext $rtAftObj
    $hasInSoloToRaidPause = @($rtAftEdges | Where-Object { $_.Src.NodeId -eq $aftInSoloNodeId -and $_.Dst.NodeId -eq $aftRaidExtractPauseId }).Count -eq 1
    $hasCloseToRaidPause = @($rtAftEdges | Where-Object { $_.Src.NodeId -eq $closeHanakoNode.Data.id -and $_.Dst.NodeId -eq $aftRaidExtractPauseId }).Count -eq 1
    $has69OutSoloToRaidPause = @($rtAftEdges | Where-Object { $_.Src.NodeId -eq 69 -and $_.Src.SockName -eq "OutSolo" -and $_.Dst.NodeId -eq $aftRaidExtractPauseId }).Count -eq 1
    $hasRaidPauseToGuard = @($rtAftEdges | Where-Object { $_.Src.NodeId -eq $aftRaidExtractPauseId -and $_.Dst.NodeId -eq $aftRaidExtractGuardId }).Count -eq 1
    if (-not ($hasInSoloToRaidPause -and $hasCloseToRaidPause -and $has69OutSoloToRaidPause -and $hasRaidPauseToGuard)) {
        throw "Round-trip q115_afterlife Patch A3 entry taps failed (inSolo=$hasInSoloToRaidPause, closeHanako=$hasCloseToRaidPause, 69OutSolo=$has69OutSoloToRaidPause, pause->guard=$hasRaidPauseToGuard)."
    }
    $aftRaidVis = New-Object 'System.Collections.Generic.HashSet[int]'
    $qAftRaid = New-Object System.Collections.Generic.Queue[int]
    foreach ($e in @($rtAftEdges | Where-Object { $_.Src.NodeId -eq $aftRaidExtractGuardId -and $_.Src.SockName -eq "True" })) {
        if ($aftRaidVis.Add($e.Dst.NodeId)) { $qAftRaid.Enqueue($e.Dst.NodeId) }
    }
    $aftRaidSawCut70 = $false; $aftRaidSawTime = $false; $aftRaidSawTokens = $false; $aftRaidSawCrowd = $false
    $aftRaidSawTier1 = $false; $aftRaidSawWalk = $false; $aftRaidSawMikoshiOff = $false; $aftRaidSawNormElevOn = $false; $aftRaidSawSoloElevOff = $false
    $aftRaidSawJournal = $false
    $aftRaidRestrSrcs = New-Object 'System.Collections.Generic.HashSet[string]'
    $aftRaidFacts = New-Object 'System.Collections.Generic.HashSet[string]'
    while ($qAftRaid.Count -gt 0) {
        $cur = $qAftRaid.Dequeue()
        $nObj = Get-NodeById $rtAftCtx $cur
        if ($null -ne $nObj) {
            $nt = $nObj.Data.'$type'
            if ($nt -eq "questCharacterManagerNodeDefinition" -and $null -ne $nObj.Data.type -and $nObj.Data.type.Data.'$type' -match "Possesion") {
                throw "Round-trip q115_afterlife Patch A3 MUST NOT modify playerPossesion."
            }
            if ($nt -eq "questTimeManagerNodeDefinition" -and [int]$nObj.Data.type.Data.pause -eq 0 -and $nObj.Data.type.Data.source.'$value' -eq "q115_ripperdoc") { $aftRaidSawTime = $true }
            if ($nt -eq "questGameManagerNodeDefinition" -and $nObj.Data.type.Data.'$type' -eq "questContentTokenManager_NodeType" -and $nObj.Data.type.Data.subtype.Data.action -eq "UnblockAll") { $aftRaidSawTokens = $true }
            if ($nt -eq "questGameManagerNodeDefinition" -and $nObj.Data.type.Data.'$type' -eq "questGameplayRestrictions_NodeType" -and $nObj.Data.type.Data.action -eq "RemoveAllRestrictions") { [void]$aftRaidRestrSrcs.Add([string]$nObj.Data.type.Data.source.'$value') }
            if ($nt -eq "questCrowdManagerNodeDefinition" -and $nObj.Data.type.Data.'$type' -eq "questCrowdManagerNodeType_ControlCrowd" -and $nObj.Data.type.Data.action -eq "Enable" -and $nObj.Data.type.Data.debugSource.'$value' -eq "q115_solo_lobby_elevator") { $aftRaidSawCrowd = $true }
            if ($nt -eq "questSceneManagerNodeDefinition") {
                $st = $nObj.Data.type.Data.'$type'
                if ($st -eq "questSetTier_NodeType" -and $nObj.Data.type.Data.tier -eq "Tier1_FullGameplay" -and [int]$nObj.Data.type.Data.forceEmptyHands -eq 0) { $aftRaidSawTier1 = $true }
                if ($st -eq "questSetTier2Params_NodeType" -and $nObj.Data.type.Data.playerWalkType -eq "Normal") { $aftRaidSawWalk = $true }
            }
            if ($nt -eq "questWorldDataManagerNodeDefinition" -and $nObj.Data.type.Data.'$type' -eq "questTogglePrefabVariant_NodeType") {
                foreach ($p in @($nObj.Data.type.Data.params)) {
                    if ($p.prefabNodeRef.'$value' -eq "#loc_arasaka_tower") {
                        foreach ($vs in @($p.variantStates)) {
                            if ($vs.name.'$value' -eq "mikoshi_port_bottom" -and [int]$vs.show -eq 0) { $aftRaidSawMikoshiOff = $true }
                        }
                    }
                    if ($p.prefabNodeRef.'$value' -eq "#loc_arasaka_tower_devices_nest") {
                        foreach ($vs in @($p.variantStates)) {
                            if ($vs.name.'$value' -eq "q115_normal_elevator" -and [int]$vs.show -eq 1) { $aftRaidSawNormElevOn = $true }
                            if ($vs.name.'$value' -eq "q115_solo_elevator" -and [int]$vs.show -eq 0) { $aftRaidSawSoloElevOff = $true }
                        }
                    }
                }
            }
            if ($nt -eq "questJournalNodeDefinition" -and $nObj.Data.type.Data.'$type' -eq "questJournalQuestEntry_NodeType" -and $nObj.Data.type.Data.path.Data.realPath -eq "quests/meta/09_solo") { $aftRaidSawJournal = $true }
            if ($nt -eq "questFactsDBManagerNodeDefinition") {
                $fn = [string]$nObj.Data.type.Data.factName
                $fv = [int]$nObj.Data.type.Data.value
                if ($fn -eq "edgerunners_trigger_direct_reaper") {
                    throw "Round-trip q115_afterlife Patch A3 MUST NOT touch edgerunners_trigger_direct_reaper."
                }
                [void]$aftRaidFacts.Add("$fn=$fv")
            }
        }
        foreach ($e in @($rtAftEdges | Where-Object { $_.Src.NodeId -eq $cur })) {
            if ($e.Src.SockType -eq "CutSource") {
                if ($e.Dst.NodeId -eq 70) { $aftRaidSawCut70 = $true }
            } elseif ($aftRaidVis.Add($e.Dst.NodeId)) {
                $qAftRaid.Enqueue($e.Dst.NodeId)
            }
        }
    }
    if ($aftRaidVis.Contains(99)) {
        throw "Round-trip q115_afterlife Patch A3 BFS MUST NOT reach [99] (mikoshi_out)."
    }
    foreach ($reqRestr in @("q115_solo_tower_lobby", "q115_hanako_scene", "default")) {
        if (-not $aftRaidRestrSrcs.Contains($reqRestr)) {
            throw "Round-trip q115_afterlife Patch A3 missing RemoveAllRestrictions for '$reqRestr'."
        }
    }
    foreach ($reqFact in @("edgerunners_reaper_raid_extract_done=2", "air_traffic_off=0", "block_death_menu=0", "q115_solo_health_tick_fx=0", "q115_active=0", "q115_test_def_solo=0", "edgerunners_mikoshi_raid_phase=0")) {
        if (-not $aftRaidFacts.Contains($reqFact)) {
            throw "Round-trip q115_afterlife Patch A3 missing fact reset '$reqFact' (found: $($aftRaidFacts -join ','))."
        }
    }
    if (-not ($aftRaidSawCut70 -and $aftRaidSawTime -and $aftRaidSawTokens -and $aftRaidSawCrowd -and $aftRaidSawTier1 -and $aftRaidSawWalk -and $aftRaidSawMikoshiOff -and $aftRaidSawNormElevOn -and $aftRaidSawSoloElevOff -and $aftRaidSawJournal)) {
        throw "Round-trip q115_afterlife Patch A3 missing restore steps (cut70=$aftRaidSawCut70, time=$aftRaidSawTime, tokens=$aftRaidSawTokens, crowd=$aftRaidSawCrowd, tier1=$aftRaidSawTier1, walk=$aftRaidSawWalk, mikOff=$aftRaidSawMikoshiOff, normElev=$aftRaidSawNormElevOn, soloElev=$aftRaidSawSoloElevOff, journal=$aftRaidSawJournal)."
    }

    # Verify round-tripped q115_00_hanako.questphase
    $rtHanRaw = Get-Content -LiteralPath (Join-Path $rtSer "q115_00_hanako.questphase.json") -Raw -Encoding UTF8
    if ($rtHanRaw -notmatch '"im_sorry_little_one"' -or $rtHanRaw -notmatch '"edgerunners_trigger_direct_reaper"' -or $rtHanRaw -notmatch '"edgerunners_faraday_credits_trigger"' -or $rtHanRaw -notmatch '"MenuScenario_FinalBoards"' -or $rtHanRaw -notmatch '"OutSolo"') {
        throw "Round-trip q115_00_hanako.questphase missing expected fact, MenuScenario_FinalBoards, or OutSolo strings."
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
    $hanFalseToFaraday = @($rtHanEdges | Where-Object { $_.Src.NodeId -eq $hanCondId -and $_.Src.SockName -eq "False" -and $_.Dst.NodeId -eq $hanFaradayCondId }).Count -eq 1
    $hanFaradayFalseTo36 = @($rtHanEdges | Where-Object { $_.Src.NodeId -eq $hanFaradayCondId -and $_.Src.SockName -eq "False" -and $_.Dst.NodeId -eq 36 -and $_.Dst.SockName -eq "In1" }).Count -eq 1
    $hanFaradayTrueToResetTrig = @($rtHanEdges | Where-Object { $_.Src.NodeId -eq $hanFaradayCondId -and $_.Src.SockName -eq "True" -and $_.Dst.NodeId -eq $hanFaradayResetTrigId }).Count -eq 1
    $hanFaradayResetTrigToImSorry = @($rtHanEdges | Where-Object { $_.Src.NodeId -eq $hanFaradayResetTrigId -and $_.Dst.NodeId -eq $hanFaradayResetImSorryId }).Count -eq 1
    $hanFaradayImSorryToFade = @($rtHanEdges | Where-Object { $_.Src.NodeId -eq $hanFaradayResetImSorryId -and $_.Dst.NodeId -eq $hanFaradayFadeInId }).Count -eq 1
    $hanFaradayFadeToSwitch = @($rtHanEdges | Where-Object { $_.Src.NodeId -eq $hanFaradayFadeInId -and $_.Dst.NodeId -eq $hanFaradaySwitchId }).Count -eq 1
    $hanFaradaySwitchTo40 = @($rtHanEdges | Where-Object { $_.Src.NodeId -eq $hanFaradaySwitchId -and $_.Dst.NodeId -eq 40 -and $_.Dst.SockName -eq "In" }).Count -eq 1
    $rtHanFade = Get-NodeById $rtHanCtx $hanFaradayFadeInId
    $hanFadeOk = ($null -ne $rtHanFade -and $rtHanFade.Data.type.Data.'$type' -eq "questSetFadeInOut_NodeType" -and [int]$rtHanFade.Data.type.Data.fadeIn -eq 1 -and [Math]::Abs([double]$rtHanFade.Data.type.Data.duration - 0.3) -lt 0.01)
    $rtHanSwitch = Get-NodeById $rtHanCtx $hanFaradaySwitchId
    $hanSwitchOk = ($null -ne $rtHanSwitch -and $rtHanSwitch.Data.type.Data.'$type' -eq "questSwitchToScenario_NodeType" -and $rtHanSwitch.Data.type.Data.startScenarioName.'$value' -eq "MenuScenario_FinalBoards" -and [int]$rtHanSwitch.Data.type.Data.forceOpenDuringFadeout -eq 1)
    $hanTrueToMark = @($rtHanEdges | Where-Object { $_.Src.NodeId -eq $hanCondId -and $_.Src.SockName -eq "True" -and $_.Dst.NodeId -eq $hanMarkUsedNode.Data.id }).Count -eq 1
    $hanCutTo3 = @($rtHanEdges | Where-Object { $_.Src.NodeId -eq $hanCutId -and $_.Dst.NodeId -eq 3 -and $_.Dst.SockName -eq "CutDestination" }).Count -eq 1
    $hanCloseToOutSolo = @($rtHanEdges | Where-Object { $_.Src.NodeId -eq $hanCloseNode.Data.id -and $_.Dst.NodeId -eq $hanOutSoloId }).Count -eq 1
    if (-not ($hanFalseToFaraday -and $hanFaradayFalseTo36 -and $hanFaradayTrueToResetTrig -and $hanFaradayResetTrigToImSorry -and $hanFaradayImSorryToFade -and $hanFaradayFadeToSwitch -and $hanFaradaySwitchTo40 -and $hanFadeOk -and $hanSwitchOk -and $hanTrueToMark -and $hanCutTo3 -and $hanCloseToOutSolo)) {
        throw "Round-trip q115_00_hanako.questphase edge verification failed (false->fCond=$hanFalseToFaraday, fCondF->36=$hanFaradayFalseTo36, fCondT->rTrig=$hanFaradayTrueToResetTrig, rTrig->rImSorry=$hanFaradayResetTrigToImSorry, rImSorry->fade=$hanFaradayImSorryToFade, fade->switch=$hanFaradayFadeToSwitch, switch->40=$hanFaradaySwitchTo40, fadeOk=$hanFadeOk, switchOk=$hanSwitchOk, true->mark=$hanTrueToMark, cut->3=$hanCutTo3, close->OutSolo=$hanCloseToOutSolo)."
    }

    # Verify round-tripped q115_solo_smasher.questphase + strict True-branch edge isolation
    $rtSmRaw = Get-Content -LiteralPath (Join-Path $rtSer "q115_solo_smasher.questphase.json") -Raw -Encoding UTF8
    if ($rtSmRaw -notmatch '"edgerunners_smasher_defeated"' -or $rtSmRaw -notmatch '"alt_emitters"' -or $rtSmRaw -notmatch '"q116_04_mikoshi_intro"') {
        throw "Round-trip q115_solo_smasher.questphase missing expected condition or prefab toggle strings."
    }
    $rtSmObj = $rtSmRaw | ConvertFrom-Json
    $rtSmCtx = Build-GraphContext $rtSmObj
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
    # Verify both ForceUnseal + ForceOpen actions on both doors are visited on the True branch
    $smDoorActions = New-Object 'System.Collections.Generic.HashSet[string]'
    foreach ($nid in $trueVisited) {
        $nObj = Get-NodeById $rtSmCtx $nid
        if ($null -ne $nObj -and $nObj.Data.'$type' -eq "questInteractiveObjectManagerNodeDefinition") {
            foreach ($p in @($nObj.Data.type.Data.params)) {
                $rp = Resolve-HandleObj $rtSmCtx $p
                if ($null -ne $rp) {
                    [void]$smDoorActions.Add("$($rp.Data.objectRef.'$value')|$($rp.Data.deviceAction.'$value')")
                }
            }
        }
    }
    foreach ($reqAction in @(
        "#q116_dvc_smasher_lockdown_gate|ForceUnseal",
        "#q116_dvc_smasher_lockdown_gate|ForceOpen",
        "#q116_dvc_smasher_lockdown_gate_002|ForceUnseal",
        "#q116_dvc_smasher_lockdown_gate_002|ForceOpen",
        "#q116_dvc_mikoshi_room_door|ForceUnseal",
        "#q116_dvc_mikoshi_room_door|ForceOpen"
    )) {
        if (-not $smDoorActions.Contains($reqAction)) {
            throw "Round-trip q115_solo_smasher True branch missing door action '$reqAction'."
        }
    }
    # Assert Patch B fd==0 gates on alt_emitters & #q116_dvc_mikoshi_room_door
    $smAltGateOk = @($rtSmEdges | Where-Object { $_.Src.NodeId -eq $smAltFdGateId -and $_.Src.SockName -eq "True" -and $_.Dst.NodeId -eq $smAltEmittersId }).Count -eq 1
    $smDoorGateFalseOk = @($rtSmEdges | Where-Object { $_.Src.NodeId -eq $smDoorFdGateId -and $_.Src.SockName -eq "False" -and $_.Dst.NodeId -eq [int]$jDoneNode.Data.id }).Count -eq 1
    if (-not ($smAltGateOk -and $smDoorGateFalseOk)) {
        throw "Round-trip q115_solo_smasher fd==0 gate check failed (altGate=$smAltGateOk, doorGateFalse=$smDoorGateFalseOk)."
    }

    # Verify round-tripped q115_solo_the_mikoshi.questphase (parallel loading-guarded door open branch)
    $rtMikRaw = Get-Content -LiteralPath (Join-Path $rtSer "q115_solo_the_mikoshi.questphase.json") -Raw -Encoding UTF8
    if ($rtMikRaw -notmatch '"edgerunners_smasher_defeated"' -or $rtMikRaw -notmatch '"questNodeLoadingCondition"') {
        throw "Round-trip q115_solo_the_mikoshi.questphase missing expected condition or loading guard."
    }
    $rtMikObj = $rtMikRaw | ConvertFrom-Json
    $rtMikCtx = Build-GraphContext $rtMikObj
    $rtMikEdges = Build-ResolvedEdgeList $rtMikObj
    $mik0Targets = @($rtMikEdges | Where-Object { $_.Src.NodeId -eq 0 } | ForEach-Object { $_.Dst.NodeId })
    if (($mik0Targets -notcontains $mikFirstGate0Id) -or ($mik0Targets -notcontains $mikCondId) -or ($mik0Targets -notcontains $mikSyncCondId) -or ($mik0Targets -contains 1) -or ($mik0Targets -contains 13)) {
        throw "Round-trip q115_solo_the_mikoshi [0].Out targets mismatch (found: $($mik0Targets -join ','); expected $mikFirstGate0Id, $mikCondId, $mikSyncCondId and NOT direct 1/13)."
    }
    # Verify Patch C2 first-run (True) vs repeat-run (False) BFS isolation
    $mikFirstVis = New-Object 'System.Collections.Generic.HashSet[int]'
    $qMikFirst = New-Object System.Collections.Generic.Queue[int]
    foreach ($e in @($rtMikEdges | Where-Object { $_.Src.NodeId -eq $mikFirstGate0Id -and $_.Src.SockName -eq "True" })) {
        if ($mikFirstVis.Add($e.Dst.NodeId)) { $qMikFirst.Enqueue($e.Dst.NodeId) }
    }
    while ($qMikFirst.Count -gt 0) {
        $cur = $qMikFirst.Dequeue()
        foreach ($e in @($rtMikEdges | Where-Object { $_.Src.NodeId -eq $cur })) {
            if ($cur -eq $mikFirstGate20Id -and $e.Src.SockName -ne "True") { continue }
            if ($mikFirstVis.Add($e.Dst.NodeId)) { $qMikFirst.Enqueue($e.Dst.NodeId) }
        }
    }
    foreach ($reqFirstNode in @(1, 13, 14, $mikSetFirstDoneId, $mikClearPossId, $mikClearPossFactId, 11)) {
        if (-not $mikFirstVis.Contains($reqFirstNode)) {
            throw "Round-trip q115_solo_the_mikoshi Patch C2 first-run (True) BFS missing required node [$reqFirstNode]."
        }
    }
    $rtMikFirstDoneObj = Get-NodeById $rtMikCtx $mikSetFirstDoneId
    if ($null -eq $rtMikFirstDoneObj -or $rtMikFirstDoneObj.Data.type.Data.factName -ne "edgerunners_first_escape_phase" -or [int]$rtMikFirstDoneObj.Data.type.Data.value -ne 1) {
        throw "Round-trip q115_solo_the_mikoshi Patch C2 SetFact(edgerunners_first_escape_phase=1) node [$mikSetFirstDoneId] mismatch."
    }
    # Assert all 3 Patch C2 bypass gates ([0], [18], [20]) and Patch C door fd==0 gate hold
    $mikGate20Obj = Get-NodeById $rtMikCtx $mikFirstGate20Id
    $mikDoorGateObj = Get-NodeById $rtMikCtx $mikDoorFdGateId
    if ($null -eq $mikGate20Obj -or $mikGate20Obj.Data.condition.Data.type.Data.factName -ne "edgerunners_mikoshi_first_done") {
        throw "Round-trip q115_solo_the_mikoshi Patch C2 [20] bypass gate [$mikFirstGate20Id] missing."
    }
    if ($mikFirstGate18Id -ge 0) {
        $mikGate18Obj = Get-NodeById $rtMikCtx $mikFirstGate18Id
        if ($null -eq $mikGate18Obj -or $mikGate18Obj.Data.condition.Data.type.Data.factName -ne "edgerunners_mikoshi_first_done") {
            throw "Round-trip q115_solo_the_mikoshi Patch C2 [18] bypass gate [$mikFirstGate18Id] missing."
        }
    }
    if ($null -eq $mikDoorGateObj -or $mikDoorGateObj.Data.condition.Data.type.Data.factName -ne "edgerunners_mikoshi_first_done") {
        throw "Round-trip q115_solo_the_mikoshi Patch C door fd==0 gate [$mikDoorFdGateId] missing."
    }

    $mikRepeatVis = New-Object 'System.Collections.Generic.HashSet[int]'
    $qMikRep = New-Object System.Collections.Generic.Queue[int]
    foreach ($e in @($rtMikEdges | Where-Object { $_.Src.NodeId -eq $mikFirstGate0Id -and $_.Src.SockName -eq "False" })) {
        if ($mikRepeatVis.Add($e.Dst.NodeId)) { $qMikRep.Enqueue($e.Dst.NodeId) }
    }
    while ($qMikRep.Count -gt 0) {
        $cur = $qMikRep.Dequeue()
        foreach ($e in @($rtMikEdges | Where-Object { $_.Src.NodeId -eq $cur })) {
            if ($mikRepeatVis.Add($e.Dst.NodeId)) { $qMikRep.Enqueue($e.Dst.NodeId) }
        }
    }
    if (-not $mikRepeatVis.Contains($mikSetPhase1Id)) {
        throw "Round-trip q115_solo_the_mikoshi Patch C2 repeat (False) BFS missing SetFact(edgerunners_mikoshi_raid_phase=1) [$mikSetPhase1Id]."
    }
    $rtMikPhase1Obj = Get-NodeById $rtMikCtx $mikSetPhase1Id
    if ($null -eq $rtMikPhase1Obj -or $rtMikPhase1Obj.Data.type.Data.factName -ne "edgerunners_mikoshi_raid_phase" -or [int]$rtMikPhase1Obj.Data.type.Data.value -ne 1) {
        throw "Round-trip q115_solo_the_mikoshi Patch C2 SetFact(edgerunners_mikoshi_raid_phase=1) node [$mikSetPhase1Id] mismatch."
    }
    foreach ($forbRepNode in @(1, 13, 14, 15, 28, 11)) {
        if ($mikRepeatVis.Contains($forbRepNode)) {
            throw "Round-trip q115_solo_the_mikoshi Patch C2 repeat (False) BFS MUST NOT reach vanilla node [$forbRepNode]."
        }
    }
    $mikHasSyncEdge = @($rtMikEdges | Where-Object { $_.Src.NodeId -eq $mikSyncCondId -and $_.Src.SockName -eq "True" -and $_.Dst.NodeId -eq $mikSyncSetId }).Count -eq 1
    $mikSyncSetObj = Get-NodeById $rtMikCtx $mikSyncSetId
    $mikSyncSetOk = ($null -ne $mikSyncSetObj -and $mikSyncSetObj.Data.'$type' -eq "questFactsDBManagerNodeDefinition" -and $mikSyncSetObj.Data.type.Data.factName -eq "edgerunners_smasher_defeated" -and [int]$mikSyncSetObj.Data.type.Data.value -eq 1)
    if (-not ($mikHasSyncEdge -and $mikSyncSetOk)) {
        throw "Round-trip q115_solo_the_mikoshi Smasher bidirectional sync verification failed (edge=$mikHasSyncEdge, setOk=$mikSyncSetOk)."
    }
    $mikTrueVisited = New-Object 'System.Collections.Generic.HashSet[int]'
    $mq = New-Object System.Collections.Generic.Queue[int]
    foreach ($e in @($rtMikEdges | Where-Object { $_.Src.NodeId -eq $mikCondId -and $_.Src.SockName -eq "True" })) {
        if ($mikTrueVisited.Add($e.Dst.NodeId)) { $mq.Enqueue($e.Dst.NodeId) }
    }
    while ($mq.Count -gt 0) {
        $cur = $mq.Dequeue()
        foreach ($e in @($rtMikEdges | Where-Object { $_.Src.NodeId -eq $cur })) {
            if ($mikTrueVisited.Add($e.Dst.NodeId)) { $mq.Enqueue($e.Dst.NodeId) }
        }
    }
    $mikLoadedRefs = New-Object 'System.Collections.Generic.HashSet[string]'
    $mikDoorActions = New-Object 'System.Collections.Generic.HashSet[string]'
    $mikHasPortBottom = $false
    foreach ($nid in $mikTrueVisited) {
        $nObj = Get-NodeById $rtMikCtx $nid
        if ($null -eq $nObj) { continue }
        if ($nObj.Data.'$type' -eq "questWorldDataManagerNodeDefinition" -and $nObj.Data.type.Data.'$type' -eq "questTogglePrefabVariant_NodeType") {
            foreach ($p in @($nObj.Data.type.Data.params)) {
                if ($p.prefabNodeRef.'$value' -eq "#loc_arasaka_tower") {
                    foreach ($vs in @($p.variantStates)) {
                        if ($vs.name.'$value' -eq "mikoshi_port_bottom" -and [int]$vs.show -eq 1) {
                            $mikHasPortBottom = $true
                        }
                    }
                }
            }
        } elseif ($nObj.Data.'$type' -eq "questPauseConditionNodeDefinition" -and $nObj.Data.condition.Data.'$type' -eq "questNodeLoadingCondition") {
            [void]$mikLoadedRefs.Add([string]$nObj.Data.condition.Data.objectRef.'$value')
        } elseif ($nObj.Data.'$type' -eq "questInteractiveObjectManagerNodeDefinition") {
            foreach ($p in @($nObj.Data.type.Data.params)) {
                $rp = Resolve-HandleObj $rtMikCtx $p
                if ($null -ne $rp) {
                    [void]$mikDoorActions.Add("$($rp.Data.objectRef.'$value')|$($rp.Data.deviceAction.'$value')")
                }
            }
        }
    }
    if (-not $mikHasPortBottom) {
        throw "Round-trip q115_solo_the_mikoshi True branch missing #loc_arasaka_tower[mikoshi_port_bottom=1] toggle."
    }
    foreach ($reqRef in @("#q116_dvc_smasher_lockdown_gate", "#q116_dvc_smasher_lockdown_gate_002", "#q116_dvc_mikoshi_room_door")) {
        if (-not $mikLoadedRefs.Contains($reqRef)) {
            throw "Round-trip q115_solo_the_mikoshi True branch missing questNodeLoadingCondition for '$reqRef'."
        }
    }
    foreach ($reqAction in @(
        "#q116_dvc_smasher_lockdown_gate|ForceUnseal",
        "#q116_dvc_smasher_lockdown_gate|ForceOpen",
        "#q116_dvc_smasher_lockdown_gate_002|ForceUnseal",
        "#q116_dvc_smasher_lockdown_gate_002|ForceOpen",
        "#q116_dvc_mikoshi_room_door|ForceUnseal",
        "#q116_dvc_mikoshi_room_door|ForceOpen"
    )) {
        if (-not $mikDoorActions.Contains($reqAction)) {
            throw "Round-trip q115_solo_the_mikoshi True branch missing door action '$reqAction'."
        }
    }

    # Verify round-tripped q115_death.questphase (Patch D: in-tower Reaper Dev Skip -> q115_solo_smasher.In2)
    $rtDeathRaw = Get-Content -LiteralPath (Join-Path $rtSer "q115_death.questphase.json") -Raw -Encoding UTF8
    if ($rtDeathRaw -notmatch '"edgerunners_dev_skip_to_mikoshi"' -or $rtDeathRaw -notmatch '"edgerunners_smasher_defeated"' -or $rtDeathRaw -notmatch 'quests/meta/09_solo/404/00b_find_way') {
        throw "Round-trip q115_death.questphase missing injected dev-skip fact or 00b_find_way journal strings."
    }
    $rtDeathObj = $rtDeathRaw | ConvertFrom-Json
    $rtDeathEdges = Build-ResolvedEdgeList $rtDeathObj
    $dHas22ToPause = @($rtDeathEdges | Where-Object { $_.Src.NodeId -eq 22 -and $_.Dst.NodeId -eq $deathPauseId }).Count -eq 1
    $dHas36ToPause = @($rtDeathEdges | Where-Object { $_.Src.NodeId -eq 36 -and $_.Dst.NodeId -eq $deathPauseId }).Count -eq 1
    $dHasPauseToGuard = @($rtDeathEdges | Where-Object { $_.Src.NodeId -eq $deathPauseId -and $_.Dst.NodeId -eq $deathGuardId }).Count -eq 1
    $dHasGuardTrueToMark = @($rtDeathEdges | Where-Object { $_.Src.NodeId -eq $deathGuardId -and $_.Src.SockName -eq "True" -and $_.Dst.NodeId -eq $deathMarkUsedNode.Data.id }).Count -eq 1
    $dHasCutTo26 = @($rtDeathEdges | Where-Object { $_.Src.NodeId -eq $deathCutId -and $_.Dst.NodeId -eq 26 -and $_.Dst.SockName -eq "CutDestination" }).Count -eq 1
    $dHasCutTo27 = @($rtDeathEdges | Where-Object { $_.Src.NodeId -eq $deathCutId -and $_.Dst.NodeId -eq 27 -and $_.Dst.SockName -eq "CutDestination" }).Count -eq 1
    $dHasCloseTo28In2 = @($rtDeathEdges | Where-Object { $_.Src.NodeId -eq $deathCloseLobbyObjNode.Data.id -and $_.Dst.NodeId -eq 28 -and $_.Dst.SockName -eq "In2" }).Count -eq 1
    $dHas30ToReaperCred = @($rtDeathEdges | Where-Object { $_.Src.NodeId -eq 30 -and $_.Src.SockName -eq "Out1" -and $_.Dst.NodeId -eq $deathSetReaperCredId }).Count -eq 1
    $dHasReaperCredTo46 = @($rtDeathEdges | Where-Object { $_.Src.NodeId -eq $deathSetReaperCredId -and $_.Dst.NodeId -eq 46 -and $_.Dst.SockName -eq "In" }).Count -eq 1
    $rtDeathCtx = Build-GraphContext $rtDeathObj
    $rtDeathReaperNode = Get-NodeById $rtDeathCtx $deathSetReaperCredId
    $dReaperNodeOk = ($null -ne $rtDeathReaperNode -and $rtDeathReaperNode.Data.type.Data.factName -eq "edgerunners_reaper_death_credits" -and [int]$rtDeathReaperNode.Data.type.Data.value -eq 1)
    if (-not ($dHas22ToPause -and $dHas36ToPause -and $dHasPauseToGuard -and $dHasGuardTrueToMark -and $dHasCutTo26 -and $dHasCutTo27 -and $dHasCloseTo28In2 -and $dHas30ToReaperCred -and $dHasReaperCredTo46 -and $dReaperNodeOk)) {
        throw "Round-trip q115_death.questphase edge verification failed (22->pause=$dHas22ToPause, 36->pause=$dHas36ToPause, pause->guard=$dHasPauseToGuard, guardTrue->mark=$dHasGuardTrueToMark, cut->26=$dHasCutTo26, cut->27=$dHasCutTo27, close->28.In2=$dHasCloseTo28In2, 30->reaperCred=$dHas30ToReaperCred, reaperCred->46=$dHasReaperCredTo46, reaperNodeOk=$dReaperNodeOk)."
    }

    # Verify round-tripped q115_12d_mikoshi.scene (Patch E: 4 Alt dialog lines removed, core scene nodes preserved)
    $rtSceneObj = Get-Content -LiteralPath (Join-Path $rtSer "q115_12d_mikoshi.scene.json") -Raw -Encoding UTF8 | ConvertFrom-Json
    $rtSceneNodes = @($rtSceneObj.Data.RootChunk.sceneGraph.Data.graph)
    $rtSceneIds = New-Object 'System.Collections.Generic.HashSet[int]'
    $rtFoundForbiddenAlt = New-Object System.Collections.Generic.List[int]
    $rtNode157HasV2305 = $false
    foreach ($sn in $rtSceneNodes) {
        $snid = [int]$sn.Data.nodeId.id
        [void]$rtSceneIds.Add($snid)
        if ($sn.Data.PSObject.Properties['events'] -and $null -ne $sn.Data.events) {
            foreach ($ev in @($sn.Data.events)) {
                if ($ev.Data.'$type' -eq "scnDialogLineEvent") {
                    $lid = [int]$ev.Data.screenplayLineId.id
                    if ($lid -in @(2561, 2817, 3073, 4097)) {
                        $rtFoundForbiddenAlt.Add($lid) | Out-Null
                    }
                    if ($snid -eq 157 -and $lid -eq 2305) {
                        $rtNode157HasV2305 = $true
                    }
                }
            }
        }
    }
    foreach ($reqSceneNode in @(150, 157, 160, 161, 170, 207, 346, 458, 540, 505, 3803)) {
        if (-not $rtSceneIds.Contains($reqSceneNode)) {
            throw "Round-trip q115_12d_mikoshi.scene missing required node [$reqSceneNode]."
        }
    }
    if ($rtFoundForbiddenAlt.Count -ne 0) {
        throw "Round-trip q115_12d_mikoshi.scene still contains forbidden Alt dialog line(s): $($rtFoundForbiddenAlt -join ',')."
    }
    if (-not $rtNode157HasV2305) {
        throw "Round-trip q115_12d_mikoshi.scene node 157 missing preserved V dialog line 2305."
    }
    # Verify Patch E2: [150] !-> 816/426; [346] zero skanim/camera events, -> 201/152/476, !-> 3761; [458] !-> 411/553
    $rtSceneMap = @{}
    foreach ($sn in $rtSceneNodes) { $rtSceneMap[[int]$sn.Data.nodeId.id] = $sn }
    function Get-SceneNodeDstIds($snObj) {
        $ids = New-Object System.Collections.Generic.List[int]
        foreach ($sk in @($snObj.Data.outputSockets)) {
            foreach ($d in @($sk.destinations)) { $ids.Add([int]$d.nodeId.id) | Out-Null }
        }
        return @($ids)
    }
    $rt150Dsts = Get-SceneNodeDstIds $rtSceneMap[150]
    if (($rt150Dsts -contains 816) -or ($rt150Dsts -contains 426)) {
        throw "Round-trip q115_12d_mikoshi.scene Patch E2 failed: [150] still targets 816 or 426."
    }
    $rt346Dsts = Get-SceneNodeDstIds $rtSceneMap[346]
    if (($rt346Dsts -contains 3761) -or ($rt346Dsts -notcontains 201) -or ($rt346Dsts -notcontains 152) -or ($rt346Dsts -notcontains 476)) {
        throw "Round-trip q115_12d_mikoshi.scene Patch E2 failed: [346] destinations invalid ($($rt346Dsts -join ','))."
    }
    foreach ($ev346 in @($rtSceneMap[346].Data.events)) {
        $t346 = [string]$ev346.Data.'$type'
        if ($t346 -eq "scnPlaySkAnimEvent" -or $t346 -eq "scneventsCameraParamsEvent") {
            throw "Round-trip q115_12d_mikoshi.scene Patch E2 failed: [346] still has forbidden event '$t346'."
        }
    }
    $rt458Dsts = Get-SceneNodeDstIds $rtSceneMap[458]
    if (($rt458Dsts -contains 411) -or ($rt458Dsts -contains 553)) {
        throw "Round-trip q115_12d_mikoshi.scene Patch E2 failed: [458] still targets 411 or 553."
    }

    # --- Verify round-tripped Patch F: q203_05_afterlife.scene & subtitle ---
    $rtQ203Sub = $jss.DeserializeObject([System.IO.File]::ReadAllText((Join-Path $rtSer "q203_05_afterlife.json.json"), [System.Text.Encoding]::UTF8))
    $rtQ203SubMap = @{}
    foreach ($e in $rtQ203Sub["Data"]["RootChunk"]["root"]["Data"]["entries"]) {
        $rtQ203SubMap[[string]$e["stringId"]] = [string]$e["femaleVariant"]
    }
    if (-not $rtQ203SubMap.ContainsKey($q203OptRuid) -or $rtQ203SubMap[$q203OptRuid] -ne $optOutText) {
        throw "Round-trip q203_05_afterlife.json subtitle missing '$q203OptRuid' -> '$optOutText'."
    }

    $rtQ203Scene = $jss.DeserializeObject([System.IO.File]::ReadAllText((Join-Path $rtSer "q203_05_afterlife.scene.json"), [System.Text.Encoding]::UTF8))
    $rtQ203OptMap = @{}
    foreach ($o in $rtQ203Scene["Data"]["RootChunk"]["screenplayStore"]["options"]) {
        $rtQ203OptMap[[int]$o["itemId"]["id"]] = [string]$o["locstringId"]["ruid"]
    }
    if ($rtQ203OptMap[7426] -ne $q203OptRuid) {
        throw "Round-trip q203_05_afterlife.scene screenplayOptionId 7426 ruid mismatch ('$($rtQ203OptMap[7426])' != '$q203OptRuid')."
    }
    $rtQ203ById = @{}
    foreach ($sn in $rtQ203Scene["Data"]["RootChunk"]["sceneGraph"]["Data"]["graph"]) {
        $rtQ203ById[[int]$sn["Data"]["nodeId"]["id"]] = $sn["Data"]
    }
    $rt440 = $rtQ203ById[440]
    if (@($rt440["options"]).Count -ne 1 -or [int]$rt440["options"][0]["screenplayOptionId"]["id"] -ne 2818) {
        throw "Round-trip q203_05_afterlife.scene [440] MUST remain untouched vanilla (options.Count == 1, id == 2818)."
    }
    $rt369 = $rtQ203ById[369]
    if (@($rt369["options"]).Count -ne 2 -or [int]$rt369["options"][0]["screenplayOptionId"]["id"] -ne 7426 -or [int]$rt369["options"][1]["screenplayOptionId"]["id"] -ne 1026) {
        throw "Round-trip q203_05_afterlife.scene [369] option order mismatch (expected [7426, 1026])."
    }
    if (@($rt369["options"][0]["iconTagIds"]).Count -ne 0) {
        throw "Round-trip q203_05_afterlife.scene [369] opt0 expected empty iconTagIds."
    }
    $rt369S0Dsts = @($rt369["outputSockets"] | Where-Object { [int]$_["stamp"]["name"] -eq 0 -and [int]$_["stamp"]["ordinal"] -eq 0 } | ForEach-Object { $_["destinations"] } | ForEach-Object { [int]$_["nodeId"]["id"] })
    $rt369S1Dsts = @($rt369["outputSockets"] | Where-Object { [int]$_["stamp"]["name"] -eq 0 -and [int]$_["stamp"]["ordinal"] -eq 1 } | ForEach-Object { $_["destinations"] } | ForEach-Object { [int]$_["nodeId"]["id"] })
    $rt369Out6Dsts = @($rt369["outputSockets"] | Where-Object { [int]$_["stamp"]["name"] -eq 6 -and [int]$_["stamp"]["ordinal"] -eq 0 } | ForEach-Object { $_["destinations"] } | ForEach-Object { [int]$_["nodeId"]["id"] })
    if (($rt369S0Dsts -notcontains $q203SetFactNodeId) -or ($rt369S1Dsts -notcontains 239) -or ($rt369Out6Dsts -notcontains 746)) {
        throw "Round-trip q203_05_afterlife.scene [369] socket wiring mismatch (opt0->$($rt369S0Dsts -join ','), opt1->$($rt369S1Dsts -join ','), out6->$($rt369Out6Dsts -join ','))."
    }
    $rtQ203SetNode = $rtQ203ById[$q203SetFactNodeId]
    $rtQ203SetDsts = @($rtQ203SetNode["outputSockets"][0]["destinations"] | ForEach-Object { [int]$_["nodeId"]["id"] })
    if ($rtQ203SetNode["questNode"]["Data"]["type"]["Data"]["factName"] -ne "edgerunners_q203_opt_out" -or ($rtQ203SetDsts -notcontains 1057) -or ($rtQ203SetDsts -notcontains 1246) -or ($rtQ203SetDsts -notcontains 246) -or ($rtQ203SetDsts -contains 1065)) {
        throw "Round-trip q203_05_afterlife.scene opt-out quest node [$q203SetFactNodeId] failed to set edgerunners_q203_opt_out and route to [1057, 1246, 246] (no 1065); found: $($rtQ203SetDsts -join ',')."
    }

    # --- Verify round-tripped Patch G: q204_09_bus_station.scene & subtitle ---
    $rtQ204Sub = $jss.DeserializeObject([System.IO.File]::ReadAllText((Join-Path $rtSer "q204_09_bus_station.json.json"), [System.Text.Encoding]::UTF8))
    $rtQ204SubMap = @{}
    foreach ($e in $rtQ204Sub["Data"]["RootChunk"]["root"]["Data"]["entries"]) {
        $rtQ204SubMap[[string]$e["stringId"]] = [string]$e["femaleVariant"]
    }
    if ($rtQ204SubMap[$q204Opt189Ruid] -ne $optOutText -or $rtQ204SubMap[$q204Opt191Ruid] -ne $optOutText) {
        throw "Round-trip q204_09_bus_station.json subtitle missing expected opt-out entries."
    }

    $rtQ204Scene = $jss.DeserializeObject([System.IO.File]::ReadAllText((Join-Path $rtSer "q204_09_bus_station.scene.json"), [System.Text.Encoding]::UTF8))
    $rtQ204OptMap = @{}
    foreach ($o in $rtQ204Scene["Data"]["RootChunk"]["screenplayStore"]["options"]) {
        $rtQ204OptMap[[int]$o["itemId"]["id"]] = [string]$o["locstringId"]["ruid"]
    }
    if ($rtQ204OptMap[1538] -ne $q204Opt189Ruid -or $rtQ204OptMap[1794] -ne $q204Opt191Ruid) {
        throw "Round-trip q204_09_bus_station.scene screenplayOptionId ruid mismatch."
    }
    $rtQ204ById = @{}
    foreach ($sn in $rtQ204Scene["Data"]["RootChunk"]["sceneGraph"]["Data"]["graph"]) {
        $rtQ204ById[[int]$sn["Data"]["nodeId"]["id"]] = $sn["Data"]
    }
    $rt189 = $rtQ204ById[189]
    $rt191 = $rtQ204ById[191]
    if ([int]$rt189["options"][0]["screenplayOptionId"]["id"] -ne 1538 -or [int]$rt189["options"][1]["screenplayOptionId"]["id"] -ne 770) {
        throw "Round-trip q204_09_bus_station.scene [189] option order mismatch (expected [1538, 770])."
    }
    if ([int]$rt191["options"][0]["screenplayOptionId"]["id"] -ne 1794 -or [int]$rt191["options"][1]["screenplayOptionId"]["id"] -ne 1282) {
        throw "Round-trip q204_09_bus_station.scene [191] option order mismatch (expected [1794, 1282])."
    }
    # BFS from [189].opt0 and [191].opt0 in scene graph to verify BOTH traverse all 7 undo nodes + tail SetFact -> [2] (Terminating)
    foreach ($checkPair in @(
        @("189", $rt189, $q204UndoRestrId, 223),
        @("191", $rt191, $q204UndoRestrId, 930)
    )) {
        $lbl = $checkPair[0]; $cNode = $checkPair[1]; $expStart = $checkPair[2]; $expVanilla = $checkPair[3]
        $s0Dsts = @($cNode["outputSockets"] | Where-Object { [int]$_["stamp"]["name"] -eq 0 -and [int]$_["stamp"]["ordinal"] -eq 0 } | ForEach-Object { $_["destinations"] } | ForEach-Object { [int]$_["nodeId"]["id"] })
        $s1Dsts = @($cNode["outputSockets"] | Where-Object { [int]$_["stamp"]["name"] -eq 0 -and [int]$_["stamp"]["ordinal"] -eq 1 } | ForEach-Object { $_["destinations"] } | ForEach-Object { [int]$_["nodeId"]["id"] })
        if (($s0Dsts -notcontains $expStart) -or ($s1Dsts -notcontains $expVanilla)) {
            throw "Round-trip q204_09_bus_station.scene [$lbl] socket wiring mismatch (opt0->$($s0Dsts -join ','), opt1->$($s1Dsts -join ','))."
        }
        $scnVis = New-Object 'System.Collections.Generic.HashSet[int]'
        $sq = New-Object System.Collections.Generic.Queue[int]
        [void]$scnVis.Add($expStart); $sq.Enqueue($expStart)
        $sawFact = $false; $sawRestr = $false; $sawHud = $false; $sawTier1 = $false; $sawWalk = $false; $sawWard = $false; $sawCol = $false; $sawDoor = $false
        while ($sq.Count -gt 0) {
            $curId = $sq.Dequeue()
            $curN = $rtQ204ById[$curId]
            if ($curN['$type'] -eq "scnQuestNode") {
                $qd = $curN["questNode"]["Data"]
                $qt = $qd['$type']
                if ($qt -eq "questFactsDBManagerNodeDefinition" -and $qd["type"]["Data"]["factName"] -eq "edgerunners_q204_opt_out") { $sawFact = $true }
                if ($qt -eq "questGameManagerNodeDefinition" -and $qd["type"]["Data"]['$type'] -eq "questGameplayRestrictions_NodeType" -and $qd["type"]["Data"]["action"] -eq "RemoveAllRestrictions" -and $qd["type"]["Data"]["source"]['$value'] -eq "q204_ending") { $sawRestr = $true }
                if ($qt -eq "questUIManagerNodeDefinition" -and $qd["type"]["Data"]['$type'] -eq "questSetHUDEntryForcedVisibility_NodeType" -and $qd["type"]["Data"]["hudVisibilityPreset"]['$value'] -eq "HUDPreset.T5" -and $qd["type"]["Data"]["visibility"] -eq "TierVisibility") { $sawHud = $true }
                if ($qt -eq "questSceneManagerNodeDefinition" -and $qd["type"]["Data"]['$type'] -eq "questSetTier_NodeType" -and $qd["type"]["Data"]["tier"] -eq "Tier1_FullGameplay" -and [int]$qd["type"]["Data"]["forceEmptyHands"] -eq 0) { $sawTier1 = $true }
                if ($qt -eq "questSceneManagerNodeDefinition" -and $qd["type"]["Data"]['$type'] -eq "questSetTier2Params_NodeType" -and $qd["type"]["Data"]["playerWalkType"] -eq "Normal") { $sawWalk = $true }
                if ($qt -eq "questEventManagerNodeDefinition" -and $qd["managerName"] -eq "WardrobeManager" -and $qd["event"]["Data"]['$type'] -eq "DisableVisualOverride" -and [int]$qd["event"]["Data"]["blockReequipping"] -eq 0) { $sawWard = $true }
                if ($qt -eq "questWorldDataManagerNodeDefinition" -and $qd["type"]["Data"]['$type'] -eq "questTogglePrefabVariant_NodeType") {
                    foreach ($p in @($qd["type"]["Data"]["params"])) {
                        if ($p["prefabNodeRef"]['$value'] -eq "#q204_pr_bus_station") {
                            foreach ($vs in @($p["variantStates"])) {
                                if ($vs["name"]['$value'] -eq "var_collision" -and [int]$vs["show"] -eq 0) { $sawCol = $true }
                            }
                        }
                    }
                }
                if ($qt -eq "questVehicleNodeDefinition" -and $qd["type"]["Data"]['$type'] -eq "questToggleDoor_NodeType" -and $qd["type"]["Data"]["door"] -eq "seat_front_right" -and $qd["type"]["Data"]["doorAction"] -eq "ForceOpen") { $sawDoor = $true }
            }
            foreach ($os in @($curN["outputSockets"])) {
                foreach ($dst in @($os["destinations"])) {
                    $did = [int]$dst["nodeId"]["id"]
                    if ($scnVis.Add($did)) { $sq.Enqueue($did) }
                }
            }
        }
        if (-not ($sawRestr -and $sawHud -and $sawTier1 -and $sawWalk -and $sawWard -and $sawCol -and $sawDoor -and $sawFact -and $scnVis.Contains(2))) {
            throw "Round-trip q204_09_bus_station.scene [$lbl] opt-out BFS failed (restr=$sawRestr, hud=$sawHud, tier1=$sawTier1, walk=$sawWalk, ward=$sawWard, col=$sawCol, door=$sawDoor, fact=$sawFact, end2=$($scnVis.Contains(2)))."
        }
    }
    # Assert shared tail SetFact node runs LAST directly before [2] (Terminating scnEndNode)
    $rtQ204SetTailNode = $rtQ204ById[$q204SetTailNodeId]
    $rtQ204SetTailDsts = @($rtQ204SetTailNode["outputSockets"][0]["destinations"] | ForEach-Object { [int]$_["nodeId"]["id"] })
    if ($rtQ204SetTailDsts.Count -ne 1 -or $rtQ204SetTailDsts[0] -ne 2) {
        throw "Round-trip q204_09_bus_station.scene tail SetFact node [$q204SetTailNodeId] must target [2] directly (found: $($rtQ204SetTailDsts -join ','))."
    }

    # --- Verify round-tripped Patch G2: q204_03_steves_dad.scene & subtitle ---
    $rtQ204DadSub = $jss.DeserializeObject([System.IO.File]::ReadAllText((Join-Path $rtSer "q204_03_steves_dad.json.json"), [System.Text.Encoding]::UTF8))
    $rtQ204DadSubMap = @{}
    foreach ($e in $rtQ204DadSub["Data"]["RootChunk"]["root"]["Data"]["entries"]) {
        $rtQ204DadSubMap[[string]$e["stringId"]] = [string]$e["femaleVariant"]
    }
    if (-not $rtQ204DadSubMap.ContainsKey($q204DadOpt160Ruid) -or $rtQ204DadSubMap[$q204DadOpt160Ruid] -ne $optOutText) {
        throw "Round-trip q204_03_steves_dad.json subtitle missing '$q204DadOpt160Ruid' -> '$optOutText'."
    }

    $rtQ204DadScene = $jss.DeserializeObject([System.IO.File]::ReadAllText((Join-Path $rtSer "q204_03_steves_dad.scene.json"), [System.Text.Encoding]::UTF8))
    $rtQ204DadOptMap = @{}
    foreach ($o in $rtQ204DadScene["Data"]["RootChunk"]["screenplayStore"]["options"]) {
        $rtQ204DadOptMap[[int]$o["itemId"]["id"]] = [string]$o["locstringId"]["ruid"]
    }
    if ($rtQ204DadOptMap[770] -ne $q204DadOpt160Ruid) {
        throw "Round-trip q204_03_steves_dad.scene screenplayOptionId 770 ruid mismatch ('$($rtQ204DadOptMap[770])' != '$q204DadOpt160Ruid')."
    }
    $rtQ204DadById = @{}
    foreach ($sn in $rtQ204DadScene["Data"]["RootChunk"]["sceneGraph"]["Data"]["graph"]) {
        $rtQ204DadById[[int]$sn["Data"]["nodeId"]["id"]] = $sn["Data"]
    }
    $rt160 = $rtQ204DadById[160]
    $rt160OptIds = @($rt160["options"] | ForEach-Object { [int]$_["screenplayOptionId"]["id"] })
    if (($rt160OptIds -join ",") -ne "770,2,258,514") {
        throw "Round-trip q204_03_steves_dad.scene [160] option order mismatch (expected [770,2,258,514], got [$($rt160OptIds -join ',')])."
    }
    $rt160S0 = @($rt160["outputSockets"] | Where-Object { [int]$_["stamp"]["name"] -eq 0 -and [int]$_["stamp"]["ordinal"] -eq 0 } | ForEach-Object { $_["destinations"] } | ForEach-Object { [int]$_["nodeId"]["id"] })
    $rt160S1 = @($rt160["outputSockets"] | Where-Object { [int]$_["stamp"]["name"] -eq 0 -and [int]$_["stamp"]["ordinal"] -eq 1 } | ForEach-Object { $_["destinations"] } | ForEach-Object { [int]$_["nodeId"]["id"] })
    $rt160S2 = @($rt160["outputSockets"] | Where-Object { [int]$_["stamp"]["name"] -eq 0 -and [int]$_["stamp"]["ordinal"] -eq 2 } | ForEach-Object { $_["destinations"] } | ForEach-Object { [int]$_["nodeId"]["id"] })
    $rt160S3 = @($rt160["outputSockets"] | Where-Object { [int]$_["stamp"]["name"] -eq 0 -and [int]$_["stamp"]["ordinal"] -eq 3 } | ForEach-Object { $_["destinations"] } | ForEach-Object { [int]$_["nodeId"]["id"] })
    $rt160OnChosen = @($rt160["outputSockets"] | Where-Object { [int]$_["stamp"]["name"] -eq 1 -and [int]$_["stamp"]["ordinal"] -eq 0 } | ForEach-Object { $_["destinations"] } | ForEach-Object { [int]$_["nodeId"]["id"] } | Sort-Object)
    if (($rt160S0 -notcontains $q204DadUndoHeadId) -or ($rt160S1 -notcontains 88) -or ($rt160S2 -notcontains 27) -or ($rt160S3 -notcontains 167)) {
        throw "Round-trip q204_03_steves_dad.scene [160] name=0 socket shift mismatch (ord0->$($rt160S0 -join ','), ord1->$($rt160S1 -join ','), ord2->$($rt160S2 -join ','), ord3->$($rt160S3 -join ','))."
    }
    if (($rt160OnChosen -join ",") -ne "80,330,403") {
        throw "Round-trip q204_03_steves_dad.scene [160] OnChosen (name=1, ord=0) socket mismatch (expected 80,330,403; got $($rt160OnChosen -join ','))."
    }
    $rtDadEnd = $rtQ204DadById[$q204DadEndNodeId]
    if ($null -eq $rtDadEnd -or $rtDadEnd['$type'] -ne "scnEndNode" -or $rtDadEnd["type"] -ne "Terminating") {
        throw "Round-trip q204_03_steves_dad.scene new end node [$q204DadEndNodeId] must be Terminating scnEndNode."
    }
    $dadVis = New-Object 'System.Collections.Generic.HashSet[int]'
    $dq = New-Object System.Collections.Generic.Queue[int]
    [void]$dadVis.Add($q204DadUndoHeadId); $dq.Enqueue($q204DadUndoHeadId)
    $dadRestrs = New-Object 'System.Collections.Generic.HashSet[string]'
    $dadSawHud = $false; $dadSawPhone = $false; $dadSawTier1 = $false; $dadSawWalk = $false; $dadSawWard = $false; $dadSawFact = $false
    while ($dq.Count -gt 0) {
        $curId = $dq.Dequeue()
        $curN = $rtQ204DadById[$curId]
        if ($curN['$type'] -eq "scnQuestNode") {
            $qd = $curN["questNode"]["Data"]
            $qt = $qd['$type']
            if ($qt -eq "questGameManagerNodeDefinition" -and $qd["type"]["Data"]['$type'] -eq "questGameplayRestrictions_NodeType" -and $qd["type"]["Data"]["action"] -eq "RemoveAllRestrictions") {
                [void]$dadRestrs.Add([string]$qd["type"]["Data"]["source"]['$value'])
            }
            if ($qt -eq "questUIManagerNodeDefinition" -and $qd["type"]["Data"]['$type'] -eq "questSetHUDEntryForcedVisibility_NodeType" -and $qd["type"]["Data"]["visibility"] -eq "TierVisibility") {
                if ([int]$qd["type"]["Data"]["usePreset"] -eq 1 -and $qd["type"]["Data"]["hudVisibilityPreset"]['$value'] -eq "HUDPreset.T5") { $dadSawHud = $true }
                if ([int]$qd["type"]["Data"]["usePreset"] -eq 0) {
                    foreach ($he in @($qd["type"]["Data"]["hudEntryName"])) {
                        if ($he['$value'] -eq "new_phone") { $dadSawPhone = $true }
                    }
                }
            }
            if ($qt -eq "questSceneManagerNodeDefinition" -and $qd["type"]["Data"]['$type'] -eq "questSetTier_NodeType" -and $qd["type"]["Data"]["tier"] -eq "Tier1_FullGameplay" -and [int]$qd["type"]["Data"]["forceEmptyHands"] -eq 0) { $dadSawTier1 = $true }
            if ($qt -eq "questSceneManagerNodeDefinition" -and $qd["type"]["Data"]['$type'] -eq "questSetTier2Params_NodeType" -and $qd["type"]["Data"]["playerWalkType"] -eq "Normal") { $dadSawWalk = $true }
            if ($qt -eq "questEventManagerNodeDefinition" -and $qd["managerName"] -eq "WardrobeManager" -and $qd["event"]["Data"]['$type'] -eq "DisableVisualOverride" -and [int]$qd["event"]["Data"]["blockReequipping"] -eq 0) { $dadSawWard = $true }
            if ($qt -eq "questFactsDBManagerNodeDefinition" -and $qd["type"]["Data"]["factName"] -eq "edgerunners_q204_opt_out" -and [int]$qd["type"]["Data"]["value"] -eq 1) { $dadSawFact = $true }
        }
        foreach ($os in @($curN["outputSockets"])) {
            foreach ($dst in @($os["destinations"])) {
                $did = [int]$dst["nodeId"]["id"]
                if ($dadVis.Add($did)) { $dq.Enqueue($did) }
            }
        }
    }
    foreach ($forbDadEnd in @(40, 122, 123, 152)) {
        if ($dadVis.Contains($forbDadEnd)) {
            throw "Round-trip q204_03_steves_dad.scene opt0 BFS MUST NOT reach vanilla NonTerminating exit [$forbDadEnd]."
        }
    }
    if (-not ($dadRestrs.Contains("q204_reborn") -and $dadRestrs.Contains("q204_reborn_01") -and $dadRestrs.Contains("q204_reborn_CYB-677698") -and $dadSawHud -and $dadSawPhone -and $dadSawTier1 -and $dadSawWalk -and $dadSawWard -and $dadSawFact -and $dadVis.Contains($q204DadEndNodeId))) {
        throw "Round-trip q204_03_steves_dad.scene opt0 BFS missing undo/exit steps (restr=$($dadRestrs -join ','), hud=$dadSawHud, phone=$dadSawPhone, tier1=$dadSawTier1, walk=$dadSawWalk, ward=$dadSawWard, fact=$dadSawFact, end=$($dadVis.Contains($q204DadEndNodeId)))."
    }
    $rtDadSetNode = $rtQ204DadById[$q204DadSetFactNodeId]
    $rtDadSetDsts = @($rtDadSetNode["outputSockets"][0]["destinations"] | ForEach-Object { [int]$_["nodeId"]["id"] })
    if ($rtDadSetDsts.Count -ne 1 -or $rtDadSetDsts[0] -ne $q204DadEndNodeId) {
        throw "Round-trip q204_03_steves_dad.scene SetFact [$q204DadSetFactNodeId] must target new Terminating end [$q204DadEndNodeId] directly."
    }

    # --- Verify round-tripped Patch H1/H2: q203_afterlife & q203_legend BFS isolation ---
    $rtQ203AftObj = Get-Content -LiteralPath (Join-Path $rtSer "q203_afterlife.questphase.json") -Raw -Encoding UTF8 | ConvertFrom-Json
    $rtQ203AftCtx = Build-GraphContext $rtQ203AftObj
    $rtQ203AftEdges = Build-ResolvedEdgeList $rtQ203AftObj
    $q203AftTrueVis = New-Object 'System.Collections.Generic.HashSet[int]'
    $qAft = New-Object System.Collections.Generic.Queue[int]
    foreach ($e in @($rtQ203AftEdges | Where-Object { $_.Src.NodeId -eq $q203AftCondId -and $_.Src.SockName -eq "True" })) {
        if ($q203AftTrueVis.Add($e.Dst.NodeId)) { $qAft.Enqueue($e.Dst.NodeId) }
    }
    while ($qAft.Count -gt 0) {
        $cur = $qAft.Dequeue()
        foreach ($e in @($rtQ203AftEdges | Where-Object { $_.Src.NodeId -eq $cur })) {
            if ($q203AftTrueVis.Add($e.Dst.NodeId)) { $qAft.Enqueue($e.Dst.NodeId) }
        }
    }
    if ($q203AftTrueVis.Contains(1)) {
        throw "Round-trip q203_afterlife.questphase opt-out True branch MUST NOT reach [1] (Out1 -> q203_cosmos)."
    }
    if (-not $q203AftTrueVis.Contains(203) -or -not $q203AftTrueVis.Contains(215)) {
        throw "Round-trip q203_afterlife.questphase opt-out True branch missing [203] audio mix or [215] lighting."
    }
    $rtQ203AftDoneNode = Get-NodeById $rtQ203AftCtx $q203AftDoneFactId
    if (-not $q203AftTrueVis.Contains($q203AftDoneFactId) -or $null -eq $rtQ203AftDoneNode -or $rtQ203AftDoneNode.Data.type.Data.factName -ne "edgerunners_q203_opt_out" -or [int]$rtQ203AftDoneNode.Data.type.Data.value -ne 2) {
        throw "Round-trip q203_afterlife.questphase opt-out True branch missing tail SetFact(edgerunners_q203_opt_out = 2) node [$q203AftDoneFactId]."
    }

    $rtQ203LegObj = Get-Content -LiteralPath (Join-Path $rtSer "q203_legend.questphase.json") -Raw -Encoding UTF8 | ConvertFrom-Json
    $rtQ203LegCtx = Build-GraphContext $rtQ203LegObj
    $rtQ203LegEdges = Build-ResolvedEdgeList $rtQ203LegObj
    $rtQ203LegPauseNode = Get-NodeById $rtQ203LegCtx $q203LegPauseId
    $rtQ203LegGuardNode = Get-NodeById $rtQ203LegCtx $q203LegGuardId
    $rtQ203LegLatchNode = Get-NodeById $rtQ203LegCtx $q203LegLatchId
    if ($null -eq $rtQ203LegPauseNode -or $rtQ203LegPauseNode.Data.condition.Data.type.Data.factName -ne "edgerunners_q203_opt_out" -or $rtQ203LegPauseNode.Data.condition.Data.type.Data.comparisonType -ne "GreaterOrEqual" -or [int]$rtQ203LegPauseNode.Data.condition.Data.type.Data.value -ne 2) {
        throw "Round-trip q203_legend.questphase pause barrier must wait for edgerunners_q203_opt_out >= 2."
    }
    if ($null -eq $rtQ203LegGuardNode -or $rtQ203LegGuardNode.Data.condition.Data.type.Data.factName -ne "edgerunners_q203_opt_out" -or $rtQ203LegGuardNode.Data.condition.Data.type.Data.comparisonType -ne "Equal" -or [int]$rtQ203LegGuardNode.Data.condition.Data.type.Data.value -ne 2) {
        throw "Round-trip q203_legend.questphase guard must check edgerunners_q203_opt_out == 2."
    }
    if ($null -eq $rtQ203LegLatchNode -or $rtQ203LegLatchNode.Data.type.Data.factName -ne "edgerunners_q203_opt_out" -or [int]$rtQ203LegLatchNode.Data.type.Data.value -ne 3) {
        throw "Round-trip q203_legend.questphase latch must set edgerunners_q203_opt_out = 3."
    }
    $rtQ203LegExitPauseNode = Get-NodeById $rtQ203LegCtx $q203LegExitPauseId
    if ($null -eq $rtQ203LegExitPauseNode -or $rtQ203LegExitPauseNode.Data.condition.Data.type.Data.factName -ne "edgerunners_q203_left_afterlife" -or $rtQ203LegExitPauseNode.Data.condition.Data.type.Data.comparisonType -ne "GreaterOrEqual" -or [int]$rtQ203LegExitPauseNode.Data.condition.Data.type.Data.value -ne 1) {
        throw "Round-trip q203_legend.questphase Stage B pause barrier must wait for edgerunners_q203_left_afterlife >= 1."
    }

    # Stage A BFS (from Guard.True, stopping AT $q203LegExitPauseId without traversing past it)
    $q203LegStageAVis = New-Object 'System.Collections.Generic.HashSet[int]'
    $qLegA = New-Object System.Collections.Generic.Queue[int]
    foreach ($e in @($rtQ203LegEdges | Where-Object { $_.Src.NodeId -eq $q203LegGuardId -and $_.Src.SockName -eq "True" })) {
        if ($q203LegStageAVis.Add($e.Dst.NodeId)) { $qLegA.Enqueue($e.Dst.NodeId) }
    }
    $q203StageASawCut5 = $false; $q203StageASawCut6 = $false; $q203StageASawTime = $false; $q203StageASawTokens = $false; $q203StageASawMrXDeact = $false
    $q203StageARestrSrcs = New-Object 'System.Collections.Generic.HashSet[string]'
    while ($qLegA.Count -gt 0) {
        $cur = $qLegA.Dequeue()
        if ($cur -eq $q203LegExitPauseId) { continue }
        $nObj = Get-NodeById $rtQ203LegCtx $cur
        if ($null -ne $nObj) {
            $nt = $nObj.Data.'$type'
            if ($nt -eq "questTimeManagerNodeDefinition" -and [int]$nObj.Data.type.Data.pause -eq 0 -and $nObj.Data.type.Data.source.'$value' -eq "q203") { $q203StageASawTime = $true }
            if ($nt -eq "questGameManagerNodeDefinition" -and $nObj.Data.type.Data.'$type' -eq "questContentTokenManager_NodeType" -and $nObj.Data.type.Data.subtype.Data.action -eq "UnblockAll") { $q203StageASawTokens = $true }
            if ($nt -eq "questGameManagerNodeDefinition" -and $nObj.Data.type.Data.'$type' -eq "questGameplayRestrictions_NodeType" -and $nObj.Data.type.Data.action -eq "RemoveAllRestrictions") { [void]$q203StageARestrSrcs.Add([string]$nObj.Data.type.Data.source.'$value') }
            if ($nt -eq "questFactsDBManagerNodeDefinition" -and $nObj.Data.type.Data.factName -eq "q203_done") { throw "Round-trip q203_legend Stage A MUST NOT set q203_done." }
            if ($nt -eq "questSpawnManagerNodeDefinition") {
                foreach ($act in @($nObj.Data.actions)) {
                    if ($act.type.Data.'$type' -eq "questCommunityTemplate_NodeType" -and $act.type.Data.spawnerReference.'$value' -eq "#q203_com_mr_x") {
                        $q203StageASawMrXDeact = $true
                    }
                }
            }
        }
        foreach ($e in @($rtQ203LegEdges | Where-Object { $_.Src.NodeId -eq $cur })) {
            if ($e.Src.SockType -eq "CutSource") {
                if ($e.Dst.NodeId -eq 5) { $q203StageASawCut5 = $true }
                if ($e.Dst.NodeId -eq 6) { $q203StageASawCut6 = $true }
            } elseif ($q203LegStageAVis.Add($e.Dst.NodeId)) {
                $qLegA.Enqueue($e.Dst.NodeId)
            }
        }
    }
    foreach ($forb in @(6, 12, 20, 29, 30)) {
        if ($q203LegStageAVis.Contains($forb)) {
            throw "Round-trip q203_legend Stage A BFS reached forbidden ending/cosmos node [$forb]."
        }
    }
    if (-not $q203LegStageAVis.Contains($q203LegExitPauseId)) {
        throw "Round-trip q203_legend Stage A did not chain into Stage B exit pause node [$q203LegExitPauseId]."
    }
    if ($q203StageASawCut5 -or $q203StageASawMrXDeact) {
        throw "Round-trip q203_legend Stage A MUST NOT cut [5] or deactivate #q203_com_mr_x before edgerunners_q203_left_afterlife >= 1 (cut5=$q203StageASawCut5, mrXDeact=$q203StageASawMrXDeact)."
    }
    if (-not ($q203StageASawCut6 -and $q203StageASawTime -and $q203StageASawTokens -and $q203StageARestrSrcs.Contains("q203") -and $q203StageARestrSrcs.Contains("default"))) {
        throw "Round-trip q203_legend Stage A missing immediate restore steps (cut6=$q203StageASawCut6, time=$q203StageASawTime, tokens=$q203StageASawTokens, restr=$($q203StageARestrSrcs -join ','))."
    }

    # Stage B BFS (post-pause edgerunners_q203_left_afterlife >= 1)
    $q203LegStageBVis = New-Object 'System.Collections.Generic.HashSet[int]'
    $qLegB = New-Object System.Collections.Generic.Queue[int]
    foreach ($e in @($rtQ203LegEdges | Where-Object { $_.Src.NodeId -eq $q203LegExitPauseId -and $_.Src.SockName -eq "Out" })) {
        if ($q203LegStageBVis.Add($e.Dst.NodeId)) { $qLegB.Enqueue($e.Dst.NodeId) }
    }
    $q203StageBSawCut5 = $false; $q203StageBSawMrXMeeting = $false; $q203StageBSawMrXCosmos = $false
    while ($qLegB.Count -gt 0) {
        $cur = $qLegB.Dequeue()
        $nObj = Get-NodeById $rtQ203LegCtx $cur
        if ($null -ne $nObj) {
            $nt = $nObj.Data.'$type'
            if ($nt -eq "questFactsDBManagerNodeDefinition" -and $nObj.Data.type.Data.factName -eq "q203_done") { throw "Round-trip q203_legend Stage B MUST NOT set q203_done." }
            if ($nt -eq "questSpawnManagerNodeDefinition") {
                foreach ($act in @($nObj.Data.actions)) {
                    if ($act.type.Data.'$type' -eq "questCommunityTemplate_NodeType" -and $act.type.Data.spawnerReference.'$value' -eq "#q203_com_mr_x" -and $act.type.Data.action -eq "Deactivate") {
                        if ($act.type.Data.communityEntryPhaseName.'$value' -eq "q203_meeting") { $q203StageBSawMrXMeeting = $true }
                        if ($act.type.Data.communityEntryPhaseName.'$value' -eq "q203_cosmos") { $q203StageBSawMrXCosmos = $true }
                    }
                }
            }
        }
        foreach ($e in @($rtQ203LegEdges | Where-Object { $_.Src.NodeId -eq $cur })) {
            if ($e.Src.SockType -eq "CutSource") {
                if ($e.Dst.NodeId -eq 5) { $q203StageBSawCut5 = $true }
            } elseif ($q203LegStageBVis.Add($e.Dst.NodeId)) {
                $qLegB.Enqueue($e.Dst.NodeId)
            }
        }
    }
    foreach ($forb in @(6, 12, 20, 29, 30)) {
        if ($q203LegStageBVis.Contains($forb)) {
            throw "Round-trip q203_legend Stage B BFS reached forbidden ending/cosmos node [$forb]."
        }
    }
    if (-not ($q203StageBSawCut5 -and $q203StageBSawMrXMeeting -and $q203StageBSawMrXCosmos)) {
        throw "Round-trip q203_legend Stage B missing deferred cleanup steps (cut5=$q203StageBSawCut5, mrXMeeting=$q203StageBSawMrXMeeting, mrXCosmos=$q203StageBSawMrXCosmos)."
    }

    # --- Verify round-tripped Patch I0/I1/I2: q204_02_corridor, q204_05_bus_station & q204_reborn BFS isolation ---
    $rtQ204CorObj = Get-Content -LiteralPath (Join-Path $rtSer "q204_02_corridor.questphase.json") -Raw -Encoding UTF8 | ConvertFrom-Json
    $rtQ204CorEdges = Build-ResolvedEdgeList $rtQ204CorObj
    $corVanillaReach = New-Object 'System.Collections.Generic.HashSet[int]'
    foreach ($exitSockName in @("peace_done", "reason_done", "threaten_done", "steve_stands_up_done")) {
        $gateId = $q204CorGateIds[$exitSockName]
        $from5 = @($rtQ204CorEdges | Where-Object { $_.Src.NodeId -eq 5 -and $_.Src.SockName -eq $exitSockName } | ForEach-Object { $_.Dst.NodeId })
        if ($from5.Count -ne 1 -or $from5[0] -ne $gateId) {
            throw "Round-trip q204_02_corridor.questphase [5].$exitSockName must route solely to gate [$gateId] (found: $($from5 -join ','))."
        }
        $trueOuts = @($rtQ204CorEdges | Where-Object { $_.Src.NodeId -eq $gateId -and $_.Src.SockName -eq "True" })
        $falseOuts = @($rtQ204CorEdges | Where-Object { $_.Src.NodeId -eq $gateId -and $_.Src.SockName -eq "False" } | ForEach-Object { $_.Dst.NodeId })
        if ($trueOuts.Count -ne 0 -or $falseOuts.Count -lt 1) {
            throw "Round-trip q204_02_corridor.questphase gate [$gateId] ($exitSockName) mismatch (trueOuts=$($trueOuts.Count), falseOuts=$($falseOuts -join ','))."
        }
        foreach ($fid in $falseOuts) { [void]$corVanillaReach.Add($fid) }
    }
    foreach ($reqCorVanilla in @(46, 58, 9)) {
        if (-not $corVanillaReach.Contains($reqCorVanilla)) {
            throw "Round-trip q204_02_corridor.questphase False branches missing expected vanilla target [$reqCorVanilla] (found: $($corVanillaReach -join ','))."
        }
    }

    $rtQ204BusObj = Get-Content -LiteralPath (Join-Path $rtSer "q204_05_bus_station.questphase.json") -Raw -Encoding UTF8 | ConvertFrom-Json
    $rtQ204BusEdges = Build-ResolvedEdgeList $rtQ204BusObj
    $q204BusTrueOuts = @($rtQ204BusEdges | Where-Object { $_.Src.NodeId -eq $q204BusCondId -and $_.Src.SockName -eq "True" })
    $q204BusFalseOuts = @($rtQ204BusEdges | Where-Object { $_.Src.NodeId -eq $q204BusCondId -and $_.Src.SockName -eq "False" } | ForEach-Object { $_.Dst.NodeId })
    if ($q204BusTrueOuts.Count -ne 0 -or ($q204BusFalseOuts -notcontains 6)) {
        throw "Round-trip q204_05_bus_station.questphase gate mismatch (trueOuts=$($q204BusTrueOuts.Count), falseOuts=$($q204BusFalseOuts -join ','))."
    }

    $rtQ204RebObj = Get-Content -LiteralPath (Join-Path $rtSer "q204_reborn.questphase.json") -Raw -Encoding UTF8 | ConvertFrom-Json
    $rtQ204RebCtx = Build-GraphContext $rtQ204RebObj
    $rtQ204RebEdges = Build-ResolvedEdgeList $rtQ204RebObj
    foreach ($entryTapId in @(0, 13, 33)) {
        $hasTap = @($rtQ204RebEdges | Where-Object { $_.Src.NodeId -eq $entryTapId -and $_.Dst.NodeId -eq $q204RebPauseId }).Count -eq 1
        if (-not $hasTap) {
            throw "Round-trip q204_reborn.questphase missing entry tap [$entryTapId] -> pause [$q204RebPauseId]."
        }
    }
    $q204RebVis = New-Object 'System.Collections.Generic.HashSet[int]'
    $qReb = New-Object System.Collections.Generic.Queue[int]
    foreach ($e in @($rtQ204RebEdges | Where-Object { $_.Src.NodeId -eq $q204RebGuardId -and $_.Src.SockName -eq "True" })) {
        if ($q204RebVis.Add($e.Dst.NodeId)) { $qReb.Enqueue($e.Dst.NodeId) }
    }
    $q204CutTargets = New-Object 'System.Collections.Generic.HashSet[int]'
    $q204SawTier1 = $false; $q204SawWalk = $false; $q204SawHud = $false; $q204SawPhone = $false
    $q204SawCrowd = $false; $q204SawNullArea = $false; $q204SawTokens = $false; $q204SawColBounds = $false; $q204SawAptBounds = $false
    $q204TimeSrcs = New-Object 'System.Collections.Generic.HashSet[string]'
    $q204RestrSrcs = New-Object 'System.Collections.Generic.HashSet[string]'
    $q204DoorActions = New-Object 'System.Collections.Generic.HashSet[string]'
    $q204DeactRefs = New-Object 'System.Collections.Generic.HashSet[string]'
    $q204JournalClosed = New-Object 'System.Collections.Generic.HashSet[string]'
    while ($qReb.Count -gt 0) {
        $cur = $qReb.Dequeue()
        $nObj = Get-NodeById $rtQ204RebCtx $cur
        if ($null -ne $nObj) {
            $nt = $nObj.Data.'$type'
            if ($nt -eq "questSceneManagerNodeDefinition") {
                $st = $nObj.Data.type.Data.'$type'
                if ($st -eq "questSetTier_NodeType" -and $nObj.Data.type.Data.tier -eq "Tier1_FullGameplay" -and [int]$nObj.Data.type.Data.forceEmptyHands -eq 0) { $q204SawTier1 = $true }
                if ($st -eq "questSetTier2Params_NodeType" -and $nObj.Data.type.Data.playerWalkType -eq "Normal") { $q204SawWalk = $true }
            }
            if ($nt -eq "questUIManagerNodeDefinition" -and $nObj.Data.type.Data.'$type' -eq "questSetHUDEntryForcedVisibility_NodeType" -and $nObj.Data.type.Data.visibility -eq "TierVisibility") {
                if ([int]$nObj.Data.type.Data.usePreset -eq 1 -and $nObj.Data.type.Data.hudVisibilityPreset.'$value' -eq "HUDPreset.T5") { $q204SawHud = $true }
                if ([int]$nObj.Data.type.Data.usePreset -eq 0) {
                    foreach ($he in @($nObj.Data.type.Data.hudEntryName)) {
                        if ($he.'$value' -eq "new_phone") { $q204SawPhone = $true }
                    }
                }
            }
            if ($nt -eq "questTimeManagerNodeDefinition" -and [int]$nObj.Data.type.Data.pause -eq 0) { [void]$q204TimeSrcs.Add([string]$nObj.Data.type.Data.source.'$value') }
            if ($nt -eq "questCrowdManagerNodeDefinition" -and $nObj.Data.type.Data.'$type' -eq "questCrowdManagerNodeType_ControlCrowd" -and $nObj.Data.type.Data.action -eq "Enable") { $q204SawCrowd = $true }
            if ($nt -eq "questCrowdManagerNodeDefinition" -and $nObj.Data.type.Data.'$type' -eq "questCrowdManagerNodeType_EnableNullArea" -and [int]$nObj.Data.type.Data.enable -eq 0) { $q204SawNullArea = $true }
            if ($nt -eq "questGameManagerNodeDefinition" -and $nObj.Data.type.Data.'$type' -eq "questContentTokenManager_NodeType" -and $nObj.Data.type.Data.subtype.Data.action -eq "UnblockAll") { $q204SawTokens = $true }
            if ($nt -eq "questGameManagerNodeDefinition" -and $nObj.Data.type.Data.'$type' -eq "questGameplayRestrictions_NodeType" -and $nObj.Data.type.Data.action -eq "RemoveAllRestrictions") { [void]$q204RestrSrcs.Add([string]$nObj.Data.type.Data.source.'$value') }
            if ($nt -eq "questCharacterManagerNodeDefinition" -and $null -ne $nObj.Data.type -and $nObj.Data.type.Data.'$type' -match "Possesion") {
                throw "Round-trip q204_reborn opt-out MUST NOT modify playerPossesion (must keep Johnny)."
            }
            if ($nt -eq "questInteractiveObjectManagerNodeDefinition" -and $nObj.Data.type.Data.'$type' -eq "questDeviceManager_NodeType") {
                foreach ($p in @($nObj.Data.type.Data.params)) {
                    $rp = Resolve-HandleObj $rtQ204RebCtx $p
                    if ($null -ne $rp) {
                        [void]$q204DoorActions.Add("$($rp.Data.objectRef.'$value')|$($rp.Data.deviceAction.'$value')|$($rp.Data.deviceControllerClass.'$value')")
                    }
                }
            }
            if ($nt -eq "questWorldDataManagerNodeDefinition" -and $nObj.Data.type.Data.'$type' -eq "questTogglePrefabVariant_NodeType") {
                foreach ($p in @($nObj.Data.type.Data.params)) {
                    if ($p.prefabNodeRef.'$value' -eq "#q204_pr_columbarium") {
                        foreach ($vs in @($p.variantStates)) {
                            if ($vs.name.'$value' -eq "var_world_boundaries" -and [int]$vs.show -eq 0) { $q204SawColBounds = $true }
                        }
                    }
                    if ($p.prefabNodeRef.'$value' -eq "#q204_pr_apartment_building") {
                        foreach ($vs in @($p.variantStates)) {
                            if ($vs.name.'$value' -eq "var_world_boundaries" -and [int]$vs.show -eq 0) { $q204SawAptBounds = $true }
                        }
                    }
                }
            }
            if ($nt -eq "questSpawnManagerNodeDefinition") {
                foreach ($act in @($nObj.Data.actions)) {
                    $at = $act.type.Data.'$type'
                    if ($at -eq "questCommunityTemplate_NodeType" -and $act.type.Data.action -eq "Deactivate") {
                        [void]$q204DeactRefs.Add([string]$act.type.Data.spawnerReference.'$value')
                    } elseif ($at -eq "questSpawnSet_NodeType" -and $act.type.Data.action -eq "Deactivate") {
                        [void]$q204DeactRefs.Add("$($act.type.Data.reference.'$value')|$($act.type.Data.phaseName.'$value')")
                    }
                }
            }
            if ($nt -eq "questJournalNodeDefinition" -and $nObj.Data.type.Data.'$type' -eq "questJournalQuestEntry_NodeType") {
                if ([int]$nObj.Data.type.Data.path.Data.fileEntryIndex -ne 3) {
                    throw "Round-trip q204_reborn journal node [$cur] expected fileEntryIndex=3, got $($nObj.Data.type.Data.path.Data.fileEntryIndex)."
                }
                [void]$q204JournalClosed.Add([string]$nObj.Data.type.Data.path.Data.realPath)
            }
            if ($nt -eq "questFactsDBManagerNodeDefinition" -and $nObj.Data.type.Data.factName -eq "q204_done") { throw "Round-trip q204_reborn opt-out MUST NOT set q204_done." }
        }
        foreach ($e in @($rtQ204RebEdges | Where-Object { $_.Src.NodeId -eq $cur })) {
            if ($e.Src.SockType -eq "CutSource") {
                [void]$q204CutTargets.Add($e.Dst.NodeId)
            } elseif ($q204RebVis.Add($e.Dst.NodeId)) {
                $qReb.Enqueue($e.Dst.NodeId)
            }
        }
    }
    foreach ($forb in @(14, 15, 23, 29, 32, 37)) {
        if ($q204RebVis.Contains($forb)) {
            throw "Round-trip q204_reborn opt-out BFS reached forbidden ending/credits node [$forb]."
        }
    }
    foreach ($reqCut in @(3, 9, 4, 11, 5, 6)) {
        if (-not $q204CutTargets.Contains($reqCut)) {
            throw "Round-trip q204_reborn opt-out missing CutControl target phase [$reqCut] (found: $($q204CutTargets -join ','))."
        }
    }
    foreach ($reqDoor in @(
        "#q204_dvc_terminal_door_johnny_apartment|ForceEnabled|TerminalControllerPS",
        "#q204_dvc_door_johnny_apartment|ForceEnabled|DoorControllerPS",
        "#q204_dvc_door_apartment_building_main|ForceEnabled|DoorControllerPS",
        "#pac_wwd_guns_02_door|ForceEnabled|DoorControllerPS"
    )) {
        if (-not $q204DoorActions.Contains($reqDoor)) {
            throw "Round-trip q204_reborn opt-out missing device ForceEnabled action '$reqDoor'."
        }
    }
    foreach ($reqDeact in @(
        "#q204_com_rundown_apartment",
        "#steve|q204_01_apartment",
        "#q204_com_steves_mom",
        "#q204_com_steves_dad",
        "#q204_steves_dad_car|q204_parking_lot"
    )) {
        if (-not $q204DeactRefs.Contains($reqDeact)) {
            throw "Round-trip q204_reborn opt-out missing apartment/corridor deactivation '$reqDeact'."
        }
    }
    foreach ($reqJournal in @(
        "quests/main_quest/epilogues/q204_reborn/01_apartment/ring_the_door",
        "quests/main_quest/epilogues/q204_reborn/02_dad/follow_steve",
        "quests/main_quest/epilogues/q204_reborn/02_dad/talk_to_steves_dad",
        "quests/main_quest/epilogues/q204_reborn/04_columbarium/06a_use_ticket",
        "quests/main_quest/epilogues/q204_reborn/04_columbarium/06c_sit_down",
        "quests/main_quest/epilogues/q204_reborn"
    )) {
        if (-not $q204JournalClosed.Contains($reqJournal)) {
            throw "Round-trip q204_reborn opt-out missing journal closure '$reqJournal'."
        }
    }
    # Assert q204_reborn quest node is connected via Succeeded socket and is a strict dead-end (0 Out edges)
    $q204SuccInOk = @($rtQ204RebEdges | Where-Object { $_.Dst.NodeId -eq $q204RebQuestSucceededId -and $_.Dst.SockName -eq "Succeeded" }).Count -eq 1
    $q204SuccOutCount = @($rtQ204RebEdges | Where-Object { $_.Src.NodeId -eq $q204RebQuestSucceededId }).Count
    if (-not $q204SuccInOk -or $q204SuccOutCount -ne 0) {
        throw "Round-trip q204_reborn Succeeded dead-end assertion failed (inSucceeded=$q204SuccInOk, outCount=$q204SuccOutCount)."
    }
    # Assert q203_afterlife & q203_legend journal nodes use fileEntryIndex=3 and q203_legend is a strict Succeeded dead-end
    $q203SuccInOk = @($rtQ203LegEdges | Where-Object { $_.Dst.NodeId -eq $q203LegQuestSucceededId -and $_.Dst.SockName -eq "Succeeded" }).Count -eq 1
    $q203SuccOutCount = @($rtQ203LegEdges | Where-Object { $_.Src.NodeId -eq $q203LegQuestSucceededId }).Count
    if (-not $q203SuccInOk -or $q203SuccOutCount -ne 0) {
        throw "Round-trip q203_legend Succeeded dead-end assertion failed (inSucceeded=$q203SuccInOk, outCount=$q203SuccOutCount)."
    }
    foreach ($jNode in @($rtQ203AftObj.Data.RootChunk.graph.Data.nodes + $rtQ203LegObj.Data.RootChunk.graph.Data.nodes)) {
        if ($jNode.Data.'$type' -eq "questJournalNodeDefinition" -and $jNode.Data.type.Data.'$type' -eq "questJournalQuestEntry_NodeType") {
            $rp = [string]$jNode.Data.type.Data.path.Data.realPath
            if ($rp -like "quests/main_quest/epilogues/q203_legend*" -and [int]$jNode.Data.type.Data.path.Data.fileEntryIndex -ne 3) {
                throw "Round-trip q203 journal node '$rp' expected fileEntryIndex=3, got $($jNode.Data.type.Data.path.Data.fileEntryIndex)."
            }
        }
    }
    if (-not ($q204SawTier1 -and $q204SawWalk -and $q204SawHud -and $q204SawPhone -and $q204SawCrowd -and $q204SawNullArea -and $q204SawTokens -and $q204SawColBounds -and $q204SawAptBounds -and $q204TimeSrcs.Contains("q204_reborn") -and $q204TimeSrcs.Contains("q204_05_bus_station") -and $q204RestrSrcs.Contains("q204_reborn") -and $q204RestrSrcs.Contains("q204_reborn_01") -and $q204RestrSrcs.Contains("q204_04_to_music_store") -and $q204RestrSrcs.Contains("q204_ending") -and $q204RestrSrcs.Contains("default"))) {
        throw "Round-trip q204_reborn opt-out missing restore steps (tier1=$q204SawTier1, walk=$q204SawWalk, hud=$q204SawHud, phone=$q204SawPhone, crowd=$q204SawCrowd, nullArea=$q204SawNullArea, tokens=$q204SawTokens, colBounds=$q204SawColBounds, aptBounds=$q204SawAptBounds, time=$($q204TimeSrcs -join ','), restr=$($q204RestrSrcs -join ','))."
    }

    # Verify Patch H2/I2 clear cyberspace_active=0 + first_escape_phase=0 + choice_pending=0 + choice=0 -> first_done=1 on entry
    $q203ClearOk = (@($rtQ203LegEdges | Where-Object { $_.Src.NodeId -eq 11 -and $_.Dst.NodeId -eq $q203ClearCyberspaceId }).Count -eq 1) `
        -and (@($rtQ203LegEdges | Where-Object { $_.Src.NodeId -eq $q203ClearCyberspaceId -and $_.Dst.NodeId -eq $q203ClearEscapeId }).Count -eq 1) `
        -and (@($rtQ203LegEdges | Where-Object { $_.Src.NodeId -eq $q203ClearEscapeId -and $_.Dst.NodeId -eq $q203ClearChoicePendingId }).Count -eq 1) `
        -and (@($rtQ203LegEdges | Where-Object { $_.Src.NodeId -eq $q203ClearChoicePendingId -and $_.Dst.NodeId -eq $q203ClearChoiceId }).Count -eq 1) `
        -and (@($rtQ203LegEdges | Where-Object { $_.Src.NodeId -eq $q203ClearChoiceId -and $_.Dst.NodeId -eq $q203SetFirstDoneId }).Count -eq 1) `
        -and (@($rtQ203LegEdges | Where-Object { $_.Src.NodeId -eq $q203SetFirstDoneId -and $_.Dst.NodeId -eq $q203ClearPossFactId }).Count -eq 1)
    $q204ClearOk = (@($rtQ204RebEdges | Where-Object { $_.Src.NodeId -eq 0 -and $_.Dst.NodeId -eq $q204ClearCyberspaceId }).Count -eq 1) `
        -and (@($rtQ204RebEdges | Where-Object { $_.Src.NodeId -eq $q204ClearCyberspaceId -and $_.Dst.NodeId -eq $q204ClearEscapeId }).Count -eq 1) `
        -and (@($rtQ204RebEdges | Where-Object { $_.Src.NodeId -eq $q204ClearEscapeId -and $_.Dst.NodeId -eq $q204ClearChoicePendingId }).Count -eq 1) `
        -and (@($rtQ204RebEdges | Where-Object { $_.Src.NodeId -eq $q204ClearChoicePendingId -and $_.Dst.NodeId -eq $q204ClearChoiceId }).Count -eq 1) `
        -and (@($rtQ204RebEdges | Where-Object { $_.Src.NodeId -eq $q204ClearChoiceId -and $_.Dst.NodeId -eq $q204SetFirstDoneId }).Count -eq 1)
    if (-not ($q203ClearOk -and $q204ClearOk)) {
        throw "Round-trip Patch H2/I2 cyberspace/escape/choice/first_done clear verification failed (q203=$q203ClearOk, q204=$q204ClearOk)."
    }

    # --- Verify round-tripped Patch K: q116_cyberspace.questphase (3-Option Prompt: Jack In / Leave as Johnny / Leave as V) ---
    $rtQ116Raw = Get-Content -LiteralPath (Join-Path $rtSer "q116_cyberspace.questphase.json") -Raw -Encoding UTF8
    $rtQ116Obj = $rtQ116Raw | ConvertFrom-Json
    $rtQ116Ctx = Build-GraphContext $rtQ116Obj
    $rtQ116Edges = Build-ResolvedEdgeList $rtQ116Obj
    $q116In9Ok = (@($rtQ116Edges | Where-Object { $_.Src.NodeId -eq 9 -and $_.Dst.NodeId -eq $q116In9GateId }).Count -eq 1)
    $q116FalseDsts = @($rtQ116Edges | Where-Object { $_.Src.NodeId -eq $q116In9GateId -and $_.Src.SockName -eq "False" } | ForEach-Object { $_.Dst.NodeId })
    if (-not $q116In9Ok -or ($q116FalseDsts -notcontains 30)) {
        throw "Round-trip q116_cyberspace [9].Out -> Gate -> False:[30] failed (in9=$q116In9Ok, falseDsts=$($q116FalseDsts -join ','))."
    }

    # 1) Shared prefix BFS from q116In9Gate.True stopping at q116JackInSplit
    $visPrefix = New-Object 'System.Collections.Generic.HashSet[int]'
    $qqPrefix = New-Object System.Collections.Generic.Queue[int]
    foreach ($e in @($rtQ116Edges | Where-Object { $_.Src.NodeId -eq $q116In9GateId -and $_.Src.SockName -eq "True" })) {
        if ($visPrefix.Add($e.Dst.NodeId)) { $qqPrefix.Enqueue($e.Dst.NodeId) }
    }
    while ($qqPrefix.Count -gt 0) {
        $cur = $qqPrefix.Dequeue()
        if ($cur -eq $q116JackInSplitId) { continue }
        foreach ($e in @($rtQ116Edges | Where-Object { $_.Src.NodeId -eq $cur })) {
            if ($visPrefix.Add($e.Dst.NodeId)) { $qqPrefix.Enqueue($e.Dst.NodeId) }
        }
    }
    foreach ($reqN in @($q116PostFxOffId, $q116HudT5Id, $q116HudTopLeftId, $q116FadeInId, $q116SetChoicePendingId, $q116WaitChoiceId, $q116JackInSplitId)) {
        if (-not $visPrefix.Contains($reqN)) {
            throw "Round-trip q116_cyberspace prefix BFS missing node [$reqN]."
        }
    }

    # 2) Jack In branch BFS (q116JackInSplit.True -> vanilla [30], [55], [56], [2], [3], NOT Barrier #2)
    $visJackIn = New-Object 'System.Collections.Generic.HashSet[int]'
    $qqJackIn = New-Object System.Collections.Generic.Queue[int]
    foreach ($e in @($rtQ116Edges | Where-Object { $_.Src.NodeId -eq $q116JackInSplitId -and $_.Src.SockName -eq "True" })) {
        if ($visJackIn.Add($e.Dst.NodeId)) { $qqJackIn.Enqueue($e.Dst.NodeId) }
    }
    while ($qqJackIn.Count -gt 0) {
        $cur = $qqJackIn.Dequeue()
        foreach ($e in @($rtQ116Edges | Where-Object { $_.Src.NodeId -eq $cur })) {
            if ($visJackIn.Add($e.Dst.NodeId)) { $qqJackIn.Enqueue($e.Dst.NodeId) }
        }
    }
    foreach ($reqN in @($q116JackInClearPossId, 30, 55, 56, 2, 3)) {
        if (-not $visJackIn.Contains($reqN)) {
            throw "Round-trip q116_cyberspace JackIn True branch BFS missing vanilla node [$reqN]."
        }
    }
    foreach ($forbidN in @($q116Q203BarrierId, $q116Q204BarrierId)) {
        if ($visJackIn.Contains($forbidN)) {
            throw "Round-trip q116_cyberspace JackIn True branch must not hit skip Barrier [$forbidN]!"
        }
    }

    # 3) Leave as V / Leave as Johnny branch BFS (q116JackInSplit.False -> ChoiceSplit -> Barrier #2 -> [2]/[3], NOT [30]/[55]/[56])
    $visSkip = New-Object 'System.Collections.Generic.HashSet[int]'
    $qqSkip = New-Object System.Collections.Generic.Queue[int]
    foreach ($e in @($rtQ116Edges | Where-Object { $_.Src.NodeId -eq $q116JackInSplitId -and $_.Src.SockName -eq "False" })) {
        if ($visSkip.Add($e.Dst.NodeId)) { $qqSkip.Enqueue($e.Dst.NodeId) }
    }
    while ($qqSkip.Count -gt 0) {
        $cur = $qqSkip.Dequeue()
        foreach ($e in @($rtQ116Edges | Where-Object { $_.Src.NodeId -eq $cur })) {
            if ($visSkip.Add($e.Dst.NodeId)) { $qqSkip.Enqueue($e.Dst.NodeId) }
        }
    }
    foreach ($reqN in @($q116ChoiceSplitId, $q116Q203BarrierId, $q116Q203PossId, $q116Q203ClearPossId, 2, $q116Q204BarrierId, 3)) {
        if (-not $visSkip.Contains($reqN)) {
            throw "Round-trip q116_cyberspace Skip False branch BFS missing node [$reqN]."
        }
    }
    foreach ($forbidN in @(30, 55, 56)) {
        if ($visSkip.Contains($forbidN)) {
            throw "Round-trip q116_cyberspace Skip False branch must bypass vanilla node [$forbidN]!"
        }
    }

    # --- Verify round-tripped Patch L: q115_solo_nest, q115_12c (+ sub), q115_11, q115_12b ---
    $rtSnObj = (Get-Content -LiteralPath (Join-Path $rtSer "q115_solo_nest.questphase.json") -Raw -Encoding UTF8) | ConvertFrom-Json
    $rtSnEdges = Build-ResolvedEdgeList $rtSnObj
    $sn124Ok = (@($rtSnEdges | Where-Object { $_.Src.NodeId -eq 37 -and $_.Dst.NodeId -eq $snGate124Id }).Count -eq 1) -and (@($rtSnEdges | Where-Object { $_.Src.NodeId -eq $snGate124Id -and $_.Src.SockName -eq "True" -and $_.Dst.NodeId -eq 124 }).Count -eq 1)
    $sn125Ok = (@($rtSnEdges | Where-Object { $_.Src.NodeId -eq 2 -and $_.Dst.NodeId -eq $snGate125Id }).Count -eq 1) -and (@($rtSnEdges | Where-Object { $_.Src.NodeId -eq $snGate125Id -and $_.Src.SockName -eq "True" -and $_.Dst.NodeId -eq 125 }).Count -eq 1) -and (@($rtSnEdges | Where-Object { $_.Src.NodeId -eq $snGate125Id -and $_.Src.SockName -eq "False" -and $_.Dst.NodeId -eq 112 }).Count -eq 1)
    $sn31Ok = (@($rtSnEdges | Where-Object { $_.Src.NodeId -eq 30 -and $_.Dst.NodeId -eq $snGate31Id }).Count -eq 1) -and (@($rtSnEdges | Where-Object { $_.Src.NodeId -eq $snGate31Id -and $_.Src.SockName -eq "True" -and $_.Dst.NodeId -eq 31 }).Count -eq 1)
    if (-not ($sn124Ok -and $sn125Ok -and $sn31Ok)) {
        throw "Round-trip q115_solo_nest Patch L gate verification failed (124=$sn124Ok, 125=$sn125Ok, 31=$sn31Ok)."
    }

    $rt12cDoc = $jss.DeserializeObject([System.IO.File]::ReadAllText((Join-Path $rtSer "q115_12c_tower_nest.scene.json"), [System.Text.Encoding]::UTF8))
    $rt12cCtx = Build-SceneDictContext $rt12cDoc
    $rt12c149 = Get-SceneNodeById $rt12cCtx 149
    if ($null -eq $rt12c149 -or @($rt12c149["Data"]["options"]).Count -ne 3) {
        throw "Round-trip q115_12c_tower_nest [149] expected 3 mutually exclusive options."
    }
    $rt12c146r = Get-SceneNodeById $rt12cCtx $nest146rId
    if ($null -eq $rt12c146r) { throw "Round-trip q115_12c_tower_nest missing cloned [146r] [$nest146rId]." }
    foreach ($ev in $rt12c146r["Data"]["events"]) {
        if ($ev["Data"]['$type'] -eq "scnDialogLineEvent" -and ([int]$ev["Data"]["screenplayLineId"]["id"] -in @(4097, 4353, 4609, 4865))) {
            throw "Round-trip q115_12c_tower_nest [146r] still contains stripped Alt/Johnny dialog line!"
        }
    }
    $rt12cJohnnySec = Get-SceneNodeById $rt12cCtx $nestJohnnySecId
    if ($null -eq $rt12cJohnnySec -or [int]$rt12cJohnnySec["Data"]["sectionDuration"]["stu"] -ne 3100) {
        throw "Round-trip q115_12c_tower_nest Johnny reaction section [$nestJohnnySecId] mismatch (expected 3100ms)."
    }
    $rt12cJohnnyVoFact = Get-SceneNodeById $rt12cCtx $nestJohnnyVoFactNodeId
    if ($null -eq $rt12cJohnnyVoFact -or
        $rt12cJohnnyVoFact["Data"]["questNode"]["Data"]['$type'] -ne "questFactsDBManagerNodeDefinition" -or
        $rt12cJohnnyVoFact["Data"]["questNode"]["Data"]["type"]["Data"]["factName"] -ne "edgerunners_mikoshi_alt_vo" -or
        [int]$rt12cJohnnyVoFact["Data"]["questNode"]["Data"]["type"]["Data"]["value"] -ne 1) {
        throw "Round-trip q115_12c_tower_nest Johnny VO SetFact node [$nestJohnnyVoFactNodeId] mismatch."
    }
    $rt12cSubRaw = [System.IO.File]::ReadAllText((Join-Path $rtSer "q115_12c_tower_nest.json.json"), [System.Text.Encoding]::UTF8)
    if ($rt12cSubRaw -notmatch "Insert System Collapse daemon into mainframe" -or $rt12cSubRaw -notmatch "Looks like we have summoned Alt\.") {
        throw "Round-trip q115_12c_tower_nest.json missing expected subtitle entries."
    }

    $rt11Doc = $jss.DeserializeObject([System.IO.File]::ReadAllText((Join-Path $rtSer "q115_11_netrunners_nest.scene.json"), [System.Text.Encoding]::UTF8))
    $rt11Ctx = Build-SceneDictContext $rt11Doc
    $rt11Gate = Get-SceneNodeById $rt11Ctx $netrGateId
    if ($null -eq $rt11Gate) { throw "Round-trip q115_11_netrunners_nest missing gate [$netrGateId]." }
    $rt11TrueDsts = @($rt11Gate["Data"]["outputSockets"][0]["destinations"] | ForEach-Object { [int]$_["nodeId"]["id"] })
    if (($rt11TrueDsts -notcontains 759) -or ($rt11TrueDsts -notcontains $netrDelayId)) {
        throw "Round-trip q115_11_netrunners_nest True branch must target [759] and 1s delay [$netrDelayId]."
    }

    $rt12bDoc = $jss.DeserializeObject([System.IO.File]::ReadAllText((Join-Path $rtSer "q115_12b_tower_lobby.scene.json"), [System.Text.Encoding]::UTF8))
    $rt12bCtx = Build-SceneDictContext $rt12bDoc
    foreach ($k in $lobbyJohnnyGates.Keys) {
        if ($null -eq (Get-SceneNodeById $rt12bCtx $lobbyJohnnyGates[$k])) {
            throw "Round-trip q115_12b_tower_lobby missing Johnny VO gate for section [$k]."
        }
    }

    $archSize = (Get-Item -LiteralPath $OutArchivePath).Length
    Write-Host "SUCCESS: Built & verified '$OutArchivePath' ($archSize bytes, q115/q116 Mikoshi overhaul + q203/q204 epilogue opt-outs + subtitles)." -ForegroundColor Green
} finally {
    if (Test-Path -LiteralPath $WorkDir) {
        Remove-Item -LiteralPath $WorkDir -Recurse -Force -ErrorAction SilentlyContinue
    }
    $env:DOTNET_ROOT = $prevDotnetRoot
}
