<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Core\Controller;
use App\Models\DetailKaryawanModel;

class DetailKaryawanController extends Controller
{
    protected string $idField = 'KaryawanID';
    protected string $name = 'Detail karyawan';
    protected array $rules = [
        'KaryawanID' => 'required|max:10',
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
        $this->model = new DetailKaryawanModel();
    }
}
