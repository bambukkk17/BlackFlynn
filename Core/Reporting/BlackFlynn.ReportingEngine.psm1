# ==========================================================
# BLACK FLYNN SECURITY GRID
# Reporting Engine
# Version 3.0.0
# ==========================================================


$Script:BFReportingVersion = "3.0.0"



# ==========================================================
# INITIALIZE
# ==========================================================

function Initialize-BFReporting {

    param(
        [string]$BaseDirectory = "."
    )


    $ReportDirectory = Join-Path `
    $BaseDirectory `
    "Reports"


    if(!(Test-Path $ReportDirectory)){

        New-Item `
        -ItemType Directory `
        -Path $ReportDirectory |
        Out-Null

    }


    return $ReportDirectory

}





# ==========================================================
# CREATE ASSESSMENT OBJECT
# ==========================================================

function New-BFAssessmentReport {


param(

[string]$Target,

[string]$AssessmentMode = "Full",

[array]$Findings = @(),

[array]$ScannerResults = @()

)



$CriticalCount =
($Findings | Where-Object {
$_.Severity -eq "Critical"
}).Count


$HighCount =
($Findings | Where-Object {
$_.Severity -eq "High"
}).Count


$MediumCount =
($Findings | Where-Object {
$_.Severity -eq "Medium"
}).Count


$LowCount =
($Findings | Where-Object {
$_.Severity -eq "Low"
}).Count




$Report = [PSCustomObject]@{


Framework =
"BLACK FLYNN SECURITY GRID"



EngineVersion =
$Script:BFReportingVersion



Created =
(Get-Date)



Assessment =
[PSCustomObject]@{

Target =
$Target


Mode =
$AssessmentMode


Status =
"Completed"

}




Risk =
[PSCustomObject]@{


Critical =
$CriticalCount


High =
$HighCount


Medium =
$MediumCount


Low =
$LowCount



Total =
$Findings.Count


}




Scanners =
$ScannerResults



Findings =
$Findings



}



return $Report


}





# ==========================================================
# RISK CALCULATION
# ==========================================================

function Get-BFRiskScore {


param(

$Report

)



$Score = 0



$Score += ($Report.Risk.Critical * 10)

$Score += ($Report.Risk.High * 7)

$Score += ($Report.Risk.Medium * 4)

$Score += ($Report.Risk.Low * 1)



$Level = "LOW"



if($Score -ge 50){

$Level="CRITICAL"

}
elseif($Score -ge 25){

$Level="HIGH"

}
elseif($Score -ge 10){

$Level="MEDIUM"

}



return [PSCustomObject]@{

Score=$Score

Level=$Level

}



}





# ==========================================================
# JSON EXPORT
# ==========================================================

function Export-BFJsonReport {


param(

[Parameter(Mandatory)]
$Report,


[string]$OutputDirectory=".\Reports"

)



if(!(Test-Path $OutputDirectory)){

New-Item `
-ItemType Directory `
-Path $OutputDirectory |
Out-Null

}



$File = Join-Path `
$OutputDirectory `
("BlackFlynn_{0}.json" -f
(Get-Date -Format "yyyyMMdd_HHmmss"))



$Report |
ConvertTo-Json -Depth 30 |
Out-File `
$File `
-Encoding UTF8



return $File


}





# ==========================================================
# HTML REPORT
# ==========================================================

function Export-BFHtmlReport {


param(

[Parameter(Mandatory)]
$Report,


[string]$OutputDirectory=".\Reports"

)



if(!(Test-Path $OutputDirectory)){

New-Item `
-ItemType Directory `
-Path $OutputDirectory |
Out-Null

}



$Risk =
Get-BFRiskScore $Report



$Rows = ""



foreach($Finding in $Report.Findings){


$Rows += @"

<tr>

<td>$($Finding.Name)</td>

<td>$($Finding.Severity)</td>

<td>$($Finding.Description)</td>

</tr>

"@

}




$HTML = @"

<html>

<head>

<title>
BLACK FLYNN SECURITY GRID REPORT
</title>


<style>

body {

font-family: Arial;

background:#101010;

color:white;

padding:30px;

}


table {

width:100%;

border-collapse:collapse;

}


td,th {

border:1px solid grey;

padding:10px;

}


</style>


</head>


<body>


<h1>
BLACK FLYNN SECURITY GRID
</h1>


<h2>
Security Assessment Report
</h2>



<p>
Target:
$($Report.Assessment.Target)
</p>


<p>
Risk:
$($Risk.Level)
</p>


<p>
Score:
$($Risk.Score)
</p>



<h2>
Findings
</h2>


<table>


<tr>

<th>Name</th>

<th>Severity</th>

<th>Description</th>

</tr>


$Rows


</table>


</body>


</html>

"@




$File = Join-Path `
$OutputDirectory `
("BlackFlynn_{0}.html" -f
(Get-Date -Format "yyyyMMdd_HHmmss"))



$HTML |
Out-File `
$File `
-Encoding UTF8



return $File


}





# ==========================================================
# EVIDENCE IMPORT
# ==========================================================

function Import-BFEvidence {


param(

[string]$EvidencePath

)



if(!(Test-Path $EvidencePath)){

throw "Evidence directory not found"

}



$Evidence = Get-ChildItem `
$EvidencePath `
-Recurse



return $Evidence


}





# ==========================================================
# EXECUTIVE SUMMARY
# ==========================================================

function Get-BFExecutiveSummary {


param(

$Report

)



$Risk =
Get-BFRiskScore $Report



return [PSCustomObject]@{


Target =
$Report.Assessment.Target


Risk =
$Risk.Level


Score =
$Risk.Score


Findings =
$Report.Findings.Count


Recommendation =
"Review vulnerabilities and perform remediation."


}


}





# ==========================================================
# DASHBOARD
# ==========================================================

function New-BFDashboardReport {


param(

$Report

)



return [PSCustomObject]@{


Framework =
"BLACK FLYNN SECURITY GRID"



Target =
$Report.Assessment.Target



Risk =
(Get-BFRiskScore $Report).Level



Statistics =
$Report.Risk



Generated =
$Report.Created



}



}





# ==========================================================
# EXPORT
# ==========================================================

Export-ModuleMember -Function @(
"Initialize-BFReporting",
"New-BFAssessmentReport",
"Get-BFRiskScore",
"Export-BFJsonReport",
"Export-BFHtmlReport",
"Import-BFEvidence",
"Get-BFExecutiveSummary",
"New-BFDashboardReport"
)