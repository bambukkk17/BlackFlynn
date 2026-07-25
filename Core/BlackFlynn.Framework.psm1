#requires -Version 5.1

<#
    BlackFlynn canonical framework module.
    It deliberately separates planning from execution: no external tool is run
    unless -Execute is explicitly supplied to Invoke-BFAssessment.
#>

$script:FrameworkRoot = Split-Path -Parent $PSScriptRoot
$script:ModuleRoot = Join-Path $script:FrameworkRoot 'Modules'
$script:ReportRoot = Join-Path $script:FrameworkRoot 'Reports'
$script:ModuleCatalog = $null
$script:ToolGraph = $null
$script:AdapterCatalog = @{
    nmap = [PSCustomObject]@{
        Name        = 'nmap'
        Description = 'TCP service and version discovery'
        Capability  = 'Network Discovery'
        Categories  = @('NetworkSecurity', 'Recon')
        Available   = { [bool](Get-Command nmap -ErrorAction SilentlyContinue) }
        Invoke      = { param([string]$Target) Invoke-BFNmapScan -Target $Target }
    }
}

function Get-BFModule {
    [CmdletBinding()]
    param(
        [string]$Category,
        [string]$Name
    )

    if (-not (Test-Path -LiteralPath $script:ModuleRoot)) { return @() }

    if ($null -eq $script:ModuleCatalog) {
        $script:ModuleCatalog = @(
            foreach ($manifestPath in Get-ChildItem -LiteralPath $script:ModuleRoot -Filter 'Manifest.json' -Recurse -File) {
                try {
                    $manifest = Get-Content -LiteralPath $manifestPath.FullName -Raw | ConvertFrom-Json
                    [PSCustomObject]@{
                        PSTypeName = 'BlackFlynn.Module'
                        Name       = if ($manifest.Name) { [string]$manifest.Name } else { $manifestPath.Directory.Name }
                        Category   = if ($manifest.Category) { [string]$manifest.Category } else { 'Uncategorized' }
                        Tool       = if ($manifest.OriginalTool) { [string]$manifest.OriginalTool } elseif ($manifest.Tool) { [string]$manifest.Tool } else { $manifestPath.Directory.Name }
                        Source     = if ($manifest.Source) { [string]$manifest.Source } else { 'Unknown' }
                        Status     = if ($manifest.Status) { [string]$manifest.Status } else { 'Unknown' }
                        Path       = $manifestPath.Directory.FullName
                        Manifest   = $manifestPath.FullName
                        Script     = Join-Path $manifestPath.Directory.FullName 'Module.ps1'
                    }
                }
                catch { Write-Warning "Skipping invalid manifest: $($manifestPath.FullName)" }
            }
        )
    }

    $items = $script:ModuleCatalog
    if ($Category) { $items = $items | Where-Object Category -like "*$Category*" }
    if ($Name) { $items = $items | Where-Object { $_.Name -like "*$Name*" -or $_.Tool -like "*$Name*" } }
    return @($items | Sort-Object Category, Name)
}

function Get-BFFrameworkStatus {
    [CmdletBinding()]
    param()

    $modules = Get-BFModule
    [PSCustomObject]@{
        PSTypeName        = 'BlackFlynn.Status'
        Framework         = 'BlackFlynn'
        Version           = '1.0.0'
        ModuleCount       = $modules.Count
        Categories        = @($modules.Category | Sort-Object -Unique)
        Adapters          = @(Get-BFAdapter)
        NmapAvailable     = [bool](Get-Command nmap -ErrorAction SilentlyContinue)
        ExecutionDefault  = 'Plan only (use -Execute to run a tool)'
        ReportDirectory   = $script:ReportRoot
    }
}

function Get-BFAdapter {
    [CmdletBinding()]
    param([string]$Name)

    $adapters = foreach ($adapter in $script:AdapterCatalog.Values) {
        [PSCustomObject]@{
            PSTypeName   = 'BlackFlynn.Adapter'
            Name         = $adapter.Name
            Description  = $adapter.Description
            Capability   = $adapter.Capability
            Categories   = @($adapter.Categories)
            IsAvailable  = [bool](& $adapter.Available)
        }
    }
    if ($Name) { $adapters = $adapters | Where-Object Name -like "*$Name*" }
    return @($adapters | Sort-Object Name)
}

function Get-BFToolGraph {
    [CmdletBinding()]
    param([switch]$Refresh)

    if ($Refresh -or $null -eq $script:ToolGraph) {
        $modules = Get-BFModule
        $nodes = New-Object System.Collections.Generic.List[object]
        $edges = New-Object System.Collections.Generic.List[object]

        foreach ($category in @($modules.Category | Sort-Object -Unique)) {
            $nodes.Add([PSCustomObject]@{
                PSTypeName = 'BlackFlynn.GraphNode'
                Id         = "category:$category"
                Type       = 'Category'
                Label      = $category
                Category   = $category
            })
        }

        foreach ($module in $modules) {
            $toolId = "tool:$($module.Manifest)"
            $nodes.Add([PSCustomObject]@{
                PSTypeName = 'BlackFlynn.GraphNode'
                Id         = $toolId
                Type       = 'Tool'
                Label      = $module.Name
                Tool       = $module.Tool
                Category   = $module.Category
                Source     = $module.Source
                Status     = $module.Status
            })
            $edges.Add([PSCustomObject]@{
                PSTypeName = 'BlackFlynn.GraphEdge'
                From       = "category:$($module.Category)"
                To         = $toolId
                Relation   = 'contains'
            })
        }

        foreach ($adapter in Get-BFAdapter) {
            $adapterId = "adapter:$($adapter.Name)"
            $nodes.Add([PSCustomObject]@{
                PSTypeName = 'BlackFlynn.GraphNode'
                Id         = $adapterId
                Type       = 'Adapter'
                Label      = $adapter.Name
                Capability = $adapter.Capability
                Available  = $adapter.IsAvailable
            })
            foreach ($category in $adapter.Categories) {
                $edges.Add([PSCustomObject]@{
                    PSTypeName = 'BlackFlynn.GraphEdge'
                    From       = $adapterId
                    To         = "category:$category"
                    Relation   = 'automates'
                })
            }
        }

        $script:ToolGraph = [PSCustomObject]@{
            PSTypeName = 'BlackFlynn.ToolGraph'
            Generated  = (Get-Date)
            Nodes      = $nodes.ToArray()
            Edges      = $edges.ToArray()
            Summary    = [PSCustomObject]@{
                ToolCount     = $modules.Count
                CategoryCount = @($modules.Category | Sort-Object -Unique).Count
                AdapterCount  = @(Get-BFAdapter).Count
            }
        }
    }
    return $script:ToolGraph
}

function Get-BFToolConnection {
    [CmdletBinding()]
    param(
        [string]$Category,
        [string]$Tool
    )

    $graph = Get-BFToolGraph
    $selectedTools = @($graph.Nodes | Where-Object Type -eq 'Tool')
    if ($Category) { $selectedTools = @($selectedTools | Where-Object Category -like "*$Category*") }
    if ($Tool) { $selectedTools = @($selectedTools | Where-Object { $_.Label -like "*$Tool*" -or $_.Tool -like "*$Tool*" }) }

    foreach ($node in $selectedTools) {
        $adapterNodes = @($graph.Edges | Where-Object { $_.To -eq "category:$($node.Category)" -and $_.Relation -eq 'automates' } | ForEach-Object {
            $graph.Nodes | Where-Object Id -eq $_.From
        })
        [PSCustomObject]@{
            PSTypeName = 'BlackFlynn.ToolConnection'
            Tool       = $node.Label
            Category   = $node.Category
            Status     = $node.Status
            Adapters   = @($adapterNodes | Select-Object -ExpandProperty Label)
            Connected  = $adapterNodes.Count -gt 0
        }
    }
}

function New-BFAssessmentPlan {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9.:-]*$')][string]$Target,
        [string[]]$Adapter = @('nmap')
    )

    $steps = foreach ($name in $Adapter) {
        $key = $name.ToLowerInvariant()
        if (-not $script:AdapterCatalog.ContainsKey($key)) {
            [PSCustomObject]@{ Adapter = $name; Status = 'Unsupported'; Description = 'No registered adapter exists for this tool.' }
            continue
        }
        $definition = $script:AdapterCatalog[$key]
        [PSCustomObject]@{
            Adapter     = $definition.Name
            Status      = if (& $definition.Available) { 'Ready' } else { 'Unavailable' }
            Description = $definition.Description
            Capability  = $definition.Capability
        }
    }

    [PSCustomObject]@{
        PSTypeName       = 'BlackFlynn.AssessmentPlan'
        Target           = $Target
        Created          = Get-Date
        AvailableModules = (Get-BFModule).Count
        Steps            = @($steps)
        Authorization    = 'Confirm that you are authorized before running this plan with -Execute.'
    }
}

function New-BFAutomationPlan {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9.:-]*$')][string]$Target,
        [string[]]$Category
    )

    $graph = Get-BFToolGraph
    $categories = @($graph.Nodes | Where-Object Type -eq 'Category' | Select-Object -ExpandProperty Category)
    if ($Category) { $categories = @($categories | Where-Object { $candidate = $_; $Category | Where-Object { $candidate -like "*$_*" } }) }

    $lanes = foreach ($categoryName in $categories) {
        $tools = @($graph.Nodes | Where-Object { $_.Type -eq 'Tool' -and $_.Category -eq $categoryName })
        $adapters = @($graph.Edges | Where-Object { $_.To -eq "category:$categoryName" -and $_.Relation -eq 'automates' } | ForEach-Object {
            $graph.Nodes | Where-Object Id -eq $_.From
        })
        [PSCustomObject]@{
            Category        = $categoryName
            CatalogToolCount = $tools.Count
            Adapters         = @($adapters | Select-Object -ExpandProperty Label)
            ExecutionStatus  = if ($adapters.Count -gt 0) { 'Adapter available' } else { 'Catalogued only' }
        }
    }

    [PSCustomObject]@{
        PSTypeName    = 'BlackFlynn.AutomationPlan'
        Target        = $Target
        Created       = Get-Date
        Lanes         = @($lanes)
        AdapterNames  = @($lanes.Adapters | Select-Object -Unique)
        Authorization = 'This plan does not execute tools. Use Invoke-BFAutomationPlan -Execute only on authorized targets.'
    }
}

function Invoke-BFAutomationPlan {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)][object]$Plan,
        [switch]$Execute,
        [switch]$IncludeReport
    )

    if (-not $Execute) { return $Plan }
    if (-not $PSCmdlet.ShouldProcess($Plan.Target, "run registered adapters: $($Plan.AdapterNames -join ', ')")) { return }
    return Invoke-BFAssessment -Target $Plan.Target -Adapter $Plan.AdapterNames -Execute -IncludeReport:$IncludeReport
}

function Get-BFSeverityWeight {
    param([string]$Severity)
    switch ($Severity) {
        'Critical' { return 40 }
        'High' { return 25 }
        'Medium' { return 15 }
        'Low' { return 5 }
        default { return 0 }
    }
}

function ConvertFrom-BFNmapOutput {
    [CmdletBinding()]
    param([Parameter(Mandatory)][string[]]$Output)

    $evidence = foreach ($line in $Output) {
        if ($line -match '^\s*(?<port>\d+)\/(?<protocol>tcp|udp)\s+(?<state>\S+)\s+(?<service>\S+)(?:\s+(?<version>.*))?$') {
            [PSCustomObject]@{
                PSTypeName = 'BlackFlynn.Evidence'
                Port       = [int]$Matches.port
                Protocol   = $Matches.protocol
                State      = $Matches.state
                Service    = $Matches.service
                Version    = $Matches.version.Trim()
                Source     = 'nmap'
            }
        }
    }
    return @($evidence)
}

function ConvertTo-BFFinding {
    [CmdletBinding()]
    param([Parameter(Mandatory)][object[]]$Evidence)

    $rules = @{
        445 = @{ Title = 'SMB service exposed'; Severity = 'High'; Mitre = 'T1021.002'; Recommendation = 'Restrict SMB to required hosts and review access controls.' }
        139 = @{ Title = 'NetBIOS service exposed'; Severity = 'Medium'; Mitre = 'T1021'; Recommendation = 'Disable NetBIOS where it is not required and restrict network access.' }
        135 = @{ Title = 'RPC endpoint mapper exposed'; Severity = 'Medium'; Mitre = 'T1021'; Recommendation = 'Restrict RPC access to trusted administration networks.' }
        23  = @{ Title = 'Telnet service exposed'; Severity = 'High'; Mitre = 'T1021'; Recommendation = 'Replace Telnet with SSH and disable clear-text remote administration.' }
    }

    $findings = foreach ($item in $Evidence) {
        if ($rules.ContainsKey([int]$item.Port)) {
            $rule = $rules[[int]$item.Port]
            [PSCustomObject]@{
                PSTypeName      = 'BlackFlynn.Finding'
                Finding         = $rule.Title
                Severity        = $rule.Severity
                Risk            = "Open $($item.Protocol)/$($item.Port) ($($item.Service))"
                MITRE           = $rule.Mitre
                Evidence        = "$($item.Protocol)/$($item.Port) $($item.Service) $($item.Version)".Trim()
                Recommendation  = $rule.Recommendation
            }
        }
    }
    return @($findings)
}

function Invoke-BFNmapScan {
    [CmdletBinding()]
    param([Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9.:-]*$')][string]$Target)

    $nmap = Get-Command nmap -ErrorAction SilentlyContinue
    if (-not $nmap) { throw 'nmap is not available on PATH.' }
    $output = @(& $nmap.Source '-sV' '--' $Target 2>&1 | ForEach-Object { $_.ToString() })
    return [PSCustomObject]@{ Tool = 'nmap'; Status = 'Completed'; Command = @('nmap', '-sV', '--', $Target); Output = $output; Evidence = ConvertFrom-BFNmapOutput -Output $output }
}

function Invoke-BFAdapter {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Name,
        [Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9.:-]*$')][string]$Target
    )

    $key = $Name.ToLowerInvariant()
    if (-not $script:AdapterCatalog.ContainsKey($key)) { throw "Adapter '$Name' is not registered." }
    $adapter = $script:AdapterCatalog[$key]
    if (-not (& $adapter.Available)) { throw "Adapter '$Name' is not available on this system." }
    return & $adapter.Invoke $Target
}

function Invoke-BFAssessment {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)][ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9.:-]*$')][string]$Target,
        [string[]]$Adapter = @('nmap'),
        [switch]$Execute,
        [switch]$IncludeReport
    )

    $plan = New-BFAssessmentPlan -Target $Target -Adapter $Adapter
    $result = [ordered]@{
        PSTypeName       = 'BlackFlynn.Assessment'
        Target           = $Target
        Generated        = Get-Date
        ExecutionMode    = if ($Execute) { 'Execute' } else { 'Plan' }
        AvailableModules = $plan.AvailableModules
        Plan             = $plan
        Evidence         = @()
        Findings         = @()
        RiskScore        = 0
        Severity         = 'Informational'
        ToolResults      = @()
        Warnings         = @()
    }

    if ($Execute) {
        $toolResults = @()
        foreach ($step in $plan.Steps | Where-Object Status -eq 'Ready') {
            if ($PSCmdlet.ShouldProcess($Target, "run $($step.Adapter): $($step.Description)")) {
                try { $toolResults += Invoke-BFAdapter -Name $step.Adapter -Target $Target }
                catch { $result.Warnings += $_.Exception.Message }
            }
        }
        $result.ToolResults = @($toolResults)
        $result.Evidence = @($toolResults | ForEach-Object Evidence)
        $result.Findings = @(ConvertTo-BFFinding -Evidence $result.Evidence)
    }
    else {
        $result.Warnings = @('Plan mode: no external tool was executed. Re-run with -Execute after authorizing the target.')
    }

    $score = [Math]::Min(100, (@($result.Findings | ForEach-Object { Get-BFSeverityWeight $_.Severity }) | Measure-Object -Sum).Sum)
    $result.RiskScore = if ($null -eq $score) { 0 } else { [int]$score }
    $result.Severity = if ($result.RiskScore -ge 75) { 'Critical' } elseif ($result.RiskScore -ge 50) { 'High' } elseif ($result.RiskScore -ge 25) { 'Medium' } elseif ($result.RiskScore -gt 0) { 'Low' } else { 'Informational' }
    $assessment = [PSCustomObject]$result
    if ($IncludeReport) { $assessment | Add-Member -NotePropertyName ReportPath -NotePropertyValue (Export-BFReport -Assessment $assessment) }
    return $assessment
}

function ConvertTo-BFHtml {
    param([Parameter(Mandatory)][object]$Assessment)

    $encode = { param($value) [System.Net.WebUtility]::HtmlEncode([string]$value) }
    $findingRows = foreach ($finding in @($Assessment.Findings)) {
        "<tr><td>$(& $encode $finding.Finding)</td><td>$(& $encode $finding.Severity)</td><td>$(& $encode $finding.Risk)</td><td>$(& $encode $finding.MITRE)</td><td>$(& $encode $finding.Recommendation)</td></tr>"
    }
    if (-not $findingRows) { $findingRows = '<tr><td colspan="5">No findings generated.</td></tr>' }
    @"
<!doctype html>
<html lang="en"><head><meta charset="utf-8"><title>BlackFlynn Assessment</title>
<style>body{font-family:Segoe UI,Arial,sans-serif;margin:2rem;color:#172033}header{background:#111827;color:#fff;padding:1.5rem;border-radius:.5rem}.metric{display:inline-block;background:#f3f4f6;margin:1rem 1rem 0 0;padding:1rem;border-radius:.4rem}table{border-collapse:collapse;width:100%;margin-top:1rem}td,th{border:1px solid #d1d5db;padding:.6rem;text-align:left}th{background:#e5e7eb}</style>
</head><body><header><h1>BlackFlynn Assessment</h1><p>Target: $(& $encode $Assessment.Target) · Generated: $(& $encode $Assessment.Generated)</p></header>
<div class="metric"><strong>Mode</strong><br>$(& $encode $Assessment.ExecutionMode)</div><div class="metric"><strong>Risk score</strong><br>$(& $encode $Assessment.RiskScore)/100 ($(& $encode $Assessment.Severity))</div><div class="metric"><strong>Catalog modules</strong><br>$(& $encode $Assessment.AvailableModules)</div>
<h2>Findings</h2><table><thead><tr><th>Finding</th><th>Severity</th><th>Risk</th><th>MITRE</th><th>Recommendation</th></tr></thead><tbody>$($findingRows -join [Environment]::NewLine)</tbody></table></body></html>
"@
}

function Export-BFReport {
    [CmdletBinding()]
    param([Parameter(Mandatory)][object]$Assessment, [string]$Path, [ValidateSet('Json', 'Html')][string]$Format = 'Json')

    if (-not $Path) {
        if (-not (Test-Path -LiteralPath $script:ReportRoot)) { New-Item -ItemType Directory -Path $script:ReportRoot -Force | Out-Null }
        $extension = if ($Format -eq 'Html') { 'html' } else { 'json' }
        $Path = Join-Path $script:ReportRoot ("BlackFlynn-Assessment-{0}.{1}" -f (Get-Date -Format 'yyyyMMdd-HHmmss'), $extension)
    }
    if ($Format -eq 'Html') { ConvertTo-BFHtml -Assessment $Assessment | Set-Content -LiteralPath $Path -Encoding UTF8 }
    else { $Assessment | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $Path -Encoding UTF8 }
    return (Resolve-Path -LiteralPath $Path).Path
}

Export-ModuleMember -Function Get-BFModule, Get-BFAdapter, Get-BFFrameworkStatus, Get-BFToolGraph, Get-BFToolConnection, New-BFAssessmentPlan, New-BFAutomationPlan, Invoke-BFAutomationPlan, Invoke-BFAssessment, Export-BFReport
