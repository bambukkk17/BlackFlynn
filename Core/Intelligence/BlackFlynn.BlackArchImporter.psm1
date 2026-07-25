# ============================================================
# BLACK FLYNN BLACKARCH INTELLIGENCE IMPORTER
# Dual Inventory System
# ============================================================


$DatabasePath = ".\Database"



function Get-BFBlackArchInstalled {


Write-Host ""
Write-Host "================================="
Write-Host " BLACKARCH INSTALLED INVENTORY"
Write-Host "================================="
Write-Host ""


Write-Host "[+] Reading installed packages..."



$Packages = wsl -d archlinux bash -c "pacman -Q"



if(!$Packages)
{
    Write-Host "[!] Cannot read installed packages"
    return
}



$Tools = foreach($Package in $Packages)
{


$Name = ($Package -split "\s+")[0]


[PSCustomObject]@{

Name = $Name

Source = "BlackArch"

Status = "Installed"

}

}



Write-Host ""
Write-Host "Installed Tools:" $Tools.Count



return $Tools


}





function Get-BFBlackArchRepository {


Write-Host ""
Write-Host "================================="
Write-Host " BLACKARCH REPOSITORY INVENTORY"
Write-Host "================================="
Write-Host ""


Write-Host "[+] Reading BlackArch repository..."



$Packages = wsl -d archlinux bash -c "pacman -Sl blackarch"



if(!$Packages)
{
    Write-Host "[!] Cannot read repository"
    return
}



$Tools = foreach($Package in $Packages)
{


$Parts = $Package -split "\s+"



if($Parts.Count -ge 2)
{


[PSCustomObject]@{

Name = $Parts[1]

Repository = "BlackArch"

Status = "Available"

}

}


}



Write-Host ""
Write-Host "Repository Tools:" $Tools.Count



return $Tools


}





function Export-BFBlackArchInventory {



if(!(Test-Path $DatabasePath))
{
New-Item $DatabasePath -ItemType Directory -Force | Out-Null
}



$Installed = Get-BFBlackArchInstalled



$Installed |
ConvertTo-Json -Depth 5 |
Out-File "$DatabasePath\BlackArchInstalled.json" -Encoding UTF8



$Repository = Get-BFBlackArchRepository



$Repository |
ConvertTo-Json -Depth 5 |
Out-File "$DatabasePath\BlackArchRepository.json" -Encoding UTF8



Write-Host ""
Write-Host "================================="
Write-Host " BLACKARCH INVENTORY COMPLETE"
Write-Host "================================="

Write-Host ""
Write-Host "[+] Installed:"
Write-Host "$DatabasePath\BlackArchInstalled.json"

Write-Host ""

Write-Host "[+] Repository:"
Write-Host "$DatabasePath\BlackArchRepository.json"



}





function Search-BFBlackArchTool {


param(
[string]$Name
)



$File = "$DatabasePath\BlackArchRepository.json"



if(!(Test-Path $File))
{

Write-Host "[!] Repository inventory missing"
return

}



$Tools = Get-Content $File |
ConvertFrom-Json



$Tools |
Where-Object {
$_.Name -like "*$Name*"
}



}





Export-ModuleMember `
-Function `
Get-BFBlackArchInstalled,
Get-BFBlackArchRepository,
Export-BFBlackArchInventory,
Search-BFBlackArchTool