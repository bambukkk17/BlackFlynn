# ==========================================
# BLACKFLYNN REST SERVER V1
# ==========================================


function Start-BFRESTServer {


param(

[int]$Port = 8080

)



Import-Module `
.\Core\API\BlackFlynn.API.psm1 `
-Force



$listener = New-Object System.Net.HttpListener


$prefix="http://localhost:$Port/"


$listener.Prefixes.Add($prefix)


$listener.Start()



Write-Host ""
Write-Host "================================="
Write-Host " BLACKFLYNN REST SERVER"
Write-Host "================================="

Write-Host ""
Write-Host "Listening:"
Write-Host $prefix



while($listener.IsListening)
{


$context =
$listener.GetContext()



$request =
$context.Request


$response =
$context.Response



$path =
$request.Url.AbsolutePath



switch($path)
{


"/"
{

$data =
Get-BFAPIStatus

break

}



"/assets"
{

$data =
Get-BFAPIAssets

break

}



"/findings"
{

$data =
Get-BFAPIFindings

break

}



"/risk"
{

$data =
Get-BFAPIRisk

break

}



default
{

$data =
@{

Error="Endpoint not found"

}

}



}



$json =
$data |
ConvertTo-Json -Depth 20



$buffer =
[System.Text.Encoding]::UTF8.GetBytes($json)



$response.ContentType="application/json"


$response.ContentLength64=
$buffer.Length



$response.OutputStream.Write(
$buffer,
0,
$buffer.Length
)



$response.OutputStream.Close()



}



}



function Stop-BFRESTServer {


Get-Job |
Where-Object {
$_.Name -eq "BlackFlynnREST"
} |
Stop-Job



}



Export-ModuleMember `
-Function Start-BFRESTServer,Stop-BFRESTServer