# ==========================================
# BLACKFLYNN TOOL DECISION ENGINE V1
# ==========================================


function Get-BFToolRecommendation {


param(

[Parameter(Mandatory)]
[string]$Finding,


[Parameter(Mandatory)]
$Tools

)



Write-Host ""

Write-Host "================================="
Write-Host " BLACKFLYNN TOOL DECISION ENGINE"
Write-Host "================================="

Write-Host ""

Write-Host "Finding:"
Write-Host $Finding



$Recommendations=@()



foreach($Tool in $Tools)
{


switch -Wildcard ($Finding)
{


"*SMB*"
{

if($Tool.Category -in @(
"Network Discovery",
"Vulnerability Assessment"
))
{

$Recommendations += $Tool

}

break

}



"*RPC*"
{

if($Tool.Category -eq "Network Discovery")
{

$Recommendations += $Tool

}

break

}



"*Web*"
{

if($Tool.Category -in @(
"Web Enumeration",
"Web Security Testing",
"Vulnerability Assessment"
))
{

$Recommendations += $Tool

}

break

}



}



}



return $Recommendations | 
Where-Object {
$_.Priority -eq "High"
} |
Select-Object -First 5



}



Export-ModuleMember `
-Function Get-BFToolRecommendation