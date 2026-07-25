# ==========================================
# BLACKFLYNN TOOL CLASSIFIER V2
# ==========================================


function Get-BFAdvancedToolCategory {


param(
[string]$Name
)


$n=$Name.ToLower()



$Rules=@{

"nmap|masscan|rustscan|scan|discover|net|arp|dns|enum4linux|smb"="Network Discovery"

"nuclei|nikto|vuln|cve|scanner|audit|lynis|openvas"="Vulnerability Assessment"

"burp|zap|sqlmap|xss|web|http|cms|wordpress"="Web Security Testing"

"gobuster|ffuf|dirb|ferox|directory|fuzz"="Web Enumeration"

"hydra|hash|john|crack|password|credential|brute"="Credential Testing"

"metasploit|exploit|payload|shellcode|pwn"="Exploit Framework"

"wifi|wireless|aircrack|kismet|bluetooth"="Wireless Security"

"wireshark|tcpdump|packet|traffic|sniff"="Traffic Analysis"

"forensic|memory|disk|recovery"="Digital Forensics"

"malware|reverse|radare|ghidra|binary"="Malware Analysis"


}



foreach($key in $Rules.Keys)
{

if($n -match $key)
{
return $Rules[$key]
}


}


return "Security Tool"


}





function Invoke-BFToolClassification {


param(

[Parameter(Mandatory=$true)]
$Tools

)



Write-Host ""

Write-Host "================================="
Write-Host " BLACKFLYNN TOOL CLASSIFIER V2"
Write-Host "================================="

Write-Host ""



foreach($Tool in $Tools)
{


$Tool.Category = Get-BFAdvancedToolCategory $Tool.Name



}



$Tools



Write-Host ""

Write-Host "Classification Complete"

}



Export-ModuleMember `
-Function Invoke-BFToolClassification