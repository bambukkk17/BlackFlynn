# ==========================================
# BLACKFLYNN ENTERPRISE ASSESSMENT REPORT V1
# ==========================================


function New-BFEnterpriseReport {


param(

    [Parameter(Mandatory=$true)]
    [string]$Target,


    [Parameter(Mandatory=$true)]
    [Array]$Findings,


    [Parameter(Mandatory=$true)]
    [Array]$Risk,


    [Parameter(Mandatory=$true)]
    [Array]$Remediation,


    [Parameter(Mandatory=$false)]
    [Array]$Evidence


)



Write-Host ""
Write-Host "================================="
Write-Host " BLACKFLYNN ENTERPRISE REPORT"
Write-Host "================================="



$reportPath=".\\Reports"



if(!(Test-Path $reportPath))
{
New-Item $reportPath -ItemType Directory | Out-Null
}



$timestamp=Get-Date -Format "yyyyMMdd-HHmm"



$file="$reportPath\Assessment-$Target-$timestamp.json"



$report=[PSCustomObject]@{


Assessment="BlackFlynn Security Assessment"

Generated=(Get-Date)

Target=$Target


ExecutiveSummary=[PSCustomObject]@{

TotalFindings=$Findings.Count

HighRisk=
($Risk | Where-Object {$_.Priority -eq "High"}).Count

MediumRisk=
($Risk | Where-Object {$_.Priority -eq "Medium"}).Count

}


Findings=$Findings


RiskAnalysis=$Risk


RemediationPlan=$Remediation


Evidence=$Evidence



}



$report |
ConvertTo-Json -Depth 15 |
Set-Content $file



Write-Host ""
Write-Host "Report Created:"
Write-Host $file



return $report



}



Export-ModuleMember -Function New-BFEnterpriseReport