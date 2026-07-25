# ==========================================
# BLACKFLYNN ASSET ENGINE
# ==========================================


function Register-BFAsset {

    param(

        [Parameter(Mandatory=$true)]
        $Assessment

    )


    $AssetFolder = ".\Data\Assets"


    if (!(Test-Path $AssetFolder)) {

        New-Item -ItemType Directory -Path $AssetFolder -Force | Out-Null

    }



    # ======================================
    # NORMALIZE RISK SCORE
    # ======================================

    $RiskScore = 0


    if ($null -ne $Assessment.RiskScore) {


        $RawRisk = $Assessment.RiskScore.ToString()


        if ($RawRisk -match "/") {


            $RiskScore = [int](

                ($RawRisk -split "/")[0].Trim()

            )


        }
        else {


            $RiskScore = [int](

                $RawRisk -replace '[^0-9]',''

            )


        }

    }



    # ======================================
    # CREATE ASSET OBJECT
    # ======================================

    $Asset = [PSCustomObject]@{


        AssetID = [guid]::NewGuid().ToString()


        Hostname = $env:COMPUTERNAME


        IPAddress = $Assessment.Target


        RiskScore = $RiskScore


        Severity = $Assessment.Severity


        FindingsCount = @($Assessment.Findings).Count


        EvidenceCount = @($Assessment.Evidence).Count


        LastScan = Get-Date



    }




    # ======================================
    # SAVE ASSET
    # ======================================

    $FilePath = Join-Path `
        $AssetFolder `
        "$($Asset.AssetID).json"



    $Asset |

    ConvertTo-Json -Depth 10 |

    Out-File $FilePath -Encoding UTF8




    Write-Host ""

    Write-Host "================================="
    Write-Host " BLACKFLYNN ASSET REGISTERED"
    Write-Host "================================="

    Write-Host ""

    Write-Host "Hostname:"
    Write-Host $Asset.Hostname

    Write-Host ""

    Write-Host "Target:"
    Write-Host $Asset.IPAddress

    Write-Host ""

    Write-Host "Risk Score:"
    Write-Host $Asset.RiskScore

    Write-Host ""



    return $Asset

}





function Get-BFAssets {


    $AssetFolder = ".\Data\Assets"


    if (!(Test-Path $AssetFolder)) {

        return @()

    }



    $Assets = Get-ChildItem `
        -Path $AssetFolder `
        -Filter "*.json" |
        ForEach-Object {


            Get-Content $_.FullName |

            ConvertFrom-Json


        }



    return @($Assets)

}





function Remove-BFAsset {


    param(

        [Parameter(Mandatory=$true)]
        [string]$AssetID

    )



    $Path = ".\Data\Assets\$AssetID.json"



    if(Test-Path $Path) {


        Remove-Item $Path -Force


        Write-Host "Removed asset:"
        Write-Host $AssetID


    }
    else {


        Write-Host "Asset not found"


    }


}





Export-ModuleMember `
-Function Register-BFAsset,Get-BFAssets,Remove-BFAsset