<?php

declare(strict_types=1);

namespace App\Models;

use App\Core\Model;

class PositionModel extends Model
{
    public function getAll(?string $search): array
    {
        return $this->query('EXEC dbo.usp_TblPosition_GetList @Search = ?', [$search]);
    }

    public function getById(string $id): ?array
    {
        return $this->queryOne('EXEC dbo.usp_TblPosition_GetList @PositionID = ?', [$id]);
    }

    public function insert(array $data): void
    {
        $this->query(
            'EXEC dbo.usp_TblPosition_Insert @PositionID = ?, @PositionDescription = ?',
            [$data['PositionID'], $data['PositionDescription']]
        );
    }

    public function update(array $data): void
    {
        $this->query(
            'EXEC dbo.usp_TblPosition_Update @PositionID = ?, @PositionDescription = ?',
            [$data['PositionID'], $data['PositionDescription']]
        );
    }

    public function delete(string $id): void
    {
        $this->query('EXEC dbo.usp_TblPosition_Delete @PositionID = ?', [$id]);
    }
}
