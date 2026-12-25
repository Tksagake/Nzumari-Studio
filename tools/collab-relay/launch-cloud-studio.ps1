param(
    [Parameter(Mandatory = $true)]
    [string]$StudioExe,
    [Parameter(Mandatory = $true)]
    [string]$ScoreFile,
    [Parameter(Mandatory = $true)]
    [string]$RelayServer,
    [Parameter(Mandatory = $true)]
    [string]$Room,
    [Parameter(Mandatory = $true)]
    [string]$Token,
    [string]$Name = "Nzumari Composer"
)

$ErrorActionPreference = "Stop"

$resolvedExe = (Resolve-Path $StudioExe).Path
$resolvedScore = (Resolve-Path $ScoreFile).Path
if ($RelayServer -notmatch '^wss://') { throw "Cloud collaboration requires a wss:// relay URL." }
if ($Room -notmatch '^[a-f0-9]{64}$') { throw "Invalid collaboration room identifier." }
if ([string]::IsNullOrWhiteSpace($Token) -or $Token.Length -gt 4096) { throw "Invalid or missing collaboration token." }

$env:COLLAB_SERVER = $RelayServer.TrimEnd('/')
$env:COLLAB_ROOM = $Room
$env:COLLAB_TOKEN = $Token
$env:COLLAB_NAME = $Name

Write-Host "Starting Nzumari Studio collaboration"
Write-Host "Relay: $env:COLLAB_SERVER"
Write-Host "Room:  $Room"
Write-Host "Name:  $Name"
Write-Host "The session token is passed only to this Studio process."

try {
    Start-Process -FilePath $resolvedExe -ArgumentList @("`"$resolvedScore`"")
}
finally {
    Remove-Item Env:COLLAB_TOKEN -ErrorAction SilentlyContinue
    Remove-Item Env:COLLAB_SERVER -ErrorAction SilentlyContinue
    Remove-Item Env:COLLAB_ROOM -ErrorAction SilentlyContinue
    Remove-Item Env:COLLAB_NAME -ErrorAction SilentlyContinue
}
