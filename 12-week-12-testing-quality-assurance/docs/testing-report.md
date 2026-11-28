# Laporan Pengujian Minggu 12

## Skenario yang diuji

| # | Skenario | Jenis | File | Hasil |
| --- | --- | --- | --- | --- |
| 1 | Judul kosong / hanya spasi ditolak | Unit | `test/validate_note_title_test.dart` | Lulus |
| 2 | Judul tepat 80 karakter diterima, 81 ditolak | Unit (batas) | `test/validate_note_title_test.dart` | Lulus |
| 3 | Pencarian tidak peduli huruf besar/kecil | Unit | `test/search_notes_test.dart` | Lulus |
| 4 | Pencarian tanpa hasil mengembalikan list kosong | Unit (edge) | `test/search_notes_test.dart` | Lulus |
| 5 | Repository gagal → `failure` diteruskan, bukan exception | Unit (error) | `test/get_notes_test.dart` | Lulus |
| 6 | Parser SSE aman untuk JSON rusak dan `[DONE]` | Unit (error) | `test/ai_sse_parser_test.dart` | Lulus |
| 7 | Stream AI gagal di tengah → pesan user tetap, error tampil | Unit (error) | `test/ai_chat_notifier_test.dart` | Lulus |
| 8 | Empty state daftar catatan | Widget | `test/notes_page_test.dart` | Lulus |
| 9 | Dialog menolak judul kosong | Widget | `test/notes_page_test.dart` | Lulus |
| 10 | Pencarian menyaring daftar + empty state | Widget | `test/search_widget_test.dart` | Lulus |
| 11 | Chat menampilkan jawaban streaming | Widget | `test/ai_chat_widget_test.dart` | Lulus |
| 12 | Chat fallback saat API key kosong | Widget | `test/ai_chat_widget_test.dart` | Lulus |
| 13 | Tambah catatan lewat alur aplikasi nyata | Integrasi | `integration_test/app_test.dart` | Lulus |
| 14 | Judul kosong ditolak di perangkat | Integrasi | `integration_test/app_test.dart` | Lulus |
| 15 | Judul valid tersimpan dan tampil di daftar | Widget | `test/notes_page_test.dart` | Lulus |

## Arrange, Act, Assert

Tes simpan judul valid menyiapkan fake repository kosong, mengisi dialog dan menekan Simpan, lalu memeriksa dialog tertutup serta catatan muncul di daftar dan repository.

## Hasil eksekusi

```
flutter test
00:14 +28: All tests passed!

flutter test integration_test/app_test.dart -d emulator-5554
00:07 +2: All tests passed!
```

## Cakupan kode

```
flutter test --coverage
line coverage 52,7% (302/573)
```

Angka ini bukan target. Bagian yang belum tercakup kebanyakan widget UI yang
tidak punya logika baru: halaman cache posts, halaman pengaturan, dan dialog
API key. Menambah test hanya untuk menaikkan persentase tidak dilakukan.

## Temuan yang belum terselesaikan

1. **Belum ada test untuk `syncNotes` dengan kegagalan jaringan.** Saat ini
   sync memakai `Future.delayed` sebagai simulasi, jadi test akan bergantung
   pada waktu. Perlu abstraksi clock sebelum diuji.
2. **Widget test tidak menjalankan SQLite sungguhan.** Semua test memakai fake
   repository, jadi query SQL hanya teruji lewat integration test.
3. **Dialog API key belum punya widget test.** Prioritas rendah karena hanya
   menyimpan string, tetapi tetap tercatat sebagai celah.

## Catatan lingkungan

Build Android di folder yang mengandung spasi gagal pada cache Kotlin
inkremental. Solusi yang dipakai: `kotlin.incremental=false` di
`android/gradle.properties`. Tanpa itu, `assembleDebug` berhenti dengan
`Could not close incremental caches`.
