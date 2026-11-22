# Week 9 — AI-Assisted Development / Vibe Coding
File: [search_notes](lib/features/notes/domain/usecases/search_notes.dart) | [notes_page](lib/features/notes/presentation/pages/notes_page.dart)

Fitur pencarian judul catatan (case-insensitive) dengan empty state. Logika filter ada di domain, UI hanya menampilkan.

# Tugas utama
<img src="screenshots/search.png" alt="search" style="max-width: 500px; width: 100%;"/>
<img src="screenshots/empty-search.png" alt="empty-search" style="max-width: 500px; width: 100%;"/>

## Kode bawaan codelab
- Formula prompt 5 slot (peran, konteks, tugas, batas, output).
- Siklus kerja generate → verify → test → refactor → explain.
- Contoh test sukses/gagal dan perintah verifikasi dari modul.

## Kode sendiri (tugas)
- `SearchNotes` di domain, `searchQueryProvider`, `filteredNotesProvider`.
- TextField pencarian + empty state terpisah.
- 4 unit test + 1 widget test.

## Hasil Mesin

1. `flutter analyze`: No issues found! (ran in 19.2s)
2. `dart format --output=none --set-exit-if-changed .`: Formatted 25 files (0 changed)
3. `flutter test`: All tests passed! (11/11)
4. `grep` import domain: bersih dari Flutter, SQLite, Dio, dan SharedPreferences.

## Cara Menjalankan
```bash
flutter pub get      # ambil dependency
flutter run -d emulator-5554   # jalankan di emulator
flutter test         # unit + widget test
flutter analyze      # cek error/warning
dart format .        # rapikan format
```
Catatan: folder ini snapshot kode. Jalankan dari project kerja `notes_app` agar platform Android tersedia.

---

# AI Prompt Challenge
Folder: [Dokumentasi AI](docs/ai-log.md)

## Prompt inti
> Peran: senior Flutter dev. Konteks: feature-first, Riverpod, SQLite + Dio. Tugas: tambah search judul notes + empty state. Batas: jangan ubah arsitektur, filter di domain, maks 80 baris. Output: kode + 3 test case + cara uji.

### Perbandingan Pendekatan Search
| Aspek | Filter di widget | Use case domain (dipilih) |
|-------|------------------|---------------------------|
| Test | Butuh widget test | Unit test murni |
| Arsitektur | Melanggar pemisahan | Sesuai dependency rule |
| Reuse | Sulit dipakai ulang | Bisa dipakai fitur lain |
| Empty state | Tersebar di builder | Konsisten dari hasil filter |

### Perbandingan Pencocokan
| Aspek | `contains` case-sensitive | `toLowerCase().contains` (dipilih) |
|-------|---------------------------|------------------------------------|
| "BELANJA" vs "belanja" | Tidak cocok | Cocok |
| Prediksi pengguna | Mengejutkan | Wajar |
| Biaya | Paling murah | Sedikit lebih mahal, tetap ringan |

## Prompt penguatan konsep
Filter di domain jika aturan pencarian dipakai di beberapa UI atau perlu diuji tanpa Flutter. Filter di widget hanya untuk pencarian kosmetik satu tempat; tetap batasi agar tidak menambah ketergantungan pada Flutter.

# Refleksi
1. Halusinasi AI apa yang ditemukan dan bagaimana dibuktikan?
   Filter awal case-sensitive; dibuktikan dengan test `BELANJA` yang gagal, lalu diperbaiki dengan `toLowerCase` pada query dan judul.
2. Prompt mana yang paling membantu dan apa yang diubah?
   Formula 5 slot membatasi perubahan arsitektur; batas "filter di domain" mencegah kode SQLite masuk widget.
3. Refactor apa yang dilakukan pada kode AI?
   Filter dipindah dari widget ke `SearchNotes`, lalu kondisi empty state dibedakan antara belum ada catatan dan tidak ada hasil.
4. Keputusan terima/tolak mana yang paling sulit?
   Menolak use case per CRUD karena terlihat rapi tetapi over-engineering untuk satu fitur.