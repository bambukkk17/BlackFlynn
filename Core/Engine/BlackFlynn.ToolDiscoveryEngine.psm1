# ==========================================================
# BLACK FLYNN SECURITY GRID
# Tool Discovery Engine
# BlackArch WSL Edition
# Version 2.8.0
# ==========================================================


$Script:BFDiscoveryVersion = "2.8.0"



# ==========================================================
# WSL DISTRO DISCOVERY
# ==========================================================

function Get-BFWSLDistros {


    $Distros = @(
        "archlinux",
        "kali-linux",
        "Ubuntu"
    )


    $Valid = @()



    foreach ($Distro in $Distros) {


        try {


            $Test =
            wsl.exe -d $Distro -e bash -c "echo OK" 2>$null



            if ($Test -match "OK") {


                $Valid += $Distro


            }


        }

        catch {


        }


    }



    return $Valid


}







# ==========================================================
# WINDOWS TOOL CHECK
# ==========================================================

function Find-BFWindowsTool {


param(

    [Parameter(Mandatory)]

    [string]$ToolName

)



try {


    $Command =
    Get-Command `
    $ToolName `
    -ErrorAction SilentlyContinue



    if ($Command) {


        return [PSCustomObject]@{


            Found = $true

            Location = $Command.Source

            Type = "Windows"


        }


    }


}

catch {


}



return $null


}







# ==========================================================
# WSL TOOL CHECK
# ==========================================================

function Find-BFWSLTool {


param(

    [Parameter(Mandatory)]

    [string]$ToolName

)



$Distros =
Get-BFWSLDistros





foreach ($Distro in $Distros) {



    try {


        $Path =

        wsl.exe `
        -d $Distro `
        -e bash `
        -c "command -v $ToolName" `
        2>$null





        if ($Path) {



            $CleanPath =
            $Path.Trim()



            return [PSCustomObject]@{


                Found = $true


                Location =
                "${Distro}:$CleanPath"


                Type =
                "WSL"


            }


        }



    }

    catch {


    }



}



return $null


}







# ==========================================================
# ALIAS RESOLUTION
# ==========================================================

function Resolve-BFDiscoveryCandidates {


param(

    [Parameter(Mandatory)]

    [string]$ToolName

)



try {


    $Aliases =
    Get-BFToolAliases `
    -ToolName $ToolName



    if ($Aliases) {


        return $Aliases


    }


}

catch {


}



return @($ToolName)


}







# ==========================================================
# TOOL FINDER
# ==========================================================

function Find-BFTool {


param(

    [Parameter(Mandatory)]

    [string]$ToolName

)



$Candidates =
Resolve-BFDiscoveryCandidates `
-ToolName $ToolName






foreach ($Candidate in $Candidates) {



    $Windows =
    Find-BFWindowsTool `
    -ToolName $Candidate



    if ($Windows) {


        return [PSCustomObject]@{


            Tool =
            $ToolName


            Found =
            $true


            Location =
            $Windows.Location


            Type =
            $Windows.Type


            MatchedName =
            $Candidate


        }


    }






    $WSL =
    Find-BFWSLTool `
    -ToolName $Candidate



    if ($WSL) {


        return [PSCustomObject]@{


            Tool =
            $ToolName


            Found =
            $true


            Location =
            $WSL.Location


            Type =
            $WSL.Type


            MatchedName =
            $Candidate


        }


    }



}





return [PSCustomObject]@{


    Tool =
    $ToolName


    Found =
    $false


    Location =
    $null


    Type =
    "Missing"


    MatchedName =
    $null


}


}







# ==========================================================
# MAIN DISCOVERY ENGINE
# ==========================================================

function Invoke-BFToolDiscovery {


param(

    [Parameter(Mandatory)]

    $Plugins

)



$Results = @()



Write-Host ""

Write-Host "===================================="

Write-Host " BLACK FLYNN TOOL RESOLVER v2.8"

Write-Host " BLACKARCH MODE"

Write-Host "===================================="

Write-Host ""






foreach ($Plugin in $Plugins) {



    $Result =
    Find-BFTool `
    -ToolName $Plugin.Name





    $Result |
    Add-Member `
    -MemberType NoteProperty `
    -Name Plugin `
    -Value $Plugin.Name `
    -Force






    $Results += $Result





    if ($Result.Found) {



        Write-Host "[FOUND]" `
        $Plugin.Name `
        "=>" `
        $Result.MatchedName `
        "@" `
        $Result.Location



    }

    else {



        Write-Host "[MISSING]" `
        $Plugin.Name



    }



}





Write-Host ""

Write-Host "Total Checked:" $Results.Count



return $Results


}







# ==========================================================
# EXPORTS
# ==========================================================

Export-ModuleMember -Function @(

    "Get-BFWSLDistros",

    "Find-BFWindowsTool",

    "Find-BFWSLTool",

    "Find-BFTool",

    "Invoke-BFToolDiscovery"

)