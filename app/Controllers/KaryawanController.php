<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Core\Controller;
use App\Core\Response;
use App\Models\KaryawanModel;
use PDOException;

/**
 * Tambah/ubah karyawan sekaligus detailnya (form gabungan), lewat
 * usp_Karyawan_Save. Daftar karyawan pakai paging karena datanya 10rb+.
 */
class KaryawanController extends Controller
{
    protected string $idField = 'KaryawanID';
    protected string $name = 'Karyawan';
    protected array $rules = [
        'KaryawanID' => 'required|max:10',
        'BranchID' => 'required|max:10',
        'Dept_ID' => 'required|max:16',
        'OfficeID' => 'required|max:8',
        'PositionID' => 'required|max:16',
        'FirstName' => 'required|max:50',
        'MiddleName' => 'max:50',
        'LastName' => 'max:50',
        'EmailAddress' => 'email|max:50',
        'Phone' => 'max:50',
        'BirthDate' => 'date',
        'BirthPlace' => 'max:200',
        'MaritalStatus' => 'required|max:10',
        'Gender' => 'required|max:10',
        'Other' => 'max:60',
        'HP' => 'max:100',
    ];

    public function __construct()
    {
        $this->model = new KaryawanModel();
    }

    // GET /api/karyawan?search=&branch=&active=&page=&pageSize=
    public function index(): void
    {
        $page = max(1, (int) ($_GET['page'] ?? 1));
        $pageSize = min(100, max(1, (int) ($_GET['pageSize'] ?? 10)));
        $active = $_GET['active'] ?? '';

        try {
            $result = $this->model->getPaged(
                ($_GET['search'] ?? '') !== '' ? $_GET['search'] : null,
                ($_GET['branch'] ?? '') !== '' ? $_GET['branch'] : null,
                $active !== '' ? (int) $active : null,
                $page,
                $pageSize
            );
        } catch (PDOException $e) {
            $this->dbError($e);
        }

        Response::success([
            'rows' => $result['rows'],
            'total' => $result['total'],
            'page' => $page,
            'pageSize' => $pageSize,
        ]);
    }
}
