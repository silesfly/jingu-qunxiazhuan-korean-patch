param(
    [Parameter(Mandatory = $true)][string]$RepoRoot,
    [Parameter(Mandatory = $true)][string]$ReleaseZip,
    [string]$Work = ''
)

# Runs the T3 (hook registration) and T5 (install/uninstall) test suites on a Windows host.
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File run-windows-tests.ps1 `
#          -RepoRoot <checkout> -ReleaseZip <JinGuKoreanPatch_v1.0.2.zip> [-Work <scratch dir>]
$ErrorActionPreference = 'Stop'
if (-not $Work) { $Work = Join-Path $env:TEMP 'jingu-tests' }
New-Item -ItemType Directory -Force -Path $Work | Out-Null
Write-Host "scratch: $Work"

$results = @()
& (Join-Path $PSScriptRoot 't3\run_t3.ps1') -RepoRoot $RepoRoot -Work $Work
$t3 = $LASTEXITCODE
$results += [pscustomobject]@{ Suite = 'T3'; ExitCode = $t3 }
Write-Host "T3 exit: $t3"

& (Join-Path $PSScriptRoot 't5\run_t5.ps1') -RepoRoot $RepoRoot -ReleaseZip $ReleaseZip -Work $Work
$t5 = $LASTEXITCODE
$results += [pscustomobject]@{ Suite = 'T5'; ExitCode = $t5 }
Write-Host "T5 exit: $t5"

Write-Host ''
$results | Format-Table -AutoSize | Out-String | Write-Host
if (($results | Where-Object { $_.ExitCode -ne 0 }).Count -eq 0) {
    Write-Host 'RESULT: ALL PASS'
    exit 0
}
Write-Host 'RESULT: FAIL'
exit 1
