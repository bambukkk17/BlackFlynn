# ============================================================
# BLACK FLYNN BLACKARCH BULK IMPORTER
# ============================================================


function Import-BFBlackArchCatalogue {


param(
[int]$Limit = 0
)



Write-Host ""
Write-Host "================================="
Write-Host " BLACK FLYNN BLACKARCH IMPORT"
Write-Host "================================="
Write-Host ""



$Packages = wsl -d archlinux pacman -Sl blackarch



if(!$Packages){

Write-Host "[!] BlackArch repository unavailable"
return

}



$Count = 0



foreach($Line in $Packages){


$Parts = $Line -split "\s+"



if($Parts.Count -ge 2){


$Tool = $Parts[1]



$Category="BlackArch"



Register-BFTool `
-Name $Tool `
-Category $Category `
-Source "BlackArch" `
-Description "BlackArch security tool"



$Count++



if($Limit -gt 0 -and $Count -ge $Limit){

break

}


}


}



Write-Host ""
Write-Host "Imported:" $Count
Write-Host ""

}



Export-ModuleMember -Function Import-BFBlackArchCatalogue