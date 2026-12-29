# Thin typed forwarding shim -> ..\..\cp-devkit\tools\deploy_to_gamedir.ps1 (cb2076 defaults)
[CmdletBinding()]
param(
    [string]$SourceDir = '',
    [string]$GameDir = '',

    [string]$ModFolderName = '',
    [string]$CetModName = '',
    [string]$ArchivePrefix = '',
    [string]$GameProcessName = 'Cyberpunk2077',
    [string]$BrokerRoot = '',
    [string]$SavedGamesDir = '',
    [int]$CooldownSeconds = 30,
    [switch]$Force,
    [switch]$DryRun,
    [switch]$Uninstall,
    [switch]$IncludeCetDevHarness,
    [string[]]$IncompatibleModNames = @(),
    [switch]$RemoveIncompatibleMods
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$canon = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..\cp-devkit\tools\deploy_to_gamedir.ps1'))
if (-not [System.IO.File]::Exists($canon)) {
    [Console]::Error.WriteLine("Missing canonical cp-devkit script: $canon")
    exit 2
}

$fwd = @{}
foreach ($k in $PSBoundParameters.Keys) {
    $fwd[$k] = $PSBoundParameters[$k]
}
if (-not $fwd.ContainsKey('SourceDir') -and -not $Uninstall) {
    $fwd['SourceDir'] = Split-Path -Parent $PSScriptRoot
}
if (-not $fwd.ContainsKey('ModFolderName')) {
    $fwd['ModFolderName'] = 'Edgerunners2076'
}
if (-not $fwd.ContainsKey('CetModName')) {
    $fwd['CetModName'] = 'Edgerunners2076Dev'
}

& $canon @fwd
exit $LASTEXITCODE
