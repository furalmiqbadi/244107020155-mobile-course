# AI Review vs Keputusan Final

## Prompt yang Digunakan

> Review PR Flutter ini sebagai senior Flutter dev.
> Konteks: feature-first Clean Architecture (presentation -> domain <- data), Riverpod, GoRouter, SQLite + Dio.
> Fokus: kebenaran, arsitektur, dan test. Abaikan style.
> Berikan 5 temuan teratas + level (blocker/saran) + alasan + usulan potongan kode perbaikan.

## Temuan AI vs Keputusan

| Temuan AI | Level | Keputusan | Alasan |
|-----------|-------|-----------|--------|
| `AddNote` belum memvalidasi judul kosong | Blocker | Diterima | Pengguna bisa menyimpan catatan tanpa judul; UI jadi membingungkan |
| Validasi harus di use case, bukan hanya di UI | Saran | Diterima | Aturan bisnis terpusat dan bisa diuji tanpa widget |
| Test sebaiknya memakai repository palsu | Saran | Diterima | Domain diuji murni tanpa SQLite; argumen yang dikirim bisa diperiksa |
| `dart format` dan analyze wajib di CI | Saran | Diterima | Mencegah debat gaya berulang dan PR kotor |
| Buat use case terpisah untuk setiap CRUD satu baris | Saran | Ditolak | Over-engineering untuk satu fitur kecil; repository langsung sudah cukup |

## Bukti

- Test `menolak judul kosong tanpa menyentuh repository` membuktikan `AddNote` mengembalikan `LocalFailure` dan repository tidak dipanggil.
- Test `mengirim judul dan body yang sudah di-trim` membuktikan input dibersihkan sebelum masuk repository.
- `grep` import domain bersih dari Flutter/SQLite/Dio.
- `flutter analyze` bersih, `dart format` bersih, `flutter test` 6/6.
- Perubahan PR kecil (< 300 baris): satu use case, satu test, dan pesan error UI.

## Catatan Kejujuran

Review di atas adalah review awal oleh AI + self-review. Review sejawat manusia belum dilakukan; statusnya dicatat sebagai menunggu reviewer di README.