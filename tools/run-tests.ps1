# Builds the mod manager and runs its unit tests, against the public pinned references only (refs.ps1).
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
. (Join-Path $PSScriptRoot 'refs.ps1')
$refs = Get-PublicRefs $root
dotnet test (Join-Path $root 'tests/SeaPowerKeel.ModManager.Tests') -c Release "-p:ManagedDir=$($refs.ManagedDir)" "-p:BepInExCore=$($refs.BepInExCore)"
if ($LASTEXITCODE -ne 0) { throw 'Build or unit tests failed' }
