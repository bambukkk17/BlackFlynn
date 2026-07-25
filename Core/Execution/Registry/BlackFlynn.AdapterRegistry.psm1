# ==========================================
# BLACKFLYNN ADAPTER REGISTRY V3
# ==========================================


function Get-BFAdapterRegistry {


    Write-Host ""
    Write-Host "================================="
    Write-Host " BLACKFLYNN ADAPTER REGISTRY"
    Write-Host "================================="
    Write-Host ""


    $AdapterPath = Join-Path `
    (Get-Location) `
    "Core\Execution\Adapters"



    $Registry = @()



    if(!(Test-Path $AdapterPath))
    {

        Write-Warning "Adapter directory missing"

        return $Registry

    }



    $Modules = Get-ChildItem `
    -Path $AdapterPath `
    -Filter "*.psm1"



    foreach($Module in $Modules)
    {


        try
        {


            Import-Module `
            $Module.FullName `
            -Force `
            -ErrorAction Stop



            $Exports = Get-Command `
            -Module $Module.BaseName `
            -ErrorAction SilentlyContinue



            foreach($Export in $Exports)
            {


                $Registry += [PSCustomObject]@{


                    Tool = (
                        $Module.BaseName.Replace(
                        "BlackFlynn.",""
                        )
                    ).ToLower()



                    Module = $Module.FullName



                    Command = $Export.Name



                    QualifiedCommand = (
                        $Module.BaseName +
                        "\" +
                        $Export.Name
                    )


                    Status="Loaded"


                }


            }


        }

        catch
        {


            Write-Warning `
            "Failed loading $($Module.Name)"


        }


    }



    Write-Host ""
    Write-Host "Adapters Loaded:" $Registry.Count


    return $Registry

}






function Invoke-BFRegisteredAdapter {


param(

[Parameter(Mandatory)]
[string]$Tool,


[Parameter(Mandatory)]
[string]$Target


)



$Registry = Get-BFAdapterRegistry



$Adapter = $Registry | Where-Object {

$_.Tool -eq $Tool.ToLower()

} | Select-Object -First 1




if(!$Adapter)
{

throw "No adapter found for tool: $Tool"

}




Write-Host ""

Write-Host "[+] Adapter Found:"
Write-Host $Adapter.Command



Import-Module `
$Adapter.Module `
-Force




$Command = Get-Command `
$Adapter.QualifiedCommand `
-ErrorAction SilentlyContinue



if(!$Command)
{

throw "Adapter command unavailable: $($Adapter.QualifiedCommand)"

}



Write-Host ""

Write-Host "[+] Executing:"
Write-Host $Adapter.Command




$result = & $Command `
-Target $Target




return $result



}





Export-ModuleMember `
-Function `
Get-BFAdapterRegistry,Invoke-BFRegisteredAdapter