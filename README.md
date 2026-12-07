# Mobile_TugasPert12 — REST API PHP Native & MySQL + Flutter Web

Repositori praktikum Pertemuan 12 Pemrograman Mobile (UHB):
- `backend/`: REST API PHP Native (8.1+) + PDO MySQL (`barang.php` & `mahasiswa.php`) beserta `database.sql` dan `config.php`.
- `flutter/`: Aplikasi Flutter Web terintegrasi dengan API `barang` dan `mahasiswa` (2 menu utama: Inventaris Barang & Data Mahasiswa).

## Menjalankan Lokal
1. Impor `backend/database.sql` ke MySQL.
2. Jalankan backend PHP 8.1+ dari folder `backend/`:
   ```bash
   php -S 127.0.0.1:8000
   ```
3. Jalankan Flutter Web dari folder `flutter/`:
   ```bash
   flutter pub get
   flutter run -d chrome --web-port=3001
   ```
