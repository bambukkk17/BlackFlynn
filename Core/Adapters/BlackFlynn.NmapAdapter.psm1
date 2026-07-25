# ==========================================
# BLACKFLYNN NMAP ADAPTER V2
# ==========================================


function Invoke-BFNmap {

param(

    [Parameter(Mandatory=$true)]
    [string]$Target

)


Write-Host ""
Write-Host "================================="
Write-Host " BLACKFLYNN NMAP ADAPTER"
Write-Host "================================="


if(!(Get-Command nmap -ErrorAction SilentlyContinue))
{
    throw "Nmap executable not found"
}


$command = "nmap -sV $Target"


Write-Host "[+] Running:"
Write-Host $command


$output = & nmap -sV $Target 2>&1



$evidence=@()


foreach($line in $output)
{

if($line -match "(\d+)/tcp\s+open\s+(\S+)")
{

$parts=$line -split "\s+"

$evidence += [PSCustomObject]@{

Category="Network"

Port=$parts[0]

Service=$parts[2]

Source="nmap"

Target=$Target

}

}

}



return [PSCustomObject]@{

Tool="nmap"

Target=$Target

Status="Completed"

Command=$command

Evidence=$evidence

Output=$output


}



}



Export-ModuleMember -Function Invoke-BFNmap