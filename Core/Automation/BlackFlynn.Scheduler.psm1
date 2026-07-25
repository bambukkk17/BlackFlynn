function Invoke-BFScheduledScan {

param(
    [string]
    $Target="localhost"
)


Write-Host ""

Write-Host "================================="

Write-Host " BLACKFLYNN AUTOMATED SECURITY SCAN "

Write-Host "================================="

Write-Host ""



Write-Host "[+] Starting Enterprise Pipeline..."



if(Get-Command Invoke-BFEnterpriseReport -ErrorAction SilentlyContinue)
{

$Enterprise = Invoke-BFEnterpriseReport -Target $Target

}

else

{

throw "Enterprise Pipeline not loaded"

}



Write-Host ""

Write-Host "[+] Saving Scan History..."



if(Get-Command Add-BFScanHistory -ErrorAction SilentlyContinue)
{

Add-BFScanHistory -EnterpriseReport $Enterprise

}



Write-Host ""

Write-Host "[+] Generating Executive Dashboard..."



if(Get-Command New-BFExecutiveDashboard -ErrorAction SilentlyContinue)
{

New-BFExecutiveDashboard -EnterpriseReport $Enterprise

}



Write-Host ""

Write-Host "================================="

Write-Host " AUTOMATED SCAN COMPLETE "

Write-Host "================================="



return $Enterprise


}





function New-BFScheduledTask {


param(

[string]
$TaskName="BlackFlynn Daily Security Scan",

[string]
$Time="02:00"

)



$Action = New-ScheduledTaskAction `

-Execute "powershell.exe" `

-Argument "-Command `"Invoke-BFScheduledScan`""


$Trigger = New-ScheduledTaskTrigger `

-Daily `

-At $Time



Register-ScheduledTask `

-TaskName $TaskName `

-Action $Action `

-Trigger $Trigger `

-Force



Write-Host ""

Write-Host "Scheduled Task Created:"
Write-Host $TaskName



}





Export-ModuleMember -Function Invoke-BFScheduledScan,New-BFScheduledTask