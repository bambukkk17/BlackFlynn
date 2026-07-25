# ==========================================
# BLACKFLYNN ASSET INTELLIGENCE V2
# ==========================================


function Invoke-BFAssetIntelligence {


param(

    [Parameter(Mandatory=$true)]
    [object]$Assessment

)



Write-Host ""
Write-Host "================================="
Write-Host " BLACKFLYNN ASSET INTELLIGENCE V2"
Write-Host "================================="



$asset=[PSCustomObject]@{


AssetID = $Assessment.Target


IP = $Assessment.Target


DiscoveryTime = Get-Date


Status = $Assessment.Status


Services =
$Assessment.Evidence |
Select-Object Port,Service


Findings =
$Assessment.Findings |
Select-Object Finding,Severity,Port


RiskScore =
(
$Assessment.RiskAnalysis |
Measure-Object RiskScore -Average
).Average



RiskLevel =
if(
(
$Assessment.RiskAnalysis |
Where-Object {$_.Priority -eq "High"}
).Count -gt 0
)
{
"High"
}
elseif(
(
$Assessment.RiskAnalysis |
Where-Object {$_.Priority -eq "Medium"}
).Count -gt 0
)
{
"Medium"
}
else
{
"Low"
}



}



Write-Host ""
Write-Host "Asset Created:"
Write-Host $asset.IP



return $asset



}



Export-ModuleMember -Function Invoke-BFAssetIntelligence