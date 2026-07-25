# ==========================================
# BLACKFLYNN MULTI TARGET ASSESSMENT V2
# ==========================================


function Invoke-BFMultiAssessment {


param(

    [Parameter(Mandatory=$true)]
    [string[]]$Targets

)



Write-Host ""
Write-Host "================================="
Write-Host " BLACKFLYNN MULTI TARGET ENGINE V2"
Write-Host "================================="



$results = @()



foreach($target in $Targets)
{


Write-Host ""
Write-Host "[+] Assessing $target"



try
{


$assessment = Invoke-BlackFlynnAssessment `
-Target $target



$results += [PSCustomObject]@{


Target=$target

Status="Completed"

Findings=$assessment.Findings.Count

RiskItems=$assessment.RiskAnalysis.Count

Report=$assessment


}



}


catch
{


Write-Warning $_.Exception.Message


$results += [PSCustomObject]@{


Target=$target

Status="Failed"

Findings=0

RiskItems=0

Report=$null

Error=$_.Exception.Message


}



}



}



Write-Host ""
Write-Host "================================="
Write-Host " MULTI TARGET COMPLETE"
Write-Host "================================="



return $results



}



Export-ModuleMember -Function Invoke-BFMultiAssessment