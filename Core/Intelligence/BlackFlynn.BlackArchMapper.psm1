# ============================================================
# BLACK FLYNN BLACKARCH TOOL MAPPER v1.4
# Supports BlackArch JSON Array Format
# ============================================================


$script:BlackArchDatabase = ".\Database\BlackArchRepository.json"



function Get-BlackArchRepository {


    if (!(Test-Path $script:BlackArchDatabase)) {

        throw "BlackArch database not found"

    }


    return Get-Content $script:BlackArchDatabase -Raw |
    ConvertFrom-Json


}



function Get-BlackArchToolCount {


    $Repository = Get-BlackArchRepository


    return @($Repository).Count


}



function Import-BlackArchTools {


    Write-Host ""
    Write-Host "================================="
    Write-Host " BLACKARCH TOOL IMPORTER"
    Write-Host "================================="


    Write-Host "[+] Reading BlackArch repository"



    $Tools = @(Get-BlackArchRepository)



    Write-Host "[+] Tools Found:" $Tools.Count



    $Imported = 0



    foreach($Tool in $Tools) {



        if(!$Tool.Name) {

            continue

        }



        Register-BFTool `
        -Tool $Tool.Name `
        -Category "BlackArch" `
        -Purpose "BlackArch security tool" `
        -Command $Tool.Name `
        -Output "Unknown" `
        -Risk "Unknown" `
        -Privilege "User"



        $Imported++


    }



    Save-BFToolDatabase



    Write-Host ""

    Write-Host "================================="
    Write-Host " BLACKARCH IMPORT COMPLETE"
    Write-Host "================================="

    Write-Host "[+] Imported:" $Imported


}



Export-ModuleMember -Function @(
    "Get-BlackArchToolCount",
    "Import-BlackArchTools"
)