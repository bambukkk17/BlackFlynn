# ==========================================
# BLACKFLYNN TOOL ORCHESTRATOR V4
# 5049 TOOL INTELLIGENCE ENGINE
# ==========================================


function Get-BFToolCategory {


param(
    [string]$Name
)


$Tool=$Name.ToLower()



switch -Regex ($Tool)
{


"nmap|masscan|rustscan|zmap|arp-scan|netdiscover"
{
return "Network Discovery"
}


"nuclei|nikto|openvas|nessus|lynis"
{
return "Vulnerability Assessment"
}


"gobuster|ffuf|dirb|dirbuster|ferox"
{
return "Web Enumeration"
}


"hydra|john|hashcat|medusa|crack"
{
return "Credential Testing"
}


"burp|zap|sqlmap"
{
return "Web Security Testing"
}


"wireshark|tcpdump|ettercap"
{
return "Traffic Analysis"
}


"metasploit|msf|exploit"
{
return "Exploit Framework"
}


"aircrack|wifite|kismet"
{
return "Wireless Security"
}


"default"
{
return "Security Tool"
}


}


}





function Get-BFToolInventory {


Write-Host ""

Write-Host "================================="
Write-Host " BLACKFLYNN TOOL INVENTORY V4"
Write-Host "================================="

Write-Host ""



$Tools = @{}





$DatabaseFiles = @(

".\Database\BlackArchInstalled.json",

".\Database\BlackArchRepository.json"

)





foreach($File in $DatabaseFiles)
{


if(Test-Path $File)
{


Write-Host "[+] Loading:"
Write-Host $File



try
{


$Data = Get-Content $File -Raw | ConvertFrom-Json



foreach($Entry in $Data)
{


$Name=$null



if($Entry.name)
{
$Name=$Entry.name
}

elseif($Entry.Name)
{
$Name=$Entry.Name
}

elseif($Entry.package)
{
$Name=$Entry.package
}



if($Name)
{


if(!$Tools.ContainsKey($Name))
{


$Tools[$Name]=[PSCustomObject]@{


Name=$Name

Source=$File

Category=(Get-BFToolCategory $Name)

Status="Available"

}


}



}



}



}

catch
{


Write-Host "[!] Error reading:"
Write-Host $File


}



}



}





$Result=$Tools.Values



Write-Host ""

Write-Host "================================="
Write-Host " INVENTORY COMPLETE"
Write-Host "================================="

Write-Host ""

Write-Host "Tools Loaded:"
Write-Host $Result.Count



return $Result



}







function Invoke-BFToolOrchestration {


param(

[Parameter(Mandatory=$true)]
$Tools,


[string]$Target="127.0.0.1"


)



Write-Host ""

Write-Host "================================="
Write-Host " BLACKFLYNN TOOL ORCHESTRATOR V4"
Write-Host "================================="

Write-Host ""

Write-Host "Target:"
Write-Host $Target

Write-Host ""



$ExecutionPlan=@()



foreach($Tool in $Tools)
{


$ExecutionPlan += [PSCustomObject]@{


Tool=$Tool.Name

Category=$Tool.Category

Source=$Tool.Source

Target=$Target

Status="Queued"


}



}



Write-Host "Execution Queue:"
Write-Host $ExecutionPlan.Count



return $ExecutionPlan



}






Export-ModuleMember `
-Function Get-BFToolInventory,Invoke-BFToolOrchestration