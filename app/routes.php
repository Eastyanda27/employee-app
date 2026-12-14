<?php

declare(strict_types=1);

use App\Controllers\AnggotaController;
use App\Controllers\BranchController;
use App\Controllers\DepartmentController;
use App\Controllers\DetailKaryawanController;
use App\Controllers\DocsController;
use App\Controllers\GenderTypeController;
use App\Controllers\HealthController;
use App\Controllers\KaryawanController;
use App\Controllers\MaritalStatusController;
use App\Controllers\OfficeController;
use App\Controllers\PageController;
use App\Controllers\PlafondController;
use App\Controllers\PositionController;

/** @var App\Core\Router $router */

// Halaman
$router->get('/', [PageController::class, 'index']);
$router->get('/docs', [DocsController::class, 'index']);

// API
$router->get('/api/health', [HealthController::class, 'index']);

// route khusus didaftarkan sebelum /{id} supaya tidak dianggap ID
$router->get('/api/departments/tree', [DepartmentController::class, 'tree']);
$router->get('/api/laporan/plafond-per-cabang', [BranchController::class, 'laporanPlafond']);

$resources = [
    'marital-status'  => MaritalStatusController::class,
    'gender-type'     => GenderTypeController::class,
    'position'        => PositionController::class,
    'office'          => OfficeController::class,
    'departments'     => DepartmentController::class,
    'plafond'         => PlafondController::class,
    'branch'          => BranchController::class,
    'karyawan'        => KaryawanController::class,
    'detail-karyawan' => DetailKaryawanController::class,
    'anggota'         => AnggotaController::class,
];

foreach ($resources as $name => $controller) {
    $router->get("/api/$name", [$controller, 'index']);
    $router->get("/api/$name/{id}", [$controller, 'show']);
    $router->post("/api/$name/add", [$controller, 'store']);
    $router->post("/api/$name/update/{id}", [$controller, 'update']);
    $router->post("/api/$name/delete/{id}", [$controller, 'destroy']);
}

// halaman per tabel (/karyawan, /position, ...). Paling akhir supaya tidak menangkap route lain.
$router->get('/{page}', [PageController::class, 'show']);