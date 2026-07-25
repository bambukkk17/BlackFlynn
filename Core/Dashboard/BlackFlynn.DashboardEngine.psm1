# ==========================================
# BLACKFLYNN DASHBOARD ENGINE
# ==========================================


function Get-BFDashboard {


param(
    [Parameter(Mandatory=$true)]
    $Assets
)



$totalAssets = @($Assets).Count



$criticalAssets = @(
    $Assets |
    Where-Object {
        $_.RiskScore -ge 70
    }
).Count



$highAssets = @(
    $Assets |
    Where-Object {
        $_.RiskScore -ge 50 -and $_.RiskScore -lt 70
    }
).Count



$averageRisk = 0


if($totalAssets -gt 0)
{

    $averageRisk =
    [math]::Round(
        (
            $Assets |
            Measure-Object RiskScore -Average
        ).Average
    )

}



$highestRisk = $Assets |
Sort-Object RiskScore -Descending |
Select-Object -First 1



$Dashboard = [PSCustomObject]@{


Generated = Get-Date


TotalAssets = $totalAssets


CriticalAssets = $criticalAssets


HighRiskAssets = $highAssets


AverageRiskScore = $averageRisk


HighestRiskAsset = $highestRisk


}


Write-Host ""

Write-Host "================================="
Write-Host " BLACKFLYNN RISK DASHBOARD"
Write-Host "================================="

Write-Host ""

Write-Host "Total Assets:"
Write-Host $Dashboard.TotalAssets


Write-Host ""

Write-Host "Critical Assets:"
Write-Host $Dashboard.CriticalAssets


Write-Host ""

Write-Host "Average Risk:"
Write-Host $Dashboard.AverageRiskScore



return $Dashboard


}



Export-ModuleMember -Function Get-BFDashboard