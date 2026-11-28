# Week 12 — Testing & Quality Assurance

File: [notes_page_test](test/notes_page_test.dart) | [ai_chat_notifier_test](test/ai_chat_notifier_test.dart) | [app_test](integration_test/app_test.dart)

Tiga lapis pengujian: unit untuk aturan bisnis, widget untuk tampilan dan interaksi, integrasi untuk alur nyata di emulator. Semua memakai fake, jadi tidak butuh internet atau API key.

# Tugas utama
<img src="screenshots/testing.png" alt="daftar-catatan" style="max-width: 300px; width: 100%;"/>

Aplikasi yang sama, sekarang dijaga 27 test. Alur tambah catatan diuji di perangkat sungguhan lewat `integration_test`.

## Pembagian jenis test

| Jenis | Yang diuji | Contoh |
| --- | --- | --- |
| Unit | Aturan tanpa UI | Validasi judul, filter pencarian, parser SSE |
| Widget | Tampilan + interaksi | Empty state, dialog error, chat fallback |
| Integrasi | Alur end-to-end | Tambah catatan di emulator, judul kosong ditolak |

## Kenapa fake, bukan API atau database asli

`FakeNotesRepository` dan `FakeAiClient` memberi data yang dikendalikan test.
Hasilnya test cepat, tidak flaky, dan bisa menguji jalur error yang sulit
dipicu dengan server sungguhan. Detail skenario ada di
[laporan pengujian](docs/testing-report.md).

## Cara menjalankan

```bash
flutter pub get                                             # dependency + integration_test
flutter test                                                # 27 unit + widget test
flutter test --coverage                                     # tambah laporan coverage
flutter test integration_test/app_test.dart -d emulator-5554 # alur nyata di emulator
flutter analyze                                             # cek statis
```

Catatan: folder ini snapshot kode. Jalankan dari project kerja agar folder
`android/` tersedia. Folder `integration_test/` ikut disertakan karena
Flutter mewajibkan lokasi itu untuk pengujian integrasi.

## Hasil mesin

```
flutter test
00:05 +27: All tests passed!

flutter test integration_test/app_test.dart -d emulator-5554
00:06 +2: All tests passed!

flutter analyze
No issues found! (ran in 8.6s)
```

Coverage: 51.3% baris (294/573). Fokus pada perilaku, bukan angka.

## Refleksi

1. **Bug apa yang paling mungkin terlewat tanpa test ini?**
   Judul yang hanya berisi spasi. Tanpa test batas, validasi bisa lolos karena
   `isEmpty` saja, lalu database menyimpan catatan tanpa judul.
2. **Bagian mana yang perlu fake, dan bagaimana fake membantu?**
   Repository dan klien AI. Fake membuat jalur error (repository gagal, stream
   putus) bisa diuji tanpa menunggu jaringan atau menghabiskan kuota.
3. **Beda nilai widget test dan integration test di sini?**
   Widget test membuktikan dialog menampilkan error. Integration test
   membuktikan hal yang sama terjadi setelah aplikasi benar-benar dibuka di
   Android, termasuk SQLite dan navigasi.
