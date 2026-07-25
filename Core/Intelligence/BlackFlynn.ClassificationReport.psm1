function Get-BFClassificationReport {

    $DatabasePath = ".\Database\Intelligence\ToolProfiles.json"

    if (-not (Test-Path $DatabasePath)) {
        Write-Host "[!] Tool intelligence database missing" -ForegroundColor Red
        return
    }


    $Tools = Get-Content $DatabasePath -Raw | ConvertFrom-Json


    Write-Host ""
    Write-Host "================================="
    Write-Host " BLACKFLYNN CLASSIFICATION REPORT"
    Write-Host "================================="
    Write-Host ""


    Write-Host "[+] Total Tools:" $Tools.Count


    $Classified = $Tools | Where-Object {

        $_.Category -and
        $_.Category -ne "BlackArch"

    }


    $Unclassified = $Tools.Count - $Classified.Count


    Write-Host ""
    Write-Host "[+] Classified:" $Classified.Count -ForegroundColor Green
    Write-Host "[+] Unclassified:" $Unclassified -ForegroundColor Yellow


    Write-Host ""
    Write-Host "========= CATEGORY BREAKDOWN ========="
    Write-Host ""


    $Tools |
    Group-Object Category |
    Sort-Object Count -Descending |
    Format-Table Name,Count -AutoSize


    Write-Host ""
    Write-Host "================================="
    Write-Host " REPORT COMPLETE"
    Write-Host "================================="

}



Export-ModuleMember -Function Get-BFClassificationReport