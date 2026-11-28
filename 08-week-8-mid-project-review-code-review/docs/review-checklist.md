# Checklist Review Minggu 8

Dokumen ini mencatat audit riwayat Git, perbaikan pesan commit, dan status
kesiapan project di tengah semester.

## Praktikum 1 — Hygiene branch dan commit

### 1. Audit riwayat Git

- [x] Jalankan `git log --oneline -15`. Riwayat memuat pesan umum seperti `5760829 hapus error`, `370d7d0 update readme 4`, dan `f50895c update`.
- [x] Jalankan `git branch -a`. Remote memiliki `main` dan `develop`. Branch fitur lokal `feature/notes-validation` dan `feature/notes-search` sama-sama menunjuk commit bertanggal 22 November 2026. Pada audit 28 November, keduanya belum melewati satu minggu berdasarkan tanggal commit terakhir.
- [x] Jalankan `git status`. Sebelum audit, working tree bersih dan `develop` sejajar dengan `origin/develop`.
- [x] Catat temuan pada `main`. Riwayat menunjukkan commit non-merge `5760829`. Cara commit itu masuk ke remote tidak diketahui dari riwayat lokal saja.

### 2. Buat branch kerja

- [x] Gunakan `develop` sebagai branch integrasi. Branch lokal sudah mengikuti `origin/develop`.
- [x] Identifikasi branch dan hasil validasi judul. Branch lokal `feature/notes-validation` menunjuk `7e4a740`. Snapshot yang dipush di `develop` pada `94b1e60` berisi validator, perubahan dialog, dan tesnya.
- [x] Buat branch `feature/week8-notes-validation` dari `develop`. Tes widget dan penyesuaian SDK dipisahkan dari dokumentasi serta bukti emulator dalam commit terpisah.

### 3. Simulasi perbaikan tiga pesan commit

- [x] Tulis tiga pesan usulan berdasarkan commit asli yang bisa dibuka lewat SHA. Simulasi ini tidak menulis ulang riwayat.

| SHA | Pesan lama | Pesan usulan | Alasan |
| --- | --- | --- | --- |
| `5760829` | `hapus error` | `chore(js07): hapus notebook JS07_03` | Menyebut notebook yang dihapus. |
| `370d7d0` | `update readme 4` | `docs(week4): perbarui README networking` | Menyebut minggu dan dokumen yang diubah. |
| `f50895c` | `update` | `docs(portfolio): rapikan struktur dokumentasi tugas` | Menjelaskan bahwa commit mengatur ulang dokumentasi portofolio. |

## 2. Branch dan alur kerja

| Branch | Fungsi | Status |
| --- | --- | --- |
| `main` | Rilis, dilindungi | Hanya menerima merge |
| `develop` | Integrasi mingguan | Aktif di origin |
| `feature/notes-validation` | Validasi judul + test | Sudah di-merge ke `develop` |
| `feature/notes-search` | Pencarian judul | Dikerjakan pada minggu 9 |

Alur yang dipakai: issue → branch `feature/*` → commit kecil → PR ke
`develop` → review → squash merge → branch dihapus.

## 3. Kesiapan tengah semester

| Butir | Bukti | Status |
| --- | --- | --- |
| Struktur feature-first | `lib/features/notes/{data,domain,presentation}` | Lulus |
| Dependency rule | `grep` import domain: tidak ada Flutter, Dio, SQLite | Lulus |
| Analisis statis | `flutter analyze` → No issues found! | Lulus |
| Format | `dart format --set-exit-if-changed .` → 0 changed | Lulus |
| Test | `flutter test` → 12/12 lulus | Lulus |
| CI memeriksa format, analyze, dan tes snapshot | Job Week 8 di `.github/workflows/flutter-ci.yml` | Hasil GitHub menunggu run |
| README + screenshot + cara jalan | README minggu ini | Lulus |
| Review sejawat | Belum ada pasangan, diganti review mandiri + AI reviewer | Sebagian |

## 4. Bukti mesin

```
flutter analyze
No issues found! (ran in 8.0s)

dart format --output=none --set-exit-if-changed .
Formatted 25 files (0 changed) in 0.09 seconds.

flutter test
00:09 +12: All tests passed!
```

## 5. Catatan tindak lanjut

1. Review sejawat belum bisa dilakukan karena tugas dikerjakan mandiri. Sebagai
   gantinya, temuan AI diverifikasi satu per satu di
   [ai-review-vs-keputusan.md](ai-review-vs-keputusan.md).
2. Issue [#2](https://github.com/furalmiqbadi/244107020155-mobile-course/issues/2) mencatat pengujian dialog judul kosong. Review, keputusan, dan merge mengikuti hasil dari reviewer sejawat.
3. Temuan gaya berulang sudah dipindahkan ke `dart format` dan CI.

## Bukti dependency rule

Tiga pencarian berikut dijalankan pada `lib/features/notes/domain` dan tidak menemukan hasil (exit code 1).

```text
rg -n 'package:flutter/|package:dio/|package:sqflite/' lib/features/notes/domain
rg -n 'features/notes/data/' lib/features/notes/domain
rg -n 'package:material_ui/' lib/features/notes/domain
```