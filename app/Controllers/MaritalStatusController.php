<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Core\Controller;
use App\Models\MaritalStatusModel;

class MaritalStatusController extends Controller
{
    protected string $idField = 'MaritalStatusID';
    protected string $name = 'Status pernikahan';
    protected array $rules = [
        'MaritalStatusID' => 'required|max:10',
        'MaritalStatusDescription' => 'required|max:50',
    ];

    public function __construct()
    {
        $this->model = new MaritalStatusModel();
    }
}
