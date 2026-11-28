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
- Tag `v1.1.0+13` menunjuk commit `a1484b7` yang lulus Flutter CI #13, sehingga source, run, dan artefak bisa ditelusuri.

## 3. Verifikasi lokal sebelum push

| Pemeriksaan | Hasil |
| --- | --- |
| `dart format --output=none --set-exit-if-changed .` | Lulus (`Formatted 40 files (0 changed)`) |
| `flutter analyze --fatal-infos` | Lulus (`No issues found!`) |
| `flutter test --coverage` | Lulus (`+27: All tests passed!`) |
| `flutter build appbundle --release` | Lulus (`app-release.aab`, `50.3MB`) |

## Bukti GitHub Actions

- [Flutter CI #13](https://github.com/furalmiqbadi/244107020155-mobile-course/actions/runs/46170130014) sukses dalam 5 menit 39 detik pada commit `a1484b718fc25d0fab3f680dd7f4b78b9a7c236c` di `develop`.
- [Job verify](https://github.com/furalmiqbadi/244107020155-mobile-course/actions/runs/46170130014/job/141056430023) lulus format, analisis, tes, build APK, build AAB, dan upload artefak. Jika tes mengembalikan exit code selain nol, step gagal dan langkah build normal dilewati.
- [Screenshot Summary](../screenshots/actions-ci.png) memperlihatkan status Success, job, dan artefak `android-builds`.

- ZIP `android-builds` sudah diunduh dan berisi `flutter-apk/app-release.apk` (53.334.905 byte) serta `bundle/release/app-release.aab` (52.723.413 byte). SHA-256 ZIP cocok dengan digest GitHub.

## 4. Risiko keamanan yang masih perlu ditangani

1. **Signing release masih memakai debug key**: `app/android/app/build.gradle.kts` saat ini masih mengatur `signingConfig = signingConfigs.getByName("debug")` pada `buildTypes.release`. Untuk distribusi Play Console / beta resmi, keystore produksi dan `key.properties` harus disimpan di GitHub Actions Secrets, bukan di repository.
2. **Pull request dari fork**: secara default GitHub Actions tidak memberikan akses Secrets pada PR dari fork; workflow rilis bertanda tangan harus dipisahkan ke trigger tag/branch terlindungi.
3. **Konfigurasi `--dart-define`**: nilai yang dikirim lewat `--dart-define` ikut terkompilasi ke binary klien, sehingga tidak boleh dipakai untuk menyimpan secret privat.
