# Week 12 — Testing & Quality Assurance

File: [notes_page_test](test/notes_page_test.dart) | [ai_chat_notifier_test](test/ai_chat_notifier_test.dart) | [app_test](integration_test/app_test.dart)

Tiga lapis pengujian: unit untuk aturan bisnis, widget untuk tampilan dan interaksi, integrasi untuk alur nyata di emulator. Unit dan widget test memakai fake sesuai skenario. Tes integrasi membuka aplikasi di Android dan memakai SQLite lokal. Keduanya berjalan tanpa API key.

# Tugas utama
<a href="screenshots/testing.png"><img src="screenshots/testing.png" alt="Catatan uji Week 12 tampil setelah disimpan" width="300"/></a>

Alur tambah catatan dan penolakan judul kosong diuji lewat `integration_test` pada emulator Pixel 6a.

Bukti uji manual dari build Week 12 di Pixel 6a: [judul valid tersimpan](screenshots/testing.png) dan [judul kosong ditolak](screenshots/validation.png).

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
flutter test                                                # unit + widget test
flutter test --coverage                                     # tambah laporan coverage
flutter test integration_test/app_test.dart -d emulator-5554 # alur nyata di emulator
flutter analyze --fatal-infos                               # cek statis
```

Untuk menguji snapshot, salin folder Week 12 ke lokasi sementara dan tambahkan `android/`, `pubspec.yaml`, `pubspec.lock`, dan `analysis_options.yaml` dari `app/`. Jalankan perintah di atas dari folder sementara.

## Hasil mesin

```
flutter test
00:14 +28: All tests passed!

flutter test integration_test/app_test.dart -d emulator-5554
00:07 +2: All tests passed!

flutter analyze
No issues found!
```

Coverage: 52,7% baris (302/573). Fokus pada perilaku, bukan angka.

## Checklist Week 12

- [x] Unit test validasi judul, nilai batas, pencarian, dan kegagalan sumber data.
- [x] Fake repository menguji respons sukses dan error tanpa jaringan.
- [x] Widget test mencakup tampilan awal, judul kosong, dan penyimpanan judul valid.
- [x] Dua tes integrasi lulus di Pixel 6a, mencakup simpan judul valid dan penolakan judul kosong.
- [x] Format bersih, analisis tanpa temuan, dan 28 tes unit/widget lulus.
- [x] Refleksi dan temuan terbuka didokumentasikan di [laporan pengujian](docs/testing-report.md).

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
