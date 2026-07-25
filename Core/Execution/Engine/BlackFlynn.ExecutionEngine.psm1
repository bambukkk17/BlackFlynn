# ==========================================
# BLACKFLYNN EXECUTION ENGINE V1
# ==========================================


function Invoke-BFExecutionEngine {


param(

[Parameter(Mandatory)]
[string]$Target,


[Parameter(Mandatory)]
[string[]]$Tools

)



Write-Host ""

Write-Host "================================="
Write-Host " BLACKFLYNN EXECUTION ENGINE"
Write-Host "================================="

Write-Host ""

Write-Host "Target:"
Write-Host $Target


Write-Host ""

Write-Host "Execution Queue:"


$Tools | ForEach-Object {

Write-Host "- $_"

}



Import-Module `
.\Core\Execution\Registry\BlackFlynn.AdapterRegistry.psm1 `
-Force



$Results=@()



foreach($Tool in $Tools)
{


Write-Host ""

Write-Host "[+] Executing Tool:"
Write-Host $Tool



try
{


$result = Invoke-BFRegisteredAdapter `
-Tool $Tool `
-Target $Target



$Results += $result



}

catch
{


Write-Warning `
"$Tool failed: $($_.Exception.Message)"



}



}



Write-Host ""

Write-Host "================================="
Write-Host " EXECUTION COMPLETE"
Write-Host "================================="


return $Results



}



Export-ModuleMember `
-Function Invoke-BFExecutionEngine