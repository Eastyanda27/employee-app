<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Core\Controller;
use App\Models\GenderTypeModel;

class GenderTypeController extends Controller
{
    protected string $idField = 'GenderTypeID';
    protected string $name = 'Jenis kelamin';
    protected array $rules = [
        'GenderTypeID' => 'required|max:10',
        'GenderTypeDescription' => 'required|max:50',
    ];

    public function __construct()
    {
        $this->model = new GenderTypeModel();
    }
}
