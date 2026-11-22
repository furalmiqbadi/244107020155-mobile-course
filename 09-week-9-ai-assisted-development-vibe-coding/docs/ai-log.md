# AI Log — Pencarian Judul Catatan

## Prompt 5 Slot

```text
Peran: senior Flutter developer
Konteks: feature-first Clean Architecture (presentation -> domain <- data),
         Riverpod 3, SQLite + Dio, project notes_app
Tugas: tambah pencarian judul notes + empty state
Batas: jangan ubah arsitektur, filter di domain, maks 80 baris
Output: kode + 3 test case + cara uji
```

## Output Awal AI

| File | Isi |
|------|-----|
| `search_notes.dart` | Use case murni `SearchNotes.call(notes, query)` |
| `notes_providers.dart` | `searchQueryProvider`, `filteredNotesProvider` |
| `notes_page.dart` | TextField pencarian + empty state |
| `search_notes_test.dart` | 4 unit test |
| `search_widget_test.dart` | 1 widget test alur search + empty state |

## Verifikasi 6 Langkah

1. **Baca tiap baris.** Filter ditempatkan di use case domain, bukan di widget.
2. **Cek import.** `grep -rn -E "package:(flutter|sqflite|dio|shared_preferences)" lib/features/notes/domain` tidak menghasilkan apa pun.
3. **Cek API.** `Notifier`, `NotifierProvider`, `Provider`, dan `AsyncValue.whenData` tersedia di flutter_riverpod 3.4.3 yang dipakai project.
4. **Analyze.** `flutter analyze` → No issues found!
5. **Test.** 4 unit test search + 1 widget test; semua hijau.
6. **Uji manual.** Query kosong (semua tampil), `belanja` (2 hasil), `zzz` (empty state).

## Temuan AI yang Terbukti Benar

| Temuan | Bukti | Perbaikan |
|--------|-------|-----------|
| Filter awal case-sensitive | Test `BELANJA` gagal sebelum `toLowerCase` | Query dan judul di-lowercase sebelum `contains` |
| Query dengan spasi di ujung tidak cocok | Test `  rapat  ` gagal sebelum trim | `query.trim()` sebelum pencarian |
| Empty state belum membedakan "belum ada catatan" dan "tidak ada yang cocok" | Widget test tidak menemukan `empty-search` | Pesan dan key dibedakan berdasarkan query |

## Usulan AI yang Ditolak

| Usulan | Alasan ditolak |
|--------|----------------|
| Filter langsung di `ListView`/widget | Melanggar pemisahan; logika tidak bisa diuji tanpa Flutter |
| Tambah package fuzzy search | YAGNI; kebutuhan hanya pencarian judul sederhana |
| Use case terpisah per operasi CRUD | Over-engineering untuk satu fitur kecil |
| Simpan query di database | Query adalah state UI sementara, bukan data domain |

## Bukti Mesin

```text
flutter analyze
No issues found! (ran in 19.2s)

dart format --output=none --set-exit-if-changed .
Formatted 25 files (0 changed)

flutter test
+11: All tests passed!
```

## Catatan Kejujuran

Log ini merangkum prompt dan keputusan nyata selama implementasi bersama AI assistant. Tidak ada reviewer manusia yang dikarang; review sejawat tetap berstatus menunggu di Minggu 8.