#requires -Version 5.1

<#
Tool specifications are the source of truth for executable integrations.
A catalog entry alone is not executable: each tool needs a reviewed command,
input contract, output parser, prerequisites, and an execution classification.
#>

$script:Root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$script:SpecRoot = Join-Path $script:Root 'Config\ToolSpecs'
$script:InventoryPath = Join-Path $script:Root 'Database\Tools\ToolIntelligence.json'

function Get-BFToolSpec {
    [CmdletBinding()]
    param([string]$Tool)

    if (-not (Test-Path -LiteralPath $script:SpecRoot)) { return @() }
    $specs = foreach ($file in Get-ChildItem -LiteralPath $script:SpecRoot -Filter '*.json' -File) {
        try {
            $spec = Get-Content -LiteralPath $file.FullName -Raw | ConvertFrom-Json
            $spec | Add-Member -NotePropertyName SpecPath -NotePropertyValue $file.FullName -Force
            $spec
        }
        catch { Write-Warning "Invalid tool specification: $($file.FullName)" }
    }
    if ($Tool) { $specs = $specs | Where-Object { $_.Tool -like "*$Tool*" } }
    return @($specs | Sort-Object Tool)
}

function Test-BFToolSpec {
    [CmdletBinding()]
    param([Parameter(Mandatory)][object]$Spec)

    $errors = New-Object System.Collections.Generic.List[string]
    foreach ($property in 'Tool', 'Executable', 'InputType', 'ExecutionClass', 'OutputFormat') {
        if ([string]::IsNullOrWhiteSpace([string]$Spec.$property)) { $errors.Add("Missing required property: $property") }
    }
    if ($Spec.ExecutionClass -notin @('Passive', 'Active', 'Credentialed', 'Destructive')) {
        $errors.Add('ExecutionClass must be Passive, Active, Credentialed, or Destructive.')
    }
    if ($Spec.Arguments -and $Spec.Arguments -isnot [array]) { $errors.Add('Arguments must be an array of literal argument tokens.') }

    [PSCustomObject]@{
        PSTypeName = 'BlackFlynn.ToolSpecValidation'
        Tool       = $Spec.Tool
        IsValid    = $errors.Count -eq 0
        Errors     = @($errors)
    }
}

function Get-BFIntegrationCoverage {
    [CmdletBinding()]
    param()

    $catalog = @()
    if (Test-Path -LiteralPath $script:InventoryPath) {
        $inventory = Get-Content -LiteralPath $script:InventoryPath -Raw | ConvertFrom-Json
        $catalog = @($inventory.Tools)
    }
    $specs = Get-BFToolSpec
    $validSpecs = @($specs | Where-Object { (Test-BFToolSpec -Spec $_).IsValid })
    $catalogNames = @($catalog | ForEach-Object Name | Sort-Object -Unique)
    $specifiedNames = @($specs | ForEach-Object Tool | Sort-Object -Unique)

    [PSCustomObject]@{
        PSTypeName         = 'BlackFlynn.IntegrationCoverage'
        CatalogTools       = $catalogNames.Count
        ReviewedSpecs      = $specs.Count
        ValidSpecs         = $validSpecs.Count
        Remaining          = @($catalogNames | Where-Object { $_ -notin $specifiedNames }).Count
        CoveragePercent    = if ($catalogNames.Count) { [Math]::Round(($validSpecs.Count / $catalogNames.Count) * 100, 2) } else { 0 }
    }
}

function New-BFToolSpecTemplate {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9._-]*$')][string]$Tool,
        [Parameter(Mandatory)][ValidateSet('Passive', 'Active', 'Credentialed', 'Destructive')][string]$ExecutionClass,
        [string]$OutputPath
    )

    if (-not $OutputPath) { $OutputPath = Join-Path $script:SpecRoot ("$Tool.json") }
    if (-not $PSCmdlet.ShouldProcess($OutputPath, 'create tool-specification template')) { return }
    if (-not (Test-Path -LiteralPath $script:SpecRoot)) { New-Item -ItemType Directory -Path $script:SpecRoot -Force | Out-Null }

    $template = [ordered]@{
        SchemaVersion  = '1.0'
        Tool           = $Tool
        Executable     = $Tool
        ExecutionClass = $ExecutionClass
        InputType      = 'Target'
        Arguments      = @()
        OutputFormat   = 'Text'
        Parser         = 'None'
        Prerequisites  = @()
        Notes          = 'Fill from official documentation, then validate before enabling.'
        Enabled        = $false
    }
    $template | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $OutputPath -Encoding UTF8
    return (Resolve-Path -LiteralPath $OutputPath).Path
}

Export-ModuleMember -Function Get-BFToolSpec, Test-BFToolSpec, Get-BFIntegrationCoverage, New-BFToolSpecTemplate
