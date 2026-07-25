function New-BFHTMLReport {

    [CmdletBinding()]

    param(
        [Parameter(Mandatory = $true)]
        [object]$Assessment
    )


    $ReportFolder = ".\Reports"


    if (!(Test-Path $ReportFolder)) {

        New-Item -ItemType Directory -Path $ReportFolder | Out-Null

    }


    $TimeStamp = Get-Date -Format "yyyyMMdd-HHmmss"

    $ReportFile = "$ReportFolder\BlackFlynn-Security-Report-$TimeStamp.html"



    #
    # Findings Section
    #

    $FindingRows = ""

    foreach ($finding in $Assessment.Findings) {

        $FindingRows += @"

<tr>

<td>$($finding.Finding)</td>

<td>$($finding.Severity)</td>

<td>$($finding.Risk)</td>

<td>$($finding.MITRE)</td>

<td>$($finding.Evidence)</td>

<td>$($finding.Recommendation)</td>

</tr>

"@

    }



    #
    # Evidence Section
    #

    $EvidenceRows = ""

    foreach ($item in $Assessment.Evidence) {

        $EvidenceRows += @"

<tr>

<td>$($item.Category)</td>

<td>$($item.Item)</td>

<td>$($item.Value)</td>

<td>$($item.Risk)</td>

</tr>

"@

    }



    #
    # HTML Report
    #

    $HTML = @"

<!DOCTYPE html>

<html>

<head>

<title>
BlackFlynn Security Assessment
</title>


<style>

body {

font-family: Arial, sans-serif;

background:#f3f4f6;

margin:40px;

}


.container {

background:white;

padding:25px;

border-radius:10px;

margin-bottom:25px;

}


h1 {

color:#111827;

}


.score {

font-size:32px;

font-weight:bold;

}


table {

width:100%;

border-collapse:collapse;

}


th {

background:#111827;

color:white;

padding:10px;

}


td {

padding:8px;

border-bottom:1px solid #ddd;

}


</style>


</head>


<body>


<div class="container">

<h1>
BLACKFLYNN SECURITY ASSESSMENT
</h1>


<p>
Target:
$($Assessment.Target)
</p>


<p>
Date:
$($Assessment.Date)
</p>


<div class="score">

Risk Score:
$($Assessment.RiskScore)

</div>


<p>

Severity:
$($Assessment.Severity)

</p>


</div>



<div class="container">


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
Risk
</th>

<th>
MITRE
</th>

<th>
Evidence
</th>

<th>
Recommendation
</th>

</tr>


$FindingRows


</table>


</div>




<div class="container">


<h2>
Collected Evidence
</h2>


<table>


<tr>

<th>
Category
</th>

<th>
Item
</th>

<th>
Value
</th>

<th>
Risk
</th>

</tr>


$EvidenceRows


</table>


</div>



</body>


</html>

"@



    $HTML | Out-File $ReportFile -Encoding UTF8



    Write-Host ""
    Write-Host "================================="
    Write-Host " BLACKFLYNN REPORT GENERATED"
    Write-Host "================================="
    Write-Host ""

    Write-Host "Report:"
    Write-Host $ReportFile



    return $ReportFile

}



Export-ModuleMember -Function New-BFHTMLReport