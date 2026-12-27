# Windows kurulumu

## 1. Araçlar

- Flutter 3.50 veya üstü. PATH'te değilse `FLUTTER_ROOT` ayarlanabilir; betikler `%USERPROFILE%\flutter` klasörünü de dener.
- Android Studio, Android SDK ve bir emülatör
- Node.js 20 veya üstü (yalnızca backend HTTP testleri)

```powershell
.\scripts\check-environment.ps1
```

## 2. Demo modu

```powershell
.\scripts\setup-frontend.ps1
```
```powershell
.\scripts\run-android.ps1 -Demo
```

## 3. Yerel backend (tek seferlik)

Supabase ayrı bir WSL dağıtımında çalışır; Docker Desktop gerekmez, diğer dağıtımlara dokunulmaz. Yaklaşık 8 GB disk ister.

```powershell
wsl --install Ubuntu-24.04 --name BizimOrali --no-launch
```
```powershell
wsl -d BizimOrali -u root -- bash -c "apt-get update && apt-get install -y docker.io curl && systemctl enable --now docker"
```

Supabase CLI'nin `.deb` paketini [resmî sürüm sayfasından](https://github.com/supabase/cli/releases) indir (proje 3.8.0 ile denendi) ve kur:

```powershell
wsl -d BizimOrali -u root --cd "$env:USERPROFILE\Downloads" -- dpkg -i supabase_3.8.0_linux_amd64.deb
```

Sonra:

```powershell
.\scripts\start-backend.ps1
```
```powershell
.\scripts\setup-frontend.ps1
```
```powershell
.\scripts\run-android.ps1
```

İlk açılış imajları indirdiği için uzun sürer. Kaldırmak için `wsl --unregister BizimOrali`; bu, yerel veritabanını da **kalıcı olarak siler**.

> WSL 2 dağıtımları aynı ağı paylaşır. Başka bir dağıtımda Docker çalışıyorsa iptables kuralları çakışabilir; ikisini aynı anda çalıştırmamak en güvenlisidir.

## 4. Gerçek telefon

Geliştirici seçeneklerinden USB hata ayıklamayı aç, kabloyu tak, `.\scripts\run-android.ps1` çalıştır. Betik `adb reverse` ile telefonu yerel sunucuya bağlar; güvenlik duvarı ayarı gerekmez.

## 5. İmza anahtarı

Anahtarı kaybedersen uygulamayı güncelleyemezsin. Git dışında, yedekli bir yerde sakla.

```powershell
& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -genkey -v -keystore "$env:USERPROFILE\bizimorali-upload.jks" -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

`frontend/mobile/android/key.properties` (Git'e girmez):

```
storeFile=C:/Users/<kullanici>/bizimorali-upload.jks
storePassword=...
keyAlias=upload
keyPassword=...
```
```powershell
.\scripts\build-release-apk.ps1 -AppBundle
```

## Sorun giderme

| Belirti | Çözüm |
|---|---|
| Betik engelleniyor | `powershell -ExecutionPolicy Bypass -File .\scripts\...` |
| "Bağlantı yok" ekranı | `check-environment.ps1`; WSL uyuduysa `start-backend.ps1` |
| Bellek yetmiyor (16 GB) | Emülatör yerine telefon kullan, Android Studio'yu kapat |
| Emülatör "unauthorized" | Emülatörü kapatıp aç |
