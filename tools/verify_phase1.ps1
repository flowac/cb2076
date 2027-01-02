param(
    [switch]$RunNegativeCompileTest,
    [switch]$WolvenKitCheck,
    [string]$GameDir = "C:\Program Files (x86)\Steam\steamapps\common\Cyberpunk 2077"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$TempRoot = Join-Path $env:TEMP ("cb2076_verify_{0}_{1}" -f $PID, [guid]::NewGuid().ToString("N").Substring(0, 8))
$Failures = New-Object System.Collections.Generic.List[string]
$Warnings = New-Object System.Collections.Generic.List[string]

function Add-Failure {
    param([string]$Message)
    Write-Host "[FAIL] $Message" -ForegroundColor Red
    $script:Failures.Add($Message) | Out-Null
}

function Add-Warning {
    param([string]$Message)
    Write-Host "[WARN] $Message" -ForegroundColor Yellow
    $script:Warnings.Add($Message) | Out-Null
}

function Write-Pass {
    param([string]$Message)
    Write-Host "[PASS] $Message" -ForegroundColor Green
}

function Write-Skip {
    param([string]$Message)
    Write-Host "[SKIP] $Message" -ForegroundColor Yellow
}

function Get-DirectorySnapshot {
    param([string]$DirPath)
    $snap = @{}
    if (-not (Test-Path -LiteralPath $DirPath)) {
        $snap["__EXISTS__"] = $false
        return $snap
    }
    $snap["__EXISTS__"] = $true
    $files = Get-ChildItem -LiteralPath $DirPath -File -Recurse -ErrorAction Stop | Sort-Object FullName
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try {
        foreach ($f in $files) {
            $fs = [System.IO.File]::Open($f.FullName, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
            try {
                $hashBytes = $sha.ComputeHash($fs)
            } finally {
                $fs.Dispose()
            }
            $hash = ([System.BitConverter]::ToString($hashBytes)).Replace("-", "")
            $snap[$f.FullName] = "$($f.Length)|$($f.LastWriteTimeUtc.Ticks)|$hash"
        }
    } finally {
        $sha.Dispose()
    }
    return $snap
}

function Compare-DirectorySnapshot {
    param(
        [hashtable]$Before,
        [hashtable]$After,
        [string]$Label
    )
    if ($Before.Count -ne $After.Count) {
        Add-Failure "$Label mutated: entry count changed ($($Before.Count) -> $($After.Count))."
        return $false
    }
    foreach ($k in $Before.Keys) {
        if (-not $After.ContainsKey($k)) {
            Add-Failure "$Label mutated: missing key '$k'."
            return $false
        }
        if ($Before[$k] -ne $After[$k]) {
            Add-Failure "$Label mutated: '$k' changed ($($Before[$k]) -> $($After[$k]))."
            return $false
        }
    }
    return $true
}

Write-Host "=== Edgerunners 2076 Phase 1 Verification ==="
Write-Host "RepoRoot: $RepoRoot"
Write-Host "GameDir : $GameDir"

# -----------------------------------------------------------------------------
# Check 0: REDscript 1.0.5 Migration-Popup Pre-Check (Struct `new` / Private Enums)
# -----------------------------------------------------------------------------
Write-Host "`n--- Check 0: REDscript 1.0.5 No-Migration Syntax Check ---"
$StructNewPattern = '\bnew\s+(inkMargin|HDRColor|Vector[234]|EulerAngles|Quaternion|WorldPosition|WorldTransform|MountingSlotId|AIPositionSpec|MappinData|ListChoiceHubData|ListChoiceData|DialogChoiceHubs|SimpleScreenMessage|EntityID|StatsObjectID|ItemID|DelayID|GameTime|SHitStatusEffect|SItemStack|NodeRef)\s*\('
$IndoorTeleportFuncPattern = '(?i)(Clinic|Indoor|Apartment|Apt|Room|Lucy|Afterlife)'
$IndoorProbeFuncPattern = '(?i)(Apt|Apartment|Indoor|Clinic|Room|Afterlife)'
$UnsafeGetGameClassPattern = '^(MenuScenario_|CreditsGameController$|inkHUDGameController$|QuestTracker)'
$MigrationHits = New-Object System.Collections.Generic.List[string]
$IndoorGuardHits = New-Object System.Collections.Generic.List[string]
$Check0ExtraHits = New-Object System.Collections.Generic.List[string]
$DelayCallbackCount = 0
Get-ChildItem -LiteralPath (Join-Path $RepoRoot "r6\scripts\Edgerunners2076") -Filter "*.reds" | ForEach-Object {
    $lines = Get-Content -LiteralPath $_.FullName
    $currentFunc = ""
    $inFuncBody = $false
    $funcBraceDepth = 0
    $pendingAnnotationClass = ""
    $currentClass = ""
    $classBraceDepth = 0
    $inClassBody = $false
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $line = $lines[$i]
        if ($line -match '^\s*//') { continue }
        # Strip inline // comments and quoted string literals for call-site and brace analysis
        $codeOnly = [regex]::Replace($line, '"(?:\\.|[^"\\])*"', '""')
        $commentIdx = $codeOnly.IndexOf('//')
        if ($commentIdx -ge 0) {
            $codeOnly = $codeOnly.Substring(0, $commentIdx)
        }
        if ($codeOnly -match '@(?:wrapMethod|addMethod|replaceMethod)\s*\(\s*([A-Za-z0-9_]+)\s*\)') {
            $pendingAnnotationClass = $Matches[1]
        }
        if ($codeOnly -match '@addMethod\s*\(\s*Edgerunners[A-Za-z0-9_]*\s*\)') {
            $Check0ExtraHits.Add("$($_.Name):$($i + 1) @addMethod on user-defined Edgerunners* class is forbidden -> $($line.Trim())") | Out-Null
        }
        if ($codeOnly -match '\bclass\s+([A-Za-z0-9_]+)(?:\s+extends\s+([A-Za-z0-9_]+))?') {
            $currentClass = $Matches[1]
            $baseClass = if ($Matches.Count -ge 3 -and -not [string]::IsNullOrEmpty($Matches[2])) { $Matches[2] } else { "" }
            if ($baseClass -match $UnsafeGetGameClassPattern) {
                $currentClass = $baseClass
            }
            if ($baseClass -eq "DelayCallback") {
                $DelayCallbackCount++
            }
            $inClassBody = $false
            $classBraceDepth = 0
            $pendingAnnotationClass = ""
        }
        if ($codeOnly -match '\bfunc\s+([A-Za-z0-9_]+)\s*\(') {
            $currentFunc = $Matches[1]
            $inFuncBody = $false
            $funcBraceDepth = 0
        }
        if ($line -match $StructNewPattern) {
            $MigrationHits.Add("$($_.Name):$($i + 1) struct 'new' triggers REDscript 1.0.5 migration popup -> $($line.Trim())") | Out-Null
        }
        if ($codeOnly -match '\bnew\s+inkBorder\s*\(') {
            $Check0ExtraHits.Add("$($_.Name):$($i + 1) abstract 'new inkBorder()' is forbidden -> $($line.Trim())") | Out-Null
        }
        if ($line -match '^\s*(private|protected)?\s*enum\s+\w+') {
            $MigrationHits.Add("$($_.Name):$($i + 1) non-public enum can trigger REDscript 1.0.5 migration popup -> $($line.Trim())") | Out-Null
        }
        $effectiveClass = if (-not [string]::IsNullOrEmpty($pendingAnnotationClass)) { $pendingAnnotationClass } else { $currentClass }
        if ($effectiveClass -match $UnsafeGetGameClassPattern -and $codeOnly -match '(?<![A-Za-z0-9_.])GetGameInstance\s*\(') {
            $Check0ExtraHits.Add("$($_.Name):$($i + 1) bare GetGameInstance() inside '$effectiveClass' -> use playerObj.GetGame() / OnPlayerAttach") | Out-Null
        }
        if ($currentFunc -eq 'OnDetach' -and $codeOnly -match '\b(RequestDespawn|CancelSpawnRequest)\s*\(') {
            $Check0ExtraHits.Add("$($_.Name):$($i + 1) PreventionSpawnSystem $($Matches[1]) inside OnDetach() causes teardown crash") | Out-Null
        }
        if (-not [string]::IsNullOrEmpty($currentFunc)) {
            if ($currentFunc -match $IndoorTeleportFuncPattern) {
                if (($codeOnly -match '\bTeleportToGroundSafe\s*\(' -and $codeOnly -notmatch '\bfunc\s+TeleportToGroundSafe\s*\(') -or
                    ($codeOnly -match '\bTeleportToGroundSafeInternal\s*\(.*,\s*false\s*\)\s*;')) {
                    $IndoorGuardHits.Add("$($_.Name):$($i + 1) indoor/multi-tier func '$currentFunc' calls outdoor TeleportToGroundSafe/Internal(...,false) -> use TeleportToIndoorSafe or TeleportToGroundSafeInternal(..., true)") | Out-Null
                }
            }
            if ($currentFunc -match $IndoorProbeFuncPattern) {
                if (($codeOnly -match '(?:^|[^A-Za-z0-9_])(?:this\.|[A-Za-z0-9_]+\.|::)?ProbeGroundZ(?:Hit)?\s*\(') -and
                    ($codeOnly -notmatch '\bfunc\s+ProbeGroundZ(?:Hit)?\s*\(')) {
                    $IndoorGuardHits.Add("$($_.Name):$($i + 1) indoor func '$currentFunc' calls outdoor ProbeGroundZ/ProbeGroundZHit -> use ProbeIndoorGroundZ / ProbeIndoorGroundZHit") | Out-Null
                }
            }
            $openCount = ([regex]::Matches($codeOnly, '\{')).Count
            $closeCount = ([regex]::Matches($codeOnly, '\}')).Count
            if ($openCount -gt 0) { $inFuncBody = $true }
            $funcBraceDepth += ($openCount - $closeCount)
            if ($inFuncBody -and $funcBraceDepth -le 0) {
                $currentFunc = ""
                $inFuncBody = $false
                $funcBraceDepth = 0
                $pendingAnnotationClass = ""
            }
        }
        if (-not [string]::IsNullOrEmpty($currentClass)) {
            $cOpen = ([regex]::Matches($codeOnly, '\{')).Count
            $cClose = ([regex]::Matches($codeOnly, '\}')).Count
            if ($cOpen -gt 0) { $inClassBody = $true }
            $classBraceDepth += ($cOpen - $cClose)
            if ($inClassBody -and $classBraceDepth -le 0) {
                $currentClass = ""
                $inClassBody = $false
                $classBraceDepth = 0
            }
        }
    }
}
if ($DelayCallbackCount -gt 5) {
    $Check0ExtraHits.Add("DelayCallback subclass count is $DelayCallbackCount (> 5 limit); consolidate callbacks.") | Out-Null
}
Get-ChildItem -LiteralPath (Join-Path $RepoRoot "r6\tweaks\Edgerunners2076") -Filter "*.yaml" -File -ErrorAction SilentlyContinue | ForEach-Object {
    $yLines = Get-Content -LiteralPath $_.FullName
    for ($yi = 0; $yi -lt $yLines.Count; $yi++) {
        $yl = $yLines[$yi]
        if ($yl -match '^\s*#') { continue }
        $yCode = ($yl -split '#', 2)[0]
        if ($yCode -match '\bisPrevention\s*:') {
            $Check0ExtraHits.Add("$($_.Name):$($yi + 1) forbidden 'isPrevention:' TweakXL property (unknown in Patch 2.51)") | Out-Null
        }
    }
}
$userPathPattern = '(?i)[A-Z]:' + '[\\/]+' + 'Users' + '[\\/]+(?!<)'
$hygieneFiles = @(Get-ChildItem -LiteralPath (Join-Path $RepoRoot "r6\scripts\Edgerunners2076") -Filter "*.reds" -File) + @(Get-ChildItem -LiteralPath (Join-Path $RepoRoot "tools") -Filter "*.ps1" -File)
foreach ($hf in $hygieneFiles) {
    $rawBytes = [System.IO.File]::ReadAllBytes($hf.FullName)
    if ($rawBytes.Length -ge 3 -and $rawBytes[0] -eq 0xEF -and $rawBytes[1] -eq 0xBB -and $rawBytes[2] -eq 0xBF) {
        $Check0ExtraHits.Add("$($hf.Name): UTF-8 BOM detected (must be UTF-8 without BOM)") | Out-Null
    }
    if ($hf.Extension -ieq ".ps1") {
        foreach ($rb in $rawBytes) {
            if ($rb -ge 0x80) {
                $Check0ExtraHits.Add("$($hf.Name): non-ASCII byte 0x$($rb.ToString('X2')) detected in tools/*.ps1 (must be strict 7-bit ASCII)") | Out-Null
                break
            }
        }
    }
    $hfText = [System.Text.Encoding]::UTF8.GetString($rawBytes)
    if ($hfText -match $userPathPattern) {
        $Check0ExtraHits.Add("$($hf.Name): hardcoded local user-profile path leak detected") | Out-Null
    }
    if ($hfText -match ([string][char]0xFFFD) -or $hfText -match '[\u00C3][\u0080-\u00BF]' -or $hfText -match '\u00E2\u20AC') {
        $Check0ExtraHits.Add("$($hf.Name): UTF-8 mojibake sequence detected") | Out-Null
    }
}
if ($MigrationHits.Count -gt 0) {
    foreach ($hit in $MigrationHits) { Add-Failure $hit }
    Write-Host "`nAborting before scc_compile to avoid blocking REDscript migration popup." -ForegroundColor Red
    exit 1
} else {
    Write-Pass "Zero struct 'new' calls or non-public enums across r6/scripts/Edgerunners2076/*.reds."
}
if ($IndoorGuardHits.Count -gt 0) {
    foreach ($hit in $IndoorGuardHits) { Add-Failure $hit }
} else {
    Write-Pass "Zero outdoor TeleportToGroundSafe / ProbeGroundZ calls inside indoor/multi-tier functions."
}
if ($Check0ExtraHits.Count -gt 0) {
    foreach ($hit in $Check0ExtraHits) { Add-Failure "Check 0 guard: $hit" }
} else {
    Write-Pass "Check 0 extended guards passed (inkBorder, @addMethod, bare GetGameInstance, OnDetach despawn, DelayCallback=$DelayCallbackCount<=5, isPrevention, BOM/ASCII/mojibake/path-leak)."
}

# -----------------------------------------------------------------------------
# Check 1: Shadow-Root 2.51 REDscript Compilation via scc_lib.dll (Non-Mutating)
# -----------------------------------------------------------------------------
Write-Host "`n--- Check 1: Shadow-Root 2.51 REDscript Compile ---"

$BrokerRoot = if (-not [string]::IsNullOrWhiteSpace($env:CP_LOCK_BROKER_ROOT)) { $env:CP_LOCK_BROKER_ROOT } else { Join-Path $env:LOCALAPPDATA "cp_broker" }
$BrokerVanillaDir = Join-Path $BrokerRoot "vanilla_251_cache"
$BrokerSccLibPath = Join-Path $BrokerVanillaDir "scc_lib.dll"
$BrokerVanillaCachePath = Join-Path $BrokerVanillaDir "final.redscripts.bk"

$SccLibPath = if (Test-Path -LiteralPath $BrokerSccLibPath) { $BrokerSccLibPath } else { Join-Path $GameDir "engine\tools\scc_lib.dll" }
$VanillaBackupCachePath = Join-Path $GameDir "r6\cache\final.redscripts.bk"
$VanillaCachePath = if (Test-Path -LiteralPath $BrokerVanillaCachePath) {
    $BrokerVanillaCachePath
} elseif (Test-Path -LiteralPath $VanillaBackupCachePath) {
    $VanillaBackupCachePath
} else {
    Join-Path $GameDir "r6\cache\final.redscripts"
}
Write-Host "Using scc_lib.dll: $SccLibPath"
Write-Host "Using vanilla 2.51 cache: $VanillaCachePath"
$GameCacheDir = Join-Path $GameDir "r6\cache"
$GameLogsDir = Join-Path $GameDir "r6\logs"
$WorkspaceScriptsDir = Join-Path $RepoRoot "r6\scripts"

if (-not (Test-Path -LiteralPath $SccLibPath)) {
    Add-Failure "Missing scc_lib.dll at '$SccLibPath'."
} elseif (-not (Test-Path -LiteralPath $VanillaCachePath)) {
    Add-Failure "Missing vanilla 2.51 cache at '$VanillaCachePath'."
} else {
    $cacheBefore = Get-DirectorySnapshot -DirPath $GameCacheDir
    $logsBefore = Get-DirectorySnapshot -DirPath $GameLogsDir

    if (Test-Path -LiteralPath $TempRoot) {
        Remove-Item -LiteralPath $TempRoot -Recurse -Force
    }
    $ShadowGameRoot = Join-Path $TempRoot "shadow_game"
    $ShadowR6 = Join-Path $ShadowGameRoot "r6"
    $ShadowCacheDir = Join-Path $ShadowR6 "cache"
    $ShadowBaseCache = Join-Path $ShadowCacheDir "final.redscripts"
    $ShadowOutCache = Join-Path $TempRoot "out_final.redscripts"

    New-Item -ItemType Directory -Path $ShadowCacheDir -Force | Out-Null
    Copy-Item -LiteralPath $VanillaCachePath -Destination $ShadowBaseCache -Force

    $escapedDll = $SccLibPath.Replace('\', '\\')
    $typeName = "Cb2076SccLibNative"
    if (-not ([System.Management.Automation.PSTypeName]$typeName).Type) {
        $csharp = @"
using System;
using System.Runtime.InteropServices;
using System.Text;

public static class $typeName {
    [DllImport("$escapedDll", CallingConvention = CallingConvention.Cdecl, CharSet = CharSet.Ansi)]
    public static extern IntPtr scc_settings_new(string r6Dir);

    [DllImport("$escapedDll", CallingConvention = CallingConvention.Cdecl, CharSet = CharSet.Ansi)]
    public static extern void scc_settings_set_custom_cache_file(IntPtr settings, string path);

    [DllImport("$escapedDll", CallingConvention = CallingConvention.Cdecl, CharSet = CharSet.Ansi)]
    public static extern void scc_settings_set_output_cache_file(IntPtr settings, string path);

    [DllImport("$escapedDll", CallingConvention = CallingConvention.Cdecl, CharSet = CharSet.Ansi)]
    public static extern void scc_settings_add_script_path(IntPtr settings, string path);

    [DllImport("$escapedDll", CallingConvention = CallingConvention.Cdecl)]
    public static extern void scc_settings_disable_error_popup(IntPtr settings);

    [DllImport("$escapedDll", CallingConvention = CallingConvention.Cdecl)]
    public static extern IntPtr scc_compile(IntPtr settings);

    [DllImport("$escapedDll", CallingConvention = CallingConvention.Cdecl)]
    public static extern IntPtr scc_get_success(IntPtr res);

    [DllImport("$escapedDll", CallingConvention = CallingConvention.Cdecl)]
    public static extern UIntPtr scc_copy_error(IntPtr res, byte[] buf, UIntPtr size);

    [DllImport("$escapedDll", CallingConvention = CallingConvention.Cdecl)]
    public static extern void scc_free_result(IntPtr res);

    public static string CompileScripts(string shadowR6, string baseCache, string outCache, string scriptsDir, out bool ok) {
        IntPtr settings = scc_settings_new(shadowR6);
        if (settings == IntPtr.Zero) {
            ok = false;
            return "scc_settings_new returned NULL";
        }
        scc_settings_disable_error_popup(settings);
        scc_settings_set_custom_cache_file(settings, baseCache);
        scc_settings_set_output_cache_file(settings, outCache);
        scc_settings_add_script_path(settings, scriptsDir);

        IntPtr res = scc_compile(settings);
        if (res == IntPtr.Zero) {
            ok = false;
            return "scc_compile returned NULL";
        }

        try {
            IntPtr succ = scc_get_success(res);
            if (succ != IntPtr.Zero) {
                ok = true;
                return "";
            }
            ok = false;
            byte[] buf = new byte[16384];
            UIntPtr written = scc_copy_error(res, buf, (UIntPtr)buf.Length);
            int len = (int)written.ToUInt64();
            if (len <= 0) {
                return "Compilation failed with empty error buffer.";
            }
            if (len > buf.Length) {
                len = buf.Length;
            }
            return Encoding.UTF8.GetString(buf, 0, len).TrimEnd('\0');
        } finally {
            scc_free_result(res);
        }
    }
}
"@
        Add-Type -TypeDefinition $csharp -Language CSharp
    }

    $compileOk = $false
    $compileErr = [Cb2076SccLibNative]::CompileScripts($ShadowR6, $ShadowBaseCache, $ShadowOutCache, $WorkspaceScriptsDir, [ref]$compileOk)
    if ($compileOk -and (Test-Path -LiteralPath $ShadowOutCache)) {
        $outLen = (Get-Item -LiteralPath $ShadowOutCache).Length
        Write-Pass "Workspace r6\scripts compiled cleanly against vanilla 2.51 final.redscripts (output: $outLen bytes in TEMP)."
    } else {
        Add-Failure "REDscript compilation failed:`n$compileErr"
    }

    if ($RunNegativeCompileTest) {
        $NegScriptsDir = Join-Path $TempRoot "neg_scripts"
        $NegOutCache = Join-Path $TempRoot "neg_final.redscripts"
        Copy-Item -LiteralPath $WorkspaceScriptsDir -Destination $NegScriptsDir -Recurse -Force
        $NegBrokenFile = Join-Path $NegScriptsDir "Edgerunners2076\EdgerunnersConfig.reds"
        Add-Content -LiteralPath $NegBrokenFile -Value "`npublic func __IntentionalSyntaxError( -> Void { !!! }"

        $negOk = $false
        $negErr = [Cb2076SccLibNative]::CompileScripts($ShadowR6, $ShadowBaseCache, $NegOutCache, $NegScriptsDir, [ref]$negOk)
        if (-not $negOk -and -not [string]::IsNullOrWhiteSpace($negErr)) {
            Write-Pass "Negative compile test caught deliberate syntax error as expected."
        } else {
            Add-Failure "Negative compile test FAILED to catch deliberate syntax error (negOk=$negOk)."
        }
    }

    $cacheAfter = Get-DirectorySnapshot -DirPath $GameCacheDir
    $logsAfter = Get-DirectorySnapshot -DirPath $GameLogsDir
    $cacheClean = Compare-DirectorySnapshot -Before $cacheBefore -After $cacheAfter -Label "Game r6\cache"
    $logsClean = Compare-DirectorySnapshot -Before $logsBefore -After $logsAfter -Label "Game r6\logs"
    if ($cacheClean -and $logsClean) {
        Write-Pass "Game folder non-mutation verified (r6\cache SHA256/timestamps and r6\logs unchanged)."
    }
}

# -----------------------------------------------------------------------------
# Check 2: Cross-File Parity & CR2W Localization JSON Validation (Phase 1 + 2)
# -----------------------------------------------------------------------------
Write-Host "`n--- Check 2: CR2W JSON, LocKey, Fact Registry, Zero-Persistent & 3-System Parity ---"

$OnscreensPath = Join-Path $RepoRoot "source\archive\edgerunners2076\localization\en-us\onscreens.json"
$TweaksDir = Join-Path $RepoRoot "r6\tweaks\Edgerunners2076"
$ScriptsModDir = Join-Path $RepoRoot "r6\scripts\Edgerunners2076"
$XlPath = Join-Path $RepoRoot "archive\pc\mod\edgerunners2076.xl"
$ArchiveModDir = Join-Path $RepoRoot "archive\pc\mod"
$FeedbackRedsPath = Join-Path $ScriptsModDir "EdgerunnersFeedbackSystem.reds"
$ArchDocPath = Join-Path $RepoRoot "docs\ARCHITECTURE.md"
$FactDocPath = Join-Path $RepoRoot "docs\QUESTFACT_REGISTRY.md"
$DocsDir = Join-Path $RepoRoot "docs"
$CetLuaPath = Join-Path $RepoRoot "tools\cet_dev_harness\init.lua"

$secondaryKeys = New-Object 'System.Collections.Generic.HashSet[string]'

if (-not (Test-Path -LiteralPath $OnscreensPath)) {
    Add-Failure "Missing localization source '$OnscreensPath'."
} else {
    try {
        $jsonObj = Get-Content -LiteralPath $OnscreensPath -Raw | ConvertFrom-Json
        if ($jsonObj.Header.DataType -ne "CR2W") {
            Add-Failure "onscreens.json Header.DataType must be 'CR2W'."
        }
        if ($jsonObj.Data.RootChunk.'$type' -ne "JsonResource") {
            Add-Failure "onscreens.json Data.RootChunk.`$type must be 'JsonResource'."
        }
        if ($jsonObj.Data.RootChunk.root.'$type' -ne "localizationPersistenceOnScreenEntries") {
            Add-Failure "onscreens.json Data.RootChunk.root.`$type must be 'localizationPersistenceOnScreenEntries'."
        }
        $entries = @($jsonObj.Data.RootChunk.root.entries)
        if ($entries.Count -eq 0) {
            Add-Failure "onscreens.json has zero entries."
        }
        foreach ($entry in $entries) {
            if ($entry.primaryKey -ne 0) {
                Add-Failure "onscreens.json entry '$($entry.secondaryKey)' has non-zero primaryKey ($($entry.primaryKey))."
            }
            if ([string]::IsNullOrWhiteSpace($entry.secondaryKey)) {
                Add-Failure "onscreens.json contains an entry with empty secondaryKey."
            } elseif (-not $secondaryKeys.Add($entry.secondaryKey)) {
                Add-Failure "onscreens.json contains duplicate secondaryKey '$($entry.secondaryKey)'."
            }
            if ([string]::IsNullOrWhiteSpace($entry.femaleVariant)) {
                Add-Failure "onscreens.json entry '$($entry.secondaryKey)' has empty femaleVariant."
            }
        }
        Write-Pass "CR2W onscreens.json parsed ($($entries.Count) valid entries, primaryKey=0, unique secondaryKeys)."
    } catch {
        Add-Failure "Failed to parse onscreens.json: $($_.Exception.Message)"
    }
}

# LocKey# parity across ALL r6/tweaks/Edgerunners2076/*.yaml, source/archive/**/*.journal.json, and HUD keys
$yamlFiles = @(Get-ChildItem -LiteralPath $TweaksDir -Filter "*.yaml" -File -ErrorAction SilentlyContinue)
if ($yamlFiles.Count -eq 0) {
    Add-Failure "No .yaml tweak files found in '$TweaksDir'."
} else {
    $totalLocRefs = 0
    $missingLocKeys = New-Object System.Collections.Generic.List[string]
    foreach ($yf in $yamlFiles) {
        $yamlText = Get-Content -LiteralPath $yf.FullName -Raw
        $locMatches = [regex]::Matches($yamlText, 'LocKey#([A-Za-z0-9_]+)')
        foreach ($m in $locMatches) {
            $totalLocRefs++
            $k = $m.Groups[1].Value
            if (-not $secondaryKeys.Contains($k)) {
                $missingLocKeys.Add("$($yf.Name):$k") | Out-Null
            }
        }
    }
    if ($totalLocRefs -eq 0) {
        Add-Failure "No LocKey# references found in '$TweaksDir'."
    } elseif ($missingLocKeys.Count -gt 0) {
        Add-Failure "LocKey# missing from onscreens.json: $($missingLocKeys -join ', ')."
    } else {
        Write-Pass "All $totalLocRefs LocKey# references across $($yamlFiles.Count) YAML file(s) exist in onscreens.json."
    }
}

$SourceArchiveDir = Join-Path $RepoRoot "source\archive"
$journalJsonFiles = @(Get-ChildItem -LiteralPath $SourceArchiveDir -Filter "*.journal.json" -File -Recurse -ErrorAction SilentlyContinue)
if ($journalJsonFiles.Count -eq 0) {
    Add-Failure "No .journal.json files found under '$SourceArchiveDir'."
} else {
    $totalJournalLocRefs = 0
    $missingJournalLocKeys = New-Object System.Collections.Generic.List[string]
    $badLocKeyPrefixes = New-Object System.Collections.Generic.List[string]
    foreach ($jf in $journalJsonFiles) {
        $jText = Get-Content -LiteralPath $jf.FullName -Raw
        $prefixMatches = [regex]::Matches($jText, 'LocKey#[A-Za-z0-9_]+')
        foreach ($pm in $prefixMatches) {
            $badLocKeyPrefixes.Add("$($jf.Name):$($pm.Value)") | Out-Null
        }
        $jMatches = [regex]::Matches($jText, '"(Edgerunners2076_Journal_[A-Za-z0-9_]+)"')
        foreach ($m in $jMatches) {
            $totalJournalLocRefs++
            $k = $m.Groups[1].Value
            if (-not $secondaryKeys.Contains($k)) {
                $missingJournalLocKeys.Add("$($jf.Name):$k") | Out-Null
            }
        }
    }
    if ($badLocKeyPrefixes.Count -gt 0) {
        Add-Failure "Journal JSON must use bare secondaryKeys (no LocKey# prefix so ArchiveXL hashes them): $($badLocKeyPrefixes -join ', ')."
    } elseif ($totalJournalLocRefs -eq 0) {
        Add-Failure "No bare Edgerunners2076_Journal_* keys found in .journal.json files under '$SourceArchiveDir'."
    } elseif ($missingJournalLocKeys.Count -gt 0) {
        Add-Failure "Journal keys missing from onscreens.json: $($missingJournalLocKeys -join ', ')."
    } else {
        Write-Pass "All $totalJournalLocRefs bare journal localization keys across $($journalJsonFiles.Count) .journal.json file(s) exist in onscreens.json (zero LocKey# prefixes)."
    }
}

if (Test-Path -LiteralPath $FeedbackRedsPath) {
    $fbText = Get-Content -LiteralPath $FeedbackRedsPath -Raw
    $hudMatches = [regex]::Matches($fbText, 'n"(Edgerunners2076_HUD_[A-Za-z0-9_]+)"')
    $missingHudKeys = New-Object System.Collections.Generic.List[string]
    foreach ($m in $hudMatches) {
        $k = $m.Groups[1].Value
        if (-not $secondaryKeys.Contains($k)) {
            $missingHudKeys.Add($k) | Out-Null
        }
    }
    if ($hudMatches.Count -eq 0) {
        Add-Failure "No Edgerunners2076_HUD_* localization keys found in EdgerunnersFeedbackSystem.reds."
    } elseif ($missingHudKeys.Count -gt 0) {
        Add-Failure "HUD localization keys missing from onscreens.json: $($missingHudKeys -join ', ')."
    } else {
        Write-Pass "All $($hudMatches.Count) Edgerunners2076_HUD_* keys in EdgerunnersFeedbackSystem.reds exist in onscreens.json."
    }
} else {
    Add-Failure "Missing '$FeedbackRedsPath'."
}

# Scan ALL REDscript files for Edgerunners2076_VO_* keys; ensure zero leak into onscreens.json
$scriptVoiceKeys = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)
$leakedVoKeys = New-Object System.Collections.Generic.List[string]
$voScriptsDir = Join-Path $RepoRoot "r6\scripts\Edgerunners2076"
foreach ($rf in @(Get-ChildItem -LiteralPath $voScriptsDir -Filter "*.reds" -File -ErrorAction SilentlyContinue)) {
    $rfText = Get-Content -LiteralPath $rf.FullName -Raw
    foreach ($m in [regex]::Matches($rfText, 'n"(Edgerunners2076_VO_[A-Za-z0-9_]+)"')) {
        $vk = $m.Groups[1].Value
        $scriptVoiceKeys.Add($vk) | Out-Null
    }
}
foreach ($sk in $secondaryKeys) {
    if ($sk.StartsWith("Edgerunners2076_VO_")) {
        $leakedVoKeys.Add($sk) | Out-Null
    }
}
if ($scriptVoiceKeys.Count -lt 63) {
    Add-Failure "Expected at least 63 distinct Edgerunners2076_VO_* keys across r6/scripts/Edgerunners2076/*.reds, found $($scriptVoiceKeys.Count)."
} elseif ($leakedVoKeys.Count -gt 0) {
    Add-Failure "Edgerunners2076_VO_* keys must NOT live in onscreens.json (prevents Edgerunners2076_Loc.archive shadowing voice packs): $($leakedVoKeys -join ', ')."
} else {
    Write-Pass "Found $($scriptVoiceKeys.Count) distinct Edgerunners2076_VO_* keys in REDscript with zero leaks in onscreens.json."
}

# ArchiveXL .xl path check & no loose JSON in archive/pc/mod
if (-not (Test-Path -LiteralPath $XlPath)) {
    Add-Failure "Missing '$XlPath'."
} else {
    $xlText = Get-Content -LiteralPath $XlPath -Raw
    $expectedRel = "edgerunners2076\localization\en-us\onscreens.json"
    $expectedVoiceRel = "edgerunners2076\localization\en-us\onscreens_voice.json"
    $expectedJournalRel = "edgerunners2076\journal\edgerunners2076.journal"
    if ($xlText -notmatch [regex]::Escape($expectedRel)) {
        Add-Failure "edgerunners2076.xl does not reference '$expectedRel'."
    } else {
        Write-Pass "archive/pc/mod/edgerunners2076.xl matches source/archive/$expectedRel."
    }
    if ($xlText -notmatch [regex]::Escape($expectedVoiceRel)) {
        Add-Failure "edgerunners2076.xl does not reference '$expectedVoiceRel'."
    } else {
        Write-Pass "archive/pc/mod/edgerunners2076.xl registers voice localization '$expectedVoiceRel'."
    }
    if ($xlText -notmatch [regex]::Escape($expectedJournalRel)) {
        Add-Failure "edgerunners2076.xl does not reference '$expectedJournalRel'."
    } else {
        Write-Pass "archive/pc/mod/edgerunners2076.xl registers journal '$expectedJournalRel'."
    }
    $fvVoiceArchivePath = Join-Path $ArchiveModDir "Edgerunners2076_Voices_FrenchVanilla.archive"
    if (-not (Test-Path -LiteralPath $fvVoiceArchivePath)) {
        Add-Failure "Missing default voice pack archive '$fvVoiceArchivePath'."
    } elseif ((Get-Item -LiteralPath $fvVoiceArchivePath).Length -le 0) {
        Add-Failure "Default voice pack archive '$fvVoiceArchivePath' is empty."
    } else {
        Write-Pass "archive/pc/mod/Edgerunners2076_Voices_FrenchVanilla.archive present ($((Get-Item -LiteralPath $fvVoiceArchivePath).Length) bytes)."
    }
    $journalArchivePath = Join-Path $ArchiveModDir "Edgerunners2076_Journal.archive"
    if (-not (Test-Path -LiteralPath $journalArchivePath)) {
        Add-Failure "Missing packed ArchiveXL journal archive '$journalArchivePath'."
    } elseif ((Get-Item -LiteralPath $journalArchivePath).Length -le 0) {
        Add-Failure "Packed journal archive '$journalArchivePath' is empty."
    } else {
        Write-Pass "archive/pc/mod/Edgerunners2076_Journal.archive present ($((Get-Item -LiteralPath $journalArchivePath).Length) bytes)."
    }
    $endgameArchivePath = Join-Path $ArchiveModDir "Edgerunners2076_Endgame.archive"
    if (-not (Test-Path -LiteralPath $endgameArchivePath)) {
        Add-Failure "Missing packed endgame questphase archive '$endgameArchivePath'."
    } elseif ((Get-Item -LiteralPath $endgameArchivePath).Length -le 0) {
        Add-Failure "Packed endgame archive '$endgameArchivePath' is empty."
    } else {
        Write-Pass "archive/pc/mod/Edgerunners2076_Endgame.archive present ($((Get-Item -LiteralPath $endgameArchivePath).Length) bytes)."
    }
    $looseJsons = @(Get-ChildItem -LiteralPath $ArchiveModDir -Filter "*.json" -Recurse -ErrorAction SilentlyContinue)
    if ($looseJsons.Count -gt 0) {
        Add-Failure "Loose .json files found in archive/pc/mod/: $($looseJsons.FullName -join ', ')."
    } else {
        Write-Pass "No loose .json files inside archive/pc/mod/."
    }
}

# Docs single-read size (< 46,080 B), UTF-8 no BOM, and zero local user-profile path leak gate across all docs/*.md
$docFiles = @(Get-ChildItem -LiteralPath $DocsDir -Filter "*.md" -File -ErrorAction SilentlyContinue)
if ($docFiles.Count -eq 0) {
    Add-Failure "No markdown files found under '$DocsDir'."
} else {
    $docHygieneHits = New-Object System.Collections.Generic.List[string]
    foreach ($df in $docFiles) {
        $docBytes = [System.IO.File]::ReadAllBytes($df.FullName)
        if ($docBytes.Length -ge 46080) {
            $docHygieneHits.Add("$($df.Name): size $($docBytes.Length) B >= 46080 B single-read cap") | Out-Null
        }
        if ($docBytes.Length -ge 3 -and $docBytes[0] -eq 0xEF -and $docBytes[1] -eq 0xBB -and $docBytes[2] -eq 0xBF) {
            $docHygieneHits.Add("$($df.Name): UTF-8 BOM detected (must be UTF-8 without BOM)") | Out-Null
        }
        $dfText = [System.Text.Encoding]::UTF8.GetString($docBytes)
        if ($dfText -match $userPathPattern) {
            $docHygieneHits.Add("$($df.Name): hardcoded local user-profile path leak detected") | Out-Null
        }
    }
    if ($docHygieneHits.Count -gt 0) {
        foreach ($dh in $docHygieneHits) { Add-Failure "Docs gate: $dh" }
    } else {
        Write-Pass "All $($docFiles.Count) docs/*.md files passed single-read size (< 46,080 B), UTF-8 no BOM, and zero local path leak checks."
    }
}

# Fact registry parity, .reds module-map parity & zero-persistent invariant across ALL r6/scripts/Edgerunners2076/*.reds
$redsFiles = @(Get-ChildItem -LiteralPath $ScriptsModDir -Filter "*.reds" -File -ErrorAction SilentlyContinue)
if ($redsFiles.Count -gt 0 -and (Test-Path -LiteralPath $ArchDocPath) -and (Test-Path -LiteralPath $FactDocPath)) {
    $archDocText = Get-Content -LiteralPath $ArchDocPath -Raw
    $factDocText = Get-Content -LiteralPath $FactDocPath -Raw
    $uniqueFacts = New-Object 'System.Collections.Generic.HashSet[string]'
    $missingFacts = New-Object System.Collections.Generic.List[string]
    $missingRedsDocs = New-Object System.Collections.Generic.List[string]
    $persistentHits = New-Object System.Collections.Generic.List[string]

    if ($archDocText -notmatch 'QUESTFACT_REGISTRY\.md') {
        Add-Failure "docs/ARCHITECTURE.md must link to QUESTFACT_REGISTRY.md."
    } else {
        Write-Pass "docs/ARCHITECTURE.md links to QUESTFACT_REGISTRY.md."
    }

    foreach ($rf in $redsFiles) {
        if ($archDocText -notmatch [regex]::Escape($rf.Name)) {
            $missingRedsDocs.Add($rf.Name) | Out-Null
        }
        $redsText = Get-Content -LiteralPath $rf.FullName -Raw
        $factMatches = [regex]::Matches($redsText, 'n"(edgerunners_[a-z0-9_]+)"')
        foreach ($m in $factMatches) {
            $f = $m.Groups[1].Value
            if ($uniqueFacts.Add($f)) {
                if ($factDocText -notmatch "(?<![a-z0-9_])$([regex]::Escape($f))(?![a-z0-9_])") {
                    $missingFacts.Add($f) | Out-Null
                }
            }
        }
        if ($redsText -match '(?m)^\s*(private|protected|public)?\s*persistent\s+let\b') {
            $persistentHits.Add($rf.Name) | Out-Null
        }
    }

    if ($missingRedsDocs.Count -gt 0) {
        Add-Failure ".reds files in r6/scripts/Edgerunners2076/ missing from docs/ARCHITECTURE.md: $($missingRedsDocs -join ', ')."
    } else {
        Write-Pass "All $($redsFiles.Count) r6/scripts/Edgerunners2076/*.reds filenames are documented in docs/ARCHITECTURE.md."
    }

    if ($uniqueFacts.Count -eq 0) {
        Add-Failure "No edgerunners_* facts found in '$ScriptsModDir'."
    } elseif ($missingFacts.Count -gt 0) {
        Add-Failure "Facts in .reds missing from docs/QUESTFACT_REGISTRY.md: $($missingFacts -join ', ')."
    } else {
        Write-Pass "All $($uniqueFacts.Count) edgerunners_* facts across $($redsFiles.Count) .reds file(s) are documented in docs/QUESTFACT_REGISTRY.md."
    }

    if ($persistentHits.Count -gt 0) {
        Add-Failure "Zero-persistent invariant violated in: $($persistentHits -join ', ')."
    } else {
        Write-Pass "Zero persistent fields verified across all $($redsFiles.Count) .reds file(s)."
    }
} else {
    Add-Failure "Missing .reds files in '$ScriptsModDir', docs/ARCHITECTURE.md, or docs/QUESTFACT_REGISTRY.md."
}

# Module-qualified system name parity for all 5 systems between REDscript and CET harness
$ExpectedSystems = @(
    "Edgerunners2076.EdgerunnersStateSystem",
    "Edgerunners2076.EdgerunnersMortalitySystem",
    "Edgerunners2076.EdgerunnersFeedbackSystem",
    "Edgerunners2076.EdgerunnersCastSystem",
    "Edgerunners2076.EdgerunnersEncounterSystem"
)
if ($redsFiles.Count -gt 0 -and (Test-Path -LiteralPath $CetLuaPath)) {
    $allRedsText = ($redsFiles | ForEach-Object { Get-Content -LiteralPath $_.FullName -Raw }) -join "`n"
    $luaText = Get-Content -LiteralPath $CetLuaPath -Raw
    $sysMismatches = New-Object System.Collections.Generic.List[string]
    foreach ($sysName in $ExpectedSystems) {
        $redsHas = $allRedsText -match [regex]::Escape($sysName)
        $luaHas = $luaText -match [regex]::Escape($sysName)
        if (-not ($redsHas -and $luaHas)) {
            $sysMismatches.Add("$sysName(REDscript=$redsHas,CET=$luaHas)") | Out-Null
        }
    }
    if ($sysMismatches.Count -gt 0) {
        Add-Failure "Module-qualified system name mismatch: $($sysMismatches -join ', ')."
    } else {
        Write-Pass "All $($ExpectedSystems.Count) module-qualified system names match in REDscript and CET dev harness."
    }
} else {
    Add-Failure "Missing .reds files or tools/cet_dev_harness/init.lua."
}

# -----------------------------------------------------------------------------
# Check 3: Opt-In WolvenKit CLI Smoke Check (-WolvenKitCheck)
# -----------------------------------------------------------------------------
if ($WolvenKitCheck) {
    Write-Host "`n--- Check 3: Opt-In WolvenKit CLI Smoke Check ---"
    $WkitCli = Join-Path $RepoRoot "tools\WolvenKit.Console\WolvenKit.CLI.exe"
    if (-not (Test-Path -LiteralPath $WkitCli)) {
        Add-Warning "Check 3 skipped: WolvenKit.CLI.exe not found at '$WkitCli'."
    } else {
        $localDotnet = Join-Path $env:LOCALAPPDATA "Microsoft\dotnet"
        $prevDotnetRoot = $env:DOTNET_ROOT
        if ([string]::IsNullOrWhiteSpace($env:DOTNET_ROOT) -and (Test-Path -LiteralPath $localDotnet)) {
            $env:DOTNET_ROOT = $localDotnet
        }
        $prevEap = $ErrorActionPreference
        try {
            $ErrorActionPreference = "Continue"
            $probeOut = & $WkitCli --version 2>&1 | Out-String
            $probeExit = $LASTEXITCODE
            if ($probeExit -ne 0 -and ($probeOut -match "You must install \.NET" -or $probeOut -match "Microsoft\.NETCore\.App")) {
                Add-Warning "Check 3 skipped: WolvenKit.CLI.exe requires .NET 10 x64 runtime (not installed in current environment)."
            } elseif ($probeExit -ne 0) {
                Add-Warning "Check 3 skipped: WolvenKit.CLI.exe probe returned exit $probeExit ($($probeOut.Trim()))."
            } else {
                $WkitOutDir = Join-Path $TempRoot "wkit_out"
                if (Test-Path -LiteralPath $WkitOutDir) {
                    Remove-Item -LiteralPath $WkitOutDir -Recurse -Force
                }
                New-Item -ItemType Directory -Path $WkitOutDir -Force | Out-Null

                # WolvenKit CLI 10.x uses 'convert deserialize <path> -o <outDir>' to cook CR2W JSON.
                $importOut = & $WkitCli convert deserialize $OnscreensPath -o $WkitOutDir 2>&1 | Out-String
                $importExit = $LASTEXITCODE
                if ($importExit -eq 0) {
                    Write-Pass "WolvenKit.CLI.exe CR2W deserialize smoke check succeeded into '$WkitOutDir'."
                } else {
                    Add-Failure "WolvenKit.CLI.exe CR2W deserialize failed (exit $importExit): $($importOut.Trim())"
                }

                # Check 3A: Cast Archive round-trip (rebecca.ent, rebecca_woman_small.rig, patched .workspot files)
                $CastArchivePath = Join-Path $ArchiveModDir "Edgerunners2076.archive"
                if (-not (Test-Path -LiteralPath $CastArchivePath)) {
                    Add-Failure "Missing packed cast archive '$CastArchivePath'."
                } else {
                    $RtCastDir = Join-Path $TempRoot "rt_cast"
                    $RtCastExt = Join-Path $RtCastDir "extract"
                    $RtCastJson = Join-Path $RtCastDir "json"
                    if (Test-Path -LiteralPath $RtCastDir) { Remove-Item -LiteralPath $RtCastDir -Recurse -Force }
                    New-Item -ItemType Directory -Path $RtCastExt, $RtCastJson -Force | Out-Null

                    $castUnbOut = & $WkitCli unbundle $CastArchivePath -o $RtCastExt -r "(rebecca\.ent|rebecca_woman_small\.rig|\.workspot)$" 2>&1 | Out-String
                    if ($LASTEXITCODE -ne 0) {
                        Add-Failure "Check 3A: WolvenKit unbundle of Edgerunners2076.archive failed (exit $LASTEXITCODE): $($castUnbOut.Trim())"
                    } else {
                        $expectedRebRig = "base\characters\appearances\edgerunners2076\rebecca_woman_small.rig"
                        $womanBaseRig = "base\characters\base_entities\woman_base\woman_base.rig"

                        # 1) rebecca.ent root rig
                        $rebEntFiles = @(Get-ChildItem -LiteralPath $RtCastExt -Recurse -Filter "rebecca.ent" -File -ErrorAction SilentlyContinue)
                        if ($rebEntFiles.Count -eq 0) {
                            Add-Failure "Check 3A: rebecca.ent not found in Edgerunners2076.archive."
                        } else {
                            $null = & $WkitCli convert serialize $rebEntFiles[0].FullName -o $RtCastJson 2>&1
                            $rebEntJsonPath = Join-Path $RtCastJson "rebecca.ent.json"
                            if (-not (Test-Path -LiteralPath $rebEntJsonPath)) {
                                Add-Failure "Check 3A: failed to serialize rebecca.ent."
                            } else {
                                $rebEntObj = Get-Content -LiteralPath $rebEntJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
                                $rootComp = $null
                                foreach ($c in @($rebEntObj.Data.RootChunk.components)) {
                                    if ($null -ne $c -and $null -ne $c.PSObject.Properties["name"] -and $null -ne $c.name -and [string]$c.name.'$value' -eq "root") {
                                        $rootComp = $c
                                        break
                                    }
                                }
                                $actualRig = if ($null -ne $rootComp -and $null -ne $rootComp.PSObject.Properties["rig"] -and $null -ne $rootComp.rig -and $null -ne $rootComp.rig.DepotPath) { [string]$rootComp.rig.DepotPath.'$value' } else { "" }
                                if ($actualRig -ne $expectedRebRig) {
                                    Add-Failure "Check 3A: rebecca.ent root rig mismatch (expected '$expectedRebRig', got '$actualRig')."
                                } else {
                                    Write-Pass "Check 3A: rebecca.ent root rig verified ('$actualRig')."
                                }
                            }
                        }

                        # 2) rebecca_woman_small.rig ragdoll / parts / IK / retargets / extraTracks
                        $rebRigFiles = @(Get-ChildItem -LiteralPath $RtCastExt -Recurse -Filter "rebecca_woman_small.rig" -File -ErrorAction SilentlyContinue)
                        if ($rebRigFiles.Count -eq 0) {
                            Add-Failure "Check 3A: rebecca_woman_small.rig not found in Edgerunners2076.archive."
                        } else {
                            $null = & $WkitCli convert serialize $rebRigFiles[0].FullName -o $RtCastJson 2>&1
                            $rebRigJsonPath = Join-Path $RtCastJson "rebecca_woman_small.rig.json"
                            if (-not (Test-Path -LiteralPath $rebRigJsonPath)) {
                                Add-Failure "Check 3A: failed to serialize rebecca_woman_small.rig."
                            } else {
                                $rigRoot = (Get-Content -LiteralPath $rebRigJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json).Data.RootChunk
                                $nRagDesc = @($rigRoot.ragdollDesc).Count
                                $nRagNames = @($rigRoot.ragdollNames).Count
                                $nParts = @($rigRoot.parts).Count
                                $nIk = @($rigRoot.ikSetups).Count
                                $nRetargets = @($rigRoot.retargets).Count
                                $nExtra = @($rigRoot.rigExtraTracks).Count
                                if ($nRagDesc -lt 22 -or $nRagNames -lt 22 -or $nParts -lt 37 -or $nIk -lt 3 -or $nRetargets -lt 1 -or $nExtra -lt 24) {
                                    Add-Failure "Check 3A: rebecca_woman_small.rig incomplete (ragdollDesc=$nRagDesc, ragdollNames=$nRagNames, parts=$nParts, ikSetups=$nIk, retargets=$nRetargets, rigExtraTracks=$nExtra)."
                                } else {
                                    Write-Pass "Check 3A: rebecca_woman_small.rig verified (ragdollDesc=$nRagDesc, ragdollNames=$nRagNames, parts=$nParts, ikSetups=$nIk, retargets=$nRetargets, rigExtraTracks=$nExtra)."
                                }
                            }
                        }

                        # 3) Patched .workspot finalAnimsets[]
                        $wsFiles = @(Get-ChildItem -LiteralPath $RtCastExt -Recurse -Filter "*.workspot" -File -ErrorAction SilentlyContinue)
                        $requiredWs = @(
                            "enemy_grapple_workspot.workspot",
                            "stealth_takedown_target.workspot",
                            "enemy_kill_choice_workspot.workspot",
                            "enemy_spare_choice_workspot.workspot",
                            "enemy_instant_takedown.workspot"
                        )
                        $wsNames = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
                        $wsBad = New-Object System.Collections.Generic.List[string]
                        foreach ($wsf in $wsFiles) {
                            $wsNames.Add($wsf.Name) | Out-Null
                            $relParent = Split-Path -Path $wsf.FullName.Substring($RtCastExt.Length).TrimStart('\') -Parent
                            $wsOutDir = if ([string]::IsNullOrEmpty($relParent)) { $RtCastJson } else { Join-Path $RtCastJson $relParent }
                            if (-not (Test-Path -LiteralPath $wsOutDir)) { New-Item -ItemType Directory -Path $wsOutDir -Force | Out-Null }
                            $wsJsonOut = Join-Path $wsOutDir ($wsf.Name + ".json")
                            if (Test-Path -LiteralPath $wsJsonOut) { Remove-Item -LiteralPath $wsJsonOut -Force }
                            $null = & $WkitCli convert serialize $wsf.FullName -o $wsOutDir 2>&1
                            if (-not (Test-Path -LiteralPath $wsJsonOut)) {
                                $wsBad.Add("$($wsf.Name)(serialize failed)") | Out-Null
                                continue
                            }
                            $wsObj = Get-Content -LiteralPath $wsJsonOut -Raw -Encoding UTF8 | ConvertFrom-Json
                            $animsets = @($wsObj.Data.RootChunk.workspotTree.Data.finalAnimsets)
                            $hasWb = $false
                            $hasReb = $false
                            foreach ($as in $animsets) {
                                if ($null -ne $as -and $null -ne $as.PSObject.Properties["rig"] -and $null -ne $as.rig -and $null -ne $as.rig.DepotPath) {
                                    $rVal = [string]$as.rig.DepotPath.'$value'
                                    if ($rVal -eq $womanBaseRig) { $hasWb = $true }
                                    if ($rVal -eq $expectedRebRig) { $hasReb = $true }
                                }
                            }
                            if (-not ($hasWb -and $hasReb)) {
                                $wsBad.Add("$($wsf.Name)(woman_base=$hasWb,rebecca_small=$hasReb)") | Out-Null
                            }
                        }
                        foreach ($reqName in $requiredWs) {
                            if (-not $wsNames.Contains($reqName)) {
                                $wsBad.Add("MISSING:$reqName") | Out-Null
                            }
                        }
                        if ($wsFiles.Count -eq 0) {
                            Add-Failure "Check 3A: no .workspot files found in Edgerunners2076.archive."
                        } elseif ($wsBad.Count -gt 0) {
                            Add-Failure "Check 3A: .workspot finalAnimsets[] check failed: $($wsBad -join ', ')."
                        } else {
                            Write-Pass "Check 3A: all $($wsFiles.Count) bundled .workspot files verified (5 required takedowns present, rebecca_woman_small.rig + woman_base.rig in finalAnimsets[])."
                        }
                    }
                }

                # Check 3B: Journal Archive round-trip (*.streamingsector variantIndices & *.streamingblock rldGridCell)
                $JournalArchivePath = Join-Path $ArchiveModDir "Edgerunners2076_Journal.archive"
                if (-not (Test-Path -LiteralPath $JournalArchivePath)) {
                    Add-Failure "Missing packed journal archive '$JournalArchivePath'."
                } else {
                    $RtJournalDir = Join-Path $TempRoot "rt_journal"
                    $RtJournalExt = Join-Path $RtJournalDir "extract"
                    $RtJournalJson = Join-Path $RtJournalDir "json"
                    if (Test-Path -LiteralPath $RtJournalDir) { Remove-Item -LiteralPath $RtJournalDir -Recurse -Force }
                    New-Item -ItemType Directory -Path $RtJournalExt, $RtJournalJson -Force | Out-Null

                    $jUnbOut = & $WkitCli unbundle $JournalArchivePath -o $RtJournalExt -r "\.streaming(sector|block)$" 2>&1 | Out-String
                    if ($LASTEXITCODE -ne 0) {
                        Add-Failure "Check 3B: WolvenKit unbundle of Edgerunners2076_Journal.archive failed (exit $LASTEXITCODE): $($jUnbOut.Trim())"
                    } else {
                        $sectorFiles = @(Get-ChildItem -LiteralPath $RtJournalExt -Recurse -Filter "*.streamingsector" -File -ErrorAction SilentlyContinue)
                        $blockFiles = @(Get-ChildItem -LiteralPath $RtJournalExt -Recurse -Filter "*.streamingblock" -File -ErrorAction SilentlyContinue)
                        $sectorBad = New-Object System.Collections.Generic.List[string]
                        foreach ($sf in $sectorFiles) {
                            $relParent = Split-Path -Path $sf.FullName.Substring($RtJournalExt.Length).TrimStart('\') -Parent
                            $sfOutDir = if ([string]::IsNullOrEmpty($relParent)) { $RtJournalJson } else { Join-Path $RtJournalJson $relParent }
                            if (-not (Test-Path -LiteralPath $sfOutDir)) { New-Item -ItemType Directory -Path $sfOutDir -Force | Out-Null }
                            $null = & $WkitCli convert serialize $sf.FullName -o $sfOutDir 2>&1
                            $sfJson = Join-Path $sfOutDir ($sf.Name + ".json")
                            if (-not (Test-Path -LiteralPath $sfJson)) {
                                $sectorBad.Add("$($sf.Name)(serialize failed)") | Out-Null
                                continue
                            }
                            $sRoot = (Get-Content -LiteralPath $sfJson -Raw -Encoding UTF8 | ConvertFrom-Json).Data.RootChunk
                            $vIdx = @(if ($null -ne $sRoot.PSObject.Properties["variantIndices"] -and $null -ne $sRoot.variantIndices) { $sRoot.variantIndices })
                            $vNodes = @(if ($null -ne $sRoot.PSObject.Properties["variantNodes"] -and $null -ne $sRoot.variantNodes) { $sRoot.variantNodes })
                            $pNodes = @(if ($null -ne $sRoot.PSObject.Properties["persistentNodes"] -and $null -ne $sRoot.persistentNodes) { $sRoot.persistentNodes })
                            $nData = @(if ($null -ne $sRoot.PSObject.Properties["nodeData"] -and $null -ne $sRoot.nodeData -and $null -ne $sRoot.nodeData.PSObject.Properties["Data"] -and $null -ne $sRoot.nodeData.Data) { $sRoot.nodeData.Data })
                            $variantsOk = $true
                            if ($null -ne $sRoot.PSObject.Properties["variants"] -and $null -ne $sRoot.variants -and @($sRoot.variants).Count -ne 0) { $variantsOk = $false }
                            $vIdxOk = ($vIdx.Count -eq 1 -and [int]$vIdx[0] -eq 0)
                            if (-not ($variantsOk -and $vIdxOk -and $vNodes.Count -eq 0 -and $pNodes.Count -gt 0 -and $pNodes.Count -eq $nData.Count)) {
                                $sectorBad.Add("$($sf.Name)(variantIndices=[$($vIdx -join ',')],variantNodes=$($vNodes.Count),persistentNodes=$($pNodes.Count),nodeData=$($nData.Count))") | Out-Null
                            }
                        }
                        if ($sectorFiles.Count -eq 0) {
                            Add-Failure "Check 3B: no .streamingsector files found in Edgerunners2076_Journal.archive."
                        } elseif ($sectorBad.Count -gt 0) {
                            Add-Failure "Check 3B: .streamingsector check failed: $($sectorBad -join ', ')."
                        } else {
                            Write-Pass "Check 3B: all $($sectorFiles.Count) .streamingsector files verified (variantIndices=@(0), variantNodes=0, persistentNodes==nodeData)."
                        }

                        $expectedBlocks = @{
                            "edgerunners2076_afterlife.streamingblock"    = @{ rldGridCell = 8425321; category = ""; depot = "edgerunners2076\world\edgerunners2076_afterlife.streamingsector" }
                            "edgerunners2076_sunset_motel.streamingblock" = @{ rldGridCell = 8425322; category = ""; depot = "edgerunners2076\world\edgerunners2076_sunset_motel.streamingsector" }
                            "edgerunners2076_h10_desk.streamingblock"       = @{ rldGridCell = 8491882; category = "Exterior"; depot = "edgerunners2076\world\edgerunners2076_h10_desk.streamingsector" }
                            "edgerunners2076_steve_stairs.streamingblock"   = @{ rldGridCell = 8491884; category = ""; depot = "edgerunners2076\world\edgerunners2076_steve_stairs.streamingsector" }
                            "edgerunners2076_corpo_trauma_av.streamingblock" = @{ rldGridCell = 8491885; category = "Exterior"; depot = "edgerunners2076\world\edgerunners2076_corpo_trauma_av.streamingsector" }
                        }
                        $seenBlocks = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
                        $blockBad = New-Object System.Collections.Generic.List[string]
                        foreach ($bf in $blockFiles) {
                            $seenBlocks.Add($bf.Name) | Out-Null
                            $relParent = Split-Path -Path $bf.FullName.Substring($RtJournalExt.Length).TrimStart('\') -Parent
                            $bfOutDir = if ([string]::IsNullOrEmpty($relParent)) { $RtJournalJson } else { Join-Path $RtJournalJson $relParent }
                            if (-not (Test-Path -LiteralPath $bfOutDir)) { New-Item -ItemType Directory -Path $bfOutDir -Force | Out-Null }
                            $null = & $WkitCli convert serialize $bf.FullName -o $bfOutDir 2>&1
                            $bfJson = Join-Path $bfOutDir ($bf.Name + ".json")
                            if (-not (Test-Path -LiteralPath $bfJson)) {
                                $blockBad.Add("$($bf.Name)(serialize failed)") | Out-Null
                                continue
                            }
                            $bRoot = (Get-Content -LiteralPath $bfJson -Raw -Encoding UTF8 | ConvertFrom-Json).Data.RootChunk
                            $descs = @($bRoot.descriptors)
                            if ($descs.Count -eq 0) {
                                $blockBad.Add("$($bf.Name)(zero descriptors)") | Out-Null
                                continue
                            }
                            $d0 = $descs[0]
                            $oup = if ($null -ne $d0.blockIndex) { [string]$d0.blockIndex.oup } else { "" }
                            $cell = if ($null -ne $d0.blockIndex) { [int]$d0.blockIndex.rldGridCell } else { -1 }
                            $cat = [string]$d0.category
                            $dDepot = if ($null -ne $d0.data -and $null -ne $d0.data.DepotPath) { [string]$d0.data.DepotPath.'$value' } else { "" }
                            $dVars = @($d0.variants).Count
                            if ($oup -ne "Base" -or $dVars -ne 0) {
                                $blockBad.Add("$($bf.Name)(oup=$oup,variants=$dVars)") | Out-Null
                            }
                            if ($expectedBlocks.ContainsKey($bf.Name)) {
                                $exp = $expectedBlocks[$bf.Name]
                                if ($cell -ne $exp.rldGridCell) {
                                    $blockBad.Add("$($bf.Name)(rldGridCell=$cell,expected=$($exp.rldGridCell))") | Out-Null
                                }
                                if (-not [string]::IsNullOrEmpty($exp.category) -and $cat -ne $exp.category) {
                                    $blockBad.Add("$($bf.Name)(category=$cat,expected=$($exp.category))") | Out-Null
                                }
                                if ($dDepot -ne $exp.depot) {
                                    $blockBad.Add("$($bf.Name)(depot=$dDepot,expected=$($exp.depot))") | Out-Null
                                }
                            }
                        }
                        foreach ($reqBlock in $expectedBlocks.Keys) {
                            if (-not $seenBlocks.Contains($reqBlock)) {
                                $blockBad.Add("MISSING:$reqBlock") | Out-Null
                            }
                        }
                        if ($blockFiles.Count -eq 0) {
                            Add-Failure "Check 3B: no .streamingblock files found in Edgerunners2076_Journal.archive."
                        } elseif ($blockBad.Count -gt 0) {
                            Add-Failure "Check 3B: .streamingblock check failed: $($blockBad -join ', ')."
                        } else {
                            Write-Pass "Check 3B: all $($blockFiles.Count) .streamingblock files verified (Base oup, expected rldGridCell/category/depot)."
                        }
                    }

                    # Check 3C: Audio bank size (70,843,579 B) + Voice pack archive round-trip (61 WEMs @ 0x60 + 63 LocKeys)
                    $audioArch = Join-Path $ArchiveModDir "Edgerunners2076_Audio.archive"
                    if (-not (Test-Path -LiteralPath $audioArch)) {
                        Add-Failure "Check 3C: missing '$audioArch'."
                    } else {
                        $rtAudioExt = Join-Path $TempRoot "audio_ext"
                        if (Test-Path -LiteralPath $rtAudioExt) { Remove-Item -LiteralPath $rtAudioExt -Recurse -Force }
                        New-Item -ItemType Directory -Path $rtAudioExt -Force | Out-Null
                        $null = & $WkitCli unbundle $audioArch -o $rtAudioExt -r "cp_music\.bnk$" 2>&1
                        $extBnk = Join-Path $rtAudioExt "base\sound\soundbanks\cp_music.bnk"
                        if (-not (Test-Path -LiteralPath $extBnk)) {
                            Add-Failure "Check 3C: failed to extract cp_music.bnk from Edgerunners2076_Audio.archive."
                        } else {
                            $bnkLen = (Get-Item -LiteralPath $extBnk).Length
                            if ($bnkLen -ne 70843579L) {
                                Add-Failure "Check 3C: cp_music.bnk size mismatch ($bnkLen B != 70843579 B)."
                            } else {
                                Write-Pass "Check 3C: Edgerunners2076_Audio.archive cp_music.bnk exact size verified (70,843,579 B)."
                            }
                        }
                        if (Test-Path -LiteralPath $rtAudioExt) { Remove-Item -LiteralPath $rtAudioExt -Recurse -Force -ErrorAction SilentlyContinue }
                    }

                    $voicePackTargets = @(
                        @{ Name = "FrenchVanilla"; Path = (Join-Path $ArchiveModDir "Edgerunners2076_Voices_FrenchVanilla.archive"); Required = $true },
                        @{ Name = "Chatterbox";    Path = (Join-Path $RepoRoot "optional_voice_packs\Edgerunners2076_Voices_Chatterbox.archive"); Required = $false }
                    )
                    foreach ($vp in $voicePackTargets) {
                        if (-not (Test-Path -LiteralPath $vp.Path)) {
                            if ($vp.Required) {
                                Add-Failure "Check 3C: missing required voice pack archive '$($vp.Path)'."
                            }
                            continue
                        }
                        $rtVpExt = Join-Path $TempRoot ("vp_" + $vp.Name)
                        $rtVpJson = Join-Path $TempRoot ("vp_json_" + $vp.Name)
                        if (Test-Path -LiteralPath $rtVpExt) { Remove-Item -LiteralPath $rtVpExt -Recurse -Force }
                        if (Test-Path -LiteralPath $rtVpJson) { Remove-Item -LiteralPath $rtVpJson -Recurse -Force }
                        New-Item -ItemType Directory -Path $rtVpExt, $rtVpJson -Force | Out-Null
                        $null = & $WkitCli unbundle $vp.Path -o $rtVpExt 2>&1

                        $vpBad = New-Object System.Collections.Generic.List[string]
                        for ($slotId = 207600001; $slotId -le 207600061; $slotId++) {
                            $wPath = Join-Path $rtVpExt "base\sound\soundbanks\media\${slotId}.wem"
                            if (-not (Test-Path -LiteralPath $wPath)) {
                                $vpBad.Add("MISSING:${slotId}.wem") | Out-Null
                                continue
                            }
                            $bytes = [System.IO.File]::ReadAllBytes($wPath)
                            if ($bytes.Length -lt 0x64) {
                                $vpBad.Add("${slotId}.wem(tooSmall)") | Out-Null
                                continue
                            }
                            $riffStr = [System.Text.Encoding]::ASCII.GetString($bytes, 0, 4)
                            $waveStr = [System.Text.Encoding]::ASCII.GetString($bytes, 8, 4)
                            $dataStr = [System.Text.Encoding]::ASCII.GetString($bytes, 0x58, 4)
                            $dataSz = [System.BitConverter]::ToUInt32($bytes, 0x5C)
                            if ($riffStr -ne "RIFF" -or $waveStr -ne "WAVE" -or $dataStr -ne "data" -or $dataSz -eq 0 -or ($dataSz % 4) -ne 0 -or (0x60L + $dataSz) -ne $bytes.Length) {
                                $vpBad.Add("${slotId}.wem(badHeader)") | Out-Null
                            }
                        }

                        $extVoLoc = Join-Path $rtVpExt "edgerunners2076\localization\en-us\onscreens_voice.json"
                        if (-not (Test-Path -LiteralPath $extVoLoc)) {
                            $vpBad.Add("MISSING:onscreens_voice.json") | Out-Null
                        } else {
                            $null = & $WkitCli convert serialize $extVoLoc -o $rtVpJson 2>&1
                            $voJsonFile = Join-Path $rtVpJson "onscreens_voice.json.json"
                            if (-not (Test-Path -LiteralPath $voJsonFile)) {
                                $vpBad.Add("onscreens_voice.json(serializeFailed)") | Out-Null
                            } else {
                                $voObj = Get-Content -LiteralPath $voJsonFile -Raw -Encoding UTF8 | ConvertFrom-Json
                                $voEntries = @($voObj.Data.RootChunk.root.Data.entries)
                                if ($voEntries.Count -ne 63) {
                                    $vpBad.Add("onscreens_voice.json(count=$($voEntries.Count)!=63)") | Out-Null
                                }
                                $voKeySet = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)
                                foreach ($ve in $voEntries) {
                                    if ([string]$ve.primaryKey -ne "0" -or [string]::IsNullOrWhiteSpace([string]$ve.femaleVariant)) {
                                        $vpBad.Add("badEntry:$($ve.secondaryKey)") | Out-Null
                                    }
                                    $voKeySet.Add([string]$ve.secondaryKey) | Out-Null
                                }
                                foreach ($reqVk in $scriptVoiceKeys) {
                                    if (-not $voKeySet.Contains($reqVk)) {
                                        $vpBad.Add("missingScriptKey:$reqVk") | Out-Null
                                    }
                                }
                            }
                        }

                        if ($vpBad.Count -gt 0) {
                            Add-Failure "Check 3C ($($vp.Name)): $($vpBad -join ', ')."
                        } else {
                            Write-Pass "Check 3C ($($vp.Name)): 61 RIFF/WAVE 0x60-aligned AkPCM .wem files + 63 onscreens_voice.json entries (100% script key parity) verified."
                        }
                        if (Test-Path -LiteralPath $rtVpExt) { Remove-Item -LiteralPath $rtVpExt -Recurse -Force -ErrorAction SilentlyContinue }
                        if (Test-Path -LiteralPath $rtVpJson) { Remove-Item -LiteralPath $rtVpJson -Recurse -Force -ErrorAction SilentlyContinue }
                    }
                }
            }
        } finally {
            $ErrorActionPreference = $prevEap
            $env:DOTNET_ROOT = $prevDotnetRoot
            if (Test-Path -LiteralPath $TempRoot) {
                Remove-Item -LiteralPath $TempRoot -Recurse -Force -ErrorAction SilentlyContinue
            }
        }
    }
}

if (Test-Path -LiteralPath $TempRoot) {
    Remove-Item -LiteralPath $TempRoot -Recurse -Force -ErrorAction SilentlyContinue
}

# -----------------------------------------------------------------------------
# Check 4: Targeted-Test & Scenario Catalog Parity
# -----------------------------------------------------------------------------
Write-Host "`n--- Check 4: Targeted-Test & Scenario Catalog Parity ---"
$ScenariosLuaPath = Join-Path $RepoRoot "tools\cet_dev_harness\scenarios.lua"
$TargetedPs1Path = Join-Path $RepoRoot "tools\run_targeted_tests.ps1"
$LiveTestsPs1Path = Join-Path $RepoRoot "tools\run_live_tests.ps1"

$catalogSet = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)
if (-not (Test-Path -LiteralPath $ScenariosLuaPath)) {
    Add-Failure "Check 4: Missing '$ScenariosLuaPath'."
} else {
    $scLuaText = Get-Content -LiteralPath $ScenariosLuaPath -Raw -Encoding UTF8
    $catMatch = [regex]::Match($scLuaText, 'Scenarios\.catalog\s*=\s*\{(?<body>[\s\S]*?)\r?\n\}')
    if (-not $catMatch.Success) {
        Add-Failure "Check 4: Could not locate Scenarios.catalog in scenarios.lua."
    } else {
        foreach ($cm in [regex]::Matches($catMatch.Groups['body'].Value, '^\s*([a-z0-9_]+)\s*=\s*\{', [System.Text.RegularExpressions.RegexOptions]::Multiline)) {
            $catalogSet.Add($cm.Groups[1].Value) | Out-Null
        }
    }
}

if ($catalogSet.Count -gt 0 -and (Test-Path -LiteralPath $TargetedPs1Path) -and (Test-Path -LiteralPath $LiveTestsPs1Path)) {
    $targetedText = Get-Content -LiteralPath $TargetedPs1Path -Raw -Encoding UTF8
    $liveText = Get-Content -LiteralPath $LiveTestsPs1Path -Raw -Encoding UTF8

    # 4a. Every r6/scripts/Edgerunners2076/*.reds file must match a live-batch rule in run_targeted_tests.ps1
    $targetedRules = New-Object System.Collections.Generic.List[string]
    foreach ($rm in [regex]::Matches($targetedText, 'if\s*\(\$fl\s+-match\s+"([^"]+)"\)\s*\{\s*\r?\n\s*Add-BatchScenarios')) {
        $targetedRules.Add($rm.Groups[1].Value) | Out-Null
    }
    $unmappedReds = New-Object System.Collections.Generic.List[string]
    foreach ($rf in @(Get-ChildItem -LiteralPath (Join-Path $RepoRoot "r6\scripts\Edgerunners2076") -Filter "*.reds" -File)) {
        $relLower = ("r6/scripts/edgerunners2076/" + $rf.Name).ToLowerInvariant()
        $matchedAny = $false
        foreach ($rulePat in $targetedRules) {
            if ($relLower -match $rulePat) {
                $matchedAny = $true
                break
            }
        }
        if (-not $matchedAny) {
            $unmappedReds.Add($rf.Name) | Out-Null
        }
    }
    if ($unmappedReds.Count -gt 0) {
        Add-Failure "Check 4a: REDscript file(s) missing live-batch rule in run_targeted_tests.ps1: $($unmappedReds -join ', ')."
    } else {
        Write-Pass "Check 4a: All r6/scripts/Edgerunners2076/*.reds files map to live-batch rules in run_targeted_tests.ps1."
    }

    # 4b. Every scenario referenced in run_targeted_tests.ps1 and run_live_tests.ps1 must exist in Scenarios.catalog
    $unknownScenarios = New-Object System.Collections.Generic.List[string]
    foreach ($bm in [regex]::Matches($targetedText, '-Scenarios\s+@\(([^)]+)\)')) {
        foreach ($sm in [regex]::Matches($bm.Groups[1].Value, '"([a-z0-9_]+)"')) {
            $scName = $sm.Groups[1].Value
            if (-not $catalogSet.Contains($scName)) {
                $unknownScenarios.Add("run_targeted_tests.ps1:$scName") | Out-Null
            }
        }
    }
    $destMapMatch = [regex]::Match($liveText, '\$ScenarioDestructiveMap\s*=\s*@\{(?<body>[\s\S]*?)\r?\n\}')
    if ($destMapMatch.Success) {
        foreach ($dm in [regex]::Matches($destMapMatch.Groups['body'].Value, '"([a-z0-9_]+)"\s*=')) {
            $scName = $dm.Groups[1].Value
            if (-not $catalogSet.Contains($scName)) {
                $unknownScenarios.Add("run_live_tests.ps1(DestructiveMap):$scName") | Out-Null
            }
        }
    }
    $suiteFnMatch = [regex]::Match($liveText, 'function\s+Get-SuiteScenarios\s*\{(?<body>[\s\S]*?)\r?\n\}')
    if ($suiteFnMatch.Success) {
        foreach ($retm in [regex]::Matches($suiteFnMatch.Groups['body'].Value, 'return\s+@\(([\s\S]*?)\)')) {
            foreach ($sm in [regex]::Matches($retm.Groups[1].Value, '"([a-z0-9_]+)"')) {
                $scName = $sm.Groups[1].Value
                if (-not $catalogSet.Contains($scName)) {
                    $unknownScenarios.Add("run_live_tests.ps1(Suite):$scName") | Out-Null
                }
            }
        }
    }
    if ($unknownScenarios.Count -gt 0) {
        Add-Failure "Check 4b: Unknown scenario(s) not in Scenarios.catalog: $(($unknownScenarios | Select-Object -Unique) -join ', ')."
    } else {
        Write-Pass "Check 4b: All scenarios in run_targeted_tests.ps1 and run_live_tests.ps1 exist in Scenarios.catalog ($($catalogSet.Count) scenarios)."
    }
}

Write-Host "`n=== Check 5: Shared Repo Hygiene & Size-Ratchet Gate ==="
$hygieneScript = Join-Path $RepoRoot "tools\check_repo_hygiene.ps1"
if (-not (Test-Path -LiteralPath $hygieneScript)) {
    Add-Failure "Check 5: Missing repo hygiene shim at $hygieneScript."
} else {
    $prevEapH = $ErrorActionPreference
    try {
        $ErrorActionPreference = "Continue"
        $hygieneOut = & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $hygieneScript -RepoRoot $RepoRoot 2>&1 | Out-String
        $hygieneCode = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $prevEapH
    }
    if ($hygieneCode -ne 0) {
        Add-Failure ("Check 5: Repo hygiene gate failed (exit {0}): {1}" -f $hygieneCode, $hygieneOut.Trim())
    } else {
        $summaryLine = ($hygieneOut -split "`r?`n" | Where-Object { -not [string]::IsNullOrWhiteSpace($_) } | Select-Object -Last 1)
        Write-Pass ("Check 5: Repo hygiene gate passed ({0})." -f $summaryLine)
    }
}

Write-Host "`n=== Summary ==="
if ($Failures.Count -gt 0) {
    Write-Host "Verification FAILED with $($Warnings.Count) warning(s) and $($Failures.Count) error(s)." -ForegroundColor Red
    exit 1
}

if ($Warnings.Count -gt 0) {
    Write-Host "Completed with $($Warnings.Count) warning(s) and 0 errors." -ForegroundColor Yellow
} else {
    Write-Host "Completed with 0 warnings and 0 errors." -ForegroundColor Green
}
Write-Host "ALL PHASE 1 CHECKS PASSED." -ForegroundColor Green
exit 0
