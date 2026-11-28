# Laporan Performa Minggu 11

## Ringkasan

Empat teknik dipakai: memisahkan
saklar offline, memakai `select` untuk tema, menambah `RepaintBoundary` pada
baris daftar, dan memastikan widget statis memakai `const`.

## Baseline dan hasil

| Metrik | Baseline | Setelah optimasi | Cara ukur |
| --- | --- | --- | --- |
| `NoteTile` rebuild saat toggle offline | 9 rebuild | 0 rebuild | `test/performance_test.dart` |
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
No issues found!

flutter test
00:19 +25: All tests passed!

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

## Reproduksi baseline

Di salinan sementara snapshot Week 11, ganti `lib/main.dart` dan `notes_page.dart` dengan versi Week 10. Jalankan tes yang sama dengan 10 catatan di viewport widget test. Baseline gagal dengan sembilan log `Building NoteTile`; snapshot Week 11 lulus dengan nol. Pengukuran ini menghitung rebuild widget, bukan durasi frame atau memori.
## Profiling Pixel 6a

Kedua build memakai mode profile x64 pada emulator yang sama. Baseline memakai layar daftar dan root app Week 10, dengan konfigurasi dan data yang sama. Skenario: toggle Force offline, tiga swipe, buka dan tutup detail lima kali, lalu tarik untuk refresh. Daftar berisi satu catatan.

| Metrik | Week 10 | Week 11 |
| --- | ---: | ---: |
| Frame tercatat | 133 | 133 |
| Durasi rata-rata event UI `Frame` | 2,29 ms | 2,00 ms |
| Durasi rata-rata `BUILD` | 0,51 ms | 0,33 ms |
| Durasi rata-rata `GPURasterizer::Draw` | 5,60 ms | 9,71 ms |
| Event raster > 16,67 ms | 5 | 22 |
| Heap Dart selesai skenario | 15.854.352 byte | 14.586.512 byte |
| PSS proses Android selesai skenario | 132.578 KiB | 133.370 KiB |

Durasi dihitung dari pasangan event mulai/selesai pada VM timeline. Jumlah event raster di atas anggaran 60 Hz memakai ambang 16,67 ms langsung dari trace. Badge jank DevTools memakai perhitungan Flutter Frames dan menunjukkan 3 → 16 pada grafik yang tersimpan. Hasil emulator satu kali ini menunjukkan pekerjaan UI turun, sementara raster lebih lambat. Data ini belum cukup untuk menyimpulkan penyebab regresi raster atau performa perangkat fisik.

- [DevTools sebelum](../screenshots/before-profile.png)
- [DevTools sesudah](../screenshots/after-profile.png)

Dua screenshot grafik di atas memakai **Flutter Frames dan Frame Analysis**. Flame Chart di bawah memakai penampil Perfetto bawaan Flutter DevTools. Masing-masing menampilkan cuplikan enam frame pada posisi yang sama dari trace VM asli, dengan event build, layout, paint, dan raster. Angka pada tabel tetap dihitung dari trace lengkap.

- [Flame Chart sebelum](../screenshots/before-flame-chart.png)
- [Flame Chart sesudah](../screenshots/after-flame-chart.png)

## Pemeriksaan memori

Bandingkan profil alokasi Dart setelah GC, sebelum dan sesudah lima kali membuka detail dan kembali pada Week 11. Heap berubah dari 12.372.272 menjadi 12.438.320 byte. Jumlah instance `NoteDetailPage` tetap 0, `NoteTile` tetap 1, dan `TextEditingController` tetap 1. Kelas yang diperiksa tidak bertambah pada skenario ini.