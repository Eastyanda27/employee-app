<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Core\Controller;
use App\Models\PlafondModel;

class PlafondController extends Controller
{
    protected string $idField = 'PlafondID';
    protected string $name = 'Plafond';
    protected array $rules = [
        'PlafondID' => 'required|max:16',
        'Amount' => 'required|numeric|min:0',
        'PlafondDescription' => 'required|max:100',
    ];

    public function __construct()
    {
        $this->model = new PlafondModel();
    }
}
