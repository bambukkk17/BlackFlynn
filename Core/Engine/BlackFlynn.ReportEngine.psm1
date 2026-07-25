# ==========================================================
# BLACK FLYNN SECURITY GRID
# Report Generation Engine
# Version 1.3.0
# ==========================================================


$Script:BFReportVersion = "1.3.0"



function New-BFReportDirectory {

param(
    [string]$BasePath = ".\Reports"
)


if (!(Test-Path $BasePath)) {

    New-Item `
    -ItemType Directory `
    -Path $BasePath `
    | Out-Null

}


$Folder =
Get-Date -Format "yyyyMMdd_HHmmss"


$Path =
Join-Path $BasePath $Folder


New-Item `
-ItemType Directory `
-Path $Path `
-Force `
| Out-Null


return $Path

}





function New-BFJsonReport {


param(

    [Parameter(Mandatory)]
    $Assessment,

    [Parameter(Mandatory)]
    [string]$ReportPath

)


$Clean = @()


foreach($Item in $Assessment){


    $Clean += [PSCustomObject]@{

        Tool =
        [string]$Item.Tool


        Category =
        [string]$Item.Category


        Status =
        [string]$Item.Execution.Status


        Target =
        [string]$Item.Execution.Target


        Duration =
        [string]$Item.Execution.Duration


        Evidence =
        [string]$Item.Evidence

    }


}



$Report = [PSCustomObject]@{

    Framework =
    "BLACK FLYNN SECURITY GRID"


    Version =
    $Script:BFReportVersion


    Generated =
    Get-Date


    Tools =
    $Clean.Count


    Results =
    $Clean

}



$File =
Join-Path $ReportPath "Assessment.json"


$Report |

ConvertTo-Json -Depth 5 |

Set-Content `
-Path $File `
-Encoding UTF8


Write-Host "[JSON CREATED] $File"


return $File

}





function New-BFHtmlReport {


param(

    [Parameter(Mandatory)]
    $Assessment,

    [Parameter(Mandatory)]
    [string]$ReportPath

)



$Rows = ""


foreach($Item in $Assessment){


$Rows += "

<tr>
<td>$($Item.Tool)</td>
<td>$($Item.Category)</td>
<td>$($Item.Execution.Status)</td>
<td>$($Item.Execution.Target)</td>
</tr>

"


}



$HTML = @"

<html>

<head>

<title>BLACK FLYNN Report</title>

</head>


<body>

<h1>BLACK FLYNN SECURITY GRID</h1>

<table border='1'>

<tr>
<th>Tool</th>
<th>Category</th>
<th>Status</th>
<th>Target</th>
</tr>

$Rows

</table>

</body>

</html>

"@



$File =
Join-Path $ReportPath "Report.html"


$HTML |

Set-Content `
-Path $File `
-Encoding UTF8


Write-Host "[HTML CREATED] $File"


return $File

}





function Invoke-BFReportGeneration {


param(

    [Parameter(Mandatory)]
    $Assessment

)


$Path =
New-BFReportDirectory



$Json =
New-BFJsonReport `
-Assessment $Assessment `
-ReportPath $Path



$Html =
New-BFHtmlReport `
-Assessment $Assessment `
-ReportPath $Path



return [PSCustomObject]@{

    Directory =
    $Path


    JSON =
    $Json


    HTML =
    $Html

}

}





Export-ModuleMember -Function @(

"New-BFReportDirectory",
"New-BFJsonReport",
"New-BFHtmlReport",
"Invoke-BFReportGeneration"

)