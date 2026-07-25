# ==========================================
# BLACKFLYNN MASTER ORCHESTRATOR V1
# ==========================================


function Invoke-BlackFlynnFullAssessment {


param(

[Parameter(Mandatory=$true)]
[string]$Target

)



Write-Host ""
Write-Host "================================="
Write-Host " BLACKFLYNN FULL ASSESSMENT"
Write-Host "================================="



#
# LOAD MODULES
#


Import-Module `
.\Core\Engine\BlackFlynn.AssessmentPipeline.psm1 `
-Force


Import-Module `
.\Core\Assets\BlackFlynn.AssetIntelligenceV2.psm1 `
-Force


Import-Module `
.\Core\Assets\BlackFlynn.AssetDatabase.psm1 `
-Force


Import-Module `
.\Core\Intelligence\BlackFlynn.AttackSurfaceMapper.psm1 `
-Force


Import-Module `
.\Core\Intelligence\BlackFlynn.ThreatIntelligence.psm1 `
-Force


Import-Module `
.\Core\Intelligence\BlackFlynn.DecisionEngineV3.psm1 `
-Force



#
# STEP 1
#

Write-Host ""
Write-Host "[1] Assessment"



$assessment =
Invoke-BlackFlynnAssessment `
-Target $Target



#
# STEP 2
#

Write-Host ""
Write-Host "[2] Asset Intelligence"



$asset =
Invoke-BFAssetIntelligence `
-Assessment $assessment



Save-BFAsset `
-Asset $asset |
Out-Null



#
# STEP 3
#

Write-Host ""
Write-Host "[3] Attack Surface"



$surface =
Invoke-BFAttackSurfaceMapping `
-Asset $asset



#
# STEP 4
#

Write-Host ""
Write-Host "[4] Threat Intelligence"



$threat =
Invoke-BFThreatCorrelation `
-AttackSurface $surface



#
# STEP 5
#

Write-Host ""
Write-Host "[5] Autonomous Decision"



$decision =
Invoke-BFAutonomousDecision `
-Risk $assessment.RiskAnalysis `
-Threats $threat



#
# FINAL OBJECT
#


$result=[PSCustomObject]@{


Target=$Target

Assessment=$assessment

Asset=$asset

AttackSurface=$surface

ThreatIntelligence=$threat

Decision=$decision

Completed=(Get-Date)


}



Write-Host ""
Write-Host "================================="
Write-Host " BLACKFLYNN COMPLETE"
Write-Host "================================="



return $result



}



Export-ModuleMember `
-Function Invoke-BlackFlynnFullAssessment