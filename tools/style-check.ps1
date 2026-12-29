# Checks the code style (.editorconfig); -Fix applies it instead.
param([switch]$Fix)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
. (Join-Path $PSScriptRoot 'refs.ps1')
$refs = Get-PublicRefs $root
# dotnet format takes no build properties: MSBuild reads them from the environment instead.
$env:ManagedDir = $refs.ManagedDir
$env:BepInExCore = $refs.BepInExCore
$verify = @()
if (-not $Fix) { $verify += '--verify-no-changes' }
foreach ($project in 'src', 'tests/SeaPowerKeel.ModManager.Tests') {
    $path = Join-Path $root $project
    dotnet restore $path
    if ($LASTEXITCODE -ne 0) { throw "Restore failed: $project" }
    dotnet format $path --no-restore --severity warn @verify
    if ($LASTEXITCODE -ne 0) { throw "Style: $project. tools/style-check.ps1 -Fix applies the changes." }
}
