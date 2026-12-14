<?php

declare(strict_types=1);

namespace App\Models;

use App\Core\Model;

class GenderTypeModel extends Model
{
    public function getAll(?string $search): array
    {
        return $this->query('EXEC dbo.usp_TblGenderType_GetList @Search = ?', [$search]);
    }

    public function getById(string $id): ?array
    {
        return $this->queryOne('EXEC dbo.usp_TblGenderType_GetList @GenderTypeID = ?', [$id]);
    }

    public function insert(array $data): void
    {
        $this->query(
            'EXEC dbo.usp_TblGenderType_Insert @GenderTypeID = ?, @GenderTypeDescription = ?',
            [$data['GenderTypeID'], $data['GenderTypeDescription']]
        );
    }

    public function update(array $data): void
    {
        $this->query(
            'EXEC dbo.usp_TblGenderType_Update @GenderTypeID = ?, @GenderTypeDescription = ?',
            [$data['GenderTypeID'], $data['GenderTypeDescription']]
        );
    }

    public function delete(string $id): void
    {
        $this->query('EXEC dbo.usp_TblGenderType_Delete @GenderTypeID = ?', [$id]);
    }
}
