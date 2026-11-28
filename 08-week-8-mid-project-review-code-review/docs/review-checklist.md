# Checklist Review Minggu 8

Dokumen ini mencatat audit riwayat Git, perbaikan pesan commit, dan status
kesiapan project di tengah semester.

## 1. Audit riwayat commit

Commit yang sudah rapi di branch `develop`:

| Commit | Pesan |
| --- | --- |
| `453cc88` | `chore: tambah gitignore artefak build` |
| `7e4a740` | `feat(notes): validasi judul kosong + test + CI` |
| `80fbbfb` | `chore: integrasikan review minggu 8 (review sejawat menunggu)` |

Tiga pesan lama yang diperbaiki saat review:

| Sebelum | Sesudah | Alasan |
| --- | --- | --- |
| `fix bug` | `fix(notes): cegah simpan judul kosong + test` | Menyebut apa yang diperbaiki, di layer mana, dan buktinya. |
| `update` | `feat(notes): validasi judul di domain + 4 unit test` | Tipe commit jelas dan hasilnya bisa diverifikasi. |
| `final fix beneran` | `chore(ci): jalankan analyze + test di pull request` | Tidak ada lagi istilah "final" yang tidak bermakna. |

Aturan yang dipakai: `tipe(scope): deskripsi`, dengan tipe `feat`, `fix`,
`refactor`, `test`, `docs`, atau `chore`.

## 2. Branch dan alur kerja

| Branch | Fungsi | Status |
| --- | --- | --- |
| `main` | Rilis, dilindungi | Hanya menerima merge |
| `develop` | Integrasi mingguan | Aktif, 5 commit di depan `main` |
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
| Test | `flutter test` → 10/10 lulus | Lulus |
| CI menolak PR kotor | `.github/workflows/flutter-ci.yml` | Lulus |
| README + screenshot + cara jalan | README minggu ini | Lulus |
| Review sejawat | Belum ada pasangan, diganti review mandiri + AI reviewer | Sebagian |

## 4. Bukti mesin

```
flutter analyze
No issues found! (ran in 8.8s)

dart format --output=none --set-exit-if-changed .
Formatted 24 files (0 changed) in 0.08 seconds.

flutter test
00:01 +10: All tests passed!
```

## 5. Catatan tindak lanjut

1. Review sejawat belum bisa dilakukan karena tugas dikerjakan mandiri. Sebagai
   gantinya, temuan AI diverifikasi satu per satu di
   [ai-review-vs-keputusan.md](ai-review-vs-keputusan.md).
2. PR contoh disiapkan sebagai simulasi: satu branch, satu fitur, satu PR.
3. Temuan gaya berulang sudah dipindahkan ke `dart format` dan CI.
