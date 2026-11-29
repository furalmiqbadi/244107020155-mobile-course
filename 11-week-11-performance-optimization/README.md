# Week 11 — Optimasi Performa

File: [notes_page](lib/features/notes/presentation/pages/notes_page.dart) | [performance_test](test/performance_test.dart) | [laporan performa](docs/performance-report.md)

Empat optimasi kecil yang bisa dibuktikan: saklar offline tidak lagi membangun ulang daftar, tema memakai `select`, tiap baris dibungkus `RepaintBoundary`, dan widget statis memakai `const`.

# Tugas utama
<a href="screenshots/notes-optimized.png"><img src="screenshots/notes-optimized.png" alt="daftar-catatan" width="300"/></a>

Tampilan tidak berubah. Yang berubah adalah jumlah pekerjaan yang dilakukan Flutter saat state kecil berubah.

## Temuan utama

| Temuan | Dampak | Tindakan |
| --- | --- | --- |
| `NotesPage` membaca `forceOfflineProvider` | Toggle offline membangun ulang seluruh daftar | Saklar dipisah jadi `_OfflineSwitch` |
| Tema dibaca sebagai `AsyncValue` | Rebuild saat loading → data | Ganti ke `select((v) => v.value ?? false)` |
| Baris daftar repaint bersamaan | Badge dirty memicu repaint tetangga | `RepaintBoundary` per baris |
| Widget statis tanpa `const` | Rebuild murah tapi sia-sia | Tambah `const` |

## Bukti pengukuran

```
flutter test test/performance_test.dart
00:01 +2: All tests passed!
```

Test pertama menghitung baris yang dibangun untuk 200 catatan: kurang dari 20.
Test kedua mencatat rebuild lewat `debugPrintRebuildDirtyWidgets` saat saklar
offline di-toggle: tidak ada `NoteTile` yang dibangun ulang.

Test kedua pernah dibuat gagal dengan sengaja (mengembalikan
`ref.watch(forceOfflineProvider)` di halaman), dan hasilnya merah. Artinya test
ini benar-benar menjaga perilaku.

## Yang sengaja dilewati

Pagination, `CachedNetworkImage`, dan sync paralel tidak dipakai karena tidak
ada bottleneck yang terbukti pada data lokal. Alasannya ditulis di
[laporan performa](docs/performance-report.md).

## Cara menjalankan

```bash
flutter pub get                 # ambil dependency
flutter analyze                 # cek error/warning
flutter test                    # 25 test, termasuk 2 test performa
flutter run --profile           # profiling manual di DevTools
dart format .                   # rapikan format
```

Untuk menguji snapshot, salin folder Week 11 ke lokasi sementara dan tambahkan `android/`, `pubspec.yaml`, `pubspec.lock`, dan `analysis_options.yaml` dari `app/`.

## Hasil mesin

```
flutter analyze
No issues found!

flutter test
00:19 +25: All tests passed!

dart format --output=none --set-exit-if-changed .
Formatted 38 files (0 changed)
```

## Checklist Week 11

- [x] Verifikasi baseline dengan tes rebuild dan build profile.
- [x] Ukur ulang dengan skenario yang sama. UI frame 2,29 → 2,00 ms dan rebuild NoteTile 9 → 0. Waktu raster naik pada pengukuran emulator.
- [x] Bandingkan profil alokasi setelah lima kali buka detail dan kembali.
- [x] Analisis bersih, 25 tes lulus, dan empat jawaban refleksi.
- [x] Simpan [grafik sebelum](screenshots/before-profile.png), [grafik sesudah](screenshots/after-profile.png), dan tampilan aplikasi.
- [x] Screenshot Flame Chart detail pada jalur Flutter UI dan raster. [Sebelum](screenshots/before-flame-chart.png) dan [sesudah](screenshots/after-flame-chart.png).

## Refleksi

1. **Optimasi mana yang paling berdampak?**
   Memisahkan `_OfflineSwitch`. Sebelumnya satu toggle menyentuh seluruh
   halaman dan daftar; sekarang hanya satu widget kecil.
2. **Bagaimana memastikan optimasi bekerja, bukan placebo?**
   Dengan test yang mengukur rebuild, bukan dengan perasaan "terasa lebih
   cepat". Test juga diverifikasi bisa gagal saat regresi dikembalikan.
3. **Trade-off yang dihadapi?**
   `_OfflineSwitch` menambah satu widget dan satu file-level class. `select`
   menambah satu baris yang harus dipahami pembaca baru. Keduanya masih murah.
4. **Kapan optimasi prematur harus dihindari?**
   Saat belum ada bukti bottleneck. Pagination dan sync paralel ditolak karena
   data masih kecil dan belum ada angka yang menunjukkan masalah.
