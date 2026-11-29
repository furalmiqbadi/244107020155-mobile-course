# Week 14 — Deployment dan Monitoring

Kandidat beta Offline Notes memakai versi `1.1.0+14`. Kode berada di [app/](../app/). Mode beta menampilkan dua tindakan uji di **Setting**.

## Checklist

1. **Persiapan** — Gunakan proyek Week 13 dan emulator Pixel 6a.
2. **Alur rilis** — Periksa kode, bangun kandidat, uji perangkat, lalu putuskan kelayakan distribusi.
3. **Kandidat rilis** — Bangun AAB untuk distribusi dan APK untuk instalasi lokal.
4. **Pengujian internal** — Demonstrasikan instalasi privat pada emulator. Distribusikan APK melalui Firebase App Distribution dan uji di HP tester.
5. **Crashlytics dan Analytics** — Uji event `beta_feedback_sent` dan error non-fatal `beta_test_nonfatal`.
6. **Evaluasi telemetry** — Mode lokal menampilkan hasil pada aplikasi dan log perangkat. Bukti dashboard Firebase ditampilkan di bawah.
7. **Tugas dan refleksi** — Catat bukti, keterbatasan, dan keputusan di [laporan rilis](docs/release-report.md).

## Bukti emulator

[Instalasi beta](screenshots/beta-install.png) · [Event lokal](screenshots/analytics-local.png) · [Error non-fatal lokal](screenshots/nonfatal-local.png)

## Bukti Firebase dan uji tester

### Instalasi dan sinkronisasi di HP tester

<a href="screenshots/firebase-tester-launch.jpg"><img src="screenshots/firebase-tester-launch.jpg" alt="Offline Notes dibuka di HP tester" width="280"/></a> <a href="screenshots/firebase-tester-sync.jpg"><img src="screenshots/firebase-tester-sync.jpg" alt="Catatan uji berhasil tersinkron" width="280"/></a>

### App Distribution, Analytics, dan Crashlytics

<a href="screenshots/firebase-tester-download.png"><img src="screenshots/firebase-tester-download.png" alt="Tester mengunduh build 1.1.0 (14)" width="600"/></a>

<a href="screenshots/firebase-debugview.png"><img src="screenshots/firebase-debugview.png" alt="Event beta_feedback_sent di Analytics DebugView" width="600"/></a>

<a href="screenshots/firebase-crashlytics.png"><img src="screenshots/firebase-crashlytics.png" alt="Laporan beta_test_nonfatal di Crashlytics" width="600"/></a>

Bukti buka ulang aplikasi, detail catatan, dan hasil uji otomatis tersedia di [laporan rilis](docs/release-report.md).

## Perintah

Jalankan dari `app/`.

```powershell
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
flutter test
flutter build appbundle --release --dart-define=BETA_MONITORING=true
flutter build apk --release --dart-define=BETA_MONITORING=true
```

`initializeBetaMonitoring` menyiapkan SDK pada build beta yang dikonfigurasi.

`recordBetaSignal` mencatat event atau error non-fatal tanpa isi catatan.

## Sambungkan Firebase pada proyek uji

1. Siapkan proyek Firebase dengan Google Analytics aktif dan daftarkan aplikasi Android `id.polinema.notes_app`.
2. Simpan JSON khusus package Android tersebut sebagai `app/android/app/google-services.json`. Gradle mengaktifkan plugin Google Services dan Crashlytics saat file tersedia.
3. Bangun ulang dengan `--dart-define=BETA_MONITORING=true --dart-define=BETA_FIREBASE=true`. Kedua flag adalah konfigurasi publik.
4. Di **Setting**, jalankan dua tindakan uji. Periksa `beta_feedback_sent` pada Analytics DebugView dan `beta_test_nonfatal` pada Crashlytics. Luncurkan ulang bila laporan non-fatal masih menunggu pengiriman.
5. Setelah pemeriksaan signing dan akses tester siap, distribusikan kandidat melalui Play Internal Testing atau Firebase App Distribution.

Panduan: [Firebase Flutter](https://firebase.google.com/docs/flutter/setup) · [Crashlytics Flutter](https://firebase.google.com/docs/crashlytics/flutter/get-started) · [Materi Week 14](https://jti-polinema.github.io/flutter-codelab/14-minggu-14-deployment-monitoring/index.html)
