# Thin typed forwarding shim -> ..\..\cp-devkit\tools\cp_lock.ps1 (no Push-Location, preserves CWD)
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [ValidateSet('run', 'hold', 'status', 'pause', 'resume', 'reconcile')]
    [string]$Verb,

    [string]$LockProfile = '',
    [string]$Worktree = '.',
    [string]$BrokerRoot = '',
    [string]$GameDir = '',
    [string]$SavedGamesDir = '',
    [string]$CetHarnessDir = '',
    [string]$GameProcessName = 'Cyberpunk2077',
    [string]$SteamUserdataDir = '',
    [int]$CooldownSeconds = 30,
    [int]$MaxRunSeconds = 0,
    [int]$AcquireTimeoutSeconds = 0,
    [int]$PollMs = 500,
    [int]$MinVramMiB = -1,
    [int]$KeepBackupZips = 8,

    [string[]]$Skip = @(),

    [switch]$Json,
    [string]$Reason = '',
    [string[]]$Command = @(),
    [string]$CommandBase64 = '',

    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$RemainingCommandArgs = @()
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$canon = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..\cp-devkit\tools\cp_lock.ps1'))
if (-not [System.IO.File]::Exists($canon)) {
    [Console]::Error.WriteLine("Missing canonical cp-devkit script: $canon")
    exit 2
}

$fwd = @{}
foreach ($k in $PSBoundParameters.Keys) {
    if ($k -ne 'RemainingCommandArgs') {
        $fwd[$k] = $PSBoundParameters[$k]
    }
}

if ($RemainingCommandArgs.Count -gt 0) {
    & $canon @fwd @RemainingCommandArgs
} else {
    & $canon @fwd
}
exit $LASTEXITCODE
