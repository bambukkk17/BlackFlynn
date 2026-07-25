# ==========================================
# BLACKFLYNN EVIDENCE CORRELATION ENGINE V2
# ==========================================


function Invoke-BFEvidenceCorrelationV2 {


param(

    [Parameter(Mandatory=$true)]
    [Array]$Evidence

)



Write-Host ""
Write-Host "================================="
Write-Host " BLACKFLYNN EVIDENCE CORRELATION V2"
Write-Host "================================="



$findings=@()



foreach($item in $Evidence)
{


$port = $item.Port
$service = $item.Service


#
# SMB Detection
#

if(
$port -match "445" -or
$service -match "microsoft-ds"
)
{


$findings += [PSCustomObject]@{


Finding="SMB Exposure"

Category="Network"

Severity="High"

Confidence=90

EvidenceSource=$item.Source

Target=$item.Target

Port=$port

Recommendation="Review SMB exposure, firewall rules and SMB configuration"


}


}



#
# RPC Detection
#

elseif(
$port -match "135" -or
$service -match "msrpc"
)
{


$findings += [PSCustomObject]@{


Finding="RPC Exposure"

Category="Network"

Severity="Medium"

Confidence=80

EvidenceSource=$item.Source

Target=$item.Target

Port=$port

Recommendation="Restrict RPC exposure and review access controls"


}


}



#
# NetBIOS
#

elseif(
$port -match "139"
)
{


$findings += [PSCustomObject]@{


Finding="NetBIOS Exposure"

Category="Network"

Severity="Medium"

Confidence=80

EvidenceSource=$item.Source

Target=$item.Target

Port=$port

Recommendation="Disable legacy NetBIOS where possible"


}


}



}



Write-Host ""
Write-Host "Findings Generated:"
Write-Host $findings.Count



return $findings



}



Export-ModuleMember -Function Invoke-BFEvidenceCorrelationV2