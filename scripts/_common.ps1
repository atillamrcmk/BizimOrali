# Diğer betiklerin ortak yardımcıları. Doğrudan çalıştırılmaz.
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$env:WSL_UTF8 = '1'

$Root = Split-Path $PSScriptRoot -Parent
$Mobile = Join-Path $Root 'frontend\mobile'
$Backend = Join-Path $Root 'backend'
$Distro = 'BizimOrali'
$ApiUrl = 'http://127.0.0.1:54321'

function Write-Step([string]$Text) { Write-Host "`n==> $Text" -ForegroundColor Cyan }
function Write-Ok([string]$Text) { Write-Host "  [TAMAM] $Text" -ForegroundColor Green }
function Write-Note([string]$Text) { Write-Host "  [UYARI] $Text" -ForegroundColor Yellow }
function Stop-WithError([string]$Text) { Write-Host "`nHATA: $Text" -ForegroundColor Red; exit 1 }

# PATH, FLUTTER_ROOT ve kullanıcı klasörü sırasıyla denenir.
function Find-Flutter {
    $cmd = Get-Command flutter.bat -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $roots = @($env:FLUTTER_ROOT, "$env:USERPROFILE\flutter", 'C:\flutter', 'C:\src\flutter') | Where-Object { $_ }
    foreach ($r in $roots) { if (Test-Path "$r\bin\flutter.bat") { return "$r\bin\flutter.bat" } }
    return $null
}

function Find-Adb {
    $roots = @($env:ANDROID_HOME, $env:ANDROID_SDK_ROOT, "$env:LOCALAPPDATA\Android\Sdk") | Where-Object { $_ }
    foreach ($r in $roots) { if (Test-Path "$r\platform-tools\adb.exe") { return "$r\platform-tools\adb.exe" } }
    return $null
}

function Invoke-Flutter([string[]]$Arguments) {
    $flutter = Find-Flutter
    if (-not $flutter) { Stop-WithError 'Flutter bulunamadı. FLUTTER_ROOT değişkenini Flutter klasörüne ayarla.' }
    Push-Location $Mobile
    try { & $flutter @Arguments | Out-Host } finally { Pop-Location }
    if ($LASTEXITCODE -ne 0) { Stop-WithError "flutter $($Arguments[0]) başarısız oldu (kod $LASTEXITCODE)." }
}

function Test-Distro {
    if (-not (Get-Command wsl.exe -ErrorAction SilentlyContinue)) { return $false }
    return @(& wsl.exe --list --quiet | ForEach-Object { $_.Trim() }) -contains $Distro
}

# Yalnızca yerel ortamı yöneten komutlar buradan geçer; uzak projeye bağlanan komut yoktur.
function Invoke-Supabase([string[]]$Arguments) {
    & wsl.exe -d $Distro -u root --cd $Backend -- bash ../scripts/sb.sh @Arguments | Out-Host
    return $LASTEXITCODE
}

function Test-Backend {
    try { return (Invoke-WebRequest "$ApiUrl/auth/v1/health" -UseBasicParsing -TimeoutSec 5 -Headers @{ apikey = 'x' }).StatusCode -eq 200 }
    catch { return $null -ne $_.Exception.Response }
}

# CLI çıktısından yalnızca herkese açık anahtar alınır; gizli anahtarlar WSL dışına çıkmaz.
function Get-LocalPublishableKey {
    $line = & wsl.exe -d $Distro -u root --cd $Backend -- bash -c 'bash ../scripts/sb.sh status -o env 2>/dev/null | grep ^PUBLISHABLE_KEY='
    if (-not $line) { return $null }
    return (@($line)[0] -replace '^PUBLISHABLE_KEY=', '').Trim('"', ' ')
}

function Get-ConfigPath([string]$Mode) {
    $path = Join-Path $Mobile "config\$Mode.json"
    if (-not (Test-Path $path)) { Stop-WithError "$path yok. Önce scripts\setup-frontend.ps1 çalıştır." }
    return "config/$Mode.json"
}
