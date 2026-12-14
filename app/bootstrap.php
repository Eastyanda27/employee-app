<?php

declare(strict_types=1);

use App\Core\Env;
use App\Core\Response;

define('BASE_PATH', dirname(__DIR__));

// Autoloader PSR-4 sederhana: App\Core\Router -> app/Core/Router.php
spl_autoload_register(static function (string $class): void {
    $prefix = 'App\\';
    if (!str_starts_with($class, $prefix)) {
        return;
    }

    $file = BASE_PATH . '/app/' . str_replace('\\', '/', substr($class, strlen($prefix))) . '.php';
    if (is_file($file)) {
        require $file;
    }
});

Env::load(BASE_PATH . '/.env');

date_default_timezone_set('Asia/Jakarta');
error_reporting(E_ALL);
ini_set('display_errors', Env::bool('APP_DEBUG') ? '1' : '0');

// Error tak tertangani: API selalu menjawab JSON, detail hanya saat APP_DEBUG=true
set_exception_handler(static function (Throwable $e): void {
    error_log((string) $e);

    $path = (string) parse_url($_SERVER['REQUEST_URI'] ?? '/', PHP_URL_PATH);
    if (str_starts_with($path, '/api/')) {
        Response::error(
            'Terjadi kesalahan pada server.',
            500,
            Env::bool('APP_DEBUG') ? ['exception' => $e->getMessage()] : null
        );
    }

    http_response_code(500);
    echo 'Terjadi kesalahan pada server.';
});
