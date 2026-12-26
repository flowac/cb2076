param(
    [string]$GameDir = "",
    [string]$OutArchiveDir = "",
    [double]$LeadTrimSeconds = -1.0
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$WkitCli = Join-Path $RepoRoot "tools\WolvenKit.Console\WolvenKit.CLI.exe"
$SourceMp3 = Join-Path $RepoRoot "assets\nocop55n1_b5.mp3"
if (-not (Test-Path -LiteralPath $SourceMp3 -PathType Leaf)) {
    $legacyMp3 = Join-Path $RepoRoot "nocop55n1_b5.mp3"
    if (Test-Path -LiteralPath $legacyMp3 -PathType Leaf) {
        $SourceMp3 = $legacyMp3
    }
}
if ([string]::IsNullOrWhiteSpace($OutArchiveDir)) {
    $OutArchiveDir = Join-Path $RepoRoot "archive\pc\mod"
}
$OutArchivePath = Join-Path $OutArchiveDir "Edgerunners2076_Audio.archive"
$WorkDir = Join-Path $env:TEMP ("cb2076_audio_build_{0}_{1}" -f $PID, [guid]::NewGuid().ToString("N").Substring(0, 8))

if (-not (Test-Path -LiteralPath $WkitCli -PathType Leaf)) {
    throw "Missing WolvenKit.CLI.exe at '$WkitCli'."
}
if (-not (Test-Path -LiteralPath $SourceMp3 -PathType Leaf)) {
    throw "Missing source MP3 at '$SourceMp3'."
}

function Resolve-VlcExe {
    $candidates = New-Object System.Collections.Generic.List[string]
    $candidates.Add("C:\Program Files\VideoLAN\VLC\vlc.exe")
    if (-not [string]::IsNullOrWhiteSpace($env:ProgramFiles)) {
        $candidates.Add((Join-Path $env:ProgramFiles "VideoLAN\VLC\vlc.exe"))
    }
    if (-not [string]::IsNullOrWhiteSpace(${env:ProgramFiles(x86)})) {
        $candidates.Add((Join-Path ${env:ProgramFiles(x86)} "VideoLAN\VLC\vlc.exe"))
    }
    foreach ($c in ($candidates | Select-Object -Unique)) {
        if (Test-Path -LiteralPath $c -PathType Leaf) {
            return $c
        }
    }
    $cmd = Get-Command vlc -ErrorAction SilentlyContinue
    if ($null -ne $cmd -and (Test-Path -LiteralPath $cmd.Source -PathType Leaf)) {
        return $cmd.Source
    }
    throw "Unable to locate VLC (expected at 'C:\Program Files\VideoLAN\VLC\vlc.exe' or in PATH)."
}

function Test-ValidGameDir {
    param([string]$Candidate)
    if ([string]::IsNullOrWhiteSpace($Candidate)) { return $false }
    if (-not (Test-Path -LiteralPath $Candidate -PathType Container)) { return $false }
    $soundbanksArch = Join-Path $Candidate "archive\pc\content\audio_2_soundbanks.archive"
    return (Test-Path -LiteralPath $soundbanksArch -PathType Leaf)
}

function Resolve-Cp2077GameDir {
    param([string]$ExplicitDir)

    $candidates = New-Object System.Collections.Generic.List[string]

    if (-not [string]::IsNullOrWhiteSpace($ExplicitDir)) {
        if (Test-ValidGameDir $ExplicitDir) {
            return (Resolve-Path -LiteralPath $ExplicitDir).Path
        }
        throw "Provided -GameDir does not contain archive\pc\content\audio_2_soundbanks.archive: '$ExplicitDir'."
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

    throw "Unable to locate a Cyberpunk 2077 installation with archive\pc\content\audio_2_soundbanks.archive. Pass -GameDir or set CP2077_DIR."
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

$csharpSource = @"
using System;
using System.Collections.Generic;
using System.IO;
using System.Runtime.InteropServices;
using System.Security.Cryptography;
using System.Text;

public sealed class WemBuildResult
{
    public double RawDurationSec;
    public double TrimStartSec;
    public double TrimEndSec;
    public int TrimmedFrames;
    public double TrimmedDurationMs;
    public double TrimmedDurationSec;
    public int PcmBytes;
    public long WemBytes;
    public string Md5Hex;
    public double PreIntro0To60RmsDbfs;
    public double PostIntro0To60RmsDbfs;
    public double PreFullRmsDbfs;
    public double PostFullRmsDbfs;
    public double PrePeakDbfs;
    public double PostPeakDbfs;
    public double AppliedMakeupDb;
}

public sealed class VoMixResult
{
    public int ClipCount;
    public double TotalVoSec;
    public int FirstStartMs;
    public int LastEndMs;
    public double OutputDurationSec;
}

public sealed class BnkPatchResult
{
    public long FileSize;
    public long PlayActionOffset;
    public long StopActionOffset;
    public long SoundOffset;
    public uint PatchedPlayTargetId;
    public uint PatchedStopTargetId;
    public uint PatchedOverrideBusId;
    public uint PatchedDirectParentId;
    public long SlotAPlayActionOffset;
    public long SlotAStopActionOffset;
    public long SlotASoundOffset;
    public uint PatchedSlotAPlayTargetId;
    public uint PatchedSlotAStopTargetId;
    public uint PatchedSlotAStopFadeMs;
    public uint PatchedSlotAPluginId;
    public uint PatchedSlotAMemSize;
    public uint PatchedSlotAOverrideBusId;
    public uint PatchedSlotADirectParentId;
    public uint PatchedSlotAAttenId;
    public byte PatchedSlotAPos3D;
    public long SlotBPlayActionOffset;
    public long SlotBStopActionOffset;
    public long SlotBSoundOffset;
    public uint PatchedSlotBPlayTargetId;
    public uint PatchedSlotBStopTargetId;
    public uint PatchedSlotBStopDelayMs;
    public uint PatchedSlotBStopFadeMs;
    public uint PatchedSlotBPluginId;
    public uint PatchedSlotBMemSize;
    public uint PatchedSlotBOverrideBusId;
    public uint PatchedSlotBDirectParentId;
    public int PatchedVoicePlayCount;
    public int NeuteredVoiceExtraActionCount;
    public int AppendedVoiceSoundCount;
    public int AppendedWave2SoundCount;
    public uint PatchedHircObjectCount;
}

public static class Cb2076AudioBuilder
{
    private const int ExpectedSampleRate = 48000;
    private const int ExpectedChannels = 2;
    private const int ExpectedBitsPerSample = 16;
    private const int ExpectedBlockAlign = 4;
    private const long ExpectedVanillaBnkSize = 70839060L;
    // 70839060 + 24*54 (Wave-1 CAkSound) + 37*54 (Wave-2 CAkSound) + 1172 (CAkSwitchCntr 207690001) + 27 (Play 207690002) + 26 (Stop 207690003)
    private const long ExpectedPatchedBnkSize = 70843579L;

    private static uint WwiseFnv1_32(string name)
    {
        uint hash = 2166136261u;
        string lower = name.ToLowerInvariant();
        for (int i = 0; i < lower.Length; i++)
        {
            unchecked
            {
                hash = (hash * 16777619u) ^ (byte)lower[i];
            }
        }
        return hash;
    }

    [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
    private static extern bool SetDllDirectory(string lpPathName);

    [DllImport("wwtools.dll", CallingConvention = CallingConvention.Cdecl)]
    private static extern UIntPtr get_wem_to_ogg_size(byte[] wemData, UIntPtr wemSize);

    [DllImport("wwtools.dll", CallingConvention = CallingConvention.Cdecl)]
    private static extern UIntPtr wem_to_ogg(byte[] wemData, UIntPtr wemSize, byte[] oggBuf, UIntPtr oggBufSize);

    public static int ConvertWemToOgg(string wwtoolsDir, string wemPath, string oggPath)
    {
        if (!SetDllDirectory(wwtoolsDir))
        {
            throw new InvalidOperationException("SetDllDirectory failed for '" + wwtoolsDir + "'.");
        }
        byte[] wemBytes = File.ReadAllBytes(wemPath);
        if (wemBytes.Length < 16)
        {
            throw new InvalidDataException("WEM file too small: " + wemPath);
        }
        UIntPtr neededPtr = get_wem_to_ogg_size(wemBytes, (UIntPtr)wemBytes.Length);
        ulong needed = neededPtr.ToUInt64();
        if (needed <= 4UL || needed > 64UL * 1024UL * 1024UL)
        {
            throw new InvalidDataException("wwtools.dll get_wem_to_ogg_size returned invalid size " + needed + " for " + wemPath);
        }
        byte[] oggBuf = new byte[(int)needed];
        UIntPtr resPtr = wem_to_ogg(wemBytes, (UIntPtr)wemBytes.Length, oggBuf, (UIntPtr)oggBuf.Length);
        ulong resCode = resPtr.ToUInt64();
        if (resCode == 0UL)
        {
            throw new InvalidDataException("wwtools.dll wem_to_ogg failed (returned 0) for " + wemPath);
        }
        int outLen = (resCode > 4UL && resCode <= (ulong)oggBuf.Length) ? (int)resCode : oggBuf.Length;
        if (oggBuf[0] != (byte)'O' || oggBuf[1] != (byte)'g' || oggBuf[2] != (byte)'g' || oggBuf[3] != (byte)'S')
        {
            throw new InvalidDataException("Converted OGG does not begin with OggS magic for " + wemPath);
        }
        string outDir = Path.GetDirectoryName(oggPath);
        if (!string.IsNullOrEmpty(outDir))
        {
            Directory.CreateDirectory(outDir);
        }
        if (outLen == oggBuf.Length)
        {
            File.WriteAllBytes(oggPath, oggBuf);
        }
        else
        {
            byte[] trimmed = new byte[outLen];
            Buffer.BlockCopy(oggBuf, 0, trimmed, 0, outLen);
            File.WriteAllBytes(oggPath, trimmed);
        }
        return outLen;
    }

    private static byte[] ReadWavPcmStereo48k(string wavPath)
    {
        using (var fs = File.OpenRead(wavPath))
        using (var br = new BinaryReader(fs))
        {
            if (fs.Length < 44)
            {
                throw new InvalidDataException("Decoded WAV file is too small: " + fs.Length + " bytes (" + wavPath + ").");
            }
            string riff = Encoding.ASCII.GetString(br.ReadBytes(4));
            br.ReadUInt32(); // fileSize - 8
            string wave = Encoding.ASCII.GetString(br.ReadBytes(4));
            if (riff != "RIFF" || wave != "WAVE")
            {
                throw new InvalidDataException("Decoded file is not a valid RIFF/WAVE header: " + wavPath);
            }

            bool foundFmt = false;
            bool foundData = false;
            byte[] pcmRaw = null;

            while (fs.Position + 8 <= fs.Length)
            {
                string chunkId = Encoding.ASCII.GetString(br.ReadBytes(4));
                uint chunkSize = br.ReadUInt32();
                long chunkStart = fs.Position;

                if (chunkId == "fmt ")
                {
                    if (chunkSize < 16)
                    {
                        throw new InvalidDataException("Invalid WAV fmt chunk size: " + chunkSize);
                    }
                    ushort audioFormat = br.ReadUInt16();
                    ushort numChannels = br.ReadUInt16();
                    uint sampleRate = br.ReadUInt32();
                    uint byteRate = br.ReadUInt32();
                    ushort blockAlign = br.ReadUInt16();
                    ushort bitsPerSample = br.ReadUInt16();

                    if (audioFormat != 1 || numChannels != ExpectedChannels || sampleRate != ExpectedSampleRate ||
                        bitsPerSample != ExpectedBitsPerSample || blockAlign != ExpectedBlockAlign || byteRate != 192000)
                    {
                        throw new InvalidDataException(string.Format(
                            "Unexpected WAV format in {6}: fmt={0}, ch={1}, sr={2}, avg={3}, align={4}, bps={5}",
                            audioFormat, numChannels, sampleRate, byteRate, blockAlign, bitsPerSample, wavPath));
                    }
                    foundFmt = true;
                }
                else if (chunkId == "data")
                {
                    if (chunkSize == 0 || (chunkSize % ExpectedBlockAlign) != 0)
                    {
                        throw new InvalidDataException("Invalid WAV data chunk size (not 4-byte frame aligned): " + chunkSize);
                    }
                    if (chunkStart + chunkSize > fs.Length)
                    {
                        throw new InvalidDataException("WAV data chunk extends beyond EOF.");
                    }
                    pcmRaw = br.ReadBytes((int)chunkSize);
                    foundData = true;
                }

                long nextPos = chunkStart + chunkSize + (chunkSize & 1u);
                if (nextPos > fs.Length) nextPos = fs.Length;
                fs.Position = nextPos;
            }

            if (!foundFmt || !foundData || pcmRaw == null)
            {
                throw new InvalidDataException("WAV missing required fmt or data chunk: " + wavPath);
            }
            return pcmRaw;
        }
    }

    public static VoMixResult MixVoiceoverOntoBedWav(string bedWavPath, double minTotalDurationSec, string[] voWavPaths, int[] voStartMs, string outWavPath, double bedDuckGain, double voGain)
    {
        if (voWavPaths == null || voWavPaths.Length == 0 || voStartMs == null || voWavPaths.Length != voStartMs.Length)
        {
            throw new InvalidDataException("MixVoiceoverOntoBedWav requires non-empty matching voWavPaths and voStartMs arrays.");
        }
        bool hasBed = !string.IsNullOrEmpty(bedWavPath);
        byte[] bedPcm = hasBed ? ReadWavPcmStereo48k(bedWavPath) : null;
        int bedFrames = hasBed ? (bedPcm.Length / ExpectedBlockAlign) : (int)Math.Round(minTotalDurationSec * (double)ExpectedSampleRate);
        int minFrames = (int)Math.Round(minTotalDurationSec * (double)ExpectedSampleRate);
        if (bedFrames < minFrames)
        {
            bedFrames = minFrames;
        }

        byte[][] voClips = new byte[voWavPaths.Length][];
        int[] voLens = new int[voWavPaths.Length];
        int[] voStarts = new int[voWavPaths.Length];
        int totalVoFrames = 0;
        int maxClipEndFrame = bedFrames;
        for (int c = 0; c < voWavPaths.Length; c++)
        {
            if (voStartMs[c] < 0)
            {
                throw new InvalidDataException("Negative voStartMs at index " + c + ": " + voStartMs[c]);
            }
            voClips[c] = ReadWavPcmStereo48k(voWavPaths[c]);
            voLens[c] = voClips[c].Length / ExpectedBlockAlign;
            voStarts[c] = (int)Math.Round((double)voStartMs[c] * ((double)ExpectedSampleRate / 1000.0));
            totalVoFrames += voLens[c];
            int endF = voStarts[c] + voLens[c];
            if (endF > maxClipEndFrame)
            {
                maxClipEndFrame = endF;
            }
        }

        int outFrames = Math.Max(bedFrames, maxClipEndFrame);
        double[] voL = new double[outFrames];
        double[] voR = new double[outFrames];
        bool[] duckMask = new bool[outFrames];

        int leadTrimMask = (int)Math.Round(0.250 * ExpectedSampleRate);  // 250ms inside ~305ms baked-in leading silence
        int trailTrimMask = (int)Math.Round(0.350 * ExpectedSampleRate); // 350ms inside ~450ms baked-in trailing silence
        int minSpeechForTrim = (int)Math.Round(0.600 * ExpectedSampleRate);

        for (int c = 0; c < voClips.Length; c++)
        {
            byte[] clip = voClips[c];
            int frames = voLens[c];
            int startF = voStarts[c];
            int endF = startF + frames;
            for (int i = 0; i < frames; i++)
            {
                int dst = startF + i;
                int pos = i * ExpectedBlockAlign;
                short sL = (short)(clip[pos] | (clip[pos + 1] << 8));
                short sR = (short)(clip[pos + 2] | (clip[pos + 3] << 8));
                voL[dst] += (double)sL / 32768.0;
                voR[dst] += (double)sR / 32768.0;
            }
            int duckStart = frames >= minSpeechForTrim ? (startF + leadTrimMask) : startF;
            int duckEnd = frames >= minSpeechForTrim ? (endF - trailTrimMask) : endF;
            if (duckStart < 0) duckStart = 0;
            if (duckEnd > outFrames) duckEnd = outFrames;
            for (int d = duckStart; d < duckEnd; d++)
            {
                duckMask[d] = true;
            }
        }

        // Smooth 50ms ramp ducking envelope on the TV bed during active speech (keeps 0.00..3.43s intro jingle at full 1.0)
        int rampFrames = ExpectedSampleRate / 20; // 50 ms = 2400 frames
        double rampStep = (1.0 - bedDuckGain) / (double)rampFrames;
        double curBedGain = 1.0;
        byte[] outPcm = new byte[outFrames * ExpectedBlockAlign];
        for (int i = 0; i < outFrames; i++)
        {
            double targetGain = duckMask[i] ? bedDuckGain : 1.0;
            if (curBedGain > targetGain)
            {
                curBedGain = Math.Max(targetGain, curBedGain - rampStep);
            }
            else if (curBedGain < targetGain)
            {
                curBedGain = Math.Min(targetGain, curBedGain + rampStep);
            }

            double bL = 0.0;
            double bR = 0.0;
            if (hasBed && i < (bedPcm.Length / ExpectedBlockAlign))
            {
                int bPos = i * ExpectedBlockAlign;
                short bsL = (short)(bedPcm[bPos] | (bedPcm[bPos + 1] << 8));
                short bsR = (short)(bedPcm[bPos + 2] | (bedPcm[bPos + 3] << 8));
                bL = (double)bsL / 32768.0;
                bR = (double)bsR / 32768.0;
            }

            double mixL = bL * curBedGain + voL[i] * voGain;
            double mixR = bR * curBedGain + voR[i] * voGain;
            if (mixL > 1.0) mixL = 1.0;
            if (mixL < -1.0) mixL = -1.0;
            if (mixR > 1.0) mixR = 1.0;
            if (mixR < -1.0) mixR = -1.0;
            int qL = (int)Math.Round(mixL * 32768.0);
            int qR = (int)Math.Round(mixR * 32768.0);
            if (qL > 32767) qL = 32767;
            if (qL < -32768) qL = -32768;
            if (qR > 32767) qR = 32767;
            if (qR < -32768) qR = -32768;
            int oPos = i * ExpectedBlockAlign;
            outPcm[oPos] = (byte)(qL & 0xFF);
            outPcm[oPos + 1] = (byte)((qL >> 8) & 0xFF);
            outPcm[oPos + 2] = (byte)(qR & 0xFF);
            outPcm[oPos + 3] = (byte)((qR >> 8) & 0xFF);
        }

        string outDir = Path.GetDirectoryName(outWavPath);
        if (!string.IsNullOrEmpty(outDir))
        {
            Directory.CreateDirectory(outDir);
        }
        using (var fs = new FileStream(outWavPath, FileMode.Create, FileAccess.Write, FileShare.None))
        using (var bw = new BinaryWriter(fs))
        {
            uint dataBytes = (uint)outPcm.Length;
            bw.Write(Encoding.ASCII.GetBytes("RIFF"));
            bw.Write((uint)(36u + dataBytes));
            bw.Write(Encoding.ASCII.GetBytes("WAVE"));
            bw.Write(Encoding.ASCII.GetBytes("fmt "));
            bw.Write((uint)16);
            bw.Write((ushort)1);
            bw.Write((ushort)ExpectedChannels);
            bw.Write((uint)ExpectedSampleRate);
            bw.Write((uint)192000);
            bw.Write((ushort)ExpectedBlockAlign);
            bw.Write((ushort)ExpectedBitsPerSample);
            bw.Write(Encoding.ASCII.GetBytes("data"));
            bw.Write(dataBytes);
            bw.Write(outPcm);
        }

        int lastIdx = voClips.Length - 1;
        int lastEndMs = (int)Math.Round(((double)(voStarts[lastIdx] + voLens[lastIdx]) * 1000.0) / (double)ExpectedSampleRate);
        return new VoMixResult
        {
            ClipCount = voClips.Length,
            TotalVoSec = (double)totalVoFrames / (double)ExpectedSampleRate,
            FirstStartMs = voStartMs[0],
            LastEndMs = lastEndMs,
            OutputDurationSec = (double)outFrames / (double)ExpectedSampleRate
        };
    }

    public static WemBuildResult BuildWemFromWav(string rawWavPath, string outWemPath, double leadTrimSeconds)
    {
        return BuildWemFromWav(rawWavPath, outWemPath, leadTrimSeconds, 4.0);
    }

    public static WemBuildResult BuildWemFromWav(string rawWavPath, string outWemPath, double leadTrimSeconds, double minIntroLiftDb)
    {
        byte[] pcmRaw = ReadWavPcmStereo48k(rawWavPath);

        int totalFrames = pcmRaw.Length / ExpectedBlockAlign;
        int windowFrames = ExpectedSampleRate / 20; // 50 ms = 2400 frames
        int hopFrames = ExpectedSampleRate / 100;   // 10 ms = 480 frames
        if (totalFrames <= windowFrames * 2)
        {
            throw new InvalidDataException("Decoded audio is too short: " + totalFrames + " frames.");
        }

        int startFrame;
        if (leadTrimSeconds >= 0.0)
        {
            startFrame = (int)Math.Round(leadTrimSeconds * ExpectedSampleRate);
            if (startFrame < 0) startFrame = 0;
            if (startFrame >= totalFrames - windowFrames)
            {
                throw new InvalidDataException("LeadTrimSeconds exceeds audio duration.");
            }
        }
        else
        {
            startFrame = -1;
            for (int f = 0; f + windowFrames <= totalFrames; f += hopFrames)
            {
                double dbfs = ComputeWindowRmsDbfs(pcmRaw, f, windowFrames);
                if (dbfs >= -36.0)
                {
                    startFrame = f;
                    break;
                }
            }
            if (startFrame < 0)
            {
                throw new InvalidDataException("Auto-trim failed: no 50ms window reached >= -36.0 dBFS.");
            }
        }

        int endFrame = totalFrames;
        for (int f = totalFrames - windowFrames; f >= startFrame; f -= hopFrames)
        {
            double dbfs = ComputeWindowRmsDbfs(pcmRaw, f, windowFrames);
            if (dbfs >= -45.0)
            {
                endFrame = Math.Min(totalFrames, f + windowFrames);
                break;
            }
        }

        int trimmedFrames = endFrame - startFrame;
        if (trimmedFrames < ExpectedSampleRate)
        {
            throw new InvalidDataException("Trimmed audio is shorter than 1 second (" + trimmedFrames + " frames).");
        }

        int pcmBytes = trimmedFrames * ExpectedBlockAlign;
        double[] left = new double[trimmedFrames];
        double[] right = new double[trimmedFrames];
        int srcBase = startFrame * ExpectedBlockAlign;
        for (int i = 0; i < trimmedFrames; i++)
        {
            int pos = srcBase + i * ExpectedBlockAlign;
            short sL = (short)(pcmRaw[pos] | (pcmRaw[pos + 1] << 8));
            short sR = (short)(pcmRaw[pos + 2] | (pcmRaw[pos + 3] << 8));
            left[i] = (double)sL / 32768.0;
            right[i] = (double)sR / 32768.0;
        }

        int introFrames = Math.Min(trimmedFrames, 60 * ExpectedSampleRate);
        double preIntroRms = ComputeStereoRmsDbfs(left, right, 0, introFrames);
        double preFullRms = ComputeStereoRmsDbfs(left, right, 0, trimmedFrames);
        double prePeak = ComputeStereoPeakDbfs(left, right, 0, trimmedFrames);

        // 1) Stereo-linked RMS/envelope dynamic range compression (30ms attack / 350ms release, 6dB soft knee, -24 dBFS threshold, 2.8:1 ratio)
        const double CompThreshDb = -24.0;
        const double CompRatio = 2.8;
        const double CompKneeDb = 6.0;
        double attCoeff = Math.Exp(-1.0 / (0.030 * ExpectedSampleRate));
        double relCoeff = Math.Exp(-1.0 / (0.350 * ExpectedSampleRate));
        double envSq = 0.0;
        for (int i = 0; i < trimmedFrames; i++)
        {
            double energy = 0.5 * (left[i] * left[i] + right[i] * right[i]);
            if (energy > envSq)
            {
                envSq = attCoeff * envSq + (1.0 - attCoeff) * energy;
            }
            else
            {
                envSq = relCoeff * envSq + (1.0 - relCoeff) * energy;
            }
            double envDb = 10.0 * Math.Log10(Math.Max(envSq, 1e-12));
            double overDb = envDb - CompThreshDb;
            double grDb;
            if (2.0 * overDb < -CompKneeDb)
            {
                grDb = 0.0;
            }
            else if (2.0 * Math.Abs(overDb) <= CompKneeDb)
            {
                double x = overDb + (CompKneeDb * 0.5);
                grDb = -(1.0 - (1.0 / CompRatio)) * (x * x) / (2.0 * CompKneeDb);
            }
            else
            {
                grDb = -(1.0 - (1.0 / CompRatio)) * overDb;
            }
            double g = Math.Pow(10.0, grDb / 20.0);
            left[i] *= g;
            right[i] *= g;
        }

        // 2) Makeup gain targeting quiet 0-60s intro ~ -18.0 dBFS while capping overall RMS <= -14.0 dBFS
        double compIntroRms = ComputeStereoRmsDbfs(left, right, 0, introFrames);
        double compFullRms = ComputeStereoRmsDbfs(left, right, 0, trimmedFrames);
        double makeupDb = -18.0 - compIntroRms;
        double maxMakeupForFull = -14.0 - compFullRms;
        if (makeupDb > maxMakeupForFull)
        {
            makeupDb = maxMakeupForFull;
        }
        double minMakeupDb = minIntroLiftDb > 0.0 ? minIntroLiftDb : 0.0;
        if (makeupDb < minMakeupDb) makeupDb = minMakeupDb;
        if (makeupDb > 12.0) makeupDb = 12.0;
        double makeupLin = Math.Pow(10.0, makeupDb / 20.0);
        for (int i = 0; i < trimmedFrames; i++)
        {
            left[i] *= makeupLin;
            right[i] *= makeupLin;
        }

        // 3) Stereo-linked lookahead soft-knee peak limiter capped at -1.0 dBFS
        const double LimCeilingDb = -1.0;
        const double LimKneeStartDb = -2.5;
        double limCeilingLin = Math.Pow(10.0, LimCeilingDb / 20.0);
        double limKneeSpan = LimCeilingDb - LimKneeStartDb;
        int lookahead = ExpectedSampleRate / 250; // 4 ms = 192 frames
        double[] instPeak = new double[trimmedFrames];
        for (int i = 0; i < trimmedFrames; i++)
        {
            double aL = Math.Abs(left[i]);
            double aR = Math.Abs(right[i]);
            instPeak[i] = aL > aR ? aL : aR;
        }

        // Sliding window max over [i, min(N-1, i+lookahead)] via O(N) monotonic deque
        int[] deq = new int[trimmedFrames];
        int head = 0;
        int tail = 0;
        double[] lookaheadPeak = new double[trimmedFrames];
        int winRight = 0;
        for (int i = 0; i < trimmedFrames; i++)
        {
            int targetRight = Math.Min(trimmedFrames - 1, i + lookahead);
            while (winRight <= targetRight)
            {
                while (tail > head && instPeak[deq[tail - 1]] <= instPeak[winRight])
                {
                    tail--;
                }
                deq[tail++] = winRight;
                winRight++;
            }
            while (head < tail && deq[head] < i)
            {
                head++;
            }
            lookaheadPeak[i] = instPeak[deq[head]];
        }

        double limAtt = Math.Exp(-1.0 / (0.002 * ExpectedSampleRate));
        double limRel = Math.Exp(-1.0 / (0.080 * ExpectedSampleRate));
        double smoothedGain = 1.0;
        for (int i = 0; i < trimmedFrames; i++)
        {
            double pk = lookaheadPeak[i];
            double targetGain = 1.0;
            if (pk > 1e-12)
            {
                double pkDb = 20.0 * Math.Log10(pk);
                if (pkDb > LimKneeStartDb)
                {
                    double outDb = LimCeilingDb - limKneeSpan * Math.Exp(-(pkDb - LimKneeStartDb) / limKneeSpan);
                    targetGain = Math.Pow(10.0, (outDb - pkDb) / 20.0);
                }
            }
            if (targetGain < smoothedGain)
            {
                smoothedGain = limAtt * smoothedGain + (1.0 - limAtt) * targetGain;
            }
            else
            {
                smoothedGain = limRel * smoothedGain + (1.0 - limRel) * targetGain;
            }
            double finalGain = smoothedGain;
            if (instPeak[i] * finalGain > limCeilingLin)
            {
                finalGain = limCeilingLin / instPeak[i];
            }
            left[i] *= finalGain;
            right[i] *= finalGain;
        }

        // 4) Apply 25ms linear fade-in (1200 frames) and 50ms linear fade-out (2400 frames)
        int fadeInFrames = Math.Min(1200, trimmedFrames / 4);
        int fadeOutFrames = Math.Min(2400, trimmedFrames / 4);
        for (int i = 0; i < fadeInFrames; i++)
        {
            double gain = (double)i / (double)fadeInFrames;
            left[i] *= gain;
            right[i] *= gain;
        }
        for (int i = 0; i < fadeOutFrames; i++)
        {
            int frameIdx = trimmedFrames - 1 - i;
            double gain = (double)i / (double)fadeOutFrames;
            left[frameIdx] *= gain;
            right[frameIdx] *= gain;
        }

        // Quantize stereo doubles to 16-bit signed PCM
        byte[] trimmedPcm = new byte[pcmBytes];
        for (int i = 0; i < trimmedFrames; i++)
        {
            int pos = i * ExpectedBlockAlign;
            int qL = (int)Math.Round(left[i] * 32768.0);
            int qR = (int)Math.Round(right[i] * 32768.0);
            if (qL > 32767) qL = 32767;
            if (qL < -32768) qL = -32768;
            if (qR > 32767) qR = 32767;
            if (qR < -32768) qR = -32768;
            trimmedPcm[pos] = (byte)(qL & 0xFF);
            trimmedPcm[pos + 1] = (byte)((qL >> 8) & 0xFF);
            trimmedPcm[pos + 2] = (byte)(qR & 0xFF);
            trimmedPcm[pos + 3] = (byte)((qR >> 8) & 0xFF);
        }

        double postIntroRms = ComputeStereoRmsDbfs(left, right, 0, introFrames);
        double postFullRms = ComputeStereoRmsDbfs(left, right, 0, trimmedFrames);
        double postPeak = ComputeStereoPeakDbfs(left, right, 0, trimmedFrames);
        if (postPeak > -0.9)
        {
            throw new InvalidDataException(string.Format(
                "Post-DSP peak exceeded safety ceiling: {0:F2} dBFS (expected <= -0.90 dBFS).", postPeak));
        }
        if (minIntroLiftDb > 0.0 && postIntroRms < preIntroRms + minIntroLiftDb)
        {
            throw new InvalidDataException(string.Format(
                "Post-DSP intro 0-60s RMS lift too small: {0:F2} -> {1:F2} dBFS.", preIntroRms, postIntroRms));
        }

        byte[] md5Bytes;
        using (var md5 = MD5.Create())
        {
            md5Bytes = md5.ComputeHash(trimmedPcm);
        }

        string outDir = Path.GetDirectoryName(outWemPath);
        if (!string.IsNullOrEmpty(outDir))
        {
            Directory.CreateDirectory(outDir);
        }

        // Native Wwise v150 PCM .wem layout (exact match to vanilla 335727656.wem):
        //   RIFF (12) + fmt (8+24=32) + hash (8+16=24) + junk (8+12=20) + data (8+pcmBytes) = 96 + pcmBytes
        //   data payload starts at exact offset 0x60 (96 B, 32-byte aligned)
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
                throw new InvalidDataException("WEM data payload offset mismatch: 0x" + fs.Position.ToString("X") + " (expected 0x60).");
            }
            bw.Write(trimmedPcm);
        }

        double trimmedSec = (double)trimmedFrames / (double)ExpectedSampleRate;
        return new WemBuildResult
        {
            RawDurationSec = (double)totalFrames / (double)ExpectedSampleRate,
            TrimStartSec = (double)startFrame / (double)ExpectedSampleRate,
            TrimEndSec = (double)endFrame / (double)ExpectedSampleRate,
            TrimmedFrames = trimmedFrames,
            TrimmedDurationSec = trimmedSec,
            TrimmedDurationMs = trimmedSec * 1000.0,
            PcmBytes = pcmBytes,
            WemBytes = new FileInfo(outWemPath).Length,
            Md5Hex = BitConverter.ToString(md5Bytes).Replace("-", ""),
            PreIntro0To60RmsDbfs = preIntroRms,
            PostIntro0To60RmsDbfs = postIntroRms,
            PreFullRmsDbfs = preFullRms,
            PostFullRmsDbfs = postFullRms,
            PrePeakDbfs = prePeak,
            PostPeakDbfs = postPeak,
            AppliedMakeupDb = makeupDb
        };
    }

    private static double ComputeStereoRmsDbfs(double[] left, double[] right, int startFrame, int frameCount)
    {
        double sumSq = 0.0;
        int end = Math.Min(left.Length, startFrame + frameCount);
        int count = end - startFrame;
        if (count <= 0) return -120.0;
        for (int i = startFrame; i < end; i++)
        {
            sumSq += left[i] * left[i] + right[i] * right[i];
        }
        double rms = Math.Sqrt(sumSq / (double)(count * 2));
        if (rms <= 1e-12) return -120.0;
        return 20.0 * Math.Log10(rms);
    }

    private static double ComputeStereoPeakDbfs(double[] left, double[] right, int startFrame, int frameCount)
    {
        double peak = 0.0;
        int end = Math.Min(left.Length, startFrame + frameCount);
        for (int i = startFrame; i < end; i++)
        {
            double aL = Math.Abs(left[i]);
            double aR = Math.Abs(right[i]);
            if (aL > peak) peak = aL;
            if (aR > peak) peak = aR;
        }
        if (peak <= 1e-12) return -120.0;
        return 20.0 * Math.Log10(peak);
    }

    private static double ComputeWindowRmsDbfs(byte[] pcm, int startFrame, int windowFrames)
    {
        double sumSq = 0.0;
        int offset = startFrame * ExpectedBlockAlign;
        int endOffset = offset + windowFrames * ExpectedBlockAlign;
        for (int pos = offset; pos < endOffset; pos += 2)
        {
            short sample = (short)(pcm[pos] | (pcm[pos + 1] << 8));
            double s = (double)sample / 32768.0;
            sumSq += s * s;
        }
        double rms = Math.Sqrt(sumSq / (double)(windowFrames * ExpectedChannels));
        if (rms <= 1e-12) return -120.0;
        return 20.0 * Math.Log10(rms);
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

    public static BnkPatchResult PatchCpMusicBnk(string bnkPath)
    {
        long origSize = new FileInfo(bnkPath).Length;
        if (origSize != ExpectedVanillaBnkSize)
        {
            throw new InvalidDataException("Unexpected cp_music.bnk size: " + origSize + " (expected " + ExpectedVanillaBnkSize + ").");
        }

        const uint PlayActionId = 912978375u;    // Play in mus_q115_mikoshi_START (Event 1481598075)
        const uint StopActionId = 848886798u;    // Stop in mus_q115_mikoshi_STOP (Event 2563342809)
        const uint VanillaSwitchCntrId = 32818603u;
        const uint TargetSoundId = 94701693u;    // 2D AkPCM st=2 Sound -> 445148059.wem
        const uint TargetSourceId = 445148059u;
        const uint TargetParentId = 8085187u;
        const uint MusicQuestBusId = 0x3F9551EDu; // FNV("music_quest")
        const uint FinalBoardsBusId = 0x2B4B8920u; // BUS_Music_FinalBoards (immune to ST_Bink / ST_Loading_Screen / Dead_Yes / Pause)

        // Dead/Placeholder Slot A: Report #1 n54_news_5 -> q004_placeholder_ambient_on / _off -> SND 52671480 -> media\248854244.wem
        const uint SlotAPlayActionId = 689890646u;
        const uint SlotAStopActionId = 177071028u;
        const uint SlotAVanillaTargetId = 808351029u;
        const uint SlotATargetSoundId = 52671480u;
        const uint SlotASourceId = 248854244u;
        const uint SlotAVanillaParentId = 696815865u;

        // Dead/E3 Slot B: Report #2 n54_news_7 -> mus_e3demo_end_short_01_START / 02_STOP -> SND 470267292 -> media\4407377.wem
        // NOTE: Do NOT reuse q000_nomad_sc_06_chase_galena_pavement_skid_01, quad_interleaved_test, or q202_sc_06__ending_cutscene
        // (they share vanilla Sound targets 94701693 / 52671480 / 470267292).
        const uint SlotBPlayActionId = 917245688u;
        const uint SlotBStopActionId = 126166600u;
        const uint SlotBVanillaTargetId = 929851853u;
        const uint SlotBTargetSoundId = 470267292u;
        const uint SlotBSourceId = 4407377u;
        const uint SlotBVanillaParentId = 131901288u;

        // 24 Verified 100%-Dead Wave-1 Voice Pack Slots (direct CAkSound 207600001..207600024 on root `vo` bus 0x5B770C24)
        // + 37 Wave-2 Voice Pack Slots (207600025..207600061) multiplexed under State-driven CAkSwitchCntr 207690001
        const uint VoBusId = 0x5B770C24u;
        const uint VoiceSlotBaseId = 207600001u;
        const int Wave1VoiceSlotCount = 24;
        const int Wave2VoiceSlotCount = 37;
        const int TotalVoiceSlotCount = Wave1VoiceSlotCount + Wave2VoiceSlotCount; // 61
        const uint Wave2SwitchCntrId = 207690001u;
        const uint Wave2PlayActionId = 207690002u;
        const uint Wave2StopActionId = 207690003u;
        const uint Wave2PlayEventId = 359033821u;   // cp_bumpers_temp_sfx_music_stop (1-action dead event)
        const uint Wave2StopEventId = 2471362451u;  // cp_intro_temp_sfx_music_stop (1-action dead event)
        const uint VanillaSwitchCntrTemplateId = 805573957u; // State-driven (eGroupType=1) CAkSwitchCntr template
        const uint VanillaPlay18TemplateId = 21034113u;      // 18B pure Play action template
        const uint NeuterSentinelId = 207699999u;

        // Self-test Wwise FNV1-32 implementation against known vanilla hashes
        if (WwiseFnv1_32("vo") != VoBusId ||
            WwiseFnv1_32("cp_bumpers_temp_sfx_music_stop") != Wave2PlayEventId ||
            WwiseFnv1_32("cp_intro_temp_sfx_music_stop") != Wave2StopEventId)
        {
            throw new InvalidOperationException("WwiseFnv1_32 self-test failed.");
        }
        uint wave2StateGroupId = WwiseFnv1_32("er2076_vo_slot");
        uint wave2DefaultStateId = WwiseFnv1_32("er2076_025");
        uint[] wave2StateIds = new uint[Wave2VoiceSlotCount];
        for (int w = 0; w < Wave2VoiceSlotCount; w++)
        {
            wave2StateIds[w] = WwiseFnv1_32(string.Format("er2076_{0:D3}", 25 + w));
        }

        var voicePlayActions = new Dictionary<uint, uint>
        {
            // 14 pure 1-action Play-only events (slots 207600001..207600014)
            { 552414895u,  207600001u }, // kiwi_001    -> cp_bumpers_temp_sfx_music_start
            { 113384784u,  207600002u }, // kiwi_002    -> cp_intro_temp_sfx_music_start
            { 210904815u,  207600003u }, // lucy_001    -> mus_e3_asian_market_01
            { 75786417u,   207600004u }, // lucy_002    -> mus_e3_asian_market_02
            { 735087298u,  207600005u }, // lucy_003    -> mus_e3_gomorrah_club_01
            { 906969970u,  207600006u }, // lucy_004    -> mus_e3_gomorrah_club_01_inside_cut
            { 592377918u,  207600007u }, // rebecca_001 -> mus_e3_spa_place
            { 464890197u,  207600008u }, // rebecca_002 -> mus_custom_radio_off_the_leash
            { 352170665u,  207600009u }, // rebecca_003 -> mus_custom_radio_ratatata
            { 297315400u,  207600010u }, // ozob_001    -> mus_custom_radio_user_friendly
            { 375296457u,  207600011u }, // ozob_002    -> mus_custom_radio_when_its_war
            { 1049167719u, 207600012u }, // ozob_003    -> q014_sc_02a_drift
            { 652140657u,  207600013u }, // ozob_004    -> amb_ext_street_busy_quad_test_I (zero 0x3A 500ms fade-in)
            { 755218302u,  207600014u }, // ozob_005    -> mq049_braindance_start (zero 0x39 400ms delay)
            // 10 dead/cut/E3/dev multi-action events with unshared extra actions neutered (slots 207600015..207600024)
            { 893242403u,  207600015u }, // ozob_006    -> q014_sc_02a_destroy_gate
            { 590607913u,  207600016u }, // ozob_007    -> dev_drone_q302_sc_01_octant_arrival
            { 990567843u,  207600017u }, // ozob_008    -> mus_e3demo_end_long_START
            { 367466350u,  207600018u }, // ozob_009    -> mus_e3demo_end_START
            { 509621574u,  207600019u }, // ozob_010    -> mus_q305_planning_START_TEMP
            { 861581566u,  207600020u }, // ozob_011    -> mus_radio_track1
            { 317346824u,  207600021u }, // ozob_012    -> mus_radio_track2
            { 23207564u,   207600022u }, // ozob_013    -> mus_Miles_Davis_Generique_1
            { 149229960u,  207600023u }, // v_f_001     -> mus_radio_init
            { 732482098u,  207600024u }  // v_m_001     -> mus_radio_mute
        };

        var neuterObjectActions = new HashSet<uint>
        {
            1006291813u, // q014_sc_02a_destroy_gate 2nd Play
            265822456u,  // dev_drone_q302_sc_01_octant_arrival Pause (global -> GameObject sentinel)
            1043568628u, // dev_drone_q302_sc_01_octant_arrival Resume (global -> GameObject sentinel)
            484821340u,  // mus_e3demo_end_long_START Stop
            544304085u,  // mus_e3demo_end_START Pause #1
            944757769u,  // mus_e3demo_end_START Pause #2
            628338341u,  // mus_Miles_Davis_Generique_1 0x13 action
            591102110u,  // mus_radio_init Pause
            997218145u   // mus_radio_mute Pause
        };

        var neuterSetStateActions = new HashSet<uint>
        {
            131784u,    // mus_e3demo_end_long_START SetState
            379284850u, // mus_e3demo_end_START SetState
            759451981u, // mus_q305_planning_START_TEMP SetState
            356001199u, // mus_radio_track1 SetState
            37442282u   // mus_radio_track2 SetState
        };

        long playActionObjOff = -1;
        long stopActionObjOff = -1;
        long soundObjOff = -1;
        long slotAPlayActionObjOff = -1;
        long slotAStopActionObjOff = -1;
        long slotASoundObjOff = -1;
        long slotBPlayActionObjOff = -1;
        long slotBStopActionObjOff = -1;
        long slotBSoundObjOff = -1;
        long hircChunkSizeOff = -1;
        long hircCountOff = -1;
        uint origHircChunkSize = 0;
        uint origHircCount = 0;
        long hircEndPos = -1;
        long wave2PlayEventObjOff = -1;
        long wave2StopEventObjOff = -1;
        byte[] vanillaPure2DSoundTemplate = null;
        byte[] vanillaSwitchNodeBaseParamsTemplate = null;
        byte[] vanillaPlay18Template = null;
        byte[] vanillaStop17Template = null;
        var voicePlayOffsets = new Dictionary<uint, long>();
        var neuterObjectOffsets = new Dictionary<uint, long>();
        var neuterSetStateOffsets = new Dictionary<uint, long>();

        // Pass 1: Dynamically walk top-level chunks and HIRC entries, assert vanilla values, patch in-place, and tail-append 24 voice CAkSounds
        using (var fs = new FileStream(bnkPath, FileMode.Open, FileAccess.ReadWrite, FileShare.None))
        using (var br = new BinaryReader(fs, Encoding.ASCII, true))
        using (var bw = new BinaryWriter(fs, Encoding.ASCII, true))
        {
            bool foundHirc = false;
            while (fs.Position + 8 <= fs.Length)
            {
                string tag = Encoding.ASCII.GetString(br.ReadBytes(4));
                uint chunkSize = br.ReadUInt32();
                long chunkStart = fs.Position;

                if (tag == "HIRC")
                {
                    foundHirc = true;
                    hircChunkSizeOff = chunkStart - 4;
                    hircCountOff = chunkStart;
                    origHircChunkSize = chunkSize;
                    hircEndPos = chunkStart + chunkSize;
                    if (hircEndPos != fs.Length)
                    {
                        throw new InvalidDataException("Expected HIRC chunk at EOF (end=0x" + hircEndPos.ToString("X") + ", len=0x" + fs.Length.ToString("X") + ").");
                    }
                    uint hircCount = br.ReadUInt32();
                    origHircCount = hircCount;
                    for (uint i = 0; i < hircCount; i++)
                    {
                        long objStart = fs.Position;
                        byte objType = br.ReadByte();
                        uint objSize = br.ReadUInt32();
                        uint objId = br.ReadUInt32();
                        long payloadStart = fs.Position;
                        int payloadLen = (int)(objSize - 4);

                        if ((objId >= VoiceSlotBaseId && objId < VoiceSlotBaseId + (uint)TotalVoiceSlotCount) ||
                            objId == Wave2SwitchCntrId || objId == Wave2PlayActionId || objId == Wave2StopActionId)
                        {
                            throw new InvalidDataException("Collision in cp_music.bnk HIRC: custom Wave-1/Wave-2 ID " + objId + " already exists.");
                        }

                        if (objId == PlayActionId && objType == 3)
                        {
                            playActionObjOff = objStart;
                            byte[] p = br.ReadBytes(payloadLen);
                            if (p.Length < 6)
                            {
                                throw new InvalidDataException("Action 912978375 payload too short: " + p.Length);
                            }
                            byte scope = p[0];
                            byte actType = p[1];
                            uint targetId = BitConverter.ToUInt32(p, 2);
                            if (scope != 0x03 || actType != 0x04 || targetId != VanillaSwitchCntrId)
                            {
                                throw new InvalidDataException(string.Format(
                                    "Action 912978375 vanilla assertion failed (scope=0x{0:X2}, type=0x{1:X2}, target={2}).",
                                    scope, actType, targetId));
                            }
                            fs.Position = payloadStart + 2;
                            bw.Write(TargetSoundId);
                        }
                        else if (objId == StopActionId && objType == 3)
                        {
                            stopActionObjOff = objStart;
                            byte[] p = br.ReadBytes(payloadLen);
                            if (p.Length < 6)
                            {
                                throw new InvalidDataException("Action 848886798 payload too short: " + p.Length);
                            }
                            byte scope = p[0];
                            byte actType = p[1];
                            uint targetId = BitConverter.ToUInt32(p, 2);
                            if (scope != 0x03 || actType != 0x01 || targetId != VanillaSwitchCntrId)
                            {
                                throw new InvalidDataException(string.Format(
                                    "Action 848886798 vanilla assertion failed (scope=0x{0:X2}, type=0x{1:X2}, target={2}).",
                                    scope, actType, targetId));
                            }
                            fs.Position = payloadStart + 2;
                            bw.Write(TargetSoundId);
                        }
                        else if (objId == TargetSoundId && objType == 2)
                        {
                            soundObjOff = objStart;
                            byte[] p = br.ReadBytes(payloadLen);
                            if (p.Length != 45)
                            {
                                throw new InvalidDataException("Sound 94701693 payload length mismatch: " + p.Length + " (expected 45).");
                            }
                            vanillaPure2DSoundTemplate = (byte[])p.Clone();
                            uint pluginId = BitConverter.ToUInt32(p, 0);
                            byte streamType = p[4];
                            uint sourceId = BitConverter.ToUInt32(p, 5);
                            uint memSize = BitConverter.ToUInt32(p, 9);
                            byte srcBits = p[13];
                            byte numFx = p[15];
                            uint overrideBusId = BitConverter.ToUInt32(p, 18);
                            uint parentId = BitConverter.ToUInt32(p, 22);

                            if (pluginId != 0x00010001u || streamType != 2 || sourceId != TargetSourceId ||
                                memSize != 38496u || srcBits != 0x00 || numFx != 0 ||
                                overrideBusId != 0u || parentId != TargetParentId)
                            {
                                throw new InvalidDataException(string.Format(
                                    "Sound 94701693 vanilla assertion failed (plugin=0x{0:X8}, st={1}, src={2}, mem={3}, bits=0x{4:X2}, fx={5}, bus=0x{6:X8}, parent={7}).",
                                    pluginId, streamType, sourceId, memSize, srcBits, numFx, overrideBusId, parentId));
                            }
                            fs.Position = payloadStart + 18;
                            bw.Write(MusicQuestBusId);
                            bw.Write(0u); // directParentId = 0 (detach from ActorMixer 131901288 -18.0 dB bus attenuation)
                        }
                        else if (objId == SlotAPlayActionId && objType == 3)
                        {
                            slotAPlayActionObjOff = objStart;
                            byte[] p = br.ReadBytes(payloadLen);
                            if (p.Length < 6)
                            {
                                throw new InvalidDataException("Action 689890646 payload too short: " + p.Length);
                            }
                            if (p[0] != 0x03 || p[1] != 0x04 || BitConverter.ToUInt32(p, 2) != SlotAVanillaTargetId)
                            {
                                throw new InvalidDataException("Action 689890646 vanilla assertion failed.");
                            }
                            fs.Position = payloadStart + 2;
                            bw.Write(SlotATargetSoundId);
                        }
                        else if (objId == SlotAStopActionId && objType == 3)
                        {
                            slotAStopActionObjOff = objStart;
                            byte[] p = br.ReadBytes(payloadLen);
                            if (p.Length != 17)
                            {
                                throw new InvalidDataException("Action 177071028 payload length mismatch: " + p.Length + " (expected 17).");
                            }
                            if (p[0] != 0x03 || p[1] != 0x01 || BitConverter.ToUInt32(p, 2) != SlotAVanillaTargetId ||
                                p[7] != 1 || p[8] != 0x3A || BitConverter.ToUInt32(p, 9) != 1500u)
                            {
                                throw new InvalidDataException("Action 177071028 vanilla assertion failed.");
                            }
                            vanillaStop17Template = (byte[])p.Clone();
                            fs.Position = payloadStart + 2;
                            bw.Write(SlotATargetSoundId);
                            fs.Position = payloadStart + 9;
                            bw.Write(100u); // 0x3A TransitionTime = 100ms clean fade-out (no 0x39 delay)
                        }
                        else if (objId == SlotATargetSoundId && objType == 2)
                        {
                            slotASoundObjOff = objStart;
                            byte[] p = br.ReadBytes(payloadLen);
                            if (p.Length < 41)
                            {
                                throw new InvalidDataException("Sound 52671480 payload too short: " + p.Length);
                            }
                            if (BitConverter.ToUInt32(p, 0) != 0x00040001u || p[4] != 2 || BitConverter.ToUInt32(p, 5) != SlotASourceId ||
                                BitConverter.ToUInt32(p, 9) != 2038u || p[13] != 0x00 || p[15] != 0 ||
                                BitConverter.ToUInt32(p, 18) != 0x3CA844C8u || BitConverter.ToUInt32(p, 22) != SlotAVanillaParentId ||
                                p[27] != 2 || p[28] != 0x54 || p[29] != 0x55 ||
                                BitConverter.ToUInt32(p, 30) != 0u || BitConverter.ToUInt32(p, 34) != 0x2D6071C3u ||
                                p[39] != 0x03 || p[40] != 0x08)
                            {
                                throw new InvalidDataException("Sound 52671480 vanilla assertion failed.");
                            }
                            fs.Position = payloadStart + 0;
                            bw.Write(0x00010001u);      // AkPCM
                            fs.Position = payloadStart + 9;
                            bw.Write(38496u);           // frame-aligned inMemMediaSize
                            fs.Position = payloadStart + 18;
                            bw.Write(FinalBoardsBusId); // BUS_Music_FinalBoards
                            bw.Write(0u);               // directParentId = 0
                            fs.Position = payloadStart + 34;
                            bw.Write(0u);               // clear Attenuation shareSet ID (pure 2D)
                            fs.Position = payloadStart + 40;
                            bw.Write((byte)0x00);       // clear 3D positioning bits
                        }
                        else if (objId == SlotBPlayActionId && objType == 3)
                        {
                            slotBPlayActionObjOff = objStart;
                            byte[] p = br.ReadBytes(payloadLen);
                            if (p.Length < 6)
                            {
                                throw new InvalidDataException("Action 917245688 payload too short: " + p.Length);
                            }
                            if (p[0] != 0x03 || p[1] != 0x04 || BitConverter.ToUInt32(p, 2) != SlotBVanillaTargetId)
                            {
                                throw new InvalidDataException("Action 917245688 vanilla assertion failed.");
                            }
                            fs.Position = payloadStart + 2;
                            bw.Write(SlotBTargetSoundId);
                        }
                        else if (objId == SlotBStopActionId && objType == 3)
                        {
                            slotBStopActionObjOff = objStart;
                            byte[] p = br.ReadBytes(payloadLen);
                            if (p.Length < 18)
                            {
                                throw new InvalidDataException("Action 126166600 payload too short: " + p.Length);
                            }
                            if (p[0] != 0x03 || p[1] != 0x01 || BitConverter.ToUInt32(p, 2) != SlotBVanillaTargetId ||
                                p[7] != 2 || p[8] != 0x39 || p[9] != 0x3A ||
                                BitConverter.ToUInt32(p, 10) != 4000u || BitConverter.ToUInt32(p, 14) != 4000u)
                            {
                                throw new InvalidDataException("Action 126166600 vanilla assertion failed.");
                            }
                            fs.Position = payloadStart + 2;
                            bw.Write(SlotBTargetSoundId);
                            fs.Position = payloadStart + 10;
                            bw.Write(0u);   // 0x39 InitialDelay = 0ms (executes immediately at T=0ms)
                            bw.Write(100u); // 0x3A TransitionTime = 100ms clean fade-out
                        }
                        else if (objId == SlotBTargetSoundId && objType == 2)
                        {
                            slotBSoundObjOff = objStart;
                            byte[] p = br.ReadBytes(payloadLen);
                            if (p.Length < 30)
                            {
                                throw new InvalidDataException("Sound 470267292 payload too short: " + p.Length);
                            }
                            if (BitConverter.ToUInt32(p, 0) != 0x00040001u || p[4] != 2 || BitConverter.ToUInt32(p, 5) != SlotBSourceId ||
                                BitConverter.ToUInt32(p, 9) != 8582u || p[13] != 0x00 || p[15] != 0 ||
                                BitConverter.ToUInt32(p, 18) != 0u || BitConverter.ToUInt32(p, 22) != SlotBVanillaParentId ||
                                p[27] != 0 || p[28] != 0 || p[29] != 0x00)
                            {
                                throw new InvalidDataException("Sound 470267292 vanilla assertion failed.");
                            }
                            fs.Position = payloadStart + 0;
                            bw.Write(0x00010001u);      // AkPCM
                            fs.Position = payloadStart + 9;
                            bw.Write(38496u);           // frame-aligned inMemMediaSize
                            fs.Position = payloadStart + 18;
                            bw.Write(FinalBoardsBusId); // BUS_Music_FinalBoards
                            bw.Write(0u);               // directParentId = 0
                        }
                        else if (objType == 3 && voicePlayActions.ContainsKey(objId))
                        {
                            uint targetVoiceSoundId = voicePlayActions[objId];
                            byte[] p = br.ReadBytes(payloadLen);
                            if (p.Length < 6 || p[0] != 0x03 || p[1] != 0x04)
                            {
                                throw new InvalidDataException(string.Format(
                                    "Voice Play Action {0} vanilla assertion failed (len={1}, scope=0x{2:X2}, type=0x{3:X2}).",
                                    objId, p.Length, p.Length > 0 ? p[0] : 0, p.Length > 1 ? p[1] : 0));
                            }
                            fs.Position = payloadStart + 2;
                            bw.Write(targetVoiceSoundId);
                            if (objId == 652140657u)
                            {
                                if (p.Length < 13 || p[7] != 1 || p[8] != 0x3A)
                                {
                                    throw new InvalidDataException("Voice Play Action 652140657 missing expected 0x3A fade-in prop.");
                                }
                                fs.Position = payloadStart + 9;
                                bw.Write(0u); // Zero 500ms fade-in
                            }
                            else if (objId == 755218302u)
                            {
                                if (p.Length < 13 || p[7] != 1 || p[8] != 0x39)
                                {
                                    throw new InvalidDataException("Voice Play Action 755218302 missing expected 0x39 delay prop.");
                                }
                                fs.Position = payloadStart + 9;
                                bw.Write(0u); // Zero 400ms initial delay
                            }
                            voicePlayOffsets[objId] = objStart;
                        }
                        else if (objType == 3 && neuterObjectActions.Contains(objId))
                        {
                            byte[] p = br.ReadBytes(payloadLen);
                            if (p.Length < 6)
                            {
                                throw new InvalidDataException("Neuter object action " + objId + " payload too short: " + p.Length);
                            }
                            fs.Position = payloadStart + 0;
                            bw.Write((byte)0x03);        // Force GameObject scope (never global)
                            fs.Position = payloadStart + 2;
                            bw.Write(NeuterSentinelId);  // Nonexistent target sentinel
                            neuterObjectOffsets[objId] = objStart;
                        }
                        else if (objId == VanillaSwitchCntrTemplateId && objType == 6)
                        {
                            byte[] p = br.ReadBytes(payloadLen);
                            if (p.Length != 395 || p[31] != 0x01 || p[40] != 0x00)
                            {
                                throw new InvalidDataException("CAkSwitchCntr 805573957 vanilla assertion failed (len=" + p.Length + ").");
                            }
                            vanillaSwitchNodeBaseParamsTemplate = new byte[31];
                            Array.Copy(p, 0, vanillaSwitchNodeBaseParamsTemplate, 0, 31);
                        }
                        else if (objId == VanillaPlay18TemplateId && objType == 3)
                        {
                            byte[] p = br.ReadBytes(payloadLen);
                            if (p.Length != 18 || p[0] != 0x03 || p[1] != 0x04)
                            {
                                throw new InvalidDataException("Action 21034113 Play18 vanilla assertion failed (len=" + p.Length + ").");
                            }
                            vanillaPlay18Template = (byte[])p.Clone();
                        }
                        else if (objId == Wave2PlayEventId && objType == 4)
                        {
                            wave2PlayEventObjOff = objStart;
                            byte[] p = br.ReadBytes(payloadLen);
                            if (p.Length != 5 || p[0] != 1)
                            {
                                throw new InvalidDataException("Event 359033821 (cp_bumpers_temp_sfx_music_stop) vanilla assertion failed.");
                            }
                            fs.Position = payloadStart + 1;
                            bw.Write(Wave2PlayActionId);
                        }
                        else if (objId == Wave2StopEventId && objType == 4)
                        {
                            wave2StopEventObjOff = objStart;
                            byte[] p = br.ReadBytes(payloadLen);
                            if (p.Length != 5 || p[0] != 1)
                            {
                                throw new InvalidDataException("Event 2471362451 (cp_intro_temp_sfx_music_stop) vanilla assertion failed.");
                            }
                            fs.Position = payloadStart + 1;
                            bw.Write(Wave2StopActionId);
                        }
                        else if (objType == 3 && neuterSetStateActions.Contains(objId))
                        {
                            byte[] p = br.ReadBytes(payloadLen);
                            if (p.Length != 17 || p[0] != 0x01 || p[1] != 0x19)
                            {
                                throw new InvalidDataException("Neuter SetState action " + objId + " vanilla assertion failed.");
                            }
                            fs.Position = payloadStart + 2;
                            bw.Write(NeuterSentinelId);  // targetId
                            fs.Position = payloadStart + 9;
                            bw.Write(NeuterSentinelId);  // ulStateGroupID
                            bw.Write(NeuterSentinelId);  // ulTargetStateID
                            neuterSetStateOffsets[objId] = objStart;
                        }

                        fs.Position = payloadStart + payloadLen;
                    }

                    if (vanillaPure2DSoundTemplate == null ||
                        vanillaSwitchNodeBaseParamsTemplate == null ||
                        vanillaPlay18Template == null ||
                        vanillaStop17Template == null)
                    {
                        throw new InvalidDataException("Failed to clone one or more vanilla HIRC templates (Sound94701693/Switch805573957/Play21034113/Stop177071028).");
                    }

                    // Build State-driven CAkSwitchCntr (207690001) payload dynamically from vanilla 805573957 NodeBaseParams (31B)
                    // Total payload = 31 + 10 + (4 + 37*4) + (4 + 37*12) + (4 + 37*14) = 1163 B (object = 1172 B)
                    byte[] swPayload;
                    using (var swMs = new MemoryStream())
                    using (var swBw = new BinaryWriter(swMs))
                    {
                        byte[] nbp = (byte[])vanillaSwitchNodeBaseParamsTemplate.Clone();
                        Array.Copy(BitConverter.GetBytes(VoBusId), 0, nbp, 4, 4); // overrideBusId = `vo` (0x5B770C24)
                        Array.Copy(BitConverter.GetBytes(0u), 0, nbp, 8, 4);      // directParentId = 0
                        swBw.Write(nbp);
                        swBw.Write((byte)1);                 // eGroupType = 1 (State-driven)
                        swBw.Write(wave2StateGroupId);       // ulGroupID = FNV1_32("er2076_vo_slot")
                        swBw.Write(wave2DefaultStateId);     // ulDefaultSwitch = FNV1_32("er2076_025")
                        swBw.Write((byte)0);                 // bIsContinuousValidation = 0
                        // Children (37 Wave-2 CAkSound IDs)
                        swBw.Write((uint)Wave2VoiceSlotCount);
                        for (uint w = 0; w < (uint)Wave2VoiceSlotCount; w++)
                        {
                            swBw.Write(VoiceSlotBaseId + (uint)Wave1VoiceSlotCount + w);
                        }
                        // SwitchPackages (37 state -> single child mappings)
                        swBw.Write((uint)Wave2VoiceSlotCount);
                        for (int w = 0; w < Wave2VoiceSlotCount; w++)
                        {
                            swBw.Write(wave2StateIds[w]);
                            swBw.Write(1u);
                            swBw.Write(VoiceSlotBaseId + (uint)Wave1VoiceSlotCount + (uint)w);
                        }
                        // AkSwitchNodeParams (37 entries x 14B)
                        swBw.Write((uint)Wave2VoiceSlotCount);
                        for (uint w = 0; w < (uint)Wave2VoiceSlotCount; w++)
                        {
                            swBw.Write(VoiceSlotBaseId + (uint)Wave1VoiceSlotCount + w);
                            swBw.Write((byte)0x00); // byBitVector1
                            swBw.Write((byte)0x01); // byBitVector2 (eOnSwitchMode = 1)
                            swBw.Write(0u);         // FadeOutTime = 0ms
                            swBw.Write(0u);         // FadeInTime = 0ms
                        }
                        swPayload = swMs.ToArray();
                    }
                    if (swPayload.Length != 1163)
                    {
                        throw new InvalidDataException("Unexpected Wave-2 CAkSwitchCntr payload length: " + swPayload.Length + " (expected 1163).");
                    }

                    byte[] w2PlayPayload = (byte[])vanillaPlay18Template.Clone();
                    Array.Copy(BitConverter.GetBytes(Wave2SwitchCntrId), 0, w2PlayPayload, 2, 4);

                    byte[] w2StopPayload = (byte[])vanillaStop17Template.Clone();
                    Array.Copy(BitConverter.GetBytes(Wave2SwitchCntrId), 0, w2StopPayload, 2, 4);
                    Array.Copy(BitConverter.GetBytes(50u), 0, w2StopPayload, 9, 4); // 50ms clean fade-out

                    // Tail-append order (matches vanilla HIRC ordering: children -> SwitchCntr -> Actions):
                    //   24 Wave-1 CAkSound (54B each)
                    // + 37 Wave-2 CAkSound (54B each, directParentId = Wave2SwitchCntrId)
                    // + 1 CAkSwitchCntr (9 + 1163 = 1172B)
                    // + 1 CAkAction Play (9 + 18 = 27B)
                    // + 1 CAkAction Stop (9 + 17 = 26B)
                    uint addedObjects = (uint)(TotalVoiceSlotCount + 3);
                    uint addedBytes = (uint)(TotalVoiceSlotCount * 54 + (9 + swPayload.Length) + (9 + w2PlayPayload.Length) + (9 + w2StopPayload.Length));
                    fs.Position = hircChunkSizeOff;
                    bw.Write(origHircChunkSize + addedBytes);
                    fs.Position = hircCountOff;
                    bw.Write(origHircCount + addedObjects);

                    fs.Position = hircEndPos;
                    for (uint v = 0; v < (uint)TotalVoiceSlotCount; v++)
                    {
                        uint vId = VoiceSlotBaseId + v;
                        uint parentIdForSlot = (v < (uint)Wave1VoiceSlotCount) ? 0u : Wave2SwitchCntrId;
                        byte[] vPl = (byte[])vanillaPure2DSoundTemplate.Clone();
                        Array.Copy(BitConverter.GetBytes(0x00010001u), 0, vPl, 0, 4);      // AkPCM
                        vPl[4] = 2;                                                         // streaming external .wem
                        Array.Copy(BitConverter.GetBytes(vId), 0, vPl, 5, 4);               // sourceId = 207600001..207600061
                        Array.Copy(BitConverter.GetBytes(38496u), 0, vPl, 9, 4);            // frame-aligned inMemMediaSize
                        vPl[13] = 0x00;                                                     // srcBits
                        vPl[15] = 0;                                                        // numFx
                        Array.Copy(BitConverter.GetBytes(VoBusId), 0, vPl, 18, 4);          // overrideBusId = `vo` (0x5B770C24)
                        Array.Copy(BitConverter.GetBytes(parentIdForSlot), 0, vPl, 22, 4);  // 0 for Wave-1, 207690001 for Wave-2

                        bw.Write((byte)2);  // HIRC type = CAkSound
                        bw.Write(49u);      // objSize = 4 (objId) + 45 (payload)
                        bw.Write(vId);      // objId = 207600001..207600061
                        bw.Write(vPl);
                    }

                    // Append CAkSwitchCntr 207690001
                    bw.Write((byte)6);
                    bw.Write((uint)(4 + swPayload.Length));
                    bw.Write(Wave2SwitchCntrId);
                    bw.Write(swPayload);

                    // Append CAkAction Play 207690002
                    bw.Write((byte)3);
                    bw.Write((uint)(4 + w2PlayPayload.Length));
                    bw.Write(Wave2PlayActionId);
                    bw.Write(w2PlayPayload);

                    // Append CAkAction Stop 207690003
                    bw.Write((byte)3);
                    bw.Write((uint)(4 + w2StopPayload.Length));
                    bw.Write(Wave2StopActionId);
                    bw.Write(w2StopPayload);
                    break;
                }

                fs.Position = chunkStart + chunkSize;
            }

            if (!foundHirc || playActionObjOff < 0 || stopActionObjOff < 0 || soundObjOff < 0 ||
                slotAPlayActionObjOff < 0 || slotAStopActionObjOff < 0 || slotASoundObjOff < 0 ||
                slotBPlayActionObjOff < 0 || slotBStopActionObjOff < 0 || slotBSoundObjOff < 0 ||
                wave2PlayEventObjOff < 0 || wave2StopEventObjOff < 0 ||
                voicePlayOffsets.Count != Wave1VoiceSlotCount ||
                neuterObjectOffsets.Count != neuterObjectActions.Count ||
                neuterSetStateOffsets.Count != neuterSetStateActions.Count)
            {
                throw new InvalidDataException(string.Format(
                    "Missing target HIRC objects in cp_music.bnk (HIRC={0}, mik={1}/{2}/{3}, slotA={4}/{5}/{6}, slotB={7}/{8}/{9}, w2Evt={10}/{11}, voicePlay={12}/{13}, neuterObj={14}/{15}, neuterState={16}/{17}).",
                    foundHirc, playActionObjOff, stopActionObjOff, soundObjOff,
                    slotAPlayActionObjOff, slotAStopActionObjOff, slotASoundObjOff, slotBPlayActionObjOff, slotBStopActionObjOff, slotBSoundObjOff,
                    wave2PlayEventObjOff, wave2StopEventObjOff,
                    voicePlayOffsets.Count, Wave1VoiceSlotCount,
                    neuterObjectOffsets.Count, neuterObjectActions.Count,
                    neuterSetStateOffsets.Count, neuterSetStateActions.Count));
            }
        }

        // Pass 2: Assert exact deterministic post-patch size (70,843,579 B) and re-read all patched & appended bytes to verify
        long newSize = new FileInfo(bnkPath).Length;
        if (newSize != ExpectedPatchedBnkSize)
        {
            throw new InvalidDataException("cp_music.bnk size mismatch after HIRC tail-append patch: " + newSize + " != " + ExpectedPatchedBnkSize);
        }

        uint expectedAddedObjects = (uint)(TotalVoiceSlotCount + 3);
        uint expectedAddedBytes = (uint)(TotalVoiceSlotCount * 54 + 1172 + 27 + 26);

        var result = new BnkPatchResult
        {
            FileSize = newSize,
            PlayActionOffset = playActionObjOff,
            StopActionOffset = stopActionObjOff,
            SoundOffset = soundObjOff,
            SlotAPlayActionOffset = slotAPlayActionObjOff,
            SlotAStopActionOffset = slotAStopActionObjOff,
            SlotASoundOffset = slotASoundObjOff,
            SlotBPlayActionOffset = slotBPlayActionObjOff,
            SlotBStopActionOffset = slotBStopActionObjOff,
            SlotBSoundOffset = slotBSoundObjOff,
            PatchedVoicePlayCount = voicePlayOffsets.Count,
            NeuteredVoiceExtraActionCount = neuterObjectOffsets.Count + neuterSetStateOffsets.Count,
            AppendedVoiceSoundCount = TotalVoiceSlotCount,
            AppendedWave2SoundCount = Wave2VoiceSlotCount,
            PatchedHircObjectCount = origHircCount + expectedAddedObjects
        };

        using (var fs = File.OpenRead(bnkPath))
        using (var br = new BinaryReader(fs))
        {
            fs.Position = playActionObjOff + 9 + 2;
            result.PatchedPlayTargetId = br.ReadUInt32();

            fs.Position = stopActionObjOff + 9 + 2;
            result.PatchedStopTargetId = br.ReadUInt32();

            fs.Position = soundObjOff + 9 + 18;
            result.PatchedOverrideBusId = br.ReadUInt32();
            result.PatchedDirectParentId = br.ReadUInt32();

            fs.Position = slotAPlayActionObjOff + 9 + 2;
            result.PatchedSlotAPlayTargetId = br.ReadUInt32();
            fs.Position = slotAStopActionObjOff + 9 + 2;
            result.PatchedSlotAStopTargetId = br.ReadUInt32();
            fs.Position = slotAStopActionObjOff + 9 + 9;
            result.PatchedSlotAStopFadeMs = br.ReadUInt32();
            fs.Position = slotASoundObjOff + 9 + 0;
            result.PatchedSlotAPluginId = br.ReadUInt32();
            fs.Position = slotASoundObjOff + 9 + 9;
            result.PatchedSlotAMemSize = br.ReadUInt32();
            fs.Position = slotASoundObjOff + 9 + 18;
            result.PatchedSlotAOverrideBusId = br.ReadUInt32();
            result.PatchedSlotADirectParentId = br.ReadUInt32();
            fs.Position = slotASoundObjOff + 9 + 34;
            result.PatchedSlotAAttenId = br.ReadUInt32();
            fs.Position = slotASoundObjOff + 9 + 40;
            result.PatchedSlotAPos3D = br.ReadByte();

            fs.Position = slotBPlayActionObjOff + 9 + 2;
            result.PatchedSlotBPlayTargetId = br.ReadUInt32();
            fs.Position = slotBStopActionObjOff + 9 + 2;
            result.PatchedSlotBStopTargetId = br.ReadUInt32();
            fs.Position = slotBStopActionObjOff + 9 + 10;
            result.PatchedSlotBStopDelayMs = br.ReadUInt32();
            result.PatchedSlotBStopFadeMs = br.ReadUInt32();
            fs.Position = slotBSoundObjOff + 9 + 0;
            result.PatchedSlotBPluginId = br.ReadUInt32();
            fs.Position = slotBSoundObjOff + 9 + 9;
            result.PatchedSlotBMemSize = br.ReadUInt32();
            fs.Position = slotBSoundObjOff + 9 + 18;
            result.PatchedSlotBOverrideBusId = br.ReadUInt32();
            result.PatchedSlotBDirectParentId = br.ReadUInt32();

            if (result.PatchedPlayTargetId != TargetSoundId ||
                result.PatchedStopTargetId != TargetSoundId ||
                result.PatchedOverrideBusId != MusicQuestBusId ||
                result.PatchedDirectParentId != 0u ||
                result.PatchedSlotAPlayTargetId != SlotATargetSoundId ||
                result.PatchedSlotAStopTargetId != SlotATargetSoundId ||
                result.PatchedSlotAStopFadeMs != 100u ||
                result.PatchedSlotAPluginId != 0x00010001u ||
                result.PatchedSlotAMemSize != 38496u ||
                result.PatchedSlotAOverrideBusId != FinalBoardsBusId ||
                result.PatchedSlotADirectParentId != 0u ||
                result.PatchedSlotAAttenId != 0u ||
                result.PatchedSlotAPos3D != 0x00 ||
                result.PatchedSlotBPlayTargetId != SlotBTargetSoundId ||
                result.PatchedSlotBStopTargetId != SlotBTargetSoundId ||
                result.PatchedSlotBStopDelayMs != 0u ||
                result.PatchedSlotBStopFadeMs != 100u ||
                result.PatchedSlotBPluginId != 0x00010001u ||
                result.PatchedSlotBMemSize != 38496u ||
                result.PatchedSlotBOverrideBusId != FinalBoardsBusId ||
                result.PatchedSlotBDirectParentId != 0u)
            {
                throw new InvalidDataException("Post-patch verification of cp_music.bnk failed across one or more base slots.");
            }

            // Verify HIRC header counts
            fs.Position = hircChunkSizeOff;
            if (br.ReadUInt32() != origHircChunkSize + expectedAddedBytes ||
                br.ReadUInt32() != origHircCount + expectedAddedObjects)
            {
                throw new InvalidDataException("Post-patch HIRC header size/count verification failed.");
            }

            // Verify Wave-2 Play & Stop Event rewrites
            fs.Position = wave2PlayEventObjOff + 9 + 1;
            if (br.ReadUInt32() != Wave2PlayActionId)
            {
                throw new InvalidDataException("Post-patch Wave-2 Play Event 359033821 action mismatch.");
            }
            fs.Position = wave2StopEventObjOff + 9 + 1;
            if (br.ReadUInt32() != Wave2StopActionId)
            {
                throw new InvalidDataException("Post-patch Wave-2 Stop Event 2471362451 action mismatch.");
            }

            // Verify all 24 voice Play actions
            foreach (var kvp in voicePlayOffsets)
            {
                fs.Position = kvp.Value + 9 + 2;
                uint actualTarget = br.ReadUInt32();
                if (actualTarget != voicePlayActions[kvp.Key])
                {
                    throw new InvalidDataException("Post-patch voice Play action " + kvp.Key + " target mismatch: " + actualTarget);
                }
                if (kvp.Key == 652140657u || kvp.Key == 755218302u)
                {
                    fs.Position = kvp.Value + 9 + 9;
                    if (br.ReadUInt32() != 0u)
                    {
                        throw new InvalidDataException("Post-patch voice Play action " + kvp.Key + " delay/fade not zeroed.");
                    }
                }
            }

            // Verify all neutered extra actions
            foreach (var kvp in neuterObjectOffsets)
            {
                fs.Position = kvp.Value + 9;
                byte sc = br.ReadByte();
                br.ReadByte();
                uint tgt = br.ReadUInt32();
                if (sc != 0x03 || tgt != NeuterSentinelId)
                {
                    throw new InvalidDataException("Post-patch neuter object action " + kvp.Key + " verification failed.");
                }
            }
            foreach (var kvp in neuterSetStateOffsets)
            {
                fs.Position = kvp.Value + 9 + 2;
                uint t1 = br.ReadUInt32();
                fs.Position = kvp.Value + 9 + 9;
                uint sg = br.ReadUInt32();
                uint ts = br.ReadUInt32();
                if (t1 != NeuterSentinelId || sg != NeuterSentinelId || ts != NeuterSentinelId)
                {
                    throw new InvalidDataException("Post-patch neuter SetState action " + kvp.Key + " verification failed.");
                }
            }

            // Verify all 61 tail-appended CAkSound objects + CAkSwitchCntr + Wave-2 Play/Stop Actions
            fs.Position = hircEndPos;
            for (uint v = 0; v < (uint)TotalVoiceSlotCount; v++)
            {
                uint expectedId = VoiceSlotBaseId + v;
                uint expectedParent = (v < (uint)Wave1VoiceSlotCount) ? 0u : Wave2SwitchCntrId;
                byte t = br.ReadByte();
                uint osz = br.ReadUInt32();
                uint oid = br.ReadUInt32();
                byte[] pl = br.ReadBytes(45);
                if (t != 2 || osz != 49u || oid != expectedId ||
                    BitConverter.ToUInt32(pl, 0) != 0x00010001u || pl[4] != 2 ||
                    BitConverter.ToUInt32(pl, 5) != expectedId ||
                    BitConverter.ToUInt32(pl, 9) != 38496u ||
                    BitConverter.ToUInt32(pl, 18) != VoBusId ||
                    BitConverter.ToUInt32(pl, 22) != expectedParent)
                {
                    throw new InvalidDataException("Post-patch appended CAkSound verification failed for slot " + expectedId + ".");
                }
            }

            // Verify CAkSwitchCntr 207690001
            byte swType = br.ReadByte();
            uint swOsz = br.ReadUInt32();
            uint swOid = br.ReadUInt32();
            byte[] swPl = br.ReadBytes(1163);
            if (swType != 6 || swOsz != 1167u || swOid != Wave2SwitchCntrId ||
                BitConverter.ToUInt32(swPl, 4) != VoBusId ||
                BitConverter.ToUInt32(swPl, 8) != 0u ||
                swPl[31] != 1 ||
                BitConverter.ToUInt32(swPl, 32) != wave2StateGroupId ||
                BitConverter.ToUInt32(swPl, 36) != wave2DefaultStateId ||
                swPl[40] != 0 ||
                BitConverter.ToUInt32(swPl, 41) != (uint)Wave2VoiceSlotCount)
            {
                throw new InvalidDataException("Post-patch Wave-2 CAkSwitchCntr 207690001 verification failed.");
            }

            // Verify Wave-2 Play Action 207690002
            byte pType = br.ReadByte();
            uint pOsz = br.ReadUInt32();
            uint pOid = br.ReadUInt32();
            byte[] pPl = br.ReadBytes(18);
            if (pType != 3 || pOsz != 22u || pOid != Wave2PlayActionId ||
                pPl[0] != 0x03 || pPl[1] != 0x04 || BitConverter.ToUInt32(pPl, 2) != Wave2SwitchCntrId)
            {
                throw new InvalidDataException("Post-patch Wave-2 Play Action 207690002 verification failed.");
            }

            // Verify Wave-2 Stop Action 207690003
            byte sType = br.ReadByte();
            uint sOsz = br.ReadUInt32();
            uint sOid = br.ReadUInt32();
            byte[] sPl = br.ReadBytes(17);
            if (sType != 3 || sOsz != 21u || sOid != Wave2StopActionId ||
                sPl[0] != 0x03 || sPl[1] != 0x01 || BitConverter.ToUInt32(sPl, 2) != Wave2SwitchCntrId ||
                BitConverter.ToUInt32(sPl, 9) != 50u)
            {
                throw new InvalidDataException("Post-patch Wave-2 Stop Action 207690003 verification failed.");
            }
            if (fs.Position != fs.Length)
            {
                throw new InvalidDataException("Post-patch cp_music.bnk trailing bytes mismatch: pos=" + fs.Position + " len=" + fs.Length);
            }
        }

        return result;
    }
}
"@

if (-not ("Cb2076AudioBuilder" -as [type])) {
    Add-Type -TypeDefinition $csharpSource -Language CSharp
}

try {
    Write-Host "=== Building Mikoshi Audio Override Pack: Edgerunners2076_Audio.archive ==="
    $VlcExe = Resolve-VlcExe
    $ResolvedGameDir = Resolve-Cp2077GameDir -ExplicitDir $GameDir
    $SoundbanksArchive = Join-Path $ResolvedGameDir "archive\pc\content\audio_2_soundbanks.archive"
    Write-Host "[1/5] Located VLC ('$VlcExe') and read-only CP2077 archive ('$SoundbanksArchive')."

    if (Test-Path -LiteralPath $WorkDir) {
        Remove-Item -LiteralPath $WorkDir -Recurse -Force
    }
    $UnbDir = Join-Path $WorkDir "unb"
    $StageRoot = Join-Path $WorkDir "Edgerunners2076_Audio"
    $StageSoundbanksDir = Join-Path $StageRoot "base\sound\soundbanks"
    $StageMediaDir = Join-Path $StageSoundbanksDir "media"
    New-Item -ItemType Directory -Path $UnbDir, $StageSoundbanksDir, $StageMediaDir -Force | Out-Null

    # Step 2: Decode assets\nocop55n1_b5.mp3 via VLC -> 48kHz stereo S16LE WAV
    $RawWavPath = Join-Path $WorkDir "raw.wav"
    Write-Host "[2/5] Decoding '$SourceMp3' via VLC -> '$RawWavPath' (48kHz, stereo, S16LE)..."
    $soutDst = if ($RawWavPath -match '\s') { "`"$RawWavPath`"" } else { $RawWavPath }
    $vlcArgs = @(
        "-I", "dummy",
        "--no-video",
        "--sout=#transcode{acodec=s16l,channels=2,samplerate=48000}:std{access=file,mux=wav,dst=$soutDst}",
        $SourceMp3,
        "vlc://quit"
    )
    $prevEap = $ErrorActionPreference
    try {
        $ErrorActionPreference = "Continue"
        $vlcOut = & $VlcExe @vlcArgs 2>&1 | Out-String
        $vlcCode = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $prevEap
    }
    if ($vlcCode -ne 0 -or -not (Test-Path -LiteralPath $RawWavPath -PathType Leaf)) {
        throw "VLC decode failed (exit=$vlcCode):`n$vlcOut"
    }

    # Step 3: Auto-trim leading/trailing silence, normalize dynamics + soft-knee limit, apply 25ms/50ms linear fades, write 0x60-aligned Wwise v150 PCM .wem
    $StagedWemPath = Join-Path $StageMediaDir "445148059.wem"
    Write-Host "[3/5] Trimming silence, normalizing dynamics & writing 0x60-aligned Wwise v150 PCM .wem -> '$StagedWemPath'..."
    $wemRes = [Cb2076AudioBuilder]::BuildWemFromWav($RawWavPath, $StagedWemPath, $LeadTrimSeconds)
    Write-Host ("      Raw={0:F3}s | Trim=[{1:F3}s .. {2:F3}s] | Final={3:F3}s ({4:F3} ms, {5} frames) | WEM={6} B (data@0x60) | MD5={7}" -f `
        $wemRes.RawDurationSec, $wemRes.TrimStartSec, $wemRes.TrimEndSec, `
        $wemRes.TrimmedDurationSec, $wemRes.TrimmedDurationMs, $wemRes.TrimmedFrames, `
        $wemRes.WemBytes, $wemRes.Md5Hex)
    Write-Host ("      DSP: Intro0-60s RMS {0:F2} -> {1:F2} dBFS | Full RMS {2:F2} -> {3:F2} dBFS | Peak {4:F2} -> {5:F2} dBFS (makeup={6:+0.00;-0.00} dB)" -f `
        $wemRes.PreIntro0To60RmsDbfs, $wemRes.PostIntro0To60RmsDbfs, `
        $wemRes.PreFullRmsDbfs, $wemRes.PostFullRmsDbfs, `
        $wemRes.PrePeakDbfs, $wemRes.PostPeakDbfs, $wemRes.AppliedMakeupDb)

    # Step 3b: Build both exact-cue synced N54 News broadcasts on BUS_Music_FinalBoards (zero boot/intro/loading-screen events!):
    #   Report #1: n54_news_5 -> media\248854244.wem (Slot A: q004_placeholder_ambient_on/_off -> SND 52671480)
    #   Report #2: n54_news_7 -> media\4407377.wem (Slot B: mus_e3demo_end_short_01_START/02_STOP -> SND 470267292)
    $LangEnVoiceArchive = Join-Path $ResolvedGameDir "archive\pc\content\lang_en_voice.archive"
    $WwtoolsDir = Join-Path $RepoRoot "tools\WolvenKit.Console"
    $WwtoolsDll = Join-Path $WwtoolsDir "wwtools.dll"
    if (-not (Test-Path -LiteralPath $LangEnVoiceArchive -PathType Leaf)) {
        throw "Missing English voice archive at '$LangEnVoiceArchive'."
    }
    if (-not (Test-Path -LiteralPath $WwtoolsDll -PathType Leaf)) {
        throw "Missing wwtools.dll at '$WwtoolsDll'."
    }

    function Decode-AudioViaVlc {
        param([string]$InPath, [string]$OutWavPath, [string]$Label)
        $soutDst = if ($OutWavPath -match '\s') { "`"$OutWavPath`"" } else { $OutWavPath }
        $vArgs = @(
            "-I", "dummy",
            "--no-video",
            "--sout=#transcode{acodec=s16l,channels=2,samplerate=48000}:std{access=file,mux=wav,dst=$soutDst}",
            $InPath,
            "vlc://quit"
        )
        $prevEap = $ErrorActionPreference
        try {
            $ErrorActionPreference = "Continue"
            $vOut = & $VlcExe @vArgs 2>&1 | Out-String
            $vCode = $LASTEXITCODE
        } finally {
            $ErrorActionPreference = $prevEap
        }
        if ($vCode -ne 0 -or -not (Test-Path -LiteralPath $OutWavPath -PathType Leaf)) {
            throw "VLC decode failed for $Label (exit=$vCode):`n$vOut"
        }
    }

    function Build-NewsBroadcastWem {
        param(
            [string]$ReportName,
            [string]$VoPrefix,
            [string[]]$HexIds,
            [int[]]$StartMs,
            [string]$BedWavPath,
            [double]$MinDurationSec,
            [string]$OutWemFileName
        )
        $repWemDir = Join-Path $WorkDir "${ReportName}_vo_wems"
        $repOggDir = Join-Path $WorkDir "${ReportName}_vo_oggs"
        $repWavDir = Join-Path $WorkDir "${ReportName}_vo_wavs"
        New-Item -ItemType Directory -Path $repWemDir, $repOggDir, $repWavDir -Force | Out-Null

        $voRegex = "${VoPrefix}(" + ($HexIds -join "|") + ")\.wem$"
        Write-Host "      [$ReportName] Unbundling $($HexIds.Count) VO clips & decoding via wwtools.dll + VLC..."
        Invoke-Wkit -Arguments @("unbundle", $LangEnVoiceArchive, "-o", $repWemDir, "-r", $voRegex) | Out-Null

        $voWavs = New-Object System.Collections.Generic.List[string]
        for ($i = 0; $i -lt $HexIds.Count; $i++) {
            $hx = $HexIds[$i]
            $wemPath = Join-Path $repWemDir "base\localization\en-us\vo\${VoPrefix}${hx}.wem"
            if (-not (Test-Path -LiteralPath $wemPath -PathType Leaf)) {
                throw "Missing extracted $ReportName VO clip #$($i + 1): '$wemPath'."
            }
            $tag = "{0:D2}" -f ($i + 1)
            $oggPath = Join-Path $repOggDir "vo_${tag}_${hx}.ogg"
            $wavPath = Join-Path $repWavDir "vo_${tag}_${hx}.wav"
            [void][Cb2076AudioBuilder]::ConvertWemToOgg($WwtoolsDir, $wemPath, $oggPath)
            Decode-AudioViaVlc -InPath $oggPath -OutWavPath $wavPath -Label "$ReportName VO #$($i + 1) ($hx)"
            $voWavs.Add($wavPath)
        }

        $mixedWav = Join-Path $WorkDir "${ReportName}_mixed.wav"
        $mixRes = [Cb2076AudioBuilder]::MixVoiceoverOntoBedWav($BedWavPath, $MinDurationSec, $voWavs.ToArray(), $StartMs, $mixedWav, 0.35, 1.0)
        $outWem = Join-Path $StageMediaDir $OutWemFileName
        $wemR = [Cb2076AudioBuilder]::BuildWemFromWav($mixedWav, $outWem, 0.0, 0.0)
        Write-Host ("      [$ReportName] Mixed {0} clips ({1:F2}s VO, first={2}ms, lastEnd={3}ms) -> {4} ({5:F3}s, {6} B, RMS {7:F2} dBFS, Peak {8:F2} dBFS, MD5={9})" -f `
            $mixRes.ClipCount, $mixRes.TotalVoSec, $mixRes.FirstStartMs, $mixRes.LastEndMs, `
            $OutWemFileName, $wemR.TrimmedDurationSec, $wemR.WemBytes, $wemR.PostFullRmsDbfs, $wemR.PostPeakDbfs, $wemR.Md5Hex)
    }

    Write-Host "[3b/5] Building 2 exact-cue synced N54 News broadcasts (n54_news_5, n54_news_7)..."
    # Report #1: n54_news_5 (pure Gillean Jordan VO, 100.600s) -> 248854244.wem
    $N54News5Ids = @(
        "1854000f1f68f000", "184fbb46e368e000", "184fbfe88368e000", "184fc0703168e000", "184fc07cf368e000",
        "184fc0b62d68e000", "184fc0dda168e000", "184fc1034368e000", "184fc1314a68e000", "184fc1617868e000"
    )
    [int[]]$N54News5Ms = @(750, 7343, 16169, 25077, 32450, 45893, 55573, 63986, 77742, 94805)
    Build-NewsBroadcastWem -ReportName "n54_news_5" -VoPrefix "gillean_jordan_n54_news_5_f_" -HexIds $N54News5Ids -StartMs $N54News5Ms -BedWavPath "" -MinDurationSec 100.600 -OutWemFileName "248854244.wem"

    # Report #2: n54_news_7 (pure Gillean Jordan VO, 89.067s) -> 4407377.wem
    $N54News7Ids = @(
        "184fde30dc68e000", "184fe13f4668e000", "184fe158bb68e000", "184fe1752d68e000", "184fe19e1168e000",
        "184fe1d44c68e000", "184fe1f62668e000", "184fe216f768e000", "184fe2380968e000", "184fe2508468e000"
    )
    [int[]]$N54News7Ms = @(696, 6286, 13170, 27949, 36539, 49335, 61183, 68715, 75228, 83681)
    Build-NewsBroadcastWem -ReportName "n54_news_7" -VoPrefix "gillean_jordan_n54_news_7_f_" -HexIds $N54News7Ids -StartMs $N54News7Ms -BedWavPath "" -MinDurationSec 89.067 -OutWemFileName "4407377.wem"

    # Step 4: Unbundle cp_music.bnk and patch Mikoshi + 2 N54 news slots + 61 voice pack slots (24 Wave-1 + 37 Wave-2 CAkSwitchCntr)
    $BnkDepotRel = "base\sound\soundbanks\cp_music.bnk"
    Write-Host "[4/5] Unbundling & patching '$BnkDepotRel' (Mikoshi + 2 N54 news slots + 61 voice slots / Wave-2 SwitchCntr -> 70,843,579 B)..."
    Invoke-Wkit -Arguments @("unbundle", $SoundbanksArchive, "-o", $UnbDir, "-r", "cp_music\.bnk$") | Out-Null
    $UnbBnkPath = Join-Path $UnbDir $BnkDepotRel
    if (-not (Test-Path -LiteralPath $UnbBnkPath -PathType Leaf)) {
        throw "Failed to extract '$BnkDepotRel' from '$SoundbanksArchive'."
    }
    $StagedBnkPath = Join-Path $StageSoundbanksDir "cp_music.bnk"
    Copy-Item -LiteralPath $UnbBnkPath -Destination $StagedBnkPath -Force

    $bnkRes = [Cb2076AudioBuilder]::PatchCpMusicBnk($StagedBnkPath)
    Write-Host ("      cp_music.bnk={0} B (HIRC={7} objs) | Mikoshi: Sound@0x{1:X}->94701693 | SlotA(n54_5): Sound@0x{2:X}->52671480 (fade={4}ms) | SlotB(n54_7): Sound@0x{3:X}->470267292 (delay={5}ms, fade={6}ms) | Voices: {8} Play, {9} neutered, {10} appended CAkSound (vo bus)" -f `
        $bnkRes.FileSize, $bnkRes.SoundOffset, $bnkRes.SlotASoundOffset, $bnkRes.SlotBSoundOffset, `
        $bnkRes.PatchedSlotAStopFadeMs, $bnkRes.PatchedSlotBStopDelayMs, $bnkRes.PatchedSlotBStopFadeMs, `
        $bnkRes.PatchedHircObjectCount, $bnkRes.PatchedVoicePlayCount, $bnkRes.NeuteredVoiceExtraActionCount, $bnkRes.AppendedVoiceSoundCount)

    # Step 5: Pack into archive/pc/mod/Edgerunners2076_Audio.archive & verify via archiveinfo
    Write-Host "[5/5] Packing '$OutArchivePath' & verifying via WolvenKit.CLI archiveinfo..."
    New-Item -ItemType Directory -Path $OutArchiveDir -Force | Out-Null
    if (Test-Path -LiteralPath $OutArchivePath) {
        Remove-Item -LiteralPath $OutArchivePath -Force
    }
    Invoke-Wkit -Arguments @("pack", $StageRoot, "-o", $OutArchiveDir) | Out-Null
    if (-not (Test-Path -LiteralPath $OutArchivePath -PathType Leaf)) {
        throw "WolvenKit pack succeeded but output archive not found at '$OutArchivePath'."
    }

    $archInfo = Invoke-Wkit -Arguments @("archiveinfo", $OutArchivePath, "-l")
    if ($archInfo -notmatch 'base\\sound\\soundbanks\\cp_music\.bnk' -or
        $archInfo -notmatch 'base\\sound\\soundbanks\\media\\445148059\.wem' -or
        $archInfo -notmatch 'base\\sound\\soundbanks\\media\\248854244\.wem' -or
        $archInfo -notmatch 'base\\sound\\soundbanks\\media\\4407377\.wem') {
        throw "WolvenKit archiveinfo verification failed: missing expected paths in '$OutArchivePath':`n$archInfo"
    }

    $archSize = (Get-Item -LiteralPath $OutArchivePath).Length
    if ($archSize -le 0) {
        throw "Built archive is empty: '$OutArchivePath'."
    }
    Write-Host "SUCCESS: Built & verified '$OutArchivePath' ($archSize bytes, cp_music.bnk + 445148059.wem + 248854244.wem + 4407377.wem)." -ForegroundColor Green
} finally {
    if (Test-Path -LiteralPath $WorkDir) {
        Remove-Item -LiteralPath $WorkDir -Recurse -Force -ErrorAction SilentlyContinue
    }
    $env:DOTNET_ROOT = $prevDotnetRoot
}
