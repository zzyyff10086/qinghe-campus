param(
  [int]$Port = 8787,
  [string]$Root = $PSScriptRoot,
  [switch]$Open
)

$ErrorActionPreference = 'Stop'
$Root = [System.IO.Path]::GetFullPath($Root).TrimEnd('\')
$RootPrefix = $Root + '\'

$mime = @{
  '.html' = 'text/html; charset=utf-8'
  '.htm'  = 'text/html; charset=utf-8'
  '.css'  = 'text/css; charset=utf-8'
  '.js'   = 'application/javascript; charset=utf-8'
  '.json' = 'application/json; charset=utf-8'
  '.svg'  = 'image/svg+xml'
  '.png'  = 'image/png'
  '.jpg'  = 'image/jpeg'
  '.jpeg' = 'image/jpeg'
  '.ico'  = 'image/x-icon'
  '.apk'  = 'application/vnd.android.package-archive'
  '.txt'  = 'text/plain; charset=utf-8'
  '.md'   = 'text/plain; charset=utf-8'
  '.woff2' = 'font/woff2'
}

$listener = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Any, $Port)
$listener.Start()

Write-Host ""
Write-Host "  青禾校园 · 本地网站已启动" -ForegroundColor Green
Write-Host "  本机访问: http://localhost:$Port/"
foreach ($ip in [System.Net.Dns]::GetHostAddresses([System.Net.Dns]::GetHostName()) | Where-Object { $_.AddressFamily -eq 'InterNetwork' }) {
  Write-Host "  局域网访问: http://$($ip.IPAddressToString):$Port/"
}
Write-Host "  按 Ctrl+C 停止服务"
Write-Host ""

if ($Open) { Start-Process "http://localhost:$Port/" | Out-Null }

while ($true) {
  $client = $listener.AcceptTcpClient()
  try {
    $client.ReceiveTimeout = 5000
    $client.SendTimeout = 15000
    $stream = $client.GetStream()
    $reader = [System.IO.StreamReader]::new($stream, [System.Text.Encoding]::ASCII, $false, 1024, $true)

    $requestLine = $reader.ReadLine()
    if ([string]::IsNullOrWhiteSpace($requestLine)) { $client.Close(); continue }
    while ($true) {
      $line = $reader.ReadLine()
      if ([string]::IsNullOrEmpty($line)) { break }
    }

    $parts = $requestLine.Split(' ')
    $method = if ($parts.Length -gt 0) { $parts[0].ToUpperInvariant() } else { 'GET' }
    $rawPath = if ($parts.Length -gt 1) { $parts[1] } else { '/' }
    $path = [System.Uri]::UnescapeDataString(($rawPath -split '\?')[0])
    if ([string]::IsNullOrEmpty($path)) { $path = '/' }

    $relative = $path.TrimStart('/')
    $full = if ([string]::IsNullOrEmpty($relative)) { $Root } else { [System.IO.Path]::GetFullPath((Join-Path $Root $relative)) }
    $status = $null
    $body = $null
    $type = 'text/plain; charset=utf-8'

    if ($full -ne $Root -and -not $full.StartsWith($RootPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
      $status = '403 Forbidden'
      $body = [System.Text.Encoding]::UTF8.GetBytes('403 Forbidden')
      $type = 'text/plain; charset=utf-8'
    }
    elseif ($full -eq $Root -or (Test-Path -LiteralPath $full -PathType Container)) {
      $full = Join-Path $full 'index.html'
      $status = $null
    }

    if (-not $status) {
      if (Test-Path -LiteralPath $full -PathType Leaf) {
        $status = '200 OK'
        $body = [System.IO.File]::ReadAllBytes($full)
        $ext = [System.IO.Path]::GetExtension($full).ToLowerInvariant()
        $type = $mime[$ext]
        if (-not $type) { $type = 'application/octet-stream' }
      } else {
        $status = '404 Not Found'
        $body = [System.Text.Encoding]::UTF8.GetBytes('404 Not Found')
        $type = 'text/plain; charset=utf-8'
      }
    }

    $headers = "HTTP/1.1 $status`r`nContent-Type: $type`r`nContent-Length: $($body.Length)`r`nCache-Control: no-cache`r`nConnection: close`r`n"
    if ($full -and $full.EndsWith('.apk', [System.StringComparison]::OrdinalIgnoreCase)) {
      $headers += "Content-Disposition: attachment; filename=`"QingheCampus-v1.0.0.apk`"`r`n"
    }
    $headers += "`r`n"

    $headerBytes = [System.Text.Encoding]::ASCII.GetBytes($headers)
    $stream.Write($headerBytes, 0, $headerBytes.Length)
    if ($method -ne 'HEAD') {
      $stream.Write($body, 0, $body.Length)
    }
    $stream.Flush()

    $displayPath = if ($relative) { $relative } else { 'index.html' }
    Write-Host ("{0} {1} -> {2}" -f $method, $displayPath, $status)
  }
  catch {
    Write-Host ("请求处理失败: {0}" -f $_.Exception.Message) -ForegroundColor DarkYellow
  }
  finally {
    $client.Close()
  }
}
