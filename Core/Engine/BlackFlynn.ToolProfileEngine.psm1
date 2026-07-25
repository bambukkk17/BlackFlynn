# ==========================================================
# BLACK FLYNN SECURITY GRID
# Tool Profile Engine
# Version 1.0.0
# ==========================================================


$Script:BFProfileVersion = "1.0.0"



# ==========================================================
# TOOL PROFILE DATABASE
# ==========================================================

$Global:BFToolProfiles = @(


    [PSCustomObject]@{
        Tool = "nmap"
        Category = "Network"
        Executable = "nmap"
        Arguments = "-sV"
        TargetMode = "IP"
        Parser = "NmapXML"
        Evidence = "Network"
    }



    [PSCustomObject]@{
        Tool = "nxc"
        Category = "ActiveDirectory"
        Executable = "nxc"
        Arguments = "smb"
        TargetMode = "IP"
        Parser = "Text"
        Evidence = "AD"
    }



    [PSCustomObject]@{
        Tool = "bloodhound-python"
        Category = "ActiveDirectory"
        Executable = "bloodhound-python"
        Arguments = ""
        TargetMode = "Domain"
        Parser = "JSON"
        Evidence = "ADGraph"
    }



    [PSCustomObject]@{
        Tool = "nuclei"
        Category = "Vulnerability"
        Executable = "nuclei"
        Arguments = "-u"
        TargetMode = "URL"
        Parser = "JSON"
        Evidence = "Vulnerability"
    }



    [PSCustomObject]@{
        Tool = "rustscan"
        Category = "Network"
        Executable = "rustscan"
        Arguments = "-a"
        TargetMode = "IP"
        Parser = "Text"
        Evidence = "Ports"
    }



)





# ==========================================================
# GET PROFILE
# ==========================================================

function Get-BFToolProfile {


param(

    [Parameter(Mandatory)]

    [string]$Tool

)



$Profile =

$Global:BFToolProfiles |
Where-Object {

    $_.Tool -eq $Tool

}





if ($Profile) {


    return $Profile


}





# Default profile for unknown tools

return [PSCustomObject]@{


    Tool = $Tool

    Category = "Unknown"

    Executable = $Tool

    Arguments = ""

    TargetMode = "Unknown"

    Parser = "Text"

    Evidence = "General"


}



}







# ==========================================================
# REGISTER NEW PROFILE
# ==========================================================

function Register-BFToolProfile {


param(

    [Parameter(Mandatory)]

    $Profile

)



$Global:BFToolProfiles += $Profile



}







# ==========================================================
# LIST PROFILES
# ==========================================================

function Get-BFToolProfiles {


return $Global:BFToolProfiles


}







Export-ModuleMember -Function @(

    "Get-BFToolProfile",

    "Register-BFToolProfile",

    "Get-BFToolProfiles"

)