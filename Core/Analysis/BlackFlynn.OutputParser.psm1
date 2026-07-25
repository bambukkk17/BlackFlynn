# ==========================================
# BLACKFLYNN OUTPUT PARSER V1
# ==========================================


function Convert-BFToolOutput {


param(

[Parameter(Mandatory=$true)]
$ToolResult

)


Write-Host ""

Write-Host "================================="
Write-Host " BLACKFLYNN OUTPUT ANALYSIS"
Write-Host "================================="



$Evidence=@()



foreach($Line in $ToolResult.Output)
{


if($Line -match "445/tcp")
{

$Evidence += [PSCustomObject]@{

Category="Network"

Item="SMB Service"

Value="Port 445"

Risk="High"

Source=$ToolResult.Tool

}

}



elseif($Line -match "135/tcp")
{

$Evidence += [PSCustomObject]@{

Category="Network"

Item="RPC Service"

Value="Port 135"

Risk="Medium"

Source=$ToolResult.Tool

}

}



elseif($Line -match "80/tcp")
{

$Evidence += [PSCustomObject]@{

Category="Web"

Item="HTTP Service"

Value="Port 80"

Risk="Medium"

Source=$ToolResult.Tool

}

}



}



Write-Host ""

Write-Host "Evidence Found:"
Write-Host $Evidence.Count



return $Evidence


}


Export-ModuleMember -Function Convert-BFToolOutput