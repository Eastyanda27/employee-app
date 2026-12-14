<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Core\Database;
use App\Core\Env;
use App\Core\Response;
use PDO;
use PDOException;

/**
 * Cek cepat apakah aplikasi bisa terhubung ke SQL Server.
 * Tidak menjalankan query: hanya membuka koneksi dan membaca atribut driver.
 */
final class HealthController
{
    public function index(): void
    {
        try {
            $pdo = Database::connection();

            Response::success([
                'php'            => PHP_VERSION,
                'database'       => Env::get('DB_DATABASE'),
                'server_version' => $pdo->getAttribute(PDO::ATTR_SERVER_VERSION),
                'odbc_driver'    => $pdo->getAttribute(PDO::ATTR_CLIENT_VERSION)['DriverDllName'] ?? null,
            ], 'Koneksi database OK');
        } catch (PDOException $e) {
            Response::error(
                'Tidak dapat terhubung ke database.',
                503,
                Env::bool('APP_DEBUG') ? ['exception' => $e->getMessage()] : null
            );
        }
    }
}
