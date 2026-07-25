# ==========================================
# BLACKFLYNN NMAP ADAPTER V2
# ==========================================


function Invoke-BFNmap {

    [CmdletBinding()]

    param(

        [Parameter(Mandatory=$true)]
        [string]$Target

    )


    Write-Host ""

    Write-Host "================================="
    Write-Host " BLACKFLYNN NMAP ADAPTER"
    Write-Host "================================="

    Write-Host ""

    Write-Host "Target:"
    Write-Host $Target

    Write-Host ""


    # Check Nmap

    $Nmap = Get-Command nmap -ErrorAction SilentlyContinue


    if(!$Nmap)
    {

        return [PSCustomObject]@{

            Tool="nmap"

            Target=$Target

            Status="Unavailable"

            Evidence=@()

            RawOutput="Nmap not installed"

        }

    }


    $Command = "nmap -sV $Target"


    Write-Host "[+] Running:"
    Write-Host $Command

    Write-Host ""


    try
    {

        $Output = Invoke-Expression $Command 2>&1



        $Evidence = @()



        foreach($Line in $Output)
        {


            if($Line -match "^(\d+)\/tcp\s+open\s+(.+)$")
            {


                $Port = $Matches[1]

                $Service = $Matches[2]


                $Evidence += [PSCustomObject]@{

                    Category="Network"

                    Port=$Port

                    Service=$Service.Trim()

                    Source="nmap"

                    Target=$Target

                }


            }


        }



        Write-Host ""

        Write-Host "Ports Found:"
        Write-Host $Evidence.Count



        return [PSCustomObject]@{


            Tool="nmap"

            Target=$Target

            Status="Completed"

            Command=$Command

            Evidence=$Evidence

            RawOutput=$Output


        }



    }

    catch
    {


        return [PSCustomObject]@{


            Tool="nmap"

            Target=$Target

            Status="Failed"

            Error=$_.Exception.Message

            Evidence=@()


        }


    }


}



Export-ModuleMember -Function Invoke-BFNmap