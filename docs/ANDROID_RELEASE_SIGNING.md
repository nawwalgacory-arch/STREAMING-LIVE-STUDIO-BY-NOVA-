# Android release signing untuk NOVA LIVE STUDIO

Build otomatis mendukung signing release permanen melalui GitHub Actions Secrets. Jangan memakai fingerprint dari APK debug untuk konfigurasi final TikTok Developer.

## 1. Buat keystore sendiri

Jalankan perintah berikut di komputer yang memiliki JDK (Java keytool). Ganti alias dan nama file bila perlu. Buat password yang kuat dan simpan di password manager:

```bash
keytool -genkeypair -v -keystore nova-upload-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias nova-upload
```

Simpan file `nova-upload-key.jks` dan password di tempat aman. Kehilangan keystore/password dapat menghambat pembaruan aplikasi yang sudah didistribusikan. Jangan unggah file keystore ke GitHub repository dan jangan kirim password melalui chat.

## 2. Encode keystore ke Base64

Linux/macOS:

```bash
base64 -w 0 nova-upload-key.jks
```

Di macOS jika opsi `-w` tidak tersedia:

```bash
base64 nova-upload-key.jks | tr -d '\\n'
```

Windows PowerShell:

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("nova-upload-key.jks"))
```

Salin hasil Base64 secara utuh. Itu adalah isi secret, bukan sesuatu yang perlu dimasukkan ke kode sumber.

## 3. Tambahkan GitHub Actions Secrets

Buka repository NOVA → **Settings → Secrets and variables → Actions → New repository secret**. Tambahkan empat secret berikut:

| Secret name | Value |
| --- | --- |
| `NOVA_ANDROID_KEYSTORE_BASE64` | Hasil Base64 dari file keystore |
| `NOVA_ANDROID_KEYSTORE_PASSWORD` | Password keystore |
| `NOVA_ANDROID_KEY_ALIAS` | Alias, misalnya `nova-upload` |
| `NOVA_ANDROID_KEY_PASSWORD` | Password key alias |

Workflow akan memakai keystore ini untuk signing release jika keempat secret tersedia. Jika belum, workflow tetap dapat membuat APK uji dengan debug signing dan menampilkan warning. Jangan daftarkan fingerprint debug tersebut sebagai sertifikat rilis final.

## 4. Jalankan build ulang dan periksa fingerprint

Setelah keempat secrets ditambahkan, jalankan **Actions → Build NOVA Live Studio → Run workflow**. Periksa log langkah **Verify Android application ID and signing certificate**. Pastikan package ID tetap:

`com.nova.nova_live_studio`

Catat SHA-256 certificate dari build yang memakai keystore permanen. Gunakan fingerprint itulah untuk konfigurasi Android di TikTok Developer, setelah memastikan Login Kit dan persyaratan platform di dashboard TikTok.

## Keamanan

- Jangan commit `nova-upload-key.jks`, `key.properties`, atau password ke repository.
- Jangan kirim Client Secret TikTok atau password signing ke chat.
- Simpan salinan cadangan keystore terenkripsi secara offline.
- Signing release hanya menyelesaikan identitas aplikasi; ini tidak memberi izin TikTok LIVE secara otomatis.
