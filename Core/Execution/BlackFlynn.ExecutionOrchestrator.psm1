# ==========================================
# BLACKFLYNN EXECUTION ORCHESTRATOR V1
# ==========================================


function Invoke-BFWorkflowExecution {


param(

    [Parameter(Mandatory=$true)]
    [Array]$Workflow,

    [Parameter(Mandatory=$true)]
    [string]$Target

)



Write-Host ""
Write-Host "================================="
Write-Host " BLACKFLYNN EXECUTION ORCHESTRATOR"
Write-Host "================================="



$results=@()



foreach($step in $Workflow)
{


Write-Host ""
Write-Host "[+] Executing:"
Write-Host $step.Tool

Write-Host "Target:"
Write-Host $Target



try
{


$result =
Invoke-BFToolRunner `
-Tool $step.Tool `
-Target $Target



$results += [PSCustomObject]@{


Step=$step.Step

Tool=$step.Tool

Finding=$step.Finding

Status="Completed"

Evidence=$result.Evidence

Output=$result.Output


}



}


catch
{


$results += [PSCustomObject]@{


Step=$step.Step

Tool=$step.Tool

Finding=$step.Finding

Status="Failed"

Evidence=$null

Output=$_.Exception.Message


}



}



}



Write-Host ""
Write-Host "================================="
Write-Host " EXECUTION COMPLETE"
Write-Host "================================="


Write-Host ""
Write-Host "Tools Executed:"
Write-Host $results.Count



return $results



}



Export-ModuleMember -Function Invoke-BFWorkflowExecution