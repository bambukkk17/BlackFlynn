# ============================================================
# BLACK FLYNN RISK INTELLIGENCE ENGINE
# ============================================================


$FindingPath = ".\Database\Findings"



function Get-BFRiskLevel {


param(
[string]$Title
)


$t = $Title.ToLower()



switch -Regex ($t)
{

"445|smb|rdp|3389" {
return @{
    Severity="High"
    Score=8.0
    Priority="Immediate Review"
}
}


"http|80|443" {
return @{
    Severity="Medium"
    Score=5.0
    Priority="Review"
}
}


"ssh|22" {
return @{
    Severity="Low"
    Score=3.0
    Priority="Monitor"
}
}


default {
return @{
    Severity="Information"
    Score=1.0
    Priority="Informational"
}
}


}


}





function Invoke-BFRiskAnalysis {



$Files = Get-ChildItem $FindingPath -Filter "*.json"



foreach($File in $Files){



$Finding = Get-Content $File |
ConvertFrom-Json



$Risk = Get-BFRiskLevel $Finding.Title



$Finding |
Add-Member `
-MemberType NoteProperty `
-Name RiskSeverity `
-Value $Risk.Severity `
-Force



$Finding |
Add-Member `
-MemberType NoteProperty `
-Name CVSS `
-Value $Risk.Score `
-Force



$Finding |
Add-Member `
-MemberType NoteProperty `
-Name Priority `
-Value $Risk.Priority `
-Force



$Finding |
ConvertTo-Json -Depth 5 |
Set-Content $File



Write-Host "[+] Risk Analysed:" $Finding.Title



}



}





Export-ModuleMember `
-Function Invoke-BFRiskAnalysis