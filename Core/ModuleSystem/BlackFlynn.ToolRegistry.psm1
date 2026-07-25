# ============================================
# BLACK FLYNN TOOL REGISTRY ENGINE
# ============================================


$ToolDatabase = ".\Database\Tools\ToolInventory.json"



function Initialize-BFToolRegistry {


    if (!(Test-Path ".\Database\Tools")) {

        New-Item `
        ".\Database\Tools" `
        -ItemType Directory `
        -Force | Out-Null

    }


    if (!(Test-Path $ToolDatabase)) {


        @{
            Framework="BLACK FLYNN"
            Source="Tool Registry"
            Tools=@()
        }
        |
        ConvertTo-Json -Depth 10 |
        Out-File $ToolDatabase


    }


}



function Register-BFTool {


param(

[string]$Name,

[string]$Category,

[string]$Source,

[string]$Version

)


Initialize-BFToolRegistry


$Database = Get-Content $ToolDatabase |
ConvertFrom-Json



$Entry = [PSCustomObject]@{

Name=$Name

Category=$Category

Source=$Source

Version=$Version

Registered=(Get-Date)

}



$Database.Tools += $Entry



$Database |
ConvertTo-Json -Depth 10 |
Out-File $ToolDatabase



Write-Host "[+] Registered Tool: $Name"


}



function Get-BFTools {


Initialize-BFToolRegistry


(Get-Content $ToolDatabase |
ConvertFrom-Json).Tools


}



Export-ModuleMember `
-Function Register-BFTool,Get-BFTools