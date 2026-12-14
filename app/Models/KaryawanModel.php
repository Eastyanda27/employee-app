<?php

declare(strict_types=1);

namespace App\Models;

use App\Core\Model;
use PDO;

class KaryawanModel extends Model
{
    public function getAll(?string $search): array
    {
        return $this->query('EXEC dbo.usp_Karyawan_GetList @Search = ?', [$search]);
    }

    // data karyawan + detail (dipakai form gabungan)
    public function getById(string $id): ?array
    {
        return $this->queryOne('EXEC dbo.usp_Karyawan_GetList @KaryawanID = ?', [$id]);
    }

    /**
     * Daftar per halaman. @TotalRows adalah parameter OUTPUT, jadi dipanggil
     * dengan {CALL} dan urutan parameter harus sama dengan di prosedur.
     */
    public function getPaged(?string $search, ?string $branchId, ?int $isActive, int $page, int $pageSize): array
    {
        $total = 0;
        $stmt = $this->db->prepare('{CALL dbo.usp_Karyawan_GetPaged(?, ?, ?, ?, ?, ?)}');
        $stmt->bindValue(1, $search);
        $stmt->bindValue(2, $branchId);
        $stmt->bindValue(3, $isActive, $isActive === null ? PDO::PARAM_NULL : PDO::PARAM_INT);
        $stmt->bindValue(4, $page, PDO::PARAM_INT);
        $stmt->bindValue(5, $pageSize, PDO::PARAM_INT);
        $stmt->bindParam(6, $total, PDO::PARAM_INT | PDO::PARAM_INPUT_OUTPUT, 4);
        $stmt->execute();

        $rows = $stmt->fetchAll();
        // nilai OUTPUT baru terisi setelah semua result set selesai dibaca
        while ($stmt->nextRowset()) {
        }
        $stmt->closeCursor();

        return ['rows' => $rows, 'total' => (int) $total];
    }

    public function insert(array $data): void
    {
        $this->save($data, true);
    }

    public function update(array $data): void
    {
        $this->save($data, false);
    }

    public function delete(string $id): void
    {
        $this->query('EXEC dbo.usp_Karyawan_Delete @KaryawanID = ?', [$id]);
    }

    // Karyawan + DetailKaryawan disimpan sekaligus dalam satu transaksi (usp_Karyawan_Save)
    private function save(array $data, bool $isNew): void
    {
        $this->query(
            'EXEC dbo.usp_Karyawan_Save @IsNew = ?, @KaryawanID = ?, @BranchID = ?, @Isactive = ?, @Dept_ID = ?,
                @OfficeID = ?, @PositionID = ?, @FirstName = ?, @MiddleName = ?, @LastName = ?, @EmailAddress = ?,
                @Phone = ?, @BirthDate = ?, @BirthPlace = ?, @MaritalStatus = ?, @Gender = ?, @Other = ?, @HP = ?',
            [
                $isNew ? 1 : 0,
                $data['KaryawanID'],
                $data['BranchID'],
                $this->bit($data['Isactive'] ?? null, 1),
                $data['Dept_ID'],
                $data['OfficeID'],
                $data['PositionID'],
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
            ]
        );
    }
}
