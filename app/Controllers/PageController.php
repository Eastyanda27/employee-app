<?php

declare(strict_types=1);

namespace App\Controllers;

/**
 * Controller untuk halaman (HTML). Data diambil oleh JavaScript lewat API,
 * jadi controller ini cuma menampilkan layout + halaman yang sesuai.
 */
class PageController
{
    // menu sidebar: url => judul
    public const MENU = [
        'karyawan'        => 'Karyawan',
        'detail-karyawan' => 'Detail Karyawan',
        'anggota'         => 'Anggota',
        'branch'          => 'Cabang',
        'departments'     => 'Departemen',
        'position'        => 'Posisi',
        'office'          => 'Kantor',
        'plafond'         => 'Plafond',
        'marital-status'  => 'Status Pernikahan',
        'gender-type'     => 'Jenis Kelamin',
    ];

    // GET /
    public function index(): void
    {
        $this->render('dashboard', 'Dashboard', '');
    }

    // GET /{page}
    public function show(string $page): void
    {
        if (!isset(self::MENU[$page])) {
            http_response_code(404);
            $this->render('not-found', 'Halaman tidak ditemukan', '');
            return;
        }

        // karyawan punya halaman sendiri (form gabungan karyawan + detail)
        $view = $page === 'karyawan' ? 'karyawan' : 'master';
        $this->render($view, self::MENU[$page], $page);
    }

    private function render(string $view, string $title, string $active): void
    {
        $menu = self::MENU;
        header('Content-Type: text/html; charset=utf-8');
        require BASE_PATH . '/app/Views/layout.php';
    }
}