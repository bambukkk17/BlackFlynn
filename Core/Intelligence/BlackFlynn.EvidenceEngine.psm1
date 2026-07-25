# ==========================================
# BlackFlynn Evidence Engine
# ==========================================

function Invoke-BFEvidenceCollector {

    param(
        [string]$Target = "localhost"
    )

    Write-Host ""
    Write-Host "=================================" -ForegroundColor Cyan
    Write-Host " BLACKFLYNN EVIDENCE COLLECTOR"
    Write-Host "=================================" -ForegroundColor Cyan
    Write-Host ""

    Write-Host "Target:"
    Write-Host $Target
    Write-Host ""

    $Evidence = @()

    # System information
    try {

        $OS = Get-CimInstance Win32_OperatingSystem

        $Evidence += [PSCustomObject]@{
            Type = "System"
            Name = "Operating System"
            Value = $OS.Caption
            Severity = "Info"
        }

    }
    catch {

        $Evidence += [PSCustomObject]@{
            Type = "System"
            Name = "OS Detection"
            Value = "Failed"
            Severity = "Low"
        }

    }


    # Network services

    try {

        $Ports = Get-NetTCPConnection -State Listen |
        Select-Object LocalPort,OwningProcess

        foreach($Port in $Ports){

            $Risk="Low"

            if($Port.LocalPort -eq 445){
                $Risk="High"
            }

            if($Port.LocalPort -eq 3389){
                $Risk="High"
            }

            if($Port.LocalPort -eq 135){
                $Risk="Medium"
            }


            $Evidence += [PSCustomObject]@{
                Type="Network"
                Name="Listening Port"
                Value=$Port.LocalPort
                Severity=$Risk
            }

        }

    }
    catch {

        Write-Host "[!] Network collection failed"

    }



    # Installed security products

    try {

        $AV = Get-CimInstance `
        -Namespace root/SecurityCenter2 `
        -ClassName AntiVirusProduct `
        -ErrorAction SilentlyContinue


        foreach($Product in $AV){

            $Evidence += [PSCustomObject]@{
                Type="Security"
                Name="Antivirus"
                Value=$Product.displayName
                Severity="Info"
            }

        }

    }
    catch {

    }



    Write-Host ""
    Write-Host "Evidence Collected:"
    Write-Host "==================="

    foreach($Item in $Evidence){

        Write-Host ""
        Write-Host "[+] $($Item.Type)"
        Write-Host "    $($Item.Name)"
        Write-Host "    $($Item.Value)"
        Write-Host "    Severity: $($Item.Severity)"

    }


    # Save report

    $Folder = ".\Reports"

    if(!(Test-Path $Folder)){
        New-Item $Folder -ItemType Directory | Out-Null
    }


    $File = ".\Reports\Evidence-$((Get-Date).ToString('yyyyMMdd-HHmmss')).json"


    $Evidence |
    ConvertTo-Json -Depth 5 |
    Out-File $File



    Write-Host ""
    Write-Host "================================="
    Write-Host " EVIDENCE COMPLETE"
    Write-Host "================================="
    Write-Host ""

    Write-Host "Report:"
    Write-Host $File


    return $Evidence
}



Export-ModuleMember -Function Invoke-BFEvidenceCollector