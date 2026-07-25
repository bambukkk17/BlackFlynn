# ==========================================
# BLACKFLYNN MASTER ORCHESTRATOR V4
# ==========================================


function Invoke-BFAssessment {


param(

[Parameter(Mandatory=$true)]
[string]$Target

)



Write-Host ""
Write-Host "================================="
Write-Host " BLACKFLYNN FULL ASSESSMENT V4"
Write-Host "================================="


Write-Host ""
Write-Host "Target:"
Write-Host $Target



#
# Load Modules
#

$Modules=@(

".\Core\Execution\Runner\BlackFlynn.ToolRunner.psm1",

".\Core\Intelligence\BlackFlynn.FindingEngineV2.psm1",

".\Core\Intelligence\BlackFlynn.RiskEngineV2.psm1",

".\Core\Reporting\BlackFlynn.ReportEngine.psm1"

)



foreach($module in $Modules)
{

if(Test-Path $module)
{

Import-Module $module -Force

}

}



#
# STEP 1
# RUN TOOL
#

Write-Host ""
Write-Host "[+] Running Network Discovery"


$nmap =
Invoke-BFToolRunner `
-Tool nmap `
-Target $Target



if(!$nmap)
{
throw "Nmap failed"
}



$evidence=$nmap.Evidence



Write-Host ""
Write-Host "Evidence:"
Write-Host $evidence.Count



#
# STEP 2
# FINDINGS
#

Write-Host ""
Write-Host "[+] Building Findings"


$findings =
Invoke-BFFindingAnalysis `
-Evidence $evidence



#
# STEP 3
# RISK
#

Write-Host ""
Write-Host "[+] Calculating Risk"


$risk =
Invoke-BFRiskAnalysis `
-Findings $findings



#
# STEP 4
# REPORT
#

Write-Host ""
Write-Host "[+] Generating Report"



$report =
New-BFReport `

-Target $Target `

-Findings $findings `

-Risk $risk



Write-Host ""
Write-Host "================================="
Write-Host " ASSESSMENT COMPLETE"
Write-Host "================================="



return [PSCustomObject]@{


Target=$Target

Evidence=$evidence

Findings=$findings

Risk=$risk

Report=$report


}



}



Export-ModuleMember -Function Invoke-BFAssessment