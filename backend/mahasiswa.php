<?php
declare(strict_types=1);
require_once __DIR__ . '/config.php';
require_once __DIR__ . '/http.php';

initCorsJsonHeaders();

function validasiMahasiswa(array $data, bool $lengkap): array {
    $izin = ['nim', 'nama', 'prodi', 'angkatan', 'email'];
    foreach (array_keys($data) as $key) {
        if (!in_array($key, $izin, true)) {
            jawab(422, ['error' => 'Atribut tidak dikenal: ' . $key]);
        }
    }
    if ($lengkap) {
        foreach ($izin as $key) {
            if (!array_key_exists($key, $data)) {
                jawab(422, ['error' => "Atribut {$key} wajib diisi"]);
            }
        }
    }
    if (!$lengkap && !$data) {
        jawab(422, ['error' => 'Isi setidaknya satu atribut']);
    }
    if (array_key_exists('nim', $data)) {
        $data['nim'] = sanitizeRequiredText($data, 'nim', 30, true);
    }
    if (array_key_exists('nama', $data)) {
        $data['nama'] = sanitizeRequiredText($data, 'nama', 120);
    }
    if (array_key_exists('prodi', $data)) {
        $data['prodi'] = sanitizeRequiredText($data, 'prodi', 80);
    }
    if (array_key_exists('angkatan', $data)) {
        if (!is_int($data['angkatan']) || $data['angkatan'] < 2000 || $data['angkatan'] > 2100) {
            jawab(422, ['error' => 'angkatan harus bilangan bulat antara 2000 dan 2100']);
        }
    }
    if (array_key_exists('email', $data)) {
        $email = strtolower(sanitizeRequiredText($data, 'email', 120));
        if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
            jawab(422, ['error' => 'Format email tidak valid']);
        }
        $data['email'] = $email;
    }
    return $data;
}

$method = $_SERVER['REQUEST_METHOD'];
$id = parseIdParam();

try {
    $pdo = database();
    if ($method === 'GET') {
        if ($id === null) {
            $rows = $pdo->query(
                'SELECT id, nim, nama, prodi, angkatan, email FROM mahasiswa ORDER BY id DESC'
            )->fetchAll();
            jawab(200, $rows);
        }
        $stmt = $pdo->prepare(
            'SELECT id, nim, nama, prodi, angkatan, email FROM mahasiswa WHERE id = ?'
        );
        $stmt->execute([$id]);
        $row = $stmt->fetch();
        if (!$row) {
            jawab(404, ['error' => 'Mahasiswa tidak ditemukan']);
        }
        jawab(200, $row);
    }
    if ($method === 'POST') {
        if ($id !== null) {
            jawab(400, ['error' => 'POST tidak menggunakan id']);
        }
        $d = validasiMahasiswa(bodyJson(), true);
        $stmt = $pdo->prepare(
            'INSERT INTO mahasiswa (nim, nama, prodi, angkatan, email) VALUES (?, ?, ?, ?, ?)'
        );
        $stmt->execute([$d['nim'], $d['nama'], $d['prodi'], $d['angkatan'], $d['email']]);
        jawab(201, array_merge(['id' => (int)$pdo->lastInsertId()], $d));
    }
    if ($method === 'PUT') {
        if ($id === null) {
            jawab(400, ['error' => 'PUT membutuhkan id']);
        }
        $d = validasiMahasiswa(bodyJson(), true);
        $stmt = $pdo->prepare(
            'UPDATE mahasiswa SET nim=?, nama=?, prodi=?, angkatan=?, email=? WHERE id=?'
        );
        $stmt->execute([$d['nim'], $d['nama'], $d['prodi'], $d['angkatan'], $d['email'], $id]);
        $check = $pdo->prepare(
            'SELECT id, nim, nama, prodi, angkatan, email FROM mahasiswa WHERE id=?'
        );
        $check->execute([$id]);
        $row = $check->fetch();
        if (!$row) {
            jawab(404, ['error' => 'Mahasiswa tidak ditemukan']);
        }
        jawab(200, $row);
    }
    if ($method === 'PATCH') {
        if ($id === null) {
            jawab(400, ['error' => 'PATCH membutuhkan id']);
        }
        $d = validasiMahasiswa(bodyJson(), false);
        // Nama kolom hanya berasal dari daftar izin validasi.
        $set = implode(', ', array_map(fn($k) => "{$k} = ?", array_keys($d)));
        $stmt = $pdo->prepare("UPDATE mahasiswa SET {$set} WHERE id = ?");
        $params = array_values($d);
        $params[] = $id;
        $stmt->execute($params);
        $check = $pdo->prepare(
            'SELECT id, nim, nama, prodi, angkatan, email FROM mahasiswa WHERE id=?'
        );
        $check->execute([$id]);
        $row = $check->fetch();
        if (!$row) {
            jawab(404, ['error' => 'Mahasiswa tidak ditemukan']);
        }
        jawab(200, $row);
    }
    if ($method === 'DELETE') {
        if ($id === null) {
            jawab(400, ['error' => 'DELETE membutuhkan id']);
        }
        $stmt = $pdo->prepare('DELETE FROM mahasiswa WHERE id=?');
        $stmt->execute([$id]);
        if ($stmt->rowCount() === 0) {
            jawab(404, ['error' => 'Mahasiswa tidak ditemukan']);
        }
        jawab(204);
    }
    jawab(405, ['error' => 'Method tidak didukung']);
} catch (PDOException $e) {
    if (($e->errorInfo[1] ?? null) === 1062) {
        jawab(409, ['error' => 'NIM atau email mahasiswa sudah terdaftar']);
    }
    error_log($e->getMessage());
    jawab(500, ['error' => 'Gangguan database pada server']);
}
