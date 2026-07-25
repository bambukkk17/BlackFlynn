# ==========================================================
# BLACK FLYNN SECURITY GRID
# Evidence Collection Engine
# Version 1.1.0
# ==========================================================


$Script:BFEvidenceVersion = "1.1.0"



# ==========================================================
# CREATE EVIDENCE DIRECTORY
# ==========================================================

function New-BFEvidenceDirectory {


param(

    [string]$BasePath = ".\Evidence"

)



if (!(Test-Path $BasePath)) {

    New-Item `
    -ItemType Directory `
    -Path $BasePath `
    | Out-Null

}



$Session =
Get-Date -Format "yyyyMMdd_HHmmss"



$SessionPath =
Join-Path `
$BasePath `
$Session



New-Item `
-ItemType Directory `
-Path $SessionPath `
-Force `
| Out-Null



return $SessionPath


}







# ==========================================================
# SAVE TOOL RESULT
# ==========================================================

function Save-BFEvidence {


param(

    [Parameter(Mandatory)]
    $ExecutionResult,


    [Parameter(Mandatory)]
    [string]$EvidencePath

)



if (!(Test-Path $EvidencePath)) {

    New-Item `
    -ItemType Directory `
    -Path $EvidencePath `
    -Force `
    | Out-Null

}





$ToolName =
$ExecutionResult.Tool



if ([string]::IsNullOrWhiteSpace($ToolName)) {

    $ToolName = "UnknownTool"

}





$FileName =
"$ToolName.json"



$OutputPath =
Join-Path `
$EvidencePath `
$FileName






# Clean output objects

$CleanOutput = @()

foreach ($Line in $ExecutionResult.Output) {


    $CleanOutput +=
    [string]$Line


}






$CleanErrors = @()

foreach ($ErrorLine in $ExecutionResult.Errors) {


    $CleanErrors +=
    [string]$ErrorLine


}







$EvidenceObject =
[PSCustomObject]@{


    Framework =
    "BLACK FLYNN SECURITY GRID"



    Version =
    $Script:BFEvidenceVersion



    Tool =
    $ExecutionResult.Tool



    Target =
    $ExecutionResult.Target



    Status =
    $ExecutionResult.Status



    Started =
    $ExecutionResult.Started



    Ended =
    $ExecutionResult.Ended



    Duration =
    $ExecutionResult.Duration



    Output =
    $CleanOutput



    Errors =
    $CleanErrors



    Collected =
    Get-Date


}







$EvidenceObject |

ConvertTo-Json `
-Depth 5 |

Out-File `
$OutputPath `
-Encoding UTF8






Write-Host "[EVIDENCE SAVED] $OutputPath"



return $OutputPath


}







# ==========================================================
# CREATE MANIFEST
# ==========================================================

function New-BFEvidenceManifest {


param(

    [Parameter(Mandatory)]
    [string]$EvidencePath,


    [Parameter(Mandatory)]
    [array]$Results

)



$ToolList = @()



foreach ($Result in $Results) {


    $ToolList +=
    [string]$Result.Tool


}






$Manifest =
[PSCustomObject]@{


    Framework =
    "BLACK FLYNN SECURITY GRID"



    Version =
    $Script:BFEvidenceVersion



    Created =
    Get-Date



    ToolCount =
    $ToolList.Count



    Tools =
    $ToolList


}







$ManifestPath =
Join-Path `
$EvidencePath `
"manifest.json"







$Manifest |

ConvertTo-Json `
-Depth 5 |

Out-File `
$ManifestPath `
-Encoding UTF8






Write-Host "[MANIFEST CREATED] $ManifestPath"



return $ManifestPath


}







Export-ModuleMember -Function @(

    "New-BFEvidenceDirectory",

    "Save-BFEvidence",

    "New-BFEvidenceManifest"

)