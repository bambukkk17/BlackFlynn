# ==========================================================
# BLACK FLYNN SECURITY GRID
# Orchestration Engine
# Version 1.1.1
# ==========================================================


$Script:BFOrchestrationVersion = "1.1.1"




# ==========================================================
# RUN SINGLE TOOL
# ==========================================================

function Invoke-BFAutoTool {


param(

    [Parameter(Mandatory)]
    [string]$Tool,


    [Parameter(Mandatory)]
    [string]$Target

)



Write-Host ""

Write-Host "===================================="

Write-Host " BLACK FLYNN AUTO EXECUTOR"

Write-Host "===================================="

Write-Host ""





# ==========================================================
# LOAD TOOL PROFILE
# ==========================================================

$ToolProfile =
Get-BFToolProfile `
-Tool $Tool






if (-not $ToolProfile) {


    return [PSCustomObject]@{


        Tool =
        $Tool


        Status =
        "Profile Missing"


    }


}






Write-Host "[+] Tool:" $ToolProfile.Tool

Write-Host "[+] Category:" $ToolProfile.Category

Write-Host "[+] Executable:" $ToolProfile.Executable







# ==========================================================
# TOOL DISCOVERY
# ==========================================================

$Discovery =
Find-BFTool `
-ToolName $ToolProfile.Executable







if (-not $Discovery.Found) {


    return [PSCustomObject]@{


        Tool =
        $Tool


        Category =
        $ToolProfile.Category


        Status =
        "Missing"


        Error =
        "Executable not found"


    }


}







# ==========================================================
# EXECUTION
# ==========================================================

$ExecutionResult =
Invoke-BFToolExecution `
-Tool $Discovery.MatchedName `
-Target $Target







# ==========================================================
# EVIDENCE COLLECTION
# ==========================================================

$EvidenceFolder =
New-BFEvidenceDirectory






$EvidenceFile =
Save-BFEvidence `
-ExecutionResult $ExecutionResult `
-EvidencePath $EvidenceFolder







return [PSCustomObject]@{


    Tool =
    $ToolProfile.Tool



    Category =
    $ToolProfile.Category



    Discovery =
    $Discovery



    Execution =
    $ExecutionResult



    Evidence =
    $EvidenceFile



}






}









# ==========================================================
# RUN FULL ASSESSMENT
# ==========================================================

function Invoke-BFAutoAssessment {


param(

    [Parameter(Mandatory)]
    [array]$Tools,


    [Parameter(Mandatory)]
    [string]$Target

)





$AssessmentResults = @()





foreach ($CurrentTool in $Tools) {



    $ToolResult =
    Invoke-BFAutoTool `
    -Tool $CurrentTool `
    -Target $Target



    $AssessmentResults += $ToolResult



}






# ==========================================================
# CREATE MANIFEST
# ==========================================================

$ExecutionResults = @()



foreach ($AssessmentItem in $AssessmentResults) {



    if ($AssessmentItem.Execution) {


        $ExecutionResults +=
        $AssessmentItem.Execution


    }



}






if ($ExecutionResults.Count -gt 0) {



    New-BFEvidenceManifest `
    -EvidencePath ".\Evidence" `
    -Results $ExecutionResults



}







Write-Host ""

Write-Host "===================================="

Write-Host " BLACK FLYNN ASSESSMENT COMPLETE"

Write-Host "===================================="







return $AssessmentResults



}







Export-ModuleMember -Function @(

"Invoke-BFAutoTool",

"Invoke-BFAutoAssessment"

)