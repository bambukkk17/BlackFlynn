# ============================================================
# BLACK FLYNN BLACKARCH CONNECTOR
# Version: 0.2
#
# Windows PowerShell -> WSL BlackArch bridge
# Imports BlackArch package intelligence
# ============================================================


$ToolDatabase = ".\Database\Tools\ToolInventory.json"



function Initialize-BFToolDatabase {


    if(!(Test-Path ".\Database\Tools")){


        New-Item `
        ".\Database\Tools" `
        -ItemType Directory `
        -Force | Out-Null


    }



    if(!(Test-Path $ToolDatabase)){


        @{
            Framework="BLACK FLYNN"
            Source="BlackArch"
            Tools=@()
            LastUpdate=""
        }
        |
        ConvertTo-Json -Depth 20 |
        Out-File $ToolDatabase


    }


}





function Get-BFBlackArchDistro {


    $WSL = wsl --list --quiet



    foreach($Distro in $WSL){


        $Clean = $Distro.Trim()



        if($Clean -match "arch"){

            return $Clean

        }


    }



    return $null


}





function Import-BFBlackArchTools {


Initialize-BFToolDatabase



Write-Host ""
Write-Host "================================="
Write-Host " BLACK FLYNN BLACKARCH CONNECTOR"
Write-Host "================================="
Write-Host ""





$Distro = Get-BFBlackArchDistro



if(!$Distro){


    Write-Host "[!] BlackArch WSL distro not found"

    Write-Host ""
    Write-Host "Available WSL:"
    wsl --list --quiet

    return


}



Write-Host "[+] Using WSL:"
Write-Host $Distro



Write-Host ""
Write-Host "[+] Reading BlackArch packages..."





$Packages = wsl -d $Distro pacman -Sl blackarch





if(!$Packages){


    Write-Host "[!] No packages returned"

    return

}





$Tools = foreach($Line in $Packages){



    $Parts = $Line -split "\s+"



    if($Parts.Count -ge 2){


        [PSCustomObject]@{


            Name=$Parts[1]

            Source="BlackArch"

            Installed=$false


        }


    }


}





$Database = Get-Content $ToolDatabase |
ConvertFrom-Json





$Database.Tools=@($Tools)

$Database.LastUpdate=(Get-Date)



$Database |
ConvertTo-Json -Depth 20 |
Out-File $ToolDatabase





Write-Host ""

Write-Host "Tools Imported:" $Tools.Count

Write-Host ""

}





function Get-BFBlackArchTools {


Initialize-BFToolDatabase


return @(Get-Content $ToolDatabase |
ConvertFrom-Json).Tools


}





function Get-BFBlackArchToolCount {


return (Get-BFBlackArchTools).Count


}





Export-ModuleMember `
-Function `
Import-BFBlackArchTools,
Get-BFBlackArchTools,
Get-BFBlackArchToolCount