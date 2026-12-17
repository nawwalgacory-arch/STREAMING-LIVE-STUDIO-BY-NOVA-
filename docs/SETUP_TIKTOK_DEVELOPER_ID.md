# Menyiapkan akun TikTok Developer untuk NOVA

Dokumen ini diperlukan sebelum QR login di aplikasi Android dapat menampilkan QR resmi.

## 1. Buat akses TikTok for Developers

1. Buka https://developers.tiktok.com/ melalui browser.
2. Masuk menggunakan akun TikTok yang memang akan digunakan sebagai pemilik/developer aplikasi NOVA.
3. Ikuti proses pendaftaran developer dan lengkapi informasi yang diminta TikTok.
4. Buat aplikasi baru bernama NOVA LIVE STUDIO.
5. Tambahkan/aktifkan produk **Login Kit** dan ikuti konfigurasi platform yang tersedia di dashboard.

Pendaftaran developer dan aplikasi dapat memerlukan verifikasi atau peninjauan TikTok. NOVA tidak dapat melewati persetujuan tersebut.

## 2. Konfigurasikan Login Kit

- Catat **Client Key** dan **Client Secret** yang ditampilkan dashboard.
- Daftarkan Redirect URI HTTPS yang akan digunakan backend.
- Pastikan scope yang diminta sesuai dengan produk dan persetujuan aplikasi. Backend contoh memakai `user.info.basic`.
- Ikuti instruksi TikTok yang tampil di dashboard; nama menu atau persyaratan dapat berubah.

## 3. Masukkan kredensial hanya di server

Salin `backend/.env.example` menjadi `.env` pada server backend, lalu isi:
- `TIKTOK_CLIENT_KEY`
- `TIKTOK_CLIENT_SECRET`
- `TIKTOK_REDIRECT_URI`

Jangan pernah memasukkan Client Secret ke Flutter, APK, repository Git, screenshot publik, atau chat. Simpan sebagai environment secrets di layanan hosting backend.

## 4. Deploy backend dan hubungkan APK

1. Deploy folder `backend` pada hosting Node.js 20+ dengan HTTPS.
2. Uji `https://ALAMAT-BACKEND/health`; respons yang diharapkan memuat `ok: true`.
3. Tambahkan GitHub Actions repository variable bernama `NOVA_API_BASE_URL`, berisi base URL HTTPS backend tanpa path endpoint.
4. Jalankan workflow build Android lagi agar alamat backend tertanam ke APK baru.
5. Uji QR dengan aplikasi TikTok resmi.

## Status dan batasan penting

- Jika developer app belum dibuat/disetujui, Client Key/Secret belum tersedia, atau backend belum di-deploy, QR resmi memang belum dapat dibuat.
- Backend yang ada saat ini adalah scaffold pengembangan: session dan token masih disimpan di memori proses. Jangan gunakan untuk akun pengguna sungguhan/produksi sebelum penyimpanan terenkripsi persisten, isolasi sesi, dan kontrol keamanan produksi ditambahkan.
- Login Kit hanya untuk autentikasi akun. Itu tidak otomatis memberi izin untuk memulai siaran TikTok LIVE.
