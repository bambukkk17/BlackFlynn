# ==========================================
# BlackFlynn Attack Surface Engine v2
# ==========================================


function Invoke-BFAttackSurface {

param(
    [string]$Target="localhost"
)



$ResultsPath = ".\Database\Results"


Write-Host ""

Write-Host "================================="
Write-Host " BLACKFLYNN ATTACK SURFACE v2"
Write-Host "================================="

Write-Host ""

Write-Host "Asset:"
Write-Host $Target



$Services = @()



# ==========================================
# Load Nmap XML
# ==========================================

$NmapFiles = Get-ChildItem $ResultsPath -Filter "*.xml" -ErrorAction SilentlyContinue



foreach($File in $NmapFiles)
{

    try
    {

        [xml]$Nmap = Get-Content $File.FullName


        foreach($Port in $Nmap.nmaprun.host.ports.port)
        {


            $ServiceName = $Port.service.name

            $PortID = [int]$Port.portid


            if($ServiceName)
            {


                $Services += [PSCustomObject]@{

                    Port=$PortID

                    Service=$ServiceName

                }


            }

        }


    }

    catch
    {

    }

}



Write-Host ""

Write-Host "Services Detected:"
Write-Host ""



$TotalRisk = 0

$High = 0

$Medium = 0

$Critical = 0



foreach($Service in $Services)
{


$Risk="LOW"

$Threat="Unknown"

$Mitre=""



switch($Service.Port)
{


135 {

$Risk="MEDIUM"
$Threat="Windows Remote Administration"
$Mitre="T1021"

$TotalRisk+=20
$Medium++

}



445 {

$Risk="HIGH"
$Threat="SMB Lateral Movement"
$Mitre="T1021.002"

$TotalRisk+=40
$High++

}



3389 {

$Risk="HIGH"
$Threat="Remote Desktop Exposure"
$Mitre="T1021.001"

$TotalRisk+=40
$High++

}



22 {

$Risk="MEDIUM"
$Threat="SSH Remote Access"
$Mitre="T1021.004"

$TotalRisk+=20
$Medium++

}



80 {

$Risk="MEDIUM"
$Threat="Web Application Exposure"
$Mitre="T1190"

$TotalRisk+=20
$Medium++

}



443 {

$Risk="MEDIUM"
$Threat="HTTPS Application Exposure"
$Mitre="T1190"

$TotalRisk+=20
$Medium++

}



3306 {

$Risk="HIGH"
$Threat="Database Exposure"
$Mitre="T1190"

$TotalRisk+=40
$High++

}



default {

$Risk="LOW"

$TotalRisk+=5

}



}



Write-Host "[+] $($Service.Service)"

Write-Host "    Port:"
Write-Host "    $($Service.Port)"

Write-Host ""

Write-Host "    Risk:"
Write-Host "    $Risk"

Write-Host ""

Write-Host "    Threat:"
Write-Host "    $Threat"

Write-Host ""

Write-Host "    MITRE:"
Write-Host "    $Mitre"


Write-Host ""



}



# ==========================================
# Exposure Score
# ==========================================


if($TotalRisk -gt 100)
{
    $TotalRisk=100
}



if($TotalRisk -ge 80)
{
    $Exposure="CRITICAL"
}
elseif($TotalRisk -ge 50)
{
    $Exposure="HIGH"
}
elseif($TotalRisk -ge 25)
{
    $Exposure="MEDIUM"
}
else
{
    $Exposure="LOW"
}



Write-Host ""

Write-Host "Exposure Summary:"
Write-Host ""

Write-Host "Critical Services:"
Write-Host $Critical

Write-Host ""

Write-Host "High Risk:"
Write-Host $High

Write-Host ""

Write-Host "Medium Risk:"
Write-Host $Medium



Write-Host ""

Write-Host "Attack Surface Score:"
Write-Host "$TotalRisk / 100"



Write-Host ""

Write-Host "Security Priority:"
Write-Host $Exposure



Write-Host ""

Write-Host "Recommendations:"
Write-Host ""



if($High -gt 0)
{

Write-Host "[+] Restrict high-risk services"

Write-Host "[+] Review firewall rules"

Write-Host "[+] Audit authentication activity"

}



Write-Host "[+] Patch vulnerable software"

Write-Host "[+] Monitor suspicious connections"



Write-Host ""

Write-Host "================================="
Write-Host " ATTACK SURFACE v2 COMPLETE"
Write-Host "================================="



}



Export-ModuleMember -Function Invoke-BFAttackSurface