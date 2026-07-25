
# BlackFlynn

BlackFlynn is a PowerShell framework for authorized internal security assessments. It maintains a manifest-driven tool catalog and produces structured assessment results.

## Safety model

BlackFlynn is **plan-only by default**. It discovers and reports on the catalog without invoking external tools. A scan requires both an explicit target and `-Execute`; use it only for systems you are authorized to assess.

## Quick start

```powershell
# Show framework status and catalog size (does not run tools)
.\BlackFlynn.ps1

# Build an assessment plan (does not run tools)
.\BlackFlynn.ps1 -Target server.example.internal

# Run Nmap service discovery for an authorized target and write JSON output
.\BlackFlynn.ps1 -Target 10.0.0.15 -Execute -Report
```

## Canonical API

The framework lives in `Core/BlackFlynn.Framework.psm1`.

| Command | Purpose |
| --- | --- |
| `Get-BFFrameworkStatus` | Reports framework readiness and tool availability. |
| `Get-BFModule` | Lists catalogued modules; supports `-Category` and `-Name`. |
| `Get-BFAdapter` | Shows the explicit execution adapters and their readiness. |
| `New-BFAssessmentPlan` | Previews the steps that an assessment would run. |
| `Invoke-BFAssessment` | Creates a plan or, with `-Execute`, runs the supported adapter. |
| `Export-BFReport` | Writes a JSON or HTML assessment artifact. |

## Current execution support

The catalog contains generated metadata for many tools. Only the Nmap adapter is currently implemented in the canonical execution pipeline. Other catalog entries remain discoverable but are not silently executed. Adding a tool requires an explicit adapter that validates its arguments and returns the common result shape (`Tool`, `Status`, `Output`, `Evidence`).

## Scaling integrations

Every working integration starts as a reviewed JSON specification in `Config/ToolSpecs`. A specification records the executable, literal argument tokens, input contract, output format, parser, prerequisites, and execution class. Use `Get-BFIntegrationCoverage` to track the backlog and `New-BFToolSpecTemplate` to create a disabled template; do not enable a tool until its official documentation and parser have been validated.

## Repository layout

- `Core/BlackFlynn.Framework.psm1` — canonical, safe public API.
- `Modules/*/*/Manifest.json` — generated tool catalog metadata.
- `Database` — imported inventories and historical assessment data.
- `Reports` — generated artifacts.
- `Core/*` — legacy prototypes retained for reference; avoid importing overlapping legacy `Invoke-BFAssessment` modules alongside the canonical module.

