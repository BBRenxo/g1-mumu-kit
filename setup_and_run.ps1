$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

Write-Host "[*] Checking Python..." -ForegroundColor Cyan
if (-not (Get-Command python -ErrorAction SilentlyContinue)) {
    Write-Host "[x] Python 3 not found in PATH. Install Python 3.10+ from https://www.python.org/downloads/ and re-run." -ForegroundColor Red
    exit 1
}
python --version

Write-Host "[*] Installing Python dependencies (frida, frida-tools)..." -ForegroundColor Cyan
python -m pip install -r "$PSScriptRoot\requirements.txt"

Write-Host "[*] Searching for MuMu Player..." -ForegroundColor Cyan
$mgr = Get-ChildItem "C:\Program Files\Netease", "C:\Program Files\MuMu*", "D:\Program Files\Netease", "D:\Program Files\MuMu*" -Filter "MuMuManager.exe" -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName

if (-not $mgr) {
    Write-Host "[!] MuMu Player not found." -ForegroundColor Yellow
    if (Get-Command winget -ErrorAction SilentlyContinue) {
        $ans = Read-Host "Install MuMu Player via winget now? (y/N)"
        if ($ans -match "^[yY]") {
            winget install --id Netease.MuMuPlayer -e --accept-source-agreements --accept-package-agreements
            $mgr = Get-ChildItem "C:\Program Files\Netease", "C:\Program Files\MuMu*" -Filter "MuMuManager.exe" -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName
        }
    }
    if (-not $mgr) {
        Write-Host "[!] Download & install MuMu Player manually from: https://www.mumuplayer.com/" -ForegroundColor Yellow
        Write-Host "[!] After installing and booting it once, re-run this script." -ForegroundColor Yellow
        exit 1
    }
}

Write-Host "[+] Found MuMuManager: $mgr" -ForegroundColor Green
$adb = Join-Path (Split-Path $mgr) "adb.exe"
if (-not (Test-Path $adb)) {
    $adb = Get-ChildItem (Split-Path (Split-Path $mgr)) -Filter "adb.exe" -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName
}

$rootState = (& $mgr setting -v 0 -k root_permission) | Out-String
if ($rootState -notmatch '"true"') {
    Write-Host "[*] Enabling root_permission on MuMu VM 0 and restarting..." -ForegroundColor Cyan
    & $mgr setting -v 0 -k root_permission -val true | Out-Null
    & $mgr control -v 0 restart | Out-Null
    Write-Host "[*] Waiting 20s for MuMu Android to boot..." -ForegroundColor Cyan
    Start-Sleep -Seconds 20
}

$infoJson = (& $mgr info -v 0) | Out-String
$port = 16384
if ($infoJson -match '"adb_port"\s*:\s*(\d+)') {
    $port = $Matches[1]
}

if ($adb -and (Test-Path $adb)) {
    Write-Host "[*] Connecting ADB to 127.0.0.1:$port and enabling adb root..." -ForegroundColor Cyan
    & $adb connect "127.0.0.1:$port"
    & $adb -s "127.0.0.1:$port" root
    & $adb connect "127.0.0.1:$port"
}

Write-Host ""
Write-Host "[+] Ready! Make sure inside MuMu you have:" -ForegroundColor Green
Write-Host "    1. Signed into Play Store with a secondary Google account" -ForegroundColor Green
Write-Host "    2. Installed Google One (com.google.android.apps.subscriptions.red)" -ForegroundColor Green
Write-Host ""
python "$PSScriptRoot\main.py"
