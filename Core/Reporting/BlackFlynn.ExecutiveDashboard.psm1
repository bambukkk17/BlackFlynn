function New-BFExecutiveDashboard {

param(
    [Parameter(Mandatory=$true)]
    $EnterpriseReport
)


$Time = Get-Date -Format "yyyyMMdd-HHmmss"

$ReportFolder = ".\Reports"


if(!(Test-Path $ReportFolder))
{
    New-Item -ItemType Directory -Path $ReportFolder | Out-Null
}


$Path = "$ReportFolder\BlackFlynn-Executive-Dashboard-$Time.html"



$Critical = ($EnterpriseReport.Findings | Where-Object {$_.Severity -eq "Critical"}).Count

$High = ($EnterpriseReport.Findings | Where-Object {$_.Severity -eq "High"}).Count

$Medium = ($EnterpriseReport.Findings | Where-Object {$_.Severity -eq "Medium"}).Count

$Low = ($EnterpriseReport.Findings | Where-Object {$_.Severity -eq "Low"}).Count



$FindingRows = ""


foreach($Finding in $EnterpriseReport.Findings)
{

$FindingRows += "

<tr>

<td>
$($Finding.Finding)
</td>

<td>
$($Finding.Severity)
</td>

<td>
$($Finding.MITRE)
</td>

<td>
$($Finding.Recommendation)
</td>

</tr>

"

}




$ComplianceRows = ""


foreach($Check in $EnterpriseReport.ComplianceChecks)
{

$ComplianceRows += "

<tr>

<td>
$($Check.Category)
</td>

<td>
$($Check.Check)
</td>

<td>
$($Check.Status)
</td>


</tr>

"

}




$HTML = @"

<html>

<head>

<title>
BlackFlynn Executive Dashboard
</title>


<style>

body {

font-family: Arial;
background:#f4f4f4;
padding:40px;

}


.card {

background:white;
padding:20px;
margin-bottom:20px;
border-radius:10px;

}


table {

width:100%;
border-collapse:collapse;

}


td,th {

border:1px solid #ccc;
padding:10px;

}


.score {

font-size:40px;
font-weight:bold;

}


</style>


</head>


<body>


<h1>
BLACKFLYNN SECURITY EXECUTIVE DASHBOARD
</h1>



<div class="card">


<h2>
Security Posture
</h2>


<div class="score">

$($EnterpriseReport.RiskScore)/100

</div>


<p>

Severity:
$($EnterpriseReport.Severity)

</p>


<p>

Compliance:
$($EnterpriseReport.ComplianceScore)%

</p>


</div>



<div class="card">


<h2>
Finding Summary
</h2>


<p>
Critical:
$Critical
</p>


<p>
High:
$High
</p>


<p>
Medium:
$Medium
</p>


<p>
Low:
$Low
</p>


</div>




<div class="card">


<h2>
Security Findings
</h2>


<table>


<tr>

<th>
Finding
</th>

<th>
Severity
</th>

<th>
MITRE
</th>

<th>
Recommendation
</th>

</tr>


$FindingRows


</table>


</div>




<div class="card">


<h2>
Compliance Overview
</h2>


<table>


<tr>

<th>
Category
</th>

<th>
Check
</th>

<th>
Status
</th>

</tr>


$ComplianceRows


</table>


</div>



<footer>

Generated:
$(Get-Date)

</footer>


</body>

</html>

"@



$HTML | Out-File $Path -Encoding UTF8



Write-Host ""

Write-Host "================================="

Write-Host " BLACKFLYNN EXECUTIVE DASHBOARD "

Write-Host "================================="

Write-Host ""

Write-Host "Report:"
Write-Host $Path



return $Path


}


Export-ModuleMember -Function New-BFExecutiveDashboard