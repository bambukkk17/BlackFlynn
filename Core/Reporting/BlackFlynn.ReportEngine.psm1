# ==========================================
# BLACKFLYNN REPORT ENGINE V1
# ==========================================


function New-BFReport {

param(

    [Parameter(Mandatory=$true)]
    [string]$Target,

    [Parameter(Mandatory=$true)]
    [Array]$Findings,

    [Parameter(Mandatory=$true)]
    [Array]$Risk

)



Write-Host ""
Write-Host "================================="
Write-Host " BLACKFLYNN REPORT ENGINE V1"
Write-Host "================================="



$reportPath = ".\Reports"



if(!(Test-Path $reportPath))
{
    New-Item $reportPath -ItemType Directory -Force | Out-Null
}



$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"



$jsonFile =
"$reportPath\BlackFlynn-$Target-$timestamp.json"



$htmlFile =
"$reportPath\BlackFlynn-$Target-$timestamp.html"



#
# Executive Summary
#

$critical =
($Risk | Where-Object {$_.Priority -eq "Critical"}).Count


$high =
($Risk | Where-Object {$_.Priority -eq "High"}).Count



$report = [PSCustomObject]@{


Framework="BlackFlynn"

Version="1.0"

Generated=(Get-Date)

Target=$Target


Summary=[PSCustomObject]@{

TotalFindings=$Findings.Count

Critical=$critical

High=$high

}


Findings=$Findings


Risk=$Risk



}



#
# JSON Export
#

$report |
ConvertTo-Json -Depth 10 |
Out-File $jsonFile



#
# HTML Export
#

$html = @"

<html>

<head>

<title>
BlackFlynn Security Assessment
</title>


<style>

body {
font-family: Arial;
margin:40px;
}


table {
border-collapse:collapse;
width:100%;
}


td,th {
border:1px solid black;
padding:8px;
}


</style>


</head>


<body>


<h1>
BlackFlynn Security Assessment
</h1>


<h2>
Target:
$Target
</h2>


<h3>
Executive Summary
</h3>


<p>
Total Findings:
$($Findings.Count)
</p>


<p>
Critical:
$critical
</p>


<p>
High:
$high
</p>



<h3>
Findings
</h3>


<table>

<tr>

<th>
Finding
</th>

<th>
Severity
</th>

<th>
Port
</th>

<th>
Recommendation
</th>


</tr>


"@



foreach($item in $Risk)
{

$html += "

<tr>

<td>$($item.Finding)</td>

<td>$($item.Priority)</td>

<td>$($item.Port)</td>

<td>$($item.Recommendation)</td>

</tr>

"

}



$html += "

</table>

</body>

</html>
"



$html |
Out-File $htmlFile



Write-Host ""
Write-Host "Report Generated"

Write-Host $jsonFile

Write-Host $htmlFile



return $report


}



Export-ModuleMember -Function New-BFReport