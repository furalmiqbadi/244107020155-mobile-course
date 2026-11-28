# AI Review vs Keputusan Final

## Prompt yang dipakai

```
Review PR Flutter ini sebagai senior Flutter dev.
Konteks: feature-first Clean Architecture (presentation -> domain <- data),
Riverpod, GoRouter, SQLite + Dio.
Fokus: kebenaran, arsitektur, dan test. Abaikan style.
Berikan 5 temuan teratas + level (blocker/saran)
+ alasan + usulan potongan kode perbaikan.
```

## Temuan AI dan keputusan

| # | Temuan | Level | Verifikasi | Keputusan |
| --- | --- | --- | --- | --- |
| 1 | Aturan judul kosong ditulis dua kali: di dialog dan di `AddNote` | blocker | `grep -rn "tidak boleh kosong" lib` menemukan dua sumber aturan | Diterima. Aturan dipindah ke `ValidateNoteTitle` di domain |
| 2 | `ValidateNoteTitle` sebaiknya memakai `RegExp` untuk semua karakter aneh | saran | Tidak ada kebutuhan produk; input bebas teks | Ditolak. Over-engineering, tidak ada bug yang dicegah |
| 3 | `NoteRepositoryImpl` menelan semua exception jadi `LocalFailure` | saran | `catch (e)` pada `fetchNotes` dan `addNote` memang menangkap semua | Diterima sebagian. Pesan tetap ramah, tapi error asli ikut dicetak ke pesan |
| 4 | `syncNotes` harus paralel dengan `Future.wait` | saran | Data demo < 20 baris, SQLite lokal | Ditolak. Belum ada bukti bottleneck, optimasi prematur |
| 5 | Dialog tambah catatan tidak me-reset pesan error | blocker | `StatefulBuilder` membuat state lokal per dialog, jadi error selalu mulai `null` | Ditolak. AI menuduh bug yang tidak ada, dibuktikan dengan membaca alur `showDialog` |

Hasil akhir: 2 temuan diterima (1 blocker, 1 saran sebagian), 3 ditolak dengan
alasan tertulis. Tidak ada temuan yang diterapkan tanpa bukti.

## Bukti untuk temuan yang diterima

1. Sebelum perbaikan, pesan "Judul tidak boleh kosong." muncul di
   `notes_page.dart` dan `add_note.dart`. Setelah perbaikan hanya ada di
   `validate_note_title.dart` dan dipakai oleh keduanya.
2. Perilaku dijaga oleh test:

```
flutter test test/validate_note_title_test.dart
00:00 +4: All tests passed!
```

## Yang tidak diambil dari AI

- Usulan `RegExp` dan `Future.wait` menambah kompleksitas tanpa masalah nyata
  yang bisa direproduksi.
- Tudingan bug pada dialog terbukti salah setelah alur `showDialog` dibaca.

## Catatan

Review sejawat dengan pasangan belum dilakukan. Sebagai gantinya, peran
reviewer diambil oleh AI, lalu setiap temuan diverifikasi manual dengan
`grep`, test, dan pembacaan kode.

## Review AI lanjutan pada branch Week 8

Prompt: periksa apakah alur judul kosong terbukti di UI, apakah snapshot lolos analisis pada SDK terpasang, dan apakah perubahan memerlukan aturan judul baru.

Output awal:
1. Kebenaran/tes: tes domain belum membuktikan tombol Simpan menampilkan error pada dialog. Tambahkan tes widget lewat alur pengguna.
2. Build: tujuh import Material lama memunculkan diagnostik deprecation pada SDK terpasang. Ikuti import Material UI yang sudah dipakai aplikasi kumulatif.
3. Saran opsional: perketat karakter judul dengan RegExp jika ada kebutuhan produk.

| Temuan | Bukti | Keputusan |
| --- | --- | --- |
| Dialog belum punya tes widget | Awalnya tes hanya memeriksa validator, use case, dan NoteTile. Tes baru mengklik Simpan dan menemukan pesan error. Emulator menunjukkan pesan yang sama. | Terima. |
| Analyze memunculkan 7 info | Sebelum edit: `deprecated_member_use` pada 7 import. Setelah edit: `No issues found!` dengan `--fatal-infos`. | Terima. |
| RegExp untuk judul | Aturan saat ini menerima teks bebas sampai 80 karakter. Tidak ada kasus gagal yang membutuhkan pola tambahan. | Tolak. |