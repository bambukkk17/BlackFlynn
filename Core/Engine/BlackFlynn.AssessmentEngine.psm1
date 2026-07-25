# ==========================================================
# BLACK FLYNN SECURITY GRID
# Assessment Engine
# Version 1.0.1
# ==========================================================


$Script:BFAssessmentEngineVersion = "1.0.1"



# ==========================================================
# LOAD REPORTING ENGINE
# ==========================================================

function Import-BFReportingEngine {

    $ReportingModule = Join-Path `
        $PSScriptRoot `
        "..\Reporting\BlackFlynn.ReportingEngine.psm1"


    if (-not (Test-Path $ReportingModule)) {

        throw "Reporting Engine not found: $ReportingModule"

    }


    Import-Module $ReportingModule -Force

}





# ==========================================================
# CREATE ASSESSMENT CONTEXT
# ==========================================================

function New-BFAssessmentContext {

    param(

        [string]$Target,

        [string]$AssessmentMode

    )


    return [PSCustomObject]@{

        Framework = "BLACK FLYNN SECURITY GRID"

        Engine = "Assessment Engine"

        Version = $Script:BFAssessmentEngineVersion

        Target = $Target

        Mode = $AssessmentMode

        Started = Get-Date

        Status = "Initialized"

    }

}





# ==========================================================
# MAIN ASSESSMENT ENGINE
# ==========================================================

function Invoke-BFAssessment {


    [CmdletBinding()]

    param(

        [Parameter(Mandatory)]

        [string]$Target,


        [string]$AssessmentMode = "Full"

    )



    Write-Host ""
    Write-Host "=========================================="
    Write-Host " BLACK FLYNN SECURITY GRID"
    Write-Host " ASSESSMENT ENGINE"
    Write-Host "=========================================="
    Write-Host ""



    Write-Host "[+] Initializing Assessment Engine"



    Import-BFReportingEngine



    $Context = New-BFAssessmentContext `
        -Target $Target `
        -AssessmentMode $AssessmentMode



    Write-Host "[+] Target: $Target"

    Write-Host "[+] Mode: $AssessmentMode"



    # ======================================================
    # SCANNER PIPELINE PLACEHOLDER
    # Future connection:
    # Invoke-ScannerEngine
    # ======================================================


    Write-Host "[+] Preparing scanner pipeline"



    $ScannerResults = @(

        [PSCustomObject]@{

            Scanner = "AssessmentEngine"

            Status = "Completed"

            Target = $Target

        }

    )





    # ======================================================
    # FINDINGS COLLECTION
    # ======================================================


    $Findings = @(

        [PSCustomObject]@{

            Name = "Assessment Engine Online"

            Severity = "Low"

            Description = "BlackFlynn assessment workflow initialized successfully"

        }

    )





    Write-Host "[+] Building report"



    $Report = New-BFAssessmentReport `
        -Target $Target `
        -AssessmentMode $AssessmentMode `
        -Findings $Findings `
        -ScannerResults $ScannerResults





    Write-Host "[+] Exporting JSON"



    $JsonReport = Export-BFJsonReport `
        -Report $Report





    Write-Host "[+] Exporting HTML"



    $HtmlReport = Export-BFHtmlReport `
        -Report $Report





    $Summary = Get-BFExecutiveSummary `
        -Report $Report





    Write-Host ""
    Write-Host "=========================================="
    Write-Host " ASSESSMENT COMPLETE"
    Write-Host "=========================================="
    Write-Host ""




    return [PSCustomObject]@{


        Framework = "BLACK FLYNN SECURITY GRID"


        Target = $Target


        Status = "Completed"


        Risk = $Summary.Risk


        Findings = $Summary.Findings


        Reports = [PSCustomObject]@{

            JSON = $JsonReport

            HTML = $HtmlReport

        }


        Context = $Context


    }


}





# ==========================================================
# EXPORT MODULE FUNCTIONS
# ==========================================================


Export-ModuleMember -Function @(

    "Invoke-BFAssessment",

    "New-BFAssessmentContext"

)