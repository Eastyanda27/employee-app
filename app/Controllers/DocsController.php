<?php

declare(strict_types=1);

namespace App\Controllers;

// Dokumentasi API: Swagger UI membaca public/openapi.yaml
class DocsController
{
    public function index(): void
    {
        require BASE_PATH . '/app/Views/docs.php';
    }
}
