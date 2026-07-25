# ==========================================
# BLACKFLYNN TOOL ENRICHMENT ENGINE V1
# ==========================================


function Invoke-BFToolEnrichment {


param(

[Parameter(Mandatory=$true)]
$Tools

)



Write-Host ""

Write-Host "================================="
Write-Host " BLACKFLYNN TOOL ENRICHMENT"
Write-Host "================================="

Write-Host ""



foreach($Tool in $Tools)
{


$Name=$Tool.Name.ToLower()



$Capability="General Security Tool"

$Evidence="Unknown"

$Priority="Medium"



switch -Regex ($Name)
{


"nmap|masscan|rustscan"
{
$Capability="Network reconnaissance"
$Evidence="Ports, services, versions"
$Priority="High"
break
}


"nuclei|nikto"
{
$Capability="Vulnerability scanning"
$Evidence="CVEs, vulnerabilities"
$Priority="High"
break
}


"gobuster|ffuf|ferox"
{
$Capability="Web enumeration"
$Evidence="Directories, endpoints"
$Priority="Medium"
break
}


"hydra|hashcat|john"
{
$Capability="Credential testing"
$Evidence="Password weaknesses"
$Priority="High"
break
}


"burp|zap|sqlmap"
{
$Capability="Web application testing"
$Evidence="Web vulnerabilities"
$Priority="High"
break
}


"wireshark|tcpdump"
{
$Capability="Traffic analysis"
$Evidence="Packets and protocols"
$Priority="Medium"
break
}


}



$Tool | Add-Member `
-MemberType NoteProperty `
-Name Capability `
-Value $Capability `
-Force



$Tool | Add-Member `
-MemberType NoteProperty `
-Name EvidenceType `
-Value $Evidence `
-Force



$Tool | Add-Member `
-MemberType NoteProperty `
-Name Priority `
-Value $Priority `
-Force



}



return $Tools


}



Export-ModuleMember -Function Invoke-BFToolEnrichment