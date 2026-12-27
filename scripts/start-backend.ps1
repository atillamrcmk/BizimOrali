# Yerel Supabase'i başlatır. Var olan verileri korur.
# -Reset: yerel veritabanını silip migration ve seed ile yeniden kurar (onay ister).
param([switch]$Reset)
. "$PSScriptRoot\_common.ps1"

if (-not (Test-Distro)) { Stop-WithError "WSL dağıtımı '$Distro' yok. docs\SETUP_WINDOWS.md, 'Yerel backend' bölümünü izle." }

Write-Step 'WSL ve Docker'
# WSL boşta kalınca dağıtımı kapatır; bu gizli süreç açık tutar. stop-backend.ps1 sonlandırır.
$alive = & wsl.exe -d $Distro -u root -- bash -c "pgrep -fx 'sleep infinity' || true"
if (-not $alive) { Start-Process wsl.exe -ArgumentList "-d $Distro -u root -- sleep infinity" -WindowStyle Hidden }
Write-Ok 'Hazır'

Write-Step 'Supabase'
# CLI açılışta gizli yerel anahtarları da yazar; çıktı bu yüzden günlüğe alınır, ekrana basılmaz.
$log = '/tmp/bizimorali-start.log'
& wsl.exe -d $Distro -u root --cd $Backend -- bash -c "bash ../scripts/sb.sh start -x studio,imgproxy,logflare,vector,realtime,supavisor,postgres-meta > $log 2>&1"
if ($LASTEXITCODE -ne 0) {
    & wsl.exe -d $Distro -u root -- bash -c "grep -viE 'key|secret|jwt|token' $log | tail -n 15" | Out-Host
    Stop-WithError 'Supabase başlatılamadı.'
}
# Edge Functions kapsayıcısı WSL kapanıp açıldığında durmuş kalabiliyor.
& wsl.exe -d $Distro -u root -- docker start supabase_edge_runtime_bizimorali | Out-Null

if ($Reset) {
    $answer = Read-Host 'YEREL veritabanındaki tüm veriler silinecek. Devam etmek için EVET yaz'
    if ($answer -cne 'EVET') { Stop-WithError 'Sıfırlama iptal edildi. Backend açık bırakıldı.' }
    if ((Invoke-Supabase @('db', 'reset', '--local')) -ne 0) { Stop-WithError 'Sıfırlama başarısız.' }
}

for ($i = 0; $i -lt 20 -and -not (Test-Backend); $i++) { Start-Sleep -Seconds 1 }
if (-not (Test-Backend)) { Stop-WithError "$ApiUrl yanıt vermiyor." }
Write-Ok "API      $ApiUrl"
Write-Ok 'E-posta  http://127.0.0.1:54324  (kayıt ve şifre sıfırlama iletileri)'
Write-Host "`nBackend hazır." -ForegroundColor Green
