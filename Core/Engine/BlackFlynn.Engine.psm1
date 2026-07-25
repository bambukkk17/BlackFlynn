Import-Module ".\Core\Logging\BlackFlynn.Logger.psm1"
Import-Module ".\Core\Configuration\BlackFlynn.Config.psm1"
Import-Module ".\Core\Communication\BlackFlynn.EventBus.psm1"
Import-Module ".\Core\ModuleSystem\BlackFlynn.ModuleLoader.psm1"


function Start-BlackFlynn {


Clear-Host


Write-Host "
=================================
 BLACK FLYNN SECURITY GRID
=================================
"


Write-BFLog "BLACK FLYNN STARTING"


$config = Get-BFConfig


Write-Host "[+] Configuration Engine Online"


Initialize-BFLogger

Write-Host "[+] Logging Engine Online"



Publish-BFEvent `
-EventName "CORE_STARTED" `
-Data $config


Write-Host "[+] Event Bus Online"



$Modules = Get-BlackFlynnModules


Write-Host "[+] Module System Ready"


Write-Host "[+] Intelligence Grid Ready"



Write-Host ""

Write-Host "Environment:"
Write-Host $config.Environment


Write-Host ""

Write-Host "Modules Loaded:"
Write-Host $Modules.Count



Write-Host ""

Write-Host "GRID STATUS: ONLINE"


}



Export-ModuleMember -Function Start-BlackFlynn