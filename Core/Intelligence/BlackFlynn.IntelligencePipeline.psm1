# ==========================================
# BLACKFLYNN INTELLIGENCE PIPELINE V4
# TOOL INTELLIGENCE ORCHESTRATOR
# ==========================================


function Invoke-BFIntelligenceBuild {


    Write-Host ""
    Write-Host "================================="
    Write-Host " BLACKFLYNN INTELLIGENCE BUILD V4"
    Write-Host "================================="



    #
    # LOAD MODULES
    #

    Import-Module `
    .\Core\Intelligence\BlackFlynn.ToolIntelligence.psm1 `
    -Force


    Import-Module `
    .\Core\Intelligence\Classification\BlackFlynn.ToolClassifierV2.psm1 `
    -Force


    Import-Module `
    .\Core\Intelligence\BlackFlynn.ToolEnrichment.psm1 `
    -Force


    Import-Module `
    .\Core\Intelligence\Normalization\BlackFlynn.ToolNormalizer.psm1 `
    -Force



    #
    # INITIALIZE DATABASE
    #

    Write-Host ""
    Write-Host "[+] Initializing tool intelligence"


    Initialize-BFToolIntelligence



    #
    # LOAD TOOLS
    #

    Write-Host ""
    Write-Host "[+] Loading BlackArch inventory"


    $tools = Get-BFTools



    Write-Host ""
    Write-Host "Inventory:"
    Write-Host $tools.Count



    if(!$tools)
    {
        throw "No tools loaded"
    }



    #
    # NORMALIZATION
    #

    Write-Host ""
    Write-Host "[+] Normalizing tools"


    if(Get-Command Invoke-BFToolNormalization -ErrorAction SilentlyContinue)
    {

        $tools =
        Invoke-BFToolNormalization `
        -Tools $tools


        Write-Host "Normalized:"
        Write-Host $tools.Count

    }
    else
    {

        Write-Host "Normalizer unavailable - skipping"

    }




    #
    # CLASSIFICATION
    #

    Write-Host ""
    Write-Host "[+] Classifying tools"



    $tools =
    Invoke-BFToolClassification `
    -Tools $tools



    Write-Host "Classified:"
    Write-Host $tools.Count




    #
    # ENRICHMENT
    #

    Write-Host ""
    Write-Host "[+] Enriching intelligence"



    $tools =
    Invoke-BFToolEnrichment `
    -Tools $tools



    Write-Host "Enriched:"
    Write-Host $tools.Count





    #
    # SAVE CACHE
    #

    $database =
    ".\Database"



    if(!(Test-Path $database))
    {

        New-Item `
        -ItemType Directory `
        -Path $database |
        Out-Null

    }



    $cache =
    ".\Database\BlackFlynn.ToolIntelligence.json"



    $tools |
    ConvertTo-Json `
    -Depth 10 |
    Out-File `
    $cache `
    -Encoding UTF8




    Write-Host ""
    Write-Host "================================="
    Write-Host " INTELLIGENCE COMPLETE"
    Write-Host "================================="

    Write-Host ""

    Write-Host "Tools:"
    Write-Host $tools.Count


    Write-Host ""

    Write-Host "Cache:"
    Write-Host $cache



    return $tools

}





function Get-BFIntelligenceCache {


    $cache =
    ".\Database\BlackFlynn.ToolIntelligence.json"


    if(!(Test-Path $cache))
    {
        Write-Warning "Cache not found"
        return
    }


    Get-Content `
    $cache `
    -Raw |
    ConvertFrom-Json

}





Export-ModuleMember `
-Function `
Invoke-BFIntelligenceBuild,Get-BFIntelligenceCache