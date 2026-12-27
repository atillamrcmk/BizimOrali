# Tüm denetimleri çalıştırır. Backend testleri yalnızca yerel Supabase'e bağlanır.
#   -SkipBackend   yalnızca mobil testler
#   -Integration   açık emülatörde uçtan uca akış testi
param([switch]$SkipBackend, [switch]$Integration)
. "$PSScriptRoot\_common.ps1"

Write-Step 'Gizli anahtar taraması'
# Git'e girecek dosyalar taranır. Bulunan değerin kendisi ekrana yazılmaz.
$patterns = 'sb_secret_[A-Za-z0-9_-]{20,}', 'sbp_[a-f0-9]{40}', '-----BEGIN [A-Z ]*PRIVATE KEY-----', 'AIza[A-Za-z0-9_-]{35}', 'GOCSPX-[A-Za-z0-9_-]{20,}', 'eyJ[A-Za-z0-9_-]{15,}\.eyJ[A-Za-z0-9_-]{20,}\.'
$files = & git -C $Root -c core.quotepath=off ls-files --cached --others --exclude-standard
if ($LASTEXITCODE -ne 0) { Stop-WithError 'git ls-files çalışmadı.' }
$hits = foreach ($f in $files) {
    $path = Join-Path $Root $f
    if ((Test-Path -LiteralPath $path) -and (Get-Item -LiteralPath $path).Length -lt 5MB) {
        Select-String -LiteralPath $path -Pattern $patterns -List | ForEach-Object { "${f}:$($_.LineNumber)" }
    }
}
if ($hits) { $hits | ForEach-Object { Write-Host "  $_" -ForegroundColor Red }; Stop-WithError 'Olası gizli anahtar bulundu.' }
Write-Ok "$(@($files).Count) dosya temiz"

Write-Step 'Dart analizi'
Invoke-Flutter @('analyze')
Write-Step 'Mobil testler'
Invoke-Flutter @('test')

if ($SkipBackend) { Write-Note 'Backend testleri atlandı.' }
else {
    if (-not (Test-Distro) -or -not (Test-Backend)) { Stop-WithError 'Yerel backend kapalı. scripts\start-backend.ps1 çalıştır veya -SkipBackend kullan.' }
    Write-Step 'Veritabanı testleri (pgTAP)'
    if ((Invoke-Supabase @('test', 'db')) -ne 0) { Stop-WithError 'Veritabanı testleri başarısız.' }
    Write-Step 'HTTP testleri'
    if (-not (Get-Command node -ErrorAction SilentlyContinue)) { Stop-WithError 'Node.js bulunamadı.' }
    $env:SUPABASE_URL = $ApiUrl
    $env:SUPABASE_PUBLISHABLE_KEY = Get-LocalPublishableKey
    try {
        $tests = @(Get-ChildItem "$Backend\tests\*.test.mjs" | ForEach-Object FullName)
        & node --test @tests | Out-Host
        if ($LASTEXITCODE -ne 0) { Stop-WithError 'HTTP testleri başarısız.' }
    }
    finally { Remove-Item Env:SUPABASE_URL, Env:SUPABASE_PUBLISHABLE_KEY -ErrorAction SilentlyContinue }
}

if ($Integration) {
    Write-Step 'Uçtan uca akış'
    if (-not (Test-Backend)) { Stop-WithError 'Uçtan uca test yerel backend ister.' }
    $adb = Find-Adb
    $emulator = if ($adb) { & $adb devices | Where-Object { $_ -match '^(emulator-\d+)\tdevice$' } | ForEach-Object { ($_ -split '\t')[0] } | Select-Object -First 1 }
    if (-not $emulator) { Stop-WithError 'Açık emülatör yok.' }
    Invoke-Flutter @('test', 'integration_test', '-d', $emulator, "--dart-define-from-file=$(Get-ConfigPath 'local')")
}
Write-Host "`nÇalıştırılan tüm testler geçti." -ForegroundColor Green
