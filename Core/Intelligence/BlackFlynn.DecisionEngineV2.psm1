# ==========================================
# BLACKFLYNN DECISION ENGINE V2
# ==========================================


function Invoke-BFToolDecisionV2 {


param(

$Findings

)


$Results=@()


foreach($Finding in $Findings)
{


$Knowledge = Get-BFFindingKnowledge $Finding.Finding



foreach($Tool in $Knowledge.Tools)
{


$Results += [PSCustomObject]@{

Finding=$Knowledge.Finding

Tool=$Tool

Priority=$Knowledge.Priority

Reason=$Knowledge.Reason

}

}


}



return $Results


}



Export-ModuleMember -Function Invoke-BFToolDecisionV2