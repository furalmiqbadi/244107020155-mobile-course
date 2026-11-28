# Week 9 — AI-Assisted Development / Vibe Coding

File: [search_notes](lib/features/notes/domain/usecases/search_notes.dart) | [notes_page](lib/features/notes/presentation/pages/notes_page.dart)

Fitur pencarian judul catatan (tidak peduli huruf besar/kecil) dengan empty state terpisah. Logika filter ada di domain, UI hanya menampilkan.

# Tugas utama
<img src="screenshots/search.png" alt="search" style="max-width: 300px; width: 100%;"/>
<img src="screenshots/empty-search.png" alt="empty-search" style="max-width: 300px; width: 100%;"/>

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
flutter analyze                 # cek error/warning
flutter test                    # unit + widget test
flutter run -d emulator-5554    # jalankan di emulator
dart format .                   # rapikan format
```

Catatan: folder ini snapshot kode. Jalankan dari project kerja agar platform
Android tersedia.

## Hasil mesin

```
flutter analyze
No issues found! (ran in 8.7s)

dart format --output=none --set-exit-if-changed .
Formatted 27 files (0 changed) in 0.09 seconds.

flutter test
00:06 +15: All tests passed!
```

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
