# ==========================================
# BLACKFLYNN DECISION ENGINE V3
# ==========================================


function Invoke-BFAutonomousDecision {


param(

[Parameter(Mandatory=$true)]
[object]$Risk,

[Parameter(Mandatory=$true)]
[object]$Threats

)



Write-Host ""
Write-Host "================================="
Write-Host " BLACKFLYNN DECISION ENGINE V3"
Write-Host "================================="



$decisions=@()



foreach($riskItem in $Risk)
{


$priority="LOW"

$action="Monitor"



$matchingThreat =
$Threats.Threats |
Where-Object {
$_.Port -eq $riskItem.Port
}



if($riskItem.Severity -eq "High")
{

$priority="P1"

$action="Immediate Remediation"

}


elseif($riskItem.Severity -eq "Medium")
{

$priority="P2"

$action="Schedule Remediation"

}


if($matchingThreat.Priority -eq "High")
{

$priority="P1"

$action="Emergency Review"

}



$decisions += [PSCustomObject]@{


Asset=$riskItem.Asset

Port=$riskItem.Port

Finding=$riskItem.Finding

Severity=$riskItem.Severity

Threat=$matchingThreat.Threat

Priority=$priority

Decision=$action


}



}



$result=[PSCustomObject]@{


Generated=(Get-Date)

DecisionCount=$decisions.Count

Decisions=$decisions


}



Write-Host ""
Write-Host "Decisions Created:"
Write-Host $decisions.Count



return $result



}



function Export-BFDecisionReport {


param(

[Parameter(Mandatory=$true)]
[object]$Decision

)



$folder=".\Reports"



if(!(Test-Path $folder))
{
New-Item $folder -ItemType Directory | Out-Null
}



$file="$folder\DecisionReport-$((Get-Date).ToString('yyyyMMdd-HHmm')).json"



$Decision |
ConvertTo-Json -Depth 20 |
Set-Content $file



Write-Host ""
Write-Host "Decision Report:"
Write-Host $file



return $file


}



Export-ModuleMember `
-Function Invoke-BFAutonomousDecision,Export-BFDecisionReport