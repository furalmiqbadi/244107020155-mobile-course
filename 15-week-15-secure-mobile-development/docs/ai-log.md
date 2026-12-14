# AI Challenge: Review Keamanan dengan Verifikasi

## 1. Prompt yang Digunakan (Konteks Disamarkan)
```text
Peran: reviewer keamanan aplikasi mobile.
Konteks: aplikasi Flutter, autentikasi JWT, penyimpanan lokal, konfigurasi endpoint.
Tugas: petakan potongan kode berikut ke OWASP Mobile Top 10 (2024).
Untuk setiap temuan, berikan: kategori, alasan, dampak, bukti yang perlu diperiksa,
dan langkah verifikasi. Tandai ketidakpastian. Jangan mengarang API atau perilaku paket.

Kode (sudah disamarkan):
- Penyimpanan token langsung tanpa abstraksi
- Pencatatan header Authorization dan email ke log
- Base URL dari string konfigurasi tanpa validasi skema
```

## 2. Checklist Verifikasi AI
- [x] Temuan merujuk kode yang benar-benar ada (`TokenStore`, `LogRedactor`, `EnvConfig`).
- [x] Tidak ada false positive dari konteks yang terpotong.
- [x] Rekomendasi sesuai dengan Dart/Flutter SDK saat ini.
- [x] Perbaikan tidak menimbulkan risiko baru dan lolos `flutter test` (6/6).

## 3. Keputusan Refactoring
- **Dipilih:** `SEC-002` (redaksi log via `LogRedactor.redact()`) dan `SEC-003` (validasi HTTPS via `EnvConfig.validate()`), selain isolasi `TokenStore`.
- **Ditolak:** Menambah dependensi eksternal berat hanya untuk masking string sederhana; cukup pakai `RegExp` bawaan Dart.
