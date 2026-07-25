param(
    [string]$Target,
    [switch]$Execute,
    [switch]$Report
)

$framework = Join-Path $PSScriptRoot 'Core\BlackFlynn.Framework.psm1'
Import-Module $framework -Force

if ($Target) {
    Invoke-BFAssessment -Target $Target -Execute:$Execute -IncludeReport:$Report
}
else {
    Get-BFFrameworkStatus
}
