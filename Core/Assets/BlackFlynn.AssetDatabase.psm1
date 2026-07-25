# ==========================================
# BLACKFLYNN ASSET DATABASE V1
# ==========================================


function Save-BFAsset {


param(

    [Parameter(Mandatory=$true)]
    [object]$Asset

)



Write-Host ""
Write-Host "================================="
Write-Host " BLACKFLYNN ASSET DATABASE"
Write-Host "================================="



$folder=".\Database"


if(!(Test-Path $folder))
{
    New-Item $folder -ItemType Directory | Out-Null
}



$file="$folder\BlackFlynn.Assets.json"



$assets=@()



if(Test-Path $file)
{

    try
    {

        $loaded =
        Get-Content $file -Raw |
        ConvertFrom-Json


        if($loaded)
        {
            $assets=@($loaded)
        }

    }
    catch
    {
        $assets=@()
    }

}



#
# Replace existing asset
#

$assets =
$assets |
Where-Object {
    $_.IP -ne $Asset.IP
}



$assets += $Asset



$assets |
ConvertTo-Json -Depth 20 |
Set-Content $file



Write-Host ""
Write-Host "Asset Saved:"
Write-Host $Asset.IP



return $Asset



}



function Get-BFAssets {


$file=".\Database\BlackFlynn.Assets.json"



if(Test-Path $file)
{

return (
Get-Content $file -Raw |
ConvertFrom-Json
)

}


return @()



}



Export-ModuleMember `
-Function Save-BFAsset,Get-BFAssets