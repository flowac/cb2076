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
$WorkDir = Join-Path $env:TEMP ("cb2076_journal_build_{0}_{1}" -f $PID, [guid]::NewGuid().ToString("N").Substring(0, 8))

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
    $rootEntries = @($srcObj.Data.RootChunk.entry.Data.entries)
    $questsFolder = $rootEntries | Where-Object { $_.Data.id -eq "quests" } | Select-Object -First 1
    $contactsFolder = $rootEntries | Where-Object { $_.Data.id -eq "contacts" } | Select-Object -First 1
    if ($null -eq $questsFolder -or $null -eq $contactsFolder) {
        throw "Source edgerunners2076.journal.json must contain both 'quests' and 'contacts' primary folders."
    }
    $sideQuestFolder = $questsFolder.Data.entries | Where-Object { $_.Data.id -eq "side_quest" } | Select-Object -First 1
    $metaFolder = $questsFolder.Data.entries | Where-Object { $_.Data.id -eq "meta" } | Select-Object -First 1
    if ($null -eq $sideQuestFolder -or $null -eq $metaFolder) {
        throw "Source edgerunners2076.journal.json 'quests' folder must contain both 'side_quest' and 'meta' folders."
    }
    $questEntry = $sideQuestFolder.Data.entries | Where-Object { $_.Data.id -eq "edgerunners_2076" } | Select-Object -First 1
    if ($null -eq $questEntry) {
        throw "Source edgerunners2076.journal.json missing quest 'quests/side_quest/edgerunners_2076'."
    }
    $questNode = $questEntry.Data
    $phaseNode = $questNode.entries[1].Data
    $srcObjCount = @($phaseNode.entries).Count
    if ($srcObjCount -ne 9) {
        throw "Expected 9 quest objectives under '$($phaseNode.id)', found $srcObjCount."
    }
    $scavObj = $phaseNode.entries | Where-Object { $_.Data.id -eq "01b_scav_test" } | Select-Object -First 1
    $distractObj = $phaseNode.entries | Where-Object { $_.Data.id -eq "04c_arasaka_distraction" } | Select-Object -First 1
    $faradayObj = $phaseNode.entries | Where-Object { $_.Data.id -eq "04d_finish_faraday" } | Select-Object -First 1
    $faradayPin = if ($null -ne $faradayObj) { $faradayObj.Data.entries | Where-Object { $_.Data.id -eq "pin_finish_faraday" } | Select-Object -First 1 } else { $null }
    if ($null -eq $scavObj -or $null -eq $distractObj -or $distractObj.Data.optional -ne 1 -or $null -eq $faradayObj -or $faradayObj.Data.optional -ne 1 -or $null -eq $faradayPin) {
        throw "Source edgerunners2076.journal.json missing '01b_scav_test', optional '04c_arasaka_distraction', or optional '04d_finish_faraday'/'pin_finish_faraday' under '$($phaseNode.id)'."
    }
    $metaQuest = $metaFolder.Data.entries | Where-Object { $_.Data.id -eq "02_sickness" } | Select-Object -First 1
    $metaPhase = if ($null -ne $metaQuest) { $metaQuest.Data.entries | Where-Object { $_.Data.id -eq "q115" } | Select-Object -First 1 } else { $null }
    $metaStormObj = if ($null -ne $metaPhase) { $metaPhase.Data.entries | Where-Object { $_.Data.id -eq "02b_storm_arasaka_tower" } | Select-Object -First 1 } else { $null }
    $metaStormPin = if ($null -ne $metaStormObj) { $metaStormObj.Data.entries | Where-Object { $_.Data.id -eq "pin_storm_arasaka_tower" } | Select-Object -First 1 } else { $null }
    if ($null -eq $metaStormObj -or $metaStormObj.Data.optional -ne 1 -or $null -eq $metaStormPin -or $metaStormPin.Data.enableGPS -ne 1) {
        throw "Source edgerunners2076.journal.json missing optional objective 'quests/meta/02_sickness/q115/02b_storm_arasaka_tower' or GPS mappin 'pin_storm_arasaka_tower'."
    }
    $faradayContact = $contactsFolder.Data.entries | Where-Object { $_.Data.id -eq "edgerunners_faraday" } | Select-Object -First 1
    if ($null -eq $faradayContact) {
        throw "Source edgerunners2076.journal.json missing contact 'edgerunners_faraday'."
    }
    $faradayConv = $faradayContact.Data.entries | Where-Object { $_.Data.id -eq "faraday_blackmail" } | Select-Object -First 1
    $faradayMsg = if ($null -ne $faradayConv) { $faradayConv.Data.entries | Where-Object { $_.Data.id -eq "msg_faraday_threat" } | Select-Object -First 1 } else { $null }
    $faradayGroup = if ($null -ne $faradayConv) { $faradayConv.Data.entries | Where-Object { $_.Data.id -eq "ch_faraday_reply" } | Select-Object -First 1 } else { $null }
    $faradayReplyIds = if ($null -ne $faradayGroup) { @($faradayGroup.Data.entries | ForEach-Object { $_.Data.id }) } else { @() }
    if ($null -eq $faradayMsg -or $faradayReplyIds.Count -ne 3 -or ($faradayReplyIds -join ',') -ne "reply_think,reply_no_choice,reply_block") {
        throw "Source Faraday SMS structure mismatch (replies='$($faradayReplyIds -join ',')')."
    }
    $falcoContact = $contactsFolder.Data.entries | Where-Object { $_.Data.id -eq "edgerunners_falco" } | Select-Object -First 1
    $falcoConv = if ($null -ne $falcoContact) { $falcoContact.Data.entries | Where-Object { $_.Data.id -eq "falco_loose_ends" } | Select-Object -First 1 } else { $null }
    $falcoWakeupMsg = if ($null -ne $falcoConv) { $falcoConv.Data.entries | Where-Object { $_.Data.id -eq "msg_falco_vik_wakeup" } | Select-Object -First 1 } else { $null }
    $falcoMsg = if ($null -ne $falcoConv) { $falcoConv.Data.entries | Where-Object { $_.Data.id -eq "msg_falco_david_lost" } | Select-Object -First 1 } else { $null }
    if ($null -eq $falcoWakeupMsg -or $null -eq $falcoMsg) {
        throw "Source edgerunners2076.journal.json missing Falco messages ('msg_falco_vik_wakeup' or 'msg_falco_david_lost')."
    }
    $kiwiContact = $contactsFolder.Data.entries | Where-Object { $_.Data.id -eq "edgerunners_kiwi" } | Select-Object -First 1
    $kiwiConv = if ($null -ne $kiwiContact) { $kiwiContact.Data.entries | Where-Object { $_.Data.id -eq "kiwi_thread" } | Select-Object -First 1 } else { $null }
    $kiwiSosMsg = if ($null -ne $kiwiConv) { $kiwiConv.Data.entries | Where-Object { $_.Data.id -eq "msg_kiwi_gas_sos" } | Select-Object -First 1 } else { $null }
    $kiwiSavedMsg = if ($null -ne $kiwiConv) { $kiwiConv.Data.entries | Where-Object { $_.Data.id -eq "msg_kiwi_saved_thanks" } | Select-Object -First 1 } else { $null }
    $kiwiApologyMsg = if ($null -ne $kiwiConv) { $kiwiConv.Data.entries | Where-Object { $_.Data.id -eq "msg_kiwi_apology_sos" } | Select-Object -First 1 } else { $null }
    $kiwiRoom102Charged = if ($null -ne $kiwiConv) { $kiwiConv.Data.entries | Where-Object { $_.Data.id -eq "msg_kiwi_room102_charged" } | Select-Object -First 1 } else { $null }
    $kiwiRoom102Pity = if ($null -ne $kiwiConv) { $kiwiConv.Data.entries | Where-Object { $_.Data.id -eq "msg_kiwi_room102_pity" } | Select-Object -First 1 } else { $null }
    if ($null -eq $kiwiSosMsg -or $null -eq $kiwiSavedMsg -or $null -eq $kiwiApologyMsg -or $null -eq $kiwiRoom102Charged -or $null -eq $kiwiRoom102Pity) {
        throw "Source edgerunners2076.journal.json missing Kiwi contact messages ('msg_kiwi_gas_sos', 'msg_kiwi_saved_thanks', 'msg_kiwi_apology_sos', 'msg_kiwi_room102_charged', or 'msg_kiwi_room102_pity')."
    }
    $reginaContact = $contactsFolder.Data.entries | Where-Object { $_.Data.id -eq "regina_jones" } | Select-Object -First 1
    $reginaMaineConv = if ($null -ne $reginaContact) { $reginaContact.Data.entries | Where-Object { $_.Data.id -eq "edgerunners_maine_psycho" } | Select-Object -First 1 } else { $null }
    $reginaMaineBrief = if ($null -ne $reginaMaineConv) { $reginaMaineConv.Data.entries | Where-Object { $_.Data.id -eq "msg_regina_maine_brief" } | Select-Object -First 1 } else { $null }
    $reginaMainePeaceful = if ($null -ne $reginaMaineConv) { $reginaMaineConv.Data.entries | Where-Object { $_.Data.id -eq "msg_regina_maine_peaceful" } | Select-Object -First 1 } else { $null }
    $reginaMaineLethal = if ($null -ne $reginaMaineConv) { $reginaMaineConv.Data.entries | Where-Object { $_.Data.id -eq "msg_regina_maine_lethal" } | Select-Object -First 1 } else { $null }
    $reginaMaineAbandoned = if ($null -ne $reginaMaineConv) { $reginaMaineConv.Data.entries | Where-Object { $_.Data.id -eq "msg_regina_maine_abandoned" } | Select-Object -First 1 } else { $null }
    $reginaLucyConv = if ($null -ne $reginaContact) { $reginaContact.Data.entries | Where-Object { $_.Data.id -eq "edgerunners_lucy_japantown" } | Select-Object -First 1 } else { $null }
    $reginaLucyPin = if ($null -ne $reginaLucyConv) { $reginaLucyConv.Data.entries | Where-Object { $_.Data.id -eq "msg_regina_lucy_pin" } | Select-Object -First 1 } else { $null }
    $reginaLucyCheckin = if ($null -ne $reginaLucyConv) { $reginaLucyConv.Data.entries | Where-Object { $_.Data.id -eq "msg_regina_lucy_checkin" } | Select-Object -First 1 } else { $null }
    $reginaLucyGroup = if ($null -ne $reginaLucyConv) { $reginaLucyConv.Data.entries | Where-Object { $_.Data.id -eq "ch_regina_lucy_reply" } | Select-Object -First 1 } else { $null }
    $reginaLucyReply = if ($null -ne $reginaLucyGroup) { $reginaLucyGroup.Data.entries | Where-Object { $_.Data.id -eq "reply_regina_lucy_not_psycho" } | Select-Object -First 1 } else { $null }
    $reginaLucyClosed = if ($null -ne $reginaLucyConv) { $reginaLucyConv.Data.entries | Where-Object { $_.Data.id -eq "msg_regina_lucy_closed" } | Select-Object -First 1 } else { $null }
    $reginaLucyKilled = if ($null -ne $reginaLucyConv) { $reginaLucyConv.Data.entries | Where-Object { $_.Data.id -eq "msg_regina_lucy_killed" } | Select-Object -First 1 } else { $null }
    $reginaAllFoodsConv = if ($null -ne $reginaContact) { $reginaContact.Data.entries | Where-Object { $_.Data.id -eq "edgerunners_rebecca_allfoods" } | Select-Object -First 1 } else { $null }
    $reginaAfPin = if ($null -ne $reginaAllFoodsConv) { $reginaAllFoodsConv.Data.entries | Where-Object { $_.Data.id -eq "msg_regina_allfoods_pin" } | Select-Object -First 1 } else { $null }
    $reginaAfCheckin = if ($null -ne $reginaAllFoodsConv) { $reginaAllFoodsConv.Data.entries | Where-Object { $_.Data.id -eq "msg_regina_allfoods_checkin" } | Select-Object -First 1 } else { $null }
    $reginaAfGroup = if ($null -ne $reginaAllFoodsConv) { $reginaAllFoodsConv.Data.entries | Where-Object { $_.Data.id -eq "ch_regina_allfoods_reply" } | Select-Object -First 1 } else { $null }
    $reginaAfReply = if ($null -ne $reginaAfGroup) { $reginaAfGroup.Data.entries | Where-Object { $_.Data.id -eq "reply_regina_rebecca_not_psycho" } | Select-Object -First 1 } else { $null }
    $reginaAfClosed = if ($null -ne $reginaAllFoodsConv) { $reginaAllFoodsConv.Data.entries | Where-Object { $_.Data.id -eq "msg_regina_allfoods_closed" } | Select-Object -First 1 } else { $null }
    $reginaAfKilled = if ($null -ne $reginaAllFoodsConv) { $reginaAllFoodsConv.Data.entries | Where-Object { $_.Data.id -eq "msg_regina_allfoods_killed" } | Select-Object -First 1 } else { $null }
    $reginaAfLucyWarn = if ($null -ne $reginaAllFoodsConv) { $reginaAllFoodsConv.Data.entries | Where-Object { $_.Data.id -eq "msg_regina_allfoods_lucy_warning" } | Select-Object -First 1 } else { $null }
    $reginaNcpdConv = if ($null -ne $reginaContact) { $reginaContact.Data.entries | Where-Object { $_.Data.id -eq "edgerunners_construction_ncpd" } | Select-Object -First 1 } else { $null }
    $reginaNcpdAlert = if ($null -ne $reginaNcpdConv) { $reginaNcpdConv.Data.entries | Where-Object { $_.Data.id -eq "msg_regina_ncpd_alert" } | Select-Object -First 1 } else { $null }
    $reginaNcpdAlertNoReb = if ($null -ne $reginaNcpdConv) { $reginaNcpdConv.Data.entries | Where-Object { $_.Data.id -eq "msg_regina_ncpd_alert_no_rebecca" } | Select-Object -First 1 } else { $null }
    if ($null -eq $reginaContact -or $null -eq $reginaMaineBrief -or $null -eq $reginaMainePeaceful -or $null -eq $reginaMaineLethal -or $null -eq $reginaMaineAbandoned -or $null -eq $reginaLucyPin -or $null -eq $reginaLucyCheckin -or $null -eq $reginaLucyReply -or $null -eq $reginaLucyClosed -or $null -eq $reginaLucyKilled -or $null -eq $reginaAfPin -or $null -eq $reginaAfCheckin -or $null -eq $reginaAfReply -or $null -eq $reginaAfClosed -or $null -eq $reginaAfKilled -or $null -eq $reginaAfLucyWarn -or $null -eq $reginaNcpdAlert -or $null -eq $reginaNcpdAlertNoReb) {
        throw "Source edgerunners2076.journal.json missing Regina Jones Cyberpsycho/NCPD conversations/messages/reply under 'contacts/regina_jones'."
    }
    $panamContact = $contactsFolder.Data.entries | Where-Object { $_.Data.id -eq "panam" } | Select-Object -First 1
    $panamConv = if ($null -ne $panamContact) { $panamContact.Data.entries | Where-Object { $_.Data.id -eq "edgerunners_panam_badlands" } | Select-Object -First 1 } else { $null }
    $panamDrinksMsg = if ($null -ne $panamConv) { $panamConv.Data.entries | Where-Object { $_.Data.id -eq "msg_panam_badlands_drinks" } | Select-Object -First 1 } else { $null }
    $ozobQuest = $sideQuestFolder.Data.entries | Where-Object { $_.Data.id -eq "edgerunners_ozob_hangout" } | Select-Object -First 1
    $ozobPhase = if ($null -ne $ozobQuest) { $ozobQuest.Data.entries | Where-Object { $_.Data.id -eq "phase_hangout" } | Select-Object -First 1 } else { $null }
    $ozobObj1 = if ($null -ne $ozobPhase) { $ozobPhase.Data.entries | Where-Object { $_.Data.id -eq "01_head_to_apartment" } | Select-Object -First 1 } else { $null }
    $ozobObj2 = if ($null -ne $ozobPhase) { $ozobPhase.Data.entries | Where-Object { $_.Data.id -eq "02_hangout_ozob" } | Select-Object -First 1 } else { $null }
    if ($null -eq $ozobQuest -or $null -eq $ozobObj1 -or $null -eq $ozobObj2) {
        throw "Source edgerunners2076.journal.json missing Ozob hangout quest 'quests/side_quest/edgerunners_ozob_hangout' or objectives."
    }
    $ozobContact = $contactsFolder.Data.entries | Where-Object { $_.Data.id -eq "ozob" } | Select-Object -First 1
    $ozobConv = if ($null -ne $ozobContact) { $ozobContact.Data.entries | Where-Object { $_.Data.id -eq "edgerunners_ozob_romance" } | Select-Object -First 1 } else { $null }
    $ozobInvite = if ($null -ne $ozobConv) { $ozobConv.Data.entries | Where-Object { $_.Data.id -eq "msg_ozob_invite" } | Select-Object -First 1 } else { $null }
    $ozobGroup = if ($null -ne $ozobConv) { $ozobConv.Data.entries | Where-Object { $_.Data.id -eq "ch_ozob_invite_reply" } | Select-Object -First 1 } else { $null }
    $ozobReplyIds = if ($null -ne $ozobGroup) { @($ozobGroup.Data.entries | ForEach-Object { $_.Data.id }) } else { @() }
    $ozobOnMyWay = if ($null -ne $ozobConv) { $ozobConv.Data.entries | Where-Object { $_.Data.id -eq "msg_ozob_on_my_way" } | Select-Object -First 1 } else { $null }
    $ozobRaincheck = if ($null -ne $ozobConv) { $ozobConv.Data.entries | Where-Object { $_.Data.id -eq "msg_ozob_raincheck" } | Select-Object -First 1 } else { $null }
    $ozobFollowup = if ($null -ne $ozobConv) { $ozobConv.Data.entries | Where-Object { $_.Data.id -eq "msg_ozob_followup" } | Select-Object -First 1 } else { $null }
    if ($null -eq $ozobContact -or $null -eq $ozobInvite -or ($ozobReplyIds -join ',') -ne "reply_ozob_come_over,reply_ozob_not_now" -or $null -eq $ozobOnMyWay -or $null -eq $ozobRaincheck -or $null -eq $ozobFollowup) {
        throw "Source edgerunners2076.journal.json missing Ozob romance SMS thread under 'contacts/ozob/edgerunners_ozob_romance'."
    }
    if ($null -eq $panamContact -or $null -eq $panamConv -or $null -eq $panamDrinksMsg) {
        throw "Source edgerunners2076.journal.json missing Panam Badlands drinks SMS ('contacts/panam/edgerunners_panam_badlands/msg_panam_badlands_drinks')."
    }
    $onscreensFolder = $rootEntries | Where-Object { $_.Data.id -eq "onscreens" } | Select-Object -First 1
    $emailsFolder = if ($null -ne $onscreensFolder) { $onscreensFolder.Data.entries | Where-Object { $_.Data.id -eq "emails" } | Select-Object -First 1 } else { $null }
    $shardGroup = if ($null -ne $emailsFolder) { $emailsFolder.Data.entries | Where-Object { $_.Data.id -eq "edgerunners2076" } | Select-Object -First 1 } else { $null }
    $shardDorio = if ($null -ne $shardGroup) { $shardGroup.Data.entries | Where-Object { $_.Data.id -eq "shard_maine_dorio" } | Select-Object -First 1 } else { $null }
    $shardFault = if ($null -ne $shardGroup) { $shardGroup.Data.entries | Where-Object { $_.Data.id -eq "shard_is_this_my_fault" } | Select-Object -First 1 } else { $null }
    if ($null -eq $shardGroup -or $null -eq $shardDorio -or $null -eq $shardFault) {
        throw "Source edgerunners2076.journal.json missing readable shards under 'onscreens/emails/edgerunners2076' ('shard_maine_dorio' / 'shard_is_this_my_fault')."
    }
    Write-Host "[1/4] Validated source edgerunners2076.journal.json (quest='$($questNode.id)', $srcObjCount objectives, contacts='edgerunners_faraday'+'edgerunners_falco'+'edgerunners_kiwi'+'regina_jones'+'panam', 2 readable shards, zero LocKey# prefixes)."

    if (Test-Path -LiteralPath $WorkDir) {
        Remove-Item -LiteralPath $WorkDir -Recurse -Force
    }
    $InDir = Join-Path $WorkDir "in"
    $StageRoot = Join-Path $WorkDir "Edgerunners2076_Journal"
    $StageJournalDir = Join-Path $StageRoot "edgerunners2076\journal"
    $StageWorldDir = Join-Path $StageRoot "edgerunners2076\world"
    $VerifyDir = Join-Path $WorkDir "verify"
    New-Item -ItemType Directory -Path $InDir, $StageJournalDir, $StageWorldDir, $VerifyDir -Force | Out-Null

    # 1. Stage source journal JSON
    $inJournalJson = Join-Path $InDir "edgerunners2076.journal.json"
    Copy-Item -LiteralPath $SourceJournal -Destination $inJournalJson -Force

    # 2. Emit ArchiveXL streamingsector + streamingblock containing NE Afterlife booth seat workspot (worldAISpotNode)
    $sectorDepot = "edgerunners2076\world\edgerunners2076_afterlife.streamingsector"
    $blockDepot = "edgerunners2076\world\edgerunners2076_afterlife.streamingblock"
    $seatWorkspot = "base\workspots\master\master_generic__sit_chair__sit_around__01.workspot"
    $seatNodeRef = '$/03_night_city/c_watson/little_china/#edgerunners_kiwi_booth_ws'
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
                            '$type' = "worldAISpotNode"
                            crowdBlacklist = [ordered]@{ '$type' = "redTagList"; tags = @() }
                            crowdWhitelist = [ordered]@{ '$type' = "redTagList"; tags = @() }
                            debugName = [ordered]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "edgerunners_kiwi_booth_ws" }
                            disableBumps = 0
                            isHostOnly = 0
                            isVisibleInGame = 1
                            isWorkspotInfinite = 1
                            isWorkspotStatic = 0
                            lookAtTarget = [ordered]@{ '$type' = "NodeRef"; '$storage' = "uint64"; '$value' = "0" }
                            markings = @()
                            proxyScale = $null
                            sourcePrefabHash = "0"
                            spot = [ordered]@{
                                HandleId = "1"
                                Data = [ordered]@{
                                    '$type' = "AIActionSpot"
                                    ActorBodytypeE3 = "Undefined"
                                    clippingSpaceOrientation = 180
                                    clippingSpaceRange = 120
                                    enabledWhenMasterOccupied = 0
                                    masterNodeRef = [ordered]@{ '$type' = "NodeRef"; '$storage' = "uint64"; '$value' = "0" }
                                    resource = [ordered]@{
                                        DepotPath = [ordered]@{ '$type' = "ResourcePath"; '$storage' = "string"; '$value' = $seatWorkspot }
                                        Flags = "Soft"
                                    }
                                    snapToGround = 0
                                    useClippingSpace = 0
                                }
                            }
                            useCrowdBlacklist = 0
                            useCrowdWhitelist = 0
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

    $inSectorJson = Join-Path $InDir "edgerunners2076_afterlife.streamingsector.json"
    $inBlockJson = Join-Path $InDir "edgerunners2076_afterlife.streamingblock.json"
    [System.IO.File]::WriteAllText($inSectorJson, ($sectorJson | ConvertTo-Json -Depth 25), (New-Object System.Text.UTF8Encoding($false)))
    [System.IO.File]::WriteAllText($inBlockJson, ($blockJson | ConvertTo-Json -Depth 25), (New-Object System.Text.UTF8Encoding($false)))

    # 2B. Emit second ArchiveXL streamingsector + streamingblock for Sunset Motel Ozob massive sandwich rig
    $motelSectorDepot = "edgerunners2076\world\edgerunners2076_sunset_motel.streamingsector"
    $motelBlockDepot = "edgerunners2076\world\edgerunners2076_sunset_motel.streamingblock"
    $sandwichEntPath = "base\quest\minor_quests\mq025\entities\mq025_ozob_sandwich.ent"
    $sandwichNodeRef = '$/03_night_city/c_badlands/sunset_motel/#edgerunners_ozob_sandwich'
    $sandwichGlobalNodeHash = [EdgerunnersFnv1a64]::Compute($sandwichNodeRef)
    $ozobEatNodeRef = '$/03_night_city/c_badlands/sunset_motel/#edgerunners_ozob_eat_ws'
    $ozobEatWorkspot = "base\workspots\common\wall\generic__stand_wall_lean_back_burger__eat__01.workspot"
    $ozobEatGlobalNodeHash = [EdgerunnersFnv1a64]::Compute($ozobEatNodeRef)

    # Ozob Sunset Motel apron pos (1635.0, -775.5, 49.98) facing West (-X) -> sandwich at (1634.72, -775.50, 51.24), yaw 90 deg
    $sandwichNodeDataEntry = [ordered]@{
        '$type' = "worldCompiledNodeInstanceSetupInfo"
        dataGroup = "Base"
        externalInplaceResourceHash = [ordered]@{
            DepotPath = [ordered]@{ '$type' = "ResourcePath"; '$storage' = "uint64"; '$value' = "0" }
            Flags = "Default"
        }
        globalNodeId = [ordered]@{ '$type' = "worldGlobalNodeID"; hash = $sandwichGlobalNodeHash }
        instanceIndex = 4294967295
        nodeFlags = "FLAG_AllowForceStreamIn"
        nodeIdx = "0"
        patchedNode = [ordered]@{ '$type' = "NodeRef"; '$storage' = "uint64"; '$value' = "0" }
        preboostStreamingRefPoint = [ordered]@{ '$type' = "Vector3"; X = 1634.72; Y = -775.50; Z = 51.24 }
        proxyMeshId = [ordered]@{ '$type' = "worldGlobalNodeID"; hash = "0" }
        scale = [ordered]@{ '$type' = "Vector3"; X = 1.0; Y = 1.0; Z = 1.0 }
        secondaryRefPointDistance = 0.0
        secondaryRefPointPosition = [ordered]@{ '$type' = "Vector3"; X = 1634.72; Y = -775.50; Z = 51.24 }
        streamingDistance = 80.0
        streamingPriority = "1"
        streamingRefPoint = [ordered]@{ '$type' = "Vector3"; X = 1634.72; Y = -775.50; Z = 51.24 }
        todvisMask = "0"
        transform = [ordered]@{
            '$type' = "Transform"
            orientation = [ordered]@{ '$type' = "Quaternion"; i = 0.0; j = 0.0; k = 0.7071068; r = 0.7071068 }
            position = [ordered]@{ '$type' = "Vector4"; W = 0.0; X = 1634.72; Y = -775.50; Z = 51.24 }
        }
    }

    # Final Badlands Ozob wall-lean eating spot flush against Sunset Motel exterior wall (1648.0, -789.6, 49.84), yaw +105 deg (NNW into courtyard).
    $ozobEatNodeDataEntry = [ordered]@{
        '$type' = "worldCompiledNodeInstanceSetupInfo"
        dataGroup = "Base"
        externalInplaceResourceHash = [ordered]@{
            DepotPath = [ordered]@{ '$type' = "ResourcePath"; '$storage' = "uint64"; '$value' = "0" }
            Flags = "Default"
        }
        globalNodeId = [ordered]@{ '$type' = "worldGlobalNodeID"; hash = $ozobEatGlobalNodeHash }
        instanceIndex = 4294967295
        nodeFlags = "FLAG_AllowForceStreamIn"
        nodeIdx = "1"
        patchedNode = [ordered]@{ '$type' = "NodeRef"; '$storage' = "uint64"; '$value' = "0" }
        preboostStreamingRefPoint = [ordered]@{ '$type' = "Vector3"; X = 1648.0; Y = -789.6; Z = 49.84 }
        proxyMeshId = [ordered]@{ '$type' = "worldGlobalNodeID"; hash = "0" }
        scale = [ordered]@{ '$type' = "Vector3"; X = 1.0; Y = 1.0; Z = 1.0 }
        secondaryRefPointDistance = 0.0
        secondaryRefPointPosition = [ordered]@{ '$type' = "Vector3"; X = 1648.0; Y = -789.6; Z = 49.84 }
        streamingDistance = 80.0
        streamingPriority = "1"
        streamingRefPoint = [ordered]@{ '$type' = "Vector3"; X = 1648.0; Y = -789.6; Z = 49.84 }
        todvisMask = "0"
        transform = [ordered]@{
            '$type' = "Transform"
            orientation = [ordered]@{ '$type' = "Quaternion"; i = 0.0; j = 0.0; k = 0.7933533; r = 0.6087614 }
            position = [ordered]@{ '$type' = "Vector4"; W = 0.0; X = 1648.0; Y = -789.6; Z = 49.84 }
        }
    }

    $motelSectorJson = [ordered]@{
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
                    Data = @($sandwichNodeDataEntry, $ozobEatNodeDataEntry)
                }
                nodeRefs = @(
                    [ordered]@{ '$type' = "NodeRef"; '$storage' = "string"; '$value' = $sandwichNodeRef },
                    [ordered]@{ '$type' = "NodeRef"; '$storage' = "string"; '$value' = $ozobEatNodeRef }
                )
                nodes = @(
                    [ordered]@{
                        HandleId = "0"
                        Data = [ordered]@{
                            '$type' = "worldEntityNode"
                            appearanceName = [ordered]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "default" }
                            debugName = [ordered]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "edgerunners_ozob_sandwich" }
                            entityTemplate = [ordered]@{
                                DepotPath = [ordered]@{ '$type' = "ResourcePath"; '$storage' = "string"; '$value' = $sandwichEntPath }
                                Flags = "Soft"
                            }
                            instanceData = $null
                            isVisibleInGame = 1
                            sourcePrefabHash = "0"
                        }
                    },
                    [ordered]@{
                        HandleId = "1"
                        Data = [ordered]@{
                            '$type' = "worldAISpotNode"
                            crowdBlacklist = [ordered]@{ '$type' = "redTagList"; tags = @() }
                            crowdWhitelist = [ordered]@{ '$type' = "redTagList"; tags = @() }
                            debugName = [ordered]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "edgerunners_ozob_eat_ws" }
                            disableBumps = 0
                            isHostOnly = 0
                            isVisibleInGame = 1
                            isWorkspotInfinite = 1
                            isWorkspotStatic = 0
                            lookAtTarget = [ordered]@{ '$type' = "NodeRef"; '$storage' = "uint64"; '$value' = "0" }
                            markings = @()
                            proxyScale = $null
                            sourcePrefabHash = "0"
                            spot = [ordered]@{
                                HandleId = "2"
                                Data = [ordered]@{
                                    '$type' = "AIActionSpot"
                                    ActorBodytypeE3 = "Undefined"
                                    clippingSpaceOrientation = 180
                                    clippingSpaceRange = 120
                                    enabledWhenMasterOccupied = 0
                                    masterNodeRef = [ordered]@{ '$type' = "NodeRef"; '$storage' = "uint64"; '$value' = "0" }
                                    resource = [ordered]@{
                                        DepotPath = [ordered]@{ '$type' = "ResourcePath"; '$storage' = "string"; '$value' = $ozobEatWorkspot }
                                        Flags = "Soft"
                                    }
                                    snapToGround = 0
                                    useClippingSpace = 0
                                }
                            }
                            useCrowdBlacklist = 0
                            useCrowdWhitelist = 0
                        }
                    }
                )
                persistentNodeIndex = 0
                persistentNodes = @($sandwichNodeDataEntry, $ozobEatNodeDataEntry)
                variantIndices = @(0)
                variantNodes = @()
                version = 68
            }
            EmbeddedFiles = @()
        }
    }

    $motelBlockJson = [ordered]@{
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
                        blockIndex = [ordered]@{ '$type' = "worldStreamingBlockIndex"; oup = "Base"; rldGridCell = 8425322 }
                        category = "Exterior"
                        data = [ordered]@{
                            DepotPath = [ordered]@{ '$type' = "ResourcePath"; '$storage' = "string"; '$value' = $motelSectorDepot }
                            Flags = "Soft"
                        }
                        level = 0
                        numNodeRanges = 1
                        questPrefabNodeRef = [ordered]@{ '$type' = "NodeRef"; '$storage' = "uint64"; '$value' = "0" }
                        streamingBox = [ordered]@{
                            '$type' = "Box"
                            Max = [ordered]@{ '$type' = "Vector4"; W = 1.0; X = 1690.0; Y = -720.0; Z = 75.0 }
                            Min = [ordered]@{ '$type' = "Vector4"; W = 1.0; X = 1580.0; Y = -830.0; Z = 35.0 }
                        }
                        variants = @()
                    }
                )
            }
            EmbeddedFiles = @()
        }
    }

    $inMotelSectorJson = Join-Path $InDir "edgerunners2076_sunset_motel.streamingsector.json"
    $inMotelBlockJson = Join-Path $InDir "edgerunners2076_sunset_motel.streamingblock.json"
    [System.IO.File]::WriteAllText($inMotelSectorJson, ($motelSectorJson | ConvertTo-Json -Depth 25), (New-Object System.Text.UTF8Encoding($false)))
    [System.IO.File]::WriteAllText($inMotelBlockJson, ($motelBlockJson | ConvertTo-Json -Depth 25), (New-Object System.Text.UTF8Encoding($false)))

    # 2C. Emit third ArchiveXL Interior streamingsector + streamingblock for V's H10 desk Misty's Pills bottles
    $h10DeskSectorDepot = "edgerunners2076\world\edgerunners2076_h10_desk.streamingsector"
    $h10DeskBlockDepot = "edgerunners2076\world\edgerunners2076_h10_desk.streamingblock"
    $omegaEntPath = "base\quest\main_quests\part1\q115\entities\q115_ripperdoc_blocker_bottle.ent"
    $pseudoEntPath = "base\quest\main_quests\part1\q115\entities\q115_ripperdoc_booster_bottle.ent"
    $omegaNodeRef = '$/03_night_city/c_watson/little_china/#edgerunners_h10_omega_bottle'
    $pseudoNodeRef = '$/03_night_city/c_watson/little_china/#edgerunners_h10_pseudo_bottle'
    $omegaGlobalHash = [EdgerunnersFnv1a64]::Compute($omegaNodeRef)
    $pseudoGlobalHash = [EdgerunnersFnv1a64]::Compute($pseudoNodeRef)

    $omegaNodeDataEntry = [ordered]@{
        '$type' = "worldCompiledNodeInstanceSetupInfo"
        dataGroup = "Base"
        externalInplaceResourceHash = [ordered]@{
            DepotPath = [ordered]@{ '$type' = "ResourcePath"; '$storage' = "uint64"; '$value' = "0" }
            Flags = "Default"
        }
        globalNodeId = [ordered]@{ '$type' = "worldGlobalNodeID"; hash = $omegaGlobalHash }
        instanceIndex = 4294967295
        nodeFlags = "FLAG_AllowForceStreamIn"
        nodeIdx = "0"
        patchedNode = [ordered]@{ '$type' = "NodeRef"; '$storage' = "uint64"; '$value' = "0" }
        preboostStreamingRefPoint = [ordered]@{ '$type' = "Vector3"; X = -1386.80; Y = 1273.75; Z = 123.865 }
        proxyMeshId = [ordered]@{ '$type' = "worldGlobalNodeID"; hash = "0" }
        scale = [ordered]@{ '$type' = "Vector3"; X = 1.0; Y = 1.0; Z = 1.0 }
        secondaryRefPointDistance = 0.0
        secondaryRefPointPosition = [ordered]@{ '$type' = "Vector3"; X = -1386.80; Y = 1273.75; Z = 123.865 }
        streamingDistance = 80.0
        streamingPriority = "1"
        streamingRefPoint = [ordered]@{ '$type' = "Vector3"; X = -1386.80; Y = 1273.75; Z = 123.865 }
        todvisMask = "0"
        transform = [ordered]@{
            '$type' = "Transform"
            orientation = [ordered]@{ '$type' = "Quaternion"; i = 0.0; j = 0.0; k = 0.0; r = 1.0 }
            position = [ordered]@{ '$type' = "Vector4"; W = 0.0; X = -1386.80; Y = 1273.75; Z = 123.865 }
        }
    }

    $pseudoNodeDataEntry = [ordered]@{
        '$type' = "worldCompiledNodeInstanceSetupInfo"
        dataGroup = "Base"
        externalInplaceResourceHash = [ordered]@{
            DepotPath = [ordered]@{ '$type' = "ResourcePath"; '$storage' = "uint64"; '$value' = "0" }
            Flags = "Default"
        }
        globalNodeId = [ordered]@{ '$type' = "worldGlobalNodeID"; hash = $pseudoGlobalHash }
        instanceIndex = 4294967295
        nodeFlags = "FLAG_AllowForceStreamIn"
        nodeIdx = "1"
        patchedNode = [ordered]@{ '$type' = "NodeRef"; '$storage' = "uint64"; '$value' = "0" }
        preboostStreamingRefPoint = [ordered]@{ '$type' = "Vector3"; X = -1386.80; Y = 1273.85; Z = 123.865 }
        proxyMeshId = [ordered]@{ '$type' = "worldGlobalNodeID"; hash = "0" }
        scale = [ordered]@{ '$type' = "Vector3"; X = 1.0; Y = 1.0; Z = 1.0 }
        secondaryRefPointDistance = 0.0
        secondaryRefPointPosition = [ordered]@{ '$type' = "Vector3"; X = -1386.80; Y = 1273.85; Z = 123.865 }
        streamingDistance = 80.0
        streamingPriority = "1"
        streamingRefPoint = [ordered]@{ '$type' = "Vector3"; X = -1386.80; Y = 1273.85; Z = 123.865 }
        todvisMask = "0"
        transform = [ordered]@{
            '$type' = "Transform"
            orientation = [ordered]@{ '$type' = "Quaternion"; i = 0.0; j = 0.0; k = 0.0; r = 1.0 }
            position = [ordered]@{ '$type' = "Vector4"; W = 0.0; X = -1386.80; Y = 1273.85; Z = 123.865 }
        }
    }

    $h10DeskSectorJson = [ordered]@{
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
                    Data = @($omegaNodeDataEntry, $pseudoNodeDataEntry)
                }
                nodeRefs = @(
                    [ordered]@{ '$type' = "NodeRef"; '$storage' = "string"; '$value' = $omegaNodeRef },
                    [ordered]@{ '$type' = "NodeRef"; '$storage' = "string"; '$value' = $pseudoNodeRef }
                )
                nodes = @(
                    [ordered]@{
                        HandleId = "0"
                        Data = [ordered]@{
                            '$type' = "worldEntityNode"
                            appearanceName = [ordered]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "default" }
                            debugName = [ordered]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "edgerunners_h10_omega_bottle" }
                            entityTemplate = [ordered]@{
                                DepotPath = [ordered]@{ '$type' = "ResourcePath"; '$storage' = "string"; '$value' = $omegaEntPath }
                                Flags = "Soft"
                            }
                            instanceData = $null
                            isVisibleInGame = 1
                            sourcePrefabHash = "0"
                        }
                    },
                    [ordered]@{
                        HandleId = "1"
                        Data = [ordered]@{
                            '$type' = "worldEntityNode"
                            appearanceName = [ordered]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "default" }
                            debugName = [ordered]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "edgerunners_h10_pseudo_bottle" }
                            entityTemplate = [ordered]@{
                                DepotPath = [ordered]@{ '$type' = "ResourcePath"; '$storage' = "string"; '$value' = $pseudoEntPath }
                                Flags = "Soft"
                            }
                            instanceData = $null
                            isVisibleInGame = 1
                            sourcePrefabHash = "0"
                        }
                    }
                )
                persistentNodeIndex = 0
                persistentNodes = @($omegaNodeDataEntry, $pseudoNodeDataEntry)
                variantIndices = @(0)
                variantNodes = @()
                version = 68
            }
            EmbeddedFiles = @()
        }
    }

    $h10DeskBlockJson = [ordered]@{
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
                        blockIndex = [ordered]@{ '$type' = "worldStreamingBlockIndex"; oup = "Base"; rldGridCell = 8491882 }
                        category = "Exterior"
                        data = [ordered]@{
                            DepotPath = [ordered]@{ '$type' = "ResourcePath"; '$storage' = "string"; '$value' = $h10DeskSectorDepot }
                            Flags = "Soft"
                        }
                        level = 0
                        numNodeRanges = 1
                        questPrefabNodeRef = [ordered]@{ '$type' = "NodeRef"; '$storage' = "uint64"; '$value' = "0" }
                        streamingBox = [ordered]@{
                            '$type' = "Box"
                            Max = [ordered]@{ '$type' = "Vector4"; W = 1.0; X = -1350.0; Y = 1310.0; Z = 150.0 }
                            Min = [ordered]@{ '$type' = "Vector4"; W = 1.0; X = -1420.0; Y = 1240.0; Z = 100.0 }
                        }
                        variants = @()
                    }
                )
            }
            EmbeddedFiles = @()
        }
    }

    $inH10DeskSectorJson = Join-Path $InDir "edgerunners2076_h10_desk.streamingsector.json"
    $inH10DeskBlockJson = Join-Path $InDir "edgerunners2076_h10_desk.streamingblock.json"
    [System.IO.File]::WriteAllText($inH10DeskSectorJson, ($h10DeskSectorJson | ConvertTo-Json -Depth 25), (New-Object System.Text.UTF8Encoding($false)))
    [System.IO.File]::WriteAllText($inH10DeskBlockJson, ($h10DeskBlockJson | ConvertTo-Json -Depth 25), (New-Object System.Text.UTF8Encoding($false)))

    # 2D. Synthesize gameItemObject edgerunners_ozob_sandwich_big.ent (cloned from half-sandwich item template + mq025 sandwich1..3 triple-decker meshes, isEnabled=1)
    $bigSandwichEntDepot = "edgerunners2076\world\edgerunners_ozob_sandwich_big.ent"
    $halfSandwichEntPath = "base\items\interactive\food\int_food_001__mixed_fast_food_c_sandwich_half.ent"
    $gameNightCityArchive = "C:\Program Files (x86)\Steam\steamapps\common\Cyberpunk 2077\archive\pc\content\basegame_3_nightcity.archive"
    $gameDataArchive = "C:\Program Files (x86)\Steam\steamapps\common\Cyberpunk 2077\archive\pc\content\basegame_4_gamedata.archive"
    if (-not (Test-Path -LiteralPath $gameNightCityArchive) -or -not (Test-Path -LiteralPath $gameDataArchive)) {
        throw "Missing basegame_3_nightcity.archive or basegame_4_gamedata.archive."
    }
    $entExtractDir = Join-Path $WorkDir "ent_extract"
    New-Item -ItemType Directory -Path $entExtractDir -Force | Out-Null
    Invoke-Wkit -Arguments @("unbundle", $gameNightCityArchive, "-r", "mq025_ozob_sandwich\.ent$", "-o", $entExtractDir) | Out-Null
    Invoke-Wkit -Arguments @("unbundle", $gameDataArchive, "-r", "int_food_001__mixed_fast_food_c_sandwich_half\.ent$", "-o", $entExtractDir) | Out-Null
    $srcSandwichEnt = Join-Path $entExtractDir $sandwichEntPath
    $srcHalfEnt = Join-Path $entExtractDir $halfSandwichEntPath
    if (-not (Test-Path -LiteralPath $srcSandwichEnt) -or -not (Test-Path -LiteralPath $srcHalfEnt)) {
        throw "Failed to extract mq025_ozob_sandwich.ent or int_food_001__mixed_fast_food_c_sandwich_half.ent."
    }
    Invoke-Wkit -Arguments @("convert", "serialize", $srcSandwichEnt, "-o", $InDir) | Out-Null
    Invoke-Wkit -Arguments @("convert", "serialize", $srcHalfEnt, "-o", $InDir) | Out-Null
    $bigSandwichEntJsonPath = Join-Path $InDir "edgerunners_ozob_sandwich_big.ent.json"
    $mqObj = Get-Content -LiteralPath (Join-Path $InDir "mq025_ozob_sandwich.ent.json") -Raw -Encoding UTF8 | ConvertFrom-Json
    $bigObj = Get-Content -LiteralPath (Join-Path $InDir "int_food_001__mixed_fast_food_c_sandwich_half.ent.json") -Raw -Encoding UTF8 | ConvertFrom-Json
    $bigRc = $bigObj.Data.RootChunk
    $bigRc.appearances = @()
    if ($null -ne $bigRc.PSObject.Properties["defaultAppearance"] -and $null -ne $bigRc.defaultAppearance) {
        $bigRc.defaultAppearance.'$value' = "default"
    }

    $bigComps = New-Object System.Collections.ArrayList
    foreach ($c in @($bigRc.components)) { [void]$bigComps.Add($c) }
    $bigChunks = New-Object System.Collections.ArrayList
    foreach ($ch in @($bigRc.compiledData.Data.Chunks)) { [void]$bigChunks.Add($ch) }
    $bigDeps = New-Object System.Collections.ArrayList
    $seenDepPaths = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
    if ($null -ne $bigRc.PSObject.Properties["resolvedDependencies"] -and $null -ne $bigRc.resolvedDependencies) {
        foreach ($d in @($bigRc.resolvedDependencies)) {
            [void]$bigDeps.Add($d)
            if ($null -ne $d -and $null -ne $d.PSObject.Properties["DepotPath"] -and $null -ne $d.DepotPath) {
                $seenDepPaths.Add([string]$d.DepotPath.'$value') | Out-Null
            }
        }
    }

    $addedCompCount = 0
    foreach ($mc in @($mqObj.Data.RootChunk.components)) {
        if ($null -ne $mc.PSObject.Properties["name"] -and [string]$mc.name.'$value' -in @("sandwich1", "sandwich2", "sandwich3")) {
            $clone = ($mc | ConvertTo-Json -Depth 100 | ConvertFrom-Json)
            $clone.isEnabled = 1
            $clone.parentTransform = $null
            [void]$bigComps.Add($clone)
            $addedCompCount++
            if ($null -ne $clone.PSObject.Properties["mesh"] -and $null -ne $clone.mesh -and $null -ne $clone.mesh.DepotPath) {
                $mPath = [string]$clone.mesh.DepotPath.'$value'
                if (-not [string]::IsNullOrWhiteSpace($mPath) -and $seenDepPaths.Add($mPath)) {
                    [void]$bigDeps.Add([ordered]@{
                        DepotPath = [ordered]@{ '$type' = "ResourcePath"; '$storage' = "string"; '$value' = $mPath }
                        Flags = "Default"
                    })
                }
            }
        }
    }
    $addedChunkCount = 0
    foreach ($mch in @($mqObj.Data.RootChunk.compiledData.Data.Chunks)) {
        if ($null -ne $mch.PSObject.Properties["name"] -and [string]$mch.name.'$value' -in @("sandwich1", "sandwich2", "sandwich3")) {
            $cloneCh = ($mch | ConvertTo-Json -Depth 100 | ConvertFrom-Json)
            $cloneCh.isEnabled = 1
            $cloneCh.parentTransform = $null
            [void]$bigChunks.Add($cloneCh)
            $addedChunkCount++
        }
    }
    if ($addedCompCount -ne 3 -or $addedChunkCount -ne 3) {
        throw "Expected 3 sandwich1..3 components & 3 chunks for edgerunners_ozob_sandwich_big.ent, got ($addedCompCount, $addedChunkCount)."
    }
    $bigRc.components = $bigComps
    $bigRc.compiledData.Data.Chunks = $bigChunks
    $bigRc.resolvedDependencies = $bigDeps
    [System.IO.File]::WriteAllText($bigSandwichEntJsonPath, ($bigObj | ConvertTo-Json -Depth 100), (New-Object System.Text.UTF8Encoding($false)))

    # 2F. Emit Steve Post-q204 Stairs workspots (edgerunners2076_steve_stairs.streamingsector/.streamingblock)
    $steveSectorDepot = "edgerunners2076\world\edgerunners2076_steve_stairs.streamingsector"
    $steveBlockDepot = "edgerunners2076\world\edgerunners2076_steve_stairs.streamingblock"
    $steveCryNodeRef = '$/03_night_city/c_pacifica/wwd/#edgerunners_steve_stairs_cry'
    $steveGuitarNodeRef = '$/03_night_city/c_pacifica/wwd/#edgerunners_steve_stairs_guitar'
    $steveCryWorkspot = "base\workspots\common\stairs\generic__sit_stairs__cry__01.workspot"
    $steveGuitarWorkspot = "base\workspots\common\chair\generic__sit_chair_lean_front_guitar__play__01.workspot"
    $steveCryHash = [EdgerunnersFnv1a64]::Compute($steveCryNodeRef)
    $steveGuitarHash = [EdgerunnersFnv1a64]::Compute($steveGuitarNodeRef)

    $steveCryNodeData = [ordered]@{
        '$type' = "worldCompiledNodeInstanceSetupInfo"
        dataGroup = "Base"
        externalInplaceResourceHash = [ordered]@{ DepotPath = [ordered]@{ '$type' = "ResourcePath"; '$storage' = "uint64"; '$value' = "0" }; Flags = "Default" }
        globalNodeId = [ordered]@{ '$type' = "worldGlobalNodeID"; hash = $steveCryHash }
        instanceIndex = 4294967295
        nodeFlags = "FLAG_AllowForceStreamIn"
        nodeIdx = "0"
        patchedNode = [ordered]@{ '$type' = "NodeRef"; '$storage' = "uint64"; '$value' = "0" }
        preboostStreamingRefPoint = [ordered]@{ '$type' = "Vector3"; X = -2460.0095; Y = -2445.2481; Z = 16.7861 }
        proxyMeshId = [ordered]@{ '$type' = "worldGlobalNodeID"; hash = "0" }
        scale = [ordered]@{ '$type' = "Vector3"; X = 1.0; Y = 1.0; Z = 1.0 }
        secondaryRefPointDistance = 0.0
        secondaryRefPointPosition = [ordered]@{ '$type' = "Vector3"; X = -2460.0095; Y = -2445.2481; Z = 16.7861 }
        streamingDistance = 80.0
        streamingPriority = "1"
        streamingRefPoint = [ordered]@{ '$type' = "Vector3"; X = -2460.0095; Y = -2445.2481; Z = 16.7861 }
        todvisMask = "0"
        transform = [ordered]@{
            '$type' = "Transform"
            orientation = [ordered]@{ '$type' = "Quaternion"; i = 0.0; j = 0.0; k = -0.49998; r = 0.86604 }
            position = [ordered]@{ '$type' = "Vector4"; W = 0.0; X = -2460.0095; Y = -2445.2481; Z = 16.7861 }
        }
    }
    $steveGuitarNodeData = [ordered]@{
        '$type' = "worldCompiledNodeInstanceSetupInfo"
        dataGroup = "Base"
        externalInplaceResourceHash = [ordered]@{ DepotPath = [ordered]@{ '$type' = "ResourcePath"; '$storage' = "uint64"; '$value' = "0" }; Flags = "Default" }
        globalNodeId = [ordered]@{ '$type' = "worldGlobalNodeID"; hash = $steveGuitarHash }
        instanceIndex = 4294967295
        nodeFlags = "FLAG_AllowForceStreamIn"
        nodeIdx = "1"
        patchedNode = [ordered]@{ '$type' = "NodeRef"; '$storage' = "uint64"; '$value' = "0" }
        preboostStreamingRefPoint = [ordered]@{ '$type' = "Vector3"; X = -2460.0095; Y = -2445.2481; Z = 17.1661 }
        proxyMeshId = [ordered]@{ '$type' = "worldGlobalNodeID"; hash = "0" }
        scale = [ordered]@{ '$type' = "Vector3"; X = 1.0; Y = 1.0; Z = 1.0 }
        secondaryRefPointDistance = 0.0
        secondaryRefPointPosition = [ordered]@{ '$type' = "Vector3"; X = -2460.0095; Y = -2445.2481; Z = 17.1661 }
        streamingDistance = 80.0
        streamingPriority = "1"
        streamingRefPoint = [ordered]@{ '$type' = "Vector3"; X = -2460.0095; Y = -2445.2481; Z = 17.1661 }
        todvisMask = "0"
        transform = [ordered]@{
            '$type' = "Transform"
            orientation = [ordered]@{ '$type' = "Quaternion"; i = 0.0; j = 0.0; k = -0.49998; r = 0.86604 }
            position = [ordered]@{ '$type' = "Vector4"; W = 0.0; X = -2460.0095; Y = -2445.2481; Z = 17.1661 }
        }
    }
    $steveSectorJson = [ordered]@{
        Header = [ordered]@{ WKitJsonVersion = "0.0.9"; GameVersion = 2500; DataType = "CR2W" }
        Data = [ordered]@{
            Version = 195; BuildVersion = 0
            RootChunk = [ordered]@{
                '$type' = "worldStreamingSector"
                category = "Exterior"
                cookingPlatform = "PLATFORM_PC"
                externInplaceResource = [ordered]@{ DepotPath = [ordered]@{ '$type' = "ResourcePath"; '$storage' = "uint64"; '$value' = "0" }; Flags = "Default" }
                level = 0
                localInplaceResource = @()
                nodeData = [ordered]@{
                    BufferId = "0"; Flags = 7471104
                    Type = "WolvenKit.RED4.Archive.Buffer.worldNodeDataBuffer, WolvenKit.RED4, Version=10.0.0.0, Culture=neutral, PublicKeyToken=null"
                    Data = @($steveCryNodeData, $steveGuitarNodeData)
                }
                nodeRefs = @(
                    [ordered]@{ '$type' = "NodeRef"; '$storage' = "string"; '$value' = $steveCryNodeRef },
                    [ordered]@{ '$type' = "NodeRef"; '$storage' = "string"; '$value' = $steveGuitarNodeRef }
                )
                nodes = @(
                    [ordered]@{
                        HandleId = "0"
                        Data = [ordered]@{
                            '$type' = "worldAISpotNode"
                            crowdBlacklist = [ordered]@{ '$type' = "redTagList"; tags = @() }
                            crowdWhitelist = [ordered]@{ '$type' = "redTagList"; tags = @() }
                            debugName = [ordered]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "edgerunners_steve_stairs_cry" }
                            disableBumps = 0; isHostOnly = 0; isVisibleInGame = 1; isWorkspotInfinite = 1; isWorkspotStatic = 0
                            lookAtTarget = [ordered]@{ '$type' = "NodeRef"; '$storage' = "uint64"; '$value' = "0" }
                            markings = @(); proxyScale = $null; sourcePrefabHash = "0"
                            spot = [ordered]@{
                                HandleId = "1"
                                Data = [ordered]@{
                                    '$type' = "AIActionSpot"; ActorBodytypeE3 = "Undefined"
                                    clippingSpaceOrientation = 180; clippingSpaceRange = 120; enabledWhenMasterOccupied = 0
                                    masterNodeRef = [ordered]@{ '$type' = "NodeRef"; '$storage' = "uint64"; '$value' = "0" }
                                    resource = [ordered]@{ DepotPath = [ordered]@{ '$type' = "ResourcePath"; '$storage' = "string"; '$value' = $steveCryWorkspot }; Flags = "Soft" }
                                    snapToGround = 0; useClippingSpace = 0
                                }
                            }
                            useCrowdBlacklist = 0; useCrowdWhitelist = 0
                        }
                    },
                    [ordered]@{
                        HandleId = "2"
                        Data = [ordered]@{
                            '$type' = "worldAISpotNode"
                            crowdBlacklist = [ordered]@{ '$type' = "redTagList"; tags = @() }
                            crowdWhitelist = [ordered]@{ '$type' = "redTagList"; tags = @() }
                            debugName = [ordered]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "edgerunners_steve_stairs_guitar" }
                            disableBumps = 0; isHostOnly = 0; isVisibleInGame = 1; isWorkspotInfinite = 1; isWorkspotStatic = 0
                            lookAtTarget = [ordered]@{ '$type' = "NodeRef"; '$storage' = "uint64"; '$value' = "0" }
                            markings = @(); proxyScale = $null; sourcePrefabHash = "0"
                            spot = [ordered]@{
                                HandleId = "3"
                                Data = [ordered]@{
                                    '$type' = "AIActionSpot"; ActorBodytypeE3 = "Undefined"
                                    clippingSpaceOrientation = 180; clippingSpaceRange = 120; enabledWhenMasterOccupied = 0
                                    masterNodeRef = [ordered]@{ '$type' = "NodeRef"; '$storage' = "uint64"; '$value' = "0" }
                                    resource = [ordered]@{ DepotPath = [ordered]@{ '$type' = "ResourcePath"; '$storage' = "string"; '$value' = $steveGuitarWorkspot }; Flags = "Soft" }
                                    snapToGround = 0; useClippingSpace = 0
                                }
                            }
                            useCrowdBlacklist = 0; useCrowdWhitelist = 0
                        }
                    }
                )
                persistentNodeIndex = 0
                persistentNodes = @($steveCryNodeData, $steveGuitarNodeData)
                variantIndices = @(0)
                variantNodes = @()
                version = 68
            }
            EmbeddedFiles = @()
        }
    }
    $steveBlockJson = [ordered]@{
        Header = [ordered]@{ WKitJsonVersion = "0.0.9"; GameVersion = 2500; DataType = "CR2W" }
        Data = [ordered]@{
            Version = 195; BuildVersion = 0
            RootChunk = [ordered]@{
                '$type' = "worldStreamingBlock"
                cookingPlatform = "PLATFORM_PC"
                descriptors = @(
                    [ordered]@{
                        '$type' = "worldStreamingSectorDescriptor"
                        blockIndex = [ordered]@{ '$type' = "worldStreamingBlockIndex"; oup = "Base"; rldGridCell = 8491884 }
                        category = "Exterior"
                        data = [ordered]@{ DepotPath = [ordered]@{ '$type' = "ResourcePath"; '$storage' = "string"; '$value' = $steveSectorDepot }; Flags = "Soft" }
                        level = 0; numNodeRanges = 1
                        questPrefabNodeRef = [ordered]@{ '$type' = "NodeRef"; '$storage' = "uint64"; '$value' = "0" }
                        streamingBox = [ordered]@{
                            '$type' = "Box"
                            Max = [ordered]@{ '$type' = "Vector4"; W = 1.0; X = -2410.0; Y = -2400.0; Z = 35.0 }
                            Min = [ordered]@{ '$type' = "Vector4"; W = 1.0; X = -2510.0; Y = -2500.0; Z = 5.0 }
                        }
                        variants = @()
                    }
                )
            }
            EmbeddedFiles = @()
        }
    }
    $inSteveSectorJson = Join-Path $InDir "edgerunners2076_steve_stairs.streamingsector.json"
    $inSteveBlockJson = Join-Path $InDir "edgerunners2076_steve_stairs.streamingblock.json"
    [System.IO.File]::WriteAllText($inSteveSectorJson, ($steveSectorJson | ConvertTo-Json -Depth 25), (New-Object System.Text.UTF8Encoding($false)))
    [System.IO.File]::WriteAllText($inSteveBlockJson, ($steveBlockJson | ConvertTo-Json -Depth 25), (New-Object System.Text.UTF8Encoding($false)))

    # 2G. Emit fifth ArchiveXL Exterior streamingsector + streamingblock for Corpo Plaza Trauma Team AV (parked underground at Z=-45m)
    $traumaAvSectorDepot = "edgerunners2076\world\edgerunners2076_corpo_trauma_av.streamingsector"
    $traumaAvBlockDepot = "edgerunners2076\world\edgerunners2076_corpo_trauma_av.streamingblock"
    $traumaAvEntPath = "base\vehicles\special\av_zetatech_atlus_basic_02.ent"
    $traumaAvAppName = "zetatech_atlus_trama_team"
    $traumaAvNodeRef = '$/03_night_city/c_city_center/corpo_plaza/#edgerunners_trauma_av'
    $traumaAvGlobalHash = [EdgerunnersFnv1a64]::Compute($traumaAvNodeRef)

    $traumaAvNodeDataEntry = [ordered]@{
        '$type' = "worldCompiledNodeInstanceSetupInfo"
        dataGroup = "Base"
        externalInplaceResourceHash = [ordered]@{
            DepotPath = [ordered]@{ '$type' = "ResourcePath"; '$storage' = "uint64"; '$value' = "0" }
            Flags = "Default"
        }
        globalNodeId = [ordered]@{ '$type' = "worldGlobalNodeID"; hash = $traumaAvGlobalHash }
        instanceIndex = 4294967295
        nodeFlags = "FLAG_AllowForceStreamIn"
        nodeIdx = "0"
        patchedNode = [ordered]@{ '$type' = "NodeRef"; '$storage' = "uint64"; '$value' = "0" }
        preboostStreamingRefPoint = [ordered]@{ '$type' = "Vector3"; X = -1532.0; Y = 232.0; Z = -45.0 }
        proxyMeshId = [ordered]@{ '$type' = "worldGlobalNodeID"; hash = "0" }
        scale = [ordered]@{ '$type' = "Vector3"; X = 1.0; Y = 1.0; Z = 1.0 }
        secondaryRefPointDistance = 0.0
        secondaryRefPointPosition = [ordered]@{ '$type' = "Vector3"; X = -1532.0; Y = 232.0; Z = -45.0 }
        streamingDistance = 260.0
        streamingPriority = "1"
        streamingRefPoint = [ordered]@{ '$type' = "Vector3"; X = -1532.0; Y = 232.0; Z = -45.0 }
        todvisMask = "0"
        transform = [ordered]@{
            '$type' = "Transform"
            orientation = [ordered]@{ '$type' = "Quaternion"; i = 0.0; j = 0.0; k = 0.0; r = 1.0 }
            position = [ordered]@{ '$type' = "Vector4"; W = 0.0; X = -1532.0; Y = 232.0; Z = -45.0 }
        }
    }

    $traumaAvSectorJson = [ordered]@{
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
                    Data = @($traumaAvNodeDataEntry)
                }
                nodeRefs = @(
                    [ordered]@{ '$type' = "NodeRef"; '$storage' = "string"; '$value' = $traumaAvNodeRef }
                )
                nodes = @(
                    [ordered]@{
                        HandleId = "0"
                        Data = [ordered]@{
                            '$type' = "worldPopulationSpawnerNode"
                            alwaysSpawned = "true_"
                            appearanceName = [ordered]@{ '$type' = "CName"; '$storage' = "string"; '$value' = $traumaAvAppName }
                            debugName = [ordered]@{ '$type' = "CName"; '$storage' = "string"; '$value' = "edgerunners_trauma_av" }
                            isVehicle = 1
                            isVisibleInGame = 1
                            objectRecordId = [ordered]@{ '$type' = "TweakDBID"; '$storage' = "string"; '$value' = "Vehicle.Edgerunners2076_TraumaAV" }
                            prefetchAppearance = 1
                            sourcePrefabHash = "0"
                            spawnInView = "default__true_"
                            spawnOnStart = 1
                        }
                    }
                )
                persistentNodeIndex = 0
                persistentNodes = @($traumaAvNodeDataEntry)
                variantIndices = @(0)
                variantNodes = @()
                version = 68
            }
            EmbeddedFiles = @()
        }
    }

    $traumaAvBlockJson = [ordered]@{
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
                        blockIndex = [ordered]@{ '$type' = "worldStreamingBlockIndex"; oup = "Base"; rldGridCell = 8491885 }
                        category = "Exterior"
                        data = [ordered]@{
                            DepotPath = [ordered]@{ '$type' = "ResourcePath"; '$storage' = "string"; '$value' = $traumaAvSectorDepot }
                            Flags = "Soft"
                        }
                        level = 0
                        numNodeRanges = 1
                        questPrefabNodeRef = [ordered]@{ '$type' = "NodeRef"; '$storage' = "uint64"; '$value' = "0" }
                        streamingBox = [ordered]@{
                            '$type' = "Box"
                            Max = [ordered]@{ '$type' = "Vector4"; W = 1.0; X = -1320.0; Y = 420.0; Z = 220.0 }
                            Min = [ordered]@{ '$type' = "Vector4"; W = 1.0; X = -1720.0; Y = 40.0; Z = -90.0 }
                        }
                        variants = @()
                    }
                )
            }
            EmbeddedFiles = @()
        }
    }

    $inTraumaAvSectorJson = Join-Path $InDir "edgerunners2076_corpo_trauma_av.streamingsector.json"
    $inTraumaAvBlockJson = Join-Path $InDir "edgerunners2076_corpo_trauma_av.streamingblock.json"
    [System.IO.File]::WriteAllText($inTraumaAvSectorJson, ($traumaAvSectorJson | ConvertTo-Json -Depth 25), (New-Object System.Text.UTF8Encoding($false)))
    [System.IO.File]::WriteAllText($inTraumaAvBlockJson, ($traumaAvBlockJson | ConvertTo-Json -Depth 25), (New-Object System.Text.UTF8Encoding($false)))

    # 2G. Emit ArchiveXL Entity Factory CSV (Ozob half-eaten sandwich + Steve guitars)
    $propsCsvDepot = "edgerunners2076\factories\edgerunners2076_props.csv"
    $StageFactoriesDir = Join-Path $StageRoot "edgerunners2076\factories"
    New-Item -ItemType Directory -Path $StageFactoriesDir -Force | Out-Null
    $propsCsvJson = [ordered]@{
        Header = [ordered]@{ WKitJsonVersion = "0.0.9"; GameVersion = 2500; DataType = "CR2W" }
        Data = [ordered]@{
            Version = 195; BuildVersion = 0
            RootChunk = [ordered]@{
                '$type' = "C2dArray"
                compiledData = @(
                    @("edgerunners_ozob_sandwich_half", "base\items\interactive\food\int_food_001__mixed_fast_food_c_sandwich_half.ent", "true"),
                    @("edgerunners_ozob_sandwich_big", "edgerunners2076\world\edgerunners_ozob_sandwich_big.ent", "true"),
                    @("edgerunners_steve_guitar_deluze", "base\quest\main_quests\epilogue\q204\entities\q204_guitar_01.ent", "true"),
                    @("edgerunners_steve_guitar_tensor", "base\quest\main_quests\epilogue\q204\entities\q204_guitar_02.ent", "true")
                )
                compiledHeaders = @("name", "path", "preload")
                cookingPlatform = "PLATFORM_PC"
            }
            EmbeddedFiles = @()
        }
    }
    $inPropsCsvJson = Join-Path $InDir "edgerunners2076_props.csv.json"
    [System.IO.File]::WriteAllText($inPropsCsvJson, ($propsCsvJson | ConvertTo-Json -Depth 15), (New-Object System.Text.UTF8Encoding($false)))

    Write-Host "[2/4] Cooking CR2W journal + Afterlife, Sunset Motel & H10 Desk streamingsector/streamingblock via WolvenKit CLI..."
    $deserOut1 = Invoke-Wkit -Arguments @("convert", "deserialize", $inJournalJson, "-o", $StageJournalDir)
    if ($deserOut1 -match "\[\s*\d+:\s*Error") { throw "WolvenKit CLI journal deserialize error:`n$deserOut1" }

    $deserOut2 = Invoke-Wkit -Arguments @("convert", "deserialize", $inSectorJson, "-o", $StageWorldDir)
    if ($deserOut2 -match "\[\s*\d+:\s*Error") { throw "WolvenKit CLI streamingsector deserialize error:`n$deserOut2" }

    $deserOut3 = Invoke-Wkit -Arguments @("convert", "deserialize", $inBlockJson, "-o", $StageWorldDir)
    if ($deserOut3 -match "\[\s*\d+:\s*Error") { throw "WolvenKit CLI streamingblock deserialize error:`n$deserOut3" }

    $deserOut4 = Invoke-Wkit -Arguments @("convert", "deserialize", $inMotelSectorJson, "-o", $StageWorldDir)
    if ($deserOut4 -match "\[\s*\d+:\s*Error") { throw "WolvenKit CLI Sunset Motel streamingsector deserialize error:`n$deserOut4" }

    $deserOut5 = Invoke-Wkit -Arguments @("convert", "deserialize", $inMotelBlockJson, "-o", $StageWorldDir)
    if ($deserOut5 -match "\[\s*\d+:\s*Error") { throw "WolvenKit CLI Sunset Motel streamingblock deserialize error:`n$deserOut5" }

    $deserOut6 = Invoke-Wkit -Arguments @("convert", "deserialize", $inH10DeskSectorJson, "-o", $StageWorldDir)
    if ($deserOut6 -match "\[\s*\d+:\s*Error") { throw "WolvenKit CLI H10 Desk streamingsector deserialize error:`n$deserOut6" }

    $deserOut7 = Invoke-Wkit -Arguments @("convert", "deserialize", $inH10DeskBlockJson, "-o", $StageWorldDir)
    if ($deserOut7 -match "\[\s*\d+:\s*Error") { throw "WolvenKit CLI H10 Desk streamingblock deserialize error:`n$deserOut7" }

    $deserOut8 = Invoke-Wkit -Arguments @("convert", "deserialize", $bigSandwichEntJsonPath, "-o", $StageWorldDir)
    if ($deserOut8 -match "\[\s*\d+:\s*Error") { throw "WolvenKit CLI big sandwich .ent deserialize error:`n$deserOut8" }

    $deserOut11 = Invoke-Wkit -Arguments @("convert", "deserialize", $inSteveSectorJson, "-o", $StageWorldDir)
    if ($deserOut11 -match "\[\s*\d+:\s*Error") { throw "WolvenKit CLI Steve stairs streamingsector deserialize error:`n$deserOut11" }

    $deserOut12 = Invoke-Wkit -Arguments @("convert", "deserialize", $inSteveBlockJson, "-o", $StageWorldDir)
    if ($deserOut12 -match "\[\s*\d+:\s*Error") { throw "WolvenKit CLI Steve stairs streamingblock deserialize error:`n$deserOut12" }

    $deserOut14 = Invoke-Wkit -Arguments @("convert", "deserialize", $inTraumaAvSectorJson, "-o", $StageWorldDir)
    if ($deserOut14 -match "\[\s*\d+:\s*Error") { throw "WolvenKit CLI Corpo Trauma AV streamingsector deserialize error:`n$deserOut14" }

    $deserOut15 = Invoke-Wkit -Arguments @("convert", "deserialize", $inTraumaAvBlockJson, "-o", $StageWorldDir)
    if ($deserOut15 -match "\[\s*\d+:\s*Error") { throw "WolvenKit CLI Corpo Trauma AV streamingblock deserialize error:`n$deserOut15" }

    $deserOut13 = Invoke-Wkit -Arguments @("convert", "deserialize", $inPropsCsvJson, "-o", $StageFactoriesDir)
    if ($deserOut13 -match "\[\s*\d+:\s*Error") { throw "WolvenKit CLI props factory .csv deserialize error:`n$deserOut13" }

    $cookedJournal = Join-Path $StageJournalDir "edgerunners2076.journal"
    $cookedSector = Join-Path $StageWorldDir "edgerunners2076_afterlife.streamingsector"
    $cookedBlock = Join-Path $StageWorldDir "edgerunners2076_afterlife.streamingblock"
    $cookedMotelSector = Join-Path $StageWorldDir "edgerunners2076_sunset_motel.streamingsector"
    $cookedMotelBlock = Join-Path $StageWorldDir "edgerunners2076_sunset_motel.streamingblock"
    $cookedH10DeskSector = Join-Path $StageWorldDir "edgerunners2076_h10_desk.streamingsector"
    $cookedH10DeskBlock = Join-Path $StageWorldDir "edgerunners2076_h10_desk.streamingblock"
    $cookedBigSandwichEnt = Join-Path $StageWorldDir "edgerunners_ozob_sandwich_big.ent"
    $cookedSteveSector = Join-Path $StageWorldDir "edgerunners2076_steve_stairs.streamingsector"
    $cookedSteveBlock = Join-Path $StageWorldDir "edgerunners2076_steve_stairs.streamingblock"
    $cookedTraumaAvSector = Join-Path $StageWorldDir "edgerunners2076_corpo_trauma_av.streamingsector"
    $cookedTraumaAvBlock = Join-Path $StageWorldDir "edgerunners2076_corpo_trauma_av.streamingblock"
    $cookedPropsCsv = Join-Path $StageFactoriesDir "edgerunners2076_props.csv"
    foreach ($p in @($cookedJournal, $cookedSector, $cookedBlock, $cookedMotelSector, $cookedMotelBlock, $cookedH10DeskSector, $cookedH10DeskBlock, $cookedBigSandwichEnt, $cookedSteveSector, $cookedSteveBlock, $cookedTraumaAvSector, $cookedTraumaAvBlock, $cookedPropsCsv)) {
        if (-not (Test-Path -LiteralPath $p)) { throw "Cooked CR2W file missing at '$p'." }
    }
    Write-Host "      Cooked journal ($((Get-Item -LiteralPath $cookedJournal).Length)B), afterlife, sunset_motel, and h10_desk sector ($((Get-Item -LiteralPath $cookedH10DeskSector).Length)B) / block ($((Get-Item -LiteralPath $cookedH10DeskBlock).Length)B)."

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
    foreach ($dep in @($expectedJournalDepot, $sectorDepot, $blockDepot, $motelSectorDepot, $motelBlockDepot, $h10DeskSectorDepot, $h10DeskBlockDepot, $bigSandwichEntDepot, $steveSectorDepot, $steveBlockDepot, $traumaAvSectorDepot, $traumaAvBlockDepot, $propsCsvDepot)) {
        if ($infoOut -notmatch [regex]::Escape($dep)) {
            throw "archiveinfo -l missing expected depot path '$dep':`n$infoOut"
        }
    }

    $xlRaw = Get-Content -LiteralPath $XlManifest -Raw -Encoding UTF8
    foreach ($xlReq in @($expectedJournalDepot, $blockDepot, $motelBlockDepot, $h10DeskBlockDepot, $steveBlockDepot, $traumaAvBlockDepot, $propsCsvDepot)) {
        if ($xlRaw -notmatch [regex]::Escape($xlReq)) {
            throw "edgerunners2076.xl does not reference '$xlReq'."
        }
    }
    if ($xlRaw -match "edgerunners2076_apt_sandwiches") {
        throw "edgerunners2076.xl still references removed edgerunners2076_apt_sandwiches."
    }

    $unbundleDir = Join-Path $VerifyDir "unbundled"
    $rtDir = Join-Path $VerifyDir "roundtrip"
    New-Item -ItemType Directory -Path $unbundleDir, $rtDir -Force | Out-Null
    Invoke-Wkit -Arguments @("unbundle", $OutArchivePath, "-o", $unbundleDir) | Out-Null

    $extractedJournal = Join-Path $unbundleDir $expectedJournalDepot
    $extractedSector = Join-Path $unbundleDir $sectorDepot
    $extractedBlock = Join-Path $unbundleDir $blockDepot
    $extractedMotelSector = Join-Path $unbundleDir $motelSectorDepot
    $extractedMotelBlock = Join-Path $unbundleDir $motelBlockDepot
    $extractedH10DeskSector = Join-Path $unbundleDir $h10DeskSectorDepot
    $extractedH10DeskBlock = Join-Path $unbundleDir $h10DeskBlockDepot
    $extractedBigSandwichEnt = Join-Path $unbundleDir $bigSandwichEntDepot
    $extractedSteveSector = Join-Path $unbundleDir $steveSectorDepot
    $extractedSteveBlock = Join-Path $unbundleDir $steveBlockDepot
    $extractedTraumaAvSector = Join-Path $unbundleDir $traumaAvSectorDepot
    $extractedTraumaAvBlock = Join-Path $unbundleDir $traumaAvBlockDepot
    $extractedPropsCsv = Join-Path $unbundleDir $propsCsvDepot
    Invoke-Wkit -Arguments @("convert", "serialize", $extractedJournal, "-o", $rtDir) | Out-Null
    Invoke-Wkit -Arguments @("convert", "serialize", $extractedSector, "-o", $rtDir) | Out-Null
    Invoke-Wkit -Arguments @("convert", "serialize", $extractedBlock, "-o", $rtDir) | Out-Null
    Invoke-Wkit -Arguments @("convert", "serialize", $extractedMotelSector, "-o", $rtDir) | Out-Null
    Invoke-Wkit -Arguments @("convert", "serialize", $extractedMotelBlock, "-o", $rtDir) | Out-Null
    Invoke-Wkit -Arguments @("convert", "serialize", $extractedH10DeskSector, "-o", $rtDir) | Out-Null
    Invoke-Wkit -Arguments @("convert", "serialize", $extractedH10DeskBlock, "-o", $rtDir) | Out-Null
    Invoke-Wkit -Arguments @("convert", "serialize", $extractedBigSandwichEnt, "-o", $rtDir) | Out-Null
    Invoke-Wkit -Arguments @("convert", "serialize", $extractedSteveSector, "-o", $rtDir) | Out-Null
    Invoke-Wkit -Arguments @("convert", "serialize", $extractedSteveBlock, "-o", $rtDir) | Out-Null
    Invoke-Wkit -Arguments @("convert", "serialize", $extractedTraumaAvSector, "-o", $rtDir) | Out-Null
    Invoke-Wkit -Arguments @("convert", "serialize", $extractedTraumaAvBlock, "-o", $rtDir) | Out-Null
    Invoke-Wkit -Arguments @("convert", "serialize", $extractedPropsCsv, "-o", $rtDir) | Out-Null

    $rtJournalRaw = Get-Content -LiteralPath (Join-Path $rtDir "edgerunners2076.journal.json") -Raw -Encoding UTF8
    if ($rtJournalRaw -match 'LocKey#') {
        throw "Round-trip journal JSON unexpectedly contains 'LocKey#' prefix."
    }
    $rtObj = $rtJournalRaw | ConvertFrom-Json
    $rtRootEntries = @($rtObj.Data.RootChunk.entry.Data.entries)
    $rtQuestsFolder = $rtRootEntries | Where-Object { $_.Data.id -eq "quests" } | Select-Object -First 1
    $rtContactsFolder = $rtRootEntries | Where-Object { $_.Data.id -eq "contacts" } | Select-Object -First 1
    if ($null -eq $rtQuestsFolder -or $null -eq $rtContactsFolder) {
        throw "Round-trip journal missing 'quests' or 'contacts' primary folder."
    }
    $rtSideQuestFolder = $rtQuestsFolder.Data.entries | Where-Object { $_.Data.id -eq "side_quest" } | Select-Object -First 1
    $rtMetaFolder = $rtQuestsFolder.Data.entries | Where-Object { $_.Data.id -eq "meta" } | Select-Object -First 1
    if ($null -eq $rtSideQuestFolder -or $null -eq $rtMetaFolder) {
        throw "Round-trip journal 'quests' folder missing 'side_quest' or 'meta' folder."
    }
    $rtQuestEntry = $rtSideQuestFolder.Data.entries | Where-Object { $_.Data.id -eq "edgerunners_2076" } | Select-Object -First 1
    if ($null -eq $rtQuestEntry) {
        throw "Round-trip journal missing 'quests/side_quest/edgerunners_2076'."
    }
    $rtQuest = $rtQuestEntry.Data
    $rtObjectives = @($rtQuest.entries[1].Data.entries)
    if ($rtQuest.id -ne "edgerunners_2076" -or $rtObjectives.Count -ne $srcObjCount) {
        throw "Round-trip journal mismatch (quest='$($rtQuest.id)', objectives=$($rtObjectives.Count) vs $srcObjCount)."
    }
    $rtMetaQuest = $rtMetaFolder.Data.entries | Where-Object { $_.Data.id -eq "02_sickness" } | Select-Object -First 1
    $rtMetaPhase = if ($null -ne $rtMetaQuest) { $rtMetaQuest.Data.entries | Where-Object { $_.Data.id -eq "q115" } | Select-Object -First 1 } else { $null }
    $rtMetaStormObj = if ($null -ne $rtMetaPhase) { $rtMetaPhase.Data.entries | Where-Object { $_.Data.id -eq "02b_storm_arasaka_tower" } | Select-Object -First 1 } else { $null }
    $rtMetaStormPin = if ($null -ne $rtMetaStormObj) { $rtMetaStormObj.Data.entries | Where-Object { $_.Data.id -eq "pin_storm_arasaka_tower" } | Select-Object -First 1 } else { $null }
    if ($null -eq $rtMetaStormObj -or $rtMetaStormObj.Data.optional -ne 1 -or $null -eq $rtMetaStormPin -or $rtMetaStormPin.Data.enableGPS -ne 1) {
        throw "Round-trip journal missing optional objective 'quests/meta/02_sickness/q115/02b_storm_arasaka_tower' or GPS pin."
    }
    if ($rtMetaStormPin.Data.'$type' -ne "gameJournalQuestMultiMapPin") {
        throw "Round-trip '02b_storm_arasaka_tower' GPS mappin type must be 'gameJournalQuestMultiMapPin' (found '$($rtMetaStormPin.Data.'$type')')."
    }
    $rtStormRefs = @($rtMetaStormPin.Data.references)
    if ($rtStormRefs.Count -ne 1 -or [string]$rtStormRefs[0].'$value' -ne "#mq033_the_star") {
        throw "Round-trip '02b_storm_arasaka_tower' GPS mappin references must contain exactly 1 '#mq033_the_star' NodeRef (found count=$($rtStormRefs.Count))."
    }
    $rtStormOff = $rtMetaStormPin.Data.offset
    if ([math]::Abs([double]$rtStormOff.X + 1445.65) -gt 0.25 -or [math]::Abs([double]$rtStormOff.Y - 105.50) -gt 0.25 -or [math]::Abs([double]$rtStormOff.Z - 15.35) -gt 0.25) {
        throw "Round-trip '02b_storm_arasaka_tower' GPS mappin world-coord offset mismatch ($($rtStormOff.X), $($rtStormOff.Y), $($rtStormOff.Z))."
    }
    $rtContact = $rtContactsFolder.Data.entries | Where-Object { $_.Data.id -eq "edgerunners_faraday" } | Select-Object -First 1
    $rtConv = if ($null -ne $rtContact) { $rtContact.Data.entries | Where-Object { $_.Data.id -eq "faraday_blackmail" } | Select-Object -First 1 } else { $null }
    $rtMsg = if ($null -ne $rtConv) { $rtConv.Data.entries | Where-Object { $_.Data.id -eq "msg_faraday_threat" } | Select-Object -First 1 } else { $null }
    $rtGroup = if ($null -ne $rtConv) { $rtConv.Data.entries | Where-Object { $_.Data.id -eq "ch_faraday_reply" } | Select-Object -First 1 } else { $null }
    $rtReplyIds = if ($null -ne $rtGroup) { @($rtGroup.Data.entries | ForEach-Object { $_.Data.id }) } else { @() }
    if ($null -eq $rtMsg -or $rtReplyIds.Count -ne 3 -or ($rtReplyIds -join ',') -ne "reply_think,reply_no_choice,reply_block") {
        throw "Round-trip Faraday SMS contact mismatch (replies='$($rtReplyIds -join ',')')."
    }
    $rtFalcoContact = $rtContactsFolder.Data.entries | Where-Object { $_.Data.id -eq "edgerunners_falco" } | Select-Object -First 1
    $rtFalcoConv = if ($null -ne $rtFalcoContact) { $rtFalcoContact.Data.entries | Where-Object { $_.Data.id -eq "falco_loose_ends" } | Select-Object -First 1 } else { $null }
    $rtFalcoWakeupMsg = if ($null -ne $rtFalcoConv) { $rtFalcoConv.Data.entries | Where-Object { $_.Data.id -eq "msg_falco_vik_wakeup" } | Select-Object -First 1 } else { $null }
    $rtFalcoMsg = if ($null -ne $rtFalcoConv) { $rtFalcoConv.Data.entries | Where-Object { $_.Data.id -eq "msg_falco_david_lost" } | Select-Object -First 1 } else { $null }
    if ($null -eq $rtFalcoWakeupMsg -or $null -eq $rtFalcoMsg) {
        throw "Round-trip Falco SMS contact mismatch (missing 'msg_falco_vik_wakeup' or 'msg_falco_david_lost')."
    }
    $rtKiwiContact = $rtContactsFolder.Data.entries | Where-Object { $_.Data.id -eq "edgerunners_kiwi" } | Select-Object -First 1
    $rtKiwiConv = if ($null -ne $rtKiwiContact) { $rtKiwiContact.Data.entries | Where-Object { $_.Data.id -eq "kiwi_thread" } | Select-Object -First 1 } else { $null }
    $rtKiwiSosMsg = if ($null -ne $rtKiwiConv) { $rtKiwiConv.Data.entries | Where-Object { $_.Data.id -eq "msg_kiwi_gas_sos" } | Select-Object -First 1 } else { $null }
    $rtKiwiSavedMsg = if ($null -ne $rtKiwiConv) { $rtKiwiConv.Data.entries | Where-Object { $_.Data.id -eq "msg_kiwi_saved_thanks" } | Select-Object -First 1 } else { $null }
    $rtKiwiApologyMsg = if ($null -ne $rtKiwiConv) { $rtKiwiConv.Data.entries | Where-Object { $_.Data.id -eq "msg_kiwi_apology_sos" } | Select-Object -First 1 } else { $null }
    $rtKiwiRoom102Charged = if ($null -ne $rtKiwiConv) { $rtKiwiConv.Data.entries | Where-Object { $_.Data.id -eq "msg_kiwi_room102_charged" } | Select-Object -First 1 } else { $null }
    $rtKiwiRoom102Pity = if ($null -ne $rtKiwiConv) { $rtKiwiConv.Data.entries | Where-Object { $_.Data.id -eq "msg_kiwi_room102_pity" } | Select-Object -First 1 } else { $null }
    if ($null -eq $rtKiwiSosMsg -or $null -eq $rtKiwiSavedMsg -or $null -eq $rtKiwiApologyMsg -or $null -eq $rtKiwiRoom102Charged -or $null -eq $rtKiwiRoom102Pity) {
        throw "Round-trip Kiwi SMS contact mismatch (missing 'msg_kiwi_gas_sos', 'msg_kiwi_saved_thanks', 'msg_kiwi_apology_sos', 'msg_kiwi_room102_charged', or 'msg_kiwi_room102_pity')."
    }
    $rtReginaContact = $rtContactsFolder.Data.entries | Where-Object { $_.Data.id -eq "regina_jones" } | Select-Object -First 1
    $rtReginaMaineConv = if ($null -ne $rtReginaContact) { $rtReginaContact.Data.entries | Where-Object { $_.Data.id -eq "edgerunners_maine_psycho" } | Select-Object -First 1 } else { $null }
    $rtReginaMaineBrief = if ($null -ne $rtReginaMaineConv) { $rtReginaMaineConv.Data.entries | Where-Object { $_.Data.id -eq "msg_regina_maine_brief" } | Select-Object -First 1 } else { $null }
    $rtReginaMainePeaceful = if ($null -ne $rtReginaMaineConv) { $rtReginaMaineConv.Data.entries | Where-Object { $_.Data.id -eq "msg_regina_maine_peaceful" } | Select-Object -First 1 } else { $null }
    $rtReginaMaineLethal = if ($null -ne $rtReginaMaineConv) { $rtReginaMaineConv.Data.entries | Where-Object { $_.Data.id -eq "msg_regina_maine_lethal" } | Select-Object -First 1 } else { $null }
    $rtReginaMaineAbandoned = if ($null -ne $rtReginaMaineConv) { $rtReginaMaineConv.Data.entries | Where-Object { $_.Data.id -eq "msg_regina_maine_abandoned" } | Select-Object -First 1 } else { $null }
    $rtReginaLucyConv = if ($null -ne $rtReginaContact) { $rtReginaContact.Data.entries | Where-Object { $_.Data.id -eq "edgerunners_lucy_japantown" } | Select-Object -First 1 } else { $null }
    $rtReginaLucyPin = if ($null -ne $rtReginaLucyConv) { $rtReginaLucyConv.Data.entries | Where-Object { $_.Data.id -eq "msg_regina_lucy_pin" } | Select-Object -First 1 } else { $null }
    $rtReginaLucyCheckin = if ($null -ne $rtReginaLucyConv) { $rtReginaLucyConv.Data.entries | Where-Object { $_.Data.id -eq "msg_regina_lucy_checkin" } | Select-Object -First 1 } else { $null }
    $rtReginaLucyGroup = if ($null -ne $rtReginaLucyConv) { $rtReginaLucyConv.Data.entries | Where-Object { $_.Data.id -eq "ch_regina_lucy_reply" } | Select-Object -First 1 } else { $null }
    $rtReginaLucyReply = if ($null -ne $rtReginaLucyGroup) { $rtReginaLucyGroup.Data.entries | Where-Object { $_.Data.id -eq "reply_regina_lucy_not_psycho" } | Select-Object -First 1 } else { $null }
    $rtReginaLucyClosed = if ($null -ne $rtReginaLucyConv) { $rtReginaLucyConv.Data.entries | Where-Object { $_.Data.id -eq "msg_regina_lucy_closed" } | Select-Object -First 1 } else { $null }
    $rtReginaLucyKilled = if ($null -ne $rtReginaLucyConv) { $rtReginaLucyConv.Data.entries | Where-Object { $_.Data.id -eq "msg_regina_lucy_killed" } | Select-Object -First 1 } else { $null }
    $rtReginaAllFoodsConv = if ($null -ne $rtReginaContact) { $rtReginaContact.Data.entries | Where-Object { $_.Data.id -eq "edgerunners_rebecca_allfoods" } | Select-Object -First 1 } else { $null }
    $rtReginaAfPin = if ($null -ne $rtReginaAllFoodsConv) { $rtReginaAllFoodsConv.Data.entries | Where-Object { $_.Data.id -eq "msg_regina_allfoods_pin" } | Select-Object -First 1 } else { $null }
    $rtReginaAfCheckin = if ($null -ne $rtReginaAllFoodsConv) { $rtReginaAllFoodsConv.Data.entries | Where-Object { $_.Data.id -eq "msg_regina_allfoods_checkin" } | Select-Object -First 1 } else { $null }
    $rtReginaAfGroup = if ($null -ne $rtReginaAllFoodsConv) { $rtReginaAllFoodsConv.Data.entries | Where-Object { $_.Data.id -eq "ch_regina_allfoods_reply" } | Select-Object -First 1 } else { $null }
    $rtReginaAfReply = if ($null -ne $rtReginaAfGroup) { $rtReginaAfGroup.Data.entries | Where-Object { $_.Data.id -eq "reply_regina_rebecca_not_psycho" } | Select-Object -First 1 } else { $null }
    $rtReginaAfClosed = if ($null -ne $rtReginaAllFoodsConv) { $rtReginaAllFoodsConv.Data.entries | Where-Object { $_.Data.id -eq "msg_regina_allfoods_closed" } | Select-Object -First 1 } else { $null }
    $rtReginaAfKilled = if ($null -ne $rtReginaAllFoodsConv) { $rtReginaAllFoodsConv.Data.entries | Where-Object { $_.Data.id -eq "msg_regina_allfoods_killed" } | Select-Object -First 1 } else { $null }
    $rtReginaAfLucyWarn = if ($null -ne $rtReginaAllFoodsConv) { $rtReginaAllFoodsConv.Data.entries | Where-Object { $_.Data.id -eq "msg_regina_allfoods_lucy_warning" } | Select-Object -First 1 } else { $null }
    $rtReginaNcpdConv = if ($null -ne $rtReginaContact) { $rtReginaContact.Data.entries | Where-Object { $_.Data.id -eq "edgerunners_construction_ncpd" } | Select-Object -First 1 } else { $null }
    $rtReginaNcpdAlert = if ($null -ne $rtReginaNcpdConv) { $rtReginaNcpdConv.Data.entries | Where-Object { $_.Data.id -eq "msg_regina_ncpd_alert" } | Select-Object -First 1 } else { $null }
    $rtReginaNcpdAlertNoReb = if ($null -ne $rtReginaNcpdConv) { $rtReginaNcpdConv.Data.entries | Where-Object { $_.Data.id -eq "msg_regina_ncpd_alert_no_rebecca" } | Select-Object -First 1 } else { $null }
    if ($null -eq $rtReginaContact -or $null -eq $rtReginaMaineBrief -or $null -eq $rtReginaMainePeaceful -or $null -eq $rtReginaMaineLethal -or $null -eq $rtReginaMaineAbandoned -or $null -eq $rtReginaLucyPin -or $null -eq $rtReginaLucyCheckin -or $null -eq $rtReginaLucyReply -or $null -eq $rtReginaLucyClosed -or $null -eq $rtReginaLucyKilled -or $null -eq $rtReginaAfPin -or $null -eq $rtReginaAfCheckin -or $null -eq $rtReginaAfReply -or $null -eq $rtReginaAfClosed -or $null -eq $rtReginaAfKilled -or $null -eq $rtReginaAfLucyWarn -or $null -eq $rtReginaNcpdAlert -or $null -eq $rtReginaNcpdAlertNoReb) {
        throw "Round-trip Regina Jones Cyberpsycho/NCPD contact mismatch under 'contacts/regina_jones'."
    }
    $rtPanamContact = $rtContactsFolder.Data.entries | Where-Object { $_.Data.id -eq "panam" } | Select-Object -First 1
    $rtPanamConv = if ($null -ne $rtPanamContact) { $rtPanamContact.Data.entries | Where-Object { $_.Data.id -eq "edgerunners_panam_badlands" } | Select-Object -First 1 } else { $null }
    $rtPanamDrinksMsg = if ($null -ne $rtPanamConv) { $rtPanamConv.Data.entries | Where-Object { $_.Data.id -eq "msg_panam_badlands_drinks" } | Select-Object -First 1 } else { $null }
    if ($null -eq $rtPanamContact -or $null -eq $rtPanamConv -or $null -eq $rtPanamDrinksMsg) {
        throw "Round-trip Panam Badlands drinks SMS mismatch under 'contacts/panam/edgerunners_panam_badlands/msg_panam_badlands_drinks'."
    }
    $rtOzobQuest = $rtSideQuestFolder.Data.entries | Where-Object { $_.Data.id -eq "edgerunners_ozob_hangout" } | Select-Object -First 1
    $rtOzobPhase = if ($null -ne $rtOzobQuest) { $rtOzobQuest.Data.entries | Where-Object { $_.Data.id -eq "phase_hangout" } | Select-Object -First 1 } else { $null }
    $rtOzobObj1 = if ($null -ne $rtOzobPhase) { $rtOzobPhase.Data.entries | Where-Object { $_.Data.id -eq "01_head_to_apartment" } | Select-Object -First 1 } else { $null }
    $rtOzobObj2 = if ($null -ne $rtOzobPhase) { $rtOzobPhase.Data.entries | Where-Object { $_.Data.id -eq "02_hangout_ozob" } | Select-Object -First 1 } else { $null }
    if ($null -eq $rtOzobQuest -or $null -eq $rtOzobObj1 -or $null -eq $rtOzobObj2) {
        throw "Round-trip Ozob hangout quest mismatch under 'quests/side_quest/edgerunners_ozob_hangout'."
    }
    foreach ($ozObj in @($rtOzobObj1, $rtOzobObj2)) {
        $ozPins = @($ozObj.Data.entries)
        if ($ozPins.Count -lt 1 -or $ozPins[0].Data.'$type' -ne "gameJournalQuestMultiMapPin" -or $ozPins[0].Data.enableGPS -ne 1) {
            throw "Round-trip Ozob objective '$($ozObj.Data.id)' missing gameJournalQuestMultiMapPin with enableGPS=1."
        }
        $ozRefs = @($ozPins[0].Data.references)
        if ($ozRefs.Count -ne 1 -or [string]$ozRefs[0].'$value' -ne "#mq033_the_star") {
            throw "Round-trip Ozob objective '$($ozObj.Data.id)' GPS mappin references must contain exactly 1 '#mq033_the_star' NodeRef (found count=$($ozRefs.Count))."
        }
        $ozOff = $ozPins[0].Data.offset
        if ([math]::Abs([double]$ozOff.X) -le 100.0 -and [math]::Abs([double]$ozOff.Y) -le 100.0) {
            throw "Round-trip Ozob objective '$($ozObj.Data.id)' GPS mappin world-coord offset must be non-origin (found ($($ozOff.X), $($ozOff.Y), $($ozOff.Z)))."
        }
    }
    $rtOzobContact = $rtContactsFolder.Data.entries | Where-Object { $_.Data.id -eq "ozob" } | Select-Object -First 1
    $rtOzobConv = if ($null -ne $rtOzobContact) { $rtOzobContact.Data.entries | Where-Object { $_.Data.id -eq "edgerunners_ozob_romance" } | Select-Object -First 1 } else { $null }
    $rtOzobInvite = if ($null -ne $rtOzobConv) { $rtOzobConv.Data.entries | Where-Object { $_.Data.id -eq "msg_ozob_invite" } | Select-Object -First 1 } else { $null }
    $rtOzobGroup = if ($null -ne $rtOzobConv) { $rtOzobConv.Data.entries | Where-Object { $_.Data.id -eq "ch_ozob_invite_reply" } | Select-Object -First 1 } else { $null }
    $rtOzobReplyIds = if ($null -ne $rtOzobGroup) { @($rtOzobGroup.Data.entries | ForEach-Object { $_.Data.id }) } else { @() }
    $rtOzobOnMyWay = if ($null -ne $rtOzobConv) { $rtOzobConv.Data.entries | Where-Object { $_.Data.id -eq "msg_ozob_on_my_way" } | Select-Object -First 1 } else { $null }
    $rtOzobRaincheck = if ($null -ne $rtOzobConv) { $rtOzobConv.Data.entries | Where-Object { $_.Data.id -eq "msg_ozob_raincheck" } | Select-Object -First 1 } else { $null }
    $rtOzobFollowup = if ($null -ne $rtOzobConv) { $rtOzobConv.Data.entries | Where-Object { $_.Data.id -eq "msg_ozob_followup" } | Select-Object -First 1 } else { $null }
    if ($null -eq $rtOzobContact -or $null -eq $rtOzobInvite -or ($rtOzobReplyIds -join ',') -ne "reply_ozob_come_over,reply_ozob_not_now" -or $null -eq $rtOzobOnMyWay -or $null -eq $rtOzobRaincheck -or $null -eq $rtOzobFollowup) {
        throw "Round-trip Ozob romance SMS mismatch under 'contacts/ozob/edgerunners_ozob_romance'."
    }
    $rtOnscreensFolder = $rtRootEntries | Where-Object { $_.Data.id -eq "onscreens" } | Select-Object -First 1
    $rtEmailsFolder = if ($null -ne $rtOnscreensFolder) { $rtOnscreensFolder.Data.entries | Where-Object { $_.Data.id -eq "emails" } | Select-Object -First 1 } else { $null }
    $rtShardGroup = if ($null -ne $rtEmailsFolder) { $rtEmailsFolder.Data.entries | Where-Object { $_.Data.id -eq "edgerunners2076" } | Select-Object -First 1 } else { $null }
    $rtShardDorio = if ($null -ne $rtShardGroup) { $rtShardGroup.Data.entries | Where-Object { $_.Data.id -eq "shard_maine_dorio" } | Select-Object -First 1 } else { $null }
    $rtShardFault = if ($null -ne $rtShardGroup) { $rtShardGroup.Data.entries | Where-Object { $_.Data.id -eq "shard_is_this_my_fault" } | Select-Object -First 1 } else { $null }
    if ($null -eq $rtShardGroup -or $null -eq $rtShardDorio -or $null -eq $rtShardFault) {
        throw "Round-trip readable shards mismatch under 'onscreens/emails/edgerunners2076'."
    }
    $gpsPins = 0
    foreach ($objEntry in $rtObjectives) {
        $pins = @($objEntry.Data.entries)
        if ($pins.Count -lt 1 -or $pins[0].Data.'$type' -ne "gameJournalQuestMultiMapPin" -or $pins[0].Data.enableGPS -ne 1) {
            throw "Round-trip objective '$($objEntry.Data.id)' missing gameJournalQuestMultiMapPin with enableGPS=1."
        }
        $objRefs = @($pins[0].Data.references)
        if ($objRefs.Count -ne 1 -or [string]$objRefs[0].'$value' -ne "#mq033_the_star") {
            throw "Round-trip objective '$($objEntry.Data.id)' GPS mappin references must contain exactly 1 '#mq033_the_star' NodeRef (found count=$($objRefs.Count))."
        }
        $objOff = $pins[0].Data.offset
        if ([math]::Abs([double]$objOff.X) -le 100.0 -and [math]::Abs([double]$objOff.Y) -le 100.0) {
            throw "Round-trip objective '$($objEntry.Data.id)' GPS mappin world-coord offset must be non-origin (found ($($objOff.X), $($objOff.Y), $($objOff.Z)))."
        }
        $gpsPins++
    }

    $rtSectorObj = Get-Content -LiteralPath (Join-Path $rtDir "edgerunners2076_afterlife.streamingsector.json") -Raw -Encoding UTF8 | ConvertFrom-Json
    $rtNode = $rtSectorObj.Data.RootChunk.nodes[0].Data
    $rtRef = $rtSectorObj.Data.RootChunk.nodeRefs[0].'$value'
    $rtWsPath = $rtNode.spot.Data.resource.DepotPath.'$value'
    $rtGlobalHash = $rtSectorObj.Data.RootChunk.nodeData.Data[0].globalNodeId.hash
    $rtPersistentNodes = @($rtSectorObj.Data.RootChunk.persistentNodes)
    $rtPersistentCount = $rtPersistentNodes.Count
    $rtPersistentHash = if ($rtPersistentCount -ge 1) { $rtPersistentNodes[0].globalNodeId.hash } else { "" }
    if ($rtNode.'$type' -ne "worldAISpotNode" -or $rtRef -ne $seatNodeRef -or $rtWsPath -ne $seatWorkspot -or $rtGlobalHash -ne $seatGlobalNodeHash -or $rtPersistentCount -lt 1 -or $rtPersistentHash -ne $seatGlobalNodeHash) {
        throw "Round-trip streamingsector mismatch (type='$($rtNode.'$type')', nodeRef='$rtRef', ws='$rtWsPath', globalHash='$rtGlobalHash', persistentNodes=$rtPersistentCount, persistentHash='$rtPersistentHash', expected='$seatGlobalNodeHash')."
    }

    $rtBlockObj = Get-Content -LiteralPath (Join-Path $rtDir "edgerunners2076_afterlife.streamingblock.json") -Raw -Encoding UTF8 | ConvertFrom-Json
    $rtDesc = $rtBlockObj.Data.RootChunk.descriptors[0]
    if ($rtDesc.data.DepotPath.'$value' -ne $sectorDepot -or $rtDesc.blockIndex.oup -ne "Base" -or $rtDesc.blockIndex.rldGridCell -ne 8425321) {
        throw "Round-trip streamingblock descriptor mismatch (depot='$($rtDesc.data.DepotPath.'$value')', oup='$($rtDesc.blockIndex.oup)', cell='$($rtDesc.blockIndex.rldGridCell)')."
    }

    $rtMotelSectorObj = Get-Content -LiteralPath (Join-Path $rtDir "edgerunners2076_sunset_motel.streamingsector.json") -Raw -Encoding UTF8 | ConvertFrom-Json
    $rtMotelNodes = @($rtMotelSectorObj.Data.RootChunk.nodes)
    $rtMotelRefs = @($rtMotelSectorObj.Data.RootChunk.nodeRefs)
    $rtMotelPers = @($rtMotelSectorObj.Data.RootChunk.persistentNodes)
    $rtMotelVar = @($rtMotelSectorObj.Data.RootChunk.variantNodes)
    if ($rtMotelNodes.Count -ne 2 -or $rtMotelRefs.Count -ne 2 -or $rtMotelPers.Count -ne 2 -or $rtMotelVar.Count -ne 0) {
        throw "Round-trip Sunset Motel streamingsector count mismatch (nodes=$($rtMotelNodes.Count), pers=$($rtMotelPers.Count), var=$($rtMotelVar.Count))."
    }
    $rtMotelNode = $rtMotelNodes[0].Data
    $rtMotelRef = $rtMotelRefs[0].'$value'
    $rtMotelEnt = $rtMotelNode.entityTemplate.DepotPath.'$value'
    $rtMotelHash = $rtMotelSectorObj.Data.RootChunk.nodeData.Data[0].globalNodeId.hash
    if ($rtMotelNode.'$type' -ne "worldEntityNode" -or $rtMotelRef -ne $sandwichNodeRef -or $rtMotelEnt -ne $sandwichEntPath -or $rtMotelHash -ne $sandwichGlobalNodeHash) {
        throw "Round-trip Sunset Motel streamingsector node[0] mismatch."
    }
    if ($rtMotelNodes[1].Data.'$type' -ne "worldAISpotNode" -or $rtMotelRefs[1].'$value' -ne $ozobEatNodeRef -or $rtMotelNodes[1].Data.spot.Data.resource.DepotPath.'$value' -ne $ozobEatWorkspot) {
        throw "Round-trip Sunset Motel streamingsector node[1] (#edgerunners_ozob_eat_ws) mismatch."
    }
    $rtMotelBlockObj = Get-Content -LiteralPath (Join-Path $rtDir "edgerunners2076_sunset_motel.streamingblock.json") -Raw -Encoding UTF8 | ConvertFrom-Json
    $rtMotelDesc = $rtMotelBlockObj.Data.RootChunk.descriptors[0]
    if ($rtMotelDesc.data.DepotPath.'$value' -ne $motelSectorDepot -or $rtMotelDesc.blockIndex.oup -ne "Base" -or $rtMotelDesc.blockIndex.rldGridCell -ne 8425322) {
        throw "Round-trip Sunset Motel streamingblock descriptor mismatch (depot='$($rtMotelDesc.data.DepotPath.'$value')', oup='$($rtMotelDesc.blockIndex.oup)', cell='$($rtMotelDesc.blockIndex.rldGridCell)')."
    }

    $rtH10DeskSectorObj = Get-Content -LiteralPath (Join-Path $rtDir "edgerunners2076_h10_desk.streamingsector.json") -Raw -Encoding UTF8 | ConvertFrom-Json
    $rtH10Nodes = @($rtH10DeskSectorObj.Data.RootChunk.nodes)
    $rtH10Refs = @($rtH10DeskSectorObj.Data.RootChunk.nodeRefs)
    $rtH10PersNodes = @($rtH10DeskSectorObj.Data.RootChunk.persistentNodes)
    $rtH10VarNodes = @($rtH10DeskSectorObj.Data.RootChunk.variantNodes)
    if ($rtH10DeskSectorObj.Data.RootChunk.category -ne "Exterior" -or $rtH10Nodes.Count -ne 2 -or $rtH10Refs.Count -ne 2 -or $rtH10PersNodes.Count -ne 2 -or $rtH10VarNodes.Count -ne 0) {
        throw "Round-trip H10 Desk streamingsector structure mismatch (category='$($rtH10DeskSectorObj.Data.RootChunk.category)', nodes=$($rtH10Nodes.Count), refs=$($rtH10Refs.Count), pers=$($rtH10PersNodes.Count), var=$($rtH10VarNodes.Count))."
    }
    if ($rtH10Refs[0].'$value' -ne $omegaNodeRef -or $rtH10Nodes[0].Data.entityTemplate.DepotPath.'$value' -ne $omegaEntPath -or
        $rtH10Refs[1].'$value' -ne $pseudoNodeRef -or $rtH10Nodes[1].Data.entityTemplate.DepotPath.'$value' -ne $pseudoEntPath) {
        throw "Round-trip H10 Desk streamingsector NodeRef/entityTemplate mismatch."
    }
    $rtH10DeskBlockObj = Get-Content -LiteralPath (Join-Path $rtDir "edgerunners2076_h10_desk.streamingblock.json") -Raw -Encoding UTF8 | ConvertFrom-Json
    $rtH10Desc = $rtH10DeskBlockObj.Data.RootChunk.descriptors[0]
    if ($rtH10Desc.data.DepotPath.'$value' -ne $h10DeskSectorDepot -or $rtH10Desc.category -ne "Exterior" -or $rtH10Desc.blockIndex.oup -ne "Base" -or $rtH10Desc.blockIndex.rldGridCell -ne 8491882) {
        throw "Round-trip H10 Desk streamingblock descriptor mismatch (depot='$($rtH10Desc.data.DepotPath.'$value')', category='$($rtH10Desc.category)', oup='$($rtH10Desc.blockIndex.oup)', cell='$($rtH10Desc.blockIndex.rldGridCell)')."
    }

    # Verify synthesized gameItemObject edgerunners_ozob_sandwich_big.ent has sandwich1..3 isEnabled=1 & appearances=[]
    $rtBigEntObj = Get-Content -LiteralPath (Join-Path $rtDir "edgerunners_ozob_sandwich_big.ent.json") -Raw -Encoding UTF8 | ConvertFrom-Json
    if (@($rtBigEntObj.Data.RootChunk.appearances).Count -ne 0) {
        throw "Round-trip edgerunners_ozob_sandwich_big.ent expected appearances=[] (got $(@($rtBigEntObj.Data.RootChunk.appearances).Count))."
    }
    $rtBigSandComps = @($rtBigEntObj.Data.RootChunk.components | Where-Object { $null -ne $_.PSObject.Properties["name"] -and [string]$_.name.'$value' -in @("sandwich1", "sandwich2", "sandwich3") -and [int]$_.isEnabled -eq 1 })
    $rtBigSandChunks = @($rtBigEntObj.Data.RootChunk.compiledData.Data.Chunks | Where-Object { $null -ne $_.PSObject.Properties["name"] -and [string]$_.name.'$value' -in @("sandwich1", "sandwich2", "sandwich3") -and [int]$_.isEnabled -eq 1 })
    if ($rtBigSandComps.Count -ne 3 -or $rtBigSandChunks.Count -ne 3) {
        throw "Round-trip edgerunners_ozob_sandwich_big.ent missing enabled sandwich1..3 ($($rtBigSandComps.Count)/3 comps, $($rtBigSandChunks.Count)/3 chunks)."
    }

    # Verify Steve stairs streamingsector
    $rtSteveObj = Get-Content -LiteralPath (Join-Path $rtDir "edgerunners2076_steve_stairs.streamingsector.json") -Raw -Encoding UTF8 | ConvertFrom-Json
    $rtSteveNodes = @($rtSteveObj.Data.RootChunk.nodes)
    $rtSteveRefs = @($rtSteveObj.Data.RootChunk.nodeRefs)
    if ($rtSteveNodes.Count -ne 2 -or @($rtSteveObj.Data.RootChunk.persistentNodes).Count -ne 2 -or @($rtSteveObj.Data.RootChunk.variantNodes).Count -ne 0) {
        throw "Round-trip steve_stairs streamingsector count mismatch."
    }
    if ($rtSteveRefs[0].'$value' -ne $steveCryNodeRef -or $rtSteveNodes[0].Data.spot.Data.resource.DepotPath.'$value' -ne $steveCryWorkspot -or
        $rtSteveRefs[1].'$value' -ne $steveGuitarNodeRef -or $rtSteveNodes[1].Data.spot.Data.resource.DepotPath.'$value' -ne $steveGuitarWorkspot) {
        throw "Round-trip steve_stairs streamingsector NodeRef/workspot mismatch."
    }

    # Verify Corpo Plaza Trauma Team AV streamingsector + streamingblock
    $rtTraumaAvSectorObj = Get-Content -LiteralPath (Join-Path $rtDir "edgerunners2076_corpo_trauma_av.streamingsector.json") -Raw -Encoding UTF8 | ConvertFrom-Json
    $rtTraumaAvNodes = @($rtTraumaAvSectorObj.Data.RootChunk.nodes)
    $rtTraumaAvRefs = @($rtTraumaAvSectorObj.Data.RootChunk.nodeRefs)
    $rtTraumaAvPers = @($rtTraumaAvSectorObj.Data.RootChunk.persistentNodes)
    $rtTraumaAvVars = @($rtTraumaAvSectorObj.Data.RootChunk.variantNodes)
    if ($rtTraumaAvSectorObj.Data.RootChunk.category -ne "Exterior" -or $rtTraumaAvNodes.Count -ne 1 -or $rtTraumaAvRefs.Count -ne 1 -or $rtTraumaAvPers.Count -ne 1 -or $rtTraumaAvVars.Count -ne 0) {
        throw "Round-trip corpo_trauma_av streamingsector structure mismatch (nodes=$($rtTraumaAvNodes.Count), pers=$($rtTraumaAvPers.Count), var=$($rtTraumaAvVars.Count))."
    }
    $rtTraumaRecVal = [string]$rtTraumaAvNodes[0].Data.objectRecordId.'$value'
    if ($rtTraumaAvRefs[0].'$value' -ne $traumaAvNodeRef -or [string]$rtTraumaAvNodes[0].Data.'$type' -ne "worldPopulationSpawnerNode" -or [int]$rtTraumaAvNodes[0].Data.isVehicle -ne 1 -or ($rtTraumaRecVal -ne "Vehicle.Edgerunners2076_TraumaAV" -and $rtTraumaRecVal -ne "140691335422") -or [string]$rtTraumaAvNodes[0].Data.appearanceName.'$value' -ne $traumaAvAppName) {
        throw "Round-trip corpo_trauma_av streamingsector NodeRef/worldPopulationSpawnerNode mismatch (type='$($rtTraumaAvNodes[0].Data.'$type')', isVeh='$($rtTraumaAvNodes[0].Data.isVehicle)', rec='$rtTraumaRecVal', app='$($rtTraumaAvNodes[0].Data.appearanceName.'$value')')."
    }
    $rtTraumaAvBlockObj = Get-Content -LiteralPath (Join-Path $rtDir "edgerunners2076_corpo_trauma_av.streamingblock.json") -Raw -Encoding UTF8 | ConvertFrom-Json
    $rtTraumaAvDesc = $rtTraumaAvBlockObj.Data.RootChunk.descriptors[0]
    if ($rtTraumaAvDesc.data.DepotPath.'$value' -ne $traumaAvSectorDepot -or $rtTraumaAvDesc.category -ne "Exterior" -or $rtTraumaAvDesc.blockIndex.oup -ne "Base" -or $rtTraumaAvDesc.blockIndex.rldGridCell -ne 8491885) {
        throw "Round-trip corpo_trauma_av streamingblock descriptor mismatch."
    }

    # Verify entity factory CSV (must match ArchiveXL C2dArray compiledHeaders + cookingPlatform)
    $rtCsvObj = Get-Content -LiteralPath (Join-Path $rtDir "edgerunners2076_props.csv.json") -Raw -Encoding UTF8 | ConvertFrom-Json
    $rtCsvHeaders = @($rtCsvObj.Data.RootChunk.compiledHeaders)
    if ([string]$rtCsvObj.Data.RootChunk.'$type' -ne "C2dArray" -or @($rtCsvObj.Data.RootChunk.compiledData).Count -ne 4 -or $rtCsvHeaders.Count -ne 3 -or $rtCsvHeaders[0] -ne "name" -or $rtCsvHeaders[1] -ne "path" -or $rtCsvHeaders[2] -ne "preload") {
        throw "Round-trip edgerunners2076_props.csv mismatch (compiledHeaders=[$($rtCsvHeaders -join ',')])."
    }

    $archSize = (Get-Item -LiteralPath $OutArchivePath).Length
    Write-Host "SUCCESS: Built & verified '$OutArchivePath' ($archSize bytes, quest='$($rtQuest.id)', $gpsPins static-offset GPS pins, Afterlife seat, Sunset Motel sandwich+eat_ws, H10 Desk pills, Ozob big sandwich item, Steve stairs, props CSV)." -ForegroundColor Green
} finally {
    if (Test-Path -LiteralPath $WorkDir) {
        Remove-Item -LiteralPath $WorkDir -Recurse -Force -ErrorAction SilentlyContinue
    }
    $env:DOTNET_ROOT = $prevDotnetRoot
}
