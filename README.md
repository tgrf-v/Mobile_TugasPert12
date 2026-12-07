# Mobile_TugasPert12 — REST API PHP Native & MySQL + Flutter Web

Repositori praktikum Pertemuan 12 Pemrograman Mobile (UHB) yang dikerjakan bertahap per commit:
- `backend/`: REST API PHP Native (**PHP 8.1+**) + PDO MySQL:
  - `database.sql`: Skema database `praktikum_mobile` dengan tabel `barang` (`id`, `kode`, `nama`, `stok`) dan tabel `mahasiswa` (`id`, `nim`, `nama`, `prodi`, `angkatan`, `email`).
  - `config.php`: Koneksi PDO MySQL berbasis environment variables.
  - `http.php`: Helper bersama CORS (`localhost:3000/3001`, `127.0.0.1:3000/3001`), JSON response, parsing body, dan validasi input.
  - `barang.php`: Endpoint CRUD lengkap (`GET`, `POST`, `PUT`, `PATCH`, `DELETE`) untuk data barang.
  - `mahasiswa.php`: Endpoint CRUD lengkap (`GET`, `POST`, `PUT`, `PATCH`, `DELETE`) untuk data mahasiswa.
- `flutter/`: Aplikasi Flutter Web terintegrasi dengan 2 menu utama (`Inventaris Barang` & `Data Mahasiswa`), pencarian lokal, proteksi double-submit, dan pemisahan state loading/empty/error.

## Menjalankan Lokal
1. Impor `backend/database.sql` ke MySQL/MariaDB.
2. Pastikan **PHP 8.1+** dengan ekstensi `pdo_mysql` aktif, lalu jalankan dari folder `backend/`:
   ```bash
   php -S 127.0.0.1:8000
   ```
3. Jalankan Flutter Web dari folder `flutter/`:
   ```bash
   flutter pub get
   flutter run -d chrome --web-port=3001
   ```
