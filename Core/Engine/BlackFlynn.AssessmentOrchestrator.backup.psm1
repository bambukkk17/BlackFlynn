# ==========================================
# BLACKFLYNN ASSESSMENT ORCHESTRATOR V2
# ==========================================


function Invoke-BFAssessment {

param(
    [Parameter(Mandatory)]
    [string]$Target
)


Write-Host ""
Write-Host "================================="
Write-Host " BLACKFLYNN AUTONOMOUS ASSESSMENT"
Write-Host "================================="


Write-Host ""
Write-Host "Target:"
Write-Host $Target



# ==========================================
# LOAD MODULES
# ==========================================


$modules = @(

".\Core\Intelligence\BlackFlynn.ToolIntelligence.psm1",

".\Core\Intelligence\Normalization\BlackFlynn.ToolNormalizer.psm1",

".\Core\Intelligence\Classification\BlackFlynn.ToolClassifierV2.psm1",

".\Core\Intelligence\BlackFlynn.ToolEnrichment.psm1",

".\Core\Execution\Runner\BlackFlynn.ToolRunner.psm1",

".\Core\Intelligence\BlackFlynn.AutonomousDecision.psm1"

)


foreach($module in $modules)
{

    if(Test-Path $module)
    {
        Import-Module $module -Force
    }
    else
    {
        Write-Warning "Missing module: $module"
    }

}



# ==========================================
# LOAD TOOL INTELLIGENCE
# ==========================================


Write-Host ""
Write-Host "[+] Loading Tool Intelligence"


Initialize-BFToolIntelligence


$tools = Get-BFTools


Write-Host ""
Write-Host "Tools Loaded:"
Write-Host $tools.Count



if(!$tools)
{
    throw "No tools available"
}



# ==========================================
# NORMALIZATION
# ==========================================


Write-Host ""
Write-Host "[+] Normalizing Tools"


$normalizedTools =
Invoke-BFToolNormalization `
-Tools $tools



# ==========================================
# CLASSIFICATION
# ==========================================


Write-Host ""
Write-Host "[+] Classifying Tools"


$classifiedTools =
Invoke-BFToolClassification `
-Tools $normalizedTools



# ==========================================
# ENRICHMENT
# ==========================================


Write-Host ""
Write-Host "[+] Enriching Tools"


$enrichedTools =
Invoke-BFToolEnrichment `
-Tools $classifiedTools



Write-Host ""
Write-Host "Enriched Tools:"
Write-Host $enrichedTools.Count



# ==========================================
# RUN NMAP
# ==========================================


Write-Host ""
Write-Host "[+] Running Nmap"


$nmapResult =
Invoke-BFToolRunner `
-Tool nmap `
-Target $Target



if(!$nmapResult)
{
    throw "Nmap returned no result"
}



Write-Host ""
Write-Host "Nmap Status:"
Write-Host $nmapResult.Status



# ==========================================
# CHECK EVIDENCE
# ==========================================


if(!$nmapResult.Evidence)
{

    Write-Warning "No parsed evidence returned"

    $evidence = @()

}
else
{

    $evidence = $nmapResult.Evidence

}



Write-Host ""
Write-Host "Evidence:"
Write-Host $evidence.Count



# ==========================================
# DECISION ENGINE
# ==========================================


Write-Host ""
Write-Host "[+] Running Intelligence Decision"



$recommendations = @()



if($evidence.Count -gt 0)
{

$recommendations =
Invoke-BFAutoDecision `
-Evidence $evidence `
-Tools $enrichedTools

}



# ==========================================
# RETURN OBJECT
# ==========================================


return [PSCustomObject]@{

Target = $Target

Nmap = $nmapResult

Evidence = $evidence

Recommendations = $recommendations

ToolsLoaded = $enrichedTools.Count

Timestamp = Get-Date

}



}



Export-ModuleMember -Function Invoke-BFAssessment