# Yayın APK'sı üretir.
#   Gerekli: frontend\mobile\config\production.json ve android\key.properties
#   -AllowUnsigned  imza anahtarı yokken derlemeyi denetlemek için; çıkan APK kurulamaz.
#   -AppBundle      Google Play için .aab üretir
param([switch]$AllowUnsigned, [switch]$AppBundle, [string]$ConfigName = 'production')
. "$PSScriptRoot\_common.ps1"

Write-Step 'Yapılandırma denetimi'
$path = "$Mobile\config\$ConfigName.json"
if (-not (Test-Path $path)) { Stop-WithError "$path yok. config\production.example.json dosyasını kopyalayıp doldur." }
$raw = [IO.File]::ReadAllText($path)
if ($raw -match 'sb_secret_|service_role') { Stop-WithError 'Yapılandırmada gizli anahtar var. Yalnızca publishable anahtar kullan.' }
$cfg = $raw | ConvertFrom-Json | Select-Object APP_MODE, SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY, PRIVACY_POLICY_URL, TERMS_URL
if ($cfg.APP_MODE -ne 'connected') { Stop-WithError 'APP_MODE connected olmalı.' }
if ($cfg.SUPABASE_URL -notmatch '^https://' -or $cfg.SUPABASE_URL -match 'PROJE-REF') { Stop-WithError 'SUPABASE_URL gerçek bir https adresi olmalı.' }
if ($cfg.SUPABASE_PUBLISHABLE_KEY -notmatch '^sb_publishable_') { Stop-WithError 'SUPABASE_PUBLISHABLE_KEY sb_publishable_ ile başlamalı.' }
foreach ($k in 'PRIVACY_POLICY_URL', 'TERMS_URL') { if (-not $cfg.$k) { Write-Note "$k boş. Mağaza yayını için gerekli." } }

$signed = Test-Path "$Mobile\android\key.properties"
if (-not $signed -and -not $AllowUnsigned) { Stop-WithError 'android\key.properties yok. İmza anahtarı adımları: docs\SETUP_WINDOWS.md.' }

$kind = if ($AppBundle) { 'appbundle' } else { 'apk' }
Write-Step "Release $kind"
$symbols = "$Root\artifacts\symbols"
New-Item -ItemType Directory -Force $symbols | Out-Null
Invoke-Flutter @('build', $kind, '--release', '--obfuscate', "--split-debug-info=$symbols", "--dart-define-from-file=config/$ConfigName.json")
$built = if ($AppBundle) { "$Mobile\build\app\outputs\bundle\release\app-release.aab" }
else { Get-ChildItem "$Mobile\build\app\outputs\apk\release\*.apk" | Sort-Object LastWriteTime | Select-Object -Last 1 -ExpandProperty FullName }
$suffix = if ($signed) { 'release' } else { 'release-IMZASIZ' }
$out = "$Root\artifacts\bizimorali-$suffix$([IO.Path]::GetExtension($built))"
Copy-Item $built $out -Force
Write-Ok ("{0}  ({1:N0} MB)" -f $out, ((Get-Item $out).Length / 1MB))
if (-not $signed) { Write-Note 'APK imzasızdır: telefona kurulamaz, mağazaya yüklenemez.' }
