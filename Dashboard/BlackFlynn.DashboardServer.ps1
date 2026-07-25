# ==========================================
# BLACKFLYNN DASHBOARD WEB SERVER V1
# ==========================================


$Port = 3000

$Root = Join-Path `
$PSScriptRoot `
""


$listener = New-Object System.Net.HttpListener

$listener.Prefixes.Add(
"http://localhost:$Port/"
)


$listener.Start()


Write-Host ""
Write-Host "================================="
Write-Host " BLACKFLYNN DASHBOARD SERVER"
Write-Host "================================="

Write-Host ""
Write-Host "Dashboard:"
Write-Host "http://localhost:$Port"



while($listener.IsListening)
{

$context = $listener.GetContext()


$request = $context.Request

$response = $context.Response


$file =
$request.Url.LocalPath



if($file -eq "/")
{
$file="/index.html"
}



$path =
Join-Path `
$Root `
$file.TrimStart("/")



if(Test-Path $path)
{


$content =
Get-Content $path -Raw



$extension =
[System.IO.Path]::GetExtension($path)



switch($extension)
{

".html"
{
$response.ContentType="text/html"
}

".js"
{
$response.ContentType="application/javascript"
}

".css"
{
$response.ContentType="text/css"
}

}



}

else
{

$content="404 Not Found"

$response.StatusCode=404

}



$bytes =
[System.Text.Encoding]::UTF8.GetBytes($content)


$response.ContentLength64 =
$bytes.Length


$response.OutputStream.Write(
$bytes,
0,
$bytes.Length
)


$response.OutputStream.Close()


}