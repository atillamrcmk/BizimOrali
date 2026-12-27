# Paketleri indirir, yapılandırma dosyalarını oluşturur ve üretilen kodu yeniler.
. "$PSScriptRoot\_common.ps1"

Write-Step 'Yapılandırma dosyaları'
foreach ($m in 'local', 'demo') {
    $target = "$Mobile\config\$m.json"
    if (Test-Path $target) { Write-Ok "config\$m.json var, dokunulmadı"; continue }
    Copy-Item "$Mobile\config\$m.example.json" $target
    Write-Ok "config\$m.json oluşturuldu"
}
$local = "$Mobile\config\local.json"
$text = [IO.File]::ReadAllText($local)
if ($text.Contains('yerel-publishable-anahtar')) {
    $key = if ((Test-Distro) -and (Test-Backend)) { Get-LocalPublishableKey } else { $null }
    if ($key) {
        [IO.File]::WriteAllText($local, $text.Replace('yerel-publishable-anahtar', $key))
        Write-Ok 'Yerel publishable anahtar yazıldı'
    }
    else { Write-Note 'Backend kapalı. scripts\start-backend.ps1 sonrasında bu betiği yeniden çalıştır.' }
}

Write-Step 'Paketler'
Invoke-Flutter @('pub', 'get')
Write-Step 'Kod üretimi'
Invoke-Flutter @('pub', 'run', 'build_runner', 'build')
Write-Host "`nMobil proje hazır." -ForegroundColor Green
