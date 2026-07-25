$ConfigPath = ".\Config\BlackFlynn.json"



function Get-BFConfig {


    if(!(Test-Path $ConfigPath)){

        throw "BLACK FLYNN configuration missing"

    }


    $Config = Get-Content $ConfigPath | ConvertFrom-Json


    return $Config

}



Export-ModuleMember -Function Get-BFConfig