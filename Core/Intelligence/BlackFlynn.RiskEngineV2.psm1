# ==========================================
# BLACKFLYNN RISK ENGINE V2
# ==========================================


function Invoke-BFRiskAnalysis {

param(

    [Parameter(Mandatory=$true)]
    [Array]$Findings

)



Write-Host ""
Write-Host "================================="
Write-Host " BLACKFLYNN RISK ENGINE V2"
Write-Host "================================="



$RiskResults=@()



foreach($finding in $Findings)
{


    switch($finding.Severity)
    {

        "Critical"
        {
            $baseScore=95
        }


        "High"
        {
            $baseScore=80
        }


        "Medium"
        {
            $baseScore=60
        }


        "Low"
        {
            $baseScore=30
        }


        default
        {
            $baseScore=10
        }

    }



    #
    # Exposure multiplier
    #

    if($finding.Port -in @(445,3389,22,23))
    {
        $baseScore += 10
    }



    if($baseScore -gt 100)
    {
        $baseScore=100
    }



    if($baseScore -ge 90)
    {
        $priority="Critical"
    }
    elseif($baseScore -ge 75)
    {
        $priority="High"
    }
    elseif($baseScore -ge 50)
    {
        $priority="Medium"
    }
    else
    {
        $priority="Low"
    }



    $RiskResults += [PSCustomObject]@{


Finding=$finding.Finding

Severity=$finding.Severity

CVSS=$finding.CVSS

RiskScore=$baseScore

Priority=$priority

Port=$finding.Port

Recommendation=$finding.Recommendation

Engine="BlackFlynn Risk Engine"


}



}



Write-Host ""
Write-Host "Risk Objects:"
Write-Host $RiskResults.Count



return $RiskResults


}



Export-ModuleMember -Function Invoke-BFRiskAnalysis