# Risk Register

| ID | Risiko Sisa | Kategori | Keputusan | Justifikasi |
|----|-------------|----------|-----------|-------------|
| RSK-001 | Unit test memakai `FakeTokenStore`, belum menguji Keystore/Keychain fisik | M9 | Diterima sementara | Lingkungan CI/emulator tanpa hardware Keystore; verifikasi fisik dijadwalkan saat QA perangkat |
| RSK-002 | Certificate pinning belum diaktifkan pada build dev | M5 | Diterima di dev | Memudahkan debugging lokal; wajib aktif pada build release produksi dengan rotasi pin cadangan |
