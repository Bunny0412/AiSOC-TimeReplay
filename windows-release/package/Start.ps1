param(
    [switch]$ValidateOnly,
    [switch]$NoPause
)

$ErrorActionPreference = 'Stop'
$pauseOnExit = -not $ValidateOnly -and -not $NoPause -and
    $Host.Name -eq 'ConsoleHost' -and -not [Console]::IsInputRedirected

try {
    & (Join-Path $PSScriptRoot 'bin\Manage-AiSOC.ps1') -Action Start -ValidateOnly:$ValidateOnly
} catch {
    if ($pauseOnExit) {
        Write-Host $_.Exception.Message -ForegroundColor Red
    }
    throw
} finally {
    if ($pauseOnExit) {
        $null = Read-Host 'Review the startup output above, then press Enter to close'
    }
}
