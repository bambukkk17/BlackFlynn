# ==========================================================
# BLACK FLYNN SECURITY GRID
# Automatic Tool Profile Generator
# Version 1.0.0
# ==========================================================


$Script:BFProfileGeneratorVersion = "1.0.0"



# ==========================================================
# CATEGORY DETECTION
# ==========================================================

function Get-BFAutoCategory {


param(

    [string]$Name

)



$Name = $Name.ToLower()



switch -Regex ($Name) {


    "bloodhound|ldap|kerbrute|netexec|crackmapexec|impacket|ad" {

        return "ActiveDirectory"

    }


    "nmap|masscan|rustscan|scan|scanner|netdiscover" {

        return "Network"

    }


    "nuclei|nikto|sqlmap|wpscan|web" {

        return "WebSecurity"

    }


    "wifi|aircrack|wifite|wireless|kismet" {

        return "WirelessSecurity"

    }


    "john|hashcat|password|cracker|brute" {

        return "CredentialSecurity"

    }


    "reverse|radare|ghidra|binary|debug" {

        return "ReverseEngineering"

    }


    "forensic|volatility|memory" {

        return "Forensics"

    }


    default {

        return "General"

    }

}


}







# ==========================================================
# EXECUTABLE GUESSING
# ==========================================================

function Get-BFExecutableName {


param(

    [string]$Name

)



return $Name.ToLower()

}







# ==========================================================
# GENERATE PROFILE
# ==========================================================

function New-BFToolProfile {


param(

    [Parameter(Mandatory)]

    $Plugin

)



$Profile = [PSCustomObject]@{


    Tool =
    $Plugin.Name


    Category =
    Get-BFAutoCategory $Plugin.Name



    Executable =
    Get-BFExecutableName $Plugin.Name



    Arguments =
    ""



    TargetMode =
    "Unknown"



    Parser =
    "Text"



    Evidence =
    "General"



    Generated =
    (Get-Date)



}



return $Profile


}







# ==========================================================
# GENERATE ALL PROFILES
# ==========================================================

function Invoke-BFProfileGeneration {


param(

    [Parameter(Mandatory)]

    $Plugins

)



$Profiles = @()



Write-Host ""

Write-Host "===================================="

Write-Host " BLACK FLYNN PROFILE GENERATOR"

Write-Host "===================================="

Write-Host ""





foreach ($Plugin in $Plugins) {


    $Profile =
    New-BFToolProfile `
    -Plugin $Plugin



    $Profiles += $Profile


}



Write-Host "Generated Profiles:" $Profiles.Count



return $Profiles


}







Export-ModuleMember -Function @(

"Get-BFAutoCategory",

"Get-BFExecutableName",

"New-BFToolProfile",

"Invoke-BFProfileGeneration"

)