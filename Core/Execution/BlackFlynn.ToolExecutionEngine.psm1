# ==========================================
# BLACKFLYNN TOOL EXECUTION ENGINE V1
# ==========================================


function Test-BFToolAvailable {


param(
[string]$Tool
)


$Command = Get-Command $Tool -ErrorAction SilentlyContinue


if($Command)
{
    return $true
}

return $false

}



function Invoke-BFToolExecution {


param(

[Parameter(Mandatory=$true)]
[string]$Tool,

[Parameter(Mandatory=$true)]
[string]$Target

)


Write-Host ""

Write-Host "================================="
Write-Host " BLACKFLYNN TOOL EXECUTION"
Write-Host "================================="

Write-Host ""

Write-Host "Tool:"
Write-Host $Tool

Write-Host "Target:"
Write-Host $Target


if(!(Test-BFToolAvailable $Tool))
{

Write-Host "[!] Tool unavailable"

return [PSCustomObject]@{

Tool=$Tool

Target=$Target

Status="Unavailable"

Output=$null

}


}



Write-Host "[+] Tool detected"




switch($Tool.ToLower())
{


"nmap" {


$Command="nmap -sV $Target"

}



"rustscan" {


$Command="rustscan $Target"

}



"nuclei" {


$Command="nuclei -u http://$Target"

}



"nikto" {


$Command="nikto -host $Target"

}



default {


$Command="$Tool $Target"


}


}



Write-Host ""

Write-Host "Command:"
Write-Host $Command



try
{


$Output = Invoke-Expression $Command 2>&1



return [PSCustomObject]@{


Tool=$Tool

Target=$Target

Status="Completed"

Command=$Command

Output=$Output


}



}

catch
{


return [PSCustomObject]@{


Tool=$Tool

Target=$Target

Status="Failed"

Command=$Command

Output=$_.Exception.Message


}



}



}



Export-ModuleMember -Function Invoke-BFToolExecution,Test-BFToolAvailable