# Local preview: opens your site in the browser.
#   .\serve-local.ps1              -> only this PC (http://localhost:8080/)
#   .\serve-local.ps1 -AllowAll    -> all network interfaces (phone / other PCs on Wi-Fi)
param(
  [switch]$AllowAll
)

$port = 8080
$root = $PSScriptRoot

# localhost = only this machine. + = every network interface (LAN); needs URL ACL once (see below).
$prefix = if ($AllowAll) { "http://+:$port/" } else { "http://localhost:$port/" }
$browserUrl = "http://localhost:$port/"

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add($prefix)

try {
  $listener.Start()
} catch {
  Write-Host "Could not start server." -ForegroundColor Red
  Write-Host $_.Exception.Message
  if ($AllowAll) {
    Write-Host ""
    Write-Host "Windows blocks listening on all interfaces until you allow the URL once." -ForegroundColor Yellow
    Write-Host "Open PowerShell as Administrator and run:" -ForegroundColor Yellow
    Write-Host ""
    $netshUser = $env:USERDOMAIN + '\' + $env:USERNAME
    Write-Host "  netsh http add urlacl url=http://+:$port/ user=$netshUser" -ForegroundColor White
    Write-Host ""
    Write-Host "(Or user=Everyone for any account on this PC - home dev only.)" -ForegroundColor DarkGray
  } else {
    Write-Host "Try another port, or run with -AllowAll after setting urlacl (see script comments)." -ForegroundColor DarkGray
  }
  exit 1
}

Write-Host ""
Write-Host "  bookedby site is live. Copy into your browser:" -ForegroundColor Cyan
Write-Host ""
Write-Host "  $browserUrl" -ForegroundColor White
if ($AllowAll) {
  $lan = Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue |
    Where-Object { $_.IPAddress -notlike '127.*' -and $_.IPAddress -notlike '169.254.*' } |
    Select-Object -First 3 -ExpandProperty IPAddress
  if ($lan) {
    Write-Host ""
    Write-Host "  Same Wi-Fi / LAN (other devices):" -ForegroundColor Cyan
    foreach ($ip in $lan) {
      Write-Host "  http://${ip}:$port/" -ForegroundColor White
    }
  }
}
Write-Host ""
Write-Host "  Press Ctrl+C in this window to stop." -ForegroundColor DarkGray
Write-Host ""

try {
  Start-Process $browserUrl
} catch { }

$mime = @{
  ".html" = "text/html; charset=utf-8"
  ".css"  = "text/css; charset=utf-8"
  ".js"   = "application/javascript; charset=utf-8"
  ".json" = "application/json; charset=utf-8"
  ".svg"  = "image/svg+xml"
  ".png"  = "image/png"
  ".jpg"  = "image/jpeg"
  ".jpeg" = "image/jpeg"
  ".webp" = "image/webp"
  ".ico"  = "image/x-icon"
  ".woff" = "font/woff"
  ".woff2" = "font/woff2"
}

while ($listener.IsListening) {
  $ctx = $listener.GetContext()
  $req = $ctx.Request
  $res = $ctx.Response

  $path = [Uri]::UnescapeDataString($req.Url.AbsolutePath)
  if ($path -eq "/" -or $path -eq "") { $path = "/index.html" }

  $safe = $path -replace "/", [IO.Path]::DirectorySeparatorChar
  if ($safe.StartsWith([IO.Path]::DirectorySeparatorChar)) {
    $safe = $safe.TrimStart([IO.Path]::DirectorySeparatorChar)
  }
  $file = [IO.Path]::GetFullPath([IO.Path]::Combine($root, $safe))

  if (-not $file.StartsWith($root, [StringComparison]::OrdinalIgnoreCase)) {
    $res.StatusCode = 403
    $res.Close()
    continue
  }

  if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {
    $notFound = [Text.Encoding]::UTF8.GetBytes("Not found")
    $res.StatusCode = 404
    $res.ContentLength64 = $notFound.Length
    $res.OutputStream.Write($notFound, 0, $notFound.Length)
    $res.Close()
    continue
  }

  $ext = [IO.Path]::GetExtension($file).ToLowerInvariant()
  $type = $mime[$ext]
  if (-not $type) { $type = "application/octet-stream" }

  $bytes = [IO.File]::ReadAllBytes($file)
  $res.StatusCode = 200
  $res.ContentType = $type
  $res.ContentLength64 = $bytes.Length
  $res.OutputStream.Write($bytes, 0, $bytes.Length)
  $res.Close()
}
