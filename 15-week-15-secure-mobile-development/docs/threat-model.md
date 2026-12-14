# Threat Model — Aplikasi Catatan & Sesi Kampus

## 1. Aset Kritis
| ID | Aset | Lokasi / Bentuk | Dampak Jika Bocor / Rusak |
|----|------|-----------------|---------------------------|
| AST-01 | Access & Refresh Token (JWT) | Penyimpanan lokal perangkat | Pembajakan sesi akun pengguna |
| AST-02 | Data Catatan & Profil Pengguna | Database lokal & payload API | Kebocoran data pribadi (UU PDP) |
| AST-03 | Konfigurasi Endpoint & API Key | Build artifact / environment | Penyalahgunaan kuota & serangan MITM |

## 2. Pemetaan Ancaman (OWASP Mobile Top 10)
| ID | Ancaman | Kategori OWASP | Kontrol / Mitigasi | Tingkat Risiko Awal |
|----|---------|----------------|--------------------|---------------------|
| THR-01 | Token disimpan plaintext di `SharedPreferences` | M9 (Insecure Data Storage) | Abstraksi `TokenStore` + `flutter_secure_storage` di produksi | Tinggi |
| THR-02 | Token/email tercetak di log debug/crash report | M4 (Insufficient Input/Output Validation) / Logging | `LogRedactor.redact()` menyamarkan Bearer, secret, dan email | Tinggi |
| THR-03 | Komunikasi HTTP cleartext atau URL hardcoded | M5 (Insecure Communication) | `EnvConfig` via `--dart-define` + validasi wajib `https` di produksi | Tinggi |
| THR-04 | Ekstraksi secret dari APK release | M1 (Improper Credential Usage) | Tidak menyimpan secret di source code; obfuscation saat build | Sedang |
