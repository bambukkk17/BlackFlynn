# ==========================================
# BLACKFLYNN DISCOVERY ENGINE V4.1
# Enterprise Runspace Scanner
# PowerShell 5.1 Compatible
# ==========================================


function Invoke-BFDiscovery {

param(

    [Parameter(Mandatory=$true)]
    [string]$Network,

    [int]$ThrottleLimit = 40

)


Write-Host ""
Write-Host "================================="
Write-Host " BLACKFLYNN DISCOVERY ENGINE V4.1"
Write-Host "================================="
Write-Host ""

Write-Host "Network:"
Write-Host $Network

Write-Host ""



$BaseIP = $Network -replace "/\d+$",""


$Parts = $BaseIP.Split(".")


$Prefix = "$($Parts[0]).$($Parts[1]).$($Parts[2])"



$IPs = New-Object System.Collections.ArrayList


foreach($i in 1..254)
{
    [void]$IPs.Add("$Prefix.$i")
}



Write-Host "[+] Starting parallel discovery..."
Write-Host "[+] Workers: $ThrottleLimit"



$RunspacePool = [runspacefactory]::CreateRunspacePool(
    1,
    $ThrottleLimit
)


$RunspacePool.Open()



$Jobs = New-Object System.Collections.ArrayList



foreach($IP in $IPs)
{


    $PowerShell = [powershell]::Create()


    $PowerShell.RunspacePool = $RunspacePool



    [void]$PowerShell.AddScript({

        param($Address)



        if(
            Test-Connection `
            -ComputerName $Address `
            -Count 1 `
            -Quiet `
            -ErrorAction SilentlyContinue
        )
        {


            try
            {

                $Hostname = (
                    [System.Net.Dns]::GetHostEntry($Address)
                ).HostName

            }

            catch
            {

                $Hostname = "Unknown"

            }



            return [PSCustomObject]@{

                IPAddress = $Address

                Hostname = $Hostname

                Status = "Online"

                Discovered = Get-Date

            }


        }


    })


    [void]$PowerShell.AddArgument($IP)



    $JobObject = [PSCustomObject]@{

        Pipe = $PowerShell

        Handle = $PowerShell.BeginInvoke()

    }



    [void]$Jobs.Add($JobObject)


}




$Results = New-Object System.Collections.ArrayList



while($Jobs.Count -gt 0)
{


    foreach($Job in @($Jobs))
    {


        if($Job.Handle.IsCompleted)
        {


            try
            {


                $Output = $Job.Pipe.EndInvoke(
                    $Job.Handle
                )


                if($Output)
                {

                    foreach($Item in $Output)
                    {

                        [void]$Results.Add($Item)


                        Write-Host ""
                        Write-Host "[+] HOST FOUND"
                        Write-Host "IP:"
                        Write-Host $Item.IPAddress

                        Write-Host "Hostname:"
                        Write-Host $Item.Hostname

                    }


                }


            }

            catch
            {

            }



            $Job.Pipe.Dispose()


            [void]$Jobs.Remove($Job)


        }


    }



    Start-Sleep -Milliseconds 200


}




$RunspacePool.Close()

$RunspacePool.Dispose()



Write-Host ""

Write-Host "================================="
Write-Host " DISCOVERY COMPLETE"
Write-Host "================================="

Write-Host ""

Write-Host "Hosts Found:"
Write-Host $Results.Count



return $Results


}





Export-ModuleMember -Function Invoke-BFDiscovery