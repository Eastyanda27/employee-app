<?php

declare(strict_types=1);

namespace App\Core;

use PDO;

/**
 * Koneksi tunggal (lazy) ke SQL Server lewat pdo_sqlsrv + ODBC Driver 17.
 * Kredensial dibaca dari .env.
 */
final class Database
{
    private static ?PDO $pdo = null;

    public static function connection(): PDO
    {
        if (self::$pdo !== null) {
            return self::$pdo;
        }

        $host   = Env::get('DB_HOST', 'localhost');
        $port   = Env::get('DB_PORT', '');
        $server = $port !== '' ? "{$host},{$port}" : $host;

        $dsn = sprintf(
            'sqlsrv:Server=%s;Database=%s;Driver={%s};TrustServerCertificate=%d',
            $server,
            Env::get('DB_DATABASE', 'DB_TestDeveloper'),
            Env::get('DB_ODBC_DRIVER', 'ODBC Driver 17 for SQL Server'),
            Env::bool('DB_TRUST_SERVER_CERTIFICATE', true) ? 1 : 0
        );

        self::$pdo = new PDO($dsn, Env::get('DB_USERNAME'), Env::get('DB_PASSWORD'), [
            PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        ]);

        return self::$pdo;
    }
}
