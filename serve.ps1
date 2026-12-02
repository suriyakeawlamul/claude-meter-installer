# Serve the installer at http://localhost:8080 (WebSerial needs https or localhost) and open it.
# Usage:  powershell -ExecutionPolicy Bypass -File installer\serve.ps1
$here = $PSScriptRoot
if (-not (Test-Path (Join-Path $here 'firmware\claude-meter.bin'))) {
  Write-Host 'No firmware yet - running build.ps1 first...'
  & (Join-Path $here 'build.ps1')
}
Start-Process 'http://localhost:8080/'
Write-Host 'Installer running at http://localhost:8080  (Ctrl+C to stop)'
python -m http.server 8080 --bind 127.0.0.1 --directory $here
