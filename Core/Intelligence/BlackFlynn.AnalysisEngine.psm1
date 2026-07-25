# ==========================================
# BlackFlynn Analysis Engine v1
# ==========================================


function Invoke-BFAnalyzeTool {

param(
    [Parameter(Mandatory)]
    [string]$Tool
)


$KnowledgePath = ".\Database\Intelligence\KnowledgeProfiles.json"
$ClassificationPath = ".\Database\Intelligence\ToolClassification.json"


Write-Host ""
Write-Host "================================="
Write-Host " BLACKFLYNN TOOL ANALYSIS"
Write-Host "================================="
Write-Host ""


# Load Knowledge

if(Test-Path $KnowledgePath)
{
    $Knowledge =
    Get-Content $KnowledgePath -Raw |
    ConvertFrom-Json
}
else
{
    Write-Host "[!] Knowledge database missing"
    return
}


$Profile =
$Knowledge |
Where-Object {
    $_.Tool -eq $Tool
}



if(!$Profile)
{
    Write-Host "[!] No intelligence profile found: $Tool" -ForegroundColor Yellow
    return
}



# Load Classification

$Classification = $null


if(Test-Path $ClassificationPath)
{

    $ClassDB =
    Get-Content $ClassificationPath -Raw |
    ConvertFrom-Json


    $Classification =
    $ClassDB |
    Where-Object {
        $_.Tool -eq $Tool
    }

}



# Output


Write-Host "Tool:"
Write-Host $Profile.Tool

Write-Host ""

Write-Host "Category:"
if($Classification)
{
    Write-Host $Classification.Category
}
else
{
    Write-Host $Profile.Category
}


Write-Host ""

Write-Host "Risk:"
Write-Host $Profile.Risk


Write-Host ""

Write-Host "MITRE:"
$Profile.MITRE


Write-Host ""

Write-Host "Capabilities:"
foreach($Item in $Profile.Capabilities)
{
    Write-Host "[+] $Item"
}


Write-Host ""

Write-Host "Targets:"
foreach($Item in $Profile.Targets)
{
    Write-Host "[+] $Item"
}


Write-Host ""

Write-Host "Security Impact:"
Write-Host ""

Write-Host "Red Team:"
Write-Host $Profile.RedTeam

Write-Host ""

Write-Host "Blue Team:"
Write-Host $Profile.BlueTeam


Write-Host ""
Write-Host "================================="
Write-Host " ANALYSIS COMPLETE"
Write-Host "================================="


}



Export-ModuleMember -Function Invoke-BFAnalyzeTool