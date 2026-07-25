# ==========================================
# BLACKFLYNN ENTERPRISE REPORTING ENGINE
# ==========================================


function New-BFEnterpriseReport {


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



$Path = "$ReportFolder\BlackFlynn-Enterprise-Report-$Time.html"



$FindingsHTML = ""

foreach($Finding in $EnterpriseReport.Findings)
{

$FindingsHTML += @"

<tr>
<td>$($Finding.Finding)</td>
<td>$($Finding.Severity)</td>
<td>$($Finding.MITRE)</td>
<td>$($Finding.Recommendation)</td>
</tr>

"@

}




$ComplianceHTML = ""

foreach($Check in $EnterpriseReport.ComplianceChecks)
{

$ComplianceHTML += @"

<tr>
<td>$($Check.Category)</td>
<td>$($Check.Check)</td>
<td>$($Check.Status)</td>
<td>$($Check.Risk)</td>
</tr>

"@

}




$RemediationHTML = ""

foreach($Item in $EnterpriseReport.Remediation)
{

$RemediationHTML += @"

<tr>
<td>$($Item.Finding)</td>
<td>$($Item.Priority)</td>
<td>$($Item.Action)</td>
</tr>

"@

}




$HTML = @"

<html>

<head>

<title>
BlackFlynn Enterprise Security Report
</title>


<style>

body {

font-family: Arial;
margin:40px;

}


h1 {

color:#222;

}


.card {

border:1px solid #ccc;
padding:20px;
margin-bottom:20px;

}


table {

width:100%;
border-collapse:collapse;

}


td,th {

border:1px solid #ddd;
padding:8px;

}


</style>

</head>


<body>


<h1>
BLACKFLYNN ENTERPRISE SECURITY REPORT
</h1>



<div class="card">

<h2>
Executive Summary
</h2>

<p>
Target:
$($EnterpriseReport.Target)
</p>


<p>
Generated:
$($EnterpriseReport.Generated)
</p>


<p>
Risk Score:
$($EnterpriseReport.RiskScore)
</p>


<p>
Severity:
$($EnterpriseReport.Severity)
</p>


<p>
Compliance Score:
$($EnterpriseReport.ComplianceScore)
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


$FindingsHTML


</table>

</div>




<div class="card">

<h2>
Compliance Results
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

<th>
Risk
</th>

</tr>


$ComplianceHTML


</table>


</div>




<div class="card">

<h2>
Remediation Plan
</h2>


<table>


<tr>

<th>
Finding
</th>

<th>
Priority
</th>

<th>
Action
</th>

</tr>


$RemediationHTML


</table>


</div>



</body>

</html>

"@



$HTML | Out-File $Path -Encoding UTF8



Write-Host ""

Write-Host "================================="

Write-Host " BLACKFLYNN ENTERPRISE REPORT CREATED"

Write-Host "================================="

Write-Host ""

Write-Host "Report:"

Write-Host $Path



return $Path


}



Export-ModuleMember -Function New-BFEnterpriseReport