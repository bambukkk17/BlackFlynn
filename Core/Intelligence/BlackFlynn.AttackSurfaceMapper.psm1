# ==========================================
# BLACKFLYNN ATTACK SURFACE MAPPER V1
# ==========================================


function Invoke-BFAttackSurfaceMapping {


param(

[Parameter(Mandatory=$true)]
[object]$Asset

)



Write-Host ""
Write-Host "================================="
Write-Host " BLACKFLYNN ATTACK SURFACE MAP"
Write-Host "================================="



$exposures=@()



foreach($service in $Asset.Services)
{


$matchingFinding =
$Asset.Findings |
Where-Object {
$_.Port -eq $service.Port
}



$severity="Unknown"


if($matchingFinding)
{
$severity=$matchingFinding.Severity
}



$exposures += [PSCustomObject]@{


Asset=$Asset.IP

Port=$service.Port

Service=$service.Service

Severity=$severity

ExposureType="Network Service"


}



}



$surface=[PSCustomObject]@{


Asset=$Asset.IP

Generated=(Get-Date)

ExposureCount=$exposures.Count

Exposures=$exposures


}



Write-Host ""
Write-Host "Attack Surface Entries:"
Write-Host $exposures.Count



return $surface



}



function Export-BFAttackSurface {


param(

[Parameter(Mandatory=$true)]
[object]$Surface

)



$folder=".\Reports"


if(!(Test-Path $folder))
{
New-Item $folder -ItemType Directory | Out-Null
}



$file="$folder\AttackSurface-$($Surface.Asset).json"



$Surface |
ConvertTo-Json -Depth 20 |
Set-Content $file



Write-Host ""
Write-Host "Attack Surface Exported:"
Write-Host $file



return $file



}



Export-ModuleMember `
-Function Invoke-BFAttackSurfaceMapping,Export-BFAttackSurface