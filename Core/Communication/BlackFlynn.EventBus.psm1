# ============================================================
# BLACK FLYNN EVENT BUS
# Version: 0.2
#
# Central communication layer
# ============================================================


$EventPath = ".\Database\Events\EventHistory.json"



function Initialize-BFEventBus {


    if (!(Test-Path ".\Database\Events")) {

        New-Item `
        ".\Database\Events" `
        -ItemType Directory `
        -Force | Out-Null

    }


    if (!(Test-Path $EventPath)) {


        @() |
        ConvertTo-Json |
        Out-File $EventPath


    }

}





function Publish-BFEvent {


param(

[string]$EventName,

[object]$Data

)



Initialize-BFEventBus



if((Get-Content $EventPath).Length -gt 0){


    $History = @(Get-Content $EventPath |
    ConvertFrom-Json)


}
else {


    $History = @()


}





$NewEvent = [PSCustomObject]@{


Event=$Event

Data=$Data

Timestamp=(Get-Date -Format "yyyy-MM-dd HH:mm:ss")


}



$History = @($History) + @($NewEvent)



$History |
ConvertTo-Json -Depth 20 |
Out-File $EventPath



Write-Host "[EVENT]" $Event



}





function Get-BFEvents {


Initialize-BFEventBus



return @(Get-Content $EventPath |
ConvertFrom-Json)


}





Export-ModuleMember `
-Function `
Publish-BFEvent,
Get-BFEvents