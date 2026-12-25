$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot
if (-not (Get-Command node -ErrorAction SilentlyContinue)) { throw "Install Node.js LTS first." }
if (-not (Test-Path (Join-Path $PSScriptRoot "node_modules\ws"))) {
    npm install
    if ($LASTEXITCODE -ne 0) { throw "npm install failed." }
}
Write-Host "Nzumari local collaboration relay: ws://127.0.0.1:8787/<room>"
Write-Host "Keep this window open while testing."
npm start
