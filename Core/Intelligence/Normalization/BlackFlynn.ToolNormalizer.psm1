# ==========================================
# BLACKFLYNN TOOL NORMALIZER V3
# ==========================================


function Invoke-BFToolNormalization {

    param(
        [Parameter(Mandatory)]
        [array]$Tools
    )


    Write-Host ""
    Write-Host "================================="
    Write-Host " BLACKFLYNN TOOL NORMALIZATION V3"
    Write-Host "================================="


    Write-Host ""
    Write-Host "Original Tools:"
    Write-Host $Tools.Count



    $normalized = New-Object System.Collections.Generic.List[object]



    foreach($tool in $Tools)
    {

        if($null -eq $tool)
        {
            continue
        }


        $normalized.Add(

            [PSCustomObject]@{

                Name =
                $tool.Tool


                Command =
                $tool.Command


                Category =
                if($tool.Category)
                {
                    $tool.Category
                }
                else
                {
                    "Security Tool"
                }


                Purpose =
                $tool.Purpose


                Output =
                $tool.Output


                Risk =
                $tool.Risk


                Privilege =
                $tool.Privilege


                Source =
                "BlackArch"


                Status =
                "Available"

            }

        )

    }



    Write-Host ""
    Write-Host "Normalized Tools:"
    Write-Host $normalized.Count


    return $normalized

}



Export-ModuleMember `
-Function Invoke-BFToolNormalization