<?php

declare(strict_types=1);

namespace App\Models;

use App\Core\Model;

class BranchModel extends Model
{
    public function getAll(?string $search): array
    {
        return $this->query('EXEC dbo.usp_Branch_GetList @Search = ?', [$search]);
    }

    public function getById(string $id): ?array
    {
        return $this->queryOne('EXEC dbo.usp_Branch_GetList @BranchID = ?', [$id]);
    }

    public function insert(array $data): void
    {
        $this->query(
            'EXEC dbo.usp_Branch_Insert @BranchID = ?, @BranchFullName = ?, @BranchAddress = ?',
            [$data['BranchID'], $data['BranchFullName'], $data['BranchAddress'] ?? null]
        );
    }

    public function update(array $data): void
    {
        $this->query(
            'EXEC dbo.usp_Branch_Update @BranchID = ?, @BranchFullName = ?, @BranchAddress = ?',
            [$data['BranchID'], $data['BranchFullName'], $data['BranchAddress'] ?? null]
        );
    }

    public function delete(string $id): void
    {
        $this->query('EXEC dbo.usp_Branch_Delete @BranchID = ?', [$id]);
    }

    public function laporanPlafond(): array
    {
        return $this->query('EXEC dbo.usp_Laporan_PlafondPerCabang');
    }
}
