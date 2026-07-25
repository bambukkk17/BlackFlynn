# ==========================================================
# BLACK FLYNN SECURITY GRID
# API Bridge Engine
# Version 1.0.0
# ==========================================================


$Script:BFAPIVersion = "1.0.0"



# ==========================================================
# GET LATEST REPORT
# ==========================================================

function Get-BFLatestReport {


param(

    [string]$ReportPath = ".\Reports"

)



if (!(Test-Path $ReportPath)) {


    return $null


}



$Latest =
Get-ChildItem `
-Path $ReportPath `
-Directory |
Sort-Object `
LastWriteTime `
-Descending |
Select-Object -First 1






if (!$Latest) {


    return $null


}






return $Latest.FullName



}







# ==========================================================
# LOAD ASSESSMENT JSON
# ==========================================================

function Get-BFAssessmentData {


param(

    [string]$Path

)



if (!(Test-Path $Path)) {


    return $null


}




$File =
Join-Path `
$Path `
"Assessment.json"





if (!(Test-Path $File)) {


    return $null


}






return Get-Content `
$File `
-Raw |
ConvertFrom-Json



}







# ==========================================================
# API STATUS OBJECT
# ==========================================================

function Get-BFAPIStatus {



return [PSCustomObject]@{


    Framework =
    "BLACK FLYNN SECURITY GRID"



    Version =
    $Script:BFAPIVersion



    Status =
    "Online"



    Timestamp =
    Get-Date



}



}







# ==========================================================
# BUILD DASHBOARD DATA
# ==========================================================

function Get-BFDashboardData {



$Latest =
Get-BFLatestReport



if (!$Latest) {


    return [PSCustomObject]@{


        Status =
        "No Reports Available"


    }


}






$Assessment =
Get-BFAssessmentData `
-Path $Latest





return [PSCustomObject]@{


    Framework =
    "BLACK FLYNN SECURITY GRID"



    Version =
    $Script:BFAPIVersion



    Report =
    $Latest



    Assessment =
    $Assessment



    Generated =
    Get-Date



}



}







# ==========================================================
# EXPORT JSON FOR API
# ==========================================================

function Export-BFAPIData {


param(

    [string]$Output =
    ".\API\data.json"

)



$Data =
Get-BFDashboardData





$Folder =
Split-Path `
$Output





if (!(Test-Path $Folder)) {


    New-Item `
    -ItemType Directory `
    -Path $Folder `
    -Force |
    Out-Null


}






$Data |

ConvertTo-Json `
-Depth 8 |

Set-Content `
-Path $Output `
-Encoding UTF8






Write-Host "[API DATA CREATED] $Output"



return $Output



}







Export-ModuleMember -Function @(

"Get-BFLatestReport",

"Get-BFAssessmentData",

"Get-BFAPIStatus",

"Get-BFDashboardData",

"Export-BFAPIData"

)