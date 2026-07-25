# ============================================================
# BLACK FLYNN MODULE GENERATOR
# Version 0.1
#
# Converts tool intelligence into framework modules
# ============================================================


$ModulePath = ".\Modules"



function Get-BFModuleCategory {


param(
[string]$Tool
)



switch -Regex ($Tool.ToLower()){


"nmap|masscan|rustscan|netdiscover" {
return "Recon\Network"
}


"sqlmap|nikto|nuclei|ffuf|gobuster" {
return "WebSecurity"
}


"bloodhound|ldap|kerbrute|netexec" {
return "ActiveDirectory"
}


"openvas|nessus|nuclei" {
return "Vulnerability"
}


default {
return "General"
}


}


}






function New-BFModule {


param(

[string]$ToolName

)



$Category = Get-BFModuleCategory $ToolName



$Folder = Join-Path `
$ModulePath `
$Category



$ToolFolder = Join-Path `
$Folder `
$ToolName





if(!(Test-Path $ToolFolder)){

New-Item `
$ToolFolder `
-ItemType Directory `
-Force | Out-Null

}





$ModuleFile = Join-Path `
$ToolFolder `
"Module.ps1"





@"

# BLACK FLYNN MODULE

Name: $ToolName

Category: $Category

Generated: $(Get-Date)



# Execution logic will be added here

"@ |
Out-File $ModuleFile





Write-Host "[+] Module Generated:" $ToolName


}








function New-BFModules {


$Tools = Get-BFTools



foreach($Tool in $Tools){


New-BFModule `
-ToolName $Tool.Name


}


Write-Host ""
Write-Host "MODULE GENERATION COMPLETE"

}






Export-ModuleMember `
-Function `
Generate-BFModules,
New-BFModule