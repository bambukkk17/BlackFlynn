# ==========================================
# BLACKFLYNN ASSET INTELLIGENCE ENGINE V2
# ==========================================


function Invoke-BFAssetIntelligence {


param(

    [Parameter(Mandatory=$true)]
    $Assets

)



Write-Host ""
Write-Host "================================="
Write-Host " BLACKFLYNN ASSET INTELLIGENCE"
Write-Host "================================="
Write-Host ""



$EnhancedAssets = @()



foreach($Asset in $Assets)
{


    Write-Host "[+] Analysing:"
    Write-Host $Asset.IPAddress



    $Ports = @()



    $CommonPorts = @(
        80,
        135,
        139,
        443,
        445,
        3389
    )



    foreach($Port in $CommonPorts)
    {


        try
        {

            $Test = Test-NetConnection `
            -ComputerName $Asset.IPAddress `
            -Port $Port `
            -InformationLevel Quiet `
            -WarningAction SilentlyContinue


            if($Test)
            {

                $Ports += $Port

            }

        }

        catch
        {

        }


    }



    $Risk = 0



    if($Ports -contains 445)
    {
        $Risk += 40
    }


    if($Ports -contains 3389)
    {
        $Risk += 25
    }


    if($Ports -contains 135)
    {
        $Risk += 15
    }



    if($Risk -ge 70)
    {
        $Severity="HIGH"
    }
    elseif($Risk -ge 40)
    {
        $Severity="MEDIUM"
    }
    else
    {
        $Severity="LOW"
    }




    $EnhancedAssets += [PSCustomObject]@{


        AssetID = $Asset.AssetID

        IPAddress = $Asset.IPAddress

        Hostname = $Asset.Hostname

        OpenPorts = $Ports

        RiskScore = $Risk

        Severity = $Severity

        Analysed = Get-Date


    }



}



Write-Host ""

Write-Host "================================="
Write-Host " INTELLIGENCE COMPLETE"
Write-Host "================================="

Write-Host ""

Write-Host "Assets Analysed:"
Write-Host $EnhancedAssets.Count



return $EnhancedAssets



}



Export-ModuleMember -Function Invoke-BFAssetIntelligence