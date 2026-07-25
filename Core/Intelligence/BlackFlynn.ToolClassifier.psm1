# ============================================================
# BLACKFLYNN TOOL CLASSIFIER ENGINE v2
# ============================================================


$script:BFProfileDatabase =
".\Database\Intelligence\ToolProfiles.json"



# ============================================================
# DATABASE
# ============================================================

function Get-BFClassifierTools {

    return @(
        Get-Content $script:BFProfileDatabase -Raw |
        ConvertFrom-Json
    )

}



function Save-BFClassifierTools {

param(
[array]$Tools
)


$Tools |
ConvertTo-Json -Depth 30 |
Out-File `
$script:BFProfileDatabase `
-Encoding UTF8

}



# ============================================================
# INTELLIGENCE RULE ENGINE
# ============================================================

function Get-BFToolClassification {


param(
[string]$ToolName
)



$name = $ToolName.ToLower()



# ================================
# EXACT TOOL RULES
# ================================


$Rules = @{


"bloodhound" = @{
Category="Active Directory Security"
Purpose="Active Directory relationship and privilege analysis"
Risk="High"
Privilege="User"
Capabilities="AD Enumeration,ACL Analysis,Privilege Graphing"
Targets="Active Directory,Domain Controllers"
MITRE="T1087,T1069,T1482"
}



"bloodhound-python" = @{
Category="Active Directory Security"
Purpose="AD data collection using Python"
Risk="High"
Privilege="User"
Capabilities="AD Enumeration,Domain Mapping"
Targets="Active Directory"
MITRE="T1087,T1018"
}



"netexec" = @{
Category="Active Directory Security"
Purpose="SMB,LDAP and Windows network enumeration"
Risk="High"
Privilege="User"
Capabilities="SMB Enumeration,Credential Validation,Remote Execution"
Targets="Windows Hosts,Domain Controllers"
MITRE="T1046,T1021"
}



"crackmapexec" = @{
Category="Active Directory Security"
Purpose="Windows domain assessment framework"
Risk="High"
Privilege="User"
Capabilities="SMB,LDAP,WinRM Enumeration"
Targets="Windows Infrastructure"
MITRE="T1046,T1021"
}



"nmap" = @{
Category="Network Reconnaissance"
Purpose="Network discovery and service enumeration"
Risk="Medium"
Privilege="User"
Capabilities="Port Scanning,Service Detection,OS Detection"
Targets="Networks,Hosts"
MITRE="T1046"
}



"masscan" = @{
Category="Network Reconnaissance"
Purpose="High speed port scanning"
Risk="Medium"
Privilege="User"
Capabilities="Port Discovery"
Targets="Networks"
MITRE="T1046"
}



"sqlmap" = @{
Category="Web Application Security"
Purpose="SQL injection testing framework"
Risk="High"
Privilege="User"
Capabilities="SQL Injection,Database Enumeration"
Targets="Web Applications,Databases"
MITRE="T1190"
}



"autorecon" = @{
Category="Network Reconnaissance"
Purpose="Automated reconnaissance framework"
Risk="Medium"
Privilege="User"
Capabilities="Service Discovery,Enumeration"
Targets="Networks,Servers"
MITRE="T1046"
}



"burpsuite" = @{
Category="Web Application Security"
Purpose="Web proxy and application testing"
Risk="Medium"
Privilege="User"
Capabilities="Proxy Testing,Web Analysis"
Targets="Web Applications"
MITRE="T1190"
}



"hashcat" = @{
Category="Credential Security"
Purpose="Password hash recovery and auditing"
Risk="High"
Privilege="User"
Capabilities="Hash Cracking,Password Testing"
Targets="Password Hashes"
MITRE="T1110"
}



}



if($Rules.ContainsKey($name))
{

return $Rules[$name]

}



# ================================
# CATEGORY RULES
# ================================


if($name -match "blood|ldap|kerbrute|certipy|impacket|evil-winrm|adfind")
{

return @{
Category="Active Directory Security"
Purpose="Domain enumeration and authentication testing"
Risk="High"
Privilege="User"
Capabilities="AD Enumeration"
Targets="Windows Domain"
MITRE="T1087"
}

}



if($name -match "sql|xss|ffuf|gobuster|dirb|wpscan")
{

return @{
Category="Web Application Security"
Purpose="Web application testing"
Risk="High"
Privilege="User"
Capabilities="Web Discovery"
Targets="Web Applications"
MITRE="T1190"
}

}



if($name -match "hash|john|hydra|crack|password")
{

return @{
Category="Credential Security"
Purpose="Credential auditing"
Risk="High"
Privilege="User"
Capabilities="Password Testing"
Targets="Credentials"
MITRE="T1110"
}

}



if($name -match "scan|nmap|masscan|rustscan")
{

return @{
Category="Network Reconnaissance"
Purpose="Network discovery"
Risk="Medium"
Privilege="User"
Capabilities="Port Scanning"
Targets="Networks"
MITRE="T1046"
}

}



return $null



}



# ============================================================
# RUN CLASSIFIER
# ============================================================

function Invoke-BFToolClassification {


Write-Host ""
Write-Host "================================="
Write-Host " BLACKFLYNN CLASSIFIER v2"
Write-Host "================================="
Write-Host ""


$Tools =
Get-BFClassifierTools


$Updated=0



foreach($Tool in $Tools)
{


$Result =
Get-BFToolClassification `
-ToolName $Tool.Tool



if($Result)
{


$Tool.Category=$Result.Category
$Tool.Purpose=$Result.Purpose
$Tool.Risk=$Result.Risk
$Tool.Privilege=$Result.Privilege


foreach($Property in @(
"Capabilities",
"Targets",
"MITRE"
))
{


if($Tool.PSObject.Properties.Name -contains $Property)
{
$Tool.$Property=$Result[$Property]
}
else
{
$Tool |
Add-Member `
-MemberType NoteProperty `
-Name $Property `
-Value $Result[$Property]
}


}



$Updated++



Write-Host "[+] Classified:" `
$Tool.Tool `
"->" `
$Tool.Category



}



}



Save-BFClassifierTools `
-Tools $Tools



Write-Host ""
Write-Host "================================="
Write-Host " CLASSIFIER v2 COMPLETE"
Write-Host "================================="
Write-Host "[+] Updated:" $Updated



}



Export-ModuleMember `
-Function Invoke-BFToolClassification