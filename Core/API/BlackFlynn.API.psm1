# ==========================================
# BLACKFLYNN API ENGINE V1
# ==========================================


function Get-BFAPIAssets {


Import-Module `
.\Core\Assets\BlackFlynn.AssetDatabase.psm1 `
-Force


return Get-BFAssets


}



function Get-BFAPIRisk {


$reports=".\Reports"


if(!(Test-Path $reports))
{
return @()
}



$files =
Get-ChildItem `
$reports `
-Filter "*.json"



$risk=@()



foreach($file in $files)
{

try
{

$data =
Get-Content $file.FullName -Raw |
ConvertFrom-Json



if($data.RiskAnalysis)
{

$risk += $data.RiskAnalysis

}


}
catch
{

}


}



return $risk


}



function Get-BFAPIFindings {


$reports=".\Reports"


if(!(Test-Path $reports))
{
return @()
}



$result=@()



Get-ChildItem `
$reports `
-Filter "*.json" |
ForEach-Object {


try
{


$data =
Get-Content $_.FullName -Raw |
ConvertFrom-Json



if($data.Findings)
{

$result += $data.Findings

}



}
catch
{

}


}



return $result


}



function Get-BFAPIStatus {


return [PSCustomObject]@{


Platform="BLACKFLYNN"

Status="Online"

Version="1.0"

Time=(Get-Date)



}


}



Export-ModuleMember `
-Function `
Get-BFAPIAssets,
Get-BFAPIRisk,
Get-BFAPIFindings,
Get-BFAPIStatus