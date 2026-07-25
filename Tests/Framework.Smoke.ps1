# Offline smoke checks; this script never invokes external security tools.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Import-Module (Join-Path $root 'Core\BlackFlynn.Framework.psm1') -Force
Import-Module (Join-Path $root 'Core\ModuleSystem\BlackFlynn.ToolSpec.psm1') -Force

$status = Get-BFFrameworkStatus
if ($status.ModuleCount -lt 1) { throw 'Expected the manifest catalog to contain modules.' }

$webModules = Get-BFModule -Category WebSecurity
if ($webModules.Count -lt 1) { throw 'Expected at least one WebSecurity module.' }

$adapters = Get-BFAdapter
if (@($adapters | Where-Object Name -eq 'nmap').Count -ne 1) { throw 'Expected the registered Nmap adapter.' }

$graph = Get-BFToolGraph
if ($graph.Summary.ToolCount -ne $status.ModuleCount) { throw 'Tool graph does not contain the complete catalog.' }
if ($graph.Summary.CategoryCount -lt 1) { throw 'Tool graph has no categories.' }

$automationPlan = New-BFAutomationPlan -Target localhost -Category Recon
if (@($automationPlan.Lanes | Where-Object { $_.Category -eq 'Recon' -and $_.CatalogToolCount -gt 0 }).Count -ne 1) { throw 'Expected a populated Recon automation lane.' }

$assessmentPlan = New-BFAssessmentPlan -Target localhost
if ($assessmentPlan.Steps.Count -ne 1 -or $assessmentPlan.Steps[0].Adapter -ne 'nmap') { throw 'Expected a single Nmap plan step.' }

$plan = Invoke-BFAssessment -Target localhost
if ($plan.ExecutionMode -ne 'Plan') { throw 'Assessment must default to plan mode.' }
if ($plan.ToolResults.Count -ne 0) { throw 'Plan mode must not execute a tool.' }

$coverage = Get-BFIntegrationCoverage
if ($coverage.CatalogTools -lt 1 -or $coverage.ValidSpecs -lt 1) { throw 'Expected catalog coverage and a valid Nmap specification.' }

Write-Host "Framework smoke checks passed ($($status.ModuleCount) modules discovered)." -ForegroundColor Green
