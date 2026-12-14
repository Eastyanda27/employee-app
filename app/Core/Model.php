<?php

declare(strict_types=1);

namespace App\Core;

use PDO;

/**
 * Base model. Semua akses data lewat stored procedure dengan parameter
 * terikat, contoh:
 *   $this->query('EXEC dbo.usp_TblPosition_GetList @ID = ?, @Search = ?', [$id, $search]);
 */
abstract class Model
{
    protected PDO $db;

    public function __construct()
    {
        $this->db = Database::connection();
    }

    /**
     * Jalankan SQL dan kembalikan baris dari result set pertama (kalau ada).
     *
     * @param list<mixed> $params
     * @return list<array<string, mixed>>
     */
    protected function query(string $sql, array $params = []): array
    {
        $stmt = $this->db->prepare($sql);
        $stmt->execute($params);

        $rows = [];
        do {
            if ($stmt->columnCount() > 0) {
                $rows = $stmt->fetchAll();
                break;
            }
        } while ($stmt->nextRowset());

        $stmt->closeCursor();

        return $rows;
    }

    /**
     * @param list<mixed> $params
     * @return array<string, mixed>|null
     */
    protected function queryOne(string $sql, array $params = []): ?array
    {
        return $this->query($sql, $params)[0] ?? null;
    }

    /** Nilai checkbox/boolean dari form atau JSON jadi 0/1 untuk kolom bit. */
    protected function bit(mixed $value, int $default = 0): int
    {
        if ($value === null) {
            return $default;
        }

        return filter_var($value, FILTER_VALIDATE_BOOLEAN) ? 1 : 0;
    }
}
