function Get-BlackFlynnModules {


$ModulePath = ".\Modules"


if(!(Test-Path $ModulePath)){

return @()

}


$Modules = Get-ChildItem `
-Path $ModulePath `
-Recurse `
-Filter "*.psm1"



return $Modules


}



Export-ModuleMember -Function Get-BlackFlynnModules