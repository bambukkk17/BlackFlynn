# ==========================================
# BLACKFLYNN STARTUP
# ==========================================

Clear-Host

Write-Host ""
Write-Host "=================================" -ForegroundColor Cyan
Write-Host " BLACKFLYNN STARTUP"
Write-Host "=================================" -ForegroundColor Cyan
Write-Host ""


# ==========================================
# MODULE LOAD LIST
# ==========================================

$Modules = @(

    ".\Core\Intelligence\BlackFlynn.ToolIntelligence.psm1"

    ".\Core\Intelligence\BlackFlynn.ToolClassifier.psm1"

    ".\Core\Intelligence\BlackFlynn.ClassificationReport.psm1"

    ".\Core\Intelligence\BlackFlynn.KnowledgeEngine.psm1"

    ".\Core\Intelligence\BlackFlynn.AnalysisEngine.psm1"

    ".\Core\Intelligence\BlackFlynn.RiskEngine.psm1"

    ".\Core\Intelligence\BlackFlynn.AttackSurface.psm1"

    ".\Core\Intelligence\BlackFlynn.EvidenceCollector.psm1"

    ".\Core\Intelligence\BlackFlynn.FindingEngine.psm1"

    ".\Core\Intelligence\BlackFlynn.RemediationEngine.psm1"

)


# ==========================================
# IMPORT MODULES
# ==========================================

foreach($Module in $Modules)
{

    if(Test-Path $Module)
    {

        try
        {

            Import-Module $Module -Force -ErrorAction Stop

            Write-Host "[+] Loaded: $Module" -ForegroundColor Green

        }

        catch
        {

            Write-Host "[!] Failed loading: $Module" -ForegroundColor Red

            Write-Host $_.Exception.Message

        }

    }

    else
    {

        Write-Host "[!] Missing: $Module" -ForegroundColor Yellow

    }

}


# ==========================================
# DATABASE
# ==========================================

$Database = ".\Database"


if(Test-Path $Database)
{

    $ToolCount = (
        Get-ChildItem $Database -Recurse -File |
        Measure-Object
    ).Count

}
else
{

    $ToolCount = 0

}



Write-Host ""

Write-Host "=================================" -ForegroundColor Cyan
Write-Host " BLACKFLYNN READY"
Write-Host "=================================" -ForegroundColor Cyan

Write-Host ""

Write-Host "[+] Tool Database: $ToolCount files"

Write-Host ""

Write-Host "Available Commands:"
Write-Host ""

Get-Command -Module BlackFlynn* |
Select-Object -ExpandProperty Name |
Sort-Object |
ForEach-Object {

    Write-Host " $_"

}


Write-Host ""

Write-Host "=================================" -ForegroundColor Cyan
Write-Host " BLACKFLYNN ONLINE"
Write-Host "=================================" -ForegroundColor Cyan

Write-Host ""