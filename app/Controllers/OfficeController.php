<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Core\Controller;
use App\Models\OfficeModel;

class OfficeController extends Controller
{
    protected string $idField = 'OfficeID';
    protected string $name = 'Kantor';
    protected array $rules = [
        'OfficeID' => 'required|max:8',
        'OfficeDescription' => 'required|max:120',
    ];

    public function __construct()
    {
        $this->model = new OfficeModel();
    }
}
