# ==========================================
# BLACKFLYNN ASSESSMENT ORCHESTRATOR V3
# ==========================================


function Invoke-BFAssessment {

param(

    [Parameter(Mandatory=$true)]
    [string]$Target

)


Write-Host ""
Write-Host "================================="
Write-Host " BLACKFLYNN SECURITY ASSESSMENT"
Write-Host "================================="


Write-Host ""
Write-Host "Target:"
Write-Host $Target



# ==========================================
# MODULE LOAD
# ==========================================


$Modules = @(

".\Core\Intelligence\BlackFlynn.ToolIntelligence.psm1",

".\Core\Intelligence\BlackFlynn.FindingEngineV2.psm1",

".\Core\Execution\Runner\BlackFlynn.ToolRunner.psm1"

)



foreach($module in $Modules)
{

    if(Test-Path $module)
    {
        Import-Module $module -Force
    }

}



# ==========================================
# TOOL INTELLIGENCE
# ==========================================


Write-Host ""
Write-Host "[+] Loading Tool Intelligence"


Initialize-BFToolIntelligence


$tools = Get-BFTools


Write-Host ""
Write-Host "Tools:"
Write-Host $tools.Count



# ==========================================
# RUN DISCOVERY TOOL
# ==========================================


Write-Host ""
Write-Host "[+] Running Nmap"



$nmap =
Invoke-BFToolRunner `
-Tool nmap `
-Target $Target



if(!$nmap)
{
    throw "Nmap failed"
}



Write-Host ""
Write-Host "Nmap Status:"
Write-Host $nmap.Status



# ==========================================
# EVIDENCE
# ==========================================


$evidence = $nmap.Evidence



Write-Host ""
Write-Host "Evidence Found:"
Write-Host $evidence.Count



# ==========================================
# FINDING ENGINE
# ==========================================


Write-Host ""
Write-Host "[+] Analysing Findings"



$findings =
Invoke-BFFindingAnalysis `
-Evidence $evidence



Write-Host ""
Write-Host "Findings:"
Write-Host $findings.Count



# ==========================================
# RETURN RESULT
# ==========================================


return [PSCustomObject]@{


Target=$Target

Tools=$tools.Count

Nmap=$nmap

Evidence=$evidence

Findings=$findings

Timestamp=Get-Date


}



}



Export-ModuleMember -Function Invoke-BFAssessment