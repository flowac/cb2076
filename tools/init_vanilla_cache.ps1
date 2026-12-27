# Thin typed forwarding shim -> ..\..\cp-devkit\tools\init_vanilla_cache.ps1
[CmdletBinding()]
param(
    [string]$GameDir = '',
    [string]$CacheDir = '',
    [switch]$VerifyOnly,
    [string]$ExpectedGameExeSha256 = 'D9E567071CF23B4D7BA2CC6C2E9C2333DA43292ABA3A5A5405C4752B90D299B2',
    [string]$ExpectedSccLibSha256 = 'A24AF8B70F602E4E48F5DBDB66109FAC42CA11D67D762B2ADD309074B67FA924',
    [string]$ExpectedFinalRedscriptsSha256 = '33B46AAF9C053C78314AA4A65780FAD6C3DF12E0272BF5856E648855CF5C5F25',
    [switch]$AllowCustomHashes
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$canon = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..\cp-devkit\tools\init_vanilla_cache.ps1'))
if (-not [System.IO.File]::Exists($canon)) {
    [Console]::Error.WriteLine("Missing canonical cp-devkit script: $canon")
    exit 2
}

& $canon @PSBoundParameters
exit $LASTEXITCODE
