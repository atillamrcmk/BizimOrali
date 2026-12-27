# Yerel Supabase'i durdurur. Veritabanı içeriği saklanır, bir sonraki başlatmada geri gelir.
. "$PSScriptRoot\_common.ps1"
if (-not (Test-Distro)) { Stop-WithError "WSL dağıtımı '$Distro' yok." }

Write-Step 'Supabase durduruluyor'
if ((Invoke-Supabase @('stop')) -ne 0) { Stop-WithError 'Supabase durdurulamadı.' }
# Yalnızca bu projenin dağıtımı kapatılır; diğer WSL dağıtımları etkilenmez.
& wsl.exe --terminate $Distro | Out-Null
Write-Host "`nBackend durdu, veriler korundu." -ForegroundColor Green
