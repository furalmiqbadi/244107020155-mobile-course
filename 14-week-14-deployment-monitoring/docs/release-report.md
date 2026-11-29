# Laporan rilis Week 14

## Kandidat

- Aplikasi Offline Notes `id.polinema.notes_app`, versi `1.1.0`, build `14`.
- AAB release untuk peninjauan dan APK release untuk instalasi privat.
- Jalur demo memakai `BETA_MONITORING=true`. Firebase SDK memerlukan konfigurasi proyek dan flag `BETA_FIREBASE=true`.
- Build lokal memakai debug signing. Ketersediaan APK untuk emulator tidak membuktikan kesiapan upload Google Play.

## Skenario dan dampak

| Skenario | Sinyal | Dampak yang diperiksa |
| --- | --- | --- |
| Simpan catatan | Catatan muncul di daftar | Alur utama tersedia pada kandidat beta. |
| Catat event beta | `beta_feedback_sent` | Event uji menggunakan nama tetap tanpa parameter pribadi. |
| Catat error non-fatal | `beta_test_nonfatal` | Aplikasi tetap bisa digunakan setelah sinyal uji. |

## Bukti build dan pengujian

Commit sumber `b4b06c1626e686255c8fe7485510da08092a1c18`. Kandidat lokal dibangun dengan `BETA_MONITORING=true`. File binary disimpan di folder build lokal.

| Pemeriksaan | Hasil |
| --- | --- |
| Format Dart | 41 file, 0 perubahan |
| `flutter analyze --fatal-infos` | Tidak ada temuan |
| `flutter test` | 27 lulus |
| AAB release | 54.544.693 byte |
| APK release | 54.174.490 byte |
| Instalasi APK | Sukses pada Pixel 6a Android 17, versionName 1.1.0 dan versionCode 14 |
| Alur utama | Catatan uji Week 14 muncul setelah disimpan |
| Event lokal | `Week 14 lokal: beta_feedback_sent` |
| Non-fatal lokal | `Week 14 lokal: beta_test_nonfatal`. Aplikasi tetap terbuka. |

SHA-256 AAB `3e3a3c9d10ac8e043d8d16e4f608c96ead4deee89da2171bd33a82ce46d60fe4`.

SHA-256 APK `db114865700659abf0c062ee980f26ba189784d0d748ac4042d0065f9d4dd878`.

- [Instalasi dan catatan uji](../screenshots/beta-install.png)
- [Event lokal](../screenshots/analytics-local.png)
- [Error non-fatal lokal](../screenshots/nonfatal-local.png)
- [Flutter CI kandidat](https://github.com/furalmiqbadi/244107020155-mobile-course/actions/runs/46211773527) lulus format, analisis, tes, build APK/AAB, dan upload artefak. Workflow standar memakai flag beta default. Binary yang diuji pada emulator berasal dari build lokal dengan mode demo aktif.

## Uji SDK Firebase

Konfigurasi Android untuk `id.polinema.notes_app` dipasang secara lokal. Build APK release memakai `BETA_MONITORING=true` dan `BETA_FIREBASE=true`. Google Services dan Crashlytics Gradle aktif saat `google-services.json` tersedia.

- Firebase Analytics menerima panggilan `beta_feedback_sent` di SDK. [Bukti emulator](../screenshots/firebase-analytics-sdk.png)
- Firebase Crashlytics menerima panggilan `beta_test_nonfatal` di SDK. Aplikasi dibuka ulang agar SDK dapat mengirim laporan. [Bukti emulator](../screenshots/firebase-nonfatal-sdk.png)
- Analytics DebugView menampilkan 12 event `beta_feedback_sent` dalam 30 menit terakhir. [Bukti dashboard](../screenshots/firebase-debugview.png)
- Dashboard Crashlytics untuk Offline Notes Week 14 menampilkan issue non-fatal `beta_test_nonfatal` pada versi 1.1.0, dengan 1 event dari 1 pengguna. [Bukti dashboard](../screenshots/firebase-crashlytics.png)

## Keputusan rilis

Firebase App Distribution menampilkan rilis 1.1.0 (14) dengan badge Tests run. Pembaruan dashboard mencatat Invited 1, Accepted 1, Downloaded 1, dan Feedback 0. [Bukti unduhan tester](../screenshots/firebase-tester-download.png)

Uji Random crawl mencatat empat run Passed dan satu Failed. Penyebab kegagalan belum diketahui. [Bukti uji otomatis](../screenshots/firebase-automated-tests.png)

Offline Notes berhasil dibuka pada HP tester dan menampilkan halaman Catatan. [Bukti aplikasi dibuka](../screenshots/firebase-tester-launch.jpg)

Tester berhasil membuat catatan Test dengan isi Test Week 14. Tester mengonfirmasi catatan tetap muncul setelah aplikasi ditutup dan dibuka kembali. Setelah sinkronisasi, daftar menampilkan **Semua tersinkron** dan halaman Detail Catatan menampilkan isi lengkap serta status **tersinkron**. [Bukti buka ulang](../screenshots/firebase-tester-note.jpg) · [Bukti sinkronisasi](../screenshots/firebase-tester-sync.jpg) · [Detail catatan](../screenshots/firebase-tester-note-detail.jpg)

Tahan perluasan beta sampai signing produksi siap. Penyebab satu run uji otomatis yang gagal masih perlu diperiksa. Uji lokal di emulator dan laporan Analytics serta Crashlytics di dashboard proyek uji sudah terverifikasi. Play Internal Testing masih menunggu verifikasi.

## Penggunaan AI

Saya memakai AI untuk merancang pemisahan demo lokal dan SDK Firebase serta menyusun checklist rilis. Konteks yang dipakai hanya nama event, jenis error uji, dan ringkasan hasil pemeriksaan, tanpa isi catatan, API key, atau kredensial signing. Saran diperiksa lewat dokumentasi Firebase, analyzer, tes Flutter, dan uji APK di emulator.

## Refleksi

1. **Bukti sebelum memperluas beta.** Commit dan versi yang jelas, build lulus CI, instalasi oleh tester, alur utama berjalan, serta event dan crash terlihat pada dashboard.
2. **Kapan rilis ditahan.** Tahan jika alur utama gagal, laporan telemetry belum dapat diverifikasi, atau signing belum siap. Lanjutkan setelah masalah direproduksi, diperbaiki, dan diuji ulang.
3. **Data yang tidak diperlukan.** Isi catatan, prompt chat, email, NIK, nomor telepon, token, dan API key. Sinyal uji cukup memakai nama tetap.
