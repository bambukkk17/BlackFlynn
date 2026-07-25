function Add-BFScanHistory {

param(
    [Parameter(Mandatory=$true)]
    $EnterpriseReport
)


$HistoryFolder = ".\History"

$HistoryFile = "$HistoryFolder\ScanHistory.json"



if(!(Test-Path $HistoryFolder))
{
    New-Item -ItemType Directory -Path $HistoryFolder | Out-Null
}



$Record = [PSCustomObject]@{

Date = Get-Date

Target = $EnterpriseReport.Target

RiskScore = $EnterpriseReport.RiskScore

Severity = $EnterpriseReport.Severity

ComplianceScore = $EnterpriseReport.ComplianceScore

Findings = $EnterpriseReport.Findings.Count

}



if(Test-Path $HistoryFile)
{

$History = Get-Content $HistoryFile | ConvertFrom-Json

}

else

{

$History = @()

}



$History += $Record



$History | ConvertTo-Json -Depth 5 | Out-File $HistoryFile -Encoding UTF8



Write-Host ""

Write-Host "================================="

Write-Host " BLACKFLYNN HISTORY UPDATED "

Write-Host "================================="

Write-Host ""

Write-Host "Total Scans:"
Write-Host $History.Count



return $Record


}





function Get-BFScanHistory {


$HistoryFile = ".\History\ScanHistory.json"



if(Test-Path $HistoryFile)
{

return Get-Content $HistoryFile | ConvertFrom-Json

}


else

{

Write-Host "No scan history found"

}



}



Export-ModuleMember -Function Add-BFScanHistory,Get-BFScanHistory