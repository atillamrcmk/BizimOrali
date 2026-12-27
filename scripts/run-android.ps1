# Uygulamayı bağlı telefonda veya açık emülatörde çalıştırır.
#   .\scripts\run-android.ps1            yerel backend ile
#   .\scripts\run-android.ps1 -Demo      backend olmadan, örnek verilerle
param([switch]$Demo, [string]$Device)
. "$PSScriptRoot\_common.ps1"

$adb = Find-Adb
if (-not $adb) { Stop-WithError 'Android SDK bulunamadı.' }
$devices = @(& $adb devices | Select-Object -Skip 1 | Where-Object { $_ -match '\tdevice$' } | ForEach-Object { ($_ -split '\t')[0] })
if (-not $devices.Count) { Stop-WithError 'Bağlı cihaz yok. Emülatör aç veya telefonda USB hata ayıklamayı etkinleştir.' }
if (-not $Device) { $Device = $devices[0] }
if ($devices -notcontains $Device) { Stop-WithError "'$Device' bağlı değil. Bağlı olanlar: $($devices -join ', ')" }

$mode = if ($Demo) { 'demo' } else { 'local' }
$config = Get-ConfigPath $mode
$extra = @()
if (-not $Demo) {
    if (-not (Test-Backend)) { Stop-WithError 'Yerel backend kapalı. Önce scripts\start-backend.ps1 çalıştır.' }
    if ($Device -notlike 'emulator-*') {
        # Telefonun 127.0.0.1 adresi USB üzerinden bilgisayara yönlenir; güvenlik duvarı ayarı gerekmez.
        & $adb -s $Device reverse tcp:54321 tcp:54321 | Out-Null
        if ($LASTEXITCODE -ne 0) { Stop-WithError 'adb reverse başarısız.' }
        $extra = @('--dart-define=SUPABASE_URL=http://127.0.0.1:54321')
    }
}
Write-Step "$Device, mod: $mode"
Invoke-Flutter (@('run', '-d', $Device, "--dart-define-from-file=$config") + $extra)
