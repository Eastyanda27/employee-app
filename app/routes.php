<?php

declare(strict_types=1);

use App\Controllers\HealthController;
use App\Controllers\HomeController;

/** @var App\Core\Router $router */

// Halaman
$router->get('/', [HomeController::class, 'index']);

// API
$router->get('/api/health', [HealthController::class, 'index']);
