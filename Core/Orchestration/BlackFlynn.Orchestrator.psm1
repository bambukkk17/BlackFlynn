# ============================================================
# BLACK FLYNN ASSESSMENT ORCHESTRATOR
# ============================================================


function Invoke-BFAssessment {


param(
[string]$Target = "127.0.0.1"
)



Write-Host ""
Write-Host "================================="
Write-Host " BLACK FLYNN ASSESSMENT"
Write-Host "================================="
Write-Host ""


Write-Host "[+] Target:" $Target



#
# 1. Run registered modules
#

Write-Host ""
Write-Host "[+] Loading Modules..."



$Modules = Get-BFModules



foreach($Module in $Modules){


Write-Host ""
Write-Host "[+] Executing:" $Module.Name



try{


Invoke-BFModule `
-ModulePath $Module.Path `
-Target $Target


}
catch{

Write-Host "[!] Module failed:" $Module.Name

}


}



#
# 2. Evidence Collection
#

Write-Host ""
Write-Host "[+] Collecting Evidence"



try{

Import-BFNmapEvidence

}
catch{

Write-Host "[!] Evidence collection skipped"

}




#
# 3. Risk Analysis
#

Write-Host ""
Write-Host "[+] Running Risk Analysis"



try{

Invoke-BFRiskAnalysis

}
catch{

Write-Host "[!] Risk engine unavailable"

}




#
# 4. Reporting
#

Write-Host ""
Write-Host "[+] Generating Reports"



try{

New-BFHTMLReport

Export-BFJSONReport

Export-BFCSVReport


}
catch{

Write-Host "[!] Reporting failed"

}



Write-Host ""
Write-Host "================================="
Write-Host " ASSESSMENT COMPLETE"
Write-Host "================================="



}



Export-ModuleMember `
-Function Invoke-BFAssessment