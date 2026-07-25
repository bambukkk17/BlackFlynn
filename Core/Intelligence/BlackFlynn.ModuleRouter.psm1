# ==========================================
# BLACKFLYNN MODULE INTELLIGENCE ROUTER V1
# ==========================================


function Invoke-BFModuleRouting {


param(

    [Parameter(Mandatory=$true)]
    [Array]$Findings,

    [Parameter(Mandatory=$true)]
    [Array]$Tools

)



Write-Host ""
Write-Host "================================="
Write-Host " BLACKFLYNN MODULE ROUTER V1"
Write-Host "================================="



$recommendations=@()



foreach($finding in $Findings)
{


    switch -Wildcard ($finding.Finding)
    {


        "*SMB*"
        {


            $selected=@(
                "nmap",
                "enum4linux",
                "smbclient",
                "nuclei"
            )


            foreach($tool in $selected)
            {

                $match =
                $Tools |
                Where-Object {
                    $_.Tool -eq $tool -or
                    $_.Name -eq $tool
                }


                if($match)
                {

                    $recommendations += [PSCustomObject]@{

                    Finding=$finding.Finding

                    Tool=$tool

                    Capability="SMB enumeration and validation"

                    Reason="SMB service exposure detected"

                    Priority=$finding.Severity


                    }

                }


            }


        }



        "*RPC*"
        {


            $selected=@(
                "nmap",
                "rpcclient",
                "enum4linux"
            )


            foreach($tool in $selected)
            {


                $match =
                $Tools |
                Where-Object {
                    $_.Tool -eq $tool -or
                    $_.Name -eq $tool
                }



                if($match)
                {


                    $recommendations += [PSCustomObject]@{


                    Finding=$finding.Finding

                    Tool=$tool

                    Capability="RPC enumeration"

                    Reason="RPC exposure detected"

                    Priority=$finding.Severity


                    }


                }


            }


        }



        "*HTTP*"
        {


            $selected=@(
                "nmap",
                "nikto",
                "nuclei",
                "gobuster"
            )



            foreach($tool in $selected)
            {

                $match =
                $Tools |
                Where-Object {
                    $_.Tool -eq $tool -or
                    $_.Name -eq $tool
                }


                if($match)
                {


                    $recommendations += [PSCustomObject]@{


                    Finding=$finding.Finding

                    Tool=$tool

                    Capability="Web enumeration"

                    Reason="HTTP service discovered"

                    Priority=$finding.Severity


                    }


                }


            }


        }



    }


}



Write-Host ""
Write-Host "Recommendations:"
Write-Host $recommendations.Count



return $recommendations



}



Export-ModuleMember -Function Invoke-BFModuleRouting