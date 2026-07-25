# ============================================================
# BLACK FLYNN BLACKARCH IMPORTER
# Version 0.1
#
# Imports BlackArch repository intelligence
# ============================================================


function Get-BFBlackArchDistro {

    $Distros = wsl --list --quiet

    foreach($Distro in $Distros){

        $Name = $Distro.Trim()

        if($Name -eq "archlinux"){

            return "archlinux"

        }

    }

    return $null
}



function Import-BFBlackArchTools {


param(
    [int]$Limit = 0
)



Write-Host ""
Write-Host "================================="
Write-Host " BLACK FLYNN BLACKARCH IMPORTER"
Write-Host "================================="
Write-Host ""



$Distro = Get-BFBlackArchDistro


if(!$Distro){

    Write-Host "[!] BlackArch WSL not detected"
    return

}



Write-Host "[+] Using WSL:"
Write-Host $Distro



Write-Host ""
Write-Host "[+] Reading BlackArch packages..."



$Packages = wsl -d $Distro pacman -Sl blackarch



if(!$Packages){

    Write-Host "[!] Repository returned no packages"
    return

}



$count = 0



foreach($Package in $Packages){


    $parts = $Package -split "\s+"


    if($parts.Count -ge 2){


        $Tool = $parts[1]


        Register-BFTool `
        -Name $Tool `
        -Category "BlackArch" `
        -Source "BlackArch Repository" `
        -Description "Imported BlackArch security tool"



        $count++


        if($Limit -gt 0 -and $count -ge $Limit){

            break

        }


    }

}



Write-Host ""
Write-Host "================================="
Write-Host " BLACKARCH IMPORT COMPLETE"
Write-Host " Tools Imported:" $count
Write-Host "================================="


}



Export-ModuleMember `
-Function Import-BFBlackArchTools