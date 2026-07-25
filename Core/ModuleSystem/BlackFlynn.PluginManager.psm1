# ==========================================================
# BLACK FLYNN SECURITY GRID
# Plugin Manager
# Version 1.0.1
# Backwards Compatible Module Loader
# ==========================================================


$Script:BFPluginRegistry = @()



# ==========================================================
# GET MODULE ROOT
# ==========================================================

function Get-BFModuleRoot {

    return Join-Path `
        $PSScriptRoot `
        "..\..\Modules"

}





# ==========================================================
# CHECK TOOL INSTALLATION
# ==========================================================

function Test-BFExecutable {

    param(

        [string]$Executable

    )


    if ([string]::IsNullOrWhiteSpace($Executable)) {

        return $true

    }


    $Command = Get-Command `
        $Executable `
        -ErrorAction SilentlyContinue


    return ($null -ne $Command)

}





# ==========================================================
# REGISTER SINGLE PLUGIN
# ==========================================================

function Register-BFPlugin {


    param(

        [Parameter(Mandatory)]

        [string]$ManifestPath

    )



    try {


        if (-not (Test-Path $ManifestPath)) {

            return

        }



        $Raw = Get-Content `
            $ManifestPath `
            -Raw



        $Manifest = $Raw | ConvertFrom-Json -ErrorAction Stop





        # --------------------------------------------------
        # Compatibility with old BlackFlynn manifests
        # --------------------------------------------------


        $ModuleFolder =
        Split-Path `
            $ManifestPath `
            -Parent



        $ModuleName =
        Split-Path `
            $ModuleFolder `
            -Leaf




        if (-not ($Manifest.PSObject.Properties.Name -contains "Name")) {


            $Manifest | Add-Member `
                -MemberType NoteProperty `
                -Name Name `
                -Value $ModuleName


        }




        if (-not ($Manifest.PSObject.Properties.Name -contains "Category")) {


            $CategoryFolder =
            Split-Path `
                (Split-Path `
                $ModuleFolder `
                -Parent) `
                -Leaf



            $Manifest | Add-Member `
                -MemberType NoteProperty `
                -Name Category `
                -Value $CategoryFolder


        }




        if (-not ($Manifest.PSObject.Properties.Name -contains "Version")) {


            $Manifest | Add-Member `
                -MemberType NoteProperty `
                -Name Version `
                -Value "1.0.0"


        }





        if (-not ($Manifest.PSObject.Properties.Name -contains "Executable")) {


            $Manifest | Add-Member `
                -MemberType NoteProperty `
                -Name Executable `
                -Value $null


        }





        $Plugin = [PSCustomObject]@{


            Name = $Manifest.Name


            Category = $Manifest.Category


            Version = $Manifest.Version


            Executable = $Manifest.Executable


            Installed =
            Test-BFExecutable `
                -Executable $Manifest.Executable



            Enabled = $true


            Manifest = $ManifestPath


            Path = $ModuleFolder



            Loaded = $false


        }





        $Script:BFPluginRegistry += $Plugin



        Write-Host "[PLUGIN] Registered:" `
            $Plugin.Name



    }

    catch {


        Write-Warning `
            "Failed registering plugin: $ManifestPath"


    }


}





# ==========================================================
# INITIALIZE PLUGIN MANAGER
# ==========================================================

function Initialize-BFPluginManager {



    Write-Host ""

    Write-Host "===================================="

    Write-Host " BLACK FLYNN PLUGIN MANAGER"

    Write-Host "===================================="

    Write-Host ""




    $Script:BFPluginRegistry = @()




    $Root = Get-BFModuleRoot




    if (-not (Test-Path $Root)) {


        throw "Modules directory not found: $Root"


    }





    $Manifests = Get-ChildItem `
        -Path $Root `
        -Filter "manifest.json" `
        -Recurse




    foreach ($Manifest in $Manifests) {


        Register-BFPlugin `
            -ManifestPath $Manifest.FullName


    }




    Write-Host ""

    Write-Host "[+] Plugins discovered:" `
        $Script:BFPluginRegistry.Count

    Write-Host ""




    return $Script:BFPluginRegistry



}





# ==========================================================
# GET ALL PLUGINS
# ==========================================================

function Get-BFPlugins {


    return $Script:BFPluginRegistry


}





# ==========================================================
# GET AVAILABLE PLUGINS
# ==========================================================

function Get-BFInstalledPlugins {


    return $Script:BFPluginRegistry |
        Where-Object {


            $_.Installed -eq $true


        }



}





# ==========================================================
# FIND PLUGIN
# ==========================================================

function Find-BFPlugin {


    param(

        [Parameter(Mandatory)]

        [string]$Name

    )



    return $Script:BFPluginRegistry |
        Where-Object {


            $_.Name -like "*$Name*"


        }



}





# ==========================================================
# EXPORT
# ==========================================================


Export-ModuleMember -Function @(

    "Initialize-BFPluginManager",

    "Get-BFPlugins",

    "Get-BFInstalledPlugins",

    "Find-BFPlugin",

    "Register-BFPlugin"

)