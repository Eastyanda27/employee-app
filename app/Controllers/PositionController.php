<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Core\Controller;
use App\Models\PositionModel;

class PositionController extends Controller
{
    protected string $idField = 'PositionID';
    protected string $name = 'Posisi';
    protected array $rules = [
        'PositionID' => 'required|max:16',
        'PositionDescription' => 'required|max:100',
    ];

    public function __construct()
    {
        $this->model = new PositionModel();
    }
}
