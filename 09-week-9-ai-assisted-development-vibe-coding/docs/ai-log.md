# AI Log Minggu 9 — Fitur Pencarian

## Prompt inti (formula 5 slot)

> **Peran:** senior Flutter dev.
> **Konteks:** project feature-first, Riverpod, SQLite + Dio, catatan punya
> `title` dan `body`.
> **Tugas:** tambah pencarian judul catatan beserta empty state.
> **Batas:** jangan ubah arsitektur, filter di domain, maksimal 80 baris,
> jangan tambah dependency.
> **Output:** kode + 3 test case + cara menguji.

## Konteks proyek untuk prompt

- UI membaca provider di `lib/features/notes/presentation/`.
- Kontrak repository sudah menyediakan `fetchNotes()`; pencarian memakai daftar `Note` yang sudah dimuat.
- Snapshot memakai Flutter, Riverpod 3, SQLite melalui sqflite, dan Dio. Perubahan import Material UI hanya untuk kompatibilitas SDK yang terpasang.

## Hasil generate awal

AI mengusulkan `TextField` dengan `onChanged` yang langsung memfilter list di
dalam `ListView.builder`:

```dart
onChanged: (value) {
  setState(() {
    _notes = _allNotes.where((n) => n.title.contains(value)).toList();
  });
},
```

Kode ini jalan, tetapi melanggar batas prompt: filter ada di widget, bukan di
domain, dan `contains` peka huruf besar/kecil.

## Verifikasi

1. Pada salinan sementara snapshot Week 9, saya hapus kedua pemanggilan `toLowerCase()` dan menjalankan tes `BELANJA`. Hasilnya gagal:

```
flutter test test/search_notes_test.dart
Expected: an object with length of <2>
  Actual: []
```

2. Penyebabnya `contains` tanpa normalisasi. Perbaikan: `toLowerCase()` pada
   query dan judul, di dalam use case.
3. Setelah normalisasi dipulihkan, 4 unit test pencarian lulus. Seluruh snapshot lulus 15 tes, termasuk tes widget pencarian.
4. `grep -rn "import 'package:flutter" lib/features/notes/domain` tidak
   menemukan apa pun, jadi dependency rule tetap aman.

## Perbandingan pendekatan

| Aspek | Filter di widget | Use case domain (dipilih) |
| --- | --- | --- |
| Test | Butuh widget test | Unit test murni |
| Arsitektur | Melanggar pemisahan | Sesuai dependency rule |
| Reuse | Sulit dipakai ulang | Bisa dipakai fitur lain |
| Empty state | Tersebar di builder | Konsisten dari hasil filter |

| Aspek | `contains` case-sensitive | `toLowerCase().contains` (dipilih) |
| --- | --- | --- |
| "BELANJA" vs "belanja" | Tidak cocok | Cocok |
| Prediksi pengguna | Mengejutkan | Wajar |
| Biaya | Paling murah | Sedikit lebih mahal, tetap ringan |

## Yang diperbaiki dari hasil AI

1. Filter dipindah dari widget ke `SearchNotes` di domain.
2. Query dan judul dinormalisasi dengan `toLowerCase()`.
3. Query di-`trim()` agar spasi di ujung tidak menghasilkan empty state palsu.
4. Empty state dibedakan: belum ada catatan vs tidak ada hasil pencarian.
5. Test ditambah kasus huruf besar/kecil, query kosong, dan tanpa kecocokan.

## Prompt penguatan konsep

> Kapan filter sebaiknya di domain dan kapan cukup di widget?

Jawaban: filter di domain jika aturan pencarian dipakai di beberapa UI atau
perlu diuji tanpa Flutter. Filter di widget hanya untuk pencarian kosmetik di
satu tempat, dan tetap tidak boleh menambah ketergantungan pada Flutter di
layer domain.

## Kesimpulan

AI berguna untuk mempercepat kerangka UI, tetapi keputusan arsitektur tetap
manual. Satu-satunya halusinasi yang terbukti adalah asumsi bahwa `contains`
sudah cukup; itu terbukti salah lewat test yang gagal.

## AI Challenge lanjutan

Prompt review: tinjau pencarian judul Flutter dengan arsitektur feature-first, Riverpod, SQLite, dan Dio. Beri tiga temuan beserta tingkat dan alasan, fokus pada kebenaran, arsitektur, dan tes.

Output review:
1. Wajib: pencarian perlu normalisasi huruf. Query `BELANJA` gagal dengan `contains` peka huruf.
2. Saran: pindahkan operasi filter ke use case murni agar bisa diuji tanpa widget.
3. Saran opsional: tambahkan pencarian fuzzy untuk menangani salah ketik.

| File | Keputusan | Bukti |
| --- | --- | --- |
| `search_notes.dart` | Terima dengan refactor ke domain. | Query `BELANJA` mengembalikan 0 dari 2 hasil saat normalisasi dimatikan. Empat tes lulus setelah dipulihkan. |
| `notes_providers.dart` | Terima state dan hasil filter lewat Riverpod. | Provider memanggil use case dan UI membaca hasilnya. |
| `notes_page.dart` | Terima UI pencarian dan empty state. Tolak fuzzy search untuk tugas ini. | Tes widget membuktikan penyaringan dan empty state. Materi meminta pencarian judul sederhana dan tidak menetapkan pencocokan salah ketik. |

Pemeriksaan import dengan `rg -n 'package:(flutter|material_ui|dio|sqflite)' lib/features/notes/domain` tidak menemukan kecocokan.