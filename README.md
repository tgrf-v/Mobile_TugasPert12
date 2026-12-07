# Mobile_TugasPert12 — Sistem Inventaris Laboratorium & Data Mahasiswa (REST API PHP + MySQL & Flutter)

Repositori tugas Pertemuan 12 mata kuliah **Pemrograman Mobile** yang dibangun bertahap dari backend REST API menggunakan PHP Native + PDO MySQL hingga integrasi aplikasi Flutter Web/Mobile dengan dua menu utama: **Inventaris Barang** dan **Data Mahasiswa**.

---

## 1. Deskripsi Sistem

Sistem ini menerapkan arsitektur **3-tier client–server–database**:

1. **Client (Flutter Web / Mobile)**
   Menangani interaksi pengguna, validasi form lokal, pencarian data di sisi klien, pemisahan state tampilan (*loading*, *empty*, dan *network/server error*), serta komunikasi HTTP/JSON ke backend.
2. **Backend (PHP Native + PDO)**
   Menyediakan endpoint RESTful (`barang.php` dan `mahasiswa.php`), menerapkan kebijakan CORS untuk pengembangan lokal (`localhost`/`127.0.0.1` port `3000` & `3001`), memvalidasi payload JSON, serta memetakan hasil operasi ke HTTP status code standar (`200`, `201`, `204`, `400`, `404`, `405`, `409`, `422`, `500`).
3. **Database (MySQL / MariaDB)**
   Menyimpan data persisten dalam database `praktikum_mobile` dengan constraint integritas di level skema (`PRIMARY KEY`, `UNIQUE`, dan `CHECK`).

```
+----------------------------------+
|   Flutter Web / Mobile App       |
|   - Menu 1: Inventaris Barang    |
|   - Menu 2: Data Mahasiswa       |
+----------------+-----------------+
                 | HTTP + JSON (CORS)
                 v
+----------------------------------+
|   PHP REST API (127.0.0.1:8000)  |
|   - barang.php                   |
|   - mahasiswa.php                |
|   - http.php & config.php (PDO)  |
+----------------+-----------------+
                 | Prepared Statements
                 v
+----------------------------------+
|   MySQL (praktikum_mobile)       |
|   - Tabel: barang                |
|   - Tabel: mahasiswa             |
+----------------------------------+
```

---

## 2. Struktur Direktori

```text
Mobile_TugasPert12/
├── .gitignore
├── README.md
├── docs/
│   └── images/
│       ├── 01-menu-inventaris-barang.png
│       ├── 02-form-barang.png
│       ├── 03-dialog-hapus-barang.png
│       ├── 04-menu-data-mahasiswa.png
│       └── 05-form-mahasiswa.png
├── backend/
│   ├── config.php        # Koneksi PDO MySQL (env DB_HOST, DB_PORT, DB_NAME, DB_USER, DB_PASS)
│   ├── database.sql      # DDL & seed awal tabel barang dan mahasiswa
│   ├── http.php          # Helper bersama: CORS, header JSON, jawab(), bodyJson(), parseIdParam()
│   ├── barang.php        # Endpoint REST API CRUD resource barang
│   └── mahasiswa.php     # Endpoint REST API CRUD resource mahasiswa
└── flutter/
    ├── pubspec.yaml
    ├── lib/
    │   ├── main.dart                         # Entry point & tema Surface-First (InventarisApp)
    │   ├── models/
    │   │   ├── barang.dart                   # Model Barang + fromJson / toJson
    │   │   └── mahasiswa.dart                # Model Mahasiswa + fromJson / toJson
    │   ├── services/
    │   │   ├── api_client.dart               # Generic HTTP client + ApiException + timeout 10s
    │   │   ├── barang_api.dart               # Layanan CRUD BarangApi
    │   │   └── mahasiswa_api.dart            # Layanan CRUD MahasiswaApi
    │   ├── pages/
    │   │   ├── home_page.dart                # Navigasi 2 menu (IndexedStack + NavigationBar)
    │   │   ├── barang_page.dart              # Daftar, cari, tambah stok, edit, hapus barang
    │   │   ├── barang_form_page.dart         # Form tambah/edit barang + proteksi double-submit
    │   │   ├── mahasiswa_page.dart           # Daftar, cari, naikkan angkatan, edit, hapus mahasiswa
    │   │   └── mahasiswa_form_page.dart      # Form tambah/edit mahasiswa + validasi NIM/email/angkatan
    │   └── widgets/
    │       ├── confirm_delete_dialog.dart    # Dialog konfirmasi hapus reusable
    │       ├── data_state_view.dart          # Komponen state error / kosong / loading reusable
    │       └── search_field.dart             # Komponen kolom pencarian reusable
    └── test/
        └── widget_test.dart                  # Widget test perpindahan 2 menu & MockClient JSON
```

---

## 3. Skema Database (`praktikum_mobile`)

Didefinisikan di [backend/database.sql](backend/database.sql):

### Tabel `barang`

| Kolom | Tipe Data | Constraint | Keterangan |
|---|---|---|---|
| `id` | `INT UNSIGNED` | `PRIMARY KEY`, `AUTO_INCREMENT` | ID unik barang |
| `kode` | `VARCHAR(30)` | `NOT NULL`, `UNIQUE` | Kode barang (otomatis uppercase di API) |
| `nama` | `VARCHAR(120)` | `NOT NULL` | Nama barang |
| `stok` | `INT` | `NOT NULL DEFAULT 0`, `CHECK (stok >= 0)` | Jumlah stok non-negatif |

### Tabel `mahasiswa`

| Kolom | Tipe Data | Constraint | Keterangan |
|---|---|---|---|
| `id` | `INT UNSIGNED` | `PRIMARY KEY`, `AUTO_INCREMENT` | ID unik mahasiswa |
| `nim` | `VARCHAR(30)` | `NOT NULL`, `UNIQUE` | Nomor Induk Mahasiswa (otomatis uppercase di API) |
| `nama` | `VARCHAR(120)` | `NOT NULL` | Nama lengkap mahasiswa |
| `prodi` | `VARCHAR(80)` | `NOT NULL` | Program studi |
| `angkatan` | `INT UNSIGNED` | `NOT NULL`, `CHECK (angkatan >= 2000 AND angkatan <= 2100)` | Tahun angkatan |
| `email` | `VARCHAR(120)` | `NOT NULL`, `UNIQUE` | Alamat email mahasiswa (otomatis lowercase di API) |

---

## 4. Spesifikasi Endpoint REST API

Base URL lokal: `http://127.0.0.1:8000`

### A. Resource Barang (`barang.php`)

| Method | Endpoint | Fungsi | Body JSON | Status Sukses |
|---|---|---|---|---|
| `GET` | `/barang.php` | Ambil semua barang (`ORDER BY id DESC`) | — | `200 OK` (JSON Array) |
| `GET` | `/barang.php?id={id}` | Ambil detail satu barang | — | `200 OK` (JSON Object) |
| `POST` | `/barang.php` | Tambah barang baru | `{"kode","nama","stok"}` | `201 Created` |
| `PUT` | `/barang.php?id={id}` | Perbarui seluruh atribut barang | `{"kode","nama","stok"}` | `200 OK` |
| `PATCH` | `/barang.php?id={id}` | Perbarui sebagian atribut (mis. `stok`) | `{"stok": ...}` | `200 OK` |
| `DELETE` | `/barang.php?id={id}` | Hapus barang berdasarkan ID | — | `204 No Content` |

### B. Resource Mahasiswa (`mahasiswa.php`)

| Method | Endpoint | Fungsi | Body JSON | Status Sukses |
|---|---|---|---|---|
| `GET` | `/mahasiswa.php` | Ambil semua mahasiswa (`ORDER BY id DESC`) | — | `200 OK` (JSON Array) |
| `GET` | `/mahasiswa.php?id={id}` | Ambil detail satu mahasiswa | — | `200 OK` (JSON Object) |
| `POST` | `/mahasiswa.php` | Tambah data mahasiswa baru | `{"nim","nama","prodi","angkatan","email"}` | `201 Created` |
| `PUT` | `/mahasiswa.php?id={id}` | Perbarui seluruh data mahasiswa | `{"nim","nama","prodi","angkatan","email"}` | `200 OK` |
| `PATCH` | `/mahasiswa.php?id={id}` | Perbarui sebagian atribut (mis. `angkatan`) | `{"angkatan": ...}` | `200 OK` |
| `DELETE` | `/mahasiswa.php?id={id}` | Hapus mahasiswa berdasarkan ID | — | `204 No Content` |

### Penanganan Status Error HTTP

- `400 Bad Request`: Parameter `id` bukan bilangan bulat positif, JSON rusak, atau body bukan objek JSON.
- `404 Not Found`: Data barang atau mahasiswa dengan `id` tersebut tidak ditemukan.
- `405 Method Not Allowed`: Metode HTTP di luar `GET`, `POST`, `PUT`, `PATCH`, `DELETE`, `OPTIONS`.
- `409 Conflict`: Duplikasi data unik (`kode` barang, atau `nim` / `email` mahasiswa sudah terdaftar).
- `422 Unprocessable Entity`: Atribut wajib kosong, atribut tidak dikenal, `stok < 0`, `angkatan` di luar rentang `2000–2100`, atau format email tidak valid.
- `500 Internal Server Error`: Gangguan koneksi atau query pada database MySQL.

---

## 5. Fitur Utama Aplikasi Flutter

- **Navigasi 2 Menu (`HomePage`)**: Menggunakan `NavigationBar` dan `IndexedStack` agar perpindahan antara **Inventaris Barang** dan **Data Mahasiswa** tetap mempertahankan state halaman.
- **CRUD Lengkap per Menu**:
  - **Inventaris Barang**: Lihat daftar, pencarian lokal (kode/nama), tambah barang (`POST`), edit lengkap (`PUT`), tambah stok cepat `+1` (`PATCH`), dan hapus dengan dialog konfirmasi (`DELETE`).
  - **Data Mahasiswa**: Lihat daftar (NIM, nama, prodi, angkatan, email), pencarian lokal (NIM/nama/prodi/email), tambah mahasiswa (`POST`), edit lengkap (`PUT`), naikkan angkatan cepat `+1` (`PATCH`), dan hapus dengan dialog konfirmasi (`DELETE`).
- **Tampilan *Surface-First***: Memisahkan komponen dari latar kanvas menggunakan kontras permukaan kartu putih bersih tanpa border default berlebih.
- **Keandalan Klien**: Timeout request 10 detik, penanganan respons kosong `204 No Content` tanpa memaksa `jsonDecode`, pesan error informatif (termasuk konflik duplikat `409`), proteksi tombol *Simpan* dari klik ganda, serta pemisahan tampilan data kosong vs gagal koneksi server.

---

## 6. Tampilan Aplikasi (Mobile View `390×844`)

| Menu 1: Inventaris Barang | Form Tambah / Edit Barang | Dialog Konfirmasi Hapus |
| :---: | :---: | :---: |
| ![Menu Inventaris Barang](docs/images/01-menu-inventaris-barang.png) | ![Form Tambah Barang](docs/images/02-form-barang.png) | ![Dialog Konfirmasi Hapus](docs/images/03-dialog-hapus-barang.png) |

| Menu 2: Data Mahasiswa | Form Tambah / Edit Mahasiswa |
| :---: | :---: |
| ![Menu Data Mahasiswa](docs/images/04-menu-data-mahasiswa.png) | ![Form Tambah Mahasiswa](docs/images/05-form-mahasiswa.png) |

---

## 7. Menjalankan dan Menguji Secara Lokal

### Prasyarat
- PHP 7.4+ (kompatibel dengan PHP 7.4 dan 8.x) dengan ekstensi `pdo_mysql` aktif.
- MySQL / MariaDB (mis. Laragon atau XAMPP).
- Flutter SDK.

### Langkah Menjalankan
1. **Impor Database**
   Jalankan `backend/database.sql` di MySQL / phpMyAdmin untuk membuat database `praktikum_mobile`, tabel `barang`, dan tabel `mahasiswa`.
2. **Jalankan Backend PHP**
   ```bash
   cd backend
   php -S 127.0.0.1:8000
   ```
3. **Jalankan Frontend Flutter Web**
   ```bash
   cd flutter
   flutter pub get
   flutter run -d chrome --web-port=3001
   ```
4. **Pengujian Otomatis & Analisis Statis**
   ```bash
   cd flutter
   flutter analyze
   flutter test
   ```
