# Week 9 — AI-Assisted Development / Vibe Coding

File: [search_notes](lib/features/notes/domain/usecases/search_notes.dart) | [notes_page](lib/features/notes/presentation/pages/notes_page.dart)

Fitur pencarian judul catatan (tidak peduli huruf besar/kecil) dengan empty state terpisah. Logika filter ada di domain, UI hanya menampilkan.

# Tugas utama
<a href="screenshots/unfiltered.png"><img src="screenshots/unfiltered.png" alt="query kosong menampilkan semua catatan" width="300"/></a>
<a href="screenshots/search.png"><img src="screenshots/search.png" alt="search" width="300"/></a>
<a href="screenshots/empty-search.png"><img src="screenshots/empty-search.png" alt="empty-search" width="300"/></a>

Mengetik di kolom pencarian langsung menyaring daftar. Kalau tidak ada yang cocok, muncul pesan yang menyebut kata kunci.

## Kode bawaan codelab
- Formula prompt 5 slot: peran, konteks, tugas, batas, output.
- Siklus kerja generate → verify → test → refactor → explain.
- Contoh test sukses/gagal dan perintah verifikasi dari modul.

## Kode sendiri (tugas)
- `SearchNotes` di domain, `searchQueryProvider`, `filteredNotesProvider`.
- `TextField` pencarian dengan key `search-field` + empty state terpisah.
- 4 unit test + 1 widget test.

## Yang diverifikasi dari AI
AI awalnya memfilter di widget dengan `contains` (peka huruf besar/kecil).
Test `BELANJA` gagal, lalu filter dipindah ke domain dan dinormalisasi.
Detail lengkap ada di [AI log](docs/ai-log.md).

## Cara menjalankan

```bash
flutter pub get                 # ambil dependency
flutter analyze --fatal-infos   # cek analisis statis
flutter test                    # unit + widget test
flutter run -d emulator-5554    # jalankan di emulator
dart format lib test            # rapikan format
```

Untuk menjalankan snapshot ini di Android, salin `app/android` ke salinan sementara folder Week 9 sebagai `android/`, lalu jalankan perintah Flutter dari salinan tersebut. Screenshot di atas diambil dari build snapshot itu.

## Hasil mesin

```
flutter analyze
No issues found! (ran in 35.8s)

dart format --output=none --set-exit-if-changed lib test
Formatted 27 files (0 changed) in 0.09 seconds.

flutter test
00:08 +15: All tests passed!
```

## Checklist Week 9

- [x] Praktikum 1. Simpan prompt lima slot dan konteks proyek di AI log.
- [x] Praktikum 2. Verifikasi pencarian di layer domain dengan empat unit test dan satu widget test.
- [x] Praktikum 3. Reproduksi tes merah pada salinan sementara, pulihkan normalisasi, dan jalankan tiga pemeriksaan akhir.
- [x] Uji manual. Query kosong menampilkan daftar, `BELANJA` menemukan Belanja bulanan, dan `zzz` memunculkan empty state. Tiga screenshot berasal dari snapshot Week 9 di Pixel 6a.
- [x] AI Challenge. Catat temuan yang diterima dan usulan yang ditolak beserta buktinya.
- [x] Tugas dan refleksi. Dokumentasikan fitur, stack, hasil tes, dan jawaban refleksi.

Stack: Flutter, Riverpod, SQLite, dan Dio.

## Refleksi

1. **Halusinasi AI apa yang ditemukan dan bagaimana dibuktikan?**
   Filter awal memakai `contains` yang peka huruf besar/kecil. Dibuktikan
   dengan test `BELANJA` yang gagal, lalu diperbaiki dengan `toLowerCase()`
   pada query dan judul.
2. **Prompt mana yang paling membantu dan apa yang diubah?**
   Formula 5 slot. Batas "filter di domain" mencegah kode filter masuk ke
   widget, dan batas 80 baris menjaga output tetap kecil.
3. **Refactor apa yang dilakukan pada kode AI?**
   Filter dipindah ke `SearchNotes`, query di-`trim()`, dan empty state
   dibedakan antara "belum ada catatan" dan "tidak ada hasil".
4. **Keputusan terima/tolak mana yang paling sulit?**
   Menolak use case terpisah per operasi CRUD. Terlihat rapi, tetapi
   over-engineering untuk satu fitur kecil.
