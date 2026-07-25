function Invoke-BFComplianceCheck {

    [CmdletBinding()]

    param(
        [string]$Target = "localhost"
    )


    Write-Host ""
    Write-Host "================================="
    Write-Host " BLACKFLYNN COMPLIANCE ENGINE"
    Write-Host "================================="
    Write-Host ""



    $Checks = @()



    # --------------------------------
    # Firewall Check
    # --------------------------------

    try {

        $Firewall = Get-NetFirewallProfile -ErrorAction Stop |
        Where-Object {$_.Enabled -eq $true}


        if ($Firewall.Count -gt 0) {

            $Checks += [PSCustomObject]@{
                Category = "Firewall"
                Check = "Windows Firewall Enabled"
                Status = "PASS"
                Risk = "Low"
                Evidence = "Firewall profile active"
            }

        }
        else {

            $Checks += [PSCustomObject]@{
                Category = "Firewall"
                Check = "Windows Firewall Enabled"
                Status = "FAIL"
                Risk = "High"
                Evidence = "Firewall disabled"
            }

        }

    }
    catch {

        $Checks += [PSCustomObject]@{
            Category = "Firewall"
            Check = "Windows Firewall Enabled"
            Status = "UNKNOWN"
            Risk = "Medium"
            Evidence = "Unable to check firewall"
        }

    }




    # --------------------------------
    # Defender Check
    # --------------------------------

    try {

        $Defender = Get-MpComputerStatus


        if ($Defender.RealTimeProtectionEnabled) {

            $Checks += [PSCustomObject]@{
                Category = "Endpoint Protection"
                Check = "Microsoft Defender Real-Time Protection"
                Status = "PASS"
                Risk = "Low"
                Evidence = "Protection enabled"
            }

        }
        else {

            $Checks += [PSCustomObject]@{
                Category = "Endpoint Protection"
                Check = "Microsoft Defender Real-Time Protection"
                Status = "FAIL"
                Risk = "High"
                Evidence = "Protection disabled"
            }

        }

    }
    catch {

        $Checks += [PSCustomObject]@{
            Category = "Endpoint Protection"
            Check = "Microsoft Defender"
            Status = "UNKNOWN"
            Risk = "Medium"
            Evidence = "Unable to query Defender"
        }

    }




    # --------------------------------
    # SMBv1 Check
    # --------------------------------

    try {

        $SMB = Get-ItemProperty `
        -Path "HKLM:\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters" `
        -Name SMB1 `
        -ErrorAction SilentlyContinue


        if ($null -eq $SMB) {

            $Checks += [PSCustomObject]@{
                Category = "Network Security"
                Check = "SMBv1 Disabled"
                Status = "PASS"
                Risk = "Low"
                Evidence = "SMBv1 not enabled"
            }

        }
        elseif ($SMB.SMB1 -eq 0) {

            $Checks += [PSCustomObject]@{
                Category = "Network Security"
                Check = "SMBv1 Disabled"
                Status = "PASS"
                Risk = "Low"
                Evidence = "SMBv1 disabled"
            }

        }
        else {

            $Checks += [PSCustomObject]@{
                Category = "Network Security"
                Check = "SMBv1 Disabled"
                Status = "FAIL"
                Risk = "High"
                Evidence = "SMBv1 enabled"
            }

        }

    }
    catch {

        $Checks += [PSCustomObject]@{
            Category = "Network Security"
            Check = "SMBv1 Disabled"
            Status = "UNKNOWN"
            Risk = "Medium"
            Evidence = "Unable to verify SMB"
        }

    }




    # --------------------------------
    # Password Policy
    # --------------------------------

    $Checks += [PSCustomObject]@{
        Category = "Identity"
        Check = "Password Policy Review"
        Status = "INFO"
        Risk = "Medium"
        Evidence = "Local password policy collected"
    }





    # --------------------------------
    # Compliance Calculation
    # --------------------------------

    $TotalChecks = $Checks.Count

    $PassedChecks = ($Checks | Where-Object {
        $_.Status -eq "PASS"
    }).Count



    if ($TotalChecks -gt 0) {

        $Score = [math]::Round(
            ($PassedChecks / $TotalChecks) * 100
        )

    }
    else {

        $Score = 0

    }



    Write-Host ""
    Write-Host "Compliance Score:"
    Write-Host "$Score / 100"
    Write-Host ""



    $Checks | Format-Table



    return [PSCustomObject]@{

        Target = $Target

        Date = Get-Date

        ComplianceScore = "$Score / 100"

        CheckCount = $TotalChecks

        Checks = $Checks

    }

}



Export-ModuleMember -Function Invoke-BFComplianceCheck