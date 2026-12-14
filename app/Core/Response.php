<?php

declare(strict_types=1);

namespace App\Core;

/**
 * Semua endpoint API mengembalikan format:
 * { "status": true|false, "message": "...", "data": ... }
 */
final class Response
{
    public static function json(bool $status, string $message, mixed $data = null, int $httpCode = 200): never
    {
        http_response_code($httpCode);
        header('Content-Type: application/json; charset=utf-8');
        header('X-Content-Type-Options: nosniff');

        echo json_encode(
            ['status' => $status, 'message' => $message, 'data' => $data],
            JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES | JSON_INVALID_UTF8_SUBSTITUTE
        );
        exit;
    }

    public static function success(mixed $data = null, string $message = 'OK', int $httpCode = 200): never
    {
        self::json(true, $message, $data, $httpCode);
    }

    public static function error(string $message, int $httpCode = 400, mixed $data = null): never
    {
        self::json(false, $message, $data, $httpCode);
    }
}
