# ==========================================================
# BLACK FLYNN SECURITY GRID
# Plugin Execution Engine
# Version 1.1.0
# Multi Module Execution Support
# ==========================================================


$Script:BFExecutionVersion = "1.1.0"



# ==========================================================
# FIND MODULE EXECUTION FILE
# ==========================================================

function Find-BFExecutionFile {


param(

    [Parameter(Mandatory)]

    [string]$ModulePath

)



$PossibleFiles = @(

    "scanner.ps1",

    "execute.ps1",

    "run.ps1",

    "module.psm1"

)



foreach ($File in $PossibleFiles) {


    $Candidate = Join-Path `
        $ModulePath `
        $File



    if (Test-Path $Candidate) {


        return $Candidate


    }


}



return $null


}





# ==========================================================
# EXECUTE SINGLE PLUGIN
# ==========================================================

function Invoke-BFPlugin {


param(

    [Parameter(Mandatory)]

    $Plugin,


    [Parameter(Mandatory)]

    [string]$Target

)



Write-Host ""

Write-Host "[PLUGIN EXECUTION]" $Plugin.Name




$StartTime = Get-Date




$Result = [PSCustomObject]@{


    Tool = $Plugin.Name


    Category = $Plugin.Category


    Target = $Target


    Status = "Started"


    Started = $StartTime


    Ended = $null


    Duration = $null


    Findings = @()


    Evidence = @()


    Errors = @()


}






try {



    $ExecutionFile =
    Find-BFExecutionFile `
        -ModulePath $Plugin.Path






    if ($null -eq $ExecutionFile) {



        $Result.Status = "No Execution Module"



    }

    else {



        Write-Host "[+] Running:" $Plugin.Name

        Write-Host "[+] Module:" $ExecutionFile





        $Output =
        & $ExecutionFile `
            -Target $Target





        if ($null -ne $Output) {



            $Result.Findings = $Output



        }





        $Result.Status = "Completed"



    }



}

catch {


    $Result.Status = "Failed"


    $Result.Errors += $_.Exception.Message


}






$EndTime = Get-Date



$Result.Ended = $EndTime



$Result.Duration =
($EndTime - $StartTime).TotalSeconds





return $Result



}








# ==========================================================
# EXECUTE MULTIPLE PLUGINS
# ==========================================================

function Invoke-BFPluginExecution {


param(

    [Parameter(Mandatory)]

    $Plugins,


    [Parameter(Mandatory)]

    [string]$Target

)





$Results = @()





foreach ($Plugin in $Plugins) {



    if ($Plugin.Enabled -eq $true) {



        $Result =
        Invoke-BFPlugin `
            -Plugin $Plugin `
            -Target $Target





        $Results += $Result



    }



}





return $Results



}








# ==========================================================
# EXPORT FUNCTIONS
# ==========================================================


Export-ModuleMember -Function @(


    "Invoke-BFPlugin",

    "Invoke-BFPluginExecution"


)