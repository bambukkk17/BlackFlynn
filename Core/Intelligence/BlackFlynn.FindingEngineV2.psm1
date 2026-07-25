# ==========================================
# BLACKFLYNN FINDING ENGINE V2
# ==========================================


function Invoke-BFFindingAnalysis {

param(

    [Parameter(Mandatory=$true)]
    [Array]$Evidence

)


Write-Host ""
Write-Host "================================="
Write-Host " BLACKFLYNN FINDING ENGINE V2"
Write-Host "================================="


$findings = @()



foreach($item in $Evidence)
{


    if(
        ($item.Port -eq 445) -or
        ($item.Service -match "smb|microsoft-ds")
    )
    {

        $findings += [PSCustomObject]@{

            Finding="SMB Exposure"

            Category="Network"

            Severity="High"

            CVSS=8.0

            Port=$item.Port

            Evidence=$item.Service

            Description="SMB service exposed on network"

            Recommendation="Restrict SMB access, review firewall rules and validate patching"

            Source="BlackFlynn Finding Engine"

        }


    }


    elseif(
        ($item.Port -eq 135) -or
        ($item.Service -match "rpc")
    )
    {

        $findings += [PSCustomObject]@{

            Finding="RPC Exposure"

            Category="Network"

            Severity="Medium"

            CVSS=6.5

            Port=$item.Port

            Evidence=$item.Service

            Description="Windows RPC service exposed"

            Recommendation="Restrict RPC exposure and review access controls"

            Source="BlackFlynn Finding Engine"

        }


    }



    elseif(
        $item.Service -match "http"
    )
    {

        $findings += [PSCustomObject]@{

            Finding="HTTP Exposure"

            Category="Web"

            Severity="Medium"

            CVSS=6.0

            Port=$item.Port

            Evidence=$item.Service

            Description="HTTP service discovered"

            Recommendation="Run web vulnerability assessment"

            Source="BlackFlynn Finding Engine"

        }


    }


}



Write-Host ""
Write-Host "Findings Generated:"
Write-Host $findings.Count



return $findings


}



Export-ModuleMember -Function Invoke-BFFindingAnalysis