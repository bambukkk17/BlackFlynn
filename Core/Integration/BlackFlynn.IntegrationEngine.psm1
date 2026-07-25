# ==========================================
# BLACKFLYNN INTEGRATION ENGINE
# Dependency Loader
# ==========================================


$Modules = @(

    "$PSScriptRoot\..\Intelligence\BlackFlynn.EvidenceCollector.psm1"

    "$PSScriptRoot\..\Intelligence\BlackFlynn.EvidenceEngine.psm1"

    "$PSScriptRoot\..\Intelligence\BlackFlynn.FindingEngine.psm1"

    "$PSScriptRoot\..\Intelligence\BlackFlynn.RemediationEngine.psm1"

    "$PSScriptRoot\..\Intelligence\BlackFlynn.RiskEngine.psm1"

    "$PSScriptRoot\..\Intelligence\BlackFlynn.AssessmentEngine.psm1"

    "$PSScriptRoot\..\Intelligence\BlackFlynn.Normalizer.psm1"

    "$PSScriptRoot\..\Compliance\BlackFlynn.ComplianceEngine.psm1"

)



foreach ($Module in $Modules) {

    if (Test-Path $Module) {

        Import-Module $Module -Force

    }
    else {

        Write-Warning "Missing module: $Module"

    }

}




function Invoke-BFEnterpriseReport {


    [CmdletBinding()]


    param(

        [string]$Target = "localhost"

    )



    Write-Host ""

    Write-Host "================================="

    Write-Host " BLACKFLYNN ENTERPRISE PIPELINE"

    Write-Host "================================="

    Write-Host ""




    Write-Host "[+] Running Security Assessment..."

    $Assessment = Invoke-BFAssessment -Target $Target



    if ($null -eq $Assessment) {

        throw "Assessment Engine returned no data"

    }




    Write-Host ""

    Write-Host "[+] Normalizing Data..."

    $Normalized = Invoke-BFNormalization -Assessment $Assessment




    Write-Host ""

    Write-Host "[+] Running Compliance Checks..."

    $Compliance = Invoke-BFComplianceCheck -Target $Target




    $EnterpriseReport = [PSCustomObject]@{


        Target = $Target


        Generated = Get-Date



        RiskScore = $Assessment.RiskScore


        Severity = $Assessment.Severity



        Evidence = $Normalized.Evidence


        Findings = $Normalized.Findings



        ComplianceScore = $Compliance.ComplianceScore


        ComplianceChecks = $Compliance.Checks



        Remediation = $Assessment.Remediation


    }




    Write-Host ""

    Write-Host "================================="

    Write-Host " BLACKFLYNN ENTERPRISE REPORT READY"

    Write-Host "================================="

    Write-Host ""



    return $EnterpriseReport


}




Export-ModuleMember -Function Invoke-BFEnterpriseReport