$ErrorActionPreference = 'Stop'
$site = $PSScriptRoot
$port = 8787
$base = "http://127.0.0.1:$port/"

function Test-Site {
  try {
    $client = [System.Net.Sockets.TcpClient]::new()
    $client.Connect('127.0.0.1', $port)
    $client.Close()
    return $true
  } catch {
    return $false
  }
}

$server = $null
if (-not (Test-Site)) {
  Write-Host "正在启动本地网站..." -ForegroundColor Green
  $server = Start-Process powershell -ArgumentList '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "$site\serve.ps1", '-Port', $port -WindowStyle Hidden -PassThru
  Start-Sleep -Seconds 2
}

$cf = (Get-Command cloudflared -ErrorAction SilentlyContinue).Source
if (-not $cf) {
  foreach ($p in @("$env:ProgramFiles\cloudflared\cloudflared.exe", "${env:ProgramFiles(x86)}\cloudflared\cloudflared.exe")) {
    if (Test-Path -LiteralPath $p) { $cf = $p; break }
  }
}
if (-not $cf) {
  Write-Host "未找到 cloudflared。" -ForegroundColor Red
  Write-Host "请先安装：winget install --id Cloudflare.cloudflared -e"
  if ($server) { Stop-Process -Id $server.Id -Force -ErrorAction SilentlyContinue }
  exit 1
}

Write-Host ""
Write-Host "正在生成公网地址，请稍候..." -ForegroundColor Green
Write-Host "生成后把 https://xxxx.trycloudflare.com 发给别人即可。"
Write-Host "关闭本窗口会断开公网访问。"
Write-Host ""

try {
  & $cf tunnel --url $base --no-autoupdate
}
finally {
  if ($server) { Stop-Process -Id $server.Id -Force -ErrorAction SilentlyContinue }
}
