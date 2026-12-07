<?php
declare(strict_types=1);
require_once __DIR__ . '/config.php';
require_once __DIR__ . '/http.php';

initCorsJsonHeaders();

function validasiBarang(array $data, bool $lengkap): array {
    $izin = ['kode', 'nama', 'stok'];
    foreach (array_keys($data) as $key) {
        if (!in_array($key, $izin, true)) jawab(422, ['error' => 'Atribut tidak dikenal: ' . $key]);
    }
    if ($lengkap) {
        foreach ($izin as $key) {
            if (!array_key_exists($key, $data)) jawab(422, ['error' => "Atribut {$key} wajib diisi"]);
        }
    }
    if (!$lengkap && !$data) jawab(422, ['error' => 'Isi setidaknya satu atribut']);
    if (array_key_exists('kode', $data)) {
        $data['kode'] = sanitizeRequiredText($data, 'kode', 30, true);
    }
    if (array_key_exists('nama', $data)) {
        $data['nama'] = sanitizeRequiredText($data, 'nama', 120);
    }
    if (array_key_exists('stok', $data) && (!is_int($data['stok']) || $data['stok'] < 0)) {
        jawab(422, ['error' => 'stok harus bilangan bulat >= 0']);
    }
    return $data;
}

$method = $_SERVER['REQUEST_METHOD'];
$id = parseIdParam();

try {
    $pdo = database();
    if ($method === 'GET') {
        if ($id === null) {
            $rows = $pdo->query('SELECT id, kode, nama, stok FROM barang ORDER BY id DESC')->fetchAll();
            jawab(200, $rows);
        }
        $stmt = $pdo->prepare('SELECT id, kode, nama, stok FROM barang WHERE id = ?');
        $stmt->execute([$id]);
        $row = $stmt->fetch();
        if (!$row) jawab(404, ['error' => 'Barang tidak ditemukan']);
        jawab(200, $row);
    }
    if ($method === 'POST') {
        if ($id !== null) jawab(400, ['error' => 'POST tidak menggunakan id']);
        $d = validasiBarang(bodyJson(), true);
        $stmt = $pdo->prepare('INSERT INTO barang (kode, nama, stok) VALUES (?, ?, ?)');
        $stmt->execute([$d['kode'], $d['nama'], $d['stok']]);
        jawab(201, array_merge(['id' => (int)$pdo->lastInsertId()], $d));
    }
    if ($method === 'PUT') {
        if ($id === null) jawab(400, ['error' => 'PUT membutuhkan id']);
        $d = validasiBarang(bodyJson(), true);
        $stmt = $pdo->prepare('UPDATE barang SET kode=?, nama=?, stok=? WHERE id=?');
        $stmt->execute([$d['kode'], $d['nama'], $d['stok'], $id]);
        $check = $pdo->prepare('SELECT id, kode, nama, stok FROM barang WHERE id=?');
        $check->execute([$id]);
        $row = $check->fetch();
        if (!$row) jawab(404, ['error' => 'Barang tidak ditemukan']);
        jawab(200, $row);
    }
    if ($method === 'PATCH') {
        if ($id === null) jawab(400, ['error' => 'PATCH membutuhkan id']);
        $d = validasiBarang(bodyJson(), false);
        // Nama kolom hanya berasal dari daftar izin validasi.
        $set = implode(', ', array_map(fn($k) => "{$k} = ?", array_keys($d)));
        $stmt = $pdo->prepare("UPDATE barang SET {$set} WHERE id = ?");
        $params = array_values($d);
        $params[] = $id;
        $stmt->execute($params);
        $check = $pdo->prepare('SELECT id, kode, nama, stok FROM barang WHERE id=?');
        $check->execute([$id]);
        $row = $check->fetch();
        if (!$row) jawab(404, ['error' => 'Barang tidak ditemukan']);
        jawab(200, $row);
    }
    if ($method === 'DELETE') {
        if ($id === null) jawab(400, ['error' => 'DELETE membutuhkan id']);
        $stmt = $pdo->prepare('DELETE FROM barang WHERE id=?');
        $stmt->execute([$id]);
        if ($stmt->rowCount() === 0) jawab(404, ['error' => 'Barang tidak ditemukan']);
        jawab(204);
    }
    jawab(405, ['error' => 'Method tidak didukung']);
} catch (PDOException $e) {
    if (($e->errorInfo[1] ?? null) === 1062) {
        jawab(409, ['error' => 'Kode barang sudah digunakan']);
    }
    error_log($e->getMessage());
    jawab(500, ['error' => 'Gangguan database pada server']);
}
