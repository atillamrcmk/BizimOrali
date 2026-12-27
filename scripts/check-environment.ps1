# Bilgisayarda gerekli araçları denetler. Hiçbir şey kurmaz veya değiştirmez.
. "$PSScriptRoot\_common.ps1"
$missing = 0
function Test-Tool([string]$Name, [bool]$Found, [string]$Detail, [string]$Fix) {
    if ($Found) { Write-Ok "$Name  $Detail" } else { Write-Host "  [EKSİK] $Name  $Fix" -ForegroundColor Red; $script:missing++ }
}

Write-Step 'Mobil geliştirme'
$flutter = Find-Flutter
Test-Tool 'Flutter' ([bool]$flutter) "$flutter" 'https://docs.flutter.dev/get-started adresinden kur.'
$adb = Find-Adb
Test-Tool 'Android SDK' ([bool]$adb) "$adb" 'Android Studio ile Android SDK kur.'
if ($adb) {
    $devices = @(& $adb devices | Select-Object -Skip 1 | Where-Object { $_ -match '\tdevice$' })
    if ($devices.Count) { Write-Ok "Bağlı cihaz: $($devices.Count)" } else { Write-Note 'Bağlı cihaz veya açık emülatör yok.' }
}

Write-Step 'Yerel backend'
Test-Tool 'WSL dağıtımı' (Test-Distro) $Distro 'Kurulum: docs\SETUP_WINDOWS.md, "Yerel backend" bölümü.'
if (Test-Backend) { Write-Ok "Supabase çalışıyor: $ApiUrl" } else { Write-Note 'Supabase kapalı. Başlatmak için: scripts\start-backend.ps1' }
Test-Tool 'Node.js' ([bool](Get-Command node -ErrorAction SilentlyContinue)) '' 'Backend HTTP testleri için Node.js 20 veya üstünü kur.'

Write-Step 'Yapılandırma'
foreach ($m in 'local', 'demo') {
    if (Test-Path "$Mobile\config\$m.json") { Write-Ok "config\$m.json" } else { Write-Note "config\$m.json yok. scripts\setup-frontend.ps1 oluşturur." }
}
$ram = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB)
if ($ram -lt 16) { Write-Note "Bellek $ram GB. Emülatör, Gradle ve backend birlikte ağır gelebilir; gerçek telefon kullan." }

if ($missing) { Stop-WithError "$missing gerekli araç eksik." }
Write-Host "`nOrtam hazır." -ForegroundColor Green
