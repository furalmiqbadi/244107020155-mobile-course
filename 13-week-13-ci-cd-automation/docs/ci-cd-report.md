# Laporan CI/CD & Automation (Week 13)

## 1. Ringkasan konfigurasi workflow

Workflow didefinisikan pada [.github/workflows/flutter-ci.yml](../../.github/workflows/flutter-ci.yml) dengan `working-directory: app`:

- **Event**: `push` dan `pull_request` ke `main` / `develop`, ditambah `workflow_dispatch`.
- **Permission**: `contents: read` untuk membatasi akses token hanya pada pembacaan kode.
- **Pemeriksaan**:
  - `flutter pub get`
  - `dart format --output=none --set-exit-if-changed .`
  - `flutter analyze --fatal-infos`
  - `flutter test --coverage`
- **Build & Artefak**:
  - `flutter build apk --release` -> `app/build/app/outputs/flutter-apk/app-release.apk`
  - `flutter build appbundle --release` -> `app/build/app/outputs/bundle/release/app-release.aab`
  - Diunggah sebagai artefak `android-builds` (`retention-days: 7`, `if-no-files-found: error`).

## 2. Versioning & rencana rilis berikutnya

- **Versi saat ini (`app/pubspec.yaml`)**: `1.1.0+13` (`versionName: 1.1.0`, `versionCode: 13`).
- **Versi berikutnya**: `1.1.0+14` untuk kandidat rilis beta Week 14 (penambahan telemetry Crashlytics/Analytics).
- Setiap rilis yang lolos CI ditautkan ke tag Git (misalnya `v1.1.0+13`) agar source, log pipeline, dan artefak dapat ditelusuri.

## 3. Verifikasi lokal sebelum push

| Pemeriksaan | Hasil |
| --- | --- |
| `dart format --output=none --set-exit-if-changed .` | Lulus (`Formatted 40 files (0 changed)`) |
| `flutter analyze --fatal-infos` | Lulus (`No issues found!`) |
| `flutter test --coverage` | Lulus (`+27: All tests passed!`) |
| `flutter build appbundle --release` | Lulus (`app-release.aab`, `50.3MB`) |

*(Catatan: Bukti run GitHub Actions, hash commit hasil push, dan screenshot artefak `android-builds` di tab Actions ditambahkan setelah repository di-push ke GitHub.)*

## 4. Risiko keamanan yang masih perlu ditangani

1. **Signing release masih memakai debug key**: `app/android/app/build.gradle.kts` saat ini masih mengatur `signingConfig = signingConfigs.getByName("debug")` pada `buildTypes.release`. Untuk distribusi Play Console / beta resmi, keystore produksi dan `key.properties` harus disimpan di GitHub Actions Secrets, bukan di repository.
2. **Pull request dari fork**: secara default GitHub Actions tidak memberikan akses Secrets pada PR dari fork; workflow rilis bertanda tangan harus dipisahkan ke trigger tag/branch terlindungi.
3. **Konfigurasi `--dart-define`**: nilai yang dikirim lewat `--dart-define` ikut terkompilasi ke binary klien, sehingga tidak boleh dipakai untuk menyimpan secret privat.
