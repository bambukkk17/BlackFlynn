function New-BFManifest {

param(
[string]$ToolName,
[string]$Category,
[string]$Executable
)


$Path = ".\Modules\$Category\$ToolName"


if(!(Test-Path $Path)){
    New-Item $Path -ItemType Directory -Force | Out-Null
}



$Manifest = @{
    Name = $ToolName
    Category = $Category
    Source = "BlackArch"
    Executable = $Executable
    Enabled = $true
    Created = (Get-Date).ToString()
}



$Manifest |
ConvertTo-Json -Depth 5 |
Out-File "$Path\Manifest.json"



Write-Host "[+] Manifest created:" $ToolName

}



Export-ModuleMember -Function New-BFManifest