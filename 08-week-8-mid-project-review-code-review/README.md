# Week 8 — Mid Project Review & Code Review

File: [notes_page](lib/features/notes/presentation/pages/notes_page.dart) | [validate_note_title](lib/features/notes/domain/usecases/validate_note_title.dart) | [add_note](lib/features/notes/domain/usecases/add_note.dart)

Project catatan offline direview di tengah semester: riwayat Git dirapikan, aturan judul dipindah ke domain, dan tiga pemeriksaan mesin dibuat hijau sebelum PR diminta review.

# Tugas utama
<a href="screenshots/notes.png"><img src="screenshots/notes.png" alt="daftar-catatan" width="300"/></a>

Halaman daftar catatan dengan badge sinkronisasi, tombol sync, dan validasi judul saat menambah catatan.

<a href="screenshots/validation.png"><img src="screenshots/validation.png" alt="Dialog menolak judul kosong di Pixel 6a" width="300"/></a>

## Status paruh semester

| Aspek | Status |
| --- | --- |
| Struktur | Feature-first: `notes/{data,domain,presentation}` |
| State | Riverpod `AsyncNotifier`, error jadi `AsyncError` |
| Navigasi | GoRouter `StatefulShellRoute` (Catatan, Cache, Setting) |
| Penyimpanan | SQLite lokal + flag `dirty` untuk antrean sync |
| Jaringan | Dio terpusat + cache-first untuk daftar posts |
| Analisis | `flutter analyze` bersih |
| Test | 12 test lulus, tanpa database atau HTTP sungguhan |
| CI | `.github/workflows/flutter-ci.yml` menolak PR kotor |

## Peta issue dan PR

Repo memakai alur `main` → `develop` → `feature/*`. Branch nyata yang ada:

| Branch | Isi | Status |
| --- | --- | --- |
| `develop` | Integrasi mingguan | 5 commit di depan `main` |
| `feature/notes-validation` | Validasi judul + test + CI | Sudah masuk `develop` |
| `feature/notes-search` | Pencarian judul | Dikerjakan minggu 9 |

Issue aktual untuk pengujian dialog: [#2](https://github.com/furalmiqbadi/244107020155-mobile-course/issues/2). Contoh alur yang didokumentasikan:
"pengguna bisa menyimpan catatan tanpa judul" → branch `feature/notes-validation`
→ PR dengan judul `feat(notes): validasi judul kosong + test` → merge ke
`develop`.

## Review yang dilakukan

1. [Checklist review](docs/review-checklist.md): audit commit, tabel pesan
   sebelum/sesudah, dan status kesiapan.
2. [AI review vs keputusan](docs/ai-review-vs-keputusan.md): 5 temuan AI, 2
   diterima, 3 ditolak dengan alasan.

Review sejawat dengan pasangan belum terlaksana karena tugas mandiri. Perannya
diganti review mandiri, lalu temuan AI diverifikasi dengan `grep` dan test.

## Cara menjalankan

```bash
flutter pub get                  # unduh dependency
flutter analyze                  # cek error, warning, info
dart format --output=none --set-exit-if-changed .   # pastikan format rapi
flutter test                     # unit + widget test
flutter run -d emulator-5554     # jalankan di emulator
```

Catatan: folder ini snapshot kode (`lib/`, `test/`, `docs/`, `screenshots/`).
Jalankan dari project kerja agar folder `android/` tersedia.

## Hasil mesin

```
flutter analyze
No issues found! (ran in 8.0s)

dart format --output=none --set-exit-if-changed .
Formatted 25 files (0 changed) in 0.09 seconds.

flutter test
00:09 +12: All tests passed!
```

## Refleksi

1. **Beda LGTM buta dengan approve yang bertanggung jawab?**
   LGTM buta hanya melihat PR "kelihatan rapi". Approve yang bertanggung jawab
   berarti reviewer menjalankan test, membaca jalur error, dan berani menolak
   saran yang melanggar arsitektur. Risikonya nyata: bug masuk ke `develop`
   dan baru ketahuan saat demo.
2. **Kapan komentar wajib request changes?**
   Saat ada bug yang bisa direproduksi, pelanggaran dependency rule, atau
   test yang tidak menguji perilaku. Saran gaya cukup sebagai komentar biasa
   karena sudah ditangani formatter dan CI.
3. **Bagian review AI yang ditolak atau disederhanakan?**
   Usulan `RegExp` untuk judul dan `Future.wait` pada sync ditolak karena
   menambah kompleksitas tanpa masalah yang terbukti. Tudingan bug pada dialog
   juga salah setelah alur `showDialog` dibaca.
4. **Satu perbaikan konkret setelah review?**
   Validasi judul dipindah ke `ValidateNoteTitle`. Efeknya dialog dan use case
   memakai aturan yang sama, dan aturan itu bisa diuji tanpa widget.
