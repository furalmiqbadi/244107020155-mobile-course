# Week 10 — Integrasi Fitur AI

File: [ai_chat_page](lib/features/ai/presentation/pages/ai_chat_page.dart) | [gemini_ai_client](lib/features/ai/data/gemini_ai_client.dart) | [ai_providers](lib/features/ai/presentation/providers/ai_providers.dart)

Fitur chat AI dengan jawaban streaming dari Gemini. API key disimpan di secure storage, bukan di kode sumber, dan setiap kegagalan punya pesan yang bisa dibaca pengguna.

# Tugas utama
<img src="screenshots/ai-chat.png" alt="chat-ai" style="max-width: 300px; width: 100%;"/>

Tab **AI** berisi kolom tanya jawab. Jawaban muncul bertahap, ada indikator saat menunggu, dan peringatan privasi di tampilan awal.

## Cara mengatur API key

1. Buka tab **AI**.
2. Tekan ikon kunci di kanan atas.
3. Tempel API key Gemini, lalu **Simpan**.

Key masuk ke `flutter_secure_storage` (keystore Android). Key tidak pernah
ditulis ke file repo dan tidak ikut ter-build ke kode sumber.

## Alur data

```
AiChatPage -> aiChatProvider -> GeminiAiClient (SSE) -> Gemini API
                    |
                    +-> apiKeyProvider -> SecureApiKeyStore
```

1. UI hanya mengirim teks dan menampilkan state.
2. `AiChatNotifier` membaca key, membuka stream, lalu menambahkan potongan
   jawaban ke pesan asisten.
3. `GeminiAiClient` memanggil `streamGenerateContent?alt=sse`, dan
   `parseSseDelta` mengambil teks dari tiap baris `data:`.

## Penanganan error dan fallback

| Kondisi | Yang terjadi |
| --- | --- |
| Key belum diatur | Banner "API key belum diatur", pesan user tidak dikirim |
| Key ditolak (400/401/403) | Banner "API key ditolak. Periksa kembali..." |
| Kuota habis (429) | Banner "Kuota AI habis. Coba lagi nanti..." |
| Jaringan mati | Banner "Layanan AI tidak tersedia..." |
| Stream putus di tengah | Jawaban parsial dibuang, pesan user tetap ada |

## Tabel risiko dan mitigasi

| Risiko | Mitigasi |
| --- | --- |
| API key bocor | Secure storage, tidak ada key di kode, repo, atau screenshot |
| Data pribadi terkirim | System prompt melarang, UI memberi peringatan, tidak ada kirim otomatis isi catatan |
| Biaya melonjak | `maxOutputTokens: 512`, satu request per kirim, tanpa retry otomatis |
| Layanan AI down | Banner error yang bisa ditutup, aplikasi tetap bisa dipakai offline |
| Respons tidak relevan | System prompt + `temperature: 0.3` |
| JSON streaming rusak | Parser mengembalikan `null`, bukan crash |

## Dokumentasi AI

Prompt, output awal, dan keputusan ada di [AI log](docs/ai-log.md).

## Cara menjalankan

```bash
flutter pub get                 # ambil dependency termasuk secure storage
flutter analyze                 # cek error/warning
flutter test                    # 23 test, tanpa panggilan API sungguhan
flutter run -d emulator-5554    # jalankan, lalu isi API key lewat ikon kunci
```

Catatan: folder ini snapshot kode. Jalankan dari project kerja agar folder
`android/` tersedia.

## Hasil mesin

```
flutter analyze
No issues found! (ran in 9.1s)

flutter test
00:03 +23: All tests passed!
```

Test memakai `FakeAiClient` dan `FakeKeyStore`, jadi tidak butuh API key atau
internet.

## Refleksi

1. **Fitur AI mana yang diintegrasikan dan mengapa?**
   Chat asisten, karena paling dekat dengan data catatan: pengguna bisa minta
   ringkasan atau ide judul tanpa berpindah aplikasi.
2. **Bagaimana privasi pengguna dilindungi?**
   Key disimpan di secure storage, isi catatan tidak dikirim otomatis, system
   prompt melarang meminta data pribadi, dan UI memberi peringatan sebelum
   mengetik.
3. **Fallback apa yang disediakan?**
   Banner error per jenis kegagalan, jawaban parsial dibuang agar tidak
   menyesatkan, dan seluruh fitur catatan tetap jalan tanpa AI.
4. **Satu hal yang dipelajari tentang UX fitur AI di mobile?**
   Menunggu jawaban terasa lebih pendek kalau teks muncul bertahap. Indikator
   loading saja tidak cukup, dan error harus tetap terlihat, bukan sekilas di
   SnackBar.
