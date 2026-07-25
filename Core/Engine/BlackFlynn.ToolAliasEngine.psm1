# ==========================================================
# BLACK FLYNN SECURITY GRID
# Tool Alias Engine
# BlackArch Mapping
# Version 2.0.0
# ==========================================================


$Script:BFAliases = @{

    # Bloodhound

    "bloodhound" = @(
        "bloodhound"
    )

    "bloodhoundpython" = @(
        "bloodhound-python"
        "bloodhoundpython"
    )

    "bloodhoundcepython" = @(
        "bloodhound-ce-python"
        "bloodhoundcepython"
    )

    "bloodhoundcli" = @(
        "bloodhound-cli"
        "bloodhoundcli"
    )


    # NetExec / CrackMapExec

    "crackmapexec" = @(
        "nxc"
        "netexec"
        "crackmapexec"
    )

    "netexec" = @(
        "nxc"
        "netexec"
    )


    "crackmapexecpingcastle" = @(
        "crackmapexec-pingcastle"
        "netexec-pingcastle"
    )


    "netexecpingcastle" = @(
        "netexec-pingcastle"
    )


    # Impacket

    "impacketba" = @(
        "impacket-secretsdump"
        "impacket-ba"
    )

    "python2impacket" = @(
        "impacket"
    )


}



function Get-BFToolAliases {


param(

    [Parameter(Mandatory)]

    [string]$ToolName

)



$name = $ToolName.ToLower()



if ($Script:BFAliases.ContainsKey($name)) {


    return $Script:BFAliases[$name]


}



return @($ToolName)


}





Export-ModuleMember -Function Get-BFToolAliases