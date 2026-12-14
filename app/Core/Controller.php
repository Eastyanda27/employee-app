<?php

declare(strict_types=1);

namespace App\Core;

use PDOException;

/**
 * Base controller API. Controller tabel cukup mengisi $model, $idField,
 * $name dan $rules; lima aksi CRUD di bawah dipakai bersama.
 *
 * Model wajib punya method: getAll($search), getById($id), insert($data),
 * update($data), delete($id).
 */
abstract class Controller
{
    protected object $model;
    protected string $idField = '';
    protected string $name = 'Data';
    /** @var array<string, string> */
    protected array $rules = [];

    // GET /api/x?search=
    public function index(): void
    {
        try {
            $rows = $this->model->getAll($_GET['search'] ?? null);
            Response::success($rows);
        } catch (PDOException $e) {
            $this->dbError($e);
        }
    }

    // GET /api/x/{id}
    public function show(string $id): void
    {
        try {
            $row = $this->model->getById($id);
        } catch (PDOException $e) {
            $this->dbError($e);
        }

        if (!$row) {
            Response::error("$this->name tidak ditemukan.", 404);
        }
        Response::success($row);
    }

    // POST /api/x/add
    public function store(): void
    {
        $data = $this->input();
        $this->validate($data);

        try {
            $this->model->insert($data);
        } catch (PDOException $e) {
            $this->dbError($e);
        }
        Response::success($this->model->getById((string) $data[$this->idField]), "$this->name berhasil ditambahkan.", 201);
    }

    // POST /api/x/update/{id}
    public function update(string $id): void
    {
        $data = $this->input();
        $data[$this->idField] = $id; // ID dari URL, tidak bisa diganti
        $this->validate($data);

        try {
            $this->model->update($data);
        } catch (PDOException $e) {
            $this->dbError($e);
        }
        Response::success($this->model->getById($id), "$this->name berhasil diubah.");
    }

    // POST /api/x/delete/{id}
    public function destroy(string $id): void
    {
        try {
            $this->model->delete($id);
        } catch (PDOException $e) {
            $this->dbError($e);
        }
        Response::success(null, "$this->name berhasil dihapus.");
    }

    /**
     * Body request (JSON atau form). String di-trim, string kosong jadi null.
     *
     * @return array<string, mixed>
     */
    protected function input(): array
    {
        $data = json_decode((string) file_get_contents('php://input'), true);
        if (!is_array($data)) {
            $data = $_POST;
        }

        foreach ($data as $key => $value) {
            if (is_string($value)) {
                $value = trim($value);
                $data[$key] = $value === '' ? null : $value;
            }
        }

        return $data;
    }

    /** @param array<string, mixed> $data */
    protected function validate(array $data): void
    {
        $errors = Validator::validate($data, $this->rules);
        if ($errors) {
            Response::error('Data tidak valid.', 422, $errors);
        }
    }

    /**
     * Ubah error SQL Server jadi response JSON.
     * 50001-50005 = THROW dari stored procedure, pesannya langsung dipakai.
     */
    protected function dbError(PDOException $e): never
    {
        $code = (int) ($e->errorInfo[1] ?? 0);
        // buang prefix "[Microsoft][ODBC Driver 17 for SQL Server][SQL Server]"
        $message = (string) preg_replace('/^(\[[^\]]*\])+/', '', (string) ($e->errorInfo[2] ?? ''));

        switch ($code) {
            case 50004:
                Response::error($message, 404);
            case 50005:
                Response::error($message, 422);
            case 50001:
            case 50002:
            case 50003:
                Response::error($message, 409);
            case 547:
                Response::error('Data masih berhubungan dengan data lain atau data referensi tidak ditemukan.', 409);
            case 2601:
            case 2627:
                Response::error('Data dengan nilai yang sama sudah ada.', 409);
        }

        error_log($e->getMessage());
        Response::error('Terjadi kesalahan pada database.', 500);
    }
}
