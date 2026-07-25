# ==========================================
# BLACKFLYNN NETWORK TOPOLOGY ENGINE V1
# ==========================================


function Invoke-BFNetworkTopology {


param(

    [Parameter(Mandatory=$true)]
    [object[]]$Assets

)



Write-Host ""
Write-Host "================================="
Write-Host " BLACKFLYNN NETWORK TOPOLOGY"
Write-Host "================================="



$nodes=@()



foreach($asset in $Assets)
{


$nodes += [PSCustomObject]@{


NodeType="Host"

IP=$asset.IP

Status=$asset.Status

Risk=$asset.RiskLevel

Services=$asset.Services


}



}



$topology=[PSCustomObject]@{


Created=(Get-Date)

NodeCount=$nodes.Count

Nodes=$nodes


}



Write-Host ""
Write-Host "Topology Nodes:"
Write-Host $nodes.Count



return $topology



}



function Export-BFNetworkTopology {


param(

[Parameter(Mandatory=$true)]
[object]$Topology

)



$folder=".\Reports"


if(!(Test-Path $folder))
{
New-Item $folder -ItemType Directory | Out-Null
}



$file="$folder\BlackFlynn-NetworkTopology.json"



$Topology |
ConvertTo-Json -Depth 20 |
Set-Content $file



Write-Host ""
Write-Host "Topology Exported:"
Write-Host $file



return $file



}



Export-ModuleMember `
-Function Invoke-BFNetworkTopology,Export-BFNetworkTopology