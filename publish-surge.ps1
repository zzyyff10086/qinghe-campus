$ErrorActionPreference = 'Stop'
$site = $PSScriptRoot
$stage = Join-Path $site '.tools\surge-public'
$node = Join-Path $site '.tools\node\node-v26.14.0-win-x64\node.exe'
$surge = Join-Path $site '.tools\surge-cli\node_modules\surge\bin\surge'
$acctFile = Join-Path $site '.tools\surge-account.json'

if (-not (Test-Path -LiteralPath $node)) {
  Write-Host "缺少 Node 运行环境（.tools\node），无法发布。" -ForegroundColor Red
  exit 1
}
if (-not (Test-Path -LiteralPath $acctFile)) {
  Write-Host "缺少 Surge 账号信息（.tools\surge-account.json），无法发布。" -ForegroundColor Red
  exit 1
}

New-Item -ItemType Directory -Force $stage | Out-Null
foreach ($f in @('index.html', 'favicon.svg', 'QingheCampus-v1.0.0.apk')) {
  Copy-Item (Join-Path $site $f) $stage -Force
}

$acct = Get-Content $acctFile -Raw | ConvertFrom-Json
$env:SURGE_TOKEN = $acct.token

Write-Host ""
Write-Host "正在发布到 Surge.sh ..." -ForegroundColor Green
& $node $surge --project $stage --domain 'qinghe-campus.surge.sh'

Write-Host ""
Write-Host "备用地址：https://qinghe-campus.surge.sh/" -ForegroundColor Green
