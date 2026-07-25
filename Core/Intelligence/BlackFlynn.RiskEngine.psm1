# ==========================================
# BlackFlynn Risk Engine v1
# ==========================================

function Invoke-BFRiskAssessment {

    param(
        [Parameter(Mandatory=$true)]
        [string]$Tool
    )


    $KnowledgePath = ".\Database\Intelligence\KnowledgeProfiles.json"


    if(!(Test-Path $KnowledgePath))
    {
        Write-Host "[!] KnowledgeProfiles.json not found" -ForegroundColor Red
        return
    }


    $Knowledge = Get-Content $KnowledgePath -Raw | ConvertFrom-Json


    $Profile = $Knowledge | Where-Object {
        $_.Tool -eq $Tool
    }


    if(!$Profile)
    {
        Write-Host "[!] No knowledge profile found for: $Tool" -ForegroundColor Yellow
        return
    }



    # Default scoring

    $Score = 0

    $Factors = @()



    foreach($Capability in $Profile.Capabilities)
    {

        switch -Wildcard ($Capability)
        {

            "*Enumeration*" {

                $Score += 20
                $Factors += "Enumeration Capability +20"

            }


            "*Privilege*" {

                $Score += 25
                $Factors += "Privilege Discovery +25"

            }


            "*ACL*" {

                $Score += 25
                $Factors += "Permission / ACL Analysis +25"

            }


            "*Attack*" {

                $Score += 20
                $Factors += "Attack Path Discovery +20"

            }


            "*Exploit*" {

                $Score += 25
                $Factors += "Exploitation Capability +25"

            }

        }

    }



    # Category based scoring

    switch($Profile.Category)
    {

        "Active Directory Security" {

            $Score += 10
            $Factors += "Active Directory Impact +10"

        }


        "Web Application Security" {

            $Score += 10
            $Factors += "Web Application Impact +10"

        }


        "Credential Security" {

            $Score += 15
            $Factors += "Credential Risk +15"

        }


        "Exploitation Framework" {

            $Score += 20
            $Factors += "Exploit Framework Risk +20"

        }

    }



    # Limit score

    if($Score -gt 100)
    {
        $Score = 100
    }



    # Severity

    if($Score -ge 90)
    {
        $Severity = "CRITICAL"
    }
    elseif($Score -ge 70)
    {
        $Severity = "HIGH"
    }
    elseif($Score -ge 40)
    {
        $Severity = "MEDIUM"
    }
    else
    {
        $Severity = "LOW"
    }



    Write-Host ""

    Write-Host "================================="
    Write-Host " BLACKFLYNN RISK ASSESSMENT"
    Write-Host "================================="

    Write-Host ""

    Write-Host "Tool:"
    Write-Host $Profile.Tool


    Write-Host ""

    Write-Host "Category:"
    Write-Host $Profile.Category


    Write-Host ""

    Write-Host "Risk Score:"
    Write-Host "$Score / 100"


    Write-Host ""

    Write-Host "Severity:"
    Write-Host $Severity


    Write-Host ""

    Write-Host "Risk Factors:"
    Write-Host ""


    foreach($Factor in $Factors)
    {
        Write-Host "[+] $Factor"
    }



    Write-Host ""

    Write-Host "Targets:"
    Write-Host ""


    foreach($Target in $Profile.Targets)
    {
        Write-Host "[+] $Target"
    }



    Write-Host ""

    Write-Host "Security Recommendations:"
    Write-Host ""



    switch($Severity)
    {

        "CRITICAL" {

            Write-Host "[+] Immediate security review required"
            Write-Host "[+] Monitor usage and privileged access"

        }


        "HIGH" {

            Write-Host "[+] Review permissions"
            Write-Host "[+] Monitor suspicious activity"

        }


        "MEDIUM" {

            Write-Host "[+] Standard monitoring recommended"

        }


        "LOW" {

            Write-Host "[+] Normal security monitoring"

        }

    }



    Write-Host ""

    Write-Host "================================="
    Write-Host " RISK COMPLETE"
    Write-Host "================================="

}



Export-ModuleMember -Function Invoke-BFRiskAssessment