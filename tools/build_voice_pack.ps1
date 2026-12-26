param(
    [Parameter(Mandatory = $true)]
    [string]$VoiceDir,

    [Parameter(Mandatory = $true)]
    [string]$PackName,

    [ValidateSet("FrenchVanilla", "Script", "CustomJson", "Manifest")]
    [string]$SubtitleMode = "Script",

    [string]$SubtitleManifest = "",

    [string]$OutArchiveDir = "",

    [string]$ArchivePrefix = ""
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$WkitCli = Join-Path $RepoRoot "tools\WolvenKit.Console\WolvenKit.CLI.exe"
$XlManifest = Join-Path $RepoRoot "archive\pc\mod\edgerunners2076.xl"

if (-not (Test-Path -LiteralPath $WkitCli -PathType Leaf)) {
    throw "Missing WolvenKit.CLI.exe at '$WkitCli'."
}

$ResolvedVoiceDir = if ([System.IO.Path]::IsPathRooted($VoiceDir)) {
    $VoiceDir
} else {
    Join-Path $RepoRoot $VoiceDir
}
if (-not (Test-Path -LiteralPath $ResolvedVoiceDir -PathType Container)) {
    throw "Voice directory not found: '$ResolvedVoiceDir'."
}
$ResolvedVoiceDir = (Resolve-Path -LiteralPath $ResolvedVoiceDir).Path

if ([string]::IsNullOrWhiteSpace($OutArchiveDir)) {
    $OutArchiveDir = Join-Path $RepoRoot "archive\pc\mod"
} elseif (-not [System.IO.Path]::IsPathRooted($OutArchiveDir)) {
    $OutArchiveDir = Join-Path $RepoRoot $OutArchiveDir
}

$ArchiveStem = "${ArchivePrefix}Edgerunners2076_Voices_${PackName}"
$OutArchivePath = Join-Path $OutArchiveDir "${ArchiveStem}.archive"
$WorkDir = Join-Path $env:TEMP ("cb2076_voice_pack_{0}_{1}_{2}" -f $PackName, $PID, [guid]::NewGuid().ToString("N").Substring(0, 8))

# Authoritative 61-slot mapping (24 Wave-1 direct events + 37 Wave-2 CAkSwitchCntr state slots 207600025..207600061)
$VoiceSlots = @(
    @{ ClipId = "kiwi_001";    SourceId = 207600001; EventName = "cp_bumpers_temp_sfx_music_start"; StateName = "" },
    @{ ClipId = "kiwi_002";    SourceId = 207600002; EventName = "cp_intro_temp_sfx_music_start"; StateName = "" },
    @{ ClipId = "lucy_001";    SourceId = 207600003; EventName = "mus_e3_asian_market_01"; StateName = "" },
    @{ ClipId = "lucy_002";    SourceId = 207600004; EventName = "mus_e3_asian_market_02"; StateName = "" },
    @{ ClipId = "lucy_003";    SourceId = 207600005; EventName = "mus_e3_gomorrah_club_01"; StateName = "" },
    @{ ClipId = "lucy_004";    SourceId = 207600006; EventName = "mus_e3_gomorrah_club_01_inside_cut"; StateName = "" },
    @{ ClipId = "rebecca_001"; SourceId = 207600007; EventName = "mus_e3_spa_place"; StateName = "" },
    @{ ClipId = "rebecca_002"; SourceId = 207600008; EventName = "mus_custom_radio_off_the_leash"; StateName = "" },
    @{ ClipId = "rebecca_003"; SourceId = 207600009; EventName = "mus_custom_radio_ratatata"; StateName = "" },
    @{ ClipId = "ozob_001";    SourceId = 207600010; EventName = "mus_custom_radio_user_friendly"; StateName = "" },
    @{ ClipId = "ozob_002";    SourceId = 207600011; EventName = "mus_custom_radio_when_its_war"; StateName = "" },
    @{ ClipId = "ozob_003";    SourceId = 207600012; EventName = "q014_sc_02a_drift"; StateName = "" },
    @{ ClipId = "ozob_004";    SourceId = 207600013; EventName = "amb_ext_street_busy_quad_test_I"; StateName = "" },
    @{ ClipId = "ozob_005";    SourceId = 207600014; EventName = "mq049_braindance_start"; StateName = "" },
    @{ ClipId = "ozob_006";    SourceId = 207600015; EventName = "q014_sc_02a_destroy_gate"; StateName = "" },
    @{ ClipId = "ozob_007";    SourceId = 207600016; EventName = "dev_drone_q302_sc_01_octant_arrival"; StateName = "" },
    @{ ClipId = "ozob_008";    SourceId = 207600017; EventName = "mus_e3demo_end_long_START"; StateName = "" },
    @{ ClipId = "ozob_009";    SourceId = 207600018; EventName = "mus_e3demo_end_START"; StateName = "" },
    @{ ClipId = "ozob_010";    SourceId = 207600019; EventName = "mus_q305_planning_START_TEMP"; StateName = "" },
    @{ ClipId = "ozob_011";    SourceId = 207600020; EventName = "mus_radio_track1"; StateName = "" },
    @{ ClipId = "ozob_012";    SourceId = 207600021; EventName = "mus_radio_track2"; StateName = "" },
    @{ ClipId = "ozob_013";    SourceId = 207600022; EventName = "mus_Miles_Davis_Generique_1"; StateName = "" },
    @{ ClipId = "v_f_001";     SourceId = 207600023; EventName = "mus_radio_init"; StateName = "" },
    @{ ClipId = "v_m_001";     SourceId = 207600024; EventName = "mus_radio_mute"; StateName = "" },
    # Wave-2 multiplexed slots (State group er2076_vo_slot -> Play cp_bumpers_temp_sfx_music_stop)
    @{ ClipId = "david_001";   SourceId = 207600025; EventName = "cp_bumpers_temp_sfx_music_stop"; StateName = "er2076_025" },
    @{ ClipId = "david_002";   SourceId = 207600026; EventName = "cp_bumpers_temp_sfx_music_stop"; StateName = "er2076_026" },
    @{ ClipId = "david_003";   SourceId = 207600027; EventName = "cp_bumpers_temp_sfx_music_stop"; StateName = "er2076_027" },
    @{ ClipId = "david_004";   SourceId = 207600028; EventName = "cp_bumpers_temp_sfx_music_stop"; StateName = "er2076_028" },
    @{ ClipId = "david_005";   SourceId = 207600029; EventName = "cp_bumpers_temp_sfx_music_stop"; StateName = "er2076_029" },
    @{ ClipId = "david_006";   SourceId = 207600030; EventName = "cp_bumpers_temp_sfx_music_stop"; StateName = "er2076_030" },
    @{ ClipId = "david_007";   SourceId = 207600031; EventName = "cp_bumpers_temp_sfx_music_stop"; StateName = "er2076_031" },
    @{ ClipId = "lucy_005";    SourceId = 207600032; EventName = "cp_bumpers_temp_sfx_music_stop"; StateName = "er2076_032" },
    @{ ClipId = "lucy_006";    SourceId = 207600033; EventName = "cp_bumpers_temp_sfx_music_stop"; StateName = "er2076_033" },
    @{ ClipId = "lucy_007";    SourceId = 207600034; EventName = "cp_bumpers_temp_sfx_music_stop"; StateName = "er2076_034" },
    @{ ClipId = "kiwi_003";    SourceId = 207600035; EventName = "cp_bumpers_temp_sfx_music_stop"; StateName = "er2076_035" },
    @{ ClipId = "kiwi_004";    SourceId = 207600036; EventName = "cp_bumpers_temp_sfx_music_stop"; StateName = "er2076_036" },
    @{ ClipId = "kiwi_005";    SourceId = 207600037; EventName = "cp_bumpers_temp_sfx_music_stop"; StateName = "er2076_037" },
    @{ ClipId = "kiwi_006";    SourceId = 207600038; EventName = "cp_bumpers_temp_sfx_music_stop"; StateName = "er2076_038" },
    @{ ClipId = "rebecca_004"; SourceId = 207600039; EventName = "cp_bumpers_temp_sfx_music_stop"; StateName = "er2076_039" },
    @{ ClipId = "rebecca_005"; SourceId = 207600040; EventName = "cp_bumpers_temp_sfx_music_stop"; StateName = "er2076_040" },
    @{ ClipId = "maine_001";   SourceId = 207600041; EventName = "cp_bumpers_temp_sfx_music_stop"; StateName = "er2076_041" },
    @{ ClipId = "maine_002";   SourceId = 207600042; EventName = "cp_bumpers_temp_sfx_music_stop"; StateName = "er2076_042" },
    @{ ClipId = "falco_001";   SourceId = 207600043; EventName = "cp_bumpers_temp_sfx_music_stop"; StateName = "er2076_043" },
    @{ ClipId = "falco_002";   SourceId = 207600044; EventName = "cp_bumpers_temp_sfx_music_stop"; StateName = "er2076_044" },
    @{ ClipId = "faraday_001"; SourceId = 207600045; EventName = "cp_bumpers_temp_sfx_music_stop"; StateName = "er2076_045" },
    @{ ClipId = "faraday_002"; SourceId = 207600046; EventName = "cp_bumpers_temp_sfx_music_stop"; StateName = "er2076_046" },
    @{ ClipId = "faraday_003"; SourceId = 207600047; EventName = "cp_bumpers_temp_sfx_music_stop"; StateName = "er2076_047" },
    @{ ClipId = "smasher_001"; SourceId = 207600048; EventName = "cp_bumpers_temp_sfx_music_stop"; StateName = "er2076_048" },
    @{ ClipId = "smasher_002"; SourceId = 207600049; EventName = "cp_bumpers_temp_sfx_music_stop"; StateName = "er2076_049" },
    @{ ClipId = "ozob_014";    SourceId = 207600050; EventName = "cp_bumpers_temp_sfx_music_stop"; StateName = "er2076_050" },
    @{ ClipId = "panam_001";   SourceId = 207600051; EventName = "cp_bumpers_temp_sfx_music_stop"; StateName = "er2076_051" },
    @{ ClipId = "panam_002";   SourceId = 207600052; EventName = "cp_bumpers_temp_sfx_music_stop"; StateName = "er2076_052" },
    @{ ClipId = "mitch_001";   SourceId = 207600053; EventName = "cp_bumpers_temp_sfx_music_stop"; StateName = "er2076_053" },
    @{ ClipId = "mitch_002";   SourceId = 207600054; EventName = "cp_bumpers_temp_sfx_music_stop"; StateName = "er2076_054" },
    @{ ClipId = "johnny_001";  SourceId = 207600055; EventName = "cp_bumpers_temp_sfx_music_stop"; StateName = "er2076_055" },
    @{ ClipId = "steve_001";   SourceId = 207600056; EventName = "cp_bumpers_temp_sfx_music_stop"; StateName = "er2076_056" },
    @{ ClipId = "steve_002";   SourceId = 207600057; EventName = "cp_bumpers_temp_sfx_music_stop"; StateName = "er2076_057" },
    @{ ClipId = "v_f_002";     SourceId = 207600058; EventName = "cp_bumpers_temp_sfx_music_stop"; StateName = "er2076_058" },
    @{ ClipId = "v_m_002";     SourceId = 207600059; EventName = "cp_bumpers_temp_sfx_music_stop"; StateName = "er2076_059" },
    @{ ClipId = "v_f_003";     SourceId = 207600060; EventName = "cp_bumpers_temp_sfx_music_stop"; StateName = "er2076_060" },
    @{ ClipId = "v_m_003";     SourceId = 207600061; EventName = "cp_bumpers_temp_sfx_music_stop"; StateName = "er2076_061" }
)
$ExpectedLocKeyCount = $VoiceSlots.Count + 2 # 61 clips + Edgerunners2076_VO_v_001 + Edgerunners2076_VO_pack_id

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

function Resolve-AudioDecoder {
    $ffCmd = Get-Command ffmpeg -ErrorAction SilentlyContinue
    if ($null -ne $ffCmd -and (Test-Path -LiteralPath $ffCmd.Source -PathType Leaf)) {
        return @{ Kind = "ffmpeg"; Exe = $ffCmd.Source }
    }
    $parentDir = Split-Path -Parent $RepoRoot
    if (-not [string]::IsNullOrWhiteSpace($parentDir)) {
        $ffLocal = Join-Path $parentDir "2076-voices\tools\ffmpeg\ffmpeg.exe"
        if (Test-Path -LiteralPath $ffLocal -PathType Leaf) {
            return @{ Kind = "ffmpeg"; Exe = $ffLocal }
        }
    }

    $vlcCandidates = @(
        "C:\Program Files\VideoLAN\VLC\vlc.exe",
        (Join-Path $env:ProgramFiles "VideoLAN\VLC\vlc.exe"),
        (Join-Path ${env:ProgramFiles(x86)} "VideoLAN\VLC\vlc.exe")
    ) | Where-Object { -not [string]::IsNullOrWhiteSpace($_) } | Select-Object -Unique
    foreach ($c in $vlcCandidates) {
        if (Test-Path -LiteralPath $c -PathType Leaf) {
            return @{ Kind = "vlc"; Exe = $c }
        }
    }
    $vlcCmd = Get-Command vlc -ErrorAction SilentlyContinue
    if ($null -ne $vlcCmd -and (Test-Path -LiteralPath $vlcCmd.Source -PathType Leaf)) {
        return @{ Kind = "vlc"; Exe = $vlcCmd.Source }
    }
    throw "Unable to locate ffmpeg or VLC for MP3->WAV decoding."
}

function Decode-Mp3ToStereoWav {
    param(
        [hashtable]$Decoder,
        [string]$InMp3,
        [string]$OutWav
    )
    $prevEap = $ErrorActionPreference
    try {
        $ErrorActionPreference = "Continue"
        if ($Decoder.Kind -eq "ffmpeg") {
            $out = & $Decoder.Exe -y -hide_banner -loglevel error -i $InMp3 -ac 2 -ar 48000 -c:a pcm_s16le $OutWav 2>&1 | Out-String
            $code = $LASTEXITCODE
        } else {
            $soutDst = if ($OutWav -match '\s') { "`"$OutWav`"" } else { $OutWav }
            $vArgs = @(
                "-I", "dummy",
                "--no-video",
                "--sout=#transcode{acodec=s16l,channels=2,samplerate=48000}:std{access=file,mux=wav,dst=$soutDst}",
                $InMp3,
                "vlc://quit"
            )
            $out = & $Decoder.Exe @vArgs 2>&1 | Out-String
            $code = $LASTEXITCODE
        }
    } finally {
        $ErrorActionPreference = $prevEap
    }
    if ($code -ne 0 -or -not (Test-Path -LiteralPath $OutWav -PathType Leaf)) {
        throw "Audio decode ($($Decoder.Kind)) failed for '$InMp3' (exit=$code):`n$out"
    }
}

function Normalize-SubtitleText {
    param([string]$Text)
    if ($null -eq $Text) { return "" }
    $s = $Text.Trim()
    # Normalize curly quotes & ellipsis to clean standard glyphs while preserving em-dash (U+2014)
    $s = $s.Replace([string][char]0x2018, "'").Replace([string][char]0x2019, "'")
    $s = $s.Replace([string][char]0x201C, '"').Replace([string][char]0x201D, '"')
    $s = $s.Replace([string][char]0x2026, "...")
    $s = $s.Replace([string][char]0x00A0, " ")
    return $s
}

function Parse-FrenchVanillaManifest {
    param([string]$ManifestPath)
    if (-not (Test-Path -LiteralPath $ManifestPath -PathType Leaf)) {
        throw "French-Vanilla manifest not found at '$ManifestPath'."
    }
    $raw = [System.IO.File]::ReadAllText($ManifestPath, [System.Text.Encoding]::UTF8)
    $lines = $raw -split "`r?`n"
    $map = @{}
    $currentClip = $null
    foreach ($ln in $lines) {
        if ($ln -match '^\s*([a-z0-9_]+)\.mp3\s*\|') {
            $currentClip = $Matches[1].Trim()
        } elseif ($null -ne $currentClip -and $ln -match '^\s*Spoken Line:\s*(.+?)\s*$') {
            $map[$currentClip] = Normalize-SubtitleText $Matches[1]
            $currentClip = $null
        }
    }
    return $map
}

function Parse-VoiceTxtDir {
    param([string]$TxtDir)
    if (-not (Test-Path -LiteralPath $TxtDir -PathType Container)) {
        throw "voice_txt directory not found at '$TxtDir'."
    }
    $map = @{}
    $charFiles = @(
        @{ File = "kiwi.txt";       Prefix = "kiwi" },
        @{ File = "lucy.txt";       Prefix = "lucy" },
        @{ File = "rebecca.txt";    Prefix = "rebecca" },
        @{ File = "ozob.txt";       Prefix = "ozob" },
        @{ File = "v_optional.txt"; Prefix = "v" },
        @{ File = "david.txt";      Prefix = "david" },
        @{ File = "falco.txt";      Prefix = "falco" },
        @{ File = "faraday.txt";    Prefix = "faraday" },
        @{ File = "johnny.txt";     Prefix = "johnny" },
        @{ File = "maine.txt";      Prefix = "maine" },
        @{ File = "mitch.txt";      Prefix = "mitch" },
        @{ File = "panam.txt";      Prefix = "panam" },
        @{ File = "smasher.txt";    Prefix = "smasher" },
        @{ File = "steve.txt";      Prefix = "steve" }
    )
    foreach ($cf in $charFiles) {
        $p = Join-Path $TxtDir $cf.File
        if (-not (Test-Path -LiteralPath $p -PathType Leaf)) {
            throw "Missing script file '$p'."
        }
        $raw = [System.IO.File]::ReadAllText($p, [System.Text.Encoding]::UTF8)
        $lines = $raw -split "`r?`n"
        for ($i = 0; $i -lt $lines.Count; $i++) {
            if ($lines[$i] -match '^\s*(\d{3})\s*\|') {
                $num = $Matches[1]
                $j = $i + 1
                while ($j -lt $lines.Count -and [string]::IsNullOrWhiteSpace($lines[$j])) {
                    $j++
                }
                if ($j -ge $lines.Count) {
                    throw "Missing spoken line after header '$($lines[$i])' in '$p'."
                }
                $spoken = Normalize-SubtitleText $lines[$j]
                if ($cf.Prefix -eq "v") {
                    $map["v_f_$num"] = $spoken
                    $map["v_m_$num"] = $spoken
                    $map["v_$num"] = $spoken
                } else {
                    $map["$($cf.Prefix)_$num"] = $spoken
                }
            }
        }
    }
    return $map
}

function Parse-CustomSubtitleSource {
    param([string]$ManifestPath)
    if ([string]::IsNullOrWhiteSpace($ManifestPath)) {
        throw "-SubtitleManifest is required when -SubtitleMode is CustomJson or Manifest."
    }
    $resolved = if ([System.IO.Path]::IsPathRooted($ManifestPath)) { $ManifestPath } else { Join-Path $RepoRoot $ManifestPath }
    if (-not (Test-Path -LiteralPath $resolved -PathType Leaf)) {
        throw "Subtitle manifest not found at '$resolved'."
    }
    if ($resolved -match '\.txt$') {
        return (Parse-FrenchVanillaManifest -ManifestPath $resolved)
    }
    $raw = [System.IO.File]::ReadAllText($resolved, [System.Text.Encoding]::UTF8)
    $obj = $raw | ConvertFrom-Json
    $map = @{}
    foreach ($prop in $obj.PSObject.Properties) {
        $k = $prop.Name
        if ($k.StartsWith("Edgerunners2076_VO_")) {
            $k = $k.Substring("Edgerunners2076_VO_".Length)
        }
        $map[$k] = Normalize-SubtitleText ([string]$prop.Value)
    }
    return $map
}

$csharpSource = @"
using System;
using System.IO;
using System.Security.Cryptography;
using System.Text;

public sealed class VoiceWemResult
{
    public double DurationSec;
    public int Frames;
    public int PcmBytes;
    public long WemBytes;
    public double PeakDbfs;
    public string Md5Hex;
}

public static class Cb2076VoiceWemBuilder
{
    private const int ExpectedSampleRate = 48000;
    private const int ExpectedChannels = 2;
    private const int ExpectedBitsPerSample = 16;
    private const int ExpectedBlockAlign = 4;

    public static VoiceWemResult BuildPassThroughWem(string wavPath, string outWemPath, double edgeFadeMs)
    {
        byte[] rawPcm = null;
        ushort fmtTag = 0;
        ushort channels = 0;
        uint sampleRate = 0;
        ushort bitsPerSample = 0;

        using (var fs = File.OpenRead(wavPath))
        using (var br = new BinaryReader(fs, Encoding.ASCII))
        {
            string riff = Encoding.ASCII.GetString(br.ReadBytes(4));
            br.ReadUInt32();
            string wave = Encoding.ASCII.GetString(br.ReadBytes(4));
            if (riff != "RIFF" || wave != "WAVE")
            {
                throw new InvalidDataException("Decoded file is not a valid RIFF/WAVE file: " + wavPath);
            }

            while (fs.Position + 8 <= fs.Length)
            {
                string cid = Encoding.ASCII.GetString(br.ReadBytes(4));
                uint csize = br.ReadUInt32();
                long cstart = fs.Position;
                if (cid == "fmt ")
                {
                    fmtTag = br.ReadUInt16();
                    channels = br.ReadUInt16();
                    sampleRate = br.ReadUInt32();
                    br.ReadUInt32();
                    br.ReadUInt16();
                    bitsPerSample = br.ReadUInt16();
                }
                else if (cid == "data")
                {
                    rawPcm = br.ReadBytes((int)csize);
                }
                fs.Position = cstart + csize + (csize & 1u);
            }
        }

        if (rawPcm == null || rawPcm.Length == 0)
        {
            throw new InvalidDataException("Missing PCM data chunk in WAV: " + wavPath);
        }
        if ((fmtTag != 1 && fmtTag != 0xFFFE) || channels != ExpectedChannels ||
            sampleRate != ExpectedSampleRate || bitsPerSample != ExpectedBitsPerSample)
        {
            throw new InvalidDataException(string.Format(
                "Unexpected WAV format in {0}: tag=0x{1:X}, ch={2}, sr={3}, bps={4}.",
                wavPath, fmtTag, channels, sampleRate, bitsPerSample));
        }

        int totalFrames = rawPcm.Length / ExpectedBlockAlign;
        int pcmBytes = totalFrames * ExpectedBlockAlign;
        double durationSec = (double)totalFrames / (double)ExpectedSampleRate;
        if (durationSec < 0.20)
        {
            throw new InvalidDataException(string.Format("Voice clip too short ({0:F3}s < 0.20s): {1}", durationSec, wavPath));
        }

        byte[] outPcm = new byte[pcmBytes];
        Buffer.BlockCopy(rawPcm, 0, outPcm, 0, pcmBytes);

        // Apply tiny ~5ms anti-click linear edge fades ONLY (zero compression/normalization/trimming)
        int fadeFrames = (int)Math.Round((edgeFadeMs / 1000.0) * ExpectedSampleRate);
        int maxFade = totalFrames / 4;
        if (fadeFrames > maxFade) fadeFrames = maxFade;
        if (fadeFrames > 0)
        {
            for (int i = 0; i < fadeFrames; i++)
            {
                double gIn = (double)i / (double)fadeFrames;
                ScaleStereoFrame(outPcm, i * ExpectedBlockAlign, gIn);

                int tailIdx = totalFrames - 1 - i;
                double gOut = (double)i / (double)fadeFrames;
                ScaleStereoFrame(outPcm, tailIdx * ExpectedBlockAlign, gOut);
            }
        }

        // Compute peak dBFS (assert <= -0.5 dBFS so mastered -17 LUFS / <= -1.0 dBTP clips never clip)
        double peak = 0.0;
        for (int pos = 0; pos < pcmBytes; pos += 2)
        {
            short sample = (short)(outPcm[pos] | (outPcm[pos + 1] << 8));
            double a = Math.Abs((double)sample / 32768.0);
            if (a > peak) peak = a;
        }
        double peakDbfs = peak <= 1e-12 ? -120.0 : 20.0 * Math.Log10(peak);
        if (peakDbfs > -0.5)
        {
            throw new InvalidDataException(string.Format(
                "Voice clip peak {0:F2} dBFS exceeds -0.50 dBFS ceiling: {1}", peakDbfs, wavPath));
        }

        byte[] md5Bytes;
        using (var md5 = MD5.Create())
        {
            md5Bytes = md5.ComputeHash(outPcm);
        }

        string outDir = Path.GetDirectoryName(outWemPath);
        if (!string.IsNullOrEmpty(outDir))
        {
            Directory.CreateDirectory(outDir);
        }

        // Native Wwise v150 AkPCM .wem layout (0x60-aligned data payload)
        uint riffSize = (uint)(88 + pcmBytes);
        byte[] fmtExtTail = new byte[] { 0x00, 0x00, 0x02, 0x31, 0x00, 0x00 };
        byte[] junkZeros = new byte[12];

        using (var fs = new FileStream(outWemPath, FileMode.Create, FileAccess.Write, FileShare.None))
        using (var bw = new BinaryWriter(fs))
        {
            bw.Write(Encoding.ASCII.GetBytes("RIFF"));
            bw.Write(riffSize);
            bw.Write(Encoding.ASCII.GetBytes("WAVE"));

            bw.Write(Encoding.ASCII.GetBytes("fmt "));
            bw.Write((uint)24);
            bw.Write((ushort)0xFFFE);
            bw.Write((ushort)ExpectedChannels);
            bw.Write((uint)ExpectedSampleRate);
            bw.Write((uint)192000);
            bw.Write((ushort)ExpectedBlockAlign);
            bw.Write((ushort)ExpectedBitsPerSample);
            bw.Write((ushort)6);
            bw.Write(fmtExtTail);

            bw.Write(Encoding.ASCII.GetBytes("hash"));
            bw.Write((uint)16);
            bw.Write(md5Bytes);

            bw.Write(Encoding.ASCII.GetBytes("junk"));
            bw.Write((uint)12);
            bw.Write(junkZeros);

            bw.Write(Encoding.ASCII.GetBytes("data"));
            bw.Write((uint)pcmBytes);
            if (fs.Position != 0x60L)
            {
                throw new InvalidDataException("WEM data offset mismatch: 0x" + fs.Position.ToString("X") + " (expected 0x60).");
            }
            bw.Write(outPcm);
        }

        return new VoiceWemResult
        {
            DurationSec = durationSec,
            Frames = totalFrames,
            PcmBytes = pcmBytes,
            WemBytes = new FileInfo(outWemPath).Length,
            PeakDbfs = peakDbfs,
            Md5Hex = BitConverter.ToString(md5Bytes).Replace("-", "")
        };
    }

    private static void ScaleStereoFrame(byte[] pcm, int byteOffset, double gain)
    {
        for (int ch = 0; ch < 2; ch++)
        {
            int pos = byteOffset + ch * 2;
            short sample = (short)(pcm[pos] | (pcm[pos + 1] << 8));
            int scaled = (int)Math.Round((double)sample * gain);
            if (scaled > 32767) scaled = 32767;
            if (scaled < -32768) scaled = -32768;
            pcm[pos] = (byte)(scaled & 0xFF);
            pcm[pos + 1] = (byte)((scaled >> 8) & 0xFF);
        }
    }

    public static void VerifyWemHeader(string wemPath)
    {
        using (var fs = File.OpenRead(wemPath))
        using (var br = new BinaryReader(fs, Encoding.ASCII))
        {
            if (fs.Length < 0x64)
            {
                throw new InvalidDataException("WEM too small: " + wemPath);
            }
            string riff = Encoding.ASCII.GetString(br.ReadBytes(4));
            uint riffSize = br.ReadUInt32();
            string wave = Encoding.ASCII.GetString(br.ReadBytes(4));
            if (riff != "RIFF" || wave != "WAVE" || riffSize != (uint)(fs.Length - 8))
            {
                throw new InvalidDataException("Invalid RIFF/WAVE header in WEM: " + wemPath);
            }
            fs.Position = 0x58;
            string dataTag = Encoding.ASCII.GetString(br.ReadBytes(4));
            uint dataSize = br.ReadUInt32();
            if (dataTag != "data" || dataSize == 0 || (dataSize % 4u) != 0u || (0x60L + dataSize) != fs.Length)
            {
                throw new InvalidDataException("Invalid 0x60-aligned data chunk in WEM: " + wemPath);
            }
        }
    }
}
"@

if (-not ("Cb2076VoiceWemBuilder" -as [type])) {
    Add-Type -TypeDefinition $csharpSource -Language CSharp
}

try {
    Write-Host "=== Building Voice Pack: $ArchiveStem.archive (Mode=$SubtitleMode, Dir='$ResolvedVoiceDir') ==="
    $Decoder = Resolve-AudioDecoder
    Write-Host "[1/5] Using audio decoder: $($Decoder.Kind) ('$($Decoder.Exe)')."

    # Load subtitle map according to mode
    $subMap = $null
    if ($SubtitleMode -eq "FrenchVanilla") {
        $mPath = if (-not [string]::IsNullOrWhiteSpace($SubtitleManifest)) {
            if ([System.IO.Path]::IsPathRooted($SubtitleManifest)) { $SubtitleManifest } else { Join-Path $RepoRoot $SubtitleManifest }
        } else {
            Join-Path $ResolvedVoiceDir "manifest.txt"
        }
        $subMap = Parse-FrenchVanillaManifest -ManifestPath $mPath
    } elseif ($SubtitleMode -eq "Script") {
        $tDir = if (-not [string]::IsNullOrWhiteSpace($SubtitleManifest)) {
            if ([System.IO.Path]::IsPathRooted($SubtitleManifest)) { $SubtitleManifest } else { Join-Path $RepoRoot $SubtitleManifest }
        } else {
            Join-Path $RepoRoot "voice_txt"
        }
        $subMap = Parse-VoiceTxtDir -TxtDir $tDir
    } else {
        $subMap = Parse-CustomSubtitleSource -ManifestPath $SubtitleManifest
    }

    foreach ($slot in $VoiceSlots) {
        $cid = $slot.ClipId
        $mp3Path = Join-Path $ResolvedVoiceDir "${cid}.mp3"
        if (-not (Test-Path -LiteralPath $mp3Path -PathType Leaf)) {
            throw "Missing required voice clip MP3: '$mp3Path'."
        }
        if (-not $subMap.ContainsKey($cid) -or [string]::IsNullOrWhiteSpace($subMap[$cid])) {
            throw "Missing subtitle text for clip '$cid' under SubtitleMode='$SubtitleMode'."
        }
    }
    if (-not $subMap.ContainsKey("v_001") -or [string]::IsNullOrWhiteSpace($subMap["v_001"])) {
        $subMap["v_001"] = $subMap["v_f_001"]
    }
    Write-Host "[2/5] Validated all $($VoiceSlots.Count) MP3 clips and $ExpectedLocKeyCount subtitle entries (pack_id='$PackName')."

    if (Test-Path -LiteralPath $WorkDir) {
        Remove-Item -LiteralPath $WorkDir -Recurse -Force
    }
    $WavDir = Join-Path $WorkDir "wav"
    $InJsonDir = Join-Path $WorkDir "in_json"
    $StageRoot = Join-Path $WorkDir $ArchiveStem
    $StageMediaDir = Join-Path $StageRoot "base\sound\soundbanks\media"
    $StageLocDir = Join-Path $StageRoot "edgerunners2076\localization\en-us"
    $VerifyDir = Join-Path $WorkDir "verify"
    New-Item -ItemType Directory -Path $WavDir, $InJsonDir, $StageMediaDir, $StageLocDir, $VerifyDir -Force | Out-Null

    Write-Host "[3/5] Decoding $($VoiceSlots.Count) MP3s -> 48kHz dual-mono stereo S16LE WAV -> 0x60-aligned AkPCM .wem..."
    $totalWemBytes = 0L
    foreach ($slot in $VoiceSlots) {
        $cid = $slot.ClipId
        $sid = $slot.SourceId
        $mp3Path = Join-Path $ResolvedVoiceDir "${cid}.mp3"
        $wavPath = Join-Path $WavDir "${cid}.wav"
        $wemPath = Join-Path $StageMediaDir "${sid}.wem"

        Decode-Mp3ToStereoWav -Decoder $Decoder -InMp3 $mp3Path -OutWav $wavPath
        $res = [Cb2076VoiceWemBuilder]::BuildPassThroughWem($wavPath, $wemPath, 5.0)
        $totalWemBytes += $res.WemBytes
        Write-Host ("      {0,-12} -> {1}.wem | {2:F2}s | Peak {3:F2} dBFS | {4,9} B" -f $cid, $sid, $res.DurationSec, $res.PeakDbfs, $res.WemBytes)
    }

    # Build CR2W JsonResource onscreens_voice.json
    Write-Host "[4/5] Cooking CR2W onscreens_voice.json ($ExpectedLocKeyCount Edgerunners2076_VO_* entries)..."
    $wkitEntries = New-Object System.Collections.ArrayList
    foreach ($slot in $VoiceSlots) {
        $cid = $slot.ClipId
        $txt = [string]$subMap[$cid]
        $wkitEntries.Add([ordered]@{
            '$type' = "localizationPersistenceOnScreenEntry"
            femaleVariant = $txt
            maleVariant = ""
            primaryKey = "0"
            secondaryKey = "Edgerunners2076_VO_${cid}"
        }) | Out-Null
    }
    # Motel flirt choice prompt key
    $wkitEntries.Add([ordered]@{
        '$type' = "localizationPersistenceOnScreenEntry"
        femaleVariant = [string]$subMap["v_001"]
        maleVariant = ""
        primaryKey = "0"
        secondaryKey = "Edgerunners2076_VO_v_001"
    }) | Out-Null
    # Active pack ID telemetry key
    $wkitEntries.Add([ordered]@{
        '$type' = "localizationPersistenceOnScreenEntry"
        femaleVariant = [string]$PackName
        maleVariant = ""
        primaryKey = "0"
        secondaryKey = "Edgerunners2076_VO_pack_id"
    }) | Out-Null

    $wkitDto = [ordered]@{
        Header = [ordered]@{
            WKitJsonVersion = "0.0.9"
            GameVersion = 2500
            DataType = "CR2W"
        }
        Data = [ordered]@{
            Version = 195
            BuildVersion = 0
            RootChunk = [ordered]@{
                '$type' = "JsonResource"
                cookingPlatform = "PLATFORM_PC"
                root = [ordered]@{
                    HandleId = "0"
                    Data = [ordered]@{
                        '$type' = "localizationPersistenceOnScreenEntries"
                        entries = @($wkitEntries)
                    }
                }
            }
        }
    }

    $inJsonJson = Join-Path $InJsonDir "onscreens_voice.json.json"
    $dtoText = $wkitDto | ConvertTo-Json -Depth 20
    [System.IO.File]::WriteAllText($inJsonJson, $dtoText, (New-Object System.Text.UTF8Encoding($false)))

    $deserOut = Invoke-Wkit -Arguments @("convert", "deserialize", $inJsonJson, "-o", $StageLocDir)
    if ($deserOut -match "\[\s*\d+:\s*Error") {
        throw "WolvenKit CLI convert deserialize reported an error:`n$deserOut"
    }
    $cookedLocPath = Join-Path $StageLocDir "onscreens_voice.json"
    if (-not (Test-Path -LiteralPath $cookedLocPath -PathType Leaf)) {
        throw "Cooked CR2W file not found at '$cookedLocPath'."
    }

    if (-not (Test-Path -LiteralPath $OutArchiveDir)) {
        New-Item -ItemType Directory -Path $OutArchiveDir -Force | Out-Null
    }
    if (Test-Path -LiteralPath $OutArchivePath) {
        Remove-Item -LiteralPath $OutArchivePath -Force
    }

    Write-Host "[5/5] Packing '$OutArchivePath' & running WolvenKit round-trip verification..."
    Invoke-Wkit -Arguments @("pack", $StageRoot, "-o", $OutArchiveDir) | Out-Null
    if (-not (Test-Path -LiteralPath $OutArchivePath -PathType Leaf)) {
        throw "Packed archive not found at '$OutArchivePath'."
    }

    $infoOut = Invoke-Wkit -Arguments @("archiveinfo", "-l", $OutArchivePath)
    $expectedLocDepot = "edgerunners2076\localization\en-us\onscreens_voice.json"
    if ($infoOut -notmatch [regex]::Escape($expectedLocDepot)) {
        throw "archiveinfo -l missing '$expectedLocDepot':`n$infoOut"
    }
    foreach ($slot in $VoiceSlots) {
        $wemDepot = "base\sound\soundbanks\media\$($slot.SourceId).wem"
        if ($infoOut -notmatch [regex]::Escape($wemDepot)) {
            throw "archiveinfo -l missing '$wemDepot':`n$infoOut"
        }
    }

    $unbundleDir = Join-Path $VerifyDir "unbundled"
    $rtDir = Join-Path $VerifyDir "roundtrip"
    New-Item -ItemType Directory -Path $unbundleDir, $rtDir -Force | Out-Null
    Invoke-Wkit -Arguments @("unbundle", $OutArchivePath, "-o", $unbundleDir) | Out-Null

    foreach ($slot in $VoiceSlots) {
        $extWem = Join-Path $unbundleDir "base\sound\soundbanks\media\$($slot.SourceId).wem"
        if (-not (Test-Path -LiteralPath $extWem -PathType Leaf)) {
            throw "Round-trip missing extracted WEM: '$extWem'."
        }
        [Cb2076VoiceWemBuilder]::VerifyWemHeader($extWem)
    }

    $extLoc = Join-Path $unbundleDir $expectedLocDepot
    Invoke-Wkit -Arguments @("convert", "serialize", $extLoc, "-o", $rtDir) | Out-Null
    $rtJsonPath = Join-Path $rtDir "onscreens_voice.json.json"
    $rtObj = Get-Content -LiteralPath $rtJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $rtEntries = @($rtObj.Data.RootChunk.root.Data.entries)
    if ($rtEntries.Count -ne $ExpectedLocKeyCount) {
        throw "Round-trip onscreens_voice.json entry count mismatch: $($rtEntries.Count) != $ExpectedLocKeyCount."
    }
    $packIdEntry = $rtEntries | Where-Object { $_.secondaryKey -eq "Edgerunners2076_VO_pack_id" } | Select-Object -First 1
    if ($null -eq $packIdEntry -or $packIdEntry.femaleVariant -ne $PackName) {
        throw "Round-trip Edgerunners2076_VO_pack_id mismatch (expected '$PackName')."
    }

    $archSize = (Get-Item -LiteralPath $OutArchivePath).Length
    Write-Host ("SUCCESS: Built & verified '{0}' ({1} B, {4} WEMs [{2} B raw], {5} LocKeys, pack_id='{3}')." -f `
        $OutArchivePath, $archSize, $totalWemBytes, $PackName, $VoiceSlots.Count, $ExpectedLocKeyCount) -ForegroundColor Green
} finally {
    if (Test-Path -LiteralPath $WorkDir) {
        Remove-Item -LiteralPath $WorkDir -Recurse -Force -ErrorAction SilentlyContinue
    }
    $env:DOTNET_ROOT = $prevDotnetRoot
}
