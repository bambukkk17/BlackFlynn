# ============================================================
# BLACK FLYNN TOOL DISCOVERY ENGINE
# Version: 1.0
#
# Discovers installed security tools from WSL BlackArch
# ============================================================


$InventoryPath = ".\Database\Tools\ToolInventory.json"



function Initialize-BFToolInventory {


    if (!(Test-Path ".\Database\Tools")) {

        New-Item `
        ".\Database\Tools" `
        -ItemType Directory `
        -Force | Out-Null

    }



    if (!(Test-Path $InventoryPath)) {

        @{
            Framework="BLACK FLYNN"
            Source="WSL BlackArch"
            Tools=@()
        } |
        ConvertTo-Json -Depth 10 |
        Out-File $InventoryPath

    }

}



function Get-BFBlackArchTools {


    Initialize-BFToolInventory


    Write-Host "[+] Checking WSL BlackArch..."



    $Tools = wsl bash -c "ls /usr/bin"



    if(!$Tools){

        Write-Host "[!] WSL BlackArch not detected"

        return

    }



    $SecurityTools = @()



    foreach($Tool in $Tools){


        if(
            $Tool -match
            "nmap|masscan|rustscan|nuclei|nikto|ffuf|gobuster|sqlmap|hydra|john|hashcat|metasploit|netexec|bloodhound|wireshark|tcpdump"
        ){


            $SecurityTools += $Tool


        }


    }



    $Inventory = @()



    foreach($Tool in $SecurityTools){


        $Inventory += [PSCustomObject]@{


            Name=$Tool


            Source="BlackArch"


            Detected=(Get-Date -Format "yyyy-MM-dd HH:mm:ss")


        }


    }



    $Output = [PSCustomObject]@{


        Framework="BLACK FLYNN"


        Source="WSL BlackArch"


        Count=$Inventory.Count


        Tools=$Inventory


    }



    $Output |
    ConvertTo-Json -Depth 10 |
    Out-File $InventoryPath



    Write-Host ""
    Write-Host "================================="
    Write-Host " BLACK FLYNN TOOL DISCOVERY"
    Write-Host "================================="
    Write-Host ""

    Write-Host "Tools Found:"
    Write-Host $Inventory.Count



    return $Inventory


}



Export-ModuleMember -Function Get-BFBlackArchTools