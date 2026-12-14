<?php

declare(strict_types=1);

namespace App\Models;

use App\Core\Model;

class MaritalStatusModel extends Model
{
    public function getAll(?string $search): array
    {
        return $this->query('EXEC dbo.usp_TblMaritalStatus_GetList @Search = ?', [$search]);
    }

    public function getById(string $id): ?array
    {
        return $this->queryOne('EXEC dbo.usp_TblMaritalStatus_GetList @MaritalStatusID = ?', [$id]);
    }

    public function insert(array $data): void
    {
        $this->query(
            'EXEC dbo.usp_TblMaritalStatus_Insert @MaritalStatusID = ?, @MaritalStatusDescription = ?',
            [$data['MaritalStatusID'], $data['MaritalStatusDescription']]
        );
    }

    public function update(array $data): void
    {
        $this->query(
            'EXEC dbo.usp_TblMaritalStatus_Update @MaritalStatusID = ?, @MaritalStatusDescription = ?',
            [$data['MaritalStatusID'], $data['MaritalStatusDescription']]
        );
    }

    public function delete(string $id): void
    {
        $this->query('EXEC dbo.usp_TblMaritalStatus_Delete @MaritalStatusID = ?', [$id]);
    }
}
