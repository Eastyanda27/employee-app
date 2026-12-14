<?php

declare(strict_types=1);

namespace App\Models;

use App\Core\Model;

class OfficeModel extends Model
{
    public function getAll(?string $search): array
    {
        return $this->query('EXEC dbo.usp_TblOffice_GetList @Search = ?', [$search]);
    }

    public function getById(string $id): ?array
    {
        return $this->queryOne('EXEC dbo.usp_TblOffice_GetList @OfficeID = ?', [$id]);
    }

    public function insert(array $data): void
    {
        $this->query(
            'EXEC dbo.usp_TblOffice_Insert @OfficeID = ?, @OfficeDescription = ?',
            [$data['OfficeID'], $data['OfficeDescription']]
        );
    }

    public function update(array $data): void
    {
        $this->query(
            'EXEC dbo.usp_TblOffice_Update @OfficeID = ?, @OfficeDescription = ?',
            [$data['OfficeID'], $data['OfficeDescription']]
        );
    }

    public function delete(string $id): void
    {
        $this->query('EXEC dbo.usp_TblOffice_Delete @OfficeID = ?', [$id]);
    }
}
