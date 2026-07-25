# ==========================================
# BLACKFLYNN ASSESSMENT ENGINE
# ==========================================


# Load Dependencies

Import-Module "$PSScriptRoot\BlackFlynn.EvidenceCollector.psm1" -Force
Import-Module "$PSScriptRoot\BlackFlynn.FindingEngine.psm1" -Force
Import-Module "$PSScriptRoot\BlackFlynn.RemediationEngine.psm1" -Force
Import-Module "$PSScriptRoot\BlackFlynn.RiskEngine.psm1" -Force



function Invoke-BFAssessment {


[CmdletBinding()]

param(

    [string]$Target = "localhost"

)



Write-Host ""

Write-Host "================================="

Write-Host " BLACKFLYNN SECURITY ASSESSMENT"

Write-Host "================================="

Write-Host ""

Write-Host "Target:"
Write-Host $Target

Write-Host ""




# ===============================
# Evidence Collection
# ===============================


Write-Host "[+] Collecting Evidence..."



$Evidence = Invoke-BFEvidenceCollector -Target $Target



if($null -eq $Evidence)
{

    throw "Evidence Collector returned no data"

}




# ===============================
# Finding Analysis
# ===============================


Write-Host ""

Write-Host "[+] Analysing Findings..."



$Findings = Invoke-BFFindingAnalysis -Evidence $Evidence




# ===============================
# Risk Calculation
# ===============================


Write-Host ""

Write-Host "[+] Calculating Risk..."



$RiskScore = 0



foreach($Finding in $Findings)
{


switch($Finding.Severity)
{

"Critical" {

$RiskScore += 40

}


"High" {

$RiskScore += 25

}


"Medium" {

$RiskScore += 15

}


"Low" {

$RiskScore += 5

}


}

}



if($RiskScore -gt 100)
{
$RiskScore = 100
}



$Severity = "LOW"



if($RiskScore -ge 75)
{
$Severity = "CRITICAL"
}

elseif($RiskScore -ge 50)
{
$Severity = "HIGH"
}

elseif($RiskScore -ge 25)
{
$Severity = "MEDIUM"
}





# ===============================
# Remediation
# ===============================


Write-Host ""

Write-Host "[+] Generating Remediation..."



$Remediation = Invoke-BFRemediationAnalysis -Findings $Findings




# ===============================
# Result Object
# ===============================


$result = [PSCustomObject]@{


Target = $Target


Date = Get-Date



EvidenceCount = $Evidence.Count



FindingsCount = $Findings.Count



RiskScore = "$RiskScore / 100"



Severity = $Severity



Evidence = $Evidence



Findings = $Findings



Remediation = $Remediation



}



Write-Host ""

Write-Host "================================="

Write-Host " ASSESSMENT COMPLETE"

Write-Host "================================="


return $result


}




Export-ModuleMember -Function Invoke-BFAssessment