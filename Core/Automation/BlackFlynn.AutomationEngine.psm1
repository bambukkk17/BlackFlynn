# ==========================================
# BLACKFLYNN AUTOMATION ENGINE V1
# ==========================================


function Invoke-BFAutomatedAssessment {


param(

[Parameter(Mandatory)]
[string]$Target

)



Write-Host ""

Write-Host "================================="
Write-Host " BLACKFLYNN AUTOMATED ASSESSMENT"
Write-Host "================================="

Write-Host ""

Write-Host "Target:"
Write-Host $Target



# Import runner

Import-Module `
.\Core\Execution\Runner\BlackFlynn.ToolRunner.psm1 `
-Force



$ToolPlan=@()



# Initial tool selection logic

$ToolPlan += "nmap"



Write-Host ""

Write-Host "[+] Tool Plan"

$ToolPlan



$Results=@()



foreach($Tool in $ToolPlan)
{


Write-Host ""

Write-Host "[+] Executing:"
Write-Host $Tool



try
{

$result = Invoke-BFToolRunner `
-Tool $Tool `
-Target $Target


$Results += $result


}

catch
{

Write-Warning $_.Exception.Message

}



}



Write-Host ""

Write-Host "================================="
Write-Host " AUTOMATION COMPLETE"
Write-Host "================================="



return $Results



}



Export-ModuleMember -Function Invoke-BFAutomatedAssessment