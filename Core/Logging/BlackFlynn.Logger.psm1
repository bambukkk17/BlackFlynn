$LogPath = ".\Logs\BlackFlynn.log"



function Initialize-BFLogger {


    if(!(Test-Path ".\Logs")){

        New-Item ".\Logs" -ItemType Directory | Out-Null

    }


    if(!(Test-Path $LogPath)){

        New-Item $LogPath -ItemType File | Out-Null

    }


}



function Write-BFLog {


    param(
        [Parameter(Mandatory)]
        [string]$Message
    )


    Initialize-BFLogger


    $Entry = "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') | $Message"


    Add-Content `
    -Path $LogPath `
    -Value $Entry


}



Export-ModuleMember -Function Write-BFLog,Initialize-BFLogger