# ============================================================
# BLACK FLYNN EXECUTION ENGINE
# Version: 0.2
#
# Includes Event Bus integration
# ============================================================


$ResultPath = ".\Database\Results"



function Initialize-BFExecutionEngine {


    if (!(Test-Path $ResultPath)) {

        New-Item `
        -Path $ResultPath `
        -ItemType Directory `
        -Force | Out-Null

    }

}





function Invoke-BFModule {


param(

[string]$Name

)



Initialize-BFExecutionEngine



Import-Module `
".\Core\ModuleSystem\BlackFlynn.ModuleRegistry.psm1" `
-Force



Import-Module `
".\Core\Communication\BlackFlynn.EventBus.psm1" `
-Force





$Modules = Get-BFModules



$Module = $Modules |
Where-Object {
    $_.Name -eq $Name
}



if(!$Module){

    Write-Host "[!] Module not found:" $Name
    return

}





if($Module.Status -ne "Enabled"){

    Write-Host "[!] Module disabled:" $Name
    return

}





Publish-BFEvent `
-Event "MODULE_STARTED" `
-Data @{
    Module=$Module.Name
    Tool=$Module.Tool
}





Write-Host ""
Write-Host "================================="
Write-Host " BLACK FLYNN EXECUTION ENGINE"
Write-Host "================================="

Write-Host "[+] Running:" $Module.Name





$ModuleScript = Join-Path `
$Module.Path `
"Module.ps1"





if(!(Test-Path $ModuleScript)){


Publish-BFEvent `
-Event "MODULE_FAILED" `
-Data @{
Module=$Module.Name
Reason="Missing Module.ps1"
}


return


}





try {


. $ModuleScript



$FunctionName = "Invoke-BF" +
($Module.Name -replace " ","")





if(Get-Command $FunctionName -ErrorAction SilentlyContinue){



$Output = & $FunctionName



}
else {


throw "Function not found $FunctionName"


}







$Result = [PSCustomObject]@{


Framework="BLACK FLYNN"

Module=$Module.Name

Tool=$Module.Tool

Status="Completed"

Output=$Output

Timestamp=(Get-Date)


}





$FileName = Join-Path `
$ResultPath `
($Module.Name.Replace(" ","_")+".json")





$Result |
ConvertTo-Json -Depth 20 |
Out-File $FileName





Publish-BFEvent `
-Event "MODULE_COMPLETED" `
-Data @{
Module=$Module.Name
Result=$FileName
}





Write-Host "[+] Completed"



}

catch {


Publish-BFEvent `
-Event "MODULE_FAILED" `
-Data @{
Module=$Module.Name
Error=$_.Exception.Message
}



Write-Host "[!] Failed"

}



}





Export-ModuleMember `
-Function Invoke-BFModule