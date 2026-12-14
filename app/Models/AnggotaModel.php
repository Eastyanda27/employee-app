<?php

declare(strict_types=1);

namespace App\Models;

use App\Core\Model;

class AnggotaModel extends Model
{
    public function getAll(?string $search): array
    {
        return $this->query('EXEC dbo.usp_Anggota_GetList @Search = ?', [$search]);
    }

    public function getById(string $id): ?array
    {
        return $this->queryOne('EXEC dbo.usp_Anggota_GetList @AnggotaID = ?', [$id]);
    }

    public function insert(array $data): void
    {
        $this->query(
            'EXEC dbo.usp_Anggota_Insert @AnggotaID = ?, @BranchID = ?, @KaryawanID = ?, @Plafond = ?, @isValid = ?',
            [$data['AnggotaID'], $data['BranchID'], $data['KaryawanID'], $data['Plafond'], $this->bit($data['isValid'] ?? null)]
        );
    }

    public function update(array $data): void
    {
        $this->query(
            'EXEC dbo.usp_Anggota_Update @AnggotaID = ?, @BranchID = ?, @KaryawanID = ?, @Plafond = ?, @isValid = ?',
            [$data['AnggotaID'], $data['BranchID'], $data['KaryawanID'], $data['Plafond'], $this->bit($data['isValid'] ?? null)]
        );
    }

    // soft delete (void = 1)
    public function delete(string $id): void
    {
        $this->query('EXEC dbo.usp_Anggota_Delete @AnggotaID = ?', [$id]);
    }
}
