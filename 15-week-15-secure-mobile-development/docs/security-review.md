# Security Review & Hardening

## Temuan & Perbaikan
| ID | Temuan | Bukti | Dampak | Mitigasi | Status |
|----|--------|-------|--------|----------|--------|
| SEC-001 | Penyimpanan token langsung tanpa abstraksi aman | Token berisiko masuk `SharedPreferences` plaintext | Pencurian sesi pada perangkat yang di-root | Buat kontrak `TokenStore` (`lib/security/token_store.dart`) + `clear()` saat logout | Diperbaiki |
| SEC-002 | Potensi token & email bocor ke log | Header `Authorization: Bearer ...` dan email tercetak utuh | Kebocoran kredensial & PII di logcat/crash report | Terapkan `LogRedactor.redact()` (`lib/security/log_redactor.dart`) | Diperbaiki |
| SEC-003 | Endpoint HTTP cleartext di konfigurasi build | `API_BASE_URL` tanpa validasi skema `https` | Serangan MITM pada jaringan publik | Validasi `EnvConfig.validate()` menolak `http://` saat `IS_PROD=true` | Diperbaiki |

## Verifikasi
- `flutter analyze --fatal-infos`
- `dart format --output=none --set-exit-if-changed .`
- `flutter test` (uji positif & uji negatif untuk `TokenStore`, `LogRedactor`, dan `EnvConfig`)
