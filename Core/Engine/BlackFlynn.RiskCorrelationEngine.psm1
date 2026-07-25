# ==========================================================
# BLACK FLYNN SECURITY GRID
# Risk Correlation Engine
# Version 1.0.0
# ==========================================================


$Script:BFRiskVersion = "1.0.0"



# ==========================================================
# RISK RULE DATABASE
# ==========================================================

$Global:BFRiskRules = @(


    [PSCustomObject]@{

        Name =
        "SMB Exposure"

        Pattern =
        "SMB"

        Severity =
        "High"

        Score =
        8

        Category =
        "Network Security"

    }



    [PSCustomObject]@{

        Name =
        "Domain Controller Discovery"

        Pattern =
        "domain"

        Severity =
        "Medium"

        Score =
        6

        Category =
        "Active Directory"

    }



    [PSCustomObject]@{

        Name =
        "Vulnerability Detected"

        Pattern =
        "critical|high|vulnerability"

        Severity =
        "Critical"

        Score =
        10

        Category =
        "Vulnerability"

    }



)







# ==========================================================
# ANALYZE TOOL OUTPUT
# ==========================================================

function Invoke-BFRiskCorrelation {


param(

    [Parameter(Mandatory)]

    $Evidence

)



$Findings = @()



$Text =
(
    $Evidence.Output -join "`n"
).ToLower()






foreach ($Rule in $Global:BFRiskRules) {


    if ($Text -match $Rule.Pattern) {



        $Finding =
        [PSCustomObject]@{


            Tool =
            $Evidence.Tool


            Target =
            $Evidence.Target


            Finding =
            $Rule.Name


            Severity =
            $Rule.Severity


            RiskScore =
            $Rule.Score


            Category =
            $Rule.Category


            Evidence =
            "$($Evidence.Tool).json"


            Timestamp =
            Get-Date


        }



        $Findings += $Finding


    }


}





return $Findings


}







# ==========================================================
# ANALYZE MULTIPLE RESULTS
# ==========================================================

function Invoke-BFPortfolioRiskAnalysis {


param(

    [Parameter(Mandatory)]

    [array]$EvidenceFiles

)



$AllFindings = @()



foreach ($File in $EvidenceFiles) {


    if (Test-Path $File) {


        $Evidence =
        Get-Content $File -Raw |
        ConvertFrom-Json



        $Results =
        Invoke-BFRiskCorrelation `
        -Evidence $Evidence



        $AllFindings += $Results


    }


}





return $AllFindings


}







Export-ModuleMember -Function @(

"Invoke-BFRiskCorrelation",

"Invoke-BFPortfolioRiskAnalysis"

)