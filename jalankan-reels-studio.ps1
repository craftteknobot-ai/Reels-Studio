# ============================================
# REELS STUDIO AI - PowerShell Server Launcher
# Klik dua kali jalankan-reels-studio.bat
# ============================================

$ErrorActionPreference = "Stop"
$projectDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$url = "http://127.0.0.1:5188"
$logDir = Join-Path $projectDir ".freebuff"
if (-not (Test-Path $logDir)) { New-Item -ItemType Directory -Path $logDir | Out-Null }

Write-Host ""
Write-Host "  ==========================================" -ForegroundColor Cyan
Write-Host "  |      REELS STUDIO AI - Server          |" -ForegroundColor Cyan
Write-Host "  ==========================================" -ForegroundColor Cyan
Write-Host ""

# Cari Bun
$candidates = @(
    "$env:LOCALAPPDATA\Programs\@codebufffreebuff-desktop\resources\bun\bun.exe",
    "$env:LOCALAPPDATA\Programs\freebuff-desktop\resources\bun\bun.exe",
    "$env:USERPROFILE\.bun\bin\bun.exe"
)
$bun = $null
$cmd = Get-Command bun -ErrorAction SilentlyContinue
if ($cmd) { $bun = $cmd.Source }
if (-not $bun) {
    foreach ($c in $candidates) {
        if ($c -and (Test-Path $c)) { $bun = $c; break }
    }
}
if (-not $bun) {
    Write-Host "[!] Bun tidak ditemukan. Pasang Bun dari https://bun.sh lalu coba lagi." -ForegroundColor Red
    Read-Host "Tekan Enter untuk menutup"
    exit 1
}

Set-Location $projectDir

if (-not (Test-Path (Join-Path $projectDir "node_modules"))) {
    Write-Host "[*] Menginstall paket (sekali saja, butuh koneksi internet)..." -ForegroundColor Yellow
    & $bun install
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[!] Gagal menginstall paket." -ForegroundColor Red
        Read-Host "Tekan Enter untuk menutup"
        exit 1
    }
}

Write-Host "[*] Server berjalan di $url" -ForegroundColor Cyan
Write-Host "[*] Browser akan terbuka otomatis dalam beberapa detik." -ForegroundColor Gray
Write-Host "[*] Tekan Ctrl+C di jendela ini untuk menghentikan server." -ForegroundColor Gray
Write-Host ""

try {
    Start-Job -ScriptBlock {
        param($target)
        Start-Sleep -Seconds 4
        Start-Process $target
    } -ArgumentList $url | Out-Null
} catch { }

& $bun run dev
