# ==========================================
# BLACKFLYNN ASSESSMENT PIPELINE V3
# ==========================================


function Invoke-BlackFlynnAssessment {


param(

    [Parameter(Mandatory=$true)]
    [string]$Target

)


Write-Host ""
Write-Host "================================="
Write-Host " BLACKFLYNN AUTONOMOUS ASSESSMENT V3"
Write-Host "================================="



# ==========================================
# LOAD MODULES
# ==========================================


Import-Module `
.\Core\Execution\Adapters\BlackFlynn.Nmap.psm1 `
-Force


Import-Module `
.\Core\Execution\Runner\BlackFlynn.ToolRunner.psm1 `
-Force


Import-Module `
.\Core\Evidence\BlackFlynn.EvidenceCollector.psm1 `
-Force


Import-Module `
.\Core\Intelligence\BlackFlynn.EvidenceCorrelationV2.psm1 `
-Force


Import-Module `
.\Core\Risk\BlackFlynn.RiskEngineV2.psm1 `
-Force


Import-Module `
.\Core\Intelligence\BlackFlynn.RemediationEngineV2.psm1 `
-Force


Import-Module `
.\Core\Reporting\BlackFlynn.EnterpriseAssessmentReport.psm1 `
-Force



# ==========================================
# STEP 1 - SCAN
# ==========================================


Write-Host ""
Write-Host "[1] Running Nmap"



$result = Invoke-BFToolRunner `
-Tool nmap `
-Target $Target



if($null -eq $result)
{
throw "Nmap returned no result"
}



# ==========================================
# STEP 2 - EVIDENCE
# ==========================================


Write-Host ""
Write-Host "[2] Collecting Evidence"



Add-BFEvidence `
-Result $result |
Out-Null



$evidence=@(
$result.Evidence
)



if($evidence.Count -eq 0)
{
throw "No evidence returned from scanner"
}



Write-Host ""
Write-Host "Evidence Items:"
Write-Host $evidence.Count



# ==========================================
# STEP 3 - FINDINGS
# ==========================================


Write-Host ""
Write-Host "[3] Correlating Evidence"



$findings =
Invoke-BFEvidenceCorrelationV2 `
-Evidence $evidence



# ==========================================
# STEP 4 - RISK
# ==========================================


Write-Host ""
Write-Host "[4] Calculating Risk"



$risk =
Invoke-BFRiskCalculation `
-Findings $findings



# ==========================================
# STEP 5 - REMEDIATION
# ==========================================


Write-Host ""
Write-Host "[5] Generating Remediation"



$remediation =
Invoke-BFRemediationGeneration `
-RiskItems $risk



# ==========================================
# STEP 6 - REPORT
# ==========================================


Write-Host ""
Write-Host "[6] Creating Report"



$report =
New-BFEnterpriseReport `
-Target $Target `
-Findings $findings `
-Risk $risk `
-Remediation $remediation `
-Evidence $evidence



# ==========================================
# RETURN OBJECT
# ==========================================


$output=[PSCustomObject]@{


Target=$Target

Status="Completed"

Findings=$findings

RiskAnalysis=$risk

RemediationPlan=$remediation

Evidence=$evidence

Report=$report


}



Write-Host ""
Write-Host "================================="
Write-Host " ASSESSMENT COMPLETE"
Write-Host "================================="



return $output


}



Export-ModuleMember -Function Invoke-BlackFlynnAssessment