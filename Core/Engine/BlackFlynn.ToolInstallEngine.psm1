# ==========================================================
# BLACK FLYNN SECURITY GRID
# Tool Installation Intelligence Engine
# Version 1.0.0
# ==========================================================


$Script:BFInstallVersion = "1.0.0"




# ==========================================================
# GET WSL DISTRIBUTIONS
# ==========================================================

function Get-BFInstallWSLDistros {


    try {


        $Distros = wsl --list --quiet 2>$null


        return $Distros |
        ForEach-Object {


            $Name = $_.Trim()


            if (
                $Name -and
                $Name -notmatch "Error" -and
                $Name -notmatch "WSL"
            ) {


                $Name


            }


        }


    }

    catch {


        return @()


    }


}





# ==========================================================
# DETECT PACKAGE MANAGER
# ==========================================================

function Get-BFPackageManager {


param(

    [string]$Distro

)



try {


    $Apt =
    wsl -d $Distro `
    bash -c "command -v apt" `
    2>$null



    if ($Apt -match "^/") {


        return "apt"


    }




    $Pacman =
    wsl -d $Distro `
    bash -c "command -v pacman" `
    2>$null



    if ($Pacman -match "^/") {


        return "pacman"


    }




    $Dnf =
    wsl -d $Distro `
    bash -c "command -v dnf" `
    2>$null



    if ($Dnf -match "^/") {


        return "dnf"


    }



}

catch {


}



return "unknown"


}








# ==========================================================
# BUILD INSTALL COMMAND
# ==========================================================

function Get-BFInstallCommand {


param(

    [string]$ToolName,

    [string]$PackageManager

)




switch ($PackageManager) {


    "apt" {


        return "sudo apt install $ToolName"


    }



    "pacman" {


        return "sudo pacman -S $ToolName"


    }



    "dnf" {


        return "sudo dnf install $ToolName"


    }



    default {


        return "Manual installation required for $ToolName"


    }


}


}







# ==========================================================
# ANALYSE MISSING TOOL
# ==========================================================

function Invoke-BFToolInstallAnalysis {


param(

    [Parameter(Mandatory)]

    $DiscoveryResults

)



$Results = @()



Write-Host ""

Write-Host "===================================="

Write-Host " BLACK FLYNN INSTALLATION ENGINE"

Write-Host "===================================="

Write-Host ""





foreach ($Tool in $DiscoveryResults) {



    if ($Tool.Found -eq $false) {



        $DistroList =
        Get-BFInstallWSLDistros





        foreach ($Distro in $DistroList) {



            $PackageManager =
            Get-BFPackageManager `
            -Distro $Distro






            $Command =
            Get-BFInstallCommand `
            -ToolName $Tool.Tool `
            -PackageManager $PackageManager






            $Result = [PSCustomObject]@{


                Tool = $Tool.Tool


                Distribution = $Distro


                PackageManager = $PackageManager


                InstallCommand = $Command


                Status = "Missing"


            }




            $Results += $Result



            Write-Host ""

            Write-Host "[MISSING]" $Tool.Tool

            Write-Host "Distro:" $Distro

            Write-Host "Package:" $PackageManager

            Write-Host "Command:" $Command




        }



    }



}





return $Results



}







# ==========================================================
# EXPORT
# ==========================================================

Export-ModuleMember -Function @(

    "Get-BFPackageManager",

    "Get-BFInstallCommand",

    "Invoke-BFToolInstallAnalysis"

)