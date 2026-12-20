param(
    [switch]$RunNegativeCompileTest,
    [switch]$WolvenKitCheck,
    [string]$GameDir = "C:\Program Files (x86)\Steam\steamapps\common\Cyberpunk 2077"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$TempRoot = Join-Path $env:TEMP "cb2076_verify"
$Failures = New-Object System.Collections.Generic.List[string]

function Add-Failure {
    param([string]$Message)
    Write-Host "[FAIL] $Message" -ForegroundColor Red
    $script:Failures.Add($Message) | Out-Null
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
$StructNewPattern = '\bnew\s+(Vector[234]|EulerAngles|Quaternion|WorldPosition|WorldTransform|MountingSlotId|AIPositionSpec|MappinData|ListChoiceHubData|ListChoiceData|DialogChoiceHubs|SimpleScreenMessage|EntityID|StatsObjectID|ItemID|DelayID|GameTime|SHitStatusEffect|SItemStack|NodeRef)\s*\('
$MigrationHits = New-Object System.Collections.Generic.List[string]
Get-ChildItem -LiteralPath (Join-Path $RepoRoot "r6\scripts\Edgerunners2076") -Filter "*.reds" | ForEach-Object {
    $lines = Get-Content -LiteralPath $_.FullName
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $line = $lines[$i]
        if ($line -match '^\s*//') { continue }
        if ($line -match $StructNewPattern) {
            $MigrationHits.Add("$($_.Name):$($i + 1) struct 'new' triggers REDscript 1.0.5 migration popup -> $($line.Trim())") | Out-Null
        }
        if ($line -match '^\s*(private|protected)?\s*enum\s+\w+') {
            $MigrationHits.Add("$($_.Name):$($i + 1) non-public enum can trigger REDscript 1.0.5 migration popup -> $($line.Trim())") | Out-Null
        }
    }
}
if ($MigrationHits.Count -gt 0) {
    foreach ($hit in $MigrationHits) { Add-Failure $hit }
    Write-Host "`nAborting before scc_compile to avoid blocking REDscript migration popup." -ForegroundColor Red
    exit 1
} else {
    Write-Pass "Zero struct 'new' calls or non-public enums across r6/scripts/Edgerunners2076/*.reds."
}

# -----------------------------------------------------------------------------
# Check 1: Shadow-Root 2.51 REDscript Compilation via scc_lib.dll (Non-Mutating)
# -----------------------------------------------------------------------------
Write-Host "`n--- Check 1: Shadow-Root 2.51 REDscript Compile ---"

$SccLibPath = Join-Path $GameDir "engine\tools\scc_lib.dll"
$VanillaBackupCachePath = Join-Path $GameDir "r6\cache\final.redscripts.bk"
$VanillaCachePath = if (Test-Path -LiteralPath $VanillaBackupCachePath) { $VanillaBackupCachePath } else { Join-Path $GameDir "r6\cache\final.redscripts" }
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

# ArchiveXL .xl path check & no loose JSON in archive/pc/mod
if (-not (Test-Path -LiteralPath $XlPath)) {
    Add-Failure "Missing '$XlPath'."
} else {
    $xlText = Get-Content -LiteralPath $XlPath -Raw
    $expectedRel = "edgerunners2076\localization\en-us\onscreens.json"
    $expectedJournalRel = "edgerunners2076\journal\edgerunners2076.journal"
    if ($xlText -notmatch [regex]::Escape($expectedRel)) {
        Add-Failure "edgerunners2076.xl does not reference '$expectedRel'."
    } else {
        Write-Pass "archive/pc/mod/edgerunners2076.xl matches source/archive/$expectedRel."
    }
    if ($xlText -notmatch [regex]::Escape($expectedJournalRel)) {
        Add-Failure "edgerunners2076.xl does not reference '$expectedJournalRel'."
    } else {
        Write-Pass "archive/pc/mod/edgerunners2076.xl registers journal '$expectedJournalRel'."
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

# Fact registry parity & zero-persistent invariant across ALL r6/scripts/Edgerunners2076/*.reds
$redsFiles = @(Get-ChildItem -LiteralPath $ScriptsModDir -Filter "*.reds" -File -ErrorAction SilentlyContinue)
if ($redsFiles.Count -gt 0 -and (Test-Path -LiteralPath $ArchDocPath)) {
    $docText = Get-Content -LiteralPath $ArchDocPath -Raw
    $uniqueFacts = New-Object 'System.Collections.Generic.HashSet[string]'
    $missingFacts = New-Object System.Collections.Generic.List[string]
    $persistentHits = New-Object System.Collections.Generic.List[string]

    foreach ($rf in $redsFiles) {
        $redsText = Get-Content -LiteralPath $rf.FullName -Raw
        $factMatches = [regex]::Matches($redsText, 'n"(edgerunners_[a-z0-9_]+)"')
        foreach ($m in $factMatches) {
            $f = $m.Groups[1].Value
            if ($uniqueFacts.Add($f)) {
                if ($docText -notmatch [regex]::Escape($f)) {
                    $missingFacts.Add($f) | Out-Null
                }
            }
        }
        if ($redsText -match '(?m)^\s*(private|protected|public)?\s*persistent\s+let\b') {
            $persistentHits.Add($rf.Name) | Out-Null
        }
    }

    if ($uniqueFacts.Count -eq 0) {
        Add-Failure "No edgerunners_* facts found in '$ScriptsModDir'."
    } elseif ($missingFacts.Count -gt 0) {
        Add-Failure "Facts in .reds missing from docs/ARCHITECTURE.md: $($missingFacts -join ', ')."
    } else {
        Write-Pass "All $($uniqueFacts.Count) edgerunners_* facts across $($redsFiles.Count) .reds file(s) are documented in docs/ARCHITECTURE.md."
    }

    if ($persistentHits.Count -gt 0) {
        Add-Failure "Zero-persistent invariant violated in: $($persistentHits -join ', ')."
    } else {
        Write-Pass "Zero persistent fields verified across all $($redsFiles.Count) .reds file(s)."
    }
} else {
    Add-Failure "Missing .reds files in '$ScriptsModDir' or docs/ARCHITECTURE.md."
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
        Write-Skip "WolvenKit.CLI.exe not found at '$WkitCli'."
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
                Write-Skip "WolvenKit.CLI.exe requires .NET 10 x64 runtime (not installed in current environment)."
            } elseif ($probeExit -ne 0) {
                Write-Skip "WolvenKit.CLI.exe probe returned exit $probeExit ($($probeOut.Trim()))."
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
            }
        } finally {
            $ErrorActionPreference = $prevEap
            $env:DOTNET_ROOT = $prevDotnetRoot
        }
    }
}

Write-Host "`n=== Summary ==="
if ($Failures.Count -gt 0) {
    Write-Host "Verification FAILED with $($Failures.Count) error(s)." -ForegroundColor Red
    exit 1
}

Write-Host "ALL PHASE 1 CHECKS PASSED." -ForegroundColor Green
exit 0
