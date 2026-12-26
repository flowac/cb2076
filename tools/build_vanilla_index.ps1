param(
    [string]$GameDir = "",
    [string]$WkitCli = "",
    [string]$OutDir = ""
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
if ([string]::IsNullOrWhiteSpace($WkitCli)) {
    $WkitCli = Join-Path $RepoRoot "tools\WolvenKit.Console\WolvenKit.CLI.exe"
}
if ([string]::IsNullOrWhiteSpace($OutDir)) {
    $OutDir = Join-Path $RepoRoot "tools\refs\vanilla_index"
}

function Test-ValidGameDir {
    param([string]$Candidate)
    if ([string]::IsNullOrWhiteSpace($Candidate)) { return $false }
    if (-not (Test-Path -LiteralPath $Candidate -PathType Container)) { return $false }
    $poiArch = Join-Path $Candidate "archive\pc\content\basegame_3_nightcity.archive"
    $tweaksDir = Join-Path $Candidate "tools\redmod\tweaks"
    return ((Test-Path -LiteralPath $poiArch -PathType Leaf) -or (Test-Path -LiteralPath $tweaksDir -PathType Container))
}

function Resolve-Cp2077GameDir {
    param([string]$ExplicitDir)

    $candidates = New-Object System.Collections.Generic.List[string]

    if (-not [string]::IsNullOrWhiteSpace($ExplicitDir)) {
        if (Test-ValidGameDir $ExplicitDir) {
            return (Resolve-Path -LiteralPath $ExplicitDir).Path
        }
        throw "Provided -GameDir does not look like a Cyberpunk 2077 installation (missing basegame_3_nightcity.archive and tools\redmod\tweaks): '$ExplicitDir'."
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

    # Dynamic env-based common paths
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

    foreach ($drive in [System.IO.DriveInfo]::GetDrives()) {
        if ($drive.DriveType -eq [System.IO.DriveType]::Fixed -and $drive.IsReady) {
            $root = $drive.RootDirectory.FullName
            $candidates.Add((Join-Path $root "SteamLibrary\steamapps\common\Cyberpunk 2077"))
            $candidates.Add((Join-Path $root "Games\Cyberpunk 2077"))
        }
    }

    foreach ($cand in ($candidates | Select-Object -Unique)) {
        if (Test-ValidGameDir $cand) {
            return (Resolve-Path -LiteralPath $cand).Path
        }
    }

    throw "Could not auto-detect a Cyberpunk 2077 installation. Pass -GameDir '<path>' or set the CP2077_DIR environment variable."
}

$ResolvedGameDir = Resolve-Cp2077GameDir -ExplicitDir $GameDir
if (-not (Test-Path -LiteralPath $WkitCli -PathType Leaf)) {
    throw "Missing WolvenKit.CLI.exe at '$WkitCli'. Pass -WkitCli '<path>' or install WolvenKit.Console under tools\."
}

$PoiArchive = Join-Path $ResolvedGameDir "archive\pc\content\basegame_3_nightcity.archive"
$JournalArchive = Join-Path $ResolvedGameDir "archive\pc\content\basegame_4_gamedata.archive"
$TweaksRoot = Join-Path $ResolvedGameDir "tools\redmod\tweaks"

if (-not (Test-Path -LiteralPath $PoiArchive -PathType Leaf)) {
    throw "Missing '$PoiArchive' in detected game directory."
}
if (-not (Test-Path -LiteralPath $JournalArchive -PathType Leaf)) {
    throw "Missing '$JournalArchive' in detected game directory."
}
if (-not (Test-Path -LiteralPath $TweaksRoot -PathType Container)) {
    throw "Missing REDmod tweaks directory '$TweaksRoot'. Install the Cyberpunk 2077 REDmod DLC to index vanilla .tweak records."
}

$WorkDir = Join-Path $env:TEMP ("cb2076_vanilla_index_{0}_{1}" -f $PID, [guid]::NewGuid().ToString("N").Substring(0, 8))
$localDotnet = Join-Path $env:LOCALAPPDATA "Microsoft\dotnet"
$prevDotnetRoot = $env:DOTNET_ROOT
if ([string]::IsNullOrWhiteSpace($env:DOTNET_ROOT) -and (Test-Path -LiteralPath $localDotnet -PathType Container)) {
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

if (-not ("Cb2076VanillaIndexerV2" -as [type])) {
    Add-Type -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Text;
using System.Text.RegularExpressions;

public sealed class Cb2076PoiIndexStatsV2 {
    public int TotalPois { get; set; }
    public int MatchedPois { get; set; }
    public int VariantPopulatedPois { get; set; }
    public int JournalEntriesIndexed { get; set; }
}

public sealed class Cb2076TweakIndexStatsV2 {
    public int TotalRecords { get; set; }
    public int SectionCount { get; set; }
    public int FileCount { get; set; }
}

public static class Cb2076VanillaIndexerV2 {
    private sealed class JournalNode {
        public string Id;
        public string Variant;
        public List<JournalNode> Children;
    }

    private sealed class JournalMeta {
        public string Path;
        public string Id;
        public string Variant;
    }

    private sealed class FastJsonStream {
        private readonly StreamReader _sr;
        private readonly char[] _buf = new char[65536];
        private int _pos;
        private int _len;
        private readonly StringBuilder _sb = new StringBuilder(256);

        public FastJsonStream(StreamReader sr) {
            _sr = sr;
        }

        private int ReadChar() {
            if (_pos >= _len) {
                _len = _sr.Read(_buf, 0, _buf.Length);
                _pos = 0;
                if (_len == 0) return -1;
            }
            return _buf[_pos++];
        }

        private int PeekChar() {
            if (_pos >= _len) {
                _len = _sr.Read(_buf, 0, _buf.Length);
                _pos = 0;
                if (_len == 0) return -1;
            }
            return _buf[_pos];
        }

        public int SkipWsAndPeek() {
            while (true) {
                int c = PeekChar();
                if (c == -1) return -1;
                if (c == ' ' || c == '\t' || c == '\r' || c == '\n') {
                    ReadChar();
                } else {
                    return c;
                }
            }
        }

        public bool ExpectChar(char expected) {
            int c = SkipWsAndPeek();
            if (c != expected) return false;
            ReadChar();
            return true;
        }

        public string ReadString() {
            int c = SkipWsAndPeek();
            if (c != '"') throw new InvalidDataException("Expected '\"' in JSON stream.");
            ReadChar();
            _sb.Length = 0;
            while (true) {
                c = ReadChar();
                if (c == -1) throw new EndOfStreamException("Unterminated JSON string.");
                if (c == '"') return _sb.ToString();
                if (c == '\\') {
                    int esc = ReadChar();
                    if (esc == -1) throw new EndOfStreamException("Unterminated JSON escape.");
                    switch (esc) {
                        case '"': _sb.Append('"'); break;
                        case '\\': _sb.Append('\\'); break;
                        case '/': _sb.Append('/'); break;
                        case 'b': _sb.Append('\b'); break;
                        case 'f': _sb.Append('\f'); break;
                        case 'n': _sb.Append('\n'); break;
                        case 'r': _sb.Append('\r'); break;
                        case 't': _sb.Append('\t'); break;
                        case 'u': {
                            int code = 0;
                            for (int i = 0; i < 4; i++) {
                                int h = ReadChar();
                                code <<= 4;
                                if (h >= '0' && h <= '9') code |= (h - '0');
                                else if (h >= 'a' && h <= 'f') code |= (h - 'a' + 10);
                                else if (h >= 'A' && h <= 'F') code |= (h - 'A' + 10);
                            }
                            _sb.Append((char)code);
                            break;
                        }
                        default: _sb.Append((char)esc); break;
                    }
                } else {
                    _sb.Append((char)c);
                }
            }
        }

        public string ReadRawPrimitive() {
            int c = SkipWsAndPeek();
            if (c == '"') return ReadString();
            _sb.Length = 0;
            while (true) {
                c = PeekChar();
                if (c == -1 || c == ',' || c == '}' || c == ']' || c == ' ' || c == '\t' || c == '\r' || c == '\n') {
                    break;
                }
                _sb.Append((char)ReadChar());
            }
            return _sb.ToString();
        }

        public void SkipValue() {
            int c = SkipWsAndPeek();
            if (c == -1) return;
            if (c == '"') {
                ReadString();
                return;
            }
            if (c == '{' || c == '[') {
                int depth = 0;
                do {
                    int ch = ReadChar();
                    if (ch == -1) return;
                    if (ch == '"') {
                        while (true) {
                            int sc = ReadChar();
                            if (sc == -1) return;
                            if (sc == '\\') { ReadChar(); continue; }
                            if (sc == '"') break;
                        }
                    } else if (ch == '{' || ch == '[') {
                        depth++;
                    } else if (ch == '}' || ch == ']') {
                        depth--;
                    }
                } while (depth > 0);
                return;
            }
            ReadRawPrimitive();
        }
    }

    public static uint Murmur3_32(byte[] data, uint seed) {
        const uint c1 = 0xCC9E2D51u;
        const uint c2 = 0x1B873593u;
        int len = data.Length;
        int nblocks = len >> 2;
        uint hash = seed;
        unchecked {
            for (int i = 0; i < nblocks; i++) {
                int idx = i << 2;
                uint k = (uint)(data[idx] | (data[idx + 1] << 8) | (data[idx + 2] << 16) | (data[idx + 3] << 24));
                k *= c1;
                k = (k << 15) | (k >> 17);
                k *= c2;
                hash ^= k;
                hash = (hash << 13) | (hash >> 19);
                hash = hash * 5u + 0xE6546B64u;
            }
            int tail = nblocks << 2;
            uint kt = 0u;
            int rem = len & 3;
            for (int i = rem; i > 0; i--) {
                kt <<= 8;
                kt |= data[tail + i - 1];
            }
            kt *= c1;
            kt = (kt << 15) | (kt >> 17);
            kt *= c2;
            hash ^= kt;

            hash ^= (uint)len;
            hash ^= hash >> 16;
            hash *= 0x85EBCA6Bu;
            hash ^= hash >> 13;
            hash *= 0xC2B2AE35u;
            hash ^= hash >> 16;
            return hash;
        }
    }

    private static string ReadTweakDbValue(FastJsonStream js) {
        int pk = js.SkipWsAndPeek();
        if (pk == '"') return js.ReadString();
        if (pk != '{') { js.SkipValue(); return null; }
        js.ExpectChar('{');
        string val = null;
        if (js.SkipWsAndPeek() == '}') { js.ExpectChar('}'); return null; }
        while (true) {
            string key = js.ReadString();
            js.ExpectChar(':');
            if (key == "$value") {
                val = js.ReadRawPrimitive();
            } else {
                js.SkipValue();
            }
            int next = js.SkipWsAndPeek();
            if (next == ',') { js.ExpectChar(','); continue; }
            js.ExpectChar('}');
            break;
        }
        if (string.IsNullOrEmpty(val) || val == "0") return null;
        return val;
    }

    private static string ParseTypedVariantHandle(FastJsonStream js) {
        int pk = js.SkipWsAndPeek();
        if (pk != '{') { js.SkipValue(); return null; }
        js.ExpectChar('{');
        string variant = null;
        string typeName = null;
        if (js.SkipWsAndPeek() == '}') { js.ExpectChar('}'); return null; }
        while (true) {
            string key = js.ReadString();
            js.ExpectChar(':');
            if (key == "Data") {
                if (js.SkipWsAndPeek() == '{') {
                    js.ExpectChar('{');
                    if (js.SkipWsAndPeek() != '}') {
                        while (true) {
                            string dk = js.ReadString();
                            js.ExpectChar(':');
                            if (dk == "variant" && js.SkipWsAndPeek() == '"') {
                                variant = js.ReadString();
                            } else if (dk == "$type" && js.SkipWsAndPeek() == '"') {
                                typeName = js.ReadString();
                            } else {
                                js.SkipValue();
                            }
                            if (js.SkipWsAndPeek() == ',') { js.ExpectChar(','); continue; }
                            js.ExpectChar('}');
                            break;
                        }
                    } else {
                        js.ExpectChar('}');
                    }
                } else {
                    js.SkipValue();
                }
            } else if (key == "variant" && js.SkipWsAndPeek() == '"') {
                variant = js.ReadString();
            } else if (key == "$type" && js.SkipWsAndPeek() == '"') {
                typeName = js.ReadString();
            } else {
                js.SkipValue();
            }
            int next = js.SkipWsAndPeek();
            if (next == ',') { js.ExpectChar(','); continue; }
            js.ExpectChar('}');
            break;
        }
        if (!string.IsNullOrEmpty(variant)) return variant;
        return typeName;
    }

    private static string ParseMappinVariantObject(FastJsonStream js) {
        int pk = js.SkipWsAndPeek();
        if (pk != '{') { js.SkipValue(); return null; }
        js.ExpectChar('{');
        string directVariant = null;
        string typedVariant = null;
        string staticDef = null;
        string dynamicDef = null;
        string nestedData = null;
        if (js.SkipWsAndPeek() == '}') { js.ExpectChar('}'); return null; }
        while (true) {
            string key = js.ReadString();
            js.ExpectChar(':');
            if (key == "variant") {
                if (js.SkipWsAndPeek() == '"') directVariant = js.ReadString();
                else js.SkipValue();
            } else if (key == "typedVariant") {
                typedVariant = ParseTypedVariantHandle(js);
            } else if (key == "staticMappinDef") {
                staticDef = ReadTweakDbValue(js);
            } else if (key == "dynamicMappinDef") {
                dynamicDef = ReadTweakDbValue(js);
            } else if (key == "Data") {
                nestedData = ParseMappinVariantObject(js);
            } else {
                js.SkipValue();
            }
            int next = js.SkipWsAndPeek();
            if (next == ',') { js.ExpectChar(','); continue; }
            js.ExpectChar('}');
            break;
        }
        if (!string.IsNullOrEmpty(directVariant)) return directVariant;
        if (!string.IsNullOrEmpty(typedVariant)) return typedVariant;
        if (!string.IsNullOrEmpty(nestedData)) return nestedData;
        if (!string.IsNullOrEmpty(staticDef)) return staticDef;
        if (!string.IsNullOrEmpty(dynamicDef)) return dynamicDef;
        return null;
    }

    private static JournalNode ParseJournalDataObject(FastJsonStream js) {
        int pk = js.SkipWsAndPeek();
        if (pk != '{') { js.SkipValue(); return null; }
        js.ExpectChar('{');
        JournalNode node = new JournalNode();
        if (js.SkipWsAndPeek() == '}') { js.ExpectChar('}'); return node; }
        while (true) {
            string key = js.ReadString();
            js.ExpectChar(':');
            if (key == "id") {
                if (js.SkipWsAndPeek() == '"') node.Id = js.ReadString();
                else js.SkipValue();
            } else if (key == "variant") {
                if (js.SkipWsAndPeek() == '"') node.Variant = js.ReadString();
                else js.SkipValue();
            } else if (key == "mappinData") {
                string mv = ParseMappinVariantObject(js);
                if (!string.IsNullOrEmpty(mv) && string.IsNullOrEmpty(node.Variant)) {
                    node.Variant = mv;
                }
            } else if (key == "entries") {
                if (js.SkipWsAndPeek() == '[') {
                    js.ExpectChar('[');
                    if (js.SkipWsAndPeek() != ']') {
                        node.Children = new List<JournalNode>();
                        while (true) {
                            JournalNode child = ParseJournalEntryWrapper(js);
                            if (child != null) node.Children.Add(child);
                            int arrNext = js.SkipWsAndPeek();
                            if (arrNext == ',') { js.ExpectChar(','); continue; }
                            break;
                        }
                    }
                    js.ExpectChar(']');
                } else {
                    js.SkipValue();
                }
            } else {
                js.SkipValue();
            }
            int next = js.SkipWsAndPeek();
            if (next == ',') { js.ExpectChar(','); continue; }
            js.ExpectChar('}');
            break;
        }
        return node;
    }

    private static JournalNode ParseJournalEntryWrapper(FastJsonStream js) {
        int pk = js.SkipWsAndPeek();
        if (pk != '{') { js.SkipValue(); return null; }
        js.ExpectChar('{');
        JournalNode result = null;
        if (js.SkipWsAndPeek() == '}') { js.ExpectChar('}'); return null; }
        while (true) {
            string key = js.ReadString();
            js.ExpectChar(':');
            if (key == "Data") {
                result = ParseJournalDataObject(js);
            } else {
                js.SkipValue();
            }
            int next = js.SkipWsAndPeek();
            if (next == ',') { js.ExpectChar(','); continue; }
            js.ExpectChar('}');
            break;
        }
        return result;
    }

    private static JournalNode LoadJournalTree(string journalJsonPath) {
        using (var sr = new StreamReader(journalJsonPath, Encoding.UTF8, true, 65536)) {
            var js = new FastJsonStream(sr);
            if (!js.ExpectChar('{')) return null;
            if (js.SkipWsAndPeek() == '}') return null;
            while (true) {
                string key = js.ReadString();
                js.ExpectChar(':');
                if (key == "Data") {
                    if (!js.ExpectChar('{')) return null;
                    if (js.SkipWsAndPeek() != '}') {
                        while (true) {
                            string dk = js.ReadString();
                            js.ExpectChar(':');
                            if (dk == "RootChunk") {
                                if (!js.ExpectChar('{')) return null;
                                if (js.SkipWsAndPeek() != '}') {
                                    while (true) {
                                        string rk = js.ReadString();
                                        js.ExpectChar(':');
                                        if (rk == "entry") {
                                            return ParseJournalEntryWrapper(js);
                                        } else {
                                            js.SkipValue();
                                        }
                                        if (js.SkipWsAndPeek() == ',') { js.ExpectChar(','); continue; }
                                        js.ExpectChar('}');
                                        break;
                                    }
                                }
                            } else {
                                js.SkipValue();
                            }
                            if (js.SkipWsAndPeek() == ',') { js.ExpectChar(','); continue; }
                            js.ExpectChar('}');
                            break;
                        }
                    }
                    return null;
                } else {
                    js.SkipValue();
                }
                if (js.SkipWsAndPeek() == ',') { js.ExpectChar(','); continue; }
                break;
            }
        }
        return null;
    }

    private static void IndexJournalDfs(JournalNode node, string parentPath, bool isRoot, Dictionary<uint, JournalMeta> map) {
        if (node == null) return;
        string currentPath = parentPath;
        if (!isRoot && !string.IsNullOrEmpty(node.Id)) {
            currentPath = string.IsNullOrEmpty(parentPath) ? node.Id : (parentPath + "/" + node.Id);
            uint hash = Murmur3_32(Encoding.UTF8.GetBytes(currentPath), 0x5EEDBA5Eu);
            if (!map.ContainsKey(hash)) {
                map[hash] = new JournalMeta {
                    Path = currentPath,
                    Id = node.Id,
                    Variant = node.Variant ?? ""
                };
            }
        }
        if (node.Children != null) {
            for (int i = 0; i < node.Children.Count; i++) {
                IndexJournalDfs(node.Children[i], currentPath, false, map);
            }
        }
    }

    private static string CsvEscape(string s) {
        if (string.IsNullOrEmpty(s)) return "";
        if (s.IndexOfAny(new[] { ',', '"', '\r', '\n' }) >= 0) {
            return "\"" + s.Replace("\"", "\"\"") + "\"";
        }
        return s;
    }

    public static Cb2076PoiIndexStatsV2 BuildPoiCsv(string poiJsonPath, string journalJsonPath, string outCsvPath) {
        var stats = new Cb2076PoiIndexStatsV2();
        var journalMap = new Dictionary<uint, JournalMeta>(32768);
        if (!string.IsNullOrEmpty(journalJsonPath) && File.Exists(journalJsonPath)) {
            JournalNode root = LoadJournalTree(journalJsonPath);
            if (root != null) {
                IndexJournalDfs(root, "", true, journalMap);
            }
        }
        stats.JournalEntriesIndexed = journalMap.Count;

        using (var sr = new StreamReader(poiJsonPath, Encoding.UTF8, true, 65536))
        using (var sw = new StreamWriter(outCsvPath, false, new UTF8Encoding(false))) {
            sw.WriteLine("journalPathHash,entityID,x,y,z,journal_path,mappin_id,variant");
            var js = new FastJsonStream(sr);
            if (!js.ExpectChar('{')) return stats;
            while (js.SkipWsAndPeek() != '}' && js.SkipWsAndPeek() != -1) {
                string key = js.ReadString();
                js.ExpectChar(':');
                if (key == "Data") {
                    js.ExpectChar('{');
                    while (js.SkipWsAndPeek() != '}' && js.SkipWsAndPeek() != -1) {
                        string dk = js.ReadString();
                        js.ExpectChar(':');
                        if (dk == "RootChunk") {
                            js.ExpectChar('{');
                            while (js.SkipWsAndPeek() != '}' && js.SkipWsAndPeek() != -1) {
                                string rk = js.ReadString();
                                js.ExpectChar(':');
                                if (rk == "cookedData" && js.SkipWsAndPeek() == '[') {
                                    js.ExpectChar('[');
                                    while (js.SkipWsAndPeek() != ']' && js.SkipWsAndPeek() != -1) {
                                        if (js.SkipWsAndPeek() == '{') {
                                            js.ExpectChar('{');
                                            string jHashStr = "0";
                                            string entIdStr = "0";
                                            string px = "0", py = "0", pz = "0";
                                            while (js.SkipWsAndPeek() != '}' && js.SkipWsAndPeek() != -1) {
                                                string pk = js.ReadString();
                                                js.ExpectChar(':');
                                                if (pk == "journalPathHash") {
                                                    jHashStr = js.ReadRawPrimitive();
                                                } else if (pk == "entityID") {
                                                    if (js.SkipWsAndPeek() == '{') {
                                                        js.ExpectChar('{');
                                                        while (js.SkipWsAndPeek() != '}' && js.SkipWsAndPeek() != -1) {
                                                            string ek = js.ReadString();
                                                            js.ExpectChar(':');
                                                            if (ek == "hash") entIdStr = js.ReadRawPrimitive();
                                                            else js.SkipValue();
                                                            if (js.SkipWsAndPeek() == ',') js.ExpectChar(',');
                                                        }
                                                        js.ExpectChar('}');
                                                    } else {
                                                        entIdStr = js.ReadRawPrimitive();
                                                    }
                                                } else if (pk == "position" && js.SkipWsAndPeek() == '{') {
                                                    js.ExpectChar('{');
                                                    while (js.SkipWsAndPeek() != '}' && js.SkipWsAndPeek() != -1) {
                                                        string ck = js.ReadString();
                                                        js.ExpectChar(':');
                                                        if (ck == "X") px = js.ReadRawPrimitive();
                                                        else if (ck == "Y") py = js.ReadRawPrimitive();
                                                        else if (ck == "Z") pz = js.ReadRawPrimitive();
                                                        else js.SkipValue();
                                                        if (js.SkipWsAndPeek() == ',') js.ExpectChar(',');
                                                    }
                                                    js.ExpectChar('}');
                                                } else {
                                                    js.SkipValue();
                                                }
                                                if (js.SkipWsAndPeek() == ',') js.ExpectChar(',');
                                            }
                                            js.ExpectChar('}');

                                            uint jHash = 0;
                                            uint.TryParse(jHashStr, NumberStyles.Integer, CultureInfo.InvariantCulture, out jHash);
                                            double dx = 0, dy = 0, dz = 0;
                                            double.TryParse(px, NumberStyles.Float, CultureInfo.InvariantCulture, out dx);
                                            double.TryParse(py, NumberStyles.Float, CultureInfo.InvariantCulture, out dy);
                                            double.TryParse(pz, NumberStyles.Float, CultureInfo.InvariantCulture, out dz);

                                            JournalMeta meta;
                                            string jPath = "", mId = "", mVar = "";
                                            if (journalMap.TryGetValue(jHash, out meta)) {
                                                jPath = meta.Path;
                                                mId = meta.Id;
                                                mVar = meta.Variant;
                                                stats.MatchedPois++;
                                                if (!string.IsNullOrEmpty(mVar)) stats.VariantPopulatedPois++;
                                            }
                                            stats.TotalPois++;
                                            sw.WriteLine(string.Format(CultureInfo.InvariantCulture,
                                                "{0},{1},{2:0.##},{3:0.##},{4:0.##},{5},{6},{7}",
                                                jHash,
                                                CsvEscape(entIdStr),
                                                dx, dy, dz,
                                                CsvEscape(jPath),
                                                CsvEscape(mId),
                                                CsvEscape(mVar)));
                                        } else {
                                            js.SkipValue();
                                        }
                                        if (js.SkipWsAndPeek() == ',') js.ExpectChar(',');
                                    }
                                    js.ExpectChar(']');
                                } else {
                                    js.SkipValue();
                                }
                                if (js.SkipWsAndPeek() == ',') js.ExpectChar(',');
                            }
                            js.ExpectChar('}');
                        } else {
                            js.SkipValue();
                        }
                        if (js.SkipWsAndPeek() == ',') js.ExpectChar(',');
                    }
                    js.ExpectChar('}');
                } else {
                    js.SkipValue();
                }
                if (js.SkipWsAndPeek() == ',') js.ExpectChar(',');
            }
        }
        return stats;
    }

    private static readonly Regex RxPackage = new Regex(@"^\s*package\s+([A-Za-z0-9_\.]+)", RegexOptions.Compiled);
    private static readonly Regex RxRecord = new Regex(@"^\s*([A-Za-z0-9_\.]+)\s*:\s*([A-Za-z0-9_\.]+)", RegexOptions.Compiled);
    private static readonly Regex RxMetaField = new Regex(@"^\s*(?:[A-Za-z0-9_<>\[\]]+\s+)?([A-Za-z0-9_]+)\s*=\s*""?([^"";\r\n]+)""?", RegexOptions.Compiled);

    private static string StripCommentsQuoteAware(string rawLine, ref bool inBlockComment) {
        var sb = new StringBuilder(rawLine.Length);
        bool inStr = false;
        for (int i = 0; i < rawLine.Length; i++) {
            char ch = rawLine[i];
            char next = (i + 1 < rawLine.Length) ? rawLine[i + 1] : '\0';
            if (inBlockComment) {
                if (ch == '*' && next == '/') {
                    inBlockComment = false;
                    i++;
                }
                continue;
            }
            if (inStr) {
                sb.Append(ch);
                if (ch == '\\' && i + 1 < rawLine.Length) {
                    sb.Append(rawLine[++i]);
                } else if (ch == '"') {
                    inStr = false;
                }
            } else {
                if (ch == '"') {
                    inStr = true;
                    sb.Append(ch);
                } else if (ch == '/' && next == '/') {
                    break;
                } else if (ch == '/' && next == '*') {
                    inBlockComment = true;
                    i++;
                } else {
                    sb.Append(ch);
                }
            }
        }
        return sb.ToString();
    }

    private static List<string> ParseTweakFileRecords(string filePath, HashSet<string> allowedMetaKeys, Func<string, bool> recordFilter) {
        var results = new List<string>();
        string pkg = "";
        int depth = 0;
        bool inBlockComment = false;
        string currentHeader = null;
        string currentFullRec = null;
        var currentMeta = new List<string>();
        var seenMetaKeys = new HashSet<string>(StringComparer.Ordinal);
        bool pendingOpenBrace = false;

        foreach (string rawLine in File.ReadLines(filePath)) {
            string line = StripCommentsQuoteAware(rawLine, ref inBlockComment);
            string trimmed = line.Trim();
            if (trimmed.Length == 0) continue;

            if (depth == 0) {
                var mp = RxPackage.Match(trimmed);
                if (mp.Success) {
                    pkg = mp.Groups[1].Value;
                    continue;
                }
                if (!trimmed.StartsWith("using ", StringComparison.Ordinal) && trimmed.IndexOf('=') < 0) {
                    var mr = RxRecord.Match(trimmed);
                    if (mr.Success) {
                        string recName = mr.Groups[1].Value;
                        string baseName = mr.Groups[2].Value;
                        string fullRec = (recName.IndexOf('.') >= 0 || string.IsNullOrEmpty(pkg)) ? recName : (pkg + "." + recName);
                        currentFullRec = fullRec;
                        currentHeader = fullRec + " : " + baseName;
                        currentMeta.Clear();
                        seenMetaKeys.Clear();
                        pendingOpenBrace = true;
                    }
                }
            } else if (depth == 1 && currentHeader != null && allowedMetaKeys != null && allowedMetaKeys.Count > 0) {
                var mf = RxMetaField.Match(trimmed);
                if (mf.Success) {
                    string k = mf.Groups[1].Value;
                    if (allowedMetaKeys.Contains(k) && !seenMetaKeys.Contains(k)) {
                        string v = mf.Groups[2].Value.Trim();
                        if (v.Length > 0 && !v.StartsWith("[", StringComparison.Ordinal) && !v.StartsWith("{", StringComparison.Ordinal)) {
                            seenMetaKeys.Add(k);
                            currentMeta.Add(k + "=" + v);
                        }
                    }
                }
            }

            bool inStr = false;
            for (int i = 0; i < line.Length; i++) {
                char ch = line[i];
                if (ch == '"' && (i == 0 || line[i - 1] != '\\')) {
                    inStr = !inStr;
                } else if (!inStr) {
                    if (ch == '{') {
                        depth++;
                        pendingOpenBrace = false;
                    } else if (ch == '}') {
                        if (depth > 0) depth--;
                        if (depth == 0 && currentHeader != null) {
                            if (recordFilter == null || recordFilter(currentFullRec)) {
                                if (currentMeta.Count > 0) {
                                    results.Add(currentHeader + "  [" + string.Join("; ", currentMeta) + "]");
                                } else {
                                    results.Add(currentHeader);
                                }
                            }
                            currentHeader = null;
                            currentFullRec = null;
                            currentMeta.Clear();
                            seenMetaKeys.Clear();
                        }
                    }
                }
            }

            if (depth == 0 && pendingOpenBrace && trimmed.EndsWith(";")) {
                if (currentHeader != null && (recordFilter == null || recordFilter(currentFullRec))) {
                    results.Add(currentHeader);
                }
                currentHeader = null;
                currentFullRec = null;
                currentMeta.Clear();
                seenMetaKeys.Clear();
                pendingOpenBrace = false;
            }
        }
        return results;
    }

    private static void WriteSectionIndex(string outPath, string title, SortedDictionary<string, List<string>> sections, Cb2076TweakIndexStatsV2 stats) {
        stats.SectionCount = sections.Count;
        using (var sw = new StreamWriter(outPath, false, new UTF8Encoding(false))) {
            sw.WriteLine("# " + title);
            sw.WriteLine(string.Format(CultureInfo.InvariantCulture, "# Total Records: {0} across {1} sections ({2} .tweak files scanned)", stats.TotalRecords, stats.SectionCount, stats.FileCount));
            sw.WriteLine();
            foreach (var kv in sections) {
                sw.WriteLine(string.Format(CultureInfo.InvariantCulture, "== [{0}] ({1} records) ==", kv.Key, kv.Value.Count));
                foreach (string r in kv.Value) {
                    sw.WriteLine("  " + r);
                }
                sw.WriteLine();
            }
        }
    }

    private static void ScanTweakPath(
        string tweaksRoot,
        string layer,
        string relPath,
        HashSet<string> metaKeys,
        Func<string, bool> fileFilter,
        Func<string, bool> recordFilter,
        SortedDictionary<string, List<string>> sections,
        Cb2076TweakIndexStatsV2 stats) {

        string dbRoot = Path.Combine(tweaksRoot, layer, "gameplay", "static_data", "database");
        string target = Path.Combine(dbRoot, relPath);
        string[] files;
        if (File.Exists(target)) {
            files = new[] { target };
        } else if (Directory.Exists(target)) {
            files = Directory.GetFiles(target, "*.tweak", SearchOption.AllDirectories);
            Array.Sort(files, StringComparer.OrdinalIgnoreCase);
        } else {
            return;
        }

        foreach (string f in files) {
            string rel = f.Substring(dbRoot.Length).TrimStart('\\', '/').Replace('\\', '/');
            if (fileFilter != null && !fileFilter(rel)) continue;
            stats.FileCount++;
            var recs = ParseTweakFileRecords(f, metaKeys, recordFilter);
            if (recs.Count == 0) continue;
            string secKey = layer + "/" + (rel.EndsWith(".tweak", StringComparison.OrdinalIgnoreCase) ? rel.Substring(0, rel.Length - 6) : rel);
            sections[secKey] = recs;
            stats.TotalRecords += recs.Count;
        }
    }

    public static Cb2076TweakIndexStatsV2 BuildNpcIndex(string tweaksRoot, string outPath) {
        var stats = new Cb2076TweakIndexStatsV2();
        var sections = new SortedDictionary<string, List<string>>(StringComparer.OrdinalIgnoreCase);
        var meta = new HashSet<string>(new[] { "baseAttitudeGroup", "affiliation", "rarity" }, StringComparer.Ordinal);
        Func<string, bool> fileFilter = rel => !rel.EndsWith("crowds/crowdsettings.tweak", StringComparison.OrdinalIgnoreCase);
        Func<string, bool> recFilter = full => full.StartsWith("Character.", StringComparison.Ordinal);

        foreach (string layer in new[] { "base", "ep1" }) {
            ScanTweakPath(tweaksRoot, layer, Path.Combine("characters", "npcs", "records"), meta, fileFilter, recFilter, sections, stats);
        }
        WriteSectionIndex(outPath, "Cyberpunk 2077 2.51 — Vanilla NPC Records by Faction / Category (Character.*)", sections, stats);
        return stats;
    }

    public static Cb2076TweakIndexStatsV2 BuildStatusAndQuickhackIndex(string tweaksRoot, string outPath) {
        var stats = new Cb2076TweakIndexStatsV2();
        var sections = new SortedDictionary<string, List<string>>(StringComparer.OrdinalIgnoreCase);
        var meta = new HashSet<string>(new[] { "statusEffectType", "objectActionType", "hackCategory", "actionName" }, StringComparer.Ordinal);
        Func<string, bool> actionFilter = full =>
            full.StartsWith("QuickHack.", StringComparison.Ordinal) ||
            full.StartsWith("AIQuickHack.", StringComparison.Ordinal) ||
            full.StartsWith("DeviceAction.", StringComparison.Ordinal) ||
            full.StartsWith("MinigameAction.", StringComparison.Ordinal);

        foreach (string layer in new[] { "base", "ep1" }) {
            ScanTweakPath(tweaksRoot, layer, "status_effect", meta, null, null, sections, stats);
            ScanTweakPath(tweaksRoot, layer, "object_actions", meta, null, actionFilter, sections, stats);
        }
        WriteSectionIndex(outPath, "Cyberpunk 2077 2.51 — Vanilla Status Effects & Quickhacks Index", sections, stats);
        return stats;
    }

    public static Cb2076TweakIndexStatsV2 BuildItemsWeaponsClothingIndex(string tweaksRoot, string outPath) {
        var stats = new Cb2076TweakIndexStatsV2();
        var sections = new SortedDictionary<string, List<string>>(StringComparer.OrdinalIgnoreCase);
        var meta = new HashSet<string>(new[] { "entityName", "appearanceName", "iconPath", "itemType", "quality" }, StringComparer.Ordinal);

        foreach (string layer in new[] { "base", "ep1" }) {
            foreach (string sub in new[] { "items", "loot", "props" }) {
                ScanTweakPath(tweaksRoot, layer, sub, meta, null, null, sections, stats);
            }
        }
        WriteSectionIndex(outPath, "Cyberpunk 2077 2.51 — Vanilla Items, Weapons, Clothing, Loot & Props Index", sections, stats);
        return stats;
    }

    public static Cb2076TweakIndexStatsV2 BuildAbilitiesAndArchetypesIndex(string tweaksRoot, string outPath) {
        var stats = new Cb2076TweakIndexStatsV2();
        var sections = new SortedDictionary<string, List<string>>(StringComparer.OrdinalIgnoreCase);
        var meta = new HashSet<string>(new[] { "archetypeName", "baseAttitudeGroup", "affiliation", "rarity" }, StringComparer.Ordinal);

        foreach (string layer in new[] { "base", "ep1" }) {
            ScanTweakPath(tweaksRoot, layer, "gmpl_abilities", meta, null, null, sections, stats);
            ScanTweakPath(tweaksRoot, layer, Path.Combine("characters", "bases"), meta, null, null, sections, stats);
            ScanTweakPath(tweaksRoot, layer, Path.Combine("characters", "rigs.tweak"), meta, null, null, sections, stats);
            ScanTweakPath(tweaksRoot, layer, Path.Combine("characters", "npcs", "stats"), meta, null, null, sections, stats);
        }
        WriteSectionIndex(outPath, "Cyberpunk 2077 2.51 — Vanilla Abilities, Archetypes, Rigs & NPC Stats Index", sections, stats);
        return stats;
    }

    public static Cb2076TweakIndexStatsV2 BuildWorldMappinsVehiclesStatsIndex(string tweaksRoot, string outPath) {
        var stats = new Cb2076TweakIndexStatsV2();
        var sections = new SortedDictionary<string, List<string>>(StringComparer.OrdinalIgnoreCase);
        var meta = new HashSet<string>(new[] { "enumName", "affiliation", "statType", "effectorClassName", "prereqClassName" }, StringComparer.Ordinal);

        foreach (string layer in new[] { "base", "ep1" }) {
            foreach (string sub in new[] { "mappins", "factions", "fasttravel", "vehicles", "attack", "effectors", "prereqs", "stats" }) {
                ScanTweakPath(tweaksRoot, layer, sub, meta, null, null, sections, stats);
            }
        }
        WriteSectionIndex(outPath, "Cyberpunk 2077 2.51 — Vanilla Mappins, Factions, FastTravel, Vehicles, Attack, Effectors, Prereqs & Stats Index", sections, stats);
        return stats;
    }
}
'@
}

try {
    Write-Host "=== Building Local Vanilla 2.51 Reference Index ==="

    if (Test-Path -LiteralPath $WorkDir) {
        Remove-Item -LiteralPath $WorkDir -Recurse -Force
    }
    $ExtractDir = Join-Path $WorkDir "extract"
    $JsonDir = Join-Path $WorkDir "json"
    New-Item -ItemType Directory -Path $ExtractDir, $JsonDir, $OutDir -Force | Out-Null

    Write-Host "[1/5] Unbundling 03_night_city.poimappins and cooked_journal.journal to temp..."
    Invoke-Wkit -Arguments @("unbundle", $PoiArchive, "-o", $ExtractDir, "-r", "03_night_city\.poimappins$") | Out-Null
    Invoke-Wkit -Arguments @("unbundle", $JournalArchive, "-o", $ExtractDir, "-r", "cooked_journal\.journal$") | Out-Null

    $poiFile = Get-ChildItem -LiteralPath $ExtractDir -Recurse -Filter "03_night_city.poimappins" -File | Select-Object -First 1
    $journalFile = Get-ChildItem -LiteralPath $ExtractDir -Recurse -Filter "cooked_journal.journal" -File | Select-Object -First 1
    if ($null -eq $poiFile) {
        throw "Failed to unbundle 03_night_city.poimappins from basegame_3_nightcity.archive."
    }
    if ($null -eq $journalFile) {
        throw "Failed to unbundle cooked_journal.journal from basegame_4_gamedata.archive."
    }

    Write-Host "[2/5] Serializing CR2W assets to JSON and streaming POI + Murmur3_32 journal join..."
    Invoke-Wkit -Arguments @("convert", "serialize", $poiFile.FullName, "-o", $JsonDir) | Out-Null
    Invoke-Wkit -Arguments @("convert", "serialize", $journalFile.FullName, "-o", $JsonDir) | Out-Null

    $poiJson = Get-ChildItem -LiteralPath $JsonDir -Recurse -Filter "03_night_city.poimappins.json" -File | Select-Object -First 1
    $journalJson = Get-ChildItem -LiteralPath $JsonDir -Recurse -Filter "cooked_journal.journal.json" -File | Select-Object -First 1
    if ($null -eq $poiJson -or $null -eq $journalJson) {
        throw "WolvenKit convert serialize did not produce expected JSON files in temp directory."
    }

    $OutPoiCsv = Join-Path $OutDir "nightcity_pois.csv"
    $poiStats = [Cb2076VanillaIndexerV2]::BuildPoiCsv($poiJson.FullName, $journalJson.FullName, $OutPoiCsv)
    Write-Host ("      -> nightcity_pois.csv: {0} POIs ({1} matched, {2} with variant across {3} journal paths)" -f $poiStats.TotalPois, $poiStats.MatchedPois, $poiStats.VariantPopulatedPois, $poiStats.JournalEntriesIndexed)

    Write-Host "[3/5] Indexing NPC, status effect, and quickhack .tweak records..."
    $OutNpcTxt = Join-Path $OutDir "npc_records_by_faction.txt"
    $npcStats = [Cb2076VanillaIndexerV2]::BuildNpcIndex($TweaksRoot, $OutNpcTxt)
    Write-Host ("      -> npc_records_by_faction.txt: {0} records across {1} sections" -f $npcStats.TotalRecords, $npcStats.SectionCount)

    $OutStatusTxt = Join-Path $OutDir "status_effects_and_quickhacks.txt"
    $statusStats = [Cb2076VanillaIndexerV2]::BuildStatusAndQuickhackIndex($TweaksRoot, $OutStatusTxt)
    Write-Host ("      -> status_effects_and_quickhacks.txt: {0} records across {1} sections" -f $statusStats.TotalRecords, $statusStats.SectionCount)

    Write-Host "[4/5] Indexing items/weapons/clothing/props, abilities/rigs, and mappins/vehicles/stats..."
    $OutItemsTxt = Join-Path $OutDir "items_weapons_clothing.txt"
    $itemsStats = [Cb2076VanillaIndexerV2]::BuildItemsWeaponsClothingIndex($TweaksRoot, $OutItemsTxt)
    Write-Host ("      -> items_weapons_clothing.txt: {0} records across {1} sections" -f $itemsStats.TotalRecords, $itemsStats.SectionCount)

    $OutAbilitiesTxt = Join-Path $OutDir "abilities_and_archetypes.txt"
    $abilitiesStats = [Cb2076VanillaIndexerV2]::BuildAbilitiesAndArchetypesIndex($TweaksRoot, $OutAbilitiesTxt)
    Write-Host ("      -> abilities_and_archetypes.txt: {0} records across {1} sections" -f $abilitiesStats.TotalRecords, $abilitiesStats.SectionCount)

    $OutWorldTxt = Join-Path $OutDir "world_mappins_vehicles_stats.txt"
    $worldStats = [Cb2076VanillaIndexerV2]::BuildWorldMappinsVehiclesStatsIndex($TweaksRoot, $OutWorldTxt)
    Write-Host ("      -> world_mappins_vehicles_stats.txt: {0} records across {1} sections" -f $worldStats.TotalRecords, $worldStats.SectionCount)

    Write-Host "[5/5] Writing local manifest README.md..."
    $OutReadme = Join-Path $OutDir "README.md"
    $readmeLines = @(
        '# Local Vanilla 2.51 Reference Index',
        '',
        'This directory is **local-only and gitignored** (generated on-demand from your local Cyberpunk 2077 2.51 installation; strictly read-only against the game folder).',
        '',
        '## Generated Artifacts',
        '',
        '| File | Summary |',
        '| --- | --- |',
        ('| `nightcity_pois.csv` | {0} Night City POI rows ({1} joined via Murmur3_32, {2} with populated `variant` across {3} indexed journal paths). |' -f $poiStats.TotalPois, $poiStats.MatchedPois, $poiStats.VariantPopulatedPois, $poiStats.JournalEntriesIndexed),
        ('| `npc_records_by_faction.txt` | {0} `Character.*` NPC records across {1} faction/category sections ({2} `.tweak` files scanned). |' -f $npcStats.TotalRecords, $npcStats.SectionCount, $npcStats.FileCount),
        ('| `status_effects_and_quickhacks.txt` | {0} status effect & hack action records across {1} sections ({2} `.tweak` files scanned). |' -f $statusStats.TotalRecords, $statusStats.SectionCount, $statusStats.FileCount),
        ('| `items_weapons_clothing.txt` | {0} item, weapon, clothing, cyberware, loot & prop records across {1} sections ({2} `.tweak` files scanned). |' -f $itemsStats.TotalRecords, $itemsStats.SectionCount, $itemsStats.FileCount),
        ('| `abilities_and_archetypes.txt` | {0} ability, archetype, rig & NPC stat records across {1} sections ({2} `.tweak` files scanned). |' -f $abilitiesStats.TotalRecords, $abilitiesStats.SectionCount, $abilitiesStats.FileCount),
        ('| `world_mappins_vehicles_stats.txt` | {0} mappin, faction, fast-travel, vehicle, attack, effector, prereq & stat records across {1} sections ({2} `.tweak` files scanned). |' -f $worldStats.TotalRecords, $worldStats.SectionCount, $worldStats.FileCount),
        '',
        '## Regeneration',
        '',
        'Run from repository root:',
        '',
        '```powershell',
        'powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build_vanilla_index.ps1',
        '```',
        '',
        'Optional overrides: `-GameDir <path>`, `-WkitCli <path>`, `-OutDir <path>` (or set `CP2077_DIR`).'
    )
    [System.IO.File]::WriteAllLines($OutReadme, $readmeLines, (New-Object System.Text.UTF8Encoding($false)))

    Write-Host "=== Vanilla 2.51 Reference Index Complete ==="
} finally {
    if (Test-Path -LiteralPath $WorkDir) {
        Remove-Item -LiteralPath $WorkDir -Recurse -Force -ErrorAction SilentlyContinue
    }
    if ($null -eq $prevDotnetRoot) {
        Remove-Item Env:DOTNET_ROOT -ErrorAction SilentlyContinue
    } else {
        $env:DOTNET_ROOT = $prevDotnetRoot
    }
}
