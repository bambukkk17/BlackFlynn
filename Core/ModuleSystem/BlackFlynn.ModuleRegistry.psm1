# ============================================================
# BLACK FLYNN MODULE REGISTRY ENGINE
# Version: 0.2
#
# Handles:
# - Module registration
# - Module discovery storage
# - Module inventory
# - Enable / Disable
# - Remove modules
# ============================================================


$RegistryPath = ".\Modules\Registry\ModuleRegistry.json"



function Initialize-BFModuleRegistry {


    if (!(Test-Path ".\Modules\Registry")) {

        New-Item `
        -Path ".\Modules\Registry" `
        -ItemType Directory `
        -Force | Out-Null

    }


    if (!(Test-Path $RegistryPath)) {


        @{
            Framework = "BLACK FLYNN"
            Version   = "0.2"
            Modules   = @()
        }
        |
        ConvertTo-Json -Depth 20 |
        Out-File $RegistryPath


    }

}



function Get-BFRegistry {


    Initialize-BFModuleRegistry


    return Get-Content $RegistryPath |
    ConvertFrom-Json


}





function Register-BFModule {


param(

[string]$Name,

[string]$Category,

[string]$Tool,

[string]$Path,

[string]$Description

)


$Registry = Get-BFRegistry



$Existing = $Registry.Modules |
Where-Object {
    $_.Name -eq $Name
}



if($Existing){

    Write-Host "[!] Module already registered: $Name"
    return

}



$Module = [PSCustomObject]@{


Name = $Name

Category = $Category

Tool = $Tool

Path = $Path

Description = $Description

Status = "Enabled"

Created = (Get-Date -Format "yyyy-MM-dd HH:mm:ss")


}



$Registry.Modules += $Module



$Registry |
ConvertTo-Json -Depth 20 |
Out-File $RegistryPath



Write-Host "[+] Module Registered: $Name"


}





function Get-BFModules {


$Registry = Get-BFRegistry


return $Registry.Modules


}





function Get-BFModuleCount {


$Registry = Get-BFRegistry


return @($Registry.Modules).Count


}





function Enable-BFModule {


param(

[string]$Name

)



$Registry = Get-BFRegistry



$Module = $Registry.Modules |
Where-Object {
    $_.Name -eq $Name
}



if($Module){


$Module.Status = "Enabled"



$Registry |
ConvertTo-Json -Depth 20 |
Out-File $RegistryPath



Write-Host "[+] Enabled: $Name"


}
else {


Write-Host "[!] Module not found: $Name"


}


}





function Disable-BFModule {


param(

[string]$Name

)



$Registry = Get-BFRegistry



$Module = $Registry.Modules |
Where-Object {
    $_.Name -eq $Name
}



if($Module){


$Module.Status = "Disabled"



$Registry |
ConvertTo-Json -Depth 20 |
Out-File $RegistryPath



Write-Host "[+] Disabled: $Name"


}
else {


Write-Host "[!] Module not found: $Name"


}


}





function Remove-BFModule {


param(

[string]$Name

)



$Registry = Get-BFRegistry



$Before = @($Registry.Modules).Count



$Registry.Modules = @(
    $Registry.Modules |
    Where-Object {
        $_.Name -ne $Name
    }
)



$After = @($Registry.Modules).Count



$Registry |
ConvertTo-Json -Depth 20 |
Out-File $RegistryPath



if($Before -ne $After){

    Write-Host "[+] Removed module: $Name"

}
else {

    Write-Host "[!] Module not found: $Name"

}


}





function Clear-BFModules {


Initialize-BFModuleRegistry



@{
    Framework = "BLACK FLYNN"
    Version   = "0.2"
    Modules   = @()
}
|
ConvertTo-Json -Depth 20 |
Out-File $RegistryPath



Write-Host "[+] Module registry cleared"


}





Export-ModuleMember `
-Function `
Register-BFModule,
Get-BFModules,
Get-BFModuleCount,
Enable-BFModule,
Disable-BFModule,
Remove-BFModule,
Clear-BFModules