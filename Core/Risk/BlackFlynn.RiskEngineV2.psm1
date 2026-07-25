# ==========================================
# BLACKFLYNN RISK ENGINE V2
# ==========================================


function Invoke-BFRiskCalculation {


param(

    [Parameter(Mandatory=$true)]
    [Array]$Findings

)



Write-Host ""
Write-Host "================================="
Write-Host " BLACKFLYNN RISK ENGINE V2"
Write-Host "================================="



$riskResults=@()



foreach($finding in $Findings)
{


switch($finding.Severity)
{


"Critical"
{
$base=95
}


"High"
{
$base=80
}


"Medium"
{
$base=50
}


"Low"
{
$base=25
}


default
{
$base=10
}


}



$confidence =
$finding.Confidence



$score =
[math]::Round(
($base * ($confidence / 100)),
0
)



if($score -ge 80)
{
$priority="High"
}
elseif($score -ge 50)
{
$priority="Medium"
}
else
{
$priority="Low"
}



$riskResults += [PSCustomObject]@{


Finding=$finding.Finding

Target=$finding.Target

RiskScore=$score

Priority=$priority

Severity=$finding.Severity

Confidence="$confidence%"

Recommendation=$finding.Recommendation


}



}



Write-Host ""
Write-Host "Risk Items:"
Write-Host $riskResults.Count



return $riskResults



}



Export-ModuleMember -Function Invoke-BFRiskCalculation