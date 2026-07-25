# ============================================================
# BLACK FLYNN TOOL ADAPTER ENGINE
# ============================================================


$Adapters = @{}



function Register-BFAdapter {


param(
[string]$Tool,
[scriptblock]$Handler
)


$Adapters[$Tool.ToLower()] = $Handler


Write-Host "[+] Adapter Registered:" $Tool

}





function Invoke-BFToolAdapter {


param(
[string]$Tool,
[string]$Target
)



$key = $Tool.ToLower()



if(!$Adapters.ContainsKey($key)){

Write-Host "[!] No adapter found for:" $Tool
return

}



Write-Host "[+] Running Adapter:" $Tool



& $Adapters[$key] $Target



}





function Get-BFAdapters {


$Adapters.Keys

}





Export-ModuleMember `
-Function `
Register-BFAdapter,
Invoke-BFToolAdapter,
Get-BFAdapters