param(
    [string]$BasePackage,
    [string]$OutputDirectory = (Join-Path (Split-Path -Parent (Split-Path -Parent $PSScriptRoot)) 'aisoc-release-output'),
    [switch]$CheckOnly
)

$ErrorActionPreference = 'Stop'
$arguments = @((Join-Path $PSScriptRoot 'build.py'), '--output', $OutputDirectory)
if ($BasePackage) { $arguments += @('--base-package', $BasePackage) }
if ($CheckOnly) { $arguments += '--check-only' }
& python @arguments
exit $LASTEXITCODE
