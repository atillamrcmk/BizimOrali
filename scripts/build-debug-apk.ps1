# Geliştirme APK'sı üretir. Debug anahtarıyla imzalıdır, mağazaya yüklenemez.
param([switch]$Demo)
. "$PSScriptRoot\_common.ps1"
$mode = if ($Demo) { 'demo' } else { 'local' }
Write-Step "Debug APK, mod: $mode"
Invoke-Flutter @('build', 'apk', '--debug', "--dart-define-from-file=$(Get-ConfigPath $mode)")
New-Item -ItemType Directory -Force "$Root\artifacts" | Out-Null
$out = "$Root\artifacts\bizimorali-$mode-debug.apk"
Copy-Item "$Mobile\build\app\outputs\flutter-apk\app-debug.apk" $out -Force
Write-Ok ("{0}  ({1:N0} MB)" -f $out, ((Get-Item $out).Length / 1MB))
if (-not $Demo) { Write-Note 'Bu APK yerel backend adresini içerir; başka telefonda sunucuya bağlanamaz. Paylaşmak için -Demo kullan.' }
