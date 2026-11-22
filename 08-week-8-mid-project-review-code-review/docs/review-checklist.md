# Review Checklist — Mid Project

## Audit Riwayat

| Temuan | Status |
|--------|--------|
| Commit langsung ke `main` | Ada di minggu 1–7 (mis. "Tugas 7", "fix", "update", "hapus error") |
| Pesan commit tidak konvensional | Ada — ditulis ulang di tabel bawah |
| Branch berumur lebih dari 1 minggu | Tidak ada |
| File tak terlacak | `.gitignore` ditambahkan; folder minggu 8 belum di-commit saat audit |
| Branch kerja | `develop` dibuat dari `main`; `feature/notes-validation` untuk PR ini |

## Tabel Commit Sebelum dan Sesudah

| Commit lama | Commit baru (konvensional) | Alasan |
|-------------|----------------------------|--------|
| `fix` | `fix(notes): perbaiki tampilan daftar catatan` | Menyebut scope dan objek yang diperbaiki |
| `update` | `docs(readme): perbarui tautan screenshot minggu 4-5` | "update" tidak menjelaskan apa yang berubah |
| `hapus error` | `chore: hapus notebook JS07 yang error` | Menyebut objek dan alasan penghapusan |

Tabel ini adalah simulasi penulisan ulang pesan; riwayat asli tidak diubah dan tidak di-backdate.

## Hasil Tiga Pemeriksaan Mesin

1. `flutter analyze`: No issues found! (ran in 35.2s)
2. `dart format --output=none --set-exit-if-changed .`: Formatted 22 files (0 changed)
3. `flutter test`: All tests passed! (6/6)

## Pemeriksaan Arsitektur

`grep -rn -E "package:(flutter|sqflite|dio|shared_preferences)" lib/features/notes/domain` tidak menghasilkan apa pun. Domain tetap murni dan tidak bergantung pada Flutter, SQLite, atau Dio.

## Status Kesiapan

- Struktur feature-first: presentation → domain ← data.
- Analyze bersih, format bersih, test hijau.
- PR kecil: validasi judul + test + pesan UI (< 300 baris perubahan).
- README, screenshot aplikasi, dan bukti mesin tersedia.
- Peer review: **belum dilakukan**. Branch `feature/notes-validation` siap direview; status di README ditulis jujur sebagai menunggu reviewer.