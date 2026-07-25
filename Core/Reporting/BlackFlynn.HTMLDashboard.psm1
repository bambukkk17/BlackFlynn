# ==========================================
# BLACKFLYNN HTML DASHBOARD V1
# ==========================================


function New-BFHTMLDashboard {


param(

[Parameter(Mandatory=$true)]
[object]$Report

)



Write-Host ""
Write-Host "================================="
Write-Host " BLACKFLYNN HTML DASHBOARD"
Write-Host "================================="



$folder=".\\Reports"


if(!(Test-Path $folder))
{
New-Item $folder -ItemType Directory | Out-Null
}



$file="$folder\BlackFlynn-Dashboard-$($Report.Target).html"



$findingsHtml = ""


foreach($finding in $Report.Findings)
{


$findingsHtml += @"

<tr>

<td>$($finding.Finding)</td>

<td>$($finding.Severity)</td>

<td>$($finding.Port)</td>

<td>$($finding.Confidence)%</td>

</tr>

"@

}



$remediationHtml=""


foreach($item in $Report.RemediationPlan)
{

foreach($action in $item.Actions)
{

$remediationHtml += "<li>$action</li>"

}

}



$html=@"

<html>

<head>

<title>BlackFlynn Security Assessment</title>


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

border:1px solid #ccc;

padding:8px;

}


h1 {

color:#222;

}


</style>


</head>


<body>


<h1>
BLACKFLYNN SECURITY ASSESSMENT
</h1>


<h2>Target</h2>

<p>$($Report.Target)</p>


<h2>Executive Summary</h2>


<p>
Total Findings:
$($Report.ExecutiveSummary.TotalFindings)
</p>


<p>
High Risk:
$($Report.ExecutiveSummary.HighRisk)
</p>


<p>
Medium Risk:
$($Report.ExecutiveSummary.MediumRisk)
</p>



<h2>Findings</h2>


<table>

<tr>

<th>Finding</th>

<th>Severity</th>

<th>Port</th>

<th>Confidence</th>

</tr>


$findingsHtml


</table>



<h2>Remediation Plan</h2>


<ul>

$remediationHtml

</ul>



<p>
Generated:
$(Get-Date)
</p>


</body>

</html>

"@



$html | Set-Content $file



Write-Host ""
Write-Host "Dashboard Created:"
Write-Host $file



return $file



}



Export-ModuleMember -Function New-BFHTMLDashboard