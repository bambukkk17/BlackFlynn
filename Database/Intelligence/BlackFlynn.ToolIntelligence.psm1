# ============================================================
# BLACK FLYNN TOOL INTELLIGENCE ENGINE v3
# Clean rebuild
# ============================================================


$script:ToolDatabase = @()

$ProfilePath = ".\Database\Intelligence\ToolProfiles.json"



# ============================================================
# INITIALIZE
# ============================================================

function Initialize-BFToolIntelligence {

    if(Test-Path $ProfilePath)
    {

        $script:ToolDatabase =
        Get-Content $ProfilePath -Raw |
        ConvertFrom-Json


        Write-Host "[+] Tool Intelligence Loaded"
        Write-Host "[+] Tool Profiles:" $script:ToolDatabase.Count

    }
    else
    {

        Write-Host "[!] Profile database not found"
        Write-Host $ProfilePath

        $script:ToolDatabase = @()

    }

}



# ============================================================
# REGISTER TOOL
# ============================================================

function Register-BFTool {

param(
[string]$Tool,
[string]$Category,
[string]$Purpose,
[string]$Command,
[string]$Output,
[string]$Risk,
[string]$Privilege
)


$ToolObject = [PSCustomObject]@{

Tool       = $Tool.ToLower()

Category   = $Category

Purpose    = $Purpose

Command    = $Command

Output     = $Output

Risk       = $Risk

Privilege  = $Privilege

}


$script:ToolDatabase += $ToolObject


Write-Host "[+] Tool Registered:" $Tool


}



# ============================================================
# GET ALL
# ============================================================

function Get-BFTools {

    return $script:ToolDatabase

}



# ============================================================
# COUNT
# ============================================================

function Get-BFToolCount {

    return $script:ToolDatabase.Count

}



# ============================================================
# FIND TOOL
# ============================================================

function Get-BFToolProfile {

param(
[string]$Tool
)


return $script:ToolDatabase |
Where-Object {

$_.Tool -eq $Tool.ToLower()

}


}



# ============================================================
# SEARCH
# ============================================================

function Search-BFToolProfile {

param(
[string]$Query
)


return $script:ToolDatabase |
Where-Object {

$_.Tool -like "*$Query*" -or
$_.Category -like "*$Query*"

}


}



# ============================================================
# DISPLAY INTELLIGENCE
# ============================================================

function Invoke-BFIntelligenceLookup {

param(
[string]$Tool
)


$Profile = Get-BFToolProfile $Tool


if($null -eq $Profile)
{

Write-Host "[!] No profile found for $Tool"

return

}



Write-Host ""
Write-Host "================================="
Write-Host " BLACK FLYNN TOOL INTELLIGENCE"
Write-Host "================================="

Write-Host ""

Write-Host "Tool       :" $Profile.Tool
Write-Host "Category   :" $Profile.Category
Write-Host "Purpose    :" $Profile.Purpose
Write-Host "Command    :" $Profile.Command
Write-Host "Output     :" $Profile.Output
Write-Host "Risk       :" $Profile.Risk
Write-Host "Privilege  :" $Profile.Privilege


}



# ============================================================
# CLEAR
# ============================================================

function Clear-BFTools {

$script:ToolDatabase=@()

Write-Host "[+] Tool database cleared"

}



# ============================================================
# EXPORT
# ============================================================

Export-ModuleMember -Function `
Initialize-BFToolIntelligence,
Register-BFTool,
Get-BFTools,
Get-BFToolCount,
Get-BFToolProfile,
Search-BFToolProfile,
Invoke-BFIntelligenceLookup,
Clear-BFTools