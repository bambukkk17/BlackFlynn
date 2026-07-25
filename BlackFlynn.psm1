# ==========================================
# BLACKFLYNN MASTER PLATFORM
# ==========================================


function Invoke-BFLegacyEnterprise {

param(
    [string]$Target="localhost"
)


Write-Host ""
Write-Host "================================="
Write-Host " BLACKFLYNN SECURITY PLATFORM"
Write-Host "================================="
Write-Host ""


Write-Host "[+] Loading Intelligence Engines..."


Import-Module ".\Core\Intelligence\BlackFlynn.EvidenceCollector.psm1" -Force
Import-Module ".\Core\Intelligence\BlackFlynn.FindingEngine.psm1" -Force
Import-Module ".\Core\Intelligence\BlackFlynn.RemediationEngine.psm1" -Force
Import-Module ".\Core\Intelligence\BlackFlynn.RiskEngine.psm1" -Force
Import-Module ".\Core\Intelligence\BlackFlynn.AssessmentEngine.psm1" -Force
Import-Module ".\Core\Intelligence\BlackFlynn.Normalizer.psm1" -Force


Write-Host "[+] Loading Compliance Engine..."

Import-Module ".\Core\Compliance\BlackFlynn.ComplianceEngine.psm1" -Force


Write-Host "[+] Loading Integration Engine..."

Import-Module ".\Core\Integration\BlackFlynn.IntegrationEngine.psm1" -Force


Write-Host "[+] Loading Reporting Engine..."

Import-Module ".\Core\Reporting\BlackFlynn.EnterpriseReportingEngine.psm1" -Force



Write-Host ""

Write-Host "[+] Running Enterprise Assessment..."



$Enterprise = Invoke-BFEnterpriseReport -Target $Target



Write-Host ""

Write-Host "[+] Creating Report..."



$Report = New-BFEnterpriseReport `
    -EnterpriseReport $Enterprise



Write-Host ""

Write-Host "================================="
Write-Host " BLACKFLYNN COMPLETE"
Write-Host "================================="

Write-Host ""

Write-Host "Target:"
Write-Host $Enterprise.Target

Write-Host ""

Write-Host "Risk Score:"
Write-Host $Enterprise.RiskScore

Write-Host ""

Write-Host "Compliance:"
Write-Host $Enterprise.ComplianceScore

Write-Host ""

Write-Host "Report:"
Write-Host $Report


return $Enterprise

}



Import-Module (Join-Path $PSScriptRoot 'Core\BlackFlynn.Framework.psm1') -Force
Import-Module (Join-Path $PSScriptRoot 'Core\ModuleSystem\BlackFlynn.ToolSpec.psm1') -Force

function Invoke-BlackFlynn {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)][string]$Target,
        [switch]$Execute,
        [switch]$Report
    )

    Invoke-BFAssessment -Target $Target -Execute:$Execute -IncludeReport:$Report -WhatIf:$WhatIfPreference
}

Export-ModuleMember -Function Invoke-BlackFlynn, Get-BFModule, Get-BFAdapter, Get-BFFrameworkStatus, Get-BFToolGraph, Get-BFToolConnection, New-BFAssessmentPlan, New-BFAutomationPlan, Invoke-BFAutomationPlan, Invoke-BFAssessment, Export-BFReport, Get-BFToolSpec, Test-BFToolSpec, Get-BFIntegrationCoverage, New-BFToolSpecTemplate
