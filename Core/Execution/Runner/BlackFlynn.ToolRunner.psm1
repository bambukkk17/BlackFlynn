# ==========================================
# BLACKFLYNN TOOL RUNNER V2
# ==========================================


function Invoke-BFToolRunner {


param(

    [Parameter(Mandatory=$true)]
    [string]$Tool,

    [Parameter(Mandatory=$true)]
    [string]$Target

)



Write-Host ""
Write-Host "================================="
Write-Host " BLACKFLYNN TOOL RUNNER V2"
Write-Host "================================="


Write-Host ""
Write-Host "Tool:"
Write-Host $Tool

Write-Host "Target:"
Write-Host $Target



switch($Tool.ToLower())
{


"nmap"
{

if(!(Get-Command Invoke-BFNmap -ErrorAction SilentlyContinue))
{

Import-Module `
.\Core\Adapters\BlackFlynn.NmapAdapter.psm1 `
-Force

}


$result = Invoke-BFNmap `
-Target $Target


break

}



default:
{

throw "No adapter available for tool: $Tool"

}


}



return $result


}



Export-ModuleMember -Function Invoke-BFToolRunner