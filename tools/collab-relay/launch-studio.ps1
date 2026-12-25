param(
    [Parameter(Mandatory = $true)]
    [string]$StudioExe,
    [string]$Room = "nzumari-test",
    [string]$Name = "Composer"
)
$ErrorActionPreference = "Stop"
$resolvedExe = (Resolve-Path $StudioExe).Path
$env:COLLAB_SERVER = "ws://127.0.0.1:8787"
$env:COLLAB_ROOM = $Room
$env:COLLAB_NAME = $Name
Write-Host "Room: $Room | Name: $Name | Relay: $env:COLLAB_SERVER"
Start-Process -FilePath $resolvedExe
