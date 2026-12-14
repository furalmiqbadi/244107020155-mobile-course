# Week 15 — Secure Mobile Development
File: [token_store](lib/security/token_store.dart) | [log_redactor](lib/security/log_redactor.dart) | [env_config](lib/security/env_config.dart)

Hardening keamanan aplikasi mobile: abstraksi penyimpanan token, redaksi log sensitif, dan validasi konfigurasi HTTPS-only.

# Tugas utama
Folder dokumentasi:
- [Threat Model](docs/threat-model.md)
- [Security Review](docs/security-review.md)
- [Risk Register](docs/risk-register.md)
- [AI Challenge Log](docs/ai-log.md)

## Kode bawaan codelab
- Kontrak `TokenStore` dan `FakeTokenStore` untuk isolasi penyimpanan token.
- Alur security review (inventaris, review statis/dinamis, hardening, risk register).
- Uji unit penghapusan token saat logout.

## Kode sendiri (tugas)
- `FakeTokenStore` dengan validasi tolak token kosong/spasi.
- `LogRedactor.redact()` untuk menyamarkan `Bearer` token, `api_key`/`secret`/`password`, dan email.
- `EnvConfig` via `--dart-define` dengan `validate()` yang menolak `http://` pada build produksi.
- 6 unit test (positif & uji negatif).

## Hasil Mesin
1. `flutter analyze --fatal-infos`: `No issues found! (ran in 20.1s)`
2. `flutter test`: `All tests passed! (6/6)`

## Cara Menjalankan
```bash
flutter pub get
flutter analyze --fatal-infos
dart format --output=none --set-exit-if-changed .
flutter test
```

# Refleksi
1. **Risiko paling berdampak:** Kebocoran token sesi (`AST-01`) dan kredensial di log (`SEC-002`) karena langsung membuka akses akun pengguna.
2. **Prioritas perbaikan:** Memisahkan kontrak `TokenStore`, menyamarkan log dengan `LogRedactor`, dan memblokir `http://` di `EnvConfig` saat produksi.
3. **Hasil AI yang ditolak:** Penambahan paket eksternal untuk masking log; diganti `RegExp` bawaan Dart agar ringan.
4. **Risiko sisa yang diterima:** Pengujian masih memakai `FakeTokenStore` (belum Keystore fisik) dan pinning dimatikan di build dev (`docs/risk-register.md`).
