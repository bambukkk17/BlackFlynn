# ==========================================
# BLACKFLYNN AUTONOMOUS DECISION ENGINE
# ==========================================


function Invoke-BFAutoDecision {

param(
    [Parameter(Mandatory)]
    [array]$Evidence,

    [Parameter(Mandatory)]
    [array]$Tools
)


Write-Host ""
Write-Host "================================="
Write-Host " BLACKFLYNN AUTONOMOUS DECISION"
Write-Host "================================="


$recommendations = New-Object System.Collections.Generic.List[object]


foreach($item in $Evidence)
{

    $finding = $null


    if($item.Port -eq 445)
    {
        $finding = "SMB Exposure"
    }


    elseif($item.Port -eq 139)
    {
        $finding = "NetBIOS Exposure"
    }


    elseif($item.Port -eq 135)
    {
        $finding = "RPC Exposure"
    }


    if($finding)
    {

        Write-Host ""
        Write-Host "[+] Finding:"
        Write-Host $finding


        foreach($tool in $Tools)
        {

            if(
                $tool.Category -match "Network" -or
                $tool.Purpose -match "recon|network|SMB"
            )
            {

                $recommendations.Add(

                [PSCustomObject]@{

                    Finding = $finding

                    Tool = $tool.Name

                    Command = $tool.Command

                    Priority = "High"

                }

                )

            }

        }

    }

}


Write-Host ""
Write-Host "Recommendations:"
Write-Host $recommendations.Count


return $recommendations

}


Export-ModuleMember -Function Invoke-BFAutoDecision