# Build the firmware and package it for the web installer.
# Produces installer/firmware/claude-meter.bin (merged: bootloader + partitions + app) and manifest.json.
# Usage:  powershell -ExecutionPolicy Bypass -File installer\build.ps1
$ErrorActionPreference = 'Stop'
$here = $PSScriptRoot
$fw = Join-Path (Split-Path -Parent $here) 'firmware'
$pio = Join-Path $env:USERPROFILE '.platformio\packages'
$build = Join-Path $fw '.pio\build\c3mini'

Write-Host 'Building firmware...'
Push-Location $fw
python -m platformio run
if ($LASTEXITCODE) { Pop-Location; throw 'PlatformIO build failed' }
Pop-Location

$outDir = Join-Path $here 'firmware'
New-Item -ItemType Directory -Force $outDir | Out-Null
$out = Join-Path $outDir 'claude-meter.bin'

Write-Host 'Merging images...'
python (Join-Path $pio 'tool-esptoolpy\esptool.py') --chip esp32c3 merge_bin -o $out `
  --flash_mode dio --flash_freq 80m --flash_size 4MB `
  0x0 (Join-Path $build 'bootloader.bin') `
  0x8000 (Join-Path $build 'partitions.bin') `
  0xe000 (Join-Path $pio 'framework-arduinoespressif32\tools\partitions\boot_app0.bin') `
  0x10000 (Join-Path $build 'firmware.bin')
if ($LASTEXITCODE) { throw 'merge_bin failed' }

$version = Get-Date -Format 'yyyy.MM.dd-HHmm'
$manifest = [ordered]@{
  name = 'Claude Meter'
  version = $version
  new_install_prompt_erase = $true
  builds = @(@{ chipFamily = 'ESP32-C3'; parts = @(@{ path = 'firmware/claude-meter.bin'; offset = 0 }) })
}
[IO.File]::WriteAllText((Join-Path $here 'manifest.json'), ($manifest | ConvertTo-Json -Depth 6))   # UTF-8, no BOM

Copy-Item (Join-Path $fw 'assets\connecting_preview.png') (Join-Path $here 'preview.png') -Force
$kb = [Math]::Round((Get-Item $out).Length / 1024)
Write-Host "Done: version $version, claude-meter.bin $kb KB"
