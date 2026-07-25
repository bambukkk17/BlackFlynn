# ==========================================
# BLACKFLYNN WORKFLOW ENGINE V1
# ==========================================


function New-BFAttackWorkflow {


param(

    [Parameter(Mandatory=$true)]
    [Array]$Routes

)



Write-Host ""
Write-Host "================================="
Write-Host " BLACKFLYNN WORKFLOW ENGINE V1"
Write-Host "================================="



$workflow=@()



$order=1



foreach($route in $Routes)
{


    switch($route.Tool)
    {


        "nmap"
        {

            $purpose="Service discovery and validation"

            $evidence="Ports, services, versions"

        }



        "nuclei"
        {

            $purpose="Vulnerability validation"

            $evidence="CVEs and vulnerability findings"

        }



        "enum4linux"
        {

            $purpose="SMB enumeration"

            $evidence="Users, shares, domain information"

        }



        "smbclient"
        {

            $purpose="SMB share analysis"

            $evidence="Accessible shares"

        }



        "nikto"
        {

            $purpose="Web vulnerability discovery"

            $evidence="Web issues"

        }



        "gobuster"
        {

            $purpose="Web content discovery"

            $evidence="Directories and files"

        }



        default
        {

            $purpose="Security assessment"

            $evidence="Tool output"

        }

    }



    $workflow += [PSCustomObject]@{


Step=$order

Finding=$route.Finding

Tool=$route.Tool

Purpose=$purpose

ExpectedEvidence=$evidence

Priority=$route.Priority


    }



    $order++


}



Write-Host ""
Write-Host "Workflow Steps:"
Write-Host $workflow.Count



return $workflow



}



Export-ModuleMember -Function New-BFAttackWorkflow