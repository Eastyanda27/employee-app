<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Core\Controller;
use App\Models\AnggotaModel;

class AnggotaController extends Controller
{
    protected string $idField = 'AnggotaID';
    protected string $name = 'Anggota';
    protected array $rules = [
        'AnggotaID' => 'required|max:20',
        'BranchID' => 'required|max:10',
        'KaryawanID' => 'required|max:10',
        'Plafond' => 'required|max:16',
    ];

    public function __construct()
    {
        $this->model = new AnggotaModel();
    }
}
