# Laporan Performa Minggu 11

## Ringkasan

Empat optimasi diterapkan, semuanya bisa dibuktikan lewat test: memisahkan
saklar offline, memakai `select` untuk tema, menambah `RepaintBoundary` pada
baris daftar, dan memastikan widget statis memakai `const`.

## Baseline dan hasil

| Metrik | Baseline | Setelah optimasi | Cara ukur |
| --- | --- | --- | --- |
| `NoteTile` rebuild saat toggle offline | Semua baris | 0 baris | `test/performance_test.dart` |
| Rebuild `MaterialApp` saat tema loading | Ya | Tidak | `select((value) => value.value ?? false)` |
| Baris dibangun untuk 200 catatan | < 20 | < 20 | `ListView.builder` |
| `flutter analyze` | 0 issue | 0 issue | CLI |
| `flutter test` | 23 lulus | 25 lulus | CLI |

## Optimasi yang diterapkan

1. **`_OfflineSwitch` sebagai `ConsumerWidget`**
   Sebelumnya `NotesPage` membaca `forceOfflineProvider`, jadi satu toggle
   membangun ulang seluruh halaman. Sekarang hanya saklar itu yang berubah.
   Alasan: perubahan state kecil tidak boleh menyentuh daftar.

2. **`select` pada provider tema**
   ```dart
   final isDark = ref.watch(
     darkModeProvider.select((value) => value.value ?? false),
   );
   ```
   Alasan: `AsyncValue` berubah dua kali (loading lalu data), sedangkan yang
   dipakai UI hanya satu `bool`.

3. **`RepaintBoundary` per baris catatan**
   Alasan: satu baris yang berubah (misalnya badge dirty) tidak memaksa
   tetangganya ikut repaint.

4. **Widget statis `const`**
   Alasan: instance yang sama dipakai ulang, jadi Flutter bisa melewati
   rebuild.

## Yang sengaja tidak dilakukan

- **Pagination**: data lokal masih puluhan baris dan `ListView.builder` sudah
  lazy. Menambah pagination berarti menambah state, test, dan kasus tepi tanpa
  masalah yang terbukti.
- **`CachedNetworkImage`**: layar cache hanya menampilkan teks posts, tidak ada
  gambar yang perlu di-decode.
- **`Future.wait` pada sync**: jumlah catatan kecil, dan urutan tulis SQLite
  lebih aman dijalankan berurutan.

## Verifikasi

```
flutter analyze
No issues found! (ran in 8.8s)

flutter test
00:03 +25: All tests passed!

dart format --output=none --set-exit-if-changed .
Formatted 38 files (0 changed)
```

Test pembuktian:

```
flutter test test/performance_test.dart
00:01 +2: All tests passed!
```

Satu test sengaja pernah dibuat gagal dengan mengembalikan
`ref.watch(forceOfflineProvider)` di `NotesPage`. Test langsung merah, jadi
test ini benar-benar menjaga perilaku, bukan sekadar lulus.

## Keterbatasan

Screenshot Flame Chart before/after tidak disertakan karena perekaman DevTools
butuh interaksi manual dan tidak bisa diotomasi di sini. Langkah reproduksinya
ada di [performance-findings.md](performance-findings.md).
