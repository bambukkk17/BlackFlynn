# ==========================================================
# BLACK FLYNN SECURITY GRID
# Module Adapter Engine
# Version 1.0.0
# ==========================================================


$Script:BFAdapterVersion = "1.0.0"



# ==========================================================
# LOAD MODULE MANIFEST
# ==========================================================

function Get-BFModuleManifest {


param(

    [Parameter(Mandatory)]

    [string]$ManifestPath

)


try {


    return Get-Content `
        $ManifestPath `
        -Raw |
        ConvertFrom-Json


}

catch {


    throw "Invalid manifest: $ManifestPath"


}


}





# ==========================================================
# BUILD TOOL ARGUMENTS
# ==========================================================

function Build-BFArguments {


param(

    [string]$Arguments,

    [string]$Target

)



if ([string]::IsNullOrWhiteSpace($Arguments)) {


    return $Target


}



return $Arguments.Replace(
    "{Target}",
    $Target
)


}





# ==========================================================
# EXECUTE TOOL FROM MANIFEST
# ==========================================================

function Invoke-BFModuleAdapter {


param(

    [Parameter(Mandatory)]

    $Plugin,


    [Parameter(Mandatory)]

    [string]$Target

)



Write-Host ""

Write-Host "[ADAPTER]" $Plugin.Name



$Result = [PSCustomObject]@{


    Tool = $Plugin.Name

    Category = $Plugin.Category

    Target = $Target

    Status = "Started"

    Output = @()

    Errors = @()

    Started = Get-Date

    Ended = $null

}





try {



    $Manifest =
    Get-BFModuleManifest `
        -ManifestPath $Plugin.Manifest





    if (-not $Manifest.Executable) {


        $Result.Status = "No Executable"


        return $Result


    }






    $Arguments =
    Build-BFArguments `
        -Arguments $Manifest.Arguments `
        -Target $Target





    Write-Host "[+] Executing:" `
        $Manifest.Executable `
        $Arguments






    $Output =
    & $Manifest.Executable `
        $Arguments `
        2>&1






    $Result.Output = $Output



    $Result.Status = "Completed"



}

catch {


    $Result.Status = "Failed"


    $Result.Errors += $_.Exception.Message


}






$Result.Ended = Get-Date



return $Result



}







# ==========================================================
# EXECUTE MULTIPLE MODULES
# ==========================================================

function Invoke-BFModuleAdapters {


param(

    [Parameter(Mandatory)]

    $Plugins,


    [Parameter(Mandatory)]

    [string]$Target

)




$Results = @()



foreach ($Plugin in $Plugins) {



    $Results +=
    Invoke-BFModuleAdapter `
        -Plugin $Plugin `
        -Target $Target



}



return $Results



}





Export-ModuleMember -Function @(

    "Invoke-BFModuleAdapter",

    "Invoke-BFModuleAdapters",

    "Get-BFModuleManifest"

)