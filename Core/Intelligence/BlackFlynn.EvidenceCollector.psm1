# ==========================================
# BLACKFLYNN EVIDENCE COLLECTOR ENGINE
# ==========================================


function Invoke-BFEvidenceCollector {

    [CmdletBinding()]

    param(
        [Parameter(Mandatory=$true)]
        [string]$Target
    )


    Write-Host ""
    Write-Host "================================="
    Write-Host " BLACKFLYNN EVIDENCE COLLECTOR"
    Write-Host "================================="
    Write-Host ""

    Write-Host "Target:"
    Write-Host $Target
    Write-Host ""


    $Evidence = @()



    # System Information

    try {

        $OS = Get-CimInstance Win32_OperatingSystem


        $Evidence += [PSCustomObject]@{

            Category = "System"

            Item = "Operating System"

            Value = $OS.Caption

            Risk = "Information"

        }

    }
    catch {}



    # Network Listening Ports

    try {

        $Ports = Get-NetTCPConnection -State Listen


        foreach($Port in $Ports) {

            $Risk = "Low"


            if($Port.LocalPort -eq 445) {
                $Risk = "High"
            }


            if($Port.LocalPort -eq 135) {
                $Risk = "Medium"
            }


            $Evidence += [PSCustomObject]@{

                Category = "Network"

                Item = "Listening Port"

                Value = $Port.LocalPort

                Risk = $Risk

            }

        }

    }
    catch {}




    # Running Services

    try {

        $Services = Get-Service |
        Where-Object {$_.Status -eq "Running"} |
        Select-Object -First 20


        foreach($Service in $Services) {


            $Evidence += [PSCustomObject]@{

                Category = "Service"

                Item = $Service.Name

                Value = "Running"

                Risk = "Low"

            }


        }

    }
    catch {}




    # Antivirus

    try {


        $Defender = Get-MpComputerStatus


        if($Defender) {


            $Evidence += [PSCustomObject]@{

                Category = "Security"

                Item = "Antivirus"

                Value = "Windows Defender"

                Risk = "Information"

            }

        }

    }
    catch {}




    Write-Host ""
    Write-Host "Evidence Count:"
    Write-Host $Evidence.Count


    return $Evidence

}



Export-ModuleMember -Function Invoke-BFEvidenceCollector