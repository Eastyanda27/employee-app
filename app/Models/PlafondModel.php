<?php

declare(strict_types=1);

namespace App\Models;

use App\Core\Model;

class PlafondModel extends Model
{
    public function getAll(?string $search): array
    {
        return $this->query('EXEC dbo.usp_TblPlafond_GetList @Search = ?', [$search]);
    }

    public function getById(string $id): ?array
    {
        return $this->queryOne('EXEC dbo.usp_TblPlafond_GetList @PlafondID = ?', [$id]);
    }

    public function insert(array $data): void
    {
        $this->query(
            'EXEC dbo.usp_TblPlafond_Insert @PlafondID = ?, @Amount = ?, @PlafondDescription = ?',
            [$data['PlafondID'], $data['Amount'], $data['PlafondDescription']]
        );
    }

    public function update(array $data): void
    {
        $this->query(
            'EXEC dbo.usp_TblPlafond_Update @PlafondID = ?, @Amount = ?, @PlafondDescription = ?',
            [$data['PlafondID'], $data['Amount'], $data['PlafondDescription']]
        );
    }

    public function delete(string $id): void
    {
        $this->query('EXEC dbo.usp_TblPlafond_Delete @PlafondID = ?', [$id]);
    }
}
