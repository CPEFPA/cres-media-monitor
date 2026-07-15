# CRES MEDIA MONITOR - Lanceur PWA
$port = 8081
$folder = $PSScriptRoot
$htmlFile = "CRES-MEDIA-MONITOR.html"
$url = "http://localhost:$port/$htmlFile"

Write-Host "==================================================" -ForegroundColor Cyan
Write-Host "   CRES MEDIA MONITOR - Serveur PWA Local        " -ForegroundColor Cyan
Write-Host "==================================================" -ForegroundColor Cyan
Write-Host "Lancement en cours..." -ForegroundColor Yellow
Write-Host "URL : $url" -ForegroundColor Green
Write-Host "(Appuyez sur Ctrl+C pour arreter)" -ForegroundColor Yellow

if (-not (Test-Path "$folder\$htmlFile")) {
    Write-Host "ERREUR : $htmlFile introuvable !" -ForegroundColor Red
    pause
    exit
}

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$port/")
$listener.Start()
Start-Process $url

try {
    while ($listener.IsListening) {
        $context = $listener.GetContext()
        $request = $context.Request
        $response = $context.Response
        
        $localPath = $request.Url.LocalPath
        if ($localPath -eq "/") { $localPath = "/$htmlFile" }
        $filePath = Join-Path $folder ($localPath.TrimStart("/"))
        
        $extension = [System.IO.Path]::GetExtension($filePath).ToLower()
        $contentType = "application/octet-stream"
        
        if ($extension -eq ".html") { $contentType = "text/html; charset=utf-8" }
        elseif ($extension -eq ".js") { $contentType = "application/javascript; charset=utf-8" }
        elseif ($extension -eq ".json") { $contentType = "application/json; charset=utf-8" }
        elseif ($extension -eq ".css") { $contentType = "text/css; charset=utf-8" }
        elseif ($extension -eq ".svg") { $contentType = "image/svg+xml" }
        elseif ($extension -eq ".png") { $contentType = "image/png" }

        if (Test-Path $filePath) {
            $content = [System.IO.File]::ReadAllBytes($filePath)
            $response.ContentType = $contentType
            $response.ContentLength64 = $content.Length
            $response.OutputStream.Write($content, 0, $content.Length)
            Write-Host "OK : $localPath" -ForegroundColor Green
        } else {
            $response.StatusCode = 404
            Write-Host "404 : $localPath" -ForegroundColor Yellow
        }
        
        $response.OutputStream.Close()
    }
}
catch {
    Write-Host "Erreur : $_" -ForegroundColor Red
}
finally {
    $listener.Stop()
    Write-Host "Serveur arrete." -ForegroundColor Yellow
}