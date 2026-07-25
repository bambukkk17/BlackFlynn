# ==========================================
# BlackFlynn Knowledge Engine
# ==========================================


function Get-BFKnowledge {

param(
[string]$Tool
)


$Path = ".\Database\Intelligence\KnowledgeProfiles.json"


if(!(Test-Path $Path))
{
    Write-Host "[!] Missing KnowledgeProfiles.json" -ForegroundColor Red
    return
}


$Database = Get-Content $Path -Raw | ConvertFrom-Json


$Result = $Database | Where-Object {
    $_.Tool -eq $Tool
}


if(!$Result)
{
    Write-Host "[!] No knowledge profile found: $Tool" -ForegroundColor Yellow
    return
}


Write-Host ""
Write-Host "================================="
Write-Host " BLACKFLYNN KNOWLEDGE PROFILE"
Write-Host "================================="
Write-Host ""


$Result | Format-List

}


Export-ModuleMember -Function Get-BFKnowledge