param(
    [string]$GameDir = "",
    [string]$OutArchiveDir = "",
    [double]$LeadTrimSeconds = -1.0
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$WkitCli = Join-Path $RepoRoot "tools\WolvenKit.Console\WolvenKit.CLI.exe"
$SourceMp3 = Join-Path $RepoRoot "nocop55n1_b5.mp3"
if ([string]::IsNullOrWhiteSpace($OutArchiveDir)) {
    $OutArchiveDir = Join-Path $RepoRoot "archive\pc\mod"
}
$OutArchivePath = Join-Path $OutArchiveDir "Edgerunners2076_Audio.archive"
$WorkDir = Join-Path $env:TEMP "cb2076_audio_build"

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

public sealed class OpusExtractResult
{
    public int EntryIndex;
    public ushort PackIndex;
    public uint Offset;
    public ushort RiffSize;
    public uint DataSize;
    public int OpusBytes;
}

public sealed class VoMixResult
{
    public int ClipCount;
    public double TotalVoSec;
    public double UsedLeadSec;
    public double UsedGapSec;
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
    public long WnsPlayActionOffset;
    public long WnsStopActionOffset;
    public long WnsSoundOffset;
    public uint PatchedWnsPlayTargetId;
    public uint PatchedWnsStopTargetId;
    public uint PatchedWnsPluginId;
    public uint PatchedWnsMemSize;
    public uint PatchedWnsOverrideBusId;
    public uint PatchedWnsDirectParentId;
    public uint PatchedWnsAttenuationId;
    public byte PatchedWnsPos3D;
}

public static class Cb2076AudioBuilder
{
    private const int ExpectedSampleRate = 48000;
    private const int ExpectedChannels = 2;
    private const int ExpectedBitsPerSample = 16;
    private const int ExpectedBlockAlign = 4;
    private const long ExpectedVanillaBnkSize = 70839060L;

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

    public static VoMixResult MixVoiceoverOntoBedWav(string bedWavPath, string[] voWavPaths, string outWavPath, double introLeadSec, double gapSec, double bedDuckGain, double voGain)
    {
        if (voWavPaths == null || voWavPaths.Length == 0)
        {
            throw new InvalidDataException("MixVoiceoverOntoBedWav requires at least 1 VO clip.");
        }
        byte[] bedPcm = ReadWavPcmStereo48k(bedWavPath);
        int bedFrames = bedPcm.Length / ExpectedBlockAlign;

        byte[][] voClips = new byte[voWavPaths.Length][];
        int[] voLens = new int[voWavPaths.Length];
        int totalVoFrames = 0;
        for (int c = 0; c < voWavPaths.Length; c++)
        {
            voClips[c] = ReadWavPcmStereo48k(voWavPaths[c]);
            voLens[c] = voClips[c].Length / ExpectedBlockAlign;
            totalVoFrames += voLens[c];
        }

        double usedLeadSec = introLeadSec;
        double usedGapSec = gapSec;
        int leadFrames = (int)Math.Round(usedLeadSec * ExpectedSampleRate);
        int gapFrames = (int)Math.Round(usedGapSec * ExpectedSampleRate);
        int neededFrames = leadFrames + totalVoFrames + (voClips.Length - 1) * gapFrames;
        if (neededFrames > bedFrames && voClips.Length > 1)
        {
            int availGapTotal = bedFrames - leadFrames - totalVoFrames;
            if (availGapTotal < (voClips.Length - 1) * (int)(0.05 * ExpectedSampleRate))
            {
                usedLeadSec = Math.Min(usedLeadSec, 0.25);
                leadFrames = (int)Math.Round(usedLeadSec * ExpectedSampleRate);
                availGapTotal = bedFrames - leadFrames - totalVoFrames;
            }
            int shrunkGap = availGapTotal / (voClips.Length - 1);
            int minGap = (int)Math.Round(0.05 * ExpectedSampleRate);
            gapFrames = shrunkGap >= minGap ? shrunkGap : minGap;
            usedGapSec = (double)gapFrames / (double)ExpectedSampleRate;
            neededFrames = leadFrames + totalVoFrames + (voClips.Length - 1) * gapFrames;
        }

        int outFrames = Math.Max(bedFrames, neededFrames);
        double[] voL = new double[outFrames];
        double[] voR = new double[outFrames];
        bool[] voActive = new bool[outFrames];

        int cursor = leadFrames;
        for (int c = 0; c < voClips.Length; c++)
        {
            byte[] clip = voClips[c];
            int frames = voLens[c];
            for (int i = 0; i < frames; i++)
            {
                int dst = cursor + i;
                int pos = i * ExpectedBlockAlign;
                short sL = (short)(clip[pos] | (clip[pos + 1] << 8));
                short sR = (short)(clip[pos + 2] | (clip[pos + 3] << 8));
                voL[dst] = (double)sL / 32768.0;
                voR[dst] = (double)sR / 32768.0;
                voActive[dst] = true;
            }
            cursor += frames + gapFrames;
        }

        // Smooth 50ms ramp ducking envelope on the TV bed whenever VO is active
        int rampFrames = ExpectedSampleRate / 20; // 50 ms = 2400 frames
        double rampStep = (1.0 - bedDuckGain) / (double)rampFrames;
        double curBedGain = 1.0;
        byte[] outPcm = new byte[outFrames * ExpectedBlockAlign];
        for (int i = 0; i < outFrames; i++)
        {
            double targetGain = voActive[i] ? bedDuckGain : 1.0;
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
            if (i < bedFrames)
            {
                int bPos = i * ExpectedBlockAlign;
                short bsL = (short)(bedPcm[bPos] | (bedPcm[bPos + 1] << 8));
                short bsR = (short)(bedPcm[bPos + 2] | (bedPcm[bPos + 3] << 8));
                bL = (double)bsL / 32768.0;
                bR = (double)bsR / 32768.0;
            }

            double mixL = bL * curBedGain + voL[i] * voGain;
            double mixR = bR * curBedGain + voR[i] * voGain;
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

        return new VoMixResult
        {
            ClipCount = voClips.Length,
            TotalVoSec = (double)totalVoFrames / (double)ExpectedSampleRate,
            UsedLeadSec = usedLeadSec,
            UsedGapSec = usedGapSec,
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

    public static OpusExtractResult ExtractOpusFromOpusPak(string opusInfoPath, string opusPakPath, uint targetHash, string outOpusPath)
    {
        int foundIdx = -1;
        ushort pakIdx = 0;
        uint offset = 0;
        ushort riffSz = 0;
        uint dataSz = 0;

        using (var fs = File.OpenRead(opusInfoPath))
        using (var br = new BinaryReader(fs))
        {
            if (fs.Length < 20)
            {
                throw new InvalidDataException("sfx_container.opusinfo is too small: " + fs.Length);
            }
            string magic = Encoding.ASCII.GetString(br.ReadBytes(4));
            uint ver = br.ReadUInt32();
            br.ReadUInt32(); // header field @ +8
            uint n = br.ReadUInt32(); // count @ +12
            if (magic != "SND " || ver != 0xF0000002u || n == 0)
            {
                throw new InvalidDataException(string.Format(
                    "Unexpected sfx_container.opusinfo header (magic='{0}', ver=0x{1:X8}, count={2}).",
                    magic, ver, n));
            }

            long hashesOff = 0x14L;
            long packIdxOff = hashesOff + (long)n * 4L;
            long offsetOff = packIdxOff + (long)n * 2L;
            long riffSzOff = offsetOff + (long)n * 4L;
            long dataSzOff = riffSzOff + (long)n * 2L;
            long tableEnd = dataSzOff + (long)n * 4L;
            if (tableEnd > fs.Length)
            {
                throw new InvalidDataException("sfx_container.opusinfo table extends beyond EOF.");
            }

            fs.Position = hashesOff;
            for (int i = 0; i < (int)n; i++)
            {
                uint h = br.ReadUInt32();
                if (h == targetHash)
                {
                    foundIdx = i;
                    break;
                }
            }
            if (foundIdx < 0)
            {
                throw new InvalidDataException("Target hash " + targetHash + " not found in sfx_container.opusinfo.");
            }

            fs.Position = packIdxOff + (long)foundIdx * 2L;
            pakIdx = br.ReadUInt16();
            fs.Position = offsetOff + (long)foundIdx * 4L;
            offset = br.ReadUInt32();
            fs.Position = riffSzOff + (long)foundIdx * 2L;
            riffSz = br.ReadUInt16();
            fs.Position = dataSzOff + (long)foundIdx * 4L;
            dataSz = br.ReadUInt32();
        }

        if (pakIdx != 559 || offset != 0u || riffSz != 96 || dataSz <= riffSz)
        {
            throw new InvalidDataException(string.Format(
                "Unexpected opusinfo entry for {0} at idx={1}: pak={2}, off={3}, riff={4}, data={5} (expected pak=559, off=0, riff=96).",
                targetHash, foundIdx, pakIdx, offset, riffSz, dataSz));
        }

        byte[] opusBytes;
        using (var fs = File.OpenRead(opusPakPath))
        {
            long start = (long)offset + (long)riffSz;
            long end = (long)offset + (long)dataSz;
            if (end > fs.Length)
            {
                throw new InvalidDataException("sfx_container_559.opuspak too small (" + fs.Length + " < " + end + ").");
            }
            int opusLen = (int)(end - start);
            opusBytes = new byte[opusLen];
            fs.Position = start;
            int read = fs.Read(opusBytes, 0, opusLen);
            if (read != opusLen)
            {
                throw new InvalidDataException("Short read from sfx_container_559.opuspak: " + read + " != " + opusLen);
            }
        }

        if (opusBytes.Length < 4 || opusBytes[0] != (byte)'O' || opusBytes[1] != (byte)'g' || opusBytes[2] != (byte)'g' || opusBytes[3] != (byte)'S')
        {
            throw new InvalidDataException("Extracted WNS Opus slice does not begin with OggS magic.");
        }

        string outDir = Path.GetDirectoryName(outOpusPath);
        if (!string.IsNullOrEmpty(outDir))
        {
            Directory.CreateDirectory(outDir);
        }
        File.WriteAllBytes(outOpusPath, opusBytes);

        return new OpusExtractResult
        {
            EntryIndex = foundIdx,
            PackIndex = pakIdx,
            Offset = offset,
            RiffSize = riffSz,
            DataSize = dataSz,
            OpusBytes = opusBytes.Length
        };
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

        const uint WnsPlayActionId = 689890646u;  // Play in q004_placeholder_ambient_on (Event 40231283)
        const uint WnsStopActionId = 177071028u;  // Stop in q004_placeholder_ambient_off (Event 1096938695)
        const uint WnsVanillaTargetId = 808351029u;
        const uint WnsTargetSoundId = 52671480u;  // Repurposed 2D AkPCM st=2 Sound -> 248854244.wem on BUS_Music_FinalBoards
        const uint WnsSourceId = 248854244u;
        const uint WnsVanillaOverrideBusId = 0x3CA844C8u;
        const uint WnsVanillaParentId = 696815865u;
        const uint WnsVanillaAttenuationId = 0x2D6071C3u;
        const uint FinalBoardsBusId = 0x2B4B8920u; // BUS_Music_FinalBoards (immune to ST_Bink / Dead_Yes / Pause)

        long playActionObjOff = -1;
        long stopActionObjOff = -1;
        long soundObjOff = -1;
        long wnsPlayActionObjOff = -1;
        long wnsStopActionObjOff = -1;
        long wnsSoundObjOff = -1;

        // Pass 1: Dynamically walk top-level chunks and HIRC entries, assert vanilla values, and patch in-place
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
                    uint hircCount = br.ReadUInt32();
                    for (uint i = 0; i < hircCount; i++)
                    {
                        long objStart = fs.Position;
                        byte objType = br.ReadByte();
                        uint objSize = br.ReadUInt32();
                        uint objId = br.ReadUInt32();
                        long payloadStart = fs.Position;
                        int payloadLen = (int)(objSize - 4);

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
                            if (p.Length < 26)
                            {
                                throw new InvalidDataException("Sound 94701693 payload too short: " + p.Length);
                            }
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
                        else if (objId == WnsPlayActionId && objType == 3)
                        {
                            wnsPlayActionObjOff = objStart;
                            byte[] p = br.ReadBytes(payloadLen);
                            if (p.Length < 6)
                            {
                                throw new InvalidDataException("Action 689890646 payload too short: " + p.Length);
                            }
                            byte scope = p[0];
                            byte actType = p[1];
                            uint targetId = BitConverter.ToUInt32(p, 2);
                            if (scope != 0x03 || actType != 0x04 || targetId != WnsVanillaTargetId)
                            {
                                throw new InvalidDataException(string.Format(
                                    "Action 689890646 vanilla assertion failed (scope=0x{0:X2}, type=0x{1:X2}, target={2}).",
                                    scope, actType, targetId));
                            }
                            fs.Position = payloadStart + 2;
                            bw.Write(WnsTargetSoundId);
                        }
                        else if (objId == WnsStopActionId && objType == 3)
                        {
                            wnsStopActionObjOff = objStart;
                            byte[] p = br.ReadBytes(payloadLen);
                            if (p.Length < 6)
                            {
                                throw new InvalidDataException("Action 177071028 payload too short: " + p.Length);
                            }
                            byte scope = p[0];
                            byte actType = p[1];
                            uint targetId = BitConverter.ToUInt32(p, 2);
                            if (scope != 0x03 || actType != 0x01 || targetId != WnsVanillaTargetId)
                            {
                                throw new InvalidDataException(string.Format(
                                    "Action 177071028 vanilla assertion failed (scope=0x{0:X2}, type=0x{1:X2}, target={2}).",
                                    scope, actType, targetId));
                            }
                            fs.Position = payloadStart + 2;
                            bw.Write(WnsTargetSoundId);
                        }
                        else if (objId == WnsTargetSoundId && objType == 2)
                        {
                            wnsSoundObjOff = objStart;
                            byte[] p = br.ReadBytes(payloadLen);
                            if (p.Length < 41)
                            {
                                throw new InvalidDataException("Sound 52671480 payload too short: " + p.Length);
                            }
                            uint pluginId = BitConverter.ToUInt32(p, 0);
                            byte streamType = p[4];
                            uint sourceId = BitConverter.ToUInt32(p, 5);
                            uint memSize = BitConverter.ToUInt32(p, 9);
                            byte srcBits = p[13];
                            byte numFx = p[15];
                            uint overrideBusId = BitConverter.ToUInt32(p, 18);
                            uint parentId = BitConverter.ToUInt32(p, 22);
                            byte cProps = p[27];
                            byte propId0 = p[28];
                            byte propId1 = p[29];
                            uint propVal0 = BitConverter.ToUInt32(p, 30);
                            uint propVal1 = BitConverter.ToUInt32(p, 34);
                            byte posBits = p[39];
                            byte pos3D = p[40];

                            if (pluginId != 0x00040001u || streamType != 2 || sourceId != WnsSourceId ||
                                memSize != 2038u || srcBits != 0x00 || numFx != 0 ||
                                overrideBusId != WnsVanillaOverrideBusId || parentId != WnsVanillaParentId ||
                                cProps != 2 || propId0 != 0x54 || propId1 != 0x55 ||
                                propVal0 != 0u || propVal1 != WnsVanillaAttenuationId ||
                                posBits != 0x03 || pos3D != 0x08)
                            {
                                throw new InvalidDataException(string.Format(
                                    "Sound 52671480 vanilla assertion failed (plugin=0x{0:X8}, st={1}, src={2}, mem={3}, bits=0x{4:X2}, fx={5}, bus=0x{6:X8}, parent={7}, cProps={8}, ids=0x{9:X2}/0x{10:X2}, vals=0x{11:X8}/0x{12:X8}, pos=0x{13:X2}/0x{14:X2}).",
                                    pluginId, streamType, sourceId, memSize, srcBits, numFx, overrideBusId, parentId, cProps, propId0, propId1, propVal0, propVal1, posBits, pos3D));
                            }
                            fs.Position = payloadStart + 0;
                            bw.Write(0x00010001u);      // AkPCM
                            fs.Position = payloadStart + 9;
                            bw.Write(38496u);           // frame-aligned inMemMediaSize
                            fs.Position = payloadStart + 18;
                            bw.Write(FinalBoardsBusId); // BUS_Music_FinalBoards
                            bw.Write(0u);               // directParentId = 0
                            fs.Position = payloadStart + 34;
                            bw.Write(0u);               // clear CAkAttenuation
                            fs.Position = payloadStart + 40;
                            bw.Write((byte)0x00);       // e3DSpatializationMode = None (pure 2D)
                        }

                        fs.Position = payloadStart + payloadLen;
                    }
                    break;
                }

                fs.Position = chunkStart + chunkSize;
            }

            if (!foundHirc || playActionObjOff < 0 || stopActionObjOff < 0 || soundObjOff < 0 ||
                wnsPlayActionObjOff < 0 || wnsStopActionObjOff < 0 || wnsSoundObjOff < 0)
            {
                throw new InvalidDataException(string.Format(
                    "Missing target HIRC objects in cp_music.bnk (HIRC={0}, playAct={1}, stopAct={2}, sound={3}, wnsPlayAct={4}, wnsStopAct={5}, wnsSound={6}).",
                    foundHirc, playActionObjOff, stopActionObjOff, soundObjOff, wnsPlayActionObjOff, wnsStopActionObjOff, wnsSoundObjOff));
            }
        }

        // Pass 2: Assert zero byte-size shift and re-read all patched bytes to verify
        long newSize = new FileInfo(bnkPath).Length;
        if (newSize != ExpectedVanillaBnkSize)
        {
            throw new InvalidDataException("cp_music.bnk size changed after in-place patch: " + newSize + " != " + ExpectedVanillaBnkSize);
        }

        var result = new BnkPatchResult
        {
            FileSize = newSize,
            PlayActionOffset = playActionObjOff,
            StopActionOffset = stopActionObjOff,
            SoundOffset = soundObjOff,
            WnsPlayActionOffset = wnsPlayActionObjOff,
            WnsStopActionOffset = wnsStopActionObjOff,
            WnsSoundOffset = wnsSoundObjOff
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

            fs.Position = wnsPlayActionObjOff + 9 + 2;
            result.PatchedWnsPlayTargetId = br.ReadUInt32();

            fs.Position = wnsStopActionObjOff + 9 + 2;
            result.PatchedWnsStopTargetId = br.ReadUInt32();

            fs.Position = wnsSoundObjOff + 9 + 0;
            result.PatchedWnsPluginId = br.ReadUInt32();
            fs.Position = wnsSoundObjOff + 9 + 9;
            result.PatchedWnsMemSize = br.ReadUInt32();
            fs.Position = wnsSoundObjOff + 9 + 18;
            result.PatchedWnsOverrideBusId = br.ReadUInt32();
            result.PatchedWnsDirectParentId = br.ReadUInt32();
            fs.Position = wnsSoundObjOff + 9 + 34;
            result.PatchedWnsAttenuationId = br.ReadUInt32();
            fs.Position = wnsSoundObjOff + 9 + 40;
            result.PatchedWnsPos3D = br.ReadByte();

            if (result.PatchedPlayTargetId != TargetSoundId ||
                result.PatchedStopTargetId != TargetSoundId ||
                result.PatchedOverrideBusId != MusicQuestBusId ||
                result.PatchedDirectParentId != 0u ||
                result.PatchedWnsPlayTargetId != WnsTargetSoundId ||
                result.PatchedWnsStopTargetId != WnsTargetSoundId ||
                result.PatchedWnsPluginId != 0x00010001u ||
                result.PatchedWnsMemSize != 38496u ||
                result.PatchedWnsOverrideBusId != FinalBoardsBusId ||
                result.PatchedWnsDirectParentId != 0u ||
                result.PatchedWnsAttenuationId != 0u ||
                result.PatchedWnsPos3D != 0x00)
            {
                throw new InvalidDataException(string.Format(
                    "Post-patch verification of cp_music.bnk failed (mikPlay={0}, mikStop={1}, mikBus=0x{2:X8}, mikParent={3}, wnsPlay={4}, wnsStop={5}, wnsPlug=0x{6:X8}, wnsMem={7}, wnsBus=0x{8:X8}, wnsParent={9}, wnsAtten=0x{10:X8}, wnsPos3D=0x{11:X2}).",
                    result.PatchedPlayTargetId, result.PatchedStopTargetId, result.PatchedOverrideBusId, result.PatchedDirectParentId,
                    result.PatchedWnsPlayTargetId, result.PatchedWnsStopTargetId, result.PatchedWnsPluginId, result.PatchedWnsMemSize,
                    result.PatchedWnsOverrideBusId, result.PatchedWnsDirectParentId, result.PatchedWnsAttenuationId, result.PatchedWnsPos3D));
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

    # Step 2: Decode nocop55n1_b5.mp3 via VLC -> 48kHz stereo S16LE WAV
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

    # Step 3b: Extract vanilla WNS TV news broadcast (srcId=674179763) from sfx_container.opusinfo + sfx_container_559.opuspak -> 248854244.wem
    Write-Host "[3b/5] Extracting WNS TV news audio (srcId=674179763) from sfx_container.opusinfo + sfx_container_559.opuspak -> 248854244.wem..."
    Invoke-Wkit -Arguments @("unbundle", $SoundbanksArchive, "-o", $UnbDir, "-r", "sfx_container\.opusinfo$") | Out-Null
    Invoke-Wkit -Arguments @("unbundle", $SoundbanksArchive, "-o", $UnbDir, "-r", "sfx_container_559\.opuspak$") | Out-Null
    $UnbOpusInfo = Join-Path $UnbDir "base\sound\soundbanks\sfx_container.opusinfo"
    $UnbOpusPak = Join-Path $UnbDir "base\sound\soundbanks\sfx_container_559.opuspak"
    if (-not (Test-Path -LiteralPath $UnbOpusInfo -PathType Leaf) -or -not (Test-Path -LiteralPath $UnbOpusPak -PathType Leaf)) {
        throw "Failed to extract sfx_container.opusinfo or sfx_container_559.opuspak from '$SoundbanksArchive'."
    }
    $WnsRawOpusPath = Join-Path $WorkDir "wns_raw.opus"
    $wnsExtRes = [Cb2076AudioBuilder]::ExtractOpusFromOpusPak($UnbOpusInfo, $UnbOpusPak, [uint32]674179763, $WnsRawOpusPath)
    Write-Host ("      opusinfo idx={0} pak={1} off={2} riff={3} data={4} -> wns_raw.opus ({5} B, OggS verified)" -f `
        $wnsExtRes.EntryIndex, $wnsExtRes.PackIndex, $wnsExtRes.Offset, $wnsExtRes.RiffSize, $wnsExtRes.DataSize, $wnsExtRes.OpusBytes)

    $WnsRawWavPath = Join-Path $WorkDir "wns_raw.wav"
    $wnsSoutDst = if ($WnsRawWavPath -match '\s') { "`"$WnsRawWavPath`"" } else { $WnsRawWavPath }
    $wnsVlcArgs = @(
        "-I", "dummy",
        "--no-video",
        "--sout=#transcode{acodec=s16l,channels=2,samplerate=48000}:std{access=file,mux=wav,dst=$wnsSoutDst}",
        $WnsRawOpusPath,
        "vlc://quit"
    )
    $prevEap = $ErrorActionPreference
    try {
        $ErrorActionPreference = "Continue"
        $wnsVlcOut = & $VlcExe @wnsVlcArgs 2>&1 | Out-String
        $wnsVlcCode = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $prevEap
    }
    if ($wnsVlcCode -ne 0 -or -not (Test-Path -LiteralPath $WnsRawWavPath -PathType Leaf)) {
        throw "VLC decode of WNS Opus failed (exit=$wnsVlcCode):`n$wnsVlcOut"
    }

    $StagedWnsWemPath = Join-Path $StageMediaDir "248854244.wem"
    $LangEnVoiceArchive = Join-Path $ResolvedGameDir "archive\pc\content\lang_en_voice.archive"
    $WwtoolsDir = Join-Path $RepoRoot "tools\WolvenKit.Console"
    $WwtoolsDll = Join-Path $WwtoolsDir "wwtools.dll"
    if (-not (Test-Path -LiteralPath $LangEnVoiceArchive -PathType Leaf)) {
        throw "Missing English voice archive at '$LangEnVoiceArchive'."
    }
    if (-not (Test-Path -LiteralPath $WwtoolsDll -PathType Leaf)) {
        throw "Missing wwtools.dll at '$WwtoolsDll'."
    }

    $WnsVoOrder = @(
        "18e3f927224ea000",
        "18eebea7103bc000",
        "18eebece083bc000",
        "18eebf1e693bc000",
        "18eebf5fc73bc000",
        "18eebfad903bc000",
        "18eec0023e3bc000",
        "18eec068073bc000",
        "18eec0a1ef3bc000",
        "18eec0fcc83bc000",
        "18eec1ca0d3bc000",
        "18eec224063bc000",
        "18eec26ac53bc000"
    )
    $WnsVoWemDir = Join-Path $WorkDir "wns_vo_wems"
    $WnsVoOggDir = Join-Path $WorkDir "wns_vo_oggs"
    $WnsVoWavDir = Join-Path $WorkDir "wns_vo_wavs"
    New-Item -ItemType Directory -Path $WnsVoWemDir, $WnsVoOggDir, $WnsVoWavDir -Force | Out-Null

    $voRegex = "towfiq_iqbal_wns_news_f_(" + ($WnsVoOrder -join "|") + ")\.wem$"
    Write-Host "[3c/5] Unbundling 13 Arif Iqbal WNS News VO clips from lang_en_voice.archive & decoding via wwtools.dll + VLC..."
    Invoke-Wkit -Arguments @("unbundle", $LangEnVoiceArchive, "-o", $WnsVoWemDir, "-r", $voRegex) | Out-Null

    $WnsVoWavPaths = New-Object System.Collections.Generic.List[string]
    for ($idx = 0; $idx -lt $WnsVoOrder.Count; $idx++) {
        $hexId = $WnsVoOrder[$idx]
        $wemRel = "base\localization\en-us\vo\towfiq_iqbal_wns_news_f_${hexId}.wem"
        $wemPath = Join-Path $WnsVoWemDir $wemRel
        if (-not (Test-Path -LiteralPath $wemPath -PathType Leaf)) {
            throw "Missing extracted Arif Iqbal VO clip #$($idx + 1): '$wemPath'."
        }
        $tag = "{0:D2}" -f ($idx + 1)
        $oggPath = Join-Path $WnsVoOggDir "vo_${tag}_${hexId}.ogg"
        $wavPath = Join-Path $WnsVoWavDir "vo_${tag}_${hexId}.wav"
        [void][Cb2076AudioBuilder]::ConvertWemToOgg($WwtoolsDir, $wemPath, $oggPath)

        $voSoutDst = if ($wavPath -match '\s') { "`"$wavPath`"" } else { $wavPath }
        $voVlcArgs = @(
            "-I", "dummy",
            "--no-video",
            "--sout=#transcode{acodec=s16l,channels=2,samplerate=48000}:std{access=file,mux=wav,dst=$voSoutDst}",
            $oggPath,
            "vlc://quit"
        )
        $prevEap = $ErrorActionPreference
        try {
            $ErrorActionPreference = "Continue"
            $voVlcOut = & $VlcExe @voVlcArgs 2>&1 | Out-String
            $voVlcCode = $LASTEXITCODE
        } finally {
            $ErrorActionPreference = $prevEap
        }
        if ($voVlcCode -ne 0 -or -not (Test-Path -LiteralPath $wavPath -PathType Leaf)) {
            throw "VLC decode of Arif Iqbal VO #$($idx + 1) ($hexId) failed (exit=$voVlcCode):`n$voVlcOut"
        }
        $WnsVoWavPaths.Add($wavPath)
    }

    $WnsMixedWavPath = Join-Path $WorkDir "wns_mixed.wav"
    $mixRes = [Cb2076AudioBuilder]::MixVoiceoverOntoBedWav($WnsRawWavPath, $WnsVoWavPaths.ToArray(), $WnsMixedWavPath, 0.6, 0.12, 0.35, 1.0)
    Write-Host ("      Mixed {0} Arif Iqbal VO clips ({1:F2}s VO, lead={2:F2}s, gap={3:F2}s, duck=0.35) -> wns_mixed.wav ({4:F2}s)" -f `
        $mixRes.ClipCount, $mixRes.TotalVoSec, $mixRes.UsedLeadSec, $mixRes.UsedGapSec, $mixRes.OutputDurationSec)

    $wnsWemRes = [Cb2076AudioBuilder]::BuildWemFromWav($WnsMixedWavPath, $StagedWnsWemPath, 0.0, 0.0)
    Write-Host ("      WNS Raw={0:F3}s | Trim=[{1:F3}s .. {2:F3}s] | Final={3:F3}s ({4} frames) | WEM={5} B (data@0x60) | MD5={6}" -f `
        $wnsWemRes.RawDurationSec, $wnsWemRes.TrimStartSec, $wnsWemRes.TrimEndSec, `
        $wnsWemRes.TrimmedDurationSec, $wnsWemRes.TrimmedFrames, $wnsWemRes.WemBytes, $wnsWemRes.Md5Hex)
    Write-Host ("      WNS DSP: Intro0-60s RMS {0:F2} -> {1:F2} dBFS | Full RMS {2:F2} -> {3:F2} dBFS | Peak {4:F2} -> {5:F2} dBFS (makeup={6:+0.00;-0.00} dB)" -f `
        $wnsWemRes.PreIntro0To60RmsDbfs, $wnsWemRes.PostIntro0To60RmsDbfs, `
        $wnsWemRes.PreFullRmsDbfs, $wnsWemRes.PostFullRmsDbfs, `
        $wnsWemRes.PrePeakDbfs, $wnsWemRes.PostPeakDbfs, $wnsWemRes.AppliedMakeupDb)

    # Step 4: Unbundle cp_music.bnk and patch Mikoshi (912978375/848886798/94701693) + WNS TV (689890646/177071028/52671480) in-place
    $BnkDepotRel = "base\sound\soundbanks\cp_music.bnk"
    Write-Host "[4/5] Unbundling & patching '$BnkDepotRel' in-place (Mikoshi + WNS BUS_Music_FinalBoards, zero byte-size shift)..."
    Invoke-Wkit -Arguments @("unbundle", $SoundbanksArchive, "-o", $UnbDir, "-r", "cp_music\.bnk$") | Out-Null
    $UnbBnkPath = Join-Path $UnbDir $BnkDepotRel
    if (-not (Test-Path -LiteralPath $UnbBnkPath -PathType Leaf)) {
        throw "Failed to extract '$BnkDepotRel' from '$SoundbanksArchive'."
    }
    $StagedBnkPath = Join-Path $StageSoundbanksDir "cp_music.bnk"
    Copy-Item -LiteralPath $UnbBnkPath -Destination $StagedBnkPath -Force

    $bnkRes = [Cb2076AudioBuilder]::PatchCpMusicBnk($StagedBnkPath)
    Write-Host ("      cp_music.bnk={0} B (exact parity) | Mikoshi: Play@0x{1:X}->{2} Stop@0x{3:X}->{4} Sound@0x{5:X} bus=0x{6:X8} parent={7}" -f `
        $bnkRes.FileSize, $bnkRes.PlayActionOffset, $bnkRes.PatchedPlayTargetId, `
        $bnkRes.StopActionOffset, $bnkRes.PatchedStopTargetId, `
        $bnkRes.SoundOffset, $bnkRes.PatchedOverrideBusId, $bnkRes.PatchedDirectParentId)
    Write-Host ("      WNS TV: Play@0x{0:X}->{1} Stop@0x{2:X}->{3} Sound@0x{4:X} plug=0x{5:X8} mem={6} bus=0x{7:X8} parent={8} atten=0x{9:X8} pos3D=0x{10:X2}" -f `
        $bnkRes.WnsPlayActionOffset, $bnkRes.PatchedWnsPlayTargetId, `
        $bnkRes.WnsStopActionOffset, $bnkRes.PatchedWnsStopTargetId, `
        $bnkRes.WnsSoundOffset, $bnkRes.PatchedWnsPluginId, $bnkRes.PatchedWnsMemSize, `
        $bnkRes.PatchedWnsOverrideBusId, $bnkRes.PatchedWnsDirectParentId, $bnkRes.PatchedWnsAttenuationId, $bnkRes.PatchedWnsPos3D)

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
        $archInfo -notmatch 'base\\sound\\soundbanks\\media\\248854244\.wem') {
        throw "WolvenKit archiveinfo verification failed: missing expected paths in '$OutArchivePath':`n$archInfo"
    }

    $archSize = (Get-Item -LiteralPath $OutArchivePath).Length
    if ($archSize -le 0) {
        throw "Built archive is empty: '$OutArchivePath'."
    }
    Write-Host "SUCCESS: Built & verified '$OutArchivePath' ($archSize bytes, cp_music.bnk + 445148059.wem + 248854244.wem)." -ForegroundColor Green
} finally {
    if (Test-Path -LiteralPath $WorkDir) {
        Remove-Item -LiteralPath $WorkDir -Recurse -Force -ErrorAction SilentlyContinue
    }
    $env:DOTNET_ROOT = $prevDotnetRoot
}
