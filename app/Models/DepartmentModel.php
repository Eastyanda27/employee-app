<?php

declare(strict_types=1);

namespace App\Models;

use App\Core\Model;

class DepartmentModel extends Model
{
    public function getAll(?string $search): array
    {
        return $this->query('EXEC dbo.usp_Departments_GetList @Search = ?', [$search]);
    }

    public function getById(string $id): ?array
    {
        return $this->queryOne('EXEC dbo.usp_Departments_GetList @dept_id = ?', [$id]);
    }

    public function getTree(): array
    {
        return $this->query('EXEC dbo.usp_Departments_GetTree');
    }

    public function insert(array $data): void
    {
        $this->query(
            'EXEC dbo.usp_Departments_Insert @dept_id = ?, @dept_parentid = ?, @dept_name = ?',
            [$data['dept_id'], $data['dept_parentid'] ?? null, $data['dept_name']]
        );
    }

    public function update(array $data): void
    {
        $this->query(
            'EXEC dbo.usp_Departments_Update @dept_id = ?, @dept_parentid = ?, @dept_name = ?',
            [$data['dept_id'], $data['dept_parentid'] ?? null, $data['dept_name']]
        );
    }

    public function delete(string $id): void
    {
        $this->query('EXEC dbo.usp_Departments_Delete @dept_id = ?', [$id]);
    }
}
