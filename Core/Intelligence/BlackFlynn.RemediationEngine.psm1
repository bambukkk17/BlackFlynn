# ==========================================
# BLACKFLYNN REMEDIATION ENGINE
# ==========================================


function Invoke-BFRemediationAnalysis {


param(

    [Parameter(Mandatory=$true)]

    $Findings

)



$Remediation = @()



foreach($Finding in $Findings){



switch($Finding.Finding){



"SMB Exposure" {


$Commands = @(

"Review Windows Firewall"

"Disable SMBv1"

"Limit TCP 445 exposure"

)


$Priority="Immediate"


}



"RPC Exposure" {


$Commands=@(

"Restrict TCP 135"

"Review DCOM permissions"

"Audit remote administration"

)


$Priority="High"


}



"Endpoint Protection" {


$Commands=@(

"Update signatures"

"Verify Defender status"

)


$Priority="Low"


}



default {


$Commands=@()

$Priority="Low"


}



}



$Remediation += [PSCustomObject]@{

Finding=$Finding.Finding

Severity=$Finding.Severity

Action=$Finding.Recommendation

Commands=$Commands

Priority=$Priority


}



}



return $Remediation



}



Export-ModuleMember -Function Invoke-BFRemediationAnalysis