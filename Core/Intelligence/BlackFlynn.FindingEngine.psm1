# ==========================================
# BLACKFLYNN FINDING ENGINE
# ==========================================


function Invoke-BFFindingAnalysis {


param(

    [Parameter(Mandatory=$true)]

    $Evidence

)



$Findings = @()



foreach($Item in $Evidence){


    if(
        $Item.Item -eq "Listening Port" -and
        $Item.Value -eq 445
    ){


        $Findings += [PSCustomObject]@{

            Finding = "SMB Exposure"

            Severity = "High"

            Risk = "Potential lateral movement"

            MITRE = "T1021.002"

            Evidence = "TCP Port 445 listening"

            Recommendation = "Restrict SMB access and review firewall rules"

        }


    }



    if(
        $Item.Item -eq "Listening Port" -and
        $Item.Value -eq 135
    ){


        $Findings += [PSCustomObject]@{

            Finding = "RPC Exposure"

            Severity = "Medium"

            Risk = "Remote administration exposure"

            MITRE = "T1021"

            Evidence = "TCP Port 135 listening"

            Recommendation = "Limit RPC exposure"

        }


    }



    if(
        $Item.Item -eq "Antivirus"
    ){


        $Findings += [PSCustomObject]@{

            Finding = "Endpoint Protection"

            Severity = "Informational"

            Risk = "Protection Enabled"

            MITRE = "N/A"

            Evidence = "Windows Defender"

            Recommendation = "Maintain security signatures"

        }


    }


}



return $Findings



}



Export-ModuleMember -Function Invoke-BFFindingAnalysis