<?php

declare(strict_types=1);

namespace App\Models;

use App\Core\Model;

class DetailKaryawanModel extends Model
{
    public function getAll(?string $search): array
    {
        return $this->query('EXEC dbo.usp_DetailKaryawan_GetList @Search = ?', [$search]);
    }

    public function getById(string $id): ?array
    {
        return $this->queryOne('EXEC dbo.usp_DetailKaryawan_GetList @KaryawanID = ?', [$id]);
    }

    public function insert(array $data): void
    {
        $this->query(
            'EXEC dbo.usp_DetailKaryawan_Insert @KaryawanID = ?, @FirstName = ?, @MiddleName = ?, @LastName = ?,
                @EmailAddress = ?, @Phone = ?, @BirthDate = ?, @BirthPlace = ?, @MaritalStatus = ?, @Gender = ?,
                @Other = ?, @HP = ?',
            $this->params($data)
        );
    }

    public function update(array $data): void
    {
        $this->query(
            'EXEC dbo.usp_DetailKaryawan_Update @KaryawanID = ?, @FirstName = ?, @MiddleName = ?, @LastName = ?,
                @EmailAddress = ?, @Phone = ?, @BirthDate = ?, @BirthPlace = ?, @MaritalStatus = ?, @Gender = ?,
                @Other = ?, @HP = ?',
            $this->params($data)
        );
    }

    public function delete(string $id): void
    {
        $this->query('EXEC dbo.usp_DetailKaryawan_Delete @KaryawanID = ?', [$id]);
    }

    private function params(array $data): array
    {
        return [
            $data['KaryawanID'],
            $data['FirstName'],
            $data['MiddleName'] ?? null,
            $data['LastName'] ?? null,
            $data['EmailAddress'] ?? null,
            $data['Phone'] ?? null,
            $data['BirthDate'] ?? null,
            $data['BirthPlace'] ?? null,
            $data['MaritalStatus'],
            $data['Gender'],
            $data['Other'] ?? null,
            $data['HP'] ?? null,
        ];
    }
}
