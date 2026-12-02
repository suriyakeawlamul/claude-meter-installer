# Claude Meter — web installer

Browser installer (ESP Web Tools) for the Claude Meter firmware:
ESP32-C3 Super Mini + GC9A01 240×240 round display that shows Claude plan usage
(5-hour session and weekly limits), with a clock, buzzer/LED alerts and a WiFi web app.

**Install:** open the GitHub Pages site in Chrome or Edge on a computer, plug the board in over USB,
and press the install button.

Files:
- `index.html` — installer page
- `manifest.json` — ESP Web Tools manifest
- `firmware/claude-meter.bin` — merged image (bootloader + partitions + app), flashed at offset 0
- `build.ps1` / `serve.ps1` — rebuild the image from source / serve locally

Unofficial personal project; not affiliated with Anthropic.
