# ==========================================================
# BLACK FLYNN SECURITY GRID
# Tool Execution Engine
# BlackArch WSL Integration
# Version 1.0.0
# ==========================================================


$Script:BFExecutionVersion = "1.0.0"



# ==========================================================
# EXECUTE WSL TOOL
# ==========================================================

function Invoke-BFToolExecution {


param(

    [Parameter(Mandatory)]
    [string]$Tool,

    [Parameter(Mandatory)]
    [string]$Target

)



$Start =
Get-Date



Write-Host ""

Write-Host "===================================="

Write-Host " BLACK FLYNN TOOL EXECUTION ENGINE"

Write-Host "===================================="

Write-Host ""

Write-Host "[+] Tool:" $Tool

Write-Host "[+] Target:" $Target



$Result =
[PSCustomObject]@{


    Tool =
    $Tool


    Target =
    $Target


    Status =
    "Started"


    Output =
    @()


    Errors =
    @()


    Started =
    $Start


    Ended =
    $null


    Duration =
    $null


}






try {



    #
    # Default BlackArch execution
    #

    $Command =

    wsl.exe `
    -d archlinux `
    -e bash `
    -c "$Tool $Target" `
    2>&1






    $Result.Output =
    $Command





    $Result.Status =
    "Completed"




}

catch {


    $Result.Status =
    "Failed"


    $Result.Errors +=
    $_.Exception.Message


}





$End =
Get-Date



$Result.Ended =
$End


$Result.Duration =
($End - $Start).TotalSeconds



Write-Host ""

Write-Host "Status:" $Result.Status

Write-Host "Duration:" $Result.Duration "seconds"



return $Result


}







Export-ModuleMember -Function @(
    "Invoke-BFToolExecution"
)