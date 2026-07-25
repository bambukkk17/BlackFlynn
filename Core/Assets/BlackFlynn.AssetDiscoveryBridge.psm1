# ==========================================
# BLACKFLYNN ASSET DISCOVERY BRIDGE V1
# Discovery -> Asset Registration
# ==========================================


function Import-BFDiscoveredAssets {


param(

    [Parameter(Mandatory=$true)]
    $DiscoveryResults

)



Write-Host ""
Write-Host "================================="
Write-Host " BLACKFLYNN ASSET DISCOVERY BRIDGE"
Write-Host "================================="
Write-Host ""



$Assets = @()



foreach($DiscoveredHost in $DiscoveryResults)
{


    $Asset = [PSCustomObject]@{

        AssetID = ([guid]::NewGuid()).Guid

        IPAddress = $DiscoveredHost.IPAddress

        Hostname = $DiscoveredHost.Hostname

        Status = $DiscoveredHost.Status

        DiscoverySource = "Network Discovery"

        FirstSeen = Get-Date

        RiskScore = 0

    }



    $Assets += $Asset


    Write-Host "[+] Asset Registered:"
    Write-Host "$($Asset.IPAddress) - $($Asset.Hostname)"

}



Write-Host ""

Write-Host "================================="
Write-Host " ASSET IMPORT COMPLETE"
Write-Host "================================="

Write-Host ""

Write-Host "Assets:"
Write-Host $Assets.Count



return $Assets



}



Export-ModuleMember -Function Import-BFDiscoveredAssets