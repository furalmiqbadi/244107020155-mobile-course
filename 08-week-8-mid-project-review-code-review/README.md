# Week 8 — Mid Project Review & Code Review
File: [main](lib/main.dart)

Review paruh semester untuk project notes (lanjutan Minggu 7). Aplikasi berjalan identik dengan akhir Minggu 7; tidak ada fitur baru yang dipaksakan.

# Tugas utama
File: [add_note](lib/features/notes/domain/usecases/add_note.dart) | [notes_page](lib/features/notes/presentation/pages/notes_page.dart)
<img src="screenshots/app.png" alt="app" style="max-width: 500px; width: 100%;"/>
<img src="screenshots/validation.png" alt="validasi-judul" style="max-width: 500px; width: 100%;"/>

Validasi judul kosong dipindah ke use case `AddNote`. UI menampilkan pesan "Judul tidak boleh kosong." dan repository tidak dipanggil untuk judul kosong.

## Kode bawaan codelab
- Template commit konvensional, alur branch `main`/`develop`/`feature/*`, dan template PR dari modul Minggu 8.
- Template workflow CI (`actions/checkout`, `subosito/flutter-action`, analyze, test) dari modul.
- Checklist review (kebenaran, arsitektur, test, keterbacaan).

## Kode sendiri (tugas)
- Validasi judul + trim di `AddNote`, pesan error di UI, dan test `add_note_test.dart`.
- Audit riwayat git, tabel commit sebelum/sesudah, serta keputusan review AI di folder `docs/`.

## Status Paruh Semester

| Item | Status |
|------|--------|
| Branch develop | Ada (lokal) |
| Branch feature/notes-validation | Siap PR lokal, **menunggu reviewer** |
| Peer review | Belum dilakukan (user mencari reviewer) |
| CI analyze + format + test | Aktif di `.github/workflows/flutter-ci.yml` |

## Hasil Mesin

1. `flutter analyze`: No issues found! (ran in 35.2s)
2. `dart format --output=none --set-exit-if-changed .`: Formatted 22 files (0 changed)
3. `flutter test`: All tests passed! (6/6)
4. `grep -rn -E "package:(flutter|sqflite|dio|shared_preferences)" lib/features/notes/domain`: tidak ada hasil (domain bersih)

## Cara Menjalankan
```bash
flutter pub get      # ambil dependency
flutter run -d emulator-5554   # jalankan di emulator
flutter analyze      # cek error/warning
dart format .        # rapikan format
flutter test         # unit + widget test
```
Catatan: folder ini snapshot kode. Jalankan dari project kerja `notes_app` agar platform Android tersedia.

---

# AI Prompt Challenge
Folder: [Dokumentasi AI](docs/)

Prompt yang dipakai:
> Review PR Flutter ini sebagai senior Flutter dev.
> Konteks: feature-first Clean Architecture (presentation -> domain <- data), Riverpod, GoRouter, SQLite + Dio.
> Fokus: kebenaran, arsitektur, dan test. Abaikan style.
> Berikan 5 temuan teratas + level (blocker/saran) + alasan + usulan potongan kode perbaikan.

Hasil lengkap dan keputusan ada di [ai-review-vs-keputusan.md](docs/ai-review-vs-keputusan.md).

### Perbandingan Review
| Aspek | Review tanpa menjalankan | Review bertanggung jawab |
|-------|--------------------------|--------------------------|
| Bukti | Hanya membaca diff | Checkout, jalankan app, jalankan test |
| Bug null/edge case | Mudah lolos | Terbuktikan lewat test/manual |
| Keputusan | LGTM asal | Approve atau request changes beralasan |

## Prompt penguatan konsep
Gunakan request changes untuk blocker kebenaran, keamanan, dan pelanggaran dependency rule. Gunakan saran untuk gaya yang bisa diotomatisasi formatter/CI.

# Refleksi
1. Apa beda LGTM buta dengan approve yang bertanggung jawab? Apa risikonya bagi tim?
   LGTM buta hanya melihat judul PR. Approve yang bertanggung jawab menjalankan aplikasi, membaca diff, dan memastikan test membuktikan perilaku. Risikonya bug lolos ke production dan review kehilangan fungsi.
2. Kapan komentar wajib request changes, dan kapan cukup saran?
   Request changes untuk blocker kebenaran, keamanan, atau pelanggaran dependency rule. Saran untuk gaya yang bisa diotomatisasi formatter/CI agar debat gaya tidak menghabiskan waktu review.
3. Bagian mana dari review AI yang ditolak atau disederhanakan, dan mengapa?
   Usulan use case per CRUD sebaris ditolak karena over-engineering untuk satu fitur kecil. Validasi judul diterima karena terbukti lewat test dan memperkuat aturan domain.
4. Satu hal konkret yang diperbaiki setelah review? Apa dampaknya?
   Validasi judul dipindah dari UI ke AddNote. Aturan bisnis terpusat, bisa diuji tanpa widget, dan repository tidak dipanggil untuk input tidak valid.