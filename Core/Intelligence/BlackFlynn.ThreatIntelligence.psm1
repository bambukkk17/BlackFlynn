# ==========================================
# BLACKFLYNN THREAT INTELLIGENCE ENGINE V1
# ==========================================


function Invoke-BFThreatCorrelation {


param(

    [Parameter(Mandatory=$true)]
    [object]$AttackSurface

)



Write-Host ""
Write-Host "================================="
Write-Host " BLACKFLYNN THREAT INTELLIGENCE"
Write-Host "================================="



$threats=@()



foreach($exposure in $AttackSurface.Exposures)
{


$category="Unknown"

$priority="Low"

$intel=""



switch -Regex ($exposure.Service)
{


"microsoft-ds|smb"
{

$category="SMB Exposure"

$priority="High"

$intel="Windows SMB attack surface"

break

}


"msrpc|rpc"
{

$category="RPC Exposure"

$priority="Medium"

$intel="Windows RPC service exposure"

break

}


"netbios"
{

$category="NetBIOS Exposure"

$priority="Medium"

$intel="Legacy network discovery exposure"

break

}


default
{

$category="Unknown Service"

$priority="Low"

$intel="Service requires review"

}



}



$threats += [PSCustomObject]@{


Asset=$AttackSurface.Asset

Port=$exposure.Port

Service=$exposure.Service

Threat=$category

Priority=$priority

Intelligence=$intel


}



}



$result=[PSCustomObject]@{


Asset=$AttackSurface.Asset

Generated=(Get-Date)

ThreatCount=$threats.Count

Threats=$threats


}



Write-Host ""
Write-Host "Threat Matches:"
Write-Host $threats.Count



return $result



}



function Export-BFThreatReport {


param(

[Parameter(Mandatory=$true)]
[object]$ThreatReport

)



$folder=".\Reports"


if(!(Test-Path $folder))
{
New-Item $folder -ItemType Directory | Out-Null
}



$file="$folder\ThreatIntelligence-$($ThreatReport.Asset).json"



$ThreatReport |
ConvertTo-Json -Depth 20 |
Set-Content $file



Write-Host ""
Write-Host "Threat Report:"
Write-Host $file



return $file



}



Export-ModuleMember `
-Function Invoke-BFThreatCorrelation,Export-BFThreatReport