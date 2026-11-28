# Temuan Profiling Minggu 11

## Baseline

Profiling memakai widget test untuk menghitung rebuild serta Flutter DevTools dan VM timeline untuk mengukur frame pada Pixel 6a.

| Skenario | Sebelum | Sesudah |
| --- | --- | --- |
| Toggle "Force offline" | 9 rebuild `NoteTile` | 0 rebuild `NoteTile` |
| Ganti tema gelap | `MaterialApp` ikut dibangun ulang saat `AsyncLoading` → `AsyncData` | Rebuild hanya saat nilai `bool` tema berubah |
| Daftar 200 catatan | `ListView.builder` membangun < 20 baris | Tetap < 20 baris, ditambah `RepaintBoundary` per baris |

## Temuan

1. **Rebuild berlebih dari saklar offline.**
   `NotesPage` membaca `forceOfflineProvider` di `build`, sehingga setiap
   toggle membangun ulang header, kolom pencarian, dan seluruh daftar.
   Bukti: `debugPrintRebuildDirtyWidgets` mencatat `NoteTile` ikut rebuild.

2. **Rebuild dari `AsyncValue` tema.**
   `ref.watch(darkModeProvider)` mengembalikan `AsyncValue`, jadi transisi
   `loading` → `data` memicu rebuild `MaterialApp` walau nilai tema belum
   berubah.

3. **Daftar panjang sudah hemat.**
   `ListView.builder` hanya membangun baris yang terlihat. Ini bukan
   bottleneck, jadi pagination tidak ditambahkan. Alasannya: data catatan
   lokal berjumlah puluhan, dan pagination akan menambah state baru tanpa
   masalah nyata yang dicegah.

## Cara mereproduksi

```bash
flutter test test/performance_test.dart
# dua test: jumlah baris yang dibangun, dan isolasi rebuild saklar offline
```

Untuk profiling manual di perangkat:

```bash
flutter run --profile
# buka DevTools > Performance > Record > scroll daftar > Stop
# cari frame merah/kuning di Flame Chart
```

Hasil aktual, screenshot Frame Analysis, dan profil alokasi ada di [laporan performa](performance-report.md).