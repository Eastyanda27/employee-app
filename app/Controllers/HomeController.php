<?php

declare(strict_types=1);

namespace App\Controllers;

final class HomeController
{
    public function index(): void
    {
        header('Content-Type: text/html; charset=utf-8');
        require BASE_PATH . '/app/Views/home.php';
    }
}
