# AI Log Minggu 9 — Fitur Pencarian

## Prompt inti (formula 5 slot)

> **Peran:** senior Flutter dev.
> **Konteks:** project feature-first, Riverpod, SQLite + Dio, catatan punya
> `title` dan `body`.
> **Tugas:** tambah pencarian judul catatan beserta empty state.
> **Batas:** jangan ubah arsitektur, filter di domain, maksimal 80 baris,
> jangan tambah dependency.
> **Output:** kode + 3 test case + cara menguji.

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

1. Unit test pertama dengan query `BELANJA` gagal:

```
flutter test test/search_notes_test.dart
Expected: ['Belanja']
  Actual: []
```

2. Penyebabnya `contains` tanpa normalisasi. Perbaikan: `toLowerCase()` pada
   query dan judul, di dalam use case.
3. Setelah perbaikan, 4 unit test dan 1 widget test lulus.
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
