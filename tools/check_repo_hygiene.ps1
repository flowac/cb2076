# Thin typed forwarding shim -> ..\..\cp-devkit\tools\check_repo_hygiene.ps1 (cb2076 defaults)
[CmdletBinding()]
param(
    [string]$RepoRoot = '',
    [switch]$Staged,
    [switch]$Json,
    [switch]$Quiet
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$canon = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..\cp-devkit\tools\check_repo_hygiene.ps1'))
if (-not [System.IO.File]::Exists($canon)) {
    [Console]::Error.WriteLine("Missing canonical cp-devkit script: $canon")
    exit 2
}

$fwd = @{}
foreach ($k in $PSBoundParameters.Keys) {
    $fwd[$k] = $PSBoundParameters[$k]
}
if (-not $fwd.ContainsKey('RepoRoot') -or [string]::IsNullOrWhiteSpace([string]$fwd['RepoRoot'])) {
    $fwd['RepoRoot'] = Split-Path -Parent $PSScriptRoot
}

& $canon @fwd
exit $LASTEXITCODE
