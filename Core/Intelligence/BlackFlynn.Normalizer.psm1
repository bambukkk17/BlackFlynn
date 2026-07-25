function Invoke-BFNormalization {

    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [object]$Assessment
    )

    Write-Host ""
    Write-Host "=================================" -ForegroundColor Cyan
    Write-Host " BLACKFLYNN NORMALIZATION ENGINE" -ForegroundColor Cyan
    Write-Host "=================================" -ForegroundColor Cyan
    Write-Host ""

    #
    # NORMALIZE EVIDENCE
    #

    $uniqueEvidence = $Assessment.Evidence |
        Sort-Object Category, Item, Value -Unique


    #
    # NORMALIZE FINDINGS
    #

    $uniqueFindings = $Assessment.Findings |
        Group-Object Finding |
        ForEach-Object {

            $_.Group |
            Select-Object -First 1

        }


    #
    # NORMALIZE REMEDIATION
    #

    $uniqueRemediation = $Assessment.Remediation |
        Group-Object Finding |
        ForEach-Object {

            $_.Group |
            Select-Object -First 1

        }


    #
    # CREATE CLEAN RESULT OBJECT
    #

    $NormalizedAssessment = [PSCustomObject]@{

        Target = $Assessment.Target

        Date = $Assessment.Date

        Evidence = $uniqueEvidence

        EvidenceCount = $uniqueEvidence.Count

        Findings = $uniqueFindings

        FindingsCount = $uniqueFindings.Count

        RiskScore = $Assessment.RiskScore

        Severity = $Assessment.Severity

        Remediation = $uniqueRemediation

    }


    Write-Host "Original Evidence : $($Assessment.EvidenceCount)"
    Write-Host "Clean Evidence    : $($NormalizedAssessment.EvidenceCount)"

    Write-Host ""

    Write-Host "Original Findings : $($Assessment.FindingsCount)"
    Write-Host "Clean Findings    : $($NormalizedAssessment.FindingsCount)"

    Write-Host ""

    Write-Host "================================="
    Write-Host " NORMALIZATION COMPLETE"
    Write-Host "================================="


    return $NormalizedAssessment
}


Export-ModuleMember -Function Invoke-BFNormalization