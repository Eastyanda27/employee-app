<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Core\Controller;
use App\Core\Response;
use App\Models\BranchModel;
use PDOException;

class BranchController extends Controller
{
    protected string $idField = 'BranchID';
    protected string $name = 'Cabang';
    protected array $rules = [
        'BranchID' => 'required|max:10',
        'BranchFullName' => 'required|max:100',
        'BranchAddress' => 'max:200',
    ];

    public function __construct()
    {
        $this->model = new BranchModel();
    }

    // GET /api/laporan/plafond-per-cabang
    public function laporanPlafond(): void
    {
        try {
            Response::success($this->model->laporanPlafond());
        } catch (PDOException $e) {
            $this->dbError($e);
        }
    }
}
