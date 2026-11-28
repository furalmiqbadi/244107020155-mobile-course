# AI Log Minggu 10 — Integrasi Fitur AI

## System prompt

```
Kamu asisten catatan kampus. Jawab dalam Bahasa Indonesia, maksimal 3
kalimat. Jangan meminta atau mengulang data pribadi seperti NIK, nomor
telepon, atau alamat. Jika tidak tahu, katakan tidak tahu.
```

System prompt ini dikirim sebagai `systemInstruction`, bukan ditempel di pesan
pengguna. Tujuannya agar batas bahasa dan privasi tidak bisa ditimpa oleh
prompt user.

## User prompt contoh

```
Ringkas catatan saya tentang persiapan UAS menjadi tiga poin.
```

## Output awal yang diusulkan AI coding assistant

1. Service memakai `package:http` dan menaruh API key langsung di konstanta
   `_apiKey`.
2. Chat screen memakai `setState` dan menampilkan jawaban sekaligus setelah
   request selesai.
3. Error ditampilkan dengan `SnackBar` berisi `e.toString()`.

## Verifikasi dan perbaikan

| Usulan AI | Masalah | Keputusan |
| --- | --- | --- |
| API key di konstanta kode | Key ikut ter-commit dan bisa diekstrak dari APK | Ditolak. Key dibaca dari `flutter_secure_storage` |
| `package:http` | Project sudah memakai Dio terpusat dengan timeout | Ditolak. Pakai `dioProvider` yang ada |
| Jawaban muncul sekaligus | Tidak ada umpan balik saat model lambat | Diterima sebagian. Diganti streaming SSE `streamGenerateContent` |
| `SnackBar` untuk error | Pesan hilang dan tidak bisa dibaca ulang | Ditolak. Banner error yang bisa ditutup |
| Parsing `data:` langsung `jsonDecode` | Baris keep-alive dan `[DONE]` bikin crash | Diterima. Parser mengembalikan `null` untuk baris tak dikenal |

Bukti: `test/ai_sse_parser_test.dart` menguji baris valid, komentar, `[DONE]`,
JSON rusak, dan kandidat kosong. `test/ai_chat_notifier_test.dart` menguji
stream sukses, key kosong, dan stream gagal di tengah jalan.

## Catatan privasi

- Aplikasi tidak mengirim isi catatan secara otomatis. Hanya teks yang diketik
  pengguna di kolom chat yang dikirim.
- UI menampilkan peringatan agar tidak mengirim NIK, nomor telepon, atau
  alamat.
- API key disimpan di secure storage dan tidak pernah ditulis ke repo.

## Batasan yang diketahui

- Belum ada pembatasan kuota per pengguna; satu kirim = satu request.
- Belum ada cache jawaban, jadi pertanyaan sama tetap memanggil API.
- Streaming belum menangani putus koneksi di tengah jawaban; pesan parsial
  dibuang dan user melihat banner error.
