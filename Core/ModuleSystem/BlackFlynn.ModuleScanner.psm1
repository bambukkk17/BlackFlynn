# ============================================================
# BLACK FLYNN MODULE SCANNER ENGINE
# Version: 0.1
#
# Automatically discovers modules from Modules folder
# ============================================================


$ModuleRoot = ".\Modules"



function Find-BFModules {


    if (!(Test-Path $ModuleRoot)) {

        Write-Host "[!] Modules folder missing"
        return

    }


    Write-Host ""
    Write-Host "================================="
    Write-Host " BLACK FLYNN MODULE SCANNER"
    Write-Host "================================="
    Write-Host ""


    Write-Host "[+] Scanning Modules..."



    $Manifests = Get-ChildItem `
    -Path $ModuleRoot `
    -Filter "Manifest.json" `
    -Recurse



    $FoundModules = @()



    foreach($Manifest in $Manifests){


        try {


            $Data = Get-Content $Manifest.FullName |
            ConvertFrom-Json



            $Module = [PSCustomObject]@{


                Name=$Data.Name

                Version=$Data.Version

                Category=$Data.Category

                Tool=$Data.Tool

                Path=$Manifest.DirectoryName

                Enabled=$Data.Enabled


            }



            $FoundModules += $Module



            Write-Host "[+] Found:" $Data.Name



        }

        catch {


            Write-Host "[!] Invalid manifest:" $Manifest.FullName


        }


    }



    Write-Host ""

    Write-Host "Modules Found:" $FoundModules.Count


    return $FoundModules


}





function Register-BFDiscoveredModules {


param(

[array]$Modules

)



foreach($Module in $Modules){


    Register-BFModule `
    -Name $Module.Name `
    -Category $Module.Category `
    -Tool $Module.Tool `
    -Path $Module.Path `
    -Description "Auto discovered module"


}



}





Export-ModuleMember `
-Function `
Find-BFModules,
Register-BFDiscoveredModules