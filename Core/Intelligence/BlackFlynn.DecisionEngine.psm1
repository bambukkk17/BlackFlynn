# ==========================================
# BLACKFLYNN DECISION ENGINE V1
# ==========================================


function Invoke-BFToolDecision {


param(

[Parameter(Mandatory=$true)]
$Findings,

[Parameter(Mandatory=$true)]
$Tools

)



Write-Host ""

Write-Host "================================="
Write-Host " BLACKFLYNN DECISION ENGINE"
Write-Host "================================="

Write-Host ""



$Recommendations=@()



foreach($Finding in $Findings)
{


$RequiredCapability=""



switch -Regex ($Finding.Finding)
{


"SMB"
{
$RequiredCapability="Network reconnaissance"
break
}


"RPC"
{
$RequiredCapability="Network reconnaissance"
break
}


"Web"
{
$RequiredCapability="Web application testing"
break
}


"Credential"
{
$RequiredCapability="Credential testing"
break
}


"Vulnerability"
{
$RequiredCapability="Vulnerability scanning"
break
}


}



if($RequiredCapability)
{


$MatchedTools=$Tools |
Where-Object {
$_.Capability -eq $RequiredCapability
} |
Select-Object -First 5



foreach($Tool in $MatchedTools)
{


$Recommendations += [PSCustomObject]@{

Finding=$Finding.Finding

Tool=$Tool.Name

Capability=$Tool.Capability

Reason=$Tool.EvidenceType

Priority=$Tool.Priority

}


}



}



}



return $Recommendations


}



Export-ModuleMember -Function Invoke-BFToolDecision