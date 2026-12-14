<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Core\Controller;
use App\Core\Response;
use App\Models\DepartmentModel;
use PDOException;

class DepartmentController extends Controller
{
    protected string $idField = 'dept_id';
    protected string $name = 'Departemen';
    protected array $rules = [
        'dept_id' => 'required|max:16',
        'dept_parentid' => 'max:16',
        'dept_name' => 'required|max:100',
    ];

    public function __construct()
    {
        $this->model = new DepartmentModel();
    }

    // GET /api/departments/tree
    public function tree(): void
    {
        try {
            Response::success($this->model->getTree());
        } catch (PDOException $e) {
            $this->dbError($e);
        }
    }
}
