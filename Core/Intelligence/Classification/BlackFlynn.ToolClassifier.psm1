# ============================================================
# BLACK FLYNN TOOL CLASSIFIER
# ============================================================


function Get-BFCategory {


param(
[string]$Tool
)


$t = $Tool.ToLower()



switch -Regex ($t)
{

"nmap|masscan|rustscan|netdiscover|arp" {
return "Recon\Network"
}


"subfinder|amass|dns|whois|recon" {
return "Recon\OSINT"
}


"sqlmap|nikto|ffuf|gobuster|dirb|wpscan|burp" {
return "WebSecurity"
}


"bloodhound|ldap|kerbrute|impacket|evil-winrm|enum4linux" {
return "ActiveDirectory"
}


"aircrack|wifite|kismet|wifi" {
return "WirelessSecurity"
}


"openvas|nessus|nuclei|cve|vuln" {
return "Vulnerability"
}


"volatility|autopsy|forensics" {
return "Forensics"
}


default {
return "General"
}


}


}




function Update-BFToolClassification {


$Tools = Get-BFTools


foreach($Tool in $Tools){


$Category = Get-BFCategory $Tool.Name


$Tool.Category = $Category


Write-Host "[+] Classified:" $Tool.Name "=>" $Category


}



}



Export-ModuleMember `
-Function Update-BFToolClassification