# Week 13 — CI/CD & Automation

File: [flutter-ci.yml](../.github/workflows/flutter-ci.yml) | [pubspec.yaml](../app/pubspec.yaml) | [ci-cd-report](docs/ci-cd-report.md)

Pipeline otomatis dengan GitHub Actions untuk memeriksa format, analisis statis, unit/widget test, lalu membangun APK dan AAB release di folder `app/`.

# Tugas utama
<a href="screenshots/actions-ci.png"><img src="screenshots/actions-ci.png" alt="actions-ci" width="600"/></a>

[Flutter CI #13](https://github.com/furalmiqbadi/244107020155-mobile-course/actions/runs/46170130014) berhasil pada branch `develop` untuk commit `a1484b718fc25d0fab3f680dd7f4b78b9a7c236c`. Job `verify` mengunggah `android-builds`.

## Alur pipeline

1. **Trigger**: berjalan pada `push` dan `pull_request` ke `main` atau `develop`, serta `workflow_dispatch` manual.
2. **Permission & Concurrency**: memakai `contents: read` (izin minimum) dan `cancel-in-progress: true` agar run lama dibatalkan saat ada commit baru di branch yang sama.
3. **Pemeriksaan**: `flutter pub get`, `dart format --output=none --set-exit-if-changed .`, `flutter analyze --fatal-infos`, dan `flutter test --coverage`.
4. **Build & Artefak**: `flutter build apk --release`, `flutter build appbundle --release`, lalu unggah kedua file sebagai artefak `android-builds` selama 7 hari.

## Versioning

`app/pubspec.yaml` dinaikkan ke `1.1.0+13` (versi `1.1.0`, build number `13`). Build berikutnya untuk kandidat beta Week 14 direncanakan ke `1.1.0+14` dengan tag rilis yang mengacu pada commit lolos CI.

## Cara menjalankan di lokal

```bash
cd app                                                  # masuk ke root project Flutter CI
flutter pub get                                         # unduh dependency
dart format --output=none --set-exit-if-changed .       # cek format kode tanpa mengubah file
flutter analyze --fatal-infos                           # cek analisis statis termasuk info
flutter test --coverage                                 # jalankan seluruh unit & widget test + coverage
flutter build apk --release                             # bangun APK release
flutter build appbundle --release                       # bangun AAB release untuk distribusi
```

## Hasil mesin lokal

```
dart format --output=none --set-exit-if-changed .
Formatted 40 files (0 changed) in 0.13 seconds.

flutter analyze --fatal-infos
No issues found! (ran in 22.1s)

flutter test --coverage
00:12 +27: All tests passed!

flutter build appbundle --release
√ Built build\app\outputs\bundle\release\app-release.aab (50.3MB)
```

Detail versioning, pemeriksaan, dan risiko keamanan ada di [laporan CI/CD](docs/ci-cd-report.md).

## Checklist Week 13

1. **Selamat datang** — Gunakan proyek Flutter Offline Notes yang sudah memiliki test.
2. **Memahami CI/CD dan alur kerja** — Push memicu pemeriksaan, build, lalu unggah artefak.
3. **Membuat workflow CI Flutter** — Job `verify` menjalankan format, analyze, dan test.
4. **Membangun dan menyimpan APK/AAB** — GitHub menyimpan keduanya di `android-builds`.
5. **Versi, secrets, dan keamanan** — Versi build `1.1.0+13`, rencana beta `1.1.0+14`, dan risiko signing dicatat.
6. **Menjalankan dan mengevaluasi pipeline** — Run #13 berstatus Success, commit dan screenshot tercatat, serta tiga refleksi dijawab.

## Refleksi

1. **Masalah apa yang ditemukan otomatis sebelum perubahan di-merge?**
   Ketidaksesuaian format Dart, warning/info statis dari `flutter analyze --fatal-infos`, serta regresi unit/widget test pada fitur catatan, pencarian, dan AI fallback.
2. **Informasi apa yang dibutuhkan untuk menyelidiki build yang gagal?**
   Log step yang gagal di GitHub Actions, hash commit pemicu, versi Flutter/Dart pada runner, serta output error dari analyzer, test runner, atau Gradle.
3. **Bagian mana yang masih perlu persetujuan atau pemeriksaan manual sebelum rilis?**
   Signing keystore produksi, izin Android di manifest, uji alur nyata di perangkat fisik/emulator, serta tinjauan release notes sebelum distribusi ke tester.
