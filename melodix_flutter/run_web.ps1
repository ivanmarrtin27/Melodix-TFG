# Melodix — arranque web en este PC (Windows)
# Abre Opera en http://127.0.0.1:8080 (NO uses 0.0.0.0). Guest funciona.

$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

$env:Path = "C:\Users\FA506\develop\flutter\bin;" + $env:Path
$env:TEMP = "C:\Temp\flutter-build"
$env:TMP = $env:TEMP

if (-not (Test-Path $env:TEMP)) {
  New-Item -ItemType Directory -Path $env:TEMP -Force | Out-Null
}

Write-Host "Melodix web → http://127.0.0.1:8080  (Opera / navegador)" -ForegroundColor Cyan
flutter run -d web-server --web-port=8080 --web-hostname=0.0.0.0
