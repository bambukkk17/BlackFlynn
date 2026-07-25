# ============================================================
# BLACKFLYNN TOOL INTELLIGENCE ENGINE v6
# ============================================================


$script:BFToolDatabasePath =
".\Database\Intelligence\ToolProfiles.json"



# ============================================================
# LOAD DATABASE
# ============================================================

function Get-BFDatabase {


    if (!(Test-Path $script:BFToolDatabasePath)) {


        "[]" |
        Out-File `
        $script:BFToolDatabasePath `
        -Encoding UTF8


    }


    $database =
    Get-Content `
    $script:BFToolDatabasePath `
    -Raw |
    ConvertFrom-Json


    return @($database)


}



# ============================================================
# SAVE DATABASE
# ============================================================

function Save-BFToolDatabase {


param(

[array]$Database

)



$Database |
ConvertTo-Json -Depth 20 |
Out-File `
$script:BFToolDatabasePath `
-Encoding UTF8



Write-Host "[+] Intelligence database saved"



}



# ============================================================
# INITIALIZE
# ============================================================

function Initialize-BFToolIntelligence {


if(!(Test-Path $script:BFToolDatabasePath))
{


"[]" |
Out-File `
$script:BFToolDatabasePath `
-Encoding UTF8


}



Write-Host "[+] Tool intelligence initialized"



}



# ============================================================
# REGISTER TOOL
# ============================================================

function Register-BFTool {


param(

[string]$Tool,

[string]$Category="Unknown",

[string]$Purpose="Unknown",

[string]$Command=$Tool,

[string]$Output="Unknown",

[string]$Risk="Unknown",

[string]$Privilege="User"

)



$database =
Get-BFDatabase



$existingTool =
$database |
Where-Object {


$_.Tool -eq $Tool


}



if($existingTool)
{

return

}



$newTool =
[PSCustomObject]@{


Tool=$Tool

Category=$Category

Purpose=$Purpose

Command=$Command

Output=$Output

Risk=$Risk

Privilege=$Privilege


}



$database += $newTool



Save-BFToolDatabase -Database $database



Write-Host "[+] Registered:" $Tool



}



# ============================================================
# GET TOOLS
# ============================================================

function Get-BFTools {


param(

[string]$Category,

[string]$Search

)



$database =
Get-BFDatabase



if($Category)
{


$database =
$database |
Where-Object {


$_.Category -like "*$Category*"


}


}



if($Search)
{


$database =
$database |
Where-Object {


$_.Tool -like "*$Search*" -or
$_.Command -like "*$Search*"


}


}



return $database



}



# ============================================================
# COUNT
# ============================================================

function Get-BFToolCount {


return (

(Get-BFDatabase).Count

)



}



# ============================================================
# EXACT PROFILE
# ============================================================

function Get-BFToolProfile {


param(

[string]$Tool

)



$database =
Get-BFDatabase



return (

$database |
Where-Object {


$_.Tool -eq $Tool


}

)



}



# ============================================================
# INTELLIGENCE LOOKUP
# ============================================================

function Invoke-BFIntelligenceLookup {


param(

[string]$Tool

)



$ToolProfile =
Get-BFToolProfile `
-Tool $Tool



if($ToolProfile)
{


Write-Host ""

Write-Host "========= TOOL PROFILE ========="


$ToolProfile |
Format-List


return


}



Write-Host "[!] Exact match not found:" $Tool

Write-Host ""

Write-Host "[+] Similar tools:"



$similarTools =
Get-BFDatabase |
Where-Object {


$_.Tool -like "*$Tool*" -or
$_.Command -like "*$Tool*"


}



if(!$similarTools)
{


Write-Host "[!] No matches found"

return


}



$similarTools |
Select-Object `
Tool,
Category,
Purpose,
Risk,
Privilege |
Format-Table -AutoSize



}



# ============================================================
# SEARCH
# ============================================================

function Search-BFToolProfile {


param(

[string]$Query

)



Get-BFTools -Search $Query



}



# ============================================================
# CLEAR
# ============================================================

function Clear-BFTools {


"[]" |
Out-File `
$script:BFToolDatabasePath `
-Encoding UTF8



Write-Host "[+] Tool database cleared"



}



# ============================================================
# EXPORT
# ============================================================

Export-ModuleMember -Function @(

"Initialize-BFToolIntelligence",

"Register-BFTool",

"Get-BFTools",

"Get-BFToolCount",

"Get-BFToolProfile",

"Invoke-BFIntelligenceLookup",

"Search-BFToolProfile",

"Save-BFToolDatabase",

"Clear-BFTools"

)