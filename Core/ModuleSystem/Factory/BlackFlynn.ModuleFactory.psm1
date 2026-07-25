# ============================================================
# BLACK FLYNN MODULE FACTORY v2
# BlackArch Repository -> BLACK FLYNN Modules
# ============================================================


$RepositoryPath = ".\Database\BlackArchRepository.json"
$ModuleRoot = ".\Modules"



# ============================================================
# CATEGORY ENGINE
# ============================================================

function Get-BFCategory {

param(
[string]$Tool
)


$Tool = $Tool.ToLower()


switch -Regex ($Tool)
{


"nmap|masscan|rustscan|netdiscover|arp-scan|naabu" {
return "Recon\Network"
}


"dns|dnsenum|dnsrecon|subfinder|amass" {
return "Recon\DNS"
}


"osint|theharvester|recon-ng|maltego" {
return "Recon\OSINT"
}


"gobuster|ffuf|feroxbuster|dirsearch|wpscan|nikto|sqlmap" {
return "WebSecurity"
}


"bloodhound|bloodhound-python|ldap|kerbrute|impacket|netexec|crackmapexec" {
return "ActiveDirectory"
}


"john|hashcat|hydra|medusa|patator" {
return "CredentialSecurity"
}


"openvas|nessus|nuclei|cve|vuln|lynis" {
return "Vulnerability"
}


"aircrack|kismet|wifite|wifi|bettercap" {
return "WirelessSecurity"
}


"wireshark|tcpdump|tshark" {
return "NetworkAnalysis"
}


"metasploit|msf|exploit" {
return "Exploitation"
}


"ghidra|radare|ida|reverse" {
return "ReverseEngineering"
}


default {
return "Custom"
}


}



}




# ============================================================
# MODULE CREATOR
# ============================================================

function New-BFModule {


param(
[string]$ToolName
)



$Category = Get-BFCategory $ToolName



$SafeName = (
$ToolName -replace "[^a-zA-Z0-9]",""
)



if([string]::IsNullOrWhiteSpace($SafeName))
{
return
}



$ModulePath = Join-Path `
$ModuleRoot `
"$Category\$SafeName"



# Skip existing modules

if(Test-Path $ModulePath)
{

Write-Host "[SKIP] $SafeName"

return

}



New-Item `
$ModulePath `
-ItemType Directory `
-Force | Out-Null



# Manifest

$Manifest = [PSCustomObject]@{


Name = $SafeName

OriginalTool = $ToolName

Category = $Category

Source = "BlackArch"

Engine = "BLACK FLYNN"

Status = "Generated"

Created = (Get-Date)


}



$Manifest |
ConvertTo-Json -Depth 5 |
Out-File `
"$ModulePath\Manifest.json" `
-Encoding UTF8




# Module Script

$ModuleScript = @"

# ============================================================
# BLACK FLYNN GENERATED MODULE
# Tool: $ToolName
# Category: $Category
# ============================================================


function Invoke-BF$SafeName {


param(
[string]`$Target
)



Write-Host ""
Write-Host "================================="
Write-Host " BLACK FLYNN MODULE"
Write-Host "================================="

Write-Host "[+] Tool: $ToolName"
Write-Host "[+] Target: `$Target"




# Connector execution will be attached
# by Tool Intelligence Engine



}



Export-ModuleMember `
-Function Invoke-BF$SafeName


"@



$ModuleScript |
Out-File `
"$ModulePath\Module.ps1" `
-Encoding UTF8



Write-Host "[+] Generated:" $SafeName



}




# ============================================================
# IMPORT BLACKARCH REPOSITORY
# ============================================================

function Import-BFBlackArchModules {


param(
[int]$Limit = 6000
)



Write-Host ""
Write-Host "================================="
Write-Host " BLACK FLYNN MODULE FACTORY"
Write-Host "================================="
Write-Host ""



if(!(Test-Path $RepositoryPath))
{

Write-Host "[!] Missing:"
Write-Host $RepositoryPath

return

}



Write-Host "[+] Loading BlackArch database..."



$Tools = Get-Content `
$RepositoryPath |
ConvertFrom-Json



$count = 0



foreach($Tool in $Tools)
{


New-BFModule `
-ToolName $Tool.Name



$count++



if($count -ge $Limit)
{
break
}



}



Write-Host ""

Write-Host "================================="
Write-Host " MODULE FACTORY COMPLETE"
Write-Host " Generated:"
Write-Host $count
Write-Host "================================="



}





# ============================================================
# EXPORTS
# ============================================================


Export-ModuleMember `
-Function `
Get-BFCategory,
New-BFModule,
Import-BFBlackArchModules