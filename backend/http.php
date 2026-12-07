<?php
declare(strict_types=1);

function initCorsJsonHeaders(): void {
    $origin = $_SERVER['HTTP_ORIGIN'] ?? '';
    $allowedOrigins = [
        'http://localhost:3000',
        'http://127.0.0.1:3000',
        'http://localhost:3001',
        'http://127.0.0.1:3001',
    ];
    if (in_array($origin, $allowedOrigins, true)) {
        header('Access-Control-Allow-Origin: ' . $origin);
        header('Vary: Origin');
    }
    header('Access-Control-Allow-Methods: GET, POST, PUT, PATCH, DELETE, OPTIONS');
    header('Access-Control-Allow-Headers: Content-Type');
    header('Content-Type: application/json; charset=utf-8');
    if (($_SERVER['REQUEST_METHOD'] ?? '') === 'OPTIONS') {
        http_response_code(204);
        exit;
    }
}

function jawab(int $status, $data = null): void {
    http_response_code($status);
    if ($status !== 204) {
        echo json_encode($data, JSON_UNESCAPED_UNICODE);
    }
    exit;
}

function isListArray(array $arr): bool {
    if ($arr === []) {
        return true;
    }
    return array_keys($arr) === range(0, count($arr) - 1);
}

function bodyJson(): array {
    $raw = file_get_contents('php://input');
    try {
        $data = json_decode($raw, true, 512, JSON_THROW_ON_ERROR);
    } catch (JsonException $e) {
        jawab(400, ['error' => 'JSON tidak valid']);
    }
    if (!is_array($data) || isListArray($data)) {
        jawab(400, ['error' => 'Body harus berupa objek JSON']);
    }
    return $data;
}

function parseIdParam(): ?int {
    $idRaw = $_GET['id'] ?? null;
    if ($idRaw !== null && (!ctype_digit((string)$idRaw) || (int)$idRaw < 1)) {
        jawab(400, ['error' => 'id harus bilangan bulat positif']);
    }
    return $idRaw === null ? null : (int)$idRaw;
}

function sanitizeRequiredText(array $data, string $key, int $maxLength, bool $uppercase = false): string {
    if (!is_string($data[$key]) || trim($data[$key]) === '') {
        jawab(422, ['error' => "{$key} harus berupa teks yang tidak kosong"]);
    }
    $value = trim($data[$key]);
    if ($uppercase) {
        $value = strtoupper($value);
    }
    if (strlen($value) > $maxLength) {
        jawab(422, ['error' => "{$key} terlalu panjang"]);
    }
    return $value;
}
