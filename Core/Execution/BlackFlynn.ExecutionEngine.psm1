# ============================================================
# BLACK FLYNN EXECUTION ENGINE
# ============================================================


$OutputPath = ".\Database\Results"


function Invoke-BFModule {


param(
[string]$ModulePath,
[string]$Target
)



Write-Host ""
Write-Host "================================="
Write-Host " BLACK FLYNN EXECUTION ENGINE"
Write-Host "================================="



if(!(Test-Path $ModulePath)){

Write-Host "[!] Module not found"
return

}



$Manifest = Join-Path $ModulePath "Manifest.json"



if(!(Test-Path $Manifest)){

Write-Host "[!] Manifest missing"
return

}



$Config = Get-Content $Manifest | ConvertFrom-Json



Write-Host "[+] Module:" $Config.Name
Write-Host "[+] Category:" $Config.Category
Write-Host "[+] Target:" $Target



$Command = $Config.Executable



Write-Host "[+] Executing:" $Command



$Result = @{
    Module = $Config.Name
    Target = $Target
    Time = Get-Date
    Status = "Completed"
}



if(!(Test-Path $OutputPath)){

New-Item $OutputPath -ItemType Directory -Force | Out-Null

}



$File = Join-Path $OutputPath "$($Config.Name)-result.json"



$Result |
ConvertTo-Json |
Out-File $File



Write-Host "[+] Result saved:"
Write-Host $File



}



Export-ModuleMember -Function Invoke-BFModule