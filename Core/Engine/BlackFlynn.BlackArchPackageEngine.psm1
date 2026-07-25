# ==========================================================
# BLACK FLYNN SECURITY GRID
# BlackArch Package Intelligence Engine
# Version 1.0.0
# ==========================================================


$Script:BFBlackArchVersion = "1.0.0"



# ==========================================================
# PACKAGE DATABASE
# ==========================================================


$Script:BFBlackArchPackages = @{

    "bloodhound" = "bloodhound"

    "bloodhoundcepython" = "bloodhound-ce-python"

    "bloodhoundpython" = "bloodhound-python"

    "bloodhoundcli" = "bloodhound-cli"


    "impacketba" = "impacket-ba"

    "python2impacket" = "python2-impacket"

    "impacket" = "impacket"



    "crackmapexec" = "netexec"

    "crackmapexecpingcastle" = "crackmapexec-pingcastle"

    "netexec" = "netexec"

    "netexecdebug" = "netexec-debug"

    "netexecpingcastle" = "netexec-pingcastle"



    "kerbrute" = "kerbrute"

    "ldapenum" = "ldapdomaindump"

    "ldapconsole" = "ldapconsole"


}







# ==========================================================
# GET PACKAGE NAME
# ==========================================================

function Get-BFBlackArchPackage {


param(

    [Parameter(Mandatory)]

    [string]$ToolName

)



$Name =
$ToolName.ToLower()



if ($Script:BFBlackArchPackages.ContainsKey($Name)) {


    return $Script:BFBlackArchPackages[$Name]


}



return $ToolName


}







# ==========================================================
# CREATE INSTALL COMMAND
# ==========================================================

function Get-BFBlackArchInstallCommand {


param(

    [Parameter(Mandatory)]

    [string]$ToolName

)



$Package =
Get-BFBlackArchPackage `
-ToolName $ToolName





return "sudo pacman -S $Package"


}







# ==========================================================
# ANALYSE MISSING TOOLS
# ==========================================================

function Invoke-BFBlackArchPackageAnalysis {


param(

    [Parameter(Mandatory)]

    $DiscoveryResults

)



$Results = @()



Write-Host ""

Write-Host "===================================="

Write-Host " BLACKARCH PACKAGE INTELLIGENCE"

Write-Host "===================================="

Write-Host ""






foreach ($Tool in $DiscoveryResults) {



    if ($Tool.Found -eq $false) {



        $Package =
        Get-BFBlackArchPackage `
        -ToolName $Tool.Tool






        $Command =
        Get-BFBlackArchInstallCommand `
        -ToolName $Tool.Tool





        $Result = [PSCustomObject]@{


            Tool = $Tool.Tool


            Package = $Package


            InstallCommand = $Command


            Status = "Available"


        }




        $Results += $Result






        Write-Host "[PACKAGE]" $Tool.Tool

        Write-Host " ->" $Package

        Write-Host " ->" $Command

        Write-Host ""



    }


}





return $Results


}







Export-ModuleMember -Function @(

"Get-BFBlackArchPackage",

"Get-BFBlackArchInstallCommand",

"Invoke-BFBlackArchPackageAnalysis"

)