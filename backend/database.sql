CREATE DATABASE IF NOT EXISTS praktikum_mobile
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE praktikum_mobile;

CREATE TABLE IF NOT EXISTS barang (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  kode VARCHAR(30) NOT NULL UNIQUE,
  nama VARCHAR(120) NOT NULL,
  stok INT NOT NULL DEFAULT 0,
  CONSTRAINT chk_stok_nonnegatif CHECK (stok >= 0)
) ENGINE=InnoDB;

INSERT INTO barang (kode, nama, stok)
VALUES ('B001', 'Laptop', 5), ('B002', 'Mouse', 10)
ON DUPLICATE KEY UPDATE kode = VALUES(kode);

CREATE TABLE IF NOT EXISTS mahasiswa (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  nim VARCHAR(30) NOT NULL UNIQUE,
  nama VARCHAR(120) NOT NULL,
  prodi VARCHAR(80) NOT NULL,
  angkatan INT UNSIGNED NOT NULL,
  email VARCHAR(120) NOT NULL UNIQUE,
  CONSTRAINT chk_angkatan_valid CHECK (angkatan >= 2000 AND angkatan <= 2100)
) ENGINE=InnoDB;

INSERT INTO mahasiswa (nim, nama, prodi, angkatan, email)
VALUES
  ('240111014', 'Tegar Rifa''i', 'Teknik Informatika', 2024, 'tegar@uhb.ac.id'),
  ('240111019', 'Hanan Bayu Anggoro', 'Teknik Informatika', 2024, 'hanan@uhb.ac.id')
ON DUPLICATE KEY UPDATE nim = VALUES(nim);
